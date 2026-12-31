FINISHED as far as I can: 32 and 36 tiles are proved with nothing open; 34, 35 and 40 rest on named arguments that searches support but no proof does.

# Size limits for six and seven smelters

**Small power node only.** The laws are about the blocks of model/Blocks.bend, which has no large node. The large node is
only computed here (below); claude/bend2-largenode proves 28 tiles for five or more smelters with it.
Units are 0.05 silicon a second. `From(Works, u, a)`: one copy that makes u units or more takes a tiles or more. Works is any
law that gives Law.works, so all of it holds for Law.works and for the official Rule.works.

## Laws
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

How: SizesPorts, SizesReach, SizesNear and NoTight give conditions on a drawing, SizesDraw scans all drawings for them, SizesFits and SizesMore
prove that the scan misses no print, SizesSeen* run it in the kernel, SizesLimit and SizesRooms* turn it into limits. Unchanged from
claude/bend2-cross 173abbf: Beside, Leak*, NoTight, RuleRooms3, Tight. From claude/bend-small c30de83: the laws of SizesPorts.

## 32-tile prints up to 7.99/s (tested, not proved)
The table's k6-8x4-eight is given up to 7.95/s and makes just 8.0 at full supply. At exactly 8.0 it falls behind for ever (claude/bend-eight).
A request between 7.95 and 8.0 is rounded up to 160 units, where the table takes 35 tiles. So `No_32` starts at 161, nothing is claimed
at 160, and Rooms there needs a row "below 8.0" first. Uneven supply at 7.99 (`sim2 adversary` of t3: lumps, long pauses, each inlet by itself; 60 beams, both timings, tiles as placed, reversed and
in 3 random orders; results/lumps-*):
- k6-8x4-eight (cost 497): no failure in all 10. **k6-8x4-c88 (cost 492, new, prints/): no failure in all 10.** So the table's print may
  not be the cheapest. c88 is not proved, not tried in the game and not tested for long at exactly 8.0.
- k6-8x4-c82 (cost 492, a router where c88 has a titanium conveyor) FAILS in all 10. k6-8x4-eight-top (548) FAILS reversed and in 2 of 3
  random orders. Don't use these two.

## Computed, not proved (results in explore/sizes/results)
- **8x4 over 8.0/s: searched whole, nothing.** All 9,208 port choices, also without the two unproved shortcuts of the search. It accepts from
  7.97/s: 112 prints, up to small variants. Each makes at most 8.0/s with full supply, both timings, tiles placed and reversed; 64 make 8.0 each time.
- **17x2 over 7.95/s: searched whole, nothing on its own power.** 702 designs make 9/s if all power comes from outside. All use one drawing with
  one node at (11,1), which leaves two smelters dark: about 5.2/s (3 run; prints/k6-17x2-dark.json). With only the drawings where
  the print's own nodes, small or large, reach all smelters (search-power.patch), nothing works, also without the shortcuts.
- 16x2 with six smelters, and 17x2 with seven of which six are needed: no candidate is left before any run.
  Seven on 9x4, 6x6 or 19x2: nothing works at any rate (whole search by claude/bend-small).
- With a large node as the only node (large.py): six smelters leave nothing up to 33 tiles and 4 drawings on 17x2; seven nothing below 40.

## Verdicts
ALL PROOFS CHECK, seen on the final text: Sizes6 (778 s), Sizes7 (1039 s), SizesFits, SizesMore, SizesReach, SizesNear, SizesSeen6, 6b, 7,
7b, 7c, SizesRooms6, SizesRooms7, tests/model/sizes.bend. SizesPorts, SizesDraw, SizesLists, SizesLimit and SizesRooms are checked as
imports of these. No new law has template (~) arguments. A verdict of Sizes6 or Sizes7 takes about 4 GB and up to 18 minutes.

## Next
Prove `No_36`, `No_34` and `No_32`. That needs the ports and the other blocks as well: with them the searches find thousands of
candidates, which fail only when the machine runs. No law for mirror images exists; with one, 14, 15 and 16 drawings would be left.
Give the table a row for a 32-tile print just below 8.0/s; test k6-8x4-c88 in the game first. `python3 explore/sizes/pieces.py` writes the lists and the SizesSeen files again.
