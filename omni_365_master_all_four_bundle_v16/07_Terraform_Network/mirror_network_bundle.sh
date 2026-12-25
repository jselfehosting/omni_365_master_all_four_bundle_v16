#!/usr/bin/env bash
# Mirrored Bash/Termux (.sh) companion to mirror_network_bundle.ps1.
# Mirrors the full Omni 365 / GenesisAI master bundle (01..07 + concordance + providers_mirror)
# to a target directory using rsync (or cp -a fallback), with optional --force-superuser or --bypass-su.
set -euo pipefail

TARGET_DIR=""
FORCE_SUPERUSER=0
BYPASS_SU="${OMNI_BYPASS_SU:-0}"
BULLDOZE=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target|-t)
      shift
      TARGET_DIR="${1:-}"
      ;;
    --force-superuser|-s) FORCE_SUPERUSER=1 ;;
    --bypass-su|--no-su) BYPASS_SU=1 ;;
    --bulldoze|-b) BULLDOZE=1 ;;
    *)
      echo "[WARN] Unknown argument: $1" >&2
      ;;
  esac
  shift || true
done

if [ "$BYPASS_SU" -eq 1 ]; then
  FORCE_SUPERUSER=0
fi

if [ "$FORCE_SUPERUSER" -eq 1 ] && [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    exec sudo -E bash "$0" "$@"
  elif command -v tsu >/dev/null 2>&1; then
    exec tsu -c "bash $0 $*"
  else
    echo "[ERROR] SUPERUSER_REQUIRED: Run as root (uid=0) via sudo, su, or tsu, or pass --bypass-su." >&2
    exit 1
  fi
fi

TF_ROOT="$(cd "$(dirname "$0")" && pwd)"
BUNDLE_ROOT="$(cd "$TF_ROOT/.." && pwd)"
if [ -z "$TARGET_DIR" ]; then
  TARGET_DIR="$(cd "$BUNDLE_ROOT/.." && pwd)/omni_365_mirror"
fi

if [ "$BULLDOZE" -eq 1 ] && [ -d "$TARGET_DIR" ]; then
  echo "[BULLDOZE] Removing existing mirror target $TARGET_DIR"
  rm -rf "$TARGET_DIR"
fi

mkdir -p "$TARGET_DIR"
echo "=== Mirroring $BUNDLE_ROOT -> $TARGET_DIR ==="
if command -v rsync >/dev/null 2>&1; then
  rsync -a --delete --exclude='.terraform' --exclude='_build_stage' --exclude='__pycache__' --exclude='.git' "$BUNDLE_ROOT/" "$TARGET_DIR/"
else
  cp -a "$BUNDLE_ROOT/." "$TARGET_DIR/"
fi
echo "[OK] Mirror complete at $TARGET_DIR"
