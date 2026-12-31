import Base
import ./Arith.bend as A
import ./GenAutoRefuse.bend as Rf
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./GenPhaseLag.bend as Lg
import ./GenAutoCount.bend as Co
import ./GenAutoFire.bend as Fi
import ./GenAutoFuel.bend as Fu
import ./GenAutoLevel.bend as Le
import ./GenAutoPhase.bend as Ph
import ./GenAutoPut.bend as Pu
import ./GenAutoScene.bend as Sc
import ./GenAutoSell.bend as Sl
import ./GenAutoSold.bend as Sd
import ./GenAutoSpot.bend as Sp
import ./GenAutoFirm.bend as Fm
import ./GenPhaseDoor.bend as Dn
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./AutoSums.bend as Su
import ./GenAutoTally.bend as Ta
import ./GenAutoTies.bend as Tz
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./GenPhaseEnd.bend as En
import ./GenPhaseLink.bend as Ln
import ./Timing.bend as T

# A linked phase conveyor is updated: it waits, or sends an item to its end.

# ---- The counts stay ----

# What only blocks with goods or makers count is nothing for a phase conveyor.
def five_two(q: Ta.Of, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +item: Nat, +m: Nat, +here: {Ta.sum(q, zs, Ta.InLine{item, m}) == Ta.sum(q, xs, Ta.InLine{item, m}) : Nat}, +ho: {Co.others(q, zs, item, m, Co.items_of(q), 0n) == Co.others(q, xs, item, m, Co.items_of(q), 0n) : +List<Nat>},
  +ey: {Ta.sum(q, zs, Ta.Yet{}) == Ta.sum(q, xs, Ta.Yet{}) : Nat}, +ed: {Ta.sum(q, zs, Ta.Did{}) == Ta.sum(q, xs, Ta.Did{}) : Nat}, +ew: {Ta.sum(q, zs, Ta.Worth{}) == Ta.sum(q, xs, Ta.Worth{}) : Nat}) -> {Co.five(q, zs, item, m) == Co.five(q, xs, item, m) : Co.Five}:
  match q:
    case Ta.Of{+mk, +short}:
      +o = {Ta.Of{mk, short} : Ta.Of}
      Co.five_is(Ta.sum(o, zs, Ta.InLine{item, m}), Co.others(o, zs, item, m, Co.items_of(o), 0n), Ta.sum(o, zs, Ta.Yet{}), Ta.sum(o, zs, Ta.Did{}), Ta.sum(o, zs, Ta.Worth{}),
        Ta.sum(o, xs, Ta.InLine{item, m}), Co.others(o, xs, item, m, Co.items_of(o), 0n), Ta.sum(o, xs, Ta.Yet{}), Ta.sum(o, xs, Ta.Did{}), Ta.sum(o, xs, Ta.Worth{}), here, ho, ey, ed, ew)

# A link that waits counts the same, for every item.
def wait_same(+e: S.Hall, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +odd2: Bool, +far: Nat, +i: Nat, +get: {List.get(&2, C.Spot, xs, j) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}) ->
    {Ta.sum(S.h_q(e), List.set(&2, C.Spot, xs, j, C.Link{False{}, item, k, odd2, True{}, far}), Ta.InLine{i, Sp.r_m(S.h_r(e))}) == Ta.sum(S.h_q(e), xs, Ta.InLine{i, Sp.r_m(S.h_r(e))}) : Nat}:
  Ta.sum_same(S.h_q(e), xs, j, Ta.InLine{i, Sp.r_m(S.h_r(e))}, C.Link{True{}, item, k, odd, had, far}, C.Link{False{}, item, k, odd2, True{}, far}, get, {==})

def others_wait(+e: S.Hall, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +odd2: Bool, +far: Nat, n: Nat, +i: Nat, +get: {List.get(&2, C.Spot, xs, j) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}) ->
    {Co.others(S.h_q(e), List.set(&2, C.Spot, xs, j, C.Link{False{}, item, k, odd2, True{}, far}), item, Sp.r_m(S.h_r(e)), n, i) == Co.others(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)), n, i) : +List<Nat>}:
  match n:
    case 0n:
      {==}
    case 1n++r:
      +zs = {List.set(&2, C.Spot, xs, j, C.Link{False{}, item, k, odd2, True{}, far}) : +List<C.Spot>}
      +b = {Bool.not(Nat.is_eq(i, item)) : Bool}
      Co.cons_is(C.when(b, Sc.stock(e, i, zs)), C.when(b, Sc.stock(e, i, xs)), Co.others(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)), r, 1n+i), Co.others(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)), r, 1n+i),
        Equal.cong(Nat, Nat, z => C.when(b, z), Sc.stock(e, i, zs), Sc.stock(e, i, xs), wait_same(e, xs, j, item, k, odd, had, odd2, far, i, get)),
        others_wait(e, xs, j, item, k, odd, had, odd2, far, r, 1n+i, get))

def five_wait(+e: S.Hall, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +odd2: Bool, +far: Nat, +get: {List.get(&2, C.Spot, xs, j) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}) ->
    {Co.five(S.h_q(e), List.set(&2, C.Spot, xs, j, C.Link{False{}, item, k, odd2, True{}, far}), item, Sp.r_m(S.h_r(e))) == Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e))) : Co.Five}:
  +x = {C.Link{True{}, item, k, odd, had, far} : C.Spot}
  +y = {C.Link{False{}, item, k, odd2, True{}, far} : C.Spot}
  five_two(S.h_q(e), xs, List.set(&2, C.Spot, xs, j, y), item, Sp.r_m(S.h_r(e)), wait_same(e, xs, j, item, k, odd, had, odd2, far, item, get), others_wait(e, xs, j, item, k, odd, had, odd2, far, Sc.items(e), 0n, get),
    Ta.sum_same(S.h_q(e), xs, j, Ta.Yet{}, x, y, get, {==}), Ta.sum_same(S.h_q(e), xs, j, Ta.Did{}, x, y, get, {==}), Ta.sum_same(S.h_q(e), xs, j, Ta.Worth{}, x, y, get, {==}))

# ---- Its end ----


def Ended(+j: Nat, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +y: Maybe<&2, C.Spot>) -> Data:
  Sigma<&2, &2, Bool, +end => Sigma<&2, &2, Nat, +k => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +h => Sigma<&2, &2, Game.Rot, +side => M.Both({y == Some{C.Tail{end, item, k, r, h, j, side}} : Maybe<&2, C.Spot>}, T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(fresh, had, odd, Lg.is_full(k), end)), r))>>>>>

