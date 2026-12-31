import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
import ./PyraIn.bend as In
import ./WeaverLoop.bend as Lo
import ./WeaverOrder.bend as Or
import ./WeaverPace.bend as Pc
import ./WeaverPairExit.bend as Ex
import ./WeaverPairOrder.bend as Od
import ./WeaverPairSteps.bend as St
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./WeaverPairDump.bend as Du
import ./WeaverPairInv.bend as Iv
import ./WeaverPairOut.bend as Ot

# Small laws for the turns of the two weavers.
# Written by explore/phase/gen_paircook.py and fill.py.

def less_right(+x: Nat, +y: Nat, +R: Nat, +S: Nat, +D: Nat, +h: T.Le(x, y), +g: T.Le(R, Nat.add(D, S))) -> T.Le(Nat.add(x, R), Nat.add(D, Nat.add(y, S))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}], [x, R, D, y, S], (h, (g, Unit{})), {==})

def in_step(+a: Nat, +q: Nat, +D: Nat, +r: Nat, +r2: Nat, +h: T.Le(r, 1n+r2)) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(r2, D)))):
  less_right(Nat.mul(a, q), Nat.mul(a, q), Nat.mul(r, D), Nat.mul(r2, D), D, A.le_refl(Nat.mul(a, q)), A.mul_le_mul_r(r, 1n+r2, D, h))

# A craft is paid: k items worth q each, for 120 steps of work.
def in_pay(+a: Nat, +a2: Nat, +k: Nat, +q: Nat, +D: Nat, +r: Nat, +r2: Nat, +h: T.Le(a, Nat.add(k, a2)), +hr: T.Le(Nat.add(119n, r), r2), +g: T.Le(Nat.mul(k, q), Nat.mul(120n, D))) ->
    T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a2, q), Nat.mul(r2, D)))):
  +x = {(%A.add_mul(k, a2, q) : T.Le(Nat.mul(a, q), _); A.mul_le_mul_r(a, Nat.add(k, a2), q, h)) : T.Le(Nat.mul(a, q), Nat.add(Nat.mul(k, q), Nat.mul(a2, q)))}
  +y = {(%A.add_mul(119n, r, D) : T.Le(_, Nat.mul(r2, D)); A.mul_le_mul_r(Nat.add(119n, r), r2, D, hr)) : T.Le(Nat.add(Nat.mul(119n, D), Nat.mul(r, D)), Nat.mul(r2, D))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.Plus{T.Times{119n, T.V{2n}}, T.V{1n}}, T.V{4n}}, T.Claim{T.V{5n}, T.Times{120n, T.V{2n}}}], [Nat.mul(a, q), Nat.mul(r, D), D, Nat.mul(a2, q), Nat.mul(r2, D), Nat.mul(k, q)], (x, (y, (g, Unit{}))), {==})

def less_lag(+lag: Nat, +D: Nat, +top: Nat, +u: Nat, +u2: Nat, +hu: T.Le(u, 1n+u2), +h: T.Le(lag, Nat.add(top, Nat.mul(u, D)))) -> T.Le(Nat.sub(lag, D), Nat.add(top, Nat.mul(u2, D))):
  +m = {A.mul_le_mul_r(u, 1n+u2, D, hu) : T.Le(Nat.mul(u, D), Nat.add(D, Nat.mul(u2, D)))}
  Su.down(lag, D, Nat.add(top, Nat.mul(u2, D)), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}], [lag, D, top, Nat.mul(u2, D), Nat.mul(u, D)], (h, (m, Unit{})), {==}))

def lag_flat(+lag: Nat, +top: Nat, +u: Nat, +D: Nat, +h: T.Le(lag, top)) -> T.Le(lag, Nat.add(top, Nat.mul(u, D))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [lag, top, Nat.mul(u, D)], (h, Unit{}), {==})

def done_more(+lag0: Nat, +lag: Nat, +D: Nat, +w: Nat, +w2: Nat, +hw: T.Le(1n+w, w2), +h: T.Le(lag0, Nat.add(lag, Nat.mul(w, D)))) -> T.Le(lag0, Nat.add(Nat.sub(lag, D), Nat.mul(w2, D))):
  +g = {A.mul_le_mul_r(1n+w, w2, D, hw) : T.Le(Nat.add(D, Nat.mul(w, D)), Nat.mul(w2, D))}
  +k = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.V{5n}, T.V{4n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{5n}}}], [lag0, Nat.sub(lag, D), Nat.mul(w2, D), lag, Nat.mul(w, D), D], (h, (g, (k, Unit{}))), {==})

