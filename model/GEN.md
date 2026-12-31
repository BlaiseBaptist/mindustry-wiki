# The law for any recipe

Recipes with items and power, with one or several kinds of maker in a print, then liquids, then blueprint files. The section at the end says what is missing.

## The files

| File | What is in it |
| --- | --- |
| `GenBlocks.bend` | The tick model of `Blocks.bend` with the recipe as data: `Maker`, `Recipe`, `Design`, `Job`, `init`, `step`, `report`. |
| `GenLaw.bend` | The official law: `Request`, `legal`, `offers`, `keeps_any`, `works(q, d, n)`. It is `Rule.works` for any recipe. |
| `GenUp.bend` | `AnyUp(recipe, print, top)`: the claim to prove about one print. |
| `GenCopies.bend` | `copies_work`: from `AnyUp` to `works` for every request and enough copies. Proved, no open argument but the claim. |
| `GenBest.bend` | What the best answer is (`Best`, `Least`), and `best_for`, `best_print`, `best_cost`: it follows from the claim and a size limit. |
| `GenRecipes.bend` | The recipes themselves, with the numbers of `explore/facts/facts.json`. |

`GenBlocks.bend` is written by `python3 explore/recipe/port.py plan/blocks.py > model/GenBlocks.bend` from `Blocks.bend` and the hand-written parts in `explore/recipe/parts/`. `GenRecipes.bend` is written by `python3 explore/recipe/recipes.py`. Change those, not the results.

## What differs from the silicon model

- An item is its place in the recipe's list of items: `Nat`, from 0. The list is in the order of the game's ids. For silicon: sand 0, coal 1, silicon 2.
- What a block holds is a list with one number for each item.
- `Factory{maker}` takes the place of `Smelter{}`. The maker carries its size, cost, times and items. Read it with `cap_of`, `needs_of` and so on; don't match on `Maker{..}` in proofs, since fields may be added.
- `Large{}` is the large power node: 2x2, cost 18, 15 links, 15 tiles. `Blocks.bend` doesn't have it.
- The request carries the recipe: `Request{recipe, wanted, budget}`, with one budget for each item.
- Legal means what it means for silicon, and also that each maker is one of the recipe's and that no block is set to an item outside the recipe.
- If something in a print uses power, the print needs a node of its own, small or large, that the grid links to. A node outside doesn't count. A print of graphite presses needs none.
- `work` counts the makers whose name is in the plant's `gauge`; `aim(name, x)` sets it. It has no effect on what happens.

## How to prove a print of a recipe

1. Take the recipe from `GenRecipes.bend`, say `Rs.graphite()`. If it isn't there, add it to `RECIPES` in `recipes.py`.
2. Write the print as `Up.Print{area, cost, G.Design{layout, inlets, outlets, grid}}`. One inlet for each item that comes from outside; each inlet has a belt of its own. The rates at its inlets don't matter.
3. Check with `{==}` that it is legal for one request (`tests/model/gen.bend` does this for a press and a kiln).
4. Choose `top`, the largest rate of one copy: makers x count x 60 / craft time, or less if a belt carries less.
5. Prove `Up.AnyUp(recipe, print, top)`. Its arguments, in this order:
   - `r`, `some`, `le`: the rate asked for, that it is above 0 and at most `top`.
   - `rs`, `h`: what the inlets are connected for, one rate for each inlet, and that each is enough and carried.
   - `gs`, `g`: the same for what they guarantee.
   - `fit`: only matters for a linked phase conveyor.
   - `l`: the order of the neighbours and the starts of the unloaders' counters.
   Match on `rs` and `gs` first: every case but one rate for each inlet is empty.
   The result is a pair: the goal under Nominal timing, and what `GenLaw.Floats` asks under Float.
   - If the recipe has no toils (graphite, metaglass, crucible silicon) that is the goal again, so the claim is "delivered under both timings".
   - Otherwise it is the makers' work: one clause for each toil, then `Unit`.
