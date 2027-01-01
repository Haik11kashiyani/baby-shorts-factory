#!/usr/bin/env bash
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
mkdir -p ~/gdrive/render_queue ~/gdrive/render_output ~/gdrive/final_outputs
command -v firefox-esr >/dev/null || (sudo apt-get update && sudo apt-get install -y firefox-esr) || true
AWL=$(command -v agent-workspace-linux); UVX=$(command -v uvx)
[ -n "$AWL" ] && agy mcp add agent-workspace-linux -- "$AWL" mcp || true
[ -n "$UVX" ] && agy mcp add blender -- "$UVX" mcp-for-blender || true
[ -n "$UVX" ] && "$UVX" mcp-for-blender install-addon || true
sudo apt-get install -y python3-requests || true
