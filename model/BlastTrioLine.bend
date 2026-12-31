import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T
import ./BlastTrio.bend as Tr
import ./TwoRuns.bend as Two

# The supply lines of the 6x3 with three mixers: what the feeds put on the two belts, how a belt
# hands items to the mixers through its gate, and how much is held when it can't. After the
# laws for two mixers. Written by explore/blast/three/lines.py.


# ---- The supply line: what the print holds as supply, in kiln-ticks ----
#
# m, l: the kilns owe l / m of a tick a tick. t: supply in both kilns and on
# the belt. c: ticks both crafts still take at least. g: the feed's credit, 80 m
# for an item. w: ticks of work done in this tick. d: 1 once the belt had its visit.

def held_k(+t: Nat, +c: Nat) -> Nat:
  Nat.add(Nat.mul(80n, t), c)

def stock_k(+m: Nat, +t: Nat, +c: Nat, +g: Nat) -> Nat:
  Nat.add(Nat.mul(m, held_k(t, c)), g)

def K1_k(+m: Nat, +l: Nat, +g: Nat, +n: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(g, Nat.mul(l, Nat.add(n, d))), Nat.add(Nat.mul(400n, m), Nat.mul(8n, l)))

def K2_k(+m: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, d)))), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g))

# The credit doesn't run over before the entrance opens, or there is plenty.
def K_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +d: Nat) -> Data:
  Either<&2, &2, K1_k(m, l, g, n, d), K2_k(m, h, g, n, w, d)>

# z: what was held when the tick began.
def Kept_k(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +g: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g)), T.Le(Nat.mul(m, 2484n), Nat.add(Nat.mul(m, Nat.add(h, w)), g))>

def K_more_k(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +w: Nat, +w1: Nat, +d: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: K_k(m, l, h, g, n, w, d)) -> K_k(m, l, h1, g, n, w1, d):
  match k:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, d)))), Nat.mul(m, Nat.add(h1, Nat.add(w1, 14n))), g, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w1, 14n)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{14n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [h, w, h1, w1], (le, Unit{}), {==})), Unit{})), {==})}

def Kept_more_k(+m: Nat, +l: Nat, +z: Nat, +h: Nat, +h1: Nat, +g: Nat, +w: Nat, +w1: Nat, +le: T.Le(Nat.add(h, w), Nat.add(h1, w1)), k: Kept_k(m, l, z, h, g, w)) -> Kept_k(m, l, z, h1, g, w1):
  match k:
    case Inl{+a}:
      Inl{A.le_trans(Nat.add(z, l), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, Two.mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}
    case Inr{+a}:
      Inr{A.le_trans(Nat.mul(m, 2484n), Nat.add(Nat.mul(m, Nat.add(h, w)), g), Nat.add(Nat.mul(m, Nat.add(h1, w1)), g), a,
        A.add_le_add_r(Nat.mul(m, Nat.add(h, w)), Nat.mul(m, Nat.add(h1, w1)), g, Two.mul_up(m, Nat.add(h, w), Nat.add(h1, w1), le)))}

# The belt's visit brought the last item nearer.
def K_near_k(+m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, n: Nat, +n1: Nat, +w: Nat, +le: T.Le(h, h1), +up: T.Le(n1, A.pred(n)), +top: T.Le(g, Nat.mul(400n, m)), k: K_k(m, l, h, g, n, w, 0n)) -> K_k(m, l, h1, g, n1, w, 1n):
  match n:
    case 0n:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(1n, l)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{400n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{3n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, Nat.mul(1n, l), Nat.mul(l, 1n)], (top, (Two.mul_up(l, Nat.add(n1, 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [n1], (up, Unit{}), {==})), (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}))), {==}) : T.Le(Nat.add(g, Nat.mul(l, Nat.add(n1, 1n))), Nat.add(Nat.mul(400n, m), Nat.mul(1n, l)))}, (Two.one_mul(l), Unit{})), {==})}
    case 1n+(+n):
      match k:
        case Inl{+a}:
          Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, T.Claim{T.V{1n}, T.V{4n}}], [g, Nat.mul(l, Nat.add(n1, 1n)), m, l, Nat.mul(l, Nat.add(1n+n, 0n))], (a, (Two.mul_up(l, Nat.add(n1, 1n), Nat.add(1n+n, 0n), Two.near_one(n1, n, up)), Unit{})), {==})}
        case Inr{+a}:
          Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n1, 1n)))), Nat.mul(m, Nat.add(h1, Nat.add(w, 14n))), g, Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(1n+n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h1, Nat.add(w, 14n)), A.add_le_add_r(h, h1, Nat.add(w, 14n), le)), (Two.mul_up(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n1, 1n))), Nat.add(2478n, Nat.mul(6n, Nat.add(1n+n, 0n))), T.lin(T.Claim{T.Plus{T.K{2478n}, T.Times{6n, T.Plus{T.V{0n}, T.K{1n}}}}, T.Plus{T.K{2478n}, T.Times{6n, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}], [n1, n], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}], [n1, n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.K{0n}}}}], [n1, n], (Two.near_one(n1, n, up), (Two.near_one(n1, n, up), (Two.near_one(n1, n, up), Unit{}))), {==}) : T.Le(Nat.mul(3n, n1), Nat.mul(3n, n))}, (Two.near_one(n1, n, up), (Two.near_one(n1, n, up), Unit{}))), {==}) : T.Le(Nat.mul(5n, n1), Nat.mul(5n, n))}, (Two.near_one(n1, n, up), Unit{})), {==})), Unit{}))), {==})}

# The belt waits because both kilns are full.
def K_jam_k.if(b: Bool, +m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +full: T.Le(2400n, h), +n10: T.Le(n, 10n),
  +e: {Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(400n, m), Nat.mul(8n, l))) == b : Bool}) -> K_k(m, l, h, g, n, w, 1n):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{261n, T.V{3n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}], [Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), g, m, Nat.mul(m, 2414n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{261n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{391n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{2544n, T.V{1n}}}, T.Claim{T.Times{2414n, T.V{1n}}, T.V{3n}}], [Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 2414n), Nat.mul(m, 2544n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{391n, T.V{1n}}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{394n, T.V{1n}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n)))), m, g, Nat.mul(m, 2544n), l], ({T.lin(T.Claim{T.Plus{T.Times{394n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{400n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, T.Claim{T.V{2n}, T.Times{3n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{3n, T.V{0n}}}], [m, g, l], ({T.lin(T.Claim{T.Plus{T.Times{400n, T.V{0n}}, T.K{1n}}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.Times{400n, T.V{0n}}, T.Times{8n, T.V{2n}}}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{11n, T.V{2n}}}], [m, g, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 11n)], (A.succ_le_of_lt(Nat.add(Nat.mul(400n, m), Nat.mul(8n, l)), Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), A.lt_of_le_false(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(400n, m), Nat.mul(8n, l)), e)), (Two.mul_up(l, Nat.add(n, 1n), 11n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{11n}}, [T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, Unit{}), {==})), (Two.same_l(Nat.mul(l, 11n), Nat.mul(11n, l), Two.swap_mul(l, 11n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(400n, m), 1n), Nat.add(g, Nat.mul(3n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(394n, m), 1n), Nat.add(g, l))}, (hl, (Two.mul_up(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n))), 2544n, T.lin(T.Claim{T.Plus{T.K{2478n}, T.Times{6n, T.Plus{T.V{0n}, T.K{1n}}}}, T.K{2544n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{50n}}, T.Claim{T.V{0n}, T.K{10n}}], [n], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{50n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{30n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{0n}, T.K{10n}}], [n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{0n}, T.K{10n}}], [n], (n10, (n10, (n10, Unit{}))), {==}) : T.Le(Nat.mul(3n, n), 30n)}, (n10, (n10, Unit{}))), {==}) : T.Le(Nat.mul(5n, n), 50n)}, (n10, Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n)))), Nat.mul(391n, m)), 1n), Nat.add(g, Nat.mul(m, 2544n)))}, (Two.same_l(Nat.mul(m, 2544n), Nat.mul(2544n, m), Two.swap_mul(m, 2544n)), (Two.same_r(Nat.mul(m, 2414n), Nat.mul(2414n, m), Two.swap_mul(m, 2414n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n)))), Nat.mul(261n, m)), 1n), Nat.add(g, Nat.mul(m, 2414n)))}, (Two.mul_up(m, 2414n, Nat.add(h, Nat.add(w, 14n)), T.lin(T.Claim{T.K{2414n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}}, [T.Claim{T.K{2400n}, T.V{0n}}], [h, w], (full, Unit{}), {==})), Unit{})), {==})}

def K_jam_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +full: T.Le(2400n, h), +n10: T.Le(n, 10n)) -> K_k(m, l, h, g, n, w, 1n):
  K_jam_k.if(Nat.is_le(Nat.add(g, Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.mul(400n, m), Nat.mul(8n, l))), m, l, h, g, n, w, hl, full, n10, {==})

# A push: what holds before one, and after.
def Ripe_k(+m: Nat, +l: Nat, +g: Nat, +n: Nat) -> Data:
  Either<&2, &2, T.Le(n, 12n), M.Both(T.Le(13n, n), K1_k(m, l, g, n, 0n))>

