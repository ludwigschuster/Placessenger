package config

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestLoad(t *testing.T) {
	path := filepath.Join(t.TempDir(), "password")
	if err := os.WriteFile(path, []byte("example-password\n"), 0600); err != nil {
		t.Fatal(err)
	}
	values := map[string]string{
		"DATABASE_URL":           "postgres://test@localhost/test?sslmode=disable",
		"DATABASE_PASSWORD_FILE": path,
	}
	load := func() (Config, error) { return Load(func(key string) string { return values[key] }) }
	cfg, err := load()
	if err != nil || cfg.ListenAddress != "127.0.0.1:8080" || cfg.Password != "example-password" {
		t.Fatalf("unexpected configuration: %#v, %v", cfg, err)
	}
	if strings.Contains(cfg.String(), "example-password") {
		t.Fatal("configuration string exposed the password")
	}

	cases := []struct{ key, value string }{
		{"LISTEN_ADDRESS", "not-an-address"},
		{"LISTEN_ADDRESS", ":0"},
		{"DATABASE_URL", "not-a-url"},
		{"DATABASE_URL", "postgres://test:secret@localhost/test?sslmode=disable"},
		{"DATABASE_URL", "postgres://test@localhost/test?sslmode=disable&password=secret"},
		{"DATABASE_URL", "postgres://test@localhost/test"},
		{"DATABASE_PASSWORD_FILE", ""},
		{"DATABASE_PASSWORD_FILE", filepath.Join(t.TempDir(), "missing")},
	}
	for _, tc := range cases {
		t.Run(tc.key+"/"+tc.value, func(t *testing.T) {
			old := values[tc.key]
			values[tc.key] = tc.value
			defer func() { values[tc.key] = old }()
			if _, err := load(); err == nil {
				t.Fatal("expected invalid configuration to fail")
			} else if strings.Contains(err.Error(), "secret") {
				t.Fatal("error exposed sensitive data")
			}
		})
	}
}

func TestInvalidPassword(t *testing.T) {
	for _, contents := range []string{"", "\n", "line1\nline2", "nul\x00byte"} {
		t.Run(contents, func(t *testing.T) {
			path := filepath.Join(t.TempDir(), "password")
			if err := os.WriteFile(path, []byte(contents), 0600); err != nil {
				t.Fatal(err)
			}
			_, err := Load(func(key string) string {
				switch key {
				case "DATABASE_URL":
					return "postgres://test@localhost/test?sslmode=disable"
				case "DATABASE_PASSWORD_FILE":
					return path
				default:
					return ""
				}
			})
			if err == nil {
				t.Fatal("expected invalid password to fail")
			}
		})
	}
}
