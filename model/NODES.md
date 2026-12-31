# Large power nodes, and other ways to carry power inside a print

Rules read from the game's source, version 160.9. Paths are under `core/src/mindustry/`: Blocks = `content/Blocks.java`,
Node = `world/blocks/power/PowerNode.java`, Building = `entities/comp/BuildingComp.java`. The numbers agree with the jar
(`explore/facts/FACTS.md`, "Liquid Transport & Power Nodes").

## The blocks

| Block | Where | Size | Cost | Links | Range | Carries power inside a print by |
| --- | --- | ---: | --- | ---: | ---: | --- |
| power node | Blocks 2483 | 1x1 | copper 2, lead 6 = 8 | 10 | 6 | links and touch |
| large power node | Blocks 2491 | 2x2 | titanium 5, lead 10, silicon 3 = 18 | 15 | 15 | links and touch |
| surge tower | Blocks 2498 | 2x2 | titanium 7, lead 10, silicon 15, surge alloy 15 = 47 | 2 | 40 | links and touch |
| battery | Blocks 2510 | 1x1 | copper 5, lead 20 = 25 | - | - | touch; nodes can link to it |
| large battery | Blocks 2516 | 3x3 | titanium 20, lead 50, silicon 30 = 100 | - | - | touch; nodes can link to it |
| diode | Blocks 2506 | 1x1 | silicon 10, plastanium 5, metaglass 10 = 25 | - | - | nothing, see below |

## Links and range

- **Range** (Node 199-218 `overlaps`, 358-372 `linkValid`): a circle about the middle of the node, radius range x 8 units, must overlap
  the whole square of the other block. So it is measured from the middle of one to the nearest edge of the other, and must be less
  than the range: a small node reaches a block with 5 empty tiles between them, a large one with 13, a tower with 38.
- **Two nodes**: it is enough that one of them reaches the other (linkValid, second half of the condition). A large node 13 empty tiles from a small one links to it.
- **Places** (Node 85-91): a link is written down at both ends and takes a place at each end that is a node. A node that has all its
  places taken neither makes nor takes a link. The grid's link to the print takes one too. Smelters have no limit.
- A link named twice is taken away again (Node 65-84).
- Lasers aren't stopped by plastanium walls when a print is pasted: `insulated` (374-387) is only asked when a node picks its own links.

## Touching

- Building 1188-1206 `getPowerConnections`: two blocks that touch share power, except when both only use it. So a node of any size
  gives power to all it touches, and to nodes that touch it, without a link. Two smelters that touch don't share.
- All blocks joined by links or touch are one graph. So two nodes that link to the same smelter are joined through it, also when they are out of each other's range.
- **Battery**: makes and uses power (`Battery.java` 21-22), so it conducts by touch like a node, but has no laser. In a print it does
  nothing that a small node without links in its tile doesn't do, so the old law has a print of the same size for each one with batteries.
  (It costs 25 against 8.) The one difference, a link place, matters only with more than ten links to one battery. This is an argument, not a proof in Bend.
- **Large battery**: 3x3 holds a 2x2 square; it has less room left than a large node, and less reach.
- **Diode**: insulated (`PowerDiode.java` 22), so touch doesn't pass it. It only moves stored battery energy from its back to its front (56-82)
  and needs a battery on each side. Of no use in a print.
- Blocks with `conductivePower` (Blocks 1912 shielded wall, 2248 surge conveyor, 2264 surge router) conduct by touch as well. The wall is
  as the battery. The other two are Erekir transport, not in this law. Beam nodes (2667-2690) are Erekir.

## The law in Bend

`LargeNode.bend`. A design is a `Wide{bigs, design}`: a design of the old law, and a list of its large blocks (large node or surge tower, with links).
Each stands on four Node tiles of the design, which are its room. They carry no items, as the real one, so belts, order of
neighbours and area are those of the real print. Power is worked out anew (`power_of`) with the range, places and touch above;
small nodes work as in Blocks, and mixes are allowed. With no large block it is the old law, word for word (`works_none`, `none_works`).

## Must the ports have three tiles of their own?

No. `Blocks.ports_ok` only asks that each port stands on a port block and looks out of the box; two ports may share a tile. So
"node 4 + smelters 4k + ports 3" isn't proved, and the proof doesn't use it. It uses this: a smelter that works is fed
from a tile in the box that is neither a smelter nor a node, and touches it. Trying all boxes and places with that (in the checker) gives

