import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./Machine.bend as M
import ./MultiClose.bend as Cl
import ./MultiCruRuns.bend as Ru
import ./MultiCruStart.bend as St
import ./MultiCruStock.bend as Sk
import ./MultiCruTick.bend as Tc
import ./MultiCruTurn.bend as Tn
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraPairExit.bend as Ex
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# From the sum over ticks to the official claim (GenUp.AnyUp) for the 3x4 with one
# crucible; the two tables come in as arguments. u is the unit all is counted in: a
# tick of the crucible is 4, a silicon 45, a sand 60, a coal 90, a pyratite 360.
# Written by explore/multi/gen_cru_close.py.

# ---- The numbers ----

def all_fit(+N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u))) -> Tc.All(N, Nat.mul(4n, u), Nat.mul(45n, u), Nat.mul(36n, Nat.mul(90n, u)), Nat.mul(44n, Nat.mul(85n, u))):
  (@lin{{ N <= 4*u ||| N <= 3*u :: h }}, (@lin{{ 15*N <= 45*u ||| N <= 3*u :: h }}, (@lin{{ 90*(4*u) <= 8*(45*u) ||| N <= 3*u :: h }}, (@lin{{ 8*(45*u) <= 90*(4*u) ||| N <= 3*u :: h }}, (@lin{{ 44*(85*u) <= 23*(45*u) + 36*(90*u) ||| N <= 3*u :: h }}, (@lin{{ 30*(45*u) + (39*N + 90*(4*u)) <= 44*(85*u) + 4*u ||| N <= 3*u :: h }}, @lin{{ 36*(90*u) + (39*N + 90*(4*u)) <= 44*(85*u) + 4*u ||| N <= 3*u :: h }}))))))

def per_0(+N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u))) -> Tc.Per(N, Nat.mul(4n, u), Nat.mul(60n, u), Nat.mul(35n, Nat.mul(60n, u)), Nat.mul(36n, Nat.mul(90n, u)), 6n, 5n):
  (@lin{{ N <= 60*u ||| N <= 3*u :: h }}, (@lin{{ 10*N <= 60*u ||| N <= 3*u :: h }}, (@lin{{ 15*N <= 5*(60*u) ||| N <= 3*u :: h }}, (@lin{{ 36*(90*u) + (N + 15*N) <= 35*(60*u) + 35*(60*u) ||| N <= 3*u :: h }}, (@lin{{ 6*(60*u) <= 90*(4*u) ||| N <= 3*u :: h }}, @lin{{ 5*(60*u) + (8*(60*u) + (90*(4*u) + 35*(60*u))) <= 36*(90*u) ||| N <= 3*u :: h }})))))

def per_1(+N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u))) -> Tc.Per(N, Nat.mul(4n, u), Nat.mul(90n, u), Nat.mul(20n, Nat.mul(90n, u)), Nat.mul(36n, Nat.mul(90n, u)), 4n, 3n):
  (@lin{{ N <= 90*u ||| N <= 3*u :: h }}, (@lin{{ 10*N <= 90*u ||| N <= 3*u :: h }}, (@lin{{ 15*N <= 5*(90*u) ||| N <= 3*u :: h }}, (@lin{{ 36*(90*u) + (N + 15*N) <= 35*(90*u) + 20*(90*u) ||| N <= 3*u :: h }}, (@lin{{ 4*(90*u) <= 90*(4*u) ||| N <= 3*u :: h }}, @lin{{ 3*(90*u) + (8*(90*u) + (90*(4*u) + 20*(90*u))) <= 36*(90*u) ||| N <= 3*u :: h }})))))

def per_2(+N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u))) -> Tc.Per(N, Nat.mul(4n, u), Nat.mul(360n, u), Nat.mul(0n, u), Nat.mul(36n, Nat.mul(90n, u)), 1n, 0n):
  (@lin{{ N <= 360*u ||| N <= 3*u :: h }}, (@lin{{ 10*N <= 360*u ||| N <= 3*u :: h }}, (@lin{{ 15*N <= 5*(360*u) ||| N <= 3*u :: h }}, (@lin{{ 36*(90*u) + (N + 15*N) <= 35*(360*u) + 0*u ||| N <= 3*u :: h }}, (@lin{{ 1*(360*u) <= 90*(4*u) ||| N <= 3*u :: h }}, @lin{{ 0*(360*u) + (8*(360*u) + (90*(4*u) + 0*u)) <= 36*(90*u) ||| N <= 3*u :: h }})))))

