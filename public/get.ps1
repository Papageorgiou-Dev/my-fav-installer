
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
        throw "Download failed."
    }

    $Content = [System.Text.Encoding]::UTF8.GetString(
        [byte[]]$Response.Content
    )

    if ($Content -notmatch 'MY FAV INSTALLER') {
        throw "Downloaded content failed verification."
    }

    Write-Host "[2/2] Installer downloaded successfully." -ForegroundColor Green

    Write-Host ""
    Write-Host "For safety, review installer.bat before running it."
    Write-Host "URL: $InstallerUrl" -ForegroundColor Cyan
}
catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
}

