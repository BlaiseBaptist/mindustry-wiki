import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidIn.bend as In
import ./FluidSums.bend as F
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# The turn of the titanium belt of FluidDuo: it offers its first item to the gate.
# Written by explore/fluids/proof/pre.py from duobelt.src, which duobelt.py writes.


def Full(+a: Nat, +b: Nat) -> Data:
  M.Both({a == 10n : Nat}, {b == 10n : Nat})

# What becomes of an item at the end of the belt: one of the makers takes it, or both are full.
def Taken(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +b: Nat, +got: Maybe<&2, G.Work>) -> Type:
  (&a2:Nat -> &b2:Nat -> {got == Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)} : Maybe<&2, G.Work>} & M.Both({Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n)))) | ({got == None{} : Maybe<&2, G.Work>} & Full(a, b))

def take1(b: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +ok: T.Le(b, 10n)) -> Taken(z, ws, vs, t, p, q, n5, c, rest, done, 10n, b, G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, 10n, b, p, q, c, n5, done, rest))):
  match b:
    case 0n:
      Inl{(10n, (1n, ({==}, ({==}, ({==}, {==})))))}
    case 1n:
      Inl{(10n, (2n, ({==}, ({==}, ({==}, {==})))))}
    case 2n:
      Inl{(10n, (3n, ({==}, ({==}, ({==}, {==})))))}
    case 3n:
      Inl{(10n, (4n, ({==}, ({==}, ({==}, {==})))))}
    case 4n:
      Inl{(10n, (5n, ({==}, ({==}, ({==}, {==})))))}
    case 5n:
      Inl{(10n, (6n, ({==}, ({==}, ({==}, {==})))))}
    case 6n:
      Inl{(10n, (7n, ({==}, ({==}, ({==}, {==})))))}
    case 7n:
      Inl{(10n, (8n, ({==}, ({==}, ({==}, {==})))))}
    case 8n:
      Inl{(10n, (9n, ({==}, ({==}, ({==}, {==})))))}
    case 9n:
      Inl{(10n, (10n, ({==}, ({==}, ({==}, {==})))))}
    case 10n:
      Inr{({==}, ({==}, {==}))}
    case 11n++i:
      Empty.absurd(Taken(z, ws, vs, t, p, q, n5, c, rest, done, 10n, 11n+i, G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, 10n, 11n+i, p, q, c, n5, done, rest))), M.clash(ok))

def take(a: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +b: Nat, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n)) -> Taken(z, ws, vs, t, p, q, n5, c, rest, done, a, b, G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest))):
  match a:
    case 0n:
      Inl{(1n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 1n:
      Inl{(2n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 2n:
      Inl{(3n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 3n:
      Inl{(4n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 4n:
      Inl{(5n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 5n:
      Inl{(6n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 6n:
      Inl{(7n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 7n:
      Inl{(8n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 8n:
      Inl{(9n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 9n:
      Inl{(10n, (b, ({==}, ({==}, ({==}, okb)))))}
    case 10n:
      take1(b, z, ws, vs, t, p, q, n5, c, rest, done, okb)
    case 11n++i:
      Empty.absurd(Taken(z, ws, vs, t, p, q, n5, c, rest, done, 11n+i, b, G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, 11n+i, b, p, q, c, n5, done, rest))), M.clash(oka))

# The first item at x: a maker takes it, or it isn't at the end, or both makers are full.
def Went(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +b: Nat, +x: U32) -> Type:
  (&a2:Nat -> &b2:Nat -> {G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)) == Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)} : Maybe<&2, G.Work>} & M.Both({Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, M.Both(T.Le(a2, 10n), T.Le(b2, 10n)))) | ({G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)) == None{} : Maybe<&2, G.Work>} & ({U32.is_le(M.one(), x) == False{} : Bool} | Full(a, b)))

def went_on(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +b: Nat, +x: U32, +its: {G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)) == G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)) : Maybe<&2, G.Work>}, got: Taken(z, ws, vs, t, p, q, n5, c, rest, done, a, b, G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)))) -> Went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, x):
  match got:
    case Inl{g}:
      (+a2, g1) = g
      (+b2, g2) = g1
      (e, facts) = g2
      Inl{(a2, (b2, (Equal.trans(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)}, its, e), facts)))}
    case Inr{g}:
      (e, full) = g
      Inr{(Equal.trans(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), G.exits(True{}, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), None{}, its, e), Inr{full})}

def went_if(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +b: Nat, +x: U32, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +ec: {U32.is_le(M.one(), x) == c0 : Bool}, +its: {G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)) == G.exits(c0, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)) : Maybe<&2, G.Work>}) -> Went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, x):
  match c0:
    case True{}:
      went_on(z, ws, vs, t, p, q, n5, c, rest, done, a, b, x, its, take(a, z, ws, vs, t, p, q, n5, c, rest, done, b, oka, okb))
    case False{}:
      Inr{(its, Inl{ec})}