def by_60(+c: Nat, +y: Nat, +x: Nat, +h: T.Le(Nat.mul(45n, y), Nat.mul(c, x))) -> T.Le(Nat.mul(45n, Nat.mul(60n, y)), Nat.mul(c, Nat.mul(60n, x))):
  %R.mul_left(60n, 45n, y) : T.Le(_, Nat.mul(c, Nat.mul(60n, x)))
  %R.mul_left(60n, c, x) : T.Le(Nat.mul(60n, Nat.mul(45n, y)), _)
  A.mul_le_mul_l(60n, Nat.mul(45n, y), Nat.mul(c, x), h)

# (k a) (m y) = k (m (a y)) is Cl.pull, e (k (m x)) = k (m (e x)) Cl.push.

# 6 of item 0 go into eight silicon: what is guaranteed is enough.
def enough_0(+a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(6n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)))) -> T.Le(Nat.mul(Nat.mul(45n, a), 1n+Cl.sixty(d)), Nat.mul(e, Nat.mul(60n, 1n+Cl.sixty(p)))):
  %Equal.sym(Nat, 1n+Cl.sixty(d), Nat.mul(60n, 1n+d), Cl.sixty_is(d)) : T.Le(Nat.mul(Nat.mul(45n, a), _), Nat.mul(e, Nat.mul(60n, 1n+Cl.sixty(p))))
  %Equal.sym(Nat, 1n+Cl.sixty(p), Nat.mul(60n, 1n+p), Cl.sixty_is(p)) : T.Le(Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(60n, _)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), Cl.pull(45n, a, 60n, 1n+d)) : T.Le(_, Nat.mul(e, Nat.mul(60n, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul(60n, Nat.mul(60n, 1n+p))), Nat.mul(60n, Nat.mul(60n, Nat.mul(e, 1n+p))), Cl.push(e, 60n, 60n, 1n+p)) : T.Le(Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), _)
  +l = {(%A.mul_assoc(6n, a, 1n+d) : T.Le(_, Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))); h) : T.Le(Nat.mul(6n, Nat.mul(a, 1n+d)), Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)))}
  +k = {A.mul_le_mul_l(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p), Nat.mul(8n, 1n+p), @lin{{ 2 + ((p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + 0))))))))))))) + p) <= 8*(1+p) }}) : T.Le(Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)), Nat.mul(e, Nat.mul(8n, 1n+p)))}
  +n = {A.le_of_eq(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)), R.mul_left(e, 8n, 1n+p)) : T.Le(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)))}
  +z = {Cl.cancel(3n, Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul(60n, Nat.mul(e, 1n+p)), @lin{{ 4*(45*y) <= 4*(60*x) ||| 6*y <= w :: l ||| w <= v :: k ||| v <= 8*x :: n ||| y := Nat.mul(a, 1n+d) ||| x := Nat.mul(e, 1n+p) ||| w := Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)) ||| v := Nat.mul(e, Nat.mul(8n, 1n+p)) }}, A.lt_or_ge(Nat.mul(60n, Nat.mul(e, 1n+p)), Nat.mul(45n, Nat.mul(a, 1n+d)))) : T.Le(Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul(60n, Nat.mul(e, 1n+p)))}
  by_60(60n, Nat.mul(a, 1n+d), Nat.mul(e, 1n+p), z)

# 4 of item 1 go into eight silicon: what is guaranteed is enough.
def enough_1(+a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)))) -> T.Le(Nat.mul(Nat.mul(45n, a), 1n+Cl.sixty(d)), Nat.mul(e, Nat.mul(90n, 1n+Cl.sixty(p)))):
  %Equal.sym(Nat, 1n+Cl.sixty(d), Nat.mul(60n, 1n+d), Cl.sixty_is(d)) : T.Le(Nat.mul(Nat.mul(45n, a), _), Nat.mul(e, Nat.mul(90n, 1n+Cl.sixty(p))))
  %Equal.sym(Nat, 1n+Cl.sixty(p), Nat.mul(60n, 1n+p), Cl.sixty_is(p)) : T.Le(Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(90n, _)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), Cl.pull(45n, a, 60n, 1n+d)) : T.Le(_, Nat.mul(e, Nat.mul(90n, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul(90n, Nat.mul(60n, 1n+p))), Nat.mul(90n, Nat.mul(60n, Nat.mul(e, 1n+p))), Cl.push(e, 90n, 60n, 1n+p)) : T.Le(Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), _)
  +l = {(%A.mul_assoc(4n, a, 1n+d) : T.Le(_, Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))); h) : T.Le(Nat.mul(4n, Nat.mul(a, 1n+d)), Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)))}
  +k = {A.mul_le_mul_l(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p), Nat.mul(8n, 1n+p), @lin{{ 2 + ((p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + 0))))))))))))) + p) <= 8*(1+p) }}) : T.Le(Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)), Nat.mul(e, Nat.mul(8n, 1n+p)))}
  +n = {A.le_of_eq(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)), R.mul_left(e, 8n, 1n+p)) : T.Le(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)))}
  +z = {Cl.cancel(3n, Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul(90n, Nat.mul(e, 1n+p)), @lin{{ 4*(45*y) <= 4*(90*x) ||| 4*y <= w :: l ||| w <= v :: k ||| v <= 8*x :: n ||| y := Nat.mul(a, 1n+d) ||| x := Nat.mul(e, 1n+p) ||| w := Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)) ||| v := Nat.mul(e, Nat.mul(8n, 1n+p)) }}, A.lt_or_ge(Nat.mul(90n, Nat.mul(e, 1n+p)), Nat.mul(45n, Nat.mul(a, 1n+d)))) : T.Le(Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul(90n, Nat.mul(e, 1n+p)))}
  by_60(90n, Nat.mul(a, 1n+d), Nat.mul(e, 1n+p), z)

