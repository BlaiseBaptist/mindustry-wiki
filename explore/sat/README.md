# New blocks (P9-P12): exhaustive search of small boxes, `small/`

`small K W H` goes through every print of K smelters in the W x H box: every tiling by smelters, every split
of the other tiles into blocks that move items and inert ones (node or empty), every choice of the two inlet
blocks and sides, and every type and setting of each moving block: conveyor, titanium, armored and plastanium
conveyor (4 rotations each), junction, bridge and phase conveyor (unlinked or linked to any tile in range),
sorter and inverted sorter (sand, coal, silicon, none), router, overflow and underflow gate, unloader (sand,
coal, silicon, none). Plain blocks: `T` in `small/src/main.rs`. `check.py` turns real-game prints into the
text that `small check` reads; all six prints of tests/fixtures/banks/tricks pass the filter (`results/new/check.txt`).

**Static filter (`feasible`).** For each item it floods the places the item can get to, a superset of what the
source allows; blocks not chosen yet pass everything everywhere. A print is dropped only when some smelter
can't get coal, can't get sand, or has no way for its silicon to an outlet. Block rules, from the v160.9 source:
- `Conveyor.acceptItem`: not from the front; gives only to the front. `ArmoredConveyor`: from a side only from a
  conveyor. Plastanium: accepted from any side but the front, given to any side but the back (more than the game).
- `Junction`: straight on. `Router`: every side. `OverflowGate`: straight on or sideways. `Sorter`: its item straight
  on, others sideways (inverted: the reverse). Gates and sorters pass to at most one more such block (`instantTransfer`).
- `ItemBridge`: a linked one accepts from every side but the link's and sends along the link; an unlinked one
  accepts only from links (`checkAccept`) and gives to every side.
- `Unloader`: accepts nothing; takes its item, or any, from smelters and plastanium; gives to every side.
- `GenericCrafter`: accepts coal and sand, never silicon; `offload` and `dump` give silicon to any neighbour.
- Two exits are ruled out because coal or sand leaves for sure: an unset unloader beside a smelter facing an
  outlet, and a bridge or phase end facing an outlet when an inlet's own link chain ends at it.

**Assumptions of an impossibility result.**
1. The ports are blocks of the print (corrected P9), one item type is pushed into each inlet block, so coal and
   sand inlets are different blocks, and at least one other block moves silicon out. One inlet per item (P10, k <= 10).
2. Above 11/s the inlet block is a phase conveyor (P10): the sand inlet from k = 4 on.
3. Distributors (4 tiles) and mass drivers (9 tiles) are left out. With at most 6 tiles besides the smelters no
   mass driver fits, and a distributor fits only as inlet and outlet at once, where it hands its coal or sand out.
4. Exactly k smelters. No box excluded here has room for k + 1 smelters and the 4 tiles every print needs.
5. Power is granted to every consumer, so no result rests on node placement.
6. Only where the static list isn't empty: explore/sim2 decides (Float; supply 11/s, on a phase conveyor 30/s; warm-up up
   to 40000 ticks). P12 asks for every neighbour order, so one failing order is enough. Placement orders are sampled.
