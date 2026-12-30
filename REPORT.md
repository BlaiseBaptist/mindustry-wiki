NOT FINISHED: the last verdicts (Sizes6, Sizes7, SizesFits and SizesMore again, tests/model/sizes.bend) are still running.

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

## The table looks wrong at exactly 8.0/s

Over 7.95 and up to 8.0/s (160 units) the table has 35 tiles, but two 32-tile prints keep 8.0/s in every test
(explore/sizes/prints, found by claude/bend-small). So nothing is claimed at 160 units, and `No_32` starts at 161.
Longer runs with irregular supply are going on.

## Computed, not proved

- Nothing on 9x4, 6x6 or 19x2 works with seven smelters at any rate (whole search by claude/bend-small).
- 17x2 over 7.95/s: 3 of 12 parts done (2.9 to 4.5 million runs each), nothing works.
- 8x4 over 8.0/s: 7,000 of 9,208 port choices searched by claude/bend-small, nothing works. The rest is open.
- With a large node as the only node (explore/sizes/large.py): six smelters leave nothing on up to 33 tiles and 4 drawings
  on 17x2; seven leave nothing below 40. So it doesn't seem to make a smaller print possible here.

## Verdicts

Seen so far, ALL PROOFS CHECK: SizesReach, SizesNear, SizesFits, SizesMore (these two before SizesDraw grew), SizesSeen6, 6b, 7, 7b, 7c, SizesRooms6, SizesRooms7.

## Next

Prove `No_36` first (60 drawings, 14 up to mirror images, and no rate matters), then `No_34`, then `No_32` over 8.0/s. Prove that one
of the 32-tile prints runs at 8.0/s under Rule.works, and give it to the table in place of 35 tiles there.
`python3 explore/sizes/pieces.py` writes the lists and the SizesSeen files again.
