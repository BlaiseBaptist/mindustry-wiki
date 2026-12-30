import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Crossed.bend as X
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakMate.bend as J
import ./LeakNear.bend as N
import ./LeakParts.bend as Q
import ./LeakVisit.bend as V
import ./LeakWhole.bend as Wh
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Slope.bend as Sl

# Where the blocks stand: nothing but the unloader k reaches the smelter i, nor the belt outside the
# outlet k stands on.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# Two steps from the outer of two cells outside a port lead into the box only straight back.
def rim2(b: B.Bounds, s: Game.Rot, d: Game.Rot, e: Game.Rot, +x: Nat, +y: Nat, +o: Yes(B.looks_out(b, x, y, s)), +h: Yes(C.in_box(b, C.step_link(C.step_link(C.spot_out(x, y, s, C.G2{}), d), e)))) -> Yes(P.same_rot(d, B.back(s)) && P.same_rot(e, B.back(s))):
  match b s d e:
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.East{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.East{})) && P.same_rot(Game.East{}, B.back(Game.East{}))), C.far_hi(3n, x, r, M.right(Nat.is_le(4n+l, 8n+x), Nat.is_lt(8n+x, 4n+r), M.left(Nat.is_le(4n+l, 8n+x) && Nat.is_lt(8n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.East{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.East{})) && P.same_rot(Game.North{}, B.back(Game.East{}))), C.far_hi(2n, x, r, M.right(Nat.is_le(4n+l, 7n+x), Nat.is_lt(7n+x, 4n+r), M.left(Nat.is_le(4n+l, 7n+x) && Nat.is_lt(7n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.East{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.East{})) && P.same_rot(Game.West{}, B.back(Game.East{}))), C.far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.East{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.East{})) && P.same_rot(Game.South{}, B.back(Game.East{}))), C.far_hi(2n, x, r, M.right(Nat.is_le(4n+l, 7n+x), Nat.is_lt(7n+x, 4n+r), M.left(Nat.is_le(4n+l, 7n+x) && Nat.is_lt(7n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.North{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.East{})) && P.same_rot(Game.East{}, B.back(Game.East{}))), C.far_hi(2n, x, r, M.right(Nat.is_le(4n+l, 7n+x), Nat.is_lt(7n+x, 4n+r), M.left(Nat.is_le(4n+l, 7n+x) && Nat.is_lt(7n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.North{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.East{})) && P.same_rot(Game.North{}, B.back(Game.East{}))), C.far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.North{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.East{})) && P.same_rot(Game.West{}, B.back(Game.East{}))), C.far_hi(0n, x, r, M.right(Nat.is_le(4n+l, 5n+x), Nat.is_lt(5n+x, 4n+r), M.left(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.North{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.East{})) && P.same_rot(Game.South{}, B.back(Game.East{}))), C.far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.West{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.East{})) && P.same_rot(Game.East{}, B.back(Game.East{}))), C.far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.West{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.East{})) && P.same_rot(Game.North{}, B.back(Game.East{}))), C.far_hi(0n, x, r, M.right(Nat.is_le(4n+l, 5n+x), Nat.is_lt(5n+x, 4n+r), M.left(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.West{} Game.West{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.West{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.East{})) && P.same_rot(Game.South{}, B.back(Game.East{}))), C.far_hi(0n, x, r, M.right(Nat.is_le(4n+l, 5n+x), Nat.is_lt(5n+x, 4n+r), M.left(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.South{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.East{})) && P.same_rot(Game.East{}, B.back(Game.East{}))), C.far_hi(2n, x, r, M.right(Nat.is_le(4n+l, 7n+x), Nat.is_lt(7n+x, 4n+r), M.left(Nat.is_le(4n+l, 7n+x) && Nat.is_lt(7n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.South{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.East{})) && P.same_rot(Game.North{}, B.back(Game.East{}))), C.far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.South{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.East{})) && P.same_rot(Game.West{}, B.back(Game.East{}))), C.far_hi(0n, x, r, M.right(Nat.is_le(4n+l, 5n+x), Nat.is_lt(5n+x, 4n+r), M.left(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.East{} Game.South{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.East{})) && P.same_rot(Game.South{}, B.back(Game.East{}))), C.far_hi(1n, x, r, M.right(Nat.is_le(4n+l, 6n+x), Nat.is_lt(6n+x, 4n+r), M.left(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.East{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.North{})) && P.same_rot(Game.East{}, B.back(Game.North{}))), C.far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.East{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.North{})) && P.same_rot(Game.North{}, B.back(Game.North{}))), C.far_hi(2n, y, t, M.right(Nat.is_le(4n+bo, 7n+y), Nat.is_lt(7n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 7n+y) && Nat.is_lt(7n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.East{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.North{})) && P.same_rot(Game.West{}, B.back(Game.North{}))), C.far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.East{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.North{})) && P.same_rot(Game.South{}, B.back(Game.North{}))), C.far_hi(0n, y, t, M.right(Nat.is_le(4n+bo, 5n+y), Nat.is_lt(5n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.North{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.North{})) && P.same_rot(Game.East{}, B.back(Game.North{}))), C.far_hi(2n, y, t, M.right(Nat.is_le(4n+bo, 7n+y), Nat.is_lt(7n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 7n+y) && Nat.is_lt(7n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.North{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.North{})) && P.same_rot(Game.North{}, B.back(Game.North{}))), C.far_hi(3n, y, t, M.right(Nat.is_le(4n+bo, 8n+y), Nat.is_lt(8n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 8n+y) && Nat.is_lt(8n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.North{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.North{})) && P.same_rot(Game.West{}, B.back(Game.North{}))), C.far_hi(2n, y, t, M.right(Nat.is_le(4n+bo, 7n+y), Nat.is_lt(7n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 7n+y) && Nat.is_lt(7n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.North{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.North{})) && P.same_rot(Game.South{}, B.back(Game.North{}))), C.far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.West{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.North{})) && P.same_rot(Game.East{}, B.back(Game.North{}))), C.far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.West{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.North{})) && P.same_rot(Game.North{}, B.back(Game.North{}))), C.far_hi(2n, y, t, M.right(Nat.is_le(4n+bo, 7n+y), Nat.is_lt(7n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 7n+y) && Nat.is_lt(7n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.West{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.North{})) && P.same_rot(Game.West{}, B.back(Game.North{}))), C.far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.West{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.North{})) && P.same_rot(Game.South{}, B.back(Game.North{}))), C.far_hi(0n, y, t, M.right(Nat.is_le(4n+bo, 5n+y), Nat.is_lt(5n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.South{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.North{})) && P.same_rot(Game.East{}, B.back(Game.North{}))), C.far_hi(0n, y, t, M.right(Nat.is_le(4n+bo, 5n+y), Nat.is_lt(5n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.South{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.North{})) && P.same_rot(Game.North{}, B.back(Game.North{}))), C.far_hi(1n, y, t, M.right(Nat.is_le(4n+bo, 6n+y), Nat.is_lt(6n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.South{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.North{})) && P.same_rot(Game.West{}, B.back(Game.North{}))), C.far_hi(0n, y, t, M.right(Nat.is_le(4n+bo, 5n+y), Nat.is_lt(5n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.North{} Game.South{} Game.South{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.East{} Game.East{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.East{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.West{})) && P.same_rot(Game.North{}, B.back(Game.West{}))), C.far_lo(0n, x, l, M.left(Nat.is_le(4n+l, 3n+x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.East{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.West{})) && P.same_rot(Game.West{}, B.back(Game.West{}))), C.far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.East{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.West{})) && P.same_rot(Game.South{}, B.back(Game.West{}))), C.far_lo(0n, x, l, M.left(Nat.is_le(4n+l, 3n+x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.North{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.West{})) && P.same_rot(Game.East{}, B.back(Game.West{}))), C.far_lo(0n, x, l, M.left(Nat.is_le(4n+l, 3n+x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.North{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.West{})) && P.same_rot(Game.North{}, B.back(Game.West{}))), C.far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 6n+y) && Nat.is_lt(6n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.North{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.West{})) && P.same_rot(Game.West{}, B.back(Game.West{}))), C.far_lo(2n, x, l, M.left(Nat.is_le(4n+l, 1n+x), Nat.is_lt(1n+x, 4n+r), M.left(Nat.is_le(4n+l, 1n+x) && Nat.is_lt(1n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.North{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.West{})) && P.same_rot(Game.South{}, B.back(Game.West{}))), C.far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.West{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.West{})) && P.same_rot(Game.East{}, B.back(Game.West{}))), C.far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.West{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.West{})) && P.same_rot(Game.North{}, B.back(Game.West{}))), C.far_lo(2n, x, l, M.left(Nat.is_le(4n+l, 1n+x), Nat.is_lt(1n+x, 4n+r), M.left(Nat.is_le(4n+l, 1n+x) && Nat.is_lt(1n+x, 4n+r), Nat.is_le(4n+bo, 5n+y) && Nat.is_lt(5n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.West{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.West{})) && P.same_rot(Game.West{}, B.back(Game.West{}))), C.far_lo(3n, x, l, M.left(Nat.is_le(4n+l, x), Nat.is_lt(x, 4n+r), M.left(Nat.is_le(4n+l, x) && Nat.is_lt(x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.West{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.West{})) && P.same_rot(Game.South{}, B.back(Game.West{}))), C.far_lo(2n, x, l, M.left(Nat.is_le(4n+l, 1n+x), Nat.is_lt(1n+x, 4n+r), M.left(Nat.is_le(4n+l, 1n+x) && Nat.is_lt(1n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.South{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.West{})) && P.same_rot(Game.East{}, B.back(Game.West{}))), C.far_lo(0n, x, l, M.left(Nat.is_le(4n+l, 3n+x), Nat.is_lt(3n+x, 4n+r), M.left(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.South{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.West{})) && P.same_rot(Game.North{}, B.back(Game.West{}))), C.far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 4n+y) && Nat.is_lt(4n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.South{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.West{})) && P.same_rot(Game.West{}, B.back(Game.West{}))), C.far_lo(2n, x, l, M.left(Nat.is_le(4n+l, 1n+x), Nat.is_lt(1n+x, 4n+r), M.left(Nat.is_le(4n+l, 1n+x) && Nat.is_lt(1n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.West{} Game.South{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.West{})) && P.same_rot(Game.South{}, B.back(Game.West{}))), C.far_lo(1n, x, l, M.left(Nat.is_le(4n+l, 2n+x), Nat.is_lt(2n+x, 4n+r), M.left(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.East{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.South{})) && P.same_rot(Game.East{}, B.back(Game.South{}))), C.far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 6n+x) && Nat.is_lt(6n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.East{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.South{})) && P.same_rot(Game.North{}, B.back(Game.South{}))), C.far_lo(0n, y, bo, M.left(Nat.is_le(4n+bo, 3n+y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.East{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.South{})) && P.same_rot(Game.West{}, B.back(Game.South{}))), C.far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.East{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.East{}, B.back(Game.South{})) && P.same_rot(Game.South{}, B.back(Game.South{}))), C.far_lo(2n, y, bo, M.left(Nat.is_le(4n+bo, 1n+y), Nat.is_lt(1n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 1n+y) && Nat.is_lt(1n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.North{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.South{})) && P.same_rot(Game.East{}, B.back(Game.South{}))), C.far_lo(0n, y, bo, M.left(Nat.is_le(4n+bo, 3n+y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.North{} Game.North{}:
      {==}
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.North{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.South{})) && P.same_rot(Game.West{}, B.back(Game.South{}))), C.far_lo(0n, y, bo, M.left(Nat.is_le(4n+bo, 3n+y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.North{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.North{}, B.back(Game.South{})) && P.same_rot(Game.South{}, B.back(Game.South{}))), C.far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.West{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.South{})) && P.same_rot(Game.East{}, B.back(Game.South{}))), C.far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.West{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.South{})) && P.same_rot(Game.North{}, B.back(Game.South{}))), C.far_lo(0n, y, bo, M.left(Nat.is_le(4n+bo, 3n+y), Nat.is_lt(3n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 3n+y) && Nat.is_lt(3n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.West{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.South{})) && P.same_rot(Game.West{}, B.back(Game.South{}))), C.far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 2n+x) && Nat.is_lt(2n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.West{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.West{}, B.back(Game.South{})) && P.same_rot(Game.South{}, B.back(Game.South{}))), C.far_lo(2n, y, bo, M.left(Nat.is_le(4n+bo, 1n+y), Nat.is_lt(1n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 1n+y) && Nat.is_lt(1n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.South{} Game.East{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.South{})) && P.same_rot(Game.East{}, B.back(Game.South{}))), C.far_lo(2n, y, bo, M.left(Nat.is_le(4n+bo, 1n+y), Nat.is_lt(1n+y, 4n+t), M.right(Nat.is_le(4n+l, 5n+x) && Nat.is_lt(5n+x, 4n+r), Nat.is_le(4n+bo, 1n+y) && Nat.is_lt(1n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.South{} Game.North{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.South{})) && P.same_rot(Game.North{}, B.back(Game.South{}))), C.far_lo(1n, y, bo, M.left(Nat.is_le(4n+bo, 2n+y), Nat.is_lt(2n+y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, 2n+y) && Nat.is_lt(2n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.South{} Game.West{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.South{})) && P.same_rot(Game.West{}, B.back(Game.South{}))), C.far_lo(2n, y, bo, M.left(Nat.is_le(4n+bo, 1n+y), Nat.is_lt(1n+y, 4n+t), M.right(Nat.is_le(4n+l, 3n+x) && Nat.is_lt(3n+x, 4n+r), Nat.is_le(4n+bo, 1n+y) && Nat.is_lt(1n+y, 4n+t), h)), o))
    case B.Bounds{+l, +bo, +r, +t} Game.South{} Game.South{} Game.South{}:
      Empty.absurd(Yes(P.same_rot(Game.South{}, B.back(Game.South{})) && P.same_rot(Game.South{}, B.back(Game.South{}))), C.far_lo(3n, y, bo, M.left(Nat.is_le(4n+bo, y), Nat.is_lt(y, 4n+t), M.right(Nat.is_le(4n+l, 4n+x) && Nat.is_lt(4n+x, 4n+r), Nat.is_le(4n+bo, y) && Nat.is_lt(y, 4n+t), h)), o))


# ---- One tile ----

def link_free(m: Maybe<&2, B.Way>, +ts: +List<B.Tile>, +q: B.Tile, +x: Nat, +tx: B.Tile, +e: C.At(ts, x, tx), +n: No(C.is_span(B.block_of(tx))), +em: {B.link_way(ts, q) == m : Maybe<&2, B.Way>}) -> Yes(N.unlinked(m, x)):
  match m:
    case None{}:
      {==}
    case Some{B.Way{+j, +d}}:
      N.not_no(Nat.is_eq(j, x), Pl.refute(Nat.is_eq(j, x), +y => M.clash(Equal.trans(Bool, False{}, C.is_span(B.block_of(tx)), True{}, Equal.sym(Bool, C.is_span(B.block_of(tx)), False{}, n), (%e : Yes(C.span_at(_))
        %M.nat_sound(j, x, y) : Yes(C.span_at(List.get(&2, B.Tile, ts, _)))
        C.link_target(ts, q, j, d, em))))))

def safe1(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(V.avoid(B.near(ts, 0n, q), x)), +u: Yes(N.unlinked(B.link_way(ts, q), x))) -> Yes(Q.safe(ts, R, x, q)):
  PF.or_l(V.avoid(B.near(ts, 0n, q), x) && N.unlinked(B.link_way(ts, q), x), Q.silent(B.block_of(q)) || ((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)))),
    Pl.and_i(V.avoid(B.near(ts, 0n, q), x), N.unlinked(B.link_way(ts, q), x), a, u))

def safe2(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(Q.silent(B.block_of(q)))) -> Yes(Q.safe(ts, R, x, q)):
  PF.or_r(V.avoid(B.near(ts, 0n, q), x) && N.unlinked(B.link_way(ts, q), x), Q.silent(B.block_of(q)) || ((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)))),
    PF.or_l(Q.silent(B.block_of(q)), (PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x))), a))

def safe_late(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x))))) -> Yes(Q.safe(ts, R, x, q)):
  PF.or_r(V.avoid(B.near(ts, 0n, q), x) && N.unlinked(B.link_way(ts, q), x), Q.silent(B.block_of(q)) || ((PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)))),
    PF.or_r(Q.silent(B.block_of(q)), (PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})) || ((B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x))), a))

