#!/bin/zsh
# Usage: install.sh [path of a built app]
# Without a path, the app is first built with Xcode.
set -euo pipefail
cd "${0:A:h:h}"

if (( $# )); then built="$1"; else built=$(scripts/build.sh); fi
installed="/Applications/First Mate.app"

# First Mate treats a termination signal as an ordinary quit, so history is saved and paused processes resume.
wasRunning=false
if pkill -TERM -f "^$installed/Contents/MacOS/First Mate"; then
    wasRunning=true
    while pgrep -qf "^$installed/Contents/MacOS/First Mate"; do sleep 0.2; done
fi

rm -rf "$installed"
ditto "$built" "$installed"
print "Installed $installed"

if $wasRunning; then open "$installed"; fi
