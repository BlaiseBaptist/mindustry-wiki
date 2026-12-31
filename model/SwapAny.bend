import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastAnyBuild.bend as Lb
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapBegin.bend as Be
import ./SwapInit.bend as In
import ./SwapLaw.bend as La
import ./SwapOuter.bend as Ou
import ./SwapOutlet.bend as Out
import ./SwapSite.bend as Si

# Renaming is harmless: a print that works in every order in which it may be
# built still does when its file lists the tiles and the outlets in any other
# order (any_names), if it has at most one node and no plastanium conveyor.
# SwapBuilt.bend has the 6x4.
#
# The inlets keep their order in any_names. With them in another order a machine can
# run differently, where a feed wakes a sleeping belt (tests/model/rename_ports.bend: a
# 4x2 that differs after 122 ticks), and what that does to the law is open: no print is
# known that works with one order of its inlets and not with another. For the 6x4 both
# orders are covered, because its feeds commute (SwapFour).
#
# Two nodes: a tile's links may be named from one end only, and the order of the
# nodes then decides which link the game makes. That is not covered.

# ---- Any order of a list, by exchanging neighbours ----

# pre backwards, then xs.
def onto(-A: Data, pre: +List<A>, xs: +List<A>) -> +List<A>:
  match pre:
    case Nil{}:
      xs
    case Con{p, r}:
      onto(A, r, p <> xs)

def place(-A: Data, pre: +List<A>, z: Nat) -> Nat:
  match pre:
    case Nil{}:
      z
    case Con{p, r}:
      place(A, r, 1n+z)

def onto_at(-A: Data, pre: +List<A>, +z: Nat, +xs: +List<A>) -> {Sw.at(place(A, pre, z), A, onto(A, pre, xs)) == onto(A, pre, Sw.at(z, A, xs)) : +List<A>}:
  match pre:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      onto_at(A, r, 1n+z, p <> xs)

def onto_fits(-A: Data, pre: +List<A>, +z: Nat, +xs: +List<A>, h: M.Yes(Sw.fits(z, A, xs))) -> M.Yes(Sw.fits(place(A, pre, z), A, onto(A, pre, xs))):
  match pre:
    case Nil{}:
      h
    case Con{+p, +r}:
      onto_fits(A, r, 1n+z, p <> xs, h)

def some_eq(-A: Data, +a: A, +b: A, e: {Some{a} == Some{b} : Maybe<&2, A>}) -> {a == b : A}:
  Equal.cong(Maybe<&2, A>, A, m => Si.or_else(A, m, a), Some{a}, Some{b}, e)

def no_some(-X: Type, -A: Data, +a: A, e: {None{} == Some{a} : Maybe<&2, A>}) -> X:
  Empty.absurd(X, M.clash(Equal.cong(Maybe<&2, A>, Bool, m => Si.is_some(A, m), None{}, Some{a}, e)))

# What the law is asked for: q, d and n.
type Case is Data:
  Case{q: Rate.Request, d: B.Design, n: Nat}

def sift_same(~A: Data, ~P: @x:Case -> @+l:+List<A> -> Type, +x: Case, +pre: +List<A>, +t: A, +u: A, +r: +List<A>, +v: +List<A>, +e: {t == u : A}, +f: {r == v : +List<A>}, p: P(x, onto(A, pre, t <> v))) -> P(x, onto(A, pre, u <> r)):
  %e : P(x, onto(A, pre, _ <> r))
  %Equal.sym(+List<A>, r, v, f) : P(x, onto(A, pre, t <> _))
  p

def sift_put(~A: Data, ~eq: A -> A -> Bool, ~P: @x:Case -> @+l:+List<A> -> Type, m: Maybe<&2, +List<A>>, +x: Case, +pre: +List<A>, +t: A, +u: A, +r: +List<A>, +v: +List<A>, +e: {Lb.put(~A, u, m) == Some{v} : Maybe<&2, +List<A>>},
  p: P(x, onto(A, pre, t <> v)), turn: @+w:+List<A> -> P(x, onto(A, pre, t <> u <> w)) -> P(x, onto(A, pre, u <> t <> w)),
  more: @+w:+List<A> -> {m == Some{w} : Maybe<&2, +List<A>>} -> P(x, onto(A, pre, u <> t <> w)) -> P(x, onto(A, pre, u <> r))) -> P(x, onto(A, pre, u <> r)):
  match m:
    case None{}:
      no_some(P(x, onto(A, pre, u <> r)), +List<A>, v, e)
    case Some{+w}:
      more(w, {==}, turn(w, (%Equal.sym(+List<A>, u <> w, v, some_eq(+List<A>, u <> w, v, e)) : P(x, onto(A, pre, t <> _)); p)))

