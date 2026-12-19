
$ErrorActionPreference = "Stop"

$InstallerUrl = "https://my-fav-installer.vercel.app/installer.ps1"
$TempFile = Join-Path $env:TEMP "MyFavInstaller.ps1"

try {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "          MY FAV INSTALLER" -ForegroundColor White
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Host "[1/3] Downloading installer..." -ForegroundColor Yellow

    Invoke-WebRequest `
        -Uri $InstallerUrl `
        -OutFile $TempFile `
        -UseBasicParsing

    if (!(Test-Path $TempFile)) {
        throw "Installer download failed."
    }

    $Content = Get-Content $TempFile -Raw

    if ($Content -notmatch 'MY FAV INSTALLER') {
        throw "Downloaded file did not pass content verification."
    }

    Write-Host "[2/3] Download verified." -ForegroundColor Green

    Write-Host "[3/3] Starting installer..." -ForegroundColor Yellow

    $PowerShell = (Get-Command pwsh.exe -ErrorAction SilentlyContinue).Source

    if (!$PowerShell) {
        $PowerShell = (Get-Command powershell.exe -ErrorAction Stop).Source
    }

    & $PowerShell -NoProfile -File $TempFile
}
catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
}
finally {
    Remove-Item $TempFile -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Read-Host "Press Enter to exit"
