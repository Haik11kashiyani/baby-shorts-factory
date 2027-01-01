echo "[1/5] Fixing Blender Python (requests)..."
sudo apt-get update && sudo apt-get install -y python3-requests
/usr/bin/python3.14 -c "import requests; print('REQUESTS OK')"
echo "[2/5] Enabling Blender MCP addon & auto-start script..."
mkdir -p scripts
echo 'import bpy, addon_utils' > scripts/start_blender.py
echo 'def _go():' >> scripts/start_blender.py
echo '    try:' >> scripts/start_blender.py
echo '        addon_utils.enable("blender_mcp", default_set=True, persistent=True)' >> scripts/start_blender.py
echo '        if hasattr(bpy.ops, "blendermcp") and hasattr(bpy.ops.blendermcp, "start_server") and not getattr(bpy.context.scene, "blendermcp_server_running", False):' >> scripts/start_blender.py
echo '            bpy.ops.blendermcp.start_server()' >> scripts/start_blender.py
echo '        print("MCP_AUTOSTART_OK")' >> scripts/start_blender.py
echo '    except Exception as e:' >> scripts/start_blender.py
echo '        print("MCP_AUTOSTART_ERR:", e)' >> scripts/start_blender.py
echo '    return None' >> scripts/start_blender.py
echo 'bpy.app.timers.register(_go, first_interval=2.0)' >> scripts/start_blender.py
blender -b --python-expr "import addon_utils, bpy; addon_utils.enable('blender_mcp', default_set=True, persistent=True); bpy.ops.wm.save_userpref(); print('ADDON ENABLED OK')"
pkill -x blender 2>/dev/null || true
sleep 1
nohup env DISPLAY=:1 blender --python "$PWD/scripts/start_blender.py" >/tmp/blender.log 2>&1 &
echo "[3/5] Waiting for Blender MCP port 9876..."
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do python3 -c "import socket,sys; s=socket.socket(); sys.exit(s.connect_ex(('127.0.0.1',9876)))" && { echo "PORT 9876: READY"; break; }; sleep 1; done
python3 -c "import socket,sys; s=socket.socket(); sys.exit(s.connect_ex(('127.0.0.1',9876)))" || { echo "PORT 9876 NOT OPEN:"; tail -n 15 /tmp/blender.log; }
echo "[4/5] Adding zero-keyboard Drive login & updating go.sh..."
echo '#!/usr/bin/env bash' > scripts/connect_gdrive.sh
echo 'rclone listremotes 2>/dev/null | grep -q "^gdrive:$" && { echo "Google Drive (gdrive:) is already connected!"; exit 0; }' >> scripts/connect_gdrive.sh
echo 'pkill -f "rclone authorize" 2>/dev/null || true' >> scripts/connect_gdrive.sh
echo 'rm -f /tmp/rclone_auth.log gdrive_callback.txt gdrive_login_link.txt && touch gdrive_callback.txt' >> scripts/connect_gdrive.sh
echo 'nohup rclone authorize "drive" --auth-no-open-browser >/tmp/rclone_auth.log 2>&1 &' >> scripts/connect_gdrive.sh
echo 'for i in 1 2 3 4 5 6 7 8 9 10; do grep -q "127.0.0.1:53682/auth" /tmp/rclone_auth.log && break; sleep 1; done' >> scripts/connect_gdrive.sh
echo 'LOCAL_URL=$(grep -o "http://127.0.0.1:53682/auth[^[:space:]]*" /tmp/rclone_auth.log | head -n1)' >> scripts/connect_gdrive.sh
echo '[ -z "$LOCAL_URL" ] && { echo "Could not start rclone auth:"; cat /tmp/rclone_auth.log; exit 1; }' >> scripts/connect_gdrive.sh
echo 'G_URL=$(curl -s -D - -o /dev/null "$LOCAL_URL" | grep -i "^location:" | head -n1 | cut -d" " -f2 | tr -d "\r\n")' >> scripts/connect_gdrive.sh
echo 'echo "$G_URL" > gdrive_login_link.txt' >> scripts/connect_gdrive.sh
echo 'echo "1) Open gdrive_login_link.txt in Explorer and visit that Google link on your phone."' >> scripts/connect_gdrive.sh
echo 'echo "2) After tapping Allow, copy the failed 127.0.0.1 URL from Chrome address bar."' >> scripts/connect_gdrive.sh
echo 'echo "3) Paste it into gdrive_callback.txt in Explorer and SAVE. Waiting..."' >> scripts/connect_gdrive.sh
echo 'while ! grep -q "code=" gdrive_callback.txt 2>/dev/null; do sleep 2; done' >> scripts/connect_gdrive.sh
echo 'CB_URL=$(tr -d " \n\r" < gdrive_callback.txt)' >> scripts/connect_gdrive.sh
echo 'curl -s "$CB_URL" >/dev/null || true' >> scripts/connect_gdrive.sh
echo 'for i in 1 2 3 4 5 6 7 8 9 10; do grep -q "access_token" /tmp/rclone_auth.log && break; sleep 1; done' >> scripts/connect_gdrive.sh
echo 'TOKEN=$(grep -o "{.*access_token.*}" /tmp/rclone_auth.log | head -n1)' >> scripts/connect_gdrive.sh
echo '[ -z "$TOKEN" ] && { echo "Auth failed:"; cat /tmp/rclone_auth.log; exit 1; }' >> scripts/connect_gdrive.sh
echo 'rclone config create gdrive drive scope=drive token="$TOKEN"' >> scripts/connect_gdrive.sh
echo 'rm -f gdrive_callback.txt gdrive_login_link.txt /tmp/rclone_auth.log' >> scripts/connect_gdrive.sh
echo 'echo "GOOGLE DRIVE CONNECTED:" && rclone listremotes' >> scripts/connect_gdrive.sh
chmod +x scripts/connect_gdrive.sh
sed -i 's|rclone config|bash scripts/connect_gdrive.sh|' go.sh
sed -i 's|DISPLAY=:1 blender >/tmp/blender.log|DISPLAY=:1 blender --python "$PWD/scripts/start_blender.py" >/tmp/blender.log|' go.sh
grep -q 'python3-requests' scripts/setup_all.sh || echo 'sudo apt-get install -y python3-requests || true' >> scripts/setup_all.sh
grep -q 'gdrive_callback.txt' .gitignore || echo 'gdrive_callback.txt' >> .gitignore
grep -q 'gdrive_login_link.txt' .gitignore || echo 'gdrive_login_link.txt' >> .gitignore
[ -f .env ] || echo 'VOICESTUDIO_URL=' > .env
echo "[5/5] Saving to GitHub..."
git add scripts/start_blender.py scripts/connect_gdrive.sh scripts/setup_all.sh go.sh .gitignore
git commit -m "Auto-start Blender MCP 9876 and add file-based Drive login" || true
git push || true
echo "ALL VM SETUP COMPLETE!"
