import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./Rate.bend as R
import ./KilnPairLoop.bend as Lp
import ./KilnPairFeed.bend as Fe
import ./KilnPairOven.bend as Ov1
import ./KilnPairLine.bend as Ln
import ./KilnPair.bend as Pair
import ./TwoRuns.bend as Two
import ./KilnClock.bend as K

# From tick to tick in the 2x6 with two kilns, for any arrivals of lead and sand that keep
# the guarantee: tick_ok. What the kilns owe is made, or held as items, but for a constant.
# Written by explore/metaglass/two/tick.py.


# ---- The clock ----

# Ticks until the kilns push out what waits, if it is this time of the twenty.
def until(c: Nat) -> Nat:
  match c:
    case 0n:
      0n
    case 1n:
      4n
    case 2n:
      3n
    case 3n:
      2n
    case 4n:
      1n
    case 5n+c:
      until(c)

def fires(+c: Nat) -> Bool:
  Nat.is_eq(B.rem5(B.later(c)), 0n)

def Beat(+c: Nat) -> Data:
  Either<&2, &2, M.Both(M.Yes(fires(c)), M.Both(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n))), M.Both(M.No(fires(c)), Two.Same(until(B.later(c)), 1n+until(B.later(B.later(c)))))>

def beat(c: Nat) -> Beat(c):
  match c:
    case 0n:
      Inr{({==}, ({==}, {==}))}
    case 1n:
      Inr{({==}, ({==}, {==}))}
    case 2n:
      Inr{({==}, ({==}, {==}))}
    case 3n:
      Inr{({==}, ({==}, {==}))}
    case 4n:
      Inl{({==}, ({==}, {==}))}
    case 5n:
      Inr{({==}, ({==}, {==}))}
    case 6n:
      Inr{({==}, ({==}, {==}))}
    case 7n:
      Inr{({==}, ({==}, {==}))}
    case 8n:
      Inr{({==}, ({==}, {==}))}
    case 9n:
      Inl{({==}, ({==}, {==}))}
    case 10n:
      Inr{({==}, ({==}, {==}))}
    case 11n:
      Inr{({==}, ({==}, {==}))}
    case 12n:
      Inr{({==}, ({==}, {==}))}
    case 13n:
      Inr{({==}, ({==}, {==}))}
    case 14n:
      Inl{({==}, ({==}, {==}))}
    case 15n:
      Inr{({==}, ({==}, {==}))}
    case 16n:
      Inr{({==}, ({==}, {==}))}
    case 17n:
      Inr{({==}, ({==}, {==}))}
    case 18n:
      Inr{({==}, ({==}, {==}))}
    case 19n+(+c):
      Inl{({==}, ({==}, {==}))}

def until_low(c: Nat) -> T.Le(until(c), 4n):
  match c:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n+c:
      until_low(c)

def fires_zero(c: Nat) -> Ov1.Zero(fires(c), until(B.later(c))):
  match c:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n:
      Unit{}
    case 4n:
      {==}
    case 5n:
      Unit{}
    case 6n:
      Unit{}
    case 7n:
      Unit{}
    case 8n:
      Unit{}
    case 9n:
      {==}
    case 10n:
      Unit{}
    case 11n:
      Unit{}
    case 12n:
      Unit{}
    case 13n:
      Unit{}
    case 14n:
      {==}
    case 15n:
      Unit{}
    case 16n:
      Unit{}
    case 17n:
      Unit{}
    case 18n:
      Unit{}
    case 19n+(+c):
      {==}

# ---- Between two ticks ----

# All they owe so far is made, or held as items (x: with all the metaglass), or credit of the feed.
def Ledger(+m: Nat, +dm: Nat, +x: Nat, +g: Nat) -> Data:
  T.Le(dm, Nat.add(Nat.mul(m, Nat.mul(30n, x)), g))

# A supply line. v: items that wait at the inlet; o: what it owes, in 1 / (1 + p) of an item.
def Store(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +g: Nat, +k: Two.Sk, +b: Two.Pos, +lo: U32, +e: Nat, +c: Nat) -> Data:
  M.Both(Two.Fits(k), M.Both(T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, v), o))), M.Both(T.Le(g, Nat.mul(150n, m)), M.Both(Two.Belt_f(e, b, lo), M.Both(Two.Ends(b, lo),
    Ln.K_k(m, l, Ln.held_k(Nat.add(Two.stock(k), Two.size(b)), c), g, Two.len_f(e, b), 4n, 1n))))))

# As Room, for what will be owed after the next tick.
def Room1(+m: Nat, +u: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat) -> Data:
  Either<&2, &2, T.Le(mm, 0n), Ov1.Owe(m, u, Nat.mul(2n, 1n+Ov1.far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n))>

# dm / m: the ticks of work owed so far. da, db: an inlet guarantees a multiple of 1 / (1 + da) of an
# item a tick, and it owes oa of these parts. s0: the metaglass delivered so far. c1 to gs: see Loop.
def State(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +tt: Nat, +k: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat, u: Two.U) -> Data:
  match u:
    case Two.U{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      M.Both(K.Clk(t, c1, p1), M.Both(K.Clk(t, c2, p2), M.Both(Fe.Calm(da, v1, oa), M.Both(Fe.Calm(db, v2, ob), M.Both(Store(m, l, da, oa, v1, gc, Two.Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2)), M.Both(Store(m, l, db, ob, v2, gs, Two.Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2)), M.Both(Ledger(m, dm, Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gc), M.Both(Ledger(m, dm, Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gs), M.Both(Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, M.Both(Two.Far_o(tt, bo, lo), M.Both(Ov1.Reach(tt, 0n, until(B.later(clock)), k), M.Both(T.Le(k, 8n), M.Both(Room1(m, dm, Nat.add(m1, m2), until(B.later(clock)), k, Nat.add(s0, Two.size(bo))), M.Both(Ov1.Debt(m, dm, 599n, Nat.add(m1, m2), Nat.add(s0, Two.size(bo)), Nat.add(c1, c2)), M.Both({fault == False{} : Bool}, Two.Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, order))))))))))))))))

# After a tick. ga, gb: the guarantees; ba, bb: whether an item came.
def Ticked(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, r: Two.Tk) -> Data:
  match r:
    case Two.Tk{Two.U{+z, +order, +v1, +v2, +clock, +warm, +fault}, +sold, x1, x2}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +tt => Sigma<&2, &2, Nat, +k => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => State(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), c1, c2, tt, k, ec, es, gc, gs, Two.U{z, order, v1, v2, clock, warm, fault})>>>>>>>>

# One more tick is owed: l / m, at most 2.
def owe_add(+m: Nat, +l: Nat, +u: Nat, +a: Nat, +b: Nat, +a1: Nat, +b1: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +le: T.Le(Nat.add(2n, Nat.add(a1, b)), Nat.add(b1, a)), +h: Ov1.Owe(m, u, a, b)) -> Ov1.Owe(m, Nat.add(l, u), a1, b1):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [l, u, Nat.mul(m, a1), Nat.mul(m, b1), Nat.mul(m, a), Nat.mul(m, Nat.add(b1, a))], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.V{5n}}, T.Claim{T.V{7n}, T.V{4n}}], [l, u, Nat.mul(m, a1), Nat.mul(m, a), Nat.mul(m, Nat.add(b1, a)), Nat.mul(m, Nat.add(a1, b)), Nat.mul(m, b), Nat.mul(m, Nat.add(2n, Nat.add(a1, b)))], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, [T.Claim{T.V{0n}, T.V{6n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{4n}}, T.Claim{T.Plus{T.V{6n}, T.V{3n}}, T.V{5n}}], [l, u, Nat.mul(m, a), Nat.mul(m, Nat.add(a1, b)), Nat.mul(m, b), Nat.mul(m, Nat.add(2n, Nat.add(a1, b))), Nat.mul(m, 2n)], (A.le_trans(l, Nat.mul(2n, m), Nat.mul(m, 2n), hl, Two.same_l(Nat.mul(2n, m), Nat.mul(m, 2n), Two.swap_mul(2n, m))), (h, (Two.same_r(Nat.mul(m, Nat.add(2n, Nat.add(a1, b))), Nat.add(Nat.mul(m, 2n), Nat.mul(m, Nat.add(a1, b))), Two.split_mul(m, 2n, Nat.add(a1, b))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, a)), Nat.mul(m, Nat.add(a1, b))), Nat.add(Nat.mul(m, b), Nat.mul(m, Nat.add(2n, Nat.add(a1, b)))))}, (Two.same_r(Nat.mul(m, Nat.add(a1, b)), Nat.add(Nat.mul(m, a1), Nat.mul(m, b)), Two.split_mul(m, a1, b)), (Two.mul_up(m, Nat.add(2n, Nat.add(a1, b)), Nat.add(b1, a), le), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, a1)), Nat.mul(m, a)), Nat.mul(m, Nat.add(b1, a)))}, (Two.same_l(Nat.mul(m, Nat.add(b1, a)), Nat.add(Nat.mul(m, b1), Nat.mul(m, a)), Two.split_mul(m, b1, a)), Unit{})), {==})