def Put_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, f: Two.Fd) -> Data:
  match f:
    case Two.Fd{+v, count, +b, i, todo}:
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(80n, m), v)), M.Both(Two.Belt_f(e, b, lo), M.Both(T.Le(13n, Two.len_f(e, b)),
        M.Both(T.Le(Two.len_f(e, b), Nat.add(12n, Nat.mul(5n, Two.size(b)))), M.Both(T.Le(Nat.add(g, Nat.mul(80n, m)), Nat.add(Nat.mul(400n, m), l)), M.Both(K1_k(m, l, g, Two.len_f(e, b), 0n),
          T.Le(z, stock_k(m, Nat.add(s, Two.size(b)), c, g))))))))>>

def k1_new_k(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +n: Nat, +n1: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +hg: T.Le(g, Nat.add(Nat.mul(400n, m), l)), +up: T.Le(n1, 5n+Two.mx_f(n, 8n)), +low: T.Le(n1, 27n),
  r: Ripe_k(m, l, g, n), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(80n, m)), g), T.Le(h, 0n)>) -> K1_k(m, l, h, n1, 0n):
  match r p:
    case r Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{54n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{54n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{48n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{48n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{42n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{42n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{36n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{24n, T.V{2n}}, T.Times{19n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{18n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{18n, T.V{2n}}, T.Times{21n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{12n, T.V{2n}}, T.Times{23n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{6n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{6n, T.V{2n}}, T.Times{25n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{27n, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{27n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), l, Nat.mul(l, 27n)], (z, (Two.mul_up(l, Nat.add(n1, 0n), 27n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{27n}}, [T.Claim{T.V{0n}, T.K{27n}}], [n1], (low, Unit{}), {==})), (Two.same_l(Nat.mul(l, 27n), Nat.mul(27n, l), Two.swap_mul(l, 27n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(27n, l))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(6n, m), Nat.mul(25n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(12n, m), Nat.mul(23n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(18n, m), Nat.mul(21n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(24n, m), Nat.mul(19n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(30n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(36n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(42n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(48n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(54n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inl{+t} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{347n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{347n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{341n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{341n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{335n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{335n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{329n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{329n, T.V{2n}}, T.Times{15n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{323n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{323n, T.V{2n}}, T.Times{17n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{320n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{17n, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Times{320n, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{80n, T.V{2n}}}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.Times{400n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{1n}, T.V{4n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, 17n), g], (q, (hg, (Two.mul_up(l, Nat.add(n1, 0n), 17n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.K{17n}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{12n}}], [n1, Two.mx_f(n, 8n)], (up, (Two.mx_le(n, 8n, 12n, t, {==}), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.add(Nat.mul(320n, m), l), Nat.mul(l, 17n)))}, (Two.same_l(Nat.mul(l, 17n), Nat.mul(17n, l), Two.swap_mul(l, 17n)), (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(323n, m), Nat.mul(17n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(329n, m), Nat.mul(15n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(335n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(341n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(347n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})
    case Inr{(+t1, +t2)} Inl{+q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{332n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{332n, T.V{2n}}, T.Times{9n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{326n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{326n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{320n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{3n, T.V{2n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{320n, T.V{2n}}, T.Times{13n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{320n, T.V{2n}}, T.Times{8n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Times{5n, T.V{3n}}}], [h, Nat.mul(l, Nat.add(n1, 0n)), m, l, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.mul(l, 5n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{320n, T.V{3n}}, T.Times{8n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{80n, T.V{3n}}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{400n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{1n}, T.V{5n}}], [h, Nat.mul(l, Nat.add(n1, 0n)), Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), g], (q, (t2, (Two.mul_up(l, Nat.add(n1, 0n), Nat.add(Nat.add(n, 0n), 5n), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}], [n1, n, Two.mx_f(n, 8n)], (up, (Two.mx_le(n, 8n, n, A.le_refl(n), A.le_trans(8n, 13n, n, {==}, t1)), Unit{})), {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.mul(l, Nat.add(n, 0n))), Nat.add(Nat.add(Nat.mul(320n, m), Nat.mul(8n, l)), Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n))))}, (Two.same_l(Nat.mul(l, Nat.add(Nat.add(n, 0n), 5n)), Nat.add(Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, 5n)), Two.split_mul(l, Nat.add(n, 0n), 5n)), (Two.same_l(Nat.mul(l, 5n), Nat.mul(5n, l), Two.swap_mul(l, 5n)), Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(320n, m), Nat.mul(13n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(326n, m), Nat.mul(11n, l)))}, (hl, (hl, Unit{}))), {==}) : T.Le(Nat.add(h, Nat.mul(l, Nat.add(n1, 0n))), Nat.add(Nat.mul(332n, m), Nat.mul(9n, l)))}, (hl, Unit{})), {==})

def paid_top_k(+m: Nat, +l: Nat, +g: Nat, +h: Nat, +hg: T.Le(g, Nat.add(Nat.mul(400n, m), l)), p: Either<&2, &2, T.Le(Nat.add(h, Nat.mul(80n, m)), g), T.Le(h, 0n)>) ->
    T.Le(Nat.add(h, Nat.mul(80n, m)), Nat.add(Nat.mul(400n, m), l)):
  match p:
    case Inl{+q}:
      A.le_trans(Nat.add(h, Nat.mul(80n, m)), g, Nat.add(Nat.mul(400n, m), l), q, hg)
    case Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{80n, T.V{1n}}}, T.Plus{T.Times{400n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [h, m, l], (z, Unit{}), {==})

# An item more on the belt is worth what the credit paid.
def worth_k(+m: Nat, +s: Nat, +n: Nat, +c: Nat, +g: Nat, +h: Nat, +z: Nat, +hz: T.Le(z, stock_k(m, Nat.add(s, n), c, g)), +hg: T.Le(g, Nat.add(h, Nat.mul(80n, m)))) -> T.Le(z, stock_k(m, Nat.add(s, 1n+n), c, h)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{1n}}], [z, Nat.mul(m, held_k(Nat.add(s, 1n+n), c)), h, Nat.mul(m, held_k(Nat.add(s, n), c)), Nat.mul(m, 80n), Nat.mul(m, Nat.add(held_k(Nat.add(s, n), c), 80n))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.Times{80n, T.V{5n}}}}, T.Claim{T.Times{80n, T.V{5n}}, T.V{3n}}], [z, h, Nat.mul(m, held_k(Nat.add(s, n), c)), Nat.mul(m, 80n), g, m], (hz, (hg, (Two.same_r(Nat.mul(m, 80n), Nat.mul(80n, m), Two.swap_mul(m, 80n)), Unit{}))), {==}) : T.Le(z, Nat.add(Nat.add(h, Nat.mul(m, held_k(Nat.add(s, n), c))), Nat.mul(m, 80n)))}, (Two.same_r(Nat.mul(m, Nat.add(held_k(Nat.add(s, n), c), 80n)), Nat.add(Nat.mul(m, held_k(Nat.add(s, n), c)), Nat.mul(m, 80n)), Two.split_mul(m, held_k(Nat.add(s, n), c), 80n)), (Two.mul_up(m, Nat.add(held_k(Nat.add(s, n), c), 80n), held_k(Nat.add(s, 1n+n), c), T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.K{80n}}, T.Plus{T.Times{80n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.V{2n}}}, [], [s, n, c], Unit{}, {==})), Unit{}))), {==})

def put_on_k.at(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +v: Nat, +count: Nat, +b: Two.Pos, +todo: +List<Nat>, +g: Nat, +e: Nat, +open: Bool,
  +hl: T.Le(l, Nat.mul(3n, m)), +can_: M.Yes(Two.can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(80n, m), v)), +hb: Two.Belt_f(e, b, lo),
  +ht: T.Le(Two.len_f(e, b), Nat.add(12n, Nat.mul(5n, Two.size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(400n, m), l)), +hr: Ripe_k(m, l, g, Two.len_f(e, b)), +hz: T.Le(z, stock_k(m, Nat.add(s, Two.size(b)), c, g)),
  +pd0: Two.Paid(Nat.mul(80n, m), g, Nat.sub(v, den), den), +nw0: Two.Newer(Two.len_f(e, b), Two.pushed(b, 0), lo), +sz0: M.Both({Two.size(Two.pushed(b, 0)) == 1n+Two.size(b) : Nat}, T.Le(Two.size(b), 2n))) ->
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
  +hl: T.Le(l, Nat.mul(3n, m)), +can_: M.Yes(Two.can(open, b)), +hd: T.Le(den, v), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(80n, m), v)), +hb: Two.Belt_f(e, b, lo),
  +ht: T.Le(Two.len_f(e, b), Nat.add(12n, Nat.mul(5n, Two.size(b)))), +hg: T.Le(g, Nat.add(Nat.mul(400n, m), l)), +hr: Ripe_k(m, l, g, Two.len_f(e, b)), +hz: T.Le(z, stock_k(m, Nat.add(s, Two.size(b)), c, g))) ->
    Put_k(m, l, den, s, c, lo, z, Two.Fd{Nat.sub(v, den), count, Two.pushed(b, 0), 0n, todo}):
  put_on_k.at(m, l, den, s, c, lo, z, v, count, b, todo, g, e, open, hl, can_, hd, hc, hb, ht, hg, hr, hz,
    Two.pay(Nat.mul(80n, m), g, v, den, hd, hc), Two.newer_ok(open, b, e, lo, can_, hb), Two.size_push(open, b, can_))

def round_k(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +v: Nat, +count: Nat, +b: Two.Pos, +i: Nat, +todo: +List<Nat>,
  +e: {(Nat.is_le(den, v) && Two.can(open, b)) == cond : Bool}, +hl: T.Le(l, Nat.mul(3n, m)), +h: Put_k(m, l, den, s, c, lo, z, Two.Fd{v, count, b, i, todo}), +was: Two.Was(cond, Nat.is_le(den, v), Two.can(open, b))) ->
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
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}], [g, Nat.mul(400n, m), l, Nat.mul(80n, m)], (a5, Unit{}), {==}), Inr{(a3, a6)}, a7)
    case False{}:
      h

def rounds_k(r: Nat, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +k: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(3n, m)), f: Two.Fd, +h: Put_k(m, l, den, s, c, lo, z, f)) ->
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
      Sigma<&2, &2, Nat, +g => Sigma<&2, &2, Nat, +e => M.Both(T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(80n, m), v)), M.Both(Two.Belt_f(e, b, lo), M.Both(T.Le(g, Nat.mul(400n, m)),
        M.Both(K_k(m, l, held_k(Nat.add(s, Two.size(b)), c), g, Two.len_f(e, b), 0n, 0n), Kept_k(m, l, z, held_k(Nat.add(s, Two.size(b)), c), g, 0n)))))>>

# At most five items of backlog are kept: a credit of five items fits.
def cut_k(+m: Nat, +g: Nat, +v: Nat, +den: Nat, +hg: T.Le(g, Nat.mul(400n, m)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(80n, m), v))) -> T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(80n, m), Nat.min(v, Nat.mul(5n, den)))):
  +a = {Nat.mul(80n, m) : Nat}
  Two.under_min.of(Nat.mul(g, den), a, v, Nat.mul(5n, den), hc,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(g, den), Nat.mul(a, Nat.mul(5n, den)), Nat.mul(Nat.mul(a, 5n), den)], (A.mul_le_mul_r(g, Nat.mul(a, 5n), den, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{400n, T.V{2n}}}, T.Claim{T.Times{5n, T.Times{80n, T.V{2n}}}, T.V{1n}}], [g, Nat.mul(a, 5n), m], (hg, (Two.same_r(Nat.mul(a, 5n), Nat.mul(5n, a), Two.swap_mul(a, 5n)), Unit{})), {==})), (A.le_of_eq(Nat.mul(Nat.mul(a, 5n), den), Nat.mul(a, Nat.mul(5n, den)), A.mul_assoc(a, 5n, den)), Unit{})), {==}),
    Two.min_is(v, Nat.mul(5n, den)))

def plus_0_k(+m: Nat, +h: Nat, +g: Nat, +z: Nat, +l: Nat, +e: T.Le(Nat.add(z, l), Nat.add(Nat.mul(m, h), g))) -> Kept_k(m, l, z, h, g, 0n):
  Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.V{2n}}], [z, l, Nat.mul(m, Nat.add(h, 0n)), g, Nat.mul(m, h)], (e, (Two.mul_up(m, h, Nat.add(h, 0n), A.le_add_r(h, 0n)), Unit{})), {==})}

def capped_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +z: Nat, +hl: T.Le(l, Nat.mul(3n, m)), f: Two.Fd, +h: Put_k(m, l, den, s, c, lo, Nat.add(z, l), f)) -> Fed_k(m, l, den, s, c, lo, z, Two.mcap(den, f)):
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
      +top = {T.lin(T.Claim{T.V{0n}, T.Times{400n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{80n, T.V{1n}}}, T.Plus{T.Times{400n, T.V{1n}}, T.V{2n}}}, T.Claim{T.V{2n}, T.Times{3n, T.V{1n}}}], [g, m, l], (a5, (hl, Unit{})), {==}) : T.Le(g, Nat.mul(400n, m))}
      (g, (d, (cut_k(m, g, v, den, top, a1), (a2, (top, (Inl{a6}, plus_0_k(m, held_k(Nat.add(s, Two.size(b)), c), g, z, l, a7)))))))

# Nothing was put on the belt.
def K_wait_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +g1: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 6n), +up: T.Le(g1, Nat.add(g, l)), +more: T.Le(g, g1), k: K_k(m, l, h, g, n, w, 1n)) -> K_k(m, l, h, g1, n, 0n, 0n):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{400n, T.V{2n}}, T.Times{9n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.V{4n}}, T.Claim{T.Times{1n, T.V{3n}}, T.V{6n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), m, l, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, n), Nat.mul(l, 1n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{400n, T.V{3n}}, T.Times{9n, T.V{4n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Times{400n, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{6n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{5n}}], [g1, Nat.mul(l, Nat.add(n, 0n)), Nat.mul(l, Nat.add(n, 1n)), m, l, Nat.mul(l, n), g], (a, (up, (Two.mul_up(l, Nat.add(n, 0n), n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(g1, Nat.mul(l, Nat.add(n, 0n))), Nat.mul(l, Nat.add(n, 1n))), Nat.add(Nat.add(Nat.mul(400n, m), Nat.mul(9n, l)), Nat.mul(l, n)))}, (Two.same_r(Nat.mul(l, Nat.add(n, 1n)), Nat.add(Nat.mul(l, n), Nat.mul(l, 1n)), Two.split_mul(l, n, 1n)), (Two.same_r(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}], [Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n)))), Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), g1, Nat.mul(m, 6n), Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 6n))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}], [Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n)))), Nat.mul(m, 6n), g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 6n)), Nat.mul(m, Nat.add(Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n))), 6n)), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, Nat.add(Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n))), 6n)), g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n))), Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n)))), g], (a, (more, (Two.mul_up(m, Nat.add(Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n))), 6n), Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.Plus{T.K{2478n}, T.Times{6n, T.Plus{T.V{0n}, T.K{0n}}}}, T.K{6n}}, T.Plus{T.K{2478n}, T.Times{6n, T.Plus{T.V{0n}, T.K{1n}}}}}, [], [n], Unit{}, {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n))), 6n)), Nat.add(g1, Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))))}, (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(Nat.add(h, Nat.add(0n, 14n)), 6n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.K{14n}}}, T.K{6n}}}, [T.Claim{T.V{1n}, T.K{6n}}], [h, w], (hw, Unit{}), {==})), (Two.same_r(Nat.mul(m, Nat.add(Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n))), 6n)), Nat.add(Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n)))), Nat.mul(m, 6n)), Two.split_mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n))), 6n)), Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 0n)))), Nat.mul(m, 6n)), Nat.add(g1, Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 6n))))}, (Two.same_l(Nat.mul(m, Nat.add(Nat.add(h, Nat.add(0n, 14n)), 6n)), Nat.add(Nat.mul(m, Nat.add(h, Nat.add(0n, 14n))), Nat.mul(m, 6n)), Two.split_mul(m, Nat.add(h, Nat.add(0n, 14n)), 6n)), Unit{})), {==})}

