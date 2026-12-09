package assistant

import (
	"context"
	"database/sql"
	"errors"
	"strconv"

	"github.com/NeoLabs-Systems/neolabs-go/agent/host"
)

// Store keeps each account's conversation in assistant_threads.
type Store struct{ DB *sql.DB }

func (s Store) Load(ctx context.Context, key host.Key) ([]byte, error) {
	userID, err := strconv.ParseInt(key.User, 10, 64)
	if err != nil {
		return nil, err
	}
	var raw string
	err = s.DB.QueryRowContext(ctx, `SELECT state_json FROM assistant_threads WHERE user_id=?`, userID).Scan(&raw)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, nil
	}
	return []byte(raw), err
}

func (s Store) Save(ctx context.Context, key host.Key, row []byte) error {
	userID, err := strconv.ParseInt(key.User, 10, 64)
	if err != nil {
		return err
	}
	_, err = s.DB.ExecContext(ctx, `INSERT INTO assistant_threads(user_id,state_json) VALUES(?,?)
		ON CONFLICT(user_id) DO UPDATE SET state_json=excluded.state_json, updated_at=strftime('%Y-%m-%dT%H:%M:%fZ','now')`, userID, string(row))
	return err
}

func (s Store) Delete(ctx context.Context, key host.Key) error {
	userID, err := strconv.ParseInt(key.User, 10, 64)
	if err != nil {
		return err
	}
	_, err = s.DB.ExecContext(ctx, `DELETE FROM assistant_threads WHERE user_id=?`, userID)
	return err
}
