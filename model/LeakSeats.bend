import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakGroup.bend as G
import ./LeakHollow.bend as Ho
import ./LeakLists.bend as LL
import ./LeakMate.bend as J
import ./LeakMates.bend as Q
import ./LeakMouth.bend as Mo
import ./LeakNear.bend as N
import ./LeakPick.bend as K
import ./LeakPlace.bend as L
import ./LeakSetup.bend as Se
import ./LeakStill.bend as R
import ./LeakVisit.bend as V
import ./LeakWhole.bend as Wh
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Timing.bend as T
import ./Tight.bend as Ti

# The blocks beside the unloader k, sorted: the smelters with the other unloaders that serve them, and
# the rest. What LeakSetup asks about these lists.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- What stands outside ----

def dull(+b: B.Block) -> Bool:
  B.is_belt(b) || (C.is_span(b) || C.is_void(b))

def dull_sm(b: B.Block, +h: Yes(dull(b)), +g: Yes(PF.smelts(b))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(h)
    case B.Node{}:
      M.clash(g)
    case B.Conveyor{}:
      M.clash(g)
    case B.Titanium{}:
      M.clash(g)
    case B.Armored{}:
      M.clash(g)
    case B.Plastanium{}:
      M.clash(g)
    case B.Junction{}:
      M.clash(g)
    case B.Bridge{}:
      M.clash(g)
    case B.Phase{}:
      M.clash(g)
    case B.Sorter{}:
      M.clash(g)
    case B.Inverted{}:
      M.clash(g)
    case B.Router{}:
      M.clash(g)
    case B.Distributor{}:
      M.clash(g)
    case B.Overflow{}:
      M.clash(g)
    case B.Underflow{}:
      M.clash(g)
    case B.Unloader{}:
      M.clash(g)
    case B.Driver{}:
      M.clash(g)
    case B.Void{}:
      M.clash(g)

def dull_unl(b: B.Block, +h: Yes(dull(b)), +g: Yes(W.is_unl(b))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(g)
    case B.Node{}:
      M.clash(g)
    case B.Conveyor{}:
      M.clash(g)
    case B.Titanium{}:
      M.clash(g)
    case B.Armored{}:
      M.clash(g)
    case B.Plastanium{}:
      M.clash(g)
    case B.Junction{}:
      M.clash(g)
    case B.Bridge{}:
      M.clash(g)
    case B.Phase{}:
      M.clash(g)
    case B.Sorter{}:
      M.clash(g)
    case B.Inverted{}:
      M.clash(g)
    case B.Router{}:
      M.clash(g)
    case B.Distributor{}:
      M.clash(g)
    case B.Overflow{}:
      M.clash(g)
    case B.Underflow{}:
      M.clash(g)
    case B.Unloader{}:
      M.clash(h)
    case B.Driver{}:
      M.clash(g)
    case B.Void{}:
      M.clash(g)

def dull_stack(b: B.Block, +h: Yes(dull(b))) -> No(B.stack_block(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      Empty.absurd(No(True{}), M.clash(h))
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def dull_belt(+b: B.Block, +h: Yes(B.is_belt(b))) -> Yes(dull(b)):
  PF.or_l(B.is_belt(b), C.is_span(b) || C.is_void(b), h)

def dull_span(+b: B.Block, +h: Yes(C.is_span(b))) -> Yes(dull(b)):
  PF.or_r(B.is_belt(b), C.is_span(b) || C.is_void(b), PF.or_l(C.is_span(b), C.is_void(b), h))

def dull_out(+l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +h: Yes(dull(b)), +q: B.Tile, +e: {B.outside(b, l, r, to) == q : B.Tile}) -> Yes(dull(B.block_of(q))):
  %e : Yes(dull(B.block_of(_)))
  %Equal.sym(B.Block, B.block_of(B.outside(b, l, r, to)), b, L.kind_is(l, b, r, to)) : Yes(dull(_))
  h

def dull_drain(op: P.Outlet, +q: B.Tile, +e: {C.out_tile(op) == q : B.Tile}) -> Yes(dull(B.block_of(q))):
  match op:
    case P.Outlet{+x, +y, +s}:
      dull_out(C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, s, None{}, {==}, q, e)

def dull_void(op: P.Outlet, +g: C.Gap, +q: B.Tile, +e: {C.void_tile(op, g) == q : B.Tile}) -> Yes(dull(B.block_of(q))):
  match op:
    case P.Outlet{+x, +y, +s}:
      dull_out(C.spot_out(x, y, s, g), B.Void{}, s, None{}, {==}, q, e)

def dull_fed(+I: +List<P.Inlet>, +Os: +List<P.Outlet>, +ts: +List<B.Tile>, +q: B.Tile, h: C.BeltIn(I, q) | (C.SpanIn(I, q) | C.BeltOut(Os, ts, q))) -> Yes(dull(B.block_of(q))):
  match h:
    case Inl{z}:
      (n, h1) = z
      (+p, h2) = h1
      (e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      dull_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), b, B.back(C.in_side(p)), None{}, dull_belt(b, kb), q, eq)
    case Inr{Inl{z}}:
      (n, h1) = z
      (+p, h2) = h1
      (e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      dull_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), b, B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, dull_span(b, kb), q, eq)
    case Inr{Inr{z}}:
      (n, h1) = z
      (op, h2) = h1
      (e, h3) = h2
      (+eq, h4) = h3
      dull_drain(op, q, eq)

def dull_supply(+I: +List<P.Inlet>, +us: +List<B.Tile>, +ts: +List<B.Tile>, +m: Nat, +q: B.Tile, h: C.Supply(I, us, ts, m, q)) -> Yes(dull(B.block_of(q))):
  (n, h1) = h
  (+p, h2) = h1
  (e, h3) = h2
  (+eq, ah) = h3
  dull_out(C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(us, p))), B.Conveyor{}, B.back(C.in_side(p)), None{}, {==}, q, eq)

