package database

import (
	"context"
	"os"
	"strings"
	"testing"
	"time"
)

func TestUnavailableDatabase(t *testing.T) {
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	db, err := Open(ctx, "postgres://test@127.0.0.1:1/test?sslmode=disable", "not-a-real-password")
	if err != nil {
		t.Fatal(err)
	}
	defer db.Close()
	if err := db.Ready(ctx); err == nil {
		t.Fatal("uninitialized database reported ready")
	}
	if err := db.Initialize(ctx); err == nil {
		t.Fatal("unavailable database initialized")
	} else if strings.Contains(err.Error(), "not-a-real-password") || strings.Contains(err.Error(), "127.0.0.1") {
		t.Fatal("internal connection details leaked")
	}
}

func TestPostGISIntegration(t *testing.T) {
	databaseURL := os.Getenv("TEST_DATABASE_URL")
	password := os.Getenv("TEST_DATABASE_PASSWORD")
	if databaseURL == "" && password == "" {
		t.Skip("TEST_DATABASE_URL and TEST_DATABASE_PASSWORD are required for PostGIS integration")
	}
	if databaseURL == "" || password == "" {
		t.Fatal("TEST_DATABASE_URL and TEST_DATABASE_PASSWORD must both be set")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	defer cancel()
	db, err := Open(ctx, databaseURL, password)
	if err != nil {
		t.Fatal(err)
	}
	defer db.Close()
	for i := 0; i < 2; i++ {
		if err := db.Initialize(ctx); err != nil {
			t.Fatalf("initialization %d: %v", i+1, err)
		}
		if err := db.Ready(ctx); err != nil {
			t.Fatalf("readiness %d: %v", i+1, err)
		}
	}
}
