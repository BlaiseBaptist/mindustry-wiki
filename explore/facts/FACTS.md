# Mindustry v160.9 Serpulo Facts

Source: `server-release.jar` (`v160.9`) and `github.com/Anuken/Mindustry` tag `v160.9` (`core/src/mindustry/`).
Tick rate: 60 ticks/second (`Time.delta = 1`). Recipe rates are exact fractions. **Transport rates are nominal: what the block's speed field gives by formula, not what it carries.**
Tested in the game (`model/DISTRIBUTION.md`): conveyor about 5/s, plan for 4; titanium and armored conveyor about 11/s; bridge conveyor 11.06/s;
phase conveyor 30/s; unloader 11/s. The law (`model/Blocks.bend`) allows 4/s on a conveyor inlet and 11/s on a titanium one. Use those, never the nominal rate.

## Production Blocks (Crafters)

All 19 buildable Serpulo crafters (`isOnPlanet(Planets.serpulo)`, excluding `sandboxOnly` `heat-source`).

| Block | Class | Size | Build Cost (Total) | Inputs / Craft | Outputs / Craft | Craft Time (ticks) | Crafts/s | Item Cap | Liquid Cap | Power/s |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| `graphite-press` | `GenericCrafter` | 2 | copper 75, lead 30 (105) | coal 2 | graphite 1 | 90 | `2/3` | 10 | 10 | `0/1` |
| `multi-press` | `GenericCrafter` | 3 | titanium 100, silicon 25, lead 100, graphite 50 (275) | coal 3, water 3 (`6/1`/s) | graphite 2 | 30 | `2/1` | 20 | 60 | `108/1` |
| `silicon-smelter` | `GenericCrafter` | 2 | copper 30, lead 25 (55) | coal 1, sand 2 | silicon 1 | 40 | `3/2` | 10 | 10 | `30/1` |
| `silicon-crucible` | `AttributeCrafter` | 3 | titanium 120, metaglass 80, plastanium 35, silicon 60 (295) | coal 4, sand 6, pyratite 1 | silicon 8 | 90 | `2/3` | 30 | 10 | `240/1` |
| `kiln` | `GenericCrafter` | 2 | copper 60, graphite 30, lead 30 (120) | lead 1, sand 1 | metaglass 1 | 30 | `2/1` | 10 | 10 | `36/1` |
| `plastanium-compressor` | `GenericCrafter` | 2 | silicon 80, lead 115, graphite 60, titanium 80 (335) | titanium 2, oil 15 (`15/1`/s) | plastanium 1 | 60 | `1/1` | 10 | 60 | `180/1` |
| `phase-weaver` | `GenericCrafter` | 2 | silicon 130, lead 120, thorium 75 (325) | thorium 4, sand 10 | phase-fabric 1 | 120 | `1/2` | 30 | 10 | `300/1` |
| `surge-smelter` | `GenericCrafter` | 3 | silicon 80, lead 80, thorium 70 (230) | copper 3, lead 4, titanium 2, silicon 3 | surge-alloy 1 | 75 | `4/5` | 20 | 10 | `240/1` |
| `cryofluid-mixer` | `GenericCrafter` | 2 | lead 65, silicon 40, titanium 60 (165) | titanium 1, water 24 (`12/1`/s) | cryofluid 24 (`12/1`/s) | 120 | `1/2` | 10 | 36 | `60/1` |
| `pyratite-mixer` | `GenericCrafter` | 2 | copper 50, lead 25 (75) | coal 1, lead 2, sand 2 | pyratite 1 | 80 | `3/4` | 10 | 10 | `12/1` |
| `blast-mixer` | `GenericCrafter` | 2 | lead 30, titanium 20 (50) | pyratite 1, spore-pod 1 | blast-compound 1 | 80 | `3/4` | 10 | 10 | `24/1` |
| `melter` | `GenericCrafter` | 1 | copper 30, lead 35, graphite 45 (110) | scrap 1 | slag 2 (`12/1`/s) | 10 | `6/1` | 10 | 10 | `60/1` |
| `separator` | `Separator` | 2 | copper 30, titanium 25 (55) | slag `7/3` (`4f/60f`/t, `20000001/5000000`/s) | random (see below) | 35 | `12/7` | 10 | 40 | `66/1` |
| `disassembler` | `Separator` | 3 | plastanium 40, titanium 100, silicon 150, thorium 80 (370) | scrap 1, slag `9/5` (`36/5`/s) | random (see below) | 15 | `4/1` | 20 | 72 | `240/1` |
| `spore-press` | `GenericCrafter` | 2 | lead 35, silicon 30 (65) | spore-pod 1 | oil 6 (`18/1`/s) | 20 | `3/1` | 10 | 60 | `42/1` |
| `pulverizer` | `GenericCrafter` | 1 | copper 30, lead 25 (55) | scrap 1 | sand 1 | 40 | `3/2` | 10 | 10 | `30/1` |
| `coal-centrifuge` | `GenericCrafter` | 2 | titanium 20, graphite 40, lead 30 (90) | oil 3 (`6/1`/s) | coal 1 | 30 | `2/1` | 10 | 60 | `42/1` |
| `incinerator` | `Incinerator` | 1 | graphite 5, lead 15 (20) | any item / incinerable liquid | none | — | — | 10 | 10 | `30/1` |
| `cultivator` | `AttributeCrafter` | 2 | copper 25, lead 25, silicon 10 (60) | water 30 (`18/1`/s) | spore-pod 1 | 100 | `3/5` | 10 | 80 | `20000001/250000` (`80f/60f`/t) |