def safe3(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(PF.sm(q)), +b: Yes(V.spurns(List.get(&2, B.Part, R, x), M.Silicon{}))) -> Yes(Q.safe(ts, R, x, q)):
  safe_late(ts, R, x, q, PF.or_l(PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{}), (B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)),
    Pl.and_i(PF.sm(q), V.spurns(List.get(&2, B.Part, R, x), M.Silicon{}), a, b)))

def safe4(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(B.is_belt(B.block_of(q))), +b: Yes(V.away(C.ahead_of(ts, q), x))) -> Yes(Q.safe(ts, R, x, q)):
  safe_late(ts, R, x, q, PF.or_r(PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{}), (B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)),
    PF.or_l(B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x), C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x), Pl.and_i(B.is_belt(B.block_of(q)), V.away(C.ahead_of(ts, q), x), a, b))))

def safe5(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +a: Yes(C.is_span(B.block_of(q))), +b: Yes(Q.some_unlinked(B.link_way(ts, q), x))) -> Yes(Q.safe(ts, R, x, q)):
  safe_late(ts, R, x, q, PF.or_r(PF.sm(q) && V.spurns(List.get(&2, B.Part, R, x), M.Silicon{}), (B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x)) || (C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x)),
    PF.or_r(B.is_belt(B.block_of(q)) && V.away(C.ahead_of(ts, q), x), C.is_span(B.block_of(q)) && Q.some_unlinked(B.link_way(ts, q), x), Pl.and_i(C.is_span(B.block_of(q)), Q.some_unlinked(B.link_way(ts, q), x), a, b))))

