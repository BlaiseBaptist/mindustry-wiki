import Base
import ./Arith.bend as A
import ./Beside.bend as Be
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakPick.bend as K
import ./LeakPlace.bend as L
import ./LeakVisit.bend as V
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Slope.bend as Sl
import ./Timing.bend as T
import ./Yield.bend as Y

# The belt outside the outlet that an unloader stands on, the void at its end, the inlets' feeds,
# and the number of smelters with power.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The outlet ----

def Way(-os: +List<P.Outlet>, -x: Nat, -y: Nat) -> Type:
  &m: Nat -> (&s: Game.Rot -> C.OutAt(os, m, P.Outlet{x, y, s}))

def way_on(-u: P.Outlet, -r: +List<P.Outlet>, -x: Nat, -y: Nat, h: Way(r, x, y)) -> Way(u <> r, x, y):
  (m, h1) = h
  (s, e) = h1
  (1n+m, (s, e))

def way_two(b: Bool, +u: Nat, +v: Nat, +d: Game.Rot, +r: +List<P.Outlet>, +x: Nat, +y: Nat, +e: {S.at_place(u, v, x, y) == b : Bool}, +h: Yes(Nat.is_le(1n, Nat.add(PF.bit(b), S.outs_at(r, x, y)))), f: Yes(Nat.is_le(1n, S.outs_at(r, x, y))) -> Way(r, x, y)) -> Way(P.Outlet{u, v, d} <> r, x, y):
  match b:
    case True{}:
      (0n, (d, (%Equal.sym(Nat, u, x, M.nat_sound(u, x, M.left(Nat.is_eq(u, x), Nat.is_eq(v, y), e))) : {Some{P.Outlet{_, v, d}} == Some{P.Outlet{x, y, d}} : Maybe<&2, P.Outlet>}
        %Equal.sym(Nat, v, y, M.nat_sound(v, y, M.right(Nat.is_eq(u, x), Nat.is_eq(v, y), e))) : {Some{P.Outlet{x, _, d}} == Some{P.Outlet{x, y, d}} : Maybe<&2, P.Outlet>}
        {==})))
    case False{}:
      way_on(P.Outlet{u, v, d}, r, x, y, f(h))

def way_of(os: +List<P.Outlet>, +x: Nat, +y: Nat, +h: Yes(Nat.is_le(1n, S.outs_at(os, x, y)))) -> Way(os, x, y):
  match os:
    case Nil{}:
      Empty.absurd(Way(Nil{}, x, y), M.clash(h))
    case Con{P.Outlet{+u, +v, +d}, +r}:
      way_two(S.at_place(u, v, x, y), u, v, d, r, x, y, {==}, h, +z => way_of(r, x, y, z))

# Its belt and its void stand among the blocks outside.
def Put(-ds: B.Drains, -x: Nat, -y: Nat, -s: Game.Rot) -> Type:
  (&j: Nat -> C.At(B.drain_extra(ds), j, C.out_tile(P.Outlet{x, y, s}))) & (&j: Nat -> C.At(B.voids_of(ds), j, C.void_tile(P.Outlet{x, y, s}, C.G2{})))

def put_here(ds: B.Drains, +x: Nat, +y: Nat, +s: Game.Rot) -> Put(B.drain(False{}, 4n+x, 4n+y, s, ds), x, y, s):
  match ds:
    case B.Drains{es, vs}:
      ((0n, {==}), (0n, {==}))

def put_later(b: Bool, -a: Nat, -c: Nat, -d: Game.Rot, ds: B.Drains, -x: Nat, -y: Nat, -s: Game.Rot, h: Put(ds, x, y, s)) -> Put(B.drain(b, a, c, d, ds), x, y, s):
  match b ds:
    case True{} B.Drains{es, vs}:
      (p, q) = h
      (j, e) = q
      (p, (1n+j, e))
    case False{} B.Drains{es, vs}:
      (p, q) = h
      (i, f) = p
      (j, e) = q
      ((1n+i, f), (1n+j, e))