# 1 of item 2 go into eight silicon: what is guaranteed is enough.
def enough_2(+a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)))) -> T.Le(Nat.mul(Nat.mul(45n, a), 1n+Cl.sixty(d)), Nat.mul(e, Nat.mul(360n, 1n+Cl.sixty(p)))):
  %Equal.sym(Nat, 1n+Cl.sixty(d), Nat.mul(60n, 1n+d), Cl.sixty_is(d)) : T.Le(Nat.mul(Nat.mul(45n, a), _), Nat.mul(e, Nat.mul(360n, 1n+Cl.sixty(p))))
  %Equal.sym(Nat, 1n+Cl.sixty(p), Nat.mul(60n, 1n+p), Cl.sixty_is(p)) : T.Le(Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(360n, _)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), Cl.pull(45n, a, 60n, 1n+d)) : T.Le(_, Nat.mul(e, Nat.mul(360n, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul(360n, Nat.mul(60n, 1n+p))), Nat.mul(360n, Nat.mul(60n, Nat.mul(e, 1n+p))), Cl.push(e, 360n, 60n, 1n+p)) : T.Le(Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), _)
  +l = {(%A.mul_assoc(1n, a, 1n+d) : T.Le(_, Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))); h) : T.Le(Nat.mul(1n, Nat.mul(a, 1n+d)), Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)))}
  +k = {A.mul_le_mul_l(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p), Nat.mul(8n, 1n+p), @lin{{ 2 + ((p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + 0))))))))))))) + p) <= 8*(1+p) }}) : T.Le(Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)), Nat.mul(e, Nat.mul(8n, 1n+p)))}
  +n = {A.le_of_eq(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)), R.mul_left(e, 8n, 1n+p)) : T.Le(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)))}
  +z = {Cl.cancel(3n, Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul(360n, Nat.mul(e, 1n+p)), @lin{{ 4*(45*y) <= 4*(360*x) ||| 1*y <= w :: l ||| w <= v :: k ||| v <= 8*x :: n ||| y := Nat.mul(a, 1n+d) ||| x := Nat.mul(e, 1n+p) ||| w := Nat.mul(e, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)) ||| v := Nat.mul(e, Nat.mul(8n, 1n+p)) }}, A.lt_or_ge(Nat.mul(360n, Nat.mul(e, 1n+p)), Nat.mul(45n, Nat.mul(a, 1n+d)))) : T.Le(Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul(360n, Nat.mul(e, 1n+p)))}
  by_60(360n, Nat.mul(a, 1n+d), Nat.mul(e, 1n+p), z)

# c (X (U W)) = U (c (X W)): the unit has the last field of every feed's rate in it.
def rate_in(+c: Nat, +X: Nat, +V: Nat, +W: Nat) -> {Nat.mul(c, Nat.mul(X, Nat.mul(V, W))) == Nat.mul(V, Nat.mul(c, Nat.mul(X, W))) : Nat}:
  Equal.trans(Nat, Nat.mul(c, Nat.mul(X, Nat.mul(V, W))), Nat.mul(c, Nat.mul(V, Nat.mul(X, W))), Nat.mul(V, Nat.mul(c, Nat.mul(X, W))),
    Equal.cong(Nat, Nat, z => Nat.mul(c, z), Nat.mul(X, Nat.mul(V, W)), Nat.mul(V, Nat.mul(X, W)), R.mul_left(X, V, W)), R.mul_left(c, V, Nat.mul(X, W)))

