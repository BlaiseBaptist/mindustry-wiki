FINISHED: both pieces, liquids between makers of one print and pasting for every recipe. Left open by decision: the argument `rows` of the general generator. Not covered in pasting: nodes that also feed water extractors or pumps, see "Missing".

Session recipe: the model of the game and the official law for any Serpulo recipe, as data. How to use it: model/GEN.md. No existing file of others was changed. Files to check, in import order: explore/recipe/verify.txt.

## New, proved (`--verdict` printed ALL PROOFS CHECK on the final text)
Piece 1, a maker that gives liquid to another (GenGifts, GenGiftRecipes: coal and plastanium from spores or from water):
- GenGifts.copies_work, dry_floor, floor, best_print, best_cost: as in GenSprings, for a press beside centrifuges or compressors. Open: AnyUp for the item print, AnyGive (the giving makers finish their crafts), a floor or Size.
- GenGifts.pipes_go: the pipes are right for every request up to top. For laws with another machine for the items, so also for a melter beside separators.
Piece 2, pasting (GenQuiet, GenBare, GenLit, GenWired, GenRelink, GenMore, GenRows, GenLinks, GenPaste, GenCrowd, GenShare, GenKilnPasted). No open argument in any of them; small and large nodes, any number:
- GenCrowd.pasted, pasted_print: if works(q, d, n), powered(d) and paste_ok(d), the print works pasted among any other blocks, with other nodes and users of power, built before and after it in any order, with all links the game adds. The print's nodes come after its other blocks, as the game queues them. The grid is linked while its node has a free slot. powered and paste_ok are calculations.
- GenCrowd.linked: the same for any links at all that hold those of the file. GenMore.more_links: for links between the print's own blocks. GenRelink.any_power: however the power gets there, the print runs the same.
- GenPaste.as_filed: right after the paste the print's nodes have exactly the file's links. links_stay: nothing built later takes one away.
- GenShare.spare_covers: two joined networks make enough exactly if one lacks no more than the other has to spare.
- GenKilnPasted.kiln_pasted: the best metaglass print up to 2/s, pasted. Nothing open but the request's own conditions.

## When more links do harm (tests/model/gen-paste.bend; 1, 2, 4 also in the game with explore/recipe/paste/harm.mjs)
1. A node is finished before the block it feeds, with 10 other users of power in range (15 for a large node): it is full. With 9 (14) nothing happens, nor if it is finished last.
2. Two nodes that have only each other in the file: the first links itself elsewhere and can be full when the second comes. paste_ok refuses such files.
3. A small node with 10 links of its own has no slot for the grid. powered refuses it.
4. The joined network makes too little power: a kiln with just enough drops from 99 to 49 crafts when linked to a kiln without power.
By `linked` these are all, for a print that passes powered: a link of the file is missing, no slot for the grid, or too little power.

## Taken for granted
- Liquids: a drinker's pauses and a giver's full tank lose no more than the tanks hold; a craft gives its full batch. The flow in the pipes isn't modelled. Two press-and-centrifuge pairs that don't touch are refused for more than one centrifuge makes, which is stricter than the game.
- Pasting: GenLinks is the game's linking (tested, not proved). A network has enough power or it isn't one; case 4 is beside the law. No insulators, diodes or conductive blocks.

## Tested, not proved
- explore/recipe/paste/links.mjs: 600 random files, 5,000 links, GenLinks against the game: none differs.
- explore/recipe/gifts: 840 random prints that the law allows, none falls behind by more than two crafts; 771 of the 1452 others do. same.py: 160 prints, tester and law say the same.
- tests/gen-traces.mjs: all its prints run in the game and in the model, equal in every tick; passes, 12 prints with a press beside its drinker included.
- tests/gen-paste.mjs: 85 files pasted; 17 differ from GenPlace.built in power links or dead links, none in anything else.

## Missing, and where to pick it up
- Pasting a print whose node also feeds extractors or pumps (GenSprings): the item print doesn't have those blocks, so `powered` says no. The way: count them as blocks with power in GenPaste, and weaken `lands` in GenWired to links that lead to nothing of the site.
- A print's nodes finished before its other blocks with nothing around (PasteEnd.any_order for silicon). A paste does that only if items run out.
- `rows` of GenEvery.best_of_all, open by decision. Several inlets for one item: no recipe needs them.
- No law about pipes in files: GenFile reads and writes them, GenPlace doesn't say how overlapping pipes are built.

## Questions to other sessions (I changed nothing there)
- fluids: FluidAny is about one machine with liquid from outside, so nothing is done twice. Will your prints use GenGifts for press and compressor, and do their nodes feed extractors? Then the first point above comes first.
- random: GenGifts gives you the pipes (`plumbed`, `pipes_go`). Your own law must ask for the melter's crafts. Is that enough for you?
- No crafter drinks cryofluid (only reactors, a generator and turrets), so there is no item print with a mixer beside its user.

## Earlier pieces, still valid
GenLaw, GenSame, GenCopies, GenBest, GenGenerate, GenEvery, GenWet, GenPour, GenSprings, GenFile, GenPlace, GenFiles, GenPasted, GenKiln: exact statements and open arguments in model/GEN.md and in the report of ab3fac9.
