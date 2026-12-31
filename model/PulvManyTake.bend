import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyExits.bend as Ex
import ./PulvManyFour.bend as F
import ./PulvManyMill.bend as Mi
import ./PulvManyMills.bend as Ms
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySand.bend as Sa
import ./PulvManyScrap.bend as Sc
import ./PulvManyState.bend as Fs
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A turn of the belt that brings the scrap, in the 4x2 of PulvManyFour: a pulverizer
# with less than 10 takes the front item, or all four have 10.
# Written by explore/pulver/many/proof/pre.py from ManyTake.src.

def got(gone: Bool, +d: Nat) -> Nat:
  match gone:
    case True{}:
      d
    case False{}:
      0n

def side(gone: Bool, +new: B.Sides, +old: B.Sides) -> B.Sides:
  match gone:
    case True{}:
      new
    case False{}:
      old

# c: the belt falls asleep, stuck: its front item was refused.
def next(c: Bool, stuck: Bool, +e: Nat) -> Nat:
  match c stuck:
    case True{} +stuck:
      e
    case False{} True{}:
      15n
    case False{} False{}:
      A.pred(e)

def Fits(gone: Bool, +d: Nat, +a: Nat) -> Data:
  match gone:
    case True{}:
      M.Both(T.Le(d, 1n), Sc.Fit(d, a))
    case False{}:
      Unit

def fits(gone: Bool, go: Bool, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +can: Co.may(gone, go), sh: Sc.Shared(go, d0, d1, d2, d3, a0, a1, a2, a3)) -> M.Both(Fits(gone, d0, a0), M.Both(Fits(gone, d1, a1), M.Both(Fits(gone, d2, a2), Fits(gone, d3, a3)))):
  match gone go:
    case True{} True{}:
      (+one, (f0, (f1, (f2, f3)))) = sh
      +le = {A.le_of_eq(Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))), 1n, one) : T.Le(Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))), 1n)}
      ((T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{1n}}], [d0, d1, d2, d3], (le, Unit{}), {==}), f0), ((T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{1n}}], [d1, d0, d2, d3], (le, Unit{}), {==}), f1), ((T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}, T.K{1n}}], [d2, d0, d1, d3], (le, Unit{}), {==}), f2), (T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}}, T.K{1n}}], [d3, d0, d1, d2], (le, Unit{}), {==}), f3))))
    case True{} False{}:
      Empty.absurd(M.Both(Fits(True{}, d0, a0), M.Both(Fits(True{}, d1, a1), M.Both(Fits(True{}, d2, a2), Fits(True{}, d3, a3)))), M.clash(can))
    case False{} +go:
      (Unit{}, (Unit{}, (Unit{}, Unit{})))

def fit0(+gone: Bool, +go: Bool, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, h: M.Both(Fits(gone, d0, a0), M.Both(Fits(gone, d1, a1), M.Both(Fits(gone, d2, a2), Fits(gone, d3, a3))))) -> Fits(gone, d0, a0):
  (f0, (f1, (f2, f3))) = h
  f0

def fit1(+gone: Bool, +go: Bool, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, h: M.Both(Fits(gone, d0, a0), M.Both(Fits(gone, d1, a1), M.Both(Fits(gone, d2, a2), Fits(gone, d3, a3))))) -> Fits(gone, d1, a1):
  (f0, (f1, (f2, f3))) = h
  f1

def fit2(+gone: Bool, +go: Bool, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, h: M.Both(Fits(gone, d0, a0), M.Both(Fits(gone, d1, a1), M.Both(Fits(gone, d2, a2), Fits(gone, d3, a3))))) -> Fits(gone, d2, a2):
  (f0, (f1, (f2, f3))) = h
  f2

def fit3(+gone: Bool, +go: Bool, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, h: M.Both(Fits(gone, d0, a0), M.Both(Fits(gone, d1, a1), M.Both(Fits(gone, d2, a2), Fits(gone, d3, a3))))) -> Fits(gone, d3, a3):
  (f0, (f1, (f2, f3))) = h
  f3

def fit_ten(d: Nat, +a: Nat, +a10: T.Le(a, 10n), +one: T.Le(d, 1n), h: Sc.Fit(d, a)) -> T.Le(Nat.add(d, a), 10n):
  match d:
    case 0n:
      a10
    case 1n+0n:
      A.succ_le_of_lt(a, 10n, h)
    case 2n+c:
      Empty.absurd(T.Le(2n+Nat.add(c, a), 10n), M.clash(one))

