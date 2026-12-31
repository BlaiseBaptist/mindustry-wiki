# What is proved about silicon blueprints, in plain words

As of 31 December 2026. This page is for people who don't read proofs. A "print" is one blueprint; "silicon a second" is what you ask the calculator for.

"Proved" means that a small, separate checker went through every step of a proof and found no gap. It holds for all cases the sentence names, not only for those somebody tried. "Tested" and "computed" mean that a program tried many cases. That is weaker, and this page says so each time.

## The main result

For silicon made from coal and sand by smelters, with w the silicon a second you want:

| w | Best print | Tiles | Proved? |
| --- | --- | ---: | --- |
| up to 1.5 | 4x2, one smelter | 8 | yes |
| 1.5 to 3 | 2x6, two smelters | 12 | yes |
| 3 to 4.5 | 6x3, three smelters | 18 | yes |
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

**Not in the model for silicon**, so the main table doesn't speak of them: overdrive, water, containers and vaults, generators inside the print, other smelters, units, damage, and players who change things. (Large power nodes were added later; see the table below.) A design with one of those could in principle be better. All blocks start their timers at the same moment in the model; in the game each starts when it is placed.

## What else is proved

The last column says whether you find the proof on the shared branch already or only on the branch of the session that made it.

| In plain words | Files | Where |
| --- | --- | --- |
| **Every request has an answer.** There is a best design, or no design at all serves it. The same for blueprint files: a best file exists and could be found by a search. The search is far too slow to run. | RuleGenerate, RuleFiles, RuleLaw | shared |
| **They keep up.** The 4x2, 2x6, 6x3 and 6x4 make their full rate (1.5, 3, 4.5 and 6) and every lower one, however unevenly coal and sand come. | OneAny, TwoAny, ThreeAny, FourSmelters | shared |
| **Copies.** Enough copies of any print that keeps up do the job. So two 6x4 give up to 12 a second and three up to 18. That these are the best is not proved. | RuleGenerate, ManyCopies | RuleGenerate shared; the rest only claude/bend2-designs |
| **Building order.** The 4x2, 2x6, 6x3 and 6x4 also work when their blocks were built in another order than the file's. | BuiltNamed, BuiltSmall, BuiltBig | shared |
| **Pasting.** The game adds power links of its own when you paste. The 4x2, 2x6, 6x3 and 6x4 still work then, in any building order, if nothing else that uses power is near; with other blocks near, if the node is built last, as the game does by itself. Up to 3 a second no pasted file is better than theirs either. A node built early among ten or more power users can fill up and leave a smelter dark. | PasteLinks, PasteBuiltOne, PasteBuiltTwo, PasteBuiltThree, PasteBuiltFour, PasteCrowd, PasteBest | shared |
| **Files.** The files the calculator gives for the 4x2, 2x6 and 6x3 are the best ones, byte for byte. The file for the 6x4 does the job; that it is the best depends on gap 1. | WiringFiles, WiringFile4 | only claude/bend2-wiring |
| **Large power nodes** don't help: also among designs that use them, the 4x2 and the 2x6 are the best up to 3 a second. The same is shown up to 7.5 a second, with the gaps below still open there too. | LargeNode, LargeBest, LargeBest45 | only claude/bend2-largenode |
| **Cost, one smelter.** No working print for up to 1.5 a second costs less than 66 items, and the 4x2 costs 66. | Cheapest | shared |
| **Cost, two smelters.** A 4x3 for 126 items, one less than the 2x6, keeps its rate from 30/19 (1.58) to 2 silicon a second, as long as supply never falls behind the promised rate. But if the sand stops for longer (1 second at the top rate, 10 at the lowest), it can jam and never start again (tested). The 2x6 recovers. So stay with the 2x6. | GateAny | shared |
| **Metaglass.** Up to 2 a second, what one kiln makes, one 4x2 print is the best, and its file too. | KilnBest, GenKiln | shared |
| **Graphite.** Up to 2/3 a second, what one press makes, one 3x2 print is the best, in cost too. From there to 4/3 a second, two presses, one 5x2 print is the best. | PressLeast, PressBest2 | only claude/bend2-graphite |
| **Pyratite.** Up to 3/4 a second, what one mixer makes, one 4x2 print is the best. | PyraBest | only claude/bend2-pyratite |
| **The least size for any recipe** with one kind of machine: how many tiles a print needs at least, for any number of machines. For graphite the best prints known for 1 to 6 presses are exactly that small. For machines of 2x2 tiles with power the limit is exact for one and two; from three on the best prints known are larger. | FloorTable, FloorGraphite, FloorMetaglass | only claude/bend2-floor |
| **Any recipe with items and power.** Once one print is proved to keep up, enough copies serve every request that can be served at all; with a size limit besides, it is the best, and so is its file. The same rules are written down for recipes that take or make a liquid, and for prints with their own water. How liquids flow is taken for granted there, not proved. | GenGenerate, GenBest, GenFiles, GenLiquids, GenSprings | shared |
| **Units.** One ground, air or naval factory for a dagger, crawler, flare, mono, risso or retusa: the 4x3 print with a conveyor for each item is the best, in cost too. For a nova it is a print of 15 tiles. | UnitBest, UnitNova | shared |
| **Chains.** Crafters that touch and feed each other keep their full rate however unevenly the raw items come: 2 pulverizers and a smelter (silicon from scrap, 1.5 a second), 1 or 2 pulverizers and a kiln (metaglass, 1.5 or 2), 1 pulverizer and a pyratite mixer (0.75). This is about the crafters alone, not about whole prints with belts and gates, and no chain print is proved to be the best. | LinkChains, LinkSize, ChainRule | shared |
| **Power of its own.** A plant with its own generators never runs short of power, if its fuel comes in time and it starts with enough in its batteries. | Lasting | shared |

