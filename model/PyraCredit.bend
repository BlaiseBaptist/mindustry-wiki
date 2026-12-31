import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraSums.bend as Su
import ./Rate.bend as R
import ./Timing.bend as T

# One item's inequality (PyraSums.Item) over the start of a tick: the supply may
# bring an item, some go onto the belt, and a tick's work is asked. For any print.
# Written by explore/pyratite/fill.py from explore/pyratite/src_bend.
#
# An item that waits is worth q, an owed part ew, with q = (1+gp) ew. The inlet is
# guaranteed gn / (1+gp) items a tick, and gn ew is at least the tick's work N.

def credit(+level: Nat, +g: Nat, +q: Nat, +ew: Nat) -> Nat:
  Nat.add(Nat.mul(level, q), Nat.mul(g, ew))

def owes(+full: Bool, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  S.owed(full, R.Rate{gn, gp}, came, g)


# Not full: what came, less what went in, is owed or waits.
def grow.at(came: Bool, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew))) -> T.Le(Nat.add(Nat.mul(g, ew), Nat.add(N, Nat.mul(M.ones(came), q))), Nat.add(Nat.mul(owes(False{}, gn, gp, came, g), ew), Nat.mul(M.ones(came), Nat.mul(2n, q)))):
  match came:
    case True{}:
      +u = {A.mul_le_mul_r(Nat.add(gn, g), Nat.add(Nat.sub(Nat.add(gn, g), 1n+gp), 1n+gp), ew, Su.up(Nat.add(gn, g), 1n+gp)) : T.Le(Nat.mul(Nat.add(gn, g), ew), Nat.mul(Nat.add(Nat.sub(Nat.add(gn, g), 1n+gp), 1n+gp), ew))}
      +v = {(%A.add_mul(gn, g, ew) : T.Le(_, Nat.mul(Nat.add(Nat.sub(Nat.add(gn, g), 1n+gp), 1n+gp), ew)); u) : T.Le(Nat.add(Nat.mul(gn, ew), Nat.mul(g, ew)), Nat.mul(Nat.add(Nat.sub(Nat.add(gn, g), 1n+gp), 1n+gp), ew))}
      +w = {(%A.add_mul(Nat.sub(Nat.add(gn, g), 1n+gp), 1n+gp, ew) : T.Le(Nat.add(Nat.mul(gn, ew), Nat.mul(g, ew)), _); v) : T.Le(Nat.add(Nat.mul(gn, ew), Nat.mul(g, ew)), Nat.add(Nat.mul(Nat.sub(Nat.add(gn, g), 1n+gp), ew), Nat.mul(1n+gp, ew)))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Plus{T.V{3n}, T.Plus{T.Times{2n, T.V{2n}}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{4n}}], [Nat.mul(g, ew), N, q, Nat.mul(Nat.sub(Nat.add(gn, g), 1n+gp), ew), Nat.mul(gn, ew), Nat.mul(1n+gp, ew)], (w, (fg, (fn, Unit{}))), {==})
    case False{}:
      %Equal.sym(Nat, Nat.mul(Nat.add(gn, g), ew), Nat.add(Nat.mul(gn, ew), Nat.mul(g, ew)), A.add_mul(gn, g, ew)) : T.Le(Nat.add(Nat.mul(g, ew), Nat.add(N, 0n)), Nat.add(_, 0n))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.K{0n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(g, ew), N, Nat.mul(gn, ew)], (fn, Unit{}), {==})

def grow.two(came: Bool, +q: Nat, +a: Nat, +N: Nat, +o: Nat, +h: T.Le(Nat.add(a, Nat.add(N, Nat.mul(M.ones(came), q))), Nat.add(o, Nat.mul(M.ones(came), Nat.mul(2n, q))))) -> T.Le(Nat.add(a, N), Nat.add(o, Nat.mul(M.ones(came), q))):
  match came:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.K{0n}}}}, T.Plus{T.V{2n}, T.Plus{T.Times{2n, T.V{3n}}, T.K{0n}}}}], [a, N, o, q], (h, Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.V{2n}, T.K{0n}}}], [a, N, o], (h, Unit{}), {==})