def dull_sink(+Os: +List<P.Outlet>, +q: B.Tile, h: C.Voided(Os, q)) -> Yes(dull(B.block_of(q))):
  (n, h1) = h
  (op, h2) = h1
  (+g, h3) = h2
  (e, +eq) = h3
  dull_void(op, g, q, eq)

def Seat(+T: +List<B.Tile>, +j: Nat, +q: B.Tile) -> Type:
  M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, B.tlen(B.shift(T))))) | Yes(dull(B.block_of(q)))

def seat2(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +j: Nat, +q: B.Tile, r: C.Role(T, I, Os, j, q)) -> Seat(T, j, q):
  match r:
    case Inl{z}:
      (a, l) = z
      Inl{(a, l)}
    case Inr{Inl{z}}:
      (a, h) = z
      Inr{dull_fed(I, Os, C.ground(T, I, Os), q, h)}
    case Inr{Inr{Inl{z}}}:
      (a, h) = z
      Inr{dull_supply(I, B.shift(T), C.ground(T, I, Os), C.low(T, I, Os), q, h)}
    case Inr{Inr{Inr{h}}}:
      Inr{dull_sink(Os, q, h)}

# A block of the print, or a belt, a bridge or a void outside.
def seat(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +j: Nat, +q: B.Tile, +e: C.At(C.ground(T, I, Os), j, q)) -> Seat(T, j, q):
  seat2(T, I, Os, w, j, q, C.role(T, I, Os, w, j, q, e))

def sm_own(+T: +List<B.Tile>, +j: Nat, +q: B.Tile, +g: Yes(PF.sm(q)), s: Seat(T, j, q)) -> M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, B.tlen(B.shift(T))))):
  match s:
    case Inl{z}:
      z
    case Inr{h}:
      Empty.absurd(M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, B.tlen(B.shift(T))))), dull_sm(B.block_of(q), h, g))

