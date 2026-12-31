import Base
import ./Arith.bend as A
import ./AutoBooks.bend as Bk
import ./AutoCaps.bend as Ca
import ./AutoCount.bend as Co
import ./AutoDoze.bend as Dz
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoFlow.bend as Fw
import ./AutoFull.bend as Fl
import ./AutoGauge.bend as Ga
import ./AutoGoes.bend as Go
import ./AutoHop.bend as Ho
import ./AutoLand.bend as La
import ./AutoLevel.bend as Le
import ./AutoOpen.bend as Op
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
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The end of a phase conveyor is updated: it hands an item to a smelter, or every smelter is full.

# ---- All full ----

def full_into(d: Mo.Door, +k: Nat, +cells: +List<B.Cell>, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +get: {List.get(&2, B.Cell, cells, k) == Some{B.Smelt{coal, sand, made, p, turn}} : Maybe<&2, B.Cell>}, +pa: M.Yes(Pl.passes(Pl.Into{k, item}, d)), +no: M.No(Mo.takes(cells, item, d))) -> T.Le(10n, La.amount(item, coal, sand)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      Fl.full_door(Mo.Door{to, dir, f, part}, k, cells, item, coal, sand, made, p, turn, get, pa, no)

def full_melt(+k: Nat, +cells: +List<B.Cell>, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +get: {List.get(&2, B.Cell, cells, k) == Some{B.Smelt{coal, sand, made, p, turn}} : Maybe<&2, B.Cell>}, r: Op.Shuts(Pl.Into{k, item}, parts, cells)) -> T.Le(10n, La.amount(item, coal, sand)):
  (+d, r1) = r
  (re, r2) = r1
  (pa, no) = r2
  full_into(d, k, cells, item, coal, sand, made, p, turn, get, pa, no)

def full_spot(x: Sp.Spot, +k: Nat, +i: Nat, +ru: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +ws: +List<B.Way>, +va: Mo.Valves(parts, cells), +get: {List.get(&2, B.Cell, cells, k) == Some{c} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(ru, p, x, c, c0),
  +so: M.Yes(Bool.not(Pl.is_melt(Some{Pl.kind(x)})) || Pl.some_way(ws, Pl.Into{k, item}, parts, i)), +no: Mo.Nobody(ws, parts, cells, B.plain(i), item)) -> Fl.full_at(x, item):
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      full_melt(k, cells, item, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), parts,
        Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, k), Some{c}, Some{B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}}, get,
          Equal.cong(B.Cell, Maybe<&2, B.Cell>, z => Some{z}, c, B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}, Fi.melt_cell(ru, p, c, c0, fresh, did, coal, sand, made, steps, rest, fit))),
        Op.shuts_ways(ws, i, Pl.Into{k, item}, parts, cells, va, so, no))
    case Sp.Head{fresh, it, quick, due, h}:
      Unit{}
    case Sp.Drain{fresh, quick, side, due, s}:
      Unit{}
    case Sp.Idle{fresh}:
      Unit{}
    case Sp.Link{fresh, lit, lk, odd, had, far}:
      Unit{}
    case Sp.Tail{fresh, lit, lk, lr, lh, from}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

def full_all(parts: +List<B.Part>, xs: +List<Sp.Spot>, cs: +List<B.Cell>, os: +List<B.Cell>, +ru: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +i: Nat, +all: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +ws: +List<B.Way>, +va: Mo.Valves(all, cells),
  +good: Sp.Good(parts, xs, cs, os, ru, todo, done, k), +su: Fl.Sub(cs, cells, k), +so: M.Yes(Pl.reaches_by(Pl.kinds_of(xs), k, ws, all, i, item)), +no: Mo.Nobody(ws, all, cells, B.plain(i), item)) -> Fl.Full(xs, item):
  match parts xs cs os:
    case +parts Nil{} +cs +os:
      Unit{}
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Con{+c0, +or}:
      (g1, g2) = good
      (fit, q) = g1
      (get, su2) = su
      (full_spot(x, k, i, ru, p, c, c0, all, cells, item, ws, va, get, fit, M.left(Bool.not(Pl.is_melt(Some{Pl.kind(x)})) || Pl.some_way(ws, Pl.Into{k, item}, all, i), Pl.reaches_by(Pl.kinds_of(r), 1n+k, ws, all, i, item), so), no),
        full_all(ps, r, cr, or, ru, todo, done, 1n+k, i, all, cells, item, ws, va, g2, su2, M.right(Bool.not(Pl.is_melt(Some{Pl.kind(x)})) || Pl.some_way(ws, Pl.Into{k, item}, all, i), Pl.reaches_by(Pl.kinds_of(r), 1n+k, ws, all, i, item), so), no))
    case Nil{} Con{+x, +r} +cs +os:
      Empty.absurd(Fl.Full(x <> r, item), good)
    case Con{+p, +ps} Con{+x, +r} Nil{} +os:
      Empty.absurd(Fl.Full(x <> r, item), good)
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Nil{}:
      Empty.absurd(Fl.Full(x <> r, item), good)

def full_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +ws: +List<B.Way>, +st: Pu.Stand(e, v, xs, w), +so: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), +no: Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), item)) -> Fl.Full(xs, item):
  full_all(S.h_parts(e), xs, B.cells_of(w), S.h_olds(e), S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), 0n, i, S.h_parts(e), B.cells_of(w), item, ws,
    S.b_valves(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)),
    S.b_good(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)), Fl.sub_self(B.cells_of(w)),
    (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), S.b_kinds(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st))) : M.Yes(Pl.reaches_by(_, 0n, ws, S.h_parts(e), i, item))
      so), no)

# ---- Two spots on top of the full smelters ----

def full_set(xs: +List<Sp.Spot>, j: Nat, +item: M.Item, +y: Sp.Spot, +fy: Fl.full_at(y, item), +h: Fl.Full(xs, item)) -> Fl.Full(List.set(&2, Sp.Spot, xs, j, y), item):
  match xs j:
    case Nil{} j:
      Unit{}
    case Con{+x, +r} 0n:
      (a, b) = h
      (fy, b)
    case Con{+x, +r} 1n+j:
      (a, b) = h
      (a, full_set(r, j, item, y, fy, b))

def melts_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +nx: M.No(Pl.is_melt(Some{Pl.kind(x)})), +ny: M.No(Pl.is_melt(Some{Pl.kind(y)})), +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) -> {Ca.melts(Pl.kinds_of(List.set(&2, Sp.Spot, xs, j, y))) == Ca.melts(Pl.kinds_of(xs)) : Nat}:
  match xs j:
    case Nil{} j:
      {==}
    case Con{+a, +r} 0n:
      %Equal.sym(Sp.Spot, a, x, Su.some_is(~Sp.Spot, a, x, e)) : {Nat.add(M.ones(Pl.is_melt(Some{Pl.kind(y)})), Ca.melts(Pl.kinds_of(r))) == Nat.add(M.ones(Pl.is_melt(Some{Pl.kind(_)})), Ca.melts(Pl.kinds_of(r))) : Nat}
      %Equal.sym(Bool, Pl.is_melt(Some{Pl.kind(x)}), False{}, nx) : {Nat.add(M.ones(Pl.is_melt(Some{Pl.kind(y)})), Ca.melts(Pl.kinds_of(r))) == Nat.add(M.ones(_), Ca.melts(Pl.kinds_of(r))) : Nat}
      %Equal.sym(Bool, Pl.is_melt(Some{Pl.kind(y)}), False{}, ny) : {Nat.add(M.ones(_), Ca.melts(Pl.kinds_of(r))) == Ca.melts(Pl.kinds_of(r)) : Nat}
      {==}
    case Con{+a, +r} 1n+j:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(Pl.is_melt(Some{Pl.kind(a)})), z), Ca.melts(Pl.kinds_of(List.set(&2, Sp.Spot, r, j, y))), Ca.melts(Pl.kinds_of(r)), melts_set(r, j, x, y, nx, ny, e))

