import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidDuoTick.bend as Dt
import ./FluidDuoDay.bend as Dd
import ./FluidOne.bend as P
import ./FluidTick.bend as Tk
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The whole tick of the two makers of FluidDuo: the feed, both makers, the belt outside.
# Written by explore/fluids/proof/pre.py from duodusk.src.

def crafts(y: Dd.Gh) -> Nat:
  match y:
    case Dd.Gh{left, lefu, n}:
      n

def seen(+z: C.Brew, x: Dd.St, +p: U32, +q: U32) -> Nat:
  match x:
    case Dd.St{a, b, p2, q2, ph}:
      Nat.add(P.seen(z, p, p2), P.seen(z, q, q2))

# r: how the tick ended. new: what is owed unless the inlet is full.
def Dusk(+z: C.Brew, +k: Nat, +new: Nat, +base: Nat, +n: Nat, +p: U32, +q: U32, +now: Nat, +r: G.After) -> Type:
  &lv:Nat -> &x:Dd.St -> &y:Dd.Gh -> {r == G.After{Dd.state(z, x, lv, now, True{}), 0n} : G.After} & M.Both(Dd.Good(z, k, Tk.kept(Nat.is_le(5n, lv), new), lv, base, True{}, x, y), T.Le(crafts(y), Nat.add(seen(z, x, p, q), n)))

# What is known when the feed is done.
def Fed(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +lv: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat) -> Data:
  M.Both(M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(C.Wound(z, left, p), C.Wound(z, lefu, q)), S.Short(C.span(z), left, lefu))),
    M.Both(M.Both(S.Near(k, C.span(z), base, n, left, lefu), M.Both(Dd.Cold(w, base), T.Le(lv, 5n))),
      M.Both(S.Here(k, C.span(z), Nat.add(base, x), n, a, b, l, Nat.add(g, x)), S.Here(k, C.span(z), Nat.add(base, x), n, a, b, lv, Tk.kept(Nat.is_le(5n, lv), new)))))

def Sized(+z: C.Brew, +k: Nat, +x: Nat, +g: Nat) -> Data:
  M.Both({C.by_tick(z) == False{} : Bool}, M.Both(T.Le(g, Nat.mul(1n, Nat.mul(C.span(z), k))), M.Both(T.Le(x, Nat.mul(2n, k)), T.Le(k, Nat.mul(C.span(z), k)))))

def sums(+s: Nat, +u: Nat, +n: Nat, +f: Nat, +h: Nat, +os: T.Le(s, f), +ou: T.Le(u, h)) -> T.Le(Nat.add(s, Nat.add(u, n)), Nat.add(Nat.add(f, h), n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}], [s, u, n, f, h], (os, (ou, Unit{})), {==})