def put_at(os: +List<P.Outlet>, m: Nat, +us: +List<B.Tile>, +x: Nat, +y: Nat, +s: Game.Rot, +e: C.OutAt(os, m, P.Outlet{x, y, s}), +n: No(B.faces_out(B.find(us, 0n, 4n+x, 4n+y), s))) -> Put(B.drains(os, us), x, y, s):
  match os m:
    case Nil{} +m:
      Empty.absurd(Put(B.Drains{Nil{}, Nil{}}, x, y, s), C.no_out(m, P.Outlet{x, y, s}, e))
    case Con{+u, +r} 0n:
      %Equal.sym(P.Outlet, u, P.Outlet{x, y, s}, C.outlet_eq(u, P.Outlet{x, y, s}, e)) : Put(B.drains(_ <> r, us), x, y, s)
      %Equal.sym(Bool, B.faces_out(B.find(us, 0n, 4n+x, 4n+y), s), False{}, n) : Put(B.drain(_, 4n+x, 4n+y, s, B.drains(r, us)), x, y, s)
      put_here(B.drains(r, us), x, y, s)
    case Con{P.Outlet{+a, +b, +c}, +r} 1n+k:
      put_later(B.faces_out(B.find(us, 0n, 4n+a, 4n+b), c), 4n+a, 4n+b, c, B.drains(r, us), x, y, s, put_at(r, k, us, x, y, s, e, n))

def unl_no_belt(b: B.Block, -r: Bool, +h: Yes(W.is_unl(b))) -> No(B.is_belt(b) && r):
  match b:
    case B.Smelter{}:
      Empty.absurd(No(B.is_belt(B.Smelter{}) && r), M.clash(h))
    case B.Node{}:
      Empty.absurd(No(B.is_belt(B.Node{}) && r), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(No(B.is_belt(B.Conveyor{}) && r), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(No(B.is_belt(B.Titanium{}) && r), M.clash(h))
    case B.Armored{}:
      Empty.absurd(No(B.is_belt(B.Armored{}) && r), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(No(B.is_belt(B.Plastanium{}) && r), M.clash(h))
    case B.Junction{}:
      Empty.absurd(No(B.is_belt(B.Junction{}) && r), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(No(B.is_belt(B.Bridge{}) && r), M.clash(h))
    case B.Phase{}:
      Empty.absurd(No(B.is_belt(B.Phase{}) && r), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(No(B.is_belt(B.Sorter{}) && r), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(No(B.is_belt(B.Inverted{}) && r), M.clash(h))
    case B.Router{}:
      Empty.absurd(No(B.is_belt(B.Router{}) && r), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(No(B.is_belt(B.Distributor{}) && r), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(No(B.is_belt(B.Overflow{}) && r), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(No(B.is_belt(B.Underflow{}) && r), M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd(No(B.is_belt(B.Driver{}) && r), M.clash(h))
    case B.Void{}:
      Empty.absurd(No(B.is_belt(B.Void{}) && r), M.clash(h))

def unl_faces(m: Maybe<&2, B.Spot>, +k: Nat, t: B.Tile, +s: Game.Rot, +e: {m == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}, +h: Yes(W.is_unl(B.block_of(t)))) -> No(B.faces_out(m, s)):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +o, +ls}:
      %Equal.sym(Maybe<&2, B.Spot>, m, Some{B.Spot{k, B.Tile{b, x, y, r, i, o, ls}}}, e) : No(B.faces_out(_, s))
      unl_no_belt(b, P.same_rot(r, s), h)

# ---- What the belt faces ----

def no_up(+n: Nat, x: Nat, +e: {1n+Nat.add(n, x) == x : Nat}) -> Empty:
  match x:
    case 0n:
      M.clash(Equal.trans(Bool, False{}, Nat.is_eq(1n+Nat.add(n, 0n), 0n), True{}, {==}, (%Equal.sym(Nat, 1n+Nat.add(n, 0n), 0n, e) : Yes(Nat.is_eq(_, 0n))
        {==})))
    case 1n++y:
      no_up(n, y, (%A.add_succ(n, y) : {_ == y : Nat}
        Equal.cong(Nat, Nat, A.pred, 1n+Nat.add(n, 1n+y), 1n+y, e)))

def link_x(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      x

def link_y(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      y

def turn_same(s: Game.Rot, d: Game.Rot, +x: Nat, +y: Nat, +e: {C.spot_out(x, y, s, C.G2{}) == C.step_link(C.spot_out(x, y, s, C.G1{}), d) : Game.Link}) -> {d == s : Game.Rot}:
  match s d:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, no_up(0n, 5n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{6n+x, 4n+y}, Game.Link{5n+x, 5n+y}, e)))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, no_up(1n, 4n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{6n+x, 4n+y}, Game.Link{4n+x, 4n+y}, e)))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, no_up(0n, 5n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{6n+x, 4n+y}, Game.Link{5n+x, 3n+y}, e)))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, no_up(0n, 4n+x, Equal.sym(Nat, 4n+x, 5n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{4n+x, 6n+y}, Game.Link{5n+x, 5n+y}, e))))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, no_up(0n, 3n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{4n+x, 6n+y}, Game.Link{3n+x, 5n+y}, e)))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, no_up(1n, 4n+y, Equal.cong(Game.Link, Nat, link_y, Game.Link{4n+x, 6n+y}, Game.Link{4n+x, 4n+y}, e)))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, no_up(1n, 2n+x, Equal.sym(Nat, 2n+x, 4n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{2n+x, 4n+y}, Game.Link{4n+x, 4n+y}, e))))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, no_up(0n, 2n+x, Equal.sym(Nat, 2n+x, 3n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{2n+x, 4n+y}, Game.Link{3n+x, 5n+y}, e))))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, no_up(0n, 2n+x, Equal.sym(Nat, 2n+x, 3n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{2n+x, 4n+y}, Game.Link{3n+x, 3n+y}, e))))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, no_up(0n, 4n+x, Equal.sym(Nat, 4n+x, 5n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{4n+x, 2n+y}, Game.Link{5n+x, 3n+y}, e))))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, no_up(1n, 2n+y, Equal.sym(Nat, 2n+y, 4n+y, Equal.cong(Game.Link, Nat, link_y, Game.Link{4n+x, 2n+y}, Game.Link{4n+x, 4n+y}, e))))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, no_up(0n, 3n+x, Equal.cong(Game.Link, Nat, link_x, Game.Link{4n+x, 2n+y}, Game.Link{3n+x, 3n+y}, e)))
    case Game.South{} Game.South{}:
      {==}

