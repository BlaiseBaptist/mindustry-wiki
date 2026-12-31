import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoDoze.bend as Dz
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoFuel.bend as Fu
import ./AutoGoes.bend as Go
import ./AutoLevel.bend as Le
import ./AutoPhase.bend as Ph
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoScene.bend as Sc
import ./AutoSell.bend as Sl
import ./AutoSold.bend as Sd
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTall.bend as Tl
import ./AutoTally.bend as Ta
import ./AutoTies.bend as Tz
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Ln
import ./Timing.bend as T

# A linked phase conveyor is updated: it waits, or sends an item to its end.

# ---- The sums stay ----

def level_even(+e: S.Hall, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work,
  +ec: {Ta.sum(zs, Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}) == Ta.sum(xs, Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}) : Nat}, +es: {Ta.sum(zs, Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}) == Ta.sum(xs, Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}) : Nat},
  +ey: {Ta.sum(zs, Ta.Yet{}) == Ta.sum(xs, Ta.Yet{}) : Nat}, +ed: {Ta.sum(zs, Ta.Did{}) == Ta.sum(xs, Ta.Did{}) : Nat}, +ew: {Ta.sum(zs, Ta.Worth{}) == Ta.sum(xs, Ta.Worth{}) : Nat}, +so: T.Le(Sl.sold_of(w), Sl.sold_of(out)), h: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  match v:
    case Sc.Eve{+c0, +s0, +w0}:
      Tl.tall_on(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), warm, Sc.brim_of(e, M.Coal{}), Sc.brim_of(e, M.Sand{}), c0, s0, w0, Sc.coal_of(e, xs), Sc.sand_of(e, xs), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Nat.add(Ta.sum(xs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))), Sc.coal_of(e, zs), Sc.sand_of(e, zs), Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.Did{}), Nat.add(Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(out))),
        Le.line_none(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Coal{}), Sc.coal_of(e, xs), Sc.coal_of(e, zs), Ta.sum(xs, Ta.Yet{}), ec),
        Le.line_none(Sp.r_m(S.h_r(e)), Sc.brim_of(e, M.Sand{}), Sc.sand_of(e, xs), Sc.sand_of(e, zs), Ta.sum(xs, Ta.Yet{}), es), ey, ed,
        A.add_le_add(Ta.sum(xs, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w)), Nat.mul(40n, Sl.sold_of(out)), A.le_of_eq(Ta.sum(xs, Ta.Worth{}), Ta.sum(zs, Ta.Worth{}), Equal.sym(Nat, Ta.sum(zs, Ta.Worth{}), Ta.sum(xs, Ta.Worth{}), ew)), A.mul_le_mul_l(40n, Sl.sold_of(w), Sl.sold_of(out), so)), h)

# ---- Its end ----


def Ended(+j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +y: Maybe<&2, Sp.Spot>) -> Data:
  Sigma<&2, &2, Bool, +end => Sigma<&2, &2, Nat, +k => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +h => M.Both({y == Some{Sp.Tail{end, item, k, r, h, j}} : Maybe<&2, Sp.Spot>}, T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(fresh, had, odd, Sp.is_full(k), end)), r))>>>>

def ended_go(+j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +end: Bool, +it: M.Item, +k: Nat, +r: Nat, +h: Nat, +from: Nat, +a: {it == item : M.Item}, +b: {from == j : Nat}, +le: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(fresh, had, odd, Sp.is_full(k), end)), r)) -> Ended(j, fresh, item, n, odd, had, Some{Sp.Tail{end, it, k, r, h, from}}):
  (end, (k, (r, (h, ((%a : {Some{Sp.Tail{end, it, k, r, h, from}} == Some{Sp.Tail{end, _, k, r, h, j}} : Maybe<&2, Sp.Spot>}
    %b : {Some{Sp.Tail{end, it, k, r, h, from}} == Some{Sp.Tail{end, it, k, r, h, _}} : Maybe<&2, Sp.Spot>}
    {==}), le)))))

def ended(y: Maybe<&2, Sp.Spot>, +j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, d: Sp.Drawn(j, fresh, item, n, odd, had, y)) -> Ended(j, fresh, item, n, odd, had, y):
  match y:
    case Some{Sp.Tail{+end, +it, +k, +r, +h, +from}}:
      (a, d1) = d
      (b, le) = d1
      ended_go(j, fresh, item, n, odd, had, end, it, k, r, h, from, a, b, le)
    case None{}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, None{}), d)
    case Some{Sp.Melt{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{Sp.Melt{a0, a1, a2, a3, a4, a5, a6, a7, a8}}), d)
    case Some{Sp.Head{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{Sp.Head{a0, a1, a2, a3, a4}}), d)
    case Some{Sp.Drain{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{Sp.Drain{a0, a1, a2, a3, a4}}), d)
    case Some{Sp.Idle{+a0}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{Sp.Idle{a0}}), d)
    case Some{Sp.Link{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{Sp.Link{a0, a1, a2, a3, a4, a5}}), d)
    case Some{Sp.Rest{}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{Sp.Rest{}}), d)

def is_link(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Link{fresh, item, n, odd, had, far}:
      True{}
    case o:
      False{}

# Two blocks, one a link and one not.
def two_places(q: Bool, +xs: +List<Sp.Spot>, +i: Nat, +j: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {Nat.is_eq(i, j) == q : Bool}, +gx: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, j) == Some{y} : Maybe<&2, Sp.Spot>}, +lx: {is_link(x) == True{} : Bool}, +ly: {is_link(y) == False{} : Bool}) -> M.No(Nat.is_eq(i, j)):
  match q:
    case False{}:
      e
    case True{}:
      +s = {Su.some_is(~Sp.Spot, x, y, Equal.trans(Maybe<&2, Sp.Spot>, Some{x}, List.get(&2, Sp.Spot, xs, i), Some{y}, Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, xs, i), Some{x}, gx),
        (%Equal.sym(Nat, i, j, A.eq_of_is_eq(i, j, e)) : {List.get(&2, Sp.Spot, xs, _) == Some{y} : Maybe<&2, Sp.Spot>}
          gy))) : {x == y : Sp.Spot}}
      Empty.absurd(M.No(Nat.is_eq(i, j)), A.true_false(Equal.trans(Bool, True{}, is_link(x), False{}, Equal.sym(Bool, is_link(x), True{}, lx), (%Equal.sym(Sp.Spot, x, y, s) : {is_link(_) == False{} : Bool}
        ly))))

