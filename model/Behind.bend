import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Service.bend as S
import ./Timing.bend as T

# How far a print's smelters fall behind a request, and what follows for the law.
#
# Count the work a print holds as coal and as sand: how long its smelters could
# go on with what is inside. The supply adds at least what the request asks for.
# So the smelters fall behind by no more than the stock that fits, wherever the
# items go. Nothing here knows a print, the number of its smelters or a block.
#
# counted: the counting law, for any machine.
# runs_behind, keeps_behind: from "behind by at most so much, for ever" to
# Law.runs and Law.keeps, for every request.

# ---- Behind, for any machine ----

# work(x): the smelter-ticks done in the tick that starts at x. In t ticks owed
# / per * t are asked. The work done is never more than most / per short of it.
def Behind(~S: Data, ~step: S -> S, ~work: S -> Nat, +owed: Nat, +per: Nat, +most: Nat, +s: S) -> Type:
  @+t:Nat -> T.Le(Nat.mul(owed, t), Nat.add(Nat.mul(per, C.made(~S, ~step, ~work, t, s)), most))

# One tick of one line. a, b: the work held as its item before and after the
# tick. done: the work done. Either all that is owed came in, or the print is
# full of the item.
def Line(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Type:
  T.Le(Nat.add(a, owed), Nat.add(b, done)) | T.Le(full, b)

# The smelters do what is owed, or the print runs short of coal or of sand.
def Reason(+owed: Nat, +done: Nat, +coal: Nat, +coal_full: Nat, +sand: Nat, +sand_full: Nat) -> Type:
  T.Le(owed, done) | (T.Le(1n+coal, coal_full) | T.Le(1n+sand, sand_full))

# d: how far behind the smelters are, in 1 / per of a tick.
def Lag(+d: Nat, +coal: Nat, +coal_full: Nat, +sand: Nat, +sand_full: Nat, +most: Nat) -> Data:
  M.Both(T.Le(d, most), M.Both(T.Le(Nat.add(d, coal_full), Nat.add(coal, most)),
    T.Le(Nat.add(d, sand_full), Nat.add(sand, most))))

def lag_coal(+d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +most: Nat, g: Lag(d, coal, cf, sand, sf, most)) ->
    T.Le(Nat.add(d, cf), Nat.add(coal, most)):
  (a, rest) = g
  (b, c) = rest
  b

def lag_sand(+d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +most: Nat, g: Lag(d, coal, cf, sand, sf, most)) ->
    T.Le(Nat.add(d, sf), Nat.add(sand, most)):
  (a, rest) = g
  (b, c) = rest
  c

# What stays held after a tick that left e behind.
def line_kept(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, +most: Nat, +d: Nat, +e: Nat,
  +was: T.Le(Nat.add(d, full), Nat.add(a, most)), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)), +low: T.Le(e, most),
  l: Line(a, b, owed, done, full)) -> T.Le(Nat.add(e, full), Nat.add(b, most)):
  match l:
    case Inl{+in}:
      T.lin(T.Claim{T.Plus{T.V{7n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}},
        [T.Claim{T.Plus{T.V{6n}, T.V{4n}}, T.Plus{T.V{0n}, T.V{5n}}},
          T.Claim{T.Plus{T.V{7n}, T.V{3n}}, T.Plus{T.V{6n}, T.V{2n}}},
          T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}],
        [a, b, owed, done, full, most, d, e], (was, (now, (in, Unit{}))), {==})
    case Inr{+top}:
      T.lin(T.Claim{T.Plus{T.V{7n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}},
        [T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{7n}, T.V{5n}}],
        [a, b, owed, done, full, most, d, e], (top, (low, Unit{})), {==})

# A line that is not full can't let the smelters fall behind further than most.
def line_low(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, +most: Nat, +d: Nat, +e: Nat,
  +was: T.Le(Nat.add(d, full), Nat.add(a, most)), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)),
  +short: T.Le(1n+b, full), l: Line(a, b, owed, done, full)) -> T.Le(e, most):
  match l:
    case Inl{+in}:
      T.lin(T.Claim{T.V{7n}, T.V{5n}},
        [T.Claim{T.Plus{T.V{6n}, T.V{4n}}, T.Plus{T.V{0n}, T.V{5n}}},
          T.Claim{T.Plus{T.V{7n}, T.V{3n}}, T.Plus{T.V{6n}, T.V{2n}}},
          T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{4n}}],
        [a, b, owed, done, full, most, d, e], (was, (now, (in, (short, Unit{})))), {==})
    case Inr{+top}:
      Empty.absurd(T.Le(e, most), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}},
        [T.Claim{T.V{1n}, T.V{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [b, full], (top, (short, Unit{})), {==})))

