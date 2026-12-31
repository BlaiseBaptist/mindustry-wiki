import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastOne.bend as P
import ./Timing.bend as T

# A visit of a belt in GenBlocks, whoever takes its items and whatever its speed: the law
# of Drift.bend (roll_is) for the general model.
# Written by explore/plast/proof/pre.py from row.src.
#
# Every item has a deadline: the steps to the end of the belt, at most. The deadlines
# are c apart, c steps being the gap of two items. A visit takes one off each. If the
# lead item is at the end and nobody takes it, the deadlines are at least 1, 1 + c, 1 + 2c.

# ---- What lies on a belt ----

def load_of(+item: Nat, r: P.Ride) -> G.Load:
  match r:
    case P.R0{}:
      G.Empty{}
    case P.R1{p}:
      G.One{item, p}
    case P.R2{p, q}:
      G.Two{item, p, item, q}
    case P.R3{p, q, z}:
      G.Three{item, p, item, q, item, z}

# An empty belt counts how long it has been so; one with items doesn't.
def low_of(r: P.Ride, +low: U32) -> U32:
  match r:
    case P.R0{}:
      M.one()
    case P.R1{p}:
      low
    case P.R2{p, q}:
      low
    case P.R3{p, q, z}:
      low

def nap_of(r: P.Ride, +nap: Nat) -> Nat:
  match r:
    case P.R0{}:
      nap
    case P.R1{p}:
      0n
    case P.R2{p, q}:
      0n
    case P.R3{p, q, z}:
      0n

def belt(+item: Nat, r: P.Ride, +low: U32, +nap: Nat) -> G.Cell:
  match r:
    case P.R0{}:
      G.Belt{G.Empty{}, M.one(), nap}
    case P.R1{p}:
      G.Belt{G.One{item, p}, low, 0n}
    case P.R2{p, q}:
      G.Belt{G.Two{item, p, item, q}, low, 0n}
    case P.R3{p, q, z}:
      G.Belt{G.Three{item, p, item, q, item, z}, low, 0n}

# One more item at y, the last.
def more(r: P.Ride, +y: U32) -> P.Ride:
  match r:
    case P.R0{}:
      P.R1{y}
    case P.R1{p}:
      P.R2{p, y}
    case P.R2{p, q}:
      P.R3{p, q, y}
    case P.R3{p, q, z}:
      P.R3{p, q, z}

# ---- Deadlines ----

def Spot(+o: U32, +v: Nat, +p: U32, +e: Nat) -> Data:
  M.Both(T.Below(p, M.one()), D.Near(o, p, Nat.mul(e, v)))

def Row(+o: U32, +v: Nat, +c: Nat, r: P.Ride, q: D.Due) -> Data:
  match r q:
    case P.R0{} D.D0{}:
      Unit
    case P.R1{+p} D.D1{+e}:
      M.Both(Spot(o, v, p, e), T.Le(1n, e))
    case P.R2{+p, +q} D.D2{+e, +f}:
      M.Both(M.Both(Spot(o, v, p, e), T.Le(1n, e)), M.Both(Spot(o, v, q, f), T.Le(Nat.add(e, c), f)))
    case P.R3{+p, +q, +z} D.D3{+e, +f, +h}:
      M.Both(M.Both(Spot(o, v, p, e), T.Le(1n, e)), M.Both(M.Both(Spot(o, v, q, f), T.Le(Nat.add(e, c), f)), M.Both(Spot(o, v, z, h), T.Le(Nat.add(f, c), h))))
    case _ _:
      T.Le(1n, 0n)

# The rearmost position as the belt keeps it: it is not lowered when an item comes.
def Laid(+o: U32, +v: Nat, +low: U32, +y: Nat) -> Data:
  D.Near(o, low, Nat.mul(y, v))


def most(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      y
    case False{}:
      x

def larger(+x: Nat, +y: Nat) -> Nat:
  most(Nat.is_le(x, y), x, y)

def larger_if(b: Bool, +x: Nat, +y: Nat, +e: {Nat.is_le(x, y) == b : Bool}, or: {Nat.is_le(x, y) == True{} : Bool} | {Nat.is_lt(y, x) == True{} : Bool}) -> M.Both(T.Le(x, most(b, x, y)), T.Le(y, most(b, x, y))):
  match b or:
    case True{} or:
      (e, A.le_refl(y))
    case False{} Inl{h}:
      Empty.absurd(M.Both(T.Le(x, x), T.Le(y, x)), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(x, y), False{}, Equal.sym(Bool, Nat.is_le(x, y), True{}, h), e)))
    case False{} Inr{h}:
      (A.le_refl(x), A.lt_le(y, x, h))

