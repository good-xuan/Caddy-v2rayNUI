#!/bin/sh
set -e

if [ -n "$TUNNEL_TOKEN" ]; then
    echo "Starting Cloudflare Tunnel..."
    cloudflared tunnel --no-autoupdate run --token "$TUNNEL_TOKEN" &
else
    echo "Warning: TUNNEL_TOKEN is not set. Running Caddy only."
fi

exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
