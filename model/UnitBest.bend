import Base
import ../Inventory.bend as I
import ../Objective.bend as O
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T
import ./UnitFair.bend as F
import ./UnitKeeps.bend as H
import ./UnitLane.bend as K
import ./UnitLaw.bend as L
import ./UnitMachine.bend as U

# One factory for one tier 1 unit: the 4x3 print with a conveyor for each item
# and a power node keeps up with every request one factory can meet, and no legal
# print has a better score, fewer copies at that score, or a lower cost then.
# For the dagger, crawler, flare, mono, risso and retusa. The nova takes three
# items: for it only the limits of 12 tiles and the cost are proved.

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}

# ---- It keeps up ----

# What the proof needs of a unit's numbers.
def fits(ns: +List<L.Need>, +time: Nat) -> Bool:
  match ns:
    case Nil{}:
      True{}
    case Con{L.Need{i, +a, m}, r}:
      ((Nat.is_le(4n, a) && Nat.is_le(Nat.add(a, a), m)) && Nat.is_le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time)))) && fits(r, time)

def rate_sum(+x: Nat, +y: Nat, +d: Nat, +h: Le(x, Nat.mul(7n, y)), +g: Le(y, d)) -> Le(x, Nat.mul(7n, d)):
  T.lin(T.Claim{T.V{0n}, T.Times{7n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{7n, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}], [x, d, y], (h, (g, (g, (g, (g, (g, (g, (g, Unit{})))))))), {==})

def come0(+q: Nat, +d: Nat, +da: Nat, +g: Nat, +h: Le(Nat.mul(4n, d), da)) -> Le(Nat.add(0n, Nat.mul(4n, d)), Nat.add(Nat.add(q, da), g)):
  T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{4n, T.V{0n}}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}], [d, q, da, g], (h, Unit{}), {==})

def serve0(+q: Nat, +d: Nat, +da: Nat, +h: Le(Nat.mul(4n, d), da)) -> Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, 0n), 0n), 0n), Nat.mul(14n, d)), Nat.add(Nat.mul(7n, q), Nat.mul(7n, da))):
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{7n, T.K{0n}}, T.K{0n}}, T.K{0n}}, T.Times{14n, T.V{0n}}}, T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}], [d, q, da], (h, (h, (h, (h, (h, (h, (h, Unit{}))))))), {==})

def lane_rate(+rn: Nat, +p: Nat, +time: Nat, +a: Nat, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p), +q: Le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time)))) ->
    Le(Nat.mul(101n, Nat.mul(rn, a)), Nat.mul(7n, 1n+p)):
  +x = {(%H.times_m(rn, 101n, a) : Le(_, Nat.mul(rn, Nat.mul(7n, Nat.add(18n, time))));
      A.mul_le_mul_l(rn, Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time)), q)) : Le(Nat.mul(101n, Nat.mul(rn, a)), Nat.mul(rn, Nat.mul(7n, Nat.add(18n, time))))}
  +y = {(%H.times_m(rn, 7n, Nat.add(18n, time)) : Le(Nat.mul(101n, Nat.mul(rn, a)), _); x) : Le(Nat.mul(101n, Nat.mul(rn, a)), Nat.mul(7n, Nat.mul(rn, Nat.add(18n, time))))}
  rate_sum(Nat.mul(101n, Nat.mul(rn, a)), Nat.mul(rn, Nat.add(18n, time)), 1n+p, y, reach)

# An empty print owes nothing.
def lane0(+rn: Nat, +p: Nat, +time: Nat, +e: +List<Bool>, +a: Nat, +m: Nat, +g: Nat, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p),
  +ok: M.Yes((Nat.is_le(4n, a) && Nat.is_le(Nat.add(a, a), m)) && Nat.is_le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time))))) ->
    H.Rest(rn, p, 0n, 0n, g, U.Lane{e, a, m, U.Side{0n, U.B0{}}, 0n}):
  +ab = {M.left(Nat.is_le(4n, a) && Nat.is_le(Nat.add(a, a), m), Nat.is_le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time))), ok) : M.Yes(Nat.is_le(4n, a) && Nat.is_le(Nat.add(a, a), m))}
  +q = {M.right(Nat.is_le(4n, a) && Nat.is_le(Nat.add(a, a), m), Nat.is_le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time))), ok) : Le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time)))}
  +four = {M.left(Nat.is_le(4n, a), Nat.is_le(Nat.add(a, a), m), ab) : Le(4n, a)}
  +two = {M.right(Nat.is_le(4n, a), Nat.is_le(Nat.add(a, a), m), ab) : Le(Nat.add(a, a), m)}
  +d4 = {(%A.mul_comm(1n+p, 4n) : Le(_, Nat.mul(1n+p, a)); A.mul_le_mul_l(1n+p, 4n, a, four)) : Le(Nat.mul(4n, 1n+p), Nat.mul(1n+p, a))}
  ((lane_rate(rn, p, time, a, reach, q), (four, two)),
    (%Equal.sym(Nat, Nat.mul(Nat.mul(rn, a), 0n), 0n, A.mul_zero(Nat.mul(rn, a))) : K.Safe(Nat.mul(rn, a), 1n+p, a, _, g, Nat.add(Nat.mul(a, 0n), Nat.add(0n, 0n)), 0n, U.B0{})
     (Unit{}, ({==}, (come0(Nat.mul(1n+p, Nat.add(Nat.add(Nat.mul(a, 0n), Nat.add(0n, 0n)), 0n)), 1n+p, Nat.mul(1n+p, a), g, d4),
       (%Equal.sym(Nat, Nat.mul(Nat.mul(rn, a), 0n), 0n, A.mul_zero(Nat.mul(rn, a))) :
          Le(Nat.add(Nat.add(Nat.add(Nat.mul(7n, 0n), _), 0n), Nat.mul(14n, 1n+p)), Nat.add(Nat.mul(7n, Nat.mul(1n+p, Nat.add(Nat.mul(a, 0n), Nat.add(0n, 0n)))), Nat.mul(7n, Nat.mul(1n+p, a))))
        serve0(Nat.mul(1n+p, Nat.add(Nat.mul(a, 0n), Nat.add(0n, 0n))), 1n+p, Nat.mul(1n+p, a), d4)))))))

def lanes0(ns: +List<L.Need>, +es: +List<+List<Bool>>, +gl: +List<Nat>, +rn: Nat, +p: Nat, +time: Nat, +reach: Le(Nat.mul(rn, Nat.add(18n, time)), 1n+p), +ok: M.Yes(fits(ns, time))) ->
    H.Rests(L.lanes(ns, es), gl, rn, p, 0n, 0n):
  match ns:
    case Nil{}:
      Unit{}
    case Con{L.Need{i, +a, +m}, +r}:
      (lane0(rn, p, time, L.first(es), a, m, H.hd(gl), reach,
          M.left((Nat.is_le(4n, a) && Nat.is_le(Nat.add(a, a), m)) && Nat.is_le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time))), fits(r, time), ok)),
        lanes0(r, L.others(es), H.tl(gl), rn, p, time, reach,
          M.right((Nat.is_le(4n, a) && Nat.is_le(Nat.add(a, a), m)) && Nat.is_le(Nat.mul(101n, a), Nat.mul(7n, Nat.add(18n, time))), fits(r, time), ok)))