def is_some(m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      True{}

def set_here(f: B.Four, d: Game.Rot, +k: Nat) -> Yes(is_some(B.pick4(B.set4(f, d, k), d))):
  match f d:
    case B.Four{e, n, w, s} Game.East{}:
      {==}
    case B.Four{e, n, w, s} Game.North{}:
      {==}
    case B.Four{e, n, w, s} Game.West{}:
      {==}
    case B.Four{e, n, w, s} Game.South{}:
      {==}

def set_keep(f: B.Four, c: Game.Rot, +k: Nat, d: Game.Rot, +h: Yes(is_some(B.pick4(f, d)))) -> Yes(is_some(B.pick4(B.set4(f, c, k), d))):
  match f c d:
    case B.Four{e, n, w, s} Game.East{} Game.East{}:
      {==}
    case B.Four{e, n, w, s} Game.East{} Game.North{}:
      h
    case B.Four{e, n, w, s} Game.East{} Game.West{}:
      h
    case B.Four{e, n, w, s} Game.East{} Game.South{}:
      h
    case B.Four{e, n, w, s} Game.North{} Game.East{}:
      h
    case B.Four{e, n, w, s} Game.North{} Game.North{}:
      {==}
    case B.Four{e, n, w, s} Game.North{} Game.West{}:
      h
    case B.Four{e, n, w, s} Game.North{} Game.South{}:
      h
    case B.Four{e, n, w, s} Game.West{} Game.East{}:
      h
    case B.Four{e, n, w, s} Game.West{} Game.North{}:
      h
    case B.Four{e, n, w, s} Game.West{} Game.West{}:
      {==}
    case B.Four{e, n, w, s} Game.West{} Game.South{}:
      h
    case B.Four{e, n, w, s} Game.South{} Game.East{}:
      h
    case B.Four{e, n, w, s} Game.South{} Game.North{}:
      h
    case B.Four{e, n, w, s} Game.South{} Game.West{}:
      h
    case B.Four{e, n, w, s} Game.South{} Game.South{}:
      {==}

def front_here(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +d: Game.Rot, +e: {m == Some{d} : Maybe<&2, Game.Rot>}) -> Yes(is_some(B.pick4(B.four(B.way_if(m, k, ws)), d))):
  %Equal.sym(Maybe<&2, Game.Rot>, m, Some{d}, e) : Yes(is_some(B.pick4(B.four(B.way_if(_, k, ws)), d)))
  set_here(B.four(ws), d, k)

def front_past(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +d: Game.Rot, +h: Yes(is_some(B.pick4(B.four(ws), d)))) -> Yes(is_some(B.pick4(B.four(B.way_if(m, k, ws)), d))):
  match m:
    case None{}:
      h
    case Some{+c}:
      set_keep(B.four(ws), c, k, d, h)

def front_some(qs: +List<B.Tile>, m: Nat, +k: Nat, +p: B.Tile, +q: B.Tile, +d: Game.Rot, +e: W.TileAt(qs, m, q), +h: {B.touching(p, q) == Some{d} : Maybe<&2, Game.Rot>}) -> Yes(is_some(B.pick4(B.four(B.near(qs, k, p)), d))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, q, Yes(is_some(B.pick4(B.four(Nil{}), d))), e)
    case Con{+u, +r} 0n:
      front_here(B.touching(p, u), k, B.near(r, 1n+k, p), d, (%Equal.sym(B.Tile, u, q, W.tile_same(u, q, e)) : {B.touching(p, _) == Some{d} : Maybe<&2, Game.Rot>}
        h))
    case Con{+u, +r} 1n+j:
      front_past(B.touching(p, u), k, B.near(r, 1n+k, p), d, front_some(r, j, 1n+k, p, q, d, e, h))

# A side that is seen, in the direction the cells give.
def side_is(m: Maybe<&2, Game.Rot>, +s: Game.Rot, +h: Yes(W.touched(m)), f: @d: Game.Rot -> {m == Some{d} : Maybe<&2, Game.Rot>} -> {d == s : Game.Rot}) -> {m == Some{s} : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      Empty.absurd({None{} == Some{s} : Maybe<&2, Game.Rot>}, M.clash(h))
    case Some{+d}:
      %f(d)({==}) : {Some{d} == Some{_} : Maybe<&2, Game.Rot>}
      {==}

def belt_void(s: Game.Rot, +x: Nat, +y: Nat) -> Yes(B.is_side(B.touching(C.out_tile(P.Outlet{x, y, s}), C.void_tile(P.Outlet{x, y, s}, C.G2{})))):
  match s:
    case Game.East{}:
      Be.next_to(Game.East{}, B.Conveyor{}, B.Void{}, 4n+x, 3n+y, Game.East{}, None{}, None{}, Nil{}, Game.East{}, None{}, {==}, {==})
    case Game.North{}:
      Be.next_to(Game.North{}, B.Conveyor{}, B.Void{}, 3n+x, 4n+y, Game.North{}, None{}, None{}, Nil{}, Game.North{}, None{}, {==}, {==})
    case Game.West{}:
      Be.next_to(Game.West{}, B.Conveyor{}, B.Void{}, 2n+x, 3n+y, Game.West{}, None{}, None{}, Nil{}, Game.West{}, None{}, {==}, {==})
    case Game.South{}:
      Be.next_to(Game.South{}, B.Conveyor{}, B.Void{}, 3n+x, 2n+y, Game.South{}, None{}, None{}, Nil{}, Game.South{}, None{}, {==}, {==})

def unl_belt(s: Game.Rot, +b: B.Block, +x: Nat, +y: Nat, r1: Game.Rot, i1: Maybe<&2, M.Item>, t1: Maybe<&2, Game.Link>, l1: +List<Game.Link>, +sb: {B.size(b) == 1n : Nat}) -> Yes(B.is_side(B.touching(B.Tile{b, 4n+x, 4n+y, r1, i1, t1, l1}, C.out_tile(P.Outlet{x, y, s})))):
  match s:
    case Game.East{}:
      Be.next_to(Game.East{}, b, B.Conveyor{}, 3n+x, 3n+y, r1, i1, t1, l1, Game.East{}, None{}, sb, {==})
    case Game.North{}:
      Be.next_to(Game.North{}, b, B.Conveyor{}, 3n+x, 3n+y, r1, i1, t1, l1, Game.North{}, None{}, sb, {==})
    case Game.West{}:
      Be.next_to(Game.West{}, b, B.Conveyor{}, 3n+x, 3n+y, r1, i1, t1, l1, Game.West{}, None{}, sb, {==})
    case Game.South{}:
      Be.next_to(Game.South{}, b, B.Conveyor{}, 3n+x, 3n+y, r1, i1, t1, l1, Game.South{}, None{}, sb, {==})

def void_ahead(+x: Nat, +y: Nat, +s: Game.Rot) -> {B.touching(C.out_tile(P.Outlet{x, y, s}), C.void_tile(P.Outlet{x, y, s}, C.G2{})) == Some{s} : Maybe<&2, Game.Rot>}:
  side_is(B.touching(C.out_tile(P.Outlet{x, y, s}), C.void_tile(P.Outlet{x, y, s}, C.G2{})), s, Be.side_touched(B.touching(C.out_tile(P.Outlet{x, y, s}), C.void_tile(P.Outlet{x, y, s}, C.G2{})), belt_void(s, x, y)), +d => +e =>
    turn_same(s, d, x, y, L.one_cell(C.spot_out(x, y, s, C.G2{}), C.step_link(C.spot_out(x, y, s, C.G1{}), d), B.Void{}, s, None{}, {==},
      C.fronts(s, C.G1{}, x, y, d, C.void_tile(P.Outlet{x, y, s}, C.G2{}), B.Conveyor{}, s, None{}, {==}, L.on_some(B.touching(C.out_tile(P.Outlet{x, y, s}), C.void_tile(P.Outlet{x, y, s}, C.G2{})), d, e)))))

def ahead_tile(q: Maybe<&2, B.Tile>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +x: Nat, +y: Nat, +s: Game.Rot, +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{x, y, s}, C.G2{})), +j: Nat, +e: {List.get(&2, B.Tile, C.ground(T, I, Os), j) == q : Maybe<&2, B.Tile>}, +k: Yes(H.touches(q, C.out_tile(P.Outlet{x, y, s}), s))) -> {Some{j} == Some{v} : Maybe<&2, Nat>}:
  match q:
    case None{}:
      Empty.absurd({Some{j} == Some{v} : Maybe<&2, Nat>}, M.clash(k))
    case Some{+t}:
      %C.one_block(C.ground(T, I, Os), j, v, t, C.void_tile(P.Outlet{x, y, s}, C.G2{}), C.spot_out(x, y, s, C.G2{}), e, ev, (%C.next_cell(s, x, y) : Yes(C.over_link(t, _))
        C.fronts(s, C.G1{}, x, y, s, t, B.Conveyor{}, s, None{}, {==}, k)), C.self_over(C.spot_out(x, y, s, C.G2{}), B.Void{}, s, None{}, {==}), C.world_apart(T, I, Os, w)) : {Some{j} == Some{_} : Maybe<&2, Nat>}
      {==}

