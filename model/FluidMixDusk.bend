import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidMixTick.bend as Dt
import ./FluidDuoFeed.bend as Fe
import ./FluidDuoBelt.bend as Be
import ./FluidDuoNight.bend as Ni
import ./FluidDuoDay.bend as Dd
import ./FluidOne.bend as P
import ./FluidSums.bend as F
import ./FluidTick.bend as Tk
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The whole tick of two mixers behind the gate of FluidDuo (as FluidDuoDusk, but it
# counts the ticks of work): the feed, both makers, the belts outside.
# Written by explore/fluids/proof/pre.py from mixdusk.src.

# What the ticks counted are worth: n crafts were done before, with left and lefu ticks to go.
def Paid(+c: Nat, y: Dd.Gh, +n: Nat, +left: Nat, +lefu: Nat, +seen: Nat) -> Data:
  match y:
    case Dd.Gh{left2, lefu2, n2, row}:
      T.Le(Nat.add(Nat.mul(n2, c), Nat.add(left, lefu)), Nat.add(Nat.add(Nat.mul(n, c), Nat.add(left2, lefu2)), seen))

def seen(+z: C.Brew, x: Dd.St, +p: U32, +q: U32) -> Nat:
  match x:
    case Dd.St{a, b, p2, q2, r, low, n4, n5, tl}:
      Nat.add(P.seen(z, p, p2), P.seen(z, q, q2))

# r: how the tick ended. new: what is owed unless the inlet is full.
def Dusk(+z: C.Brew, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +new: Nat, +base: Nat, +n: Nat, +left: Nat, +lefu: Nat, +p: U32, +q: U32, +now: Nat, +re: G.After) -> Type:
  &lv:Nat -> &x:Dd.St -> &y:Dd.Gh -> {re == G.After{Dd.state(z, x, lv, now, True{}), 0n} : G.After} & M.Both(Dd.Good(z, o1, v, E, h, k, Tk.kept(Nat.is_le(5n, lv), new), lv, base, True{}, x, y), Paid(C.span(z), y, n, left, lefu, seen(z, x, p, q)))


def split(+c: Nat, +s: Nat, +u: Nat, +n: Nat) -> T.Le(Nat.mul(Nat.add(s, Nat.add(u, n)), c), Nat.add(Nat.mul(s, c), Nat.add(Nat.mul(u, c), Nat.mul(n, c)))):
  %A.add_mul(u, n, c) : T.Le(Nat.mul(Nat.add(s, Nat.add(u, n)), c), Nat.add(Nat.mul(s, c), _))
  %A.add_mul(s, Nat.add(u, n), c) : T.Le(Nat.mul(Nat.add(s, Nat.add(u, n)), c), _)
  A.le_refl(Nat.mul(Nat.add(s, Nat.add(u, n)), c))

def sums(+c: Nat, +s: Nat, +u: Nat, +n: Nat, +left: Nat, +lefu: Nat, +left2: Nat, +lefu2: Nat, +f: Nat, +h: Nat, +os: Dt.Pays(c, left, left2, s, f), +ou: Dt.Pays(c, lefu, lefu2, u, h)) ->
    T.Le(Nat.add(Nat.mul(Nat.add(s, Nat.add(u, n)), c), Nat.add(left, lefu)), Nat.add(Nat.add(Nat.mul(n, c), Nat.add(left2, lefu2)), Nat.add(f, h))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.Plus{T.V{9n}, T.V{2n}}, T.Plus{T.V{5n}, T.V{7n}}}, T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{3n}}}}], [Nat.mul(Nat.add(s, Nat.add(u, n)), c), left, lefu, Nat.mul(n, c), left2, lefu2, f, h, Nat.mul(s, c), Nat.mul(u, c)], (os, (ou, (split(c, s, u, n), Unit{}))), {==})


