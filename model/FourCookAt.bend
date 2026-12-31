import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourCook.bend as Co
import ./FourFacts.bend as Ff
import ./FourMoves.bend as Fm
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of a smelter in the 24-tile print keeps the facts of FourFacts.bend.

def led_coal_up(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> T.Le(Nat.add(Nat.mul(40n, coal), left), Nat.add(Nat.mul(40n, a), Nat.add(l, d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x0

def led_coal_down(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> T.Le(Nat.add(Nat.mul(40n, a), l), Nat.add(Nat.mul(40n, coal), left)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x1

def led_sand_up(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> T.Le(Nat.add(Nat.mul(20n, sand), left), Nat.add(Nat.mul(20n, s), Nat.add(l, d))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x2

def led_sand_down(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> T.Le(Nat.add(Nat.mul(20n, s), l), Nat.add(Nat.mul(20n, sand), left)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x3

def led_half(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> T.Le(Nat.add(Nat.mul(40n, sum), left), Nat.add(Nat.mul(40n, made), 1n+l)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x4

def led_a(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> T.Le(a, coal):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x5

def led_s(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> T.Le(s, sand):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x6

def led_exact(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +d: Nat, x: Su.Ledger(t, coal, sand, made, left, a, s, sum, l, d)) -> Su.Exactly(t, made, left, l, d, sum):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, x7))))))) = x
  x7

def ones_le(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def caps_Coal(+b: F.Beat, +s: Nat, +p: Nat, +x: Nat, +r: Nat, +d: Nat, +fp: Bool, +fx: Bool, +b0: Nat, +rr: Nat, +rf: Nat, y: Su.Coal(b, s, p, x, r, d, fp, fx, b0, rr, rf)) -> M.Both(T.Le(p, 10n), T.Le(x, 10n)):
  (y0, y1) = y
  y0

def caps_Sand(+b: F.Beat, +s: Nat, +p: Nat, +x: Nat, +r: Nat, +d: Nat, +fp: Bool, +fx: Bool, +b0: Nat, +rr: Nat, +rf: Nat, y: Su.Sand(b, s, p, x, r, d, fp, fx, b0, rr, rf)) -> M.Both(T.Le(p, 10n), T.Le(x, 10n)):
  (y0, y1) = y
  y0

# ---- The belt after the smelter's silicon ----

# It slept on or was awake, or it is awake now and listed again if it slept.
def Woken(+n0: Nat, +n1: Nat, +woke: Bool) -> Data:
  St.OneOf(M.Both({n1 == n0 : Nat}, {woke == False{} : Bool}), M.Both({n1 == 0n : Nat}, {woke == Nat.is_eq(n0, 60n) : Bool}))

def Got(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool) -> Data:
  M.Both(Fb.Lane(o, v, s), M.Both({Dr.many(F.s_due(s)) == Nat.add(n, Dr.many(F.s_due(s0))) : Nat}, M.Both(T.Le(Dr.rear(F.s_due(s)), Nat.add(Nat.mul(15n, n), Dr.rear(F.s_due(s0)))), M.Both(St.OneOf({n == 0n : Nat}, T.Le(1n, n)), Woken(F.s_nap(s0), F.s_nap(s), woke)))))

def got_lane(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, x: Got(o, v, n, s0, s, woke)) -> Fb.Lane(o, v, s):
  (x0, (x1, (x2, (x3, x4)))) = x
  x0

def got_many(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, x: Got(o, v, n, s0, s, woke)) -> {Dr.many(F.s_due(s)) == Nat.add(n, Dr.many(F.s_due(s0))) : Nat}:
  (x0, (x1, (x2, (x3, x4)))) = x
  x1

def got_rear(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, x: Got(o, v, n, s0, s, woke)) -> T.Le(Dr.rear(F.s_due(s)), Nat.add(Nat.mul(15n, n), Dr.rear(F.s_due(s0)))):
  (x0, (x1, (x2, (x3, x4)))) = x
  x2

def got_some(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, x: Got(o, v, n, s0, s, woke)) -> St.OneOf({n == 0n : Nat}, T.Le(1n, n)):
  (x0, (x1, (x2, (x3, x4)))) = x
  x3

def got_nap(+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, x: Got(o, v, n, s0, s, woke)) -> Woken(F.s_nap(s0), F.s_nap(s), woke):
  (x0, (x1, (x2, (x3, x4)))) = x
  x4

def got_same(+o: U32, +v: Nat, +s0: F.Strip, +la: Fb.Lane(o, v, s0)) -> Got(o, v, 0n, s0, s0, False{}):
  (la, ({==}, (A.le_refl(Dr.rear(F.s_due(s0))), (Inl{{==}}, Inl{({==}, {==})}))))

def got_none(+o: U32, +v: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +la: Fb.Lane(o, v, s0), +es: {s == s0 : F.Strip}, +ew: {woke == False{} : Bool}) -> Got(o, v, 0n, s0, s, woke):
  %Equal.sym(Bool, woke, False{}, ew) : Got(o, v, 0n, s0, s, _)
  %Equal.sym(F.Strip, s, s0, es) : Got(o, v, 0n, s0, _, False{})
  got_same(o, v, s0, la)

def got_more(+o: U32, +v: Nat, +m: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, x: Fb.More(o, v, 1n+m, s0, s, woke)) -> Got(o, v, 1n+m, s0, s, woke):
  (la, (mn, (re, (nz, wk)))) = x
  (la, (mn, (re, (Inr{A.zero_le(m)}, Inr{(nz, wk)}))))

def got(+o: U32, +v: Nat, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +la: Fb.Lane(o, v, s0), +f: Fb.Filled(o, v, n, s0, s, woke)) -> Got(o, v, n, s0, s, woke):
  match n:
    case 0n:
      got_none(o, v, s0, s, woke, la, M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, f), M.snd({s == s0 : F.Strip}, {woke == False{} : Bool}, f))
    case 1n++m:
      got_more(o, v, m, s0, s, woke, f)

def fuel_same(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +n: Nat, +h: T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n)) ->
    T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, t)), n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.V{4n}}}, T.V{5n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{4n}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [a, b, c, d, t, n], (h, Unit{}), {==})

def ord_woke8(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +m1: Nat, +woke: Bool, +o: Fo.Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), x: Woken(n8, m1, woke)) -> Fo.Ord(M.wake(woke, 8n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, m1, n9, n13, n14):
  match x:
    case Inl{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, n8, a) : Fo.Ord(M.wake(woke, 8n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, _, n9, n13, n14)
      %Equal.sym(Bool, woke, False{}, b) : Fo.Ord(M.wake(_, 8n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)
      o
    case Inr{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, 0n, a) : Fo.Ord(M.wake(woke, 8n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, _, n9, n13, n14)
      Fo.wake8(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, woke, o, b)

def fuel_num8(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +n: Nat, +w: Nat, +y: Nat, +h: T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n), +yy: {y == Nat.add(w, t) : Nat}, +ww: {a == w : Nat}, +le: T.Le(w, 1n)) ->
    T.Le(Nat.add(Nat.add(0n, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, y)), n):
  T.lin(T.Claim{T.Plus{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Times{2n, T.V{3n}}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{4n}}}, T.Claim{T.V{3n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.V{3n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.V{7n}, T.V{5n}}, T.Claim{T.V{7n}, T.K{1n}}], [b, c, d, y, n, a, t, w], (h, (A.le_of_eq(y, Nat.add(w, t), yy), (A.le_of_eq(y, Nat.add(w, t), yy), (A.le_of_eq(w, a, Equal.sym(Nat, a, w, ww)), (le, Unit{}))))), {==})

def fuel_woke8(+n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +todo: +List<Nat>, +n: Nat, +m1: Nat, +woke: Bool, +h: T.Le(Nat.add(Nat.add(Fo.asleep(n8), Nat.add(Fo.asleep(n9), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, 1n+M.len(todo))), 1n+n), x: Woken(n8, m1, woke)) -> T.Le(Nat.add(Nat.add(Fo.asleep(m1), Nat.add(Fo.asleep(n9), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(woke, 8n, todo)))), n):
  match x:
    case Inl{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, n8, a) : T.Le(Nat.add(Nat.add(Fo.asleep(_), Nat.add(Fo.asleep(n9), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(woke, 8n, todo)))), n)
      %Equal.sym(Bool, woke, False{}, b) : T.Le(Nat.add(Nat.add(Fo.asleep(n8), Nat.add(Fo.asleep(n9), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(_, 8n, todo)))), n)
      fuel_same(Fo.asleep(n8), Fo.asleep(n9), Fo.asleep(n13), Fo.asleep(n14), M.len(todo), n, h)
    case Inr{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, 0n, a) : T.Le(Nat.add(Nat.add(Fo.asleep(_), Nat.add(Fo.asleep(n9), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(woke, 8n, todo)))), n)
      fuel_num8(Fo.asleep(n8), Fo.asleep(n9), Fo.asleep(n13), Fo.asleep(n14), M.len(todo), n, M.ones(woke), M.len(M.wake(woke, 8n, todo)), h, Fo.len_woke(woke, 8n, todo), Fo.woke_one(woke, n8, b), ones_le(woke))

def ord_woke9(+todo: +List<Nat>, +done: +List<Nat>, +s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +s5: Nat, +s11: Nat, +s12: Nat, +n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +m1: Nat, +woke: Bool, +o: Fo.Ord(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14), x: Woken(n9, m1, woke)) -> Fo.Ord(M.wake(woke, 9n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, m1, n13, n14):
  match x:
    case Inl{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, n9, a) : Fo.Ord(M.wake(woke, 9n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, _, n13, n14)
      %Equal.sym(Bool, woke, False{}, b) : Fo.Ord(M.wake(_, 9n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14)
      o
    case Inr{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, 0n, a) : Fo.Ord(M.wake(woke, 9n, todo), done, s0, s1, s2, s3, s4, s5, s11, s12, n8, _, n13, n14)
      Fo.wake9(todo, done, s0, s1, s2, s3, s4, s5, s11, s12, n8, n9, n13, n14, woke, o, b)

def fuel_num9(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +t: Nat, +n: Nat, +w: Nat, +y: Nat, +h: T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n), +yy: {y == Nat.add(w, t) : Nat}, +ww: {b == w : Nat}, +le: T.Le(w, 1n)) ->
    T.Le(Nat.add(Nat.add(a, Nat.add(0n, Nat.add(c, d))), Nat.mul(2n, y)), n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Times{2n, T.V{3n}}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{4n}}}, T.Claim{T.V{3n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.V{3n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.V{7n}, T.V{5n}}, T.Claim{T.V{7n}, T.K{1n}}], [a, c, d, y, n, b, t, w], (h, (A.le_of_eq(y, Nat.add(w, t), yy), (A.le_of_eq(y, Nat.add(w, t), yy), (A.le_of_eq(w, b, Equal.sym(Nat, b, w, ww)), (le, Unit{}))))), {==})

def fuel_woke9(+n8: Nat, +n9: Nat, +n13: Nat, +n14: Nat, +todo: +List<Nat>, +n: Nat, +m1: Nat, +woke: Bool, +h: T.Le(Nat.add(Nat.add(Fo.asleep(n8), Nat.add(Fo.asleep(n9), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, 1n+M.len(todo))), 1n+n), x: Woken(n9, m1, woke)) -> T.Le(Nat.add(Nat.add(Fo.asleep(n8), Nat.add(Fo.asleep(m1), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(woke, 9n, todo)))), n):
  match x:
    case Inl{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, n9, a) : T.Le(Nat.add(Nat.add(Fo.asleep(n8), Nat.add(Fo.asleep(_), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(woke, 9n, todo)))), n)
      %Equal.sym(Bool, woke, False{}, b) : T.Le(Nat.add(Nat.add(Fo.asleep(n8), Nat.add(Fo.asleep(n9), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(_, 9n, todo)))), n)
      fuel_same(Fo.asleep(n8), Fo.asleep(n9), Fo.asleep(n13), Fo.asleep(n14), M.len(todo), n, h)
    case Inr{y}:
      (+a, b) = y
      %Equal.sym(Nat, m1, 0n, a) : T.Le(Nat.add(Nat.add(Fo.asleep(n8), Nat.add(Fo.asleep(_), Nat.add(Fo.asleep(n13), Fo.asleep(n14)))), Nat.mul(2n, M.len(M.wake(woke, 9n, todo)))), n)
      fuel_num9(Fo.asleep(n8), Fo.asleep(n9), Fo.asleep(n13), Fo.asleep(n14), M.len(todo), n, M.ones(woke), M.len(M.wake(woke, 9n, todo)), h, Fo.len_woke(woke, 9n, todo), Fo.woke_one(woke, n9, b), ones_le(woke))



def tl_up(+woke: Bool, +i: Nat, +xs: +List<Nat>, +eq: {Or.one(i, i) == 1n : Nat}) -> T.Le(L.count(xs, i), L.count(M.wake(woke, i, xs), i)):
  %Equal.sym(Nat, L.count(M.wake(woke, i, xs), i), Nat.add(L.count(xs, i), M.ones(woke)), Fo.own(woke, i, xs, eq)) : T.Le(L.count(xs, i), _)
  A.le_add_r(L.count(xs, i), M.ones(woke))

# ---- The smelter ----

def seen_not(+s: Bool, +h: {M.ones(s) == 0n : Nat}, +t: {s == True{} : Bool}) -> Empty:
  A.false_true(A.le_of_eq(1n, 0n, (%t : {M.ones(_) == 0n : Nat}
    h)))

def fresh(+t: M.Timing, +p: F.Pot, +h: {M.ones(F.p_seen(p)) == 0n : Nat}, x: Ff.Track(t, p)) -> M.Both({F.p_did(p) == 0n : Nat}, {F.p_prog(p) == F.p_from(p) : U32}):
  match x:
    case Inl{y}:
      y
    case Inr{y}:
      (a, (b, c)) = y
      Empty.absurd(M.Both({F.p_did(p) == 0n : Nat}, {F.p_prog(p) == F.p_from(p) : U32}), seen_not(F.p_seen(p), h, c))

def tracked(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +m: Nat, +turn: Nat, +from: U32, +e: {p == from : U32},
  x: Co.Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> Ff.Track(t, F.Pot{a, s, m, q, turn, l, True{}, d, from}):
  match x:
    case Inl{y}:
      (h1, (h2, (h3, (h4, (h5, (h6, no)))))) = y
      Inl{(h1, (%e : {q == _ : U32}
        h6))}
    case Inr{Inl{y}}:
      (h1, (h2, (h3, (h4, (h5, h6))))) = y
      Inr{(h1, ((%e : {q == T.pace(t, _) : U32}
        h6), {==}))}
    case Inr{Inr{y}}:
      (h1, (h2, (h3, (h4, (h5, h6))))) = y
      Inr{(h1, ((%e : {q == T.pace(t, _) : U32}
        h6), {==}))}

def and_no(b: Bool, +h: {b && True{} == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

# With less than 10 silicon it only waits for power in the first tick.
def cold_only(+warm: Bool, +b: F.Beat, +made: Nat, +e: {warm == F.had_of(b) : Bool}, +le: T.Le(made, 9n), +h: {True{} && (warm && Nat.is_lt(made, 10n)) == False{} : Bool}) -> {F.had_of(b) == False{} : Bool}:
  %e : {_ == False{} : Bool}
  and_no(warm, (%A.lt_of_succ_le(made, 10n, le) : {warm && _ == False{} : Bool}
    h))

def why_short(+warm: Bool, +b: F.Beat, +made: Nat, +coal: Nat, +sand: Nat, +e: {warm == F.had_of(b) : Bool}, +le: T.Le(made, 9n), x: Co.No(True{} && (warm && Nat.is_lt(made, 10n)), coal, sand)) ->
    St.OneOf({F.had_of(b) == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))):
  match x:
    case Inl{h}:
      Inl{cold_only(warm, b, made, e, le, h)}
    case Inr{h}:
      Inr{h}

def Hyp(+b: F.Beat, +dd: Nat, +coal: Nat, +sand: Nat) -> Data:
  St.OneOf({dd == 1n : Nat}, St.OneOf({F.had_of(b) == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))))

def hyp(+warm: Bool, +b: F.Beat, +made: Nat, +coal: Nat, +sand: Nat, +dd: Nat, +e: {warm == F.had_of(b) : Bool}, +le: T.Le(made, 9n),
  x: St.OneOf({dd == 1n : Nat}, M.Both({dd == 0n : Nat}, Co.No(True{} && (warm && Nat.is_lt(made, 10n)), coal, sand)))) -> Hyp(b, dd, coal, sand):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      (a, no) = h
      Inr{why_short(warm, b, made, coal, sand, e, le, no)}

def stall_next_go(+b: F.Beat, +v: Nat, +d: Nat, +cs: Nat, +cp: Nat, +cx: Nat, +ss: Nat, +sp: Nat, +sx: Nat, +r: Nat, +c: Nat, +s: Nat, +v1: Nat, +d1: Nat, +dd: Nat, +cs1: Nat, +ss1: Nat, +r1: Nat, +p0: {dd == 1n : Nat}, +p1: {v1 == 1n+v : Nat}, +p2: {d1 == Nat.add(d, dd) : Nat}, +p3: T.Le(Su.coal_all(cs1, cp, cx, r1), Su.coal_all(cs, cp, cx, r)), +p4: T.Le(Su.sand_all(ss1, sp, sx, r1), Su.sand_all(ss, sp, sx, r)), o0: Su.Stall(v, d, Su.coal_all(cs, cp, cx, r), Su.sand_all(ss, sp, sx, r))) ->
    Su.Stall(v1, d1, Su.coal_all(cs1, cp, cx, r1), Su.sand_all(ss1, sp, sx, r1)):
  match o0:
    case Inl{+h0}:
      Inl{T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{4n}, T.V{2n}}, T.V{1n}}, T.Claim{T.V{3n}, T.V{4n}}], [v1, d1, dd, v, d], (A.le_of_eq(1n, dd, Equal.sym(Nat, dd, 1n, p0)), (A.le_of_eq(v1, 1n+v, p1), (A.le_of_eq(Nat.add(d, dd), d1, Equal.sym(Nat, d1, Nat.add(d, dd), p2)), (h0, Unit{})))), {==})}
    case Inr{Inl{+h1}}:
      Inr{Inl{T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.K{2156n}}, [T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{5n}}}, T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{5n}}, T.K{2156n}}], [cs1, cp, cx, r1, cs, r], (p3, (h1, Unit{})), {==})}}
    case Inr{Inr{+h2}}:
      Inr{Inr{T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.K{1176n}}, [T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Plus{T.Times{20n, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{5n}}}, T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{5n}}, T.K{1176n}}], [ss1, sp, sx, r1, ss, r], (p4, (h2, Unit{})), {==})}}

