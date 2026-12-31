import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./KilnPair.bend as Pair
import ./TwoRuns.bend as Two
import ./KilnClock.bend as K

# A kiln's update in the 2x6 with two kilns, and the outlet belt between the kilns: the
# metaglass goes out in time, or the print isn't behind. Unlike a smelter, a kiln of this
# print can fill up with metaglass; the ledger below covers that.
# Written by explore/metaglass/two/oven.py.


# ---- The ledger ----
#
# m, u: u / m kiln-ticks of work are asked for so far, up to a constant. x: metaglass
# that has gone out, on the outlet belt too. mm: metaglass in the kilns. c: ticks that both crafts
# still take at most. Work is counted in 30 ticks a metaglass, so none is lost in rounding.

def Owe(+m: Nat, +u: Nat, +a: Nat, +b: Nat) -> Data:
  T.Le(Nat.add(u, Nat.mul(m, a)), Nat.mul(m, b))

def owe_to(+m: Nat, +u: Nat, +a: Nat, +b: Nat, +a1: Nat, +b1: Nat, +le: T.Le(Nat.add(a1, b), Nat.add(b1, a)), +h: Owe(m, u, a, b)) -> Owe(m, u, a1, b1):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}], [u, Nat.mul(m, a1), Nat.mul(m, b1), Nat.mul(m, a), Nat.mul(m, Nat.add(b1, a))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}], [u, Nat.mul(m, a1), Nat.mul(m, a), Nat.mul(m, Nat.add(b1, a)), Nat.mul(m, b), Nat.mul(m, Nat.add(a1, b))], (h, (Two.mul_up(m, Nat.add(a1, b), Nat.add(b1, a), le), (Two.same_r(Nat.mul(m, Nat.add(a1, b)), Nat.add(Nat.mul(m, a1), Nat.mul(m, b)), Two.split_mul(m, a1, b)), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(u, Nat.mul(m, a1)), Nat.mul(m, a)), Nat.mul(m, Nat.add(b1, a)))}, (Two.same_l(Nat.mul(m, Nat.add(b1, a)), Nat.add(Nat.mul(m, b1), Nat.mul(m, a)), Two.split_mul(m, b1, a)), Unit{})), {==})

# No more than e kiln-ticks behind, or the kilns' stock covers it.
def Debt(+m: Nat, +u: Nat, +e: Nat, +mm: Nat, +x: Nat, +c: Nat) -> Data:
  Owe(m, u, c, Nat.add(Nat.mul(30n, Nat.add(x, mm)), e))

# Every fifth tick the kilns push out what waits. q: ticks until the next such tick.
# k: so many of these ticks may pass before one must succeed; each push adds three, up to eight.
def far_off(+q: Nat, +k: Nat) -> Nat:
  Nat.add(q, Nat.mul(5n, k))

# The last item on the outlet belt has left its entrance by then. d: 1 once the belt had its visit.
def Reach(+tt: Nat, +d: Nat, +q: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(tt, 0n), T.Le(Nat.add(tt, d), Nat.add(17n, far_off(q, k)))>

# While metaglass waits, enough has gone out for the time until then.
def Room(+m: Nat, +u: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat) -> Data:
  Either<&2, &2, T.Le(mm, 0n), Owe(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n))>

# x0: metaglass that has left the print.
def Shop(+m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +c: Nat, +x0: Nat, +b: Two.Pos, +lo: U32) -> Data:
  M.Both(Two.Far_o(tt, b, lo), M.Both(Reach(tt, d, q, k), M.Both(T.Le(k, 8n), M.Both(Room(m, u, mm, q, k, Nat.add(x0, Two.size(b))), Debt(m, u, 601n, mm, Nat.add(x0, Two.size(b)), c)))))

# ---- A push ----

def short_o(open: Bool, b: Two.Pos, +tt: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +h: Two.Far_o(tt, b, lo)) -> Two.Far_o(41n, b, lo):
  match open b:
    case True{} Two.P0{}:
      (+e, +h1) = h
      (+hb, le) = h1
      (e, (hb, {==}))
    case True{} Two.P1{+p}:
      (+e, +h1) = h
      (+hb, le) = h1
      (+hp, +hl) = hb
      (29n, ((Two.at_any_o(29n, p, Two.at_in_o(e, p, hp), {==}), Two.at_any_o(29n, lo, Two.at_in_o(e, lo, hl), {==})), {==}))
    case True{} Two.P2{+p, +q}:
      (+e, +h1) = h
      (+hb, le) = h1
      (+hi, +hl) = hb
      (+hp, +hq) = hi
      (29n, (((Two.at_any_o(29n, p, Two.at_in_o(e, p, hp), {==}), Two.at_any_o(41n, q, Two.at_in_o(12n+e, q, hq), {==})), Two.at_any_o(41n, lo, Two.at_in_o(12n+e, lo, hl), {==})), {==}))
    case True{} Two.P3{p, q, r}:
      Two.is_clash(Two.Far_o(41n, Two.P3{p, q, r}, lo), c)
    case False{} b:
      Two.is_clash(Two.Far_o(41n, b, lo), c)

# n: the items on the belt before.
def Pushed(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => M.Both(Two.Far_o(t1, b1, lo), M.Both(Reach(t1, d, q, k1), M.Both(T.Le(k1, 8n), M.Both(T.Le(k, k1), M.Both(T.Le(1n, k1), M.Both(T.Le(k1, 3n+k), Two.Same(Two.size(b1), 1n+n)))))))>>

def reach_on(+t1: Nat, +tt: Nat, +d: Nat, +q: Nat, +k: Nat, +hd: T.Le(d, 1n), up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 12n+tt)>, r: Reach(tt, d, q, k)) -> T.Le(Nat.add(t1, d), Nat.add(17n, far_off(q, 3n+k))):
  match up r:
    case Inl{+a} r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{3n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q, k], (a, (hd, Unit{})), {==})
    case Inr{+a} Inl{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{3n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q, k, tt], (a, (z, (hd, Unit{}))), {==})
    case Inr{+a} Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{3n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{4n}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}}], [t1, d, q, k, tt], (a, (z, Unit{})), {==})

def reach_far(+t1: Nat, +d: Nat, +q: Nat, +hd: T.Le(d, 1n), up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 53n)>) -> T.Le(Nat.add(t1, d), Nat.add(17n, far_off(q, 8n))):
  match up:
    case Inl{+a}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.K{8n}}}}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q], (a, (hd, Unit{})), {==})
    case Inr{+a}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.K{8n}}}}}, [T.Claim{T.V{0n}, T.K{53n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q], (a, (hd, Unit{})), {==})

def same_eq(+a: Nat, +b: Nat, +e: {a == b : Nat}) -> Two.Same(a, b):
  (A.le_of_eq(a, b, e), A.le_of_eq(b, a, Equal.sym(Nat, a, b, e)))

def pushed_near(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Two.Pos, +lo: U32, +tt: Nat, +hd: T.Le(d, 1n), +low: T.Le(k, 5n), +r: Reach(tt, d, q, k), +nw: Two.Newest_o(tt, n, b1, lo)) -> Pushed(q, k, d, n, b1, lo):
  (+t1, +n1) = nw
  (+hb, +n2) = n1
  (far, +n3) = n2
  (more, +n4) = n3
  (+up, +sz) = n4
  (3n+k, (t1, (hb, (Inr{reach_on(t1, tt, d, q, k, hd, up, r)}, (low, (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{0n}}}, [], [k], Unit{}, {==}), ({==}, (A.le_refl(k), same_eq(Two.size(b1), 1n+n, sz)))))))))