# From more than enough at each inlet to just enough.
def less(ns: +List<L.Need>, +es: +List<+List<Bool>>, +gs: +List<R.Rate>, +i: Nat, +rn: Nat, +p: Nat, +ok: M.Yes(L.enough(ns, gs, R.Rate{rn, p}))) ->
    R.Le(S.nth_rate(F.rates(L.lanes(ns, es), rn, p), i), S.nth_rate(gs, i)):
  match ns gs i:
    case Nil{} _ _:
      A.zero_le(Nat.mul(R.num(S.nth_rate(gs, i)), 1n))
    case Con{n, r} Nil{} _:
      Empty.absurd(R.Le(S.nth_rate(F.rates(L.lanes(n <> r, es), rn, p), i), S.nth_rate(Nil{}, i)), A.false_true(ok))
    case Con{L.Need{j, +a, m}, +r} Con{+g, +rest} 0n:
      %A.mul_comm(a, rn) : R.Le(R.Rate{_, p}, g)
      M.left(R.is_le(R.scale(a, R.Rate{rn, p}), g), L.enough(r, rest, R.Rate{rn, p}), ok)
    case Con{L.Need{j, +a, m}, +r} Con{+g, +rest} 1n+k:
      less(r, L.others(es), rest, k, rn, p, M.right(R.is_le(R.scale(a, R.Rate{rn, p}), g), L.enough(r, rest, R.Rate{rn, p}), ok))

def slow0(+rn: Nat, +p: Nat) -> H.Slow(rn, p, 0n, 0n, 0n):
  %Equal.sym(Nat, Nat.mul(rn, 0n), 0n, A.mul_zero(rn)) : Le(_, Nat.add(Nat.add(Nat.add(Nat.mul(1n+p, 0n), Nat.mul(rn, 0n)), Nat.mul(2n, 1n+p)), rn))
  A.zero_le(Nat.add(Nat.add(Nat.add(Nat.mul(1n+p, 0n), Nat.mul(rn, 0n)), Nat.mul(2n, 1n+p)), rn))

def first_rests(+u: L.Unit1, +es: +List<+List<Bool>>, +rn: Nat, +p: Nat, +reach: Le(Nat.mul(rn, Nat.add(18n, L.time(u))), 1n+p), +ok: M.Yes(fits(L.needs(u), L.time(u))),
  +some: Le(1n, L.time(u))) -> H.Rests(L.lanes(L.needs(u), es), Nil{}, rn, p, 0n, H.finished(L.time(u), 0n, 0n)):
  %Equal.sym(Bool, Nat.is_le(L.time(u), 0n), False{}, H.not_yet(L.time(u), some)) : H.Rests(L.lanes(L.needs(u), es), Nil{}, rn, p, 0n, Nat.add(M.ones(_), 0n))
  lanes0(L.needs(u), es, Nil{}, rn, p, L.time(u), reach, ok)

def counted(+w: +List<S.Haul>, +rn: Nat, +p: Nat, +time: Nat, +x: U.Print, +h: H.Lag(rn, p, Nat.add(S.ticks(w), 0n), Nat.add(U.left(w, time, x), 0n))) ->
    I.covers(Nat.mul(rn, S.ticks(w)), Nat.add(Nat.mul(1n+p, U.left(w, time, x)), Nat.add(Nat.mul(3n, 1n+p), rn))):
  +h2 = {(%A.add_zero(S.ticks(w)) : H.Lag(rn, p, _, Nat.add(U.left(w, time, x), 0n)); h) : H.Lag(rn, p, S.ticks(w), Nat.add(U.left(w, time, x), 0n))}
  +h3 = {(%A.add_zero(U.left(w, time, x)) : H.Lag(rn, p, S.ticks(w), _); h2) : H.Lag(rn, p, S.ticks(w), U.left(w, time, x))}
  A.covers_of_le(Nat.mul(rn, S.ticks(w)), Nat.add(Nat.mul(1n+p, U.left(w, time, x)), Nat.add(Nat.mul(3n, 1n+p), rn)),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{3n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}, T.V{3n}}}], [Nat.mul(rn, S.ticks(w)), Nat.mul(1n+p, U.left(w, time, x)), 1n+p, rn], (h3, Unit{}), {==}))

# Any unit whose numbers fit, any request up to one unit in its time and 18 ticks.
law keeps_up:
  for +u: L.Unit1
  for +rn: Nat
  for +p: Nat
  for +reach: M.Yes(Nat.is_le(Nat.mul(rn, Nat.add(18n, L.time(u))), 1n+p))
  for +ok: M.Yes(fits(L.needs(u), L.time(u)))
  for +some: M.Yes(Nat.is_le(1n, L.time(u)))
  L.keeps(u, R.Rate{rn, p})

def keeps_up(u, rn, p, reach, ok, some):
  +es => +gs => +en => (Nat.add(Nat.mul(3n, 1n+p), rn), +w => fair =>
    counted(w, rn, p, L.time(u), L.start(u, es),
      H.behind(w, rn, p, L.time(u), 0n, 0n, Nil{}, L.start(u, es), reach, some,
        (T.lin(T.Claim{T.K{1n}, T.Plus{T.K{18n}, T.V{0n}}}, [], [L.time(u)], Unit{}, {==}), (slow0(rn, p), first_rests(u, es, rn, p, reach, ok, some))),
        F.fair_fed(w, L.start(u, es), rn, p, L.time(u),
          +i => S.enough_less(S.nth_rate(gs, i), S.nth_rate(F.rates(L.lanes(L.needs(u), es), rn, p), i), less(L.needs(u), es, gs, i, rn, p, en), U.seen(w, i, L.time(u), L.start(u, es)), fair(i))))))

# ---- Nothing is smaller ----

