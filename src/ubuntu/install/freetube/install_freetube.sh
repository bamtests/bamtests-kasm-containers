#!/usr/bin/env bash
set -euxo pipefail

ARCH="$(dpkg --print-architecture)"   # amd64 or arm64

# Newest release first; GitHub's "latest" endpoint skips pre-releases, and every
# FreeTube release is one, so read the list instead.
url="$(wget -qO- 'https://api.github.com/repos/FreeTubeApp/FreeTube/releases?per_page=5' \
  | grep -oE '"browser_download_url": *"[^"]*freetube_[^"]*_'"$ARCH"'\.deb"' \
  | head -n1 | cut -d'"' -f4 || true)"
test -n "$url" || { echo "ERROR: no ${ARCH} .deb in the recent FreeTube releases" >&2; exit 1; }
echo "Installing FreeTube from $url"

wget -q "$url" -O /tmp/freetube.deb
apt-get update
apt-get install -y /tmp/freetube.deb
rm -f /tmp/freetube.deb

# --no-sandbox on the launcher (path is /opt/FreeTube since v0.22)
DESKTOP=/usr/share/applications/freetube.desktop
test -f "$DESKTOP"
sed -i -E 's#^Exec=(/opt/FreeTube/freetube[^ ]*)#Exec=\1 --no-sandbox#' "$DESKTOP"
grep -q -- '--no-sandbox' "$DESKTOP"

mkdir -p "$HOME/Desktop"
cp "$DESKTOP" "$HOME/Desktop/freetube.desktop"
chmod +x "$HOME/Desktop/freetube.desktop"
chown 1000:1000 "$HOME/Desktop/freetube.desktop"