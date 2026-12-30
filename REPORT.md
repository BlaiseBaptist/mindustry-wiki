NOT FINISHED: work in progress. The scans are written; some verdicts and the two final files are still to be checked.

# Size limits for six and seven smelters (small power node only)

All of this is for the blocks of model/Blocks.bend, so for the small node. The large node is not in these laws.

Verdict ALL PROOFS CHECK seen: SizesReach, SizesNear, SizesFits, SizesMore, SizesSeen6.
(SizesDraw got new laws after the verdicts of SizesFits and SizesMore; run those two again.)
Only --check-only so far: SizesDraw, SizesPorts, SizesRooms. Not checked in any way yet: Sizes6, Sizes7 and the end of
SizesLimit (`first_as`, `then_as`). No verdict yet: SizesSeen6b, SizesSeen7, SizesSeen7b, SizesSeen7c, SizesLists.

What the files are meant to give:
- Sizes6 `from_six`: over 7.5 silicon a second takes 32 tiles, nothing open. `rooms_six`: Rooms up to 7.95 a second.
- Sizes6 `from_six_35`, `rooms_six_35`: 35 tiles over 8.0, given `No_32`, `No_34`, `No_34_more` (drawings in SizesLists).
- Sizes7 `from_seven`: over 9 takes 36 tiles, nothing open. `from_seven_40`, `rooms_seven`: 40 tiles, given `No_36`.

Computed (explore/sizes): drawings left with six smelters: none below 32, 48 on 32 tiles (16x2 1, 8x4 47), none on 33,
21 on 17x2, and 4 there with seven smelters. With seven: none below 36, 32 on 9x4, 28 on 6x6, none on 37 to 39.
At exactly 8.0 a second (160 units) a 32-tile print of claude/bend-small passes long runs, so the table's 35 may be wrong there.
Search of 17x2 over 7.95 a second: see explore/sizes/results for the parts that ran to the end; nothing works so far.

Next: verdicts of the files above, then tests/model/sizes.bend, the rest of the 17x2 search, and this report.
If a SizesSeen piece runs out of fuel, lower MOST in explore/sizes/pieces.py and run it again.
