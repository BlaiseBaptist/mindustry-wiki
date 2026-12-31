#!/bin/sh
# batch.sh RECIPE N FROM TO ...: scans one after the other, one thread, logs in log/.
here=$(cd "$(dirname "$0")" && pwd)
while [ $# -ge 4 ]; do
  THREADS=${THREADS:-1} timeout ${TIME:-3000} "$here/search/target/release/fluids" scan $1 $2 $3 $4 "$here/out" > "$here/log/$1-$2.txt" 2>&1 || echo "stopped" >> "$here/log/$1-$2.txt"
  shift 4
done