6. Then `GenCopies.copies_work(print, top, q, core, still, claim, n, want, fit, enough)` gives `works(q, design_of(print, q, n), n)`:
   - `core`: four checks, `({==}, ({==}, ({==}, {==})))`; `still`: `r => {==}`. The second fails if an inlet's belt carries less than `top` uses, so it also checks step 4. `still` needs a case split if an inlet is a phase conveyor.
   - `claim`: what step 5 proved.
   - `want`: something is asked for; `fit`: the budget has what is used; `enough`: n copies at `top` make it.
   `tests/model/gen-copies.bend` does this for a press and for a kiln, with the claim as an argument.

A limit should be proved about `GenLaw.works`, and say so if it leaves out the large node.

## How to prove that it is the best

`GenBest.Best(q, d, n)`: d in n copies serves q, and nothing that serves q in any number of copies scores lower, or the same with fewer copies. `Least` also compares the total cost.

1. `one`: what one maker makes a second, `Best.speed(maker)`. `makers_for(w, one)` is how many makers w needs, rounded up.
2. `limit`: a function from a number of makers to tiles, least at 1. Prove `Size(recipe, one, limit)`: a copy whose share needs k makers covers at least `limit(k)` tiles. It is about every design that meets `GenLaw.works`, also those with idle makers or a large node.
3. `best_for(limit, least, one, some, print, top, q, core, still, claim, size, n, want, fit, enough, K, need, low)` gives `Best` for every request that needs K makers. `low` is `{==}` if the print's area is the best that the limit allows.
4. Where the limit is too low for some numbers of copies: `floor_rooms` takes a separate proof for just those (`Rooms`), and its result goes into `best_print`.
5. `best_cost` turns this into `Least`, from the least cost of a print of that area (`Cheapest`).

`tests/model/gen-best.bend` does this for one graphite press in 3x2, with the claim and the size limit as arguments.

## Why the two groups

With the game's 32-bit floats a craft isn't always `craftTime` ticks long. Over the whole cycle of its progress (`python3 explore/recipe/clock.py`) some crafts of a silicon smelter, pulverizer, plastanium compressor, phase weaver, surge smelter, cryofluid mixer, pyratite mixer, blast mixer and cultivator take one tick more. They fall behind the nominal rate without end, so the law counts their working ticks. Some crafts of a graphite press, silicon crucible, kiln, multi-press, coal centrifuge, spore press and melter take one tick less, and none takes more. There a count of ticks would fall behind, but the delivery doesn't, so the law asks for the delivery. Separator and disassembler are exact.

`recipes.py` sets the toils from this. To leave out a toil never makes the law easier: without toils it asks for the delivery under Float.

## Requests that nothing serves

`GenGenerate.bend`: a request for more than its budgets allow (`nothing_unfit`) or for nothing (`nothing_idle`, for recipes with an input) is served by no design. `verdict` puts that together with a session's `best_print`: every request is served by nothing, or it has its best print. It takes the best print of the fitting requests as an argument. `served_or_never` needs less: with one print that keeps up at some rate (`AnyUp`), every request is served by enough copies of it, or by nothing at all. 

`GenEvery.best_of_all` finds the best print from any one that works. Arguments: `Solid` of the recipe (`{==}`), the working print `d` in `n` copies, and `rows`: for each number of copies 1, 2, .. up to `bound(d, n)` (the score of that answer, rounded down) either the smallest print that works in so many copies, or that none does (`Row`). For silicon RuleHome gets those from a search; for other recipes a session has to prove them. So it asks for areas only, one number of copies at a time, and compares the scores itself. `GenBest.best_print` asks for less where one limit in the number of makers is known.

It can't be had for nothing. "If something works, it can't be that nothing is best" is true, but the usual proof isn't accepted by Bend: it needs one hypothesis twice, and a function may be used once. `GenEveryWet` and `GenEveryPour` have the same for prints with liquids (written by `explore/recipe/every.py`).

## Several kinds of maker in a print

A recipe may have more than one maker. `CHAINS` in `recipes.py` lists such recipes: the first maker makes the goal, what the others make is made inside the print. To add one, add a line there and run it. The makers are then named `kiln_in_metaglass_from_scrap` and so on, since their items are places in this recipe's list.

