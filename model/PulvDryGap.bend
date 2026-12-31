import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorGround.bend as U
import ./FloorPrint.bend as W
import ./FloorRim.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorStill.bend as F
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./PulvDry.bend as Z
import ./PulvDryEnough.bend as E
import ./PulvDryOut.bend as O
import ./PulvDryPart.bend as C
import ./PulvDryRow.bend as X
import ./PulvDryStart.bend as S
import ./Rate.bend as Rate

# A ROW WITH A CARRYING BLOCK THAT NOTHING REACHES. ts: the tiles of a row; at
# 1 + h a carrying block, beside it machines, the only other carrying block at a,
# far off, and the one inlet leads to a. If a isn't linked to the block at 1 + h,
# it and its two machines are a dry zone (gap_dry). Written from dryGap.src with
# pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def is_k(k: X.Class, w: X.Class) -> Bool:
  match k w:
    case X.Mac{} X.Mac{}:
      True{}
    case X.Car{} X.Car{}:
      True{}
    case X.Non{} X.Non{}:
      True{}
    case _ _:
      False{}

# Tile t is the i-th and stands at o.
def At(+ts: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat) -> Data:
  M.Both({List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, {X.off(e, t) == o : Nat})

def got(+ts: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat, y: At(ts, e, i, t, o)) -> {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}:
  M.fst({List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, {X.off(e, t) == o : Nat}, y)

def put(+ts: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat, y: At(ts, e, i, t, o)) -> {X.off(e, t) == o : Nat}:
  M.snd({List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, {X.off(e, t) == o : Nat}, y)

def Row(+ts: +List<G.Tile>, +e: X.Eye) -> Data:
  M.Both(Yes(X.all_sit(ts, e)), Yes(G.apart(G.shift(ts))))

def row_sit(+ts: +List<G.Tile>, +e: X.Eye, y: Row(ts, e)) -> Yes(X.all_sit(ts, e)):
  M.fst(Yes(X.all_sit(ts, e)), Yes(G.apart(G.shift(ts))), y)

def row_apart(+ts: +List<G.Tile>, +e: X.Eye, y: Row(ts, e)) -> Yes(G.apart(G.shift(ts))):
  M.snd(Yes(X.all_sit(ts, e)), Yes(G.apart(G.shift(ts))), y)

def no_first(a: Bool, b: Bool, y: Yes(Bool.not(a))) -> Yes(Bool.not(Bool.and(a, b))):
  match a:
    case True{}:
      Empty.absurd(Yes(Bool.not(b)), M.clash(y))
    case False{}:
      {==}

def neither(a: Bool, b: Bool, y: Yes(Bool.not(a)), z: Yes(Bool.not(b))) -> Yes(Bool.not(Bool.or(a, b))):
  match a:
    case True{}:
      y
    case False{}:
      z

def ne_turn(+a: Nat, +b: Nat, +y: Yes(Bool.not(Nat.is_eq(a, b)))) -> Yes(Bool.not(Nat.is_eq(b, a))):
  T.not_i(Nat.is_eq(b, a), z => R.not_both(Nat.is_eq(a, b), X.eq_turn(b, a, z), y))

def under(+i: Nat, +j: Nat, y: Yes(Nat.is_lt(i, Nat.add(j, 1n)))) -> Yes(Nat.is_le(i, j)):
  A.succ_le_of_lt(i, 1n+j, (%X.more(j) : Yes(Nat.is_lt(i, _)); y))

def not_next(o: Nat) -> Yes(Bool.not(Nat.is_eq(o, 1n+o))):
  match o:
    case 0n:
      {==}
    case 1n+p:
      not_next(p)

def one_pos(s: Nat, y: {s == 1n : Nat}) -> Yes(Nat.is_lt(0n, s)):
  %Equal.sym(Nat, s, 1n, y) : Yes(Nat.is_lt(0n, _))
  {==}

def app_nil(a: +List<G.Tile>) -> {V.app(a, Nil{}) == a : +List<G.Tile>}:
  match a:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => t <> z, V.app(r, Nil{}), r, app_nil(r))

def split(b: Bool, -r: Data, f: Yes(b) -> r, g: Yes(Bool.not(b)) -> r) -> r:
  match b:
    case True{}:
      f({==})
    case False{}:
      g({==})

def moved_fac(t: G.Tile) -> {V.tile_fac(U.moved(t)) == V.is_fac(G.block_of(t)) : Bool}:
  match t:
    case G.Tile{b, x, y, rot, it, to, ls}:
      {==}

def moved_port(t: G.Tile) -> {L.is_port(G.block_of(U.moved(t))) == L.is_port(G.block_of(t)) : Bool}:
  match t:
    case G.Tile{b, x, y, rot, it, to, ls}:
      {==}

def moved_get(ts: +List<G.Tile>, i: Nat, +t: G.Tile, g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}) -> {List.get(&2, G.Tile, G.shift(ts), i) == Some{U.moved(t)} : Maybe<&2, G.Tile>}:
  match ts i:
    case Nil{} i:
      Empty.absurd({List.get(&2, G.Tile, G.shift(Nil{}), i) == Some{U.moved(t)} : Maybe<&2, G.Tile>}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{t}, g)))
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 0n:
      %S.some_tile(G.Tile{k, x, y, rot, it, to, ls}, t, g) : {Some{U.moved(G.Tile{k, x, y, rot, it, to, ls})} == Some{U.moved(_)} : Maybe<&2, G.Tile>}
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +it, +to, +ls}, +r} 1n+p:
      moved_get(r, p, t, g)

def app_got(a: +List<G.Tile>, +b: +List<G.Tile>, i: Nat, +t: G.Tile, g: {List.get(&2, G.Tile, a, i) == Some{t} : Maybe<&2, G.Tile>}) -> {List.get(&2, G.Tile, V.app(a, b), i) == Some{t} : Maybe<&2, G.Tile>}:
  match a i:
    case Nil{} i:
      Empty.absurd({List.get(&2, G.Tile, b, i) == Some{t} : Maybe<&2, G.Tile>}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{t}, g)))
    case Con{+u, +r} 0n:
      g
    case Con{+u, +r} 1n+p:
      app_got(r, b, p, t, g)

def in_len(ts: +List<G.Tile>, i: Nat, +t: G.Tile, g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}) -> Yes(Nat.is_lt(i, G.tlen(ts))):
  match ts i:
    case Nil{} i:
      Empty.absurd(Yes(Nat.is_lt(i, 0n)), M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{t}, g)))
    case Con{+u, +r} 0n:
      {==}
    case Con{+u, +r} 1n+p:
      in_len(r, p, t, g)

# The tile in the whole site.
def site_got(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat, +y: At(ts, e, i, t, o)) -> {List.get(&2, G.Tile, V.app(G.shift(ts), ex), i) == Some{U.moved(t)} : Maybe<&2, G.Tile>}:
  app_got(G.shift(ts), ex, i, U.moved(t), moved_get(ts, i, t, got(ts, e, i, t, o, y)))

# ---- Squares in the row ----

def far_share(+i: Nat, +j: Nat, +n: Yes(Bool.not(Nat.is_eq(i, j)))) -> Yes(Bool.not(R.share(i, 1n, j, 1n))):
  T.not_i(R.share(i, 1n, j, 1n), +z => R.not_both(Nat.is_eq(i, j),
    (%A.le_antisym(i, j, under(i, j, R.and_l(Nat.is_lt(i, Nat.add(j, 1n)), Nat.is_lt(j, Nat.add(i, 1n)), z)), under(j, i, R.and_r(Nat.is_lt(i, Nat.add(j, 1n)), Nat.is_lt(j, Nat.add(i, 1n)), z))) : Yes(Nat.is_eq(i, _)); A.is_eq_refl(i)), n))

def far_sq(l: Bool, +i: Nat, +j: Nat, +n: Yes(Bool.not(Nat.is_eq(i, j)))) -> Yes(Bool.not(R.meets(T.at_sq(X.cell_at(l, i), 1n), T.at_sq(X.cell_at(l, j), 1n)))):
  match l:
    case True{}:
      no_first(R.share(i, 1n, j, 1n), True{}, far_share(i, j, n))
    case False{}:
      far_share(i, j, n)

def far_tiles(+e: X.Eye, +t: G.Tile, +u: G.Tile, +y: Yes(X.sits(e, t)), +z: Yes(X.sits(e, u)), +n: Yes(Bool.not(Nat.is_eq(X.off(e, t), X.off(e, u))))) -> Yes(Bool.not(R.meets(U.sq(X.box_of(e), t), U.sq(X.box_of(e), u)))):
  +b = {X.box_of(e) : B.Bounds}
  %Equal.sym(R.Sq, U.sq(b, t), T.at_sq(X.cell_at(X.lie(e), X.off(e, t)), 1n), X.at_o(e, t, y)) : Yes(Bool.not(R.meets(_, U.sq(b, u))))
  %Equal.sym(R.Sq, U.sq(b, u), T.at_sq(X.cell_at(X.lie(e), X.off(e, u)), 1n), X.at_o(e, u, z)) : Yes(Bool.not(R.meets(T.at_sq(X.cell_at(X.lie(e), X.off(e, t)), 1n), _)))
  far_sq(X.lie(e), X.off(e, t), X.off(e, u), n)

def on_none(p: Nat, y: Yes(R.on(p, 0n, 0n))) -> Empty:
  match p:
    case 0n:
      M.clash(y)
    case 1n+q:
      M.clash(y)

