W=lambda zs,done="done",todo="todo":f"S.work(b, {zs}, {done}, {todo}, sold)"
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetHand.bend as H
import ./NetLand.bend as L
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetShut.bend as Sh
import ./NetState.bend as S
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Pl
import ./Timing.bend as T

# The visit of an end of a phase conveyor, and of the phase conveyor outside
# that sends to it, in any print: what the machine does is a give or a send.

# ---- A visit in the machine ----

def next_is(+ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +i: Nat, +todo: +List<Nat>, +sold: Nat, +s: S.Spot, +p: B.Part, +g: {S.get(zs, i) == Some{s} : Maybe<&2, S.Spot>}, +q: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}) ->
    {Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)) == B.settle(i, B.update(Some{p}, S.cell(b, s), ps, tk, i, S.work(b, zs, done, todo, sold))) : B.Work}:
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, S.cells(b, zs), i), Some{S.cell(b, s)}, S.get_cell(b, zs, i, s, g)) : {B.visit(_, List.get(&2, B.Part, ps, i), ps, tk, i, S.work(b, zs, done, todo, sold)) == B.settle(i, B.update(Some{p}, S.cell(b, s), ps, tk, i, S.work(b, zs, done, todo, sold))) : B.Work}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, ps, i), Some{p}, q) : {B.visit(Some{S.cell(b, s)}, _, ps, tk, i, S.work(b, zs, done, todo, sold)) == B.settle(i, B.update(Some{p}, S.cell(b, s), ps, tk, i, S.work(b, zs, done, todo, sold))) : B.Work}
  {==}

# The block is put back and stays awake.
def settled(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +s: S.Spot, +c: B.Cell, +e: {c == S.cell(b, s) : B.Cell}, +up: M.No(B.cell_asleep(S.cell(b, s)))) ->
    {B.settle(i, B.Moved{c, S.work(b, zs, done, todo, sold)}) == S.work(b, S.set(i, s, zs), i <> done, todo, sold) : B.Work}:
  %Equal.sym(B.Cell, c, S.cell(b, s), e) : {B.settle(i, B.Moved{_, S.work(b, zs, done, todo, sold)}) == S.work(b, S.set(i, s, zs), i <> done, todo, sold) : B.Work}
  %Equal.sym(Bool, B.cell_asleep(S.cell(b, s)), False{}, up) : {B.requeue(_, S.cell(b, s), i, S.work(b, zs, done, todo, sold)) == S.work(b, S.set(i, s, zs), i <> done, todo, sold) : B.Work}
  Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, i <> done, todo, sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, zs), i, S.cell(b, s)), S.cells(b, S.set(i, s, zs)),
    Equal.sym(+List<B.Cell>, S.cells(b, S.set(i, s, zs)), List.set(&2, B.Cell, S.cells(b, zs), i, S.cell(b, s)), S.set_cell(b, zs, i, s)))

# An end or a link is never asleep.
def stock_up(o: En.Ore, +n: Nat, +take: M.Item, +turn: Nat, +count: Nat, +had: Bool) -> M.No(B.cell_asleep(En.stock(o, n, take, turn, count, had))):
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

# ---- An end is visited ----

def vat(x: S.Vat, +n: Nat, +take: M.Item, +turn: Nat) -> S.Vat:
  match x:
    case S.Vat{ore, n0, tk, tn, seen}:
      S.Vat{ore, n, take, turn, True{}}

# What the plan says about the end at i: its neighbours and whom it can give to.
def EndPlan(+ps: +List<B.Part>, +ks: +List<S.Role>, +i: Nat, +o: En.Ore, +p: B.Part, +ws: +List<B.Way>, +rope: +List<Nat>) -> Data:
  M.Both(Sh.Mixed(S.near_of(p), ws), M.Both(M.Yes(H.clear(S.open_of(p), ws)), M.Both(M.Yes(L.allow_ways(ps, B.plain(i), ks, En.item(o), L.Smelters{}, rope, ws)),
    M.Yes(Sh.cover(ps, B.plain(i), En.item(o), L.Smelters{}, ks, ws, rope)))))

