import Base
import ./Arith.bend as A
import ./AutoBooks.bend as Bk
import ./AutoCount.bend as Co
import ./AutoDoze.bend as Dz
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoGoes.bend as Go
import ./AutoMeal.bend as Ml
import ./AutoMelt.bend as Me
import ./AutoOpen.bend as Op
import ./AutoOutlet.bend as Ou
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSell.bend as Sl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoStow.bend as Sw
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# The whole update of a smelter.

# ---- The books tell the counts ----

def left_is(+lf: Nat, +h: T.Le(lf, 39n)) -> {Nat.add(Nat.sub(39n, lf), lf) == 39n : Nat}:
  Equal.trans(Nat, Nat.add(Nat.sub(39n, lf), lf), Nat.add(lf, Nat.sub(39n, lf)), 39n, A.add_comm(Nat.sub(39n, lf), lf), A.add_sub_of_le(lf, 39n, h))

def all_num(t: M.Timing, +m0: Nat, +m1: Nat, +n: Nat, +fin: Nat, +rest: Nat, +lf: Nat, +steps: Nat, +st2: Nat, +d: Nat, +h1: T.Le(Nat.add(m0, fin), Nat.add(m1, n)), +h2: Bk.Honest(t, Nat.add(d, lf), Nat.add(rest, Nat.mul(40n, fin))), +e1: {Nat.add(steps, rest) == 39n : Nat}, +e2: {Nat.add(st2, lf) == 39n : Nat}) ->
    Bk.Honest(t, Nat.add(d, Nat.add(Nat.mul(40n, m0), steps)), Nat.add(Nat.add(Nat.mul(40n, m1), st2), Nat.mul(40n, n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{8n}, T.Plus{T.Times{40n, T.V{0n}}, T.V{6n}}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.V{7n}}, T.Times{40n, T.V{2n}}}},
        [T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{3n}}}, T.Times{40n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Claim{T.Plus{T.V{8n}, T.V{5n}}, T.Plus{T.V{4n}, T.Times{40n, T.V{3n}}}}, T.Claim{T.Plus{T.V{6n}, T.V{4n}}, T.K{39n}}, T.Claim{T.K{39n}, T.Plus{T.V{7n}, T.V{5n}}}],
        [m0, m1, n, fin, rest, lf, steps, st2, d], (A.mul_le_mul_l(40n, Nat.add(m0, fin), Nat.add(m1, n), h1), (h2, (A.le_of_eq(Nat.add(steps, rest), 39n, e1), (A.le_of_eq(39n, Nat.add(st2, lf), Equal.sym(Nat, Nat.add(st2, lf), 39n, e2)), Unit{})))), {==})

def pay_num(+m0: Nat, +m1: Nat, +n: Nat, +fin: Nat, +rest: Nat, +lf: Nat, +steps: Nat, +st2: Nat, +h1: T.Le(Nat.add(m1, n), Nat.add(m0, fin)), +h2: T.Le(Nat.add(rest, Nat.mul(40n, fin)), 1n+lf), +e1: {Nat.add(steps, rest) == 39n : Nat}, +e2: {Nat.add(st2, lf) == 39n : Nat}) ->
    T.Le(Nat.add(Nat.add(Nat.mul(40n, m1), st2), Nat.mul(40n, n)), 1n+Nat.add(Nat.mul(40n, m0), steps)):
  T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.V{7n}}, T.Times{40n, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.Times{40n, T.V{0n}}, T.V{6n}}}},
    [T.Claim{T.Times{40n, T.Plus{T.V{1n}, T.V{2n}}}, T.Times{40n, T.Plus{T.V{0n}, T.V{3n}}}}, T.Claim{T.Plus{T.V{4n}, T.Times{40n, T.V{3n}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.Plus{T.V{7n}, T.V{5n}}, T.K{39n}}, T.Claim{T.K{39n}, T.Plus{T.V{6n}, T.V{4n}}}],
    [m0, m1, n, fin, rest, lf, steps, st2], (A.mul_le_mul_l(40n, Nat.add(m1, n), Nat.add(m0, fin), h1), (h2, (A.le_of_eq(Nat.add(st2, lf), 39n, e2), (A.le_of_eq(39n, Nat.add(steps, rest), Equal.sym(Nat, Nat.add(steps, rest), 39n, e1)), Unit{})))), {==})

def one_up(+x: Nat, +l: Nat, +y: Nat, +lf: Nat, +d: Nat, +h: T.Le(Nat.add(x, l), Nat.add(y, Nat.add(lf, d)))) -> T.Le(Nat.add(x, 1n+l), Nat.add(Nat.add(y, 1n+lf), d)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}], [x, l, y, lf, d], (h, Unit{}), {==})

