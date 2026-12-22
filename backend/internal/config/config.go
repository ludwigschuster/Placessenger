package config

import (
	"errors"
	"fmt"
	"net"
	"net/url"
	"os"
	"strconv"
	"strings"
)

type Config struct {
	ListenAddress string
	DatabaseURL   string
	Password      string
}

func Load(getenv func(string) string) (Config, error) {
	listen := getenv("LISTEN_ADDRESS")
	if listen == "" {
		listen = "127.0.0.1:8080"
	}
	_, port, err := net.SplitHostPort(listen)
	if err != nil {
		return Config{}, errors.New("invalid LISTEN_ADDRESS")
	}
	portNumber, err := strconv.Atoi(port)
	if err != nil || portNumber < 1 || portNumber > 65535 {
		return Config{}, errors.New("invalid LISTEN_ADDRESS port")
	}

	rawURL := getenv("DATABASE_URL")
	u, err := url.Parse(rawURL)
	if err != nil || u == nil || (u.Scheme != "postgres" && u.Scheme != "postgresql") ||
		u.Hostname() == "" || u.User == nil || u.User.Username() == "" || u.Path == "" || u.Path == "/" {
		return Config{}, errors.New("invalid DATABASE_URL")
	}
	if _, hasPassword := u.User.Password(); hasPassword || u.Query().Has("password") {
		return Config{}, errors.New("DATABASE_URL must not contain a password")
	}
	if u.Query().Get("sslmode") == "" {
		return Config{}, errors.New("DATABASE_URL must specify sslmode")
	}
	path := getenv("DATABASE_PASSWORD_FILE")
	if path == "" {
		return Config{}, errors.New("DATABASE_PASSWORD_FILE is required")
	}
	password, err := os.ReadFile(path)
	if err != nil {
		return Config{}, errors.New("cannot read database password file")
	}
	secret := strings.TrimSuffix(strings.TrimSuffix(string(password), "\n"), "\r")
	if secret == "" || strings.ContainsAny(secret, "\x00\r\n") {
		return Config{}, errors.New("invalid database password file")
	}
	return Config{ListenAddress: listen, DatabaseURL: rawURL, Password: secret}, nil
}

func (c Config) String() string {
	return fmt.Sprintf("listen=%s database=<redacted>", c.ListenAddress)
}
