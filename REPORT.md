NOT FINISHED: work in progress. No rate is proved yet for a print with seven smelters.

# Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text)

model/SevenPrint.bend, for `seven()`, 8 wide, 5 high, 40 tiles, cost 730:

    def good() -> Tb.Good(7n, seven())
    def ports() -> K.TwoPorts(seven())

Open arguments: none. This says nothing yet about keeping up. The print has three
unset unloaders, so its proof looks hard too, though each carries less than in Table.seven().

# Only computed or tested

- Table.seven() under uneven supply: `sim2 adversary` of claude/bend2-check a51e78f found no
  failure at 10.5 a second in either timing (that session's runs, not repeated here). `sim2 split`
  doesn't cover unloaders.
- `seven()` above: `sim2 adversary`, 6 beams nominal and 24 beams float, found no failure.
- Prints without unloaders on coal or sand (gates, belts, phase links): complete searches of 8x5,
  10x4, 20x2, 7x6 and 14x3 found none. Small node only; large nodes were not searched.

# Next step

1. Finish the searches in explore/seven/queue.sh and queue2.sh (sorters on 40 and 42 tiles; 44, 45).
2. Take the smallest print without unloaders on supply lines. The argument of claude/bend2-four
   carries over to any tree of phase links: an item is refused only when all behind it is nearly full.
3. Test its facts at random, then write model/Seven*.bend after model/Four*.bend (9893016).
