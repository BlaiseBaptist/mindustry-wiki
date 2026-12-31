NOT FINISHED: paused on 31 December at Blaise's request; metaglass, phase and pyratite with four machines are missing.
- Proved: nothing. All here is computed or tested, and there is no Bend file to check.
- Done: tables for silicon, metaglass, phase and pyratite with 1 to 3 machines, graphite 1 to 6, surge 1 and 2 (`explore/finder/results/SUMMARY.md`). Every `hardy` row (the print to build) is complete; some other rows of surge 6x4 were cut at their time limit.
- Checked: the 29 hardy prints, in the real game, the adversary of bend2-sims and 48 hard tests (`results/checks.txt`, `results/independent.txt`). Surge 6x4 can't run in the hard tests (armored conveyor); the game run of the two surge prints passed but isn't in checks.txt.
- Was running, now stopped: metaglass 4, in its first box with prints, 12x2 (cost 613 or less, cut at 900 s). Its rows so far are in `results/unfinished/`; 8x3 and 6x4 weren't reached.
- Next step: in explore/finder, `cargo build --release`, then the last three lines of tools/batch.sh (metaglass, phase, pyratite 4; 3 to 4 hours). Then hard.sh, game.sh and independent.sh on their hardy prints, this report, the final call.

## What there is
- `explore/finder`: one Rust program for any recipe with items (`recipes.txt`). For a box it finds the cheapest print or shows that there is none. README.md says how, what a row means and what is left out.
- `explore/finder/results/SUMMARY.md`: one row a box, for the recipe sessions.
- `explore/finder/results/RECIPE-kK.tsv`: the tables, with whether each box was searched completely and the seconds; `results/prints`: the winners as JSON.

## Checks before that
- Simulator: the same as explore/sim2 for 3000 random silicon prints, both timings, on this version.
- Self-check (VERIFY=10), no mismatch: on this version silicon 6x2 and surge 4x3 whole and a fifth of pyratite 4x2; before the adversary was added silicon 4x2 whole and parts of silicon 4x4, graphite 6x2 and metaglass 3x3.
- Silicon agrees with what is proved: none below 8, 12 and 18 tiles for one, two and three smelters; 66 for the 4x2, 127 for the 6x2.
- The adversary of claude/bend2-sims ran each winner at its highest rate only. For a winner "to L" the lower rates were only attacked by the finder's own adversary.
