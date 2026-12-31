import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Crossed.bend as Cr
import ./Game.bend as Game
import ./LastCrossWay.bend as CW
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate

# The item of a crossed inlet gets nowhere unless something of an inlet for the other item stands beside its phase conveyor.

# ---- The only inlet for an item ----

def some(n: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+k:
      True{}

def none_head(b: Bool, -n: Nat, +z: {Nat.add(M.ones(b), n) == 0n : Nat}, +h: M.Yes(b)) -> Empty:
  match b:
    case True{}:
      M.clash(Equal.cong(Nat, Bool, some, 0n, 1n+n, Equal.sym(Nat, 1n+n, 0n, z)))
    case False{}:
      M.clash(h)

def none_tail(b: Bool, n: Nat, +z: {Nat.add(M.ones(b), n) == 0n : Nat}) -> {n == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({n == 0n : Nat}, none_head(True{}, n, z, {==}))
    case False{}:
      z

def none_at(ins: +List<P.Inlet>, +item: M.Item, m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +sq: M.Yes(M.same_item(C.in_item(q), item)), +z: {B.inlets_of(ins, item) == 0n : Nat}) -> Empty:
  match ins m:
    case Nil{} +m:
      C.no_in(m, q, eq)
    case Con{P.Inlet{+x, +y, +s, +i, +r}, +rest} 0n:
      none_head(M.same_item(i, item), B.inlets_of(rest, item), z, (%Equal.sym(P.Inlet, P.Inlet{x, y, s, i, r}, q, C.inlet_eq(P.Inlet{x, y, s, i, r}, q, eq)) : M.Yes(M.same_item(C.in_item(_), item))
        sq))
    case Con{P.Inlet{+x, +y, +s, +i, +r}, +rest} 1n++k:
      none_at(rest, item, k, q, eq, sq, none_tail(M.same_item(i, item), B.inlets_of(rest, item), z))

def pred_one(-n: Nat, +z: {1n+n == 1n : Nat}) -> {n == 0n : Nat}:
  Equal.cong(Nat, Nat, A.pred, 1n+n, 1n, z)

def one_tail(b: Bool, -n: Nat, +z: {Nat.add(M.ones(b), n) == 1n : Nat}, +h: M.Yes(b)) -> {n == 0n : Nat}:
  match b:
    case True{}:
      pred_one(n, z)
    case False{}:
      Empty.absurd({n == 0n : Nat}, M.clash(h))

def one_rest(b: Bool, -n: Nat, +z: {Nat.add(M.ones(b), n) == 1n : Nat}) -> {n == 0n : Nat} | {n == 1n : Nat}:
  match b:
    case True{}:
      Inl{pred_one(n, z)}
    case False{}:
      Inr{z}

def same_go(+rest: +List<P.Inlet>, +item: M.Item, +n: Nat, +p: P.Inlet, +ep: C.InAt(rest, n, p), +sp: M.Yes(M.same_item(C.in_item(p), item)), -Z: Type, h: {B.inlets_of(rest, item) == 0n : Nat} | {B.inlets_of(rest, item) == 1n : Nat}, f: {B.inlets_of(rest, item) == 1n : Nat} -> Z) -> Z:
  match h:
    case Inl{z}:
      Empty.absurd(Z, none_at(rest, item, n, p, ep, sp, z))
    case Inr{o}:
      f(o)

def same_in(ins: +List<P.Inlet>, +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +sp: M.Yes(M.same_item(C.in_item(p), item)), m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +sq: M.Yes(M.same_item(C.in_item(q), item))) -> {p == q : P.Inlet}:
  match ins n m:
    case Nil{} +n m:
      Empty.absurd({p == q : P.Inlet}, C.no_in(n, p, ep))
    case Con{P.Inlet{+x, +y, +s, +i, +r}, +rest} 0n 0n:
      Equal.trans(P.Inlet, p, P.Inlet{x, y, s, i, r}, q, Equal.sym(P.Inlet, P.Inlet{x, y, s, i, r}, p, C.inlet_eq(P.Inlet{x, y, s, i, r}, p, ep)), C.inlet_eq(P.Inlet{x, y, s, i, r}, q, eq))
    case Con{P.Inlet{+x, +y, +s, +i, +r}, +rest} 0n 1n++k:
      Empty.absurd({p == q : P.Inlet}, none_at(rest, item, k, q, eq, sq, one_tail(M.same_item(i, item), B.inlets_of(rest, item), one, (%Equal.sym(P.Inlet, P.Inlet{x, y, s, i, r}, p, C.inlet_eq(P.Inlet{x, y, s, i, r}, p, ep)) : M.Yes(M.same_item(C.in_item(_), item))
        sp))))
    case Con{P.Inlet{+x, +y, +s, +i, +r}, +rest} 1n++k 0n:
      Empty.absurd({p == q : P.Inlet}, none_at(rest, item, k, p, ep, sp, one_tail(M.same_item(i, item), B.inlets_of(rest, item), one, (%Equal.sym(P.Inlet, P.Inlet{x, y, s, i, r}, q, C.inlet_eq(P.Inlet{x, y, s, i, r}, q, eq)) : M.Yes(M.same_item(C.in_item(_), item))
        sq))))
    case Con{P.Inlet{+x, +y, +s, +i, +r}, +rest} 1n++k 1n++l:
      same_go(rest, item, k, p, ep, sp, {p == q : P.Inlet}, one_rest(M.same_item(i, item), B.inlets_of(rest, item), one), +o => same_in(rest, item, o, k, p, ep, sp, l, q, eq, sq))

# ---- What the item can be on ----

# Spot l is that of the phase conveyor outside p, or beside it.
def Close(+p: P.Inlet, -l: Game.Link) -> Type:
  {C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}) == l : Game.Link} | (&o:Game.Rot -> {C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o) == l : Game.Link})