def ended_go(+j: Nat, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +end: Bool, +it: Nat, +k: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +a: {it == item : Nat}, +b: {from == j : Nat}, +le: T.Le(Lg.lag_of(Nat.is_lt(n, 10n), Lg.lag(fresh, had, odd, Lg.is_full(k), end)), r)) -> Ended(j, fresh, item, n, odd, had, Some{C.Tail{end, it, k, r, h, from, side}}):
  (end, (k, (r, (h, (side, ((%a : {Some{C.Tail{end, it, k, r, h, from, side}} == Some{C.Tail{end, _, k, r, h, j, side}} : Maybe<&2, C.Spot>}
    %b : {Some{C.Tail{end, it, k, r, h, from, side}} == Some{C.Tail{end, it, k, r, h, _, side}} : Maybe<&2, C.Spot>}
    {==}), le))))))

def ended(y: Maybe<&2, C.Spot>, +j: Nat, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, d: Sp.Drawn(j, fresh, item, n, odd, had, y)) -> Ended(j, fresh, item, n, odd, had, y):
  match y:
    case Some{C.Tail{+end, +it, +k, +r, +h, +from, +side}}:
      (a, d1) = d
      (b, le) = d1
      ended_go(j, fresh, item, n, odd, had, end, it, k, r, h, from, side, a, b, le)
    case None{}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, None{}), d)
    case Some{C.Make{+a0, +a1, +a2, +a3, +a4, +a7, +a8}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{C.Make{a0, a1, a2, a3, a4, a7, a8}}), d)
    case Some{C.Head{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{C.Head{a0, a1, a2, a3, a4}}), d)
    case Some{C.Drain{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{C.Drain{a0, a1, a2, a3, a4}}), d)
    case Some{C.Idle{+a0}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{C.Idle{a0}}), d)
    case Some{C.Link{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{C.Link{a0, a1, a2, a3, a4, a5}}), d)
    case Some{C.Rest{}}:
      Empty.absurd(Ended(j, fresh, item, n, odd, had, Some{C.Rest{}}), d)

def is_link(x: C.Spot) -> Bool:
  match x:
    case C.Link{fresh, item, n, odd, had, far}:
      True{}
    case o:
      False{}

# Two blocks, one a link and one not.
def two_places(q: Bool, +xs: +List<C.Spot>, +i: Nat, +j: Nat, +x: C.Spot, +y: C.Spot, +e: {Nat.is_eq(i, j) == q : Bool}, +gx: {List.get(&2, C.Spot, xs, i) == Some{x} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, j) == Some{y} : Maybe<&2, C.Spot>}, +lx: {is_link(x) == True{} : Bool}, +ly: {is_link(y) == False{} : Bool}) -> M.No(Nat.is_eq(i, j)):
  match q:
    case False{}:
      e
    case True{}:
      +s = {Su.some_is(~C.Spot, x, y, Equal.trans(Maybe<&2, C.Spot>, Some{x}, List.get(&2, C.Spot, xs, i), Some{y}, Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, i), Some{x}, gx),
        (%Equal.sym(Nat, i, j, A.eq_of_is_eq(i, j, e)) : {List.get(&2, C.Spot, xs, _) == Some{y} : Maybe<&2, C.Spot>}
          gy))) : {x == y : C.Spot}}
      Empty.absurd(M.No(Nat.is_eq(i, j)), A.true_false(Equal.trans(Bool, True{}, is_link(x), False{}, Equal.sym(Bool, is_link(x), True{}, lx), (%Equal.sym(C.Spot, x, y, s) : {is_link(_) == False{} : Bool}
        ly))))

# ---- Its count ----

def lit_had(had: Bool, +warm: Bool, +olds: +List<G.Cell>, +i: Nat, +c0: G.Cell, +g0: {List.get(&2, G.Cell, olds, i) == Some{c0} : Maybe<&2, G.Cell>}, +k: {had == Sp.had_of(c0) : Bool}, l: Fm.Lit(warm, olds)) -> M.Yes(Bool.not(had) || warm):
  match had l:
    case False{} +l:
      {==}
    case True{} Inl{e}:
      e
    case True{} Inr{b}:
      Empty.absurd(M.Yes(warm), A.true_false(Equal.trans(Bool, True{}, Sp.had_of(c0), False{}, k, Fm.bare_get(olds, i, c0, g0, b))))
# ---- Nothing goes ----

def far_gone(+xs: +List<C.Spot>, +i: Nat, +far: Nat, +y: C.Spot, +z: C.Spot, +ne: M.No(Nat.is_eq(i, far)), +gy: {List.get(&2, C.Spot, xs, far) == Some{z} : Maybe<&2, C.Spot>}) -> {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, i, y), far) == Some{z} : Maybe<&2, C.Spot>}:
  Equal.trans(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, xs, i, y), far), List.get(&2, C.Spot, xs, far), Some{z}, Ta.get_other(xs, i, far, y, ne), gy)

# What the link at i asks of its end at far, once it is y.
def draws(+zs: +List<C.Spot>, +i: Nat, +item: Nat, +k: Nat, +odd2: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +gz: {List.get(&2, C.Spot, zs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>},
  +lg: T.Le(Lg.lag_of(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, odd2, Lg.is_full(k2), end)), r)) -> Sp.Tie(zs, i, C.Link{False{}, item, k, odd2, True{}, far}):
  %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, zs, far), Some{C.Tail{end, item, k2, r, h, i, side}}, gz) : Sp.Drawn(i, False{}, item, k, odd2, True{}, _)
  ({==}, ({==}, lg))

def shut_go(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +odd2: Bool, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +out: G.Work,
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +lg: T.Le(Lg.lag_of(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, odd2, Lg.is_full(k2), end)), r), +ne: M.No(Nat.is_eq(i, far)),
  +cl: Ph.Closed(e, xs, i, C.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out)) -> Sc.After(e, B.warm_of(t), v, n, top, out):
  (List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, odd2, True{}, far}), (Ph.closed_stand(e, xs, i, C.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out, cl), (Ph.outlets_phase(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n, i, C.Link{True{}, item, k, odd, had, far}, C.Link{False{}, item, k, odd2, True{}, far}, get, {==}, {==}, ({==}, {==}),
      draws(List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, odd2, True{}, far}), i, item, k, odd2, far, end, k2, r, h, side, far_gone(xs, i, far, C.Link{False{}, item, k, odd2, True{}, far}, C.Tail{end, item, k2, r, h, i, side}, ne, gy), lg), ou),
    (Ph.closed_fuel(e, xs, i, C.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out, cl), Le.level_even(e, B.warm_of(t), v, xs, List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, odd2, True{}, far}), w, out, item, five_wait(e, xs, i, item, k, odd, had, odd2, far, get), A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, C.Link{False{}, item, k, odd2, True{}, far}, n, top, w, out, cl))), le)))))