def room_start(+m: Nat, +l: Nat, +u: Nat, +mm: Nat, +q: Nat, +k: Nat, +x: Nat, +hl: T.Le(l, Nat.mul(2n, m)), h: Room1(m, u, mm, q, k, x)) -> Ov1.Room(m, Nat.add(l, u), mm, q, k, x):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{owe_add(m, l, u, Nat.mul(2n, 1n+Ov1.far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n), Nat.mul(2n, Ov1.far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n), hl,
        T.lin(T.Claim{T.Plus{T.K{2n}, T.Plus{T.Times{2n, T.V{0n}}, T.Plus{T.Times{30n, T.V{1n}}, T.K{717n}}}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.K{717n}}, T.Times{2n, T.Plus{T.K{1n}, T.V{0n}}}}}, [], [Ov1.far_off(q, k), x], Unit{}, {==}), a)}

def debt_start(+m: Nat, +l: Nat, +u: Nat, +mm: Nat, +x: Nat, +c: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +h: Ov1.Debt(m, u, 599n, mm, x, c)) -> Ov1.Debt(m, Nat.add(l, u), 601n, mm, x, c):
  owe_add(m, l, u, c, Nat.add(Nat.mul(30n, Nat.add(x, mm)), 599n), c, Nat.add(Nat.mul(30n, Nat.add(x, mm)), 601n), hl,
    T.lin(T.Claim{T.Plus{T.K{2n}, T.Plus{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.K{599n}}}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.K{601n}}, T.V{0n}}}, [], [c, Nat.add(x, mm)], Unit{}, {==}), h)

# The feeds keep the ledger. n, n1: items of the line before and after; hh: all the metaglass.
def ledger_fed(+m: Nat, +l: Nat, +u: Nat, +n: Nat, +n1: Nat, +hh: Nat, +c: Nat, +g: Nat, +g1: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +old: Ledger(m, u, Nat.add(n, hh), g), +debt: Ov1.Owe(m, u, c, Nat.add(Nat.mul(30n, hh), 599n)),
  kp: Ln.Kept_k(m, l, Ln.stock_k(m, n, c, g), Ln.held_k(n1, c), g1, 0n)) -> Ledger(m, Nat.add(l, u), Nat.add(n1, hh), g1):
  match kp:
    case Inl{+a}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{4n}}}], [l, u, Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1, Nat.mul(m, Ln.held_k(n, c)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c)))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{6n}}, T.V{0n}}, T.Plus{T.V{7n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{7n}}, T.V{4n}}], [l, u, Nat.mul(m, Ln.held_k(n, c)), g1, Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.mul(30n, Nat.add(n, hh))), g, Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n))], (old, (a, (Two.same_r(Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n, hh))), Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n))), Two.split_mul(m, Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(l, u), Nat.mul(m, Ln.held_k(n, c))), Nat.add(g1, Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n)))))}, (Two.mul_up(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n)), Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c)), T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}, T.K{0n}}}, T.Plus{T.Times{30n, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.Times{30n, T.V{0n}}, T.V{3n}}}}, [], [n, hh, n1, c], Unit{}, {==})), (Two.same_l(Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c))), Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), Nat.mul(m, Ln.held_k(n, c))), Two.split_mul(m, Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c))), Unit{}))), {==})
    case Inr{+a}:
      +d1 = {owe_add(m, l, u, c, Nat.add(Nat.mul(30n, hh), 599n), c, Nat.add(Nat.mul(30n, hh), 603n), hl, T.lin(T.Claim{T.Plus{T.K{2n}, T.Plus{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.K{599n}}}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.K{603n}}, T.V{0n}}}, [], [c, hh], Unit{}, {==}), debt) : Ov1.Owe(m, Nat.add(l, u), c, Nat.add(Nat.mul(30n, hh), 603n))}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [Nat.add(l, u), Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1, Nat.mul(m, 603n), Nat.mul(m, c), Nat.mul(m, Nat.add(603n, c))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{7n}}, T.Claim{T.V{7n}, T.Plus{T.V{3n}, T.V{5n}}}], [Nat.add(l, u), Nat.mul(m, 603n), Nat.mul(m, c), Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1, Nat.mul(m, Nat.add(603n, c)), Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 603n), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Nat.add(603n, c)))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.V{5n}}, T.V{4n}}], [Nat.add(l, u), Nat.mul(m, 603n), Nat.mul(m, c), g1, Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 603n), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n)), Nat.mul(m, Nat.add(Nat.mul(30n, hh), 603n))], (a, (d1, (Two.same_r(Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 603n), Nat.add(Ln.held_k(n1, c), 0n))), Nat.add(Nat.mul(m, Nat.add(Nat.mul(30n, hh), 603n)), Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n))), Two.split_mul(m, Nat.add(Nat.mul(30n, hh), 603n), Nat.add(Ln.held_k(n1, c), 0n))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, 603n)), Nat.mul(m, c)), Nat.add(g1, Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 603n), Nat.add(Ln.held_k(n1, c), 0n)))))}, (Two.mul_up(m, Nat.add(Nat.add(Nat.mul(30n, hh), 603n), Nat.add(Ln.held_k(n1, c), 0n)), Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Nat.add(603n, c)), T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.K{603n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.K{0n}}}, T.Plus{T.Times{30n, T.Plus{T.V{1n}, T.V{0n}}}, T.Plus{T.K{603n}, T.V{2n}}}}, [], [hh, n1, c], Unit{}, {==})), (Two.same_l(Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Nat.add(603n, c))), Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), Nat.mul(m, Nat.add(603n, c))), Two.split_mul(m, Nat.mul(30n, Nat.add(n1, hh)), Nat.add(603n, c))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, 603n)), Nat.mul(m, c)), Nat.add(Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1), Nat.mul(m, Nat.add(603n, c))))}, (Two.same_l(Nat.mul(m, Nat.add(603n, c)), Nat.add(Nat.mul(m, 603n), Nat.mul(m, c)), Two.split_mul(m, 603n, c)), Unit{})), {==})

# ---- The end of a tick ----

def ledger_on(+m: Nat, +u: Nat, +x: Nat, +x1: Nat, +g: Nat, +le: T.Le(x, x1), +h: Ledger(m, u, x, g)) -> Ledger(m, u, x1, g):
  A.le_trans(u, Nat.add(Nat.mul(m, Nat.mul(30n, x)), g), Nat.add(Nat.mul(m, Nat.mul(30n, x1)), g), h, A.add_le_add_r(Nat.mul(m, Nat.mul(30n, x)), Nat.mul(m, Nat.mul(30n, x1)), g, Two.mul_up(m, Nat.mul(30n, x), Nat.mul(30n, x1), Two.mul_up(30n, x, x1, le))))

def seen_most(+x: Nat, +h: Two.Same(Nat.add(0n, x), 1n)) -> T.Le(x, 1n):
  Two.same_l(Nat.add(0n, x), 1n, h)

def line_same(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Two.Sk, +b: Two.Pos, +lo: U32, +e: Nat, +hh: Nat, +d: Nat, +ln: Lp.Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Two.Same(Nat.add(Nat.add(Two.stock(k), Two.size(b)), hh), j):
  (a, +l1) = ln
  (b1, +l2) = l1
  (c, +l3) = l2
  (d1, +s) = l3
  s

def k_seen(d: Nat, +m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +le: T.Le(h, Nat.add(h1, 4n)), +a: T.Le(1n, d), +b: T.Le(d, 1n), +kk: Ln.K_k(m, l, h, g, n, 0n, d)) -> Ln.K_k(m, l, h1, g, n, 4n, 1n):
  match d:
    case 0n:
      Two.is_clash(Ln.K_k(m, l, h1, g, n, 4n, 1n), a)
    case 1n:
      Ln.K_more_k(m, l, h, h1, g, n, 0n, 4n, 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{4n}}}], [h, h1], (le, Unit{}), {==}), kk)
    case 2n+d:
      Two.is_clash(Ln.K_k(m, l, h1, g, n, 4n, 1n), b)

