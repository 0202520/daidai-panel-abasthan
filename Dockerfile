FROM docker.io/whyour/qinglong:latest
ENV TZ=Asia/Shanghai
ENV QlBaseUrl=/
ENV QlPort=3000
ENV QL_DIR=/ql
ENV PNPM_HOME=/root/.local/share/pnpm
ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/root/.local/share/pnpm:/root/.local/share/pnpm/global/5/node_modules
ENV NODE_PATH=/usr/local/bin:/usr/local/pnpm-global/5/node_modules:/usr/local/lib/node_modules:/root/.local/share/pnpm/global/5/node_modules
ENV LANG=C.UTF-8
EXPOSE 3000
WORKDIR /ql
COPY ql-start.sh /ql/ql-start.sh
RUN chmod +x /ql/ql-start.sh
ENTRYPOINT ["/bin/bash", "/ql/ql-start.sh"]
