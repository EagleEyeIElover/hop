#!/bin/sh
# Checks which commands Hop animates. Run after install.sh.
HOP="${HOP:-$HOME/Applications/Hop.app/Contents/MacOS/Hop}"
fail=0
check() { want=$1; shift; got=$("$HOP" classify "$@"); [ "$got" = "$want" ] || { echo "FAIL: $* -> $got, wanted $want"; fail=1; }; }
check build xcodebuild -scheme App
check test  xcodebuild test -scheme App
check build /usr/bin/swift-frontend -c a.swift
check build swift build
check test  swift test
check build cargo build --release
check test  cargo test
check build go build ./...
check test  go test ./...
check build clang -c a.c -o a.o
check build make -j8
check test  make test
check build cmake --build out
check build ninja
check build node /p/node_modules/.bin/tsc -p .
check build node /p/node_modules/.bin/vite build
check build node /p/node_modules/.bin/next build
check build "npm run build"
check test  "npm test"
check install "npm install"
check install pnpm add react
check build yarn build
check test  python3 -m pytest -q
check test  node /p/node_modules/.bin/jest
check build java -classpath gradle-wrapper.jar org.gradle.wrapper.GradleWrapperMain assembleDebug
check test  java -classpath x plexus.classworlds.launcher.Launcher test
check build docker build .
check build docker compose build
check build flutter build apk
check build dotnet build
check install python3 -m pip install requests
check install brew install jq
check push  git push origin main
check pull  git -C /p pull
check clone git clone https://example.com/r.git
check -     node /p/node_modules/.bin/vite
check -     "npm run dev"
check -     node /p/node_modules/.bin/tsc --watch
check -     git status
check -     git push --dry-run
check -     docker compose up
check -     java -jar server.jar
check -     python3 app.py
check -     zsh -l
[ $fail = 0 ] && echo "all passed"
exit $fail
