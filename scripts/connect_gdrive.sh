#!/usr/bin/env bash
rclone listremotes 2>/dev/null | grep -q "^gdrive:$" && { echo "Google Drive (gdrive:) is already connected!"; exit 0; }
pkill -f "rclone authorize" 2>/dev/null || true
rm -f /tmp/rclone_auth.log gdrive_callback.txt gdrive_login_link.txt && touch gdrive_callback.txt
nohup rclone authorize "drive" --auth-no-open-browser >/tmp/rclone_auth.log 2>&1 &
for i in 1 2 3 4 5 6 7 8 9 10; do grep -q "127.0.0.1:53682/auth" /tmp/rclone_auth.log && break; sleep 1; done
LOCAL_URL=$(grep -o "http://127.0.0.1:53682/auth[^[:space:]]*" /tmp/rclone_auth.log | head -n1)
[ -z "$LOCAL_URL" ] && { echo "Could not start rclone auth:"; cat /tmp/rclone_auth.log; exit 1; }
G_URL=$(curl -s -D - -o /dev/null "$LOCAL_URL" | grep -i "^location:" | head -n1 | cut -d" " -f2 | tr -d "\r\n")
echo "$G_URL" > gdrive_login_link.txt
echo "1) Open gdrive_login_link.txt in Explorer and visit that Google link on your phone."
echo "2) After tapping Allow, copy the failed 127.0.0.1 URL from Chrome address bar."
echo "3) Paste it into gdrive_callback.txt in Explorer and SAVE. Waiting..."
while ! grep -q "code=" gdrive_callback.txt 2>/dev/null; do sleep 2; done
CB_URL=$(tr -d " \n\r" < gdrive_callback.txt)
curl -s "$CB_URL" >/dev/null || true
for i in 1 2 3 4 5 6 7 8 9 10; do grep -q "access_token" /tmp/rclone_auth.log && break; sleep 1; done
TOKEN=$(grep -o "{.*access_token.*}" /tmp/rclone_auth.log | head -n1)
[ -z "$TOKEN" ] && { echo "Auth failed:"; cat /tmp/rclone_auth.log; exit 1; }
rclone config create gdrive drive scope=drive token="$TOKEN"
rm -f gdrive_callback.txt gdrive_login_link.txt /tmp/rclone_auth.log
echo "GOOGLE DRIVE CONNECTED:" && rclone listremotes
