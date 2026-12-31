import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./FourRuns.bend as F
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The inlet belts of the 4x2 with one kiln: when the items on a belt and the next
# one from outside must be there (Sch30), what an inlet still has to bring (K30),
# and that a visit and a feed keep both. A kiln takes one lead and one sand each
# 30 ticks, so both belts have the same schedule. Written by
# explore/metaglass/gen/gen_line.py after FourRuns.bend and OneAny.bend, from
# which what doesn't depend on the maker is taken.

def kl1() -> T.Below(0, M.one()):
  {==}

def kl2() -> F.Le(0n, 1n):
  {==}

def kl3() -> F.Le(12n, 18n):
  {==}

def kl4() -> F.Le(29n, 29n):
  {==}

def kl5() -> F.Le(29n, 53n):
  {==}

def kl6() -> F.Le(12n, 29n):
  {==}

def kl7() -> F.Le(1n, 30n):
  {==}

def kl8() -> T.Below(M.gap(), M.one()):
  {==}

# ---- A line with period 30 ----

def I30(+c: Nat, +x: Nat, +j: Nat, +d: Nat, +vs: Nat, +vb: Nat) -> Data:
  F.Le(Nat.add(Nat.add(d, 60n), vb), Nat.add(Nat.add(c, Nat.mul(30n, Nat.add(x, j))), vs))

def F30(+c: Nat, +x: Nat, +n: Nat, +tu: Nat) -> Data:
  F.Le(Nat.add(89n, tu), Nat.add(c, Nat.mul(30n, Nat.add(Nat.add(x, n), 1n))))

# c = cc + sigma, x the stock, vs and vb: the smelter and this belt were visited in this tick (0 or 1).
def Sch30(+c: Nat, +x: Nat, +vs: Nat, +vb: Nat, +tu: Nat, b: F.Pos, dl: F.Dl) -> Data:
  match b dl:
    case F.P0{} F.D0{}:
      F30(c, x, 0n, tu)
    case F.P1{+p} F.D1{+d}:
      M.Both(T.Below(p, M.one()), M.Both(F.pos(d, p), M.Both(I30(c, x, 1n, d, vs, vb), M.Both(F30(c, x, 1n, tu), F.Le(d, 53n)))))
    case F.P2{+p, +q} F.D2{+d, +e}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), M.Both(F.pos(d, p), M.Both(F.pos(e, q), M.Both(I30(c, x, 1n, d, vs, vb), M.Both(I30(c, x, 2n, e, vs, vb), M.Both(F30(c, x, 2n, tu), M.Both(F.Le(d, e), M.Both(F.Le(12n, e), M.Both(F.Le(e, 53n), F.Le(Nat.add(d, 12n), 53n)))))))))))
    case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), M.Both(T.Below(r, M.one()), M.Both(F.pos(d, p), M.Both(F.pos(e, q), M.Both(F.pos(f, r), M.Both(I30(c, x, 1n, d, vs, vb), M.Both(I30(c, x, 2n, e, vs, vb), M.Both(I30(c, x, 3n, f, vs, vb), M.Both(F30(c, x, 3n, tu), M.Both(F.Le(d, e), M.Both(F.Le(e, f), M.Both(F.Le(12n, e), M.Both(F.Le(12n, f), M.Both(F.Le(f, 53n), M.Both(F.Le(Nat.add(e, 12n), 53n), F.Le(Nat.add(d, 24n), 53n)))))))))))))))))
    case _ _:
      Empty

# After the belt's visit: new deadlines for what is left on it.
def Res30(+c: Nat, +vs: Nat, +tu: Nat, o: F.Out) -> Data:
  match o:
    case F.Out{+x, +b, +lo}:
      Sigma<&2, &2, F.Dl, dl => M.Both(Sch30(c, x, vs, 1n, tu, b, dl), F.LoF(b, dl, lo))>

def core1_30.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +d: Nat,
  +ip1: T.Below(p1, M.one()), +pp1: F.pos(A.pred(d), p1), +i1: I30(c, x, 1n, d, vs, 0n), +ff: F30(c, x, 1n, tu), +bd: F.Le(d, 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res30(c, vs, tu, F.m1(end, room, x, p1)):
  match end:
    case False{}:
      (F.D1{A.pred(d)}, ((ip1, (pp1, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (F.not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==}))))), (F.below_refl(p1), pp1)))
    case True{}:
      match room:
        case True{}:
          (F.D0{}, (T.lin(T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{0n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), kl8()))
        case False{}:
          (F.D1{A.pred(d)}, ((ip1, (pp1, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(90n, Nat.mul(9n, x))}, (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==}), Unit{})), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==}))))), (F.below_refl(p1), pp1)))

def core1_30(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +d: Nat,
  +ip: T.Below(p, M.one()), +pp: F.pos(d, p), +i1: I30(c, x, 1n, d, vs, 0n), +ff: F30(c, x, 1n, tu), +bd: F.Le(d, 53n)) -> Res30(c, vs, tu, F.mv1(x, M.lead(p, F.speed(), M.one()))):
  core1_30.at(U32.is_le(M.one(), M.lead(p, F.speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, F.speed(), M.one()), d,
    F.in_belt(M.lead(p, F.speed(), M.one()), M.lead_ok(p, F.speed(), M.one())), F.lead_far(p, A.pred(d), ip, F.pos_mono(d, 1n+A.pred(d), p, ip, F.le_succ_pred(d), pp)), i1, ff, bd, {==}, {==})

def stay2_30(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +pp1: F.pos(A.pred(d), p1), +pq: F.pos(e, q), +i1n: I30(c, x, 1n, A.pred(d), vs, 1n), +i2: I30(c, x, 2n, e, vs, 0n), +ff: F30(c, x, 2n, tu),
  +de: F.Le(d, e), +e12: F.Le(12n, e), +be: F.Le(e, 53n), +bd: F.Le(Nat.add(d, 12n), 53n)) -> Res30(c, vs, tu, F.stay2(x, p1, M.follow(q, p1, F.speed(), M.one()))):
  +iQ = {F.in_belt(M.follow(q, p1, F.speed(), M.one()), M.follow_ok(q, p1, F.speed(), M.one())) : T.Below(M.follow(q, p1, F.speed(), M.one()), M.one())}
  +pQ = {F.follow_far(q, p1, e, A.pred(d), iq, ip1, pq, pp1, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==})) : F.pos(F.mx(A.pred(e), Nat.add(12n, A.pred(d))), M.follow(q, p1, F.speed(), M.one()))}
  +le12 = {F.le_mx_r(A.pred(e), Nat.add(12n, A.pred(d))) : F.Le(Nat.add(12n, A.pred(d)), F.mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +de1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [A.pred(d), F.mx(A.pred(e), Nat.add(12n, A.pred(d)))], (le12, Unit{}), {==}) : F.Le(A.pred(d), F.mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +i2n = {F.mx_le3(A.pred(e), Nat.add(12n, A.pred(d)), 60n, 1n, Nat.add(Nat.add(c, Nat.mul(30n, Nat.add(x, 2n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(e), c, x, vs, e], (i2, (F.pred_step(e, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [e], (e12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}], [A.pred(d), c, x, vs], (i1n, Unit{}), {==})) : I30(c, x, 2n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))), vs, 1n)}
  (F.D2{A.pred(d), F.mx(A.pred(e), Nat.add(12n, A.pred(d)))}, ((ip1, (iQ, (pp1, (pQ, (i1n, (i2n, (ff, (de1, (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [F.mx(A.pred(e), Nat.add(12n, A.pred(d))), A.pred(d)], (le12, Unit{}), {==}), (F.mx_le(A.pred(e), Nat.add(12n, A.pred(d)), 53n, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(e), e], (be, (F.pred_le(e), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==})), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==}))))))))))),
    (F.low_l(p1, M.follow(q, p1, F.speed(), M.one())), (F.low_r(p1, M.follow(q, p1, F.speed(), M.one())), F.pos_low(F.mx(A.pred(e), Nat.add(12n, A.pred(d))), p1, M.follow(q, p1, F.speed(), M.one()), F.pos_mono(A.pred(d), F.mx(A.pred(e), Nat.add(12n, A.pred(d))), p1, ip1, de1, pp1), pQ)))))

