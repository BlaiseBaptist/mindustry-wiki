# NOT FINISHED: searches still running, tables and fixtures not written yet

Session overdrive: overdriven machines, and prints that make their own power. Mindustry v160.9.

**Proved** (`--verdict` said ALL PROOFS CHECK on both files, seen on the final text): model/Lasting.bend, tests/model/lasting.bend.
- `lasting`: users need at most what all generators make, and the batteries hold at the start one tick of that plus, for
  each generator, its power times the ticks its supply can be late: every user has full power from tick 1 on, for ever.
- `lasting_dry`: no supply is ever late: the same from tick 2 on without a battery.
- `lost_at_most`: all power ever missing is at most each generator's power times the ticks its supply can be late.
- `one_in_stock`: a supply that keeps the official guarantee is never late if one more item is in stock at the start.
- `share_on_time`: the same guarantee for generators that share an inlet and each get their fair share.
- `goes_dark_then` (test): without stock or battery a plant within the guarantee does go dark, in tick 122.
- Open: how items get from the inlet to each generator is an argument (what arrives at the generator). Not in it: overdriven
  generators, unloaders that take fuel out again.

**Tested**: model/POWER.md, all rules with file and line; the simulator matches the game on every number of every tick
(3,465 cases, 2.7 million ticks). The rules of Lasting.bend beside 5 million generator ticks: no difference.

**Computed so far** (48 hard tests passed; not optimal for certain; tables in explore/overdrive/RESULTS.md):
- Silicon, overdriven, tiles at rate (plain tiles): 3.34/s 12 (18), 4.47 16 (18), 6.69 18 (28), 6.71 24 (28), 7.23 24 (28), 8.95 32 (35),
  10.03 28 (40), 14.65 35 (67.2 score, two copies). **So overdrive would change the silicon answer, from just above 3/s on.**
- Generators, tiles (today's calculator): combustion 2: 4 (6), 3: 6 (9), 4: 8 (9), 5: 9 (15), 6: 10 (15), 7: 12, 8: 14, 10: 16 (24); RTG 2: 10 (14.4),
  3: 16 (25.9), 4: 20 (25); steam 1: 8 (8), 2: 12 (16), 3: 18 (24), 4: 25 (32); differential 1: 12 (12), 2: 21 (28.8); thorium 1: 12, 2: 21; impact 1: 20;
  silicon with its own combustion generator: 1 smelter 9 tiles, 2 smelters 14.
- tests/fixtures/banks/graphite/k3-8x2 (claude/bend2-graphite) and metaglass/k2-3x4 (claude/bend2-metaglass) jam for ever, in the game
  too, when supply comes in lumps with short pauses: a machine puts its product on the empty input belt.

**Next**: `python3 jobs.py work/jobs/X.txt LOG` in explore/overdrive for j2b (steam, differential, more combustion), j3p, j4 (silicon
5 and 6 smelters, dome with 3), j3c (graphite, metaglass, pyratite overdriven); logs so far in work/logs, prints in work/found (copy
to found/). Then `report.py` for the final tests and fixtures, game runs with `export`, RESULTS.md with the tables, verify, final call.