# ---- The numbers ----

def lag_wait(odd: Bool, had: Bool, full: Bool, end: Bool, +no: M.No(odd && had)) -> T.Le(Sp.lag(False{}, True{}, odd || had, full, end), Sp.lag(True{}, had, odd, full, end)):
  match odd had full end:
    case True{} True{} True{} True{}:
      Empty.absurd(T.Le(Sp.lag(False{}, True{}, True{}, True{}, True{}), Sp.lag(True{}, True{}, True{}, True{}, True{})), A.true_false(no))
    case True{} True{} True{} False{}:
      Empty.absurd(T.Le(Sp.lag(False{}, True{}, True{}, True{}, False{}), Sp.lag(True{}, True{}, True{}, True{}, False{})), A.true_false(no))
    case True{} True{} False{} True{}:
      Empty.absurd(T.Le(Sp.lag(False{}, True{}, True{}, False{}, True{}), Sp.lag(True{}, True{}, True{}, False{}, True{})), A.true_false(no))
    case True{} True{} False{} False{}:
      Empty.absurd(T.Le(Sp.lag(False{}, True{}, True{}, False{}, False{}), Sp.lag(True{}, True{}, True{}, False{}, False{})), A.true_false(no))
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      {==}

def lag_room(b: Bool, +n: Nat, +m: Nat, +r: Nat, +le: T.Le(n, m), +h: T.Le(Sp.lag_of(b, m), r)) -> T.Le(Sp.lag_of(b, n), r):
  match b:
    case True{}:
      h
    case False{}:
      A.le_trans(n, m, r, le, h)

def lag_open(b: Bool, +n: Nat, +r: Nat, +yes: M.Yes(b)) -> T.Le(Sp.lag_of(b, n), r):
  match b:
    case True{}:
      A.zero_le(r)
    case False{}:
      Empty.absurd(T.Le(Sp.lag_of(False{}, n), r), M.clash(yes))

# With both signs up the lag was the one of a link that just sent, if the end is full.
def lag_same(full: Bool, end: Bool, +yes: M.Yes(full)) -> T.Le(Sp.lag(False{}, True{}, False{}, full, end), Sp.lag(True{}, True{}, True{}, full, end)):
  match full end:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      Empty.absurd(T.Le(Sp.lag(False{}, True{}, False{}, False{}, True{}), Sp.lag(True{}, True{}, True{}, False{}, True{})), M.clash(yes))
    case False{} False{}:
      Empty.absurd(T.Le(Sp.lag(False{}, True{}, False{}, False{}, False{}), Sp.lag(True{}, True{}, True{}, False{}, False{})), M.clash(yes))

# It counts only with power, and had an update before only then.
def counts(had: Bool, warm: Bool, +h: M.Yes(Bool.not(had) || warm)) -> {M.ones(warm && (True{} && had)) == M.ones(had) : Nat}:
  match had warm:
    case True{} True{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({M.ones(False{} && (True{} && True{})) == M.ones(True{}) : Nat}, M.clash(h))

def lit_had(had: Bool, +warm: Bool, +olds: +List<B.Cell>, +i: Nat, +c0: B.Cell, +g0: {List.get(&2, B.Cell, olds, i) == Some{c0} : Maybe<&2, B.Cell>}, +k: {had == Sp.had_of(c0) : Bool}, l: Sc.Lit(warm, olds)) -> M.Yes(Bool.not(had) || warm):
  match had l:
    case False{} +l:
      {==}
    case True{} Inl{e}:
      e
    case True{} Inr{b}:
      Empty.absurd(M.Yes(warm), A.true_false(Equal.trans(Bool, True{}, Sp.had_of(c0), False{}, k, Sc.bare_get(olds, i, c0, g0, b))))
# ---- Nothing goes ----

def far_gone(+xs: +List<Sp.Spot>, +i: Nat, +far: Nat, +y: Sp.Spot, +z: Sp.Spot, +ne: M.No(Nat.is_eq(i, far)), +gy: {List.get(&2, Sp.Spot, xs, far) == Some{z} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, y), far) == Some{z} : Maybe<&2, Sp.Spot>}:
  Equal.trans(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, y), far), List.get(&2, Sp.Spot, xs, far), Some{z}, Ta.get_other(xs, i, far, y, ne), gy)

# What the link at i asks of its end at far, once it is y.
def draws(+zs: +List<Sp.Spot>, +i: Nat, +item: M.Item, +k: Nat, +odd2: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +gz: {List.get(&2, Sp.Spot, zs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>},
  +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, odd2, Sp.is_full(k2), end)), r)) -> Sp.Tie(zs, i, Sp.Link{False{}, item, k, odd2, True{}, far}):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, far), Some{Sp.Tail{end, item, k2, r, h, i}}, gz) : Sp.Drawn(i, False{}, item, k, odd2, True{}, _)
  ({==}, ({==}, lg))

def shut_go(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +odd2: Bool, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +out: B.Work,
  +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, odd2, Sp.is_full(k2), end)), r), +ne: M.No(Nat.is_eq(i, far)),
  +cl: Ph.Closed(e, xs, i, Sp.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out)) -> Sc.After(e, B.warm_of(t), v, n, top, out):
  (List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, odd2, True{}, far}), (Ph.closed_stand(e, xs, i, Sp.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out, cl), (Ph.outlets_phase(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, i, Sp.Link{True{}, item, k, odd, had, far}, Sp.Link{False{}, item, k, odd2, True{}, far}, get, {==}, {==}, ({==}, {==}),
      draws(List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, odd2, True{}, far}), i, item, k, odd2, far, end, k2, r, h, far_gone(xs, i, far, Sp.Link{False{}, item, k, odd2, True{}, far}, Sp.Tail{end, item, k2, r, h, i}, ne, gy), lg), ou),
    (Ph.closed_fuel(e, xs, i, Sp.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out, cl), level_even(e, B.warm_of(t), v, xs, List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, odd2, True{}, far}), w, out, Ta.sum_same(xs, i, Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}, Sp.Link{True{}, item, k, odd, had, far}, Sp.Link{False{}, item, k, odd2, True{}, far}, get, {==}), Ta.sum_same(xs, i, Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}, Sp.Link{True{}, item, k, odd, had, far}, Sp.Link{False{}, item, k, odd2, True{}, far}, get, {==}), Ta.sum_same(xs, i, Ta.Yet{}, Sp.Link{True{}, item, k, odd, had, far}, Sp.Link{False{}, item, k, odd2, True{}, far}, get, {==}), Ta.sum_same(xs, i, Ta.Did{}, Sp.Link{True{}, item, k, odd, had, far}, Sp.Link{False{}, item, k, odd2, True{}, far}, get, {==}), Ta.sum_same(xs, i, Ta.Worth{}, Sp.Link{True{}, item, k, odd, had, far}, Sp.Link{False{}, item, k, odd2, True{}, far}, get, {==}), A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, Sp.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out, cl))), le)))))

