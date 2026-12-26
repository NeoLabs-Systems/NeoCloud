package neorouter

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"

	"github.com/NeoLabs-Systems/neolabs-go/neorouter"
)

const (
	configsSetting = "ai_provider_configs"
	secretsSetting = "ai_provider_api_keys"
	rolesSetting   = "ai_neorouter_roles"
)

// roles are the kinds of work NeoCloud can send through a NeoRouter.
var roles = neorouter.Roles{
	{Name: "chat", Kind: neorouter.KindChat},
	{Name: "embeddings", Kind: neorouter.KindEmbedding},
	{Name: "transcription", Kind: neorouter.KindTranscription},
	{Name: "images", Kind: neorouter.KindImage},
}

// ServerConnection is the NeoRouter the admin connected for everyone; one
// without a key means there is none.
func (c *RuntimeConnector) ServerConnection() neorouter.Connection {
	if connection := c.serverConnection(); connection != nil {
		return *connection
	}
	return neorouter.Connection{}
}

func (c *RuntimeConnector) serverConnection() *neorouter.Connection {
	c.envMu.RLock()
	defer c.envMu.RUnlock()
	return neorouter.FromEnv(func(key string) string { return c.env[key] }, roles)
}

func (c *RuntimeConnector) userConnection(ctx context.Context, userID int64) (neorouter.Connection, error) {
	if userID < 1 {
		return neorouter.Connection{}, nil
	}
	values := map[string]string{}
	for _, key := range []string{configsSetting, secretsSetting, rolesSetting} {
		var value string
		err := c.db.QueryRowContext(ctx, `SELECT value FROM user_settings WHERE user_id=? AND key=?`, userID, key).Scan(&value)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return neorouter.Connection{}, err
		}
		values[key] = value
	}
	var configs map[string]struct {
		BaseURL string `json:"baseUrl"`
	}
	_ = json.Unmarshal([]byte(values[configsSetting]), &configs)
	active := roles.Names()
	var stored []string
	if json.Unmarshal([]byte(values[rolesSetting]), &stored) == nil && stored != nil {
		active = roles.Pick(stored)
	}
	connection := neorouter.Connect(neorouter.ScopeUser, configs[neorouter.ProviderID].BaseURL,
		c.secrets(values[secretsSetting])[neorouter.ProviderID], active)
	if connection == nil {
		return neorouter.Connection{}, nil
	}
	return *connection, nil
}

// secrets reads the encrypted provider keys; unreadable data holds none.
func (c *RuntimeConnector) secrets(sealed string) map[string]string {
	secrets := map[string]string{}
	if sealed == "" {
		return secrets
	}
	plain, err := c.keys.DecryptValue(sealed)
	if err != nil || json.Unmarshal([]byte(plain), &secrets) != nil {
		return map[string]string{}
	}
	return secrets
}

// Connection is the NeoRouter an account works through: its own, else the
// server's. userID 0 asks for the server's.
func (c *RuntimeConnector) Connection(ctx context.Context, userID int64) (neorouter.Connection, error) {
	own, err := c.userConnection(ctx, userID)
	if err != nil || own.APIKey != "" {
		return own, err
	}
	return c.ServerConnection(), nil
}