def sift_go(~A: Data, ~eq: A -> A -> Bool, ~P: @x:Case -> @+l:+List<A> -> Type, ~true: @+a:A -> @+b:A -> @+h:M.Yes(eq(a, b)) -> {a == b : A}, same: Bool, +x: Case, +pre: +List<A>, +t: A, +u: A, +r: +List<A>, +v: +List<A>,
  +q: {eq(t, u) == same : Bool}, +e: {Lb.here(~A, same, u, r, _ => Lb.without(~A, ~eq, t, r)) == Some{v} : Maybe<&2, +List<A>>},
  p: P(x, onto(A, pre, t <> v)), turn: @+w:+List<A> -> P(x, onto(A, pre, t <> u <> w)) -> P(x, onto(A, pre, u <> t <> w)),
  more: @+w:+List<A> -> {Lb.without(~A, ~eq, t, r) == Some{w} : Maybe<&2, +List<A>>} -> P(x, onto(A, pre, u <> t <> w)) -> P(x, onto(A, pre, u <> r))) -> P(x, onto(A, pre, u <> r)):
  match same:
    case True{}:
      sift_same(~A, ~P, x, pre, t, u, r, v, true(t, u, q), some_eq(+List<A>, r, v, e), p)
    case False{}:
      sift_put(~A, ~eq, ~P, Lb.without(~A, ~eq, t, r), x, pre, t, u, r, v, e, p, turn, more)

# The first entry goes to its place in us.
def sift(~A: Data, ~eq: A -> A -> Bool, ~P: @x:Case -> @+l:+List<A> -> Type, ~true: @+a:A -> @+b:A -> @+h:M.Yes(eq(a, b)) -> {a == b : A},
  ~turn: @+x:Case -> @+pre:+List<A> -> @+a:A -> @+b:A -> @+r:+List<A> -> P(x, onto(A, pre, a <> b <> r)) -> P(x, onto(A, pre, b <> a <> r)),
  us: +List<A>, +x: Case, +pre: +List<A>, +t: A, +v: +List<A>, +e: {Lb.without(~A, ~eq, t, us) == Some{v} : Maybe<&2, +List<A>>}, p: P(x, onto(A, pre, t <> v))) -> P(x, onto(A, pre, us)):
  match us:
    case Nil{}:
      no_some(P(x, onto(A, pre, Nil{})), +List<A>, v, e)
    case Con{+u, +r}:
      sift_go(~A, ~eq, ~P, ~true, eq(t, u), x, pre, t, u, r, v, {==}, e, p, +w => g => turn(x, pre, t, u, w, g),
        +w => +f => g => sift(~A, ~eq, ~P, ~true, ~turn, r, x, u <> pre, t, w, f, g))

def sort_go(~A: Data, ~eq: A -> A -> Bool, ~P: @x:Case -> @+l:+List<A> -> Type, m: Maybe<&2, +List<A>>, +x: Case, +pre: +List<A>, +t: A, +r: +List<A>, +us: +List<A>, h: M.Yes(Lb.then(~A, m, v => Lb.mixed(~A, ~eq, r, v))), p: P(x, onto(A, pre, t <> r)),
  low: @+v:+List<A> -> M.Yes(Lb.mixed(~A, ~eq, r, v)) -> P(x, onto(A, pre, t <> r)) -> P(x, onto(A, pre, t <> v)), high: @+v:+List<A> -> {m == Some{v} : Maybe<&2, +List<A>>} -> P(x, onto(A, pre, t <> v)) -> P(x, onto(A, pre, us))) -> P(x, onto(A, pre, us)):
  match m:
    case None{}:
      Empty.absurd(P(x, onto(A, pre, us)), M.clash(h))
    case Some{+v}:
      high(v, {==}, low(v, h, p))

def sort_nil(~A: Data, ~P: @x:Case -> @+l:+List<A> -> Type, us: +List<A>, +x: Case, +pre: +List<A>, h: M.Yes(Lb.empty(~A, us)), p: P(x, onto(A, pre, Nil{}))) -> P(x, onto(A, pre, us)):
  match us:
    case Nil{}:
      p
    case Con{+u, +r}:
      Empty.absurd(P(x, onto(A, pre, u <> r)), M.clash(h))

