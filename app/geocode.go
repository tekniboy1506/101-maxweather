package main

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"time"
)

const googleGeocodeEndpoint = "https://maps.googleapis.com/maps/api/geocode/json"

// googleGeocodeResponse mirrors the subset of Google's Geocoding API response
// this app actually cares about. See:
// https://developers.google.com/maps/documentation/geocoding/requests-geocoding
type googleGeocodeResponse struct {
	Status  string `json:"status"`
	Results []struct {
		FormattedAddress string `json:"formatted_address"`
		Geometry         struct {
			Location struct {
				Lat float64 `json:"lat"`
				Lng float64 `json:"lng"`
			} `json:"location"`
		} `json:"geometry"`
	} `json:"results"`
	ErrorMessage string `json:"error_message"`
}

// geocodeResult is the simplified shape this app returns to its own callers.
type geocodeResult struct {
	Query            string  `json:"query"`
	FormattedAddress string  `json:"formatted_address"`
	Lat              float64 `json:"lat"`
	Lng              float64 `json:"lng"`
}

type geocodeHandler struct {
	apiKeys    *apiKeyStore
	httpClient *http.Client
}

func newGeocodeHandler(apiKeys *apiKeyStore) *geocodeHandler {
	return &geocodeHandler{
		apiKeys:    apiKeys,
		httpClient: &http.Client{Timeout: 5 * time.Second},
	}
}

func (h *geocodeHandler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	address := r.URL.Query().Get("address")
	if address == "" {
		writeError(w, http.StatusBadRequest, "missing required query param 'address'")
		return
	}

	apiKey, ready := h.apiKeys.get()
	if !ready {
		writeError(w, http.StatusServiceUnavailable, "Google API key not loaded yet, try again shortly")
		return
	}

	result, status, err := h.lookup(r.Context(), address, apiKey)
	if err != nil {
		writeError(w, status, err.Error())
		return
	}

	writeJSON(w, http.StatusOK, result)
}

func (h *geocodeHandler) lookup(ctx context.Context, address, apiKey string) (*geocodeResult, int, error) {
	reqURL := fmt.Sprintf("%s?address=%s&key=%s", googleGeocodeEndpoint, url.QueryEscape(address), url.QueryEscape(apiKey))

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, reqURL, nil)
	if err != nil {
		return nil, http.StatusInternalServerError, fmt.Errorf("building request: %w", err)
	}

	resp, err := h.httpClient.Do(req)
	if err != nil {
		return nil, http.StatusBadGateway, fmt.Errorf("calling Google Geocoding API: %w", err)
	}
	defer resp.Body.Close()

	var body googleGeocodeResponse
	if err := json.NewDecoder(resp.Body).Decode(&body); err != nil {
		return nil, http.StatusBadGateway, fmt.Errorf("decoding Google Geocoding API response: %w", err)
	}

	switch body.Status {
	case "OK":
		// handled below
	case "ZERO_RESULTS":
		return nil, http.StatusNotFound, fmt.Errorf("no results for address %q", address)
	case "OVER_QUERY_LIMIT":
		return nil, http.StatusTooManyRequests, fmt.Errorf("Google Geocoding API quota exceeded")
	case "REQUEST_DENIED":
		return nil, http.StatusBadGateway, fmt.Errorf("Google Geocoding API request denied: %s", body.ErrorMessage)
	default:
		return nil, http.StatusBadGateway, fmt.Errorf("Google Geocoding API returned status %s: %s", body.Status, body.ErrorMessage)
	}

	if len(body.Results) == 0 {
		return nil, http.StatusNotFound, fmt.Errorf("no results for address %q", address)
	}

	top := body.Results[0]
	return &geocodeResult{
		Query:            address,
		FormattedAddress: top.FormattedAddress,
		Lat:              top.Geometry.Location.Lat,
		Lng:              top.Geometry.Location.Lng,
	}, http.StatusOK, nil
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(v)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]string{"error": message})
}