def either(a: Bool, b: Bool, e: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{e}

def twelve(+a: Nat, +b: Nat, +w: Nat, +h: Nat, +x: Le(a, w), +y: Le(b, h), +e: M.Yes(Nat.is_le(12n, Nat.mul(a, b)))) -> Le(12n, Nat.mul(w, h)):
  A.le_trans(12n, Nat.mul(a, b), Nat.mul(w, h), e, A.mul_le_mul(a, w, b, h, x, y))

# A block of n tiles beside the factory's three needs a fourth.
def fourth(+x: Nat, +u: Nat, +n: Nat, +w: Nat, +one: Le(1n, n), +a: Le(Nat.add(x, 3n), w), +b: Le(Nat.add(u, n), w), o: Le(Nat.add(x, 3n), u) | Le(Nat.add(u, n), x)) -> Le(4n, w):
  match o:
    case Inl{+c}:
      T.lin(T.Claim{T.K{4n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.K{3n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{3n}}], [w, x, u, n], (c, (b, (one, Unit{}))), {==})
    case Inr{+c}:
      T.lin(T.Claim{T.K{4n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.K{3n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{2n}}], [w, u, n, x], (c, (a, (one, Unit{}))), {==})

def third(+x: Nat, +w: Nat, +a: Le(Nat.add(x, 3n), w)) -> Le(3n, w):
  T.lin(T.Claim{T.K{3n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.K{3n}}, T.V{0n}}], [w, x], (a, Unit{}), {==})

def two_blocks(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +n: Nat, +w: Nat, +h: Nat, +one: Le(1n, n), +a: M.Yes(Nat.is_le(Nat.add(x, 3n), w) && Nat.is_le(Nat.add(y, 3n), h)),
  +b: M.Yes(Nat.is_le(Nat.add(u, n), w) && Nat.is_le(Nat.add(v, n), h)), o: M.Yes(L.beside(x, 3n, u, n)) | M.Yes(L.beside(y, 3n, v, n))) -> Le(12n, Nat.mul(w, h)):
  match o:
    case Inl{c}:
      twelve(4n, 3n, w, h, fourth(x, u, n, w, one, M.left(Nat.is_le(Nat.add(x, 3n), w), Nat.is_le(Nat.add(y, 3n), h), a), M.left(Nat.is_le(Nat.add(u, n), w), Nat.is_le(Nat.add(v, n), h), b),
          either(Nat.is_le(Nat.add(x, 3n), u), Nat.is_le(Nat.add(u, n), x), c)),
        third(y, h, M.right(Nat.is_le(Nat.add(x, 3n), w), Nat.is_le(Nat.add(y, 3n), h), a)), {==})
    case Inr{c}:
      twelve(3n, 4n, w, h, third(x, w, M.left(Nat.is_le(Nat.add(x, 3n), w), Nat.is_le(Nat.add(y, 3n), h), a)),
        fourth(y, v, n, h, one, M.right(Nat.is_le(Nat.add(x, 3n), w), Nat.is_le(Nat.add(y, 3n), h), a), M.right(Nat.is_le(Nat.add(u, n), w), Nat.is_le(Nat.add(v, n), h), b),
          either(Nat.is_le(Nat.add(y, 3n), v), Nat.is_le(Nat.add(v, n), y), c)), {==})

# A factory and a node in the box.
def pair(+u: L.Unit1, p: L.Part, q: L.Part, +w: Nat, +h: Nat, +f: M.Yes(L.is_factory(u, p)), +n: M.Yes(L.is_node(q)), +a: M.Yes(L.inside(w, h, p)), +b: M.Yes(L.inside(w, h, q)),
  +s: M.Yes(L.apart(p, q))) -> Le(12n, Nat.mul(w, h)):
  match p q:
    case L.Part{L.Factory{v, r}, +x, +y} L.Part{L.Node{}, +c, +d}:
      two_blocks(x, y, c, d, 1n, w, h, {==}, a, b, either(L.beside(x, 3n, c, 1n), L.beside(y, 3n, d, 1n), s))
    case L.Part{L.Factory{v, r}, +x, +y} L.Part{L.LargeNode{}, +c, +d}:
      two_blocks(x, y, c, d, 2n, w, h, {==}, a, b, either(L.beside(x, 3n, c, 2n), L.beside(y, 3n, d, 2n), s))
    case L.Part{L.Factory{v, r}, +x, +y} L.Part{L.Factory{v2, r2}, c, d}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(n))
    case L.Part{L.Factory{v, r}, +x, +y} L.Part{L.Conveyor{r2, i, fr}, c, d}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(n))
    case L.Part{L.Factory{v, r}, +x, +y} L.Part{L.Inlet{m, k, i, fr}, c, d}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(n))
    case L.Part{L.Factory{v, r}, +x, +y} L.Part{L.Extra{m, k}, c, d}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(n))
    case L.Part{L.Node{}, x, y} _:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(f))
    case L.Part{L.LargeNode{}, x, y} _:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(f))
    case L.Part{L.Conveyor{r2, i, fr}, x, y} _:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(f))
    case L.Part{L.Inlet{m, k, i, fr}, x, y} _:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(f))
    case L.Part{L.Extra{m, k}, x, y} _:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(f))

def swap_or(a: Bool, b: Bool, +e: M.Yes(a || b)) -> M.Yes(b || a):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      e

def both_or(a: Bool, b: Bool, +c: Bool, +d: Bool, e: M.Yes(a || b), x: M.Yes(a) -> M.Yes(c), y: M.Yes(b) -> M.Yes(d)) -> M.Yes(c || d):
  match a:
    case True{}:
      %Equal.sym(Bool, c, True{}, x({==})) : M.Yes(_ || d)
      {==}
    case False{}:
      swap_or(d, c, (%Equal.sym(Bool, d, True{}, y(e)) : M.Yes(_ || c); {==}))

def apart_sym(p: L.Part, q: L.Part, +s: M.Yes(L.apart(p, q))) -> M.Yes(L.apart(q, p)):
  match p q:
    case L.Part{+b, +x, +y} L.Part{+c, +u, +v}:
      both_or(L.beside(x, L.size(b), u, L.size(c)), L.beside(y, L.size(b), v, L.size(c)), L.beside(u, L.size(c), x, L.size(b)), L.beside(v, L.size(c), y, L.size(b)), s,
        e => swap_or(Nat.is_le(Nat.add(x, L.size(b)), u), Nat.is_le(Nat.add(u, L.size(c)), x), e),
        e => swap_or(Nat.is_le(Nat.add(y, L.size(b)), v), Nat.is_le(Nat.add(v, L.size(c)), y), e))

def in_box(+p: L.Part, +r: +List<L.Part>, +w: Nat, +h: Nat, +e: M.Yes(L.placed(p <> r, w, h))) -> M.Yes(L.inside(w, h, p)):
  M.left(L.inside(w, h, p), L.sound(w, h, p), M.left(L.inside(w, h, p) && L.sound(w, h, p), L.placed(r, w, h), e))

def in_rest(+p: L.Part, +r: +List<L.Part>, +w: Nat, +h: Nat, +e: M.Yes(L.placed(p <> r, w, h))) -> M.Yes(L.placed(r, w, h)):
  M.right(L.inside(w, h, p) && L.sound(w, h, p), L.placed(r, w, h), e)

# p is the factory, the node is among ps.
def with_factory_at(+u: L.Unit1, +p: L.Part, +q: L.Part, +w: Nat, +h: Nat, +f: M.Yes(L.is_factory(u, p)), +a: M.Yes(L.inside(w, h, p)), +b: M.Yes(L.inside(w, h, q)), +s: M.Yes(L.apart(p, q)),
  o: M.Yes(L.is_node(q)) | Le(12n, Nat.mul(w, h))) -> Le(12n, Nat.mul(w, h)):
  match o:
    case Inl{+n}:
      pair(u, p, q, w, h, f, n, a, b, s)
    case Inr{d}:
      d

def later(-P: Data, -G: Data, -Q: Data, o: P | Q, go: Q -> G) -> P | G:
  match o:
    case Inl{p}:
      Inl{p}
    case Inr{q}:
      Inr{go(q)}