def stall_next(+b: F.Beat, +v: Nat, +d: Nat, +cs: Nat, +cp: Nat, +cx: Nat, +ss: Nat, +sp: Nat, +sx: Nat, +r: Nat, +c: Nat, +s: Nat, +v1: Nat, +d1: Nat, +dd: Nat, +cs1: Nat, +ss1: Nat, +r1: Nat, +x: Su.Stall(v, d, Su.coal_all(cs, cp, cx, r), Su.sand_all(ss, sp, sx, r)), +y: {dd == 1n : Nat}, +e1: {v1 == 1n+v : Nat}, +e2: {d1 == Nat.add(d, dd) : Nat}, +l1: T.Le(Su.coal_all(cs1, cp, cx, r1), Su.coal_all(cs, cp, cx, r)), +l2: T.Le(Su.sand_all(ss1, sp, sx, r1), Su.sand_all(ss, sp, sx, r))) ->
    Su.Stall(v1, d1, Su.coal_all(cs1, cp, cx, r1), Su.sand_all(ss1, sp, sx, r1)):
  stall_next_go(b, v, d, cs, cp, cx, ss, sp, sx, r, c, s, v1, d1, dd, cs1, ss1, r1, y, e1, e2, l1, l2, x)

def stalls(+b: F.Beat, +v: Nat, +d: Nat, +cs: Nat, +cp: Nat, +cx: Nat, +ss: Nat, +sp: Nat, +sx: Nat, +r: Nat, +c: Nat, +s: Nat, +v1: Nat, +d1: Nat, +dd: Nat, +cs1: Nat, +ss1: Nat, +r1: Nat,
  +x: Su.Stall(v, d, Su.coal_all(cs, cp, cx, r), Su.sand_all(ss, sp, sx, r)), +e1: {v1 == 1n+v : Nat}, +e2: {d1 == Nat.add(d, dd) : Nat}, +l1: T.Le(Su.coal_all(cs1, cp, cx, r1), Su.coal_all(cs, cp, cx, r)), +l2: T.Le(Su.sand_all(ss1, sp, sx, r1), Su.sand_all(ss, sp, sx, r)),
  +w: Su.Early(b, Su.coal_all(cs1, cp, cx, r1)), +cc: T.Le(cs1, Nat.add(c, 30n)), +dc: T.Le(ss1, Nat.add(s, 30n)), +p: M.Both(M.Both(T.Le(cp, 10n), T.Le(cx, 10n)), M.Both(T.Le(sp, 10n), T.Le(sx, 10n))), +q: T.Le(r1, 156n), y: Hyp(b, dd, c, s)) ->
    Su.Stall(v1, d1, Su.coal_all(cs1, cp, cx, r1), Su.sand_all(ss1, sp, sx, r1)):
  match y:
    case Inl{h}:
      stall_next(b, v, d, cs, cp, cx, ss, sp, sx, r, c, s, v1, d1, dd, cs1, ss1, r1, x, h, e1, e2, l1, l2)
    case Inr{h}:
      Su.stall_idle(b, v1, d1, cs1, cp, cx, ss1, sp, sx, r1, c, s, h, w, cc, dc, p, q)

