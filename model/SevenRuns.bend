import Base
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Final.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./Timing.bend as T

# The 8x5 print of the table (k = 7): what its proof of Runs needs beyond
# Behind.bend. The invariant and its reasons: explore/seven/INVARIANT.md.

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
