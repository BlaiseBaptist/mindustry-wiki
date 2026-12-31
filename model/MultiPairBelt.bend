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

# An inlet belt of the 6x4 with two multi-presses that waits, because both are full at 20.
# As in MultiCruBelt.bend. Written by explore/multi/gen_pair_loop.py and fill.py.

# The front item is refused: the presses hold 40.
def item_held(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, n, lag, w, 1n+u),
  +top: Nat, +most: Nat, +full: T.Le(40n, a), +t: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)),
  +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), C))) -> Su.Item(N, q, C, E, R, a, n, lag, most, u):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(40n, a, q, full) : T.Le(Nat.mul(40n, q), Nat.mul(a, q))}
  +v = {Nat.mul(most, N) : Nat}
  +x = {Nat.mul(a, q) : Nat}
  +z = {Nat.mul(n, q) : Nat}
  +d = {Nat.mul(u, N) : Nat}
  +g1 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{1n}}}, T.Plus{T.Times{45n, T.V{2n}}, T.V{3n}}}], [lag, Nat.mul(most, N), q, C, top, N], (t, (h4, Unit{})), {==}) : T.Le(Nat.add(lag, Nat.mul(most, N)), Nat.add(Nat.mul(45n, q), C))}
  (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Times{5n, T.V{6n}}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{45n, T.V{6n}}, T.V{5n}}}, T.Claim{T.Times{40n, T.V{6n}}, T.V{2n}}], [lag, Nat.mul(most, N), Nat.mul(a, q), Nat.mul(n, q), R, C, q, Nat.mul(u, N)], (g1, (ma, Unit{})), {==}), h5))

def in_held(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +full: T.Le(40n, a), +top: Nat, +t: T.Le(lag, Nat.add(top, N)),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), In.stay_left(b, speed), In.clear_stay(b, speed),
    item_held(N, q, C, E, R, a, Li.count(b), lag, w, u, it, top, most, full, t, h5, h4))
