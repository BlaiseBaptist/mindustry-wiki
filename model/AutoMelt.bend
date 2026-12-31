import Base
import ./Arith.bend as A
import ./AutoBooks.bend as Bk
import ./AutoCount.bend as Co
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoFlow.bend as Fw
import ./AutoOpen.bend as Op
import ./AutoOutlet.bend as Ou
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSell.bend as Sl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoStow.bend as Sw
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# The whole update of a smelter, from the list before it to the list after it.

# ---- Its outlet ----

def bare_zero(q: Bool, +xs: +List<Sp.Spot>, +b: Nat, +h: Ta.Outlet(xs, b, Ta.when(q, 0n))) -> Ta.Outlet(xs, b, 0n):
  %Ou.when_none(q) : Ta.Outlet(xs, b, _)
  h

def owe_zero(bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, h: Ta.Owes(bs, xs, 0n, 0n)) -> Ta.Owes(bs, xs, o, 0n):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (Ou.no_extra(xs, b, Nat.is_eq(o, b), bare_zero(Nat.is_eq(0n, b), xs, b, a)), owe_zero(r, xs, o, c))

def own_zero(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, h: Ta.Outlets(bs, xs, 0n, 0n)) -> Ta.Outlets(bs, xs, o, 0n):
  (a, c) = h
  (owe_zero(bs, xs, o, a), c)

def pot_go(q: Bool, +b: Nat, +r: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, +is0: {Nat.is_eq(b, o) == q : Bool}, +i: M.Yes(q || B.has_nat(r, o)), +a: T.Le(Ta.sum(xs, Ta.Pot{b}), 1760n), next: M.Yes(B.has_nat(r, o)) -> T.Le(Ta.sum(xs, Ta.Pot{o}), 1760n)) -> T.Le(Ta.sum(xs, Ta.Pot{o}), 1760n):
  match q:
    case True{}:
      %A.eq_of_is_eq(b, o, is0) : T.Le(Ta.sum(xs, Ta.Pot{_}), 1760n)
      a
    case False{}:
      next(i)

def pot_one(+p: Nat, +a: Nat, +s: Nat, +h: T.Le(Nat.add(Nat.add(p, a), s), Nat.add(1760n, 0n))) -> T.Le(p, 1760n):
  T.lin(T.Claim{T.V{0n}, T.K{1760n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1760n}, T.K{0n}}}], [p, a, s], (h, Unit{}), {==})

def pot_of(+xs: +List<Sp.Spot>, +b: Nat, h: Ta.Outlet(xs, b, 0n)) -> T.Le(Ta.sum(xs, Ta.Pot{b}), 1760n):
  (l, z) = h
  pot_one(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b}), Nat.mul(40n, Ta.open_in(xs, b)), l)

def owe_most(bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, h: Ta.Owes(bs, xs, 0n, 0n), +i: M.Yes(B.has_nat(bs, o))) -> T.Le(Ta.sum(xs, Ta.Pot{o}), 1760n):
  match bs:
    case Nil{}:
      Empty.absurd(T.Le(Ta.sum(xs, Ta.Pot{o}), 1760n), M.clash(i))
    case Con{+b, +r}:
      (a, c) = h
      pot_go(Nat.is_eq(b, o), b, r, xs, o, {==}, i, pot_of(xs, b, bare_zero(Nat.is_eq(0n, b), xs, b, a)), j => owe_most(r, xs, o, c, j))

def pot_most(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, h: Ta.Outlets(bs, xs, 0n, 0n), +i: M.Yes(B.has_nat(bs, o))) -> T.Le(Ta.sum(xs, Ta.Pot{o}), 1760n):
  (a, c) = h
  owe_most(bs, xs, o, a, i)

# One spot counts for no more than all.
def val_le(xs: +List<Sp.Spot>, j: Nat, +k: Ta.Sel, +x: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) -> T.Le(Ta.val(k, x), Ta.sum(xs, k)):
  match xs j:
    case Nil{} +i:
      Empty.absurd(T.Le(Ta.val(k, x), Ta.sum(Nil{}, k)), Su.none_no(~Sp.Spot, x, e))
    case Con{+h, +r} 0n:
      %Su.some_is(~Sp.Spot, h, x, e) : T.Le(Ta.val(k, _), Nat.add(Ta.val(k, h), Ta.sum(r, k)))
      A.le_add_r(Ta.val(k, h), Ta.sum(r, k))
    case Con{+h, +r} 1n++i:
      A.le_trans(Ta.val(k, x), Ta.sum(r, k), Nat.add(Ta.val(k, h), Ta.sum(r, k)), val_le(r, i, k, x, e), A.le_add_l(Ta.val(k, h), Ta.sum(r, k)))

def when_same(+o: Nat, +n: Nat) -> {Ta.when(Nat.is_eq(o, o), n) == n : Nat}:
  %Equal.sym(Bool, Nat.is_eq(o, o), True{}, A.is_eq_refl(o)) : {Ta.when(_, n) == n : Nat}
  {==}

