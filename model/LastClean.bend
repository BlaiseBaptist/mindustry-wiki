import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as X14
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as X4
import ./LastCheck.bend as V
import ./LastEnds.bend as X22
import ./LastFire.bend as X17
import ./LastGive.bend as X9
import ./LastHop.bend as X13
import ./LastPlace.bend as G
import ./LastPlaced.bend as X24
import ./LastPorts.bend as X23
import ./LastRim.bend as X20
import ./LastSeat.bend as X5
import ./LastShape.bend as X25
import ./LastStand.bend as X10
import ./LastStep.bend as X11
import ./LastStride.bend as X19
import ./LastStrip.bend as X21
import ./LastTake.bend as X15
import ./LastView.bend as X8
import ./LastWalk.bend as X18
import ./LastWorks.bend as X26
import ./Machine.bend as M
import ./PortFacts.bend as X28
import ./Ports.bend as X16
import ./Rate.bend as X27
import ./SharedSize.bend as X29
import ./LastOpened.bend as O
import ./LastSort.bend as L

# Printed by explore/rest/clean/derive.py from the files of claude/bend2-columns 9c906525: how coal and sand walk on the strip, with one
# thing more than there. In the step into a smelter, an end hands nothing to the side its link comes from (LastSort.bar).

# ---- From LastCarry.bend ----

def Srv(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop) -> Type:
  &xs:+List<K.Stop> -> L.Way(xs, a, i, f, vs)

def Carry(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop) -> Type:
  match i:
    case K.Coal{}:
      Srv(K.Coal{}, f, vs, a) -> Srv(K.Coal{}, f, vs, b)
    case K.Sand{}:
      Srv(K.Sand{}, f, vs, a) -> Srv(K.Sand{}, f, vs, b)
    case K.Sil{}:
      Srv(K.Sil{}, f, vs, b) -> Srv(K.Sil{}, f, vs, a)

def longer(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, n: V.Next(i, f, vs, a, b), l: L.Clean(i, f, vs, a, b), s: Srv(i, f, vs, b)) -> Srv(i, f, vs, a):
  (+xs, w) = s
  (b <> xs, ((n, l), w))

def stay(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop) -> Carry(i, f, vs, a, a):
  match i:
    case K.Coal{}:
      s => s
    case K.Sand{}:
      s => s
    case K.Sil{}:
      s => s

def and_on(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, +c: K.Stop, x: Carry(i, f, vs, a, b), y: Carry(i, f, vs, b, c)) -> Carry(i, f, vs, a, c):
  match i:
    case K.Coal{}:
      s => y(x(s))
    case K.Sand{}:
      s => y(x(s))
    case K.Sil{}:
      s => x(y(s))

def hop(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat, h: V.Hop(f, vs, i, j, d, n, k, e, m)) -> Carry(i, f, vs, K.At{j, d, n}, K.At{k, e, m}):
  match i:
    case K.Coal{}:
      s => longer(K.Coal{}, f, vs, K.At{k, e, m}, K.At{j, d, n}, h, Unit{}, s)
    case K.Sand{}:
      s => longer(K.Sand{}, f, vs, K.At{k, e, m}, K.At{j, d, n}, h, Unit{}, s)
    case K.Sil{}:
      s => longer(K.Sil{}, f, vs, K.At{j, d, n}, K.At{k, e, m}, h, Unit{}, s)

def near(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat, +x: Game.Rot, +p: K.K, +q: K.K, +s: {K.side(f, j, x) == K.By{k} : K.Side}, +t: {K.side(f, k, K.back(x)) == K.By{j} : K.Side},
    +ip: X4.Is(vs, j, p), +iq: X4.Is(vs, k, q), +g: M.Yes(K.ask(K.Give{i, d, n, x}, p)), +h: M.Yes(K.ask(K.Take{x, n, e, m}, q))) -> Carry(i, f, vs, K.At{j, d, n}, K.At{k, e, m}):
  +b = {Equal.sym(Game.Rot, K.back(K.back(x)), x, X4.back_back(x)) : {x == K.back(K.back(x)) : Game.Rot}}
  hop(i, f, vs, j, d, n, k, e, m, Inl{(K.back(x), (t, ((%b : {K.side(f, j, _) == K.By{k} : K.Side}
    s), ((%b : M.Yes(V.tile(vs, j, K.Give{i, d, n, _}))
      X4.asks(vs, j, p, K.Give{i, d, n, x}, ip, g)), (%b : M.Yes(V.tile(vs, k, K.Take{_, n, e, m}))
        X4.asks(vs, k, q, K.Take{x, n, e, m}, iq, h))))))})

def slide(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +e: Game.Rot, +x: Game.Rot, +p: K.K, +s: {K.side(f, j, x) == K.By{k} : K.Side}, +t: {K.side(f, k, K.back(x)) == K.By{j} : K.Side}, +ip: X4.Is(vs, j, p), +ht: M.Yes(K.ask(K.Trays{}, p))) ->
    Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, e, 0n}):
  +b = {Equal.sym(Game.Rot, K.back(K.back(x)), x, X4.back_back(x)) : {x == K.back(K.back(x)) : Game.Rot}}
  hop(i, f, vs, j, Game.East{}, 0n, k, e, 0n, Inr{Inl{(K.back(x), (t, ((%b : {K.side(f, j, _) == K.By{k} : K.Side}
    s), ({==}, ({==}, X4.asks(vs, j, p, K.Trays{}, ip, ht))))))}})

def jump(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +d: Game.Rot, +q: K.K, +ip: X4.Is(vs, j, K.Link{k, d}), +iq: X4.Is(vs, k, q), +h: M.Yes(K.ask(K.Spans{}, q))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  hop(i, f, vs, j, Game.East{}, 0n, k, Game.East{}, 0n, Inr{Inr{({==}, ({==}, (X4.asks(vs, j, K.Link{k, d}, K.To{k}, ip, X5.num_same(k)), X4.asks(vs, k, q, K.Spans{}, iq, h))))}})

def two(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +x: Game.Rot, +ip: X4.Is(vs, j, K.Hub{}), +iq: X4.Is(vs, k, K.Hub{}), +h: G.Yes(G.mutual(f, x, j, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  +a = {G.is_side(K.side(f, j, x), K.By{k}) : Bool}
  +b = {G.is_side(K.side(f, k, K.back(x)), K.By{j}) : Bool}
  near(i, f, vs, j, Game.East{}, 0n, k, Game.East{}, 0n, x, K.Hub{}, K.Hub{}, X5.side_true(K.side(f, j, x), K.By{k}, X5.both_l(a, b, h)), X5.side_true(K.side(f, k, K.back(x)), K.By{j}, X5.both_r(a, b, h)), ip, iq, {==}, {==})

def two_near(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +ip: X4.Is(vs, j, K.Hub{}), +iq: X4.Is(vs, k, K.Hub{}), +h: G.Yes(G.near_two(f, j, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  X5.either(G.mutual(f, Game.East{}, j, k) || G.mutual(f, Game.North{}, j, k), G.mutual(f, Game.West{}, j, k) || G.mutual(f, Game.South{}, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), h,
    +a => X5.either(G.mutual(f, Game.East{}, j, k), G.mutual(f, Game.North{}, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), a, +b => two(i, f, vs, j, k, Game.East{}, ip, iq, b), +b => two(i, f, vs, j, k, Game.North{}, ip, iq, b)),
    +a => X5.either(G.mutual(f, Game.West{}, j, k), G.mutual(f, Game.South{}, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), a, +b => two(i, f, vs, j, k, Game.West{}, ip, iq, b), +b => two(i, f, vs, j, k, Game.South{}, ip, iq, b)))

def two_over(ms: +List<Nat>, +i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +k: Nat, +ip: X4.Is(vs, j, K.Hub{}), +iq: X4.Is(vs, k, K.Hub{}), +a: X4.Are(ms, vs, K.Hub{}), +h: G.Yes(G.over_two(ms, f, j, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  match ms:
    case Nil{}:
      X5.false_yes(Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), h)
    case Con{+m, +r}:
      +im = {X5.fst(X4.Is(vs, m, K.Hub{}), X4.Are(r, vs, K.Hub{}), a) : X4.Is(vs, m, K.Hub{})}
      X5.either(G.near_two(f, j, m) && G.near_two(f, m, k), G.over_two(r, f, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), h,
        +b => and_on(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{m, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}, two_near(i, f, vs, j, m, ip, im, X5.both_l(G.near_two(f, j, m), G.near_two(f, m, k), b)), two_near(i, f, vs, m, k, im, iq, X5.both_r(G.near_two(f, j, m), G.near_two(f, m, k), b))),
        +b => two_over(r, i, f, vs, j, k, ip, iq, X5.snd(X4.Is(vs, m, K.Hub{}), X4.Are(r, vs, K.Hub{}), a), b))

def hubs(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +a: X4.Are(js, vs, K.Hub{}), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k))) -> Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}):
  +ip = {X4.are_at(js, vs, K.Hub{}, j, a, mj) : X4.Is(vs, j, K.Hub{})}
  +iq = {X4.are_at(js, vs, K.Hub{}, k, a, mk) : X4.Is(vs, k, K.Hub{})}
  X5.either(Nat.is_eq(j, k), G.near_two(f, j, k) || G.over_two(js, f, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), X4.path_to(js, js, f, j, k, X4.path_from(js, js, f, j, h, mj), mk),
    +e => (%X5.num_true(j, k, e) : Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{_, Game.East{}, 0n})
      stay(i, f, vs, K.At{j, Game.East{}, 0n})),
    +e => X5.either(G.near_two(f, j, k), G.over_two(js, f, j, k), Carry(i, f, vs, K.At{j, Game.East{}, 0n}, K.At{k, Game.East{}, 0n}), e, +b => two_near(i, f, vs, j, k, ip, iq, b), +b => two_over(js, i, f, vs, j, k, ip, iq, a, b)))

# ---- From LastStand.bend ----

def within_big(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +d: Game.Rot, +n: Nat, +q: K.K, +a: X4.Are(js, vs, q), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k)),
    +hub: {q == K.Hub{} : K.K}, +e: {d == Game.East{} : Game.Rot}, +z: {0n == n : Nat}) -> Carry(i, f, vs, K.At{j, d, n}, K.At{k, d, n}):
  %z : Carry(i, f, vs, K.At{j, d, _}, K.At{k, d, _})
  %Equal.sym(Game.Rot, d, Game.East{}, e) : Carry(i, f, vs, K.At{j, _, 0n}, K.At{k, _, 0n})
  hubs(i, f, vs, js, j, k, (%hub : X4.Are(js, vs, _)
    a), h, mj, mk)

def within_large(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +d: Game.Rot, +n: Nat, +q: K.K, +a: X4.Are(js, vs, q), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k)),
    l: M.Both({q == K.Hub{} : K.K}, M.Both({d == Game.East{} : Game.Rot}, {0n == n : Nat}))) -> Carry(i, f, vs, K.At{j, d, n}, K.At{k, d, n}):
  (hub, r) = l
  (e, z) = r
  within_big(i, f, vs, js, j, k, d, n, q, a, h, mj, mk, hub, e, z)

def within(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +p: G.Seat, +j: Nat, +k: Nat, +t: B.Tile, +at: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +d: Game.Rot, +n: Nat,
    +one: G.Yes(X10.all_num(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)), +has: X10.SeatHas(p, g, f), +a: X4.Are(G.js_of(p), vs, X8.kind(t, at, g, lx, ly, ts, m)), +no: {X8.is_oven(B.block_of(t)) == False{} : Bool}, +z: {B.size(B.block_of(t)) == G.size_of(p) : Nat},
    +po: M.Yes(X9.poised(B.block_of(t), d, n)), +mj: G.Yes(G.has_no(G.js_of(p), j)), +mk: G.Yes(G.has_no(G.js_of(p), k))) ->
    Carry(i, f, vs, K.At{j, X8.dir_if(X8.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}, K.At{k, X8.dir_if(X8.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}):
  +dd = {X8.dir_if(X8.steers(B.block_of(t)), G.tn(G.turn_of(g), d)) : Game.Rot}
  +c = {G.number_of(G.cells_of(g), G.at_of(p)) : Nat}
  X5.either(X10.all_num(G.js_of(p), c), Nat.is_eq(G.size_of(p), 2n), Carry(i, f, vs, K.At{j, dd, n}, K.At{k, dd, n}), one,
    +e => (%X10.all_num_at(G.js_of(p), c, j, e, mj) : Carry(i, f, vs, K.At{_, dd, n}, K.At{k, dd, n})
      (%X10.all_num_at(G.js_of(p), c, k, e, mk) : Carry(i, f, vs, K.At{c, dd, n}, K.At{_, dd, n})
        stay(i, f, vs, K.At{c, dd, n}))),
    +e => within_large(i, f, vs, G.js_of(p), j, k, dd, n, X8.kind(t, at, g, lx, ly, ts, m), a, X10.paths_of(p, g, f, has), mj, mk, X10.large(t, at, g, lx, ly, ts, m, d, n, no, (%Equal.sym(Nat, B.size(B.block_of(t)), G.size_of(p), z) : M.Yes(Nat.is_eq(_, 2n))
      e), po)))

# ---- From LastStep.bend ----

def carry(+v: X11.Env, +i: K.Item, +a: K.Stop, +b: K.Stop) -> Type:
  Carry(i, X11.foot(v), X11.view(v), a, b)

def to_tile(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +d: Game.Rot, +n: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j))) ->
    carry(v, i, X11.at(v, t, d, n), K.At{j, X11.dir(v, t, d), n}):
  within(i, X11.foot(v), X11.view(v), p, X10.num_of(t, X11.frame(v), X11.left(v), X11.low(v)), j, t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), d, n, X10.ones_at(G.seats_of(X11.frame(v)), p, G.cells_of(X11.frame(v)), X11.s_in(v, k, t, s, p, h), X11.ones_of(v, fa)),
    X11.has_of(v, fa, k, t, s, p, h), X11.are_of(v, fa, k, t, s, p, h), X11.s_no(v, k, t, s, p, h), X11.s_size(v, k, t, s, p, h), po, X11.num_js(v, fa, k, t, s, p, h), mj)

