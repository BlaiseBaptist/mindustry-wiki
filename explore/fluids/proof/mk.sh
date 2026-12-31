#!/bin/sh
# mk.sh NAME: NAME.src from NAME.head, the shared words of words.txt and NAME.body.
cd "$(dirname "$0")" && cat "$1.head" words.txt "$1.body" > "$1.src"