def one_down(+x: Nat, +l: Nat, +y: Nat, +lf: Nat, +h: T.Le(Nat.add(y, lf), Nat.add(x, l))) -> T.Le(Nat.add(y, 1n+lf), Nat.add(x, 1n+l)):
  T.lin(T.Claim{T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}], [x, l, y, lf], (h, Unit{}), {==})

def fine_is(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +clock: U32, +turn: Nat, +rest: Nat, +ready: Bool, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +steps: Nat, +d: Bool, +b: Bk.Books(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q), +ed: {k == M.ones(d) : Nat}, +e1: {Nat.add(steps, rest) == 39n : Nat}) -> Ml.Fine(t, coal, sand, made, steps, rest, a, s, m2, Nat.sub(39n, lf), lf, n, d):
  +cx = {(%ed : T.Le(Nat.add(Nat.mul(40n, coal), rest), Nat.add(Nat.mul(40n, a), Nat.add(lf, _)))
    Bk.books_cx(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b)) : T.Le(Nat.add(Nat.mul(40n, coal), rest), Nat.add(Nat.mul(40n, a), Nat.add(lf, M.ones(d))))}
  +sx = {(%ed : T.Le(Nat.add(Nat.mul(20n, sand), rest), Nat.add(Nat.mul(20n, s), Nat.add(lf, _)))
    Bk.books_sx(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b)) : T.Le(Nat.add(Nat.mul(20n, sand), rest), Nat.add(Nat.mul(20n, s), Nat.add(lf, M.ones(d))))}
  +ho = {(%ed : Bk.Honest(t, Nat.add(_, lf), Nat.add(rest, Nat.mul(40n, fin)))
    Bk.books_true(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b)) : Bk.Honest(t, Nat.add(M.ones(d), lf), Nat.add(rest, Nat.mul(40n, fin)))}
  ((one_up(Nat.mul(40n, coal), rest, Nat.mul(40n, a), lf, M.ones(d), cx), one_down(Nat.mul(40n, coal), rest, Nat.mul(40n, a), lf, Bk.books_cy(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b))),
    ((one_up(Nat.mul(20n, sand), rest, Nat.mul(20n, s), lf, M.ones(d), sx), one_down(Nat.mul(20n, sand), rest, Nat.mul(20n, s), lf, Bk.books_sy(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b))),
      all_num(t, made, m2, n, fin, rest, lf, steps, Nat.sub(39n, lf), M.ones(d), Bk.books_all(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b), ho, e1, left_is(lf, Cr.craft_most(t, lf, q, Bk.books_craft(t, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b))))))

def stall_is(d: Bool, +k: Nat, -R: Data, +ed: {k == M.ones(d) : Nat}, h: St.OneOf({k == 1n : Nat}, R)) -> St.OneOf({d == True{} : Bool}, R):
  match d h:
    case True{} x:
      Inl{{==}}
    case False{} Inr{r}:
      Inr{r}
    case False{} Inl{e}:
      Empty.absurd(St.OneOf({False{} == True{} : Bool}, R), A.false_true(A.le_of_eq(1n, 0n, Equal.trans(Nat, 1n, k, 0n, Equal.sym(Nat, k, 1n, e), ed))))

# ---- What was checked of the smelter, and its part and cells ----

def Site(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool) -> Data:
  M.Both(M.Both(Bk.Fixed(Bk.Owner{e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had}), M.Both(M.Yes(Pl.some_way(near, Pl.Opens{o, side}, S.h_parts(e), i)), M.Yes(B.has_nat(Pl.p_outs(S.h_p(e)), o)))),
    M.Both(M.Both({List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, M.Both({p == Sp.oven_part(Sp.r_t(S.h_r(e)), p) : B.Part}, {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>})),
      M.Both(M.Both(M.Yes(Sp.is_melt(c0)), {clock == Sp.clock_of(c0) : U32}), M.Both(M.Both(M.Both(T.Le(coal, 10n), T.Le(sand, 10n)), Cr.Craft(Sp.r_t(S.h_r(e)), rest, clock)), M.Both(M.Both({Nat.add(steps, rest) == 39n : Nat}, {did0 == False{} : Bool}), {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool})))))

# d: it did a step.
def Fed(+e: S.Hall, +i: Nat, +m: Nat, +ready: Bool, +coal: Nat, +sand: Nat, +xs: +List<Sp.Spot>, +n0: Nat, +top: Nat, +had: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, +List<Sp.Spot>, +zs => M.Both(Pu.Stand(e, None{}, zs, out), M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n), M.Both(M.Both(Pu.Fuel(2n+n0, 1n+top, out), T.Le(had, Sl.sold_of(out))),
    Sigma<&2, &2, Bool, +d => Ml.Eaten(Sp.r_t(S.h_r(e)), m, ready, coal, sand, xs, zs, d)>)))>