# The credit runs over only when there is plenty.
def Over_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat) -> Data:
  Either<&2, &2, T.Le(Nat.add(g, l), Nat.mul(400n, m)), T.Le(Nat.mul(m, 2484n), Nat.add(Nat.mul(m, h), g))>

def over_k(+m: Nat, +l: Nat, +h: Nat, +g: Nat, +n: Nat, +w: Nat, +hw: T.Le(w, 6n), +far: T.Le(8n, n), k: K_k(m, l, h, g, n, w, 1n)) -> Over_k(m, l, h, g):
  match k:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{400n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{1n}}}}, T.Claim{T.V{4n}, T.V{3n}}, T.Claim{T.Times{9n, T.V{1n}}, T.V{4n}}], [g, l, m, Nat.mul(l, Nat.add(n, 1n)), Nat.mul(l, 9n)], (a, (Two.mul_up(l, 9n, Nat.add(n, 1n), T.lin(T.Claim{T.K{9n}, T.Plus{T.V{0n}, T.K{1n}}}, [T.Claim{T.K{8n}, T.V{0n}}], [n], (far, Unit{}), {==})), (Two.same_r(Nat.mul(l, 9n), Nat.mul(9n, l), Two.swap_mul(l, 9n)), Unit{}))), {==})}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{5n}}}], [Nat.mul(m, 2484n), Nat.mul(m, h), g, Nat.mul(m, Nat.add(2484n, 20n)), Nat.mul(m, Nat.add(h, 20n)), Nat.mul(m, 20n)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(m, Nat.add(2484n, 20n)), g, Nat.mul(m, Nat.add(h, 20n)), Nat.mul(m, Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n)))), Nat.mul(m, Nat.add(h, Nat.add(w, 14n)))], (a, (Two.mul_up(m, Nat.add(2484n, 20n), Nat.add(2478n, Nat.mul(6n, Nat.add(n, 1n))), T.lin(T.Claim{T.Plus{T.K{2484n}, T.K{20n}}, T.Plus{T.K{2478n}, T.Times{6n, T.Plus{T.V{0n}, T.K{1n}}}}}, [T.Claim{T.K{8n}, T.V{0n}}, T.Claim{T.K{8n}, T.V{0n}}, T.Claim{T.K{8n}, T.V{0n}}], [n], (far, (far, (far, Unit{}))), {==})), (Two.mul_up(m, Nat.add(h, Nat.add(w, 14n)), Nat.add(h, 20n), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{14n}}}, T.Plus{T.V{0n}, T.K{20n}}}, [T.Claim{T.V{1n}, T.K{6n}}], [h, w], (hw, Unit{}), {==})), Unit{}))), {==}) : T.Le(Nat.mul(m, Nat.add(2484n, 20n)), Nat.add(g, Nat.mul(m, Nat.add(h, 20n))))}, (Two.same_r(Nat.mul(m, Nat.add(2484n, 20n)), Nat.add(Nat.mul(m, 2484n), Nat.mul(m, 20n)), Two.split_mul(m, 2484n, 20n)), (Two.same_l(Nat.mul(m, Nat.add(h, 20n)), Nat.add(Nat.mul(m, h), Nat.mul(m, 20n)), Two.split_mul(m, h, 20n)), Unit{}))), {==})}