def link_awake(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +fit: Sp.Fit(r, p, Sp.Link{fresh, item, n, odd, had, far}, c, c0)) -> {B.cell_asleep(c) == False{} : Bool}:
  %Equal.sym(B.Cell, c, Sp.stock_cell(item, n, M.ones(odd), had, c), Ph.link_cell(r, p, c, c0, fresh, item, n, odd, had, far, fit)) : {B.cell_asleep(_) == False{} : Bool}
  Ph.stock_wakes(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had)

def new_fit(+r: Sp.Rule, +p: B.Part, +c0: B.Cell, +item: M.Item, +k: Nat, +odd2: Bool, +far: Nat, +tk: M.Item, +tu: Nat, +low: M.No(Sp.is_melt(c0)), +ep: {p == Sp.span_part(far, p) : B.Part}, +ten: T.Le(k, 10n)) -> Sp.Fit(r, p, Sp.Link{False{}, item, k, odd2, True{}, far}, En.stock(Sp.ore(item), k, tk, tu, M.ones(odd2), True{}), c0):
  (low, ((ep, Ph.own_stock(item, k, tk, tu, M.ones(odd2), True{})), (ten, Unit{})))

# The link stays as it is and only its count changes.
def shut(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +odd2: Bool, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat,
  +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, odd2, Sp.is_full(k2), end)), r)) -> Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(odd2), True{}), w})):
  +ep = {Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit) : {p == Sp.span_part(far, p) : B.Part}}
  shut_go(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, odd2, tk, tu, end, k2, r, h, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(odd2), True{}), w}), so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lg,
    two_places(Nat.is_eq(i, far), xs, i, far, Sp.Link{True{}, item, k, odd, had, far}, Sp.Tail{end, item, k2, r, h, i}, {==}, get, gy, {==}, {==}),
    Ph.stock_close(e, xs, w, i, p, c, c0, Sp.Link{True{}, item, k, odd, had, far}, Sp.Link{False{}, item, k, odd2, True{}, far}, item, k, tk, tu, M.ones(odd2), True{}, n, top, get, gp, gc, g0,
      Ph.plain_as(p, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), ep), {==}, {==}, {==}, {==}, link_awake(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit),
      new_fit(S.h_r(e), p, c0, item, k, odd2, far, tk, tu, Ph.link_low(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), ep, Ph.link_ten(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit)), q, st, fu))

# ---- The end's door ----

def one_door(+parts: +List<B.Part>, +far: Nat, +pf: B.Part, +dir: Game.Rot, +f: B.From, +item: M.Item, +gp: {List.get(&2, B.Part, parts, far) == Some{pf} : Maybe<&2, B.Part>}, +ep: {pf == Sp.exit_part(pf) : B.Part}) ->
    {Mo.outs(3n, parts, Some{far}, B.part_at(parts, Some{far}), dir, f, item) == [Mo.Door{Some{far}, dir, f, B.part_at(parts, Some{far})}] : +List<Mo.Door>}:
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, far), Some{pf}, gp) : {Mo.outs(3n, parts, Some{far}, _, dir, f, item) == [Mo.Door{Some{far}, dir, f, _}] : +List<Mo.Door>}
  %Equal.sym(B.Part, pf, Sp.exit_part(pf), ep) : {Mo.outs(3n, parts, Some{far}, Some{_}, dir, f, item) == [Mo.Door{Some{far}, dir, f, Some{_}}] : +List<Mo.Door>}
  {==}

def exit_plain(+pf: B.Part, +ep: {pf == Sp.exit_part(pf) : B.Part}) -> M.Yes(Mo.plain(Some{pf})):
  Ph.plain_as(pf, None{}, Sp.power_of(pf), En.open3(), Sp.near_of(pf), ep)

# The end refuses what comes over the link only when it is full.
def full_end(+r0: Sp.Rule, +pf: B.Part, +cf: B.Cell, +c0: B.Cell, +end: Bool, +item: M.Item, +k2: Nat, +r: Nat, +h: Nat, +i: Nat, +dir: Game.Rot, +so: M.Yes(Co.solid(item)),
  +fit: Sp.Fit(r0, pf, Sp.Tail{end, item, k2, r, h, i}, cf, c0), +no: M.No(Mo.taker(Some{pf}, Some{cf}, dir, B.linked(i), item))) -> M.Yes(Sp.is_full(k2)):
  +a = {(%Ph.door_asks(item, None{}, Sp.power_of(pf), En.open3(), Sp.near_of(pf), k2, Sp.take_of(cf), Sp.scan_of(cf), Sp.count_of(cf), Sp.had_of(cf), dir, B.linked(i), so) : M.No(_)
    %Ph.tail_cell(r0, pf, cf, c0, end, item, k2, r, h, i, fit) : M.No(Mo.taker(Some{Sp.exit_part(pf)}, Some{_}, dir, B.linked(i), item))
    %Ph.tail_part(r0, pf, cf, c0, end, item, k2, r, h, i, fit) : M.No(Mo.taker(Some{_}, Some{cf}, dir, B.linked(i), item))
    no) : M.No(Nat.is_lt(k2, 10n) && True{})}
  %Equal.sym(Bool, Nat.is_lt(k2, 10n), False{}, Se.no_both(Nat.is_lt(k2, 10n), a)) : M.Yes(Bool.not(_))
  {==}

def full_found_in(+e: S.Hall, +v: Maybe<&2, Nat>, +w: B.Work, +i: Nat, +item: M.Item, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +dir: Game.Rot, +so: M.Yes(Co.solid(item)),
  +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item), B.cells_of(w), item)),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), far) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), far) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{end, item, k2, r, h, i}, c, c0), +q: Sp.Queue(far, Sp.Tail{end, item, k2, r, h, i}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))) ->  M.Yes(Sp.is_full(k2)):
  full_end(S.h_r(e), p, c, c0, end, item, k2, r, h, i, dir, so, fit,
    (%g2 : M.No(Mo.taker(Some{p}, _, dir, B.linked(i), item))
     %g1 : M.No(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), far), dir, B.linked(i), item))
     Pl.or_no_l(Mo.takes(B.cells_of(w), item, Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}), False{},
       (%one_door(S.h_parts(e), far, p, dir, B.linked(i), item, g1, Ph.tail_part(S.h_r(e), p, c, c0, end, item, k2, r, h, i, fit)) : M.No(Mo.any(_, B.cells_of(w), item))
         no))))

