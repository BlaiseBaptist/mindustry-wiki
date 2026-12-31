import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BlockPlace.bend as BP
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCanon.bend as KK
import ./LastCarry.bend as CA
import ./LastCheck.bend as V
import ./LastFromCells.bend as FC
import ./LastFromPlaces.bend as H
import ./LastFromTail.bend as TL
import ./LastFromTiles.bend as FT
import ./LastFromView.bend as F
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./LastPlace.bend as G
import ./LastPlan.bend as Y
import ./LastPlanned.bend as PL
import ./LastRoles.bend as RO
import ./LastSorted.bend as D
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as SD
import ./LastView.bend as W
import ./LastWritten.bend as WR
import ./Machine.bend as M
import ./Ports.bend as P

# From the view of a print to its written-out plan, part 5: what is linked is a phase conveyor, for one link is longer than a bridge conveyor's.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What is seen on a cell ----

def le_self(n: Nat) -> Yes(Nat.is_le(n, n)):
  match n:
    case 0n:
      {==}
    case 1n+p:
      le_self(p)

def lt_one(n: Nat) -> Yes(Nat.is_lt(n, Nat.add(n, 1n))):
  match n:
    case 0n:
      {==}
    case 1n+p:
      lt_one(p)

def in_self(+n: Nat) -> Yes(M.inside(n, n, 1n)):
  M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), le_self(n), lt_one(n))

def self_cover(t: B.Tile, +lx: Nat, +ly: Nat, +c: G.Cell, h: T.Sits(t, lx, ly, c), +z: {B.size(B.block_of(t)) == 1n : Nat}) -> Yes(C.over_link(t, Game.Link{G.sx(lx, c), G.sy(ly, c)})):
  match t:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : Yes(M.inside(G.sx(lx, c), _, B.size(b)) && M.inside(G.sy(ly, c), y, B.size(b)))
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : Yes(M.inside(G.sx(lx, c), G.sx(lx, c), B.size(b)) && M.inside(G.sy(ly, c), _, B.size(b)))
      %Equal.sym(Nat, B.size(b), 1n, z) : Yes(M.inside(G.sx(lx, c), G.sx(lx, c), _) && M.inside(G.sy(ly, c), G.sy(ly, c), _))
      M.joined(M.inside(G.sx(lx, c), G.sx(lx, c), 1n), M.inside(G.sy(ly, c), G.sy(ly, c), 1n), in_self(G.sx(lx, c)), in_self(G.sy(ly, c)))

# The tile on a cell is the one that is found there.
def seen(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +c: G.Cell, +e: C.At(E.site(v), k, t), +s: T.Sits(t, E.left(v), E.low(v), c), +z: {B.size(B.block_of(t)) == 1n : Nat}) -> {FC.seen_at(v, c) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}:
  C.found_at(E.site(v), k, t, Game.Link{G.sx(E.left(v), c), G.sy(E.low(v), c)}, e, self_cover(t, E.left(v), E.low(v), c, s, z), E.apart_of(v, fa))

def phase_at(m: Maybe<&2, B.Spot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Spot{k, t}}:
      RO.is_phase(B.block_of(t))

def Ph(+v: E.Env, +c: G.Cell) -> Data:
  Yes(phase_at(FC.seen_at(v, c)))

def to_ph(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +e: {FC.seen_at(v, c) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}, +h: Yes(RO.is_phase(B.block_of(t)))) -> Ph(v, c):
  %Equal.sym(Maybe<&2, B.Spot>, FC.seen_at(v, c), Some{B.Spot{k, t}}, e) : Yes(phase_at(_))
  h

def of_ph(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +e: {FC.seen_at(v, c) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}, +h: Ph(v, c)) -> Yes(RO.is_phase(B.block_of(t))):
  (%e : Yes(phase_at(_))
    h)

# ---- Long links ----

def cell_dist(a: G.Cell, b: G.Cell) -> Bool:
  match a b:
    case G.Cell{+i, +j} G.Cell{+u, +v}:
      Nat.is_le(B.dist(i, u), 4n) && Nat.is_le(B.dist(j, v), 4n)

def dist_low(l: Nat, +i: Nat, +u: Nat) -> {B.dist(Nat.add(3n+l, i), Nat.add(3n+l, u)) == B.dist(i, u) : Nat}:
  match l:
    case 0n:
      {==}
    case 1n+m:
      dist_low(m, i, u)

