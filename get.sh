#!/bin/sh
# Installs the ready-built Hop. Needs no Xcode or developer tools.
set -e
URL="${HOP_URL:-https://github.com/EagleEyeIElover/hop/releases/latest/download/Hop.zip}"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
echo "Downloading Hop..."
curl -fsSL "$URL" -o "$TMP/Hop.zip"
ditto -x -k "$TMP/Hop.zip" "$TMP"
mkdir -p "$HOME/Applications" "$HOME/.hop"
[ -n "$HOP_NO_START" ] || pkill -x Hop || true
rm -rf "$HOME/Applications/Hop.app"
ditto "$TMP/Hop/Hop.app" "$HOME/Applications/Hop.app"
cp "$TMP/Hop/hop.zsh" "$TMP/Hop/agent-push.py" "$HOME/.hop/"
[ -n "$HOP_NO_START" ] || { sleep 0.5; open -g "$HOME/Applications/Hop.app"; }
echo "Hop is installed. Look for the little head in your menu bar."