def got_ten(gone: Bool, +d: Nat, +a: Nat, +a10: T.Le(a, 10n), h: Fits(gone, d, a)) -> T.Le(Nat.add(got(gone, d), a), 10n):
  match gone:
    case True{}:
      (one, fit) = h
      fit_ten(d, a, a10, one, fit)
    case False{}:
      a10

def mok_got(r: Fs.Run, +gone: Bool, +d: Nat, +t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +fit: Fits(gone, d, a), m: Fs.Mok(t, u, h, o, F.Mill{a, p, turn}, r)) -> Fs.Mok(t, u, h, o, F.Mill{Nat.add(got(gone, d), a), p, turn}, r):
  match r:
    case Fs.Run{+w, +left, +y, +made}:
      (wound, (tal, (yet, (+a10, (+w39, full))))) = m
      (wound, (tal, (yet, (got_ten(gone, d, a, a10, fit), (w39, T.lin(T.Claim{T.K{39n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}}, [T.Claim{T.K{39n}, T.Plus{T.Times{40n, T.V{1n}}, T.V{2n}}}], [got(gone, d), a, w], (full, Unit{}), {==}))))))

def plus_one(n: Nat) -> {Nat.add(n, 1n) == 1n+n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      Equal.cong(Nat, Nat, q => 1n+q, Nat.add(k, 1n), 1n+k, plus_one(k))

def one_more(+d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +one: {Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))) == 1n : Nat}) -> {1n+Fs.sum4(a0, a1, a2, a3) == Fs.sum4(Nat.add(d0, a0), Nat.add(d1, a1), Nat.add(d2, a2), Nat.add(d3, a3)) : Nat}:
  A.le_antisym(1n+Fs.sum4(a0, a1, a2, a3), Fs.sum4(Nat.add(d0, a0), Nat.add(d1, a1), Nat.add(d2, a2), Nat.add(d3, a3)),
    T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Plus{T.V{4n}, T.V{0n}}, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.V{7n}, T.V{3n}}}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}], [a0, a1, a2, a3, d0, d1, d2, d3], (A.le_of_eq(1n, Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))), Equal.sym(Nat, Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))), 1n, one)), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.Plus{T.V{5n}, T.V{7n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{4n}, T.V{6n}}}}, T.K{1n}}], [d0, a0, d1, a1, d2, a2, d3, a3], (A.le_of_eq(Nat.add(d0, Nat.add(d1, Nat.add(d2, d3))), 1n, one), Unit{}), {==}))

def books_got(gone: Bool, go: Bool, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +k: Nat, +g: Nat, +l: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +base: Nat, +gt: Nat, +x: Li.Pos, +b2: Li.Pos, +can: Co.may(gone, go), +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, sh: Sc.Shared(go, d0, d1, d2, d3, a0, a1, a2, a3), h: Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), w, d, Li.count(x), e, u, 1n, base, gt)) -> Bo.Books(k, g, l, Fs.sum4(Nat.add(got(gone, d0), a0), Nat.add(got(gone, d1), a1), Nat.add(got(gone, d2), a2), Nat.add(got(gone, d3), a3)), w, d, Li.count(b2), e, u, 1n, base, gt):
  match gone go:
    case True{} True{}:
      (+one, more) = sh
      %one_more(d0, d1, d2, d3, a0, a1, a2, a3, one) : Bo.Books(k, g, l, _, w, d, Li.count(b2), e, u, 1n, base, gt)
      Bo.handed(k, g, l, Fs.sum4(a0, a1, a2, a3), w, d, Li.count(b2), e, u, 1n, base, gt, (%plus_one(Li.count(b2)) : Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), w, d, _, e, u, 1n, base, gt); (%Equal.sym(Nat, Nat.add(Li.count(b2), 1n), Li.count(x), cnt) : Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), w, d, _, e, u, 1n, base, gt); h)))
    case True{} False{}:
      Empty.absurd(Bo.Books(k, g, l, Fs.sum4(Nat.add(got(True{}, d0), a0), Nat.add(got(True{}, d1), a1), Nat.add(got(True{}, d2), a2), Nat.add(got(True{}, d3), a3)), w, d, Li.count(b2), e, u, 1n, base, gt), M.clash(can))
    case False{} +go:
      %A.add_zero(Li.count(b2)) : Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), w, d, _, e, u, 1n, base, gt)
      %Equal.sym(Nat, Nat.add(Li.count(b2), 0n), Li.count(x), cnt) : Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), w, d, _, e, u, 1n, base, gt)
      h