# h: what the feeds left, in ticks of work: 30 j + c0 less the 30 h0 of the metaglass.
def store_ok(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Two.Sk, +b: Two.Pos, +n: Nat, +lo: U32, +e: Nat, +hh: Nat, +d: Nat, +c: Nat, +w: Nat, +h0: Nat, +c0: Nat, +w4: T.Le(w, 4n),
  +cr: T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, v), o))), +top: T.Le(g, Nat.mul(150n, m)), +hj: T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, j), c0)),
  +kp: Lp.Keep(h0, c0, w, c, hh), +sl: Two.Slot(b, n, 0n, d), +ln: Lp.Line(m, l, h, j, g, k, b, lo, e, hh, d)) -> Store(m, l, p, o, v, g, k, b, lo, e, c):
  (+ks, kold) = kp
  (kk1, +ks2) = ks
  match sl:
    case Inl{(a, +s)}:
      (+fit, +l1) = ln
      (+hb, +l2) = l1
      (+he, +l3) = l2
      (+kk, +js) = l3
      (j1, +j2) = js
      (fit, (cr, (top, (hb, (Two.ends_seen.of(d, b, lo, Two.same_r(Nat.add(0n, d), 1n, s), he), k_seen(d, m, l, h, Ln.held_k(Nat.add(Two.stock(k), Two.size(b)), c), g, Two.len_f(e, b),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.K{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{3n}}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{4n}}, T.Times{30n, T.V{5n}}}}, T.Claim{T.Plus{T.Times{30n, T.V{5n}}, T.V{4n}}, T.Plus{T.Plus{T.V{6n}, T.V{2n}}, T.Times{30n, T.V{3n}}}}, T.Claim{T.V{6n}, T.K{4n}}], [h, Nat.add(Two.stock(k), Two.size(b)), c, h0, c0, hh, w], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}, T.Times{30n, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{28n, T.V{2n}}, T.Times{2n, T.V{5n}}}, T.V{3n}}, T.Times{28n, T.V{4n}}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), c0, hh, j], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{28n, T.V{2n}}, T.Times{2n, T.V{3n}}}, T.V{4n}}, T.Times{28n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{26n, T.V{2n}}, T.Times{4n, T.V{3n}}}, T.V{4n}}, T.Times{26n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{26n, T.V{2n}}, T.Times{4n, T.V{3n}}}, T.V{4n}}, T.Times{26n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{24n, T.V{2n}}, T.Times{6n, T.V{3n}}}, T.V{4n}}, T.Times{24n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{24n, T.V{2n}}, T.Times{6n, T.V{3n}}}, T.V{4n}}, T.Times{24n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{22n, T.V{2n}}, T.Times{8n, T.V{3n}}}, T.V{4n}}, T.Times{22n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{22n, T.V{2n}}, T.Times{8n, T.V{3n}}}, T.V{4n}}, T.Times{22n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.V{4n}}, T.Times{20n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{2n}}, T.Times{10n, T.V{3n}}}, T.V{4n}}, T.Times{20n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{18n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.Times{18n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{18n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.Times{18n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{16n, T.V{2n}}, T.Times{14n, T.V{3n}}}, T.V{4n}}, T.Times{16n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{16n, T.V{2n}}, T.Times{14n, T.V{3n}}}, T.V{4n}}, T.Times{16n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{14n, T.V{2n}}, T.Times{16n, T.V{3n}}}, T.V{4n}}, T.Times{14n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{14n, T.V{2n}}, T.Times{16n, T.V{3n}}}, T.V{4n}}, T.Times{14n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{2n}}, T.Times{18n, T.V{3n}}}, T.V{4n}}, T.Times{12n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{2n}}, T.Times{18n, T.V{3n}}}, T.V{4n}}, T.Times{12n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{10n, T.V{2n}}, T.Times{20n, T.V{3n}}}, T.V{4n}}, T.Times{10n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{10n, T.V{2n}}, T.Times{20n, T.V{3n}}}, T.V{4n}}, T.Times{10n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{8n, T.V{2n}}, T.Times{22n, T.V{3n}}}, T.V{4n}}, T.Times{8n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{8n, T.V{2n}}, T.Times{22n, T.V{3n}}}, T.V{4n}}, T.Times{8n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{6n, T.V{2n}}, T.Times{24n, T.V{3n}}}, T.V{4n}}, T.Times{6n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{6n, T.V{2n}}, T.Times{24n, T.V{3n}}}, T.V{4n}}, T.Times{6n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{4n, T.V{2n}}, T.Times{26n, T.V{3n}}}, T.V{4n}}, T.Times{4n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{4n, T.V{2n}}, T.Times{26n, T.V{3n}}}, T.V{4n}}, T.Times{4n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.Times{28n, T.V{3n}}}, T.V{4n}}, T.Times{2n, T.V{5n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.Times{28n, T.V{3n}}}, T.V{4n}}, T.Times{2n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Times{30n, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{5n}}}], [h, h0, Nat.add(Two.stock(k), Two.size(b)), j, c0, hh], (hj, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(2n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(28n, j)), c0), Nat.mul(2n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(4n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(26n, j)), c0), Nat.mul(4n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(6n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(24n, j)), c0), Nat.mul(6n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(8n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(22n, j)), c0), Nat.mul(8n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(10n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(20n, j)), c0), Nat.mul(10n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(12n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(18n, j)), c0), Nat.mul(12n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(14n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(16n, j)), c0), Nat.mul(14n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(16n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(14n, j)), c0), Nat.mul(16n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(18n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(12n, j)), c0), Nat.mul(18n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(20n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(10n, j)), c0), Nat.mul(20n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(22n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(8n, j)), c0), Nat.mul(22n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(24n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(6n, j)), c0), Nat.mul(24n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(26n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(4n, j)), c0), Nat.mul(26n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.add(Nat.mul(28n, Nat.add(Two.stock(k), Two.size(b))), Nat.mul(2n, j)), c0), Nat.mul(28n, hh)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(30n, h0)), Nat.add(Nat.add(Nat.mul(30n, Nat.add(Two.stock(k), Two.size(b))), c0), Nat.mul(30n, hh)))}, (ks2, (w4, Unit{}))), {==}),
        Two.same_r(Nat.add(0n, d), 1n, s), seen_most(d, s), kk))))))
    case Inr{(a, (+y, s))}:
      (+fit, +l1) = ln
      (+hb, l2) = l1
      (fit, (cr, (top, (hb, (Two.ends_nap(b, lo, y), Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{150n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{3n}}}], [g, Nat.mul(l, Nat.add(Two.len_f(e, b), 1n)), m, l, Nat.mul(l, 1n)], (top, (Two.mul_up(l, Nat.add(Two.len_f(e, b), 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [Two.len_f(e, b)], (Two.len_nap(e, b, y), Unit{}), {==})), (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}))), {==})})))))