def feed_in(+k: Nat, +c: Nat, +X: Nat, +V: Nat, +W: Nat, +e: Nat, +h: T.Le(Nat.mul(k, V), Nat.mul(e, Nat.mul(c, X)))) -> T.Le(Nat.mul(k, Nat.mul(V, W)), Nat.mul(e, Nat.mul(c, Nat.mul(X, W)))):
  +m = {A.mul_le_mul_r(Nat.mul(k, V), Nat.mul(e, Nat.mul(c, X)), W, h) : T.Le(Nat.mul(Nat.mul(k, V), W), Nat.mul(Nat.mul(e, Nat.mul(c, X)), W))}
  +l = {(%A.mul_assoc(k, V, W) : T.Le(_, Nat.mul(Nat.mul(e, Nat.mul(c, X)), W)); m) : T.Le(Nat.mul(k, Nat.mul(V, W)), Nat.mul(Nat.mul(e, Nat.mul(c, X)), W))}
  %A.mul_assoc(c, X, W) : T.Le(Nat.mul(k, Nat.mul(V, W)), Nat.mul(e, _))
  %A.mul_assoc(e, Nat.mul(c, X), W) : T.Le(Nat.mul(k, Nat.mul(V, W)), _)
  l

def fits(+a: Nat, +X: Nat, +dd: Nat, +W: Nat, +Q: Nat, +c: Nat, +e: Nat, +eq: {Q == Nat.mul(1n+dd, W) : Nat}, +h: T.Le(Nat.mul(Nat.mul(45n, a), 1n+dd), Nat.mul(e, Nat.mul(c, X)))) -> Tc.Fits(Nat.mul(Nat.mul(45n, a), Q), Nat.mul(c, Nat.mul(X, Q)), Nat.mul(c, Nat.mul(X, W)), e, dd):
  %Equal.sym(Nat, Q, Nat.mul(1n+dd, W), eq) : Tc.Fits(Nat.mul(Nat.mul(45n, a), _), Nat.mul(c, Nat.mul(X, _)), Nat.mul(c, Nat.mul(X, W)), e, dd)
  +r = {rate_in(c, X, 1n+dd, W) : {Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))) == Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))) : Nat}}
  (A.le_of_eq(Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))), Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))), r),
    (A.le_of_eq(Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))), Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))), Equal.sym(Nat, Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))), Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))), r)), feed_in(Nat.mul(45n, a), c, X, 1n+dd, W, e, h)))

# At most 4 a second keeps the crucible busy at most three quarters of the time.
def slack(+a: Nat, +X: Nat, +Q: Nat, +le: T.Le(Nat.mul(15n, a), X)) -> T.Le(Nat.mul(Nat.mul(45n, a), Q), Nat.mul(3n, Nat.mul(X, Q))):
  +m = {A.mul_le_mul_r(Nat.mul(45n, a), Nat.mul(3n, X), Q, @lin{{ 45*a <= 3*X ||| 15*a <= X :: le }}) : T.Le(Nat.mul(Nat.mul(45n, a), Q), Nat.mul(Nat.mul(3n, X), Q))}
  %A.mul_assoc(3n, X, Q) : T.Le(Nat.mul(Nat.mul(45n, a), Q), _)
  m

# ---- The start ----

def quiet(+tm: M.Timing, +codes: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u)), +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat) ->
    Tc.Quiet(St.fresh(), tm, True{}, codes, 0n, rs, ro, N, Nat.mul(4n, u), Nat.mul(45n, u), Nat.mul(60n, u), Nat.mul(90n, u), Nat.mul(360n, u), Nat.mul(35n, Nat.mul(60n, u)), Nat.mul(20n, Nat.mul(90n, u)), Nat.mul(0n, u), Nat.mul(36n, Nat.mul(90n, u)), Nat.mul(44n, Nat.mul(85n, u)), ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, 4n, 0n, 0n, 0n):
  (Cl.quiet_belt(rs, N, Nat.mul(60n, u), Nat.mul(35n, Nat.mul(60n, u)), ew0, Nat.mul(90n, Nat.mul(4n, u)), iI, jI), (Cl.quiet_belt(rs, N, Nat.mul(90n, u), Nat.mul(20n, Nat.mul(90n, u)), ew1, Nat.mul(90n, Nat.mul(4n, u)), iI, jI), (Cl.quiet_belt(rs, N, Nat.mul(360n, u), Nat.mul(0n, u), ew2, Nat.mul(90n, Nat.mul(4n, u)), iI, jI), (((Ta.Ix{0n, 0n}, (iO, (%Equal.sym(Nat, Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO) : T.Le(_, 4n); {==}))), ({==}, {==})), ({==}, ((Ck.wound_start(tm), {==}), (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))), (A.zero_le(Nat.mul(36n, Nat.mul(90n, u))), (@lin{{ (0 + N) + ((0 + 4*N) + 90*(4*u)) <= 44*(85*u) + 90*(4*u) ||| N <= 3*u :: h }}, (A.zero_le(Nat.mul(5n, Nat.mul(60n, u))), (A.zero_le(Nat.mul(5n, Nat.mul(90n, u))), A.zero_le(Nat.mul(5n, Nat.mul(360n, u))))))))))))))

