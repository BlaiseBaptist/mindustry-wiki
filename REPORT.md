NOT FINISHED: the law for any recipe is there for items and power, with one or several kinds of maker in a print. Liquids and the generator are missing. This is an interim report.

Proved (ALL PROOFS CHECK seen on the final text of each file):
- GenSame.to_general and from_general: for silicon the general law and Rule.works say the same, both ways. No open argument. It covers designs that Blocks can express, so none with a large node.
- GenCopies.copies_work: a print that keeps up at every rate up to top meets the official law in enough copies. Open argument: the claim Up.AnyUp about the print. One inlet for each item from outside.
- GenBest.floor, floor_rooms, best_print, best_for, best_cost: the best print from that claim and a size limit. Open arguments: Up.AnyUp, Size, and Rooms or Cheapest where used.
- tests/model/gen.bend, gen-copies.bend, gen-best.bend and gen-chain.bend check too.

Tested, not proved:
- tests/gen-traces.mjs: 147 prints of 15 recipes, 900 ticks each, are the same in the real game and in GenBlocks. Phase and plastanium conveyors aren't in it.
- tests/gen-clock.mjs: which makers have crafts longer than craftTime, and that a press, a kiln and a kiln with a pulverizer keep up.
- GEN.md says why the toils of the late makers are enough in a print with several kinds of maker. That is an argument, not a proof.

What I was doing: liquids, in a new file model/GenLiquids.bend. Nothing of it is written yet. The plan:
- GenBlocks stays as it is. A liquid print is an item design with a list of pipes and one liquid source for each liquid.
- Its law is GenLaw.works for the items and a condition on the pipes that can be computed: they don't overlap anything, every maker that drinks is reached from a source, no conduit ends in the open, all ports look out of the whole box, and the source brings what is used (at most 600 a second, PIPE_MAX_EXTERNAL) within the budget.
- This takes a reached maker to be always full. The game's float amounts aren't in it, so a print has to be tested in the simulator of session sims (explore/sim2/src/fluid.rs on claude/bend2-sims).
- Then laws: a Floor for the items is one for the liquid print (its box is no smaller), the law for n copies, and the best print from a size limit.
- Recipes to add: multi-press (water), plastanium compressor (oil), coal centrifuge (oil), cultivator (water).

After that: the generator (Never for idle and unfit requests, then the best from one working answer), several inlets for one item in GenCopies, recipes whose goal is a liquid, separators.

Mistakes in the text of explore/facts/FACTS.md (facts.json is right): a junction costs copper 3, not 2; the crucible has boostScale and outputScale 0.15; the disassembler's weights are 2, 1, 1, 1.

Helper scripts: explore/recipe/gensame.py wrote most of GenSame.bend (its paths are those of my machine), check.sh and traces.sh run a quick check and the comparison with the game.
