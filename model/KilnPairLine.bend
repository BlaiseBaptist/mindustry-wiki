import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The supply lines of the 2x6 with two kilns: what the feeds put on the belts for lead
# and sand, and how much is held when a belt is full. A kiln uses an item of each in 30 ticks,
# or in 29 where Float timing ends a craft a tick early: that tick counts as two.
# Written by explore/metaglass/two/line.py.


# ---- The supply line: what the print holds as supply, in kiln-ticks ----
#
# m, l: the kilns owe l / m of a tick a tick. t: supply in both kilns and on
# the belt. c: ticks both crafts still take at least. g: the feed's credit, 30 m
# for an item. w: ticks of work done in this tick. d: 1 once the belt had its visit.

def held_k(+t: Nat, +c: Nat) -> Nat:
  Nat.add(Nat.mul(30n, t), c)

def stock_k(+m: Nat, +t: Nat, +c: Nat, +g: Nat) -> Nat:
  Nat.add(Nat.mul(m, held_k(t, c)), g)

def K1_k(+m: Nat, +l: Nat, +g: Nat, +n: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(g, Nat.mul(l, Nat.add(n, d))), Nat.add(Nat.mul(150n, m), Nat.mul(8n, l)))

def K2_k(+m: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, d)))), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g))

# The credit doesn't run over before the entrance opens, or there is plenty.
def K_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  Either<&2, &2, K1_k(m, l, g, n, d), K2_k(m, h, g, n, w, d)>

# z: what was held when the tick began.
def Kept_k(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g)), T.Le(Nat.mul(m, 603n), Nat.add(Nat.mul(m, Nat.add(h, w)), g))>

def K_more_k(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +w: Nat, +w1: Nat, +d: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: K_k(m, l, h, g, n, w, d)) -> K_k(m, l, h1, g, n, w1, d):
  match k:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, d)))), Nat.mul(m, Nat.add(h1, Nat.add(w1, 14n))), g, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w1, 14n)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{14n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [h, w, h1, w1], (le, Unit{}), {==})), Unit{})), {==})}

def Kept_more_k(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +h1: Nat, +g: Nat, +w: Nat, +w1: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: Kept_k(m, l, z, h, g, w)) -> Kept_k(m, l, z, h1, g, w1):
  match k:
    case Inl{+a}:
      Inl{A.le_trans(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, Two.mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}
    case Inr{+a}:
      Inr{A.le_trans(Nat.mul(m, 603n), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, Two.mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}

# The belt's visit brought the last item nearer.
def K_near_k(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, n: Nat, +n1: Nat, +w: Nat, +le: T.Le(h, h1), +up: T.Le(n1, A.pred(n)), +top: T.Le(g, Nat.mul(150n, m)), k: K_k(m, l, h, g, n, w, 0n)) -> K_k(m, l, h1, g, n1, w, 1n):
  match n:
    case 0n:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(1n, l)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{150n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, Nat.mul(1n, l), Nat.mul(l, 1n)], (top, (Two.mul_up(l, Nat.add(n1, 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [n1], (up, Unit{}), {==})), (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}))), {==}) : T.Le(Nat.add(g, Nat.mul(l, Nat.add(n1, 1n))), Nat.add(Nat.mul(150n, m), Nat.mul(1n, l)))}, (Two.one_mul(l), Unit{})), {==})}
    case 1n+(+n):
      match k:
        case Inl{+a}:
          Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, T.Claim{T.V{1n}, T.V{4n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(l, Nat.add(1n+n, 0n))], (a, (Two.mul_up(l, Nat.add(n1, 1n), Nat.add(1n+n, 0n), Two.near_one(n1, n, up)), Unit{})), {==})}
        case Inr{+a}:
          Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n1, 1n)))), Nat.mul(m, Nat.add(h1, Nat.add(w, 14n))), g, Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(1n+n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w, 14n)), A.add_le_add_r(h, h1, Nat.add(w, 14n), le)), (Two.mul_up(m, Nat.add(599n, Nat.mul(4n, Nat.add(n1, 1n))), Nat.add(599n, Nat.mul(4n, Nat.add(1n+n, 0n))), T.lin(T.Claim{T.Plus{T.K{599n}, T.Times{4n, T.Plus{T.V{0n}, T.K{1n}}}}, T.Plus{T.K{599n}, T.Times{4n, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}], [n1, n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}], [n1, n], (Two.near_one(n1, n, up), (Two.near_one(n1, n, up), (Two.near_one(n1, n, up), Unit{}))), {==}) : T.Le(Nat.mul(3n, n1), Nat.mul(3n, n))}, (Two.near_one(n1, n, up), Unit{})), {==})), Unit{}))), {==})}