def larger_x(+x: Nat, +y: Nat) -> T.Le(x, larger(x, y)):
  T.first(T.Le(x, larger(x, y)), T.Le(y, larger(x, y)), larger_if(Nat.is_le(x, y), x, y, {==}, A.le_or_gt(x, y)))

def larger_y(+x: Nat, +y: Nat) -> T.Le(y, larger(x, y)):
  T.second(T.Le(x, larger(x, y)), T.Le(y, larger(x, y)), larger_if(Nat.is_le(x, y), x, y, {==}, A.le_or_gt(x, y)))

def most_in(b: Bool, +x: Nat, +y: Nat, +w: Nat, hx: T.Le(x, w), hy: T.Le(y, w)) -> T.Le(most(b, x, y), w):
  match b:
    case True{}:
      hy
    case False{}:
      hx

# ---- Small steps ----

def fits(f: Nat) -> T.Le(f, 1n+A.pred(f)):
  match f:
    case 0n:
      {==}
    case 1n++x:
      A.le_refl(x)

def apart_on(e: Nat, f: Nat, +c: Nat, +one: T.Le(1n, e), h: T.Le(Nat.add(e, c), f)) -> T.Le(Nat.add(A.pred(e), c), A.pred(f)):
  match e f:
    case 0n f:
      Empty.absurd(T.Le(Nat.add(0n, c), A.pred(f)), M.clash(one))
    case 1n++x 0n:
      Empty.absurd(T.Le(Nat.add(x, c), 0n), M.clash(h))
    case 1n++x 1n++y:
      h

def later_one(+e: Nat, +c: Nat, +f: Nat, +one: T.Le(1n, e), +h: T.Le(Nat.add(e, c), f)) -> T.Le(1n, f):
  T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}], [f, e, c], (one, (h, Unit{})), {==})

def low_two(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +x: U32, +y: U32, +a: Nat, +b: Nat, +w: Nat, +hx: D.Near(o, x, Nat.mul(a, v)), +hy: D.Near(o, y, Nat.mul(b, v)), +ha: T.Le(a, w), +hb: T.Le(b, w)) -> Laid(o, v, M.lower(x, y), w):
  D.pick_near(U32.is_lt(y, x), o, y, x, Nat.mul(w, v), D.longer(o, y, v, b, w, hy, hb), D.longer(o, x, v, a, w, hx, ha))

# The next one after the lead x, with deadline n: a free step, or held up by it.
def behind(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +q: U32, +x: U32, +f: Nat, +ea: Nat, +n: Nat, +sq: Spot(o, v, q, f), +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(ea, v)), +fit: T.Le(f, 1n+n), +apart: T.Le(Nat.add(ea, c), n)) -> Spot(o, v, M.follow(q, x, s, M.one()), n):
  (P.in_follow(q, x, s), D.follow_due(o, g, q, x, s, v, c, f, ea, n, ok, T.first(T.Below(q, M.one()), D.Near(o, q, Nat.mul(f, v)), sq), inx, T.second(T.Below(q, M.one()), D.Near(o, q, Nat.mul(f, v)), sq), hx, fit, apart))

def ahead(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +q: U32, +f: Nat, +sq: Spot(o, v, q, f)) -> D.Near(o, M.lead(q, s, M.one()), Nat.mul(A.pred(f), v)):
  D.fall_near(o, g, q, s, v, c, f, ok, T.first(T.Below(q, M.one()), D.Near(o, q, Nat.mul(f, v)), sq), T.second(T.Below(q, M.one()), D.Near(o, q, Nat.mul(f, v)), sq))

def at_end(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +x: U32, +en: {U32.is_le(M.one(), x) == True{} : Bool}) -> D.Near(o, x, Nat.mul(1n, v)):
  D.longer(o, x, v, 0n, 1n, D.ended(o, x, v, D.speed_one(o, g, s, v, c, ok), en), {==})