Note on `float` precision in `Blocks.java`: `separator` uses `consumeLiquid(Liquids.slag, 4f / 60f)` (`0.06666667f`, so `4.0000002/s`), and `cultivator` uses `consumePower(80f / 60f)` (`1.3333334f`, so `80.000004/s`).

### Input Acceptance, Stop Thresholds, and Unloading

- **Input acceptance**: `GenericCrafter` and `Separator` accept each consumed item up to `getMaximumAccepted(item) = itemCapacity` (`GenericCrafter.java:364-366`, `BuildingComp.java:869-871`). `Incinerator` has `hasItems = false` and accepts any item or incinerable liquid whenever `heat > 0.5f && enabled` (`Incinerator.java:65-79`), destroying it immediately.
- **Output stop thresholds**:
  - `GenericCrafter` (`GenericCrafter.java:205-230`): stops consuming/crafting when `items.get(output.item) + output.amount > itemCapacity`. Thus `multi-press` (`output = 2`, `cap = 20`) stops at `19`, `silicon-crucible` (`output = 8`, `cap = 30`) stops at `23`, and all `output = 1` crafters stop at `itemCapacity`. For liquids (`ignoreLiquidFullness = false` on all Serpulo crafters), stops when all `outputLiquids` have `liquids.get(l) >= liquidCapacity - 0.001f`.
  - `Separator` and `Disassembler` (`Separator.java:89-99`): `total = items.total() - sum(consumed input items)`; stops when `total >= itemCapacity` (10 for `separator`, 20 for `disassembler`).
- **Unloader**: `unloadable = true` on all 19 crafters (`BuildingComp.java:727-729`). `Unloader` (`Unloader.java:121-122`) checks `other.canUnload() && other.items != null && other.items.has(item)`, so an unloader can extract **any stored item** (both inputs and outputs) from all crafters except `incinerator` (which stores no items).

### Product Handout (`offload`, `dump`, `dumpTime`)

- **`GenericCrafter`**:
  - On craft (`GenericCrafter.java:302-330`): calls `offload(output.item)` (`BuildingComp.java:1006-1020`), which scans `proximity` starting at `cdump` (incrementing `cdump` for each neighbor tried) and hands the item to the first neighbor where `other.acceptItem(self(), item) && canDump(other, item)`; if none accepts, stores it in self via `handleItem(self(), item)`.
  - Every tick (`GenericCrafter.java:332-348`): if `timer(timerDump, dumpTime / timeScale)` (`dumpTime = 5` ticks, `Block.java:445`), calls `dump(output.item)` (`BuildingComp.java:1077-1130`) up to `max(1, round(output.amount))` times. Outputs liquids every tick via `dumpLiquid(liquid, 2f, dir)` (`direction = -1`, all directions).
- **`Separator` / `Disassembler`**:
  - On craft (`Separator.java:158-162`): if `items.get(item) < itemCapacity`, calls `offload(item)`.
  - Every `dumpTime / timeScale` ticks (`Separator.java:165-167`), calls `dump()` (`todump == null`), which tries stored items in item ID order, skipping inputs via `canDump`: `!consumesItem(item)` (`Separator.java:176-178`).