# An inlet for another item has its supply or its first block there.
def Beside(+ins: +List<P.Inlet>, +item: M.Item, +p: P.Inlet) -> Type:
  &m:Nat -> (&q:P.Inlet -> (C.InAt(ins, m, q) & ({M.same_item(C.in_item(q), item) == False{} : Bool} & (&g:C.Gap -> Close(p, C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g))))))

# Block t is the phase conveyor or the supply of p, or part of an outlet.
def Mine(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, -t: B.Tile) -> Type:
  {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>} | ({C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), C.G3{}) == t : B.Tile} | Cr.Dead(outs, C.ground(tiles, ins, outs), t))

def Held(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +p: P.Inlet, +j: Nat, -t: B.Tile) -> Type:
  Beside(ins, item, p) | (M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Mine(tiles, ins, outs, p, t))

# ---- One step on ----

def cover(+b: B.Block, +one: {B.size(b) == 1n : Nat}, +m: Game.Link, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +t: B.Tile, +e: {B.outside(b, m, r, to) == t : B.Tile}, +l: Game.Link, +o: M.Yes(C.over_link(t, l))) -> {l == m : Game.Link}:
  Equal.sym(Game.Link, m, l, Cr.over_one(m, l, b, r, to, one, (%Equal.sym(B.Tile, B.outside(b, m, r, to), t, e) : M.Yes(C.over_link(_, l))
    o)))

def near(+p: P.Inlet, +l: Game.Link, c: Close(p, l), +m: Game.Link, +e: {l == m : Game.Link}) -> Close(p, m):
  %e : Close(p, _)
  c

def other(+ins: +List<P.Inlet>, +item: M.Item, +p: P.Inlet, +m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +no: {M.same_item(C.in_item(q), item) == False{} : Bool}, +g: C.Gap, +l: Game.Link, c: Close(p, l), +e: {l == C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g) : Game.Link}) -> Beside(ins, item, p):
  (m, (q, (eq, (no, (g, near(p, l, c, C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g), e))))))