def full_found(+e: S.Hall, +v: Maybe<&2, Nat>, +w: B.Work, +i: Nat, +item: M.Item, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +dir: Game.Rot, +so: M.Yes(Co.solid(item)),
  +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item), B.cells_of(w), item)),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), far, far, Sp.Tail{end, item, k2, r, h, i}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> M.Yes(Sp.is_full(k2)):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  full_found_in(e, v, w, i, item, far, end, k2, r, h, dir, so, no, p, c, c0, g1, g2, g3, fit, q)

# ---- An item gets there ----

def lands_at_in(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +t: B.Tick, +i: Nat, +item: M.Item, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +n: Nat, +top: Nat, +dir: Game.Rot, +f: B.From, +so: M.Yes(Co.solid(item)),
  +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, v, xs, w), +fu: Pu.Fuel(n, top, w), +go: M.Yes(Mo.takes(B.cells_of(w), item, Mo.Door{Some{far}, dir, f, B.part_at(S.h_parts(e), Some{far})})),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), far) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), far) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{end, item, k2, r, h, i}, c, c0), +q: Sp.Queue(far, Sp.Tail{end, item, k2, r, h, i}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))) ->  Ph.More(e, v, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}, k2, n, top, Mo.land(Mo.Door{Some{far}, dir, f, B.part_at(S.h_parts(e), Some{far})}, item, t, w)):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), far), Some{p}, g1) : Ph.More(e, v, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}, k2, n, top, Mo.land(Mo.Door{Some{far}, dir, f, _}, item, t, w))
  Ph.tail_more(e, v, xs, w, far, p, c, c0, end, item, k2, r, h, i, dir, f, t, n, top, so, gy, g1, g2, g3, fit, q,
    (%g2 : M.Yes(Mo.taker(Some{p}, _, dir, f, item))
     %g1 : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), far), dir, f, item))
     go), st, fu)

def lands_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +t: B.Tick, +i: Nat, +item: M.Item, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +n: Nat, +top: Nat, +dir: Game.Rot, +f: B.From, +so: M.Yes(Co.solid(item)),
  +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, v, xs, w), +fu: Pu.Fuel(n, top, w), +go: M.Yes(Mo.takes(B.cells_of(w), item, Mo.Door{Some{far}, dir, f, B.part_at(S.h_parts(e), Some{far})})),
  fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), far, far, Sp.Tail{end, item, k2, r, h, i}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Ph.More(e, v, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}, k2, n, top, Mo.land(Mo.Door{Some{far}, dir, f, B.part_at(S.h_parts(e), Some{far})}, item, t, w)):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  lands_at_in(e, v, xs, w, t, i, item, far, end, k2, r, h, n, top, dir, f, so, gy, st, fu, go, p, c, c0, g1, g2, g3, fit, q)

def four_moved(+u: Nat, +a: Nat, +b: Nat, +h: Nat) -> {Nat.add(Nat.add(b, h), Nat.add(u, a)) == Nat.add(Nat.add(Nat.add(u, b), h), a) : Nat}:
  A.le_antisym(Nat.add(Nat.add(b, h), Nat.add(u, a)), Nat.add(Nat.add(Nat.add(u, b), h), a),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{1n}}}, [], [u, a, b, h], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [u, a, b, h], Unit{}, {==}))

def moved_when(b: Bool, +u: Nat, +k: Nat, +k2: Nat, +h: Nat) -> {Nat.add(Ta.when(b, Nat.add(Nat.mul(u, k2), h)), Ta.when(b, Nat.mul(u, 1n+k))) == Nat.add(Ta.when(b, Nat.add(Nat.mul(u, 1n+k2), h)), Ta.when(b, Nat.mul(u, k))) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Nat, Nat.mul(u, 1n+k), Nat.add(u, Nat.mul(u, k)), A.mul_succ(u, k)) : {Nat.add(Nat.add(Nat.mul(u, k2), h), _) == Nat.add(Nat.add(Nat.mul(u, 1n+k2), h), Nat.mul(u, k)) : Nat}
      %Equal.sym(Nat, Nat.mul(u, 1n+k2), Nat.add(u, Nat.mul(u, k2)), A.mul_succ(u, k2)) : {Nat.add(Nat.add(Nat.mul(u, k2), h), Nat.add(u, Nat.mul(u, k))) == Nat.add(Nat.add(_, h), Nat.mul(u, k)) : Nat}
      four_moved(u, Nat.mul(u, k), Nat.mul(u, k2), h)

# The link had 1 + k, its end k2: now k and 1 + k2.
def sum_moved(+m: Nat, +item: M.Item, +it: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +i: Nat) ->
    {Nat.add(Ta.val(Ta.InLine{it, m}, Sp.Tail{end, item, k2, r, h, i}), Ta.val(Ta.InLine{it, m}, Sp.Link{True{}, item, 1n+k, odd, had, far})) == Nat.add(Ta.val(Ta.InLine{it, m}, Sp.Tail{end, item, 1n+k2, r, h, i}), Ta.val(Ta.InLine{it, m}, Sp.Link{False{}, item, k, False{}, True{}, far})) : Nat}:
  moved_when(M.same_item(item, it), Nat.mul(m, Sp.worth(item)), k, k2, h)

def ore_item(item: M.Item, +so: M.Yes(Co.solid(item))) -> {En.item(Sp.ore(item)) == item : M.Item}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd({En.item(Sp.ore(M.Silicon{})) == M.Silicon{} : M.Item}, M.clash(so))

def eq_turn(i: Nat, j: Nat) -> {Nat.is_eq(i, j) == Nat.is_eq(j, i) : Bool}:
  match i j:
    case 0n 0n:
      {==}
    case 0n 1n+j:
      {==}
    case 1n+i 0n:
      {==}
    case 1n+i 1n+j:
      eq_turn(i, j)

def turn_ne(+i: Nat, +j: Nat, +ne: M.No(Nat.is_eq(i, j))) -> M.No(Nat.is_eq(j, i)):
  %eq_turn(i, j) : M.No(_)
  ne

