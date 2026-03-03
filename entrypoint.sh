#!/bin/bash
set -euo pipefail

: "${SCREEN_WIDTH:?}" "${SCREEN_HEIGHT:?}" "${SCREEN_DEPTH:?}"
: "${VNC_PORT:?}" "${NO_VNC_PORT:?}" "${CHROME_DEBUG_PORT:?}"
: "${DISPLAY:?}"

GEO="${SCREEN_WIDTH}x${SCREEN_HEIGHT}x${SCREEN_DEPTH}"

cat <<EOF
  Chromium 53 | ${GEO} | VNC :${VNC_PORT} | noVNC :${NO_VNC_PORT} | debug :${CHROME_DEBUG_PORT}
EOF

trap 'kill $(jobs -p) 2>/dev/null; wait' SIGTERM SIGINT

# D-Bus
eval "$(dbus-launch --sh-syntax)"
mkdir -p /var/run/dbus
ln -sf "$DBUS_SESSION_BUS_ADDRESS" /var/run/dbus/system_bus_socket
export DBUS_SYSTEM_BUS_ADDRESS="$DBUS_SESSION_BUS_ADDRESS"

# Display + WM
Xvfb "$DISPLAY" -screen 0 "$GEO" +extension RANDR &
sleep 2
fluxbox &

# VNC
VNC_ARGS=(-display "$DISPLAY" -forever -shared -rfbport "$VNC_PORT" -noxdamage -listen 0.0.0.0 -bg
    -wireframe -scrollcopyrect detect -threads
    -defer 10 -wait 20
    -xkb)
if [[ -n "${VNC_PASSWORD:-}" ]]; then
    mkdir -p ~/.vnc
    x11vnc -storepasswd "$VNC_PASSWORD" ~/.vnc/passwd
    VNC_ARGS+=(-rfbauth ~/.vnc/passwd)
else
    VNC_ARGS+=(-nopw)
fi
x11vnc "${VNC_ARGS[@]}"

# noVNC
websockify -D --web=/usr/share/novnc "$NO_VNC_PORT" localhost:"$VNC_PORT"

# Chrome
exec google-chrome \
    --no-sandbox --disable-setuid-sandbox --disable-gpu \
    --disable-dev-shm-usage --no-first-run --disable-infobars \
    --disable-session-crashed-bubble \
    --user-data-dir=/tmp/user_data \
    --remote-debugging-port="$CHROME_DEBUG_PORT" \
    --display="$DISPLAY" \
    --disable-smooth-scrolling \
    --disable-compositing-for-fixed-position \
    --disable-accelerated-2d-canvas \
    ${CHROME_HOME_URL:+"$CHROME_HOME_URL"} \
    ${CHROME_EXTRA_FLAGS:-}