### Attribute (Heat / Floor) Scaling (`AttributeCrafter.java`)

- `silicon-crucible`: `attribute = heat`, `baseEfficiency = 1`, `boostScale = 1`, `maxBoost = 1`, `minEfficiency = -1`, `outputScale = 0`, `scaleLiquidConsumption = false`. Each of its 9 tiles sums `floor.attributes.get(heat)`, giving speed multiplier `1 + min(1, attrsum)` (up to `2x`).
- `cultivator`: `attribute = spores`, `baseEfficiency = 1`, `boostScale = 0.2`, `maxBoost = 1`, `minEfficiency = -1`, `outputScale = 0`, `scaleLiquidConsumption = false`. Each of its 4 tiles sums `floor.attributes.get(spores)`, giving speed multiplier `1 + min(1, 0.2 * attrsum)` (up to `2x`).

### Random Output Weights (`Separator.java:138-156`)

- **`separator`** (total weight = `12`, craftTime = `35` ticks, `12/7` crafts/s):
  - `copper`: weight `5`, probability `5/12`, expected rate `5/7`/s
  - `lead`: weight `3`, probability `1/4`, expected rate `3/7`/s
  - `graphite`: weight `2`, probability `1/6`, expected rate `2/7`/s
  - `titanium`: weight `2`, probability `1/6`, expected rate `2/7`/s
- **`disassembler`** (total weight = `10`, craftTime = `15` ticks, `4/1` crafts/s):
  - `sand`: weight `4`, probability `2/5`, expected rate `8/5`/s
  - `graphite`: weight `2`, probability `1/5`, expected rate `4/5`/s
  - `titanium`: weight `2`, probability `1/5`, expected rate `4/5`/s
  - `thorium`: weight `2`, probability `1/5`, expected rate `4/5`/s

---

## Transport Blocks

### Item Transport

| Block | Size | Build Cost (Total) | Range | Cap | Nominal Rate (/s) | Notes & Source |
| --- | ---: | --- | --- | ---: | ---: | --- |
| `conveyor` | 1 | copper 1 (1) | — | 3 | `21/4` | `speed = 7/200`/t (`0.035f`), spacing `0.4` (`Conveyor.java:32`) |
| `titanium-conveyor` | 1 | copper 1, lead 1, titanium 1 (3) | — | 3 | `2403/200` | `speed = 801/10000`/t (`0.0801f`), `displayedSpeed = 11` |
| `armored-conveyor` | 1 | plastanium 1, thorium 1, metaglass 1 (3) | — | 3 | `2403/200` | `speed = 801/10000`/t (`0.0801f`), side-accepts conveyors only |
| `plastanium-conveyor` | 1 | plastanium 1, silicon 1, graphite 1 (3) | — | 10 | `20000001/1000000` | `speed = 4f/60f` (`20/1`/s exact), `unloadable = true` (`StackConveyor.java:38,52`) |
| `junction` | 1 | copper 2 (2) | — | 6/dir | `60/1`/dir | `26` ticks transit, `displayedSpeed = 13` (`Junction.java:13-15`) |
| `bridge-conveyor` | 1 | lead 6, copper 6 (12) | 4 | 10 + 14 | `15/1` | 1 item per 4 ticks after 74-tick buffer (`BufferedItemBridge.java:12-14`) |
| `phase-conveyor` | 1 | phase-fabric 5, silicon 7, lead 10, graphite 10 (32) | 12 | 10 | `30/1` | `transportTime = 2` ticks, `18/1` power/s (`ItemBridge.java:27,53`) |
| `sorter` | 1 | lead 2, copper 2 (4) | — | 0 | instant | Pass-through (`Sorter.java`), max 2 consecutive |
| `inverted-sorter` | 1 | lead 2, copper 2 (4) | — | 0 | instant | Pass-through (`Sorter.java`), max 2 consecutive |
| `overflow-gate` | 1 | lead 2, copper 4 (6) | — | 0 | instant | Pass-through (`OverflowGate.java`), max 2 consecutive |
| `underflow-gate` | 1 | lead 2, copper 4 (6) | — | 0 | instant | Pass-through (`OverflowGate.java`), max 2 consecutive |
| `router` | 1 | copper 3 (3) | — | 1 | `60/1` (non-chain) | `speed = 8` ticks to another router/sorter/gate (`Router.java`) |
| `distributor` | 2 | lead 4, copper 4 (8) | — | 1 | `60/1` (non-chain) | Same as `router` (`Router.java`) |
| `unloader` | 1 | titanium 25, silicon 30 (55) | — | 0 | `120000000/10909091` | `speed = 60f/11f` ticks (`11/1`/s exact) (`Unloader.java:104`) |
| `mass-driver` | 3 | lead 125, titanium 125, thorium 50, silicon 75 (375) | 55 tiles | 120 | reload 200t | `105/1` power/s, `bulletSpeed = 5.5`/t, `minDistribute = 10` (`MassDriver.java:27-34`) |

