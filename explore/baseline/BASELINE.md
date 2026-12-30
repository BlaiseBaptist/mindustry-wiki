# Serpulo Blueprint Calculator Baseline (Mindustry 160.9)

Measured with `tests/blueprint-calculator.mjs` (`backend: wasm`) against `build/site` data, without overdrive.

Unit factories are measured at the most n of them can make: a finished unit needs time to leave, so one factory stays just below its listed rate.

- **Score**: `width * height * copies * 1.2^(copies - 1)`
- **Tiles**: `width * height * copies`
- **Machine tiles**: sum of `size^2` for all production machines across all copies
- **Non-machine score**: `score - machineTiles` (absolute score overhead); **Non-machine %**: `(score - machineTiles) / score`

## Silicon Smelter vs Proved Best

| Machines | Rate (/s) | Current | Proved Best | Current Score | Proved Score | Gap |
|---:|---:|---|---|---:|---:|---:|
| 1 | 1.5 | 4x2 (1c) | 4x2 (1c) | 8 | 8 | 0 |
| 2 | 3.0 | 4x2 (2c) | 2x6 (1c) | 19.2 | 12 | 7.2 |
| 3 | 4.5 | 4x2 (3c) | 6x3 (1c) | 34.56 | 18 | 16.56 |

## Recipe Ranking by Non-Machine Score (Total across 1, 2, 3, 4, 5, 6, 10 machines)

| Rank | Recipe | Category | OK / 7 | Total Score | Total Non-Machine Score | Avg Non-Machine % |
|---:|---|---|---:|---:|---:|---:|
| 1 | `ground-factory:dagger` | unit | 7/7 | 2745.83 | 2466.83 | 82.1% |
| 2 | `ground-factory:crawler` | unit | 7/7 | 2745.83 | 2466.83 | 82.1% |
| 3 | `ground-factory:nova` | unit | 7/7 | 2745.83 | 2466.83 | 82.1% |
| 4 | `air-factory:mono` | unit | 7/7 | 2745.83 | 2466.83 | 82.1% |
| 5 | `naval-factory:risso` | unit | 7/7 | 2288.19 | 2009.19 | 78.5% |
| 6 | `naval-factory:retusa` | unit | 7/7 | 2288.19 | 2009.19 | 78.5% |
| 7 | `air-factory:flare` | unit | 7/7 | 1830.55 | 1551.55 | 73.1% |
| 8 | `disassembler` | craft | 7/7 | 1568.94 | 1262.94 | 76.4% |
| 9 | `surge-smelter` | craft | 7/7 | 792.6 | 513.6 | 59.3% |
| 10 | `multi-press` | craft | 7/7 | 741.78 | 462.78 | 53.7% |
| 11 | `cryofluid-mixer` | craft | 7/7 | 509.37 | 385.37 | 70.9% |
| 12 | `silicon-crucible` | craft | 7/7 | 639.2 | 360.2 | 53% |
| 13 | `spore-press` | craft | 7/7 | 425.04 | 301.04 | 66.1% |
| 14 | `differential-generator` | power | 7/7 | 534 | 255 | 44% |
| 15 | `silicon-smelter` | craft | 7/7 | 371.76 | 247.76 | 62% |
| 16 | `separator` | craft | 7/7 | 350.8 | 226.8 | 64.1% |
| 17 | `phase-weaver` | craft | 7/7 | 333.06 | 201.06 | 60.2% |
| 18 | `blast-mixer` | craft | 7/7 | 299.76 | 175.76 | 58.5% |
| 19 | `plastanium-compressor` | craft | 7/7 | 300 | 172 | 55.7% |
| 20 | `pulverizer` | craft | 7/7 | 202.76 | 169.76 | 82.2% |
| 21 | `melter` | craft | 7/7 | 194.72 | 163.72 | 81.7% |
| 22 | `coal-centrifuge` | craft | 7/7 | 285.36 | 161.36 | 55.3% |
| 23 | `cultivator` | craft | 7/7 | 263.76 | 139.76 | 53.2% |
| 24 | `steam-generator:coal` | power | 7/7 | 250 | 126 | 50.5% |
| 25 | `steam-generator:spore-pod` | power | 7/7 | 250 | 126 | 50.5% |
| 26 | `steam-generator:pyratite` | power | 7/7 | 250 | 126 | 50.5% |
| 27 | `water-extractor` | pump | 7/7 | 250.08 | 122.08 | 39.6% |
| 28 | `kiln` | craft | 7/7 | 251.76 | 115.76 | 48.1% |
| 29 | `pyratite-mixer` | craft | 7/7 | 260.6 | 112.6 | 45.9% |
| 30 | `graphite-press` | craft | 7/7 | 214.32 | 90.32 | 42.3% |
| 31 | `rtg-generator:thorium` | power | 7/7 | 196.32 | 72.32 | 38.4% |
| 32 | `rtg-generator:phase-fabric` | power | 7/7 | 196.32 | 72.32 | 38.4% |
| 33 | `combustion-generator:coal` | power | 7/7 | 81 | 50 | 62.9% |
| 34 | `combustion-generator:spore-pod` | power | 7/7 | 81 | 50 | 62.9% |
| 35 | `combustion-generator:pyratite` | power | 7/7 | 81 | 50 | 62.9% |

