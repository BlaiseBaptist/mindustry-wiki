import Base
import ./Arith.bend as A
import ./PulvSize.bend as Si
import ./PulvSold2.bend as So
import ./PulvToil2.bend as To
import ./Rate.bend as R
import ./Timing.bend as T

# From items a second to ticks of work: the sizes for two pulverizers.
# Written by explore/pulver/proof/pre.py from size2.src.

# rn / (1 + rp) sand a second is asked for, gn / (1 + gd) scrap a second is
# guaranteed. p is 1 + rp and q is 1 + gd. Each pulverizer is asked for half.

def fits_work(+rn: Nat, +p: Nat, +q: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(3n, p))) -> T.Le(Nat.mul(rn, q), Nat.mul(1n, Nat.mul(3n, Nat.mul(p, q)))):
  T.lin(T.Claim{T.V{0n}, T.Times{1n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{3n}, T.Times{3n, T.V{1n}}}], [Nat.mul(rn, q), Nat.mul(p, q), Nat.mul(Nat.mul(rn, 1n), q), Nat.mul(Nat.mul(3n, p), q)], (A.mul_le_mul_r(Nat.mul(rn, 1n), Nat.mul(3n, p), q, top), (A.le_of_eq(Nat.mul(rn, q), Nat.mul(Nat.mul(rn, 1n), q), Equal.cong(Nat, Nat, z => Nat.mul(z, q), rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn)))), (A.le_of_eq(Nat.mul(Nat.mul(3n, p), q), Nat.mul(3n, Nat.mul(p, q)), A.mul_assoc(3n, p, q)), Unit{}))), {==})

def fits_scrap(+rn: Nat, +gn: Nat, +p: Nat, +q: Nat, +en: T.Le(Nat.mul(Nat.mul(1n, rn), q), Nat.mul(gn, p))) -> T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(1n, Nat.mul(Nat.mul(2n, p), gn))):
  +h = {Si.fits_scrap(rn, gn, p, q, en) : T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(2n, p), gn))}
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{1n, T.V{1n}}}, [T.Claim{T.Times{2n, T.V{0n}}, T.V{1n}}], [Nat.mul(rn, q), Nat.mul(Nat.mul(2n, p), gn)], (h, Unit{}), {==})

def scrap_is(+p: Nat, +q: Nat) -> {Nat.mul(Nat.mul(2n, p), Nat.mul(60n, q)) == Nat.mul(40n, Nat.mul(3n, Nat.mul(p, q))) : Nat}:
  %A.one_mul(Nat.mul(3n, Nat.mul(p, q))) : {Nat.mul(Nat.mul(2n, p), Nat.mul(60n, q)) == Nat.mul(40n, _) : Nat}
  Si.scrap_is(p, q)

# ---- Out of the units ----


def in_x(+rn: Nat, +ti: Nat, +q: Nat) -> T.Le(Nat.mul(Nat.mul(rn, ti), q), Nat.mul(ti, Nat.mul(rn, q))):
  A.le_of_eq(Nat.mul(Nat.mul(rn, ti), q), Nat.mul(ti, Nat.mul(rn, q)),
    Equal.trans(Nat, Nat.mul(Nat.mul(rn, ti), q), Nat.mul(rn, Nat.mul(ti, q)), Nat.mul(ti, Nat.mul(rn, q)), A.mul_assoc(rn, ti, q), Si.turn(rn, ti, q)))

def sold_q(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: So.Sells(Nat.mul(3n, Nat.mul(p, q)), Nat.mul(rn, q), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(660n, Nat.mul(p, q)))):
  R.le_mul_cancel(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(660n, Nat.mul(p, q))), 1n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Times{2n, T.Plus{T.K{0n}, T.V{2n}}}, T.Plus{T.Times{40n, T.V{3n}}, T.Times{440n, T.Times{3n, T.V{4n}}}}}, T.Claim{T.V{5n}, T.V{2n}}, T.Claim{T.V{5n}, T.V{2n}}, T.Claim{T.Times{40n, T.V{3n}}, T.Times{40n, T.Times{3n, T.V{6n}}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}, T.Claim{T.Times{2n, T.Plus{T.Times{60n, T.V{6n}}, T.Times{660n, T.V{4n}}}}, T.V{1n}}], [Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(660n, Nat.mul(p, q))), 2n), Nat.mul(ti, Nat.mul(rn, q)), Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(p, q), Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q)], (h, (in_x(rn, ti, q), (in_x(rn, ti, q), (A.mul_le_mul_l(40n, Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(3n, Nat.mul(Nat.mul(p, so), q)), Si.in_k(so, p, q)), (A.le_of_eq(Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_comm(Nat.mul(Nat.mul(rn, ti), q), 2n)), (A.le_of_eq(Nat.mul(2n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(660n, Nat.mul(p, q)))), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(660n, Nat.mul(p, q))), 2n), A.mul_comm(2n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(660n, Nat.mul(p, q))))), Unit{})))))), {==}))

def sold_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: So.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(rn, 1n+gd), 0n, ti, so)) ->
    T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(660n, p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(p, so)), A.mul_assoc(60n, p, so)) : T.Le(Nat.mul(rn, ti), Nat.add(_, Nat.mul(660n, p)))
  R.le_mul_cancel(Nat.mul(rn, ti), Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(660n, p)), gd, (%Si.over_q(60n, 660n, Nat.mul(p, so), p, 1n+gd) : T.Le(Nat.mul(Nat.mul(rn, ti), 1n+gd), _)
    sold_q(rn, ti, so, p, 1n+gd, h)))

# 40 ticks of work for a sand: 20 times what 2 ticks are.
def two_over(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: To.Sells(Nat.mul(3n, Nat.mul(p, q)), Nat.mul(rn, q), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(480n, Nat.mul(p, q)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{480n, T.V{2n}}}}, [T.Claim{T.Times{2n, T.Plus{T.K{0n}, T.V{3n}}}, T.Plus{T.Times{1n, T.V{4n}}, T.Times{160n, T.Times{3n, T.V{2n}}}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.V{4n}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}], [Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.mul(Nat.mul(p, so), q), Nat.mul(p, q), Nat.mul(ti, Nat.mul(rn, q)), Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(Nat.mul(rn, ti), q)], (h, (in_x(rn, ti, q), (in_x(rn, ti, q), (Si.in_k(so, p, q), (A.le_of_eq(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_assoc(2n, Nat.mul(rn, ti), q)), Unit{}))))), {==})

def toil_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: To.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(rn, 1n+gd), 0n, ti, so)) ->
    T.Le(Nat.mul(Nat.mul(40n, rn), ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, Nat.mul(480n, p)))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(40n, rn), ti), Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))), Si.forty(rn, ti)) : T.Le(_, Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, Nat.mul(480n, p))))
  %Si.sixty(p, so, Nat.mul(480n, p)) : T.Le(Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))), _)
  A.mul_le_mul_l(20n, Nat.mul(2n, Nat.mul(rn, ti)), Nat.add(Nat.mul(3n, Nat.mul(p, so)), Nat.mul(480n, p)), R.le_mul_cancel(Nat.mul(2n, Nat.mul(rn, ti)), Nat.add(Nat.mul(3n, Nat.mul(p, so)), Nat.mul(480n, p)), gd, (%Si.over_q(3n, 480n, Nat.mul(p, so), p, 1n+gd) : T.Le(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), 1n+gd), _)
    two_over(rn, ti, so, p, 1n+gd, h))))