# Both lines are needed twice, so what they say is asked for once more.
def Lines(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Type:
  Line(a, b, owed, done, full) & Line(a, b, owed, done, full)

def again(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, l: Line(a, b, owed, done, full)) ->
    Lines(a, b, owed, done, full):
  match l:
    case Inl{+in}:
      (Inl{in}, Inl{in})
    case Inr{+top}:
      (Inr{top}, Inr{top})

def low_after(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +most: Nat, +d: Nat, +e: Nat,
  +was: Lag(d, ca, cf, sa, sf, most), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)),
  lc: Line(ca, cb, owed, done, cf), ls: Line(sa, sb, owed, done, sf), why: Reason(owed, done, cb, cf, sb, sf)) ->
    T.Le(e, most):
  (+dm, rest) = was
  (+dc, +ds) = rest
  match why:
    case Inl{+ok}:
      T.lin(T.Claim{T.V{3n}, T.V{4n}},
        [T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{0n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{4n}}],
        [owed, done, d, e, most], (now, (ok, (dm, Unit{}))), {==})
    case Inr{Inl{+short}}:
      line_low(ca, cb, owed, done, cf, most, d, e, dc, now, short, lc)
    case Inr{Inr{+short}}:
      line_low(sa, sb, owed, done, sf, most, d, e, ds, now, short, ls)

def lag_on(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +most: Nat, +d: Nat, +e: Nat,
  +was: Lag(d, ca, cf, sa, sf, most), +now: T.Le(Nat.add(e, done), Nat.add(d, owed)),
  lc: Lines(ca, cb, owed, done, cf), ls: Lines(sa, sb, owed, done, sf), why: Reason(owed, done, cb, cf, sb, sf)) ->
    Lag(e, cb, cf, sb, sf, most):
  (c1, c2) = lc
  (s1, s2) = ls
  +dc = {lag_coal(d, ca, cf, sa, sf, most, was) : T.Le(Nat.add(d, cf), Nat.add(ca, most))}
  +ds = {lag_sand(d, ca, cf, sa, sf, most, was) : T.Le(Nat.add(d, sf), Nat.add(sa, most))}
  +low = {low_after(owed, done, ca, cb, cf, sa, sb, sf, most, d, e, was, now, c1, s1, why) : T.Le(e, most)}
  (low, (line_kept(ca, cb, owed, done, cf, most, d, e, dc, now, low, c2),
    line_kept(sa, sb, owed, done, sf, most, d, e, ds, now, low, s2)))

# Not behind at all.
def even(+coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +most: Nat, +fc: T.Le(cf, most), +fs: T.Le(sf, most)) ->
    Lag(0n, coal, cf, sand, sf, most):
  (A.zero_le(most), (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [cf, coal, most], (fc, Unit{}), {==}),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [sf, sand, most], (fs, Unit{}), {==})))

# One more tick on the books: w done now, r done later.
def booked(+owed: Nat, +per: Nat, +p: Nat, +w: Nat, +r: Nat, +most: Nat, +d: Nat, +e: Nat,
  +now: T.Le(Nat.add(d, owed), Nat.add(e, Nat.mul(per, w))),
  +more: T.Le(Nat.add(Nat.mul(owed, p), e), Nat.add(Nat.mul(per, r), most))) ->
    T.Le(Nat.add(Nat.mul(owed, 1n+p), d), Nat.add(Nat.mul(per, Nat.add(w, r)), most)):
  %Equal.sym(Nat, Nat.mul(owed, 1n+p), Nat.add(owed, Nat.mul(owed, p)), A.mul_succ(owed, p)) :
    T.Le(Nat.add(_, d), Nat.add(Nat.mul(per, Nat.add(w, r)), most))
  %Equal.sym(Nat, Nat.mul(per, Nat.add(w, r)), Nat.add(Nat.mul(per, w), Nat.mul(per, r)), A.mul_add(per, w, r)) :
    T.Le(Nat.add(Nat.add(owed, Nat.mul(owed, p)), d), Nat.add(_, most))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}},
    [T.Claim{T.Plus{T.V{5n}, T.V{0n}}, T.Plus{T.V{6n}, T.V{2n}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.Plus{T.V{3n}, T.V{4n}}}],
    [owed, Nat.mul(owed, p), Nat.mul(per, w), Nat.mul(per, r), most, d, e], (now, (more, Unit{})), {==})

# ---- The counting law ----
#
# E holds what stays fixed (the design, the request, the supply), G what the
# proof keeps on the side of the state (a ghost), Inv which pairs count.

law counted:
  for ~S: Data
  for ~step: S -> S
  for ~work: S -> Nat
  for ~E: Data
  for ~G: Data
  for ~Inv: E -> G -> S -> Data
  for ~next: E -> G -> S -> G
  for ~coal: E -> G -> S -> Nat
  for ~sand: E -> G -> S -> Nat
  for ~owed: E -> Nat
  for ~per: E -> Nat
  for ~coal_full: E -> Nat
  for ~sand_full: E -> Nat
  for ~most: E -> Nat
  for ~keep: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) -> Inv(e, next(e, g, x), step(x))
  for ~coal_line: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) ->
    Line(coal(e, g, x), coal(e, next(e, g, x), step(x)), owed(e), Nat.mul(per(e), work(x)), coal_full(e))
  for ~sand_line: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) ->
    Line(sand(e, g, x), sand(e, next(e, g, x), step(x)), owed(e), Nat.mul(per(e), work(x)), sand_full(e))
  for ~reason: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) ->
    Reason(owed(e), Nat.mul(per(e), work(x)), coal(e, next(e, g, x), step(x)), coal_full(e),
      sand(e, next(e, g, x), step(x)), sand_full(e))
  for ~coal_fits: @+e:E -> T.Le(coal_full(e), most(e))
  for ~sand_fits: @+e:E -> T.Le(sand_full(e), most(e))
  for +e: E
  for +g: G
  for +s: S
  for +i: Inv(e, g, s)
  Behind(~S, ~step, ~work, owed(e), per(e), most(e), s)

