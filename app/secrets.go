package main

import (
	"context"
	"fmt"
	"log"
	"sync"
	"time"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/secretsmanager"
)

// apiKeyStore holds the Google API key fetched from Secrets Manager and
// refreshes it periodically in the background. Reads never block on the
// network, and the last known-good value is kept if a refresh fails.
type apiKeyStore struct {
	mu       sync.RWMutex
	value    string
	loaded   bool
	client   *secretsmanager.Client
	secretID string
}

// newAPIKeyStore builds a Secrets Manager client using the SDK's default
// credential chain. Inside EKS, with the pod's ServiceAccount annotated with
// eks.amazonaws.com/role-arn (IRSA), the SDK automatically picks up the
// AWS_ROLE_ARN / AWS_WEB_IDENTITY_TOKEN_FILE env vars the EKS Pod Identity
// webhook injects -- no extra auth code needed here.
func newAPIKeyStore(ctx context.Context, secretID string) (*apiKeyStore, error) {
	cfg, err := config.LoadDefaultConfig(ctx)
	if err != nil {
		return nil, fmt.Errorf("loading AWS config: %w", err)
	}

	s := &apiKeyStore{
		client:   secretsmanager.NewFromConfig(cfg),
		secretID: secretID,
	}

	if err := s.refresh(ctx); err != nil {
		return nil, fmt.Errorf("initial secret fetch failed: %w", err)
	}

	return s, nil
}

// refresh fetches the current secret value from Secrets Manager and swaps it
// in atomically. The secret is expected to hold the raw API key as plain
// text (not JSON) -- see the app setup instructions for how it's populated.
func (s *apiKeyStore) refresh(ctx context.Context) error {
	out, err := s.client.GetSecretValue(ctx, &secretsmanager.GetSecretValueInput{
		SecretId: aws.String(s.secretID),
	})
	if err != nil {
		return err
	}

	if out.SecretString == nil {
		return fmt.Errorf("secret %s has no SecretString value", s.secretID)
	}

	s.mu.Lock()
	s.value = *out.SecretString
	s.loaded = true
	s.mu.Unlock()

	return nil
}

// startAutoRefresh refreshes the cached key on an interval until ctx is
// cancelled. Failures are logged but never crash the app -- the last
// known-good key keeps serving requests.
func (s *apiKeyStore) startAutoRefresh(ctx context.Context, interval time.Duration) {
	ticker := time.NewTicker(interval)
	go func() {
		defer ticker.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
				if err := s.refresh(ctx); err != nil {
					log.Printf("secret refresh failed, keeping previous value: %v", err)
				}
			}
		}
	}()
}

func (s *apiKeyStore) get() (string, bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.value, s.loaded
}
