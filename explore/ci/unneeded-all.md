# Files under model/ that no main law needs

All branches together (gather.mjs).

Made by `node explore/ci/graph.mjs`. The main laws are those in main-laws.json.

263 files under model/, 20103 KB. Needed: 189. Not needed: 74, 4811 KB.

The proof: the columns name every file that imports the file, directly or through others, and none of them is a main law's.
A file with an empty second column is imported by no other model file. If a file goes, its tests and everything in its second column go too.

| file | KB | model files above it | tests above it | under explore/ |
| --- | ---: | --- | --- | --- |
| FloorSmall | 1054 |  |  | 1 |
| FiveSilicon | 1039 |  | fivesilicon |  |
| Compose | 192 |  | compose |  |
| Same | 179 |  | same |  |
| Replay | 155 |  | replay |  |
| LastTrail | 134 |  |  |  |
| LastCheck | 119 |  |  |  |
| Layouts | 113 |  | layouts, msch |  |
| FloorStill | 104 |  |  |  |
| FiveStart | 92 |  | fivestart |  |
| Edges | 76 |  | edges |  |
| FourAny | 63 |  |  |  |
| FloorKind | 62 |  |  |  |
| BehindAny | 56 |  | behindany |  |
| FiveTurns | 38 |  | fiveturns |  |
| Lasting | 36 |  | lasting |  |
| SevenRuns | 36 |  | keepup |  |
| Floor | 35 |  | pair |  |
| GateBelt | 35 |  |  |  |
| TapDay | 35 |  |  |  |
| FiveEnd | 32 |  |  |  |
| LinkMill | 28 |  |  |  |
| FiveCoal | 24 |  |  |  |
| GateStock | 22 |  |  |  |
| AutoDoor | 17 |  |  |  |
| Four | 17 |  |  |  |
| PressClock | 16 |  |  |  |
| SizesNear | 16 |  |  |  |
| AutoOutlet | 14 |  |  |  |
| Scores | 14 |  | scores |  |
| AutoList | 12 |  |  |  |
| PasteRows | 12 |  |  |  |
| FiveOven | 10 |  |  |  |
| FiveLink | 9 |  |  |  |
| PasteGame | 9 |  |  |  |
| Cheap | 8 |  |  |  |
| Whole | 8 |  |  |  |
| GatePrint | 4 |  |  |  |
| FiveSmelters | 3 |  | fivesmelters |  |
| LinkPrint | 2 |  |  |  |
| FloorSeen | 1 |  |  |  |
| FloorSizes | 1 |  |  |  |
| FourUp | 59 | FiveTurns | fiveturns |  |
| LastQuiet | 58 | LastTrail |  |  |
| LastBoard | 29 | LastCheck |  |  |
| PressRound | 25 | PressClock |  |  |
| FiveCook | 24 | FiveOven |  |  |
| SizesReach | 24 | SizesNear |  |  |
| TapTurns | 18 | TapDay |  |  |
| FiveShip | 17 | FiveCoal |  |  |
| CheapParts | 15 | Cheap |  |  |
| AutoTally | 14 | AutoOutlet |  |  |
| CheapTest | 13 | Cheap |  |  |
| LinkEven | 12 | LinkPrint |  |  |
| LastSplit | 9 | LastTrail |  |  |
| LinkStock | 7 | LinkMill |  |  |
| FiveGive | 139 | FiveCoal, FiveEnd |  |  |
| LastLead | 92 | LastQuiet, LastTrail |  |  |
| FiveRoll | 26 | FiveCoal, FiveShip |  |  |
| LinkCraft | 16 | LinkMill, LinkStock |  |  |
| TapStill | 10 | TapDay, TapTurns |  |  |
| FloorTouch | 51 | FloorKind, FloorSeen, FloorStill |  |  |
| TapBill | 23 | TapDay, TapStill, TapTurns |  |  |
| AutoSpot | 22 | AutoList, AutoOutlet, AutoTally |  |  |
| LinkLaw | 8 | LinkCraft, LinkMill, LinkStock |  |  |
| FiveLanes | 32 | FiveCook, FiveOven, FiveShip, FiveCoal |  |  |
| AutoLine | 13 | AutoSpot, AutoTally, AutoOutlet, AutoList |  |  |
| AutoSums | 5 | AutoList, AutoOutlet, AutoSpot, AutoTally |  |  |
| FiveMoves | 38 | FiveCook, FiveLanes, FiveOven, FiveShip, FiveCoal |  |  |
| FloorRoom | 31 | FloorKind, FloorSizes, FloorStill, FloorTouch, FloorSeen |  |  |
| FiveSpread | 12 | FiveLanes, FiveCook, FiveOven, FiveShip, FiveCoal |  |  |
| FiveEnter | 11 | FiveLanes, FiveCook, FiveOven, FiveShip, FiveCoal |  |  |
| FiveState | 19 | FiveCoal, FiveCook, FiveEnd, FiveGive, FiveLanes, FiveLink, FiveMoves, FiveOven, FiveShip |  |  |
| FiveBoard | 7 | FiveCoal, FiveCook, FiveEnd, FiveGive, FiveLanes, FiveLink, FiveMoves, FiveOven, FiveShip, FiveStart, FiveState | fivestart |  |
