INTERIM: session "small", branch claude/bend-small. Six and seven smelters needed by one copy.

## Lower limits: PROVED in Bend, one named argument (model/SmallSize.bend). Session portfacts need not redo them.
    def Touching(+k) -> Type: for q, d, n with Y.Wants(q), n > 0, Final.share_needs(q, n) == k, SharedSize.smelters_of(d) == k and
                              L.works(q, d, n): Yes(SharedSize.touches(d))
    def Room(+j, +a) -> Type                         (Top.Room, word for word)
    def room_six(touch: Touching(6n)) -> Room(6n, 32n)
    def room_seven(touch: Touching(7n)) -> Room(7n, 36n)
    def small_six(+q, +d, +n, +p: Yes(6 <= PF.powered(d)), w: L.works(q, d, n), flow: S.Asked(d, 6n, True{})) -> Yes(32 <= PF.area(d))
    def small_seven(the same with 7) -> Yes(36 <= PF.area(d))
- Any request, whatever the rate. Designs that hold more smelters than the share needs are covered without `touch`, idle ones too.
- The scan leaves one drawing for six, the 6x5 with its middle row free; `three_from`, `shut_print` exclude it: coal in, sand in and
  silicon out need three open sides, and it has two.
- `touch` is NOT proved. claude/bend-flow found that `touches` as written does not follow from the item flow and corrects it.
  COMPUTED (explore/small/settled.py): the corrected condition leaves the same drawings, none more, for 3 to 7 smelters.
- Verdicts seen: model/SmallSize.bend and tests/model/smallsize.bend `--verdict`: ALL PROOFS CHECK (each about 90 s).
- The branch merges t3/bend-laws-snapshot 6f7e20e and claude/bend-final 59d4425 (its Final.bend taken unchanged).

## 32 tiles serve 8.0/s, not only 7.95 (TESTED): Top.From(54, 35) is false, From(55, 35) is not refuted
explore/small/prints/k6-8x4-eight.json and k6-8x4-eight-top.json. sim2: 7 supplies from 8 and 16 to 11 and 30, 40 random orders each,
2 hours each, Float; 3000 random orders to an exact repeat, Nominal. Bend tick model, one order: 4800 silicon in 10 minutes. No fault.
The first print (k6-8x4-partial) stays at 7.95: asked for more, 3 in 10 orders at exact supply fall back to 7.95 (Float, 2 hours).

## Boxes searched at the law's rate (COMPUTED; block-level search, then explore/sim2)
| needed | box | finished | static candidates | highest rate found |
| --- | --- | --- | --- | --- |
| 6 | 8x4 = 32 | yes, from 7.53/s; above 8.0/s running | 799,419, of which 224 prints work | 8.0/s, prints/k6-8x4-eight.json |
| 6 | 17x2 = 34 | running | about 6 million | - |
| 7 | 9x4 = 36 | yes, 3 placement orders | 9,390 | none works; best start 3.7 smelters' worth |
| 7 | 6x6 = 36 | yes, 3 placement orders | 9,048 | none works; best start 1.0 smelters' worth |
| 7 | 19x2 = 38 | yes, 3 placement orders | 5,800 | none works; best start 2.0 smelters' worth |
A 33-tile box (11x3) cannot hold six smelters.

## Full speed only: explore/small/FULL-SPEED.md names every exclusion, all sizes, that has to be redone at the law's rate.
For 3, 4 and 5 smelters needed the limits 18, 24 and 28 rest on no rate.