# The sales: a step of work, and the end of a craft.
def sell_work(tm: M.Timing, +lagS: Nat, +r: Nat, +r2: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: T.Le(1n+r2, r), +s: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, lagS, r2, D, Nat.sub(lag, D), n, V):
  match tm:
    case M.Nominal{}:
      +g = {A.mul_le_mul_r(1n+r2, r, D, h) : T.Le(Nat.add(D, Nat.mul(r2, D)), Nat.mul(r, D))}
      +k = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{238n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.Times{238n, T.V{4n}}}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{5n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{4n}}}], [lagS, Nat.mul(r2, D), Nat.sub(lag, D), Nat.mul(n, V), D, Nat.mul(r, D), lag], (s, (g, (k, Unit{}))), {==})
    case M.Float{}:
      Unit{}

def sell_made(tm: M.Timing, +lagS: Nat, +r: Nat, +r2: Nat, +D: Nat, +lag: Nat, +n: Nat, +n2: Nat, +V: Nat, +hV: T.Le(Nat.mul(120n, D), V), +h: T.Le(r2, Nat.add(119n, r)), +hn: T.Le(1n+n, n2), +s: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, lagS, r2, D, Nat.sub(lag, D), n2, V):
  match tm:
    case M.Nominal{}:
      +g = {(%A.add_mul(119n, r, D) : T.Le(Nat.mul(r2, D), _); A.mul_le_mul_r(r2, Nat.add(119n, r), D, h)) : T.Le(Nat.mul(r2, D), Nat.add(Nat.mul(119n, D), Nat.mul(r, D)))}
      +k = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
      +m = {A.mul_le_mul_r(1n+n, n2, V, hn) : T.Le(Nat.add(V, Nat.mul(n, V)), Nat.mul(n2, V))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{238n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{358n, T.V{4n}}}, T.V{5n}}}, T.Claim{T.Plus{T.V{6n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Times{120n, T.V{4n}}, T.V{6n}}], [lagS, Nat.mul(r2, D), Nat.sub(lag, D), Nat.mul(n2, V), D, Nat.mul(n, V), V], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{358n, T.V{3n}}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{4n}, T.Times{238n, T.V{3n}}}}}, T.Claim{T.V{1n}, T.Plus{T.Times{119n, T.V{3n}}, T.V{5n}}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{3n}}}], [lagS, Nat.mul(r2, D), Nat.sub(lag, D), D, Nat.mul(n, V), Nat.mul(r, D), lag], (s, (g, (k, Unit{}))), {==}) : T.Le(Nat.add(lagS, Nat.mul(r2, D)), Nat.add(Nat.add(Nat.sub(lag, D), Nat.mul(358n, D)), Nat.mul(n, V)))}, (m, (hV, Unit{}))), {==})
    case M.Float{}:
      Unit{}

def step_down(r: Nat, +h: T.Le(1n, r)) -> T.Le(1n+A.pred(r), r):
  match r:
    case 0n:
      h
    case 1n++j:
      A.le_refl(1n+j)

def sell_step_0(tm: M.Timing, +lagS: Nat, +r0: Nat, +r1: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r0), +s: Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, n, V)) -> Iv.Sell(tm, lagS, Nat.add(A.pred(r0), r1), D, Nat.sub(lag, D), n, V):
  match tm:
    case M.Nominal{}:
      +g = {step_down(r0, h) : T.Le(1n+A.pred(r0), r0)}
      sell_work(M.Nominal{}, lagS, Nat.add(r0, r1), Nat.add(A.pred(r0), r1), D, lag, n, V, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [A.pred(r0), r1, r0], (g, Unit{}), {==}), s)
    case M.Float{}:
      Unit{}