def link_awake(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +fit: Sp.Fit(r, p, C.Link{fresh, item, n, odd, had, far}, c, c0)) -> {G.cell_asleep(c) == False{} : Bool}:
  %Equal.sym(G.Cell, c, Sp.stock_cell(Sp.r_mk(r), item, n, M.ones(odd), had, c), Ph.link_cell(r, p, c, c0, fresh, item, n, odd, had, far, fit)) : {G.cell_asleep(_) == False{} : Bool}
  Dn.stock_wakes(Sp.ore(Sp.r_mk(r), item), n, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had)

def new_fit(+r: Sp.Rule, +p: G.Part, +c0: G.Cell, +item: Nat, +k: Nat, +odd2: Bool, +far: Nat, +tk: Nat, +tu: Nat, +low: M.No(Sp.is_craft(c0)), +ep: {p == Sp.span_part(far, p) : G.Part}, +ten: T.Le(k, 10n)) -> Sp.Fit(r, p, C.Link{False{}, item, k, odd2, True{}, far}, En.stock(Sp.ore(Sp.r_mk(r), item), k, tk, tu, M.ones(odd2), True{}), c0):
  (low, ((ep, {==}), (ten, Unit{})))

# The link stays as it is and only its count changes.
def shut(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +odd2: Bool, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot,
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +lg: T.Le(Lg.lag_of(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, odd2, Lg.is_full(k2), end)), r)) -> Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(odd2), True{}), w})):
  +ep = {Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit) : {p == Sp.span_part(far, p) : G.Part}}
  shut_go(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, odd2, tk, tu, end, k2, r, h, side, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(odd2), True{}), w}), get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lg,
    two_places(Nat.is_eq(i, far), xs, i, far, C.Link{True{}, item, k, odd, had, far}, C.Tail{end, item, k2, r, h, i, side}, {==}, get, gy, {==}, {==}),
    Ph.stock_close(e, xs, w, i, p, c, c0, C.Link{True{}, item, k, odd, had, far}, C.Link{False{}, item, k, odd2, True{}, far}, item, k, tk, tu, M.ones(odd2), True{}, n, top, get, gp, gc, g0,
      Ph.plain_as(p, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), ep), {==}, {==}, {==}, {==}, link_awake(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit),
      new_fit(S.h_r(e), p, c0, item, k, odd2, far, tk, tu, Ph.link_low(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), ep, Ph.link_ten(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit)), q, st, fu))

# ---- The end's door ----

def one_door(+parts: +List<G.Part>, +far: Nat, +side: Game.Rot, +pf: G.Part, +dir: Game.Rot, +f: B.From, +item: Nat, +gp: {List.get(&2, G.Part, parts, far) == Some{pf} : Maybe<&2, G.Part>}, +ep: {pf == Sp.exit_part(side, pf) : G.Part}) ->
    {Mo.outs(3n, parts, Some{far}, G.part_at(parts, Some{far}), dir, f, item) == [Mo.Door{Some{far}, dir, f, G.part_at(parts, Some{far})}] : +List<Mo.Door>}:
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, far), Some{pf}, gp) : {Mo.outs(3n, parts, Some{far}, _, dir, f, item) == [Mo.Door{Some{far}, dir, f, _}] : +List<Mo.Door>}
  %Equal.sym(G.Part, pf, Sp.exit_part(side, pf), ep) : {Mo.outs(3n, parts, Some{far}, Some{_}, dir, f, item) == [Mo.Door{Some{far}, dir, f, Some{_}}] : +List<Mo.Door>}
  {==}

def exit_plain(+side: Game.Rot, +pf: G.Part, +ep: {pf == Sp.exit_part(side, pf) : G.Part}) -> M.Yes(Mo.plain(Some{pf})):
  Ph.plain_as(pf, None{}, Sp.power_of(pf), En.open_but(side), Sp.near_of(pf), ep)

# The end refuses what comes over the link only when it is full.
def full_end(+r0: Sp.Rule, +pf: G.Part, +cf: G.Cell, +c0: G.Cell, +end: Bool, +item: Nat, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +i: Nat, +dir: Game.Rot,
  +fit: Sp.Fit(r0, pf, C.Tail{end, item, k2, r, h, i, side}, cf, c0), +no: M.No(Mo.taker(Some{pf}, Some{cf}, dir, B.linked(i), item))) -> M.Yes(Lg.is_full(k2)):
  +a = {(%Dn.door_asks(Sp.ore(Sp.r_mk(r0), item), None{}, Sp.power_of(pf), En.open_but(side), Sp.near_of(pf), k2, Sp.take_of(cf), Sp.scan_of(cf), Sp.count_of(cf), Sp.had_of(cf), dir, B.linked(i)) : M.No(_)
    %Ph.tail_cell(r0, pf, cf, c0, end, item, k2, r, h, i, side, fit) : M.No(Mo.taker(Some{Sp.exit_part(side, pf)}, Some{_}, dir, B.linked(i), item))
    %Ph.tail_part(r0, pf, cf, c0, end, item, k2, r, h, i, side, fit) : M.No(Mo.taker(Some{_}, Some{cf}, dir, B.linked(i), item))
    no) : M.No(Nat.is_lt(k2, 10n) && True{})}
  %Equal.sym(Bool, Nat.is_lt(k2, 10n), False{}, Se.no_both(Nat.is_lt(k2, 10n), a)) : M.Yes(Bool.not(_))
  {==}

def full_found_in(+e: S.Hall, +v: Maybe<&2, Nat>, +w: G.Work, +i: Nat, +item: Nat, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +dir: Game.Rot,
  +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item), G.cells_of(w), item)),
  +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, G.Part>}, +g2: {List.get(&2, G.Cell, G.cells_of(w), far) == Some{c} : Maybe<&2, G.Cell>}, +g3: {List.get(&2, G.Cell, S.h_olds(e), far) == Some{c0} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(S.h_r(e), p, C.Tail{end, item, k2, r, h, i, side}, c, c0), +q: Sp.Queue(far, C.Tail{end, item, k2, r, h, i, side}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))) ->  M.Yes(Lg.is_full(k2)):
  full_end(S.h_r(e), p, c, c0, end, item, k2, r, h, side, i, dir, fit,
    (%g2 : M.No(Mo.taker(Some{p}, _, dir, B.linked(i), item))
     %g1 : M.No(Mo.taker(_, List.get(&2, G.Cell, G.cells_of(w), far), dir, B.linked(i), item))
     Rf.or_no_l(Mo.takes(G.cells_of(w), item, Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}), False{},
       (%one_door(S.h_parts(e), far, side, p, dir, B.linked(i), item, g1, Ph.tail_part(S.h_r(e), p, c, c0, end, item, k2, r, h, i, side, fit)) : M.No(Mo.any(_, G.cells_of(w), item))
         no))))