def core2_30.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +pp1: F.pos(A.pred(d), p1), +pq: F.pos(e, q), +i1: I30(c, x, 1n, d, vs, 0n), +i2: I30(c, x, 2n, e, vs, 0n), +ff: F30(c, x, 2n, tu),
  +de: F.Le(d, e), +e12: F.Le(12n, e), +be: F.Le(e, 53n), +bd: F.Le(Nat.add(d, 12n), 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res30(c, vs, tu, F.m2(end, room, x, p1, q)):
  match end:
    case False{}:
      stay2_30(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (F.not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), i2, ff, de, e12, be, bd)
    case True{}:
      match room:
        case True{}:
          core1_30(c, 1n+x, vs, tu, q, e, iq, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [e, c, x, vs], (i2, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), be)
        case False{}:
          stay2_30(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(90n, Nat.mul(9n, x))}, (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==}), Unit{})), {==}), i2, ff, de, e12, be, bd)

def core2_30(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +d: Nat, +e: Nat,
  +ip: T.Below(p, M.one()), +iq: T.Below(q, M.one()), +pp: F.pos(d, p), +pq: F.pos(e, q), +i1: I30(c, x, 1n, d, vs, 0n), +i2: I30(c, x, 2n, e, vs, 0n), +ff: F30(c, x, 2n, tu),
  +de: F.Le(d, e), +e12: F.Le(12n, e), +be: F.Le(e, 53n), +bd: F.Le(Nat.add(d, 12n), 53n)) -> Res30(c, vs, tu, F.mv2(x, M.lead(p, F.speed(), M.one()), q)):
  core2_30.at(U32.is_le(M.one(), M.lead(p, F.speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, F.speed(), M.one()), q, d, e,
    F.in_belt(M.lead(p, F.speed(), M.one()), M.lead_ok(p, F.speed(), M.one())), iq, F.lead_far(p, A.pred(d), ip, F.pos_mono(d, 1n+A.pred(d), p, ip, F.le_succ_pred(d), pp)), pq, i1, i2, ff, de, e12, be, bd, {==}, {==})

def stay3_30(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp1: F.pos(A.pred(d), p1), +pq: F.pos(e, q), +pr: F.pos(f, r),
  +i1n: I30(c, x, 1n, A.pred(d), vs, 1n), +i2: I30(c, x, 2n, e, vs, 0n), +i3: I30(c, x, 3n, f, vs, 0n), +ff: F30(c, x, 3n, tu),
  +de: F.Le(d, e), +ef: F.Le(e, f), +e12: F.Le(12n, e), +f12: F.Le(12n, f), +bf: F.Le(f, 53n), +be: F.Le(Nat.add(e, 12n), 53n), +bd: F.Le(Nat.add(d, 24n), 53n)) ->
    Res30(c, vs, tu, F.stay3q(x, p1, M.follow(q, p1, F.speed(), M.one()), r)):
  +iQ = {F.in_belt(M.follow(q, p1, F.speed(), M.one()), M.follow_ok(q, p1, F.speed(), M.one())) : T.Below(M.follow(q, p1, F.speed(), M.one()), M.one())}
  +pQ = {F.follow_far(q, p1, e, A.pred(d), iq, ip1, pq, pp1, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==})) : F.pos(F.mx(A.pred(e), Nat.add(12n, A.pred(d))), M.follow(q, p1, F.speed(), M.one()))}
  +le12 = {F.le_mx_r(A.pred(e), Nat.add(12n, A.pred(d))) : F.Le(Nat.add(12n, A.pred(d)), F.mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +de1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [A.pred(d), F.mx(A.pred(e), Nat.add(12n, A.pred(d)))], (le12, Unit{}), {==}) : F.Le(A.pred(d), F.mx(A.pred(e), Nat.add(12n, A.pred(d))))}
  +i2n = {F.mx_le3(A.pred(e), Nat.add(12n, A.pred(d)), 60n, 1n, Nat.add(Nat.add(c, Nat.mul(30n, Nat.add(x, 2n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(e), c, x, vs, e], (i2, (F.pred_step(e, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [e], (e12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}], [A.pred(d), c, x, vs], (i1n, Unit{}), {==})) : I30(c, x, 2n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))), vs, 1n)}
  +be1 = {F.mx_add_le(A.pred(e), Nat.add(12n, A.pred(d)), 12n, 53n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{12n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(e), e], (be, (F.pred_le(e), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{12n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==})) : F.Le(Nat.add(F.mx(A.pred(e), Nat.add(12n, A.pred(d))), 12n), 53n)}
  +iR = {F.in_belt(M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one()), M.follow_ok(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one())) : T.Below(M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one()), M.one())}
  +pR = {F.follow_far(r, M.follow(q, p1, F.speed(), M.one()), f, F.mx(A.pred(e), Nat.add(12n, A.pred(d))), ir, iQ, pr, pQ, T.lin(T.Claim{T.V{0n}, T.K{54n}}, [T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}], [F.mx(A.pred(e), Nat.add(12n, A.pred(d)))], (be1, Unit{}), {==})) : F.pos(F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one()))}
  +lf12 = {F.le_mx_r(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))) : F.Le(Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d)))), F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))))}
  +ef1 = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.V{1n}}], [F.mx(A.pred(e), Nat.add(12n, A.pred(d))), F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d)))))], (lf12, Unit{}), {==}) : F.Le(F.mx(A.pred(e), Nat.add(12n, A.pred(d))), F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))))}
  +i3n = {F.mx_le3(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d)))), 60n, 1n, Nat.add(Nat.add(c, Nat.mul(30n, Nat.add(x, 3n))), vs),
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(f), c, x, vs, f], (i3, (F.pred_step(f, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{12n}, T.V{0n}}], [f], (f12, Unit{}), {==})), Unit{})), {==}),
      T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{12n}, T.V{0n}}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [F.mx(A.pred(e), Nat.add(12n, A.pred(d))), c, x, vs], (i2n, Unit{}), {==})) : I30(c, x, 3n, F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), vs, 1n)}
  +lo2 = {M.lower(p1, M.follow(q, p1, F.speed(), M.one())) : U32}
  (F.D3{A.pred(d), F.mx(A.pred(e), Nat.add(12n, A.pred(d))), F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d)))))}, ((ip1, (iQ, (iR, (pp1, (pQ, (pR, (i1n, (i2n, (i3n, (ff, (de1, (ef1, (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [F.mx(A.pred(e), Nat.add(12n, A.pred(d))), A.pred(d)], (le12, Unit{}), {==}), (T.lin(T.Claim{T.K{12n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.V{1n}}, T.V{0n}}], [F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), F.mx(A.pred(e), Nat.add(12n, A.pred(d)))], (lf12, Unit{}), {==}), (F.mx_le(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d)))), 53n, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(f), f], (bf, (F.pred_le(f), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}], [F.mx(A.pred(e), Nat.add(12n, A.pred(d)))], (be1, Unit{}), {==})), (be1, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==}))))))))))))))))),
    (T.below_trans(M.lower(lo2, M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one())), lo2, p1, F.low_l(lo2, M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one())), F.low_l(p1, M.follow(q, p1, F.speed(), M.one()))), (T.below_trans(M.lower(lo2, M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one())), lo2, M.follow(q, p1, F.speed(), M.one()), F.low_l(lo2, M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one())), F.low_r(p1, M.follow(q, p1, F.speed(), M.one()))), (F.low_r(lo2, M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one())), F.pos_low(F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), lo2, M.follow(r, M.follow(q, p1, F.speed(), M.one()), F.speed(), M.one()), F.pos_low(F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), p1, M.follow(q, p1, F.speed(), M.one()), F.pos_mono(A.pred(d), F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), p1, ip1, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [A.pred(d), F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), F.mx(A.pred(e), Nat.add(12n, A.pred(d)))], (de1, (ef1, Unit{})), {==}), pp1), F.pos_mono(F.mx(A.pred(e), Nat.add(12n, A.pred(d))), F.mx(A.pred(f), Nat.add(12n, F.mx(A.pred(e), Nat.add(12n, A.pred(d))))), M.follow(q, p1, F.speed(), M.one()), iQ, ef1, pQ)), pR))))))