# The lag after a tick, with the balance booked needs.
def Tick(+owed: Nat, +done: Nat, +d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, +most: Nat) -> Type:
  &e:Nat -> M.Both(T.Le(Nat.add(d, owed), Nat.add(e, done)), Lag(e, coal, cf, sand, sf, most))

def tick_from(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +most: Nat, +d: Nat, +e: Nat,
  +was: Lag(d, ca, cf, sa, sf, most), lc: Line(ca, cb, owed, done, cf), ls: Line(sa, sb, owed, done, sf),
  why: Reason(owed, done, cb, cf, sb, sf), +q: {Nat.add(done, e) == Nat.add(d, owed) : Nat}) ->
    Tick(owed, done, d, cb, cf, sb, sf, most):
  +there = {A.le_of_eq(Nat.add(done, e), Nat.add(d, owed), q) : T.Le(Nat.add(done, e), Nat.add(d, owed))}
  +back = {A.le_of_eq(Nat.add(d, owed), Nat.add(done, e), Equal.sym(Nat, Nat.add(done, e), Nat.add(d, owed), q)) :
    T.Le(Nat.add(d, owed), Nat.add(done, e))}
  (e, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}],
      [d, owed, done, e], (back, Unit{}), {==}),
    lag_on(owed, done, ca, cb, cf, sa, sb, sf, most, d, e, was,
      T.lin(T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}],
        [d, owed, done, e], (there, Unit{}), {==}),
      again(ca, cb, owed, done, cf, lc), again(sa, sb, owed, done, sf, ls), why)))

def tick_gap(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +most: Nat, +d: Nat,
  +was: Lag(d, ca, cf, sa, sf, most), lc: Line(ca, cb, owed, done, cf), ls: Line(sa, sb, owed, done, sf),
  why: Reason(owed, done, cb, cf, sb, sf), gap: (&e:Nat -> {Nat.add(done, e) == Nat.add(d, owed) : Nat})) ->
    Tick(owed, done, d, cb, cf, sb, sf, most):
  (+e, q) = gap
  tick_from(owed, done, ca, cb, cf, sa, sb, sf, most, d, e, was, lc, ls, why, q)

def tick_on(+owed: Nat, +done: Nat, +ca: Nat, +cb: Nat, +cf: Nat, +sa: Nat, +sb: Nat, +sf: Nat, +most: Nat, +d: Nat,
  +was: Lag(d, ca, cf, sa, sf, most), +fc: T.Le(cf, most), +fs: T.Le(sf, most),
  lc: Line(ca, cb, owed, done, cf), ls: Line(sa, sb, owed, done, sf), why: Reason(owed, done, cb, cf, sb, sf),
  side: T.Le(done, Nat.add(d, owed)) | M.Yes(Nat.is_lt(Nat.add(d, owed), done))) -> Tick(owed, done, d, cb, cf, sb, sf, most):
  match side:
    case Inl{+some}:
      tick_gap(owed, done, ca, cb, cf, sa, sb, sf, most, d, was, lc, ls, why, A.le_diff(done, Nat.add(d, owed), some))
    case Inr{+none}:
      (0n, (A.lt_le(Nat.add(d, owed), done, none), even(cb, cf, sb, sf, most, fc, fs)))

# The tick at x, and the rest by more.
def climb_go(-S: Data, +t: Nat, +owed: Nat, +per: Nat, +w: Nat, +r: Nat, +most: Nat, +d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat,
  now: Tick(owed, Nat.mul(per, w), d, coal, cf, sand, sf, most),
  more: @+e:Nat -> @+l:Lag(e, coal, cf, sand, sf, most) -> T.Le(Nat.add(Nat.mul(owed, t), e), Nat.add(Nat.mul(per, r), most))) ->
    T.Le(Nat.add(Nat.mul(owed, 1n+t), d), Nat.add(Nat.mul(per, Nat.add(w, r)), most)):
  (+e, both) = now
  (sum, lag) = both
  booked(owed, per, t, w, r, most, d, e, sum, more(e, lag))

