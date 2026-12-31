NOT FINISHED: paused on request in the middle of print 1 (metaglass from lead and scrap, 4x2).
Proved (`--verdict` said ALL PROOFS CHECK): `ChainGlassAny.chain_any`, the 4x2 (8 tiles, cost 191) keeps up at every rate up to 1.5 a second, for any arrivals, neighbour order and both timings, nothing open.
Proved (same): `ChainMaker.maker`, a print of any recipe that delivers its goal has a machine that makes it (uses `ChainNone.step_none`), nothing open.
The statement for chains is in `ChainCrew`, `ChainLaw`, `ChainWays` (verdicts seen earlier). `tests/model/chain-glass.bend` has only had the quick check.
Not proved yet: that no print has fewer than 8 tiles, so also not that nothing scores lower. `model/ChainGlassSize.bend` is unfinished and does not check.
Running at the pause: nothing.
Next step: in `explore/chains2/gen/gen_size.py` the name `apart_print` in `crowded` lacks its `Z.` (the lookbehind skips names after `{`); fix, run it, check `ChainGlassSize`.
Then the floor and the best law after blast's `BlastChainBest` and `BlastChainOne` (claude/bend2-blast, 53389093), verdicts, `copied.txt`, report on print 1.
After that: silicon 3x3, pyratite 4x2, metaglass 3x3 (first check that each keeps the rules), then smaller prints at lower rates.