## Other Blueprintable Serpulo Recipes Included

Beyond the 18 `craft` recipes, the calculator supports: `water-extractor` (pump), `combustion-generator:coal` (power), `combustion-generator:spore-pod` (power), `combustion-generator:pyratite` (power), `steam-generator:coal` (power), `steam-generator:spore-pod` (power), `steam-generator:pyratite` (power), `differential-generator` (power), `rtg-generator:thorium` (power), `rtg-generator:phase-fabric` (power), `ground-factory:dagger` (unit), `ground-factory:crawler` (unit), `ground-factory:nova` (unit), `air-factory:flare` (unit), `air-factory:mono` (unit), `naval-factory:risso` (unit), `naval-factory:retusa` (unit).

Refused/unsupported Serpulo recipes in the calculator: drills/pumps/imports (except `water-extractor`), `combustion-generator:blast-compound` & `steam-generator:blast-compound` (explosion risk), `thermal-generator`, `solar-panel`, `solar-panel-large`, `thorium-reactor`, `impact-reactor`, and unit reconstructors when fed raw units without an in-factory unit factory.

## 10 Common Whole Chains

| Chain | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| `chain-surge-alloy` (Surge Alloy (smelter + silicon)) | 4x9 | 1 | 36 | 36 | 568 | 17 | 19 | 52.8% | OK |
| `chain-blast-compound` (Blast Compound (mixer + pyratite + cultivator + water)) | 6x12 | 1 | 72 | 72 | 1251 | 32 | 40 | 55.6% | OK |
| `chain-cryofluid` (Cryofluid (mixer + water)) | 6x3 | 1 | 18 | 18 | 417 | 12 | 6 | 33.3% | OK |
| `chain-spore-pod` (Spore Pod (cultivator + water)) | 5x4 | 1 | 20 | 20 | 452 | 16 | 4 | 20.0% | OK |
| `chain-plastanium` (Plastanium via Spore Press (compressor + spore-press + cultivator + water)) | 22x6 | 1 | 132 | 132 | 2561 | 76 | 56 | 42.4% | OK |
| `chain-silicon-crucible` (Silicon Crucible (crucible + pyratite)) | 9x4 | 1 | 36 | 36 | 892 | 13 | 23 | 63.9% | OK |
| `chain-multi-press` (Multi-Press (multi-press + water)) | 4x6 | 1 | 24 | 24 | 620 | 13 | 11 | 45.8% | OK |
| `chain-differential-gen` (Differential Generator (gen + pyratite + cryo + water)) | 7x10 | 1 | 70 | 70 | 979 | 21 | 49 | 70.0% | OK |
| `chain-dagger` (Dagger Factory (ground-factory + silicon)) | 7x5 | 1 | 35 | 35 | 722 | 22 | 13 | 37.1% | OK |
| `chain-poly` (Poly Reconstructor (additive + air-factory + silicon + graphite)) | 16x6 | 1 | 96 | 96 | 1100 | 34 | 62 | 64.6% | OK |

## Per-Recipe Tables

### `silicon-smelter` (craft, target: `silicon`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 4x2 | 1 | 8 | 8 | 66 | 4 | 4 | 50.0% | OK |
| 2 | 4x2 | 2 | 16 | 19.2 | 132 | 8 | 11.2 | 58.3% | OK |
| 3 | 4x2 | 3 | 24 | 34.56 | 198 | 12 | 22.56 | 65.3% | OK |
| 4 | 6x7 | 1 | 42 | 42 | 655 | 16 | 26 | 61.9% | OK |
| 5 | 7x7 | 1 | 49 | 49 | 780 | 20 | 29 | 59.2% | OK |
| 6 | 8x9 | 1 | 72 | 72 | 1186 | 24 | 48 | 66.7% | OK |
| 10 | 21x7 | 1 | 147 | 147 | 1648 | 40 | 107 | 72.8% | OK |

### `silicon-crucible` (craft, target: `silicon`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x3 | 1 | 15 | 15 | 309 | 9 | 6 | 40.0% | OK |
| 2 | 5x3 | 2 | 30 | 36 | 618 | 18 | 18 | 50.0% | OK |
| 3 | 5x3 | 3 | 45 | 64.8 | 927 | 27 | 37.8 | 58.3% | OK |
| 4 | 10x8 | 1 | 80 | 80 | 2020 | 36 | 44 | 55.0% | OK |
| 5 | 8x12 | 1 | 96 | 96 | 2533 | 45 | 51 | 53.1% | OK |
| 6 | 9x13 | 1 | 117 | 117 | 3217 | 54 | 63 | 53.8% | OK |
| 10 | 8x12 | 2 | 192 | 230.4 | 5066 | 90 | 140.4 | 60.9% | OK |