def with_factory(ps: +List<L.Part>, +u: L.Unit1, +p: L.Part, +w: Nat, +h: Nat, +f: M.Yes(L.is_factory(u, p)), +a: M.Yes(L.inside(w, h, p)), +pl: M.Yes(L.placed(ps, w, h)),
  +s: M.Yes(L.apart_all(p, ps)), +n: M.Yes(L.some_node(ps))) -> Le(12n, Nat.mul(w, h)):
  match ps:
    case Nil{}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(n))
    case Con{+q, +r}:
      with_factory_at(u, p, q, w, h, f, a, in_box(q, r, w, h, pl), M.left(L.apart(p, q), L.apart_all(p, r), s),
        later(M.Yes(L.is_node(q)), Le(12n, Nat.mul(w, h)), M.Yes(L.some_node(r)), either(L.is_node(q), L.some_node(r), n),
          +e => with_factory(r, u, p, w, h, f, a, in_rest(q, r, w, h, pl), M.right(L.apart(p, q), L.apart_all(p, r), s), e)))

# p is the node, the factory is among ps.
def with_node_at(+u: L.Unit1, +p: L.Part, +q: L.Part, +w: Nat, +h: Nat, +n: M.Yes(L.is_node(p)), +a: M.Yes(L.inside(w, h, p)), +b: M.Yes(L.inside(w, h, q)), +s: M.Yes(L.apart(p, q)),
  o: M.Yes(L.is_factory(u, q)) | Le(12n, Nat.mul(w, h))) -> Le(12n, Nat.mul(w, h)):
  match o:
    case Inl{+f}:
      pair(u, q, p, w, h, f, n, b, a, apart_sym(p, q, s))
    case Inr{d}:
      d

def with_node(ps: +List<L.Part>, +u: L.Unit1, +p: L.Part, +w: Nat, +h: Nat, +n: M.Yes(L.is_node(p)), +a: M.Yes(L.inside(w, h, p)), +pl: M.Yes(L.placed(ps, w, h)),
  +s: M.Yes(L.apart_all(p, ps)), +f: M.Yes(L.some_factory(ps, u))) -> Le(12n, Nat.mul(w, h)):
  match ps:
    case Nil{}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(f))
    case Con{+q, +r}:
      with_node_at(u, p, q, w, h, n, a, in_box(q, r, w, h, pl), M.left(L.apart(p, q), L.apart_all(p, r), s),
        later(M.Yes(L.is_factory(u, q)), Le(12n, Nat.mul(w, h)), M.Yes(L.some_factory(r, u)), either(L.is_factory(u, q), L.some_factory(r, u), f),
          +e => with_node(r, u, p, w, h, n, a, in_rest(q, r, w, h, pl), M.right(L.apart(p, q), L.apart_all(p, r), s), e)))

def not_both(+u: L.Unit1, p: L.Part, +f: M.Yes(L.is_factory(u, p)), +n: M.Yes(L.is_node(p))) -> Empty:
  match p:
    case L.Part{L.Factory{v, r}, x, y}:
      A.false_true(n)
    case L.Part{L.Node{}, x, y}:
      A.false_true(f)
    case L.Part{L.LargeNode{}, x, y}:
      A.false_true(f)
    case L.Part{L.Conveyor{r, i, fr}, x, y}:
      A.false_true(f)
    case L.Part{L.Inlet{m, k, i, fr}, x, y}:
      A.false_true(f)
    case L.Part{L.Extra{m, k}, x, y}:
      A.false_true(f)

def first_of(+u: L.Unit1, +p: L.Part, +r: +List<L.Part>, +w: Nat, +h: Nat, +pl: M.Yes(L.placed(p <> r, w, h)), +dj: M.Yes(L.disjoint(p <> r)),
  a: M.Yes(L.is_factory(u, p)) | M.Yes(L.some_factory(r, u)), b: M.Yes(L.is_node(p)) | M.Yes(L.some_node(r)),
  go: M.Yes(L.some_factory(r, u)) -> M.Yes(L.some_node(r)) -> Le(12n, Nat.mul(w, h))) -> Le(12n, Nat.mul(w, h)):
  match a b:
    case Inl{+f} Inl{+n}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), not_both(u, p, f, n))
    case Inl{+f} Inr{+n}:
      with_factory(r, u, p, w, h, f, in_box(p, r, w, h, pl), in_rest(p, r, w, h, pl), M.left(L.apart_all(p, r), L.disjoint(r), dj), n)
    case Inr{+f} Inl{+n}:
      with_node(r, u, p, w, h, n, in_box(p, r, w, h, pl), in_rest(p, r, w, h, pl), M.left(L.apart_all(p, r), L.disjoint(r), dj), f)
    case Inr{+f} Inr{+n}:
      go(f, n)

def big(ps: +List<L.Part>, +u: L.Unit1, +w: Nat, +h: Nat, +pl: M.Yes(L.placed(ps, w, h)), +dj: M.Yes(L.disjoint(ps)), +f: M.Yes(L.some_factory(ps, u)), +n: M.Yes(L.some_node(ps))) ->
    Le(12n, Nat.mul(w, h)):
  match ps:
    case Nil{}:
      Empty.absurd(Le(12n, Nat.mul(w, h)), A.false_true(f))
    case Con{+p, +r}:
      first_of(u, p, r, w, h, pl, dj, either(L.is_factory(u, p), L.some_factory(r, u), f), either(L.is_node(p), L.some_node(r), n),
        +f2 => +n2 => big(r, u, w, h, in_rest(p, r, w, h, pl), M.right(L.apart_all(p, r), L.disjoint(r), dj), f2, n2))

# Every legal print of every tier 1 unit covers 12 tiles or more.
law twelve_tiles:
  for +u: L.Unit1
  for +e: L.Design
  for +ok: M.Yes(L.legal(u, e))
  Le(12n, L.area(e))

def twelve_tiles(u, e, ok):
  match e:
    case L.Design{+w, +h, +ps}:
      +a = {M.left(L.placed(ps, w, h) && L.disjoint(ps), (L.some_factory(ps, u) && L.some_node(ps)) && L.fed(L.needs(u), ps), ok) : M.Yes(L.placed(ps, w, h) && L.disjoint(ps))}
      +b = {M.left(L.some_factory(ps, u) && L.some_node(ps), L.fed(L.needs(u), ps), M.right(L.placed(ps, w, h) && L.disjoint(ps), (L.some_factory(ps, u) && L.some_node(ps)) && L.fed(L.needs(u), ps), ok)) :
        M.Yes(L.some_factory(ps, u) && L.some_node(ps))}
      big(ps, u, w, h, M.left(L.placed(ps, w, h), L.disjoint(ps), a), M.right(L.placed(ps, w, h), L.disjoint(ps), a),
        M.left(L.some_factory(ps, u), L.some_node(ps), b), M.right(L.some_factory(ps, u), L.some_node(ps), b))

# ---- Nothing is cheaper ----

def worth(b: Bool, c: Nat) -> Nat:
  match b:
    case True{}:
      c
    case False{}:
      0n

def worth_or(a: Bool, +b: Bool, +c: Nat) -> Le(worth(a || b, c), Nat.add(worth(a, c), worth(b, c))):
  match a:
    case True{}:
      A.le_add_r(c, worth(b, c))
    case False{}:
      A.le_refl(worth(b, c))

