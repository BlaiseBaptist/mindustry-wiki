INTERIM: session "small", branch claude/bend-small. Six and seven smelters needed by one copy.

## Results as Top.From(u, a): a share of u units (0.15/s each) or more covers at least a tiles
| u | a | how sure |
| --- | --- | --- |
| 51 | 32 | NOT yet a proof: the kernel runs out of fuel (see below); one named argument, `touch`; reached (two prints below) |
| 54 | 35 | FALSE by tests: 32 tiles serve 8.0/s, which is 54 units |
| 55 | 34 | computed: 8x4 is being searched again above 8.0/s; 16x2 has no static candidate |
| 55 | 35 | open, 17x2 is being searched |
| 61 | 36 | NOT yet a proof, as above |
| 61 | 40 | computed: 9x4, 6x6 and 19x2 searched to the end at any rate above 9/s, nothing works; 18x2 has no static candidate; 37 and 39 can't hold seven |

## CORRECTION: model/SmallSize.bend does NOT pass --verdict yet
Commits 346ba80 to 4fe1a48 said it did. That was wrong: I took the test file's verdict for it. The run said `SOME PROOFS FAIL, In seen__6:
out of fuel`, here too, so it does not depend on the machine. Only --check-only passed. The four scans are being split into smaller lemmas.

## Laws in model/SmallSize.bend (names and types stay)
    def Touching(+k) -> Type    for q, d, n: Y.Wants(q), 0 < n, k <= Final.share_needs(q, n), SharedSize.smelters_of(d) == k,
                                L.works(q, d, n) -> Yes(SharedSize.touches(d))
    def from_six(touch: Touching(6n)) -> From(51n, 32n)              From is Top.From, word for word
    def from_seven(touch: Touching(7n)) -> From(61n, 36n)
    def small_six(+q, +d, +n, +p: Yes(6 <= PF.powered(d)), w: L.works(q, d, n), flow: S.Asked(d, 6n, True{})) -> Yes(32 <= PF.area(d))
    def small_seven(the same with 7) -> Yes(36 <= PF.area(d))
- Designs with more smelters than the share needs are covered without `touch`, idle ones too.
- The scan leaves one drawing for six, the 6x5 with its middle row free; `three_from`, `shut_print` exclude it: coal in, sand in and
  silicon out need three open sides, and it has two.
- `touch` is NOT proved. claude/bend-flow found that `touches` as written does not follow from the item flow and corrects it.
  COMPUTED (explore/small/settled.py): the corrected condition leaves the same drawings, none more, for 3 to 7 smelters.
- The kernel can't go past 31 and 35 this way: 16x2, 8x4 (six), 9x4, 6x6, 19x2 (seven) leave drawings that only the blocks exclude.
- Verdict seen: tests/model/smallsize.bend `--verdict`: ALL PROOFS CHECK. model/SmallSize.bend: SOME PROOFS FAIL.
- Merged: t3/bend-laws-snapshot 6f7e20e, claude/bend-rate f0ccb2f (unchanged).

## 32 tiles serve 8.0/s (TESTED, not in the real game)
explore/small/prints/k6-8x4-eight.json, k6-8x4-eight-top.json. sim2: 7 supplies from 8 and 16 to 11 and 30, 40 random orders each,
2 hours each, Float; 3000 random orders to an exact repeat, Nominal. Bend tick model, one order: 4800 silicon in 10 minutes. No fault.
Legal, 32 tiles, 6 powered: kernel. The first print (k6-8x4-partial) stays at 7.95. As a table row: 53 units.

## Boxes searched at the law's rate (COMPUTED: explore/small/search, then explore/sim2; assumptions in explore/small/README.md)
| needed | box | finished | static candidates | highest rate found |
| --- | --- | --- | --- | --- |
| 6 | 8x4 = 32 | yes, from 7.53/s | 799,419, of which 224 prints work | 8.0/s |
| 6 | 17x2 = 34 | running, only above 8.0/s | about 6 million | - |
| 7 | 9x4 = 36; 6x6 = 36; 19x2 = 38 | yes, any rate | 9,390; 9,048; 5,800 | none works |
11x3 = 33 tiles cannot hold six smelters.

## Full speed only: explore/small/FULL-SPEED.md names every exclusion, all sizes, that has to be redone at the law's rate.
For 3, 4 and 5 smelters needed the limits 18, 24 and 28 rest on no rate.