### `graphite-press` (craft, target: `graphite`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 3x2 | 1 | 6 | 6 | 107 | 4 | 2 | 33.3% | OK |
| 2 | 3x2 | 2 | 12 | 14.4 | 214 | 8 | 6.4 | 44.4% | OK |
| 3 | 3x2 | 3 | 18 | 25.92 | 321 | 12 | 13.92 | 53.7% | OK |
| 4 | 4x7 | 1 | 28 | 28 | 624 | 16 | 12 | 42.9% | OK |
| 5 | 4x9 | 1 | 36 | 36 | 796 | 20 | 16 | 44.4% | OK |
| 6 | 4x10 | 1 | 40 | 40 | 956 | 24 | 16 | 40.0% | OK |
| 10 | 4x16 | 1 | 64 | 64 | 1689 | 40 | 24 | 37.5% | OK |

### `multi-press` (craft, target: `graphite`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x3 | 1 | 15 | 15 | 290 | 9 | 6 | 40.0% | OK |
| 2 | 7x4 | 1 | 28 | 28 | 670 | 18 | 10 | 35.7% | OK |
| 3 | 5x3 | 3 | 45 | 64.8 | 870 | 27 | 37.8 | 58.3% | OK |
| 4 | 7x4 | 2 | 56 | 67.2 | 1340 | 36 | 31.2 | 46.4% | OK |
| 5 | 5x3 | 5 | 75 | 155.52 | 1450 | 45 | 110.52 | 71.1% | OK |
| 6 | 7x4 | 3 | 84 | 120.96 | 2010 | 54 | 66.96 | 55.4% | OK |
| 10 | 7x4 | 5 | 140 | 290.304 | 3350 | 90 | 200.304 | 69.0% | OK |

### `kiln` (craft, target: `metaglass`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 4x2 | 1 | 8 | 8 | 131 | 4 | 4 | 50.0% | OK |
| 2 | 4x2 | 2 | 16 | 19.2 | 262 | 8 | 11.2 | 58.3% | OK |
| 3 | 4x2 | 3 | 24 | 34.56 | 393 | 12 | 22.56 | 65.3% | OK |
| 4 | 8x5 | 1 | 40 | 40 | 1228 | 24 | 16 | 40.0% | OK |
| 5 | 8x5 | 1 | 40 | 40 | 1228 | 24 | 16 | 40.0% | OK |
| 6 | 8x5 | 1 | 40 | 40 | 1316 | 24 | 16 | 40.0% | OK |
| 10 | 14x5 | 1 | 70 | 70 | 2418 | 40 | 30 | 42.9% | OK |

### `pyratite-mixer` (craft, target: `pyratite`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 3x3 | 1 | 9 | 9 | 87 | 4 | 5 | 55.6% | OK |
| 2 | 3x3 | 2 | 18 | 21.6 | 174 | 8 | 13.6 | 63.0% | OK |
| 3 | 8x5 | 1 | 40 | 40 | 909 | 24 | 16 | 40.0% | OK |
| 4 | 8x5 | 1 | 40 | 40 | 909 | 24 | 16 | 40.0% | OK |
| 5 | 8x5 | 1 | 40 | 40 | 909 | 24 | 16 | 40.0% | OK |
| 6 | 8x5 | 1 | 40 | 40 | 909 | 24 | 16 | 40.0% | OK |
| 10 | 14x5 | 1 | 70 | 70 | 1791 | 40 | 30 | 42.9% | OK |

### `blast-mixer` (craft, target: `blast-compound`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 4x2 | 1 | 8 | 8 | 61 | 4 | 4 | 50.0% | OK |
| 2 | 4x2 | 2 | 16 | 19.2 | 122 | 8 | 11.2 | 58.3% | OK |
| 3 | 4x2 | 3 | 24 | 34.56 | 183 | 12 | 22.56 | 65.3% | OK |
| 4 | 6x7 | 1 | 42 | 42 | 535 | 16 | 26 | 61.9% | OK |
| 5 | 7x8 | 1 | 56 | 56 | 939 | 20 | 36 | 64.3% | OK |
| 6 | 12x5 | 1 | 60 | 60 | 363 | 24 | 36 | 60.0% | OK |
| 10 | 16x5 | 1 | 80 | 80 | 1087 | 40 | 40 | 50.0% | OK |

### `pulverizer` (craft, target: `sand`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 2x2 | 1 | 4 | 4 | 65 | 1 | 3 | 75.0% | OK |
| 2 | 7x2 | 1 | 14 | 14 | 365 | 2 | 12 | 85.7% | OK |
| 3 | 6x3 | 1 | 18 | 18 | 201 | 3 | 15 | 83.3% | OK |
| 4 | 6x3 | 1 | 18 | 18 | 256 | 4 | 14 | 77.8% | OK |
| 5 | 6x6 | 1 | 36 | 36 | 769 | 5 | 31 | 86.1% | OK |
| 6 | 5x7 | 1 | 35 | 35 | 897 | 6 | 29 | 82.9% | OK |
| 10 | 6x3 | 3 | 54 | 77.76 | 768 | 12 | 65.76 | 84.6% | OK |

