package neorouter

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"net/netip"
	"sync"
	"time"

	"github.com/NeoLabs-Systems/neocloud/internal/config"
	"github.com/NeoLabs-Systems/neocloud/internal/cryptox"
	"github.com/NeoLabs-Systems/neolabs-go/neorouter"
)

// RuntimeOptions configure the connector. Env holds the NEOROUTER_* values the
// install env file had at start.
type RuntimeOptions struct {
	DB          *sql.DB
	Keys        *cryptox.Keyring
	EnvFile     string
	Env         map[string]string
	ResolveHost func(context.Context, string) ([]netip.Addr, error)
	Hostname    func() (string, error)
	Now         func() time.Time
}

// RuntimeConnector connects, describes and disconnects NeoRouters.
type RuntimeConnector struct {
	db          *sql.DB
	keys        *cryptox.Keyring
	envFile     string
	envMu       sync.RWMutex
	env         map[string]string
	resolveHost func(context.Context, string) ([]netip.Addr, error)
	client      *neorouter.Client
}

func NewRuntimeConnector(o RuntimeOptions) (*RuntimeConnector, error) {
	if o.DB == nil || o.Keys == nil {
		return nil, errors.New("neorouter: runtime connector requires database and keyring")
	}
	env := map[string]string{}
	for _, key := range []string{neorouter.EnvBaseURL, neorouter.EnvAPIKey, neorouter.EnvRoles} {
		env[key] = o.Env[key]
	}
	c := &RuntimeConnector{db: o.DB, keys: o.Keys, envFile: o.EnvFile, env: env, resolveHost: o.ResolveHost}
	c.client = neorouter.New(neorouter.Options{
		ClientID: "neocloud", AppName: "NeoCloud", Roles: roles, Server: c.serverConnection, Hostname: o.Hostname, Now: o.Now,
	})
	return c, nil
}

// Close ends sign-ins still waiting for their approval.
func (c *RuntimeConnector) Close() {
	c.client.Close()
}

// Describe is the settings page's view of both connections. Only admins see
// where the server's NeoRouter lives and what it offers.
func (c *RuntimeConnector) Describe(ctx context.Context, userID int64, isAdmin bool) (any, error) {
	own, err := c.userConnection(ctx, userID)
	if err != nil {
		return nil, err
	}
	server := c.ServerConnection()
	var serverState any = map[string]any{"connected": server.APIKey != ""}
	if isAdmin {
		serverState = c.describe(ctx, server)
	}
	return map[string]any{"roles": roles.Names(), "isAdmin": isAdmin, "server": serverState, "user": c.describe(ctx, own)}, nil
}

func (c *RuntimeConnector) describe(ctx context.Context, connection neorouter.Connection) map[string]any {
	if connection.APIKey == "" {
		return map[string]any{"connected": false, "address": nil, "roles": []string{}, "offer": nil}
	}
	view := map[string]any{"connected": true, "address": connection.Origin(), "roles": connection.Roles, "offer": nil, "reachable": false}
	if offer, err := c.client.DescribeOffer(ctx, &connection, true); err == nil {
		view["offer"], view["reachable"] = offer, true
	}
	return view
}

// SetRoles stores which work goes through a connection and returns the known
// roles of the request.
func (c *RuntimeConnector) SetRoles(ctx context.Context, scope string, userID int64, names []string) ([]string, error) {
	list := roles.Pick(names)
	if scope == neorouter.ScopeServer {
		return list, c.persistServer(map[string]string{neorouter.EnvRoles: neorouter.RolesEnv(list)})
	}
	raw, err := json.Marshal(list)
	if err != nil {
		return nil, err
	}
	_, err = c.db.ExecContext(ctx, upsertSetting, userID, rolesSetting, string(raw))
	return list, err
}

// Disconnect forgets a connection's address and key.
func (c *RuntimeConnector) Disconnect(ctx context.Context, scope string, userID int64) error {
	if scope == neorouter.ScopeServer {
		return c.persistServer(neorouter.Env(nil))
	}
	return c.persistUser(ctx, userID, "", "", nil)
}

const upsertSetting = `INSERT INTO user_settings(user_id,key,value,updated_at) VALUES(?,?,?,datetime('now'))
	ON CONFLICT(user_id,key) DO UPDATE SET value=excluded.value,updated_at=excluded.updated_at`

func (c *RuntimeConnector) persistServer(updates map[string]string) error {
	if c.envFile == "" {
		return errors.New("neorouter: install env file is not configured")
	}
	c.envMu.Lock()
	defer c.envMu.Unlock()
	if err := config.UpdateEnv(c.envFile, updates); err != nil {
		return err
	}
	for key, value := range updates {
		c.env[key] = value
	}
	return nil
}

// persistUser writes the NeoRouter entries of the person's provider settings,
// leaving their other providers as they are. nil roles keep the stored ones.
func (c *RuntimeConnector) persistUser(ctx context.Context, userID int64, baseURL, token string, roles []string) error {
	tx, err := c.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	read := func(key string) (string, error) {
		var value string
		err := tx.QueryRowContext(ctx, `SELECT value FROM user_settings WHERE user_id=? AND key=?`, userID, key).Scan(&value)
		if errors.Is(err, sql.ErrNoRows) {
			return "", nil
		}
		return value, err
	}
	rawConfigs, err := read(configsSetting)
	if err != nil {
		return err
	}
	configs := map[string]map[string]any{}
	_ = json.Unmarshal([]byte(rawConfigs), &configs)
	if configs == nil {
		configs = map[string]map[string]any{}
	}
	if configs[neorouter.ProviderID] == nil {
		configs[neorouter.ProviderID] = map[string]any{"label": ""}
	}
	configs[neorouter.ProviderID]["baseUrl"] = baseURL
	configJSON, err := json.Marshal(configs)
	if err != nil {
		return err
	}
	sealed, err := read(secretsSetting)
	if err != nil {
		return err
	}
	secrets := c.secrets(sealed)
	if token == "" {
		delete(secrets, neorouter.ProviderID)
	} else {
		secrets[neorouter.ProviderID] = token
	}
	secretsJSON, err := json.Marshal(secrets)
	if err != nil {
		return err
	}
	encrypted, err := c.keys.EncryptValue(string(secretsJSON))
	if err != nil {
		return err
	}
	updates := map[string]string{configsSetting: string(configJSON), secretsSetting: encrypted}
	if roles != nil {
		roleJSON, err := json.Marshal(roles)
		if err != nil {
			return err
		}
		updates[rolesSetting] = string(roleJSON)
	}
	for key, value := range updates {
		if _, err := tx.ExecContext(ctx, upsertSetting, userID, key, value); err != nil {
			return err
		}
	}
	return tx.Commit()
}