def full_found(+e: S.Hall, +v: Maybe<&2, Nat>, +w: G.Work, +i: Nat, +item: Nat, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +dir: Game.Rot,
  +no: M.No(Mo.any(Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item), G.cells_of(w), item)),
  fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), far, far, C.Tail{end, item, k2, r, h, i, side}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> M.Yes(Lg.is_full(k2)):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  full_found_in(e, v, w, i, item, far, end, k2, r, h, side, dir, no, p, c, c0, g1, g2, g3, fit, q)

# ---- An item gets there ----

def lands_at_in(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +t: B.Tick, +i: Nat, +item: Nat, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +n: Nat, +top: Nat, +dir: Game.Rot, +f: B.From,
  +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, v, xs, w), +fu: Pu.Fuel(n, top, w), +go: M.Yes(Mo.takes(G.cells_of(w), item, Mo.Door{Some{far}, dir, f, G.part_at(S.h_parts(e), Some{far})})),
  +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, G.Part>}, +g2: {List.get(&2, G.Cell, G.cells_of(w), far) == Some{c} : Maybe<&2, G.Cell>}, +g3: {List.get(&2, G.Cell, S.h_olds(e), far) == Some{c0} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(S.h_r(e), p, C.Tail{end, item, k2, r, h, i, side}, c, c0), +q: Sp.Queue(far, C.Tail{end, item, k2, r, h, i, side}, c, Pu.before(v, Se.todo_of(w)), Se.done_of(w))) ->  Ph.More(e, v, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}, k2, n, top, Mo.land(Mo.Door{Some{far}, dir, f, G.part_at(S.h_parts(e), Some{far})}, item, t, w)):
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), far), Some{p}, g1) : Ph.More(e, v, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}, k2, n, top, Mo.land(Mo.Door{Some{far}, dir, f, _}, item, t, w))
  Ph.tail_more(e, v, xs, w, far, p, c, c0, end, item, k2, r, h, i, side, dir, f, t, n, top, gy, g1, g2, g3, fit, q,
    (%g2 : M.Yes(Mo.taker(Some{p}, _, dir, f, item))
     %g1 : M.Yes(Mo.taker(_, List.get(&2, G.Cell, G.cells_of(w), far), dir, f, item))
     go), st, fu)

def lands_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +t: B.Tick, +i: Nat, +item: Nat, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +n: Nat, +top: Nat, +dir: Game.Rot, +f: B.From,
  +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, v, xs, w), +fu: Pu.Fuel(n, top, w), +go: M.Yes(Mo.takes(G.cells_of(w), item, Mo.Door{Some{far}, dir, f, G.part_at(S.h_parts(e), Some{far})})),
  fo: Rd.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), far, far, C.Tail{end, item, k2, r, h, i, side}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Ph.More(e, v, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}, k2, n, top, Mo.land(Mo.Door{Some{far}, dir, f, G.part_at(S.h_parts(e), Some{far})}, item, t, w)):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  lands_at_in(e, v, xs, w, t, i, item, far, end, k2, r, h, side, n, top, dir, f, gy, st, fu, go, p, c, c0, g1, g2, g3, fit, q)

def moved_when(b: Bool, +u: Nat, +k: Nat, +k2: Nat, +h: Nat) -> {Nat.add(C.when(b, Nat.add(Nat.mul(u, k2), h)), C.when(b, Nat.mul(u, 1n+k))) == Nat.add(C.when(b, Nat.add(Nat.mul(u, 1n+k2), h)), C.when(b, Nat.mul(u, k))) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Nat, Nat.mul(u, 1n+k), Nat.add(u, Nat.mul(u, k)), A.mul_succ(u, k)) : {Nat.add(Nat.add(Nat.mul(u, k2), h), _) == Nat.add(Nat.add(Nat.mul(u, 1n+k2), h), Nat.mul(u, k)) : Nat}
      %Equal.sym(Nat, Nat.mul(u, 1n+k2), Nat.add(u, Nat.mul(u, k2)), A.mul_succ(u, k2)) : {Nat.add(Nat.add(Nat.mul(u, k2), h), Nat.add(u, Nat.mul(u, k))) == Nat.add(Nat.add(_, h), Nat.mul(u, k)) : Nat}
      Lg.four_moved(u, Nat.mul(u, k), Nat.mul(u, k2), h)

# The link had 1 + k, its end k2: now k and 1 + k2.
def sum_moved(+e: S.Hall, +item: Nat, +it: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +i: Nat) ->
    {Nat.add(Ta.val(S.h_q(e), Ta.InLine{it, Sp.r_m(S.h_r(e))}, C.Tail{end, item, k2, r, h, i, side}), Ta.val(S.h_q(e), Ta.InLine{it, Sp.r_m(S.h_r(e))}, C.Link{True{}, item, 1n+k, odd, had, far})) ==
      Nat.add(Ta.val(S.h_q(e), Ta.InLine{it, Sp.r_m(S.h_r(e))}, C.Tail{end, item, 1n+k2, r, h, i, side}), Ta.val(S.h_q(e), Ta.InLine{it, Sp.r_m(S.h_r(e))}, C.Link{False{}, item, k, False{}, True{}, far})) : Nat}:
  moved_when(Nat.is_eq(item, it), Nat.mul(Sp.r_m(S.h_r(e)), G.ticks_of(Sp.r_mk(S.h_r(e)))), k, k2, h)

# The spots after an item went from the link at i to its end.
def went(+xs: +List<C.Spot>, +i: Nat, +item: Nat, +k: Nat, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot) -> +List<C.Spot>:
  List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far})

def went_same(+e: S.Hall, +xs: +List<C.Spot>, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +it: Nat, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>},
  +gi: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}) -> {Sc.stock(e, it, went(xs, i, item, k, far, end, k2, r, h, side)) == Sc.stock(e, it, xs) : Nat}:
  Ph.sum_two(S.h_q(e), xs, far, i, Ta.InLine{it, Sp.r_m(S.h_r(e))}, C.Tail{end, item, k2, r, h, i, side}, C.Tail{end, item, 1n+k2, r, h, i, side}, C.Link{True{}, item, 1n+k, odd, had, far}, C.Link{False{}, item, k, False{}, True{}, far}, gy, gi,
    sum_moved(e, item, it, k, odd, had, far, end, k2, r, h, side, i))

def others_went(+e: S.Hall, +xs: +List<C.Spot>, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, n: Nat, +it: Nat, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>},
  +gi: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}) ->
    {Co.others(S.h_q(e), went(xs, i, item, k, far, end, k2, r, h, side), item, Sp.r_m(S.h_r(e)), n, it) == Co.others(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)), n, it) : +List<Nat>}:
  match n:
    case 0n:
      {==}
    case 1n++l:
      +zs = {went(xs, i, item, k, far, end, k2, r, h, side) : +List<C.Spot>}
      +b = {Bool.not(Nat.is_eq(it, item)) : Bool}
      Co.cons_is(C.when(b, Sc.stock(e, it, zs)), C.when(b, Sc.stock(e, it, xs)), Co.others(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)), l, 1n+it), Co.others(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)), l, 1n+it),
        Equal.cong(Nat, Nat, z => C.when(b, z), Sc.stock(e, it, zs), Sc.stock(e, it, xs), went_same(e, xs, i, item, k, odd, had, far, end, k2, r, h, side, it, gy, gi)),
        others_went(e, xs, i, item, k, odd, had, far, end, k2, r, h, side, l, 1n+it, gy, gi))

