import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./NetLand.bend as L
import ./NetSums.bend as Su
import ./Stock.bend as St
import ./Timing.bend as T

# What each visit and the next tick do to a group of NetSums.bend, on what the
# group sees only: before vs, after ws. Tested by explore/three/netsilica.py.

# ---- Numbers ----

# n items went, each may keep the belt shut for 12 visits more.
def shut_on(+s: Nat, +s1: Nat, +n: Nat, +r: Nat, +b: Nat, +hs: T.Le(s1, Nat.add(s, Nat.mul(12n, n))), +hr: T.Le(s, Nat.add(r, b))) -> T.Le(s1, Nat.add(Nat.add(r, Nat.mul(15n, n)), b)):
  T.lin(T.Claim{T.V{1n}, T.Plus{T.Plus{T.V{3n}, T.Times{15n, T.V{2n}}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.Times{12n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}], [s, s1, n, r, b], (hs, (hr, Unit{})), {==})

def sum_on(+n: Nat, +r: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +k: Nat, +f: Su.Falls(n, a, b, c, d), +h: T.Le(Nat.add(Nat.mul(40n, r), b), Nat.add(160n, Nat.add(Nat.mul(15n, k), Nat.mul(15n, d))))) ->
    T.Le(Nat.add(Nat.mul(40n, Nat.add(r, Nat.mul(15n, n))), a), Nat.add(160n, Nat.add(Nat.mul(15n, k), Nat.mul(15n, c)))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{1n}, T.Times{15n, T.V{0n}}}}, T.V{2n}}, T.Plus{T.K{160n}, T.Plus{T.Times{15n, T.V{6n}}, T.Times{15n, T.V{4n}}}}}, [T.Claim{T.Plus{T.Times{600n, T.V{0n}}, T.Plus{T.V{2n}, T.Times{15n, T.V{5n}}}}, T.Plus{T.V{3n}, T.Times{15n, T.V{4n}}}}, T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{3n}}, T.Plus{T.K{160n}, T.Plus{T.Times{15n, T.V{6n}}, T.Times{15n, T.V{5n}}}}}], [n, r, a, b, c, d, k], (f, (h, Unit{})), {==})

# From the start of a free tick.
def sum_off(+m: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +k: Nat, +f: Su.Falls(1n+m, a, b, c, d), +h: T.Le(b, Nat.add(200n, Nat.add(Nat.mul(15n, k), Nat.mul(15n, d))))) ->
    T.Le(Nat.add(Nat.mul(40n, Nat.add(14n, Nat.mul(15n, m))), a), Nat.add(160n, Nat.add(Nat.mul(15n, k), Nat.mul(15n, c)))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{14n}, T.Times{15n, T.V{0n}}}}, T.V{1n}}, T.Plus{T.K{160n}, T.Plus{T.Times{15n, T.V{5n}}, T.Times{15n, T.V{3n}}}}}, [T.Claim{T.Plus{T.Times{600n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{15n, T.V{4n}}}}, T.Plus{T.V{2n}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{2n}, T.Plus{T.K{200n}, T.Plus{T.Times{15n, T.V{5n}}, T.Times{15n, T.V{4n}}}}}], [m, a, b, c, d, k], (f, (h, Unit{})), {==})

def sum_free(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +k: Nat, +f: Su.Falls(0n, a, b, c, d), +h: T.Le(b, Nat.add(200n, Nat.add(Nat.mul(15n, k), Nat.mul(15n, d))))) -> T.Le(a, Nat.add(200n, Nat.add(Nat.mul(15n, k), Nat.mul(15n, c)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{200n}, T.Plus{T.Times{15n, T.V{4n}}, T.Times{15n, T.V{2n}}}}}, [T.Claim{T.Plus{T.Times{600n, T.K{0n}}, T.Plus{T.V{0n}, T.Times{15n, T.V{3n}}}}, T.Plus{T.V{1n}, T.Times{15n, T.V{2n}}}}, T.Claim{T.V{1n}, T.Plus{T.K{200n}, T.Plus{T.Times{15n, T.V{4n}}, T.Times{15n, T.V{3n}}}}}], [a, b, c, d, k], (f, (h, Unit{})), {==})

def phase_on(+r: Nat, +l: Nat, +u: Nat, +n: Nat, +e: {r == Nat.add(l, Nat.mul(5n, u)) : Nat}) -> {Nat.add(r, Nat.mul(15n, n)) == Nat.add(l, Nat.mul(5n, Nat.add(u, Nat.mul(3n, n)))) : Nat}:
  A.le_antisym(Nat.add(r, Nat.mul(15n, n)), Nat.add(l, Nat.mul(5n, Nat.add(u, Nat.mul(3n, n)))),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{15n, T.V{3n}}}, T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}}], [r, l, u, n], (A.le_of_eq(r, Nat.add(l, Nat.mul(5n, u)), e), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{3n}}}}}, T.Plus{T.V{0n}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}, T.V{0n}}], [r, l, u, n], (A.le_of_eq(Nat.add(l, Nat.mul(5n, u)), r, Equal.sym(Nat, r, Nat.add(l, Nat.mul(5n, u)), e)), Unit{}), {==}))

# ---- What a group sees of its unloader ----

def arm_at(+vs: +List<Su.Small>, arm: Maybe<&2, Nat>) -> Su.Small:
  match arm:
    case None{}:
      Su.Blank{}
    case Some{+a}:
      Su.at(vs, a)

