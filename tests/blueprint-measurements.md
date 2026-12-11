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
node tests/measure-blueprints.mjs build/blueprint-after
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