# It keeps its items, for it has none or all it can give to are full.
def Keeps(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, Nat, +u => M.Both({v == S.work(b, S.set(i, S.OnEnd{vat(x, S.k_n(x), S.k_take(x), u)}, zs), i <> done, todo, sold) : B.Work}, Either<&2, &2, {S.k_n(x) == 0n : Nat}, Sh.Fulls(o, zs, rope)>)>

# It gives one to smelter k.
def Gives(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, Nat, +u => Sigma<&2, &2, Nat, +m => Sigma<&2, &2, Nat, +k => Sigma<&2, &2, S.Stove, +y => Sigma<&2, &2, +List<S.Spot>, +ys =>
    M.Both({S.k_n(x) == 1n+m : Nat}, M.Both(M.Yes(L.among(k, rope)), M.Both({S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, M.Both(T.Le(1n+Pu.ore(o, y), 10n), M.Both(S.Flat(zs, ys),
      {v == S.work(b, S.set(i, S.OnEnd{vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys)), i <> done, todo, sold) : B.Work})))))>>>>>

def EndStep(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work) -> Data:
  Either<&2, &2, Keeps(b, zs, done, todo, sold, i, x, o, rope, v), Gives(b, zs, done, todo, sold, i, x, o, rope, v)>

def end_cell(+b: N.Beat, x: S.Vat, +n: Nat, +turn: Nat) -> {En.stock(S.k_ore(x), n, S.k_take(x), turn, 0n, False{}) == S.cell(b, S.OnEnd{vat(x, n, S.k_take(x), turn)}) : B.Cell}:
  match x:
    case S.Vat{ore, n0, tk, tn, seen}:
      {==}

def end_up(+b: N.Beat, x: S.Vat, +n: Nat, +take: M.Item, +turn: Nat) -> M.No(B.cell_asleep(S.cell(b, S.OnEnd{vat(x, n, take, turn)}))):
  match x:
    case S.Vat{+ore, n0, tk, tn, seen}:
      stock_up(ore, n, take, turn, 0n, False{})

def gave(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +oo: {S.k_ore(x) == o : En.Ore}, +u: Nat, +m: Nat, +e: {S.k_n(x) == 1n+m : Nat}, +c: B.Cell, +v: B.Work,
  +ce: {c == En.stock(o, m, S.k_take(x), u, 0n, False{}) : B.Cell}, f: Pu.Filled(b, zs, done, todo, sold, o, rope, v)) -> EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.Moved{c, v})):
  (+k, (+y, (+ys, (+am, (+g, (+lt, (+flat, q))))))) = f
  +s = {S.OnEnd{vat(x, m, S.k_take(x), u)} : S.Spot}
  %Equal.sym(B.Work, v, S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, ys), done, todo, sold), q) : EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.Moved{c, _}))
  Inr{(u, (m, (k, (y, (ys, (e, (am, (g, (lt, (flat, settled(b, S.set(k, S.OnStove{Pu.fill(o, y)}, ys), done, todo, sold, i, s, c,
    Equal.trans(B.Cell, c, En.stock(o, m, S.k_take(x), u, 0n, False{}), S.cell(b, s), ce, (%oo : {En.stock(_, m, S.k_take(x), u, 0n, False{}) == S.cell(b, s) : B.Cell}
      end_cell(b, x, m, u))), end_up(b, x, m, S.k_take(x), u))))))))))))}

def stayed(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +oo: {S.k_ore(x) == o : En.Ore}, +u: Nat, +c: B.Cell, +v: B.Work,
  +ce: {c == En.stock(o, S.k_n(x), S.k_take(x), u, 0n, False{}) : B.Cell}, +q: {v == S.work(b, zs, done, todo, sold) : B.Work}, +why: Either<&2, &2, {S.k_n(x) == 0n : Nat}, Sh.Fulls(o, zs, rope)>) -> EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.Moved{c, v})):
  +s = {S.OnEnd{vat(x, S.k_n(x), S.k_take(x), u)} : S.Spot}
  %Equal.sym(B.Work, v, S.work(b, zs, done, todo, sold), q) : EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.Moved{c, _}))
  Inl{(u, (settled(b, zs, done, todo, sold, i, s, c,
    Equal.trans(B.Cell, c, En.stock(o, S.k_n(x), S.k_take(x), u, 0n, False{}), S.cell(b, s), ce, (%oo : {En.stock(_, S.k_n(x), S.k_take(x), u, 0n, False{}) == S.cell(b, s) : B.Cell}
      end_cell(b, x, S.k_n(x), u))), end_up(b, x, S.k_n(x), S.k_take(x), u)), why))}

def why_is(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +i: Nat, +o: En.Ore, +p: B.Part, +ws: +List<B.Way>, +rope: +List<Nat>, +n: Nat, +fits: S.Fits(t, S.kinds(zs), ps), +mix: Sh.Mixed(S.near_of(p), ws), +co: M.Yes(Sh.cover(ps, B.plain(i), En.item(o), L.Smelters{}, S.kinds(zs), ws, rope)),
  h: {n == 0n : Nat} | Mo.Nobody(S.near_of(p), ps, S.cells(b, zs), B.plain(i), En.item(o))) -> Either<&2, &2, {n == 0n : Nat}, Sh.Fulls(o, zs, rope)>:
  match h:
    case Inl{e}:
      Inl{e}
    case Inr{+no}:
      Inr{Sh.fulls(rope, t, ps, b, zs, o, B.plain(i), S.near_of(p), ws, fits, mix, co, no)}