def of_tile(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +d: Game.Rot, +n: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +j: Nat, +mj: G.Yes(G.has_no(G.js_of(p), j))) ->
    carry(v, i, K.At{j, X11.dir(v, t, d), n}, X11.at(v, t, d, n)):
  within(i, X11.foot(v), X11.view(v), p, j, X10.num_of(t, X11.frame(v), X11.left(v), X11.low(v)), t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), d, n, X10.ones_at(G.seats_of(X11.frame(v)), p, G.cells_of(X11.frame(v)), X11.s_in(v, k, t, s, p, h), X11.ones_of(v, fa)),
    X11.has_of(v, fa, k, t, s, p, h), X11.are_of(v, fa, k, t, s, p, h), X11.s_no(v, k, t, s, p, h), X11.s_size(v, k, t, s, p, h), po, mj, X11.num_js(v, fa, k, t, s, p, h))

def side_met(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X11.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +o: Game.Rot,
    +po: M.Yes(X9.poised(B.block_of(t), d, n)), +pu: M.Yes(X9.poised(B.block_of(u), e, m)), +g: M.Yes(K.ask(K.Give{i, X11.dir(v, t, d), n, G.tn(G.turn_of(X11.frame(v)), o)}, X11.kind(v, t, k))), +w: M.Yes(K.ask(K.Take{G.tn(G.turn_of(X11.frame(v)), o), n, X11.dir(v, u, e), m}, X11.kind(v, u, l))),
    x: X5.Met(G.js_of(p), G.js_of(q), X11.foot(v), G.tn(G.turn_of(X11.frame(v)), o))) -> carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)):
  (+j, (+c, (+mj, (+mc, (+a, b0))))) = x
  +b = {b0 : {K.side(X11.foot(v), c, K.back(G.tn(G.turn_of(X11.frame(v)), o))) == K.By{j} : K.Side}}
  and_on(i, X11.foot(v), X11.view(v), X11.at(v, t, d, n), K.At{j, X11.dir(v, t, d), n}, X11.at(v, u, e, m), to_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj),
    and_on(i, X11.foot(v), X11.view(v), K.At{j, X11.dir(v, t, d), n}, K.At{c, X11.dir(v, u, e), m}, X11.at(v, u, e, m),
      near(i, X11.foot(v), X11.view(v), j, X11.dir(v, t, d), n, c, X11.dir(v, u, e), m, G.tn(G.turn_of(X11.frame(v)), o), X11.kind(v, t, k), X11.kind(v, u, l), a, b, X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), j, X11.are_of(v, fa, k, t, s, p, h), mj),
        X4.are_at(G.js_of(q), X11.view(v), X11.kind(v, u, l), c, X11.are_of(v, fa, l, u, z, q, hq), mc), g, w),
      of_tile(v, fa, i, l, u, z, q, hq, e, m, pu, c, mc)))

# ---- From LastHop.bend ----

def stack_met(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X11.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +o: Game.Rot, +pu: M.Yes(X9.poised(B.block_of(u), e, m)), +sb: M.Yes(B.stack_block(B.block_of(t))), +c: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +po: M.Yes(X9.poised(B.block_of(t), d, n)), +z0: {0n == m : Nat},
    x: X5.Met(G.js_of(p), G.js_of(q), X11.foot(v), G.tn(G.turn_of(X11.frame(v)), o))) -> carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)):
  (+j, (+b, (+mj, (+mb, (+a, a2))))) = x
  +y = {a2 : {K.side(X11.foot(v), b, K.back(G.tn(G.turn_of(X11.frame(v)), o))) == K.By{j} : K.Side}}
  +rs = {X13.tray_rests(t, d, n, G.tn(G.turn_of(X11.frame(v)), d), sb, po) : X13.Rests(X11.dir(v, t, d), d, n)}
  and_on(i, X11.foot(v), X11.view(v), X11.at(v, t, d, n), K.At{j, X11.dir(v, t, d), n}, X11.at(v, u, e, m), to_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj),
    and_on(i, X11.foot(v), X11.view(v), K.At{j, X11.dir(v, t, d), n}, K.At{b, X11.dir(v, u, e), m}, X11.at(v, u, e, m),
      (%z0 : carry(v, i, K.At{j, X11.dir(v, t, d), n}, K.At{b, X11.dir(v, u, e), _})
        (%X13.rests_n(X11.dir(v, t, d), d, n, rs) : carry(v, i, K.At{j, X11.dir(v, t, d), _}, K.At{b, X11.dir(v, u, e), 0n})
          (%Equal.sym(Game.Rot, X11.dir(v, t, d), Game.East{}, X13.rests_d(X11.dir(v, t, d), d, n, rs)) : carry(v, i, K.At{j, _, 0n}, K.At{b, X11.dir(v, u, e), 0n})
            slide(i, X11.foot(v), X11.view(v), j, b, X11.dir(v, u, e), G.tn(G.turn_of(X11.frame(v)), o), X11.kind(v, t, k), a, y, X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), j, X11.are_of(v, fa, k, t, s, p, h), mj),
              X13.tray_kind(t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), sb))))),
      of_tile(v, fa, i, l, u, z, q, hq, e, m, pu, b, mb)))

def by_side(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X11.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +belt: Bool, +mm: Maybe<&2, Game.Rot>, +em: {B.touching(t, u) == mm : Maybe<&2, Game.Rot>}, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, X8.item_of(i))),
    +x: M.Yes(X14.by_side(mm, t, u, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}))) -> carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)):
  match mm:
    case None{}:
      X5.false_yes(carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)), x)
    case Some{+o}:
      +it = {X8.item_of(i) : M.Item}
      +aa = {C.same_stop(C.arrive(B.block_of(u), l, o, n), C.Stop{l, e, m}) : Bool}
      +ss = {C.shallow(C.Stop{l, e, m}) : Bool}
      +gg = {C.gives(t, X11.site(v), k, d, o, it) : Bool}
      +tt = {X14.takes(u, X11.site(v), o, B.is_belt(B.block_of(t)), it) : Bool}
      +dd = {C.draws(B.block_of(t), u, it) : Bool}
      +xa = {M.left(aa && ss, (gg && tt) || dd, x) : M.Yes(aa && ss)}
      +ya = {M.left(aa, ss, xa) : M.Yes(aa)}
      +ys = {M.right(aa, ss, xa) : M.Yes(Nat.is_le(m, 2n))}
      +pu = {X11.lands(B.block_of(u), l, o, n, l, e, m, ya, ys) : M.Yes(X9.poised(B.block_of(u), e, m))}
      C.or_do(gg && tt, dd, carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)), M.right(aa && ss, (gg && tt) || dd, x),
        +y => side_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, o, po, pu, X9.gives_ok(t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), i, d, n, o, X11.s_no(v, k, t, s, p, h), c, po, M.left(gg, tt, y)),
          X15.takes_ok(u, l, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), i, o, n, B.is_belt(B.block_of(t)), l, l, e, m, X11.s_no(v, l, u, z, q, hq), X11.s_nv(v, l, u, z, q, hq), cu, ys, ya, M.right(gg, tt, y)),
          X11.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em)),
        +y => stack_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, o, pu, X13.drawn_tray(B.block_of(t), u, it, X11.s_no(v, k, t, s, p, h), y), c, po, X13.drawn_zero(B.block_of(t), u, l, o, n, e, m, it, y, ya), X11.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em)))

def by_stack(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X11.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +pu: M.Yes(X9.poised(B.block_of(u), e, m)),
    +x: M.Yes(C.by_stack(t, X11.site(v), l, C.Stop{l, e, m}))) -> carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)):
  +sb = {B.stack_block(B.block_of(t)) : Bool}
  +pl = {B.is_place(C.ahead_of(X11.site(v), t), l) : Bool}
  +sa = {C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, e, m}) : Bool}
  +y = {M.left(sb && pl, sa, x) : M.Yes(sb && pl)}
  stack_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, B.rot_of(t), pu, M.left(sb, pl, y), c, po, X13.body_zero(l, e, m, M.right(sb && pl, sa, x)),
    X11.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, B.rot_of(t), X13.side_some(B.touching(t, u), B.rot_of(t), C.stack_touch(C.ahead_of(X11.site(v), t), t, u, X11.site(v), l, X11.s_at(v, l, u, z, q, hq), C.near_side(X11.site(v), t, B.rot_of(t)), M.right(sb, pl, y)))))

def linked(m: Maybe<&2, B.Way>, +v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X11.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +c: Nat, +e: Game.Rot, +r: Nat,
    +po: M.Yes(X9.poised(B.block_of(t), d, n)), +em: {B.link_way(X11.site(v), t) == m : Maybe<&2, B.Way>}, +x: M.Yes(C.by_link(m, C.Stop{c, e, r})), +su: M.Yes(C.is_span(B.block_of(u))), +go: {X13.goal_no(v, c) == X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)) : Nat}) ->
    carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}):
  match m:
    case None{}:
      X5.false_yes(carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}), x)
    case Some{B.Way{+k0, +dd}}:
      +w0 = {B.Way{k0, dd} : B.Way}
      +to = {X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)) : Nat}
      +fr = {X10.num_of(t, X11.frame(v), X11.left(v), X11.low(v)) : Nat}
      +kc = {C.nat_true(k0, c, M.left(Nat.is_eq(k0, c), X16.same_rot(Game.East{}, e) && Nat.is_eq(0n, r), x)) : {k0 == c : Nat}}
      +st = {C.link_owner(t, X11.site(v), C.Stop{c, e, r}, (%Equal.sym(Maybe<&2, B.Way>, B.link_way(X11.site(v), t), Some{w0}, em) : M.Yes(C.by_link(_, C.Stop{c, e, r}))
        x)) : M.Yes(C.is_span(B.block_of(t)))}
      +rs = {X13.span_rests(t, d, n, G.tn(G.turn_of(X11.frame(v)), d), st, po) : X13.Rests(X11.dir(v, t, d), d, n)}
      +kt = {(%Equal.sym(K.K, X11.kind(v, t, k), X8.link_kind(B.link_way(X11.site(v), t), X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v)), X13.span_link(t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), st)) : {_ == K.Link{to, G.tn(G.turn_of(X11.frame(v)), dd)} : K.K}
        (%Equal.sym(Maybe<&2, B.Way>, B.link_way(X11.site(v), t), Some{w0}, em) : {X8.link_kind(_, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v)) == K.Link{to, G.tn(G.turn_of(X11.frame(v)), dd)} : K.K}
          (%go : {K.Link{X13.goal_no(v, k0), G.tn(G.turn_of(X11.frame(v)), dd)} == K.Link{_, G.tn(G.turn_of(X11.frame(v)), dd)} : K.K}
            (%kc : {K.Link{X13.goal_no(v, k0), G.tn(G.turn_of(X11.frame(v)), dd)} == K.Link{X13.goal_no(v, _), G.tn(G.turn_of(X11.frame(v)), dd)} : K.K}
              {==})))) : {X11.kind(v, t, k) == K.Link{to, G.tn(G.turn_of(X11.frame(v)), dd)} : K.K}}
      (%X13.rests_n(X11.dir(v, t, d), d, n, rs) : carry(v, i, K.At{fr, X11.dir(v, t, d), _}, K.At{to, Game.East{}, 0n})
        (%Equal.sym(Game.Rot, X11.dir(v, t, d), Game.East{}, X13.rests_d(X11.dir(v, t, d), d, n, rs)) : carry(v, i, K.At{fr, _, 0n}, K.At{to, Game.East{}, 0n})
          jump(i, X11.foot(v), X11.view(v), fr, to, G.tn(G.turn_of(X11.frame(v)), dd), X11.kind(v, u, l), (%kt : X4.Is(X11.view(v), fr, _)
            X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), fr, X11.are_of(v, fa, k, t, s, p, h), X11.num_js(v, fa, k, t, s, p, h))),
            X4.are_at(G.js_of(q), X11.view(v), X11.kind(v, u, l), to, X11.are_of(v, fa, l, u, z, q, hq), X11.num_js(v, fa, l, u, z, q, hq)), X13.spans(u, l, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), su))))