def five_went(+e: S.Hall, +xs: +List<C.Spot>, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>},
  +gi: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}) ->
    {Co.five(S.h_q(e), went(xs, i, item, k, far, end, k2, r, h, side), item, Sp.r_m(S.h_r(e))) == Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e))) : Co.Five}:
  +a = {C.Tail{end, item, k2, r, h, i, side} : C.Spot}
  +b = {C.Tail{end, item, 1n+k2, r, h, i, side} : C.Spot}
  +x = {C.Link{True{}, item, 1n+k, odd, had, far} : C.Spot}
  +y = {C.Link{False{}, item, k, False{}, True{}, far} : C.Spot}
  five_two(S.h_q(e), xs, went(xs, i, item, k, far, end, k2, r, h, side), item, Sp.r_m(S.h_r(e)), went_same(e, xs, i, item, k, odd, had, far, end, k2, r, h, side, item, gy, gi), others_went(e, xs, i, item, k, odd, had, far, end, k2, r, h, side, Sc.items(e), 0n, gy, gi),
    Ph.sum_two(S.h_q(e), xs, far, i, Ta.Yet{}, a, b, x, y, gy, gi, {==}), Ph.sum_two(S.h_q(e), xs, far, i, Ta.Did{}, a, b, x, y, gy, gi, {==}), Ph.sum_two(S.h_q(e), xs, far, i, Ta.Worth{}, a, b, x, y, gy, gi, {==}))

# The outlets: first the link, then its end.
def outs_moved(+qq: Ta.Of, +bs: +List<Nat>, +xs: +List<C.Spot>, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +ne: M.No(Nat.is_eq(i, far)), +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>},
  +ten: M.Yes(Nat.is_lt(k, 10n)), +ou: Ta.Outlets(qq, bs, xs, 0n, 0n)) -> Ta.Outlets(qq, bs, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far}), 0n, 0n):
  %Equal.sym(+List<C.Spot>, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far}), List.set(&2, C.Spot, List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, False{}, True{}, far}), far, C.Tail{end, item, 1n+k2, r, h, i, side}), Ph.set_swap(xs, far, i, C.Tail{end, item, 1n+k2, r, h, i, side}, C.Link{False{}, item, k, False{}, True{}, far}, Lg.turn_ne(i, far, ne))) : Ta.Outlets(qq, bs, _, 0n, 0n)
  Ph.outlets_phase(qq, bs, List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, False{}, True{}, far}), 0n, 0n, far, C.Tail{end, item, k2, r, h, i, side}, C.Tail{end, item, 1n+k2, r, h, i, side}, far_gone(xs, i, far, C.Link{False{}, item, k, False{}, True{}, far}, C.Tail{end, item, k2, r, h, i, side}, ne, gy), {==}, {==},
    ({==}, ({==}, (%Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, False{}, True{}, far}), i), Some{C.Link{False{}, item, k, False{}, True{}, far}}, Ta.get_set(xs, i, C.Link{True{}, item, 1n+k, odd, had, far}, C.Link{False{}, item, k, False{}, True{}, far}, get)) : Tz.Meets(_, end, 1n+k2, r)
      Lg.lag_open(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, False{}, Lg.is_full(1n+k2), end), r, ten)))),
    (%Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, List.set(&2, C.Spot, List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, False{}, True{}, far}), far, C.Tail{end, item, 1n+k2, r, h, i, side}), i), Some{C.Link{False{}, item, k, False{}, True{}, far}}, far_gone(List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, False{}, True{}, far}), far, i, C.Tail{end, item, 1n+k2, r, h, i, side}, C.Link{False{}, item, k, False{}, True{}, far}, Lg.turn_ne(i, far, ne), Ta.get_set(xs, i, C.Link{True{}, item, 1n+k, odd, had, far}, C.Link{False{}, item, k, False{}, True{}, far}, get))) : Sp.Pulls(far, item, _)
      ({==}, {==})),
    Ph.outlets_phase(qq, bs, xs, 0n, 0n, i, C.Link{True{}, item, 1n+k, odd, had, far}, C.Link{False{}, item, k, False{}, True{}, far}, get, {==}, {==}, ({==}, {==}),
      draws(List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, False{}, True{}, far}), i, item, k, False{}, far, end, k2, r, h, side, far_gone(xs, i, far, C.Link{False{}, item, k, False{}, True{}, far}, C.Tail{end, item, k2, r, h, i, side}, ne, gy), Lg.lag_open(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, False{}, Lg.is_full(k2), end), r, ten)), ou))

def sent_after(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +w2: G.Work, +out: G.Work,
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +gi: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +ne: M.No(Nat.is_eq(i, far)), +ten: M.Yes(Nat.is_lt(k, 10n)), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +cl: Ph.Closed(e, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out)) -> Sc.After(e, warm, v, n, top, out):
  (List.set(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far}), (Ph.closed_stand(e, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out, cl), (outs_moved(S.h_q(e), S.p_outs(S.h_p(e)), xs, i, item, k, odd, had, far, end, k2, r, h, side, ne, get, gy, ten, ou), (Ph.closed_fuel(e, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out, cl),
    Le.level_even(e, warm, v, xs, went(xs, i, item, k, far, end, k2, r, h, side), w, out, item, five_went(e, xs, i, item, k, odd, had, far, end, k2, r, h, side, gy, gi),
      A.le_trans(Sl.sold_of(w), Sl.sold_of(w2), Sl.sold_of(out), hs, A.le_of_eq(Sl.sold_of(w2), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w2), Ph.closed_sold(e, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i, C.Link{False{}, item, k, False{}, True{}, far}, n, top, w2, out, cl)))), le)))))

