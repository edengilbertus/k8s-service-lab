package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestGreeting(t *testing.T) {
	rec := httptest.NewRecorder()
	newHandler("pod-1").ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/api/greeting", nil))

	if rec.Code != http.StatusOK {
		t.Fatalf("status = %d, want 200", rec.Code)
	}
	var body map[string]string
	if err := json.Unmarshal(rec.Body.Bytes(), &body); err != nil {
		t.Fatalf("decode body: %v", err)
	}
	if body["pod"] != "pod-1" || body["message"] == "" {
		t.Errorf("unexpected body: %v", body)
	}
}

func TestHealthcheckURL(t *testing.T) {
	for _, addr := range []string{"127.0.0.1:8080", "0.0.0.0:8080", ":8080"} {
		got, err := healthcheckURL(addr)
		if err != nil {
			t.Fatalf("%s: %v", addr, err)
		}
		if want := "http://127.0.0.1:8080/healthz"; got != want {
			t.Errorf("%s: got %s, want %s", addr, got, want)
		}
	}
	if _, err := healthcheckURL("8080"); err == nil {
		t.Error("expected an error for an address with no port separator")
	}
}

func TestHealthcheck(t *testing.T) {
	server := httptest.NewServer(newHandler("pod-1"))
	addr := strings.TrimPrefix(server.URL, "http://")

	if err := healthcheck(addr); err != nil {
		t.Errorf("running server: %v", err)
	}
	server.Close()
	if err := healthcheck(addr); err == nil {
		t.Error("expected an error once the server is stopped")
	}
}
