# Files under model/ that no main law needs

This branch.

Made by `node explore/ci/graph.mjs`. The main laws are those in main-laws.json.

181 files under model/, 16002 KB. Needed: 162. Not needed: 19, 2089 KB.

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
| UnitNova | 38 |  | units |  |
| Lasting | 36 |  | lasting |  |
| SevenRuns | 36 |  | keepup |  |
| Floor | 35 |  | pair |  |
| Four | 17 |  |  |  |
| Scores | 14 |  | scores |  |
| Whole | 8 |  |  |  |
| UnitBest | 41 | UnitNova | units |  |
| UnitLaw | 13 | UnitBest, UnitNova | units |  |
| UnitFair | 15 | UnitBest, UnitLaw, UnitNova | units |  |
| UnitKeeps | 41 | UnitBest, UnitFair, UnitLaw, UnitNova | units |  |
| UnitLane | 38 | UnitBest, UnitKeeps, UnitFair, UnitLaw, UnitNova | units |  |
| UnitMachine | 8 | UnitBest, UnitFair, UnitKeeps, UnitLane, UnitLaw, UnitNova | units |  |
