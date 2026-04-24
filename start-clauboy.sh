#!/usr/bin/env bash
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

LOGFILE="$HOME/.clauboy/launcher.log"
mkdir -p "$HOME/.clauboy"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOGFILE"; }

log "=============================================="
log "Clauboy Launcher gestartet"
log "=============================================="

# Kill bestehende Clauboy-Prozesse (nur die aus diesem Projekt)
log "Bestehende Instanzen beenden..."
pids=$(tasklist.exe //v //fo csv 2>/dev/null | grep -i "clauboy" | grep -oP '"\K[0-9]+(?=")' | head -20) || true
for pid in $pids; do
    log "Killing PID $pid"
    taskkill.exe //f //pid "$pid" >> "$LOGFILE" 2>&1 || true
done

# Git: stash, checkout main, pull
log "git stash..."
git stash --include-untracked >> "$LOGFILE" 2>&1 || true

log "git checkout main..."
git checkout main >> "$LOGFILE" 2>&1

log "git pull --rebase..."
git pull --rebase >> "$LOGFILE" 2>&1

log "git stash pop..."
git stash pop >> "$LOGFILE" 2>&1 || true

# npm install + start
log "npm install..."
npm install >> "$LOGFILE" 2>&1

log "npm run dev..."
npm run dev 2>&1 | tee -a "$LOGFILE"

log "Beendet mit code $?"
read -p "Enter zum Schliessen..."
