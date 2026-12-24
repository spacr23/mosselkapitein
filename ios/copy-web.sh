#!/bin/sh
# Kopieert de webversie van het spel (repo-root) naar de app-bundle, map "web".
# Zo draait de app altijd precies dezelfde game.js als de website.
# Three.js zit in ios/vendor/three en wordt mee gekopieerd; de import map in de
# gekopieerde index.html wijst daarna naar die lokale kopie, zodat de app ook
# zonder internet start. De website zelf blijft three.js van de CDN laden.
set -e
SRC="${SRCROOT}/.."
DEST="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}/web"
CDN="https://cdn.jsdelivr.net/npm/three@0.160.0/"
mkdir -p "$DEST"
for f in index.html game.js title-bg.jpg icon-180.png icon-192.png icon-512.png manifest.webmanifest; do
  cp "$SRC/$f" "$DEST/$f"
done
rm -rf "$DEST/vendor"
mkdir -p "$DEST/vendor"
cp -R "${SRCROOT}/vendor/three" "$DEST/vendor/three"
if ! grep -q "$CDN" "$DEST/index.html"; then
  echo "error: import map in index.html wijst niet meer naar $CDN; pas copy-web.sh en ios/vendor/three aan." >&2
  exit 1
fi
sed -i '' "s|$CDN|/vendor/three/|g" "$DEST/index.html"
echo "web: $(find "$DEST" -type f | wc -l | tr -d ' ') bestanden gekopieerd naar $DEST (three.js lokaal)"
