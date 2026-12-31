import Base
import ./Arith.bend as A
import ./GenAutoRefuse.bend as Rf
import ./GenAutoOk.bend as Ok
import ./GenAutoDoor.bend as D
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenAutoRead.bend as Rd
import ./GenPhaseLag.bend as Lg
import ./GenAutoCaps.bend as Ca
import ./GenAutoCount.bend as Co
import ./GenAutoFire.bend as Fi
import ./GenAutoFlow.bend as Fw
import ./GenAutoFull.bend as Fl
import ./GenAutoGoes.bend as Go
import ./GenAutoHop.bend as Ho
import ./GenAutoLevel.bend as Le
import ./GenAutoOpen.bend as Op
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
import ./GenAutoTall.bend as Tl
import ./GenAutoTally.bend as Ta
import ./GenAutoTies.bend as Tz
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLuck.bend as Lu
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./GenPhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The end of a phase conveyor is updated: it hands an item to a maker, or every maker is full.

# ---- All full ----

# What the site asks of the item, and that no maker needs what it makes.
def Asks(+e: S.Hall, +item: Nat) -> Data:
  M.Both(M.Yes(Ok.used(Fm.mk_of(e), item)), M.Both(M.Yes(C.line_ok(Fm.mk_of(e), Fm.k_of(e), Sp.r_short(S.h_r(e)), item, C.Thru{0n})), Go.Free(Fm.mk_of(e))))

def asks_free(+e: S.Hall, +item: Nat, h: Asks(e, item)) -> Go.Free(Sp.r_mk(S.h_r(e))):
  (a, b) = h
  (c, d) = b
  d

def asks_line(+e: S.Hall, +item: Nat, h: Asks(e, item)) -> M.Yes(C.line_ok(Fm.mk_of(e), Fm.k_of(e), Sp.r_short(S.h_r(e)), item, C.Thru{0n})):
  (a, b) = h
  (c, d) = b
  c

def asks_used(+e: S.Hall, +item: Nat, h: Asks(e, item)) -> M.Yes(Ok.used(Fm.mk_of(e), item)):
  (a, b) = h
  a

def full_make(+k: Nat, +mk: G.Maker, +cells: +List<G.Cell>, +item: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(mk), item))), +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +get: {List.get(&2, G.Cell, cells, k) == Some{G.Craft{mk, held, p, turn}} : Maybe<&2, G.Cell>}, r: Op.Shuts(D.Mouth{k}, item, parts, cells)) -> T.Le(G.cap_of(mk), G.nth0(held, item)):
  (+d, r1) = r
  (re, r2) = r1
  (pa, no) = r2
  Fl.full_shut(k, mk, cells, item, use, held, p, turn, get, (d, (pa, no)))

def full_spot(x: C.Spot, +k: Nat, +i: Nat, +ru: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +parts: +List<G.Part>, +cells: +List<G.Cell>, +item: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(Sp.r_mk(ru)), item))), +ws: +List<B.Way>, +va: Mo.Valves(parts, cells), +get: {List.get(&2, G.Cell, cells, k) == Some{c} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(ru, p, x, c, c0),
  +so: M.Yes(Bool.not(D.is_make(Some{In.kind(x)})) || D.some_way(ws, D.Mouth{k}, parts, i, item)), +no: Mo.Nobody(ws, parts, cells, B.plain(i), item)) -> Fl.full_at(x, Sp.r_mk(ru), item):
  match x:
    case C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      full_make(k, Sp.r_mk(ru), cells, item, use, held, Sp.clock_of(c), Sp.turn_of(c), parts,
        Equal.trans(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, k), Some{c}, Some{G.Craft{Sp.r_mk(ru), held, Sp.clock_of(c), Sp.turn_of(c)}}, get,
          Equal.cong(G.Cell, Maybe<&2, G.Cell>, z => Some{z}, c, G.Craft{Sp.r_mk(ru), held, Sp.clock_of(c), Sp.turn_of(c)}, Fi.melt_cell(ru, p, c, c0, fresh, did, held, steps, rest, fit))),
        Op.shuts_ways(ws, i, D.Mouth{k}, item, parts, cells, va, so, no))
    case C.Head{fresh, it, quick, due, h}:
      Unit{}
    case C.Drain{fresh, quick, side, due, s}:
      Unit{}
    case C.Idle{fresh}:
      Unit{}
    case C.Link{fresh, lit, lk, odd, had, far}:
      Unit{}
    case C.Tail{fresh, lit, lk, lr, lh, from, side}:
      Unit{}
    case C.Rest{}:
      Unit{}

def full_all(parts: +List<G.Part>, xs: +List<C.Spot>, cs: +List<G.Cell>, os: +List<G.Cell>, +ru: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +i: Nat, +all: +List<G.Part>, +cells: +List<G.Cell>, +item: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(Sp.r_mk(ru)), item))), +ws: +List<B.Way>, +va: Mo.Valves(all, cells),
  +good: Sp.Good(parts, xs, cs, os, ru, todo, done, k), +su: Fl.Sub(cs, cells, k), +so: M.Yes(Ok.reaches_by(In.kinds_of(xs), k, ws, all, i, item)), +no: Mo.Nobody(ws, all, cells, B.plain(i), item)) -> Fl.Full(xs, Sp.r_mk(ru), item):
  match parts xs cs os:
    case +parts Nil{} +cs +os:
      Unit{}
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Con{+c0, +or}:
      (g1, g2) = good
      (fit, q) = g1
      (get, su2) = su
      (full_spot(x, k, i, ru, p, c, c0, all, cells, item, use, ws, va, get, fit, M.left(Bool.not(D.is_make(Some{In.kind(x)})) || D.some_way(ws, D.Mouth{k}, all, i, item), Ok.reaches_by(In.kinds_of(r), 1n+k, ws, all, i, item), so), no),
        full_all(ps, r, cr, or, ru, todo, done, 1n+k, i, all, cells, item, use, ws, va, g2, su2, M.right(Bool.not(D.is_make(Some{In.kind(x)})) || D.some_way(ws, D.Mouth{k}, all, i, item), Ok.reaches_by(In.kinds_of(r), 1n+k, ws, all, i, item), so), no))
    case Nil{} Con{+x, +r} +cs +os:
      Empty.absurd(Fl.Full(x <> r, Sp.r_mk(ru), item), good)
    case Con{+p, +ps} Con{+x, +r} Nil{} +os:
      Empty.absurd(Fl.Full(x <> r, Sp.r_mk(ru), item), good)
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Nil{}:
      Empty.absurd(Fl.Full(x <> r, Sp.r_mk(ru), item), good)

def use_of(+mk: G.Maker, +item: Nat, +h: M.Yes(Ok.used(mk, item))) -> M.Yes(G.needed(G.nth0(G.needs_of(mk), item))):
  %Equal.sym(Bool, Nat.is_lt(0n, C.need(mk, item)), Nat.is_le(1n, C.need(mk, item)), A.lt_succ_le(0n, C.need(mk, item))) : M.Yes(_)
  M.right(Nat.is_lt(item, M.len(G.needs_of(mk))), Nat.is_le(1n, C.need(mk, item)), h)

def full_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +lk: Asks(e, item), +ws: +List<B.Way>, +st: Pu.Stand(e, v, xs, w), +so: M.Yes(Ok.reaches_by(S.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), +no: Mo.Nobody(ws, S.h_parts(e), G.cells_of(w), B.plain(i), item)) -> Fl.Full(xs, Sp.r_mk(S.h_r(e)), item):
  full_all(S.h_parts(e), xs, G.cells_of(w), S.h_olds(e), S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), 0n, i, S.h_parts(e), G.cells_of(w), item, use_of(Fm.mk_of(e), item, asks_used(e, item, lk)), ws,
    S.b_valves(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)),
    S.b_good(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)), Fl.sub_self(G.cells_of(w)),
    (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), S.b_kinds(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st))) : M.Yes(Ok.reaches_by(_, 0n, ws, S.h_parts(e), i, item))
      so), no)

# ---- Two spots on top of the full makers ----

def full_set(xs: +List<C.Spot>, j: Nat, +mk: G.Maker, +item: Nat, +y: C.Spot, +fy: Fl.full_at(y, mk, item), +h: Fl.Full(xs, mk, item)) -> Fl.Full(List.set(&2, C.Spot, xs, j, y), mk, item):
  match xs j:
    case Nil{} j:
      Unit{}
    case Con{+x, +r} 0n:
      (a, b) = h
      (fy, b)
    case Con{+x, +r} 1n+j:
      (a, b) = h
      (a, full_set(r, j, mk, item, y, fy, b))

def makers_set(xs: +List<C.Spot>, j: Nat, +x: C.Spot, +y: C.Spot, +nx: M.No(D.is_make(Some{In.kind(x)})), +ny: M.No(D.is_make(Some{In.kind(y)})), +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) -> {Ok.makers_in(In.kinds_of(List.set(&2, C.Spot, xs, j, y))) == Ok.makers_in(In.kinds_of(xs)) : Nat}:
  match xs j:
    case Nil{} j:
      {==}
    case Con{+a, +r} 0n:
      %Equal.sym(C.Spot, a, x, Su.some_is(~C.Spot, a, x, e)) : {Nat.add(M.ones(D.is_make(Some{In.kind(y)})), Ok.makers_in(In.kinds_of(r))) == Nat.add(M.ones(D.is_make(Some{In.kind(_)})), Ok.makers_in(In.kinds_of(r))) : Nat}
      %Equal.sym(Bool, D.is_make(Some{In.kind(x)}), False{}, nx) : {Nat.add(M.ones(D.is_make(Some{In.kind(y)})), Ok.makers_in(In.kinds_of(r))) == Nat.add(M.ones(_), Ok.makers_in(In.kinds_of(r))) : Nat}
      %Equal.sym(Bool, D.is_make(Some{In.kind(y)}), False{}, ny) : {Nat.add(M.ones(_), Ok.makers_in(In.kinds_of(r))) == Ok.makers_in(In.kinds_of(r)) : Nat}
      {==}
    case Con{+a, +r} 1n+j:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(D.is_make(Some{In.kind(a)})), z), Ok.makers_in(In.kinds_of(List.set(&2, C.Spot, r, j, y))), Ok.makers_in(In.kinds_of(r)), makers_set(r, j, x, y, nx, ny, e))