def by_link(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X11.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +pu: M.Yes(X9.poised(B.block_of(u), e, m)), +su: M.Yes(C.is_span(B.block_of(u))),
    +x: M.Yes(C.by_link(B.link_way(X11.site(v), t), C.Stop{l, e, m}))) -> carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)):
  +rs = {X13.span_rests(u, e, m, G.tn(G.turn_of(X11.frame(v)), e), su, pu) : X13.Rests(X11.dir(v, u, e), e, m)}
  (%X13.rests_n(X11.dir(v, u, e), e, m, rs) : carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), X11.dir(v, u, e), _})
    (%Equal.sym(Game.Rot, X11.dir(v, u, e), Game.East{}, X13.rests_d(X11.dir(v, u, e), e, m, rs)) : carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), _, 0n})
      linked(B.link_way(X11.site(v), t), v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, l, e, m, po, {==}, x, su, X13.goal_own(v, l, u, z, q, hq))))

def hop_own(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X11.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, X8.item_of(i))),
    +x: M.Yes(X14.hopped(t, u, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}))) -> carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)):
  +ts = {X11.site(v) : +List<B.Tile>}
  +pu = {X13.hop_poised(t, u, ts, X8.item_of(i), k, d, n, l, e, m, x) : M.Yes(X9.poised(B.block_of(u), e, m))}
  +a = {X14.by_side(B.touching(t, u), t, u, ts, X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}) : Bool}
  +b = {C.by_link(B.link_way(ts, t), C.Stop{l, e, m}) : Bool}
  +w = {C.by_stack(t, ts, l, C.Stop{l, e, m}) : Bool}
  C.or_do(a, b || w, carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)), x,
    +y => by_side(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, True{}, B.touching(t, u), {==}, po, c, cu, y),
    +y => C.or_do(b, w, carry(v, i, X11.at(v, t, d, n), X11.at(v, u, e, m)), y,
      +g => by_link(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, po, pu, X13.aim_span(B.link_way(ts, t), t, u, ts, l, e, m, X11.s_at(v, l, u, z, q, hq), {==}, g), g),
      +g => by_stack(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, po, c, pu, g)))

# ---- From LastFire.bend ----

def drop(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +j: Nat, +d: Game.Rot, +n: Nat, +q: Nat, +rw: M.Yes(K.raw(i)), h: V.Drop(f, vs, i, j, d, n, q), l: L.Open(i, f, vs, K.Oven{q}, K.At{j, d, n})) -> Carry(i, f, vs, K.At{j, d, n}, K.Oven{q}):
  match i:
    case K.Coal{}:
      s => longer(K.Coal{}, f, vs, K.Oven{q}, K.At{j, d, n}, h, l, s)
    case K.Sand{}:
      s => longer(K.Sand{}, f, vs, K.Oven{q}, K.At{j, d, n}, h, l, s)
    case K.Sil{}:
      X5.false_yes(Carry(K.Sil{}, f, vs, K.At{j, d, n}, K.Oven{q}), rw)

def into(+v: X11.Env, +fa: X11.Facts(v), +w0: Nat, +h0: Nat, +gr: O.Grounds(v, w0, h0), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +rw: M.Yes(K.raw(i)), +o: Game.Rot, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +it: M.Item, +cl: M.Yes(C.gives(t, X11.site(v), k, d, o, it) || B.stack_block(B.block_of(t))), +g: M.Yes(K.ask(K.Give{i, X11.dir(v, t, d), n, G.tn(G.turn_of(X11.frame(v)), o)}, X11.kind(v, t, k))),
    x: X5.Fired(G.js_of(p), X11.foot(v), G.tn(G.turn_of(X11.frame(v)), o), q)) -> carry(v, i, X11.at(v, t, d, n), K.Oven{q}):
  (+j, (+mj, y)) = x
  +y1 = {y : {K.side(X11.foot(v), j, G.tn(G.turn_of(X11.frame(v)), o)) == K.Fire{q} : K.Side}}
  and_on(i, X11.foot(v), X11.view(v), X11.at(v, t, d, n), K.At{j, X11.dir(v, t, d), n}, K.Oven{q}, to_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj),
    drop(i, X11.foot(v), X11.view(v), j, X11.dir(v, t, d), n, q, rw, (G.tn(G.turn_of(X11.frame(v)), o), (y1, X4.asks(X11.view(v), j, X11.kind(v, t, k), K.Give{i, X11.dir(v, t, d), n, G.tn(G.turn_of(X11.frame(v)), o)}, X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), j, X11.are_of(v, fa, k, t, s, p, h), mj), g))), (G.tn(G.turn_of(X11.frame(v)), o), (y1, (X4.asks(X11.view(v), j, X11.kind(v, t, k), K.Give{i, X11.dir(v, t, d), n, G.tn(G.turn_of(X11.frame(v)), o)}, X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), j, X11.are_of(v, fa, k, t, s, p, h), mj), g), O.opened(v, w0, h0, O.the_ground(v, w0, h0, gr), O.the_places(v, w0, h0, gr), k, t, s, p, h, d, o, it, cl, j, mj))))))

def into_side(+v: X11.Env, +fa: X11.Facts(v), +w0: Nat, +h0: Nat, +gr: O.Grounds(v, w0, h0), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +rw: M.Yes(K.raw(i)), +po: M.Yes(X9.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +mm: Maybe<&2, Game.Rot>, +em: {B.touching(t, u) == mm : Maybe<&2, Game.Rot>},
    +x: M.Yes(X14.by_side(mm, t, u, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}))) -> carry(v, i, X11.at(v, t, d, n), K.Oven{q}):
  match mm:
    case None{}:
      X5.false_yes(carry(v, i, X11.at(v, t, d, n), K.Oven{q}), x)
    case Some{+o}:
      +it = {X8.item_of(i) : M.Item}
      +aa = {C.same_stop(C.arrive(B.block_of(u), l, o, n), C.Stop{l, e, m}) && C.shallow(C.Stop{l, e, m}) : Bool}
      +gg = {C.gives(t, X11.site(v), k, d, o, it) : Bool}
      +tt = {X14.takes(u, X11.site(v), o, B.is_belt(B.block_of(t)), it) : Bool}
      +dd = {C.draws(B.block_of(t), u, it) : Bool}
      C.or_do(gg && tt, dd, carry(v, i, X11.at(v, t, d, n), K.Oven{q}), M.right(aa, (gg && tt) || dd, x),
        +y => into(v, fa, w0, h0, gr, i, k, t, s, p, h, l, u, q, c, hq, d, n, rw, o, po, it, C.or_l(gg, B.stack_block(B.block_of(t)), M.left(gg, tt, y)), X9.gives_ok(t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), i, d, n, o, X11.s_no(v, k, t, s, p, h), ct, po, M.left(gg, tt, y)), X17.fire_met(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)),
        +y => Empty.absurd(carry(v, i, X11.at(v, t, d, n), K.Oven{q}), X17.oven_draws(u, B.block_of(t), it, X17.f_is(v, l, u, q, c, hq), y)))

def into_stack(+v: X11.Env, +fa: X11.Facts(v), +w0: Nat, +h0: Nat, +gr: O.Grounds(v, w0, h0), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +rw: M.Yes(K.raw(i)), +po: M.Yes(X9.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +y: M.Yes(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(X11.site(v), t), l))) -> carry(v, i, X11.at(v, t, d, n), K.Oven{q}):
  +sb = {M.left(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(X11.site(v), t), l), y) : M.Yes(B.stack_block(B.block_of(t)))}
  +a = {X11.dir(v, t, d) : Game.Rot}
  into(v, fa, w0, h0, gr, i, k, t, s, p, h, l, u, q, c, hq, d, n, rw, B.rot_of(t), po, M.Coal{}, C.or_r(C.gives(t, X11.site(v), k, d, B.rot_of(t), M.Coal{}), B.stack_block(B.block_of(t)), sb), X17.tray_gives(i, a, n, G.tn(G.turn_of(X11.frame(v)), B.rot_of(t)), X11.kind(v, t, k), X13.tray_kind(t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), sb), X17.rests_east(a, d, n, X13.tray_rests(t, d, n, G.tn(G.turn_of(X11.frame(v)), d), sb, po))),
    X17.fire_met(v, fa, k, t, s, p, h, l, u, q, c, hq, B.rot_of(t), X13.side_some(B.touching(t, u), B.rot_of(t), C.stack_touch(C.ahead_of(X11.site(v), t), t, u, X11.site(v), l, X17.f_at(v, l, u, q, c, hq), C.near_side(X11.site(v), t, B.rot_of(t)), M.right(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(X11.site(v), t), l), y)))))

def hop_into(+v: X11.Env, +fa: X11.Facts(v), +w0: Nat, +h0: Nat, +gr: O.Grounds(v, w0, h0), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +rw: M.Yes(K.raw(i)), +po: M.Yes(X9.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))),
    +x: M.Yes(X14.hopped(t, u, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}))) -> carry(v, i, X11.at(v, t, d, n), K.Oven{q}):
  +ts = {X11.site(v) : +List<B.Tile>}
  +a = {X14.by_side(B.touching(t, u), t, u, ts, X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}) : Bool}
  +b = {C.by_link(B.link_way(ts, t), C.Stop{l, e, m}) : Bool}
  +w = {C.by_stack(t, ts, l, C.Stop{l, e, m}) : Bool}
  C.or_do(a, b || w, carry(v, i, X11.at(v, t, d, n), K.Oven{q}), x,
    +y => into_side(v, fa, w0, h0, gr, i, k, t, s, p, h, l, u, q, c, hq, d, n, e, m, rw, po, ct, B.touching(t, u), {==}, y),
    +y => C.or_do(b, w, carry(v, i, X11.at(v, t, d, n), K.Oven{q}), y,
      +g => Empty.absurd(carry(v, i, X11.at(v, t, d, n), K.Oven{q}), X17.oven_span(B.block_of(u), X17.f_is(v, l, u, q, c, hq), X13.aim_span(B.link_way(ts, t), t, u, ts, l, e, m, X17.f_at(v, l, u, q, c, hq), {==}, g))),
      +g => into_stack(v, fa, w0, h0, gr, i, k, t, s, p, h, l, u, q, c, hq, d, n, rw, po, ct, M.left(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, e, m}), g))))

def drawn(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat, h: V.Drawn(f, vs, i, q, j, d, n)) -> Carry(i, f, vs, K.Oven{q}, K.At{j, d, n}):
  match i:
    case K.Coal{}:
      s => longer(K.Coal{}, f, vs, K.At{j, d, n}, K.Oven{q}, h, Unit{}, s)
    case K.Sand{}:
      s => longer(K.Sand{}, f, vs, K.At{j, d, n}, K.Oven{q}, h, Unit{}, s)
    case K.Sil{}:
      s => longer(K.Sil{}, f, vs, K.Oven{q}, K.At{j, d, n}, Inl{h}, Unit{}, s)

def taken(+f: +List<K.Sides>, +vs: +List<V.View>, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat, h: V.Taken(f, vs, q, j, d, n)) -> Carry(K.Sil{}, f, vs, K.Oven{q}, K.At{j, d, n}):
  s => longer(K.Sil{}, f, vs, K.Oven{q}, K.At{j, d, n}, Inr{h}, Unit{}, s)

def takes_out(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat, +si: M.Yes(M.same_item(X8.item_of(i), M.Silicon{})), h: V.Taken(f, vs, q, j, d, n)) -> Carry(i, f, vs, K.Oven{q}, K.At{j, d, n}):
  match i:
    case K.Coal{}:
      X5.false_yes(Carry(K.Coal{}, f, vs, K.Oven{q}, K.At{j, d, n}), si)
    case K.Sand{}:
      X5.false_yes(Carry(K.Sand{}, f, vs, K.Oven{q}, K.At{j, d, n}), si)
    case K.Sil{}:
      taken(f, vs, q, j, d, n, h)

