#!/bin/bash
set -e
cd "$(dirname "$0")"
if [ ! -x ./daidai-linux-amd64 ]; then
  echo "Downloading Daidai Panel v4.0.8..."
  curl -fsSL --connect-timeout 15 --max-time 300 --retry 3 --retry-delay 5 -o daidai.tar.gz https://github.com/linzixuanzz/daidai-panel/releases/download/v4.0.8/daidai-linux-amd64.tar.gz
  tar -xzf daidai.tar.gz
  rm -f daidai.tar.gz
  chmod +x daidai-linux-amd64 ddp 2>/dev/null || true
fi

# Node.js runtime: the panel executor looks up `node` in PATH for .js scripts,
# but the Abasthan Python image has no Node. Download the official Node 20 LTS
# tarball once and put it on PATH. Failure here must not block panel startup
# (Python scripts should still run), so warn instead of exiting.
NODE_VERSION="v20.20.2"
NODE_DIR="$PWD/node-$NODE_VERSION-linux-x64"
if [ ! -x "$NODE_DIR/bin/node" ]; then
  echo "Downloading Node.js $NODE_VERSION..."
  # nodejs.org was observed hanging >25min from Abasthan with no timeout;
  # try the npmmirror CDN first, fall back to nodejs.org, both time-boxed.
  if { curl -fsSL --connect-timeout 15 --max-time 240 --retry 2 --retry-delay 5 -o node.tar.gz "https://npmmirror.com/mirrors/node/$NODE_VERSION/node-$NODE_VERSION-linux-x64.tar.gz" \
       || curl -fsSL --connect-timeout 15 --max-time 240 --retry 2 --retry-delay 5 -o node.tar.gz "https://nodejs.org/dist/$NODE_VERSION/node-$NODE_VERSION-linux-x64.tar.gz"; } \
     && tar -xzf node.tar.gz; then
    rm -f node.tar.gz
  else
    echo "WARNING: Node.js download/extract failed; .js scripts will not run."
    rm -f node.tar.gz
  fi
fi
if [ -x "$NODE_DIR/bin/node" ]; then
  export PATH="$NODE_DIR/bin:$PATH"
  echo "Node.js ready: $(node -v 2>/dev/null || echo 'binary present but failed to run')"
fi

export TZ=Asia/Shanghai
export SERVER_PORT="${PORT:-5700}"
export SERVER_HOST="0.0.0.0"
# Free tier is 512MB; keep Go heap in check so the platform does not OOM-kill.
export GOMEMLIMIT="${GOMEMLIMIT:-400MiB}"
echo "Starting Daidai Panel on port $SERVER_PORT (PORT=${PORT:-unset})..."
./daidai-linux-amd64
code=$?
echo "Daidai Panel exited with code $code"
# Keep the container alive briefly so the exit reason stays visible in logs
# instead of an instant silent restart loop.
sleep 30
exit $code