def on_same(i: Nat, j: Nat, y: Yes(R.on(i, j, 1n))) -> {i == j : Nat}:
  match i j:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, M.clash(y))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, on_none(p, y))
    case 1n++p 1n++q:
      A.succ_cong(p, q, on_same(p, q, y))

def on_self(i: Nat) -> Yes(R.on(i, i, 1n)):
  match i:
    case 0n:
      {==}
    case 1n+p:
      on_self(p)

def cov_same(l: Bool, +i: Nat, +j: Nat, +y: Yes(T.covers(T.at_sq(X.cell_at(l, i), 1n), X.cell_at(l, j)))) -> {j == i : Nat}:
  match l:
    case True{}:
      on_same(j, i, R.and_l(R.on(j, i, 1n), True{}, y))
    case False{}:
      on_same(j, i, y)

def cov_self(l: Bool, +i: Nat) -> Yes(T.covers(T.at_sq(X.cell_at(l, i), 1n), X.cell_at(l, i))):
  match l:
    case True{}:
      R.and_i(R.on(i, i, 1n), True{}, on_self(i), {==})
    case False{}:
      on_self(i)

# The tile that covers x, y stands where x, y is.
def cover_off(+e: X.Eye, +t: G.Tile, +x: Nat, +y: Nat, +a: Nat, +s: Yes(X.sits(e, t)), +c: {Q.cell(X.box_of(e), x, y) == X.cell_at(X.lie(e), a) : T.Cell}, +h: Yes(G.covers(t, x, y))) -> {a == X.off(e, t) : Nat}:
  +b = {X.box_of(e) : B.Bounds}
  cov_same(X.lie(e), X.off(e, t), a, (%c : Yes(T.covers(T.at_sq(X.cell_at(X.lie(e), X.off(e, t)), 1n), _));
    (%X.at_o(e, t, s) : Yes(T.covers(_, Q.cell(b, x, y))); W.tile_covers(b, t, x, y, X.boxed(e, t, s), h))))

def moved_bare(t: G.Tile, +x: Nat, +y: Nat) -> {G.covers(U.moved(t), 4n+x, 4n+y) == G.covers(t, x, y) : Bool}:
  match t:
    case G.Tile{b, tx, ty, rot, it, to, ls}:
      {==}

def not_at(+e: X.Eye, +t: G.Tile, +x: Nat, +y: Nat, +a: Nat, +s: Yes(X.sits(e, t)), +c: {Q.cell(X.box_of(e), x, y) == X.cell_at(X.lie(e), a) : T.Cell}, +n: Yes(Bool.not(Nat.is_eq(a, X.off(e, t))))) -> Yes(Bool.not(G.covers(U.moved(t), 4n+x, 4n+y))):
  %Equal.sym(Bool, G.covers(U.moved(t), 4n+x, 4n+y), G.covers(t, x, y), moved_bare(t, x, y)) : Yes(Bool.not(_))
  T.not_i(G.covers(t, x, y), z => R.not_both(Nat.is_eq(a, X.off(e, t)), (%cover_off(e, t, x, y, a, s, c, z) : Yes(Nat.is_eq(a, _)); A.is_eq_refl(a)), n))

# ---- A machine of the row and what stands outside ----

def of_mac(f: Bool, p: Bool, y: {X.class_of(f, p) == X.Mac{} : X.Class}) -> Yes(f):
  match f p:
    case True{} p:
      {==}
    case False{} True{}:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(X.Class, Bool, z => is_k(z, X.Mac{}), X.Car{}, X.Mac{}, y)))
    case False{} False{}:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(X.Class, Bool, z => is_k(z, X.Mac{}), X.Non{}, X.Mac{}, y)))

def of_car(f: Bool, p: Bool, y: {X.class_of(f, p) == X.Car{} : X.Class}) -> Yes(p):
  match f p:
    case True{} +p:
      Empty.absurd(Yes(p), M.clash(Equal.cong(X.Class, Bool, z => is_k(z, X.Car{}), X.Mac{}, X.Car{}, y)))
    case False{} True{}:
      {==}
    case False{} False{}:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(X.Class, Bool, z => is_k(z, X.Car{}), X.Non{}, X.Car{}, y)))

def of_car2(f: Bool, p: Bool, y: {X.class_of(f, p) == X.Car{} : X.Class}) -> Yes(Bool.not(f)):
  match f:
    case True{}:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(X.Class, Bool, z => is_k(z, X.Car{}), X.Mac{}, X.Car{}, y)))
    case False{}:
      {==}

def port_go(b: G.Block, p: Yes(L.is_port(b))) -> {X.class_of(V.is_fac(b), L.is_port(b)) == X.Car{} : X.Class}:
  match b:
    case G.Factory{+mk}:
      Empty.absurd({X.class_of(V.is_fac(G.Factory{mk}), L.is_port(G.Factory{mk})) == X.Car{} : X.Class}, M.clash(p))
    case G.Node{}:
      Empty.absurd({X.class_of(V.is_fac(G.Node{}), L.is_port(G.Node{})) == X.Car{} : X.Class}, M.clash(p))
    case G.Large{}:
      Empty.absurd({X.class_of(V.is_fac(G.Large{}), L.is_port(G.Large{})) == X.Car{} : X.Class}, M.clash(p))
    case G.Void{}:
      Empty.absurd({X.class_of(V.is_fac(G.Void{}), L.is_port(G.Void{})) == X.Car{} : X.Class}, M.clash(p))
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}

def kind_fac(+t: G.Tile, y: {X.kind(t) == X.Mac{} : X.Class}) -> Yes(V.is_fac(G.block_of(t))):
  of_mac(V.is_fac(G.block_of(t)), L.is_port(G.block_of(t)), y)

def kind_car(+t: G.Tile, y: {X.kind(t) == X.Car{} : X.Class}) -> Yes(L.is_port(G.block_of(t))):
  of_car(V.is_fac(G.block_of(t)), L.is_port(G.block_of(t)), y)

def car_fac(+t: G.Tile, y: {X.kind(t) == X.Car{} : X.Class}) -> Yes(Bool.not(V.is_fac(G.block_of(t)))):
  of_car2(V.is_fac(G.block_of(t)), L.is_port(G.block_of(t)), y)

def port_car(+t: G.Tile, +p: Yes(L.is_port(G.block_of(t)))) -> {X.kind(t) == X.Car{} : X.Class}:
  port_go(G.block_of(t), p)

def clear_more(yes: Bool, +q: R.Sq, +r: +List<R.Sq>, +t: R.Sq, f: Yes(yes) -> Yes(Bool.not(R.meets(t, q))), +y: Yes(R.clear(r, t))) -> Yes(R.clear(U.add_if(yes, q, r), t)):
  match yes:
    case True{}:
      R.and_i(Bool.not(R.meets(t, q)), R.clear(r, t), f({==}), y)
    case False{}:
      y

# A tile isn't both a machine and a carrying block.
def two_kinds(+t: G.Tile, +f: Yes(V.is_fac(G.block_of(t))), +p: Yes(L.is_port(G.block_of(t)))) -> Empty:
  R.not_both(V.is_fac(G.block_of(t)), f, car_fac(t, port_car(t, p)))

def other_kind(+ts: +List<G.Tile>, +i: Nat, +j: Nat, +t: G.Tile, +u: G.Tile, +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, +h: {List.get(&2, G.Tile, ts, j) == Some{u} : Maybe<&2, G.Tile>}, +e: {i == j : Nat}, +f: Yes(V.is_fac(G.block_of(t))), +p: Yes(L.is_port(G.block_of(u)))) -> Empty:
  two_kinds(t, f, (%Equal.sym(G.Tile, t, u, S.some_tile(t, u, Equal.trans(Maybe<&2, G.Tile>, Some{t}, List.get(&2, G.Tile, ts, i), Some{u}, Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ts, i), Some{t}, g),
    (%Equal.sym(Nat, i, j, e) : {List.get(&2, G.Tile, ts, _) == Some{u} : Maybe<&2, G.Tile>}; h)))) : Yes(L.is_port(G.block_of(_))); p))

# The carrying blocks of the row don't overlap the machine t.
def ports_clear(qs: +List<G.Tile>, +j: Nat, +ts: +List<G.Tile>, +ps: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat, +w: Row(ts, e), +y: At(ts, e, i, t, o), +f: Yes(V.is_fac(G.block_of(t))), +d: {V.tdrop(j, ts) == qs : +List<G.Tile>}) -> Yes(R.clear(U.picked(qs, U.Ports{}, ps, X.box_of(e)), U.sq(X.box_of(e), t))):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +b = {X.box_of(e) : B.Bounds}
      +g = {V.tdrop_get(j, ts, u, r, d) : {List.get(&2, G.Tile, ts, j) == Some{u} : Maybe<&2, G.Tile>}}
      +g0 = {got(ts, e, i, t, o, y) : {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}}
      +s = {row_sit(ts, e, w) : Yes(X.all_sit(ts, e))}
      clear_more(L.is_port(G.block_of(u)), U.sq(b, u), U.picked(r, U.Ports{}, ps, b), U.sq(b, t),
        +p => far_tiles(e, t, u, X.sits_at(ts, i, e, t, g0, s), X.sits_at(ts, j, e, u, g, s), T.not_i(Nat.is_eq(X.off(e, t), X.off(e, u)),
          z => other_kind(ts, i, j, t, u, g0, g, X.one_place(ts, i, j, e, t, u, g0, g, s, row_apart(ts, e, w), A.eq_of_is_eq(X.off(e, t), X.off(e, u), z)), f, p))),
        ports_clear(r, 1n+j, ts, ps, e, i, t, o, w, y, f, V.tdrop_next(j, ts, u, r, d)))

