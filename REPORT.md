FINISHED

# Best.TrialBound, proved (branch claude/bend-box)

Files added: `model/Least.bend`, `tests/model/least.bend`, this report. No other file changed.

## Public signatures (model/Least.bend)

```
def bound() -> Best.TrialBound()          # the law, exactly Best.TrialBound()
def bound_go(+l: Game.Layout, +e: Yes(M.trial(l))) ->
    Yes(Nat.is_le(8n, Nat.mul(P.w(l), P.h(l)))) & Yes(Nat.is_le(66n, P.items(l)))
law trial_floor:  for +ts: +List<Game.Tile>  for +e: Yes(M.trial.tiles(ts))
  Yes(Nat.is_le(8n, P.area_sum(ts))) & Yes(Nat.is_le(66n, P.cost_sum(ts)))
law found:  for ts, +n, +i, +j
  for h: Yes(Maybe.is_some(&2, Nat, M.port_of(M.find(ts, n, i, j))))
  Yes(Nat.is_lt(0n, hits(ts, i, j)))
law belt_once, tile_area, tile_cost, area_weights, cost_weights,
    node_core, smelter_core, both_core, inside_one, weights_cons
```

## How it is proved

- Each tile gets a weight: a smelter 4 (area) / 55 (cost), a node 1 / 8, and a
  belt 1 for each of the three port cells (left,bottom), (left,bottom+1),
  (right,bottom) it sits on.
- `belt_once`: a size-1 belt sits on at most one of the three cells. Two of them
  are one row apart, or in columns left < right. So no tile weighs more than
  its footprint (`tile_area`) or its price (`tile_cost`). The sums go through
  `weights_cons` (regrouping with `Place.swap4`).
- `both_core`: one node and at least one smelter give core weight >= 4+1 (55+8).
- `found`: `Machine.find` hits a tile covering the cell; `port_of` accepts only
  conveyor/titanium, so `hits` >= 1 at each of the three cells.
- Total weight >= 8 (66) <= area_sum (cost_sum). Then `Place.packed`, with
  `Place.separate` from `placeable`, gives area_sum <= w * h.
- No existing law gave the lower bound. Only `Place.packed` is reused.

## Test (tests/model/least.bend)

- `oven_trial`: `M.trial(B.oven())` is True. `oven_bound` applies `L.bound()`
  to `B.oven()`. `oven_exact`: area and items are exactly (8, 66), so the bound is tight.
- `best(one_oven, seed, q)` = `B.best(one_oven, seed, L.bound(), q)`. OneOven
  and Seed stay as parameters.

## Verdicts seen (bend 2.0.41, lean 4.34.0, checksums matched)

```
$BEND model/Least.bend --verdict          -> ALL PROOFS CHECK
$BEND tests/model/least.bend --verdict    -> ALL PROOFS CHECK
$BEND model/Runs.bend --verdict           -> ALL PROOFS CHECK   (before the change; no file it imports was touched)
```

## Gaps and assumptions

- None in the proof: no @unsafe, no holes, no assumed lemmas. The law has
  exactly the type `Best.TrialBound()`; it was not weakened.
- The bound uses only `placeable`'s `separate` and `trial.tiles`. The 128 limits
  and the header are not used. Rotation is not used either: any conveyor or
  titanium tile on a port cell counts.
- `Best.OneOven` and `Best.Seed` are still open. `Best.OneOven` belongs to another session (model/Bound.bend).
- Setup note: `zstd` was not installed. I installed it with apt to unpack Lean.
