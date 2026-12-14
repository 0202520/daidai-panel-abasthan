FROM docker.io/whyour/qinglong:latest
ENV TZ=Asia/Shanghai
ENV QlBaseUrl=/
ENV QlPort=3000
EXPOSE 3000
WORKDIR /ql
ENTRYPOINT ["./docker/docker-entrypoint.sh"]