### `phase-weaver` (craft, target: `phase-fabric`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 4x2 | 1 | 8 | 8 | 338 | 4 | 4 | 50.0% | OK |
| 2 | 4x2 | 2 | 16 | 19.2 | 676 | 8 | 11.2 | 58.3% | OK |
| 3 | 4x2 | 3 | 24 | 34.56 | 1014 | 12 | 22.56 | 65.3% | OK |
| 4 | 4x2 | 4 | 32 | 55.296 | 1352 | 16 | 39.296 | 71.1% | OK |
| 5 | 7x8 | 1 | 56 | 56 | 2457 | 20 | 36 | 64.3% | OK |
| 6 | 10x7 | 1 | 70 | 70 | 2823 | 24 | 46 | 65.7% | OK |
| 10 | 18x5 | 1 | 90 | 90 | 5268 | 48 | 42 | 46.7% | OK |

### `surge-smelter` (craft, target: `surge-alloy`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x3 | 1 | 15 | 15 | 243 | 9 | 6 | 40.0% | OK |
| 2 | 5x3 | 2 | 30 | 36 | 486 | 18 | 18 | 50.0% | OK |
| 3 | 5x3 | 3 | 45 | 64.8 | 729 | 27 | 37.8 | 58.3% | OK |
| 4 | 5x3 | 4 | 60 | 103.68 | 972 | 36 | 67.68 | 65.3% | OK |
| 5 | 5x3 | 5 | 75 | 155.52 | 1215 | 45 | 110.52 | 71.1% | OK |
| 6 | 8x8 | 2 | 128 | 153.6 | 2314 | 54 | 99.6 | 64.8% | OK |
| 10 | 10x11 | 2 | 220 | 264 | 5022 | 90 | 174 | 65.9% | OK |

### `plastanium-compressor` (craft, target: `plastanium`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 3x3 | 1 | 9 | 9 | 348 | 4 | 5 | 55.6% | OK |
| 2 | 5x3 | 1 | 15 | 15 | 729 | 8 | 7 | 46.7% | OK |
| 3 | 5x3 | 2 | 30 | 36 | 1458 | 16 | 20 | 55.6% | OK |
| 4 | 5x3 | 2 | 30 | 36 | 1458 | 16 | 20 | 55.6% | OK |
| 5 | 6x8 | 1 | 48 | 48 | 2011 | 20 | 28 | 58.3% | OK |
| 6 | 6x10 | 1 | 60 | 60 | 2479 | 24 | 36 | 60.0% | OK |
| 10 | 6x16 | 1 | 96 | 96 | 4119 | 40 | 56 | 58.3% | OK |

### `cryofluid-mixer` (craft, target: `cryofluid`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 3x3 | 1 | 9 | 9 | 183 | 4 | 5 | 55.6% | OK |
| 2 | 3x3 | 2 | 18 | 21.6 | 366 | 8 | 13.6 | 63.0% | OK |
| 3 | 3x3 | 3 | 27 | 38.88 | 549 | 12 | 26.88 | 69.1% | OK |
| 4 | 3x3 | 4 | 36 | 62.208 | 732 | 16 | 46.208 | 74.3% | OK |
| 5 | 3x3 | 5 | 45 | 93.312 | 915 | 20 | 73.312 | 78.6% | OK |
| 6 | 3x3 | 6 | 54 | 134.3693 | 1098 | 24 | 110.3693 | 82.1% | OK |
| 10 | 30x5 | 1 | 150 | 150 | 2108 | 40 | 110 | 73.3% | OK |

### `melter` (craft, target: `slag`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 2x2 | 1 | 4 | 4 | 124 | 1 | 3 | 75.0% | OK |
| 2 | 2x2 | 2 | 8 | 9.6 | 248 | 2 | 7.6 | 79.2% | OK |
| 3 | 2x2 | 3 | 12 | 17.28 | 372 | 3 | 14.28 | 82.6% | OK |
| 4 | 2x2 | 4 | 16 | 27.648 | 496 | 4 | 23.648 | 85.5% | OK |
| 5 | 2x2 | 5 | 20 | 41.472 | 620 | 5 | 36.472 | 87.9% | OK |
| 6 | 2x2 | 6 | 24 | 59.7197 | 744 | 6 | 53.7197 | 90.0% | OK |
| 10 | 7x5 | 1 | 35 | 35 | 1434 | 10 | 25 | 71.4% | OK |