def spill_k.if(b: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +count: Nat, +b1: Two.Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 6n),
  +q: {Nat.is_le(Nat.add(g, l), Nat.mul(400n, m)) == b : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(80n, m), v)), +hb: Two.Belt_f(e, b1, lo), +hg: T.Le(g, Nat.mul(400n, m)),
  +k: K_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g, Two.len_f(e, b1), w, 1n), o: Over_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g)) ->
    Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b1)), c, g), Two.mcap(den, Two.Fd{v, count, b1, i, todo})):
  match b o:
    case True{} o:
      (Nat.add(g, l), (e, (cut_k(m, Nat.add(g, l), v, den, q, hc), (hb, (q, (K_wait_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g, Nat.add(g, l), Two.len_f(e, b1), w, hw, A.le_refl(Nat.add(g, l)), A.le_add_r(g, l), k),
        plus_0_k(m, held_k(Nat.add(s, Two.size(b1)), c), Nat.add(g, l), stock_k(m, Nat.add(s, Two.size(b1)), c, g), l,
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_k(Nat.add(s, Two.size(b1)), c)), g, l], Unit{}, {==}))))))))
    case False{} Inl{+no}:
      Two.is_clash(Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b1)), c, g), Two.mcap(den, Two.Fd{v, count, b1, i, todo})),
        Equal.trans(Bool, False{}, Nat.is_le(Nat.add(g, l), Nat.mul(400n, m)), True{}, Equal.sym(Bool, Nat.is_le(Nat.add(g, l), Nat.mul(400n, m)), False{}, q), no))
    case False{} Inr{+big}:
      +top = {Nat.mul(400n, m) : Nat}
      +lt = {A.lt_le(top, Nat.add(g, l), A.lt_of_le_false(Nat.add(g, l), top, q)) : T.Le(top, Nat.add(g, l))}
      (top, (e, (cut_k(m, top, v, den, A.le_refl(top), A.le_trans(Nat.mul(top, den), Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(80n, m), v), A.mul_le_mul_r(top, Nat.add(g, l), den, lt), hc)), (hb, (A.le_refl(top),
        (K_wait_k(m, l, held_k(Nat.add(s, Two.size(b1)), c), g, top, Two.len_f(e, b1), w, hw, lt, hg, k),
        Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(m, 2484n), Nat.mul(m, Nat.add(held_k(Nat.add(s, Two.size(b1)), c), 0n)), top, Nat.mul(m, held_k(Nat.add(s, Two.size(b1)), c)), g], (big, (hg, (Two.mul_up(m, held_k(Nat.add(s, Two.size(b1)), c), Nat.add(held_k(Nat.add(s, Two.size(b1)), c), 0n), A.le_add_r(held_k(Nat.add(s, Two.size(b1)), c), 0n)), Unit{}))), {==})}))))))

def why_k(+m: Nat, +l: Nat, +den: Nat, +v: Nat, +g: Nat, +h: Nat, +e: Nat, +b: Two.Pos, +lo: U32, +w: Nat, +hw: T.Le(w, 6n), +hb: Two.Belt_f(e, b, lo), +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(80n, m), v)),
  +k: K_k(m, l, h, g, Two.len_f(e, b), w, 1n), n: Either<&2, &2, M.No(Nat.is_le(den, v)), M.No(Two.can(U32.is_le(M.gap(), lo), b))>) -> Over_k(m, l, h, g):
  match n:
    case Inl{+a}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Times{400n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}], [Nat.add(g, l), m], (Two.low_credit(Nat.mul(80n, m), Nat.add(g, l), v, den, A.succ_le_of_lt(v, den, A.lt_of_le_false(den, v, a)), hc), Unit{}), {==})}
    case Inr{+a}:
      over_k(m, l, h, g, Two.len_f(e, b), w, hw, Two.shut_ok(U32.is_le(M.gap(), lo), b, e, lo, a, {==}, hb), k)

def first_k(+m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +v: Nat, +b: Two.Pos, +todo: +List<Nat>, +g: Nat, +open: Bool, +hl: T.Le(l, Nat.mul(3n, m)), +cn: M.Yes(Two.can(open, b)), +hd: T.Le(den, v),
  +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(80n, m), v)), +hg: T.Le(g, Nat.mul(400n, m)), +t: Nat, +f: Two.Fresh(t, b, lo)) ->
    Put_k(m, l, den, s, c, lo, Nat.add(stock_k(m, Nat.add(s, Two.size(b)), c, g), l), Two.Fd{Nat.sub(v, den), 1n, Two.pushed(b, 0), 0n, todo}):
  (+d, f1) = f
  (+nb, f2) = f1
  (f3, +n12) = f2
  put_on_k(m, l, den, s, c, lo, Nat.add(stock_k(m, Nat.add(s, Two.size(b)), c, g), l), v, 1n, b, todo, Nat.add(g, l), d, open, hl, cn, hd, hc, nb,
    T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{12n}}], [Two.len_f(d, b), Two.size(b)], (n12, Unit{}), {==}), A.add_le_add_r(g, Nat.mul(400n, m), l, hg), Inl{n12},
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [Nat.mul(m, held_k(Nat.add(s, Two.size(b)), c)), g, l], Unit{}, {==}))

def feed_k.if(cond: Bool, +m: Nat, +l: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Two.Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 6n), +hl: T.Le(l, Nat.mul(3n, m)),
  +q: {(Nat.is_le(den, v) && Two.can(U32.is_le(M.gap(), lo), b)) == cond : Bool}, +hc: T.Le(Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(80n, m), v)), +hb: Two.Belt_f(e, b, lo), +he: Two.Ends(b, lo), +hg: T.Le(g, Nat.mul(400n, m)),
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
      spill_k.if(Nat.is_le(Nat.add(g, l), Nat.mul(400n, m)), m, l, den, s, c, lo, v, 0n, b, i, todo, g, e, w, hw, {==}, hc, hb, hg, kk,
        why_k(m, l, den, v, g, held_k(Nat.add(s, Two.size(b)), c), e, b, lo, w, hw, hb, hc, kk, Two.and_no(Nat.is_le(den, v), Two.can(U32.is_le(M.gap(), lo), b), q)))

# num / den items a tick come in, worth at least l.
def feed_k(+m: Nat, +l: Nat, +num: Nat, +den: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +v: Nat, +b: Two.Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +w: Nat, +hw: T.Le(w, 6n), +hl: T.Le(l, Nat.mul(3n, m)),
  +use: T.Le(Nat.mul(l, den), Nat.mul(Nat.mul(80n, m), num)), +hc: T.Le(Nat.mul(g, den), Nat.mul(Nat.mul(80n, m), v)), +hb: Two.Belt_f(e, b, lo), +he: Two.Ends(b, lo), +hg: T.Le(g, Nat.mul(400n, m)),
  +kk: K_k(m, l, held_k(Nat.add(s, Two.size(b)), c), g, Two.len_f(e, b), w, 1n)) ->
    Fed_k(m, l, den, s, c, lo, stock_k(m, Nat.add(s, Two.size(b)), c, g), Two.mfill(k, U32.is_le(M.gap(), lo), num, den, v, b, i, todo)):
  +v1 = {Nat.add(num, v) : Nat}
  feed_k.if(Nat.is_le(den, v1) && Two.can(U32.is_le(M.gap(), lo), b), m, l, den, s, c, lo, k, v1, b, i, todo, g, e, w, hw, hl, {==},
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(80n, m), Nat.add(num, v)), Nat.mul(Nat.mul(80n, m), num), Nat.mul(Nat.mul(80n, m), v)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}], [Nat.mul(Nat.add(g, l), den), Nat.mul(Nat.mul(80n, m), num), Nat.mul(Nat.mul(80n, m), v), Nat.mul(l, den), Nat.mul(g, den)], (use, (hc, (Two.same_l(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(g, den), Nat.mul(l, den)), Two.times_add(g, l, den)), Unit{}))), {==}) : T.Le(Nat.mul(Nat.add(g, l), den), Nat.add(Nat.mul(Nat.mul(80n, m), num), Nat.mul(Nat.mul(80n, m), v)))}, (Two.same_r(Nat.mul(Nat.mul(80n, m), Nat.add(num, v)), Nat.add(Nat.mul(Nat.mul(80n, m), num), Nat.mul(Nat.mul(80n, m), v)), Two.split_mul(Nat.mul(80n, m), num, v)), Unit{})), {==}), hb, he, hg, kk,
    Two.was_ok(Nat.is_le(den, v1), Two.can(U32.is_le(M.gap(), lo), b)), Two.fresh_if(Two.can(U32.is_le(M.gap(), lo), b), e, b, lo, {==}, hb, he))

