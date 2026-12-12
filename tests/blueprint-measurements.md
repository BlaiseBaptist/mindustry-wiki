# Blueprint layout measurements

Mindustry v160.8, baseline generator at `2f32bd8`. Size and build cost are
**per schematic copy**. Area is the full bounding rectangle, including empty
tiles. Build cost is the sum of the game's construction requirements across
all blocks, without weighting rarer materials more heavily. The measurement
script also writes the per-material and per-block breakdown.

| Calculator case | Copies | Size (tiles) | Area | Blocks | Build items |
| --- | ---: | --- | ---: | ---: | ---: |
| silicon | 1 | 7×6 → 4×2 | 42 → 8 | 14 → 5 | 193 → 66 |
| silicon-row | 1 | 12×9 → 12×9 | 108 → 108 | 30 → 28 | 677 → 603 |
| graphite | 1 | 6×5 → 4×2 | 30 → 8 | 10 → 3 | 199 → 107 |
| multi-press | 1 | 7×6 → 5×3 | 42 → 15 | 12 → 5 | 380 → 290 |
| plastanium | 1 | 12×23 → 11×23 | 276 → 253 | 69 → 62 | 1178 → 1110 |
| surge | 1 | 9×16 → 9×16 | 144 → 144 | 33 → 31 | 656 → 636 |
| surge-external | 1 | 8×9 → 5×3 | 72 → 15 | 18 → 7 | 416 → 243 |
| surge-high | 2 | 14×20 → 14×20 | 280 → 280 | 66 → 63 | 2018 → 1876 |
| cryofluid | 1 | 6×5 → 3×3 | 30 → 9 | 11 → 6 | 240 → 183 |
| zenith-quasar | 4 | 21×41 → 21×41 | 861 → 861 | 124 → 120 | 7934 → 7811 |
| dagger4 | 2 | 7×13 → 6×13 | 91 → 78 | 23 → 21 | 521 → 501 |
| fortress2 | 2 | 16×29 → 16×29 | 464 → 464 | 79 → 76 | 4439 → 4295 |
| flare-silicon | 1 | 13×15 → 13×15 | 195 → 195 | 36 → 34 | 640 → 624 |
| oil-plastanium | 1 | 14×29 → 14×29 | 406 → 406 | 90 → 85 | 1450 → 1410 |
| three-overshoot | 1 | 17×28 → 16×28 | 476 → 448 | 65 → 63 | 1627 → 1527 |
| erekir-silicon | 1 | 8×6 → 5×3 | 48 → 15 | 17 → 5 | 214 → 165 |
| erekir-silicon-cap | 1 | 11×6 → 10×6 | 66 → 60 | 26 → 24 | 409 → 401 |
| erekir-oxide | 2 | 17×14 → 17×14 | 238 → 238 | 113 → 112 | 2578 → 2535 |
| erekir-electrolyzer | 1 | 4×5 → 4×5 | 20 → 20 | 5 → 5 | 314 → 314 |
| erekir-mixed | 2 | 21×28 → 21×28 | 588 → 588 | 150 → 150 | 2768 → 2700 |
| erekir-locus | 1 | 10×14 → 9×14 | 140 → 126 | 41 → 40 | 1069 → 1052 |
| erekir-precept | 1 | 15×17 → 14×17 | 255 → 238 | 58 → 57 | 2207 → 2186 |
| erekir-deep-ship | 1 | 15×16 → 14×16 | 240 → 224 | 56 → 55 | 2456 → 2435 |
| erekir-hydrogen-oxide | 1 | 14×16 → 15×14 | 224 → 210 | 78 → 53 | 1519 → 1418 |
| erekir-silicon-locus | 1 | 16×14 → 16×14 | 224 → 224 | 51 → 50 | 1154 → 1139 |
| erekir-locus-cleroi | 1 | 15×21 → 15×21 | 315 → 315 | 87 → 87 | 2534 → 2506 |
| erekir-cleroi-locus | 1 | 15×21 → 15×21 | 315 → 315 | 87 → 87 | 2534 → 2506 |

The largest reductions are for single machines: separate inputs don't need a
mixed bus, gates, or a return outlet. Larger factories still share transport
where they need it, but can skip leading rows with no item traffic, reuse a
collection bridge as its outlet, use cheaper inlet belts or straight ducts,
and share more power nodes. None of the measured cases changed its copy or
crafter count.

## Reproduce

Generate the wiki data with `MINDUSTRY_VERSION=v160.8 ./build.sh`, then run
the calculator measurements and headless checks from the repository root
using the same game data for both revisions:

```sh
npm test
node tests/measure-blueprints.mjs build/blueprint-before 2f32bd8
node tests/measure-blueprints.mjs build/blueprint-after fe5a8c8
mkdir -p build/classes
javac -cp vendor/server-release.jar -d build/classes dumper/Sim.java dumper/TransportCheck.java
for dir in build/blueprint-before build/blueprint-after; do
  for f in "$dir"/*.b64; do
    base=${f%.b64}
    echo "$base"
    java --enable-native-access=ALL-UNNAMED -Dfeed=1.0 -Dverify=true \
      -cp build/classes:vendor/server-release.jar Sim "$f" "$base.json" \
      "$(cat "$base.seconds")" || exit 1
  done
done
java --enable-native-access=ALL-UNNAMED -cp build/classes:vendor/server-release.jar TransportCheck
```

`Sim` uses the labeled inlet rates, warms up for the first half of each run
and then checks every product against its labeled rate. It also checks for
misrouted items or liquids, disconnected power, and Erekir block compatibility.
`TransportCheck` measured 5 items/s for copper belts, 11.25 for titanium and
15 for both regular and armored ducts.

## Follow-up: inlets, overdrive, extractors and tiled exports

Comparison against `fe5a8c8` (the optimized layouts above), on v160.8. Costs
and blocks in the table are **per copy**; multiply by the indicated copy count
to compare the cost of the complete request. “Blocked” means the old
calculator did not auto-wire that request. The “before” overdrive layouts
did not include a projector or dome, and the old extractor layouts used
an external water inlet instead.

| Case | Copies | Size (tiles) | Area | Blocks | Build items |
| --- | ---: | --- | ---: | ---: | ---: |
| multi-inlet-silicon | 2 → 1 | 12×9 → 23×4 | 108 → 92 | 31 → 35 | 699 → 488 |
| multi-inlet-erekir-silicon | 2 → 1 | 10×6 → 11×5 | 60 → 55 | 24 → 15 | 401 → 495 |
| multi-inlet-water | 2 → 1 | 12×9 → 24×9 | 108 → 216 | 42 → 81 | 709 → 1376 |
| multi-inlet-shared | 1 → 1 | 9×18 → 9×18 | 162 → 162 | 35 → 31 | 1253 → 961 |
| overdrive-projector | 1 → 1 | 8×9 → 7×2 | 72 → 14 | 19 → 6 | 288 → 348 |
| overdrive-phase | 1 → 1 | 12×9 → 7×3 | 108 → 21 | 28 → 7 | 601 → 349 |
| overdrive-dome | 1 → 1 | 12×9 → 10×9 | 108 → 90 | 31 → 24 | 699 → 1141 |
| extractor-water | blocked → 1 | blocked → 3×2 | blocked → 6 | blocked → 3 | blocked → 131 |
| extractor-cryofluid | 1 → 1 | 3×3 → 9×10 | 9 → 90 | 6 → 20 | 183 → 510 |
| extractor-overdrive | 1 → 1 | 16×6 → 9×10 | 96 → 90 | 52 → 23 | 737 → 1172 |
| erekir-locus-electrolysis | 1 → 1 | 9×14 → 10×23 | 126 → 230 | 40 → 85 | 1052 → 1517 |
| erekir-avert-electrolysis | 1 → 1 | 9×13 → 10×22 | 117 → 220 | 38 → 83 | 1301 → 1766 |
| erekir-cleroi-electrolysis | 1 → 1 | 9×14 → 10×23 | 126 → 230 | 40 → 85 | 1357 → 1822 |
| erekir-hydrogen-locus | blocked → 1 | blocked → 11×32 | blocked → 352 | blocked → 122 | blocked → 1914 |
| erekir-gases-locus | blocked → 1 | blocked → 11×32 | blocked → 352 | blocked → 122 | blocked → 1914 |
| erekir-dual-electrolysis | 1 → 1 | 15×21 → 14×30 | 315 → 420 | 87 → 133 | 2506 → 2950 |

- The 12/s Serpulo silicon request now costs 488 build items total rather than
  1,398 across two copies. The 10/s Erekir silicon request costs 495 rather
  than 802. Direct feeds and separate outputs avoid merging those rates back
  into a single narrow bus. At lower rates the shared feed remains available.
- The water-heavy cultivator layout feeds 234 and 54 water units/s through
  separate networks. The silicon-crucible chain uses separate sand inlets for
  the two stages, replacing the phase bus with regular bridges.
- A projector adds 210 power/s and a dome adds 600 power/s to the factory's
  wired grid budget. The plain projector needs no items; phase mode consumes
  phase fabric; the dome consumes both phase fabric and silicon. Fuel
  instructions allow a 10% delivery margin so the projector can buffer fuel.
