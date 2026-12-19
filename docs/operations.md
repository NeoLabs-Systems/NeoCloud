# Running NeoCloud

How to put NeoCloud behind a reverse proxy, keep it healthy, back it up,
restore it, and upgrade (or roll back) without surprises.

## Reverse proxy

NeoCloud listens on `PORT` (3344) over plain HTTP. In front of it, a proxy
terminates TLS. Whatever proxy you use, it needs:

| Need | Why |
| --- | --- |
| No request body limit | Single-request uploads carry the whole file. Resumable uploads send 8 MiB parts. |
| Request and response buffering off | Uploads stream straight into encryption; downloads and ZIPs stream out. A buffering proxy first writes everything to its own disk and times out on big files. NeoCloud sends `X-Accel-Buffering: no` on downloads for nginx. |
| Read/send timeouts of an hour | A large single upload is one long request. NeoCloud's own request timeout is 60 min. |
| WebSockets on `/socket.io/` | Live folder updates in the web app. |
| `X-Forwarded-For` and `X-Forwarded-Proto` | Client addresses for rate limits and the audit log, https detection for cookies. |

On the NeoCloud side set:

```ini
PUBLIC_URL=https://cloud.example.com
ALLOWED_ORIGINS=https://cloud.example.com
# Proxies trusted to set X-Forwarded-*: their addresses, or a hop count.
# Default with an https PUBLIC_URL: loopback, link-local and private addresses.
# TRUST_PROXY=
```

`TRUST_PROXY` decides whose `X-Forwarded-For` and `X-Forwarded-Proto` count:
the client address behind the per-address rate limits and the audit log, and
whether a request came in over https. It takes `true`/`false`, a number of
hops (`2` for Cloudflare in front of nginx), or a comma-separated list of
proxy addresses and subnets (`172.18.0.1,10.0.0.0/8`, or Express's names
`loopback`, `linklocal`, `uniquelocal`).

Left empty with an https `PUBLIC_URL`, it trusts proxies connecting from
`loopback, linklocal, uniquelocal`: the same host (nginx or Caddy on
127.0.0.1) and private networks, which covers a Docker bridge (172.16.0.0/12)
and a proxy container on the same Docker network. A client connecting from a
public address is never trusted, so it can't pick its own address by sending
`X-Forwarded-For`. A client on your private network still could if it can
reach the port directly; list the proxy's address instead
(`TRUST_PROXY=127.0.0.1` or `172.18.0.5`) when that matters. Older releases
defaulted to one hop, which trusted whichever peer connected. While
`TRUST_PROXY` is unset and this default applies, the server logs a warning
at startup.