# ---- The visit ----

# F: what is fixed, with the parts, the tick, the belt's lane and its item. E: what else
# there is, at(f, e) the work with it. P(f, e, n): what the print keeps while n items
# are on the belt. Q: what holds if nobody takes one.

def Gone(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, +f: F, +e: E, +n: Nat) -> Type:
  (&e2:E -> {G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)) == Some{at(f, e2)} : Maybe<&2, G.Work>} & P(f, e2, n)) | ({G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)) == None{} : Maybe<&2, G.Work>} & M.Both(P(f, e, 1n+n), Q(f, e)))

# w0: the last deadline after it, at most. w1: the same if the belt stands still.
def Rolled(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, +f: F, +o: U32, +v: Nat, +c: Nat, +w0: Nat, +w1: Nat, +r: G.Moved) -> Type:
  &e2:E -> &r2:P.Ride -> &q2:D.Due -> &low:U32 -> {r == G.Moved{belt(it(f), r2, low, 0n), at(f, e2)} : G.Moved} & (M.Both(P(f, e2, P.len(r2)), M.Both(Row(o, v, c, r2, q2), Laid(o, v, low, D.rear(q2)))) & (T.Le(D.rear(q2), w0) | M.Both(Q(f, e2), T.Le(D.rear(q2), w1))))

def one_go(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +inx: P.In(x), +one1: T.Le(1n, w1), +en: {U32.is_le(M.one(), x) == True{} : Bool}, +got: Maybe<&2, G.Work>, +its0: {G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)) == got : Maybe<&2, G.Work>}, gone: Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, 0n)) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.one.go(got, it(f), x, at(f, e))):
  match gone:
    case Inl{g0}:
      (+e2, g1) = g0
      (its, h) = g1
      %its0 : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.one.go(_, it(f), x, at(f, e)))
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), Some{at(f, e2)}, its) : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.one.go(_, it(f), x, at(f, e)))
      (e2, (P.R0{}, (D.D0{}, (o, ({==}, ((h, (Unit{}, A.le_add_r(T.val(o), Nat.mul(0n, v)))), Inl{A.zero_le(w0)}))))))
    case Inr{g0}:
      (its, both) = g0
      (h, stuck) = both
      %its0 : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.one.go(_, it(f), x, at(f, e)))
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), None{}, its) : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.one.go(_, it(f), x, at(f, e)))
      (e, (P.R1{x}, (D.D1{1n}, (x, ({==}, ((h, (((inx, at_end(o, g, s, v, c, ok, x, en)), {==}), at_end(o, g, s, v, c, ok, x, en))), Inr{(stuck, one1)}))))))

def one_end(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +n: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(n, v)), +n0: T.Le(n, w0), +one1: T.Le(1n, w1), h: P(f, e, 1n), b: Bool, +en: {U32.is_le(M.one(), x) == b : Bool}) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.one.go(G.exits(b, ps(f), tk(f), ln(f), it(f), at(f, e)), it(f), x, at(f, e))):
  match b:
    case True{}:
      one_go(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, o, g, s, v, c, ok, f, e, w0, w1, x, inx, one1, en, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), {==}, pass(f, e, 0n, h))
    case False{}:
      (e, (P.R1{x}, (D.D1{n}, (x, ({==}, ((h, (((inx, hx), D.still_to_go(n, o, x, v, D.speed_one(o, g, s, v, c, ok), hx, en)), hx)), Inl{n0}))))))

def one_is(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +n: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(n, v)), +n0: T.Le(n, w0), +one1: T.Le(1n, w1), h: P(f, e, 1n)) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.move1(it(f), x, ps(f), tk(f), ln(f), at(f, e))):
  one_end(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, x, n, inx, hx, n0, one1, h, U32.is_le(M.one(), x), {==})

