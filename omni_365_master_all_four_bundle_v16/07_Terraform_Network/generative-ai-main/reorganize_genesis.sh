#!/usr/bin/env bash
set -euo pipefail

BYPASS_SU="${OMNI_BYPASS_SU:-0}"
for arg in "$@"; do
  case "$arg" in
    --bypass-su|--no-su|--user) BYPASS_SU=1 ;;
  esac
done

if [ "$BYPASS_SU" -ne 1 ] && [ "$(id -u)" -ne 0 ]; then
  echo "[ERROR] SUPERUSER_REQUIRED: Re-run with sudo/tsu, or pass --bypass-su / OMNI_BYPASS_SU=1." >&2
  exit 1
fi

TARGET_DIR="${1:-.}"
REMOVE_UPSTREAM="${2:-false}"
if [ ! -d "$TARGET_DIR" ]; then
  echo "[ERROR] Directory not found: $TARGET_DIR" >&2
  exit 1
fi
cd "$TARGET_DIR"

mkdir -p scripts docs dist
if [ "$REMOVE_UPSTREAM" != "true" ]; then
  mkdir -p upstream-samples
fi

if [ -d "GenesisAi/integration/__pycache__" ]; then
  find "GenesisAi/integration/__pycache__" -maxdepth 1 -type f \( -name "*.html" -o -name "*.txt" \) -exec mv -f {} docs/ \;
  rm -rf "GenesisAi/integration/__pycache__"
fi

rm -f .cloud-build/clone-repo/*.device-* 2>/dev/null || true
find . -type d -name "_notes" -exec rm -rf {} + 2>/dev/null || true
rm -rf merge-conflicts 2>/dev/null || true

find . -maxdepth 1 -type f -name "*.apk" -exec mv -f {} dist/ \;

for doc in INSTALL-ANDROID.txt LATIN-CENTER-CORRECTION.txt MERGE-README.txt SPHERE-UPDATE-README.txt indexbook.txt main.txt RESOURCES.md; do
  [ -f "$doc" ] && mv -f "$doc" docs/
done

for scr in setup.ps1 setup-node.ps1 start.ps1 start.cmd run-engine.sh run-engine.cmd; do
  [ -f "$scr" ] && mv -f "$scr" scripts/
done
rm -f setup-env/setup.ps1 2>/dev/null || true
rmdir setup-env 2>/dev/null || true

for up in gemini genkit open-models partner-models rag-grounding search translation vision workshops; do
  if [ -d "$up" ]; then
    if [ "$REMOVE_UPSTREAM" = "true" ]; then
      rm -rf "$up"
    else
      mv -f "$up" upstream-samples/
    fi
  fi
done

echo "[OK] generative-ai-main reorganized cleanly."
