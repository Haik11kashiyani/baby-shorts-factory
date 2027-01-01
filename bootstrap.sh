#!/usr/bin/env bash
set -e

echo "🚀 Building Baby Shorts Factory repo..."
mkdir -p .devcontainer .agents/skills/voicestudio .agents/skills/baby-shorts-director colab scripts tasks/inbox tasks/in_progress tasks/done

# 1. Devcontainer Config
cat << 'DEVJSON' > .devcontainer/devcontainer.json
{
  "name": "Baby Shorts Factory VM",
    "image": "mcr.microsoft.com/devcontainers/universal:2-linux",
      "features": {
          "ghcr.io/devcontainers/features/desktop-lite:1": {
                "version": "latest",
                      "password": "admin",
                            "webPort": "6080"
                                }
                                  },
                                    "forwardPorts": [6080, 9876],
                                      "portsAttributes": {
                                          "6080": { "label": "noVNC Desktop (Live View)", "onAutoForward": "notify" },
                                              "9876": { "label": "Blender MCP Socket", "onAutoForward": "silent" }
                                                },
                                                  "postCreateCommand": "bash .devcontainer/postCreate.sh"
                                                  }
                                                  DEVJSON

                                                  # 2. Post-Create Installer
                                                  cat << 'POSTSH' > .devcontainer/postCreate.sh
                                                  #!/usr/bin/env bash
                                                  set -e

                                                  echo "📦 Installing GUI creative apps & X11 workspace dependencies..."
                                                  sudo apt-get update
                                                  sudo apt-get install -y \
                                                    blender kdenlive ffmpeg rclone jq \
                                                      xvfb openbox xdotool xauth x11-utils imagemagick xclip \
                                                        dbus-daemon pkg-config libxkbcommon-x11-dev

                                                        echo "🤖 Installing Google Antigravity CLI (agy)..."
                                                        curl -fsSL https://antigravity.google/cli/install.sh | bash
                                                        export PATH="$HOME/.local/bin:$PATH"

                                                        echo "🖥️ Installing agent-workspace-linux (GUI Eyes & Hands MCP)..."
                                                        npm install -g --allow-scripts=@avifen/agent-workspace-linux @avifen/agent-workspace-linux

                                                        echo "🧊 Installing uv & mcp-for-blender..."
                                                        curl -LsSf https://astral.sh/uv/install.sh | sh
                                                        export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
                                                        uvx --refresh-package mcp-for-blender mcp-for-blender@latest setup --yes || true

                                                        echo "✅ VM environment ready!"
                                                        POSTSH
                                                        chmod +x .devcontainer/postCreate.sh

                                                        # 3. Pre-wired MCP Configuration for Antigravity
                                                        cat << 'MCPJSON' > .agents/mcp.json
                                                        {
                                                          "mcpServers": {
                                                              "agent-workspace-linux": {
                                                                    "command": "agent-workspace-linux",
                                                                          "args": []
                                                                              },
                                                                                  "blender": {
                                                                                        "command": "uvx",
                                                                                              "args": ["mcp-for-blender"]
                                                                                                  }
                                                                                                    }
                                                                                                    }
                                                                                                    MCPJSON

                                                                                                    # 4. Baby Shorts Director Skill
                                                                                                    cat << 'SKILLMD' > .agents/skills/baby-shorts-director/SKILL.md
                                                                                                    # Baby Shorts Director Skill
                                                                                                    You are operating a Linux VM with live GUI apps (Blender, Kdenlive) via `agent-workspace-linux` and `blender` MCP.

                                                                                                    ## Workflow for Every Task in `tasks/in_progress/`
                                                                                                    1. **Audio First:** Read the narration script and call the Colab `VOICESTUDIO_URL` API to generate `voice.wav` and background music. Measure exact audio duration.
                                                                                                    2. **3D Scene (Blender):** Open Blender, set vertical 9:16 resolution (`1080x1920`), use `blender` MCP to import cute low-poly assets (Poly Pizza / Sketchfab / Poly Haven), animate them to match the narration beats, and save the `.blend` file to `~/gdrive/render_queue/`.
                                                                                                    3. **Wait for Colab GPU Render:** Poll `~/gdrive/render_output/` until Colab finishes rendering the frames/clip.
                                                                                                    4. **Final Edit (Kdenlive / FFmpeg):** Combine the rendered video, `voice.wav`, music, and bright toddler-friendly captions. Export to `~/gdrive/final_outputs/<task_name>.mp4`.
                                                                                                    5. **Finish:** Move the task file to `tasks/done/`, commit, and push.
                                                                                                    SKILLMD

                                                                                                    # 5. Automated Task Watcher Script
                                                                                                    cat << 'WATCHSH' > scripts/task_watcher.sh
                                                                                                    #!/usr/bin/env bash
                                                                                                    set -e
                                                                                                    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

                                                                                                    echo "👀 Watching tasks/inbox/ for new baby shorts scripts..."
                                                                                                    while true; do
                                                                                                      git pull --rebase --quiet || true
                                                                                                        for task in tasks/inbox/*.md; do
                                                                                                            [ -e "$task" ] || continue
                                                                                                                base=$(basename "$task")
                                                                                                                    echo "🎬 New task found: $base"
                                                                                                                        mv "$task" "tasks/in_progress/$base"
                                                                                                                            git add -A && git commit -m "Start task: $base" && git push --quiet || true

                                                                                                                                agy "Follow .agents/skills/baby-shorts-director/SKILL.md and execute the task in tasks/in_progress/$base"

                                                                                                                                    mv "tasks/in_progress/$base" "tasks/done/$base" || true
                                                                                                                                        git add -A && git commit -m "Complete task: $base" && git push --quiet || true
                                                                                                                                          done
                                                                                                                                            sleep 30
                                                                                                                                            done
                                                                                                                                            WATCHSH
                                                                                                                                            chmod +x scripts/task_watcher.sh

                                                                                                                                            # 6. First Sample Baby Short Task
                                                                                                                                            cat << 'SAMPLEMD' > tasks/inbox/ep01_five_little_ducks.md
                                                                                                                                            # Episode 01: Five Little Ducks (Sample)
                                                                                                                                            - **Format:** 9:16 Vertical (1080x1920), 30fps
                                                                                                                                            - **Voice Preset:** Cheerful Storyteller
                                                                                                                                            - **Music Vibe:** Soft playful xylophone lullaby

                                                                                                                                            ## Narration & Scene Beats
                                                                                                                                            - **0:00 - 0:05:** "Look! Five little yellow ducks are swimming in the bright blue pond!"
                                                                                                                                              - *Visual:* Bright sunny pond, 5 chunky cartoon yellow ducks bobbing happily.
                                                                                                                                              - **0:05 - 0:10:** "Quack, quack, quack! One little duck jumps with a big splash!"
                                                                                                                                                - *Visual:* Front duck bounces high and splashes cartoon water droplets.
                                                                                                                                                - **0:10 - 0:15:** "Yay! Can you count them with me? One, two, three, four, five!"
                                                                                                                                                  - *Visual:* Big colorful bouncing numbers 1–5 pop up over each duck.
                                                                                                                                                  SAMPLEMD

                                                                                                                                                  rm -f bootstrap.sh
                                                                                                                                                  git add -A
                                                                                                                                                  git commit -m "Initialize Baby Shorts Factory VM, MCPs, Skills, and Task Watcher"
                                                                                                                                                  git push

                                                                                                                                                  echo "🎉 Done! Everything is committed and pushed to GitHub."
                                                                                                                                                  