# The belt waits because both kilns are full.
def K_jam_k.if(b: Bool, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le(600n, h), +n10: T.Le(n, 10n),
  +e: {Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(150n, m), Nat.mul(8n, l))) == b : Bool}) -> K_k(m, l, h, g, n, w, 1n):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{115n, T.V{3n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}], [Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g, m, Nat.mul(m, 614n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{115n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{144n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{643n, T.V{1n}}}, T.Claim{T.Times{614n, T.V{1n}}, T.V{3n}}], [Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 614n), Nat.mul(m, 643n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{144n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{146n, T.V{1n}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 643n), l], ({T.lin(T.Claim{T.Plus{T.Times{146n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{150n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{0n}}}], [m, g, l], ({T.lin(T.Claim{T.Plus{T.Times{150n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{150n, T.V{0n}}, T.Times{8n, T.V{2n}}}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{11n, T.V{2n}}}], [m, g, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 11n)], (A.succ_le_of_lt(Nat.add(Nat.mul(150n, m), Nat.mul(8n, l)), Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), A.lt_of_le_false(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(150n, m), Nat.mul(8n, l)), e)), (Two.mul_up(l, Nat.add(n, 1n), 11n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{11n}}, [T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, Unit{}), {==})), (Two.same_l(Nat.mul(l, 11n), Nat.mul(11n, l), Two.swap_mul(l, 11n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(150n, m), 1n), Nat.add(g, Nat.mul(3n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(146n, m), 1n), Nat.add(g, l))}, (hl, (Two.mul_up(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n))), 643n, T.lin(T.Claim{T.Plus{T.K{599n}, T.Times{4n, T.Plus{T.V{0n}, T.K{1n}}}}, T.K{643n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{30n}}, T.Claim{T.V{0n}, T.K{10n}}], [n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, (n10, (n10, Unit{}))), {==}) : T.Le(Nat.mul(3n, n), 30n)}, (n10, Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n)))), Nat.mul(144n, m)), 1n), Nat.add(g, Nat.mul(m, 643n)))}, (Two.same_l(Nat.mul(m, 643n), Nat.mul(643n, m), Two.swap_mul(m, 643n)), (Two.same_r(Nat.mul(m, 614n), Nat.mul(614n, m), Two.swap_mul(m, 614n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n)))), Nat.mul(115n, m)), 1n), Nat.add(g, Nat.mul(m, 614n)))}, (Two.mul_up(m, 614n, Nat.add(h, Nat.add(w, 14n)), T.lin(T.Claim{T.K{614n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}}, [T.Claim{T.K{600n}, T.V{0n}}], [h, w], (full, Unit{}), {==})), Unit{})), {==})}

def K_jam_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +full: T.Le(600n, h), +n10: T.Le(n, 10n)) -> K_k(m, l, h, g, n, w, 1n):
  K_jam_k.if(Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(150n, m), Nat.mul(8n, l))), m, l, h, g, n, w, hl, full, n10, {==})

# A push: what holds before one, and after.
def Ripe_k(+m: Nat, +l: Nat, +g: Nat, +n: Nat) -> Data:
  Either<&2, &2, T.Le(n, 12n), M.Both(T.Le(13n, n), K1_k(m, l, g, n, 0n))>

def Put_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Two.Fd) -> Data:
  match f:
    case Two.Fd{+v, count, +b, i, todo}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(30n, m), v)), M.Both(Two.Belt_f(e, b, lo), M.Both(T.Le(13n, Two.len_f(e, b)),
        M.Both(T.Le(Two.len_f(e, b), Nat.add(12n, Nat.mul(5n, Two.size(b)))), M.Both(T.Le(Nat.add(g, Nat.mul(30n, m)), Nat.add(Nat.mul(150n, m), l)), M.Both(K1_k(m, l, g, Two.len_f(e, b), 0n),
          T.Le(z, stock_k(m, Nat.add(s, Two.size(b)), c, g))))))))>>