def coal_up_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, c0), l0), Nat.add(Nat.mul(40n, a), Nat.add(k, dd))), +z: {d0 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(40n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(40n, Nat.add(a, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(k, Nat.add(l1, Nat.add(l2, l3))), Nat.add(dd, Nat.add(d1, Nat.add(d2, d3)))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{12n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{13n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{14n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{8n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d0, 0n, z), Unit{})), {==})

def coal_down_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, a), k), Nat.add(Nat.mul(40n, c0), l0))) ->
    T.Le(Su.coal_all(Nat.add(a, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(k, Nat.add(l1, Nat.add(l2, l3)))), Su.coal_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{10n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{11n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{6n}}, T.Plus{T.Times{40n, T.V{10n}}, T.V{11n}}}], [a, c1, c2, c3, p, x, k, l1, l2, l3, c0, l0], (h, Unit{}), {==})

def sand_up_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, c0), l0), Nat.add(Nat.mul(20n, a), Nat.add(k, dd))), +z: {d0 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(20n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(20n, Nat.add(a, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(k, Nat.add(l1, Nat.add(l2, l3))), Nat.add(dd, Nat.add(d1, Nat.add(d2, d3)))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{20n, T.Plus{T.V{12n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{13n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{14n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{8n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d0, 0n, z), Unit{})), {==})

def sand_down_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, a), k), Nat.add(Nat.mul(20n, c0), l0))) ->
    T.Le(Su.sand_all(Nat.add(a, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(k, Nat.add(l1, Nat.add(l2, l3)))), Su.sand_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{10n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{11n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{6n}}, T.Plus{T.Times{20n, T.V{10n}}, T.V{11n}}}], [a, c1, c2, c3, p, x, k, l1, l2, l3, c0, l0], (h, Unit{}), {==})

def most_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b), +m1: T.Le(c1, 10n), +m2: T.Le(c2, 10n), +m3: T.Le(c3, 10n)) ->
    T.Le(Nat.add(a, Nat.add(c1, Nat.add(c2, c3))), Nat.add(b, 30n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{30n}}}, [T.Claim{T.V{0n}, T.V{4n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{10n}}], [a, c1, c2, c3, b], (h, (m1, (m2, (m3, Unit{})))), {==})

