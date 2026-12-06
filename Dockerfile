FROM caddy:2-alpine
ARG TARGETARCH
ARG WEBUI_VERSION=latest
ARG CADDYFILE_URL=""

RUN apk add --no-cache ca-certificates wget unzip && \
    # 1. 下载并解压 v2rayN-WebUI
    if [ "$WEBUI_VERSION" = "latest" ]; then \
      ZIP_URL="https://github.com/Nozilla-X/v2rayN-WebUI/releases/latest/download/v2rayN-WebUI.zip"; \
    else \
      ZIP_URL="https://github.com/Nozilla-X/v2rayN-WebUI/releases/download/${WEBUI_VERSION}/v2rayN-WebUI.zip"; \
    fi && \
    mkdir -p /srv /etc/caddy && \
    wget -qO /tmp/v2rayN-WebUI.zip "$ZIP_URL" && \
    unzip -q /tmp/v2rayN-WebUI.zip -d /srv && \
    rm -f /tmp/v2rayN-WebUI.zip && \
    if [ ! -f /srv/index.html ]; then \
      SUBDIR=$(find /srv -mindepth 1 -maxdepth 1 -type d | head -n 1); \
      if [ -n "$SUBDIR" ] && [ -f "$SUBDIR/index.html" ]; then \
        mv "$SUBDIR"/* /srv/ && rmdir "$SUBDIR"; \
      fi; \
    fi && \
    # 2. 下载 Caddyfile（未指定 URL 时生成默认配置）
    if [ -n "$CADDYFILE_URL" ]; then \
      wget -qO /etc/caddy/Caddyfile "$CADDYFILE_URL"; \
    else \
      printf ':80 {\n    root * /srv\n    encode gzip\n    try_files {path} /index.html\n    file_server\n}\n' > /etc/caddy/Caddyfile; \
    fi && \
    # 3. 下载对应架构的 cloudflared
    wget -qO /usr/local/bin/cloudflared "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${TARGETARCH:-amd64}" && \
    chmod +x /usr/local/bin/cloudflared && \
    apk del wget unzip

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/entrypoint.sh"]
