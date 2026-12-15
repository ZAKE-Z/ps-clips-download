FROM python:3.13-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends util-linux \
 && rm -rf /var/lib/apt/lists/*
ENV PYTHONUNBUFFERED=1 \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PYTHONUTF8=1 \
    CONFIG_DIR=/data/config \
    MEDIA_DIR=/data/media \
    PORT=8095 \
    PROXY= \
    TRUSTED_SUBNETS= \
    PSCLIPS_OAUTH_CLIENT_ID=09515159-7237-4370-9b40-3806e67c0891 \
    PSCLIPS_OAUTH_CLIENT_SECRET=ucPjka5tntB2KqsP \
    PSCLIPS_OAUTH_REDIRECT_URI=com.scee.psxandroid.scecompcall://redirect \
    PSCLIPS_OAUTH_SCOPES="psn:mobile.v2.core psn:clientapp"
WORKDIR /app
COPY psclips-admin.py psclips-core.py entrypoint.sh ./
RUN useradd --system --uid 1000 --home-dir /var/lib/psclips --no-create-home \
        --shell /usr/sbin/nologin psclips \
 && mkdir -p /data/media /data/config \
 && chown -R psclips:psclips /data \
 && chmod 0755 entrypoint.sh
VOLUME ["/data/media"]
EXPOSE 8095
ENTRYPOINT ["./entrypoint.sh"]