### `spore-press` (craft, target: `oil`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 4x2 | 1 | 8 | 8 | 77 | 4 | 4 | 50.0% | OK |
| 2 | 4x2 | 2 | 16 | 19.2 | 154 | 8 | 11.2 | 58.3% | OK |
| 3 | 4x2 | 3 | 24 | 34.56 | 231 | 12 | 22.56 | 65.3% | OK |
| 4 | 4x2 | 4 | 32 | 55.296 | 308 | 16 | 39.296 | 71.1% | OK |
| 5 | 4x2 | 5 | 40 | 82.944 | 385 | 20 | 62.944 | 75.9% | OK |
| 6 | 4x2 | 6 | 48 | 119.4394 | 462 | 24 | 95.4394 | 79.9% | OK |
| 10 | 11x4 | 2 | 88 | 105.6 | 1174 | 40 | 65.6 | 62.1% | OK |

### `cultivator` (craft, target: `spore-pod`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 2x4 | 1 | 8 | 8 | 95 | 4 | 4 | 50.0% | OK |
| 2 | 2x4 | 2 | 16 | 19.2 | 190 | 8 | 11.2 | 58.3% | OK |
| 3 | 2x4 | 3 | 24 | 34.56 | 285 | 12 | 22.56 | 65.3% | OK |
| 4 | 5x6 | 1 | 30 | 30 | 335 | 16 | 14 | 46.7% | OK |
| 5 | 8x5 | 1 | 40 | 40 | 455 | 20 | 20 | 50.0% | OK |
| 6 | 8x6 | 1 | 48 | 48 | 503 | 24 | 24 | 50.0% | OK |
| 10 | 12x7 | 1 | 84 | 84 | 841 | 40 | 44 | 52.4% | OK |

### `coal-centrifuge` (craft, target: `coal`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 2x4 | 1 | 8 | 8 | 125 | 4 | 4 | 50.0% | OK |
| 2 | 2x4 | 2 | 16 | 19.2 | 250 | 8 | 11.2 | 58.3% | OK |
| 3 | 2x4 | 3 | 24 | 34.56 | 375 | 12 | 22.56 | 65.3% | OK |
| 4 | 5x6 | 1 | 30 | 30 | 455 | 16 | 14 | 46.7% | OK |
| 5 | 8x5 | 1 | 40 | 40 | 605 | 20 | 20 | 50.0% | OK |
| 6 | 6x4 | 2 | 48 | 57.6 | 760 | 24 | 33.6 | 58.3% | OK |
| 10 | 8x5 | 2 | 80 | 96 | 1210 | 40 | 56 | 58.3% | OK |

### `separator` (craft, target: `copper`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 4x3 | 1 | 12 | 12 | 118 | 4 | 8 | 66.7% | OK |
| 2 | 6x4 | 1 | 24 | 24 | 254 | 8 | 16 | 66.7% | OK |
| 3 | 10x3 | 1 | 30 | 30 | 312 | 12 | 18 | 60.0% | OK |
| 4 | 11x4 | 1 | 44 | 44 | 415 | 16 | 28 | 63.6% | OK |
| 5 | 13x4 | 1 | 52 | 52 | 572 | 20 | 32 | 61.5% | OK |
| 6 | 16x4 | 1 | 64 | 64 | 630 | 24 | 40 | 62.5% | OK |
| 10 | 13x4 | 2 | 104 | 124.8 | 1144 | 40 | 84.8 | 67.9% | OK |

### `disassembler` (craft, target: `thorium`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 7x4 | 1 | 28 | 28 | 412 | 9 | 19 | 67.9% | OK |
| 2 | 7x4 | 2 | 56 | 67.2 | 824 | 18 | 49.2 | 73.2% | OK |
| 3 | 7x4 | 3 | 84 | 120.96 | 1236 | 27 | 93.96 | 77.7% | OK |
| 4 | 7x4 | 4 | 112 | 193.536 | 1648 | 36 | 157.536 | 81.4% | OK |
| 5 | 7x7 | 3 | 147 | 211.68 | 2481 | 54 | 157.68 | 74.5% | OK |
| 6 | 10x5 | 3 | 150 | 216 | 3000 | 54 | 162 | 75.0% | OK |
| 10 | 7x7 | 6 | 294 | 731.5661 | 4962 | 108 | 623.5661 | 85.2% | OK |

### `water-extractor` (pump, target: `water`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 3x2 | 1 | 6 | 6 | 131 | 4 | 2 | 33.3% | OK |
| 2 | 5x2 | 1 | 10 | 10 | 251 | 8 | 2 | 20.0% | OK |
| 3 | 4x5 | 1 | 20 | 20 | 380 | 12 | 8 | 40.0% | OK |
| 4 | 5x2 | 2 | 20 | 24 | 502 | 16 | 8 | 33.3% | OK |
| 5 | 5x2 | 3 | 30 | 43.2 | 753 | 24 | 19.2 | 44.4% | OK |
| 6 | 5x2 | 3 | 30 | 43.2 | 753 | 24 | 19.2 | 44.4% | OK |
| 10 | 5x2 | 5 | 50 | 103.68 | 1255 | 40 | 63.68 | 61.4% | OK |

