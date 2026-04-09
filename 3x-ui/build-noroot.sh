#!/bin/bash
# ============================================================
# Download pre-built 3x-ui binary for alwaysdata.com
# No compilation — no Go required — no RAM problem
# Includes xray binary + geoip/geosite data automatically
# ============================================================

set -e

INSTALL_DIR="${HOME}/x-ui-app"
VERSION="v2.8.11"

ARCH=$(uname -m)
case "$ARCH" in
  x86_64)  PKG="x-ui-linux-amd64.tar.gz" ;;
  aarch64) PKG="x-ui-linux-arm64.tar.gz" ;;
  armv7l)  PKG="x-ui-linux-armv7.tar.gz" ;;
  *)        echo "[!] Unsupported arch: $ARCH"; exit 1 ;;
esac

URL="https://github.com/MHSanaei/3x-ui/releases/download/${VERSION}/${PKG}"
TMP="/tmp/x-ui-download.tar.gz"

echo "[*] Downloading 3x-ui ${VERSION} for ${ARCH}..."
curl -L --retry 3 --progress-bar -o "$TMP" "$URL"

echo "[*] Extracting to ${INSTALL_DIR}..."
rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
tar -xzf "$TMP" -C "$INSTALL_DIR" --strip-components=1
rm -f "$TMP"

chmod +x "${INSTALL_DIR}/x-ui"

echo ""
echo "[✓] 3x-ui ${VERSION} installed at: ${INSTALL_DIR}"
echo "    Binary : ${INSTALL_DIR}/x-ui"
echo "    Xray   : ${INSTALL_DIR}/bin/xray-linux-amd64"
echo ""
echo "Next step:"
echo "  export PORT=<your_alwaysdata_port>"
echo "  bash ~/x-ui-app/start-noroot.sh"