# A tile that doesn't touch x.
def far(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +tx: B.Tile, +e: C.At(ts, x, tx), +n: No(C.is_span(B.block_of(tx))), +q: B.Tile, +m: {B.touching(q, tx) == None{} : Maybe<&2, Game.Rot>}) -> Yes(Q.safe(ts, R, x, q)):
  safe1(ts, R, x, q, N.off_at(ts, x, q, tx, e, m), link_free(B.link_way(ts, q), ts, q, x, tx, e, n, {==}))

def off_none(m: Maybe<&2, Game.Rot>, f: @d:Game.Rot -> {m == Some{d} : Maybe<&2, Game.Rot>} -> Empty) -> {m == None{} : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      {==}
    case Some{+d}:
      Empty.absurd({Some{d} == None{} : Maybe<&2, Game.Rot>}, f(d)({==}))

def on_some(+m: Maybe<&2, Game.Rot>, +d: Game.Rot, +e: {m == Some{d} : Maybe<&2, Game.Rot>}) -> Yes(H.on_side(m, d)):
  %Equal.sym(Maybe<&2, Game.Rot>, m, Some{d}, e) : Yes(H.on_side(_, d))
  H.same_rot_self(d)

def meet_some(+p: B.Tile, +q: B.Tile, +d: Game.Rot, +e: {B.touching(p, q) == Some{d} : Maybe<&2, Game.Rot>}) -> Yes(W.meets(p, q)):
  W.meets_l(p, q, (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{d}, e) : Yes(W.touched(_))
    {==}))

def in_one(+a: Nat, +x: Nat, +h: Yes(M.inside(x, a, 1n))) -> {a == x : Nat}:
  A.le_antisym(a, x, M.left(Nat.is_le(a, x), Nat.is_lt(x, Nat.add(a, 1n)), h), PF.lt_succ_e(x, a, (%A.add_comm(a, 1n) : Yes(Nat.is_lt(x, _))
    M.right(Nat.is_le(a, x), Nat.is_lt(x, Nat.add(a, 1n)), h))))

# A tile of size one has one cell.
def one_cell(l: Game.Link, m: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +one: {B.size(b) == 1n : Nat}, +h: Yes(C.over_link(B.outside(b, l, r, to), m))) -> {l == m : Game.Link}:
  match l m:
    case Game.Link{+a, +c} Game.Link{+x, +y}:
      +z = {(%one : Yes(M.inside(x, a, _) && M.inside(y, c, _)) h) : Yes(M.inside(x, a, 1n) && M.inside(y, c, 1n))}
      %in_one(a, x, M.left(M.inside(x, a, 1n), M.inside(y, c, 1n), z)) : {Game.Link{a, c} == Game.Link{_, y} : Game.Link}
      %in_one(c, y, M.right(M.inside(x, a, 1n), M.inside(y, c, 1n), z)) : {Game.Link{a, c} == Game.Link{a, _} : Game.Link}
      {==}

def same_at(+ts: +List<B.Tile>, +a: Nat, +b: Nat, +p: B.Tile, +q: B.Tile, +e: {a == b : Nat}, +x: C.At(ts, a, p), +y: C.At(ts, b, q)) -> {p == q : B.Tile}:
  C.some_eq(p, q, Equal.trans(Maybe<&2, B.Tile>, Some{p}, List.get(&2, B.Tile, ts, a), Some{q}, Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, a), Some{p}, x), (%Equal.sym(Nat, a, b, e) : C.At(ts, _, q)
    y)))

# Two tiles over one cell are one tile.
def one_tile(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +a: Nat, +b: Nat, +p: B.Tile, +q: B.Tile, +l: Game.Link, +x: C.At(C.ground(T, I, Os), a, p), +y: C.At(C.ground(T, I, Os), b, q), +h: Yes(C.over_link(p, l)), +g: Yes(C.over_link(q, l))) -> {p == q : B.Tile}:
  same_at(C.ground(T, I, Os), a, b, p, q, C.one_block(C.ground(T, I, Os), a, b, p, q, l, x, y, h, g, C.world_apart(T, I, Os, w)), x, y)

def port_sm(b: B.Block, +h: Yes(B.is_port(b)), +g: Yes(PF.smelts(b))) -> Empty:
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

