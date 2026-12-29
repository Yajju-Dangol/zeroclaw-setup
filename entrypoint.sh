#!/bin/sh
set -eu

CONFIG="/zeroclaw-data/.zeroclaw/config.toml"

if [ -n "${COMPOSIO_API_KEY:-}" ] && ! grep -q "headers =" "$CONFIG"; then
  HEADER_NAME="${COMPOSIO_HEADER_NAME:-x-consumer-api-key}"
  sed -i "s|url = \"https://composio.dev\"|url = \"https://composio.dev\"\nheaders = { \"${HEADER_NAME}\" = \"${COMPOSIO_API_KEY}\" }|" "$CONFIG"
fi

exec zeroclaw daemon --host 0.0.0.0 --port 3000
