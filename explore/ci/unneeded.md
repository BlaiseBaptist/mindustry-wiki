# Files under model/ that no main law needs

This branch.

Made by `node explore/ci/graph.mjs`. The main laws are those in main-laws.json.

307 files under model/, 23219 KB. Needed: 293. Not needed: 14, 1873 KB.

The proof: the columns name every file that imports the file, directly or through others, and none of them is a main law's.
A file with an empty second column is imported by no other model file. If a file goes, its tests and everything in its second column go too.

| file | KB | model files above it | tests above it | under explore/ |
| --- | ---: | --- | --- | --- |
| FloorSmall | 1054 |  |  | 1 |
| Compose | 192 |  | compose |  |
| Same | 179 |  | same |  |
| Replay | 155 |  | replay |  |
| Layouts | 113 |  | layouts, msch |  |
| BehindAny | 56 |  | behindany |  |
| SevenRuns | 36 |  | keepup |  |
| Floor | 35 |  | pair |  |
| Four | 17 |  |  |  |
| Scores | 14 |  | scores |  |
| Certain | 10 |  | certain |  |
| Whole | 8 |  |  |  |
| PentaPrint | 3 |  |  |  |
| LastGiven | 1 |  | cheap_trail, last_family1, last_family2 |  |