def k1_new_k(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +n: Nat, +n1: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hg: T.Le(g, Nat.add(Nat.mul(150n, m), l)), +up: T.Le(n1, 5n+Two.mx_f(n, 8n)), +low: T.Le(n1, 27n),
  r: Ripe_k(m, l, g, n), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(30n, m)), g), T.Le(h, 0n)>) -> K1_k(m, l, h, n1, 0n):
  match r p:
    case r Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{32n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{32n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{28n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{28n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{16n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{16n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{8n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{8n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{4n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{27n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), l, Nat.mul(l, 27n)], (z, (Two.mul_up(l, Nat.add(n1, 0n), 27n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{27n}}, [T.Claim{T.V{0n}, T.K{27n}}], [n1], (low, Unit{}), {==})), (Two.same_l(Nat.mul(l, 27n), Nat.mul(27n, l), Two.swap_mul(l, 27n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(27n, l))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(4n, m), Nat.mul(25n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(8n, m), Nat.mul(23n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(12n, m), Nat.mul(21n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(16n, m), Nat.mul(19n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(20n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(24n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(28n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(32n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(36n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inl{+t} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{138n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{138n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{134n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{134n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{130n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{130n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{126n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{126n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{122n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{122n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{120n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{17n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{120n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{2n}}}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.Times{150n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{1n}, T.V{4n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n), g], (q, (hg, (Two.mul_up(l, Nat.add(n1, 0n), 17n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{17n}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{12n}}], [n1, Two.mx_f(n, 8n)], (up, (Two.mx_le(n, 8n, 12n, t, {==}), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.add(Nat.mul(120n, m), l), Nat.mul(l, 17n)))}, (Two.same_l(Nat.mul(l, 17n), Nat.mul(17n, l), Two.swap_mul(l, 17n)), (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(122n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(126n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(130n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(134n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(138n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inr{(+t1, +t2)} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{128n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{128n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{124n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{124n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{120n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{2n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{120n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{120n, T.V{2n}}, T.Times{8n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Times{5n, T.V{3n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.mul(l, 5n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{120n, T.V{3n}}, T.Times{8n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{3n}}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{150n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{1n}, T.V{5n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), g], (q, (t2, (Two.mul_up(l, Nat.add(n1, 0n), Nat.add(Nat.add(n, 0n), 5n), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}], [n1, n, Two.mx_f(n, 8n)], (up, (Two.mx_le(n, 8n, n, A.le_refl(n), A.le_trans(8n, 13n, n, {==}, t1)), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(l, Nat.add(n, 0n))), Nat.add(Nat.add(Nat.mul(120n, m), Nat.mul(8n, l)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n))))}, (Two.same_l(Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.add(Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, 5n)), Two.split_mul(l, Nat.add(n, 0n), 5n)), (Two.same_l(Nat.mul(l, 5n), Nat.mul(5n, l), Two.swap_mul(l, 5n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(120n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(124n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(128n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})

def paid_top_k(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +hg: T.Le(g, Nat.add(Nat.mul(150n, m), l)), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(30n, m)), g), T.Le(h, 0n)>) ->
    T.Le(Nat.add(h, Nat.mul(30n, m)), Nat.add(Nat.mul(150n, m), l)):
  match p:
    case Inl{+q}:
      A.le_trans(Nat.add(h, Nat.mul(30n, m)), g, Nat.add(Nat.mul(150n, m), l), q, hg)
    case Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Times{150n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [h, m, l], (z, Unit{}), {==})

# An item more on the belt is worth what the credit paid.
def worth_k(+m: Nat, +s: Nat, +n: Nat, +c: Nat, +g: Nat, +h: Nat, +z: Nat, +hz: T.Le(z, stock_k(m, Nat.add(s, n), c, g)), +hg: T.Le(g, Nat.add(h, Nat.mul(30n, m)))) -> T.Le(z, stock_k(m, Nat.add(s, 1n+n), c, h)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{1n}}], [z, Nat.mul(m, held_k(Nat.add(s, 1n+n), c)), h, Nat.mul(m, held_k(Nat.add(s, n), c)), Nat.mul(m, 30n), Nat.mul(m, Nat.add(held_k(Nat.add(s, n), c), 30n))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.Times{30n, T.V{5n}}}}, T.Claim{T.Times{30n, T.V{5n}}, T.V{3n}}], [z, h, Nat.mul(m, held_k(Nat.add(s, n), c)), Nat.mul(m, 30n), g, m], (hz, (hg, (Two.same_r(Nat.mul(m, 30n), Nat.mul(30n, m), Two.swap_mul(m, 30n)), Unit{}))), {==}) : T.Le(z, Nat.add(Nat.add(h, Nat.mul(m, held_k(Nat.add(s, n), c))), Nat.mul(m, 30n)))}, (Two.same_r(Nat.mul(m, Nat.add(held_k(Nat.add(s, n), c), 30n)), Nat.add(Nat.mul(m, held_k(Nat.add(s, n), c)), Nat.mul(m, 30n)), Two.split_mul(m, held_k(Nat.add(s, n), c), 30n)), (Two.mul_up(m, Nat.add(held_k(Nat.add(s, n), c), 30n), held_k(Nat.add(s, 1n+n), c), T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{30n}}, T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.V{2n}}}, [], [s, n, c], Unit{}, {==})), Unit{}))), {==})

def put_on_k.at(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Two.Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul(2n, m)), +can_: M.Yes(Two.can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(30n, m), v)), +hb: Two.Belt_f(e, b, lo),
  +ht: T.Le(Two.len_f(e, b), Nat.add(12n, Nat.mul(5n, Two.size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(150n, m), l)), +hr: Ripe_k(m, l, g, Two.len_f(e, b)), +hz: T.Le(z, stock_k(m, Nat.add(s, Two.size(b)), c, g)),
  +pd0: Two.Paid(Nat.mul(30n, m), g, Nat.sub(v, den), den), +nw0: Two.Newer(Two.len_f(e, b), Two.pushed(b, 0), lo), +sz0: M.Both({Two.size(Two.pushed(b, 0)) == 1n+Two.size(b) : Nat}, T.Le(Two.size(b), 2n))) ->
    Put_k(m, l, den, s, c, lo, z, Two.Fd{Nat.sub(v, den), count, Two.pushed(b, 0), 0n, todo}):
  (+h, pd) = pd0
  (+p1, pe) = pd
  (+p2, +p3) = pe
  (+e1, nw) = nw0
  (+n1, nx) = nw
  (+n2, +n3) = nx
  (+sz, +s2) = sz0
  +t1 = {T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{2n}}}, T.Claim{T.V{2n}, T.Plus{T.K{12n}, T.Times{5n, T.V{1n}}}}], [Two.len_f(e1, Two.pushed(b, 0)), Two.size(b), Two.mx_f(Two.len_f(e, b), 8n)], (n3, (Two.mx_le(Two.len_f(e, b), 8n, Nat.add(12n, Nat.mul(5n, Two.size(b))), ht, T.lin(T.Claim{T.K{8n}, T.Plus{T.K{12n}, T.Times{5n, T.V{0n}}}}, [], [Two.size(b)], Unit{}, {==})), Unit{})), {==}) : T.Le(Two.len_f(e1, Two.pushed(b, 0)), Nat.add(12n, Nat.mul(5n, 1n+Two.size(b))))}
  (h, (e1, (p1, (n1, (n2, (
    (%Equal.sym(Nat, Two.size(Two.pushed(b, 0)), 1n+Two.size(b), sz) : T.Le(Two.len_f(e1, Two.pushed(b, 0)), Nat.add(12n, Nat.mul(5n, _)))
      t1),
    (paid_top_k(m, l, g, h, hg, p3), (
      k1_new_k(m, l, g, h, Two.len_f(e, b), Two.len_f(e1, Two.pushed(b, 0)), hl, hg, n3, T.lin(T.Claim{T.V{0n}, T.K{27n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{25n}}}, T.Claim{T.V{1n}, T.K{2n}}], [Two.len_f(e1, Two.pushed(b, 0)), Two.size(b)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{25n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.K{21n}}}, T.Claim{T.V{1n}, T.K{2n}}, T.Claim{T.V{1n}, T.K{2n}}], [Two.len_f(e1, Two.pushed(b, 0)), Two.size(b)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.K{21n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, T.Claim{T.V{1n}, T.K{2n}}, T.Claim{T.V{1n}, T.K{2n}}], [Two.len_f(e1, Two.pushed(b, 0)), Two.size(b)], (t1, (s2, (s2, Unit{}))), {==}) : T.Le(Two.len_f(e1, Two.pushed(b, 0)), Nat.add(Nat.mul(3n, Two.size(b)), 21n))}, (s2, (s2, Unit{}))), {==}) : T.Le(Two.len_f(e1, Two.pushed(b, 0)), Nat.add(Two.size(b), 25n))}, (s2, Unit{})), {==}), hr, p3),
      (%Equal.sym(Nat, Two.size(Two.pushed(b, 0)), 1n+Two.size(b), sz) : T.Le(z, stock_k(m, Nat.add(s, _), c, h))
        worth_k(m, s, Two.size(b), c, g, h, z, hz, p2))))))))))

def put_on_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Two.Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul(2n, m)), +can_: M.Yes(Two.can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(30n, m), v)), +hb: Two.Belt_f(e, b, lo),
  +ht: T.Le(Two.len_f(e, b), Nat.add(12n, Nat.mul(5n, Two.size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(150n, m), l)), +hr: Ripe_k(m, l, g, Two.len_f(e, b)), +hz: T.Le(z, stock_k(m, Nat.add(s, Two.size(b)), c, g))) ->
    Put_k(m, l, den, s, c, lo, z, Two.Fd{Nat.sub(v, den), count, Two.pushed(b, 0), 0n, todo}):
  put_on_k.at(m, l, den, s, c, lo, z, v, count, b, todo, g, e, open, hl, can_, hd, hc, hb, ht, hg, hr, hz,
    Two.pay(Nat.mul(30n, m), g, v, den, hd, hc), Two.newer_ok(open, b, e, lo, can_, hb), Two.size_push(open, b, can_))

def round_k(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +v: Nat, +count: Nat, +b: Two.Pos, +i: Nat, +todo: +List<Nat>,
  +e: {(Nat.is_le(den, v) && Two.can(open, b)) == cond : Bool}, +hl: T.Le(l, Nat.mul(2n, m)), +h: Put_k(m, l, den, s, c, lo, z, Two.Fd{v, count, b, i, todo}), +was: Two.Was(cond, Nat.is_le(den, v), Two.can(open, b))) ->
    Put_k(m, l, den, s, c, lo, z, Two.mfed(cond, k, v, den, count, b, i, todo)):
  match cond:
    case True{}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (+a3, h5) = h4
      (+a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      (+hd, +hc) = was
      put_on_k(m, l, den, s, c, lo, z, v, 1n+count, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, d, open, hl, hc, hd, a1, a2, a4,
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}], [g, Nat.mul(150n, m), l, Nat.mul(30n, m)], (a5, Unit{}), {==}), Inr{(a3, a6)}, a7)
    case False{}:
      h

def rounds_k(r: Nat, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(2n, m)), f: Two.Fd, +h: Put_k(m, l, den, s, c, lo, z, f)) ->
    Put_k(m, l, den, s, c, lo, z, Two.mfill.go(r, k, open, den, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Two.Fd{+v, +count, +b, +i, +todo}:
      rounds_k(p, m, l, den, s, c, lo, z, k, open, hl, Two.mfed(Nat.is_le(den, v) && Two.can(open, b), k, v, den, count, b, i, todo),
        round_k(Nat.is_le(den, v) && Two.can(open, b), m, l, den, s, c, lo, z, k, open, v, count, b, i, todo, {==}, hl, h, Two.was_ok(Nat.is_le(den, v), Two.can(open, b))))

# After the feed: the credit, the belt and the two halves of the invariant.
def Fed_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Two.Fd) -> Data:
  match f:
    case Two.Fd{+v, count, +b, i, todo}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(30n, m), v)), M.Both(Two.Belt_f(e, b, lo), M.Both(T.Le(g, Nat.mul(150n, m)),
        M.Both(K_k(m, l, held_k(Nat.add(s, Two.size(b)), c), g, Two.len_f(e, b), 0n, 0n), Kept_k(m, l, z, held_k(Nat.add(s, Two.size(b)), c), g, 0n)))))>>

# At most five items of backlog are kept: a credit of five items fits.
def cut_k(+m: Nat, +g: Nat, +v: Nat, +den: Nat, +hg: T.Le(g, Nat.mul(150n, m)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(30n, m), v))) -> T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(30n, m), Nat.min(v, Nat.mul(5n, den)))):
  +a = {Nat.mul(30n, m) : Nat}
  Two.under_min.of(Nat.mul(g, den), a, v, Nat.mul(5n, den), hc,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(g, den), Nat.mul(a, Nat.mul(5n, den)), Nat.mul(Nat.mul(a, 5n), den)], (A.mul_le_mul_r(g, Nat.mul(a, 5n), den, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{150n, T.V{2n}}}, T.Claim{T.Times{5n, T.Times{30n, T.V{2n}}}, T.V{1n}}], [g, Nat.mul(a, 5n), m], (hg, (Two.same_r(Nat.mul(a, 5n), Nat.mul(5n, a), Two.swap_mul(a, 5n)), Unit{})), {==})), (A.le_of_eq(Nat.mul(Nat.mul(a, 5n), den), Nat.mul(a, Nat.mul(5n, den)), A.mul_assoc(a, 5n, den)), Unit{})), {==}),
    Two.min_is(v, Nat.mul(5n, den)))

def plus_0_k(+m: Nat, +h: Nat, +g: Nat, +z: Nat, +l: Nat, +e: T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, h), g))) -> Kept_k(m, l, z, h, g, 0n):
  Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.V{2n}}], [z, l, Nat.mul(m, Nat.add(h, 0n)), g, Nat.mul(m, h)], (e, (Two.mul_up(m, h, Nat.add(h, 0n), A.le_add_r(h, 0n)), Unit{})), {==})}

def capped_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +hl: T.Le(l, Nat.mul(2n, m)), f: Two.Fd, +h: Put_k(m, l, den, s, c, lo, Nat.add(z, l), f)) -> Fed_k(m, l, den, s, c, lo, z, Two.mcap(den, f)):
  match f:
    case Two.Fd{+v, +count, +b, +i, +todo}:
      (+g, h1) = h
      (+d, h2) = h1
      (+a1, h3) = h2
      (+a2, h4) = h3
      (a3, h5) = h4
      (a4, h6) = h5
      (+a5, h7) = h6
      (+a6, +a7) = h7
      +top = {T.lin(T.Claim{T.V{0n}, T.Times{150n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.Plus{T.Times{150n, T.V{1n}}, T.V{2n}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{1n}}}], [g, m, l], (a5, (hl, Unit{})), {==}) : T.Le(g, Nat.mul(150n, m))}
      (g, (d, (cut_k(m, g, v, den, top, a1), (a2, (top, (Inl{a6}, plus_0_k(m, held_k(Nat.add(s, Two.size(b)), c), g, z, l, a7)))))))

# Nothing was put on the belt.
def K_wait_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +g1: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 4n), +up: T.Le(g1, Nat.add(g, l)), +more: T.Le(g, g1), k: K_k(m, l, h, g, n, w, 1n)) -> K_k(m, l, h, g1, n, 0n, 0n):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{150n, T.V{2n}}, T.Times{9n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{4n}}, T.Claim{T.Times{1n, T.V{3n}}, T.V{6n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, n), Nat.mul(l, 1n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{150n, T.V{3n}}, T.Times{9n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{150n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{6n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{5n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(n, 1n)), m, l, Nat.mul(l, n), g], (a, (up, (Two.mul_up(l, Nat.add(n, 0n), n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(g1, Nat.mul(l, Nat.add(n, 0n))), Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.add(Nat.mul(150n, m), Nat.mul(9n, l)), Nat.mul(l, n)))}, (Two.same_r(Nat.mul(l, Nat.add(n, 1n)), Nat.add(Nat.mul(l, n), Nat.mul(l, 1n)), Two.split_mul(l, n, 1n)), (Two.same_r(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}], [Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), g1, Nat.mul(m, 4n), Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 4n))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}], [Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n)))), Nat.mul(m, 4n), g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 4n)), Nat.mul(m, Nat.add(Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n))), 4n)), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n))), 4n)), g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n)))), g], (a, (more, (Two.mul_up(m, Nat.add(Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n))), 4n), Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.Plus{T.K{599n}, T.Times{4n, T.Plus{T.V{0n}, T.K{0n}}}}, T.K{4n}}, T.Plus{T.K{599n}, T.Times{4n, T.Plus{T.V{0n}, T.K{1n}}}}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n))), 4n)), Nat.add(g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))))}, (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(Nat.add(h, Nat.add(0n, 14n)), 4n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.K{14n}}}, T.K{4n}}}, [T.Claim{T.V{1n}, T.K{4n}}], [h, w], (hw, Unit{}), {==})), (Two.same_r(Nat.mul(m, Nat.add(Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n))), 4n)), Nat.add(Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n)))), Nat.mul(m, 4n)), Two.split_mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n))), 4n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 0n)))), Nat.mul(m, 4n)), Nat.add(g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 4n))))}, (Two.same_l(Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 4n)), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), Nat.mul(m, 4n)), Two.split_mul(m, Nat.add(h, Nat.add(0n, 14n)), 4n)), Unit{})), {==})}