# ---- The gates ----

def stock(k: Tr.Pot) -> Nat:
  match k:
    case Tr.Pot{x, y, z, f}:
      Nat.add(Nat.add(x, y), z)

def Fits(k: Tr.Pot) -> Data:
  match k:
    case Tr.Pot{+x, +y, +z, f}:
      M.Both(T.Le(x, 10n), M.Both(T.Le(y, 10n), T.Le(z, 10n)))

def Full(k: Tr.Pot) -> Data:
  match k:
    case Tr.Pot{+x, +y, +z, f}:
      M.Both(T.Le(10n, x), M.Both(T.Le(10n, y), T.Le(10n, z)))

def Took(+k: Tr.Pot, m: Maybe<&2, Tr.Pot>) -> Data:
  match m:
    case None{}:
      Full(k)
    case Some{+j}:
      M.Both(Fits(j), Two.Same(stock(j), 1n+stock(k)))

def one_x(+x: Nat, +y: Nat, +z: Nat) -> Two.Same(Nat.add(Nat.add(1n+x, y), z), 1n+Nat.add(Nat.add(x, y), z)):
  (A.le_refl(1n+Nat.add(Nat.add(x, y), z)), A.le_refl(1n+Nat.add(Nat.add(x, y), z)))

def one_y(+x: Nat, +y: Nat, +z: Nat) -> Two.Same(Nat.add(Nat.add(x, 1n+y), z), 1n+Nat.add(Nat.add(x, y), z)):
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}}, [], [x, y, z], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.V{2n}}}, [], [x, y, z], Unit{}, {==}))

def one_z(+x: Nat, +y: Nat, +z: Nat) -> Two.Same(Nat.add(Nat.add(x, y), 1n+z), 1n+Nat.add(Nat.add(x, y), z)):
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}}, [], [x, y, z], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{2n}}}}, [], [x, y, z], Unit{}, {==}))

