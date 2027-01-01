#!/usr/bin/env bash
sudo apt-get update && sudo apt-get install -y blender kdenlive ffmpeg rclone jq curl xvfb openbox xdotool xauth x11-utils imagemagick xclip dbus-daemon pkg-config libxkbcommon-x11-dev || true
curl -fsSL https://antigravity.google/cli/install.sh | bash || true
echo "export PATH=\$HOME/.local/bin:\$HOME/.cargo/bin:\$PATH" >> ~/.bashrc
npm install -g @avifen/agent-workspace-linux || true
curl -LsSf https://astral.sh/uv/install.sh | sh || true
bash scripts/setup_all.sh || true
