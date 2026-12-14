#!/bin/bash
export QL_DIR=/ql
cd /ql
echo "[diag] env PORT=${PORT:-unset} QlPort=${QlPort:-unset} QL_DIR=$QL_DIR"
./docker/docker-entrypoint.sh &
EP_PID=$!
echo "[diag] entrypoint pid $EP_PID"
for i in $(seq 1 30); do
  sleep 10
  echo "[diag] t=$((i*10))s listening:"
  (ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null || cat /proc/net/tcp) | head -20
  echo "[diag] pm2 list:"
  pm2 list 2>&1 | head -20
  echo "[diag] pm2 logs tail:"
  pm2 logs --lines 30 --nostream 2>&1 | tail -40
  echo "[diag] curl 3000/5700:"
  curl -s -o /dev/null -w '3000:%{http_code}\n' --max-time 3 http://127.0.0.1:3000/ || true
  curl -s -o /dev/null -w '5700:%{http_code}\n' --max-time 3 http://127.0.0.1:5700/ || true
done
wait $EP_PID
