package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/ludwigschuster/Placessenger/backend/internal/api"
	"github.com/ludwigschuster/Placessenger/backend/internal/config"
	"github.com/ludwigschuster/Placessenger/backend/internal/database"
)

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	if err := run(ctx, logger); err != nil {
		logger.Error("server stopped", "error", err.Error())
		os.Exit(1)
	}
}

func run(ctx context.Context, logger *slog.Logger) error {
	cfg, err := config.Load(os.Getenv)
	if err != nil {
		return err
	}
	db, err := database.Open(ctx, cfg.DatabaseURL, cfg.Password)
	if err != nil {
		return err
	}
	defer db.Close()

	workerContext, stopWorker := context.WithCancel(ctx)
	workerDone := make(chan struct{})
	go func() {
		defer close(workerDone)
		for {
			attempt, cancel := context.WithTimeout(workerContext, 5*time.Second)
			err := db.Initialize(attempt)
			cancel()
			if err == nil {
				logger.Info("database initialized")
				return
			}
			if workerContext.Err() != nil {
				return
			}
			logger.Warn("database initialization not yet available", "reason", err.Error())
			timer := time.NewTimer(2 * time.Second)
			select {
			case <-workerContext.Done():
				timer.Stop()
				return
			case <-timer.C:
			}
		}
	}()
	defer func() {
		stopWorker()
		<-workerDone
	}()

	server := &http.Server{
		Addr:              cfg.ListenAddress,
		Handler:           api.New(db),
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      10 * time.Second,
		IdleTimeout:       60 * time.Second,
	}
	stopped := make(chan error, 1)
	go func() { stopped <- server.ListenAndServe() }()
	logger.Info("http server starting")
	select {
	case err = <-stopped:
		if !errors.Is(err, http.ErrServerClosed) {
			return errors.New("http server failed")
		}
	case <-ctx.Done():
		shutdown, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		if err = server.Shutdown(shutdown); err != nil {
			return errors.New("http server shutdown failed")
		}
		if err = <-stopped; !errors.Is(err, http.ErrServerClosed) {
			return errors.New("http server failed")
		}
	}
	return nil
}
