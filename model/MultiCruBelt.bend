import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# An inlet belt of the 3x4 with one crucible: PyraIn.In for a belt in short form,
# with a constant C for each item, and a crucible that is full at 30.
# Written by explore/multi/fill.py from explore/multi/src.

def In_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{b, low, n}:
      In.In(rs, N, q, C, E, W, lag, a, u, b, low, n)

def in_as(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +v: Nat, +e: {u == v : Nat}, i: In_b(x, rs, N, q, C, E, W, lag, a, u)) -> In_b(x, rs, N, q, C, E, W, lag, a, v):
  %e : In_b(x, rs, N, q, C, E, W, lag, a, _)
  i

def works_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +old: Nat, +lag: Nat, +a: Nat, +old_a: Nat, +u: Nat, +D: Nat, i: In_b(x, rs, N, q, C, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), W)))) -> In_b(x, rs, N, q, C, E, W, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{b, low, n}:
      In.in_work(rs, N, q, C, E, W, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In_b(x, rs, N, q, C, E, W, lag, a, u), +ee: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(W, most), +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{b, low, n}:
      In.in_idle(rs, N, q, C, E, W, lag, a, u, b, low, n, i, ee, few, top, most, ha, hr, h)

# A craft pays with m items what its steps to come are worth.
def pays(+m: Nat, +a: Nat, +q: Nat, +old: Nat, +W: Nat, +h: T.Le(m, a), +hq: T.Le(Nat.mul(m, q), W)) -> T.Le(Nat.add(Nat.mul(a, q), old), Nat.add(old, Nat.add(Nat.mul(Nat.sub(a, m), q), W))):
  +e = {Equal.sym(Nat, a, Nat.add(m, Nat.sub(a, m)), Su.sub_yes(a, m, h)) : {Nat.add(m, Nat.sub(a, m)) == a : Nat}}
  +v = {Nat.mul(Nat.sub(a, m), q) : Nat}
  +x = {Nat.mul(m, q) : Nat}
  %e : T.Le(Nat.add(Nat.mul(_, q), old), Nat.add(old, Nat.add(Nat.mul(Nat.sub(a, m), q), W)))
  %Equal.sym(Nat, Nat.mul(Nat.add(m, Nat.sub(a, m)), q), Nat.add(Nat.mul(m, q), Nat.mul(Nat.sub(a, m), q)), A.add_mul(m, Nat.sub(a, m), q)) : T.Le(Nat.add(_, old), Nat.add(old, Nat.add(Nat.mul(Nat.sub(a, m), q), W)))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(m, q), Nat.mul(Nat.sub(a, m), q), old, W], (hq, Unit{}), {==})

# The front item is refused: the crucible holds 30.
def item_held(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, n, lag, w, 1n+u),
  +top: Nat, +most: Nat, +full: T.Le(30n, a), +t: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)),
  +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, q), C))) -> Su.Item(N, q, C, E, R, a, n, lag, most, u):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(30n, a, q, full) : T.Le(Nat.mul(30n, q), Nat.mul(a, q))}
  +v = {Nat.mul(most, N) : Nat}
  +x = {Nat.mul(a, q) : Nat}
  +z = {Nat.mul(n, q) : Nat}
  +d = {Nat.mul(u, N) : Nat}
  +g1 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{35n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{1n}}}, T.Plus{T.Times{35n, T.V{2n}}, T.V{3n}}}], [lag, Nat.mul(most, N), q, C, top, N], (t, (h4, Unit{})), {==}) : T.Le(Nat.add(lag, Nat.mul(most, N)), Nat.add(Nat.mul(35n, q), C))}
  (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Times{5n, T.V{6n}}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{35n, T.V{6n}}, T.V{5n}}}, T.Claim{T.Times{30n, T.V{6n}}, T.V{2n}}], [lag, Nat.mul(most, N), Nat.mul(a, q), Nat.mul(n, q), R, C, q, Nat.mul(u, N)], (g1, (ma, Unit{})), {==}), h5))

def in_held(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +full: T.Le(30n, a), +top: Nat, +t: T.Le(lag, Nat.add(top, N)),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), In.stay_left(b, speed), In.clear_stay(b, speed),
    item_held(N, q, C, E, R, a, Li.count(b), lag, w, u, it, top, most, full, t, h5, h4))