# Everybody had a turn: what is true in the evening.
def evening(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, +b2: Nat, +lefu2: Nat, +q2: U32, +u: Nat, +on1: Nat, +lv: Nat, +k1: Dt.Did(z, a, left, p, a2, left2, p2, s), +k2: Dt.Did(z, b, lefu, q, b2, lefu2, q2, u), +near2: S.Near(k, Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2),
  +hearb: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(lv, on1), Tk.kept(Nat.is_le(5n, lv), new)), +ent: S.Enter(lv, k, Nat.mul(C.span(z), k), Nat.add(base, x), on1, E), +five: T.Le(lv, 5n), +j: G.Work, got: Ni.Night(z, ws, vs, B.Tick{fi, be, tt, w}, p2, q2, o1, gp, v, E, h, k, Nat.mul(C.span(z), k), base, x, Nat.add(s, Nat.add(u, n)), left2, lefu2, on1, j)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], j}, now, False{})):
  (+a3, g1) = got
  (+b3, g2) = g1
  (+r3, g3) = g2
  (+row3, g4) = g3
  (+low3, g5) = g4
  (+nap3, g6) = g5
  (+n53, g7) = g6
  (+tl3, g8) = g7
  (+done, g9) = g8
  (+its, more) = g9
  ((same, awake), (tens, ((dues, spaced), (cnt3_, rid)))) = more
  +ordered = {same : {List.reverse.go(&2, Nat, done, Nil{}) == 0n <> 1n <> Du.list(tl3) : +List<Nat>}}
  +cnt3 = {Equal.sym(Nat, S.on(row3, Nat.add(Nat.add(a3, b3), Nat.add(s, Nat.add(u, n)))), on1, cnt3_) : {on1 == S.on(row3, Nat.add(Nat.add(a3, b3), Nat.add(s, Nat.add(u, n)))) : Nat}}
  %Equal.sym(G.Work, j, Du.work(z, a3, b3, p2, q2, P.belt1(r3, low3, nap3), n53, done, []), its) : Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], _}, now, False{}))
  (lv, (Dd.St{a3, b3, p2, q2, r3, low3, nap3, n53, tl3}, (Dd.Gh{left2, lefu2, Nat.add(s, Nat.add(u, n)), row3},
    ((%Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, done, Nil{}), 0n <> 1n <> Du.list(tl3), ordered) : {G.After{G.State{Du.cells(z, a3, b3, p2, q2, P.belt1(r3, low3, nap3), n53), _, [lv], now, True{}, False{}}, 0n} == G.After{G.State{Du.cells(z, a3, b3, p2, q2, P.belt1(r3, low3, nap3), n53), 0n <> 1n <> Du.list(tl3), [lv], now, True{}, False{}}, 0n} : G.After}; {==}),
    ((((near2, (%cnt3 : S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(lv, _), Tk.kept(Nat.is_le(5n, lv), new)); hearb)), (%cnt3 : S.Enter(lv, k, Nat.mul(C.span(z), k), Nat.add(base, x), _, E); ent)),
      (((dues, spaced), rid), ((((Dt.short(z, a, left, p, a2, left2, p2, s, k1), Dt.short(z, b, lefu, q, b2, lefu2, q2, u, k2)), (Dt.winds(z, a, left, p, a2, left2, p2, s, k1), Dt.winds(z, b, lefu, q, b2, lefu2, q2, u, k2))), tens), ((Unit{}, five), awake)))),
      sums(C.span(z), s, u, n, left, lefu, left2, lefu2, P.seen(z, p, p2), P.seen(z, q, q2), Dt.counted(z, a, left, p, a2, left2, p2, s, k1), Dt.counted(z, b, lefu, q, b2, lefu2, q2, u, k2)))))))