# Two: the lead at x with one off its deadline a, the next at q with deadline m.
def two_go(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +a: Nat, +q: U32, +m: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(A.pred(a), v)), +one: T.Le(1n, a), +sq: Spot(o, v, q, m), +am: T.Le(Nat.add(a, c), m), +m0: T.Le(A.pred(m), w0), +m1: T.Le(A.pred(m), w1), +c1: T.Le(1n+c, w1), +en: {U32.is_le(M.one(), x) == True{} : Bool}, +got: Maybe<&2, G.Work>, +its0: {G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)) == got : Maybe<&2, G.Work>}, gone: Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, 1n)) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.two.go(got, it(f), x, it(f), q, s, M.one(), ps(f), tk(f), ln(f), at(f, e))):
  match gone:
    case Inl{g0}:
      (+e2, g1) = g0
      (its, h) = g1
      %its0 : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.two.go(_, it(f), x, it(f), q, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), Some{at(f, e2)}, its) : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.two.go(_, it(f), x, it(f), q, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      one_is(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e2, w0, w1, M.lead(q, s, M.one()), A.pred(m), P.in_lead(q, s), ahead(o, g, s, v, c, ok, q, m, sq), m0, A.le_trans(1n, 1n+c, w1, A.zero_le(c), c1), h)
    case Inr{g0}:
      (its, both) = g0
      (h, stuck) = both
      %its0 : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.two.go(_, it(f), x, it(f), q, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), None{}, its) : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.two.go(_, it(f), x, it(f), q, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      +hx1 = {at_end(o, g, s, v, c, ok, x, en) : D.Near(o, x, Nat.mul(1n, v))}
      +sf = {behind(o, g, s, v, c, ok, q, x, m, 1n, larger(A.pred(m), 1n+c), sq, inx, hx1, A.le_trans(m, 1n+A.pred(m), 1n+larger(A.pred(m), 1n+c), fits(m), larger_x(A.pred(m), 1n+c)), larger_y(A.pred(m), 1n+c)) : Spot(o, v, M.follow(q, x, s, M.one()), larger(A.pred(m), 1n+c))}
      (e, (P.R2{x, M.follow(q, x, s, M.one())}, (D.D2{1n, larger(A.pred(m), 1n+c)}, (M.lower(x, M.follow(q, x, s, M.one())), ({==}, ((h, ((((inx, hx1), {==}), (sf, larger_y(A.pred(m), 1n+c))),
        low_two(o, g, s, v, c, ok, x, M.follow(q, x, s, M.one()), 1n, larger(A.pred(m), 1n+c), larger(A.pred(m), 1n+c), hx1, T.second(P.In(M.follow(q, x, s, M.one())), D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(larger(A.pred(m), 1n+c), v)), sf), A.le_trans(1n, 1n+c, larger(A.pred(m), 1n+c), A.zero_le(c), larger_y(A.pred(m), 1n+c)), A.le_refl(larger(A.pred(m), 1n+c))))),
        Inr{(stuck, most_in(Nat.is_le(A.pred(m), 1n+c), A.pred(m), 1n+c, w1, m1, c1))}))))))

def two_end(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +a: Nat, +q: U32, +m: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(A.pred(a), v)), +one: T.Le(1n, a), +sq: Spot(o, v, q, m), +am: T.Le(Nat.add(a, c), m), +m0: T.Le(A.pred(m), w0), +m1: T.Le(A.pred(m), w1), +c1: T.Le(1n+c, w1), h: P(f, e, 2n), b: Bool, +en: {U32.is_le(M.one(), x) == b : Bool}) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.two.go(G.exits(b, ps(f), tk(f), ln(f), it(f), at(f, e)), it(f), x, it(f), q, s, M.one(), ps(f), tk(f), ln(f), at(f, e))):
  match b:
    case True{}:
      two_go(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, x, a, q, m, inx, hx, one, sq, am, m0, m1, c1, en, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), {==}, pass(f, e, 1n, h))
    case False{}:
      +ap = {apart_on(a, m, c, one, am) : T.Le(Nat.add(A.pred(a), c), A.pred(m))}
      +sf = {behind(o, g, s, v, c, ok, q, x, m, A.pred(a), A.pred(m), sq, inx, hx, fits(m), ap) : Spot(o, v, M.follow(q, x, s, M.one()), A.pred(m))}
      (e, (P.R2{x, M.follow(q, x, s, M.one())}, (D.D2{A.pred(a), A.pred(m)}, (M.lower(x, M.follow(q, x, s, M.one())), ({==}, ((h, ((((inx, hx), D.still_to_go(A.pred(a), o, x, v, D.speed_one(o, g, s, v, c, ok), hx, en)), (sf, ap)),
        low_two(o, g, s, v, c, ok, x, M.follow(q, x, s, M.one()), A.pred(a), A.pred(m), A.pred(m), hx, T.second(P.In(M.follow(q, x, s, M.one())), D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(A.pred(m), v)), sf), A.le_trans(A.pred(a), Nat.add(A.pred(a), c), A.pred(m), A.le_add_r(A.pred(a), c), ap), A.le_refl(A.pred(m))))),
        Inl{m0}))))))