def other_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +item: M.Item, +p: P.Inlet, +m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +no: {M.same_item(C.in_item(q), item) == False{} : Bool}, +t: B.Tile, +l: Game.Link, c: Close(p, l), +o: M.Yes(C.over_link(t, l)), x: C.Ext(C.in_x(q), C.in_y(q), C.in_side(q), t)) -> Beside(ins, item, p):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (+kb, e) = z1
      other(ins, item, p, m, q, eq, no, C.G1{}, l, c, cover(b, C.belt_one(b, kb), C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), C.G1{}), B.back(C.in_side(q)), None{}, t, e, l, o))
    case Inr{z}:
      (+b, z1) = z
      (+kb, e) = z1
      other(ins, item, p, m, q, eq, no, C.G2{}, l, c, cover(b, X.span_size(b, kb), C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), C.G2{}), B.back(C.in_side(q)), Some{C.port_cell(C.in_x(q), C.in_y(q))}, t, e, l, o))

def by_same(-b: Bool, -Z: Type, h: M.Yes(b) | {b == False{} : Bool}, f: M.Yes(b) -> Z, g: {b == False{} : Bool} -> Z) -> Z:
  match h:
    case Inl{a}:
      f(a)
    case Inr{a}:
      g(a)

def to_ext(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +j: Nat, +t: B.Tile, +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +l: Game.Link, c: Close(p, l), +o: M.Yes(C.over_link(t, l)), +m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +ex: {C.ext_in(B.shift(tiles), q) == Some{t} : Maybe<&2, B.Tile>}, h: M.Yes(M.same_item(C.in_item(q), item)) | {M.same_item(C.in_item(q), item) == False{} : Bool}) -> Held(tiles, ins, outs, item, p, j, t):
  match h:
    case Inl{sq}:
      Inr{(ge, Inl{(%Equal.sym(P.Inlet, p, q, same_in(ins, item, one, n, p, ep, si, m, q, eq, sq)) : {C.ext_in(B.shift(tiles), _) == Some{t} : Maybe<&2, B.Tile>}
        ex)})}
    case Inr{no}:
      Inl{other_ext(tiles, ins, item, p, m, q, eq, no, t, l, c, o, C.ext_ways(q, B.shift(tiles), t, ex))}

def to_sup(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +j: Nat, +t: B.Tile, +ge: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)), +l: Game.Link, c: Close(p, l), +o: M.Yes(C.over_link(t, l)), +m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +e: {C.supply_tile(C.in_x(q), C.in_y(q), C.in_side(q), C.gap_of(C.entry_in(B.shift(tiles), q))) == t : B.Tile}, h: M.Yes(M.same_item(C.in_item(q), item)) | {M.same_item(C.in_item(q), item) == False{} : Bool}) -> Held(tiles, ins, outs, item, p, j, t):
  match h:
    case Inl{sq}:
      Inr{(ge, Inr{Inl{(%Equal.sym(C.Gap, C.G3{}, C.gap_of(C.entry_in(B.shift(tiles), p)), CW.cross_gap(tiles, ins, outs, w, n, p, ep, cr)) : {C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), _) == t : B.Tile}
        (%Equal.sym(P.Inlet, p, q, same_in(ins, item, one, n, p, ep, si, m, q, eq, sq)) : {C.supply_tile(C.in_x(_), C.in_y(_), C.in_side(_), C.gap_of(C.entry_in(B.shift(tiles), _))) == t : B.Tile}
          e))}})}
    case Inr{no}:
      +g = {C.gap_of(C.entry_in(B.shift(tiles), q)) : C.Gap}
      Inl{other(ins, item, p, m, q, eq, no, g, l, c, cover(B.Conveyor{}, {==}, C.spot_out(C.in_x(q), C.in_y(q), C.in_side(q), g), B.back(C.in_side(q)), None{}, t, e, l, o))}