def at_night(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +lv: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, +b2: Nat, +lefu2: Nat, +q2: U32, +u: Nat, +size: Sized(z, k, x, g), +fed: Fed(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu), wait: T.Le(l, 0n) | Du.Full(a, b), one: Dt.Step(z, w, a, left, p, a2, left2, p2, s), two: Dt.Step(z, w, b, lefu, q, b2, lefu2, q2, u), +j: G.Work, last: Dd.Napped(z, ws, vs, B.Tick{fi, be, tt, w}, a2, b2, p2, q2, j)) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], j}, now, False{})):
  (+nt, z1) = size
  (+hg, z2) = z1
  (+hx, +hc) = z2
  (+f1, f2) = fed
  (+ten, f3) = f1
  (+la, +lb) = ten
  (+f4, f5) = f2
  (+near, f6) = f4
  (+cold, +five) = f6
  (+here, +kept) = f5
  (+k1, ua) = one
  (+k2, ub) = two
  (+ph2, l1) = last
  (+done, l2) = l1
  (+its, +same) = l2
  +ea = {Dt.items(z, a, left, p, a2, left2, p2, s, k1) : {Nat.add(s, a2) == a : Nat}}
  +eb = {Dt.items(z, b, lefu, q, b2, lefu2, q2, u, k2) : {Nat.add(u, b2) == b : Nat}}
  +n2 = {Nat.add(s, Nat.add(u, n)) : Nat}
  +sh = {(Dt.short(z, a, left, p, a2, left2, p2, s, k1), Dt.short(z, b, lefu, q, b2, lefu2, q2, u, k2)) : S.Short(C.span(z), left2, lefu2)}
  %Equal.sym(G.Work, j, Du.work(z, a2, b2, p2, q2, Du.belt(ph2), done, []), its) : Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], _}, now, False{}))
  %same : Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.After{G.State{Du.cells(z, a2, b2, p2, q2, Du.belt(ph2)), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, True{}, False{}}, 0n})
  (lv, (Dd.St{a2, b2, p2, q2, ph2}, (Dd.Gh{left2, lefu2, n2}, ((%same : {G.After{G.State{Du.cells(z, a2, b2, p2, q2, Du.belt(ph2)), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, True{}, False{}}, 0n} == G.After{G.State{Du.cells(z, a2, b2, p2, q2, Du.belt(ph2)), _, [lv], now, True{}, False{}}, 0n} : G.After}; {==}),
    (((Dd.near_day(k, C.span(z), base, x, n, a, b, l, Nat.add(g, x), left, lefu, a2, b2, left2, lefu2, s, u, w, la, lb, ea, eb, Dd.owed_few(g, x, k, C.span(z), hg, hx, hc), hx, hc, sh, cold, near,
          S.here_made(k, C.span(z), Nat.add(base, x), n, a, b, l, Nat.add(g, x), a2, b2, s, u, ea, eb, here), wait, ua, ub),
        S.here_made(k, C.span(z), Nat.add(base, x), n, a, b, lv, Tk.kept(Nat.is_le(5n, lv), new), a2, b2, s, u, ea, eb, kept)),
      ((sh, (Dt.winds(z, a, left, p, a2, left2, p2, s, k1), Dt.winds(z, b, lefu, q, b2, lefu2, q2, u, k2))), ((A.le_trans(a2, a, 10n, Dd.part_le(s, a2, a, ea), la), A.le_trans(b2, b, 10n, Dd.part_le(u, b2, b, eb), lb)), (Unit{}, five)))),
      sums(s, u, n, P.seen(z, p, p2), P.seen(z, q, q2), Dt.counted(z, a, left, p, a2, left2, p2, s, k1), Dt.counted(z, b, lefu, q, b2, lefu2, q2, u, k2)))))))

# ---- The turns in their order ----

def after_one(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +lv: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, +size: Sized(z, k, x, g), +fed: Fed(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu), wait: T.Le(l, 0n) | Du.Full(a, b), one: Dt.Step(z, w, a, left, p, a2, left2, p2, s), +j: G.Work, turned: Dt.Turned1(z, ws, vs, fi, be, tt, w, Du.belt(ph), [0n], Dd.tail(ph), a2, p2, b, lefu, q, j)) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], G.run(18n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, j)}, now, False{})):
  (+b2, t1) = turned
  (+lefu2, t2) = t1
  (+q2, t3) = t2
  (+u, t4) = t3
  (+its, two) = t4
  %Equal.sym(G.Work, j, Du.work(z, a2, b2, p2, q2, Du.belt(ph), [1n, 0n], Dd.tail(ph)), its) : Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], G.run(18n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, _)}, now, False{}))
  at_night(z, ws, vs, fi, be, tt, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu, a2, left2, p2, s, b2, lefu2, q2, u, size, fed, wait, one, two, G.run(18n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, Du.work(z, a2, b2, p2, q2, Du.belt(ph), [1n, 0n], Dd.tail(ph))), Dd.last_turn(ph, z, ws, vs, B.Tick{fi, be, tt, w}, a2, b2, p2, q2))

def two_wound(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +lv: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, h: Fed(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu)) -> M.Both(C.Wound(z, left, p), C.Wound(z, lefu, q)):
  ((o, (x, y)), more) = h
  x

def two_short(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +lv: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, h: Fed(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu)) -> S.Short(C.span(z), left, lefu):
  ((o, (x, y)), more) = h
  y

def nominal(+z: C.Brew, +k: Nat, +x: Nat, +g: Nat, h: Sized(z, k, x, g)) -> {C.by_tick(z) == False{} : Bool}:
  (a, b) = h
  a