# Fair can be used once only, so the counts are read off it by cases.
def settle3(a: Bool, b: Bool, c: Bool, +gs0: R.Rate, +gs1: R.Rate, +gs2: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State, +e0: {S.settles(L.seen(w, 0n, m, s), gs0, 0n) == a : Bool}, +e1: {S.settles(L.seen(w, 1n, m, s), gs1, 0n) == b : Bool}, +e2: {S.settles(L.seen(w, 2n, m, s), gs2, 0n) == c : Bool}, fair: L.Fair([gs0, gs1, gs2], w, m, s)) -> M.Both(M.Yes(a), M.Both(M.Yes(b), M.Yes(c))):
  match a b c:
    case False{} b c:
      Empty.absurd(M.Both(M.Yes(False{}), M.Both(M.Yes(b), M.Yes(c))), S.broke_never(gs0, L.seen(w, 0n, m, s), e0, fair(0n)))
    case True{} False{} c:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(False{}), M.Yes(c))), S.broke_never(gs1, L.seen(w, 1n, m, s), e1, fair(1n)))
    case True{} True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(True{}), M.Yes(False{}))), S.broke_never(gs2, L.seen(w, 2n, m, s), e2, fair(2n)))
    case True{} True{} True{}:
      ({==}, ({==}, {==}))

@def GA = L.gained(~G.report, w, Ru.plant(tm, True{}, codes, 0n, r0, r1, r2), Tc.state_of(St.fresh(), 0n, False{}))
@def YY = +y0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(tm, True{}, codes, 0n, r0, r1, r2), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e0, dd0}, 0n)), +y1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(tm, True{}, codes, 0n, r0, r1, r2), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e1, dd1}, 0n)), +y2: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(tm, True{}, codes, 0n, r0, r1, r2), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e2, dd2}, 0n))
def all_sold(+w: +List<S.Haul>, +tm: M.Timing, +codes: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u)), +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +ew0: Nat, +e0: Nat, +dd0: Nat, +fi0: Tc.Fits(N, Nat.mul(60n, u), ew0, e0, dd0), +ew1: Nat, +e1: Nat, +dd1: Nat, +fi1: Tc.Fits(N, Nat.mul(90n, u), ew1, e1, dd1), +ew2: Nat, +e2: Nat, +dd2: Nat, +fi2: Tc.Fits(N, Nat.mul(360n, u), ew2, e2, dd2), @YY) ->
    T.Le(Nat.add(Nat.mul(N, S.ticks(w)), Nat.mul(0n, Nat.mul(45n, u))), Nat.add(Nat.mul(Nat.mul(45n, u), @GA), Nat.add(Nat.mul(90n, Nat.mul(4n, u)), Nat.add(Nat.mul(36n, Nat.mul(90n, u)), Nat.add(Nat.add(Nat.mul(44n, Nat.mul(85n, u)), Nat.mul(90n, Nat.mul(4n, u))), Nat.mul(3n, Nat.mul(45n, u))))))):
  Ru.sells(w, tm, True{}, codes, 0n, rs, ro, N, Nat.mul(4n, u), Nat.mul(45n, u), Nat.mul(60n, u), Nat.mul(90n, u), Nat.mul(360n, u), Nat.mul(35n, Nat.mul(60n, u)), Nat.mul(20n, Nat.mul(90n, u)), Nat.mul(0n, u), Nat.mul(36n, Nat.mul(90n, u)), Nat.mul(44n, Nat.mul(85n, u)), ew0, e0, dd0, ew1, e1, dd1, ew2, e2, dd2, okI, okN, iI, jI, okO, iO, jO, up, all_fit(N, u, h), per_0(N, u, h), per_1(N, u, h), per_2(N, u, h), fi0, fi1, fi2,
    r0, r1, r2, 0n, 0n, 0n, St.fresh(), 0n, False{}, @lin{{ 0 + N <= 36*(90*u) ||| N <= 3*u :: h }}, y0, y1, y2, quiet(tm, codes, rs, ro, okI, okN, iI, jI, okO, iO, jO, up, N, u, h, ew0, e0, dd0, ew1, e1, dd1, ew2, e2, dd2))