def sell_step_1(tm: M.Timing, +lagS: Nat, +r0: Nat, +r1: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r1), +s: Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, n, V)) -> Iv.Sell(tm, lagS, Nat.add(r0, A.pred(r1)), D, Nat.sub(lag, D), n, V):
  match tm:
    case M.Nominal{}:
      +g = {step_down(r1, h) : T.Le(1n+A.pred(r1), r1)}
      sell_work(M.Nominal{}, lagS, Nat.add(r0, r1), Nat.add(r0, A.pred(r1)), D, lag, n, V, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [r0, A.pred(r1), r1], (g, Unit{}), {==}), s)
    case M.Float{}:
      Unit{}

def unspent(+a: Nat, +k: Nat, +h: T.Le(k, a)) -> T.Le(a, Nat.add(k, Nat.sub(a, k))):
  A.le_of_eq(a, Nat.add(k, Nat.sub(a, k)), Su.sub_yes(a, k, h))

def sub_small(+a: Nat, +k: Nat, +n: Nat, +h: T.Le(a, n)) -> T.Le(Nat.sub(a, k), n):
  Su.down(a, k, n, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [a, k, n], (h, Unit{}), {==}))

def did_first(+w: Nat, +p: U32, +p0: U32, +tm: M.Timing, h: Lo.Did(1n, w, p, p0, tm)) -> {w == 0n : Nat}:
  (z, e) = h
  z

def pick_1(-X: Data, -Y: Data, h: M.Both(X, Y)) -> X:
  (x, y) = h
  x

def pick_2(-X: Data, -Y: Data, h: M.Both(X, Y)) -> Y:
  (x, y) = h
  y

def able_is(+late: Bool, +t: B.Tick, +k: Nat, +a: Nat, +s: Nat, +cp: Bool, +ca: Bool, +cs: Bool, +hk: {Nat.is_lt(k, 30n) == True{} : Bool}, +ep: {Lo.power(late, t) == cp : Bool}, +ea: {Nat.is_le(10n, a) == ca : Bool}, +es: {Nat.is_le(4n, s) == cs : Bool}) ->
    {St.able(late, t, k, a, s) == ((cp && True{}) && (ca && (cs && True{}))) : Bool}:
  %Equal.sym(Bool, Nat.is_lt(k, 30n), True{}, hk) : {((Lo.power(late, t) && _) && (Nat.is_le(10n, a) && (Nat.is_le(4n, s) && (Nat.is_le(0n, k) && True{})))) == ((cp && True{}) && (ca && (cs && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, k), True{}, A.zero_le(k)) : {((Lo.power(late, t) && True{}) && (Nat.is_le(10n, a) && (Nat.is_le(4n, s) && (_ && True{})))) == ((cp && True{}) && (ca && (cs && True{}))) : Bool}
  %Equal.sym(Bool, Lo.power(late, t), cp, ep) : {((_ && True{}) && (Nat.is_le(10n, a) && (Nat.is_le(4n, s) && True{}))) == ((cp && True{}) && (ca && (cs && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_le(10n, a), ca, ea) : {((cp && True{}) && (_ && (Nat.is_le(4n, s) && True{}))) == ((cp && True{}) && (ca && (cs && True{}))) : Bool}
  %Equal.sym(Bool, Nat.is_le(4n, s), cs, es) : {((cp && True{}) && (ca && (_ && True{}))) == ((cp && True{}) && (ca && (cs && True{}))) : Bool}
  {==}

def under(+tq: Nat, +top: Nat, +D: Nat, +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top)) -> T.Le(tq, top):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{121n, T.V{2n}}}, T.V{1n}}], [tq, top, D], (ft, Unit{}), {==})

def less(+lag: Nat, +D: Nat) -> T.Le(Nat.sub(lag, D), lag):
  Su.down(lag, D, lag, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{0n}}}, [], [lag, D], Unit{}, {==}))

def few_left(+a: Nat, +h: T.Le(a, 30n)) -> T.Le(Nat.sub(a, 10n), 20n):
  Su.down(a, 10n, 20n, h)

def not_four(+K: Nat, +k: Nat, c: Bool, +e: {Nat.is_lt(k, 30n) == c : Bool}, +h: T.Le(k, K), no: T.Le(4n, K) -> Empty) -> {c == True{} : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, no(A.le_trans(4n, k, K, A.le_trans(4n, 30n, k, {==}, Lo.not_ten(k, 30n, e)), h)))