# Little lead or sand is left: then nearly all that is owed is made.
def debt_low(+m: Nat, +u: Nat, +n: Nat, +hh: Nat, +j: Nat, +g: Nat, +c: Nat, +low: T.Le(n, 13n), +top: T.Le(g, Nat.mul(150n, m)), +c58: T.Le(c, 58n), +js: Two.Same(Nat.add(n, hh), j), +led: Ledger(m, u, j, g)) -> Ov1.Owe(m, u, c, Nat.add(Nat.mul(30n, hh), 599n)):
  (j1, +j2) = js
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [u, Nat.mul(m, c), Nat.mul(m, Nat.add(Nat.mul(30n, hh), 599n)), Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c)), Nat.mul(m, Nat.add(Nat.mul(30n, j), Nat.add(150n, c)))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{3n}}], [u, Nat.mul(m, c), Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c)), g, Nat.mul(m, 150n)], (led, (A.le_trans(g, Nat.mul(150n, m), Nat.mul(m, 150n), top, Two.same_l(Nat.mul(150n, m), Nat.mul(m, 150n), Two.swap_mul(150n, m))), (Two.same_r(Nat.mul(m, Nat.add(150n, c)), Nat.add(Nat.mul(m, 150n), Nat.mul(m, c)), Two.split_mul(m, 150n, c)), Unit{}))), {==}) : T.Le(Nat.add(u, Nat.mul(m, c)), Nat.add(Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c))))}, (Two.same_r(Nat.mul(m, Nat.add(Nat.mul(30n, j), Nat.add(150n, c))), Nat.add(Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c))), Two.split_mul(m, Nat.mul(30n, j), Nat.add(150n, c))), (Two.mul_up(m, Nat.add(Nat.mul(30n, j), Nat.add(150n, c)), Nat.add(Nat.mul(30n, hh), 599n), T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Plus{T.K{150n}, T.V{1n}}}, T.Plus{T.Times{30n, T.V{2n}}, T.K{599n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}, T.K{377n}}}, T.Claim{T.V{3n}, T.K{13n}}, T.Claim{T.V{1n}, T.K{58n}}], [j, c, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.K{377n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{351n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{351n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{325n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{325n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{299n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{299n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{273n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{273n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{247n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{247n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{221n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{221n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{195n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{195n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{169n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{169n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{143n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{143n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{21n, T.V{2n}}}, T.K{117n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{21n, T.V{2n}}}, T.K{117n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{23n, T.V{2n}}}, T.K{91n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{23n, T.V{2n}}}, T.K{91n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{25n, T.V{2n}}}, T.K{65n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{25n, T.V{2n}}}, T.K{65n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{27n, T.V{2n}}}, T.K{39n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{27n, T.V{2n}}}, T.K{39n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{13n}}}, T.Claim{T.V{2n}, T.K{13n}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{13n}}}, [T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{2n}, T.K{13n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{27n, T.V{1n}}, T.Times{27n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{27n, T.V{1n}}, T.Times{27n, T.V{2n}}}}, [T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Times{25n, T.V{1n}}, T.Times{25n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Times{25n, T.V{1n}}, T.Times{25n, T.V{2n}}}}, [T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Times{23n, T.V{1n}}, T.Times{23n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Times{23n, T.V{1n}}, T.Times{23n, T.V{2n}}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{21n, T.V{1n}}, T.Times{21n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{21n, T.V{1n}}, T.Times{21n, T.V{2n}}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], (j2, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(3n, j), Nat.add(Nat.mul(3n, hh), Nat.mul(3n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(5n, j), Nat.add(Nat.mul(5n, hh), Nat.mul(5n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(7n, j), Nat.add(Nat.mul(7n, hh), Nat.mul(7n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(9n, j), Nat.add(Nat.mul(9n, hh), Nat.mul(9n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(11n, j), Nat.add(Nat.mul(11n, hh), Nat.mul(11n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(13n, j), Nat.add(Nat.mul(13n, hh), Nat.mul(13n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(15n, j), Nat.add(Nat.mul(15n, hh), Nat.mul(15n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(17n, j), Nat.add(Nat.mul(17n, hh), Nat.mul(17n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(19n, j), Nat.add(Nat.mul(19n, hh), Nat.mul(19n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(21n, j), Nat.add(Nat.mul(21n, hh), Nat.mul(21n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(23n, j), Nat.add(Nat.mul(23n, hh), Nat.mul(23n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(25n, j), Nat.add(Nat.mul(25n, hh), Nat.mul(25n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(27n, j), Nat.add(Nat.mul(27n, hh), Nat.mul(27n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(29n, j), Nat.add(Nat.mul(29n, hh), Nat.mul(29n, n)))}, (j2, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(29n, n)), 13n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(27n, n)), 39n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(25n, n)), 65n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(23n, n)), 91n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(21n, n)), 117n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(19n, n)), 143n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(17n, n)), 169n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(15n, n)), 195n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(13n, n)), 221n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(11n, n)), 247n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(9n, n)), 273n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(7n, n)), 299n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(5n, n)), 325n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(3n, n)), 351n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), n), 377n))}, (low, (c58, Unit{}))), {==})), Unit{}))), {==})

def keep_sum(+h0: Nat, +c0: Nat, +w: Nat, +c: Nat, +hh: Nat, +kp: Lp.Keep(h0, c0, w, c, hh)) -> Two.Same(Nat.add(Nat.add(w, c), Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, hh), c0)):
  (+ks, kold) = kp
  ks

def keep_more(+h0: Nat, +c0: Nat, +w: Nat, +c: Nat, +hh: Nat, +kp: Lp.Keep(h0, c0, w, c, hh)) -> T.Le(h0, hh):
  (ks, +kold) = kp
  kold

def debt_cold(+warm: Bool, +m: Nat, +u: Nat, +n: Nat, +hh: Nat, +j: Nat, +g: Nat, +c: Nat, +h0: Nat, +z: M.No(warm), +more: T.Le(h0, hh), +top: T.Le(g, Nat.mul(150n, m)), +c58: T.Le(c, 58n), +js: Two.Same(Nat.add(n, hh), j), +led: Ledger(m, u, j, g), cold: Either<&2, &2, M.Yes(warm), T.Le(j, Nat.add(h0, 13n))>) ->
    Ov1.Owe(m, u, c, Nat.add(Nat.mul(30n, hh), 599n)):
  match cold:
    case Inl{+y}:
      Two.is_clash(Ov1.Owe(m, u, c, Nat.add(Nat.mul(30n, hh), 599n)), Equal.trans(Bool, False{}, warm, True{}, Equal.sym(Bool, warm, False{}, z), y))
    case Inr{+y}:
      debt_low(m, u, n, hh, j, g, c, T.lin(T.Claim{T.V{0n}, T.K{13n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.K{13n}}}, T.Claim{T.V{3n}, T.V{1n}}], [n, hh, j, h0], (Two.same_l(Nat.add(n, hh), j, js), (y, (more, Unit{}))), {==}), top, c58, js, led)

def debt_ok(+warm: Bool, +m: Nat, +l: Nat, +u: Nat, +v0: Nat, +v1: Nat, +w: Nat, +nc: Nat, +ns: Nat, +mm: Nat, +x: Nat, +c: Nat, +h0: Nat, +c0: Nat, +jc: Nat, +js: Nat, +gc: Nat, +gs: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +c58: T.Le(c, 58n),
  +o0: Two.Same(Nat.add(0n, v0), 1n), +o1: Two.Same(Nat.add(0n, v1), 1n), +kp: Lp.Keep(h0, c0, w, c, Nat.add(x, mm)), +old: Ov1.Owe(m, u, c0, Nat.add(Nat.mul(30n, h0), 599n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, Nat.add(h0, 13n))>,
  +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +sc: Two.Same(Nat.add(nc, Nat.add(x, mm)), jc), +ss: Two.Same(Nat.add(ns, Nat.add(x, mm)), js), +la: Ledger(m, Nat.add(l, u), jc, gc), +lb: Ledger(m, Nat.add(l, u), js, gs),
  h: Lp.Lack(warm, m, Nat.add(l, u), Nat.add(v0, v1), w, nc, ns, mm, x, c)) -> Ov1.Debt(m, Nat.add(l, u), 599n, mm, x, c):
  match h:
    case Inl{+z}:
      owe_add(m, l, u, c0, Nat.add(Nat.mul(30n, h0), 599n), c, Nat.add(Nat.mul(30n, Nat.add(x, mm)), 599n), hl,
        T.lin(T.Claim{T.Plus{T.K{2n}, T.Plus{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.K{599n}}}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.K{599n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.V{4n}}, T.K{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{4n}}}], [c, h0, Nat.add(x, mm), c0, v1], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.V{2n}}, T.K{1n}}, T.Plus{T.Times{30n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{0n}}, T.Times{30n, T.V{1n}}}, T.Plus{T.Times{30n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.V{5n}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{6n}}}], [c, h0, v1, Nat.add(x, mm), c0, w, v0], (Two.same_l(Nat.add(Nat.add(w, c), Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, Nat.add(x, mm)), c0), keep_sum(h0, c0, w, c, Nat.add(x, mm), kp)), (z, (Two.same_r(Nat.add(0n, v0), 1n, o0), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(c, Nat.mul(30n, h0)), v1), 1n), Nat.add(Nat.mul(30n, Nat.add(x, mm)), c0))}, (Two.same_r(Nat.add(0n, v1), 1n, o1), Unit{})), {==}), old)
    case Inr{Inl{+z}}:
      debt_cold(warm, m, Nat.add(l, u), nc, Nat.add(x, mm), jc, gc, c, h0, z, keep_more(h0, c0, w, c, Nat.add(x, mm), kp), tc, c58, sc, la, cold)
    case Inr{Inr{Inl{+z}}}:
      debt_low(m, Nat.add(l, u), nc, Nat.add(x, mm), jc, gc, c, z, tc, c58, sc, la)
    case Inr{Inr{Inr{Inl{+z}}}}:
      debt_low(m, Nat.add(l, u), ns, Nat.add(x, mm), js, gs, c, z, ts, c58, ss, lb)
    case Inr{Inr{Inr{Inr{z}}}}:
      z

def far_rest(+tt: Nat, +b: Two.Pos, +lo: U32, +e: {b == Two.P0{} : Two.Pos}, +h: Two.Far_o(tt, b, lo)) -> Two.Far_o(0n, b, lo):
  (+u, +h1) = h
  (+hb, le) = h1
  %Equal.sym(Two.Pos, b, Two.P0{}, e) : Two.Far_o(0n, _, lo)
  (0n, ((Unit{}, Two.far_low(u, b, lo, e, hb)), {==}))

# The outlet belt at the end of a tick: it had its visit, or it sleeps empty.
def still(+b: Two.Pos, +n: Nat, +lo: U32, +tt: Nat, +q: Nat, +k: Nat, +d: Nat, +far: Two.Far_o(tt, b, lo), +sl: Two.Slot(b, n, 0n, d), +reach: Ov1.Reach(tt, d, q, k)) -> Sigma<&2, &2, Nat, +t1 => M.Both(Two.Far_o(t1, b, lo), Ov1.Reach(t1, 1n, q, k))>:
  match sl:
    case Inl{(a, +s)}:
      match reach:
        case Inl{z}:
          (tt, (far, Inl{z}))
        case Inr{+z}:
          (tt, (far, Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{17n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{17n}, T.V{1n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{2n}}}], [tt, Ov1.far_off(q, k), d], (z, (Two.same_r(Nat.add(0n, d), 1n, s), Unit{})), {==})}))
    case Inr{(a, (+e, s))}:
      (0n, (far_rest(tt, b, lo, e, far), Inl{{==}}))

def due_seen(+v: Nat, +fire: Bool, +mi: Nat, +k: Nat, +s: Two.Same(Nat.add(0n, v), 1n), h: Lp.Dues(fire, v, mi, k)) -> Ov1.Due(fire, mi, k):
  match h:
    case Inl{+z}:
      Two.is_clash(Ov1.Due(fire, mi, k), A.le_trans(1n, v, 0n, Two.same_r(Nat.add(0n, v), 1n, s), z))
    case Inr{z}:
      z

def Shut(+m: Nat, +u: Nat, +mm: Nat, +q1: Nat, +x: Nat, +t1: Nat) -> Data:
  Sigma<&2, &2, Nat, +k1 => M.Both(Ov1.Reach(t1, 0n, q1, k1), M.Both(T.Le(k1, 8n), Room1(m, u, mm, q1, k1, x)))>

def reach_next(+t1: Nat, +q: Nat, +k: Nat, +q1: Nat, +k1: Nat, +le: T.Le(Ov1.far_off(q, k), 1n+Ov1.far_off(q1, k1)), h: Ov1.Reach(t1, 1n, q, k)) -> Ov1.Reach(t1, 0n, q1, k1):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{17n}, T.V{1n}}}, [T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{17n}, T.V{2n}}}], [t1, Ov1.far_off(q1, k1), Ov1.far_off(q, k)], (le, (a, Unit{})), {==})}

def room_next(+m: Nat, +u: Nat, +mm: Nat, +q: Nat, +k: Nat, +q1: Nat, +k1: Nat, +x: Nat, +le: T.Le(1n+Ov1.far_off(q1, k1), Ov1.far_off(q, k)), h: Ov1.Room(m, u, mm, q, k, x)) -> Room1(m, u, mm, q1, k1, x):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{Ov1.owe_to(m, u, Nat.mul(2n, Ov1.far_off(q, k)), Nat.add(Nat.mul(30n, x), 717n), Nat.mul(2n, 1n+Ov1.far_off(q1, k1)), Nat.add(Nat.mul(30n, x), 717n),
        T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.V{1n}, T.Times{2n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [Ov1.far_off(q1, k1), Nat.add(Nat.mul(30n, x), 717n), Ov1.far_off(q, k)], (le, (le, Unit{})), {==}), a)}

# A tick with a push in vain makes one of the ticks that may.
def spent(k: Nat, +m: Nat, +u: Nat, +m1: Nat, +m2: Nat, +q: Nat, +q1: Nat, +x: Nat, +t1: Nat, +z: T.Le(q, 0n), +y: Two.Same(q1, 4n), +k8: T.Le(k, 8n), +reach: Ov1.Reach(t1, 1n, q, k), +room: Ov1.Room(m, u, Nat.add(m1, m2), q, k, x), a: Ov1.Due(True{}, m1, k), b: Ov1.Due(True{}, m2, k)) -> Shut(m, u, Nat.add(m1, m2), q1, x, t1):
  match k:
    case 1n+(+k):
      (k, (reach_next(t1, q, 1n+k, q1, k, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{4n}, T.V{2n}}], [q, k, q1], (z, (Two.same_r(q1, 4n, y), Unit{})), {==}), reach), (A.le_trans(k, 1n+k, 8n, A.le_succ(k), k8),
        room_next(m, u, Nat.add(m1, m2), q, 1n+k, q1, k, x, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.K{4n}}], [q1, k, q], (Two.same_l(q1, 4n, y), Unit{}), {==}), room))))
    case 0n:
      match a:
        case Inl{+a}:
          Two.is_clash(Shut(m, u, Nat.add(m1, m2), q1, x, t1), a)
        case Inr{+a}:
          match b:
            case Inl{+b}:
              Two.is_clash(Shut(m, u, Nat.add(m1, m2), q1, x, t1), b)
            case Inr{+b}:
              (0n, (reach_next(t1, q, 0n, q1, 0n, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.K{0n}}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Times{5n, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [q, q1], (z, Unit{}), {==}), reach), ({==}, Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [m1, m2], (a, (b, Unit{})), {==})})))