# What is known of the site of a row.
def Site(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +e: X.Eye) -> Data:
  M.Both(Yes(W.in_gates(ins, X.box_of(e), U.picked(ts, U.Ports{}, ts, X.box_of(e)))), Yes(W.out_gates(outs, X.box_of(e), U.picked(ts, U.Ports{}, ts, X.box_of(e)))))

# NOTHING OUTSIDE TOUCHES A MACHINE.
def mac_clear(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat, +w: Row(ts, e), +v: Site(ts, ins, outs, e), +y: At(ts, e, i, t, o), +f: Yes(V.is_fac(G.block_of(t)))) -> Yes(V.clear(V.around(ins, outs, G.shift(ts)), U.moved(t))):
  +b = {X.box_of(e) : B.Bounds}
  +os = {U.picked(ts, U.Ports{}, ts, b) : +List<R.Sq>}
  +s = {X.sits_at(ts, i, e, t, got(ts, e, i, t, o, y), row_sit(ts, e, w)) : Yes(X.sits(e, t))}
  W.around_clear(ins, outs, G.shift(ts), b, os, t, X.boxed(e, t, s), one_pos(U.tile_side(t), X.sized(e, t, s)), ports_clear(ts, 0n, ts, ts, e, i, t, o, w, y, f, {==}),
    M.fst(Yes(W.in_gates(ins, b, os)), Yes(W.out_gates(outs, b, os)), v), M.snd(Yes(W.in_gates(ins, b, os)), Yes(W.out_gates(outs, b, os)), v))

# ---- The tiles of the row ----

# The only carrying blocks stand at k and a.
def only_two(ts: +List<G.Tile>, +e: X.Eye, +k: Nat, +a: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(Bool.or(Bool.not(L.is_port(G.block_of(t))), Bool.or(Nat.is_eq(X.off(e, t), k), Nat.is_eq(X.off(e, t), a))), only_two(r, e, k, a))

# a is far from h, 1 + h and 2 + h.
def away(+h: Nat, +a: Nat) -> Bool:
  Bool.and(Bool.not(X.nigh(a, h)), Bool.and(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)))))

# A tile that isn't a bridge has no link.
def no_span(b: G.Block, +c: G.Block, y: Yes(Bool.not(L.is_port(b)))) -> {G.same_span(b, c) == False{} : Bool}:
  match b:
    case G.Factory{mk}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Void{}:
      {==}
    case G.Conveyor{}:
      Empty.absurd({G.same_span(G.Conveyor{}, c) == False{} : Bool}, M.clash(y))
    case G.Titanium{}:
      Empty.absurd({G.same_span(G.Titanium{}, c) == False{} : Bool}, M.clash(y))
    case G.Armored{}:
      Empty.absurd({G.same_span(G.Armored{}, c) == False{} : Bool}, M.clash(y))
    case G.Plastanium{}:
      Empty.absurd({G.same_span(G.Plastanium{}, c) == False{} : Bool}, M.clash(y))
    case G.Junction{}:
      Empty.absurd({G.same_span(G.Junction{}, c) == False{} : Bool}, M.clash(y))
    case G.Bridge{}:
      Empty.absurd({G.same_span(G.Bridge{}, c) == False{} : Bool}, M.clash(y))
    case G.Phase{}:
      Empty.absurd({G.same_span(G.Phase{}, c) == False{} : Bool}, M.clash(y))
    case G.Sorter{}:
      Empty.absurd({G.same_span(G.Sorter{}, c) == False{} : Bool}, M.clash(y))
    case G.Inverted{}:
      Empty.absurd({G.same_span(G.Inverted{}, c) == False{} : Bool}, M.clash(y))
    case G.Router{}:
      Empty.absurd({G.same_span(G.Router{}, c) == False{} : Bool}, M.clash(y))
    case G.Distributor{}:
      Empty.absurd({G.same_span(G.Distributor{}, c) == False{} : Bool}, M.clash(y))
    case G.Overflow{}:
      Empty.absurd({G.same_span(G.Overflow{}, c) == False{} : Bool}, M.clash(y))
    case G.Underflow{}:
      Empty.absurd({G.same_span(G.Underflow{}, c) == False{} : Bool}, M.clash(y))
    case G.Unloader{}:
      Empty.absurd({G.same_span(G.Unloader{}, c) == False{} : Bool}, M.clash(y))
    case G.Driver{}:
      Empty.absurd({G.same_span(G.Driver{}, c) == False{} : Bool}, M.clash(y))

def hit_none(s: Maybe<&2, G.Spot>, +b: G.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +k: Nat, +n: Yes(Bool.not(L.is_port(b)))) -> Yes(V.way_ok(G.link_hit(s, b, x, y, tx, ty), k)):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+j, G.Tile{+qb, +qx, +qy, qrot, qitem, +qto, qlinks}}}:
      %Equal.sym(Bool, G.same_span(b, qb), False{}, no_span(b, qb, n)) : Yes(V.way_ok(B.way_or(_ && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
        ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), G.reach(b)) &&
        (Nat.is_le(B.dist(y, ty), G.reach(b)) && Bool.not(B.points_at(qto, x, y))))))), B.Way{j, B.link_dir(x, y, tx, ty)}), k))
      {==}

def plain_link(+ps: +List<G.Tile>, t: G.Tile, +k: Nat, +n: Yes(Bool.not(L.is_port(G.block_of(t))))) -> Yes(V.way_ok(G.link_way(ps, t), k)):
  match t:
    case G.Tile{+b, +x, +y, rot, item, to, links}:
      match to:
        case None{}:
          {==}
        case Some{Game.Link{+tx, +ty}}:
          hit_none(G.find(ps, 0n, tx, ty), b, x, y, tx, ty, k, n)

def fac_way(+ps: +List<G.Tile>, +t: G.Tile, +k: Nat, +tk: G.Tile, +g: {List.get(&2, G.Tile, ps, k) == Some{tk} : Maybe<&2, G.Tile>}, +f: Yes(V.tile_fac(tk))) -> Yes(V.way_ok(G.link_way(ps, t), k)):
  V.link_ok(ps, t, k, V.at_fac(ps, k, tk, g, f))

def off_go(p: Bool, +m: Bool, f: Yes(p) -> Yes(m)) -> Yes(Bool.or(Bool.not(p), m)):
  match p:
    case True{}:
      f({==})
    case False{}:
      {==}

# t hands nothing to k: no link to k, and it carries nothing or doesn't touch it.
def one_of(+t: G.Tile, +ps: +List<G.Tile>, +k: Nat, +tk: G.Tile, +w: Yes(V.way_ok(G.link_way(ps, t), k)), f: Yes(L.is_port(G.block_of(t))) -> Yes(V.misses(t, tk))) -> Yes(C.one(t, ps, k, tk)):
  +o = {V.off_tile(t, tk) : Bool}
  +r = {Bool.or(C.points_off(t, tk), C.linked(t, ps)) : Bool}
  R.and_i(V.way_ok(G.link_way(ps, t), k), Bool.or(o, r), w, T.or_l(o, r, off_go(L.is_port(G.block_of(t)), V.misses(t, tk), f)))

def port_at(ts: +List<G.Tile>, j: Nat, +e: X.Eye, +k: Nat, +a: Nat, +t: G.Tile, g: {List.get(&2, G.Tile, ts, j) == Some{t} : Maybe<&2, G.Tile>}, +y: Yes(only_two(ts, e, k, a)), +p: Yes(L.is_port(G.block_of(t)))) -> Yes(Bool.or(Nat.is_eq(X.off(e, t), k), Nat.is_eq(X.off(e, t), a))):
  match ts j:
    case Nil{} j:
      Empty.absurd(Yes(Bool.or(Nat.is_eq(X.off(e, t), k), Nat.is_eq(X.off(e, t), a))), M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => S.has_tile(z), None{}, Some{t}, g)))
    case Con{+u, +r} 0n:
      +q = {Bool.or(Nat.is_eq(X.off(e, u), k), Nat.is_eq(X.off(e, u), a)) : Bool}
      +n = {Bool.not(L.is_port(G.block_of(u))) : Bool}
      +ut = {S.some_tile(u, t, g) : {u == t : G.Tile}}
      %ut : Yes(Bool.or(Nat.is_eq(X.off(e, _), k), Nat.is_eq(X.off(e, _), a)))
      T.or_no(n, q, R.and_l(Bool.or(n, q), only_two(r, e, k, a), y), T.twice_not(L.is_port(G.block_of(u)), (%Equal.sym(G.Tile, u, t, ut) : Yes(L.is_port(G.block_of(_))); p)))
    case Con{+u, +r} 1n+p2:
      port_at(r, p2, e, k, a, t, g, R.and_r(Bool.or(Bool.not(L.is_port(G.block_of(u))), Bool.or(Nat.is_eq(X.off(e, u), k), Nat.is_eq(X.off(e, u), a))), only_two(r, e, k, a), y), p)

