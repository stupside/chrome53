#!/bin/bash
set -euo pipefail

IMAGE=chromium53-vnc
ENV_FILE=.env.local

[[ -f "$ENV_FILE" ]] || { echo ".env.local not found — cp .env.local.example .env.local"; exit 1; }

# Source to read port values for -p flags
set -a; source "$ENV_FILE"; set +a

# Auto-detect host screen resolution
if [[ "$(uname)" == Darwin ]]; then
    read -r SCREEN_WIDTH SCREEN_HEIGHT < <(
        system_profiler SPDisplaysDataType | awk '/Resolution:/{print $2,$4;exit}')
elif command -v xrandr &>/dev/null; then
    read -r SCREEN_WIDTH SCREEN_HEIGHT < <(
        xrandr | awk '/\*/{split($1,a,"x");print a[1],a[2];exit}')
fi
export SCREEN_WIDTH SCREEN_HEIGHT
echo "Screen: ${SCREEN_WIDTH}x${SCREEN_HEIGHT}"

docker build --platform linux/amd64 -t "$IMAGE" .

echo "noVNC: http://localhost:${NO_VNC_PORT}  VNC: localhost:${VNC_PORT}"

docker run -it --rm \
    --name chromium53 \
    --platform linux/amd64 \
    --shm-size=2g \
    --cap-add=SYS_ADMIN \
    --env-file "$ENV_FILE" \
    -p "${NO_VNC_PORT}:${NO_VNC_PORT}" \
    -p "${VNC_PORT}:${VNC_PORT}" \
    -p "${CHROME_DEBUG_PORT}:${CHROME_DEBUG_PORT}" \
    "$IMAGE"