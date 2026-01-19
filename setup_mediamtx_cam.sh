cat <<'EOF' > setup_mediamtx_cam.sh
#!/usr/bin/env bash
set -e

echo "=============================================="
echo " MediaMTX + Raspberry Pi Camera one-time setup"
echo "=============================================="
echo
echo "Before continuing:"
echo "1) Visit https://github.com/bluenviron/mediamtx/releases"
echo "2) Copy the FULL filename for linux_arm64"
echo "   e.g. mediamtx_v1.15.6_linux_arm64.tar.gz"
echo

read -rp "Paste the filename here: " PKG

if [[ -z "$PKG" ]]; then
  echo "ERROR: filename cannot be empty"
  exit 1
fi

if [[ "$PKG" != *linux_arm64.tar.gz ]]; then
  echo "ERROR: filename does not look like a linux_arm64 package"
  exit 1
fi

echo
echo "[1/7] Update system"
sudo apt update
sudo apt full-upgrade -y

echo
echo "[2/7] Install camera tools and libcamera runtime"
sudo apt install -y rpicam-apps libcamera-ipa libcamera-v4l2 libfreetype6 || true
sudo apt install -y libcamera0.6 || true
sudo apt install -y libcamera0.5 || true

echo
echo "[3/7] Prepare MediaMTX directory"
sudo mkdir -p /opt/mediamtx
cd /opt/mediamtx

echo
echo "[4/7] Download MediaMTX package"
sudo rm -f mediamtx *.tar.gz

# extract version tag from filename (v1.15.6)
TAG=$(echo "$PKG" | sed -n 's/.*_v\([0-9.]*\)_linux.*/v\1/p')

if [[ -z "$TAG" ]]; then
  echo "ERROR: could not determine version tag from filename"
  exit 1
fi

sudo wget "https://github.com/bluenviron/mediamtx/releases/download/$TAG/$PKG"

echo
echo "[5/7] Extract and install MediaMTX"
sudo tar -xzf "$PKG"
sudo chmod +x mediamtx
./mediamtx --version

echo
echo "[6/7] Write mediamtx.yml (rpiCamera source)"
sudo tee /opt/mediamtx/mediamtx.yml > /dev/null <<YAML
paths:
  cam:
    source: rpiCamera
    rpiCameraID: 0
    rpiCameraWidth: 1280
    rpiCameraHeight: 720
    rpiCameraBitrate: 2000000
YAML

echo
echo "[7/7] Create and enable systemd service"
sudo tee /etc/systemd/system/mediamtx.service > /dev/null <<'SERVICE'
[Unit]
Description=MediaMTX (Pi Camera 24/7)
After=network.target dev-video0.device
Wants=dev-video0.device

[Service]
Type=simple
WorkingDirectory=/opt/mediamtx
ExecStartPre=/bin/sleep 5
ExecStart=/opt/mediamtx/mediamtx /opt/mediamtx/mediamtx.yml
Restart=always
RestartSec=3
User=root

[Install]
WantedBy=multi-user.target
SERVICE

sudo systemctl daemon-reload
sudo systemctl enable --now mediamtx

echo
echo "=============================================="
echo " Setup complete"
echo "----------------------------------------------"
echo " Check status:"
echo "   systemctl status mediamtx"
echo
echo " Get IP:"
echo "   hostname -I"
echo
echo " Browser URLs:"
echo "   WebRTC: http://<PI_IP>:8889/cam"
echo "   HLS:    http://<PI_IP>:8888/cam"
echo "=============================================="
EOF