def is_arm(arm: Maybe<&2, Nat>) -> Bool:
  match arm:
    case None{}:
      False{}
    case Some{a}:
      True{}

def beat_on(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, arm: Maybe<&2, Nat>, +r: Nat, +n: Nat, +ea: {arm_at(ws, arm) == arm_at(vs, arm) : Su.Small}, h: Su.Beat(vs, ph, arm, r)) -> Su.Beat(ws, ph, arm, Nat.add(r, Nat.mul(15n, n))):
  match arm:
    case None{}:
      (+u, e) = h
      (Nat.add(u, Nat.mul(3n, n)), phase_on(r, Su.later(ph), u, n, e))
    case Some{+a}:
      %Equal.sym(Su.Small, Su.at(ws, a), Su.at(vs, a), ea) : T.Le(Su.k_of(_), 1n+Nat.add(Nat.add(r, Nat.mul(15n, n)), Su.bit(Su.v_of(_))))
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{1n}, T.Times{15n, T.V{2n}}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{3n}}}}], [Su.k_of(Su.at(vs, a)), r, n, Su.bit(Su.v_of(Su.at(vs, a)))], (h, Unit{}), {==})

# ---- A smelter is visited ----

# n items went straight to the belt; ws after it.
def Baked(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +n: Nat) -> Data:
  M.Both(Su.Falls(n, Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms)), M.Both({arm_at(ws, arm) == arm_at(vs, arm) : Su.Small},
    M.Both(T.Le(Su.s_of(Su.at(ws, belt)), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, n))), {Su.v_of(Su.at(ws, belt)) == Su.v_of(Su.at(vs, belt)) : Bool})))

def baked_hold(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +n: Nat, b: Baked(vs, ws, ms, belt, arm, n), h: Su.Hold(vs, ph, ms, belt, arm)) -> Su.Hold(ws, ph, ms, belt, arm):
  (+f, (+ea, (+hs, hv))) = b
  (+r, (+hr, (+be, ho))) = h
  (Nat.add(r, Nat.mul(15n, n)), (
    (%Equal.sym(Bool, Su.v_of(Su.at(ws, belt)), Su.v_of(Su.at(vs, belt)), hv) : T.Le(Su.s_of(Su.at(ws, belt)), Nat.add(Nat.add(r, Nat.mul(15n, n)), Su.bit(_)))
      shut_on(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), n, r, Su.bit(Su.v_of(Su.at(vs, belt))), hs, hr)),
    (beat_on(vs, ws, ph, arm, r, n, ea, be), sum_on(n, r, Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), f, ho))))

def zero_of(n: Nat, +h: T.Le(n, 0n)) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      Empty.absurd({1n+m == 0n : Nat}, A.false_true(h))

def free_shut(+s: Nat, +s1: Nat, +m: Nat, +b: Nat, +z: {s == 0n : Nat}, +hs: T.Le(s1, Nat.add(s, Nat.mul(12n, 1n+m)))) -> T.Le(s1, Nat.add(Nat.add(14n, Nat.mul(15n, m)), b)):
  T.lin(T.Claim{T.V{1n}, T.Plus{T.Plus{T.K{14n}, T.Times{15n, T.V{2n}}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.Times{12n, T.Plus{T.K{1n}, T.V{2n}}}}}, T.Claim{T.V{0n}, T.K{0n}}], [s, s1, m, b], (hs, (A.le_of_eq(s, 0n, z), Unit{})), {==})

def free_same(+s: Nat, +s1: Nat, +z: {s == 0n : Nat}, +hs: T.Le(s1, Nat.add(s, 0n))) -> T.Le(s1, 0n):
  T.lin(T.Claim{T.V{1n}, T.K{0n}}, [T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Claim{T.V{0n}, T.K{0n}}], [s, s1], (hs, (A.le_of_eq(s, 0n, z), Unit{})), {==})