# A block outside at a spot close to the phase conveyor.
def arrives(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +j: Nat, +t: B.Tile, +l: Game.Link, c: Close(p, l), +o: M.Yes(C.over_link(t, l)), own: C.At(B.shift(tiles), j, t) -> Empty, x: Cr.Sort(tiles, ins, outs, j, t)) -> Held(tiles, ins, outs, item, p, j, t):
  match x:
    case Inl{e}:
      Empty.absurd(Held(tiles, ins, outs, item, p, j, t), own(e))
    case Inr{(ge, Inl{(lt, (+m, (+q, (+eq, ex))))})}:
      to_ext(tiles, ins, outs, w, item, one, n, p, ep, si, cr, j, t, ge, l, c, o, m, q, eq, ex, C.bool_or(M.same_item(C.in_item(q), item)))
    case Inr{(ge, Inr{Inl{z}})}:
      Inr{(ge, Inr{Inr{z}})}
    case Inr{(ge, Inr{Inr{(hi, (+m, (+q, (+eq, (e, ah)))))}})}:
      to_sup(tiles, ins, outs, w, item, one, n, p, ep, si, cr, j, t, ge, l, c, o, m, q, eq, e, C.bool_or(M.same_item(C.in_item(q), item)))

def shut_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +j: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +o: Game.Rot, +z: M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o)))) -> Held(tiles, ins, outs, item, p, j, u):
  arrives(tiles, ins, outs, w, item, one, n, p, ep, si, cr, j, u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o), Inr{(o, {==})}, z, e => CW.off_side(tiles, ins, outs, w, n, p, ep, j, u, e, (o, z)), Cr.kind(tiles, ins, outs, w, j, u, eu))

# One step on from the phase conveyor or the supply of p, or from an outlet.
def shut_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +k: Nat, +d: Game.Rot, +n1: Nat, +j: Nat, +v: C.Stop, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), z: &o:Game.Rot -> M.Yes(C.over_link(u, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), o)))) -> Held(tiles, ins, outs, item, p, j, u):
  (+o, z1) = z
  shut_go(tiles, ins, outs, w, item, one, n, p, ep, si, cr, j, u, eu, o, z1)

def dead_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +p: P.Inlet, +j: Nat, +u: B.Tile, z: M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), j)) & Cr.Dead(outs, C.ground(tiles, ins, outs), u)) -> Held(tiles, ins, outs, item, p, j, u):
  (ge, x) = z
  Inr{(ge, Inr{Inr{x}})}

def sup_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +j: Nat, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +o: M.Yes(C.over_link(u, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{})))) -> Held(tiles, ins, outs, item, p, j, u):
  arrives(tiles, ins, outs, w, item, one, n, p, ep, si, cr, j, u, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), Inl{{==}}, o, e => Cr.rim_no(tiles, ins, outs, w, n, p, ep, C.G3{}, {==}, C.in_side(p), j, u, e, (%Equal.sym(Game.Link, C.step_link(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G3{}), B.back(C.in_side(p))), C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), C.far_cell(C.in_side(p), C.in_x(p), C.in_y(p))) : M.Yes(C.over_link(u, _))
    o)), Cr.kind(tiles, ins, outs, w, j, u, eu))

# ---- Where the item starts ----

