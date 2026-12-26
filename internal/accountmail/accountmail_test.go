package accountmail

import (
	"context"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/NeoLabs-Systems/neolabs-go/account"
	"github.com/NeoLabs-Systems/neolabs-go/servicemail"
)

type captureMailer struct {
	to  string
	m   servicemail.Message
	err error
}

func (m *captureMailer) Send(_ context.Context, to string, message servicemail.Message) error {
	m.to, m.m = to, message
	return m.err
}

func TestSendTestEmailNormalizesRecipientAndLocalizesMessage(t *testing.T) {
	mailer := &captureMailer{}
	service := WithSender(servicemail.Config{
		Enabled: true, Host: "smtp.example.test", Port: 587, Pass: "smtp-secret", BrandName: "NeoCloud",
	}, mailer)
	recipient, err := service.SendTestEmail(context.Background(), "  NEO@Example.test ", "de-DE,de;q=0.9")
	if err != nil {
		t.Fatal(err)
	}
	if recipient != "neo@example.test" || mailer.to != recipient || mailer.m.Subject != "NeoCloud: Test-E-Mail" ||
		mailer.m.Title != "E-Mail funktioniert" || len(mailer.m.Details) != 2 || mailer.m.Details[1].Value != "smtp.example.test:587" {
		t.Fatalf("recipient=%q mailer=%+v", recipient, mailer)
	}
}

func TestSendTestEmailRedactsTransportSecrets(t *testing.T) {
	mailer := &captureMailer{err: errors.New("AUTH failed password=smtp-secret token=private https://user:pass@example.test")}
	service := WithSender(servicemail.Config{Enabled: true, Host: "smtp.example.test", Port: 587, Pass: "smtp-secret"}, mailer)
	_, err := service.SendTestEmail(context.Background(), "admin@example.test", "en")
	if err == nil || strings.Contains(err.Error(), "smtp-secret") || strings.Contains(err.Error(), "private") || strings.Contains(err.Error(), "user:pass") || !strings.Contains(err.Error(), "[hidden]") {
		t.Fatalf("transport error was not safely redacted: %v", err)
	}
}

func TestSignupMailUsesSharedSenderContractAndLocalizedCopy(t *testing.T) {
	config := servicemail.Config{
		Enabled: true, BrandName: "NeoCloud", PublicURL: "https://cloud.example.test/base",
		TokenTTLHours: 24, RequireSignupConfirmation: true,
	}
	mailer := &captureMailer{}
	service := WithSender(config, mailer)
	if err := service.SendSignupConfirmation(context.Background(), "neo", "neo@example.test", "secret-token", "de-DE,de;q=0.9"); err != nil {
		t.Fatal(err)
	}
	if mailer.to != "neo@example.test" || mailer.m.BrandName != "NeoCloud" ||
		mailer.m.Subject != "Bestätige deine NeoCloud-E-Mail" ||
		mailer.m.ActionURL != "https://cloud.example.test/api/auth/email/confirm?token=secret-token" ||
		len(mailer.m.Details) != 2 || mailer.m.Details[1].Value != "24 Stunden" {
		t.Fatalf("unexpected localized signup mail: recipient=%q message=%+v", mailer.to, mailer.m)
	}
	if got := service.PendingSignupMessage("de-DE"); got != "Prüfe dein Postfach, um dein NeoCloud-Konto zu bestätigen." {
		t.Fatalf("German pending message = %q", got)
	}
}

func TestEmailStatusReflectsSharedMailConfig(t *testing.T) {
	service := New(servicemail.Config{Enabled: true, RequireSignupConfirmation: true, RequireChangeConfirmation: true})
	status := service.Status()
	if !status.Enabled || !status.Configured || !status.SignupConfirmationRequired || !status.EmailChangeConfirmationRequired {
		t.Fatalf("mail status = %+v", status)
	}
}

func TestSetConfigAppliesToServiceCopiesAndKeepsInjectedSender(t *testing.T) {
	mailer := &captureMailer{}
	service := WithSender(servicemail.Config{Enabled: false}, mailer)
	serviceCopy := service
	service.SetConfig(servicemail.Config{
		Enabled: true, BrandName: "Updated Cloud", PublicURL: "https://updated.example.test",
		TokenTTLHours: 6, RequireSignupConfirmation: true, RequireChangeConfirmation: true,
	})
	if got := serviceCopy.Status(); !got.Enabled || !got.SignupConfirmationRequired || !got.EmailChangeConfirmationRequired {
		t.Fatalf("updated service status = %+v", got)
	}
	if err := serviceCopy.SendSignupConfirmation(context.Background(), "neo", "neo@example.test", "token", "en"); err != nil {
		t.Fatal(err)
	}
	if mailer.to != "neo@example.test" || mailer.m.BrandName != "Updated Cloud" ||
		mailer.m.ActionURL != "https://updated.example.test/api/auth/email/confirm?token=token" ||
		mailer.m.Details[1].Value != "6 hours" {
		t.Fatalf("updated service mail = %+v", mailer.m)
	}
}

func TestRecoveryMailUsesConfiguredOriginAndLocalizedTemplates(t *testing.T) {
	config := servicemail.Config{
		Enabled: true, BrandName: "NeoCloud", PublicURL: "https://cloud.example.test",
		TokenTTLHours: 12, NotifyAccountChanges: true,
	}
	mailer := &captureMailer{}
	service := WithSender(config, mailer)
	neo := account.Account{Username: "neo"}
	reset := service.Messages("de-DE,de;q=0.9").Reset(neo, "https://cloud.example.test/api/auth/password/reset?token=reset-token")
	if reset.Subject != "Setze dein NeoCloud-Passwort zurück" || reset.ActionLabel != "Passwort zurücksetzen" ||
		reset.ActionURL != "https://cloud.example.test/api/auth/password/reset?token=reset-token" || reset.Details[1].Value != "12 Stunden" {
		t.Fatalf("unexpected localized reset mail: %+v", reset)
	}
	if err := service.SendPasswordChangedNotice(context.Background(), "neo", "neo@example.test", "en"); err != nil {
		t.Fatal(err)
	}
	if mailer.to != "neo@example.test" || mailer.m.Subject != "NeoCloud password changed" || mailer.m.ActionURL != "" {
		t.Fatalf("unexpected password-change notice: recipient=%q message=%+v", mailer.to, mailer.m)
	}
}

