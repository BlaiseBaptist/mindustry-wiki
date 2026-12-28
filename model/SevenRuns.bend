import Base
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./Timing.bend as T
import ./Yield.bend as Y

# The 8x5 print of the table (k = 7): what its proof of Runs needs beyond
# Behind.bend. The invariant and its reasons: explore/seven/INVARIANT.md.
#
# three_marks: the counting law with a third count, for any machine.
# arrivals_bring, item_line: how coal and sand are counted, for any plant and
# any arrivals that bring at least what is asked.
# seven_runs: Runs(7n, q) for every request, from one claim about one print
# (AllKeepUp), which is NOT proved here.

# ---- Three marks: coal, sand, and one group that is served slowly ----
#
# The plain totals of coal and sand are not enough where one smelter can wait
# while all others are full. The third count is of what a group of smelters
# has. In a tick it may do worse than the smelters' lag, if coal or sand as a
# whole is already at least as far under its mark.

# a, b: the group's count before and after the tick, full: its mark.
def Group(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, +coal: Nat, +coal_full: Nat, +sand: Nat, +sand_full: Nat) -> Type:
  H.Line(a, b, owed, done, full) |
    (T.Le(Nat.add(coal, full), Nat.add(b, coal_full)) | T.Le(Nat.add(sand, full), Nat.add(b, sand_full)))

# Why the smelters did less than is owed, if they did. All counts after the tick.
def Why(+owed: Nat, +done: Nat, +coal: Nat, +coal_full: Nat, +sand: Nat, +sand_full: Nat, +group: Nat, +group_full: Nat) -> Type:
  H.Reason(owed, done, coal, coal_full, sand, sand_full) | T.Le(1n+group, group_full)

# d: how far behind; no further than most, less what each count lacks to its mark.
def Lag(+d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +group: Nat, +gf: Nat, +most: Nat) -> Data:
  M.Both(H.Lag(d, coal, cf, sand, sf, most), T.Le(Nat.add(d, gf), Nat.add(group, most)))

# A group under its mark can't let the smelters fall behind further than most.
def group_low(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +gf: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +most: Nat, +d: Nat, +e: Nat,
  +was: T.Le(Nat.add(d, gf), Nat.add(a, most)), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)), +short: T.Le(1n+b, gf),
  by_coal: (T.Le(1n+coal, cf) -> T.Le(e, most)), by_sand: (T.Le(1n+sand, sf) -> T.Le(e, most)),
  g: Group(a, b, owed, done, gf, coal, cf, sand, sf)) -> T.Le(e, most):
  match g:
    case Inl{l}:
      H.line_low(a, b, owed, done, gf, most, d, e, was, now, short, l)
    case Inr{Inl{+c}}:
      by_coal(T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}},
        [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}],
        [coal, cf, b, gf], (c, (short, Unit{})), {==}))
    case Inr{Inr{+c}}:
      by_sand(T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}},
        [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}],
        [sand, sf, b, gf], (c, (short, Unit{})), {==}))

# What stays of the group's count.
def group_kept(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +gf: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +most: Nat, +d: Nat, +e: Nat,
  +was: T.Le(Nat.add(d, gf), Nat.add(a, most)), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)), +low: T.Le(e, most),
  +c: T.Le(Nat.add(e, cf), Nat.add(coal, most)), +s: T.Le(Nat.add(e, sf), Nat.add(sand, most)),
  g: Group(a, b, owed, done, gf, coal, cf, sand, sf)) -> T.Le(Nat.add(e, gf), Nat.add(b, most)):
  match g:
    case Inl{l}:
      H.line_kept(a, b, owed, done, gf, most, d, e, was, now, low, l)
    case Inr{Inl{+u}}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
        [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{5n}}}],
        [e, gf, b, most, coal, cf], (c, (u, Unit{})), {==})
    case Inr{Inr{+u}}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
        [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{5n}}}],
        [e, gf, b, most, sand, sf], (s, (u, Unit{})), {==})

def Groups(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +gf: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat) -> Type:
  Group(a, b, owed, done, gf, coal, cf, sand, sf) & Group(a, b, owed, done, gf, coal, cf, sand, sf)

def group_again(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +gf: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat,
  g: Group(a, b, owed, done, gf, coal, cf, sand, sf)) -> Groups(a, b, owed, done, gf, coal, cf, sand, sf):
  match g:
    case Inl{Inl{+x}}:
      (Inl{Inl{x}}, Inl{Inl{x}})
    case Inl{Inr{+x}}:
      (Inl{Inr{x}}, Inl{Inr{x}})
    case Inr{Inl{+x}}:
      (Inr{Inl{x}}, Inr{Inl{x}})
    case Inr{Inr{+x}}:
      (Inr{Inr{x}}, Inr{Inr{x}})

def low_on(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +ga: Nat, +gb: Nat, +gf: Nat,
  +most: Nat, +d: Nat, +e: Nat, +was: Lag(d, ca, cf, sa, sf, ga, gf, most), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)),
  lc: H.Line(ca, cb, owed, done, cf), ls: H.Line(sa, sb, owed, done, sf), lg: Group(ga, gb, owed, done, gf, cb, cf, sb, sf),
  why: Why(owed, done, cb, cf, sb, sf, gb, gf)) -> T.Le(e, most):
  (+two, +dg) = was
  match why:
    case Inl{r}:
      H.low_after(owed, done, ca, cb, cf, sa, sb, sf, most, d, e, two, now, lc, ls, r)
    case Inr{+short}:
      group_low(ga, gb, owed, done, gf, cb, cf, sb, sf, most, d, e, dg, now, short,
        +c => H.line_low(ca, cb, owed, done, cf, most, d, e, H.lag_coal(d, ca, cf, sa, sf, most, two), now, c, lc),
        +s => H.line_low(sa, sb, owed, done, sf, most, d, e, H.lag_sand(d, ca, cf, sa, sf, most, two), now, s, ls), lg)