def took_lead.at(b: Bool, c: Bool, d: Bool, +x: Nat, +y: Nat, +z: Nat, f: Bool, +e: {Nat.is_lt(x, 10n) == b : Bool}, +g: {Nat.is_lt(y, 10n) == c : Bool}, +i: {Nat.is_lt(z, 10n) == d : Bool}, +hx: T.Le(x, 10n), +hy: T.Le(y, 10n), +hz: T.Le(z, 10n)) ->
    Took(Tr.Pot{x, y, z, f}, Tr.lead_if(b, c, d, Tr.Pot{x, y, z, f})):
  match b c d f:
    case True{} True{} True{} True{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case True{} True{} True{} False{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case True{} True{} False{} True{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case True{} True{} False{} False{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case True{} False{} True{} True{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case True{} False{} True{} False{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case True{} False{} False{} True{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case True{} False{} False{} False{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case False{} True{} True{} True{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case False{} True{} True{} False{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case False{} True{} False{} True{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case False{} True{} False{} False{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case False{} False{} True{} True{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case False{} False{} True{} False{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case False{} False{} False{} True{}:
      (A.le_of_lt_false(x, 10n, e), (A.le_of_lt_false(y, 10n, g), A.le_of_lt_false(z, 10n, i)))
    case False{} False{} False{} False{}:
      (A.le_of_lt_false(x, 10n, e), (A.le_of_lt_false(y, 10n, g), A.le_of_lt_false(z, 10n, i)))

def took_lead(k: Tr.Pot, +h: Fits(k)) -> Took(k, Tr.lead_in(k)):
  match k:
    case Tr.Pot{+x, +y, +z, f}:
      (+hx, +h1) = h
      (+hy, +hz) = h1
      took_lead.at(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Nat.is_lt(z, 10n), x, y, z, f, {==}, {==}, {==}, hx, hy, hz)

def took_sand.at(b: Bool, c: Bool, d: Bool, +x: Nat, +y: Nat, +z: Nat, f: Bool, +e: {Nat.is_lt(x, 10n) == b : Bool}, +g: {Nat.is_lt(y, 10n) == c : Bool}, +i: {Nat.is_lt(z, 10n) == d : Bool}, +hx: T.Le(x, 10n), +hy: T.Le(y, 10n), +hz: T.Le(z, 10n)) ->
    Took(Tr.Pot{x, y, z, f}, Tr.sand_if(b, c, d, Tr.Pot{x, y, z, f})):
  match b c d f:
    case True{} True{} True{} True{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case True{} True{} True{} False{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case True{} True{} False{} True{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case True{} True{} False{} False{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case True{} False{} True{} True{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case True{} False{} True{} False{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case True{} False{} False{} True{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case True{} False{} False{} False{}:
      ((A.succ_le_of_lt(x, 10n, e), (hy, hz)), one_x(x, y, z))
    case False{} True{} True{} True{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case False{} True{} True{} False{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case False{} True{} False{} True{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case False{} True{} False{} False{}:
      ((hx, (A.succ_le_of_lt(y, 10n, g), hz)), one_y(x, y, z))
    case False{} False{} True{} True{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case False{} False{} True{} False{}:
      ((hx, (hy, A.succ_le_of_lt(z, 10n, i))), one_z(x, y, z))
    case False{} False{} False{} True{}:
      (A.le_of_lt_false(x, 10n, e), (A.le_of_lt_false(y, 10n, g), A.le_of_lt_false(z, 10n, i)))
    case False{} False{} False{} False{}:
      (A.le_of_lt_false(x, 10n, e), (A.le_of_lt_false(y, 10n, g), A.le_of_lt_false(z, 10n, i)))

def took_sand(k: Tr.Pot, +h: Fits(k)) -> Took(k, Tr.sand_in(k)):
  match k:
    case Tr.Pot{+x, +y, +z, f}:
      (+hx, +h1) = h
      (+hy, +hz) = h1
      took_sand.at(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Nat.is_lt(z, 10n), x, y, z, f, {==}, {==}, {==}, hx, hy, hz)

def took_ok(l: Bool, +k: Tr.Pot, +h: Fits(k)) -> Took(k, Tr.through(l, k)):
  match l:
    case True{}:
      took_lead(k, h)
    case False{}:
      took_sand(k, h)

# ---- A supply belt's visit ----

def Done(+s: Nat, +u: Nat, o: Tr.Out) -> Data:
  match o:
    case Tr.Out{+k, +b, +lo}:
      M.Both(Fits(k), M.Both(Two.Same(Nat.add(stock(k), Two.size(b)), s), Two.Some_f(u, b, lo)))

def Jam(o: Tr.Out) -> Data:
  match o:
    case Tr.Out{+k, b, lo}:
      Full(k)

def stay1_ok(+k: Tr.Pot, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 1n), s), +hp: Two.At_f(d, p)) -> Done(s, d, Tr.Out{k, Two.P1{p}, p}):
  (fit, (hs, (d, ((hp, (hp, Unit{})), (Two.below_refl_f(p), A.le_refl(d))))))

def gone1_ok(+k: Tr.Pot, +j: Tr.Pot, +d: Nat, +s: Nat, +hs: Two.Same(Nat.add(stock(k), 1n), s), +t: M.Both(Fits(j), Two.Same(stock(j), 1n+stock(k)))) -> Done(s, d, Tr.Out{j, Two.P0{}, M.one()}):
  (+fj, +hj) = t
  (fj, (Two.shift(stock(j), stock(k), 0n, s, hj, hs), (0n, ((Unit{}, (Two.low_one(), Unit{})), (Unit{}, A.zero_le(d))))))

def at1_ok(end: Bool, m: Maybe<&2, Tr.Pot>, +k: Tr.Pot, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 1n), s), +hp: Two.At_f(d, p), +t: Took(k, m)) ->
    Done(s, d, Tr.at1(end, m, k, p)):
  match end m:
    case True{} Some{+j}:
      gone1_ok(k, j, d, s, hs, t)
    case True{} None{}:
      stay1_ok(k, p, d, s, fit, hs, hp)
    case False{} m:
      stay1_ok(k, p, d, s, fit, hs, hp)

def mv1_ok(+l: Bool, +k: Tr.Pot, +p: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 1n), s), +hp: Two.At_f(d, p)) -> Done(s, d, Tr.mv1(l, k, p)):
  at1_ok(U32.is_le(M.one(), p), Tr.through(l, k), k, p, d, s, fit, hs, hp, took_ok(l, k, fit))

def stay2_ok(+k: Tr.Pot, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 2n), s), +hp: Two.At_f(d, p), +hq: Two.At_f(5n+d, q), +hs2: Two.Sp(p, q)) ->
    Done(s, 5n+d, Tr.stay2(k, p, q)):
  (fit, (hs, (d, (((hp, hq), (Two.at_low_f(5n+d, p, q, Two.at_up_f(d, 5n+d, p, A.le_add_l(5n, d), hp), hq), hs2)), (Two.low_r_f(p, q), A.le_refl(5n+d))))))

def at2_ok(+l: Bool, end: Bool, m: Maybe<&2, Tr.Pot>, +k: Tr.Pot, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 2n), s), +hp: Two.At_f(d, p), +hq: Two.At_f(6n+d, q), +hs2: Two.Sp(p, q), +t: Took(k, m)) ->
    Done(s, 5n+d, Tr.at2(l, end, m, k, p, q)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      mv1_ok(l, j, M.lead(q, Tr.fast(), M.one()), 5n+d, s, fj, Two.shift(stock(j), stock(k), 1n, s, hj, hs), Two.at_lead_f(q, 5n+d, hq))
    case True{} None{}:
      stay2_ok(k, p, M.follow(q, p, Tr.fast(), M.one()), d, s, fit, hs, hp, Two.at_follow_f(q, p, d, hq, hp), Two.sp_on(p, p, q, hs2, h => h))
    case False{} m:
      stay2_ok(k, p, M.follow(q, p, Tr.fast(), M.one()), d, s, fit, hs, hp, Two.at_follow_f(q, p, d, hq, hp), Two.sp_on(p, p, q, hs2, h => h))

def mv2_ok(+l: Bool, +k: Tr.Pot, +p: U32, +q: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 2n), s), +hp: Two.At_f(d, p), +hq: Two.At_f(6n+d, q), +hs2: Two.Sp(p, q)) ->
    Done(s, 5n+d, Tr.mv2(l, k, p, q)):
  at2_ok(l, U32.is_le(M.one(), p), Tr.through(l, k), k, p, q, d, s, fit, hs, hp, hq, hs2, took_ok(l, k, fit))

def stay3_ok(+k: Tr.Pot, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 3n), s), +hp: Two.At_f(d, p), +hq: Two.At_f(5n+d, q), +hr: Two.At_f(10n+d, r),
  +hs2: Two.Sp(p, q), +hs3: Two.Sp(q, r)) -> Done(s, 10n+d, Tr.stay3(k, p, q, r)):
  (fit, (hs, (d, (((hp, (hq, hr)), (Two.at_low_f(10n+d, M.lower(p, q), r, Two.at_low_f(10n+d, p, q, Two.at_up_f(d, 10n+d, p, A.le_add_l(10n, d), hp), Two.at_up_f(5n+d, 10n+d, q, A.le_add_l(5n, 5n+d), hq)), hr), (hs2, hs3))),
    (Two.low_r_f(M.lower(p, q), r), A.le_refl(10n+d))))))

def jam3_ok(+k: Tr.Pot, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 3n), s), +hp: Two.At_f(d, p), +hq: Two.At_f(6n+d, q), +hr: Two.At_f(11n+d, r),
  +hs2: Two.Sp(p, q), +hs3: Two.Sp(q, r)) -> Done(s, 10n+d, Tr.stay3q(k, p, M.follow(q, p, Tr.fast(), M.one()), r)):
  +q1 = {M.follow(q, p, Tr.fast(), M.one()) : U32}
  +h1 = {Two.at_follow_f(q, p, d, hq, hp) : Two.At_f(5n+d, q1)}
  stay3_ok(k, p, q1, M.follow(r, q1, Tr.fast(), M.one()), d, s, fit, hs, hp, h1, Two.at_follow_f(r, q1, 5n+d, hr, h1), Two.sp_on(p, p, q, hs2, h => h),
    Two.sp_on(q, q1, r, hs3, h => Two.wide_follow(q, p, Two.at_in_f(6n+d, q, hq), h)))

def at3_ok(+l: Bool, end: Bool, m: Maybe<&2, Tr.Pot>, +k: Tr.Pot, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 3n), s), +hp: Two.At_f(d, p), +hq: Two.At_f(6n+d, q), +hr: Two.At_f(11n+d, r),
  +hs2: Two.Sp(p, q), +hs3: Two.Sp(q, r), +t: Took(k, m)) -> Done(s, 10n+d, Tr.at3(l, end, m, k, p, q, r)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      mv2_ok(l, j, M.lead(q, Tr.fast(), M.one()), r, 5n+d, s, fj, Two.shift(stock(j), stock(k), 2n, s, hj, hs), Two.at_lead_f(q, 5n+d, hq), hr,
        Two.sp_up(q, M.lead(q, Tr.fast(), M.one()), r, hs3, h => Two.wide_lead(q, Two.at_in_f(6n+d, q, hq), h)))
    case True{} None{}:
      jam3_ok(k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3)
    case False{} m:
      jam3_ok(k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3)

def mv3_ok(+l: Bool, +k: Tr.Pot, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 3n), s), +hp: Two.At_f(d, p), +hq: Two.At_f(6n+d, q), +hr: Two.At_f(11n+d, r),
  +hs2: Two.Sp(p, q), +hs3: Two.Sp(q, r)) -> Done(s, 10n+d, Tr.mv3(l, k, p, q, r)):
  at3_ok(l, U32.is_le(M.one(), p), Tr.through(l, k), k, p, q, r, d, s, fit, hs, hp, hq, hr, hs2, hs3, took_ok(l, k, fit))

def up_done(+u: Nat, +v: Nat, +s: Nat, o: Tr.Out, +le: T.Le(u, v), h: Done(s, u, o)) -> Done(s, v, o):
  match o:
    case Tr.Out{+k, +b, +lo}:
      (a, r1) = h
      (c, r2) = r1
      (+e, r3) = r2
      (x, r4) = r3
      (y, z) = r4
      (a, (c, (e, (x, (y, A.le_trans(Two.len_f(e, b), u, v, z, le))))))

def Went(+s: Nat, +t: Nat, +o: Tr.Out) -> Data:
  Either<&2, &2, Done(s, A.pred(t), o), M.Both(Jam(o), Done(s, 10n, o))>

def top1(end: Bool, m: Maybe<&2, Tr.Pot>, +k: Tr.Pot, +p: U32, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 1n), s), +hp: Two.At_f(0n, p), +t: Took(k, m)) -> Went(s, 0n, Tr.at1(end, m, k, p)):
  match end m:
    case True{} Some{+j}:
      Inl{gone1_ok(k, j, 0n, s, hs, t)}
    case True{} None{}:
      Inl{stay1_ok(k, p, 0n, s, fit, hs, hp)}
    case False{} m:
      Inl{stay1_ok(k, p, 0n, s, fit, hs, hp)}

def top2(+l: Bool, end: Bool, m: Maybe<&2, Tr.Pot>, +k: Tr.Pot, +p: U32, +q: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 2n), s), +hp: Two.At_f(0n, p), +hq: Two.At_f(5n, q), +hs2: Two.Sp(p, q), +t: Took(k, m)) ->
    Went(s, 5n, Tr.at2(l, end, m, k, p, q)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      Inl{mv1_ok(l, j, M.lead(q, Tr.fast(), M.one()), 4n, s, fj, Two.shift(stock(j), stock(k), 1n, s, hj, hs), Two.at_lead_f(q, 4n, hq))}
    case True{} None{}:
      Inr{(t, up_done(5n, 10n, s, Tr.stay2(k, p, M.follow(q, p, Tr.fast(), M.one())), {==}, at2_ok(l, True{}, None{}, k, p, q, 0n, s, fit, hs, hp, Two.at_up_f(5n, 6n, q, {==}, hq), hs2, t)))}
    case False{} m:
      Empty.absurd(Went(s, 5n, Tr.at2(l, False{}, m, k, p, q)), Two.not_end_f(p, hp, e))

def top3(+l: Bool, end: Bool, m: Maybe<&2, Tr.Pot>, +k: Tr.Pot, +p: U32, +q: U32, +r: U32, +s: Nat, +e: {U32.is_le(M.one(), p) == end : Bool}, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 3n), s), +hp: Two.At_f(0n, p), +hq: Two.At_f(5n, q), +hr: Two.At_f(10n, r),
  +hs2: Two.Sp(p, q), +hs3: Two.Sp(q, r), +t: Took(k, m)) -> Went(s, 10n, Tr.at3(l, end, m, k, p, q, r)):
  match end m:
    case True{} Some{+j}:
      (+fj, +hj) = t
      Inl{mv2_ok(l, j, M.lead(q, Tr.fast(), M.one()), r, 4n, s, fj, Two.shift(stock(j), stock(k), 2n, s, hj, hs), Two.at_lead_f(q, 4n, hq), hr,
        Two.sp_up(q, M.lead(q, Tr.fast(), M.one()), r, hs3, h => Two.wide_lead(q, Two.at_in_f(5n, q, hq), h)))}
    case True{} None{}:
      Inr{(t, at3_ok(l, True{}, None{}, k, p, q, r, 0n, s, fit, hs, hp, Two.at_up_f(5n, 6n, q, {==}, hq), Two.at_up_f(10n, 11n, r, {==}, hr), hs2, hs3, t))}
    case False{} m:
      Empty.absurd(Went(s, 10n, Tr.at3(l, False{}, m, k, p, q, r)), Two.not_end_f(p, hp, e))

def go1_ok(+l: Bool, e: Nat, +k: Tr.Pot, +p: U32, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 1n), s), +hp: Two.At_f(e, p)) -> Went(s, e, Tr.mv1(l, k, M.lead(p, Tr.fast(), M.one()))):
  match e:
    case 0n:
      top1(U32.is_le(M.one(), M.lead(p, Tr.fast(), M.one())), Tr.through(l, k), k, M.lead(p, Tr.fast(), M.one()), s, fit, hs, Two.at_lead0_f(p, hp), took_ok(l, k, fit))
    case 1n+(+d):
      Inl{mv1_ok(l, k, M.lead(p, Tr.fast(), M.one()), d, s, fit, hs, Two.at_lead_f(p, d, hp))}

