FINISHED

# Placement-score objective (branch claude/bend-score, from t3/bend-laws-snapshot)

Score of n copies of a print of a tiles: a*n*1.2^(n-1), lower is better; ties go to
fewer copies, then lower total cost c (= n*items). Exact, no floats: `weight(a,n,m) =
a*n*6^(n-1)*5^(m-1)`, and (a,n) is compared with (b,m) as weight(a,n,m) vs weight(b,m,n).

## Public signatures (Objective.bend; LAWS.bend states the same laws)
- `no_worse(a,n,c,b,m,d) = {weight(a,n,m) < weight(b,m,n)} | ({weight(a,n,m) == weight(b,m,n)} & ({n<m} | ({n==m} & {c<=d})))`
- `better(a,n,c,b,m,d) = no_worse(a,n,c,b,m,d) & (no_worse(b,m,d,a,n,c) -> Empty)`
- `is_minimal(R,r,legal,serves,width,height,items,made,copies)`: the rival's score uses per-copy area
  width*height, the copy count and total cost count*items.
- Laws: `score_spec` (weight = a*n*6^(n-1)*5^(m-1)), `order_refl`, `order_trans`, `order_total`,
  `extra_copy(a,n,c,d): better(a,n,c,a,1+n,d)` (for ALL costs c and d),
  `two_of_40_beat_one_of_100(c,d): better(40,2,c,100,1,d)`, `one_of_100_beats_two_of_50(c,d): better(100,1,c,50,2,d)`,
  `bound`: no_worse(b,m,d,a,n,c) -> b*m <= span(a,n) where `span(a,n) = (a*n*6^(n-1)) div 5^(n-1)`,
  `escape`: if span(a,n) <= k < b or k < m (b,m > 0) then no_worse(a,n,c,b,m,d).
- `law generate` (LAWS.bend): `~R; ~P: R->Nat->Nat->Nat->Type; ~query: @r@a@n@c -> G.decide(P(r,a,n,c)); +r;
  -placed; -serves; w; h; items; same: P(r) == (a=>n=>c=> Opt.feasible(R,r,placed,serves,w,h,items,a,n,c));
  +area; +count; +cost; seed: P(r,area,count,cost); caps: G.limits(span(area,count), span(area,count), P(r))`
  ⊢ `Opt.result(R,r,placed,serves,w,h,items)` (exists bytes, copies with Objective.is_minimal).
  One algorithm, request at runtime; the search is the finite box of per-copy area 0..K by
  copies 0..K, K = span(area,count). Proved in PROOF.bend through `G.minimize` and `Search.minimize`.
- `Search.minimum(P)` = some (a,n,c) with P(a,n,c) that is no_worse than every (b,m,d) with b>0, m>0, P(b,m,d).
- `Search.law minimize(-P,+a,+n,+c, seed: P(a,n,c), evidence: grid(span(a,n),span(a,n),P)) -> minimum(P)`.
- `Generate.minimize(~R,~P,~query,+r,+area,+copies,+cost,seed,caps) -> Search.minimum(P(r))`.
- `Opt.feasible(R,r,placed,serves,w,h,items,a,n,c)`: some x with n>0, legal, serves(r,x,n), a = w*h, c = n*items.
- `Ceiling.caps(~placed,~w,~h,~items,~price,~per_tile,R,r,serves,+a,+n) -> G.limits(span(a,n),span(a,n),feasible)`.
- `Probe.solve(~P,~area,~probe,+fuel) -> Maybe<Search.minimum(P)>`.
- `PROOF.silicon_bound(+b,+m,-d,pm,space,price): no_worse(min_area(),1,min_items(),b,m,d)` when the
  rival's total area m*b >= min_area and its cost d >= min_items.

