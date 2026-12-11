#!/bin/bash
# Hermes GPU Deploy (Radeon Cloud) — bersih, tanpa asumsi render
# Usage: bash deploy-hermes-gpu.sh <RADEON_API_KEY> <TELEGRAM_TOKEN> [CHAT_ID]
#
# Ini cuma install Hermes + config model Radeon + Telegram.
# Urusan render (MiniMax H3 / image apa pun) diputuskan & dihandle Hermes
# sendiri setelah jalan — nggak di-setting di sini.

set -e

if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: bash deploy-hermes-gpu.sh <RADEON_API_KEY> <TELEGRAM_TOKEN> [CHAT_ID]"
    exit 1
fi

RADEON_API_KEY="$1"
TELEGRAM_TOKEN="$2"
CHAT_ID="${3:-}"

echo "=== Hermes GPU Deploy (Radeon Cloud) ==="

# 1. Install Hermes
if ! command -v hermes &> /dev/null; then
    echo "[1/3] Install Hermes..."
    curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
else
    echo "[1/3] Hermes udah terinstall, skip"
fi

# 2. Config Hermes (model Radeon + Telegram)
echo "[2/3] Config Hermes..."
mkdir -p ~/.hermes

if [ -n "$CHAT_ID" ]; then
    TG="
platforms:
  telegram:
    enabled: true
    bot_token: ${TELEGRAM_TOKEN}
    allowed_chat_ids:
      - ${CHAT_ID}"
else
    TG="
platforms:
  telegram:
    enabled: true
    bot_token: ${TELEGRAM_TOKEN}"
fi

cat > ~/.hermes/config.yaml << EOF
model:
  provider: custom:radeon
  base_url: https://developer.amd.com.cn/radeon/api/v1
  api_key: ${RADEON_API_KEY}
  default: Qwen4-35B-A3B
providers:
  radeon:
    name: radeon
    base_url: https://developer.amd.com.cn/radeon/api/v1
    api_key: ${RADEON_API_KEY}
    model: Qwen4-35B-A3B
${TG}
EOF

# 3. Run
echo "[3/3] Config saved: ~/.hermes/config.yaml"
if [ -n "$CHAT_ID" ]; then
    echo "Chat ID fix: $CHAT_ID (cuma lo yang bisa pake)"
else
    echo "Chat ID: auto-detect (chat bot dulu)"
fi
echo ""
echo "Jalankan: hermes gateway start"
echo "Render/ComfyUI/MiniMax: minta Hermes aja via Telegram setelah jalan."
echo "=== Done ==="