def baked_free(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, arm: Maybe<&2, Nat>, n: Nat, +na: St.OneOf({n == 0n : Nat}, {is_arm(arm) == False{} : Bool}),
  z: @+a:{ph == 0n : Nat} -> @+b:{Su.s_of(Su.at(vs, belt)) == 0n : Nat} -> @+c:M.Yes(Su.idle(vs, ms)) -> @+d:{n == 0n : Nat} -> @+o:{is_arm(arm) == False{} : Bool} -> M.Yes(Su.idle(ws, ms)),
  b: Baked(vs, ws, ms, belt, arm, n), h: Su.Fresh(vs, ph, ms, belt, arm)) -> Su.Flows(ws, ph, Su.Group{ms, belt, arm}):
  match arm n na:
    case None{} 0n any:
      (+f, (+ea, (+hs, hv))) = b
      (+s0, (+re, ho)) = h
      Inr{(zero_of(Su.s_of(Su.at(ws, belt)), free_same(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), s0, hs)), ((M.fst({ph == 0n : Nat}, M.Yes(Su.idle(vs, ms)), re), z(M.fst({ph == 0n : Nat}, M.Yes(Su.idle(vs, ms)), re), s0, M.snd({ph == 0n : Nat}, M.Yes(Su.idle(vs, ms)), re), {==}, {==})),
        sum_free(Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), f, ho)))}
    case None{} 1n++m any:
      (+f, (+ea, (+hs, hv))) = b
      (+s0, (+re, ho)) = h
      Inl{(Nat.add(14n, Nat.mul(15n, m)), (free_shut(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), m, Su.bit(Su.v_of(Su.at(ws, belt))), s0, hs), ((Nat.add(2n, Nat.mul(3n, m)),
          (%Equal.sym(Nat, ph, 0n, M.fst({ph == 0n : Nat}, M.Yes(Su.idle(vs, ms)), re)) : {Nat.add(14n, Nat.mul(15n, m)) == Nat.add(Su.later(_), Nat.mul(5n, Nat.add(2n, Nat.mul(3n, m)))) : Nat}
            phase_on(14n, 4n, 2n, m, {==}))),
        sum_off(m, Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), f, ho))))}
    case Some{+a} 0n any:
      (+f, (+ea, (+hs, hv))) = b
      (+s0, (+re, ho)) = h
      Inr{(zero_of(Su.s_of(Su.at(ws, belt)), free_same(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), s0, hs)), ((%Equal.sym(Su.Small, Su.at(ws, a), Su.at(vs, a), ea) : M.Both(T.Le(Su.k_of(_), 1n), M.No(Su.v_of(_)))
          re),
        sum_free(Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), f, ho)))}
    case Some{+a} 1n++m Inl{+e}:
      Empty.absurd(Su.Flows(ws, ph, Su.Group{ms, belt, Some{a}}), A.false_true(A.le_of_eq(1n+m, 0n, e)))
    case Some{+a} 1n++m Inr{+e}:
      Empty.absurd(Su.Flows(ws, ph, Su.Group{ms, belt, Some{a}}), A.true_false(e))

law bakes:
  for +vs: +List<Su.Small>
  for +ws: +List<Su.Small>
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for +n: Nat
  for +na: St.OneOf({n == 0n : Nat}, {is_arm(arm) == False{} : Bool})
  for z: @+a:{ph == 0n : Nat} -> @+b:{Su.s_of(Su.at(vs, belt)) == 0n : Nat} -> @+c:M.Yes(Su.idle(vs, ms)) -> @+d:{n == 0n : Nat} -> @+o:{is_arm(arm) == False{} : Bool} -> M.Yes(Su.idle(ws, ms))
  for +b: Baked(vs, ws, ms, belt, arm, n)
  for h: Su.Flows(vs, ph, Su.Group{ms, belt, arm})
  Su.Flows(ws, ph, Su.Group{ms, belt, arm})

def bakes(vs, ws, ph, ms, belt, arm, n, na, z, b, h):
  match h:
    case Inl{h}:
      Inl{baked_hold(vs, ws, ph, ms, belt, arm, n, b, h)}
    case Inr{h}:
      baked_free(vs, ws, ph, ms, belt, arm, n, na, z, b, h)

# ---- The belt is visited ----

def Rolled(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Data:
  M.Both({Su.owed(ws, ms) == Su.owed(vs, ms) : Nat}, M.Both({Su.lefts(ws, ms) == Su.lefts(vs, ms) : Nat}, M.Both({Su.idle(ws, ms) == Su.idle(vs, ms) : Bool}, M.Both({arm_at(ws, arm) == arm_at(vs, arm) : Su.Small},
    M.Both(T.Le(Su.s_of(Su.at(ws, belt)), A.pred(Su.s_of(Su.at(vs, belt)))), {Su.v_of(Su.at(ws, belt)) == True{} : Bool})))))

def bit_one(b: Bool) -> T.Le(Su.bit(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def pred_on(s: Nat, +r: Nat, +h: T.Le(s, 1n+r)) -> T.Le(A.pred(s), r):
  match s:
    case 0n:
      A.zero_le(r)
    case 1n+k:
      h

def rolled_shut(+s: Nat, +s1: Nat, +r: Nat, +b: Bool, +h: T.Le(s, Nat.add(r, Su.bit(b))), +p: T.Le(s1, A.pred(s))) -> T.Le(s1, Nat.add(r, 0n)):
  +q = {pred_on(s, r, T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{1n}}], [s, r, Su.bit(b)], (h, (bit_one(b), Unit{})), {==})) : T.Le(A.pred(s), r)}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [s1, r, A.pred(s)], (p, (q, Unit{})), {==})

def same_falls(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {a == b : Nat}, +f: {c == d : Nat}) -> Su.Falls(0n, a, b, c, d):
  %Equal.sym(Nat, a, b, e) : Su.Falls(0n, _, b, c, d)
  %Equal.sym(Nat, c, d, f) : Su.Falls(0n, b, b, _, d)
  A.le_refl(Nat.add(b, Nat.mul(15n, d)))

def add_zero_beat(+vs: +List<Su.Small>, +ph: Nat, +arm: Maybe<&2, Nat>, +r: Nat, +h: Su.Beat(vs, ph, arm, Nat.add(r, 0n))) -> Su.Beat(vs, ph, arm, r):
  %A.add_zero(r) : Su.Beat(vs, ph, arm, _)
  h

law rolls:
  for +vs: +List<Su.Small>
  for +ws: +List<Su.Small>
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for b: Rolled(vs, ws, ms, belt, arm)
  for h: Su.Flows(vs, ph, Su.Group{ms, belt, arm})
  Su.Flows(ws, ph, Su.Group{ms, belt, arm})