# The credit runs over only when there is plenty.
def Over_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(g, l), Nat.mul(150n, m)), T.Le(Nat.mul(m, 603n), Nat.add(Nat.mul(m, h), g))>

def over_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 4n), +far: T.Le(8n, n), k: K_k(m, l, h, g, n, w, 1n)) -> Over_k(m, l, h, g):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{150n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{1n}}}}, T.Claim{T.V{4n}, T.V{3n}}, T.Claim{T.Times{9n, T.V{1n}}, T.V{4n}}], [g, l, m, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 9n)], (a, (Two.mul_up(l, 9n, Nat.add(n, 1n), T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.K{1n}}}, [T.Claim{T.K{8n}, T.V{0n}}], [n], (far, Unit{}), {==})), (Two.same_r(Nat.mul(l, 9n), Nat.mul(9n, l), Two.swap_mul(l, 9n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}], [Nat.mul(m, 603n), Nat.mul(m, h), g, Nat.mul(m, Nat.add(603n, 18n)), Nat.mul(m, Nat.add(h, 18n)), Nat.mul(m, 18n)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(m, Nat.add(603n, 18n)), g, Nat.mul(m, Nat.add(h, 18n)), Nat.mul(m, Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (Two.mul_up(m, Nat.add(603n, 18n), Nat.add(599n, Nat.mul(4n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.K{603n}, T.K{18n}}, T.Plus{T.K{599n}, T.Times{4n, T.Plus{T.V{0n}, T.K{1n}}}}}, [T.Claim{T.K{8n}, T.V{0n}}, T.Claim{T.K{8n}, T.V{0n}}, T.Claim{T.K{8n}, T.V{0n}}], [n], (far, (far, (far, Unit{}))), {==})), (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h, 18n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{0n}, T.K{18n}}}, [T.Claim{T.V{1n}, T.K{4n}}], [h, w], (hw, Unit{}), {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(603n, 18n)), Nat.add(g, Nat.mul(m, Nat.add(h, 18n))))}, (Two.same_r(Nat.mul(m, Nat.add(603n, 18n)), Nat.add(Nat.mul(m, 603n), Nat.mul(m, 18n)), Two.split_mul(m, 603n, 18n)), (Two.same_l(Nat.mul(m, Nat.add(h, 18n)), Nat.add(Nat.mul(m, h), Nat.mul(m, 18n)), Two.split_mul(m, h, 18n)), Unit{}))), {==})}

