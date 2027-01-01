#!/usr/bin/env bash
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
[ -f .env ] && source .env
echo "=== BABY SHORTS FACTORY ==="
echo "1) Connect Google Drive (in noVNC)"
echo "2) Open Blender (in noVNC)"
echo "3) Save VoiceStudio Colab URL"
echo "4) Start Task Watcher (Antigravity)"
echo "5) Check Status (Tools + MCP + Drive)"
read -p "Pick 1-5: " c
case "$c" in
1) bash scripts/connect_gdrive.sh ;;
2) nohup env DISPLAY=:1 blender --python "$PWD/scripts/start_blender.py" >/tmp/blender.log 2>&1 & echo "Blender launched on port 6080" ;;
3) read -p "Paste Colab URL: " u; u=${u%/}; echo "VOICESTUDIO_URL=$u" > .env; echo "Saved to .env" ;;
4) [ -n "$VOICESTUDIO_URL" ] && { export VOICESTUDIO_URL; bash scripts/task_watcher.sh; } || echo "Run option 3 first" ;;
5) agy mcp list; echo "---"; rclone listremotes; echo "URL=${VOICESTUDIO_URL:-NOT SET}" ;;
*) echo "Enter 1 to 5" ;;
esac