# ---- The claim ----

def big_in(+X: Nat, +Q: Nat) -> {Nat.mul(75n, Nat.mul(105n, Nat.mul(X, Q))) == Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))) : Nat}:
  %Equal.sym(Nat, Nat.mul(X, Q), Nat.mul(Q, X), A.mul_comm(X, Q)) : {Nat.mul(75n, Nat.mul(105n, _)) == Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))) : Nat}
  Equal.sym(Nat, Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))), Nat.mul(75n, Nat.mul(105n, Nat.mul(Q, X))), Cl.push(Q, 75n, 105n, X))

# Q and 45 are taken out of what the sum says.
def end_sold(+a: Nat, +X: Nat, +Q: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, Q), +h: T.Le(Nat.add(Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Nat.mul(0n, Nat.mul(45n, Nat.mul(X, Q)))), Nat.add(Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g), Nat.add(Nat.mul(90n, Nat.mul(4n, Nat.mul(X, Q))), Nat.add(Nat.mul(36n, Nat.mul(90n, Nat.mul(X, Q))), Nat.add(Nat.add(Nat.mul(44n, Nat.mul(85n, Nat.mul(X, Q))), Nat.mul(90n, Nat.mul(4n, Nat.mul(X, Q)))), Nat.mul(3n, Nat.mul(45n, Nat.mul(X, Q))))))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(175n, X))):
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Nat.mul(Nat.mul(45n, Nat.mul(a, Q)), t), Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(45n, a), Q), Nat.mul(45n, Nat.mul(a, Q)), A.mul_assoc(45n, a, Q)), Cl.out_of(45n, a, Q, t)) : {Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t) == Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))) : Nat}}
  +k1 = {A.le_of_eq(Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), l1)) : T.Le(Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t))}
  +k2 = {A.le_of_eq(Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g), Nat.mul(Q, Nat.mul(45n, Nat.mul(X, g))), Cl.out_of(45n, X, Q, g)) : T.Le(Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g), Nat.mul(Q, Nat.mul(45n, Nat.mul(X, g))))}
  +k3 = {A.le_of_eq(Nat.mul(75n, Nat.mul(105n, Nat.mul(X, Q))), Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))), big_in(X, Q)) : T.Le(Nat.mul(75n, Nat.mul(105n, Nat.mul(X, Q))), Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))))}
  +h3 = {Cl.cancel_by(Q, Nat.mul(45n, Nat.mul(a, t)), Nat.add(Nat.mul(45n, Nat.mul(X, g)), Nat.mul(75n, Nat.mul(105n, X))), pos, Cl.sum_out(Q, Nat.mul(45n, Nat.mul(X, g)), Nat.mul(75n, Nat.mul(105n, X)), Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))),
    @lin{{ l <= m + k ||| n + 0 <= v + (90*(4*xu) + (36*(90*xu) + ((44*(85*xu) + 90*(4*xu)) + 3*(45*xu)))) :: h ||| l <= n :: k1 ||| v <= m :: k2 ||| 75*(105*xu) <= k :: k3 ||| l := Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))) ||| m := Nat.mul(Q, Nat.mul(45n, Nat.mul(X, g))) ||| k := Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))) ||| xu := Nat.mul(X, Q) ||| n := Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t) ||| v := Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g) }})) : T.Le(Nat.mul(45n, Nat.mul(a, t)), Nat.add(Nat.mul(45n, Nat.mul(X, g)), Nat.mul(75n, Nat.mul(105n, X))))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(175n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(175n, X)), Cl.cancel(44n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(175n, X)), @lin{{ 45*z <= 45*(y + 175*X) ||| 45*z <= 45*y + 75*(105*X) :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(175n, X)), Nat.mul(a, t))))

def q_one(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  R.mul_left(a, b, c)

def q_two(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(c, Nat.mul(a, b)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(c, Nat.mul(a, b)), Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)), A.mul_comm(Nat.mul(a, b), c))

@def U0 = 1n+Cl.sixty(d0)
@def U1 = 1n+Cl.sixty(d1)
@def U2 = 1n+Cl.sixty(d2)
@def X = 1n+Cl.sixty(p)
@def Q = Nat.mul(@U0, Nat.mul(@U1, @U2))
@def YS = +y0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(tm, True{}, codes, 0n, r0, r1, r2), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n)), +y1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(tm, True{}, codes, 0n, r0, r1, r2), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n)), +y2: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(tm, True{}, codes, 0n, r0, r1, r2), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e2, Cl.sixty(d2)}, 0n))
def pos3(+a: Nat, +b: Nat, +c: Nat) -> T.Le(1n, Nat.mul(1n+a, Nat.mul(1n+b, 1n+c))):
  A.mul_le_mul(1n, 1n+a, 1n, Nat.mul(1n+b, 1n+c), A.zero_le(a), A.mul_le_mul(1n, 1n+b, 1n, 1n+c, A.zero_le(b), A.zero_le(c)))

