import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Stock.bend as St
import ./ThreeDawn.bend as Da
import ./ThreeDebt.bend as De
import ./ThreeDusk.bend as Du
import ./ThreePour.bend as Po
import ./ThreeRuns.bend as Th
import ./ThreeTick.bend as Tk
import ./Timing.bend as T

# The 6x3 print for as long as any arrivals go on: from one tick (ThreeTick.day)
# to all ticks. Ride, made_gained, come_owes, silicon_least and labour_least
# follow model/TwoAny.bend of claude/bend2-two f83dfab.

# ---- A run with its arrivals, as one machine ----

# w: the arrivals still to come. After the last one both inlets bring an item
# in every tick; no count below looks that far.
type Ride is Data:
  Ride{w: +List<S.Haul>, m: B.Plant, s: B.State}

def both_come() -> S.Haul:
  S.Haul{[True{}, True{}]}

def haul(w: +List<S.Haul>) -> S.Haul:
  match w:
    case Nil{}:
      both_come()
    case Con{h, r}:
      h

def later(w: +List<S.Haul>) -> +List<S.Haul>:
  match w:
    case Nil{}:
      Nil{}
    case Con{h, r}:
      r

def now(x: Ride) -> B.Live:
  match x:
    case Ride{w, m, s}:
      S.fed(m, haul(w), s)

def next(x: Ride) -> Ride:
  match x:
    case Ride{+w, +m, +s}:
      Ride{later(w), m, S.after(m, haul(w), s)}

def made_gained(~out: B.Live -> Nat, w: +List<S.Haul>, +m: B.Plant, +s: B.State) ->
    {C.made(~Ride, ~next, ~(x => out(now(x))), S.ticks(w), Ride{w, m, s}) == S.gained(~out, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(out(S.fed(m, h, s)), z),
        C.made(~Ride, ~next, ~(x => out(now(x))), S.ticks(r), Ride{r, m, S.after(m, h, s)}), S.gained(~out, r, m, S.after(m, h, s)),
        made_gained(~out, r, m, S.after(m, h, s)))

def bit(h: S.Haul, i: Nat) -> Bool:
  S.nth_bool(S.brings_of(h), i)

def fed_is(h: S.Haul, +f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: R.Rate, +d: R.Rate) ->
    {Po.live(f, x, l, m, bit(h, 0n), bit(h, 1n)) == S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)) : B.Live}:
  match h:
    case S.Haul{Nil{}}:
      {==}
    case S.Haul{Con{b, Nil{}}}:
      {==}
    case S.Haul{Con{b, Con{b2, r}}}:
      {==}

# ---- The debt ----

# Where an item comes in every tick the debt stays small.
def come_owes.at(c: Bool, +n: Nat, +p: Nat, +g: Nat, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}, +hn: T.Le(n, p), +hg: T.Le(g, p)) -> T.Le(Nat.sub(Nat.add(n, g), 1n+p), p):
  match c:
    case True{}:
      +u = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{3n}, T.V{1n}}], [u, p, n, g],
        (A.le_of_eq(Nat.add(1n+p, u), Nat.add(n, g), A.add_sub_of_le(1n+p, Nat.add(n, g), ce)), (hn, (hg, Unit{}))), {==})
    case False{}:
      %Equal.sym(Nat, Nat.sub(Nat.add(n, g), 1n+p), 0n, S.sub_none(Nat.add(n, g), 1n+p, ce)) : T.Le(_, p)
      A.zero_le(p)

def come_owes(full: Bool, +n: Nat, +p: Nat, +g: Nat, +hn: T.Le(n, p), +hg: T.Le(g, p)) -> T.Le(S.owed(full, R.Rate{n, p}, True{}, g), p):
  match full:
    case True{}:
      A.zero_le(p)
    case False{}:
      come_owes.at(Nat.is_le(1n+p, Nat.add(n, g)), n, p, g, {==}, hn, hg)

