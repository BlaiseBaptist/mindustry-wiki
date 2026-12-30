import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCarry.bend as R
import ./LastCheck.bend as V
import ./LastGive.bend as I
import ./LastPlace.bend as G
import ./LastSeat.bend as S
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastTake.bend as U
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# From one own block to another: through a side, by a link, or as a stack.

def side_some(m: Maybe<&2, Game.Rot>, +o: Game.Rot, h: M.Yes(H.on_side(m, o))) -> {m == Some{o} : Maybe<&2, Game.Rot>}:
  match m:
    case None{}:
      S.false_yes({None{} == Some{o} : Maybe<&2, Game.Rot>}, h)
    case Some{+d}:
      %C.rot_true(d, o, h) : {Some{d} == Some{_} : Maybe<&2, Game.Rot>}
      {==}

def Rests(+a: Game.Rot, +d: Game.Rot, +n: Nat) -> Data:
  M.Both({a == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat}))

def rests_d(+a: Game.Rot, +d: Game.Rot, +n: Nat, h: Rests(a, d, n)) -> {a == Game.East{} : Game.Rot}:
  (x, y) = h
  x

def rests_n(+a: Game.Rot, +d: Game.Rot, +n: Nat, h: Rests(a, d, n)) -> {0n == n : Nat}:
  (x, y) = h
  (z, w) = y
  w

# ---- What some kinds are ----

def span_kind(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat) -> M.Yes(K.ask(K.Spans{}, W.link_kind(w, g, lx, ly, ts, n))):
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

def tray_yes(b: Bool, h: M.Yes(b)) -> {W.tray_if(b) == K.Tray{} : K.K}:
  match b:
    case True{}:
      {==}
    case False{}:
      S.false_yes({W.tray_if(False{}) == K.Tray{} : K.K}, h)

