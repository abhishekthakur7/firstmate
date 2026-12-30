#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"

scripts/check-layers.sh

# Both install routes promise the macOS 26 SDK, and install-without-xcode.sh promises tools that cannot expand
# SwiftUI's macros. Building with exactly those, when they are installed, is what holds the code to both.
# GitHub's runners carry Command Line Tools without Swift Testing, which cannot build the tests, so there the
# selected Xcode builds instead.
tools=/Library/Developer/CommandLineTools
if [[ -d "$tools/SDKs/MacOSX26.sdk" && -d "$tools/Library/Developer/Frameworks/Testing.framework" ]]; then
    export DEVELOPER_DIR=$tools SDKROOT="$tools/SDKs/MacOSX26.sdk"
fi

cd FirstMateKit
log=$(mktemp)
trap 'rm -f "$log"' EXIT
# An incremental build repeats no warning of a module it leaves alone, but it always retries a module that failed.
swift build --build-tests -Xswiftc -warnings-as-errors 2>&1 | tee "$log"
# SwiftPM's and the linker's own warnings stay warnings, and only a clean build is sure to show them.
# The Command Line Tools have no Developer folder, and the linker says so for every product.
if grep "warning:" "$log" | grep -qv "ld: warning: search path .* not found"; then
    print -u2 "\nThe build has warnings."
    exit 1
fi
swift test --skip-build