# If the front item stays, all four are full.
def Brim(stuck: Bool, +a: Nat) -> Data:
  match stuck:
    case True{}:
      T.Le(40n, a)
    case False{}:
      Unit

def brim(stuck: Bool, gone: Bool, go: Bool, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +can: Co.may(gone, go), +jam: Co.may(stuck, Bool.not(go)), sh: Sc.Shared(go, d0, d1, d2, d3, a0, a1, a2, a3)) -> Brim(stuck, Fs.sum4(Nat.add(got(gone, d0), a0), Nat.add(got(gone, d1), a1), Nat.add(got(gone, d2), a2), Nat.add(got(gone, d3), a3))):
  match stuck gone go:
    case False{} +gone +go:
      Unit{}
    case True{} +gone True{}:
      Empty.absurd(T.Le(40n, Fs.sum4(Nat.add(got(gone, d0), a0), Nat.add(got(gone, d1), a1), Nat.add(got(gone, d2), a2), Nat.add(got(gone, d3), a3))), M.clash(jam))
    case True{} True{} False{}:
      Empty.absurd(T.Le(40n, Fs.sum4(Nat.add(got(True{}, d0), a0), Nat.add(got(True{}, d1), a1), Nat.add(got(True{}, d2), a2), Nat.add(got(True{}, d3), a3))), M.clash(can))
    case True{} False{} False{}:
      (z0, (z1, (z2, (z3, (+n0, (+n1, (+n2, n3))))))) = sh
      T.lin(T.Claim{T.K{40n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{3n}}], [a0, a1, a2, a3], (A.le_of_lt_false(a0, 10n, n0), (A.le_of_lt_false(a1, 10n, n1), (A.le_of_lt_false(a2, 10n, n2), (A.le_of_lt_false(a3, 10n, n3), Unit{})))), {==})

def stays(n: Nat, +a: Nat, +k: Nat, +g: Nat, +l: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +base: Nat, +gt: Nat, +some: T.Le(1n, n), +u4: T.Le(u, 4n), +full: T.Le(40n, a), h: Bo.Books(k, g, l, a, w, d, n, e, u, 1n, base, gt)) -> Bo.Books(k, g, l, a, w, d, n, 15n, u, 0n, base, gt):
  match n:
    case 0n:
      Empty.absurd(Bo.Books(k, g, l, a, w, d, 0n, 15n, u, 0n, base, gt), M.clash(some))
    case 1n++j:
      Bo.refused(k, g, l, a, w, d, j, e, u, base, gt, u4, full, h)

def books_next(c: Bool, stuck: Bool, +a: Nat, +k: Nat, +g: Nat, +l: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +base: Nat, +gt: Nat, +b2: Li.Pos, +g4: T.Le(g, Nat.mul(40n, k)), +dry: Bo.Dry(1n, e, l), +held: Ro.Held(stuck, b2), +u4: T.Le(u, 4n), +full: Brim(stuck, a), h: Bo.Books(k, g, l, a, w, d, Li.count(b2), e, u, 1n, base, gt)) -> Bo.Books(k, g, l, a, w, d, Li.count(b2), next(c, stuck, e), u, M.ones(c), base, gt):
  match c stuck:
    case True{} +stuck:
      h
    case False{} True{}:
      stays(Li.count(b2), a, k, g, l, w, d, e, u, base, gt, held, u4, full, h)
    case False{} False{}:
      Bo.rolled(e, k, g, l, a, w, d, Li.count(b2), u, base, gt, g4, dry, h)

def dry_next(c: Bool, +stuck: Bool, +e: Nat, +l: Nat, +dry: Bo.Dry(1n, e, l)) -> Bo.Dry(M.ones(c), next(c, stuck, e), l):
  match c:
    case True{}:
      dry
    case False{}:
      Unit{}