def step_on(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +k: Nat, +d: Game.Rot, +n1: Nat, +t: B.Tile, +j: Nat, +v: C.Stop, +u: B.Tile, +eu: C.At(C.ground(tiles, ins, outs), j, u), +h: M.Yes(C.hopped(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v)), m: Mine(tiles, ins, outs, p, t)) -> Held(tiles, ins, outs, item, p, j, u):
  match m:
    case Inl{ex}:
      shut_on(tiles, ins, outs, w, item, one, n, p, ep, si, cr, k, d, n1, j, v, u, eu, CW.shut_side(tiles, ins, outs, item, k, d, n1, t, j, v, u, h, p, Cr.shut_at(tiles, ins, outs, w, n, p, ep, t, ex, cr)))
    case Inr{Inl{e}}:
      sup_on(tiles, ins, outs, w, item, one, n, p, ep, si, cr, j, u, eu, (%C.far_cell(C.in_side(p), C.in_x(p), C.in_y(p)) : M.Yes(C.over_link(u, _))
        C.ahead_belt(C.in_x(p), C.in_y(p), C.in_side(p), C.G3{}, B.back(C.in_side(p)), u, C.ground(tiles, ins, outs), item, k, d, n1, j, v, (%Equal.sym(B.Tile, C.supply_tile(C.in_x(p), C.in_y(p), C.in_side(p), C.G3{}), t, e) : M.Yes(C.hopped(_, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, j, v))
          h))))
    case Inr{Inr{Inl{z}}}:
      dead_on(tiles, ins, outs, item, p, j, u, Cr.void_dead(tiles, ins, outs, w, j, u, C.from_out_belt(tiles, ins, outs, w, t, z, item, k, d, n1, j, v, u, eu, h), Cr.kind(tiles, ins, outs, w, j, u, eu)))
    case Inr{Inr{Inr{z}}}:
      Empty.absurd(Held(tiles, ins, outs, item, p, j, u), C.from_void(t, C.ground(tiles, ins, outs), outs, z, item, k, d, n1, j, v, u, h))

def no_direct(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +m: Nat, +q: P.Inlet, +eq: C.InAt(ins, m, q), +sq: M.Yes(M.same_item(C.in_item(q), item)), +e: {C.entry_in(B.shift(tiles), q) == B.Direct{} : B.Entry}) -> Empty:
  CW.g3_not(C.G1{}, {==}, (%Equal.cong(B.Entry, C.Gap, C.gap_of, C.entry_in(B.shift(tiles), q), B.Direct{}, e) : {C.G3{} == _ : C.Gap}
    (%same_in(ins, item, one, n, p, ep, si, m, q, eq, sq) : {C.G3{} == C.gap_of(C.entry_in(B.shift(tiles), _)) : C.Gap}
      CW.cross_gap(tiles, ins, outs, w, n, p, ep, cr))))

def start_go(en: B.Entry, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +b: C.Stop, +m: Nat, +x: Nat, +y: Nat, +s: Game.Rot, +i: M.Item, +q: Rate.Rate, +e: C.InAt(ins, m, P.Inlet{x, y, s, i, q}), +c: Nat, +en1: {C.entry_in(B.shift(tiles), P.Inlet{x, y, s, i, q}) == en : B.Entry},
  +ex: {C.ext_in(B.shift(tiles), P.Inlet{x, y, s, i, q}) == C.ext(en, x, y, s) : Maybe<&2, B.Tile>}, ft: C.Fits(C.ext(en, x, y, s), C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), C.low(tiles, ins, outs), c), +h: M.Yes(M.same_item(B.lead_item(PF.led_lead(B.led(en, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), item) &&
    C.fed_here(C.lead_entry(PF.led_lead(B.led(en, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), C.ground(tiles, ins, outs), C.lead_dir(PF.led_lead(B.led(en, C.find_at(B.shift(tiles), C.port_cell(x, y), 0n), c, 4n+x, 4n+y, s, i, q))), b))) -> C.Fresh(tiles, ins, outs, item, b):
  match en:
    case B.Direct{}:
      +fh = C.fed_here(B.spot_index(C.find_at(B.shift(tiles), C.port_cell(x, y), 0n)), C.ground(tiles, ins, outs), B.back(s), b)
      Empty.absurd(C.Fresh(tiles, ins, outs, item, b), no_direct(tiles, ins, outs, w, item, one, n, p, ep, si, cr, m, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), en1))
    case B.Pushed{+k}:
      +fh = C.fed_here(Some{c}, C.ground(tiles, ins, outs), B.back(s), b)
      C.begin_ext(tiles, ins, outs, item, b, m, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), c, C.in_tile(k, x, y, s), ex, ft, M.right(M.same_item(i, item), fh, h))
    case B.Beamed{+k}:
      +fh = C.fed_here(Some{c}, C.ground(tiles, ins, outs), B.back(s), b)
      C.begin_ext(tiles, ins, outs, item, b, m, P.Inlet{x, y, s, i, q}, e, M.left(M.same_item(i, item), fh, h), c, C.far_tile(k, x, y, s), ex, ft, M.right(M.same_item(i, item), fh, h))

def start_in(q: P.Inlet, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +b: C.Stop, +m: Nat, +e: C.InAt(ins, m, q), +c: Nat, ft: C.Fits(C.ext_in(B.shift(tiles), q), C.ground(tiles, ins, outs), B.tlen(B.shift(tiles)), C.low(tiles, ins, outs), c), +h: M.Yes(M.same_item(B.lead_item(C.lead_in(B.shift(tiles), q, c)), item) && C.fed_here(C.lead_entry(C.lead_in(B.shift(tiles), q, c)), C.ground(tiles, ins, outs), C.lead_dir(C.lead_in(B.shift(tiles), q, c)), b))) -> C.Fresh(tiles, ins, outs, item, b):
  match q:
    case P.Inlet{+x, +y, +s, +i, +r}:
      start_go(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), s, r), tiles, ins, outs, w, item, one, n, p, ep, si, cr, b, m, x, y, s, i, r, e, c, {==}, {==}, ft, h)