# What an inlet keeps between two ticks. n / (1 + p): what it guarantees a tick,
# g: the credit the print's proof counts with, l: the items that wait, d: the
# debt, log: what is still seen of it.
def Side(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +d: Nat, +log: +List<S.Seen>) -> Data:
  M.Both(T.Le(n, p), M.Both(T.Le(Nat.mul(owed, 1n+p), Nat.mul(k, n)), M.Both(Arr.Covered(g, k, 1n+p, Nat.add(Nat.mul(l, 1n+p), d)), M.Both(T.Le(d, p), M.Yes(S.settles(log, R.Rate{n, p}, d))))))

# The guarantee, for one tick and for the rest.
def Settled(+n: Nat, +p: Nat, +b: Bool, +d: Nat, +v: Nat, +log: +List<S.Seen>) -> Data:
  M.Yes(Nat.is_le(S.owed(Nat.is_le(5n, v), R.Rate{n, p}, b, d), p) && S.settles(log, R.Rate{n, p}, S.owed(Nat.is_le(5n, v), R.Rate{n, p}, b, d)))

def settled_low(+n: Nat, +p: Nat, +b: Bool, +d: Nat, +v: Nat, +log: +List<S.Seen>, +h: Settled(n, p, b, d, v, log)) -> T.Le(S.owed(Nat.is_le(5n, v), R.Rate{n, p}, b, d), p):
  M.left(Nat.is_le(S.owed(Nat.is_le(5n, v), R.Rate{n, p}, b, d), p), S.settles(log, R.Rate{n, p}, S.owed(Nat.is_le(5n, v), R.Rate{n, p}, b, d)), h)

def side_next(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +b: Bool, +d: Nat, +v: Nat, +log: +List<S.Seen>, +ev: {v == l : Nat}, +hn: T.Le(n, p), +in: T.Le(Nat.mul(owed, 1n+p), Nat.mul(k, n)),
  +cv: Arr.Covered(g, k, 1n+p, Nat.add(Nat.mul(l, 1n+p), S.owed(Nat.is_le(5n, l), R.Rate{n, p}, b, d))), +h: Settled(n, p, b, d, v, log)) -> Side(owed, k, n, p, g, l, S.owed(Nat.is_le(5n, l), R.Rate{n, p}, b, d), log):
  +h2 = {(%ev : Settled(n, p, b, d, _, log)
    h) : Settled(n, p, b, d, l, log)}
  (hn, (in, (cv, (settled_low(n, p, b, d, l, log, h2), M.right(Nat.is_le(S.owed(Nat.is_le(5n, l), R.Rate{n, p}, b, d), p), S.settles(log, R.Rate{n, p}, S.owed(Nat.is_le(5n, l), R.Rate{n, p}, b, d)), h2)))))

def side_a(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +d: Nat, +log: +List<S.Seen>, h: Side(owed, k, n, p, g, l, d, log)) -> T.Le(n, p):
  (a, r) = h
  a

def side_b(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +d: Nat, +log: +List<S.Seen>, h: Side(owed, k, n, p, g, l, d, log)) -> T.Le(Nat.mul(owed, 1n+p), Nat.mul(k, n)):
  (a, r) = h
  (b, q) = r
  b

def side_c(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +d: Nat, +log: +List<S.Seen>, h: Side(owed, k, n, p, g, l, d, log)) -> Arr.Covered(g, k, 1n+p, Nat.add(Nat.mul(l, 1n+p), d)):
  (a, r) = h
  (b, q) = r
  (c, u) = q
  c

def side_d(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +d: Nat, +log: +List<S.Seen>, h: Side(owed, k, n, p, g, l, d, log)) -> T.Le(d, p):
  (a, r) = h
  (b, q) = r
  (c, u) = q
  (e, s) = u
  e

def side_e(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +d: Nat, +log: +List<S.Seen>, h: Side(owed, k, n, p, g, l, d, log)) -> M.Yes(S.settles(log, R.Rate{n, p}, d)):
  (a, r) = h
  (b, q) = r
  (c, u) = q
  (e, s) = u
  s

# ---- What holds between two ticks ----

