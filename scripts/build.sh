#!/bin/zsh
# Standard output carries only the path of the built app, so that a caller can capture it.
set -euo pipefail
cd "${0:A:h:h}"

if ! command -v xcodegen >/dev/null; then
    print -u2 "XcodeGen is missing. Install it with: brew install xcodegen"
    exit 1
fi

xcodegen generate --quiet >&2
xcodebuild -project FirstMate.xcodeproj -scheme FirstMate -configuration Release \
    -destination "platform=macOS,arch=arm64" -derivedDataPath .build/DerivedData -quiet build >&2

print "$PWD/.build/DerivedData/Build/Products/Release/First Mate.app"