## Verdicts seen (bend from the pinned toolchain)
ALL PROOFS CHECK: Objective, Search, Probe, Optimize, PROOF, Delivery, Generate, Ceiling,
tests/search, tests/delivery, tests/generate, tests/silicon-scores, tests/model/scores, model/Runs.
LAWS.bend alone: SOME PROOFS FAIL, 8 TODOs (was 1: the 7 new laws are stated there and proved
in Objective/PROOF). Serving.bend alone: SOME PROOFS FAIL, 1 TODO (unchanged).
`node --test tests/general-proofs.mjs` (BEND set): 18 pass, 0 fail. Its six mutations
(Optimize, tests/delivery, PROOF, tests/generate, Ceiling, Objective) each make a check fail.

## Gaps, changes and assumptions (please read)
1. PROOF.eligible gained a third conjunct `&tiles:Nat -> {tiles == width(other)*height(other)}`.
   It always holds (take tiles = w*h), but it has to be passed in because width and height are
   erased and the score needs the per-copy area at runtime. gen/verify-silicon.mjs works unchanged.
2. `minimum` covers only rivals with b > 0 and m > 0. Every legal rival has these (`legal` needs
   w*h > 0, and `is_minimal` needs copies > 0), so is_minimal is not weakened.
3. `caps` is now a cost ceiling for each cell (area, copies) of the K-by-K box, instead of one
   per total area. This plays the same role as the old caps. Ceiling.caps still derives it from price*tiles.
4. The Probe.solve contract changed: it scans the box 0..fuel squared and returns None unless the best
   it finds has span <= fuel. Search.law minimize is restated with the 3-argument P.
5. Cost: K grows like a*n*1.2^(n-1), and the numbers are unary Nat. The search is exact and finite
   but slow for large seeds. No floats are used anywhere.
6. Objective.bend imports model/Arith.bend (read-only) for arithmetic lemmas. Generate keeps the old
   2-argument `row` (tests/model/scores.bend uses it); the new one is `cell_row`.
7. Nothing in model/ or tests/model/ was edited. No @unsafe, holes or assumed lemmas.

## What breaks in model/ (not fixed, as instructed)
(model/Search.bend and model/Best.bend do not exist on this branch.) Lift and Msch fail on Opt.feasible's arity; Overlap fails on no_worse's arity.
- Lift: `model`, `bytes`, `facts`, `made`, `possible`, `found` need copies: `model(...,r,a,n,c) =
  Opt.feasible(...,a,n,c)` with `a = w*h` (per copy), not n*w*h. `decide`/`decide_normal`:
  `G.decide(bytes(...,r,a,n,c))` from `G.decide(found(...,r,a,n,c))`. `seed`: `bytes(...,r,area,count,cost)`
  from `possible(...,r,area,count,cost)` and 0<area. `generate`: `~search: @r@a@n@c -> G.decide(found(...))`,
  `+count`, P = `r=>a=>n=>c=>bytes(...)`, seed with count, caps `Ceiling.caps(..., R, r, serves, area, count)`.
- Overlap: `tie_worse`, `worse_rival(a,n,c,b,m,d,b2,d2, b<=b2, d<=d2, no_worse(a,n,c,b,m,d)) -> no_worse(a,n,c,b2,m,d2)`
  (b is per-copy area); `raw_rival`: `no_worse(a,n,c, w(built l)*h(built l), k, k*items(built l)) ->
  no_worse(a,n,c, w(l)*h(l), k, k*items(l))`; `long_loses(a,n,c,k,d,l, span(a,n) <= 128, 0<k, f, Long l)
  -> no_worse(a,n,c, w(l)*h(l), k, d)` (from Objective.escape with k=128); `decided`, `rival_cases`: same, with 6-argument no_worse.
- Msch: `rival`, `rival_any`, `judge`, `Beats`, `widened`, `widen` need `no_worse(a,n,c, wide*tall, k, k*dear)`.
  `Small(n,l)` becomes `span(area(l), n) <= 128` or plain area(l) <= 128 (in place of n*area <= 128).
  `generate` and `generate_all` must pass `+count` and `small: span(area,count) <= 128` (in place of area <= 128).
  `capped_search` and `capped_start` take the copy argument. tests/model/{lift,msch,overlap}.bend fail
  for the same reasons (overlap's `long_beaten` uses the 4-argument no_worse).
