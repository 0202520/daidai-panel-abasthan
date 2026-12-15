FROM docker.io/library/python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates bash procps && rm -rf /var/lib/apt/lists/*
ENV TZ=Asia/Shanghai
WORKDIR /app
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh
CMD ["bash", "start.sh"]
