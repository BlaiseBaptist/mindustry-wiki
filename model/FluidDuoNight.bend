import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidSums.bend as F
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidDuoBelt.bend as Be
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# The end of a tick of FluidDuo: the turns of the two belts outside, in either order,
# each awake or asleep. Written by explore/fluids/proof/pre.py from duonight.src.


# Nobody is left to have a turn; the order is as before.
def Night(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +j: G.Work) -> Type:
  &a:Nat -> &b:Nat -> &r:P.Ride -> &row:F.Row -> &low:U32 -> &nap:Nat -> &n5:Nat -> &tl:Du.Tail -> &done:+List<Nat> -> {j == Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, done, []) : G.Work} & M.Both(M.Both({List.reverse.go(&2, Nat, done, Nil{}) == 0n <> 1n <> Du.list(tl) : +List<Nat>}, Du.Awake(tl, P.nap1(r, nap))), M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), M.Both({S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, P.Rides(o1, v, r, row, low)))))

def nod5(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +n5: Nat, +new: Nat, +done: +List<Nat>, +yes: Du.Tail, +no: Du.Tail, +eyes: {List.reverse.go(&2, Nat, 5n <> done, Nil{}) == 0n <> 1n <> Du.list(yes) : +List<Nat>}, +eno: {List.reverse.go(&2, Nat, done, Nil{}) == 0n <> 1n <> Du.list(no) : +List<Nat>}, +ayes: Du.Awake(yes, P.nap1(r, nap)), +ano: Du.Awake(no, P.nap1(r, nap)), +facts: M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), M.Both({S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, P.Rides(o1, v, r, row, low))))) ->
    Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(1n+fuel, Du.parts(z, ws, vs), t, G.requeue(c0, Du.nod(new), 5n, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, done, [])))):
  match c0:
    case True{}:
      (a, (b, (r, (row, (low, (nap, (new, (no, (done, ({==}, ((eno, ano), facts)))))))))))
    case False{}:
      (a, (b, (r, (row, (low, (nap, (new, (yes, (5n <> done, ({==}, ((eyes, ayes), facts)))))))))))

def dozed(+n5: Nat) -> Nat:
  M.doze(Nat.is_lt(n5, 60n), n5)

# Belt 5 has the last turn.
def last5(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +n5: Nat, +done: +List<Nat>, +yes: Du.Tail, +no: Du.Tail, +eyes: {List.reverse.go(&2, Nat, 5n <> done, Nil{}) == 0n <> 1n <> Du.list(yes) : +List<Nat>}, +eno: {List.reverse.go(&2, Nat, done, Nil{}) == 0n <> 1n <> Du.list(no) : +List<Nat>}, +ayes: Du.Awake(yes, P.nap1(r, nap)), +ano: Du.Awake(no, P.nap1(r, nap)), +facts: M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), M.Both({S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, P.Rides(o1, v, r, row, low))))) -> Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(2n+fuel, Du.parts(z, ws, vs), t, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, done, [5n]))):
  nod5(Nat.is_eq(dozed(n5), 60n), z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, fuel, a, b, r, row, low, nap, n5, dozed(n5), done, yes, no, eyes, eno, ayes, ano, facts)

def then5_at(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +n5: Nat, +c: G.Cell, +j: G.Work, at: Be.Placed(z, ws, vs, t, p, q, n5, c, [5n], [1n, 0n], a, b, r, low, nap, j), +facts: M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), M.Both({S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, P.Rides(o1, v, r, row, low))))) -> Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(2n+fuel, Du.parts(z, ws, vs), t, j)):
  match at:
    case Inl{x}:
      (+aw, its) = x
      %Equal.sym(G.Work, j, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, 4n <> [1n, 0n], [5n]), its) : Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(2n+fuel, Du.parts(z, ws, vs), t, _))
      last5(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, fuel, a, b, r, row, low, nap, n5, [4n, 1n, 0n], Du.T45{}, Du.T4{}, {==}, {==}, aw, aw, facts)
    case Inr{x}:
      (+aw, its) = x
      %Equal.sym(G.Work, j, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, [1n, 0n], M.swap([5n])), its) : Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(2n+fuel, Du.parts(z, ws, vs), t, _))
      last5(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, fuel, a, b, r, row, low, nap, n5, [1n, 0n], Du.T5{}, Du.T0{}, {==}, {==}, aw, aw, facts)