def two_is(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +a: Nat, +q: U32, +m: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(A.pred(a), v)), +one: T.Le(1n, a), +sq: Spot(o, v, q, m), +am: T.Le(Nat.add(a, c), m), +m0: T.Le(A.pred(m), w0), +m1: T.Le(A.pred(m), w1), +c1: T.Le(1n+c, w1), h: P(f, e, 2n)) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.move2(it(f), x, it(f), q, s, M.one(), ps(f), tk(f), ln(f), at(f, e))):
  two_end(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, x, a, q, m, inx, hx, one, sq, am, m0, m1, c1, h, U32.is_le(M.one(), x), {==})

# Three: the last at z with deadline k.
def more_apart(b: Bool, +m: Nat, +k: Nat, +c: Nat, +n: Nat, +mk: T.Le(Nat.add(m, c), k), +fk: T.Le(k, 1n+A.pred(k)), +one: T.Le(1n, m), +hk: T.Le(A.pred(k), n), +hc: T.Le(Nat.add(1n+c, c), n)) -> T.Le(Nat.add(most(b, A.pred(m), 1n+c), c), n):
  match b:
    case True{}:
      hc
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.V{5n}, T.V{2n}}], [A.pred(m), c, n, m, k, A.pred(k)], (mk, (fk, (P.pred_step(m, one), (hk, Unit{})))), {==})

