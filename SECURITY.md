# Security Policy

## Supported Versions

Security fixes go into the latest release. Update before reporting against an
older one.

## Report a Vulnerability Privately

Do not open a public issue for a suspected vulnerability. Use GitHub's
[private vulnerability reporting](https://github.com/NeoLabs-Systems/NeoCloud/security/advisories/new).

Include the affected version or commit, the component, reproduction steps or a
minimal proof of concept, and the impact you observed. Use test accounts and
redact logs; never include live credentials or real personal files.

## Security Scope

Especially useful:

- Reading, changing or deleting another account's files (IDOR).
- Reaching more through a share between accounts than it grants: files outside
  the shared folder, writing with read access, or finding out which accounts
  exist.
- Authentication, 2FA or device-token bypass.
- Getting plaintext out of the blob store without the master key, or
  tampering with a blob without detection.
- Quota bypass, or filling the server's disk past the limits.
- Script execution through a stored file served by NeoCloud.

## What the encryption covers

Files are encrypted at rest with keys derived from `NEOCLOUD_MASTER_KEY`. That
protects stolen disks and leaked backups. It does not protect against an
attacker who controls the running server or its `.env` file.

## What the full-text index reveals

Full-text search is off unless an admin turns it on, and each account can
opt out (its entries are removed). When it is on, the server reads the text
of the account's files (never vault files, never trashed ones) into the
database:

- The FTS5 table is contentless: it stores no copy of the text, no word
  positions (`detail=column`), and reading it returns nothing. But an index
  has to know its words: **anyone holding the database file, or a copy of
  it, can see which words occur in which file and how often, without the
  master key.** File names and folder structure are in the database in clear
  anyway; the index adds the vocabulary of the contents.
- The text kept for result snippets is deflated and encrypted with the
  account's data key (AES-256-GCM, bound to the file's id), like the blobs.
- Extraction happens in memory (in the server, or `pdftotext` reading
  stdin); no plaintext is written to disk for it. With text recognition on
  (`tesseract` installed, `NEOCLOUD_OCR` not false) the index also holds the
  words recognised in pictures and in scanned PDF pages: the picture or the
  page drawn by `pdftoppm` goes to `tesseract` on stdin and the words come
  back on stdout, with a minimal environment, at most two runs at a time,
  time and size limits, and the process group killed when the time is up. Neither tool opens network connections for this. Signing field
  detection reads scanned pages the same way and keeps nothing.
- Database backups sent to backup targets are encrypted with the backup key,
  so the index leaves the server only in that form.

If the word list of your files must not sit in the database in readable
form, leave full-text search off or opt out; vault folders are never indexed.

## Sharing between accounts

Every file route that takes a node id from a member resolves it in one place
(`internal/files`, the grant resolver): a node someone else owns is reachable
only when a live, unexpired grant to the caller sits on it or on a folder
above it, with nothing up to the owner's root in the trash, and never when
it is in a vault. Anything else answers the same `404` as a missing node.
The check runs on every request, so removing a member or leaving a share
takes effect on the next request, including resumable uploads in progress.

- Members see breadcrumbs from the shared folder down only; the owner's
  folders above it, other files, vaults, versions, favorites, search, sync
  and trash stay hidden.
- A member's writes are stored as the owner's (key, quota, node limit); the
  shared folder itself can't be renamed, moved or deleted by a member, and
  moves can't cross its border. A copy across it re-encrypts every file
  under the receiving account and is charged to that account.
- Members can't re-share, create links or manage members (`404`).
- Recipients are named by exact email or username only; there is no account
  search or listing. Unknown names, the owner's own name and accounts that
  can't receive shares get one identical `404 RECIPIENT_NOT_FOUND`, and
  adding members is limited to 30 tries per account in 15 minutes. The owner
  sees a member's display name and what they typed, never the member's other
  identifier.
- Deleting the owner, the member or the shared node removes the share
  (foreign-key cascades). While an admin has the owner's account disabled,
  its shares grant nothing, like its links.