def ahead_is(m: Maybe<&2, Nat>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +x: Nat, +y: Nat, +s: Game.Rot, +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{x, y, s}, C.G2{})), +h: Yes(is_some(m)), +k: Yes(H.side_ok(m, s, C.ground(T, I, Os), C.out_tile(P.Outlet{x, y, s})))) -> {m == Some{v} : Maybe<&2, Nat>}:
  match m:
    case None{}:
      Empty.absurd({None{} == Some{v} : Maybe<&2, Nat>}, M.clash(h))
    case Some{+j}:
      ahead_tile(List.get(&2, B.Tile, C.ground(T, I, Os), j), T, I, Os, w, x, y, s, v, ev, j, {==}, k)

def side_front(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +x: Nat, +y: Nat, +s: Game.Rot, +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{x, y, s}, C.G2{}))) -> {B.pick4(B.four(B.near(C.ground(T, I, Os), 0n, C.out_tile(P.Outlet{x, y, s}))), s) == Some{v} : Maybe<&2, Nat>}:
  ahead_is(B.pick4(B.four(B.near(C.ground(T, I, Os), 0n, C.out_tile(P.Outlet{x, y, s}))), s), T, I, Os, w, x, y, s, v, ev,
    front_some(C.ground(T, I, Os), v, 0n, C.out_tile(P.Outlet{x, y, s}), C.void_tile(P.Outlet{x, y, s}, C.G2{}), s, ev, void_ahead(x, y, s)), C.near_side(C.ground(T, I, Os), C.out_tile(P.Outlet{x, y, s}), s))

