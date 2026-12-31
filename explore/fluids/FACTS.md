# The machines with a liquid in or out

Mindustry v160.9, Serpulo. Line numbers are below `core/src/mindustry/` of tag v160.9; "Blocks" is `content/Blocks.java`, "Crafter"
`world/blocks/production/GenericCrafter.java`. How liquids move, and what each pipe costs and holds, is in [model/LIQUIDS.md](../../model/LIQUIDS.md).
Everything here agrees with `explore/facts/facts.json`.

| | cryofluid mixer | melter | spore press | cultivator | coal centrifuge |
| --- | --- | --- | --- | --- | --- |
| Blocks | 1170 | 1220 | 1271 | 2952 | 1313 |
| size | 2x2 | 1x1 | 2x2 | 2x2 | 2x2 |
| cost | lead 65, silicon 40, titanium 60 = 165 | copper 30, lead 35, graphite 45 = 110 | lead 35, silicon 30 = 65 | copper 25, lead 25, silicon 10 = 60 | titanium 20, graphite 40, lead 30 = 90 |
| craft | 120 ticks | 10 ticks | 20 ticks | 100 ticks | 30 ticks |
| item in | 1 titanium, 0.5/s | 1 scrap, 6/s | 1 spore pod, 3/s | - | - |
| liquid in | water 12/s | - | - | water 18/s | oil 6/s |
| item out | - | - | - | 1 spore pod, 0.6/s | 1 coal, 2/s |
| liquid out | cryofluid 12/s | slag 12/s | oil 18/s | - | - |
| power a second | 60 | 60 | 42 | 80 | 42 |
| holds of each item | 10 | 10 | 10 | 10 | 10 |
| holds of each liquid | 36 | 10 | 60 | 80 | 60 |

- All five are GenericCrafters; the cultivator is an AttributeCrafter: on spore moss it is faster, up to 3 times (`baseEfficiency` 1, AttributeCrafter 15;
  `maxBoost` 2, Blocks 2977). All numbers here are for bare ground, which is also the least it does.
- The centrifuge has no `liquidCapacity` of its own; it gets its 60 from the consumer (Block 1428).
- **Liquid out**: it makes a bit in every tick of a craft, as much as still fits (Crafter 244), and gives it to its neighbors every tick (Crafter 345). When it is
  full it stops, and uses no items (Crafter 214). It never takes back the liquid it makes.
- **Item out**: a craft ends only with room for the item (Crafter 206), and one item goes out at most every 5 ticks: 12/s (Crafter 336, Block `dumpTime`).
- **Item in**: it takes items until it holds 10 (Crafter 368).

## Unloaders

An unloader takes every item that a machine holds, what goes in as well as what comes out (Building 727, Unloader 125), at most 11/s. Never a liquid.

| machine | an unloader can take | and give to |
| --- | --- | --- |
| cryofluid mixer | titanium | another mixer |
| melter | scrap | another melter |
| spore press | spore pods | another press |
| cultivator | spore pods | a belt, or a spore press |
| coal centrifuge | coal | a belt, or whatever takes coal |

Between two machines of a kind it levels them out, so it brings the second one its items. It costs 55; a router 3, a bridge conveyor 12.

## How many machines one line serves

Rates as tested: conveyor 4/s, titanium conveyor, bridge, router and unloader 11/s, phase conveyor 30/s.

| | conveyor | 11/s | phase conveyor |
| --- | ---: | ---: | ---: |
| cryofluid mixer (titanium 0.5/s) | 8 | 22 | 60 |
| melter (scrap 6/s) | 0 | 1 | 5 |
| spore press (spores 3/s) | 1 | 3 | 10 |
| cultivator (spores 0.6/s, out) | 6 | 18 | 50 |
| coal centrifuge (coal 2/s, out) | 2 | 5 | 15 |

A phase conveyor takes 30/s only from a phase conveyor; from a belt it is as slow as the belt. An outlet belt counts from its last tile on.
