# Raspberry Pi Camera 24/7 Browser Streaming (MediaMTX)

This repository provides a **one-time setup script** to turn a Raspberry Pi
with a Pi Camera V2 into a **24/7 browser-accessible video stream**
using **MediaMTX** and the **rpiCamera (libcamera) source**.

## Features
- Raspberry Pi OS 64-bit
- Pi Camera V2 (IMX219)
- MediaMTX (WebRTC + HLS)
- Auto-start on boot (systemd)
- Handles camera initialization race condition
- No hardcoded MediaMTX version

## Requirements
- Raspberry Pi 4 / 5
- Raspberry Pi Camera V2
- Raspberry Pi OS (64-bit)
- Internet access

## One-time Setup

### 1. Find MediaMTX package
Go to:
https://github.com/bluenviron/mediamtx/releases

Copy the filename for **linux_arm64**, e.g.
mediamtx_v1.15.6_linux_arm64.tar.gz


### 2. Run the setup script
```bash
chmod +x setup_mediamtx_cam.sh
./setup_mediamtx_cam.sh

3. Access the stream

Find your Pi IP:

hostname -I


Open in browser:

WebRTC (low latency): http://<PI_IP>:8889/cam

HLS (fallback): http://<PI_IP>:8888/cam

Notes

The script intentionally asks you to paste the package filename to avoid version mismatch issues.

MediaMTX is configured to wait for the camera device at boot.

License

MIT