- Each Water Extractor is sized at 6.6 water/s and 90 power/s on ordinary solid
  ground, before overdrive. Two supply a 12/s cryofluid mixer with no external
  water connection. Unused pumping capacity can back up; it isn't a reduced
  floor-efficiency assumption.

### Tiled exports

| Setup | Copies in one schematic | Size | Full request |
| --- | ---: | --- | --- |
| surge-high | 2 | 14×40 | 4 surge alloy/s |
| dagger4 | 2 | 6×26 | 4 Daggers/min |
| dagger8 | 3 | 6×39 | 8 Daggers/min |
| dagger12 | 4 | 6×52 | 12 Daggers/min |
| erekir-mixed | 2 | 42×28 | 3 silicon/s + 3 oxide/s |
| Phase projector sharing fixture | 4 | 7×12 | 13.5 silicon/s nominal |

The combined export tiles those copies flush and joins their power grids. The
schematic description numbers the aligned inputs and outputs and gives their
tile coordinates. Supply the marked feeds; the export doesn't merge separate
resources onto a single external belt or conduit. A redundant projector and
its fuel inlets are removed when another projector covers all the affected
buildings. A combined export is withheld if the footprint cannot fit, a seam
blocks a port or unit exit, adjacent production tiles could exchange material,
or the grid cannot be safely joined. For example, the four Zenith/Quasar
copies don't fit in a flush equal-orientation arrangement under the 64-tile
schematic limit.

### Erekir hydrogen review

- The Electrolyzer's hydrogen and ozone ports are separate, with a drain for
  the unwanted gas when only one is requested. Oxidation consumes ozone and
  vents hydrogen; Erekir uses reinforced liquid logistics and beam power.
- Locus, Avert, and Cleroi refabricators can use a hydrogen inlet when marked
  as supplied. Otherwise the calculator can wire the Electrolyzer directly,
  with ozone routed separately. The Locus/Avert/Cleroi standalone cases and
  two simultaneous refabricator lanes are in the game fixtures.
- Exporting the gases as well as making Locus uses separate electrolyzers and
  independent water feeds, so the internal consumer cannot divert the export
  bank's supply. The export bank delivered 6 hydrogen/s and 4 ozone/s in
  game, alongside 1.2 Locus/min, with a distinct drain for the internal
  bank's ozone. The tiled Erekir mixed case also checks four electrolyzers,
  each with a hydrogen outlet.
- In v160.8, the Phase Synthesizer uses **ozone**, not hydrogen. The other
  hydrogen-consuming blocks in the data are the Reinforced Pump, Advanced
  Cliff Crusher, Advanced Plasma Bore, and Eruption Drill. Those need
  map-specific pumps, walls, or ore and are not standalone factory exports.
  Water Extractors are Serpulo-only; these Erekir factories label a water feed.

### Wiring sweep and remaining limits

`tests/sweep-blueprints.mjs` tries every available single target and recipe
override on Serpulo, Erekir and Any, including a four-machine nominal rate for
crafts and units. On v160.8, 395 of 723 scenarios generate wired schematics.
The remaining 328 require map-specific extraction/import, standalone power
generation, directional heat, or separate block/unit payload delivery. The
sweep writes each recipe, calculator hash and reason to JSON. `CHECK=1` fails
on any additional wiring failure. This isn't an exhaustive search of
arbitrary combinations of products, rates or modifiers.

The calculator no longer offers a loose bundle as a factory. Unsupported
designs show what the planner cannot wire and have no schematic download.
Multi-product combinations can still be beyond automatic routing: for
example, exporting hydrogen while consuming it and also routing ozone to an
internal consumer requires another independent byproduct circuit. Some
factories still need multiple individually wired copies.

### Follow-up checks

```sh
npm test
node tests/measure-blueprints.mjs build/followup-before fe5a8c8
node tests/measure-blueprints.mjs build/followup-after
CHECK=1 node tests/sweep-blueprints.mjs build/blueprint-sweep.json
```

Run the headless loop above against `build/followup-after`. The measurement
script also writes fixtures for the combined layouts and a fixed four-copy
phase sharing check. `Sim` checks each outlet and the minimum overdrive
uptime across all marked buildings in the sample window, with the same 2%
shortfall tolerance used for product rates.

Verified locally: 37 Node tests passed, the wiki built, and 55 headless
checks passed, including five combined exports and the phase-sharing fixture.

### Edge-case review

The v160.8 recipe sweep is unchanged from `006d5a7`: **395 wired / 328
blocked out of 723**, with no cases changing status. The blocked cases were
167 terrain-dependent extraction or imports, 68 directional heat, 48
payload logistics, and 45 standalone generator/grid designs. Those
subsystems were not changed.