def lag_on(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +ga: Nat, +gb: Nat, +gf: Nat,
  +most: Nat, +d: Nat, +e: Nat, +was: Lag(d, ca, cf, sa, sf, ga, gf, most), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)),
  lc: H.Lines(ca, cb, owed, done, cf), ls: H.Lines(sa, sb, owed, done, sf), lg: Groups(ga, gb, owed, done, gf, cb, cf, sb, sf),
  why: Why(owed, done, cb, cf, sb, sf, gb, gf)) -> Lag(e, cb, cf, sb, sf, gb, gf, most):
  (c1, c2) = lc
  (s1, s2) = ls
  (g1, g2) = lg
  +low = {low_on(owed, done, ca, cb, cf, sa, sb, sf, ga, gb, gf, most, d, e, was, now, c1, s1, g1, why) : T.Le(e, most)}
  +two = {M.fst(H.Lag(d, ca, cf, sa, sf, most), T.Le(Nat.add(d, gf), Nat.add(ga, most)), was) : H.Lag(d, ca, cf, sa, sf, most)}
  +dg = {M.snd(H.Lag(d, ca, cf, sa, sf, most), T.Le(Nat.add(d, gf), Nat.add(ga, most)), was) : T.Le(Nat.add(d, gf), Nat.add(ga, most))}
  +c = {H.line_kept(ca, cb, owed, done, cf, most, d, e, H.lag_coal(d, ca, cf, sa, sf, most, two), now, low, c2) :
    T.Le(Nat.add(e, cf), Nat.add(cb, most))}
  +s = {H.line_kept(sa, sb, owed, done, sf, most, d, e, H.lag_sand(d, ca, cf, sa, sf, most, two), now, low, s2) :
    T.Le(Nat.add(e, sf), Nat.add(sb, most))}
  ((low, (c, s)), group_kept(ga, gb, owed, done, gf, cb, cf, sb, sf, most, d, e, dg, now, low, c, s, g2))

def even(+coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +group: Nat, +gf: Nat, +most: Nat, +fc: T.Le(cf, most), +fs: T.Le(sf, most),
  +fg: T.Le(gf, most)) -> Lag(0n, coal, cf, sand, sf, group, gf, most):
  (H.even(coal, cf, sand, sf, most, fc, fs),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [gf, group, most], (fg, Unit{}), {==}))

# The lag after a tick: what is owed on top, less what was done, or none.
def After(+owed: Nat, +done: Nat, +d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +group: Nat, +gf: Nat, +most: Nat) -> Type:
  &f:Nat -> M.Both(T.Le(Nat.add(d, owed), Nat.add(f, done)), Lag(f, coal, cf, sand, sf, group, gf, most))

def after_from(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +ga: Nat, +gb: Nat, +gf: Nat,
  +most: Nat, +d: Nat, +e: Nat, +was: Lag(d, ca, cf, sa, sf, ga, gf, most),
  lc: H.Line(ca, cb, owed, done, cf), ls: H.Line(sa, sb, owed, done, sf), lg: Group(ga, gb, owed, done, gf, cb, cf, sb, sf),
  why: Why(owed, done, cb, cf, sb, sf, gb, gf), +q: {Nat.add(done, e) == Nat.add(d, owed) : Nat}) ->
    After(owed, done, d, cb, cf, sb, sf, gb, gf, most):
  +u = {A.le_of_eq(Nat.add(done, e), Nat.add(d, owed), q) : T.Le(Nat.add(done, e), Nat.add(d, owed))}
  +v = {A.le_of_eq(Nat.add(d, owed), Nat.add(done, e), Equal.sym(Nat, Nat.add(done, e), Nat.add(d, owed), q)) :
    T.Le(Nat.add(d, owed), Nat.add(done, e))}
  (e, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}],
      [d, owed, done, e], (v, Unit{}), {==}),
    lag_on(owed, done, ca, cb, cf, sa, sb, sf, ga, gb, gf, most, d, e, was,
      T.lin(T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}],
        [d, owed, done, e], (u, Unit{}), {==}),
      H.again(ca, cb, owed, done, cf, lc), H.again(sa, sb, owed, done, sf, ls), group_again(ga, gb, owed, done, gf, cb, cf, sb, sf, lg), why)))

def after_gap(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +ga: Nat, +gb: Nat, +gf: Nat,
  +most: Nat, +d: Nat, +was: Lag(d, ca, cf, sa, sf, ga, gf, most),
  lc: H.Line(ca, cb, owed, done, cf), ls: H.Line(sa, sb, owed, done, sf), lg: Group(ga, gb, owed, done, gf, cb, cf, sb, sf),
  why: Why(owed, done, cb, cf, sb, sf, gb, gf), gap: (&e:Nat -> {Nat.add(done, e) == Nat.add(d, owed) : Nat})) ->
    After(owed, done, d, cb, cf, sb, sf, gb, gf, most):
  (+e, q) = gap
  after_from(owed, done, ca, cb, cf, sa, sb, sf, ga, gb, gf, most, d, e, was, lc, ls, lg, why, q)

def after_on(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +ga: Nat, +gb: Nat, +gf: Nat,
  +most: Nat, +d: Nat, +was: Lag(d, ca, cf, sa, sf, ga, gf, most), +fc: T.Le(cf, most), +fs: T.Le(sf, most), +fg: T.Le(gf, most),
  lc: H.Line(ca, cb, owed, done, cf), ls: H.Line(sa, sb, owed, done, sf), lg: Group(ga, gb, owed, done, gf, cb, cf, sb, sf),
  why: Why(owed, done, cb, cf, sb, sf, gb, gf),
  side: T.Le(done, Nat.add(d, owed)) | M.Yes(Nat.is_lt(Nat.add(d, owed), done))) -> After(owed, done, d, cb, cf, sb, sf, gb, gf, most):
  match side:
    case Inl{+some}:
      after_gap(owed, done, ca, cb, cf, sa, sb, sf, ga, gb, gf, most, d, was, lc, ls, lg, why, A.le_diff(done, Nat.add(d, owed), some))
    case Inr{+none}:
      (0n, (A.lt_le(Nat.add(d, owed), done, none), even(cb, cf, sb, sf, gb, gf, most, fc, fs, fg)))

