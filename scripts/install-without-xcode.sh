#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"

export DEVELOPER_DIR=/Library/Developer/CommandLineTools
# From macOS 27 on, SwiftUI's @State is a macro, and only Xcode has the plug-in that expands it.
export SDKROOT="$DEVELOPER_DIR/SDKs/MacOSX26.sdk"

if ! swift --version >/dev/null 2>&1; then
    print -u2 "The Command Line Tools are missing. Install them with: xcode-select --install"
    exit 1
fi
if [[ ! -d "$SDKROOT" ]]; then
    print -u2 "These Command Line Tools have no macOS 26 SDK, which this build needs. Build with Xcode instead: scripts/install.sh"
    exit 1
fi

scratch=.build/CommandLineTools
swiftBuild=(swift build --package-path FirstMateKit --scratch-path "$scratch" --configuration release)
$swiftBuild
products=$($swiftBuild --show-bin-path)

built="$scratch/First Mate.app"
contents="$built/Contents"
rm -rf "$built"
mkdir -p "$contents"/{MacOS,Helpers,Resources}
cp App/Info.plist "$contents/Info.plist"
cp "$products/FirstMate" "$contents/MacOS/First Mate"
cp "$products/FirstMateSound" "$contents/Helpers/FirstMateSound"
ditto "$products/FirstMateKit_FirstMateDesign.bundle" "$contents/Resources/FirstMateKit_FirstMateDesign.bundle"

iconset="$scratch/AppIcon.iconset"
mkdir -p "$iconset"
for artwork size in \
    16 16x16  16@2x 16x16@2x  32 32x32  32@2x 32x32@2x  128 128x128  256 128x128@2x \
    256 256x256  512 256x256@2x  512 512x512  1024 512x512@2x
do
    cp "App/Assets.xcassets/AppIcon.appiconset/icon-$artwork.png" "$iconset/icon_$size.png"
done
iconutil --convert icns --output "$contents/Resources/AppIcon.icns" "$iconset"

codesign --force --sign - "$contents/Helpers/FirstMateSound"
codesign --force --sign - "$built"

scripts/install.sh "$built"
