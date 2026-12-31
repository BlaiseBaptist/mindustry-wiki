import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetFlow.bend as Fl
import ./NetLand.bend as L
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetShut.bend as Sh
import ./NetState.bend as S
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Pl
import ./Timing.bend as T

# The visit of the phase conveyor outside that sends ore to an end, in any
# print: it waits, or sends one item, or its end is full.

# ---- Ore in an end ----

def deep(y: S.Vat) -> S.Vat:
  match y:
    case S.Vat{ore, n, take, turn, seen}:
      S.Vat{ore, 1n+n, take, turn, seen}

def Sunk(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, Nat, +k => Sigma<&2, &2, S.Vat, +y => Sigma<&2, &2, +List<S.Spot>, +ys =>
    M.Both(M.Yes(L.among(k, rope)), M.Both({S.get(zs, k) == Some{S.OnEnd{y}} : Maybe<&2, S.Spot>}, M.Both({S.k_ore(y) == o : En.Ore}, M.Both(T.Le(1n+S.k_n(y), 10n), M.Both(S.Flat(zs, ys),
      {v == S.work(b, S.set(k, S.OnEnd{deep(y)}, ys), done, todo, sold) : B.Work})))))>>>

def and_1(a: Bool, b: Bool, e: M.Yes(a && b)) -> M.Yes(a):
  L.and_l(a, b, e)

def end_takes(o: En.Ore, +n: Nat, +take: M.Item, +turn: Nat, +open: B.Sides, +near: +List<B.Way>, +dir: Game.Rot, +f: B.From) ->
    {Mo.taker(Some{S.end_part(open, near)}, Some{En.stock(o, n, take, turn, 0n, False{})}, dir, f, En.item(o)) == (Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{})) : Bool}:
  match o:
    case En.Coal{}:
      Pu.guard_is(Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}), B.Stock{0n, 1n+n, 0n, take, turn, Nil{}, 0n, False{}})
    case En.Sand{}:
      Pu.guard_is(Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}), B.Stock{1n+n, 0n, 0n, take, turn, Nil{}, 0n, False{}})

def in_end(+b: N.Beat, +k: Nat, +dir: Game.Rot, +f: B.From, o: En.Ore, +tk: B.Tick, +ys: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +n: Nat, +take: M.Item, +turn: Nat, +seen: Bool, +open: B.Sides, +near: +List<B.Way>,
  +e: M.Yes(Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}))) ->
    {Mo.arrive(Some{S.end_part(open, near)}, Some{k}, Some{En.stock(o, n, take, turn, 0n, False{})}, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnEnd{S.Vat{o, 1n+n, take, turn, seen}}, ys), done, todo, sold) : B.Work}:
  match o:
    case En.Coal{}:
      %Equal.sym(Bool, Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}), True{}, e) : {B.stored(B.guard(_, B.Stock{0n, 1n+n, 0n, take, turn, Nil{}, 0n, False{}}), False{}, Some{k}, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnEnd{S.Vat{En.Coal{}, 1n+n, take, turn, seen}}, ys), done, todo, sold) : B.Work}
      Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, todo, sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, ys), k, B.Stock{0n, 1n+n, 0n, take, turn, Nil{}, 0n, False{}}), S.cells(b, S.set(k, S.OnEnd{S.Vat{En.Coal{}, 1n+n, take, turn, seen}}, ys)),
        Equal.sym(+List<B.Cell>, S.cells(b, S.set(k, S.OnEnd{S.Vat{En.Coal{}, 1n+n, take, turn, seen}}, ys)), List.set(&2, B.Cell, S.cells(b, ys), k, B.Stock{0n, 1n+n, 0n, take, turn, Nil{}, 0n, False{}}), S.set_cell(b, ys, k, S.OnEnd{S.Vat{En.Coal{}, 1n+n, take, turn, seen}})))
    case En.Sand{}:
      %Equal.sym(Bool, Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}), True{}, e) : {B.stored(B.guard(_, B.Stock{1n+n, 0n, 0n, take, turn, Nil{}, 0n, False{}}), False{}, Some{k}, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnEnd{S.Vat{En.Sand{}, 1n+n, take, turn, seen}}, ys), done, todo, sold) : B.Work}
      Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, todo, sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, ys), k, B.Stock{1n+n, 0n, 0n, take, turn, Nil{}, 0n, False{}}), S.cells(b, S.set(k, S.OnEnd{S.Vat{En.Sand{}, 1n+n, take, turn, seen}}, ys)),
        Equal.sym(+List<B.Cell>, S.cells(b, S.set(k, S.OnEnd{S.Vat{En.Sand{}, 1n+n, take, turn, seen}}, ys)), List.set(&2, B.Cell, S.cells(b, ys), k, B.Stock{1n+n, 0n, 0n, take, turn, Nil{}, 0n, False{}}), S.set_cell(b, ys, k, S.OnEnd{S.Vat{En.Sand{}, 1n+n, take, turn, seen}})))

