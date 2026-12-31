NOT FINISHED: the law for any recipe is done; its generator lacks one thing, the argument `rows`, left open by decision (below). Under way: blueprint files for the other recipes, and liquids made inside a print.

Session recipe: the model of the game and the official law for any Serpulo recipe, as data. How to prove a new recipe with it: model/GEN.md.
No existing file was changed. Files to check, in import order: explore/recipe/verify.txt.

## Proved (`--verdict` printed ALL PROOFS CHECK on the final text of every file in verify.txt)
Every law with template arguments is used in a test, so the kernel has checked it. Before 9fbebf4 three were not: GenBest.floor_rooms, GenWet.floor, GenPour.floor.
The law is GenLaw.works(q, d, n): n copies of design d serve request q of any recipe. The recipe is data: size, cost, items in and out, capacities, craft time, power.
- GenSame.to_general, from_general: for silicon this law and Rule.works say the same, both ways. No open argument. It covers the designs Blocks can express, so none with a large node.
- GenCopies.copies_work: a print that keeps up at every rate up to top meets the law in enough copies. Open: Up.AnyUp, the claim about the print. One inlet for each item from outside.
- GenBest.floor, floor_rooms, best_print, best_for, best_cost: the best print. Open: Up.AnyUp, Size (a size limit), and Rooms or Cheapest where used. Session metaglass has filled them in for one kiln.
- GenGenerate.nothing_unfit, nothing_idle: a request beyond its budgets, or for nothing, is served by no design (the last for recipes that take an item from outside). No open argument.
- GenGenerate.always_served, served_or_never: with one print that keeps up at some rate, every request is served by enough copies of it or by no design. Open: Up.AnyUp of that print.
- GenGenerate.verdict: every request has its best print or is served by nothing. Open: solve, the best print of the requests that fit.
- GenEvery.best_of_all: from any one print that works, the best one. Open: rows, for each number of copies up to that print's score the smallest that works, or that none does. covers: a legal print covers a tile, no open argument. GenEveryWet and GenEveryPour: the same for prints with liquids.
- GenWet.dry_floor, floor, copies_work, best_print, best_cost: prints that drink a liquid from outside (law: GenLiquids.works). Open: Up.AnyUp for the items, Size or a floor, Cheapest.
- GenPour.copies_work, floor, best_print, best_cost: slag, oil and cryofluid as the goal. Open: AnyPour, Size or a floor, Cheapest.

## What the laws for liquids take for granted (GEN.md has the list)
- A maker that the pipes reach always has enough, and what is made runs off at once. The flow in the pipes isn't modelled.
- For slag and oil crafts are counted, not liquid: a craft is a tick short once in 838861 (melter) or 419430 (press), and gives that much less.
- No pipe may take both the goal and a drink. That is stricter than the game, so "best" there means best among prints that keep to it.

## Tested, not proved
- tests/gen-traces.mjs: 324 prints of 22 recipes, 132 of them with pipes, 900 ticks or more each. What every block of the item print holds after every tick is the same in the real game (v160.9) and in GenBlocks. Mass drivers aren't in it, and pipes run only in the game.
- tests/gen-clock.mjs: which makers have crafts longer than craftTime; a press, a kiln and a kiln with a pulverizer keep up.
- The six example prints of tests/model (explore/recipe/prints): no failure found with supply in lumps and long pauses, in three building orders and both timings, in the simulator of session sims.
- In a print with several kinds of maker only the late ones have their work counted. GEN.md argues why that is enough; it isn't proved.

## Missing, and where to pick it up
- `rows` of GenEvery.best_of_all. For silicon RuleHome gets it by a search that rests on Home, Every and AnySupply, about 17,000 lines about silicon designs. The part to generalise is AnySupply.any_decided: whether a design works, decided over its finitely many states.
- That a best print can't fail to exist, without `rows`, can't be proved the usual way: that uses one hypothesis twice, and Bend lets a function be used once.
- Several inlets for one item in GenCopies (GenUp.Enough and total_one assume one); no print so far needs it.
- A liquid made and drunk inside one print, and separators, which draw at random (session random).
- The law of files (RuleLaw, RuleFiles) for other recipes: nothing here is about blueprint files.

## Mistakes in explore/facts/FACTS.md (facts.json is right)
A junction costs copper 3, not 2; the crucible has boostScale and outputScale 0.15; the disassembler's weights are 2, 1, 1, 1.

Scripts in explore/recipe: recipes.py writes GenRecipes and GenWetRecipes, pour.py writes GenPour, every.py GenEveryWet and GenEveryPour, gensame.py wrote most of GenSame (its paths are those of my machine), check.sh is a quick check, traces.sh the comparison with the game.
