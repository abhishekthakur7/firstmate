#!/bin/zsh
# Fails when a module imports another along no arrow of README.md's architecture diagram. It reads the sources because
# the compiler accepts any module that is already built, and SwiftPM reports only undeclared ones, once.
set -euo pipefail
cd "${0:A:h:h}"

typeset -A labels arrows
while read -r line; do
    if [[ "$line" =~ '^([A-Za-z]+)\["<b>([A-Za-z]+)</b>' ]]; then
        labels[$match[1]]=$match[2]
    elif [[ "$line" =~ '^([A-Za-z]+) --> ([A-Za-z]+)$' ]]; then
        arrows[${labels[$match[1]]}:${labels[$match[2]]}]=allowed
    fi
done < README.md

folders=(FirstMateKit/Sources/*(/))
names=(${folders:t})
ours="(${(j:|:)names})"
modifier='(@[A-Za-z_]+(\([^)]*\))?|public|package|internal|fileprivate|private)[[:space:]]+'
kind='(struct|class|enum|protocol|typealias|func|let|var)[[:space:]]+'
statement="(^|;)[[:space:]]*($modifier)*import[[:space:]]+($kind)?\`?${ours}\\>"

violations=0
for folder in $folders; do
    module="${folder:t}"
    # Each match is <file>:<line>:<import>. Finding none is no failure.
    matches=$(grep -rnoE --include='*.swift' "$statement" "$folder" || (( $? == 1 )))
    for found in ${(f)matches}; do
        [[ "$found" =~ "^([^:]+:[0-9]+):.*[[:space:]\`]${ours}\$" ]]
        if (( ! ${+arrows[$module:$match[2]]} )); then
            print -u2 "$match[1]: $module may not import $match[2]"
            violations=1
        fi
    done
done
if (( violations )); then
    print -u2 "\nREADME.md's architecture diagram has the allowed imports."
    exit 1
fi
