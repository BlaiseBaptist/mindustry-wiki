import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FourRuns.bend as Fo
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as C
import ./PlastOilPods.bend as P
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./Timing.bend as T

# The spore press's turn, beside the compressor.
# Written by explore/plastoil/join/join.py from explore/fluids/proof/craft.src.

def dump_same(f: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +j: G.Work) ->
    {G.dump(f, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 4n, ws, G.Moved{G.Craft{K.maker(z), [0n, 0n, a, 0n], p, turn}, j}) == G.Moved{G.Craft{K.maker(z), [0n, 0n, a, 0n], p, turn}, j} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

# After its turn the maker is a new state.
def maker_ends(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a0: Nat, +p1: U32, +t0: Nat, +a: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, five: V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, 0n, f1, 0n),
  made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(0n, z, p0, p, was, n)), way: M.Both(Q0.Rides(o1, v, r, row, low), Q0.Cool(w, k, d)), few: T.Le(Nat.add(M.len(rest), 0n), m)) ->
    P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 4n, ws, G.Moved{G.Craft{K.maker(z), [0n, 0n, a, 0n], p, turn}, G.Work{K.cellz(xc, z, a0, p1, t0, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}))):
  %Equal.sym(G.Moved, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 4n, ws, G.Moved{G.Craft{K.maker(z), [0n, 0n, a, 0n], p, turn}, G.Work{K.cellz(xc, z, a0, p1, t0, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}), G.Moved{G.Craft{K.maker(z), [0n, 0n, a, 0n], p, turn}, G.Work{K.cellz(xc, z, a0, p1, t0, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}, dump_same(fi, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, G.Work{K.cellz(xc, z, a0, p1, t0, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})) :
    P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, _))
  (Q0.St{a, p, turn, r, low, n1, n3}, (Q0.Gh{left, d, row, 0n, f1, n}, (rest, (4n <> done, ({==}, ((five, (st, (made, way))), few))))))

def fewer(+x: Nat, +m: Nat, +o: T.Le(Nat.add(x, 1n), m)) -> T.Le(Nat.add(x, 0n), m):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}], [x, m], (o, Unit{}), {==})

# ---- What the law counts ----

def did_not(+z: C.Brew, +p0: U32, +p: U32, +was: Nat, +n: Nat, o: P.Did(1n, z, p0, p, was, n)) -> P.Did(0n, z, p0, p, was, n):
  (a, b) = o
  %Equal.sym(Nat, n, was, b) : T.Le(_, Nat.add(P.seen(z, p0, p), was))
  A.le_add_l(P.seen(z, p0, p), was)

def eq_same(+x: U32) -> {U32.is_eq(x, x) == True{} : Bool}:
  M.u32_same(x)

# A full step is seen as one, whether it ends the craft or not.
def step_on(+z: C.Brew, +p: U32, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) -> {C.one_step(z, p, C.cut(z, C.stepped(z, p))) == True{} : Bool}:
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), True{}, e) : {U32.is_eq(C.cut(z, C.stepped(z, p)), M.lower(M.pick(_, C.stepped(z, p), (C.stepped(z, p) - C.full(z) : U32)), C.whole(z))) == True{} : Bool}
  eq_same(C.cut(z, C.stepped(z, p)))

def step_over(+z: C.Brew, +p: U32, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}) -> {C.one_step(z, p, C.cut(z, (C.stepped(z, p) - C.full(z) : U32))) == True{} : Bool}:
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), False{}, e) : {U32.is_eq(C.cut(z, (C.stepped(z, p) - C.full(z) : U32)), M.lower(M.pick(_, C.stepped(z, p), (C.stepped(z, p) - C.full(z) : U32)), C.whole(z))) == True{} : Bool}
  eq_same(C.cut(z, (C.stepped(z, p) - C.full(z) : U32)))

def one_more(b: Bool, +was: Nat, +e: {b == True{} : Bool}) -> T.Le(1n+was, Nat.add(M.ones(b), was)):
  match b:
    case True{}:
      A.le_refl(was)
    case False{}:
      Empty.absurd(T.Le(1n+was, was), A.false_true(e))