def sink_go(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +p: B.Part, +dir: Game.Rot, +f: B.From,
  +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +ft: S.Fit(t, S.AnEnd{o}, p), +tkn: {Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, En.item(o)) == True{} : Bool},
  +out: {v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}, y: S.Vat, +g: {S.get(zs, k) == Some{S.OnEnd{y}} : Maybe<&2, S.Spot>}, +oo: {S.k_ore(y) == o : En.Ore}) -> Sunk(b, zs, done, todo, sold, o, rope, v):
  match y:
    case S.Vat{+o1, +n, +take, +turn, +seen}:
      +g1 = {(%oo : {S.get(zs, k) == Some{S.OnEnd{S.Vat{_, n, take, turn, seen}}} : Maybe<&2, S.Spot>}
        g) : {S.get(zs, k) == Some{S.OnEnd{S.Vat{o, n, take, turn, seen}}} : Maybe<&2, S.Spot>}}
      +c1 = {S.get_cell(b, zs, k, S.OnEnd{S.Vat{o, n, take, turn, seen}}, g1) : {List.get(&2, B.Cell, S.cells(b, zs), k) == Some{En.stock(o, n, take, turn, 0n, False{})} : Maybe<&2, B.Cell>}}
      +c2 = {S.get_cell(b, ys, k, S.OnEnd{S.Vat{o, n, take, turn, seen}}, S.flat_get(zs, ys, k, S.OnEnd{S.Vat{o, n, take, turn, seen}}, flat, g1, {==})) : {List.get(&2, B.Cell, S.cells(b, ys), k) == Some{En.stock(o, n, take, turn, 0n, False{})} : Maybe<&2, B.Cell>}}
      +e = {(%end_takes(o, n, take, turn, S.open_of(p), S.near_of(p), dir, f) : {_ == True{} : Bool}
        %c1 : {Mo.taker(Some{S.end_part(S.open_of(p), S.near_of(p))}, _, dir, f, En.item(o)) == True{} : Bool}
        %ft : {Mo.taker(Some{_}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, En.item(o)) == True{} : Bool}
        tkn) : M.Yes(Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}))}
      +o2 = {(%c2 : {v == Mo.arrive(Some{S.end_part(S.open_of(p), S.near_of(p))}, Some{k}, _, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}
        %ft : {v == Mo.arrive(Some{_}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}
        out) : {v == Mo.arrive(Some{S.end_part(S.open_of(p), S.near_of(p))}, Some{k}, Some{En.stock(o, n, take, turn, 0n, False{})}, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}}
      (k, (S.Vat{o, n, take, turn, seen}, (ys, (am, (g1, ({==}, ((%A.add_zero(n) : T.Le(1n+_, 10n)
        Pu.lt_le(Nat.add(n, 0n), 10n, L.and_l(Nat.is_lt(Nat.add(n, 0n), 10n), B.link_of(f) || False{}, e))), (flat, Equal.trans(B.Work, v, Mo.arrive(Some{S.end_part(S.open_of(p), S.near_of(p))}, Some{k}, Some{En.stock(o, n, take, turn, 0n, False{})}, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)), S.work(b, S.set(k, S.OnEnd{S.Vat{o, 1n+n, take, turn, seen}}, ys), done, todo, sold), o2,
          in_end(b, k, dir, f, o, tk, ys, done, todo, sold, n, take, turn, seen, S.open_of(p), S.near_of(p), e))))))))))

def sink_at(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +p: B.Part, +dir: Game.Rot, +f: B.From,
  +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +ft: S.Fit(t, S.AnEnd{o}, p), +tkn: {Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, En.item(o)) == True{} : Bool},
  +out: {v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}, +s: S.Spot, +gs: {S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, i: Pu.Is_end(o, s)) -> Sunk(b, zs, done, todo, sold, o, rope, v):
  (+y, (+q, oo)) = i
  sink_go(t, ps, tk, b, zs, done, todo, sold, o, rope, v, k, ys, p, dir, f, am, flat, ft, tkn, out, y, (%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    gs), oo)

def sink_seen(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +p: B.Part, +dir: Game.Rot, +f: B.From,
  +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +ft: S.Fit(t, S.AnEnd{o}, p), +tkn: {Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, En.item(o)) == True{} : Bool},
  +out: {v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}, h: Pu.Seen(zs, k, S.AnEnd{o})) -> Sunk(b, zs, done, todo, sold, o, rope, v):
  (+s, (+gs, r)) = h
  sink_at(t, ps, tk, b, zs, done, todo, sold, o, rope, v, k, ys, p, dir, f, am, flat, ft, tkn, out, s, gs, Pu.is_end(o, s, r))

law sinks:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +tk: B.Tick
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +o: En.Ore
  for +rope: +List<Nat>
  for +v: B.Work
  for h: L.Struck(t, ps, tk, b, zs, done, todo, sold, En.item(o), L.Ends{o}, rope, v)
  Sunk(b, zs, done, todo, sold, o, rope, v)

def sinks(t, ps, tk, b, zs, done, todo, sold, o, rope, v, h):
  (+k, (+ys, (+p, (+dir, (+f, (+am, (+hk, (+flat, (+ft, (+tkn, (+out, st))))))))))) = h
  sink_seen(t, ps, tk, b, zs, done, todo, sold, o, rope, v, k, ys, p, dir, f, am, flat, ft, tkn, out, Pu.seen(zs, k, S.AnEnd{o}, hk))

# ---- The phase conveyor outside is visited ----

# What the plan says about the one at i: it sends to block `to`, the end of the rope.
def LinkPlan(+ps: +List<B.Part>, +ks: +List<S.Role>, +i: Nat, +o: En.Ore, +p: B.Part, +to: Nat, +dir: Game.Rot, +rope: +List<Nat>) -> Data:
  M.Both({S.way_of(p) == B.Way{to, dir} : B.Way}, M.Both(M.Yes(L.allow(ks, En.item(o), L.Ends{o}, rope, Pl.door(ps, i, to, dir, o))),
    M.Yes(Sh.cover_doors(L.Ends{o}, ks, Pl.door(ps, i, to, dir, o), rope))))

def EndsFull(+zs: +List<S.Spot>, rope: +List<Nat>) -> Data:
  match rope:
    case Nil{}:
      Unit
    case Con{+k, r}:
      M.Both(Sh.EndFull(zs, k), EndsFull(zs, r))

# It waits, or its ore is spent, or the end is full.
def Rests(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, M.Item, +u => M.Both({v == S.work(b, S.set(i, S.OnLink{Fl.vat(x, S.k_n(x), u, S.k_turn(x))}, zs), i <> done, todo, sold) : B.Work}, Either<&2, &2, M.No(N.is_go(b)), Either<&2, &2, {S.k_n(x) == 0n : Nat}, EndsFull(zs, rope)>>)>

def Sends(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, M.Item, +u => Sigma<&2, &2, Nat, +m => Sigma<&2, &2, Nat, +k => Sigma<&2, &2, S.Vat, +y => Sigma<&2, &2, +List<S.Spot>, +ys =>
    M.Both(M.Yes(N.is_go(b)), M.Both({S.k_n(x) == 1n+m : Nat}, M.Both(M.Yes(L.among(k, rope)), M.Both({S.get(zs, k) == Some{S.OnEnd{y}} : Maybe<&2, S.Spot>}, M.Both(T.Le(1n+S.k_n(y), 10n), M.Both(S.Flat(zs, ys),
      {v == S.work(b, S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{deep(y)}, ys)), i <> done, todo, sold) : B.Work}))))))>>>>>

def LinkStep(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work) -> Data:
  Either<&2, &2, Rests(b, zs, done, todo, sold, i, x, rope, v), Sends(b, zs, done, todo, sold, i, x, o, rope, v)>

def links_no(rope: +List<Nat>, +t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +o: En.Ore, +es: +List<Mo.Door>, +fits: S.Fits(t, S.kinds(zs), ps), +real: Mo.Real(ps, es), +c: M.Yes(Sh.cover_doors(L.Ends{o}, S.kinds(zs), es, rope)),
  +no: {Mo.any(es, S.cells(b, zs), En.item(o)) == False{} : Bool}) -> EndsFull(zs, rope):
  match rope:
    case Nil{}:
      Unit{}
    case Con{+k, +r}:
      +hh = {L.hits(L.Ends{o}, List.get(&2, S.Role, S.kinds(zs), k)) : Bool}
      +c1 = {L.and_l(hh && Sh.reaches(L.Ends{o}, k, es), Sh.cover_doors(L.Ends{o}, S.kinds(zs), es, r), c) : M.Yes(hh && Sh.reaches(L.Ends{o}, k, es))}
      (Sh.end_is(t, b, zs, o, k, Sh.meets(t, ps, b, zs, En.item(o), L.Ends{o}, k, fits, L.and_l(hh, Sh.reaches(L.Ends{o}, k, es), c1), Sh.any_no(es, ps, S.cells(b, zs), En.item(o), L.Ends{o}, k, real, no, L.and_r(hh, Sh.reaches(L.Ends{o}, k, es), c1)))),
        links_no(r, t, ps, b, zs, o, es, fits, real, L.and_r(hh && Sh.reaches(L.Ends{o}, k, es), Sh.cover_doors(L.Ends{o}, S.kinds(zs), es, r), c), no))

def after_go(b: N.Beat) -> Nat:
  match b:
    case N.Cold{}:
      0n
    case N.Rest{}:
      1n
    case N.Go{}:
      2n

def link_cell(b: N.Beat, x: S.Vat, +n: Nat, +tk: M.Item) -> {En.stock(S.k_ore(x), n, tk, S.k_turn(x), S.count_of(N.next(b)), True{}) == S.cell(b, S.OnLink{Fl.vat(x, n, tk, S.k_turn(x))}) : B.Cell}:
  match b x:
    case N.Cold{} S.Vat{ore, n0, t0, tn, seen}:
      {==}
    case N.Rest{} S.Vat{ore, n0, t0, tn, seen}:
      {==}
    case N.Go{} S.Vat{ore, n0, t0, tn, seen}:
      {==}

def link_up(+b: N.Beat, x: S.Vat, +n: Nat, +tk: M.Item) -> M.No(B.cell_asleep(S.cell(b, S.OnLink{Fl.vat(x, n, tk, S.k_turn(x))}))):
  match x:
    case S.Vat{+ore, n0, t0, +tn, seen}:
      Fl.stock_up(ore, n, tk, tn, S.count_of(N.next(b)), S.had_of(N.next(b)))

def warm_in(b: N.Beat) -> Bool:
  match b:
    case N.Cold{}:
      False{}
    case N.Rest{}:
      True{}
    case N.Go{}:
      True{}

def link_update(o: En.Ore, b: N.Beat, tk: B.Tick, +n: Nat, +take: M.Item, +turn: Nat, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +ps: +List<B.Part>, +i: Nat, +w: B.Work, +e: {B.warm_of(tk) == warm_in(b) : Bool}) ->
    {Pl.links(N.is_go(b), o, n, take, turn, after_go(b), ps, tk, i, to, dir, w) == B.update(Some{S.link_part(B.Way{to, dir}, open, near)}, En.stock(o, n, take, turn, S.count_of(b), S.had_of(b)), ps, tk, i, w) : B.Moved}:
  match o b tk:
    case En.Coal{} N.Cold{} B.Tick{+t1, +t2, +t3, +t4}:
      %Equal.sym(Bool, t4, False{}, e) : {Pl.links(N.is_go(N.Cold{}), En.Coal{}, n, take, turn, after_go(N.Cold{}), ps, B.Tick{t1, t2, t3, _}, i, to, dir, w) == B.update(Some{S.link_part(B.Way{to, dir}, open, near)}, En.stock(En.Coal{}, n, take, turn, S.count_of(N.Cold{}), S.had_of(N.Cold{})), ps, B.Tick{t1, t2, t3, _}, i, w) : B.Moved}
      {==}
    case En.Coal{} N.Rest{} B.Tick{+t1, +t2, +t3, +t4}:
      %Equal.sym(Bool, t4, True{}, e) : {Pl.links(N.is_go(N.Rest{}), En.Coal{}, n, take, turn, after_go(N.Rest{}), ps, B.Tick{t1, t2, t3, _}, i, to, dir, w) == B.update(Some{S.link_part(B.Way{to, dir}, open, near)}, En.stock(En.Coal{}, n, take, turn, S.count_of(N.Rest{}), S.had_of(N.Rest{})), ps, B.Tick{t1, t2, t3, _}, i, w) : B.Moved}
      {==}
    case En.Coal{} N.Go{} B.Tick{+t1, +t2, +t3, +t4}:
      %Equal.sym(Bool, t4, True{}, e) : {Pl.links(N.is_go(N.Go{}), En.Coal{}, n, take, turn, after_go(N.Go{}), ps, B.Tick{t1, t2, t3, _}, i, to, dir, w) == B.update(Some{S.link_part(B.Way{to, dir}, open, near)}, En.stock(En.Coal{}, n, take, turn, S.count_of(N.Go{}), S.had_of(N.Go{})), ps, B.Tick{t1, t2, t3, _}, i, w) : B.Moved}
      {==}
    case En.Sand{} N.Cold{} B.Tick{+t1, +t2, +t3, +t4}:
      %Equal.sym(Bool, t4, False{}, e) : {Pl.links(N.is_go(N.Cold{}), En.Sand{}, n, take, turn, after_go(N.Cold{}), ps, B.Tick{t1, t2, t3, _}, i, to, dir, w) == B.update(Some{S.link_part(B.Way{to, dir}, open, near)}, En.stock(En.Sand{}, n, take, turn, S.count_of(N.Cold{}), S.had_of(N.Cold{})), ps, B.Tick{t1, t2, t3, _}, i, w) : B.Moved}
      {==}
    case En.Sand{} N.Rest{} B.Tick{+t1, +t2, +t3, +t4}:
      %Equal.sym(Bool, t4, True{}, e) : {Pl.links(N.is_go(N.Rest{}), En.Sand{}, n, take, turn, after_go(N.Rest{}), ps, B.Tick{t1, t2, t3, _}, i, to, dir, w) == B.update(Some{S.link_part(B.Way{to, dir}, open, near)}, En.stock(En.Sand{}, n, take, turn, S.count_of(N.Rest{}), S.had_of(N.Rest{})), ps, B.Tick{t1, t2, t3, _}, i, w) : B.Moved}
      {==}
    case En.Sand{} N.Go{} B.Tick{+t1, +t2, +t3, +t4}:
      %Equal.sym(Bool, t4, True{}, e) : {Pl.links(N.is_go(N.Go{}), En.Sand{}, n, take, turn, after_go(N.Go{}), ps, B.Tick{t1, t2, t3, _}, i, to, dir, w) == B.update(Some{S.link_part(B.Way{to, dir}, open, near)}, En.stock(En.Sand{}, n, take, turn, S.count_of(N.Go{}), S.had_of(N.Go{})), ps, B.Tick{t1, t2, t3, _}, i, w) : B.Moved}
      {==}

# Put back with n items left.
def back(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +oo: {S.k_ore(x) == o : En.Ore}, +n: Nat, +u: M.Item) ->
    {B.settle(i, B.Moved{En.stock(o, n, u, S.k_turn(x), S.count_of(N.next(b)), True{}), S.work(b, zs, done, todo, sold)}) == S.work(b, S.set(i, S.OnLink{Fl.vat(x, n, u, S.k_turn(x))}, zs), i <> done, todo, sold) : B.Work}:
  Fl.settled(b, zs, done, todo, sold, i, S.OnLink{Fl.vat(x, n, u, S.k_turn(x))}, En.stock(o, n, u, S.k_turn(x), S.count_of(N.next(b)), True{}),
    (%oo : {En.stock(_, n, u, S.k_turn(x), S.count_of(N.next(b)), True{}) == S.cell(b, S.OnLink{Fl.vat(x, n, u, S.k_turn(x))}) : B.Cell}
      link_cell(b, x, n, u)), link_up(b, x, n, u))

def link_waits(o: En.Ore, b: N.Beat, +n: Nat, +take: M.Item, +turn: Nat, +ps: +List<B.Part>, +tk: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +no: M.No(N.is_go(b))) ->
    {Pl.links(N.is_go(b), o, n, take, turn, after_go(b), ps, tk, i, to, dir, w) == B.Moved{En.stock(o, n, take, turn, S.count_of(N.next(b)), True{}), w} : B.Moved}:
  match o b:
    case En.Coal{} N.Cold{}:
      {==}
    case En.Coal{} N.Rest{}:
      {==}
    case En.Coal{} N.Go{}:
      Empty.absurd({Pl.links(N.is_go(N.Go{}), En.Coal{}, n, take, turn, after_go(N.Go{}), ps, tk, i, to, dir, w) == B.Moved{En.stock(En.Coal{}, n, take, turn, S.count_of(N.next(N.Go{})), True{}), w} : B.Moved}, A.true_false(no))
    case En.Sand{} N.Cold{}:
      {==}
    case En.Sand{} N.Rest{}:
      {==}
    case En.Sand{} N.Go{}:
      Empty.absurd({Pl.links(N.is_go(N.Go{}), En.Sand{}, n, take, turn, after_go(N.Go{}), ps, tk, i, to, dir, w) == B.Moved{En.stock(En.Sand{}, n, take, turn, S.count_of(N.next(N.Go{})), True{}), w} : B.Moved}, A.true_false(no))

def sent(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +rope: +List<Nat>, +oo: {S.k_ore(x) == o : En.Ore}, +go: M.Yes(N.is_go(b)), +u: M.Item, +m: Nat, +e: {S.k_n(x) == 1n+m : Nat}, +v: B.Work,
  f: Sunk(b, zs, done, todo, sold, o, rope, v)) -> LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.Moved{En.stock(o, m, u, S.k_turn(x), S.count_of(N.next(b)), True{}), v})):
  (+k, (+y, (+ys, (+am, (+g, (+oy, (+lt, (+flat, q)))))))) = f
  %Equal.sym(B.Work, v, S.work(b, S.set(k, S.OnEnd{deep(y)}, ys), done, todo, sold), q) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.Moved{En.stock(o, m, u, S.k_turn(x), S.count_of(N.next(b)), True{}), _}))
  Inr{(u, (m, (k, (y, (ys, (go, (e, (am, (g, (lt, (flat, back(b, S.set(k, S.OnEnd{deep(y)}, ys), done, todo, sold, i, x, o, oo, m, u))))))))))))}