def full_two(+zs: +List<C.Spot>, +i: Nat, +j: Nat, +r: Sp.Rule, +item: Nat, +x: C.Spot, +y: C.Spot, +nx: M.No(D.is_make(Some{In.kind(x)})), +ny: M.No(D.is_make(Some{In.kind(y)})), +ne: M.No(Nat.is_eq(j, i)),
  +gx: {List.get(&2, C.Spot, zs, i) == Some{x} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, zs, j) == Some{y} : Maybe<&2, C.Spot>}, +h: Fl.Full(zs, Sp.r_mk(r), item)) -> Ca.Fills(r, item, zs, Nat.add(Ta.val(Ca.of(r), Ta.InLine{item, Sp.r_m(r)}, x), Ta.val(Ca.of(r), Ta.InLine{item, Sp.r_m(r)}, y))):
  +o = {C.Idle{False{}} : C.Spot}
  +ys = {List.set(&2, C.Spot, zs, j, o) : +List<C.Spot>}
  +a = {Ca.full_one(ys, i, r, item, x, nx, Ho.far_gone(zs, j, i, o, x, ne, gx), full_set(zs, j, Sp.r_mk(r), item, o, Unit{}, h)) : Ca.Fills(r, item, ys, Ta.val(Ca.of(r), Ta.InLine{item, Sp.r_m(r)}, x))}
  Lg.two_on(Nat.mul(Sp.r_m(r), Nat.mul(Ca.tank(r), Ok.makers_in(In.kinds_of(zs)))), Ta.val(Ca.of(r), Ta.InLine{item, Sp.r_m(r)}, x), Ta.val(Ca.of(r), Ta.InLine{item, Sp.r_m(r)}, y), Ta.sum(Ca.of(r), zs, Ta.InLine{item, Sp.r_m(r)}), Ta.sum(Ca.of(r), ys, Ta.InLine{item, Sp.r_m(r)}),
    (%makers_set(zs, j, y, o, ny, {==}, gy) : T.Le(Nat.add(Nat.mul(Sp.r_m(r), Nat.mul(Ca.tank(r), _)), Ta.val(Ca.of(r), Ta.InLine{item, Sp.r_m(r)}, x)), Ta.sum(Ca.of(r), ys, Ta.InLine{item, Sp.r_m(r)}))
      a), Ta.sum_set(Ca.of(r), zs, j, Ta.InLine{item, Sp.r_m(r)}, y, o, gy))

# ---- The numbers of the line ----

def ones_tail(+q: Ta.Of, +item: Nat, +m: Nat, n: Nat, +i: Nat, +fresh: Bool, +a: Nat, +r: Nat, +h: Nat, +fresh2: Bool, +b: Nat, +r2: Nat, +h2: Nat, +from: Nat, +side: Game.Rot) ->
    {Co.ones_of(q, C.Tail{fresh, item, a, r, h, from, side}, item, m, n, i) == Co.ones_of(q, C.Tail{fresh2, item, b, r2, h2, from, side}, item, m, n, i) : +List<Nat>}:
  match q n:
    case Ta.Of{+mk, +short} 0n:
      {==}
    case Ta.Of{+mk, +short} 1n++k:
      +x = {Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), a), h) : Nat}
      +y = {Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), b), h2) : Nat}
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, item)), C.when(Nat.is_eq(item, i), x)), C.when(Bool.not(Nat.is_eq(i, item)), C.when(Nat.is_eq(item, i), y)), Co.ones_of(Ta.Of{mk, short}, C.Tail{fresh, item, a, r, h, from, side}, item, m, k, 1n+i), Co.ones_of(Ta.Of{mk, short}, C.Tail{fresh2, item, b, r2, h2, from, side}, item, m, k, 1n+i),
        Fw.other_one(Nat.is_eq(i, item), i, item, x, y, {==}), ones_tail(Ta.Of{mk, short}, item, m, k, 1n+i, fresh, a, r, h, fresh2, b, r2, h2, from, side))

# The sum of the item itself.
def tail_here(+mk: G.Maker, +short: Nat, +ys: +List<C.Spot>, +i: Nat, +item: Nat, +m: Nat, +fresh: Bool, +a: Nat, +r: Nat, +h: Nat, +b: Nat, +r2: Nat, +h2: Nat, +from: Nat, +side: Game.Rot, +get: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{fresh, item, a, r, h, from, side}} : Maybe<&2, C.Spot>}) ->
    {Nat.add(Ta.sum(Ta.Of{mk, short}, List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, b, r2, h2, from, side}), Ta.InLine{item, m}), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), a), h)) == Nat.add(Ta.sum(Ta.Of{mk, short}, ys, Ta.InLine{item, m}), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), b), h2)) : Nat}:
  +zs = {List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, b, r2, h2, from, side}) : +List<C.Spot>}
  %A.is_eq_refl(item) : {Nat.add(Ta.sum(Ta.Of{mk, short}, zs, Ta.InLine{item, m}), C.when(_, Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), a), h))) == Nat.add(Ta.sum(Ta.Of{mk, short}, ys, Ta.InLine{item, m}), C.when(_, Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), b), h2))) : Nat}
  Ta.sum_set(Ta.Of{mk, short}, ys, i, Ta.InLine{item, m}, C.Tail{fresh, item, a, r, h, from, side}, C.Tail{False{}, item, b, r2, h2, from, side}, get)

# xs: at the start of the update, ys: at its end with the old spot.
def flow_go(+mk: G.Maker, +short: Nat, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +i: Nat, +item: Nat, +fresh: Bool, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +side: Game.Rot, +m: Nat, +get: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{fresh, item, n, r, h, from, side}} : Maybe<&2, C.Spot>},
  +f: {Co.more_here(Nat.mul(k, Nat.mul(m, G.ticks_of(mk))), Co.five(Ta.Of{mk, short}, ys, item, m)) == Co.more_here(Nat.mul(n, Nat.mul(m, G.ticks_of(mk))), Co.five(Ta.Of{mk, short}, xs, item, m)) : Co.Five}) ->
    {Co.more_here(h, Co.five(Ta.Of{mk, short}, List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}), item, m)) == Co.more_here(h2, Co.five(Ta.Of{mk, short}, xs, item, m)) : Co.Five}:
  +o = {Ta.Of{mk, short} : Ta.Of}
  +x = {C.Tail{fresh, item, n, r, h, from, side} : C.Spot}
  +y = {C.Tail{False{}, item, k, r2, h2, from, side} : C.Spot}
  +zs = {List.set(&2, C.Spot, ys, i, y) : +List<C.Spot>}
  +q = {Nat.mul(m, G.ticks_of(mk)) : Nat}
  +c = {Co.items_of(o) : Nat}
  +lf = {Co.more_here(Nat.mul(k, q), Co.five(o, ys, item, m)) : Co.Five}
  +rf = {Co.more_here(Nat.mul(n, q), Co.five(o, xs, item, m)) : Co.Five}
  Co.five_is(Nat.add(Ta.sum(o, zs, Ta.InLine{item, m}), h), Co.others(o, zs, item, m, c, 0n), Ta.sum(o, zs, Ta.Yet{}), Ta.sum(o, zs, Ta.Did{}), Ta.sum(o, zs, Ta.Worth{}),
    Nat.add(Ta.sum(o, xs, Ta.InLine{item, m}), h2), Co.others(o, xs, item, m, c, 0n), Ta.sum(o, xs, Ta.Yet{}), Ta.sum(o, xs, Ta.Did{}), Ta.sum(o, xs, Ta.Worth{}),
    Fw.flow_eq(Ta.sum(o, zs, Ta.InLine{item, m}), Ta.sum(o, ys, Ta.InLine{item, m}), Ta.sum(o, xs, Ta.InLine{item, m}), q, n, k, h, h2, tail_here(mk, short, ys, i, item, m, fresh, n, r, h, k, r2, h2, from, side, get), Equal.cong(Co.Five, Nat, z => Fw.c_here(z), lf, rf, f)),
    Equal.trans(+List<Nat>, Co.others(o, zs, item, m, c, 0n), Co.others(o, ys, item, m, c, 0n), Co.others(o, xs, item, m, c, 0n), Co.others_same(o, ys, i, x, y, item, m, c, 0n, get, ones_tail(o, item, m, c, 0n, fresh, n, r, h, False{}, k, r2, h2, from, side)), Equal.cong(Co.Five, +List<Nat>, z => Fw.c_other(z), lf, rf, f)),
    Equal.trans(Nat, Ta.sum(o, zs, Ta.Yet{}), Ta.sum(o, ys, Ta.Yet{}), Ta.sum(o, xs, Ta.Yet{}), Ta.sum_same(o, ys, i, Ta.Yet{}, x, y, get, {==}), Equal.cong(Co.Five, Nat, z => Fw.c_yet(z), lf, rf, f)),
    Equal.trans(Nat, Ta.sum(o, zs, Ta.Did{}), Ta.sum(o, ys, Ta.Did{}), Ta.sum(o, xs, Ta.Did{}), Ta.sum_same(o, ys, i, Ta.Did{}, x, y, get, {==}), Equal.cong(Co.Five, Nat, z => Fw.c_did(z), lf, rf, f)),
    Equal.trans(Nat, Ta.sum(o, zs, Ta.Worth{}), Ta.sum(o, ys, Ta.Worth{}), Ta.sum(o, xs, Ta.Worth{}), Ta.sum_same(o, ys, i, Ta.Worth{}, x, y, get, {==}), Equal.cong(Co.Five, Nat, z => Fw.c_worth(z), lf, rf, f)))

