#!/usr/bin/env bash
# Kirim skrip ke laptop kr-it-budi, jalankan di sesi desktop (schtasks /IT),
# tunggu <name>.done, lalu tarik hasil ke folder lokal.
# Pakai: run_remote.sh <skrip.py> <nama_hasil> <folder_lokal> [timeout_detik] [arg skrip...]
set -euo pipefail
H=${LAPTOP:-user@100.76.211.111}
DIR=$(cd "$(dirname "$0")" && pwd)
PY='C:\Users\User\AppData\Local\Python\bin\python.exe'
REM='C:\Users\User\sapgui_probe'
SCRIPT=$1; NAME=$2; LOCAL=$3; TMO=${4:-120}; ARGS="${*:5}"
SSH="ssh -o BatchMode=yes $H"
mkdir -p "$LOCAL"

push() {  # push <file>
  base=$(basename "$1")
  $SSH "powershell -NoProfile -Command \"[Console]::In.ReadToEnd() | Set-Content -Encoding utf8 $REM\\$base\"" < "$1"
}
push "$DIR/sapgs.py"; push "$DIR/$SCRIPT"

$SSH "del /q $REM\\out\\$NAME.* 2>nul & schtasks /create /tn SapGs /tr \"cmd /c cd /d $REM && $PY $SCRIPT $ARGS\" /sc once /st 23:59 /it /f >nul & schtasks /run /tn SapGs >nul"
end=$((SECONDS+TMO))
until $SSH "if exist $REM\\out\\$NAME.done (echo DONE)" | grep -q DONE; do
  [ $SECONDS -gt $end ] && { echo "TIMEOUT menunggu $NAME" >&2; exit 2; }
  sleep 3
done
$SSH "type $REM\\out\\$NAME.json" > "$LOCAL/$NAME.json"
# tarik semua jpg hasil (base64 lewat PowerShell)
for f in $($SSH "dir /b $REM\\out\\*.jpg" 2>/dev/null | tr -d '\r'); do
  $SSH "powershell -NoProfile -Command \"[Convert]::ToBase64String([IO.File]::ReadAllBytes('$REM\\out\\$f'))\"" | tr -d '\r\n' | base64 -d > "$LOCAL/$f"
done
echo "OK -> $LOCAL"