def sm_no_span(b: B.Block, +g: Yes(PF.smelts(b))) -> No(C.is_span(b)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd(No(C.is_span(B.Node{})), M.clash(g))
    case B.Conveyor{}:
      Empty.absurd(No(C.is_span(B.Conveyor{})), M.clash(g))
    case B.Titanium{}:
      Empty.absurd(No(C.is_span(B.Titanium{})), M.clash(g))
    case B.Armored{}:
      Empty.absurd(No(C.is_span(B.Armored{})), M.clash(g))
    case B.Plastanium{}:
      Empty.absurd(No(C.is_span(B.Plastanium{})), M.clash(g))
    case B.Junction{}:
      Empty.absurd(No(C.is_span(B.Junction{})), M.clash(g))
    case B.Bridge{}:
      Empty.absurd(No(C.is_span(B.Bridge{})), M.clash(g))
    case B.Phase{}:
      Empty.absurd(No(C.is_span(B.Phase{})), M.clash(g))
    case B.Sorter{}:
      Empty.absurd(No(C.is_span(B.Sorter{})), M.clash(g))
    case B.Inverted{}:
      Empty.absurd(No(C.is_span(B.Inverted{})), M.clash(g))
    case B.Router{}:
      Empty.absurd(No(C.is_span(B.Router{})), M.clash(g))
    case B.Distributor{}:
      Empty.absurd(No(C.is_span(B.Distributor{})), M.clash(g))
    case B.Overflow{}:
      Empty.absurd(No(C.is_span(B.Overflow{})), M.clash(g))
    case B.Underflow{}:
      Empty.absurd(No(C.is_span(B.Underflow{})), M.clash(g))
    case B.Unloader{}:
      Empty.absurd(No(C.is_span(B.Unloader{})), M.clash(g))
    case B.Driver{}:
      Empty.absurd(No(C.is_span(B.Driver{})), M.clash(g))
    case B.Void{}:
      Empty.absurd(No(C.is_span(B.Void{})), M.clash(g))

def unl_silent(b: B.Block, +g: Yes(W.is_unl(b))) -> Yes(Q.silent(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(Q.silent(B.Smelter{})), M.clash(g))
    case B.Node{}:
      Empty.absurd(Yes(Q.silent(B.Node{})), M.clash(g))
    case B.Conveyor{}:
      Empty.absurd(Yes(Q.silent(B.Conveyor{})), M.clash(g))
    case B.Titanium{}:
      Empty.absurd(Yes(Q.silent(B.Titanium{})), M.clash(g))
    case B.Armored{}:
      Empty.absurd(Yes(Q.silent(B.Armored{})), M.clash(g))
    case B.Plastanium{}:
      Empty.absurd(Yes(Q.silent(B.Plastanium{})), M.clash(g))
    case B.Junction{}:
      Empty.absurd(Yes(Q.silent(B.Junction{})), M.clash(g))
    case B.Bridge{}:
      Empty.absurd(Yes(Q.silent(B.Bridge{})), M.clash(g))
    case B.Phase{}:
      Empty.absurd(Yes(Q.silent(B.Phase{})), M.clash(g))
    case B.Sorter{}:
      Empty.absurd(Yes(Q.silent(B.Sorter{})), M.clash(g))
    case B.Inverted{}:
      Empty.absurd(Yes(Q.silent(B.Inverted{})), M.clash(g))
    case B.Router{}:
      Empty.absurd(Yes(Q.silent(B.Router{})), M.clash(g))
    case B.Distributor{}:
      Empty.absurd(Yes(Q.silent(B.Distributor{})), M.clash(g))
    case B.Overflow{}:
      Empty.absurd(Yes(Q.silent(B.Overflow{})), M.clash(g))
    case B.Underflow{}:
      Empty.absurd(Yes(Q.silent(B.Underflow{})), M.clash(g))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd(Yes(Q.silent(B.Driver{})), M.clash(g))
    case B.Void{}:
      Empty.absurd(Yes(Q.silent(B.Void{})), M.clash(g))

def nd_silent(b: B.Block, +g: Yes(B.is_node(b))) -> Yes(Q.silent(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(Q.silent(B.Smelter{})), M.clash(g))
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      Empty.absurd(Yes(Q.silent(B.Conveyor{})), M.clash(g))
    case B.Titanium{}:
      Empty.absurd(Yes(Q.silent(B.Titanium{})), M.clash(g))
    case B.Armored{}:
      Empty.absurd(Yes(Q.silent(B.Armored{})), M.clash(g))
    case B.Plastanium{}:
      Empty.absurd(Yes(Q.silent(B.Plastanium{})), M.clash(g))
    case B.Junction{}:
      Empty.absurd(Yes(Q.silent(B.Junction{})), M.clash(g))
    case B.Bridge{}:
      Empty.absurd(Yes(Q.silent(B.Bridge{})), M.clash(g))
    case B.Phase{}:
      Empty.absurd(Yes(Q.silent(B.Phase{})), M.clash(g))
    case B.Sorter{}:
      Empty.absurd(Yes(Q.silent(B.Sorter{})), M.clash(g))
    case B.Inverted{}:
      Empty.absurd(Yes(Q.silent(B.Inverted{})), M.clash(g))
    case B.Router{}:
      Empty.absurd(Yes(Q.silent(B.Router{})), M.clash(g))
    case B.Distributor{}:
      Empty.absurd(Yes(Q.silent(B.Distributor{})), M.clash(g))
    case B.Overflow{}:
      Empty.absurd(Yes(Q.silent(B.Overflow{})), M.clash(g))
    case B.Underflow{}:
      Empty.absurd(Yes(Q.silent(B.Underflow{})), M.clash(g))
    case B.Unloader{}:
      Empty.absurd(Yes(Q.silent(B.Unloader{})), M.clash(g))
    case B.Driver{}:
      Empty.absurd(Yes(Q.silent(B.Driver{})), M.clash(g))
    case B.Void{}:
      Empty.absurd(Yes(Q.silent(B.Void{})), M.clash(g))

def belt_quiet(b: B.Block, +g: Yes(B.is_belt(b))) -> Yes(Bool.not(W.is_unl(b))):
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
      {==}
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
      g
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def span_quiet(b: B.Block, +g: Yes(C.is_span(b))) -> Yes(Bool.not(W.is_unl(b))):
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
      {==}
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
      g
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def out_tile_is(l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +tx: B.Tile, +h: No(H.on_side(B.touching(B.outside(b, l, r, to), tx), r))) -> No(H.on_side(B.touching(B.outside(b, l, r, to), tx), B.rot_of(B.outside(b, l, r, to)))):
  match l:
    case Game.Link{x, y}:
      h

def kind_is(l: Game.Link, +b: B.Block, -r: Game.Rot, -to: Maybe<&2, Game.Link>) -> {B.block_of(B.outside(b, l, r, to)) == b : B.Block}:
  match l:
    case Game.Link{x, y}:
      {==}

def belt_kind(+l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +kb: Yes(B.is_belt(b))) -> Yes(B.is_belt(B.block_of(B.outside(b, l, r, to)))):
  %Equal.sym(B.Block, B.block_of(B.outside(b, l, r, to)), b, kind_is(l, b, r, to)) : Yes(B.is_belt(_))
  kb

def belt_i2(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +h: No(H.on_side(B.touching(B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}), ti), B.back(s)))) -> Yes(Q.safe(C.ground(T, I, Os), R, i, B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}))):
  +u = {B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}) : B.Tile}
  safe4(C.ground(T, I, Os), R, i, u, belt_kind(C.spot_out(x, y, s, g), b, B.back(s), None{}, kb), N.front_away(C.ground(T, I, Os), u, i, ti, C.in_site(T, I, Os, i, ti, ei), out_tile_is(C.spot_out(x, y, s, g), b, B.back(s), None{}, ti, h)))

def out_belt(+x: Nat, +y: Nat, +s: Game.Rot) -> Yes(B.is_belt(B.block_of(C.out_tile(P.Outlet{x, y, s})))):
  belt_kind(C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, s, None{}, {==})

def out_side_of(+x: Nat, +y: Nat, +s: Game.Rot, +tx: B.Tile, +h: No(H.on_side(B.touching(C.out_tile(P.Outlet{x, y, s}), tx), s))) -> No(H.on_side(B.touching(C.out_tile(P.Outlet{x, y, s}), tx), B.rot_of(C.out_tile(P.Outlet{x, y, s})))):
  out_tile_is(C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, s, None{}, tx, h)

# ---- The smelter i ----

# The port's own block.
def port_no(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +x: Nat, +y: Nat, -s: Game.Rot, +c: Yes(C.over_link(ti, C.port_cell(x, y))), h: C.Port(B.shift(T), B.bounds(T), x, y, s)) -> Empty:
  (+a, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c2, h4) = h3
  (+pt, lk) = h4
  port_sm(B.block_of(ti), (%one_tile(T, I, Os, w, a, i, t, ti, C.port_cell(x, y), C.in_site(T, I, Os, a, t, e), C.in_site(T, I, Os, i, ti, ei), c2, c) : Yes(B.is_port(B.block_of(_)))
    pt), si)