| smelters needed | 1 | 2 | 3 | 4 | 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| least with a large node, as proved | 8 | 12 | 18 | 24 | 28 |
| true least of this condition (`explore/largenode/floor.py`, computed) | 10 | 14 | 20 | 24 | 28 |
| best print | 8 | 12 | 18 | 24 | 28 |

So a large node never beats these prints. Whether one can tie at 24 or 28 is left open; it doesn't matter for the laws.

## When does a large node win?

`explore/largenode/`, computed, not proved.

- **Places never decide it.** Per tile a small node has 10 links, a large one under 4. In a chain n small nodes serve 8n + 1 machines by links
  alone (10n - 1 if they touch), n large ones 13n + 1: 40 machines take 5 tiles or 12.
- **Range doesn't either** (`table.txt`: 1 to 40 machines of size 1, 2, 3 in 1, 2, 4 and 6 rows). In no row are large nodes ahead or even level on tiles.

  | small nodes that are enough | size 1 | size 2 | size 3 |
  | --- | --- | --- | --- |
  | 1 | to 10 machines | to 7; two rows or more to 11 | to 5; two rows to 10 |
  | 2 | to 20 | to 13; to 22 | to 9; to 18 |
  | 3 | to 30 | to 19; to 33 | to 13; to 26 |
  | 4 | to 40 | to 24; to 40 | to 17; to 34 |

  Large nodes for the same would need 4 tiles up to 18 to 22 machines and 8 or more above, whatever the shape.
- **Empty distance** (`gaps.txt`): n small nodes in a line join machines 6n + 5 tiles apart, n large ones 15n + 13. One large node spans 28, four small ones 29.
  So never fewer tiles. A **surge tower** spans 78 with four tiles, and wins from a gap of 30 tiles on; no print has such a gap.
- **Swap** (`exchange.py`): put four small nodes on the large node's own tiles. They touch the same and have 40 places for its 15 links. In all boxes up
  to 8x4, 7x5 and 7x6 they also reach every block in the box, so each print with a large node has a twin of the same size without.
- **Cost**: from three small nodes on (24) one large node (18) is cheaper. That can only matter between two prints with the same tiles and copies: a box with an idle
  2x2 square that needs three or more small nodes, so from about 23 smelters on.

## Six and more smelters

No silicon print is known that gets smaller with a large node, and none was found here. `boxes.txt` has every box under the best known prints for 6 to 10 smelters:

- *room*, *cert*: too small for the smelters, the node and a tile to feed each smelter; or under the limits of `explore/search-thin` (computed, resting on its assumption B).
- *twin*: the swap works everywhere, so it is the same question as with small nodes: 6x5, 8x4 (k = 6), 7x5, 6x6 (k = 7), 7x6 (k = 8, 9).
- *cross*, by hand: 17x2 with six, 22x2 with eight, 27x2 with ten. Each free column stands between two smelters, has two tiles and one outer face at each, and
  must take coal and sand and give silicon, so one of them comes or goes by a bridge. A bridge end that sends on feeds nobody beside it, so the
  other tile must feed both smelters with coal and sand, and so must itself be the end of a bridge. So each column needs a bridge that ends in it and
  can send only one; with as many bridges as columns, each column does both. Then all tiles are bridges, and
  silicon can only leave at an end that hands out everything it gets: coal and sand leave too, which the law calls a fault.
- *open*: 9x4 (7); 10x4, 8x5, 11x4 (8); 11x4, 9x5, 12x4, 8x6, 7x7 (9); 12x4, 8x6, 7x7, 10x5, 13x4, 9x6, 11x5, 14x4, 8x7, 28x2, 29x2 (10), and only for a large node near an
  edge with a block out of a small node's reach at the far end. The numbers of such places are in the file. With 9x4, 8x5, 9x5, 8x6, 7x7 and 8x7 that block can only be a phase conveyor, never a smelter.
- Larger prints: the 70 tile print for 12 has one node, the 96 and 120 tile ones for 16 and 19 have two, so a large node would add tiles. The module of 20 smelters has seven, more than the two to three it needs, so
  small ones save more than large ones could.