# Both makers had their turns.
def makers_done(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +row: F.Row, +l: Nat, +lv: Nat, +all: Nat, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, +b2: Nat, +lefu2: Nat, +q2: U32, +u: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low), +aw: Du.Awake(tl, P.nap1(r, n4)), +six: T.Le(l, 6n), +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}, +heara: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, Nat.add(g, x)), +hearb: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(lv, S.on(row, Nat.add(Nat.add(a, b), n))), Tk.kept(Nat.is_le(5n, lv), new)), +ent: S.Enter(lv, k, Nat.mul(C.span(z), k), Nat.add(base, x), S.on(row, Nat.add(Nat.add(a, b), n)), E), +five: T.Le(lv, 5n), one: Dt.Step(z, w, a, left, p, a2, left2, p2, s), two: Dt.Step(z, w, b, lefu, q, b2, lefu2, q2, u)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], G.run(22n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, Du.work(z, a2, b2, p2, q2, P.belt1(r, low, n4), n5, [1n, 0n], Du.list(tl)))}, now, False{})):
  (+k1, ua) = one
  (+k2, ub) = two
  +ea = {Dt.items(z, a, left, p, a2, left2, p2, s, k1) : {Nat.add(s, a2) == a : Nat}}
  +eb = {Dt.items(z, b, lefu, q, b2, lefu2, q2, u, k2) : {Nat.add(u, b2) == b : Nat}}
  +hk = {S.tick_q(k, Nat.mul(C.span(z), k), E, h, sz) : T.Le(Nat.mul(20n, k), Nat.mul(C.span(z), k))}
  +near2 = {Dd.near_day(w, k, C.span(z), base, x, n, a, b, left, lefu, left2, lefu2, s, u, l, all, Nat.add(g, x), row, la, lb, six, cnt, Dd.owed_few(g, x, k, Nat.mul(C.span(z), k), hg, hx, hk), hx, hk,
    (Dt.short(z, a, left, p, a2, left2, p2, s, k1), Dt.short(z, b, lefu, q, b2, lefu2, q2, u, k2)), cold, near, heara, ua, ub) : S.Near(k, Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(s, Nat.add(u, n)), left2, lefu2)}
  +same = {Equal.sym(Nat, Nat.add(Nat.add(a2, b2), Nat.add(s, Nat.add(u, n))), Nat.add(Nat.add(a, b), n), Dd.same_tot(a, b, n, a2, b2, s, u, ea, eb)) : {Nat.add(Nat.add(a, b), n) == Nat.add(Nat.add(a2, b2), Nat.add(s, Nat.add(u, n))) : Nat}}
  evening(z, ws, vs, fi, be, tt, w, o1, gp, v, E, h, k, base, x, n, g, new, now, a, b, p, q, n5, left, lefu, a2, left2, p2, s, b2, lefu2, q2, u, S.on(row, Nat.add(Nat.add(a, b), n)), lv, k1, k2, near2, hearb, ent, five, G.run(22n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, Du.work(z, a2, b2, p2, q2, P.belt1(r, low, n4), n5, [1n, 0n], Du.list(tl))),
    Ni.nights(tl, z, ws, vs, B.Tick{fi, be, tt, w}, p2, q2, o1, gp, v, E, h, k, Nat.mul(C.span(z), k), base, x, Nat.add(s, Nat.add(u, n)), left2, lefu2, S.on(row, Nat.add(Nat.add(a, b), n)), 18n, a2, b2, r, row, low, n4, n5, gear, sz, some, hx, near2,
      A.le_trans(a2, a, 10n, Dd.part_le(s, a2, a, ea), la), A.le_trans(b2, b, 10n, Dd.part_le(u, b2, b, eb), lb),
      (%same : S.Dues(row, k, Nat.mul(C.span(z), k), base, _); dues), spaced, (%same : {S.on(row, _) == S.on(row, Nat.add(Nat.add(a, b), n)) : Nat}; {==}), rid, aw))