**Recommended:** set `TRUST_PROXY` to the address the proxy connects from:
`127.0.0.1` for nginx or Caddy on the same host, the proxy container's
address on a Docker network (`docker inspect -f
'{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}' <proxy>`; give
the container a fixed address in compose so it doesn't change), or the
proxy's LAN address. Then nothing else on the network can set
`X-Forwarded-For`.

A hop count (`1`, `2`, `true`) trusts whatever sits that many hops away,
including a client that connects straight to port 3344. Use one only when
nothing but the proxy can reach that port, and prefer addresses.

Keep port 3344 reachable from the proxy only. `install.sh` and
`neocloud start` listen on every interface, so firewall 3344 or put the proxy
on the same host. The shipped `compose.yaml` publishes it on
`127.0.0.1:3344` for a proxy on the host; a proxy in another container
reaches it over the Docker network without any published port. Docker's
published ports bypass host firewalls such as ufw, so `"3344:3344"` exposes
the port to the whole network.

Sign-in is also throttled per account, independent of addresses (see
`/api/auth` in [api.md](api.md)): after 5 failed passwords or codes in 15
minutes each try waits longer, and 10 lock the account's sign-in for at most
15 minutes. A pending two-factor sign-in takes at most 5 codes. Asking a
signed-in account for its password or code again (changing the password,
2FA, adding a security key, exporting the master key) is throttled the same
way, counted separately from sign-in.

### HSTS

With secure cookies on (an https `PUBLIC_URL`), NeoCloud sends
`Strict-Transport-Security` with `max-age` from `NEOCLOUD_HSTS_MAX_AGE`
(seconds, default `86400`, one day). Once https works, raise it to a year:

```ini
NEOCLOUD_HSTS_MAX_AGE=31536000
```

Browsers then refuse plain http for the host for that long, so set it only
when the certificate setup is stable. `0` tells browsers to forget it.

NeoCloud keeps idle connections open for 65 s (`keepAliveTimeout`), longer
than the 60 s most proxies use, so the proxy closes idle connections first
and never sends a request into one NeoCloud is closing (the classic random
502).

### nginx

```nginx
server {
    listen 443 ssl http2;
    server_name cloud.example.com;
    # ssl_certificate ... ;

    client_max_body_size 0;
    proxy_request_buffering off;
    proxy_buffering off;
    proxy_read_timeout 3600s;
    proxy_send_timeout 3600s;

    location / {
        proxy_pass http://127.0.0.1:3344;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
    }
}

# In the http { } block:
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      '';
}
```

The empty `Connection` for non-WebSocket requests keeps upstream keep-alive
working.

### Caddy

```caddy
cloud.example.com {
    reverse_proxy 127.0.0.1:3344 {
        flush_interval -1
        transport http {
            read_timeout 1h
            write_timeout 1h
        }
    }
}
```

Caddy has no body limit by default, proxies WebSockets on its own and sets
`X-Forwarded-*`. `flush_interval -1` streams downloads without buffering.

### Traefik (Docker labels)

```yaml
services:
  neocloud:
    image: ghcr.io/neolabs-systems/neocloud:${NEOCLOUD_VERSION:-0}
    environment:
      PUBLIC_URL: https://cloud.example.com
      ALLOWED_ORIGINS: https://cloud.example.com
      # Traefik reaches NeoCloud over the Docker network (a private address),
      # which the default trusts; no `ports` needed.
    labels:
      - traefik.enable=true
      - traefik.http.routers.neocloud.rule=Host(`cloud.example.com`)
      - traefik.http.routers.neocloud.entrypoints=websecure
      - traefik.http.routers.neocloud.tls.certresolver=letsencrypt
      - traefik.http.services.neocloud.loadbalancer.server.port=3344
```

Traefik v3 cuts requests off after 60 s by default. Raise it in the static
configuration, or large single uploads fail:

```yaml
entryPoints:
  websecure:
    address: ":443"
    transport:
      respondingTimeouts:
        readTimeout: 3600s
        writeTimeout: 3600s
```

Traefik doesn't buffer unless you add the `buffering` middleware (don't), and
proxies WebSockets without extra configuration.

### Cloudflare

Cloudflare's proxy (the orange cloud) rejects request bodies over **100 MB**
on the Free and Pro plans (200 MB Business, 500 MB Enterprise) with `413`, and
ends requests that send no response for 100 s with `524`. The lite desktop
client and the mobile app upload large files as resumable 8 MiB parts and are not
affected; single-request uploads of big files through Cloudflare are. Either
make sure clients use resumable uploads for anything large, or use a DNS-only
(grey cloud) record or a Cloudflare Tunnel with the same limits in mind.

With Cloudflare in front of nginx, list nginx's address plus Cloudflare's
ranges (or set `TRUST_PROXY=2` if only nginx can reach port 3344) so rate
limits see the visitor's address, not Cloudflare's.

## Health and shutdown

`GET /api/health` answers `{ status, db, storage }`: `SELECT 1` on the
database and a write-access check on the data and storage directories. `200`
when both are fine, `503` otherwise. It is cheap; the Docker image's
`HEALTHCHECK` polls it every 30 s, and so can a load balancer.

On `SIGTERM`/`SIGINT` the server stops accepting connections, answers new
uploads on existing connections with `503 SERVER_STOPPING`, and lets running
requests finish for up to **30 s** before it closes what is left. The
service managers are configured to wait for that: compose's
`stop_grace_period: 40s`, systemd `TimeoutStopSec=40`, launchd
`ExitTimeOut 40`. `neocloud stop` and `neocloud restart` wait too.

## Disk space

Uploads (single, resumable parts, completing a resumable upload, uploads into
share links) are refused with `507 DISK_FULL` when the storage disk would drop
below `NEOCLOUD_MIN_FREE_DISK` (default `1GB`). A full disk would otherwise
fail writes halfway, including the database's. Admin › Health shows free
space on the storage and data disks; `neocloud doctor` warns below the floor.

## Text recognition (OCR)