### Liquid Transport & Power Nodes

| Block | Size | Build Cost (Total) | Range | Liquid Cap | Pressure / Max Nodes | Notes |
| --- | ---: | --- | --- | ---: | ---: | --- |
| `conduit` | 1 | metaglass 1 (1) | — | 20 | `1.0` | Flow by `moveLiquid` (`Conduit.java`, `leaks = true`) |
| `pulse-conduit` | 1 | titanium 2, metaglass 1 (3) | — | 40 | `1.025` | `leaks = true` |
| `plated-conduit` | 1 | thorium 2, metaglass 1, plastanium 1 (4) | — | 50 | `1.025` | `ArmoredConduit`, `leaks = false` |
| `liquid-router` | 1 | graphite 4, metaglass 2 (6) | — | 120 | `1.0` | `LiquidRouter` |
| `liquid-container` | 2 | titanium 10, metaglass 15 (25) | — | 700 | `1.0` | `LiquidRouter` |
| `liquid-tank` | 3 | titanium 30, metaglass 40 (70) | — | 1800 | `1.0` | `LiquidRouter` |
| `liquid-junction` | 1 | graphite 4, metaglass 8 (12) | — | 10 | `1.0` | `LiquidJunction` |
| `bridge-conduit` | 1 | graphite 4, metaglass 8 (12) | 4 | 100 | — | `LiquidBridge` (`transportTime = 2`) |
| `phase-conduit` | 1 | phase-fabric 5, silicon 7, metaglass 20, graphite 10 (42) | 12 | 100 | — | `LiquidBridge` (`18/1` power/s) |
| `power-node` | 1 | copper 2, lead 6 (8) | 6 tiles | — | 10 nodes | `PowerNode.java:33-34` |
| `power-node-large` | 2 | titanium 5, lead 10, silicon 3 (18) | 15 tiles | — | 15 nodes | `PowerNode.java:33-34` |
| `surge-tower` | 2 | titanium 7, lead 10, silicon 15, surge-alloy 15 (47) | 40 tiles | — | 2 nodes | `PowerNode.java:33-34` |

---

## Generators & Overdrive

### Generators

| Block | Class | Size | Build Cost (Total) | Power Out (/s) | Power In (/s) | Consumes | Item Dur (t) | Notes |
| --- | --- | ---: | --- | ---: | ---: | --- | ---: | --- |
| `combustion-generator` | `ConsumeGenerator` | 1 | copper 25, lead 15 (40) | `60/1` (base) | `0/1` | flammable item (`minFlamm = 0.2`) | 120 | Scales by fuel flammability (coal 1.0, spore-pod 1.15, blast 0.4, pyratite 1.4) |
| `thermal-generator` | `ThermalGenerator` | 2 | copper 40, graphite 35, lead 50, silicon 35, metaglass 40 (200) | `108/1` (per 1.0 heat) | `0/1` | floor `heat` attribute | — | 4 tiles sum `heat` (`ThermalGenerator.java:81`) |
| `steam-generator` | `ConsumeGenerator` | 2 | copper 35, graphite 25, lead 40, silicon 30 (130) | `330/1` (base) | `0/1` | flammable item + water `6/1`/s | 90 | Scales by fuel flammability (`ConsumeGenerator.java`) |
| `differential-generator` | `ConsumeGenerator` | 3 | copper 70, titanium 50, lead 100, silicon 65, metaglass 50 (335) | `1080/1` | `0/1` | pyratite 1 + cryofluid `6/1`/s | 220 | `pyratite` rate `3/11`/s |
| `rtg-generator` | `ConsumeGenerator` | 2 | lead 100, silicon 75, phase-fabric 25, plastanium 75, thorium 50 (325) | `270/1` (base) | `0/1` | radioactive item (`minRad = 0.2`) | 840 | Scales by fuel radioactivity (thorium 1.0, phase-fabric 0.6) |
| `solar-panel` | `SolarGenerator` | 1 | lead 10, silicon 8 (18) | `36/5` | `0/1` | none | — | `0.12`/t |
| `solar-panel-large` | `SolarGenerator` | 3 | lead 60, silicon 70, phase-fabric 15 (145) | `96/1` | `0/1` | none | — | `1.6`/t |
| `thorium-reactor` | `NuclearReactor` | 3 | lead 300, silicon 200, graphite 150, thorium 150, metaglass 50 (850) | `900/1` | `0/1` | thorium 1 (`1/6`/s) + cryofluid `12/5`/s | 360 | `heating = 0.005`/t, `coolantPower = 0.125` (`NuclearReactor.java:127-131`) |
| `impact-reactor` | `ImpactReactor` | 4 | lead 500, silicon 300, graphite 400, thorium 100, surge-alloy 250, metaglass 250 (1800) | `7800/1` | `1500/1` | blast-compound 1 (`3/7`/s) + cryofluid `15/1`/s | 140 | `warmupSpeed = 0.001`/t (`ImpactReactor.java:89`) |

