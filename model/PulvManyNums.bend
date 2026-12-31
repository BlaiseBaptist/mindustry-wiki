import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyFour.bend as F
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySold.bend as So
import ./PulvManyState.bend as Fs
import ./PulvManySums.bend as S
import ./PulvManySync.bend as Sy
import ./PulvManyToil.bend as To
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# From items a second to ticks of work: the sizes for the 4x2 of PulvManyFour.
# Written by explore/pulver/many/proof/up.py and pre.py, after PulvSize of claude/bend2-pulver.

# ---- The sizes ----

# rn / (1 + rp) sand a second is asked for, gn / (1 + gd) scrap a second is
# guaranteed. p is 1 + rp and q is 1 + gd.

def turn(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  %A.mul_assoc(a, b, c) : {_ == Nat.mul(b, Nat.mul(a, c)) : Nat}
  %A.mul_comm(b, a) : {Nat.mul(_, c) == Nat.mul(b, Nat.mul(a, c)) : Nat}
  A.mul_assoc(b, a, c)

def two_q(+rn: Nat, +q: Nat) -> {Nat.mul(Nat.mul(rn, 2n), q) == Nat.mul(2n, Nat.mul(rn, q)) : Nat}:
  %A.mul_comm(2n, rn) : {Nat.mul(_, q) == Nat.mul(2n, Nat.mul(rn, q)) : Nat}
  A.mul_assoc(2n, rn, q)

def fits_work(+rn: Nat, +p: Nat, +q: Nat, +top: T.Le(Nat.mul(rn, 2n), Nat.mul(12n, p))) -> T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(4n, Nat.mul(3n, Nat.mul(p, q)))):
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{4n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Times{12n, T.V{1n}}}], [Nat.mul(rn, q), Nat.mul(p, q), Nat.mul(Nat.mul(rn, 2n), q), Nat.mul(Nat.mul(12n, p), q)], (A.mul_le_mul_r(Nat.mul(rn, 2n), Nat.mul(12n, p), q, top), (A.le_of_eq(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(rn, 2n), q), Equal.sym(Nat, Nat.mul(Nat.mul(rn, 2n), q), Nat.mul(2n, Nat.mul(rn, q)), two_q(rn, q))), (A.le_of_eq(Nat.mul(Nat.mul(12n, p), q), Nat.mul(12n, Nat.mul(p, q)), A.mul_assoc(12n, p, q)), Unit{}))), {==})

def fits_scrap(+rn: Nat, +gn: Nat, +p: Nat, +q: Nat, +en: T.Le(Nat.mul(Nat.mul(1n, rn), q), Nat.mul(gn, p))) -> T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(2n, p), gn)):
  +a = {A.le_of_eq(Nat.mul(1n, Nat.mul(rn, q)), Nat.mul(Nat.mul(1n, rn), q), Equal.sym(Nat, Nat.mul(Nat.mul(1n, rn), q), Nat.mul(1n, Nat.mul(rn, q)), A.mul_assoc(1n, rn, q))) : T.Le(Nat.mul(1n, Nat.mul(rn, q)), Nat.mul(Nat.mul(1n, rn), q))}
  +b = {A.le_of_eq(Nat.mul(gn, p), Nat.mul(p, gn), A.mul_comm(gn, p)) : T.Le(Nat.mul(gn, p), Nat.mul(p, gn))}
  +e = {A.le_of_eq(Nat.mul(2n, Nat.mul(p, gn)), Nat.mul(Nat.mul(2n, p), gn), Equal.sym(Nat, Nat.mul(Nat.mul(2n, p), gn), Nat.mul(2n, Nat.mul(p, gn)), A.mul_assoc(2n, p, gn))) : T.Le(Nat.mul(2n, Nat.mul(p, gn)), Nat.mul(Nat.mul(2n, p), gn))}
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{1n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{1n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.Times{2n, T.V{4n}}, T.V{1n}}], [Nat.mul(rn, q), Nat.mul(Nat.mul(2n, p), gn), Nat.mul(Nat.mul(1n, rn), q), Nat.mul(gn, p), Nat.mul(p, gn)], (en, (en, (a, (a, (b, (b, (e, Unit{}))))))), {==})