## What is open

1. **4.5 to 6 a second.** The 6x4 does the job; that is proved. Open is whether a smaller print could. Any print with four smelters needs at least 24 tiles, except perhaps an 11x2 of 22 tiles with its smelters in one of ten arrangements. Complete computer searches found none that works. The proof is partly there: such a print leaks if coal or sand has a trail to the outlet (`LastFamily`), and the rest is being worked on. In the files the gap is `LastSmall.Small`: no such print of at most 23 tiles works. If only prints count that work in whatever order they are built, a little less has to be shown (`LastAnyBuild`); that is open too. (`RuleClosed` still names it `Flow.Last`, which asks the same of boxes of any size. That is more than needed, and probably false: with room beside the smelters such a print can work.)
2. **6 to 7.5 a second.** No print under 28 tiles can do it; that is proved. Open is a proof that the 7x4 keeps up when supply is uneven (`AnyUp` of `FiveBelt.five`). The bookkeeping for sand is done (`FiveSand`), on plain numbers; that the print really follows it, and the coal half, are missing. See "Tests with bad supply" below.
3. **Above 7.5 a second** no print is proved to be the best. A print with ten smelters (10x6) looked fine in most tests, but when its blocks are built in reverse order a certain supply stops one smelter for good. So it should not be handed out.
4. **The cheapest print for two smelters.** Below 30/19 (1.58) and above 2 silicon a second nothing is known to be cheaper than the 2x6 for 127. That is proved only on the condition that every cheaper design has one of a few listed faults (`Cheap`); every one that was tried has. In between the 4x3 for 126 is cheaper and works, but doesn't survive a pause in the sand; see the table.
5. **Other recipes.** Best prints are proved only for the few rates in the table above. For more machines the size limit is there, but not that a print of that size keeps up.

### Tests with bad supply

All five prints of the table were tested, not proved, by a program that looks for a supply that makes a print fall behind (`sim2 adversary`). Coal and sand came in lumps or as late as allowed, each inlet by itself; blocks were built in the file's order, in reverse and in six random orders; at full rate and at two lower ones; with both ways of rounding time. In 240 searches no print fell behind for good. The program and its results are in `prints/`.

How far to trust this: where the game picks freely, the 4x2, 2x6, 6x3 and 6x4 were tried with every choice in each search, the 7x4 with 100 of its 6912. The same search finds the jam of the 126-cost print at once. But with a short search it did not find the known jam of the ten-smelter print, which has far more choices. So "no failure found" is no proof, and for the 7x4 it is all there is.

## How it fits together

![The groups of proof files and which rest on which](needs.svg)

An arrow means "uses". The green boxes hold the results in the tables above; everything rests on the model of the game at the bottom. A script draws this from the files themselves (`explore/ci/graph.mjs`), so it can't show a link that isn't there. Rest the pointer on a box to see its files when the picture is opened on its own.

The argument for "best" has two halves that meet in "The main theorem":

- **It works.** For each print, a long bookkeeping proof shows that no smelter ever falls behind for good, whatever comes in.
- **Nothing smaller works.** A smelter makes at most 1.5 silicon a second, so the request says how many are needed. Then every way to fit that many, with power, inlets and an outlet, into a smaller box is ruled out.

## How sure is this?

- The checker (BendTT, 1,500 lines) reads the finished proofs. It comes with a proof in Lean that it can never accept a contradiction. A mistake by the authors, or by the program that helped to write the proofs, doesn't get past it.
- It can't tell whether the model fits the game. For that the five prints were run in the real game for 12 minutes each, at full and half rate, with blocks placed in different orders: 100 of 100 runs kept their rate and let nothing else out (`explore/game-runs/RESULTS.md`). That is a test with even supply, not a proof.
- Every file was checked at least twice: by whoever wrote it, and again before it went in.

## Check it yourself

You need Node 22, Bend 2.0.41, Lean 4.34.0 and 12 GB of free memory.

```
bend model/RuleClosed.bend --verdict     the main result and all it uses
npm run test:proofs                      every file that changed since it last passed
npm run test:proofs -- --full            every file again
```

The answer has to be exactly `ALL PROOFS CHECK`. Anything else is no proof. Then read the statement: open `model/RuleClosed.bend` and look at `law answers_free`. A line `for name: Something` that names a condition you can't fill in is a gap; `answers_free` has none.

Some of the results in the second table are still only on a branch; its last column says which. To check one of those, get that branch first.
