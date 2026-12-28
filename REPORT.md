INTERIM, PAUSED - search-copies: which number of copies wins (branch claude/bend-search-copies, folder explore/search-copies)
Score c * area * 1.2^(c-1) for c equal prints that each serve w/c silicon/s for ever; w is the request, K = ceil(w/1.5). Spans are "above - up to" of w.
Table by rate rebuilt from all branches on 28 December, 05:04 UTC (`./rebuild.sh`, 10 s). Marks: [PROVED], [COMPUTED] (computer-checked), [TESTED], [UNFINISHED].
## Answer
- **w up to 7.5: one print wins, with the least possible score.** [COMPUTED] Rests on accepted prints and the limits below.
- **w = 7.5 to 15: one print wins, whatever the open areas are, IF the sampled prints work.** [COMPUTED from TESTED prints] None of those is accepted. With accepted
  prints only it is open: 2x18 = 43.2 to 9, 2x24 = 57.6 to 12, 2x28 = 67.2 to 15 (results/winners-accepted.txt).

  | w | 0-1.5 | -3 | -4.5 | -6 | -7.5 | -9 | -10.5 | -12 | -13.5 | -15 |
  |---|---|---|---|---|---|---|---|---|---|---|
  | tiles, cost | 8, 66 | 12, 127 | 18, 185 | 24, 277 | 28, 442 | 35, 502 | 40, 667 | 45, 802 | 50, 868 | 60, 1092 |
  | print is | accepted | accepted | accepted | accepted | accepted | sampled | sampled | sampled | sampled | sampled |
  | no print has fewer | 8 | 12 | 18 | 24 | 28 | 32 | 40 | 42 | 48 | 52 |

- **w = 15 to 4443: open.** [UNFINISHED] Two or more copies win now only because no confirmed print serves more than 15/s; all rest on sampled prints:

  | w | 15-18 | 18-21 | 21-24 | 24-27 | 27-30 | 30-31.5 | 31.5-36 | 36-40.5 | 40.5-45 |
  |---|---|---|---|---|---|---|---|---|---|
  | wins now | 2x35 = 84 | 2x40 = 96 | 2x45 = 108 | 2x50 = 120 | 2x60 = 144 | 3x40 = 172.8 | 3x45 = 194.4 | 3x50 = 216 | 3x60 = 259.2 |
  | one print is certain with at most | 76 | 96 | 100 | 115 | 124 | 124 | results/single.txt | | |
- **Unconfirmed prints** (results/unconfirmed.txt): 8x4 = 32 tiles up to 8/s gives 32 for 35 at w = 7.5-8 and 2x32 = 76.8 for 84 at 15-16; no number of copies changes,
  and three copies of it (138.24) lose. 20x12 = 240 up to 60/s would make one print win for 45-60.
- **For every w** [PROVED on paper, COPIES.md; not in Bend]: one print of at most 5.419 K + 0.17 or 4.8 K + 0.486 w - 0.89 tiles beats any number of copies, equal or
  of different sizes. No rounding term. Above 4443/s any single print that can serve w wins; above 5334/s none can. 5.4 tiles a smelter would end the question, 6 is certain to w = 30 only.
## Limits: every one in use holds for every rate above 1.5 (K-1), for K or more smelters
- K = 1 to 7 [COMPUTED by others]: bend-search-thin (reachability; assumes that an outlet which hands out in turn leaks) and, for 11x2 (K = 4), 6x5 (K = 6), 9x4 and 6x6 (K = 7), bend-search-second (interim).
- K = 8, 9: bend-search-lim9 (interim; touch, static filter, sim2 runs). K = 10: bend-search-lim10 (interim; average flows). Above: bend-slope's law [PROVED in Bend] and the LP bound/ [PROVED on paper].
- Open boxes: 33, 34 (K = 6), 42, 44 (K = 8), 48, 49 (K = 9), 52, 54 and up (K = 10), everything from K = 11. "17x2 has nothing" is so far searched only above 8/s.
- No longer used: bend-sat2's static limits (bend-search-lim9 found a fault in that filter). Full-speed exclusions were never used. LP row `in-DB` was false: 4.6374 became 4.6074.
## Prints: tests passed (accepted = all of them). Files by git blob in evidence.txt
Drift = sim2, Float, full request, every order, 30 supplies, direct and by belt. Rates = sim2, Nominal, 32 supplies, just above the step, middle, top. Game = v160.9, full request.
| K: tiles, cost | file | serves | drift | rates | game | status |
|---|---|---|---|---|---|---|
| 1: 8, 66 | tests/fixtures/banks/4x2.json | 0-1.5 | yes | all orders | yes (tests/model-banks.mjs) | accepted |
| 2, 3, 4: 127, 185, 277 | bend-search-cheap: explore/search-cheap/prints/k2-6x2-cost127-1, k3-6x3-cost185-1, k4-6x4-cost277-1 | whole step | yes | all orders | the same designs, 5 or 6 supplies | accepted |
| 5: 28, 442 | bend-blocks: banks/tricks/k5-7x4 | 6-7.5 | yes | all orders | 5 supplies | accepted |
| 5: 28, 440 | bend-tricks: banks/tricks/k5-7x4 | 6-7.5 | yes | all orders | by its report only | sampled |
| 6: 35, 502 | bend-tricks: k6-7x5 | 7.5-9 | no | sampled | by its report | sampled |
| 7: 40, 667 | bend-blocks: k7-8x5 | 9-10.5 | 5 supplies (by its note); 30 in 100 orders each | sampled | 5 supplies | sampled |
| 8, 9: 45, 50 | bend-tricks: k8-9x5, k9-10x5 | 10.5-12, 12-13.5 | no | sampled | by its report | sampled |
| 10: 60, 1092 | bend-pattern2: explore/pattern/json/k10-10x6-exact | 15 only tested | no | not run | yes | sampled |
| 6: 32, 497 | bend-small: k6-8x4-eight | up to 8 | no | not run here (its sister k6-8x4-partial: all orders) | no | unconfirmed |
| 40: 240 | bend-search-plane: k40-20x12 | 45-60 | no | 3 orders | no | unconfirmed |
- **Failed:** the 10x6 of cost 999 (withdrawn by bend-tricks, was in this table; my sampled runs had missed it), 12x8 (K = 16), 20x6 (K = 19), the 23x5 strips at 30/s (K = 20).
- Program [TESTED]: `cargo test --release` agrees with a separate brute force on 3,000 random tables and on this table.
## RULE QUESTIONS and differences
1. May copies differ in size? No here. If yes, 15-16.5 is 12 + 50 = 74.4 for 84 (results/mixed.txt). LAWS states equal copies; model/Best, Scores, Search as read at 3ae7401 keep the old order without 1.2.
2. How fast can an edge tile give silicon away? It moves the largest print between 1782 and 3556 smelters.
3. sim2 `--via direct` feeds an unlinked phase end from a belt at 11/s or less, which it never accepts; the law uses an outside phase conveyor.
**Was running:** nothing; the wrap-up report was being written. **Next step:** list new prints in evidence.txt and limits in limits.txt, run `explore/search-copies/rebuild.sh`; first of all drift for K = 6 to 10.