def why_full(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +i: Nat, +o: En.Ore, +to: Nat, +dir: Game.Rot, +rope: +List<Nat>, +n: Nat, +fits: S.Fits(t, S.kinds(zs), ps), +co: M.Yes(Sh.cover_doors(L.Ends{o}, S.kinds(zs), Pl.door(ps, i, to, dir, o), rope)),
  h: {n == 0n : Nat} | {Mo.any(Pl.door(ps, i, to, dir, o), S.cells(b, zs), En.item(o)) == False{} : Bool}) -> Either<&2, &2, {n == 0n : Nat}, EndsFull(zs, rope)>:
  match h:
    case Inl{e}:
      Inl{e}
    case Inr{+no}:
      Inr{links_no(rope, t, ps, b, zs, o, Pl.door(ps, i, to, dir, o), fits, Mo.outs_real(3n, B.part_at(ps, Some{to}), ps, Some{to}, dir, B.linked(i), En.item(o), {==}), co, no)}

def sends_go(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +to: Nat, +dir: Game.Rot, +rope: +List<Nat>, +fits: S.Fits(t, S.kinds(zs), ps), +oo: {S.k_ore(x) == o : En.Ore}, +go: M.Yes(N.is_go(b)),
  +al: M.Yes(L.allow(S.kinds(zs), En.item(o), L.Ends{o}, rope, Pl.door(ps, i, to, dir, o))), +co: M.Yes(Sh.cover_doors(L.Ends{o}, S.kinds(zs), Pl.door(ps, i, to, dir, o), rope)), +r: B.Moved,
  h: Pl.Sends(o, S.k_n(x), S.count_of(N.next(b)), S.k_turn(x), ps, tk, i, to, dir, S.work(b, zs, done, todo, sold), r)) -> LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, r)):
  (+u, h0) = h
  match h0:
    case Inl{h1}:
      (+q, h2) = h1
      %Equal.sym(B.Moved, r, B.Moved{En.stock(o, S.k_n(x), u, S.k_turn(x), S.count_of(N.next(b)), True{}), S.work(b, zs, done, todo, sold)}, q) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, _))
      Inl{(u, (back(b, zs, done, todo, sold, i, x, o, oo, S.k_n(x), u), Inr{why_full(t, ps, b, zs, i, o, to, dir, rope, S.k_n(x), fits, co, h2)}))}
    case Inr{h1}:
      (+m, h2) = h1
      (+v, h3) = h2
      (+e, h4) = h3
      (+q, l) = h4
      %Equal.sym(B.Moved, r, B.Moved{En.stock(o, m, u, S.k_turn(x), S.count_of(N.next(b)), True{}), v}, q) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, _))
      sent(b, zs, done, todo, sold, i, x, o, rope, oo, go, u, m, e, v, sinks(t, ps, tk, b, zs, done, todo, sold, o, rope, v,
        L.strikes(t, ps, tk, b, zs, done, todo, sold, En.item(o), L.Ends{o}, rope, Pl.door(ps, i, to, dir, o), v, fits, Mo.outs_real(3n, B.part_at(ps, Some{to}), ps, Some{to}, dir, B.linked(i), En.item(o), {==}), al, l)))