# n / (1 + p) coal and b / (1 + q) sand: guaranteed a tick.
type Aim is Data:
  Aim{f: Da.Fix, n: Nat, p: Nat, b: Nat, q: Nat}

# x: the print, l and m: the coal and the sand that wait, dc and ds: the debts,
# c and d: the rates the print is built for.
type Mind is Data:
  Mind{x: Da.Past, l: Nat, dc: Nat, m: Nat, ds: Nat, c: R.Rate, d: R.Rate}

def Inv(+t: M.Timing, a: Aim, g: Mind, r: Ride) -> Data:
  match a g r:
    case Aim{+f, +n, +p, +b, +q} Mind{+x, +l, +dc, +m, +ds, +c, +d} Ride{+w, +pl, +s}:
      M.Both({Da.f_t(f) == t : M.Timing}, M.Both({Th.plant(Da.f_t(f), Da.f_l(f), c, d) == pl : B.Plant}, M.Both({Po.state(x, l, m) == s : B.State}, M.Both(Da.Firm(f), M.Both(Da.Dawn(f, x),
        M.Both(Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(w, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m))),
          Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(w, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)))))))))

def fix_of(a: Aim) -> Da.Fix:
  match a:
    case Aim{f, n, p, b, q}:
      f

def past_of(g: Mind) -> Da.Past:
  match g:
    case Mind{x, l, dc, m, ds, c, d}:
      x

def coal_on(+a: Aim, +g: Mind, +r: Ride) -> Nat:
  Du.coal_on(fix_of(a), past_of(g))

def sand_on(+a: Aim, +g: Mind, +r: Ride) -> Nat:
  Du.sand_on(fix_of(a), past_of(g))

def done_on(+a: Aim, +g: Mind, +r: Ride) -> Nat:
  Da.x_h0(past_of(g))

def owes(+a: Aim) -> Nat:
  Da.f_owed(fix_of(a))

def part(+a: Aim) -> Nat:
  Da.f_m(fix_of(a))

def coal_most(+a: Aim) -> Nat:
  Du.coal_top(fix_of(a))

def sand_most(+a: Aim) -> Nat:
  Du.sand_top(fix_of(a))

# A tick from r to y with w steps of work, in which si silicon leaves.
def Step(+t: M.Timing, +a: Aim, +g: Mind, +r: Ride, +y: Ride, +w: Nat, +si: Nat) -> Data:
  Sigma<&2, &2, Mind, +h => M.Both(Inv(t, a, h, y),
    M.Both(Tk.Lined(coal_on(a, g, r), coal_on(a, h, y), owes(a), Nat.mul(part(a), w), coal_most(a)),
      M.Both(Tk.Lined(sand_on(a, g, r), sand_on(a, h, y), owes(a), Nat.mul(part(a), w), sand_most(a)),
        M.Both(Tk.Cause(owes(a), Nat.mul(part(a), w), coal_on(a, h, y), coal_most(a), sand_on(a, h, y), sand_most(a)),
          Tk.Nom(t, Nat.add(w, done_on(a, g, r)), Nat.add(Nat.mul(40n, si), done_on(a, h, y)))))))>

# The same state by another name.
def side_as(+i: Nat, +f: Da.Fix, +c: R.Rate, +d: R.Rate, +w: +List<S.Haul>, +s: B.State, +z: B.State, +e: {s == z : B.State}, +k: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +o: Nat, +h: Side(Da.f_owed(f), k, n, p, g, l, o, S.seen(w, i, Th.plant(Da.f_t(f), Da.f_l(f), c, d), s))) -> Side(Da.f_owed(f), k, n, p, g, l, o, S.seen(w, i, Th.plant(Da.f_t(f), Da.f_l(f), c, d), z)):
  %e : Side(Da.f_owed(f), k, n, p, g, l, o, S.seen(w, i, Th.plant(Da.f_t(f), Da.f_l(f), c, d), _))
  h

# ---- One tick with any arrivals ----