def op_some(n: Nat, +s: Nat, +le: T.Le(1n, n), h: St.OneOf({n == 0n : Nat}, T.Le(1n, s))) -> T.Le(1n, s):
  match n h:
    case n Inr{x}:
      x
    case 0n Inl{x}:
      Empty.absurd(T.Le(1n, s), A.false_true(le))
    case 1n++j Inl{x}:
      Empty.absurd(T.Le(1n, s), A.false_true(A.le_of_eq(1n+j, 0n, x)))

def quiet_is(+e: S.Hall, +i: Nat, +ys: +List<Sp.Spot>, +w: B.Work, +near: +List<B.Way>, +o: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +gears: Pu.Gears(S.h_r(e), z), +t: B.Tick, +fire: Bool, +m2: Nat, +n: Nat, +so: M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)),
  +som: M.Yes(Pl.some_way(near, Pl.Opens{o, side}, S.h_parts(e), i)), +hf: {fire == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, +st: Pu.Stand(e, Some{i}, ys, w), +op: St.OneOf({n == 0n : Nat}, T.Le(1n, Ta.open_in(ys, o))),
  why: St.OneOf({fire == False{} : Bool}, St.OneOf({m2 == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(Ov.Oven{S.h_parts(e), t, i, near}, w))))) -> Ou.Quiet(m2, Ta.open_in(ys, o)):
  match why:
    case Inl{+no}:
      Inr{Me.idle_open(e, Some{i}, ys, w, o, quick, side, fire, hf, no, st, Sw.drained(ys, o, quick, side, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, Some{i}, ys, w, st)) : M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, _, o), quick, side))
        so)))}
    case Inr{Inl{+x}}:
      Inl{x}
    case Inr{Inr{Inl{+le}}}:
      Inr{op_some(n, Ta.open_in(ys, o), le, op)}
    case Inr{Inr{Inr{+dry}}}:
      Inr{Op.open_is(e, Some{i}, ys, w, i, o, quick, side, z, gears, near, st, so, som, dry)}

def fuel_two(+k: Nat, +n: Nat, +top: Nat, w: B.Work, +le: T.Le(k, 2n), h: Pu.Fuel(Nat.add(k, n), top, w)) -> Pu.Fuel(2n+n, top, w):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      (a, c) = h
      (A.le_trans(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, S.naps(cells))), Nat.add(k, n), 2n+n, a, A.add_le_add_r(k, 2n, n, le)), c)

def stands_go(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, +w: B.Work, +ys: +List<Sp.Spot>, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +turn2: Nat, +d: Bool, +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +st: Pu.Stand(e, Some{i}, ys, w), +get: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +fu: Pu.Fuel(Nat.add(n, n0), top, w), +fit: Sp.Fit(S.h_r(e), p, Sp.Melt{False{}, d, o, g, a, s, m2, Nat.sub(39n, lf), lf}, B.Smelt{a, s, m2, q, turn2}, c0),
  +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +ep: {p == Sp.oven_part(Sp.r_t(S.h_r(e)), p) : B.Part}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +c: B.Cell, +g2: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>},
  +qu: Sp.Queue(i, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))) ->
    M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, ys, i, Sp.Melt{False{}, d, o, g, a, s, m2, Nat.sub(39n, lf), lf}), B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})), M.Both(Pu.Fuel(2n+n0, 1n+top, B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w}))))):
  (Ed.stand_end(e, ys, w, i, p, c, c0, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, Sp.Melt{False{}, d, o, g, a, s, m2, Nat.sub(39n, lf), lf}, B.Smelt{a, s, m2, q, turn2}, get, gp, go, Fi.oven_plain(Sp.r_t(S.h_r(e)), p, ep), {==}, {==}, {==}, {==}, fit, qu, st),
    (fuel_two(n, n0, 1n+top, B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w}), le, Ed.fuel_end(Nat.add(n, n0), top, w, i, c, B.Smelt{a, s, m2, q, turn2}, g2, Dz.woken(i, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), {==}, qu), fu)),
      (%Equal.sym(Nat, Sl.sold_of(B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})), Sl.sold_of(w), Sl.sold_settle(False{}, B.Smelt{a, s, m2, q, turn2}, i, w)) : T.Le(had, _)
        hv)))