def went(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +b: Nat, +x: U32, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n)) -> Went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, x):
  went_if(U32.is_le(M.one(), x), z, ws, vs, t, p, q, n5, c, rest, done, a, b, x, oka, okb, {==}, {==})

# ---- The first item stays ----


def full_due(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +a: Nat, +b: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), full: Full(a, b)) -> S.Due(k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n), E):
  (ea, eb) = full
  %Equal.sym(Nat, a, 10n, ea) : S.Due(k, qq, Nat.add(base, x0), Nat.add(Nat.add(_, b), n), E)
  %Equal.sym(Nat, b, 10n, eb) : S.Due(k, qq, Nat.add(base, x0), Nat.add(Nat.add(10n, _), n), E)
  S.due_full(k, qq, Nat.add(base, x0), n, left, lefu, E, h, sz, near)

def stays(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +a: Nat, +b: Nat, +row: F.Row, +x: U32, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +at: P.Near(o1, v, x, A.pred(F.first_of(row))), +dues: S.Dues(row, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h),
  why: {U32.is_le(M.one(), x) == False{} : Bool} | Full(a, b)) -> &two:F.Row -> (M.Both(M.Both(S.Dues(two, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(two, h)), {S.on(two, Nat.add(Nat.add(a, b), n)) == S.on(row, Nat.add(Nat.add(a, b), n)) : Nat}) & F.Kept(F.slide(row, h), two, E, h)):
  match why:
    case Inl{e}:
      (F.slide(row, h), (((S.dues_slide(row, k, qq, base, x0, Nat.add(Nat.add(a, b), n), E, h, hx, sz, spaced, dues), S.spaced_slide(row, h, D.still_to_go(A.pred(F.first_of(row)), o1, x, v, D.speed_one(o1, gp, s, v, h, P.gear_speed(s, o1, gp, v, E, h, gear)), at, e))), S.on_kept(row, Nat.add(Nat.add(a, b), n), h)), Inl{{==}}))
    case Inr{full}:
      (F.anew(row, E, h), (((S.dues_anew(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n), E, h, sz, full_due(s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, a, b, gear, sz, some, hx, near, full)), S.spaced_anew(row, E, h, some)), S.on_anew(row, Nat.add(Nat.add(a, b), n), E, h)), Inr{In.anew_slide(row, E, h)}))

# ---- How the turn ends ----

# Belt 4 is still in the order, or it falls asleep.
def Placed(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +b: Nat, +r: P.Ride, +low: U32, +nap: Nat, +j: G.Work) -> Type:
  ({Nat.is_eq(P.nap1(r, nap), 60n) == False{} : Bool} & {j == Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, 4n <> done, rest) : G.Work}) | ({Nat.is_eq(P.nap1(r, nap), 60n) == True{} : Bool} & {j == Du.work(z, a, b, p, q, P.belt1(r, low, nap), n5, done, M.swap(rest)) : G.Work})