def pushed_far(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Two.Pos, +lo: U32, +hd: T.Le(d, 1n), +k8: T.Le(k, 8n), +high: T.Le(6n, k), +nw: Two.Newest_o(41n, n, b1, lo)) -> Pushed(q, k, d, n, b1, lo):
  (+t1, +n1) = nw
  (+hb, +n2) = n1
  (far, +n3) = n2
  (more, +n4) = n3
  (+up, +sz) = n4
  (8n, (t1, (hb, (Inr{reach_far(t1, d, q, hd, up)}, ({==}, (k8, ({==}, (T.lin(T.Claim{T.K{8n}, T.Plus{T.K{3n}, T.V{0n}}}, [T.Claim{T.K{6n}, T.V{0n}}], [k], (high, Unit{}), {==}), same_eq(Two.size(b1), 1n+n, sz)))))))))

def push_ok.if(near: Bool, +open: Bool, +b: Two.Pos, +y: U32, +ty: T.Below(y, M.one()), +tt: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +q: Nat, +k: Nat, +e: {Nat.is_le(k, 5n) == near : Bool}, +d: Nat, +hd: T.Le(d, 1n), +k8: T.Le(k, 8n),
  +h: Two.Far_o(tt, b, lo), +r: Reach(tt, d, q, k)) -> Pushed(q, k, d, Two.size(b), Two.pushed(b, y), lo):
  match near:
    case True{}:
      pushed_near(q, k, d, Two.size(b), Two.pushed(b, y), lo, tt, hd, e, r, Two.newest_o(open, b, y, ty, tt, lo, c, h))
    case False{}:
      pushed_far(q, k, d, Two.size(b), Two.pushed(b, y), lo, hd, k8, A.succ_le_of_lt(5n, k, A.lt_of_le_false(k, 5n, e)), Two.newest_o(open, b, y, ty, 41n, lo, c, short_o(open, b, tt, lo, c, h)))

def push_ok(+open: Bool, +b: Two.Pos, +y: U32, +ty: T.Below(y, M.one()), +tt: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +q: Nat, +k: Nat, +d: Nat, +hd: T.Le(d, 1n), +k8: T.Le(k, 8n),
  +h: Two.Far_o(tt, b, lo), +r: Reach(tt, d, q, k)) -> Pushed(q, k, d, Two.size(b), Two.pushed(b, y), lo):
  push_ok.if(Nat.is_le(k, 5n), open, b, y, ty, tt, lo, c, q, k, {==}, d, hd, k8, h, r)

