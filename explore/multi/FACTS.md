# Facts: multi-press and silicon crucible (Mindustry v160.9)

All from `explore/facts/facts.json` (dumped from the game's jar) and the lines of the source it names.

| | multi-press | silicon crucible |
| --- | --- | --- |
| class | `GenericCrafter` | `AttributeCrafter` (floor heat, `AttributeCrafter.java`) |
| size, cost | 3x3, 275 (titanium 100, silicon 25, lead 100, graphite 50) | 3x3, 295 (titanium 120, metaglass 80, plastanium 35, silicon 60) |
| one craft | 3 coal and 3 water give 2 graphite in 30 ticks | 4 coal, 6 sand and 1 pyratite give 8 silicon in 90 ticks |
| a second | 6 coal, 6 water, 4 graphite | 8/3 coal, 4 sand, 2/3 pyratite, 16/3 silicon |
| holds | 20 of each item, 60 water; stops crafting at 19 graphite | 30 of each item; stops crafting at 23 silicon |
| power | 1.8 a tick (108/s) | 4 a tick (240/s) |
| with the game's floats | some crafts take 29 ticks, none 31 | some take 89 ticks, none 91 |
| on heat | no effect | speed 1 + min(1, 0.15 x sum of heat of its 9 tiles), so up to 2x |

- **Handing out.** Each product goes to a neighbour when the craft ends (`offload`), what is refused is kept, and one item goes out every
  5 ticks (`dumpTime`), for the multi-press up to two, for the crucible up to eight. (FACTS.md of explore/facts, "Product handout".)
- **Unloaders** (11/s) take every item from both: coal, graphite; sand, coal, pyratite, silicon.
- **Belts.** 4/s is what a plain conveyor may bring as an inlet, 11/s a titanium conveyor or any other distributor, 30/s a phase conveyor
  (`GenLaw.carries`). So one inlet that isn't a phase conveyor is enough for
  - coal: 1 5/6 multi-presses (11/6), or 4 1/8 crucibles (11 / (8/3));
  - sand: 2 3/4 crucibles (11/4). With phase conveyors (30/s): 5 multi-presses, 7 1/2 crucibles.
- **What the law adds.** Behind an outlet that isn't a belt stands a plain conveyor (`GenBlocks.drain`). A crucible fills that with 4.5/s at
  most, less than its 16/3. An outlet that has to carry more must be a titanium conveyor that points out, or there have to be two.