# tot2: the crafts done and the items in the makers. all: and those on the belt.
def Rolled(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +j: G.Work) -> Type:
  &a:Nat -> &b:Nat -> &r:P.Ride -> &row:F.Row -> &low:U32 -> &nap:Nat -> Placed(z, ws, vs, t, p, q, n5, c, rest, done, a, b, r, low, nap, j) & M.Both(M.Both(T.Le(a, 10n), T.Le(b, 10n)), M.Both(M.Both(S.Dues(row, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(row, h)), M.Both({S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, P.Rides(o1, v, r, row, low))))

def awake_on(r: P.Ride, +e: {P.nap1(r, 0n) == 0n : Nat}) -> {Nat.is_eq(P.nap1(r, 0n), 60n) == False{} : Bool}:
  %Equal.sym(Nat, P.nap1(r, 0n), 0n, e) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

def rolls(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +r: P.Ride, +low: U32, +row: F.Row, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +awake: {P.nap1(r, 0n) == 0n : Nat}, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +cnt: {S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, rid: P.Rides(o1, v, r, F.slide(row, h), low), kept: &two:F.Row -> (M.Both(M.Both(S.Dues(two, k, qq, Nat.add(base, x0), Nat.add(Nat.add(a, b), n)), S.Spaced(two, h)), {S.on(two, Nat.add(Nat.add(a, b), n)) == S.on(row, Nat.add(Nat.add(a, b), n)) : Nat}) & F.Kept(F.slide(row, h), two, E, h))) ->
    Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, Du.work(z, a, b, p, q, P.belt1(r, low, 0n), n5, 4n <> done, rest)):
  (+two, both) = kept
  (facts, how) = both
  ((dues, spaced), same) = facts
  (a, (b, (r, (two, (low, (0n, (Inl{(awake_on(r, awake), {==})}, ((oka, okb), ((dues, spaced), (Equal.trans(Nat, S.on(two, Nat.add(Nat.add(a, b), n)), S.on(row, Nat.add(Nat.add(a, b), n)), all, same, cnt), P.rides_kept(r, F.slide(row, h), two, s, gp, o1, v, E, h, low, gear, rid, how)))))))))))

def dues_to(row: F.Row, +k: Nat, +qq: Nat, +base: Nat, +n: Nat, +a: Nat, +b: Nat, +a2: Nat, +b2: Nat, +e: {Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, d: S.Dues(row, k, qq, base, 1n+Nat.add(Nat.add(a, b), n))) -> S.Dues(row, k, qq, base, Nat.add(Nat.add(a2, b2), n)):
  %Equal.sym(Nat, Nat.add(a2, b2), 1n+Nat.add(a, b), e) : S.Dues(row, k, qq, base, Nat.add(_, n))
  d

def on_to(row: F.Row, +n: Nat, +all: Nat, +a: Nat, +b: Nat, +a2: Nat, +b2: Nat, +e: {Nat.add(a2, b2) == 1n+Nat.add(a, b) : Nat}, c: {S.on(row, 1n+Nat.add(Nat.add(a, b), n)) == all : Nat}) -> {S.on(row, Nat.add(Nat.add(a2, b2), n)) == all : Nat}:
  %Equal.sym(Nat, Nat.add(a2, b2), 1n+Nat.add(a, b), e) : {S.on(row, Nat.add(_, n)) == all : Nat}
  c


def one_ends(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +q1: U32, +low: U32, +e: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(F.W1{e}, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(F.W1{e}, h), +cnt: {S.on(F.W1{e}, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, P.R1{q1}, F.W1{e}, low), +x: U32, +ex: {M.lead(q1, s, M.one()) == x : U32}, got: Went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, x)) -> Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.one.go(G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), 0n, x, Du.work(z, a, b, p, q, c, n5, done, rest)))):
  match got:
    case Inl{g}:
      (+a2, g1) = g
      (+b2, g2) = g1
      (+its, g3) = g2
      (+more1, g4) = g3
      (+oka2, okb2_) = g4
      +okb2 = {okb2_ : T.Le(b2, 10n)}
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)}, its) : Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.one.go(_, 0n, x, Du.work(z, a, b, p, q, c, n5, done, rest))))
      (a2, (b2, (P.R0{}, (F.W0{}, (M.one(), (0n, (Inl{({==}, {==})}, ((oka2, okb2), ((Unit{}, Unit{}), (on_to(F.W0{}, n, all, a, b, a2, b2, more1, cnt), Unit{}))))))))))
    case Inr{g}:
      (+its, why) = g
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), None{}, its) : Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.one.go(_, 0n, x, Du.work(z, a, b, p, q, c, n5, done, rest))))
      +moved = {(%ex : P.Rides(o1, v, P.R1{_}, F.slide(F.W1{e}, h), _); In.rides_next(P.R1{q1}, F.W1{e}, z, ws, True{}, True{}, True{}, True{}, s, None{}, False{}, o1, gp, v, k, E, h, low, gear, rid)) : P.Rides(o1, v, P.R1{x}, F.slide(F.W1{e}, h), x)}
      rolls(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, P.R1{x}, x, F.W1{e}, gear, sz, some, hx, near, {==}, oka, okb, cnt, moved, stays(s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, a, b, F.W1{e}, x, gear, sz, some, hx, near, T.second(P.In(x), P.Near(o1, v, x, A.pred(e)), T.first(M.Both(P.In(x), P.Near(o1, v, x, A.pred(e))), P.Near(o1, v, x, A.pred(e)), moved)), dues, spaced, why))

