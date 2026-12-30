NOT FINISHED: work in progress. No rate is proved yet for a print with seven smelters.

# Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text)

model/SevenPrint.bend, for `seven()`, 8 wide, 5 high, 40 tiles, cost 730:

    def good() -> Tb.Good(7n, seven())
    def ports() -> K.TwoPorts(seven())

Open arguments: none. This says nothing yet about keeping up. The print has three
unset unloaders, so its proof looks hard too, though each carries less than in Table.seven().

model/SevenShare.bend: the new part of the argument, for a tree of two phase ends with 3
smelters and a link at the first end and 4 smelters at the second. `Share` says for each end
that its smelters are nearly full of sand or the rest of the print isn't. The laws cook_near,
cook_far, arrive, give, pass_on, keep, send, far_give, far_keep, next_rest, next_go and empty say every
kind of update keeps it; short_near and short_far say a smelter with at most one sand means the
print holds at most 1953 of 2000 steps of sand. These are laws about numbers: that a print's updates
are of these kinds is still to be proved, and there is no such print yet (see below).

# Only computed or tested

- Table.seven() under uneven supply: `sim2 adversary` of claude/bend2-check a51e78f found no
  failure at 10.5 a second in either timing (that session's runs, not repeated here). `sim2 split`
  doesn't cover unloaders.
- `seven()` above: `sim2 adversary`, 6 beams nominal and 24 beams float, found no failure.
- Prints without unloaders on coal or sand (gates, belts, phase links): complete searches of 8x5,
  10x4, 20x2, 7x6 and 14x3 found none. Small node only; large nodes were not searched.

- Also none on 11x4 (at most 4 phase links) and 9x5 (at most 2). With gates and phases alone and
  at most 2 links: none on 12x4 and 8x6. With sorters set to silicon: none on 8x5, 10x4, 7x6 (at most 2 links).
- tree.py: 3.5 million random ticks of such a tree; guaranteed sand was lost only within 24 steps of full,
  a smelter was short of sand only 176 or more below.

# Next step

1. Finish explore/seven/queue.sh: the smallest print that is such a tree (44 to 49 tiles).
2. Coal needs only the total, as in Four (127 steps to spare).
3. Then the board and the updates of that print after model/Four*.bend (claude/bend2-four 9893016),
   with SevenShare in place of Four's bound on sand.