def more_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +dd: Nat, +z: {c0 == 0n : Nat}, +y: {a == dd : Nat}) ->
    {Nat.add(a, Nat.add(c1, Nat.add(c2, c3))) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd) : Nat}:
  A.le_antisym(Nat.add(a, Nat.add(c1, Nat.add(c2, c3))), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.V{5n}}], [a, c1, c2, c3, c0, dd], (A.le_of_eq(a, dd, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{4n}, T.V{5n}}], [c0, c1, c2, c3, dd, a], (A.le_of_eq(c0, 0n, z), (A.le_of_eq(dd, a, Equal.sym(Nat, a, dd, y)), Unit{})), {==}))

def one_more_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +z: {c0 == 0n : Nat}, +y: {a == 1n : Nat}) ->
    {Nat.add(a, Nat.add(c1, Nat.add(c2, c3))) == 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))) : Nat}:
  A.le_antisym(Nat.add(a, Nat.add(c1, Nat.add(c2, c3))), 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.K{1n}}], [a, c1, c2, c3, c0], (A.le_of_eq(a, 1n, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{1n}, T.V{4n}}], [c0, c1, c2, c3, a], (A.le_of_eq(c0, 0n, z), (A.le_of_eq(1n, a, Equal.sym(Nat, a, 1n, y)), Unit{})), {==}))

