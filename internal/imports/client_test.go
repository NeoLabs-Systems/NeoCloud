package imports

import (
	"context"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"net/url"
	"testing"
)

// An address typed as http:// usually redirects to https on the same host; the
// account signs in there, but nowhere else a redirect may lead.
func TestCredentialsFollowTheUpgradeToHTTPS(t *testing.T) {
	for location, trusted := range map[string]bool{
		"https://cloud.example/dav/":      true,
		"https://CLOUD.example:443/dav/":  true,
		"https://cloud.example:8443/dav/": false,
		"https://other.example/dav/":      false,
	} {
		t.Run(location, func(t *testing.T) {
			secure := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				if user, password, _ := r.BasicAuth(); user != "u" || password != "p" {
					w.WriteHeader(http.StatusUnauthorized)
					return
				}
				w.WriteHeader(http.StatusMultiStatus)
				_, _ = io.WriteString(w, `<d:multistatus xmlns:d="DAV:"><d:response><d:href>/dav/</d:href></d:response></d:multistatus>`)
			}))
			defer secure.Close()
			plain := httptest.NewServer(http.RedirectHandler(location, http.StatusMovedPermanently))
			defer plain.Close()

			browser := secure.Client()
			transport := browser.Transport.(*http.Transport)
			transport.TLSClientConfig.InsecureSkipVerify = true
			transport.DialContext = func(ctx context.Context, network, address string) (net.Conn, error) {
				server := secure
				if _, port, _ := net.SplitHostPort(address); port == "80" {
					server = plain
				}
				return new(net.Dialer).DialContext(ctx, network, server.Listener.Addr().String())
			}
			browser.CheckRedirect = func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }
			root, err := url.Parse("http://cloud.example/dav/")
			if err != nil {
				t.Fatal(err)
			}
			c := &client{root: root, username: "u", password: "p", http: browser}
			if err = c.connect(t.Context()); (err == nil) != trusted {
				t.Fatal(err)
			}
			if trusted && c.root.Scheme != "https" {
				t.Fatal(c.root)
			}
		})
	}
}
