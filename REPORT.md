FINISHED

# Lift, Overlap, Msch under the area-and-copies score, without the 128 limit

Bend 2.0.41 and Lean 4.34.0, checksums matched. `$BEND <file> --verdict` printed
`ALL PROOFS CHECK` for model/{Lift,Overlap,Msch}.bend, tests/model/{lift,overlap,
msch}.bend and model/Runs.bend. Everything below is proved; no @unsafe, holes or
assumed lemmas. Breaking either instance of the unbounded or bounded theorem in
Msch.bend made it print SOME PROOFS FAIL, so the templates are really checked.
Only those six files and this report changed. a = area of one copy, n = copies,
c = total cost; a rival is (b, m, d).

## Lift.bend (changed public signatures)
- `model`, `bytes`: `-r -a -n -c`, = Opt.feasible(.., a, n, c)
- `facts(.., junk, r, m, n, a, c)`: now a == w*h (was n*w*h)
- `made(.., r, l, a, n, c)` (no more Σ n); `possible`, `found`: `(.., r, a, n, c)`
- laws `junk`, `from_bytes`, `to_bytes`: take `a n c`
- law `decide`: `a -n -c ..`; G.decide(possible(..r,a,n,c)) -> G.decide(bytes(..))
- law `decide_normal`: `.. +r a +n -c`; from G.decide(found(..r,a,n,c))
- law `normalize`, `only_normal`: `.. -a n -c e`
- law `seed`: `.. -area count -cost positive start`, gives bytes(..area,count,cost)
- law `generate`: `~search: @r @a @n @c -> G.decide(found(..))`,
  `+r +area +count +cost positive start`; concludes Opt.result as before
- helpers: `reading write rejunk settle fit_one fitted forget norm_one no_space
  flat flat_one flat_layout none_search none` follow; `nonempty(-a,+t,..)`

## Overlap.bend
- `worse_rival(a,n,c,b,m,d,b2,d2, b<=b2, d<=d2, no_worse(a,n,c,b,m,d))`
- `raw_rival(a,n,c,m,l,f,e)`, per-copy area, total m*items
- `long_loses(a,n,c,m,d,l, span(a,n)<=128, 0<m, filled, Long l)`
- `decided`, `rival_cases(a,n,c,m,l, span(a,n)<=128, 0<m, filled)`
- `tie_worse` replaced; new `weight_mono`, `fewer_up`, `worse_cases`

## Msch.bend: the theorems
- `generate_all(~R ~runs ~keep ~search +r +area +count +cost positive start)`:
  NO limit on the seed. Beats every file that decodes and holds a block.
  `keep` and `search` are over `wvalid`/`wnorm`/`wnormal`, `start` over `wvalid`.
- `generate_near(.. +cost positive small start)`, small: span(area,count) <= 128.
  Same conclusion; `keep`, `search`, `start` are over `valid`/`norm`/`normal`.
  This is the old `generate_all` shape, for a model that owes nothing about
  long layouts.
- `generate(.. r area count cost positive start)`, valid files only.
- `norm_wvalid(l, valid l) -> wvalid(norm l)`: turns a `valid` seed into a
  `wvalid` one (the model still supplies runs(r, norm l, n)).

## Msch.bend: other changed signatures
- `Small(n,l)` = span(area l, n) <= 128 (was n*area <= 128)
- `Made Found Capped cap_made uncap_made too_big none_big cap_found uncap_found
  capped_search capped_start`: take `a n c`, bound span(a,n)
- `uncap`: gives the span bound. `Beats(.., a, n, c)`
- `rival rival_any judge`: `(R,runs,r,a,n,c,k,..)`, need span(a,n) <= 128 and
  give no_worse(a,n,c, b,k,k*items); `widened`, `widen` follow
- new: `floor floor_of span_le beats_far_or beats_far` (span <= 128 beats > 128)
- `idle_search` and `nothing` now belong to `generate_all`; the old ones are
  `near_idle_search` and `nothing_near`
- new, from claude/bend-wide: `wvalid wnorm wnormal wtight wfits wencode wround
  placed_wide wgenerate wwiden` and their lemmas (their `*_at` helpers are
  `wkeep_w_at` etc. and `wide_round_at`)

## Gaps and assumptions
- `generate_all` asks more of the factory model than `generate_near`: it must
  handle layouts longer than 128 (e.g. prove they never run). Not done here.
- `valid` does not imply `wvalid` (dead links may be too long for a file).
- Not proved: that `wencode` is what the game writes for long layouts.
- The merged bend-wide code had no earlier review; here it is only kernel-checked.
- Callers of these files (Best, Answer, Silicon, ..) are not adapted.
