# Offline Terraform Provider Mirror & Lockfile Guide

Because `.terraform.lock.hcl` requires cryptographic `h1:` / `zh:` hashes computed from the actual downloaded provider binaries (`hashicorp/local` ~> 2.5 and `hashicorp/null` ~> 3.2), generate the lockfile and local mirror once while online:

## 1. Cache Providers & Generate `.terraform.lock.hcl` (One-Time Online Step)
- **Windows (PowerShell):** `.\prepare_offline_mirror.ps1`
- **Linux / Termux:** `chmod +x prepare_offline_mirror.sh && ./prepare_offline_mirror.sh`

This populates `./providers_mirror/` and writes `terraform/.terraform.lock.hcl` for `windows_amd64`, `linux_amd64`, and `linux_arm64`.

## 2. Air-Gapped / Offline Execution
Once `./providers_mirror/` exists:
- `bulldoze_and_terraform.cmd` / `bulldoze_and_terraform.ps1` and `bulldoze_and_terraform.sh` automatically detect `../providers_mirror` and run `terraform init -plugin-dir=../providers_mirror` with zero internet access.
- Alternatively, set `TF_CLI_CONFIG_FILE=./offline_cli.tfrc` before running `terraform init`.

## 3. Custom LAN IP Overrides
Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` and set `network_cidr`, `windows_host_ip`, `android_host_ip`, and `proxy_host_ip`. The bulldoze runners automatically pass `-var-file=terraform.tfvars` when present.