def two_on(+a: Nat, +v: Nat, +u: Nat, +s: Nat, +s2: Nat, +h: T.Le(Nat.add(a, v), s2), +e: {Nat.add(s2, u) == Nat.add(s, 0n) : Nat}) -> T.Le(Nat.add(a, Nat.add(v, u)), s):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{2n}}, T.Plus{T.V{3n}, T.K{0n}}}], [a, v, u, s, s2], (h, (A.le_of_eq(Nat.add(s2, u), Nat.add(s, 0n), e), Unit{})), {==})

def full_two(+zs: +List<Sp.Spot>, +i: Nat, +j: Nat, +item: M.Item, +m: Nat, +x: Sp.Spot, +y: Sp.Spot, +nx: M.No(Pl.is_melt(Some{Pl.kind(x)})), +ny: M.No(Pl.is_melt(Some{Pl.kind(y)})), +vx: {Ta.val(Ta.Yet{}, x) == 0n : Nat}, +vy: {Ta.val(Ta.Yet{}, y) == 0n : Nat}, +ne: M.No(Nat.is_eq(j, i)),
  +gx: {List.get(&2, Sp.Spot, zs, i) == Some{x} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, zs, j) == Some{y} : Maybe<&2, Sp.Spot>}, +h: Fl.Full(zs, item)) -> Ca.Fills(m, item, zs, Nat.add(Ta.val(Ta.InLine{item, m}, x), Ta.val(Ta.InLine{item, m}, y))):
  +o = {Sp.Idle{False{}} : Sp.Spot}
  +ys = {List.set(&2, Sp.Spot, zs, j, o) : +List<Sp.Spot>}
  +a = {Ca.full_one(ys, i, item, m, x, nx, vx, Ho.far_gone(zs, j, i, o, x, ne, gx), full_set(zs, j, item, o, Unit{}, h)) : Ca.Fills(m, item, ys, Ta.val(Ta.InLine{item, m}, x))}
  two_on(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Ca.melts(Pl.kinds_of(zs))), Ta.sum(zs, Ta.Yet{}))), Ta.val(Ta.InLine{item, m}, x), Ta.val(Ta.InLine{item, m}, y), Ta.sum(zs, Ta.InLine{item, m}), Ta.sum(ys, Ta.InLine{item, m}),
    (%melts_set(zs, j, y, o, ny, {==}, gy) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), _), Ta.sum(zs, Ta.Yet{}))), Ta.val(Ta.InLine{item, m}, x)), Ta.sum(ys, Ta.InLine{item, m}))
      %Ta.sum_same(zs, j, Ta.Yet{}, y, o, gy, vy) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Ca.melts(Pl.kinds_of(ys))), _)), Ta.val(Ta.InLine{item, m}, x)), Ta.sum(ys, Ta.InLine{item, m}))
      a), Ta.sum_set(zs, j, Ta.InLine{item, m}, y, o, gy))

# ---- The numbers of the line ----

def tail_ones(+fresh: Bool, item: M.Item, +n: Nat, +r: Nat, +h: Nat, +from: Nat, +m: Nat, +so: M.Yes(Co.solid(item))) -> {Co.ones(Sp.Tail{fresh, item, n, r, h, from}, item, m) == Fw.only(Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), h)) : Co.Five}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd({Co.ones(Sp.Tail{fresh, M.Silicon{}, n, r, h, from}, M.Silicon{}, m) == Fw.only(Nat.add(Nat.mul(Nat.mul(m, Sp.worth(M.Silicon{})), n), h)) : Co.Five}, M.clash(so))

# xs: at the start of the update, ys: at its end with the old spot.
def flow_tail(+xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +i: Nat, +item: M.Item, +fresh: Bool, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +m: Nat, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Tail{fresh, item, n, r, h, from}} : Maybe<&2, Sp.Spot>},
  +f: {Co.more_here(Nat.mul(k, Nat.mul(m, Sp.worth(item))), Co.five(ys, item, m)) == Co.more_here(Nat.mul(n, Nat.mul(m, Sp.worth(item))), Co.five(xs, item, m)) : Co.Five}) ->
    {Co.more_here(h, Co.five(List.set(&2, Sp.Spot, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}), item, m)) == Co.more_here(h2, Co.five(xs, item, m)) : Co.Five}:
  +x = {Sp.Tail{fresh, item, n, r, h, from} : Sp.Spot}
  +y = {Sp.Tail{False{}, item, k, r2, h2, from} : Sp.Spot}
  +zs = {List.set(&2, Sp.Spot, ys, i, y) : +List<Sp.Spot>}
  +q = {Nat.mul(m, Sp.worth(item)) : Nat}
  Fw.flow_five(Co.five(zs, item, m), Co.five(ys, item, m), Co.five(xs, item, m), q, n, k, h, h2,
    (%tail_ones(fresh, item, n, r, h, from, m, so) : {Co.plus(Co.five(zs, item, m), _) == Co.plus(Co.five(ys, item, m), Fw.only(Nat.add(Nat.mul(q, k), h2))) : Co.Five}
      %tail_ones(False{}, item, k, r2, h2, from, m, so) : {Co.plus(Co.five(zs, item, m), Co.ones(x, item, m)) == Co.plus(Co.five(ys, item, m), _) : Co.Five}
      Co.five_set(ys, i, x, y, item, m, get)), f)

def gave_num(+a: Nat, +q: Nat, +b: Nat) -> {Nat.add(Nat.add(a, q), b) == Nat.add(a, Nat.add(q, b)) : Nat}:
  A.add_assoc(a, q, b)

# A smelter got the item.
def flow_gave(a: Co.Five, +q: Nat, +k: Nat) -> {Co.more_here(Nat.mul(k, q), Co.more_here(q, a)) == Co.more_here(Nat.mul(1n+k, q), a) : Co.Five}:
  match a:
    case Co.Five{+x, +o, +y, +d, +w}:
      Co.five_is(Nat.add(Nat.add(x, q), Nat.mul(k, q)), o, y, d, w, Nat.add(x, Nat.add(q, Nat.mul(k, q))), o, y, d, w, gave_num(x, q, Nat.mul(k, q)), {==}, {==}, {==}, {==})