### `combustion-generator:coal` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 1x3 | 1 | 3 | 3 | 49 | 1 | 2 | 66.7% | OK |
| 2 | 2x3 | 1 | 6 | 6 | 97 | 2 | 4 | 66.7% | OK |
| 3 | 3x3 | 1 | 9 | 9 | 143 | 3 | 6 | 66.7% | OK |
| 4 | 3x3 | 1 | 9 | 9 | 183 | 4 | 5 | 55.6% | OK |
| 5 | 5x3 | 1 | 15 | 15 | 232 | 5 | 10 | 66.7% | OK |
| 6 | 5x3 | 1 | 15 | 15 | 272 | 6 | 9 | 60.0% | OK |
| 10 | 8x3 | 1 | 24 | 24 | 455 | 10 | 14 | 58.3% | OK |

### `combustion-generator:spore-pod` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 1x3 | 1 | 3 | 3 | 49 | 1 | 2 | 66.7% | OK |
| 2 | 2x3 | 1 | 6 | 6 | 97 | 2 | 4 | 66.7% | OK |
| 3 | 3x3 | 1 | 9 | 9 | 143 | 3 | 6 | 66.7% | OK |
| 4 | 3x3 | 1 | 9 | 9 | 183 | 4 | 5 | 55.6% | OK |
| 5 | 5x3 | 1 | 15 | 15 | 232 | 5 | 10 | 66.7% | OK |
| 6 | 5x3 | 1 | 15 | 15 | 272 | 6 | 9 | 60.0% | OK |
| 10 | 8x3 | 1 | 24 | 24 | 455 | 10 | 14 | 58.3% | OK |

### `combustion-generator:pyratite` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 1x3 | 1 | 3 | 3 | 49 | 1 | 2 | 66.7% | OK |
| 2 | 2x3 | 1 | 6 | 6 | 97 | 2 | 4 | 66.7% | OK |
| 3 | 3x3 | 1 | 9 | 9 | 143 | 3 | 6 | 66.7% | OK |
| 4 | 3x3 | 1 | 9 | 9 | 183 | 4 | 5 | 55.6% | OK |
| 5 | 5x3 | 1 | 15 | 15 | 232 | 5 | 10 | 66.7% | OK |
| 6 | 5x3 | 1 | 15 | 15 | 272 | 6 | 9 | 60.0% | OK |
| 10 | 8x3 | 1 | 24 | 24 | 455 | 10 | 14 | 58.3% | OK |

### `steam-generator:coal` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 2x4 | 1 | 8 | 8 | 145 | 4 | 4 | 50.0% | OK |
| 2 | 4x4 | 1 | 16 | 16 | 298 | 8 | 8 | 50.0% | OK |
| 3 | 6x4 | 1 | 24 | 24 | 446 | 12 | 12 | 50.0% | OK |
| 4 | 8x4 | 1 | 32 | 32 | 594 | 16 | 16 | 50.0% | OK |
| 5 | 11x4 | 1 | 44 | 44 | 759 | 20 | 24 | 54.5% | OK |
| 6 | 7x7 | 1 | 49 | 49 | 890 | 24 | 25 | 51.0% | OK |
| 10 | 11x7 | 1 | 77 | 77 | 1499 | 40 | 37 | 48.1% | OK |

### `steam-generator:spore-pod` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 2x4 | 1 | 8 | 8 | 145 | 4 | 4 | 50.0% | OK |
| 2 | 4x4 | 1 | 16 | 16 | 298 | 8 | 8 | 50.0% | OK |
| 3 | 6x4 | 1 | 24 | 24 | 446 | 12 | 12 | 50.0% | OK |
| 4 | 8x4 | 1 | 32 | 32 | 594 | 16 | 16 | 50.0% | OK |
| 5 | 11x4 | 1 | 44 | 44 | 759 | 20 | 24 | 54.5% | OK |
| 6 | 7x7 | 1 | 49 | 49 | 890 | 24 | 25 | 51.0% | OK |
| 10 | 11x7 | 1 | 77 | 77 | 1499 | 40 | 37 | 48.1% | OK |

### `steam-generator:pyratite` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 2x4 | 1 | 8 | 8 | 145 | 4 | 4 | 50.0% | OK |
| 2 | 4x4 | 1 | 16 | 16 | 298 | 8 | 8 | 50.0% | OK |
| 3 | 6x4 | 1 | 24 | 24 | 446 | 12 | 12 | 50.0% | OK |
| 4 | 8x4 | 1 | 32 | 32 | 594 | 16 | 16 | 50.0% | OK |
| 5 | 11x4 | 1 | 44 | 44 | 759 | 20 | 24 | 54.5% | OK |
| 6 | 7x7 | 1 | 49 | 49 | 890 | 24 | 25 | 51.0% | OK |
| 10 | 11x7 | 1 | 77 | 77 | 1499 | 40 | 37 | 48.1% | OK |

