#!/bin/bash
set -e
cd "$(dirname "$0")"
if [ ! -x ./daidai-linux-amd64 ]; then
  echo "Downloading Daidai Panel v4.0.8..."
  curl -fsSL -o daidai.tar.gz https://github.com/linzixuanzz/daidai-panel/releases/download/v4.0.8/daidai-linux-amd64.tar.gz
  tar -xzf daidai.tar.gz
  rm -f daidai.tar.gz
  chmod +x daidai-linux-amd64 ddp 2>/dev/null || true
fi
export TZ=Asia/Shanghai
export SERVER_PORT="${PORT:-5700}"
export SERVER_HOST="0.0.0.0"
exec ./daidai-linux-amd64
