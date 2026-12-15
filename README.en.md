# PS5 Media Gallery for Linux

[简体中文](README.zh-CN.md) · English

A headless Linux companion that archives your own PlayStation clips and screenshots to a local folder or WebDAV. Its bilingual, PlayStation-inspired web interface supports previews, batch downloads with restart recovery, per-file retries, and verified staged-file cleanup. It does not need Flutter, a desktop session, or a browser installed on the server.

This is an unofficial fork of [PlayStation Clip Viewer](https://github.com/CallMeTak/playstation-clip-viewer). The web implementation lives in `psclips-admin.py` and `psclips-core.py`; borrowed PSN interface parameters are visible in `psclips-core.py`. The image presets the public upstream PlayStation OAuth client parameters; override the `PSCLIPS_OAUTH_*` environment variables if needed.

## Docker deployment

> fnOS users: when creating a container from the image in Docker → Images, fnOS pre-fills the container name from the image namespace (`zake-z`). Change it to `psclip` in the container-name field, or deploy with `compose.yaml` (already sets `container_name: psclip`).

Image: `ghcr.io/zake-z/ps-gallery-dl` (built by GitHub Actions, amd64 + arm64). Default container name: `psclip`. Default host port **8095** maps to container port **8095**.

```yaml
services:
  psclip:
    image: ghcr.io/zake-z/ps-gallery-dl:latest
    container_name: psclip
    ports:
      - "8095:8095"
    environment:
      PORT: "8095"          # container listen port (fixed at 8095)
      PROXY: ""             # optional HTTP proxy; leave empty for direct connection
      TRUSTED_SUBNETS: ""   # optional extra trusted subnets
    volumes:
      - ./ps-clips-media:/data/media     # required
      # - ./ps-clips-config:/data/config # optional
    restart: unless-stopped
```

```sh
mkdir -p ps-clips-media
cp .env.example .env
# edit .env: PORT is the host port (default 8095); PROXY blank = no proxy
docker compose up -d
# open http://<host-ip>:8095/
```

The bundled `compose.yaml` and the image preset `PORT`, `PROXY`, and `TRUSTED_SUBNETS`; leave `PROXY` empty to disable the proxy. `/data/media` is required and holds your captures. `/data/config` is optional and keeps the database, settings, and credentials; without it, data inside the container is lost when the container is removed. Private LAN and loopback clients are allowed by default, including bridge port mappings; set `TRUSTED_SUBNETS` only for additional source networks. The image presets the public upstream PlayStation OAuth client parameters; override `PSCLIPS_OAUTH_CLIENT_ID`, `PSCLIPS_OAUTH_CLIENT_SECRET`, and `PSCLIPS_OAUTH_REDIRECT_URI` (plus optional `PSCLIPS_OAUTH_SCOPES`) via environment variables if needed.

## Daily use

- Click a thumbnail to preview; filter by type or status, then select and download. Normal downloads skip previously verified backups. **Force redownload** restores a missing backup without overwriting a conflicting file of the same name.
- Captures are filed by game and keep the Sony title. The extension matches the downloaded media format. A local backup goes to `/data/media`; staged files live under `/data/config/captures` unless `/data/config` is not mounted.
- Local backups live in `<media>/<game>/<file>`; identical files are skipped by SHA-256, and same-name files with different content are saved with a `_2` suffix.
- Open **Task history** for per-file problems and retry controls. A restart resumes pending work; a complete staged copy can go straight to backup. Clearing failure history keeps retryable entries and does not delete media.
- Automatic downloads for videos and screenshots are both on by default. The service checks every five minutes once Sony and storage are configured. Only captures available in Sony's cloud can be downloaded.
- **Clean staging** verifies the backup copy against SHA-256 before removing staged videos. It never deletes screenshots, cloud copies, backup files, or WebDAV copies.
- Use **EN / 中文** in the dashboard header to switch the interface language; the choice is saved in the current browser.
