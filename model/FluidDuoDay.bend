import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidDuoTick.bend as Dt
import ./FluidOne.bend as P
import ./FluidTick.bend as Tk
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# From one evening to the next for the two makers of FluidDuo.
# Written by explore/fluids/proof/pre.py from duoday.src.

type St is Data:
  St{a: Nat, b: Nat, p: U32, q: U32, ph: Du.Ph}

# left, lefu: the ticks the crafts still take. n: the crafts done.
type Gh is Data:
  Gh{left: Nat, lefu: Nat, n: Nat}

def state(+z: C.Brew, x: St, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case St{+a, +b, +p, +q, +ph}:
      G.State{Du.cells(z, a, b, p, q, Du.belt(ph)), Du.order(ph), [l], clock, warm, False{}}

# In the first tick nothing was asked for before.
def Cold(w: Bool, +base: Nat) -> Data:
  match w:
    case True{}:
      Unit
    case False{}:
      {base == 0n : Nat}

def Good(+z: C.Brew, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +w: Bool, x: St, y: Gh) -> Data:
  match x y:
    case St{+a, +b, +p, +q, +ph} Gh{+left, +lefu, +n}:
      M.Both(M.Both(S.Near(k, C.span(z), base, n, left, lefu), S.Here(k, C.span(z), base, n, a, b, l, g)),
        M.Both(M.Both(S.Short(C.span(z), left, lefu), M.Both(C.Wound(z, left, p), C.Wound(z, lefu, q))), M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(Cold(w, base), T.Le(l, 5n)))))

# ---- The belt outside ----

def Napped(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +j: G.Work) -> Type:
  &ph:Du.Ph -> &done:+List<Nat> -> {j == Du.work(z, a, b, p, q, Du.belt(ph), done, []) : G.Work} & {List.reverse.go(&2, Nat, done, Nil{}) == Du.order(ph) : +List<Nat>}

def nap_ends(c: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +m0: G.Cell, +m: Nat, +e: {Nat.is_eq(m, 60n) == c : Bool}) ->
    Napped(z, ws, vs, t, a, b, p, q, G.requeue(c, G.Belt{G.Empty{}, M.one(), m}, 4n, Du.work(z, a, b, p, q, m0, [1n, 0n], []))):
  match c:
    case True{}:
      %Equal.sym(Nat, m, 60n, A.eq_of_is_eq(m, 60n, e)) : Napped(z, ws, vs, t, a, b, p, q, G.requeue(True{}, G.Belt{G.Empty{}, M.one(), _}, 4n, Du.work(z, a, b, p, q, m0, [1n, 0n], [])))
      (Du.Gone{}, ([1n, 0n], ({==}, {==})))
    case False{}:
      (Du.Nap{m}, ([4n, 1n, 0n], ({==}, {==})))

# Nobody is left to have a turn.
def all_done(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +j: G.Work, h: Napped(z, ws, vs, t, a, b, p, q, j)) -> Napped(z, ws, vs, t, a, b, p, q, G.run(17n, Du.parts(z, ws, vs), t, j)):
  (+ph, h1) = h
  (+done, h2) = h1
  (+its, same) = h2
  %Equal.sym(G.Work, j, Du.work(z, a, b, p, q, Du.belt(ph), done, []), its) : Napped(z, ws, vs, t, a, b, p, q, G.run(17n, Du.parts(z, ws, vs), t, _))
  (ph, (done, ({==}, same)))

def nap_turn(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32, +nap: Nat) -> Napped(z, ws, vs, t, a, b, p, q, G.run(18n, Du.parts(z, ws, vs), t, Du.work(z, a, b, p, q, G.Belt{G.Empty{}, M.one(), nap}, [1n, 0n], [4n]))):
  all_done(z, ws, vs, t, a, b, p, q, G.requeue(Nat.is_eq(M.doze(Nat.is_lt(nap, 60n), nap), 60n), G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, 4n, Du.work(z, a, b, p, q, G.Belt{G.Empty{}, M.one(), nap}, [1n, 0n], [])),
    nap_ends(Nat.is_eq(M.doze(Nat.is_lt(nap, 60n), nap), 60n), z, ws, vs, t, a, b, p, q, G.Belt{G.Empty{}, M.one(), nap}, M.doze(Nat.is_lt(nap, 60n), nap), {==}))