def one_turn(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +q1: U32, +low: U32, +e: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(F.W1{e}, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(F.W1{e}, h), +cnt: {S.on(F.W1{e}, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, P.R1{q1}, F.W1{e}, low)) -> Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.move1(0n, M.lead(q1, s, M.one()), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest)))):
  one_ends(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, q1, low, e, gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid, M.lead(q1, s, M.one()), {==}, went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, M.lead(q1, s, M.one()), oka, okb))

def spaced2(+e: Nat, +f: Nat, +h: Nat, o: S.Spaced(F.W2{e, f}, h)) -> S.Spaced(F.W1{f}, h):
  (some, ap) = o
  F.after_one(e, h, f, some, ap)

def spaced3(+e: Nat, +f: Nat, +i: Nat, +h: Nat, o: S.Spaced(F.W3{e, f, i}, h)) -> S.Spaced(F.W2{f, i}, h):
  (some, (ap, ap2)) = o
  (F.after_one(e, h, f, some, ap), ap2)

def two_ends(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +q1: U32, +y1: U32, +low: U32, +e: Nat, +f: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(F.W2{e, f}, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(F.W2{e, f}, h), +cnt: {S.on(F.W2{e, f}, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, P.R2{q1, y1}, F.W2{e, f}, low), +x: U32, +ex: {M.lead(q1, s, M.one()) == x : U32}, got: Went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, x)) -> Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.two.go(G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), 0n, x, 0n, y1, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest)))):
  match got:
    case Inl{g}:
      (+a2, g1) = g
      (+b2, g2) = g1
      (+its, g3) = g2
      (+more1, g4) = g3
      (+oka2, okb2_) = g4
      +okb2 = {okb2_ : T.Le(b2, 10n)}
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)}, its) : Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.two.go(_, 0n, x, 0n, y1, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest))))
      one_turn(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a2, b2, y1, low, f, gear, sz, some, hx, near, oka2, okb2, dues_to(F.W1{f}, k, qq, base, n, a, b, a2, b2, more1, T.second(S.Due(k, qq, base, Nat.add(Nat.add(a, b), n), e), S.Due(k, qq, base, 1n+Nat.add(Nat.add(a, b), n), f), dues)), spaced2(e, f, h, spaced), on_to(F.W1{f}, n, all, a, b, a2, b2, more1, cnt), In.drop2(o1, v, q1, y1, e, f, low, rid))
    case Inr{g}:
      (+its, why) = g
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), None{}, its) : Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.two.go(_, 0n, x, 0n, y1, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest))))
      +z1 = {M.follow(y1, x, s, M.one()) : U32}
      +moved = {(%ex : P.Rides(o1, v, P.R2{_, M.follow(y1, _, s, M.one())}, F.slide(F.W2{e, f}, h), M.lower(_, M.follow(y1, _, s, M.one()))); In.rides_next(P.R2{q1, y1}, F.W2{e, f}, z, ws, True{}, True{}, True{}, True{}, s, None{}, False{}, o1, gp, v, k, E, h, low, gear, rid)) : P.Rides(o1, v, P.R2{x, z1}, F.slide(F.W2{e, f}, h), M.lower(x, z1))}
      rolls(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, P.R2{x, z1}, M.lower(x, z1), F.W2{e, f}, gear, sz, some, hx, near, {==}, oka, okb, cnt, moved, stays(s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, a, b, F.W2{e, f}, x, gear, sz, some, hx, near, In.first2(o1, v, x, z1, A.pred(e), F.moved(f, A.pred(e), h), M.lower(x, z1), moved), dues, spaced, why))