def scrap_is(+p: Nat, +q: Nat) -> {Nat.mul(Nat.mul(2n, p), Nat.mul(60n, q)) == Nat.mul(40n, Nat.mul(1n, Nat.mul(3n, Nat.mul(p, q)))) : Nat}:
  +w = {Nat.mul(p, q) : Nat}
  Equal.trans(Nat, Nat.mul(Nat.mul(2n, p), Nat.mul(60n, q)), Nat.mul(2n, Nat.mul(60n, w)), Nat.mul(40n, Nat.mul(1n, Nat.mul(3n, w))),
    Equal.trans(Nat, Nat.mul(Nat.mul(2n, p), Nat.mul(60n, q)), Nat.mul(2n, Nat.mul(p, Nat.mul(60n, q))), Nat.mul(2n, Nat.mul(60n, w)), A.mul_assoc(2n, p, Nat.mul(60n, q)),
      Equal.cong(Nat, Nat, z => Nat.mul(2n, z), Nat.mul(p, Nat.mul(60n, q)), Nat.mul(60n, w), turn(p, 60n, q))),
    A.le_antisym(Nat.mul(2n, Nat.mul(60n, w)), Nat.mul(40n, Nat.mul(1n, Nat.mul(3n, w))), T.lin(T.Claim{T.Times{2n, T.Times{60n, T.V{0n}}}, T.Times{40n, T.Times{1n, T.Times{3n, T.V{0n}}}}}, [], [w], Unit{}, {==}), T.lin(T.Claim{T.Times{40n, T.Times{1n, T.Times{3n, T.V{0n}}}}, T.Times{2n, T.Times{60n, T.V{0n}}}}, [], [w], Unit{}, {==})))

# ---- Out of the units ----


def deep(+a: Nat, +m: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(m, Nat.mul(b, c))) == Nat.mul(m, Nat.mul(Nat.mul(b, a), c)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(m, Nat.mul(b, c))), Nat.mul(m, Nat.mul(a, Nat.mul(b, c))), Nat.mul(m, Nat.mul(Nat.mul(b, a), c)), turn(a, m, Nat.mul(b, c)),
    Equal.cong(Nat, Nat, z => Nat.mul(m, z), Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(b, a), c),
      Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(b, Nat.mul(a, c)), Nat.mul(Nat.mul(b, a), c), turn(a, b, c),
        Equal.sym(Nat, Nat.mul(Nat.mul(b, a), c), Nat.mul(b, Nat.mul(a, c)), A.mul_assoc(b, a, c)))))

def in_x(+rn: Nat, +ti: Nat, +q: Nat) -> T.Le(Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q)))):
  A.le_of_eq(Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Equal.sym(Nat, Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), deep(ti, 2n, rn, q)))

def in_k(+so: Nat, +p: Nat, +q: Nat) -> T.Le(Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(3n, Nat.mul(Nat.mul(p, so), q))):
  A.le_of_eq(Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(3n, Nat.mul(Nat.mul(p, so), q)), deep(so, 3n, p, q))

# A sum over q is the sum of its parts over q.
def over_q(+a: Nat, +m: Nat, +z: Nat, +w: Nat, +q: Nat) -> {Nat.add(Nat.mul(a, Nat.mul(z, q)), Nat.mul(m, Nat.mul(w, q))) == Nat.mul(Nat.add(Nat.mul(a, z), Nat.mul(m, w)), q) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(a, z), Nat.mul(m, w)), q), Nat.add(Nat.mul(Nat.mul(a, z), q), Nat.mul(Nat.mul(m, w), q)), A.add_mul(Nat.mul(a, z), Nat.mul(m, w), q)) : {Nat.add(Nat.mul(a, Nat.mul(z, q)), Nat.mul(m, Nat.mul(w, q))) == _ : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, z), q), Nat.mul(a, Nat.mul(z, q)), A.mul_assoc(a, z, q)) : {Nat.add(Nat.mul(a, Nat.mul(z, q)), Nat.mul(m, Nat.mul(w, q))) == Nat.add(_, Nat.mul(Nat.mul(m, w), q)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(m, w), q), Nat.mul(m, Nat.mul(w, q)), A.mul_assoc(m, w, q)) : {Nat.add(Nat.mul(a, Nat.mul(z, q)), Nat.mul(m, Nat.mul(w, q))) == Nat.add(Nat.mul(a, Nat.mul(z, q)), _) : Nat}
  {==}

def sold_q(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: So.Sells(Nat.mul(3n, Nat.mul(p, q)), Nat.mul(2n, Nat.mul(rn, q)), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(3120n, Nat.mul(p, q)))):
  R.le_mul_cancel(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(3120n, Nat.mul(p, q))), 1n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.Times{40n, T.V{3n}}, T.Times{2080n, T.Times{3n, T.V{4n}}}}}, T.Claim{T.Times{2n, T.V{5n}}, T.V{2n}}, T.Claim{T.Times{40n, T.V{3n}}, T.Times{40n, T.Times{3n, T.V{6n}}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}, T.Claim{T.Times{2n, T.Plus{T.Times{60n, T.V{6n}}, T.Times{3120n, T.V{4n}}}}, T.V{1n}}], [Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(3120n, Nat.mul(p, q))), 2n), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(p, q), Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q)], (h, (in_x(rn, ti, q), (A.mul_le_mul_l(40n, Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(3n, Nat.mul(Nat.mul(p, so), q)), in_k(so, p, q)), (A.le_of_eq(Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 2n), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_comm(Nat.mul(Nat.mul(rn, ti), q), 2n)), (A.le_of_eq(Nat.mul(2n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(3120n, Nat.mul(p, q)))), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(3120n, Nat.mul(p, q))), 2n), A.mul_comm(2n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(3120n, Nat.mul(p, q))))), Unit{}))))), {==}))