## Imports and private networks

An import makes the server fetch a URL the user typed. To stop plain
accounts from probing the server's own network, every request and redirect
hop is checked against the addresses the host resolves to: loopback,
private, link-local, CGNAT and multicast ranges are refused with
`403 IMPORT_HOST_BLOCKED` unless the account is an admin or
`NEOCLOUD_IMPORT_ALLOW_PRIVATE=true`.

The address is checked again when the connection is made: the importer's
connections resolve the name once, refuse it if any address is private, and
connect to exactly the checked address, so a name that changes its answer
between the check and the connection (DNS rebinding) gets nowhere.
Credentials only follow redirects to the same origin. Folder listings are
capped at 16 MB and parsed in linear time, and a scan stops the job past
250,000 entries, 64 folder levels or 4,096-character paths.

## AI providers and private networks

A personal base URL (bring your own key, a custom endpoint, one's own
Ollama) or one's own NeoRouter is an address someone typed that the server
will call. It is checked when it is saved, and again on every connection:
AI requests to it go through a client that resolves the name once,
refuses loopback, private, link-local, CGNAT and multicast addresses (IP
literals too) and connects to exactly the address it checked. A redirect
hop is checked the same way, and a name that later starts answering a
private address (DNS rebinding) gets nowhere. Only the addresses the admin
configured (Admin › AI, `.env`) and the admin's own NeoRouter sign-in may
reach the LAN.

## App passwords and device tokens

WebDAV app passwords reach WebDAV only: sent as a bearer token to the API
they answer `401`. Desktop tokens reach files, transfers, storage, sync,
links and vaults; only the phone app's token reaches account, settings,
imports, AI and (for an admin) the admin API.

## Office previews

LibreOffice converts Office documents to PDF from a decrypted copy in a
private temporary folder. It is not a full sandbox; what is done:

- The converter gets a minimal environment (`PATH`, `LANG`, and `HOME` and
  `TMPDIR` in the work folder); the master key and session secret never
  reach it.
- A fresh profile turns off link updates in Writer and Calc (which also
  stops external data and `WEBSERVICE` from refreshing), the loading of
  linked or remote graphics, macros (security level "very high") and active
  content, and the update check.
- It runs in its own process group; on timeout the whole group is killed
  before the render slot is freed.
- On Linux it runs without network access when `bwrap` or `unshare` can
  create a network namespace (`NEOCLOUD_PREVIEW_SANDBOX=auto`, the default;
  `off` skips it). If neither works, the server logs a warning and the
  converter keeps the server's network access.

It runs as the server's user and can read what that user can read. Set
`NEOCLOUD_OFFICE_PREVIEW=false` to turn Office previews off.

## Backup targets

Whoever can write a backup target cannot read it, and should not be able to
harm the server through it either. The database object is authenticated
(AES-GCM bound to the snapshot); a header with any segment size but the one
NeoCloud writes, or a stream that ends without an authenticated segment, is
refused. A decrypted snapshot must be a NeoCloud database (not empty, with a
schema version and a users table) before verify passes or restore uses it.
The manifest is plain JSON: it is read with a 64 MB cap, and every blob
entry must be `<user id>/<blob id>` resolving inside the blob folder, or
restore, verify and prune refuse the snapshot. Listings from WebDAV and SFTP
targets refuse names that are empty, `.`, `..` or contain a slash; WebDAV
listings are size-capped, depth- and entry-bounded, and redirects are not
followed.

## Sign-in, credentials and proxies

Failed sign-ins are counted per account, not per address: from the 5th wrong
password or code in 15 minutes each try waits twice as long, the 10th locks
sign-in for the rest of that window (never longer, since anyone who knows a
username can cause it), and a pending two-factor sign-in takes at most 5
codes. Replacing an enrolled second factor needs a current code. A password
change signs out every other session and revokes all device tokens and WebDAV
app passwords; an admin password reset does the same for every session.
Ending a session also closes its live event streams. With an https
`PUBLIC_URL` and no `TRUST_PROXY`, only proxies on loopback or private
addresses may set `X-Forwarded-For` (the server warns at startup); set
`TRUST_PROXY` to the proxy's address and keep port 3344 reachable from the
proxy only (see docs/operations.md).