def due_true(+fire: Bool, +mi: Nat, +k: Nat, +y: M.Yes(fire), h: Ov1.Due(fire, mi, k)) -> Ov1.Due(True{}, mi, k):
  %y : Ov1.Due(_, mi, k)
  h

def four_next(c: Nat, +y: M.Yes(fires(c))) -> T.Le(4n, until(B.later(B.later(c)))):
  match c:
    case 0n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(0n)))), y)
    case 1n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(1n)))), y)
    case 2n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(2n)))), y)
    case 3n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(3n)))), y)
    case 4n:
      {==}
    case 5n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(5n)))), y)
    case 6n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(6n)))), y)
    case 7n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(7n)))), y)
    case 8n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(8n)))), y)
    case 9n:
      {==}
    case 10n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(10n)))), y)
    case 11n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(11n)))), y)
    case 12n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(12n)))), y)
    case 13n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(13n)))), y)
    case 14n:
      {==}
    case 15n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(15n)))), y)
    case 16n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(16n)))), y)
    case 17n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(17n)))), y)
    case 18n:
      Two.is_clash(T.Le(4n, until(B.later(B.later(18n)))), y)
    case 19n+(+c):
      {==}

def four_low(+c: Nat, +m: Nat, +u: Nat, +m1: Nat, +m2: Nat, +k: Nat, +x: Nat, +t1: Nat, +k8: T.Le(k, 8n), +reach: Ov1.Reach(t1, 1n, until(B.later(c)), k), +room: Ov1.Room(m, u, Nat.add(m1, m2), until(B.later(c)), k, x), +d1: Ov1.Due(True{}, m1, k), +d2: Ov1.Due(True{}, m2, k), +y: M.Yes(fires(c)),
  +h: M.Both(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n))) -> Shut(m, u, Nat.add(m1, m2), until(B.later(B.later(c))), x, t1):
  +z = {M.fst(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n), h) : T.Le(until(B.later(c)), 0n)}
  +lo4 = {M.snd(T.Le(until(B.later(c)), 0n), T.Le(until(B.later(B.later(c))), 4n), h) : T.Le(until(B.later(B.later(c))), 4n)}
  +sm = {(lo4, four_next(c, y)) : Two.Same(until(B.later(B.later(c))), 4n)}
  spent(k, m, u, m1, m2, until(B.later(c)), until(B.later(B.later(c))), x, t1, z, sm, k8, reach, room, d1, d2)

def wait_on(+c: Nat, +m: Nat, +u: Nat, +mm: Nat, +k: Nat, +x: Nat, +t1: Nat, +k8: T.Le(k, 8n), +reach: Ov1.Reach(t1, 1n, until(B.later(c)), k), +room: Ov1.Room(m, u, mm, until(B.later(c)), k, x), +h: Two.Same(until(B.later(c)), 1n+until(B.later(B.later(c))))) ->
    Shut(m, u, mm, until(B.later(B.later(c))), x, t1):
  +e1 = {Two.same_l(until(B.later(c)), 1n+until(B.later(B.later(c))), h) : T.Le(until(B.later(c)), 1n+until(B.later(B.later(c))))}
  +e2 = {Two.same_r(until(B.later(c)), 1n+until(B.later(B.later(c))), h) : T.Le(1n+until(B.later(B.later(c))), until(B.later(c)))}
  (k, (reach_next(t1, until(B.later(c)), k, until(B.later(B.later(c))), k, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}], [until(B.later(c)), k, until(B.later(B.later(c)))], (e1, Unit{}), {==}), reach), (k8,
    room_next(m, u, mm, until(B.later(c)), k, until(B.later(B.later(c))), k, x, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [until(B.later(B.later(c))), k, until(B.later(c))], (e2, Unit{}), {==}), room))))

def shut_ok(+c: Nat, b: Beat(c), +m: Nat, +u: Nat, +m1: Nat, +m2: Nat, +k: Nat, +x: Nat, +t1: Nat, +k8: T.Le(k, 8n), +reach: Ov1.Reach(t1, 1n, until(B.later(c)), k), +room: Ov1.Room(m, u, Nat.add(m1, m2), until(B.later(c)), k, x), +d1: Ov1.Due(fires(c), m1, k), +d2: Ov1.Due(fires(c), m2, k)) ->
    Shut(m, u, Nat.add(m1, m2), until(B.later(B.later(c))), x, t1):
  match b:
    case Inl{h}:
      (+y, h1) = h
      four_low(c, m, u, m1, m2, k, x, t1, k8, reach, room, due_true(fires(c), m1, k, y, d1), due_true(fires(c), m2, k, y, d2), y, h1)
    case Inr{h}:
      (y, h1) = h
      wait_on(c, m, u, Nat.add(m1, m2), k, x, t1, k8, reach, room, h1)