# A tick at work that doesn't end the craft counts for the mixer only.
def did_on(t: Bool, +z: C.Brew, +m: {C.by_tick(z) == t : Bool}, +p0: U32, +p: U32, +was: Nat, +n: Nat, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, o: P.Did(1n, z, p0, p, was, n)) ->
    P.Did(0n, z, p0, C.cut(z, C.stepped(z, p)), was, Nat.add(M.ones(t), n)):
  match t:
    case False{}:
      (a, b) = o
      %Equal.sym(Nat, n, was, b) : T.Le(_, Nat.add(P.seen(z, p0, C.cut(z, C.stepped(z, p))), was))
      A.le_add_l(P.seen(z, p0, C.cut(z, C.stepped(z, p))), was)
    case True{}:
      (a, b) = o
      %Equal.sym(Nat, n, was, b) : T.Le(1n+_, Nat.add(P.seen(z, p0, C.cut(z, C.stepped(z, p))), was))
      %a : T.Le(1n+was, Nat.add(P.seen(z, _, C.cut(z, C.stepped(z, p))), was))
      %Equal.sym(Bool, C.by_tick(z), True{}, m) : T.Le(1n+was, Nat.add(M.ones(P.seen_as(_, z, p, C.cut(z, C.stepped(z, p)))), was))
      one_more(C.one_step(z, p, C.cut(z, C.stepped(z, p))), was, step_on(z, p, e))

# The end of a craft counts for all.
def seen_over(t: Bool, +z: C.Brew, +p: U32, +low: T.Under(p, C.full(z)), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}) -> {P.seen_as(t, z, p, C.cut(z, (C.stepped(z, p) - C.full(z) : U32))) == True{} : Bool}:
  match t:
    case False{}:
      C.falls(z, p, low, e)
    case True{}:
      step_over(z, p, e)

def did_over(+z: C.Brew, +p0: U32, +p: U32, +was: Nat, +n: Nat, +low: T.Under(p, C.full(z)), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}, o: P.Did(1n, z, p0, p, was, n)) -> P.Did(0n, z, p0, C.cut(z, (C.stepped(z, p) - C.full(z) : U32)), was, 1n+n):
  (a, b) = o
  %Equal.sym(Nat, n, was, b) : T.Le(1n+_, Nat.add(P.seen(z, p0, C.cut(z, (C.stepped(z, p) - C.full(z) : U32))), was))
  %a : T.Le(1n+was, Nat.add(P.seen(z, _, C.cut(z, (C.stepped(z, p) - C.full(z) : U32))), was))
  one_more(P.seen_as(C.by_tick(z), z, p, C.cut(z, (C.stepped(z, p) - C.full(z) : U32))), was, seen_over(C.by_tick(z), z, p, low, e))

