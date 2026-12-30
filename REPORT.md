FINISHED: every part has a result, all computed. From the 7x4 up nothing is proved to run; no 42-tile print for eight was found.

Branch claude/bend2-check, from bbeffe1. "Exact" below is a complete computer check, "searched" is a search that found no
failure. Both are computed, not proved. sim2 is explore/sim2, brought in from claude/bend-blocks 7906655.

## Proved
One file, `bend FILE --verdict` printed ALL PROOFS CHECK (Bend 2.0.41, Lean 4.34.0, both sums checked), no open arguments:
- tests/model/tenprint.bend: for the ten-smelter print `row()` of area 60 and cost 1092, `tiles_fit : Table.Tiles(10n, row())`,
  `lit : Table.Lit(10n, row())` (all ten have power at any supply), `sound : Table.Sound(row())` (Law.legal comes down to the
  rates), `apart : Table.Apart(row())`. Not that it runs (Law.runs, Law.keeps). No file under model/ was changed.

## 1. Uneven supply, prints of model/Table.bend (computed)

| print | full rate | below full rate (10 to 97 %) |
| --- | --- | --- |
| 4x2, 2x6 cost 127 | PASS, exact | searched, both timings (the 4x2 only at 80 %) |
| 6x3 cost 185 | PASS, exact | searched |
| 6x4 cost 277 | PASS, exact | searched |
| 7x4, 7x5, 8x5, 9x5, 10x5 | searched, both timings, tiles as in the table and reversed | searched |
| 8x4 at 7.95/s | searched, both timings, tiles as in the table | searched |

- Exact: every update order, neighbor order and both timings, but only for full speed. It says nothing about lower rates.
- Search: 100 beams at full rate, 40 below, each with a random neighbor order. Few of the billions of orders; no proof.
- `split` now follows phase conveyors and bridges. It can't decide the prints from the 7x4 on: they have unloaders of
  other kinds, junctions or routers. No print of the table failed, so none needs a replacement.
- Fault in sim2, fixed in 1c01056 with a test (slow_supply_gets_in): an inlet that is an unlinked phase conveyor got a belt
  outside at 11 items a second or less, the law always gives it a phase conveyor. Such an inlet: sand of the 6x4, 7x4, 8x4, 7x5
  and 8x5 (matters up to 5.5 silicon a second); coal and sand of the 9x5, 10x5 and the 10x6 (up to 11). The 4x2, 2x6 and 6x3
  have none. No full-rate or exact result rests on it. 20 searches below full rate did, all said FAILS; run again, all 20
  find no failure (explore/check/results/search-low.txt). List: explore/sim2/irregular/README.md.

## 2. The 10x5 at more supply (computed; `sim2 drift`, Float timing, all 9,172,942,848 orders)

All five open settings are through, 100 million ticks an order, no smelter pauses in the second half of any. Last pause:
by belt 1.2: tick 840, 1.05: 1080, 1.02: 2040; direct 1.05: 1080, 1.02: 2040. The settings done earlier ran 10 billion ticks; these
have only 4 runs each of 1 billion on top, also clean. Repeat: explore/check/drift.sh. Output: explore/check/results/drift.

## 3. tests/model-blockfile.mjs

The fixture of the 6x4 has a supply tile at x = -1. The test handed that to compiled Bend as a Nat, which counts down for ever.
Now the fixture is moved until no tile is negative, and a negative number is an error. 12 of 12 pass, none skipped, with the
game's v160.9 server jar, on Node 24 and 26.

## 4. Ten smelters, and eight in 42 tiles (computed)

- Ten: explore/check/prints/k10-10x6.json, 60 tiles, cost 1092 (k10-10x6-exact of claude/bend-pattern2 725757a). At 15/s no
  failure with 400 beams in each timing and two more seeds in Nominal, tiles in the file's order, which is the law's; also none
  at 1.5 to 14.55/s. KEEP THAT ORDER: with the tiles reversed a supply stops one smelter for ever in Nominal timing (13.5/s).
  tests/model/tenprint.bend has the row to copy into a table.
- The two other 10x6 prints fail at 15/s (tests/fixtures/banks/tricks/k10-10x6.json and k10-10x6-cost994.json of c07d22f).
- Eight in 7x6: none found. k8-7x6-6 and -1 of 4d89ff7 give about 10.4/s for ever. That branch had titanium belts behind the
  outlets, the law has plain ones. All 40 layouts its complete search left, with all 15 choices of their outlet tiles, fail at 10.55/s
  (explore/check/results/k8-7x6-outlets.txt). A print that only works with plain belts would have been missed.

## Missing, and where to go on

- An exact check for prints with free unloaders, junctions and routers (explore/sim2/src/split.rs), and for rates below full.
- A proof that the ten-smelter print runs. Bigger tests: explore/check/search.sh, explore/check/swap (changes blocks of a print).

Checks run on the final code: `cargo test --release` in explore/sim2, 14 of 14; the block file test; the verdict above.