def few_go(b: Bool, +g: Nat, +made: Nat, +steps: Nat, +is0: {Nat.is_lt(made, 10n) == b : Bool}, +gs: T.Le(1n, g), +h: T.Le(Ta.pot(g, made, steps), 1760n)) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      +a = {A.mul_le_mul_l(40n, 10n, made, A.le_of_lt_false(made, 10n, is0)) : T.Le(400n, Nat.mul(40n, made))}
      +c = {A.le_trans(400n, Nat.mul(40n, made), Nat.add(Nat.mul(40n, made), steps), a, A.le_add_r(Nat.mul(40n, made), steps)) : T.Le(400n, Nat.add(Nat.mul(40n, made), steps))}
      +d = {A.le_trans(2000n, Nat.mul(5n, Nat.add(Nat.mul(40n, made), steps)), Ta.pot(g, made, steps), A.mul_le_mul_l(5n, 400n, Nat.add(Nat.mul(40n, made), steps), c), A.mul_le_mul_r(5n, Nat.mul(5n, g), Nat.add(Nat.mul(40n, made), steps), A.mul_le_mul_l(5n, 1n, g, gs))) : T.Le(2000n, Ta.pot(g, made, steps))}
      Empty.absurd({False{} == True{} : Bool}, A.false_true(A.le_trans(2000n, Ta.pot(g, made, steps), 1760n, d, h)))

# It never holds ten: ten would be too much for its outlet.
law few_made:
  for +bs: +List<Nat>
  for +xs: +List<Sp.Spot>
  for +i: Nat
  for +did: Bool
  for +fresh: Bool
  for +o: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}
  for +in: M.Yes(B.has_nat(bs, o))
  for +gs: T.Le(1n, g)
  for +ou: Ta.Outlets(bs, xs, 0n, 0n)
  M.Yes(Nat.is_lt(made, 10n))

def few_made(bs, xs, i, did, fresh, o, g, coal, sand, made, steps, rest, get, in, gs, ou):
  few_go(Nat.is_lt(made, 10n), g, made, steps, {==}, gs,
    (%when_same(o, Ta.pot(g, made, steps)) : T.Le(_, 1760n)
      A.le_trans(Ta.val(Ta.Pot{o}, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}), Ta.sum(xs, Ta.Pot{o}), 1760n, val_le(xs, i, Ta.Pot{o}, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}, get), pot_most(bs, xs, o, ou, in))))

# If it isn't the tick for offers, the outlet still has to wait.
def not_fire(s: Nat, +now: Nat, +fire: Bool, +hf: {fire == Nat.is_eq(B.rem5(now), 0n) : Bool}, +no: {fire == False{} : Bool}, +re: {B.rem5(Nat.add(s, now)) == 0n : Nat}) -> T.Le(1n, s):
  match s:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(B.rem5(now), 0n), False{}, (%Equal.sym(Nat, B.rem5(now), 0n, re) : {True{} == Nat.is_eq(_, 0n) : Bool}
        {==}), Equal.trans(Bool, Nat.is_eq(B.rem5(now), 0n), fire, False{}, Equal.sym(Bool, fire, Nat.is_eq(B.rem5(now), 0n), hf), no))))
    case 1n++k:
      A.le_add_r(1n, k)

def drain_rem(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, h: Sp.Fit(r, p, Sp.Drain{fresh, quick, side, due, s}, c, c0)) -> {B.rem5(Nat.add(s, Sp.r_now(r))) == 0n : Nat}:
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  re

def idle_found(+e: S.Hall, +v: Maybe<&2, Nat>, +w: B.Work, +o: Nat, +fire: Bool, +fresh: Bool, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +no: {fire == False{} : Bool},
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), o, o, Sp.Drain{fresh, quick, side, due, s}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> T.Le(1n, s):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gl, r4) = r3
  (fit, q) = r4
  not_fire(s, Sp.r_now(S.h_r(e)), fire, hf, no, drain_rem(S.h_r(e), p, c, c0, fresh, quick, side, due, s, fit))

def idle_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +fire: Bool, +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +no: {fire == False{} : Bool}, +st: Pu.Stand(e, v, xs, w), +fresh: Bool, +due: Dr.Due, +s: Nat,
  +gx: {List.get(&2, Sp.Spot, xs, o) == Some{Sp.Drain{fresh, quick, side, due, s}} : Maybe<&2, Sp.Spot>}) -> T.Le(1n, Ta.open_in(xs, o)):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, xs, o), Some{Sp.Drain{fresh, quick, side, due, s}}, gx) : T.Le(1n, Ta.s_of(_))
  idle_found(e, v, w, o, fire, fresh, quick, side, due, s, hf, no, Fi.found(e, v, xs, w, o, Sp.Drain{fresh, quick, side, due, s}, gx, st))

def idle_open(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +o: Nat, +quick: Bool, +side: Bool, +fire: Bool, +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +no: {fire == False{} : Bool}, +st: Pu.Stand(e, v, xs, w), h: Sw.Drained(xs, o, quick, side)) -> T.Le(1n, Ta.open_in(xs, o)):
  (+fresh, h1) = h
  (+due, h2) = h1
  (+s, gx0) = h2
  idle_at(e, v, xs, w, o, quick, side, fire, hf, no, st, fresh, due, s, gx0)
