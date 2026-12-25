<#
.SYNOPSIS
  Creates a native Microsoft Publisher (.pub) file from Omni_365_Core_Publisher_Edition.docx
  using Windows COM automation (Publisher.Application) when Microsoft Publisher is installed.
#>
$ErrorActionPreference = "Stop"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Docx = Join-Path $Here "Omni_365_Core_Publisher_Edition.docx"
$PubOut = Join-Path $Here "Omni_365_Core_Publication.pub"

if (-not (Test-Path $Docx)) {
    throw "Missing $Docx"
}

try {
    $pub = New-Object -ComObject Publisher.Application
    $pub.Visible = $true
    $doc = $pub.Open($Docx)
    $doc.SaveAs($PubOut)
    Write-Host "[OK] Saved native MS Publisher file: $PubOut" -ForegroundColor Green
} catch {
    Write-Warning "Microsoft Publisher COM automation unavailable or failed: $_"
    Write-Host "Manual fallback: Open Microsoft Publisher -> File -> Open / Import Word Document -> select Omni_365_Core_Publisher_Edition.docx" -ForegroundColor Yellow
}