def behind_most(+d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +group: Nat, +gf: Nat, +most: Nat, l: Lag(d, coal, cf, sand, sf, group, gf, most)) ->
    T.Le(d, most):
  (two, g) = l
  (a, rest) = two
  a

# What a tick has to show, with a ghost of the proof's choice.
def Turn3(~S: Data, ~step: S -> S, ~work: S -> Nat, ~E: Data, ~G: Data, ~Inv: E -> G -> S -> Data,
  ~coal: E -> G -> S -> Nat, ~sand: E -> G -> S -> Nat, ~group: E -> G -> S -> Nat, ~owed: E -> Nat, ~per: E -> Nat,
  ~cf: E -> Nat, ~sf: E -> Nat, ~gf: E -> Nat, +e: E, +g: G, +x: S) -> Type:
  &h:G -> (Inv(e, h, step(x)) &
    (H.Line(coal(e, g, x), coal(e, h, step(x)), owed(e), Nat.mul(per(e), work(x)), cf(e)) &
      (H.Line(sand(e, g, x), sand(e, h, step(x)), owed(e), Nat.mul(per(e), work(x)), sf(e)) &
        (Group(group(e, g, x), group(e, h, step(x)), owed(e), Nat.mul(per(e), work(x)), gf(e),
            coal(e, h, step(x)), cf(e), sand(e, h, step(x)), sf(e)) &
          Why(owed(e), Nat.mul(per(e), work(x)), coal(e, h, step(x)), cf(e), sand(e, h, step(x)), sf(e), group(e, h, step(x)), gf(e))))))

# The counting law with three marks.
law three_marks:
  for ~S: Data
  for ~step: S -> S
  for ~work: S -> Nat
  for ~E: Data
  for ~G: Data
  for ~Inv: E -> G -> S -> Data
  for ~coal: E -> G -> S -> Nat
  for ~sand: E -> G -> S -> Nat
  for ~group: E -> G -> S -> Nat
  for ~owed: E -> Nat
  for ~per: E -> Nat
  for ~cf: E -> Nat
  for ~sf: E -> Nat
  for ~gf: E -> Nat
  for ~most: E -> Nat
  for ~turn: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) ->
    Turn3(~S, ~step, ~work, ~E, ~G, ~Inv, ~coal, ~sand, ~group, ~owed, ~per, ~cf, ~sf, ~gf, e, g, x)
  for ~coal_fits: @+e:E -> T.Le(cf(e), most(e))
  for ~sand_fits: @+e:E -> T.Le(sf(e), most(e))
  for ~group_fits: @+e:E -> T.Le(gf(e), most(e))
  for +e: E
  for +g: G
  for +s: S
  for +i: Inv(e, g, s)
  H.Behind(~S, ~step, ~work, owed(e), per(e), most(e), s)

def climb_go(+t: Nat, +owed: Nat, +per: Nat, +w: Nat, +r: Nat, +d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +group: Nat,
  +gf: Nat, +most: Nat, now: After(owed, Nat.mul(per, w), d, coal, cf, sand, sf, group, gf, most),
  more: @+e:Nat -> @+l:Lag(e, coal, cf, sand, sf, group, gf, most) -> T.Le(Nat.add(Nat.mul(owed, t), e), Nat.add(Nat.mul(per, r), most))) ->
    T.Le(Nat.add(Nat.mul(owed, 1n+t), d), Nat.add(Nat.mul(per, Nat.add(w, r)), most)):
  (+e, both) = now
  (sum, lag) = both
  H.booked(owed, per, t, w, r, most, d, e, sum, more(e, lag))

def climb_turn(
  ~S: Data, ~step: S -> S, ~work: S -> Nat, ~E: Data, ~G: Data, ~Inv: E -> G -> S -> Data,
  ~coal: E -> G -> S -> Nat, ~sand: E -> G -> S -> Nat, ~group: E -> G -> S -> Nat, ~owed: E -> Nat, ~per: E -> Nat,
  ~cf: E -> Nat, ~sf: E -> Nat, ~gf: E -> Nat, ~most: E -> Nat, +p: Nat, +e: E, +g: G, +x: S, +d: Nat,
  +lag: Lag(d, coal(e, g, x), cf(e), sand(e, g, x), sf(e), group(e, g, x), gf(e), most(e)),
  +fc: T.Le(cf(e), most(e)), +fs: T.Le(sf(e), most(e)), +fg: T.Le(gf(e), most(e)),
  now: Turn3(~S, ~step, ~work, ~E, ~G, ~Inv, ~coal, ~sand, ~group, ~owed, ~per, ~cf, ~sf, ~gf, e, g, x),
  more: @+h:G -> @+i:Inv(e, h, step(x)) -> @+f:Nat -> @+l:Lag(f, coal(e, h, step(x)), cf(e), sand(e, h, step(x)), sf(e), group(e, h, step(x)), gf(e), most(e)) ->
    T.Le(Nat.add(Nat.mul(owed(e), p), f), Nat.add(Nat.mul(per(e), C.made(~S, ~step, ~work, p, step(x))), most(e)))) ->
    T.Le(Nat.add(Nat.mul(owed(e), 1n+p), d), Nat.add(Nat.mul(per(e), C.made(~S, ~step, ~work, 1n+p, x)), most(e))):
  (+h, r1) = now
  (i, r2) = r1
  (lc, r3) = r2
  (ls, r4) = r3
  (lg, why) = r4
  climb_go(p, owed(e), per(e), work(x), C.made(~S, ~step, ~work, p, step(x)), d, coal(e, h, step(x)), cf(e), sand(e, h, step(x)), sf(e),
    group(e, h, step(x)), gf(e), most(e),
    after_on(owed(e), Nat.mul(per(e), work(x)), coal(e, g, x), coal(e, h, step(x)), cf(e), sand(e, g, x), sand(e, h, step(x)), sf(e),
      group(e, g, x), group(e, h, step(x)), gf(e), most(e), d, lag, fc, fs, fg, lc, ls, lg, why,
      A.le_or_gt(Nat.mul(per(e), work(x)), Nat.add(d, owed(e)))),
    more(h, i))