# What holds of ts and is kept when two neighbours change places holds of ts in any order.
def sort(~A: Data, ~eq: A -> A -> Bool, ~P: @x:Case -> @+l:+List<A> -> Type, ~true: @+a:A -> @+b:A -> @+h:M.Yes(eq(a, b)) -> {a == b : A},
  ~turn: @+x:Case -> @+pre:+List<A> -> @+a:A -> @+b:A -> @+r:+List<A> -> P(x, onto(A, pre, a <> b <> r)) -> P(x, onto(A, pre, b <> a <> r)),
  ts: +List<A>, +us: +List<A>, +x: Case, +pre: +List<A>, h: M.Yes(Lb.mixed(~A, ~eq, ts, us)), p: P(x, onto(A, pre, ts))) -> P(x, onto(A, pre, us)):
  match ts:
    case Nil{}:
      sort_nil(~A, ~P, us, x, pre, h, p)
    case Con{+t, +r}:
      sort_go(~A, ~eq, ~P, Lb.without(~A, ~eq, t, us), x, pre, t, r, us, h, p, +v => g => k => sort(~A, ~eq, ~P, ~true, ~turn, r, v, x, t <> pre, g, k),
        +v => +e => k => sift(~A, ~eq, ~P, ~true, ~turn, us, x, pre, t, v, e, k))

# ---- At most one node ----

def is_node(t: B.Tile) -> Bool:
  Si.is_one(B.node_of(t))

def nodes(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(M.ones(is_node(t)), nodes(r))

def nodes_at(z: Nat, ts: +List<B.Tile>) -> {nodes(Sw.at(z, B.Tile, ts)) == nodes(ts) : Nat}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      A.add_left_comm(M.ones(is_node(b)), M.ones(is_node(a)), nodes(r))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(is_node(a)), n), nodes(Sw.at(z, B.Tile, r)), nodes(r), nodes_at(z, r))