def send_law(b: N.Beat, +o: En.Ore, +n: Nat, +take: M.Item, +turn: Nat, +ps: +List<B.Part>, +tk: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +v: Mo.Valves(ps, B.cells_of(w)), +go: M.Yes(N.is_go(b))) ->
    Pl.Sends(o, n, S.count_of(N.next(b)), turn, ps, tk, i, to, dir, w, Pl.links(N.is_go(b), o, n, take, turn, after_go(b), ps, tk, i, to, dir, w)):
  match b:
    case N.Go{}:
      Pl.sends_is(o, n, take, turn, 2n, ps, tk, i, to, dir, w, v)
    case N.Cold{}:
      Empty.absurd(Pl.Sends(o, n, 0n, turn, ps, tk, i, to, dir, w, Pl.links(False{}, o, n, take, turn, 0n, ps, tk, i, to, dir, w)), A.false_true(go))
    case N.Rest{}:
      Empty.absurd(Pl.Sends(o, n, 1n, turn, ps, tk, i, to, dir, w, Pl.links(False{}, o, n, take, turn, 1n, ps, tk, i, to, dir, w)), A.false_true(go))

def beat_or(c: Bool, +t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Vat, +o: En.Ore, +to: Nat, +dir: Game.Rot, +rope: +List<Nat>, +fits: S.Fits(t, S.kinds(zs), ps), +oo: {S.k_ore(x) == o : En.Ore},
  +al: M.Yes(L.allow(S.kinds(zs), En.item(o), L.Ends{o}, rope, Pl.door(ps, i, to, dir, o))), +co: M.Yes(Sh.cover_doors(L.Ends{o}, S.kinds(zs), Pl.door(ps, i, to, dir, o), rope)), +e: {N.is_go(b) == c : Bool}) ->
    LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, Pl.links(N.is_go(b), o, S.k_n(x), S.k_take(x), S.k_turn(x), after_go(b), ps, tk, i, to, dir, S.work(b, zs, done, todo, sold)))):
  match c:
    case False{}:
      %Equal.sym(B.Moved, Pl.links(N.is_go(b), o, S.k_n(x), S.k_take(x), S.k_turn(x), after_go(b), ps, tk, i, to, dir, S.work(b, zs, done, todo, sold)), B.Moved{En.stock(o, S.k_n(x), S.k_take(x), S.k_turn(x), S.count_of(N.next(b)), True{}), S.work(b, zs, done, todo, sold)},
        link_waits(o, b, S.k_n(x), S.k_take(x), S.k_turn(x), ps, tk, i, to, dir, S.work(b, zs, done, todo, sold), e)) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, _))
      Inl{(S.k_take(x), (back(b, zs, done, todo, sold, i, x, o, oo, S.k_n(x), S.k_take(x)), Inl{e}))}
    case True{}:
      sends_go(t, ps, tk, b, zs, done, todo, sold, i, x, o, to, dir, rope, fits, oo, e, al, co, Pl.links(N.is_go(b), o, S.k_n(x), S.k_take(x), S.k_turn(x), after_go(b), ps, tk, i, to, dir, S.work(b, zs, done, todo, sold)),
        send_law(b, o, S.k_n(x), S.k_take(x), S.k_turn(x), ps, tk, i, to, dir, S.work(b, zs, done, todo, sold), S.valves_at(t, b, zs, ps, fits), e))