def out_given(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +o: Game.Rot, +si: M.Yes(M.same_item(X8.item_of(i), M.Silicon{})), +po: M.Yes(X9.poised(B.block_of(t), d, n)), +w: M.Yes(K.ask(K.Take{G.tn(G.turn_of(X11.frame(v)), o), 0n, X11.dir(v, t, d), n}, X11.kind(v, t, k))),
    x: X5.Fired(G.js_of(p), X11.foot(v), K.back(G.tn(G.turn_of(X11.frame(v)), o)), q)) -> carry(v, i, K.Oven{q}, X11.at(v, t, d, n)):
  (+j, (+mj, y)) = x
  +a = {G.tn(G.turn_of(X11.frame(v)), o) : Game.Rot}
  +e = {Equal.sym(Game.Rot, K.back(K.back(a)), a, X4.back_back(a)) : {a == K.back(K.back(a)) : Game.Rot}}
  and_on(i, X11.foot(v), X11.view(v), K.Oven{q}, K.At{j, X11.dir(v, t, d), n}, X11.at(v, t, d, n),
    takes_out(i, X11.foot(v), X11.view(v), q, j, X11.dir(v, t, d), n, si, (K.back(a), (y, (%e : M.Yes(V.tile(X11.view(v), j, K.Take{_, 0n, X11.dir(v, t, d), n}))
      X4.asks(X11.view(v), j, X11.kind(v, t, k), K.Take{a, 0n, X11.dir(v, t, d), n}, X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), j, X11.are_of(v, fa, k, t, s, p, h), mj), w))))),
    of_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj))

def out_drawn(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +o: Game.Rot, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +w: X17.LetsIt(i, X11.dir(v, t, d), n, X11.kind(v, t, k)),
    x: X5.Fired(G.js_of(p), X11.foot(v), K.back(G.tn(G.turn_of(X11.frame(v)), o)), q)) -> carry(v, i, K.Oven{q}, X11.at(v, t, d, n)):
  (+j, (+mj, y)) = x
  +a = {G.tn(G.turn_of(X11.frame(v)), o) : Game.Rot}
  and_on(i, X11.foot(v), X11.view(v), K.Oven{q}, K.At{j, X11.dir(v, t, d), n}, X11.at(v, t, d, n),
    drawn(i, X11.foot(v), X11.view(v), q, j, X11.dir(v, t, d), n, (K.back(a), (y, (X5.fst(M.Yes(K.east(X11.dir(v, t, d), n)), M.Yes(K.ask(K.Lets{i}, X11.kind(v, t, k))), w),
      X4.asks(X11.view(v), j, X11.kind(v, t, k), K.Lets{i}, X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), j, X11.are_of(v, fa, k, t, s, p, h), mj), X5.snd(M.Yes(K.east(X11.dir(v, t, d), n)), M.Yes(K.ask(K.Lets{i}, X11.kind(v, t, k))), w)))))),
    of_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj))

def out_side(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +e: Game.Rot, +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +mm: Maybe<&2, Game.Rot>, +em: {B.touching(u, t) == mm : Maybe<&2, Game.Rot>},
    +x: M.Yes(X14.by_side(mm, u, t, X11.site(v), X8.item_of(i), C.Stop{l, e, 0n}, k, C.Stop{k, d, n}))) -> carry(v, i, K.Oven{q}, X11.at(v, t, d, n)):
  match mm:
    case None{}:
      X5.false_yes(carry(v, i, K.Oven{q}, X11.at(v, t, d, n)), x)
    case Some{+o}:
      +it = {X8.item_of(i) : M.Item}
      +aa = {C.same_stop(C.arrive(B.block_of(t), k, o, 0n), C.Stop{k, d, n}) : Bool}
      +ss = {C.shallow(C.Stop{k, d, n}) : Bool}
      +gg = {C.gives(u, X11.site(v), l, e, o, it) : Bool}
      +tt = {X14.takes(t, X11.site(v), o, B.is_belt(B.block_of(u)), it) : Bool}
      +dd = {C.draws(B.block_of(u), t, it) : Bool}
      +xa = {M.left(aa && ss, (gg && tt) || dd, x) : M.Yes(aa && ss)}
      +po = {X11.lands(B.block_of(t), k, o, 0n, k, d, n, M.left(aa, ss, xa), M.right(aa, ss, xa)) : M.Yes(X9.poised(B.block_of(t), d, n))}
      C.or_do(gg && tt, dd, carry(v, i, K.Oven{q}, X11.at(v, t, d, n)), M.right(aa && ss, (gg && tt) || dd, x),
        +y => out_given(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, o, X17.oven_gives(u, X11.site(v), l, e, o, it, X17.f_is(v, l, u, q, c, hq), M.left(gg, tt, y)), po,
          X15.takes_ok(t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), i, o, 0n, B.is_belt(B.block_of(u)), k, k, d, n, X11.s_no(v, k, t, s, p, h), X11.s_nv(v, k, t, s, p, h), ct, M.right(aa, ss, xa), M.left(aa, ss, xa), M.right(gg, tt, y)),
          X17.met_fire(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)),
        +y => out_drawn(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, o, po, X17.lets_at(t, B.block_of(u), i, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), G.tn(G.turn_of(X11.frame(v)), d), d, n, po, y), X17.met_fire(v, fa, k, t, s, p, h, l, u, q, c, hq, o, em)))

def hop_out(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +e: Game.Rot, +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))),
    +x: M.Yes(X14.hopped(u, t, X11.site(v), X8.item_of(i), C.Stop{l, e, 0n}, k, C.Stop{k, d, n}))) -> carry(v, i, K.Oven{q}, X11.at(v, t, d, n)):
  +ts = {X11.site(v) : +List<B.Tile>}
  +a = {X14.by_side(B.touching(u, t), u, t, ts, X8.item_of(i), C.Stop{l, e, 0n}, k, C.Stop{k, d, n}) : Bool}
  +b = {C.by_link(B.link_way(ts, u), C.Stop{k, d, n}) : Bool}
  +w = {C.by_stack(u, ts, k, C.Stop{k, d, n}) : Bool}
  C.or_do(a, b || w, carry(v, i, K.Oven{q}, X11.at(v, t, d, n)), x,
    +y => out_side(v, fa, i, k, t, s, p, h, l, u, q, c, hq, d, n, e, ct, B.touching(u, t), {==}, y),
    +y => C.or_do(b, w, carry(v, i, K.Oven{q}, X11.at(v, t, d, n)), y,
      +g => Empty.absurd(carry(v, i, K.Oven{q}, X11.at(v, t, d, n)), X17.oven_span(B.block_of(u), X17.f_is(v, l, u, q, c, hq), C.link_owner(u, ts, C.Stop{k, d, n}, g))),
      +g => Empty.absurd(carry(v, i, K.Oven{q}, X11.at(v, t, d, n)), X17.oven_stack(B.block_of(u), X17.f_is(v, l, u, q, c, hq), M.left(B.stack_block(B.block_of(u)), B.is_place(C.ahead_of(ts, u), k), M.left(B.stack_block(B.block_of(u)) && B.is_place(C.ahead_of(ts, u), k), C.same_stop(C.Stop{k, Game.East{}, 0n}, C.Stop{k, d, n}), g))))))

# ---- From LastWalk.bend ----

def from_out(+v: X11.Env, +i: K.Item, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +h: X18.Outer(v, k, t, b, x, y, s, l, u, z, q), +d: Game.Rot, +n: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +j: Nat, +w: B.Tile, +a: C.Stop,
    +e: M.Yes(X14.hopped(t, w, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, j, a))) -> carry(v, i, X11.stop(v, C.Stop{k, d, n}), X11.stop(v, a)):
  +eq = {X18.o_is(v, k, t, b, x, y, s, l, u, z, q, h) : {C.far_tile(b, x, y, s) == t : B.Tile}}
  +li = {(%eq : M.Yes(C.by_link(B.link_way(X11.site(v), _), a))
    X14.span_step(C.spot_out(x, y, s, C.G2{}), b, B.back(s), Some{C.port_cell(x, y)}, w, X11.site(v), X8.item_of(i), k, d, n, j, a, X18.o_sp(v, k, t, b, x, y, s, l, u, z, q, h), (%Equal.sym(B.Tile, C.far_tile(b, x, y, s), t, eq) : M.Yes(Bool.not(C.no_way(B.link_way(X11.site(v), _))))
      X18.o_way(v, k, t, b, x, y, s, l, u, z, q, h)), (%Equal.sym(B.Tile, C.far_tile(b, x, y, s), t, eq) : M.Yes(X14.hopped(_, w, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, j, a))
        e))) : M.Yes(C.by_link(B.link_way(X11.site(v), t), a))}
  %C.stop_true(C.body(l), a, X18.snd(M.Yes(C.is_span(B.block_of(u))), M.Yes(C.same_stop(C.body(l), a)), X18.home_is(v, k, t, b, x, y, s, l, u, z, q, h, a, li))) : carry(v, i, X11.stop(v, C.Stop{k, d, n}), X11.stop(v, _))
  %Equal.sym(K.Stop, X11.stop(v, C.Stop{k, d, n}), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}, X18.stop_out(v, k, t, b, x, y, s, l, u, z, q, h, d, n, po)) : carry(v, i, _, X11.stop(v, C.body(l)))
  %Equal.sym(K.Stop, X11.stop(v, C.body(l)), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}, X18.stop_home(v, l, u, z, q, X18.o_seat(v, k, t, b, x, y, s, l, u, z, q, h), X18.o_span(v, k, t, b, x, y, s, l, u, z, q, h))) : carry(v, i, K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}, _)
  stay(i, X11.foot(v), X11.view(v), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n})

# ---- From LastStride.bend ----

def to_out(+v: X11.Env, +fa: X11.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s0: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s0, p), +j: Nat, +w: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: X18.Outer(v, j, w, b, x, y, s, l, u, z, q),
    +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +e: M.Yes(X14.hopped(t, w, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, j, C.Stop{j, r, m}))) -> carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}):
  +ts = {X11.site(v) : +List<B.Tile>}
  +a = {X14.by_side(B.touching(t, w), t, w, ts, X8.item_of(i), C.Stop{k, d, n}, j, C.Stop{j, r, m}) : Bool}
  +f = {C.by_link(B.link_way(ts, t), C.Stop{j, r, m}) : Bool}
  +c = {C.by_stack(t, ts, j, C.Stop{j, r, m}) : Bool}
  +et = {X11.s_at(v, k, t, s0, p, h) : C.At(X11.site(v), k, t)}
  +lt = {X11.s_lt(v, k, t, s0, p, h) : M.Yes(Nat.is_lt(k, X11.own(v)))}
  C.or_do(a, f || c, carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}), e,
    +g => Empty.absurd(carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}), X19.no_side_out(B.touching(t, w), v, k, t, et, lt, j, w, b, x, y, s, l, u, z, q, hq, {==}, ts, X8.item_of(i), C.Stop{k, d, n}, C.Stop{j, r, m}, g)),
    +g => C.or_do(f, c, carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}), g,
      +c1 => linked(B.link_way(ts, t), v, fa, i, k, t, s0, p, h, l, u, z, q, X18.o_seat(v, j, w, b, x, y, s, l, u, z, q, hq), d, n, j, r, m, po, {==}, c1, X18.o_span(v, j, w, b, x, y, s, l, u, z, q, hq), X19.goal_out(v, j, w, b, x, y, s, l, u, z, q, hq)),
      +c1 => Empty.absurd(carry(v, i, X11.at(v, t, d, n), K.At{X10.num_of(u, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}), X19.no_stack_out(v, k, t, et, lt, j, w, b, x, y, s, l, u, z, q, hq, r, m, c1))))

def push_on(+v: X11.Env, +fa: X11.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +q: Nat, +d: Game.Rot, +n: Nat, +o: Game.Rot, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +ea: M.Yes(K.east(X11.dir(v, t, d), n)), +pk: M.Yes(K.ask(K.Packs{}, X11.kind(v, t, k))),
    x: X5.Fired(G.js_of(p), X11.foot(v), o, q)) -> carry(v, K.Sil{}, X11.at(v, t, d, n), K.Oven{q}):
  (+j, (+mj, y)) = x
  and_on(K.Sil{}, X11.foot(v), X11.view(v), X11.at(v, t, d, n), K.At{j, X11.dir(v, t, d), n}, K.Oven{q}, to_tile(v, fa, K.Sil{}, k, t, s, p, h, d, n, po, j, mj),
    c => longer(K.Sil{}, X11.foot(v), X11.view(v), K.At{j, X11.dir(v, t, d), n}, K.Oven{q}, (o, (y, (ea, X4.asks(X11.view(v), j, X11.kind(v, t, k), K.Packs{}, X4.are_at(G.js_of(p), X11.view(v), X11.kind(v, t, k), j, X11.are_of(v, fa, k, t, s, p, h), mj), pk)))), Unit{}, c))