def start_lead(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +b: C.Stop, +l: B.Lead, +h: M.Yes(M.same_item(B.lead_item(l), item) && C.fed_here(C.lead_entry(l), C.ground(tiles, ins, outs), C.lead_dir(l), b)), f: C.Fed(tiles, ins, outs, l)) -> C.Fresh(tiles, ins, outs, item, b):
  (+m, a) = f
  (+q, r) = a
  (+c, d) = r
  (+e, g) = d
  (+k, ft) = g
  start_in(q, tiles, ins, outs, w, item, one, n, p, ep, si, cr, b, m, e, c, ft, (%k : M.Yes(M.same_item(B.lead_item(_), item) && C.fed_here(C.lead_entry(_), C.ground(tiles, ins, outs), C.lead_dir(_), b))
    h))

def start_fed(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +b: C.Stop, h: C.FedBy(C.back_leads(tiles, ins), C.ground(tiles, ins, outs), item, b)) -> C.Fresh(tiles, ins, outs, item, b):
  (+m, a) = h
  (+l, r) = a
  (+e, g) = r
  start_lead(tiles, ins, outs, w, item, one, n, p, ep, si, cr, b, l, g, C.lead_fed(tiles, ins, outs, m, l, e))

def fresh_mine(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +b: C.Stop, +t: B.Tile, +et: C.At(C.ground(tiles, ins, outs), C.at_of(b), t), f: C.Fresh(tiles, ins, outs, item, b)) -> Held(tiles, ins, outs, item, p, C.at_of(b), t):
  (+m, h1) = f
  (+q, h2) = h1
  (+c, h3) = h2
  (+z, h4) = h3
  (+eq, h5) = h4
  (+sq, h6) = h5
  (+ex, h7) = h6
  (+ez, h8) = h7
  (lt, h9) = h8
  (+ge, sa) = h9
  +ec = {C.stop_at(B.block_of(z), c, B.back(C.in_side(q)), 0n, b, sa) : {C.at_of(b) == c : Nat}}
  Inr{((%Equal.sym(Nat, C.at_of(b), c, ec) : M.Yes(Nat.is_le(B.tlen(B.shift(tiles)), _))
    ge), Inl{(%C.at_same(C.ground(tiles, ins, outs), c, z, t, ez, (%ec : C.At(C.ground(tiles, ins, outs), _, t)
      et)) : {C.ext_in(B.shift(tiles), p) == Some{_} : Maybe<&2, B.Tile>}
        (%Equal.sym(P.Inlet, p, q, same_in(ins, item, one, n, p, ep, si, m, q, eq, sq)) : {C.ext_in(B.shift(tiles), _) == Some{z} : Maybe<&2, B.Tile>}
          ex))})}