def swap_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat) ->
    {Nat.add(Nat.add(a, Nat.add(c1, Nat.add(c2, c3))), c0) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(a, Nat.add(c1, Nat.add(c2, c3))), c0), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}}, [], [a, c1, c2, c3, c0], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}}, [], [c0, c1, c2, c3, a], Unit{}, {==}))

def silicon_a(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +g: Nat, +n0: Nat, +n1: Nat, +nn: Nat, +h: {nn == Nat.add(g, n0) : Nat}) ->
    T.Le(Nat.add(Nat.add(a, g), Nat.add(Nat.add(Nat.add(c0, c1), Nat.add(c2, c3)), Nat.add(n0, n1))), Nat.add(c0, Nat.add(Nat.add(Nat.add(a, c1), Nat.add(c2, c3)), Nat.add(nn, n1)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{8n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{8n}}], [a, g, c0, c1, c2, c3, n0, n1, nn], (A.le_of_eq(Nat.add(g, n0), nn, Equal.sym(Nat, nn, Nat.add(g, n0), h)), Unit{}), {==})

def coal_up_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, c1), l1), Nat.add(Nat.mul(40n, a), Nat.add(k, dd))), +z: {d1 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(40n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(40n, Nat.add(c0, Nat.add(a, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(k, Nat.add(l2, l3))), Nat.add(d0, Nat.add(dd, Nat.add(d2, d3)))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{12n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{13n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.V{11n}}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{40n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{9n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d1, 0n, z), Unit{})), {==})

def coal_down_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, a), k), Nat.add(Nat.mul(40n, c1), l1))) ->
    T.Le(Su.coal_all(Nat.add(c0, Nat.add(a, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(k, Nat.add(l2, l3)))), Su.coal_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{10n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{11n}, T.Plus{T.V{8n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{7n}}, T.Plus{T.Times{40n, T.V{10n}}, T.V{11n}}}], [c0, a, c2, c3, p, x, l0, k, l2, l3, c1, l1], (h, Unit{}), {==})

def sand_up_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, c1), l1), Nat.add(Nat.mul(20n, a), Nat.add(k, dd))), +z: {d1 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(20n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(20n, Nat.add(c0, Nat.add(a, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(k, Nat.add(l2, l3))), Nat.add(d0, Nat.add(dd, Nat.add(d2, d3)))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{12n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{13n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.V{11n}}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{20n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{9n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d1, 0n, z), Unit{})), {==})

def sand_down_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, a), k), Nat.add(Nat.mul(20n, c1), l1))) ->
    T.Le(Su.sand_all(Nat.add(c0, Nat.add(a, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(k, Nat.add(l2, l3)))), Su.sand_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{10n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{11n}, T.Plus{T.V{8n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{7n}}, T.Plus{T.Times{20n, T.V{10n}}, T.V{11n}}}], [c0, a, c2, c3, p, x, l0, k, l2, l3, c1, l1], (h, Unit{}), {==})

def most_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b), +m0: T.Le(c0, 10n), +m2: T.Le(c2, 10n), +m3: T.Le(c3, 10n)) ->
    T.Le(Nat.add(c0, Nat.add(a, Nat.add(c2, c3))), Nat.add(b, 30n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{30n}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{10n}}], [c0, a, c2, c3, b], (h, (m0, (m2, (m3, Unit{})))), {==})