def push(+v: X11.Env, +fa: X11.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +y: M.Yes(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(X11.site(v), t), l))) ->
    carry(v, K.Sil{}, X11.at(v, t, d, n), K.Oven{q}):
  +sb = {M.left(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(X11.site(v), t), l), y) : M.Yes(B.stack_block(B.block_of(t)))}
  +pl = {M.right(B.stack_block(B.block_of(t)), B.is_place(C.ahead_of(X11.site(v), t), l), y) : M.Yes(B.is_place(C.ahead_of(X11.site(v), t), l))}
  push_on(v, fa, k, t, s, p, h, q, d, n, G.tn(G.turn_of(X11.frame(v)), B.rot_of(t)), po, X17.rests_east(X11.dir(v, t, d), d, n, X13.tray_rests(t, d, n, G.tn(G.turn_of(X11.frame(v)), d), sb, po)),
    X19.packs(t, k, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), X11.apart_of(v, fa), X11.s_at(v, k, t, s, p, h), l, u, X17.f_at(v, l, u, q, c, hq), X17.f_is(v, l, u, q, c, hq), sb, pl),
    X17.fire_met(v, fa, k, t, s, p, h, l, u, q, c, hq, B.rot_of(t), X13.side_some(B.touching(t, u), B.rot_of(t), C.stack_touch(C.ahead_of(X11.site(v), t), t, u, X11.site(v), l, X17.f_at(v, l, u, q, c, hq), C.near_side(X11.site(v), t, B.rot_of(t)), pl))))

def sil_into(+v: X11.Env, +fa: X11.Facts(v), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)),
    +x: M.Yes(X14.hopped(t, u, X11.site(v), M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> carry(v, K.Sil{}, X11.at(v, t, d, n), K.Oven{q}):
  +ts = {X11.site(v) : +List<B.Tile>}
  +a = {X14.by_side(B.touching(t, u), t, u, ts, M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m}) : Bool}
  +b = {C.by_link(B.link_way(ts, t), C.Stop{l, r, m}) : Bool}
  +w = {C.by_stack(t, ts, l, C.Stop{l, r, m}) : Bool}
  C.or_do(a, b || w, carry(v, K.Sil{}, X11.at(v, t, d, n), K.Oven{q}), x,
    +y => Empty.absurd(carry(v, K.Sil{}, X11.at(v, t, d, n), K.Oven{q}), X19.sil_side(B.touching(t, u), t, u, ts, k, d, n, l, C.Stop{l, r, m}, X17.f_is(v, l, u, q, c, hq), y)),
    +y => C.or_do(b, w, carry(v, K.Sil{}, X11.at(v, t, d, n), K.Oven{q}), y,
      +g => Empty.absurd(carry(v, K.Sil{}, X11.at(v, t, d, n), K.Oven{q}), X17.oven_span(B.block_of(u), X17.f_is(v, l, u, q, c, hq), X13.aim_span(B.link_way(ts, t), t, u, ts, l, r, m, X17.f_at(v, l, u, q, c, hq), {==}, g))),
      +g => push(v, fa, k, t, s, p, h, l, u, q, c, hq, d, n, po, M.left(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, r, m}), g))))

def any_into(i: K.Item, +v: X11.Env, +fa: X11.Facts(v), +w0: Nat, +h0: Nat, +gr: O.Grounds(v, w0, h0), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: X11.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +q: Nat, +c: G.Cell, +hq: X17.Fired(v, l, u, q, c), +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))),
    +x: M.Yes(X14.hopped(t, u, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> carry(v, i, X11.at(v, t, d, n), K.Oven{q}):
  match i:
    case K.Coal{}:
      hop_into(v, fa, w0, h0, gr, K.Coal{}, k, t, s, p, h, l, u, q, c, hq, d, n, r, m, {==}, po, ct, x)
    case K.Sand{}:
      hop_into(v, fa, w0, h0, gr, K.Sand{}, k, t, s, p, h, l, u, q, c, hq, d, n, r, m, {==}, po, ct, x)
    case K.Sil{}:
      sil_into(v, fa, k, t, s, p, h, l, u, q, c, hq, d, n, r, m, po, x)

def stride(+v: X11.Env, +fa: X11.Facts(v), +w0: Nat, +h0: Nat, +gr: O.Grounds(v, w0, h0), +ov: X18.Ovens(v), +i: K.Item, +k: Nat, +t: B.Tile, w: X18.Spot, +g: X18.Good(v, k, t, w), +l: Nat, +u: B.Tile, z: X18.Spot, +gz: X18.Good(v, l, u, z), +d: Game.Rot, +n: Nat, +r: Game.Rot, +m: Nat, +po: M.Yes(X9.poised(B.block_of(t), d, n)),
    +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, X8.item_of(i))), +e: M.Yes(X14.hopped(t, u, X11.site(v), X8.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, r, m}))) -> carry(v, i, X11.stop(v, C.Stop{k, d, n}), X11.stop(v, C.Stop{l, r, m})):
  match w z:
    case X18.Sit{+s, +p} X18.Sit{+s2, +p2}:
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{k, d, n}), X11.at(v, t, d, n), X11.stop_at(v, k, t, s, p, g, d, n)) : carry(v, i, _, X11.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{l, r, m}), X11.at(v, u, r, m), X11.stop_at(v, l, u, s2, p2, gz, r, m)) : carry(v, i, X11.at(v, t, d, n), _)
      hop_own(v, fa, i, k, t, s, p, g, l, u, s2, p2, gz, d, n, r, m, po, ct, cu, e)
    case X18.Sit{+s, +p} X18.Oven{+q, +c}:
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{k, d, n}), X11.at(v, t, d, n), X11.stop_at(v, k, t, s, p, g, d, n)) : carry(v, i, _, X11.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{l, r, m}), K.Oven{q}, X18.stop_oven(v, ov, l, u, q, c, gz, r, m)) : carry(v, i, X11.at(v, t, d, n), _)
      any_into(i, v, fa, w0, h0, gr, k, t, s, p, g, l, u, q, c, gz, d, n, r, m, po, ct, e)
    case X18.Sit{+s, +p} X18.Out{+b, +x, +y, +o, +l0, +u0, +z0, +q0}:
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{k, d, n}), X11.at(v, t, d, n), X11.stop_at(v, k, t, s, p, g, d, n)) : carry(v, i, _, X11.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{l, r, m}), K.At{X10.num_of(u0, X11.frame(v), X11.left(v), X11.low(v)), Game.East{}, 0n}, X18.stop_out(v, l, u, b, x, y, o, l0, u0, z0, q0, gz, r, m, X13.hop_poised(t, u, X11.site(v), X8.item_of(i), k, d, n, l, r, m, e))) : carry(v, i, X11.at(v, t, d, n), _)
      to_out(v, fa, i, k, t, s, p, g, l, u, b, x, y, o, l0, u0, z0, q0, gz, d, n, r, m, po, e)
    case X18.Oven{+q, +c} X18.Sit{+s, +p}:
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{k, d, n}), K.Oven{q}, X18.stop_oven(v, ov, k, t, q, c, g, d, n)) : carry(v, i, _, X11.stop(v, C.Stop{l, r, m}))
      %Equal.sym(K.Stop, X11.stop(v, C.Stop{l, r, m}), X11.at(v, u, r, m), X11.stop_at(v, l, u, s, p, gz, r, m)) : carry(v, i, K.Oven{q}, _)
      hop_out(v, fa, i, l, u, s, p, gz, k, t, q, c, g, r, m, d, cu, (%Equal.sym(Nat, 0n, n, X19.oven_zero(B.block_of(t), d, n, X17.f_is(v, k, t, q, c, g), po)) : M.Yes(X14.hopped(t, u, X11.site(v), X8.item_of(i), C.Stop{k, d, _}, l, C.Stop{l, r, m}))
        e))
    case X18.Oven{+q, +c} X18.Oven{+q2, +c2}:
      Empty.absurd(carry(v, i, X11.stop(v, C.Stop{k, d, n}), X11.stop(v, C.Stop{l, r, m})), X19.oven_oven(t, u, X11.site(v), X8.item_of(i), k, d, n, l, r, m, X17.f_is(v, k, t, q, c, g), X17.f_is(v, l, u, q2, c2, gz), e))
    case X18.Oven{+q, +c} X18.Out{+b, +x, +y, +o, +l0, +u0, +z0, +q0}:
      Empty.absurd(carry(v, i, X11.stop(v, C.Stop{k, d, n}), X11.stop(v, C.Stop{l, r, m})), X19.oven_out(v, k, t, q, c, g, l, u, b, x, y, o, l0, u0, z0, q0, gz, X8.item_of(i), d, n, r, m, e))
    case X18.Out{+b, +x, +y, +o, +l0, +u0, +z0, +q0} z:
      from_out(v, i, k, t, b, x, y, o, l0, u0, z0, q0, g, d, n, po, l, u, C.Stop{l, r, m}, e)

# ---- From LastStrip.bend ----

def lets_in(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +rw: M.Yes(K.raw(i)), h: V.Lets_in(f, vs, i, a)) -> Srv(i, f, vs, a):
  match i:
    case K.Coal{}:
      (Nil{}, h)
    case K.Sand{}:
      (Nil{}, h)
    case K.Sil{}:
      Empty.absurd(Srv(K.Sil{}, f, vs, a), M.clash(rw))

def with(i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, +rw: M.Yes(K.raw(i)), c: Carry(i, f, vs, a, b), s: Srv(i, f, vs, a)) -> Srv(i, f, vs, b):
  match i:
    case K.Coal{}:
      c(s)
    case K.Sand{}:
      c(s)
    case K.Sil{}:
      Empty.absurd(Srv(K.Sil{}, f, vs, b), M.clash(rw))

def in_at(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: X11.Seated(v, l, u, z, q), +s: Game.Rot, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, X8.item_of(i))), +po: M.Yes(X9.poised(B.block_of(u), d, m)), +lo: M.Yes(Nat.is_le(m, 2n)),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(s), 0n), C.Stop{l, d, m})), +t: M.Yes(C.is_span(B.block_of(u)) || X14.takes(u, X11.site(v), B.back(s), True{}, X8.item_of(i))), r: X20.Rimmed(v, G.js_of(q), s, K.Of{i})) -> Srv(i, X11.foot(v), X11.view(v), X11.stop(v, C.Stop{l, d, m})):
  (+j, r1) = r
  (+mj, r2) = r1
  (sr, ri) = r2
  +tn = {G.turn_of(X11.frame(v)) : G.Turn}
  %Equal.sym(K.Stop, X11.stop(v, C.Stop{l, d, m}), X11.at(v, u, d, m), X11.stop_at(v, l, u, z, q, st, d, m)) : Srv(i, X11.foot(v), X11.view(v), _)
  with(i, X11.foot(v), X11.view(v), K.At{j, X11.dir(v, u, d), m}, X11.at(v, u, d, m), rw, of_tile(v, X21.g_facts(v, w, h, O.the_ground(v, w, h, g)), i, l, u, z, q, st, d, m, po, j, mj),
    lets_in(i, X11.foot(v), X11.view(v), K.At{j, X11.dir(v, u, d), m}, rw, (G.tn(tn, s), (sr, (ri,
      X4.asks(X11.view(v), j, X11.kind(v, u, l), K.Enter{K.back(G.tn(tn, s)), X11.dir(v, u, d), m}, X4.are_at(G.js_of(q), X11.view(v), X11.kind(v, u, l), j, X11.are_of(v, X21.g_facts(v, w, h, O.the_ground(v, w, h, g)), l, u, z, q, st), mj),
        (%Equal.sym(Game.Rot, K.back(G.tn(tn, s)), G.tn(tn, B.back(s)), X9.back_tn(tn, s)) : M.Yes(K.ask(K.Enter{_, X11.dir(v, u, d), m}, X11.kind(v, u, l)))
          X15.enters_ok(u, l, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), i, B.back(s), l, l, d, m, X11.s_no(v, l, u, z, q, st), X11.s_nv(v, l, u, z, q, st), c, lo, a, t))))))))

def Good(+v: X11.Env, +i: K.Item, +k: Nat, +d: Game.Rot, +n: Nat) -> Type:
  &t:B.Tile -> (C.At(X11.site(v), k, t) & (M.Yes(X9.poised(B.block_of(t), d, n)) & Srv(i, X11.foot(v), X11.view(v), X11.stop(v, C.Stop{k, d, n}))))