# A carrying block of the row that isn't at 1 + h stands at a, so it misses the place o.
def port_far(+ts: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +i: Nat, +t: G.Tile, +j: Nat, +u: G.Tile, +o: Nat, +w: Row(ts, e), +n2: Yes(only_two(ts, e, 1n+h, a)), +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, +n: Yes(Bool.not(Nat.is_eq(X.off(e, t), 1n+h))), +y: At(ts, e, j, u, o), +f: Yes(Bool.not(X.nigh(a, o))), +p: Yes(L.is_port(G.block_of(U.moved(t))))) -> Yes(V.misses(U.moved(t), U.moved(u))):
  +s = {row_sit(ts, e, w) : Yes(X.all_sit(ts, e))}
  +oa = {A.eq_of_is_eq(X.off(e, t), a, T.or_no(Nat.is_eq(X.off(e, t), 1n+h), Nat.is_eq(X.off(e, t), a), port_at(ts, i, e, 1n+h, a, t, g, n2, (%moved_port(t) : Yes(_); p)), n)) : {X.off(e, t) == a : Nat}}
  X.far_misses(e, t, u, X.sits_at(ts, i, e, t, g, s), X.sits_at(ts, j, e, u, got(ts, e, j, u, o, y), s),
    (%Equal.sym(Nat, X.off(e, t), a, oa) : Yes(Bool.not(X.nigh(_, X.off(e, u)))); (%Equal.sym(Nat, X.off(e, u), o, put(ts, e, j, u, o, y)) : Yes(Bool.not(X.nigh(a, _))); f)))

# ---- The zone's own tiles ----

def self_place(+k: Nat) -> Yes(Bool.not(F.off(k, Some{k}))):
  T.twice_not(Nat.is_eq(k, k), A.is_eq_refl(k))

def in_left(+h: Nat, +p: Nat, +q: Nat, +bs: +List<Nat>) -> Yes(Bool.not(Z.off_two(Z.Zone{h, p, q, bs}, Some{p}))):
  no_first(F.off(p, Some{p}), F.off(q, Some{p}), self_place(p))

def in_right(+h: Nat, +p: Nat, +q: Nat, +bs: +List<Nat>) -> Yes(Bool.not(Z.off_two(Z.Zone{h, p, q, bs}, Some{q}))):
  O.and_not(F.off(p, Some{q}), F.off(q, Some{q}), self_place(q))

def in_two(+zo: Z.Zone, +i: Nat, +y: Yes(Bool.not(Z.off_two(zo, Some{i})))) -> Yes(Bool.not(Z.off(zo, Some{i}))):
  no_first(Z.off_two(zo, Some{i}), Z.off_hub(zo, Some{i}), y)

def in_hub(+h: Nat, +p: Nat, +q: Nat, +bs: +List<Nat>) -> Yes(Bool.not(Z.off(Z.Zone{h, p, q, bs}, Some{h}))):
  O.and_not(Z.off_two(Z.Zone{h, p, q, bs}, Some{h}), Z.off_hub(Z.Zone{h, p, q, bs}, Some{h}), self_place(h))

# Both conditions on the tile t at i.
def both_ok(+t: G.Tile, +i: Nat, +ps: +List<G.Tile>, +zo: Z.Zone, +u: S.Trio) -> Bool:
  Bool.and(S.tile_ok(t, i, ps, zo, u), S.side_ok(t, i, zo, S.hub_tile(u)))

def zone_ok(+t: G.Tile, +i: Nat, +ps: +List<G.Tile>, +zo: Z.Zone, u: S.Trio, +y: Yes(Bool.not(Z.off(zo, Some{i}))), z: Yes(S.side_ok(t, i, zo, S.hub_tile(u)))) -> Yes(both_ok(t, i, ps, zo, u)):
  match u:
    case S.Trio{+th, +tp, +tq}:
      R.and_i(S.tile_ok(t, i, ps, zo, S.Trio{th, tp, tq}), S.side_ok(t, i, zo, th), T.or_l(Bool.not(Z.off(zo, Some{i})),
        Bool.and(Bool.and(Bool.and(C.one(t, ps, Z.left_of(zo), tp), C.one(t, ps, Z.right_of(zo), tq)), C.one(t, ps, Z.hub_of(zo), th)), Bool.or(Bool.not(V.tile_fac(t)), V.misses(t, th))), y), z)

def mac_side(+t: G.Tile, +i: Nat, +zo: Z.Zone, +th: G.Tile, +f: Yes(V.tile_fac(t)), +y: Yes(Bool.not(Z.off_two(zo, Some{i})))) -> Yes(S.side_ok(t, i, zo, th)):
  T.or_r(V.misses(th, t), S.by_hub(V.tile_fac(t), t, i, zo), (%Equal.sym(Bool, V.tile_fac(t), True{}, f) : Yes(S.by_hub(_, t, i, zo)); y))

def Same(+ts: +List<G.Tile>, +i: Nat, +t: G.Tile, +j: Nat, +u: G.Tile) -> Data:
  M.Both({j == i : Nat}, {u == t : G.Tile})

# The tile at the place of u is u.
def same_at(+ts: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +j: Nat, +u: G.Tile, +o: Nat, +w: Row(ts, e), +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, +y: At(ts, e, j, u, o), +z: Yes(Nat.is_eq(X.off(e, t), o))) -> Same(ts, i, t, j, u):
  +gu = {got(ts, e, j, u, o, y) : {List.get(&2, G.Tile, ts, j) == Some{u} : Maybe<&2, G.Tile>}}
  +ij = {X.one_place(ts, j, i, e, u, t, gu, g, row_sit(ts, e, w), row_apart(ts, e, w), Equal.trans(Nat, X.off(e, u), o, X.off(e, t), put(ts, e, j, u, o, y), Equal.sym(Nat, X.off(e, t), o, A.eq_of_is_eq(X.off(e, t), o, z)))) : {j == i : Nat}}
  (ij, S.some_tile(u, t, Equal.trans(Maybe<&2, G.Tile>, Some{u}, List.get(&2, G.Tile, ts, j), Some{t}, Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ts, j), Some{u}, gu), (%Equal.sym(Nat, j, i, ij) : {List.get(&2, G.Tile, ts, _) == Some{t} : Maybe<&2, G.Tile>}; g))))

def carry(+ts: +List<G.Tile>, +i: Nat, +t: G.Tile, +j: Nat, +u: G.Tile, +ps: +List<G.Tile>, +zo: Z.Zone, +r: S.Trio, +s: Same(ts, i, t, j, u), y: Yes(both_ok(U.moved(u), j, ps, zo, r))) -> Yes(both_ok(U.moved(t), i, ps, zo, r)):
  %M.fst({j == i : Nat}, {u == t : G.Tile}, s) : Yes(both_ok(U.moved(t), _, ps, zo, r))
  %M.snd({j == i : Nat}, {u == t : G.Tile}, s) : Yes(both_ok(U.moved(_), j, ps, zo, r))
  y

# Beside 1 + h are only h and 2 + h.
def not_nigh(+o: Nat, +h: Nat, +a: Yes(Bool.not(Nat.is_eq(o, h))), +b: Yes(Bool.not(Nat.is_eq(o, 2n+h)))) -> Yes(Bool.not(X.nigh(o, 1n+h))):
  neither(Nat.is_eq(o, 2n+h), Nat.is_eq(h, o), b, T.not_i(Nat.is_eq(h, o), z => R.not_both(Nat.is_eq(o, h), X.eq_turn(h, o, z), a)))

def nigh_turn(+i: Nat, +j: Nat, +y: Yes(Bool.not(X.nigh(i, j)))) -> Yes(Bool.not(X.nigh(j, i))):
  T.not_i(X.nigh(j, i), z => R.not_both(X.nigh(i, j), T.either(Nat.is_eq(j, 1n+i), Nat.is_eq(i, 1n+j), Yes(X.nigh(i, j)), z,
    a => T.or_r(Nat.is_eq(i, 1n+j), Nat.is_eq(j, 1n+i), a), a => T.or_l(Nat.is_eq(i, 1n+j), Nat.is_eq(j, 1n+i), a)), y))


# All that is known of the row: see the names.
def Known(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile) -> Data:
  M.Both(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)),
    Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))))

def k_row(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> Row(ts, e):
  M.fst(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a))), M.fst(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k))

def k_only(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> Yes(only_two(ts, e, 1n+h, a)):
  R.and_l(only_two(ts, e, 1n+h, a), away(h, a), M.snd(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a))), M.fst(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k)))

def k_away(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> Yes(away(h, a)):
  R.and_r(only_two(ts, e, 1n+h, a), away(h, a), M.snd(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a))), M.fst(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k)))

def k_h(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> At(ts, e, ih, th, 1n+h):
  M.fst(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a), M.fst(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq)))))), M.snd(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k)))

def k_a(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> At(ts, e, ia, ta, a):
  M.snd(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a), M.fst(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq)))))), M.snd(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k)))

def k_p(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> At(ts, e, ip, tp, h):
  M.fst(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h), M.fst(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))), M.snd(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq)))))), M.snd(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k))))

def k_q(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> At(ts, e, iq, tq, 2n+h):
  M.snd(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h), M.fst(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))), M.snd(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq)))))), M.snd(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k))))

def k_kinds(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))):
  M.snd(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))), M.snd(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq)))))), M.snd(M.Both(Row(ts, e), Yes(Bool.and(only_two(ts, e, 1n+h, a), away(h, a)))), M.Both(M.Both(At(ts, e, ih, th, 1n+h), At(ts, e, ia, ta, a)), M.Both(M.Both(At(ts, e, ip, tp, h), At(ts, e, iq, tq, 2n+h)), Yes(Bool.and(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))))))), k)))

