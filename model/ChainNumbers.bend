import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# Numbers for the close of a proof that a print keeps up: how the common factor is taken out of what the runs say.
# From model/PyraClose.bend of claude/bend2-blast 53389093 (left_side for any K), which needs the files of its print.

def cancel(+k: Nat, +a: Nat, +b: Nat, +le: T.Le(Nat.mul(1n+k, a), Nat.mul(1n+k, b)), o: {Nat.is_lt(b, a) == True{} : Bool} | {Nat.is_le(a, b) == True{} : Bool}) -> T.Le(a, b):
  match o:
    case Inl{h}:
      Empty.absurd(T.Le(a, b), A.lt_not_le(Nat.mul(1n+k, b), Nat.mul(1n+k, a), A.mul_lt_mul_l(k, b, a, h), le))
    case Inr{h}:
      h

def cancel_by(u: Nat, +a: Nat, +b: Nat, +pos: T.Le(1n, u), +le: T.Le(Nat.mul(u, a), Nat.mul(u, b))) -> T.Le(a, b):
  match u:
    case 0n:
      Empty.absurd(T.Le(a, b), M.clash(pos))
    case 1n++k:
      cancel(k, a, b, le, A.lt_or_ge(b, a))

def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def sixty_is(+d: Nat) -> {1n+sixty(d) == Nat.mul(60n, 1n+d) : Nat}:
  A.le_antisym(1n+sixty(d), Nat.mul(60n, 1n+d), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{59n, T.Plus{T.K{1n}, T.V{0n}}}}}, T.Times{60n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [d], Unit{}, {==}), T.lin(T.Claim{T.Times{60n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{59n, T.Plus{T.K{1n}, T.V{0n}}}}}}, [], [d], Unit{}, {==}))

def turn(+k: Nat, +X: Nat, +P: Nat, +B: Nat) -> {Nat.mul(k, Nat.mul(X, Nat.mul(P, B))) == Nat.mul(P, Nat.mul(k, Nat.mul(X, B))) : Nat}:
  Equal.trans(Nat, Nat.mul(k, Nat.mul(X, Nat.mul(P, B))), Nat.mul(k, Nat.mul(P, Nat.mul(X, B))), Nat.mul(P, Nat.mul(k, Nat.mul(X, B))),
    Equal.cong(Nat, Nat, z => Nat.mul(k, z), Nat.mul(X, Nat.mul(P, B)), Nat.mul(P, Nat.mul(X, B)), R.mul_left(X, P, B)), R.mul_left(k, P, Nat.mul(X, B)))

def supply.at(+K: Nat, +m: Nat, +k: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p)), +c: {K == Nat.mul(k, m) : Nat}) ->
    T.Le(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), Nat.mul(e, Nat.mul(k, 1n+sixty(p)))):
  %Equal.sym(Nat, 1n+sixty(d), Nat.mul(60n, 1n+d), sixty_is(d)) : T.Le(Nat.mul(Nat.mul(K, a), _), Nat.mul(e, Nat.mul(k, 1n+sixty(p))))
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(Nat.mul(K, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(k, _)))
  %Equal.sym(Nat, K, Nat.mul(k, m), c) : T.Le(Nat.mul(Nat.mul(_, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))))
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)), Nat.mul(60n, Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d)), Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))),
    R.mul_left(Nat.mul(Nat.mul(k, m), a), 60n, 1n+d), Equal.cong(Nat, Nat, z => Nat.mul(60n, z), Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d), Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)),
      Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d), Nat.mul(Nat.mul(k, Nat.mul(m, a)), 1n+d), Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)), Equal.cong(Nat, Nat, z => Nat.mul(z, 1n+d), Nat.mul(Nat.mul(k, m), a), Nat.mul(k, Nat.mul(m, a)), A.mul_assoc(k, m, a)), A.mul_assoc(k, Nat.mul(m, a), 1n+d)))) :
    {Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)) == Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))) : Nat}}
  +l2 = {Equal.trans(Nat, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))), Nat.mul(e, Nat.mul(60n, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))),
    Equal.cong(Nat, Nat, z => Nat.mul(e, z), Nat.mul(k, Nat.mul(60n, 1n+p)), Nat.mul(60n, Nat.mul(k, 1n+p)), R.mul_left(k, 60n, 1n+p)),
    Equal.trans(Nat, Nat.mul(e, Nat.mul(60n, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(e, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))), R.mul_left(e, 60n, Nat.mul(k, 1n+p)), Equal.cong(Nat, Nat, z => Nat.mul(60n, z), Nat.mul(e, Nat.mul(k, 1n+p)), Nat.mul(k, Nat.mul(e, 1n+p)), R.mul_left(e, k, 1n+p)))) :
    {Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))) == Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)), Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))), l1) : T.Le(_, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))), l2) : T.Le(Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))), _)
  A.mul_le_mul_l(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)), Nat.mul(k, Nat.mul(e, 1n+p)), A.mul_le_mul_l(k, Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p), h))

