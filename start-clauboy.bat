@echo off
title Clauboy Launcher
cd /d "%~dp0"

set LOGFILE=%USERPROFILE%\.clauboy\launcher.log
if not exist "%USERPROFILE%\.clauboy" mkdir "%USERPROFILE%\.clauboy"

echo ============================================== >> "%LOGFILE%"
echo [%date% %time%] Clauboy Launcher gestartet >> "%LOGFILE%"
echo ============================================== >> "%LOGFILE%"

echo [Clauboy] Bestehende Instanzen beenden...
echo [%date% %time%] Killing existing processes... >> "%LOGFILE%"
for /f "tokens=2" %%a in ('wmic process where "commandline like '%%RustroverProjects\clauboy%%' and (name='node.exe' or name='electron.exe')" get processid 2^>/dev/null ^| findstr /r "[0-9]"') do (
    echo [%date% %time%] Killing PID %%a >> "%LOGFILE%"
    taskkill /f /pid %%a >> "%LOGFILE%" 2>&1
)

echo [Clauboy] Git stash + pull --rebase (main)...
echo [%date% %time%] git stash >> "%LOGFILE%"
call git stash --include-untracked >> "%LOGFILE%" 2>&1

echo [%date% %time%] git checkout main >> "%LOGFILE%"
call git checkout main >> "%LOGFILE%" 2>&1

echo [%date% %time%] git pull --rebase >> "%LOGFILE%"
call git pull --rebase >> "%LOGFILE%" 2>&1
if %errorlevel% neq 0 (
    echo [Clauboy] FEHLER: git pull fehlgeschlagen! Siehe %LOGFILE%
    echo [%date% %time%] FEHLER: git pull --rebase exit code %errorlevel% >> "%LOGFILE%"
    pause
    exit /b 1
)

echo [%date% %time%] git stash pop >> "%LOGFILE%"
call git stash pop >> "%LOGFILE%" 2>&1

echo [Clauboy] npm install...
echo [%date% %time%] npm install >> "%LOGFILE%"
call npm install >> "%LOGFILE%" 2>&1

echo [Clauboy] Starte Clauboy...
echo [%date% %time%] npm run dev >> "%LOGFILE%"
call npm run dev 2>&1 | findstr /v "^$"
echo [%date% %time%] npm run dev beendet mit code %errorlevel% >> "%LOGFILE%"
pause