def go2_ok(+l: Bool, e: Nat, +k: Tr.Pot, +p: U32, +q: U32, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 2n), s), +hp: Two.At_f(e, p), +hq: Two.At_f(5n+e, q), +hs2: Two.Sp(p, q)) ->
    Went(s, 5n+e, Tr.mv2(l, k, M.lead(p, Tr.fast(), M.one()), q)):
  match e:
    case 0n:
      top2(l, U32.is_le(M.one(), M.lead(p, Tr.fast(), M.one())), Tr.through(l, k), k, M.lead(p, Tr.fast(), M.one()), q, s, {==}, fit, hs, Two.at_lead0_f(p, hp), hq,
        Two.sp_up(p, M.lead(p, Tr.fast(), M.one()), q, hs2, h => Two.wide_lead(p, Two.at_in_f(0n, p, hp), h)), took_ok(l, k, fit))
    case 1n+(+d):
      Inl{mv2_ok(l, k, M.lead(p, Tr.fast(), M.one()), q, d, s, fit, hs, Two.at_lead_f(p, d, hp), hq, Two.sp_up(p, M.lead(p, Tr.fast(), M.one()), q, hs2, h => Two.wide_lead(p, Two.at_in_f(1n+d, p, hp), h)))}

def go3_ok(+l: Bool, e: Nat, +k: Tr.Pot, +p: U32, +q: U32, +r: U32, +s: Nat, +fit: Fits(k), +hs: Two.Same(Nat.add(stock(k), 3n), s), +hp: Two.At_f(e, p), +hq: Two.At_f(5n+e, q), +hr: Two.At_f(10n+e, r), +hs2: Two.Sp(p, q), +hs3: Two.Sp(q, r)) ->
    Went(s, 10n+e, Tr.mv3(l, k, M.lead(p, Tr.fast(), M.one()), q, r)):
  match e:
    case 0n:
      top3(l, U32.is_le(M.one(), M.lead(p, Tr.fast(), M.one())), Tr.through(l, k), k, M.lead(p, Tr.fast(), M.one()), q, r, s, {==}, fit, hs, Two.at_lead0_f(p, hp), hq, hr,
        Two.sp_up(p, M.lead(p, Tr.fast(), M.one()), q, hs2, h => Two.wide_lead(p, Two.at_in_f(0n, p, hp), h)), hs3, took_ok(l, k, fit))
    case 1n+(+d):
      Inl{mv3_ok(l, k, M.lead(p, Tr.fast(), M.one()), q, r, d, s, fit, hs, Two.at_lead_f(p, d, hp), hq, hr, Two.sp_up(p, M.lead(p, Tr.fast(), M.one()), q, hs2, h => Two.wide_lead(p, Two.at_in_f(1n+d, p, hp), h)), hs3)}

def went1(+l: Bool, +e: Nat, +k: Tr.Pot, +p: U32, +lo: U32, +fit: Fits(k), +h: Two.Belt_f(e, Two.P1{p}, lo)) -> Went(Nat.add(stock(k), 1n), e, Tr.mv1(l, k, M.lead(p, Tr.fast(), M.one()))):
  (+hp, r) = h
  go1_ok(l, e, k, p, Nat.add(stock(k), 1n), fit, (A.le_refl(Nat.add(stock(k), 1n)), A.le_refl(Nat.add(stock(k), 1n))), hp)

def went2(+l: Bool, +e: Nat, +k: Tr.Pot, +p: U32, +q: U32, +lo: U32, +fit: Fits(k), +h: Two.Belt_f(e, Two.P2{p, q}, lo)) -> Went(Nat.add(stock(k), 2n), 5n+e, Tr.mv2(l, k, M.lead(p, Tr.fast(), M.one()), q)):
  (+hi, +r) = h
  (+hp, +hq) = hi
  (hl, +sp) = r
  go2_ok(l, e, k, p, q, Nat.add(stock(k), 2n), fit, (A.le_refl(Nat.add(stock(k), 2n)), A.le_refl(Nat.add(stock(k), 2n))), hp, hq, sp)

def went3(+l: Bool, +e: Nat, +k: Tr.Pot, +p: U32, +q: U32, +r: U32, +lo: U32, +fit: Fits(k), +h: Two.Belt_f(e, Two.P3{p, q, r}, lo)) -> Went(Nat.add(stock(k), 3n), 10n+e, Tr.mv3(l, k, M.lead(p, Tr.fast(), M.one()), q, r)):
  (+hi, +r1) = h
  (+hp, +hi2) = hi
  (+hq, +hr) = hi2
  (hl, +ss) = r1
  (+sp, +sq) = ss
  go3_ok(l, e, k, p, q, r, Nat.add(stock(k), 3n), fit, (A.le_refl(Nat.add(stock(k), 3n)), A.le_refl(Nat.add(stock(k), 3n))), hp, hq, hr, sp, sq)

# ---- One supply line in a tick ----
#
# h: what was held for the mixers when the feeds were done, in ticks of work, with their credit g.
# j: items of the line in the print then. r: crafts that ended since.
def Line(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat) -> Data:
  M.Both(Fits(k), M.Both(Two.Belt_f(e, b, lo), M.Both(Two.Ended(d, b, lo), M.Both(K_k(m, l, h, g, Two.len_f(e, b), 0n, d), Two.Same(Nat.add(Nat.add(stock(k), Two.size(b)), r), j)))))

def same_go(+a: Nat, +b: Nat, +c: Nat, +j: Nat, +e: Two.Same(b, a), +h: Two.Same(Nat.add(a, c), j)) -> Two.Same(Nat.add(b, c), j):
  (+e1, +e2) = e
  (+h1, +h2) = h
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}], [b, c, j, a], (e1, (h1, Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}], [j, b, c, a], (e2, (h2, Unit{})), {==}))

def Lined(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +r: Nat, +d: Nat, o: Tr.Out) -> Data:
  match o:
    case Tr.Out{+k1, +b1, +lo1}:
      Sigma<&2, &2, Nat, +e1 => Line(m, l, h, j, g, k1, b1, lo1, e1, r, 1n+d)>

