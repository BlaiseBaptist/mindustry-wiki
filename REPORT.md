FINISHED. The floor of a print follows from L.works alone. The 3 for the ports needs one more check, because B.legal lets a block be two ports.

Branch `claude/bend-portfacts`. Merged commit of `t3/bend-laws-snapshot`: 4020251f2f351899217d4e8e90b6380617c0f2be. model/Law.bend and model/Blocks.bend are its files, unchanged.

## Laws (model/PortFacts.bend), proved in Bend for all blocks

    floor(m, p) = 4 m + (p + ceil((m + 1) / 14))
    def floor_shared(+q: Rate.Request, +d: B.Design, +n: Nat, +m: Yes(Nat.is_lt(0n, powered(d))), w: L.works(q, d, n)) ->
        Yes(Nat.is_le(floor(powered(d), 2n), area(d)))
    def floor_differ(+q: Rate.Request, +d: B.Design, +n: Nat, +m: Yes(Nat.is_lt(0n, powered(d))), +p: Yes(ports_differ(d)), w: L.works(q, d, n)) ->
        Yes(Nat.is_le(floor(powered(d), 3n), area(d)))
    def floor_held(+q: Rate.Request, +d: B.Design, +n: Nat, +m: Yes(Nat.is_lt(0n, powered(d))), w: L.works(q, d, n)) ->
        Yes(Nat.is_le(floor(powered(d), held(d)), area(d)))
    def laws(+d: B.Design, +q: Rate.Request, +m: Yes(Nat.is_lt(0n, powered(d))), +y: Yes(B.legal(d, q))) -> Laws(d)
    def poles_enough(+m: Nat) -> Yes(Nat.is_le(1n+m, Nat.mul(F.poles(m), 14n)))

- Law one is `floor_shared`: 4m + 2 + ceil((m+1)/14). Law two is `floor_differ`: 4m + 3 + ceil((m+1)/14).
- `laws` gives all three from B.legal alone (`first_law`, `second_law`, `third_law` take them out). L.works is used only for B.legal, through L.works_works1.
- `powered(d)`: the smelters with power on in B.compile(B.job(d)), with the text of model/Final.bend at 0052dea. `area(d)`: the box from B.bounds, not the layout's width and height.
- `ports_differ(d) : Bool`: the blocks under all inlets and outlets are pairwise different. `held(d)`: the tiles of the blocks under a port, a distributor or mass driver counted as 4.
- The ceiling is FloorTight.poles. `poles_enough` with FloorTight.groups_le says it is the least n with m + 1 <= 14 n. No lemma here equates it with `ceil` in model/Final.bend.

Proved on the way: smelters stand apart; each powered smelter is linked to or touches a node; a node has at most 10 links and 4 blocks on its sides; some slot of the nodes is not a smelter's, or nothing has power; blocks outside the print are neither smelters nor nodes; two ports on one side of one tile make their outside blocks overlap, so at most two of the three ports share a one-tile block.

## Shared ports: does a real print run?

Yes. Both are 4 x 2 with one smelter, legal under L.legal, held = 2, ports_differ false (kernel checks in tests/model/portfacts.bend). Coordinates are x, y; rates per second.

- `two_inlets`: sorter set to coal at 0,0; smelter at 1,0; conveyor east at 3,0; node at 3,1 linked to 1,0 and to the grid. Coal 1.5 into 0,0 from the west, sand 3 into 0,0 from the south, silicon out of 3,0 east.
- `in_and_out`: the same blocks, but the conveyor at 3,0 points west. Coal 1.5 into 0,0 from the west, sand 3 into 3,0 from the east, silicon out of 0,0 south.

Only tested, not proved: each made 90 silicon of 90 in 3600 ticks after 3600 to start, without a fault, under Nominal and Float timing at six supplies that L.offers allows (1, 1.02 and 1.2 times the use; most coal; most sand; both). Neighbour order: B.no_luck only. L.works is not proved for either, and neither ran in the real game.

What it changes: these two cover 8 tiles, as the 4 x 2 with separate ports does. By hand from the laws (not in Bend): for m = 1 and 2 law one gives 7 and 11 tiles, but both are prime and a smelter needs a box two tiles wide, so 8 and 12 stand. From m = 3 on law one is one tile lower (15 against 16 at m = 3). I did not search for prints that use it.

## Verdicts seen

`$BEND <file> --verdict` printed exactly `ALL PROOFS CHECK` after the merge for model/PortFacts.bend, tests/model/portfacts.bend, model/Law.bend, model/Blocks.bend, model/FloorTight.bend, tests/model/blocks.bend and tests/model/law.bend.
The runs above: `$BEND tests/model/portfacts.bend -o pf.js && node --stack-size=60000 pf.js`.

## Gaps

- Whether a block may be two ports is the owner's decision. If not, `ports_differ` has to become part of the rule; if so, only law one holds for every rival.
- Nothing is assumed: no @unsafe, no holes. The laws bound area only, not which prints exist.
