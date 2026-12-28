#!/bin/sh
# run.sh QUEUE: one search a line ("search W H K SECONDS SEED SLOWER" or grow/extend ...); each line's output goes to
# logs/, and a line that is finished is noted in logs/done, so a restart goes on where it stopped.
cd "$(dirname "$0")"; mkdir -p logs out; touch logs/done
while IFS= read -r l; do
  [ -z "$l" ] && continue
  grep -qxF "$l" logs/done && continue
  f=logs/$(echo "$l" | tr ' /' '_-').log
  ./target/release/mid11 $l > "$f" 2>&1
  { echo "# $l"; tail -1 "$f"; grep -h FOUND "$f"; } >> logs/summary.txt
  echo "$l" >> logs/done
done < "$1"