# level: before. k went onto the belt, lv are left.
def grow(+came: Bool, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +level: Nat, +lv: Nat, +k: Nat, +e: {Nat.add(M.ones(came), level) == Nat.add(lv, k) : Nat}) ->
    T.Le(Nat.add(credit(level, g, q, ew), N), Nat.add(Nat.mul(k, q), credit(lv, owes(False{}, gn, gp, came, g), q, ew))):
  +a = {A.le_of_eq(Nat.mul(Nat.add(M.ones(came), level), q), Nat.mul(Nat.add(lv, k), q), Equal.cong(Nat, Nat, n => Nat.mul(n, q), Nat.add(M.ones(came), level), Nat.add(lv, k), e)) : T.Le(Nat.mul(Nat.add(M.ones(came), level), q), Nat.mul(Nat.add(lv, k), q))}
  +b = {(%A.add_mul(M.ones(came), level, q) : T.Le(_, Nat.mul(Nat.add(lv, k), q)); a) : T.Le(Nat.add(Nat.mul(M.ones(came), q), Nat.mul(level, q)), Nat.mul(Nat.add(lv, k), q))}
  +c = {(%A.add_mul(lv, k, q) : T.Le(Nat.add(Nat.mul(M.ones(came), q), Nat.mul(level, q)), _); b) : T.Le(Nat.add(Nat.mul(M.ones(came), q), Nat.mul(level, q)), Nat.add(Nat.mul(lv, q), Nat.mul(k, q)))}
  +d = {grow.two(came, q, Nat.mul(g, ew), N, Nat.mul(owes(False{}, gn, gp, came, g), ew), grow.at(came, gn, gp, g, q, ew, N, fq, fg, fn)) : T.Le(Nat.add(Nat.mul(g, ew), N), Nat.add(Nat.mul(owes(False{}, gn, gp, came, g), ew), Nat.mul(M.ones(came), q)))}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{6n}, T.V{0n}}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{5n}, T.V{6n}}}], [Nat.mul(level, q), Nat.mul(g, ew), N, Nat.mul(k, q), Nat.mul(lv, q), Nat.mul(owes(False{}, gn, gp, came, g), ew), Nat.mul(M.ones(came), q)], (c, (d, Unit{})), {==})

# ---- The credit after the tick's start ----

def min_five(k: Nat) -> {5n+Nat.min(k, 0n) == 5n : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def full_five(level: Nat, +h: M.Yes(Nat.is_le(5n, level))) -> {Nat.min(level, 5n) == 5n : Nat}:
  match level:
    case 0n:
      Empty.absurd({0n == 5n : Nat}, M.clash(h))
    case 1n:
      Empty.absurd({1n == 5n : Nat}, M.clash(h))
    case 2n:
      Empty.absurd({2n == 5n : Nat}, M.clash(h))
    case 3n:
      Empty.absurd({3n == 5n : Nat}, M.clash(h))
    case 4n:
      Empty.absurd({4n == 5n : Nat}, M.clash(h))
    case 5n+k:
      min_five(k)

def few_same(level: Nat, +h: M.No(Nat.is_le(5n, level))) -> M.Both({Nat.min(level, 5n) == level : Nat}, T.Le(level, 4n)):
  match level:
    case 0n:
      ({==}, {==})
    case 1n:
      ({==}, {==})
    case 2n:
      ({==}, {==})
    case 3n:
      ({==}, {==})
    case 4n:
      ({==}, {==})
    case 5n++k:
      Empty.absurd(M.Both({Nat.min(5n+k, 5n) == 5n+k : Nat}, T.Le(5n+k, 4n)), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(0n, k), False{}, Equal.sym(Bool, Nat.is_le(0n, k), True{}, A.zero_le(k)), h)))

# The inlet's account: owed parts after the tick.
def acct(+lv: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat) -> Nat:
  owes(Nat.is_le(5n, Nat.min(lv, 5n)), gn, gp, came, g)

