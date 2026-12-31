NOT FINISHED (paused on 31 December): two weavers have no kernel verdict yet.

- Proved, verdict ALL PROOFS CHECK seen: one weaver, `WeaverAny.weaver_any` (k1-4x2 keeps up for any arrivals) and `WeaverBest.one_weaver` (best answer).
- Not proved: two weavers. The kernel refused `WeaverPairAny` twice, each time in one table check that ran out of steps. Both are cut into pages
  now (`WeaverRise`, `WeaverEven`: verdicts seen). It stops at the first failure, so the law itself may still have one.
- Stopped while running: the verdict of `WeaverPairAny`. Never finished: `WeaverPairBest`, `WeaverFile`, `tests/model/weaver.bend` (quick checks passed).
- Stopped too: the search for six weavers (results/finder-k6.tsv, incomplete: 32 tiles none, of 33 only the 11x3 done, 34 not begun).
- Next: `explore/phase/verdict.sh -j 1 WeaverPairAny` (about 45 minutes), then the other three, then the full report. Then (L) on claude/bend2-gensums.
