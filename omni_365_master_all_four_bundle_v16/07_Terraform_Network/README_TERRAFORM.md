# Omni 365 Terraform Network Package (Bulldoze + Superuser / Bypass)

## Quick Start

### Windows (Administrator / Forced Superuser)
1. Double-click `bulldoze_and_terraform.cmd` (or run `.\bulldoze_and_terraform.ps1`).
2. To run without UAC elevation, double-click `bulldoze_bypass_su.cmd` (or pass `-BypassSu`).

### Linux / Android Termux
1. Extract the zip first: `unzip -o omni_365_master_all_four_bundle_v16.zip -d ~/omni_365`
2. Enter the directory: `cd ~/omni_365/07_Terraform_Network`
3. If Android Termux reports `No such file or directory` on `./script.sh` (because `/usr/bin/env` is absent without `termux-exec`), either run with `bash` explicitly:
   `bash bulldoze_bypass_su.sh`
   or fix shebangs once:
   `termux-fix-shebang *.sh */*.sh && ./bulldoze_bypass_su.sh`
4. To run with forced root (`sudo`/`tsu`), use `bash bulldoze_and_terraform.sh`.

## Offline Mirror & Custom LAN IPs
- Run `prepare_offline_mirror.ps1` or `bash prepare_offline_mirror.sh` once while online to populate `providers_mirror/`.
- Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` to set custom LAN IPs.