def two_turn(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +q1: U32, +y1: U32, +low: U32, +e: Nat, +f: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(F.W2{e, f}, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(F.W2{e, f}, h), +cnt: {S.on(F.W2{e, f}, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, P.R2{q1, y1}, F.W2{e, f}, low)) -> Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.move2(0n, M.lead(q1, s, M.one()), 0n, y1, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest)))):
  two_ends(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, q1, y1, low, e, f, gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid, M.lead(q1, s, M.one()), {==}, went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, M.lead(q1, s, M.one()), oka, okb))

def three_ends(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +q1: U32, +y1: U32, +y2: U32, +low: U32, +e: Nat, +f: Nat, +i: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(F.W3{e, f, i}, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(F.W3{e, f, i}, h), +cnt: {S.on(F.W3{e, f, i}, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, P.R3{q1, y1, y2}, F.W3{e, f, i}, low), +x: U32, +ex: {M.lead(q1, s, M.one()) == x : U32}, got: Went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, x)) -> Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.three.go(G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), 0n, x, 0n, y1, 0n, y2, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest)))):
  match got:
    case Inl{g}:
      (+a2, g1) = g
      (+b2, g2) = g1
      (+its, g3) = g2
      (+more1, g4) = g3
      (+oka2, okb2_) = g4
      +okb2 = {okb2_ : T.Le(b2, 10n)}
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), Some{Du.work(z, a2, b2, p, q, c, n5, done, rest)}, its) : Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.three.go(_, 0n, x, 0n, y1, 0n, y2, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest))))
      two_turn(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a2, b2, y1, y2, low, f, i, gear, sz, some, hx, near, oka2, okb2, dues_to(F.W2{f, i}, k, qq, base, n, a, b, a2, b2, more1, T.second(S.Due(k, qq, base, Nat.add(Nat.add(a, b), n), e), M.Both(S.Due(k, qq, base, 1n+Nat.add(Nat.add(a, b), n), f), S.Due(k, qq, base, 2n+Nat.add(Nat.add(a, b), n), i)), dues)), spaced3(e, f, i, h, spaced), on_to(F.W2{f, i}, n, all, a, b, a2, b2, more1, cnt), In.drop3(o1, v, q1, y1, y2, e, f, i, low, rid))
    case Inr{g}:
      (+its, why) = g
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, 0n, Du.work(z, a, b, p, q, c, n5, done, rest)), None{}, its) : Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.three.go(_, 0n, x, 0n, y1, 0n, y2, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest))))
      +z1 = {M.follow(y1, x, s, M.one()) : U32}
      +z2 = {M.follow(y2, z1, s, M.one()) : U32}
      +moved = {(%ex : P.Rides(o1, v, P.R3{_, M.follow(y1, _, s, M.one()), M.follow(y2, M.follow(y1, _, s, M.one()), s, M.one())}, F.slide(F.W3{e, f, i}, h), M.lower(M.lower(_, M.follow(y1, _, s, M.one())), M.follow(y2, M.follow(y1, _, s, M.one()), s, M.one()))); In.rides_next(P.R3{q1, y1, y2}, F.W3{e, f, i}, z, ws, True{}, True{}, True{}, True{}, s, None{}, False{}, o1, gp, v, k, E, h, low, gear, rid)) : P.Rides(o1, v, P.R3{x, z1, z2}, F.slide(F.W3{e, f, i}, h), M.lower(M.lower(x, z1), z2))}
      rolls(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, P.R3{x, z1, z2}, M.lower(M.lower(x, z1), z2), F.W3{e, f, i}, gear, sz, some, hx, near, {==}, oka, okb, cnt, moved, stays(s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, a, b, F.W3{e, f, i}, x, gear, sz, some, hx, near, In.first3(o1, v, x, z1, z2, A.pred(e), F.moved(f, A.pred(e), h), F.moved(i, F.moved(f, A.pred(e), h), h), M.lower(M.lower(x, z1), z2), moved), dues, spaced, why))

