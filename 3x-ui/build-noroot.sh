#!/bin/bash
# ============================================================
# Build 3x-ui binary on alwaysdata.com (no root needed)
# Run this once via SSH to compile the binary
# ============================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# ── Check Go is installed ─────────────────────────────────────
if ! command -v go &>/dev/null; then
  echo "[*] Go not found. Installing Go to ~/go-sdk ..."
  GO_VERSION="1.23.4"
  GO_ARCH=$(uname -m)
  case "$GO_ARCH" in
    x86_64)  GO_PKG="go${GO_VERSION}.linux-amd64.tar.gz" ;;
    aarch64) GO_PKG="go${GO_VERSION}.linux-arm64.tar.gz" ;;
    *)        echo "Unsupported arch: $GO_ARCH"; exit 1 ;;
  esac
  curl -L "https://go.dev/dl/${GO_PKG}" -o /tmp/${GO_PKG}
  mkdir -p ~/go-sdk
  tar -C ~/go-sdk --strip-components=1 -xzf /tmp/${GO_PKG}
  rm /tmp/${GO_PKG}
  export PATH="$HOME/go-sdk/bin:$PATH"
  echo "export PATH=\"\$HOME/go-sdk/bin:\$PATH\"" >> ~/.bashrc
  echo "[*] Go installed at ~/go-sdk"
fi

GO_VERSION_FOUND=$(go version)
echo "[*] Using: $GO_VERSION_FOUND"

# ── Download dependencies and build ──────────────────────────
echo "[*] Downloading dependencies..."
go mod download

echo "[*] Building x-ui binary..."
go build -o x-ui main.go

echo ""
echo "[✓] Build complete! Binary: ${SCRIPT_DIR}/x-ui"
echo ""
echo "Next steps:"
echo "  1. Run:  bash start-noroot.sh"
echo "  2. Open the alwaysdata admin panel > Sites > Custom app"
echo "     and point it to port \${PORT}"
