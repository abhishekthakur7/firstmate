#!/bin/zsh
# Usage: install.sh [path of a built app]
# Without a path, the app is first built with Xcode. It then asks whether to put the app in /Applications.
set -euo pipefail
built="${1:+${1:A}}"
cd "${0:A:h:h}"

if [[ -z "$built" ]]; then built=$(scripts/build.sh); fi
installed="/Applications/First Mate.app"
wasRunning=false

# Input that ends without an answer, as it does when nothing is typed or piped in, counts as no.
wantsInstalling() {
    local answer
    while true; do
        # zsh shows a prompt of its own only in an interactive shell, which a script is not.
        print -n -u2 "Put First Mate in /Applications, replacing the copy there? [y/n] "
        read -r answer || { print -u2; return 1 }
        case ${answer:l} in
            y|yes) return 0 ;;
            n|no) return 1 ;;
        esac
    done
}

if ! wantsInstalling; then
    print "Not installed. The built app is at $built"
    exit
fi

# The new copy is made in full beside the old one, so that the installed app is only ever missing between two renames.
staging=$(mktemp -d "${installed:h}/.First Mate.XXXXXX")
putBack() {
    if [[ ! -e "$installed" && -e "$staging/old.app" ]]; then mv "$staging/old.app" "$installed" || return; fi
    if $wasRunning && [[ -e "$staging/new.app" ]]; then
        print -u2 "The new copy could not be put in place, so First Mate opens again as it was."
        open "$installed" || true
    fi
    rm -rf "$staging"
}
trap putBack EXIT
trap 'exit 1' INT TERM HUP
ditto "$built" "$staging/new.app"

# First Mate treats a termination signal as an ordinary quit, so history is saved and paused processes resume.
if pkill -TERM -f "^$installed/Contents/MacOS/First Mate"; then
    deadline=$(( SECONDS + 30 ))
    while pgrep -qf "^$installed/Contents/MacOS/First Mate"; do
        if (( SECONDS >= deadline )); then
            print -u2 "First Mate is still running after 30 seconds, so nothing was installed. Quit it, then run this again."
            exit 1
        fi
        sleep 0.2
    done
    wasRunning=true
fi

if [[ -e "$installed" ]]; then mv "$installed" "$staging/old.app"; fi
mv "$staging/new.app" "$installed"
print "Installed $installed"

if $wasRunning; then open "$installed"; fi
