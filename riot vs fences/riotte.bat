@echo off
chcp 65001 >nul
title Riot Launcher + Очистка rundll32

cd /d "%~dp0"

if not exist "RiotClientServices.exe" (
    echo [ОШИБКА] Файл RiotClientServices.exe не найден!
    echo Поместите этот батник в папку с RiotClientServices.exe и запустите снова.
    pause
    exit /b
)

:: --- БЛОК СОЗДАНИЯ ЯРЛЫКА НА РАБОЧЕМ СТОЛЕ ---
set "SHORTCUT_NAME=League of Legends (Riot Fix).lnk"
set "BAT_PATH=%~f0"
set "WORK_DIR=%~dp0"

:: Ищем иконку: сначала пробуем взять иконку LoL из соседней папки, если нет - берем иконку Riot Client
set "ICON_PATH=%~dp0RiotClientServices.exe"
if exist "%~dp0..\League of Legends\LeagueClient.exe" (
    set "ICON_PATH=%~dp0..\League of Legends\LeagueClient.exe"
)

:: Создаем ярлык через PowerShell только если его еще нет на рабочем столе
powershell -NoProfile -Command ^
  "$desktop = [Environment]::GetFolderPath('Desktop');" ^
  "$lnkPath = Join-Path $desktop '%SHORTCUT_NAME%';" ^
  "if (-not (Test-Path $lnkPath)) {" ^
  "  $ws = New-Object -ComObject WScript.Shell;" ^
  "  $sc = $ws.CreateShortcut($lnkPath);" ^
  "  $sc.TargetPath = '%BAT_PATH%';" ^
  "  $sc.WorkingDirectory = '%WORK_DIR%';" ^
  "  $sc.IconLocation = '%ICON_PATH%, 0';" ^
  "  $sc.Save();" ^
  "  $bytes = [System.IO.File]::ReadAllBytes($lnkPath);" ^
  "  $bytes[0x15] = $bytes[0x15] -bor 0x20;" ^
  "  [System.IO.File]::WriteAllBytes($lnkPath, $bytes);" ^
  "  Write-Host '[ИНФО] Ярлык с правами администратора создан на рабочем столе!' -ForegroundColor Green;" ^
  "}"

:: --- ПРОВЕРКА ПРАВ АДМИНИСТРАТОРА ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ВНИМАНИЕ] Скрипт запущен без прав администратора!
    echo Закройте это окно и запустите созданный ярлык с рабочего стола.
    pause
    exit /b
)

:: --- ОСНОВНАЯ РАБОТА ---
echo [1/3] Запуск Riot Client...
start "" "RiotClientServices.exe"

echo [2/3] Ожидание запуска матча (League of Legends.exe)...
echo Запускайте игру вручную через лаунчер. Скрипт сработает при старте катки.

:WAIT_LOOP
timeout /t 3 /nobreak >nul
tasklist /FI "IMAGENAME eq League of Legends.exe" 2>nul | find /I "League of Legends.exe" >nul
if errorlevel 1 goto WAIT_LOOP

echo [3/3] Матч обнаружен! Ждем 3 секунды и завершаем rundll32.exe...
timeout /t 3 /nobreak >nul
taskkill /F /IM rundll32.exe >nul 2>&1

echo Готово! Приятной игры. Окно закроется через 2 секунды...
timeout /t 2 /nobreak >nul
exit
