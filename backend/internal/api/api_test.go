package api

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

type readinessFunc func(context.Context) error

func (f readinessFunc) Ready(ctx context.Context) error { return f(ctx) }

func TestEndpoints(t *testing.T) {
	for _, tc := range []struct {
		name, path string
		err        error
		code       int
		status     string
	}{
		{"health", "/healthz", errors.New("private database host"), 200, "ok"},
		{"ready", "/readyz", nil, 200, "ok"},
		{"not ready", "/readyz", errors.New("private database host"), 503, "unavailable"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			handler := New(readinessFunc(func(ctx context.Context) error {
				if deadline, ok := ctx.Deadline(); !ok || time.Until(deadline) > 2*time.Second {
					t.Fatal("readiness check must have a deadline")
				}
				return tc.err
			}))
			response := httptest.NewRecorder()
			handler.ServeHTTP(response, httptest.NewRequest(http.MethodGet, tc.path, nil))
			if response.Code != tc.code || response.Header().Get("Content-Type") != "application/json" {
				t.Fatalf("unexpected response: %d %q", response.Code, response.Header().Get("Content-Type"))
			}
			var body map[string]string
			if err := json.Unmarshal(response.Body.Bytes(), &body); err != nil || len(body) != 1 || body["status"] != tc.status {
				t.Fatalf("unexpected body: %s (%v)", response.Body.String(), err)
			}
			if strings.Contains(response.Body.String(), "private") {
				t.Fatal("internal error leaked")
			}
		})
	}
}

func TestUnknownRouteAndMethod(t *testing.T) {
	handler := New(readinessFunc(func(context.Context) error { return nil }))
	for _, tc := range []struct {
		method, path string
		code         int
	}{
		{"GET", "/unknown", 404},
		{"POST", "/healthz", 405},
	} {
		response := httptest.NewRecorder()
		handler.ServeHTTP(response, httptest.NewRequest(tc.method, tc.path, nil))
		if response.Code != tc.code {
			t.Fatalf("%s %s: got %d", tc.method, tc.path, response.Code)
		}
	}
}