def here_go(a: Co.Five, b: Co.Five, +g: Nat, +g2: Nat, +e: {Fw.c_here(Co.more_here(g, a)) == Fw.c_here(Co.more_here(g2, b)) : Nat}) -> {Nat.add(g, Fw.c_here(a)) == Nat.add(g2, Fw.c_here(b)) : Nat}:
  match a b:
    case Co.Five{+x, +x1, +x2, +x3, +x4} Co.Five{+y, +y1, +y2, +y3, +y4}:
      Equal.trans(Nat, Nat.add(g, x), Nat.add(x, g), Nat.add(g2, y), A.add_comm(g, x), Equal.trans(Nat, Nat.add(x, g), Nat.add(y, g2), Nat.add(g2, y), e, A.add_comm(y, g2)))

def here_eq(+g: Nat, +g2: Nat, +a: Co.Five, +b: Co.Five, +e: {Co.more_here(g, a) == Co.more_here(g2, b) : Co.Five}) -> {Nat.add(g, Fw.c_here(a)) == Nat.add(g2, Fw.c_here(b)) : Nat}:
  here_go(a, b, g, g2, Equal.cong(Co.Five, Nat, z => Fw.c_here(z), Co.more_here(g, a), Co.more_here(g2, b), e))

# The credit after a stuck update.
def Cut(+h: Nat, +owed: Nat, +q: Nat) -> Data:
  Sigma<&2, &2, Nat, +g => M.Both(T.Le(g, h), M.Both(T.Le(Nat.add(g, Nat.mul(3n, owed)), Nat.mul(5n, q)), St.OneOf({g == h : Nat}, T.Le(Nat.mul(5n, q), Nat.add(g, Nat.mul(3n, owed))))))>

def cut_low(+g: Nat, +h: Nat, +u: Nat, +f: Nat, +e: {Nat.add(g, u) == f : Nat}, +o: M.Yes(Nat.is_lt(f, Nat.add(h, u)))) -> T.Le(g, h):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [g, h, u, f], (A.le_of_eq(Nat.add(g, u), f, e), (A.lt_le(f, Nat.add(h, u), o), Unit{})), {==})

def cut(b: Bool, +h: Nat, +owed: Nat, +q: Nat, +is0: {Nat.is_le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)) == b : Bool}, +few: T.Le(Nat.mul(3n, owed), Nat.mul(5n, q))) -> Cut(h, owed, q):
  match b:
    case True{}:
      (h, (A.le_refl(h), (is0, Inl{{==}})))
    case False{}:
      +u = {Nat.mul(3n, owed) : Nat}
      +g = {Nat.sub(Nat.mul(5n, q), u) : Nat}
      +e = {Equal.trans(Nat, Nat.add(g, u), Nat.add(u, g), Nat.mul(5n, q), A.add_comm(g, u), A.add_sub_of_le(u, Nat.mul(5n, q), few)) : {Nat.add(g, u) == Nat.mul(5n, q) : Nat}}
      (g, (cut_low(g, h, u, Nat.mul(5n, q), e, A.lt_of_le_false(Nat.add(h, u), Nat.mul(5n, q), is0)), (A.le_of_eq(Nat.add(g, u), Nat.mul(5n, q), e), Inr{A.le_of_eq(Nat.mul(5n, q), Nat.add(g, u), Equal.sym(Nat, Nat.add(g, u), Nat.mul(5n, q), e))})))

def link_few(+k: Nat, +item: M.Item, +h: M.Yes(Pl.link_ok(k, item))) -> T.Le(Nat.mul(4n, k), Sp.worth(item)):
  M.left(Nat.is_le(Nat.mul(4n, k), Sp.worth(item)), Nat.is_le(Nat.add(Pl.brim(k, item, True{}), Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))), h)

def link_brim(+k: Nat, +item: M.Item, +h: M.Yes(Pl.link_ok(k, item))) -> T.Le(Nat.add(Pl.brim(k, item, True{}), Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))):
  M.right(Nat.is_le(Nat.mul(4n, k), Sp.worth(item)), Nat.is_le(Nat.add(Pl.brim(k, item, True{}), Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))), h)

# What comes in during three ticks is less than an item.
def owed_few(+m: Nat, +k: Nat, +w: Nat, +owed: Nat, +a: T.Le(owed, Nat.mul(m, k)), +b: T.Le(Nat.mul(4n, k), w)) -> T.Le(Nat.mul(3n, owed), Nat.mul(5n, Nat.mul(m, w))):
  +c = {(%Equal.sym(Nat, Nat.mul(4n, Nat.mul(m, k)), Nat.mul(m, Nat.mul(4n, k)), Ca.eight(4n, m, k)) : T.Le(_, Nat.mul(m, w))
    A.mul_le_mul_l(m, Nat.mul(4n, k), w, b)) : T.Le(Nat.mul(4n, Nat.mul(m, k)), Nat.mul(m, w))}
  T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.Times{4n, T.V{1n}}, T.V{2n}}], [owed, Nat.mul(m, k), Nat.mul(m, w)], (A.mul_le_mul_l(3n, owed, Nat.mul(m, k), a), (c, Unit{})), {==})

def twenty(+q: Nat, +n: Nat, +n3: Nat, +a: Nat, +g: Nat, +s: Nat, +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +h: T.Le(Nat.add(a, Nat.add(Nat.add(Nat.mul(q, n), g), Nat.mul(q, n3))), s)) -> T.Le(Nat.add(a, Nat.add(Nat.mul(q, 20n), g)), s):
  %Equal.sym(Nat, Nat.mul(q, 20n), Nat.add(Nat.mul(q, 10n), Nat.mul(q, 10n)), A.mul_add(q, 10n, 10n)) : T.Le(Nat.add(a, Nat.add(_, g)), s)
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{1n}}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{1n}, T.V{5n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{2n}}, T.V{5n}}}, T.V{3n}}], [a, Nat.mul(q, 10n), g, s, Nat.mul(q, n), Nat.mul(q, n3)],
    (A.mul_le_mul_l(q, 10n, n, hn), (A.mul_le_mul_l(q, 10n, n3, h3), (h, Unit{}))), {==})

def both_when(b: Bool, +a: Nat, +x: Nat, +y: Nat, +s: Nat, +e: M.Yes(b), +h: T.Le(Nat.add(a, Nat.add(Ta.when(b, x), Ta.when(b, y))), s)) -> T.Le(Nat.add(a, Nat.add(x, y)), s):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(T.Le(Nat.add(a, Nat.add(x, y)), s), M.clash(e))

