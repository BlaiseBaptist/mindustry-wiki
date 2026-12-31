NOT FINISHED: explore/finder works and its first tables are here; the larger counts for each recipe are still to run.

Everything here is computed or tested. Nothing is proved, and no Bend file was added or checked.

## What there is
- `explore/finder`: one Rust program for any recipe with items (`recipes.txt`). For a box it finds the cheapest print or shows that there is none. README.md says how, what a row means and what is left out.
- `explore/finder/results/SUMMARY.md`: one row a box, for the recipe sessions.
- `explore/finder/results/RECIPE-kK.tsv`: the tables, with whether each box was searched completely and the seconds; `results/prints`: the winners as JSON.

## Under way (31 December)
- All tables are being made again with stricter tests: an earlier graphite print (6x4, cost 591) starved a press for good in rare building orders. New: a sweep over hundreds of orders, `hardy` rows (lumps with long pauses too), and two joined small nodes or a large one where one small node doesn't reach. Files in results/ come from this run; a count without a file is still to come.
- Then: every winner through tools/hard.sh (explore/overdrive), tools/independent.sh and tools/game.sh (the real game).

## Checks before that
- Simulator: the same as explore/sim2 for 3000 random silicon prints, both timings, on this version.
- Self-check (VERIFY=10), no mismatch: on this version silicon 6x2 and surge 4x3 whole and a fifth of pyratite 4x2; before the adversary was added silicon 4x2 whole and parts of silicon 4x4, graphite 6x2 and metaglass 3x3.
- Silicon agrees with what is proved: none below 8, 12 and 18 tiles for one, two and three smelters; 66 for the 4x2, 127 for the 6x2.
- 12 winners through the adversary of claude/bend2-sims, each at its highest rate, 16 beams a timing: no failure (`results/independent.txt`). For a winner "to L" the lower rates were only attacked by the finder's own adversary.

## Not done
- Being run now: three smelters in 6x3; graphite from 4, metaglass and pyratite from 3, phase from 2, surge from 2 machines.
- Rows with a number under `open` have prints that no run decided: a cheaper one could be among them (silicon 9x2 so far).

Next step: wait for the tables (list of runs: tools/batch.sh), then the three checks above.
