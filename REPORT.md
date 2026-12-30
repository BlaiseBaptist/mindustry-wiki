NOT FINISHED: unit factories and reconstructors are still missing from the simulator.

# One simulator for every Serpulo block (explore/sim2)

Nothing here is proved: it is a simulator, compared with the real game (v160.9). There are no Bend files, so explore/sims/verify.txt is empty.

## Works, and compared with the game after every tick on random prints without a difference
Numbers of prints and ticks are in the table in explore/sim2/README.md.
- All item crafters: smelter, press, kiln, pyratite mixer, blast mixer, pulverizer, phase weaver, surge smelter, crucible.
- Liquids: conduits, routers, tanks, junctions, bridges, water extractor; multi-press, plastanium compressor, spore press,
  cryofluid mixer, melter, coal centrifuge, cultivator.
- Separator and disassembler, with the game's own random draws.
- Overdrive projector and dome.

## Worth knowing
- Presses (90 ticks), kilns, multi-presses and centrifuges (30), melters (10) and spore presses (20) now and then finish a craft one
  tick EARLY by float rounding. A law that says "at most one craft in 90 ticks" is false for a press.
- A machine updated after its projector is without the boost for one tick in 61 (1.4918 instead of 1.5).

## In progress and next
- Next: unit factories and reconstructors in explore/sim2, from the rules in model/UNITS.md and explore/units on claude/bend2-units
  (db8d68c), then their comparison in explore/sim2/game/Compare.java.
- The full test run and the silicon check were cut off by a time limit after the last change to projectors; run them again.
- Left out: pumps and the oil extractor (they need a certain floor), crafters on floors that make them faster.
- explore/sims holds helper scripts: gold.sh/gold2.sh compare silicon results of two programs, dif.sh shows where a case differs from
  the game, swap.py makes prints of other crafters. Their paths point to a scratch folder and must be set.
