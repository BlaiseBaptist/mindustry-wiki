import Base
import ./Arith.bend as A
import ./PulvSize.bend as Zi
import ./PulvTriSold.bend as So
import ./PulvTriToil.bend as To
import ./Rate.bend as R
import ./Timing.bend as T

# From items a second to ticks of work: the sizes for three pulverizers, up to 9/2 a second.
# Written by explore/pulver/proof/pre.py from triSize.src, after size.src.

def fits_work(+rn: Nat, +p: Nat, +q: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(9n, p))) -> T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(3n, Nat.mul(3n, Nat.mul(p, q)))):
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{3n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Times{9n, T.V{1n}}}], [Nat.mul(rn, q), Nat.mul(p, q), Nat.mul(Nat.mul(rn, 2n), q), Nat.mul(Nat.mul(9n, p), q)], (A.mul_le_mul_r(Nat.mul(rn, 2n), Nat.mul(9n, p), q, top), (A.le_of_eq(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(rn, 2n), q), Equal.sym(Nat, Nat.mul(Nat.mul(rn, 2n), q), Nat.mul(2n, Nat.mul(rn, q)), Zi.two_q(rn, q))), (A.le_of_eq(Nat.mul(Nat.mul(9n, p), q), Nat.mul(9n, Nat.mul(p, q)), A.mul_assoc(9n, p, q)), Unit{}))), {==})

def sold_q(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: So.Sells(Nat.mul(3n, Nat.mul(p, q)), Nat.mul(2n, Nat.mul(rn, q)), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(2160n, Nat.mul(p, q)))):
  R.le_mul_cancel(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(2160n, Nat.mul(p, q))), 1n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.Times{40n, T.V{3n}}, T.Times{1440n, T.Times{3n, T.V{4n}}}}}, T.Claim{T.Times{2n, T.V{5n}}, T.V{2n}}, T.Claim{T.Times{40n, T.V{3n}}, T.Times{40n, T.Times{3n, T.V{6n}}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}, T.Claim{T.Times{2n, T.Plus{T.Times{60n, T.V{6n}}, T.Times{2160n, T.V{4n}}}}, T.V{1n}}], [Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(2160n, Nat.mul(p, q))), 2n), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(p, q), Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q)], (h, (Zi.in_x(rn, ti, q), (A.mul_le_mul_l(40n, Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(3n, Nat.mul(Nat.mul(p, so), q)), Zi.in_k(so, p, q)), (A.le_of_eq(Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_comm(Nat.mul(Nat.mul(rn, ti), q), 2n)), (A.le_of_eq(Nat.mul(2n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(2160n, Nat.mul(p, q)))), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(2160n, Nat.mul(p, q))), 2n), A.mul_comm(2n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(2160n, Nat.mul(p, q))))), Unit{}))))), {==}))

def sold_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: So.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(2160n, p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(p, so)), A.mul_assoc(60n, p, so)) : T.Le(Nat.mul(rn, ti), Nat.add(_, Nat.mul(2160n, p)))
  R.le_mul_cancel(Nat.mul(rn, ti), Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(2160n, p)), gd, (%Zi.over_q(60n, 2160n, Nat.mul(p, so), p, 1n+gd) : T.Le(Nat.mul(Nat.mul(rn, ti), 1n+gd), _)
    sold_q(rn, ti, so, p, 1n+gd, h)))

def two_over(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: To.Sells(Nat.mul(3n, Nat.mul(p, q)), Nat.mul(2n, Nat.mul(rn, q)), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(3000n, Nat.mul(p, q)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{3000n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.Times{1n, T.V{4n}}, T.Times{1000n, T.Times{3n, T.V{2n}}}}}, T.Claim{T.Times{2n, T.V{5n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}], [Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.mul(Nat.mul(p, so), q), Nat.mul(p, q), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(Nat.mul(rn, ti), q)], (h, (Zi.in_x(rn, ti, q), (Zi.in_k(so, p, q), (A.le_of_eq(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_assoc(2n, Nat.mul(rn, ti), q)), Unit{})))), {==})

def toil_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: To.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(Nat.mul(40n, rn), ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, Nat.mul(3000n, p)))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(40n, rn), ti), Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))), Zi.forty(rn, ti)) : T.Le(_, Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, Nat.mul(3000n, p))))
  %Zi.sixty(p, so, Nat.mul(3000n, p)) : T.Le(Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))), _)
  A.mul_le_mul_l(20n, Nat.mul(2n, Nat.mul(rn, ti)), Nat.add(Nat.mul(3n, Nat.mul(p, so)), Nat.mul(3000n, p)), R.le_mul_cancel(Nat.mul(2n, Nat.mul(rn, ti)), Nat.add(Nat.mul(3n, Nat.mul(p, so)), Nat.mul(3000n, p)), gd, (%Zi.over_q(3n, 3000n, Nat.mul(p, so), p, 1n+gd) : T.Le(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), 1n+gd), _)
    two_over(rn, ti, so, p, 1n+gd, h))))

