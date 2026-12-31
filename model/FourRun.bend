import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourBoard.bend as F
import ./FourCookA.bend as Ca
import ./FourCookC.bend as Cc
import ./FourCookD.bend as Cd
import ./FourCookE.bend as Ce
import ./FourEnds.bend as En
import ./FourFacts.bend as Ff
import ./FourLinks.bend as Lk
import ./FourOrder.bend as Fo
import ./FourRoll.bend as Ro
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The update loop of the 24-tile print: every visit keeps the facts, so they
# hold when the list is empty. The law run_over.

def known_head(+e: Ff.Env, +z: F.Z, +i: Nat, +rest: +List<Nat>, +facts: Ff.Facts(e, z, Con{i, rest})) -> M.Yes(Fo.known(i)):
  Fo.head_all(i, rest, Fo.ord_alltodo(Con{i, rest}, F.z_done(z), M.ones(F.p_seen(F.z_a(z))), M.ones(F.p_seen(F.z_c(z))), M.ones(F.p_seen(F.z_d(z))), M.ones(F.p_seen(F.z_e(z))), M.ones(F.k_seen(F.z_p(z))), M.ones(F.k_seen(F.z_q(z))), M.ones(F.k_seen(F.z_x(z))), M.ones(F.k_seen(F.z_y(z))), F.s_nap(F.z_h1(z)), F.s_nap(F.z_h2(z)), F.z_n3(z), F.z_n4(z), Ff.f_ord(e, z, Con{i, rest}, facts)))

def turn_at(+e: Ff.Env, +n: Nat, +z: F.Z, i: Nat, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, Con{i, rest}), +fuel: Ff.Fuel(1n+n, z, Con{i, rest}), +k: M.Yes(Fo.known(i))) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{i, rest}))):
  match i:
    case 0n:
      Ca.turn_a(e, n, z, rest, gear, facts, fuel)
    case 1n:
      Cc.turn_c(e, n, z, rest, gear, facts, fuel)
    case 2n:
      Cd.turn_d(e, n, z, rest, gear, facts, fuel)
    case 3n:
      Ce.turn_e(e, n, z, rest, gear, facts, fuel)
    case 4n:
      En.turn_p(e, n, z, rest, gear, facts, fuel)
    case 5n:
      En.turn_q(e, n, z, rest, gear, facts, fuel)
    case 6n:
      Empty.absurd(Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{6n, rest}))), A.false_true(k))
    case 7n:
      Empty.absurd(Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{7n, rest}))), A.false_true(k))
    case 8n:
      Ro.turn_west(e, n, z, rest, gear, facts, fuel)
    case 9n:
      Ro.turn_east(e, n, z, rest, gear, facts, fuel)
    case 10n:
      Empty.absurd(Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{10n, rest}))), A.false_true(k))
    case 11n:
      Lk.turn_x(e, n, z, rest, gear, facts, fuel)
    case 12n:
      Lk.turn_y(e, n, z, rest, gear, facts, fuel)
    case 13n:
      Ro.turn_13(e, n, z, rest, gear, facts, fuel)
    case 14n:
      Ro.turn_14(e, n, z, rest, gear, facts, fuel)
    case 15n:
      Ro.turn_15(e, n, z, rest, gear, facts, fuel)
    case 16n:
      Ro.turn_16(e, n, z, rest, gear, facts, fuel)
    case 17n++j:
      Empty.absurd(Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Con{17n+j, rest}))), A.false_true(k))

def turn_list(+e: Ff.Env, +n: Nat, +z: F.Z, todo: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, todo), +fuel: Ff.Fuel(1n+n, z, todo), +m: {Or.more(F.work_at(Ff.e_b(e), z, todo)) == True{} : Bool}) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, todo))):
  match todo:
    case Nil{}:
      Empty.absurd(Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, Nil{}))), A.false_true(m))
    case Con{+i, +rest}:
      turn_at(e, n, z, i, rest, gear, facts, fuel, known_head(e, z, i, rest, facts))

def turn_in(+e: Ff.Env, +n: Nat, +w: B.Work, h: Ff.Holds(e, 1n+n, w), +m: {Or.more(w) == True{} : Bool}) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), w)):
  (+z, h1) = h
  (+todo, h2) = h1
  (+eq, h3) = h2
  (gear, h4) = h3
  (facts, fuel) = h4
  %Equal.sym(B.Work, w, F.work_at(Ff.e_b(e), z, todo), eq) : Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), _))
  turn_list(e, n, z, todo, gear, facts, fuel, (%eq : {Or.more(_) == True{} : Bool}
    m))

# ---- The list is empty ----