def climb(
  ~S: Data, ~step: S -> S, ~work: S -> Nat, ~E: Data, ~G: Data, ~Inv: E -> G -> S -> Data,
  ~coal: E -> G -> S -> Nat, ~sand: E -> G -> S -> Nat, ~group: E -> G -> S -> Nat, ~owed: E -> Nat, ~per: E -> Nat,
  ~cf: E -> Nat, ~sf: E -> Nat, ~gf: E -> Nat, ~most: E -> Nat,
  ~turn: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) -> Turn3(~S, ~step, ~work, ~E, ~G, ~Inv, ~coal, ~sand, ~group, ~owed, ~per, ~cf, ~sf, ~gf, e, g, x),
  ~coal_fits: @+e:E -> T.Le(cf(e), most(e)), ~sand_fits: @+e:E -> T.Le(sf(e), most(e)), ~group_fits: @+e:E -> T.Le(gf(e), most(e)),
  t: Nat, +e: E, +g: G, +x: S, +i: Inv(e, g, x), +d: Nat,
  +lag: Lag(d, coal(e, g, x), cf(e), sand(e, g, x), sf(e), group(e, g, x), gf(e), most(e))) ->
    T.Le(Nat.add(Nat.mul(owed(e), t), d), Nat.add(Nat.mul(per(e), C.made(~S, ~step, ~work, t, x)), most(e))):
  match t:
    case 0n:
      %Equal.sym(Nat, Nat.mul(owed(e), 0n), 0n, A.mul_zero(owed(e))) :
        T.Le(Nat.add(_, d), Nat.add(Nat.mul(per(e), C.made(~S, ~step, ~work, 0n, x)), most(e)))
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}],
        [d, Nat.mul(per(e), 0n), most(e)],
        (behind_most(d, coal(e, g, x), cf(e), sand(e, g, x), sf(e), group(e, g, x), gf(e), most(e), lag), Unit{}), {==})
    case 1n++p:
      climb_turn(~S, ~step, ~work, ~E, ~G, ~Inv, ~coal, ~sand, ~group, ~owed, ~per, ~cf, ~sf, ~gf, ~most, p, e, g, x, d, lag, coal_fits(e), sand_fits(e), group_fits(e), turn(e, g, x, i),
        +h => +j => +f => +l => climb(~S, ~step, ~work, ~E, ~G, ~Inv, ~coal, ~sand, ~group, ~owed, ~per, ~cf, ~sf, ~gf, ~most, ~turn, ~coal_fits, ~sand_fits, ~group_fits, p, e, h, step(x), j, f, l))

def three_marks(S, step, work, E, G, Inv, coal, sand, group, owed, per, cf, sf, gf, most, turn, coal_fits, sand_fits, group_fits, e, g, s, i):
  +t => T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}],
    [Nat.mul(owed(e), t), Nat.mul(per(e), C.made(~S, ~step, ~work, t, s)), most(e)],
    (climb(~S, ~step, ~work, ~E, ~G, ~Inv, ~coal, ~sand, ~group, ~owed, ~per, ~cf, ~sf, ~gf, ~most, ~turn, ~coal_fits, ~sand_fits, ~group_fits, t, e, g, s, i, 0n,
      even(coal(e, g, s), cf(e), sand(e, g, s), sf(e), group(e, g, s), gf(e), most(e), coal_fits(e), sand_fits(e), group_fits(e))), Unit{}), {==})

# ---- What the feeds bring, for every plant and any arrivals ----
#
# The only fact about the supply that the counts of coal and sand need. came is
# what arrived this tick, in 1 / unit of an item, on top of what waited (level).
# It may be any amount; asked is all that is used of it.

# Everything that came was placed, or waits; or the backlog is at its cap of 5.
def Brought(+unit: Nat, f: B.Fill, +level: Nat, +asked: Nat) -> Type:
  match f:
    case B.Fill{+now, +count, w}:
      T.Le(Nat.add(level, asked), Nat.add(Nat.mul(count, unit), now)) | T.Le(Nat.mul(5n, unit), now)

# No round loses anything.
def Whole(+unit: Nat, f: B.Fill, +top: Nat) -> Data:
  match f:
    case B.Fill{level, count, w}:
      T.Le(top, Nat.add(Nat.mul(count, unit), level))

def gave_all(got: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +top: Nat, +ripe: T.Le(unit, level),
  +h: T.Le(top, Nat.add(Nat.mul(count, unit), level))) -> Whole(unit, B.fed(got, level, unit, count, w), top):
  match got:
    case Some{v}:
      T.lin(T.Claim{T.V{4n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}},
        [T.Claim{T.V{3n}, T.Plus{T.V{0n}, T.V{2n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}],
        [unit, Nat.mul(count, unit), Nat.sub(level, unit), level, top],
        (A.le_of_eq(level, Nat.add(unit, Nat.sub(level, unit)), Equal.sym(Nat, Nat.add(unit, Nat.sub(level, unit)), level, A.add_sub_of_le(unit, level, ripe))),
          (h, Unit{})), {==})
    case None{}:
      h

def round_all(ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +w: B.Work, +level: Nat, +unit: Nat, +count: Nat, +top: Nat, +e: {Nat.is_le(unit, level) == ripe : Bool},
  +h: T.Le(top, Nat.add(Nat.mul(count, unit), level))) ->
    Whole(unit, B.fed(B.ripe_give(ripe, parts, t, to, dir, f, item, w), level, unit, count, w), top):
  match ripe:
    case True{}:
      gave_all(B.give(parts, t, to, dir, f, item, w), level, unit, count, w, top, e, h)
    case False{}:
      h

def rounds_all(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat,
  +item: M.Item, f: B.Fill, +top: Nat, +h: Whole(unit, f, top)) -> Whole(unit, B.fill.go(n, parts, t, to, dir, back, unit, item, f), top):
  match n f:
    case 0n f:
      h
    case 1n+p B.Fill{+level, +count, +w}:
      rounds_all(p, parts, t, to, dir, back, unit, item,
        B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w), level, unit, count, w), top,
        round_all(Nat.is_le(unit, level), parts, t, to, dir, B.supply(back), item, w, level, unit, count, top, {==}, h))