# The outlets: first the link, then its end.
def outs_moved(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +ne: M.No(Nat.is_eq(i, far)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>},
  +ten: M.Yes(Nat.is_lt(k, 10n)), +ou: Ta.Outlets(bs, xs, 0n, 0n)) -> Ta.Outlets(bs, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}), 0n, 0n):
  %Equal.sym(+List<Sp.Spot>, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}), List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, False{}, True{}, far}), far, Sp.Tail{end, item, 1n+k2, r, h, i}), Ph.set_swap(xs, far, i, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{False{}, item, k, False{}, True{}, far}, turn_ne(i, far, ne))) : Ta.Outlets(bs, _, 0n, 0n)
  Ph.outlets_phase(bs, List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, False{}, True{}, far}), 0n, 0n, far, Sp.Tail{end, item, k2, r, h, i}, Sp.Tail{end, item, 1n+k2, r, h, i}, far_gone(xs, i, far, Sp.Link{False{}, item, k, False{}, True{}, far}, Sp.Tail{end, item, k2, r, h, i}, ne, gy), {==}, {==},
    ({==}, ({==}, (%Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, False{}, True{}, far}), i), Some{Sp.Link{False{}, item, k, False{}, True{}, far}}, Ta.get_set(xs, i, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, get)) : Tz.Meets(_, end, 1n+k2, r)
      lag_open(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, False{}, Sp.is_full(1n+k2), end), r, ten)))),
    (%Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, False{}, True{}, far}), far, Sp.Tail{end, item, 1n+k2, r, h, i}), i), Some{Sp.Link{False{}, item, k, False{}, True{}, far}}, far_gone(List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, False{}, True{}, far}), far, i, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{False{}, item, k, False{}, True{}, far}, turn_ne(i, far, ne), Ta.get_set(xs, i, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, get))) : Sp.Pulls(far, item, _)
      ({==}, {==})),
    Ph.outlets_phase(bs, xs, 0n, 0n, i, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, get, {==}, {==}, ({==}, {==}),
      draws(List.set(&2, Sp.Spot, xs, i, Sp.Link{False{}, item, k, False{}, True{}, far}), i, item, k, False{}, far, end, k2, r, h, far_gone(xs, i, far, Sp.Link{False{}, item, k, False{}, True{}, far}, Sp.Tail{end, item, k2, r, h, i}, ne, gy), lag_open(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, False{}, Sp.is_full(k2), end), r, ten)), ou))

def sent_after(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +w2: B.Work, +out: B.Work,
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +gi: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ne: M.No(Nat.is_eq(i, far)), +ten: M.Yes(Nat.is_lt(k, 10n)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +cl: Ph.Closed(e, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out)) -> Sc.After(e, warm, v, n, top, out):
  (List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}), (Ph.closed_stand(e, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out, cl), (outs_moved(Pl.p_outs(S.h_p(e)), xs, i, item, k, odd, had, far, end, k2, r, h, ne, get, gy, ten, ou), (Ph.closed_fuel(e, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out, cl),
    level_even(e, warm, v, xs, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}), w, out, Ph.sum_two(xs, far, i, Ta.InLine{M.Coal{}, Sp.r_m(S.h_r(e))}, Sp.Tail{end, item, k2, r, h, i}, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, gy, gi, sum_moved(Sp.r_m(S.h_r(e)), item, M.Coal{}, k, odd, had, far, end, k2, r, h, i)), Ph.sum_two(xs, far, i, Ta.InLine{M.Sand{}, Sp.r_m(S.h_r(e))}, Sp.Tail{end, item, k2, r, h, i}, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, gy, gi, sum_moved(Sp.r_m(S.h_r(e)), item, M.Sand{}, k, odd, had, far, end, k2, r, h, i)), Ph.sum_two(xs, far, i, Ta.Yet{}, Sp.Tail{end, item, k2, r, h, i}, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, gy, gi, {==}), Ph.sum_two(xs, far, i, Ta.Did{}, Sp.Tail{end, item, k2, r, h, i}, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, gy, gi, {==}), Ph.sum_two(xs, far, i, Ta.Worth{}, Sp.Tail{end, item, k2, r, h, i}, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, gy, gi, {==}),
      A.le_trans(Sl.sold_of(w), Sl.sold_of(w2), Sl.sold_of(out), hs, A.le_of_eq(Sl.sold_of(w2), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w2), Ph.closed_sold(e, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i, Sp.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out, cl)))), le)))))

def sent_close_in(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +w2: B.Work,
  +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +gi: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ne: M.No(Nat.is_eq(i, far)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +st: Pu.Stand(e, Some{i}, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), w2), +fu: Pu.Fuel(n, top, w2),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w2), i) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, 1n+k, odd, had, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, 1n+k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2))) ->  Sc.After(e, warm, v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w2})):
  +ep = {Ph.link_part(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit) : {p == Sp.span_part(far, p) : B.Part}}
  +ten = {Ph.link_ten(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit) : T.Le(1n+k, 10n)}
  sent_after(e, warm, v, top, n, xs, w, i, item, k, odd, had, far, end, k2, r, h, w2, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w2}), get, gy, gi, ne, A.lt_of_succ_le(k, 10n, ten), ou, le, hs,
    Ph.stock_close(e, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), w2, i, p, c, c0, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Link{False{}, item, k, False{}, True{}, far}, item, k, tk, tu, M.ones(False{}), True{}, n, top, gi, g1, g2, g3,
      Ph.plain_as(p, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), ep), {==}, {==}, {==}, {==}, link_awake(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit),
      new_fit(S.h_r(e), p, c0, item, k, False{}, far, tk, tu, Ph.link_low(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit), ep, A.le_trans(k, 1n+k, 10n, A.le_succ(k), ten)), q, st, fu))


def sent_close(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +w2: B.Work,
  +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +gi: {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +ne: M.No(Nat.is_eq(i, far)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +st: Pu.Stand(e, Some{i}, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), w2), +fu: Pu.Fuel(n, top, w2),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2), i, i, Sp.Link{True{}, item, 1n+k, odd, had, far}, S.h_parts(e), B.cells_of(w2), S.h_olds(e))) -> Sc.After(e, warm, v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w2})):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  sent_close_in(e, warm, v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, w2, so, get, gy, gi, ne, ou, le, hs, st, fu, p, c, c0, g1, g2, g3, fit, q)