def Over(+e: Ff.Env, +w: B.Work) -> Data:
  Sigma<&2, &2, F.Z, +z => M.Both({w == F.work_at(Ff.e_b(e), z, Nil{}) : B.Work}, Ff.Facts(e, z, Nil{}))>

def over_at(+e: Ff.Env, +z: F.Z, todo: +List<Nat>, +facts: Ff.Facts(e, z, todo), +m: {Or.more(F.work_at(Ff.e_b(e), z, todo)) == False{} : Bool}) -> Over(e, F.work_at(Ff.e_b(e), z, todo)):
  match todo:
    case Nil{}:
      (z, ({==}, facts))
    case Con{+i, +rest}:
      Empty.absurd(Over(e, F.work_at(Ff.e_b(e), z, Con{i, rest})), A.true_false(m))

def over_in(+e: Ff.Env, +n: Nat, +w: B.Work, h: Ff.Holds(e, n, w), +m: {Or.more(w) == False{} : Bool}) -> Over(e, w):
  (+z, h1) = h
  (+todo, h2) = h1
  (+eq, h3) = h2
  (gear, h4) = h3
  (facts, fuel) = h4
  %Equal.sym(B.Work, w, F.work_at(Ff.e_b(e), z, todo), eq) : Over(e, _)
  over_at(e, z, todo, facts, (%eq : {Or.more(_) == False{} : Bool}
    m))

def short_at(+e: Ff.Env, +z: F.Z, todo: +List<Nat>, +fuel: Ff.Fuel(0n, z, todo), +m: {Or.more(F.work_at(Ff.e_b(e), z, todo)) == True{} : Bool}) -> Empty:
  match todo:
    case Nil{}:
      A.false_true(m)
    case Con{+i, +rest}:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, T.K{0n}}], [Ff.napping(z), M.len(rest)], (fuel, Unit{}), {==}))

def short_in(+e: Ff.Env, +w: B.Work, h: Ff.Holds(e, 0n, w), +m: {Or.more(w) == True{} : Bool}, +v: B.Work) -> Over(e, v):
  (+z, h1) = h
  (+todo, h2) = h1
  (+eq, h3) = h2
  (gear, h4) = h3
  (facts, fuel) = h4
  Empty.absurd(Over(e, v), short_at(e, z, todo, fuel, (%eq : {Or.more(_) == True{} : Bool}
    m)))

def step_or(b: Bool, +f: Nat, +e: Ff.Env, +w: B.Work, +h: Ff.Holds(e, 1n+f, w), +m: {Or.more(w) == b : Bool},
  then: @+h1:Ff.Holds(e, f, Or.next(Ff.plan(e), Ff.e_k(e), w)) -> Over(e, B.run(f, Ff.plan(e), Ff.e_k(e), Or.next(Ff.plan(e), Ff.e_k(e), w)))) -> Over(e, B.run(1n+f, Ff.plan(e), Ff.e_k(e), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(1n+f, Ff.plan(e), Ff.e_k(e), w), w, Or.run_stops(f, Ff.plan(e), Ff.e_k(e), w, m)) : Over(e, _)
      over_in(e, 1n+f, w, h, m)
    case True{}:
      %Equal.sym(B.Work, B.run(1n+f, Ff.plan(e), Ff.e_k(e), w), B.run(f, Ff.plan(e), Ff.e_k(e), Or.next(Ff.plan(e), Ff.e_k(e), w)), Or.run_next(f, Ff.plan(e), Ff.e_k(e), w, m)) : Over(e, _)
      then(turn_in(e, f, w, h, m))

def end_or(b: Bool, +e: Ff.Env, +w: B.Work, +h: Ff.Holds(e, 0n, w), +m: {Or.more(w) == b : Bool}) -> Over(e, B.run(0n, Ff.plan(e), Ff.e_k(e), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(0n, Ff.plan(e), Ff.e_k(e), w), w, Or.run_dry(Ff.plan(e), Ff.e_k(e), w, m)) : Over(e, _)
      over_in(e, 0n, w, h, m)
    case True{}:
      short_in(e, w, h, m, B.run(0n, Ff.plan(e), Ff.e_k(e), w))

# From the facts after the feeds to the facts at the end of the update loop.
law run_over:
  for n: Nat
  for +e: Ff.Env
  for +w: B.Work
  for +h: Ff.Holds(e, n, w)
  Over(e, B.run(n, Ff.plan(e), Ff.e_k(e), w))

def run_over(n, e, w, h):
  match n:
    case 0n:
      end_or(Or.more(w), e, w, h, {==})
    case 1n++f:
      step_or(Or.more(w), f, e, w, h, {==}, +h1 => run_over(f, e, Or.next(Ff.plan(e), Ff.e_k(e), w), h1))