def core3_30.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: T.Below(p1, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp1: F.pos(A.pred(d), p1), +pq: F.pos(e, q), +pr: F.pos(f, r),
  +i1: I30(c, x, 1n, d, vs, 0n), +i2: I30(c, x, 2n, e, vs, 0n), +i3: I30(c, x, 3n, f, vs, 0n), +ff: F30(c, x, 3n, tu),
  +de: F.Le(d, e), +ef: F.Le(e, f), +e12: F.Le(12n, e), +f12: F.Le(12n, f), +bf: F.Le(f, 53n), +be: F.Le(Nat.add(e, 12n), 53n), +bd: F.Le(Nat.add(d, 24n), 53n),
  +e1: {U32.is_le(M.one(), p1) == end : Bool}, +e2: {Nat.is_lt(x, 10n) == room : Bool}) -> Res30(c, vs, tu, F.m3(end, room, x, p1, q, r)):
  match end:
    case False{}:
      stay3_30(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{4n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [A.pred(d), c, x, vs, d], (i1, (F.not_end(d, p1, ip1, e1, pp1), Unit{})), {==}), i2, i3, ff, de, ef, e12, f12, bf, be, bd)
    case True{}:
      match room:
        case True{}:
          core2_30(c, 1n+x, vs, tu, q, r, e, f, iq, ir, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.V{3n}}}], [e, c, x, vs], (i2, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{2n}}}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.V{3n}}}], [f, c, x, vs], (i3, Unit{}), {==}),
            T.lin(T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{3n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), ef, f12, bf, be)
        case False{}:
          stay3_30(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{1n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.V{3n}}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{2n}}}, T.Claim{T.V{0n}, T.K{53n}}], [A.pred(d), c, x, vs], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [x], (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(30n, Nat.mul(3n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(50n, Nat.mul(5n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(70n, Nat.mul(7n, x))}, (A.le_of_lt_false(x, 10n, e2), (A.le_of_lt_false(x, 10n, e2), Unit{}))), {==}) : F.Le(90n, Nat.mul(9n, x))}, (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.Plus{T.V{1n}, T.K{24n}}, T.K{53n}}, T.Claim{T.V{0n}, T.V{1n}}], [A.pred(d), d], (bd, (F.pred_le(d), Unit{})), {==}), Unit{})), {==}), i2, i3, ff, de, ef, e12, f12, bf, be, bd)

def core3_30(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip: T.Below(p, M.one()), +iq: T.Below(q, M.one()), +ir: T.Below(r, M.one()), +pp: F.pos(d, p), +pq: F.pos(e, q), +pr: F.pos(f, r),
  +i1: I30(c, x, 1n, d, vs, 0n), +i2: I30(c, x, 2n, e, vs, 0n), +i3: I30(c, x, 3n, f, vs, 0n), +ff: F30(c, x, 3n, tu),
  +de: F.Le(d, e), +ef: F.Le(e, f), +e12: F.Le(12n, e), +f12: F.Le(12n, f), +bf: F.Le(f, 53n), +be: F.Le(Nat.add(e, 12n), 53n), +bd: F.Le(Nat.add(d, 24n), 53n)) ->
    Res30(c, vs, tu, F.mv3(x, M.lead(p, F.speed(), M.one()), q, r)):
  core3_30.at(U32.is_le(M.one(), M.lead(p, F.speed(), M.one())), Nat.is_lt(x, 10n), c, x, vs, tu, M.lead(p, F.speed(), M.one()), q, r, d, e, f,
    F.in_belt(M.lead(p, F.speed(), M.one()), M.lead_ok(p, F.speed(), M.one())), iq, ir, F.lead_far(p, A.pred(d), ip, F.pos_mono(d, 1n+A.pred(d), p, ip, F.le_succ_pred(d), pp)), pq, pr,
    i1, i2, i3, ff, de, ef, e12, f12, bf, be, bd, {==}, {==})

def visit_30(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, b: F.Pos, dl: F.Dl, +sch: Sch30(c, x, vs, 0n, tu, b, dl)) -> Res30(c, vs, tu, F.moved(x, b)):
  match b dl:
    case F.P0{} F.D0{}:
      (F.D0{}, (sch, kl8()))
    case F.P1{+p} F.D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      core1_30(c, x, vs, tu, p, d, ip, pp, i1, ff, bd)
    case F.P2{+p, +q} F.D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      core2_30(c, x, vs, tu, p, q, d, e, ip, iq, pp, pq, i1, i2, ff, de, e12, be, bd)
    case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      core3_30(c, x, vs, tu, p, q, r, d, e, f, ip, iq, ir, pp, pq, pr, i1, i2, i3, ff, de, ef, e12, f12, bf, be, bd)
    case F.P0{} F.D1{+d}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P0{})), sch)
    case F.P0{} F.D2{+d, +e}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P0{})), sch)
    case F.P0{} F.D3{+d, +e, +f}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P0{})), sch)
    case F.P1{+p} F.D0{}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P1{p})), sch)
    case F.P1{+p} F.D2{+d, +e}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P1{p})), sch)
    case F.P1{+p} F.D3{+d, +e, +f}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P1{p})), sch)
    case F.P2{+p, +q} F.D0{}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P2{p, q})), sch)
    case F.P2{+p, +q} F.D1{+d}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P2{p, q})), sch)
    case F.P2{+p, +q} F.D3{+d, +e, +f}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P2{p, q})), sch)
    case F.P3{+p, +q, +r} F.D0{}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P3{p, q, r})), sch)
    case F.P3{+p, +q, +r} F.D1{+d}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P3{p, q, r})), sch)
    case F.P3{+p, +q, +r} F.D2{+d, +e}:
      Empty.absurd(Res30(c, vs, tu, F.moved(x, F.P3{p, q, r})), sch)

# ---- The backlog and what is owed ----

# The backlog and what is owed, in units of 1 / u of an item.
def hold(level: Nat, u: Nat, g: Nat) -> Nat:
  Nat.add(Nat.mul(level, u), g)

def owe(full: Bool, +gn: Nat, +gp: Nat, came: Bool, +g: Nat) -> Nat:
  S.owed(full, R.Rate{gn, gp}, came, g)

# One item or none in a tick.
def rb(b: Bool) -> R.Rate:
  R.Rate{M.ones(b), 0n}

# With no item at hand less than one is owed.
def Low(level: Nat, +u: Nat, +h: Nat) -> Data:
  match level:
    case 0n:
      F.Le(1n+h, u)
    case 1n+l:
      Unit

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_all(+a: Nat, +b: Nat) -> F.Le(a, Nat.add(b, Nat.sub(a, b))):
  A.le_of_covers(a, Nat.add(b, Nat.sub(a, b)), S.sub_covers(a, b))

# The supply of a tick, whether an item comes or not.
def grows(came: Bool, +level: Nat, +gn: Nat, +gp: Nat, +g: Nat) ->
    F.Le(Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g))):
  match came:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}}], [gn, Nat.mul(level, 1n+gp), g, gp, Nat.sub(Nat.add(gn, g), 1n+gp)], (sub_all(Nat.add(gn, g), 1n+gp), Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [gn, Nat.mul(level, 1n+gp), g], Unit{}, {==})

# A release takes one item out of the hold.
def let_go(level: Nat, +u: Nat, +h: Nat, +has: M.Yes(Nat.is_le(1n, level))) ->
    M.Both(F.Le(u, hold(level, u, h)), F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))):
  match level:
    case 0n:
      Empty.absurd(M.Both(F.Le(u, hold(0n, u, h)), F.Le(Nat.sub(hold(0n, u, h), u), hold(Nat.sub(0n, 1n), u, h))), M.clash(has))
    case 1n+(+l):
      +le = {T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [u, Nat.mul(l, u), h], Unit{}, {==}) : F.Le(u, hold(1n+l, u, h))}
      %Equal.sym(Nat, Nat.sub(l, 0n), l, sub_none(l)) : M.Both(F.Le(u, hold(1n+l, u, h)), F.Le(Nat.sub(hold(1n+l, u, h), u), hold(_, u, h)))
      (le, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}}], [Nat.sub(hold(1n+l, u, h), u), Nat.mul(l, u), h, u], (A.le_of_eq(Nat.add(u, Nat.sub(hold(1n+l, u, h), u)), hold(1n+l, u, h), A.add_sub_of_le(u, hold(1n+l, u, h), le)), Unit{}), {==}))

# ---- What a feed does to the schedule ----

