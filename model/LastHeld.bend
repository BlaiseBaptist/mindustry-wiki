import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastEnds.bend as EN
import ./LastFire.bend as F
import ./LastFits.bend as Fi
import ./LastPlace.bend as G
import ./LastPlaced.bend as Z
import ./LastRim.bend as D
import ./LastSeat.bend as S
import ./LastShape.bend as N
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as Y
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P

# From a place of the strip back to the print: an unloader or a plastanium conveyor in the view is a block of the print.

# ---- The places of a shape ----

def nth(t: N.Ten, +j: Nat) -> G.Cell:
  T.cell_of(List.get(&2, G.Cell, G.cells_of(N.frame(t)), j))

def nth_is(t: N.Ten, j: Nat, +h: M.Yes(Nat.is_lt(j, 6n))) -> {List.get(&2, G.Cell, G.cells_of(N.frame(t)), j) == Some{nth(t, j)} : Maybe<&2, G.Cell>}:
  match t j:
    case N.ASwap{} 0n:
      {==}
    case N.ASwap{} 1n:
      {==}
    case N.ASwap{} 2n:
      {==}
    case N.ASwap{} 3n:
      {==}
    case N.ASwap{} 4n:
      {==}
    case N.ASwap{} 5n:
      {==}
    case N.ASwap{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.ASwap{})), 6n+m) == Some{nth(N.ASwap{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.BSwap{} 0n:
      {==}
    case N.BSwap{} 1n:
      {==}
    case N.BSwap{} 2n:
      {==}
    case N.BSwap{} 3n:
      {==}
    case N.BSwap{} 4n:
      {==}
    case N.BSwap{} 5n:
      {==}
    case N.BSwap{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.BSwap{})), 6n+m) == Some{nth(N.BSwap{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.CSwap{} 0n:
      {==}
    case N.CSwap{} 1n:
      {==}
    case N.CSwap{} 2n:
      {==}
    case N.CSwap{} 3n:
      {==}
    case N.CSwap{} 4n:
      {==}
    case N.CSwap{} 5n:
      {==}
    case N.CSwap{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.CSwap{})), 6n+m) == Some{nth(N.CSwap{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.BSpin{} 0n:
      {==}
    case N.BSpin{} 1n:
      {==}
    case N.BSpin{} 2n:
      {==}
    case N.BSpin{} 3n:
      {==}
    case N.BSpin{} 4n:
      {==}
    case N.BSpin{} 5n:
      {==}
    case N.BSpin{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.BSpin{})), 6n+m) == Some{nth(N.BSpin{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.ASpin{} 0n:
      {==}
    case N.ASpin{} 1n:
      {==}
    case N.ASpin{} 2n:
      {==}
    case N.ASpin{} 3n:
      {==}
    case N.ASpin{} 4n:
      {==}
    case N.ASpin{} 5n:
      {==}
    case N.ASpin{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.ASpin{})), 6n+m) == Some{nth(N.ASpin{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.ASame{} 0n:
      {==}
    case N.ASame{} 1n:
      {==}
    case N.ASame{} 2n:
      {==}
    case N.ASame{} 3n:
      {==}
    case N.ASame{} 4n:
      {==}
    case N.ASame{} 5n:
      {==}
    case N.ASame{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.ASame{})), 6n+m) == Some{nth(N.ASame{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.BSame{} 0n:
      {==}
    case N.BSame{} 1n:
      {==}
    case N.BSame{} 2n:
      {==}
    case N.BSame{} 3n:
      {==}
    case N.BSame{} 4n:
      {==}
    case N.BSame{} 5n:
      {==}
    case N.BSame{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.BSame{})), 6n+m) == Some{nth(N.BSame{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.CSame{} 0n:
      {==}
    case N.CSame{} 1n:
      {==}
    case N.CSame{} 2n:
      {==}
    case N.CSame{} 3n:
      {==}
    case N.CSame{} 4n:
      {==}
    case N.CSame{} 5n:
      {==}
    case N.CSame{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.CSame{})), 6n+m) == Some{nth(N.CSame{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.BFlip{} 0n:
      {==}
    case N.BFlip{} 1n:
      {==}
    case N.BFlip{} 2n:
      {==}
    case N.BFlip{} 3n:
      {==}
    case N.BFlip{} 4n:
      {==}
    case N.BFlip{} 5n:
      {==}
    case N.BFlip{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.BFlip{})), 6n+m) == Some{nth(N.BFlip{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))
    case N.AFlip{} 0n:
      {==}
    case N.AFlip{} 1n:
      {==}
    case N.AFlip{} 2n:
      {==}
    case N.AFlip{} 3n:
      {==}
    case N.AFlip{} 4n:
      {==}
    case N.AFlip{} 5n:
      {==}
    case N.AFlip{} 6n++m:
      Empty.absurd({List.get(&2, G.Cell, G.cells_of(N.frame(N.AFlip{})), 6n+m) == Some{nth(N.AFlip{}, 6n+m)} : Maybe<&2, G.Cell>}, V.none_below(m, h))

def nth_no(t: N.Ten, j: Nat, +h: M.Yes(Nat.is_lt(j, 6n))) -> {G.number_of(G.cells_of(N.frame(t)), nth(t, j)) == j : Nat}:
  match t j:
    case N.ASwap{} 0n:
      {==}
    case N.ASwap{} 1n:
      {==}
    case N.ASwap{} 2n:
      {==}
    case N.ASwap{} 3n:
      {==}
    case N.ASwap{} 4n:
      {==}
    case N.ASwap{} 5n:
      {==}
    case N.ASwap{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.ASwap{})), nth(N.ASwap{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.BSwap{} 0n:
      {==}
    case N.BSwap{} 1n:
      {==}
    case N.BSwap{} 2n:
      {==}
    case N.BSwap{} 3n:
      {==}
    case N.BSwap{} 4n:
      {==}
    case N.BSwap{} 5n:
      {==}
    case N.BSwap{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.BSwap{})), nth(N.BSwap{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.CSwap{} 0n:
      {==}
    case N.CSwap{} 1n:
      {==}
    case N.CSwap{} 2n:
      {==}
    case N.CSwap{} 3n:
      {==}
    case N.CSwap{} 4n:
      {==}
    case N.CSwap{} 5n:
      {==}
    case N.CSwap{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.CSwap{})), nth(N.CSwap{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.BSpin{} 0n:
      {==}
    case N.BSpin{} 1n:
      {==}
    case N.BSpin{} 2n:
      {==}
    case N.BSpin{} 3n:
      {==}
    case N.BSpin{} 4n:
      {==}
    case N.BSpin{} 5n:
      {==}
    case N.BSpin{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.BSpin{})), nth(N.BSpin{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.ASpin{} 0n:
      {==}
    case N.ASpin{} 1n:
      {==}
    case N.ASpin{} 2n:
      {==}
    case N.ASpin{} 3n:
      {==}
    case N.ASpin{} 4n:
      {==}
    case N.ASpin{} 5n:
      {==}
    case N.ASpin{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.ASpin{})), nth(N.ASpin{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.ASame{} 0n:
      {==}
    case N.ASame{} 1n:
      {==}
    case N.ASame{} 2n:
      {==}
    case N.ASame{} 3n:
      {==}
    case N.ASame{} 4n:
      {==}
    case N.ASame{} 5n:
      {==}
    case N.ASame{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.ASame{})), nth(N.ASame{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.BSame{} 0n:
      {==}
    case N.BSame{} 1n:
      {==}
    case N.BSame{} 2n:
      {==}
    case N.BSame{} 3n:
      {==}
    case N.BSame{} 4n:
      {==}
    case N.BSame{} 5n:
      {==}
    case N.BSame{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.BSame{})), nth(N.BSame{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.CSame{} 0n:
      {==}
    case N.CSame{} 1n:
      {==}
    case N.CSame{} 2n:
      {==}
    case N.CSame{} 3n:
      {==}
    case N.CSame{} 4n:
      {==}
    case N.CSame{} 5n:
      {==}
    case N.CSame{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.CSame{})), nth(N.CSame{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.BFlip{} 0n:
      {==}
    case N.BFlip{} 1n:
      {==}
    case N.BFlip{} 2n:
      {==}
    case N.BFlip{} 3n:
      {==}
    case N.BFlip{} 4n:
      {==}
    case N.BFlip{} 5n:
      {==}
    case N.BFlip{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.BFlip{})), nth(N.BFlip{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))
    case N.AFlip{} 0n:
      {==}
    case N.AFlip{} 1n:
      {==}
    case N.AFlip{} 2n:
      {==}
    case N.AFlip{} 3n:
      {==}
    case N.AFlip{} 4n:
      {==}
    case N.AFlip{} 5n:
      {==}
    case N.AFlip{} 6n++m:
      Empty.absurd({G.number_of(G.cells_of(N.frame(N.AFlip{})), nth(N.AFlip{}, 6n+m)) == 6n+m : Nat}, V.none_below(m, h))

# ---- Unloaders and plastanium conveyors ----

def dev(b: B.Block) -> Bool:
  match b:
    case B.Unloader{}:
      True{}
    case B.Plastanium{}:
      True{}
    case o:
      False{}

def dev_k(k: K.K) -> Bool:
  match k:
    case K.Unl{c, s, x}:
      True{}
    case K.Load{r}:
      True{}
    case o:
      False{}

def link_dev(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(dev_k(W.link_kind(w, g, lx, ly, ts, n)))) -> Empty:
  match w:
    case None{}:
      M.clash(h)
    case Some{B.Way{k, d}}:
      M.clash(h)

def kind_dev(b: B.Block, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +h: M.Yes(dev_k(W.kind(B.Tile{b, x, y, r, it, to, ls}, k, g, lx, ly, ts, n)))) -> M.Yes(dev(b)):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Node{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Yes(False{}), link_dev(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, it, to, ls}), g, lx, ly, ts, n, h))
    case B.Phase{}:
      Empty.absurd(M.Yes(False{}), link_dev(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, it, to, ls}), g, lx, ly, ts, n, h))
    case B.Sorter{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Router{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def dev_void(b: B.Block, +h: M.Yes(dev(b))) -> {C.is_void(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({C.is_void(B.Smelter{}) == False{} : Bool}, M.clash(h))
    case B.Node{}:
      Empty.absurd({C.is_void(B.Node{}) == False{} : Bool}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({C.is_void(B.Conveyor{}) == False{} : Bool}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({C.is_void(B.Titanium{}) == False{} : Bool}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({C.is_void(B.Armored{}) == False{} : Bool}, M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd({C.is_void(B.Junction{}) == False{} : Bool}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({C.is_void(B.Bridge{}) == False{} : Bool}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({C.is_void(B.Phase{}) == False{} : Bool}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({C.is_void(B.Sorter{}) == False{} : Bool}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({C.is_void(B.Inverted{}) == False{} : Bool}, M.clash(h))
    case B.Router{}:
      Empty.absurd({C.is_void(B.Router{}) == False{} : Bool}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({C.is_void(B.Distributor{}) == False{} : Bool}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({C.is_void(B.Overflow{}) == False{} : Bool}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({C.is_void(B.Underflow{}) == False{} : Bool}, M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({C.is_void(B.Driver{}) == False{} : Bool}, M.clash(h))
    case B.Void{}:
      Empty.absurd({C.is_void(B.Void{}) == False{} : Bool}, M.clash(h))

def dev_oven(b: B.Block, +h: M.Yes(dev(b))) -> {W.is_oven(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({W.is_oven(B.Smelter{}) == False{} : Bool}, M.clash(h))
    case B.Node{}:
      Empty.absurd({W.is_oven(B.Node{}) == False{} : Bool}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({W.is_oven(B.Conveyor{}) == False{} : Bool}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({W.is_oven(B.Titanium{}) == False{} : Bool}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({W.is_oven(B.Armored{}) == False{} : Bool}, M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd({W.is_oven(B.Junction{}) == False{} : Bool}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({W.is_oven(B.Bridge{}) == False{} : Bool}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({W.is_oven(B.Phase{}) == False{} : Bool}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({W.is_oven(B.Sorter{}) == False{} : Bool}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({W.is_oven(B.Inverted{}) == False{} : Bool}, M.clash(h))
    case B.Router{}:
      Empty.absurd({W.is_oven(B.Router{}) == False{} : Bool}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({W.is_oven(B.Distributor{}) == False{} : Bool}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({W.is_oven(B.Overflow{}) == False{} : Bool}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({W.is_oven(B.Underflow{}) == False{} : Bool}, M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({W.is_oven(B.Driver{}) == False{} : Bool}, M.clash(h))
    case B.Void{}:
      Empty.absurd({W.is_oven(B.Void{}) == False{} : Bool}, M.clash(h))

def dev_span(b: B.Block, +h: M.Yes(dev(b))) -> {C.is_span(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({C.is_span(B.Smelter{}) == False{} : Bool}, M.clash(h))
    case B.Node{}:
      Empty.absurd({C.is_span(B.Node{}) == False{} : Bool}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({C.is_span(B.Conveyor{}) == False{} : Bool}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({C.is_span(B.Titanium{}) == False{} : Bool}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({C.is_span(B.Armored{}) == False{} : Bool}, M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd({C.is_span(B.Junction{}) == False{} : Bool}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({C.is_span(B.Bridge{}) == False{} : Bool}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({C.is_span(B.Phase{}) == False{} : Bool}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({C.is_span(B.Sorter{}) == False{} : Bool}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({C.is_span(B.Inverted{}) == False{} : Bool}, M.clash(h))
    case B.Router{}:
      Empty.absurd({C.is_span(B.Router{}) == False{} : Bool}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({C.is_span(B.Distributor{}) == False{} : Bool}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({C.is_span(B.Overflow{}) == False{} : Bool}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({C.is_span(B.Underflow{}) == False{} : Bool}, M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({C.is_span(B.Driver{}) == False{} : Bool}, M.clash(h))
    case B.Void{}:
      Empty.absurd({C.is_span(B.Void{}) == False{} : Bool}, M.clash(h))

def dev_belt(b: B.Block, +h: M.Yes(dev(b))) -> {B.is_belt(b) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.is_belt(B.Smelter{}) == False{} : Bool}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.is_belt(B.Node{}) == False{} : Bool}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.is_belt(B.Conveyor{}) == False{} : Bool}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.is_belt(B.Titanium{}) == False{} : Bool}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.is_belt(B.Armored{}) == False{} : Bool}, M.clash(h))
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      Empty.absurd({B.is_belt(B.Junction{}) == False{} : Bool}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.is_belt(B.Bridge{}) == False{} : Bool}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.is_belt(B.Phase{}) == False{} : Bool}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.is_belt(B.Sorter{}) == False{} : Bool}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.is_belt(B.Inverted{}) == False{} : Bool}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.is_belt(B.Router{}) == False{} : Bool}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.is_belt(B.Distributor{}) == False{} : Bool}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.is_belt(B.Overflow{}) == False{} : Bool}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.is_belt(B.Underflow{}) == False{} : Bool}, M.clash(h))
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      Empty.absurd({B.is_belt(B.Driver{}) == False{} : Bool}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.is_belt(B.Void{}) == False{} : Bool}, M.clash(h))

def dev_one(b: B.Block, +h: M.Yes(dev(b))) -> {B.size(b) == 1n : Nat}:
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
      {==}
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == 1n : Nat}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == 1n : Nat}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == 1n : Nat}, M.clash(h))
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
      {==}
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == 1n : Nat}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == 1n : Nat}, M.clash(h))

# Such a block does not stand outside the print.
def dev_out(+q: B.Tile, +b: B.Block, +l: Game.Link, +r: Game.Rot, +to: Maybe<&2, Game.Link>, +e: {B.outside(b, l, r, to) == q : B.Tile}, +n: {dev(b) == False{} : Bool}, +h: M.Yes(dev(B.block_of(q)))) -> Empty:
  Z.both(dev(b), (%C.outside_block(l, b, r, to) : M.Yes(dev(_))
    (%Equal.sym(B.Tile, B.outside(b, l, r, to), q, e) : M.Yes(dev(B.block_of(_)))
      h)), n)

def belt_dev(b: B.Block, +y: M.Yes(B.is_belt(b))) -> {dev(b) == False{} : Bool}:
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
      Empty.absurd({dev(B.Plastanium{}) == False{} : Bool}, M.clash(y))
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
      Empty.absurd({dev(B.Unloader{}) == False{} : Bool}, M.clash(y))
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def span_dev(b: B.Block, +y: M.Yes(C.is_span(b))) -> {dev(b) == False{} : Bool}:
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
      Empty.absurd({dev(B.Plastanium{}) == False{} : Bool}, M.clash(y))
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
      Empty.absurd({dev(B.Unloader{}) == False{} : Bool}, M.clash(y))
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def role_dev(+v: E.Env, +k: Nat, +t: B.Tile, +h: M.Yes(dev(B.block_of(t))), r: C.Role(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, t)) -> M.Yes(Nat.is_lt(k, E.own(v))):
  match r:
    case Inl{(a, b)}:
      b
    case Inr{Inl{(lo, Inl{(n, (+p, (e, (+b, (+k1, eq)))))})}}:
      Empty.absurd(M.Yes(Nat.is_lt(k, E.own(v))), dev_out(t, b, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), B.back(C.in_side(p)), None{}, eq, belt_dev(b, k1), h))
    case Inr{Inl{(lo, Inr{Inl{(n, (+p, (e, (+b, (+k1, eq)))))}})}}:
      Empty.absurd(M.Yes(Nat.is_lt(k, E.own(v))), dev_out(t, b, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G2{}), B.back(C.in_side(p)), Some{C.port_cell(C.in_x(p), C.in_y(p))}, eq, span_dev(b, k1), h))
    case Inr{Inl{(lo, Inr{Inr{(n, (+p, (e, (+eq, f))))}})}}:
      Empty.absurd(M.Yes(Nat.is_lt(k, E.own(v))), dev_out(t, B.Conveyor{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), C.G1{}), C.out_side(p), None{}, (%C.out_same(p) : {_ == t : B.Tile}
        eq), {==}, h))
    case Inr{Inr{Inl{(hi, (n, (+p, (e, (+eq, f)))))}}}:
      Empty.absurd(M.Yes(Nat.is_lt(k, E.own(v))), dev_out(t, B.Conveyor{}, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.gap_of(C.entry_in(B.shift(E.tiles_of(v)), p))), B.back(C.in_side(p)), None{}, eq, {==}, h))
    case Inr{Inr{Inr{(n, (+p, (+g, (e, eq))))}}}:
      Empty.absurd(M.Yes(Nat.is_lt(k, E.own(v))), dev_out(t, B.Void{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), g), C.out_side(p), None{}, Equal.trans(B.Tile, B.outside(B.Void{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), g), C.out_side(p), None{}), C.void_tile(p, g), t, Equal.sym(B.Tile, C.void_tile(p, g), B.outside(B.Void{}, C.spot_out(C.out_x(p), C.out_y(p), C.out_side(p), g), C.out_side(p), None{}), C.void_same(p, g)), eq), {==}, h))

def dev_own(+v: E.Env, +la: Z.Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +h: M.Yes(dev(B.block_of(t)))) -> M.Yes(Nat.is_lt(k, E.own(v))):
  role_dev(v, k, t, h, C.role(E.tiles_of(v), E.ins_of(v), E.outs_of(v), C.world(E.tiles_of(v), E.ins_of(v), E.outs_of(v), Z.laid_all(v, la)), k, t, e))

# Such a block has a place.
def Seat(+v: E.Env, +k: Nat, +t: B.Tile) -> Type:
  &s:Nat -> (&p:G.Seat -> E.Seated(v, k, t, s, p))

def dev_spot(+v: E.Env, +k: Nat, +t: B.Tile, +h: M.Yes(dev(B.block_of(t))), w: X.Spot, +go: X.Good(v, k, t, w)) -> Seat(v, k, t):
  match w:
    case X.Sit{+s, +p}:
      (s, (p, go))
    case X.Oven{+o, +e}:
      Empty.absurd(Seat(v, k, t), Z.both(W.is_oven(B.block_of(t)), F.f_is(v, k, t, o, e, go), dev_oven(B.block_of(t), h)))
    case X.Out{+b, +x, +y, +s, +l, +u, +z, +p}:
      Empty.absurd(Seat(v, k, t), dev_out(t, b, C.spot_out(x, y, s, C.G2{}), B.back(s), Some{C.port_cell(x, y)}, X.o_is(v, k, t, b, x, y, s, l, u, z, p, go), span_dev(b, X.o_sp(v, k, t, b, x, y, s, l, u, z, p, go)), h))

def dev_open(+v: E.Env, +k: Nat, +t: B.Tile, +h: M.Yes(dev(B.block_of(t))), f: Z.Found(v, k, t)) -> Seat(v, k, t):
  (+w, go) = f
  dev_spot(v, k, t, h, w, go)

def dev_seat(+v: E.Env, +la: Z.Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +h: M.Yes(dev(B.block_of(t)))) -> Seat(v, k, t):
  dev_open(v, k, t, h, Z.own_found(v, la, k, t, e, dev_own(v, la, k, t, e, h), dev_void(B.block_of(t), h)))

# ---- The block at place j ----

# Block k of the print, of one tile, stands on place j and nowhere else; the view shows its kind there.
def Holds(+v: E.Env, +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat) -> Data:
  M.Both(E.Seated(v, k, t, s, p), M.Both(G.Yes(G.has_no(G.js_of(p), j)), M.Both(G.Yes(T.all_num(G.js_of(p), j)), {T.cell_of(List.get(&2, G.Cell, G.cells_of(E.frame(v)), j)) == G.at_of(p) : G.Cell})))

def h_seat(+v: E.Env, +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Holds(v, j, k, t, s, p)) -> E.Seated(v, k, t, s, p):
  (a, b) = h
  a

def h_has(+v: E.Env, +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Holds(v, j, k, t, s, p)) -> G.Yes(G.has_no(G.js_of(p), j)):
  (a, b) = h
  (c, d) = b
  c

def h_all(+v: E.Env, +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Holds(v, j, k, t, s, p)) -> G.Yes(T.all_num(G.js_of(p), j)):
  (a, b) = h
  (c, d) = b
  (e, f) = d
  e

def h_cell(+v: E.Env, +j: Nat, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: Holds(v, j, k, t, s, p)) -> {T.cell_of(List.get(&2, G.Cell, G.cells_of(E.frame(v)), j)) == G.at_of(p) : G.Cell}:
  (a, b) = h
  (c, d) = b
  (e, f) = d
  f

def Held(+v: E.Env, +j: Nat, +q: K.Q) -> Type:
  &k:Nat -> (&t:B.Tile -> (&s:Nat -> (&p:G.Seat -> (Holds(v, j, k, t, s, p) & M.Yes(K.ask(q, E.kind(v, t, k)))))))

# A block that touches a place on one side only: what is said of some place of it holds of j.
def is_j(js: +List<Nat>, +j: Nat, +i: Nat, +a: G.Yes(T.all_num(js, j)), +m: G.Yes(G.has_no(js, i))) -> {j == i : Nat}:
  T.all_num_at(js, j, i, a, m)

def cell_same(a: G.Cell, b: G.Cell, +lx: Nat, +ly: Nat, +x: {G.sx(lx, a) == G.sx(lx, b) : Nat}, +y: {G.sy(ly, a) == G.sy(ly, b) : Nat}) -> {a == b : G.Cell}:
  match a b:
    case G.Cell{+i, +j} G.Cell{+u, +w}:
      %A.add_cancel_l(3n+lx, i, u, x) : {G.Cell{i, j} == G.Cell{_, w} : G.Cell}
      %A.add_cancel_l(3n+ly, j, w, y) : {G.Cell{i, j} == G.Cell{i, _} : G.Cell}
      {==}

def covers_same(t: B.Tile, +lx: Nat, +ly: Nat, +c: G.Cell, +d: G.Cell, +one: {B.size(B.block_of(t)) == 1n : Nat}, s: T.Sits(t, lx, ly, c), +o: M.Yes(B.covers(t, G.sx(lx, d), G.sy(ly, d)))) -> {d == c : G.Cell}:
  match t:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      (+ex, ey) = s
      +g = {(%one : M.Yes(M.inside(G.sx(lx, d), x, _) && M.inside(G.sy(ly, d), y, _))
        o) : M.Yes(M.inside(G.sx(lx, d), x, 1n) && M.inside(G.sy(ly, d), y, 1n))}
      cell_same(d, c, lx, ly, Equal.trans(Nat, G.sx(lx, d), x, G.sx(lx, c), D.one_in(x, G.sx(lx, d), M.left(M.inside(G.sx(lx, d), x, 1n), M.inside(G.sy(ly, d), y, 1n), g)), ex),
        Equal.trans(Nat, G.sy(ly, d), y, G.sy(ly, c), D.one_in(y, G.sy(ly, d), M.right(M.inside(G.sx(lx, d), x, 1n), M.inside(G.sy(ly, d), y, 1n), g)), ey))

def some_k(m: Maybe<&2, K.K>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      True{}

def no_look(-k: K.K, e: {None{} == Some{k} : Maybe<&2, K.K>}) -> Empty:
  M.clash((%e : {False{} == some_k(_) : Bool}
    {==}))

def some_look(+a: K.K, +b: K.K, +e: {Some{a} == Some{b} : Maybe<&2, K.K>}) -> {a == b : K.K}:
  Equal.cong(Maybe<&2, K.K>, K.K, m => R.k_or(m), Some{a}, Some{b}, e)

def holds_at(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +k: Nat, +t: B.Tile, +h: M.Yes(dev(B.block_of(t))), +c: M.Yes(B.covers(t, G.sx(E.left(v), nth(t0, j)), G.sy(E.low(v), nth(t0, j)))), +s: Nat, +p: G.Seat, +se: E.Seated(v, k, t, s, p)) -> Holds(v, j, k, t, s, p):
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +g = {E.frame(v) : G.Frame}
  +cj = {nth(t0, j) : G.Cell}
  +one = {dev_one(B.block_of(t), h) : {B.size(B.block_of(t)) == 1n : Nat}}
  +so = {Equal.trans(Nat, G.size_of(p), B.size(B.block_of(t)), 1n, Equal.sym(Nat, B.size(B.block_of(t)), G.size_of(p), E.s_size(v, k, t, s, p, se)), one) : {G.size_of(p) == 1n : Nat}}
  +sa = {covers_same(t, lx, ly, G.at_of(p), cj, one, E.s_sits(v, k, t, s, p, se), c) : {cj == G.at_of(p) : G.Cell}}
  +nj = {(%Equal.sym(G.Frame, g, N.frame(t0), fr) : {G.number_of(G.cells_of(_), cj) == j : Nat}
    nth_no(t0, j, lt)) : {G.number_of(G.cells_of(g), cj) == j : Nat}}
  +nu = {(%sa : {G.number_of(G.cells_of(g), _) == j : Nat}
    nj) : {G.number_of(G.cells_of(g), G.at_of(p)) == j : Nat}}
  +an = {T.ones_at(G.seats_of(g), p, G.cells_of(g), E.s_in(v, k, t, s, p, se), E.ones_of(v, fa)) : G.Yes(T.all_num(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n))}
  +al = {(%nu : G.Yes(T.all_num(G.js_of(p), _))
    C.or_do(T.all_num(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p))), Nat.is_eq(G.size_of(p), 2n), M.Yes(T.all_num(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p)))), an, +z => z,
      +z => Empty.absurd(M.Yes(T.all_num(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p)))), M.clash((%so : M.Yes(Nat.is_eq(_, 2n))
        z))))) : G.Yes(T.all_num(G.js_of(p), j))}
  (se, ((%nu : G.Yes(G.has_no(G.js_of(p), _))
    T.number_in(p, g, E.foot(v), E.has_of(v, fa, k, t, s, p, se))), (al, (%Equal.sym(G.Frame, g, N.frame(t0), fr) : {T.cell_of(List.get(&2, G.Cell, G.cells_of(_), j)) == G.at_of(p) : G.Cell}
    sa))))

def held_spot(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +q: K.Q, +k: Nat, +t: B.Tile, +h: M.Yes(dev(B.block_of(t))), +c: M.Yes(B.covers(t, G.sx(E.left(v), nth(t0, j)), G.sy(E.low(v), nth(t0, j)))), +a: M.Yes(K.ask(q, E.kind(v, t, k))), w: X.Spot, +go: X.Good(v, k, t, w)) -> Held(v, j, q):
  match w:
    case X.Sit{+s, +p}:
      (k, (t, (s, (p, (holds_at(t0, v, fr, fa, j, lt, k, t, h, c, s, p, go), a)))))
    case X.Oven{+o, +e}:
      Empty.absurd(Held(v, j, q), Z.both(W.is_oven(B.block_of(t)), F.f_is(v, k, t, o, e, go), dev_oven(B.block_of(t), h)))
    case X.Out{+b, +x, +y, +s, +l, +u, +z, +p}:
      Empty.absurd(Held(v, j, q), dev_out(t, b, C.spot_out(x, y, s, C.G2{}), B.back(s), Some{C.port_cell(x, y)}, X.o_is(v, k, t, b, x, y, s, l, u, z, p, go), span_dev(b, X.o_sp(v, k, t, b, x, y, s, l, u, z, p, go)), h))

def held_open(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +q: K.Q, +k: Nat, +t: B.Tile, +h: M.Yes(dev(B.block_of(t))), +c: M.Yes(B.covers(t, G.sx(E.left(v), nth(t0, j)), G.sy(E.low(v), nth(t0, j)))), +a: M.Yes(K.ask(q, E.kind(v, t, k))), f: Z.Found(v, k, t)) -> Held(v, j, q):
  (+w, go) = f
  held_spot(t0, v, fr, fa, j, lt, q, k, t, h, c, a, w, go)

def tile_dev(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(dev_k(W.kind(t, k, g, lx, ly, ts, n)))) -> M.Yes(dev(B.block_of(t))):
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      kind_dev(b, k, g, lx, ly, ts, n, x, y, r, it, to, ls, h)

def held_at(m: Maybe<&2, B.Spot>, +t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +q: K.Q, +a: M.Yes(K.ask(q, W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))), +d: M.Yes(dev_k(W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)))),
    fo: PF.Found(E.site(v), m, G.sx(E.left(v), nth(t0, j)), G.sy(E.low(v), nth(t0, j)))) -> Held(v, j, q):
  match m:
    case None{}:
      Empty.absurd(Held(v, j, q), M.clash(d))
    case Some{B.Spot{+k, +t}}:
      (+at, +c0) = fo
      +h = {tile_dev(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), d) : M.Yes(dev(B.block_of(t)))}
      held_open(t0, v, fr, fa, j, lt, q, k, t, h, c0, a, Z.own_found(v, la, k, t, at, dev_own(v, la, k, t, at, h), dev_void(B.block_of(t), h)))

# One question about place j of the view, asked of the masks.
def one_kind(vs: +List<V.View>, j: Nat, +k: K.K, e: R.Is(vs, j, k)) -> {K.kinds(V.single(vs), j) == [k] : +List<K.K>}:
  match vs j:
    case Nil{} j:
      Empty.absurd({K.kinds(Nil{}, j) == [k] : +List<K.K>}, no_look(k, e))
    case Con{V.View{+a, e1, n, w, s}, r} 0n:
      %some_look(a, k, e) : {[a] == [_] : +List<K.K>}
      {==}
    case Con{V.View{a, e1, n, w, s}, +r} 1n++i:
      one_kind(r, i, k, e)

def all_one(+q: K.Q, +vs: +List<V.View>, +j: Nat, +k: K.K, +e: R.Is(vs, j, k), +h: M.Yes(K.all(q, K.kinds(V.single(vs), j)))) -> M.Yes(K.ask(q, k)):
  M.left(K.ask(q, k), True{}, (%one_kind(vs, j, k, e) : M.Yes(K.all(q, _))
    h))

def any_one(+q: K.Q, +vs: +List<V.View>, +j: Nat, +k: K.K, +e: R.Is(vs, j, k), +h: M.Yes(K.ask(q, k))) -> M.Yes(K.any(q, K.kinds(V.single(vs), j))):
  %Equal.sym(+List<K.K>, K.kinds(V.single(vs), j), [k], one_kind(vs, j, k, e)) : M.Yes(K.any(q, _))
  C.or_l(K.ask(q, k), False{}, h)

def nth_view(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n))) -> R.Is(E.view(v), j, W.kind_at(B.find(E.site(v), 0n, G.sx(E.left(v), nth(t0, j)), G.sy(E.low(v), nth(t0, j))), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v))):
  T.look_view(G.cells_of(E.frame(v)), j, nth(t0, j), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v), (%Equal.sym(G.Frame, E.frame(v), N.frame(t0), fr) : {List.get(&2, G.Cell, G.cells_of(_), j) == Some{nth(t0, j)} : Maybe<&2, G.Cell>}
    nth_is(t0, j, lt)))

def q_dev(q: K.Q) -> Bool:
  match q:
    case K.Loads{}:
      True{}
    case K.Unls{}:
      True{}
    case K.Frees{}:
      True{}
    case o:
      False{}

def ask_dev(q: K.Q, k: K.K, +y: M.Yes(q_dev(q)), +h: M.Yes(K.ask(q, k))) -> M.Yes(dev_k(k)):
  match q k:
    case K.Give{q0, q1, q2, q3} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Take{q0, q1, q2, q3} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Sure{q0, q1, q2, q3, q4} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Enter{q0, q1, q2} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Lets{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Passes{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.To{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.From{q0, q1} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Points{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Aims{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Armed{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Live{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Dead{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Hubs{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Crosses{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Overs{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Gates{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Sorts{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Unls{} K.Inert{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Hub{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Cross{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Gate{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Tray{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Load{k0}:
      {==}
    case K.Unls{} K.End{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Belt{k0}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Arm{k0}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Sort{k0, k1, k2}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Unls{} K.Unl{k0, k1, k2}:
      {==}
    case K.Unls{} K.Link{k0, k1}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Inert{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Hub{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Cross{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Gate{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Tray{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Load{k0}:
      {==}
    case K.Frees{} K.End{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Belt{k0}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Arm{k0}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Sort{k0, k1, k2}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Frees{} K.Unl{k0, k1, k2}:
      {==}
    case K.Frees{} K.Link{k0, k1}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Ends{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Bound{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Links{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Spans{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Belts{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Trays{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Packs{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Loads{} K.Inert{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Hub{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Cross{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Gate{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Tray{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Load{k0}:
      {==}
    case K.Loads{} K.End{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Belt{k0}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Arm{k0}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Sort{k0, k1, k2}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Loads{} K.Unl{k0, k1, k2}:
      {==}
    case K.Loads{} K.Link{k0, k1}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case K.Faces{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Meets{q0} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Milds{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))
    case K.Tracks{} k:
      Empty.absurd(M.Yes(dev_k(k)), M.clash(y))

# An unloader or a loading conveyor at place j of the view.
def held(+t0: N.Ten, +v: E.Env, +fr: {E.frame(v) == N.frame(t0) : G.Frame}, +fa: E.Facts(v), +la: Z.Laid(v), +j: Nat, +lt: M.Yes(Nat.is_lt(j, 6n)), +q: K.Q, +y: M.Yes(q_dev(q)), +h: M.Yes(K.all(q, K.kinds(V.single(E.view(v)), j)))) -> Held(v, j, q):
  +x = {G.sx(E.left(v), nth(t0, j)) : Nat}
  +z = {G.sy(E.low(v), nth(t0, j)) : Nat}
  +m = {B.find(E.site(v), 0n, x, z) : Maybe<&2, B.Spot>}
  +k = {W.kind_at(m, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)) : K.K}
  +a = {all_one(q, E.view(v), j, k, nth_view(t0, v, fr, j, lt), h) : M.Yes(K.ask(q, k))}
  held_at(m, t0, v, fr, fa, la, j, lt, q, a, ask_dev(q, k, y, a), PF.found(E.site(v), 0n, E.site(v), x, z, {==}))
