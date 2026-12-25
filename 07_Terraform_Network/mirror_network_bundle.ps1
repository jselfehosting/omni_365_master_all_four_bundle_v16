<#
.SYNOPSIS
  Mirrored Windows PowerShell (.ps1) companion to mirror_network_bundle.sh.
  Mirrors the full Omni 365 / GenesisAI master bundle (01..07 + concordance + providers_mirror)
  to a target directory using robocopy /MIR, with optional -ForceSuperuser or -BypassSu.
#>
param(
    [string]$TargetDir = "",
    [switch]$ForceSuperuser = $false,
    [switch]$BypassSu = $false,
    [switch]$Bulldoze = $false
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ($env:OMNI_BYPASS_SU -eq "1") { $BypassSu = $true }

if ($ForceSuperuser -and (-not $BypassSu)) {
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "[ELEVATE] Superuser required. Relaunching with UAC (pass -BypassSu to skip)..." -ForegroundColor Yellow
        $argStr = "-NoProfile -ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Path)`" -ForceSuperuser"
        if (-not [string]::IsNullOrWhiteSpace($TargetDir)) { $argStr += " -TargetDir `"$TargetDir`"" }
        if ($Bulldoze) { $argStr += " -Bulldoze" }
        Start-Process powershell -Verb RunAs -ArgumentList $argStr
        exit 0
    }
}

$TfRoot     = Split-Path -Parent $MyInvocation.MyCommand.Path
$BundleRoot = Split-Path -Parent $TfRoot
if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    $TargetDir = Join-Path (Split-Path -Parent $BundleRoot) "omni_365_mirror"
}

if ($Bulldoze -and (Test-Path $TargetDir)) {
    Write-Host "[BULLDOZE] Removing existing mirror target $TargetDir" -ForegroundColor Magenta
    Remove-Item -Path $TargetDir -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
Write-Host "=== Mirroring $BundleRoot -> $TargetDir (robocopy /MIR) ===" -ForegroundColor Cyan
robocopy $BundleRoot $TargetDir /MIR /XD .terraform _build_stage __pycache__ .git /NFL /NDL /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) {
    throw "Robocopy mirror failed with exit code $LASTEXITCODE"
}
Write-Host "[OK] Mirror complete at $TargetDir" -ForegroundColor Green