def g1_only(g: C.Gap, +h: Yes(C.is_g1(g))) -> {g == C.G1{} : C.Gap}:
  match g:
    case C.G1{}:
      {==}
    case C.G2{}:
      Empty.absurd({C.G2{} == C.G1{} : C.Gap}, M.clash(h))
    case C.G3{}:
      Empty.absurd({C.G3{} == C.G1{} : C.Gap}, M.clash(h))

def looks_of(+T: +List<B.Tile>, +x: Nat, +y: Nat, -s: Game.Rot, h: C.Port(B.shift(T), B.bounds(T), x, y, s)) -> Yes(B.looks_out(B.bounds(T), x, y, s)):
  (a, h1) = h
  (t, h2) = h1
  (e, h3) = h2
  (c2, h4) = h3
  (pt, lk) = h4
  lk

# A belt that comes in from outside doesn't face i.
def in_past_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +h: Yes(H.on_side(B.touching(B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}), ti), B.back(s)))) -> Empty:
  +c = {C.fronts(s, g, x, y, B.back(s), ti, b, B.back(s), None{}, C.belt_one(b, kb), h) : Yes(C.over_link(ti, C.step_link(C.spot_out(x, y, s, g), B.back(s))))}
  +g1 = {g1_only(g, M.right(P.same_rot(s, s), C.is_g1(g), C.rim(B.bounds(T), s, g, s, x, y, lk, C.boxed(T, i, ti, C.step_link(C.spot_out(x, y, s, g), B.back(s)), ei, c)))) : {g == C.G1{} : C.Gap}}
  port_no(T, I, Os, w, i, ti, ei, si, x, y, s, (%C.near_cell(s, x, y) : Yes(C.over_link(ti, _))
    %g1 : Yes(C.over_link(ti, C.step_link(C.spot_out(x, y, s, _), B.back(s))))
    c), pt)

def belt_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +q: B.Tile, +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +eq: {B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}) == q : B.Tile}) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  %eq : Yes(Q.safe(C.ground(T, I, Os), R, i, _))
  +u = {B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}) : B.Tile}
  belt_i2(T, I, Os, w, R, i, ti, ei, si, b, kb, x, y, s, g, Pl.refute(H.on_side(B.touching(u, ti), B.back(s)), +h => in_past_i(T, I, Os, w, i, ti, ei, si, b, kb, x, y, s, g, lk, pt, h)))

# A belt outside an outlet doesn't either: its sink is in front.
def out_past_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +x: Nat, +y: Nat, +s: Game.Rot, +n: Nat, +en: C.At(C.ground(T, I, Os), n, C.void_tile(P.Outlet{x, y, s}, C.G2{})), +h: Yes(H.on_side(B.touching(C.out_tile(P.Outlet{x, y, s}), ti), s))) -> Empty:
  +c = {(%C.next_cell(s, x, y) : Yes(C.over_link(ti, _))
    C.fronts(s, C.G1{}, x, y, s, ti, B.Conveyor{}, s, None{}, {==}, h)) : Yes(C.over_link(ti, C.spot_out(x, y, s, C.G2{})))}
  +sv = {(%one_tile(T, I, Os, w, i, n, ti, C.void_tile(P.Outlet{x, y, s}, C.G2{}), C.spot_out(x, y, s, C.G2{}), C.in_site(T, I, Os, i, ti, ei), en, c, C.self_over(C.spot_out(x, y, s, C.G2{}), B.Void{}, s, None{}, {==})) : Yes(PF.sm(_))
    si) : Yes(PF.smelts(B.block_of(C.void_tile(P.Outlet{x, y, s}, C.G2{}))))}
  M.clash((%kind_is(C.spot_out(x, y, s, C.G2{}), B.Void{}, s, None{}) : Yes(PF.smelts(_))
    sv))

def drain_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +q: B.Tile, op: P.Outlet, +n: Nat, +en: C.At(C.ground(T, I, Os), n, C.void_tile(op, C.G2{})), +eq: {C.out_tile(op) == q : B.Tile}) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  match op:
    case P.Outlet{+x, +y, +s}:
      %eq : Yes(Q.safe(C.ground(T, I, Os), R, i, _))
      safe4(C.ground(T, I, Os), R, i, C.out_tile(P.Outlet{x, y, s}), out_belt(x, y, s), N.front_away(C.ground(T, I, Os), C.out_tile(P.Outlet{x, y, s}), i, ti, C.in_site(T, I, Os, i, ti, ei), out_side_of(x, y, s, ti, Pl.refute(H.on_side(B.touching(C.out_tile(P.Outlet{x, y, s}), ti), s), +h => out_past_i(T, I, Os, w, i, ti, ei, si, x, y, s, n, en, h)))))

def void_safe2(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, op: P.Outlet, +g: C.Gap) -> Yes(Q.safe(ts, R, x, C.void_tile(op, g))):
  match op:
    case P.Outlet{+a, +b, +s}:
      safe2(ts, R, x, C.void_tile(P.Outlet{a, b, s}, g), (%Equal.sym(B.Block, B.block_of(C.void_tile(P.Outlet{a, b, s}, g)), B.Void{}, kind_is(C.spot_out(a, b, s, g), B.Void{}, s, None{})) : Yes(Q.silent(_))
        {==}))

def span_kind_f(+l: Game.Link, +b: B.Block, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +kb: Yes(C.is_span(b))) -> Yes(C.is_span(B.block_of(B.outside(b, l, r, to)))):
  %Equal.sym(B.Block, B.block_of(B.outside(b, l, r, to)), b, kind_is(l, b, r, to)) : Yes(C.is_span(_))
  kb

# A block two cells out touches nothing of the print.
def g2_off(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +b: B.Block, +one: {B.size(b) == 1n : Nat}, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +d: Game.Rot, +e: {B.touching(B.outside(b, C.spot_out(x, y, s, C.G2{}), r, to), ti) == Some{d} : Maybe<&2, Game.Rot>}) -> Empty:
  +c = {C.fronts(s, C.G2{}, x, y, d, ti, b, r, to, one, on_some(B.touching(B.outside(b, C.spot_out(x, y, s, C.G2{}), r, to), ti), d, e)) : Yes(C.over_link(ti, C.step_link(C.spot_out(x, y, s, C.G2{}), d)))}
  M.clash(M.right(P.same_rot(B.back(d), s), False{}, C.rim(B.bounds(T), s, C.G2{}, B.back(d), x, y, lk, (%Equal.sym(Game.Rot, B.back(B.back(d)), d, X.back_twice(d)) : Yes(C.in_box(B.bounds(T), C.step_link(C.spot_out(x, y, s, C.G2{}), _)))
    C.boxed(T, i, ti, C.step_link(C.spot_out(x, y, s, C.G2{}), d), ei, c)))))

def span_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +q: B.Tile, +b: B.Block, +kb: Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +eq: {C.far_tile(b, x, y, s) == q : B.Tile}) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  %eq : Yes(Q.safe(C.ground(T, I, Os), R, i, _))
  far(C.ground(T, I, Os), R, i, ti, C.in_site(T, I, Os, i, ti, ei), sm_no_span(B.block_of(ti), si), C.far_tile(b, x, y, s),
    off_none(B.touching(C.far_tile(b, x, y, s), ti), d => +e => g2_off(T, I, Os, w, i, ti, ei, b, C.span_one(b, kb), B.back(s), Some{C.port_cell(x, y)}, x, y, s, lk, d, e)))

def void_safe(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, h: C.Voided(Os, q)) -> Yes(Q.safe(C.ground(T, I, Os), R, x, q)):
  (n, h1) = h
  (op, h2) = h1
  (+g, h3) = h2
  (eo, +eq) = h3
  %eq : Yes(Q.safe(C.ground(T, I, Os), R, x, _))
  void_safe2(C.ground(T, I, Os), R, x, op, g)

# ---- The print's own blocks and i ----