# The backlog covers the time to the next release: 30 md unit + rho unit <= 30 md level + md unit tu.
def K30(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat) -> Data:
  F.Le(Nat.add(Nat.mul(30n, Nat.mul(md, u)), Nat.mul(rho, u)), Nat.add(Nat.mul(30n, Nat.mul(md, level)), Nat.mul(Nat.mul(md, u), tu)))

def k_cast30(+md: Nat, +u: Nat, +rho: Nat, -a: Nat, -b: Nat, +tu: Nat, e: {a == b : Nat}, k: K30(md, u, rho, a, tu)) -> K30(md, u, rho, b, tu):
  %e : K30(md, u, rho, _, tu)
  k

# A tick's supply is at least a tick's demand.
def k_supply30(+md: Nat, +u: Nat, +r: Nat, +kd: Nat, +num: Nat, +level: Nat, +tu: Nat, +k: K30(md, u, r, level, tu),
  +sup: F.Le(Nat.mul(kd, u), Nat.mul(30n, Nat.mul(md, num)))) -> K30(md, u, Nat.add(r, kd), Nat.add(num, level), tu):
  T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{3n}, T.Times{30n, T.V{4n}}}, T.Times{30n, T.V{5n}}}}, T.Claim{T.Times{30n, T.Plus{T.V{5n}, T.V{4n}}}, T.Times{30n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(Nat.add(r, kd), u), Nat.mul(md, Nat.add(num, level)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, level), Nat.mul(md, num)], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.V{3n}}}, T.Times{30n, T.V{4n}}}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{5n}}, T.Plus{T.Times{30n, T.V{3n}}, T.V{2n}}}, T.Claim{T.V{6n}, T.Times{30n, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{6n}}}], [Nat.mul(md, u), Nat.mul(Nat.add(r, kd), u), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, level), Nat.mul(md, num), Nat.mul(r, u), Nat.mul(kd, u)], (k, (sup, (A.le_of_eq(Nat.mul(Nat.add(r, kd), u), Nat.add(Nat.mul(r, u), Nat.mul(kd, u)), A.add_mul(r, kd, u)), Unit{}))), {==}) : F.Le(Nat.add(Nat.mul(30n, Nat.mul(md, u)), Nat.mul(Nat.add(r, kd), u)), Nat.add(Nat.add(Nat.mul(Nat.mul(md, u), tu), Nat.mul(30n, Nat.mul(md, level))), Nat.mul(30n, Nat.mul(md, num))))}, (A.mul_le_mul_l(30n, Nat.add(Nat.mul(md, num), Nat.mul(md, level)), Nat.mul(md, Nat.add(num, level)), A.le_of_eq(Nat.add(Nat.mul(md, num), Nat.mul(md, level)), Nat.mul(md, Nat.add(num, level)), Equal.sym(Nat, Nat.mul(md, Nat.add(num, level)), Nat.add(Nat.mul(md, num), Nat.mul(md, level)), A.mul_add(md, num, level)))), Unit{})), {==})

# A release: one unit less backlog, 30 ticks more slack.
def k_round30(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat, +k: K30(md, u, rho, level, tu), +has: M.Yes(Nat.is_le(u, level))) ->
    K30(md, u, rho, Nat.sub(level, u), Nat.add(30n, tu)):
  +k2 = {k_cast30(md, u, rho, level, Nat.add(u, Nat.sub(level, u)), tu, Equal.sym(Nat, Nat.add(u, Nat.sub(level, u)), level, A.add_sub_of_le(u, level, has)), k) : K30(md, u, rho, Nat.add(u, Nat.sub(level, u)), tu)}
  T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, T.Claim{T.Times{30n, T.V{0n}}, T.V{4n}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, Nat.sub(level, u)), Nat.mul(Nat.mul(md, u), Nat.add(30n, tu)), Nat.mul(Nat.mul(md, u), 30n)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{30n, T.V{4n}}, T.V{0n}}, T.Plus{T.Times{30n, T.V{5n}}, T.V{6n}}}, T.Claim{T.Times{30n, T.V{5n}}, T.Times{30n, T.Plus{T.V{4n}, T.V{2n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{3n}}], [Nat.mul(rho, u), Nat.mul(Nat.mul(md, u), 30n), Nat.mul(md, Nat.sub(level, u)), Nat.mul(Nat.mul(md, u), Nat.add(30n, tu)), Nat.mul(md, u), Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.mul(Nat.mul(md, u), tu)], (k2, (A.mul_le_mul_l(30n, Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.add(Nat.mul(md, u), Nat.mul(md, Nat.sub(level, u))), A.le_of_eq(Nat.mul(md, Nat.add(u, Nat.sub(level, u))), Nat.add(Nat.mul(md, u), Nat.mul(md, Nat.sub(level, u))), A.mul_add(md, u, Nat.sub(level, u)))), (A.le_of_eq(Nat.add(Nat.mul(Nat.mul(md, u), 30n), Nat.mul(Nat.mul(md, u), tu)), Nat.mul(Nat.mul(md, u), Nat.add(30n, tu)), Equal.sym(Nat, Nat.mul(Nat.mul(md, u), Nat.add(30n, tu)), Nat.add(Nat.mul(Nat.mul(md, u), 30n), Nat.mul(Nat.mul(md, u), tu)), A.mul_add(Nat.mul(md, u), 30n, tu))), Unit{}))), {==}) : F.Le(Nat.add(Nat.mul(rho, u), Nat.mul(Nat.mul(md, u), 30n)), Nat.add(Nat.mul(30n, Nat.mul(md, Nat.sub(level, u))), Nat.mul(Nat.mul(md, u), Nat.add(30n, tu))))}, (A.le_of_eq(Nat.mul(30n, Nat.mul(md, u)), Nat.mul(Nat.mul(md, u), 30n), A.mul_comm(30n, Nat.mul(md, u))), Unit{})), {==})

def k_up30(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: K30(md, u, rho, level, tu)) -> K30(md, u, rho, level, F.one_up(tu)):
  match tu:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), 1n), Nat.mul(Nat.mul(md, u), 0n)], (k, (A.mul_le_mul_l(Nat.mul(md, u), 0n, 1n, kl2()), Unit{})), {==})
    case 1n+j:
      k

# A feed short of a unit still has slack: the next release is not due yet.
def k_pos30(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: K30(md, u, rho, level, tu), +lt: F.Le(1n+level, u), +md1: F.Le(1n, md)) -> F.Le(1n, tu):
  match tu:
    case 0n:
      T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.K{0n}}, T.Claim{T.K{30n}, T.Times{30n, T.V{1n}}}], [Nat.mul(rho, u), md], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{30n, T.V{2n}}, T.V{0n}}, T.Plus{T.Times{30n, T.V{3n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.Times{30n, T.Plus{T.V{1n}, T.V{3n}}}, T.Times{30n, T.V{2n}}}], [Nat.mul(rho, u), md, Nat.mul(md, u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), 0n)], (k, (A.le_of_eq(Nat.mul(Nat.mul(md, u), 0n), 0n, A.mul_zero(Nat.mul(md, u))), (A.mul_le_mul_l(30n, Nat.add(md, Nat.mul(md, level)), Nat.mul(md, u), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.V{4n}, T.V{2n}}], [md, Nat.mul(md, level), Nat.mul(md, u), Nat.mul(level, md), Nat.mul(md, 1n+level)], (A.le_of_eq(Nat.add(md, Nat.mul(level, md)), Nat.mul(md, 1n+level), Equal.sym(Nat, Nat.mul(md, 1n+level), Nat.mul(1n+level, md), A.mul_comm(md, 1n+level))), (A.le_of_eq(Nat.mul(md, level), Nat.mul(level, md), A.mul_comm(md, level)), (A.mul_le_mul_l(md, 1n+level, u, lt), Unit{}))), {==})), Unit{}))), {==}) : F.Le(Nat.add(Nat.mul(rho, u), Nat.mul(30n, md)), 0n)}, (A.mul_le_mul_l(30n, 1n, md, md1), Unit{})), {==})
    case 1n+j:
      A.zero_le(j)

