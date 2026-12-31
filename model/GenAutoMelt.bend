import Base
import ./Arith.bend as A
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoFire.bend as Fi
import ./GenAutoOutlet.bend as Ou
import ./GenAutoPut.bend as Pu
import ./GenAutoRead.bend as Rd
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoStow.bend as Sw
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# A maker and its outlet: it never holds so much that a craft more has no room, and what is asked of the outlet. AutoMelt for any
# recipe.

# ---- Its outlet ----

def bare_zero(+qq: Ta.Of, q: Bool, +xs: +List<C.Spot>, +b: Nat, +h: Ta.Outlet(qq, xs, b, C.when(q, 0n))) -> Ta.Outlet(qq, xs, b, 0n):
  %Ou.when_none(q) : Ta.Outlet(qq, xs, b, _)
  h

def owe_zero(+qq: Ta.Of, bs: +List<Nat>, +xs: +List<C.Spot>, +o: Nat, h: Ta.Owes(qq, bs, xs, 0n, 0n)) -> Ta.Owes(qq, bs, xs, o, 0n):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (Ou.no_extra(qq, xs, b, Nat.is_eq(o, b), bare_zero(qq, Nat.is_eq(0n, b), xs, b, a)), owe_zero(qq, r, xs, o, c))

def own_zero(+qq: Ta.Of, +bs: +List<Nat>, +xs: +List<C.Spot>, +o: Nat, h: Ta.Outlets(qq, bs, xs, 0n, 0n)) -> Ta.Outlets(qq, bs, xs, o, 0n):
  (a, c) = h
  (owe_zero(qq, bs, xs, o, a), c)

def pot_go(+qq: Ta.Of, q: Bool, +b: Nat, +r: +List<Nat>, +xs: +List<C.Spot>, +o: Nat, +is0: {Nat.is_eq(b, o) == q : Bool}, +i: M.Yes(q || B.has_nat(r, o)), +a: T.Le(Ta.sum(qq, xs, Ta.Pot{b}), Ta.limit_of(qq)), next: M.Yes(B.has_nat(r, o)) -> T.Le(Ta.sum(qq, xs, Ta.Pot{o}), Ta.limit_of(qq))) -> T.Le(Ta.sum(qq, xs, Ta.Pot{o}), Ta.limit_of(qq)):
  match q:
    case True{}:
      %A.eq_of_is_eq(b, o, is0) : T.Le(Ta.sum(qq, xs, Ta.Pot{_}), Ta.limit_of(qq))
      a
    case False{}:
      next(i)

def pot_one(+p: Nat, +a: Nat, +s: Nat, +l: Nat, +h: T.Le(Nat.add(Nat.add(p, a), s), Nat.add(l, 0n))) -> T.Le(p, l):
  T.lin(T.Claim{T.V{0n}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.K{0n}}}], [p, a, s, l], (h, Unit{}), {==})

def pot_of(+qq: Ta.Of, +xs: +List<C.Spot>, +b: Nat, h: Ta.Outlet(qq, xs, b, 0n)) -> T.Le(Ta.sum(qq, xs, Ta.Pot{b}), Ta.limit_of(qq)):
  (l, z) = h
  pot_one(Ta.sum(qq, xs, Ta.Pot{b}), Ta.sum(qq, xs, Ta.Adds{b}), Nat.mul(Ta.pace_of(qq), Ta.open_in(xs, b)), Ta.limit_of(qq), l)

def owe_most(+qq: Ta.Of, bs: +List<Nat>, +xs: +List<C.Spot>, +o: Nat, h: Ta.Owes(qq, bs, xs, 0n, 0n), +i: M.Yes(B.has_nat(bs, o))) -> T.Le(Ta.sum(qq, xs, Ta.Pot{o}), Ta.limit_of(qq)):
  match bs:
    case Nil{}:
      Empty.absurd(T.Le(Ta.sum(qq, xs, Ta.Pot{o}), Ta.limit_of(qq)), M.clash(i))
    case Con{+b, +r}:
      (a, c) = h
      pot_go(qq, Nat.is_eq(b, o), b, r, xs, o, {==}, i, pot_of(qq, xs, b, bare_zero(qq, Nat.is_eq(0n, b), xs, b, a)), j => owe_most(qq, r, xs, o, c, j))

def pot_most(+qq: Ta.Of, +bs: +List<Nat>, +xs: +List<C.Spot>, +o: Nat, h: Ta.Outlets(qq, bs, xs, 0n, 0n), +i: M.Yes(B.has_nat(bs, o))) -> T.Le(Ta.sum(qq, xs, Ta.Pot{o}), Ta.limit_of(qq)):
  (a, c) = h
  owe_most(qq, bs, xs, o, a, i)