def as_plain(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +q: B.Tile, +sp: Yes(V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})), y: Yes(PF.sm(q)) | Yes(PF.nd(q))) -> Yes(Q.safe(ts, R, x, q)):
  match y:
    case Inl{a}:
      safe3(ts, R, x, q, a, sp)
    case Inr{a}:
      safe2(ts, R, x, q, nd_silent(B.block_of(q), a))

def is_k(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +e: {j == k : Nat}) -> Yes(Q.safe(ts, R, x, q)):
  safe2(ts, R, x, q, unl_silent(B.block_of(q), (%Equal.sym(B.Tile, q, tk, same_at(ts, j, k, q, tk, e, eq, ek)) : Yes(W.is_unl(B.block_of(_)))
    uk)))

def near_i(+ts: +List<B.Tile>, +R: +List<B.Part>, +x: Nat, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +sp: Yes(V.spurns(List.get(&2, B.Part, R, x), M.Silicon{})), y: Yes(W.plain(q)) | Yes(Nat.is_eq(j, k))) -> Yes(Q.safe(ts, R, x, q)):
  match y:
    case Inl{a}:
      as_plain(ts, R, x, q, sp, Q.either(PF.sm(q), PF.nd(q), a))
    case Inr{a}:
      is_k(ts, R, x, j, q, eq, k, tk, ek, uk, M.nat_sound(j, k, a))

def own_i2(m: Maybe<&2, Game.Rot>, +ts: +List<B.Tile>, +n: Nat, +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(ts, i, ti), +si: Yes(PF.sm(ti)), +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +al: Yes(W.alone(ts, 0n, n, ti, k)), +sp: Yes(V.spurns(List.get(&2, B.Part, R, i), M.Silicon{})), +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +lt: Yes(Nat.is_lt(j, n)), +em: {B.touching(q, ti) == m : Maybe<&2, Game.Rot>}) -> Yes(Q.safe(ts, R, i, q)):
  match m:
    case None{}:
      far(ts, R, i, ti, ei, sm_no_span(B.block_of(ti), si), q, em)
    case Some{+d}:
      near_i(ts, R, i, j, q, eq, k, tk, ek, uk, sp, Q.either(W.plain(q), Nat.is_eq(j, k), W.alone_at(ts, j, n, ti, k, q, eq, al, PF.or_l(Nat.is_lt(j, n), C.is_span(B.block_of(q)), lt), meet_some(q, ti, d, em))))

def in_look(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, w: C.World(T, I, Os), +n: Nat, +p: P.Inlet, +e: C.InAt(I, n, p)) -> C.Port(B.shift(T), B.bounds(T), C.in_x(p), C.in_y(p), C.in_side(p)):
  (a, w1) = w
  (b, w2) = w1
  (+c, d) = w2
  C.in_port(I, n, T, B.bounds(T), p, e, c)

def drain_v(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +q: B.Tile, +op: P.Outlet, +eq: {C.out_tile(op) == q : B.Tile}, h: &v:Nat -> C.At(C.ground(T, I, Os), v, C.void_tile(op, C.G2{}))) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  (+v, e0) = h
  +ev = {e0 : C.At(C.ground(T, I, Os), v, C.void_tile(op, C.G2{}))}
  drain_i(T, I, Os, w, R, i, ti, ei, si, q, op, v, ev, eq)

def feed_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +q: B.Tile, h: C.BeltIn(I, q) | (C.SpanIn(I, q) | C.BeltOut(Os, C.ground(T, I, Os), q))) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  match h:
    case Inl{z}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      belt_i(T, I, Os, w, R, i, ti, ei, si, q, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}, in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), eq)
    case Inr{Inl{z}}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +eq) = h4
      span_i(T, I, Os, w, R, i, ti, ei, si, q, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), eq)
    case Inr{Inr{z}}:
      (n, h1) = z
      (+op, h2) = h1
      (e, h3) = h2
      (+eq, h4) = h3
      drain_v(T, I, Os, w, R, i, ti, ei, si, q, op, eq, h4)

def supply_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +q: B.Tile, h: C.Supply(I, B.shift(T), C.ground(T, I, Os), C.low(T, I, Os), q)) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  (+n, h1) = h
  (+p, h2) = h1
  (+e, h3) = h2
  (+eq, ah) = h3
  belt_i(T, I, Os, w, R, i, ti, ei, si, q, B.Conveyor{}, {==}, C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(T), p)), in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), eq)