def three_turn(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +q1: U32, +y1: U32, +y2: U32, +low: U32, +e: Nat, +f: Nat, +i: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +dues: S.Dues(F.W3{e, f, i}, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(F.W3{e, f, i}, h), +cnt: {S.on(F.W3{e, f, i}, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, P.R3{q1, y1, y2}, F.W3{e, f, i}, low)) -> Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.settle(4n, G.move3(0n, M.lead(q1, s, M.one()), 0n, y1, 0n, y2, s, M.one(), Du.parts(z, ws, vs), t, B.Lane{4n, Some{2n}, Game.South{}}, Du.work(z, a, b, p, q, c, n5, done, rest)))):
  three_ends(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, q1, y1, y2, low, e, f, i, gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid, M.lead(q1, s, M.one()), {==}, went(z, ws, vs, t, p, q, n5, c, rest, done, a, b, M.lead(q1, s, M.one()), oka, okb))

# ---- The belt's turn ----

def dozed(+n4: Nat) -> Nat:
  M.doze(Nat.is_lt(n4, 60n), n4)

def nods(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +c: G.Cell, +rest: +List<Nat>, +done: +List<Nat>, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +low: U32, +new: Nat, +ec: {Nat.is_eq(new, 60n) == c0 : Bool}, +oka: T.Le(a, 10n), +okb: T.Le(b, 10n), +cnt: {Nat.add(Nat.add(a, b), n) == all : Nat}) -> Rolled(z, ws, vs, t, p, q, n5, c, rest, done, s, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.requeue(c0, G.Belt{G.Empty{}, M.one(), new}, 4n, Du.work(z, a, b, p, q, c, n5, done, rest))):
  match c0:
    case True{}:
      (a, (b, (P.R0{}, (F.W0{}, (low, (new, (Inr{(ec, {==})}, ((oka, okb), ((Unit{}, Unit{}), (cnt, Unit{}))))))))))
    case False{}:
      (a, (b, (P.R0{}, (F.W0{}, (low, (new, (Inl{(ec, {==})}, ((oka, okb), ((Unit{}, Unit{}), (cnt, Unit{}))))))))))

def belt_turn(r: P.Ride, row: F.Row, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +n5: Nat, +rest: +List<Nat>, +done: +List<Nat>, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +k: Nat, +qq: Nat, +base: Nat, +x0: Nat, +n: Nat, +left: Nat, +lefu: Nat, +all: Nat, +a: Nat, +b: Nat, +low: U32, +n4: Nat, +gear: P.Gear(43003360, o1, gp, v, E, h), +sz: S.Sizes(k, qq, E, h), +some: T.Le(1n, E), +hx: T.Le(x0, Nat.mul(2n, k)), +near: S.Near(k, qq, Nat.add(base, x0), n, left, lefu), +oka: T.Le(a, 10n), +okb: T.Le(b, 10n),
  +dues: S.Dues(row, k, qq, base, Nat.add(Nat.add(a, b), n)), +spaced: S.Spaced(row, h), +cnt: {S.on(row, Nat.add(Nat.add(a, b), n)) == all : Nat}, +rid: P.Rides(o1, v, r, row, low)) ->
    Rolled(z, ws, vs, t, p, q, n5, P.belt1(r, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(r, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(r, low, n4), n5, done, rest))):
  match r row:
    case P.R0{} F.W0{}:
      nods(Nat.is_eq(dozed(n4), 60n), z, ws, vs, t, p, q, n5, P.belt1(P.R0{}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, low, dozed(n4), {==}, oka, okb, cnt)
    case P.R1{+x} F.W1{+e}:
      one_turn(z, ws, vs, t, p, q, n5, P.belt1(P.R1{x}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, x, low, e, gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid)
    case P.R2{+x, +y} F.W2{+e, +i}:
      two_turn(z, ws, vs, t, p, q, n5, P.belt1(P.R2{x, y}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, x, y, low, e, i, gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid)
    case P.R3{+x, +y, +m} F.W3{+e, +i, +j}:
      three_turn(z, ws, vs, t, p, q, n5, P.belt1(P.R3{x, y, m}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, a, b, x, y, m, low, e, i, j, gear, sz, some, hx, near, oka, okb, dues, spaced, cnt, rid)
    case P.R0{} F.W1{e}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R0{}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R0{}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R0{}, low, n4), n5, done, rest))), rid)
    case P.R0{} F.W2{e, i}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R0{}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R0{}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R0{}, low, n4), n5, done, rest))), rid)
    case P.R0{} F.W3{e, i, j}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R0{}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R0{}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R0{}, low, n4), n5, done, rest))), rid)
    case P.R1{x} F.W0{}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R1{x}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R1{x}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R1{x}, low, n4), n5, done, rest))), rid)
    case P.R1{x} F.W2{e, i}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R1{x}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R1{x}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R1{x}, low, n4), n5, done, rest))), rid)
    case P.R1{x} F.W3{e, i, j}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R1{x}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R1{x}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R1{x}, low, n4), n5, done, rest))), rid)
    case P.R2{x, y} F.W0{}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R2{x, y}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R2{x, y}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R2{x, y}, low, n4), n5, done, rest))), rid)
    case P.R2{x, y} F.W1{e}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R2{x, y}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R2{x, y}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R2{x, y}, low, n4), n5, done, rest))), rid)
    case P.R2{x, y} F.W3{e, i, j}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R2{x, y}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R2{x, y}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R2{x, y}, low, n4), n5, done, rest))), rid)
    case P.R3{x, y, m} F.W0{}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R3{x, y, m}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R3{x, y, m}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R3{x, y, m}, low, n4), n5, done, rest))), rid)
    case P.R3{x, y, m} F.W1{e}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R3{x, y, m}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R3{x, y, m}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R3{x, y, m}, low, n4), n5, done, rest))), rid)
    case P.R3{x, y, m} F.W2{e, i}:
      Empty.absurd(Rolled(z, ws, vs, t, p, q, n5, P.belt1(P.R3{x, y, m}, low, n4), rest, done, 43003360, o1, gp, v, E, h, k, qq, base, x0, n, left, lefu, all, G.visit(Some{P.belt1(P.R3{x, y, m}, low, n4)}, Some{G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}}, Du.parts(z, ws, vs), t, 4n, Du.work(z, a, b, p, q, P.belt1(P.R3{x, y, m}, low, n4), n5, done, rest))), rid)