# The mixers are full of it: they were when the tick began.
def full_held(+x: Nat, +y: Nat, +z: Nat, +n: Nat, +r: Nat, +j: Nat, +h: Nat, +jx: T.Le(10n, x), +jy: T.Le(10n, y), +jz: T.Le(10n, z), +js: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(x, y), z), n), r), j), +up: T.Le(Nat.mul(80n, j), h)) -> T.Le(2400n, h):
  +a = {T.lin(T.Claim{T.K{30n}, T.V{0n}}, [T.Claim{T.K{30n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.V{5n}}, T.V{0n}}], [j, x, y, z, n, r], ({T.lin(T.Claim{T.K{30n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{2n}}], [x, y, z], (jx, (jy, (jz, Unit{}))), {==}) : T.Le(30n, Nat.add(Nat.add(x, y), z))}, (js, Unit{})), {==}) : T.Le(30n, j)}
  T.lin(T.Claim{T.K{2400n}, T.V{0n}}, [T.Claim{T.K{2370n}, T.Times{79n, T.V{1n}}}, T.Claim{T.K{30n}, T.V{1n}}, T.Claim{T.Times{80n, T.V{1n}}, T.V{0n}}], [h, j], ({T.lin(T.Claim{T.K{2370n}, T.Times{79n, T.V{0n}}}, [T.Claim{T.K{2310n}, T.Times{77n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{2310n}, T.Times{77n, T.V{0n}}}, [T.Claim{T.K{2250n}, T.Times{75n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{2250n}, T.Times{75n, T.V{0n}}}, [T.Claim{T.K{2190n}, T.Times{73n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{2190n}, T.Times{73n, T.V{0n}}}, [T.Claim{T.K{2130n}, T.Times{71n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{2130n}, T.Times{71n, T.V{0n}}}, [T.Claim{T.K{2070n}, T.Times{69n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{2070n}, T.Times{69n, T.V{0n}}}, [T.Claim{T.K{2010n}, T.Times{67n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{2010n}, T.Times{67n, T.V{0n}}}, [T.Claim{T.K{1950n}, T.Times{65n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1950n}, T.Times{65n, T.V{0n}}}, [T.Claim{T.K{1890n}, T.Times{63n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1890n}, T.Times{63n, T.V{0n}}}, [T.Claim{T.K{1830n}, T.Times{61n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1830n}, T.Times{61n, T.V{0n}}}, [T.Claim{T.K{1770n}, T.Times{59n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1770n}, T.Times{59n, T.V{0n}}}, [T.Claim{T.K{1710n}, T.Times{57n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1710n}, T.Times{57n, T.V{0n}}}, [T.Claim{T.K{1650n}, T.Times{55n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1650n}, T.Times{55n, T.V{0n}}}, [T.Claim{T.K{1590n}, T.Times{53n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1590n}, T.Times{53n, T.V{0n}}}, [T.Claim{T.K{1530n}, T.Times{51n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1530n}, T.Times{51n, T.V{0n}}}, [T.Claim{T.K{1470n}, T.Times{49n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1470n}, T.Times{49n, T.V{0n}}}, [T.Claim{T.K{1410n}, T.Times{47n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1410n}, T.Times{47n, T.V{0n}}}, [T.Claim{T.K{1350n}, T.Times{45n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1350n}, T.Times{45n, T.V{0n}}}, [T.Claim{T.K{1290n}, T.Times{43n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1290n}, T.Times{43n, T.V{0n}}}, [T.Claim{T.K{1230n}, T.Times{41n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1230n}, T.Times{41n, T.V{0n}}}, [T.Claim{T.K{1170n}, T.Times{39n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1170n}, T.Times{39n, T.V{0n}}}, [T.Claim{T.K{1110n}, T.Times{37n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1110n}, T.Times{37n, T.V{0n}}}, [T.Claim{T.K{1050n}, T.Times{35n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{1050n}, T.Times{35n, T.V{0n}}}, [T.Claim{T.K{990n}, T.Times{33n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{990n}, T.Times{33n, T.V{0n}}}, [T.Claim{T.K{930n}, T.Times{31n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{930n}, T.Times{31n, T.V{0n}}}, [T.Claim{T.K{870n}, T.Times{29n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{870n}, T.Times{29n, T.V{0n}}}, [T.Claim{T.K{810n}, T.Times{27n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{810n}, T.Times{27n, T.V{0n}}}, [T.Claim{T.K{750n}, T.Times{25n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{750n}, T.Times{25n, T.V{0n}}}, [T.Claim{T.K{690n}, T.Times{23n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{690n}, T.Times{23n, T.V{0n}}}, [T.Claim{T.K{630n}, T.Times{21n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{630n}, T.Times{21n, T.V{0n}}}, [T.Claim{T.K{570n}, T.Times{19n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{570n}, T.Times{19n, T.V{0n}}}, [T.Claim{T.K{510n}, T.Times{17n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{510n}, T.Times{17n, T.V{0n}}}, [T.Claim{T.K{450n}, T.Times{15n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{450n}, T.Times{15n, T.V{0n}}}, [T.Claim{T.K{390n}, T.Times{13n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{390n}, T.Times{13n, T.V{0n}}}, [T.Claim{T.K{330n}, T.Times{11n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{330n}, T.Times{11n, T.V{0n}}}, [T.Claim{T.K{270n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{270n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{210n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{210n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{150n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{150n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{90n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], ({T.lin(T.Claim{T.K{90n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}, T.Claim{T.K{30n}, T.V{0n}}], [j], (a, (a, (a, Unit{}))), {==}) : T.Le(90n, Nat.mul(3n, j))}, (a, (a, Unit{}))), {==}) : T.Le(150n, Nat.mul(5n, j))}, (a, (a, Unit{}))), {==}) : T.Le(210n, Nat.mul(7n, j))}, (a, (a, Unit{}))), {==}) : T.Le(270n, Nat.mul(9n, j))}, (a, (a, Unit{}))), {==}) : T.Le(330n, Nat.mul(11n, j))}, (a, (a, Unit{}))), {==}) : T.Le(390n, Nat.mul(13n, j))}, (a, (a, Unit{}))), {==}) : T.Le(450n, Nat.mul(15n, j))}, (a, (a, Unit{}))), {==}) : T.Le(510n, Nat.mul(17n, j))}, (a, (a, Unit{}))), {==}) : T.Le(570n, Nat.mul(19n, j))}, (a, (a, Unit{}))), {==}) : T.Le(630n, Nat.mul(21n, j))}, (a, (a, Unit{}))), {==}) : T.Le(690n, Nat.mul(23n, j))}, (a, (a, Unit{}))), {==}) : T.Le(750n, Nat.mul(25n, j))}, (a, (a, Unit{}))), {==}) : T.Le(810n, Nat.mul(27n, j))}, (a, (a, Unit{}))), {==}) : T.Le(870n, Nat.mul(29n, j))}, (a, (a, Unit{}))), {==}) : T.Le(930n, Nat.mul(31n, j))}, (a, (a, Unit{}))), {==}) : T.Le(990n, Nat.mul(33n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1050n, Nat.mul(35n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1110n, Nat.mul(37n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1170n, Nat.mul(39n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1230n, Nat.mul(41n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1290n, Nat.mul(43n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1350n, Nat.mul(45n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1410n, Nat.mul(47n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1470n, Nat.mul(49n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1530n, Nat.mul(51n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1590n, Nat.mul(53n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1650n, Nat.mul(55n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1710n, Nat.mul(57n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1770n, Nat.mul(59n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1830n, Nat.mul(61n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1890n, Nat.mul(63n, j))}, (a, (a, Unit{}))), {==}) : T.Le(1950n, Nat.mul(65n, j))}, (a, (a, Unit{}))), {==}) : T.Le(2010n, Nat.mul(67n, j))}, (a, (a, Unit{}))), {==}) : T.Le(2070n, Nat.mul(69n, j))}, (a, (a, Unit{}))), {==}) : T.Le(2130n, Nat.mul(71n, j))}, (a, (a, Unit{}))), {==}) : T.Le(2190n, Nat.mul(73n, j))}, (a, (a, Unit{}))), {==}) : T.Le(2250n, Nat.mul(75n, j))}, (a, (a, Unit{}))), {==}) : T.Le(2310n, Nat.mul(77n, j))}, (a, (a, Unit{}))), {==}) : T.Le(2370n, Nat.mul(79n, j))}, (a, (up, Unit{}))), {==})

def line_went(o: Tr.Out, d: Nat, +m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +r: Nat, +first: T.Le(d, 0n), +hl: T.Le(l, Nat.mul(3n, m)), +top: T.Le(g, Nat.mul(400n, m)),
  +up: T.Le(Nat.mul(80n, j), h), +went: Went(Nat.add(stock(k), Two.size(b)), Two.len_f(e, b), o), +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Lined(m, l, h, j, g, r, d, o):
  match o d went:
    case Tr.Out{+k1, +b1, +lo1} 1n+(+d) went:
      Two.is_clash(Lined(m, l, h, j, g, r, 1n+d, Tr.Out{k1, b1, lo1}), first)
    case Tr.Out{+k1, +b1, +lo1} 0n Inl{(+fit, (+sm, (+e1, (+hb, (+en, +le)))))}:
      (f0, +l1) = ln
      (hb0, +l2) = l1
      (he0, +l3) = l2
      (+kk, +js) = l3
      (e1, (fit, (hb, (Inr{en}, (K_near_k(m, l, h, h, g, Two.len_f(e, b), Two.len_f(e1, b1), 0n, A.le_refl(h), le, top, kk),
        same_go(Nat.add(stock(k), Two.size(b)), Nat.add(stock(k1), Two.size(b1)), r, j, sm, js))))))
    case Tr.Out{Tr.Pot{+x1, +y1, +z1, +f1}, +b1, +lo1} 0n Inr{((+jx, (+jy, +jz)), (+fit, (+sm, (+e1, (+hb, (+en, +le))))))}:
      (f0, +l1) = ln
      (hb0, +l2) = l1
      (he0, +l3) = l2
      (kk, +js) = l3
      +sj = {same_go(Nat.add(stock(k), Two.size(b)), Nat.add(Nat.add(Nat.add(x1, y1), z1), Two.size(b1)), r, j, sm, js) : Two.Same(Nat.add(Nat.add(Nat.add(Nat.add(x1, y1), z1), Two.size(b1)), r), j)}
      (e1, (fit, (hb, (Inr{en}, (K_jam_k(m, l, h, g, Two.len_f(e1, b1), 0n, hl, full_held(x1, y1, z1, Two.size(b1), r, j, h, jx, jy, jz, Two.same_l(Nat.add(Nat.add(Nat.add(Nat.add(x1, y1), z1), Two.size(b1)), r), j, sj), up), le), sj)))))

# The belt is empty.
def line_empty(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +d1: Nat, +one_: T.Le(d1, 1n), +top: T.Le(g, Nat.mul(400n, m)), +ln: Line(m, l, h, j, g, k, Two.P0{}, lo, e, r, d)) ->
    Line(m, l, h, j, g, k, Two.P0{}, M.one(), 0n, r, d1):
  (+fit, +l1) = ln
  (hb0, +l2) = l1
  (he0, +l3) = l2
  (kk, +js) = l3
  (fit, ((Unit{}, (Two.low_one(), Unit{})), (Inr{Unit{}}, (Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{400n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{400n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{3n}}}], [g, Nat.mul(l, Nat.add(0n, d1)), m, l, Nat.mul(l, 1n)], (top, (Two.mul_up(l, Nat.add(0n, d1), 1n, one_), (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}))), {==})}, js))))

# A mixer used c of it, for as many crafts.
def line_bake(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +k1: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +r: Nat, +c: Nat, +d: Nat, +fit: Fits(k1), +sm: Two.Same(Nat.add(stock(k1), c), stock(k)),
  +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Line(m, l, h, j, g, k1, b, lo, e, Nat.add(c, r), d):
  (+x1, +x2) = sm
  (fit0, +l1) = ln
  (+hb, +l2) = l1
  (+he, +l3) = l2
  (+kk, +js) = l3
  (+j1, +j2) = js
  (fit, (hb, (he, (kk, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{4n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{5n}}, T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{3n}}, T.V{4n}}], [stock(k1), Two.size(b), c, r, j, stock(k)], (x1, (j1, Unit{})), {==}),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{5n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.V{4n}}}], [j, stock(k1), Two.size(b), c, r, stock(k)], (x2, (j2, Unit{})), {==}))))))

def line_fits(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Fits(k):
  (+a, b1) = ln
  a

def line_belt(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Two.Belt_f(e, b, lo):
  (a, +b1) = ln
  (+b2, b3) = b1
  b2