### `differential-generator` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 4x3 | 1 | 12 | 12 | 347 | 9 | 3 | 25.0% | OK |
| 2 | 4x3 | 2 | 24 | 28.8 | 694 | 18 | 10.8 | 37.5% | OK |
| 3 | 4x3 | 3 | 36 | 51.84 | 1041 | 27 | 24.84 | 47.9% | OK |
| 4 | 4x3 | 4 | 48 | 82.944 | 1388 | 36 | 46.944 | 56.6% | OK |
| 5 | 4x3 | 5 | 60 | 124.416 | 1735 | 45 | 79.416 | 63.8% | OK |
| 6 | 10x9 | 1 | 90 | 90 | 2150 | 54 | 36 | 40.0% | OK |
| 10 | 16x9 | 1 | 144 | 144 | 3582 | 90 | 54 | 37.5% | OK |

### `rtg-generator:thorium` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 3x2 | 1 | 6 | 6 | 334 | 4 | 2 | 33.3% | OK |
| 2 | 3x2 | 2 | 12 | 14.4 | 668 | 8 | 6.4 | 44.4% | OK |
| 3 | 3x2 | 3 | 18 | 25.92 | 1002 | 12 | 13.92 | 53.7% | OK |
| 4 | 5x5 | 1 | 25 | 25 | 1329 | 16 | 9 | 36.0% | OK |
| 5 | 7x5 | 1 | 35 | 35 | 1663 | 20 | 15 | 42.9% | OK |
| 6 | 7x5 | 1 | 35 | 35 | 1988 | 24 | 11 | 31.4% | OK |
| 10 | 11x5 | 1 | 55 | 55 | 3314 | 40 | 15 | 27.3% | OK |

### `rtg-generator:phase-fabric` (power, target: `power`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 3x2 | 1 | 6 | 6 | 334 | 4 | 2 | 33.3% | OK |
| 2 | 3x2 | 2 | 12 | 14.4 | 668 | 8 | 6.4 | 44.4% | OK |
| 3 | 3x2 | 3 | 18 | 25.92 | 1002 | 12 | 13.92 | 53.7% | OK |
| 4 | 5x5 | 1 | 25 | 25 | 1329 | 16 | 9 | 36.0% | OK |
| 5 | 7x5 | 1 | 35 | 35 | 1663 | 20 | 15 | 42.9% | OK |
| 6 | 7x5 | 1 | 35 | 35 | 1988 | 24 | 11 | 31.4% | OK |
| 10 | 11x5 | 1 | 55 | 55 | 3314 | 40 | 15 | 27.3% | OK |

### `ground-factory:dagger` (unit, target: `dagger`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x6 | 1 | 30 | 30 | 340 | 9 | 21 | 70.0% | OK |
| 2 | 5x6 | 2 | 60 | 72 | 680 | 18 | 54 | 75.0% | OK |
| 3 | 5x6 | 3 | 90 | 129.6 | 1020 | 27 | 102.6 | 79.2% | OK |
| 4 | 5x6 | 4 | 120 | 207.36 | 1360 | 36 | 171.36 | 82.6% | OK |
| 5 | 5x6 | 5 | 150 | 311.04 | 1700 | 45 | 266.04 | 85.5% | OK |
| 6 | 5x6 | 6 | 180 | 447.8976 | 2040 | 54 | 393.8976 | 87.9% | OK |
| 10 | 5x6 | 10 | 300 | 1547.9341 | 3400 | 90 | 1457.9341 | 94.2% | OK |

### `ground-factory:crawler` (unit, target: `crawler`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x6 | 1 | 30 | 30 | 340 | 9 | 21 | 70.0% | OK |
| 2 | 5x6 | 2 | 60 | 72 | 680 | 18 | 54 | 75.0% | OK |
| 3 | 5x6 | 3 | 90 | 129.6 | 1020 | 27 | 102.6 | 79.2% | OK |
| 4 | 5x6 | 4 | 120 | 207.36 | 1360 | 36 | 171.36 | 82.6% | OK |
| 5 | 5x6 | 5 | 150 | 311.04 | 1700 | 45 | 266.04 | 85.5% | OK |
| 6 | 5x6 | 6 | 180 | 447.8976 | 2040 | 54 | 393.8976 | 87.9% | OK |
| 10 | 5x6 | 10 | 300 | 1547.9341 | 3400 | 90 | 1457.9341 | 94.2% | OK |

### `ground-factory:nova` (unit, target: `nova`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 6x5 | 1 | 30 | 30 | 364 | 9 | 21 | 70.0% | OK |
| 2 | 6x5 | 2 | 60 | 72 | 728 | 18 | 54 | 75.0% | OK |
| 3 | 6x5 | 3 | 90 | 129.6 | 1092 | 27 | 102.6 | 79.2% | OK |
| 4 | 6x5 | 4 | 120 | 207.36 | 1456 | 36 | 171.36 | 82.6% | OK |
| 5 | 6x5 | 5 | 150 | 311.04 | 1820 | 45 | 266.04 | 85.5% | OK |
| 6 | 6x5 | 6 | 180 | 447.8976 | 2184 | 54 | 393.8976 | 87.9% | OK |
| 10 | 6x5 | 10 | 300 | 1547.9341 | 3640 | 90 | 1457.9341 | 94.2% | OK |