def after_one(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +row: F.Row, +l: Nat, +lv: Nat, +all: Nat, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low), +aw: Du.Awake(tl, P.nap1(r, n4)), +six: T.Le(l, 6n), +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}, +heara: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, Nat.add(g, x)), +hearb: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(lv, S.on(row, Nat.add(Nat.add(a, b), n))), Tk.kept(Nat.is_le(5n, lv), new)), +ent: S.Enter(lv, k, Nat.mul(C.span(z), k), Nat.add(base, x), S.on(row, Nat.add(Nat.add(a, b), n)), E), +five: T.Le(lv, 5n), one: Dt.Step(z, w, a, left, p, a2, left2, p2, s), +j: G.Work, turned: Dt.Turned1(z, ws, vs, fi, be, tt, w, P.belt1(r, low, n4), n5, [0n], Du.list(tl), a2, p2, b, lefu, q, j)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], G.run(22n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, j)}, now, False{})):
  (+b2, t1) = turned
  (+lefu2, t2) = t1
  (+q2, t3) = t2
  (+u, t4) = t3
  (+its, two) = t4
  %Equal.sym(G.Work, j, Du.work(z, a2, b2, p2, q2, P.belt1(r, low, n4), n5, [1n, 0n], Du.list(tl)), its) : Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], G.run(22n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, _)}, now, False{}))
  makers_done(z, ws, vs, fi, be, tt, w, o1, gp, v, E, h, k, base, x, n, g, new, now, a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, lv, all, a2, left2, p2, s, b2, lefu2, q2, u, gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb, dues, spaced, rid, aw, six, cnt, heara, hearb, ent, five, one, two)

def after_zero(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +row: F.Row, +l: Nat, +lv: Nat, +all: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low), +aw: Du.Awake(tl, P.nap1(r, n4)), +six: T.Le(l, 6n), +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}, +heara: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, Nat.add(g, x)), +hearb: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(lv, S.on(row, Nat.add(Nat.add(a, b), n))), Tk.kept(Nat.is_le(5n, lv), new)), +ent: S.Enter(lv, k, Nat.mul(C.span(z), k), Nat.add(base, x), S.on(row, Nat.add(Nat.add(a, b), n)), E), +five: T.Le(lv, 5n), +j: G.Work, turned: Dt.Turned0(z, ws, vs, fi, be, tt, w, P.belt1(r, low, n4), n5, [], 1n <> Du.list(tl), b, q, a, left, p, j)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], G.run(23n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, j)}, now, False{})):
  (+a2, t1) = turned
  (+left2, t2) = t1
  (+p2, t3) = t2
  (+s, t4) = t3
  (+its, one) = t4
  %Equal.sym(G.Work, j, Du.work(z, a2, b, p2, q, P.belt1(r, low, n4), n5, [0n], 1n <> Du.list(tl)), its) : Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], G.run(23n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, _)}, now, False{}))
  after_one(z, ws, vs, fi, be, tt, w, o1, gp, v, E, h, k, base, x, n, g, new, now, a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, lv, all, a2, left2, p2, s, gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb, dues, spaced, rid, aw, six, cnt, heara, hearb, ent, five, one, G.visit(Some{G.Craft{P.maker(z), [b, 0n], q, 0n}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), vs}}, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 1n, Du.work(z, a2, b, p2, q, P.belt1(r, low, n4), n5, [0n], Du.list(tl))),
    Dt.turn1(w, b, z, ws, vs, fi, be, tt, P.belt1(r, low, n4), n5, [0n], Du.list(tl), a2, p2, lefu, q, nt, lu, wb, sb))

def turns(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +now: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +row: F.Row, +l: Nat, +lv: Nat, +all: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low), +aw: Du.Awake(tl, P.nap1(r, n4)), +six: T.Le(l, 6n), +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}, +heara: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, Nat.add(g, x)), +hearb: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(lv, S.on(row, Nat.add(Nat.add(a, b), n))), Tk.kept(Nat.is_le(5n, lv), new)), +ent: S.Enter(lv, k, Nat.mul(C.span(z), k), Nat.add(base, x), S.on(row, Nat.add(Nat.add(a, b), n)), E), +five: T.Le(lv, 5n)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, now, G.close(G.Pour{[lv], G.run(24n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], 0n <> 1n <> Du.list(tl)))}, now, False{})):
  after_zero(z, ws, vs, fi, be, tt, w, o1, gp, v, E, h, k, base, x, n, g, new, now, a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, lv, all, gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb, dues, spaced, rid, aw, six, cnt, heara, hearb, ent, five, G.visit(Some{G.Craft{P.maker(z), [a, 0n], p, 0n}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}}, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], 1n <> Du.list(tl))),
    Dt.turn0(w, a, z, ws, vs, fi, be, tt, P.belt1(r, low, n4), n5, [], 1n <> Du.list(tl), b, q, left, p, nt, lo, wa, sa))

