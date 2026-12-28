PAUSED, NOT FINISHED: session "final", branch claude/bend-rooms (snapshot a53d849 with claude/bend-rate merged)
The unit is now 0.05 silicon a second (30 units a smelter) and place 11 holds the 8.0 print. Three things are missing, see "Unfinished".

F = Final, X = Table, L = Law, V = Five, N = Needs, Sl = Slope, S = SharedSize. "Kernel" = `--verdict` printed ALL PROOFS CHECK.
"Type-checked" = only plain `bend FILE` did, which is NOT a proof here. Law.bend and Blocks.bend are unchanged. No @unsafe, no holes.
## Proved in Bend (kernel, files as they are in this commit)
model/Final 16 s, Files 22 s, Table 43 s, Top 57 s, Needs 52 s; tests/model/top 62 s, table 65 s (5.1 GB).
- F.units: the rate in 0.05/s, rounded up; F.needed = ceil(units / 30) (`needed_units`); one share of n is ceil(units / n) (`share_units`).
- Top.top, top_files, sure, sure_files, plain, plain_files as before, now with the limit Sl.top_limit (8 12 15 19 24 28 33 37 41 46 for 1
  to 10 smelters) in place of F.tight. Open arguments: Run(q) (the picked print runs) and Rooms(q); `plain` asks for Run only.
- Top.rooms_one, rooms_two: no Room is open for one and two smelters. No other argument.
- Table: place 11 is explore/small/prints/k6-8x4-eight.json (area 32, cost 497, 160 units = 8.0/s), `core_11`. RunsAt, Core, times_enough,
  no_copies, capped_rate, full_rate, core_of keep their meaning; rate(u) is u / 20 a second.
- N.need_three(flow: Flow(3)): F.Need(loose, 3, 18). N.need_four(flow: Flow(4), last: Last()): Need(4, 24). N.need_five(flow: Flow(5)):
  Need(5, 28). Need(k, a): what makes a share that needs k smelters covers a tiles (the same words as Top.Room of claude/bend-small).
  Flow(k) speaks only of designs with exactly k smelters whose share needs k, so idle smelters do not refute it. But claude/bend-flow found
  by hand that S.touches does not follow from the item flow as written, so Flow is probably FALSE until S.touches is corrected.
## Unfinished
1. model/Five.bend: only type-checked; its last kernel run was cut off, with no result. An earlier form ran out of kernel fuel when it matched
   on q, so its laws are now about F.ask(a, p, c, s). To go on: `--verdict` on it. If it checks, it gives, from Run of the one print and:
     certain_three (61 to 90 units): Need(3, 18)      certain_four (91 to 120): Need(4, 24)     certain_five (121 to 150): Need(5, 28)
     certain_six (151 to 160): Need(6, 32), Run at place 11     file_three to file_six: the same for blueprint files
     top, top_files, plain with the Needs for 3 to 7 (18, 24, 28, 32, 36) and fewer Rooms     from_need: a Need as Top.From from its first unit
2. Place 10 (10x6) is WITHDRAWN, as Run is false for it, but it is STILL in the table here: X.listed, prints, more_prints in model/Table.bend.
   Until it is out, `top` says nothing for the q where it is picked (271 to 300, 541 to 600, 811 to 900 units).
3. The newest snapshot c6458b0 is not merged. There KeepUp.bend has Nat.mul(k, 10n) in some_units and good_run, to become 30n; then check it,
   RowRuns.bend and their tests. Certain.bend has 9n, 10n and 20n for the old unit. None of these files is on this branch.
## Only type-checked (no kernel result in this form): do not count as proved
model/Five.bend; tests/model/rooms.bend, needs.bend, final.bend. tests/model/idle.bend, table_swap.bend and files.bend were NOT run at all
after the change of unit. All other .bend files are as in the snapshot and were not rechecked, but Slope and SharedSize were (kernel).
model/Slope.bend imports Final.bend, whose units changed after that check; Top.bend, which imports Slope, passed the kernel since.
## Computed only (Python, exact fractions, up to 900 units = 45 a second; tests/model/rooms.bend states eleven of the lines)
Which Rooms are open, a x n = "a tiles in n copies". First with Sl.top_limit, then what the Needs for 3 to 7 leave. With place 10 still in.
  units      pick   open                          left              units      pick   open                          left
  1..60      8, 12  none                          none              301..320   32x2   77x1 32x2                     77x1
  61..90     18x1   18x1                          none              321..360   35x2   85x1 35x2 20x3                85x1 35x2
  91..120    24x1   24x1                          none              361..420   40x2   97x1 40x2                     the same
  121..150   28x1   28x1                          none              421..450   45x2   109x1 45x2 25x3               109x1 45x2
  151..160   32x1   32x1                          none              451..480   45x2   109x1 45x2                    the same
  161..180   35x1   35x1                          35x1              481..540   54x2   130x1 54x2 30x3               130x1 54x2
  181..210   40x1   40x1                          40x1              541..600   60x2   145x1 60x2 34x3               145x1 60x2
  211..240   45x1   45x1                          45x1              601..630   40x3   173x1 73x2 40x3               the same
  241..270   54x1   54x1                          54x1              631..720   45x3   195x1 82x2 45x3 29x4          without 29x4
  271..300   60x1   60x1 25x2                     60x1              721..810   54x3   234x1 98x2 54x3 34x4          without 34x4
                                                                    811..900   60x3   260x1 109x2 60x3 38x4         the same
There is NO size from which on none is open: the one-copy Room is open for every request above 60 units, also with larger ones (the limit
grows by about 4.5 tiles a smelter, the plan by 5.6 or more). Those Rooms are not known to be true; the one at 241..270 is wrong by tests.
