# Separator and disassembler, Mindustry v160.9

From explore/facts/facts.json, FACTS.md and the game's source (`core/src/mindustry/`, tag v160.9). Where FACTS.md and facts.json differ (the
disassembler's weights, the junction's cost) facts.json is right.

| | separator | disassembler | where |
| --- | --- | --- | --- |
| size | 2x2 | 3x3 | content/Blocks.java:1233, 1251 |
| cost | copper 30, titanium 25 = 55 | plastanium 40, titanium 100, silicon 150, thorium 80 = 370 | same |
| in | slag 4/s (4.0000002 as a float) | slag 7.2/s, scrap 1 a craft (4/s) | same |
| craft | 35 ticks, 12/7 a second | 15 ticks, 4 a second | same |
| power | 66/s | 240/s | same |
| out, one item a craft | copper 5, lead 3, graphite 2, titanium 2 of 12 | sand 2, graphite 1, titanium 1, thorium 1 of 5 | same; the draw: world/blocks/production/Separator.java:138-156 |
| room for items | 10 | 20 | itemCapacity |
| room for slag | 40 | 72 | liquidCapacity |

How it runs (`Separator.java`):
- 89-99: it stops when all items in it but its inputs are `itemCapacity` or more **together**.
- 138-156: on a craft it draws one item by weight, with the game's random numbers from the place on the map.
- 158-162: the drawn item is offloaded to a neighbour or kept; it would be thrown away if there were `itemCapacity` of it already. That can't happen: the
  machine stops first (89-99).
- 165-167: every 5 ticks it dumps an item it holds, in the order of item ids, to the next neighbour that takes it.
- 176-178: it never dumps an input (scrap).
- 1/35 and 1/15 are 32-bit floats; a craft takes exactly 35 and 15 ticks (computed over 10^6 crafts).

What it can be connected to:
- An unloader (Unloader.java:121-122) takes any item that a machine holds, scrap too. One unloader gives 11/s, a machine makes 1.7 or 4, so one is enough for
  six separators or two disassemblers if all of them touch it.
- A conveyor (4/s) carries two separators or one disassembler exactly at full load; a titanium one (11/s) six and two.
- A sorter beside the machine passes an item on at once, so the machine can give straight through it: that is how the 4x2 works without unloader or belt.
- An outside conduit counts for up to 600 slag/s in the law (GenLiquids.most), so slag never needs a second inlet.
- Scrap comes over one inlet at 4/s (conveyor), 11/s (titanium conveyor, sorter) or 30/s (phase conveyor): GenLaw.carries. Three disassemblers need 12/s.