def next_low(c: Bool, stuck: Bool, +e: Nat, +e15: T.Le(e, 15n)) -> T.Le(next(c, stuck, e), 15n):
  match c stuck:
    case True{} +stuck:
      e15
    case False{} True{}:
      {==}
    case False{} False{}:
      A.le_trans(A.pred(e), e, 15n, Ms.pred_le(e), e15)

def lim_next(+c: Bool, +stuck: Bool, +gone: Bool, +k: Nat, +g: Nat, +l: Nat, +x: Li.Pos, +b2: Li.Pos, +e: Nat, +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, lim: Bo.Limits(k, g, l, Li.count(x), e)) -> Bo.Limits(k, g, l, Li.count(b2), next(c, stuck, e)):
  (g4, (l5, (+n3, e15))) = lim
  (g4, (l5, (T.lin(T.Claim{T.V{0n}, T.K{3n}}, [T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [Li.count(b2), Li.count(x), M.ones(gone)], (n3, (A.le_of_eq(Nat.add(Li.count(b2), M.ones(gone)), Li.count(x), cnt), Unit{})), {==}), next_low(c, stuck, e, e15))))

# A belt with items is awake.
def awake_with(b: Li.Pos, +nap: Nat, +some: T.Le(1n, Li.count(b)), n: Ro.Napped(b, nap)) -> {nap == 0n : Nat}:
  match b:
    case Li.P0{}:
      Empty.absurd({nap == 0n : Nat}, M.clash(some))
    case Li.P1{p}:
      n
    case Li.P2{p, q}:
      n
    case Li.P3{p, q, r}:
      n

def not_asleep(+nap: Nat, +zero: {nap == 0n : Nat}, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Empty:
  M.clash((%zero : {Nat.is_eq(_, 60n) == True{} : Bool}; now))

def left_nap(+b: Li.Pos, +low: U32, +nap: Nat, n: M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low))) -> Ro.Napped(b, nap):
  (n1, n2) = n
  n1

def ride_next(c: Bool, stuck: Bool, +rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +held: Ro.Held(stuck, b), +now: {Nat.is_eq(nap, 60n) == c : Bool}, +r: Ro.Riding(rs, b, low, nap, Co.shut_for(stuck, Nat.sub(e, 1n), 15n))) -> Ro.Riding(rs, b, low, nap, next(c, stuck, e)):
  match c stuck:
    case True{} True{}:
      Empty.absurd(Ro.Riding(rs, b, low, nap, e), not_asleep(nap, awake_with(b, nap, held, left_nap(b, low, nap, Sa.nap_of_ride(rs, b, low, nap, 15n, r))), now))
    case True{} False{}:
      Sa.ride_roll(True{}, rs, b, low, nap, e, r)
    case False{} True{}:
      r
    case False{} False{}:
      Sa.ride_roll(False{}, rs, b, low, nap, e, r)

def four(+u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +m0: T.Le(u0, 1n), +m1: T.Le(u1, 1n), +m2: T.Le(u2, 1n), +m3: T.Le(u3, 1n)) -> T.Le(Fs.sum4(u0, u1, u2, u3), 4n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{4n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}], [u0, u1, u2, u3], (m0, (m1, (m2, (m3, Unit{})))), {==})

# ---- The belt in ----

