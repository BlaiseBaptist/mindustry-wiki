import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./FloorSite.bend as V
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorGround.bend as U
import ./FloorRim.bend as Q
import ./FloorSlope.bend as Sl
import ./FloorPrint.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# HOW MANY TILES A PRINT NEEDS, for any recipe whose makers have one side:
# the law `least` at the end, about GenLaw.works itself.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The makers of a recipe ----

# Every maker is s wide, and uses power if power says so.
def alike(ks: +List<G.Maker>, +s: Nat, +power: Bool) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, r}:
      Bool.and(Bool.and(Nat.is_eq(G.maker_size(k), s), Bool.or(Bool.not(power), G.power_of(k))), alike(r, s, power))

def fit(k: G.Maker, +s: Nat, +power: Bool) -> Data:
  M.Both({G.maker_size(k) == s : Nat}, Yes(Bool.or(Bool.not(power), G.power_of(k))))

def not_xor(a: Bool, b: Bool, y: Yes(Bool.not(Bool.xor(a, b)))) -> {b == a : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(y))
    case False{} True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(y))

def same_fit(k: G.Maker, m: G.Maker, +s: Nat, +power: Bool, +y: Yes(L.same_maker(k, m)), +z: Yes(Bool.and(Nat.is_eq(G.maker_size(m), s), Bool.or(Bool.not(power), G.power_of(m))))) -> fit(k, s, power):
  match k m:
    case G.Maker{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8, +a9, +a10, +a11} G.Maker{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7, +b8, +b9, +b10, +b11}:
      +r3 = {Nat.is_eq(a4, b4) && (U32.is_eq(a5, b5) && (U32.is_eq(a6, b6) && (Nat.is_eq(a7, b7) && (Nat.is_eq(a8, b8) && (L.same_nats(a9, b9) && (Nat.is_eq(a10, b10) && Nat.is_eq(a11, b11))))))) : Bool}
      +p3 = {Bool.not(Bool.xor(a3, b3)) : Bool}
      +y1 = {M.right(Nat.is_eq(a0, b0), Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (p3 && r3)), y) : Yes(Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (p3 && r3)))}
      +y2 = {M.right(Nat.is_eq(a1, b1), Nat.is_eq(a2, b2) && (p3 && r3), y1) : Yes(Nat.is_eq(a2, b2) && (p3 && r3))}
      +y3 = {M.left(p3, r3, M.right(Nat.is_eq(a2, b2), p3 && r3, y2)) : Yes(p3)}
      +o = {Bool.or(Bool.not(power), b3) : Bool}
      (Equal.trans(Nat, a1, b1, s, A.eq_of_is_eq(a1, b1, M.left(Nat.is_eq(a1, b1), Nat.is_eq(a2, b2) && (p3 && r3), y1)), A.eq_of_is_eq(b1, s, R.and_l(Nat.is_eq(b1, s), o, z))),
        (%not_xor(a3, b3, y3) : Yes(Bool.or(Bool.not(power), _)); R.and_r(Nat.is_eq(b1, s), o, z)))

def one_fit(ks: +List<G.Maker>, +k: G.Maker, +s: Nat, +power: Bool, +y: Yes(L.one_of(ks, k)), +z: Yes(alike(ks, s, power))) -> fit(k, s, power):
  match ks:
    case Nil{}:
      Empty.absurd(fit(k, s, power), M.clash(y))
    case Con{+m, +r}:
      +a = {Bool.and(Nat.is_eq(G.maker_size(m), s), Bool.or(Bool.not(power), G.power_of(m))) : Bool}
      T.either(L.same_maker(k, m), L.one_of(r, k), fit(k, s, power), y,
        +e => same_fit(k, m, s, power, e, R.and_l(a, alike(r, s, power), z)),
        +e => one_fit(r, k, s, power, e, R.and_r(a, alike(r, s, power), z)))

# The same for a tile that is a maker.
def fits_tile(+t: G.Tile, +s: Nat, +power: Bool) -> Data:
  M.Both({U.tile_side(t) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.block_of(t)))))

def known_fit(b: G.Block, +r: G.Recipe, +s: Nat, +power: Bool, +z: Yes(alike(G.makers_of(r), s, power)), +f: Yes(V.is_fac(b)), +k: Yes(L.known(b, r))) -> M.Both({G.size(b) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(b)))):
  match b:
    case G.Factory{+mk}:
      one_fit(G.makers_of(r), mk, s, power, k, z)
    case G.Node{}:
      Empty.absurd(M.Both({G.size(G.Node{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Node{})))), M.clash(f))
    case G.Large{}:
      Empty.absurd(M.Both({G.size(G.Large{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Large{})))), M.clash(f))
    case G.Conveyor{}:
      Empty.absurd(M.Both({G.size(G.Conveyor{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Conveyor{})))), M.clash(f))
    case G.Titanium{}:
      Empty.absurd(M.Both({G.size(G.Titanium{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Titanium{})))), M.clash(f))
    case G.Armored{}:
      Empty.absurd(M.Both({G.size(G.Armored{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Armored{})))), M.clash(f))
    case G.Plastanium{}:
      Empty.absurd(M.Both({G.size(G.Plastanium{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Plastanium{})))), M.clash(f))
    case G.Junction{}:
      Empty.absurd(M.Both({G.size(G.Junction{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Junction{})))), M.clash(f))
    case G.Bridge{}:
      Empty.absurd(M.Both({G.size(G.Bridge{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Bridge{})))), M.clash(f))
    case G.Phase{}:
      Empty.absurd(M.Both({G.size(G.Phase{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Phase{})))), M.clash(f))
    case G.Sorter{}:
      Empty.absurd(M.Both({G.size(G.Sorter{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Sorter{})))), M.clash(f))
    case G.Inverted{}:
      Empty.absurd(M.Both({G.size(G.Inverted{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Inverted{})))), M.clash(f))
    case G.Router{}:
      Empty.absurd(M.Both({G.size(G.Router{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Router{})))), M.clash(f))
    case G.Distributor{}:
      Empty.absurd(M.Both({G.size(G.Distributor{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Distributor{})))), M.clash(f))
    case G.Overflow{}:
      Empty.absurd(M.Both({G.size(G.Overflow{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Overflow{})))), M.clash(f))
    case G.Underflow{}:
      Empty.absurd(M.Both({G.size(G.Underflow{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Underflow{})))), M.clash(f))
    case G.Unloader{}:
      Empty.absurd(M.Both({G.size(G.Unloader{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Unloader{})))), M.clash(f))
    case G.Driver{}:
      Empty.absurd(M.Both({G.size(G.Driver{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Driver{})))), M.clash(f))
    case G.Void{}:
      Empty.absurd(M.Both({G.size(G.Void{}) == s : Nat}, Yes(Bool.or(Bool.not(power), G.uses_power(G.Void{})))), M.clash(f))

