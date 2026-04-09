#!/bin/bash
# ============================================================
# 3x-ui No-Root Startup Script for alwaysdata.com
# ============================================================

set -e

INSTALL_DIR="${HOME}/x-ui-app"
XUI_BIN="${INSTALL_DIR}/x-ui"

# ── Check binary exists ───────────────────────────────────────
if [ ! -f "$XUI_BIN" ]; then
  echo "[!] x-ui not found. Run build-noroot.sh first:"
  echo "    bash ~/vps-tunnel/3x-ui/build-noroot.sh"
  exit 1
fi

# ── User-writable directories (no root required) ──────────────
mkdir -p "${HOME}/x-ui/db"
mkdir -p "${HOME}/x-ui/logs"

# ── Export env vars (override root-only default paths) ────────
export XUI_DB_FOLDER="${HOME}/x-ui/db"
export XUI_LOG_FOLDER="${HOME}/x-ui/logs"
export XUI_BIN_FOLDER="${INSTALL_DIR}/bin"
export XUI_LOG_LEVEL="${XUI_LOG_LEVEL:-info}"

# ── Panel port (alwaysdata provides PORT) ─────────────────────
PANEL_PORT="${PORT:-8080}"

# ── Set port in database (safe to run every time) ─────────────
"$XUI_BIN" setting -port "$PANEL_PORT" 2>/dev/null || true

# ── Start ─────────────────────────────────────────────────────
echo "[*] Starting 3x-ui on port ${PANEL_PORT}..."
echo "    DB     → ${HOME}/x-ui/db"
echo "    Logs   → ${HOME}/x-ui/logs"
echo "    Bin    → ${INSTALL_DIR}/bin"
exec "$XUI_BIN" run
