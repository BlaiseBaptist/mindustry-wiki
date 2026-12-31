FINISHED. Silicon up to 7.5 a second comes from the table: up to 4.5 proved the best, up to 6 proved to keep its rate, up to 7.5 tested.

# What the calculator does now
| silicon a second | before this branch | now | shown as |
| --- | --- | --- | --- |
| up to 1.5 | 4x2, score 8 | the same | Proved the best |
| 1.5 to 3 | up to 2 copies of 4x2, score 19.2 | 2x6, score 12 | Proved the best |
| 3 to 4.5 | up to 3 copies of 4x2, score 34.56 | 6x3, score 18 | Proved the best |
| 4.5 to 6 | at 6: 6x7, score 42 | 6x4, score 24, cost 310 | Proved to keep its rate, not proved the best |
| 6 to 7.5 | at 7.5: 7x7, score 49 | 7x4, score 28 | Tested |
| more, or anything else | generator | the same generator | Not proved |

- Limits shown beside each blueprint: the score is what is proved, not the cost; for the 6x3 also that blueprints with large power nodes are not compared. The table applies without overdrive, vault, generators or a second product. Every print has its own small power node.
- **Bridges without a link.** Both encoders wrote "no link", so the game linked such an end to the next bridge the player built in line. Now every file, for every recipe and also from the map's drill planner, stores a link to a tile 1000 right and 1000 up. The game itself saves such an end as a link to the map's tile -1,-1. I store another point: the game's one depends on where the print stood, and BlockFile would move the layout to keep it from being negative. To the game both are the same, a link that is not -1 and never valid.
- **Preview.** Small prints are drawn at up to 48 pixels a tile (14 before) as far as the width allows, with the labels outside the print beside their port. On a narrow screen side labels stand upright.
- **Other recipes.** One file for each recipe in `gen/prints/`, each row with a `status` and `on`; `gen/prints/README.md` has the format. The build stops if a status says more than the row's laws, ranges overlap or a file mixes recipes. Only silicon is there and switched on.

![Before, 6 a second](explore/wiring/shots/before-6.png)
![After, 6 a second](explore/wiring/shots/after-6.png)
Before and after for 3, 4.5, graphite and a phone: `explore/wiring/shots`.

# Proved (Bend), no open argument unless named
- `WiringBytes.encoded_4x2`, `encoded_2x6`, `encoded_6x3`, `encoded_6x4`: `BlockFile.encode` of each layout is the byte list there. A test compares the lists with the table.
- `WiringFiles.best_file_4x2` (0 < w <= 3/2), `best_file_2x6` (3/2 < w <= 3), `best_file_6x3` (3 < w <= 9/2): for every coal c >= w and sand s >= 2w the file, in one copy, meets `Rule.works`, and no file in any number of copies that does has a lower score, or the same with fewer copies. The 6x3 lost its open argument through `RuleLeak.no_tight`, as in `RuleClosed`.
- `WiringFile4.file_6x4_serves` (9/2 < w <= 6): the 6x4 file reads as a layout whose paste, in one copy, meets `Rule.works`. `WiringBytes.pasted_6x4`: that paste is `FourPrint.four`, with its phase conveyors unlinked.
- `WiringFile4.best_file_6x4`: and no file is better than 24 tiles in one copy. **Open argument** `last: Flow.Last()`, so the calculator doesn't claim it.

# Not proved
- The 7x4: neither its rate nor that it is the best.
- Large power nodes: for one and two smelters they can't win by counting tiles (by hand, not in Bend). For the 6x3 claude/bend2-largenode has a result that is not checked yet; when it is, put its reason into `without` in `gen/prints/silicon.json`.
- Cost, for every row. A 6x4 for 277 items (against 310) passed its tests, and so did a 12-tile print for 126 (against 127).
- That the game treats an unlinked end as BlockPlace says is read from the game's code and tested, not proved.

# Tested
- `npm test`: 216 of 216 (5 new). Rust: all pass, 1 new.
- `explore/wiring/links.mjs`, all 255 requests of `explore/baseline` (every recipe and size, all chains), 352 files: 196 had an open bridge end, and in 39 the game would have linked two ends of the same print. Now none. `tests/bridge-links.test.mjs` repeats it for every recipe in two sizes.
- `explore/wiring/paste.mjs`, the same 352 files pasted twice side by side by a player in the real game (v160.9): before, 53 got links that are not in the file; now 0.
- 6x4 and 7x4 with these links in `RunPrint` (real game): 6.0 and 7.5 a second in 2 build orders, nothing leaked. It prints FAIL(unpowered) because it knows an unlinked end only by link -1; such an end needs no power.
- `explore/wiring/compare.mjs` with the last state of this branch (a4cb4e1): 3417 requests. 3352 give the generator the same input; the other 65 are answered by the table (silicon alone, up to 7.5), none with a worse score, and up to 4.5 with the same file as before. Every 40th request (86) was also compared in full: 84 the same apart from the links to nowhere, 2 from the table with unchanged files.
- `explore/wiring/baseline.mjs` with `explore/baseline/results.json`: 240 of 245 the same in size, copies, buildings and, where stored, bytes apart from those links; the other five are silicon with 1 to 5 machines.

# Verdicts
Seen on the final texts, ALL PROOFS CHECK: WiringBytes, WiringFour, WiringFile4, WiringFiles, tests/model/wiringfiles (WiringSix is checked as an import of these). Up to 7.5 minutes and most of 15 GB each. `explore/wiring/verify.txt` lists the files. Run them one at a time.