def ready_on(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, arm: Maybe<&2, Nat>, +ei: {Su.idle(ws, ms) == Su.idle(vs, ms) : Bool}, +ea: {arm_at(ws, arm) == arm_at(vs, arm) : Su.Small}, +h: Su.Ready(vs, ph, ms, arm)) -> Su.Ready(ws, ph, ms, arm):
  match arm:
    case None{}:
      %Equal.sym(Bool, Su.idle(ws, ms), Su.idle(vs, ms), ei) : M.Both({ph == 0n : Nat}, M.Yes(_))
      h
    case Some{+a}:
      %Equal.sym(Su.Small, Su.at(ws, a), Su.at(vs, a), ea) : M.Both(T.Le(Su.k_of(_), 1n), M.No(Su.v_of(_)))
      h

def s0z(+s: Nat, +e: {s == 0n : Nat}) -> {A.pred(s) == 0n : Nat}:
  %Equal.sym(Nat, s, 0n, e) : {A.pred(_) == 0n : Nat}
  {==}

def le_zero(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(a, Nat.add(b, 0n)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [a, b], (h, Unit{}), {==})

def rolls(vs, ws, ph, ms, belt, arm, b, h):
  (+eo, (+el, (+ei, (+ea, (+hs, hv))))) = b
  match h:
    case Inl{h}:
      (+r, (+hr, (+be, ho))) = h
      Inl{(Nat.add(r, 0n), ((%Equal.sym(Bool, Su.v_of(Su.at(ws, belt)), True{}, hv) : T.Le(Su.s_of(Su.at(ws, belt)), Nat.add(Nat.add(r, 0n), Su.bit(_)))
          le_zero(Su.s_of(Su.at(ws, belt)), Nat.add(r, 0n), rolled_shut(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), r, Su.v_of(Su.at(vs, belt)), hr, hs))),
        (beat_on(vs, ws, ph, arm, r, 0n, ea, be), sum_on(0n, r, Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), same_falls(Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), eo, el), ho))))}
    case Inr{h}:
      (+s0, (+re, ho)) = h
      Inr{(zero_of(Su.s_of(Su.at(ws, belt)), (%s0z(Su.s_of(Su.at(vs, belt)), s0) : T.Le(Su.s_of(Su.at(ws, belt)), _)
          hs)), (ready_on(vs, ws, ph, ms, arm, ei, ea, re), sum_free(Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), same_falls(Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), eo, el), ho)))}

# ---- The unloader is visited ----

# n: 0 or 1 items went from a smelter to the belt; how long it takes until it can move again.
def Winds(n: Nat, +k: Nat, +k1: Nat) -> Data:
  match n:
    case 0n:
      St.OneOf(T.Le(k1, 1n), T.Le(1n+k1, k))
    case o:
      T.Le(k1, 6n)

# It moved nothing: it could not yet, or the belt was shut, or there was nothing.
def Rests(n: Nat, +k: Nat, +s: Nat, +a: Nat) -> Data:
  match n:
    case 0n:
      St.OneOf(T.Le(2n, k), St.OneOf(T.Le(1n, s), T.Le(a, 160n)))
    case o:
      Unit

def Lifted(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Nat, +n: Nat) -> Data:
  M.Both(Su.Falls(n, Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms)), M.Both({Su.v_of(Su.at(ws, arm)) == True{} : Bool}, M.Both(T.Le(Su.s_of(Su.at(ws, belt)), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, n))),
    M.Both({Su.v_of(Su.at(ws, belt)) == Su.v_of(Su.at(vs, belt)) : Bool}, M.Both(Winds(n, Su.k_of(Su.at(vs, arm)), Su.k_of(Su.at(ws, arm))), Rests(n, Su.k_of(Su.at(vs, arm)), Su.s_of(Su.at(vs, belt)), Su.owed(ws, ms)))))))

def wind_go(n: Nat, +k: Nat, +k1: Nat, +r: Nat, +b: Nat, +hb: T.Le(b, 1n), +hk: T.Le(k, 1n+Nat.add(r, b)), h: Winds(n, k, k1)) -> T.Le(k1, 1n+Nat.add(Nat.add(r, Nat.mul(15n, n)), 0n)):
  match n h:
    case 0n Inl{+h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.K{1n}}], [k1, r], (h, Unit{}), {==})
    case 0n Inr{+h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{3n}}}}, T.Claim{T.V{3n}, T.K{1n}}], [k1, r, k, b], (h, (hk, (hb, Unit{}))), {==})
    case 1n++m +h:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{1n}, T.Times{15n, T.Plus{T.K{1n}, T.V{2n}}}}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.K{6n}}], [k1, r, m], (h, Unit{}), {==})

def lifted_hold(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +a: Nat, +n: Nat, b: Lifted(vs, ws, ms, belt, a, n), h: Su.Hold(vs, ph, ms, belt, Some{a})) -> Su.Hold(ws, ph, ms, belt, Some{a}):
  (+f, (+va, (+hs, (+hv, (+wi, re))))) = b
  (+r, (+hr, (+be, ho))) = h
  (Nat.add(r, Nat.mul(15n, n)), (
    (%Equal.sym(Bool, Su.v_of(Su.at(ws, belt)), Su.v_of(Su.at(vs, belt)), hv) : T.Le(Su.s_of(Su.at(ws, belt)), Nat.add(Nat.add(r, Nat.mul(15n, n)), Su.bit(_)))
      shut_on(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), n, r, Su.bit(Su.v_of(Su.at(vs, belt))), hs, hr)),
    ((%Equal.sym(Bool, Su.v_of(Su.at(ws, a)), True{}, va) : T.Le(Su.k_of(Su.at(ws, a)), 1n+Nat.add(Nat.add(r, Nat.mul(15n, n)), Su.bit(_)))
      wind_go(n, Su.k_of(Su.at(vs, a)), Su.k_of(Su.at(ws, a)), r, Su.bit(Su.v_of(Su.at(vs, a))), bit_one(Su.v_of(Su.at(vs, a))), be, wi)),
      sum_on(n, r, Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), f, ho))))