def in_seat(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +p: X16.Inlet, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: X11.Seated(v, l, u, z, q), +ov: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(X11.tiles_of(v)), C.in_x(p), C.in_y(p), C.in_side(p))),
    +c: M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), k), X11.site(v), k, X8.item_of(i))), +ek: {l == k : Nat}, +hi: M.Yes(X8.has_in(X11.ins_of(v), X8.item_of(i), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))),
    +a: M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m})), +t: M.Yes(C.is_span(B.block_of(u)) || X14.takes(u, X11.site(v), B.back(C.in_side(p)), True{}, X8.item_of(i)))) -> Good(v, i, k, d, m):
  %ek : Good(v, i, _, d, m)
  +a1 = {(%Equal.sym(Nat, l, k, ek) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{_, d, m}))
    a) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{l, d, m}))}
  +c1 = {(%X11.s_at(v, l, u, z, q, st) : M.Yes(C.can_at(_, X11.site(v), l, X8.item_of(i)))
    (%Equal.sym(Nat, l, k, ek) : M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), _), X11.site(v), _, X8.item_of(i)))
      c)) : M.Yes(C.can(B.block_of(u), u, X11.site(v), l, X8.item_of(i)))}
  +l2 = {X21.low_in(B.block_of(u), l, B.back(C.in_side(p)), l, d, m, a1) : M.Yes(Nat.is_le(m, 2n))}
  +po = {X11.lands(B.block_of(u), l, B.back(C.in_side(p)), 0n, l, d, m, a1, l2) : M.Yes(X9.poised(B.block_of(u), d, m))}
  (u, (X11.s_at(v, l, u, z, q, st), (po, in_at(v, w, h, g, i, rw, l, u, z, q, st, C.in_side(p), d, m, c1, po, l2, a1, t,
    X22.at_edge(v, w, h, X21.g_edges(v, w, h, O.the_ground(v, w, h, g)), l, u, z, q, st, C.in_x(p), C.in_y(p), C.in_side(p), K.Of{i}, ov, lo, X22.in_port(i, X11.ins_of(v), X11.outs_of(v), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p), rw, hi, X23.one_port(X11.tiles_of(v), X11.ins_of(v), X11.outs_of(v), X21.g_world(v, w, h, O.the_ground(v, w, h, g)), 4n+C.in_x(p), 4n+C.in_y(p), C.in_side(p))))))))

def in_dock(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +n: Nat, +p: X16.Inlet, +c: M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), k), X11.site(v), k, X8.item_of(i))), +ei: C.InAt(X11.ins_of(v), n, p), +si: M.Yes(M.same_item(C.in_item(p), X8.item_of(i))),
    +le: M.Yes(X14.let_in(C.find_at(X11.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n), X11.site(v), B.back(C.in_side(p)), X8.item_of(i), C.Stop{k, d, m})), dk: X24.Docked(v, C.in_x(p), C.in_y(p), C.in_side(p))) -> Good(v, i, k, d, m):
  (+l, a1) = dk
  (+u, a2) = a1
  (+z, a3) = a2
  (+q, a4) = a3
  (st, a5) = a4
  (ov, a6) = a5
  (lo, fi) = a6
  +x = {(%fi : M.Yes(X14.let_in(_, X11.site(v), B.back(C.in_side(p)), X8.item_of(i), C.Stop{k, d, m}))
    le) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}) && (C.is_span(B.block_of(u)) || X14.takes(u, X11.site(v), B.back(C.in_side(p)), True{}, X8.item_of(i))))}
  +y = {M.left(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}), C.is_span(B.block_of(u)) || X14.takes(u, X11.site(v), B.back(C.in_side(p)), True{}, X8.item_of(i)), x) : M.Yes(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}))}
  in_seat(v, w, h, g, i, rw, k, d, m, p, l, u, z, q, st, ov, lo, c, Equal.sym(Nat, k, l, C.stop_at(B.block_of(u), l, B.back(C.in_side(p)), 0n, C.Stop{k, d, m}, y)), X22.in_has(X11.ins_of(v), n, p, X8.item_of(i), ei, si), y,
    M.right(C.same_stop(C.arrive(B.block_of(u), l, B.back(C.in_side(p)), 0n), C.Stop{k, d, m}), C.is_span(B.block_of(u)) || X14.takes(u, X11.site(v), B.back(C.in_side(p)), True{}, X8.item_of(i)), x))

def in_good(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), k), X11.site(v), k, X8.item_of(i))), e: X21.EnteredBy(X11.ins_of(v), X11.site(v), X8.item_of(i), C.Stop{k, d, m})) -> Good(v, i, k, d, m):
  (+n, e1) = e
  (+p, e2) = e1
  (+ei, e3) = e2
  (si, le) = e3
  in_dock(v, w, h, g, i, rw, k, d, m, n, p, c, ei, si, le, X24.dock_in(v, X21.g_laid(v, w, h, O.the_ground(v, w, h, g)), n, p, ei))

def raw_step(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +t: B.Tile, +u: B.Tile, +ek: C.At(X11.site(v), k, t), +el: C.At(X11.site(v), l, u), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, X8.item_of(i))),
    +e: M.Yes(X14.hopped(u, t, X11.site(v), X8.item_of(i), C.Stop{l, r, m}, k, C.Stop{k, d, n})), fk: X24.Found(v, k, t), fl: X24.Found(v, l, u), o: Good(v, i, l, r, m)) -> Good(v, i, k, d, n):
  (+wk, gk) = fk
  (+wl, gl) = fl
  (+u1, o1) = o
  (+e1, o2) = o1
  (+p1, s) = o2
  +po = {(%C.at_same(X11.site(v), l, u1, u, e1, el) : M.Yes(X9.poised(B.block_of(_), r, m))
    p1) : M.Yes(X9.poised(B.block_of(u), r, m))}
  (t, (ek, (X13.hop_poised(u, t, X11.site(v), X8.item_of(i), l, r, m, k, d, n, e), with(i, X11.foot(v), X11.view(v), X11.stop(v, C.Stop{l, r, m}), X11.stop(v, C.Stop{k, d, n}), rw,
    stride(v, X21.g_facts(v, w, h, O.the_ground(v, w, h, g)), w, h, g, X21.g_ovens(v, w, h, O.the_ground(v, w, h, g)), i, l, u, wl, gl, k, t, wk, gk, r, m, d, n, po, cu, ct, e), s))))

def raw_mid(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +t: B.Tile, +u: B.Tile, +ek: C.At(X11.site(v), k, t), +el: C.At(X11.site(v), l, u), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, X8.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, X8.item_of(i))),
    +e: M.Yes(X14.hopped(u, t, X11.site(v), X8.item_of(i), C.Stop{l, r, m}, k, C.Stop{k, d, n})), +sk: M.Yes(Nat.is_lt(k, X11.own(v)) || C.span_at(List.get(&2, B.Tile, X11.site(v), k))), +sl: M.Yes(Nat.is_lt(l, X11.own(v)) || C.span_at(List.get(&2, B.Tile, X11.site(v), l))), +nv: {X21.void_at(List.get(&2, B.Tile, X11.site(v), k)) == False{} : Bool}, o: Good(v, i, l, r, m)) -> Good(v, i, k, d, n):
  raw_step(v, w, h, g, i, rw, k, d, n, l, r, m, t, u, ek, el, ct, cu, e, X24.place(v, X21.g_laid(v, w, h, O.the_ground(v, w, h, g)), k, t, ek, sk, X21.not_void(v, k, t, ek, nv)), X24.place(v, X21.g_laid(v, w, h, O.the_ground(v, w, h, g)), l, u, el, sl, X21.no_void(u, t, X11.site(v), X8.item_of(i), l, r, m, k, d, n, e)), o)

def raw_hop(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +sk: M.Yes(Nat.is_lt(k, X11.own(v)) || C.span_at(List.get(&2, B.Tile, X11.site(v), k))), +sl: M.Yes(Nat.is_lt(l, X11.own(v)) || C.span_at(List.get(&2, B.Tile, X11.site(v), l))),
    +nv: {X21.void_at(List.get(&2, B.Tile, X11.site(v), k)) == False{} : Bool}, o: Good(v, i, l, r, m), x: X21.Hopped(X11.site(v), X8.item_of(i), l, r, m, k, d, n)) -> Good(v, i, k, d, n):
  (+u, x1) = x
  (+t, x2) = x1
  (+el, x3) = x2
  (+ek, x4) = x3
  (+cu, x5) = x4
  (+ct, e) = x5
  raw_mid(v, w, h, g, i, rw, k, d, n, l, r, m, t, u, ek, el, ct, cu, e, sk, sl, nv, o)

def raw_walk(xs: +List<C.Stop>, +v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +d: Game.Rot, +n: Nat, +nv: {X21.void_at(List.get(&2, B.Tile, X11.site(v), k)) == False{} : Bool}, +c: M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), k), X11.site(v), k, X8.item_of(i))),
    +ro: M.Yes(X14.route(C.Stop{k, d, n} <> xs, False{}, X11.site(v), X8.item_of(i))), +st: M.Yes(C.stays(C.Stop{k, d, n} <> xs, X11.site(v), X11.own(v))), +en: M.Yes(X21.enters_last(C.last(C.Stop{k, d, n} <> xs), v, X8.item_of(i)))) -> Good(v, i, k, d, n):
  match xs:
    case Nil{}:
      in_good(v, w, h, g, i, rw, k, d, n, c, X21.entered_by(X11.ins_of(v), X11.site(v), X8.item_of(i), C.Stop{k, d, n}, en))
    case Con{C.Stop{+l, +r, +m}, +rest}:
      +sp = {X14.step(X11.site(v), X8.item_of(i), C.Stop{l, r, m}, C.Stop{k, d, n}) : Bool}
      +ot = {X14.route(C.Stop{l, r, m} <> rest, False{}, X11.site(v), X8.item_of(i)) : Bool}
      +hp = {X14.hop(List.get(&2, B.Tile, X11.site(v), l), List.get(&2, B.Tile, X11.site(v), k), X11.site(v), X8.item_of(i), C.Stop{l, r, m}, k, C.Stop{k, d, n}) : Bool}
      +ca = {C.carries(X11.site(v), X8.item_of(i), C.Stop{l, r, m}) : Bool}
      +cb = {C.carries(X11.site(v), X8.item_of(i), C.Stop{k, d, n}) : Bool}
      +s1 = {M.left(sp, ot, ro) : M.Yes(sp)}
      raw_hop(v, w, h, g, i, rw, k, d, n, l, r, m, X21.stay_of(v, k, d, n, C.Stop{l, r, m} <> rest, st), X21.stay_of(v, l, r, m, rest, X21.rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st)), nv,
        raw_walk(rest, v, w, h, g, i, rw, l, r, m, X21.giver(v, X8.item_of(i), l, r, m, k, d, n, X21.hopped_at(X11.site(v), X8.item_of(i), l, r, m, k, d, n, s1)), M.left(ca, cb, M.left(ca && cb, hp, s1)), M.right(sp, ot, ro), X21.rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st), en),
        X21.hopped_at(X11.site(v), X8.item_of(i), l, r, m, k, d, n, s1))

def against(+f: +List<K.Sides>, +vs: +List<V.View>, +a: K.Stop, +b: K.Stop, c: Carry(K.Sil{}, f, vs, a, b), s: Srv(K.Sil{}, f, vs, b)) -> Srv(K.Sil{}, f, vs, a):
  c(s)

def Leaves(+v: X11.Env, +k: Nat, +d: Game.Rot, +n: Nat) -> Type:
  {X21.void_at(List.get(&2, B.Tile, X11.site(v), k)) == False{} : Bool} & Srv(K.Sil{}, X11.foot(v), X11.view(v), X11.stop(v, C.Stop{k, d, n}))

def out_at(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: X11.Seated(v, l, u, z, q), +s: Game.Rot, +d: Game.Rot, +m: Nat, +c: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, M.Silicon{})), +po: M.Yes(X9.poised(B.block_of(u), d, m)),
    +t: M.Yes(C.gives(u, X11.site(v), l, d, s, M.Silicon{})), r: X20.Rimmed(v, G.js_of(q), s, K.Outs{})) -> Srv(K.Sil{}, X11.foot(v), X11.view(v), X11.stop(v, C.Stop{l, d, m})):
  (+j, r1) = r
  (+mj, r2) = r1
  (sr, ri) = r2
  +tn = {G.turn_of(X11.frame(v)) : G.Turn}
  %Equal.sym(K.Stop, X11.stop(v, C.Stop{l, d, m}), X11.at(v, u, d, m), X11.stop_at(v, l, u, z, q, st, d, m)) : Srv(K.Sil{}, X11.foot(v), X11.view(v), _)
  against(X11.foot(v), X11.view(v), X11.at(v, u, d, m), K.At{j, X11.dir(v, u, d), m}, to_tile(v, X21.g_facts(v, w, h, O.the_ground(v, w, h, g)), K.Sil{}, l, u, z, q, st, d, m, po, j, mj), (Nil{}, (G.tn(tn, s), (sr, (ri,
    X4.asks(X11.view(v), j, X11.kind(v, u, l), K.Give{K.Sil{}, X11.dir(v, u, d), m, G.tn(tn, s)}, X4.are_at(G.js_of(q), X11.view(v), X11.kind(v, u, l), j, X11.are_of(v, X21.g_facts(v, w, h, O.the_ground(v, w, h, g)), l, u, z, q, st), mj),
      X9.gives_ok(u, l, X11.frame(v), X11.left(v), X11.low(v), X11.site(v), X11.own(v), K.Sil{}, d, m, s, X11.s_no(v, l, u, z, q, st), c, po, t)))))))

