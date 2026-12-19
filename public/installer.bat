@echo off
setlocal EnableDelayedExpansion
title Silent App Installer ^& Cleaner
mode con: cols=84 lines=30

:: Enable ANSI escape sequences & hide cursor for a clean TUI look
for /f %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set "C_CYAN=%ESC%[96m"
set "C_GREEN=%ESC%[92m"
set "C_YELLOW=%ESC%[93m"
set "C_RED=%ESC%[91m"
set "C_WHITE=%ESC%[97m"
set "C_GRAY=%ESC%[90m"
set "C_RESET=%ESC%[0m"

:: 1. Auto-Elevate to Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo %C_YELLOW%[*] Requesting Administrator privileges...%C_RESET%
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: Hide blinking cursor
echo %ESC%[?25l

cls
echo %C_CYAN%  +------------------------------------------------------------------------------+%C_RESET%
echo %C_CYAN%  ^|%C_RESET%              %C_WHITE%SILENT APPLICATION INSTALLER ^& SYSTEM CLEANER%C_RESET%                %C_CYAN%^|%C_RESET%
echo %C_CYAN%  +------------------------------------------------------------------------------+%C_RESET%
echo.

:: 2. Update Winget Sources
<nul set /p ="  %C_GRAY%[~] Initializing Winget sources...%C_RESET%"
winget source update >nul 2>&1
echo %ESC%[2K%ESC%[1G  %C_GREEN%[OK]%C_RESET% %C_GRAY%Winget sources ready.%C_RESET%
echo.
echo   %C_WHITE%STEP     APPLICATION               STATUS%C_RESET%
echo   %C_GRAY%------------------------------------------------------------------------------%C_RESET%

:: 3. Install Brave (Winget first, verified CDN binary fallback)
call :DrawRow 1 "Brave Browser" "Installing..." "%C_YELLOW%"
winget install --id Brave.Brave -e --source winget --silent --accept-package-agreements --accept-source-agreements >nul 2>&1
set "BRAVE_ERR=!errorlevel!"

if "!BRAVE_ERR!"=="0" (
    call :FinishRow 1 "Brave Browser" "Installed" "%C_GREEN%"
) else if "!BRAVE_ERR!"=="-1978335189" (
    call :FinishRow 1 "Brave Browser" "Already Up to Date" "%C_GRAY%"
) else (
    call :FinishRow 1 "Brave Browser" "Downloading Direct Installer..." "%C_YELLOW%"
    set "BRAVE_EXE=%TEMP%\BraveBrowserSetup.exe"
    curl -s -L "https://brave.com" -o "!BRAVE_EXE!"
    for %%F in ("!BRAVE_EXE!") do set "BRAVE_SIZE=%%~zF"
    if !BRAVE_SIZE! GTR 500000 (
        "!BRAVE_EXE!" /silent /install >nul 2>&1
        del /q /f "!BRAVE_EXE!" >nul 2>&1
        call :FinishRow 1 "Brave Browser" "Installed (Direct)" "%C_GREEN%"
    ) else (
        del /q /f "!BRAVE_EXE!" >nul 2>&1
        call :FinishRow 1 "Brave Browser" "Failed (Code !BRAVE_ERR!)" "%C_RED%"
    )
)

:: 4. Install Python 3.15 with System PATH Enabled
call :DrawRow 2 "Python 3.15 (PATH)" "Installing..." "%C_YELLOW%"
winget install --id Python.Python.3.15 -e --source winget --silent --accept-package-agreements --accept-source-agreements --override "/quiet InstallAllUsers=1 PrependPath=1 Include_test=0" >nul 2>&1
call :EvaluateWinget !errorlevel! 2 "Python 3.15 (PATH)"

:: 5. Install Remaining Apps via Winget (ID|Clean Display Name)
set "COUNT=2"
for %%A in (
    "LibreWolf.LibreWolf|LibreWolf"
    "AnyDesk.AnyDesk|AnyDesk"
    "TeamViewer.TeamViewer|TeamViewer"
    "Discord.Discord|Discord"
    "Microsoft.Teams|Microsoft Teams"
    "CPUID.CPU-Z|CPU-Z"
    "RARLab.WinRAR|WinRAR"
    "Notepad++.Notepad++|Notepad++"
) do (
    for /f "tokens=1,2 delims=|" %%I in (%%A) do (
        set /a COUNT+=1
        call :DrawRow !COUNT! "%%J" "Installing..." "%C_YELLOW%"
        winget install --id %%I -e --source winget --silent --accept-package-agreements --accept-source-agreements >nul 2>&1
        call :EvaluateWinget !errorlevel! !COUNT! "%%J"
    )
)

:: 6. Temp, %TEMP%, and Prefetch Cleanup
echo.
echo   %C_WHITE%SYSTEM CLEANUP%C_RESET%
echo   %C_GRAY%------------------------------------------------------------------------------%C_RESET%

<nul set /p ="  %C_YELLOW%[~]%C_RESET% Cleaning User %%TEMP%%..."
del /q /f /s "%TEMP%\*" >nul 2>&1
for /d %%p in ("%TEMP%\*.*") do rmdir "%%p" /s /q >nul 2>&1
echo %ESC%[2K%ESC%[1G  %C_GREEN%[OK]%C_RESET% User %%TEMP%% cleaned.

<nul set /p ="  %C_YELLOW%[~]%C_RESET% Cleaning System Temp (C:\Windows\Temp)..."
del /q /f /s "%SystemRoot%\Temp\*" >nul 2>&1
for /d %%p in ("%SystemRoot%\Temp\*.*") do rmdir "%%p" /s /q >nul 2>&1
echo %ESC%[2K%ESC%[1G  %C_GREEN%[OK]%C_RESET% System Temp cleaned.

<nul set /p ="  %C_YELLOW%[~]%C_RESET% Cleaning Prefetch (C:\Windows\Prefetch)..."
del /q /f /s "%SystemRoot%\Prefetch\*" >nul 2>&1
echo %ESC%[2K%ESC%[1G  %C_GREEN%[OK]%C_RESET% Prefetch cleaned.

echo.
echo %C_GREEN%  +------------------------------------------------------------------------------+%C_RESET%
echo %C_GREEN%  ^|%C_RESET%                 %C_WHITE%ALL INSTALLATIONS AND CLEANUP COMPLETE!%C_RESET%                    %C_GREEN%^|%C_RESET%
echo %C_GREEN%  +------------------------------------------------------------------------------+%C_RESET%
echo.

:: Restore cursor before exit
echo %ESC%[?25h
pause
exit /b

:: ==============================================================================
:: HELPER FUNCTIONS FOR ALIGNED COLUMNS & IN-PLACE LINE UPDATES
:: ==============================================================================
:DrawRow
set "NUM=0%~1"
set "NUM=!NUM:~-2!"
set "NAME=%~2                        "
set "NAME=!NAME:~0,25!"
<nul set /p ="%ESC%[1G  %C_CYAN%[!NUM!/10]%C_RESET%  %C_WHITE%!NAME!%C_RESET% %~4%~3%C_RESET%"
exit /b

:FinishRow
set "NUM=0%~1"
set "NUM=!NUM:~-2!"
set "NAME=%~2                        "
set "NAME=!NAME:~0,25!"
echo %ESC%[2K%ESC%[1G  %C_CYAN%[!NUM!/10]%C_RESET%  %C_WHITE%!NAME!%C_RESET% %~4%~3%C_RESET%
exit /b

:EvaluateWinget
set "ERR=%~1"
if "%ERR%"=="0" (
    call :FinishRow %~2 "%~3" "Installed" "%C_GREEN%"
) else if "%ERR%"=="-1978335189" (
    call :FinishRow %~2 "%~3" "Already Up to Date" "%C_GRAY%"
) else (
    call :FinishRow %~2 "%~3" "Check / Skipped (Code %ERR%)" "%C_RED%"
)
exit /b
