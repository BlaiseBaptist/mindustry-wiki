#!/bin/sh
# Runs the searches listed in a file, one "MODE W H K SIDES SECONDS SEED SLOWER [START]" a line, JOBS (default 4)
# at a time with one thread each; logs go to out/.
cd "$(dirname "$0")"; mkdir -p out
export THREADS=1
xargs -P "${JOBS:-4}" -L 1 sh -c 'n=$(echo "$*" | tr " /" "--"); timeout $(($6 + 900)) ./target/release/strip search "$@" > "out/log-$n" 2>&1' strip < "$1"