# One spot counts for no more than all.
def val_le(+qq: Ta.Of, xs: +List<C.Spot>, j: Nat, +k: Ta.Sel, +x: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) -> T.Le(Ta.val(qq, k, x), Ta.sum(qq, xs, k)):
  match xs j:
    case Nil{} +i:
      Empty.absurd(T.Le(Ta.val(qq, k, x), Ta.sum(qq, Nil{}, k)), Su.none_no(~C.Spot, x, e))
    case Con{+h, +r} 0n:
      %Su.some_is(~C.Spot, h, x, e) : T.Le(Ta.val(qq, k, _), Nat.add(Ta.val(qq, k, h), Ta.sum(qq, r, k)))
      A.le_add_r(Ta.val(qq, k, h), Ta.sum(qq, r, k))
    case Con{+h, +r} 1n++i:
      A.le_trans(Ta.val(qq, k, x), Ta.sum(qq, r, k), Nat.add(Ta.val(qq, k, h), Ta.sum(qq, r, k)), val_le(qq, r, i, k, x, e), A.le_add_l(Ta.val(qq, k, h), Ta.sum(qq, r, k)))

def when_same(+o: Nat, +n: Nat) -> {C.when(Nat.is_eq(o, o), n) == n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(o, o), True{}, A.is_eq_refl(o)) : {C.when(_, n) == n : Nat}
  {==}

# pot: 5 g (pace made + count steps). r: from so many on it has no room.
def few_num(+p: Nat, +c: Nat, +g: Nat, +made: Nat, +steps: Nat, +r: Nat, +one: T.Le(1n, p), +sm: T.Le(1n+Nat.add(p, 4n), Nat.mul(Nat.mul(5n, g), r)), +le: T.Le(r, made), +h: T.Le(Nat.mul(Nat.mul(5n, g), Nat.add(Nat.mul(p, made), Nat.mul(c, steps))), Nat.mul(p, Nat.add(p, 4n)))) -> Empty:
  +v = {Nat.mul(5n, g) : Nat}
  +a = {A.mul_le_mul_l(p, 1n+Nat.add(p, 4n), Nat.mul(v, r), sm) : T.Le(Nat.mul(p, 1n+Nat.add(p, 4n)), Nat.mul(p, Nat.mul(v, r)))}
  +b = {A.mul_le_mul_l(p, Nat.mul(v, r), Nat.mul(v, made), A.mul_le_mul_l(v, r, made, le)) : T.Le(Nat.mul(p, Nat.mul(v, r)), Nat.mul(p, Nat.mul(v, made)))}
  +e = {Equal.trans(Nat, Nat.mul(p, Nat.mul(v, made)), Nat.mul(Nat.mul(p, v), made), Nat.mul(v, Nat.mul(p, made)), Equal.sym(Nat, Nat.mul(Nat.mul(p, v), made), Nat.mul(p, Nat.mul(v, made)), A.mul_assoc(p, v, made)),
    (%A.mul_comm(v, p) : {Nat.mul(_, made) == Nat.mul(v, Nat.mul(p, made)) : Nat}
      A.mul_assoc(v, p, made))) : {Nat.mul(p, Nat.mul(v, made)) == Nat.mul(v, Nat.mul(p, made)) : Nat}}
  +d = {A.mul_le_mul_l(v, Nat.mul(p, made), Nat.add(Nat.mul(p, made), Nat.mul(c, steps)), A.le_add_r(Nat.mul(p, made), Nat.mul(c, steps))) : T.Le(Nat.mul(v, Nat.mul(p, made)), Nat.mul(v, Nat.add(Nat.mul(p, made), Nat.mul(c, steps))))}
  +x = {(%A.mul_succ(p, Nat.add(p, 4n)) : T.Le(_, Nat.mul(p, Nat.mul(v, r)))
    a) : T.Le(Nat.add(p, Nat.mul(p, Nat.add(p, 4n))), Nat.mul(p, Nat.mul(v, r)))}
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.V{5n}, T.V{1n}}],
    [p, Nat.mul(p, Nat.add(p, 4n)), Nat.mul(p, Nat.mul(v, r)), Nat.mul(p, Nat.mul(v, made)), Nat.mul(v, Nat.mul(p, made)), Nat.mul(v, Nat.add(Nat.mul(p, made), Nat.mul(c, steps)))], (one, (x, (b, (A.le_of_eq(Nat.mul(p, Nat.mul(v, made)), Nat.mul(v, Nat.mul(p, made)), e), (d, (h, Unit{})))))), {==}))

def few_go(b: Bool, +mk: G.Maker, +short: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +is0: {Nat.is_lt(Ta.made(mk, held), Nat.sub(1n+G.cap_of(mk), G.count_of(mk))) == b : Bool}, +one: T.Le(1n, C.pace(mk, short)), +sm: M.Yes(C.small(mk, short, g)), +h: T.Le(Ta.pot(mk, short, g, held, steps), C.limit(mk, short))) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      +r = {Nat.sub(1n+G.cap_of(mk), G.count_of(mk)) : Nat}
      Empty.absurd({False{} == True{} : Bool}, few_num(C.pace(mk, short), G.count_of(mk), g, Ta.made(mk, held), steps, r, one,
        A.succ_le_of_lt(Nat.add(C.pace(mk, short), 4n), Nat.mul(Nat.mul(5n, g), r), M.right(Nat.is_le(1n, g), Nat.is_lt(Nat.add(C.pace(mk, short), 4n), Nat.mul(Nat.mul(5n, g), r)), sm)), A.le_of_lt_false(Ta.made(mk, held), r, is0), h))

