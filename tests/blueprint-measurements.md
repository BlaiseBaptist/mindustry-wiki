# Blueprint layout measurements

## Current benchmark: 1,000 Serpulo stress requests

After building the site and blueprint WASM with `./build.sh`, run:

```sh
node tests/measure-blueprints.mjs build/serpulo
node tests/measure-blueprints.mjs --erekir build/erekir
node tests/measure-blueprints.mjs --original build/original
node tests/measure-blueprints.mjs --sim-only build/simulation
```

The default suite measures 100 profiles at ten fixed rates each. It includes
all 35 Serpulo units, additional T4/T5 overdrive and T5 supplied-cryofluid
profiles, and 44 other production profiles. T5 demand reaches 5/min per
unit type, surge alloy and blast compound reach 120/s, liquids reach 900/s
and generators reach 18,000 power/s. These are stress targets, not claims
about maximum feasible in-game throughput.

Erekir is scored separately using its 183 explicit planet requests from the
original suite. The original mixed 1,000 and the 99 simulation fixtures
remain available for historical comparisons. Every command writes
`metrics.json`. Use `--sim-only` to export the full set of simulation
schematics, ports and durations. Measuring a layout does **not** run the
headless simulator or verify the requested throughput.

Compare runs with the same game data and matching case names and hashes.
Each case contributes its bounding area times its required copies. The
overall reduction is the total tiles saved divided by the original total
tiles, **not** the average percentage saved on changed cases. Placement
score adds a separate 20% compounding penalty for each additional copy.
If a request is blocked, the report lists the reason and leaves the suite
totals null rather than counting a missing factory as a saving.

### Serpulo size cut (v160.9)

Compared with the generator at `59d0952`, on the same requests:

| Suite | Tiles before | Tiles after | Change | Shrank | Grew |
|---|---:|---:|---:|---:|---:|
| Serpulo stress, 1,000 | 5,530,754 | 2,281,082 | -58.76% | 968 | 13 |
| Original mixed, 1,000 | 273,108 | 161,726 | -40.78% | 760 | 2 |
| Erekir, 183 | 46,059 | 28,982 | -37.08% | 56 | 0 |

Serpulo copies fell from 7,198 to 3,277, and the placement score from
407,194,113 to 7,672,099. The median Serpulo request shrank by 51.9%.

T5 units, at 0.5 to 5/min, account for most of the saving. Each copy now
holds several unit lines that share one set of factories. Other savings come
from dense banks for T4 units, surge alloy, phase fabric, blast compound and
cryofluid, stored T1 to T3 modules, and a last pass that removes rows and
columns without changing what feeds what (`shrink.rs`).

The 13 Serpulo requests that grew are `nx-silicon` 60 and 90, `cryo` 300,
`cryo-pumps` 120, 150 and 180, `slag` 150, 180 and 300, and `oil` 120, 150,
300 and 480. The smaller layouts they replace made nothing, jammed, or left
part of a copy idle in the game. In the original suite, `size-cryo-pumps` 96
and 180 grew. The layouts they replace left machines without power and made
no cryofluid.

#### Simulation

Every export of the stress suite and the original suite ran through
`dumper/Sim.java`, which now feeds each vault item at its own rate and feeds
phase-only inlets through a phase link. The check allows a difference of one
item, so layouts within about 1% of their label need a longer window.

| Exports | Total | Pass | Of those, only with a longer window |
|---|---:|---:|---:|
| Serpulo T1 to T3 | 232 | 232 | 0 |
| Serpulo T4 | 140 | 140 | 0 |
| Serpulo T5 | 210 | 210 | 1 |
| Serpulo items, liquids and power | 595 | 591 | 22 |
| Original suite | 1,258 | 1,223 | 18 |

Three of the original suite's passes use the mixed-planet rules
(`-Dplanet=any`), because they place Erekir machines beside Serpulo ones.

The four Serpulo failures are `fuel-blast-compound` 20, 30, 60 and the tiled
20. Their silicon smelter gets no coal. They failed before this change too.

Three of the original suite's 35 failures are one or two items over their
label after two hours. The other 32 aren't new problems:

- 26 make two products (`silicon-pyratite`, `silicon-graphite`,
  `silicon-metaglass`, `graphite-pyratite`). They mix items, starve one
  product, or make more than the label says.