The supplemental calculator fixtures went from **57 wired / 3 blocked to
60 wired / 0 blocked** against the same game data. The three new designs
separately vent byproduct hydrogen or ozone when that gas is also explicitly
supplied, or use an already selected Separator to make an additional ore
target rather than requiring the default map-specific drill. A pinned drill
still gets the terrain warning. A hand-edited `imp=hydrogen` no longer
suppresses an Electrolyzer; an actual import recipe or `raw=hydrogen` still
leaves an external feed.

The regression fixtures also cover a disabled target in a multi-product
request, silicon at 0.00125/s and 123.75/s, reversed gas target order, and a
14×10 two-copy export where one dome boosts eight Water Extractors. Both
gases still cannot be exported while their internal circuits are also
consumed; that would require further gas-bank routing.

`Sim` still checks the 2% lower bound. Above an exact label it allows one
item or unit delivery to fall across the measurement boundary. Liquid
measurements are continuous and keep their previous exact upper tolerance.

```sh
CHECK=1 node tests/sweep-blueprints.mjs build/edge-before.json 006d5a7
CHECK=1 node tests/sweep-blueprints.mjs build/edge-after.json
node tests/measure-blueprints.mjs build/edge-sim-before 006d5a7
node tests/measure-blueprints.mjs build/edge-sim-after
```

Verified locally: 40 Node tests passed, the wiki built, and all 67 headless
checks passed (60 single exports and seven combined exports).

## Transport budgets measured in game (issue #9)

`dumper/BridgeCheck.java` saturates six-block chains of each bridge and conduit
(entrance kept full, exit into a counter) on v160.8 and counts the second 100 s:

| Block | Throughput |
| --- | ---: |
| Bridge conveyor (any gap 1–4, either build order) | 11.06 items/s |
| Phase conveyor (gap 4 or 12) | 30 items/s |
| Conduit | 1,200 units/s |
| Pulse conduit | 2,400 units/s |
| Plated / reinforced conduit | 3,000 units/s |
| Bridge conduit / phase conduit | 6,000 units/s |
| Reinforced bridge conduit | 7,200 units/s |

Conduit chains of 20 and 40 tiles, built in either order, carry the same
amounts. The old budgets were well under these: 10 items/s per bridge bus, 24
per phase bus, 12 per duct, 120 units/s per shared liquid circuit and 240 per
external inlet. Overdriven tetrative reconstructors (450 cryofluid/s) were
refused outright.

The budgets are now 11 items/s per bridge bus, 30 per phase bus, 15 per duct
(the `TransportCheck` value), 400 units/s per shared liquid circuit and 600
per external inlet. We kept the liquid budgets at the rates `Sim` delivered,
not the raw conduit numbers, because machine intake and manifold branching
limit a real factory first. A machine that drinks more than one inlet carries
now gets several separate inlets on different faces instead of a refusal.

We ran `Sim` (`-Dfeed=1.0 -Dverify=true`) on every wired case of a 792-request
sweep: every rate tier for each craftable item, liquid and unit, with and
without raw liquids and an overdrive dome. We ran it before and after the
change, plus the regression fixtures (61 then; the 3 added here are
the edge cases below) and the edge cases. Results:

- All 61 earlier regression fixtures pass.
- 148 of 488 wired sweep requests need fewer copies (for example graphite
  15/s: 2 → 1; surge alloy 25/s: 13 → 10). None need more.
- A recipe sweep of 724 requests (each craftable target at several rates)
  goes from 456 to 484 wired. All 28 "a machine needs more than 240 units/s"
  refusals are gone.
- No transport budget causes a shortfall. The new `verify` failures fall
  into three groups. Exact labels overshot by 1.00001–1.0009× (the same class
  as the 35 baseline failures). Overdriven cases held 1% short by the overdrive
  itself (fixed below). And 12,000 s tetrative windows count 19 of 20 units;
  at 96,000 s Reign and Corvus deliver exactly 80/80, but longer runs stall
  (see the known issue below).
- Edge cases: one 600 units/s oil inlet feeding 16 overdriven plastanium
  compressors delivered 99%. The pipe wasn't the cause: belt-fed titanium
  fell short by the same 1%. Overdrive was (see below).
  In a trial at a 600 units/s circuit budget, a single overdriven 400 units/s
  cryofluid circuit delivered 400/s, which sets the 400 budget.

```sh
javac -cp vendor/server-release.jar -d build/classes dumper/BridgeCheck.java
java --enable-native-access=ALL-UNNAMED -cp build/classes:vendor/server-release.jar BridgeCheck
```