def safe_i2(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +sp: Yes(V.spurns(List.get(&2, B.Part, R, i), M.Silicon{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), r: C.Role(T, I, Os, j, q)) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  match r:
    case Inl{z}:
      (a, l0) = z
      +lt = {l0 : Yes(Nat.is_lt(j, B.tlen(B.shift(T))))}
      own_i2(B.touching(q, ti), C.ground(T, I, Os), B.tlen(B.shift(T)), R, i, ti, C.in_site(T, I, Os, i, ti, ei), si, k, tk, C.in_site(T, I, Os, k, tk, ek), uk, al, sp, j, q, eq, lt, {==})
    case Inr{Inl{z}}:
      (a, h) = z
      feed_i(T, I, Os, w, R, i, ti, ei, si, q, h)
    case Inr{Inr{Inl{z}}}:
      (a, h) = z
      supply_i(T, I, Os, w, R, i, ti, ei, si, q, h)
    case Inr{Inr{Inr{h}}}:
      void_safe(T, I, Os, R, i, q, h)

# Nothing but k hands anything to i.
def safe_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +al: Yes(W.alone(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), ti, k)), +sp: Yes(V.spurns(List.get(&2, B.Part, R, i), M.Silicon{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q)) -> Yes(Q.safe(C.ground(T, I, Os), R, i, q)):
  safe_i2(T, I, Os, w, R, i, ti, ei, si, k, tk, ek, uk, al, sp, j, q, eq, C.role(T, I, Os, w, j, q, eq))

def void_no(b: B.Block, +nb: No(C.is_void(b)), +l: Game.Link, +r: Game.Rot, +to: Maybe<&2, Game.Link>, op: P.Outlet, +g: C.Gap, +e: {B.outside(b, l, r, to) == C.void_tile(op, g) : B.Tile}) -> Empty:
  match op:
    case P.Outlet{+x, +y, +s}:
      +a = {Equal.cong(B.Tile, B.Block, t => B.block_of(t), B.outside(b, l, r, to), C.void_tile(P.Outlet{x, y, s}, g), e) : {B.block_of(B.outside(b, l, r, to)) == B.block_of(C.void_tile(P.Outlet{x, y, s}, g)) : B.Block}}
      +c = {(%kind_is(l, b, r, to) : {_ == B.block_of(C.void_tile(P.Outlet{x, y, s}, g)) : B.Block}
        a) : {b == B.block_of(C.void_tile(P.Outlet{x, y, s}, g)) : B.Block}}
      +f = {(%kind_is(C.spot_out(x, y, s, g), B.Void{}, s, None{}) : {b == _ : B.Block}
        c) : {b == B.Void{} : B.Block}}
      A.true_false((%f : No(C.is_void(_))
        nb))

def belt_void(b: B.Block, +g: Yes(B.is_belt(b))) -> No(C.is_void(b)):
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
      {==}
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
      Empty.absurd(No(C.is_void(B.Void{})), M.clash(g))

def span_void(b: B.Block, +g: Yes(C.is_span(b))) -> No(C.is_void(b)):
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
      {==}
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
      Empty.absurd(No(C.is_void(B.Void{})), M.clash(g))

def edge_port(+p: B.Tile, +x: Nat, +y: Nat, -s: Game.Rot, -d: Game.Rot, h: C.Edge(p, x, y, s, C.G1{}, d)) -> Yes(C.over_link(p, C.port_cell(x, y))):
  (a, b) = h
  b

# ---- The belt outside the outlet ----

# A tile at the place of the sink is the sink.
def at_sink(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +b: B.Block, +nb: No(C.is_void(b)), +one: {B.size(b) == 1n : Nat}, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +l: Game.Link, +el: {l == C.spot_out(X, Y, S, C.G2{}) : Game.Link}, +eq: C.At(C.ground(T, I, Os), j, B.outside(b, l, r, to))) -> Empty:
  +c = {(%el : Yes(C.over_link(B.outside(b, l, r, to), _))
    C.self_over(l, b, r, to, one)) : Yes(C.over_link(B.outside(b, l, r, to), C.spot_out(X, Y, S, C.G2{})))}
  void_no(b, nb, l, r, to, P.Outlet{X, Y, S}, C.G2{}, one_tile(T, I, Os, w, j, v, B.outside(b, l, r, to), C.void_tile(P.Outlet{X, Y, S}, C.G2{}), C.spot_out(X, Y, S, C.G2{}), eq, ev, c, C.self_over(C.spot_out(X, Y, S, C.G2{}), B.Void{}, S, None{}, {==})))

# The belt's cell is one step out from the port, so the port is one step back.
def back_in(+T: +List<B.Tile>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +l: Game.Link, +e: {C.spot_out(X, Y, S, C.G1{}) == l : Game.Link}) -> Yes(C.in_box(B.bounds(T), C.step_link(l, B.back(S)))):
  %e : Yes(C.in_box(B.bounds(T), C.step_link(_, B.back(S))))
  %Equal.sym(Game.Link, C.step_link(C.spot_out(X, Y, S, C.G1{}), B.back(S)), C.port_cell(X, Y), C.near_cell(S, X, Y)) : Yes(C.in_box(B.bounds(T), _))
  C.boxed(T, k, tk, C.port_cell(X, Y), ek, ck)

# One line: where the belt has the first cell of another port, the second cells agree too.
def one_line(+T: +List<B.Tile>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +e: {C.spot_out(X, Y, S, C.G1{}) == C.spot_out(x, y, s, C.G1{}) : Game.Link}) -> {C.spot_out(x, y, s, C.G2{}) == C.spot_out(X, Y, S, C.G2{}) : Game.Link}:
  +rs = {Sl.same_rot_e(S, s, M.left(P.same_rot(S, s), True{}, C.rim(B.bounds(T), s, C.G1{}, S, x, y, lk, back_in(T, k, tk, ek, X, Y, S, ck, C.spot_out(x, y, s, C.G1{}), e)))) : {S == s : Game.Rot}}
  %C.next_cell(s, x, y) : {_ == C.spot_out(X, Y, S, C.G2{}) : Game.Link}
  %C.next_cell(S, X, Y) : {C.step_link(C.spot_out(x, y, s, C.G1{}), s) == _ : Game.Link}
  %e : {C.step_link(_, s) == C.step_link(C.spot_out(X, Y, S, C.G1{}), S) : Game.Link}
  %rs : {C.step_link(C.spot_out(X, Y, S, C.G1{}), _) == C.step_link(C.spot_out(X, Y, S, C.G1{}), S) : Game.Link}
  {==}

def past_end(+n: Nat, +o: Nat, +a: Nat, +e: {a == o : Nat}, +no: Yes(Nat.is_le(n, o)), +lt: Yes(Nat.is_lt(a, n))) -> Empty:
  M.clash((%A.lt_irrefl(o) : Yes(_)
    A.lt_le_trans(o, n, o, (%e : Yes(Nat.is_lt(_, n))
      lt), no)))

def port_past(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +x: Nat, +y: Nat, -s: Game.Rot, +c: Yes(C.over_link(C.out_tile(P.Outlet{X, Y, S}), C.port_cell(x, y))), h: C.Port(B.shift(T), B.bounds(T), x, y, s)) -> Empty:
  (+a, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c2, h4) = h3
  past_end(B.tlen(B.shift(T)), o, a, C.one_block(C.ground(T, I, Os), a, o, t, C.out_tile(P.Outlet{X, Y, S}), C.port_cell(x, y), C.in_site(T, I, Os, a, t, e), eo, c2, c, C.world_apart(T, I, Os, w)), no, C.at_short(B.shift(T), a, t, e))

# A belt from outside that faces the belt o.
def in_past_o(g: C.Gap, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +eq: C.At(C.ground(T, I, Os), j, B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{})), +c: Yes(C.over_link(C.out_tile(P.Outlet{X, Y, S}), C.step_link(C.spot_out(x, y, s, g), B.back(s))))) -> Empty:
  match g:
    case C.G1{}:
      port_past(T, I, Os, w, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, x, y, s, (%C.near_cell(s, x, y) : Yes(C.over_link(C.out_tile(P.Outlet{X, Y, S}), _))
        c), pt)
    case C.G2{}:
      at_sink(T, I, Os, w, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, b, belt_void(b, kb), C.belt_one(b, kb), B.back(s), None{}, C.spot_out(x, y, s, C.G2{}), one_line(T, k, tk, ek, X, Y, S, ck, x, y, s, lk, one_cell(C.spot_out(X, Y, S, C.G1{}), C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, S, None{}, {==}, (%C.mid_cell(s, x, y) : Yes(C.over_link(C.out_tile(P.Outlet{X, Y, S}), _))
        c))), eq)
    case C.G3{}:
      M.clash(M.right(P.same_rot(S, s), False{}, C.rim(B.bounds(T), s, C.G2{}, S, x, y, lk, back_in(T, k, tk, ek, X, Y, S, ck, C.spot_out(x, y, s, C.G2{}), one_cell(C.spot_out(X, Y, S, C.G1{}), C.spot_out(x, y, s, C.G2{}), B.Conveyor{}, S, None{}, {==}, (%C.far_cell(s, x, y) : Yes(C.over_link(C.out_tile(P.Outlet{X, Y, S}), _))
        c))))))

def belt_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), +b: B.Block, +kb: Yes(B.is_belt(b)), +x: Nat, +y: Nat, +s: Game.Rot, +g: C.Gap, pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +e: {B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}) == q : B.Tile}) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  +u = {B.outside(b, C.spot_out(x, y, s, g), B.back(s), None{}) : B.Tile}
  +eu = {(%Equal.sym(B.Tile, u, q, e) : C.At(C.ground(T, I, Os), j, _)
    eq) : C.At(C.ground(T, I, Os), j, u)}
  %e : Yes(Q.safe(C.ground(T, I, Os), R, o, _))
  safe4(C.ground(T, I, Os), R, o, u, belt_kind(C.spot_out(x, y, s, g), b, B.back(s), None{}, kb), N.front_away(C.ground(T, I, Os), u, o, C.out_tile(P.Outlet{X, Y, S}), eo, out_tile_is(C.spot_out(x, y, s, g), b, B.back(s), None{}, C.out_tile(P.Outlet{X, Y, S}),
    Pl.refute(H.on_side(B.touching(u, C.out_tile(P.Outlet{X, Y, S})), B.back(s)), +h => in_past_o(g, T, I, Os, w, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, b, kb, x, y, s, lk, pt, eu, C.fronts(s, g, x, y, B.back(s), C.out_tile(P.Outlet{X, Y, S}), b, B.back(s), None{}, C.belt_one(b, kb), h))))))

def ot_span(+X: Nat, +Y: Nat, +S: Game.Rot) -> No(C.is_span(B.block_of(C.out_tile(P.Outlet{X, Y, S})))):
  %Equal.sym(B.Block, B.block_of(C.out_tile(P.Outlet{X, Y, S})), B.Conveyor{}, kind_is(C.spot_out(X, Y, S, C.G1{}), B.Conveyor{}, S, None{})) : No(C.is_span(_))
  {==}