- 4 are tiled `size-cryo` exports with the wrong rate.
- 2 are the tiled `size-fuel-graphite-24` and `size-fuel-pyratite-16`, which
  mix items.

The previous generator fails on the same requests. It had no tiled export for
`size-silicon-pyratite-8`, whose single layout already failed.

Steam power layouts need a starting charge, so their fixtures give them
120 seconds of outside power.

These checks run one module at its share of the rate, not a map with all the
copies.

#### Generation time

The slowest Serpulo request (`projector-surge-alloy-15`) takes about 20 s on
one core, down from 30 s. Some requests are slower than before: `silicon-36`
went from 5.7 to 7.6 s, `nx-metaglass-60` from 4.6 to 8.9 s and
`phase-fabric-12.5` from 5.8 to 8.9 s. They search once with the new banks and
once without, so that a bank never makes a result larger.

### Earlier Serpulo stress results (v160.9)

With the same 1,000 requests, the generator at `9f26991` wired 986.
Nine melter grids failed to connect power and five silicon factories
couldn't fit their vaults. The updated generator wired all 1,000, using
5,530,754 tiles including copies. On the **986 matched requests only**,
area fell from 9,779,704 to 5,519,922 tiles (43.56%). Of those requests,
322 shrank, 646 stayed the same and 18 grew. The 14 newly wired requests
use 10,832 tiles and have no baseline area.

The largest gains came from fitting more production into each T5 module.
For example, Corvus at 2/min went from 24 copies of 36×61 to 14 copies
of 35×44. Reign at 5/min with an overdrive dome went from 80 copies of
34×49 to 25 copies of 34×37. The 183 Erekir measurements were unchanged.

Separate headless checks at 2/min covered all seven T5 units with
on-site cooling, supplied cryofluid and an overdrive dome (21 designs).
All met their labels. A short Toxopid sample counted 11 of 12 expected
units; a longer run counted 60 of 60. These checks verify one module at
its share of the requested rate, not a map containing all the copies.
Of the 129 exports from the historical simulation fixtures, only
`reign-dome` changed since the previous run. It now passes (160 units
in the measurement window). Three existing failures remain: `fortress2`,
`fuel-tiled-tiled` and `erekir-oxide-raw-hydrogen-tiled`.

## Historical measurements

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
node tests/measure-blueprints.mjs --sim-only build/blueprint-before 2f32bd8
node tests/measure-blueprints.mjs --sim-only build/blueprint-after fe5a8c8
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
node tests/measure-blueprints.mjs --sim-only build/followup-before fe5a8c8
node tests/measure-blueprints.mjs --sim-only build/followup-after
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
node tests/measure-blueprints.mjs --sim-only build/edge-sim-before 006d5a7
node tests/measure-blueprints.mjs --sim-only build/edge-sim-after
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

## Follow-up: overdrive fuel made inside the factory

The calculator has a new **Make overdrive fuel** switch (`odf=1`), shown when
the selected overdrive burns items (the phase projector or the dome). The chain
then includes fuel for one projector. Blueprints make enough for every
projector they place: they lay the factory out, count its projectors, size
the fuel for that count and lay it out again. The fuel crafters sit inside the
projector's range, so they slow down whenever it isn't running, including at
startup. Fuel is therefore sized to cover the burn plus 10% even unboosted,
which is the overdrive's speed-up times the boosted need. Without that, an
empty factory never started its dome, or the dome kept lapsing (Sol review).

