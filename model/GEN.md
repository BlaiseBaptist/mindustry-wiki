# The law for any recipe

First version: recipes with items and power, one kind of maker in a print. Liquids and prints with several kinds of maker come later; the section at the end says what will change.

## The files

| File | What is in it |
| --- | --- |
| `GenBlocks.bend` | The tick model of `Blocks.bend` with the recipe as data: `Maker`, `Recipe`, `Design`, `Job`, `init`, `step`, `report`. |
| `GenLaw.bend` | The official law: `Request`, `legal`, `offers`, `keeps_any`, `works(q, d, n)`. It is `Rule.works` for any recipe. |
| `GenUp.bend` | `AnyUp(recipe, print, top)`: the claim to prove about one print. |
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
   The result is a pair: the goal under Nominal timing, and the work under Float (one clause for each kind of maker, then `Unit`).

Every session that proves a limit should prove it about `GenLaw.works`, and say so if it leaves out the large node.

## Tested, not proved

`node --test tests/gen-traces.mjs` runs 11 prints of each of the nine recipes in the real game and in the model, 900 ticks each, and compares every block after every tick. All agree. (Needs the game's jar.) They cover belts, set and unset unloaders, sorters, routers, distributors, bridges and both nodes. Phase and plastanium conveyors are compared only for silicon, in the old model.

## Still to come

- A proof that for silicon this law is `Rule.works`.
- From `AnyUp` to `works` for any request and number of copies, and the generator.
- Liquids; more than one kind of maker in a print.