# How many of the needs come in through ps.
def met(ns: +List<L.Need>, +ps: +List<L.Part>) -> Nat:
  match ns:
    case Nil{}:
      0n
    case Con{L.Need{i, a, m}, r}:
      Nat.add(worth(L.some_inlet(ps, i), 1n), met(r, ps))

def matches(ns: +List<L.Need>, +j: L.Stuff) -> Nat:
  match ns:
    case Nil{}:
      0n
    case Con{L.Need{i, a, m}, r}:
      Nat.add(worth(L.same(i, j), 1n), matches(r, j))

def tally(+u: L.Unit1, +ns: +List<L.Need>, +ps: +List<L.Part>) -> Nat:
  Nat.add(Nat.add(worth(L.some_factory(ps, u), L.factory_cost(u)), worth(L.some_node(ps), 8n)), met(ns, ps))

# A block that brings no item changes no need.
def met_factory(ns: +List<L.Need>, +v: L.Unit1, +e: Game.Rot, +x: Nat, +y: Nat, +r: +List<L.Part>) -> {met(ns, L.Part{L.Factory{v, e}, x, y} <> r) == met(ns, r) : Nat}:
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{+i, a, m}, +more}:
      Equal.cong(Nat, Nat, z => Nat.add(worth(L.some_inlet(r, i), 1n), z), met(more, L.Part{L.Factory{v, e}, x, y} <> r), met(more, r), met_factory(more, v, e, x, y, r))

def met_node(ns: +List<L.Need>, +x: Nat, +y: Nat, +r: +List<L.Part>) -> {met(ns, L.Part{L.Node{}, x, y} <> r) == met(ns, r) : Nat}:
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{+i, a, m}, +more}:
      Equal.cong(Nat, Nat, z => Nat.add(worth(L.some_inlet(r, i), 1n), z), met(more, L.Part{L.Node{}, x, y} <> r), met(more, r), met_node(more, x, y, r))

def met_large(ns: +List<L.Need>, +x: Nat, +y: Nat, +r: +List<L.Part>) -> {met(ns, L.Part{L.LargeNode{}, x, y} <> r) == met(ns, r) : Nat}:
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{+i, a, m}, +more}:
      Equal.cong(Nat, Nat, z => Nat.add(worth(L.some_inlet(r, i), 1n), z), met(more, L.Part{L.LargeNode{}, x, y} <> r), met(more, r), met_large(more, x, y, r))

def met_extra(ns: +List<L.Need>, +n: Nat, +c: Nat, +x: Nat, +y: Nat, +r: +List<L.Part>) -> {met(ns, L.Part{L.Extra{n, c}, x, y} <> r) == met(ns, r) : Nat}:
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{+i, a, m}, +more}:
      Equal.cong(Nat, Nat, z => Nat.add(worth(L.some_inlet(r, i), 1n), z), met(more, L.Part{L.Extra{n, c}, x, y} <> r), met(more, r), met_extra(more, n, c, x, y, r))

def one_more(+t: Nat, +a: Nat, +b: Nat, +t2: Nat, +c: Nat, +d: Nat, +h: Le(t, Nat.add(a, b)), +g: Le(t2, Nat.add(c, d))) -> Le(Nat.add(t, t2), Nat.add(Nat.add(a, c), Nat.add(b, d))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{5n}}}], [t, t2, a, c, b, d], (h, (g, Unit{})), {==})

def met_one(ns: +List<L.Need>, +rot: Game.Rot, +j: L.Stuff, +f: Game.Rot, +x: Nat, +y: Nat, +r: +List<L.Part>) ->
    Le(met(ns, L.Part{L.Conveyor{rot, j, f}, x, y} <> r), Nat.add(matches(ns, j), met(ns, r))):
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{+i, a, m}, +more}:
      one_more(worth(L.same(i, j) || L.some_inlet(r, i), 1n), worth(L.same(i, j), 1n), worth(L.some_inlet(r, i), 1n), met(more, L.Part{L.Conveyor{rot, j, f}, x, y} <> r), matches(more, j), met(more, r),
        worth_or(L.same(i, j), L.some_inlet(r, i), 1n), met_one(more, rot, j, f, x, y, r))

def met_other(ns: +List<L.Need>, +n: Nat, +k: Nat, +j: L.Stuff, +f: Game.Rot, +x: Nat, +y: Nat, +r: +List<L.Part>) ->
    Le(met(ns, L.Part{L.Inlet{n, k, j, f}, x, y} <> r), Nat.add(matches(ns, j), met(ns, r))):
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{+i, a, m}, +more}:
      one_more(worth(L.same(i, j) || L.some_inlet(r, i), 1n), worth(L.same(i, j), 1n), worth(L.some_inlet(r, i), 1n), met(more, L.Part{L.Inlet{n, k, j, f}, x, y} <> r), matches(more, j), met(more, r),
        worth_or(L.same(i, j), L.some_inlet(r, i), 1n), met_other(more, n, k, j, f, x, y, r))

# No unit takes an item twice.
def at_most_one(u: L.Unit1, j: L.Stuff) -> Le(matches(L.needs(u), j), 1n):
  match u j:
    case L.Dagger{} L.Silicon{}:
      {==}
    case L.Dagger{} L.Lead{}:
      {==}
    case L.Dagger{} L.Coal{}:
      {==}
    case L.Dagger{} L.Titanium{}:
      {==}
    case L.Dagger{} L.Metaglass{}:
      {==}
    case L.Crawler{} L.Silicon{}:
      {==}
    case L.Crawler{} L.Lead{}:
      {==}
    case L.Crawler{} L.Coal{}:
      {==}
    case L.Crawler{} L.Titanium{}:
      {==}
    case L.Crawler{} L.Metaglass{}:
      {==}
    case L.Nova{} L.Silicon{}:
      {==}
    case L.Nova{} L.Lead{}:
      {==}
    case L.Nova{} L.Coal{}:
      {==}
    case L.Nova{} L.Titanium{}:
      {==}
    case L.Nova{} L.Metaglass{}:
      {==}
    case L.Flare{} L.Silicon{}:
      {==}
    case L.Flare{} L.Lead{}:
      {==}
    case L.Flare{} L.Coal{}:
      {==}
    case L.Flare{} L.Titanium{}:
      {==}
    case L.Flare{} L.Metaglass{}:
      {==}
    case L.Mono{} L.Silicon{}:
      {==}
    case L.Mono{} L.Lead{}:
      {==}
    case L.Mono{} L.Coal{}:
      {==}
    case L.Mono{} L.Titanium{}:
      {==}
    case L.Mono{} L.Metaglass{}:
      {==}
    case L.Risso{} L.Silicon{}:
      {==}
    case L.Risso{} L.Lead{}:
      {==}
    case L.Risso{} L.Coal{}:
      {==}
    case L.Risso{} L.Titanium{}:
      {==}
    case L.Risso{} L.Metaglass{}:
      {==}
    case L.Retusa{} L.Silicon{}:
      {==}
    case L.Retusa{} L.Lead{}:
      {==}
    case L.Retusa{} L.Coal{}:
      {==}
    case L.Retusa{} L.Titanium{}:
      {==}
    case L.Retusa{} L.Metaglass{}:
      {==}