# What is left to do after the makers.
def tail(ph: Du.Ph) -> +List<Nat>:
  match ph:
    case Du.Nap{nap}:
      [4n]
    case Du.Gone{}:
      []

def order_is(ph: Du.Ph) -> {Du.order(ph) == 0n <> 1n <> tail(ph) : +List<Nat>}:
  match ph:
    case Du.Nap{nap}:
      {==}
    case Du.Gone{}:
      {==}

def last_turn(ph: Du.Ph, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +a: Nat, +b: Nat, +p: U32, +q: U32) -> Napped(z, ws, vs, t, a, b, p, q, G.run(18n, Du.parts(z, ws, vs), t, Du.work(z, a, b, p, q, Du.belt(ph), [1n, 0n], tail(ph)))):
  match ph:
    case Du.Nap{+nap}:
      nap_turn(z, ws, vs, t, a, b, p, q, nap)
    case Du.Gone{}:
      (Du.Gone{}, ([1n, 0n], ({==}, {==})))

# ---- The balance over the tick ----

# What is known after the makers' turns.

def part_le(+s: Nat, +a2: Nat, +a: Nat, +e: {Nat.add(s, a2) == a : Nat}) -> T.Le(a2, a):
  %e : T.Le(a2, _)
  A.le_add_l(s, a2)

# One maker is empty, so nothing waits.
def few_left(+a: Nat, +b: Nat, +l: Nat, +la: T.Le(a, 10n), +lb: T.Le(b, 10n), none: {a == 0n : Nat} | {b == 0n : Nat}, h: T.Le(l, 0n) | Du.Full(a, b)) -> T.Le(Nat.add(Nat.add(a, b), l), 10n):
  match none h:
    case Inl{e} Inl{o}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{10n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{0n}}], [a, b, l], (A.le_of_eq(a, 0n, e), (lb, (o, Unit{}))), {==})
    case Inr{e} Inl{o}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{10n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{0n}}], [a, b, l], (A.le_of_eq(b, 0n, e), (la, (o, Unit{}))), {==})
    case Inl{e} Inr{f}:
      (fa, fb) = f
      Empty.absurd(T.Le(Nat.add(Nat.add(a, b), l), 10n), A.zero_succ(9n, Equal.trans(Nat, 0n, a, 10n, Equal.sym(Nat, a, 0n, e), fa)))
    case Inr{e} Inr{f}:
      (fa, fb) = f
      Empty.absurd(T.Le(Nat.add(Nat.add(a, b), l), 10n), A.zero_succ(9n, Equal.trans(Nat, 0n, b, 10n, Equal.sym(Nat, b, 0n, e), fb)))

def near_idle(+k: Nat, +c: Nat, +base: Nat, +x: Nat, +n: Nat, +a: Nat, +b: Nat, +l: Nat, +g: Nat, +left: Nat, +lefu: Nat, +a2: Nat, +b2: Nat, +left2: Nat, +lefu2: Nat, +s: Nat, +u: Nat, +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +ea: {Nat.add(s, a2) == a : Nat}, +eb: {Nat.add(u, b2) == b : Nat}, +hg: T.Le(g, Nat.mul(3n, Nat.mul(c, k))), +sh: S.Short(c, left2, lefu2), +here: S.Here(k, c, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), a2, b2, l, g), +few: T.Le(Nat.add(Nat.add(a, b), l), 10n)) ->
    S.Near(k, c, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2):
  S.near_few(k, c, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), a2, b2, l, g, left2, lefu2,
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{10n}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}, T.K{10n}}, T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}], [a2, b2, l, a, b], (few, (part_le(s, a2, a, ea), (part_le(u, b2, b, eb), Unit{}))), {==}), hg, sh, here)