# The new state of mind from what the tick shows.
def step_new(+f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Da.Past, +l: Nat, +dc: Nat, +m: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Nat.mul(Da.f_m(f), 40n), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Nat.mul(Da.f_m(f), 20n), b)), +v1: Arr.Covered(Da.x_gc(x), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +set1: Settled(n, p, bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 0n), S.seen(rest, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)))), +set2: Settled(b, q, bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 1n), S.seen(rest, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)))), +go: Tk.Went(f, x, l, m, bit(h, 0n), bit(h, 1n), n, p, dc, b, q, ds, B.live_state(B.step(S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)))), Tk.labour(Da.f_t(f), S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), B.silicon(S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))))) -> Step(Da.f_t(f), Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)}, Ride{rest, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))}, Tk.labour(Da.f_t(f), S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), B.silicon(S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)))):
  (y, g1) = go
  (l2, g2) = g1
  (m2, g3) = g2
  (es, g4) = g3
  (dy, g5) = g4
  (cv, g6) = g5
  (cw, g7) = g6
  +e = es
  (Mind{y, l2, S.owed(Nat.is_le(5n, l2), R.Rate{n, p}, bit(h, 0n), dc), m2, S.owed(Nat.is_le(5n, m2), R.Rate{b, q}, bit(h, 1n), ds), c, d},
    (({==}, ({==}, (Equal.sym(B.State, S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)), Po.state(y, l2, m2), e), (fm, (dy,
      (side_as(0n, f, c, d, rest, S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)), Po.state(y, l2, m2), e, Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(y), l2, S.owed(Nat.is_le(5n, l2), R.Rate{n, p}, bit(h, 0n), dc),
         side_next(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(y), l2, bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 0n), S.seen(rest, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), Equal.cong(B.State, Nat, z => S.nth_nat(S.levels_of(z), 0n), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)), Po.state(y, l2, m2), e), n1, u1, cv, set1)),
       side_as(1n, f, c, d, rest, S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)), Po.state(y, l2, m2), e, Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(y), m2, S.owed(Nat.is_le(5n, m2), R.Rate{b, q}, bit(h, 1n), ds),
         side_next(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(y), m2, bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 1n), S.seen(rest, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), Equal.cong(B.State, Nat, z => S.nth_nat(S.levels_of(z), 1n), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)), Po.state(y, l2, m2), e), n2, u2, cw, set2)))))))), g7))

def step_live(+f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Da.Past, +l: Nat, +dc: Nat, +m: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Nat.mul(Da.f_m(f), 40n), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Nat.mul(Da.f_m(f), 20n), b)), +v1: Arr.Covered(Da.x_gc(x), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +z: B.Live, +ez: {Po.live(f, x, l, m, bit(h, 0n), bit(h, 1n)) == z : B.Live}, +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(z))), 0n)), R.Rate{n, p}, bit(h, 0n), dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(z))), 1n)), R.Rate{b, q}, bit(h, 1n), ds), q)) -> Tk.Went(f, x, l, m, bit(h, 0n), bit(h, 1n), n, p, dc, b, q, ds, B.live_state(B.step(z)), Tk.labour(Da.f_t(f), z), B.silicon(z)):
  +k1 = {(%Equal.sym(B.Live, Po.live(f, x, l, m, bit(h, 0n), bit(h, 1n)), z, ez) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(_))), 0n)), R.Rate{n, p}, bit(h, 0n), dc), p)
    lo1) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, bit(h, 0n), bit(h, 1n))))), 0n)), R.Rate{n, p}, bit(h, 0n), dc), p)}
  +k2 = {(%Equal.sym(B.Live, Po.live(f, x, l, m, bit(h, 0n), bit(h, 1n)), z, ez) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(_))), 1n)), R.Rate{b, q}, bit(h, 1n), ds), q)
    lo2) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, bit(h, 0n), bit(h, 1n))))), 1n)), R.Rate{b, q}, bit(h, 1n), ds), q)}
  %ez : Tk.Went(f, x, l, m, bit(h, 0n), bit(h, 1n), n, p, dc, b, q, ds, B.live_state(B.step(_)), Tk.labour(Da.f_t(f), _), B.silicon(_))
  Tk.day(f, x, l, m, bit(h, 0n), bit(h, 1n), n, p, dc, b, q, ds, dn, fm, u1, u2, v1, v2, w1, w2, k1, k2)