# The list at the end. The old cell at i was awake.
def stands_end(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, +w: B.Work, +ys: +List<Sp.Spot>, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +turn2: Nat, +d: Bool, +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +st: Pu.Stand(e, Some{i}, ys, w), +get: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}, +fu: Pu.Fuel(Nat.add(n, n0), top, w), +fit: Sp.Fit(S.h_r(e), p, Sp.Melt{False{}, d, o, g, a, s, m2, Nat.sub(39n, lf), lf}, B.Smelt{a, s, m2, q, turn2}, c0),
  +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +ep: {p == Sp.oven_part(Sp.r_t(S.h_r(e)), p) : B.Part}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) ->
    M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, ys, i, Sp.Melt{False{}, d, o, g, a, s, m2, Nat.sub(39n, lf), lf}), B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})), M.Both(Pu.Fuel(2n+n0, 1n+top, B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w}))))):
  (+p1, r1) = fo
  (+c, r2) = r1
  (+c1, r3) = r2
  (gl, r4) = r3
  (g1, g23) = gl
  (+g2, g3) = g23
  (fit1, q1) = r4
  stands_go(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, w, ys, n, lf, k, fin, a, s, m2, q, turn2, d, le, hv, st, get, fu, fit, gp, ep, go, c, g2, q1)

def cooks_put(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +ready: Bool, +out: B.Work, +zs: +List<Sp.Spot>, +d: Bool, h: M.Both(Pu.Stand(e, None{}, zs, out), M.Both(Pu.Fuel(2n+n0, 1n+top, out), T.Le(had, Sl.sold_of(out)))), ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n),
  ea: Ml.Eaten(Sp.r_t(S.h_r(e)), m, ready, coal, sand, xs, zs, d)) -> Fed(e, i, m, ready, coal, sand, xs, n0, top, had, out):
  (st, fh) = h
  (zs, (st, (ou, (fh, (d, ea)))))

# d: it did a step.
def cooks_did(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, +w: B.Work, +ys: +List<Sp.Spot>, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +turn2: Nat, +d: Bool, +site: Site(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready), +b: Bk.Books(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q), +ed: {k == M.ones(d) : Nat}, +eq: {q == Sp.moved(d, Sp.r_t(S.h_r(e)), clock) : U32}, +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +now: Bk.Now(Bk.Owner{e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had}, n, w, ys), why: St.OneOf({fire == False{} : Bool}, St.OneOf({m2 == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(Ov.Oven{S.h_parts(e), t, i, near}, w))))) -> Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})):
  (s1, s2) = site
  (fx, s12) = s1
  (f1, f2) = fx
  (me, gs) = f1
  (f3, ev) = f2
  (+so, gears) = f3
  (som, inn) = s12
  (s3, s4) = s2
  (+gp, s11) = s3
  (+ep, go) = s11
  (s5, s6) = s4
  (mc, ck) = s5
  (s7, s8) = s6
  (s10, cr) = s7
  (+ten1, ten2) = s10
  (s9, hf) = s8
  (+e1, old) = s9
  (+st, n1) = now
  (+sum, n2) = n1
  (+get, n3) = n2
  (+op, n4) = n3
  (ou, fu) = n4
  +cf = {Bk.books_craft(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b) : Cr.Craft(Sp.r_t(S.h_r(e)), lf, q)}
  +su = {left_is(lf, Cr.craft_most(Sp.r_t(S.h_r(e)), lf, q, cf)) : {Nat.add(Nat.sub(39n, lf), lf) == 39n : Nat}}
  cooks_put(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, ready, B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w}), List.set(&2, Sp.Spot, ys, i, Sp.Melt{False{}, d, o, g, a, s, m2, Nat.sub(39n, lf), lf}), d,
    stands_end(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, w, ys, n, lf, k, fin, a, s, m2, q, turn2, d, le, hv, st, get, fu,
      (ep, ({==}, ((A.le_trans(a, coal, 10n, Bk.books_ca(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b), ten1), A.le_trans(s, sand, 10n, Bk.books_sa(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b), ten2)), (cf, (su, ((mc, (%ck : {q == Sp.moved(d, Sp.r_t(S.h_r(e)), _) : U32}
        eq)), {==})))))),
      gp, ep, go, Fi.found(e, Some{i}, ys, w, i, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, get, st)),
    Ou.outlets_end(Pl.p_outs(S.h_p(e)), ys, i, n, did0, d, o, g, coal, sand, made, steps, rest, a, s, m2, Nat.sub(39n, lf), lf, get,
      pay_num(made, m2, n, fin, rest, lf, steps, Nat.sub(39n, lf), Bk.books_out(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b), Bk.books_grow(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b), e1, su),
      quiet_is(e, i, ys, w, near, o, quick, side, z, gears, t, fire, m2, n, so, som, hf, st, op, why), ou),
    Ml.eaten_is(Sp.r_t(S.h_r(e)), m, ready, i, did0, o, g, coal, sand, made, steps, rest, a, s, m2, Nat.sub(39n, lf), lf, n, d, xs, ys, get, old, sum,
      fine_is(Sp.r_t(S.h_r(e)), coal, sand, made, clock, turn, rest, ready, n, lf, k, fin, a, s, m2, q, steps, d, b, ed, e1), stall_is(d, k, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))), ed, Bk.books_stall(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b))))