def flow_tail(+ru: Sp.Rule, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +i: Nat, +item: Nat, +fresh: Bool, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +side: Game.Rot, +get: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{fresh, item, n, r, h, from, side}} : Maybe<&2, C.Spot>},
  +f: {Co.more_here(Nat.mul(k, Sp.item_worth(ru)), Co.five(Ca.of(ru), ys, item, Sp.r_m(ru))) == Co.more_here(Nat.mul(n, Sp.item_worth(ru)), Co.five(Ca.of(ru), xs, item, Sp.r_m(ru))) : Co.Five}) ->
    {Co.more_here(h, Co.five(Ca.of(ru), List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}), item, Sp.r_m(ru))) == Co.more_here(h2, Co.five(Ca.of(ru), xs, item, Sp.r_m(ru))) : Co.Five}:
  flow_go(Sp.r_mk(ru), Sp.r_short(ru), xs, ys, i, item, fresh, n, k, r, r2, h, h2, from, side, Sp.r_m(ru), get, f)

# A maker got the item.
def flow_gave(a: Co.Five, +q: Nat, +k: Nat) -> {Co.more_here(Nat.mul(k, q), Co.more_here(q, a)) == Co.more_here(Nat.mul(1n+k, q), a) : Co.Five}:
  match a:
    case Co.Five{+x, +o, +y, +d, +w}:
      Co.five_is(Nat.add(Nat.add(x, q), Nat.mul(k, q)), o, y, d, w, Nat.add(x, Nat.add(q, Nat.mul(k, q))), o, y, d, w, Lg.gave_num(x, q, Nat.mul(k, q)), {==}, {==}, {==}, {==})

def here_go(a: Co.Five, b: Co.Five, +g: Nat, +g2: Nat, +e: {Fw.c_here(Co.more_here(g, a)) == Fw.c_here(Co.more_here(g2, b)) : Nat}) -> {Nat.add(g, Fw.c_here(a)) == Nat.add(g2, Fw.c_here(b)) : Nat}:
  match a b:
    case Co.Five{+x, +x1, +x2, +x3, +x4} Co.Five{+y, +y1, +y2, +y3, +y4}:
      Equal.trans(Nat, Nat.add(g, x), Nat.add(x, g), Nat.add(g2, y), A.add_comm(g, x), Equal.trans(Nat, Nat.add(x, g), Nat.add(y, g2), Nat.add(g2, y), e, A.add_comm(y, g2)))

def here_eq(+g: Nat, +g2: Nat, +a: Co.Five, +b: Co.Five, +e: {Co.more_here(g, a) == Co.more_here(g2, b) : Co.Five}) -> {Nat.add(g, Fw.c_here(a)) == Nat.add(g2, Fw.c_here(b)) : Nat}:
  here_go(a, b, g, g2, Equal.cong(Co.Five, Nat, z => Fw.c_here(z), Co.more_here(g, a), Co.more_here(g2, b), e))

# As in GenAutoGauge.
def less_num(+g: Nat, +g2: Nat, +s: Nat, +s2: Nat, +le: T.Le(g2, g), +e: {Nat.add(g, s2) == Nat.add(g2, s) : Nat}) -> T.Le(s2, s):
  T.lin(T.Claim{T.V{3n}, T.V{2n}}, [T.Claim{T.V{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}], [g, g2, s, s2], (le, (A.le_of_eq(Nat.add(g, s2), Nat.add(g2, s), e), Unit{})), {==})

def same_num(+g: Nat, +s: Nat, +s2: Nat, +e: {Nat.add(g, s2) == Nat.add(g, s) : Nat}) -> {s2 == s : Nat}:
  A.le_antisym(s2, s, less_num(g, g, s, s2, A.le_refl(g), e), less_num(g, g, s2, s, A.le_refl(g), Equal.sym(Nat, Nat.add(g, s2), Nat.add(g, s), e)))

def line_same(+v: Nat, +mb: Nat, +g: Nat, +g2: Nat, +s: Nat, +s2: Nat, +y: Nat, +e: {Nat.add(g, s2) == Nat.add(g2, s) : Nat}, +le: T.Le(g2, g), h: St.OneOf({g2 == g : Nat}, T.Le(Nat.add(mb, Nat.mul(v, y)), s2))) -> Tl.Line(v, mb, s, s2, y):
  match h:
    case Inl{+x}:
      (less_num(g, g2, s, s2, le, e), Inl{same_num(g, s, s2, (%x : {Nat.add(g, s2) == Nat.add(_, s) : Nat}
        e))})
    case Inr{x}:
      (less_num(g, g2, s, s2, le, e), Inr{x})

# What the makers use in a tick, m times. O: that with the credit of one tick.
def owed_most(+n: Nat, +m: Nat, +k: Nat, +o: Nat, +a: T.Le(o, Nat.mul(m, k))) -> T.Le(Nat.mul(n, o), Nat.mul(m, Nat.mul(k, n))):
  %A.mul_comm(n, k) : T.Le(Nat.mul(n, o), Nat.mul(m, _))
  %Fm.eight(n, m, k) : T.Le(Nat.mul(n, o), _)
  A.mul_le_mul_l(n, o, Nat.mul(m, k), a)

def four_most(+m: Nat, +u: Nat, +t: Nat, +b: T.Le(Nat.mul(4n, u), Nat.mul(1n, t))) -> T.Le(Nat.mul(4n, Nat.mul(m, u)), Nat.mul(m, t)):
  %Equal.sym(Nat, Nat.mul(4n, Nat.mul(m, u)), Nat.mul(m, Nat.mul(4n, u)), Fm.eight(4n, m, u)) : T.Le(_, Nat.mul(m, t))
  A.mul_le_mul_l(m, Nat.mul(4n, u), t, (%A.one_mul(t) : T.Le(Nat.mul(4n, u), _)
    b))

# What comes in during three ticks is less than an item.
def owed_few(+u: Nat, +w: Nat, +o: Nat, +a: T.Le(o, u), +b: T.Le(Nat.mul(4n, u), w)) -> T.Le(Nat.mul(3n, o), Nat.mul(5n, w)):
  T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.Times{4n, T.V{1n}}, T.V{2n}}], [o, u, w], (A.mul_le_mul_l(3n, o, u, a), (b, Unit{})), {==})

def link_owed(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +item: Nat, +fi: Fm.Firm(e, t, z)) -> T.Le(Sp.item_owed(S.h_r(e), item), Nat.mul(Sp.r_m(S.h_r(e)), Nat.mul(Fm.k_of(e), C.need(Fm.mk_of(e), item)))):
  owed_most(C.need(Fm.mk_of(e), item), Sp.r_m(S.h_r(e)), Fm.k_of(e), Sp.r_owed(S.h_r(e)), Fm.firm_owed(e, t, z, fi))

def link_few(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +item: Nat, +fi: Fm.Firm(e, t, z), +lk: Asks(e, item)) -> T.Le(Nat.mul(3n, Sp.item_owed(S.h_r(e), item)), Nat.mul(5n, Sp.item_worth(S.h_r(e)))):
  +u = {Nat.mul(Fm.k_of(e), C.need(Fm.mk_of(e), item)) : Nat}
  owed_few(Nat.mul(Sp.r_m(S.h_r(e)), u), Sp.item_worth(S.h_r(e)), Sp.item_owed(S.h_r(e), item), link_owed(e, t, z, item, fi),
    four_most(Sp.r_m(S.h_r(e)), u, G.ticks_of(Fm.mk_of(e)), M.left(C.spare(Fm.mk_of(e), Fm.k_of(e), item, 4n, 1n), C.plenty(Fm.mk_of(e), Fm.k_of(e), Sp.r_short(S.h_r(e)), item, C.Thru{0n}, 3n, 25n), asks_line(e, item, lk))))

# Makers still to be updated are makers.
def yet_one(q: Ta.Of, x: C.Spot) -> T.Le(Ta.val(q, Ta.Yet{}, x), M.ones(D.is_make(Some{In.kind(x)}))):
  match q x:
    case Ta.Of{+mk, +short} C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      Op.ones_one(fresh)
    case Ta.Of{+mk, +short} C.Head{+fresh, +it, +quick, +due, +h}:
      {==}
    case Ta.Of{+mk, +short} C.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Ta.Of{+mk, +short} C.Idle{+fresh}:
      {==}
    case Ta.Of{+mk, +short} C.Link{+fresh, +it, +n, +odd, +had, +far}:
      {==}
    case Ta.Of{+mk, +short} C.Tail{+fresh, +it, +n, +r, +h, +from, +side}:
      {==}
    case Ta.Of{+mk, +short} C.Rest{}:
      {==}

