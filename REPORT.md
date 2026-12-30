# FINISHED: rules, prints, tables and a first power proof are there; no print is shown to be the smallest possible

Session overdrive: overdriven machines, and prints that make their own power. Mindustry v160.9, Serpulo only.
Tables with all numbers: explore/overdrive/RESULTS.md. Rules with file and line: model/POWER.md.

## Proved

`--verdict` printed ALL PROOFS CHECK for model/Lasting.bend and tests/model/lasting.bend, seen on the final text.
- `lasting`: users need at most what all generators make together, and the batteries hold at the start one tick of that plus,
  for each generator, its power times the ticks its supply can be late. Then every user has full power from tick 1 on, for ever,
  for any number of generators, any arrivals within that lateness and any use up to that much.
- `lasting_dry`: no supply is ever late: the same from tick 2 on, without a battery.
- `lost_at_most`: all power ever missing is at most each generator's power times the ticks its supply can be late.
- `one_in_stock`: a supply that keeps the official guarantee is never late if one more item is in stock at the start.
- `share_on_time`: the same guarantee for generators that share an inlet, if each gets its fair share.
- Counterexample `goes_dark_then` (test): without stock or battery, a plant whose supply keeps the guarantee and whose
  generators cover its use goes dark in tick 122. So covering the use is not enough by itself.

**Open arguments**: `comes` (what reaches each generator: how items get there from the inlet is not proved for any print), `fair`
(in `share_on_time`). **Not in the proof**: overdriven generators, fuel an unloader takes out again, liquids, reactors, solar.

## Tested

- The simulator (explore/overdrive) and the game agree on every number of every tick: 3,859 runs, 5.1 million ticks.
- The rules of Lasting.bend ran beside 6.8 million generator ticks of the simulator: no difference.
- 66 prints passed 48 hard tests of 24,000 ticks with uneven supply: 33 in tests/fixtures/power, 33 in tests/fixtures/overdrive.

## Computed: overdrive

**It would change the silicon answer if it were allowed, from just above 3/s on.** Tiles, plain score in brackets: 2 smelters and
a projector 4.47/s 16 (18); 3 and a projector 6.71/s 24 (28); with phase fabric 1: 3.34/s 12 (18), 2: 6.69/s 18 (28), 3: 10.03/s
27 (40); 4 and a dome 14.65/s 35 (67.2). By score it is better for all rates over 3 up to 14.65/s except 4.47 to 4.5.
Graphite: better from 1.33/s on, except 2.98 to 3.33. Metaglass: from 4/s, except 9.9 to 10. Pyratite: from 1.5/s.
Below that nothing overdriven found is better. The score ignores the phase fabric (0.15/s, dome 0.2/s) and the extra power.

## Computed: own power (today's calculator in brackets)

- Combustion 2: 4 (6), 3: 6 (9), 4: 8 (9), 5: 9 (15), 6: 10 (15), 10: 16 (24). Steam 2: 12 (16), 3: 18 (24), 4: 25 (32).
  Differential 2: 21 (28.8). RTG 2: 10 (14.4), 3: 16 (25.9), 4: 20 (25). One of each: no better than today.
- By hand, refused by the calculator: solar, thorium (1: 12 tiles, 2: 21), impact (20 tiles, needs 1,500/s to start).
- Silicon with its own combustion generator: 1 smelter 9 tiles, 2 smelters 14.
- Reactors need more than nominal supply at the start: thorium at exactly 1/6 a second never fills, impact at 3/7 blast never warms.
- A 2x2 power node never made one of these prints better: they fit within the reach and 10 links of a small one.

## Problem in two other branches

graphite/k3-8x2 (claude/bend2-graphite) and metaglass/k2-3x4 (claude/bend2-metaglass) can jam for good, in the game too, when
supply comes in lumps with pauses.

## Missing, and where to pick it up

- A proof that a named print brings fuel to its generators (`comes`), e.g. own-1-combustion-generator-1-3x3.
- No size limit: an unsuccessful search says nothing. No good print found for 5 or more RTGs, 3 differential generators,
  3 overdriven pyratite mixers, 6 overdriven smelters; silicon with 3 or more smelters and own power.
- One smelter with a projector alone was not searched. Job lists, logs and starts: explore/overdrive/work.