def ord8(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.After8(c, f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Or.Ord(f, Sa.put(c, 8n, done), Sa.left(c, rest), u0, u1, u2, u3, 0n, u9, u10, n8, n9, n10):
  match c:
    case True{}:
      h
    case False{}:
      h

def work8(gone: Bool, c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +e4: Bool, +n4: Bool, +w4: Bool, +s4: Bool, +e6: Bool, +n6: Bool, +w6: Bool, +s6: Bool, +e7: Bool, +n7: Bool, +w7: Bool, +s7: Bool, +x: Li.Pos, +low: U32, +nap: Nat, +b9: Li.Pos, +l9: U32, +z9: Nat, +b10: Li.Pos, +l10: U32, +z10: Nat, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +ft: B.Sides, +gt: B.Sides, +b2: Li.Pos, +low2: U32, +nap2: Nat) -> {G.requeue(c, Ro.belt(1n, b2, low2, nap2), 8n, Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), F.work(F.Mill{Nat.add(d0, a0), p0, t0}, F.Mill{Nat.add(d1, a1), p1, t1}, F.Mill{Nat.add(d2, a2), p2, t2}, F.Mill{Nat.add(d3, a3), p3, t3}, ks, kn, ft, gt, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold))) == Fs.whole(Fs.St{F.Mill{Nat.add(got(gone, d0), a0), p0, t0}, F.Mill{Nat.add(got(gone, d1), a1), p1, t1}, F.Mill{Nat.add(got(gone, d2), a2), p2, t2}, F.Mill{Nat.add(got(gone, d3), a3), p3, t3}, ks, kn, side(gone, ft, B.Sides{e4, n4, w4, s4}), side(gone, gt, B.Sides{e6, n6, w6, s6}), B.Sides{e7, n7, w7, s7}, F.Band{b2, low2, nap2}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, sold}, Sa.put(c, 8n, done), Sa.left(c, rest)) : G.Work}:
  match gone c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def end8(+c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +e4: Bool, +n4: Bool, +w4: Bool, +s4: Bool, +e6: Bool, +n6: Bool, +w6: Bool, +s6: Bool, +e7: Bool, +n7: Bool, +w7: Bool, +s7: Bool, +x: Li.Pos, +low: U32, +nap: Nat, +b9: Li.Pos, +l9: U32, +z9: Nat, +b10: Li.Pos, +l10: U32, +z10: Nat, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u9: Nat, +u10: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +ft: B.Sides, +gt: B.Sides, +gone: Bool, +stuck: Bool, +b2: Li.Pos, +low2: U32, +nap2: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +ordn: Or.Ord(f, Sa.put(c, 8n, done), Sa.left(c, rest), u0, u1, u2, u3, 0n, u9, u10, nap2, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10})),
  +k0: Fs.Mok(t, u0, h0, o0, F.Mill{Nat.add(got(gone, d0), a0), p0, t0}, r0), +k1: Fs.Mok(t, u1, h1, o1, F.Mill{Nat.add(got(gone, d1), a1), p1, t1}, r1), +k2: Fs.Mok(t, u2, h2, o2, F.Mill{Nat.add(got(gone, d2), a2), p2, t2}, r2), +k3: Fs.Mok(t, u3, h3, o3, F.Mill{Nat.add(got(gone, d3), a3), p3, t3}, r3), +ss: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u9, F.Band{b9, l9, z9}), +sn: Fs.Sand(rb, z, kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, u10, F.Band{b10, l10, z10}), +ride: Ro.Riding(ra, b2, low2, nap2, next(c, stuck, e)), +lim: Bo.Limits(k, g, l, Li.count(b2), next(c, stuck, e)), +dry: Bo.Dry(M.ones(c), next(c, stuck, e), l), +cold: Bo.Cold(B.warm_of(tk), k, d), +books: Bo.Books(k, g, l, Fs.sum4(Nat.add(got(gone, d0), a0), Nat.add(got(gone, d1), a1), Nat.add(got(gone, d2), a2), Nat.add(got(gone, d3), a3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), d, Li.count(b2), next(c, stuck, e), Fs.sum4(u0, u1, u2, u3), M.ones(c), base, Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3))), +su: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, ks, kn)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(8n, G.Moved{Ro.belt(1n, b2, low2, nap2), Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), F.work(F.Mill{Nat.add(d0, a0), p0, t0}, F.Mill{Nat.add(d1, a1), p1, t1}, F.Mill{Nat.add(d2, a2), p2, t2}, F.Mill{Nat.add(d3, a3), p3, t3}, ks, kn, ft, gt, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold))})):
  %Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.requeue(_, Ro.belt(1n, b2, low2, nap2), 8n, Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), F.work(F.Mill{Nat.add(d0, a0), p0, t0}, F.Mill{Nat.add(d1, a1), p1, t1}, F.Mill{Nat.add(d2, a2), p2, t2}, F.Mill{Nat.add(d3, a3), p3, t3}, ks, kn, ft, gt, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold))))
  %Equal.sym(G.Work, G.requeue(c, Ro.belt(1n, b2, low2, nap2), 8n, Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), F.work(F.Mill{Nat.add(d0, a0), p0, t0}, F.Mill{Nat.add(d1, a1), p1, t1}, F.Mill{Nat.add(d2, a2), p2, t2}, F.Mill{Nat.add(d3, a3), p3, t3}, ks, kn, ft, gt, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold))), Fs.whole(Fs.St{F.Mill{Nat.add(got(gone, d0), a0), p0, t0}, F.Mill{Nat.add(got(gone, d1), a1), p1, t1}, F.Mill{Nat.add(got(gone, d2), a2), p2, t2}, F.Mill{Nat.add(got(gone, d3), a3), p3, t3}, ks, kn, side(gone, ft, B.Sides{e4, n4, w4, s4}), side(gone, gt, B.Sides{e6, n6, w6, s6}), B.Sides{e7, n7, w7, s7}, F.Band{b2, low2, nap2}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, sold}, Sa.put(c, 8n, done), Sa.left(c, rest)), work8(gone, c, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb, sold, done, rest, d0, d1, d2, d3, ft, gt, b2, low2, nap2)) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, _)
  (Fs.St{F.Mill{Nat.add(got(gone, d0), a0), p0, t0}, F.Mill{Nat.add(got(gone, d1), a1), p1, t1}, F.Mill{Nat.add(got(gone, d2), a2), p2, t2}, F.Mill{Nat.add(got(gone, d3), a3), p3, t3}, ks, kn, side(gone, ft, B.Sides{e4, n4, w4, s4}), side(gone, gt, B.Sides{e6, n6, w6, s6}), B.Sides{e7, n7, w7, s7}, F.Band{b2, low2, nap2}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, sold}, (Fs.Gh{r0, r1, r2, r3, d, next(c, stuck, e), qs, qn, u0, u1, u2, u3, 0n, u9, u10}, (Sa.left(c, rest), (Sa.put(c, 8n, done), ({==}, (ordn, (k0, (k1, (k2, (k3, (ss, (sn, ((ride, (lim, ((%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Bo.Dry(M.ones(_), next(c, stuck, e), l); dry), (cold, (%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Bo.Books(k, g, l, Fs.sum4(Nat.add(got(gone, d0), a0), Nat.add(got(gone, d1), a1), Nat.add(got(gone, d2), a2), Nat.add(got(gone, d3), a3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), d, Li.count(b2), next(c, stuck, e), Fs.sum4(u0, u1, u2, u3), M.ones(_), base, Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3))); books))))), su)))))))))))))