- What is made inside is not an input: no inlet may bring it, and no budget is needed for it. It must not leave either: only the goal may.
- `uses` is what one item of the goal takes from outside, through all steps.
- The toils are the late makers' only (the first group above). That is enough: if those do all the work that the goal needs, what they take in has to come out again, and only the goal may leave a print that holds only so much. This is an argument, not a proof. If no maker is late, the goal has to be delivered under Float.
- `GenCopies` and `GenBest` take such prints as they are. In `GenBest`, `one` is the speed of the maker of the goal; a size limit may count the others too.
- `tests/model/gen-chain.bend` has a 3x3 print of a kiln and a pulverizer.

## Liquids

`GenLiquids.bend` has the law for makers that drink a liquid from outside, `GenWetRecipes.bend` four such recipes (multi-press, plastanium compressor, coal centrifuge, cultivator) with what they drink, and `GenWet.bend` the laws about it. `GenBlocks` knows nothing of liquids. A print is an item design, its pipes and one source for each liquid: `Wet{dry, pipes, sources}`.

`GenLiquids.works(o, w, n)` is `GenLaw.works` for the item design together with `plumbed`, which a computation settles:

- The pipes stand on free tiles, bridges link to bridges of their kind within range, and all ports look out of the box around everything.
- Each source is at a pipe on the edge that takes it (as for items, not at a maker), and the liquid gets from there to every maker that drinks it. No open conduit ends on an empty tile.
- A source brings at least what is used, at most the copy's share of the budget, and at most 600 a second (`PIPE_MAX_EXTERNAL` of the planner).

What this takes for granted, and doesn't prove about the game:

- A maker that is reached always has enough. The game moves liquids in 32-bit floats. At exactly the rate that is used a tank can run dry and slow its maker down now and then, so test a print in `explore/sim2` of session sims, with a little more than it uses.
- Every maker that drinks has to be reached, also one that would stand idle. So a limit from this law says nothing about prints with a maker left dry.
- A phase conduit has its power.

To prove a best print with a liquid:

1. Prove `Up.AnyUp` for the item design alone, as for any recipe.
2. `Laid` (`r => {==}`), `Core` and `Placed` are computations, see `tests/model/gen-wet.bend`. A budget of liquid is the argument `water`.
3. For the limit either use `dry_floor`: what no item print beats, no print with pipes beats, since pipes only make the box bigger. Or prove `GenWet.Size`, where the pipes count, and use `floor`.
4. `GenWet.best_print` puts it together, `best_cost` adds the total cost, with the pipes' cost in it.


## Recipes whose goal is a liquid

`GenPour.bend` is the law for slag (melter), oil (spore press) and cryofluid (mixer); the recipes are at the end of `GenWetRecipes.bend`. It is written by `explore/recipe/pour.py`: change `explore/recipe/parts/pour*.bend`, not the file. Wanted is in units of the liquid a second. A design is a `Well`: a print with pipes and no item outlet, and the `drain` where the liquid leaves. What counts:

- For cryofluid, the ticks in which the makers work. For slag and oil, their crafts: once in 838861 crafts of a melter and 419430 of a press the floats make a craft one tick shorter, and it then gives that much less liquid. So "delivered" is short by less than one part in 8 million there, and the law doesn't say more.
- The pipes lead from every maker to the drain (`drained`), and a copy gives at most 600/s.
- No pipe takes both what is made and what is drunk, junctions excepted. This is stricter than the game, where a pipe that stays full of one liquid refuses the other. A best print proved here is best among prints that keep to it.
- What is made is taken away at once; pipes that are too slow aren't noticed.

The order of work is that for prints with a liquid, with `AnyPour` in place of `AnyUp`, `GenPour.Core`, `Laid` and `Size`, and `small`: top is at most 600/s. See `tests/model/gen-pour.bend`. One drink a recipe: with two, `GenLiquids` wouldn't notice that they mix (no such recipe on Serpulo so far).

## Water from extractors and pumps of the print

`GenSprings.bend` is the law for a print that makes the liquid it drinks: a cultivator or a cryofluid mixer beside its water extractor or pump. A design is `Own{dry, pipes, taps, springs, drain}`: the item design, the pipes, the outside sources if any, the springs, and the drain if the goal is a liquid (as in `GenPour`; else `None`). A request is a `Call`: the `Order` of `GenLiquids`, what one maker drinks a second at full speed, the liquids there is ground for (for pumps), and whether the goal is a liquid.

A computation (`plumbed`) settles:

