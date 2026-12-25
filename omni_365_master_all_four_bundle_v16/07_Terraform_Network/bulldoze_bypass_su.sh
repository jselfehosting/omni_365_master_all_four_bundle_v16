#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
export OMNI_BYPASS_SU=1
exec bash "$ROOT_DIR/bulldoze_and_terraform.sh" --bypass-su "$@"
