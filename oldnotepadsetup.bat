@echo off
setlocal EnableExtensions
title Old Notepad Setup

echo.
echo  Old Notepad - Setup
echo  ------------------
echo  This script changes three Windows Registry settings.
echo  A backup will be created before any changes are made.
echo.

:: Request administrator privileges for the HKLM changes.
net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Requesting administrator permission...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

choice /C YN /N /M "Continue with setup? [Y/N] "
if errorlevel 2 exit /b 0

set "DATA_DIR=%LOCALAPPDATA%\Old-Notepad"
if not exist "%DATA_DIR%" mkdir "%DATA_DIR%"
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "STAMP=%%I"
set "BACKUP_DIR=%DATA_DIR%\Backup-%STAMP%"
mkdir "%BACKUP_DIR%" || (
    echo ERROR: Could not create the backup folder.
    pause
    exit /b 1
)

echo.
echo Creating registry backups...
reg export "HKCU\Software\Microsoft\Notepad" "%BACKUP_DIR%\Notepad-HKCU.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Classes\Applications\notepad.exe" "%BACKUP_DIR%\Notepad-Applications-HKLM.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\notepad.exe" "%BACKUP_DIR%\Notepad-IFEO-HKLM.reg" /y >nul 2>&1

> "%DATA_DIR%\latest-backup.txt" echo %BACKUP_DIR%

echo Applying settings...
reg add "HKCU\Software\Microsoft\Notepad" /v "ShowStoreBanner" /t REG_DWORD /d 0 /f
if errorlevel 1 goto :failed

reg delete "HKLM\SOFTWARE\Classes\Applications\notepad.exe" /v "NoOpenWith" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\notepad.exe" /v "UseFilter" /t REG_DWORD /d 0 /f
if errorlevel 1 goto :failed

echo.
echo Setup completed.
echo Registry backup: %BACKUP_DIR%
echo To undo these changes, run restore-defaults.bat as administrator.
echo.
start "" "%SystemRoot%\System32\notepad.exe"
pause
exit /b 0

:failed
echo.
echo ERROR: A registry change failed.
echo Your backup is available at: %BACKUP_DIR%
echo Run restore-defaults.bat to restore the backed-up settings.
pause
exit /b 1