def least_of(+a: Nat, +b: Nat) -> T.Le(a, Nat.min(a, b)) | T.Le(b, Nat.min(a, b)):
  match a b:
    case 0n b:
      Inl{{==}}
    case 1n++p 0n:
      Inr{{==}}
    case 1n++p 1n++q:
      least_of(p, q)

def capped_side(+count: Nat, +unit: Nat, +level: Nat, +now: Nat, +was: Nat, +asked: Nat, +came: Nat, +enough: T.Le(asked, came),
  +h: T.Le(Nat.add(came, was), Nat.add(Nat.mul(count, unit), level)), side: T.Le(level, now) | T.Le(Nat.mul(5n, unit), now)) ->
    T.Le(Nat.add(was, asked), Nat.add(Nat.mul(count, unit), now)) | T.Le(Nat.mul(5n, unit), now):
  match side:
    case Inl{+x}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
        [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}],
        [was, asked, Nat.mul(count, unit), now, came, level], (enough, (h, (x, Unit{}))), {==})}
    case Inr{x}:
      Inr{x}

def capped_all(+unit: Nat, f: B.Fill, +was: Nat, +asked: Nat, +came: Nat, +enough: T.Le(asked, came), +h: Whole(unit, f, Nat.add(came, was))) ->
    Brought(unit, B.capped(unit, f), was, asked):
  match f:
    case B.Fill{+level, +count, w}:
      capped_side(count, unit, level, Nat.min(level, Nat.mul(5n, unit)), was, asked, came, enough, h, least_of(level, Nat.mul(5n, unit)))

# For any arrivals: came is free, and only came >= asked is used.
law arrivals_bring:
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +to: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +back: Nat
  for +item: M.Item
  for +unit: Nat
  for +level: Nat
  for +w: B.Work
  for +came: Nat
  for +asked: Nat
  for +enough: T.Le(asked, came)
  Brought(unit, B.capped(unit, B.fill.go(6n, parts, t, to, dir, back, unit, item, B.Fill{Nat.add(came, level), 0n, w})), level, asked)

def arrivals_bring(parts, t, to, dir, back, item, unit, level, w, came, asked, enough):
  capped_all(unit, B.fill.go(6n, parts, t, to, dir, back, unit, item, B.Fill{Nat.add(came, level), 0n, w}), level, asked, came, enough,
    rounds_all(6n, parts, t, to, dir, back, unit, item, B.Fill{Nat.add(came, level), 0n, w}, Nat.add(came, level), A.le_refl(Nat.add(came, level))))

# The law's feed is one such: its rate arrives in every tick.
law feed_brings:
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +to: Maybe<&2, Nat>
  for +dir: Game.Rot
  for +back: Nat
  for +item: M.Item
  for +r: R.Rate
  for +level: Nat
  for +w: B.Work
  for +asked: Nat
  for +enough: T.Le(asked, R.num(r))
  Brought(R.den(r), B.fill(B.Feed{to, dir, back, item, r}, parts, t, level, w), level, asked)

def feed_brings(parts, t, to, dir, back, item, r, level, w, asked, enough):
  arrivals_bring(parts, t, to, dir, back, item, R.den(r), level, w, R.num(r), asked, enough)

# ---- One line of the counts, from one item's books ----
#
# items, begun: the items held and the smelter-ticks done of crafts under way,
# before and after the tick. put: how many the feed placed. each: the ticks of
# work in one item (40 for a coal, 20 for a sand). books: an item placed is held
# or was used, and a tick of work either goes on with a craft or ends one, which
# uses its items up.
law item_line:
  for +each: Nat
  for +unit: Nat
  for +items: Nat
  for +begun: Nat
  for +level: Nat
  for +items2: Nat
  for +begun2: Nat
  for +level2: Nat
  for +put: Nat
  for +work: Nat
  for +asked: Nat
  for +held: Nat
  for +held2: Nat
  for +was: {Nat.add(held, Nat.mul(unit, begun)) == Nat.add(Nat.mul(unit, Nat.mul(each, items)), Nat.mul(each, level)) : Nat}
  for +now: {Nat.add(held2, Nat.mul(unit, begun2)) == Nat.add(Nat.mul(unit, Nat.mul(each, items2)), Nat.mul(each, level2)) : Nat}
  for +books: {Nat.add(Nat.mul(each, items2), Nat.add(begun, work)) == Nat.add(Nat.mul(each, Nat.add(items, put)), begun2) : Nat}
  for came: T.Le(Nat.add(level, asked), Nat.add(Nat.mul(put, unit), level2)) | T.Le(Nat.mul(5n, unit), level2)
  T.Le(Nat.add(held, Nat.mul(each, asked)), Nat.add(held2, Nat.mul(unit, work))) | T.Le(Nat.mul(5n, unit), level2)

