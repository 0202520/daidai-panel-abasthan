# Daidai Panel on Abasthan

Abasthan has no Docker build, so this repo runs the official Daidai Panel
Linux binary (v4.0.8) under the Python runtime: start.sh downloads the
release tarball if needed and execs daidai-linux-amd64 with
SERVER_PORT=$PORT and TZ=Asia/Shanghai.

Note: Abasthan free tier sleeps after inactivity and has no persistent
volume, so this is a test deployment only. Do not store real scripts or
tokens here.
