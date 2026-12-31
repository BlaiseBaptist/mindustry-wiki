FINISHED: every block of the task is in explore/sim2 and agrees with the game on random prints; what is left out is listed at the end.

# One simulator for every Serpulo block (explore/sim2)

Nothing here is proved. It is a simulator, compared with the real game (v160.9). There are no Bend files, so explore/sims/verify.txt
is empty and no verdicts were seen.

## Tested: whole state against the game after every tick, on random prints, 0 differences
Numbers of prints and ticks for each are in the table at the end of explore/sim2/README.md.
- Item crafters: smelter, press, kiln, pyratite mixer, blast mixer, pulverizer, phase weaver, surge smelter, crucible.
- Liquids: conduits, routers, tanks, junctions, bridges, water extractor; multi-press, plastanium compressor, spore press,
  cryofluid mixer, melter, coal centrifuge, cultivator.
- Separator and disassembler, with the game's own random draws.
- Overdrive projector and dome.
- Ground, air and naval factory, and all four reconstructors.
- The harder prints for units (machines that start with a unit inside) first showed differences: two faults of mine and two of the
  test's map. All are fixed, and those prints agree now. The unit rows add four sets of seeds; two were run again after the last fix.
- The full tests pass (explore/sim2/tests/run.sh), and the silicon results are the same as before (explore/sims/gold.sh).

## What works for what
| command | crafters | liquids | separators | projectors | units |
| --- | --- | --- | --- | --- | --- |
| run, orders, adversary, drift | yes | yes | yes, one luck at a time | yes | yes |
| forever | yes | yes | no: they never repeat | no | yes |
| lumps | yes | yes | yes | yes | yes |
| split | yes | leaves them out: says nothing about them | no | no | no |

## Found on the way
- Presses (90 ticks), kilns, multi-presses and centrifuges (30), melters (10) and spore presses (20) now and then finish a craft one
  tick EARLY by float rounding. "At most one craft in 90 ticks" is false for a press: 89 ticks, once in 8,473 crafts.
- A machine updated after its projector is without the boost for one tick in 61: 1.4918 times as fast, not 1.5 (2.2295 and 2.4754,
  not 2.25 and 2.5). Built before the projector it has the full speed.
- `sim2 lumps` (new) stops inlets for up to 4000 ticks, each by itself first, with the tiles as placed, reversed and at random. It finds
  two silicon fixtures that are fine with steady supply and don't get back to full speed after a pause: tricks/k10-10x6 (-cost994 is
  fine) in 14 of 32 orders and tricks/k6-8x4-eight-top in 12 of 32. One failure of each was replayed in the game: same states.
  The other prints in tricks/, the 4x2, and the pair and stacked prints passed 12 or 32 orders each. source-touch fails.
- A size-3 factory with a free exit makes a unit in its time and 18 ticks (dagger 918), as in model/UNITS.md on claude/bend2-units.
- At exactly the rate that a crafter drinks, its tank runs dry and it works slightly slower now and then: give a little more.
- Slag that spills sets blocks on fire at random. Comparisons stop there, and a print that spills counts as failed.

## Left out
- Pumps, the oil extractor, and crafters on floors that make them faster: they depend on the map.
- Unit caps, and units that stay near the exit and block it: units are gone as soon as they leave.
- `sim2 lumps` and `adversary` search. No failure found is no proof.
- `split` with liquids, separators, projectors or units. To pick up: `World::apart` in src/world.rs refuses them.

explore/sims holds helper scripts: gold.sh and gold2.sh compare the silicon results of two programs, dif.sh shows where a case
differs from the game, swap.py makes prints of other crafters. Their paths point to a scratch folder and must be set.
