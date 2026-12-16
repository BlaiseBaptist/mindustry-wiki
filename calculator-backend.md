# Making Bend the calculator's blueprint backend

**Proposal:** Keep the interactive production tree and the JavaScript layout
generator. Let them suggest factories, but let Bend decide which deployments
we can export. Start with an offline build step that publishes checked prints
for specific requests. We don't need a public compiler service or a port of
the packer to learn whether we can prove useful layouts optimal.

This covers **Make a blueprint**, not the correctness of every number in
the calculator. The tree in [calc.js](gen/calc.js) can use fractional machine
counts; a deployment has whole buildings, transport, and an actual power draw.
[The law](LAWS.bend) minimizes total occupied bounding-box area, then total
construction items, not machine count, input consumption, or power.

## What works today

With v160.8 data, the actual calculator returned one 4×2 silicon print costing
66 items. Mindustry placed all five blocks and measured 450 silicon in 300
seconds after warmup. The [offline checker](gen/verify-silicon.mjs) accepted
the calculator's bytes, not just the [test helper's](tests/helpers/silicon-print.mjs)
shorter encoding. To reproduce after building the site and running
`npm run test:optimality` (which compiles the simulator), from the repo root:

```sh
node --input-type=module <<'JS'
import { readFileSync } from 'node:fs';
import { calculator } from './tests/blueprint-calculator.mjs';
import { verifySilicon } from './gen/verify-silicon.mjs';
const data = JSON.parse(readFileSync('build/site/calc/data.json'));
const bp = await calculator(data)('silicon=1.5&use.silicon=silicon-smelter&raw=coal,sand&p=serpulo');
if (bp.copies !== 1) throw Error('Expected one deployment');
console.log(data.version, bp.bytes.length, verifySilicon(bp.bytes));
JS
```

This checks only the [direct silicon rules](README.md#direct-silicon-optimality-check).
The URL selects a recipe and supplies, **not** the checker's block whitelist,
port geometry or input budgets. We must expose those restrictions as part of
the offer, not claim the result is best for unrestricted silicon. The checker
trusts Java's observations and binds measurements through assumptions in a
generated theorem. It neither proves sustained production nor runs the
generic solver on these bytes.

## The missing algorithm

[Probe.solve](Probe.bend) searches **scores**, not layouts. For a fixed
request and game model, [Optimize.feasible](Optimize.bend) asks for bytes
and a positive count of identical copies that meet an exact total area and
cost. The hard work is answering those queries over *all* encodings and
counts, not just those [Blueprint.factory](gen/blueprint.js) tries.

1. **Check a candidate independently.** Decode the final compressed print,
   reject malformed bytes, and derive footprints, overlaps, rotations, links,
   tight dimensions and item costs from versioned game data. Never read the
   score from the generator. Either verify decoding in Bend or explicitly
   trust a versioned decoder and prove results relative to it. A layout-level
   proof needs a bridge from every legal rival encoding to that model too.
2. **Define service before optimizing.** Start with deterministic recipes,
   fixed external feeds, grid supply and unobstructed sinks. Give the model
   tick and transfer rules. One sufficient certificate is a reachable state
   after startup and a repeating cycle with the required net output and feed
   budgets. Include buffers, timers, routing state and power; matching rates
   alone can hide a draining stockpile. Failure to find a cycle is unknown,
   not a refutation. Compare model traces with Mindustry; document any trusted
   game assumptions. Leave random recipes out until we define what an average
   rate means.
3. **Prove lower bounds before enumerating placements.** Derive mandatory
   machine counts from throughput and required ports from the contract. Prove
   every legal serving deployment satisfies those inventory bounds. For direct
   silicon this excludes areas 0–7 at *every* cost and costs 0–65 at area 8.
   A witness at (8, 66) finishes the search. We can also construct
   [Search.minimum](Search.bend) directly from a witness and a universal
   comparison, avoiding a separate query per score.
4. **Close gaps only where needed.** If routing forces a bigger rectangle,
   an inventory bound may be too weak. At total area A, positive per-copy
   area implies at most A copies; enumerate divisors and rectangle factors,
   then legal placements and configurations. Prove the enumeration covers
   every rival, including alternate routings. For each legal rival at a
   better score, prove a bound excludes it or prove it cannot serve the
   request. A single unresolved rival blocks export. We can skip encodings
   that differ only in compression or metadata if
   we prove they cannot change legality, service or score. A timeout, an
   unchecked solver rejection or an unresolved cheaper score means withhold.

## From a proof to a download

- **Preserve exact inputs** in `readHash` and form handlers before converting
  decimals to JavaScript numbers or dividing per-minute rates by 60. Use
  floats for estimates, but normalize units and sum targets as rationals
  for the proof key. Freeze the request before asynchronous work. Include
  planet, resolved recipe constraints, imports, feed limits, power mode,
  boosts, fuel, vault and waste rules. Version the game data, model and
  objective. Don't key on display rounding or on the generator's chosen
  stages. Falling back to external overdrive fuel changes the contract;
  ask for that request explicitly or withhold.
- **Publish only checked artifacts.** In a pinned build, feed minimum
  evidence to [Delivery.generate](Delivery.bend), recheck with BendTT
  (`--verdict`), and extract the corresponding response. A passing theorem
  alone is not a file. Bind the canonical request and versions to the
  returned bytes' digest and deployment count in a build manifest. Trust
  the publisher and response extraction explicitly; a hash detects mismatches,
  not a dishonest publisher. Ship the original bytes, not a browser re-encode.
- **Gate both downloads.** In `blueprint`/`showBlueprint`, check the current
  request, digest and count before exposing bytes, clipboard text or links.
  Derive the preview and hookup instructions from the checked deployment.
  Clear copy and download controls immediately on every request change,
  including vault and waste toggles. Keep the stale-run guard so only the
  current verified result can restore them.
- **Check tiled files separately.** A combined file is a new candidate, usually
  deployed once, not N deployments of that file. It can change wiring, area
  and cost. Withhold it unless it independently qualifies.
- **Fail closed at cutover.** Missing entries, unsupported options, stale
  versions, unknown answers and checker errors return no bytes. Distinguish
  “not proved” from “impossible.” Keep the production tree available. The
  shared user-upload library is not a source of certificates.

## Rollout gates

1. Run in shadow mode first: keep today's exports unchanged. For the silicon
   case above, replace the finite-trial premise with service evidence, prove
   the inventory implication, and exercise the generic delivery path. Reject
   mutations to bytes, copies, rate, rule version and tiled file independently.
2. Add a second recipe using the same bounds and a multi-copy case where a
   rival beats the heuristic. Run the [calculator sweep](tests/sweep-blueprints.mjs)
   and record proved, unsupported and unresolved requests separately, along
   with proof time, peak memory and artifact size. Recheck on game upgrades.
3. Agree on acceptable coverage before replacing exports: a static catalog
   cannot cover arbitrary rates by exact lookup. For common ranges, prove
   one deployment optimal over an interval, not just feasible at its upper
   end. If misses still matter, move the same checker behind a resource-limited
   worker accepting structured requests, never caller-supplied Bend source.
   Changing where we run it won't resolve a missing proof.