def sold_at(+w: +List<S.Haul>, +tm: M.Timing, +codes: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(6n, a), 1n+d0), Nat.mul(e0, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n}), @YS) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(@X, Nat.mul(1n, @GA)), Nat.mul(175n, @X))):
  end_sold(a, @X, @Q, S.ticks(w), @GA, pos3(Cl.sixty(d0), Cl.sixty(d1), Cl.sixty(d2)),
    all_sold(w, tm, codes, rs, ro, okI, okN, iI, jI, okO, iO, jO, up, Nat.mul(Nat.mul(45n, a), @Q), Nat.mul(@X, @Q), slack(a, @X, @Q, Cl.slack(a, p, le)), r0, r1, r2,
      Nat.mul(60n, Nat.mul(@X, Nat.mul(@U1, @U2))), e0, Cl.sixty(d0), fits(a, @X, Cl.sixty(d0), Nat.mul(@U1, @U2), @Q, 60n, e0, {==}, enough_0(a, p, e0, d0, h0)),
      Nat.mul(90n, Nat.mul(@X, Nat.mul(@U0, @U2))), e1, Cl.sixty(d1), fits(a, @X, Cl.sixty(d1), Nat.mul(@U0, @U2), @Q, 90n, e1, q_one(@U0, @U1, @U2), enough_1(a, p, e1, d1, h1)),
      Nat.mul(360n, Nat.mul(@X, Nat.mul(@U0, @U1))), e2, Cl.sixty(d2), fits(a, @X, Cl.sixty(d2), Nat.mul(@U0, @U1), @Q, 360n, e2, q_two(@U0, @U1, @U2), enough_2(a, p, e2, d2, h2)),
      y0, y1, y2))

def sold_by(+w: +List<S.Haul>, +tm: M.Timing, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +l: B.Luck, +x0: Nat, +b0: Nat, +x1: Nat, +b1: Nat, +x2: Nat, +b2: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(6n, a), 1n+d0), Nat.mul(e0, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n}), ys: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 1n, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n)), M.Yes(S.settles(L.seen(w, 2n, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e2, Cl.sixty(d2)}, 0n))))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(@X, Nat.mul(1n, L.gained(~G.report, w, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})))), Nat.mul(175n, @X))):
  (y0, r) = ys
  (y1, y2) = r
  sold_at(w, tm, St.codes_of(l), rs, ro, okI, okN, iI, jI, okO, iO, jO, up, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2}), a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le, y0, y1, y2)

def sales(+tm: M.Timing, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +l: B.Luck, +x0: Nat, +b0: Nat, +x1: Nat, +b1: Nat, +x2: Nat, +b2: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(6n, a), 1n+d0), Nat.mul(e0, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) ->
    L.sure_from(~G.report, R.Rate{a, Cl.sixty(p)}, 1n, [R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}, R.Rate{e2, Cl.sixty(d2)}], G.Live{Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(175n, @X), +w => fair => sold_by(w, tm, rs, ro, okI, okN, iI, jI, okO, iO, jO, up, l, x0, b0, x1, b1, x2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le,
    settle3(S.settles(L.seen(w, 0n, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e0, Cl.sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e1, Cl.sixty(d1)}, 0n), S.settles(L.seen(w, 2n, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})), R.Rate{e2, Cl.sixty(d2)}, 0n), R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}, R.Rate{e2, Cl.sixty(d2)}, w, Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{}), {==}, {==}, {==}, fair)))

# THE PRINT: 12 tiles, cost 311.
def chosen() -> U.Print:
  U.Print{12n, 311n, St.p3x4(R.Rate{6n, 0n}, R.Rate{4n, 0n}, R.Rate{1n, 0n})}

def Fits(+cs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), cs, Rs.crucible_silicon(), r, G.tiles_of(U.base_of(chosen())))

def Held(+cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.crucible_silicon(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.crucible_silicon(), chosen(), cs, M.Nominal{}, l), U.begin(Rs.crucible_silicon(), chosen(), cs, M.Float{}, l))