# ---- The feed ----

# What waits is cut, and the turns begin.
def sorted_as(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +clock: Nat, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +row: F.Row, +l: Nat, +all: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low), +aw: Du.Awake(tl, P.nap1(r, n4)), +six: T.Le(l, 6n), +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}, +heara: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, Nat.add(g, x)), got: Dd.Cut(k, Nat.mul(C.span(z), k), Nat.add(base, x), S.on(row, Nat.add(Nat.add(a, b), n)), E, l, new)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.close(G.Pour{[Nat.min(l, 5n)], G.run(24n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], 0n <> 1n <> Du.list(tl)))}, B.later(clock), False{})):
  (+lv, g1) = got
  (+its, g2) = g1
  ((hearb, ent), five) = g2
  %Equal.sym(Nat, Nat.min(l, 5n), lv, its) : Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.close(G.Pour{[_], G.run(24n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], 0n <> 1n <> Du.list(tl)))}, B.later(clock), False{}))
  turns(z, ws, vs, B.fire_of(B.tick_of(B.later(clock), w)), B.beat_of(B.tick_of(B.later(clock), w)), B.tock_of(B.tick_of(B.later(clock), w)), w, o1, gp, v, E, h, k, base, x, n, g, new, B.later(clock), a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, lv, all, gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb, dues, spaced, rid, aw, six, cnt, heara, hearb, ent, five)

def sorted(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +clock: Nat, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +row: F.Row, +l: Nat, +all: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +heara: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, Nat.add(g, x)), +hearn: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, new), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low), +aw: Du.Awake(tl, P.nap1(r, n4)), +six: T.Le(l, 6n), +cnt: {Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))) == all : Nat}, +wt: F.Waits(l, E, h, row)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.close(G.Pour{[Nat.min(l, 5n)], G.run(24n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], 0n <> 1n <> Du.list(tl)))}, B.later(clock), False{})):
  sorted_as(z, ws, vs, clock, w, o1, gp, v, E, h, k, base, x, n, g, new, a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, all, gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb, dues, spaced, rid, aw, six, cnt, heara,
    Dd.cut(l, k, Nat.mul(C.span(z), k), Nat.add(base, x), S.on(row, Nat.add(Nat.add(a, b), n)), E, h, new, sz, (%Equal.sym(Nat, Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))), all, cnt) : S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), _, new); hearn), S.enter_wait(l, row, k, Nat.mul(C.span(z), k), base, x, Nat.add(Nat.add(a, b), n), E, h, hx, sz, wt, dues)))

def poured(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +clock: Nat, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +f: G.Fill, +old: G.Work, +all: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +heara: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, Nat.add(g, x)), +hearn: S.Here(Nat.mul(C.span(z), k), Nat.add(base, x), all, new), pour: Fe.Poured(z, ws, vs, B.tick_of(B.later(clock), w), a, b, p, q, n5, 43003360, o1, gp, v, E, h, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n), all, f)) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.close(G.ran(Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), G.absorb(G.capped(1n, f), G.Pour{Nil{}, old})), B.later(clock), False{})):
  (+l1, r1) = pour
  (+c1, r2) = r1
  (+r, r3) = r2
  (+row, r4) = r3
  (+low, r5) = r4
  (+n4, r6) = r5
  (+todo, r7) = r6
  (+its, r8) = r7
  (order, facts) = r8
  (+tl, o1_) = order
  (+lst, aw) = o1_
  (((dues, spaced), (due, rid)), ((cnt, six), wt)) = facts
  %Equal.sym(G.Fill, f, G.Fill{l1, c1, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], todo)}, its) : Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.close(G.ran(Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), G.absorb(G.capped(1n, _), G.Pour{Nil{}, old})), B.later(clock), False{}))
  %Equal.sym(+List<Nat>, todo, 0n <> 1n <> Du.list(tl), lst) : Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.close(G.Pour{[Nat.min(l1, 5n)], G.run(24n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], _))}, B.later(clock), False{}))
  sorted(z, ws, vs, clock, w, o1, gp, v, E, h, k, base, x, n, g, new, a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l1, all, gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb, heara, hearn, dues, spaced, rid, aw, six, cnt, wt)