def climb(
  ~S: Data, ~step: S -> S, ~work: S -> Nat, ~E: Data, ~G: Data, ~Inv: E -> G -> S -> Data, ~next: E -> G -> S -> G,
  ~coal: E -> G -> S -> Nat, ~sand: E -> G -> S -> Nat, ~owed: E -> Nat, ~per: E -> Nat, ~coal_full: E -> Nat,
  ~sand_full: E -> Nat, ~most: E -> Nat,
  ~keep: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) -> Inv(e, next(e, g, x), step(x)),
  ~coal_line: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) ->
    Line(coal(e, g, x), coal(e, next(e, g, x), step(x)), owed(e), Nat.mul(per(e), work(x)), coal_full(e)),
  ~sand_line: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) ->
    Line(sand(e, g, x), sand(e, next(e, g, x), step(x)), owed(e), Nat.mul(per(e), work(x)), sand_full(e)),
  ~reason: @+e:E -> @+g:G -> @+x:S -> @+i:Inv(e, g, x) ->
    Reason(owed(e), Nat.mul(per(e), work(x)), coal(e, next(e, g, x), step(x)), coal_full(e),
      sand(e, next(e, g, x), step(x)), sand_full(e)),
  ~coal_fits: @+e:E -> T.Le(coal_full(e), most(e)), ~sand_fits: @+e:E -> T.Le(sand_full(e), most(e)),
  t: Nat, +e: E, +g: G, +x: S, +i: Inv(e, g, x), +d: Nat,
  +lag: Lag(d, coal(e, g, x), coal_full(e), sand(e, g, x), sand_full(e), most(e))) ->
    T.Le(Nat.add(Nat.mul(owed(e), t), d), Nat.add(Nat.mul(per(e), C.made(~S, ~step, ~work, t, x)), most(e))):
  match t:
    case 0n:
      %Equal.sym(Nat, Nat.mul(owed(e), 0n), 0n, A.mul_zero(owed(e))) :
        T.Le(Nat.add(_, d), Nat.add(Nat.mul(per(e), C.made(~S, ~step, ~work, 0n, x)), most(e)))
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}],
        [d, Nat.mul(per(e), 0n), most(e)],
        (M.fst(T.Le(d, most(e)), M.Both(T.Le(Nat.add(d, coal_full(e)), Nat.add(coal(e, g, x), most(e))),
          T.Le(Nat.add(d, sand_full(e)), Nat.add(sand(e, g, x), most(e)))), lag), Unit{}), {==})
    case 1n++p:
      climb_go(S, p, owed(e), per(e), work(x), C.made(~S, ~step, ~work, p, step(x)), most(e), d,
        coal(e, next(e, g, x), step(x)), coal_full(e), sand(e, next(e, g, x), step(x)), sand_full(e),
        tick_on(owed(e), Nat.mul(per(e), work(x)), coal(e, g, x), coal(e, next(e, g, x), step(x)), coal_full(e),
          sand(e, g, x), sand(e, next(e, g, x), step(x)), sand_full(e), most(e), d, lag, coal_fits(e), sand_fits(e),
          coal_line(e, g, x, i), sand_line(e, g, x, i), reason(e, g, x, i),
          A.le_or_gt(Nat.mul(per(e), work(x)), Nat.add(d, owed(e)))),
        +f => +l => climb(~S, ~step, ~work, ~E, ~G, ~Inv, ~next, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, ~most, ~keep, ~coal_line, ~sand_line, ~reason, ~coal_fits, ~sand_fits,
          p, e, next(e, g, x), step(x), keep(e, g, x, i), f, l))

def counted(S, step, work, E, G, Inv, next, coal, sand, owed, per, coal_full, sand_full, most, keep, coal_line, sand_line, reason, coal_fits, sand_fits, e, g, s, i):
  +t =>
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}],
      [Nat.mul(owed(e), t), Nat.mul(per(e), C.made(~S, ~step, ~work, t, s)), most(e)],
      (climb(~S, ~step, ~work, ~E, ~G, ~Inv, ~next, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, ~most, ~keep, ~coal_line, ~sand_line, ~reason, ~coal_fits, ~sand_fits,
        t, e, g, s, i, 0n, even(coal(e, g, s), coal_full(e), sand(e, g, s), sand_full(e), most(e), coal_fits(e), sand_fits(e))), Unit{}),
      {==})

# ---- From the lag to rates ----
#
# One copy is asked for r silicon a second. A silicon is 40 smelter-ticks, so
# its smelters owe 40 r / 60 = 2 num / (3 den) of a tick in every tick.

def owed_of(r: R.Rate) -> Nat:
  Nat.mul(2n, R.num(r))

def per_of(r: R.Rate) -> Nat:
  Nat.mul(3n, R.den(r))

# (n b) w = b (n w)
def inward(+n: Nat, +b: Nat, +w: Nat) -> {Nat.mul(Nat.mul(n, b), w) == Nat.mul(b, Nat.mul(n, w)) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(n, b), w), Nat.mul(n, Nat.mul(b, w)), Nat.mul(b, Nat.mul(n, w)),
    A.mul_assoc(n, b, w), R.mul_left(n, b, w))

# 3 (n b) w = 3 (b (n w))
def swap_in(+n: Nat, +b: Nat, +w: Nat) ->
    {Nat.mul(Nat.mul(3n, Nat.mul(n, b)), w) == Nat.mul(3n, Nat.mul(b, Nat.mul(n, w))) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(3n, Nat.mul(n, b)), w), Nat.mul(3n, Nat.mul(Nat.mul(n, b), w)), A.mul_assoc(3n, Nat.mul(n, b), w)) :
    {_ == Nat.mul(3n, Nat.mul(b, Nat.mul(n, w))) : Nat}
  Equal.cong(Nat, Nat, x => Nat.mul(3n, x), Nat.mul(Nat.mul(n, b), w), Nat.mul(b, Nat.mul(n, w)), inward(n, b, w))