def fin8(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +e4: Bool, +n4: Bool, +w4: Bool, +s4: Bool, +e6: Bool, +n6: Bool, +w6: Bool, +s6: Bool, +e7: Bool, +n7: Bool, +w7: Bool, +s7: Bool, +x: Li.Pos, +low: U32, +nap: Nat, +b9: Li.Pos, +l9: U32, +z9: Nat, +b10: Li.Pos, +l10: U32, +z10: Nat, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u9: Nat, +u10: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +ft: B.Sides, +gt: B.Sides, +go: Bool, +sh: Sc.Shared(go, d0, d1, d2, d3, a0, a1, a2, a3), +r: G.Moved, +was8: {Nat.is_eq(nap, 60n) == False{} : Bool}, +ord: Or.Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, 1n, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10})), +k0: Fs.Mok(t, u0, h0, o0, F.Mill{a0, p0, t0}, r0), +k1: Fs.Mok(t, u1, h1, o1, F.Mill{a1, p1, t1}, r1), +k2: Fs.Mok(t, u2, h2, o2, F.Mill{a2, p2, t2}, r2), +k3: Fs.Mok(t, u3, h3, o3, F.Mill{a3, p3, t3}, r3), +ss: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u9, F.Band{b9, l9, z9}), +sn: Fs.Sand(rb, z, kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, u10, F.Band{b10, l10, z10}),
  +lim: Bo.Limits(k, g, l, Li.count(x), e), +g4: T.Le(g, Nat.mul(40n, k)), +dry: Bo.Dry(1n, e, l), +cold: Bo.Cold(B.warm_of(tk), k, d), +books: Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), d, Li.count(x), e, Fs.sum4(u0, u1, u2, u3), 1n, base, Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3))), +su: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, ks, kn), rolled: Ro.Rolled(F.parts(t, sp, s2, c0, c1, c2, c3), tk, B.Lane{8n, Some{6n}, Game.South{}}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), F.work(F.Mill{Nat.add(d0, a0), p0, t0}, F.Mill{Nat.add(d1, a1), p1, t1}, F.Mill{Nat.add(d2, a2), p2, t2}, F.Mill{Nat.add(d3, a3), p3, t3}, ks, kn, ft, gt, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), go, ra, sp, 15n, 5n, 1n, x, e, r)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(8n, r)):
  (+b2, x1) = rolled
  (+low2, x2) = x1
  (+nap2, x3) = x2
  (+gone, x4) = x3
  (+stuck, x5) = x4
  (its, (+can, (+jam, (+cnt, (+held, ride))))) = x5
  %Equal.sym(G.Moved, r, G.Moved{Ro.belt(1n, b2, low2, nap2), Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), F.work(F.Mill{Nat.add(d0, a0), p0, t0}, F.Mill{Nat.add(d1, a1), p1, t1}, F.Mill{Nat.add(d2, a2), p2, t2}, F.Mill{Nat.add(d3, a3), p3, t3}, ks, kn, ft, gt, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold))}, its) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(8n, _))
  end8(Nat.is_eq(nap2, 60n), t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u9, u10, d0, d1, d2, d3, ft, gt, gone, stuck, b2, low2, nap2, {==}, ord8(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u3, 0n, u9, u10, nap2, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10}), Or.ord_belt8(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u3, 0n, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10}), nap2, was8, {==}, ord)),
    mok_got(r0, gone, d0, t, u0, h0, o0, a0, p0, t0, fit0(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, fits(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, can, sh)), k0), mok_got(r1, gone, d1, t, u1, h1, o1, a1, p1, t1, fit1(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, fits(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, can, sh)), k1), mok_got(r2, gone, d2, t, u2, h2, o2, a2, p2, t2, fit2(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, fits(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, can, sh)), k2), mok_got(r3, gone, d3, t, u3, h3, o3, a3, p3, t3, fit3(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, fits(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, can, sh)), k3), ss, sn, ride_next(Nat.is_eq(nap2, 60n), stuck, ra, b2, low2, nap2, e, held, {==}, ride), lim_next(Nat.is_eq(nap2, 60n), stuck, gone, k, g, l, x, b2, e, cnt, lim), dry_next(Nat.is_eq(nap2, 60n), stuck, e, l, dry), cold,
    books_next(Nat.is_eq(nap2, 60n), stuck, Fs.sum4(Nat.add(got(gone, d0), a0), Nat.add(got(gone, d1), a1), Nat.add(got(gone, d2), a2), Nat.add(got(gone, d3), a3)), k, g, l, Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), d, e, Fs.sum4(u0, u1, u2, u3), base, Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), b2, g4, dry, held, four(u0, u1, u2, u3, On.most0(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, 1n, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10}), ord), On.most1(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, 1n, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10}), ord), On.most2(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, 1n, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10}), ord), On.most3(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, 1n, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10}), ord)), brim(stuck, gone, go, d0, d1, d2, d3, a0, a1, a2, a3, can, jam, sh),
      books_got(gone, go, d0, d1, d2, d3, a0, a1, a2, a3, k, g, l, Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), d, e, Fs.sum4(u0, u1, u2, u3), base, Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), x, b2, can, cnt, sh, books)), su)

