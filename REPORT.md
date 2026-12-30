FINISHED: every law asked for was read and tested; no false or empty law, but the plain claim holds only with the limits below.

# Audit of the official law (bend2-audit)

`explore/audit/README.md` has every law in plain English and the full list of limits. Verdicts: `explore/audit/results/`.

## Verdict

No fault in the proofs, no law that is empty, no way found to prove Empty. The laws up to 3 silicon a second say what we tell people
only with the limits named: own power node, no overdrive, ports on the print's own distribution blocks, one item on each belt.

## Faults and limits, by how much they hurt

1. **Power node outside** (rule, decided; not said in RuleNamed or STATUS.md). 2x3, 6 tiles, 1.5/s: `prints/k1-2x3-outside-node.json`. In the
   real game it matched our simulator in every tick of 50 cases, 864,000 ticks. Law's best: 8 tiles. Test: `tests/model/audit.bend`.
2. **Overdrive isn't in the model.** The 2x6 with a projector and a titanium belt behind makes 4.2 to 4.47/s in the real game on 16 tiles;
   law's best: 18.
3. **Ports must be distribution blocks of the print.** A smelter fed straight by outside belts needs 2x3 with its node: `cases/direct.txt`.
4. **One item for each inlet.** A mixed belt gives a 2x3 with its own node at 1.5/s (`cases/mixed.txt`), but 1% too much coal or too little
   sand stops it for good, so the law's promise about surplus fails anyway. Test: `tests/model/limits.bend`.
5. **`Best` claims score and copies, not cost.** The proved 6x3 and 6x4 cost 192 and 310; the table has 185 and 277.
6. **Above 10.5/s** the law puts a plain conveyor behind sorter, gate and unloader outlets: it refuses a 42-tile print (table: 45).

## The second reader's five points

1. Holds, costs nothing: own rates [30, 30] at use 40 accept [10, 10], but the same layout with own rates [30, 10] is legal and isn't asked
   that (`tests/model/limits.bend`). The general step, own rates [30, ..., 30, rest], is argued on paper, not proved in Bend.
2. Building order: PROVED, see below. Blocks built at different ticks can't be said in the model (one clock); tested in the real game.
3. Holds, harmless: it only lets more rivals in, and the named prints' proofs don't use it.
4. Holds. Matters only where an item needs over 11/s: sand from 5.5 silicon/s, coal from 11. No smaller print known.
5. Holds. Up to 3/s there is no free cell for such a block. Not searched with these blocks for more.

## Proved here (verdict ALL PROOFS CHECK seen on the final text, no open argument)

- `BuiltSmall.one_any_order`, `two_any_order`, `BuiltBig.three_any_order`, `four_any_order`: the 4x2, 2x6, 6x3 (192) and 6x4 (310), in any
  number of copies that make enough, meet the official law in every order the blocks may have been built.
- `BuiltNamed.best_one_built`, `best_two_built`: the best prints up to 1.5 and 3/s, and in every building order.
- Not covered: the table's 6x3 of 185, 6x4 of 277 and the 7x4.
- 29 files model/Four*.bend, Phase*.bend are copied unchanged from claude/bend2-core4 4b4cc28.

## Tested only

- Real game, each block placed at a random tick while the belts run (`stagger.sh`): the four proved prints, 25 random schedules each, over
  20 and 600 ticks, exact and 30% surplus supply: 400 runs, all at full speed. The table's 185, 277 and 7x4: 150 runs, exact supply, the same.
- No random print broke NoLeak (60,000 each with 2, 3, 4 smelters, 40,000 with 6) or Last (240,000). Weak evidence from four smelters
  on: the same search finds known prints with two and three smelters (77 of 36,000, 3 of 40,000), but not the known 6x4 in 15,000.
  NoLeak and NoTight are no longer needed: bend2-core4 has 3 to 4.5/s without open argument. Last is open for 4.5 to 6/s there.
- Smaller boxes with two inlets for an item or the node outside (8x2, 4x4, 11x2, 5x4; 20,000 to 30,000 each): none keeps up. In 4x4 with
  the node outside it mostly didn't reach, so that run says little.

## Checked and found sound

- Verdicts of Rule, RuleNamed, RuleCertain, RuleCertain3, RuleGenerate, RuleFiles, RuleLaw, RuleTop, RuleHome, NoCross, Flow, Rooms3,
  Last, LeakRun. Every one but Rule spoilt in one place fails at that place (`results/spoilt.txt`; two spoilt forms of RuleTop ran out of memory,
  a third fails as it should).
- Hypotheses met by real requests and designs, edges 1.5, 3 and 4.5 included. No @unsafe or hole; BendTT's axioms are propext,
  Classical.choice and Quot.sound. Trusted without proof: Bend's translation to BendTT, and a cached BendTT binary isn't rechecked.

## Missing, and where to pick it up

Timers that start at different ticks (needs a clock for each block in Blocks.bend). Building orders of the 6x3 of 185, 6x4 of 277 and 7x4: once
their AnyUp is proved, `explore/audit/built.py` makes the version for all orders. RuleNamed and STATUS.md should name limits 1 to 5.