### Overdrive Projector & Dome (`OverdriveProjector.java`)

| Block | Size | Build Cost (Total) | Range (tiles) | Speed Boost | Power/s | Use Time (t) | Boost Items (/s) |
| --- | ---: | --- | ---: | ---: | ---: | ---: | --- |
| `overdrive-projector` | 2 | lead 100, titanium 75, silicon 75, plastanium 30 (280) | `10` (+`2.5` phase) | `1.5x` (+`0.75x` phase = `2.25x`) | `210/1` | 400 | `phase-fabric` `3/20`/s (optional) |
| `overdrive-dome` | 3 | lead 200, titanium 130, silicon 130, plastanium 80, surge-alloy 120 (660) | `25` | `2.5x` (`hasBoost = false`) | `600/1` | 300 | `phase-fabric` `1/5`/s + `silicon` `1/5`/s (required) |

---

## Comparison with `model/BLOCKS.md` and `calc/data.json`

1. **`calc/data.json` (`/home/blaise/mindustry-wiki/build/site/calc/data.json`)**:
   - All Serpulo crafters, generators, and overdrive blocks present in `calc/data.json` match `facts.json` on `size`, `req` (build cost), `power` (including `cultivator` `80.000004` and `separator` slag `4.0000002`), `craftSeconds`, `liquidCapacity`, `inputs`, `outputs`, `overdrive.mult`, `overdrive.range`, `overdrive.power`, and `overdrive.fuel`.
   - `calc/data.json` omits `incinerator` and 14 transport blocks not used by its planner (`plastanium-conveyor`, `armored-conveyor`, `junction`, `router`, `distributor`, `mass-driver`, `conduit`, `plated-conduit`, `liquid-container`, `liquid-tank`, `liquid-junction`, `phase-conduit`, `power-node-large`, `surge-tower`).
   - `calc/data.json` reports `overdrive.effective` as `1 + (mult - 1) * 60/61` (`1.4918032786885247`, `2.2295081967213113`, `2.4754098360655736`), whereas `OverdriveProjector.java:108-112` fires every `reload = 60` ticks and applies boost for `reload + 1 = 61` ticks.
   - `calc/data.json` scales generator `outputs.power` by fuel flammability/radioactivity for `combustion-generator`, `steam-generator`, and `rtg-generator`.
2. **`model/BLOCKS.md`**:
   - All numbers in `model/BLOCKS.md` for its 13 modelled blocks (`silicon-smelter`, `conveyor`, `titanium-conveyor`, `armored-conveyor`, `plastanium-conveyor`, `junction`, `bridge-conveyor`, `phase-conveyor`, `sorter`, `inverted-sorter`, `overflow-gate`, `underflow-gate`, `router`, `distributor`, `unloader`, `mass-driver`, `power-node`) match `facts.json` (including `mass-driver` cost `375` and `reload = 200` ticks, and `unloader` `60f/11f`).
   - `model/BLOCKS.md` omits the remaining 18 crafters, all liquid transport, `power-node-large`, `surge-tower`, all 9 generators, and both overdrive blocks.