# From 2 a t <= 3 (n b) w + most to 40 a t <= 60 b (n w) + 20 most.
def twenty(+a: Nat, +b: Nat, +n: Nat, +t: Nat, +w: Nat, +most: Nat,
  +h: T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(Nat.mul(Nat.mul(3n, Nat.mul(n, b)), w), most))) ->
    T.Le(Nat.mul(Nat.mul(40n, a), t), Nat.add(Nat.mul(Nat.mul(60n, b), Nat.mul(n, w)), Nat.mul(20n, most))):
  +y = {Nat.mul(b, Nat.mul(n, w)) : Nat}
  +g = {(%A.mul_assoc(2n, a, t) : T.Le(_, Nat.add(Nat.mul(3n, y), most))
    (%swap_in(n, b, w) : T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(_, most))
     h)) : T.Le(Nat.mul(2n, Nat.mul(a, t)), Nat.add(Nat.mul(3n, y), most))}
  %Equal.sym(Nat, Nat.mul(Nat.mul(40n, a), t), Nat.mul(40n, Nat.mul(a, t)), A.mul_assoc(40n, a, t)) :
    T.Le(_, Nat.add(Nat.mul(Nat.mul(60n, b), Nat.mul(n, w)), Nat.mul(20n, most)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, b), Nat.mul(n, w)), Nat.mul(60n, y), A.mul_assoc(60n, b, Nat.mul(n, w))) :
    T.Le(Nat.mul(40n, Nat.mul(a, t)), Nat.add(_, Nat.mul(20n, most)))
  T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.Times{60n, T.V{1n}}, T.Times{20n, T.V{2n}}}},
    [T.Claim{T.Times{20n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.Plus{T.Times{3n, T.V{1n}}, T.V{2n}}}}],
    [Nat.mul(a, t), y, most],
    (A.mul_le_mul_l(20n, Nat.mul(2n, Nat.mul(a, t)), Nat.add(Nat.mul(3n, y), most), g), Unit{}), {==})

# From 2 a t <= 3 (n b) w + most and w <= 40 s + kept to a t <= 60 b (n s) + (3 (n b) kept + most).
def sold_from(+a: Nat, +b: Nat, +n: Nat, +t: Nat, +w: Nat, +s: Nat, +kept: Nat, +most: Nat,
  +h: T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(Nat.mul(Nat.mul(3n, Nat.mul(n, b)), w), most)),
  +sells: T.Le(w, Nat.add(Nat.mul(40n, s), kept))) ->
    T.Le(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, b), Nat.mul(n, s)), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(n, b), kept)), most))):
  +c = {Nat.mul(n, b) : Nat}
  +x = {Nat.mul(a, t) : Nat}
  +y = {Nat.mul(c, w) : Nat}
  +z = {Nat.mul(c, s) : Nat}
  +k = {Nat.mul(c, kept) : Nat}
  +g = {(%A.mul_assoc(2n, a, t) : T.Le(_, Nat.add(Nat.mul(3n, y), most))
    (%A.mul_assoc(3n, c, w) : T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(_, most))
     h)) : T.Le(Nat.mul(2n, x), Nat.add(Nat.mul(3n, y), most))}
  +f = {(%R.mul_left(c, 40n, s) : T.Le(y, Nat.add(_, k))
    (%A.mul_add(c, Nat.mul(40n, s), kept) : T.Le(y, _)
     A.mul_le_mul_l(c, w, Nat.add(Nat.mul(40n, s), kept), sells))) : T.Le(y, Nat.add(Nat.mul(40n, z), k))}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, b), Nat.mul(n, s)), Nat.mul(60n, z),
    Equal.trans(Nat, Nat.mul(Nat.mul(60n, b), Nat.mul(n, s)), Nat.mul(60n, Nat.mul(b, Nat.mul(n, s))), Nat.mul(60n, z),
      A.mul_assoc(60n, b, Nat.mul(n, s)),
      Equal.cong(Nat, Nat, v => Nat.mul(60n, v), Nat.mul(b, Nat.mul(n, s)), z, Equal.sym(Nat, z, Nat.mul(b, Nat.mul(n, s)), inward(n, b, s))))) :
    T.Le(x, Nat.add(_, Nat.add(Nat.mul(3n, k), most)))
  +d = {T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Plus{T.Times{60n, T.V{2n}}, T.Plus{T.Times{3n, T.V{3n}}, T.V{4n}}}}},
    [T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.V{4n}}},
      T.Claim{T.Times{3n, T.V{1n}}, T.Times{3n, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}}],
    [x, y, z, k, most], (g, (A.mul_le_mul_l(3n, y, Nat.add(Nat.mul(40n, z), k), f), Unit{})), {==}) :
    T.Le(Nat.mul(2n, x), Nat.mul(2n, Nat.add(Nat.mul(60n, z), Nat.add(Nat.mul(3n, k), most))))}
  +e = {Nat.add(Nat.mul(60n, z), Nat.add(Nat.mul(3n, k), most)) : Nat}
  R.le_mul_cancel(x, e, 1n, (%A.mul_comm(2n, x) : T.Le(_, Nat.mul(e, 2n))
    (%A.mul_comm(2n, e) : T.Le(Nat.mul(2n, x), _)
     d)))

