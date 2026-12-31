import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveCooks.bend as Co
import ./FiveFacts.bend as Ff
import ./FiveLifts.bend as Lf
import ./FiveOrder.bend as Od
import ./FiveRolls.bend as Ro
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The update loop of the print with five smelters: every visit keeps the facts
# of FiveFacts.bend and is written on the record, so both hold when the list is
# empty: the law run_over. Written by explore/three/gen/run5.py, after
# model/FourRun.bend of claude/bend2-four.

def only_of(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +todo: +List<Nat>, h: Ff.Facts(e, c, done, todo)) -> Od.Only(Ff.places(c), todo):
  (a, (b, r)) = h
  b

def known(+e: Ff.Env, +c: Ff.Core, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +h: Ff.Facts(e, c, done, Con{i, rest})) -> M.Yes(Od.listed(Ff.places(c), i)):
  M.fst(M.Yes(Od.listed(Ff.places(c), i)), Od.Only(Ff.places(c), rest), only_of(e, c, done, Con{i, rest}, h))

def turn_at(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, i: Nat, +rest: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), Con{i, rest}), +fuel: Ff.Fuel(1n+n, Ff.core(z), Con{i, rest}), +runs: Ff.Runs(e, ms, z0, z), +k: M.Yes(Od.listed(Ff.places(Ff.core(z)), i))) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{i, rest}))):
  match i:
    case 0n:
      Co.turn_a(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 1n:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{1n, rest}))), A.false_true(k))
    case 2n:
      Lf.turn_six(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 3n:
      Co.turn_r(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 4n:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{4n, rest}))), A.false_true(k))
    case 5n:
      Co.turn_h(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 6n:
      Ro.turn_c(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 7n:
      Co.turn_l(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 8n:
      Lf.turn_eight(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 9n:
      Co.turn_e(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 10n:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{10n, rest}))), A.false_true(k))
    case 11n:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{11n, rest}))), A.false_true(k))
    case 12n:
      Ro.turn_end(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 13n:
      Ro.turn_coal(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 14n:
      Ro.turn_link(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 15n:
      Ro.turn_j(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 16n:
      Ro.turn_i(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 17n:
      Ro.turn_17(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 18n:
      Ro.turn_18(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 19n:
      Ro.turn_19(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 20n:
      Ro.turn_20(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 21n:
      Ro.turn_21(e, n, z0, z, rest, ms, gear, facts, fuel, runs)
    case 22n++j:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{22n+j, rest}))), A.false_true(k))

def turn_list(+e: Ff.Env, +n: Nat, +z0: F.Z, +z: F.Z, todo: +List<Nat>, +ms: +List<Ff.Mark>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), todo), +fuel: Ff.Fuel(1n+n, Ff.core(z), todo), +runs: Ff.Runs(e, ms, z0, z), +m: {Or.more(F.work_at(Ff.e_b(e), z, todo)) == True{} : Bool}) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, todo))):
  match todo:
    case Nil{}:
      Empty.absurd(Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Nil{}))), A.false_true(m))
    case Con{+i, +rest}:
      turn_at(e, n, z0, z, i, rest, ms, gear, facts, fuel, runs, known(e, Ff.core(z), F.z_done(z), i, rest, facts))

def turn_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +w: B.Work, +gear: Ff.Gear(e), h: Ff.Holds(e, 1n+n, z0, w), +m: {Or.more(w) == True{} : Bool}) -> Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), w)):
  (+z, h1) = h
  (+todo, h2) = h1
  (+ms, h3) = h2
  (+eq, h4) = h3
  (+facts, h5) = h4
  (+fuel, runs) = h5
  %Equal.sym(B.Work, w, F.work_at(Ff.e_b(e), z, todo), eq) : Ff.Holds(e, n, z0, Or.next(Ff.plan(e), Ff.e_k(e), _))
  turn_list(e, n, z0, z, todo, ms, gear, facts, fuel, runs, (%eq : {Or.more(_) == True{} : Bool}
    m))

# ---- The list is empty ----

def Over(+e: Ff.Env, +z0: F.Z, +w: B.Work) -> Data:
  Sigma<&2, &2, F.Z, +z => Sigma<&2, &2, +List<Ff.Mark>, +ms => M.Both({w == F.work_at(Ff.e_b(e), z, Nil{}) : B.Work}, M.Both(Ff.Facts(e, Ff.core(z), F.z_done(z), Nil{}), Ff.Runs(e, ms, z0, z)))>>

def over_at(+e: Ff.Env, +z0: F.Z, +z: F.Z, todo: +List<Nat>, +ms: +List<Ff.Mark>, +facts: Ff.Facts(e, Ff.core(z), F.z_done(z), todo), +runs: Ff.Runs(e, ms, z0, z), +m: {Or.more(F.work_at(Ff.e_b(e), z, todo)) == False{} : Bool}) -> Over(e, z0, F.work_at(Ff.e_b(e), z, todo)):
  match todo:
    case Nil{}:
      (z, (ms, ({==}, (facts, runs))))
    case Con{+i, +rest}:
      Empty.absurd(Over(e, z0, F.work_at(Ff.e_b(e), z, Con{i, rest})), A.true_false(m))

