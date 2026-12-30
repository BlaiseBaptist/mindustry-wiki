# What is proved about silicon blueprints, in plain words

As of 30 December 2026. This page is for people who don't read proofs. A "print" is one blueprint; "silicon a second" is what you ask the calculator for.

"Proved" means that a small, separate checker went through every step of a proof and found no gap. It holds for all cases the sentence names, not only for those somebody tried. "Tested" and "computed" mean that a program tried many cases. That is weaker, and this page says so each time.

## The main result

For silicon made from coal and sand by smelters, with w the silicon a second you want:

| w | Best print | Tiles | Proved? |
| --- | --- | ---: | --- |
| up to 1.5 | 4x2, one smelter | 8 | yes |
| 1.5 to 3 | 2x6, two smelters | 12 | yes |
| 3 to 4.5 | 6x3, three smelters | 18 | written with no gap; the final kernel check is still running |
| 4.5 to 6 | 6x4, four smelters | 24 | if one gap is closed (gap 1 below) |
| 6 to 7.5 | 7x4, five smelters | 28 | if another gap is closed (gap 2 below) |
| more | | | no |

**Best** means: this print does the job, in one copy, and no other design does it with a lower score, however large or odd, in however many copies. The score of n copies of a print that covers a tiles is a × n × 1.2^(n−1); lower is better, and with equal scores fewer copies win.

It holds for every w in the range, whole number or not, whenever there is at least w coal and 2w sand a second. Less can't make w silicon.

**What it doesn't say.** Other prints may be as good. Of prints with equal score and copies, the table's need not be the cheapest: see "Cost" below. And "best" is under the rules in the next section.

## Which rules of the game

The proofs are about a model of the game, tick by tick, written from the game's source (v160.9). A print has to:

- make the silicon asked for, for ever, after a short start;
- **manage uneven supply**: coal and sand may come in any pattern, bunched or with pauses, as long as they don't fall behind the promised rate for good;
- work whatever the game picks where it is free to pick: the order in which a block looks at its neighbours, where each unloader starts, and two ways of rounding time;
- have power at every smelter from its own nodes, with one of them joined to your grid;
- take coal and sand only through its inlets and hand on only silicon.

These blocks may be used: silicon smelter, power node, conveyor, titanium, armored and plastanium conveyor, junction, bridge and phase conveyor, sorter, inverted sorter, router, distributor, overflow and underflow gate, unloader, mass driver.

**Not in the model**, so nothing is proved about them: large power nodes, overdrive, water, containers and vaults, generators inside the print, other smelters, units, damage, and players who change things. A design with one of those could in principle be better. All blocks start their timers at the same moment in the model; in the game each starts when it is placed.

## What else is proved

| In plain words | Where | |
| --- | --- | --- |
| For every request there is a best design, or no design at all serves it. The same for blueprint files: a best file exists and could be found by a search. The search is far too slow to run. | RuleGenerate, RuleFiles, RuleLaw | proved |
| The 4x2, 2x6, 6x3 and 6x4 keep up at every rate up to their full rate (1.5, 3, 4.5 and 6), however unevenly coal and sand come. | OneAny, TwoAny, ThreeAny, FourSmelters | proved |
| Enough copies of any print that keeps up do the job. So two 6x4 give up to 12 a second and three up to 18. That these are the best is not proved. | RuleGenerate, ManyCopies | proved |
| The 4x2, 2x6, 6x3 and 6x4 also work when their blocks were built in another order than the file's. | BuiltSmall, BuiltBig | proved |
| When a blueprint is pasted, the game adds power links of its own. If every smelter already has power, they change nothing. | PasteLinks | proved |
| The files the calculator gives for the 4x2 and 2x6 are the best ones, byte for byte. For the 6x3 it is proved that the file does the job; that it is best has one open condition there, which the main result no longer needs. | WiringFiles | proved |
| **Cost.** No working print for up to 1.5 a second costs less than 66 items, and the 4x2 costs 66. | Cheapest | proved |
| Copies of a print that keeps up do the job for any recipe with items and power, not only silicon. No print of another recipe is proved to keep up yet. | GenCopies | proved |

## What is open

1. **4.5 to 6 a second.** Any print with four smelters needs at least 24 tiles, but for one shape: 11x2 (22 tiles) leaves ten drawings that nobody has ruled out by proof. A complete computer search over what can stand in their free tiles found none that works. In the files this gap is called `Last`.
2. **6 to 7.5 a second.** Nothing smaller than 28 tiles can do it; that is proved. What is missing is a proof that the 7x4 keeps up when supply is uneven. It has passed every test so far. This gap is called `AnyUp` of `FiveBelt.five`.
3. **Above 7.5 a second** no print is proved to be the best.
4. **The cheapest print for two smelters.** The 2x6 costs 127. A print for 126 passed all tests from about 1.58 to 2 a second. It is not proved either way.
5. **Other recipes.** The general rules are written down; no best print is proved.

## How it fits together

![The groups of proof files and which rest on which](needs-all.svg)

An arrow means "uses". The green boxes hold the results in the tables above; everything rests on the model of the game at the bottom. A script draws this from the files themselves (`explore/ci/graph.mjs`), so it can't show a link that isn't there. Rest the pointer on a box to see its files when the picture is opened on its own.

The argument for "best" has two halves that meet in "The main theorem":

- **It works.** For each print, a long bookkeeping proof shows that no smelter ever falls behind for good, whatever comes in.
- **Nothing smaller works.** A smelter makes at most 1.5 silicon a second, so the request says how many are needed. Then every way to fit that many, with power, inlets and an outlet, into a smaller box is ruled out.

## How sure is this?

- The checker (BendTT, 1,500 lines) reads the finished proofs. It comes with a proof in Lean that it can never accept a contradiction. A mistake by the authors, or by the program that helped to write the proofs, doesn't get past it.
- It can't tell whether the model fits the game. For that the five prints were run in the real game for 12 minutes each, at full and half rate, with blocks placed in different orders: 100 of 100 runs kept their rate and let nothing else out (`explore/game-runs/RESULTS.md`). That is a test with even supply, not a proof.
- Each file was also checked by the session that wrote it. What was checked again for this page, and with what result, is in [CHECKED.md](CHECKED.md).

## Check it yourself

You need Node 22, Bend 2.0.41, Lean 4.34.0 and 8 GB of free memory.

```
bend model/RuleClosed.bend --verdict     the main result and all it uses
npm run test:proofs                      every file that changed since it last passed
npm run test:proofs -- --full            every file again
```

The answer has to be exactly `ALL PROOFS CHECK`. Anything else is no proof. Then read the statement: open `model/RuleClosed.bend` and look at `law answers_free`. A line `for name: Something` that names a condition you can't fill in is a gap; `answers_free` has none.

The main result isn't in the shared branch yet. Until it is, get all branches together first with `git fetch origin && node explore/ci/gather.mjs build/all`, then use `build/all/model/RuleClosed.bend`.
