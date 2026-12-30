NOT FINISHED: any building order, "nothing better exists" and the list of other differences are still open.

Task: do the power links that the game adds on pasting change how a print runs?

PROVED (`bend FILE --verdict` printed ALL PROOFS CHECK on the final text)
- PasteSame.works_powered: two designs that differ only in power links work alike if the same smelters and linked bridge ends have power.
- PasteQuiet.tick_quiet, PastePower.spread_more (more links never take power away).
- PasteLinks.all_lit, more_links: if every smelter and linked bridge end has power, added links change nothing, as long as the grid's node keeps a free slot.
- PasteRows, PasteNode.row_is, PasteLight.lit_by/links_light, PasteStar.link_out/link_in/joined_star: helpers about a print with one node.
- PasteOne.one_any (4x2) and PasteTwo.two_any (2x6): with any links its node can have (PasteAny.Allowed: distinct, in reach, at most 9, every smelter linked or touching) the print works for every request and number of copies for which the file's works.

NOT YET CHECKED BY THE KERNEL
- PasteThree.three_any (6x3) and PasteFour.four_any (6x4): the same law. An earlier text passed --check-only; the verdict of the present text was still running.
- PasteFar: helpers for the order law, in progress.
- The edited comment-free line in PasteGame (order of arguments of joined) has its verdict; it agrees with the game on 600 further random files.

TESTED IN THE REAL GAME (explore/paste)
- PasteGame against the game: 0 of 1400 random files differ apart from ties between equally near buildings.
- 105 files of tests/model-paste.mjs: 16 differ. 1 isn't about power, 5 have other links but the same power, 10 give power to a smelter without power in the file. None loses power.
- 300 pastes of each named print in random order with neighbours: all smelters powered.

FALSE IN GENERAL
- A file with a smelter without power: the game may power it, so it doesn't run like the file.
- 2x6 with ten batteries near and its node built first: smelter 0,0 gets no power (edges.mjs). In the normal order it is fine.
- 6x4 pasted twice side by side from a file whose phase conveyors store no link: phase 3,0 links to the next copy (21 of 60 pastes wrong). Files saved by the game store "link to nowhere" and are safe.

NEXT STEP
- PasteOrder.bend: for every order in which each building is finished once, the node's row in PasteGame.links_made passes PasteAny.allowed. Induct over the order with: the table is PasteStar.star(n, a, xs); xs is empty until the node stands; afterwards each standing smelter is in xs or touches the node. PasteFar has the facts about half-built prints.
- Then: stands(order, ties, print) works for the four prints; best_one/best_two carried over to pasted files; a counterexample in Bend; tests in tests/model/; item 4 (order, rotation, sorter and bridge settings, refused blueprints).