def end_door_in(+e: S.Hall, +i: Nat, +item: M.Item, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +dir: Game.Rot, +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, B.Part>}, +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{end, item, k2, r, h, i}, c, c0)) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{far})))):
  +ep = {Ph.tail_part(S.h_r(e), p, c, c0, end, item, k2, r, h, i, fit) : {p == Sp.exit_part(p) : B.Part}}
  (one_door(S.h_parts(e), far, p, dir, B.linked(i), item, g1, ep), (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), far), Some{p}, g1) : M.Yes(Mo.plain(_))
    exit_plain(p, ep)))

def end_door(+e: S.Hall, +w: B.Work, +i: Nat, +item: M.Item, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +dir: Game.Rot, fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), far, far, Sp.Tail{end, item, k2, r, h, i}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{far})))):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (fit, q) = r4
  end_door_in(e, i, item, far, end, k2, r, h, dir, p, c, c0, g1, fit)

# ---- It sends ----

def sent_at(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +dir: Game.Rot, +ds: +List<B.Cell>, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  +go: M.Yes(Mo.takes(ds, item, Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})})), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds)) -> Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), Mo.land(Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}, item, t, Mo.recell(w, ds))})):
  +wd = {Mo.recell(w, ds) : B.Work}
  +w2 = {Mo.land(Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}, item, t, wd) : B.Work}
  +ne = {two_places(Nat.is_eq(i, far), xs, i, far, Sp.Link{True{}, item, 1n+k, odd, had, far}, Sp.Tail{end, item, k2, r, h, i}, {==}, get, gy, {==}, {==}) : M.No(Nat.is_eq(i, far))}
  +sd = {Fu.stand_flip(e, Some{i}, xs, w, ds, fl, st) : Pu.Stand(e, Some{i}, xs, wd)}
  +mo = {lands_at(e, Some{i}, xs, wd, t, i, item, far, end, k2, r, h, n, top, dir, B.linked(i), so, gy, sd, Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu),
    (%Equal.sym(+List<B.Cell>, B.cells_of(wd), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}))
      go), Fi.found(e, Some{i}, xs, wd, far, Sp.Tail{end, item, k2, r, h, i}, gy, sd)) : Ph.More(e, Some{i}, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}, k2, n, top, w2)}
  +s2 = {Ph.more_stand(e, Some{i}, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}, k2, n, top, w2, mo) : Pu.Stand(e, Some{i}, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), w2)}
  +gi = {far_gone(xs, far, i, Sp.Tail{end, item, 1n+k2, r, h, i}, Sp.Link{True{}, item, 1n+k, odd, had, far}, turn_ne(i, far, ne), get) : {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}}
  sent_close(e, B.warm_of(t), v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, w2, so, get, gy, gi, ne, ou, le,
    A.le_trans(Sl.sold_of(w), Sl.sold_of(wd), Sl.sold_of(w2), A.le_of_eq(Sl.sold_of(w), Sl.sold_of(wd), Equal.sym(Nat, Sl.sold_of(wd), Sl.sold_of(w), Sl.sold_same(w, ds))), Sd.land_sold(Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}, item, t, wd)),
    s2, Ph.more_fuel(e, Some{i}, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}, k2, n, top, w2, mo), Fi.found(e, Some{i}, List.set(&2, Sp.Spot, xs, far, Sp.Tail{end, item, 1n+k2, r, h, i}), w2, i, Sp.Link{True{}, item, 1n+k, odd, had, far}, gi, s2))

def sent_in(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +dir: Game.Rot, +ds: +List<B.Cell>, +d: Mo.Door, +w2: B.Work, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  +pl: M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{far}))), +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), in: Mo.In(d, [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}]), +go: M.Yes(Mo.takes(B.cells_of(w), item, d)), +eo: {w2 == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work}) -> Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w2})):
  match in:
    case Inr{no}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w2})), no)
    case Inl{+ed}:
      %Equal.sym(B.Work, w2, Mo.land(d, item, t, Mo.recell(w, ds)), eo) : Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), _}))
      %ed : Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), Mo.land(_, item, t, Mo.recell(w, ds))}))
      sent_at(e, t, v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, dir, ds, so, get, gy, ou, le, st, fu,
        (%Mo.takes_same(Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}, S.h_parts(e), B.cells_of(w), ds, item, fl, ((({==}, pl)), Unit{})) : M.Yes(_)
          %Equal.sym(Mo.Door, Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}, d, ed) : M.Yes(Mo.takes(B.cells_of(w), item, _))
          go), fl)

def sent(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +dir: Game.Rot, +w2: B.Work, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +dr: M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{far})))),
  l: Mo.Landing(S.h_parts(e), t, item, [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}], w, w2)) -> Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w2})):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (in, l4) = l3
  (go, eo) = l4
  sent_in(e, t, v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, dir, ds, d, w2, so, get, gy, ou, le, st, fu, M.snd({Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{far}))), dr), fl, in, go, eo)

# ---- What it does with both signs up ----

def pred_eq(+a: Nat, +b: Nat, +e: {1n+a == 1n+b : Nat}) -> {a == b : Nat}:
  Equal.cong(Nat, Nat, z => A.pred(z), 1n+a, 1n+b, e)

def Goes(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +n: Nat, +top: Nat, +i: Nat, +r: B.Moved) -> Data:
  Sc.After(e, B.warm_of(t), v, n, top, B.settle(i, r))