def rest_go(+k: Nat, +s: Nat, +a: Nat, +c: Nat, +hk: T.Le(k, 1n), +hs: {s == 0n : Nat}, h: Rests(0n, k, s, a)) -> T.Le(Nat.add(0n, a), Nat.add(160n, c)):
  match h:
    case Inl{+h}:
      Empty.absurd(T.Le(Nat.add(0n, a), Nat.add(160n, c)), A.false_true(A.le_trans(2n, k, 1n, h, hk)))
    case Inr{Inl{+h}}:
      Empty.absurd(T.Le(Nat.add(0n, a), Nat.add(160n, c)), A.false_true(A.le_trans(1n, s, 0n, h, A.le_of_eq(s, 0n, hs))))
    case Inr{Inr{+h}}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{160n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{160n}}], [a, c], (h, Unit{}), {==})

def wind_free(+k: Nat, +k1: Nat, +hk: T.Le(k, 1n), h: Winds(0n, k, k1)) -> T.Le(k1, 1n):
  match h:
    case Inl{h}:
      h
    case Inr{+h}:
      T.lin(T.Claim{T.V{1n}, T.K{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.Claim{T.V{0n}, T.K{1n}}], [k, k1], (h, (hk, Unit{})), {==})

def wind_far(+k: Nat, +m: Nat, +b: Nat, +h: T.Le(k, 6n)) -> T.Le(k, 1n+Nat.add(Nat.add(14n, Nat.mul(15n, m)), b)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.K{14n}, T.Times{15n, T.V{1n}}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.K{6n}}], [k, m, b], (h, Unit{}), {==})

def lifted_free(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +a: Nat, n: Nat, b: Lifted(vs, ws, ms, belt, a, n), h: Su.Fresh(vs, ph, ms, belt, Some{a})) -> Su.Hold(ws, ph, ms, belt, Some{a}):
  match n:
    case 0n:
      (+f, (+va, (+hs, (+hv, (+wi, re))))) = b
      (+s0, (+rd, ho)) = h
      +hk = {M.fst(T.Le(Su.k_of(Su.at(vs, a)), 1n), M.No(Su.v_of(Su.at(vs, a))), rd) : T.Le(Su.k_of(Su.at(vs, a)), 1n)}
      (0n, (A.le_trans(Su.s_of(Su.at(ws, belt)), 0n, Su.bit(Su.v_of(Su.at(ws, belt))), free_same(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), s0, hs), A.zero_le(Su.bit(Su.v_of(Su.at(ws, belt))))),
        ((%Equal.sym(Bool, Su.v_of(Su.at(ws, a)), True{}, va) : T.Le(Su.k_of(Su.at(ws, a)), 1n+Su.bit(_))
          wind_free(Su.k_of(Su.at(vs, a)), Su.k_of(Su.at(ws, a)), hk, wi)),
          rest_go(Su.k_of(Su.at(vs, a)), Su.s_of(Su.at(vs, belt)), Su.owed(ws, ms), Su.cap(ws, ms), hk, s0, re))))
    case 1n++m:
      (+f, (+va, (+hs, (+hv, (+wi, re))))) = b
      (+s0, (+rd, ho)) = h
      (Nat.add(14n, Nat.mul(15n, m)), (free_shut(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), m, Su.bit(Su.v_of(Su.at(ws, belt))), s0, hs),
        (wind_far(Su.k_of(Su.at(ws, a)), m, Su.bit(Su.v_of(Su.at(ws, a))), wi), sum_off(m, Su.owed(ws, ms), Su.owed(vs, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), M.len(ms), f, ho))))

law lifts:
  for +vs: +List<Su.Small>
  for +ws: +List<Su.Small>
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +a: Nat
  for +n: Nat
  for b: Lifted(vs, ws, ms, belt, a, n)
  for h: Su.Flows(vs, ph, Su.Group{ms, belt, Some{a}})
  Su.Flows(ws, ph, Su.Group{ms, belt, Some{a}})

def lifts(vs, ws, ph, ms, belt, a, n, b, h):
  match h:
    case Inl{h}:
      Inl{lifted_hold(vs, ws, ph, ms, belt, a, n, b, h)}
    case Inr{h}:
      Inl{lifted_free(vs, ws, ph, ms, belt, a, n, b, h)}

# ---- The next tick ----

# Everything was visited, but for a belt that sleeps, and is to be visited again.
def armed(+vs: +List<Su.Small>, +ws: +List<Su.Small>, arm: Maybe<&2, Nat>) -> Data:
  match arm:
    case None{}:
      Unit
    case Some{+a}:
      M.Both(M.Yes(Su.v_of(Su.at(vs, a))), M.Both(M.No(Su.v_of(Su.at(ws, a))), {Su.k_of(Su.at(ws, a)) == Su.k_of(Su.at(vs, a)) : Nat}))

