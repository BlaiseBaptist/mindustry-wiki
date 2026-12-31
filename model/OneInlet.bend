import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Every.bend as E
import ./Flow.bend as Fl
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Yield.bend as Y

# A print that works and covers at most 23 tiles has one inlet for coal and one for sand. Law.enough allows no more than
# ceil(use / 30) inlets of an item, five smelters use at most 7.5 coal and 15 sand a second, and 23 tiles hold no more.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def single(d: B.Design) -> Bool:
  +e = d
  Nat.is_eq(B.inlets_of(L.inlets(e), M.Coal{}), 1n) && Nat.is_eq(B.inlets_of(L.inlets(e), M.Sand{}), 1n)

# ---- What they use ----

# a: wanted, over 1+p a second; 1+e copies; m makers a copy.
def twice_low(+a: Nat, +p: Nat, +e: Nat, +m: Nat, +five: T.Le(m, 5n), +h: T.Le(Nat.mul(a, 40n), Nat.mul(Nat.mul(Nat.mul(60n, 1n+p), 1n+e), m))) -> T.Le(Nat.mul(2n, a), Nat.mul(30n, Nat.mul(1n+e, 1n+p))):
  +y = {Nat.mul(1n+e, 1n+p) : Nat}
  +z = {Nat.mul(Nat.mul(60n, 1n+p), 1n+e) : Nat}
  +ez = {Equal.trans(Nat, z, Nat.mul(60n, Nat.mul(1n+p, 1n+e)), Nat.mul(60n, y), A.mul_assoc(60n, 1n+p, 1n+e), Equal.cong(Nat, Nat, k => Nat.mul(60n, k), Nat.mul(1n+p, 1n+e), y, A.mul_comm(1n+p, 1n+e))) : {z == Nat.mul(60n, y) : Nat}}
  +g = {A.le_trans(Nat.mul(a, 40n), Nat.mul(z, m), Nat.mul(z, 5n), h, A.mul_le_mul_l(z, m, 5n, five)) : T.Le(Nat.mul(a, 40n), Nat.mul(z, 5n))}
  +f = {(%A.mul_comm(a, 40n) : T.Le(_, Nat.mul(5n, Nat.mul(60n, y))) %ez : T.Le(Nat.mul(a, 40n), Nat.mul(5n, _)) %A.mul_comm(z, 5n) : T.Le(Nat.mul(a, 40n), _) g) : T.Le(Nat.mul(40n, a), Nat.mul(5n, Nat.mul(60n, y)))}
  Rate.le_mul_cancel(Nat.mul(2n, a), Nat.mul(30n, y), 19n,
    (%A.mul_comm(20n, Nat.mul(2n, a)) : T.Le(_, Nat.mul(Nat.mul(30n, y), 20n))
     %A.mul_comm(20n, Nat.mul(30n, y)) : T.Le(Nat.mul(20n, Nat.mul(2n, a)), _)
     T.lin(T.Claim{T.Times{20n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.Times{30n, T.V{1n}}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.Times{5n, T.Times{60n, T.V{1n}}}}], [a, y], (f, Unit{}), {==})))

def one_low(+a: Nat, +b: Nat, +h: T.Le(Nat.mul(2n, a), b)) -> T.Le(a, b):
  A.le_trans(a, Nat.mul(2n, a), b, A.le_mul_l(2n, a, {==}), h)

def Low(+u: Rate.Rate) -> Data:
  Rate.Le(u, E.thirty())

def wide(+a: Nat, +y: Nat, +h: T.Le(a, y)) -> T.Le(Nat.mul(a, 1n), y):
  %Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a)) : T.Le(_, y)
  h

def less_none(e: Nat) -> {Nat.sub(e, 0n) == e : Nat}:
  match e:
    case 0n:
      {==}
    case 1n+k:
      {==}

def use_low(q: Rate.Request, n: Nat, +m: Nat, +pn: Yes(Nat.is_lt(0n, n)), +five: T.Le(m, 5n), +h: Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, m))) -> M.Both(Low(L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})), Low(L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}))):
  match q n:
    case Rate.Request{Rate.Rate{a, p}, c, s} 0n:
      Empty.absurd(M.Both(Low(L.use(M.split(Rate.Request{Rate.Rate{a, p}, c, s}, 0n), M.Coal{})), Low(L.use(M.split(Rate.Request{Rate.Rate{a, p}, c, s}, 0n), M.Sand{}))), M.clash(pn))
    case Rate.Request{Rate.Rate{+a, +p}, +c, +s} 1n++e:
      +g = {twice_low(a, p, e, m, five, h) : T.Le(Nat.mul(2n, a), Nat.mul(30n, Nat.mul(1n+e, 1n+p)))}
      %Equal.sym(Nat, Nat.sub(e, 0n), e, less_none(e)) : M.Both(Low(L.use(M.split(Rate.Request{Rate.Rate{a, p}, c, s}, _), M.Coal{})), Low(L.use(M.split(Rate.Request{Rate.Rate{a, p}, c, s}, _), M.Sand{})))
      (wide(a, Nat.mul(30n, Nat.mul(1n+e, 1n+p)), one_low(a, Nat.mul(30n, Nat.mul(1n+e, 1n+p)), g)), wide(Nat.mul(2n, a), Nat.mul(30n, Nat.mul(1n+e, 1n+p)), g))