# An open entrance lets every deadline drop to 18.
def repick30(+c: Nat, +x: Nat, +tu: Nat, b: F.Pos, dl: F.Dl, +lo: U32, +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +opn: T.Below(M.gap(), lo)) -> M.Both(Sch30(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl))):
  match b dl:
    case F.P0{} F.D0{}:
      (sch, Unit{})
    case F.P1{+p} F.D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      (+lp, +ld) = lof
      ((ip, (F.pos_mn(d, 18n, p, pp, F.open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [F.mn(d, 18n), c, x, d], (i1, (F.mn_le_l(d, 18n), Unit{})), {==}), (ff, T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(d, 18n)], (F.mn_le_r(d, 18n), Unit{}), {==}))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(d, 18n)], (F.mn_le_r(d, 18n), Unit{}), {==}))
    case F.P2{+p, +q} F.D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      (+lp, +l0) = lof
      (+lq, +ld) = l0
      ((ip, (iq, (F.pos_mn(d, 18n, p, pp, F.open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (F.pos_mn(e, 18n, q, pq, F.open18(q, iq, T.below_trans(M.gap(), lo, q, opn, lq))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [F.mn(d, 18n), c, x, d], (i1, (F.mn_le_l(d, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [F.mn(e, 18n), c, x, e], (i2, (F.mn_le_l(e, 18n), Unit{})), {==}), (ff, (F.le_mn(F.mn(d, 18n), e, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [F.mn(d, 18n), e, d], (F.mn_le_l(d, 18n), (de, Unit{})), {==}), F.mn_le_r(d, 18n)), (F.le_mn(12n, e, 18n, e12, kl3()), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(e, 18n)], (F.mn_le_r(e, 18n), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(d, 18n)], (F.mn_le_r(d, 18n), Unit{}), {==}))))))))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(e, 18n)], (F.mn_le_r(e, 18n), Unit{}), {==}))
    case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      (+lp, +l0) = lof
      (+lq, +l1) = l0
      (+lr, +ld) = l1
      ((ip, (iq, (ir, (F.pos_mn(d, 18n, p, pp, F.open18(p, ip, T.below_trans(M.gap(), lo, p, opn, lp))), (F.pos_mn(e, 18n, q, pq, F.open18(q, iq, T.below_trans(M.gap(), lo, q, opn, lq))), (F.pos_mn(f, 18n, r, pr, F.open18(r, ir, T.below_trans(M.gap(), lo, r, opn, lr))), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [F.mn(d, 18n), c, x, d], (i1, (F.mn_le_l(d, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [F.mn(e, 18n), c, x, e], (i2, (F.mn_le_l(e, 18n), Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{3n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{0n}}}, T.Claim{T.V{0n}, T.V{3n}}], [F.mn(f, 18n), c, x, f], (i3, (F.mn_le_l(f, 18n), Unit{})), {==}), (ff, (F.le_mn(F.mn(d, 18n), e, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [F.mn(d, 18n), e, d], (F.mn_le_l(d, 18n), (de, Unit{})), {==}), F.mn_le_r(d, 18n)), (F.le_mn(F.mn(e, 18n), f, 18n, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.V{1n}}], [F.mn(e, 18n), f, e], (F.mn_le_l(e, 18n), (ef, Unit{})), {==}), F.mn_le_r(e, 18n)), (F.le_mn(12n, e, 18n, e12, kl3()), (F.le_mn(12n, f, 18n, f12, kl3()), (T.lin(T.Claim{T.V{0n}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(f, 18n)], (F.mn_le_r(f, 18n), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(e, 18n)], (F.mn_le_r(e, 18n), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(d, 18n)], (F.mn_le_r(d, 18n), Unit{}), {==}))))))))))))))))), T.lin(T.Claim{T.V{0n}, T.K{29n}}, [T.Claim{T.V{0n}, T.K{18n}}], [F.mn(f, 18n)], (F.mn_le_r(f, 18n), Unit{}), {==}))
    case F.P0{} F.D1{+d}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P0{}, F.cut(F.D1{d})), F.Last29(F.cut(F.D1{d}))), sch)
    case F.P0{} F.D2{+d, +e}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P0{}, F.cut(F.D2{d, e})), F.Last29(F.cut(F.D2{d, e}))), sch)
    case F.P0{} F.D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P0{}, F.cut(F.D3{d, e, f})), F.Last29(F.cut(F.D3{d, e, f}))), sch)
    case F.P1{+p} F.D0{}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P1{p}, F.cut(F.D0{})), F.Last29(F.cut(F.D0{}))), sch)
    case F.P1{+p} F.D2{+d, +e}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P1{p}, F.cut(F.D2{d, e})), F.Last29(F.cut(F.D2{d, e}))), sch)
    case F.P1{+p} F.D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P1{p}, F.cut(F.D3{d, e, f})), F.Last29(F.cut(F.D3{d, e, f}))), sch)
    case F.P2{+p, +q} F.D0{}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P2{p, q}, F.cut(F.D0{})), F.Last29(F.cut(F.D0{}))), sch)
    case F.P2{+p, +q} F.D1{+d}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P2{p, q}, F.cut(F.D1{d})), F.Last29(F.cut(F.D1{d}))), sch)
    case F.P2{+p, +q} F.D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P2{p, q}, F.cut(F.D3{d, e, f})), F.Last29(F.cut(F.D3{d, e, f}))), sch)
    case F.P3{+p, +q, +r} F.D0{}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P3{p, q, r}, F.cut(F.D0{})), F.Last29(F.cut(F.D0{}))), sch)
    case F.P3{+p, +q, +r} F.D1{+d}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P3{p, q, r}, F.cut(F.D1{d})), F.Last29(F.cut(F.D1{d}))), sch)
    case F.P3{+p, +q, +r} F.D2{+d, +e}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, tu, F.P3{p, q, r}, F.cut(F.D2{d, e})), F.Last29(F.cut(F.D2{d, e}))), sch)

# A new item at the entrance, due in 29 visits; the next release is 30 ticks further away.
def add30(+c: Nat, +x: Nat, +tu: Nat, b: F.Pos, dl: F.Dl, +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +l29: F.Last29(dl), +room: M.Yes(F.can3(True{}, b))) -> M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl))):
  match b dl:
    case F.P0{} F.D0{}:
      ((kl1(), (F.pos_new(), (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.V{1n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.K{89n}, T.V{2n}}, T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}}}}], [c, x, tu], (sch, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{89n}, T.Plus{T.K{30n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}}}}], [tu, c, x], (sch, Unit{}), {==}), kl5())))), kl4())
    case F.P1{+p} F.D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      ((ip, (kl1(), (pp, (F.pos_new(), (i1, (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.V{1n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.K{89n}, T.V{2n}}, T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.K{1n}}, T.K{1n}}}}}], [c, x, tu], (ff, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{89n}, T.Plus{T.K{30n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), (l29, (kl6(), (kl5(), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{29n}}], [d], (l29, Unit{}), {==}))))))))))), kl4())
    case F.P2{+p, +q} F.D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      ((ip, (iq, (kl1(), (pp, (pq, (F.pos_new(), (i1, (i2, (T.lin(T.Claim{T.Plus{T.Plus{T.K{29n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.V{1n}, T.K{3n}}}}, T.K{0n}}}, [], [c, x], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{89n}, T.Plus{T.K{30n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{3n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}], [tu, c, x], (ff, Unit{}), {==}), (de, (l29, (e12, (kl6(), (kl5(), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.K{53n}}, [T.Claim{T.V{0n}, T.K{29n}}], [e], (l29, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{24n}}, T.K{53n}}, [T.Claim{T.V{1n}, T.K{29n}}, T.Claim{T.V{0n}, T.V{1n}}], [d, e], (l29, (de, Unit{})), {==}))))))))))))))))), kl4())
    case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P3{p, q, r}), F.snoc29(F.D3{d, e, f})), F.Last29(F.snoc29(F.D3{d, e, f}))), M.clash(room))
    case F.P0{} F.D1{+d}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P0{}), F.snoc29(F.D1{d})), F.Last29(F.snoc29(F.D1{d}))), sch)
    case F.P0{} F.D2{+d, +e}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P0{}), F.snoc29(F.D2{d, e})), F.Last29(F.snoc29(F.D2{d, e}))), sch)
    case F.P0{} F.D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P0{}), F.snoc29(F.D3{d, e, f})), F.Last29(F.snoc29(F.D3{d, e, f}))), sch)
    case F.P1{+p} F.D0{}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P1{p}), F.snoc29(F.D0{})), F.Last29(F.snoc29(F.D0{}))), sch)
    case F.P1{+p} F.D2{+d, +e}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P1{p}), F.snoc29(F.D2{d, e})), F.Last29(F.snoc29(F.D2{d, e}))), sch)
    case F.P1{+p} F.D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P1{p}), F.snoc29(F.D3{d, e, f})), F.Last29(F.snoc29(F.D3{d, e, f}))), sch)
    case F.P2{+p, +q} F.D0{}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P2{p, q}), F.snoc29(F.D0{})), F.Last29(F.snoc29(F.D0{}))), sch)
    case F.P2{+p, +q} F.D1{+d}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P2{p, q}), F.snoc29(F.D1{d})), F.Last29(F.snoc29(F.D1{d}))), sch)
    case F.P2{+p, +q} F.D3{+d, +e, +f}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P2{p, q}), F.snoc29(F.D3{d, e, f})), F.Last29(F.snoc29(F.D3{d, e, f}))), sch)
    case F.P3{+p, +q, +r} F.D0{}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P3{p, q, r}), F.snoc29(F.D0{})), F.Last29(F.snoc29(F.D0{}))), sch)
    case F.P3{+p, +q, +r} F.D1{+d}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P3{p, q, r}), F.snoc29(F.D1{d})), F.Last29(F.snoc29(F.D1{d}))), sch)
    case F.P3{+p, +q, +r} F.D2{+d, +e}:
      Empty.absurd(M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(F.P3{p, q, r}), F.snoc29(F.D2{d, e})), F.Last29(F.snoc29(F.D2{d, e}))), sch)