# Belt 4 had its turn, belt 5 comes after it.
def then5(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +n5: Nat, +c: G.Cell, +j: G.Work, got: Be.Rolled(z, ws, vs, t, p, q, n5, c, [5n], [1n, 0n], 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, j)) -> Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(2n+fuel, Du.parts(z, ws, vs), t, j)):
  (+a, g1) = got
  (+b, g2) = g1
  (+r, g3) = g2
  (+row, g4) = g3
  (+low, g5) = g4
  (+nap, g6) = g5
  (at, facts) = g6
  then5_at(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, fuel, a, b, r, row, low, nap, n5, c, j, at, facts)

def last4_at(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +n5: Nat, +c: G.Cell, +done: +List<Nat>, +yes: Du.Tail, +no: Du.Tail, +eyes: {List.reverse.go(&2, Nat, 4n <> done, Nil{}) == 0n <> 1n <> Du.list(yes) : +List<Nat>}, +eno: {List.reverse.go(&2, Nat, done, Nil{}) == 0n <> 1n <> Du.list(no) : +List<Nat>}, ayes: @+m:Nat -> @+e:{Nat.is_eq(m, 60n) == False{} : Bool} -> Du.Awake(yes, m), ano: @+m:Nat -> @+e:{Nat.is_eq(m, 60n) == True{} : Bool} -> Du.Awake(no, m), +j: G.Work, at: Be.Placed(z, ws, vs, t, p, q, n5, c, [], done, a, b, r, low, nap, j), +facts: M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), M.Both({S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, P.Rides(o1, v, r, row, low))))) -> Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(1n+fuel, Du.parts(z, ws, vs), t, j)):
  match at:
    case Inl{x}:
      (+aw, its) = x
      %Equal.sym(G.Work, j, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, 4n <> done, []), its) : Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(1n+fuel, Du.parts(z, ws, vs), t, _))
      (a, (b, (r, (row, (low, (nap, (n5, (yes, (4n <> done, ({==}, ((eyes, ayes(P.nap1(r, nap), aw)), facts)))))))))))
    case Inr{x}:
      (+aw, its) = x
      %Equal.sym(G.Work, j, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, done, M.swap([])), its) : Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(1n+fuel, Du.parts(z, ws, vs), t, _))
      (a, (b, (r, (row, (low, (nap, (n5, (no, (done, ({==}, ((eno, ano(P.nap1(r, nap), aw)), facts)))))))))))

# Belt 4 had the last turn.
def last4(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +n5: Nat, +c: G.Cell, +done: +List<Nat>, +yes: Du.Tail, +no: Du.Tail, +eyes: {List.reverse.go(&2, Nat, 4n <> done, Nil{}) == 0n <> 1n <> Du.list(yes) : +List<Nat>}, +eno: {List.reverse.go(&2, Nat, done, Nil{}) == 0n <> 1n <> Du.list(no) : +List<Nat>}, ayes: @+m:Nat -> @+e:{Nat.is_eq(m, 60n) == False{} : Bool} -> Du.Awake(yes, m), ano: @+m:Nat -> @+e:{Nat.is_eq(m, 60n) == True{} : Bool} -> Du.Awake(no, m), +j: G.Work, got: Be.Rolled(z, ws, vs, t, p, q, n5, c, [], done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, j)) -> Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(1n+fuel, Du.parts(z, ws, vs), t, j)):
  (+a, g1) = got
  (+b, g2) = g1
  (+r, g3) = g2
  (+row, g4) = g3
  (+low, g5) = g4
  (+nap, g6) = g5
  (at, facts) = g6
  last4_at(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, fuel, a, b, r, row, low, nap, n5, c, done, yes, no, eyes, eno, ayes, ano, j, at, facts)

# ---- Belt 4's turn ----

def turn4(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +n5: Nat, +rest: +List<Nat>, +done: +List<Nat>, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(row, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +cnt: {S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, r, row, low)) ->
    Be.Rolled(z, ws, vs, t, p, q, n5, P.belt1(r, low, nap), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(r, low, nap)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, done, rest))):
  Be.belt_turn(r, row, z, ws, vs, t, p, q, n5, rest, done, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, low, nap, gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid)

def first5(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +n5: Nat, +new: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(row, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +cnt: {S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, r, row, low)) -> Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(2n+fuel, Du.parts(z, ws, vs), t, G.requeue(c0, Du.nod(new), 5n, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, [1n, 0n], [4n])))):
  match c0:
    case True{}:
      last4(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, fuel, new, P.belt1(r, low, nap), [1n, 0n], Du.T4{}, Du.T0{}, {==}, {==}, +m => +e => e, +m => +e => e, G.visit(Some{P.belt1(r, low, nap)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(r, low, nap), new, [1n, 0n], [])), turn4(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, r, row, low, nap, new, [], [1n, 0n], gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid))
    case False{}:
      last4(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, fuel, new, P.belt1(r, low, nap), [5n, 1n, 0n], Du.T54{}, Du.T5{}, {==}, {==}, +m => +e => e, +m => +e => e, G.visit(Some{P.belt1(r, low, nap)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(r, low, nap), new, [5n, 1n, 0n], [])), turn4(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, r, row, low, nap, new, [], [5n, 1n, 0n], gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid))