def supply(+K: Nat, +m: Nat, +k: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +B: Nat, +h: T.Le(Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p)), +c: {K == Nat.mul(k, m) : Nat}) ->
    T.Le(Nat.mul(Nat.mul(K, a), Nat.mul(1n+sixty(d), B)), Nat.mul(e, Nat.mul(k, Nat.mul(1n+sixty(p), B)))):
  %A.mul_assoc(Nat.mul(K, a), 1n+sixty(d), B) : T.Le(_, Nat.mul(e, Nat.mul(k, Nat.mul(1n+sixty(p), B))))
  %A.mul_assoc(k, 1n+sixty(p), B) : T.Le(Nat.mul(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), B), Nat.mul(e, _))
  %A.mul_assoc(e, Nat.mul(k, 1n+sixty(p)), B) : T.Le(Nat.mul(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), B), _)
  A.mul_le_mul_r(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), Nat.mul(e, Nat.mul(k, 1n+sixty(p))), B, supply.at(K, m, k, a, p, e, d, h, c))

def quiet_belt(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) ->
    In.In(rs, N, q, C, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{}, M.one(), 0n):
  (0n, ((Ta.Ix{0n, 0n}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({==}, {==}))))

def above(+x: Nat, +y: Nat, +z: Nat) -> T.Le(1n, Nat.mul(1n+x, Nat.mul(1n+y, 1n+z))):
  A.zero_le(Nat.add(Nat.add(z, Nat.mul(y, 1n+z)), Nat.mul(x, 1n+Nat.add(z, Nat.mul(y, 1n+z)))))

def spin2(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(c, Nat.mul(a, b)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(c, Nat.mul(a, b)), Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)), A.mul_comm(Nat.mul(a, b), c))

def out_of(+c: Nat, +X: Nat, +U: Nat, +g: Nat) -> {Nat.mul(Nat.mul(c, Nat.mul(X, U)), g) == Nat.mul(U, Nat.mul(c, Nat.mul(X, g))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(c, Nat.mul(X, U)), g), Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))),
    Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(c, Nat.mul(X, U)), Nat.mul(U, Nat.mul(c, X)), Equal.trans(Nat, Nat.mul(c, Nat.mul(X, U)), Nat.mul(Nat.mul(c, X), U), Nat.mul(U, Nat.mul(c, X)), Equal.sym(Nat, Nat.mul(Nat.mul(c, X), U), Nat.mul(c, Nat.mul(X, U)), A.mul_assoc(c, X, U)), A.mul_comm(Nat.mul(c, X), U))),
    Equal.trans(Nat, Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(Nat.mul(c, X), g)), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))), A.mul_assoc(U, Nat.mul(c, X), g), Equal.cong(Nat, Nat, z => Nat.mul(U, z), Nat.mul(Nat.mul(c, X), g), Nat.mul(c, Nat.mul(X, g)), A.mul_assoc(c, X, g))))

def left_side(+K: Nat, +a: Nat, +U: Nat, +t: Nat) -> {Nat.mul(Nat.mul(Nat.mul(K, a), U), t) == Nat.mul(U, Nat.mul(K, Nat.mul(a, t))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(K, a), U), t), Nat.mul(Nat.mul(K, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(K, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(K, a), U), Nat.mul(K, Nat.mul(a, U)), A.mul_assoc(K, a, U)), out_of(K, a, U, t))

def sum_out(+U: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(U, x), Nat.mul(U, y)))) -> T.Le(l, Nat.mul(U, Nat.add(x, y))):
  %Equal.sym(Nat, Nat.mul(U, Nat.add(x, y)), Nat.add(Nat.mul(U, x), Nat.mul(U, y)), A.mul_add(U, x, y)) : T.Le(l, _)
  h

def no_way(-X: Type, e: {True{} == False{} : Bool}) -> X:
  Empty.absurd(X, A.true_false(e))
