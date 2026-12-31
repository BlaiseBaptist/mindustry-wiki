#!/bin/sh
# sh explore/chains/verify.sh: `bend FILE --verdict` for each file of verify.txt, two at a time
xargs -P2 -I{} sh -c 'echo "{}: $(bend {} --verdict 2>&1 | tail -1 | cut -c1-100)"' < explore/chains/verify.txt