# A factory for the unit costs what the unit's factory costs.
def own_cost(u: L.Unit1, v: L.Unit1) -> Le(worth(L.same_unit(u, v), L.factory_cost(u)), L.factory_cost(v)):
  match u v:
    case L.Dagger{} L.Dagger{}:
      {==}
    case L.Dagger{} L.Crawler{}:
      {==}
    case L.Dagger{} L.Nova{}:
      {==}
    case L.Dagger{} L.Flare{}:
      {==}
    case L.Dagger{} L.Mono{}:
      {==}
    case L.Dagger{} L.Risso{}:
      {==}
    case L.Dagger{} L.Retusa{}:
      {==}
    case L.Crawler{} L.Dagger{}:
      {==}
    case L.Crawler{} L.Crawler{}:
      {==}
    case L.Crawler{} L.Nova{}:
      {==}
    case L.Crawler{} L.Flare{}:
      {==}
    case L.Crawler{} L.Mono{}:
      {==}
    case L.Crawler{} L.Risso{}:
      {==}
    case L.Crawler{} L.Retusa{}:
      {==}
    case L.Nova{} L.Dagger{}:
      {==}
    case L.Nova{} L.Crawler{}:
      {==}
    case L.Nova{} L.Nova{}:
      {==}
    case L.Nova{} L.Flare{}:
      {==}
    case L.Nova{} L.Mono{}:
      {==}
    case L.Nova{} L.Risso{}:
      {==}
    case L.Nova{} L.Retusa{}:
      {==}
    case L.Flare{} L.Dagger{}:
      {==}
    case L.Flare{} L.Crawler{}:
      {==}
    case L.Flare{} L.Nova{}:
      {==}
    case L.Flare{} L.Flare{}:
      {==}
    case L.Flare{} L.Mono{}:
      {==}
    case L.Flare{} L.Risso{}:
      {==}
    case L.Flare{} L.Retusa{}:
      {==}
    case L.Mono{} L.Dagger{}:
      {==}
    case L.Mono{} L.Crawler{}:
      {==}
    case L.Mono{} L.Nova{}:
      {==}
    case L.Mono{} L.Flare{}:
      {==}
    case L.Mono{} L.Mono{}:
      {==}
    case L.Mono{} L.Risso{}:
      {==}
    case L.Mono{} L.Retusa{}:
      {==}
    case L.Risso{} L.Dagger{}:
      {==}
    case L.Risso{} L.Crawler{}:
      {==}
    case L.Risso{} L.Nova{}:
      {==}
    case L.Risso{} L.Flare{}:
      {==}
    case L.Risso{} L.Mono{}:
      {==}
    case L.Risso{} L.Risso{}:
      {==}
    case L.Risso{} L.Retusa{}:
      {==}
    case L.Retusa{} L.Dagger{}:
      {==}
    case L.Retusa{} L.Crawler{}:
      {==}
    case L.Retusa{} L.Nova{}:
      {==}
    case L.Retusa{} L.Flare{}:
      {==}
    case L.Retusa{} L.Mono{}:
      {==}
    case L.Retusa{} L.Risso{}:
      {==}
    case L.Retusa{} L.Retusa{}:
      {==}

def costs_factory(+f2: Nat, +f: Nat, +f1: Nat, +n: Nat, +k: Nat, +c: Nat, +all: Nat, +a: Le(f2, Nat.add(f1, f)), +b: Le(f1, c), +h: Le(Nat.add(Nat.add(f, n), k), all)) -> Le(Nat.add(Nat.add(f2, n), k), Nat.add(c, all)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{6n}, T.V{1n}}, T.V{2n}}, T.V{4n}}], [f2, n, k, c, all, f1, f], (a, (b, (h, Unit{}))), {==})

def costs_node(b: Bool, +f: Nat, +k: Nat, +c: Nat, +all: Nat, +e: Le(8n, c), +h: Le(Nat.add(Nat.add(f, worth(b, 8n)), k), all)) -> Le(Nat.add(Nat.add(f, 8n), k), Nat.add(c, all)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{8n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.K{8n}, T.V{2n}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{1n}}, T.V{3n}}], [f, k, c, all, worth(b, 8n)], (e, (h, Unit{})), {==})

def costs_inlet(+f: Nat, +n: Nat, +k2: Nat, +k: Nat, +m: Nat, +c: Nat, +all: Nat, +a: Le(k2, Nat.add(m, k)), +b: Le(m, 1n), +e: Le(1n, c), +h: Le(Nat.add(Nat.add(f, n), k), all)) -> Le(Nat.add(Nat.add(f, n), k2), Nat.add(c, all)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{2n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{6n}}, T.V{4n}}], [f, n, k2, c, all, m, k], (a, (b, (e, (h, Unit{})))), {==})

def costs_extra(+t: Nat, +c: Nat, +all: Nat, +h: Le(t, all)) -> Le(t, Nat.add(c, all)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [t, c, all], (h, Unit{}), {==})

def cheap_none(ns: +List<L.Need>) -> Le(Nat.add(0n, met(ns, Nil{})), 0n):
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{i, a, m}, r}:
      cheap_none(r)

# An inlet block costs something.
def priced(+n: Nat, +k: Nat, +j: L.Stuff, +f: Game.Rot, +x: Nat, +y: Nat, +r: +List<L.Part>, +w: Nat, +h: Nat, +pl: M.Yes(L.placed(L.Part{L.Inlet{n, k, j, f}, x, y} <> r, w, h))) -> Le(1n, k):
  M.right(Nat.is_le(1n, n), Nat.is_le(1n, k), M.left(Nat.is_le(1n, n) && Nat.is_le(1n, k), L.at_edge(f, w, h, x, y, n),
    M.right(L.inside(w, h, L.Part{L.Inlet{n, k, j, f}, x, y}), L.sound(w, h, L.Part{L.Inlet{n, k, j, f}, x, y}),
      M.left(L.inside(w, h, L.Part{L.Inlet{n, k, j, f}, x, y}) && L.sound(w, h, L.Part{L.Inlet{n, k, j, f}, x, y}), L.placed(r, w, h), pl))))