When `tesseract` is installed, full-text search reads the words in pictures
(JPEG, PNG, WebP, HEIC/HEIF, TIFF) and in PDF pages without a text layer, and
signing field detection reads scanned pages. PDF pages are drawn by
`pdftoppm` (poppler-utils) first; without it only pictures are read. The
Docker image ships both, with English and German (`tesseract-ocr`,
`tesseract-ocr-eng`, `tesseract-ocr-deu`, about 35 MB). Elsewhere:

```bash
apt install tesseract-ocr tesseract-ocr-eng tesseract-ocr-deu poppler-utils   # Debian, Ubuntu
brew install tesseract tesseract-lang poppler                                # macOS
```

`NEOCLOUD_OCR=false` turns it off; `NEOCLOUD_OCR_LANGUAGES` (default
`eng+deu`) picks the languages, and codes whose data is not installed are
left out. The tools are looked for at startup (the log says what was found)
and reported in Admin › Health and `GET /api/admin/search-index`
(`available.ocr`). Pictures and pages go to the tools on stdin and come back
on stdout: nothing is written to disk. Limits: two tools at a time, 45 s per
recognition and 30 s per drawn page, pictures scaled to 3000 pixels on their
longest side, pages drawn at 2400, 10 pages per PDF. Recognition costs CPU: a
photo library is read once, one file at a time, by the background indexer.
After installing tesseract, pictures are picked up on their own; PDFs that
were indexed before are read again when they change, or after
`POST /api/admin/search-index/rebuild`.

## Database care

All of this runs on its own; nothing to configure.

- SQLite runs in WAL mode with `synchronous = FULL`, `busy_timeout` 5 s, a
  64 MB page cache and `journal_size_limit` 64 MB: a commit is on disk before
  a client is told its upload or change is done. `PRAGMA optimize` runs on
  every start and once a day.
- Before a new version changes the database schema, the database is copied
  to `data/backups/pre-migration-v<N>-<time>.db` (`N` is the schema it holds;
  the last 3 are kept). If the copy can't be made (a full disk), the server
  doesn't start and nothing is changed. Each migration then runs in its own
  transaction.
- Every hour the WAL is checkpointed (`TRUNCATE`) when it has grown past
  32 MB, so long-lived readers can't let it grow without bound.
- Once a day a `quick_check` runs on a worker thread with its own read-only
  connection. Admin › Health shows its result (`database`: `ok`, `damaged`,
  or `pending` until the first check after a start). A request never runs an
  integrity check itself.
- A blob scrub rotates through all stored files about once a week (a slice
  every hour): each blob must exist, have the size its content implies, and
  its first and last encrypted segments must authenticate. Admin › Health
  shows the number of damaged blobs (`damagedBlobs`); the server log names
  them.
- Blob files are fsynced before they are renamed into place and their folder
  after, so a power cut can't leave a database row pointing at missing bytes.
- Downloading a file whose blob is missing or fails authentication answers
  `500 FILE_UNREADABLE` (and the server log names the blob). The scrub reads
  only each blob's first and last segment; damage in the middle of a large
  file shows when it is downloaded: the transfer stops, it never hands out
  altered bytes. On ZFS, `zpool scrub` checks every block underneath anyway.
- There is no sweep that deletes blob files without a database row: a file
  left behind by a crash between a commit and its cleanup only takes space.

## Master key

`NEOCLOUD_MASTER_KEY` (64 hex characters, in `.env` or the environment)
wraps every account's data key, the backup key and stored secrets. It is
generated once, on an install without data, and never replaced:

- missing on an install that already has accounts or stored files: the
  server (and the CLI) refuse to start instead of creating a new key;