def owes_on(t: Bool, +k: Nat, +c: Nat, +base: Nat, +left: Nat, +new: Nat, +d: Nat, +y: Nat, +n: Nat, went: C.Went(t, left, new), +less: T.Le(d, Nat.add(y, Nat.mul(1n, k))), o: P.owes(t, k, c, base, left, d, n)) -> P.owes(t, k, c, base, new, y, Nat.add(M.ones(t), n)):
  match t:
    case False{}:
      S.paid_on(k, c, base, left, new, d, y, n, less, (%went : T.Le(Nat.add(Nat.mul(1n, k), Nat.mul(new, k)), Nat.mul(_, k)); T.lin(T.Claim{T.Plus{T.Times{1n, T.V{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{1n}}}, [], [k, Nat.mul(new, k)], Unit{}, {==})), o)
    case True{}:
      S.spent_on(k, base, d, y, n, less, o)

def owes_over(t: Bool, +k: Nat, +c: Nat, +base: Nat, +left: Nat, +d: Nat, +y: Nat, +n: Nat, +less: T.Le(d, Nat.add(y, Nat.mul(C.Ends(t, left), k))), o: P.owes(t, k, c, base, left, d, n)) -> P.owes(t, k, c, base, c, y, 1n+n):
  match t:
    case False{}:
      S.paid_over(k, c, base, left, d, y, n, less, o)
    case True{}:
      S.spent_on(k, base, d, y, n, less, o)

def on_sum(+k: Nat, +left: Nat, +new: Nat, +o: T.Le(left, 1n+new)) -> T.Le(Nat.mul(left, k), Nat.add(Nat.mul(new, k), Nat.mul(1n, k))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{1n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [Nat.mul(left, k), Nat.mul(new, k), k], (A.mul_le_mul_r(left, 1n+new, k, o), Unit{}), {==})

# ---- A craft in work ----


def goes_on(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +five: V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), +st: S.Stock(k, C.span(z), E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n), +owes: P.Owes(z, k, base, left, d, n), +wound: C.Wound(z, left, p), +did: P.Did(1n, z, p0, p, was, n), +ride: Q0.Rides(o1, v, r, row, low), +few: T.Le(Nat.add(M.len(rest), 1n), m),
  next: M.Both(C.Went(C.by_tick(z), left, A.pred(left)), C.Wound(z, A.pred(left), C.cut(z, C.stepped(z, p)))), work: S.Worked(k, C.span(z), E, h, g, l, 1n+b, A.pred(left), d, row, f1, Nat.mul(1n, k))) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.Moved{G.Craft{K.maker(z), [0n, 0n, 1n+b, 0n], C.cut(z, C.stepped(z, p)), turn}, G.Work{K.cellz(xc, z, 1n+b, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}))):
  (went, wound2) = next
  (+y, more) = work
  (+two, more2) = more
  (+less, both) = more2
  (kept, st2) = both
  maker_ends(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+b, p, turn, 1n+b, C.cut(z, C.stepped(z, p)), turn, r, low, n1, n3, A.pred(left), y, two, f1, Nat.add(M.ones(C.by_tick(z)), n), rest, done, m, five, st2,
    ((owes_on(C.by_tick(z), k, C.span(z), base, left, A.pred(left), d, y, n, went, less, owes), wound2), did_on(C.by_tick(z), z, {==}, p0, p, was, n, e, did)),
    (Q0.rides_kept(r, row, two, s, gp, o1, v, E, h, low, gear, ride, kept), Unit{}), fewer(M.len(rest), m, few))

def goes_over(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +five: V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), +st: S.Stock(k, C.span(z), E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n), +owes: P.Owes(z, k, base, left, d, n), +wound: C.Wound(z, left, p), +did: P.Did(1n, z, p0, p, was, n), +ride: Q0.Rides(o1, v, r, row, low), +few: T.Le(Nat.add(M.len(rest), 1n), m),
  +wound2: C.Wound(z, C.span(z), C.cut(z, (C.stepped(z, p) - C.full(z) : U32))), work: S.Worked(k, C.span(z), E, h, g, l, b, C.span(z), d, row, f1, Nat.mul(C.Ends(C.by_tick(z), left), k))) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.Moved{G.Craft{K.maker(z), [0n, 0n, b, 0n], C.cut(z, (C.stepped(z, p) - C.full(z) : U32)), turn}, G.Work{K.cellz(xc, z, 1n+b, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}))):
  (+y, more) = work
  (+two, more2) = more
  (+less, both) = more2
  (kept, st2) = both
  maker_ends(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+b, p, turn, b, C.cut(z, (C.stepped(z, p) - C.full(z) : U32)), turn, r, low, n1, n3, C.span(z), y, two, f1, 1n+n, rest, done, m, five, st2,
    ((owes_over(C.by_tick(z), k, C.span(z), base, left, d, y, n, less, owes), wound2), did_over(z, p0, p, was, n, C.low_of(z, left, p, wound), e, did)),
    (Q0.rides_kept(r, row, two, s, gp, o1, v, E, h, low, gear, ride, kept), Unit{}), fewer(M.len(rest), m, few))

def over_by(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +five: V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), +st: S.Stock(k, C.span(z), E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n), +owes: P.Owes(z, k, base, left, d, n), +wound: C.Wound(z, left, p), +did: P.Did(1n, z, p0, p, was, n), +ride: Q0.Rides(o1, v, r, row, low), +few: T.Le(Nat.add(M.len(rest), 1n), m),
  end: M.Both(M.Both(T.Le(left, C.Ends(C.by_tick(z), left)), T.Le(1n, C.Ends(C.by_tick(z), left))), C.Wound(z, C.span(z), C.cut(z, (C.stepped(z, p) - C.full(z) : U32))))) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.Moved{G.Craft{K.maker(z), [0n, 0n, b, 0n], C.cut(z, (C.stepped(z, p) - C.full(z) : U32)), turn}, G.Work{K.cellz(xc, z, 1n+b, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}))):
  ((most, some), wound2) = end
  goes_over(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, b, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, e, gear, sz, five, st, owes, wound, did, ride, few, wound2, S.stock_over(k, C.span(z), E, h, g, l, b, left, d, row, f1, Nat.mul(C.Ends(C.by_tick(z), left), k), sz,
    A.mul_le_mul_r(left, C.Ends(C.by_tick(z), left), k, most), A.mul_le_mul_r(1n, C.Ends(C.by_tick(z), left), k, some), st))

# ---- The maker's turn ----

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def went_sum(t: Bool, +k: Nat, +left: Nat, +new: Nat, both: C.Went(t, left, new)) -> T.Le(Nat.mul(left, k), Nat.add(Nat.mul(new, k), Nat.mul(1n, k))):
  on_sum(k, left, new, C.went_most(t, left, new, both))

