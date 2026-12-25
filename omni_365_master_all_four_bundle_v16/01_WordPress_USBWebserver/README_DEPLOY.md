# Omni 365 WordPress + USBWebserver v8.6.5 Deployment Kit

## Contents
- `wp-content/themes/omni-365-core/` (Parent 3-theme core: 365 Macro, 173 Bridge, 117 Spine + `736 -> 732 (+4)` NIV roll + live `?token=...` decoder)
- `wp-content/themes/omni-173-variant/` (`173` Whole Variant child theme)
- `wp-content/themes/omni-117-variant/` (`117` Canonical Spine Variant child theme)
- `wp-content/themes/omni-81-variant/` (`81 - 4 = 77` Return Variant child theme)
- `verified_notebook_concordance_v4.xlsx` (Full 423-item Master Inventory & 4-endpoint closure ledger)
- `deploy_wp_to_usbweb.ps1` / `deploy_wp_to_usbweb.cmd`
- `wp-config-usbw-template.php` & `.htaccess`

## How to Run on Windows
1. Extract this kit into a clean folder (e.g., `C:\wp_build\`) alongside your `wordpress-7.2.zip` and `usbwebserver_v8.6.5.zip`.
2. Double-click `deploy_wp_to_usbweb.cmd` (or run `powershell -ExecutionPolicy Bypass -File .\deploy_wp_to_usbweb.ps1`).
3. It outputs:
   - `wordpress-7.2-omni.zip` (WordPress with all 4 Omni themes applied)
   - `usbwebserver_v8.6.5_wordpress_omni.zip` (USBWebserver with WordPress + Omni themes placed cleanly in `usbwebserver/root/` and stale `.pid` lockfiles removed)