# ---- The machines that something hands to, by their corners ----

def add_cell(yes: Bool, c: T.Cell, r: +List<T.Cell>) -> +List<T.Cell>:
  match yes:
    case True{}:
      c <> r
    case False{}:
      r

def spots(ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds) -> +List<T.Cell>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      add_cell(U.takes(U.Fed{}, t, ps), U.corner(b, t), spots(r, ps, b))

def count_one(yes: Bool, c: T.Cell, +r: +List<T.Cell>, +n: Nat, e: {n == T.len(r) : Nat}) -> {Nat.add(R.bit(yes), n) == T.len(add_cell(yes, c, r)) : Nat}:
  match yes:
    case True{}:
      Equal.cong(Nat, Nat, z => 1n+z, n, T.len(r), e)
    case False{}:
      e

def counted(ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds) -> {V.fed(G.shift(ts), ps) == T.len(spots(ts, ps, b)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +t = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      count_one(U.takes(U.Fed{}, t, ps), U.corner(b, t), spots(r, ps, b), V.fed(G.shift(r), ps), counted(r, ps, b))

def corner_sq(b: B.Bounds, t: G.Tile, +s: Nat, e: {U.tile_side(t) == s : Nat}) -> {U.sq(b, t) == T.at_sq(U.corner(b, t), s) : R.Sq}:
  match b t:
    case B.Bounds{+x0, +y0, x1, y1} G.Tile{+k, +x, +y, rot, item, to, links}:
      Equal.cong(Nat, R.Sq, z => R.Sq{Nat.sub(x, x0), Nat.sub(y, y0), z}, G.size(k), s, e)

def is_maker(t: G.Tile, +ps: +List<G.Tile>, y: Yes(U.takes(U.Fed{}, t, ps))) -> Yes(V.is_fac(G.block_of(t))):
  match t:
    case G.Tile{+k, +x, +y0, +rot, +item, +to, +links}:
      R.and_l(V.is_fac(k), Bool.not(V.clear(ps, U.moved(G.Tile{k, x, y0, rot, item, to, links}))), y)

def tile_fit(t: G.Tile, +rest: +List<G.Tile>, +r: G.Recipe, +s: Nat, +power: Bool, +z: Yes(alike(G.makers_of(r), s, power)), +k: Yes(L.all_known(t <> rest, r)), +f: Yes(V.is_fac(G.block_of(t)))) -> fits_tile(t, s, power):
  match t:
    case G.Tile{+b, +x, +y, +rot, +set, +to, +links}:
      known_fit(b, r, s, power, z, f, M.left(L.known(b, r), L.set_ok(set, r), M.left(L.known(b, r) && L.set_ok(set, r), L.all_known(rest, r), k)))

def rest_known(t: G.Tile, +rest: +List<G.Tile>, +r: G.Recipe, +k: Yes(L.all_known(t <> rest, r))) -> Yes(L.all_known(rest, r)):
  match t:
    case G.Tile{+b, +x, +y, +rot, +set, +to, +links}:
      M.right(L.known(b, r) && L.set_ok(set, r), L.all_known(rest, r), k)

def same_add(yes: Bool, +q: R.Sq, +c: T.Cell, +s: Nat, +a: +List<R.Sq>, +d: +List<T.Cell>, f: Yes(yes) -> {q == T.at_sq(c, s) : R.Sq}, e: {a == T.squares(d, s) : +List<R.Sq>}) -> {U.add_if(yes, q, a) == T.squares(add_cell(yes, c, d), s) : +List<R.Sq>}:
  match yes:
    case True{}:
      %f({==}) : {q <> a == _ <> T.squares(d, s) : +List<R.Sq>}
      Equal.cong(+List<R.Sq>, +List<R.Sq>, z => q <> z, a, T.squares(d, s), e)
    case False{}:
      e

def side_of(+t: G.Tile, +s: Nat, +power: Bool, z: fits_tile(t, s, power)) -> {U.tile_side(t) == s : Nat}:
  (a, b) = z
  a

def same_squares(ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds, +r: G.Recipe, +s: Nat, +power: Bool, +z: Yes(alike(G.makers_of(r), s, power)), +k: Yes(L.all_known(ts, r))) ->
    {U.picked(ts, U.Fed{}, ps, b) == T.squares(spots(ts, ps, b), s) : +List<R.Sq>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      same_add(U.takes(U.Fed{}, t, ps), U.sq(b, t), U.corner(b, t), s, U.picked(rest, U.Fed{}, ps, b), spots(rest, ps, b),
        +y => corner_sq(b, t, s, side_of(t, s, power, tile_fit(t, rest, r, s, power, z, k, is_maker(t, ps, y)))),
        same_squares(rest, ps, b, r, s, power, z, rest_known(t, rest, r, k)))

# ---- Each of them lies beside a carrying tile of the print ----

def tail_clear(ms: +List<R.Sq>, +os: +List<R.Sq>, +t: R.Sq, +a: Yes(R.clear(R.join(ms, os), t))) -> Yes(R.clear(os, t)):
  match ms:
    case Nil{}:
      a
    case Con{+m, +r}:
      tail_clear(r, os, t, R.and_r(Bool.not(R.meets(t, m)), R.clear(R.join(r, os), t), a))

def not_and(a: Bool, b: Bool, y: Yes(Bool.or(Bool.not(a), Bool.not(b)))) -> Yes(Bool.not(Bool.and(a, b))):
  match a b:
    case True{} b:
      y
    case False{} b:
      {==}

def not_app(a: +List<G.Tile>, +c: +List<G.Tile>, +t: G.Tile, +y: Yes(V.clear(c, t)), n: Yes(Bool.not(V.clear(V.app(a, c), t)))) -> Yes(Bool.not(V.clear(a, t))):
  match a:
    case Nil{}:
      Empty.absurd(Yes(False{}), R.not_both(V.clear(c, t), y, n))
    case Con{+q, +r}:
      +m = {V.off_tile(q, t) : Bool}
      not_and(m, V.clear(r, t), T.either(Bool.not(m), Bool.not(V.clear(V.app(r, c), t)), Yes(Bool.or(Bool.not(m), Bool.not(V.clear(r, t)))), U.not_and_e(m, V.clear(V.app(r, c), t), n),
        z => T.or_l(Bool.not(m), Bool.not(V.clear(r, t)), z),
        z => T.or_r(Bool.not(m), Bool.not(V.clear(r, t)), not_app(r, c, t, y, z))))

def kept_has(yes: Bool, +c: T.Cell, +d: T.Cell, +r: +List<T.Cell>, h: Yes(T.has(r, d))) -> Yes(T.has(T.keep(yes, c, r), d)):
  match yes:
    case True{}:
      T.or_r(T.same(c, d), T.has(r, d), h)
    case False{}:
      h

def kept_this(yes: Bool, +c: T.Cell, +d: T.Cell, +r: +List<T.Cell>, y: Yes(yes), h: Yes(T.same(c, d))) -> Yes(T.has(T.keep(yes, c, r), d)):
  match yes:
    case True{}:
      T.or_l(T.same(c, d), T.has(r, d), h)
    case False{}:
      Empty.absurd(Yes(T.has(r, d)), M.clash(y))

def carried_has(cs: +List<T.Cell>, +os: +List<R.Sq>, +d: T.Cell, h: Yes(T.has(cs, d)), +y: Yes(T.held(os, d))) -> Yes(T.has(T.carried(cs, os), d)):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      T.either(T.same(c, d), T.has(r, d), Yes(T.has(T.carried(c <> r, os), d)), h,
        +z => kept_this(T.held(os, c), c, d, T.carried(r, os), (%Equal.sym(T.Cell, c, d, T.same_eq(c, d, z)) : Yes(T.held(os, _)); y), z),
        z => kept_has(T.held(os, c), c, d, T.carried(r, os), carried_has(r, os, d, z, y)))

def near_reached(+os: +List<R.Sq>, +g: T.Cell, +s: Nat, +w: Nat, +h: Nat, +l: Yes(R.inside(os, w, h)), n: U.Near(os, g, s)) ->
    Yes(T.reached(T.carried(T.cells(w, h), os), T.carried(T.cells(w, h), os), False{}, 0n, g, s, w, h)):
  (+c, z) = n
  (+a, b) = z
  T.reached_at(T.carried(T.cells(w, h), os), T.carried(T.cells(w, h), os), False{}, 0n, g, s, w, h, c, carried_has(T.cells(w, h), os, c, T.held_in(os, c, w, h, l, a), a),
    R.and_i(T.beside(g, s, c), True{}, b, {==}))

def all_add(yes: Bool, +c: T.Cell, +d: +List<T.Cell>, +xs: +List<T.Cell>, +s: Nat, +w: Nat, +h: Nat, f: Yes(yes) -> Yes(T.reached(xs, xs, False{}, 0n, c, s, w, h)), +y: Yes(T.all_reached(d, xs, False{}, 0n, s, w, h))) ->
    Yes(T.all_reached(add_cell(yes, c, d), xs, False{}, 0n, s, w, h)):
  match yes:
    case True{}:
      R.and_i(T.reached(xs, xs, False{}, 0n, c, s, w, h), T.all_reached(d, xs, False{}, 0n, s, w, h), f({==}), y)
    case False{}:
      y

def apart_rest(yes: Bool, +t: R.Sq, +a: +List<R.Sq>, +os: +List<R.Sq>, +h: Yes(R.apart(R.join(U.add_if(yes, t, a), os)))) -> Yes(R.apart(R.join(a, os))):
  match yes:
    case True{}:
      R.and_r(R.clear(R.join(a, os), t), R.apart(R.join(a, os)), h)
    case False{}:
      h

def apart_this(yes: Bool, +t: R.Sq, +a: +List<R.Sq>, +os: +List<R.Sq>, y: Yes(yes), +h: Yes(R.apart(R.join(U.add_if(yes, t, a), os)))) -> Yes(R.clear(os, t)):
  match yes:
    case True{}:
      tail_clear(a, os, t, R.and_l(R.clear(R.join(a, os), t), R.apart(R.join(a, os)), h))
    case False{}:
      Empty.absurd(Yes(R.clear(os, t)), M.clash(y))

def fed_not(t: G.Tile, +ps: +List<G.Tile>, y: Yes(U.takes(U.Fed{}, t, ps))) -> Yes(Bool.not(V.clear(ps, U.moved(t)))):
  match t:
    case G.Tile{+k, +x, +y0, +rot, +item, +to, +links}:
      R.and_r(V.is_fac(k), Bool.not(V.clear(ps, U.moved(G.Tile{k, x, y0, rot, item, to, links}))), y)

# ts: the print. qs: some of its tiles.
def one_beside(+t: G.Tile, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +b: B.Bounds, +ps: +List<G.Tile>, +q: Nat, +e: {ps == V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}, +sd: {U.tile_side(t) == 1n+q : Nat},
  +i: Yes(U.all_in(ts, b)), +it: Yes(U.in_box(b, t)), +g: Yes(W.in_gates(ins, b, U.picked(ts, U.Ports{}, ps, b))), +g2: Yes(W.out_gates(outs, b, U.picked(ts, U.Ports{}, ps, b))), +cl: Yes(R.clear(U.picked(ts, U.Ports{}, ps, b), U.sq(b, t))), n: Yes(Bool.not(V.clear(ps, U.moved(t))))) ->
    Yes(T.reached(T.carried(T.cells(U.wide(b), U.high(b)), U.picked(ts, U.Ports{}, ps, b)), T.carried(T.cells(U.wide(b), U.high(b)), U.picked(ts, U.Ports{}, ps, b)), False{}, 0n, U.corner(b, t), 1n+q, U.wide(b), U.high(b))):
  +os = {U.picked(ts, U.Ports{}, ps, b) : +List<R.Sq>}
  +pt = {(%Equal.sym(Nat, U.tile_side(t), 1n+q, sd) : Yes(Nat.is_lt(0n, _)); {==}) : Yes(Nat.is_lt(0n, U.tile_side(t)))}
  near_reached(os, U.corner(b, t), 1n+q, U.wide(b), U.high(b), U.picked_lies(ts, U.Ports{}, ps, b, i),
    (%sd : U.Near(os, U.corner(b, t), _);
     U.near_of(ts, b, ps, t, i, it, pt, not_app(G.shift(ts), V.around(ins, outs, G.shift(ts)), U.moved(t), W.around_clear(ins, outs, G.shift(ts), b, os, t, it, pt, cl, g, g2),
      (%e : Yes(Bool.not(V.clear(_, U.moved(t)))); n)))))

def all_beside(qs: +List<G.Tile>, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +b: B.Bounds, +ns: +List<R.Sq>, +ps: +List<G.Tile>, +r: G.Recipe, +q: Nat, +power: Bool, +e: {ps == V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>},
  +z: Yes(alike(G.makers_of(r), 1n+q, power)), +k: Yes(L.all_known(qs, r)), +i: Yes(U.all_in(ts, b)), +iq: Yes(U.all_in(qs, b)), +g: Yes(W.in_gates(ins, b, U.picked(ts, U.Ports{}, ps, b))), +g2: Yes(W.out_gates(outs, b, U.picked(ts, U.Ports{}, ps, b))),
  +a: Yes(R.apart(R.join(U.picked(qs, U.Fed{}, ps, b), R.join(ns, U.picked(ts, U.Ports{}, ps, b)))))) ->
    Yes(T.all_reached(spots(qs, ps, b), T.carried(T.cells(U.wide(b), U.high(b)), U.picked(ts, U.Ports{}, ps, b)), False{}, 0n, 1n+q, U.wide(b), U.high(b))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +os = {U.picked(ts, U.Ports{}, ps, b) : +List<R.Sq>}
      +f = {U.takes(U.Fed{}, t, ps) : Bool}
      +it = {R.and_l(U.in_box(b, t), U.all_in(rest, b), iq) : Yes(U.in_box(b, t))}
      all_add(f, U.corner(b, t), spots(rest, ps, b), T.carried(T.cells(U.wide(b), U.high(b)), os), 1n+q, U.wide(b), U.high(b),
        +y => one_beside(t, ts, ins, outs, b, ps, q, e, side_of(t, 1n+q, power, tile_fit(t, rest, r, 1n+q, power, z, k, is_maker(t, ps, y))), i, it, g, g2,
          tail_clear(ns, os, U.sq(b, t), apart_this(f, U.sq(b, t), U.picked(rest, U.Fed{}, ps, b), R.join(ns, os), y, a)), fed_not(t, ps, y)),
        all_beside(rest, ts, ins, outs, b, ns, ps, r, q, power, e, z, rest_known(t, rest, r, k), i, R.and_r(U.in_box(b, t), U.all_in(rest, b), iq), g, g2,
          apart_rest(f, U.sq(b, t), U.picked(rest, U.Fed{}, ps, b), R.join(ns, os), a)))

# ---- The node ----

def node_if(n: Bool, k: Nat, y: Yes(B.is_some(G.spot_if(n, k)))) -> Yes(n):
  match n:
    case True{}:
      {==}
    case False{}:
      y

def node_spot(s: Maybe<&2, G.Spot>, +ps: +List<G.Tile>, y: Yes(B.is_some(G.is_node_spot(s)))) -> Yes(W.spot_is(U.Nodes{}, s, ps)):
  match s:
    case None{}:
      y
    case Some{G.Spot{k, G.Tile{+b, x, y0, rot, item, to, links}}}:
      node_if(G.is_node(b), k, y)

def tap_at(grid: +List<Game.Link>, +b: B.Bounds) -> T.Cell:
  match grid:
    case Nil{}:
      T.Cell{0n, 0n}
    case Con{Game.Link{+x, +y}, r}:
      Q.cell(b, x, y)

def tap_held(grid: +List<Game.Link>, +ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds, +i: Yes(U.all_in(ts, b)), s: Yes(B.some_link(grid)), +n: Yes(L.all_nodes(grid, ts))) -> Yes(T.held(U.picked(ts, U.Nodes{}, ps, b), tap_at(grid, b))):
  match grid:
    case Nil{}:
      Empty.absurd(Yes(T.held(U.picked(ts, U.Nodes{}, ps, b), T.Cell{0n, 0n})), M.clash(s))
    case Con{Game.Link{+x, +y}, +r}:
      W.find_held(ts, 0n, U.Nodes{}, ps, b, x, y, i, node_spot(G.find(ts, 0n, x, y), ps, M.left(B.is_some(G.is_node_spot(G.find(ts, 0n, x, y))), L.all_nodes(r, ts), n)))

def power_fit(+t: G.Tile, +s: Nat, +power: Bool, z: fits_tile(t, s, power)) -> Yes(Bool.or(Bool.not(power), G.uses_power(G.block_of(t)))):
  (a, b) = z
  b

def power_go(yes: Bool, power: Bool, +p: Bool, +np: Bool, c: T.Cell, +r: +List<T.Cell>, h: Yes(Nat.is_lt(0n, T.len(add_cell(yes, c, r)))), f: Yes(yes) -> Yes(Bool.or(Bool.not(power), p)), g: Yes(Nat.is_lt(0n, T.len(r))) -> Yes(Bool.or(Bool.not(power), np))) -> Yes(Bool.or(Bool.not(power), Bool.or(p, np))):
  match yes power:
    case yes False{}:
      {==}
    case True{} True{}:
      T.or_l(p, np, f({==}))
    case False{} True{}:
      T.or_r(p, np, g(h))

def some_power(ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds, +r: G.Recipe, +s: Nat, +power: Bool, +z: Yes(alike(G.makers_of(r), s, power)), +k: Yes(L.all_known(ts, r)), h: Yes(Nat.is_lt(0n, T.len(spots(ts, ps, b))))) -> Yes(Bool.or(Bool.not(power), L.needs_power(ts))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Bool.or(Bool.not(power), False{})), M.clash(h))
    case Con{G.Tile{+bl, +x, +y, +rot, +set, +to, +links}, +rest}:
      +t = {G.Tile{bl, x, y, rot, set, to, links} : G.Tile}
      power_go(U.takes(U.Fed{}, t, ps), power, G.uses_power(bl), L.needs_power(rest), U.corner(b, t), spots(rest, ps, b), h,
        +y0 => power_fit(t, s, power, tile_fit(t, rest, r, s, power, z, k, is_maker(t, ps, y0))),
        h0 => some_power(rest, ps, b, r, s, power, z, rest_known(t, rest, r, k), h0))

def or_false(a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      y

def has_tap(power: Bool, np: Bool, +grid: +List<Game.Link>, +ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds, +i: Yes(U.all_in(ts, b)), a: Yes(Bool.or(Bool.not(power), np)), c: Yes(B.some_link(grid) || Bool.not(np)), +n: Yes(L.all_nodes(grid, ts))) ->
    Yes(Bool.or(Bool.not(power), T.held(U.picked(ts, U.Nodes{}, ps, b), tap_at(grid, b)))):
  match power np:
    case False{} np:
      {==}
    case True{} False{}:
      Empty.absurd(Yes(T.held(U.picked(ts, U.Nodes{}, ps, b), tap_at(grid, b))), M.clash(a))
    case True{} True{}:
      tap_held(grid, ts, ps, b, i, or_false(B.some_link(grid), c), n)

# ---- A legal design ----

def clear_of_app(a: +List<G.Tile>, +c: +List<G.Tile>, +t: G.Tile, +h: Yes(G.clear_of(V.app(a, c), t))) -> Yes(G.clear_of(a, t)):
  match a:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      R.and_i(Bool.not(G.overlap(t, q)), G.clear_of(r, t), R.and_l(Bool.not(G.overlap(t, q)), G.clear_of(V.app(r, c), t), h), clear_of_app(r, c, t, R.and_r(Bool.not(G.overlap(t, q)), G.clear_of(V.app(r, c), t), h)))

def apart_app(a: +List<G.Tile>, +c: +List<G.Tile>, +h: Yes(G.apart(V.app(a, c)))) -> Yes(G.apart(a)):
  match a:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(G.clear_of(r, t), G.apart(r), clear_of_app(r, c, t, R.and_l(G.clear_of(V.app(r, c), t), G.apart(V.app(r, c)), h)), apart_app(r, c, R.and_r(G.clear_of(V.app(r, c), t), G.apart(V.app(r, c)), h)))

# d: a legal design whose makers are 1+q wide. Something hands to more than n
# of them. c: no box under a tiles has room for 1+n such machines that each lie
# beside a carrying tile (and for a node, if they use power). Then d has a tiles.
law ground:
  for q: L.Request
  for d: G.Design
  for +u: Nat
  for +power: Bool
  for +n: Nat
  for +a: Nat
  for c: T.Clean(T.Job{u, power, 0n, False{}}, 1n+n, a)
  for +z: Yes(alike(G.makers_of(L.recipe_of(q)), 1n+u, power))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(1n+n, V.touched(d)))
  Yes(Nat.is_le(a, U.area(d)))

def ground(q, d, u, power, n, a, c, z, h, m):
  match q d:
    case L.Request{+rr, +ww, +bb} G.Design{G.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +q = {L.Request{rr, ww, bb} : L.Request}
      +d = {G.Design{G.Layout{lw, lh, ts}, ins, outs, grid} : G.Design}
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      +fs = {U.picked(ts, U.Fed{}, ps, b) : +List<R.Sq>}
      +ns = {U.picked(ts, U.Nodes{}, ps, b) : +List<R.Sq>}
      +os = {U.picked(ts, U.Ports{}, ps, b) : +List<R.Sq>}
      +gs = {spots(ts, ps, b) : +List<T.Cell>}
      +i = {U.in_bounds(ts) : Yes(U.all_in(ts, b))}
      +kp = {L.all_known(ts, rr) && G.placed(d) : Bool}
      +po = {L.ports_ok(d, q) : Bool}
      +su = {L.supplied_ok(G.kinds_of(rr), 0n, ins, q) : Bool}
      +h1 = {M.left(kp, po && su, h) : Yes(kp)}
      +k = {M.left(L.all_known(ts, rr), G.placed(d), h1) : Yes(L.all_known(ts, rr))}
      +pl = {M.right(G.all_modelled(ts), G.apart(ps), M.right(L.all_known(ts, rr), G.placed(d), h1)) : Yes(G.apart(ps))}
      +p0 = {M.left(po, su, M.right(kp, po && su, h)) : Yes(po)}
      +c7 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +c6 = {B.some_link(grid) || Bool.not(L.needs_power(ts)) : Bool}
      +c5 = {L.outlets_ok(outs, ts, b) : Bool}
      +c4 = {L.inlets_ok(ins, rr, ts, b) : Bool}
      +c3 = {B.some_outlet(outs) : Bool}
      +c2 = {Nat.is_lt(0n, L.makers(ts)) : Bool}
      +p1 = {M.right(B.box_ok(b), c2 && (c3 && (c4 && (c5 && (c6 && c7)))), p0) : Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}
      +p2 = {M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), p1) : Yes(c3 && (c4 && (c5 && (c6 && c7))))}
      +p3 = {M.right(c3, c4 && (c5 && (c6 && c7)), p2) : Yes(c4 && (c5 && (c6 && c7)))}
      +p4 = {M.right(c4, c5 && (c6 && c7), p3) : Yes(c5 && (c6 && c7))}
      +p5 = {M.right(c5, c6 && c7, p4) : Yes(c6 && c7)}
      +nd = {M.right(P.distinct(grid), L.all_nodes(grid, ts), M.right(c6, c7, p5)) : Yes(L.all_nodes(grid, ts))}
      +ap = {U.print_apart(b, ts, ps, i, apart_app(G.shift(ts), V.around(ins, outs, G.shift(ts)), pl)) : Yes(R.apart(R.join(fs, R.join(ns, os))))}
      +lo = {U.picked_lies(ts, U.Ports{}, ps, b, i) : Yes(R.inside(os, U.wide(b), U.high(b)))}
      +li = {U.join_lies(fs, R.join(ns, os), U.wide(b), U.high(b), U.picked_lies(ts, U.Fed{}, ps, b, i), U.join_lies(ns, os, U.wide(b), U.high(b), U.picked_lies(ts, U.Nodes{}, ps, b, i), lo)) : Yes(R.inside(R.join(fs, R.join(ns, os)), U.wide(b), U.high(b)))}
      +sm = {same_squares(ts, ps, b, rr, 1n+u, power, z, k) : {fs == T.squares(gs, 1n+u) : +List<R.Sq>}}
      +ln = {(%counted(ts, ps, b) : Yes(Nat.is_le(1n+n, _)); m) : Yes(Nat.is_le(1n+n, T.len(gs)))}
      T.limit(T.Job{u, power, 0n, False{}}, n, a, c, gs, ns, os, tap_at(grid, b), U.wide(b), U.high(b),
        (%sm : Yes(R.apart(R.join(_, R.join(ns, os)))); ap), (%sm : Yes(R.inside(R.join(_, R.join(ns, os)), U.wide(b), U.high(b))); li), ln,
        has_tap(power, L.needs_power(ts), grid, ts, ps, b, i, some_power(ts, ps, b, rr, 1n+u, power, z, k, A.lt_of_succ_le(0n, T.len(gs), A.le_trans(1n, 1n+n, T.len(gs), A.zero_le(n), ln))), M.left(c6, c7, p5), nd),
        R.and_i(Nat.is_le(0n, T.rim(T.carried(T.cells(U.wide(b), U.high(b)), os), U.wide(b), U.high(b))), T.all_reached(gs, T.carried(T.cells(U.wide(b), U.high(b)), os), False{}, 0n, 1n+u, U.wide(b), U.high(b)),
          A.zero_le(T.rim(T.carried(T.cells(U.wide(b), U.high(b)), os), U.wide(b), U.high(b))),
          all_beside(ts, ts, ins, outs, b, ns, ps, rr, u, power, {==}, z, k, i, i, W.in_gates_ok(ins, rr, ts, ps, b, i, M.left(c4, c5 && (c6 && c7), p3)), W.out_gates_ok(outs, ts, ps, b, i, M.left(c5, c6 && c7, p4)), ap)))

# The node's tile, if the machines use power.
def node_area(power: Bool, +ns: +List<R.Sq>, +v: T.Cell, o: Yes(Bool.or(Bool.not(power), T.held(ns, v)))) -> Yes(Nat.is_le(R.bit(power), R.area(ns))):
  match power:
    case True{}:
      T.held_area(ns, v, o)
    case False{}:
      A.zero_le(R.area(ns))

# As ground, for any number of machines at once: see FloorSlope.
law ground_slope:
  for q: L.Request
  for d: G.Design
  for +u: Nat
  for +power: Bool
  for +n: Nat
  for +z: Yes(alike(G.makers_of(L.recipe_of(q)), 1n+u, power))
  for +h: Yes(L.legal(d, q))
  for +m: Yes(Nat.is_le(1n+n, V.touched(d)))
  Yes(Nat.is_le(Sl.quarters(1n+n, 1n+u, R.bit(power)), Nat.mul(U.area(d), 4n)))

def ground_slope(q, d, u, power, n, z, h, m):
  match q d:
    case L.Request{+rr, +ww, +bb} G.Design{G.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +q = {L.Request{rr, ww, bb} : L.Request}
      +d = {G.Design{G.Layout{lw, lh, ts}, ins, outs, grid} : G.Design}
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      +fs = {U.picked(ts, U.Fed{}, ps, b) : +List<R.Sq>}
      +ns = {U.picked(ts, U.Nodes{}, ps, b) : +List<R.Sq>}
      +os = {U.picked(ts, U.Ports{}, ps, b) : +List<R.Sq>}
      +gs = {spots(ts, ps, b) : +List<T.Cell>}
      +i = {U.in_bounds(ts) : Yes(U.all_in(ts, b))}
      +kp = {L.all_known(ts, rr) && G.placed(d) : Bool}
      +po = {L.ports_ok(d, q) : Bool}
      +su = {L.supplied_ok(G.kinds_of(rr), 0n, ins, q) : Bool}
      +h1 = {M.left(kp, po && su, h) : Yes(kp)}
      +k = {M.left(L.all_known(ts, rr), G.placed(d), h1) : Yes(L.all_known(ts, rr))}
      +pl = {M.right(G.all_modelled(ts), G.apart(ps), M.right(L.all_known(ts, rr), G.placed(d), h1)) : Yes(G.apart(ps))}
      +p0 = {M.left(po, su, M.right(kp, po && su, h)) : Yes(po)}
      +c7 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +c6 = {B.some_link(grid) || Bool.not(L.needs_power(ts)) : Bool}
      +c5 = {L.outlets_ok(outs, ts, b) : Bool}
      +c4 = {L.inlets_ok(ins, rr, ts, b) : Bool}
      +c3 = {B.some_outlet(outs) : Bool}
      +c2 = {Nat.is_lt(0n, L.makers(ts)) : Bool}
      +p1 = {M.right(B.box_ok(b), c2 && (c3 && (c4 && (c5 && (c6 && c7)))), p0) : Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}
      +p2 = {M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), p1) : Yes(c3 && (c4 && (c5 && (c6 && c7))))}
      +p3 = {M.right(c3, c4 && (c5 && (c6 && c7)), p2) : Yes(c4 && (c5 && (c6 && c7)))}
      +p4 = {M.right(c4, c5 && (c6 && c7), p3) : Yes(c5 && (c6 && c7))}
      +p5 = {M.right(c5, c6 && c7, p4) : Yes(c6 && c7)}
      +nd = {M.right(P.distinct(grid), L.all_nodes(grid, ts), M.right(c6, c7, p5)) : Yes(L.all_nodes(grid, ts))}
      +ap = {U.print_apart(b, ts, ps, i, apart_app(G.shift(ts), V.around(ins, outs, G.shift(ts)), pl)) : Yes(R.apart(R.join(fs, R.join(ns, os))))}
      +lo = {U.picked_lies(ts, U.Ports{}, ps, b, i) : Yes(R.inside(os, U.wide(b), U.high(b)))}
      +li = {U.join_lies(fs, R.join(ns, os), U.wide(b), U.high(b), U.picked_lies(ts, U.Fed{}, ps, b, i), U.join_lies(ns, os, U.wide(b), U.high(b), U.picked_lies(ts, U.Nodes{}, ps, b, i), lo)) : Yes(R.inside(R.join(fs, R.join(ns, os)), U.wide(b), U.high(b)))}
      +sm = {same_squares(ts, ps, b, rr, 1n+u, power, z, k) : {fs == T.squares(gs, 1n+u) : +List<R.Sq>}}
      +ln = {(%counted(ts, ps, b) : Yes(Nat.is_le(1n+n, _)); m) : Yes(Nat.is_le(1n+n, T.len(gs)))}
      +tp = {has_tap(power, L.needs_power(ts), grid, ts, ps, b, i, some_power(ts, ps, b, rr, 1n+u, power, z, k, A.lt_of_succ_le(0n, T.len(gs), A.le_trans(1n, 1n+n, T.len(gs), A.zero_le(n), ln))), M.left(c6, c7, p5), nd) : Yes(Bool.or(Bool.not(power), T.held(ns, tap_at(grid, b))))}
      Sl.slope(gs, ns, os, U.wide(b), U.high(b), u, 1n+n, R.bit(power), (%sm : Yes(R.apart(R.join(_, R.join(ns, os)))); ap),
        (%sm : Yes(R.inside(R.join(_, R.join(ns, os)), U.wide(b), U.high(b))); li), ln, node_area(power, ns, tap_at(grid, b), tp),
        all_beside(ts, ts, ins, outs, b, ns, ps, rr, u, power, {==}, z, k, i, i, W.in_gates_ok(ins, rr, ts, ps, b, i, M.left(c4, c5 && (c6 && c7), p3)), W.out_gates_ok(outs, ts, ps, b, i, M.left(c5, c6 && c7, p4)), ap))

# ---- The request ----

# q wants more than what n copies with j machines of kind k each make at once.
def needs_more(+q: L.Request, +n: Nat, +k: FF.Orb, +j: Nat) -> Bool:
  Nat.is_lt(Nat.mul(Rate.den(Rate.per_tick(L.wanted_of(q))), Nat.mul(n, Nat.mul(D.count(k), j))), Nat.mul(Rate.num(Rate.per_tick(L.wanted_of(q))), D.ticks(k)))

def more_go(+a: Nat, +den: Nat, +n: Nat, +c: Nat, +j: Nat, +u: Nat, t: Bool, e: {Nat.is_lt(j, u) == t : Bool}, +y: Yes(Nat.is_lt(Nat.mul(den, Nat.mul(n, Nat.mul(c, j))), a)), +f: Yes(Nat.is_le(a, Nat.mul(den, Nat.mul(n, Nat.mul(c, u)))))) -> Yes(t):
  match t:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), A.lt_not_le(Nat.mul(den, Nat.mul(n, Nat.mul(c, j))), a, y, A.le_trans(a, Nat.mul(den, Nat.mul(n, Nat.mul(c, u))), Nat.mul(den, Nat.mul(n, Nat.mul(c, j))), f,
        A.mul_le_mul_l(den, Nat.mul(n, Nat.mul(c, u)), Nat.mul(n, Nat.mul(c, j)), A.mul_le_mul_l(n, Nat.mul(c, u), Nat.mul(c, j), A.mul_le_mul_l(c, u, j, A.le_of_lt_false(j, u, e)))))))