# mm: metaglass in the kilns before and after; x, x1: gone out before and after.
def room_push(+m: Nat, +u: Nat, +mm: Nat, +m2: Nat, +q: Nat, +k: Nat, +k1: Nat, +x: Nat, +x1: Nat, +le: T.Le(m2, mm), +up: T.Le(k1, 3n+k), +one_: T.Le(1n+x, x1), h: Room(m, u, mm, q, k, x)) -> Room(m, u, m2, q, k1, x1):
  match h:
    case Inl{+a}:
      Inl{A.le_trans(m2, mm, 0n, le, a)}
    case Inr{+a}:
      Inr{owe_to(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n), Nat.mul(2n, far_off(q, k1)), Nat.add(Nat.mul(30n, x1), 717n),
        T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.Times{30n, T.V{2n}}, T.K{717n}}}, T.Plus{T.Plus{T.Times{30n, T.V{3n}}, T.K{717n}}, T.Times{2n, T.Plus{T.V{0n}, T.Times{5n, T.V{4n}}}}}}, [T.Claim{T.Plus{T.Times{10n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.Plus{T.Plus{T.Times{29n, T.V{3n}}, T.Times{10n, T.V{4n}}}, T.K{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [q, k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.Plus{T.Plus{T.Times{29n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.Plus{T.Plus{T.Times{27n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.Plus{T.Plus{T.Times{27n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{3n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.Plus{T.Plus{T.Times{25n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{5n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.Plus{T.Plus{T.Times{25n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{5n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.Plus{T.Plus{T.Times{23n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{7n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.Plus{T.Plus{T.Times{23n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{7n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.Plus{T.Plus{T.Times{21n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{9n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.Plus{T.Plus{T.Times{21n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{9n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Plus{T.Plus{T.Times{19n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{11n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Plus{T.Plus{T.Times{19n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{11n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Plus{T.Plus{T.Times{17n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{13n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Plus{T.Plus{T.Times{17n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{13n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Plus{T.Plus{T.Times{15n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{15n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Plus{T.Plus{T.Times{15n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{15n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Plus{T.Plus{T.Times{13n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{17n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Plus{T.Plus{T.Times{13n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{17n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Plus{T.Plus{T.Times{11n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{19n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Plus{T.Plus{T.Times{11n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{19n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Plus{T.Plus{T.Times{9n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{21n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Plus{T.Plus{T.Times{9n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{21n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Plus{T.Plus{T.Times{7n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{23n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Plus{T.Plus{T.Times{7n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{23n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Plus{T.Plus{T.Times{5n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{25n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Plus{T.Plus{T.Times{5n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{25n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Plus{T.Plus{T.Times{3n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{27n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Plus{T.Plus{T.Times{3n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.K{27n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{10n, T.V{3n}}}, T.K{29n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{10n, T.V{3n}}}, T.K{29n}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{3n}}, T.K{27n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [k1, x, x1, k], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.K{27n}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.K{21n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}], [k1, k], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.K{21n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.K{15n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}], [k1, k], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.K{15n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.K{9n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}], [k1, k], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.K{9n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.K{3n}, T.V{1n}}}], [k1, k], (up, (up, (up, Unit{}))), {==}) : T.Le(Nat.mul(3n, k1), Nat.add(Nat.mul(3n, k), 9n))}, (up, (up, Unit{}))), {==}) : T.Le(Nat.mul(5n, k1), Nat.add(Nat.mul(5n, k), 15n))}, (up, (up, Unit{}))), {==}) : T.Le(Nat.mul(7n, k1), Nat.add(Nat.mul(7n, k), 21n))}, (up, (up, Unit{}))), {==}) : T.Le(Nat.mul(9n, k1), Nat.add(Nat.mul(9n, k), 27n))}, (up, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), x), Nat.add(Nat.add(x1, Nat.mul(10n, k)), 29n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(3n, x)), Nat.add(Nat.add(Nat.mul(3n, x1), Nat.mul(10n, k)), 27n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(5n, x)), Nat.add(Nat.add(Nat.mul(5n, x1), Nat.mul(10n, k)), 25n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(7n, x)), Nat.add(Nat.add(Nat.mul(7n, x1), Nat.mul(10n, k)), 23n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(9n, x)), Nat.add(Nat.add(Nat.mul(9n, x1), Nat.mul(10n, k)), 21n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(11n, x)), Nat.add(Nat.add(Nat.mul(11n, x1), Nat.mul(10n, k)), 19n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(13n, x)), Nat.add(Nat.add(Nat.mul(13n, x1), Nat.mul(10n, k)), 17n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(15n, x)), Nat.add(Nat.add(Nat.mul(15n, x1), Nat.mul(10n, k)), 15n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(17n, x)), Nat.add(Nat.add(Nat.mul(17n, x1), Nat.mul(10n, k)), 13n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(19n, x)), Nat.add(Nat.add(Nat.mul(19n, x1), Nat.mul(10n, k)), 11n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(21n, x)), Nat.add(Nat.add(Nat.mul(21n, x1), Nat.mul(10n, k)), 9n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(23n, x)), Nat.add(Nat.add(Nat.mul(23n, x1), Nat.mul(10n, k)), 7n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(25n, x)), Nat.add(Nat.add(Nat.mul(25n, x1), Nat.mul(10n, k)), 5n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(27n, x)), Nat.add(Nat.add(Nat.mul(27n, x1), Nat.mul(10n, k)), 3n))}, (one_, (one_, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, k1), Nat.mul(29n, x)), Nat.add(Nat.add(Nat.mul(29n, x1), Nat.mul(10n, k)), 1n))}, (one_, Unit{})), {==}), a)}

# ---- A kiln's update ----
#
# It has a lead, s sand, m1 metaglass and c ticks to go at most; mm, cc: the other's metaglass and ticks.

# r: crafts that ended. w: ticks of work done, two if the craft ended early.
def Work(+t: M.Timing, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +p1: U32, +c1: Nat, +w: Nat) -> Data:
  M.Both(K.Clk(t, c1, p1), M.Both(T.Le(w, 2n), Sigma<&2, &2, Nat, +r => M.Both(Two.Same(Nat.add(a1, r), a), M.Both(Two.Same(Nat.add(s1, r), s), M.Both(Two.Same(Nat.add(g, r), g1), Two.Same(Nat.add(Nat.mul(30n, r), c), Nat.add(w, c1)))))>))

# It worked; or the power isn't on, lead or sand is out, or the kilns are full.
def Why(+warm: Bool, +a: Nat, +s: Nat, +w: Nat, full: Data) -> Data:
  Either<&2, &2, T.Le(1n, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), Either<&2, &2, T.Le(s, 0n), full>>>>

# In a tick in which the kilns push out what waits, none waits in vain.
def Due(due: Bool, +m1: Nat, +k1: Nat) -> Data:
  match due:
    case True{}:
      Either<&2, &2, T.Le(1n, k1), T.Le(m1, 0n)>
    case False{}:
      Unit

def Baked(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +due: Bool, o: Two.Ov) -> Data:
  match o:
    case Two.Ov{+a1, +s1, +m1, +p1, tn, +b1, +no1, +todo1}:
      Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +w =>
        M.Both(Work(t, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(m1, Two.size(b1)), p1, c1, w), M.Both(Why(warm, a1, s1, w, Debt(m, u, 599n, Nat.add(m1, mm), Nat.add(x0, Two.size(b1)), Nat.add(c1, cc))),
          M.Both(Shop(m, u, q, k1, d, t1, Nat.add(m1, mm), Nat.add(c1, cc), x0, b1, lo), M.Both(T.Le(k, k1), M.Both(Due(due, m1, k1), Two.Woken(b, no, todo, b1, no1, todo1))))))>>>>

def room_craft(+m: Nat, +u: Nat, +mi: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, +cc: Nat, +q4: T.Le(q, 4n), +k8: T.Le(k, 8n), +debt: Debt(m, u, 601n, Nat.add(1n+mi, mm), x, Nat.add(29n, cc)), h: Room(m, u, Nat.add(mi, mm), q, k, x)) ->
    Room(m, u, Nat.add(1n+mi, mm), q, k, x):
  match h:
    case Inl{+z}:
      Inr{owe_to(m, u, Nat.add(29n, cc), Nat.add(Nat.mul(30n, Nat.add(x, Nat.add(1n+mi, mm))), 601n), Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n),
        T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.Times{30n, T.Plus{T.V{2n}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}}}, T.K{601n}}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.K{717n}}, T.Plus{T.K{29n}, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Times{30n, T.V{3n}}}, T.Times{30n, T.V{4n}}}, T.K{80n}}, T.Claim{T.V{1n}, T.K{8n}}], [q, k, x, mi, mm, cc], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{80n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{64n}}, T.Claim{T.V{1n}, T.K{8n}}, T.Claim{T.V{1n}, T.K{8n}}], [q, k, mi, mm], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{64n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{48n}}, T.Claim{T.V{1n}, T.K{8n}}, T.Claim{T.V{1n}, T.K{8n}}], [q, k, mi, mm], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{48n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{32n}}, T.Claim{T.V{1n}, T.K{8n}}, T.Claim{T.V{1n}, T.K{8n}}], [q, k, mi, mm], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{32n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{16n}}, T.Claim{T.V{1n}, T.K{8n}}, T.Claim{T.V{1n}, T.K{8n}}], [q, k, mi, mm], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{16n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{4n}}, T.Claim{T.V{0n}, T.K{4n}}, T.Claim{T.V{1n}, T.K{8n}}], [q, k, mi, mm], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.K{4n}}, [T.Claim{T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.K{0n}}, T.Claim{T.V{0n}, T.K{4n}}], [q, mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], ({T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(3n, mi), Nat.mul(3n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(5n, mi), Nat.mul(5n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(7n, mi), Nat.mul(7n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, mi), Nat.mul(9n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(11n, mi), Nat.mul(11n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(13n, mi), Nat.mul(13n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, mi), Nat.mul(15n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(17n, mi), Nat.mul(17n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(19n, mi), Nat.mul(19n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, mi), Nat.mul(21n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(23n, mi), Nat.mul(23n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(25n, mi), Nat.mul(25n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, mi), Nat.mul(27n, mm)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(29n, mi), Nat.mul(29n, mm)), 0n)}, (z, (q4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(q, Nat.mul(30n, mi)), Nat.mul(30n, mm)), 4n)}, (q4, (k8, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(2n, q), k), Nat.mul(30n, mi)), Nat.mul(30n, mm)), 16n)}, (k8, (k8, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(2n, q), Nat.mul(3n, k)), Nat.mul(30n, mi)), Nat.mul(30n, mm)), 32n)}, (k8, (k8, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(2n, q), Nat.mul(5n, k)), Nat.mul(30n, mi)), Nat.mul(30n, mm)), 48n)}, (k8, (k8, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(2n, q), Nat.mul(7n, k)), Nat.mul(30n, mi)), Nat.mul(30n, mm)), 64n)}, (k8, (k8, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(2n, q), Nat.mul(9n, k)), Nat.mul(30n, mi)), Nat.mul(30n, mm)), 80n)}, (k8, Unit{})), {==}), debt)}
    case Inr{+a}:
      Inr{a}

def one_same(+a: Nat) -> Two.Same(Nat.add(a, 1n), 1n+a):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.V{0n}}}, [], [a], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [a], Unit{}, {==}))

def craft_same(+c: Nat) -> Two.Same(Nat.add(Nat.mul(30n, 1n), c), Nat.add(1n+c, 29n)):
  (T.lin(T.Claim{T.Plus{T.Times{30n, T.K{1n}}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{29n}}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{29n}}, T.Plus{T.Times{30n, T.K{1n}}, T.V{0n}}}, [], [c], Unit{}, {==}))

def crafted_in(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +p1: U32, +i: Nat, +b1: Two.Pos, +cl: K.Clk(t, 29n, p1), +c1: T.Le(c, 1n), +room: Room(m, u, Nat.add(mi, mm), q, k, Nat.add(x0, Two.size(b))), +debt: Debt(m, u, 601n, Nat.add(mi, mm), Nat.add(x0, Two.size(b)), Nat.add(c, cc)), +ps: Pushed(q, k, d, Two.size(b), b1, lo)) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, 1n+a, 1n+s, mi, c, b, no, todo, lo, False{}, Two.Ov{a, s, mi, p1, i, b1, 0n, M.wake(Nat.is_eq(no, 60n), 3n, todo)}):
  (+k1, +j1) = ps
  (+t1, +j2) = j1
  (+far, +j3) = j2
  (+reach, +j4) = j3
  (+top, +j5) = j4
  (+more, +j6) = j5
  (one_, +j7) = j6
  (+up, +sz) = j7
  (+s1, +s2) = sz
  (k1, (t1, (29n, (1n+c, ((cl, (c1, (1n, (one_same(a), (one_same(s),
      ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [mi, Two.size(b), Two.size(b1)], (s2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [mi, Two.size(b1), Two.size(b)], (s1, Unit{}), {==})), craft_same(c))))))), (Inl{A.zero_le(c)},
    ((far, (reach, (top, (room_push(m, u, Nat.add(mi, mm), Nat.add(mi, mm), q, k, k1, Nat.add(x0, Two.size(b)), Nat.add(x0, Two.size(b1)), A.le_refl(Nat.add(mi, mm)), up, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [x0, Two.size(b), Two.size(b1)], (s2, Unit{}), {==}), room),
        owe_to(m, u, Nat.add(c, cc), Nat.add(Nat.mul(30n, Nat.add(Nat.add(x0, Two.size(b)), Nat.add(mi, mm))), 601n), Nat.add(29n, cc), Nat.add(Nat.mul(30n, Nat.add(Nat.add(x0, Two.size(b1)), Nat.add(mi, mm))), 601n),
          T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.V{0n}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.K{601n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.V{3n}}}, T.K{601n}}, T.Plus{T.V{5n}, T.V{0n}}}}, [T.Claim{T.Plus{T.Times{29n, T.V{2n}}, T.K{29n}}, T.Times{29n, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{4n}}], [cc, x0, Two.size(b), Nat.add(mi, mm), Two.size(b1), c], ({T.lin(T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.K{29n}}, T.Times{29n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.K{27n}}, T.Times{27n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.K{27n}}, T.Times{27n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.K{25n}}, T.Times{25n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.K{25n}}, T.Times{25n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.K{23n}}, T.Times{23n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.K{23n}}, T.Times{23n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.K{21n}}, T.Times{21n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.K{21n}}, T.Times{21n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.K{19n}}, T.Times{19n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.K{19n}}, T.Times{19n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.K{17n}}, T.Times{17n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.K{17n}}, T.Times{17n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.K{15n}}, T.Times{15n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.K{15n}}, T.Times{15n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.K{13n}}, T.Times{13n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.K{13n}}, T.Times{13n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.K{11n}}, T.Times{11n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.K{11n}}, T.Times{11n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.K{9n}}, T.Times{9n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.K{9n}}, T.Times{9n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.K{7n}}, T.Times{7n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.K{7n}}, T.Times{7n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.K{5n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.K{5n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.K{3n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], ({T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.K{3n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [Two.size(b), Two.size(b1)], (s2, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(3n, Two.size(b)), 3n), Nat.mul(3n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(5n, Two.size(b)), 5n), Nat.mul(5n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(7n, Two.size(b)), 7n), Nat.mul(7n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, Two.size(b)), 9n), Nat.mul(9n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(11n, Two.size(b)), 11n), Nat.mul(11n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(13n, Two.size(b)), 13n), Nat.mul(13n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, Two.size(b)), 15n), Nat.mul(15n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(17n, Two.size(b)), 17n), Nat.mul(17n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(19n, Two.size(b)), 19n), Nat.mul(19n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, Two.size(b)), 21n), Nat.mul(21n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(23n, Two.size(b)), 23n), Nat.mul(23n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(25n, Two.size(b)), 25n), Nat.mul(25n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, Two.size(b)), 27n), Nat.mul(27n, Two.size(b1)))}, (s2, (s2, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(29n, Two.size(b)), 29n), Nat.mul(29n, Two.size(b1)))}, (s2, Unit{})), {==}), debt))))), (more, (Unit{}, Inr{({==}, {==})})))))))))

def crafted_ok(x: Maybe<&2, Two.Hit>, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +p1: U32, +tn: Nat, +cl: K.Clk(t, 29n, p1), +c1: T.Le(c, 1n), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +sh: Shop(m, u, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo), +ch: Two.Chosen(Two.can(U32.is_le(M.gap(), lo), b), x)) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, 1n+a, 1n+s, mi, c, b, no, todo, lo, False{}, Two.mcrafted(x, a, s, mi, p1, tn, b, no, todo)):
  match x:
    case None{}:
      (+far, +h1) = sh
      (+reach, +h2) = h1
      (+k8, +h3) = h2
      (+room, +debt) = h3
      +debt1 = {owe_to(m, u, Nat.add(c, cc), Nat.add(Nat.mul(30n, Nat.add(Nat.add(x0, Two.size(b)), Nat.add(mi, mm))), 601n), Nat.add(29n, cc), Nat.add(Nat.mul(30n, Nat.add(Nat.add(x0, Two.size(b)), Nat.add(1n+mi, mm))), 601n),
        T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.V{0n}}, T.Plus{T.Times{30n, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{601n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}, T.K{601n}}, T.Plus{T.V{4n}, T.V{0n}}}}, [], [cc, Nat.add(x0, Two.size(b)), mi, mm, c], Unit{}, {==}), debt) : Debt(m, u, 601n, Nat.add(1n+mi, mm), Nat.add(x0, Two.size(b)), Nat.add(29n, cc))}
      (k, (tt, (29n, (1n+c, ((cl, (c1, (1n, (one_same(a), (one_same(s),
          ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, [], [mi, Two.size(b)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}}, [], [mi, Two.size(b)], Unit{}, {==})), craft_same(c))))))), (Inl{A.zero_le(c)},
        ((far, (reach, (k8, (room_craft(m, u, mi, mm, q, k, Nat.add(x0, Two.size(b)), cc, q4, k8, debt1, room), debt1)))), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))})))))))))
    case Some{Two.Hit{i, +y}}:
      (+far, +h1) = sh
      (+reach, +h2) = h1
      (+k8, +h3) = h2
      (+room, +debt) = h3
      (+cn, +ty) = ch
      crafted_in(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, p1, i, Two.pushed(b, y), cl, c1, room, debt, push_ok(U32.is_le(M.gap(), lo), b, y, ty, tt, lo, cn, q, k, d, hd, k8, far, reach))

def none_same(+a: Nat) -> Two.Same(Nat.add(a, 0n), a):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [a], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, [], [a], Unit{}, {==}))

# No craft ends: r is 0.
def same_oven(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +cl: K.Clk(t, c1, p1), +w2: T.Le(w, 2n), +cw: Two.Same(c, Nat.add(w, c1)), +sh: Shop(m, u, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo),
  +why: Why(warm, a, s, w, Debt(m, u, 599n, Nat.add(mi, mm), Nat.add(x0, Two.size(b)), Nat.add(c1, cc)))) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, False{}, Two.Ov{a, s, mi, p1, tn, b, no, todo}):
  (+cw1, +cw2) = cw
  (+far, +h1) = sh
  (+reach, +h2) = h1
  (+k8, +h3) = h2
  (+room, +debt) = h3
  (k, (tt, (c1, (w, ((cl, (w2, (0n, (none_same(a), (none_same(s), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Plus{T.V{0n}, T.V{1n}}}, [], [mi, Two.size(b)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, [], [mi, Two.size(b)], Unit{}, {==})),
      (T.lin(T.Claim{T.Plus{T.Times{30n, T.K{0n}}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [c, w, c1], (cw1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{30n, T.K{0n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [w, c1, c], (cw2, Unit{}), {==})))))))), (why,
    ((far, (reach, (k8, (room, owe_to(m, u, Nat.add(c, cc), Nat.add(Nat.mul(30n, Nat.add(Nat.add(x0, Two.size(b)), Nat.add(mi, mm))), 601n), Nat.add(c1, cc), Nat.add(Nat.mul(30n, Nat.add(Nat.add(x0, Two.size(b)), Nat.add(mi, mm))), 601n),
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{30n, T.Plus{T.V{2n}, T.V{3n}}}, T.K{601n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.V{2n}, T.V{3n}}}, T.K{601n}}, T.Plus{T.V{4n}, T.V{1n}}}}, [T.Claim{T.Plus{T.V{5n}, T.V{0n}}, T.V{4n}}], [c1, cc, Nat.add(x0, Two.size(b)), Nat.add(mi, mm), c, w], (cw2, Unit{}), {==}), debt))))), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))})))))))))

def pred_same(c: Nat, +h: T.Le(1n, c)) -> Two.Same(c, Nat.add(1n, A.pred(c))):
  match c:
    case 0n:
      Two.is_clash(Two.Same(0n, 1n), h)
    case 1n+(+c):
      (A.le_refl(c), A.le_refl(c))

# A tick of work: b says that the craft isn't done.
def Stepped(+t: M.Timing, +c: Nat, +p: U32, b: Bool) -> Data:
  match b:
    case True{}:
      K.On(t, c, p)
    case False{}:
      K.Over(t, c, p)

def stepped(b: Bool, +t: M.Timing, +c: Nat, +p: U32, +cl: K.Clk(t, c, p), +e: {U32.is_lt(K.step_of(t, p), K.full_of(t)) == b : Bool}) -> Stepped(t, c, p, b):
  match b:
    case True{}:
      K.clk_on(t, c, p, cl, e)
    case False{}:
      K.clk_over(t, c, p, cl, e)

def heat_ok(b: Bool, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +p: U32, +c: Nat, +b1: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +st: Stepped(t, c, p, b), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +sh: Shop(m, u, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b1, lo)) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, 1n+a, 1n+s, mi, c, b1, no, todo, lo, False{}, Pair.mheat(b, a, s, mi, K.step_of(t, p), K.full_of(t), tn, two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b1, no, todo)):
  match b:
    case True{}:
      (+cl, +one_) = st
      same_oven(t, warm, m, u, q, k, d, tt, mm, cc, x0, 1n+a, 1n+s, mi, c, b1, no, todo, lo, M.within(K.step_of(t, p)), tn, A.pred(c), 1n, cl, {==}, pred_same(c, one_), sh, Inl{{==}})
    case False{}:
      (+cl, +c1) = st
      crafted_ok(Two.offered(two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b1), t, warm, m, u, q, k, d, tt, mm, cc, x0, a, s, mi, c, b1, no, todo, lo, M.within((K.step_of(t, p) - K.full_of(t) : U32)), tn, cl, c1, hd, q4, sh,
        Two.chosen_ok(two, e1, tn, Two.can(U32.is_le(M.gap(), lo), b1), Two.can(U32.is_lt(M.side_gap(), lo), b1), Two.implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b1, {==}, {==})))

def full_of_glass(+m: Nat, +u: Nat, +mi: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, +c: Nat, +cc: Nat, +c29: T.Le(c, 29n), +cc29: T.Le(cc, 29n), +ten: T.Le(10n, mi), h: Room(m, u, Nat.add(mi, mm), q, k, x)) -> Debt(m, u, 599n, Nat.add(mi, mm), x, Nat.add(c, cc)):
  match h:
    case Inl{+z}:
      Two.is_clash(Debt(m, u, 599n, Nat.add(mi, mm), x, Nat.add(c, cc)), T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}], [mi, mm], (ten, (z, Unit{})), {==}))
    case Inr{+a}:
      owe_to(m, u, Nat.mul(2n, far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n), Nat.add(c, cc), Nat.add(Nat.mul(30n, Nat.add(x, Nat.add(mi, mm))), 599n),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.K{717n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.K{599n}}, T.Times{2n, T.Plus{T.V{5n}, T.Times{5n, T.V{6n}}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{112n}}, T.Times{17n, T.V{3n}}}, T.Claim{T.K{10n}, T.V{3n}}], [c, cc, x, mi, mm, q, k], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{112n}}, T.Times{17n, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{92n}}, T.Times{15n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{92n}}, T.Times{15n, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{72n}}, T.Times{13n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{72n}}, T.Times{13n, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{52n}}, T.Times{11n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{52n}}, T.Times{11n, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{32n}}, T.Times{9n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{32n}}, T.Times{9n, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{12n}}, T.Times{7n, T.V{2n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{12n}}, T.Times{7n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{5n, T.V{2n}}, T.K{8n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{5n, T.V{2n}}, T.K{8n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{3n, T.V{2n}}, T.K{28n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{3n, T.V{2n}}, T.K{28n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{48n}}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{48n}}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{29n}}, T.Claim{T.K{10n}, T.V{2n}}], [c, cc, mi], (c29, (cc29, (ten, Unit{}))), {==}) : T.Le(Nat.add(c, cc), Nat.add(mi, 48n))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(c, cc), Nat.add(Nat.mul(3n, mi), 28n))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(c, cc), Nat.add(Nat.mul(5n, mi), 8n))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, cc), 12n), Nat.mul(7n, mi))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, cc), 32n), Nat.mul(9n, mi))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, cc), 52n), Nat.mul(11n, mi))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, cc), 72n), Nat.mul(13n, mi))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, cc), 92n), Nat.mul(15n, mi))}, (ten, (ten, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, cc), 112n), Nat.mul(17n, mi))}, (ten, Unit{})), {==}), a)

