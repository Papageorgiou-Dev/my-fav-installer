
$ErrorActionPreference = "Continue"

$Apps = @(
    @{ Name = "Brave Browser"; ID = "Brave.Brave" }
    @{ Name = "LibreWolf"; ID = "LibreWolf.LibreWolf" }
    @{ Name = "Discord"; ID = "Discord.Discord" }
    @{ Name = "Python"; ID = "Python.Python.3.13" }
    @{ Name = "AnyDesk"; ID = "AnyDesk.AnyDesk" }
    @{ Name = "TeamViewer"; ID = "TeamViewer.TeamViewer" }
    @{ Name = "CPU-Z"; ID = "CPUID.CPU-Z" }
    @{ Name = "WinRAR"; ID = "RARLab.WinRAR" }
    @{ Name = "Notepad++"; ID = "Notepad++.Notepad++" }
)

function Show-Menu {
    Clear-Host
    Write-Host ""
    Write-Host "  ======================================" -ForegroundColor Cyan
    Write-Host "          MY FAV INSTALLER" -ForegroundColor White
    Write-Host "  ======================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  [1] Install Applications"
    Write-Host "  [2] Update Applications"
    Write-Host "  [3] System Information"
    Write-Host "  [4] Cleanup Temporary Files"
    Write-Host "  [0] Exit"
    Write-Host ""
}

function Install-Applications {
    Clear-Host
    Write-Host "MY FAV INSTALLER - APPLICATIONS" -ForegroundColor Cyan
    Write-Host ""

    for ($i = 0; $i -lt $Apps.Count; $i++) {
        Write-Host "  [$($i + 1)] $($Apps[$i].Name)"
    }

    Write-Host ""
    Write-Host "  [A] Install All"
    Write-Host "  [0] Back"

    $Choice = Read-Host "`nSelect application numbers (e.g. 1,3,5)"

    if ($Choice -eq "0") { return }

    if ($Choice -eq "A" -or $Choice -eq "a") {
        $Selected = $Apps
    }
    else {
        $Selected = @()

        foreach ($Number in ($Choice -split ',')) {
            $Index = 0
            if ([int]::TryParse($Number.Trim(), [ref]$Index)) {
                if ($Index -ge 1 -and $Index -le $Apps.Count) {
                    $Selected += $Apps[$Index - 1]
                }
            }
        }
    }

    foreach ($App in $Selected) {
        Write-Host "`nInstalling $($App.Name)..." -ForegroundColor Yellow

        winget install --id $App.ID -e `
            --source winget `
            --silent `
            --accept-package-agreements `
            --accept-source-agreements

        if ($LASTEXITCODE -eq 0) {
            Write-Host "[SUCCESS] $($App.Name)" -ForegroundColor Green
        }
        else {
            Write-Host "[FAILED] $($App.Name) - Exit code: $LASTEXITCODE" -ForegroundColor Red
        }
    }

    Read-Host "`nPress Enter to continue"
}

function Update-Applications {
    Write-Host "`nChecking application updates..." -ForegroundColor Cyan
    winget upgrade --all --accept-package-agreements --accept-source-agreements
    Read-Host "`nPress Enter to continue"
}

function Show-SystemInfo {
    Get-ComputerInfo |
        Select-Object WindowsProductName, WindowsVersion, OsArchitecture

    Read-Host "`nPress Enter to continue"
}

function Cleanup-Temp {
    Write-Host "`nCleaning temporary files..." -ForegroundColor Yellow

    $TempPath = Join-Path $env:LOCALAPPDATA "Temp"

    Get-ChildItem -LiteralPath $TempPath -Force -ErrorAction SilentlyContinue |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host "Cleanup completed." -ForegroundColor Green
    Read-Host "Press Enter to continue"
}

do {
    Show-Menu
    $Choice = Read-Host "  Enter choice"

    switch ($Choice) {
        "1" { Install-Applications }
        "2" { Update-Applications }
        "3" { Show-SystemInfo }
        "4" { Cleanup-Temp }
        "0" { break }
        default {
            Write-Host "Invalid option." -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
} while ($true)

Clear-Host
Write-Host "Thank you for using My Fav Installer!" -ForegroundColor Cyan
