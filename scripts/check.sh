#!/bin/zsh
# Warnings fail the check because, in an incremental build, SwiftPM only warns when a module imports a layer that
# Package.swift does not allow it.
set -euo pipefail
cd "${0:A:h:h}/FirstMateKit"

# Both install routes promise the macOS 26 SDK, and install-without-xcode.sh promises tools that cannot expand
# SwiftUI's macros. Building with exactly those, when they are installed, is what holds the code to both.
tools=/Library/Developer/CommandLineTools
if [[ -d "$tools/SDKs/MacOSX26.sdk" ]]; then
    export DEVELOPER_DIR=$tools SDKROOT="$tools/SDKs/MacOSX26.sdk"
fi

log=$(mktemp)
trap 'rm -f "$log"' EXIT
swift build --build-tests 2>&1 | tee "$log"
# The Command Line Tools have no Developer folder, and the linker says so for every product.
if grep "warning:" "$log" | grep -qv "ld: warning: search path .* not found"; then
    print -u2 "\nThe build has warnings. An import across a layer boundary shows up as a missing dependency."
    exit 1
fi
swift test --skip-build
