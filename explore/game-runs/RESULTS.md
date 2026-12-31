# Real-game runs of the named silicon prints (Mindustry v160.9)

Tested on `archlinux` against `vendor/server-release.jar` (Mindustry v160.9) using [RunPrint.java](RunPrint.java) and [run.sh](run.sh).
Each run warms up for 2 game minutes (7,200 ticks) and measures for 10 game minutes (36,000 ticks), checking:
- Silicon/s leaving through all marked outlets during the 10-minute measurement window (`measured rate`) and during the final minute (`last_min_rate`).
- Any coal, sand, or other non-silicon item leaving through any outlet across the full 12-minute run (`leak`).
- Power connectivity of all powered blocks (excluding unlinked receiving `phase-conveyor` inlets, which require no power in Mindustry).

Supply modes:
- `exact`: `rate` coal/s and `2 * rate` sand/s.
- `plenty`: `2 * rate` coal/s and `4 * rate` sand/s (capped at 1 item/tick offer when saturated; at half-rate `plenty`, input equals `maxRate`, so the print runs at `maxRate`).

## Summary

All **100 / 100** runs passed (5 prints × 2 rates × 2 supply levels × 5 placement orders), with **0 leaks**, **0 unpowered** blocks, and **no jams**:
- `1-4x2` (`Table.one()`): 1.5000/s at top rate (1.5/s), 0.7500/s at half rate (`exact`), 1.5000/s at half rate (`plenty`).
- `2-2x6` (`Table.two()`): 3.0000/s at top rate (3.0/s), 1.5000/s at half rate (`exact`), 3.0000/s at half rate (`plenty`).
- `3-6x3` (`ThreeGood.three()`): 4.5000/s at top rate (4.5/s), 2.2500/s at half rate (`exact`), 4.5000/s at half rate (`plenty`).
- `4-6x4` (`FourPrint.four()`): 6.0000/s at top rate (6.0/s), 3.0000/s at half rate (`exact`), 6.0000/s at half rate (`plenty`).
- `5-7x4` (`FiveBelt.five()`): 7.5000/s at top rate (7.5/s), 3.7467–3.7500/s at half rate (`exact`, within 2 items / 0.09% boundary quantization over 600s), 7.5000/s at half rate (`plenty`).

## What was not run

- Exhaustive neighbor-order (`proximity`) or unloader-counter permutations (only the 5 placement orders `listed`, `reversed`, `rand:1`, `rand:2`, `rand:3` were run).
- Long-clock runs past `2^24` ticks (77.7+ game hours) for 32-bit float clock coarsening.
- Intermediate rates between half and top rate, or transient skew/recovery runs.

## Results