def yet_most(+q: Ta.Of, zs: +List<C.Spot>) -> T.Le(Ta.sum(q, zs, Ta.Yet{}), Ok.makers_in(In.kinds_of(zs))):
  match zs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      A.add_le_add(Ta.val(q, Ta.Yet{}, x), M.ones(D.is_make(Some{In.kind(x)})), Ta.sum(q, r, Ta.Yet{}), Ok.makers_in(In.kinds_of(r)), yet_one(q, x), yet_most(q, r))

# u = 1 + short, y makers are still to come.
def yet_num(+m: Nat, +n: Nat, +u: Nat, +y: Nat, +k: Nat, +h: T.Le(y, k)) -> T.Le(Nat.mul(Nat.mul(Nat.mul(m, n), u), y), Nat.mul(u, Nat.mul(m, Nat.mul(k, n)))):
  +e = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(m, n), u), k), Nat.mul(Nat.mul(m, n), Nat.mul(u, k)), Nat.mul(u, Nat.mul(Nat.mul(m, n), k)), A.mul_assoc(Nat.mul(m, n), u, k), Fm.eight(Nat.mul(m, n), u, k)) : {Nat.mul(Nat.mul(Nat.mul(m, n), u), k) == Nat.mul(u, Nat.mul(Nat.mul(m, n), k)) : Nat}}
  %A.mul_comm(n, k) : T.Le(Nat.mul(Nat.mul(Nat.mul(m, n), u), y), Nat.mul(u, Nat.mul(m, _)))
  %A.mul_assoc(m, n, k) : T.Le(Nat.mul(Nat.mul(Nat.mul(m, n), u), y), Nat.mul(u, _))
  %e : T.Le(Nat.mul(Nat.mul(Nat.mul(m, n), u), y), _)
  A.mul_le_mul_l(Nat.mul(Nat.mul(m, n), u), y, k, h)

def plenty_left(+m: Nat, +b: Nat, +u: Nat, +p: Nat, +s: Nat, +h: T.Le(Nat.mul(m, Nat.add(b, Nat.mul(Nat.add(u, 3n), p))), s)) -> T.Le(Nat.add(Nat.mul(m, b), Nat.add(Nat.mul(u, Nat.mul(m, p)), Nat.mul(3n, Nat.mul(m, p)))), s):
  %A.add_mul(u, 3n, Nat.mul(m, p)) : T.Le(Nat.add(Nat.mul(m, b), _), s)
  %Fm.eight(m, Nat.add(u, 3n), p) : T.Le(Nat.add(Nat.mul(m, b), _), s)
  %A.mul_add(m, b, Nat.mul(Nat.add(u, 3n), p)) : T.Le(_, s)
  h

def plenty_right(+m: Nat, +t: Nat, +c: Nat, +k: Nat) -> {Nat.mul(m, Nat.mul(t, Nat.add(Nat.mul(c, k), 25n))) == Nat.add(Nat.mul(m, Nat.mul(Nat.mul(t, c), k)), Nat.mul(Nat.mul(m, t), 25n)) : Nat}:
  %Equal.sym(Nat, Nat.mul(t, Nat.add(Nat.mul(c, k), 25n)), Nat.add(Nat.mul(t, Nat.mul(c, k)), Nat.mul(t, 25n)), A.mul_add(t, Nat.mul(c, k), 25n)) : {Nat.mul(m, _) == Nat.add(Nat.mul(m, Nat.mul(Nat.mul(t, c), k)), Nat.mul(Nat.mul(m, t), 25n)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(t, c), k), Nat.mul(t, Nat.mul(c, k)), A.mul_assoc(t, c, k)) : {Nat.mul(m, Nat.add(Nat.mul(t, Nat.mul(c, k)), Nat.mul(t, 25n))) == Nat.add(Nat.mul(m, _), Nat.mul(Nat.mul(m, t), 25n)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(m, t), 25n), Nat.mul(m, Nat.mul(t, 25n)), A.mul_assoc(m, t, 25n)) : {Nat.mul(m, Nat.add(Nat.mul(t, Nat.mul(c, k)), Nat.mul(t, 25n))) == Nat.add(Nat.mul(m, Nat.mul(t, Nat.mul(c, k))), _) : Nat}
  A.mul_add(m, Nat.mul(t, Nat.mul(c, k)), Nat.mul(t, 25n))

# b: the brim, a: the full makers, w: an item, u: what all makers use in a tick, o: the credit of a tick.
def stuck_num(+b: Nat, +q: Nat, +u: Nat, +a: Nat, +w: Nat, +o: Nat, +g: Nat, +s: Nat, +y: Nat, +h1: T.Le(Nat.add(b, Nat.add(q, Nat.mul(3n, u))), Nat.add(a, Nat.mul(w, 25n))), +h2: T.Le(o, u), +h3: T.Le(Nat.mul(5n, w), Nat.add(g, Nat.mul(3n, o))), +h4: T.Le(Nat.add(a, Nat.add(Nat.mul(w, 20n), g)), s), +h5: T.Le(y, q)) -> T.Le(Nat.add(b, y), s):
  +k1 = {(%A.mul_comm(w, 25n) : T.Le(Nat.add(b, Nat.add(q, Nat.mul(3n, u))), Nat.add(a, _))
    h1) : T.Le(Nat.add(b, Nat.add(q, Nat.mul(3n, u))), Nat.add(a, Nat.mul(25n, w)))}
  +k4 = {(%A.mul_comm(w, 20n) : T.Le(Nat.add(a, Nat.add(_, g)), s)
    h4) : T.Le(Nat.add(a, Nat.add(Nat.mul(20n, w), g)), s)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{8n}}, T.V{7n}},
    [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{3n, T.V{2n}}}}, T.Plus{T.V{3n}, T.Times{25n, T.V{4n}}}}, T.Claim{T.Times{3n, T.V{5n}}, T.Times{3n, T.V{2n}}}, T.Claim{T.Times{5n, T.V{4n}}, T.Plus{T.V{6n}, T.Times{3n, T.V{5n}}}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.Times{20n, T.V{4n}}, T.V{6n}}}, T.V{7n}}, T.Claim{T.V{8n}, T.V{1n}}],
    [b, q, u, a, w, o, g, s, y], (k1, (A.mul_le_mul_l(3n, o, u, h2), (h3, (k4, (h5, Unit{}))))), {==})

def both_when(b: Bool, +a: Nat, +x: Nat, +y: Nat, +s: Nat, +e: M.Yes(b), +h: T.Le(Nat.add(a, Nat.add(C.when(b, x), C.when(b, y))), s)) -> T.Le(Nat.add(a, Nat.add(x, y)), s):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(T.Le(Nat.add(a, Nat.add(x, y)), s), M.clash(e))

# What the site's check says, m times.
def link_brim(+e: S.Hall, +item: Nat, +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item)) ->
    T.Le(Nat.add(Sc.full(e, item), Nat.add(Nat.mul(1n+Sp.r_short(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Nat.mul(Fm.k_of(e), C.need(Fm.mk_of(e), item)))), Nat.mul(3n, Nat.mul(Sp.r_m(S.h_r(e)), Nat.mul(Fm.k_of(e), C.need(Fm.mk_of(e), item)))))),
      Nat.add(Nat.mul(Sp.r_m(S.h_r(e)), Nat.mul(Ca.tank(S.h_r(e)), Fm.k_of(e))), Nat.mul(Sp.item_worth(S.h_r(e)), 25n))):
  +m = {Sp.r_m(S.h_r(e)) : Nat}
  +mk = {Fm.mk_of(e) : G.Maker}
  +k = {Fm.k_of(e) : Nat}
  +u = {1n+Sp.r_short(S.h_r(e)) : Nat}
  +p = {Nat.mul(k, C.need(mk, item)) : Nat}
  +b = {C.brim(mk, k, item, C.Thru{0n}) : Nat}
  +s = {Nat.mul(G.ticks_of(mk), Nat.add(Nat.mul(G.cap_of(mk), k), 25n)) : Nat}
  %Equal.sym(Bool, Fm.by_link(S.p_kinds(S.h_p(e)), item), True{}, bl) : T.Le(Nat.add(Nat.mul(m, C.brim(mk, k, item, Fm.lip_of(_))), Nat.add(Nat.mul(u, Nat.mul(m, p)), Nat.mul(3n, Nat.mul(m, p)))), Nat.add(Nat.mul(m, Nat.mul(Ca.tank(S.h_r(e)), k)), Nat.mul(Sp.item_worth(S.h_r(e)), 25n)))
  %plenty_right(m, G.ticks_of(mk), G.cap_of(mk), k) : T.Le(Nat.add(Nat.mul(m, b), Nat.add(Nat.mul(u, Nat.mul(m, p)), Nat.mul(3n, Nat.mul(m, p)))), _)
  plenty_left(m, b, u, p, Nat.mul(m, s), A.mul_le_mul_l(m, Nat.add(b, Nat.mul(Nat.add(u, 3n), p)), s, M.right(C.spare(mk, k, item, 4n, 1n), C.plenty(mk, k, Sp.r_short(S.h_r(e)), item, C.Thru{0n}, 3n, 25n), asks_line(e, item, lk))))

def makers_are(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Maybe<&2, Nat>, +zs: +List<C.Spot>, +w: G.Work, +st: Pu.Stand(e, v, zs, w), +fi: Fm.Firm(e, t, z)) -> {Ok.makers_in(In.kinds_of(zs)) == Fm.k_of(e) : Nat}:
  %Equal.sym(+List<C.Spot>, In.kinds_of(zs), S.p_kinds(S.h_p(e)), S.b_kinds(e, zs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, zs, w, st))) : {Ok.makers_in(_) == Fm.k_of(e) : Nat}
  Fm.firm_makes(e, t, z, fi)