# A bridge or a phase conveyor.
def spans(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(C.is_span(B.block_of(t)))) -> M.Yes(K.ask(K.Spans{}, W.kind(t, k, g, lx, ly, ts, n))):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Node{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Conveyor{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Titanium{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Armored{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Plastanium{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Junction{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Bridge{}:
          span_kind(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n)
        case B.Phase{}:
          span_kind(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n)
        case B.Sorter{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Inverted{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Router{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Distributor{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Distributor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Overflow{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Underflow{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Unloader{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Driver{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)
        case B.Void{}:
          S.false_yes(M.Yes(K.ask(K.Spans{}, W.kind(B.Tile{B.Void{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n))), h)

def span_link(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +h: M.Yes(C.is_span(B.block_of(t)))) -> {W.kind(t, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, t), g, lx, ly, ts, n) : K.K}:
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          S.false_yes({W.kind(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Smelter{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Node{}:
          S.false_yes({W.kind(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Node{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Conveyor{}:
          S.false_yes({W.kind(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Conveyor{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Titanium{}:
          S.false_yes({W.kind(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Titanium{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Armored{}:
          S.false_yes({W.kind(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Armored{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Plastanium{}:
          S.false_yes({W.kind(B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Junction{}:
          S.false_yes({W.kind(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Junction{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          S.false_yes({W.kind(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Sorter{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Inverted{}:
          S.false_yes({W.kind(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Inverted{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Router{}:
          S.false_yes({W.kind(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Router{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Distributor{}:
          S.false_yes({W.kind(B.Tile{B.Distributor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Distributor{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Overflow{}:
          S.false_yes({W.kind(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Overflow{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Underflow{}:
          S.false_yes({W.kind(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Underflow{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Unloader{}:
          S.false_yes({W.kind(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Unloader{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Driver{}:
          S.false_yes({W.kind(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Driver{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)
        case B.Void{}:
          S.false_yes({W.kind(B.Tile{B.Void{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == W.link_kind(B.link_way(ts, B.Tile{B.Void{}, x, y, r, i, to, ls}), g, lx, ly, ts, n) : K.K}, h)

# It holds an item in one way only; so does a plastanium conveyor.
def span_rests(t: B.Tile, +d: Game.Rot, +n: Nat, +a: Game.Rot, +h: M.Yes(C.is_span(B.block_of(t))), +p: M.Yes(I.poised(B.block_of(t), d, n))) -> M.Both({W.dir_if(W.steers(B.block_of(t)), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Smelter{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Node{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Node{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Conveyor{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Conveyor{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Titanium{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Titanium{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Armored{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Armored{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Plastanium{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Plastanium{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Junction{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Junction{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Bridge{}:
          ({==}, T.east_is(d, n, p))
        case B.Phase{}:
          ({==}, T.east_is(d, n, p))
        case B.Sorter{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Sorter{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Inverted{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Inverted{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Router{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Router{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Distributor{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Distributor{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Overflow{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Overflow{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Underflow{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Underflow{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Unloader{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Unloader{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Driver{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Driver{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Void{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Void{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)

def tray_rests(t: B.Tile, +d: Game.Rot, +n: Nat, +a: Game.Rot, +h: M.Yes(B.stack_block(B.block_of(t))), +p: M.Yes(I.poised(B.block_of(t), d, n))) -> M.Both({W.dir_if(W.steers(B.block_of(t)), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Smelter{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Node{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Node{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Conveyor{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Conveyor{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Titanium{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Titanium{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Armored{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Armored{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Plastanium{}:
          ({==}, T.east_is(d, n, p))
        case B.Junction{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Junction{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Bridge{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Bridge{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Phase{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Phase{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Sorter{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Sorter{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Inverted{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Inverted{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Router{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Router{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Distributor{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Distributor{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Overflow{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Overflow{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Underflow{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Underflow{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Unloader{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Unloader{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Driver{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Driver{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)
        case B.Void{}:
          S.false_yes(M.Both({W.dir_if(W.steers(B.Void{}), a) == Game.East{} : Game.Rot}, M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat})), h)

def tray_kind(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +i0: M.Item, +h: M.Yes(B.stack_block(B.block_of(t))), +c: M.Yes(C.can(B.block_of(t), t, ts, k, i0))) -> {W.kind(t, k, g, lx, ly, ts, n) == K.Tray{} : K.K}:
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          S.false_yes({W.kind(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Node{}:
          S.false_yes({W.kind(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Conveyor{}:
          S.false_yes({W.kind(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Titanium{}:
          S.false_yes({W.kind(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Armored{}:
          S.false_yes({W.kind(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Plastanium{}:
          tray_yes(C.can(B.Plastanium{}, B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, ts, k, M.Coal{}), c)
        case B.Junction{}:
          S.false_yes({W.kind(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Bridge{}:
          S.false_yes({W.kind(B.Tile{B.Bridge{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Phase{}:
          S.false_yes({W.kind(B.Tile{B.Phase{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Sorter{}:
          S.false_yes({W.kind(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Inverted{}:
          S.false_yes({W.kind(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Router{}:
          S.false_yes({W.kind(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Distributor{}:
          S.false_yes({W.kind(B.Tile{B.Distributor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Overflow{}:
          S.false_yes({W.kind(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Underflow{}:
          S.false_yes({W.kind(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Unloader{}:
          S.false_yes({W.kind(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Driver{}:
          S.false_yes({W.kind(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)
        case B.Void{}:
          S.false_yes({W.kind(B.Tile{B.Void{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Tray{} : K.K}, h)

# What an unloader draws from is a plastanium conveyor, if it is no smelter.
def drawn_kind(b: B.Block, c: B.Block, +set: Maybe<&2, M.Item>, +item: M.Item, +no: {W.is_oven(b) == False{} : Bool}, +h: M.Yes(C.drawn_by(c, b, set, item))) -> M.Yes(B.stack_block(b)):
  match b c:
    case B.Smelter{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Smelter{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Smelter{})), Equal.sym(Bool, True{}, False{}, no))
    case B.Node{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Node{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Node{})), h)
    case B.Conveyor{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Conveyor{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Conveyor{})), h)
    case B.Titanium{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Titanium{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Titanium{})), h)
    case B.Armored{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Armored{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Armored{})), h)
    case B.Plastanium{} B.Smelter{}:
      {==}
    case B.Plastanium{} B.Node{}:
      {==}
    case B.Plastanium{} B.Conveyor{}:
      {==}
    case B.Plastanium{} B.Titanium{}:
      {==}
    case B.Plastanium{} B.Armored{}:
      {==}
    case B.Plastanium{} B.Plastanium{}:
      {==}
    case B.Plastanium{} B.Junction{}:
      {==}
    case B.Plastanium{} B.Bridge{}:
      {==}
    case B.Plastanium{} B.Phase{}:
      {==}
    case B.Plastanium{} B.Sorter{}:
      {==}
    case B.Plastanium{} B.Inverted{}:
      {==}
    case B.Plastanium{} B.Router{}:
      {==}
    case B.Plastanium{} B.Distributor{}:
      {==}
    case B.Plastanium{} B.Overflow{}:
      {==}
    case B.Plastanium{} B.Underflow{}:
      {==}
    case B.Plastanium{} B.Unloader{}:
      {==}
    case B.Plastanium{} B.Driver{}:
      {==}
    case B.Plastanium{} B.Void{}:
      {==}
    case B.Junction{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Junction{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Junction{})), h)
    case B.Bridge{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Bridge{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Bridge{})), h)
    case B.Phase{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Phase{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Phase{})), h)
    case B.Sorter{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Sorter{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Sorter{})), h)
    case B.Inverted{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Inverted{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Inverted{})), h)
    case B.Router{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Router{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Router{})), h)
    case B.Distributor{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Distributor{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Distributor{})), h)
    case B.Overflow{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Overflow{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Overflow{})), h)
    case B.Underflow{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Underflow{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Underflow{})), h)
    case B.Unloader{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Unloader{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Unloader{})), h)
    case B.Driver{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Driver{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Driver{})), h)
    case B.Void{} B.Smelter{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Node{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Conveyor{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Titanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Armored{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Plastanium{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Junction{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Bridge{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Phase{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Sorter{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Inverted{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Router{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Distributor{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Overflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Underflow{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Unloader{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Driver{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)
    case B.Void{} B.Void{}:
      S.false_yes(M.Yes(B.stack_block(B.Void{})), h)

def drawn_tray(b: B.Block, q: B.Tile, +item: M.Item, +no: {W.is_oven(b) == False{} : Bool}, +h: M.Yes(C.draws(b, q, item))) -> M.Yes(B.stack_block(b)):
  match q:
    case B.Tile{c, x, y, r, i, to, ls}:
      drawn_kind(b, c, i, item, no, h)

# ---- The step ----

# A plastanium conveyor and the block at its side o: the stack goes over.
def stack_met(+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +o: Game.Rot, +pu: M.Yes(I.poised(B.block_of(u), e, m)), +sb: M.Yes(B.stack_block(B.block_of(t))), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +po: M.Yes(I.poised(B.block_of(t), d, n)), +z0: {0n == m : Nat},
    x: S.Met(G.js_of(p), G.js_of(q), E.foot(v), G.tn(G.turn_of(E.frame(v)), o))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  (+j, (+b, (+mj, (+mb, (+a, a2))))) = x
  +y = {a2 : {K.side(E.foot(v), b, K.back(G.tn(G.turn_of(E.frame(v)), o))) == K.By{j} : K.Side}}
  +rs = {tray_rests(t, d, n, G.tn(G.turn_of(E.frame(v)), d), sb, po) : Rests(E.dir(v, t, d), d, n)}
  R.and_on(i, E.foot(v), E.view(v), E.at(v, t, d, n), K.At{j, E.dir(v, t, d), n}, E.at(v, u, e, m), E.to_tile(v, fa, i, k, t, s, p, h, d, n, po, j, mj),
    R.and_on(i, E.foot(v), E.view(v), K.At{j, E.dir(v, t, d), n}, K.At{b, E.dir(v, u, e), m}, E.at(v, u, e, m),
      (%z0 : E.carry(v, i, K.At{j, E.dir(v, t, d), n}, K.At{b, E.dir(v, u, e), _})
        (%rests_n(E.dir(v, t, d), d, n, rs) : E.carry(v, i, K.At{j, E.dir(v, t, d), _}, K.At{b, E.dir(v, u, e), 0n})
          (%Equal.sym(Game.Rot, E.dir(v, t, d), Game.East{}, rests_d(E.dir(v, t, d), d, n, rs)) : E.carry(v, i, K.At{j, _, 0n}, K.At{b, E.dir(v, u, e), 0n})
            R.slide(i, E.foot(v), E.view(v), j, b, E.dir(v, u, e), G.tn(G.turn_of(E.frame(v)), o), a, y, (%tray_kind(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), W.item_of(i), sb, c) : R.Is(E.view(v), j, _)
              R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), j, E.are_of(v, fa, k, t, s, p, h), mj)))))),
      E.of_tile(v, fa, i, l, u, z, q, hq, e, m, pu, b, mb)))

def body_zero(+l: Nat, +e: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.body(l), C.Stop{l, e, m}))) -> {0n == m : Nat}:
  C.nat_true(0n, m, M.right(P.same_rot(Game.East{}, e), Nat.is_eq(0n, m), M.right(Nat.is_eq(l, l), P.same_rot(Game.East{}, e) && Nat.is_eq(0n, m), a)))

# An unloader holds what it draws in one way only.
def drawn_zero(b: B.Block, q: B.Tile, +l: Nat, +o: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +item: M.Item, +h: M.Yes(C.draws(b, q, item)), +a: M.Yes(C.same_stop(C.arrive(B.block_of(q), l, o, n), C.Stop{l, e, m}))) -> {0n == m : Nat}:
  match q:
    case B.Tile{c, x, y, r, i, to, ls}:
      match c:
        case B.Smelter{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Node{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Conveyor{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Titanium{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Armored{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Plastanium{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Junction{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Bridge{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Phase{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Sorter{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Inverted{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Router{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Distributor{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Overflow{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Underflow{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Unloader{}:
          body_zero(l, e, m, a)
        case B.Driver{}:
          S.false_yes({0n == m : Nat}, h)
        case B.Void{}:
          S.false_yes({0n == m : Nat}, h)

# Through its side o.
def by_side(+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +belt: Bool, +mm: Maybe<&2, Game.Rot>, +em: {B.touching(t, u) == mm : Maybe<&2, Game.Rot>}, +po: M.Yes(I.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))),
    +x: M.Yes(C.by_side(mm, t, u, E.site(v), W.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  match mm:
    case None{}:
      S.false_yes(E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), x)
    case Some{+o}:
      +it = {W.item_of(i) : M.Item}
      +aa = {C.same_stop(C.arrive(B.block_of(u), l, o, n), C.Stop{l, e, m}) : Bool}
      +ss = {C.shallow(C.Stop{l, e, m}) : Bool}
      +gg = {C.gives(t, E.site(v), k, d, o, it) : Bool}
      +tt = {C.takes(u, E.site(v), o, B.is_belt(B.block_of(t)), it) : Bool}
      +dd = {C.draws(B.block_of(t), u, it) : Bool}
      +xa = {M.left(aa && ss, (gg && tt) || dd, x) : M.Yes(aa && ss)}
      +ya = {M.left(aa, ss, xa) : M.Yes(aa)}
      +ys = {M.right(aa, ss, xa) : M.Yes(Nat.is_le(m, 2n))}
      +pu = {E.lands(B.block_of(u), l, o, n, l, e, m, ya, ys) : M.Yes(I.poised(B.block_of(u), e, m))}
      C.or_do(gg && tt, dd, E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), M.right(aa && ss, (gg && tt) || dd, x),
        +y => E.side_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, o, po, pu, I.gives_ok(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, d, n, o, E.s_no(v, k, t, s, p, h), c, po, M.left(gg, tt, y)),
          U.takes_ok(u, l, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), i, o, n, B.is_belt(B.block_of(t)), l, l, e, m, E.s_no(v, l, u, z, q, hq), E.s_nv(v, l, u, z, q, hq), cu, ys, ya, M.right(gg, tt, y)),
          E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em)),
        +y => stack_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, o, pu, drawn_tray(B.block_of(t), u, it, E.s_no(v, k, t, s, p, h), y), c, po, drawn_zero(B.block_of(t), u, l, o, n, e, m, it, y, ya), E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, o, em)))

def stop_dir(+a: C.Stop, +j: Nat, +e: Game.Rot, +m: Nat, +h: M.Yes(C.same_stop(a, C.Stop{j, e, m}))) -> {a == C.Stop{j, e, m} : C.Stop}:
  C.stop_true(a, C.Stop{j, e, m}, h)

# A stack.
def by_stack(+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +pu: M.Yes(I.poised(B.block_of(u), e, m)),
    +x: M.Yes(C.by_stack(t, E.site(v), l, C.Stop{l, e, m}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  +sb = {B.stack_block(B.block_of(t)) : Bool}
  +pl = {B.is_place(C.ahead_of(E.site(v), t), l) : Bool}
  +sa = {C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, e, m}) : Bool}
  +y = {M.left(sb && pl, sa, x) : M.Yes(sb && pl)}
  stack_met(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, B.rot_of(t), pu, M.left(sb, pl, y), c, po, body_zero(l, e, m, M.right(sb && pl, sa, x)),
    E.meet_of(v, fa, k, t, s, p, h, l, u, z, q, hq, B.rot_of(t), side_some(B.touching(t, u), B.rot_of(t), C.stack_touch(C.ahead_of(E.site(v), t), t, u, E.site(v), l, E.s_at(v, l, u, z, q, hq), C.near_side(E.site(v), t, B.rot_of(t)), M.right(sb, pl, y)))))

# ---- A link ----

# The tile that stands for block l: that of the bridge itself, or of the inlet it serves.
def goal_no(+v: E.Env, +l: Nat) -> Nat:
  W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(List.get(&2, B.Tile, E.site(v), l), Nat.is_lt(l, E.own(v))))

def goal_own(+v: E.Env, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q)) -> {goal_no(v, l) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}:
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.site(v), l), Some{u}, E.s_at(v, l, u, z, q, hq)) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(_, Nat.is_lt(l, E.own(v)))) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}
  %Equal.sym(Bool, Nat.is_lt(l, E.own(v)), True{}, E.s_lt(v, l, u, z, q, hq)) : {W.no_of(G.cells_of(E.frame(v)), E.left(v), E.low(v), W.spot_of(Some{u}, _)) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}
  T.spot_num(u, E.frame(v), E.left(v), E.low(v))

# Block t links to block c, whose tile is that of the bridge u: the item goes from t to u.
def linked(m: Maybe<&2, B.Way>, +v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +c: Nat, +e: Game.Rot, +r: Nat,
    +po: M.Yes(I.poised(B.block_of(t), d, n)), +em: {B.link_way(E.site(v), t) == m : Maybe<&2, B.Way>}, +x: M.Yes(C.by_link(m, C.Stop{c, e, r})), +su: M.Yes(C.is_span(B.block_of(u))), +go: {goal_no(v, c) == T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}) ->
    E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}):
  match m:
    case None{}:
      S.false_yes(E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), Game.East{}, 0n}), x)
    case Some{B.Way{+k0, +dd}}:
      +w0 = {B.Way{k0, dd} : B.Way}
      +to = {T.num_of(u, E.frame(v), E.left(v), E.low(v)) : Nat}
      +fr = {T.num_of(t, E.frame(v), E.left(v), E.low(v)) : Nat}
      +kc = {C.nat_true(k0, c, M.left(Nat.is_eq(k0, c), P.same_rot(Game.East{}, e) && Nat.is_eq(0n, r), x)) : {k0 == c : Nat}}
      +st = {C.link_owner(t, E.site(v), C.Stop{c, e, r}, (%Equal.sym(Maybe<&2, B.Way>, B.link_way(E.site(v), t), Some{w0}, em) : M.Yes(C.by_link(_, C.Stop{c, e, r}))
        x)) : M.Yes(C.is_span(B.block_of(t)))}
      +rs = {span_rests(t, d, n, G.tn(G.turn_of(E.frame(v)), d), st, po) : Rests(E.dir(v, t, d), d, n)}
      +kt = {(%Equal.sym(K.K, E.kind(v, t, k), W.link_kind(B.link_way(E.site(v), t), E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)), span_link(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), st)) : {_ == K.Link{to, G.tn(G.turn_of(E.frame(v)), dd)} : K.K}
        (%Equal.sym(Maybe<&2, B.Way>, B.link_way(E.site(v), t), Some{w0}, em) : {W.link_kind(_, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v)) == K.Link{to, G.tn(G.turn_of(E.frame(v)), dd)} : K.K}
          (%go : {K.Link{goal_no(v, k0), G.tn(G.turn_of(E.frame(v)), dd)} == K.Link{_, G.tn(G.turn_of(E.frame(v)), dd)} : K.K}
            (%kc : {K.Link{goal_no(v, k0), G.tn(G.turn_of(E.frame(v)), dd)} == K.Link{goal_no(v, _), G.tn(G.turn_of(E.frame(v)), dd)} : K.K}
              {==})))) : {E.kind(v, t, k) == K.Link{to, G.tn(G.turn_of(E.frame(v)), dd)} : K.K}}
      (%rests_n(E.dir(v, t, d), d, n, rs) : E.carry(v, i, K.At{fr, E.dir(v, t, d), _}, K.At{to, Game.East{}, 0n})
        (%Equal.sym(Game.Rot, E.dir(v, t, d), Game.East{}, rests_d(E.dir(v, t, d), d, n, rs)) : E.carry(v, i, K.At{fr, _, 0n}, K.At{to, Game.East{}, 0n})
          R.jump(i, E.foot(v), E.view(v), fr, to, G.tn(G.turn_of(E.frame(v)), dd), E.kind(v, u, l), (%kt : R.Is(E.view(v), fr, _)
            R.are_at(G.js_of(p), E.view(v), E.kind(v, t, k), fr, E.are_of(v, fa, k, t, s, p, h), E.num_js(v, fa, k, t, s, p, h))),
            R.are_at(G.js_of(q), E.view(v), E.kind(v, u, l), to, E.are_of(v, fa, l, u, z, q, hq), E.num_js(v, fa, l, u, z, q, hq)), spans(u, l, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), su))))

# To an own bridge.
def by_link(+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +pu: M.Yes(I.poised(B.block_of(u), e, m)), +su: M.Yes(C.is_span(B.block_of(u))),
    +x: M.Yes(C.by_link(B.link_way(E.site(v), t), C.Stop{l, e, m}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  +rs = {span_rests(u, e, m, G.tn(G.turn_of(E.frame(v)), e), su, pu) : Rests(E.dir(v, u, e), e, m)}
  (%rests_n(E.dir(v, u, e), e, m, rs) : E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), E.dir(v, u, e), _})
    (%Equal.sym(Game.Rot, E.dir(v, u, e), Game.East{}, rests_d(E.dir(v, u, e), e, m, rs)) : E.carry(v, i, E.at(v, t, d, n), K.At{T.num_of(u, E.frame(v), E.left(v), E.low(v)), _, 0n})
      linked(B.link_way(E.site(v), t), v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, l, e, m, po, {==}, x, su, goal_own(v, l, u, z, q, hq))))

# ---- Any step between own blocks ----

def body_zero2(+j: Nat, +l: Nat, +e: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.body(j), C.Stop{l, e, m}))) -> {0n == m : Nat}:
  C.nat_true(0n, m, M.right(P.same_rot(Game.East{}, e), Nat.is_eq(0n, m), M.right(Nat.is_eq(j, l), P.same_rot(Game.East{}, e) && Nat.is_eq(0n, m), a)))

def body_poised(b: B.Block, +j: Nat, +v: Nat, +e: Game.Rot, +m: Nat, +a: M.Yes(C.same_stop(C.body(j), C.Stop{v, e, m}))) -> M.Yes(I.poised(b, e, m)):
  match b:
    case B.Smelter{}:
      E.lands_body(j, v, e, m, a)
    case B.Node{}:
      E.lands_body(j, v, e, m, a)
    case B.Conveyor{}:
      E.lands_body(j, v, e, m, a)
    case B.Titanium{}:
      E.lands_body(j, v, e, m, a)
    case B.Armored{}:
      E.lands_body(j, v, e, m, a)
    case B.Plastanium{}:
      E.lands_body(j, v, e, m, a)
    case B.Junction{}:
      (%body_zero2(j, v, e, m, a) : M.Yes(K.zero(_))
        {==})
    case B.Bridge{}:
      E.lands_body(j, v, e, m, a)
    case B.Phase{}:
      E.lands_body(j, v, e, m, a)
    case B.Sorter{}:
      (%body_zero2(j, v, e, m, a) : M.Yes(Nat.is_lt(_, 3n))
        {==})
    case B.Inverted{}:
      (%body_zero2(j, v, e, m, a) : M.Yes(Nat.is_lt(_, 3n))
        {==})
    case B.Router{}:
      E.lands_body(j, v, e, m, a)
    case B.Distributor{}:
      E.lands_body(j, v, e, m, a)
    case B.Overflow{}:
      (%body_zero2(j, v, e, m, a) : M.Yes(Nat.is_lt(_, 3n))
        {==})
    case B.Underflow{}:
      (%body_zero2(j, v, e, m, a) : M.Yes(Nat.is_lt(_, 3n))
        {==})
    case B.Unloader{}:
      E.lands_body(j, v, e, m, a)
    case B.Driver{}:
      E.lands_body(j, v, e, m, a)
    case B.Void{}:
      E.lands_body(j, v, e, m, a)

def link_poised(m: Maybe<&2, B.Way>, +b: B.Block, +l: Nat, +e: Game.Rot, +r: Nat, +x: M.Yes(C.by_link(m, C.Stop{l, e, r}))) -> M.Yes(I.poised(b, e, r)):
  match m:
    case None{}:
      S.false_yes(M.Yes(I.poised(b, e, r)), x)
    case Some{B.Way{+k, d}}:
      body_poised(b, k, l, e, r, x)

def side_poised(m: Maybe<&2, Game.Rot>, +t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +e: Game.Rot, +r: Nat, +x: M.Yes(C.by_side(m, t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, e, r}))) -> M.Yes(I.poised(B.block_of(u), e, r)):
  match m:
    case None{}:
      S.false_yes(M.Yes(I.poised(B.block_of(u), e, r)), x)
    case Some{+o}:
      +aa = {C.same_stop(C.arrive(B.block_of(u), l, o, n), C.Stop{l, e, r}) : Bool}
      +ss = {C.shallow(C.Stop{l, e, r}) : Bool}
      +xa = {M.left(aa && ss, (C.gives(t, ts, k, d, o, it) && C.takes(u, ts, o, B.is_belt(B.block_of(t)), it)) || C.draws(B.block_of(t), u, it), x) : M.Yes(aa && ss)}
      E.lands(B.block_of(u), l, o, n, l, e, r, M.left(aa, ss, xa), M.right(aa, ss, xa))

# A step ends in the block as the block holds an item.
def hop_poised(+t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +it: M.Item, +k: Nat, +d: Game.Rot, +n: Nat, +l: Nat, +e: Game.Rot, +r: Nat, +x: M.Yes(C.hopped(t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, e, r}))) -> M.Yes(I.poised(B.block_of(u), e, r)):
  +a = {C.by_side(B.touching(t, u), t, u, ts, it, C.Stop{k, d, n}, l, C.Stop{l, e, r}) : Bool}
  +b = {C.by_link(B.link_way(ts, t), C.Stop{l, e, r}) : Bool}
  +c = {C.by_stack(t, ts, l, C.Stop{l, e, r}) : Bool}
  C.or_do(a, b || c, M.Yes(I.poised(B.block_of(u), e, r)), x, +y => side_poised(B.touching(t, u), t, u, ts, it, k, d, n, l, e, r, y),
    +y => C.or_do(b, c, M.Yes(I.poised(B.block_of(u), e, r)), y, +w => link_poised(B.link_way(ts, t), B.block_of(u), l, e, r, w),
      +w => body_poised(B.block_of(u), l, l, e, r, M.right(B.stack_block(B.block_of(t)) && B.is_place(C.ahead_of(ts, t), l), C.same_stop(C.Stop{l, Game.East{}, 0n}, C.Stop{l, e, r}), w))))

def aim_span(m: Maybe<&2, B.Way>, +t: B.Tile, +u: B.Tile, +ts: +List<B.Tile>, +l: Nat, +e: Game.Rot, +r: Nat, +eu: C.At(ts, l, u), +em: {B.link_way(ts, t) == m : Maybe<&2, B.Way>}, +x: M.Yes(C.by_link(m, C.Stop{l, e, r}))) -> M.Yes(C.is_span(B.block_of(u))):
  match m:
    case None{}:
      S.false_yes(M.Yes(C.is_span(B.block_of(u))), x)
    case Some{B.Way{+k, +d}}:
      (%eu : M.Yes(C.span_at(_))
        (%C.nat_true(k, l, M.left(Nat.is_eq(k, l), P.same_rot(Game.East{}, e) && Nat.is_eq(0n, r), x)) : M.Yes(C.span_at(List.get(&2, B.Tile, ts, _)))
          C.link_target(ts, t, k, d, em)))

def hop_own(+v: E.Env, +fa: E.Facts(v), +i: K.Item, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p), +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +hq: E.Seated(v, l, u, z, q), +d: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +po: M.Yes(I.poised(B.block_of(t), d, n)), +c: M.Yes(C.can(B.block_of(t), t, E.site(v), k, W.item_of(i))), +cu: M.Yes(C.can(B.block_of(u), u, E.site(v), l, W.item_of(i))),
    +x: M.Yes(C.hopped(t, u, E.site(v), W.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}))) -> E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)):
  +ts = {E.site(v) : +List<B.Tile>}
  +pu = {hop_poised(t, u, ts, W.item_of(i), k, d, n, l, e, m, x) : M.Yes(I.poised(B.block_of(u), e, m))}
  +a = {C.by_side(B.touching(t, u), t, u, ts, W.item_of(i), C.Stop{k, d, n}, l, C.Stop{l, e, m}) : Bool}
  +b = {C.by_link(B.link_way(ts, t), C.Stop{l, e, m}) : Bool}
  +w = {C.by_stack(t, ts, l, C.Stop{l, e, m}) : Bool}
  C.or_do(a, b || w, E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), x,
    +y => by_side(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, True{}, B.touching(t, u), {==}, po, c, cu, y),
    +y => C.or_do(b, w, E.carry(v, i, E.at(v, t, d, n), E.at(v, u, e, m)), y,
      +g => by_link(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, po, pu, aim_span(B.link_way(ts, t), t, u, ts, l, e, m, E.s_at(v, l, u, z, q, hq), {==}, g), g),
      +g => by_stack(v, fa, i, k, t, s, p, h, l, u, z, q, hq, d, n, e, m, po, c, pu, g)))