def Slept(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Data:
  M.Both(T.Le(M.len(ms), 2n), M.Both({Su.owed(ws, ms) == Nat.add(Su.owed(vs, ms), Nat.mul(15n, M.len(ms))) : Nat}, M.Both({Su.lefts(ws, ms) == Su.lefts(vs, ms) : Nat}, M.Both(M.Yes(Su.idle(ws, ms)),
    M.Both(St.OneOf({Su.idle(vs, ms) == False{} : Bool}, {Su.owed(vs, ms) == 0n : Nat}), M.Both(armed(vs, ws, arm), M.Both({Su.s_of(Su.at(ws, belt)) == Su.s_of(Su.at(vs, belt)) : Nat},
      M.Both(M.No(Su.v_of(Su.at(ws, belt))), St.OneOf(M.Yes(Su.v_of(Su.at(vs, belt))), {Su.s_of(Su.at(vs, belt)) == 0n : Nat})))))))))

def by_now(+s: Nat, +r: Nat, b: Bool, +h: T.Le(s, Nat.add(r, Su.bit(b))), z: St.OneOf(M.Yes(b), {s == 0n : Nat})) -> T.Le(s, r):
  match b z:
    case True{} z:
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [s, r], (h, Unit{}), {==})
    case False{} Inl{+e}:
      Empty.absurd(T.Le(s, r), A.false_true(e))
    case False{} Inr{+e}:
      %Equal.sym(Nat, s, 0n, e) : T.Le(_, r)
      A.zero_le(r)

def night_shut(+s: Nat, +s1: Nat, +r: Nat, +b1: Bool, +h: T.Le(s, 1n+r), +e: {s1 == s : Nat}, +v: M.No(b1)) -> T.Le(s1, Nat.add(r, Su.bit(b1))):
  %Equal.sym(Bool, b1, False{}, v) : T.Le(s1, Nat.add(r, Su.bit(_)))
  %Equal.sym(Nat, s1, s, e) : T.Le(_, Nat.add(r, 1n))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [s, r], (h, Unit{}), {==})

def night_sum(+r: Nat, +a: Nat, +a1: Nat, +c: Nat, +c1: Nat, +n: Nat, +hn: T.Le(n, 2n), +ea: {a1 == Nat.add(a, Nat.mul(15n, n)) : Nat}, +ec: {c1 == c : Nat}, +h: T.Le(Nat.add(Nat.mul(40n, 1n+r), a), Nat.add(160n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, c))))) ->
    T.Le(Nat.add(Nat.mul(40n, r), a1), Nat.add(160n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, c1)))):
  %Equal.sym(Nat, a1, Nat.add(a, Nat.mul(15n, n)), ea) : T.Le(Nat.add(Nat.mul(40n, r), _), Nat.add(160n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, c1))))
  %Equal.sym(Nat, c1, c, ec) : T.Le(Nat.add(Nat.mul(40n, r), Nat.add(a, Nat.mul(15n, n))), Nat.add(160n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, _))))
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.Times{15n, T.V{2n}}}}, T.Plus{T.K{160n}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{15n, T.V{3n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.K{160n}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{15n, T.V{3n}}}}}, T.Claim{T.Times{15n, T.V{2n}}, T.K{30n}}], [r, a, n, c], (h, (A.mul_le_mul_l(15n, n, 2n, hn), Unit{})), {==})

def night_free(+a: Nat, +a1: Nat, +c: Nat, +c1: Nat, +n: Nat, +hn: T.Le(n, 2n), +ea: {a1 == Nat.add(a, Nat.mul(15n, n)) : Nat}, +ec: {c1 == c : Nat}, +h: T.Le(Nat.add(0n, a), Nat.add(160n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, c))))) ->
    T.Le(a1, Nat.add(200n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, c1)))):
  %Equal.sym(Nat, a1, Nat.add(a, Nat.mul(15n, n)), ea) : T.Le(_, Nat.add(200n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, c1))))
  %Equal.sym(Nat, c1, c, ec) : T.Le(Nat.add(a, Nat.mul(15n, n)), Nat.add(200n, Nat.add(Nat.mul(15n, n), Nat.mul(15n, _))))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{15n, T.V{1n}}}, T.Plus{T.K{200n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{160n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}}}, T.Claim{T.Times{15n, T.V{1n}}, T.K{30n}}], [a, n, c], (h, (A.mul_le_mul_l(15n, n, 2n, hn), Unit{})), {==})

# r falls by one, or a new round begins.
def Turned(+r: Nat, +ph: Nat) -> Data:
  Sigma<&2, &2, Nat, +u => {r == Nat.add(Su.later(ph), Nat.mul(5n, u)) : Nat}>

def five(+w: Nat) -> {Nat.mul(5n, 1n+w) == Nat.add(5n, Nat.mul(5n, w)) : Nat}:
  A.le_antisym(Nat.mul(5n, 1n+w), Nat.add(5n, Nat.mul(5n, w)), T.lin(T.Claim{T.Times{5n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.K{5n}, T.Times{5n, T.V{0n}}}}, [], [w], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{5n}, T.Times{5n, T.V{0n}}}, T.Times{5n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [w], Unit{}, {==}))