def sent_close_in(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +w2: G.Work,
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +gi: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +ne: M.No(Nat.is_eq(i, far)), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +st: Pu.Stand(e, Some{i}, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), w2), +fu: Pu.Fuel(n, top, w2),
  +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +g2: {List.get(&2, G.Cell, G.cells_of(w2), i) == Some{c} : Maybe<&2, G.Cell>}, +g3: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, 1n+k, odd, had, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, 1n+k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2))) ->  Sc.After(e, warm, v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w2})):
  +ep = {Ph.link_part(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit) : {p == Sp.span_part(far, p) : G.Part}}
  +ten = {Ph.link_ten(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit) : T.Le(1n+k, 10n)}
  sent_after(e, warm, v, top, n, xs, w, i, item, k, odd, had, far, end, k2, r, h, side, w2, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w2}), get, gy, gi, ne, A.lt_of_succ_le(k, 10n, ten), ou, le, hs,
    Ph.stock_close(e, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), w2, i, p, c, c0, C.Link{True{}, item, 1n+k, odd, had, far}, C.Link{False{}, item, k, False{}, True{}, far}, item, k, tk, tu, M.ones(False{}), True{}, n, top, gi, g1, g2, g3,
      Ph.plain_as(p, Some{B.Way{far, Sp.aim_of(p)}}, True{}, Sp.open_of(p), Sp.near_of(p), ep), {==}, {==}, {==}, {==}, link_awake(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit),
      new_fit(S.h_r(e), p, c0, item, k, False{}, far, tk, tu, Ph.link_low(S.h_r(e), p, c, c0, True{}, item, 1n+k, odd, had, far, fit), ep, A.le_trans(k, 1n+k, 10n, A.le_succ(k), ten)), q, st, fu))


def sent_close(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +w2: G.Work,
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +gi: {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +ne: M.No(Nat.is_eq(i, far)), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, warm, v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +st: Pu.Stand(e, Some{i}, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), w2), +fu: Pu.Fuel(n, top, w2),
  fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2), i, i, C.Link{True{}, item, 1n+k, odd, had, far}, S.h_parts(e), G.cells_of(w2), S.h_olds(e))) -> Sc.After(e, warm, v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w2})):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r4
  sent_close_in(e, warm, v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, side, w2, get, gy, gi, ne, ou, le, hs, st, fu, p, c, c0, g1, g2, g3, fit, q)
def end_door_in(+e: S.Hall, +i: Nat, +item: Nat, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +dir: Game.Rot, +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), far) == Some{p} : Maybe<&2, G.Part>}, +fit: Sp.Fit(S.h_r(e), p, C.Tail{end, item, k2, r, h, i, side}, c, c0)) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far})))):
  +ep = {Ph.tail_part(S.h_r(e), p, c, c0, end, item, k2, r, h, i, side, fit) : {p == Sp.exit_part(side, p) : G.Part}}
  (one_door(S.h_parts(e), far, side, p, dir, B.linked(i), item, g1, ep), (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, S.h_parts(e), far), Some{p}, g1) : M.Yes(Mo.plain(_))
    exit_plain(side, p, ep)))

def end_door(+e: S.Hall, +w: G.Work, +i: Nat, +item: Nat, +far: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +dir: Game.Rot, fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), far, far, C.Tail{end, item, k2, r, h, i, side}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far})))):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (fit, q) = r4
  end_door_in(e, i, item, far, end, k2, r, h, side, dir, p, c, c0, g1, fit)

# ---- It sends ----

def sent_at(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +dir: Game.Rot, +ds: +List<G.Cell>, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  +go: M.Yes(Mo.takes(ds, item, Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})})), +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds)) -> Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), Mo.land(Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}, item, t, Mo.recell(w, ds))})):
  +wd = {Mo.recell(w, ds) : G.Work}
  +w2 = {Mo.land(Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}, item, t, wd) : G.Work}
  +ne = {two_places(Nat.is_eq(i, far), xs, i, far, C.Link{True{}, item, 1n+k, odd, had, far}, C.Tail{end, item, k2, r, h, i, side}, {==}, get, gy, {==}, {==}) : M.No(Nat.is_eq(i, far))}
  +sd = {Fu.stand_flip(e, Some{i}, xs, w, ds, fl, st) : Pu.Stand(e, Some{i}, xs, wd)}
  +mo = {lands_at(e, Some{i}, xs, wd, t, i, item, far, end, k2, r, h, side, n, top, dir, B.linked(i), gy, sd, Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu),
    (%Equal.sym(+List<G.Cell>, G.cells_of(wd), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}))
      go), Fi.found(e, Some{i}, xs, wd, far, C.Tail{end, item, k2, r, h, i, side}, gy, sd)) : Ph.More(e, Some{i}, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}, k2, n, top, w2)}
  +s2 = {Ph.more_stand(e, Some{i}, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}, k2, n, top, w2, mo) : Pu.Stand(e, Some{i}, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), w2)}
  +gi = {far_gone(xs, far, i, C.Tail{end, item, 1n+k2, r, h, i, side}, C.Link{True{}, item, 1n+k, odd, had, far}, Lg.turn_ne(i, far, ne), get) : {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}}
  sent_close(e, B.warm_of(t), v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, side, w2, get, gy, gi, ne, ou, le,
    A.le_trans(Sl.sold_of(w), Sl.sold_of(wd), Sl.sold_of(w2), A.le_of_eq(Sl.sold_of(w), Sl.sold_of(wd), Equal.sym(Nat, Sl.sold_of(wd), Sl.sold_of(w), Sl.sold_same(w, ds))), Sd.land_sold(Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}, item, t, wd)),
    s2, Ph.more_fuel(e, Some{i}, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}, k2, n, top, w2, mo), Fi.found(e, Some{i}, List.set(&2, C.Spot, xs, far, C.Tail{end, item, 1n+k2, r, h, i, side}), w2, i, C.Link{True{}, item, 1n+k, odd, had, far}, gi, s2))

def sent_in(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +dir: Game.Rot, +ds: +List<G.Cell>, +d: Mo.Door, +w2: G.Work, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w),
  +pl: M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far}))), +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds), in: Mo.In(d, [Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}]), +go: M.Yes(Mo.takes(G.cells_of(w), item, d)), +eo: {w2 == Mo.land(d, item, t, Mo.recell(w, ds)) : G.Work}) -> Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w2})):
  match in:
    case Inr{no}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w2})), no)
    case Inl{+ed}:
      %Equal.sym(G.Work, w2, Mo.land(d, item, t, Mo.recell(w, ds)), eo) : Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), _}))
      %ed : Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), Mo.land(_, item, t, Mo.recell(w, ds))}))
      sent_at(e, t, v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, side, dir, ds, get, gy, ou, le, st, fu,
        (%Mo.takes_same(Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}, S.h_parts(e), G.cells_of(w), ds, item, fl, ((({==}, pl)), Unit{})) : M.Yes(_)
          %Equal.sym(Mo.Door, Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}, d, ed) : M.Yes(Mo.takes(G.cells_of(w), item, _))
          go), fl)

