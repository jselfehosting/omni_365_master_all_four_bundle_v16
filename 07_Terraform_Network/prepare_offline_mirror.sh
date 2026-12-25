#!/usr/bin/env bash
# Mirrored Bash/Termux (.sh) companion to prepare_offline_mirror.ps1.
# 1) Optionally cleans/bulldozes existing providers_mirror and .terraform.lock.hcl (--bulldoze).
# 2) Runs terraform providers mirror and locks for windows_amd64, linux_amd64, linux_arm64.
set -euo pipefail

BULLDOZE=0
MIRROR_DIR=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --bulldoze|-b) BULLDOZE=1 ;;
    --mirror-dir|-m)
      shift
      MIRROR_DIR="${1:-}"
      ;;
    *)
      echo "[WARN] Unknown argument: $1" >&2
      ;;
  esac
  shift || true
done

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
TF_DIR="$ROOT_DIR/terraform"
if [ -z "$MIRROR_DIR" ]; then
  MIRROR_DIR="$ROOT_DIR/providers_mirror"
fi

if ! command -v terraform >/dev/null 2>&1; then
  echo "[ERROR] terraform CLI not found on PATH. Install Terraform >= 1.6 and re-run." >&2
  exit 1
fi

if [ "$BULLDOZE" -eq 1 ] && [ -d "$MIRROR_DIR" ]; then
  echo "[BULLDOZE] Removing existing mirror at $MIRROR_DIR"
  rm -rf "$MIRROR_DIR"
fi

mkdir -p "$MIRROR_DIR"
cd "$TF_DIR"
if [ "$BULLDOZE" -eq 1 ] && [ -f ".terraform.lock.hcl" ]; then
  rm -f ".terraform.lock.hcl"
fi

terraform providers mirror "$MIRROR_DIR"
terraform providers lock -platform=windows_amd64 -platform=linux_amd64 -platform=linux_arm64
echo "[OK] Offline mirror and .terraform.lock.hcl ready at $MIRROR_DIR"