def spread_books(+u: Nat, +x: Nat, +i: Nat, +p: Nat, +b2: Nat, +y: Nat, +b: Nat, +w: Nat,
  +h: T.Le(Nat.add(Nat.mul(x, Nat.add(i, p)), b2), Nat.add(y, Nat.add(b, w)))) ->
    T.Le(Nat.add(Nat.add(Nat.mul(u, Nat.mul(x, i)), Nat.mul(u, Nat.mul(x, p))), Nat.mul(u, b2)),
      Nat.add(Nat.mul(u, y), Nat.add(Nat.mul(u, b), Nat.mul(u, w)))):
  +r = {Nat.add(Nat.mul(u, y), Nat.add(Nat.mul(u, b), Nat.mul(u, w))) : Nat}
  %A.mul_add(u, Nat.mul(x, i), Nat.mul(x, p)) : T.Le(Nat.add(_, Nat.mul(u, b2)), r)
  %A.mul_add(u, Nat.add(Nat.mul(x, i), Nat.mul(x, p)), b2) : T.Le(_, r)
  %A.mul_add(x, i, p) : T.Le(Nat.mul(u, Nat.add(_, b2)), r)
  %A.mul_add(u, b, w) : T.Le(Nat.mul(u, Nat.add(Nat.mul(x, Nat.add(i, p)), b2)), Nat.add(Nat.mul(u, y), _))
  %A.mul_add(u, y, Nat.add(b, w)) : T.Le(Nat.mul(u, Nat.add(Nat.mul(x, Nat.add(i, p)), b2)), _)
  A.mul_le_mul_l(u, Nat.add(Nat.mul(x, Nat.add(i, p)), b2), Nat.add(y, Nat.add(b, w)), h)

def spread_came(+u: Nat, +x: Nat, +level: Nat, +asked: Nat, +put: Nat, +level2: Nat,
  +h: T.Le(Nat.add(level, asked), Nat.add(Nat.mul(put, u), level2))) ->
    T.Le(Nat.add(Nat.mul(x, level), Nat.mul(x, asked)), Nat.add(Nat.mul(u, Nat.mul(x, put)), Nat.mul(x, level2))):
  +l = {Nat.add(Nat.mul(x, level), Nat.mul(x, asked)) : Nat}
  %R.mul_left(x, u, put) : T.Le(l, Nat.add(_, Nat.mul(x, level2)))
  %A.mul_comm(put, u) : T.Le(l, Nat.add(Nat.mul(x, _), Nat.mul(x, level2)))
  %A.mul_add(x, Nat.mul(put, u), level2) : T.Le(l, _)
  %A.mul_add(x, level, asked) : T.Le(_, Nat.mul(x, Nat.add(Nat.mul(put, u), level2)))
  A.mul_le_mul_l(x, Nat.add(level, asked), Nat.add(Nat.mul(put, u), level2), h)

def item_line(each, unit, items, begun, level, items2, begun2, level2, put, work, asked, held, held2, was, now, books, came):
  match came:
    case Inr{x}:
      Inr{x}
    case Inl{+x}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{10n}}, T.Plus{T.V{4n}, T.V{8n}}},
        [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
          T.Claim{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{4n}, T.V{5n}}},
          T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{9n}}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.V{8n}}}},
          T.Claim{T.Plus{T.V{3n}, T.V{10n}}, T.Plus{T.V{9n}, T.V{7n}}}],
        [held, Nat.mul(unit, begun), Nat.mul(unit, Nat.mul(each, items)), Nat.mul(each, level), held2, Nat.mul(unit, begun2),
          Nat.mul(unit, Nat.mul(each, items2)), Nat.mul(each, level2), Nat.mul(unit, work), Nat.mul(unit, Nat.mul(each, put)), Nat.mul(each, asked)],
        (A.le_of_eq(Nat.add(held, Nat.mul(unit, begun)), Nat.add(Nat.mul(unit, Nat.mul(each, items)), Nat.mul(each, level)), was),
          (A.le_of_eq(Nat.add(Nat.mul(unit, Nat.mul(each, items2)), Nat.mul(each, level2)), Nat.add(held2, Nat.mul(unit, begun2)),
              Equal.sym(Nat, Nat.add(held2, Nat.mul(unit, begun2)), Nat.add(Nat.mul(unit, Nat.mul(each, items2)), Nat.mul(each, level2)), now)),
            (spread_books(unit, each, items, put, begun2, Nat.mul(each, items2), begun, work,
                A.le_of_eq(Nat.add(Nat.mul(each, Nat.add(items, put)), begun2), Nat.add(Nat.mul(each, items2), Nat.add(begun, work)),
                  Equal.sym(Nat, Nat.add(Nat.mul(each, items2), Nat.add(begun, work)), Nat.add(Nat.mul(each, Nat.add(items, put)), begun2), books))),
              (spread_came(unit, each, level, asked, put, level2, x), Unit{})))), {==})}

# ---- From the lag to Runs(7n, q) ----

# The print with these rates at its inlets, and its start.
def print7(+c: R.Rate, +s: R.Rate) -> B.Design:
  Tb.made(Tb.chosen(7n), c, s)

def start7(+c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck) -> B.Live:
  L.start(L.Filed{}, B.Job{print7(c, s), t, l})

# What is left to show: at any two supplies a second that hold what r silicon a
# second uses, and that the inlets carry, the smelters keep up, for every luck.
# Nothing is said of a supply that is less than the inlets were asked for.
def KeepsUp(+r: R.Rate, +c: R.Rate, +s: R.Rate) -> Type:
  @+l:B.Luck -> H.Steady(start7(c, s, M.Nominal{}, l), start7(c, s, M.Float{}, l), r)

def Enough7(+r: R.Rate, +c: R.Rate, +s: R.Rate) -> Data:
  M.Both(M.Both(R.Le(r, c), R.Le(R.scale(2n, r), s)), M.Both(R.Le(c, R.Rate{11n, 0n}), R.Le(s, R.Rate{30n, 0n})))

def feeds_in(s: B.Site) -> +List<B.Feed>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      feeds

def parts_in(m: B.Plant) -> +List<B.Part>:
  match m:
    case B.Plant{parts, feeds}:
      parts

# The feeds don't depend on the rates, nor on the luck.
def feeds7(+c: R.Rate, +s: R.Rate) -> {feeds_in(B.site(print7(c, s))) ==
    [B.Feed{Some{18n}, Game.North{}, 23n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{19n}, Game.West{}, 24n, M.Sand{}, R.per_tick(s)}] : +List<B.Feed>}:
  {==}