def sent(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +dir: Game.Rot, +w2: G.Work, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, 1n+k, odd, had, far}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +dr: M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far})))),
  l: Mo.Landing(S.h_parts(e), t, item, [Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}], w, w2)) -> Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w2})):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (in, l4) = l3
  (go, eo) = l4
  sent_in(e, t, v, top, n, xs, w, i, item, k, odd, had, far, tk, tu, end, k2, r, h, side, dir, ds, d, w2, get, gy, ou, le, st, fu, M.snd({Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), dir, B.linked(i), item) == [Mo.Door{Some{far}, dir, B.linked(i), G.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far}))), dr), fl, in, go, eo)

# ---- What it does with both signs up ----

def Goes(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +n: Nat, +top: Nat, +i: Nat, +r: G.Moved) -> Data:
  Sc.After(e, B.warm_of(t), v, n, top, G.settle(i, r))

def now_shut(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +far: Nat, +k: Nat, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +r1: G.Moved, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, True{}, True{}, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, True{}, True{}, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, True{}, True{}, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +mt: T.Le(Lg.lag_of(Nat.is_lt(k, 10n), Lg.lag(True{}, True{}, True{}, Lg.is_full(k2), end)), r),
  +er: {r1 == G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w} : G.Moved}, no: {k == 0n : Nat} | {Mo.any(Ln.door(S.h_parts(e), i, far, Sp.aim_of(p), Sp.ore(Sp.r_mk(S.h_r(e)), item)), G.cells_of(w), En.item(Sp.ore(Sp.r_mk(S.h_r(e)), item))) == False{} : Bool}) -> Goes(e, t, v, n, top, i, r1):
  match no:
    case Inl{+z}:
      %Equal.sym(G.Moved, r1, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w}, er) : Goes(e, t, v, n, top, i, _)
      shut(e, t, v, top, n, xs, w, i, p, c, c0, item, True{}, True{}, far, k, False{}, tk, tu, end, k2, r, h, side, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, Lg.lag_open(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, False{}, Lg.is_full(k2), end), r,
        (%Equal.sym(Nat, k, 0n, z) : M.Yes(Nat.is_lt(_, 10n))
          {==})))
    case Inr{+a}:
      %Equal.sym(G.Moved, r1, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, M.ones(False{}), True{}), w}, er) : Goes(e, t, v, n, top, i, _)
      shut(e, t, v, top, n, xs, w, i, p, c, c0, item, True{}, True{}, far, k, False{}, tk, tu, end, k2, r, h, side, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, Lg.lag_room(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, False{}, Lg.is_full(k2), end), Lg.lag(True{}, True{}, True{}, Lg.is_full(k2), end), r,
        Lg.lag_same(Lg.is_full(k2), end, full_found(e, Some{i}, w, i, item, far, end, k2, r, h, side, Sp.aim_of(p), 
          a, Fi.found(e, Some{i}, xs, w, far, C.Tail{end, item, k2, r, h, i, side}, gy, st))), mt))

def now_sent(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +far: Nat, k: Nat, +tk: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +r1: G.Moved, +k0: Nat, +w2: G.Work, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, True{}, True{}, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, True{}, True{}, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, True{}, True{}, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>},
  +en: {k == 1n+k0 : Nat}, +er: {r1 == G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k0, tk, tu, M.ones(False{}), True{}), w2} : G.Moved}, l: Mo.Landing(S.h_parts(e), t, En.item(Sp.ore(Sp.r_mk(S.h_r(e)), item)), Ln.door(S.h_parts(e), i, far, Sp.aim_of(p), Sp.ore(Sp.r_mk(S.h_r(e)), item)), w, w2)) -> Goes(e, t, v, n, top, i, r1):
  match k:
    case 0n:
      Empty.absurd(Goes(e, t, v, n, top, i, r1), A.true_false(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), 0n, 1n+k0, en)))
    case 1n++k:
      +dr = {end_door(e, w, i, item, far, end, k2, r, h, side, Sp.aim_of(p), Fi.found(e, Some{i}, xs, w, far, C.Tail{end, item, k2, r, h, i, side}, gy, st)) : M.Both({Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), Sp.aim_of(p), B.linked(i), item) == [Mo.Door{Some{far}, Sp.aim_of(p), B.linked(i), G.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far}))))}
      %Equal.sym(G.Moved, r1, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k0, tk, tu, M.ones(False{}), True{}), w2}, er) : Goes(e, t, v, n, top, i, _)
      %Lg.pred_eq(k, k0, en) : Goes(e, t, v, n, top, i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), _, tk, tu, M.ones(False{}), True{}), w2})
      sent(e, t, v, top, n, xs, w, i, item, k, True{}, True{}, far, tk, tu, end, k2, r, h, side, Sp.aim_of(p), w2, get, gy, ou, le, st, fu, dr,
        (%M.fst({Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), Sp.aim_of(p), B.linked(i), item) == [Mo.Door{Some{far}, Sp.aim_of(p), B.linked(i), G.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far}))), dr) : Mo.Landing(S.h_parts(e), t, item, _, w, w2)
          l))

def now_is(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +far: Nat, +k: Nat, +tu: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +r1: G.Moved, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, True{}, True{}, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, True{}, True{}, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, True{}, True{}, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +mt: T.Le(Lg.lag_of(Nat.is_lt(k, 10n), Lg.lag(True{}, True{}, True{}, Lg.is_full(k2), end)), r),
  s: Ln.Sends(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, 0n, tu, S.h_parts(e), t, i, far, Sp.aim_of(p), w, r1)) -> Goes(e, t, v, n, top, i, r1):
  (+tk, s1) = s
  match s1:
    case Inl{a}:
      (er, no) = a
      now_shut(e, t, v, top, n, xs, w, i, p, c, c0, item, far, k, tk, tu, end, k2, r, h, side, r1, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, mt, er, no)
    case Inr{a}:
      (+k0, a1) = a
      (+w2, a2) = a1
      (en, a3) = a2
      (er, l) = a3
      now_sent(e, t, v, top, n, xs, w, i, p, c, c0, item, far, k, tk, tu, end, k2, r, h, side, r1, k0, w2, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, en, er, l)

# ---- Its update ----

def part_cell(+p: G.Part, +c: G.Cell, +p2: G.Part, +c2: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +ep: {p == p2 : G.Part}, +ec: {c == c2 : G.Cell}) -> {G.update(Some{p}, c, parts, t, i, w) == G.update(Some{p2}, c2, parts, t, i, w) : G.Moved}:
  %ep : {G.update(Some{p}, c, parts, t, i, w) == G.update(Some{_}, c2, parts, t, i, w) : G.Moved}
  %ec : {G.update(Some{p}, c, parts, t, i, w) == G.update(Some{p}, _, parts, t, i, w) : G.Moved}
  {==}