# Full: the credit is five items. Else it grew by the tick's work, less what went in.
def Side(full: Bool, +E: Nat, +q: Nat, +old: Nat, +N: Nat, +kq: Nat) -> Data:
  match full:
    case True{}:
      T.Le(Nat.mul(5n, q), E)
    case False{}:
      T.Le(Nat.add(old, N), Nat.add(kq, E))

def After(+lv: Nat, +q: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +level: Nat, +N: Nat, +k: Nat) -> Data:
  M.Both(T.Le(credit(Nat.min(lv, 5n), acct(lv, gn, gp, came, g), q, ew), Nat.mul(5n, q)),
    Side(Nat.is_le(5n, lv), credit(Nat.min(lv, 5n), acct(lv, gn, gp, came, g), q, ew), q, credit(level, g, q, ew), N, Nat.mul(k, q)))

def after.few(+came: Bool, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +level: Nat, +lv: Nat, +k: Nat, +e: {Nat.add(M.ones(came), level) == Nat.add(lv, k) : Nat}, m: M.Both({Nat.min(lv, 5n) == lv : Nat}, T.Le(lv, 4n)), +h: {Nat.is_le(5n, lv) == False{} : Bool}, +o: T.Le(acct(lv, gn, gp, came, g), gp)) -> After(lv, q, ew, gn, gp, came, g, level, N, k):
  (+m1, +m2) = m
  +o2 = {(%h : T.Le(owes(_, gn, gp, came, g), gp); (%m1 : T.Le(owes(Nat.is_le(5n, _), gn, gp, came, g), gp); o)) : T.Le(owes(False{}, gn, gp, came, g), gp)}
  +x = {A.mul_le_mul_r(owes(False{}, gn, gp, came, g), gp, ew, o2) : T.Le(Nat.mul(owes(False{}, gn, gp, came, g), ew), Nat.mul(gp, ew))}
  +y = {A.mul_le_mul_r(lv, 4n, q, m2) : T.Le(Nat.mul(lv, q), Nat.mul(4n, q))}
  %Equal.sym(Nat, Nat.min(lv, 5n), lv, m1) : M.Both(T.Le(credit(_, owes(Nat.is_le(5n, _), gn, gp, came, g), q, ew), Nat.mul(5n, q)),
    Side(Nat.is_le(5n, lv), credit(_, owes(Nat.is_le(5n, _), gn, gp, came, g), q, ew), q, credit(level, g, q, ew), N, Nat.mul(k, q)))
  %Equal.sym(Bool, Nat.is_le(5n, lv), False{}, h) : M.Both(T.Le(credit(lv, owes(_, gn, gp, came, g), q, ew), Nat.mul(5n, q)),
    Side(_, credit(lv, owes(_, gn, gp, came, g), q, ew), q, credit(level, g, q, ew), N, Nat.mul(k, q)))
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{4n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{4n}, T.V{3n}}, T.V{2n}}], [Nat.mul(lv, q), Nat.mul(owes(False{}, gn, gp, came, g), ew), q, Nat.mul(gp, ew), ew], (y, (x, (fg, Unit{}))), {==}),
    grow(came, gn, gp, g, q, ew, N, fq, fg, fn, level, lv, k, e))

def after.at(c: Bool, +came: Bool, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +level: Nat, +lv: Nat, +k: Nat, +e: {Nat.add(M.ones(came), level) == Nat.add(lv, k) : Nat}, +h: {Nat.is_le(5n, lv) == c : Bool}, +o: T.Le(acct(lv, gn, gp, came, g), gp)) -> After(lv, q, ew, gn, gp, came, g, level, N, k):
  match c:
    case True{}:
      %Equal.sym(Nat, Nat.min(lv, 5n), 5n, full_five(lv, h)) : M.Both(T.Le(credit(_, owes(Nat.is_le(5n, _), gn, gp, came, g), q, ew), Nat.mul(5n, q)),
        Side(Nat.is_le(5n, lv), credit(_, owes(Nat.is_le(5n, _), gn, gp, came, g), q, ew), q, credit(level, g, q, ew), N, Nat.mul(k, q)))
      (T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.K{0n}}, T.Times{5n, T.V{0n}}}, [], [q], Unit{}, {==}), (%Equal.sym(Bool, Nat.is_le(5n, lv), True{}, h) : Side(_, credit(5n, 0n, q, ew), q, credit(level, g, q, ew), N, Nat.mul(k, q)); T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{0n}}, T.K{0n}}}, [], [q], Unit{}, {==})))
    case False{}:
      after.few(came, gn, gp, g, q, ew, N, fq, fg, fn, level, lv, k, e, few_same(lv, h), h, o)