def more_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +dd: Nat, +z: {c1 == 0n : Nat}, +y: {a == dd : Nat}) ->
    {Nat.add(c0, Nat.add(a, Nat.add(c2, c3))) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd) : Nat}:
  A.le_antisym(Nat.add(c0, Nat.add(a, Nat.add(c2, c3))), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{5n}}}, [T.Claim{T.V{1n}, T.V{5n}}], [c0, a, c2, c3, c1, dd], (A.le_of_eq(a, dd, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{4n}, T.V{5n}}], [c0, c1, c2, c3, dd, a], (A.le_of_eq(c1, 0n, z), (A.le_of_eq(dd, a, Equal.sym(Nat, a, dd, y)), Unit{})), {==}))

def one_more_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +z: {c1 == 0n : Nat}, +y: {a == 1n : Nat}) ->
    {Nat.add(c0, Nat.add(a, Nat.add(c2, c3))) == 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))) : Nat}:
  A.le_antisym(Nat.add(c0, Nat.add(a, Nat.add(c2, c3))), 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [T.Claim{T.V{1n}, T.K{1n}}], [c0, a, c2, c3, c1], (A.le_of_eq(a, 1n, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.K{1n}, T.V{4n}}], [c0, c1, c2, c3, a], (A.le_of_eq(c1, 0n, z), (A.le_of_eq(1n, a, Equal.sym(Nat, a, 1n, y)), Unit{})), {==}))

def swap_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat) ->
    {Nat.add(Nat.add(c0, Nat.add(a, Nat.add(c2, c3))), c1) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(c0, Nat.add(a, Nat.add(c2, c3))), c1), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{1n}}}, [], [c0, a, c2, c3, c1], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{1n}}}, [], [c0, c1, c2, c3, a], Unit{}, {==}))

def silicon_c(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +g: Nat, +n0: Nat, +n1: Nat, +nn: Nat, +h: {nn == Nat.add(g, n0) : Nat}) ->
    T.Le(Nat.add(Nat.add(a, g), Nat.add(Nat.add(Nat.add(c0, c1), Nat.add(c2, c3)), Nat.add(n0, n1))), Nat.add(c1, Nat.add(Nat.add(Nat.add(c0, a), Nat.add(c2, c3)), Nat.add(nn, n1)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{8n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{8n}}], [a, g, c0, c1, c2, c3, n0, n1, nn], (A.le_of_eq(Nat.add(g, n0), nn, Equal.sym(Nat, nn, Nat.add(g, n0), h)), Unit{}), {==})

def coal_up_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, c2), l2), Nat.add(Nat.mul(40n, a), Nat.add(k, dd))), +z: {d2 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(40n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(40n, Nat.add(c0, Nat.add(c1, Nat.add(a, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(k, l3))), Nat.add(d0, Nat.add(d1, Nat.add(dd, d3)))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{12n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{13n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{14n}, T.V{11n}}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{40n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{10n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d2, 0n, z), Unit{})), {==})

def coal_down_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, a), k), Nat.add(Nat.mul(40n, c2), l2))) ->
    T.Le(Su.coal_all(Nat.add(c0, Nat.add(c1, Nat.add(a, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(k, l3)))), Su.coal_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{10n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{11n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.V{8n}}, T.Plus{T.Times{40n, T.V{10n}}, T.V{11n}}}], [c0, c1, a, c3, p, x, l0, l1, k, l3, c2, l2], (h, Unit{}), {==})