def after_zero(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +lv: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +size: Sized(z, k, x, g), +fed: Fed(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu), wait: T.Le(l, 0n) | Du.Full(a, b), +j: G.Work, turned: Dt.Turned0(z, ws, vs, fi, be, tt, w, Du.belt(ph), [], 1n <> Dd.tail(ph), b, q, a, left, p, j)) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], G.run(19n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, j)}, now, False{})):
  (+a2, t1) = turned
  (+left2, t2) = t1
  (+p2, t3) = t2
  (+s, t4) = t3
  (+its, one) = t4
  %Equal.sym(G.Work, j, Du.work(z, a2, b, p2, q, Du.belt(ph), [0n], 1n <> Dd.tail(ph)), its) : Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], G.run(19n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, _)}, now, False{}))
  after_one(z, ws, vs, fi, be, tt, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu, a2, left2, p2, s, size, fed, wait, one, G.visit(Some{G.Craft{P.maker(z), [b, 0n], q, 0n}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), vs}}, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 1n, Du.work(z, a2, b, p2, q, Du.belt(ph), [0n], Dd.tail(ph))),
    Dt.turn1(w, b, z, ws, vs, fi, be, tt, Du.belt(ph), [0n], Dd.tail(ph), a2, p2, lefu, q, nominal(z, k, x, g, size), T.second(C.Wound(z, left, p), C.Wound(z, lefu, q), two_wound(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu, fed)), T.second(T.Le(left, C.span(z)), T.Le(lefu, C.span(z)), two_short(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu, fed))))

def turns(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +lv: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +size: Sized(z, k, x, g), +fed: Fed(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu), wait: T.Le(l, 0n) | Du.Full(a, b)) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], G.run(20n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, Du.work(z, a, b, p, q, Du.belt(ph), [], Du.order(ph)))}, now, False{})):
  %Equal.sym(+List<Nat>, Du.order(ph), 0n <> 1n <> Dd.tail(ph), Dd.order_is(ph)) : Dusk(z, k, new, Nat.add(base, x), n, p, q, now, G.close(G.Pour{[lv], G.run(20n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, Du.work(z, a, b, p, q, Du.belt(ph), [], _))}, now, False{}))
  after_zero(z, ws, vs, fi, be, tt, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu, size, fed, wait, G.visit(Some{G.Craft{P.maker(z), [a, 0n], p, 0n}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}}, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 0n, Du.work(z, a, b, p, q, Du.belt(ph), [], 1n <> Dd.tail(ph))),
    Dt.turn0(w, a, z, ws, vs, fi, be, tt, Du.belt(ph), [], 1n <> Dd.tail(ph), b, q, left, p, nominal(z, k, x, g, size), T.first(C.Wound(z, left, p), C.Wound(z, lefu, q), two_wound(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu, fed)), T.first(T.Le(left, C.span(z)), T.Le(lefu, C.span(z)), two_short(z, w, k, base, x, n, g, new, now, ph, a, b, l, lv, p, q, left, lefu, fed))))

# ---- The tick ----

def min_five(+l: Nat, or: {Nat.is_le(l, 5n) == True{} : Bool} | {Nat.is_lt(5n, l) == True{} : Bool}) -> T.Le(Nat.min(l, 5n), 5n):
  match l or:
    case 0n or:
      {==}
    case 1n or:
      {==}
    case 2n or:
      {==}
    case 3n or:
      {==}
    case 4n or:
      {==}
    case 5n++q or:
      %Equal.sym(Nat, Nat.min(5n+q, 5n), 5n, Tk.cap_five(q)) : T.Le(_, 5n)
      {==}

def six(o: Bool, +l: Nat, +h: T.Le(l, 5n)) -> T.Le(Nat.add(M.ones(o), l), 6n):
  match o:
    case True{}:
      h
    case False{}:
      A.le_trans(l, 5n, 6n, h, {==})


# The balance before the tick, as Good says it.
def Before(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +n: Nat, +g: Nat, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat) -> Data:
  M.Both(M.Both(S.Near(k, C.span(z), base, n, left, lefu), S.Here(k, C.span(z), base, n, a, b, l, g)),
    M.Both(M.Both(S.Short(C.span(z), left, lefu), M.Both(C.Wound(z, left, p), C.Wound(z, lefu, q))), M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(Dd.Cold(w, base), T.Le(l, 5n)))))