Each fuel is planned as an extra output of the factory. An underflow gate on
its outlet feeds the fuel line from its sides first, and the rest continues
straight on to OUT (or SPARE when the fuel isn't requested). The fuel line runs
on belts to the nearest projector. It uses a 2–4 tile item bridge hop to cross
other lines, and its exit sides stay empty. Each projector except the last
takes its fuel through an overflow gate, which passes the rest on to the next
one. The last line simply backs up. Fuel lines avoid anything that could push
items into them, and they stay two tiles clear of every port.

A fuel that the chain can't make (for example one marked supplied) keeps its
external inlet. So does a fuel that other machines in the factory also consume,
such as silicon in surge alloy or unit chains. Those machines take it off the
bus first, and unboosted they can leave none for the projector to start with. If the fuel chain can't be wired into a layout (its bus is too
busy, or there's no room for a route), the calculator builds the external-fuel
layout instead and says why in the instructions. Tiled exports keep every
projector, since each one is part of its own copy's fuel line.

Only the requested rate is guaranteed at the outlet. The surplus fills each
projector's 10-item buffer and every belt on the fuel line before it shows up,
so a SPARE outlet is labeled with rate 0 and an approximate surplus. Fuel
outlets are always labeled as minimums.

| Case | Copies | Size (tiles) | Blocks | Build items | Item inlets |
| --- | ---: | --- | ---: | ---: | --- |
| overdrive-phase (external fuel) | 1 | 8×9 | 21 | 569 | coal, sand, phase fabric |
| fuel-phase | 1 | 11×23 | 63 | 1,611 | coal, sand, thorium |
| overdrive-dome (external fuel) | 1 | 10×9 | 24 | 1,141 | coal, sand, phase fabric, silicon |
| fuel-dome | 1 | 13×23 | 75 | 2,048 | coal, sand, thorium |
| fuel-dome-phase-product | 1 | 14×23 | 81 | 2,322 | thorium, sand, coal |
| fuel-dome-intermediate (silicon external) | 1 | 15×34 | 107 | 2,837 | 7, including silicon |
| fuel-dome-supplied-phase | 1 | 12×10 | 35 | 1,159 | coal, sand, phase fabric |
| fuel-two-projectors | 1 | 24×44 | 194 | 3,335 | thorium, sand, titanium |
| fuel-three-projectors | 1 | 25×49 | 226 | 4,375 | coal, lead, sand, thorium |
| fuel-tiled | 2 (tiled 30×23) | 15×23 | 76 | 1,828 | coal, sand, thorium |

Across every Serpulo crafter and unit recipe (118 setups, at base rate and
×4), the option wires everything the external-fuel planner wires: all 118
with either overdrive. At least one fuel is made inside in 85 of them with the
phase projector and 100 with the dome; the others use external fuel. With the
switch off, all 70 earlier fixtures and the recipe sweep are byte-for-byte
the same as `main`.

`Sim` now matches the tolerance described above: above an exact item or unit
label, it allows one delivery across the measurement boundary. Before, the
check allowed only floating-point noise, and with this many fixtures runs
failed intermittently by a single item. For example, plastanium measured
1,199–1,201 over repeated runs of the same fixture, with a constant total.

Verified locally: 45 Node tests passed and the wiki built. Every fuel fixture
passed in the headless game from an empty start, with 100% overdrive uptime.
`fuel-dome-phase-product` passed six runs out of six. The full run had 80 of 83
checks pass. The three failures were existing fixtures whose blueprints are
byte-identical to `main`, and they fail intermittently on exact labels:
`overdrive-projector` read 2 silicon over 1,350, `cryofluid-400` read 200.015
against 200 units/s, and `oil-inlet-600-tiled` mixes plastanium into a phase
inlet. Those exact-rate overshoots also show up in `extractor-overdrive` and
`fuel-dome-extractor` on some runs. `main`'s stricter `Sim` fails the same
cases. On `main` the `overdrive-phase` fixture's forced four-copy tiling no
longer fits either, so these runs skipped that one repeat.

## No excess (jam-free) option

The calculator's **No excess** checkbox (`nx=1` in the URL) asks for a
factory where no two items ever share a belt. Each item travels on its own
bridge lane. Underflow gates hand items up short bridge feeders that end
against a machine. Unlinked bridge ends refuse dumped items, so outputs and
neighboring feeders can't leak into a lane. Collections are single-item lanes
too. Rows snake, and lanes change rows in their own outside columns. A raw
supply above one bridge chain gets several lanes, each with its own inlet.
Nothing needs an EXCESS exit: an oversupplied input backs up on its own belt
and an overproduced intermediate stops its producer.

Single machines fed directly, and factories without an item bus, already
qualify and keep their usual layout. The option combines with **Make overdrive
fuel**: every overdrive and fuel case in the Sim list also passes with `nx=1`. Some requests stay unsupported for now.
These include Erekir chains with more than one machine type, random outputs
(Separator, Disassembler) and the largest multi-lane unit requests.

Per copy, with the default layout first and then the No excess layout:

| Case | Copies | Size | Blocks | Copies | Size | Blocks |
| --- | ---: | --- | ---: | ---: | --- | ---: |
| silicon-row | 1 | 12×9 | 28 | 1 | 12×8 | 38 |
| surge | 1 | 9×16 | 31 | 1 | 10×22 | 54 |
| surge-high | 2 | 14×20 | 63 | 2 | 22×24 | 138 |
| three-overshoot | 1 | 16×28 | 63 | 1 | 14×28 | 74 |
| oil-plastanium | 1 | 53×33 | 265 | 2 | 36×33 | 152 |
| dagger8 | 3 | 6×13 | 21 | 3 | 12×17 | 26 |
| fortress2 | 2 | 16×29 | 76 | 2 | 25×46 | 141 |
| flare-silicon | 1 | 13×15 | 34 | 1 | 11×15 | 36 |
| locus-mixed | 2 | 10×23 | 60 | 2 | 15×29 | 71 |

The `nx-` cases in `tests/blueprint-sim-cases.txt` run through `Sim` like the
others. `Sim -Dskew=sand:20,coal:0` multiplies those inlet feeds for the first
quarter of the run, then returns to the labeled rates; `-Dverify=true` then
checks that the factory recovered. `-DblockExcess=true` leaves the EXCESS exit
unconnected. For every `nx-` case with two or more item inputs, starving each
input in turn while flooding the others at 20× still gave the labeled rate in
the measured half. The default layouts with a blocked EXCESS exit jammed
completely under the same test (silicon-row, surge and three-overshoot all
fell to 0/s).

`NX=1 node tests/sweep-blueprints.mjs` sweeps the option. Against v160.8 it
wires 324 of 723 requests (395 without it). The unit test `itemPaths` traces
every item through the game's acceptance rules; it found no tile reachable by
two items in any of the 324 layouts. On the shared bus layouts, it finds
mixing as expected.

## Smaller footprints (#11)

Against `9ccdff2` on v160.8, counting the full footprint of every copy:

| Set | Before | After | Change |
| --- | ---: | ---: | ---: |
| 88 calculator cases (total area) | 65,210 | 50,679 | −22% |
| 88 calculator cases (geometric mean per case) | | | −20% |
| 395 wired sweep scenarios (total area) | 620,605 | 474,519 | −24% |
| 395 wired sweep scenarios (geometric mean per case) | | | −25% |

Multi-stage Serpulo chains shrink the most: silicon, metaglass and pyratite
448 → 156, silicon and metaglass 152 → 56, two fortresses 928 → 680, a
dagger line 156 → 110. One case grew: `fuel-dome-supplied-phase` (120 →
156), because its dome now keeps clear of the smelter that could hand it
silicon. Erekir layouts are
unchanged, and many small layouts (one crafter and its feeds) were already
as small as they can be.

- **Flush belt.** A new layout for Serpulo item chains: one titanium belt
  snakes back and forth, with crafters packed against it on both sides. An
  underflow gate under each crafter offers it the passing items first.
  Crafters dump their output onto the belt, which can't take items back from
  its front, so products ride downstream to the next consumer. At the end,
  inverted sorters send each requested item up to its outlet and the rest on
  to EXCESS. A unit lane can sit on the last row, facing along the belt.
  Raw supplies are split by consumer and join at the start of the row that
  uses them (later rows through overflow gates in the turn column's gap
  rows), so no stretch of belt carries more than 10 items/s. A belt starves
  a side input under heavy traffic, so every merge is an overflow gate.
  Earlier consumers of a shared item sit upstream on their own gate, keeping
  the planned priority. It is skipped for Erekir blocks, liquids made in the
  factory (spore pods from extractor water ran 20% short), return loops and
  crafters that wait for two items made in the factory: with those, the
  first item to arrive passes its consumer and is lost to EXCESS (blast
  compound came out 9% short in game).
- **Shared rows** for the bridge bus: consecutive plain stages sit side by
  side, each joining the bus right after its own machines.
- **Paired pumps.** Water Extractors off the bus sit in two rows around one
  pipe lane.
- **Compaction.** After routing, blocks slide towards the origin on each axis
  without changing which blocks touch, which bridges link or overdrive
  coverage; empty lines and redundant relays are then removed and power is
  placed last. An overdrive projector stays away from any block that could
  hand it phase fabric (or silicon, for a dome), configured as fuel or not.
- **Choosing a layout.** The calculator keeps the smallest working wiring.
  Phase conveyors are only used when no regular bus fits; separate feeds for
  every machine only when they save a third of the area; and up to three
  more, smaller copies only when they save a quarter of the total footprint.

`Sim` allows 0.05% over an exact liquid label: Water Extractors read 30.005
units/s on a 30 units/s label, which failed `extractor-overdrive` on `main`.
The flush load check budgets full output for crafters that nothing meters
(made-here items or a shared liquid feed). The four-copy phase-sharing fixture now uses 2.25 silicon/s,
because the smaller layout at 3.375/s can't be tiled flush.

```sh
npm test
CHECK=1 node tests/sweep-blueprints.mjs build/blueprint-sweep.json
node tests/measure-blueprints.mjs --sim-only build/after
```

"No excess" (jam-free) requests keep their own layouts: the flush belt needs
an EXCESS exit, so it is never offered there.

Verified locally: 49 Node tests passed and the sweep still wires 395 of 723
scenarios. 101 of 102 headless `Sim` checks passed (including the `nx-`
cases); `oil-inlet-600-tiled`
fails the same way on `main`. The 146 sweep scenarios that now use a gated
belt were also run in `Sim`; the 19 that fail are random-output
Disassemblers (a few percent either side of their label) and tetrative
units, which also fail on `5bf869f`. Six
review cases (shared feeds, heavy merges, turn-column inlets, a projector
beside a phase weaver, extractor-fed cultivators) pass at their labels.

## Full item inlets

In Serpulo, a full item inlet brings 30 items/s on one phase conveyor. In
Erekir, which cannot build phase conveyors, it brings 15 items/s on a duct.
Each item gets at most one inlet below that capacity, including in a tiled
export. The schematic must route the combined supply to all consumers;
changing the labels alone would not do that. Liquid inlet budgets are
unchanged.

The calculator tries a shared circuit or physically joins branches with
router/distributor manifolds. A tiled schematic still needs port access,
unit clearance, and one working grid. When those constraints cannot all
be met, the standalone copy remains available; the calculator does not
offer a combined export with repeated partial feeds.

In v160.8, the three-copy self-fueling projector fixture feeds sand at
**30 + 1.3875 items/s** instead of three separate 10.4625/s inlets. The
headless game measured 3.375 silicon/s at each of its three outlets and
100% overdrive uptime. The four-copy external-fuel projector fixture
shares one sand inlet at 18/s and one coal inlet at 9/s; each copy
still makes 2.25 silicon/s.

One-way duct bridges also let Erekir feeds cross without a shared belt.
We check the game-selected link of every new and existing bridge before
accepting a crossing. The mixed Erekir fixture now tiles with independent
3/s sand, 3/s beryllium and 0.75/s graphite feeds. Each of its two copies
produced 1.5 silicon/s and 1.5 oxide/s in the headless game.

Two west-fed native refabrication chains can put each shared item into its
own duct router. The lower branch feeds the first copy, and the upper
branch crosses adjacent feeds using one-way duct bridges. This is limited
to two copies: a cascade of routers does not split equally for five.
On v160.8, Precept, Anthicus and Obviate at 1/min each measured 100 units
per outlet in the measured half of a 24,000-second run, with one item
inlet per resource and no unpowered blocks. These combined schematics
are 43–50 tiles wide; the individual schematic size is unchanged.

The Serpulo equivalent uses junctions instead of duct bridges. The
3.2 surge/s layout imports as a 31×23 schematic; both outlets measured
exactly 1.6 surge/s in v160.8, with one inlet per raw item. The sand and
lead inlets are labeled for phase supply (19.2 and 12.8 items/s).

Two-copy mixed-rule T4 factories can also use this bank. Faster branches
stay on configured phase links to their original inputs, with relay
power connected to the shared grid. An opposite-side input can keep its
own capacity-packed manifold. Eight formerly missing T4 exports passed
the v160.8 rate checks in 72,000-second runs. At 1 Arkyid/min, titanium
uses a 30/s phase feed and a 5.5/s remainder, while every other item uses
one inlet.

A Serpulo inlet can take an extra isolated turn at a crowded factory
edge. This restores tiled Nova and other close layouts without accepting
items from a neighboring outlet.

For five aligned native copies, a six-way duct splitter returns one
branch to the inlet and sends the other five to the copies. The extra
circulation uses one fifth of the external rate; the inlet duct must
still handle that total. Stell, Elude and Merui passed 48,000-second
headless runs with one inlet per item and all five outlets on rate.

The 0.4/s Horizon request still uses seven standalone copies. Its
alternate combined export uses eight jam-free copies fed by two equal
split levels. A wider aisle keeps the external phase feeds clear of the
factory. Coal uses 30 + 24/s and sand uses 30 + 14/s. The native 72,000-
second test uses `-DplayerPlans=true -DrealPhase=true -Dverify=true`.

## Banked material lanes for deep Serpulo unit chains

The banked layout replaces the mixed item bus with separate, powered
phase-conveyor lanes and still builds all six item intermediates for Reign
on site. In the real v160.8
fixture at 1 Reign/minute:

| | Mixed bus (0bf5489) | Banked lanes |
|---|---:|---:|
| Copies | 16 | 2 |
| Size per copy | 34×37 | 40×93 |
| Total footprint | 20,128 | 7,440 (−63.0%) |
| Total blocks | 2,512 | 1,496 |
| Total build items | 379,680 | 77,182 |
| Total power draw, as estimated from block data | 82,848/s | 27,528/s |

A full inlet feeds its own configured phase bridge chain. Each bank serves
a set of machines, with an extra feeder to any machine whose planned
draw straddles the 30 items/s boundary. The three full sand inlets and
one 3.527/s remainder are independent lanes, not four labels on one
bottleneck. A backed-up lane can receive less than its supply rating. One
external inlet for each dome fuel serves both domes. Separate cryofluid
circuits with 12% supply headroom cover bursts; the original shared pipe
underproduced in the long simulation.

The 64-tile limit is for *creating a schematic by selecting tiles* in
the game. The v160.8 schematic reader accepts 128×128, and desktop and
mobile both turn an imported schematic into plans with
`Schematics.toPlans`. The probe reports how many native placement plans
survive filtering, checks each plan's placement, then runs production in
the headless game. This does not exercise the graphical preview. The
calculator allows the larger import only for eligible stock Serpulo
ground T5 chains in v160.8 with an externally fueled dome, external oil
and cryofluid, and a tested utilization range. It keeps the earlier
64-tile layout fallback if construction or the inlet checks fail.
Unboosted, naval, mixed, and modified recipe graphs stay on the existing
layout search. The Reign fixture exports two separate copies. A combined export
would need a capacity-packed feed across the two copies; repeating them
would give some items multiple partial inlets.

In the Reign fixture, native placement retained all 748 plans per copy.
The 96,000-second run through those plans measured 400 Reigns in its
second half (exactly the target), 100% overdrive uptime and no unpowered
blocks. Reign, Corvus and Toxopid passed eighteen 24,000-second runs with
native placements at 0.90, 0.95, 0.97, 0.98, 0.99 and 1.00 units/minute;
Reign at 0.90 and Corvus and Toxopid at 1.00 also passed 96,000 seconds.
These rates exercise about 73–81% of one final-stage machine per copy.
The stock T5 requests at 1 unit/minute without a dome keep their
previous dimensions and copy counts. The banked routing pass takes about 2 seconds on the
test machine.

With v160.8 assets and calculator data already built:

```sh
node tests/probe-banked-unit-chain.mjs
mkdir -p build/banked-classes
javac -cp vendor/server-release.jar -d build/banked-classes dumper/Sim.java
java --enable-native-access=ALL-UNNAMED -DplayerPlans=true -Dfeed=1.0 -Dverify=true \
  -cp build/banked-classes:vendor/server-release.jar Sim \
  build/probe-banked-unit-chain/reign.b64 build/probe-banked-unit-chain/reign.json 96000
```

## Follow-up compaction against #15

All-copy footprint on Mindustry v160.8, with the same cases and calculator
data at both revisions. The denominator is the full schematic bounding
rectangle multiplied by the required copy count, not just occupied cells.

| Cases | #15 (0bf5489) | New | Reduction |
| --- | ---: | ---: | ---: |
| 88 calculator fixtures | 50,679 | 35,309 | 30.33% |
| 9 No excess fixtures | 8,015 | 5,112 | 36.22% |
| 6 self-feeding dome fixtures | 1,810 | 1,705 | 5.80% |
| 395 wired scenarios in the default recipe sweep | 474,519 | 331,687 | 30.10% |
| 324 previously wired scenarios in the No excess sweep | 572,348 | 333,818 | 41.68% |

The broad sweep does not enable overdrive. Its biggest savings come
from folding stock unboosted unit factories, and it still wires all 395
previously supported scenarios. The No excess sweep wires 12 new scenarios
(336 total). None of
these percentages is a guarantee for an individual layout. The main
self-feeding dome fixture is unchanged; its extractor and surge variants
get smaller. Some large individual layouts grow when the packed inlet
rule removes a layout with many undersized feeds.

In addition to the banked deep-unit routing, No excess layouts are
compacted after routing; compatible cases can also use independent phase
input banks. Self-fueling layouts can choose a projector position closer
to the fuel taps. Compact Erekir rows use separate, direct item paths when
they share no items, while still connecting liquid producers and consumers.

All 28 No excess starvation/flood checks passed. Of 111 headless runs of
the fixture list, 109 passed the strict checks. The intermediate dome
and the three-copy tiled self-feeding projector were within a few items of
their exact outlet labels; the combined projector output was 19.9983/s
against 20/s requested. The compact Erekir mixed copy still has a combined export: when the
smaller copies cannot share their inlets, the calculator keeps the
verified two-copy wiring as its combined alternative. The oil fixture's
earlier tiled wiring failed on #15 too.

Reproduce the comparison with v160.8 calculator data:

```sh
npm test
node tests/measure-blueprints.mjs --sim-only build/after
node tests/measure-blueprints.mjs --sim-only build/before 0bf5489
CHECK=1 node tests/sweep-blueprints.mjs build/sweep-after.json
CHECK=1 node tests/sweep-blueprints.mjs build/sweep-before.json 0bf5489
```

### Folded unboosted T5 factories

Stock Serpulo T5 factories on v160.8 can put independent item banks next
to one another instead of giving every bank its own full-width row. The
payload line stays straight. Both sides of it are used for item feeds,
and the reconstructors retain separate cryofluid inlets. All six crafting
intermediates stay on site.

At 1 unit/min, the seven stock T5 requests total **112,990 → 49,665
tiles (−56.04%)**: five 33×43 copies each. At the nominal recipe request of 0.25 unit/min, each
needs two 35×36 copies rather than three larger mixed-bus copies. The
folded layout is only enabled at these two verified rates and uses no
overdrive. Fourteen native placement and 96,000-second Sim checks passed:
each 1/min copy made 160 units and each nominal-rate copy made 100 units
during the measured half. Every placement was powered and every raw item
still uses full feeds plus at most one partial feed.

```sh
node tests/probe-folded-unit-chain.mjs
java --enable-native-access=ALL-UNNAMED -DplayerPlans=true -Dfeed=1 -Dverify=true \
  -cp build/banked-classes:vendor/server-release.jar Sim \
  build/folded-unit-chain/reign.b64 build/folded-unit-chain/reign.json 96000
```

At four times their nominal recipe rate, the stock Serpulo Scepter, Quad
and Vela requests can also use five folded copies. Their total areas are
4,625, 4,625 and 4,350 tiles respectively (4,896 each at #15). Each made
427 units per copy in the measured half of a 96,000-second simulation
(426.67 requested). The coolant inlet has 12% delivery headroom for
bursts; the test measured 47.994 cryofluid/s consumed on the 53.76/s inlet.
Other four-tier layouts keep the existing wiring if folding is ineligible
or doesn't save area.

## Follow-up: overdriven generators and power draw

The calculator used to leave generators out of overdrive and kept each
overdriven building's power draw at its unboosted rate. In v160 both scale with
the boost: `PowerGraph` multiplies each producer's output and each consumer's
request by `Building.delta()`, which includes `timeScale`. We checked this
headlessly with `applyBoost(2.25)` for 600 s:

| Block | Unboosted | Boosted 2.25× |
| --- | --- | --- |
| Combustion generator | 60 power/s, 0.495 coal/s | 135 power/s, 1.11 coal/s |
| Steam generator | 330 power/s | 742.5 power/s |
| Solar panel | 7.2 power/s | 16.2 power/s |
| RTG generator | 270 power/s, 0.07 thorium/s | 607.5 power/s, 0.16 thorium/s |
| Silicon smelter (draw) | 30 power/s | 67.5 power/s |

Generators (except the Neoplasia Reactor, which can't be overdriven) now get
the overdrive speed-up, so fewer of them are needed and each burns fuel
faster. Total power use, per-node power and the blueprint’s
power budget now include the boost too.