- All stands on free tiles, every maker that drinks is reached, no conduit pours on the ground, no pipe gets two liquids.
- The springs that use power are lit by the print's own nodes, and the makers still are. Link them in the item design's nodes; `GenBlocks` ignores a link to a place where it has no block.
- There is enough (`cuts`): for every choice of makers, what reaches one of them and what the others drink at full speed is together at least what the wanted rate uses. That is so just when some way of sharing the water out is enough.
- Ports look out of the box around everything, and the springs count in the area and the cost.

What it takes for granted about pipes, and doesn't prove about the game:

- Pipes carry whatever is asked of them and share it out as well as any sharing could. The real limits belong in `model/LIQUIDS.md`; only long rows of liquid routers come near them. `explore/recipe/share.py` ran about 2,800 random prints in the simulator: none makes less than the largest flow allows.
- A maker that gets just enough on average keeps the pace of the item print. In the game it works slower instead of in turns.
- A pump stands wholly on ground of its liquid with measure 1, an extractor on ground without a bonus. The rates are the exact 6.6, 7, 48 and 118.8 a second; the game's floats are off by one part in 100 million or less.
- For the item blocks a spring or pipe is an empty tile. (`tests/gen-traces.mjs` compares this: 22 prints with extractors.)
- A phase conduit has its power.

The order of work: prove `AnyUp` (or `GenPour.AnyPour`) for the item design, then `copies_work` (or `pour_copies_work`), a floor from `floor` with a `Size` that counts springs, and `best_print`, `best_cost`. `tests/model/gen-springs.bend` has a cultivator with one extractor (5x2, up to 0.22 a second) and with three, and a cryofluid mixer between two. `dry_floor` is weak here, since a cultivator without its water is tiny.

## A maker that gives liquid to another maker

`GenGifts.bend` is `GenSprings` with gifts: a spore press whose oil a coal centrifuge or a plastanium compressor drinks, a melter for separators. A request is a `Deal`: order, `full` and `ground` as in a `Call`, and for each maker that gives a `Gift{liquid, name, full, batch, crafts}`: what it gives a second at full speed and in a craft, and how many crafts one item of the goal needs. The recipes with these numbers are in `GenGiftRecipes.bend` (coal and plastanium, from spores or from water).

`works(c, w, n)` asks three things:

- `GenLaw.works` for the items, with all makers in one recipe. There the drinkers always have their liquid.
- The makers that give finish the crafts that the goal needs (`Gives`), for all that the outside may bring.
- `plumbed`, a computation: all of `GenSprings`, also for what the makers give, and `fair`: however the work falls on the givers, all of their liquid can be drunk. It is so if each giver reaches each drinker.

To use it: prove `GenUp.AnyUp` for the item print and `AnyGive` for the makers that give, then `copies_work`, a floor from `dry_floor` or `floor`, `best_print`, `best_cost`. `AnyGive` has the shape of `GenPour.AnyPour`.

For a law with another machine for the items (separators, which draw at random): `plumbed` looks only at places, names and the wanted rate, and `pipes_go` proves it for all requests up to `top`. That law then has to ask for the melter's crafts itself, in its own machine.

Taken for granted, besides what `GenSprings` lists:

- What is right on average is right: a drinker without liquid for a while and a giver that waits with a full tank lose no more than the tanks hold. Tested by `explore/recipe/gifts` (below).
- A craft gives its full batch. The melter's and the press's give less once in 838861 and 419430 crafts, by one tick's worth.

Stricter than the game: two pairs of press and centrifuge that don't touch, together for more than one centrifuge can make, are refused, since the law can't say which press gets the spores. `tests/model/gen-gifts.bend` has the example (`two_apart`). So a best print by this law is the best of those it allows.

A liquid as the goal isn't here: no crafter needs another crafter's liquid to make one. No crafter drinks cryofluid (reactors, a generator and turrets do), so a mixer beside its user is a print without an item goal. `plumbed` would check its pipes.

## Blueprint files