# Both ends are full and so is every maker: the line has all it needs.
def stuck_full(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +zs: +List<C.Spot>, +i: Nat, +from: Nat, +side: Game.Rot, +item: Nat, +n: Nat, +r: Nat, +g: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)),
  +hk: {Ok.makers_in(In.kinds_of(zs)) == Fm.k_of(e) : Nat}, +fi: Fm.Firm(e, t, z), +lk: Asks(e, item), +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +hg: T.Le(Nat.mul(5n, Sp.item_worth(S.h_r(e))), Nat.add(g, Nat.mul(3n, Sp.item_owed(S.h_r(e), item)))),
  +gx: {List.get(&2, C.Spot, zs, i) == Some{C.Tail{False{}, item, n, r, g, from, side}} : Maybe<&2, C.Spot>}, +gy: {List.get(&2, C.Spot, zs, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, +fu: Fl.Full(zs, Sp.r_mk(S.h_r(e)), item)) -> T.Le(Nat.add(Sc.full(e, item), Nat.mul(Sc.most(e, item), Sc.yet(e, zs))), Sc.stock(e, item, zs)):
  +m = {Sp.r_m(S.h_r(e)) : Nat}
  +nn = {C.need(Fm.mk_of(e), item) : Nat}
  +uu = {1n+Sp.r_short(S.h_r(e)) : Nat}
  +a = {Nat.mul(m, Nat.mul(Ca.tank(S.h_r(e)), Fm.k_of(e))) : Nat}
  +w = {Sp.item_worth(S.h_r(e)) : Nat}
  stuck_num(Sc.full(e, item), Nat.mul(uu, Nat.mul(m, Nat.mul(Fm.k_of(e), nn))), Nat.mul(m, Nat.mul(Fm.k_of(e), nn)), a, w, Sp.item_owed(S.h_r(e), item), g, Sc.stock(e, item, zs), Nat.mul(Sc.most(e, item), Sc.yet(e, zs)),
    link_brim(e, item, bl, lk), link_owed(e, t, z, item, fi), hg,
    Lg.twenty(w, n, n3, a, g, Sc.stock(e, item, zs), hn, h3,
      both_when(Nat.is_eq(item, item), a, Nat.add(Nat.mul(w, n), g), Nat.mul(w, n3), Sc.stock(e, item, zs), A.is_eq_refl(item),
        (%hk : T.Le(Nat.add(Nat.mul(m, Nat.mul(Ca.tank(S.h_r(e)), _)), Nat.add(C.when(Nat.is_eq(item, item), Nat.add(Nat.mul(w, n), g)), C.when(Nat.is_eq(item, item), Nat.mul(w, n3)))), Sc.stock(e, item, zs))
          full_two(zs, i, from, S.h_r(e), item, C.Tail{False{}, item, n, r, g, from, side}, C.Link{fr, item, n3, odd, had, i}, {==}, {==}, ne, gx, gy, fu)))),
    yet_num(m, nn, uu, Sc.yet(e, zs), Fm.k_of(e), (%hk : T.Le(Sc.yet(e, zs), _)
      yet_most(S.h_q(e), zs))))

# ---- The end of the update ----

def tail_awake(+r0: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +n: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +fit: Sp.Fit(r0, p, C.Tail{fresh, item, n, r, h, from, side}, c, c0)) -> {G.cell_asleep(c) == False{} : Bool}:
  %Equal.sym(G.Cell, c, Sp.stock_cell(Sp.r_mk(r0), item, n, Sp.count_of(c), Sp.had_of(c), c), Ph.tail_cell(r0, p, c, c0, fresh, item, n, r, h, from, side, fit)) : {G.cell_asleep(_) == False{} : Bool}
  Dn.stock_wakes(Sp.ore(Sp.r_mk(r0), item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c))

# What the link at the other end asks.
def meets(+ys: +List<C.Spot>, +from: Nat, +i: Nat, +item: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +k: Nat, +r2: Nat, +gl: {List.get(&2, C.Spot, ys, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, +lg: T.Le(Lg.lag_of(Nat.is_lt(n3, 10n), Lg.lag(fr, had, odd, Lg.is_full(k), False{})), r2)) -> Tz.Meets(List.get(&2, C.Spot, ys, from), False{}, k, r2):
  %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, ys, from), Some{C.Link{fr, item, n3, odd, had, i}}, gl) : Tz.Meets(_, False{}, k, r2)
  lg

def pulls(+zs: +List<C.Spot>, +from: Nat, +i: Nat, +item: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +gl: {List.get(&2, C.Spot, zs, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}) -> Sp.Pulls(i, item, List.get(&2, C.Spot, zs, from)):
  %Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, zs, from), Some{C.Link{fr, item, n3, odd, had, i}}, gl) : Sp.Pulls(i, item, _)
  ({==}, {==})

def exit_after(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n0: Nat, +ys: +List<C.Spot>, +w2: G.Work, +i: Nat, +item: Nat, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +side: Game.Rot, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +out: G.Work,
  +gx: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +gl: {List.get(&2, C.Spot, ys, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, +ne: M.No(Nat.is_eq(from, i)), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), ys, 0n, 0n), +lg: T.Le(Lg.lag_of(Nat.is_lt(n3, 10n), Lg.lag(fr, had, odd, Lg.is_full(k), False{})), r2),
  +cl: Ph.Closed(e, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}, n0, top, w2, out), +lv: Sc.Level(e, warm, v, List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}), out)) -> Sc.After(e, warm, v, n0, top, out):
  (List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}), (Ph.closed_stand(e, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}, n0, top, w2, out, cl),
    (Ph.outlets_phase(S.h_q(e), S.p_outs(S.h_p(e)), ys, 0n, 0n, i, C.Tail{True{}, item, n, r, h, from, side}, C.Tail{False{}, item, k, r2, h2, from, side}, gx, {==}, {==}, ({==}, ({==}, meets(ys, from, i, item, fr, n3, odd, had, k, r2, gl, lg))),
      pulls(List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}), from, i, item, fr, n3, odd, had, Ho.far_gone(ys, i, from, C.Tail{False{}, item, k, r2, h2, from, side}, C.Link{fr, item, n3, odd, had, i}, Lg.turn_ne(from, i, ne), gl)), ou),
    (Ph.closed_fuel(e, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}, n0, top, w2, out, cl), lv))))

def exit_closed_in(+e: S.Hall, +top: Nat, +n0: Nat, +ys: +List<C.Spot>, +w2: G.Work, +i: Nat, +item: Nat, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool,
  +gx: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +kn: T.Le(k, 10n), +hh: T.Le(h2, h), +dp: T.Le(Nat.add(h2, Nat.mul(r2, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))), +st: Pu.Stand(e, Some{i}, ys, w2), +fu: Pu.Fuel(n0, top, w2),
  +p: G.Part, +c: G.Cell, +c0: G.Cell, +g1: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +g2: {List.get(&2, G.Cell, G.cells_of(w2), i) == Some{c} : Maybe<&2, G.Cell>}, +g3: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Tail{True{}, item, n, r, h, from, side}, c, c0), +q: Sp.Queue(i, C.Tail{True{}, item, n, r, h, from, side}, c, Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2))) -> Ph.Closed(e, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}, n0, top, w2, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2})):
  +ep = {Ph.tail_part(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, side, fit) : {p == Sp.exit_part(side, p) : G.Part}}
  +lw = {Ph.tail_low(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, side, fit) : M.Both(M.No(Sp.is_craft(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h))}
  Ph.stock_close(e, ys, w2, i, p, c, c0, C.Tail{True{}, item, n, r, h, from, side}, C.Tail{False{}, item, k, r2, h2, from, side}, item, k, tk, tu, count, hd, n0, top, gx, g1, g2, g3, Ho.exit_plain(side, p, ep), {==}, {==}, {==}, {==}, tail_awake(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, side, fit),
    ((M.fst(M.No(Sp.is_craft(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h), lw), Rf.under_low(Sp.r_cap(S.h_r(e)), item, h, h2, hh, M.snd(M.No(Sp.is_craft(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h), lw))),
      ((ep, {==}), (kn, dp))), q, st, fu)

def exit_closed(+e: S.Hall, +top: Nat, +n0: Nat, +ys: +List<C.Spot>, +w2: G.Work, +i: Nat, +item: Nat, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool,
  +gx: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +kn: T.Le(k, 10n), +hh: T.Le(h2, h), +dp: T.Le(Nat.add(h2, Nat.mul(r2, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))), +st: Pu.Stand(e, Some{i}, ys, w2), +fu: Pu.Fuel(n0, top, w2),
  fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2), i, i, C.Tail{True{}, item, n, r, h, from, side}, S.h_parts(e), G.cells_of(w2), S.h_olds(e))) -> Ph.Closed(e, ys, i, C.Tail{False{}, item, k, r2, h2, from, side}, n0, top, w2, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2})):
  (p, r1) = fo
  (c, r3) = r1
  (c0, r4) = r3
  (gs, r5) = r4
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r5
  exit_closed_in(e, top, n0, ys, w2, i, item, n, k, r, r2, h, h2, from, side, tk, tu, count, hd, gx, kn, hh, dp, st, fu, p, c, c0, g1, g2, g3, fit, q)

