INTERIM: session "handover", branch claude/bend-crossed

# Crossed: the lists of every maker, with no condition on crossed inlets

From t3/bend-laws-snapshot (b1cb308efbaca2c91175b6c0acfd0d84bb0aac4a) with claude/bend-chain (8ee8a43) merged. New: model/Crossed.bend.
model/Chain.bend takes Enough, powered, lit_ovens and lit_plant from Yield.bend, as the new Final.bend does.

## Proved in Bend, no named argument, no condition on `crossed` (C = Chain, F = Final, L = Law, Y = Yield)
    lists:       L.works(q, d, n), C.maker(d, i) -> Lists(d, i)
    fewlists:    C.movers(d) <= 3, L.works(q, d, n), C.maker(d, i) -> FewLists(d, i)
    share_makers: Y.Wants(q), 0 < n, L.works(q, d, n) -> F.share_needs(q, n) <= C.makers(d)
Item 3 and the tests are still to come.