| File | What is in it |
| --- | --- |
| `GenFile.bend` | `BlockFile.bend` for 49 blocks: all crafters, belts, nodes, pipes, pumps and the extractor, and all items. Names, sizes and kinds of setting are data (`title`, `size`, `role`, `items`). `decode`, `encode`, `round`. |
| `GenPlace.bend` | `BlockPlace.bend` for `GenBlocks`: what a paste builds (`built`), and that this is no larger and no dearer than the file. New: a large node takes the place of a small one. |
| `GenFiles.bend` | From the file to a print of a recipe and back; the laws about files. |
| `GenPasted.bend` | No pasted file is better, whatever power links the game adds or drops. |
| `GenKiln.bend` | The best metaglass file up to 2 a second, with nothing open. |

With a `GenBest.Best(q, d, n)` for your recipe, copy `GenKiln.bend`: `best_file` then gives `BestFile`. That says: the bytes read back as a print whose paste is d, with its ports and grid n copies of it meet `GenLaw.works`, and no file in any number of copies scores lower, or the same with fewer copies. The one new argument is `Ready`, which is `{==}` for a print with numbers. `least_files` does the same for the total cost, `generate` for the answer of `GenGenerate.verdict`: the best file, or that no file serves the request.

- Write the type of your law with `Gf.entry(...)` in full, as `GenKiln` does. With a name of its own for it the kernel ran out of fuel.
- `write` stores "linked to nowhere" (a place 200 tiles up) for bridges and phase conveyors without a link, so the game doesn't link them to a neighbor.
- A file with a maker of another recipe, a pipe or a pump is no print of `GenBlocks`, and counts for nothing. Neither does an unloader set to an item the recipe doesn't have. A sorter set to one is read as unset.
- So files of prints with pipes are read and written by `GenFile`, but there is no law about them yet: `GenPlace` doesn't say what the game does with overlapping pipes.

## Power links after pasting

When a file is pasted, the game adds power links by itself. `GenCrowd.pasted_print` says that a print that works still works then, for every recipe, with small and large nodes and any number of them, among any other blocks. To use it, copy `GenKilnPasted.bend`: next to `works` it asks for two calculations, both `{==}` for a print with numbers.

- `GenRelink.powered(d)`: with the file's links and the grid at its places every maker with power and every linked phase conveyor has power, and all links of the file lead to blocks of the item print.
- `GenCrowd.paste_ok(d)`: when the nodes are finished one after another, as the game queues them, each finds something of its own list, and the links that come out give power too.

| File | What it says |
| --- | --- |
| `GenQuiet`, `GenBare` | A block without a use for power runs the same with and without it; lists of links are read only for power. Written by the scripts in `explore/recipe/paste`. |
| `GenLit`, `GenWired` | More links, blocks and sources take power from nobody. |
| `GenRelink` | `any_power`: however the power gets there, the print runs the same. |
| `GenMore` | `more_links`: a print that works also works with any further links between its blocks, if `adds` holds (all links of the file are there, each node of the grid that had a free slot has one still). |
| `GenLinks` | The game's linking as a program, `links_made(order, ties, seen, blocks)`. |
| `GenRows`, `GenPaste` | `as_filed`: right after the print is finished its nodes have exactly the file's links, whatever is around. `links_stay`: what is built later takes none of them away. |
| `GenCrowd` | `linked`: the print works among any blocks and with any links that hold those of the file. `pasted`, `pasted_print`: so it works when it is pasted. |
| `GenShare` | When two joined networks make enough power: `both_enough`, `spare_covers`. |
| `GenKilnPasted` | The best metaglass print, pasted. Nothing open. |

More links do harm in these cases and, by `linked`, only in these. The examples are in `tests/model/gen-paste.bend`, and `explore/recipe/paste/harm.mjs` does 1, 2 and 4 in the game.

1. A link of the file is missing because a node was full. A node has 10 slots, a large one 15. Finished before the block it feeds, with 10 (15) other users of power in range, it has none left for it; with 9 (14) it has. Finished last, as the game queues it, it can't happen. A plan that lacks items goes to the end of the queue, so a player can still get there.
2. Two nodes that have only each other in the file. The first is finished when the second isn't there, links itself to what is near and can be full when the second comes. `paste_ok` refuses such a file. One link from the first node to a maker mends it.
3. No free slot for the link that brings the power: a small node with 10 links of its own. `powered` refuses it. Neighbours that are built later can fill the slots too, so link the grid when the print is finished.
4. The joined network makes too little. Then everybody gets the share `made / used`. By `spare_covers` that happens exactly if the neighbour lacks more than the print's own network has to spare. In the game a kiln on 5 solar panels finishes 99 crafts in 3000 ticks, 49 after a node links it to a kiln without panels, and 99 if the other has its 5. The model knows only full power or none, so this stands beside the law, not in it.