# A sleeping belt is empty.
def Bare(+r: P.Ride, +row: F.Row) -> Data:
  M.Both({r == P.R0{} : P.Ride}, {row == F.W0{} : F.Row})

def bare(r: P.Ride, row: F.Row, +o1: U32, +v: Nat, +low: U32, +nap: Nat, rid: P.Rides(o1, v, r, row, low), sleeps: {Nat.is_eq(P.nap1(r, nap), 60n) == True{} : Bool}) -> Bare(r, row):
  match r row:
    case P.R0{} F.W0{}:
      ({==}, {==})
    case P.R0{} F.W1{e}:
      Empty.absurd(Bare(P.R0{}, F.W1{e}), rid)
    case P.R0{} F.W2{e, f}:
      Empty.absurd(Bare(P.R0{}, F.W2{e, f}), rid)
    case P.R0{} F.W3{e, f, i}:
      Empty.absurd(Bare(P.R0{}, F.W3{e, f, i}), rid)
    case P.R1{x} row:
      Empty.absurd(Bare(P.R1{x}, row), M.clash(sleeps))
    case P.R2{x, y} row:
      Empty.absurd(Bare(P.R2{x, y}, row), M.clash(sleeps))
    case P.R3{x, y, m} row:
      Empty.absurd(Bare(P.R3{x, y, m}, row), M.clash(sleeps))

def dues_bare(+row: F.Row, +k: Nat, +qq: Nat, +base: Nat, +tot: Nat, +h: Nat, +e: {row == F.W0{} : F.Row}) -> M.Both(S.Dues(row, k, qq, base, tot), S.Spaced(row, h)):
  %Equal.sym(F.Row, row, F.W0{}, e) : M.Both(S.Dues(_, k, qq, base, tot), S.Spaced(_, h))
  (Unit{}, Unit{})

def asleep(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(row, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +cnt: {S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, r, row, low), both: Bare(r, row)) -> M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), M.Both({S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, P.Rides(o1, v, r, row, low)))):
  (er, ew) = both
  ((oka, okb), (dues_bare(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n), h, ew), (cnt, rid)))

# ---- All of it ----

def nights(tl: Du.Tail, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +fuel: Nat, +a: Nat, +b: Nat, +r: P.Ride, +row: F.Row, +low: U32, +nap: Nat, +n5: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(row, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +cnt: {S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, r, row, low), +aw: Du.Awake(tl, P.nap1(r, nap))) -> Night(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.run(4n+fuel, Du.parts(z, ws, vs), t, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, [1n, 0n], Du.list(tl)))):
  match tl:
    case Du.T45{}:
      then5(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, 1n+fuel, n5, P.belt1(r, low, nap), G.visit(Some{P.belt1(r, low, nap)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, [1n, 0n], [5n])), turn4(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, r, row, low, nap, n5, [5n], [1n, 0n], gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid))
    case Du.T54{}:
      first5(Nat.is_eq(dozed(n5), 60n), z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, 1n+fuel, a, b, r, row, low, nap, n5, dozed(n5), gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid)
    case Du.T4{}:
      last4(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, 2n+fuel, n5, P.belt1(r, low, nap), [1n, 0n], Du.T4{}, Du.T0{}, {==}, {==}, +m => +e => e, +m => +e => e, G.visit(Some{P.belt1(r, low, nap)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, [1n, 0n], [])), turn4(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, r, row, low, nap, n5, [], [1n, 0n], gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid))
    case Du.T5{}:
      last5(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, 2n+fuel, a, b, r, row, low, nap, n5, [1n, 0n], Du.T5{}, Du.T0{}, {==}, {==}, aw, aw, asleep(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, r, row, low, nap, oka, okb, dues, spaced, cnt, rid, bare(r, row, o1, v, low, nap, rid, aw)))
    case Du.T0{}:
      (a, (b, (r, (row, (low, (nap, (n5, (Du.T0{}, ([1n, 0n], ({==}, (({==}, aw), asleep(z, ws, vs, t, p, q, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, r, row, low, nap, oka, okb, dues, spaced, cnt, rid, bare(r, row, o1, v, low, nap, rid, aw)))))))))))))
