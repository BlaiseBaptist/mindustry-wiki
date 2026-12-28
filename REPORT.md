PAUSED, not finished: session "small", branch claude/bend-small. Six and seven smelters needed by one copy.

## Results as Top.From(u, a): a share of u units (0.15/s each) or more covers at least a tiles
| u | a | how sure |
| --- | --- | --- |
| 51 | 32 | UNFINISHED proof (small_six runs out of kernel fuel, see below), then open in `touch`; reached by tests (prints below) |
| 54 | 35 | FALSE by tests: 32 tiles serve 8.0/s, which is 54 units |
| 55 | 34 | UNFINISHED search: 8x4 above 8.0/s stopped at 7,000 of 9,208 port choices; nothing above 8.0/s so far |
| 55 | 35 | UNFINISHED search: 17x2 stopped in part 1 of 12 |
| 61 | 36 | UNFINISHED proof (small_seven, the same), then open in `touch` |
| 61 | 40 | COMPUTED: 9x4, 6x6 and 19x2 searched to the end at any rate above 9/s, nothing works; 18x2 has no static candidate; 37 and 39 can't hold seven |

## model/SmallSize.bend does NOT pass --verdict: UNFINISHED
Commits 346ba80 to 4fe1a48 said it did. That was wrong: I took the test file's verdict for it.
- Now: `SOME PROOFS FAIL, In small__six: out of fuel`. --check-only passed for the parts, was not seen to end for this last whole file.
- Split and passed by the real kernel, each with the laws above it in a file of its own: seen_6, seen_6_more, seen_7, seen_7_more.
  After that only the cuts of the 2-wide boxes were made finer. No piece fails at full fuel; at a fifth of it only the first pieces
  of 2x15, 15x2, 2x17, 17x2 run out (and seen_4, seen_5, shared_four, shared_five of SharedSize.bend).
- Missing: small_six and small_seven, still over full fuel or a fifth of it. Likely cause, not confirmed: the kernel evaluates the scan again
  to compare two ways of writing it. Go on there: put the step into a law over variables, as box_first and clean_from do for the scans.

## Laws in model/SmallSize.bend (names and types stay; no proof until the verdict passes)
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
- Verdict seen: tests/model/smallsize.bend `--verdict`: ALL PROOFS CHECK. It is the one file of mine that passes.
  The other sessions' .bend files on this branch were merged, not run again here.
- Merged: t3/bend-laws-snapshot 6f7e20e, claude/bend-rate f0ccb2f (unchanged).

## 32 tiles serve 8.0/s (TESTED, not in the real game)
explore/small/prints/k6-8x4-eight.json, k6-8x4-eight-top.json. sim2: 7 supplies from 8 and 16 to 11 and 30, 40 random orders each,
2 hours each, Float; 3000 random orders to an exact repeat, Nominal. Bend tick model, one order: 4800 silicon in 10 minutes. No fault.
Legal, 32 tiles, 6 powered: kernel. The first print (k6-8x4-partial) stays at 7.95. As a table row: 53 units.

## Boxes searched at the law's rate (COMPUTED: explore/small/search, then explore/sim2)
| needed | box | finished | static candidates | highest rate found |
| --- | --- | --- | --- | --- |
| 6 | 8x4 = 32 | yes, from 7.53/s | 799,419, of which 224 prints work | 8.0/s |
| 6 | 8x4 again, above 8.0/s | no: 7,000 of 9,208 port choices | 631,366 so far | 8.0/s (92 prints, asked for 8.1/s) |
| 6 | 17x2 = 34, above 7.95/s | no: 246,000 of 246,350 port choices of part 1; parts 2 to 12 not begun | 488,122 so far | none works so far |
| 7 | 9x4 = 36; 6x6 = 36; 19x2 = 38 | yes, any rate | 9,390; 9,048; 5,800 | none works |
11x3 = 33 tiles cannot hold six smelters. Go on with explore/small/search: PART=1 MIN=5300, arguments 6 17 2 threads part/12 3000 out.
Two shortcuts of the search were not checked against a run without them (NODRY=1, SLOWSTART=1 turn them off).

## Full speed only: explore/small/FULL-SPEED.md names every exclusion, all sizes, that has to be redone at the law's rate.
For 3, 4 and 5 smelters needed the limits 18, 24 and 28 rest on no rate.