def f_h(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> Yes(L.is_port(G.block_of(th))):
  R.and_l(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta)), R.and_l(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))), k_kinds(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)))

def f_p(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> Yes(V.tile_fac(U.moved(tp))):
  %Equal.sym(Bool, V.tile_fac(U.moved(tp)), V.is_fac(G.block_of(tp)), moved_fac(tp)) : Yes(_)
  R.and_l(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq)), R.and_r(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))), k_kinds(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)))

def f_q(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta)) -> Yes(V.tile_fac(U.moved(tq))):
  %Equal.sym(Bool, V.tile_fac(U.moved(tq)), V.is_fac(G.block_of(tq)), moved_fac(tq)) : Yes(_)
  R.and_r(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq)), R.and_r(Bool.and(L.is_port(G.block_of(th)), L.is_port(G.block_of(ta))), Bool.and(V.is_fac(G.block_of(tp)), V.is_fac(G.block_of(tq))), k_kinds(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)))

# A tile of the row that isn't at 1 + h hands nothing to the machine at h.
def one_left(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +i: Nat, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, +n: Yes(Bool.not(Nat.is_eq(X.off(e, t), 1n+h)))) -> Yes(C.one(U.moved(t), V.app(G.shift(ts), ex), ip, U.moved(tp))):
  +y = {k_p(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ip, tp, h)}
  one_of(U.moved(t), V.app(G.shift(ts), ex), ip, U.moved(tp), fac_way(V.app(G.shift(ts), ex), U.moved(t), ip, U.moved(tp), site_got(ts, ex, e, ip, tp, h, y), f_p(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)),
    +p => port_far(ts, e, h, a, i, t, ip, tp, h, k_row(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), k_only(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), g, n, y, R.and_l(Bool.not(X.nigh(a, h)), Bool.and(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)))), k_away(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)), p))

def one_right(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +i: Nat, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, +n: Yes(Bool.not(Nat.is_eq(X.off(e, t), 1n+h)))) -> Yes(C.one(U.moved(t), V.app(G.shift(ts), ex), iq, U.moved(tq))):
  +y = {k_q(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, iq, tq, 2n+h)}
  one_of(U.moved(t), V.app(G.shift(ts), ex), iq, U.moved(tq), fac_way(V.app(G.shift(ts), ex), U.moved(t), iq, U.moved(tq), site_got(ts, ex, e, iq, tq, 2n+h, y), f_q(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)),
    +p => port_far(ts, e, h, a, i, t, iq, tq, 2n+h, k_row(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), k_only(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), g, n, y, R.and_l(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)), R.and_r(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h))), R.and_r(Bool.not(X.nigh(a, h)), Bool.and(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)))), k_away(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)))), p))

# No link from a to 1 + h.
def one_hub(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +nl: Yes(V.way_ok(G.link_way(V.app(G.shift(ts), ex), U.moved(ta)), ih)), +i: Nat, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}, +n: Yes(Bool.not(Nat.is_eq(X.off(e, t), 1n+h)))) -> Yes(C.one(U.moved(t), V.app(G.shift(ts), ex), ih, U.moved(th))):
  +y = {k_h(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ih, th, 1n+h)}
  +m = {U.moved(t) : G.Tile}
  one_of(m, V.app(G.shift(ts), ex), ih, U.moved(th),
    split(L.is_port(G.block_of(m)), Yes(V.way_ok(G.link_way(V.app(G.shift(ts), ex), m), ih)),
      +p => (%M.snd({ia == i : Nat}, {ta == t : G.Tile}, same_at(ts, e, i, t, ia, ta, a, k_row(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), g, k_a(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k),
          T.or_no(Nat.is_eq(X.off(e, t), 1n+h), Nat.is_eq(X.off(e, t), a), port_at(ts, i, e, 1n+h, a, t, g, k_only(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), (%moved_port(t) : Yes(_); p)), n))) : Yes(V.way_ok(G.link_way(V.app(G.shift(ts), ex), U.moved(_)), ih)); nl),
      +p => plain_link(V.app(G.shift(ts), ex), m, ih, p)),
    +p => port_far(ts, e, h, a, i, t, ih, th, 1n+h, k_row(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), k_only(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), g, n, y, R.and_l(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h))), R.and_r(Bool.not(X.nigh(a, h)), Bool.and(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)))), k_away(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k))), p))

# A tile of the row away from the zone.
def far_ok(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +bs: +List<Nat>, +k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +nl: Yes(V.way_ok(G.link_way(V.app(G.shift(ts), ex), U.moved(ta)), ih)), +i: Nat, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>},
  +n0: Yes(Bool.not(Nat.is_eq(X.off(e, t), h))), +n1: Yes(Bool.not(Nat.is_eq(X.off(e, t), 1n+h))), +n2: Yes(Bool.not(Nat.is_eq(X.off(e, t), 2n+h)))) -> Yes(both_ok(U.moved(t), i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)})):
  +m = {U.moved(t) : G.Tile}
  +yh = {k_h(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ih, th, 1n+h)}
  +s = {row_sit(ts, e, k_row(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)) : Yes(X.all_sit(ts, e))}
  +st = {X.sits_at(ts, i, e, t, g, s) : Yes(X.sits(e, t))}
  +sh = {X.sits_at(ts, ih, e, th, got(ts, e, ih, th, 1n+h, yh), s) : Yes(X.sits(e, th))}
  +ng = {(%Equal.sym(Nat, X.off(e, th), 1n+h, put(ts, e, ih, th, 1n+h, yh)) : Yes(Bool.not(X.nigh(X.off(e, t), _))); not_nigh(X.off(e, t), h, n0, n2)) : Yes(Bool.not(X.nigh(X.off(e, t), X.off(e, th))))}
  +c1 = {C.one(m, V.app(G.shift(ts), ex), ip, U.moved(tp)) : Bool}
  +c2 = {C.one(m, V.app(G.shift(ts), ex), iq, U.moved(tq)) : Bool}
  +c3 = {C.one(m, V.app(G.shift(ts), ex), ih, U.moved(th)) : Bool}
  +c4 = {Bool.or(Bool.not(V.tile_fac(m)), V.misses(m, U.moved(th))) : Bool}
  +zo = {Z.Zone{ih, ip, iq, bs} : Z.Zone}
  R.and_i(S.tile_ok(m, i, V.app(G.shift(ts), ex), zo, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}), S.side_ok(m, i, zo, U.moved(th)),
    T.or_r(Bool.not(Z.off(zo, Some{i})), Bool.and(Bool.and(Bool.and(c1, c2), c3), c4), R.and_i(Bool.and(Bool.and(c1, c2), c3), c4,
      R.and_i(Bool.and(c1, c2), c3, R.and_i(c1, c2, one_left(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k, i, t, g, n1), one_right(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k, i, t, g, n1)), one_hub(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k, nl, i, t, g, n1)),
      T.or_r(Bool.not(V.tile_fac(m)), V.misses(m, U.moved(th)), X.far_misses(e, t, th, st, sh, ng)))),
    T.or_l(V.misses(U.moved(th), m), S.by_hub(V.tile_fac(m), m, i, zo), X.far_misses(e, th, t, sh, st, nigh_turn(X.off(e, t), X.off(e, th), ng))))

def self_far(+o: Nat) -> Yes(Bool.not(X.nigh(o, o))):
  neither(Nat.is_eq(o, 1n+o), Nat.is_eq(o, 1n+o), not_next(o), not_next(o))

def self_miss(+e: X.Eye, +t: G.Tile, +s: Yes(X.sits(e, t))) -> Yes(V.misses(U.moved(t), U.moved(t))):
  X.far_misses(e, t, t, s, s, self_far(X.off(e, t)))

# EVERY TILE OF THE ROW.
def tile_case(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +bs: +List<Nat>, +k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +nl: Yes(V.way_ok(G.link_way(V.app(G.shift(ts), ex), U.moved(ta)), ih)), +i: Nat, +t: G.Tile, +g: {List.get(&2, G.Tile, ts, i) == Some{t} : Maybe<&2, G.Tile>}) -> Yes(both_ok(U.moved(t), i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)})):
  +w = {k_row(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : Row(ts, e)}
  +o = {X.off(e, t) : Nat}
  split(Nat.is_eq(o, h), Yes(both_ok(U.moved(t), i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)})),
    +z => carry(ts, i, t, ip, tp, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}, same_at(ts, e, i, t, ip, tp, h, w, g, k_p(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), z),
      zone_ok(U.moved(tp), ip, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}, in_two(Z.Zone{ih, ip, iq, bs}, ip, in_left(ih, ip, iq, bs)), mac_side(U.moved(tp), ip, Z.Zone{ih, ip, iq, bs}, U.moved(th), f_p(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), in_left(ih, ip, iq, bs)))),
    +n0 => split(Nat.is_eq(o, 2n+h), Yes(both_ok(U.moved(t), i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)})),
      +z => carry(ts, i, t, iq, tq, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}, same_at(ts, e, i, t, iq, tq, 2n+h, w, g, k_q(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), z),
        zone_ok(U.moved(tq), iq, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}, in_two(Z.Zone{ih, ip, iq, bs}, iq, in_right(ih, ip, iq, bs)), mac_side(U.moved(tq), iq, Z.Zone{ih, ip, iq, bs}, U.moved(th), f_q(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), in_right(ih, ip, iq, bs)))),
      +n2 => split(Nat.is_eq(o, 1n+h), Yes(both_ok(U.moved(t), i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)})),
        +z => carry(ts, i, t, ih, th, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}, same_at(ts, e, i, t, ih, th, 1n+h, w, g, k_h(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k), z),
          zone_ok(U.moved(th), ih, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}, in_hub(ih, ip, iq, bs), T.or_l(V.misses(U.moved(th), U.moved(th)), S.by_hub(V.tile_fac(U.moved(th)), U.moved(th), ih, Z.Zone{ih, ip, iq, bs}),
            self_miss(e, th, X.sits_at(ts, ih, e, th, got(ts, e, ih, th, 1n+h, k_h(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)), row_sit(ts, e, w)))))),
        +n1 => far_ok(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, bs, k, nl, i, t, g, n0, n1, n2))))

