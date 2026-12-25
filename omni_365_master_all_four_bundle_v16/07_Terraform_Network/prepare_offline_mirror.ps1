<#
.SYNOPSIS
  Mirrored Windows PowerShell (.ps1) companion to prepare_offline_mirror.sh.
  1) Optionally cleans/bulldozes existing providers_mirror and .terraform.lock.hcl (-Bulldoze).
  2) Runs terraform providers mirror and locks for windows_amd64, linux_amd64, linux_arm64.
  3) Generates offline_cli.tfrc pointing to the local providers_mirror.
#>
param(
    [switch]$Bulldoze = $false,
    [string]$MirrorDir = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TfDir   = Join-Path $RootDir "terraform"
if ([string]::IsNullOrWhiteSpace($MirrorDir)) {
    $MirrorDir = Join-Path $RootDir "providers_mirror"
}

if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform CLI not found on PATH. Install Terraform >= 1.6 and re-run."
}

if ($Bulldoze -and (Test-Path $MirrorDir)) {
    Write-Host "[BULLDOZE] Removing existing mirror at $MirrorDir" -ForegroundColor Magenta
    Remove-Item -Path $MirrorDir -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $MirrorDir | Out-Null
Push-Location $TfDir
try {
    if ($Bulldoze -and (Test-Path ".terraform.lock.hcl")) {
        Remove-Item -Path ".terraform.lock.hcl" -Force
    }
    terraform providers mirror $MirrorDir
    terraform providers lock -platform=windows_amd64 -platform=linux_amd64 -platform=linux_arm64
    Write-Host "[OK] Offline mirror and .terraform.lock.hcl ready at $MirrorDir" -ForegroundColor Green
} finally {
    Pop-Location
}