def fed_all(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +o: Bool, +clock: Nat, +w: Bool, +gauge: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +a1: Nat, +b1: Nat, +l1: Nat, +lv: Nat, +size: Sized(z, k, x, g), +bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu), +same: {Nat.add(Nat.add(a1, b1), l1) == Nat.add(Nat.add(a, b), Nat.add(M.ones(o), l)) : Nat}, +ten: M.Both(T.Le(a1, 10n), T.Le(b1, 10n)), +five: T.Le(lv, 5n), +kept: S.Here(k, C.span(z), Nat.add(base, x), n, a1, b1, lv, Tk.kept(Nat.is_le(5n, lv), new))) ->
    Fed(z, w, k, base, x, n, g, new, B.later(clock), ph, a1, b1, l1, lv, p, q, left, lefu):
  ((near, here), ((sh, wound), (tens, (cold, few)))) = bef
  ((ten, (wound, sh)), ((near, (cold, five)), (S.here_fed(k, C.span(z), base, n, a, b, l, g, M.ones(o), x, Nat.add(g, x), a1, b1, l1, Dd.owed_least(g, x, Nat.mul(M.ones(o), Nat.mul(C.span(z), k))), same, here), kept)))

def cut(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +o: Bool, +clock: Nat, +w: Bool, +gauge: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +a1: Nat, +b1: Nat, +l1: Nat, +size: Sized(z, k, x, g), +bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu), +same: {Nat.add(Nat.add(a1, b1), l1) == Nat.add(Nat.add(a, b), Nat.add(M.ones(o), l)) : Nat}, +ten: M.Both(T.Le(a1, 10n), T.Le(b1, 10n)), wait: T.Le(l1, 0n) | Du.Full(a1, b1), set: Dd.Settled(k, C.span(z), Nat.add(base, x), n, a1, b1, l1, new)) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, B.later(clock), G.close(G.Pour{[Nat.min(l1, 5n)], G.run(20n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a1, b1, p, q, Du.belt(ph), [], Du.order(ph)))}, B.later(clock), False{})):
  (+lv, s1) = set
  (+its, +kept) = s1
  %Equal.sym(Nat, Nat.min(l1, 5n), lv, its) : Dusk(z, k, new, Nat.add(base, x), n, p, q, B.later(clock), G.close(G.Pour{[_], G.run(20n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a1, b1, p, q, Du.belt(ph), [], Du.order(ph)))}, B.later(clock), False{}))
  turns(z, ws, vs, B.fire_of(B.tick_of(B.later(clock), w)), B.beat_of(B.tick_of(B.later(clock), w)), B.tock_of(B.tick_of(B.later(clock), w)), w, k, base, x, n, g, new, B.later(clock), ph, a1, b1, l1, lv, p, q, left, lefu, size,
    fed_all(z, ws, vs, o, clock, w, gauge, k, base, x, n, g, new, ph, a, b, l, p, q, left, lefu, a1, b1, l1, lv, size, bef, same, ten, (%its : T.Le(_, 5n); min_five(l1, A.le_or_gt(l1, 5n))), kept), wait)

def near_of(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +n: Nat, +g: Nat, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu)) -> S.Near(k, C.span(z), base, n, left, lefu):
  ((near, here), more) = bef
  near

def here_of(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +n: Nat, +g: Nat, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu)) -> S.Here(k, C.span(z), base, n, a, b, l, g):
  ((near, here), more) = bef
  here

def ten_full(+z: C.Brew, +k: Nat, +x: Nat, +g: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat, size: Sized(z, k, x, g), +near: S.Near(k, C.span(z), base, n, left, lefu)) -> S.Here(k, C.span(z), Nat.add(base, x), n, 10n, 10n, 5n, 0n):
  (nt, (hg, (hx, hc))) = size
  S.here_full(k, C.span(z), base, n, x, left, lefu, hx, hc, near)

def twice(+l: Nat, +a: Nat, +b: Nat, h: T.Le(l, 0n) | Du.Full(a, b)) -> (T.Le(l, 0n) | Du.Full(a, b)) & (T.Le(l, 0n) | Du.Full(a, b)):
  match h:
    case Inl{+o}:
      (Inl{o}, Inl{o})
    case Inr{+f}:
      (Inr{f}, Inr{f})