def row_ok(qs: +List<G.Tile>, +i: Nat, +ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +bs: +List<Nat>, +k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +nl: Yes(V.way_ok(G.link_way(V.app(G.shift(ts), ex), U.moved(ta)), ih)), +d: {V.tdrop(i, ts) == qs : +List<G.Tile>}, f: @+j:Nat -> Yes(S.tiles_ok(ex, j, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}))) -> Yes(S.tiles_ok(V.app(G.shift(qs), ex), i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)})):
  match qs:
    case Nil{}:
      f(i)
    case Con{G.Tile{+bk, +x, +y, +rot, +it, +to, +ls}, +r}:
      +t = {G.Tile{bk, x, y, rot, it, to, ls} : G.Tile}
      R.and_i(both_ok(U.moved(t), i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}), S.tiles_ok(V.app(G.shift(r), ex), 1n+i, V.app(G.shift(ts), ex), Z.Zone{ih, ip, iq, bs}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}), tile_case(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, bs, k, nl, i, t, V.tdrop_get(i, ts, t, r, d)),
        row_ok(r, 1n+i, ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, bs, k, nl, V.tdrop_next(i, ts, t, r, d), f))

# ---- What stands outside ----

def one_clear(+t: G.Tile, +ps: +List<G.Tile>, +k: Nat, +tk: G.Tile, +w: Yes(V.way_ok(G.link_way(ps, t), k)), +y: Yes(V.off_tile(t, tk))) -> Yes(C.one(t, ps, k, tk)):
  R.and_i(V.way_ok(G.link_way(ps, t), k), Bool.or(V.off_tile(t, tk), Bool.or(C.points_off(t, tk), C.linked(t, ps))), w, T.or_l(V.off_tile(t, tk), Bool.or(C.points_off(t, tk), C.linked(t, ps)), y))

def one_aside(+t: G.Tile, +ps: +List<G.Tile>, +k: Nat, +tk: G.Tile, +w: Yes(V.way_ok(G.link_way(ps, t), k)), +y: Yes(Bool.or(V.off_tile(t, tk), C.points_off(t, tk)))) -> Yes(C.one(t, ps, k, tk)):
  +a = {V.off_tile(t, tk) : Bool}
  +b = {C.points_off(t, tk) : Bool}
  +c = {C.linked(t, ps) : Bool}
  R.and_i(V.way_ok(G.link_way(ps, t), k), Bool.or(a, Bool.or(b, c)), w, T.either(a, b, Yes(Bool.or(a, Bool.or(b, c))), y, z => T.or_l(a, Bool.or(b, c), z), z => T.or_r(a, Bool.or(b, c), T.or_l(b, c, z))))

def flat_by(fc: Bool, +t: G.Tile, +j: Nat, +zo: Z.Zone, y: Yes(Bool.not(fc)), z: Yes(Bool.not(G.tray_tile(Some{t})))) -> Yes(S.by_hub(fc, t, j, zo)):
  match fc:
    case True{}:
      Empty.absurd(Yes(S.by_hub(True{}, t, j, zo)), M.clash(y))
    case False{}:
      z

# A tile outside: no machine, no plastanium conveyor, clear of the zone.
def out_ok(es: +List<G.Tile>, +j: Nat, +ps: +List<G.Tile>, +zo: Z.Zone, +mh: G.Tile, +mp: G.Tile, +mq: G.Tile, +gp: {List.get(&2, G.Tile, ps, Z.left_of(zo)) == Some{mp} : Maybe<&2, G.Tile>}, +gq: {List.get(&2, G.Tile, ps, Z.right_of(zo)) == Some{mq} : Maybe<&2, G.Tile>}, +fp: Yes(V.tile_fac(mp)), +fq: Yes(V.tile_fac(mq)),
  +cp: Yes(V.clear(es, mp)), +cq: Yes(V.clear(es, mq)), +nf: Yes(V.no_fac(es)), +nt: Yes(O.no_tray(es)), +lk: Yes(O.links_ok(es, ps, Z.hub_of(zo))), +as: Yes(O.aside(es, mh))) -> Yes(S.tiles_ok(es, j, ps, zo, S.Trio{mh, mp, mq})):
  match es:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a1 = {V.off_tile(t, mp) : Bool}
      +a2 = {V.off_tile(t, mq) : Bool}
      +a3 = {Bool.not(V.tile_fac(t)) : Bool}
      +a4 = {Bool.not(G.tray_tile(Some{t})) : Bool}
      +a5 = {V.way_ok(G.link_way(ps, t), Z.hub_of(zo)) : Bool}
      +a6 = {Bool.or(V.off_tile(t, mh), C.points_off(t, mh)) : Bool}
      +u = {S.Trio{mh, mp, mq} : S.Trio}
      +f3 = {R.and_l(a3, V.no_fac(r), nf) : Yes(a3)}
      +c1 = {C.one(t, ps, Z.left_of(zo), mp) : Bool}
      +c2 = {C.one(t, ps, Z.right_of(zo), mq) : Bool}
      +c3 = {C.one(t, ps, Z.hub_of(zo), mh) : Bool}
      R.and_i(both_ok(t, j, ps, zo, u), S.tiles_ok(r, 1n+j, ps, zo, u), R.and_i(S.tile_ok(t, j, ps, zo, u), S.side_ok(t, j, zo, mh),
          T.or_r(Bool.not(Z.off(zo, Some{j})), Bool.and(Bool.and(Bool.and(c1, c2), c3), Bool.or(a3, V.misses(t, mh))), R.and_i(Bool.and(Bool.and(c1, c2), c3), Bool.or(a3, V.misses(t, mh)),
            R.and_i(Bool.and(c1, c2), c3, R.and_i(c1, c2, one_clear(t, ps, Z.left_of(zo), mp, fac_way(ps, t, Z.left_of(zo), mp, gp, fp), R.and_l(a1, V.clear(r, mp), cp)), one_clear(t, ps, Z.right_of(zo), mq, fac_way(ps, t, Z.right_of(zo), mq, gq, fq), R.and_l(a2, V.clear(r, mq), cq))),
              one_aside(t, ps, Z.hub_of(zo), mh, R.and_l(a5, O.links_ok(r, ps, Z.hub_of(zo)), lk), R.and_l(a6, O.aside(r, mh), as))), T.or_l(a3, V.misses(t, mh), f3))),
          T.or_r(V.misses(mh, t), S.by_hub(V.tile_fac(t), t, j, zo), flat_by(V.tile_fac(t), t, j, zo, f3, R.and_l(a4, O.no_tray(r), nt)))),
        out_ok(r, 1n+j, ps, zo, mh, mp, mq, gp, gq, fp, fq, R.and_r(a1, V.clear(r, mp), cp), R.and_r(a2, V.clear(r, mq), cq), R.and_r(a3, V.no_fac(r), nf), R.and_r(a4, O.no_tray(r), nt), R.and_r(a5, O.links_ok(r, ps, Z.hub_of(zo)), lk), R.and_r(a6, O.aside(r, mh), as)))

# The one inlet leads to a: x, y is there and looks out.
def Inlet(+e: X.Eye, +x: Nat, +y: Nat, +from: Game.Rot, +a: Nat) -> Data:
  M.Both({Q.cell(X.box_of(e), x, y) == X.cell_at(X.lie(e), a) : T.Cell}, Yes(B.looks_out(X.box_of(e), x, y, from)))

def held_one(+t: R.Sq, +c: T.Cell, +y: Yes(T.covers(t, c))) -> Yes(T.held([t], c)):
  %Equal.sym(Nat, T.times([t], c), Nat.add(R.bit(T.covers(t, c)), T.times(Nil{}, c)), T.times_cons(t, Nil{}, c)) : Yes(Nat.is_lt(0n, _))
  %Equal.sym(Bool, T.covers(t, c), True{}, y) : Yes(Nat.is_lt(0n, Nat.add(R.bit(_), T.times(Nil{}, c))))
  {==}

def leads_tile(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +k0: Nat, +b: B.Bounds, +os: +List<R.Sq>, t: G.Tile, +i: Yes(U.in_box(b, t)), +pt: Yes(Nat.is_lt(0n, U.tile_side(t))), +u: Yes(R.clear(os, U.sq(b, t))), +g: Yes(W.in_gates(ins, b, os))) ->
    M.Both(Yes(V.clear(G.extra_of(G.leads(ins, ts, k0)), U.moved(t))), Yes(W.leads_clear(G.leads_of(G.leads(ins, ts, k0)), U.moved(t)))):
  match t:
    case G.Tile{+mk, +p, +q, +rot, +it, +to, +ls}:
      W.leads_both(ins, ts, k0, b, os, mk, rot, it, to, ls, p, q, i, pt, u, g)

