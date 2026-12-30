# The kiln

Mindustry v160.9 (as `model/BLOCKS.md`). Paths are below `core/src/mindustry/`. The same numbers are in `explore/facts/facts.json`.

| Fact | Value | Source |
| --- | --- | --- |
| Recipe | 1 lead + 1 sand -> 1 metaglass in 30 ticks: 2 of each a second | `content/Blocks.java:1105-1118` |
| Size, cost | 2x2, copper 60 + graphite 30 + lead 30 = 120 | same |
| Power | 0.60 a tick, 36 a second | same |
| Holds | 10 lead, 10 sand; stops when it holds 10 metaglass | `world/Block.java:77`, `world/blocks/production/GenericCrafter.java:205-210`, `:368` |
| Takes | only lead and sand, below 10 of that item | `entities/comp/BuildingComp.java:869-871` |
| Hands out | each item when it is made; every 5 ticks one more of those that wait | `GenericCrafter.java:308-327`, `:336-340`, `world/Block.java:445` |
| Item order | lead 1, metaglass 2, sand 4: the product stands between the inputs | `content/Items.java:16-35` |

## Unloaders

`unloadable` is true for every block unless it says otherwise (`world/Block.java:108`), so an unloader can take lead, sand and metaglass out of a kiln and put lead and sand into one. It moves 11 items a second (`world/blocks/storage/Unloader.java`, `speed` in `content/Blocks.java`). An unset one goes through the items in the game's order, so it starts at lead; for silicon it starts at sand. Beside kilns it should therefore be set to metaglass or have only metaglass to take.

## Belts

The nominal speeds are higher than what belts carry. Tested in the game (`model/DISTRIBUTION.md`):

| Block | Items a second | Kilns that one belt of one item feeds |
| --- | ---: | ---: |
| conveyor | 4 | 2 |
| titanium or armored conveyor, unloader | 11 | 5 |
| phase conveyor | 30 | 15 |

A silicon smelter needs 3 sand a second and a kiln 2, so a plain conveyor feeds two kilns but only one smelter.

## Power nodes

| Node | Size | Cost | Links | Range in tiles | Source |
| --- | ---: | ---: | ---: | ---: | --- |
| small | 1 | 8 | 10 | 6 | `content/Blocks.java:2483-2489` |
| large | 2 | 18 | 15 | 15 | `content/Blocks.java:2491-2496` |

A print of kilns needs a node of its own. For 1 to 5 kilns in the least boxes one small node reaches everything and there is no room for a large one, so the large node can't help there.

## How long a craft takes

`progress` is a float and grows by `1f / 30f`, which is a little more than 1/30. The kiln goes through a fixed cycle of 279,620 crafts: 279,617 take 30 ticks and 3 take 29 (`orbit.py`). So a kiln is a little *faster* than 2 a second. The silicon smelter is the other way round (1 of 69,905 crafts takes a tick more).

Two things follow:

- With exactly 2 lead and 2 sand a second a kiln has to wait a tick now and then, in any print. Waiting is no fault of the print; missing metaglass is.
- A law that asks for 30 ticks of work per craft can't be met at exactly that supply. So the claim for kilns is about metaglass delivered, under both timings.
