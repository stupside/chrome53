# Chrome 53

Dockerized Chromium 53 (snapshot 413346) with VNC and noVNC for browser-in-browser access. Useful for testing sites that require an older browser engine.

## Prerequisites

- Docker

## Quick start

```bash
cp .env.local.example .env.local   # if you don't already have one
./run.sh
```

`run.sh` auto-detects your screen resolution (macOS / X11), builds the image, and starts the container.

Once running, open the browser-in-browser at:

```
http://localhost:6080/vnc.html
```

You can also connect a VNC client directly to `localhost:5900`.

## Configuration

All settings live in `.env.local`:

| Variable | Default | Description |
|---|---|---|

| `SCREEN_WIDTH` | `1280` | Virtual screen width (auto-detected by `run.sh`) |
| `SCREEN_HEIGHT` | `720` | Virtual screen height (auto-detected by `run.sh`) |
| `SCREEN_DEPTH` | `16` | Color depth |
| `VNC_PORT` | `5900` | VNC server port |
| `NO_VNC_PORT` | `6080` | noVNC web port |
| `VNC_PASSWORD` | *(empty)* | Set to require a VNC password |
| `CHROME_DEBUG_PORT` | `9222` | Chrome DevTools remote debugging port |
| `CHROME_HOME_URL` | *(empty)* | URL to open on launch |
| `CHROME_EXTRA_FLAGS` | *(empty)* | Additional Chrome flags |

### Remote debugging

Chrome's DevTools protocol is exposed on port `9222`. Connect from the host:

```
http://localhost:9222
```

Or from another container on the same Docker network using `host.docker.internal:9222`.