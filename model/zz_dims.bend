import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastCanon.bend as K
import ./LastFar.bend as F
import ./LastLamps.bend as J
import ./LastPlan.bend as Y
import ./LastPowered.bend as Q
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

def d16_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Sand{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d16_ins() -> +List<P.Inlet>:
  [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}]

def d16_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d16_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d16_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) ->
    M.Yes(Q.each(J.links(d16_plan()), d16_marks(), Nil{}, d16_plan(), Y.copy(d16_plan(), d16_ins(), d16_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d16_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d16_plan()), d16_marks(), Nil{}, d16_plan(), Y.copy(d16_plan(), d16_ins(), d16_outs(), w, h, ts), J.opened(d16_plan(), on))):
  d16_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))