def drains_tile(+outs: +List<P.Outlet>, +ts: +List<G.Tile>, +ts0: +List<G.Tile>, +b: B.Bounds, t: G.Tile, +i: Yes(U.in_box(b, t)), +pt: Yes(Nat.is_lt(0n, U.tile_side(t))), +h: Yes(L.outlets_ok(outs, ts0, b))) ->
    M.Both(Yes(O.aside(G.drain_extra(G.drains(outs, ts)), U.moved(t))), Yes(O.aside(G.voids_of(G.drains(outs, ts)), U.moved(t)))):
  match t:
    case G.Tile{+mk, +p, +q, +rot, +it, +to, +ls}:
      O.drains_aside(outs, ts, ts0, b, mk, p, q, rot, it, to, ls, i, pt, h)

# Nothing that brings items stands beside the block at 1 + h.
def leads_far(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +k: Known(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +il: Inlet(e, x, y, from, a)) ->
    M.Both(Yes(V.clear(G.extra_of(G.leads([G.Inlet{x, y, from, item, rate}], G.shift(ts), G.tlen(G.shift(ts)))), U.moved(th))), Yes(W.leads_clear(G.leads_of(G.leads([G.Inlet{x, y, from, item, rate}], G.shift(ts), G.tlen(G.shift(ts)))), U.moved(th)))):
  +b = {X.box_of(e) : B.Bounds}
  +s = {row_sit(ts, e, k_row(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)) : Yes(X.all_sit(ts, e))}
  +yh = {k_h(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ih, th, 1n+h)}
  +ya = {k_a(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ia, ta, a)}
  +sh = {X.sits_at(ts, ih, e, th, got(ts, e, ih, th, 1n+h, yh), s) : Yes(X.sits(e, th))}
  +sa = {X.sits_at(ts, ia, e, ta, got(ts, e, ia, ta, a, ya), s) : Yes(X.sits(e, ta))}
  +c = {Q.cell(b, x, y) : T.Cell}
  +pc = {X.cell_at(X.lie(e), a) : T.Cell}
  +ce = {M.fst({c == pc : T.Cell}, Yes(B.looks_out(b, x, y, from)), il) : {c == pc : T.Cell}}
  +cv = {(%Equal.sym(T.Cell, c, pc, ce) : Yes(T.covers(U.sq(b, ta), _)); (%Equal.sym(R.Sq, U.sq(b, ta), T.at_sq(X.cell_at(X.lie(e), X.off(e, ta)), 1n), X.at_o(e, ta, sa)) : Yes(T.covers(_, pc));
    (%Equal.sym(Nat, X.off(e, ta), a, put(ts, e, ia, ta, a, ya)) : Yes(T.covers(T.at_sq(X.cell_at(X.lie(e), _), 1n), pc)); cov_self(X.lie(e), a)))) : Yes(T.covers(U.sq(b, ta), c))}
  +ne = {(%Equal.sym(Nat, X.off(e, ta), a, put(ts, e, ia, ta, a, ya)) : Yes(Bool.not(Nat.is_eq(X.off(e, th), _))); (%Equal.sym(Nat, X.off(e, th), 1n+h, put(ts, e, ih, th, 1n+h, yh)) : Yes(Bool.not(Nat.is_eq(_, a)));
    ne_turn(a, 1n+h, R.and_r(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)), R.and_r(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h))), R.and_r(Bool.not(X.nigh(a, h)), Bool.and(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)))), k_away(ts, ex, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k))))))) : Yes(Bool.not(Nat.is_eq(X.off(e, th), X.off(e, ta))))}
  leads_tile([G.Inlet{x, y, from, item, rate}], G.shift(ts), G.tlen(G.shift(ts)), b, [U.sq(b, ta)], th, X.boxed(e, th, sh), one_pos(U.tile_side(th), X.sized(e, th, sh)),
    R.and_i(Bool.not(R.meets(U.sq(b, th), U.sq(b, ta))), True{}, far_tiles(e, th, ta, sh, sa, ne), {==}),
    R.and_i(W.gate(b, [U.sq(b, ta)], x, y, from), True{}, R.and_i(B.looks_out(b, x, y, from), T.held([U.sq(b, ta)], c), M.snd({c == pc : T.Cell}, Yes(B.looks_out(b, x, y, from)), il), held_one(U.sq(b, ta), c, cv)), {==}))

# The inlet's spot is no tile but the one at a.
def spot_away(+ts: +List<G.Tile>, +ex: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat, +a: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +w: Row(ts, e), +yt: At(ts, e, i, t, o), +il: Inlet(e, x, y, from, a), +n: Yes(Bool.not(Nat.is_eq(a, o)))) -> Yes(F.off(i, G.spot_index(G.find(V.app(G.shift(ts), ex), 0n, 4n+x, 4n+y)))):
  +b = {X.box_of(e) : B.Bounds}
  O.not_found(V.app(G.shift(ts), ex), i, 4n+x, 4n+y, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, V.app(G.shift(ts), ex), i), Some{U.moved(t)}, site_got(ts, ex, e, i, t, o, yt)) : Yes(O.bare_at(_, 4n+x, 4n+y));
    not_at(e, t, x, y, a, X.sits_at(ts, i, e, t, got(ts, e, i, t, o, yt), row_sit(ts, e, w)), M.fst({Q.cell(b, x, y) == X.cell_at(X.lie(e), a) : T.Cell}, Yes(B.looks_out(b, x, y, from)), il),
      (%Equal.sym(Nat, X.off(e, t), o, put(ts, e, i, t, o, yt)) : Yes(Bool.not(Nat.is_eq(a, _))); n))))

def lead_off(+ts: +List<G.Tile>, +e: X.Eye, +i: Nat, +t: G.Tile, +o: Nat, +a: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +w: Row(ts, e), +yt: At(ts, e, i, t, o), +il: Inlet(e, x, y, from, a), +n: Yes(Bool.not(Nat.is_eq(a, o)))) -> Yes(V.leads_off(G.leads_of(G.leads([G.Inlet{x, y, from, item, rate}], G.shift(ts), G.tlen(G.shift(ts)))), i)):
  +sh = {G.shift(ts) : +List<G.Tile>}
  O.lead_away(x, y, from, item, rate, sh, G.tlen(sh), i,
    (%app_nil(sh) : Yes(F.off(i, G.spot_index(G.find(_, 0n, 4n+x, 4n+y)))); spot_away(ts, Nil{}, e, i, t, o, a, x, y, from, w, yt, il, n)), in_len(sh, i, U.moved(t), moved_get(ts, i, t, got(ts, e, i, t, o, yt))))