def cheap(ps: +List<L.Part>, +u: L.Unit1, +w: Nat, +h: Nat, +pl: M.Yes(L.placed(ps, w, h))) -> Le(tally(u, L.needs(u), ps), L.costs(ps)):
  match ps:
    case Nil{}:
      cheap_none(L.needs(u))
    case Con{L.Part{L.Factory{+v, +e}, +x, +y}, +r}:
      %Equal.sym(Nat, met(L.needs(u), L.Part{L.Factory{v, e}, x, y} <> r), met(L.needs(u), r), met_factory(L.needs(u), v, e, x, y, r)) :
        Le(Nat.add(Nat.add(worth(L.same_unit(u, v) || L.some_factory(r, u), L.factory_cost(u)), worth(L.some_node(r), 8n)), _), Nat.add(L.factory_cost(v), L.costs(r)))
      costs_factory(worth(L.same_unit(u, v) || L.some_factory(r, u), L.factory_cost(u)), worth(L.some_factory(r, u), L.factory_cost(u)), worth(L.same_unit(u, v), L.factory_cost(u)),
        worth(L.some_node(r), 8n), met(L.needs(u), r), L.factory_cost(v), L.costs(r), worth_or(L.same_unit(u, v), L.some_factory(r, u), L.factory_cost(u)), own_cost(u, v),
        cheap(r, u, w, h, in_rest(L.Part{L.Factory{v, e}, x, y}, r, w, h, pl)))
    case Con{L.Part{L.Node{}, +x, +y}, +r}:
      %Equal.sym(Nat, met(L.needs(u), L.Part{L.Node{}, x, y} <> r), met(L.needs(u), r), met_node(L.needs(u), x, y, r)) :
        Le(Nat.add(Nat.add(worth(L.some_factory(r, u), L.factory_cost(u)), 8n), _), Nat.add(8n, L.costs(r)))
      costs_node(L.some_node(r), worth(L.some_factory(r, u), L.factory_cost(u)), met(L.needs(u), r), 8n, L.costs(r), {==}, cheap(r, u, w, h, in_rest(L.Part{L.Node{}, x, y}, r, w, h, pl)))
    case Con{L.Part{L.LargeNode{}, +x, +y}, +r}:
      %Equal.sym(Nat, met(L.needs(u), L.Part{L.LargeNode{}, x, y} <> r), met(L.needs(u), r), met_large(L.needs(u), x, y, r)) :
        Le(Nat.add(Nat.add(worth(L.some_factory(r, u), L.factory_cost(u)), 8n), _), Nat.add(18n, L.costs(r)))
      costs_node(L.some_node(r), worth(L.some_factory(r, u), L.factory_cost(u)), met(L.needs(u), r), 18n, L.costs(r), {==}, cheap(r, u, w, h, in_rest(L.Part{L.LargeNode{}, x, y}, r, w, h, pl)))
    case Con{L.Part{L.Conveyor{+rot, +j, +f}, +x, +y}, +r}:
      costs_inlet(worth(L.some_factory(r, u), L.factory_cost(u)), worth(L.some_node(r), 8n), met(L.needs(u), L.Part{L.Conveyor{rot, j, f}, x, y} <> r), met(L.needs(u), r), matches(L.needs(u), j), 1n, L.costs(r),
        met_one(L.needs(u), rot, j, f, x, y, r), at_most_one(u, j), {==}, cheap(r, u, w, h, in_rest(L.Part{L.Conveyor{rot, j, f}, x, y}, r, w, h, pl)))
    case Con{L.Part{L.Inlet{+n, +k, +j, +f}, +x, +y}, +r}:
      costs_inlet(worth(L.some_factory(r, u), L.factory_cost(u)), worth(L.some_node(r), 8n), met(L.needs(u), L.Part{L.Inlet{n, k, j, f}, x, y} <> r), met(L.needs(u), r), matches(L.needs(u), j), k, L.costs(r),
        met_other(L.needs(u), n, k, j, f, x, y, r), at_most_one(u, j), priced(n, k, j, f, x, y, r, w, h, pl), cheap(r, u, w, h, in_rest(L.Part{L.Inlet{n, k, j, f}, x, y}, r, w, h, pl)))
    case Con{L.Part{L.Extra{+n, +k}, +x, +y}, +r}:
      %Equal.sym(Nat, met(L.needs(u), L.Part{L.Extra{n, k}, x, y} <> r), met(L.needs(u), r), met_extra(L.needs(u), n, k, x, y, r)) :
        Le(Nat.add(Nat.add(worth(L.some_factory(r, u), L.factory_cost(u)), worth(L.some_node(r), 8n)), _), Nat.add(k, L.costs(r)))
      costs_extra(tally(u, L.needs(u), r), k, L.costs(r), cheap(r, u, w, h, in_rest(L.Part{L.Extra{n, k}, x, y}, r, w, h, pl)))

def all_met(ns: +List<L.Need>, +ps: +List<L.Part>, +ok: M.Yes(L.fed(ns, ps))) -> {met(ns, ps) == List.length(&2, L.Need, ns) : Nat}:
  match ns:
    case Nil{}:
      {==}
    case Con{L.Need{+i, a, m}, +r}:
      %Equal.sym(Bool, L.some_inlet(ps, i), True{}, M.left(L.some_inlet(ps, i), L.fed(r, ps), ok)) : {Nat.add(worth(_, 1n), met(r, ps)) == 1n+List.length(&2, L.Need, r) : Nat}
      Equal.cong(Nat, Nat, z => 1n+z, met(r, ps), List.length(&2, L.Need, r), all_met(r, ps, M.right(L.some_inlet(ps, i), L.fed(r, ps), ok)))

# The factory, a small node and a conveyor for each item: nothing legal costs less.
def floor_cost(+u: L.Unit1) -> Nat:
  Nat.add(Nat.add(L.factory_cost(u), 8n), List.length(&2, L.Need, L.needs(u)))

law least_cost:
  for +u: L.Unit1
  for +e: L.Design
  for +ok: M.Yes(L.legal(u, e))
  Le(floor_cost(u), L.total(e))

def least_cost(u, e, ok):
  match e:
    case L.Design{+w, +h, +ps}:
      +a = {M.left(L.placed(ps, w, h) && L.disjoint(ps), (L.some_factory(ps, u) && L.some_node(ps)) && L.fed(L.needs(u), ps), ok) : M.Yes(L.placed(ps, w, h) && L.disjoint(ps))}
      +b = {M.right(L.placed(ps, w, h) && L.disjoint(ps), (L.some_factory(ps, u) && L.some_node(ps)) && L.fed(L.needs(u), ps), ok) : M.Yes((L.some_factory(ps, u) && L.some_node(ps)) && L.fed(L.needs(u), ps))}
      +c = {M.left(L.some_factory(ps, u) && L.some_node(ps), L.fed(L.needs(u), ps), b) : M.Yes(L.some_factory(ps, u) && L.some_node(ps))}
      %all_met(L.needs(u), ps, M.right(L.some_factory(ps, u) && L.some_node(ps), L.fed(L.needs(u), ps), b)) : Le(Nat.add(Nat.add(L.factory_cost(u), 8n), _), L.costs(ps))
      %M.left(L.some_factory(ps, u), L.some_node(ps), c) : Le(Nat.add(Nat.add(worth(_, L.factory_cost(u)), 8n), met(L.needs(u), ps)), L.costs(ps))
      %M.right(L.some_factory(ps, u), L.some_node(ps), c) : Le(Nat.add(Nat.add(worth(L.some_factory(ps, u), L.factory_cost(u)), worth(_, 8n)), met(L.needs(u), ps)), L.costs(ps))
      cheap(ps, u, w, h, M.left(L.placed(ps, w, h), L.disjoint(ps), a))

# ---- The order ----

def weigh_one(+b: Nat) -> {O.weight(b, 1n, 1n) == b : Nat}:
  Equal.trans(Nat, O.weight(b, 1n, 1n), Nat.mul(b, 1n), b, A.mul_one(Nat.mul(b, 1n)), A.mul_one(b))

def fives(k: Nat) -> Le(Nat.pow(5n, k), Nat.pow(6n, k)):
  match k:
    case 0n:
      {==}
    case 1n++j:
      A.mul_le_mul(5n, 6n, Nat.pow(5n, j), Nat.pow(6n, j), {==}, fives(j))