def spill_k.if(b: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +count: Nat, +b1: Two.Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 4n),
  +q: {Nat.is_le(Nat.add(g, l), Nat.mul(150n, m)) == b : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(30n, m), v)), +hb: Two.Belt_f(e, b1, lo), +hg: T.Le(g, Nat.mul(150n, m)),
  +k: K_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g, Two.len_f(e, b1), w, 1n), o: Over_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g)) ->
    Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b1)), c, g), Two.mcap(den, Two.Fd{v, count, b1, i, todo})):
  match b o:
    case True{} o:
      (Nat.add(g, l), (e, (cut_k(m, Nat.add(g, l), v, den, q, hc), (hb, (q, (K_wait_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g, Nat.add(g, l), Two.len_f(e, b1), w, hw, A.le_refl(Nat.add(g, l)), A.le_add_r(g, l), k),
        plus_0_k(m, held_k(Nat.add(s, Two.size(b1)), c), Nat.add(g, l), stock_k(m, Nat.add(s, Two.size(b1)), c, g), l,
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_k(Nat.add(s, Two.size(b1)), c)), g, l], Unit{}, {==}))))))))
    case False{} Inl{+no}:
      Two.is_clash(Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b1)), c, g), Two.mcap(den, Two.Fd{v, count, b1, i, todo})),
        Equal.trans(Bool, False{}, Nat.is_le(Nat.add(g, l), Nat.mul(150n, m)), True{}, Equal.sym(Bool, Nat.is_le(Nat.add(g, l), Nat.mul(150n, m)), False{}, q), no))
    case False{} Inr{+big}:
      +top = {Nat.mul(150n, m) : Nat}
      +lt = {A.lt_le(top, Nat.add(g, l), A.lt_of_le_false(Nat.add(g, l), top, q)) : T.Le(top, Nat.add(g, l))}
      (top, (e, (cut_k(m, top, v, den, A.le_refl(top), A.le_trans(Nat.mul(top, den), Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(30n, m), v), A.mul_le_mul_r(top, Nat.add(g, l), den, lt), hc)), (hb, (A.le_refl(top),
        (K_wait_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g, top, Two.len_f(e, b1), w, hw, lt, hg, k),
        Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, 603n), Nat.mul(m, Nat.add(held_k(Nat.add(s, Two.size(b1)), c), 0n)), top, Nat.mul(m, held_k(Nat.add(s, Two.size(b1)), c)), g], (big, (hg, (Two.mul_up(m, held_k(Nat.add(s, Two.size(b1)), c), Nat.add(held_k(Nat.add(s, Two.size(b1)), c), 0n), A.le_add_r(held_k(Nat.add(s, Two.size(b1)), c), 0n)), Unit{}))), {==})}))))))

