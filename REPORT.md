NOT FINISHED: 32 and 36 tiles are proved with nothing open; 34, 35 and 40 rest on named arguments that searches support. The proof of `No_36` is under way.

**PAUSED, unfinished.** Proved: the laws in the table below; for `No_36` the files up to SizesTrip (one step of an item is a way on the board).
SizesFar and SizesRoute (over a bridge outside the print) passed only the quick check, no verdict yet. SizesWalk (whole lists) is unfinished, not checked.
Was running (all stopped): the quick check of SizesWalk, and two runs on k6-8x4-c88 at 7.55 with uneven supply.
Open there: one repeated supply lost 44.6 smelter-ticks (1.1 silicon) in 50 million ticks. From 5 other starts it doesn't grow: 3 repeat exactly and
lose nothing, 2 had no exact repeat in 256 million ticks but fall no further behind. The start that was flagged itself is not followed yet.
Next: 1. `worst 480 11 k6-8x4-c88 7.55` in explore/sizes/worst (it now follows a flagged case for 640 million ticks), then the report on c88.
2. SizesWalk, then inlets and outlets, one coal and one sand inlet for seven smelters, and the kernel runs. The files are written by
explore/sizes/gen/*.py (they read each other from the old scratch folder: change that path first).

# Size limits for six and seven smelters

**Small power node only**: model/Blocks.bend has no large node. claude/bend2-largenode proves 28 tiles for five or more smelters with it.
Units are 0.05 silicon a second. `From(Works, u, a)`: one copy that makes u units or more takes a tiles or more. All of it holds for
Law.works and for the official Rule.works.

| law | says | open arguments |
|---|---|---|
| Sizes6 `from_six` | over 7.5/s takes 32 tiles (was 28) | none |
| Sizes6 `rooms_six` | RuleTop.Rooms for every request over 7.5 and up to 7.95/s: nothing beats the 32 tiles | none |
| Sizes6 `from_six_34` | from u units on (u at least 151) takes 34 tiles | `No_32` |
| Sizes6 `from_six_35` | the same with 35 tiles | `No_32`, `No_34`, `No_34_more` |
| Sizes6 `rooms_six_35` | RuleTop.Rooms over 8.0 and up to 9/s: nothing beats the 35 tiles | the same three, for Rule.works from 161 units |
| Sizes7 `from_seven` | over 9/s takes 36 tiles (was 33) | none |
| Sizes7 `from_seven_40` | over 9/s takes 40 tiles | `No_36` |
| Sizes7 `rooms_seven` | RuleTop.Rooms over 9 and up to 10.5/s: nothing beats the 40 tiles | `No_36` for Rule.works |
The open arguments say that no print on a fixed list of smelter drawings works at that rate (SizesLists.bend, turned boxes
counted too). They may use `All_needed`, the exact number of smelters and the exact area.
- `No_32`: 1 drawing on 16x2, 47 on 8x4 (up to mirror images 1 and 15). `No_34`: 21 on 17x2 (13).
- `No_34_more`: 4 on 17x2 with seven smelters of which six are needed (2).
- `No_36`: 32 on 9x4 (9), 28 on 6x6 (5). Nothing is left on 33, 35 or 37 to 39 tiles.

How: SizesPorts, SizesReach, SizesNear and NoTight give conditions on a drawing, SizesDraw scans for them, SizesFits and SizesMore prove that
the scan misses no print, SizesSeen* run it, SizesLimit and SizesRooms* turn it into limits. Unchanged from
claude/bend2-cross 173abbf: Beside, Leak*, NoTight, RuleRooms3, Tight. From claude/bend-small c30de83: the laws of SizesPorts.

## k6-8x4-c88, 32 tiles, cost 492 (tested, not proved)
The cheapest of the 12 of 112 prints that hold at exactly 8.0 with steady supply (c89 costs the same). No failure at 7.55, 7.75, 7.95 and 8.0, but for one open case at 7.55:
- sim2: `adversary`, 10 runs a rate (both timings, 5 orders); `explore/sizes/worst`, rounds of pauses and floods repeated for ever, made
  worse step by step: 11,814 rounds at 8.0, 7.95 and 7.75, none loses for ever; 1 of 6,060 at 7.55 is open (see the top). Results c88-uneven.txt, c88-worst.txt.
- Real game, 5 orders: 3,000 runs with stops of up to 4,000 ticks, 300 flooded after them, 500 with random supply that keeps the law's
  guarantee, 20 of 5 hours at 8.0 (c88-game-uneven.tsv). 500 with lumps that overflow the inlets, outside the law, make 7.99 at 8.0.
**Why 8.0.** The left unloader is the one part with nothing spare: always 11 items a second. 4.5 are coal and silicon of the two smelters
above, 0.5 is coal carried in and out again, 6 feed the two smelters below at 3 per silicon: 2.0. The other four make 1.5 each: 8.0.
**How far behind.** At most about 59 silicon, mostly the start; after tick 6000 at most 748 smelter-ticks more at 8.0, 858 at 7.95 (21 silicon).
Searches that go on from the worst state find less each time, then nothing: no sign of a loss that grows. That it is limited isn't proved.
**Why 100 others fall behind at 8.0.** Those that hold have a sorter at the coal inlet that lets only coal aside, and no router under the left
sorter. The others likely waste trips of an unloader (seen by comparing the prints, not measured). Don't use k6-8x4-c82 or
k6-8x4-eight-top: they fail at 7.99. The table's k6-8x4-eight falls behind at exactly 8.0.

## Computed, not proved (results in explore/sizes/results)
- **8x4 over 8.0/s: searched whole, nothing.** All 9,208 port choices, also without the two unproved shortcuts of the search. It accepts from
  7.97/s: 112 prints, up to small variants. With full supply 64 make 8.0/s each time; some states make up to 8.14.
- **17x2 over 7.95/s: searched whole, nothing on its own power.** 702 designs make 9/s if all power comes from outside. All use one drawing with
  one node at (11,1), which leaves two smelters dark: about 5.2/s (3 run; prints/k6-17x2-dark.json).
- 16x2 with six smelters, and 17x2 with seven of which six are needed: no candidate is left before any run.
  Seven on 9x4, 6x6 or 19x2: nothing works at any rate (whole search by claude/bend-small).
- With a large node as the only node (large.py): six smelters leave nothing up to 33 tiles and 4 drawings on 17x2; seven nothing below 40.

## Verdicts
ALL PROOFS CHECK, seen on the final text: Sizes6 (778 s), Sizes7 (1039 s), SizesFits, SizesMore, SizesReach, SizesNear, SizesSeen6, 6b, 7,
7b, 7c, SizesRooms6, SizesRooms7, tests/model/sizes.bend. For No_36 so far: SizesKind's laws in SizesScan, SizesFlood, SizesStep, SizesDead, SizesWay,
SizesGeo, SizesGeoSeen, SizesRole, SizesCells, SizesHop, SizesPass, SizesSide, SizesLine, SizesLink, SizesTrip. No law has template (~) arguments.

## Next
`No_36`: 14 drawings are left up to mirror images and turns. For 7, no choice of blocks brings both ores to every smelter and silicon out
(scan by computer). SizesKind to SizesTrip prove that scan right step by step; missing: whole routes, inlets and outlets, one coal and one
sand inlet for seven smelters, and the kernel runs. The other 7 need that an unloader moves at most 11 items a second, and running the machine.
Then `No_34` and `No_32`. `python3 explore/sizes/pieces.py` writes the lists and the SizesSeen files again.