def cooks_shift(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, +w: B.Work, +ys: +List<Sp.Spot>, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +turn2: Nat, +site: Site(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready), +b: Bk.Books(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q), +le: T.Le(n, 2n), +hv: T.Le(had, Sl.sold_of(w)), +now: Bk.Now(Bk.Owner{e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had}, n, w, ys), +why: St.OneOf({fire == False{} : Bool}, St.OneOf({m2 == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(Ov.Oven{S.h_parts(e), t, i, near}, w)))),
  sh: St.OneOf(M.Both({k == 1n : Nat}, {q == T.pace(Sp.r_t(S.h_r(e)), clock) : U32}), M.Both({k == 0n : Nat}, {q == clock : U32}))) -> Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})):
  match sh:
    case Inl{x}:
      (ed, eq) = x
      cooks_did(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, w, ys, n, lf, k, fin, a, s, m2, q, turn2, True{}, site, b, ed, eq, le, hv, now, why)
    case Inr{x}:
      (ed, eq) = x
      cooks_did(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, w, ys, n, lf, k, fin, a, s, m2, q, turn2, False{}, site, b, ed, eq, le, hv, now, why)

def cooks_gives(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, +w: B.Work, +n: Nat, +lf: Nat, +k: Nat, +fin: Nat, +a: Nat, +s: Nat, +m2: Nat, +q: U32, +turn2: Nat, +site: Site(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready), +b: Bk.Books(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q), +le: T.Le(n, 2n), +why: St.OneOf({fire == False{} : Bool}, St.OneOf({m2 == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(Ov.Oven{S.h_parts(e), t, i, near}, w)))), gi: Bk.Gives(Bk.Owner{e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had}, n, w)) -> Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Smelt{a, s, m2, q, turn2}, w})):
  (fh, r) = gi
  (fx, hv) = fh
  (+ys, now) = r
  cooks_shift(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, w, ys, n, lf, k, fin, a, s, m2, q, turn2, site, b, le, hv, now, why, Bk.books_shift(Sp.r_t(S.h_r(e)), Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, n, lf, k, fin, a, s, m2, q, b))

def cooks_done(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, +site: Site(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready), r: B.Moved, x: Bk.Done(Bk.Owner{e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had}, Bk.Pot{coal, sand, made, clock, turn, rest, False{}, 0n}, ready, fire, r)) -> Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, r)):
  match r x:
    case B.Moved{B.Smelt{+a, +s, +m2, +q, +turn2}, +w} y:
      (+n, x1) = y
      (+lf, x2) = x1
      (+k, x3) = x2
      (+fin, x4) = x3
      (+b, x5) = x4
      (x6, why) = x5
      (+le, gi) = x6
      cooks_gives(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, w, n, lf, k, fin, a, s, m2, q, turn2, site, b, le, why, gi)
    case B.Moved{B.Belt{+y0, +y1, +y2}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Belt{y0, y1, y2}, w})), y)
    case B.Moved{B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Held{y0, y1, y2, y3, y4, y5, y6}, w})), y)
    case B.Moved{B.Lanes{+y0, +y1, +y2, +y3, +y4}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Lanes{y0, y1, y2, y3, y4}, w})), y)
    case B.Moved{B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}, w})), y)
    case B.Moved{B.Flips{+y0, +y1, +y2, +y3}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Flips{y0, y1, y2, y3}, w})), y)
    case B.Moved{B.Lift{+y0, +y1, +y2}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Lift{y0, y1, y2}, w})), y)
    case B.Moved{B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Tray{y0, y1, y2, y3, y4, y5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.Moved{B.Still{}, w})), y)