# ---- At most five makers ----

def five_go(+d: B.Design, +q: Rate.Request, +lg: Yes(B.legal(d, q)), +size: Yes(Nat.is_le(PF.area(d), 23n)), +pw: Yes(Nat.is_le(C.makers(d), PF.powered(d))), c: Yes(Nat.is_le(6n, C.makers(d))) | Yes(Nat.is_lt(C.makers(d), 6n))) -> T.Le(C.makers(d), 5n):
  match c:
    case Inl{y}:
      Empty.absurd(T.Le(C.makers(d), 5n), M.clash(A.le_trans(27n, PF.area(d), 23n, S.at_least(q, d, 6n, {==}, A.le_trans(6n, C.makers(d), PF.powered(d), y, pw), lg), size)))
    case Inr{y}:
      PF.lt_succ_e(C.makers(d), 5n, y)

# ---- The law ----

def count_one(+d: B.Design, +i: M.Item, +u: Rate.Rate, +h: Yes(L.enough(L.inlets(d), i, u)), +low: Low(u)) -> Yes(Nat.is_eq(B.inlets_of(L.inlets(d), i), 1n)):
  +c = {B.inlets_of(L.inlets(d), i) : Nat}
  +r = {M.right(Rate.is_le(u, P.total(L.inlets(d), i)), B.minimal(c, u) && Nat.is_le(L.slack(L.inlets(d), i), 1n), h) : Yes(B.minimal(c, u) && Nat.is_le(L.slack(L.inlets(d), i), 1n))}
  A.is_eq_of_eq(c, 1n, E.one_inlet(c, u, M.left(B.minimal(c, u), Nat.is_le(L.slack(L.inlets(d), i), 1n), r), low))

def ends(+d: B.Design, +k: Rate.Request, +en: Yes(L.enough(L.inlets(d), M.Coal{}, L.use(k, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(k, M.Sand{}))), low: M.Both(Low(L.use(k, M.Coal{})), Low(L.use(k, M.Sand{})))) -> Yes(single(d)):
  (a, b) = low
  +x = {L.enough(L.inlets(d), M.Coal{}, L.use(k, M.Coal{})) : Bool}
  +y = {L.enough(L.inlets(d), M.Sand{}, L.use(k, M.Sand{})) : Bool}
  M.joined(Nat.is_eq(B.inlets_of(L.inlets(d), M.Coal{}), 1n), Nat.is_eq(B.inlets_of(L.inlets(d), M.Sand{}), 1n),
    count_one(d, M.Coal{}, L.use(k, M.Coal{}), M.left(x, y, en), a), count_one(d, M.Sand{}, L.use(k, M.Sand{}), M.right(x, y, en), b))

# From data: Law.legal and what C.worked gives.
def one_open(+q: Rate.Request, +d: B.Design, +n: Nat, +pn: Yes(Nat.is_lt(0n, n)), +size: Yes(Nat.is_le(PF.area(d), 23n)), +ok: Yes(L.legal(d, M.split(q, Nat.sub(n, 1n)))), wd: C.Worked(q, d, n)) -> Yes(single(d)):
  (+lg, +am) = wd
  +k = {M.split(q, Nat.sub(n, 1n)) : Rate.Request}
  ends(d, k, M.right(B.legal(d, k), L.enough(L.inlets(d), M.Coal{}, L.use(k, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(k, M.Sand{})), ok),
    use_low(q, n, C.makers(d), pn, five_go(d, k, lg, size, Fl.makers_pf(d), A.le_or_gt(6n, C.makers(d))), am))

law one_each:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for +size: Yes(Nat.is_le(PF.area(d), 23n))
  for w: L.works(q, d, n)
  Yes(single(d))

def one_each(q, d, n, pn, size, w):
  (+ok, more) = w
  one_open(q, d, n, pn, size, ok, C.worked(q, d, n, (ok, more)))