def sorted_two(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +o: Bool, +clock: Nat, +w: Bool, +gauge: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +a1: Nat, +b1: Nat, +l1: Nat, +size: Sized(z, k, x, g), +bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu), +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(M.ones(o), Nat.mul(C.span(z), k)))), +facts: M.Both({Nat.add(Nat.add(a1, b1), l1) == Nat.add(Nat.add(a, b), Nat.add(M.ones(o), l)) : Nat}, M.Both(T.Le(a1, 10n), T.Le(b1, 10n))), waits: (T.Le(l1, 0n) | Du.Full(a1, b1)) & (T.Le(l1, 0n) | Du.Full(a1, b1))) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, B.later(clock), G.close(G.Pour{[Nat.min(l1, 5n)], G.run(20n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a1, b1, p, q, Du.belt(ph), [], Du.order(ph)))}, B.later(clock), False{})):
  (+same, +ten) = facts
  (w1, w2) = waits
  cut(z, ws, vs, o, clock, w, gauge, k, base, x, n, g, new, ph, a, b, l, p, q, left, lefu, a1, b1, l1, size, bef, same, ten, w1, Dd.settled(k, C.span(z), Nat.add(base, x), n, a1, b1, l1, new,
    S.here_fed(k, C.span(z), base, n, a, b, l, g, M.ones(o), x, new, a1, b1, l1, owe, same, here_of(z, w, k, base, n, g, a, b, l, p, q, left, lefu, bef)),
    ten_full(z, k, x, g, base, n, left, lefu, size, near_of(z, w, k, base, n, g, a, b, l, p, q, left, lefu, bef)), w2, Tk.cap_at(l1)))

def sorted(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +o: Bool, +clock: Nat, +w: Bool, +gauge: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +a1: Nat, +b1: Nat, +l1: Nat, +size: Sized(z, k, x, g), +bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu), +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(M.ones(o), Nat.mul(C.span(z), k)))), +facts: M.Both({Nat.add(Nat.add(a1, b1), l1) == Nat.add(Nat.add(a, b), Nat.add(M.ones(o), l)) : Nat}, M.Both(T.Le(a1, 10n), T.Le(b1, 10n))), wait: T.Le(l1, 0n) | Du.Full(a1, b1)) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, B.later(clock), G.close(G.Pour{[Nat.min(l1, 5n)], G.run(20n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a1, b1, p, q, Du.belt(ph), [], Du.order(ph)))}, B.later(clock), False{})):
  sorted_two(z, ws, vs, o, clock, w, gauge, k, base, x, n, g, new, ph, a, b, l, p, q, left, lefu, a1, b1, l1, size, bef, owe, facts, twice(l1, a1, b1, wait))

# How the feed ends, as FluidDuo.Poured says it, for any f.
def Pours(+z: C.Brew, +p: U32, +q: U32, +c: G.Cell, +todo: +List<Nat>, +a: Nat, +b: Nat, +lv: Nat, +f: G.Fill) -> Type:
  &a2:Nat -> &b2:Nat -> &l2:Nat -> &c2:Nat -> {f == G.Fill{l2, c2, Du.work(z, a2, b2, p, q, c, [], todo)} : G.Fill} &
    M.Both({Nat.add(Nat.add(a2, b2), l2) == Nat.add(Nat.add(a, b), lv) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n))) & (T.Le(l2, 0n) | Du.Full(a2, b2))

def poured(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +o: Bool, +clock: Nat, +w: Bool, +gauge: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +f: G.Fill, +size: Sized(z, k, x, g), +bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu), +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(M.ones(o), Nat.mul(C.span(z), k)))), pour: Pours(z, p, q, Du.belt(ph), Du.order(ph), a, b, Nat.add(M.ones(o), l), f)) ->
    Dusk(z, k, new, Nat.add(base, x), n, p, q, B.later(clock), G.close(G.ran(Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), G.absorb(G.capped(1n, f), G.Pour{Nil{}, Du.work(z, a, b, p, q, Du.belt(ph), [], Du.order(ph))})), B.later(clock), False{})):
  (+a1, r1) = pour
  (+b1, r2) = r1
  (+l1, r3) = r2
  (+c1, r4) = r3
  (+its, r5) = r4
  (+facts, wait) = r5
  %Equal.sym(G.Fill, f, G.Fill{l1, c1, Du.work(z, a1, b1, p, q, Du.belt(ph), [], Du.order(ph))}, its) : Dusk(z, k, new, Nat.add(base, x), n, p, q, B.later(clock), G.close(G.ran(Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), G.absorb(G.capped(1n, _), G.Pour{Nil{}, Du.work(z, a, b, p, q, Du.belt(ph), [], Du.order(ph))})), B.later(clock), False{}))
  sorted(z, ws, vs, o, clock, w, gauge, k, base, x, n, g, new, ph, a, b, l, p, q, left, lefu, a1, b1, l1, size, bef, owe, facts, wait)