def fresh_cell(+b: N.Beat, x: S.Vat, +un: {S.k_seen(x) == False{} : Bool}) -> {En.stock(S.k_ore(x), S.k_n(x), S.k_take(x), S.k_turn(x), S.count_of(b), S.had_of(b)) == S.cell(b, S.OnLink{x}) : B.Cell}:
  match x:
    case S.Vat{+ore, +n, +tk, +tn, +seen}:
      %Equal.sym(Bool, seen, False{}, un) : {En.stock(ore, n, tk, tn, S.count_of(b), S.had_of(b)) == S.link_at(S.now_of(_, b), S.Vat{ore, n, tk, tn, seen}) : B.Cell}
      {==}

law link_goes:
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
  for +to: Nat
  for +dir: Game.Rot
  for +rope: +List<Nat>
  for +fits: S.Fits(t, S.kinds(zs), ps)
  for +g: {S.get(zs, i) == Some{S.OnLink{x}} : Maybe<&2, S.Spot>}
  for +oo: {S.k_ore(x) == o : En.Ore}
  for +un: {S.k_seen(x) == False{} : Bool}
  for +wm: {B.warm_of(tk) == warm_in(b) : Bool}
  for +q: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}
  for +ft: S.Fit(t, S.ALink{o}, p)
  for +pl: LinkPlan(ps, S.kinds(zs), i, o, p, to, dir, rope)
  LinkStep(b, zs, done, todo, sold, i, x, o, rope, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)))

