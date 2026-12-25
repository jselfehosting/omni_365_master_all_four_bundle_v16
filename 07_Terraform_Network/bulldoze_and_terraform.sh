#!/usr/bin/env bash
set -euo pipefail

BYPASS_SU="${OMNI_BYPASS_SU:-0}"
PASSTHROUGH_ARGS=()
for arg in "$@"; do
  case "$arg" in
    --bypass-su|--no-su|--user)
      BYPASS_SU=1
      ;;
    *)
      PASSTHROUGH_ARGS+=("$arg")
      ;;
  esac
done

# Forced superuser check (bypassed when --bypass-su / --no-su / OMNI_BYPASS_SU=1)
if [ "$BYPASS_SU" -eq 1 ]; then
  echo "[BYPASS_SU] Superuser check bypassed; running in userspace (uid=$(id -u))."
elif [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    exec sudo -E bash "$0" "${PASSTHROUGH_ARGS[@]}"
  elif command -v tsu >/dev/null 2>&1; then
    exec tsu -c "bash $0 ${PASSTHROUGH_ARGS[*]:-}"
  else
    echo "[ERROR] SUPERUSER_REQUIRED: Run as root (uid=0) via sudo, su, or tsu, or pass --bypass-su." >&2
    exit 1
  fi
fi

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
TF_DIR="$ROOT_DIR/terraform"
OUT_DIR="$ROOT_DIR/out"
MIRROR_DIR="$ROOT_DIR/providers_mirror"

if [ ! -d "$TF_DIR" ]; then
  echo "[ERROR] Missing Terraform directory: $TF_DIR (make sure the zip is fully extracted)." >&2
  exit 1
fi
mkdir -p "$OUT_DIR"

echo "=== BULLDOZE MODE: Purging stale Terraform state ==="
rm -rf "$TF_DIR/.terraform" "$TF_DIR/terraform.tfstate" "$TF_DIR/terraform.tfstate.backup"
if [ ! -d "$MIRROR_DIR" ]; then
  rm -f "$TF_DIR/.terraform.lock.hcl"
fi

if [ -f "$ROOT_DIR/generate-ai-main.zip" ]; then
  echo "=== Unpacking & Reorganizing generate-ai-main.zip ==="
  mkdir -p "$ROOT_DIR/generative-ai-main"
  unzip -o "$ROOT_DIR/generate-ai-main.zip" -d "$ROOT_DIR/generative-ai-main" >/dev/null
  OMNI_BYPASS_SU="$BYPASS_SU" bash "$ROOT_DIR/generative-ai-main/reorganize_genesis.sh" "$ROOT_DIR/generative-ai-main"
fi

if ! command -v terraform >/dev/null 2>&1; then
  echo "[ERROR] terraform CLI not found on PATH. Install Terraform >= 1.6 and re-run." >&2
  exit 1
fi

cd "$TF_DIR"
if [ -d "$MIRROR_DIR" ]; then
  echo "=== Initializing from offline providers_mirror ==="
  terraform init -plugin-dir="$MIRROR_DIR"
else
  terraform init -upgrade
fi

APPLY_ARGS=(-auto-approve -replace="null_resource.bulldoze_reprovision_hook")
if [ -f "$TF_DIR/terraform.tfvars" ]; then
  APPLY_ARGS+=(-var-file="$TF_DIR/terraform.tfvars")
fi
if [ "$BYPASS_SU" -eq 1 ]; then
  APPLY_ARGS+=(-var="force_superuser=false")
fi
terraform apply "${APPLY_ARGS[@]}"
echo "=== TERRAFORM NETWORK PROVISIONING COMPLETE ==="