# The tiles outside, for the block at 1 + h.
def out_hub(+ts: +List<G.Tile>, +outs: +List<P.Outlet>, +e: X.Eye, +h: Nat, +a: Nat, +ih: Nat, +ip: Nat, +iq: Nat, +ia: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile, +ta: G.Tile, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +k: Known(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta), +il: Inlet(e, x, y, from, a), +ho: Yes(L.outlets_ok(outs, ts, X.box_of(e)))) -> Yes(Bool.and(Bool.and(O.links_ok(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), V.app(G.shift(ts), V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts))), ih), O.no_tray(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)))), O.aside(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), U.moved(th)))):
  +sh = {G.shift(ts) : +List<G.Tile>}
  +m = {U.moved(th) : G.Tile}
  +ld = {G.leads([G.Inlet{x, y, from, item, rate}], sh, G.tlen(sh)) : G.Leads}
  +dr = {G.drains(outs, sh) : G.Drains}
  +l = {G.leads_of(ld) : +List<G.Lead>}
  +l1 = {G.extra_of(ld) : +List<G.Tile>}
  +l2 = {G.drain_extra(dr) : +List<G.Tile>}
  +l3 = {G.backs(G.grouped(l)) : +List<G.Tile>}
  +l4 = {G.voids_of(dr) : +List<G.Tile>}
  +ps = {V.app(G.shift(ts), V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts))) : +List<G.Tile>}
  +yh = {k_h(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ih, th, 1n+h)}
  +w = {k_row(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : Row(ts, e)}
  +z = {leads_far(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, x, y, from, item, rate, k, il) : M.Both(Yes(V.clear(l1, m)), Yes(W.leads_clear(l, m)))}
  +lc = {M.snd(Yes(V.clear(l1, m)), Yes(W.leads_clear(l, m)), z) : Yes(W.leads_clear(l, m))}
  +c1 = {O.lead_links(x, y, from, item, rate, sh, G.tlen(sh), ps, ih, spot_away(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, ih, th, 1n+h, a, x, y, from, w, yh, il, R.and_r(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)), R.and_r(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h))), R.and_r(Bool.not(X.nigh(a, h)), Bool.and(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)))), k_away(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)))))) : Yes(Bool.and(O.links_ok(l1, ps, ih), O.no_tray(l1)))}
  +cz = {O.drains_plain(outs, sh, ps, ih) : M.Both(Yes(Bool.and(O.links_ok(l2, ps, ih), O.no_tray(l2))), Yes(Bool.and(O.links_ok(l4, ps, ih), O.no_tray(l4))))}
  +c2 = {M.fst(Yes(Bool.and(O.links_ok(l2, ps, ih), O.no_tray(l2))), Yes(Bool.and(O.links_ok(l4, ps, ih), O.no_tray(l4))), cz) : Yes(Bool.and(O.links_ok(l2, ps, ih), O.no_tray(l2)))}
  +c4 = {M.snd(Yes(Bool.and(O.links_ok(l2, ps, ih), O.no_tray(l2))), Yes(Bool.and(O.links_ok(l4, ps, ih), O.no_tray(l4))), cz) : Yes(Bool.and(O.links_ok(l4, ps, ih), O.no_tray(l4)))}
  +sht = {X.sits_at(ts, ih, e, th, got(ts, e, ih, th, 1n+h, yh), row_sit(ts, e, w)) : Yes(X.sits(e, th))}
  +az = {drains_tile(outs, sh, ts, X.box_of(e), th, X.boxed(e, th, sht), one_pos(U.tile_side(th), X.sized(e, th, sht)), ho) : M.Both(Yes(O.aside(l2, m)), Yes(O.aside(l4, m)))}
  R.and_i(Bool.and(O.links_ok(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), ps, ih), O.no_tray(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)))), O.aside(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), m),
    R.and_i(O.links_ok(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), ps, ih), O.no_tray(V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts))),
      O.links_app(l1, V.app(l2, V.app(l3, l4)), ps, ih, R.and_l(O.links_ok(l1, ps, ih), O.no_tray(l1), c1), O.links_app(l2, V.app(l3, l4), ps, ih, R.and_l(O.links_ok(l2, ps, ih), O.no_tray(l2), c2), O.links_app(l3, l4, ps, ih, O.backs_links(G.grouped(l), ps, ih), R.and_l(O.links_ok(l4, ps, ih), O.no_tray(l4), c4)))),
      O.tray_app(l1, V.app(l2, V.app(l3, l4)), R.and_r(O.links_ok(l1, ps, ih), O.no_tray(l1), c1), O.tray_app(l2, V.app(l3, l4), R.and_r(O.links_ok(l2, ps, ih), O.no_tray(l2), c2), O.tray_app(l3, l4, O.backs_tray(G.grouped(l)), R.and_r(O.links_ok(l4, ps, ih), O.no_tray(l4), c4))))),
    O.aside_app(l1, V.app(l2, V.app(l3, l4)), m, O.clear_aside(l1, m, M.fst(Yes(V.clear(l1, m)), Yes(W.leads_clear(l, m)), z)), O.aside_app(l2, V.app(l3, l4), m, M.fst(Yes(O.aside(l2, m)), Yes(O.aside(l4, m)), az),
      O.aside_app(l3, l4, m, O.clear_aside(l3, m, W.backs_clear(G.grouped(l), m, W.both_clear(G.group(l, G.first_item(l), True{}), G.group(l, G.first_item(l), False{}), m, W.group_clear(l, G.first_item(l), True{}, m, lc), W.group_clear(l, G.first_item(l), False{}, m, lc)))), M.snd(Yes(O.aside(l2, m)), Yes(O.aside(l4, m)), az)))))

# THE BLOCK AT 1 + h AND ITS TWO MACHINES ARE A DRY ZONE.
law gap_dry:
  for +ts: +List<G.Tile>
  for +outs: +List<P.Outlet>
  for +e: X.Eye
  for +h: Nat
  for +a: Nat
  for +ih: Nat
  for +ip: Nat
  for +iq: Nat
  for +ia: Nat
  for +th: G.Tile
  for +tp: G.Tile
  for +tq: G.Tile
  for +ta: G.Tile
  for +x: Nat
  for +y: Nat
  for +from: Game.Rot
  for +item: Nat
  for +rate: Rate.Rate
  for +k: Known(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta)
  for +il: Inlet(e, x, y, from, a)
  for +ho: Yes(L.outlets_ok(outs, ts, X.box_of(e)))
  for +v: Site(ts, [G.Inlet{x, y, from, item, rate}], outs, e)
  for +nl: Yes(V.way_ok(G.link_way(V.app(G.shift(ts), V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts))), U.moved(ta)), ih))
  for +np: Yes(Bool.and(Bool.not(Nat.is_eq(a, h)), Bool.not(Nat.is_eq(a, 2n+h))))
  Yes(E.dry(G.shift(ts), [G.Inlet{x, y, from, item, rate}], outs, E.Spots{ih, ip, iq}, S.Trio{U.moved(th), U.moved(tp), U.moved(tq)}))

def gap_dry(ts, outs, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, x, y, from, item, rate, k, il, ho, v, nl, np):
  +ex = {V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)) : +List<G.Tile>}
  +ps = {V.app(G.shift(ts), V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts))) : +List<G.Tile>}
  +w = {k_row(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : Row(ts, e)}
  +yh = {k_h(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ih, th, 1n+h)}
  +yp = {k_p(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, ip, tp, h)}
  +yq = {k_q(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : At(ts, e, iq, tq, 2n+h)}
  +fp = {f_p(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : Yes(V.tile_fac(U.moved(tp)))}
  +fq = {f_q(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k) : Yes(V.tile_fac(U.moved(tq)))}
  +fh = {(%Equal.sym(Bool, V.tile_fac(U.moved(th)), V.is_fac(G.block_of(th)), moved_fac(th)) : Yes(Bool.not(_)); car_fac(th, port_car(th, f_h(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)))) : Yes(Bool.not(V.tile_fac(U.moved(th))))}
  +mh = {U.moved(th) : G.Tile}
  +mp = {U.moved(tp) : G.Tile}
  +mq = {U.moved(tq) : G.Tile}
  +u = {S.Trio{mh, mp, mq} : S.Trio}
  +zo = {Z.Zone{ih, ip, iq, S.beside(ps, 0n, mh)} : Z.Zone}
  +ls = {G.leads_of(G.leads([G.Inlet{x, y, from, item, rate}], G.shift(ts), G.tlen(G.shift(ts)))) : +List<G.Lead>}
  +oh = {out_hub(ts, outs, e, h, a, ih, ip, iq, ia, th, tp, tq, ta, x, y, from, item, rate, k, il, ho) : Yes(Bool.and(Bool.and(O.links_ok(ex, ps, ih), O.no_tray(ex)), O.aside(ex, mh)))}
  +o1 = {R.and_l(Bool.and(O.links_ok(ex, ps, ih), O.no_tray(ex)), O.aside(ex, mh), oh) : Yes(Bool.and(O.links_ok(ex, ps, ih), O.no_tray(ex)))}
  +na = {R.and_r(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)), R.and_r(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h))), R.and_r(Bool.not(X.nigh(a, h)), Bool.and(Bool.not(X.nigh(a, 1n+h)), Bool.and(Bool.not(X.nigh(a, 2n+h)), Bool.not(Nat.is_eq(a, 1n+h)))), k_away(ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, k)))) : Yes(Bool.not(Nat.is_eq(a, 1n+h)))}
  +l1 = {V.leads_off(ls, ih) : Bool}
  +l2 = {V.leads_off(ls, ip) : Bool}
  +l3 = {V.leads_off(ls, iq) : Bool}
  +b1 = {E.trio_ok(u) : Bool}
  +b2 = {E.closed(ls, E.Spots{ih, ip, iq}) : Bool}
  +b3 = {S.tiles_ok(ps, 0n, ps, zo, u) : Bool}
  R.and_i(b1, Bool.and(b2, b3), R.and_i(Bool.not(V.tile_fac(mh)), Bool.and(V.tile_fac(mp), V.tile_fac(mq)), fh, R.and_i(V.tile_fac(mp), V.tile_fac(mq), fp, fq)),
    R.and_i(b2, b3, R.and_i(l1, Bool.and(l2, l3), lead_off(ts, e, ih, th, 1n+h, a, x, y, from, item, rate, w, yh, il, na), R.and_i(l2, l3,
        lead_off(ts, e, ip, tp, h, a, x, y, from, item, rate, w, yp, il, R.and_l(Bool.not(Nat.is_eq(a, h)), Bool.not(Nat.is_eq(a, 2n+h)), np)), lead_off(ts, e, iq, tq, 2n+h, a, x, y, from, item, rate, w, yq, il, R.and_r(Bool.not(Nat.is_eq(a, h)), Bool.not(Nat.is_eq(a, 2n+h)), np)))),
      row_ok(ts, 0n, ts, V.around([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)), e, h, a, ih, ip, iq, ia, th, tp, tq, ta, S.beside(ps, 0n, mh), k, nl, {==}, +j => out_ok(ex, j, ps, zo, mh, mp, mq, site_got(ts, ex, e, ip, tp, h, yp), site_got(ts, ex, e, iq, tq, 2n+h, yq), fp, fq,
        mac_clear(ts, [G.Inlet{x, y, from, item, rate}], outs, e, ip, tp, h, w, v, yp, (%moved_fac(tp) : Yes(_); fp)), mac_clear(ts, [G.Inlet{x, y, from, item, rate}], outs, e, iq, tq, 2n+h, w, v, yq, (%moved_fac(tq) : Yes(_); fq)), V.around_fac([G.Inlet{x, y, from, item, rate}], outs, G.shift(ts)),
        R.and_r(O.links_ok(ex, ps, ih), O.no_tray(ex), o1), R.and_l(O.links_ok(ex, ps, ih), O.no_tray(ex), o1), R.and_r(Bool.and(O.links_ok(ex, ps, ih), O.no_tray(ex)), O.aside(ex, mh), oh)))))