def why_k(+m: Nat, +l: Nat, +den: Nat, +v: Nat, +g: Nat, +h: Nat, +e: Nat, +b: Two.Pos, +lo: U32, +w: Nat, +hw: T.Le(w, 4n), +hb: Two.Belt_f(e, b, lo), +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(30n, m), v)),
  +k: K_k(m, l, h, g, Two.len_f(e, b), w, 1n), n: Either<&2, &2, M.No(Nat.is_le(den, v)), M.No(Two.can(U32.is_le(M.gap(), lo), b))>) -> Over_k(m, l, h, g):
  match n:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Times{150n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{30n, T.V{1n}}}], [Nat.add(g, l), m], (Two.low_credit(Nat.mul(30n, m), Nat.add(g, l), v, den, A.succ_le_of_lt(v, den, A.lt_of_le_false(den, v, a)), hc), Unit{}), {==})}
    case Inr{+a}:
      over_k(m, l, h, g, Two.len_f(e, b), w, hw, Two.shut_ok(U32.is_le(M.gap(), lo), b, e, lo, a, {==}, hb), k)

def first_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +b: Two.Pos, +todo: +List<Nat>, +g: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(2n, m)), +cn: M.Yes(Two.can(open, b)), +hd: T.Le(den, v),
  +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(30n, m), v)), +hg: T.Le(g, Nat.mul(150n, m)), +t: Nat, +f: Two.Fresh(t, b, lo)) ->
    Put_k(m, l, den, s, c, lo, Nat.add(stock_k(m, Nat.add(s, Two.size(b)), c, g), l), Two.Fd{Nat.sub(v, den), 1n, Two.pushed(b, 0), 0n, todo}):
  (+d, f1) = f
  (+nb, f2) = f1
  (f3, +n12) = f2
  put_on_k(m, l, den, s, c, lo, Nat.add(stock_k(m, Nat.add(s, Two.size(b)), c, g), l), v, 1n, b, todo, Nat.add(g, l), d, open, hl, cn, hd, hc, nb,
    T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{12n}}], [Two.len_f(d, b), Two.size(b)], (n12, Unit{}), {==}), A.add_le_add_r(g, Nat.mul(150n, m), l, hg), Inl{n12},
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_k(Nat.add(s, Two.size(b)), c)), g, l], Unit{}, {==}))

