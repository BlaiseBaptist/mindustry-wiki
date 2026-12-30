NOT FINISHED: explore/finder works and its first tables are here; the larger counts for each recipe are still to run.

Everything here is computed or tested. Nothing is proved, and no Bend file was added or checked.

## What there is
- `explore/finder`: one Rust program for any recipe with items (`recipes.txt`). For a box it finds the cheapest print or shows that there is none. README.md says how, what a row means and what is left out.
- `explore/finder/results/RECIPE-kK.tsv`: the tables, with whether each box was searched completely and the seconds; `results/prints`: the winners as JSON.

## Checks so far
- The simulator gave the same as explore/sim2 for 3000 random silicon prints under both timings (before the adversary was added; not run again since).
- Self-check (VERIFY=10) on silicon 6x2, 4x2, 4x4, graphite 6x2 and metaglass 3x3: no mismatch (also from before the adversary; three of these boxes were cut by time).
- Silicon agrees with what is proved: none below 8 and 12 tiles, 66 for the 4x2, 127 for the 6x2. 18 tiles for three smelters isn't checked yet.
- Two silicon winners went through the adversary of claude/bend2-sims (20 beams, Float) without a failure. The other winners haven't.

## Not done
- Three smelters (6x3); graphite from 4, metaglass and pyratite from 3, phase from 2, surge from 2 machines.
- All winners through the independent simulator; the self-checks again on the final program.
- The large power node isn't tried (README.md says why that costs nothing in small boxes; not shown for large ones).

Next step: `cd explore/finder && cargo build --release && LIMIT=120 ./tables.sh silicon 3 13 18 graphite 4 17 20 metaglass 3 13 18 pyratite 3 13 18 phase 2 9 12`.