# A shut entrance: the last item is at least 18 visits from the end, which leaves a tick of slack.
def shut30(tu: Nat, +c: Nat, +x: Nat, b: F.Pos, dl: F.Dl, +lo: U32, +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +shut: M.No(U32.is_le(M.gap(), lo))) -> Sch30(c, x, 0n, 0n, F.one_up(tu), b, dl):
  match tu:
    case 1n+j:
      sch
    case 0n:
      match b dl:
        case F.P0{} F.D0{}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P0{}, F.D0{}), F.yes_no(U32.is_le(M.gap(), lo), lof, shut))
        case F.P1{+p} F.D1{+d}:
          (+ip, +r0) = sch
          (+pp, +r1) = r0
          (+i1, +r2) = r1
          (+ff, +bd) = r2
          (+lp, +ld) = lof
          (ip, (pp, (i1, (T.lin(T.Claim{T.Plus{T.K{89n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.V{1n}, T.K{1n}}}}, T.K{0n}}}], [c, x, d], (i1, Unit{}), {==}), bd))))
        case F.P2{+p, +q} F.D2{+d, +e}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+pp, +r2) = r1
          (+pq, +r3) = r2
          (+i1, +r4) = r3
          (+i2, +r5) = r4
          (+ff, +r6) = r5
          (+de, +r7) = r6
          (+e12, +r8) = r7
          (+be, +bd) = r8
          (+lp, +l0) = lof
          (+lq, +ld) = l0
          (ip, (iq, (pp, (pq, (i1, (i2, (T.lin(T.Claim{T.Plus{T.K{89n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.K{2n}}, T.K{1n}}}}}, [], [c, x], Unit{}, {==}), (de, (e12, (be, bd))))))))))
        case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+ir, +r2) = r1
          (+pp, +r3) = r2
          (+pq, +r4) = r3
          (+pr, +r5) = r4
          (+i1, +r6) = r5
          (+i2, +r7) = r6
          (+i3, +r8) = r7
          (+ff, +r9) = r8
          (+de, +r10) = r9
          (+ef, +r11) = r10
          (+e12, +r12) = r11
          (+f12, +r13) = r12
          (+bf, +r14) = r13
          (+be, +bd) = r14
          (+lp, +l0) = lof
          (+lq, +l1) = l0
          (+lr, +ld) = l1
          (ip, (iq, (ir, (pp, (pq, (pr, (i1, (i2, (i3, (T.lin(T.Claim{T.Plus{T.K{89n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.K{3n}}, T.K{1n}}}}}, [], [c, x], Unit{}, {==}), (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
        case F.P0{} F.D1{+d}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P0{}, F.D1{d}), sch)
        case F.P0{} F.D2{+d, +e}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P0{}, F.D2{d, e}), sch)
        case F.P0{} F.D3{+d, +e, +f}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P0{}, F.D3{d, e, f}), sch)
        case F.P1{+p} F.D0{}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P1{p}, F.D0{}), sch)
        case F.P1{+p} F.D2{+d, +e}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P1{p}, F.D2{d, e}), sch)
        case F.P1{+p} F.D3{+d, +e, +f}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P1{p}, F.D3{d, e, f}), sch)
        case F.P2{+p, +q} F.D0{}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P2{p, q}, F.D0{}), sch)
        case F.P2{+p, +q} F.D1{+d}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P2{p, q}, F.D1{d}), sch)
        case F.P2{+p, +q} F.D3{+d, +e, +f}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P2{p, q}, F.D3{d, e, f}), sch)
        case F.P3{+p, +q, +r} F.D0{}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P3{p, q, r}, F.D0{}), sch)
        case F.P3{+p, +q, +r} F.D1{+d}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P3{p, q, r}, F.D1{d}), sch)
        case F.P3{+p, +q, +r} F.D2{+d, +e}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P3{p, q, r}, F.D2{d, e}), sch)

# A full belt: the same from the third item, at least 12 visits from the end.
def full30(tu: Nat, +c: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, dl: F.Dl, +sch: Sch30(c, x, 0n, 0n, tu, F.P3{p, q, r}, dl)) -> Sch30(c, x, 0n, 0n, F.one_up(tu), F.P3{p, q, r}, dl):
  match tu:
    case 1n+j:
      sch
    case 0n:
      match dl:
        case F.D3{+d, +e, +f}:
          (+ip, +r0) = sch
          (+iq, +r1) = r0
          (+ir, +r2) = r1
          (+pp, +r3) = r2
          (+pq, +r4) = r3
          (+pr, +r5) = r4
          (+i1, +r6) = r5
          (+i2, +r7) = r6
          (+i3, +r8) = r7
          (+ff, +r9) = r8
          (+de, +r10) = r9
          (+ef, +r11) = r10
          (+e12, +r12) = r11
          (+f12, +r13) = r12
          (+bf, +r14) = r13
          (+be, +bd) = r14
          (ip, (iq, (ir, (pp, (pq, (pr, (i1, (i2, (i3, (T.lin(T.Claim{T.Plus{T.K{89n}, T.K{1n}}, T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.K{3n}}, T.K{1n}}}}}, [], [c, x], Unit{}, {==}), (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
        case F.D0{}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P3{p, q, r}, F.D0{}), sch)
        case F.D1{+d}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P3{p, q, r}, F.D1{d}), sch)
        case F.D2{+d, +e}:
          Empty.absurd(Sch30(c, x, 0n, 0n, 1n, F.P3{p, q, r}, F.D2{d, e}), sch)

# ---- The backlog of an inlet ----

# More hold is as good.
def k_more30(+md: Nat, +u: Nat, +rho: Nat, +a: Nat, +b: Nat, +tu: Nat, +le: F.Le(a, b), +k: K30(md, u, rho, a, tu)) -> K30(md, u, rho, b, tu):
  T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{4n}}, T.V{3n}}}, T.Claim{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, b), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, a)], (k, (A.mul_le_mul_l(30n, Nat.mul(md, a), Nat.mul(md, b), A.mul_le_mul_l(md, a, b, le)), Unit{})), {==})

# Five items cover more than a tick ever needs.
def k_five30(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +five: F.Le(5n, level), +rho2: F.Le(rho, Nat.add(md, md))) -> K30(md, u, rho, hold(level, u, h), tu):
  +lv = {A.le_trans(Nat.add(u, u), Nat.mul(5n, u), hold(level, u, h),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}}}}}, [], [u], Unit{}, {==}),
    A.le_trans(Nat.mul(5n, u), Nat.mul(level, u), hold(level, u, h), A.mul_le_mul_r(5n, level, u, five), A.le_add_r(Nat.mul(level, u), h))) : F.Le(Nat.add(u, u), hold(level, u, h))}
  T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{0n}, T.V{0n}}}, T.Claim{T.Times{30n, T.Plus{T.V{0n}, T.V{0n}}}, T.Times{30n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, hold(level, u, h)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(Nat.add(md, md), u)], (A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2), (A.le_of_eq(Nat.mul(Nat.add(md, md), u), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.add_mul(md, md, u)), (A.mul_le_mul_l(30n, Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, hold(level, u, h)), A.le_trans(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Nat.mul(md, hold(level, u, h)), A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Equal.sym(Nat, Nat.mul(md, Nat.add(u, u)), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), hold(level, u, h), lv))), Unit{}))), {==})