### `air-factory:flare` (unit, target: `flare`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x4 | 1 | 20 | 20 | 210 | 9 | 11 | 55.0% | OK |
| 2 | 5x4 | 2 | 40 | 48 | 420 | 18 | 30 | 62.5% | OK |
| 3 | 5x4 | 3 | 60 | 86.4 | 630 | 27 | 59.4 | 68.8% | OK |
| 4 | 5x4 | 4 | 80 | 138.24 | 840 | 36 | 102.24 | 74.0% | OK |
| 5 | 5x4 | 5 | 100 | 207.36 | 1050 | 45 | 162.36 | 78.3% | OK |
| 6 | 5x4 | 6 | 120 | 298.5984 | 1260 | 54 | 244.5984 | 81.9% | OK |
| 10 | 5x4 | 10 | 200 | 1031.9561 | 2100 | 90 | 941.9561 | 91.3% | OK |

### `air-factory:mono` (unit, target: `mono`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x6 | 1 | 30 | 30 | 280 | 9 | 21 | 70.0% | OK |
| 2 | 5x6 | 2 | 60 | 72 | 560 | 18 | 54 | 75.0% | OK |
| 3 | 5x6 | 3 | 90 | 129.6 | 840 | 27 | 102.6 | 79.2% | OK |
| 4 | 5x6 | 4 | 120 | 207.36 | 1120 | 36 | 171.36 | 82.6% | OK |
| 5 | 5x6 | 5 | 150 | 311.04 | 1400 | 45 | 266.04 | 85.5% | OK |
| 6 | 5x6 | 6 | 180 | 447.8976 | 1680 | 54 | 393.8976 | 87.9% | OK |
| 10 | 5x6 | 10 | 300 | 1547.9341 | 2800 | 90 | 1457.9341 | 94.2% | OK |

### `naval-factory:risso` (unit, target: `risso`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x5 | 1 | 25 | 25 | 435 | 9 | 16 | 64.0% | OK |
| 2 | 5x5 | 2 | 50 | 60 | 870 | 18 | 42 | 70.0% | OK |
| 3 | 5x5 | 3 | 75 | 108 | 1305 | 27 | 81 | 75.0% | OK |
| 4 | 5x5 | 4 | 100 | 172.8 | 1740 | 36 | 136.8 | 79.2% | OK |
| 5 | 5x5 | 5 | 125 | 259.2 | 2175 | 45 | 214.2 | 82.6% | OK |
| 6 | 5x5 | 6 | 150 | 373.248 | 2610 | 54 | 319.248 | 85.5% | OK |
| 10 | 5x5 | 10 | 250 | 1289.9451 | 4350 | 90 | 1199.9451 | 93.0% | OK |

### `naval-factory:retusa` (unit, target: `retusa`)

| Machines | WxH | Copies | Tiles | Score | Cost | Machine Tiles | Non-Machine Score | Non-Machine % | Status |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 5x5 | 1 | 25 | 25 | 435 | 9 | 16 | 64.0% | OK |
| 2 | 5x5 | 2 | 50 | 60 | 870 | 18 | 42 | 70.0% | OK |
| 3 | 5x5 | 3 | 75 | 108 | 1305 | 27 | 81 | 75.0% | OK |
| 4 | 5x5 | 4 | 100 | 172.8 | 1740 | 36 | 136.8 | 79.2% | OK |
| 5 | 5x5 | 5 | 125 | 259.2 | 2175 | 45 | 214.2 | 82.6% | OK |
| 6 | 5x5 | 6 | 150 | 373.248 | 2610 | 54 | 319.248 | 85.5% | OK |
| 10 | 5x5 | 10 | 250 | 1289.9451 | 4350 | 90 | 1199.9451 | 93.0% | OK |

## Hand-Decoded Blueprint Checks

- **`silicon-smelter`** (1 machines): decoded `.msch` header `4x2` (5 tile entries per copy, 1 copies -> 8 bounding tiles, 4 machine tiles). Buildings per copy: {"silicon-smelter":1,"conveyor":3,"power-node":1}. Matches reported `4x2`, `tiles=8`, `machineTiles=4`.
- **`surge-smelter`** (3 machines): decoded `.msch` header `5x3` (7 tile entries per copy, 3 copies -> 45 bounding tiles, 27 machine tiles). Buildings per copy: {"surge-smelter":1,"conveyor":5,"power-node":1}. Matches reported `5x3`, `tiles=45`, `machineTiles=27`.
- **`chain-cryofluid`**: decoded `.msch` header `6x3` (6 tile entries per copy, 1 copies -> 18 bounding tiles, 12 machine tiles). Buildings per copy: {"water-extractor":2,"cryofluid-mixer":1,"conveyor":1,"pulse-conduit":1,"power-node":1}. Matches reported `6x3`, `tiles=18`, `machineTiles=12`.