# The line may go down only when it is stuck.
def exit_level(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +w: G.Work, +out: G.Work, +item: Nat, +h: Nat, +h2: Nat, +hh: T.Le(h2, h),
  +fv: {Co.more_here(h, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(h2, Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +ei: St.OneOf({h2 == h : Nat}, T.Le(Nat.add(Sc.full(e, item), Nat.mul(Sc.most(e, item), Sc.yet(e, zs))), Sc.stock(e, item, zs))),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), +lv: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  Le.level_five(e, warm, v, xs, zs, w, out, item, h, h2, fv,
    Le.line_yet(Sc.most(e, item), Sc.full(e, item), Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, xs), Sc.yet(e, zs),
      Equal.cong(Co.Five, Nat, z => Fw.c_yet(z), Co.more_here(h, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)))), Co.more_here(h2, Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))), fv),
      line_same(Sc.most(e, item), Sc.full(e, item), h, h2, Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, zs), here_eq(h, h2, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e))), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e))), fv), hh, ei)), hs, lv)

# ---- The other end ----

def Linked(+ys: +List<C.Spot>, +from: Nat, +i: Nat, +item: Nat, +n: Nat, +r: Nat) -> Data:
  Sigma<&2, &2, Bool, +fr => Sigma<&2, &2, Nat, +n3 => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => M.Both({List.get(&2, C.Spot, ys, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, T.Le(Lg.lag_of(Nat.is_lt(n3, 10n), Lg.lag(fr, had, odd, Lg.is_full(n), True{})), r))>>>>

def Pulled(+i: Nat, +item: Nat, +y: Maybe<&2, C.Spot>) -> Data:
  Sigma<&2, &2, Bool, +fr => Sigma<&2, &2, Nat, +n3 => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => {y == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}>>>>

def pulled_go(+i: Nat, +item: Nat, +fr: Bool, +it: Nat, +n3: Nat, +odd: Bool, +had: Bool, +far: Nat, +a: {it == item : Nat}, +b: {far == i : Nat}) -> Pulled(i, item, Some{C.Link{fr, it, n3, odd, had, far}}):
  (fr, (n3, (odd, (had, (%a : {Some{C.Link{fr, it, n3, odd, had, far}} == Some{C.Link{fr, _, n3, odd, had, i}} : Maybe<&2, C.Spot>}
    %b : {Some{C.Link{fr, it, n3, odd, had, far}} == Some{C.Link{fr, it, n3, odd, had, _}} : Maybe<&2, C.Spot>}
    {==})))))

def pulled(y: Maybe<&2, C.Spot>, +i: Nat, +item: Nat, d: Sp.Pulls(i, item, y)) -> Pulled(i, item, y):
  match y:
    case Some{C.Link{+fr, +it, +n3, +odd, +had, +far}}:
      (a, b) = d
      pulled_go(i, item, fr, it, n3, odd, had, far, a, b)
    case None{}:
      Empty.absurd(Pulled(i, item, None{}), d)
    case Some{C.Make{+a0, +a1, +a2, +a3, +a4, +a7, +a8}}:
      Empty.absurd(Pulled(i, item, Some{C.Make{a0, a1, a2, a3, a4, a7, a8}}), d)
    case Some{C.Head{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Pulled(i, item, Some{C.Head{a0, a1, a2, a3, a4}}), d)
    case Some{C.Drain{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Pulled(i, item, Some{C.Drain{a0, a1, a2, a3, a4}}), d)
    case Some{C.Idle{+a0}}:
      Empty.absurd(Pulled(i, item, Some{C.Idle{a0}}), d)
    case Some{C.Tail{+a0, +a1, +a2, +a3, +a4, +a5, +a5s}}:
      Empty.absurd(Pulled(i, item, Some{C.Tail{a0, a1, a2, a3, a4, a5, a5s}}), d)
    case Some{C.Rest{}}:
      Empty.absurd(Pulled(i, item, Some{C.Rest{}}), d)

def drawn_lag(+from: Nat, +fr: Bool, +item: Nat, +n3: Nat, +odd: Bool, +had: Bool, +n: Nat, +r: Nat, +h: Nat, +side: Game.Rot, d: Sp.Drawn(from, fr, item, n3, odd, had, Some{C.Tail{True{}, item, n, r, h, from, side}})) -> T.Le(Lg.lag_of(Nat.is_lt(n3, 10n), Lg.lag(fr, had, odd, Lg.is_full(n), True{})), r):
  (a, d1) = d
  (b, le) = d1
  le

def linked_go(+ys: +List<C.Spot>, +from: Nat, +i: Nat, +item: Nat, +n: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +gx: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +ti: Sp.Ties(ys, ys, 0n), pu: Pulled(i, item, List.get(&2, C.Spot, ys, from))) -> Linked(ys, from, i, item, n, r):
  (+fr, p1) = pu
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, +gl) = p3
  (fr, (n3, (odd, (had, (gl, drawn_lag(from, fr, item, n3, odd, had, n, r, h, side,
    (%gx : Sp.Drawn(from, fr, item, n3, odd, had, _)
      Tz.tie_at(ys, from, C.Link{fr, item, n3, odd, had, i}, gl, ti))))))))

def linked(+qq: Ta.Of, +bs: +List<Nat>, +ys: +List<C.Spot>, +from: Nat, +i: Nat, +item: Nat, +n: Nat, +r: Nat, +h: Nat, +side: Game.Rot, +gx: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +ou: Ta.Outlets(qq, bs, ys, 0n, 0n)) -> Linked(ys, from, i, item, n, r):
  +ti = {M.snd(Ta.Owes(qq, bs, ys, 0n, 0n), Sp.Ties(ys, ys, 0n), ou) : Sp.Ties(ys, ys, 0n)}
  linked_go(ys, from, i, item, n, r, h, side, gx, ti, pulled(List.get(&2, C.Spot, ys, from), i, item, Tz.tie_at(ys, i, C.Tail{True{}, item, n, r, h, from, side}, gx, ti)))

# ---- Three ways out ----

# It keeps what it has.
def exit_quiet(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, C.Spot, xs, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, +lg: T.Le(Lg.lag_of(Nat.is_lt(n3, 10n), Lg.lag(fr, had, odd, Lg.is_full(n), False{})), r), +ne: M.No(Nat.is_eq(from, i))) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w})):
  +out = {G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w}) : G.Work}
  +cl = {exit_closed(e, top, n0, xs, w, i, item, n, n, r, r, h, h, from, side, tk, tu, count, hd, gx, nt, A.le_refl(h), dp, st, fu, Fi.found(e, Some{i}, xs, w, i, C.Tail{True{}, item, n, r, h, from, side}, gx, st)) : Ph.Closed(e, xs, i, C.Tail{False{}, item, n, r, h, from, side}, n0, top, w, out)}
  exit_after(e, B.warm_of(t), v, top, n0, xs, w, i, item, n, n, r, r, h, h, from, side, fr, n3, odd, had, out, gx, gl, ne, ou, lg, cl,
    exit_level(e, B.warm_of(t), v, xs, List.set(&2, C.Spot, xs, i, C.Tail{False{}, item, n, r, h, from, side}), w, out, item, h, h, A.le_refl(h), flow_tail(S.h_r(e), xs, xs, i, item, True{}, n, n, r, r, h, h, from, side, gx, {==}), Inl{{==}},
      A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, C.Tail{False{}, item, n, r, h, from, side}, n0, top, w, out, cl))), lv))

def exit_raised(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, C.Spot, xs, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +fl: Fl.Full(xs, Sp.r_mk(S.h_r(e)), item), +h2: Nat, +hh: T.Le(h2, h), +few: T.Le(Nat.add(h2, Nat.mul(3n, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))), ei: St.OneOf({h2 == h : Nat}, T.Le(Nat.mul(5n, Sp.item_worth(S.h_r(e))), Nat.add(h2, Nat.mul(3n, Sp.item_owed(S.h_r(e), item)))))) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w})):
  +out = {G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w}) : G.Work}
  +zs = {List.set(&2, C.Spot, xs, i, C.Tail{False{}, item, n, 3n, h2, from, side}) : +List<C.Spot>}
  +cl = {exit_closed(e, top, n0, xs, w, i, item, n, n, r, 3n, h, h2, from, side, tk, tu, count, hd, gx, nt, hh, few, st, fu, Fi.found(e, Some{i}, xs, w, i, C.Tail{True{}, item, n, r, h, from, side}, gx, st)) : Ph.Closed(e, xs, i, C.Tail{False{}, item, n, 3n, h2, from, side}, n0, top, w, out)}
  exit_after(e, B.warm_of(t), v, top, n0, xs, w, i, item, n, n, r, 3n, h, h2, from, side, fr, n3, odd, had, out, gx, gl, ne, ou, Lg.lag_three(Nat.is_lt(n3, 10n), fr, had, odd, Lg.is_full(n)), cl,
    exit_level(e, B.warm_of(t), v, xs, zs, w, out, item, h, h2, hh, flow_tail(S.h_r(e), xs, xs, i, item, True{}, n, n, r, 3n, h, h2, from, side, gx, {==}),
      Lg.stuck_or(h2, h, Nat.mul(5n, Sp.item_worth(S.h_r(e))), Nat.add(h2, Nat.mul(3n, Sp.item_owed(S.h_r(e), item))), T.Le(Nat.add(Sc.full(e, item), Nat.mul(Sc.most(e, item), Sc.yet(e, zs))), Sc.stock(e, item, zs)), ei,
        hg => stuck_full(e, t, z, zs, i, from, side, item, n, 3n, h2, fr, n3, odd, had, bl, makers_are(e, t, z, None{}, zs, out, Ph.closed_stand(e, xs, i, C.Tail{False{}, item, n, 3n, h2, from, side}, n0, top, w, out, cl), fi), fi, lk, ne, hn, h3, hg,
          Ta.get_set(xs, i, C.Tail{True{}, item, n, r, h, from, side}, C.Tail{False{}, item, n, 3n, h2, from, side}, gx), Ho.far_gone(xs, i, from, C.Tail{False{}, item, n, 3n, h2, from, side}, C.Link{fr, item, n3, odd, had, i}, Lg.turn_ne(from, i, ne), gl), full_set(xs, i, Sp.r_mk(S.h_r(e)), item, C.Tail{False{}, item, n, 3n, h2, from, side}, Unit{}, fl))),
      A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, C.Tail{False{}, item, n, 3n, h2, from, side}, n0, top, w, out, cl))), lv))