def handed(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +p: B.Part, +ws: +List<B.Way>, +rope: +List<Nat>, +fits: S.Fits(t, S.kinds(zs), ps), +oo: {S.k_ore(x) == o : En.Ore},
  +mix: Sh.Mixed(S.near_of(p), ws), +al: M.Yes(L.allow_ways(ps, B.plain(i), S.kinds(zs), En.item(o), L.Smelters{}, rope, ws)), +co: M.Yes(Sh.cover(ps, B.plain(i), En.item(o), L.Smelters{}, S.kinds(zs), ws, rope)), r: B.Moved,
  h: En.Handed(o, S.k_n(x), S.k_take(x), 0n, S.near_of(p), ps, tk, i, S.work(b, zs, done, todo, sold), r)) -> EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, r)):
  match r h:
    case B.Moved{+c, +v} Inl{h1}:
      (+u, h2) = h1
      (+ce, h3) = h2
      (+q, h4) = h3
      stayed(b, zs, done, todo, sold, i, x, o, rope, oo, u, c, v, ce, q, why_is(t, ps, b, zs, i, o, p, ws, rope, S.k_n(x), fits, mix, co, h4))
    case B.Moved{+c, +v} Inr{h1}:
      (+u, h2) = h1
      (+m, h3) = h2
      (+y, h4) = h3
      (+e, h5) = h4
      (+ce, h6) = h5
      (ny, l) = h6
      gave(b, zs, done, todo, sold, i, x, o, rope, oo, u, m, e, c, v, ce, Pu.fills(t, ps, tk, b, zs, done, todo, sold, o, rope, v,
        L.strikes(t, ps, tk, b, zs, done, todo, sold, En.item(o), L.Smelters{}, rope, Mo.beyond(ps, B.plain(i), En.item(o), y), v, fits, Sh.real_beyond(ps, B.plain(i), En.item(o), y),
          L.allow_near(ps, B.plain(i), S.kinds(zs), En.item(o), L.Smelters{}, rope, ws, y, Sh.mixed_in(S.near_of(p), ws, mix, y, ny), al), l)))

def end_update(o: En.Ore, +n: Nat, +take: M.Item, +turn: Nat, +open: B.Sides, +near: +List<B.Way>, +ps: +List<B.Part>, +tk: B.Tick, +i: Nat, +w: B.Work) ->
    {H.hands(open, o, n, take, turn, 0n, ps, tk, i, near, w) == B.update(Some{S.end_part(open, near)}, En.stock(o, n, take, turn, 0n, False{}), ps, tk, i, w) : B.Moved}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

law end_goes:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +tk: B.Tick
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +i: Nat
  for +x: S.Vat
  for +o: En.Ore
  for +p: B.Part
  for +ws: +List<B.Way>
  for +rope: +List<Nat>
  for +fits: S.Fits(t, S.kinds(zs), ps)
  for +g: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}
  for +oo: {S.k_ore(x) == o : En.Ore}
  for +q: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}
  for +ft: S.Fit(t, S.AnEnd{o}, p)
  for +pl: EndPlan(ps, S.kinds(zs), i, o, p, ws, rope)
  EndStep(b, zs, done, todo, sold, i, x, o, rope, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)))

def end_goes(t, ps, tk, b, zs, done, todo, sold, i, x, o, p, ws, rope, fits, g, oo, q, ft, pl):
  (+mix, (+cl, (+al, co))) = pl
  +w = {S.work(b, zs, done, todo, sold) : B.Work}
  +hs = {H.hands(S.open_of(p), o, S.k_n(x), S.k_take(x), S.k_turn(x), 0n, ps, tk, i, S.near_of(p), w) : B.Moved}
  %Equal.sym(B.Work, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)), B.settle(i, B.update(Some{p}, S.cell(b, S.OnEnd{x}), ps, tk, i, w)), next_is(ps, tk, b, zs, done, i, todo, sold, S.OnEnd{x}, p, g, q)) : EndStep(b, zs, done, todo, sold, i, x, o, rope, _)
  %Equal.sym(B.Part, p, S.end_part(S.open_of(p), S.near_of(p)), ft) : EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.update(Some{_}, S.cell(b, S.OnEnd{x}), ps, tk, i, w)))
  %Equal.sym(En.Ore, S.k_ore(x), o, oo) : EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.update(Some{S.end_part(S.open_of(p), S.near_of(p))}, En.stock(_, S.k_n(x), S.k_take(x), S.k_turn(x), 0n, False{}), ps, tk, i, w)))
  %end_update(o, S.k_n(x), S.k_take(x), S.k_turn(x), S.open_of(p), S.near_of(p), ps, tk, i, w) : EndStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, _))
  handed(t, ps, tk, b, zs, done, todo, sold, i, x, o, p, ws, rope, fits, oo, mix, al, co, hs,
    H.hands_is(S.open_of(p), o, S.k_n(x), S.k_take(x), S.k_turn(x), 0n, ps, tk, i, S.near_of(p), w, S.valves_at(t, b, zs, ps, fits), H.clear_mixed(S.open_of(p), S.near_of(p), ws, mix, cl)))
'''
open("model/NetFlow.bend","w").write(o)