def three_go(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +a: Nat, +q: U32, +m: Nat, +z: U32, +k: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(A.pred(a), v)), +one: T.Le(1n, a), +sq: Spot(o, v, q, m), +am: T.Le(Nat.add(a, c), m), +sz: Spot(o, v, z, k), +mk: T.Le(Nat.add(m, c), k), +k0: T.Le(A.pred(k), w0), +k1: T.Le(A.pred(k), w1), +c2: T.Le(Nat.add(1n+c, c), w1), +en: {U32.is_le(M.one(), x) == True{} : Bool}, +got: Maybe<&2, G.Work>, +its0: {G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)) == got : Maybe<&2, G.Work>}, gone: Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, 2n)) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.three.go(got, it(f), x, it(f), q, it(f), z, s, M.one(), ps(f), tk(f), ln(f), at(f, e))):
  match gone:
    case Inl{g0}:
      (+e2, g1) = g0
      (its, h) = g1
      %its0 : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.three.go(_, it(f), x, it(f), q, it(f), z, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), Some{at(f, e2)}, its) : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.three.go(_, it(f), x, it(f), q, it(f), z, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      two_is(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e2, w0, w1, M.lead(q, s, M.one()), m, z, k, P.in_lead(q, s), ahead(o, g, s, v, c, ok, q, m, sq), later_one(a, c, m, one, am), sz, mk, k0, k1, A.le_trans(1n+c, Nat.add(1n+c, c), w1, A.le_add_r(1n+c, c), c2), h)
    case Inr{g0}:
      (its, both) = g0
      (h, stuck) = both
      %its0 : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.three.go(_, it(f), x, it(f), q, it(f), z, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      %Equal.sym(Maybe<&2, G.Work>, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), None{}, its) : Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.three.go(_, it(f), x, it(f), q, it(f), z, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))
      +hx1 = {at_end(o, g, s, v, c, ok, x, en) : D.Near(o, x, Nat.mul(1n, v))}
      +sf = {behind(o, g, s, v, c, ok, q, x, m, 1n, larger(A.pred(m), 1n+c), sq, inx, hx1, A.le_trans(m, 1n+A.pred(m), 1n+larger(A.pred(m), 1n+c), fits(m), larger_x(A.pred(m), 1n+c)), larger_y(A.pred(m), 1n+c)) : Spot(o, v, M.follow(q, x, s, M.one()), larger(A.pred(m), 1n+c))}
      +ap = {more_apart(Nat.is_le(A.pred(m), 1n+c), m, k, c, larger(A.pred(k), Nat.add(1n+c, c)), mk, fits(k), later_one(a, c, m, one, am), larger_x(A.pred(k), Nat.add(1n+c, c)), larger_y(A.pred(k), Nat.add(1n+c, c))) : T.Le(Nat.add(larger(A.pred(m), 1n+c), c), larger(A.pred(k), Nat.add(1n+c, c)))}
      +sh = {behind(o, g, s, v, c, ok, z, M.follow(q, x, s, M.one()), k, larger(A.pred(m), 1n+c), larger(A.pred(k), Nat.add(1n+c, c)), sz, T.first(P.In(M.follow(q, x, s, M.one())), D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(larger(A.pred(m), 1n+c), v)), sf), T.second(P.In(M.follow(q, x, s, M.one())), D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(larger(A.pred(m), 1n+c), v)), sf), A.le_trans(k, 1n+A.pred(k), 1n+larger(A.pred(k), Nat.add(1n+c, c)), fits(k), larger_x(A.pred(k), Nat.add(1n+c, c))), ap) : Spot(o, v, M.follow(z, M.follow(q, x, s, M.one()), s, M.one()), larger(A.pred(k), Nat.add(1n+c, c)))}
      +n23 = {A.le_trans(larger(A.pred(m), 1n+c), Nat.add(larger(A.pred(m), 1n+c), c), larger(A.pred(k), Nat.add(1n+c, c)), A.le_add_r(larger(A.pred(m), 1n+c), c), ap) : T.Le(larger(A.pred(m), 1n+c), larger(A.pred(k), Nat.add(1n+c, c)))}
      (e, (P.R3{x, M.follow(q, x, s, M.one()), M.follow(z, M.follow(q, x, s, M.one()), s, M.one())}, (D.D3{1n, larger(A.pred(m), 1n+c), larger(A.pred(k), Nat.add(1n+c, c))}, (M.lower(M.lower(x, M.follow(q, x, s, M.one())), M.follow(z, M.follow(q, x, s, M.one()), s, M.one())), ({==}, ((h, ((((inx, hx1), {==}), ((sf, larger_y(A.pred(m), 1n+c)), (sh, ap))),
        low_two(o, g, s, v, c, ok, M.lower(x, M.follow(q, x, s, M.one())), M.follow(z, M.follow(q, x, s, M.one()), s, M.one()), larger(A.pred(m), 1n+c), larger(A.pred(k), Nat.add(1n+c, c)), larger(A.pred(k), Nat.add(1n+c, c)), low_two(o, g, s, v, c, ok, x, M.follow(q, x, s, M.one()), 1n, larger(A.pred(m), 1n+c), larger(A.pred(m), 1n+c), hx1, T.second(P.In(M.follow(q, x, s, M.one())), D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(larger(A.pred(m), 1n+c), v)), sf), A.le_trans(1n, 1n+c, larger(A.pred(m), 1n+c), A.zero_le(c), larger_y(A.pred(m), 1n+c)), A.le_refl(larger(A.pred(m), 1n+c))),
          T.second(P.In(M.follow(z, M.follow(q, x, s, M.one()), s, M.one())), D.Near(o, M.follow(z, M.follow(q, x, s, M.one()), s, M.one()), Nat.mul(larger(A.pred(k), Nat.add(1n+c, c)), v)), sh), n23, A.le_refl(larger(A.pred(k), Nat.add(1n+c, c)))))),
        Inr{(stuck, most_in(Nat.is_le(A.pred(k), Nat.add(1n+c, c)), A.pred(k), Nat.add(1n+c, c), w1, k1, c2))}))))))