# Both ends are full and so is every smelter: the line has all it needs.
def stuck_full(+m: Nat, +k: Nat, +owed: Nat, +zs: +List<Sp.Spot>, +i: Nat, +from: Nat, +item: M.Item, +n: Nat, +r: Nat, +g: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool,
  +hk: {Ca.melts(Pl.kinds_of(zs)) == k : Nat}, +hw: T.Le(owed, Nat.mul(m, k)), +ok: M.Yes(Pl.link_ok(k, item)), +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +hg: T.Le(Nat.mul(5n, Nat.mul(m, Sp.worth(item))), Nat.add(g, Nat.mul(3n, owed))),
  +gx: {List.get(&2, Sp.Spot, zs, i) == Some{Sp.Tail{False{}, item, n, r, g, from}} : Maybe<&2, Sp.Spot>}, +gy: {List.get(&2, Sp.Spot, zs, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, +fu: Fl.Full(zs, item)) -> T.Le(Nat.add(Nat.mul(m, Pl.brim(k, item, True{})), Nat.mul(m, Ta.sum(zs, Ta.Yet{}))), Ta.sum(zs, Ta.InLine{item, m})):
  +a = {Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Ca.melts(Pl.kinds_of(zs))), Ta.sum(zs, Ta.Yet{}))) : Nat}
  Ga.full_num(m, k, Sp.worth(item), Pl.brim(k, item, True{}), 3n, 20n, owed, g, Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.InLine{item, m}), hw, hg,
    (%hk : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), _), Ta.sum(zs, Ta.Yet{}))), Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), 20n), g)), Ta.sum(zs, Ta.InLine{item, m}))
      twenty(Nat.mul(m, Sp.worth(item)), n, n3, a, g, Ta.sum(zs, Ta.InLine{item, m}), hn, h3,
        both_when(M.same_item(item, item), a, Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), g), Nat.mul(Nat.mul(m, Sp.worth(item)), n3), Ta.sum(zs, Ta.InLine{item, m}), Ga.same_self(item),
          full_two(zs, i, from, item, m, Sp.Tail{False{}, item, n, r, g, from}, Sp.Link{fr, item, n3, odd, had, i}, {==}, {==}, {==}, {==}, ne, gx, gy, fu)))), link_brim(k, item, ok))

# ---- The end of the update ----

def tail_awake(+r0: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +n: Nat, +r: Nat, +h: Nat, +from: Nat, +fit: Sp.Fit(r0, p, Sp.Tail{fresh, item, n, r, h, from}, c, c0)) -> {B.cell_asleep(c) == False{} : Bool}:
  %Equal.sym(B.Cell, c, Sp.stock_cell(item, n, Sp.count_of(c), Sp.had_of(c), c), Ph.tail_cell(r0, p, c, c0, fresh, item, n, r, h, from, fit)) : {B.cell_asleep(_) == False{} : Bool}
  Ph.stock_wakes(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c))

# What the link at the other end asks.
def meets(+ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +k: Nat, +r2: Nat, +gl: {List.get(&2, Sp.Spot, ys, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, +lg: T.Le(Sp.lag_of(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(k), False{})), r2)) -> Tz.Meets(List.get(&2, Sp.Spot, ys, from), False{}, k, r2):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, ys, from), Some{Sp.Link{fr, item, n3, odd, had, i}}, gl) : Tz.Meets(_, False{}, k, r2)
  lg

def pulls(+zs: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +gl: {List.get(&2, Sp.Spot, zs, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}) -> Sp.Pulls(i, item, List.get(&2, Sp.Spot, zs, from)):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, from), Some{Sp.Link{fr, item, n3, odd, had, i}}, gl) : Sp.Pulls(i, item, _)
  ({==}, {==})

def exit_after(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +top: Nat, +n0: Nat, +ys: +List<Sp.Spot>, +w2: B.Work, +i: Nat, +item: M.Item, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +out: B.Work,
  +gx: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +gl: {List.get(&2, Sp.Spot, ys, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, +ne: M.No(Nat.is_eq(from, i)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), +lg: T.Le(Sp.lag_of(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(k), False{})), r2),
  +cl: Ph.Closed(e, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}, n0, top, w2, out), +lv: Sc.Level(e, warm, v, List.set(&2, Sp.Spot, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}), out)) -> Sc.After(e, warm, v, n0, top, out):
  (List.set(&2, Sp.Spot, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}), (Ph.closed_stand(e, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}, n0, top, w2, out, cl),
    (Ph.outlets_phase(Pl.p_outs(S.h_p(e)), ys, 0n, 0n, i, Sp.Tail{True{}, item, n, r, h, from}, Sp.Tail{False{}, item, k, r2, h2, from}, gx, {==}, {==}, ({==}, ({==}, meets(ys, from, i, item, fr, n3, odd, had, k, r2, gl, lg))),
      pulls(List.set(&2, Sp.Spot, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}), from, i, item, fr, n3, odd, had, Ho.far_gone(ys, i, from, Sp.Tail{False{}, item, k, r2, h2, from}, Sp.Link{fr, item, n3, odd, had, i}, Ho.turn_ne(from, i, ne), gl)), ou),
    (Ph.closed_fuel(e, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}, n0, top, w2, out, cl), lv))))

def exit_closed_in(+e: S.Hall, +top: Nat, +n0: Nat, +ys: +List<Sp.Spot>, +w2: B.Work, +i: Nat, +item: M.Item, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool,
  +gx: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +kn: T.Le(k, 10n), +hh: T.Le(h2, h), +dp: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +st: Pu.Stand(e, Some{i}, ys, w2), +fu: Pu.Fuel(n0, top, w2),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w2), i) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{True{}, item, n, r, h, from}, c, c0), +q: Sp.Queue(i, Sp.Tail{True{}, item, n, r, h, from}, c, Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2))) -> Ph.Closed(e, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}, n0, top, w2, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2})):
  +ep = {Ph.tail_part(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, fit) : {p == Sp.exit_part(p) : B.Part}}
  +lw = {Ph.tail_low(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, fit) : M.Both(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h))}
  Ph.stock_close(e, ys, w2, i, p, c, c0, Sp.Tail{True{}, item, n, r, h, from}, Sp.Tail{False{}, item, k, r2, h2, from}, item, k, tk, tu, count, hd, n0, top, gx, g1, g2, g3, Ho.exit_plain(p, ep), {==}, {==}, {==}, {==}, tail_awake(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, fit),
    ((M.fst(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h), lw), Sp.under_low(Sp.r_cap(S.h_r(e)), item, h, h2, hh, M.snd(M.No(Sp.is_melt(c0)), Sp.Under(Sp.r_cap(S.h_r(e)), item, h), lw))),
      ((ep, Ph.own_cell(item, k, tk, tu, count, hd)), (kn, dp))), q, st, fu)

def exit_closed(+e: S.Hall, +top: Nat, +n0: Nat, +ys: +List<Sp.Spot>, +w2: B.Work, +i: Nat, +item: M.Item, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool,
  +gx: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +kn: T.Le(k, 10n), +hh: T.Le(h2, h), +dp: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), +st: Pu.Stand(e, Some{i}, ys, w2), +fu: Pu.Fuel(n0, top, w2),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w2)), Se.done_of(w2), i, i, Sp.Tail{True{}, item, n, r, h, from}, S.h_parts(e), B.cells_of(w2), S.h_olds(e))) -> Ph.Closed(e, ys, i, Sp.Tail{False{}, item, k, r2, h2, from}, n0, top, w2, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2})):
  (p, r1) = fo
  (c, r3) = r1
  (c0, r4) = r3
  (gs, r5) = r4
  (g1, g23) = gs
  (g2, g3) = g23
  (fit, q) = r5
  exit_closed_in(e, top, n0, ys, w2, i, item, n, k, r, r2, h, h2, from, tk, tu, count, hd, gx, kn, hh, dp, st, fu, p, c, c0, g1, g2, g3, fit, q)

