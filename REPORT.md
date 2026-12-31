NOT FINISHED: all laws below have passed their verdict; searches for smaller prints are still running.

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
counted too). They may use that every smelter is needed (`All_needed`), that there are exactly that many, and the exact area.
- `No_32`: 1 drawing on 16x2, 47 on 8x4 (up to mirror images 1 and 15). `No_34`: 21 on 17x2 (13).
- `No_34_more`: 4 on 17x2 with seven smelters of which six are needed (2).
- `No_36`: 32 on 9x4 (9), 28 on 6x6 (5). Nothing is left on 33, 35 or 37 to 39 tiles.

How: SizesPorts (coal, sand and silicon need three open sides), SizesReach and SizesNear (each smelter has a node in reach) and
NoTight give conditions on a drawing. SizesDraw scans all drawings for them, SizesFits and SizesMore prove that the scan
misses no print, SizesSeen6, 6b, 7, 7b, 7c run it in the kernel, SizesLimit and SizesRooms, 6, 7 turn it into the limits.
From claude/bend2-cross 173abbf, unchanged: Beside, Leak*, NoTight, RuleRooms3, Tight. From claude/bend-small c30de83: the
laws of SizesPorts.

## Between 7.95 and 8.0/s the table has 35 tiles, but 32 seem enough (tested, not proved)

The table's own 32-tile print, k6-8x4-eight, is given up to 7.95/s. It makes just 8.0/s with all the supply it takes. At exactly
8.0 it falls behind for ever in runs of 400 million ticks (claude/bend-eight), so 35 may be right there. Below that, at 7.99, no test
has failed. A request between 7.95 and 8.0 is rounded up to 160 units, where the table takes 35 tiles. So nothing is claimed at
160 units, `No_32` starts at 161, and a row "below 8.0" is needed before Rooms can be proved for such requests.
Uneven supply (`sim2 adversary` of t3, lumps with long pauses, each inlet by itself; 60 beams, both timings; results/lumps-*) at 7.99:
- k6-8x4-eight: no failure with the tiles built as placed, reversed and in 3 random orders. At 8.4 it fails, as it should.
- k6-8x4-eight-top FAILS when built in reverse and in 2 of the 3 random orders: it stays at 7.5 to 7.7/s even without bad supply later.
  Don't use it. (As placed it passes, also at 8.0 for 1.6 billion ticks in the two worst cases known.)

## Computed, not proved

- Nothing on 9x4, 6x6 or 19x2 works with seven smelters at any rate (whole search by claude/bend-small).
- 17x2 over 7.95/s: 7 of 12 parts done (2.7 to 4.5 million runs each), nothing works.
- 8x4 over 8.0/s: 7,000 of 9,208 port choices searched by claude/bend-small, nothing works. The rest is open.
- With a large node as the only node (explore/sizes/large.py): six smelters leave nothing on up to 33 tiles and 4 drawings
  on 17x2; seven leave nothing below 40. So it doesn't seem to make a smaller print possible here.

## Verdicts

ALL PROOFS CHECK, seen on the final text: Sizes6 (778 s), Sizes7 (1039 s), SizesFits, SizesMore, SizesReach, SizesNear, SizesSeen6, 6b, 7,
7b, 7c, SizesRooms6, SizesRooms7, tests/model/sizes.bend. SizesPorts, SizesDraw, SizesLists, SizesLimit and SizesRooms are checked as
imports of these. No new law has template (~) arguments. A verdict of Sizes6 or Sizes7 takes about 4 GB and up to 18 minutes.

## Next

Prove `No_36`, `No_34` and `No_32`. That needs the ports and the other blocks as well: with them the searches find thousands of
candidates, which fail only when the machine runs. No law for mirror images exists; with one, 14, 15 and 16 drawings would be left.
For requests between 7.95 and 8.0/s give the table a row for the 32-tile print and prove that it runs there under Rule.works.
`python3 explore/sizes/pieces.py` writes the lists and the SizesSeen files again.
