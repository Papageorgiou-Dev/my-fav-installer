
$ErrorActionPreference = "Stop"

$InstallerUrl = "https://my-fav-installer.vercel.app/installer.bat"

try {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "          MY FAV INSTALLER" -ForegroundColor White
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Host "[1/2] Downloading installer..." -ForegroundColor Yellow

    $Response = Invoke-WebRequest -Uri $InstallerUrl

    if ($Response.StatusCode -ne 200) {
        throw "Installer download failed."
    }

    Write-Host "[2/2] Starting installer..." -ForegroundColor Green

    Invoke-Expression $Response.Content
}
catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
}