def six(o: Bool, +l: Nat, +h: T.Le(l, 5n)) -> T.Le(Nat.add(M.ones(o), l), 6n):
  match o:
    case True{}:
      h
    case False{}:
      A.le_trans(l, 5n, 6n, h, {==})

def here_all(+qq: Nat, +base: Nat, +g: Nat, +o: Nat, +l: Nat, +on1: Nat, +h: S.Here(qq, base, Nat.add(o, Nat.add(l, on1)), g)) -> S.Here(qq, base, Nat.add(Nat.add(o, l), on1), g):
  %Equal.sym(Nat, Nat.add(Nat.add(o, l), on1), Nat.add(o, Nat.add(l, on1)), A.add_assoc(o, l, on1)) : S.Here(qq, base, _, g)
  h

def begun(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +clock: Nat, +w: Bool, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +base: Nat, +x: Nat, +n: Nat, +g: Nat, +new: Nat, +a: Nat, +b: Nat, +p: U32, +q: U32, +n5: Nat, +left: Nat, +lefu: Nat, +r: P.Ride, +low: U32, +n4: Nat, +tl: Du.Tail, +row: F.Row, +l: Nat, +o: Bool, +gauge: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h), +some: T.Le(1n, E), +nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu), +hg: T.Le(g, Nat.mul(C.span(z), k)), +hx: T.Le(x, Nat.mul(2n, k)), +near: S.Near(k, Nat.mul(C.span(z), k), base, n, left, lefu), +cold: Dd.Cold(w, base), +sa: T.Le(left, C.span(z)), +sb: T.Le(lefu, C.span(z)), +wa: C.Wound(z, left, p), +wb: C.Wound(z, lefu, q), +la: T.Le(a, 10n), +lb: T.Le(b, 10n), +here: S.Here(Nat.mul(C.span(z), k), base, Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))), g), +en: S.Enter(l, k, Nat.mul(C.span(z), k), base, S.on(row, Nat.add(Nat.add(a, b), n)), E), +dues: S.Dues(row, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +rid: P.Rides(o1, v, r, row, low), +five: T.Le(l, 5n), +aw: Du.Awake(tl, P.nap1(r, n4)), +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(M.ones(o), Nat.mul(C.span(z), k))))) ->
    Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.tick(G.Plant{Du.parts(z, ws, vs), [G.Feed{Some{4n}, Game.South{}, 5n, 0n, R.Rate{M.ones(o), 0n}}], gauge}, Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w))):
  poured(z, ws, vs, clock, w, o1, gp, v, E, h, k, base, x, n, g, new, a, b, p, q, n5, left, lefu, G.fill.go(6n, Du.parts(z, ws, vs), B.tick_of(B.later(clock), w), Some{4n}, Game.South{}, 5n, 1n, 0n, G.Fill{Nat.add(M.ones(o), l), 0n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], 0n <> 1n <> Du.list(tl))}), Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, [], 0n <> 1n <> Du.list(tl)), Nat.add(Nat.add(M.ones(o), l), S.on(row, Nat.add(Nat.add(a, b), n))), gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb,
    here_all(Nat.mul(C.span(z), k), Nat.add(base, x), Nat.add(g, x), M.ones(o), l, S.on(row, Nat.add(Nat.add(a, b), n)), S.here_fed(Nat.mul(C.span(z), k), base, Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))), g, M.ones(o), x, Nat.add(g, x), Dd.owed_least(g, x, Nat.mul(M.ones(o), Nat.mul(C.span(z), k))), here)),
    here_all(Nat.mul(C.span(z), k), Nat.add(base, x), new, M.ones(o), l, S.on(row, Nat.add(Nat.add(a, b), n)), S.here_fed(Nat.mul(C.span(z), k), base, Nat.add(l, S.on(row, Nat.add(Nat.add(a, b), n))), g, M.ones(o), x, new, owe, here)),
    Fe.fills(z, ws, vs, B.tick_of(B.later(clock), w), a, b, p, q, n5, 43003360, o1, gp, v, E, h, k, Nat.mul(C.span(z), k), base, Nat.add(Nat.add(a, b), n), Nat.add(Nat.add(M.ones(o), l), S.on(row, Nat.add(Nat.add(a, b), n))), r, low, n4, 0n <> 1n <> Du.list(tl), Nat.add(M.ones(o), l), row, gear, sz, some, (tl, ({==}, aw)),
      ((dues, spaced), (S.enter_all(l, k, Nat.mul(C.span(z), k), base, S.on(row, Nat.add(Nat.add(a, b), n)), g, E, h, sz, hg, here, en), rid)), ({==}, six(o, l, five))))

