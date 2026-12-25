#Requires -RunAsAdministrator
<#
.SYNOPSIS
  Forced-superuser clean reorganization for local generative-ai-main / generate-ai-main.
  Separates custom GenesisAi and WWW-Language-Sphere-Tree from upstream samples,
  rescues misplaced HTML/TXT notes from __pycache__, and purges stale sync artifacts.
#>
param(
    [string]$TargetDir = ".",
    [switch]$RemoveUpstream = $false
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "SUPERUSER_REQUIRED: Run PowerShell as Administrator."
}

Push-Location $TargetDir
try {
    $targetDirs = @("scripts", "docs", "dist")
    if (-not $RemoveUpstream) { $targetDirs += "upstream-samples" }
    foreach ($dir in $targetDirs) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }

    $pycache = "GenesisAi\integration\__pycache__"
    if (Test-Path $pycache) {
        Get-ChildItem -Path $pycache -File | Where-Object { $_.Extension -in @(".html", ".txt") } | ForEach-Object {
            Move-Item -Path $_.FullName -Destination "docs\" -Force
        }
        Remove-Item -Path $pycache -Recurse -Force
    }

    Get-ChildItem -Path ".cloud-build\clone-repo" -Filter "*.device-*" -ErrorAction SilentlyContinue | Remove-Item -Force
    Get-ChildItem -Recurse -Directory -Filter "_notes" -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force
    if (Test-Path "merge-conflicts") { Remove-Item -Path "merge-conflicts" -Recurse -Force }

    Get-ChildItem -Path "." -Filter "*.apk" -File | ForEach-Object {
        Move-Item -Path $_.FullName -Destination "dist\" -Force
    }

    $docFiles = @(
        "INSTALL-ANDROID.txt", "LATIN-CENTER-CORRECTION.txt", "MERGE-README.txt",
        "SPHERE-UPDATE-README.txt", "Mapping the 7-Diamond `$Delta`-Engin.txt",
        "indexbook.txt", "main.txt", "RESOURCES.md"
    )
    foreach ($doc in $docFiles) {
        if (Test-Path $doc) { Move-Item -Path $doc -Destination "docs\" -Force }
    }

    $scriptFiles = @("setup.ps1", "setup-node.ps1", "start.ps1", "start.cmd", "run-engine.sh", "run-engine.cmd")
    foreach ($scr in $scriptFiles) {
        if (Test-Path $scr) { Move-Item -Path $scr -Destination "scripts\" -Force }
    }
    if (Test-Path "setup-env\setup.ps1") { Remove-Item -Path "setup-env\setup.ps1" -Force }
    if ((Test-Path "setup-env") -and @(Get-ChildItem "setup-env").Count -eq 0) {
        Remove-Item -Path "setup-env" -Force
    }

    $upstreamDirs = @("gemini", "genkit", "open-models", "partner-models", "rag-grounding", "search", "translation", "vision", "workshops")
    foreach ($up in $upstreamDirs) {
        if (Test-Path $up) {
            if ($RemoveUpstream) {
                Remove-Item -Path $up -Recurse -Force
            } else {
                Move-Item -Path $up -Destination "upstream-samples\" -Force
            }
        }
    }
    Write-Host "[OK] generative-ai-main reorganized cleanly." -ForegroundColor Green
} finally {
    Pop-Location
}