def update_is(+mk: G.Maker, +p: G.Part, +c: G.Cell, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +ep: {p == Sp.span_part(far, p) : G.Part}, +ec: {c == Sp.stock_cell(mk, item, k, M.ones(odd), had, c) : G.Cell},
  +lit: M.Yes(Bool.not(had) || B.warm_of(t))) -> {G.update(Some{p}, c, parts, t, i, w) == Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(mk, item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), parts, t, i, far, Sp.aim_of(p), w) : G.Moved}:
  %Lg.counts(had, B.warm_of(t), lit) : {G.update(Some{p}, c, parts, t, i, w) == Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), _)), Sp.ore(mk, item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), _), parts, t, i, far, Sp.aim_of(p), w) : G.Moved}
  %Dn.link_updates(Sp.ore(mk, item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, Sp.open_of(p), Sp.near_of(p), parts, t, i, far, Sp.aim_of(p), w) : {G.update(Some{p}, c, parts, t, i, w) == _ : G.Moved}
  part_cell(p, c, Sp.span_part(far, p), Sp.stock_cell(mk, item, k, M.ones(odd), had, c), parts, t, i, w, ep, ec)

def wait_go(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +odd2: Bool, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +lg: T.Le(Lg.lag_of(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, odd2, Lg.is_full(k2), end)), r)) ->
    Goes(e, t, v, n, top, i, Ln.links(False{}, Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w)):
  %Equal.sym(G.Moved, Ln.links(False{}, Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w), G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), True{}), w},
      Ln.waits(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd2), S.h_parts(e), t, i, far, Sp.aim_of(p), w)) : Goes(e, t, v, n, top, i, _)
  shut(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, odd2, Sp.take_of(c), Sp.scan_of(c), end, k2, r, h, side, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, lg)

def goes_by(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, odd: Bool, had: Bool, +far: Nat, +k: Nat, +end: Bool, +k2: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), +gy: {List.get(&2, C.Spot, xs, far) == Some{C.Tail{end, item, k2, r, h, i, side}} : Maybe<&2, C.Spot>}, +mt: T.Le(Lg.lag_of(Nat.is_lt(k, 10n), Lg.lag(True{}, had, odd, Lg.is_full(k2), end)), r)) -> Goes(e, t, v, n, top, i, Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), S.h_parts(e), t, i, far, Sp.aim_of(p), w)):
  match odd had:
    case True{} True{}:
      now_is(e, t, v, top, n, xs, w, i, p, c, c0, item, far, k, Sp.scan_of(c), end, k2, r, h, side, Ln.links(Nat.is_le(2n, Nat.add(M.ones(True{}), M.ones(True{}))), Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(True{}), M.ones(True{})), S.h_parts(e), t, i, far, Sp.aim_of(p), w), get, gp, gc, g0, fit, q, st, ou, fu, le, gy, mt,
        Ln.sends_is(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), 2n, S.h_parts(e), t, i, far, Sp.aim_of(p), w, S.b_valves(e, xs, G.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, xs, w, st))))
    case True{} False{}:
      wait_go(e, t, v, top, n, xs, w, i, p, c, c0, item, True{}, False{}, far, k, True{}, end, k2, r, h, side, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, Lg.lag_room(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, True{}, Lg.is_full(k2), end), Lg.lag(True{}, False{}, True{}, Lg.is_full(k2), end), r, Lg.lag_wait(True{}, False{}, Lg.is_full(k2), end, {==}), mt))
    case False{} True{}:
      wait_go(e, t, v, top, n, xs, w, i, p, c, c0, item, False{}, True{}, far, k, True{}, end, k2, r, h, side, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, Lg.lag_room(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, True{}, Lg.is_full(k2), end), Lg.lag(True{}, True{}, False{}, Lg.is_full(k2), end), r, Lg.lag_wait(False{}, True{}, Lg.is_full(k2), end, {==}), mt))
    case False{} False{}:
      wait_go(e, t, v, top, n, xs, w, i, p, c, c0, item, False{}, False{}, far, k, False{}, end, k2, r, h, side, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, Lg.lag_room(Nat.is_lt(k, 10n), Lg.lag(False{}, True{}, False{}, Lg.is_full(k2), end), Lg.lag(True{}, False{}, False{}, Lg.is_full(k2), end), r, Lg.lag_wait(False{}, False{}, Lg.is_full(k2), end, {==}), mt))

# A linked phase conveyor is updated.
law hop_is:
  for +e: S.Hall
  for +t: B.Tick
  for +v: Sc.Eve
  for +top: Nat
  for +n: Nat
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +i: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +item: Nat
  for +odd: Bool
  for +had: Bool
  for +far: Nat
  for +k: Nat
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}
  for +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}
  for +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}
  for +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}
  for +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0)
  for +q: Sp.Queue(i, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, w)
  for +le: Sc.Level(e, B.warm_of(t), v, xs, w)
  for +lit: Fm.Lit(B.warm_of(t), S.h_olds(e))
  Goes(e, t, v, n, top, i, G.update(Some{p}, c, S.h_parts(e), t, i, w))

def hop_end(+e: S.Hall, +t: B.Tick, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +odd: Bool, +had: Bool, +far: Nat, +k: Nat, +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +g0: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0), +q: Sp.Queue(i, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), en: Ended(i, True{}, item, k, odd, had, List.get(&2, C.Spot, xs, far))) -> Goes(e, t, v, n, top, i, Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), S.h_parts(e), t, i, far, Sp.aim_of(p), w)):
  (+end, r1) = en
  (+k2, r2) = r1
  (+r, r3) = r2
  (+h, r4) = r3
  (+side, r5) = r4
  (gy, mt) = r5
  goes_by(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, end, k2, r, h, side, get, gp, gc, g0, fit, q, st, ou, fu, le, gy, mt)

def hop_is(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, get, gp, gc, g0, fit, q, st, ou, fu, le, lit):
  %Equal.sym(G.Moved, G.update(Some{p}, c, S.h_parts(e), t, i, w), Ln.links(Nat.is_le(2n, Nat.add(M.ones(odd), M.ones(had))), Sp.ore(Sp.r_mk(S.h_r(e)), item), k, Sp.take_of(c), Sp.scan_of(c), Nat.add(M.ones(odd), M.ones(had)), S.h_parts(e), t, i, far, Sp.aim_of(p), w), update_is(Sp.r_mk(S.h_r(e)), p, c, item, k, odd, had, far, S.h_parts(e), t, i, w, Ph.link_part(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), Ph.link_cell(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit),
      lit_had(had, B.warm_of(t), S.h_olds(e), i, c0, g0, Ph.link_kept(S.h_r(e), p, c, c0, True{}, item, k, odd, had, far, fit), lit))) : Goes(e, t, v, n, top, i, _)
  hop_end(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, get, gp, gc, g0, fit, q, st, ou, fu, le, ended(List.get(&2, C.Spot, xs, far), i, True{}, item, k, odd, had, Tz.tie_at(xs, i, C.Link{True{}, item, k, odd, had, far}, get, M.snd(Ta.Owes(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), Sp.Ties(xs, xs, 0n), ou))))