def door_as(+e: S.Hall, +i: Nat, +item: M.Item, +far: Nat, +dir: Game.Rot, +so: M.Yes(Co.solid(item)), +dr: {Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}) -> {Ln.door(S.h_parts(e), i, far, dir, Sp.ore(item)) == [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}:
  %Equal.sym(M.Item, En.item(Sp.ore(item)), item, ore_item(item, so)) : {Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), _) == [Mo.Door{Some{far}, dir, B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}
  dr

def now_shut(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +far: Nat, +k: Nat, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +r1: B.Moved, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, True{}, True{}, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, True{}, True{}, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, True{}, True{}, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +mt: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(True{}, True{}, True{}, Sp.is_full(k2), end)), r),
  +er: {r1 == B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w} : B.Moved}, no: {k == 0n : Nat} | {Mo.any(Ln.door(S.h_parts(e), i, far, Sp.aim_of(p), Sp.ore(item)), B.cells_of(w), En.item(Sp.ore(item))) == False{} : Bool}) -> Goes(e, t, v, n, top, i, r1):
  match no:
    case Inl{+z}:
      %Equal.sym(B.Moved, r1, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w}, er) : Goes(e, t, v, n, top, i, _)
      shut(e, t, v, top, n, xs, w, i, p, c, c0, item, True{}, True{}, far, k, False{}, tk, tu, end, k2, r, h, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lag_open(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, False{}, Sp.is_full(k2), end), r,
        (%Equal.sym(Nat, k, 0n, z) : M.Yes(Nat.is_lt(_, 10n))
          {==})))
    case Inr{+a}:
      %Equal.sym(B.Moved, r1, B.Moved{En.stock(Sp.ore(item), k, tk, tu, M.ones(False{}), True{}), w}, er) : Goes(e, t, v, n, top, i, _)
      shut(e, t, v, top, n, xs, w, i, p, c, c0, item, True{}, True{}, far, k, False{}, tk, tu, end, k2, r, h, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lag_room(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, False{}, Sp.is_full(k2), end), Sp.lag(True{}, True{}, True{}, Sp.is_full(k2), end), r,
        lag_same(Sp.is_full(k2), end, full_found(e, Some{i}, w, i, item, far, end, k2, r, h, Sp.aim_of(p), so,
          (%ore_item(item, so) : M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), Sp.aim_of(p), B.linked(i), _), B.cells_of(w), _))
            a), Fi.found(e, Some{i}, xs, w, far, Sp.Tail{end, item, k2, r, h, i}, gy, st))), mt))

def now_sent(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +far: Nat, k: Nat, +tk: M.Item, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +r1: B.Moved, +k0: Nat, +w2: B.Work, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, True{}, True{}, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, True{}, True{}, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, True{}, True{}, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>},
  +en: {k == 1n+k0 : Nat}, +er: {r1 == B.Moved{En.stock(Sp.ore(item), k0, tk, tu, M.ones(False{}), True{}), w2} : B.Moved}, l: Mo.Landing(S.h_parts(e), t, En.item(Sp.ore(item)), Ln.door(S.h_parts(e), i, far, Sp.aim_of(p), Sp.ore(item)), w, w2)) -> Goes(e, t, v, n, top, i, r1):
  match k:
    case 0n:
      Empty.absurd(Goes(e, t, v, n, top, i, r1), A.true_false(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), 0n, 1n+k0, en)))
    case 1n++k:
      +dr = {end_door(e, w, i, item, far, end, k2, r, h, Sp.aim_of(p), Fi.found(e, Some{i}, xs, w, far, Sp.Tail{end, item, k2, r, h, i}, gy, st)) : M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), Sp.aim_of(p), B.linked(i), item) == [Mo.Door{Some{far}, Sp.aim_of(p), B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{far}))))}
      %Equal.sym(B.Moved, r1, B.Moved{En.stock(Sp.ore(item), k0, tk, tu, M.ones(False{}), True{}), w2}, er) : Goes(e, t, v, n, top, i, _)
      %pred_eq(k, k0, en) : Goes(e, t, v, n, top, i, B.Moved{En.stock(Sp.ore(item), _, tk, tu, M.ones(False{}), True{}), w2})
      sent(e, t, v, top, n, xs, w, i, item, k, True{}, True{}, far, tk, tu, end, k2, r, h, Sp.aim_of(p), w2, so, get, gy, ou, le, st, fu, dr,
        (%door_as(e, i, item, far, Sp.aim_of(p), so, M.fst({Mo.outs(3n, S.h_parts(e), Some{far}, B.part_at(S.h_parts(e), Some{far}), Sp.aim_of(p), B.linked(i), item) == [Mo.Door{Some{far}, Sp.aim_of(p), B.linked(i), B.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(B.part_at(S.h_parts(e), Some{far}))), dr)) : Mo.Landing(S.h_parts(e), t, item, _, w, w2)
          %ore_item(item, so) : Mo.Landing(S.h_parts(e), t, _, Ln.door(S.h_parts(e), i, far, Sp.aim_of(p), Sp.ore(item)), w, w2)
          l))

def now_is(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +far: Nat, +k: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +r1: B.Moved, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, True{}, True{}, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, True{}, True{}, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, True{}, True{}, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +mt: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(True{}, True{}, True{}, Sp.is_full(k2), end)), r),
  s: Ln.Sends(Sp.ore(item), k, 0n, tu, S.h_parts(e), t, i, far, Sp.aim_of(p), w, r1)) -> Goes(e, t, v, n, top, i, r1):
  (+tk, s1) = s
  match s1:
    case Inl{a}:
      (er, no) = a
      now_shut(e, t, v, top, n, xs, w, i, p, c, c0, item, far, k, tk, tu, end, k2, r, h, r1, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, mt, er, no)
    case Inr{a}:
      (+k0, a1) = a
      (+w2, a2) = a1
      (en, a3) = a2
      (er, l) = a3
      now_sent(e, t, v, top, n, xs, w, i, p, c, c0, item, far, k, tk, tu, end, k2, r, h, r1, k0, w2, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, en, er, l)

# ---- Its update ----

def ore_go(item: M.Item, +so: M.Yes(Co.solid(item)), +k: Nat, +tk: M.Item, +tu: Nat, +cnt: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +far: Nat, +aim: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +w: B.Work) ->
    {B.update(Some{B.Span{True{}, True{}, Some{B.Way{far, aim}}, open, near}}, En.stock(Sp.ore(item), k, tk, tu, cnt, had), parts, t, i, w) ==
      Ln.links(Nat.is_le(2n, Nat.add(cnt, M.ones(B.warm_of(t) && (True{} && had)))), Sp.ore(item), k, tk, tu, Nat.add(cnt, M.ones(B.warm_of(t) && (True{} && had))), parts, t, i, far, aim, w) : B.Moved}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd({B.update(Some{B.Span{True{}, True{}, Some{B.Way{far, aim}}, open, near}}, En.stock(Sp.ore(M.Silicon{}), k, tk, tu, cnt, had), parts, t, i, w) ==
        Ln.links(Nat.is_le(2n, Nat.add(cnt, M.ones(B.warm_of(t) && (True{} && had)))), Sp.ore(M.Silicon{}), k, tk, tu, Nat.add(cnt, M.ones(B.warm_of(t) && (True{} && had))), parts, t, i, far, aim, w) : B.Moved}, M.clash(so))

def part_cell(+p: B.Part, +c: B.Cell, +p2: B.Part, +c2: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ep: {p == p2 : B.Part}, +ec: {c == c2 : B.Cell}) -> {B.update(Some{p}, c, parts, t, i, w) == B.update(Some{p2}, c2, parts, t, i, w) : B.Moved}:
  %ep : {B.update(Some{p}, c, parts, t, i, w) == B.update(Some{_}, c2, parts, t, i, w) : B.Moved}
  %ec : {B.update(Some{p}, c, parts, t, i, w) == B.update(Some{p}, _, parts, t, i, w) : B.Moved}
  {==}