| print | rate | supply | order | measured rate | leak | verdict |
| --- | ---: | --- | --- | ---: | --- | --- |
| 1-4x2 | 1.50 | exact | listed | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | exact | reversed | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | exact | rand:1 | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | exact | rand:2 | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | exact | rand:3 | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | plenty | listed | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | plenty | reversed | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | plenty | rand:1 | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | plenty | rand:2 | 1.5000/s | 0 | PASS |
| 1-4x2 | 1.50 | plenty | rand:3 | 1.5000/s | 0 | PASS |
| 1-4x2 | 0.75 | exact | listed | 0.7500/s | 0 | PASS |
| 1-4x2 | 0.75 | exact | reversed | 0.7500/s | 0 | PASS |
| 1-4x2 | 0.75 | exact | rand:1 | 0.7500/s | 0 | PASS |
| 1-4x2 | 0.75 | exact | rand:2 | 0.7500/s | 0 | PASS |
| 1-4x2 | 0.75 | exact | rand:3 | 0.7500/s | 0 | PASS |
| 1-4x2 | 0.75 | plenty | listed | 1.5000/s | 0 | PASS |
| 1-4x2 | 0.75 | plenty | reversed | 1.5000/s | 0 | PASS |
| 1-4x2 | 0.75 | plenty | rand:1 | 1.5000/s | 0 | PASS |
| 1-4x2 | 0.75 | plenty | rand:2 | 1.5000/s | 0 | PASS |
| 1-4x2 | 0.75 | plenty | rand:3 | 1.5000/s | 0 | PASS |
| 2-2x6 | 3.00 | exact | listed | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | exact | reversed | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | exact | rand:1 | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | exact | rand:2 | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | exact | rand:3 | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | plenty | listed | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | plenty | reversed | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | plenty | rand:1 | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | plenty | rand:2 | 3.0000/s | 0 | PASS |
| 2-2x6 | 3.00 | plenty | rand:3 | 3.0000/s | 0 | PASS |
| 2-2x6 | 1.50 | exact | listed | 1.5000/s | 0 | PASS |
| 2-2x6 | 1.50 | exact | reversed | 1.5000/s | 0 | PASS |
| 2-2x6 | 1.50 | exact | rand:1 | 1.5000/s | 0 | PASS |
| 2-2x6 | 1.50 | exact | rand:2 | 1.5000/s | 0 | PASS |
| 2-2x6 | 1.50 | exact | rand:3 | 1.5000/s | 0 | PASS |
| 2-2x6 | 1.50 | plenty | listed | 3.0000/s | 0 | PASS |
| 2-2x6 | 1.50 | plenty | reversed | 3.0000/s | 0 | PASS |
| 2-2x6 | 1.50 | plenty | rand:1 | 3.0000/s | 0 | PASS |
| 2-2x6 | 1.50 | plenty | rand:2 | 3.0000/s | 0 | PASS |
| 2-2x6 | 1.50 | plenty | rand:3 | 3.0000/s | 0 | PASS |
| 3-6x3 | 4.50 | exact | listed | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | exact | reversed | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | exact | rand:1 | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | exact | rand:2 | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | exact | rand:3 | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | plenty | listed | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | plenty | reversed | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | plenty | rand:1 | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | plenty | rand:2 | 4.5000/s | 0 | PASS |
| 3-6x3 | 4.50 | plenty | rand:3 | 4.5000/s | 0 | PASS |
| 3-6x3 | 2.25 | exact | listed | 2.2500/s | 0 | PASS |
| 3-6x3 | 2.25 | exact | reversed | 2.2500/s | 0 | PASS |
| 3-6x3 | 2.25 | exact | rand:1 | 2.2500/s | 0 | PASS |
| 3-6x3 | 2.25 | exact | rand:2 | 2.2500/s | 0 | PASS |
| 3-6x3 | 2.25 | exact | rand:3 | 2.2500/s | 0 | PASS |
| 3-6x3 | 2.25 | plenty | listed | 4.5000/s | 0 | PASS |
| 3-6x3 | 2.25 | plenty | reversed | 4.5000/s | 0 | PASS |
| 3-6x3 | 2.25 | plenty | rand:1 | 4.5000/s | 0 | PASS |
| 3-6x3 | 2.25 | plenty | rand:2 | 4.5000/s | 0 | PASS |
| 3-6x3 | 2.25 | plenty | rand:3 | 4.5000/s | 0 | PASS |
| 4-6x4 | 6.00 | exact | listed | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | exact | reversed | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | exact | rand:1 | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | exact | rand:2 | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | exact | rand:3 | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | plenty | listed | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | plenty | reversed | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | plenty | rand:1 | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | plenty | rand:2 | 6.0000/s | 0 | PASS |
| 4-6x4 | 6.00 | plenty | rand:3 | 6.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | exact | listed | 3.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | exact | reversed | 3.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | exact | rand:1 | 3.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | exact | rand:2 | 3.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | exact | rand:3 | 3.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | plenty | listed | 6.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | plenty | reversed | 6.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | plenty | rand:1 | 6.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | plenty | rand:2 | 6.0000/s | 0 | PASS |
| 4-6x4 | 3.00 | plenty | rand:3 | 6.0000/s | 0 | PASS |
| 5-7x4 | 7.50 | exact | listed | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | exact | reversed | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | exact | rand:1 | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | exact | rand:2 | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | exact | rand:3 | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | plenty | listed | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | plenty | reversed | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | plenty | rand:1 | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | plenty | rand:2 | 7.5000/s | 0 | PASS |
| 5-7x4 | 7.50 | plenty | rand:3 | 7.5000/s | 0 | PASS |
| 5-7x4 | 3.75 | exact | listed | 3.7483/s | 0 | PASS |
| 5-7x4 | 3.75 | exact | reversed | 3.7500/s | 0 | PASS |
| 5-7x4 | 3.75 | exact | rand:1 | 3.7500/s | 0 | PASS |
| 5-7x4 | 3.75 | exact | rand:2 | 3.7467/s | 0 | PASS |
| 5-7x4 | 3.75 | exact | rand:3 | 3.7500/s | 0 | PASS |
| 5-7x4 | 3.75 | plenty | listed | 7.5000/s | 0 | PASS |
| 5-7x4 | 3.75 | plenty | reversed | 7.5000/s | 0 | PASS |
| 5-7x4 | 3.75 | plenty | rand:1 | 7.5000/s | 0 | PASS |
| 5-7x4 | 3.75 | plenty | rand:2 | 7.5000/s | 0 | PASS |
| 5-7x4 | 3.75 | plenty | rand:3 | 7.5000/s | 0 | PASS |