def unl_own(+T: +List<B.Tile>, +j: Nat, +q: B.Tile, +g: Yes(W.is_unl(B.block_of(q))), s: Seat(T, j, q)) -> M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, B.tlen(B.shift(T))))):
  match s:
    case Inl{z}:
      z
    case Inr{h}:
      Empty.absurd(M.Both(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, B.tlen(B.shift(T))))), dull_unl(B.block_of(q), h, g))

def at_in(-A: Data, -B1: Data, h: M.Both(A, B1)) -> A:
  (a, b) = h
  a

def lt_in(-A: Data, -B1: Data, h: M.Both(A, B1)) -> B1:
  (a, b) = h
  b

# ---- Parts and cells by kind ----

def sm_no_unl(b: B.Block, +h: Yes(PF.smelts(b)), +g: Yes(W.is_unl(b))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(g)
    case B.Node{}:
      M.clash(h)
    case B.Conveyor{}:
      M.clash(h)
    case B.Titanium{}:
      M.clash(h)
    case B.Armored{}:
      M.clash(h)
    case B.Plastanium{}:
      M.clash(h)
    case B.Junction{}:
      M.clash(h)
    case B.Bridge{}:
      M.clash(h)
    case B.Phase{}:
      M.clash(h)
    case B.Sorter{}:
      M.clash(h)
    case B.Inverted{}:
      M.clash(h)
    case B.Router{}:
      M.clash(h)
    case B.Distributor{}:
      M.clash(h)
    case B.Overflow{}:
      M.clash(h)
    case B.Underflow{}:
      M.clash(h)
    case B.Unloader{}:
      M.clash(h)
    case B.Driver{}:
      M.clash(h)
    case B.Void{}:
      M.clash(h)

def plain_unl(b: B.Block, +h: Yes(PF.smelts(b) || B.is_node(b)), +g: Yes(W.is_unl(b))) -> Empty:
  match b:
    case B.Smelter{}:
      M.clash(g)
    case B.Node{}:
      M.clash(g)
    case B.Conveyor{}:
      M.clash(g)
    case B.Titanium{}:
      M.clash(g)
    case B.Armored{}:
      M.clash(g)
    case B.Plastanium{}:
      M.clash(g)
    case B.Junction{}:
      M.clash(g)
    case B.Bridge{}:
      M.clash(g)
    case B.Phase{}:
      M.clash(g)
    case B.Sorter{}:
      M.clash(g)
    case B.Inverted{}:
      M.clash(g)
    case B.Router{}:
      M.clash(g)
    case B.Distributor{}:
      M.clash(g)
    case B.Overflow{}:
      M.clash(g)
    case B.Underflow{}:
      M.clash(g)
    case B.Unloader{}:
      M.clash(h)
    case B.Driver{}:
      M.clash(g)
    case B.Void{}:
      M.clash(g)

def plain_stack(b: B.Block, +h: Yes(PF.smelts(b) || B.is_node(b))) -> No(B.stack_block(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      Empty.absurd(No(True{}), M.clash(h))
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def unl_stack(b: B.Block, +h: Yes(W.is_unl(b))) -> No(B.stack_block(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      Empty.absurd(No(True{}), M.clash(h))
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def sm_stack(b: B.Block, +h: Yes(PF.smelts(b))) -> No(B.stack_block(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      Empty.absurd(No(True{}), M.clash(h))
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def Oven1(-p: B.Part) -> Data:
  Sigma<&2, &2, Bool, on => Sigma<&2, &2, +List<B.Way>, near => {Some{p} == Some{B.Oven{on, 1, 40, near}} : Maybe<&2, B.Part>}>>

def oven_raw(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +h: Yes(PF.smelts(b))) -> Oven1(B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)):
  match b:
    case B.Smelter{}:
      (on, (ws, {==}))
    case B.Node{}:
      Empty.absurd(Oven1(B.part_of(B.Node{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(Oven1(B.part_of(B.Conveyor{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(Oven1(B.part_of(B.Titanium{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Armored{}:
      Empty.absurd(Oven1(B.part_of(B.Armored{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(Oven1(B.part_of(B.Plastanium{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Junction{}:
      Empty.absurd(Oven1(B.part_of(B.Junction{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(Oven1(B.part_of(B.Bridge{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Phase{}:
      Empty.absurd(Oven1(B.part_of(B.Phase{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(Oven1(B.part_of(B.Sorter{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(Oven1(B.part_of(B.Inverted{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Router{}:
      Empty.absurd(Oven1(B.part_of(B.Router{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(Oven1(B.part_of(B.Distributor{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(Oven1(B.part_of(B.Overflow{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(Oven1(B.part_of(B.Underflow{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(Oven1(B.part_of(B.Unloader{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Driver{}:
      Empty.absurd(Oven1(B.part_of(B.Driver{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))
    case B.Void{}:
      Empty.absurd(Oven1(B.part_of(B.Void{}, rot, it, t, M.Nominal{}, ts, j, on, ws)), M.clash(h))

def oven_put(+P: +List<B.Part>, +j: Nat, +p: B.Part, +e: {List.get(&2, B.Part, P, j) == Some{p} : Maybe<&2, B.Part>}, h: Oven1(p)) -> Q.Oven(j, P):
  (on, h1) = h
  (near, f) = h1
  (on, (near, Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, P, j), Some{p}, Some{B.Oven{on, 1, 40, near}}, e, f)))

def oven_at(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +q: B.Tile, +e: C.At(ts, j, q), +h: Yes(PF.sm(q))) -> Q.Oven(j, C.site_parts(ts, on)):
  oven_put(C.site_parts(ts, on), j, C.raw_part(ts, on, j, q), Mo.part_raw(ts, on, j, q, e, sm_stack(B.block_of(q), h)), oven_raw(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), h))

def lift_raw(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +h: Yes(W.is_unl(b))) -> {Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}:
  match b:
    case B.Smelter{}:
      Empty.absurd({Some{B.part_of(B.Smelter{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Node{}:
      Empty.absurd({Some{B.part_of(B.Node{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({Some{B.part_of(B.Conveyor{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({Some{B.part_of(B.Titanium{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({Some{B.part_of(B.Armored{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({Some{B.part_of(B.Plastanium{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({Some{B.part_of(B.Junction{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({Some{B.part_of(B.Bridge{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({Some{B.part_of(B.Phase{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({Some{B.part_of(B.Sorter{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({Some{B.part_of(B.Inverted{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Router{}:
      Empty.absurd({Some{B.part_of(B.Router{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({Some{B.part_of(B.Distributor{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({Some{B.part_of(B.Overflow{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({Some{B.part_of(B.Underflow{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({Some{B.part_of(B.Driver{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))
    case B.Void{}:
      Empty.absurd({Some{B.part_of(B.Void{}, rot, it, t, M.Nominal{}, ts, j, on, ws)} == Some{B.Lifter{it, 11, 60}} : Maybe<&2, B.Part>}, M.clash(h))

def lift_at(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +q: B.Tile, +e: C.At(ts, j, q), +h: Yes(W.is_unl(B.block_of(q)))) -> {List.get(&2, B.Part, C.site_parts(ts, on), j) == Some{B.Lifter{B.set_of(q), 11, 60}} : Maybe<&2, B.Part>}:
  Equal.trans(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), j), Some{C.raw_part(ts, on, j, q)}, Some{B.Lifter{B.set_of(q), 11, 60}}, Mo.part_raw(ts, on, j, q, e, unl_stack(B.block_of(q), h)),
    lift_raw(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), h))

def loose_raw(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +h: No(B.stack_block(b))) -> Yes(R.unstacked(Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)})):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      Empty.absurd(Yes(R.unstacked(Some{B.part_of(B.Plastanium{}, rot, it, t, M.Nominal{}, ts, j, on, ws)})), A.true_false(h))
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def loose_at(+ts: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +q: B.Tile, +e: C.At(ts, j, q), +h: No(B.stack_block(B.block_of(q)))) -> Yes(R.unstacked(List.get(&2, B.Part, C.site_parts(ts, on), j))):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), j), Some{C.raw_part(ts, on, j, q)}, Mo.part_raw(ts, on, j, q, e, h)) : Yes(R.unstacked(_))
  loose_raw(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, j, B.bool_at(on, j), B.near(ts, 0n, q), h)

def smelt_cell(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +row: +List<Nat>, +h: Yes(PF.smelts(b))) -> {B.fresh(b, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({B.fresh(B.Node{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.fresh(B.Conveyor{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.fresh(B.Titanium{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.fresh(B.Armored{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.fresh(B.Plastanium{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.fresh(B.Junction{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.fresh(B.Bridge{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.fresh(B.Phase{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.fresh(B.Sorter{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.fresh(B.Inverted{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.fresh(B.Router{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.fresh(B.Distributor{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.fresh(B.Overflow{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.fresh(B.Underflow{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.fresh(B.Unloader{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.fresh(B.Driver{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.fresh(B.Void{}, rot, ws, row) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))

def lift_cell(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +row: +List<Nat>, +h: Yes(W.is_unl(b))) -> {B.fresh(b, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.fresh(B.Smelter{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.fresh(B.Node{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.fresh(B.Conveyor{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.fresh(B.Titanium{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.fresh(B.Armored{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.fresh(B.Plastanium{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.fresh(B.Junction{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.fresh(B.Bridge{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.fresh(B.Phase{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.fresh(B.Sorter{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.fresh(B.Inverted{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.fresh(B.Router{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.fresh(B.Distributor{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.fresh(B.Overflow{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.fresh(B.Underflow{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({B.fresh(B.Driver{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.fresh(B.Void{}, rot, ws, row) == B.Lift{0, M.Silicon{}, B.ranks(B.partners(ws, row))} : B.Cell}, M.clash(h))

def hollow_flips(rot: Game.Rot) -> Yes(Ho.hollow(Some{B.flips_of(rot)})):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def hollow_cell(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +row: +List<Nat>, +h: Yes(Bool.not(PF.smelts(b)))) -> Yes(Ho.hollow(Some{B.fresh(b, rot, ws, row)})):
  match b:
    case B.Smelter{}:
      h
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      hollow_flips(rot)
    case B.Inverted{}:
      hollow_flips(rot)
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      hollow_flips(rot)
    case B.Underflow{}:
      hollow_flips(rot)
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def sm_ups(b: B.Block, +h: Yes(PF.smelts(b))) -> Yes(B.updates(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd(Yes(B.updates(B.Node{})), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(Yes(B.updates(B.Conveyor{})), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(Yes(B.updates(B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(Yes(B.updates(B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(Yes(B.updates(B.Plastanium{})), M.clash(h))
    case B.Junction{}:
      Empty.absurd(Yes(B.updates(B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(Yes(B.updates(B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(Yes(B.updates(B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(Yes(B.updates(B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(Yes(B.updates(B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(Yes(B.updates(B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(Yes(B.updates(B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(Yes(B.updates(B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(Yes(B.updates(B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(Yes(B.updates(B.Unloader{})), M.clash(h))
    case B.Driver{}:
      Empty.absurd(Yes(B.updates(B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(Yes(B.updates(B.Void{})), M.clash(h))

def unl_ups(b: B.Block, +h: Yes(W.is_unl(b))) -> Yes(B.updates(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(B.updates(B.Smelter{})), M.clash(h))
    case B.Node{}:
      Empty.absurd(Yes(B.updates(B.Node{})), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(Yes(B.updates(B.Conveyor{})), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(Yes(B.updates(B.Titanium{})), M.clash(h))
    case B.Armored{}:
      Empty.absurd(Yes(B.updates(B.Armored{})), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(Yes(B.updates(B.Plastanium{})), M.clash(h))
    case B.Junction{}:
      Empty.absurd(Yes(B.updates(B.Junction{})), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(Yes(B.updates(B.Bridge{})), M.clash(h))
    case B.Phase{}:
      Empty.absurd(Yes(B.updates(B.Phase{})), M.clash(h))
    case B.Sorter{}:
      Empty.absurd(Yes(B.updates(B.Sorter{})), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(Yes(B.updates(B.Inverted{})), M.clash(h))
    case B.Router{}:
      Empty.absurd(Yes(B.updates(B.Router{})), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(Yes(B.updates(B.Distributor{})), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(Yes(B.updates(B.Overflow{})), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(Yes(B.updates(B.Underflow{})), M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd(Yes(B.updates(B.Driver{})), M.clash(h))
    case B.Void{}:
      Empty.absurd(Yes(B.updates(B.Void{})), M.clash(h))

# ---- The lists ----

def put(b: Bool, x: Nat, r: +List<Nat>) -> +List<Nat>:
  match b:
    case True{}:
      x <> r
    case False{}:
      r

def putm(b: Bool, x: G.Mated, r: +List<G.Mated>) -> +List<G.Mated>:
  match b:
    case True{}:
      x <> r
    case False{}:
      r

# An unloader of the print beside q that isn't k.
def mate(+u: B.Tile, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile) -> Bool:
  (W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && (W.touched(B.touching(u, q)) && Bool.not(Nat.is_eq(p, k)))

def us_of(qs: +List<B.Tile>, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile) -> +List<Nat>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+u, r}:
      put(mate(u, p, n, k, q), p, us_of(r, 1n+p, n, k, q))

def server(+q: B.Tile, +j: Nat, +i: Nat, +tk: B.Tile) -> Bool:
  W.touched(B.touching(tk, q)) && (PF.sm(q) && Bool.not(Nat.is_eq(j, i)))

def js_of(qs: +List<B.Tile>, +j: Nat, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile) -> +List<G.Mated>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+q, r}:
      putm(server(q, j, i, tk), G.Mated{j, us_of(ts, 0n, n, k, q)}, js_of(r, 1n+j, ts, n, i, k, tk))

def other(+q: B.Tile, +j: Nat, +o: Nat, +tk: B.Tile) -> Bool:
  W.touched(B.touching(tk, q)) && (Bool.not(PF.sm(q)) && Bool.not(Nat.is_eq(j, o)))

def xs_of(qs: +List<B.Tile>, +j: Nat, +o: Nat, +tk: B.Tile) -> +List<Nat>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+q, r}:
      put(other(q, j, o, tk), j, xs_of(r, 1n+j, o, tk))

# ---- Being in them ----

def put_here(+b: Bool, +x: Nat, +r: +List<Nat>, +h: Yes(b)) -> Yes(J.member(put(b, x, r), x)):
  %Equal.sym(Bool, b, True{}, h) : Yes(J.member(put(_, x, r), x))
  PF.or_l(Nat.is_eq(x, x), J.member(r, x), M.nat_same(x))

def put_past(b: Bool, +x: Nat, +r: +List<Nat>, +y: Nat, +h: Yes(J.member(r, y))) -> Yes(J.member(put(b, x, r), y)):
  match b:
    case True{}:
      PF.or_r(Nat.is_eq(y, x), J.member(r, y), h)
    case False{}:
      h

def us_has(qs: +List<B.Tile>, m: Nat, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile, +u: B.Tile, +e: C.At(qs, m, u), +h: Yes(mate(u, Nat.add(m, p), n, k, q))) -> Yes(J.member(us_of(qs, p, n, k, q), Nat.add(m, p))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, u, Yes(J.member(Nil{}, Nat.add(m, p))), e)
    case Con{+v, +r} 0n:
      put_here(mate(v, p, n, k, q), p, us_of(r, 1n+p, n, k, q), (%Equal.sym(B.Tile, v, u, W.tile_same(v, u, e)) : Yes(mate(_, p, n, k, q))
        h))
    case Con{+v, +r} 1n++j:
      put_past(mate(v, p, n, k, q), p, us_of(r, 1n+p, n, k, q), 1n+Nat.add(j, p), (%A.add_succ(j, p) : Yes(J.member(us_of(r, 1n+p, n, k, q), _))
        us_has(r, j, {1n+p : Nat}, n, k, q, u, e, (%Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Yes(mate(u, _, n, k, q))
          h))))

def xs_has(qs: +List<B.Tile>, m: Nat, +p: Nat, +o: Nat, +tk: B.Tile, +u: B.Tile, +e: C.At(qs, m, u), +h: Yes(other(u, Nat.add(m, p), o, tk))) -> Yes(J.member(xs_of(qs, p, o, tk), Nat.add(m, p))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, u, Yes(J.member(Nil{}, Nat.add(m, p))), e)
    case Con{+v, +r} 0n:
      put_here(other(v, p, o, tk), p, xs_of(r, 1n+p, o, tk), (%Equal.sym(B.Tile, v, u, W.tile_same(v, u, e)) : Yes(other(_, p, o, tk))
        h))
    case Con{+v, +r} 1n++j:
      put_past(other(v, p, o, tk), p, xs_of(r, 1n+p, o, tk), 1n+Nat.add(j, p), (%A.add_succ(j, p) : Yes(J.member(xs_of(r, 1n+p, o, tk), _))
        xs_has(r, j, {1n+p : Nat}, o, tk, u, e, (%Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Yes(other(u, _, o, tk))
          h))))

def putm_here(+b: Bool, +x: Nat, +us: +List<Nat>, +r: +List<G.Mated>, +h: Yes(b)) -> Yes(R.mated(putm(b, G.Mated{x, us}, r), x)):
  %Equal.sym(Bool, b, True{}, h) : Yes(R.mated(putm(_, G.Mated{x, us}, r), x))
  PF.or_l(Nat.is_eq(x, x), R.mated(r, x), M.nat_same(x))

def putm_past(b: Bool, +x: Nat, +us: +List<Nat>, +r: +List<G.Mated>, +y: Nat, +h: Yes(R.mated(r, y))) -> Yes(R.mated(putm(b, G.Mated{x, us}, r), y)):
  match b:
    case True{}:
      PF.or_r(Nat.is_eq(y, x), R.mated(r, y), h)
    case False{}:
      h

def js_has(qs: +List<B.Tile>, m: Nat, +p: Nat, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile, +u: B.Tile, +e: C.At(qs, m, u), +h: Yes(server(u, Nat.add(m, p), i, tk))) -> Yes(R.mated(js_of(qs, p, ts, n, i, k, tk), Nat.add(m, p))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, u, Yes(R.mated(Nil{}, Nat.add(m, p))), e)
    case Con{+v, +r} 0n:
      putm_here(server(v, p, i, tk), p, us_of(ts, 0n, n, k, v), js_of(r, 1n+p, ts, n, i, k, tk), (%Equal.sym(B.Tile, v, u, W.tile_same(v, u, e)) : Yes(server(_, p, i, tk))
        h))
    case Con{+v, +r} 1n++j:
      putm_past(server(v, p, i, tk), p, us_of(ts, 0n, n, k, v), js_of(r, 1n+p, ts, n, i, k, tk), 1n+Nat.add(j, p), (%A.add_succ(j, p) : Yes(R.mated(js_of(r, 1n+p, ts, n, i, k, tk), _))
        js_has(r, j, {1n+p : Nat}, ts, n, i, k, tk, u, e, (%Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Yes(server(u, _, i, tk))
          h))))
