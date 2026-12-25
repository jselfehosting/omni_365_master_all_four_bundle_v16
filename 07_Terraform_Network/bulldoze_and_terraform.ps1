<#
.SYNOPSIS
  Terraform network provisioning with Bulldoze clean-slate reset and optional -BypassSu.
  1) By default, enforces Windows Administrator elevation (auto-prompts UAC).
     Pass -BypassSu or set $env:OMNI_BYPASS_SU="1" to run in standard user mode without UAC/su.
  2) Bulldozes stale local .terraform/, state files, and stops user-accessible
     USBWebserver processes (httpd_usbwv8 / mysqld_usbwv8).
  3) Unpacks/reorganizes local generative-ai-main (or generate-ai-main.zip) if present.
  4) Uses offline providers_mirror if present; otherwise runs terraform init -upgrade.
#>
param(
    [switch]$Bulldoze = $true,
    [switch]$BypassSu = $false,
    [string]$GenAiZip = ".\generate-ai-main.zip"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ($env:OMNI_BYPASS_SU -eq "1") { $BypassSu = $true }

if (-not $BypassSu) {
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "[ELEVATE] Superuser required. Relaunching with UAC (pass -BypassSu to skip)..." -ForegroundColor Yellow
        $argsList = "-NoProfile -ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Path)`""
        Start-Process powershell -Verb RunAs -ArgumentList $argsList
        exit 0
    }
} else {
    Write-Host "[BYPASS_SU] Superuser check bypassed; running in standard user mode." -ForegroundColor Yellow
}

$RootDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$TfDir     = Join-Path $RootDir "terraform"
$OutDir    = Join-Path $RootDir "out"
$MirrorDir = Join-Path $RootDir "providers_mirror"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

if ($Bulldoze) {
    Write-Host "=== BULLDOZE MODE: Cleaning stale state & local processes ===" -ForegroundColor Magenta
    foreach ($procName in @("mysqld_usbwv8", "httpd_usbwv8")) {
        Get-Process -Name $procName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    $staleList = @(
        (Join-Path $TfDir ".terraform"),
        (Join-Path $TfDir "terraform.tfstate"),
        (Join-Path $TfDir "terraform.tfstate.backup")
    )
    if (-not (Test-Path $MirrorDir)) {
        $staleList += (Join-Path $TfDir ".terraform.lock.hcl")
    }
    foreach ($stale in $staleList) {
        if (Test-Path $stale) { Remove-Item -Path $stale -Recurse -Force }
    }
}

$GenAiTarget = Join-Path $RootDir "generative-ai-main"
if (Test-Path $GenAiZip) {
    Write-Host "=== Unpacking & Reorganizing $GenAiZip ===" -ForegroundColor Cyan
    Expand-Archive -Path $GenAiZip -DestinationPath $GenAiTarget -Force
    & (Join-Path $GenAiTarget "reorganize_genesis.ps1") -TargetDir $GenAiTarget
}

if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform CLI not found on PATH. Install Terraform >= 1.6 (e.g. winget install Hashicorp.Terraform) and re-run."
}

Push-Location $TfDir
try {
    if (Test-Path $MirrorDir) {
        Write-Host "=== Initializing from offline providers_mirror ===" -ForegroundColor Cyan
        terraform init -plugin-dir="$MirrorDir"
    } else {
        terraform init -upgrade
    }
    $applyArgs = @("apply", "-auto-approve")
    if ($Bulldoze) { $applyArgs += "-replace=null_resource.bulldoze_reprovision_hook" }
    $tfvars = Join-Path $TfDir "terraform.tfvars"
    if (Test-Path $tfvars) { $applyArgs += "-var-file=$tfvars" }
    if ($BypassSu) { $applyArgs += "-var=force_superuser=false" }
    & terraform @applyArgs
    Write-Host "=== TERRAFORM NETWORK PROVISIONING COMPLETE ===" -ForegroundColor Green
} finally {
    Pop-Location
}
