# Four smelters in 11x2: every design that feeds them all lets coal or sand out

    cargo build --release
    target/release/columns A s     # smelters at x = 0,3,5,8; B: 0,3,5,9; C: 0,3,6,9. Half a minute to a minute each
    target/release/columns A w     # the same, with the kinds of the blocks on a shortest walk out

These are the ten drawings of SharedSize.left_22 up to mirror images and turns. The program goes through every block, setting and
link on the six free tiles (one at least is a node or empty), and every use of the open sides: nothing, coal in, sand in, out; any number
of inlets for one item. A step is that of model/Chain.bend: no states, no ticks, no tile order. Kept is what gives each smelter a walk
for coal, for sand and for its silicon. Not in the program: distributors (two routers side by side do at least as much) and links by way of a
bridge outside.

| drawing | kept | walk from an inlet | unloader on an outlet | unloader, then a walk | none |
| --- | --- | --- | --- | --- | --- |
| A | 28,992 | 19,264 | 7,040 | 2,688 | 0 |
| B | 6,104 | 6,104 | 0 | 0 | 0 |
| C | 410,048 | 2,176 | 407,872 | 0 | 0 |

So in each of them coal or sand can walk to an outlet. The walk starts at an inlet, or at an unloader that lets the item and touches a
smelter (it draws the item out of the smelter). Walks from an inlet are, at the shortest, bridges and routers in a row: maybe a router, gate,
plastanium conveyor or bridge end at the inlet, then linked bridges, then an end without a link that stands on the outlet or hands to one
router or gate that does. The search of explore/shared left the unloaders out by assumption: they are Flow.Leaking (NoLeak).

This table is computed. What is proved about designs is in model/LastColumns.bend; SEAM.md has the statement and what is open.
