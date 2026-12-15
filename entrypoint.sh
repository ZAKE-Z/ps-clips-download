#!/bin/sh
set -eu
mkdir -p /data/media /data/config
if [ "$(id -u)" = "0" ]; then
    chown -R psclips:psclips /data 2>/dev/null || true
    if command -v setpriv >/dev/null 2>&1 \
        && setpriv --reuid=psclips --regid=psclips --clear-groups test -w /data/media \
        && setpriv --reuid=psclips --regid=psclips --clear-groups test -w /data/config; then
        exec setpriv --reuid=psclips --regid=psclips --clear-groups \
            python3 /app/psclips-admin.py
    fi
    echo "psclips: /data is not writable by uid psclips; running as root" >&2
fi
exec python3 /app/psclips-admin.py