def out_seat(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +d: Game.Rot, +m: Nat, +t: B.Tile, +ek: C.At(X11.site(v), k, t), +po: M.Yes(X9.poised(B.block_of(t), d, m)), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, M.Silicon{})), +p: X16.Outlet, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +st: X11.Seated(v, l, u, z, q),
    +ov: M.Yes(C.over_link(u, C.port_cell(C.out_x(p), C.out_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(X11.tiles_of(v)), C.out_x(p), C.out_y(p), C.out_side(p))), +hi: M.Yes(X8.has_out(X11.outs_of(v), 4n+C.out_x(p), 4n+C.out_y(p), C.out_side(p))), +e: {l == k : Nat}, +gv: M.Yes(C.gives(u, X11.site(v), l, d, C.out_side(p), M.Silicon{}))) -> Leaves(v, k, d, m):
  +tu = {C.at_same(X11.site(v), k, t, u, ek, (%e : C.At(X11.site(v), _, u)
    X11.s_at(v, l, u, z, q, st))) : {t == u : B.Tile}}
  +p1 = {(%tu : M.Yes(X9.poised(B.block_of(_), d, m))
    po) : M.Yes(X9.poised(B.block_of(u), d, m))}
  +c1 = {(%tu : M.Yes(C.can(B.block_of(_), _, X11.site(v), l, M.Silicon{}))
    (%Equal.sym(Nat, l, k, e) : M.Yes(C.can(B.block_of(t), t, X11.site(v), _, M.Silicon{}))
      ct)) : M.Yes(C.can(B.block_of(u), u, X11.site(v), l, M.Silicon{}))}
  %e : Leaves(v, _, d, m)
  ((%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, X11.site(v), l), Some{u}, X11.s_at(v, l, u, z, q, st)) : {X21.void_at(_) == False{} : Bool}
    X11.s_nv(v, l, u, z, q, st)), out_at(v, w, h, g, l, u, z, q, st, C.out_side(p), d, m, c1, p1, gv,
      X22.at_edge(v, w, h, X21.g_edges(v, w, h, O.the_ground(v, w, h, g)), l, u, z, q, st, C.out_x(p), C.out_y(p), C.out_side(p), K.Outs{}, ov, lo, X22.out_port(X11.ins_of(v), X11.outs_of(v), 4n+C.out_x(p), 4n+C.out_y(p), C.out_side(p), hi, X23.one_port(X11.tiles_of(v), X11.ins_of(v), X11.outs_of(v), X21.g_world(v, w, h, O.the_ground(v, w, h, g)), 4n+C.out_x(p), 4n+C.out_y(p), C.out_side(p))))))

def out_dock(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +d: Game.Rot, +m: Nat, +t: B.Tile, +ek: C.At(X11.site(v), k, t), +po: M.Yes(X9.poised(B.block_of(t), d, m)), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, M.Silicon{})), +n: Nat, +p: X16.Outlet, +ei: C.OutAt(X11.outs_of(v), n, p),
    +le: M.Yes(C.let_out(C.find_at(X11.site(v), C.port_cell(C.out_x(p), C.out_y(p)), 0n), X11.site(v), C.out_side(p), C.Stop{k, d, m})), dk: X24.Docked(v, C.out_x(p), C.out_y(p), C.out_side(p))) -> Leaves(v, k, d, m):
  (+l, a1) = dk
  (+u, a2) = a1
  (+z, a3) = a2
  (+q, a4) = a3
  (st, a5) = a4
  (ov, a6) = a5
  (lo, fi) = a6
  +x = {(%fi : M.Yes(C.let_out(_, X11.site(v), C.out_side(p), C.Stop{k, d, m}))
    le) : M.Yes(Nat.is_eq(l, k) && C.gives(u, X11.site(v), l, d, C.out_side(p), M.Silicon{}))}
  out_seat(v, w, h, g, k, d, m, t, ek, po, ct, p, l, u, z, q, st, ov, lo, X22.out_has(X11.outs_of(v), n, p, ei), C.nat_true(l, k, M.left(Nat.is_eq(l, k), C.gives(u, X11.site(v), l, d, C.out_side(p), M.Silicon{}), x)), M.right(Nat.is_eq(l, k), C.gives(u, X11.site(v), l, d, C.out_side(p), M.Silicon{}), x))

def out_good(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +d: Game.Rot, +m: Nat, +t: B.Tile, +ek: C.At(X11.site(v), k, t), +po: M.Yes(X9.poised(B.block_of(t), d, m)), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, M.Silicon{})), e: C.LeavesBy(X11.outs_of(v), X11.site(v), C.Stop{k, d, m})) -> Leaves(v, k, d, m):
  (+n, e1) = e
  (+p, e2) = e1
  (+ei, le) = e2
  out_dock(v, w, h, g, k, d, m, t, ek, po, ct, n, p, ei, le, X24.dock_out(v, X21.g_laid(v, w, h, O.the_ground(v, w, h, g)), n, p, ei))

def out_first(m: Maybe<&2, B.Tile>, +v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +em: {List.get(&2, B.Tile, X11.site(v), k) == m : Maybe<&2, B.Tile>}, +po: M.Yes(X21.poised_at(m, d, n)), +c: M.Yes(C.can_at(m, X11.site(v), k, M.Silicon{})), +le: M.Yes(C.leaves(X11.outs_of(v), X11.site(v), C.Stop{k, d, n}))) -> Leaves(v, k, d, n):
  match m:
    case None{}:
      Empty.absurd(Leaves(v, k, d, n), M.clash(po))
    case Some{+t}:
      out_good(v, w, h, g, k, d, n, t, em, po, c, C.leaves_by(X11.outs_of(v), X11.site(v), C.Stop{k, d, n}, le))

def sil_step(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +t: B.Tile, +u: B.Tile, +ek: C.At(X11.site(v), k, t), +el: C.At(X11.site(v), l, u), +ct: M.Yes(C.can(B.block_of(t), t, X11.site(v), k, M.Silicon{})), +cu: M.Yes(C.can(B.block_of(u), u, X11.site(v), l, M.Silicon{})),
    +e: M.Yes(X14.hopped(t, u, X11.site(v), M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m})), +po: M.Yes(X9.poised(B.block_of(t), d, n)), fk: X24.Found(v, k, t), fl: X24.Found(v, l, u)) -> carry(v, K.Sil{}, X11.stop(v, C.Stop{k, d, n}), X11.stop(v, C.Stop{l, r, m})):
  (+wk, gk) = fk
  (+wl, gl) = fl
  stride(v, X21.g_facts(v, w, h, O.the_ground(v, w, h, g)), w, h, g, X21.g_ovens(v, w, h, O.the_ground(v, w, h, g)), K.Sil{}, k, t, wk, gk, l, u, wl, gl, d, n, r, m, po, ct, cu, e)

def sil_hop(+v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +r: Game.Rot, +m: Nat, +sk: M.Yes(Nat.is_lt(k, X11.own(v)) || C.span_at(List.get(&2, B.Tile, X11.site(v), k))), +sl: M.Yes(Nat.is_lt(l, X11.own(v)) || C.span_at(List.get(&2, B.Tile, X11.site(v), l))), +po: M.Yes(X21.Poised(v, k, d, n)),
    +nk: {X21.void_at(List.get(&2, B.Tile, X11.site(v), k)) == False{} : Bool}, o: Leaves(v, l, r, m), x: X21.Hopped(X11.site(v), M.Silicon{}, k, d, n, l, r, m)) -> Leaves(v, k, d, n):
  (+nl, s) = o
  (+t, x1) = x
  (+u, x2) = x1
  (+ek, x3) = x2
  (+el, x4) = x3
  (+ct, x5) = x4
  (+cu, e) = x5
  (nk, against(X11.foot(v), X11.view(v), X11.stop(v, C.Stop{k, d, n}), X11.stop(v, C.Stop{l, r, m}), sil_step(v, w, h, g, k, d, n, l, r, m, t, u, ek, el, ct, cu, e, X21.the_poised(v, k, t, ek, d, n, po), X24.place(v, X21.g_laid(v, w, h, O.the_ground(v, w, h, g)), k, t, ek, sk, X21.not_void(v, k, t, ek, nk)), X24.place(v, X21.g_laid(v, w, h, O.the_ground(v, w, h, g)), l, u, el, sl, X21.not_void(v, l, u, el, nl))), s))

def sil_walk(xs: +List<C.Stop>, +v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +d: Game.Rot, +n: Nat, +po: M.Yes(X21.Poised(v, k, d, n)), +c: M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), k), X11.site(v), k, M.Silicon{})),
    +ro: M.Yes(X14.route(C.Stop{k, d, n} <> xs, True{}, X11.site(v), M.Silicon{})), +st: M.Yes(C.stays(C.Stop{k, d, n} <> xs, X11.site(v), X11.own(v))), +en: M.Yes(X21.leaves_last(C.last(C.Stop{k, d, n} <> xs), v))) -> Leaves(v, k, d, n):
  match xs:
    case Nil{}:
      out_first(List.get(&2, B.Tile, X11.site(v), k), v, w, h, g, k, d, n, {==}, po, c, en)
    case Con{C.Stop{+l, +r, +m}, +rest}:
      +sp = {X14.step(X11.site(v), M.Silicon{}, C.Stop{k, d, n}, C.Stop{l, r, m}) : Bool}
      +ot = {X14.route(C.Stop{l, r, m} <> rest, True{}, X11.site(v), M.Silicon{}) : Bool}
      +hp = {X14.hop(List.get(&2, B.Tile, X11.site(v), k), List.get(&2, B.Tile, X11.site(v), l), X11.site(v), M.Silicon{}, C.Stop{k, d, n}, l, C.Stop{l, r, m}) : Bool}
      +ca = {C.carries(X11.site(v), M.Silicon{}, C.Stop{k, d, n}) : Bool}
      +cb = {C.carries(X11.site(v), M.Silicon{}, C.Stop{l, r, m}) : Bool}
      +s1 = {M.left(sp, ot, ro) : M.Yes(sp)}
      sil_hop(v, w, h, g, k, d, n, l, r, m, X21.stay_of(v, k, d, n, C.Stop{l, r, m} <> rest, st), X21.stay_of(v, l, r, m, rest, X21.rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st)), po, X21.giver(v, M.Silicon{}, k, d, n, l, r, m, X21.hopped_at(X11.site(v), M.Silicon{}, k, d, n, l, r, m, s1)),
        sil_walk(rest, v, w, h, g, l, r, m, X21.next_poised(v, M.Silicon{}, k, d, n, l, r, m, X21.hopped_at(X11.site(v), M.Silicon{}, k, d, n, l, r, m, s1)), M.right(ca, cb, M.left(ca && cb, hp, s1)), M.right(sp, ot, ro), X21.rest_stay(v, k, d, n, C.Stop{l, r, m} <> rest, st), en),
        X21.hopped_at(X11.site(v), M.Silicon{}, k, d, n, l, r, m, s1))

# ---- From LastWorks.bend ----

def raw_list(xs: +List<C.Stop>, +v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +i: K.Item, +rw: M.Yes(K.raw(i)), +k: Nat, +nv: {X21.void_at(List.get(&2, B.Tile, X11.site(v), k)) == False{} : Bool}, +c: M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), k), X11.site(v), k, X8.item_of(i))),
    +f: M.Yes(C.is_first(C.first(xs), k)), +en: M.Yes(X21.enters_last(C.last(xs), v, X8.item_of(i))), +ro: M.Yes(X14.route(xs, False{}, X11.site(v), X8.item_of(i))), +st: M.Yes(C.stays(xs, X11.site(v), X11.own(v)))) -> Good(v, i, k, Game.East{}, 0n):
  match xs:
    case Nil{}:
      Empty.absurd(Good(v, i, k, Game.East{}, 0n), M.clash(f))
    case Con{+a, +r}:
      +e = {C.stop_true(a, C.Stop{k, Game.East{}, 0n}, f) : {a == C.Stop{k, Game.East{}, 0n} : C.Stop}}
      raw_walk(r, v, w, h, g, i, rw, k, Game.East{}, 0n, nv, c, (%e : M.Yes(X14.route(_ <> r, False{}, X11.site(v), X8.item_of(i)))
        ro), (%e : M.Yes(C.stays(_ <> r, X11.site(v), X11.own(v)))
        st), (%e : M.Yes(X21.enters_last(C.last(_ <> r), v, X8.item_of(i)))
        en))

