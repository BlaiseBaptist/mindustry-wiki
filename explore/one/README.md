# The 4x2 under uneven supply

`model/OneAny.bend` is written by `python3 explore/one/gen.py` (run it at the repository root).

- `head.bend`, `feed.bend`, `inv.bend`, `claim.bend`: the parts of the file. `feed.bend` is one text for both inlets
  (`@P` is 40 ticks for coal and 20 for sand). `@lin{{claim ||| fact :: proof ||| name := term}}` becomes a `T.lin` call.
- `end.py`: from one tick to every arrival pattern.
- The tick itself (`keep4` to `keep`) is taken from `model/FourRuns.bend`, with its supply clause replaced.
- `linarith.py`, `mini.py` and `ghost2.py` are from claude/bend-fable-whole c0b9ef0, unchanged.
- `ghost_any.py SEED RUNS TICKS` tests the invariant on random uneven arrivals. It is a test, not a proof.