def after(+came: Bool, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +level: Nat, +lv: Nat, +k: Nat, +e: {Nat.add(M.ones(came), level) == Nat.add(lv, k) : Nat}, +o: T.Le(acct(lv, gn, gp, came, g), gp)) -> After(lv, q, ew, gn, gp, came, g, level, N, k):
  after.at(Nat.is_le(5n, lv), came, gn, gp, g, q, ew, N, fq, fg, fn, level, lv, k, e, {==}, o)

# ---- The inequality after the tick's start ----


def item_fed.one(full: Bool, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +z: Nat, +k: Nat, +i1: T.Le(lag, Nat.add(Su.worth(q, C, R, a, n), E)), +e: T.Le(E, Nat.mul(5n, q)), +sd: Side(full, z, q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q),
  +m: T.Le(Nat.add(Nat.mul(n, q), Nat.mul(1n+k, q)), Nat.mul(Nat.add(n, 1n+k), q))) -> T.Le(Nat.add(lag, N), Nat.add(Su.worth(q, C, R, a, Nat.add(n, 1n+k)), z)):
  match full:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.V{5n}}, T.Times{4n, T.V{8n}}}}, T.Claim{T.V{1n}, T.V{8n}}, T.Claim{T.Times{5n, T.V{8n}}, T.V{6n}}], [lag, N, Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, z, Nat.mul(k, q), q], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.V{5n}}, T.Times{4n, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{8n}}}, T.Claim{T.V{8n}, T.Times{5n, T.V{6n}}}, T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{6n}, T.V{1n}}}, T.V{3n}}], [lag, Nat.mul(k, q), Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, q, Nat.mul(n, q), E], (i1, (e, (m, Unit{}))), {==}) : T.Le(Nat.add(lag, Nat.mul(k, q)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q)), R), C), Nat.mul(4n, q)))}, (hN, (sd, Unit{}))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{8n}}}, T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{9n}, T.V{10n}}}, T.V{3n}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.Plus{T.V{9n}, T.V{10n}}, T.V{6n}}}], [lag, N, Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, z, Nat.mul(n, q), E, q, Nat.mul(k, q)], (i1, (m, (sd, Unit{}))), {==})

def Shut(full: Bool, +w: Nat) -> Data:
  match full:
    case True{}:
      T.Le(1n, w)
    case False{}:
      Unit

def item_stood.one(full: Bool, w: Nat, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +z: Nat, +i1: T.Le(lag, Nat.add(Su.worth(q, C, R, a, n), E)), +i2: T.Le(Nat.add(lag, Nat.mul(w, N)), Nat.add(Su.worth(q, C, R, a, n), Nat.add(Nat.mul(5n, q), 0n))), +sd: Side(full, z, q, E, N, 0n), +sh: Shut(full, w)) ->
    T.Le(Nat.add(lag, N), Nat.add(Su.worth(q, C, R, a, n), z)):
  match full w:
    case True{} 0n:
      Empty.absurd(T.Le(Nat.add(lag, N), Nat.add(Su.worth(q, C, R, a, n), z)), M.clash(sh))
    case True{} 1n++v:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{7n}}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Times{5n, T.V{8n}}, T.K{0n}}}}, T.Claim{T.Times{5n, T.V{8n}}, T.V{6n}}], [lag, N, Nat.mul(a, q), Nat.mul(n, q), R, C, z, Nat.mul(v, N), q], (i2, (sd, Unit{})), {==})
    case False{} w:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{7n}}}, T.Claim{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.K{0n}, T.V{6n}}}], [lag, N, Nat.mul(a, q), Nat.mul(n, q), R, C, z, E], (i1, (sd, Unit{})), {==})