def short_go(+lx: Nat, +ly: Nat, a: G.Cell, b: G.Cell, +h: Yes(Nat.is_le(B.dist(G.sx(lx, a), G.sx(lx, b)), 4n) && Nat.is_le(B.dist(G.sy(ly, a), G.sy(ly, b)), 4n))) -> Yes(cell_dist(a, b)):
  match a b:
    case G.Cell{+i, +j} G.Cell{+u, +v}:
      %dist_low(lx, i, u) : Yes(Nat.is_le(_, 4n) && Nat.is_le(B.dist(j, v), 4n))
      %dist_low(ly, j, v) : Yes(Nat.is_le(B.dist(Nat.add(3n+lx, i), Nat.add(3n+lx, u)), 4n) && Nat.is_le(_, 4n))
      h

# Two bridges that link over a long way are phase conveyors.
def long_two(b: B.Block, q: B.Block, +dx: Nat, +dy: Nat, +sp: Yes(B.same_span(b, q)), +a: Yes(Nat.is_le(dx, B.reach(b)) && Nat.is_le(dy, B.reach(b))), no: @+z:Yes(Nat.is_le(dx, 4n) && Nat.is_le(dy, 4n)) -> Empty) -> M.Both(Yes(RO.is_phase(b)), Yes(RO.is_phase(q))):
  match b q:
    case B.Smelter{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Smelter{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Smelter{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Smelter{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Smelter{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Smelter{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Smelter{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Smelter{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Smelter{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Smelter{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Smelter{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Smelter{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Smelter{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Smelter{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Smelter{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Smelter{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Smelter{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Smelter{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Smelter{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Node{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Node{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Node{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Node{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Node{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Node{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Node{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Node{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Node{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Node{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Node{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Node{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Node{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Node{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Node{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Node{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Node{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Node{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Node{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Conveyor{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Conveyor{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Conveyor{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Conveyor{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Conveyor{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Conveyor{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Conveyor{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Conveyor{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Conveyor{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Conveyor{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Conveyor{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Conveyor{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Conveyor{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Conveyor{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Conveyor{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Conveyor{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Conveyor{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Conveyor{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Conveyor{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Titanium{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Titanium{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Titanium{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Titanium{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Titanium{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Titanium{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Titanium{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Titanium{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Titanium{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Titanium{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Titanium{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Titanium{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Titanium{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Titanium{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Titanium{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Titanium{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Titanium{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Titanium{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Titanium{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Armored{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Armored{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Armored{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Armored{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Armored{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Armored{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Armored{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Armored{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Armored{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Armored{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Armored{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Armored{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Armored{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Armored{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Armored{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Armored{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Armored{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Armored{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Armored{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Plastanium{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Plastanium{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Plastanium{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Plastanium{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Plastanium{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Plastanium{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Plastanium{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Plastanium{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Plastanium{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Plastanium{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Plastanium{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Plastanium{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Plastanium{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Plastanium{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Plastanium{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Plastanium{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Plastanium{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Plastanium{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Plastanium{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Junction{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Junction{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Junction{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Junction{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Junction{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Junction{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Junction{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Junction{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Junction{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Junction{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Junction{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Junction{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Junction{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Junction{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Junction{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Junction{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Junction{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Junction{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Junction{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Bridge{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Bridge{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Bridge{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Bridge{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Bridge{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Bridge{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Bridge{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Bridge{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Bridge{}))), no(a))
    case B.Bridge{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Bridge{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Bridge{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Bridge{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Bridge{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Bridge{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Bridge{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Bridge{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Bridge{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Bridge{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Bridge{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Phase{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Phase{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Phase{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Phase{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Phase{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Phase{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Phase{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Phase{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Phase{} B.Phase{}:
      ({==}, {==})
    case B.Phase{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Phase{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Phase{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Phase{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Phase{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Phase{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Phase{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Phase{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Phase{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Phase{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Sorter{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Sorter{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Sorter{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Sorter{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Sorter{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Sorter{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Sorter{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Sorter{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Sorter{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Sorter{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Sorter{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Sorter{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Sorter{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Sorter{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Sorter{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Sorter{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Sorter{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Sorter{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Sorter{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Inverted{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Inverted{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Inverted{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Inverted{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Inverted{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Inverted{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Inverted{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Inverted{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Inverted{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Inverted{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Inverted{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Inverted{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Inverted{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Inverted{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Inverted{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Inverted{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Inverted{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Inverted{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Inverted{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Router{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Router{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Router{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Router{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Router{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Router{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Router{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Router{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Router{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Router{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Router{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Router{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Router{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Router{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Router{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Router{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Router{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Router{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Router{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Distributor{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Distributor{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Distributor{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Distributor{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Distributor{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Distributor{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Distributor{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Distributor{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Distributor{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Distributor{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Distributor{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Distributor{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Distributor{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Distributor{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Distributor{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Distributor{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Distributor{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Distributor{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Distributor{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Overflow{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Overflow{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Overflow{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Overflow{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Overflow{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Overflow{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Overflow{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Overflow{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Overflow{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Overflow{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Overflow{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Overflow{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Overflow{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Overflow{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Overflow{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Overflow{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Overflow{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Overflow{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Overflow{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Underflow{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Underflow{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Underflow{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Underflow{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Underflow{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Underflow{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Underflow{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Underflow{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Underflow{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Underflow{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Underflow{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Underflow{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Underflow{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Underflow{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Underflow{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Underflow{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Underflow{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Underflow{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Underflow{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Unloader{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Unloader{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Unloader{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Unloader{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Unloader{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Unloader{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Unloader{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Unloader{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Unloader{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Unloader{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Unloader{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Unloader{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Unloader{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Unloader{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Unloader{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Unloader{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Unloader{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Unloader{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Unloader{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Driver{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Driver{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Driver{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Driver{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Driver{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Driver{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Driver{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Driver{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Driver{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Driver{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Driver{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Driver{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Driver{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Driver{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Driver{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Driver{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Driver{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Driver{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Driver{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))
    case B.Void{} B.Smelter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Smelter{}))), M.clash(sp))
    case B.Void{} B.Node{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Node{}))), M.clash(sp))
    case B.Void{} B.Conveyor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Conveyor{}))), M.clash(sp))
    case B.Void{} B.Titanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Titanium{}))), M.clash(sp))
    case B.Void{} B.Armored{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Armored{}))), M.clash(sp))
    case B.Void{} B.Plastanium{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Plastanium{}))), M.clash(sp))
    case B.Void{} B.Junction{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Junction{}))), M.clash(sp))
    case B.Void{} B.Bridge{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Bridge{}))), M.clash(sp))
    case B.Void{} B.Phase{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Phase{}))), M.clash(sp))
    case B.Void{} B.Sorter{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Sorter{}))), M.clash(sp))
    case B.Void{} B.Inverted{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Inverted{}))), M.clash(sp))
    case B.Void{} B.Router{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Router{}))), M.clash(sp))
    case B.Void{} B.Distributor{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Distributor{}))), M.clash(sp))
    case B.Void{} B.Overflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Overflow{}))), M.clash(sp))
    case B.Void{} B.Underflow{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Underflow{}))), M.clash(sp))
    case B.Void{} B.Unloader{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Unloader{}))), M.clash(sp))
    case B.Void{} B.Driver{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Driver{}))), M.clash(sp))
    case B.Void{} B.Void{}:
      Empty.absurd(M.Both(Yes(RO.is_phase(B.Void{})), Yes(RO.is_phase(B.Void{}))), M.clash(sp))

def span_phase(b: B.Block, q: B.Block, +sp: Yes(B.same_span(b, q)), +h: Yes(RO.is_phase(b))) -> Yes(RO.is_phase(q)):
  match b q:
    case B.Smelter{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Smelter{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Smelter{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Smelter{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Smelter{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Smelter{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Smelter{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Smelter{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Smelter{} B.Phase{}:
      {==}
    case B.Smelter{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Smelter{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Smelter{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Smelter{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Smelter{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Smelter{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Smelter{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Smelter{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Smelter{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Node{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Node{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Node{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Node{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Node{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Node{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Node{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Node{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Node{} B.Phase{}:
      {==}
    case B.Node{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Node{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Node{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Node{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Node{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Node{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Node{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Node{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Node{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Conveyor{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Conveyor{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Conveyor{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Conveyor{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Conveyor{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Conveyor{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Conveyor{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Conveyor{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Conveyor{} B.Phase{}:
      {==}
    case B.Conveyor{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Conveyor{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Conveyor{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Conveyor{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Conveyor{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Conveyor{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Conveyor{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Conveyor{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Conveyor{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Titanium{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Titanium{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Titanium{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Titanium{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Titanium{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Titanium{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Titanium{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Titanium{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Titanium{} B.Phase{}:
      {==}
    case B.Titanium{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Titanium{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Titanium{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Titanium{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Titanium{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Titanium{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Titanium{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Titanium{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Titanium{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Armored{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Armored{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Armored{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Armored{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Armored{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Armored{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Armored{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Armored{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Armored{} B.Phase{}:
      {==}
    case B.Armored{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Armored{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Armored{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Armored{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Armored{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Armored{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Armored{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Armored{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Armored{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Plastanium{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Plastanium{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Plastanium{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Plastanium{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Plastanium{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Plastanium{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Plastanium{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Plastanium{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Plastanium{} B.Phase{}:
      {==}
    case B.Plastanium{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Plastanium{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Plastanium{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Plastanium{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Plastanium{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Plastanium{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Plastanium{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Plastanium{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Plastanium{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Junction{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Junction{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Junction{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Junction{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Junction{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Junction{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Junction{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Junction{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Junction{} B.Phase{}:
      {==}
    case B.Junction{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Junction{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Junction{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Junction{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Junction{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Junction{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Junction{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Junction{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Junction{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Bridge{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Bridge{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Bridge{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Bridge{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Bridge{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Bridge{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Bridge{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Bridge{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Bridge{} B.Phase{}:
      {==}
    case B.Bridge{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Bridge{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Bridge{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Bridge{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Bridge{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Bridge{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Bridge{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Bridge{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Bridge{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Phase{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(sp))
    case B.Phase{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(sp))
    case B.Phase{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(sp))
    case B.Phase{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(sp))
    case B.Phase{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(sp))
    case B.Phase{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(sp))
    case B.Phase{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(sp))
    case B.Phase{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(sp))
    case B.Phase{} B.Phase{}:
      {==}
    case B.Phase{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(sp))
    case B.Phase{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(sp))
    case B.Phase{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(sp))
    case B.Phase{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(sp))
    case B.Phase{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(sp))
    case B.Phase{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(sp))
    case B.Phase{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(sp))
    case B.Phase{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(sp))
    case B.Phase{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(sp))
    case B.Sorter{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Sorter{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Sorter{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Sorter{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Sorter{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Sorter{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Sorter{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Sorter{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Sorter{} B.Phase{}:
      {==}
    case B.Sorter{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Sorter{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Sorter{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Sorter{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Sorter{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Sorter{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Sorter{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Sorter{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Sorter{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Inverted{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Inverted{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Inverted{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Inverted{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Inverted{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Inverted{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Inverted{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Inverted{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Inverted{} B.Phase{}:
      {==}
    case B.Inverted{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Inverted{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Inverted{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Inverted{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Inverted{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Inverted{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Inverted{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Inverted{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Inverted{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Router{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Router{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Router{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Router{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Router{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Router{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Router{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Router{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Router{} B.Phase{}:
      {==}
    case B.Router{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Router{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Router{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Router{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Router{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Router{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Router{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Router{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Router{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Distributor{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Distributor{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Distributor{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Distributor{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Distributor{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Distributor{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Distributor{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Distributor{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Distributor{} B.Phase{}:
      {==}
    case B.Distributor{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Distributor{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Distributor{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Distributor{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Distributor{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Distributor{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Distributor{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Distributor{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Distributor{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Overflow{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Overflow{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Overflow{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Overflow{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Overflow{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Overflow{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Overflow{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Overflow{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Overflow{} B.Phase{}:
      {==}
    case B.Overflow{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Overflow{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Overflow{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Overflow{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Overflow{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Overflow{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Overflow{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Overflow{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Overflow{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Underflow{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Underflow{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Underflow{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Underflow{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Underflow{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Underflow{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Underflow{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Underflow{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Underflow{} B.Phase{}:
      {==}
    case B.Underflow{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Underflow{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Underflow{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Underflow{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Underflow{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Underflow{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Underflow{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Underflow{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Underflow{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Unloader{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Unloader{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Unloader{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Unloader{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Unloader{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Unloader{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Unloader{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Unloader{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Unloader{} B.Phase{}:
      {==}
    case B.Unloader{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Unloader{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Unloader{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Unloader{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Unloader{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Unloader{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Unloader{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Unloader{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Unloader{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Driver{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Driver{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Driver{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Driver{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Driver{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Driver{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Driver{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Driver{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Driver{} B.Phase{}:
      {==}
    case B.Driver{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Driver{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Driver{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Driver{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Driver{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Driver{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Driver{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Driver{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Driver{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))
    case B.Void{} B.Smelter{}:
      Empty.absurd(Yes(RO.is_phase(B.Smelter{})), M.clash(h))
    case B.Void{} B.Node{}:
      Empty.absurd(Yes(RO.is_phase(B.Node{})), M.clash(h))
    case B.Void{} B.Conveyor{}:
      Empty.absurd(Yes(RO.is_phase(B.Conveyor{})), M.clash(h))
    case B.Void{} B.Titanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Titanium{})), M.clash(h))
    case B.Void{} B.Armored{}:
      Empty.absurd(Yes(RO.is_phase(B.Armored{})), M.clash(h))
    case B.Void{} B.Plastanium{}:
      Empty.absurd(Yes(RO.is_phase(B.Plastanium{})), M.clash(h))
    case B.Void{} B.Junction{}:
      Empty.absurd(Yes(RO.is_phase(B.Junction{})), M.clash(h))
    case B.Void{} B.Bridge{}:
      Empty.absurd(Yes(RO.is_phase(B.Bridge{})), M.clash(h))
    case B.Void{} B.Phase{}:
      {==}
    case B.Void{} B.Sorter{}:
      Empty.absurd(Yes(RO.is_phase(B.Sorter{})), M.clash(h))
    case B.Void{} B.Inverted{}:
      Empty.absurd(Yes(RO.is_phase(B.Inverted{})), M.clash(h))
    case B.Void{} B.Router{}:
      Empty.absurd(Yes(RO.is_phase(B.Router{})), M.clash(h))
    case B.Void{} B.Distributor{}:
      Empty.absurd(Yes(RO.is_phase(B.Distributor{})), M.clash(h))
    case B.Void{} B.Overflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Overflow{})), M.clash(h))
    case B.Void{} B.Underflow{}:
      Empty.absurd(Yes(RO.is_phase(B.Underflow{})), M.clash(h))
    case B.Void{} B.Unloader{}:
      Empty.absurd(Yes(RO.is_phase(B.Unloader{})), M.clash(h))
    case B.Void{} B.Driver{}:
      Empty.absurd(Yes(RO.is_phase(B.Driver{})), M.clash(h))
    case B.Void{} B.Void{}:
      Empty.absurd(Yes(RO.is_phase(B.Void{})), M.clash(h))

def bridge_size(b: B.Block, +h: Yes(KK.bridges(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.size(B.Smelter{}) == 1n : Nat}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == 1n : Nat}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == 1n : Nat}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == 1n : Nat}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == 1n : Nat}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == 1n : Nat}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 1n : Nat}, M.clash(h))
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == 1n : Nat}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == 1n : Nat}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == 1n : Nat}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == 1n : Nat}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == 1n : Nat}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == 1n : Nat}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == 1n : Nat}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 1n : Nat}, M.clash(h))

# ---- One link ----

def tiled_at(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, h: FC.Tiled(v, k, t, c, kj)) -> C.At(E.site(v), k, t):
  (a, r) = h
  a

def tiled_lt(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, h: FC.Tiled(v, k, t, c, kj)) -> Yes(Nat.is_lt(k, E.own(v))):
  (a, r) = h
  (b, r2) = r
  b

def tiled_sits(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, h: FC.Tiled(v, k, t, c, kj)) -> T.Sits(t, E.left(v), E.low(v), c):
  (a, r) = h
  (b, r2) = r
  (d, r3) = r2
  d

def tiled_kind(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, h: FC.Tiled(v, k, t, c, kj)) -> Yes(K.has([kj], E.kind(v, t, k))):
  (a, r) = h
  (b, r2) = r
  (d, r3) = r2
  (e, z) = r3
  e

def tiled_size(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, h: FC.Tiled(v, k, t, c, kj)) -> {B.size(B.block_of(t)) == 1n : Nat}:
  (a, r) = h
  (b, r2) = r
  (d, r3) = r2
  (e, z) = r3
  z

def tiled_seen(+v: E.Env, +fa: E.Facts(v), +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, +h: FC.Tiled(v, k, t, c, kj)) -> {FC.seen_at(v, c) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}:
  seen(v, fa, k, t, c, tiled_at(v, k, t, c, kj, h), tiled_sits(v, k, t, c, kj, h), tiled_size(v, k, t, c, kj, h))

def some_c(+cs: +List<G.Cell>, +m: Nat, +a: G.Cell, +b: G.Cell, +x: H.CAt(cs, m, a), +y: H.CAt(cs, m, b)) -> {a == b : G.Cell}:
  T.some_cell(a, b, Equal.trans(Maybe<&2, G.Cell>, Some{a}, List.get(&2, G.Cell, cs, m), Some{b}, Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cs, m), Some{a}, x), y))

# The tile t on c links to a tile on c2: both are bridges, near enough.
def Joined(+v: E.Env, +c: G.Cell, +c2: G.Cell) -> Type:
  &b:B.Block -> (&q:B.Block -> M.Both(Yes(B.same_span(b, q)), M.Both(Yes(Nat.is_le(B.dist(G.sx(E.left(v), c), G.sx(E.left(v), c2)), B.reach(b)) && Nat.is_le(B.dist(G.sy(E.low(v), c), G.sy(E.low(v), c2)), B.reach(b))),
    M.Both({phase_at(FC.seen_at(v, c)) == RO.is_phase(b) : Bool}, {phase_at(FC.seen_at(v, c2)) == RO.is_phase(q) : Bool}))))

def three(a: Bool, b: Bool, c: Bool, d: Bool, +h: Yes(a && (b && (c && d)))) -> Yes(b && c):
  match a b c:
    case True{} True{} True{}:
      {==}
    case False{} +b +c:
      Empty.absurd(Yes(b && c), M.clash(h))
    case True{} False{} +c:
      Empty.absurd(Yes(False{} && c), M.clash(h))
    case True{} True{} False{}:
      Empty.absurd(Yes(True{} && False{}), M.clash(h))

def seen_ph(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +e: {FC.seen_at(v, c) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}) -> {phase_at(FC.seen_at(v, c)) == RO.is_phase(B.block_of(t)) : Bool}:
  Equal.cong(Maybe<&2, B.Spot>, Bool, z => phase_at(z), FC.seen_at(v, c), Some{B.Spot{k, t}}, e)

def joined_q(q: B.Tile, +v: E.Env, +fa: E.Facts(v), +c: G.Cell, +c2: G.Cell, +b: B.Block, +x: Nat, +y: Nat, +k2: Nat, +e: C.At(E.site(v), k2, q), +s: T.Sits(q, E.left(v), E.low(v), c2), +ex: {x == G.sx(E.left(v), c) : Nat}, +ey: {y == G.sy(E.low(v), c) : Nat},
    +hq: Yes(H.hits(b, x, y, G.sx(E.left(v), c2), G.sy(E.low(v), c2), q)), +pb: {phase_at(FC.seen_at(v, c)) == RO.is_phase(b) : Bool}) -> Joined(v, c, c2):
  match q:
    case B.Tile{+qb, +qx, +qy, +qr, +qi, +qto, +qls}:
      +tx = {G.sx(E.left(v), c2) : Nat}
      +ty = {G.sy(E.low(v), c2) : Nat}
      +n1 = {Nat.is_le(B.dist(x, tx), B.reach(b)) : Bool}
      +n2 = {Nat.is_le(B.dist(y, ty), B.reach(b)) : Bool}
      +r3 = {(Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (n1 && (n2 && Bool.not(B.points_at(qto, x, y)))) : Bool}
      +sp = {M.left(B.same_span(b, qb), Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && r3), hq) : Yes(B.same_span(b, qb))}
      +h3 = {M.right(Nat.is_eq(qy, ty), r3, M.right(Nat.is_eq(qx, tx), Nat.is_eq(qy, ty) && r3, M.right(B.same_span(b, qb), Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && r3), hq))) : Yes(r3)}
      (b, (qb, (sp, ((%ex : Yes(Nat.is_le(B.dist(_, tx), B.reach(b)) && Nat.is_le(B.dist(G.sy(E.low(v), c), ty), B.reach(b)))
        %ey : Yes(Nat.is_le(B.dist(x, tx), B.reach(b)) && Nat.is_le(B.dist(_, ty), B.reach(b)))
        three(Nat.is_eq(x, tx) || Nat.is_eq(y, ty), n1, n2, Bool.not(B.points_at(qto, x, y)), h3)), (pb,
        seen_ph(v, k2, B.Tile{qb, qx, qy, qr, qi, qto, qls}, c2, seen(v, fa, k2, B.Tile{qb, qx, qy, qr, qi, qto, qls}, c2, e, s, bridge_size(qb, H.span_two(b, qb, sp)))))))))

def LeadsAt(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +k: Nat, +q: B.Tile, +c: G.Cell) -> Data:
  M.Both(H.CAt(cs, m, c), M.Both({to == Some{Game.Link{G.sx(lx, c), G.sy(ly, c)}} : Maybe<&2, Game.Link>}, M.Both(C.At(us, k, q), M.Both(T.Sits(q, lx, ly, c), Yes(H.hits(b, x, y, G.sx(lx, c), G.sy(ly, c), q))))))

def l_cell(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +k: Nat, +q: B.Tile, +c: G.Cell, h: LeadsAt(us, cs, lx, ly, b, x, y, to, m, k, q, c)) -> H.CAt(cs, m, c):
  (a1, h1) = h
  a1

def l_to(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +k: Nat, +q: B.Tile, +c: G.Cell, h: LeadsAt(us, cs, lx, ly, b, x, y, to, m, k, q, c)) -> {to == Some{Game.Link{G.sx(lx, c), G.sy(ly, c)}} : Maybe<&2, Game.Link>}:
  (a1, h1) = h
  (a2, h2) = h1
  a2

def l_at(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +k: Nat, +q: B.Tile, +c: G.Cell, h: LeadsAt(us, cs, lx, ly, b, x, y, to, m, k, q, c)) -> C.At(us, k, q):
  (a1, h1) = h
  (a2, h2) = h1
  (a3, h3) = h2
  a3

def l_sits(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +k: Nat, +q: B.Tile, +c: G.Cell, h: LeadsAt(us, cs, lx, ly, b, x, y, to, m, k, q, c)) -> T.Sits(q, lx, ly, c):
  (a1, h1) = h
  (a2, h2) = h1
  (a3, h3) = h2
  (a4, a5) = h3
  a4

def l_hits(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +k: Nat, +q: B.Tile, +c: G.Cell, h: LeadsAt(us, cs, lx, ly, b, x, y, to, m, k, q, c)) -> Yes(H.hits(b, x, y, G.sx(lx, c), G.sy(ly, c), q)):
  (a1, h1) = h
  (a2, h2) = h1
  (a3, h3) = h2
  (a4, a5) = h3
  a5

def joined_c(+v: E.Env, +fa: E.Facts(v), +c: G.Cell, +c2: G.Cell, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +e2: H.CAt(FT.cells(v), m, c2), +ex: {x == G.sx(E.left(v), c) : Nat}, +ey: {y == G.sy(E.low(v), c) : Nat},
    +pb: {phase_at(FC.seen_at(v, c)) == RO.is_phase(b) : Bool}, +k2: Nat, +q: B.Tile, +c3: G.Cell, +h3: LeadsAt(FC.us(v), FT.cells(v), E.left(v), E.low(v), b, x, y, to, m, k2, q, c3)) -> Joined(v, c, c2):
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +g = {some_c(FT.cells(v), m, c3, c2, l_cell(FC.us(v), FT.cells(v), lx, ly, b, x, y, to, m, k2, q, c3, h3), e2) : {c3 == c2 : G.Cell}}
  joined_q(q, v, fa, c, c2, b, x, y, k2, C.at_left(FC.us(v), k2, FC.tl(v), q, l_at(FC.us(v), FT.cells(v), lx, ly, b, x, y, to, m, k2, q, c3, h3)), (%g : T.Sits(q, lx, ly, _)
    l_sits(FC.us(v), FT.cells(v), lx, ly, b, x, y, to, m, k2, q, c3, h3)), ex, ey, (%g : Yes(H.hits(b, x, y, G.sx(lx, _), G.sy(ly, _), q))
    l_hits(FC.us(v), FT.cells(v), lx, ly, b, x, y, to, m, k2, q, c3, h3)), pb)

def joined_l(+v: E.Env, +fa: E.Facts(v), +c: G.Cell, +c2: G.Cell, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +e2: H.CAt(FT.cells(v), m, c2), +ex: {x == G.sx(E.left(v), c) : Nat}, +ey: {y == G.sy(E.low(v), c) : Nat},
    +pb: {phase_at(FC.seen_at(v, c)) == RO.is_phase(b) : Bool}, l: H.Leads(FC.us(v), FT.cells(v), E.left(v), E.low(v), b, x, y, to, m)) -> Joined(v, c, c2):
  (+k2, h1) = l
  (+q, h2) = h1
  (+c3, h3) = h2
  joined_c(v, fa, c, c2, b, x, y, to, m, e2, ex, ey, pb, k2, q, c3, h3)

def joined_t(t: B.Tile, +v: E.Env, +fa: E.Facts(v), +dr: FC.Dry(v), +k: Nat, +c: G.Cell, +c2: G.Cell, +m: Nat, +d: Game.Rot, +lm: Yes(Nat.is_lt(m, 6n)), +e2: H.CAt(FT.cells(v), m, c2), +s: T.Sits(t, E.left(v), E.low(v), c), +h: Yes(K.has([K.Link{m, d}], E.kind(v, t, k))),
    +sn: {FC.seen_at(v, c) == Some{B.Spot{k, t}} : Maybe<&2, B.Spot>}) -> Joined(v, c, c2):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      +lx = {E.left(v) : Nat}
      +ly = {E.low(v) : Nat}
      joined_l(v, fa, c, c2, b, x, y, to, m, e2, M.fst({x == G.sx(lx, c) : Nat}, {y == G.sy(ly, c) : Nat}, s), M.snd({x == G.sx(lx, c) : Nat}, {y == G.sy(ly, c) : Nat}, s), seen_ph(v, k, B.Tile{b, x, y, r, i, to, ls}, c, sn),
        H.leads(FC.us(v), FC.tl(v), FC.tail_no(v, dr), E.frame(v), lx, ly, b, x, y, r, i, to, ls, m, d, lm, H.is_link(b, FC.us(v), FC.tl(v), E.frame(v), lx, ly, x, y, r, i, to, ls, k, m, d, h)))

def joined_h(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +c: G.Cell, +c2: G.Cell, +m: Nat, +d: Game.Rot, +lm: Yes(Nat.is_lt(m, 6n)), +e2: H.CAt(FT.cells(v), m, c2), +k: Nat, +t: B.Tile, +h: FC.Tiled(v, k, t, c, K.Link{m, d})) -> Joined(v, c, c2):
  +fa = {FT.n_facts(v, ks, n) : E.Facts(v)}
  joined_t(t, v, fa, dr, k, c, c2, m, d, lm, e2, tiled_sits(v, k, t, c, K.Link{m, d}, h), tiled_kind(v, k, t, c, K.Link{m, d}, h), tiled_seen(v, fa, k, t, c, K.Link{m, d}, h))

def joined_o(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +c: G.Cell, +c2: G.Cell, +m: Nat, +d: Game.Rot, +lm: Yes(Nat.is_lt(m, 6n)), +e2: H.CAt(FT.cells(v), m, c2), o: FC.TileOf(v, c, K.Link{m, d})) -> Joined(v, c, c2):
  (+k, o1) = o
  (+t, h) = o1
  joined_h(v, ks, n, dr, c, c2, m, d, lm, e2, k, t, h)

# Cell j links to cell m.
def joined(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +j: Nat, +c: G.Cell, +ec: H.CAt(FT.cells(v), j, c), +m: Nat, +d: Game.Rot, +ek: FT.KAt(ks, j, K.Link{m, d}), +lm: Yes(Nat.is_lt(m, 6n)), +c2: G.Cell, +e2: H.CAt(FT.cells(v), m, c2)) -> Joined(v, c, c2):
  joined_o(v, ks, n, dr, c, c2, m, d, lm, e2, FC.tile_of(v, ks, n, dr, j, c, K.Link{m, d}, ec, ek, {==}))

def long_ph(+v: E.Env, +c: G.Cell, +c2: G.Cell, +lo: Yes(Bool.not(cell_dist(c, c2))), j: Joined(v, c, c2)) -> M.Both(Ph(v, c), Ph(v, c2)):
  (+b, h1) = j
  (+q, h2) = h1
  (+sp, h3) = h2
  (+n, h4) = h3
  (+p1, p2) = h4
  +w = {long_two(b, q, B.dist(G.sx(E.left(v), c), G.sx(E.left(v), c2)), B.dist(G.sy(E.low(v), c), G.sy(E.low(v), c2)), sp, n, +z => D.both_ways(cell_dist(c, c2), lo, short_go(E.left(v), E.low(v), c, c2, z))) : M.Both(Yes(RO.is_phase(b)), Yes(RO.is_phase(q)))}
  (Equal.trans(Bool, phase_at(FC.seen_at(v, c)), RO.is_phase(b), True{}, p1, M.fst(Yes(RO.is_phase(b)), Yes(RO.is_phase(q)), w)), Equal.trans(Bool, phase_at(FC.seen_at(v, c2)), RO.is_phase(q), True{}, p2, M.snd(Yes(RO.is_phase(b)), Yes(RO.is_phase(q)), w)))

def next_ph(+v: E.Env, +c: G.Cell, +c2: G.Cell, +p: Ph(v, c), j: Joined(v, c, c2)) -> Ph(v, c2):
  (+b, h1) = j
  (+q, h2) = h1
  (+sp, h3) = h2
  (n, h4) = h3
  (+p1, p2) = h4
  Equal.trans(Bool, phase_at(FC.seen_at(v, c2)), RO.is_phase(q), True{}, p2, span_phase(b, q, sp, Equal.trans(Bool, RO.is_phase(b), phase_at(FC.seen_at(v, c)), True{}, Equal.sym(Bool, phase_at(FC.seen_at(v, c)), RO.is_phase(b), p1), p)))