def over_in(+e: Ff.Env, +n: Nat, +z0: F.Z, +w: B.Work, h: Ff.Holds(e, n, z0, w), +m: {Or.more(w) == False{} : Bool}) -> Over(e, z0, w):
  (+z, h1) = h
  (+todo, h2) = h1
  (+ms, h3) = h2
  (+eq, h4) = h3
  (+facts, h5) = h4
  (+fuel, runs) = h5
  %Equal.sym(B.Work, w, F.work_at(Ff.e_b(e), z, todo), eq) : Over(e, z0, _)
  over_at(e, z0, z, todo, ms, facts, runs, (%eq : {Or.more(_) == False{} : Bool}
    m))

def short_at(+e: Ff.Env, +z: F.Z, todo: +List<Nat>, +fuel: Ff.Fuel(0n, Ff.core(z), todo), +m: {Or.more(F.work_at(Ff.e_b(e), z, todo)) == True{} : Bool}) -> Empty:
  match todo:
    case Nil{}:
      A.false_true(m)
    case Con{+i, +rest}:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, T.K{0n}}], [Ff.napping(Ff.core(z)), M.len(rest)], (fuel, Unit{}), {==}))

def short_in(+e: Ff.Env, +z0: F.Z, +w: B.Work, h: Ff.Holds(e, 0n, z0, w), +m: {Or.more(w) == True{} : Bool}, +v: B.Work) -> Over(e, z0, v):
  (+z, h1) = h
  (+todo, h2) = h1
  (+ms, h3) = h2
  (+eq, h4) = h3
  (+facts, h5) = h4
  (+fuel, runs) = h5
  Empty.absurd(Over(e, z0, v), short_at(e, z, todo, fuel, (%eq : {Or.more(_) == True{} : Bool}
    m)))

def step_or(b: Bool, +f: Nat, +e: Ff.Env, +z0: F.Z, +w: B.Work, +gear: Ff.Gear(e), +h: Ff.Holds(e, 1n+f, z0, w), +m: {Or.more(w) == b : Bool},
  then: @+h1:Ff.Holds(e, f, z0, Or.next(Ff.plan(e), Ff.e_k(e), w)) -> Over(e, z0, B.run(f, Ff.plan(e), Ff.e_k(e), Or.next(Ff.plan(e), Ff.e_k(e), w)))) -> Over(e, z0, B.run(1n+f, Ff.plan(e), Ff.e_k(e), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(1n+f, Ff.plan(e), Ff.e_k(e), w), w, Or.run_stops(f, Ff.plan(e), Ff.e_k(e), w, m)) : Over(e, z0, _)
      over_in(e, 1n+f, z0, w, h, m)
    case True{}:
      %Equal.sym(B.Work, B.run(1n+f, Ff.plan(e), Ff.e_k(e), w), B.run(f, Ff.plan(e), Ff.e_k(e), Or.next(Ff.plan(e), Ff.e_k(e), w)), Or.run_next(f, Ff.plan(e), Ff.e_k(e), w, m)) : Over(e, z0, _)
      then(turn_in(e, f, z0, w, gear, h, m))

def end_or(b: Bool, +e: Ff.Env, +z0: F.Z, +w: B.Work, +h: Ff.Holds(e, 0n, z0, w), +m: {Or.more(w) == b : Bool}) -> Over(e, z0, B.run(0n, Ff.plan(e), Ff.e_k(e), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(0n, Ff.plan(e), Ff.e_k(e), w), w, Or.run_dry(Ff.plan(e), Ff.e_k(e), w, m)) : Over(e, z0, _)
      over_in(e, 0n, z0, w, h, m)
    case True{}:
      short_in(e, z0, w, h, m, B.run(0n, Ff.plan(e), Ff.e_k(e), w))

# From the facts after the feeds to the facts at the end of the update loop,
# with the record of all visits.
law run_over:
  for n: Nat
  for +e: Ff.Env
  for +z0: F.Z
  for +w: B.Work
  for +gear: Ff.Gear(e)
  for +h: Ff.Holds(e, n, z0, w)
  Over(e, z0, B.run(n, Ff.plan(e), Ff.e_k(e), w))

def run_over(n, e, z0, w, gear, h):
  match n:
    case 0n:
      end_or(Or.more(w), e, z0, w, h, {==})
    case 1n++f:
      step_or(Or.more(w), f, e, z0, w, gear, h, {==}, +h1 => run_over(f, e, z0, Or.next(Ff.plan(e), Ff.e_k(e), w), gear, h1))