def feed_k.if(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Two.Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 4n), +hl: T.Le(l, Nat.mul(2n, m)),
  +q: {(Nat.is_le(den, v) && Two.can(U32.is_le(M.gap(), lo), b)) == cond : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(30n, m), v)), +hb: Two.Belt_f(e, b, lo), +he: Two.Ends(b, lo), +hg: T.Le(g, Nat.mul(150n, m)),
  +kk: K_k(m, l, held_k(Nat.add(s, Two.size(b)), c), g, Two.len_f(e, b), w, 1n), +was: Two.Was(cond, Nat.is_le(den, v), Two.can(U32.is_le(M.gap(), lo), b)), +fr: Two.Maybe_fresh(Two.can(U32.is_le(M.gap(), lo), b), e, b, lo)) ->
    Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b)), c, g), Two.mcap(den, Two.mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Two.mfed(cond, k, v, den, 0n, b, i, todo)))):
  match cond:
    case True{}:
      (+hd, +cn) = was
      +z = {stock_k(m, Nat.add(s, Two.size(b)), c, g) : Nat}
      capped_k(m, l, den, s, c, lo, z, hl, Two.mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Two.Fd{Nat.sub(v, den), 1n, Two.pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)}),
        rounds_k(5n, m, l, den, s, c, lo, Nat.add(z, l), k, U32.is_le(M.gap(), lo), hl, Two.Fd{Nat.sub(v, den), 1n, Two.pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)},
          first_k(m, l, den, s, c, lo, v, b, M.wake(Nat.is_eq(i, 60n), k, todo), g, U32.is_le(M.gap(), lo), hl, cn, hd, hc, hg, Two.len_f(e, b), Two.had(Two.can(U32.is_le(M.gap(), lo), b), cn, e, b, lo, fr))))
    case False{}:
      %Equal.sym(Two.Fd, Two.mfill.go(5n, k, U32.is_le(M.gap(), lo), den, Two.Fd{v, 0n, b, i, todo}), Two.Fd{v, 0n, b, i, todo}, Two.idle_go(5n, k, U32.is_le(M.gap(), lo), den, v, 0n, b, i, todo, q)) :
        Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b)), c, g), Two.mcap(den, _))
      spill_k.if(Nat.is_le(Nat.add(g, l), Nat.mul(150n, m)), m, l, den, s, c, lo, v, 0n, b, i, todo, g, e, w, hw, {==}, hc, hb, hg, kk,
        why_k(m, l, den, v, g, held_k(Nat.add(s, Two.size(b)), c), e, b, lo, w, hw, hb, hc, kk, Two.and_no(Nat.is_le(den, v), Two.can(U32.is_le(M.gap(), lo), b), q)))