def ten_of(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +n: Nat, +g: Nat, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu)) -> M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), T.Le(l, 5n)):
  (one, (two, (tens, (cold, few)))) = bef
  (tens, few)

def fills(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +o: Bool, +clock: Nat, +w: Bool, +gauge: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +ph: Du.Ph, +a: Nat, +b: Nat, +l: Nat, +p: U32, +q: U32, +left: Nat, +lefu: Nat, +ten: M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), T.Le(l, 5n))) -> Pours(z, p, q, Du.belt(ph), Du.order(ph), a, b, Nat.add(M.ones(o), l), Du.rounds(6n, z, ws, vs, B.tick_of(B.later(clock), w), p, q, Du.belt(ph), Du.order(ph), a, b, Nat.add(M.ones(o), l), 0n)):
  Du.pours(6n, z, ws, vs, B.tick_of(B.later(clock), w), p, q, Du.belt(ph), Du.order(ph), a, b, Nat.add(M.ones(o), l), 0n,
    T.first(T.Le(a, 10n), T.Le(b, 10n), T.first(M.Both(T.Le(a, 10n), T.Le(b, 10n)), T.Le(l, 5n), ten)), T.second(T.Le(a, 10n), T.Le(b, 10n), T.first(M.Both(T.Le(a, 10n), T.Le(b, 10n)), T.Le(l, 5n), ten)),
    Inl{six(o, l, T.second(M.Both(T.Le(a, 10n), T.Le(b, 10n)), T.Le(l, 5n), ten))})

# o: whether the outside brings an item. g: what is owed before, new: after, unless the inlet is full.
law tick_ok:
  for +z: C.Brew
  for +ws: +List<B.Way>
  for +vs: +List<B.Way>
  for +o: Bool
  for +clock: Nat
  for +w: Bool
  for +gauge: Nat
  for +k: Nat
  for +base: Nat
  for +x: Nat
  for +n: Nat
  for +g: Nat
  for +new: Nat
  for +ph: Du.Ph
  for +a: Nat
  for +b: Nat
  for +l: Nat
  for +p: U32
  for +q: U32
  for +left: Nat
  for +lefu: Nat
  for +size: Sized(z, k, x, g)
  for +bef: Before(z, w, k, base, n, g, a, b, l, p, q, left, lefu)
  for +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(M.ones(o), Nat.mul(C.span(z), k))))
  Dusk(z, k, new, Nat.add(base, x), n, p, q, B.later(clock), G.tick(G.Plant{Du.parts(z, ws, vs), [G.Feed{Some{2n}, Game.South{}, 4n, 0n, R.Rate{M.ones(o), 0n}}], gauge}, Dd.state(z, Dd.St{a, b, p, q, ph}, l, clock, w)))

def tick_ok(z, ws, vs, o, clock, w, gauge, k, base, x, n, g, new, ph, a, b, l, p, q, left, lefu, size, bef, owe):
  poured(z, ws, vs, o, clock, w, gauge, k, base, x, n, g, new, ph, a, b, l, p, q, left, lefu, Du.rounds(6n, z, ws, vs, B.tick_of(B.later(clock), w), p, q, Du.belt(ph), Du.order(ph), a, b, Nat.add(M.ones(o), l), 0n), size, bef, owe, fills(z, ws, vs, o, clock, w, gauge, k, base, x, n, g, new, ph, a, b, l, p, q, left, lefu, ten_of(z, w, k, base, n, g, a, b, l, p, q, left, lefu, bef)))