def plant_feeds(s: B.Site, +t: M.Timing, l: B.Luck) ->
    {B.plant_of(s, t, l) == B.Plant{parts_in(B.plant_of(s, t, l)), feeds_in(s)} : B.Plant}:
  match s l:
    case B.Site{places, feeds, nodes, own} B.Luck{orders, used}:
      {==}

def frugal7(+r: R.Rate, +l: B.Luck) -> H.Frugal(start7(r, R.scale(2n, r), M.Nominal{}, l), r):
  +d = {print7(r, R.scale(2n, r)) : B.Design}
  +s = {B.site(d) : B.Site}
  +m = {B.plant_of(s, M.Nominal{}, l) : B.Plant}
  +st = {B.start(s, l, Bool.not(B.placed(d)) || B.dock_short(s, l)) : B.State}
  %Equal.sym(B.Plant, m, B.Plant{parts_in(m), feeds_in(s)}, plant_feeds(s, M.Nominal{}, l)) : H.Frugal(B.Live{_, st}, r)
  %Equal.sym(+List<B.Feed>, feeds_in(s), [B.Feed{Some{18n}, Game.North{}, 23n, M.Coal{}, R.per_tick(r)},
    B.Feed{Some{19n}, Game.West{}, 24n, M.Sand{}, R.per_tick(R.scale(2n, r))}], feeds7(r, R.scale(2n, r))) :
    H.Frugal(B.Live{B.Plant{parts_in(m), _}, st}, r)
  H.frugal_fed(parts_in(m), Some{18n}, Game.North{}, 23n, Some{19n}, Game.West{}, 24n, r, st)

# ---- The supplies that Law.keeps offers ----

def no_more(+u: R.Rate, r: R.Rate, h: R.Le(u, R.add(r, R.Rate{0n, 0n}))) -> R.Le(u, r):
  match u r:
    case R.Rate{+a, +p} R.Rate{+n, +q}:
      +e = {A.mul_one(n) : {Nat.mul(n, 1n) == n : Nat}}
      +f = {A.mul_one(q) : {Nat.mul(q, 1n) == q : Nat}}
      +g = {A.add_zero(Nat.mul(n, 1n)) : {Nat.add(Nat.mul(n, 1n), 0n) == Nat.mul(n, 1n) : Nat}}
      %e : T.Le(Nat.mul(a, 1n+q), Nat.mul(_, 1n+p))
      %g : T.Le(Nat.mul(a, 1n+q), Nat.mul(_, 1n+p))
      %f : T.Le(Nat.mul(a, 1n+_), Nat.mul(Nat.add(Nat.mul(n, 1n), 0n), 1n+p))
      h

def either(a: Bool, -b: Bool, h: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def pick(+u: R.Rate, +r: R.Rate, h: R.Le(u, r) | R.Le(u, R.add(r, R.Rate{0n, 0n}))) -> R.Le(u, r):
  match h:
    case Inl{x}:
      x
    case Inr{x}:
      no_more(u, r, x)

# One inlet that brought u: what it is offered is no less, and the block carries it.
def one_more(+u: R.Rate, +r: R.Rate, +cap: R.Rate, -rest: Bool,
  +h: M.Yes(R.is_le(r, cap) && ((R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n}))) && rest))) -> M.Both(R.Le(u, r), R.Le(r, cap)):
  +a = {R.is_le(r, cap) : Bool}
  +b = {R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n})) : Bool}
  (pick(u, r, either(R.is_le(u, r), R.is_le(u, R.add(r, R.Rate{0n, 0n})), M.left(b, rest, M.right(a, b && rest, h)))), M.left(a, b && rest, h))

def after_one(+u: R.Rate, +r: R.Rate, +cap: R.Rate, -rest: Bool,
  h: M.Yes(R.is_le(r, cap) && ((R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n}))) && rest))) -> M.Yes(rest):
  M.right(R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n})), rest,
    M.right(R.is_le(r, cap), (R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n}))) && rest, h))

def both_fit(+u: R.Rate, +c: R.Rate, +s: R.Rate, a: M.Both(R.Le(u, c), R.Le(c, R.Rate{11n, 0n})),
  b: M.Both(R.Le(R.scale(2n, u), s), R.Le(s, R.Rate{30n, 0n}))) -> Enough7(u, c, s):
  (x, y) = a
  (z, w) = b
  ((x, z), (y, w))

# Whatever is offered to the print that brings what u silicon a second uses, it
# is the same print with two other rates that hold as much.
def Offered(+u: R.Rate, +rs: +List<R.Rate>) -> Type:
  &c:R.Rate -> &s:R.Rate -> ({L.supplied(print7(u, R.scale(2n, u)), rs) == print7(c, s) : B.Design} & Enough7(u, c, s))

def offered7(+w: R.Rate, +cb: R.Rate, +sb: R.Rate, rs: +List<R.Rate>, +x: R.Le(w, R.Rate{11n, 0n}), +y: R.Le(R.scale(2n, w), R.Rate{30n, 0n}),
  +ok: M.Yes(L.offers(print7(w, R.scale(2n, w)), rs, R.Request{w, cb, sb}))) -> Offered(w, rs):
  match rs:
    case Nil{}:
      (w, (R.scale(2n, w), ({==}, ((R.refl(w), R.refl(R.scale(2n, w))), (x, y)))))
    case Con{+r1, +more}:
      match more:
        case Nil{}:
          (r1, (R.scale(2n, w), ({==}, both_fit(w, r1, R.scale(2n, w), one_more(w, r1, R.Rate{11n, 0n}, True{}, ok),
            (R.refl(R.scale(2n, w)), y)))))
        case Con{+r2, +rest}:
          +z = {R.scale(2n, w) : R.Rate}
          +tail = {R.is_le(r2, R.Rate{30n, 0n}) && ((R.is_le(z, r2) || R.is_le(z, R.add(r2, R.Rate{0n, 0n}))) && True{}) : Bool}
          (r1, (r2, ({==}, both_fit(w, r1, r2, one_more(w, r1, R.Rate{11n, 0n}, tail, ok),
            one_more(z, r2, R.Rate{30n, 0n}, True{}, after_one(w, r1, R.Rate{11n, 0n}, tail, ok))))))

