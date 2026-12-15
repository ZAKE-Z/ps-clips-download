# PS5 媒体图库 · Linux 版

简体中文 · [English](README.en.md)

在无桌面的 Linux 上浏览和备份自己的 PlayStation 视频与截图。管理页提供中英文切换，支持预览、按游戏归档、批量任务重启后续跑、逐文件失败重试，以及校验备份副本后清理暂存。服务器不需要安装桌面或浏览器。

这是 [PlayStation Clip Viewer](https://github.com/CallMeTak/playstation-clip-viewer) 的非官方分叉。网页实现位于 `psclips-admin.py` 与 `psclips-core.py`；借用自上游的 PSN 接口参数可在 `psclips-core.py` 中查看。镜像已预设上游公开的 PlayStation OAuth 客户端参数，可通过环境变量覆盖。

## Docker 部署

> 飞牛 fnOS 用户：在「Docker → 镜像」里用镜像创建容器时，fnOS 会拿镜像路径里的命名空间（`zake-z`）预填容器名称。请把容器名改为 `psclip`，或直接用仓库里的 `compose.yaml` 部署（已写入 `container_name: psclip`）。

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

## 日常使用

- 点击缩略图预览。可按视频、截图和备份状态筛选，再勾选下载。普通下载跳过已经校验保存的条目；**强制重新下载**可以补回缺失备份，但不会覆盖同名且内容不同的文件。
- 文件按游戏分目录，保留 Sony 素材标题，扩展名以实际下载格式为准。本地备份写入 `/data/media`；暂存文件位于 `/data/config/captures`（未挂载 `/data/config` 时位于容器内）。
- 本地备份直接保存到 `<媒体目录>/<游戏名>/<文件名>`；相同内容按 SHA-256 跳过，同名但内容不同时自动加 `_2` 后缀保存。
- **任务与失败记录**显示失败原因和重试按钮。服务重启后继续未完成的文件；完整落盘的暂存文件直接续做备份。清除失败记录不会删除素材，可重试的条目会保留。
- **视频和截图默认都自动同步**。配置好 Sony 和存储目标后每五分钟检查一次，可在页首分别关闭。只能下载 Sony 云端仍可用的素材。
- **清理暂存**会先回读备份副本并验证 SHA-256，只清理校验通过的暂存视频，不删除截图、Sony 云端文件或备份文件。
- 管理页右上角 **EN / 中文** 可切换语言，当前浏览器会记住选择。