# Something went onto the belt (k + 1 items), which now needs at most `most` visits.
def item_fed(full: Bool, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +i: Su.Item(N, q, C, E, R, a, n, lag, w, 0n), +e: T.Le(E, Nat.mul(5n, q)), +z: Nat, +ez: T.Le(z, Nat.mul(5n, q)), +k: Nat, +most: Nat, +sd: Side(full, z, q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q), +hM: T.Le(Nat.mul(most, N), q)) -> Su.Item(N, q, C, z, R, a, Nat.add(n, 1n+k), Nat.add(lag, N), most, 1n):
  (+i1, r) = i
  +m = {(%A.add_mul(n, 1n+k, q) : T.Le(_, Nat.mul(Nat.add(n, 1n+k), q)); A.le_refl(Nat.mul(Nat.add(n, 1n+k), q))) : T.Le(Nat.add(Nat.mul(n, q), Nat.mul(1n+k, q)), Nat.mul(Nat.add(n, 1n+k), q))}
  (item_fed.one(full, N, q, C, E, R, a, n, lag, z, k, i1, e, sd, hN, m),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.Plus{T.V{1n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{8n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.V{6n}}, T.Times{4n, T.V{7n}}}}, T.Claim{T.V{2n}, T.V{7n}}], [lag, N, Nat.mul(most, N), Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, q, Nat.mul(k, q)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.V{5n}}, T.Times{4n, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{8n}}}, T.Claim{T.V{8n}, T.Times{5n, T.V{6n}}}, T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{6n}, T.V{1n}}}, T.V{3n}}], [lag, Nat.mul(k, q), Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, q, Nat.mul(n, q), E], (i1, (e, (m, Unit{}))), {==}) : T.Le(Nat.add(lag, Nat.mul(k, q)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q)), R), C), Nat.mul(4n, q)))}, (hM, Unit{})), {==}),
     T.lin(T.Claim{T.V{0n}, T.Times{5n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(most, N), q], (hM, Unit{}), {==})))

# Nothing went in and the belt is visited in this tick. If the inlet is full the belt didn't take an item.
def item_stood(full: Bool, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +i: Su.Item(N, q, C, E, R, a, n, lag, w, 0n), +e: T.Le(E, Nat.mul(5n, q)), +z: Nat, +ez: T.Le(z, Nat.mul(5n, q)), +sd: Side(full, z, q, E, N, 0n), +sh: Shut(full, w)) -> Su.Item(N, q, C, z, R, a, n, Nat.add(lag, N), w, 1n):
  (+i1, r) = i
  (+i2, +i3) = r
  (item_stood.one(full, w, N, q, C, E, R, a, n, lag, z, i1, i2, sd, sh),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.Plus{T.V{1n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.K{0n}}}}], [lag, N, Nat.mul(w, N), Nat.mul(a, q), Nat.mul(n, q), R, C, q], (i2, Unit{}), {==}), i3))

# The belt sleeps: it takes anything at once, so nothing waited.
def item_slept(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +i: Su.Item(N, q, C, E, R, a, n, lag, w, 0n), +e: T.Le(E, Nat.mul(5n, q)), +z: Nat, +ez: T.Le(z, Nat.mul(5n, q)), +sd: T.Le(Nat.add(E, N), Nat.add(0n, z))) -> Su.Item(N, q, C, z, R, a, n, Nat.add(lag, N), 0n, 0n):
  (+i1, r) = i
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{7n}}}, T.Claim{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.K{0n}, T.V{6n}}}], [lag, N, Nat.mul(a, q), Nat.mul(n, q), R, C, z, E], (i1, (sd, Unit{})), {==}),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Times{5n, T.V{6n}}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{7n}}}, T.Claim{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.K{0n}, T.V{8n}}}, T.Claim{T.V{8n}, T.Times{5n, T.V{6n}}}], [lag, N, Nat.mul(a, q), Nat.mul(n, q), R, C, q, E, z], (i1, (sd, (ez, Unit{}))), {==}), A.zero_le(Nat.mul(5n, q))))
