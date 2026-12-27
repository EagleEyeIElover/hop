#!/bin/sh
# Maintainers: build dist/Hop.zip, a ready-to-run app for Apple silicon and Intel Macs.
set -e
cd "$(dirname "$0")"
OUT=dist/Hop
APP="$OUT/Hop.app"
rm -rf dist
mkdir -p "$APP/Contents/MacOS"
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target $arch-apple-macos13.0 main.swift Heads.swift Watcher.swift -o dist/Hop-$arch
done
lipo -create dist/Hop-arm64 dist/Hop-x86_64 -output "$APP/Contents/MacOS/Hop"
strip -S -x "$APP/Contents/MacOS/Hop"
# Same Info.plist as a source install.
sed -n "/<<'EOF'/,/^EOF/p" install.sh | sed '1d;$d' > "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"        # ad-hoc: no personal certificate in a public download
cp hop.zsh agent-push.py LICENSE "$OUT/"
ditto -c -k --norsrc --keepParent "$OUT" dist/Hop.zip
echo "Built dist/Hop.zip"
