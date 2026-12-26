package neorouter

import (
	"context"
	"net/http"
	"strconv"

	"github.com/NeoLabs-Systems/neocloud/internal/outbound"
	"github.com/NeoLabs-Systems/neolabs-go/apperr"
	"github.com/NeoLabs-Systems/neolabs-go/neorouter"
)

// Begin starts connecting and returns the link that opens NeoRouter's approval
// page with the code it shows. Refusals are *apperr.Error.
func (c *RuntimeConnector) Begin(ctx context.Context, scope string, userID int64, address string) (any, error) {
	// A person's own address is user input pointed at from the server: it may
	// not reach the server's network, unless it is the server's own NeoRouter.
	// The client refuses that as well; this says why.
	if apiBase := neorouter.APIBase(address); scope == neorouter.ScopeUser && apiBase != "" && apiBase != c.ServerConnection().APIBase {
		if err := outbound.CheckPublicURL(ctx, apiBase, c.resolveHost); err != nil {
			return nil, apperr.New(http.StatusBadRequest, err.Error(), "URL_NOT_ALLOWED")
		}
	}
	return c.client.BeginSignIn(ctx, neorouter.SignIn{
		Owner: strconv.FormatInt(userID, 10), Scope: scope, Address: address,
		Save: func(ctx context.Context, connection *neorouter.Connection) error {
			if scope == neorouter.ScopeServer {
				return c.persistServer(neorouter.Env(connection))
			}
			return c.persistUser(ctx, userID, connection.APIBase, connection.APIKey, connection.Roles)
		},
	})
}

// Status is polled by the app. Only the person who started a sign-in may read
// it, and a finished result is handed out once.
func (c *RuntimeConnector) Status(id string, userID int64) (any, bool) {
	return c.client.SignInStatus(id, strconv.FormatInt(userID, 10))
}
