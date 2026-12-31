#!/bin/bash
# Writes the tick's file and checks it.
D="$(dirname "$0")"; python3 "$D/tick.py"; python3 "$D/bal.py" "$D/ManyTick.src"; bash "$D/try.sh" PulvManyTick