# ---- The parts of the belt and the void ----

def loose(any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +h: No(B.stack_block(B.block_of(t)))) -> {C.full_part(any, ts, on, k, t) == C.raw_part(ts, on, k, t) : B.Part}:
  match any:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, B.stack_block(B.block_of(t)), False{}, h) : {B.stacked(_, C.raw_part(ts, on, k, t), B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k}), C.ahead_of(ts, t), B.near(ts, 0n, t)) == C.raw_part(ts, on, k, t) : B.Part}
      {==}

def part_raw(+ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +e: C.At(ts, k, t), +h: No(B.stack_block(B.block_of(t)))) -> {List.get(&2, B.Part, C.site_parts(ts, on), k) == Some{C.raw_part(ts, on, k, t)} : Maybe<&2, B.Part>}:
  %loose(B.has_tray(ts), ts, on, k, t, h) : {List.get(&2, B.Part, C.site_parts(ts, on), k) == Some{_} : Maybe<&2, B.Part>}
  C.part_here(ts, on, k, t, e)

def no_belt(l: Game.Link, +s: Game.Rot, +r: Game.Rot) -> No(B.belt_facing(Some{B.outside(B.Void{}, l, s, None{})}, r)):
  match l:
    case Game.Link{x, y}:
      {==}

def mouth_raw(l: Game.Link, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +s: Game.Rot, +v: Nat, +m: Game.Link, +ev: C.At(ts, v, B.outside(B.Void{}, m, s, None{})), +f: {B.pick4(B.four(B.near(ts, 0n, B.outside(B.Conveyor{}, l, s, None{}))), s) == Some{v} : Maybe<&2, Nat>}) ->
    {Some{C.raw_part(ts, on, k, B.outside(B.Conveyor{}, l, s, None{}))} == K.mouth_part(v, s) : Maybe<&2, B.Part>}:
  match l:
    case Game.Link{+x, +y}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.near(ts, 0n, B.outside(B.Conveyor{}, Game.Link{x, y}, s, None{}))), s), Some{v}, f) : {Some{B.track(18790482, False{}, s, _, ts)} == K.mouth_part(v, s) : Maybe<&2, B.Part>}
      %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, v), Some{B.outside(B.Void{}, m, s, None{})}, ev) : {Some{B.Track{18790482, False{}, s, Some{v}, B.belt_facing(_, s)}} == K.mouth_part(v, s) : Maybe<&2, B.Part>}
      %Equal.sym(Bool, B.belt_facing(Some{B.outside(B.Void{}, m, s, None{})}, s), False{}, no_belt(m, s, s)) : {Some{B.Track{18790482, False{}, s, Some{v}, _}} == K.mouth_part(v, s) : Maybe<&2, B.Part>}
      {==}

