// Command max-weather-app is a small HTTP wrapper around Google's Geocoding
// API: given a place name/address, it resolves lat/lng so the rest of the
// Max Weather platform can look up a forecast for that location.
//
// The Google API key is fetched from AWS Secrets Manager at startup (and
// refreshed periodically) using credentials supplied via IRSA -- see
// secrets.go. It is never baked into the image or passed as a plain env var.
package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"
)

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}

func run() error {
	port := getEnv("PORT", "8080")
	secretID := os.Getenv("GOOGLE_API_KEY_SECRET_NAME")
	if secretID == "" {
		return errors.New("GOOGLE_API_KEY_SECRET_NAME env var is required")
	}

	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	apiKeys, err := newAPIKeyStore(ctx, secretID)
	if err != nil {
		return err
	}
	apiKeys.startAutoRefresh(ctx, time.Hour)

	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", handleHealthz)
	mux.Handle("/geocode", newGeocodeHandler(apiKeys))

	srv := &http.Server{
		Addr:              ":" + port,
		Handler:           mux,
		ReadHeaderTimeout: 5 * time.Second,
	}

	serveErr := make(chan error, 1)
	go func() {
		log.Printf("listening on :%s", port)
		serveErr <- srv.ListenAndServe()
	}()

	select {
	case err := <-serveErr:
		if err != nil && !errors.Is(err, http.ErrServerClosed) {
			return err
		}
	case <-ctx.Done():
		log.Println("shutdown signal received, draining connections...")
		shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		if err := srv.Shutdown(shutdownCtx); err != nil {
			return err
		}
	}

	return nil
}

func handleHealthz(w http.ResponseWriter, r *http.Request) {
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write([]byte("ok"))
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