def near_cold(+k: Nat, +c: Nat, +base: Nat, +x: Nat, +n: Nat, +a: Nat, +b: Nat, +l: Nat, +g: Nat, +left: Nat, +lefu: Nat, +a2: Nat, +b2: Nat, +left2: Nat, +lefu2: Nat, +s: Nat, +u: Nat, +w: Bool, +e: {w == False{} : Bool}, +cold: Cold(w, base), +hx: T.Le(x, Nat.mul(2n, k)), +hc: T.Le(k, Nat.mul(c, k)), +sh: S.Short(c, left2, lefu2)) ->
    S.Near(k, c, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2):
  %Equal.sym(Nat, base, 0n, (%e : Cold(_, base); cold)) : S.Near(k, c, Nat.add(_, x), Nat.add(s, Nat.add(u, n)), left2, lefu2)
  S.near_first(k, c, x, Nat.add(s, Nat.add(u, n)), left2, lefu2, hx, hc, sh)

law near_day:
  for +k: Nat
  for +c: Nat
  for +base: Nat
  for +x: Nat
  for +n: Nat
  for +a: Nat
  for +b: Nat
  for +l: Nat
  for +g: Nat
  for +left: Nat
  for +lefu: Nat
  for +a2: Nat
  for +b2: Nat
  for +left2: Nat
  for +lefu2: Nat
  for +s: Nat
  for +u: Nat
  for +w: Bool
  for +la: T.Le(a, 10n)
  for +lb: T.Le(b, 10n)
  for +ea: {Nat.add(s, a2) == a : Nat}
  for +eb: {Nat.add(u, b2) == b : Nat}
  for +hg: T.Le(g, Nat.mul(3n, Nat.mul(c, k)))
  for +hx: T.Le(x, Nat.mul(2n, k))
  for +hc: T.Le(k, Nat.mul(c, k))
  for +sh: S.Short(c, left2, lefu2)
  for +cold: Cold(w, base)
  for +j: S.Near(k, c, base, n, left, lefu)
  for +here: S.Here(k, c, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), a2, b2, l, g)
  for wait: T.Le(l, 0n) | Du.Full(a, b)
  for ua: S.Used(w, c, a, left, left2, s)
  for ub: S.Used(w, c, b, lefu, lefu2, u)
  S.Near(k, c, Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2)

def near_day(k, c, base, x, n, a, b, l, g, left, lefu, a2, b2, left2, lefu2, s, u, w, la, lb, ea, eb, hg, hx, hc, sh, cold, j, here, wait, ua, ub):
  match ua ub:
    case Inl{oa} Inl{ob}:
      S.near_both(k, c, base, x, n, left, lefu, left2, lefu2, s, u, hx, oa, ob, j)
    case Inr{Inl{e}} ub:
      near_idle(k, c, base, x, n, a, b, l, g, left, lefu, a2, b2, left2, lefu2, s, u, la, lb, ea, eb, hg, sh, here, few_left(a, b, l, la, lb, Inl{e}, wait))
    case Inr{Inr{e}} ub:
      near_cold(k, c, base, x, n, a, b, l, g, left, lefu, a2, b2, left2, lefu2, s, u, w, e, cold, hx, hc, sh)
    case Inl{oa} Inr{Inl{e}}:
      near_idle(k, c, base, x, n, a, b, l, g, left, lefu, a2, b2, left2, lefu2, s, u, la, lb, ea, eb, hg, sh, here, few_left(a, b, l, la, lb, Inr{e}, wait))
    case Inl{oa} Inr{Inr{e}}:
      near_cold(k, c, base, x, n, a, b, l, g, left, lefu, a2, b2, left2, lefu2, s, u, w, e, cold, hx, hc, sh)

# ---- The feed over the tick ----

def owed_least(+g: Nat, +x: Nat, +o: Nat) -> T.Le(Nat.add(g, x), Nat.add(Nat.add(g, x), o)):
  A.le_add_r(Nat.add(g, x), o)