# Both ends are full, and so is every maker.
def exit_raise(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, C.Spot, xs, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +fl: Fl.Full(xs, Sp.r_mk(S.h_r(e)), item), cu: Lg.Cut(h, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)))) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w})):
  (+h2, c1) = cu
  (hh, c2) = c1
  (few, ei) = c2
  exit_raised(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, n, fr, n3, odd, had, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, ne, hn, h3, fl, h2, hh, few, ei)

def exit_none(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +ws: +List<B.Way>, b: Bool, b3: Bool, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +is0: {Nat.is_lt(n, 10n) == b : Bool}, +is3: {Nat.is_lt(n3, 10n) == b3 : Bool}, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, C.Spot, xs, from) == Some{C.Link{fr, item, n3, odd, had, i}} : Maybe<&2, C.Spot>}, +lg: T.Le(Lg.lag_of(Nat.is_lt(n3, 10n), Lg.lag(fr, had, odd, Lg.is_full(n), True{})), r), +ne: M.No(Nat.is_eq(from, i)), +rb: M.Yes(Ok.reaches_by(S.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), no: {n == 0n : Nat} | Mo.Nobody(ws, S.h_parts(e), G.cells_of(w), B.plain(i), item)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w})):
  match b b3 no:
    case True{} b3 no:
      exit_quiet(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, n, fr, n3, odd, had, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, Lg.few_lag(n, Nat.is_lt(n3, 10n), fr, had, odd, r, is0, lg), ne)
    case False{} True{} no:
      exit_quiet(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, n, fr, n3, odd, had, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, Lg.lag_open(Nat.is_lt(n3, 10n), Lg.lag(fr, had, odd, Lg.is_full(n), False{}), r, is3), ne)
    case False{} False{} Inl{+n1}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w})), A.true_false((%is0 : {True{} == _ : Bool}
        %Equal.sym(Nat, n, 0n, n1) : {True{} == Nat.is_lt(_, 10n) : Bool}
        {==})))
    case False{} False{} Inr{+nb}:
      exit_raise(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, n, fr, n3, odd, had, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, ne, A.le_of_lt_false(n, 10n, is0), A.le_of_lt_false(n3, 10n, is3), full_is(e, Some{i}, xs, w, i, item, lk, ws, st, rb, nb),
        Lg.cut(Nat.is_le(Nat.add(h, Nat.mul(3n, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))), h, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), {==}, link_few(e, t, z, item, fi, lk)))

# Every way out goes to makers. As in GenAutoBooks.
def near_all(ws: +List<B.Way>, +y: B.Way, +q: D.Test, +ps: +List<G.Part>, +i: Nat, +item: Nat, +h: M.Yes(D.all_ways(ws, q, ps, i, item)), n: Mo.Near(y, ws)) -> M.Yes(D.every(q, D.beyond(ps, i, item, y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(D.every(q, D.beyond(ps, i, item, y))), n)
    case Con{+x, +r}:
      match n:
        case Inl{e}:
          %e : M.Yes(D.every(q, D.beyond(ps, i, item, _)))
          M.left(D.every(q, D.beyond(ps, i, item, x)), D.all_ways(r, q, ps, i, item), h)
        case Inr{j}:
          near_all(r, y, q, ps, i, item, M.right(D.every(q, D.beyond(ps, i, item, x)), D.all_ways(r, q, ps, i, item), h), j)

def beyond_real(+ps: +List<G.Part>, +i: Nat, +item: Nat, y: B.Way) -> Mo.Real(ps, Mo.beyond(ps, B.plain(i), item, y)):
  match y:
    case B.Way{+to, +dir}:
      Mo.outs_real(3n, G.part_at(ps, Some{to}), ps, Some{to}, dir, B.plain(i), item, {==})

def same_beyond(+ps: +List<G.Part>, +i: Nat, +item: Nat, y: B.Way) -> {Mo.beyond(ps, B.plain(i), item, y) == D.beyond(ps, i, item, y) : +List<Mo.Door>}:
  match y:
    case B.Way{+to, +dir}:
      {==}

# It gave an item to a maker.
def gave_lag(+b: Bool, +k: Nat, +n: Nat, +fr: Bool, +had: Bool, +odd: Bool, +r: Nat, +is0: M.Yes(Nat.is_lt(k, 10n)), +h: T.Le(Lg.lag_of(b, Lg.lag(fr, had, odd, Lg.is_full(n), True{})), r)) -> T.Le(Lg.lag_of(b, Lg.lag(fr, had, odd, Lg.is_full(k), False{})), r):
  %Equal.sym(Bool, Nat.is_lt(k, 10n), True{}, is0) : T.Le(Lg.lag_of(b, Lg.lag(fr, had, odd, Bool.not(_), False{})), r)
  Lg.lag_room(b, Lg.lag(fr, had, odd, False{}, False{}), Lg.lag(fr, had, odd, Lg.is_full(n), True{}), r, Lg.lag_gave(fr, had, odd, Lg.is_full(n)), h)

def exit_gave(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +k: Nat, +w2: G.Work, +ys: +List<C.Spot>, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, 1n+k, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(1n+k, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +s1: Pu.Stand(e, Some{i}, ys, w2), +fv: {Co.five(S.h_q(e), ys, item, Sp.r_m(S.h_r(e))) == Co.more_here(Sp.item_worth(S.h_r(e)), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +gy: {List.get(&2, C.Spot, ys, i) == Some{C.Tail{True{}, item, 1n+k, r, h, from, side}} : Maybe<&2, C.Spot>}, +o1: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), ys, 0n, 0n), +f1: Pu.Fuel(n0, top, w2), li: Linked(ys, from, i, item, 1n+k, r)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2})):
  (+fr, p1) = li
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, p4) = p3
  (+gl, +lg) = p4
  +out = {G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2}) : G.Work}
  +cl = {exit_closed(e, top, n0, ys, w2, i, item, 1n+k, k, r, r, h, h, from, side, tk, tu, count, hd, gy, A.le_trans(k, 1n+k, 10n, A.le_succ(k), nt), A.le_refl(h), dp, s1, f1, Fi.found(e, Some{i}, ys, w2, i, C.Tail{True{}, item, 1n+k, r, h, from, side}, gy, s1)) : Ph.Closed(e, ys, i, C.Tail{False{}, item, k, r, h, from, side}, n0, top, w2, out)}
  exit_after(e, B.warm_of(t), v, top, n0, ys, w2, i, item, 1n+k, k, r, r, h, h, from, side, fr, n3, odd, had, out, gy, gl, Ho.two_places(Nat.is_eq(from, i), ys, from, i, C.Link{fr, item, n3, odd, had, i}, C.Tail{True{}, item, 1n+k, r, h, from, side}, {==}, gl, gy, {==}, {==}), o1, gave_lag(Nat.is_lt(n3, 10n), k, 1n+k, fr, had, odd, r, A.lt_of_succ_le(k, 10n, nt), lg), cl,
    exit_level(e, B.warm_of(t), v, xs, List.set(&2, C.Spot, ys, i, C.Tail{False{}, item, k, r, h, from, side}), w, out, item, h, h, A.le_refl(h), flow_tail(S.h_r(e), xs, ys, i, item, True{}, 1n+k, k, r, r, h, h, from, side, gy,
        (%Equal.sym(Co.Five, Co.five(S.h_q(e), ys, item, Sp.r_m(S.h_r(e))), Co.more_here(Sp.item_worth(S.h_r(e)), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))), fv) : {Co.more_here(Nat.mul(k, Sp.item_worth(S.h_r(e))), _) == Co.more_here(Nat.mul(1n+k, Sp.item_worth(S.h_r(e))), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}
          flow_gave(Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e))), Sp.item_worth(S.h_r(e)), k))), Inl{{==}},
      A.le_trans(Sl.sold_of(w), Sl.sold_of(w2), Sl.sold_of(out), hs, A.le_of_eq(Sl.sold_of(w2), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w2), Ph.closed_sold(e, ys, i, C.Tail{False{}, item, k, r, h, from, side}, n0, top, w2, out, cl)))), lv))

def exit_fired(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +k: Nat, +w2: G.Work, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, 1n+k, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(1n+k, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)), fr: Go.Fires(e, Some{i}, xs, i, C.Tail{True{}, item, 1n+k, r, h, from, side}, item, Sp.r_m(S.h_r(e)), n0, top, 0n, 0n, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2})):
  (+ys, r1) = fr
  (s1, r2) = r1
  (fv, r3) = r2
  (+gy, r4) = r3
  (+o1, f1) = r4
  exit_gave(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, k, w2, ys, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, hs, s1, fv, gy, o1, f1, linked(S.h_q(e), S.p_outs(S.h_p(e)), ys, from, i, item, 1n+k, r, h, side, gy, o1))