Security keys and passkeys sign in on their own (a key that verified the
user counts as two factors) and, as in NeoAgent and NeoRouter, are kept
through a password change, an admin password reset and sign-out-everywhere.
So adding one asks for the password again, and a code when 2FA is on; each
key added or removed lands in the admin audit log, and Settings › Sign-in &
security lists every key with the date it was added and last used. Exporting
the master key asks for the password and, with 2FA on, a code.

Asking a signed-in account for its password or code again is throttled per
account like sign-in, under its own counter; parallel tries are counted before
any of them passes. Exporting the account's data and deleting the account
both ask for the password and, with 2FA on, a code; the export carries only
the account's own rows, never a password, code or token hash, secret or key,
and deletion (which also needs the typed username) erases the rows in one
transaction and removes files only after it committed. An admin can delete
another account but never their own, never another admin's, and never the
last admin. Account routes take a browser session or the phone app only;
desktop and lite tokens and WebDAV app passwords never reach them. "Sign out
everywhere" ends every other session, device token, app password and
connected app, keeping the caller. A TOTP code works once per
account (the last accepted time step is stored), and a recovery code is
spent by exactly one request even when two race.

Request lines in the server log (and the admin log viewer) carry the path
only: no query string, and WebDAV paths cut at the mount, so they hold ids
but no file names or search terms.

## Signing links

A person who signs a document has no account; the link
(`/app/sign/<token>`) is the only credential. Tokens are 256 random bits, only
their SHA-256 is stored, and an unknown, replaced or turned-off link answers
the same `404` as a malformed one, with limits per address, per link and for
addresses that keep guessing. The link page and its API are `no-store`,
`noindex`, `no-referrer`, set no cookie, are not framable and may only talk to
this server (strict CSP; no fonts or scripts from other hosts), and the token
is redacted from log lines. A signer writes only its own fields in its turn and
after agreeing; everything is validated on the server, uploads are re-encoded,
and PDFs are size-, page- and decompression-limited. The audit trail is
hash-chained and the signed file carries a seal made with a key kept in the
database under the master key (see docs/operations.md). The signature is a
simple electronic one; see docs/signing.md.

A signed-in account that holds or is entitled to a request opens it with a
grant token instead of the link: 256 random bits, only the SHA-256 stored, valid
60 minutes, bound to one party and account, accepted by the public routes with
the party's own rights, audited and deleted when the party signs or the document
ends; the party's token never leaves the server. For a party with an email
address the token is also stored encrypted under the master key so later mails
can link to its page (docs/signing.md, Mail).

## Service email

Mail (docs/email.md) exists only when an admin configured SMTP. Links in mails
carry 256 random bits and only their SHA-256 is stored; a link is spent by one
atomic write, expires, and a newer one of its kind replaces the older. The
pages a link opens act only on a POST from their own button (a mail scanner or
prefetch that opens the link spends nothing), are `no-store`, `noindex`, not
framable, allow one inline script by hash and nothing from other hosts, and
their tokens are redacted from log lines. "Forgot password" and "resend" answer
identically and in the same time for every account, send in the background and
are limited per address and per account; "resend" mails only an account that
still owes its sign-up confirmation, so nobody can put another account's
sign-in on hold; a sign-in reports an unconfirmed
account only after the right password. A password reset ends every session,
device token and app password of the account, lifts its sign-in lock and
confirms the address. Links are built from configuration, never from the
request's Host header; subjects and addresses are held to one line and plain
addresses; mails never load remote content; the SMTP password is write-only
in the admin page and removed from every error shown or logged.