def ending(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(Nat.add(hc, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(Nat.add(hs, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), jc, gc), +lb: Ledger(m, Nat.add(l, dm), js, gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 599n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, Nat.add(h0, 13n))>, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +k: Nat, +ec: Nat, +es: Nat, +cl1: K.Clk(t, c1, p1), +cl2: K.Clk(t, c2, p2), +k_lc: Lp.Line(m, l, hc, jc, gc, Two.Sk{a1, a2, f}, bc, lc, ec, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(6n, done)), +k_ls: Lp.Line(m, l, hs, js, gs, Two.Sk{s1, s2, h}, bs, ls, es, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(7n, done)), +k_lk: Lp.Lack(warm, m, Nat.add(l, dm), Nat.add(Two.total(0n, done), Two.total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(m1, m2), Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(c1, c2)), +k_kp: Lp.Keep(h0, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), +k_nl: {lost == False{} : Bool}, +od: Two.Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{}),
  +o0: Two.Same(Nat.add(0n, Two.total(0n, done)), 1n), +o1: Two.Same(Nat.add(0n, Two.total(1n, done)), 1n), +o6: Two.Slot(bc, nc, 0n, Two.total(6n, done)), +o7: Two.Slot(bs, ns, 0n, Two.total(7n, done)), +w4: T.Le(Nat.add(w1, w2), 4n), +c58: T.Le(Nat.add(c1, c2), 58n), +tx: Nat, +far: Two.Far_o(tx, bo, lo), +sh: Shut(m, Nat.add(l, dm), Nat.add(m1, m2), until(B.later(B.later(clock))), Nat.add(Nat.add(sold, s0), Two.size(bo)), tx)) ->
    Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Two.mt3(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, Nil{}, sold, lost}, v1, v2, q1, q2, B.later(clock), fault)):
  (+kx, +z1) = sh
  (+rx, +z2) = z1
  (+kx8, +rm) = z2
  +sa = {line_same(m, l, hc, jc, gc, Two.Sk{a1, a2, f}, bc, lc, ec, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(6n, done), k_lc) : Two.Same(Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), jc)}
  +sb = {line_same(m, l, hs, js, gs, Two.Sk{s1, s2, h}, bs, ls, es, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(7n, done), k_ls) : Two.Same(Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), js)}
  (c1, (c2, (tx, (kx, (ec, (es, (gc, (gs, (cl1, (cl2, (ca, (cb, (store_ok(m, l, da, Fe.due_of(v1, ga, da, ba, oa), v1, hc, jc, gc, Two.Sk{a1, a2, f}, bc, nc, lc, ec, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(6n, done), Nat.add(c1, c2), Nat.add(w1, w2), h0, c0, w4, cr1, tc, hj1, k_kp, o6, k_lc), (store_ok(m, l, db, Fe.due_of(v2, gb, db, bb, ob), v2, hs, js, gs, Two.Sk{s1, s2, h}, bs, ns, ls, es, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(7n, done), Nat.add(c1, c2), Nat.add(w1, w2), h0, c0, w4, cr2, ts, hj2, k_kp, o7, k_ls), (ledger_on(m, Nat.add(l, dm), jc, Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), gc, Two.same_r(Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), jc, sa), la), (ledger_on(m, Nat.add(l, dm), js, Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), gs, Two.same_r(Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), js, sb), lb), (Inl{{==}}, (far, (rx, (kx8, (rm, (debt_ok(warm, m, l, dm, Two.total(0n, done), Two.total(1n, done), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(m1, m2), Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(c1, c2), h0, c0, jc, js, gc, gs, hl, c58, o0, o1, k_kp, old, cold, tc, ts, sa, sb, la, lb, k_lk), (Two.or_no(fault, lost, fo, k_nl), Two.ord_over(bo, no, bc, nc, bs, ns, done, od))))))))))))))))))))))))

def ended(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(Nat.add(hc, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(Nat.add(hs, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), jc, gc), +lb: Ledger(m, Nat.add(l, dm), js, gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 599n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, Nat.add(h0, 13n))>, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +k: Nat, +ec: Nat, +es: Nat, +cl1: K.Clk(t, c1, p1), +cl2: K.Clk(t, c2, p2), +k_lc: Lp.Line(m, l, hc, jc, gc, Two.Sk{a1, a2, f}, bc, lc, ec, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(6n, done)), +k_ls: Lp.Line(m, l, hs, js, gs, Two.Sk{s1, s2, h}, bs, ls, es, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(7n, done)), +k_lk: Lp.Lack(warm, m, Nat.add(l, dm), Nat.add(Two.total(0n, done), Two.total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(m1, m2), Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(c1, c2)), +k_d1: Lp.Dues(fires(clock), Two.total(0n, done), m1, k), +k_d2: Lp.Dues(fires(clock), Two.total(1n, done), m2, k), +k_kp: Lp.Keep(h0, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), +k_nl: {lost == False{} : Bool}, +od: Two.Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{}),
  +o0: Two.Same(Nat.add(0n, Two.total(0n, done)), 1n), +o1: Two.Same(Nat.add(0n, Two.total(1n, done)), 1n), +o6: Two.Slot(bc, nc, 0n, Two.total(6n, done)), +o7: Two.Slot(bs, ns, 0n, Two.total(7n, done)), +w4: T.Le(Nat.add(w1, w2), 4n), +c58: T.Le(Nat.add(c1, c2), 58n), +k8: T.Le(k, 8n), +room: Ov1.Room(m, Nat.add(l, dm), Nat.add(m1, m2), until(B.later(clock)), k, Nat.add(Nat.add(sold, s0), Two.size(bo))),
  +st: Sigma<&2, &2, Nat, +t1_ => M.Both(Two.Far_o(t1_, bo, lo), Ov1.Reach(t1_, 1n, until(B.later(clock)), k))>) ->
    Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Two.mt3(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, Nil{}, sold, lost}, v1, v2, q1, q2, B.later(clock), fault)):
  (+tx, +z1) = st
  (+far, +reach) = z1
  ending(t, m, l, dm, jc, js, hc, hs, gc, gs, s0, h0, c0, ga, da, ba, oa, gb, db, bb, ob, v1, v2, q1, q2, clock, warm, fault, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost, hl, tc, ts, fo, cr1, cr2, ca, cb, hj1, hj2, la, lb, old, cold, c1, c2, w1, w2, tt, k, ec, es, cl1, cl2, k_lc, k_ls, k_lk, k_kp, k_nl, od, o0, o1, o6, o7, w4, c58, tx, far,
    shut_ok(clock, beat(clock), m, Nat.add(l, dm), m1, m2, k, Nat.add(Nat.add(sold, s0), Two.size(bo)), tx, k8, reach, room, due_seen(Two.total(0n, done), fires(clock), m1, k, o0, k_d1), due_seen(Two.total(1n, done), fires(clock), m2, k, o1, k_d2)))

def settled(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(Nat.add(hc, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(Nat.add(hs, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), jc, gc), +lb: Ledger(m, Nat.add(l, dm), js, gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 599n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, Nat.add(h0, 13n))>, +c1: Nat, +c2: Nat, +w1: Nat, +w2: Nat, +tt: Nat, +k: Nat, +ec: Nat, +es: Nat, +k_ov1: Lp.Oven(t, p1, c1, w1, Two.total(0n, done)), +k_ov2: Lp.Oven(t, p2, c2, w2, Two.total(1n, done)), +k_lc: Lp.Line(m, l, hc, jc, gc, Two.Sk{a1, a2, f}, bc, lc, ec, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(6n, done)), +k_ls: Lp.Line(m, l, hs, js, gs, Two.Sk{s1, s2, h}, bs, ls, es, Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2)), Two.total(7n, done)), +k_lk: Lp.Lack(warm, m, Nat.add(l, dm), Nat.add(Two.total(0n, done), Two.total(1n, done)), Nat.add(w1, w2), Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(m1, m2), Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(c1, c2)), +k_sh: Ov1.Shop(m, Nat.add(l, dm), until(B.later(clock)), k, Two.total(3n, done), tt, Nat.add(m1, m2), Nat.add(c1, c2), Nat.add(sold, s0), bo, lo), +k_d1: Lp.Dues(fires(clock), Two.total(0n, done), m1, k), +k_d2: Lp.Dues(fires(clock), Two.total(1n, done), m2, k), +k_kp: Lp.Keep(h0, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(Nat.add(Nat.add(sold, s0), Two.size(bo)), Nat.add(m1, m2))), +k_nl: {lost == False{} : Bool}, +od: Two.Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{}),
  +o0: Two.Same(Nat.add(0n, Two.total(0n, done)), 1n), +o1: Two.Same(Nat.add(0n, Two.total(1n, done)), 1n), +o3: Two.Slot(bo, no, 0n, Two.total(3n, done)), +o6: Two.Slot(bc, nc, 0n, Two.total(6n, done)), +o7: Two.Slot(bs, ns, 0n, Two.total(7n, done))) ->
    Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Two.mt3(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, Nil{}, sold, lost}, v1, v2, q1, q2, B.later(clock), fault)):
  (+cl1, +w1v) = k_ov1
  (+cl2, +w2v) = k_ov2
  (+far, +i1) = k_sh
  (+reach, +i2) = i1
  (+k8, +i3) = i2
  (+room, debt) = i3
  +w4 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{4n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{3n}}}, T.Claim{T.V{2n}, T.K{1n}}], [w1, w2, Two.total(1n, done)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{3n}, T.Times{2n, T.V{2n}}}, T.K{1n}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [w1, w2, Two.total(1n, done), Two.total(0n, done)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{3n}}}, T.Claim{T.V{2n}, T.K{1n}}], [w1, w2, Two.total(0n, done), Two.total(1n, done)], (w1v, (w2v, (seen_most(Two.total(0n, done), o0), Unit{}))), {==}) : T.Le(Nat.add(w1, w2), Nat.add(Nat.add(Two.total(0n, done), Nat.mul(2n, Two.total(1n, done))), 1n))}, (seen_most(Two.total(0n, done), o0), (seen_most(Two.total(1n, done), o1), Unit{}))), {==}) : T.Le(Nat.add(w1, w2), Nat.add(Two.total(1n, done), 3n))}, (seen_most(Two.total(1n, done), o1), Unit{})), {==}) : T.Le(Nat.add(w1, w2), 4n)}
  +c58 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{58n}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{29n}}], [c1, c2], (K.clk_le(t, c1, p1, cl1), (K.clk_le(t, c2, p2, cl2), Unit{})), {==}) : T.Le(Nat.add(c1, c2), 58n)}
  ended(t, m, l, dm, jc, js, hc, hs, gc, gs, s0, h0, c0, ga, da, ba, oa, gb, db, bb, ob, v1, v2, q1, q2, clock, warm, fault, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost, hl, tc, ts, fo, cr1, cr2, ca, cb, hj1, hj2, la, lb, old, cold, c1, c2, w1, w2, tt, k, ec, es, cl1, cl2, k_lc, k_ls, k_lk, k_d1, k_d2, k_kp, k_nl, od, o0, o1, o6, o7, w4, c58, k8, room, still(bo, no, lo, tt, until(B.later(clock)), k, Two.total(3n, done), far, o3, reach))