# The line may go down only when it is stuck.
def exit_level(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +w: B.Work, +out: B.Work, +item: M.Item, +h: Nat, +h2: Nat, +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +hh: T.Le(h2, h),
  +fv: {Co.more_here(h, Co.five(zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(h2, Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +ei: St.OneOf({h2 == h : Nat}, T.Le(Nat.add(Nat.mul(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, True{})), Nat.mul(Sp.r_m(S.h_r(e)), Ta.sum(zs, Ta.Yet{}))), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}))),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), +lv: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  Le.level_five(item, e, warm, v, xs, zs, w, out, h, h2, so, fv,
    (%Equal.sym(Bool, Pl.by_link(S.h_p(e), item), True{}, bl) : Tl.Line(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, _), Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.Yet{}))
      Ga.line_same(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, True{}), h, h2, Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ta.sum(zs, Ta.Yet{}), here_eq(h, h2, Co.five(zs, item, Sp.r_m(S.h_r(e))), Co.five(xs, item, Sp.r_m(S.h_r(e))), fv), hh, ei)), hs, lv)

# ---- The other end ----

def Linked(+ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +n: Nat, +r: Nat) -> Data:
  Sigma<&2, &2, Bool, +fr => Sigma<&2, &2, Nat, +n3 => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => M.Both({List.get(&2, Sp.Spot, ys, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, T.Le(Sp.lag_of(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(n), True{})), r))>>>>

def Pulled(+i: Nat, +item: M.Item, +y: Maybe<&2, Sp.Spot>) -> Data:
  Sigma<&2, &2, Bool, +fr => Sigma<&2, &2, Nat, +n3 => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => {y == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}>>>>

def pulled_go(+i: Nat, +item: M.Item, +fr: Bool, +it: M.Item, +n3: Nat, +odd: Bool, +had: Bool, +far: Nat, +a: {it == item : M.Item}, +b: {far == i : Nat}) -> Pulled(i, item, Some{Sp.Link{fr, it, n3, odd, had, far}}):
  (fr, (n3, (odd, (had, (%a : {Some{Sp.Link{fr, it, n3, odd, had, far}} == Some{Sp.Link{fr, _, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}
    %b : {Some{Sp.Link{fr, it, n3, odd, had, far}} == Some{Sp.Link{fr, it, n3, odd, had, _}} : Maybe<&2, Sp.Spot>}
    {==})))))

def pulled(y: Maybe<&2, Sp.Spot>, +i: Nat, +item: M.Item, d: Sp.Pulls(i, item, y)) -> Pulled(i, item, y):
  match y:
    case Some{Sp.Link{+fr, +it, +n3, +odd, +had, +far}}:
      (a, b) = d
      pulled_go(i, item, fr, it, n3, odd, had, far, a, b)
    case None{}:
      Empty.absurd(Pulled(i, item, None{}), d)
    case Some{Sp.Melt{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8}}:
      Empty.absurd(Pulled(i, item, Some{Sp.Melt{a0, a1, a2, a3, a4, a5, a6, a7, a8}}), d)
    case Some{Sp.Head{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Pulled(i, item, Some{Sp.Head{a0, a1, a2, a3, a4}}), d)
    case Some{Sp.Drain{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd(Pulled(i, item, Some{Sp.Drain{a0, a1, a2, a3, a4}}), d)
    case Some{Sp.Idle{+a0}}:
      Empty.absurd(Pulled(i, item, Some{Sp.Idle{a0}}), d)
    case Some{Sp.Tail{+a0, +a1, +a2, +a3, +a4, +a5}}:
      Empty.absurd(Pulled(i, item, Some{Sp.Tail{a0, a1, a2, a3, a4, a5}}), d)
    case Some{Sp.Rest{}}:
      Empty.absurd(Pulled(i, item, Some{Sp.Rest{}}), d)

def drawn_lag(+from: Nat, +fr: Bool, +item: M.Item, +n3: Nat, +odd: Bool, +had: Bool, +n: Nat, +r: Nat, +h: Nat, d: Sp.Drawn(from, fr, item, n3, odd, had, Some{Sp.Tail{True{}, item, n, r, h, from}})) -> T.Le(Sp.lag_of(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(n), True{})), r):
  (a, d1) = d
  (b, le) = d1
  le

def linked_go(+ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +n: Nat, +r: Nat, +h: Nat, +gx: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +ti: Sp.Ties(ys, ys, 0n), pu: Pulled(i, item, List.get(&2, Sp.Spot, ys, from))) -> Linked(ys, from, i, item, n, r):
  (+fr, p1) = pu
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, +gl) = p3
  (fr, (n3, (odd, (had, (gl, drawn_lag(from, fr, item, n3, odd, had, n, r, h,
    (%gx : Sp.Drawn(from, fr, item, n3, odd, had, _)
      Tz.tie_at(ys, from, Sp.Link{fr, item, n3, odd, had, i}, gl, ti))))))))

def linked(+bs: +List<Nat>, +ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +n: Nat, +r: Nat, +h: Nat, +gx: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +ou: Ta.Outlets(bs, ys, 0n, 0n)) -> Linked(ys, from, i, item, n, r):
  +ti = {M.snd(Ta.Owes(bs, ys, 0n, 0n), Sp.Ties(ys, ys, 0n), ou) : Sp.Ties(ys, ys, 0n)}
  linked_go(ys, from, i, item, n, r, h, gx, ti, pulled(List.get(&2, Sp.Spot, ys, from), i, item, Tz.tie_at(ys, i, Sp.Tail{True{}, item, n, r, h, from}, gx, ti)))

# ---- Three ways out ----

def lag_gave(fr: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(Sp.lag(fr, had, odd, False{}, False{}), Sp.lag(fr, had, odd, f, True{})):
  match fr had odd f:
    case False{} False{} False{} False{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{}:
      {==}

def lag_three(b: Bool, fr: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, f, False{})), 3n):
  match b fr had odd f:
    case True{} fr had odd f:
      {==}
    case False{} False{} False{} False{} False{}:
      {==}
    case False{} True{} False{} False{} False{}:
      {==}
    case False{} False{} True{} False{} False{}:
      {==}
    case False{} True{} True{} False{} False{}:
      {==}
    case False{} False{} False{} True{} False{}:
      {==}
    case False{} True{} False{} True{} False{}:
      {==}
    case False{} False{} True{} True{} False{}:
      {==}
    case False{} True{} True{} True{} False{}:
      {==}
    case False{} False{} False{} False{} True{}:
      {==}
    case False{} True{} False{} False{} True{}:
      {==}
    case False{} False{} True{} False{} True{}:
      {==}
    case False{} True{} True{} False{} True{}:
      {==}
    case False{} False{} False{} True{} True{}:
      {==}
    case False{} True{} False{} True{} True{}:
      {==}
    case False{} False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} True{} True{}:
      {==}

# It keeps what it has.
def exit_quiet(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, Sp.Spot, xs, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, +lg: T.Le(Sp.lag_of(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(n), False{})), r), +ne: M.No(Nat.is_eq(from, i))) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w})):
  +out = {B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w}) : B.Work}
  +cl = {exit_closed(e, top, n0, xs, w, i, item, n, n, r, r, h, h, from, tk, tu, count, hd, gx, nt, A.le_refl(h), dp, st, fu, Fi.found(e, Some{i}, xs, w, i, Sp.Tail{True{}, item, n, r, h, from}, gx, st)) : Ph.Closed(e, xs, i, Sp.Tail{False{}, item, n, r, h, from}, n0, top, w, out)}
  exit_after(e, B.warm_of(t), v, top, n0, xs, w, i, item, n, n, r, r, h, h, from, fr, n3, odd, had, out, gx, gl, ne, ou, lg, cl,
    exit_level(e, B.warm_of(t), v, xs, List.set(&2, Sp.Spot, xs, i, Sp.Tail{False{}, item, n, r, h, from}), w, out, item, h, h, so, bl, A.le_refl(h), flow_tail(xs, xs, i, item, True{}, n, n, r, r, h, h, from, Sp.r_m(S.h_r(e)), so, gx, {==}), Inl{{==}},
      A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, Sp.Tail{False{}, item, n, r, h, from}, n0, top, w, out, cl))), lv))