- malformed: refused at start;
- well-formed but not the key the data was encrypted with (a typo, another
  server's `.env`): refused at start, nothing written.

Restore the original key from `neocloud keys export` or your copy of `.env`.
There is no way to recover files without it.
- A database written by a newer NeoCloud (higher schema version) is refused
  at start with a message naming `neocloud rollback`, instead of running on
  tables this version doesn't know.

`neocloud doctor` checks the install without changing anything: it opens the
database read-only, never runs migrations (it says how many are pending), and
runs `quick_check`. `neocloud doctor --full` runs the slower `integrity_check`
instead and prints how long it took. Both are safe while the server runs.

## Signing seal

Finished signing documents carry a digital seal (see [signing.md](signing.md)).
Its key pair is a self-signed certificate that NeoCloud generates when the
first document is finalized. It lives in the table `sign_seal_keys` of the
database, encrypted with `NEOCLOUD_MASTER_KEY` like every other stored secret,
and is never written to `.env` or to a file. Consequences:

- It is part of the database and of every database backup. A restore brings it
  back with the rest, so documents sealed before and after a restore verify
  against the same certificate. With the master key in place, nothing else
  has to be saved.
- Without the master key the key cannot be read, exactly like the files.
- Losing the database row (a fresh install, or a database without the table
  contents) makes NeoCloud create a new certificate; files sealed earlier stay
  intact and valid, they just name the earlier certificate.
- `NEOCLOUD_SIGNING_SEAL=false` finishes documents without a seal. Existing
  files keep theirs.
- The seal shows that a file is unchanged since NeoCloud made it. Viewers list
  the signer as unknown because the certificate is self-signed.

## Backups

Configure targets in Admin › Backups: a local folder or mounted NAS, SFTP,
S3-compatible storage, or WebDAV. Each target has a schedule (manual, daily,
weekly at an hour) and a retention (how many snapshots to keep).

A run first takes a consistent copy of the database (SQLite's online backup),
then uploads exactly the blobs that copy references and the target doesn't
have yet, then the database (encrypted with a key derived from
`NEOCLOUD_MASTER_KEY`), then the manifest. A snapshot without a manifest is
unfinished and ignored. If a required blob is missing from both the source
and the target, the run fails before publishing the snapshot or pruning
previous backups. Files uploaded after the snapshot are included in the next
run. The local folder adapter fsyncs every file
and folder before the manifest is written; SFTP does when the server supports
OpenSSH's fsync extension.

A failed scheduled run is retried in the same slot after 10, 30 and 90
minutes. Only one run per target at a time, also between the server and
`neocloud backup run`: the process running it refreshes a heartbeat every
30 s, so a first backup that takes days keeps the target, and a run whose
process died (no heartbeat for 5 minutes) is marked failed (`interrupted`).

What a snapshot holds: every blob the database references (copied as they
are, still encrypted) and the database, encrypted with a key derived from
`NEOCLOUD_MASTER_KEY`. It does **not** hold the master key, the `.env`
(`SESSION_SECRET`, `PUBLIC_URL`, AI keys, ...), thumbnails and previews (made
again on first view) or the log files. Retention counts finished snapshots,
newest first; blobs are deleted from the target only once no kept snapshot
lists them.

**Without a scheduled target**, the server keeps a daily encrypted snapshot of
the database (not the files) in `data/backups/daily-*.db.enc`, the last 14.
That protects against a damaged database or a bad upgrade, not against losing
the disk: set up a real target for that.

**Keep the master key somewhere else** (`neocloud keys export`). Without it,
no backup can ever be decrypted.

### Verify

```sh
neocloud backup verify <target-id>
# or: POST /api/admin/backups/targets/:id/verify
```

Downloads the newest snapshot's database, decrypts it, runs `quick_check` on
it, and checks that every blob its manifest lists is on the target (present,
not read: blobs are only ever written whole, through a temporary name or, on
S3, an atomic upload). Nothing local changes. The result (`lastVerification`) is listed with the target in
Admin › Backups and `neocloud backup list`. Verify after setting up a target
and every now and then.

### Restore

A restore replaces the database, so the server must be stopped; the command
refuses while it runs (it checks the server's PID file and `/api/health`).

On the same install (the database still knows the target):

```sh
neocloud stop
neocloud backup snapshots <target-id>
neocloud backup restore <target-id> <snapshot>
neocloud start
```

After losing the disk, or on a new machine, the database doesn't know the
target. Name the backup instead with `--from`: the backup folder itself (a
local or mounted target), or a JSON file describing a remote one with the
same fields as Admin › Backups, e.g.
`{ "type": "sftp", "config": { "host": "nas", "username": "backup", "password": "…", "path": "/backups/neocloud" } }`.

```sh
# 1. Put the original key in place first (NEOCLOUD_HOME/.env, default ~/.neocloud/.env):
#      NEOCLOUD_MASTER_KEY=<the 64 hex characters from `neocloud keys export`>
#    Don't start the server before restoring.
neocloud backup snapshots --from /mnt/backup/neocloud
neocloud backup restore --from /mnt/backup/neocloud <snapshot>
neocloud start
```

The snapshot is downloaded, decrypted and checked first (`quick_check`, and a
snapshot from a newer schema than this version knows is refused); only then
are blobs fetched and the database swapped. A wrong master key stops it at
the decryption ("could not be decrypted"), with nothing changed. Blobs
already on this disk are kept when their length is right; missing or
damaged-length ones are fetched from the backup. The previous database is
kept as `data/neocloud.db.before-restore-<time>`. Accounts, passwords, 2FA,
shares, links, vaults, versions and trash come back as they were in the
snapshot; sign-ins made after it are gone.

With Docker, the backup folder must be mounted into the container (at the
path the target uses), and the `.env` with the master key lives in the
volume at `/data/.env`:

```sh
docker compose stop neocloud
docker compose run --rm neocloud neocloud backup snapshots --from /backup
docker compose run --rm neocloud neocloud backup restore --from /backup <snapshot>
docker compose start neocloud
```

### S3 storage classes and Glacier Flexible Retrieval

An S3 target writes every object (blobs, database, manifest) in its
**storage class** (Admin › Backups › edit target, or `storageClass` in the
target JSON): `STANDARD` (default), `STANDARD_IA`, `GLACIER_IR`, `GLACIER`
(Glacier Flexible Retrieval) or `DEEP_ARCHIVE`. Other S3-compatible stores
may not know these classes; leave them on Standard.

`GLACIER` is the cheapest choice for backups that are rarely needed. Its
objects can be listed, copied and deleted but not read until a restore made
a temporary copy; AWS bills each object for at least 90 days. NeoCloud works
around that:

- **Runs** only list, upload and delete; they never read the target. Pruning
  takes the kept snapshots' blob lists from the local copies this server made
  of its manifests (`data/backups/manifests/<target>/`). Without such a copy
  (a reinstalled server) old blobs are kept rather than deleted.
- **Verify** can't decrypt archived data, so it checks metadata instead
  (`mode: "metadata"`, `database: "archived"`): every blob the newest
  manifest lists is in the listing, and the database object is there with
  exactly the size its encryption implies. The CLI prints *checked without
  reading (archived)*. A real read happens at restore time; a yearly restore
  drill onto a spare machine is the full check.
- **Restore** first HEADs everything it will read (the manifest, the database
  and every blob missing on this disk; without a readable manifest, every
  blob on the target) and requests a 7-day restore for archived objects:

  ```sh
  neocloud backup restore <target-id> <snapshot>          # Standard tier: 3–5 hours
  neocloud backup restore <target-id> <snapshot> --bulk   # Bulk tier: 5–12 hours, cheaper
  neocloud backup restore --from target.json <snapshot>   # new machine, same options
  ```

  It prints "restore requested for N objects" and stops without changing
  anything. Run the **same command again** later: while Glacier still works
  it says how many are pending; once every object is available
  (`x-amz-restore: ongoing-request="false"`) it restores as usual. The copies
  stay readable for 7 days. `neocloud backup snapshots` works at any time
  (it only lists). Deep Archive works the same, but takes up to 12 (Standard)
  or 48 hours (Bulk).

**Moving existing backups to the class.** Changing the class affects new
uploads only. To move what is already there, use *Move existing backups to
…* on the target card, or:

```sh
neocloud backup migrate-storage-class <target-id>
# or: POST /api/admin/backups/targets/:id/storage-class/migrate
```

Each object under the target's `blobs/` and `snapshots/` (below its prefix,
nothing else in the bucket) is copied onto its own key in the new class
(CopyObject with `MetadataDirective: COPY`; a multipart copy above 5 GB).
Nothing is deleted. Objects already in the class are skipped, and so are
objects in `GLACIER`/`DEEP_ARCHIVE` when the target class differs (they can't
be copied without a restore; the count is reported). It runs in the
background with progress on the card; when interrupted, start it again: it
lists afresh and copies only what is left. Costs: a request fee per object,
the transition, and Glacier's 90-day minimum per copied object.

**Setting up Glacier Flexible Retrieval on AWS:**

1. Bucket in your region, Block Public Access on, versioning off (a copy onto
   the same key would otherwise keep the old version and bill it too).
2. An IAM user for NeoCloud limited to the bucket (and prefix) with
   `s3:ListBucket`, `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject`,
   `s3:RestoreObject` and `s3:AbortMultipartUpload`.
3. **Remove any lifecycle rule that transitions objects** to another class:
   NeoCloud sets the class itself, and a rule moving manifests or the
   database behind its back is what made runs and verify fail before. A rule
   that only aborts incomplete multipart uploads after a few days is fine.
4. In NeoCloud: Admin › Backups › edit the S3 target › Storage class:
   *Glacier Flexible Retrieval*, save, then *Move existing backups to Glacier
   Flexible Retrieval* once.

## Upgrades and rollback

### Script installs

```sh
neocloud update                 # newest release of your channel
neocloud update beta            # switch channel and update
neocloud update --tag 0.3.0     # move to one release and stay on it
neocloud rollback               # undo the last update
```

`neocloud update` downloads the release's signed archive, takes an encrypted
database snapshot, switches the service over and waits for it to answer. If
the new version doesn't come up healthy, it rolls back on its own.
`neocloud rollback` does the same by hand, restoring the snapshot only if the
update changed the database schema. Admins can also update from the app.

`NEOCLOUD_VERSION=v0.3.0` makes `install.sh` pin a fresh install to a release.

### Coming from the Node.js server

Running `neocloud update` (or updating from the app) on a Node.js install
switches it to the Go binary: the data folder is kept, the service is pointed
at the binary, and the Node.js server stays if the switch fails. Progress is
logged in `~/.neocloud/logs/handover.log`. Once the switch has succeeded,
`neocloud rollback` cannot return to Node.js.

### Docker

`compose.yaml` pins the image to a major version
(`ghcr.io/neolabs-systems/neocloud:${NEOCLOUD_VERSION:-0}`), so
`docker compose pull && docker compose up -d` brings fixes and features but no
breaking release. A version that changes the schema copies the database to
`/data/data/backups/pre-migration-v<N>-<time>.db` before it migrates (see
Database care); a copy of your own before a major upgrade does no harm:

```sh
docker compose stop neocloud
docker compose run --rm --entrypoint sh neocloud -c 'cp /data/data/neocloud.db /data/data/neocloud.db.before-upgrade'
NEOCLOUD_VERSION=1 docker compose up -d
```

To roll back, set the previous `NEOCLOUD_VERSION` and `docker compose up -d`.
If the newer version had already migrated the database, the older one refuses
to start with a clear message; put the copy back first (or the newest
`backups/pre-migration-*.db`):

```sh
docker compose stop neocloud
docker compose run --rm --entrypoint sh neocloud -c 'cd /data/data && mv neocloud.db neocloud.db.newer && rm -f neocloud.db-wal neocloud.db-shm && cp neocloud.db.before-upgrade neocloud.db'
NEOCLOUD_VERSION=0 docker compose up -d
```

## TrueNAS (ZFS) checklist

- **Master key off the NAS.** Run `docker compose exec neocloud neocloud keys
  export` once and keep the line in a password manager and on paper. The key
  sits in `/data/.env` inside the volume: a backup of the volume alone
  doesn't help if the pool is lost, and NeoCloud's own backups never contain
  it.
- **Back up `/data/.env`** (master key, `SESSION_SECRET`, `PUBLIC_URL`,
  provider keys) whenever you change settings, e.g. into the password
  manager. Without `SESSION_SECRET` everyone just signs in again; without
  the master key nothing can be read.
- **Put `/data` on its own dataset** (a host path, not a Docker named volume
  hidden in the ix-applications dataset), so it can be snapshotted and
  replicated on its own.
- **ZFS snapshots of that dataset**, e.g. hourly kept 2 days and daily kept
  30 days. The database runs in WAL mode with `synchronous = FULL`; a ZFS
  snapshot is atomic, so it holds a crash-consistent database plus the blobs
  it references. Roll back a snapshot only with the container stopped.
- **One real backup target off the pool**: a local target on another pool or
  a USB disk mounted into the container, or SFTP/S3/WebDAV elsewhere, on a
  daily schedule, plus `neocloud backup verify <id>` now and then. ZFS
  snapshots don't survive the pool.
- If file storage (`/data/data/storage`) is on a dataset of its own, take
  the snapshots recursively from a parent of both (`zfs snapshot -r`, or one
  periodic task with "recursive"): only then are the database and the blobs
  it points at from the same instant.
- Schedule `zpool scrub` (TrueNAS does monthly by default); it catches bit rot
  in the middle of large files that NeoCloud's own blob scrub doesn't read.