# One copy of the least area and cost.
def one_copy(+b: Nat, +c: Nat, +c2: Nat, +le: Le(12n, b), +less: Le(c, c2), o: {Nat.is_lt(12n, b) == True{} : Bool} | Le(b, 12n)) -> O.no_worse(12n, 1n, c, b, 1n, Nat.mul(1n, c2)):
  match o:
    case Inl{lt}:
      Inl{(%Equal.sym(Nat, O.weight(b, 1n, 1n), b, weigh_one(b)) : {Nat.is_lt(12n, _) == True{} : Bool}; lt)}
    case Inr{+ge}:
      Inr{((%A.le_antisym(12n, b, le, ge) : {O.weight(12n, 1n, 1n) == O.weight(_, 1n, 1n) : Nat}; {==}),
        Inr{({==}, (%Equal.sym(Nat, Nat.mul(1n, c2), c2, A.one_mul(c2)) : Le(c, _); less))})}

def many_sum(+f: Nat, +s: Nat, +x: Nat, +h: Le(f, s), +pos: Le(1n, s), +y: Le(Nat.mul(12n, Nat.add(s, s)), x)) -> Le(Nat.add(1n, Nat.mul(12n, f)), x):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Times{12n, T.V{0n}}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.Times{12n, T.Plus{T.V{2n}, T.V{2n}}}, T.V{1n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}, T.Claim{T.K{0n}, T.V{2n}}], [f, x, s], (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (h, (pos, (y, (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), (A.zero_le(s), Unit{}))))))))))))))))))))))))), {==})

# Two copies or more of anything score more than one copy of 12 tiles.
def many(+b: Nat, +j: Nat, +le: Le(12n, b)) -> {Nat.is_lt(O.weight(12n, 1n, 2n+j), O.weight(b, 2n+j, 1n)) == True{} : Bool}:
  %Equal.sym(Nat, O.weight(b, 2n+j, 1n), O.num(b, 2n+j), A.mul_one(O.num(b, 2n+j))) : {Nat.is_lt(O.weight(12n, 1n, 2n+j), _) == True{} : Bool}
  A.lt_of_succ_le(Nat.mul(12n, Nat.pow(5n, 1n+j)), Nat.mul(b, Nat.mul(2n+j, Nat.pow(6n, 1n+j))),
    many_sum(Nat.pow(5n, 1n+j), Nat.pow(6n, 1n+j), Nat.mul(b, Nat.mul(2n+j, Nat.pow(6n, 1n+j))), fives(1n+j),
      A.succ_le_of_lt(0n, Nat.pow(6n, 1n+j), O.pow_pos(5n, 1n+j)),
      A.mul_le_mul(12n, b, Nat.add(Nat.pow(6n, 1n+j), Nat.pow(6n, 1n+j)), Nat.mul(2n+j, Nat.pow(6n, 1n+j)), le,
        A.add_le_add_l(Nat.pow(6n, 1n+j), Nat.pow(6n, 1n+j), Nat.mul(1n+j, Nat.pow(6n, 1n+j)), A.le_add_r(Nat.pow(6n, 1n+j), Nat.mul(j, Nat.pow(6n, 1n+j)))))))

def least(+b: Nat, n: Nat, +c: Nat, +c2: Nat, +some: Le(1n, n), +le: Le(12n, b), +less: Le(c, c2)) -> O.no_worse(12n, 1n, c, b, n, Nat.mul(n, c2)):
  match n:
    case 0n:
      Empty.absurd(O.no_worse(12n, 1n, c, b, 0n, 0n), A.false_true(some))
    case 1n:
      one_copy(b, c, c2, le, less, A.lt_or_ge(12n, b))
    case 2n+j:
      Inl{many(b, j, le)}

# ---- The theorem ----

# 18 ticks after its time a factory can begin the next unit: r is within its reach.
def reach(+u: L.Unit1, r: R.Rate) -> Bool:
  match r:
    case R.Rate{n, p}:
      Nat.is_le(Nat.mul(n, Nat.add(18n, L.time(u))), 1n+p)

def print_best(+u: L.Unit1, +ea: {L.area(L.print(u)) == 12n : Nat}, +ec: {L.total(L.print(u)) == floor_cost(u) : Nat}) -> L.Best(u, L.print(u)):
  +e => +n => +some => +ok =>
    (%Equal.sym(Nat, L.area(L.print(u)), 12n, ea) : O.no_worse(_, 1n, L.total(L.print(u)), L.area(e), n, Nat.mul(n, L.total(e)))
     %Equal.sym(Nat, L.total(L.print(u)), floor_cost(u), ec) : O.no_worse(12n, 1n, _, L.area(e), n, Nat.mul(n, L.total(e)))
     least(L.area(e), n, floor_cost(u), L.total(e), some, twelve_tiles(u, e, ok), least_cost(u, e, ok)))

def print_works(+u: L.Unit1, r: R.Rate, +le: M.Yes(reach(u, r)), +ok: M.Yes(L.legal(u, L.print(u))), +pl: M.Yes(L.plain(u, L.print(u))), +ft: M.Yes(fits(L.needs(u), L.time(u))), +some: M.Yes(Nat.is_le(1n, L.time(u)))) ->
    L.works(u, r, L.print(u)):
  match r:
    case R.Rate{+n, +p}:
      (ok, (pl, keeps_up(u, n, p, le, ft, some)))

# One factory, one tier 1 unit: the 4x3 print serves every request one factory can
# meet, under every supply that keeps the guarantee, and no legal print in any
# number of copies has a lower score, or as low a score in fewer copies, or both the
# same at a lower total cost.
law one_factory:
  for +u: L.Unit1
  for +r: R.Rate
  for +few: M.Yes(L.few(u))
  for +le: M.Yes(reach(u, r))
  L.works(u, r, L.print(u)) & L.Best(u, L.print(u))

def one_factory(u, r, few, le):
  match u:
    case L.Nova{}:
      Empty.absurd(L.works(L.Nova{}, r, L.print(L.Nova{})) & L.Best(L.Nova{}, L.print(L.Nova{})), A.false_true(few))
    case L.Dagger{}:
      (print_works(L.Dagger{}, r, le, {==}, {==}, {==}, {==}), print_best(L.Dagger{}, {==}, {==}))
    case L.Crawler{}:
      (print_works(L.Crawler{}, r, le, {==}, {==}, {==}, {==}), print_best(L.Crawler{}, {==}, {==}))
    case L.Flare{}:
      (print_works(L.Flare{}, r, le, {==}, {==}, {==}, {==}), print_best(L.Flare{}, {==}, {==}))
    case L.Mono{}:
      (print_works(L.Mono{}, r, le, {==}, {==}, {==}, {==}), print_best(L.Mono{}, {==}, {==}))
    case L.Risso{}:
      (print_works(L.Risso{}, r, le, {==}, {==}, {==}, {==}), print_best(L.Risso{}, {==}, {==}))
    case L.Retusa{}:
      (print_works(L.Retusa{}, r, le, {==}, {==}, {==}, {==}), print_best(L.Retusa{}, {==}, {==}))