# From (60 (n b)) x <= a t + c, one copy's draw, to that of n copies.
def drawn_from(+a: Nat, +b: Nat, +n: Nat, +t: Nat, +x: Nat, +c: Nat,
  +h: T.Le(Nat.mul(Nat.mul(60n, Nat.mul(n, b)), x), Nat.add(Nat.mul(a, t), c))) ->
    T.Le(Nat.mul(Nat.mul(60n, b), Nat.mul(n, x)), Nat.add(Nat.mul(a, t), c)):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, b), Nat.mul(n, x)), Nat.mul(Nat.mul(60n, Nat.mul(n, b)), x),
    Equal.trans(Nat, Nat.mul(Nat.mul(60n, b), Nat.mul(n, x)), Nat.mul(60n, Nat.mul(b, Nat.mul(n, x))), Nat.mul(Nat.mul(60n, Nat.mul(n, b)), x),
      A.mul_assoc(60n, b, Nat.mul(n, x)),
      Equal.trans(Nat, Nat.mul(60n, Nat.mul(b, Nat.mul(n, x))), Nat.mul(60n, Nat.mul(Nat.mul(n, b), x)), Nat.mul(Nat.mul(60n, Nat.mul(n, b)), x),
        Equal.cong(Nat, Nat, v => Nat.mul(60n, v), Nat.mul(b, Nat.mul(n, x)), Nat.mul(Nat.mul(n, b), x),
          Equal.sym(Nat, Nat.mul(Nat.mul(n, b), x), Nat.mul(b, Nat.mul(n, x)), inward(n, b, x))),
        Equal.sym(Nat, Nat.mul(Nat.mul(60n, Nat.mul(n, b)), x), Nat.mul(60n, Nat.mul(Nat.mul(n, b), x)), A.mul_assoc(60n, Nat.mul(n, b), x))))) :
    T.Le(_, Nat.add(Nat.mul(a, t), c))
  h

# One copy's counts for n equal copies.
def fleet_least(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +n: Nat, +c: Nat, +s: S, +t: Nat,
  +h: T.Le(Nat.mul(num, t), Nat.add(Nat.mul(den, Nat.mul(n, C.made(~S, ~step, ~out, t, s))), c))) ->
    I.covers(Nat.mul(num, t), Nat.add(Nat.mul(den, S.fleet_made(~S, ~step, ~out, t, S.copies(S, n, s))), c)):
  %Equal.sym(Nat, S.fleet_made(~S, ~step, ~out, t, S.copies(S, n, s)), Nat.mul(n, C.made(~S, ~step, ~out, t, s)),
    S.copies_made(~S, ~step, ~out, t, n, s)) : I.covers(Nat.mul(num, t), Nat.add(Nat.mul(den, _), c))
  A.covers_of_le(Nat.mul(num, t), Nat.add(Nat.mul(den, Nat.mul(n, C.made(~S, ~step, ~out, t, s))), c), h)

def fleet_most(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +n: Nat, +c: Nat, +s: S, +t: Nat,
  +h: T.Le(Nat.mul(den, Nat.mul(n, C.made(~S, ~step, ~out, t, s))), Nat.add(Nat.mul(num, t), c))) ->
    I.covers(Nat.mul(den, S.fleet_made(~S, ~step, ~out, t, S.copies(S, n, s))), Nat.add(Nat.mul(num, t), c)):
  %Equal.sym(Nat, S.fleet_made(~S, ~step, ~out, t, S.copies(S, n, s)), Nat.mul(n, C.made(~S, ~step, ~out, t, s)),
    S.copies_made(~S, ~step, ~out, t, n, s)) : I.covers(Nat.mul(den, _), Nat.add(Nat.mul(num, t), c))
  A.covers_of_le(Nat.mul(den, Nat.mul(n, C.made(~S, ~step, ~out, t, s))), Nat.add(Nat.mul(num, t), c), h)

# Under Float: a smelter-tick owed is one of labour. For any machine.
law busy_behind:
  for ~S: Data
  for ~step: S -> S
  for ~dial: S -> T.Dial
  for +w: R.Rate
  for +c: R.Rate
  for +d: R.Rate
  for +j: Nat
  for +most: Nat
  for +s: S
  for lag: Behind(~S, ~step, ~(x => T.work_on(~S, ~step, ~dial, x)), owed_of(M.share(w, j)), per_of(M.share(w, j)), most, s)
  T.busy_on(~S, ~step, ~dial, s, R.Request{w, c, d}, 1n+j)

def busy_behind(S, step, dial, w, c, d, j, most, s, lag):
  match w:
    case R.Rate{+a, +p}:
      (Nat.mul(20n, most), +t => fleet_least(~S, ~step, ~(x => T.work_on(~S, ~step, ~dial, x)), Nat.mul(40n, a), Nat.mul(60n, 1n+p), 1n+j,
        Nat.mul(20n, most), s, t,
        twenty(a, 1n+p, 1n+j, t, C.made(~S, ~step, ~(x => T.work_on(~S, ~step, ~dial, x)), t, s), most, lag(t))))

# The silicon of all the work done, but for what stays in the print.
def Sells(~S: Data, ~step: S -> S, ~work: S -> Nat, ~silicon: S -> Nat, +kept: Nat, +s: S) -> Type:
  @+t:Nat -> T.Le(C.made(~S, ~step, ~work, t, s), Nat.add(Nat.mul(40n, C.made(~S, ~step, ~silicon, t, s)), kept))