Run `Sim` fixtures with a bounded worker pool (for example `xargs -P 6`);
starting every fixture at once launches hundreds of JVMs.

### Overdrive runs about 1% under its nominal multiplier

`dumper/OverdriveCheck.java` puts a compressor with unlimited inputs beside each
booster. The phased projector sustains 2.229× (nominal 2.25×) and the dome
2.475× (nominal 2.5×), in either build order. A pulse grants `reload + 1`
ticks of boost. The charge resets to zero rather than carrying over, and its
heat stays just under 1, so pulses land every `reload + 1` ticks. The boost
lapses for one tick per cycle: sustained = (reload × mult + 1) / (reload + 1).

The calculator data now carries this as `effective`, and sizing uses it; the
UI still shows the nominal multiplier. Before this change, overdriven
plastanium delivered exactly 0.99 of its label at 225 and 600 units/s of oil.
Afterwards, all 147 wired overdrive cases (sweep, regression and edge) stay at or above
0.998 of their labels. The one exception is the Reign lane below.

### Known issue: tier-5 unit lanes stall in long runs

Over 384,000 s, Reign lanes deliver 45–48% of their label, with or without
overdrive and with the layout from before this change. In the end state the
tetrative reconstructor holds a finished payload at efficiency 0 and the
whole lane waits behind it. Raising the team unit cap doesn't change it. The
96,000 s checks above are too short to show this.

```sh
javac -cp vendor/server-release.jar -d build/classes dumper/OverdriveCheck.java
java --enable-native-access=ALL-UNNAMED -cp build/classes:vendor/server-release.jar OverdriveCheck
```

## Smaller footprints (#11)

Against `5bf869f` on v160.8, counting the full footprint of every copy:

| Set | Before | After | Change |
| --- | ---: | ---: | ---: |
| 67 calculator cases (total area) | 51,703 | 36,201 | −30% |
| 67 calculator cases (geometric mean per case) | | | −18% |
| 395 wired sweep scenarios (geometric mean per case) | | | −18% |

The biggest cuts are on sparse layouts: Water Extractor chains (plastanium
1,026 → 405, oil from spores 836 → 320), single-stage rows that can take
separate feeds (silicon at 4.5/s, 108 → 32) and multi-stage chains whose
stages now share a row (two fortresses, 928 → 544; eight fortresses per
minute, 5 × 17×32 → 5 × 19×17). No case grew. Erekir
unit lanes are already dense and didn't change.

- **Shared rows.** Consecutive plain stages (no liquids, filters or return
  lines) can sit side by side on one bus. Each stage's pickups join the bus
  in a junction column right after its own machines. A later stage's inlets
  move to the start of the row only while the bus still has room for them.
- **Paired pumps.** Water Extractors off the bus sit side by side in two rows
  around a shared pipe lane.
- **Compaction.** After routing, blocks slide towards the origin on each axis
  (a 1-D constraint compaction). Blocks that act on each other by contact
  keep their exact offset; other blocks keep their order and a free tile
  between them unless neither can pass anything to the other. Bridges stay
  aligned and in range, Erekir directional bridges keep their partner, and
  overdrive targets never move further from a projector. Empty rows and
  columns, straight runs across them and redundant bridge relays are then
  removed. Power is placed afterwards; if it no longer fits, fewer steps are
  kept.
- **Choosing a layout.** The calculator now keeps the smallest of the
  wirings that work, rather than the first. Phase conveyors are still only
  used when no regular bus fits, and separate feeds for every machine only
  when they save at least a third of the area.

```sh
npm test
CHECK=1 node tests/sweep-blueprints.mjs build/blueprint-sweep.json
node tests/measure-blueprints.mjs build/after
```

`Sim` now allows one item or unit above an exact label to fall across the
sample boundary, as liquids already allowed floating-point noise. The new
three-product overdrive case read 2,999–3,001 silicon over 3,000 expected on
both the old and the new layout, depending on the run.

The four-copy phase-sharing fixture now uses 2.25 silicon/s: at 3.375/s
the calculator picks a smaller layout with feeds on two sides, which
can't be tiled flush, so it offers no combined export.

Verified locally: 43 Node tests passed, the sweep still wires 395 of 723
scenarios, and 74 of 76 headless `Sim` checks passed, including four new
cases: a three-product overdrive factory, Water Extractors, a shared row,
and staged inlets in shared rows. `extractor-overdrive` (cryofluid 30.005/s
on an exact 30/s label) and `oil-inlet-600-tiled` (plastanium in a phase
fabric feed) fail the same way on `5bf869f`; their layouts are unchanged
by this work.
