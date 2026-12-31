NOT FINISHED, paused: size limits for one kind of machine are proved (below); the second task (`Together`, then liquids, then two kinds of machine) is in work.
- Proved with `--verdict`: the per-tick part of `Together` (FloorFence, FloorBan, FloorLeak), at commit "Floor: what a print with a hungry unloader delivers over any number of ticks". FloorLeak couldn't be used where another machine touches the starving one, so its rules were changed since: FloorStir, FloorShape, FloorPlan, FloorBan, FloorKeep, FloorLess, FloorFence, FloorCalm and the new FloorAim (where a block can't hand anything) have passed only `--check-only` on the new text. FloorHush, FloorQuiet, FloorLeak are unchecked on it (the run was stopped), other files that import the changed ones too.
- Was running: `--check-only` of FloorHush, FloorQuiet, FloorLeak. Nothing runs now.
- Next: finish those checks, then `--verdict` for all changed files and those that import them; then from a print's layout to the plans and start states of Fence, Ban and Leak, and the laws for 18, 22 and 28 tiles without `Together`; then plastanium and the other liquid recipes; then two kinds of machine.

First task, finished: every recipe with one kind of machine has a proved size limit for any number of machines, nothing open. For three to six powered 2x2 machines it is still below the best prints known.

# How many tiles a print needs, for any recipe (session bend2-floor)

## Proved (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text; all files in explore/floor/verify.txt)
No open arguments, except in FloorDeep. Small and large power nodes are both allowed.
- `FloorX.NAME_size` : `GenBest.Size(recipe, what one machine makes, limit)`: if n copies of a print keep a request (GenLaw.works), each copy has at
  least limit(m) tiles, m being the machines one copy's share needs. For graphite, metaglass, pyratite, silicon, blast compound, sand, phase
  fabric, surge alloy and silicon in crucibles without heat (FloorGraphite.graphite_size, FloorMetaglass.metaglass_size and so on).
- `FloorX.NAME_floor` : `GenBest.Floor`: the least score of any answer, over all numbers of copies. GenBest.best_for takes these two.
- `FloorTable.size`, `size_ports`: the same for any recipe with one kind of machine: give its side, power, items from outside, clock and scanned rows.
- Behind it: `FloorFlood.enough` (a kept request needs that many machines that something hands to), `FloorSite.busy_touched` and `FloorPrint.around_clear`
  (those lie beside a carrying tile of the print), `FloorDoors.ground_doors` (each item from outside and the goal take a side on the rim of
  their own), `FloorTouch.limit` (scan of all boxes), `FloorSlope.slope` (any number k of machines s x s: 4 x tiles >= (4s^2 + 1)k, + 4 with power).
- `FloorDeep.three_deep, four_deep, five_deep`: 18, 22, 28 tiles for 2x2 machines with power and two items from outside. OPEN ARGUMENT
  `Together`: no machine depends on one lone carrying tile that has fewer sides on the rim than there are ports.
- tests/model/floorreached.bend: 15 real prints are legal and exactly as large as the limit. tests/model/floorgraphite.bend: a use of the law.

| machines | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| press | 6 | 10 | 16 | 20 | 24 | 30 | 36 | 36 | 39 | 43 |
| 2x2 with power (kiln, mixers, weaver, smelter) | 8 | 12 | 16 | 20 | 26 | 30 | 36 | 36 | 40 | 44 |
| pulverizer | 3 | 4 | 6 | 7 | 8 | 10 | 12 | 12 | 13 | 14 |
| surge smelter | 15 | 24 | 33 | 42 | 54 | 57 | 66 | 75 | 85 | 94 |
| crucible | 12 | 24 | 33 | 42 | 54 | 57 | 66 | 75 | 85 | 94 |

Up to seven (3x3: five) from the scan of all boxes, then from the slope. FloorSide*.bend has the lists up to 12.

## The limit against the best prints known
| machines | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | --- | --- | --- | --- | --- | --- |
| graphite: limit / best print | 6 / 6 | 10 / 10 | 16 / 16 | 20 / 20 | 24 / 24 | 30 / 30 |
| metaglass | 8 / 8 | 12 / 12 | 16 / 18 | 20 / 24 | 26 / 28 | 30 / ? |
| pyratite | 8 / 8 | 12 / 12 | 16 / 18 * | 20 / 24 * | 26 / ? | 30 / ? |

So graphite is settled in size for 1 to 6 presses, and every 2x2 recipe for 1 and 2 machines. Also phase and silicon 8 and 12, surge 15 for one.
\* An earlier finder table; the hardened one isn't there yet. With Together the gaps for 3 and 5 close and the one for 4 is 22 / 24.

## Only computed or tested
- finder (47eb557 and later) searched the smaller boxes completely and found none for graphite 1 to 6, metaglass, phase and silicon 1 to 3, pyratite
  1 and 2, surge 1. For metaglass 4 and 5 that is the metaglass branch's search. No box contradicts a limit.
- explore/floor/reach.py: if items only have to be able to get everywhere, 16 (4x4) stays possible for three, 22 for four, 28 for five. The 4x4 needs
  an unloader that draws raw items out of a neighbour machine, so geometry alone can't exclude it.
- The prints above (sizes known, 1 to 6 machines) with explore/sim2 of t3/finish-bend-proof: lumps and pauses of up to 4000 ticks, each inlet by itself and
  several, tiles as placed, reversed and in 400 random orders (metaglass 7x4: 60), and `adversary` with 8 beams: no failure. Pyratite only for 1 and 2.
- Belt, bridge and unloader rates give no more tiles: they only add inlets, and one phase conveyor brings 30 a second. From three machines on ports add nothing.

## Missing, and where to pick it up
1. `Together` for recipes other than silicon. For silicon it is RuleLeak on t3/finish-bend-proof, in Blocks and for its speeds. A first step without
   any timing: an item is only where a path from its inlet leads (as FloorStill and FloorFlood, one item at a time). That would give 22 and 28 for four and five.
2. Recipes with several kinds of machine in one print, and crucibles with heat, have no limit here.
3. More rows: explore/floor/recipes.py writes FloorRows, FloorSide* and the recipe files; the kernel runs out of steps on big scans, hence one definition a width.
   The recipe files take up to 8 minutes each for --verdict.

Copied unchanged: GenBlocks, GenLaw, GenUp, GenRecipes, GenCopies, GenBest from claude/bend2-recipe d57b6b7; KilnSize from claude/bend2-metaglass 82b6d96.
Most Floor*.bend come from explore/floor/src/*.src by expand.py. No other file of the repository was changed.