def turned(l: Nat, +r: Nat, u: Nat, +e: {1n+r == Nat.add(l, Nat.mul(5n, u)) : Nat}) -> Turned(r, l):
  match l u:
    case 0n 0n:
      Empty.absurd(Turned(r, 0n), A.false_true(A.le_of_eq(1n+r, 0n, e)))
    case 0n 1n++w:
      (w, A.succ_inj(r, Nat.add(4n, Nat.mul(5n, w)), Equal.trans(Nat, 1n+r, Nat.mul(5n, 1n+w), Nat.add(5n, Nat.mul(5n, w)), e, five(w))))
    case 1n++p +u:
      (u, A.succ_inj(r, Nat.add(p, Nat.mul(5n, u)), e))

def started(l: Nat, u: Nat, +e: {0n == Nat.add(l, Nat.mul(5n, u)) : Nat}) -> {l == 0n : Nat}:
  match l:
    case 0n:
      {==}
    case 1n++p:
      Empty.absurd({1n+p == 0n : Nat}, A.false_true(A.le_of_eq(1n+Nat.add(p, Nat.mul(5n, u)), 0n, Equal.sym(Nat, 0n, 1n+Nat.add(p, Nat.mul(5n, u)), e))))

def night_arm(+k: Nat, +k1: Nat, +r: Nat, +b: Bool, +b1: Bool, +ar: M.Both(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat})), +h: T.Le(k, 1n+Nat.add(1n+r, Su.bit(b)))) -> T.Le(k1, 1n+Nat.add(r, Su.bit(b1))):
  +h1 = {(%M.fst(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat}), ar) : T.Le(k, 1n+Nat.add(1n+r, Su.bit(_)))
    h) : T.Le(k, 1n+Nat.add(1n+r, 0n))}
  %Equal.sym(Bool, b1, False{}, M.fst(M.No(b1), {k1 == k : Nat}, M.snd(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat}), ar))) : T.Le(k1, 1n+Nat.add(r, Su.bit(_)))
  %Equal.sym(Nat, k1, k, M.snd(M.No(b1), {k1 == k : Nat}, M.snd(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat}), ar))) : T.Le(_, 1n+Nat.add(r, 1n))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.K{0n}}}}], [k, r], (h1, Unit{}), {==})

def night_beat(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, arm: Maybe<&2, Nat>, +r: Nat, +ar: armed(vs, ws, arm), h: Su.Beat(vs, ph, arm, 1n+r)) -> Su.Beat(ws, Su.later(ph), arm, r):
  match arm:
    case None{}:
      (+u, e) = h
      turned(Su.later(ph), r, u, e)
    case Some{+a}:
      night_arm(Su.k_of(Su.at(vs, a)), Su.k_of(Su.at(ws, a)), r, Su.v_of(Su.at(vs, a)), Su.v_of(Su.at(ws, a)), ar, h)

def ready_arm(+k: Nat, +k1: Nat, +b: Bool, +b1: Bool, +ar: M.Both(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat})), +h: T.Le(k, 1n+Nat.add(0n, Su.bit(b)))) -> M.Both(T.Le(k1, 1n), M.No(b1)):
  +h1 = {(%M.fst(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat}), ar) : T.Le(k, 1n+Nat.add(0n, Su.bit(_)))
    h) : T.Le(k, 1n)}
  ((%Equal.sym(Nat, k1, k, M.snd(M.No(b1), {k1 == k : Nat}, M.snd(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat}), ar))) : T.Le(_, 1n)
    h1), M.fst(M.No(b1), {k1 == k : Nat}, M.snd(M.Yes(b), M.Both(M.No(b1), {k1 == k : Nat}), ar)))

def night_ready(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, arm: Maybe<&2, Nat>, +ar: armed(vs, ws, arm), +id: M.Yes(Su.idle(ws, ms)), h: Su.Beat(vs, ph, arm, 0n)) -> Su.Ready(ws, Su.later(ph), ms, arm):
  match arm:
    case None{}:
      (+u, e) = h
      (started(Su.later(ph), u, e), id)
    case Some{+a}:
      ready_arm(Su.k_of(Su.at(vs, a)), Su.k_of(Su.at(ws, a)), Su.v_of(Su.at(vs, a)), Su.v_of(Su.at(ws, a)), ar, h)

def nights_hold(r: Nat, +vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, b: Slept(vs, ws, ms, belt, arm), +hr: T.Le(Su.s_of(Su.at(vs, belt)), Nat.add(r, Su.bit(Su.v_of(Su.at(vs, belt))))), +be: Su.Beat(vs, ph, arm, r),
  +ho: T.Le(Nat.add(Nat.mul(40n, r), Su.owed(vs, ms)), Nat.add(160n, Su.cap(vs, ms)))) -> Su.Flows(ws, Su.later(ph), Su.Group{ms, belt, arm}):
  match r:
    case 0n:
      (+hn, (+eo, (+el, (+id, (+oi, (+ar, (+es, (+vb, zb)))))))) = b
      Inr{(Equal.trans(Nat, Su.s_of(Su.at(ws, belt)), Su.s_of(Su.at(vs, belt)), 0n, es, zero_of(Su.s_of(Su.at(vs, belt)), by_now(Su.s_of(Su.at(vs, belt)), 0n, Su.v_of(Su.at(vs, belt)), hr, zb))),
        (night_ready(vs, ws, ph, ms, arm, ar, id, be), night_free(Su.owed(vs, ms), Su.owed(ws, ms), Su.lefts(vs, ms), Su.lefts(ws, ms), M.len(ms), hn, eo, el, ho)))}
    case 1n++q:
      (+hn, (+eo, (+el, (+id, (+oi, (+ar, (+es, (+vb, zb)))))))) = b
      Inl{(q, (night_shut(Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), q, Su.v_of(Su.at(ws, belt)), by_now(Su.s_of(Su.at(vs, belt)), 1n+q, Su.v_of(Su.at(vs, belt)), hr, zb), es, vb),
        (night_beat(vs, ws, ph, arm, q, ar, be), night_sum(q, Su.owed(vs, ms), Su.owed(ws, ms), Su.lefts(vs, ms), Su.lefts(ws, ms), M.len(ms), hn, eo, el, ho))))}

