package outbound

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"slices"
	"strings"
	"time"

	"github.com/NeoLabs-Systems/neolabs-go/ssrf"
)

// CheckPublicURL refuses an address a person typed when it names or resolves to
// the server's own loopback or private network. The reason never includes the
// address a hostname resolved to. A nil resolve uses the system resolver.
func CheckPublicURL(ctx context.Context, raw string, resolve Resolver) error {
	parsed, err := ssrf.CheckURL(raw)
	if err != nil {
		return errors.New("Base URL must be a valid http(s) URL.")
	}
	if resolve == nil {
		resolve = func(ctx context.Context, host string) ([]netip.Addr, error) {
			return net.DefaultResolver.LookupNetIP(ctx, "ip", host)
		}
	}
	host := parsed.Hostname()
	private := errors.New(host + " is a local or private network address, which is not reachable from here.")
	if PrivateName(host) {
		return private
	}
	if address, err := netip.ParseAddr(host); err == nil {
		if ssrf.CheckAddr(address) != nil {
			return private
		}
		return nil
	}
	ctx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()
	addresses, err := resolve(ctx, host)
	if err != nil || len(addresses) == 0 {
		return errors.New("Could not resolve " + host + ". Check that the domain is spelled correctly and exists.")
	}
	if slices.ContainsFunc(addresses, func(address netip.Addr) bool { return ssrf.CheckAddr(address) != nil }) {
		return errors.New(host + " resolves to a local or private network address, which is not reachable from here.")
	}
	return nil
}

// PrivateName says whether a host is, by its spelling alone, on the server's own
// machine or network. Names are not resolved.
func PrivateName(host string) bool {
	if address, err := netip.ParseAddr(host); err == nil {
		return ssrf.CheckAddr(address) != nil
	}
	lower := strings.ToLower(host)
	if lower == "localhost" || lower == "localhost.localdomain" {
		return true
	}
	return strings.HasSuffix(lower, ".local") || strings.HasSuffix(lower, ".internal") || strings.HasSuffix(lower, ".localhost")
}
