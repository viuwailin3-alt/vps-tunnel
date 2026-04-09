#!/bin/bash
# ============================================================
# 3x-ui No-Root Startup Script for alwaysdata.com
# Run this instead of the normal x-ui binary
# ============================================================

set -e

# ── User-writable directories (no root required) ──────────────
XUI_HOME="${HOME}/x-ui"
DB_FOLDER="${XUI_HOME}/db"
LOG_FOLDER="${XUI_HOME}/logs"
BIN_FOLDER="${XUI_HOME}/bin"

# ── Panel port ────────────────────────────────────────────────
# alwaysdata gives you a port via admin panel > Sites > Custom app
# Set it here or export PORT before running this script
PANEL_PORT="${PORT:-8080}"

# ── Xray binary info ──────────────────────────────────────────
XRAY_VERSION="v25.3.6"
ARCH=$(uname -m)
case "$ARCH" in
  x86_64)  XRAY_ARCH="64" ;;
  aarch64) XRAY_ARCH="arm64-v8a" ;;
  armv7l)  XRAY_ARCH="arm32-v7a" ;;
  *)        echo "Unsupported arch: $ARCH"; exit 1 ;;
esac
XRAY_ZIP="Xray-linux-${XRAY_ARCH}.zip"
XRAY_DOWNLOAD="https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/${XRAY_ZIP}"
XRAY_BINARY="${BIN_FOLDER}/xray-linux-amd64"

# ── Create directories ────────────────────────────────────────
echo "[*] Setting up directories..."
mkdir -p "$DB_FOLDER" "$LOG_FOLDER" "$BIN_FOLDER"

# ── Download Xray binary if missing ──────────────────────────
if [ ! -f "$XRAY_BINARY" ]; then
  echo "[*] Downloading Xray ${XRAY_VERSION} for linux-${XRAY_ARCH}..."
  TMP_ZIP="${BIN_FOLDER}/${XRAY_ZIP}"
  curl -L --retry 3 -o "$TMP_ZIP" "$XRAY_DOWNLOAD"
  unzip -o "$TMP_ZIP" xray -d "$BIN_FOLDER"
  # Rename to match 3x-ui expected name
  mv "${BIN_FOLDER}/xray" "${BIN_FOLDER}/xray-linux-amd64"
  chmod +x "${BIN_FOLDER}/xray-linux-amd64"
  rm -f "$TMP_ZIP"
  echo "[*] Xray downloaded."
fi

# ── Download geo data if missing ─────────────────────────────
GEO_BASE="https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download"
for geo in geoip.dat geosite.dat; do
  if [ ! -f "${BIN_FOLDER}/${geo}" ]; then
    echo "[*] Downloading ${geo}..."
    curl -L --retry 3 -o "${BIN_FOLDER}/${geo}" "${GEO_BASE}/${geo}"
  fi
done

# ── Export env vars (override root-only default paths) ────────
export XUI_DB_FOLDER="$DB_FOLDER"
export XUI_LOG_FOLDER="$LOG_FOLDER"
export XUI_BIN_FOLDER="$BIN_FOLDER"
export XUI_LOG_LEVEL="${XUI_LOG_LEVEL:-info}"

# ── Locate the x-ui binary ───────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
XUI_BIN="${SCRIPT_DIR}/x-ui"

if [ ! -f "$XUI_BIN" ]; then
  echo "[!] x-ui binary not found at: $XUI_BIN"
  echo "    Build it first with: go build -o x-ui main.go"
  exit 1
fi

# ── Set panel port ────────────────────────────────────────────
echo "[*] Setting panel port to ${PANEL_PORT}..."
"$XUI_BIN" setting -port "$PANEL_PORT" 2>/dev/null || true

# ── Start 3x-ui ───────────────────────────────────────────────
echo "[*] Starting 3x-ui on port ${PANEL_PORT}..."
echo "    DB   → ${DB_FOLDER}"
echo "    Logs → ${LOG_FOLDER}"
echo "    Bin  → ${BIN_FOLDER}"
exec "$XUI_BIN" run