def no_stack(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +h: No(B.stack_block(b))) -> No(B.stack_block(B.block_of(B.outside(b, l, r, to)))):
  match l:
    case Game.Link{x, y}:
      h

def mouth(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +x: Nat, +y: Nat, +s: Game.Rot, +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{x, y, s})), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{x, y, s}, C.G2{}))) -> {List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), o) == K.mouth_part(v, s) : Maybe<&2, B.Part>}:
  Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), o), Some{C.raw_part(C.ground(T, I, Os), on, o, C.out_tile(P.Outlet{x, y, s}))}, K.mouth_part(v, s),
    part_raw(C.ground(T, I, Os), on, o, C.out_tile(P.Outlet{x, y, s}), eo, no_stack(C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, s, None{}, {==})),
    mouth_raw(C.spot_out(x, y, s, C.G1{}), C.ground(T, I, Os), on, o, s, v, C.spot_out(x, y, s, C.G2{}), ev, side_front(T, I, Os, w, x, y, s, v, ev)))

def sink_raw(l: Game.Link, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +s: Game.Rot) -> {Some{C.raw_part(ts, on, k, B.outside(B.Void{}, l, s, None{}))} == Some{B.Sink{}} : Maybe<&2, B.Part>}:
  match l:
    case Game.Link{x, y}:
      {==}

def sink(+ts: +List<B.Tile>, +on: +List<Bool>, +l: Game.Link, +s: Game.Rot, +v: Nat, +ev: C.At(ts, v, B.outside(B.Void{}, l, s, None{}))) -> {List.get(&2, B.Part, C.site_parts(ts, on), v) == Some{B.Sink{}} : Maybe<&2, B.Part>}:
  Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), v), Some{C.raw_part(ts, on, v, B.outside(B.Void{}, l, s, None{}))}, Some{B.Sink{}},
    part_raw(ts, on, v, B.outside(B.Void{}, l, s, None{}), ev, no_stack(l, B.Void{}, s, None{}, {==})), sink_raw(l, ts, on, v, s))