def ten_at(b: Bool, +mi: Nat, +e: M.No(Nat.is_lt(mi, 10n)), +f: {Nat.is_le(10n, mi) == b : Bool}) -> T.Le(10n, mi):
  match b:
    case True{}:
      f
    case False{}:
      Two.is_clash(T.Le(10n, mi), Equal.trans(Bool, False{}, Nat.is_lt(mi, 10n), True{}, Equal.sym(Bool, Nat.is_lt(mi, 10n), False{}, e), A.lt_of_le_false(10n, mi, f)))

def ten_of(b: Bool, +mi: Nat, +e: {Nat.is_lt(mi, 10n) == b : Bool}, +no: M.No(b)) -> T.Le(10n, mi):
  match b:
    case True{}:
      Two.is_clash(T.Le(10n, mi), Equal.sym(Bool, True{}, False{}, no))
    case False{}:
      ten_at(Nat.is_le(10n, mi), mi, e, {==})

def not_ready(warm: Bool, +mi: Nat, +e: M.No(warm && Nat.is_lt(mi, 10n))) -> Either<&2, &2, M.No(warm), T.Le(10n, mi)>:
  match warm:
    case True{}:
      Inr{ten_of(Nat.is_lt(mi, 10n), mi, {==}, e)}
    case False{}:
      Inl{{==}}