def lim_g(+k: Nat, +g: Nat, +l: Nat, +n: Nat, +e: Nat, lim: Bo.Limits(k, g, l, n, e)) -> T.Le(g, Nat.mul(40n, k)):
  (g4, more) = lim
  g4

def go8(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +e4: Bool, +n4: Bool, +w4: Bool, +s4: Bool, +e6: Bool, +n6: Bool, +w6: Bool, +s6: Bool, +e7: Bool, +n7: Bool, +w7: Bool, +s7: Bool, +x: Li.Pos, +low: U32, +nap: Nat, +b9: Li.Pos, +l9: U32, +z9: Nat, +b10: Li.Pos, +l10: U32, +z10: Nat, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u9: Nat, +u10: Nat, +u: Nat, +road: Mb.Road(ra, sp, 15n, 5n), +clear: Ro.Clear(ra), own: M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {u == 1n : Nat}), +ord: Or.Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, u, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10})), +k0: Fs.Mok(t, u0, h0, o0, F.Mill{a0, p0, t0}, r0), +k1: Fs.Mok(t, u1, h1, o1, F.Mill{a1, p1, t1}, r1), +k2: Fs.Mok(t, u2, h2, o2, F.Mill{a2, p2, t2}, r2), +k3: Fs.Mok(t, u3, h3, o3, F.Mill{a3, p3, t3}, r3), +ss: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u9, F.Band{b9, l9, z9}), +sn: Fs.Sand(rb, z, kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, u10, F.Band{b10, l10, z10}),
  sc: Fs.Scrap(tk, ra, k, g, l, base, Fs.sum4(a0, a1, a2, a3), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), d, e, u, F.Band{x, low, nap}), +su: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, ks, kn), handed: Sc.Handed(t, sp, s2, c0, c1, c2, c3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb, tk, done, rest, sold, Li.offer(1n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, B.Lane{8n, Some{6n}, Game.South{}}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold)))) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(8n, G.update(Some{G.Track{sp, False{}, Game.South{}, Some{6n}, False{}}}, Ro.belt(1n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 8n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold)))):
  (+no, +one) = own
  (+ride, (+lim, (dry, (+cold, books)))) = sc
  (+go, y1) = handed
  (+d0, y2) = y1
  (+d1, y3) = y2
  (+d2, y4) = y3
  (+d3, y5) = y4
  (+ft, y6) = y5
  (+gt, y7) = y6
  (ask, +sh) = y7
  fin8(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u9, u10, d0, d1, d2, d3, ft, gt, go, sh, G.update(Some{G.Track{sp, False{}, Game.South{}, Some{6n}, False{}}}, Ro.belt(1n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 8n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold)), no, (%one : Or.Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u3, _, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10})); ord), k0, k1, k2, k3, ss, sn, lim, lim_g(k, g, l, Li.count(x), e, lim),
    (%no : Bo.Dry(Nat.add(1n, M.ones(_)), e, l); (%one : Bo.Dry(Nat.add(_, M.ones(Nat.is_eq(nap, 60n))), e, l); dry)), cold, (%no : Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), d, Li.count(x), e, Fs.sum4(u0, u1, u2, u3), Nat.add(1n, M.ones(_)), base, Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3))); (%one : Bo.Books(k, g, l, Fs.sum4(a0, a1, a2, a3), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), d, Li.count(x), e, Fs.sum4(u0, u1, u2, u3), Nat.add(_, M.ones(Nat.is_eq(nap, 60n))), base, Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3))); books)), su,
    Ro.belt_turn(x, F.parts(t, sp, s2, c0, c1, c2, c3), tk, B.Lane{8n, Some{6n}, Game.South{}}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), F.work(F.Mill{Nat.add(d0, a0), p0, t0}, F.Mill{Nat.add(d1, a1), p1, t1}, F.Mill{Nat.add(d2, a2), p2, t2}, F.Mill{Nat.add(d3, a3), p3, t3}, ks, kn, ft, gt, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold), go, ra, sp, 15n, 5n, 1n, low, nap, e, road, clear, ride, ask))

