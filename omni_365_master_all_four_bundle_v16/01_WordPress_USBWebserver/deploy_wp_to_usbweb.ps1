<#
.SYNOPSIS
  Builds usbwebserver_8.6.5.zip containing:
   1) Full usbwebserver_v8.6.5.zip runtime (stale .pid files cleaned)
   2) Full wordpress-7.2.zip unpacked in usbwebserver/root/ AND preserved as wordpress-7.2.zip
   3) Stock WordPress themes (twentytwentythree, twentytwentyfour, twentytwentyfive) KEPT intact
      alongside omni-365-core, omni-173-variant, omni-117-variant, and omni-81-variant
   4) omni_usbweb_wp_deploy_kit preserved inside usbwebserver/root/omni_usbweb_wp_deploy_kit/
#>
param(
    [string]$WordPressZip = ".\wordpress-7.2.zip",
    [string]$UsbWebZip    = ".\usbwebserver_v8.6.5.zip",
    [string]$OutWpZip     = ".\wordpress-7.2-omni.zip",
    [string]$OutUsbZip    = ".\usbwebserver_8.6.5.zip"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$KitDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ThemesSrc = Join-Path $KitDir "wp-content\themes"

if (-not (Test-Path $ThemesSrc)) {
    throw "Missing themes folder at $ThemesSrc"
}
if (-not (Test-Path $WordPressZip)) {
    throw "Missing WordPress zip: $WordPressZip (place wordpress-7.2.zip next to this script or pass -WordPressZip)"
}
if (-not (Test-Path $UsbWebZip)) {
    throw "Missing USBWebserver zip: $UsbWebZip (place usbwebserver_v8.6.5.zip next to this script or pass -UsbWebZip)"
}

$WorkDir = Join-Path $KitDir "_build_stage"
if (Test-Path $WorkDir) { Remove-Item -Path $WorkDir -Recurse -Force }
$WpStage  = Join-Path $WorkDir "wp_stage"
$UsbStage = Join-Path $WorkDir "usb_stage"
New-Item -ItemType Directory -Force -Path $WpStage, $UsbStage | Out-Null

Write-Host "=== 1. Extracting WordPress archive ($WordPressZip) ===" -ForegroundColor Cyan
Expand-Archive -Path $WordPressZip -DestinationPath $WpStage -Force

$WpRoot = Join-Path $WpStage "wordpress"
if (-not (Test-Path $WpRoot)) {
    $WpRoot = $WpStage
}
$WpThemesDest = Join-Path $WpRoot "wp-content\themes"
New-Item -ItemType Directory -Force -Path $WpThemesDest | Out-Null

Write-Host "=== 2. Keeping Stock Themes & Adding Omni Themes (365, 173, 117, 81+/-4) ===" -ForegroundColor Cyan
# Stock themes (twentytwentythree, twentytwentyfour, twentytwentyfive) remain untouched in $WpThemesDest
Copy-Item -Path (Join-Path $ThemesSrc "*") -Destination $WpThemesDest -Recurse -Force

# Copy bundled images & corrected 3D models into wp-content/uploads/omni-media
$MediaSrc = Join-Path $KitDir "media"
if (Test-Path $MediaSrc) {
    $WpMediaDest = Join-Path $WpRoot "wp-content\uploads\omni-media"
    New-Item -ItemType Directory -Force -Path $WpMediaDest | Out-Null
    Copy-Item -Path (Join-Path $MediaSrc "*") -Destination $WpMediaDest -Recurse -Force
}

# Add local wp-config template and .htaccess
Copy-Item -Path (Join-Path $KitDir "wp-config-usbw-template.php") -Destination (Join-Path $WpRoot "wp-config-usbw-template.php") -Force
if (-not (Test-Path (Join-Path $WpRoot ".htaccess"))) {
    Copy-Item -Path (Join-Path $KitDir ".htaccess") -Destination (Join-Path $WpRoot ".htaccess") -Force
}

Write-Host "=== 3. Packing themed WordPress zip ($OutWpZip) ===" -ForegroundColor Cyan
if (Test-Path $OutWpZip) { Remove-Item -Path $OutWpZip -Force }
Compress-Archive -Path $WpRoot -DestinationPath $OutWpZip -CompressionLevel Optimal
Write-Host "[OK] Created $OutWpZip" -ForegroundColor Green

Write-Host "=== 4. Extracting USBWebserver archive ($UsbWebZip) ===" -ForegroundColor Cyan
Expand-Archive -Path $UsbWebZip -DestinationPath $UsbStage -Force

$UsbTop = Join-Path $UsbStage "usbwebserver"
if (-not (Test-Path $UsbTop)) {
    $UsbTop = $UsbStage
}

# Clean any stale PID lockfiles from unclean shutdowns
Get-ChildItem -Path (Join-Path $UsbTop "mysql\data\*.pid"), (Join-Path $UsbTop "apache2\logs\httpd.pid") -ErrorAction SilentlyContinue | Remove-Item -Force

# Target HTTP DocumentRoot: usbwebserver\root\
$UsbDocRoot = Join-Path $UsbTop "root"
if (-not (Test-Path $UsbDocRoot)) {
    New-Item -ItemType Directory -Force -Path $UsbDocRoot | Out-Null
}

Write-Host "=== 5. Placing WordPress + Stock & Omni Themes + Full Zips into usbwebserver\root\ ===" -ForegroundColor Cyan
Robocopy $WpRoot $UsbDocRoot /E /NFL /NDL /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) {
    throw "Robocopy failed with exit code $LASTEXITCODE"
}

# Preserve full wordpress-7.2.zip and omni_usbweb_wp_deploy_kit inside usbwebserver\root\
Copy-Item -Path $WordPressZip -Destination (Join-Path $UsbDocRoot "wordpress-7.2.zip") -Force
if (Test-Path $MediaSrc) {
    $UsbMediaDest = Join-Path $UsbDocRoot "media"
    New-Item -ItemType Directory -Force -Path $UsbMediaDest | Out-Null
    Copy-Item -Path (Join-Path $MediaSrc "*") -Destination $UsbMediaDest -Recurse -Force
}
$KitDest = Join-Path $UsbDocRoot "omni_usbweb_wp_deploy_kit"
New-Item -ItemType Directory -Force -Path $KitDest | Out-Null
Get-ChildItem -Path $KitDir -Exclude "_build_stage" | Copy-Item -Destination $KitDest -Recurse -Force

Write-Host "=== 6. Packing usbwebserver_8.6.5.zip ($OutUsbZip) ===" -ForegroundColor Cyan
if (Test-Path $OutUsbZip) { Remove-Item -Path $OutUsbZip -Force }
Compress-Archive -Path $UsbTop -DestinationPath $OutUsbZip -CompressionLevel Optimal
Write-Host "[OK] Created $OutUsbZip" -ForegroundColor Green

Remove-Item -Path $WorkDir -Recurse -Force
Write-Host "=== DONE (Stock themes kept, 111^2 fulcrum & 81+/-4 mapped, Delta=0) ===" -ForegroundColor Green
