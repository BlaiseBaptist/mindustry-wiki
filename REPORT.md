PAUSED for three days at Blaise's wish; nothing is running.
- Proved, verdicts seen: the best answers for one mixer (4x2), two mixers (2x6) and one mixer with its own pyratite (4x3, `BlastChainOne.best_chain`).
  Three mixers (6x3) with one open argument, `Joined`.
- Was running: the verdict of tests/model/blast-chain.bend (quick check passed), then PressClock and PressRound; the finder on 6x4 with four mixers.
- Next: run those three verdicts, then the final report. After that `Joined`, once claude/bend2-floor has it.

NOT FINISHED: one mixer, two mixers and the 4x3 that makes its own pyratite are proved best; three mixers has one open argument; four to six are tested only.

Session bend2-blast: blast compound in the blast mixer, Serpulo, with and without its own pyratite. Prints and tests: tests/fixtures/banks/blast/README.md.

## Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text; list in explore/blast/verify.txt)

w is any rate that is asked for, not zero; "best" is GenBest.Best: the print works for every arrival pattern that keeps the guarantee, every
neighbour order and both timings, and no design in any number of copies that works scores less, or the same with fewer copies.

- One mixer: `BlastAny.blast_any` = AnyUp(blast_compound, 4x2 of 8 tiles and cost 61, 0.75/s). `BlastBest.one_mixer`: it is the best answer
  for every w up to 0.75/s. `BlastBest.blast_eight`: every copy of every answer has 8 tiles or more. Nothing is open.
- Two mixers: `BlastPairAny.pair_any` = AnyUp(blast_compound, 2x6 of 12 tiles and cost 117, 1.5/s). `BlastPairBest.two_mixers`: it is the best
  answer for every w that needs two mixers (more than 0.75, up to 1.5/s). Nothing is open.
- Three mixers: `BlastTrioAny.trio_any` = AnyUp(blast_compound, 6x3 of 18 tiles and cost 172, 2.25/s), nothing open. `BlastTrioBest.three_mixers`: it is
  the best answer for w above 1.5 and up to 2.25/s, with ONE OPEN ARGUMENT `Joined`: no print under 18 tiles does the work of three mixers
  with a mixer that hangs on one lone carrying tile. `BlastTrioBest.at_least_16` gives 16 tiles without it.
- With its own pyratite, from coal, lead, sand and spore pods (recipe blast_from_coal): `BlastChainBest.chain_twelve`: every copy of every answer has 12
  tiles or more; `chain_floor`: no answer scores under one copy of 12 tiles. Nothing is open.
- `BlastChainAny.chain_any` = AnyUp(blast_from_coal, 4x3 of 12 tiles and cost 142, 0.75/s): both mixers keep up. `BlastChainOne.best_chain`: it is the
  best answer for every w up to 0.75/s. Nothing is open.
- Size limits for any number of mixers: `FloorBlast.blast_compound_size` (files of claude/bend2-floor 16ff6b50, unchanged).

## The shared statement for chains

`model/ChainLaw.bend` (with ChainWays, ChainCrew), copied unchanged from claude/bend2-chains2 35ea4c77. My own first version, Chain.bend and ChainKind.bend in
commit a4dbc9a1, is withdrawn. MY MISTAKE: that commit overwrote the existing model/Chain.bend and tests/model/chain.bend of the silicon proof. 05a43ebb
put both back, byte for byte. No other branch had taken it at that time. Don't take a4dbc9a1 by itself.
How the proof for two kinds goes, and which laws hold for any two kinds: explore/blast/chain/PLAN.md.

## Computed only

- For 1 to 3 mixers no smaller print, and none of the same size with lower cost (finder of claude/bend2-finder). The cheapest 6x3 costs 170; the one of the proof
  has a titanium conveyor more and costs 172. The proofs are about size and copies, not about cost.
- For 4 mixers nothing in 10x2, 5x4, 7x3 and 11x2. 8x3 and 6x4 were cut after 10 minutes a row (cheapest so far 281 and 274, both above the 257 of k4-6x4).
- With its own pyratite: 12 tiles can't cost less than 142 (full search of 4x3 and 6x2, no routers and no bridges); 5x2 has none.

## Tested only

k4-6x4 (24 tiles, cost 257, 3/s), k5-7x4 (28, 417, 3.75/s), k6-7x5 (35, 712, 4.5/s), and all prints above: lumps with long pauses, each inlet by itself, reversed and random
building order, search for a supply that breaks it, and the real game tick by tick (8 cases of 6000 ticks each, no difference). For k6-7x5 test.sh says "leak"; that comes from the
test's own supply, see the README. All are smaller than what the calculator gives (24 tiles against 42, 28 against 56, 35 against 60; the chain 12 against 72).

## Missing, and where to pick it up

- `Joined` for three mixers: FloorDeep.Together, on which claude/bend2-floor is working.
- AnyUp for the 6x3 of cost 170 and for the 6x4: left to GenAuto.sound, as told. Nothing here rests on it.
- More than one blast mixer with its own pyratite: no print under two 4x3 is known, and the random search for one was short.

## Verdicts

Seen for every file in verify.txt but tests/model/blast-chain.bend (stopped by the pause; quick check passed), PressClock and PressRound (not run here).
PressClock and PressRound are unchanged copies from claude/bend2-graphite 92bb9c55; the Pyra files come from claude/bend2-pyratite.
