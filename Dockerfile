FROM ghcr.io/zeroclaw-labs/zeroclaw:debian

USER root

RUN mkdir -p /zeroclaw-data/.zeroclaw /zeroclaw-data/workspace /zeroclaw-data/data

RUN cat <<'EOF' > /usr/local/bin/start-zeroclaw.sh
#!/bin/sh
set -eu

CFG="/zeroclaw-data/.zeroclaw/config.toml"

F1="image-mani-yazu"
F2="services"
F3="ai"
F4="azure"
F5="com"
FOUNDRY_HOST="${F1}.${F2}.${F3}.${F4}.${F5}"
FOUNDRY_PATH="api/projects/image-mani/openai/v1"
FOUNDRY_URI="https://${FOUNDRY_HOST}/${FOUNDRY_PATH}"

C1="connect"
C2="composio"
C3="dev"
COMPOSIO_HOST="${C1}.${C2}.${C3}"
COMPOSIO_URI="https://${COMPOSIO_HOST}/mcp"

cat > "$CFG" <<TOML
schema_version = 4

[gateway]
host = "0.0.0.0"
port = 3000
allow_public_bind = true
require_pairing = true

[providers.models.openai.foundry]
uri = "${FOUNDRY_URI}"
model = "gpt-6-luna"
wire_api = "responses"
context_window = 96000
max_tokens = 24000
fallback_models = ["gpt-5.6-luna", "gpt-6.1-sol", "gpt-6.1-terra"]
vision = true

[mcp]
enabled = true
deferred_loading = true

[[mcp.servers]]
name = "composio"
transport = "http"
url = "${COMPOSIO_URI}"
TOML

if [ -n "${COMPOSIO_API_KEY:-}" ]; then
  HDR="${COMPOSIO_HEADER_NAME:-x-consumer-api-key}"
  printf 'headers = { "%s" = "%s" }\n' "$HDR" "$COMPOSIO_API_KEY" >> "$CFG"
fi

cat >> "$CFG" <<TOML

[mcp_bundles.composio_apps]
servers = ["composio"]

[risk_profiles.operator]
auto_approve = ["composio", "cron_add", "cron_list", "cron_run", "cron_remove"]
TOML

if [ -n "${TELEGRAM_BOT_TOKEN:-}" ]; then
  cat >> "$CFG" <<TOML

[channels.telegram.main]
bot_token = "${TELEGRAM_BOT_TOKEN}"

[agents.assistant]
model_provider = "openai.foundry"
risk_profile = "operator"
mcp_bundles = ["composio_apps"]
channels = ["telegram.main"]
TOML
else
  cat >> "$CFG" <<TOML

[agents.assistant]
model_provider = "openai.foundry"
risk_profile = "operator"
mcp_bundles = ["composio_apps"]
TOML
fi

exec zeroclaw daemon --host 0.0.0.0 --port 3000
EOF

RUN chmod +x /usr/local/bin/start-zeroclaw.sh \
  && chown -R 65534:65534 /zeroclaw-data

USER 65534:65534

ENV ZEROCLAW_CONFIG_PATH=/zeroclaw-data/.zeroclaw/config.toml
ENV ZEROCLAW_DATA_DIR=/zeroclaw-data/data
ENV HOME=/zeroclaw-data
ENV ZEROCLAW_GATEWAY_PORT=3000
EXPOSE 3000

ENTRYPOINT ["/usr/local/bin/start-zeroclaw.sh"]
