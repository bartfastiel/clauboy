@echo off
title Clauboy Launcher
cd /d "%~dp0"

echo [Clauboy] Bestehende Instanzen beenden...
:: Nur Electron/Node-Prozesse killen deren Kommandozeile auf dieses Projekt zeigt
for /f "tokens=2" %%a in ('wmic process where "commandline like '%%RustroverProjects\\clauboy%%' and (name='node.exe' or name='electron.exe')" get processid 2^>nul ^| findstr /r "[0-9]"') do taskkill /f /pid %%a 2>nul

echo [Clauboy] Git pull --rebase (main)...
git stash --include-untracked
git checkout main
git pull --rebase
git stash pop 2>nul
if errorlevel 1 (
    echo [Clauboy] FEHLER: git pull fehlgeschlagen!
    pause
    exit /b 1
)

echo [Clauboy] npm install (falls noetig)...
call npm install

echo [Clauboy] Starte Clauboy...
call npm run dev