def k_cut30(c: Bool, +md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +k: K30(md, u, rho, hold(level, u, h), tu), +rho2: F.Le(rho, Nat.add(md, md))) ->
    K30(md, u, rho, hold(F.pk(c, level, 5n), u, h), tu):
  match c:
    case True{}:
      k
    case False{}:
      k_five30(md, u, rho, 5n, h, tu, {==}, rho2)

# A full inlet owes nothing after the tick.
def own30(c: Bool, +md: Nat, +gn: Nat, +gp: Nat, +rho: Nat, +level: Nat, +tu: Nat, +came: Bool, +g: Nat, +e: {Nat.is_le(5n, level) == c : Bool},
  +k: K30(md, 1n+gp, rho, hold(level, 1n+gp, owe(False{}, gn, gp, came, g)), tu), +rho2: F.Le(rho, Nat.add(md, md))) ->
    K30(md, 1n+gp, rho, hold(level, 1n+gp, owe(c, gn, gp, came, g)), tu):
  match c:
    case True{}:
      k_five30(md, 1n+gp, rho, level, 0n, tu, e, rho2)
    case False{}:
      k

# With no item at hand the next one is not due yet.
def k_wait30(level: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +tu: Nat, +none: M.No(Nat.is_le(1n, level)), +low: Low(level, u, h), +k: K30(md, u, rho, hold(level, u, h), tu), +md1: F.Le(1n, md)) -> F.Le(1n, tu):
  match level:
    case 0n:
      k_pos30(md, u, rho, h, tu, k, low, md1)
    case 1n+(+l):
      Empty.absurd(F.Le(1n, tu), F.yes_no(Nat.is_le(1n, 1n+l), A.zero_le(l), none))

def k_tick30(+md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat, +tu: Nat, +kk: K30(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +sup: F.Le(Nat.mul(kd, 1n+gp), Nat.mul(30n, Nat.mul(md, gn)))) ->
    K30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu):
  k_more30(md, 1n+gp, Nat.add(rc, kd), Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, grows(came, level, gn, gp, g),
    k_supply30(md, 1n+gp, rc, kd, gn, hold(level, 1n+gp, g), tu, kk, sup))

# ---- The feed of belt 1 ----

# Between the rounds of a feed (tu and dl are picked by the proof).
def FI1(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(Sch30(c, x, 0n, 0n, tu, b, dl), M.Both(F.Last29(dl), M.Both(K30(md, u, rho, hold(level, u, h), tu), M.Both(F.Le(q, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, n, na, nb))))))>>

# After the feed.
def FO1(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(Sch30(c, x, 0n, 0n, tu, b, dl), M.Both(K30(md, u, rho, hold(level, u, h), tu), M.Both(F.Le(1n, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, n, na, nb)))))>>

def rel1(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(1n, level)), +room: M.Yes(F.can3(True{}, b)), +le: F.Le(q1, 30n), +fi: FI1(q0, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) ->
    FI1(q1, c, x, md, u, h, rho, done, na, nb, F.Fd{Nat.sub(level, 1n), 1n+count, F.pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), 1n, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r2) = r1
  (+l29, +r3) = r2
  (+kk, +r4) = r3
  (+ql, +r5) = r4
  (+nz, +cn) = r5
  +ad = {add30(c, x, tu, b, dl, sch, l29, room) : M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)))}
  +ad1 = {T.first(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl))}
  +ad2 = {T.second(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : F.Last29(F.snoc29(dl))}
  +lg = {let_go(level, u, h, has) : M.Both(F.Le(u, hold(level, u, h)), F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)))}
  +lg1 = {T.first(F.Le(u, hold(level, u, h)), F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : F.Le(u, hold(level, u, h))}
  +lg2 = {T.second(F.Le(u, hold(level, u, h)), F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))}
  (Nat.add(30n, tu), (F.snoc29(dl), (ad1, (ad2,
    (k_more30(md, u, rho, Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h), Nat.add(30n, tu), lg2, k_round30(md, u, rho, hold(level, u, h), tu, kk, lg1)),
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{30n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{30n}}], [q1, tu], (le, Unit{}), {==}), (F.nz_pushed(b), F.cn_push1(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn))))))))

def round1(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +le: F.Le(q, 30n), +fi: FI1(q, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI1(q, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 1n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel1(q, q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go1(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +le: F.Le(q, 30n), +fi: FI1(q, c, x, md, u, h, rho, done, na, nb, f)) -> FI1(q, c, x, md, u, h, rho, done, na, nb, F.mfill.go(rounds, 1n, True{}, 1n, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case F.Fd{+level, +count, +b, +n, +todo}:
          go1(p, q, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, count, b, n, todo), le, round1(Nat.is_le(1n, level) && F.can3(True{}, b), q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# The first round: either an item goes in, or there is none at hand.
def first1(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +free: M.Yes(F.can3(True{}, b)), +low: Low(level, u, h), +md1: F.Le(1n, md), +fi: FI1(0n, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI1(1n, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 1n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel1(0n, 1n, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), {==}, fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (l29, (kk, (k_wait30(level, md, u, h, rho, tu, F.and_no(Nat.is_le(1n, level), F.can3(True{}, b), e, free), low, kk, md1), (nz, cn)))))))

def fi_fo1(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +fi: FI1(1n, c, x, md, u, h, rho, done, na, nb, f)) -> FO1(c, x, md, u, h, rho, done, na, nb, f):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (kk, (ql, (nz, cn))))))

def cap1(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +rho2: F.Le(rho, Nat.add(md, md)), +fo: FO1(c, x, md, u, h, rho, done, na, nb, f)) -> FO1(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, f)):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+kk, +r3) = r2
      (+ql, +r4) = r3
      (+nz, +cn) = r4
      +k2 = {(%Equal.sym(Nat, Nat.min(level, 5n), F.pk(Nat.is_le(level, 5n), level, 5n), F.min_eq(level, 5n)) : K30(md, u, rho, hold(_, u, h), tu);
        k_cut30(Nat.is_le(level, 5n), md, u, rho, level, h, tu, kk, rho2)) : K30(md, u, rho, hold(Nat.min(level, 5n), u, h), tu)}
      (tu, (dl, (sch, (k2, (ql, (nz, cn))))))

# An open entrance with room: the items go in.
def feed_open1(+c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: K30(md, u, rho, hold(level, u, h), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, n, na, nb),
  +low: Low(level, u, h), +md1: F.Le(1n, md), +rho2: F.Le(rho, Nat.add(md, md)), +free: M.Yes(F.can3(True{}, b))) ->
    FO1(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, F.mfill.go(5n, 1n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo)))):
  +rp = {repick30(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(Sch30(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)))}
  +rp1 = {T.first(Sch30(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : Sch30(c, x, 0n, 0n, tu, b, F.cut(dl))}
  +rp2 = {T.second(Sch30(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : F.Last29(F.cut(dl))}
  cap1(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 1n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo)), rho2,
    fi_fo1(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 1n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo)),
      go1(5n, 1n, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo), {==},
        first1(Nat.is_le(1n, level) && F.can3(True{}, b), c, x, md, u, h, rho, done, na, nb, level, 0n, b, n, todo, {==}, free, low, md1,
          (tu, (F.cut(dl), (rp1, (rp2, (kk, (A.zero_le(tu), (nz, cn))))))))))) 