# h: what comes, rest: what comes after it.
def step_any(+f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Da.Past, +l: Nat, +dc: Nat, +m: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), +n1: T.Le(n, p), +n2: T.Le(b, q), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Nat.mul(Da.f_m(f), 40n), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Nat.mul(Da.f_m(f), 20n), b)), +v1: Arr.Covered(Da.x_gc(x), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +set1: Settled(n, p, bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 0n), S.seen(rest, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)))), +set2: Settled(b, q, bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 1n), S.seen(rest, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))))) -> Step(Da.f_t(f), Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)}, Ride{rest, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))}, Tk.labour(Da.f_t(f), S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), B.silicon(S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)))):
  step_new(f, n, p, b, q, x, l, dc, m, ds, c, d, h, rest, w, fm, dn, n1, n2, u1, u2, v1, v2, w1, w2, set1, set2,
    step_live(f, n, p, b, q, x, l, dc, m, ds, c, d, h, rest, w, fm, dn, n1, n2, u1, u2, v1, v2, w1, w2, S.fed(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m)), fed_is(h, f, x, l, m, c, d), settled_low(n, p, bit(h, 0n), dc, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 0n), S.seen(rest, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), set1), settled_low(b, q, bit(h, 1n), ds, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), 1n), S.seen(rest, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), h, Po.state(x, l, m))), set2)))