def settle_ok(st: Two.St, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(Nat.add(hc, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(Nat.add(hs, Nat.mul(30n, h0)), Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), jc, gc), +lb: Ledger(m, Nat.add(l, dm), js, gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 599n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, Nat.add(h0, 13n))>, +hy: Lp.Through(B.tick_of(B.later(clock), warm), t, m, l, Nat.add(l, dm), until(B.later(clock)), jc, js, hc, hs, gc, gs, s0, h0, c0, st)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Two.mt3(st, v1, v2, q1, q2, B.later(clock), fault)):
  match st:
    case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Nil{}, +sold, +lost}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+w1, +q_3) = q_2
      (+w2, +q_4) = q_3
      (+tt, +q_5) = q_4
      (+k, +q_6) = q_5
      (+ec, +q_7) = q_6
      (+es, +q_8) = q_7
      (+k_ov1, +q_9) = q_8
      (+k_ov2, +q_10) = q_9
      (+k_lc, +q_11) = q_10
      (+k_ls, +q_12) = q_11
      (+k_lk, +q_13) = q_12
      (+k_sh, +q_14) = q_13
      (+k_d1, +q_15) = q_14
      (+k_d2, +q_16) = q_15
      (+k_kp, +q_17) = q_16
      (+k_nl, +od) = q_17
      (+o0, +r_1) = od
      (+o1, +r_2) = r_1
      (+o3, +r_3) = r_2
      (+o6, +r_4) = r_3
      (+o7, r_5) = r_4
      settled(t, m, l, dm, jc, js, hc, hs, gc, gs, s0, h0, c0, ga, da, ba, oa, gb, db, bb, ob, v1, v2, q1, q2, clock, warm, fault, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost, hl, tc, ts, fo, cr1, cr2, ca, cb, hj1, hj2, la, lb, old, cold, c1, c2, w1, w2, tt, k, ec, es, k_ov1, k_ov2, k_lc, k_ls, k_lk, k_sh, k_d1, k_d2, k_kp, k_nl, od, o0, o1, o3, o6, o7)
    case Two.St{z, done, Con{i, r}, sold, lost}:
      Two.is_clash(Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Two.mt3(Two.St{z, done, Con{i, r}, sold, lost}, v1, v2, q1, q2, B.later(clock), fault)), hy)

# ---- The start of a tick ----

def cold_start(+warm: Bool, +a: Nat, +n: Nat, +hh: Nat, +n3: T.Le(n, 3n), h: Either<&2, &2, M.Yes(warm), T.Le(a, 0n)>) -> Either<&2, &2, M.Yes(warm), T.Le(Nat.add(Nat.add(a, n), hh), Nat.add(hh, 13n))>:
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+z}:
      Inr{T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{2n}, T.K{13n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n, hh], (z, (n3, Unit{})), {==})}

# One item or none in a tick.
def rb(b: Bool) -> R.Rate:
  R.Rate{M.ones(b), 0n}

# ns0, gs0: items of the sand line and its credit before the feed.
def tick2_ok(f2: Two.Fd, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +e1: Bool, +e2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +v1: Nat, +q1: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +tt: Nat, +k: Nat, +ck1: K.Clk(t, c1, p1), +ck2: K.Clk(t, c2, p2), +fic: Two.Fits(Two.Sk{a1, a2, f}), +fis: Two.Fits(Two.Sk{s1, s2, h}), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, +far: Two.Far_o(tt, bo, lo), +reach: Ov1.Reach(tt, 0n, until(B.later(clock)), k), +k8: T.Le(k, 8n), +room: Room1(m, dm, Nat.add(m1, m2), until(B.later(clock)), k, Nat.add(s0, Two.size(bo))), +debt: Ov1.Debt(m, dm, 599n, Nat.add(m1, m2), Nat.add(s0, Two.size(bo)), Nat.add(c1, c2)), +fo: {fault == False{} : Bool}, +ec: Nat, +gc: Nat, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +hbc: Two.Belt_f(ec, bc, lc), +tc: T.Le(gc, Nat.mul(150n, m)), +kc_: Ln.K_k(m, l, Ln.held_k(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(c1, c2)), gc, Two.len_f(ec, bc), 0n, 0n), +la: Ledger(m, Nat.add(l, dm), Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gc), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +ns0: Nat, +gs0: Nat, +old: Ledger(m, dm, Nat.add(ns0, Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gs0), +ok: T.Le(Fe.due_of(Fe.lev(f2), gb, db, bb, ob), db),
  +hs_: Ln.Fed_k(m, l, 1n+db, Nat.add(s1, s2), Nat.add(c1, c2), ls, Ln.stock_k(m, ns0, Nat.add(c1, c2), gs0), Fe.scaled(gb, db, bb, ob, f2)), +os: Two.Fedo7(bo, no, bc, nc, f2)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Pair.mt2(f2, v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, B.tick_of(B.later(clock), warm), B.later(clock), fault)):
  match f2:
    case Two.Fd{+v2, +q2, +bs, +ns, +todo}:
      (+gs, +x1) = hs_
      (+es, +x2) = x1
      (+cr2, +x3) = x2
      (+hbs, +x4) = x3
      (+ts, +x5) = x4
      (+ks_, +kps) = x5
      +od = {os : Two.Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)}
      +lb = {ledger_fed(m, l, dm, ns0, Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2), gs0, gs, hl, old, debt, kps) : Ledger(m, Nat.add(l, dm), Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gs)}
      +cb = {Fe.calm_on(Nat.is_le(5n, v2), gb, db, bb, ob, v2, {==}, ok) : Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob))}
      settle_ok(Pair.mrun(44n, K.gain_of(t), K.full_of(t), e1, e2, B.tick_of(B.later(clock), warm), Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), t, m, l, dm, Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), Ln.held_k(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(c1, c2)), Ln.held_k(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(c1, c2)), gc, gs, s0, Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2), ga, da, ba, oa, gb, db, bb, ob, v1, v2, q1, q2, clock, warm, fault, hl, tc, ts, fo, cr1, cr2, ca, cb, T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{2n}}}, T.V{1n}}}, [], [Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(c1, c2), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{2n}}}, T.V{1n}}}, [], [Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(c1, c2), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))], Unit{}, {==}), la, lb, debt, cold_start(warm, Nat.add(a1, a2), Two.size(bc), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Two.size_most(bc), cold),
        Lp.run_ok(44n, B.tick_of(B.later(clock), warm), t, m, l, Nat.add(l, dm), until(B.later(clock)), Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), Ln.held_k(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(c1, c2)), Ln.held_k(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(c1, c2)), gc, gs, s0, Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2), hl, until_low(B.later(clock)), fires_zero(clock), tc, ts, T.lin(T.Claim{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{2n}}, T.Times{30n, T.V{1n}}}}, [], [Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2)], Unit{}, {==}), T.lin(T.Claim{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.V{2n}}, T.Times{30n, T.V{1n}}}}, [], [Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2)], Unit{}, {==}), e1, e2, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}, (c1, (c2, (0n, (0n, (tt, (k, (ec, (es, ((ck1, {==}), ((ck2, {==}), ((fic, (hbc, (Inl{{==}}, (kc_, (A.le_refl(Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)))), A.le_refl(Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))))))))), ((fis, (hbs, (Inl{{==}}, (ks_, (A.le_refl(Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)))), A.le_refl(Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))))))))), (Inl{{==}}, ((far, (reach, (k8, (room_start(m, l, dm, Nat.add(m1, m2), until(B.later(clock)), k, Nat.add(s0, Two.size(bo)), hl, room), debt_start(m, l, dm, Nat.add(m1, m2), Nat.add(s0, Two.size(bo)), Nat.add(c1, c2), hl, debt))))), (Inl{{==}}, (Inl{{==}}, (((T.lin(T.Claim{T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.Times{30n, T.V{1n}}}, T.Plus{T.Times{30n, T.V{1n}}, T.V{0n}}}, [], [Nat.add(c1, c2), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.K{0n}, T.V{1n}}, T.Times{30n, T.V{0n}}}}, [], [Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2)], Unit{}, {==})), A.le_refl(Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)))), ({==}, od))))))))))))))))))))

