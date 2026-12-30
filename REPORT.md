NOT FINISHED: two or three verdicts are still running, see "Verdicts".

Question: a player pastes a file, and the game adds power links by itself. Does the print still run as the model says?
Answer: the 4x2, 2x6, 6x3 and 6x4 do, in every building order, if nothing else with power is near. With other power blocks near, a print is safe if its nodes are built last, as the game queues them.

PROVED (what each verdict printed is below)
- PasteGame.stands(order, ties, layout): the game's linking written as a program. Tested, not proved, to be the game.
- PasteSame.works_powered: designs that differ only in power links work alike if the same smelters and linked bridge ends have power. PasteQuiet.tick_quiet: a bridge end without a link needs no power.
- PasteLinks.all_lit, more_links: if every smelter and linked bridge end has power, added links change nothing, as long as the node that takes the grid keeps a free slot.
- PasteOne.one_any (4x2), PasteTwo.two_any (2x6), PasteThree.three_any (6x3), PasteFour.four_any (6x4): for every request, number of copies and pair of supply rates, if the file's print meets Rule.works, so does the print with any list of links that PasteAny.Allowed permits: distinct power users in reach, at most 9, every smelter linked or touching the node.
- PasteEnd.any_order: a one-node print that passes nine tests (each a calculation) ends with an Allowed list, for every order that finishes each building once and every order of equally near ones.
- PasteBuiltOne/Two/Three/Four: one_pasted, two_pasted, three_pasted, four_pasted: if the file's print meets Rule.works, so does what stands after the paste, in every order.
- PasteBest.best_one_pasted (up to 1.5/s), best_two_pasted (up to 3/s): the pasted print works, covers 8 or 12 tiles, and no pasted file of any size, built in any order, scores better. No open arguments. PasteBest.floor_pasted: for any request, a limit on all designs is one on all that is pasted.

NOT PROVED
- Other power blocks near the print. Only tested; false if a node is built early (below).
- RuleLaw's answers above 3/s in general. floor_pasted covers "nothing better"; that the answer itself still works after pasting is proved only for the prints above. For another one-node print, copy PasteThree and PasteBuiltThree. A print with two or more nodes needs a new argument in place of PasteStar.
- three_pasted and four_pasted say "if the file's print works"; that it does comes from ThreeAny.three_any and from FourSmelters.four_any on claude/bend2-four, not repeated here.

WHERE IT IS FALSE
- A file with a smelter without power: the game links a node that has no link, so the smelter runs (tests/model/paste.bend, adds_power; 10 of the 16 files below). I have no example where that lowers the output.
- A node built before its smelter with ten or more power users near: it fills up. 2x6 with ten batteries: smelter 0,0 has no power (game: edges.mjs; model: node_first). In the queue's order it is fine (node_last).
- Two nodes that list each other, ten power users near the first: the second stays without a link, even in the queue's order (edges.mjs).
- 6x4 twice side by side, if the file stores no link for its phase conveyors: phase 3,0 links to the next copy (21 of 60 pastes wrong). Files must store "linked to nowhere", as the game itself saves them.

TESTED IN THE REAL GAME (explore/paste)
- links.mjs: PasteGame against the game, 1400 random files, 0 differ apart from ties. sort.mjs: of 105 files in model-paste.mjs 16 differ: 1 not about power, 5 other links but the same power, 10 more power, none less.
- prints.mjs: 300 + 60 pastes of each print in random order with neighbours, by players and helpers: every smelter had power.

OTHER WAYS A PASTE CAN DIFFER (source, v160.9; "read" means not tried in the game)
- Order: nodes last (schematicPriority -10), the rest as in the file; a missing item moves a plan to the back. Tested. Harm: the crowded node above.
- Builder units never run playerPlaced, so bridges don't link themselves then. Tested. Less harm than a player.
- Bridge without a stored link, built by a player: the last bridge placed links to it (ItemBridge.playerPlaced). Tested. Harm.
- Rotation: a paste turned or mirrored as a whole turns link and bridge targets with it (rotatePlans, flipPlans). Read. Blocks that don't rotate lose a stored rotation; no effect (model-paste.mjs).
- Sorter: the item is stored and set when it is finished. Read. If the same sorter already stands there, validPlace refuses the plan and its old item stays. Harm.
- Refused: hidden, not unlocked, banned or unknown blocks are left out, as are plans on deep water, walls, too near an enemy core or over blocks that can't be replaced; the rest is built. Read. Harm: a print with a hole.
- Overlaps in a file: the later or earlier one stays; in the model (BlockPlace.survivors) and tested by model-paste.mjs.

VERDICTS seen on the final text, ALL PROOFS CHECK: PasteGame, PasteQuiet, PasteSame, PastePower, PasteLinks, PasteRows, PasteNode, PasteLight, PasteAny, PasteStar, PasteOne, PasteTwo, PasteThree, PasteFour, PasteFar, PasteCount, PasteStep, PasteAuto, PasteOwn, PasteServed, PasteState, PasteOrder, PasteEnd, PasteBuiltOne, PasteBuiltTwo, tests/model/paste.bend.
Only --check-only so far: PasteStands, PasteBuiltThree, PasteBuiltFour, PasteBest.
model/FourPrint.bend is an unchanged copy from claude/bend2-four, commit 9893016.