def clash(+b: Bool, +y: M.Yes(b), +e: {b == False{} : Bool}) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, b, False{}, Equal.sym(Bool, b, True{}, y), e))

def none_owed(b: Bool, +a: Nat, h: St.OneOf({b == False{} : Bool}, {a == 0n : Nat}), +y: M.Yes(b)) -> {a == 0n : Nat}:
  match h:
    case Inl{+e}:
      Empty.absurd({a == 0n : Nat}, clash(b, y, e))
    case Inr{e}:
      e

def three_sum(+a: Nat, +a1: Nat, +c: Nat, +n: Nat, +hn: T.Le(n, 2n), +ea: {a1 == Nat.add(a, Nat.mul(15n, n)) : Nat}, +z: {a == 0n : Nat}) -> T.Le(Nat.add(Nat.mul(40n, 3n), a1), Nat.add(160n, c)):
  %Equal.sym(Nat, a1, Nat.add(a, Nat.mul(15n, n)), ea) : T.Le(Nat.add(Nat.mul(40n, 3n), _), Nat.add(160n, c))
  %Equal.sym(Nat, a, 0n, z) : T.Le(Nat.add(Nat.mul(40n, 3n), Nat.add(_, Nat.mul(15n, n))), Nat.add(160n, c))
  T.lin(T.Claim{T.Plus{T.K{120n}, T.Plus{T.K{0n}, T.Times{15n, T.V{0n}}}}, T.Plus{T.K{160n}, T.V{1n}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{30n}}], [n, c], (A.mul_le_mul_l(15n, n, 2n, hn), Unit{}), {==})

def nights_free(+vs: +List<Su.Small>, +ws: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, arm: Maybe<&2, Nat>, b: Slept(vs, ws, ms, belt, arm), h: Su.Fresh(vs, ph, ms, belt, arm)) -> Su.Flows(ws, Su.later(ph), Su.Group{ms, belt, arm}):
  match arm:
    case None{}:
      (+hn, (+eo, (+el, (+id, (+oi, (+ar, (+es, (+vb, zb)))))))) = b
      (+s0, (+rd, ho)) = h
      Inl{(3n, ((%Equal.sym(Nat, Su.s_of(Su.at(ws, belt)), 0n, Equal.trans(Nat, Su.s_of(Su.at(ws, belt)), Su.s_of(Su.at(vs, belt)), 0n, es, s0)) : T.Le(_, 3n+Su.bit(Su.v_of(Su.at(ws, belt))))
          A.zero_le(3n+Su.bit(Su.v_of(Su.at(ws, belt))))), ((0n, (%Equal.sym(Nat, ph, 0n, M.fst({ph == 0n : Nat}, M.Yes(Su.idle(vs, ms)), rd)) : {3n == Nat.add(Su.later(Su.later(_)), Nat.mul(5n, 0n)) : Nat}
          {==})),
        three_sum(Su.owed(vs, ms), Su.owed(ws, ms), Su.cap(ws, ms), M.len(ms), hn, eo, none_owed(Su.idle(vs, ms), Su.owed(vs, ms), oi, M.snd({ph == 0n : Nat}, M.Yes(Su.idle(vs, ms)), rd))))))}
    case Some{+a}:
      (+hn, (+eo, (+el, (+id, (+oi, (+ar, (+es, (+vb, zb)))))))) = b
      (+s0, (+rd, ho)) = h
      Empty.absurd(Su.Flows(ws, Su.later(ph), Su.Group{ms, belt, Some{a}}), clash(Su.v_of(Su.at(vs, a)), M.fst(M.Yes(Su.v_of(Su.at(vs, a))), M.Both(M.No(Su.v_of(Su.at(ws, a))), {Su.k_of(Su.at(ws, a)) == Su.k_of(Su.at(vs, a)) : Nat}), ar), M.snd(T.Le(Su.k_of(Su.at(vs, a)), 1n), M.No(Su.v_of(Su.at(vs, a))), rd)))

law nights:
  for +vs: +List<Su.Small>
  for +ws: +List<Su.Small>
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for +b: Slept(vs, ws, ms, belt, arm)
  for h: Su.Flows(vs, ph, Su.Group{ms, belt, arm})
  Su.Flows(ws, Su.later(ph), Su.Group{ms, belt, arm})

def nights(vs, ws, ph, ms, belt, arm, b, h):
  match h:
    case Inl{h}:
      (+r, (+hr, (+be, ho))) = h
      nights_hold(r, vs, ws, ph, ms, belt, arm, b, hr, be, ho)
    case Inr{h}:
      nights_free(vs, ws, ph, ms, belt, arm, b, h)
