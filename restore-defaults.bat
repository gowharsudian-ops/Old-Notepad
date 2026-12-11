@echo off
setlocal EnableExtensions
title Old Notepad - Restore Settings

echo.
echo  Old Notepad - Restore
echo  --------------------
echo  This removes the settings applied by Old-Notepad and
echo  imports the registry backup made during setup.
echo.

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Requesting administrator permission...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "DATA_DIR=%LOCALAPPDATA%\Old-Notepad"
if not exist "%DATA_DIR%\latest-backup.txt" (
    echo ERROR: No backup record was found.
    echo Run oldnotepadsetup.bat first.
    pause
    exit /b 1
)

set /p "BACKUP_DIR="<"%DATA_DIR%\latest-backup.txt"
if not exist "%BACKUP_DIR%" (
    echo ERROR: The backup folder could not be found:
    echo %BACKUP_DIR%
    pause
    exit /b 1
)

echo Backup found: %BACKUP_DIR%
choice /C YN /N /M "Restore the saved registry settings? [Y/N] "
if errorlevel 2 exit /b 0

echo Removing settings added by the setup...
reg delete "HKCU\Software\Microsoft\Notepad" /v "ShowStoreBanner" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\notepad.exe" /v "UseFilter" /f >nul 2>&1

echo Importing saved registry keys...
if exist "%BACKUP_DIR%\Notepad-HKCU.reg" reg import "%BACKUP_DIR%\Notepad-HKCU.reg"
if exist "%BACKUP_DIR%\Notepad-Applications-HKLM.reg" reg import "%BACKUP_DIR%\Notepad-Applications-HKLM.reg"
if exist "%BACKUP_DIR%\Notepad-IFEO-HKLM.reg" reg import "%BACKUP_DIR%\Notepad-IFEO-HKLM.reg"

echo.
echo Restore finished. Restart Windows if the changes do not take effect.
pause