def room_in(+m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +c: Nat, +x0: Nat, +b: Two.Pos, +lo: U32, +sh: Shop(m, u, q, k, d, tt, mm, c, x0, b, lo)) -> Room(m, u, mm, q, k, Nat.add(x0, Two.size(b))):
  (far, +h1) = sh
  (reach, +h2) = h1
  (k8, +h3) = h2
  (+room, debt) = h3
  room

def cook_ok.no(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +p: U32, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat,
  +cl: K.Clk(t, c, p), +c29: T.Le(cc, 29n), +sh: Shop(m, u, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo), n: Either<&2, &2, M.No(warm), T.Le(10n, mi)>) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, False{}, Two.Ov{a, s, mi, p, tn, b, no, todo}):
  match n:
    case Inl{+z}:
      same_oven(t, warm, m, u, q, k, d, tt, mm, cc, x0, a, s, mi, c, b, no, todo, lo, p, tn, c, 0n, cl, {==}, (A.le_refl(c), A.le_refl(c)), sh, Inr{Inl{z}})
    case Inr{+z}:
      same_oven(t, warm, m, u, q, k, d, tt, mm, cc, x0, a, s, mi, c, b, no, todo, lo, p, tn, c, 0n, cl, {==}, (A.le_refl(c), A.le_refl(c)), sh,
        Inr{Inr{Inr{Inr{full_of_glass(m, u, mi, mm, q, k, Nat.add(x0, Two.size(b)), c, cc, K.clk_le(t, c, p, cl), c29, z, room_in(m, u, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo, sh))}}}})