# Silicon: what the work was for. For any machine and any way to count its work.
law sold_behind:
  for ~S: Data
  for ~step: S -> S
  for ~work: S -> Nat
  for ~silicon: S -> Nat
  for +w: R.Rate
  for +j: Nat
  for +most: Nat
  for +kept: Nat
  for +s: S
  for lag: Behind(~S, ~step, ~work, owed_of(M.share(w, j)), per_of(M.share(w, j)), most, s)
  for sells: Sells(~S, ~step, ~work, ~silicon, kept, s)
  S.delivers(~S, ~step, ~silicon, R.per_tick(w), s, 1n+j)

def sold_behind(S, step, work, silicon, w, j, most, kept, s, lag, sells):
  match w:
    case R.Rate{+a, +p}:
      (Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n+j, 1n+p), kept)), most), +t =>
        fleet_least(~S, ~step, ~silicon, a, Nat.mul(60n, 1n+p), 1n+j,
          Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n+j, 1n+p), kept)), most), s, t,
          sold_from(a, 1n+p, 1n+j, t, C.made(~S, ~step, ~work, t, s), C.made(~S, ~step, ~silicon, t, s), kept, most, lag(t), sells(t))))

# One copy takes no more than its share w / n a second.
def Drawn(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, +s: S) -> Type:
  C.bounded(~S, ~step, ~out, R.num(R.per_tick(r)), R.den(R.per_tick(r)), s)

def draws_drawn(~S: Data, ~step: S -> S, ~out: S -> Nat, w: R.Rate, +j: Nat, +s: S, h: Drawn(~S, ~step, ~out, M.share(w, j), s)) ->
    S.draws(~S, ~step, ~out, R.per_tick(w), s, 1n+j):
  match w:
    case R.Rate{+a, +p}:
      (+c, all) = h
      (c, +t => fleet_most(~S, ~step, ~out, a, Nat.mul(60n, 1n+p), 1n+j, c, s, t,
        drawn_from(a, 1n+p, 1n+j, t, C.made(~S, ~step, ~out, t, s), c,
          A.le_of_covers(Nat.mul(Nat.mul(60n, Nat.mul(1n+j, 1n+p)), C.made(~S, ~step, ~out, t, s)), Nat.add(Nat.mul(a, t), c), all(t)))))

# ---- The law ----

# The smelters that work at full speed in the coming tick, by this timing.
def labour_in(~t: M.Timing, x: B.Live) -> Nat:
  +y = x
  T.between(t, L.dial(y), L.dial(B.step(y)))

# What a print has to show for one copy's share r of the silicon: x is its start
# under Nominal timing, y under Float.
def Steady(+x: B.Live, +y: B.Live, +r: R.Rate) -> Type:
  (&most:Nat -> Behind(~B.Live, ~B.step, ~(z => labour_in(~M.Nominal{}, z)), owed_of(r), per_of(r), most, x)) &
    ((&kept:Nat -> Sells(~B.Live, ~B.step, ~(z => labour_in(~M.Nominal{}, z)), ~B.silicon, kept, x)) &
      (&most:Nat -> Behind(~B.Live, ~B.step, ~(z => labour_in(~M.Float{}, z)), owed_of(r), per_of(r), most, y)))

# It takes no more than r coal and 2 r sand a second.
def Frugal(+x: B.Live, +r: R.Rate) -> Type:
  Drawn(~B.Live, ~B.step, ~B.coal, r, x) & Drawn(~B.Live, ~B.step, ~B.sand, R.scale(2n, r), x)

def coal_budget(q: R.Request) -> R.Rate:
  match q:
    case R.Request{w, c, s}:
      c

def sand_budget(q: R.Request) -> R.Rate:
  match q:
    case R.Request{w, c, s}:
      s

# The budgets hold what the silicon needs.
def Affords(+q: R.Request) -> Data:
  M.Both(R.Le(T.wanted_of(q), coal_budget(q)), R.Le(R.scale(2n, T.wanted_of(q)), sand_budget(q)))

def share_of(q: R.Request, +j: Nat) -> R.Rate:
  M.share(T.wanted_of(q), j)

def made_of(+x: B.Live, +y: B.Live, +w: R.Rate, +c: R.Rate, +s: R.Rate, +j: Nat,
  lag: (&most:Nat -> Behind(~B.Live, ~B.step, ~(z => labour_in(~M.Nominal{}, z)), owed_of(M.share(w, j)), per_of(M.share(w, j)), most, x)),
  sells: (&kept:Nat -> Sells(~B.Live, ~B.step, ~(z => labour_in(~M.Nominal{}, z)), ~B.silicon, kept, x)),
  late: (&most:Nat -> Behind(~B.Live, ~B.step, ~(z => labour_in(~M.Float{}, z)), owed_of(M.share(w, j)), per_of(M.share(w, j)), most, y))) ->
    L.delivers(x, R.Request{w, c, s}, 1n+j) & L.busy(y, R.Request{w, c, s}, 1n+j):
  (+m1, b1) = lag
  (+k, b2) = sells
  (+m2, b3) = late
  (sold_behind(~B.Live, ~B.step, ~(z => labour_in(~M.Nominal{}, z)), ~B.silicon, w, j, m1, k, x, b1, b2),
    busy_behind(~B.Live, ~B.step, ~L.dial, w, c, s, j, m2, y, b3))