def owed_few(+g: Nat, +x: Nat, +k: Nat, +c: Nat, +hg: T.Le(g, Nat.mul(1n, Nat.mul(c, k))), +hx: T.Le(x, Nat.mul(2n, k)), +hc: T.Le(k, Nat.mul(c, k))) -> T.Le(Nat.add(g, x), Nat.mul(3n, Nat.mul(c, k))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{3n, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}, T.Claim{T.V{3n}, T.V{2n}}], [g, x, Nat.mul(c, k), k], (hg, (hx, (hc, (hc, Unit{})))), {==})

# What waits is cut to five.
def Settled(+k: Nat, +c: Nat, +base: Nat, +n: Nat, +a: Nat, +b: Nat, +l: Nat, +new: Nat) -> Type:
  &lv:Nat -> {Nat.min(l, 5n) == lv : Nat} & S.Here(k, c, base, n, a, b, lv, Tk.kept(Nat.is_le(5n, lv), new))

def full_now(+q: Nat, +a: Nat, +b: Nat, wait: T.Le(5n+q, 0n) | Du.Full(a, b)) -> Du.Full(a, b):
  match wait:
    case Inl{o}:
      Empty.absurd(Du.Full(a, b), M.clash(o))
    case Inr{f}:
      f

def full_here(+k: Nat, +c: Nat, +base: Nat, +n: Nat, +a: Nat, +b: Nat, +f: Du.Full(a, b), +h: S.Here(k, c, base, n, 10n, 10n, 5n, 0n)) -> S.Here(k, c, base, n, a, b, 5n, 0n):
  (ea, eb) = f
  %Equal.sym(Nat, a, 10n, ea) : S.Here(k, c, base, n, _, b, 5n, 0n)
  %Equal.sym(Nat, b, 10n, eb) : S.Here(k, c, base, n, 10n, _, 5n, 0n)
  h

def settled_as(+k: Nat, +c: Nat, +base: Nat, +n: Nat, +a: Nat, +b: Nat, +l: Nat, +new: Nat, +lv: Nat, +its: {Nat.min(l, 5n) == lv : Nat}, +h: S.Here(k, c, base, n, a, b, l, new), +ten: S.Here(k, c, base, n, 10n, 10n, 5n, 0n), wait: T.Le(l, 0n) | Du.Full(a, b), or: ({l == lv : Nat} & {Nat.is_le(5n, lv) == False{} : Bool}) | (&q:Nat -> {l == 5n+q : Nat} & {lv == 5n : Nat})) -> Settled(k, c, base, n, a, b, l, new):
  match or:
    case Inl{both}:
      (same, no) = both
      (lv, (its, (%Equal.sym(Bool, Nat.is_le(5n, lv), False{}, no) : S.Here(k, c, base, n, a, b, lv, Tk.kept(_, new))
        (%same : S.Here(k, c, base, n, a, b, _, new)
          h))))
    case Inr{more}:
      (+q, both) = more
      (+big, +five) = both
      (lv, (its, (%Equal.sym(Nat, lv, 5n, five) : S.Here(k, c, base, n, a, b, _, Tk.kept(Nat.is_le(5n, _), new))
        full_here(k, c, base, n, a, b, full_now(q, a, b, (%big : T.Le(_, 0n) | Du.Full(a, b); wait)), ten))))

def settled(+k: Nat, +c: Nat, +base: Nat, +n: Nat, +a: Nat, +b: Nat, +l: Nat, +new: Nat, +h: S.Here(k, c, base, n, a, b, l, new), +ten: S.Here(k, c, base, n, 10n, 10n, 5n, 0n), wait: T.Le(l, 0n) | Du.Full(a, b), cap: Tk.Capped(l)) -> Settled(k, c, base, n, a, b, l, new):
  (+lv, both) = cap
  (+its, or) = both
  settled_as(k, c, base, n, a, b, l, new, lv, its, h, ten, wait, or)