def stuck_or(+h2: Nat, +h: Nat, +a: Nat, +b: Nat, -C: Data, ei: St.OneOf({h2 == h : Nat}, T.Le(a, b)), f: T.Le(a, b) -> C) -> St.OneOf({h2 == h : Nat}, C):
  match ei:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{f(x)}

def exit_raised(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, Sp.Spot, xs, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +fl: Fl.Full(xs, item), +h2: Nat, +hh: T.Le(h2, h), +few: T.Le(Nat.add(h2, Nat.mul(3n, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), ei: St.OneOf({h2 == h : Nat}, T.Le(Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Nat.add(h2, Nat.mul(3n, Sp.r_owed(S.h_r(e))))))) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w})):
  +out = {B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w}) : B.Work}
  +zs = {List.set(&2, Sp.Spot, xs, i, Sp.Tail{False{}, item, n, 3n, h2, from}) : +List<Sp.Spot>}
  +cl = {exit_closed(e, top, n0, xs, w, i, item, n, n, r, 3n, h, h2, from, tk, tu, count, hd, gx, nt, hh, few, st, fu, Fi.found(e, Some{i}, xs, w, i, Sp.Tail{True{}, item, n, r, h, from}, gx, st)) : Ph.Closed(e, xs, i, Sp.Tail{False{}, item, n, 3n, h2, from}, n0, top, w, out)}
  exit_after(e, B.warm_of(t), v, top, n0, xs, w, i, item, n, n, r, 3n, h, h2, from, fr, n3, odd, had, out, gx, gl, ne, ou, lag_three(Nat.is_lt(n3, 10n), fr, had, odd, Sp.is_full(n)), cl,
    exit_level(e, B.warm_of(t), v, xs, zs, w, out, item, h, h2, so, bl, hh, flow_tail(xs, xs, i, item, True{}, n, n, r, 3n, h, h2, from, Sp.r_m(S.h_r(e)), so, gx, {==}),
      stuck_or(h2, h, Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Nat.add(h2, Nat.mul(3n, Sp.r_owed(S.h_r(e)))), T.Le(Nat.add(Nat.mul(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, True{})), Nat.mul(Sp.r_m(S.h_r(e)), Ta.sum(zs, Ta.Yet{}))), Ta.sum(zs, Ta.InLine{item, Sp.r_m(S.h_r(e))})), ei,
        hg => stuck_full(Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), Sp.r_owed(S.h_r(e)), zs, i, from, item, n, 3n, h2, fr, n3, odd, had, Le.melts_are(e, t, z, None{}, zs, out, Ph.closed_stand(e, xs, i, Sp.Tail{False{}, item, n, 3n, h2, from}, n0, top, w, out, cl), fi), Sc.firm_owed(e, t, z, fi), lk, ne, hn, h3, hg,
          Ta.get_set(xs, i, Sp.Tail{True{}, item, n, r, h, from}, Sp.Tail{False{}, item, n, 3n, h2, from}, gx), Ho.far_gone(xs, i, from, Sp.Tail{False{}, item, n, 3n, h2, from}, Sp.Link{fr, item, n3, odd, had, i}, Ho.turn_ne(from, i, ne), gl), full_set(xs, i, item, Sp.Tail{False{}, item, n, 3n, h2, from}, Unit{}, fl))),
      A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, Sp.Tail{False{}, item, n, 3n, h2, from}, n0, top, w, out, cl))), lv))

# Both ends are full, and so is every smelter.
def exit_raise(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, Sp.Spot, xs, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +fl: Fl.Full(xs, item), cu: Cut(h, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w})):
  (+h2, c1) = cu
  (hh, c2) = c1
  (few, ei) = c2
  exit_raised(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, n, fr, n3, odd, had, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, ne, hn, h3, fl, h2, hh, few, ei)

def few_lag(+n: Nat, b: Bool, +fr: Bool, +had: Bool, +odd: Bool, +r: Nat, +is0: M.Yes(Nat.is_lt(n, 10n)), +h: T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(n), True{})), r)) -> T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(n), False{})), r):
  match b:
    case True{}:
      h
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(n, 10n), True{}, is0) : T.Le(Sp.lag(fr, had, odd, Bool.not(_), False{}), r)
      A.le_trans(Sp.lag(fr, had, odd, False{}, False{}), Sp.lag(fr, had, odd, Sp.is_full(n), True{}), r, lag_gave(fr, had, odd, Sp.is_full(n)), h)

def exit_none(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +ws: +List<B.Way>, b: Bool, b3: Bool, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool, +is0: {Nat.is_lt(n, 10n) == b : Bool}, +is3: {Nat.is_lt(n3, 10n) == b3 : Bool}, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w),
  +gl: {List.get(&2, Sp.Spot, xs, from) == Some{Sp.Link{fr, item, n3, odd, had, i}} : Maybe<&2, Sp.Spot>}, +lg: T.Le(Sp.lag_of(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(n), True{})), r), +ne: M.No(Nat.is_eq(from, i)), +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), no: {n == 0n : Nat} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), item)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w})):
  match b b3 no:
    case True{} b3 no:
      exit_quiet(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, n, fr, n3, odd, had, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, few_lag(n, Nat.is_lt(n3, 10n), fr, had, odd, r, is0, lg), ne)
    case False{} True{} no:
      exit_quiet(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, n, fr, n3, odd, had, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, Ho.lag_open(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(n), False{}), r, is3), ne)
    case False{} False{} Inl{+n1}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w})), A.true_false((%is0 : {True{} == _ : Bool}
        %Equal.sym(Nat, n, 0n, n1) : {True{} == Nat.is_lt(_, 10n) : Bool}
        {==})))
    case False{} False{} Inr{+nb}:
      exit_raise(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, n, fr, n3, odd, had, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, ne, A.le_of_lt_false(n, 10n, is0), A.le_of_lt_false(n3, 10n, is3), full_is(e, Some{i}, xs, w, i, item, ws, st, rb, nb),
        cut(Nat.is_le(Nat.add(h, Nat.mul(3n, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))), h, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), {==}, owed_few(Sp.r_m(S.h_r(e)), Pl.p_k(S.h_p(e)), Sp.worth(item), Sp.r_owed(S.h_r(e)), Sc.firm_owed(e, t, z, fi), link_few(Pl.p_k(S.h_p(e)), item, lk))))