def three_end(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +a: Nat, +q: U32, +m: Nat, +z: U32, +k: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(A.pred(a), v)), +one: T.Le(1n, a), +sq: Spot(o, v, q, m), +am: T.Le(Nat.add(a, c), m), +sz: Spot(o, v, z, k), +mk: T.Le(Nat.add(m, c), k), +k0: T.Le(A.pred(k), w0), +k1: T.Le(A.pred(k), w1), +c2: T.Le(Nat.add(1n+c, c), w1), h: P(f, e, 3n), b: Bool, +en: {U32.is_le(M.one(), x) == b : Bool}) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.three.go(G.exits(b, ps(f), tk(f), ln(f), it(f), at(f, e)), it(f), x, it(f), q, it(f), z, s, M.one(), ps(f), tk(f), ln(f), at(f, e))):
  match b:
    case True{}:
      three_go(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, x, a, q, m, z, k, inx, hx, one, sq, am, sz, mk, k0, k1, c2, en, G.exits(True{}, ps(f), tk(f), ln(f), it(f), at(f, e)), {==}, pass(f, e, 2n, h))
    case False{}:
      +ap = {apart_on(a, m, c, one, am) : T.Le(Nat.add(A.pred(a), c), A.pred(m))}
      +aq = {apart_on(m, k, c, later_one(a, c, m, one, am), mk) : T.Le(Nat.add(A.pred(m), c), A.pred(k))}
      +sf = {behind(o, g, s, v, c, ok, q, x, m, A.pred(a), A.pred(m), sq, inx, hx, fits(m), ap) : Spot(o, v, M.follow(q, x, s, M.one()), A.pred(m))}
      +hf = {T.second(P.In(M.follow(q, x, s, M.one())), D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(A.pred(m), v)), sf) : D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(A.pred(m), v))}
      +sh = {behind(o, g, s, v, c, ok, z, M.follow(q, x, s, M.one()), k, A.pred(m), A.pred(k), sz, T.first(P.In(M.follow(q, x, s, M.one())), D.Near(o, M.follow(q, x, s, M.one()), Nat.mul(A.pred(m), v)), sf), hf, fits(k), aq) : Spot(o, v, M.follow(z, M.follow(q, x, s, M.one()), s, M.one()), A.pred(k))}
      (e, (P.R3{x, M.follow(q, x, s, M.one()), M.follow(z, M.follow(q, x, s, M.one()), s, M.one())}, (D.D3{A.pred(a), A.pred(m), A.pred(k)}, (M.lower(M.lower(x, M.follow(q, x, s, M.one())), M.follow(z, M.follow(q, x, s, M.one()), s, M.one())), ({==}, ((h, ((((inx, hx), D.still_to_go(A.pred(a), o, x, v, D.speed_one(o, g, s, v, c, ok), hx, en)), ((sf, ap), (sh, aq))),
        low_two(o, g, s, v, c, ok, M.lower(x, M.follow(q, x, s, M.one())), M.follow(z, M.follow(q, x, s, M.one()), s, M.one()), A.pred(m), A.pred(k), A.pred(k), low_two(o, g, s, v, c, ok, x, M.follow(q, x, s, M.one()), A.pred(a), A.pred(m), A.pred(m), hx, hf, A.le_trans(A.pred(a), Nat.add(A.pred(a), c), A.pred(m), A.le_add_r(A.pred(a), c), ap), A.le_refl(A.pred(m))),
          T.second(P.In(M.follow(z, M.follow(q, x, s, M.one()), s, M.one())), D.Near(o, M.follow(z, M.follow(q, x, s, M.one()), s, M.one()), Nat.mul(A.pred(k), v)), sh), A.le_trans(A.pred(m), Nat.add(A.pred(m), c), A.pred(k), A.le_add_r(A.pred(m), c), aq), A.le_refl(A.pred(k))))),
        Inl{k0}))))))

def three_is(~F: Data, ~E: Data, ~ps: F -> +List<G.Part>, ~tk: F -> B.Tick, ~ln: F -> B.Lane, ~it: F -> Nat, ~at: F -> E -> G.Work, ~P: F -> E -> Nat -> Data, ~Q: F -> E -> Data, ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n), +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c), +f: F, +e: E, +w0: Nat, +w1: Nat, +x: U32, +a: Nat, +q: U32, +m: Nat, +z: U32, +k: Nat, +inx: P.In(x), +hx: D.Near(o, x, Nat.mul(A.pred(a), v)), +one: T.Le(1n, a), +sq: Spot(o, v, q, m), +am: T.Le(Nat.add(a, c), m), +sz: Spot(o, v, z, k), +mk: T.Le(Nat.add(m, c), k), +k0: T.Le(A.pred(k), w0), +k1: T.Le(A.pred(k), w1), +c2: T.Le(Nat.add(1n+c, c), w1), h: P(f, e, 3n)) -> Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.move3(it(f), x, it(f), q, it(f), z, s, M.one(), ps(f), tk(f), ln(f), at(f, e))):
  three_end(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, x, a, q, m, z, k, inx, hx, one, sq, am, sz, mk, k0, k1, c2, h, U32.is_le(M.one(), x), {==})

