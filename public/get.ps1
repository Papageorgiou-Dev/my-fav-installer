# Self-elevate get.ps1 to Admin if needed
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"irm https://my-fav-installer.vercel.app | iex`"" -Verb RunAs
    exit
}

$ErrorActionPreference = "Stop"

$BatchUrl = "https://my-fav-installer.vercel.app"
$TempFile = Join-Path $env:TEMP "SilentInstaller_$(Get-Random).bat"

try {
    Write-Host "Fetching installer..." -ForegroundColor Cyan
    Invoke-RestMethod -Uri $BatchUrl -OutFile $TempFile
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$TempFile`"" -Wait
}
finally {
    if (Test-Path $TempFile) {
        Remove-Item -Path $TempFile -Force -ErrorAction SilentlyContinue
    }
}
