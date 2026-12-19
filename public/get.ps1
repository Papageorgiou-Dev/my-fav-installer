
# Self-elevate to Administrator if needed
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command "irm https://my-fav-installer.vercel.app | iex"' -Verb RunAs
    exit
}

$ErrorActionPreference = "Stop"

$BatchUrl = "https://my-fav-installer.vercel.app/installer.bat"
$TempFile = Join-Path $env:TEMP "SilentInstaller.bat"

try {
    Write-Host "Fetching installer..." -ForegroundColor Cyan

    Invoke-WebRequest -Uri $BatchUrl -OutFile $TempFile

    if ((Get-Item $TempFile).Length -lt 100) {
        throw "Downloaded installer is unexpectedly small."
    }

    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$TempFile`"" -Wait
}
catch {
    Write-Host "Installer failed: $_" -ForegroundColor Red
    Read-Host "Press Enter to exit"
}
finally {
    Remove-Item $TempFile -Force -ErrorAction SilentlyContinue
}