# num / den items a tick come in, worth at least l.
def feed_k(+m: Nat, +l: Nat, +num: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Two.Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 4n), +hl: T.Le(l, Nat.mul(2n, m)),
  +use: T.Le(Nat.mul(l, den), Nat.mul(Nat.mul(30n, m), num)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(30n, m), v)), +hb: Two.Belt_f(e, b, lo), +he: Two.Ends(b, lo), +hg: T.Le(g, Nat.mul(150n, m)),
  +kk: K_k(m, l, held_k(Nat.add(s, Two.size(b)), c), g, Two.len_f(e, b), w, 1n)) ->
    Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b)), c, g), Two.mfill(k, U32.is_le(M.gap(), lo), num, den, v, b, i, todo)):
  +v1 = {Nat.add(num, v) : Nat}
  feed_k.if(Nat.is_le(den, v1) && Two.can(U32.is_le(M.gap(), lo), b), m, l, den, s, c, lo, k, v1, b, i, todo, g, e, w, hw, hl, {==},
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(30n, m), Nat.add(num, v)), Nat.mul(Nat.mul(30n, m), num), Nat.mul(Nat.mul(30n, m), v)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(30n, m), num), Nat.mul(Nat.mul(30n, m), v), Nat.mul(l, den), Nat.mul(g, den)], (use, (hc, (Two.same_l(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(g, den), Nat.mul(l, den)), Two.times_add(g, l, den)), Unit{}))), {==}) : T.Le(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(Nat.mul(30n, m), num), Nat.mul(Nat.mul(30n, m), v)))}, (Two.same_r(Nat.mul(Nat.mul(30n, m), Nat.add(num, v)), Nat.add(Nat.mul(Nat.mul(30n, m), num), Nat.mul(Nat.mul(30n, m), v)), Two.split_mul(Nat.mul(30n, m), num, v)), Unit{})), {==}), hb, he, hg, kk,
    Two.was_ok(Nat.is_le(den, v1), Two.can(U32.is_le(M.gap(), lo), b)), Two.fresh_if(Two.can(U32.is_le(M.gap(), lo), b), e, b, lo, {==}, hb, he))