def ride_on(w: +List<S.Haul>, +f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +x: Da.Past, +l: Nat, +dc: Nat, +m: Nat, +ds: Nat, +c: R.Rate, +d: R.Rate, +fm: Da.Firm(f), +dn: Da.Dawn(f, x), +s1: Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(w, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m))), +s2: Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(w, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)))) -> Step(Da.f_t(f), Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)}, next(Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)}), Tk.labour(Da.f_t(f), now(Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)})), B.silicon(now(Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)}))):
  match w:
    case Nil{}:
      step_any(f, n, p, b, q, x, l, dc, m, ds, c, d, both_come(), Nil{}, Nil{}, fm, dn, side_a(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(Nil{}, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_a(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(Nil{}, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_b(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(Nil{}, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_b(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(Nil{}, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_c(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(Nil{}, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_c(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(Nil{}, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_d(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(Nil{}, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_d(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(Nil{}, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2),
        M.joined(Nat.is_le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), both_come(), Po.state(x, l, m))), 0n)), R.Rate{n, p}, True{}, dc), p), True{}, come_owes(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), both_come(), Po.state(x, l, m))), 0n)), n, p, dc, side_a(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(Nil{}, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_d(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(Nil{}, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1)), {==}),
        M.joined(Nat.is_le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), both_come(), Po.state(x, l, m))), 1n)), R.Rate{b, q}, True{}, ds), q), True{}, come_owes(Nat.is_le(5n, S.nth_nat(S.levels_of(S.after(Th.plant(Da.f_t(f), Da.f_l(f), c, d), both_come(), Po.state(x, l, m))), 1n)), b, q, ds, side_a(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(Nil{}, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_d(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(Nil{}, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2)), {==}))
    case Con{+h, +r}:
      step_any(f, n, p, b, q, x, l, dc, m, ds, c, d, h, r, h <> r, fm, dn, side_a(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(h <> r, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_a(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(h <> r, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_b(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(h <> r, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_b(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(h <> r, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_c(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(h <> r, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_c(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(h <> r, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_d(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(h <> r, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_d(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(h <> r, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2), side_e(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, Da.x_gc(x), l, dc, S.seen(h <> r, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s1), side_e(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, Da.x_gs(x), m, ds, S.seen(h <> r, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)), s2))

def ride(+t: M.Timing, a: Aim, g: Mind, r: Ride, +i: Inv(t, a, g, r)) -> Step(t, a, g, r, next(r), Tk.labour(t, now(r)), B.silicon(now(r))):
  match a g r:
    case Aim{+f, +n, +p, +b, +q} Mind{+x, +l, +dc, +m, +ds, +c, +d} Ride{+w, +pl, +s}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (fm, i4) = i3
      (dn, i5) = i4
      (s1, s2) = i5
      %et : Step(_, Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, pl, s}, next(Ride{w, pl, s}), Tk.labour(_, now(Ride{w, pl, s})), B.silicon(now(Ride{w, pl, s})))
      %ep : Step(Da.f_t(f), Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, _, s}, next(Ride{w, _, s}), Tk.labour(Da.f_t(f), now(Ride{w, _, s})), B.silicon(now(Ride{w, _, s})))
      %es : Step(Da.f_t(f), Aim{f, n, p, b, q}, Mind{x, l, dc, m, ds, c, d}, Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), _}, next(Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), _}), Tk.labour(Da.f_t(f), now(Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), _})), B.silicon(now(Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), _})))
      ride_on(w, f, n, p, b, q, x, l, dc, m, ds, c, d, fm, dn, s1, s2)

# ---- For as long as the arrivals go on ----

def ride_turn(~t: M.Timing, +a: Aim, +g: Mind, +r: Ride, go: Step(t, a, g, r, next(r), Tk.labour(t, now(r)), B.silicon(now(r)))) ->
    H.Turn(~Ride, ~next, ~(z => Tk.labour(t, now(z))), ~Aim, ~Mind, ~(a => b => z => Inv(t, a, b, z)), ~(a => b => z => coal_on(a, b, z)), ~(a => b => z => sand_on(a, b, z)), ~(a => owes(a)), ~(a => part(a)), ~(a => coal_most(a)), ~(a => sand_most(a)), a, g, r):
  (+h, r1) = go
  (i, r2) = r1
  (x, r3) = r2
  (y, r4) = r3
  (c, d) = r4
  +w = {Nat.mul(part(a), Tk.labour(t, now(r))) : Nat}
  (h, (i, (Tk.lined_is(coal_on(a, g, r), coal_on(a, h, next(r)), owes(a), w, coal_most(a), x),
    (Tk.lined_is(sand_on(a, g, r), sand_on(a, h, next(r)), owes(a), w, sand_most(a), y),
      Tk.cause_is(owes(a), w, coal_on(a, h, next(r)), coal_most(a), sand_on(a, h, next(r)), sand_most(a), c)))))

def ride_stage(+a: Aim, +g: Mind, +r: Ride, go: Step(M.Nominal{}, a, g, r, next(r), Tk.labour(M.Nominal{}, now(r)), B.silicon(now(r)))) ->
    H.Stage(~Ride, ~next, ~(z => Tk.labour(M.Nominal{}, now(z))), ~(z => B.silicon(now(z))), ~Aim, ~Mind, ~(a => b => z => Inv(M.Nominal{}, a, b, z)), ~(a => b => z => done_on(a, b, z)), a, g, r):
  (+h, r1) = go
  (i, r2) = r1
  (x, r3) = r2
  (y, r4) = r3
  (c, d) = r4
  (h, (i, d))

# The work in the silicon that has not left yet: at most 14 pieces of it.
def made_two(+n: Nat, +r: Nat, +le: Nat, +l: Nat, +a: T.Le(Nat.add(Nat.mul(2n, r), Nat.mul(36n, n)), Nat.add(le, Nat.mul(2n, l))), +b: T.Le(le, 78n), +c: T.Le(l, 4n)) -> T.Le(Nat.mul(36n, n), 86n):
  T.lin(T.Claim{T.V{0n}, T.K{86n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}}, T.Claim{T.V{2n}, T.K{78n}}, T.Claim{T.V{3n}, T.K{4n}}, T.Claim{T.V{3n}, T.K{4n}}], [Nat.mul(36n, n), Nat.mul(2n, r), le, l], (a, (b, (c, (c, Unit{})))), {==})