def craft_in(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, h: Site(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready)) -> Cr.Craft(Sp.r_t(S.h_r(e)), rest, clock):
  (s1, s2) = h
  (s3, s4) = s2
  (s5, s6) = s4
  (s7, s8) = s6
  (s10, cr) = s7
  cr

def fixed_in(+e: S.Hall, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +xs: +List<Sp.Spot>, +did0: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +m: Nat, +quick: Bool, +side: Bool, +z: Pu.Sizes, +n0: Nat, +top: Nat, +had: Nat, +p: B.Part, +c0: B.Cell, +clock: U32, +turn: Nat, +fire: Bool, +ready: Bool, h: Site(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready)) -> Bk.Fixed(Bk.Owner{e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had}):
  (s1, s2) = h
  (fx, s12) = s1
  fx

def no_worth(a: Co.Five) -> {a == Co.more_worth(Nat.mul(40n, 0n), a) : Co.Five}:
  match a:
    case Co.Five{+h, +o, +y, +d, +w}:
      %A.add_zero(w) : {Co.Five{h, o, y, d, _} == Co.Five{h, o, y, d, Nat.add(w, 0n)} : Co.Five}
      {==}

def own_of(+e: S.Hall, +xs: +List<Sp.Spot>, +o: Nat, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)) -> Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, o, 0n):
  Me.own_zero(Pl.p_outs(S.h_p(e)), xs, o, ou)

def given_none(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, +g: Nat, +h: Ta.Outlets(bs, xs, o, 0n)) -> Ta.Outlets(bs, xs, o, Ou.given(g, 0n)):
  %Equal.sym(Nat, Ou.given(g, 0n), 0n, A.mul_zero(Nat.mul(5n, g))) : Ta.Outlets(bs, xs, o, _)
  h

law cooks_is:
  for +e: S.Hall
  for +t: B.Tick
  for +i: Nat
  for +near: +List<B.Way>
  for +xs: +List<Sp.Spot>
  for +did0: Bool
  for +o: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +m: Nat
  for +quick: Bool
  for +side: Bool
  for +z: Pu.Sizes
  for +n0: Nat
  for +top: Nat
  for +had: Nat
  for +p: B.Part
  for +c0: B.Cell
  for +clock: U32
  for +turn: Nat
  for +fire: Bool
  for +ready: Bool
  for +w: B.Work
  for +site: Site(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready)
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +hv: T.Le(had, Sl.sold_of(w))
  Fed(e, i, m, ready, coal, sand, xs, n0, top, had, B.settle(i, B.dump(fire, S.h_parts(e), t, i, near, B.cook(ready, coal, sand, made, clock, turn, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), S.h_parts(e), t, i, near, w))))

def cooks_is(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, w, site, get, st, ou, fu, hv):
  cooks_done(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, site, B.dump(fire, S.h_parts(e), t, i, near, B.cook(ready, coal, sand, made, clock, turn, Cr.gain(Sp.r_t(S.h_r(e))), Cr.full(Sp.r_t(S.h_r(e))), S.h_parts(e), t, i, near, w)),
    Bk.burns(Bk.Owner{e, t, i, near, xs, Sp.Melt{True{}, did0, o, g, coal, sand, made, steps, rest}, M.Coal{}, m, o, g, quick, side, z, n0, top, had}, ready, fire, coal, sand, made, clock, turn, rest, False{}, 0n, craft_in(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, site), w,
      ((fixed_in(e, t, i, near, xs, did0, o, g, coal, sand, made, steps, rest, m, quick, side, z, n0, top, had, p, c0, clock, turn, fire, ready, site), hv), (xs, (st, (no_worth(Co.five(xs, M.Coal{}, m)), (get, (Inl{{==}}, (given_none(Pl.p_outs(S.h_p(e)), xs, o, g, own_of(e, xs, o, ou)), fu)))))))))
