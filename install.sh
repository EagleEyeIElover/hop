#!/bin/sh
# Build Hop.app into ~/Applications and (re)start it.
set -e
cd "$(dirname "$0")"
APP="$HOME/Applications/Hop.app"
mkdir -p "$APP/Contents/MacOS" "$HOME/.hop"
swiftc -O -swift-version 5 main.swift Heads.swift Watcher.swift -o "$APP/Contents/MacOS/Hop"
cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>Hop</string>
  <key>CFBundleIdentifier</key><string>local.hop</string>
  <key>CFBundleName</key><string>Hop</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
</dict></plist>
EOF
# Signing with your own certificate (if you have one) keeps the Accessibility permission across rebuilds.
ID=$(security find-identity -v -p codesigning | awk '/[0-9]\)/ {print $2; exit}')
codesign --force --sign "${ID:--}" "$APP" 2>/dev/null || codesign --force --sign - "$APP"
cp hop.zsh agent-push.py "$HOME/.hop/"
pkill -x Hop || true
sleep 0.5
open -g "$APP"
echo "Installed. To auto-animate commands, add to ~/.zshrc:  source ~/.hop/hop.zsh"
