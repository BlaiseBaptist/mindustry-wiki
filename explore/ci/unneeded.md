# Files under model/ that no main law needs

This branch.

Made by `node explore/ci/graph.mjs`. The main laws are those in main-laws.json.

244 files under model/, 21173 KB. Needed: 232. Not needed: 12, 1862 KB.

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
| Whole | 8 |  |  |  |
| PentaPrint | 3 |  |  |  |