# ENOUGH MACHINES BESIDE A CARRYING BLOCK. n copies of the design d keep q, a
# request for a recipe with one kind of machine, k (sg; one: it makes what is
# wanted from something else; ev, ck: its clock is right; each by {==}). q needs
# more than n times j of them at full speed (y). Then more than j machines of d
# touch a block that carries items.
law enough_touched:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +j: Nat
  for +k: FF.Orb
  for +sg: Yes(X.single(L.recipe_of(q), k))
  for +one: Yes(V.one_step(L.recipe_of(q)))
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for +y: Yes(needs_more(q, n, k, j))
  for h: L.works(q, d, n)
  Yes(Nat.is_le(1n+j, V.touched(d)))

def enough_touched(q, d, n, j, k, sg, one, ev, ck, y, h):
  (+le, kp) = h
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +qs = {L.split(q, Nat.sub(n, 1n)) : L.Request}
  +g = {G.goal_of(L.recipe_of(q)) : Nat}
  +bu = {N.busy_of(X.begin(q, d, l), g) : Nat}
  +rt = {Rate.per_tick(L.wanted_of(q)) : Rate.Rate}
  A.le_trans(1n+j, bu, V.touched(d),
    A.succ_le_of_lt(j, bu, more_go(Nat.mul(Rate.num(rt), D.ticks(k)), Rate.den(rt), n, D.count(k), j, bu, Nat.is_lt(j, bu), {==}, y, X.enough(q, d, n, l, g, k, sg, ev, ck, (le, kp)))),
    V.busy_touched(L.recipe_of(q), d, M.Nominal{}, l, one,
      (%X.split_same(q, Nat.sub(n, 1n)) : Yes(L.all_known(G.tiles_of(d), _)); X.known_of(qs, d, le))))