# o: whether the outside brings an item. g: what is owed before, new: after, unless the inlet is full.
law tick_ok:
  for +z: C.Brew
  for +ws: +List<B.Way>
  for +vs: +List<B.Way>
  for +clock: Nat
  for +w: Bool
  for +o1: U32
  for +gp: U32
  for +v: Nat
  for +E: Nat
  for +h: Nat
  for +k: Nat
  for +base: Nat
  for +x: Nat
  for +n: Nat
  for +g: Nat
  for +new: Nat
  for +a: Nat
  for +b: Nat
  for +p: U32
  for +q: U32
  for +n5: Nat
  for +left: Nat
  for +lefu: Nat
  for +r: P.Ride
  for +low: U32
  for +n4: Nat
  for +tl: Du.Tail
  for +row: F.Row
  for +l: Nat
  for +o: Bool
  for +gauge: Nat
  for +gear: P.Gear(43003360, o1, gp, v, E, h)
  for +sz: S.Sizes(k, Nat.mul(C.span(z), k), E, h)
  for +some: T.Le(1n, E)
  for +nt: {C.by_tick(z) == True{} : Bool}
  for +lo: T.Le(1n, left)
  for +lu: T.Le(1n, lefu)
  for +hg: T.Le(g, Nat.mul(C.span(z), k))
  for +hx: T.Le(x, Nat.mul(2n, k))
  for +owe: T.Le(Nat.add(g, x), Nat.add(new, Nat.mul(M.ones(o), Nat.mul(C.span(z), k))))
  for good: Dd.Good(z, o1, v, E, h, k, g, l, base, w, Dd.St{a, b, p, q, r, low, n4, n5, tl}, Dd.Gh{left, lefu, n, row})
  Dusk(z, o1, gp, v, E, h, k, new, Nat.add(base, x), n, left, lefu, p, q, B.later(clock), G.tick(G.Plant{Du.parts(z, ws, vs), [G.Feed{Some{4n}, Game.South{}, 5n, 0n, R.Rate{M.ones(o), 0n}}], gauge}, Dd.state(z, Dd.St{a, b, p, q, r, low, n4, n5, tl}, l, clock, w)))

def tick_ok(z, ws, vs, clock, w, o1, gp, v, E, h, k, base, x, n, g, new, a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, o, gauge, gear, sz, some, nt, lo, lu, hg, hx, owe, good):
  (((near, here), en), (((dues, spaced), rid), ((((sa, sb), (wa, wb)), (la, lb)), ((cold, five), aw)))) = good
  begun(z, ws, vs, clock, w, o1, gp, v, E, h, k, base, x, n, g, new, a, b, p, q, n5, left, lefu, r, low, n4, tl, row, l, o, gauge, gear, sz, some, nt, lo, lu, hg, hx, near, cold, sa, sb, wa, wb, la, lb, here, en, dues, spaced, rid, five, aw, owe)