# ---- Runs(7n, q), from what is left to show ----

# At every request one print can serve, r silicon a second, and every such supply.
def AllKeepUp() -> Type:
  @+r:R.Rate -> @+top:R.Le(r, Tb.most(7n)) -> @+c:R.Rate -> @+s:R.Rate -> @+h:Enough7(r, c, s) -> KeepsUp(r, c, s)

# The claim is needed once for the print's own rates and once for the others.
law seven_runs:
  for own_rates: AllKeepUp()
  for all_rates: AllKeepUp()
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  Tb.Runs(7n, q)

def cap_coal(+r: R.Rate, +top: R.Le(r, Tb.most(7n))) -> R.Le(r, R.Rate{11n, 0n}):
  R.trans(r, Tb.most(7n), R.Rate{11n, 0n}, top, {==})

def cap_sand(+r: R.Rate, +top: R.Le(r, Tb.most(7n))) -> R.Le(R.scale(2n, r), R.Rate{30n, 0n}):
  R.trans(R.scale(2n, r), R.scale(2n, Tb.most(7n)), R.Rate{30n, 0n}, R.scale_mono(2n, r, Tb.most(7n), top), {==})

def own(+r: R.Rate, +top: R.Le(r, Tb.most(7n))) -> Enough7(r, r, R.scale(2n, r)):
  ((R.refl(r), R.refl(R.scale(2n, r))), (cap_coal(r, top), cap_sand(r, top)))

def at_offer(steady: AllKeepUp(), +r: R.Rate, +top: R.Le(r, Tb.most(7n)), +rs: +List<R.Rate>, +l: B.Luck, h: Offered(r, rs)) ->
    H.Steady(L.start(L.Filed{}, B.Job{L.supplied(print7(r, R.scale(2n, r)), rs), M.Nominal{}, l}),
      L.start(L.Filed{}, B.Job{L.supplied(print7(r, R.scale(2n, r)), rs), M.Float{}, l}), r):
  (+c, h1) = h
  (+s, h2) = h1
  (+e, +en) = h2
  %Equal.sym(B.Design, L.supplied(print7(r, R.scale(2n, r)), rs), print7(c, s), e) :
    H.Steady(L.start(L.Filed{}, B.Job{_, M.Nominal{}, l}), L.start(L.Filed{}, B.Job{_, M.Float{}, l}), r)
  steady(r, top, c, s, en, l)

def run_copies(own_rates: AllKeepUp(), all_rates: AllKeepUp(), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat,
  +want: Y.Wants(R.Request{w, cb, sb}), +afford: H.Affords(R.Request{w, cb, sb}), +top: R.Le(M.share(w, j), Tb.most(7n))) ->
    L.runs(L.Filed{}, R.Request{w, cb, sb}, print7(M.share(w, j), R.scale(2n, M.share(w, j))), 1n+j) &
      L.keeps(L.Filed{}, R.Request{w, cb, sb}, print7(M.share(w, j), R.scale(2n, M.share(w, j))), 1n+j):
  +r = {M.share(w, j) : R.Rate}
  +q = {R.Request{w, cb, sb} : R.Request}
  +d = {print7(r, R.scale(2n, r)) : B.Design}
  (H.runs_behind(L.Filed{}, q, d, j, afford, +l => own_rates(r, top, r, R.scale(2n, r), own(r, top), l), +l => frugal7(r, l)),
    H.keeps_behind(L.Filed{}, q, d, j, +rs => +ok => +l => at_offer(all_rates, r, top, rs, l,
      offered7(r, M.share(cb, j), M.share(sb, j), rs, cap_coal(r, top), cap_sand(r, top), ok))))

def run_many(own_rates: AllKeepUp(), all_rates: AllKeepUp(), +w: R.Rate, +cb: R.Rate, +sb: R.Rate, n: Nat,
  +want: Y.Wants(R.Request{w, cb, sb}), +afford: H.Affords(R.Request{w, cb, sb}), +enough: Tb.Covers(R.Request{w, cb, sb}, Nat.mul(n, 210n))) ->
    L.runs(L.Filed{}, R.Request{w, cb, sb}, Tb.design(7n, R.Request{w, cb, sb}, n), n) &
      L.keeps(L.Filed{}, R.Request{w, cb, sb}, Tb.design(7n, R.Request{w, cb, sb}, n), n):
  match n:
    case 0n:
      Empty.absurd(L.runs(L.Filed{}, R.Request{w, cb, sb}, Tb.design(7n, R.Request{w, cb, sb}, 0n), 0n) &
        L.keeps(L.Filed{}, R.Request{w, cb, sb}, Tb.design(7n, R.Request{w, cb, sb}, 0n), 0n), Tb.no_copies(w, cb, sb, want, enough))
    case 1n++j:
      %Equal.sym(Nat, Nat.sub(1n+j, 1n), j, Tb.pred_of(j)) :
        L.runs(L.Filed{}, R.Request{w, cb, sb}, print7(M.share(w, _), R.scale(2n, M.share(w, _))), 1n+j) &
          L.keeps(L.Filed{}, R.Request{w, cb, sb}, print7(M.share(w, _), R.scale(2n, M.share(w, _))), 1n+j)
      run_copies(own_rates, all_rates, w, cb, sb, j, want, afford, R.trans(M.share(w, j), Tb.rate(210n), Tb.most(7n), Tb.capped_rate(w, cb, sb, j, 210n, enough), {==}))

def seven_runs(own_rates, all_rates, q, want, fit):
  match q:
    case R.Request{+w, +cb, +sb}:
      (+a, +b) = fit
      run_many(own_rates, all_rates, w, cb, sb, Tb.copies(7n, R.Request{w, cb, sb}), want, (a, b), Tb.copies_enough(7n, R.Request{w, cb, sb}, {==}, want))