def sand_up_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, c2), l2), Nat.add(Nat.mul(20n, a), Nat.add(k, dd))), +z: {d2 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(20n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(20n, Nat.add(c0, Nat.add(c1, Nat.add(a, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(k, l3))), Nat.add(d0, Nat.add(d1, Nat.add(dd, d3)))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{12n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{13n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{14n}, T.V{11n}}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{20n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{10n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d2, 0n, z), Unit{})), {==})

def sand_down_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, a), k), Nat.add(Nat.mul(20n, c2), l2))) ->
    T.Le(Su.sand_all(Nat.add(c0, Nat.add(c1, Nat.add(a, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(k, l3)))), Su.sand_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{10n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{11n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{2n}}, T.V{8n}}, T.Plus{T.Times{20n, T.V{10n}}, T.V{11n}}}], [c0, c1, a, c3, p, x, l0, l1, k, l3, c2, l2], (h, Unit{}), {==})

def most_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b), +m0: T.Le(c0, 10n), +m1: T.Le(c1, 10n), +m3: T.Le(c3, 10n)) ->
    T.Le(Nat.add(c0, Nat.add(c1, Nat.add(a, c3))), Nat.add(b, 30n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{30n}}}, [T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{10n}}], [c0, c1, a, c3, b], (h, (m0, (m1, (m3, Unit{})))), {==})

def more_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +dd: Nat, +z: {c2 == 0n : Nat}, +y: {a == dd : Nat}) ->
    {Nat.add(c0, Nat.add(c1, Nat.add(a, c3))) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd) : Nat}:
  A.le_antisym(Nat.add(c0, Nat.add(c1, Nat.add(a, c3))), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}}, T.V{5n}}}, [T.Claim{T.V{2n}, T.V{5n}}], [c0, c1, a, c3, c2, dd], (A.le_of_eq(a, dd, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}}}, [T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.V{4n}, T.V{5n}}], [c0, c1, c2, c3, dd, a], (A.le_of_eq(c2, 0n, z), (A.le_of_eq(dd, a, Equal.sym(Nat, a, dd, y)), Unit{})), {==}))

def one_more_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +z: {c2 == 0n : Nat}, +y: {a == 1n : Nat}) ->
    {Nat.add(c0, Nat.add(c1, Nat.add(a, c3))) == 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))) : Nat}:
  A.le_antisym(Nat.add(c0, Nat.add(c1, Nat.add(a, c3))), 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}}}}, [T.Claim{T.V{2n}, T.K{1n}}], [c0, c1, a, c3, c2], (A.le_of_eq(a, 1n, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}}}, [T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.K{1n}, T.V{4n}}], [c0, c1, c2, c3, a], (A.le_of_eq(c2, 0n, z), (A.le_of_eq(1n, a, Equal.sym(Nat, a, 1n, y)), Unit{})), {==}))

def swap_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat) ->
    {Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(a, c3))), c2) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(a, c3))), c2), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}}, T.V{2n}}}, [], [c0, c1, a, c3, c2], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}}, T.V{2n}}}, [], [c0, c1, c2, c3, a], Unit{}, {==}))

def silicon_d(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +g: Nat, +n0: Nat, +n1: Nat, +nn: Nat, +h: {nn == Nat.add(g, n1) : Nat}) ->
    T.Le(Nat.add(Nat.add(a, g), Nat.add(Nat.add(Nat.add(c0, c1), Nat.add(c2, c3)), Nat.add(n0, n1))), Nat.add(c2, Nat.add(Nat.add(Nat.add(c0, c1), Nat.add(a, c3)), Nat.add(n0, nn)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{8n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{7n}}, T.V{8n}}], [a, g, c0, c1, c2, c3, n0, n1, nn], (A.le_of_eq(Nat.add(g, n1), nn, Equal.sym(Nat, nn, Nat.add(g, n1), h)), Unit{}), {==})

def coal_up_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, c3), l3), Nat.add(Nat.mul(40n, a), Nat.add(k, dd))), +z: {d3 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(40n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(40n, Nat.add(c0, Nat.add(c1, Nat.add(c2, a)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, k))), Nat.add(d0, Nat.add(d1, Nat.add(d2, dd)))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{12n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{13n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{14n}}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{3n}}, T.V{7n}}, T.Plus{T.Times{40n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{11n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d3, 0n, z), Unit{})), {==})

def coal_down_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(40n, a), k), Nat.add(Nat.mul(40n, c3), l3))) ->
    T.Le(Su.coal_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, a))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, k)))), Su.coal_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{10n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{11n}}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{3n}}, T.V{9n}}, T.Plus{T.Times{40n, T.V{10n}}, T.V{11n}}}], [c0, c1, c2, a, p, x, l0, l1, l2, k, c3, l3], (h, Unit{}), {==})

