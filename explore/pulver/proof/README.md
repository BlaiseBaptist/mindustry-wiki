# Sources of the pulverizer proofs

`chk.sh gen` writes `model/Pulv*.bend` from here, `chk.sh NAME...` also checks the files named with `--verdict`.

`model/PressRound.bend` and `model/PressOrder.bend` are copied unchanged from `claude/bend2-graphite` a67eb18a.
`pre.py`, `clock.py` and `clock.bend` come from the same commit; the last two are changed for the pulverizer.

- `PulvClock.bend` (ALL PROOFS CHECK): what a working tick does to a craft, for both timings. `wound_over`: when a craft ends, the next
  one takes at most 40 ticks (41 under Float) and does not end in its first 39. `wound_on`: a tick inside a craft. `calm_on`: with
  waiting ticks left the craft does not end. It says nothing about belts, so it holds for every print with pulverizers.