# A visit of a belt with something on it: it hands on what gets to its end.
law rolls:
  for ~F: Data
  for ~E: Data
  for ~ps: F -> +List<G.Part>
  for ~tk: F -> B.Tick
  for ~ln: F -> B.Lane
  for ~it: F -> Nat
  for ~at: F -> E -> G.Work
  for ~P: F -> E -> Nat -> Data
  for ~Q: F -> E -> Data
  for ~pass: @+f:F -> @+e:E -> @+n:Nat -> @+h:P(f, e, 1n+n) -> Gone(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, e, n)
  for +o: U32
  for +g: U32
  for +s: U32
  for +v: Nat
  for +c: Nat
  for +ok: D.Speed(o, g, s, v, c)
  for +f: F
  for +e: E
  for +w0: Nat
  for +w1: Nat
  for r: P.Ride
  for q: D.Due
  for +nap: Nat
  for +some: T.Le(1n, P.len(r))
  for row: Row(o, v, c, r, q)
  for +a0: T.Le(A.pred(D.rear(q)), w0)
  for +a1: T.Le(A.pred(D.rear(q)), w1)
  for +c2: T.Le(Nat.add(1n+c, c), w1)
  for h: P(f, e, P.len(r))
  Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), r), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e)))

def rolls(F, E, ps, tk, ln, it, at, P, Q, pass, o, g, s, v, c, ok, f, e, w0, w1, r, q, nap, some, row, a0, a1, c2, h):
  match r q:
    case P.R0{} q:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R0{}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(some))
    case P.R1{+p} D.D1{+a}:
      (sp, one) = row
      one_is(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, M.lead(p, s, M.one()), A.pred(a), P.in_lead(p, s), ahead(o, g, s, v, c, ok, p, a, sp), a0, A.le_trans(1n, Nat.add(1n+c, c), w1, A.zero_le(Nat.add(c, c)), c2), h)
    case P.R2{+p, +y} D.D2{+a, +m}:
      ((sp, one), (sq, am)) = row
      two_is(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, M.lead(p, s, M.one()), a, y, m, P.in_lead(p, s), ahead(o, g, s, v, c, ok, p, a, sp), one, sq, am, a0, a1, A.le_trans(1n+c, Nat.add(1n+c, c), w1, A.le_add_r(1n+c, c), c2), h)
    case P.R3{+p, +y, +z} D.D3{+a, +m, +k}:
      ((sp, one), ((sq, am), (sz, mk))) = row
      three_is(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, ~pass, o, g, s, v, c, ok, f, e, w0, w1, M.lead(p, s, M.one()), a, y, m, z, k, P.in_lead(p, s), ahead(o, g, s, v, c, ok, p, a, sp), one, sq, am, sz, mk, a0, a1, c2, h)
    case P.R1{+p} D.D0{}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R1{p}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R1{+p} D.D2{+a, +b}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R1{p}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R1{+p} D.D3{+a, +b, +d}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R1{p}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R2{+p, +y} D.D0{}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R2{p, y}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R2{+p, +y} D.D1{+a}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R2{p, y}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R2{+p, +y} D.D3{+a, +b, +d}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R2{p, y}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R3{+p, +y, +z} D.D0{}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R3{p, y, z}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R3{+p, +y, +z} D.D1{+a}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R3{p, y, z}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
    case P.R3{+p, +y, +z} D.D2{+a, +b}:
      Empty.absurd(Rolled(~F, ~E, ~ps, ~tk, ~ln, ~it, ~at, ~P, ~Q, f, o, v, c, w0, w1, G.roll(load_of(it(f), P.R3{p, y, z}), nap, s, M.one(), ps(f), tk(f), ln(f), at(f, e))), M.clash(row))
