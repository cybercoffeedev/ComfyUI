#!/usr/bin/env bash
# Starts ComfyUI in the background on container start unless something is
# already listening on the port. Logs go to ~/.cache/comfyui/server.log.
# Set COMFYUI_PORT to change the port (default 8188).
set -u

port="${COMFYUI_PORT:-8188}"
repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_dir"
mkdir -p "$HOME/.cache/comfyui"

if python - >/dev/null 2>&1 <<PY
import sys, urllib.request
sys.exit(0 if urllib.request.urlopen("http://127.0.0.1:${port}/system_stats", timeout=2).status == 200 else 1)
PY
then
    exit 0
fi

nohup python main.py --listen 0.0.0.0 --port "$port" >>"$HOME/.cache/comfyui/server.log" 2>&1 &