def not_both(a: Bool, b: Bool, +n: Nat, h: M.Yes(Nat.is_le(Nat.add(M.ones(a), Nat.add(M.ones(b), n)), 1n))) -> M.Yes(Bool.not(a && b)):
  match a b:
    case True{} True{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def calm_of(z: Nat, ts: +List<B.Tile>, h: M.Yes(Nat.is_le(nodes(ts), 1n))) -> M.Yes(Si.calm(z, ts)):
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      not_both(is_node(a), is_node(b), nodes(r), h)
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      calm_of(z, r, A.le_trans(nodes(r), Nat.add(M.ones(is_node(a)), nodes(r)), 1n, A.le_add_l(M.ones(is_node(a)), nodes(r)), h))

# At most one node and no plastanium conveyor.
def simple(+ts: +List<B.Tile>) -> Bool:
  Nat.is_le(nodes(ts), 1n) && Bool.not(B.has_tray(ts))

def simple_at(+z: Nat, +ts: +List<B.Tile>, +h: M.Yes(simple(ts))) -> M.Yes(simple(Sw.at(z, B.Tile, ts))):
  %Equal.sym(Nat, nodes(Sw.at(z, B.Tile, ts)), nodes(ts), nodes_at(z, ts)) : M.Yes(Nat.is_le(_, 1n) && Bool.not(B.has_tray(Sw.at(z, B.Tile, ts))))
  %Equal.sym(Bool, B.has_tray(Sw.at(z, B.Tile, ts)), B.has_tray(ts), Be.tray_at(z, ts)) : M.Yes(Nat.is_le(nodes(ts), 1n) && Bool.not(_))
  h

def fair_of(+z: Nat, +ts: +List<B.Tile>, +h: M.Yes(simple(ts)), +f: M.Yes(Sw.fits(z, B.Tile, ts))) -> M.Yes(La.fair(z, ts)):
  +a = Nat.is_le(nodes(ts), 1n)
  +b = Bool.not(B.has_tray(ts))
  M.joined(Sw.fits(z, B.Tile, ts), Si.calm(z, ts) && b, f, M.joined(Si.calm(z, ts), b, calm_of(z, ts, M.left(a, b, h)), M.right(a, b, h)))

# ---- The tiles in any order ----

# Simple and well placed.
def neat(+d: B.Design) -> Bool:
  B.placed(d) && simple(B.tiles_of(d))

def Works(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(neat(d)) & L.works_built(q, d, n)

def tiled(+d: B.Design, +us: +List<B.Tile>) -> B.Design:
  Lb.laid(d, us, L.inlets(d), Lb.outlets(d))

def drained(+d: B.Design, +os: +List<P.Outlet>) -> B.Design:
  Lb.laid(d, B.tiles_of(d), L.inlets(d), os)

def OfTiles(x: Case, +us: +List<B.Tile>) -> Type:
  match x:
    case Case{q, +d, n}:
      Works(q, tiled(d, us), n)

def OfOutlets(x: Case, +os: +List<P.Outlet>) -> Type:
  match x:
    case Case{q, +d, n}:
      Works(q, drained(d, os), n)

def turned_tiles(+z: Nat, d: B.Design, +us: +List<B.Tile>) -> {In.turned(z, tiled(d, us)) == tiled(d, Sw.at(z, B.Tile, us)) : B.Design}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def turned_outs(+z: Nat, d: B.Design, +os: +List<P.Outlet>) -> {Ou.let_out(z, drained(d, os)) == drained(d, Sw.at(z, P.Outlet, os)) : B.Design}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def tiles_in(d: B.Design, +us: +List<B.Tile>) -> {B.tiles_of(tiled(d, us)) == us : +List<B.Tile>}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def outs_in(d: B.Design, +os: +List<P.Outlet>) -> {Ou.outs_of(drained(d, os)) == os : +List<P.Outlet>}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def swap_tiles(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +f: M.Yes(Sw.fits(z, B.Tile, B.tiles_of(d))), w: Works(q, d, n)) -> Works(q, In.turned(z, d), n):
  (+h, b) = w
  +ts = B.tiles_of(d)
  +pl = {M.left(B.placed(d), simple(ts), h) : M.Yes(B.placed(d))}
  +si = {M.right(B.placed(d), simple(ts), h) : M.Yes(simple(ts))}
  +fa = {fair_of(z, ts, si, f) : M.Yes(La.fair(z, ts))}
  (M.joined(B.placed(In.turned(z, d)), simple(B.tiles_of(In.turned(z, d))),
    (%Equal.sym(Bool, B.placed(In.turned(z, d)), B.placed(d), Be.placed_at(z, d, La.ready_of(z, d, fa, La.placed_parted(z, d, pl)))) : M.Yes(_); pl),
    (%Equal.sym(+List<B.Tile>, B.tiles_of(In.turned(z, d)), Sw.at(z, B.Tile, ts), Be.tiles_turned(z, d)) : M.Yes(simple(_)); simple_at(z, ts, si))),
   La.tile_swap(z, q, d, n, fa, pl, b))

def swap_outlets(+z: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +f: M.Yes(Sw.fits(z, P.Outlet, Ou.outs_of(d))), w: Works(q, d, n)) -> Works(q, Ou.let_out(z, d), n):
  (+h, b) = w
  +ts = B.tiles_of(d)
  +pl = {M.left(B.placed(d), simple(ts), h) : M.Yes(B.placed(d))}
  +si = {M.right(B.placed(d), simple(ts), h) : M.Yes(simple(ts))}
  (M.joined(B.placed(Ou.let_out(z, d)), simple(B.tiles_of(Ou.let_out(z, d))),
    (%Equal.sym(Bool, B.placed(Ou.let_out(z, d)), B.placed(d), Out.placed_out(z, d, f, Out.apt_of(z, d, f, pl))) : M.Yes(_); pl),
    (%Equal.sym(+List<B.Tile>, B.tiles_of(Ou.let_out(z, d)), ts, Out.same_tiles(z, d)) : M.Yes(simple(_)); si)),
   Out.outlet_swap(z, q, d, n, f, M.right(Nat.is_le(nodes(ts), 1n), Bool.not(B.has_tray(ts)), si), pl, b))

def turn_tiles(+x: Case, +pre: +List<B.Tile>, +a: B.Tile, +b: B.Tile, +r: +List<B.Tile>, w: OfTiles(x, onto(B.Tile, pre, a <> b <> r))) -> OfTiles(x, onto(B.Tile, pre, b <> a <> r)):
  match x:
    case Case{+q, +d, +n}:
      +z = place(B.Tile, pre, 0n)
      +us = onto(B.Tile, pre, a <> b <> r)
      %onto_at(B.Tile, pre, 0n, a <> b <> r) : Works(q, tiled(d, _), n)
      %turned_tiles(z, d, us) : Works(q, _, n)
      swap_tiles(z, q, tiled(d, us), n, (%Equal.sym(+List<B.Tile>, B.tiles_of(tiled(d, us)), us, tiles_in(d, us)) : M.Yes(Sw.fits(z, B.Tile, _)); onto_fits(B.Tile, pre, 0n, a <> b <> r, {==})), w)

def turn_outlets(+x: Case, +pre: +List<P.Outlet>, +a: P.Outlet, +b: P.Outlet, +r: +List<P.Outlet>, w: OfOutlets(x, onto(P.Outlet, pre, a <> b <> r))) -> OfOutlets(x, onto(P.Outlet, pre, b <> a <> r)):
  match x:
    case Case{+q, +d, +n}:
      +z = place(P.Outlet, pre, 0n)
      +us = onto(P.Outlet, pre, a <> b <> r)
      %onto_at(P.Outlet, pre, 0n, a <> b <> r) : Works(q, drained(d, _), n)
      %turned_outs(z, d, us) : Works(q, _, n)
      swap_outlets(z, q, drained(d, us), n, (%Equal.sym(+List<P.Outlet>, Ou.outs_of(drained(d, us)), us, outs_in(d, us)) : M.Yes(Sw.fits(z, P.Outlet, _)); onto_fits(P.Outlet, pre, 0n, a <> b <> r, {==})), w)

# ---- Entries the checks call the same are equal ----

def rate_true(a: Rate.Rate, b: Rate.Rate, +h: M.Yes(Lb.rate_is(a, b))) -> {a == b : Rate.Rate}:
  match a b:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      %A.eq_of_is_eq(n, m, M.left(Nat.is_eq(n, m), Nat.is_eq(p, q), h)) : {Rate.Rate{n, p} == Rate.Rate{_, q} : Rate.Rate}
      Equal.cong(Nat, Rate.Rate, k => Rate.Rate{n, k}, p, q, A.eq_of_is_eq(p, q, M.right(Nat.is_eq(n, m), Nat.is_eq(p, q), h)))

def rot_true(a: Game.Rot, b: Game.Rot, h: M.Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.South{}:
      {==}

def inlet_true(+a: P.Inlet, +b: P.Inlet, +h: M.Yes(Lb.inlet_is(a, b))) -> {a == b : P.Inlet}:
  match a b:
    case P.Inlet{+x1, +y1, +s1, +i1, +r1} P.Inlet{+x2, +y2, +s2, +i2, +r2}:
      +e4 = M.same_item(i1, i2) && Lb.rate_is(r1, r2)
      +e3 = P.same_rot(s1, s2) && e4
      +e2 = Nat.is_eq(y1, y2) && e3
      +h2 = {M.right(Nat.is_eq(x1, x2), e2, h) : M.Yes(e2)}
      +h3 = {M.right(Nat.is_eq(y1, y2), e3, h2) : M.Yes(e3)}
      +h4 = {M.right(P.same_rot(s1, s2), e4, h3) : M.Yes(e4)}
      %A.eq_of_is_eq(x1, x2, M.left(Nat.is_eq(x1, x2), e2, h)) : {P.Inlet{x1, y1, s1, i1, r1} == P.Inlet{_, y2, s2, i2, r2} : P.Inlet}
      %A.eq_of_is_eq(y1, y2, M.left(Nat.is_eq(y1, y2), e3, h2)) : {P.Inlet{x1, y1, s1, i1, r1} == P.Inlet{x1, _, s2, i2, r2} : P.Inlet}
      %rot_true(s1, s2, M.left(P.same_rot(s1, s2), e4, h3)) : {P.Inlet{x1, y1, s1, i1, r1} == P.Inlet{x1, y1, _, i2, r2} : P.Inlet}
      %Lb.item_true(i1, i2, M.left(M.same_item(i1, i2), Lb.rate_is(r1, r2), h4)) : {P.Inlet{x1, y1, s1, i1, r1} == P.Inlet{x1, y1, s1, _, r2} : P.Inlet}
      Equal.cong(Rate.Rate, P.Inlet, k => P.Inlet{x1, y1, s1, i1, k}, r1, r2, rate_true(r1, r2, M.right(M.same_item(i1, i2), Lb.rate_is(r1, r2), h4)))

def outlet_true(+a: P.Outlet, +b: P.Outlet, +h: M.Yes(Lb.outlet_is(a, b))) -> {a == b : P.Outlet}:
  match a b:
    case P.Outlet{+x1, +y1, +s1} P.Outlet{+x2, +y2, +s2}:
      +e2 = Nat.is_eq(y1, y2) && P.same_rot(s1, s2)
      +h2 = {M.right(Nat.is_eq(x1, x2), e2, h) : M.Yes(e2)}
      %A.eq_of_is_eq(x1, x2, M.left(Nat.is_eq(x1, x2), e2, h)) : {P.Outlet{x1, y1, s1} == P.Outlet{_, y2, s2} : P.Outlet}
      %A.eq_of_is_eq(y1, y2, M.left(Nat.is_eq(y1, y2), P.same_rot(s1, s2), h2)) : {P.Outlet{x1, y1, s1} == P.Outlet{x1, _, s2} : P.Outlet}
      Equal.cong(Game.Rot, P.Outlet, k => P.Outlet{x1, y1, k}, s1, s2, rot_true(s1, s2, M.right(Nat.is_eq(y1, y2), P.same_rot(s1, s2), h2)))

# ---- Renaming is harmless ----

def placed_or(ok: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, +e: {B.placed(d) == ok : Bool}, +s: M.Yes(simple(B.tiles_of(d))), b: L.works_built(q, d, n)) -> Works(q, d, n):
  match ok:
    case True{}:
      (M.joined(B.placed(d), simple(B.tiles_of(d)), e, s), b)
    case False{}:
      Empty.absurd(Works(q, d, n), M.clash(Equal.trans(Bool, False{}, B.placed(d), True{}, Equal.sym(Bool, B.placed(d), False{}, e), La.works_placed(q, d, n, L.built_works(q, d, n, b)))))

def works_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: Works(q, d, n)) -> L.works_built(q, d, n):
  (h, b) = w
  b

def tiled_self(d: B.Design) -> {tiled(d, B.tiles_of(d)) == d : B.Design}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def drained_self(d: B.Design) -> {drained(d, Lb.outlets(d)) == d : B.Design}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def both_laid(d: B.Design, +us: +List<B.Tile>, +os: +List<P.Outlet>) -> {drained(tiled(d, us), os) == Lb.laid(d, us, L.inlets(d), os) : B.Design}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def outs_same(d: B.Design, +us: +List<B.Tile>) -> {Lb.outlets(tiled(d, us)) == Lb.outlets(d) : +List<P.Outlet>}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

# A print that works in every order in which it may be built does so with its tiles and
# its outlets listed in any other order. us, os: the tiles and outlets in that order.
# The inlets stay as they are: exchanging them is open but for the 6x4 (see the top of the file).
law any_names:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +us: +List<B.Tile>
  for +os: +List<P.Outlet>
  for +h: M.Yes(Lb.rearranged(B.tiles_of(d), us))
  for +g: M.Yes(Lb.outlets_mixed(Lb.outlets(d), os))
  for +s: M.Yes(simple(B.tiles_of(d)))
  for b: L.works_built(q, d, n)
  L.works_built(q, Lb.laid(d, us, L.inlets(d), os), n)

def any_names(q, d, n, us, os, h, g, s, b):
  +e = tiled(d, us)
  %both_laid(d, us, os) : L.works_built(q, _, n)
  works_of(q, drained(e, os), n,
    sort(~P.Outlet, ~Lb.outlet_is, ~OfOutlets, ~outlet_true, ~turn_outlets, Lb.outlets(e), os, Case{q, e, n}, Nil{}, (%Equal.sym(+List<P.Outlet>, Lb.outlets(e), Lb.outlets(d), outs_same(d, us)) : M.Yes(Lb.outlets_mixed(_, os)); g),
      (%Equal.sym(B.Design, drained(e, Lb.outlets(e)), e, drained_self(e)) : Works(q, _, n)
       sort(~B.Tile, ~Lb.tile_is, ~OfTiles, ~Lb.tile_true, ~turn_tiles, B.tiles_of(d), us, Case{q, d, n}, Nil{}, h,
        (%Equal.sym(B.Design, tiled(d, B.tiles_of(d)), d, tiled_self(d)) : Works(q, _, n)
         placed_or(B.placed(d), q, d, n, {==}, s, b))))))