def cook_ok(r: Bool, a: Nat, s: Nat, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +mi: Nat, +p: U32, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +cl: K.Clk(t, c, p), +e: {(warm && Nat.is_lt(mi, 10n)) == r : Bool}, +c29: T.Le(cc, 29n), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +sh: Shop(m, u, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo)) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, False{}, Pair.mcook(r, a, s, mi, p, tn, K.gain_of(t), K.full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  match r a s:
    case True{} 1n+(+a) 1n+(+s):
      heat_ok(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, warm, m, u, q, k, d, tt, mm, cc, x0, a, s, mi, p, c, b, no, todo, lo, tn, two, e1, stepped(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, c, p, cl, {==}), hd, q4, sh)
    case True{} 0n +s:
      same_oven(t, warm, m, u, q, k, d, tt, mm, cc, x0, 0n, s, mi, c, b, no, todo, lo, p, tn, c, 0n, cl, {==}, (A.le_refl(c), A.le_refl(c)), sh, Inr{Inr{Inl{{==}}}})
    case True{} 1n+(+a) 0n:
      same_oven(t, warm, m, u, q, k, d, tt, mm, cc, x0, 1n+a, 0n, mi, c, b, no, todo, lo, p, tn, c, 0n, cl, {==}, (A.le_refl(c), A.le_refl(c)), sh, Inr{Inr{Inr{Inl{{==}}}}})
    case False{} +a +s:
      cook_ok.no(t, warm, m, u, q, k, d, tt, mm, cc, x0, a, s, mi, p, c, b, no, todo, lo, tn, cl, c29, sh, not_ready(warm, mi, e))

# ---- The kiln pushes out what waits ----

def due_shut.of(k: Nat, +h: T.Le(1n, Nat.mul(5n, k))) -> T.Le(1n, k):
  match k:
    case 0n:
      Two.is_clash(T.Le(1n, 0n), h)
    case 1n+k:
      A.zero_le(k)

def due_shut(+tt: Nat, +d: Nat, +q: Nat, +k: Nat, +q0: T.Le(q, 0n), +far: T.Le(18n, tt), r: Reach(tt, d, q, k)) -> T.Le(1n, k):
  match r:
    case Inl{+z}:
      Two.is_clash(T.Le(1n, k), A.le_trans(18n, tt, 0n, far, z))
    case Inr{+z}:
      due_shut.of(k, T.lin(T.Claim{T.K{1n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{18n}, T.V{1n}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.V{0n}}}}}], [k, tt, q, d], (far, (q0, (z, Unit{}))), {==}))

