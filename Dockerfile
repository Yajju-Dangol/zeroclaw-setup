FROM ghcr.io/zeroclaw-labs/zeroclaw:debian

USER root

RUN mkdir -p /zeroclaw-data/.zeroclaw /zeroclaw-data/workspace /zeroclaw-data/data
COPY config.toml /zeroclaw-data/.zeroclaw/config.toml

RUN printf '%s\n' \
  '#!/bin/sh' \
  'set -eu' \
  'CFG="/zeroclaw-data/.zeroclaw/config.toml"' \
  'FOUNDRY_KEY="${ZEROCLAW_providers__models__openai__foundry__api_key:-}"' \
  'if [ -n "$FOUNDRY_KEY" ] && ! grep -q "extra_headers =" "$CFG"; then' \
  '  sed -i "s|wire_api = \"responses\"|wire_api = \"responses\"\nextra_headers = { \"api-key\" = \"${FOUNDRY_KEY}\" }|" "$CFG"' \
  'fi' \
  'if [ -n "${COMPOSIO_API_KEY:-}" ] && ! grep -q "headers =" "$CFG"; then' \
  '  HDR="${COMPOSIO_HEADER_NAME:-x-consumer-api-key}"' \
  '  sed -i "s|url = \"https://composio.dev\"|url = \"https://composio.dev\"\nheaders = { \"${HDR}\" = \"${COMPOSIO_API_KEY}\" }|" "$CFG"' \
  'fi' \
  'exec zeroclaw daemon --host 0.0.0.0 --port 3000' \
  > /usr/local/bin/start-zeroclaw.sh \
  && chmod +x /usr/local/bin/start-zeroclaw.sh \
  && chown -R 65534:65534 /zeroclaw-data

USER 65534:65534

ENV ZEROCLAW_CONFIG_PATH=/zeroclaw-data/.zeroclaw/config.toml
ENV ZEROCLAW_DATA_DIR=/zeroclaw-data/data
ENV HOME=/zeroclaw-data
ENV ZEROCLAW_GATEWAY_PORT=3000
EXPOSE 3000

ENTRYPOINT ["/usr/local/bin/start-zeroclaw.sh"]