def begins(+tm: M.Timing, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +l: B.Luck, +x0: Nat, +b0: Nat, +x1: Nat, +b1: Nat, +x2: Nat, +b2: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(6n, a), 1n+d0), Nat.mul(e0, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p))), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) ->
    L.sure_from(~G.report, R.Rate{a, Cl.sixty(p)}, 1n, [R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}, R.Rate{e2, Cl.sixty(d2)}], G.init(G.Job{Rs.crucible_silicon(), St.p3x4(R.Rate{x0, b0}, R.Rate{x1, b1}, R.Rate{x2, b2}), tm, l})):
  %Equal.sym(G.Live, G.init(G.Job{Rs.crucible_silicon(), St.p3x4(R.Rate{x0, b0}, R.Rate{x1, b1}, R.Rate{x2, b2}), tm, l}), G.Live{Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{x0, b0}), R.per_tick(R.Rate{x1, b1}), R.per_tick(R.Rate{x2, b2})), Tc.state_of(St.fresh(), 0n, False{})}, St.begin_eq(tm, l, x0, b0, x1, b1, x2, b2)) : L.sure_from(~G.report, R.Rate{a, Cl.sixty(p)}, 1n, [R.Rate{e0, Cl.sixty(d0)}, R.Rate{e1, Cl.sixty(d1)}, R.Rate{e2, Cl.sixty(d2)}], _)
  sales(tm, rs, ro, okI, okN, iI, jI, okO, iO, jO, up, l, x0, b0, x1, b1, x2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le)

def held3(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), r: R.Rate, x0: R.Rate, x1: R.Rate, x2: R.Rate, y0: R.Rate, y1: R.Rate, y2: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), g: Fits([y0, y1, y2], r)) -> Held([x0, x1, x2], [y0, y1, y2], r, l):
  match r x0 x1 x2 y0 y1 y2:
    case R.Rate{+a, +p} R.Rate{+x0, +b0} R.Rate{+x1, +b1} R.Rate{+x2, +b2} R.Rate{+e0, +d0} R.Rate{+e1, +d1} R.Rate{+e2, +d2}:
      (g1, g2) = g
      (+h0, k0) = g1
      (g3, g4) = g2
      (+h1, k1) = g3
      (g5, g6) = g4
      (+h2, k2) = g5
      (begins(M.Nominal{}, rs, ro, okI, okN, iI, jI, okO, iO, jO, up, l, x0, b0, x1, b1, x2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le), begins(M.Float{}, rs, ro, okI, okN, iI, jI, okO, iO, jO, up, l, x0, b0, x1, b1, x2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le))

def held.gs(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +x0: R.Rate, +x1: R.Rate, +x2: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), g: Fits(gs, r)) -> Held([x0, x1, x2], gs, r, l):
  match gs:
    case Nil{}:
      Cl.no_way(Held([x0, x1, x2], Nil{}, r, l), g)
    case Con{+y0, Nil{}}:
      (g1, g2) = g
      Cl.no_way(Held([x0, x1, x2], [y0], r, l), g2)
    case Con{+y0, Con{+y1, Nil{}}}:
      (g1, g2) = g
      (g3, g4) = g2
      Cl.no_way(Held([x0, x1, x2], [y0, y1], r, l), g4)
    case Con{+y0, Con{+y1, Con{+y2, Con{+z, +more}}}}:
      (g1, g2) = g
      (g3, g4) = g2
      (g5, g6) = g4
      Cl.no_way(Held([x0, x1, x2], Con{y0, Con{y1, Con{y2, Con{z, more}}}}, r, l), g6)
    case Con{+y0, Con{+y1, Con{+y2, Nil{}}}}:
      held3(rs, ro, okI, okN, iI, jI, okO, iO, jO, up, r, x0, x1, x2, y0, y1, y2, l, le, g)

def held(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), h: Fits(cs, r), g: Fits(gs, r)) -> Held(cs, gs, r, l):
  match cs:
    case Nil{}:
      Cl.no_way(Held(Nil{}, gs, r, l), h)
    case Con{+x0, Nil{}}:
      (h1, h2) = h
      Cl.no_way(Held([x0], gs, r, l), h2)
    case Con{+x0, Con{+x1, Nil{}}}:
      (h1, h2) = h
      (h3, h4) = h2
      Cl.no_way(Held([x0, x1], gs, r, l), h4)
    case Con{+x0, Con{+x1, Con{+x2, Con{+z, +more}}}}:
      (h1, h2) = h
      (h3, h4) = h2
      (h5, h6) = h4
      Cl.no_way(Held(Con{x0, Con{x1, Con{x2, Con{z, more}}}}, gs, r, l), h6)
    case Con{+x0, Con{+x1, Con{+x2, Nil{}}}}:
      held.gs(rs, ro, okI, okN, iI, jI, okO, iO, jO, up, x0, x1, x2, gs, r, l, le, g)