Not covered: a file in which a maker has no power until the game links it (`powered` refuses it; no example where that does harm). Nodes with links to water extractors or pumps: the item print doesn't have these, so `powered` says no (`tests/model/gen-paste-prints.bend`). Nodes finished before other blocks of the print, even without a crowd. Insulators, diodes and conductive blocks. That a print of a law for liquids keeps its pipes: `pasted` is about the `GenLaw.works` in it.

Of the old paste laws `PasteBest.floor_pasted` is `GenPasted.floor_pasted`. `PasteEnd.any_order`, every order with nothing around, isn't carried over; `PasteOne` to `PasteFour` are about silicon prints.

## Tested, not proved

`node --test tests/gen-clock.mjs` checks the two groups again and runs a press, a kiln and a kiln with a pulverizer at full speed.

`node --test tests/gen-traces.mjs` runs 16 prints of each of the nine recipes with one maker and 8 of each of the six with two, and 132 with pipes, in the real game and in the model, 900 ticks each, and compares every block after every tick. All agree. (Needs the game's jar.) They cover belts, set and unset unloaders, sorters, routers, distributors, bridges, phase, plastanium and armored conveyors, junctions, underflow gates and both nodes. Mass drivers are compared only for silicon, in the old model.

`node --test tests/gen-blockfile.mjs` compares `GenFile` with the game's own reader: name, size, place and kinds of setting of all 49 blocks, the 22 item ids, random prints both ways, and 1500 odd files. `node tests/gen-paste.mjs` pastes 85 files into the game and compares what stands with `GenPlace.built`: 17 differ, all in power links or in links that carry nothing.

`node explore/recipe/paste/links.mjs` compares `GenLinks.links_made` with the game on random files with up to 5 nodes, makers of all sizes, phase conveyors and drivers, half of them in the queue's order and half in a random one. 600 files with 5,000 links: none differs (10 need another order of equally near blocks, which the game leaves to its quadtree).

## Silicon

`GenSame.to_general` and `GenSame.from_general`: a design of `Blocks` meets
`GenLaw.works` with the recipe of silicon if and only if it meets `Rule.works`.
`GenSame.request` and `GenSameBlocks.e_Design` rewrite a request and a design.
`GenSameBlocks.same_init` and `same_step` say the two machines agree tick for
tick. Designs with a large power node are not covered: `Blocks` can't say them.

`explore/recipe/gifts`: random prints of 1 to 4 presses or melters, 1 to 5 centrifuges or separators and pipes between them in the simulator, with supply in bursts, stopped inlets, and the work spread as unevenly as can be. Of 840 prints that `fair` allows (508 with several givers) none falls behind by more than two crafts; of the 1452 others 771 fall behind without end. `same.py` compares `plumbed` with that tester: 160 prints, no difference. `tests/gen-traces.mjs` has 12 prints with a press beside its drinker, equal to the game in every tick.

## Before you claim anything

- Use every law with `~` arguments once, in a law without them or in a test. `--verdict` checks a template only where it is used.
- Try each print with supply in lumps and long pauses, each inlet by itself, and in reversed and random building order (`sim2 adversary --tiles reversed`, `--tiles 7`). `explore/recipe/prints` has the prints of the tests here and their results.
- An unlinked phase conveyor or bridge must be stored as linked to nowhere, or the game links it to a neighbor when it is pasted.

## Still to come

- The one thing the general generator lacks: the argument `rows` of `GenEvery.best_of_all`. For silicon a procedure decides whether a design works (`AnySupply.any_decided`), so `RuleLaw.generate` finds its rows itself. Here each row is a print with its proof, from the recipe's session. The procedure is not carried over, by decision.
- Prints with several inlets for one item, in `GenCopies`. The law allows a second inlet for an item only if more than 30 a second are used (P10), so no print of up to 10 smelters or 15 kilns needs this.
- Makers that give a liquid to another maker of the print, and separators, which draw what they make at random.
- Laws about files of prints with pipes, and about what the game links by itself (see above).
