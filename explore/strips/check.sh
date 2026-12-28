#!/bin/sh
# Checks designs/*.bend with the kernel, 4 at a time (about 20 to 60 s each). usage: BEND=.../bend check.sh [NAME...]
cd "$(dirname "$0")/designs" || exit 1
[ $# = 0 ] && set -- $(ls | sed 's/\.bend$//')
printf '%s\n' "$@" | xargs -P 4 -I{} sh -c 'echo "{}: $("$BEND" {}.bend --verdict 2>&1 | head -n 1)"'