# It gave an item to a smelter.
def gave_lag(+b: Bool, +k: Nat, +n: Nat, +fr: Bool, +had: Bool, +odd: Bool, +r: Nat, +is0: M.Yes(Nat.is_lt(k, 10n)), +h: T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(n), True{})), r)) -> T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(k), False{})), r):
  %Equal.sym(Bool, Nat.is_lt(k, 10n), True{}, is0) : T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Bool.not(_), False{})), r)
  Ho.lag_room(b, Sp.lag(fr, had, odd, False{}, False{}), Sp.lag(fr, had, odd, Sp.is_full(n), True{}), r, lag_gave(fr, had, odd, Sp.is_full(n)), h)

def exit_gave(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +k: Nat, +w2: B.Work, +ys: +List<Sp.Spot>, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, 1n+k, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(1n+k, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)),
  +s1: Pu.Stand(e, Some{i}, ys, w2), +fv: {Co.five(ys, item, Sp.r_m(S.h_r(e))) == Co.more_here(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +gy: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Tail{True{}, item, 1n+k, r, h, from}} : Maybe<&2, Sp.Spot>}, +o1: Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), +f1: Pu.Fuel(n0, top, w2), li: Linked(ys, from, i, item, 1n+k, r)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2})):
  (+fr, p1) = li
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, p4) = p3
  (+gl, +lg) = p4
  +out = {B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2}) : B.Work}
  +cl = {exit_closed(e, top, n0, ys, w2, i, item, 1n+k, k, r, r, h, h, from, tk, tu, count, hd, gy, A.le_trans(k, 1n+k, 10n, A.le_succ(k), nt), A.le_refl(h), dp, s1, f1, Fi.found(e, Some{i}, ys, w2, i, Sp.Tail{True{}, item, 1n+k, r, h, from}, gy, s1)) : Ph.Closed(e, ys, i, Sp.Tail{False{}, item, k, r, h, from}, n0, top, w2, out)}
  exit_after(e, B.warm_of(t), v, top, n0, ys, w2, i, item, 1n+k, k, r, r, h, h, from, fr, n3, odd, had, out, gy, gl, Ho.two_places(Nat.is_eq(from, i), ys, from, i, Sp.Link{fr, item, n3, odd, had, i}, Sp.Tail{True{}, item, 1n+k, r, h, from}, {==}, gl, gy, {==}, {==}), o1, gave_lag(Nat.is_lt(n3, 10n), k, 1n+k, fr, had, odd, r, A.lt_of_succ_le(k, 10n, nt), lg), cl,
    exit_level(e, B.warm_of(t), v, xs, List.set(&2, Sp.Spot, ys, i, Sp.Tail{False{}, item, k, r, h, from}), w, out, item, h, h, so, bl, A.le_refl(h), flow_tail(xs, ys, i, item, True{}, 1n+k, k, r, r, h, h, from, Sp.r_m(S.h_r(e)), so, gy,
        (%Equal.sym(Co.Five, Co.five(ys, item, Sp.r_m(S.h_r(e))), Co.more_here(Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Co.five(xs, item, Sp.r_m(S.h_r(e)))), fv) : {Co.more_here(Nat.mul(k, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), _) == Co.more_here(Nat.mul(1n+k, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}
          flow_gave(Co.five(xs, item, Sp.r_m(S.h_r(e))), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), k))), Inl{{==}},
      A.le_trans(Sl.sold_of(w), Sl.sold_of(w2), Sl.sold_of(out), hs, A.le_of_eq(Sl.sold_of(w2), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w2), Ph.closed_sold(e, ys, i, Sp.Tail{False{}, item, k, r, h, from}, n0, top, w2, out, cl)))), lv))

def exit_fired(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +k: Nat, +w2: B.Work, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, 1n+k, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(1n+k, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +hs: T.Le(Sl.sold_of(w), Sl.sold_of(w2)), fr: Go.Fires(e, Some{i}, xs, i, Sp.Tail{True{}, item, 1n+k, r, h, from}, item, Sp.r_m(S.h_r(e)), n0, top, 0n, 0n, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2})):
  (+ys, r1) = fr
  (s1, r2) = r1
  (fv, r3) = r2
  (+gy, r4) = r3
  (+o1, f1) = r4
  exit_gave(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, k, w2, ys, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, hs, s1, fv, gy, o1, f1, linked(Pl.p_outs(S.h_p(e)), ys, from, i, item, 1n+k, r, h, gy, o1))

def exit_land(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +k: Nat, +w2: B.Work, +ws: +List<B.Way>, +y: B.Way, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, 1n+k, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(1n+k, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +dr: M.Yes(Pl.all_ways(ws, Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), i)), nr: Mo.Near(y, ws),
  sl: T.Le(Sl.sold_of(w), Sl.sold_of(w2)) & Mo.Landing(S.h_parts(e), t, item, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2})):
  (+hs, l) = sl
  exit_fired(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, k, w2, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, hs, Go.goes_is(e, Some{i}, xs, i, Sp.Tail{True{}, item, 1n+k, r, h, from}, item, Sp.r_m(S.h_r(e)), n0, top, 0n, 0n, w, t, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w2, so, gx, {==}, st, ou, fu, Bk.beyond_real(S.h_parts(e), i, item, y),
    (%Equal.sym(+List<Mo.Door>, Mo.beyond(S.h_parts(e), B.plain(i), item, y), Pl.beyond(S.h_parts(e), i, item, y), Bk.same_beyond(S.h_parts(e), i, item, y)) : M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, _))
      Bk.near_all(ws, y, Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), i, dr, nr)), l))

def exit_sent(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, n: Nat, +k: Nat, +w2: B.Work, +ws: +List<B.Way>, +y: B.Way, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +dr: M.Yes(Pl.all_ways(ws, Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), i)), +en: {n == 1n+k : Nat}, nr: Mo.Near(y, ws),
  l: Mo.Landing(S.h_parts(e), t, item, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2})):
  match n:
    case 0n:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), k, tk, tu, count, hd), w2})), A.true_false(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), 0n, 1n+k, en)))
    case 1n++k0:
      %Ho.pred_eq(k0, k, en) : Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), _, tk, tu, count, hd), w2}))
      exit_land(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, k0, w2, ws, y, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, dr, nr, Sd.pass_sold(Sl.sold_of(w), S.h_parts(e), t, item, Mo.beyond(S.h_parts(e), B.plain(i), item, y), w, w2, A.le_refl(Sl.sold_of(w)), l))

def exit_stays(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +n: Nat, +ws: +List<B.Way>, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), no: {n == 0n : Nat} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), item), li: Linked(xs, from, i, item, n, r)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{En.stock(Sp.ore(item), n, tk, tu, count, hd), w})):
  (+fr, p1) = li
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, p4) = p3
  (+gl, +lg) = p4
  exit_none(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd, n, ws, Nat.is_lt(n, 10n), Nat.is_lt(n3, 10n), fr, n3, odd, had, {==}, {==}, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, gl, lg, Ho.two_places(Nat.is_eq(from, i), xs, from, i, Sp.Link{fr, item, n3, odd, had, i}, Sp.Tail{True{}, item, n, r, h, from}, {==}, gl, gx, {==}, {==}), rb, no)

