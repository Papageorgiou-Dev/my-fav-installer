
$ErrorActionPreference = "Stop"

$InstallerUrl = "https://my-fav-installer.vercel.app/installer.bat"
$DownloadPath = Join-Path $env:USERPROFILE "Downloads"
$InstallerPath = Join-Path $DownloadPath "MyFavInstaller.bat"

try {
    Write-Host ""
    Write-Host "====================================" -ForegroundColor Cyan
    Write-Host "       MY FAV INSTALLER" -ForegroundColor White
    Write-Host "====================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Host "[1/2] Downloading installer..." -ForegroundColor Yellow

    Invoke-WebRequest -Uri $InstallerUrl -OutFile $InstallerPath

    if (!(Test-Path $InstallerPath) -or (Get-Item $InstallerPath).Length -lt 100) {
        throw "Downloaded file is missing or invalid."
    }

    Write-Host "[2/2] Download completed!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Saved to: $InstallerPath" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Review the file before running it."
}
catch {
    Write-Host "ERROR: $_" -ForegroundColor Red
}

Read-Host "Press Enter to exit"