def sold_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: So.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(3120n, p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(p, so)), A.mul_assoc(60n, p, so)) : T.Le(Nat.mul(rn, ti), Nat.add(_, Nat.mul(3120n, p)))
  R.le_mul_cancel(Nat.mul(rn, ti), Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(3120n, p)), gd, (%over_q(60n, 3120n, Nat.mul(p, so), p, 1n+gd) : T.Le(Nat.mul(Nat.mul(rn, ti), 1n+gd), _)
    sold_q(rn, ti, so, p, 1n+gd, h)))

# 40 ticks of work for a sand: 20 times what 2 ticks are.
def forty(+rn: Nat, +ti: Nat) -> {Nat.mul(Nat.mul(40n, rn), ti) == Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(40n, rn), ti), Nat.mul(40n, Nat.mul(rn, ti)), Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))), A.mul_assoc(40n, rn, ti), A.mul_assoc(20n, 2n, Nat.mul(rn, ti)))

def two_over(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: To.Sells(Nat.mul(3n, Nat.mul(p, q)), Nat.mul(2n, Nat.mul(rn, q)), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(4800n, Nat.mul(p, q)))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{4800n, T.V{2n}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.Times{1n, T.V{4n}}, T.Times{1600n, T.Times{3n, T.V{2n}}}}}, T.Claim{T.Times{2n, T.V{5n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{2n, T.V{5n}}}], [Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.mul(Nat.mul(p, so), q), Nat.mul(p, q), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(3n, Nat.mul(p, q))), Nat.mul(Nat.mul(rn, ti), q)], (h, (in_x(rn, ti, q), (in_k(so, p, q), (A.le_of_eq(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), q), Nat.mul(2n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_assoc(2n, Nat.mul(rn, ti), q)), Unit{})))), {==})

def sixty(+p: Nat, +so: Nat, +w: Nat) -> {Nat.mul(20n, Nat.add(Nat.mul(3n, Nat.mul(p, so)), w)) == Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, w)) : Nat}:
  +z = {Nat.mul(p, so) : Nat}
  %Equal.sym(Nat, Nat.mul(20n, Nat.add(Nat.mul(3n, z), w)), Nat.add(Nat.mul(20n, Nat.mul(3n, z)), Nat.mul(20n, w)), A.mul_add(20n, Nat.mul(3n, z), w)) : {_ == Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, w)) : Nat}
  %A.mul_assoc(20n, 3n, z) : {Nat.add(_, Nat.mul(20n, w)) == Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, w)) : Nat}
  %A.mul_assoc(60n, p, so) : {Nat.add(_, Nat.mul(20n, w)) == Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, w)) : Nat}
  {==}

def toil_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: To.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(Nat.mul(40n, rn), ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, Nat.mul(4800n, p)))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(40n, rn), ti), Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))), forty(rn, ti)) : T.Le(_, Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(20n, Nat.mul(4800n, p))))
  %sixty(p, so, Nat.mul(4800n, p)) : T.Le(Nat.mul(20n, Nat.mul(2n, Nat.mul(rn, ti))), _)
  A.mul_le_mul_l(20n, Nat.mul(2n, Nat.mul(rn, ti)), Nat.add(Nat.mul(3n, Nat.mul(p, so)), Nat.mul(4800n, p)), R.le_mul_cancel(Nat.mul(2n, Nat.mul(rn, ti)), Nat.add(Nat.mul(3n, Nat.mul(p, so)), Nat.mul(4800n, p)), gd, (%over_q(3n, 4800n, Nat.mul(p, so), p, 1n+gd) : T.Le(Nat.mul(Nat.mul(2n, Nat.mul(rn, ti)), 1n+gd), _)
    two_over(rn, ti, so, p, 1n+gd, h))))


# The same with the constant out of sight: it is too long to write out.
def Late(+rn: Nat, +p: Nat, +gd: Nat) -> Type:
  &c:Nat -> @+ti:Nat -> @+so:Nat -> @+h:To.Sells(Nat.mul(3n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so) -> T.Le(Nat.mul(Nat.mul(40n, rn), ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), c))

def late(+rn: Nat, +p: Nat, +gd: Nat) -> Late(rn, p, gd):
  (Nat.mul(20n, Nat.mul(4800n, p)), +ti => +so => +h => toil_plain(rn, ti, so, p, gd, h))
