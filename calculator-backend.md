# An optimal blueprint generator for the calculator

The theorem is about **the algorithm**, not an individual blueprint. For
every request under a fixed game model, given the inputs below,
[Laws.generate](LAWS.bend) returns bytes and a positive copy count
that serve the request. No legal serving deployment of any bytes and any
positive copy count has a smaller total bounding-box area, or a lower total
construction cost at equal area. Ties are allowed. Both scores include all
copies. This is [the deployment objective](Objective.bend).

## What Bend proves

The generator takes three inputs besides the model and request:

1. **Any feasible seed.** We need a legal deployment that meets the request,
   not an optimal one. Its total area gives a finite stopping point.
2. **An exact feasibility algorithm.** At a given total area and cost,
   construct a deployment at that score or prove none exists. It need not
   compare layouts or know the optimum. The `same` equality binds the score
   predicate to [Optimize.feasible](Optimize.bend), not membership in a list
   of layouts the packer happens to produce.
3. **A proved cost ceiling for each area through the seed's area.** For
   example, with non-overlapping positive footprints, at most A blocks fit
   in total area A. If every allowed block costs at most M items, A × M is
   enough. The seed's cost is **not** a safe ceiling for smaller areas.
   [Ceiling.caps](Ceiling.bend) builds every ceiling the law needs from
   one model fact: a legal schematic costs at most `price` items per tile
   of its rectangle. The ceiling at total area A is then A × `price`,
   across all copies.

The [proof](PROOF.bend) implements the law with this [search](Generate.bend):

```text
for area from 0 through seed.area:
    for cost from 0 through ceiling(area):
        if the exact decision constructs a deployment:
            return it
```

Bend checks both loops by structural recursion. `row` either finds the least
cost or combines every negative decision with the ceiling to exclude the
entire area. `scan` skips only those excluded areas. The last area cannot
be empty because it contains the seed. [Search](Search.bend) supplies the
comparison against all scores, including those outside the loops.
`Optimize.certify` transfers it to the actual bytes and copies. The law requires
bytes, a copy count and a proof of `Objective.is_minimal` for that exact pair.
No caller supplies a minimality proof, and returning nothing is not an
implementation.

This is **conditional totality**: the generator always produces an optimum
given those inputs. It doesn't find the first feasible seed, decide whether
a request is impossible, or turn an incomplete search into a decision.
[Probe.solve](Probe.bend) remains useful for partial procedures that may
return unknown. A timeout cannot justify skipping a score.

Run `npm run test:proofs` to recheck the general proof with BendTT.
[The regressions](tests/generate.bend) exercise an optimum more expensive
than the seed at a smaller area, a same-area cost improvement, and replacement
of both the seed's bytes and copy count. Negative tests reject a false ceiling
and an implementation that claims the seed is optimal without comparing it
to rivals. These synthetic examples exercise the code; they are not premises
of the theorem.

## What remains for Mindustry

The calculator does **not** yet implement the three inputs. In particular,
a general exact feasibility algorithm is the main missing piece. We should
build it once for a class of game rules, not add a proof per recipe.

1. **Fix the model independently of the generator.** Preserve exact rates
   and units when parsing the URL and form, before conversion to floats.
   Include planet, recipes, supplies, power, boosts, fuel and waste constraints.
   Decode final bytes and derive footprints, links, dimensions and costs from
   versioned rules. Prove that any legal encoding maps to a modeled layout
   with the same service and scores, and that generated layouts encode back
   correctly. State explicitly which game data and decoding steps we trust.
2. **Decide service.** Start with deterministic recipes, specified external
   feeds, grid and sinks. For a finite-state model, simulate from startup
   until the full state repeats, including buffers, timers, routing and power.
   Prove the resulting cycle decides the specified long-run rates and feed
   budgets. A finite trial alone can't prove sustained service. Random recipes
   need a separate definition and decision procedure.
3. **Decide an exact score.** For positive area A, enumerate divisors for
   copy count and per-copy rectangle dimensions. Enumerate legal placements,
   rotations, configurations and links within those dimensions. Prove coverage
   of every rival, including alternative routes. Use inventory or throughput
   bounds to prune only when proved sound. Every remaining rival needs a
   service decision. Benchmark this reference search before optimizing it.
4. **Connect the calculator.** Prove the per-tile price that
   [Ceiling.caps](Ceiling.bend) takes. The block table bounds each block's
   cost per footprint tile; the model must also show that footprints lie
   inside the rectangle without overlapping and that `items` sums the
   placed blocks' costs.
   [Blueprint.factory](gen/blueprint.js) may suggest a seed after independent
   feasibility checking. To cover every feasible request, also provide a
   complete seed search or a constructive existence proof for the supported
   domain. A heuristic miss is not impossibility.
5. **Export only the generator's result.** Done for silicon alone on Serpulo up
   to 4.5 a second: [gen/prints](gen/prints/README.md) holds the files, and
   [model/WiringFiles.bend](model/WiringFiles.bend) proves what is said about
   them. Up to 7.5 a second the table answers too, but there only
   [the rate up to 6](model/WiringFile4.bend) is proved. For everything else: in [calc.js](gen/calc.js), keep
   the production tree interactive. Clear old controls when inputs change,
   discard stale responses, and use returned bytes and count unchanged for
   preview, copy and download. A merged tiled file is a different deployment;
   the single-print result does not authorize it. Check the extracted runtime
   against Bend and exercise the calculator sweep before switching exports.