def made_ok(+x: B.Live, +y: B.Live, +w: R.Rate, +c: R.Rate, +s: R.Rate, +j: Nat, h: Steady(x, y, M.share(w, j))) ->
    L.delivers(x, R.Request{w, c, s}, 1n+j) & L.busy(y, R.Request{w, c, s}, 1n+j):
  (lag, rest) = h
  (sells, late) = rest
  made_of(x, y, w, c, s, j, lag, sells, late)

def takes_ok(+x: B.Live, w: R.Rate, +c: R.Rate, +s: R.Rate, +j: Nat, afford: R.Le(w, c) & R.Le(R.scale(2n, w), s),
  h: Frugal(x, M.share(w, j))) ->
    S.draws(~B.Live, ~B.step, ~B.coal, R.per_tick(c), x, 1n+j) & S.draws(~B.Live, ~B.step, ~B.sand, R.per_tick(s), x, 1n+j):
  match w:
    case R.Rate{+a, +p}:
      (+lc, +ls) = afford
      (dc, ds) = h
      (S.draws_more(~B.Live, ~B.step, ~B.coal, R.per_tick(R.Rate{a, p}), R.per_tick(c), x, 1n+j,
          S.per_tick_mono(R.Rate{a, p}, c, lc), draws_drawn(~B.Live, ~B.step, ~B.coal, R.Rate{a, p}, j, x, dc)),
        S.draws_more(~B.Live, ~B.step, ~B.sand, R.per_tick(R.Rate{Nat.mul(2n, a), p}), R.per_tick(s), x, 1n+j,
          S.per_tick_mono(R.Rate{Nat.mul(2n, a), p}, s, ls), draws_drawn(~B.Live, ~B.step, ~B.sand, R.Rate{Nat.mul(2n, a), p}, j, x, ds)))

def served(+x: B.Live, +y: B.Live, +w: R.Rate, +c: R.Rate, +s: R.Rate, +j: Nat,
  made: L.delivers(x, R.Request{w, c, s}, 1n+j) & L.busy(y, R.Request{w, c, s}, 1n+j),
  took: S.draws(~B.Live, ~B.step, ~B.coal, R.per_tick(c), x, 1n+j) & S.draws(~B.Live, ~B.step, ~B.sand, R.per_tick(s), x, 1n+j)) ->
    L.serves(x, R.Request{w, c, s}, 1n+j) & L.busy(y, R.Request{w, c, s}, 1n+j):
  (a, b) = made
  ((a, took), b)

# n = 1 + j copies of d serve q at the design's own rates.
law runs_behind:
  for +o: L.Order
  for +q: R.Request
  for +d: B.Design
  for +j: Nat
  for +afford: Affords(q)
  for steady: @+l:B.Luck -> Steady(L.start(o, B.Job{d, M.Nominal{}, l}), L.start(o, B.Job{d, M.Float{}, l}), share_of(q, j))
  for frugal: @+l:B.Luck -> Frugal(L.start(o, B.Job{d, M.Nominal{}, l}), share_of(q, j))
  L.runs(o, q, d, 1n+j)

def pair_of(-A: Data, -B: Data, p: M.Both(A, B)) -> A & B:
  (a, b) = p
  (a, b)

def runs_behind(o, q, d, j, afford, steady, frugal):
  match q:
    case R.Request{+w, +c, +s}:
      +l => served(L.start(o, B.Job{d, M.Nominal{}, l}), L.start(o, B.Job{d, M.Float{}, l}), w, c, s, j,
        made_ok(L.start(o, B.Job{d, M.Nominal{}, l}), L.start(o, B.Job{d, M.Float{}, l}), w, c, s, j, steady(l)),
        takes_ok(L.start(o, B.Job{d, M.Nominal{}, l}), w, c, s, j, pair_of(R.Le(w, c), R.Le(R.scale(2n, w), s), afford), frugal(l)))

def pred_of(m: Nat) -> {Nat.sub(1n+m, 1n) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      {==}

# And at every rate the outside may offer.
law keeps_behind:
  for +o: L.Order
  for +q: R.Request
  for +d: B.Design
  for +j: Nat
  for steady: @+rs:+List<R.Rate> -> @+ok:M.Yes(L.offers(d, rs, M.split(q, j))) -> @+l:B.Luck ->
    Steady(L.start(o, B.Job{L.supplied(d, rs), M.Nominal{}, l}), L.start(o, B.Job{L.supplied(d, rs), M.Float{}, l}), share_of(q, j))
  L.keeps(o, q, d, 1n+j)

def keeps_behind(o, q, d, j, steady):
  match q:
    case R.Request{+w, +c, +s}:
      %Equal.sym(Nat, Nat.sub(1n+j, 1n), j, pred_of(j)) :
        @rs:+List<R.Rate> -> M.Yes(L.offers(d, rs, M.split(R.Request{w, c, s}, _))) -> @l:B.Luck ->
          L.delivers(L.start(o, B.Job{L.supplied(d, rs), M.Nominal{}, l}), R.Request{w, c, s}, 1n+j) &
            L.busy(L.start(o, B.Job{L.supplied(d, rs), M.Float{}, l}), R.Request{w, c, s}, 1n+j)
      +rs => +ok => +l =>
        made_ok(L.start(o, B.Job{L.supplied(d, rs), M.Nominal{}, l}), L.start(o, B.Job{L.supplied(d, rs), M.Float{}, l}), w, c, s, j,
          steady(rs, ok, l))