def exit_land(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +k: Nat, +w2: G.Work, +ws: +List<B.Way>, +y: B.Way, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, 1n+k, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(1n+k, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +dr: M.Yes(D.all_ways(ws, D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), i, item)), nr: Mo.Near(y, ws),
  sl: T.Le(Sl.sold_of(w), Sl.sold_of(w2)) & Mo.Landing(S.h_parts(e), t, item, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2})):
  (+hs, l) = sl
  exit_fired(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, k, w2, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, hs, Go.goes_is(e, Some{i}, xs, i, C.Tail{True{}, item, 1n+k, r, h, from, side}, item, Sp.r_m(S.h_r(e)), n0, top, 0n, 0n, w, t, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w2, asks_free(e, item, lk), gx, {==}, st, ou, fu, beyond_real(S.h_parts(e), i, item, y),
    (%Equal.sym(+List<Mo.Door>, Mo.beyond(S.h_parts(e), B.plain(i), item, y), D.beyond(S.h_parts(e), i, item, y), same_beyond(S.h_parts(e), i, item, y)) : M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, _))
      near_all(ws, y, D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), i, item, dr, nr)), l))

def exit_sent(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, n: Nat, +k: Nat, +w2: G.Work, +ws: +List<B.Way>, +y: B.Way, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +dr: M.Yes(D.all_ways(ws, D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), i, item)), +en: {n == 1n+k : Nat}, nr: Mo.Near(y, ws),
  l: Mo.Landing(S.h_parts(e), t, item, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2})):
  match n:
    case 0n:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, tu, count, hd), w2})), A.true_false(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), 0n, 1n+k, en)))
    case 1n++k0:
      %Lg.pred_eq(k0, k, en) : Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), _, tk, tu, count, hd), w2}))
      exit_land(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, k0, w2, ws, y, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, dr, nr, Sd.pass_sold(Sl.sold_of(w), S.h_parts(e), t, item, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w, w2, A.le_refl(Sl.sold_of(w)), l))

def exit_stays(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +ws: +List<B.Way>, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +rb: M.Yes(Ok.reaches_by(S.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), no: {n == 0n : Nat} | Mo.Nobody(ws, S.h_parts(e), G.cells_of(w), B.plain(i), item), li: Linked(xs, from, i, item, n, r)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, tu, count, hd), w})):
  (+fr, p1) = li
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, p4) = p3
  (+gl, +lg) = p4
  exit_none(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, tu, count, hd, n, ws, Nat.is_lt(n, 10n), Nat.is_lt(n3, 10n), fr, n3, odd, had, {==}, {==}, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, lg, Ho.two_places(Nat.is_eq(from, i), xs, from, i, C.Link{fr, item, n3, odd, had, i}, C.Tail{True{}, item, n, r, h, from, side}, {==}, gl, gx, {==}, {==}), rb, no)

# ---- Its update ----

def exit_stay2(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +u: Nat, +count: Nat, +n: Nat, +ws: +List<B.Way>, +c: G.Cell, +w2: G.Work, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +rb: M.Yes(Ok.reaches_by(S.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)),
  +ec: {c == En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, u, count, False{}) : G.Cell}, +ev: {w2 == w : G.Work}, no: {n == 0n : Nat} | Mo.Nobody(ws, S.h_parts(e), G.cells_of(w), B.plain(i), En.item(Sp.ore(Sp.r_mk(S.h_r(e)), item)))) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{c, w2})):
  %Equal.sym(G.Work, w2, w, ev) : Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{c, _}))
  %Equal.sym(G.Cell, c, En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, u, count, False{}), ec) : Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{_, w}))
  exit_stays(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, u, count, False{}, n, ws, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, rb,
    (no), linked(S.h_q(e), S.p_outs(S.h_p(e)), xs, from, i, item, n, r, h, side, gx, ou))

def exit_go2(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +u: Nat, +count: Nat, +n: Nat, +ws: +List<B.Way>, +k: Nat, +y: B.Way, +c: G.Cell, +w2: G.Work, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +dr: M.Yes(D.all_ways(ws, D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), i, item)), +en: {n == 1n+k : Nat},
  +ec: {c == En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, u, count, False{}) : G.Cell}, nr: Mo.Near(y, ws), l: Mo.Landing(S.h_parts(e), t, En.item(Sp.ore(Sp.r_mk(S.h_r(e)), item)), Mo.beyond(S.h_parts(e), B.plain(i), En.item(Sp.ore(Sp.r_mk(S.h_r(e)), item)), y), w, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{c, w2})):
  %Equal.sym(G.Cell, c, En.stock(Sp.ore(Sp.r_mk(S.h_r(e)), item), k, tk, u, count, False{}), ec) : Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.Moved{_, w2}))
  exit_sent(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, u, count, False{}, n, k, w2, ws, y, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, dr, en, nr,
    (l))

def exit_moved(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +item: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +tk: Nat, +count: Nat, +n: Nat, +ws: +List<B.Way>, mv: G.Moved, +fi: Fm.Firm(e, t, z), +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item)), +lk: Asks(e, item), +gx: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.item_owed(S.h_r(e), item))), Nat.mul(5n, Sp.item_worth(S.h_r(e)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +rb: M.Yes(Ok.reaches_by(S.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), +dr: M.Yes(D.all_ways(ws, D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), i, item)),
  h1: En.Handed(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, tk, count, ws, S.h_parts(e), t, i, w, mv)) -> Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, mv)):
  match mv:
    case G.Moved{+c, +w2}:
      match h1:
        case Inl{a}:
          (+u, a1) = a
          (ec, a2) = a1
          (ev, no) = a2
          exit_stay2(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, u, count, n, ws, c, w2, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, rb, ec, ev, no)
        case Inr{a}:
          (+u, a1) = a
          (+k, a2) = a1
          (+y, a3) = a2
          (en, a4) = a3
          (ec, a5) = a4
          (nr, l) = a5
          exit_go2(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, tk, u, count, n, ws, k, y, c, w2, fi, bl, lk, gx, nt, dp, st, ou, fu, lv, dr, en, ec, nr, l)

law exit_with:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +v: Sc.Eve
  for +top: Nat
  for +n0: Nat
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +i: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +item: Nat
  for +n: Nat
  for +r: Nat
  for +h: Nat
  for +from: Nat
  for +side: Game.Rot
  for +fi: Fm.Firm(e, t, z)
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}
  for +lk: Asks(e, item)
  for +bl: M.Yes(Fm.by_link(S.p_kinds(S.h_p(e)), item))
  for +hd: M.Yes(Bool.not(Lu.has_dir(Sp.near_of(p), side)))
  for +dr: M.Yes(D.all_ways(Sp.near_of(p), D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), i, item))
  for +rb: M.Yes(Ok.reaches_by(S.p_kinds(S.h_p(e)), 0n, Sp.near_of(p), S.h_parts(e), i, item))
  for +fit: Sp.Fit(S.h_r(e), p, C.Tail{True{}, item, n, r, h, from, side}, c, c0)
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +lv: Sc.Level(e, B.warm_of(t), v, xs, w)
  Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w)))

def exit_with(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, side, fi, get, lk, bl, hd, dr, rb, fit, st, ou, fu, lv):
  +mv = {En.hands(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), side, S.h_parts(e), t, i, Sp.near_of(p), w) : G.Moved}
  +eq = {(%Dn.end_updates(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c), Sp.power_of(p), side, Sp.near_of(p), S.h_parts(e), t, i, w) : {G.update(Some{p}, c, S.h_parts(e), t, i, w) == _ : G.Moved}
    Ho.part_cell(p, c, Sp.exit_part(side, p), Sp.stock_cell(Sp.r_mk(S.h_r(e)), item, n, Sp.count_of(c), Sp.had_of(c), c), S.h_parts(e), t, i, w, Ph.tail_part(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, side, fit), Ph.tail_cell(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, side, fit))) : {G.update(Some{p}, c, S.h_parts(e), t, i, w) == mv : G.Moved}}
  %Equal.sym(G.Moved, G.update(Some{p}, c, S.h_parts(e), t, i, w), mv, eq) : Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, _))
  exit_moved(e, t, z, v, top, n0, xs, w, i, item, r, h, from, side, Sp.take_of(c), Sp.count_of(c), n, Sp.near_of(p), mv, fi, bl, lk, get, Ph.tail_ten(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, side, fit), Ph.tail_deep(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, side, fit), st, ou, fu, lv, rb, dr,
    En.hands_is(Sp.ore(Sp.r_mk(S.h_r(e)), item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), side, S.h_parts(e), t, i, Sp.near_of(p), w, S.b_valves(e, xs, G.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, xs, w, st)), hd))

law exit_is:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +v: Sc.Eve
  for +top: Nat
  for +n0: Nat
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +i: Nat
  for +p: G.Part
  for +c: G.Cell
  for +c0: G.Cell
  for +item: Nat
  for +n: Nat
  for +r: Nat
  for +h: Nat
  for +from: Nat
  for +side: Game.Rot
  for +fi: Fm.Firm(e, t, z)
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}
  for +free: Go.Free(Sp.r_mk(S.h_r(e)))
  for si: Fm.SiteTail(e, i, Sp.near_of(p), item, side)
  for +fit: Sp.Fit(S.h_r(e), p, C.Tail{True{}, item, n, r, h, from, side}, c, c0)
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +lv: Sc.Level(e, B.warm_of(t), v, xs, w)
  Sc.After(e, B.warm_of(t), v, n0, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w)))

def exit_is(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, side, fi, get, free, si, fit, st, ou, fu, lv):
  (a, b) = si
  (us, lo) = a
  (b1, b2) = b
  (bl, hd) = b1
  (dr, rb) = b2
  exit_with(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, side, fi, get, (us, (lo, free)), bl, hd, dr, rb, fit, st, ou, fu, lv)