# It always has room for a craft more: without it there would be too much for its outlet.
law few_made:
  for +mk: G.Maker
  for +short: Nat
  for +bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +i: Nat
  for +did: Bool
  for +fresh: Bool
  for +o: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Make{fresh, did, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  for +in: M.Yes(B.has_nat(bs, o))
  for +one: T.Le(1n, C.pace(mk, short))
  for +sm: M.Yes(C.small(mk, short, g))
  for +ou: Ta.Outlets(Ta.Of{mk, short}, bs, xs, 0n, 0n)
  M.Yes(Nat.is_lt(Ta.made(mk, held), Nat.sub(1n+G.cap_of(mk), G.count_of(mk))))

def few_made(mk, short, bs, xs, i, did, fresh, o, g, held, steps, rest, get, in, one, sm, ou):
  few_go(Nat.is_lt(Ta.made(mk, held), Nat.sub(1n+G.cap_of(mk), G.count_of(mk))), mk, short, g, held, steps, {==}, one, sm,
    (%when_same(o, Ta.pot(mk, short, g, held, steps)) : T.Le(_, C.limit(mk, short))
      A.le_trans(Ta.val(Ta.Of{mk, short}, Ta.Pot{o}, C.Make{fresh, did, o, g, held, steps, rest}), Ta.sum(Ta.Of{mk, short}, xs, Ta.Pot{o}), C.limit(mk, short), val_le(Ta.Of{mk, short}, xs, i, Ta.Pot{o}, C.Make{fresh, did, o, g, held, steps, rest}, get), pot_most(Ta.Of{mk, short}, bs, xs, o, ou, in))))

# If it isn't the tick for offers, the outlet still has to wait.
def not_fire(s: Nat, +now: Nat, +fire: Bool, +hf: {fire == Nat.is_eq(B.rem5(now), 0n) : Bool}, +no: {fire == False{} : Bool}, +re: {B.rem5(Nat.add(s, now)) == 0n : Nat}) -> T.Le(1n, s):
  match s:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(B.rem5(now), 0n), False{}, (%Equal.sym(Nat, B.rem5(now), 0n, re) : {True{} == Nat.is_eq(_, 0n) : Bool}
        {==}), Equal.trans(Bool, Nat.is_eq(B.rem5(now), 0n), fire, False{}, Equal.sym(Bool, fire, Nat.is_eq(B.rem5(now), 0n), hf), no))))
    case 1n++k:
      A.le_add_r(1n, k)

def drain_rem(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, h: Sp.Fit(r, p, C.Drain{fresh, quick, side, due, s}, c, c0)) -> {B.rem5(Nat.add(s, Sp.r_now(r))) == 0n : Nat}:
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  re

def idle_found(+e: S.Hall, +v: Maybe<&2, Nat>, +w: G.Work, +o: Nat, +fire: Bool, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +no: {fire == False{} : Bool},
  fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), o, o, C.Drain{fresh, quick, side, due, s}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> T.Le(1n, s):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gl, r4) = r3
  (fit, q) = r4
  not_fire(s, Sp.r_now(S.h_r(e)), fire, hf, no, drain_rem(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit))

def idle_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +fire: Bool, +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +no: {fire == False{} : Bool}, +st: Pu.Stand(e, v, xs, w), +fresh: Bool, +due: Dr.Due, +s: Nat,
  +gx: {List.get(&2, C.Spot, xs, o) == Some{C.Drain{fresh, quick, side, due, s}} : Maybe<&2, C.Spot>}) -> T.Le(1n, Ta.open_in(xs, o)):
  %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, o), Some{C.Drain{fresh, quick, side, due, s}}, gx) : T.Le(1n, Ta.s_of(_))
  idle_found(e, v, w, o, fire, fresh, quick, side, due, s, hf, no, Fi.found(e, v, xs, w, o, C.Drain{fresh, quick, side, due, s}, gx, st))

def idle_open(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +o: Nat, +quick: Bool, +side: Bool, +fire: Bool, +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +no: {fire == False{} : Bool}, +st: Pu.Stand(e, v, xs, w), h: Sw.Drained(xs, o, quick, side)) -> T.Le(1n, Ta.open_in(xs, o)):
  (+fresh, h1) = h
  (+due, h2) = h1
  (+s, gx0) = h2
  idle_at(e, v, xs, w, o, quick, side, fire, hf, no, st, fresh, due, s, gx0)
