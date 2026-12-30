NOT FINISHED: the size limits aren't tied to the general law GenLaw.works yet; the last geometry step is missing.

Session bend2-floor: how many tiles a print with n machines needs, for any recipe.
The general law (model/GenBlocks, GenLaw, GenUp, GenRecipes) is copied unchanged from claude/bend2-recipe aa303f7.

PROVED (I saw `bend FILE --verdict` print ALL PROOFS CHECK on the final text)
- FloorRoom, FloorSizes: how many squares of any side fit in a box.
- FloorTouch.limit: the least box for n machines of any side that each lie beside a carrying tile, with small or large nodes. It is about squares, not yet about designs.
- FloorSeen: the scans it uses. Presses, n = 1..5: 6, 10, 16, 20, 24 tiles. Powered 2x2 machines with 3 ports: 8, 12, 16, 20, 26. With `deep` (needs a no-leak fact that is NOT proved for general recipes), n = 3..5: 18, 22, 28.
- FloorStill.step_good: a machine that nothing hands to never works, for any recipe.
- FloorKind.step_clean: a place without a machine never gets one.
- FloorWork.only_busy: the work done is at most that of the machines that may work.
- FloorNeed.needs: from GenLaw.works(q, d, n), n times the machines that may work covers the work the request needs.
- FloorSite.busy_touched: those machines touch a carrying block, in the print or outside.

ONLY CHECKED WITH --check-only, so not proved yet
- FloorGround: the tiles of a design as squares in its own box.
- FloorRim: nothing in front of an inlet or outlet touches a machine (law `front` only).

COMPUTED: with no port condition the scans give 6, 10, 16, 20, 24 for presses and 6, 10, 16, 20, 26 for powered machines, so ports matter only for n = 1 and 2. The scratch file for this was removed.

TESTED in my simulator, not proved: press prints 3x2, 5x2, 8x2 and 4x4, 5x4, 6x4 for n = 1..5. They meet the limits above. The searches for 8x2 and 4x4 weren't finished.
Prints on other branches, not checked by me: metaglass 4x2, 2x6 and 3x4, 6x3, 6x4, 7x4 (8, 12, 18, 24, 28 tiles) and pyratite 4x2, 4x3 (8, 12).

NEXT STEP
1. FloorRim: use `front` for all inlets, outlets and supply belts, so that a touched machine lies beside a carrying tile of the print (FloorGround.near_of). Find the node of a powered print. Then apply FloorTouch.limit and FloorNeed.needs for the law about GenLaw.works, first without ports.
2. The port condition for one and two powered machines (8 and 12).
3. --verdict on FloorGround and FloorRim, tests/model, explore/floor/verify.txt, the table of limits against the best prints.

The .src files in explore/floor/src become model/*.bend with expand.py. gen/ holds the scripts that wrote FloorGround.src and FloorRim.src; their paths point to my scratch folder.