# ---- Its update ----

def exit_stay2(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +u: Nat, +count: Nat, +n: Nat, +ws: +List<B.Way>, +c: B.Cell, +w2: B.Work, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)),
  +ec: {c == En.stock(Sp.ore(item), n, tk, u, count, False{}) : B.Cell}, +ev: {w2 == w : B.Work}, no: {n == 0n : Nat} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), En.item(Sp.ore(item)))) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{c, w2})):
  %Equal.sym(B.Work, w2, w, ev) : Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{c, _}))
  %Equal.sym(B.Cell, c, En.stock(Sp.ore(item), n, tk, u, count, False{}), ec) : Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{_, w}))
  exit_stays(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, u, count, False{}, n, ws, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, rb,
    (%Ho.ore_item(item, so) : {n == 0n : Nat} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), _)
      no), linked(Pl.p_outs(S.h_p(e)), xs, from, i, item, n, r, h, gx, ou))

def exit_go2(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +u: Nat, +count: Nat, +n: Nat, +ws: +List<B.Way>, +k: Nat, +y: B.Way, +c: B.Cell, +w2: B.Work, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +dr: M.Yes(Pl.all_ways(ws, Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), i)), +en: {n == 1n+k : Nat},
  +ec: {c == En.stock(Sp.ore(item), k, tk, u, count, False{}) : B.Cell}, nr: Mo.Near(y, ws), l: Mo.Landing(S.h_parts(e), t, En.item(Sp.ore(item)), Mo.beyond(S.h_parts(e), B.plain(i), En.item(Sp.ore(item)), y), w, w2)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{c, w2})):
  %Equal.sym(B.Cell, c, En.stock(Sp.ore(item), k, tk, u, count, False{}), ec) : Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.Moved{_, w2}))
  exit_sent(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, u, count, False{}, n, k, w2, ws, y, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, dr, en, nr,
    (%Ho.ore_item(item, so) : Mo.Landing(S.h_parts(e), t, _, Mo.beyond(S.h_parts(e), B.plain(i), _, y), w, w2)
      l))

def exit_moved(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +count: Nat, +n: Nat, +ws: +List<B.Way>, mv: B.Moved, +fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}, +nt: T.Le(n, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed(S.h_r(e)))), Nat.mul(5n, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)))),
  +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w), +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), +dr: M.Yes(Pl.all_ways(ws, Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), i)),
  h1: En.Handed(Sp.ore(item), n, tk, count, ws, S.h_parts(e), t, i, w, mv)) -> Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, mv)):
  match mv:
    case B.Moved{+c, +w2}:
      match h1:
        case Inl{a}:
          (+u, a1) = a
          (ec, a2) = a1
          (ev, no) = a2
          exit_stay2(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, u, count, n, ws, c, w2, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, rb, ec, ev, no)
        case Inr{a}:
          (+u, a1) = a
          (+k, a2) = a1
          (+y, a3) = a2
          (en, a4) = a3
          (ec, a5) = a4
          (nr, l) = a5
          exit_go2(e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, u, count, n, ws, k, y, c, w2, fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv, dr, en, ec, nr, l)

def exit_same(item: M.Item, +so: M.Yes(Co.solid(item)), +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool, +pw: Bool, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) ->
    {B.update(Some{B.Span{True{}, pw, None{}, En.open3(), near}}, En.stock(Sp.ore(item), n, tk, tu, count, hd), parts, t, i, w) == En.hands(Sp.ore(item), n, tk, tu, count, parts, t, i, near, w) : B.Moved}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd({B.update(Some{B.Span{True{}, pw, None{}, En.open3(), near}}, En.stock(Sp.ore(M.Silicon{}), n, tk, tu, count, hd), parts, t, i, w) == En.hands(Sp.ore(M.Silicon{}), n, tk, tu, count, parts, t, i, near, w) : B.Moved}, M.clash(so))

law exit_with:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +v: Sc.Eve
  for +top: Nat
  for +n0: Nat
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +i: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +item: M.Item
  for +n: Nat
  for +r: Nat
  for +h: Nat
  for +from: Nat
  for +fi: Sc.Firm(e, t, z)
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}
  for +so: M.Yes(Co.solid(item))
  for +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item))
  for +bl: M.Yes(Pl.by_link(S.h_p(e), item))
  for +hd: M.Yes(Bool.not(Lu.has_dir(Sp.near_of(p), Game.South{})))
  for +dr: M.Yes(Pl.all_ways(Sp.near_of(p), Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), i))
  for +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, Sp.near_of(p), S.h_parts(e), i, item))
  for +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{True{}, item, n, r, h, from}, c, c0)
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +lv: Sc.Level(e, B.warm_of(t), v, xs, w)
  Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w)))

def exit_with(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, fi, get, so, lk, bl, hd, dr, rb, fit, st, ou, fu, lv):
  +mv = {En.hands(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), S.h_parts(e), t, i, Sp.near_of(p), w) : B.Moved}
  +eq = {(%exit_same(item, so, n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c), Sp.power_of(p), Sp.near_of(p), S.h_parts(e), t, i, w) : {B.update(Some{p}, c, S.h_parts(e), t, i, w) == _ : B.Moved}
    Ho.part_cell(p, c, Sp.exit_part(p), Sp.stock_cell(item, n, Sp.count_of(c), Sp.had_of(c), c), S.h_parts(e), t, i, w, Ph.tail_part(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, fit), Ph.tail_cell(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, fit))) : {B.update(Some{p}, c, S.h_parts(e), t, i, w) == mv : B.Moved}}
  %Equal.sym(B.Moved, B.update(Some{p}, c, S.h_parts(e), t, i, w), mv, eq) : Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, _))
  exit_moved(e, t, z, v, top, n0, xs, w, i, item, r, h, from, Sp.take_of(c), Sp.count_of(c), n, Sp.near_of(p), mv, fi, so, bl, lk, get, Ph.tail_ten(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, fit), Ph.tail_deep(S.h_r(e), p, c, c0, True{}, item, n, r, h, from, fit), st, ou, fu, lv, rb, dr,
    En.hands_is(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), S.h_parts(e), t, i, Sp.near_of(p), w, S.b_valves(e, xs, B.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, xs, w, st)), hd))

law exit_is:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +v: Sc.Eve
  for +top: Nat
  for +n0: Nat
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +i: Nat
  for +p: B.Part
  for +c: B.Cell
  for +c0: B.Cell
  for +item: M.Item
  for +n: Nat
  for +r: Nat
  for +h: Nat
  for +from: Nat
  for +fi: Sc.Firm(e, t, z)
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Tail{True{}, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}
  for si: Sc.SiteTail(e, i, Sp.near_of(p), item)
  for +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{True{}, item, n, r, h, from}, c, c0)
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n0, top, w)
  for +lv: Sc.Level(e, B.warm_of(t), v, xs, w)
  Sc.After(e, B.warm_of(t), v, n0, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w)))

def exit_is(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, fi, get, si, fit, st, ou, fu, lv):
  (a, b) = si
  (so, lk) = a
  (b1, b2) = b
  (bl, hd) = b1
  (dr, rb) = b2
  exit_with(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, fi, get, so, lk, bl, hd, dr, rb, fit, st, ou, fu, lv)