# THE LEAST GROUND A PRINT NEEDS, as above; the machines are 1+u wide and power
# says whether they use power (z). c: the scan of FloorTouch.limit for 1+j
# machines. Then the box round one copy has at least a tiles, whatever is in it,
# large power nodes included.
law least:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +j: Nat
  for +k: FF.Orb
  for +u: Nat
  for +power: Bool
  for +a: Nat
  for c: T.Clean(T.Job{u, power, 0n, False{}}, 1n+j, a)
  for +z: Yes(alike(G.makers_of(L.recipe_of(q)), 1n+u, power))
  for +sg: Yes(X.single(L.recipe_of(q), k))
  for +one: Yes(V.one_step(L.recipe_of(q)))
  for +ev: Yes(O.even(k))
  for +ck: Yes(FF.clock(k))
  for +y: Yes(needs_more(q, n, k, j))
  for h: L.works(q, d, n)
  Yes(Nat.is_le(a, U.area(d)))

def least(q, d, n, j, k, u, power, a, c, z, sg, one, ev, ck, y, h):
  (+le, kp) = h
  +e = {Nat.sub(n, 1n) : Nat}
  ground(L.split(q, e), d, u, power, j, a, c, (%Equal.sym(G.Recipe, L.recipe_of(L.split(q, e)), L.recipe_of(q), X.split_same(q, e)) : Yes(alike(G.makers_of(_), 1n+u, power)); z), le,
    enough_touched(q, d, n, j, k, sg, one, ev, ck, y, (le, kp)))
