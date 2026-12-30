FINISHED. The calculator hands out the proved silicon blueprints; the row for 3 to 4.5 a second is wired up but shown as "Tested".

# What changed
- Silicon alone on Serpulo, up to 4.5 a second, now gets one copy of a named print, byte for byte as the Bend writer makes it. Before and after:

| silicon a second | before | now | shown as |
| --- | --- | --- | --- |
| up to 1.5 | 4x2, score 8 | 4x2, score 8 | Proved the best |
| 1.5 to 3 | up to 2 copies of 4x2, score 19.2 | 2x6, score 12 | Proved the best |
| 3 to 4.5 | up to 3 copies of 4x2, score 34.56 | 6x3, score 18 | Tested |
| more, or anything else | generator | the same generator | Not proved |

- Every blueprint has a badge and says what is proved and what isn't. "Which blueprints are proved the best?" lists the table. No tiled file is offered for a print from the table.
- `gen/prints/*.json` is the one table, one file for each group of recipes. `gen/prints/README.md` gives the format, how to turn a row on and how to add one (`explore/wiring/row.mjs` makes a row from a fixture). The five graphite prints of claude/bend2-graphite (91feab5) went through it as a trial; they are not added, because no other result may change yet.
- The table applies without overdrive, input vault, generators, a second product or a mixed-planet request. Rates are compared as exact fractions. Counted per game version: a row for another version only counts as tested.

![Before, 4.5 a second](explore/wiring/shots/before-4.5.png)
![After, 4.5 a second](explore/wiring/shots/after-4.5.png)
Also in `explore/wiring/shots`: 3 a second and a phone. Port labels cover small pictures, as they did before.

# Proved (Bend)
- `WiringBytes.encoded_4x2`, `encoded_2x6`, `encoded_6x3`: `BlockFile.encode` of each layout is the byte list written there. A test compares these lists with the table.
- `WiringFiles.best_file_4x2` (0 < w <= 3/2) and `best_file_2x6` (3/2 < w <= 3): for every coal c >= w and sand s >= 2w, that file in one copy meets the official law `Rule.works`, and no file in any number of copies that meets it has a lower score, or the same with fewer copies. No open argument.
- `WiringFiles.file_6x3_serves` (3 < w <= 9/2): the 6x3 file meets the official law. No open argument.
- `WiringFiles.best_file_6x3`: the same as for the others at 18 tiles, with one open argument, `leak: Flow.NoLeak()`.

"The same bytes as the Bend generator" means the bytes its writer gives for the print it names. `RuleFiles.generate` itself is a search far too long to run, so nobody has seen its output.

# Not proved
- Large power nodes are not in the model's blocks. For one and two smelters they can't win: a large node and the smelters alone fill 8 and 12 tiles. That is counted by hand, not in Bend, and the calculator says so. For the 6x3 it is open (16 of 18 tiles), so that row needs both NoLeak or NoTight and an answer for large nodes.
- claude/bend2-core4 reports a 6x3 law without open argument, but its report says its last verdicts were not seen. When they are, put the law in `gen/prints/silicon.json`.
- Cost. No row claims the lowest cost. For 30/19 to 2 a second a 12-tile print for 126 items, against 127, passed all tests (claude/bend2-cost).

# Tested
- `npm test`: 204 of 204 before, 211 of 211 after (7 new in `tests/prints.test.mjs`).
- `explore/wiring/baseline.mjs` against `explore/baseline/results.json`: 242 of 245 the same in size, copies and buildings; the other three are silicon with 1, 2 and 3 machines.
- `explore/wiring/compare.mjs`: 3417 requests (every recipe, both size lists, silicon with every option). 3366 give the generator the same input, or the same full result; the other 51 are silicon alone up to 4.5. Every 40th request (86) was also compared in full, bytes included: 84 the same, 2 silicon.
- In the real game (`dumper/Sim.java`, v160.9) at the top of each range, steady supply: the 4x2 made 1.5, the 2x6 3.0 and the 6x3 4.5 silicon a second. The last two had the belts outside that the law puts there. All three files load without overlaps.

# Verdicts seen: ALL PROOFS CHECK
WiringBytes, WiringFiles (which includes WiringSix) and tests/model/wiringfiles, on the final texts. Each of the last two takes 7 minutes and most of 15 GB: run them one at a time (two at once got one killed). `explore/wiring/verify.txt` lists the files. Two traps on the way, both "out of fuel" although `--check-only` passed: the kernel shares work only on terms with nothing in scope, so the bytes are laws without arguments (WiringBytes); and the print must stay a variable while the rate is split (WiringSix).
