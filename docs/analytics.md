# Analytics

NeoCloud sends coarse usage statistics to NeoAnalytics, the NeoLabs statistics service at `data.neo.eu.com`. They show which features are used and how big installations get, so work goes where it helps. No file, name, path, email address, IP address, hostname or text you type is ever part of them.

[`neoanalytics.yaml`](../neoanalytics.yaml) in the repository root is the complete list of what can be sent. The server checks every event against it and drops anything not listed before it leaves, and NeoAnalytics rejects it again on arrival. Every value is a fixed word from that list or a coarse band such as `1-10` or `100mb-1gb`, never an exact number.

## Turning it off

Statistics are on by default. Set `ANALYTICS_ENABLED=false` in the server's `.env` and restart the server. With Docker Compose, set it in the Compose project's `.env` and recreate the container. While it is off the server sends nothing, keeps no installation id, and pages load no statistics script.

A browser with Do Not Track or Global Privacy Control turned on sends no browser statistics either.

## Installation id

Each server keeps a random installation id in `telemetry.json` in its data directory. It lets NeoAnalytics count installations and tell an update from a new install. It is made from random bytes only: it is not linked to an account, an email address, a license or an IP address.

Administrators see the id, when it was created, when the server last reported and the last report exactly as it was sent at `GET /api/admin/telemetry`. `POST /api/admin/telemetry` replaces the id with a new random one; NeoAnalytics then counts the server as a new installation. Resets are recorded in the audit log.

## What browsers send

The landing page and the web app load a small script from this server (`/_neolabs/telemetry.js`). It sends its counts to this server (`/_neolabs/telemetry`), never to NeoAnalytics, so NeoLabs never sees a visitor's IP address or browser. The server only accepts the browser events listed in `neoanalytics.yaml` and adds them to its own counts. Public share links and signing pages do not load the script.

The browser reports:

- **Page views**: `landing` or `app`.
- **Page load time**: a band such as `1-3s`.
- **Client errors**: how many uncaught errors happened, not what they were.
- **Active minutes**: one count per minute the web app is visible.

No cookies are set and no identifier is stored in the browser.

## What the server sends

Counts are summed in memory and sent once every ten minutes; snapshots are sent at startup and then hourly. Each report carries the app name, the version, the release channel (`stable` or `beta`), the installation id and the hour it belongs to.

Built in to every NeoLabs app:

- **Host**: operating system, processor architecture, and bands for CPU cores, RAM, memory in use and the server's own memory.
- **Installation**: first start, and each update to a new version.
- **API requests**: how many requests each feature group of the API answered (`files`, `shares`, `sync`, … as listed under `features` in `neoanalytics.yaml`), split by read or write, by broad outcome (ok, client error, server error) and by caller (web app, native app, or other API client). Paths, ids and request contents are not recorded.

NeoCloud's own events:

- **Uploads**: one count per file uploaded from the web, desktop or mobile app (WebDAV uploads count under WebDAV requests), with its size band, its kind (photo, video, audio, document, archive or other, from the file type) and whether it was sent at once or in resumable parts.
- **Downloads**: one count per file saved from the app, as a ZIP, or from a public share link, with size band and kind where known. Previews and streaming do not count.
- **Share links**: one count per new public link: file or folder, view, view and upload, or upload only, and whether it has a password and an expiry date.
- **Devices connected**: one count per desktop, mobile, Lite or WebDAV client signed in, by platform.
- **WebDAV requests**: counted by read or write and broad outcome.
- **Feature use**: one count when someone creates a vault, starts an import, connects external storage, prepares a document for signing, or opens a document in the editor.
- **Upload failures**: counted by reason, such as storage quota reached, file too large, disk full, damaged in transit or name conflict.
- **Getting started**: each once per installation: the first account was created, the first upload, the first share link, the first connected device.
- **Library** (hourly): bands for storage used, number of files, accounts and active share links, and whether any vault or external storage is in use.
- **Setup** (hourly): whether the server runs in a container, and whether AI features, full-text search, office previews, text recognition and service email are switched on.

NeoAnalytics stores these counts per installation and day. There is no public dashboard.