# ---- The walk ----

def next(+a: C.Stop, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), b: C.Stop, +t: B.Tile, +u: B.Tile, +eb: C.At(C.ground(tiles, ins, outs), C.at_of(b), t), +ea: C.At(C.ground(tiles, ins, outs), C.at_of(a), u), +h: M.Yes(CL.step(C.ground(tiles, ins, outs), item, b, a)), x: Held(tiles, ins, outs, item, p, C.at_of(b), t)) -> Held(tiles, ins, outs, item, p, C.at_of(a), u):
  match b x:
    case b Inl{y}:
      Inl{y}
    case C.Stop{+k, +d, +n1} Inr{(ge, m)}:
      step_on(tiles, ins, outs, w, item, one, n, p, ep, si, cr, k, d, n1, t, C.at_of(a), a, u, ea, CW.hop_more(t, u, C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, C.at_of(a), a, CL.step_hop(C.ground(tiles, ins, outs), item, C.Stop{k, d, n1}, a, t, u, eb, ea, h)), m)

def walk(r: +List<C.Stop>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +a: C.Stop, +u: B.Tile, +ea: C.At(C.ground(tiles, ins, outs), C.at_of(a), u), +l: CL.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, r)) -> Held(tiles, ins, outs, item, p, C.at_of(a), u):
  match r:
    case Nil{}:
      fresh_mine(tiles, ins, outs, w, item, one, n, p, ep, si, cr, a, u, ea, start_fed(tiles, ins, outs, w, item, one, n, p, ep, si, cr, a, C.fed_lead(C.back_leads(tiles, ins), C.low(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, l)))
    case Con{+b, +r2}:
      +hs = {CL.live_step(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, r2, l) : M.Yes(CL.step(C.ground(tiles, ins, outs), item, b, a))}
      C.tile_do(List.get(&2, B.Tile, C.ground(tiles, ins, outs), C.at_of(b)), C.ground(tiles, ins, outs), C.at_of(b), item, {==}, CL.step_from(C.ground(tiles, ins, outs), item, b, a, hs), Held(tiles, ins, outs, item, p, C.at_of(a), u),
        +t => +eb => next(a, tiles, ins, outs, w, item, one, n, p, ep, si, cr, b, t, u, eb, ea, hs, walk(r2, tiles, ins, outs, w, item, one, n, p, ep, si, cr, b, t, eb, CL.live_rest(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, b, r2, l))))

def beside_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +item: M.Item, +p: P.Inlet, +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), h: Held(tiles, ins, outs, item, p, C.at_of(a), u)) -> Beside(ins, item, p):
  match h:
    case Inl{y}:
      y
    case Inr{(ge, m)}:
      Empty.absurd(Beside(ins, item, p), C.off(C.at_of(a), B.tlen(B.shift(tiles)), Empty, C.at_short(B.shift(tiles), C.at_of(a), u, eu), ge))

# A block of the print that gets the item of the crossed inlet.
def beside(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: C.World(tiles, ins, outs), +item: M.Item, +one: {B.inlets_of(ins, item) == 1n : Nat}, +n: Nat, +p: P.Inlet, +ep: C.InAt(ins, n, p), +si: M.Yes(M.same_item(C.in_item(p), item)), +cr: M.Yes(C.crossed_at(C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), C.in_x(p), C.in_y(p), C.in_side(p), C.in_rate(p))), +a: C.Stop, +u: B.Tile, +eu: C.At(B.shift(tiles), C.at_of(a), u), r: +List<C.Stop>, +l: CL.Lives(False{}, C.feeds_here(tiles, ins, outs), C.ground(tiles, ins, outs), item, a, r)) -> Beside(ins, item, p):
  beside_go(tiles, ins, outs, item, p, a, u, eu, walk(r, tiles, ins, outs, w, item, one, n, p, ep, si, cr, a, u, C.in_site(tiles, ins, outs, C.at_of(a), u, eu), l))