def sil_list(xs: +List<C.Stop>, +v: X11.Env, +w: Nat, +h: Nat, +g: O.Grounds(v, w, h), +k: Nat, +po: M.Yes(X21.Poised(v, k, Game.East{}, 0n)), +c: M.Yes(C.can_at(List.get(&2, B.Tile, X11.site(v), k), X11.site(v), k, M.Silicon{})),
    +f: M.Yes(C.is_first(C.first(xs), k)), +en: M.Yes(X21.leaves_last(C.last(xs), v)), +ro: M.Yes(X14.route(xs, True{}, X11.site(v), M.Silicon{})), +st: M.Yes(C.stays(xs, X11.site(v), X11.own(v)))) -> Leaves(v, k, Game.East{}, 0n):
  match xs:
    case Nil{}:
      Empty.absurd(Leaves(v, k, Game.East{}, 0n), M.clash(f))
    case Con{+a, +r}:
      +e = {C.stop_true(a, C.Stop{k, Game.East{}, 0n}, f) : {a == C.Stop{k, Game.East{}, 0n} : C.Stop}}
      sil_walk(r, v, w, h, g, k, Game.East{}, 0n, po, c, (%e : M.Yes(X14.route(_ <> r, True{}, X11.site(v), M.Silicon{}))
        ro), (%e : M.Yes(C.stays(_ <> r, X11.site(v), X11.own(v)))
        st), (%e : M.Yes(X21.leaves_last(C.last(_ <> r), v))
        en))

def good_srv(+v: X11.Env, +i: K.Item, +k: Nat, a: Good(v, i, k, Game.East{}, 0n)) -> Srv(i, X11.foot(v), X11.view(v), X11.stop(v, C.Stop{k, Game.East{}, 0n})):
  (t, b) = a
  (e, c) = b
  (p, s) = c
  s

def leaves_srv(+v: X11.Env, +k: Nat, a: Leaves(v, k, Game.East{}, 0n)) -> Srv(K.Sil{}, X11.foot(v), X11.view(v), X11.stop(v, C.Stop{k, Game.East{}, 0n})):
  (e, s) = a
  s

def raw_given(+i: K.Item, +t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +g: X21.Ground(X26.as_env(t, tiles, ins, outs), 1n+X25.wide(t), 1n+X25.high(t)), +rw: M.Yes(K.raw(i)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +e: C.At(C.ground(tiles, ins, outs), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls}), +xs: +List<C.Stop>, +b: M.Yes(X14.brought(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, X8.item_of(i), k, xs))) -> Srv(i, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), X11.stop(X26.as_env(t, tiles, ins, outs), C.Stop{k, Game.East{}, 0n})):
  +v = {X26.as_env(t, tiles, ins, outs) : X11.Env}
  +us = {C.ground(tiles, ins, outs) : +List<B.Tile>}
  +m = {X8.item_of(i) : M.Item}
  +a1 = {C.is_first(C.first(xs), k) : Bool}
  +a2 = {X14.enters_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, m) : Bool}
  +b1 = {X14.route(xs, False{}, us, m) : Bool}
  +b2 = {C.stays(xs, us, List.length(&2, B.Tile, tiles)) : Bool}
  good_srv(v, i, k, raw_list(xs, v, 1n+X25.wide(t), 1n+X25.high(t), (g, O.places(t)), i, rw, k, (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : {X21.void_at(_) == False{} : Bool}
      {==}), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : M.Yes(C.can_at(_, us, k, m))
      {==}), M.left(a1, a2, M.left(a1 && a2, b1 && b2, b)), X26.ends_at(C.last(xs), w, h, tiles, ins, outs, grid, t, m, M.right(a1, a2, M.left(a1 && a2, b1 && b2, b))),
    M.left(b1, b2, M.right(a1 && a2, b1 && b2, b)), (%X26.len_shift(tiles) : M.Yes(C.stays(xs, us, _))
      M.right(b1, b2, M.right(a1 && a2, b1 && b2, b)))))

def sil_given(+t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +g: X21.Ground(X26.as_env(t, tiles, ins, outs), 1n+X25.wide(t), 1n+X25.high(t)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +e: C.At(C.ground(tiles, ins, outs), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls}), +xs: +List<C.Stop>, +b: M.Yes(X14.carried(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k, xs))) -> Srv(K.Sil{}, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), X11.stop(X26.as_env(t, tiles, ins, outs), C.Stop{k, Game.East{}, 0n})):
  +v = {X26.as_env(t, tiles, ins, outs) : X11.Env}
  +us = {C.ground(tiles, ins, outs) : +List<B.Tile>}
  +a1 = {C.is_first(C.first(xs), k) : Bool}
  +a2 = {C.leaves_at(C.last(xs), B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) : Bool}
  +b1 = {X14.route(xs, True{}, us, M.Silicon{}) : Bool}
  +b2 = {C.stays(xs, us, List.length(&2, B.Tile, tiles)) : Bool}
  leaves_srv(v, k, sil_list(xs, v, 1n+X25.wide(t), 1n+X25.high(t), (g, O.places(t)), k, (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : M.Yes(X21.poised_at(_, Game.East{}, 0n))
      {==}), (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, us, k), Some{B.Tile{B.Smelter{}, x, y, r, it, to, ls}}, e) : M.Yes(C.can_at(_, us, k, M.Silicon{}))
      {==}), M.left(a1, a2, M.left(a1 && a2, b1 && b2, b)), X26.goes_at(C.last(xs), w, h, tiles, ins, outs, grid, t, M.right(a1, a2, M.left(a1 && a2, b1 && b2, b))),
    M.left(b1, b2, M.right(a1 && a2, b1 && b2, b)), (%X26.len_shift(tiles) : M.Yes(C.stays(xs, us, _))
      M.right(b1, b2, M.right(a1 && a2, b1 && b2, b)))))

def item_walk(i: K.Item, +t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +g: X21.Ground(X26.as_env(t, tiles, ins, outs), 1n+X25.wide(t), 1n+X25.high(t)), +k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +e: C.At(C.ground(tiles, ins, outs), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls}), c: X14.Chained(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, k)) -> Srv(i, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), X11.stop(X26.as_env(t, tiles, ins, outs), C.Stop{k, Game.East{}, 0n})):
  match i:
    case K.Coal{}:
      (co, c1) = c
      (+xs, b) = co
      raw_given(K.Coal{}, t, w, h, tiles, ins, outs, grid, g, {==}, k, x, y, r, it, to, ls, e, xs, b)
    case K.Sand{}:
      (co, c1) = c
      (sa, si) = c1
      (+xs, b) = sa
      raw_given(K.Sand{}, t, w, h, tiles, ins, outs, grid, g, {==}, k, x, y, r, it, to, ls, e, xs, b)
    case K.Sil{}:
      (co, c1) = c
      (sa, si) = c1
      (+xs, b) = si
      sil_given(t, w, h, tiles, ins, outs, grid, g, k, x, y, r, it, to, ls, e, xs, b)

def smelter_walk(+q: X27.Request, +n: Nat, +t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +g: X21.Ground(X26.as_env(t, tiles, ins, outs), 1n+X25.wide(t), 1n+X25.high(t)), +a: X26.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: G.Cell,
    +on: X17.OvenNo(G.ovens_of(X25.frame(t)), no, c), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), k, B.Tile{b, x, y, r, it, to, ls}), +sm: M.Yes(X28.smelts(b)), +si: X10.Sits(B.Tile{b, x, y, r, it, to, ls}, X25.left_of(tiles), X25.low_of(tiles), c)) ->
    L.Fed(i, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), no):
  +v = {X26.as_env(t, tiles, ins, outs) : X11.Env}
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, grid} : B.Design}
  +eb = {X26.oven_of(b, sm) : {b == B.Smelter{} : B.Block}}
  +e1 = {(%eb : C.At(B.shift(tiles), k, B.Tile{_, x, y, r, it, to, ls})
    e) : C.At(B.shift(tiles), k, B.Tile{B.Smelter{}, x, y, r, it, to, ls})}
  +u = {B.Tile{B.Smelter{}, x, y, r, it, to, ls} : B.Tile}
  +e2 = {C.at_left(B.shift(tiles), k, X19.rest_of(v), u, e1) : C.At(C.ground(tiles, ins, outs), k, u)}
  +fi = {(e2, (C.at_short(B.shift(tiles), k, u, e1), ({==}, (si, on)))) : X17.Fired(v, k, u, no, c)}
  %X18.stop_oven(v, X21.g_ovens(v, 1n+X25.wide(t), 1n+X25.high(t), g), k, u, no, c, fi, Game.East{}, 0n) : Srv(i, X25.foot(t), X11.view(v), _)
  item_walk(i, t, w, h, tiles, ins, outs, grid, g, k, x, y, r, it, to, ls, e2, X26.lists_of(q, d, n, a, k, u, e1, {==}))

def walk_two(+q: X27.Request, +n: Nat, +t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +g: X21.Ground(X26.as_env(t, tiles, ins, outs), 1n+X25.wide(t), 1n+X25.high(t)), +a: X26.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: G.Cell,
    +on: X17.OvenNo(G.ovens_of(X25.frame(t)), no, c), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(B.shift(tiles), k, B.Tile{b, x, y, r, it, to, ls}), s: M.Both(M.Yes(X28.smelts(b)), X10.Sits(B.Tile{b, x, y, r, it, to, ls}, X25.left_of(tiles), X25.low_of(tiles), c))) ->
    L.Fed(i, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), no):
  (+sm, si) = s
  smelter_walk(q, n, t, w, h, tiles, ins, outs, grid, g, a, i, no, c, on, k, b, x, y, r, it, to, ls, e, sm, si)

def walk_at(u: B.Tile, +q: X27.Request, +n: Nat, +t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +g: X21.Ground(X26.as_env(t, tiles, ins, outs), 1n+X25.wide(t), 1n+X25.high(t)), +a: X26.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: X29.Cell,
    +on: X17.OvenNo(G.ovens_of(X25.frame(t)), no, X26.as_cell(c)), +k: Nat, +e: C.At(B.shift(tiles), k, u), +co: M.Yes(X29.corner(u, 3n+X25.left_of(tiles), 3n+X25.low_of(tiles), c))) -> L.Fed(i, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), no):
  match u:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      walk_two(q, n, t, w, h, tiles, ins, outs, grid, g, a, i, no, X26.as_cell(c), on, k, b, x, y, r, it, to, ls, e, X26.sits_of(c, b, x, y, r, it, to, ls, X25.left_of(tiles), X25.low_of(tiles), co))

def walk_st(+q: X27.Request, +n: Nat, +t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +g: X21.Ground(X26.as_env(t, tiles, ins, outs), 1n+X25.wide(t), 1n+X25.high(t)), +a: X26.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +i: K.Item, +no: Nat, +c: X29.Cell,
    +on: X17.OvenNo(G.ovens_of(X25.frame(t)), no, X26.as_cell(c)), s: X26.Stands(B.shift(tiles), 3n+X25.left_of(tiles), 3n+X25.low_of(tiles), c)) -> L.Fed(i, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), no):
  (+k, s1) = s
  (+u, s2) = s1
  (+e, co) = s2
  walk_at(u, q, n, t, w, h, tiles, ins, outs, grid, g, a, i, no, c, on, k, e, co)

def works(+q: X27.Request, +n: Nat, +t: X25.Ten, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<X16.Inlet>, +outs: +List<X16.Outlet>, +grid: +List<Game.Link>, +s: X25.Shaped(t, tiles), +al: C.All(tiles, ins, outs), +a: X26.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n)) -> (@+i:K.Item -> @+no:Nat -> M.Yes(Nat.is_lt(no, 4n)) -> L.Fed(i, X25.foot(t), X11.view(X26.as_env(t, tiles, ins, outs)), no)):
  +i => +no => +lt =>
    +c = {X26.spot(t, no) : X29.Cell}
    walk_st(q, n, t, w, h, tiles, ins, outs, grid, X25.ground(t, tiles, ins, outs, al, s), a, i, no, c, X26.spot_no(t, no, lt), X26.stands(B.shift(tiles), 3n+X25.left_of(tiles), 3n+X25.low_of(tiles), c, X26.every_has(X25.corners(t), B.shift(tiles), 3n+X25.left_of(tiles), 3n+X25.low_of(tiles), c, X26.spot_in(t, no, lt), X26.shaped_every(t, tiles, s))))
