package auth

import (
	"context"
	"net/url"
	"sync"
	"testing"
	"time"

	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/servicemail"
)

// sentMail is one account email: its kind, language, recipient and the
// token its link carries.
type sentMail struct{ kind, language, to, token string }

// fakeAccountMail stands in for accountmail: each message names its kind and
// language, and the link comes from the configured public URL.
type fakeAccountMail struct {
	mu   sync.Mutex
	sent []sentMail
	fail error
}

func (m *fakeAccountMail) Send(_ context.Context, to string, msg servicemail.Message) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	token := ""
	if link, err := url.Parse(msg.ActionURL); err == nil {
		token = link.Query().Get("token")
	}
	m.sent = append(m.sent, sentMail{kind: msg.Subject, language: msg.Title, to: to, token: token})
	return m.fail
}

func (m *fakeAccountMail) PublicURL() string { return "https://cloud.example.test" }

func (m *fakeAccountMail) Messages(language string) account.Messages {
	message := func(kind, link string) servicemail.Message {
		return servicemail.Message{Subject: kind, Title: language, ActionURL: link}
	}
	return account.Messages{
		Reset:  func(_ account.Account, link string) servicemail.Message { return message("reset", link) },
		Signup: func(_ account.Account, link string) servicemail.Message { return message("signup", link) },
		Change: func(_ account.Account, _, link string) servicemail.Message { return message("change", link) },
	}
}

// wait returns the mails once n were sent; the anonymous routes mail in the
// background.
func (m *fakeAccountMail) wait(t *testing.T, n int) []sentMail {
	t.Helper()
	for deadline := time.Now().Add(10 * time.Second); time.Now().Before(deadline); time.Sleep(10 * time.Millisecond) {
		m.mu.Lock()
		sent := append([]sentMail(nil), m.sent...)
		m.mu.Unlock()
		if len(sent) >= n {
			return sent
		}
	}
	t.Fatalf("fewer than %d account emails were sent", n)
	return nil
}

func (m *fakeAccountMail) count() int {
	m.mu.Lock()
	defer m.mu.Unlock()
	return len(m.sent)
}
