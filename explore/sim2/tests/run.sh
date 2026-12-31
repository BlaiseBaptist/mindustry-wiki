#!/bin/sh
# All tests, each file by itself at the same time. Extra arguments go to cargo.
cd "$(dirname "$0")/.."
cargo test --release --no-run "$@" 2>&1 | grep -E "^error" -A9
for b in $(cargo test --release --no-run "$@" 2>&1 | sed -n 's/^ *Executable .*(\(.*\))$/\1/p'); do
    { $b > /tmp/sim2-test-$$-$(basename $b) 2>&1 || echo "FAILED $b"; } &
done
wait
grep -h "^test \|panicked" /tmp/sim2-test-$$-*
rm -f /tmp/sim2-test-$$-*