func TestEmailChangeConfirmationUsesConfiguredOriginAndNoticesBothStates(t *testing.T) {
	config := servicemail.Config{
		Enabled: true, BrandName: "NeoCloud", PublicURL: "https://cloud.example.test",
		TokenTTLHours: 24, NotifyAccountChanges: true,
	}
	mailer := &captureMailer{}
	service := WithSender(config, mailer)
	neo := account.Account{Username: "neo"}
	change := service.Messages("de-DE").Change(neo, "new@example.test", "https://cloud.example.test/api/auth/email/confirm?token=safe-token")
	if change.Subject != "Bestätige deine neue NeoCloud-E-Mail" || len(change.Details) != 3 || change.Details[1].Value != "new@example.test" {
		t.Fatalf("unexpected email-change confirmation: %+v", change)
	}
	requested := service.Messages("en").ChangeRequested
	if requested == nil {
		t.Fatal("account change notices are on, so the old address hears of the request")
	}
	if m := requested(neo, "new@example.test"); m.Subject != "NeoCloud email change requested" || !strings.Contains(m.Intro, "Nothing changes until the new address is confirmed") {
		t.Fatalf("unexpected request notice: %+v", m)
	}
	quiet := WithSender(servicemail.Config{Enabled: true, PublicURL: "https://cloud.example.test"}, mailer)
	if quiet.Messages("en").ChangeRequested != nil {
		t.Fatal("with account change notices off the old address is not told")
	}
	if err := service.SendEmailChangeNotice(context.Background(), "neo", "old@example.test", "new@example.test", "en"); err != nil {
		t.Fatal(err)
	}
	if mailer.to != "old@example.test" || mailer.m.Subject != "NeoCloud email changed" || !strings.Contains(mailer.m.Intro, "new@example.test") {
		t.Fatalf("unexpected completion notice: to=%q message=%+v", mailer.to, mailer.m)
	}
}

func TestSendRefusesWhileMailIsOff(t *testing.T) {
	mailer := &captureMailer{}
	service := WithSender(servicemail.Config{Enabled: false}, mailer)
	if err := service.Send(context.Background(), "neo@example.test", servicemail.Message{Subject: "x"}); !errors.Is(err, servicemail.ErrNotConfigured) || mailer.to != "" {
		t.Fatalf("send while off: %v, delivered to %q", err, mailer.to)
	}
}

func TestSendTestEmailGoesThroughTheNeoRouterMailbox(t *testing.T) {
	var path, auth, body string
	router := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		raw, _ := io.ReadAll(r.Body)
		path, auth, body = r.URL.Path, r.Header.Get("Authorization"), string(raw)
		_, _ = w.Write([]byte(`{}`))
	}))
	defer router.Close()
	connected := true
	service := New(servicemail.Config{Enabled: true, NeoRouterMailbox: "mb_send", BrandName: "NeoCloud"})
	service.SetNeoRouter(func(context.Context) (string, string) {
		if !connected {
			return "", ""
		}
		return router.URL + "/v1", "router-key"
	})
	if _, err := service.SendTestEmail(context.Background(), "admin@example.test", "en"); err != nil {
		t.Fatal(err)
	}
	if path != "/v1/mail/mailboxes/mb_send/send" || auth != "Bearer router-key" || !strings.Contains(body, "admin@example.test") || !strings.Contains(body, "NeoRouter mailbox is working") {
		t.Fatalf("path=%q auth=%q body=%s", path, auth, body)
	}
	// The connection is read on every send, and a config reload keeps it.
	service.SetConfig(servicemail.Config{Enabled: true, NeoRouterMailbox: "mb_send", BrandName: "NeoCloud"})
	connected = false
	if _, err := service.SendTestEmail(context.Background(), "admin@example.test", "en"); err == nil {
		t.Fatal("sent without a NeoRouter connection")
	}
}

func TestNeoRouterRefusalsAreToldApart(t *testing.T) {
	code := ""
	router := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusForbidden)
		_, _ = w.Write([]byte(`{"error":{"code":"` + code + `","message":"NeoRouter's own words."}}`))
	}))
	defer router.Close()
	service := New(servicemail.Config{Enabled: true, NeoRouterMailbox: "mb_send"})
	service.SetNeoRouter(func(context.Context) (string, string) { return router.URL + "/v1", "router-key" })
	for _, tc := range []struct{ code, language, want string }{
		{"EXTENSION_OFF", "en", "Email is turned off in NeoRouter."},
		{"EXTENSION_OFF", "de", "E-Mail ist in NeoRouter ausgeschaltet."},
		{"MAIL_NOT_ALLOWED", "en", "This app has no email access in NeoRouter."},
		{"MAIL_NOT_ALLOWED", "de", "Diese App hat in NeoRouter keinen E-Mail-Zugriff."},
		{"MAIL_PERMISSION", "en", "NeoRouter's own words."},
	} {
		code = tc.code
		if _, err := service.SendTestEmail(context.Background(), "neo@example.test", tc.language); err == nil || !strings.Contains(err.Error(), tc.want) {
			t.Errorf("%s in %s: %v", tc.code, tc.language, err)
		}
	}
}
