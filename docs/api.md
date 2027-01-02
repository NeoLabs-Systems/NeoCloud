# NeoCloud API

All endpoints live under `/api` and speak JSON unless noted. Errors look like
`{ "error": "Readable message", "code": "MACHINE_CODE" }`; branch on `code`.
A body that isn't valid JSON answers `400 INVALID_JSON`, one over 1 MB
`413 BODY_TOO_LARGE`, any other unreadable body `INVALID_BODY`; an unknown
`/api` path `404 NOT_FOUND`.
JSON answers are gzip- or brotli-compressed when the request's `Accept-Encoding`
allows it; file content, thumbnails and previews are always sent as stored.

## Authentication

| Client | How |
| --- | --- |
| Web app | Session cookie `neocloud.sid` from `/api/auth/login` or `/api/auth/register`. |
| Phone app (platform `android`/`ios`) | `Authorization: Bearer nc_…` from QR pairing, the device login or a password sign-in swapped for a token. A full client: everything a session reaches, account, settings, imports and admin (for an admin account) included. A handful of session-bound routes refuse it (see [Account](#account--apiaccount-session-or-phone)). |
| Lite (desktop) client, other tokens | `Authorization: Bearer nc_…` from the device login (below) or `POST /api/account/devices`. Reaches files, transfers, storage, sync, shares, members and vaults only; account, settings, imports, AI and NeoRouter answer `403 PHONE_REQUIRED`, admin `403 ADMIN_REQUIRED`. WebDAV app passwords reach WebDAV only (below); sent as a bearer token they answer `401`. |
| Share link visitors | No account: the link token in the path, plus an unlock cookie for password links. |
| Signers | No account: the signing link's token in the path, no cookie. |

Browsers on another origin must be listed in `ALLOWED_ORIGINS`; state-changing
requests from any other origin get `403 ORIGIN_NOT_ALLOWED`.

Node ids are UUIDs. `root` stands for the account's root folder wherever a
folder id is expected. A node of another account always answers `404`,
unless that account shared it (or a folder above it) with you: see
[Sharing with accounts](#sharing-with-accounts--session-or-bearer).

## Health — `GET /api/health` (no account)

`{ status: "ok" | "degraded", db: "ok" | "error", storage: "ok" | "error" }`,
`503` when not ok. Runs `SELECT 1` and checks that the data and storage
directories are writable; nothing else, so it is safe to poll (Docker's
HEALTHCHECK, load balancers, `neocloud start`). `GET /api/version` →
`{ name, product, version, go }`.

`GET /status` serves the public status page, which refreshes from
`/api/health` every minute.

While the server shuts down (up to 30 s), new uploads get
`503 SERVER_STOPPING` with `Retry-After: 30`; requests already running finish.

## Releases — `GET /api/public/releases` (no account)

The newest 100 NeoCloud releases for the download page, with GitHub's own keys:
`[{ tag_name, name, draft, prerelease, created_at, published_at, html_url, assets: [{ name, size, browser_download_url }] }]`.
The server asks GitHub at most every 10 minutes and keeps an older list when
GitHub does not answer; `502 RELEASES_UNAVAILABLE` while it has none.

## Auth — `/api/auth`

| Method | Path | Body | Notes |
| --- | --- | --- | --- |
| GET | `/status` | | `hasUser`, `registrationOpen`, `authenticated`, `user`, `email: { enabled, configured, signupConfirmationRequired, emailChangeConfirmationRequired }` (`enabled` = `configured` = an admin set up service mail, see [docs/email.md](email.md); everything mail related shows only then) |
| POST | `/register` | `{ username, email, password }` | First account becomes admin. `403 SIGNUP_DISABLED` while sign-up is off (`NEOCLOUD_ALLOW_SIGNUP=false`); the first account can always register. With service mail on and sign-up confirmation required (the default), every account but the first is created unconfirmed and the answer is `202 { success: false, requiresEmailConfirmation: true, email, message }` with no session; the link goes to `email`. If the mail can't be sent the account is removed again: `503 EMAIL_SEND_FAILED` |
| POST | `/login` | `{ username, password }` | `username` also takes the email. May answer `{ requiresTwoFactor: true }`. An account still waiting for its sign-up confirmation answers `403 EMAIL_NOT_CONFIRMED` with `requiresEmailConfirmation: true`, only after the right password (a wrong one is the usual `401`) |
| POST | `/login/2fa` | `{ code }` | TOTP or recovery code, within 10 minutes and at most 5 codes per password sign-in (then `401 TWO_FACTOR_ATTEMPTS_EXCEEDED` or `TWO_FACTOR_EXPIRED`: sign in with the password again) |
| POST | `/webauthn/login/options` | `{ username? }` | → `{ options }` for `navigator.credentials.get`. Without a username the browser offers any discoverable key (passkey). `409 NO_SECURITY_KEYS` while no key is registered on this host |
| POST | `/webauthn/login/verify` | `{ response }` | The assertion as JSON (base64url fields). Answers like `/login`, `{ requiresTwoFactor: true }` included: a key that verified the user (PIN or biometric) stands in for the second factor, a presence-only key does not |
| POST | `/logout` | | Ends the session and closes its socket.io connections |
| GET | `/me` | | |
| POST | `/email/resend` (10 / 15 min) | `{ account }` | Username or email. Always `200 { success: true, message }`, whatever `account` is, and no faster for one that exists. Mails a new confirmation link only to an account waiting for its sign-up confirmation, at most 3 per account per 15 minutes |
| POST | `/password/forgot` (10 / 15 min) | `{ account }` | Username or email. Always `200 { success: true, message }` (no faster for one that exists; mail off answers the same). Mails a reset link to an enabled account that has an email and is not waiting for its sign-up confirmation, at most 3 per account per 15 minutes |
| GET | `/email/confirm?token=` (60 / 15 min) | | HTML page with a "Confirm email" button. Spends nothing: mail scanners open links |
| POST | `/email/confirm` (8 / 15 min) | form `token` | Spends the link and answers an HTML page. Sign-up link: the address is confirmed. Email change link: the address is replaced (`409`, page "already used", if another account took it meanwhile; the link stays unspent). `400` page for an unknown, used or expired link |
| GET | `/password/reset?token=` (60 / 15 min) | | HTML page with the new-password form (`400` page for a link that is not live) |
| POST | `/password/reset` (8 / 15 min) | form `token`, `password`, `confirmPassword?` | Sets the password (same rules as sign-up; a password refused by them shows the form again with the reason and keeps the link). Spends the link, ends every session, device token and WebDAV app password of the account, clears its sign-in throttle, marks the address confirmed and mails a "password changed" notice. `429` page after 8 posts per 15 minutes per address |
| POST | `/qr-login/challenge` (60 / 15 min) | `{ requestMetadata? }` | QR sign-in, see below → `{ challengeId, pollToken, expiresAt, status: "pending", qrPayload, backendUrl }` |
| POST | `/qr-login/challenge/:id/status` (400 / 15 min) | `{ token, knownStatus? }` | → `{ challengeId, status, expiresAt, approvedAt, claimedAt }`. With `knownStatus` the request is held open (up to 25 s) until the status differs, and the answer carries `longPoll: true` |
| POST | `/qr-login/challenge/:id/cancel` (400 / 15 min) | `{ token }` | → `{ success: true }`; a pending or scanned code becomes `declined` |
| POST | `/qr-login/challenge/:id/claim` (40 / 15 min) | `{ token }` | Once approved: answers like `/login` and sets the session cookie. `409 QR_LOGIN_NOT_APPROVED` before, `QR_LOGIN_USED` after the first claim |

QR sign-in: a signed-out browser shows a code, the signed-in phone app scans
and approves it (`/api/account/qr-login/*`), and the browser claims a session.
`qrPayload` is
`neocloud://qr-login?v=1&backend=<origin>&challenge=<challengeId>&secret=<approve secret>`.
The browser keeps `pollToken`; the QR code carries the approve secret; only
the SHA-256 of each is stored. A code lives 2 minutes. `status` is `pending`,
`scanned` (the phone opened the preview; the answer then adds `scannedAt`,
`scannedBy: { label, platformLabel, deviceClass }`, `requestedDevice: { label }`
and `requestLocation: { label }`), `approved`, `claimed`, `declined` or
`expired`; an unknown poll token reads as `expired`. `requestMetadata`
(`deviceLabel`, `platformLabel`, `browserLabel`, `deviceClass`, `appMode`,
`platform`) labels the browser for the phone; otherwise it is read from the
User-Agent. Changing or resetting the password declines approved codes not
yet claimed.

Besides 20 tries per 15 minutes per address, `/login` and `/login/2fa` are
throttled per account, whatever address a try comes from (a name no account
has is throttled the same way). From the 5th failed password or code in 15
minutes each next try waits twice as long (2 s, 4 s, …); the 10th locks
sign-in until the oldest of those failures is 15 minutes old. A throttled try,
right or wrong, answers `429 LOGIN_LOCKED` with `Retry-After` and
`retryAfter` (seconds) in the body. A right password clears its own
failures; wrong second-factor codes count until a full sign-in succeeds.
A security key sign-in counts like a password try for the key's account.

A TOTP code is accepted once: a code of a time step the account already
used (at sign-in or any confirmation) is `INVALID_CODE`, so two prompts in
a row need two codes. A recovery code is used up by the first request that
gets it, even when two arrive at once.

Every place a signed-in account confirms its password or code again (the
`/api/account` routes taking `currentPassword` or `code`, and
`POST /api/admin/keys/master`) is throttled per account the same way, under
a key of its own: `429 LOGIN_LOCKED` with `Retry-After` and `retryAfter`.

Security keys: the relying party is the host of `PUBLIC_URL` when set, else
the origin the browser is on (this server or one in `ALLOWED_ORIGINS`); a key
only works on the host it was registered on. Each ceremony's challenge lives
in the session for 5 minutes and is spent by the first verify, right or
wrong (`400 SECURITY_KEY_CHALLENGE_EXPIRED`). Other codes:
`401 SECURITY_KEY_UNKNOWN`, `SECURITY_KEY_REJECTED` (bad signature, wrong
origin, or a signature counter that went backwards), `409 SECURITY_KEY_EXISTS`.
Both routes allow 40 requests per 15 minutes per address.

Passwords need at least 8 characters and a strength score of 3 of 4, and may
not contain the username or email, common words, repeated characters or
obvious sequences: `400 PASSWORD_TOO_SHORT` / `PASSWORD_WEAK` with the reason.

The `user` payload includes `storage`: `usedBytes`, `quotaBytes` (-1 = unlimited), `trashBytes`, `versionBytes`, `emailVerifiedAt` (when the address was confirmed through a mail link or by an admin, else `null`) and `pendingEmail` (the new address an email change is waiting for, else `null`).

Sign-in routes that finish a sign-in (`/login`, `/login/2fa`, `/webauthn/login/verify`, QR claim, and the device and security key logins of `/api/devices`) refuse an account waiting for its sign-up confirmation with `403 EMAIL_NOT_CONFIRMED`; the JSON body carries `requiresEmailConfirmation: true`. Mail links and pages are described in [docs/email.md](email.md); the pages are `no-store`, `noindex`, framing is refused and no token is logged.

## Account — `/api/account` (session or phone)

Every route takes a browser session or the phone app's device bearer token
(platform `android` or `ios`); other tokens get `403 PHONE_REQUIRED`. With a
phone token: `/sessions` marks no session `current`, `/devices` marks the
phone itself `current: true` and won't revoke it (`400 CURRENT_DEVICE`, the
app disconnects instead), a password change keeps the phone's token instead
of the session, and adding a security key answers `403 BROWSER_REQUIRED`
(the ceremony lives in the browser session and the web origin). The current
password and 2FA code are asked for exactly as with a session.

| Method | Path | Body |
| --- | --- | --- |
| GET | `/` | |
| GET | `/usage` | |
| GET | `/sessions` | → `{ sessions: [{ id, current, ipAddress, userAgent, createdAt, lastSeenAt, expiresAt }] }` (unknown values are `null`); session ids are account-scoped and current-session status is determined from the signed browser session |
| DELETE | `/sessions/:id` | Revokes another active session and deletes its persisted cookie session → `{ success: true, sessions }`; `400 CURRENT_SESSION` for this session, `400 INVALID_ID`, `404 NOT_FOUND` for an unknown, expired, revoked or other account's session |
| POST | `/sessions/revoke-all` | Sign out everywhere else: ends every other browser session (and socket), revokes every device token and WebDAV app password, voids approved device logins and open pairing codes, and revokes connected apps. The session or phone asking stays → `{ success: true, sessions }` |
| PUT | `/display-name` | `{ displayName }` |
| PUT | `/email` | `{ email, currentPassword, code? }` — asks for the password (and the code with 2FA on: `401 TWO_FACTOR_REQUIRED` / `INVALID_CODE`). With email-change confirmation on (service mail configured) → `{ user, emailChangePending: true, pendingEmail }`: a link goes to the new address, the old one gets a notice, and the address changes only when the link is opened. Otherwise → `{ user }` at once, the new address unconfirmed (`emailVerifiedAt: null`). `400 INVALID_EMAIL`, `409 EMAIL_TAKEN`, `401 WRONG_PASSWORD`, `429 RATE_LIMITED` (3 mails per 15 minutes), `503 EMAIL_SEND_FAILED` (nothing changed) |
| POST | `/email/resend` | | Sends the confirmation again: to `pendingEmail` when a change is waiting, else to the current address when it was never confirmed (a sign-up link only while the account still owes its sign-up confirmation; otherwise a link that confirms the address without holding sign-in) → `{ success: true, pendingEmail }`. `409 EMAIL_NOT_CONFIGURED`, `409 NOTHING_TO_CONFIRM`, `429`, `503 EMAIL_SEND_FAILED` |
| PUT | `/password` | `{ currentPassword, newPassword }` — signs out every other session (and closes their sockets), revokes every device token and WebDAV app password, and voids approved device logins and open pairing codes not yet redeemed. This session stays under a new id (a new `neocloud.sid` cookie); from a phone, the phone's token stays. With service mail on, a "password changed" notice goes to the account's address |
| POST | `/2fa/setup` | `{ currentPassword, code? }` → `{ otpauthUrl, manualKey, status }`. With 2FA already on, `code` (current TOTP or a recovery code) is required: `401 TWO_FACTOR_REQUIRED` / `INVALID_CODE` |
| POST | `/2fa/enable` | `{ code, currentCode? }` — `code` from the new secret; with 2FA already on, `currentCode` from the factor being replaced is required as well → `{ recoveryCodes, status }` |
| POST | `/2fa/disable` · `/2fa/recovery-codes` | `{ currentPassword, code }` |
| GET / DELETE | `/sessions` · `/sessions/:id` | Revoking a session also closes its socket.io connections |
| GET | `/security-keys` | → `{ securityKeys: [{ id, label, createdAt, lastUsedAt, transports, backedUp, rpId }] }`; `GET /` carries the same list |
| POST | `/security-keys/register/options` | `{ currentPassword, code? }` → `{ options }` for `navigator.credentials.create`. A key signs in on its own and is kept through password changes and sign-out-everywhere, so this asks for the password again, and a code when 2FA is on (`401 WRONG_PASSWORD`, `TWO_FACTOR_REQUIRED`, `INVALID_CODE`). At most 20 keys (`400 SECURITY_KEY_LIMIT`). Browser only: `403 BROWSER_REQUIRED` for a phone token (also `/register/verify`) |
| POST | `/security-keys/register/verify` | `{ response, label? }` → `{ success, credentials }`; `label` up to 48 characters, default "Security key N". Recorded in the admin audit log (`account.security_key_added`; removing one, `account.security_key_removed`) |
| PUT / DELETE | `/security-keys/:id` | `{ label }` to rename → `{ success, credentials }`; another account's key is `404` |
| GET / POST / DELETE | `/devices` · `/devices/:id` | `{ name, platform }`; the token is returned once. `GET` → `{ devices: [{ id, name, platform, createdAt, lastSeenAt, current }] }`; `DELETE` of the phone asking → `400 CURRENT_DEVICE` |; `devices[].wipe` is `null` or `{ requestedAt, eraseFiles, deliveredAt }` (devices asked to erase themselves stay listed until delivered, then for 30 days); `DELETE` of one still waiting to erase itself calls the wipe off |
| PATCH | `/devices/:id` (account limiter) | `{ name }` | Renames a signed-in device (trimmed, 1–80 characters, no control or invisible characters: `400 NAME_REQUIRED` / `NAME_INVALID` / `NAME_TOO_LONG`) → `{ device }` (with `current`). The device keeps its id and token. `404` for another account's, signed-out or unknown devices. Works for the phone asking too |
| POST | `/devices/:id/wipe` (10 / 15 min) | `{ eraseFiles?: boolean }` | Remote wipe of a lost client: revokes the token at once and stores a wipe marker. The next request that client makes with the dead token answers `401 { code: "DEVICE_WIPE_REQUESTED", eraseFiles }` exactly once (and emits `devices:wiped` to the owner's sockets), then the plain `401 UNAUTHORIZED`. → `{ device }`. Idempotent: asking again keeps the first request (a repeat after delivery changes nothing). `400 CURRENT_DEVICE` for the phone asking, `404` for another account's, WebDAV app-password or already signed-out device. Audit log: `device.wipe_requested`, `device.wipe_delivered`. A device that never reconnects never wipes |
| GET | `/devices/authorize/:userCode` | → `{ name, platform, createdAt, expiresAt }` of a pending device login |
| POST | `/devices/authorize/:userCode` | `{ approve: true\|false }` → `{ success: true }` |
| POST | `/export` (5 / min) | `{ currentPassword, code? }` → the account's data as a JSON download (`Content-Disposition: attachment`, `Cache-Control: no-store`), see below |
| POST | `/delete` (5 / min) | `{ currentPassword, code?, confirmUsername }` → `{ success: true }`; deletes the account with everything in it and ends this session or the phone's token (see below) |

The user code is accepted in any case, with or without the dash. Unknown,
expired or already decided codes answer `404 NOT_FOUND`; both routes allow 30
requests per 15 minutes per address.

QR sign-in, the phone side (session or bearer, 30 / 15 min, see
[Auth](#auth--apiauth)); each takes `{ challengeId, secret }` from the scanned
code:

| Method | Path | Extra body | Answer |
| --- | --- | --- | --- |
| POST | `/qr-login/resolve` | `{ scannerMetadata? }` (labels as in `requestMetadata`) | Marks the code `scanned` and returns the preview: `{ challengeId, status, requestedAt, expiresAt, scannedAt, approvedAt, claimedAt, scannedBy, requestedDevice: { label, platformLabel, browserLabel, deviceClass, userAgent, metadata }, requestLocation: { label, ipAddress } }`. A scanned code reads `pending` here |
| POST | `/qr-login/approve` | `{ approvalMetadata? }` | → the preview with `status: "approved"` |
| POST | `/qr-login/decline` | | → `{ success: true }` |

A wrong secret, an unknown or an expired code is `404 NOT_FOUND`; a declined
or cancelled one `409 QR_LOGIN_DECLINED`, a claimed one `409 QR_LOGIN_USED`,
and declining an approved one `409 QR_LOGIN_APPROVED`. The location is the
address the browser asked from; NeoCloud does no geo lookup.

QR pairing ([clients.md](clients.md#5-qr-pairing)), the web side:

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| POST | `/devices/pairing` (30 / 15 min) | `{ name?, platform? }` suggested for the phone | `{ code, expiresAt, server, qrPayload }` |
| GET | `/devices/pairing/:code` | | `{ status: "pending" }` · `{ status: "expired" }` · `{ status: "used", device: { id, name, platform } }` |

`code` is 43 base64url characters, single use and valid 5 minutes; only its
SHA-256 is stored. `qrPayload` is `neocloud://pair?server=<origin>&code=<code>`.
An account has at most 5 open (pending, unexpired) codes; one more is `429
TOO_MANY_PAIRING_CODES`. Another account's or an unknown code is `404
NOT_FOUND`. When a phone redeems a code, the account's web sessions get the
socket.io event `devices:paired` `{ device: { id, name, platform } }`.

## Device login — `/api/devices`

The OAuth-style device code flow from [clients.md](clients.md#1-device-login-oauth-style-device-code).

| Method | Path | Auth | Body | Answer |
| --- | --- | --- | --- | --- |
| POST | `/authorize` | none (30 / 15 min) | `{ name, platform }` | `{ deviceCode, userCode, verificationUrl, expiresIn: 600, interval: 3 }` |
| POST | `/token` | none (600 / 15 min) | `{ deviceCode }` | `428 AUTHORIZATION_PENDING` · `403 ACCESS_DENIED` · `410 EXPIRED_TOKEN` (also unknown or already used codes) · `200 { token, device: { id, name, platform }, user: { id, username } }` once |
| POST | `/pair` | none (30 / 15 min) | `{ code, name, platform }` (`name`/`platform` fall back to the web page's suggestion) | `200 { token, device: { id, name, platform }, user: { id, username } }` · `410 EXPIRED_TOKEN` for used, expired or unknown codes |
| POST | `/webauthn/options` | none (40 / 15 min) | `{ username? }` | Security key sign-in, see [clients.md](clients.md#10-security-key-sign-in) → `{ challengeId, origin, options }`; `options` are for `navigator.credentials.get`, `origin` is the public origin the key's `clientDataJSON` must name. `409 NO_SECURITY_KEYS` while no key is registered for this host |
| POST | `/webauthn/verify` | none (40 / 15 min) | `{ challengeId, response, name, platform }` | `200 { token, device: { id, name, platform }, user: { id, username } }` like `/token` · `200 { requiresTwoFactor: true, challengeId }` for a presence-only key on an account with 2FA · `400 SECURITY_KEY_CHALLENGE_EXPIRED` (unknown, used or older than 5 minutes; every challenge is spent by its first verify) · `401 SECURITY_KEY_UNKNOWN` · `401 SECURITY_KEY_REJECTED` (wrong origin, RP ID, challenge or signature) · `400 NAME_REQUIRED` |
| POST | `/webauthn/2fa` | none (40 / 15 min) | `{ challengeId, code }` | TOTP or recovery code within 10 minutes, at most 5 per sign-in → the token answer above · `401 INVALID_CODE` · `401 TWO_FACTOR_EXPIRED` (also after the fifth wrong code) · `429 LOGIN_LOCKED` |
| GET | `/me` | bearer only | | `{ device: { id, name, platform, createdAt, lastSeenAt }, user: { id, username, isAdmin }, quota: { used, limit } }`; `limit` -1 = unlimited |
| PATCH | `/me` | bearer only (60 / 15 min) | `{ name }` | The client renames itself (same rules as `PATCH /api/account/devices/:id`; lite tokens cannot reach `/api/account`) → `{ device: { id, name, platform, createdAt, lastSeenAt } }` |

`platform` is one of `windows`, `macos`, `linux`, `android`, `ios`, `lite`, `webdav` (an app password for WebDAV)
or empty. `verificationUrl` is `<PUBLIC_URL origin or request origin>/app/device?code=ABCD-EFGH`.

## Settings — `/api/settings` (session or phone)

`GET /` and `PUT /` with any of: `language` (`de`/`en`/`null`), `theme`
(`system`/`light`/`dark`), `fileView` (`list`/`grid`), `sortField`
(`name`/`size`/`modified`/`type`), `sortOrder` (`asc`/`desc`),
`showHiddenFiles`, `confirmDelete`, `uploadConflict` (`ask`/`replace`/`rename`),
and the AI keys ([docs/ai.md](ai.md)): `ai_opt_in` (boolean, default `false`),
`ai_model_text` · `ai_model_smart` · `ai_model_vision` · `ai_model_embedding`
· `ai_model_transcription` (`"auto"` or a `provider::model` id, default
`"auto"`), `ai_features` (an object of up to 32 booleans, default `{}`; a
missing key takes its default: `names`, `folders`, `tags`, `summaries` and
`newTags` default `true`, `onUpload`, `autoApplyHighConfidence` and
`newFolders` default `false`, see [AI](#ai--apiai-session-or-phone)),
`ai_naming_template` (1–200 characters, no slashes, default
`"{date} {issuer} – {subject}"`; placeholders `{date}` `{year}` `{month}`
`{issuer}` `{subject}` `{type}` `{amount}` `{currency}` `{original}`) and
`ai_skip_types` (`{ categories: [id], extensions: [ext] }`, default both
empty: file types every AI feature leaves alone; category ids from
`GET /api/ai/status` `fileTypes`, extensions lowercase without the dot, at
most 200). Unknown keys
answer `400 UNKNOWN_SETTING`, bad values `400 INVALID_SETTING_VALUE`.

`fileView`, `sortField` and `sortOrder` are the defaults. `folder_views`
(default `{}`) holds what was chosen per folder or page:
`{ <key>: { sort, dir, view, at } }`, the key a folder id, `root`, or one of
the pages `recent`, `favorites`, `shared`, `trash`, `search` (1–64 characters
of `A–Z a–z 0–9 _ : -`). `sort` is `name`/`size`/`modified`/`type`/`relevance`
(`relevance` for search results), `dir` `asc`/`desc`, `view` `list`/`grid`;
`at` (milliseconds) is set by the server. A PUT sends only the entries that
changed, without `at` (up to 500; `null` removes one), and they are merged
into what is stored, so devices don't overwrite each other's folders. At most
500 entries are kept; the least recently changed go first. Entries for
deleted folders are not removed until they age out.

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| GET | `/meta/models` | | `{ models: [model] }`, every kind this account can see (below) |
| GET | `/meta/ai-providers` | | `{ providers: [{ id, label, description, authentication, supportsApiKey, supportsBaseUrl, requiresBaseUrl, defaultBaseUrl, available, connected, healthy, credentialConfigured, baseUrlConfigured, baseUrl, customLabel, isByok, status, statusLabel, availabilityReason, modelCount, availableModelCount }] }`. A base URL from the server's environment is shown to admins only |
| GET | `/byok` | | `{ providers: [byokProvider] }`: the providers a person can bring a key for (not NeoRouter) |
| GET | `/byok/:providerId` | | `{ provider: byokProvider }` |
| PUT | `/byok/:providerId` | `{ apiKey, baseUrl?, label? }` | `{ success: true, configured: true }`. The key is stored encrypted and never shown again. `400 API_KEY_REQUIRED`, `400 BASE_URL_REQUIRED` (custom endpoint, Ollama), `400 INVALID_URL`, `400 URL_NOT_ALLOWED` (the address is or resolves to loopback/private/link-local, unless it is the admin's own address for that provider), `404 UNKNOWN_PROVIDER` |
| DELETE | `/byok/:providerId` | | `{ success: true, configured: false }` |
| POST | `/byok/:providerId/test` | `{ apiKey?, baseUrl? }` (empty: the saved setup) | `{ success: true, ok: true, message }` or `{ success: true, ok: false, error }`; lists the provider's models, stores nothing. Same `400`s as PUT |

PUT, DELETE and test share a limit of 30 per 15 minutes (`429 RATE_LIMITED`).

`byokProvider`: `{ id, label, description, supportsApiKey, supportsBaseUrl,
requiresBaseUrl, defaultBaseUrl, isCustomEndpoint, configured, baseUrl,
customLabel }` (`baseUrl`/`customLabel` only when it is the person's own).

`model`: `{ id: "provider::model", modelId, provider, label, kind:
"chat"|"embedding"|"transcription", createdAt, supportsTools, supportsVision,
purpose, priceTier: "free"|"cheap"|"medium"|"expensive"|null, inputCostPerM,
available, providerStatus, providerStatusLabel, isByok, byokLabel,
adminGranted }`. NeoRouter's auto models are `neorouter::auto:<profile>`
(plain auto is `auto:default`); one id can appear once per kind.

## AI — `/api/ai` (session or phone)

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| GET | `/status` | | `{ available, enabled, optedIn, roles: { text, smart, vision, embedding, transcription }, budget: { used, limit }, fileTypes: [{ id, extensions }] }`. Each role: `{ ready, model, source: "user"\|"neorouter"\|"auto"\|null, requestedUnavailable }`. `available`: the admin switch is on and some role has a model. While the switch is off no provider is asked and every role is `ready: false`. `budget`: this month's tokens and the account's limit (`null`: none). `fileTypes`: the categories `ai_skip_types` can name (`images`, `videos`, `documents`, `spreadsheets`, `presentations`, `archives`, `audio`, `code`, `other`; `other` is every extension in none of them) |
| PUT | `/folders/:id/excluded` | `{ excluded }` (boolean) | `{ node }` with `aiExcluded`. Owner only (another account's folder `404`); `400 NOT_A_FOLDER`, `400 ROOT_FOLDER`, `400 INVALID_VALUE`. Inherited by everything below the folder |

Errors AI features answer with: `403 AI_DISABLED` (admin switch off), `403
AI_NOT_OPTED_IN`, `429 AI_BUDGET_EXCEEDED`, `503 AI_MODELS_UNAVAILABLE` (no
model for the role), `502 AI_PROVIDER_ERROR`, `502 AI_BAD_JSON`, and for a
file `403 AI_VAULT` (vault content) or `403 AI_EXCLUDED` (inside an excluded
folder), `403 AI_FEATURE_OFF` (the person switched that feature off),
`422 AI_TYPE_SKIPPED` (the person left this file type out of AI).

### Suggestions, jobs, rules and summaries

Every id here is one of the account's own: another account's file,
suggestion or rule, and a file only shared with the caller, answer `404`.
Feature switches (`ai_features`): `names` (rename suggestions), `folders`
(move suggestions), `tags`, `summaries`, `onUpload` (new files get a job by
themselves), `autoApplyHighConfidence` (high-tier suggestions are applied at
once, listed as `applied`), `newTags` (tags beyond the ones the account
already has), `newFolders` (moves into a folder that doesn't exist yet).

A move into a new folder (`to: { id: null, parentId, name, path }`) is
suggested only once three files of the same job would go there, at most
three new folders per job, and is never high-tier: neither auto-apply nor
`accept-high` takes it. Nothing is created until it is accepted; the
folder is then created in the same transaction as the move and marked as
made by AI. While `newFolders` is off such suggestions turn `stale`.

| Method | Path | Body / query | Answer |
| --- | --- | --- | --- |
| GET | `/suggestions` | `kind` (`rename`,`move`,`tags`), `tier` (`high`,`medium`,`low` or `all`; default high,medium), `status` (default `pending`), each comma-separated; `nodeId`, `limit` (50, max 200), `offset` | `{ items: [suggestion], total, nextOffset, counts }`, newest first |
| GET | `/suggestions/counts` | | `counts`: `{ pending: { rename, move, tags, total }, high, highByKind: { rename, move, tags }, hiddenLow, proposals }` (pending high + medium per kind; high ones in all and per kind; low ones counted apart; open rule proposals) |
| POST | `/suggestions/:id/accept` | `{ value? }`: replaces the proposal: a name (rename), a folder id (move), a tag list (tags) | `{ suggestion }` with `status: "accepted"`. `409 AI_SUGGESTION_STALE` (the file changed; it is now `stale`), `409 AI_SUGGESTION_DECIDED`, `409 AI_TARGET_NOT_ALLOWED` (vault or excluded folder), `409 SHARE_BOUNDARY`, `409 AI_NEW_FOLDERS_OFF` (a move into a new folder while `newFolders` is off; it is now `stale`), `409 NAME_EXISTS` (a file has the new folder's name; nothing is created), `400 NAME_*`, `400 INVALID_VALUE` |
| POST | `/suggestions/:id/reject` | | `{ suggestion }` with `status: "rejected"` (pending or stale ones) |
| POST | `/suggestions/accept-high` | `{ kind? }` (comma-separated) | `{ accepted, failed: [{ id, code }] }`: every pending high-tier one |
| POST | `/suggestions/bulk` | `{ ids: [suggestionId], action: "accept"\|"reject" }` (1–1000 ids) | `{ done, failed: [{ id, code }] }`: each one decided as by its own accept or reject route; a failure (`NOT_FOUND`, `AI_SUGGESTION_STALE`, `AI_SUGGESTION_DECIDED`, …) doesn't stop the rest. `400 INVALID_ACTION`, `400 INVALID_REQUEST` |
| POST | `/suggestions/:id/undo` | | `{ suggestion }` with `status: "undone"`: an `accepted` or `applied` one is put back (name, folder or tags) if the file is still as it left it (a folder AI created for the move goes to the trash once it is empty), else `409 AI_UNDO_CONFLICT` (or `409 NAME_EXISTS` when the old name is taken); `409 AI_NOT_UNDOABLE` for other states |
| POST | `/jobs` | `{ nodeIds: [fileId] }` or `{ folderId }`, `kinds?: ["names","folders","tags"]` (default: every switched-on kind) | `202 { batchId, queued }`. `nodeIds` (1–1000 files): their names are suggested even when they already read well. `folderId`: a backfill of every file below it (at most 5000, else `413 TOO_MANY_FILES`) skipping vaults, excluded folders and file types in `ai_skip_types`, renaming only meaningless names. `403 AI_VAULT` / `AI_EXCLUDED` for a listed file, `400 NOT_A_FILE`, `400 INVALID_KINDS`, `400 INVALID_REQUEST`, `403 AI_FEATURE_OFF`, `403 AI_DISABLED` / `AI_NOT_OPTED_IN` |
| GET | `/jobs` | `batchId?` | `{ pending, running, done, skipped, failed, paused, batches: [{ id, createdAt, total, pending, done, skipped, failed }] }` (the last 10 requests, or the one asked for; unknown `404`). `paused`: why pending jobs wait (`AI_DISABLED`, `AI_NOT_OPTED_IN`, `AI_BUDGET_EXCEEDED`) or null. Finished jobs are kept 7 days |
| GET | `/rules` | | `{ rules: [rule] }`, in the order they are tried |
| POST | `/rules` | `{ name, match: { type?, issuer?, extension?, namePattern? }, targetFolderId, enabled? }` | `201 { rule }`. At least one condition (`400 INVALID_RULE`); the target must be the account's folder outside vaults and excluded folders (`409 AI_TARGET_NOT_ALLOWED`); at most 200 rules |
| PATCH | `/rules/:id` | any field of POST | `{ rule }` |
| DELETE | `/rules/:id` | | `{ success: true }` |
| GET | `/rules/proposals` | | `{ proposals: [{ id, type, issuer, targetFolderId, targetPath, accepts, name }] }`: after 3 accepted moves of the same type and issuer into one folder, unless such a rule exists or it was dismissed |
| POST | `/rules/proposals/:id` | `{ name? }` | `201 { rule }` matching type and issuer |
| DELETE | `/rules/proposals/:id` | | `{ success: true }`: not offered again |
| POST | `/files/:id/summary` | `{ refresh? }` | `{ summary, model, etag, createdAt, cached }`. Kept per content (`etag`) until `refresh: true`. Smart role (images: vision). `422 AI_NO_CONTENT`, `422 AI_TYPE_SKIPPED`, `400 NOT_A_FILE`, plus the AI errors above |
| GET | `/cleanup/folders` | | `{ aiCreated: [folder], recent: [folder] }`, each `{ id, name, path, createdAt }`: empty folders AI created (anywhere), and other empty top-level folders created in the last 7 days. Only empty ones (nothing live inside), never a vault or a shared folder; at most 500 each |
| POST | `/cleanup/folders` | `{ ids: [folderId] }` (1–500) | `{ removed, failed: [{ id, code }] }`: each moves to the trash if it is still on one of the two lists, else `NOT_EMPTY_OR_NOT_ALLOWED`. `400 INVALID_REQUEST` |

`POST /jobs` and `POST /files/:id/summary` share a limit of 300 per 15
minutes (`429 RATE_LIMITED`).

`suggestion`: `{ id, nodeId, kind, from, to, reason, confidence (0–1), tier,
status, source: "ai"|"rule", ruleId, model, createdAt, decidedAt, node }`.
`from`/`to`: a file name (`rename`), `{ id, path }` (`move`; a new folder
is `{ id: null, parentId, name, path }` and is created on accept), a tag
list (`tags`). `node`: the file now, with `path`, or null once deleted.
Tiers: `high` ≥ 0.85 (rules always), `medium` ≥ 0.6, `low` below (hidden by
default). Statuses: `pending`, `accepted`, `rejected`, `applied` (auto-apply),
`undone`, `stale` (the file got new content, or another name for a rename,
another folder for a move, or went to the trash).

`rule`: `{ id, name, match: { type, issuer, extension, namePattern },
targetFolderId, targetPath, enabled, createdAt }`. `type` and `issuer`
compare case-insensitively with what the extraction found, `extension`
without the dot, `namePattern` is a glob (`*`, `?`) over the whole name.

Applying goes through the normal file operations: the change journal and
`files:changed` as for any rename or move, `conflict: rename` for name
clashes. Whenever counts change the account's sockets get **`ai:suggestions`**
with `counts` as payload.

### Duplicates

Plain duplicate finding, no AI: it works whether AI is on or off, for the
signed-in account's own live files (no vault, no trash).

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| GET | `/duplicates` | | `{ groups: [group], pending, hashed, total }`, the most space to free first (at most 500 groups), from what is known now. Exact groups are always complete. `total`: the account's photos that can be compared; `hashed` of them are, `pending` not yet. The server hashes photos in the background, independent of this page and of AI, at low priority, soon after they are uploaded or changed. Ask again every few seconds while `pending` is above 0 |
| POST | `/duplicates/dismiss` | `{ nodeIds: [fileId] }` (2–1000) | `{ success: true }`: "Not duplicates", a group whose files are all among these isn't listed again. Another account's file `404`, `400 INVALID_REQUEST` |

`group`: `{ kind: "exact"|"similar", similarity (percent), items: [{ node,
size, takenAt?, width?, height?, keep }] }`. `exact`: the same content (the
SHA-256 etag), any file type. `similar`: photos whose 64-bit perceptual hash
(dHash of a 9×8 grayscale thumbnail) differs in at most 3 bits (about 95 %);
exact copies appear there once. `node` carries `path`. `keep` marks the one
to keep: the oldest copy (exact) or the largest picture (similar). Removing
the others uses `DELETE /api/nodes/:id` (the trash), so it can be undone.

## NeoRouter — `/api/neorouter` (session or phone)

"Connect NeoRouter" with NeoRouter's device sign-in. `scope` is `server` (the
server's connection, admins only, else `403 ADMIN_REQUIRED`) or `user` (the
person's own, stored like a BYOK key). Roles: `chat`, `embeddings`,
`transcription`, `images`.

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| GET | `/` | | `{ roles, isAdmin, server, user }`. A connection: `{ connected, address, roles, offer: { roles: { chat: n, … }, notAllowed: { … } } \| null, reachable }`; non-admins get `server: { connected }` only |
| POST | `/connect` | `{ scope, address }` | `{ id, url, userCode }`: open `url` (NeoRouter's approval page) and compare `userCode`. `400 INVALID_SCOPE`, `400 NEOROUTER_BAD_ADDRESS`, `400 NEOROUTER_UNREACHABLE`, `400 NEOROUTER_NOT_A_ROUTER` (something else answered); a `user` address on a private network that isn't the server's own NeoRouter `400 URL_NOT_ALLOWED` |
| GET | `/connect/:id` | | `{ status: "pending"\|"completed"\|"failed", error }`; only to the account that started it, and a finished result only once (then `404`) |
| PUT | `/:scope/roles` | `{ roles: [...] }` | `{ roles }` (unknown roles dropped) |
| DELETE | `/:scope` | | `{ success: true }` |

`POST /connect`, `PUT` and `DELETE` share a limit of 30 per 15 minutes.

## Files

| Method | Path | Body / query | Notes |
| --- | --- | --- | --- |
| GET | `/folders/:id/children` | `sort, order, limit, cursor` (or `offset`) | Folders first. Returns `folder`, `path` (breadcrumbs), `items`, `total`, `nextCursor` |
| POST | `/folders` | `{ parentId, name, conflict? }` or `{ parentId, path: "a/b/c" }` | `path` creates missing folders and returns the deepest |
| GET | `/nodes/:id` | | Node plus breadcrumbs |
| PATCH | `/nodes/:id` | `{ name?, parentId?, conflict? }` | Rename and/or move |
| POST | `/nodes/:id/copy` | `{ parentId?, name?, conflict? }` | Defaults to "name (1)" beside the original. Copies share storage. A vault folder inside a copied folder is left out with its contents (the vault itself can't be copied: `409 VAULT_BOUNDARY`). More than `NEOCLOUD_MAX_COPY_NODES` (50 000) files and folders: `413 COPY_TOO_LARGE`, nothing copied |
| DELETE | `/nodes/:id` | | To the trash |
| GET | `/files/:id/versions` | | |
| POST | `/files/:id/versions/:version/restore` | | |
| GET | `/search` | `q, type, after, before, minSize, maxSize, parentId, limit` | `{ items: [node + path] }`, see below |
| GET | `/recent` | `by=opened\|modified, limit` | `{ items: [node + path + lastOpenedAt] }`, see below |
| PUT · DELETE | `/nodes/:id/favorite` | | Marks / unmarks; answers the node. DELETE also works on a trashed node |
| GET | `/favorites` | | `{ items: [node + path + favoritedAt] }`, most recently marked first |
| POST | `/nodes/:id/opened` | | `204`. Records that the account opened the node (Quick Access) |
| GET | `/trash` | | `{ items: [node + originalPath + expiresAt] }` |
| POST | `/trash/:id/restore` | | Back to its folder, or the root if that is gone |
| DELETE | `/trash/:id` · `/trash` | | Delete for good |

`conflict` is `fail` (default, `409 NAME_EXISTS`), `rename` (`name (1)`) or
`replace` (files: new version; folders: reuse the existing one).

An account holds at most `NEOCLOUD_MAX_NODES` (1 000 000) files and folders,
trash included. Anything that would create more (new folders, uploads,
copies, imports, WebDAV) answers `507 NODE_LIMIT`. `POST /folders`,
`PATCH /nodes/:id` and `POST /nodes/:id/copy` are rate-limited per account:
600 per minute together, copies also 100 per 15 minutes (`429 RATE_LIMITED`).

Every node carries `vaultId` (null outside a vault) and, in everything the
account itself reads (listings, node, search, recent, favorites, trash,
storage, the result of rename/move/copy/upload/restore), `favorite: bool`
and `shared: bool` (shared with at least one other account). The sync feeds
(`/api/sync/*`) leave both out; members of a shared folder never see
`shared`. A file that is the result of a signing document also carries
`signed: true` and `signedDocumentId` (the document's id, for its progress page; both absent otherwise). Nodes read outside the sync feeds also carry `aiExcluded: bool`
(the folder was excluded from AI by its owner, see
[AI](#ai--apiai-session-or-phone); it applies to everything below it too). They also carry
`aiTags` (the AI tags the owner accepted, `[]` when none) and `aiMeta` (what
the extraction found in the current content, null when nothing or the
content changed since: `{ date, dateSource: "content"|"exif"|"filename"|"modified",
issuer, subject, type, amount, currency, tags, language, summary, caption,
confidence: { date, issuer, subject, type, amount, tags }, overall, model }`).
Members of a shared folder see neither.

**Paging.** `limit` defaults to 500, at most 2000. While more follow,
`nextCursor` is a string to pass back as `cursor` (with the same `sort` and
`order`, else `400 INVALID_CURSOR`); it is `null` on the last page. Pages are
keyset-based: every sort (`name`, `size`, `modified`, `type`; `asc`/`desc`)
is a total order (ties by name, then id), so items added or removed meanwhile
never shift or repeat a page. `offset` still works without a cursor.

**Search.** Every word of `q` must appear in the name (case-insensitive),
or in the node's AI tags and extracted words (issuer, subject, type,
caption); such matches rank with the rest.
Ranking: exact name (or exact name without extension), then names starting
with `q`, then names with a word starting with `q` (after a space, `-`, `_`,
`.` or `(`), then the rest; within each, most recently modified first. `q`
may be empty when a filter is set; with neither the answer is empty.
Filters, all optional and combined with AND:

- `type`: `image`, `video`, `audio`, `document`, `pdf`, `archive` or
  `folder`; several comma-separated mean any of them (`400 INVALID_TYPE`).
  Files are grouped by MIME type and extension (`document` is text, Office,
  OpenDocument, RTF, JSON/XML, Pages/Numbers/Keynote, EPUB; `pdf` is
  separate).
- `after`, `before`: ISO dates on `modifiedAt`; `after` inclusive, `before`
  exclusive (`400 INVALID_DATE`).
- `minSize`, `maxSize`: bytes, inclusive (`400 INVALID_SIZE`).
- `parentId`: only nodes below that folder, at any depth (`404` if not the
  account's live folder).
- `limit`: default 100, at most 500.

`path` on search, recent, favorites and storage results is the folder the
node sits in, like the trash's `originalPath`: `"/Photos/2026"`, `"/"` for
the root.

**Recent.** `by=opened` (default): files the account opened
(`POST /nodes/:id/opened`), most recent first, filled up with the most
recently modified files never opened. `by=modified`: by modification time
only. `limit` default 50, at most 200. `lastOpenedAt` is null for files never
opened; anything else is `400 INVALID_PARAM`.

**Trash.** `expiresAt` is when the retention policy
(`trashRetentionDays`) deletes the item for good, in the same UTC format as
the other timestamps; null when trash is kept until emptied by hand.

Search, recent files and duplicates leave vault nodes out; the favorites list
leaves out nodes inside a vault but lists a vault's own folder. Moving or copying across a vault's border, copying a
vault folder, or restoring a vault file whose vault folder is in the trash
answers `409 VAULT_BOUNDARY`.

## Vaults — `/api/vaults` (session or bearer)

End-to-end encrypted folders; the crypto is in [clients.md](clients.md#4-vault-folders-end-to-end-encrypted).

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| POST | `/` | `{ parentId, name, salt, iterations, wrappedKey, conflict? }` | `201 { id, folderId, salt, iterations, wrappedKey, createdAt, updatedAt, folder }`. `conflict`: `fail` (default, `409 NAME_EXISTS`) or `rename` ("name (1)") |
| GET | `/:id` | | `{ id, folderId, salt, iterations, wrappedKey, createdAt, updatedAt }` |
| PUT | `/:id/key` | `{ wrappedKey, salt, iterations }` | the vault as above |
| GET | `/conversions/:folderId` | | Whether a plain folder can become a vault: `{ folderId, name, parentId, files, folders, bytes, vaultBytes, freeBytes, cursor, problems }`. `vaultBytes` is what the encrypted copy takes, `freeBytes` the room left (null when unlimited), `cursor` the change-journal position for `replace`. `problems` (empty when it may go ahead): `ROOT`, `IN_VAULT` (a vault or inside one), `CONTAINS_VAULT`, `SHARED` (members on it, on anything in it or on a folder above), `PUBLIC_LINK` (a live link, likewise), `QUOTA` (`freeBytes < vaultBytes`) |
| POST | `/:id/replace` | `{ folderId, cursor }` | After the client has uploaded the folder's files encrypted into vault `:id`: in one transaction the folder goes to the trash and the vault folder takes its name and parent. `{ folder, trashedId }`. `409 VAULT_SOURCE_CHANGED` when anything below the folder changed after `cursor` (check again and upload what changed), `409 VAULT_CONVERT_REFUSED` when a problem other than `QUOTA` appeared, `409 VAULT_BOUNDARY` when the vault sits inside the folder, `400 INVALID_CURSOR` |

`salt` is 16 bytes and `wrappedKey` 60 bytes (standard base64), `iterations`
an integer from 600 000 to 10 000 000; anything else is `400
VAULT_PARAMS_INVALID`. Vaults created earlier with fewer iterations keep
working (`GET` returns them as stored); clients re-wrap with `PUT …/key` and
at least 600 000 after the next unlock. Vaults don't nest (`409 VAULT_BOUNDARY`). Nodes created
in a vault folder (folders, single and resumable uploads, copies) inherit its
`vaultId`. Vault files have no thumbnail or preview (`404`).

## Photos — `/api/photos` (session or phone)

The account's own photos and videos (`image/*` except SVG and icons,
`video/*`), newest first by when they were taken: EXIF `DateTimeOriginal`
or the date a phone or camera wrote into the movie (`dateSource: "exif"`),
else the capture or creation date the client sent with the upload
(`client`), else the date in the file name (`IMG_20260312_101010.jpg`,
`filename`), else the client's modification date (`mtime`), else only the
upload time (`upload`: the date is unknown). `takenAt` is that
wall-clock time, `"YYYY-MM-DDTHH:MM:SS"` with no time zone; the first 10
characters are the day the photo belongs to. Vault files, trashed files and
files shared with the account are never listed.

| Method | Path | Query | Answer |
| --- | --- | --- | --- |
| GET | `/` | `cursor?`, `day?` (`YYYY-MM-DD` or `unknown`), `limit?` (1–500, default 200) | `{ items: [photo], nextCursor }` |
| GET | `/summary` | | `{ total, pending, unknown, days: [{ date, count }], months: [{ month, count }] }`, newest first |

- The timeline has three parts, listed in this order: first the `pending`
  items whose file wasn't read yet (`provisional: true`; their date is a
  guess and may still move), then the dated items by day, newest first,
  then the `unknown` items with no date of their own (`dateUnknown: true`,
  `takenAt` is the upload time). `days` and `months` count only the dated
  items; `total = pending + sum(days) + unknown`. A guess never counts as
  a day, so a fresh upload is never filed under today.
- A photo: `{ id, takenAt, dateSource, provisional, dateUnknown, kind:
  "photo"|"video", width, height, durationSeconds, name, parentId, mime,
  size, etag, favorite }`. `dateSource`: `exif`, `client`, `filename`,
  `mtime` or `upload`. `width`,
  `height` (as displayed, EXIF rotation applied) and `durationSeconds` are
  `null` until the file was read, and for formats NeoCloud can't read.
- Pages continue from `nextCursor` (opaque; `null` on the last page) and are
  as fast at the end of a long timeline as at the start. `day` starts the
  page at the newest item of that day instead, for jumping there (`unknown`:
  at the first item without a date); it is ignored when `cursor` is set. `400 INVALID_CURSOR`, `INVALID_DAY`,
  `INVALID_LIMIT`.
- New uploads show at once, provisional, with a date from the client, the
  file name or the upload time; a background task then reads each file once
  (EXIF, the movie header) for its real date and size, settles the date and
  makes its `square` thumbnail. Items indexed before `dateSource` existed get
  one worked out on the server's first start: a date that is still the
  upload time becomes `upload` (date unknown).
- Thumbnails: `GET /api/files/:id/thumbnail?size=square&v=<etag>`. Videos
  have no thumbnail.

## Notes — `/api/notes` (session or phone)

Notes are Markdown files under the account's `/Notes` folder, a subfolder is
a notebook, and `tags`, `pinned`, `archived` and `color` live in the file's
YAML frontmatter ([notes.md](notes.md)). Notes in a vault (an encrypted
notebook) are never read by these routes; another account's note id answers
`404`.

A **card** is `{ id, title, notebook, snippet, checklist: { done, total }, tags, pinned, archived, color, size, modifiedAt, revision }`;
a **note** is a card plus `body` (the Markdown without the frontmatter).
`color` is one of `default`, `red`, `orange`, `amber`, `green`, `teal`,
`blue`, `purple`, `gray`.

| Method | Path | Body / query | Answer |
| --- | --- | --- | --- |
| GET | `/` | `q?` (title, text, tags), `tag?`, `notebook?` (`''` for none), `archived?` (`true` lists the archive) | `{ rootId, notes: [card], notebooks: [path], encryptedNotebooks: [{ vaultId, folderId, name }], tags: [{ name, count }] }`, pinned first, then newest. `rootId` is the `/Notes` folder (null before the first note); `encryptedNotebooks` are vault folders under it, whose notes the app reads and writes itself through the file and vault routes. |
| POST | `/` | `{ title?, body?, notebook?, tags?, pinned?, color? }` | `201` note. No title: the first line of the text. A taken title gets ` (2)`. |
| GET | `/:id` | | note |
| PATCH | `/:id` | `{ body?, title?, notebook?, tags?, pinned?, archived?, color?, baseRevision? }` | note. `title` renames the file, `notebook` moves it (made when missing). A stale `baseRevision` → `409 CONFLICT`. Frontmatter keys NeoCloud doesn't use are kept. |
| DELETE | `/:id` | | `{ trashed: true }` (the note goes to the trash) |
| POST | `/notebooks` | `{ name }` | `{ name, created }` (idempotent) |
| POST | `/root` | | `{ id }`: the `/Notes` folder, made when missing (the parent for a new encrypted notebook, `POST /api/vaults`) |
| POST | `/:id/ai` | `{ action, selection?, question? }` | `{ text, model }`, `{ title, model }` or `{ tags, model }` |

AI actions: `summarize`, `actionItems` (a `- [ ]` checklist), `improve`,
`shorten`, `continue`, `ask` (needs `question`), `title`, `tags` (up to five,
preferring tags already in use). They work on `selection` when it is sent,
else on the whole note, and never change the note. They need AI on for the
account and the `summaries` feature (`AI_DISABLED`, `AI_NOT_OPTED_IN`,
`AI_FEATURE_OFF`, `AI_VAULT`, `AI_EXCLUDED`); an empty note answers
`422 AI_NO_CONTENT`. Rate limited (120 calls per window).

## Share links — `/api/shares` (session or bearer)

| Method | Path | Body / query | Answer |
| --- | --- | --- | --- |
| POST | `/` | `{ nodeId, mode?, expiresAt?, password?, maxDownloads?, maxUploadBytes?, note? }` | `201` share |
| GET | `/` | `?nodeId=` | `{ shares: [share] }`, links not revoked, newest first. With `nodeId`: only that node's links still usable (not expired, not used up) |
| PATCH | `/:id` | `{ mode?, expiresAt?, password?, maxDownloads?, maxUploadBytes?, note? }` | the share; the token and URL stay |
| DELETE | `/:id` | | revokes the link |

A share is `{ id, token, url, nodeId, nodeName, nodeType, mode, allowUpload,
expiresAt, expired, hasPassword, note, maxDownloads, downloadCount,
exhausted, maxUploadBytes, uploadedBytes, createdAt }`; `url` is
`<origin>/s/<token>`.

- `mode`: `view` (default; browse and download), `view_upload` (also
  upload) or `upload_only` (upload into the folder without seeing it). The
  older `allowUpload: true` is still accepted and means `view_upload`;
  `allowUpload` in the answer is `mode !== "view"`. Upload modes need a
  folder (`400 NOT_A_FOLDER`); anything else is `400 INVALID_MODE`.
- `expiresAt`: an ISO date in the future (`400 INVALID_EXPIRY`).
- `password`: 8 to 200 characters (`400 PASSWORD_TOO_SHORT` /
  `PASSWORD_TOO_LONG`). Setting, changing or clearing it signs out every
  visitor who unlocked the link and resets its unlock throttle.
- `maxDownloads`: 1 to 1 000 000 downloads (`400 INVALID_MAX_DOWNLOADS`).
  A download is a file fetched with `?download=1` or a ZIP; inline views and
  `HEAD` don't count. A counted download sets a 12-hour `nc_share_continue`
  cookie scoped to that file; a Range request that starts past byte 0 (suffix
  ranges resolved first) and carries it resumes the download uncounted. Any
  other `?download=1` request, including a Range that covers byte 0, is a new
  download. When `downloadCount` reaches it the link answers `410
  SHARE_EXHAUSTED` (`exhausted: true`); only a download already under way
  (with its cookie) may finish its Range requests.
- `maxUploadBytes`: what visitors may upload through the link in total
  (`400 INVALID_SIZE`); none by default (only the owner's quota applies).
  Over it: `413 SHARE_UPLOAD_LIMIT`. With a limit set, uploads must send
  `Content-Length` (`411 LENGTH_REQUIRED`): the size is reserved before the
  body is read, so parallel uploads can't together go past it, and a failed
  upload gives it back. `uploadedBytes` is what came in so far (reservations
  of uploads in progress included).
- `note`: up to 500 characters shown to visitors (`400 NOTE_TOO_LONG`),
  trimmed; empty means none.

In `PATCH`, only the fields present change; `null` clears `expiresAt`,
`password`, `maxDownloads`, `maxUploadBytes` and `note`. Another account's
link, or a revoked one, is `404`. The root can't be shared (`400
ROOT_IMMUTABLE`), vault nodes neither (`409 VAULT_NOT_SHAREABLE`).

## Sharing with accounts — session or bearer

Files and folders can be shared with other accounts on the same server. A
share is permanent unless the owner sets `expiresAt`, and the member is
named only by their exact email address or username: there is no account
search, list or suggestion anywhere in the API.

**Owner side** (only the node's owner; anyone else gets `404`):

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| POST | `/api/nodes/:id/members` | `{ recipient, permission?, expiresAt? }` | `201` member |
| GET | `/api/nodes/:id/members` | | `{ members: [member] }`, oldest first |
| PATCH | `/api/nodes/:id/members/:memberId` | `{ permission?, expiresAt? }` | the member; `expiresAt: null` clears it |
| DELETE | `/api/nodes/:id/members/:memberId` | | `{ success: true }`; access ends at once |

A member is `{ id, nodeId, recipient, displayName, permission, createdAt,
expiresAt, expired }`. `recipient` is what the owner typed; `displayName` is
the member's display name (null when they set none). The member's email or
username is never sent unless the owner typed it.

- `recipient`: an email address (has an `@`) or a username, matched exactly,
  case-insensitively (`400 INVALID_RECIPIENT` when empty or over 254
  characters). An unknown account, the owner's own account and an account
  that can't receive shares all answer the same `404 RECIPIENT_NOT_FOUND`.
  `POST` is limited to 30 per account in 15 minutes (`429 RATE_LIMITED`).
- `permission`: `read` (default) or `write` (`400 INVALID_PERMISSION`).
  Files can only be shared `read` (`400 WRITE_NEEDS_FOLDER`).
- `expiresAt`: an ISO date in the future (`400 INVALID_EXPIRY`); none by
  default. An expired member stays listed (`expired: true`) but has no access.
- The root can't be shared (`400 ROOT_IMMUTABLE`), vault folders and vault
  contents neither (`409 VAULT_NOT_SHAREABLE`). The same account twice on
  one node is `409 ALREADY_MEMBER`. An unknown member id is `404
  MEMBER_NOT_FOUND`.

**Member side:**

| Method | Path | Answer |
| --- | --- | --- |
| GET | `/api/shared-with-me` | `{ shares: [{ id, permission, ownerName, sharedAt, expiresAt, node }] }`, newest first |
| DELETE | `/api/shared-with-me/:id` | leaves the share; access ends at once |

`ownerName` is the owner's display name, or their username without one.
Shares whose node is in the owner's trash, or that expired, are left out.

**What a member can do** with a shared node and everything below it, through
the usual [Files](#files) and [Transfers](#transfers) routes and the same
node ids:

| | read | write |
| --- | --- | --- |
| `GET /folders/:id/children`, `GET /nodes/:id`, content (with Range), thumbnail, preview, ZIP | yes | yes |
| Upload (single or resumable) into a folder, `POST /folders` | | yes |
| Rename, move within the share, copy, `DELETE /nodes/:id`, `POST /trash/:id/restore` | | yes |

- Writes land in the owner's tree: they count against the owner's quota and
  node limit and show up in the owner's sync feed. A read member's write is
  `403 SHARE_READ_ONLY`.
- Breadcrumbs (`path`) start at the shared folder, and the shared node's
  `parentId` is `null`. `favorite` is always `false`. Vault folders inside a
  shared folder are left out of listings, `total` and ZIPs, and answer
  `404`.
- The shared node itself can't be renamed, moved or deleted by a member
  (`403 SHARE_ROOT_IMMUTABLE`); leave the share instead.
- Moves stay inside the shared folder (`409 SHARE_BOUNDARY` across its
  border, in either direction). A copy across it is a real copy owned by,
  and charged to, the account that receives it (`413 QUOTA_EXCEEDED`,
  `413 COPY_TOO_LARGE`, checked before anything is written; files are then
  copied one by one, so a failure midway keeps what was copied). Vault
  nodes are never copied out.
- `POST /trash/:id/restore` works for a node trashed directly inside a folder
  the member can write to; it goes back there. Listing and emptying the trash
  stay the owner's.
- A member's resumable upload belongs to the owner and can only be continued
  by that member while they may still write to its folder.
- A ZIP holds either your own nodes or nodes of one other owner
  (`400 ZIP_MIXED_OWNERS`).
- Owner-only, `404` for members: versions (and `?version=` on content),
  members, share links, vaults, favorites, `POST /nodes/:id/opened`, search,
  recent files, trash listing, sync and WebDAV. A member can't re-share.

**Live updates.** Members get the socket event `files:changed` with the
folder ids they can see when a shared folder changes, like the owner.
Adding, changing or removing a member, and leaving, send `shares:changed`
(no payload) to the member and, on leaving, to the owner.

## Public share access — `/api/public/shares/:token` (no account)

The page for people is `GET /s/:token`. Every node id is checked to lie inside
the shared subtree, live and outside any vault; anything else is `404`.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/` `?folderId=` | `{ share: { name, type, size, mode, allowUpload, expiresAt, hasPassword, sharedBy, host, note, uploadBytesLeft }, node, path, items }` (`uploadBytesLeft`: room left under the link's `maxUploadBytes`, `null` without a cap; the public page uses it for a file request's limits line). `path` runs from the shared folder down to `folderId`; `items` is empty for a file link and for `upload_only` |
| POST | `/unlock` | `{ password }` → `{ success: true }` and a 1-hour `nc_share_unlock` cookie scoped to the link's path. 20 / 15 min per address, plus the per-link throttle below |
| GET | `/files/:nodeId/content` `?download=1` | Range, `If-None-Match`, `HEAD`, sandbox CSP as for owners. Counts as a download only with `download=1` |
| GET | `/zip` `?folderId=` | the shared folder (or a folder inside it, or the shared file) as ZIP; vault folders are left out. Counts as a download (a `HEAD` does not) |
| PUT | `/upload?name=&folderId=` | raw body, only in `view_upload` and `upload_only` (`403 UPLOAD_NOT_ALLOWED`). Never replaces: a taken name becomes `name (1)`. Answers the new item; on an `upload_only` link just `{ name, size }` with the name as sent. Counts against the owner's quota (`413`) and the link's `maxUploadBytes`. Optional `X-Content-SHA256`. 100 / 15 min |

`sharedBy` is the owner's username, `host` the host name the link points to
(`PUBLIC_URL`, or the one the request came in on). On an `upload_only` link,
listing a folder inside it, downloads, ZIPs and uploads into a subfolder
answer `403 SHARE_UPLOAD_ONLY`. Uploads are single requests; the public route
has no resumable parts.

**Unlock throttle (per link).** Wrong passwords are counted per link over 30
minutes. From the 5th on, the next try has to wait 2 s, then 4 s, 8 s, …
after the last one; the 10th locks the link until the oldest of them is 30
minutes old. A try that comes too early is `429 SHARE_LOCKED` with a
`Retry-After` header and `retryAfter` (seconds) in the body, and is not
counted. The right password clears the count.

Errors: unknown link `404 NOT_FOUND`, revoked `410 SHARE_REVOKED`, expired
`410 SHARE_EXPIRED`, used up `410 SHARE_EXHAUSTED`, password needed `401
SHARE_PASSWORD_REQUIRED`, wrong password `401 SHARE_PASSWORD_INVALID`.
Reads allow 600 requests per 15 minutes per address.

## Signing — `/api/signing` (session or phone)

E-signature requests; see [signing.md](signing.md) for the flow and the security
model. Everything is scoped to the owner: another account's document, party or
field id answers `404 NOT_FOUND`. Times are ISO strings. Areas are
`{ page, x, y, w, h }` with `page` counted from 0 and the rest fractions (0..1)
of the displayed page, origin top left. 1500 requests / 15 min per address;
creating, importing, turning pages, sending and duplicating 200.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/capabilities` | `{ formats: { pdf, image, office }, ocr, maxSourceBytes, maxPages, maxParties, maxFields, email: { configured } }`; `office` is true only when LibreOffice is available, `ocr` when field detection reads scanned pages (tesseract and pdftoppm), `email.configured` when an admin set up service mail (see [email.md](email.md)): without it signing stays link-only |
| POST | `/documents` | `{ nodeId, title?, locale? }` → `201 { document, parties, fields, warnings }`. Freezes the file (PDF, image or, when possible, office document) and adds one party. `warnings` has `FORM_FIELDS_FLATTENED` when the PDF has form fields (the final file flattens them; an existing digital signature in the source is lost). Errors: `404` (not yours, trashed), `400 VAULT_FILE`, `NOT_A_FILE`, `PDF_ENCRYPTED`, `INVALID_PDF`, `TOO_MANY_PAGES` (over 300), `CONVERSION_UNAVAILABLE`, `CONVERSION_FAILED`, `INVALID_IMAGE`, `413 DOCUMENT_TOO_LARGE` (over 50 MB), `QUOTA_EXCEEDED`, `415 UNSUPPORTED_TYPE` |
| GET | `/documents` `?status=&limit=&cursor=` | `{ items: [{ id, title, status, parties: [{ id, name, color, status }], pageCount, expiresAt, createdAt, updatedAt, completedAt, finalNodeId, sourceNodeId }], nextCursor }`, newest activity first, `limit` 1–100 (50) |
| GET | `/documents/:id` | `{ document, parties, fields }`. `document`: `id, title, status, signingOrder, locale, expiresAt, pageCount, pages, sourceNodeId, sourceName, finalNodeId, snapshotSha256, finalSha256, consentVersion, message, reminderDays, finalizeError, createdAt, updatedAt, sentAt, completedAt, canceledAt`. Party: `id, position, name, color, email, isSelf, status, hasLink, linkHint, openedAt, consentedAt, completedAt, declinedAt, declineReason, signerName, delivery` (`delivery`: `{ status: queued\|sent\|skipped\|no_email\|failed, lastSentAt, attempts, errorCode, lastError, remindersSent, nextReminderAt }`, worked out from the outbox; `errorCode`: `SMTP_UNREACHABLE\|SMTP_REJECTED\|INVALID_ADDRESS\|RATE_LIMITED\|UNKNOWN`, `lastError` a short sentence for it in the document's language, never the mail server's text). Sending and reminding answer `403 EMAIL_NOT_VERIFIED` or `429 MAIL_QUOTA_EXCEEDED` (docs/email.md). Field: `id, partyId, type, name, required, readonly, defaultValue, prefs, areas, position`. Link URLs are never returned here |
| PUT | `/documents/:id` | `{ title?, signingOrder? (preserved\|random), expiresAt? (future, ≤ 365 days, or null), locale? (en\|de) }`; draft, or sent and still unopened (`409 DOCUMENT_LOCKED`) |
| DELETE | `/documents/:id` | draft, completed, declined, expired or canceled (`409 INVALID_STATE` otherwise). Deletes values and the frozen copy; the signed file stays in the library |
| PUT | `/documents/:id/fields` | `{ fields: [{ id?, partyId, type, name?, required?, readonly?, defaultValue?, prefs?, areas, detected? }] }` replaces the list (max 500; ids of existing fields are kept, others get new ones) → `{ fields }`. `detected` is the role detection found a field as (absent for one placed by hand; leaving it out keeps what is stored). Types: `text number date phone checkbox radio select multiple cells signature initials stamp image file heading`. `400 INVALID_FIELD` |
| PUT | `/documents/:id/parties` | `{ parties: [{ id?, name, email?, color?, isSelf? }] }` (1–20), draft only; parties left out are removed with their fields → `{ document, parties, fields }`. `isSelf`: the owner signs this party (at most one; its email defaults to the owner's; bound to the owner's account; never mailed). `400 INVALID_PARTY` |
| POST | `/documents/:id/import-fields` | draft only: adds what field detection finds as new fields of the first party: the PDF's form fields and the places its pages mark for a signature, initials, date, name, place, labelled text or a check box ([signing.md](signing.md#preparing-the-pages)). Body (all optional) `{ roles?: [signature\|initials\|date\|name\|place\|text\|checkbox\|radio\|select\|multiple\|cells], minConfidence? (0–1, default 0.5) }` keeps only those roles and the more certain finds. Form fields already filled in or read-only, and finds that would cover a field already there, are skipped → `{ imported, detected: [{ id, role, confidence, source: form\|layout\|scan }], fields }` (`fields` is every field of the document). `400 INVALID_REQUEST`, `409 DOCUMENT_LOCKED` |
| POST | `/documents/:id/rotate` | `{ angle: 90\|180\|270\|-90 (any multiple of 90 but 0), pages?: [0-based page numbers] }` (no `pages`: all) turns pages clockwise; draft, or sent and still unopened (`409 DOCUMENT_LOCKED`). The frozen PDF is replaced by one with the new `/Rotate` (a new `snapshotSha256`, `pages` with the turned sizes), boxes on turned pages move with them, the audit trail gets `pages_rotated` `{ pages, angle, previousSha256, sha256 }` → `{ document, parties, fields }`. `400 INVALID_REQUEST`, `409 SNAPSHOT_CHANGED` (turned meanwhile), `413 QUOTA_EXCEEDED` |
| POST | `/documents/:id/send` | body (all optional) `{ message? (plain text, ≤ 1000), deliverEmail? (default true), reminderDays? (0 off, 2, 3, 5, 7, 14) }` → `{ document, parties, fields, links: [{ partyId, url }], delivery: [{ partyId, status }] }`. The only time the URLs exist (`<origin>/app/sign/<token>`). With service mail configured and `deliverEmail` not false, parties with an address are mailed: everybody at once for `random`, only the first for `preserved` (the next gets "your turn" when its predecessor signs); `delivery.status`: `queued` (in the outbox), `skipped` (waiting its turn, the owner, mail off or not configured), `no_email`. `400 PARTY_WITHOUT_FIELDS`, `EXPIRY_IN_PAST`, `INVALID_REQUEST`; `409 ALREADY_SENT` |
| POST | `/documents/:id/parties/:partyId/remind` | `{ message? }` (≤ 1000) → `202 { delivery: { partyId, status: 'queued' } }`. At least 24 hours between two reminders to a party, at most 5 (automatic ones count). `409 PARTY_NOT_ACTIVE` (finished, declined, waiting for its turn, the owner, link off, document not out for signing), `400 NO_EMAIL`, `503 EMAIL_NOT_CONFIGURED`, `429 REMINDER_TOO_SOON` (`retryAfter` seconds, also the `Retry-After` header), `429 REMINDER_LIMIT` |
| POST | `/documents/:id/remind-all` | `{ message? }` → `202 { results: [{ partyId, status: 'queued' }\|{ partyId, status: 'skipped', code, retryAfter? }] }`, one entry per waiting party that has an address; `503 EMAIL_NOT_CONFIGURED` |
| POST | `/documents/:id/parties/:partyId/open-as-owner` | the owner signs this party themselves: marks it `isSelf`, binds it to the account, no mail → `{ url }` (`/app/sign/<grant>`, a [grant](#signing-for-account-holders)). `409 INVALID_STATE` (not sent yet), `LINK_REVOKED`, `SELF_PARTY_EXISTS`, `ALREADY_CLAIMED` |
| POST | `/documents/:id/quick-sign` | the owner signs a draft themselves in one step (200 per 15 min): `{ signerName, timezone?, tzOffsetMinutes?, fields: [{ type: signature\|initials\|date\|text\|checkbox, areas, prefs?, value?, imageId?, image?, method?, text? }] }` (1–50 fields). `signature`/`initials` take `imageId` (a picture of the caller's signing profile) or `image` (base64 PNG or JPEG, re-encoded) with `method` (`draw\|type\|upload`, `text` for `type`); `date` takes `value` as `YYYY-MM-DD`, `text` a non-empty `value`, `checkbox` `value: true` (an unticked box is left out). The draft's parties and fields are replaced by the owner as its only party (`isSelf`) and these fields; it is then sent without mail, opened, consented to with `signerName`, filled and completed, so the audit trail and the signed file (sealed, saved beside the original) are those of any request → `{ document, parties, fields }` with `document.status` `finalizing`. A refusal before sending (`400 INVALID_FIELD`, `INVALID_VALUE`, `INVALID_IMAGE`, `INVALID_UPLOAD`, `INVALID_REQUEST` for the name, `404` for another account's draft or picture, `409 ALREADY_SENT` when it is no draft) leaves the draft as it was; a failure after it (`413 QUOTA_EXCEEDED`, `UPLOAD_LIMIT`) cancels and deletes the document |
| POST | `/documents/:id/parties/:partyId/link` | new link, the old one stops working (and the party's account grants end); the party must agree again (values filled in stay) → `{ partyId, url, delivery? }` (`delivery` when mail is on: the invitation goes out again with the new link). `409 INVALID_STATE`, `PARTY_FINISHED` |
| POST | `/documents/:id/parties/:partyId/revoke` | turns the link off → `{ party }` |
| POST | `/documents/:id/cancel` | sent / in progress only; every link then shows `canceled` |
| POST | `/documents/:id/duplicate` | new draft with the same pages, parties and fields → `201` |
| POST | `/documents/:id/finalize` | tries a `finalizing` document's signed file again now (it is also retried on its own with growing pauses) |
| GET | `/documents/:id/pdf` | the frozen PDF (Range) |
| GET | `/documents/:id/preview-values` | `{ values: { fieldId: value } }`; uploads are `{ kind: 'image'\|'file', … }`, images come from `/values/:fieldId/image` |
| GET | `/documents/:id/values/:fieldId/image` | the entered image (PNG) |
| GET | `/documents/:id/events` | `{ events: [{ id, type, partyId, at, ip, userAgent, data, prevHash, hash }], verify: { chainValid, count, head, brokenAt? } }` |
| GET | `/documents/:id/audit.json` | the whole record as a download |
| GET | `/documents/:id/final?certificate=0\|1` | the signed PDF (a library file too); `404 FINAL_UNAVAILABLE` when moved to trash, replaced or not made yet. `certificate=0` gives the same file without the appended certificate pages (original page count, own digital seal; named `<name> (signed, no certificate).pdf`, `(signiert, ohne Protokoll)` in German), built on the first request and cached; `1` or absent is the full file; anything else `400 INVALID_REQUEST`. Range and HEAD work for both. Each download is logged (`final_downloaded`, `data.certificate: false` for the clean one), once per person, variant and minute |
| GET | `/nodes/:nodeId/clean` | the clean variant (as above) through the signed file's library node: `404` unless the node is the live result of one of the caller's signing documents (another account's node, a normal file, trash or a replaced file all answer `404`) |

Document status: `draft sent in_progress finalizing completed declined expired
canceled`. Party status: `pending waiting opened completed declined`. Socket
event `signing:updated { documentId, status }` goes to the owner's sessions on
every change (`status: "deleted"` after a delete); phones poll.

### Signing for account holders

A signer who has an account on the instance gets a profile, a prefill, an
inbox and a copy of the signed file in their cloud (docs/signing.md). The
routes below take a browser session or the phone app (not a desktop token) and
act on the caller's own account; another account's party or image id answers
`404`.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/profile` | `{ displayName, email, phone, presets: [{ id, label, value }], autoFill, autoSave, saveFolderId, notifyOnEachSignature, signatures: [{ id, kind, method, label, isDefault, createdAt }] }`. Until saved, name and email come from the account; `autoFill` and `autoSave` are true, `notifyOnEachSignature` false, `saveFolderId` null (the automatic "Signed documents" folder in the root, made on demand, never in a vault) |
| PUT | `/profile` | the fields named in the body are replaced, the rest stays (`signatures` is read-only here): `displayName` ≤ 120, `email`, `phone` ≤ 40, `presets` (≤ 30, `label` ≤ 60 and different, `value` ≤ 500, an unknown `id` is replaced), the three switches, `saveFolderId` (a live folder of the caller that is not in a vault, or null) → the profile. `400 INVALID_PROFILE`, `INVALID_FOLDER` |
| POST | `/profile/images` `?kind=signature\|initials&method=draw\|type\|upload&label=&default=0\|1&text=` | raw PNG body (re-encoded, ≤ 8 MB in; `text` for `method=type`) → `201` the image as listed above. At most 5 per kind (`409 IMAGE_LIMIT`); the first of a kind is its default. `400 INVALID_IMAGE`, `413 UPLOAD_TOO_LARGE`, `QUOTA_EXCEEDED` |
| GET | `/profile/images/:id` | the picture (PNG), owner only |
| PUT | `/profile/images/:id` | `{ label?, isDefault? }` → the image; one default per kind |
| DELETE | `/profile/images/:id` | removes it and its storage; the newest of its kind becomes the default when it was one |
| POST | `/claim` | `{ token, apply?, preview?, today? }` (`preview: true` only lists what would be filled and binds and writes nothing; the party's link token; a grant token works too; 60 per 15 min per account) binds the party to the account → `{ partyId, documentTitle, prefill: [{ fieldId, name, type, source: 'profile', value? \| imageId? }], canPrefill, applied: [fieldId] }`. `prefill` covers the party's own empty, writable fields without a sender default, only while the party is `ready` and `autoFill` is on: signature and initials from the default saved image (that suits the field's allowed methods), a date field set to fill itself with `today` (`YYYY-MM-DD`, else today in UTC), text-like fields by their name against name, first/last name, email, phone and the presets' labels (case, accents and punctuation ignored, English and German synonyms such as Adresse/Address, Firma/Company, Titel/Title), each checked like a typed value. `apply: true` writes them (before consent; finishing still needs it) and never overwrites; calling again changes nothing. `409 ALREADY_CLAIMED`; an unknown token `404 NOT_FOUND` |
| GET | `/inbox` `?status=todo\|done` | `{ items: [{ documentId, partyId, title, creatorName, status, expiresAt, sentAt, completedAt, finalAvailable, savedNodeId? }], counts: { todo } }` for the parties bound to the caller or whose email is the caller's **verified** email. `status`: `ready waiting completed declined expired canceled`; `todo` lists `ready` and `waiting`, `done` the rest; `counts.todo` counts `ready`. `savedNodeId` is the copy in the caller's cloud |
| POST | `/inbox/:partyId/open` | → `{ url }` = `/app/sign/<grant>` for a party the caller is entitled to (`404` otherwise; 60 per 15 min). The party's own token is never returned |
| GET | `/inbox/:partyId/final` `?certificate=0\|1` | The signed PDF for a party the caller holds (bound to the account, or its address is the caller's **verified** email), once the whole document is `completed` (`404 FINAL_UNAVAILABLE` before, `404` for any other party, likewise when another account holds it). Same `Content-Disposition` names, `Range` and `ETag` as the public `/final`; the download is audited (`final_downloaded`). Grants die when their party signs, so the signer's success card uses this route after a grant session |

Grants: the public routes below accept a grant token wherever they accept the
party's token, with the same permissions. A grant is 256 random bits (only the
SHA-256 is stored), lives 60 minutes, binds the party to its account on first
use (`claimed`, `grant_used` in the trail) and is deleted when the party
completes, the document is declined, canceled or expires, or the link is
replaced or turned off; the inbox opens a new one to see the result. Socket
events to the account: `signing:inbox { documentId, status, counts: { todo } }`
whenever a request it is entitled to changes, and `signing:saved { documentId,
nodeId }` when the signed file was copied into its cloud.

## Public signing — `/api/public/sign/:token` (no account)

The token (256 bits; or a [grant token](#signing-for-account-holders)) is the only credential. No cookie is read or set; answers
carry `Cache-Control: no-store`, `X-Robots-Tag: noindex` and
`Referrer-Policy: no-referrer`. An unknown, malformed, revoked or replaced
token is one and the same `404 NOT_FOUND`. Limits per 15 min: 600 reads and
300 writes per address, 500 per token, and 60 answers of `404` per address,
then `429 RATE_LIMITED`. The page for people is `/app/sign/<token>`.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/` | `{ state, document, party, parties, fields, myValues, turn, result? }`. `state`: `ready waiting completed declined expired canceled`. A closed state (`declined expired canceled`) answers only `{ state, document: { locale }, party }`. `document`: `title, pageCount, pages, locale, expiresAt, consentText, consentVersion`. `party`: `id, name, color, status, consentedAt, signerName` (the caller's own). `progress`: `{ done, total }`, counts of completed and all parties: a signer never gets the names, emails or colours of the others. `fields`: the party's own (`own: true`) plus other parties' filled or read-only ones (`own: false`, with `value`). `myValues`: stored value or the sender's default. `turn`: `{ canSign, waitingCount? }` (`waitingCount`, only while waiting: how many parties must sign first). The first look at a ready turn records `opened` |
| GET | `/pdf` | the frozen PDF (Range); not while `waiting` (`409 NOT_YOUR_TURN`) |
| POST | `/consent` | `{ accepted: true, signerName, timezone?, tzOffsetMinutes? }` → `{ consentedAt, signerName }` |
| PUT | `/fields/:fieldId` | `{ value }` (`null` clears); only the party's own, non-read-only fields while `ready` and after consent. `400 INVALID_VALUE` → `{ value }` as stored |
| POST | `/fields/:fieldId/upload` | raw body (not multipart): an image for `signature initials stamp image` (re-encoded as PNG, ≤ 8 MB in; query `method=draw\|type\|upload` and `text=` for typed signatures), any file for `file` (≤ 10 MB; `name=` query, `Content-Type` kept) → `201 { value }`. `413 UPLOAD_TOO_LARGE`, `UPLOAD_LIMIT`, `QUOTA_EXCEEDED`; `400 INVALID_IMAGE`, `INVALID_UPLOAD` |
| GET | `/values/:fieldId/image` | an own image, or one of a party that has completed |
| POST | `/complete` | checks required fields and consent, finishes the party, opens the next turn or starts finalizing → `{ state: 'completed', finalAvailable }`. `400 FIELDS_INCOMPLETE` with `fieldIds`; repeating is harmless |
| POST | `/decline` | `{ reason? }` (≤ 500 chars) → `{ state: 'declined' }`; the document ends declined |
| GET | `/result` | `{ state, finalAvailable }` |
| GET | `/final?certificate=0\|1` | the signed PDF once the whole document is completed (`404 FINAL_UNAVAILABLE` before); `certificate=0` the same without the certificate pages, as for the owner |

Write errors: `409 NOT_YOUR_TURN`, `ALREADY_COMPLETED`, `DOCUMENT_CLOSED`,
`CONSENT_REQUIRED`.

## Storage — `/api/storage` (session or bearer)

| Method | Path | Answer |
| --- | --- | --- |
| GET | `/breakdown` | `{ total, files, trash, versions, byType: [{ type, bytes, count }], byFolder: [{ id, name, bytes }], largest: [node + path] }` |
| GET | `/duplicates` | `{ groups: [{ sha256, size, reclaimable, nodes: [node + path] }], reclaimable }` |

`total` is what counts against the quota (each stored blob once); `files`
the live files' sizes (a copy counted again); `trash` and `versions` as in
the account usage. `byType` covers live files by the search types
(`image`, `video`, `audio`, `document`, `pdf`, `archive`) plus `other` and
`vault`, biggest first. `byFolder` lists the root's folders by the live
files below them; files directly in the root are `{ id: <root id>, name: "" }`.
`largest` is the 20 largest live files outside vaults.

Duplicates are live files outside vaults with the same SHA-256 content, empty
files left out; at most 200 groups, the biggest saving first. `reclaimable`
(per group and in total) is what deleting all but one would free: copies made
in NeoCloud already share one stored blob and free nothing.

## Transfers

**Single request** — `PUT /api/upload?parentId=&name=&conflict=` with the
file as the raw body. Optional headers: `X-Content-SHA256` (verified, `422
CHECKSUM_MISMATCH`), `If-Match: "<etag>"` with `replace` (`412
ETAG_MISMATCH` if the file changed meanwhile), and the file's own dates on
the device for Photos: `X-File-Created` (when the photo was taken or the
file created) and `X-File-Modified` (last changed). Each is ISO 8601,
ideally with the device's offset (`2026-03-12T10:10:10+01:00`; the
wall-clock time is kept as written), or epoch milliseconds (read in the
server's time zone). Dates that can't be read, from before 2 January 1970
or more than a day ahead are ignored, never an error. They belong to this
content: a later version without them drops them.

**Resumable** (recommended above ~16 MB):

1. `POST /api/uploads` `{ parentId, name, size, conflict?, sha256?,
   createdAt?, modifiedAt? }` (the dates as `X-File-Created` /
   `X-File-Modified` above, which are taken here too) →
   `{ id, partSize, partCount, receivedParts }`. The size is reserved
   against the quota.
2. `PUT /api/uploads/:id/parts/:index` with exactly `partSize` bytes (the
   last part: the rest). Any order, repeat freely.
3. `GET /api/uploads/:id` shows which parts arrived (resume after a drop).
4. `POST /api/uploads/:id/complete` `{ baseEtag? }` → the file node.
   While one complete runs, another complete or a cancel of the same upload
   answers `409 UPLOAD_COMPLETING`; once it is done, `404 UPLOAD_NOT_FOUND`.
5. `DELETE /api/uploads/:id` cancels. An upload expires 24 h after its last part arrived (or after it was created, before any part).
   A part still arriving when its upload is cancelled answers
   `404 UPLOAD_NOT_FOUND` and is discarded.

**Retries** — with `conflict=rename` and a declared SHA-256 (the header, or
`sha256` of a resumable upload), a file of the same name with that very
content is taken as this upload sent again after its answer was lost: the
answer is that file (`201`), nothing is stored twice and no `name (1)`
appears. Other content under the name, or no declared hash, still gets a
free name.

**Already there?** — `POST /api/uploads/check` `{ parentId, sha256, size }`
→ `{ exists }`: whether a live file with that content (SHA-256, any case,
and size in bytes) is in the folder or any folder below it. Camera upload
asks before each photo, so photos it sent before are not sent again, even
after they were sorted into subfolders or its records were lost. `400
INVALID_HASH` / `INVALID_SIZE`; a folder of a share uses the owner's tree.

**Almost the same photo there?** — `POST /api/uploads/similar`
`{ hash }` or `{ hashes: [...] }` (up to 200; each the 64-bit dHash of the
photo as 16 hex characters, made like Review › Duplicates: oriented, white
behind transparency, grayscale, resized to 9×8 with Lanczos-3, each bit set when a pixel is
brighter than its right neighbour, rows top to bottom, most significant bit
first) → `{ matches: [{ hash, nodeId, similarity }] }`, one entry per asked
hash that has an own photo (not in a vault or the trash) at most 3 bits apart
(≥ 95 %); `similarity` in percent. Only photos already hashed can match;
asking starts hashing the rest in the background. Session or phone token
(`403 PHONE_REQUIRED` for desktop tokens). `400 INVALID_HASH` /
`TOO_MANY_HASHES`. Camera upload skips matched photos unless its "skip
similar" setting is off; against a server without this route (404) it uploads
normally.

`413 QUOTA_EXCEEDED` or `413 FILE_TOO_LARGE` when it does not fit.
`507 DISK_FULL` when the server's storage disk would drop below
`NEOCLOUD_MIN_FREE_DISK` (default 1 GiB): single uploads, parts, completing
a resumable upload and uploads into share links.

**Download** — `GET /api/files/:id/content?download=1&version=N`. Supports
`Range` (206/416), `If-None-Match` (304) and `HEAD`. HTML, SVG and other
active types are always sent as attachments; every response carries a
sandbox CSP. A file whose stored data is missing or fails authentication
answers `500 FILE_UNREADABLE` before any byte is sent; damage further into a
file can only cut the transfer short, never deliver altered bytes.

**Thumbnail** — `GET /api/files/:id/thumbnail?size=256|1024|square&v=<etag>`:
WebP of an image, cached after the first request. `256` and `1024` fit the
image into that many pixels; `square` is a 320 × 320 centre crop for photo
grids, made ahead of time for the Photos timeline. Answers carry the ETag
and `Cache-Control: private, max-age=86400`; when `v` is the file's current
`etag` the URL names one content, so it is `private, max-age=31536000,
immutable`. `415 PREVIEW_UNAVAILABLE` for other types, `404` for vault files
(also for the document preview).

**Document preview** — `GET /api/files/:id/preview`: a PDF of an Office file
(needs LibreOffice on the server; see SECURITY.md for how the converter is
confined). `GET /api/capabilities` says whether the
server can: `{ imageThumbnails, officePreview, fullTextSearch, ocr }` (`fullTextSearch` is the admin switch for content search; `ocr`: text in pictures is recognised when tesseract is installed and `NEOCLOUD_OCR` is not false).

**ZIP** — `GET /api/download/zip?ids=a,b,c` streams folders and files as one archive.

## Sync

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/sync/tree` | Every live node with its relative `path`, plus the journal `cursor` |
| GET | `/api/sync/changes?cursor=&limit=` | `{ changes: [{ seq, op, nodeId, node }], cursor, hasMore }`. `cursor=latest` answers `{ changes: [], cursor: <newest seq>, hasMore: false }`, to start following from now |
| GET | `/api/sync/watch?cursor=` | Authenticated Server-Sent Events: `ready` supplies the starting cursor; `sync:changed` signals that `/api/sync/changes` has advanced; `shares:changed` invalidates the current account's shared-with-me list; grant-scoped `files:changed` carries only folder IDs the account can currently access. Fresh connections start at the journal head; reconnects accept `Last-Event-ID`. The stream sends keepalives and closes after five minutes. |

`op` is `create`, `update`, `rename`, `move`, `trash`, `restore` or `delete`.
`node` is the node as it is now (null once deleted for good). A trashed folder
takes its whole subtree with it. File `etag` is the SHA-256 of the content.

The web app also receives a socket.io event `files:changed` `{ folderIds }`.

## Imports — `/api/imports` (session or phone)

Imports from hosts that resolve to a private, loopback or link-local address
are admin-only (`403 IMPORT_HOST_BLOCKED`) unless `NEOCLOUD_IMPORT_ALLOW_PRIVATE=true`.

Copies a Nextcloud account or any WebDAV folder into NeoCloud, in the
background. The contract is [clients.md §7](clients.md#7-imports-nextcloud-and-other-webdav-servers).

| Method | Path | Body | Notes |
| --- | --- | --- | --- |
| POST | `/imports/test` | `{ source, url, username, password, sourcePath? }` | → `{ ok, files, bytes, error?, code? }`. Rate-limited (20 per 15 min per address). Writes nothing |
| POST | `/imports` | `{ source: "nextcloud"\|"webdav", url, username, password, sourcePath?: "/", targetFolderId?, includeFavorites?: true }` | `201 job`, queued at once. Rate-limited together with resume (20 per 15 min per address) |
| GET | `/imports` | | `{ items: [job] }`, newest first |
| GET | `/imports/:id` | | job |
| POST | `/imports/:id/pause` | | queued/scanning/running → `paused`; keeps the password |
| POST | `/imports/:id/resume` | `{ password? }` | paused/failed/cancelled → `queued`. `password` is required once the job has ended (`400 PASSWORD_REQUIRED`). Failed files are tried again |
| POST | `/imports/:id/cancel` | | → `cancelled`, password wiped |
| DELETE | `/imports/:id` | | Only `done`, `failed` or `cancelled` (`409 IMPORT_STATE`); imported files stay |

- `url`: Nextcloud's base address (`https://cloud.example.com`, a pasted
  `…/index.php/apps/files` is cut back); the importer reads
  `/remote.php/dav/files/<username>/` and falls back to `/remote.php/webdav/`
  when that is 404. For `webdav`, the WebDAV folder URL itself. Credentials in
  the URL are refused (`400 INVALID_URL`).
- `password` should be a Nextcloud app password. It is stored with
  `encryptValue` and set to NULL when the job is done, failed, cancelled or
  deleted; it never appears in a response.
- `targetFolderId` defaults to a folder `Nextcloud` (`WebDAV import`) in the
  root, reused when it exists, so running the same import again skips what is
  there. A folder inside a vault is refused (`409 VAULT_BOUNDARY`); another
  account's folder is `404`.
- job: `{ id, source, url, username, sourcePath, targetFolderId, targetPath,
  includeFavorites, status, totalFiles, totalBytes, doneFiles, doneBytes,
  skippedFiles, failedFiles, errors: [{ path, message }], startedAt,
  finishedAt, createdAt }`. `status` is `queued|scanning|running|paused|done|failed|cancelled`.
  `doneFiles` counts imported and skipped files (`skippedFiles` is the
  skipped part); totals grow while the job is `scanning`. `errors` holds the
  last 50, oldest first; `path` `"/"` is about the job itself.
- `/test`: `files` is the number of entries directly in `sourcePath`,
  `bytes` the folder's total size as the server reports it (Nextcloud's
  `oc:size`), else the sum of those entries. `ok: false` comes with `error`
  and a `code`: `REMOTE_AUTH_FAILED`, `REMOTE_FORBIDDEN`, `REMOTE_NOT_FOUND`,
  `REMOTE_RATE_LIMITED`, `REMOTE_ERROR`, `REMOTE_UNREACHABLE`,
  `REMOTE_NOT_WEBDAV`, `REMOTE_TOO_MANY_REDIRECTS`.

Behaviour: one job runs at a time per account, with 2 downloads in parallel,
each streamed straight into an encrypted blob. Folders are listed with
PROPFIND `Depth: 1`, breadth-first. Redirects are followed (credentials only
to the same origin: scheme, host and port); 429 and 5xx are retried with backoff (`Retry-After`
honoured), 401 once. Folder structure, file and folder modification times and
Nextcloud favorites (`oc:favorite`) are kept. A file already present with the
same name, size and modification time is skipped. Quota is checked up front
(the job fails with `QUOTA_EXCEEDED` in `errors`) and again per file; a full
disk pauses the job. One bad file is recorded in `errors` and the job goes on.
Jobs running when the server stops go back to the queue at the next start and
continue after the last finished file. A same-name file that differs is
stored as a new version of it; a name that differs only in case is stored as
`name (1)`.

Limits: a folder listing may be at most 16 MB of XML and must arrive within
2 minutes (else `REMOTE_ERROR` or `REMOTE_UNREACHABLE`; XML that is not a
WebDAV multistatus is `REMOTE_NOT_WEBDAV`). Connections time out after 30 s,
an answer must start within 60 s, and a download may stall for at most
2 minutes. A scan fails the job past 250,000 files and folders
(`IMPORT_TOO_LARGE`) or at a path deeper than 64 folders or longer than
4,096 characters (`IMPORT_TOO_DEEP`), with the message in `errors`. The
private-network check also runs when each connection is made, against the
address actually connected to.

The web app receives a socket.io event `imports:changed` `{ id }` on status
changes and at most once a second while a job makes progress.

Your data (`/export`, `/delete`): both ask for the password again
(`401 WRONG_PASSWORD`) and, with 2FA on, a TOTP or recovery code
(`401 TWO_FACTOR_REQUIRED` / `INVALID_CODE`). The export
(`kind: "neocloud-account"`, `format: 1`) holds `profile`, `storage`,
`settings`, `security` (2FA on/off, passkey labels and dates), `sessions`,
`devices`, `links`, `sharing` (`byMe`, `withMe`), `files` (every file and
folder, flat with `parentId`, files with their earlier `versions`),
`favorites`, `vaults`, `imports` and `audit` entries by or about the account.
File contents are not included (download the files or a ZIP), nor anything
that works as a credential: no password or code hashes, 2FA secrets, link
tokens or passwords, device token hashes, passkey keys, vault keys or import
passwords. `/delete` needs `confirmUsername` to repeat the username (any case;
`400 CONFIRMATION_MISMATCH`) and refuses the last active admin
(`409 LAST_ADMIN`); the username check comes before the password, so a
mistyped name costs no confirmation try. It removes the files and folders with their versions,
previews, blobs on disk and search index entries, share links, shares with
other accounts in both directions (those accounts get `shares:changed` and
`files:changed`), vaults, imports (running ones are stopped) with their stored
passwords, upload sessions and their parts, sessions, device tokens, WebDAV
app passwords, device logins, pairing and QR sign-in codes, passkeys and 2FA.
Rows go in one transaction; files on disk are removed after it commits.

## Admin — `/api/admin` (admin session or phone)

A browser session or the phone app's token (`android`/`ios`) of an admin
account; the admin flag is read on every request. Anything else, desktop
tokens included, gets `403 ADMIN_REQUIRED`.

| Method | Path | Body |
| --- | --- | --- |
| GET | `/health` · `/logs` · `/audit` · `/version` | `/health`: counts, disks, `database` (`ok`\|`damaged`\|`pending`, the last daily `quick_check`), `databaseCheckedAt`, `damagedBlobs` (weekly blob scrub), `blobScrubCycleAt`, `minFreeDiskBytes`, `previews`, `ocr: { enabled, pdf, languages, missingLanguages? }` (text recognition, see [operations](operations.md#text-recognition-ocr)) |
| GET | `/users?q=` | `{ users: [{ id, username, displayName, email, emailVerified, emailConfirmationPending, isAdmin, disabled, disabledAt, usedBytes, quotaBytes, quotaMode, fileCount, aiMonthlyTokens, createdAt, lastLogin }] }`. `aiMonthlyTokens`: the account's own AI token budget (`null` follows the server default, `0` is no limit) |
| PUT | `/users/:id/quota` | `{ mode: "default"\|"unlimited"\|"custom", bytes? }` (`"50GB"` works) |
| PUT | `/users/:id/admin` | `{ isAdmin }`: a boolean; anything else `400 INVALID_VALUE` |
| POST | `/users/:id/password` | `{ password }` — signs the account out everywhere: browser sessions (and their sockets), device tokens, WebDAV app passwords, approved device logins and open pairing codes |
| POST | `/users/:id/usage/recalculate` | |
| PUT | `/users/:id/disabled` | `{ disabled }`: a boolean (else `400 INVALID_VALUE`) → the user. Disabling ends the account's sessions and device tokens at once (they stay ended after enabling); while disabled every sign-in (password, 2FA, passkey, QR sign-in, device login, pairing, device security key, WebDAV) answers `403 ACCOUNT_DISABLED` once the credential is right, any session or token still held answers `401`, and its share links answer `404`. `400 CANNOT_DISABLE_SELF`, `409 LAST_ADMIN` |
| DELETE | `/users/:id/sessions` | Sign out everywhere: ends every browser session (and socket) and revokes every device token and WebDAV app password → `{ success, sessions, devices }` (counts). For your own account the session or phone asking stays |
| DELETE | `/users/:id` | Deletes another account like `POST /api/account/delete` → `{ success: true }`. `400 CANNOT_DELETE_SELF` (your own account: use Settings › Your data), `403 ADMIN_ACCOUNT` (remove admin rights first), `400 INVALID_ID`, `404 NOT_FOUND`. Audit `account.delete` |
| POST | `/users/:id/email/verify` (60 / 15 min) | → `{ success: true }`. Marks the address confirmed and lifts a pending sign-up confirmation, so the account can sign in. `404`, `409 EMAIL_REQUIRED` (no address). Audit `account.email_verify` |
| GET | `/config/email` | → `{ configured, missing: ["Sender address", "SMTP host"], settings: { from, smtpHost, smtpPort, smtpUser, smtpPasswordConfigured, smtpSecure, smtpRequireTls, smtpRejectUnauthorized, replyTo, brandName, supportUrl, publicUrl, tokenTtlHours, requireSignupConfirmation, requireEmailChangeConfirmation, notifyNewLogin, notifyAccountChanges, neorouterMailbox }, neorouterConnected }`. The SMTP password is never returned. With `neorouterMailbox` set, mail goes through that mailbox of the server's NeoRouter instead of SMTP, and only `"NeoRouter connection"` can be missing |
| PUT | `/config/email` (60 / 15 min) | The `settings` fields, each optional (absent keeps its value) → the same shape as GET. Strings are one line, `from`/`replyTo` an address or `Name <address>`, `smtpHost` a host name, `supportUrl`/`publicUrl` http(s) URLs, `smtpPort` 1–65535, `tokenTtlHours` 1–8760, the flags real booleans, else `400 INVALID_VALUE` and nothing is written. `smtpPassword` is written only when non-empty; `clearSmtpPassword: true` removes it. `neorouterMailbox` is the id of a mailbox from `/config/email/neorouter-mailboxes`, `""` for SMTP again: `409 NEOROUTER_NOT_CONNECTED`, `409 NEOROUTER_EMAIL_OFF` (NeoRouter's Email extension is off), `502 NEOROUTER_UNAVAILABLE`, `400 INVALID_VALUE` when the key may not send from it. The mailbox already saved is not checked again, so the other fields can be changed while NeoRouter's email is off. Applies at once, audit `email.config` |
| GET | `/config/email/neorouter-mailboxes` | → `{ connected, emailOff, mailboxes: [{ id, name, emailAddress, displayName }] }`: the server NeoRouter's mailboxes this app's key may send from, asked afresh each time (never the key). `connected: false` with no list when there is no server NeoRouter; `emailOff: true` with no list when NeoRouter's Email extension is off; an empty list when the key has no email access; `502 NEOROUTER_UNAVAILABLE` |
| POST | `/config/email/test` (5 / 15 min) | `{ to? }` → `{ ok: true, message }`. Sends a test message to `to`, default the admin's own address. `409 EMAIL_NOT_CONFIGURED`, `400 EMAIL_REQUIRED` (no `to`, and the admin has no address), `400 INVALID_EMAIL`, `422 EMAIL_TEST_FAILED` with the transport's error text (one line, never the password). Audit `email.test` records only whether it worked |
| GET / PUT | `/config/storage` | `defaultQuotaBytes`, `maxUploadBytes`, `trashRetentionDays`, `versionRetention` |
| POST | `/storage/recalculate` | |
| GET | `/access` · PUT `/access/signup` | `{ allowSignup }` — off refuses every registration but the first account's |
| POST | `/keys/master` (5 / 15 min) | `{ password, code? }` → `{ masterKey }`; `code` (TOTP or recovery code) is required when the admin has 2FA on: `401 WRONG_PASSWORD`, `TWO_FACTOR_REQUIRED`, `INVALID_CODE` |
| GET | `/backups` | `{ targets, runs }`; secrets come back only as `passwordSet` etc. Each target carries `lastRun`, `lastVerification`, and `storageMigration` (or null). A run has `bytesUploaded`/`blobsUploaded` so far and, once it has compared with the target, `bytesTotal`/`blobsTotal` it has to upload |
| POST | `/backups/targets` | `{ name, type: local\|sftp\|s3\|webdav, config, schedule: manual\|daily\|weekly, hour, weekday, retention }` |
| PUT / DELETE | `/backups/targets/:id` | an empty secret keeps the stored one |
| POST | `/backups/targets/:id/test` | Writes and reads a short-lived private probe object on the configured local, WebDAV, S3, or SFTP target, then removes it; `{ ok: true, message }` or `422 BACKUP_TARGET_FAILED`. SFTP first-use host keys are pinned and audited. |
| POST | `/backups/targets/:id/run` | Answers `202 { started, runId }`; writes an encrypted database snapshot and referenced encrypted blobs, writes the manifest last, and applies retention in the background on local, WebDAV, S3, or SFTP targets. `404 NOT_FOUND` for an unknown target, `409 BACKUP_RUNNING` during another active run. |
| POST | `/backups/targets/:id/verify` | checks the newest snapshot → `{ verifiedAt, ok, mode, snapshot, database, blobsChecked, missingBlobs, error }`. `mode` is `full` (database downloaded, decrypted, `quick_check`ed) or, for an S3 target in `GLACIER`/`DEEP_ARCHIVE`, `metadata`: nothing is read, `database` is `archived` when the object is there with the expected size (else `missing` or `wrong size (…)`) |
| GET | `/backups/targets/:id/snapshots` | finished snapshots, newest first |
| POST | `/backups/targets/:id/storage-class/migrate` | 202 `{ started }`: copies eligible objects under the target's `blobs/` and `snapshots/` into its configured `storageClass`; never deletes, uses multipart copy above 5 GiB, skips objects already in the class and (counted as `objectsArchived`) ones in `GLACIER`/`DEEP_ARCHIVE`. Progress is persisted in the target's `storageMigration` state file: `{ status: running\|ok\|failed\|interrupted, storageClass, startedAt, finishedAt, objectsTotal, objectsDone, bytesTotal, bytesDone, objectsSkipped, objectsArchived, error, heartbeatAt }` (null before first run). Starting again resumes. State is visible across processes sharing `StateDir`; concurrent-run exclusion is process-local, as in Node. `400 BACKUP_NOT_S3`, `404 NOT_FOUND`, `409 MIGRATION_RUNNING` |
| GET | `/providers` | `{ providers: [{ key, label, type: "key"\|"url", configured, hint }] }`: AI provider env keys; `hint` is the masked key (`sk-a••••1234`) or the URL |
| PUT | `/providers` | `{ key, value }`: sets one (`""` clears it). `400 UNKNOWN_PROVIDER`, `400 INVALID_URL`. URLs may be on the LAN |
| GET | `/models` | `{ models: [model], disabledModels, autoEnableNewModels }`: the server's catalog (its own credentials); records newly seen models and, with auto-enable off, disables them |
| PUT | `/models/config` | `{ disabledModels: [id], autoEnableNewModels? }` → `{ ok, disabledModels, autoEnableNewModels }` |
| GET / PUT | `/users/:id/allowed-models` | PUT `{ modelIds: [id] \| null }`: models granted to the account although disabled for everyone; `400 UNKNOWN_MODEL` for an id not in the catalog. GET answers `{ modelIds, monthlyTokens }`, `monthlyTokens` being the account's budget override as in the user list (`null`: server default, `0`: no limit) |
| PUT | `/users/:id/ai-budget` | `{ monthlyTokens }`: a positive number, `0` (no limit) or `null` (server default) → `{ userId, monthlyTokens }` |
| GET / PUT | `/ai` | `{ enabled, monthlyTokens }`: AI on/off for the server (default off) and the default monthly token budget per account (`null`: none). Each field optional on PUT |
| GET | `/ai/usage` | This month: `{ since, users: [{ userId, username, tokens, calls, errors, limit }], features: [{ feature, tokens, calls }], models: [{ provider, model, tokens, calls, avgLatencyMs }] }` |

Backup `config` per type: `local { path }`, `sftp { host, port, username,
password | privateKey, passphrase, path }`, `s3 { endpoint, region, bucket,
accessKeyId, secretAccessKey, prefix, forcePathStyle, storageClass }`
(`storageClass`: `STANDARD` (default) \| `STANDARD_IA` \| `GLACIER_IR` \|
`GLACIER` \| `DEEP_ARCHIVE`, else `400 INVALID_VALUE`), `webdav { url,
username, password }`.

Verify (and `neocloud backup restore`) refuse a snapshot whose manifest is
over 64 MB, names a blob other than `<user id>/<blob id>`, or whose database
does not decrypt (only NeoCloud's own segment size is accepted) or is not a
NeoCloud database (empty, no schema version, no users table); `error` says
which. A run fails instead of pruning when a kept snapshot's manifest is
invalid. WebDAV targets: redirects are not followed, a PROPFIND answer may be
at most 64 MB, listings stop at 16 levels and 2,000,000 entries, and names
that are empty, `.`, `..` or contain a slash are refused (SFTP too).

### Server updates — `/api/admin/update`

| Method | Path | Body | Answer |
| --- | --- | --- | --- |
| GET | `/update` | | The update status |
| POST | `/update/check` | | Looks for a newer release, answers the status |
| POST | `/update` | | `202`, starts the update |
| PUT | `/update/channel` | `{ channel: "stable"\|"beta" }` | The status |

Status: `{ version, channel, channelLabel, selfUpdate, blockedReason, checkedAt,
checkFailed, available, job }`. `blockedReason` is `"container"` in a Docker
image, else null; `available` is `{ version, branch, changes }` or null; `job`
reports `state` (`idle`, `running`, `completed`, `failed`), phase, progress,
versions, changelog, logs and whether it rolled back. Errors: `403
ADMIN_REQUIRED`, `409 UPDATE_CONTAINER`, `409 UPDATE_RUNNING`, `400
INVALID_CHANNEL`.

## WebDAV — `/dav/files/<username>/` (app password)

The contract is [clients.md §6](clients.md#6-webdav). The same tree as
`/api`, served to WebDAV clients (Finder, Windows Explorer, rclone, Obsidian,
Joplin, KeePassXC, Infuse, Nextcloud-compatible apps).

| Path | Notes |
| --- | --- |
| `/dav/files/<username>/…` | the account's root folder |
| `/remote.php/dav/files/<username>/…` | Nextcloud alias |
| `/remote.php/webdav/…` | old ownCloud/Nextcloud alias; serves the signed-in account |
| `/.well-known/webdav` | `301` to `/remote.php/webdav/` (any method) |

**Auth.** HTTP Basic: the account's username (any case) and an app password,
a device token created with `POST /api/account/devices { name, platform:
"webdav" }` (Settings › Devices). Tokens of other platforms, session cookies
and wrong usernames get `401` with `WWW-Authenticate: Basic realm="NeoCloud"`.
Failed sign-ins are limited to 60 per address and 30 per username in 15
minutes (`429`); requests without credentials don't count. A username in the
URL that isn't the signed-in account answers `404`. A request with a foreign
`Origin` is `403`. OPTIONS answers without credentials (`DAV: 1, 2`).

WebDAV is mounted before the API middleware: no CORS, CSRF, session or body
parser touches it. PUT bodies stream into the blob store; XML bodies
(PROPFIND, PROPPATCH, LOCK) above 1 MB are `413`; DOCTYPE/entity declarations
are `400`. A single tag longer than 8 KB, or attributes that are not
`name="value"` pairs, are `400 XML_INVALID`.

| Method | Behaviour |
| --- | --- |
| OPTIONS | `200`, `DAV: 1, 2`, `Allow`, `MS-Author-Via: DAV` |
| PROPFIND | `Depth: 0` or `1` (missing = `1`); `infinity` → `403` with `<d:propfind-finite-depth/>`. Body: empty/`allprop` (+`include`), `propname` or `prop`. `207`; unknown or absent props in a 404 propstat |
| GET / HEAD | files via the normal download path: `Range` (`206`/`416`), `ETag`, `If-None-Match` (`304`), `Last-Modified`, sandbox CSP. A folder answers `200` with a short text |
| PUT | streamed; `201` new, `204` replaced (new version, same node). Parent missing `409`, a folder at the path `405`, quota or disk full `507`, over the per-file limit `413`. `If-Match: "<etag>"` / `If-None-Match: *` → `412`. `X-OC-Mtime: <unix seconds>` sets the modified time (answer `X-OC-MTime: accepted`); `X-Expected-Entity-Length` (Finder) is checked against the quota up front. Answers `ETag`, `OC-ETag`, `OC-FileId` |
| MKCOL | `201`; exists `405`, parent missing `409`, with a body `415` |
| DELETE | to the trash, `204`; the root `403` |
| MOVE / COPY | `Destination` (absolute URL or path, any of the three mounts, same account, else `400`/`403`), `Overwrite: T` (default) or `F` (`412` if the target exists). `201` new, `204` replaced. A file over a file becomes a new version of the target (MOVE keeps the source's modified time and removes the source); anything else over an existing target sends that target to the trash first. Same resource `403` (a MOVE that only changes letter case is a rename); into its own subfolder `409`; COPY of a folder with `Depth: 0` copies the folder only |
| PROPPATCH | `207` with one status per prop. `DAV:getlastmodified` / `DAV:lastmodified` (HTTP date, ISO date or Unix seconds) set the modified time; everything else (Win32* etc.) is accepted as a no-op. An invalid time fails it with `409` and the rest with `424`, nothing applied |
| LOCK | exclusive or shared write locks, `Depth: 0` or `infinity`, `Timeout: Second-n` (max 3600). `200` + `Lock-Token`; an unmapped URL becomes an empty file (`201`); a conflicting lock `423`. Without a body and with `If: (<token>)` it refreshes |
| UNLOCK | `Lock-Token: <token>` → `204`, unknown token `409` |

Locks live in memory (lost on restart) and only affect WebDAV: a WebDAV write
(PUT, DELETE, MOVE, COPY target, PROPPATCH, MKCOL) under someone else's lock
without the token in `If` is `423`. The REST API and sync clients ignore them.

Properties: `displayname`, `getcontentlength`, `getcontenttype`, `getetag`
(files: SHA-256 of the content; folders: changes when a direct child
changes), `getlastmodified`, `creationdate`, `resourcetype`, `supportedlock`,
`lockdiscovery`, `quota-used-bytes` and `quota-available-bytes` (folders; the
account's usage and what it may still add, never more than the disk takes),
`oc:fileid` (node id), `oc:favorite`, `oc:size` (folders: total of their
files), `nc:has-preview` (`false`). Quota and `oc:`/`nc:` props come only when
asked for by name.

Paths are percent-encoded UTF-8; names are matched in NFC and without regard
to letter case, like in the rest of NeoCloud. Hrefs in answers use the mount
the client called. Vault folders and their contents are invisible (`404`, and
`409` for writes below them).

Errors carry a sabre-style body: `<d:error><s:message>…</s:message></d:error>`.

## Full-text search

Off until an admin turns it on; each account can opt out.

| Method | Path | Body / query | Notes |
| --- | --- | --- | --- |
| GET / PUT | `/api/admin/config` | `{ fullTextSearch: bool }` | Admin session or phone. Off by default (`NEOCLOUD_FULL_TEXT_SEARCH` in `.env`). Off pauses the indexer and search ignores content; the index is kept |
| GET | `/api/admin/search-index` | | Admin session or phone. `{ enabled, indexed, pending, failed, bytes, available: { pdftotext, office, ocr: { enabled, pdf, languages, missingLanguages? } } }`. `bytes`: encrypted texts plus FTS pages. `office` is always `true` (built-in zip reader); `ocr.enabled`: pictures are read, `ocr.pdf`: scanned PDF pages too |
| POST | `/api/admin/search-index/rebuild` | | Admin session or phone. `202` with the status: the index is emptied and every file read again in the background |
| GET / PUT | `/api/settings` | `{ fullTextSearch: bool }` | Per account, default `true`. `false` drops the account's entries on the next indexer pass and stops indexing its files |
| GET | `/api/search` | `content=1` plus everything above | Adds content matches, see below |

**Content search.** With `content=1` (when the admin switch is on and the
account didn't opt out), files whose text matches come after the name
matches: name matches first, ranked as above, then content-only matches by
BM25, most relevant first. Every item carries `match`: `"name"`, `"content"`
or `"both"`; `content` and `both` items carry `snippet`, an excerpt of about
220 characters around the first match with each matched word between
`\u0002` and `\u0003` (`…` marks cut text). Without `content=1` the response
is unchanged (no `match`).

Each word of `q` must occur in the text as a word or word start (`rep`
finds "report"), regardless of case and accents (`creme` finds "crème");
`"quoted words"` must occur in that order as whole words. Nothing in `q` is
read as query syntax: `OR`, `NEAR`, `*`, `:` and the like are just words or
separators. In this mode quote marks don't count toward name matching. All
filters (`type`, `after`, `before`, `minSize`, `maxSize`, `parentId`) and
`limit` apply to the merged list.

**What is indexed.** Text, Markdown, code, CSV, JSON, XML, YAML and similar
plain text (any charset: BOM, UTF-16, UTF-8, a declared charset, else
Windows-1252) and HTML (without scripts and styles), up to 10 MB; PDF (by
`pdftotext` when installed, otherwise the bundled extractor, up to 2000
pages) and docx/xlsx/pptx/odt/ods/odp (the XML inside the zip), up to 100 MB.
With text recognition ([operations](operations.md#text-recognition-ocr)):
pictures (JPEG, PNG, WebP, HEIC/HEIF, TIFF, up to 40 MB) and PDF pages with
fewer than ten letters in their text layer, at most 10 such pages per PDF.
Without it pictures are not indexed at all (not recorded as empty), so they
are read once it is installed; PDFs indexed before keep their entry until
they change or the index is rebuilt. A copy that shares a file's content
reuses its text instead of being read again.
At most 1 MB of text per file; each file gets 60 s. Never vault files,
never trashed files. A file that can't be read counts as `failed` and is
tried again when its content changes or on a rebuild. A changed file drops
out of content results until it has been read again.

The indexer is one background loop reading one file at a time. It follows
the change journal (trash, rename and move drop what must go;
deleting a file removes its entry with it) and reads every live file that
has no entry for its current content, so it resumes after a restart and
catches up after being paused.

## Connected apps — NeoAgent companion OAuth

NeoAgent connects with OAuth 2 (authorization code, PKCE S256, public client).
`GET /api/version` carries `product: "neocloud"` so NeoAgent can recognise the server.

| Method | Path | Auth | Notes |
| --- | --- | --- | --- |
| POST | `/api/oauth/companion/neoagent/bootstrap` | none (rate limited) | `{ redirectUri, appName? }` → `{ companion: "neoagent", created, clientId, redirectUri, scopes, authorizationEndpoint, tokenEndpoint, userinfoEndpoint, revocationEndpoint }`. Same client back for the same `redirectUri`, which must be https (http only on loopback/private hosts) and end in `/api/integrations/oauth/callback`. |
| GET | `/oauth/authorize` | browser | `response_type=code&client_id&redirect_uri&state&code_challenge&code_challenge_method=S256&scope`. Without a NeoCloud browser session, redirects to `/oauth/sign-in` (password, then the 2FA code when enabled; disabled or unconfirmed accounts refused). Shows the consent page (en/de by Accept-Language). |
| GET/POST | `/oauth/sign-in` | browser | The connection's own sign-in; it does not sign the browser in to NeoCloud. |
| POST | `/oauth/authorize` | browser | Consent form: `files=read|write`, `signing=on`, `decision=approve|deny`, plus a one-time `consent` token from the page. Redirects to `redirect_uri` with `code` + `state`, or `error=access_denied`. |
| POST | `/oauth/token` | form | `grant_type=authorization_code` (`client_id, code, redirect_uri, code_verifier`) or `refresh_token` (`client_id, refresh_token`) → `{ access_token, token_type: "Bearer", expires_in: 3600, refresh_token, scope }`. `scope` lists the granted scopes. Refresh tokens last 90 days and rotate on every use. Errors: `{ error: invalid_grant|invalid_client|invalid_request|unsupported_grant_type, error_description }`. |
| POST | `/oauth/revoke` | form | `client_id, token` (access or refresh) → 200. |
| GET | `/oauth/userinfo` | Bearer | `{ sub, preferred_username, email, scope }`. |
| GET | `/api/account/connected-apps` | session or phone | `{ apps: [{ id, name, host, scopes, connectedAt, lastUsedAt }] }`. |
| DELETE | `/api/account/connected-apps/:id` | session or phone | Disconnects the app (all its tokens). |

Scopes: `files:read`, `files:write`, `signing:read`, `signing:write`. The
consent page grants `files:read` (Read only, the default) or also
`files:write` (Read & write); the signatures toggle grants `signing:read` +
`signing:write`, and when off `signing:read` is still granted if requested.
Codes and tokens are stored as SHA-256 only. Every grant of an account is
revoked by "sign out everywhere", an admin disabling the account, a password
change or reset, and account deletion.

## Agent API — `/api/v1` (connected-app Bearer token)

Only connected-app access tokens are accepted (not sessions or device
tokens). A route whose scope was not granted answers `403 INSUFFICIENT_SCOPE`.
Errors are `{ error, code }`. Paths are user-visible (`/Contracts/Lease.md`);
only the account's own files are reachable, never files in a vault (they
don't show, and their ids and writes into a vault answer 404).
Bodies may be up to 8 MB of JSON.

Item: `{ id, name, path, type: "file"|"folder", size, mimeType, modifiedAt }`.

| Method | Path | Scope | Notes |
| --- | --- | --- | --- |
| GET | `/files?path=/Folder` | files:read | `{ path, items }` (default `/`). |
| GET | `/files/search?q=&limit=` | files:read | `{ items }`, matching file and folder names. |
| GET | `/files/:id` | files:read | item + `revision`. |
| GET | `/files/:id/content` | files:read | `{ id, name, mimeType, encoding: "utf8"|"base64", content, revision }`: UTF-8 text up to 1 MB as `utf8`, other files up to 5 MB as `base64`, larger `413 FILE_TOO_LARGE`. |
| POST | `/files` | files:write | `{ path, content | contentBase64, overwrite?: false }` → 201 item. Creates missing folders; existing file without `overwrite` → `409 ALREADY_EXISTS`; with it, a new version. |
| PUT | `/files/:id/content` | files:write | `{ content | contentBase64, baseRevision? }` → item + `revision` (new version). Stale `baseRevision` → `409 CONFLICT`. |
| POST | `/folders` | files:write | `{ path }` → 201 item, or 200 when it existed. |
| PATCH | `/files/:id` | files:write | `{ name?, parentPath? }` → item. Name taken → `409 ALREADY_EXISTS`. |
| DELETE | `/files/:id` | files:write | Moves to the trash → `{ trashed: true }`. |
| POST | `/documents/pdf` | files:write | `{ path, title?, markdown, overwrite?: false }` → 201 item. Headings, paragraphs, bold/italic, lists, horizontal rules; A4. |
| POST | `/signing/requests` | signing:write (+ files:write with `document`) | `{ fileId? \| document?: { path, title, markdown }, title?, signers: [{ name, email? }], message?, sendEmail?: false, expiresInDays?, signingOrder?: "parallel"|"sequential" }`. Each signer gets a signature, printed name and date field on a signature block (end of the rendered document; for `fileId`, a PDF, a signature page is appended and saved beside it as `<name> (for signature).pdf`). Sent at once → 201 `{ id, title, status, signers: [{ id, name, email, status, url }] }`; `url` is the private signing link, returned only here. |
| GET | `/signing/requests?status=&limit=` | signing:read | `{ items: [{ id, title, status, createdAt, signers: [{ id, name, email, status, signedAt }] }] }`. `status`: `pending` (out for signing), `completed`, `cancelled`, `expired` (also `declined`, `draft`). |
| GET | `/signing/requests/:id` | signing:read | Same item, plus `finalFileId` once completed. |
| POST | `/signing/requests/:id/remind` | signing:write | 202 `{ reminded }`. `409 EMAIL_NOT_CONFIGURED` without mail, `409 NO_EMAIL` (or the per-signer code) when nobody can be reminded. |
| POST | `/signing/requests/:id/signers/:signerId/link` | signing:write | `{ url }`: a new link; the old one stops working. |
| POST | `/signing/requests/:id/cancel` | signing:write | The item, `status: "cancelled"`. |

## Activity — `/api/activity` (session or phone)

What happened to the files the account can see: its own tree and folders
shared with it. Built from a log written next to the change journal (not from
it), kept for 90 days. Entries about vault contents are never written, and an
entry shows only while its node still resolves for the viewer through a live
grant; once a share ends or the node leaves the shared folder, it is gone
from that viewer's feed.

`GET /api/activity?scope=all|mine|shared&nodeId=&cursor=&limit=` →
`{ items, nextCursor }`, newest first. `scope`: `mine` is the account's own
tree (including what members did in it), `shared` what others' trees show it,
default `all`. `nodeId` limits the feed to one file or folder and what is
directly inside it (`scope` is then ignored); another account's id, a vault
node or a missing id answers `404`. `limit` 1–100 (default 30). Pass
`nextCursor` as `cursor` for the next page; `null` ends the feed. A page may
hold fewer than `limit` items while `nextCursor` is set.

Item: `{ id, kind, at, count, actor: { name, self }, owner: { name, self },
node: { id, name, type }, folder?, names?, from?, member? }`. `kind`: `upload`,
`folder`, `copy`, `version`, `rename`, `move`, `trash`, `restore`, `share`,
`comment`. Bursts of `upload`, `folder`, `copy`, `move`, `trash` and `restore`
by one account into one folder within 5 minutes are one item with `count` and
the first three `names`. `from` is the old name of a rename. `member` (share
only) is who it was shared with; shown to the owner and that member only.
`node.name` is the name when it happened; `folder` is the name of the folder
it happened in, left out where the viewer can't see that folder.

Socket events (web): `files:changed`, `shares:changed` and `comments:changed`
tell open pages to reload the feed.

## Comments — `/api/files/:id/comments` (session or device token)

Short plain-text comments on a file or folder (`:id` any node, not the root,
not in a vault). Visible to everyone who can reach the node: its owner and
accounts it is shared with, read-only members included. Share-link visitors
cannot reach them. A node that is not the caller's and not shared with them,
a missing one and a trashed one answer `404`. Comments follow the node
through rename and move, and are deleted with it. Bodies are stored sealed.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/files/:id/comments?cursor=&limit=` | `{ comments, nextCursor }`, newest first, `limit` 1–100 (default 50). |
| POST | `/api/files/:id/comments` | `{ body }` → 201 comment. Adds a `comment` activity entry. |
| PATCH | `/api/files/:id/comments/:commentId` | `{ body }` → comment. Author only, else `403 COMMENT_NOT_YOURS`. |
| DELETE | `/api/files/:id/comments/:commentId` | `{ success: true }`. The author, or the node's owner for any comment; else `403 COMMENT_NOT_YOURS`. |

Comment: `{ id, author, mine, body, createdAt, editedAt, canDelete }`. `body`
is plain text of 1–2000 characters after trimming (`400 COMMENT_EMPTY`,
`COMMENT_TOO_LONG`, `COMMENT_INVALID` for control characters); it is never
interpreted as HTML. Writes are limited to 120 per 15 minutes per account.
Socket event `comments:changed` `{ nodeId }` goes to the owner and the
members who can see the node.

The account export carries `activity: { entries, comments }`.

## Document editing — `/api/office`, `/api/files/:id/edit-session`, `/wopi`

Office documents (`docx`, `xlsx`, `pptx`, `odt`, `ods`, `odp`) open in a
self-hosted Collabora Online next to NeoCloud, which acts as the WOPI host
(setup: [office-editing.md](office-editing.md)). Plain text and CSV stay with
the built-in text editor.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/office/config` | Any signed-in account: `{ enabled, extensions }`. `enabled: false` (and no extensions) while the editor is off or unreachable. |
| POST | `/api/files/:id/edit-session` | `{ editorUrl, accessToken, accessTokenTtl, canWrite }`. `editorUrl` is the editor page with `WOPISrc`; post `access_token` and `access_token_ttl` to it (a form in the editor's iframe). `accessTokenTtl` is the moment the token ends, in milliseconds since 1970 (WOPI). `canWrite` is false for a read-only share. 404 for files out of reach (other accounts, vaults, trash), 415 `NOT_EDITABLE`, 503 `EDITOR_UNAVAILABLE`. |
| GET | `/api/admin/config/office` | Admin: `{ enabled, url, hostUrl, status }`; `status.state` is `unconfigured`, `off`, `unchecked`, `ok` (with `extensions`, `checkedAt`) or `error` (with a friendly `message`). |
| PUT | `/api/admin/config/office` | Admin: `{ enabled?, url?, hostUrl? }`. Enabling first fetches the editor's `/hosting/discovery` (8 s timeout, 1 MB cap, no redirects); a failure is `422 EDITOR_UNREACHABLE` with the reason and nothing is saved. `hostUrl`: how the editor reaches this server, when that differs from how people do. |
| POST | `/api/admin/config/office/check` | Admin: asks the editor again; same answer as GET, or 422. |

WOPI host endpoints (called by the editor, not the apps). They take the
access token as `access_token` (query) or a bearer header, never the session
cookie. The token is signed, valid 10 hours, and bound to one account, one
file and a write/read right; the account's access is checked again on every
call, so a revoked share, a trashed file or a disabled editor answers `404`
or `401` at once. A token for another file, a forged or an expired one is
`401 INVALID_TOKEN`. At most 300 calls a minute per account and file.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/wopi/files/:id` | CheckFileInfo. `Version` is the file's NeoCloud version; `UserCanWrite` follows the account's current right. |
| GET | `/wopi/files/:id/contents` | GetFile (ranges, `X-WOPI-ItemVersion`). |
| POST | `/wopi/files/:id/contents` | PutFile (`X-WOPI-Override: PUT`, body = the file). Goes through the upload commit: quota, upload size cap, change journal, encryption, a new version with the editing account as its author. Needs the lock (`X-WOPI-Lock`); wrong or missing lock → `409` with `X-WOPI-Lock` set to the current lock (empty when none); only an empty file may be written unlocked. A stale `X-COOL-WOPI-Timestamp` → `409 {"COOL_STATUS_CODE":1010}`. Read-only → `403`. Identical content creates no version. |
| POST | `/wopi/files/:id` | By `X-WOPI-Override`: `LOCK` (with `X-WOPI-OldLock`: UnlockAndRelock), `UNLOCK`, `REFRESH_LOCK`, `GET_LOCK` (answers `X-WOPI-Lock`). Locks last 30 minutes, are held in memory and mismatches are `409` with `X-WOPI-Lock`. Others → `501`. PutRelativeFile is not offered (`UserCanNotWriteRelative`). |

The versions list (`GET /api/files/:id/versions`) now carries `modifiedBy`
(username of whoever saved that content through the editor, else null).

## File conversion — `/api/convert` (session, phone or desktop token)

Turns a file into another format and saves the result next to it (a file
shared with the account: in its own top folder). Background: [conversions.md](conversions.md).
Vault files are refused (the server only has their ciphertext). Results go
through the normal upload commit (quota, versions, journal, encryption); a
name that is taken gets " (1)".

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/convert/formats` | `{ formats: [{ id, label, ext, family }], targets: { <id>: [target] } }`. `family`: `document`, `spreadsheet`, `presentation`, `image`, `audio`, `video`. |
| GET | `/api/convert/files/:id` | `{ from, targets, tooLarge }` for one file the account can read. `from` is null for an unknown format. A target is `{ id, label, ext, family, fidelity, archive? }`: `fidelity` is `exact`, `layout` (content kept, the look may change) or `text` (only the text); `archive: true` when the result may be a ZIP (a PDF with several pages drawn as pictures). |
| POST | `/api/convert/jobs` | `{ nodeIds: [≤ 50], target }` → `202 { jobs }`. Every file is checked first: one that can't become `target` is `422 UNSUPPORTED`, too large `413 TOO_LARGE`, empty `422 EMPTY_FILE`, unknown `404`; then nothing starts. At most 100 open jobs per account (`429 TOO_MANY_JOBS`). |
| GET | `/api/convert/jobs` | The account's jobs of the last hour, newest first. |
| GET | `/api/convert/jobs/:id` | One job: `{ id, state, source: { id, name }, target, fidelity?, archive?, result?: { id, name, size, parentId }, error?, code?, createdAt }`. `state`: `queued`, `running`, `done`, `failed`, `cancelled`. `error` is worded for people; `code` is `UNSUPPORTED`, `TOO_LARGE`, `UNREADABLE`, `TIMEOUT`, `FAILED` or a storage refusal (quota). |
| DELETE | `/api/convert/jobs/:id` | Cancels; `204`. |

Every change of a job is also pushed as the live event `convert:job` with
`{ job }`. Jobs live in memory: a restart forgets them (and stops those
running).

## Cloud storage — `/api/external-storage`

Every account can connect its own cloud storage with its own credentials
(S3-compatible, WebDAV including another Nextcloud, SFTP) and browse it next
to its files. A browser session or the phone app only (desktop tokens and
WebDAV app passwords get `401`/`403`). Another account's connection id is
always `404`. Background and design: [external-storage.md](external-storage.md).

A connection (`mount`) is `{ id, name, provider, readOnly, config, createdAt }`.
`config` never holds a secret: secret fields come back as `<field>Set: true|false`
(`passwordSet`, `secretAccessKeySet`, `privateKeySet`, `passphraseSet`).

| Provider | `config` fields (secrets marked *) |
| --- | --- |
| `s3` | `endpoint` (empty = AWS), `region`, `bucket`, `prefix`, `accessKeyId`, `secretAccessKey`*, `forcePathStyle` |
| `webdav` | `url` (the folder to attach, redirects are not followed), `username`, `password`* |
| `sftp` | `host`, `port`, `username`, `password`*, `privateKey`*, `passphrase`*, `path` |

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/external-storage` | `{ items: [mount] }`. |
| POST | `/api/external-storage/test` | `{ provider, config, id? }` (`id`: secrets left blank come from that connection). Connects and lists the root: `{ ok: true, items }` or `{ ok: false, error, code }` (also for a refused address, `EXTERNAL_HOST_BLOCKED`). 30 per 15 minutes. |
| POST | `/api/external-storage` | `{ name, provider, config, readOnly? }` → `201 mount`. The connection is tested first; a failure is `422 EXTERNAL_TEST_FAILED` and nothing is saved. `409 NAME_EXISTS`, `409 EXTERNAL_MOUNT_LIMIT` (10 per account), `400 EXTERNAL_CONFIG_INVALID` / `EXTERNAL_PROVIDER_INVALID`. |
| PATCH | `/api/external-storage/:id` | `{ name?, readOnly?, config? }`. A blank secret keeps the stored one; changed `config` is tested again (`422`). The provider cannot change. |
| DELETE | `/api/external-storage/:id` | Removes the connection only; nothing at the provider is touched. |
| GET | `/api/external-storage/:id/list?path=` | `{ mount, path, items: [{ name, path, type: file\|folder, size, mtime, mime? }], truncated }`. Folders first, at most 5000 entries. |
| GET | `/api/external-storage/:id/file?path=&download=1` | The file, streamed from the provider, with `Range`. Always sandboxed; only raster images, audio and video may be `inline`. |
| PUT | `/api/external-storage/:id/file?path=&conflict=fail\|rename\|replace` | Body = the file. `201` with the item; `409 NAME_EXISTS` (default `fail`); `413 FILE_TOO_LARGE` over `NEOCLOUD_EXTERNAL_MAX_UPLOAD_BYTES` (default 20 GiB). |
| POST | `/api/external-storage/:id/folder` | `{ path }` → `201`. |
| POST | `/api/external-storage/:id/move` | `{ from, to }` — rename or move inside the connection (S3: copy + delete). `409 NAME_EXISTS` if `to` exists. |
| DELETE | `/api/external-storage/:id/entry?path=` | Deletes at the provider; not recoverable. Folders go with their contents (S3: at most 5000 objects). |
| POST | `/api/external-storage/:id/copy-in` | `{ nodeId, folder, name? }` — copies a NeoCloud file into the mount (renamed if the name is taken) → `201 { path }`. Vault files are refused (`409 VAULT_BOUNDARY`). |
| POST | `/api/external-storage/:id/copy-out` | `{ path, parentId }` — copies a mount file into a NeoCloud folder (counts against the quota) → `201` node. Folders are not copied (`400 NOT_A_FILE`). |

Paths are relative to the connection's root, `/`-separated; `..`, `.`,
backslashes and control characters are `400 INVALID_PATH`. A read-only
connection answers every change with `403 EXTERNAL_READ_ONLY`. Provider
failures are `502` (`EXTERNAL_AUTH_FAILED`, `EXTERNAL_FORBIDDEN`,
`EXTERNAL_UNREACHABLE`, `EXTERNAL_REDIRECT`, `EXTERNAL_HOST_KEY`), a missing
item `404 EXTERNAL_NOT_FOUND`. Addresses on private networks are
`403 EXTERNAL_HOST_BLOCKED` unless the server sets
`NEOCLOUD_EXTERNAL_ALLOW_PRIVATE=true` (admins may always use them); cloud
metadata addresses are refused regardless. Connecting, editing and
disconnecting are recorded in the access audit log (`external_storage.*`).
The account export lists `externalStorage` without secrets.

## Send to device (`/api/handoff`)

Files from one of the account's devices to another, anywhere (see
[handoff.md](handoff.md)). Session or device token (not WebDAV app passwords).
A device is addressed by its `id`: `d:<device token id>` for a signed-in app,
`s:<hash>` for a browser session. Offers are visible only to the device that
sent them (as `role: "sender"`) and the device they are addressed to
(`role: "receiver"`); another device or account gets `404`.

An offer: `{ id, role, status, from: { id, name, platform }, to: { id, name },
totalSize, files: [{ id, name, mime, size }], createdAt, updatedAt, expiresAt }`.
`status`: `uploading` (sender still uploading), `pending` (waiting for the
receiver), `accepted` (receiver is downloading), `delivered`, `declined`,
`cancelled`, `expired`. File names are sanitised and made unique by the server.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/handoff/devices` | `{ devices: [{ id, name, platform, kind: phone\|desktop\|browser\|app, canReceive, online, current }] }`. Online devices, then apps seen in the last 7 days (`online: false`, they get the offer when they reconnect). |
| GET | `/api/handoff/events?receive=1` | Server-sent events for signed-in apps; holding it open makes the device online. `receive=0` hides it from send lists. Events: `handoff:offer` (an offer for this device; re-sent on every connect while pending), `handoff:updated` `{ offer }`, `handoff:devices` `{}` (refetch the list). Web sessions use the socket.io connection instead, with the same events. |
| GET | `/api/handoff/offers` | `{ sent, inbox }`: what this device sent (latest 50) and what waits for it. |
| POST | `/api/handoff/offers` | `{ targetId, files?: [{ name, size, mime? }], nodeIds?: [id] }` → `201` offer. `nodeIds` (own files, not in vaults) are sent as copies and the offer is `pending` at once; `files` must be uploaded next. Up to 50 files and 2 GiB per send, 10 open sends / 4 GiB per account (`429 TOO_MANY_OPEN_SENDS`, `413 SEND_TOO_LARGE`, `413 QUOTA_EXCEEDED`). `404 DEVICE_NOT_FOUND`, `409 DEVICE_NOT_RECEIVING`, `400 SAME_DEVICE`. 60 per 15 minutes. |
| PUT | `/api/handoff/offers/:id/files/:fileId` | Body = the file's bytes; exactly the declared size (`400 SIZE_MISMATCH`). Sending again replaces it. The last file makes the offer `pending` and notifies the receiver. An offer not finished within an hour expires. |
| GET | `/api/handoff/offers/:id` | The offer. |
| POST | `/api/handoff/offers/:id/accept` | Receiver only. `accepted`; asking again is fine. `409 OFFER_CLOSED`, `410 OFFER_EXPIRED`. |
| POST | `/api/handoff/offers/:id/decline` | Receiver only. Deletes the staged files. |
| POST | `/api/handoff/offers/:id/complete` | Receiver only, after saving: `delivered`, staged files deleted. `409 NOT_ACCEPTED` before accepting. |
| DELETE | `/api/handoff/offers/:id` | Sender only: `cancelled`, staged files deleted. |
| GET | `/api/handoff/offers/:id/files/:fileId` | Receiver only, once accepted: the file with `Range` support (`206`, `416`); always an attachment. |
| GET | `/api/handoff/offers/:id/zip` | Receiver only, once accepted: all files as a stored ZIP. |

## Usage statistics

| Method | Path | Notes |
|---|---|---|
| GET | `/_neolabs/telemetry.js` | The browser script the landing page and web app load. `404` while `ANALYTICS_ENABLED=false`. |
| POST | `/_neolabs/telemetry` | Counts from this server's own web and native clients: `{"events":[{"name","props","count"}]}`. Only client events of `neoanalytics.yaml` are kept; always `204` (`429` past 30 requests a minute per address, `404` while off). |
| GET | `/api/admin/telemetry` | Admin only. What the server reports: `enabled`, `install_id`, `install_created_at`, `last_sent_at`, `last_error`, `last_payload` (the last batch sent, as sent), `dropped` and the `manifest`. |
| POST | `/api/admin/telemetry` | Admin only. Replaces the installation id with a new random one and answers the new status. Audited as `telemetry.install_id.reset`. |

See [Analytics](analytics.md) for what is reported and how to turn it off.