def debt_on(+m: Nat, +u: Nat, +e: Nat, +mm: Nat, +m2: Nat, +x: Nat, +x1: Nat, +c: Nat, +le: T.Le(Nat.add(x, mm), Nat.add(x1, m2)), +h: Debt(m, u, e, mm, x, c)) -> Debt(m, u, e, m2, x1, c):
  owe_to(m, u, c, Nat.add(Nat.mul(30n, Nat.add(x, mm)), e), c, Nat.add(Nat.mul(30n, Nat.add(x1, m2)), e),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{30n, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.V{4n}, T.V{5n}}}, T.V{3n}}, T.V{0n}}}, [T.Claim{T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.Plus{T.Times{29n, T.V{4n}}, T.Times{29n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{4n}, T.V{5n}}}], [c, x, mm, e, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{29n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.Plus{T.Times{29n, T.V{2n}}, T.Times{29n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.Plus{T.Times{27n, T.V{2n}}, T.Times{27n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.Plus{T.Times{27n, T.V{2n}}, T.Times{27n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.Plus{T.Times{25n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{25n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.Plus{T.Times{25n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.Plus{T.Times{23n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{23n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.Plus{T.Times{23n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.Plus{T.Times{21n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.Plus{T.Times{21n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Plus{T.Times{19n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{19n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Plus{T.Times{19n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Plus{T.Times{17n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.Plus{T.Times{17n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{13n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.Plus{T.Times{13n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Plus{T.Times{11n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{11n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.Plus{T.Times{11n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Plus{T.Times{9n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.Plus{T.Times{9n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Plus{T.Times{7n, T.V{2n}}, T.Times{7n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Plus{T.Times{7n, T.V{2n}}, T.Times{7n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Plus{T.Times{5n, T.V{2n}}, T.Times{5n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Plus{T.Times{5n, T.V{2n}}, T.Times{5n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Plus{T.Times{3n, T.V{2n}}, T.Times{3n, T.V{3n}}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], ({T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Plus{T.Times{3n, T.V{2n}}, T.Times{3n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [x, mm, x1, m2], (le, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(3n, x), Nat.mul(3n, mm)), Nat.add(Nat.mul(3n, x1), Nat.mul(3n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(5n, x), Nat.mul(5n, mm)), Nat.add(Nat.mul(5n, x1), Nat.mul(5n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(7n, x), Nat.mul(7n, mm)), Nat.add(Nat.mul(7n, x1), Nat.mul(7n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, x), Nat.mul(9n, mm)), Nat.add(Nat.mul(9n, x1), Nat.mul(9n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(11n, x), Nat.mul(11n, mm)), Nat.add(Nat.mul(11n, x1), Nat.mul(11n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(13n, x), Nat.mul(13n, mm)), Nat.add(Nat.mul(13n, x1), Nat.mul(13n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, x), Nat.mul(15n, mm)), Nat.add(Nat.mul(15n, x1), Nat.mul(15n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(17n, x), Nat.mul(17n, mm)), Nat.add(Nat.mul(17n, x1), Nat.mul(17n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(19n, x), Nat.mul(19n, mm)), Nat.add(Nat.mul(19n, x1), Nat.mul(19n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, x), Nat.mul(21n, mm)), Nat.add(Nat.mul(21n, x1), Nat.mul(21n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(23n, x), Nat.mul(23n, mm)), Nat.add(Nat.mul(23n, x1), Nat.mul(23n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(25n, x), Nat.mul(25n, mm)), Nat.add(Nat.mul(25n, x1), Nat.mul(25n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, x), Nat.mul(27n, mm)), Nat.add(Nat.mul(27n, x1), Nat.mul(27n, m2)))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(29n, x), Nat.mul(29n, mm)), Nat.add(Nat.mul(29n, x1), Nat.mul(29n, m2)))}, (le, Unit{})), {==}), h)

def why_push(+warm: Bool, +m: Nat, +u: Nat, +a: Nat, +s: Nat, +w: Nat, +mm: Nat, +m2: Nat, +x: Nat, +x1: Nat, +c: Nat, +le: T.Le(Nat.add(x, mm), Nat.add(x1, m2)), h: Why(warm, a, s, w, Debt(m, u, 599n, mm, x, c))) -> Why(warm, a, s, w, Debt(m, u, 599n, m2, x1, c)):
  match h:
    case Inl{z}:
      Inl{z}
    case Inr{Inl{z}}:
      Inr{Inl{z}}
    case Inr{Inr{Inl{z}}}:
      Inr{Inr{Inl{z}}}
    case Inr{Inr{Inr{Inl{z}}}}:
      Inr{Inr{Inr{Inl{z}}}}
    case Inr{Inr{Inr{Inr{+z}}}}:
      Inr{Inr{Inr{Inr{debt_on(m, u, 599n, mm, m2, x, x1, c, le, z)}}}}

def work_push(+t: M.Timing, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +g2: Nat, +p1: U32, +c1: Nat, +w: Nat, +e: Two.Same(g1, g2), +h: Work(t, a, s, g, c, a1, s1, g1, p1, c1, w)) -> Work(t, a, s, g, c, a1, s1, g2, p1, c1, w):
  (+e1, +e2) = e
  (+cl, +h1) = h
  (+w2, +h2) = h1
  (+r, +h3) = h2
  (+ra, +h4) = h3
  (+rs, +h5) = h4
  (+rg, +rc) = h5
  (cl, (w2, (r, (ra, (rs, ((A.le_trans(Nat.add(g, r), g1, g2, Two.same_l(Nat.add(g, r), g1, rg), e1), A.le_trans(g2, g1, Nat.add(g, r), e2, Two.same_r(Nat.add(g, r), g1, rg))), rc))))))

def dump_in(+t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +i: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Two.Pos, +k1: Nat, +c1: Nat, +w: Nat,
  +wk: Work(t, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w), +why: Why(warm, a1, s1, w, Debt(m, u, 599n, Nat.add(1n+j, mm), Nat.add(x0, Two.size(b1)), Nat.add(c1, cc))),
  +room: Room(m, u, Nat.add(1n+j, mm), q, k1, Nat.add(x0, Two.size(b1))), +debt: Debt(m, u, 601n, Nat.add(1n+j, mm), Nat.add(x0, Two.size(b1)), Nat.add(c1, cc)), +more: T.Le(k, k1), +wok: Two.Woken(b, no, todo, b1, no1, todo1), +ps: Pushed(q, k1, d, Two.size(b1), b2, lo)) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, True{}, Two.Ov{a1, s1, j, p1, i, b2, 0n, M.wake(Nat.is_eq(no1, 60n), 3n, todo1)}):
  (+k2, +j1) = ps
  (+t2, +j2) = j1
  (+far, +j3) = j2
  (+reach, +j4) = j3
  (+top, +j5) = j4
  (+up1, +j6) = j5
  (+one_, +j7) = j6
  (+up, +sz) = j7
  (+z1, +z2) = sz
  +le = {T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{4n}}], [x0, Two.size(b1), j, mm, Two.size(b2)], (z2, Unit{}), {==}) : T.Le(Nat.add(Nat.add(x0, Two.size(b1)), Nat.add(1n+j, mm)), Nat.add(Nat.add(x0, Two.size(b2)), Nat.add(j, mm)))}
  (k2, (t2, (c1, (w, (work_push(t, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), Nat.add(j, Two.size(b2)), p1, c1, w,
        (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [j, Two.size(b1), Two.size(b2)], (z2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [j, Two.size(b2), Two.size(b1)], (z1, Unit{}), {==})), wk),
      (why_push(warm, m, u, a1, s1, w, Nat.add(1n+j, mm), Nat.add(j, mm), Nat.add(x0, Two.size(b1)), Nat.add(x0, Two.size(b2)), Nat.add(c1, cc), le, why),
        ((far, (reach, (top, (room_push(m, u, Nat.add(1n+j, mm), Nat.add(j, mm), q, k1, k2, Nat.add(x0, Two.size(b1)), Nat.add(x0, Two.size(b2)), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, [], [j, mm], Unit{}, {==}), up, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [x0, Two.size(b1), Two.size(b2)], (z2, Unit{}), {==}), room),
            debt_on(m, u, 601n, Nat.add(1n+j, mm), Nat.add(j, mm), Nat.add(x0, Two.size(b1)), Nat.add(x0, Two.size(b2)), Nat.add(c1, cc), le, debt))))),
          (A.le_trans(k, k1, k2, more, up1), (Inl{one_}, Two.woken_on(b, no, todo, b1, no1, todo1, b2, wok))))))))))

def dump_at(x: Maybe<&2, Two.Hit>, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32,
  +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +tn: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +k1: Nat, +t1: Nat, +c1: Nat, +w: Nat, +hd: T.Le(d, 1n), +q0: T.Le(q, 0n), +ch: Two.Chosen(Two.can(U32.is_le(M.gap(), lo), b1), x),
  +wk: Work(t, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w), +why: Why(warm, a1, s1, w, Debt(m, u, 599n, Nat.add(1n+j, mm), Nat.add(x0, Two.size(b1)), Nat.add(c1, cc))),
  +sh: Shop(m, u, q, k1, d, t1, Nat.add(1n+j, mm), Nat.add(c1, cc), x0, b1, lo), +more: T.Le(k, k1), +wok: Two.Woken(b, no, todo, b1, no1, todo1)) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, True{}, Two.mcrafted(x, a1, s1, j, p1, tn, b1, no1, todo1)):
  match x:
    case None{}:
      (+far, +h1) = sh
      (+reach, h2) = h1
      (k1, (t1, (c1, (w, (wk, (why, (sh, (more, (Inl{due_shut(t1, d, q, k1, q0, Two.shut_far_o(U32.is_le(M.gap(), lo), b1, t1, lo, ch, {==}, far), reach)}, wok)))))))))
    case Some{Two.Hit{i, +y}}:
      (+cn, +ty) = ch
      (+far, +h1) = sh
      (+reach, +h2) = h1
      (+k8, +h3) = h2
      (+room, +debt) = h3
      dump_in(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, a1, s1, j, p1, i, b1, no1, todo1, Two.pushed(b1, y), k1, c1, w, wk, why, room, debt, more, wok,
        push_ok(U32.is_le(M.gap(), lo), b1, y, ty, t1, lo, cn, q, k1, d, hd, k8, far, reach))

# A tick in which the kilns push out what waits is one with q = 0.
def Zero(due: Bool, +q: Nat) -> Data:
  match due:
    case True{}:
      T.Le(q, 0n)
    case False{}:
      Unit

def dump_ok(due: Bool, o: Two.Ov, +t: M.Timing, +warm: Bool, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +two: Bool, +e: Bool,
  +hd: T.Le(d, 1n), +q0: Zero(due, q), +h: Baked(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, False{}, o)) ->
    Baked(t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, due, Two.mdump(due, o, two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo))):
  match due o:
    case True{} Two.Ov{+a1, +s1, 0n, +p1, +tn, +b1, +no1, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+wk, +h5) = h4
      (+why, +h6) = h5
      (+sh, +h7) = h6
      (+more, +h8) = h7
      (un, +wok) = h8
      (k1, (t1, (c1, (w, (wk, (why, (sh, (more, (Inr{{==}}, wok)))))))))
    case True{} Two.Ov{+a1, +s1, 1n+(+j), +p1, +tn, +b1, +no1, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+wk, +h5) = h4
      (+why, +h6) = h5
      (+sh, +h7) = h6
      (+more, +h8) = h7
      (un, +wok) = h8
      dump_at(Two.offered(two, e, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, b1), t, warm, m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, a1, s1, j, p1, tn, b1, no1, todo1, k1, t1, c1, w, hd, q0,
        Two.chosen_ok(two, e, tn, Two.can(U32.is_le(M.gap(), lo), b1), Two.can(U32.is_lt(M.side_gap(), lo), b1), Two.implies(U32.is_lt(M.side_gap(), lo), U32.is_le(M.gap(), lo), lo, b1, {==}, {==})), wk, why, sh, more, wok)
    case False{} o:
      h

# A kiln's whole update.
def kiln_ok(+tk: B.Tick, +a: Nat, +s: Nat, +t: M.Timing, +m: Nat, +u: Nat, +q: Nat, +k: Nat, +d: Nat, +tt: Nat, +mm: Nat, +cc: Nat, +x0: Nat, +mi: Nat, +p: U32, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +tn: Nat, +two: Bool, +e1: Bool,
  +cl: K.Clk(t, c, p), +c29: T.Le(cc, 29n), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +q0: Zero(B.fire_of(tk), q), +sh: Shop(m, u, q, k, d, tt, Nat.add(mi, mm), Nat.add(c, cc), x0, b, lo)) ->
    Baked(t, B.warm_of(tk), m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, B.fire_of(tk),
      Pair.msmelt(tk, a, s, mi, p, tn, K.gain_of(t), K.full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo)):
  dump_ok(B.fire_of(tk), Pair.mcook(Two.ready(tk, mi), a, s, mi, p, tn, K.gain_of(t), K.full_of(t), two, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), b, no, todo), t, B.warm_of(tk), m, u, q, k, d, mm, cc, x0, a, s, mi, c, b, no, todo, lo, two, e1, hd, q0,
    cook_ok(Two.ready(tk, mi), a, s, t, B.warm_of(tk), m, u, q, k, d, tt, mm, cc, x0, mi, p, c, b, no, todo, lo, tn, two, e1, cl, {==}, c29, hd, q4, sh))
