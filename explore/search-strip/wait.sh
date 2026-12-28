#!/bin/sh
# Waits until the searches end or one finds something (at most SECONDS), then shows the state of each.
cd "$(dirname "$0")"; end=$(($(date +%s) + ${1:-1500})); had=$(cat out/log-* | grep -c FOUND)
while [ $(date +%s) -lt $end ] && [ $(cat out/log-* | grep -c FOUND) = $had ] && ps ax | grep -q '[s]trip search'; do sleep 5; done
for f in out/log-*; do echo "== $f $(grep -c miss $f) near misses"; tail -n 11 "$f"; done