def heats(c: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +ec: {U32.is_lt(C.stepped(z, p), C.full(z)) == c : Bool}, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +five: V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), +st: S.Stock(k, C.span(z), E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n), +owes: P.Owes(z, k, base, left, d, n), +wound: C.Wound(z, left, p), +did: P.Did(1n, z, p0, p, was, n), +ride: Q0.Rides(o1, v, r, row, low), +few: T.Le(Nat.add(M.len(rest), 1n), m)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.heat(c, K.maker(z), [0n, 0n, 1n+b, 0n], C.stepped(z, p), C.full(z), turn, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.Work{K.cellz(xc, z, 1n+b, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))):
  match c:
    case True{}:
      +next = {C.wound_on(z, left, p, wound, ec) : M.Both(C.Went(C.by_tick(z), left, A.pred(left)), C.Wound(z, A.pred(left), C.cut(z, C.stepped(z, p))))}
      goes_on(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, b, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, ec, gear, sz, five, st, owes, wound, did, ride, few, next, S.stock_work(k, C.span(z), E, h, g, l, b, left, d, row, f1, A.pred(left), sz,
        went_sum(C.by_tick(z), k, left, A.pred(left), T.first(C.Went(C.by_tick(z), left, A.pred(left)), C.Wound(z, A.pred(left), C.cut(z, C.stepped(z, p))), next)), st))
    case False{}:
      %Equal.sym(Nat, Nat.sub(b, 0n), b, sub_zero(b)) : P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.Moved{G.Craft{K.maker(z), [0n, 0n, _, 0n], C.cut(z, (C.stepped(z, p) - C.full(z) : U32)), turn}, G.Work{K.cellz(xc, z, 1n+b, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}})))
      over_by(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, b, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, ec, gear, sz, five, st, owes, wound, did, ride, few, C.wound_over(z, left, p, wound, ec))

def cooks(c: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +ec: {c == True{} : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +five: V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), +st: S.Stock(k, C.span(z), E, h, g, l, 1n+b, left, d, row, 1n, f1, 0n), +owes: P.Owes(z, k, base, left, d, n), +wound: C.Wound(z, left, p), +did: P.Did(1n, z, p0, p, was, n), +ride: Q0.Rides(o1, v, r, row, low), +few: T.Le(Nat.add(M.len(rest), 1n), m)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.cook(c, K.maker(z), [0n, 0n, 1n+b, 0n], p, turn, C.gain(z), C.full(z), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.Work{K.cellz(xc, z, 1n+b, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))):
  match c:
    case True{}:
      heats(U32.is_lt(C.stepped(z, p), C.full(z)), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, b, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, {==}, gear, sz, five, st, owes, wound, did, ride, few)
    case False{}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(4n, G.dump(fi, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.cook(False{}, K.maker(z), [0n, 0n, 1n+b, 0n], p, turn, C.gain(z), C.full(z), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, True{}}, 4n, ws, G.Work{K.cellz(xc, z, 1n+b, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))), A.false_true(ec))

def one_there(b: Nat) -> {(Nat.is_le(1n, 1n+b) && True{}) == True{} : Bool}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def maker_turn(w: Bool, a: Nat, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +p: U32, +turn: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +row: S.Row, +f1: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +five: V.Three(xc, hc0, hc1, hc2, rest, 4n <> done, Q0.nap1(r, n1), n3, 0n, f1), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, 1n, f1, 0n), +owes: P.Owes(z, k, base, left, d, n), +wound: C.Wound(z, left, p), +did: P.Did(1n, z, p0, p, was, n), +ride: Q0.Rides(o1, v, r, row, low), +few: T.Le(Nat.add(M.len(rest), 1n), m), +cool: Q0.Cool(w, k, d)) ->
    P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{G.Craft{K.maker(z), [0n, 0n, a, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 4n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})):
  match w a:
    case False{} +a:
      maker_ends(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, False{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, a, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, five, S.stock_cold(k, C.span(z), E, h, g, l, a, left, d, row, 1n, f1, sz, cool, st),
        ((owes, wound), did_not(z, p0, p, was, n, did)), (ride, cool), fewer(M.len(rest), m, few))
    case True{} 0n:
      maker_ends(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, True{}, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 0n, p, turn, 0n, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, five, S.stock_wait(k, C.span(z), E, h, g, l, left, d, row, 1n, f1, st),
        ((owes, wound), did_not(z, p0, p, was, n, did)), (ride, Unit{}), fewer(M.len(rest), m, few))
    case True{} 1n++b:
      cooks((Nat.is_le(1n, 1n+b) && True{}), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, s, f3, al, o1, gp, v, k, E, h, one_there(b), g, l, base, was, p0, b, p, turn, r, low, n1, n3, left, d, row, f1, n, rest, done, m, gear, sz, five, st, owes, wound, did, ride, few)