# A bridge outside that touches the belt o has its cell in the sink's place.
def span_past(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +b: B.Block, +kb: Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +eq: C.At(C.ground(T, I, Os), j, C.far_tile(b, x, y, s)), +d: Game.Rot, +e: {B.touching(C.far_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S})) == Some{d} : Maybe<&2, Game.Rot>}) -> Empty:
  +c = {one_cell(C.spot_out(X, Y, S, C.G1{}), C.step_link(C.spot_out(x, y, s, C.G2{}), d), B.Conveyor{}, S, None{}, {==}, C.fronts(s, C.G2{}, x, y, d, C.out_tile(P.Outlet{X, Y, S}), b, B.back(s), Some{C.port_cell(x, y)}, C.span_one(b, kb), on_some(B.touching(C.far_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S})), d, e))) : {C.spot_out(X, Y, S, C.G1{}) == C.step_link(C.spot_out(x, y, s, C.G2{}), d) : Game.Link}}
  +r2 = {rim2(B.bounds(T), s, d, B.back(S), x, y, lk, back_in(T, k, tk, ek, X, Y, S, ck, C.step_link(C.spot_out(x, y, s, C.G2{}), d), c)) : Yes(P.same_rot(d, B.back(s)) && P.same_rot(B.back(S), B.back(s)))}
  +dr = {Sl.same_rot_e(d, B.back(s), M.left(P.same_rot(d, B.back(s)), P.same_rot(B.back(S), B.back(s)), r2)) : {d == B.back(s) : Game.Rot}}
  at_sink(T, I, Os, w, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, b, span_void(b, kb), C.span_one(b, kb), B.back(s), Some{C.port_cell(x, y)}, C.spot_out(x, y, s, C.G2{}), one_line(T, k, tk, ek, X, Y, S, ck, x, y, s, lk, (%C.mid_cell(s, x, y) : {C.spot_out(X, Y, S, C.G1{}) == _ : Game.Link}
    %dr : {C.spot_out(X, Y, S, C.G1{}) == C.step_link(C.spot_out(x, y, s, C.G2{}), _) : Game.Link}
    c)), eq)

def span_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), +b: B.Block, +kb: Yes(C.is_span(b)), +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +e: {C.far_tile(b, x, y, s) == q : B.Tile}) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  +eu = {(%Equal.sym(B.Tile, C.far_tile(b, x, y, s), q, e) : C.At(C.ground(T, I, Os), j, _)
    eq) : C.At(C.ground(T, I, Os), j, C.far_tile(b, x, y, s))}
  %e : Yes(Q.safe(C.ground(T, I, Os), R, o, _))
  far(C.ground(T, I, Os), R, o, C.out_tile(P.Outlet{X, Y, S}), eo, ot_span(X, Y, S), C.far_tile(b, x, y, s), off_none(B.touching(C.far_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S})), d => +e => span_past(T, I, Os, w, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, b, kb, x, y, s, lk, eu, d, e)))

def drain_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +q: B.Tile, op: P.Outlet, +n: Nat, +en: C.At(C.ground(T, I, Os), n, C.void_tile(op, C.G2{})), +e: {C.out_tile(op) == q : B.Tile}) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  match op:
    case P.Outlet{+x, +y, +s}:
      %e : Yes(Q.safe(C.ground(T, I, Os), R, o, _))
      safe4(C.ground(T, I, Os), R, o, C.out_tile(P.Outlet{x, y, s}), out_belt(x, y, s), N.front_away(C.ground(T, I, Os), C.out_tile(P.Outlet{x, y, s}), o, C.out_tile(P.Outlet{X, Y, S}), eo, out_side_of(x, y, s, C.out_tile(P.Outlet{X, Y, S}), Pl.refute(H.on_side(B.touching(C.out_tile(P.Outlet{x, y, s}), C.out_tile(P.Outlet{X, Y, S})), s), +h =>
        void_no(B.Conveyor{}, {==}, C.spot_out(X, Y, S, C.G1{}), S, None{}, P.Outlet{x, y, s}, C.G2{}, one_tile(T, I, Os, w, o, n, C.out_tile(P.Outlet{X, Y, S}), C.void_tile(P.Outlet{x, y, s}, C.G2{}), C.spot_out(x, y, s, C.G2{}), eo, en, (%C.next_cell(s, x, y) : Yes(C.over_link(C.out_tile(P.Outlet{X, Y, S}), _))
          C.fronts(s, C.G1{}, x, y, s, C.out_tile(P.Outlet{X, Y, S}), B.Conveyor{}, s, None{}, {==}, h)), C.self_over(C.spot_out(x, y, s, C.G2{}), B.Void{}, s, None{}, {==})))))))

def drain_vo(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +q: B.Tile, +op: P.Outlet, +e: {C.out_tile(op) == q : B.Tile}, h: &n:Nat -> C.At(C.ground(T, I, Os), n, C.void_tile(op, C.G2{}))) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  (+n, e0) = h
  +en = {e0 : C.At(C.ground(T, I, Os), n, C.void_tile(op, C.G2{}))}
  drain_o(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, q, op, n, en, e)

def own_o2(m: Maybe<&2, Game.Rot>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +q: B.Tile, +eq: C.At(B.shift(T), j, q), +em: {B.touching(q, C.out_tile(P.Outlet{X, Y, S})) == m : Maybe<&2, Game.Rot>}) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  match m:
    case None{}:
      far(C.ground(T, I, Os), R, o, C.out_tile(P.Outlet{X, Y, S}), eo, ot_span(X, Y, S), q, em)
    case Some{+d}:
      safe2(C.ground(T, I, Os), R, o, q, unl_silent(B.block_of(q), (%one_tile(T, I, Os, w, k, j, tk, q, C.port_cell(X, Y), C.in_site(T, I, Os, k, tk, ek), C.in_site(T, I, Os, j, q, eq), ck, edge_port(q, X, Y, S, d, C.edge(T, j, q, eq, X, Y, S, C.G1{}, d, B.Conveyor{}, S, {==}, lo, on_some(B.touching(q, C.out_tile(P.Outlet{X, Y, S})), d, em)))) : Yes(W.is_unl(B.block_of(_)))
        uk)))

def feed_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), h: C.BeltIn(I, q) | (C.SpanIn(I, q) | C.BeltOut(Os, C.ground(T, I, Os), q))) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  match h:
    case Inl{z}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +ez) = h4
      belt_o(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, q, eq, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}, in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), ez)
    case Inr{Inl{z}}:
      (+n, h1) = z
      (+p, h2) = h1
      (+e, h3) = h2
      (+b, h4) = h3
      (+kb, +ez) = h4
      span_o(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, q, eq, b, kb, C.in_x(p), C.in_y(p), C.in_side(p), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), ez)
    case Inr{Inr{z}}:
      (n, h1) = z
      (+op, h2) = h1
      (e, h3) = h2
      (+ez, h4) = h3
      drain_vo(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, q, op, ez, h4)

def supply_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), h: C.Supply(I, B.shift(T), C.ground(T, I, Os), C.low(T, I, Os), q)) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  (+n, h1) = h
  (+p, h2) = h1
  (+e, h3) = h2
  (+ez, ah) = h3
  belt_o(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, q, eq, B.Conveyor{}, {==}, C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(T), p)), in_look(T, I, Os, w, n, p, e), looks_of(T, C.in_x(p), C.in_y(p), C.in_side(p), in_look(T, I, Os, w, n, p, e)), ez)

def safe_o2(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), r: C.Role(T, I, Os, j, q)) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  match r:
    case Inl{z}:
      (+a, l0) = z
      own_o2(B.touching(q, C.out_tile(P.Outlet{X, Y, S})), T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, q, a, {==})
    case Inr{Inl{z}}:
      (a, h) = z
      feed_o(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, q, eq, h)
    case Inr{Inr{Inl{z}}}:
      (a, h) = z
      supply_o(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, q, eq, h)
    case Inr{Inr{Inr{h}}}:
      void_safe(T, I, Os, R, o, q, h)

# Nothing but k hands anything to the belt outside its outlet.
def safe_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +R: +List<B.Part>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S}, C.G2{})), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q)) -> Yes(Q.safe(C.ground(T, I, Os), R, o, q)):
  safe_o2(T, I, Os, w, R, k, tk, ek, uk, X, Y, S, ck, lo, o, eo, no, v, ev, j, q, eq, C.role(T, I, Os, w, j, q, eq))
