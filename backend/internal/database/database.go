package database

import (
	"context"
	_ "embed"
	"errors"
	"sync/atomic"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

//go:embed migrations/001_postgis.sql
var postgisMigration string

type Database struct {
	pool        *pgxpool.Pool
	initialized atomic.Bool
}

func Open(ctx context.Context, databaseURL, password string) (*Database, error) {
	cfg, err := pgxpool.ParseConfig(databaseURL)
	if err != nil {
		return nil, errors.New("invalid database configuration")
	}
	cfg.ConnConfig.Password = password
	cfg.ConnConfig.ConnectTimeout = 5 * time.Second
	pool, err := pgxpool.NewWithConfig(ctx, cfg)
	if err != nil {
		return nil, errors.New("cannot create database pool")
	}
	return &Database{pool: pool}, nil
}

func (d *Database) Close() {
	d.pool.Close()
}

func (d *Database) Initialize(ctx context.Context) error {
	tx, err := d.pool.Begin(ctx)
	if err != nil {
		return errors.New("database initialization unavailable")
	}
	defer func() {
		rollback, cancel := context.WithTimeout(context.Background(), 2*time.Second)
		defer cancel()
		_ = tx.Rollback(rollback)
	}()

	// Serialize migrations between instances without keeping a persistent lock.
	if _, err = tx.Exec(ctx, "SELECT pg_advisory_xact_lock(190550035)"); err != nil {
		return errors.New("cannot lock database migrations")
	}
	if _, err = tx.Exec(ctx, `CREATE TABLE IF NOT EXISTS schema_migrations (
		version integer PRIMARY KEY,
		applied_at timestamptz NOT NULL DEFAULT now()
	)`); err != nil {
		return errors.New("cannot initialize migration metadata")
	}
	var applied bool
	if err = tx.QueryRow(ctx, "SELECT EXISTS(SELECT 1 FROM schema_migrations WHERE version = 1)").Scan(&applied); err != nil {
		return errors.New("cannot check migration version")
	}
	if !applied {
		if _, err = tx.Exec(ctx, postgisMigration); err != nil {
			return errors.New("cannot initialize PostGIS")
		}
		if _, err = tx.Exec(ctx, "INSERT INTO schema_migrations (version) VALUES (1)"); err != nil {
			return errors.New("cannot record migration version")
		}
	}
	if err = tx.Commit(ctx); err != nil {
		return errors.New("cannot commit database initialization")
	}
	if err = d.check(ctx); err != nil {
		return err
	}
	d.initialized.Store(true)
	return nil
}

func (d *Database) Ready(ctx context.Context) error {
	if !d.initialized.Load() {
		return errors.New("database not initialized")
	}
	return d.check(ctx)
}

func (d *Database) check(ctx context.Context) error {
	var version string
	var distance float64
	err := d.pool.QueryRow(ctx, `
		SELECT postgis_full_version(),
		       ST_Distance(ST_SetSRID(ST_MakePoint(0, 0), 4326)::geography,
		                   ST_SetSRID(ST_MakePoint(0, 0), 4326)::geography)
		WHERE EXISTS (SELECT 1 FROM schema_migrations WHERE version = 1)
	`).Scan(&version, &distance)
	if err != nil || version == "" || distance != 0 {
		return errors.New("database readiness check failed")
	}
	return nil
}