def update_is(+p: B.Part, +c: B.Cell, +item: M.Item, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +so: M.Yes(Co.solid(item)), +ep: {p == Sp.span_part(far, p) : B.Part}, +ec: {c == Sp.stock_cell(item, k, M.ones(odd), had, c) : B.Cell},
  +lit: M.Yes(Bool.not(had) || B.warm_of(t))) -> {B.update(Some{p}, c, parts, t, i, w) == Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), parts, t, i, far, Sp.aim_of(p), w) : B.Moved}:
  %counts(had, B.warm_of(t), lit) : {B.update(Some{p}, c, parts, t, i, w) == Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), _)), Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), _), parts, t, i, far, Sp.aim_of(p), w) : B.Moved}
  %ore_go(item, so, k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, parts, t, i, far, Sp.aim_of(p), Sp.open_of(p), Sp.near_of(p), w) : {B.update(Some{p}, c, parts, t, i, w) == _ : B.Moved}
  part_cell(p, c, Sp.span_part(far, p), Sp.stock_cell(item, k, M.ones(odd), had, c), parts, t, i, w, ep, ec)

def wait_go(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +odd2: Bool, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +lg: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, odd2, Sp.is_full(k2), end)), r)) ->
    Goes(e, t, v, n, top, i, Ln.links(False{}, Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w)):
  %Equal.sym(B.Moved, Ln.links(False{}, Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w), B.Moved{En.stock(Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), True{}), w},
      Ln.waits(Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w)) : Goes(e, t, v, n, top, i, _)
  shut(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, odd2, Sp.take_of(c), Sp.scan_of(c), end, k2, r, h, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lg)

def goes_by(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, odd: Bool, had: Bool, +far: Nat, +k: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{end, item, k2, r, h, i}} : Maybe<&2, Sp.Spot>}, +mt: T.Le(Sp.lag_of(Nat.is_lt(k, 10n), Sp.lag(True{}, had, odd, Sp.is_full(k2), end)), r)) -> Goes(e, t, v, n, top, i, Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), S.h_parts(e), t, i, far, Sp.aim_of(p), w)):
  match odd had:
    case True{} True{}:
      now_is(e, t, v, top, n, xs, w, i, p, c, c0, item, far, k, Sp.scan_of(c), end, k2, r, h, Ln.links(Nat.is_le(2n, Nat.add(M.ones(True{}), M.ones(True{}))), Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(True{}), M.ones(True{})), S.h_parts(e), t, i, far, Sp.aim_of(p), w), so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, mt,
        Ln.sends_is(Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), 2n, S.h_parts(e), t, i, far, Sp.aim_of(p), w, S.b_valves(e, xs, B.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, xs, w, st))))
    case True{} False{}:
      wait_go(e, t, v, top, n, xs, w, i, p, c, c0, item, True{}, False{}, far, k, True{}, end, k2, r, h, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lag_room(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, True{}, Sp.is_full(k2), end), Sp.lag(True{}, False{}, True{}, Sp.is_full(k2), end), r, lag_wait(True{}, False{}, Sp.is_full(k2), end, {==}), mt))
    case False{} True{}:
      wait_go(e, t, v, top, n, xs, w, i, p, c, c0, item, False{}, True{}, far, k, True{}, end, k2, r, h, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lag_room(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, True{}, Sp.is_full(k2), end), Sp.lag(True{}, True{}, False{}, Sp.is_full(k2), end), r, lag_wait(False{}, True{}, Sp.is_full(k2), end, {==}), mt))
    case False{} False{}:
      wait_go(e, t, v, top, n, xs, w, i, p, c, c0, item, False{}, False{}, far, k, False{}, end, k2, r, h, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lag_room(Nat.is_lt(k, 10n), Sp.lag(False{}, True{}, False{}, Sp.is_full(k2), end), Sp.lag(True{}, False{}, False{}, Sp.is_full(k2), end), r, lag_wait(False{}, False{}, Sp.is_full(k2), end, {==}), mt))

# A linked phase conveyor is updated.
law hop_is:
  for +e: S.Hall
  for +t: B.Tick
  for +v: Sc.Eve
  for +top: Nat
  for +n: Nat
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +i: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +item: M.Item
  for +odd: Bool
  for +had: Bool
  for +far: Nat
  for +k: Nat
  for +so: M.Yes(Co.solid(item))
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}
  for +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}
  for +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}
  for +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}
  for +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0)
  for +q: Sp.Queue(i, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, w)
  for +le: Sc.Level(e, B.warm_of(t), v, xs, w)
  for +lit: Sc.Lit(B.warm_of(t), S.h_olds(e))
  Goes(e, t, v, n, top, i, B.update(Some{p}, c, S.h_parts(e), t, i, w))

def hop_end(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Link{True{}, item, k, odd, had, far}} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g0: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, Sp.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), en: Ended(i, True{}, item, k, odd, had, List.get(&2, Sp.Spot, xs, far))) -> Goes(e, t, v, n, top, i, Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), S.h_parts(e), t, i, far, Sp.aim_of(p), w)):
  (+end, r1) = en
  (+k2, r2) = r1
  (+r, r3) = r2
  (+h, r4) = r3
  (gy, mt) = r4
  goes_by(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, end, k2, r, h, so, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, mt)

def hop_is(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, so, get, gp, gc, g0, fit, q, st, ou, fu, le, lit):
  %Equal.sym(B.Moved, B.update(Some{p}, c, S.h_parts(e), t, i, w), Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), S.h_parts(e), t, i, far, Sp.aim_of(p), w), update_is(p, c, item, k, odd, had, far, S.h_parts(e), t, i, w, so, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), Ph.link_cell(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit),
      lit_had(had, B.warm_of(t), S.h_olds(e), i, c0, g0, Ph.link_kept(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), lit))) : Goes(e, t, v, n, top, i, _)
  hop_end(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, so, get, gp, gc, g0, fit, q, st, ou, fu, le, ended(List.get(&2, Sp.Spot, xs, far), i, True{}, item, k, odd, had, Tz.tie_at(xs, i, Sp.Link{True{}, item, k, odd, had, far}, get, M.snd(Ta.Owes(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), Sp.Ties(xs, xs, 0n), ou))))
