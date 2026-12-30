NOT FINISHED: the law for any recipe is there for items and power, with one or several kinds of maker in a print. Prints that drink a liquid from outside, or make one, are there too. The generator's search is missing. This is an interim report.

Proved (ALL PROOFS CHECK seen on the final text of each file):
- GenSame.to_general and from_general: for silicon the general law and Rule.works say the same, both ways. No open argument. It covers designs that Blocks can express, so none with a large node.
- GenCopies.copies_work: a print that keeps up at every rate up to top meets the official law in enough copies. Open argument: the claim Up.AnyUp about the print. One inlet for each item from outside.
- GenBest.floor, floor_rooms, best_print, best_for, best_cost: the best print from that claim and a size limit. Open arguments: Up.AnyUp, Size, and Rooms or Cheapest where used.
- GenGenerate.works_fits, nothing_unfit, nothing_idle: a request beyond its budgets, or for nothing, is served by no design (the last for recipes with an input from outside). No open argument. verdict: every request has its best print or is served by nothing. Open argument: solve, the best print of the requests that fit. always_served, served_or_never: with one print that keeps up at some rate, every request is served by enough copies of it or by no design. Open argument: Up.AnyUp of that print.
- GenEvery.best_of_all: from any one print that works, the best one, for every recipe of items. Open argument: rows, for each number of copies up to the score of that print the smallest that works, or that none does. covers: a legal print covers a tile.
- GenWet.dry_floor, floor, copies_work, best_print, best_cost: the same for prints that drink a liquid from outside (law in GenLiquids, recipes in GenWetRecipes). Open arguments: Up.AnyUp for the item part, and Size or a floor, and Cheapest for the cost. The law takes a maker that the pipes reach to have enough at all times; GEN.md lists what that leaves out.
- GenPour.copies_work, floor, best_print, best_cost: the same for slag, oil and cryofluid as the goal. Open arguments: AnyPour, Size or a floor, Cheapest. For slag and oil crafts are counted, not liquid. No pipe may take both the goal and a drink, which is stricter than the game (GEN.md).
- tests/model/gen-pour.bend, gen-wet.bend, gen.bend, gen-copies.bend, gen-best.bend and gen-chain.bend check too.

Tested, not proved:
- tests/gen-traces.mjs: 324 prints of 22 recipes, 132 of them with pipes and full sources or a void, 900 ticks or more each, are the same in the real game and in GenBlocks. Mass drivers aren't in it.
- tests/gen-clock.mjs: which makers have crafts longer than craftTime, and that a press, a kiln and a kiln with a pulverizer keep up.
- GEN.md says why the toils of the late makers are enough in a print with several kinds of maker. That is an argument, not a proof.

Missing: the rows of GenEvery.best_of_all. For silicon RuleHome.best_of_all gets them by a search that rests on Home, Every and AnySupply, about 17,000 lines about silicon designs. Also missing: several inlets for one item in GenCopies, liquids from one maker to another inside a print, separators. Next step: several inlets for one item in GenCopies (GenUp.Enough and total_one are what assumes one).

Mistakes in the text of explore/facts/FACTS.md (facts.json is right): a junction costs copper 3, not 2; the crucible has boostScale and outputScale 0.15; the disassembler's weights are 2, 1, 1, 1.

Helper scripts: explore/recipe/gensame.py wrote most of GenSame.bend (its paths are those of my machine), check.sh and traces.sh run a quick check and the comparison with the game.