def sand_up_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, c3), l3), Nat.add(Nat.mul(20n, a), Nat.add(k, dd))), +z: {d3 == 0n : Nat}) ->
    T.Le(Nat.add(Nat.mul(20n, Nat.add(c0, Nat.add(c1, Nat.add(c2, c3)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))), Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))))), Nat.add(Nat.mul(20n, Nat.add(c0, Nat.add(c1, Nat.add(c2, a)))), Nat.add(Nat.add(l0, Nat.add(l1, Nat.add(l2, k))), Nat.add(d0, Nat.add(d1, Nat.add(d2, dd)))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{11n}}}}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{12n}}}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{13n}}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.Plus{T.V{10n}, T.V{14n}}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{3n}}, T.V{7n}}, T.Plus{T.Times{20n, T.V{12n}}, T.Plus{T.V{13n}, T.V{14n}}}}, T.Claim{T.V{11n}, T.K{0n}}], [c0, c1, c2, c3, l0, l1, l2, l3, d0, d1, d2, d3, a, k, dd], (h, (A.le_of_eq(d3, 0n, z), Unit{})), {==})

def sand_down_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +l3: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a: Nat, +k: Nat, +dd: Nat, +p: Nat, +x: Nat, +h: T.Le(Nat.add(Nat.mul(20n, a), k), Nat.add(Nat.mul(20n, c3), l3))) ->
    T.Le(Su.sand_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, a))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, k)))), Su.sand_all(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), p, x, Nat.add(l0, Nat.add(l1, Nat.add(l2, l3))))):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Plus{T.Times{20n, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{10n}}}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{11n}}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{3n}}, T.V{9n}}, T.Plus{T.Times{20n, T.V{10n}}, T.V{11n}}}], [c0, c1, c2, a, p, x, l0, l1, l2, k, c3, l3], (h, Unit{}), {==})

def most_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b), +m0: T.Le(c0, 10n), +m1: T.Le(c1, 10n), +m2: T.Le(c2, 10n)) ->
    T.Le(Nat.add(c0, Nat.add(c1, Nat.add(c2, a))), Nat.add(b, 30n)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.K{30n}}}, [T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}], [c0, c1, c2, a, b], (h, (m0, (m1, (m2, Unit{})))), {==})

def more_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +dd: Nat, +z: {c3 == 0n : Nat}, +y: {a == dd : Nat}) ->
    {Nat.add(c0, Nat.add(c1, Nat.add(c2, a))) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd) : Nat}:
  A.le_antisym(Nat.add(c0, Nat.add(c1, Nat.add(c2, a))), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), dd), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.V{5n}}}, [T.Claim{T.V{3n}, T.V{5n}}], [c0, c1, c2, a, c3, dd], (A.le_of_eq(a, dd, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{5n}}}}}, [T.Claim{T.V{3n}, T.K{0n}}, T.Claim{T.V{4n}, T.V{5n}}], [c0, c1, c2, c3, dd, a], (A.le_of_eq(c3, 0n, z), (A.le_of_eq(dd, a, Equal.sym(Nat, a, dd, y)), Unit{})), {==}))

def one_more_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +z: {c3 == 0n : Nat}, +y: {a == 1n : Nat}) ->
    {Nat.add(c0, Nat.add(c1, Nat.add(c2, a))) == 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))) : Nat}:
  A.le_antisym(Nat.add(c0, Nat.add(c1, Nat.add(c2, a))), 1n+Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}}}, [T.Claim{T.V{3n}, T.K{1n}}], [c0, c1, c2, a, c3], (A.le_of_eq(a, 1n, y), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}}, [T.Claim{T.V{3n}, T.K{0n}}, T.Claim{T.K{1n}, T.V{4n}}], [c0, c1, c2, c3, a], (A.le_of_eq(c3, 0n, z), (A.le_of_eq(1n, a, Equal.sym(Nat, a, 1n, y)), Unit{})), {==}))

def swap_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat) ->
    {Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, a))), c3) == Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, a))), c3), Nat.add(Nat.add(c0, Nat.add(c1, Nat.add(c2, c3))), a), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.V{3n}}}, [], [c0, c1, c2, a, c3], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.V{3n}}}, [], [c0, c1, c2, c3, a], Unit{}, {==}))

def silicon_e(+c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +a: Nat, +g: Nat, +n0: Nat, +n1: Nat, +nn: Nat, +h: {nn == Nat.add(g, n1) : Nat}) ->
    T.Le(Nat.add(Nat.add(a, g), Nat.add(Nat.add(Nat.add(c0, c1), Nat.add(c2, c3)), Nat.add(n0, n1))), Nat.add(c3, Nat.add(Nat.add(Nat.add(c0, c1), Nat.add(c2, a)), Nat.add(n0, nn)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Plus{T.V{5n}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{0n}}}, T.Plus{T.V{6n}, T.V{8n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{7n}}, T.V{8n}}], [a, g, c0, c1, c2, c3, n0, n1, nn], (A.le_of_eq(Nat.add(g, n1), nn, Equal.sym(Nat, nn, Nat.add(g, n1), h)), Unit{}), {==})

def most_left(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +ha: T.Le(a, 39n), +hb: T.Le(b, 39n), +hc: T.Le(c, 39n), +hd: T.Le(d, 39n)) ->
    T.Le(Nat.add(a, Nat.add(b, Nat.add(c, d))), 156n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{156n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{39n}}], [a, b, c, d], (ha, (hb, (hc, (hd, Unit{})))), {==})