def link_goes(t, ps, tk, b, zs, done, todo, sold, i, x, o, p, to, dir, rope, fits, g, oo, un, wm, q, ft, pl):
  (+wy, (+al, co)) = pl
  +w = {S.work(b, zs, done, todo, sold) : B.Work}
  %Equal.sym(B.Work, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)), B.settle(i, B.update(Some{p}, S.cell(b, S.OnLink{x}), ps, tk, i, w)), Fl.next_is(ps, tk, b, zs, done, i, todo, sold, S.OnLink{x}, p, g, q)) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, _)
  %Equal.sym(B.Part, p, S.link_part(S.way_of(p), S.open_of(p), S.near_of(p)), ft) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.update(Some{_}, S.cell(b, S.OnLink{x}), ps, tk, i, w)))
  %Equal.sym(B.Way, S.way_of(p), B.Way{to, dir}, wy) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.update(Some{S.link_part(_, S.open_of(p), S.near_of(p))}, S.cell(b, S.OnLink{x}), ps, tk, i, w)))
  %fresh_cell(b, x, un) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.update(Some{S.link_part(B.Way{to, dir}, S.open_of(p), S.near_of(p))}, _, ps, tk, i, w)))
  %Equal.sym(En.Ore, S.k_ore(x), o, oo) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, B.update(Some{S.link_part(B.Way{to, dir}, S.open_of(p), S.near_of(p))}, En.stock(_, S.k_n(x), S.k_take(x), S.k_turn(x), S.count_of(b), S.had_of(b)), ps, tk, i, w)))
  %link_update(o, b, tk, S.k_n(x), S.k_take(x), S.k_turn(x), to, dir, S.open_of(p), S.near_of(p), ps, i, w, wm) : LinkStep(b, zs, done, todo, sold, i, x, o, rope, B.settle(i, _))
  beat_or(N.is_go(b), t, ps, tk, b, zs, done, todo, sold, i, x, o, to, dir, rope, fits, oo, al, co, {==})