def feedt1(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kt: K30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, n, na, nb),
  +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: F.Le(1n, md), +rho2: F.Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO1(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(1n, open, M.ones(came), 1n, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(F.Fd, F.mfill.go(6n, 1n, False{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, F.go_shut(6n, 1n, False{}, 1n, Nat.add(M.ones(came), level), 0n, b, n, todo, {==})) : FO1(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
      cap1(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, rho2, (F.one_up(tu), (dl, (shut30(tu, c, x, b, dl, lo, sch, lof, eo), (k_up30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))
    case True{}:
      match b:
        case F.P0{}:
          feed_open1(c, x, tu, F.P0{}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P1{+p}:
          feed_open1(c, x, tu, F.P1{p}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P2{+p, +q}:
          feed_open1(c, x, tu, F.P2{p, q}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P3{+p, +q, +r}:
          %Equal.sym(F.Fd, F.mfill.go(6n, 1n, True{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, F.go_shut(6n, 1n, True{}, 1n, Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo, {==})) : FO1(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
          cap1(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, rho2, (F.one_up(tu), (dl, (full30(tu, c, x, p, q, r, dl, sch), (k_up30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))

# The feed of belt 1 with an item or none: the schedule holds after it, with the demand of this tick added to the clock.
def feed1(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: K30(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, n, na, nb),
  +sup: F.Le(Nat.mul(kd, 1n+gp), Nat.mul(30n, Nat.mul(md, gn))), +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: F.Le(1n, md), +rho2: F.Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO1(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(1n, open, M.ones(came), 1n, level, b, n, todo)):
  feedt1(open, c, x, tu, b, dl, lo, n, todo, done, na, nb, md, gn, gp, came, g, rc, kd, level, eo, sch, lof, k_tick30(md, gn, gp, came, g, rc, kd, level, tu, kk, sup), nz, cn, low, md1, rho2)

# ---- The feed of belt 2 ----

# Between the rounds of a feed (tu and dl are picked by the proof).
def FI2(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(Sch30(c, x, 0n, 0n, tu, b, dl), M.Both(F.Last29(dl), M.Both(K30(md, u, rho, hold(level, u, h), tu), M.Both(F.Le(q, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, na, n, nb))))))>>

# After the feed.
def FO2(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(Sch30(c, x, 0n, 0n, tu, b, dl), M.Both(K30(md, u, rho, hold(level, u, h), tu), M.Both(F.Le(1n, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, na, n, nb)))))>>

def rel2(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(1n, level)), +room: M.Yes(F.can3(True{}, b)), +le: F.Le(q1, 30n), +fi: FI2(q0, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) ->
    FI2(q1, c, x, md, u, h, rho, done, na, nb, F.Fd{Nat.sub(level, 1n), 1n+count, F.pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), 2n, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r2) = r1
  (+l29, +r3) = r2
  (+kk, +r4) = r3
  (+ql, +r5) = r4
  (+nz, +cn) = r5
  +ad = {add30(c, x, tu, b, dl, sch, l29, room) : M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)))}
  +ad1 = {T.first(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl))}
  +ad2 = {T.second(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : F.Last29(F.snoc29(dl))}
  +lg = {let_go(level, u, h, has) : M.Both(F.Le(u, hold(level, u, h)), F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)))}
  +lg1 = {T.first(F.Le(u, hold(level, u, h)), F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : F.Le(u, hold(level, u, h))}
  +lg2 = {T.second(F.Le(u, hold(level, u, h)), F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : F.Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))}
  (Nat.add(30n, tu), (F.snoc29(dl), (ad1, (ad2,
    (k_more30(md, u, rho, Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h), Nat.add(30n, tu), lg2, k_round30(md, u, rho, hold(level, u, h), tu, kk, lg1)),
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{30n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{30n}}], [q1, tu], (le, Unit{}), {==}), (F.nz_pushed(b), F.cn_push2(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn))))))))

def round2(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +le: F.Le(q, 30n), +fi: FI2(q, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI2(q, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 2n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel2(q, q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go2(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +le: F.Le(q, 30n), +fi: FI2(q, c, x, md, u, h, rho, done, na, nb, f)) -> FI2(q, c, x, md, u, h, rho, done, na, nb, F.mfill.go(rounds, 2n, True{}, 1n, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case F.Fd{+level, +count, +b, +n, +todo}:
          go2(p, q, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, count, b, n, todo), le, round2(Nat.is_le(1n, level) && F.can3(True{}, b), q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# The first round: either an item goes in, or there is none at hand.
def first2(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +free: M.Yes(F.can3(True{}, b)), +low: Low(level, u, h), +md1: F.Le(1n, md), +fi: FI2(0n, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI2(1n, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 2n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel2(0n, 1n, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), {==}, fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (l29, (kk, (k_wait30(level, md, u, h, rho, tu, F.and_no(Nat.is_le(1n, level), F.can3(True{}, b), e, free), low, kk, md1), (nz, cn)))))))

def fi_fo2(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +fi: FI2(1n, c, x, md, u, h, rho, done, na, nb, f)) -> FO2(c, x, md, u, h, rho, done, na, nb, f):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (kk, (ql, (nz, cn))))))

def cap2(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +rho2: F.Le(rho, Nat.add(md, md)), +fo: FO2(c, x, md, u, h, rho, done, na, nb, f)) -> FO2(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, f)):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+kk, +r3) = r2
      (+ql, +r4) = r3
      (+nz, +cn) = r4
      +k2 = {(%Equal.sym(Nat, Nat.min(level, 5n), F.pk(Nat.is_le(level, 5n), level, 5n), F.min_eq(level, 5n)) : K30(md, u, rho, hold(_, u, h), tu);
        k_cut30(Nat.is_le(level, 5n), md, u, rho, level, h, tu, kk, rho2)) : K30(md, u, rho, hold(Nat.min(level, 5n), u, h), tu)}
      (tu, (dl, (sch, (k2, (ql, (nz, cn))))))

# An open entrance with room: the items go in.
def feed_open2(+c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: K30(md, u, rho, hold(level, u, h), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, na, n, nb),
  +low: Low(level, u, h), +md1: F.Le(1n, md), +rho2: F.Le(rho, Nat.add(md, md)), +free: M.Yes(F.can3(True{}, b))) ->
    FO2(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, F.mfill.go(5n, 2n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo)))):
  +rp = {repick30(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(Sch30(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)))}
  +rp1 = {T.first(Sch30(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : Sch30(c, x, 0n, 0n, tu, b, F.cut(dl))}
  +rp2 = {T.second(Sch30(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : F.Last29(F.cut(dl))}
  cap2(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 2n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo)), rho2,
    fi_fo2(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 2n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo)),
      go2(5n, 1n, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo), {==},
        first2(Nat.is_le(1n, level) && F.can3(True{}, b), c, x, md, u, h, rho, done, na, nb, level, 0n, b, n, todo, {==}, free, low, md1,
          (tu, (F.cut(dl), (rp1, (rp2, (kk, (A.zero_le(tu), (nz, cn))))))))))) 

def feedt2(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kt: K30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, na, n, nb),
  +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: F.Le(1n, md), +rho2: F.Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO2(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(2n, open, M.ones(came), 1n, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(F.Fd, F.mfill.go(6n, 2n, False{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, F.go_shut(6n, 2n, False{}, 1n, Nat.add(M.ones(came), level), 0n, b, n, todo, {==})) : FO2(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
      cap2(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, rho2, (F.one_up(tu), (dl, (shut30(tu, c, x, b, dl, lo, sch, lof, eo), (k_up30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))
    case True{}:
      match b:
        case F.P0{}:
          feed_open2(c, x, tu, F.P0{}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P1{+p}:
          feed_open2(c, x, tu, F.P1{p}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P2{+p, +q}:
          feed_open2(c, x, tu, F.P2{p, q}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P3{+p, +q, +r}:
          %Equal.sym(F.Fd, F.mfill.go(6n, 2n, True{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, F.go_shut(6n, 2n, True{}, 1n, Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo, {==})) : FO2(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
          cap2(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, rho2, (F.one_up(tu), (dl, (full30(tu, c, x, p, q, r, dl, sch), (k_up30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))

# The feed of belt 2 with an item or none: the schedule holds after it, with the demand of this tick added to the clock.
def feed2(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: K30(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, na, n, nb),
  +sup: F.Le(Nat.mul(kd, 1n+gp), Nat.mul(30n, Nat.mul(md, gn))), +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: F.Le(1n, md), +rho2: F.Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO2(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(2n, open, M.ones(came), 1n, level, b, n, todo)):
  feedt2(open, c, x, tu, b, dl, lo, n, todo, done, na, nb, md, gn, gp, came, g, rc, kd, level, eo, sch, lof, k_tick30(md, gn, gp, came, g, rc, kd, level, tu, kk, sup), nz, cn, low, md1, rho2)