def lev_f1(+bc: Two.Pos, +nc: Nat, +lc: U32, +v1: Nat, +ba: Bool, +order: +List<Nat>) -> Nat:
  Fe.lev(Two.mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order))

# What the sand inlet owes after its feed, less than an item. The feed comes after the lead's.
def All2(f1: Two.Fd, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v2: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat) -> Data:
  match f1:
    case Two.Fd{v1, q1, bc, nc, +todo}:
      T.Le(Fe.due_of(Fe.lev(Two.mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo)), gb, db, bb, ob), db)

def tick1_ok(f1: Two.Fd, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +e1: Bool, +e2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +tt: Nat, +k: Nat, +ck1: K.Clk(t, c1, p1), +ck2: K.Clk(t, c2, p2), +fic: Two.Fits(Two.Sk{a1, a2, f}), +fis: Two.Fits(Two.Sk{s1, s2, h}), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, +far: Two.Far_o(tt, bo, lo), +reach: Ov1.Reach(tt, 0n, until(B.later(clock)), k), +k8: T.Le(k, 8n), +room: Room1(m, dm, Nat.add(m1, m2), until(B.later(clock)), k, Nat.add(s0, Two.size(bo))), +debt: Ov1.Debt(m, dm, 599n, Nat.add(m1, m2), Nat.add(s0, Two.size(bo)), Nat.add(c1, c2)), +fo: {fault == False{} : Bool}, +nc0: Nat, +gc0: Nat, +old: Ledger(m, dm, Nat.add(nc0, Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gc0), +ok1: T.Le(Fe.due_of(Fe.lev(f1), ga, da, ba, oa), da),
  +hc_: Ln.Fed_k(m, l, 1n+da, Nat.add(a1, a2), Nat.add(c1, c2), lc, Ln.stock_k(m, nc0, Nat.add(c1, c2), gc0), Fe.scaled(ga, da, ba, oa, f1)), +oc: Two.Fedo6(bo, no, bs, ns, f1),
  +gs: Nat, +es: Nat, +cb0: Fe.Calm(db, v2, ob), +ss: Store(m, l, db, ob, v2, gs, Two.Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2)), +lb0: Ledger(m, dm, Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gs), +hn: T.Le(gb, db), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)),
  ok2: All2(f1, gb, db, bb, ob, v2, bs, ls, ns)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Pair.mt1(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, rb(bb), v2, B.tick_of(B.later(clock), warm), B.later(clock), fault)):
  match f1:
    case Two.Fd{+v1, +q1, +bc, +nc, +todo}:
      (+gc, +x1) = hc_
      (+ec, +x2) = x1
      (+cr1, +x3) = x2
      (+hbc, +x4) = x3
      (+tc, +x5) = x4
      (+kc_, +kpc) = x5
      (sf, +y1) = ss
      (+cr, +y2) = y1
      (+top, +y3) = y2
      (+hbs, +y4) = y3
      (+he, +ks_) = y4
      +od = {oc : Two.Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, todo)}
      +la = {ledger_fed(m, l, dm, nc0, Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2)), Nat.add(c1, c2), gc0, gc, hl, old, debt, kpc) : Ledger(m, Nat.add(l, dm), Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gc)}
      +ca = {Fe.calm_on(Nat.is_le(5n, v1), ga, da, ba, oa, v1, {==}, ok1) : Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa))}
      +ok3 = {ok2 : T.Le(Fe.due_of(Fe.lev(Two.mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo)), gb, db, bb, ob), db)}
      tick2_ok(Two.mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo), t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e1, e2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, v1, q1, clock, warm, fault, c1, c2, tt, k, ck1, ck2, fic, fis, cold, far, reach, k8, room, debt, fo, ec, gc, cr1, hbc, tc, kc_, la, ca, Nat.add(Nat.add(s1, s2), Two.size(bs)), gs, lb0, ok3,
        Fe.feed_any(m, l, gb, db, bb, ob, v2, Nat.add(s1, s2), Nat.add(c1, c2), ls, 7n, bs, ns, todo, gs, es, hn, cb0, hl, ok3, use2, cr, hbs, he, top, ks_, Fe.pick(bb, gb, db, ob, v2)),
        Two.fedo7_ok(bo, no, bc, nc, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo, od))

def tick0_ok(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +e1: Bool, +e2: Bool, +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)), +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +tt: Nat, +k: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat,
  +ok1: T.Le(Fe.due_of(Fe.lev(Two.mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order)), ga, da, ba, oa), da), +ok2: All2(Two.mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order), gb, db, bb, ob, v2, bs, ls, ns),
  +ck1: K.Clk(t, c1, p1), +ck2: K.Clk(t, c2, p2), +ca: Fe.Calm(da, v1, oa), +cb: Fe.Calm(db, v2, ob), +sc: Store(m, l, da, oa, v1, gc, Two.Sk{a1, a2, f}, bc, lc, ec, Nat.add(c1, c2)), +ss: Store(m, l, db, ob, v2, gs, Two.Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2)), +la: Ledger(m, dm, Nat.add(Nat.add(Nat.add(a1, a2), Two.size(bc)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gc), +lb: Ledger(m, dm, Nat.add(Nat.add(Nat.add(s1, s2), Two.size(bs)), Nat.add(Nat.add(s0, Two.size(bo)), Nat.add(m1, m2))), gs), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, +far: Two.Far_o(tt, bo, lo), +reach: Ov1.Reach(tt, 0n, until(B.later(clock)), k), +k8: T.Le(k, 8n), +room: Room1(m, dm, Nat.add(m1, m2), until(B.later(clock)), k, Nat.add(s0, Two.size(bo))), +debt: Ov1.Debt(m, dm, 599n, Nat.add(m1, m2), Nat.add(s0, Two.size(bo)), Nat.add(c1, c2)), +fo: {fault == False{} : Bool}, +od: Two.Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, order)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Pair.mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), Two.U{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault})):
  (+fic, +y1) = sc
  (+cr, +y2) = y1
  (+top, +y3) = y2
  (+hbc, +y4) = y3
  (+he, +kc_) = y4
  (+fis, sz) = ss
  tick1_ok(Two.mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order), t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e1, e2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, v2, clock, warm, fault, c1, c2, tt, k, ck1, ck2, fic, fis, cold, far, reach, k8, room, debt, fo, Nat.add(Nat.add(a1, a2), Two.size(bc)), gc, la, ok1,
    Fe.feed_any(m, l, ga, da, ba, oa, v1, Nat.add(a1, a2), Nat.add(c1, c2), lc, 6n, bc, nc, order, gc, ec, hn1, ca, hl, ok1, use1, cr, hbc, he, top, kc_, Fe.pick(ba, ga, da, oa, v1)),
    Two.fedo6_ok(bo, no, bs, ns, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order, od), gs, es, cb, ss, lb, hn2, use2, ok2)

# A tick keeps the state, whatever comes, in any order of the kilns' neighbours and both timings.
def tick_ok(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +e1: Bool, +e2: Bool, +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)), +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +tt: Nat, +k: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat,
  +ok1: T.Le(Fe.due_of(Fe.lev(Two.mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order)), ga, da, ba, oa), da), +ok2: All2(Two.mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order), gb, db, bb, ob, v2, bs, ls, ns),
  +hy: State(t, m, l, dm, da, db, oa, ob, s0, c1, c2, tt, k, ec, es, gc, gs, Two.U{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault})) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Pair.mtick(K.gain_of(t), K.full_of(t), e1, e2, rb(ba), rb(bb), Two.U{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault})):
  (+ck1, +i0) = hy
  (+ck2, +i1) = i0
  (+ca, +i2) = i1
  (+cb, +i3) = i2
  (+sc, +i4) = i3
  (+ss, +i5) = i4
  (+la, +i6) = i5
  (+lb, +i7) = i6
  (+cold, +i8) = i7
  (+far, +i9) = i8
  (+reach, +i10) = i9
  (+k8, +i11) = i10
  (+room, +i12) = i11
  (+debt, +i13) = i12
  (+fo, +od) = i13
  tick0_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e1, e2, hn1, hn2, use1, use2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, order, v1, v2, clock, warm, fault, c1, c2, tt, k, ec, es, gc, gs, ok1, ok2, ck1, ck2, ca, cb, sc, ss, la, lb, cold, far, reach, k8, room, debt, fo, od)
