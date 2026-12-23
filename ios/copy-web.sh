#!/bin/sh
# Kopieert de webversie van het spel (repo-root) naar de app-bundle, map "web".
# Zo draait de app altijd precies dezelfde game.js als de website.
set -e
SRC="${SRCROOT}/.."
DEST="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}/web"
mkdir -p "$DEST"
for f in index.html game.js title-bg.jpg icon-180.png icon-192.png icon-512.png manifest.webmanifest; do
  cp "$SRC/$f" "$DEST/$f"
done
echo "web: $(ls "$DEST" | wc -l | tr -d ' ') bestanden gekopieerd naar $DEST"