def turn8(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +e4: Bool, +n4: Bool, +w4: Bool, +s4: Bool, +e6: Bool, +n6: Bool, +w6: Bool, +s6: Bool, +e7: Bool, +n7: Bool, +w7: Bool, +s7: Bool, +x: Li.Pos, +low: U32, +nap: Nat, +b9: Li.Pos, +l9: U32, +z9: Nat, +b10: Li.Pos, +l10: U32, +z10: Nat, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u9: Nat, +u10: Nat, +u: Nat, +road: Mb.Road(ra, sp, 15n, 5n), +clear: Ro.Clear(ra), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, sold}, Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u, u9, u10}, Con{8n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(8n, G.update(Some{G.Track{sp, False{}, Game.South{}, Some{6n}, False{}}}, Ro.belt(1n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 8n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, B.Sides{e4, n4, w4, s4}, B.Sides{e6, n6, w6, s6}, B.Sides{e7, n7, w7, s7}, F.Band{x, low, nap}, F.Band{b9, l9, z9}, F.Band{b10, l10, z10}, nb, done, rest, sold)))):
  (+ord, (k0, (k1, (k2, (k3, (ss, (sn, (sc, su)))))))) = good
  go8(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u9, u10, u, road, clear, On.own8(1n+f, done, rest, u0, u1, u2, u3, u, u9, u10, nap, Fs.nap_of(F.Band{b9, l9, z9}), Fs.nap_of(F.Band{b10, l10, z10}), ord), ord, k0, k1, k2, k3, ss, sn, sc, su, Sc.scrap_goes(t, sp, s2, c0, c1, c2, c3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb, tk, done, rest, sold))
