# PS5 Media Gallery for Linux

**English** · [简体中文](#简体中文)

This fork turns [PlayStation Clip Viewer](https://github.com/CallMeTak/playstation-clip-viewer) into a **headless Linux service**: a PlayStation-styled web dashboard that archives your own PS5 clips and screenshots to a NAS folder or WebDAV, automatically and on a schedule. No Flutter, no desktop session, no browser on the server.

## Features

- Bilingual (English / 简体中文) web gallery with previews, filters, and status per capture
- Staging folder → verified backup to a **local folder** (`/data/media`) **or WebDAV** (choose one in Storage settings)
- Automatic syncing for videos and screenshots every 5 minutes, with per-file failure history, retry controls, and tasks that survive restarts
- Local backups live in `<media>/<game>/<file>`; identical files are skipped by SHA-256, and a same-name file with different content is saved with a `_2` suffix
- SHA-256 verified cleanup of staged files; captures keep their Sony titles and are filed by game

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

The bundled `compose.yaml` and image preset `PORT`, `PROXY`, and `TRUSTED_SUBNETS` (leave `PROXY` empty to disable the proxy). `/data/media` is required and holds your captures. `/data/config` is optional and keeps the database, settings, and credentials; without it, data inside the container is lost when the container is removed. Private LAN and loopback clients are allowed by default, including bridge port mappings; `TRUSTED_SUBNETS` is only needed for additional source networks. The image presets the public upstream PlayStation OAuth client parameters; override `PSCLIPS_OAUTH_CLIENT_ID`, `PSCLIPS_OAUTH_CLIENT_SECRET`, `PSCLIPS_OAUTH_REDIRECT_URI` (and optional `PSCLIPS_OAUTH_SCOPES`) via environment variables if needed.

## Acknowledgements

- Web edition implementation: this repository (`psclips-admin.py`, `psclips-core.py`). The PSN interface parameters borrowed from upstream are visible in `psclips-core.py`.
- Upstream project: [CallMeTak/playstation-clip-viewer](https://github.com/CallMeTak/playstation-clip-viewer). Unofficial software, not affiliated with Sony.

---

## 简体中文

本分叉把 [PlayStation Clip Viewer](https://github.com/CallMeTak/playstation-clip-viewer) 扩展成 **无桌面的 Linux 服务**：通过仿 PS5 风格的双语网页，把 PS5 录屏和截图自动、定时备份到 NAS 目录或 WebDAV。服务器不需要 Flutter、桌面环境或浏览器。

### 功能

- 中英文双语网页图库：预览、筛选、每个素材的云端/暂存/备份状态
- 素材先进暂存目录，再备份到 **本地目录**（`/data/media`）**或 WebDAV**（在「存储」中二选一），备份后回读校验
- 视频和截图默认每 5 分钟自动同步；逐文件失败记录、一键重试，批量任务重启后续跑
- 本地备份直接保存到 `<媒体目录>/<游戏名>/<文件名>`；相同内容按 SHA-256 跳过，同名但内容不同时自动加 `_2` 后缀保存
- 按游戏归档、保留 Sony 标题；校验通过后才清理暂存

### Docker 部署

镜像：`ghcr.io/zake-z/ps-gallery-dl`（GitHub Actions 构建，amd64 + arm64）。默认容器名：`psclip`。宿主机默认端口 **8095** 映射到容器 **8095**。

```yaml
services:
  psclip:
    image: ghcr.io/zake-z/ps-gallery-dl:latest
    container_name: psclip
    ports:
      - "8095:8095"
    environment:
      PORT: "8095"          # 容器内监听端口（固定 8095）
      PROXY: ""             # 可选 HTTP 代理，留空为不使用代理
      TRUSTED_SUBNETS: ""   # 可选：额外信任网段
    volumes:
      - ./ps-clips-media:/data/media     # 必选
      # - ./ps-clips-config:/data/config # 可选
    restart: unless-stopped
```

```sh
mkdir -p ps-clips-media
cp .env.example .env
# 编辑 .env：PORT 为宿主机端口（默认 8095）；PROXY 留空即不使用代理
docker compose up -d
# 浏览器打开 http://<宿主机IP>:8095/
```

`compose.yaml` 与镜像预设了 `PORT`、`PROXY`、`TRUSTED_SUBNETS`（`PROXY` 留空即不使用代理）。`/data/media` 为必选映射，保存下载的素材；`/data/config` 为可选映射，保存数据库、设置和凭据（不映射则删除容器后丢失）。默认允许局域网私有地址与本机回环访问（包括 bridge 端口映射），只有额外来源网段才需要填写 `TRUSTED_SUBNETS`。镜像已预设上游公开的 PlayStation OAuth 客户端参数；如需替换，可通过 `PSCLIPS_OAUTH_CLIENT_ID`、`PSCLIPS_OAUTH_CLIENT_SECRET`、`PSCLIPS_OAUTH_REDIRECT_URI`（及可选 `PSCLIPS_OAUTH_SCOPES`）环境变量覆盖。

### 致谢

- 网页版实现位于本仓库（`psclips-admin.py`、`psclips-core.py`）；借用自上游的 PSN 接口参数可在 `psclips-core.py` 中查看。
- 上游项目：[CallMeTak/playstation-clip-viewer](https://github.com/CallMeTak/playstation-clip-viewer)。非官方软件，与 Sony 无关。
