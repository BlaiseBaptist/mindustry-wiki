import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastBoard.bend as K
import ./LastCheck.bend as V
import ./LastPlace.bend as G
import ./LastView.bend as W
import ./Machine.bend as M
import ./Ports.bend as P

# What a block of the design gives and takes, its kind gives and takes on the strip.

# ---- Turning ----

def rot_tn(t: G.Turn, a: Game.Rot, b: Game.Rot) -> {K.rot(G.tn(t, a), G.tn(t, b)) == P.same_rot(b, a) : Bool}:
  match t a b:
    case G.Same{} Game.East{} Game.East{}:
      {==}
    case G.Same{} Game.East{} Game.North{}:
      {==}
    case G.Same{} Game.East{} Game.West{}:
      {==}
    case G.Same{} Game.East{} Game.South{}:
      {==}
    case G.Same{} Game.North{} Game.East{}:
      {==}
    case G.Same{} Game.North{} Game.North{}:
      {==}
    case G.Same{} Game.North{} Game.West{}:
      {==}
    case G.Same{} Game.North{} Game.South{}:
      {==}
    case G.Same{} Game.West{} Game.East{}:
      {==}
    case G.Same{} Game.West{} Game.North{}:
      {==}
    case G.Same{} Game.West{} Game.West{}:
      {==}
    case G.Same{} Game.West{} Game.South{}:
      {==}
    case G.Same{} Game.South{} Game.East{}:
      {==}
    case G.Same{} Game.South{} Game.North{}:
      {==}
    case G.Same{} Game.South{} Game.West{}:
      {==}
    case G.Same{} Game.South{} Game.South{}:
      {==}
    case G.Flip{} Game.East{} Game.East{}:
      {==}
    case G.Flip{} Game.East{} Game.North{}:
      {==}
    case G.Flip{} Game.East{} Game.West{}:
      {==}
    case G.Flip{} Game.East{} Game.South{}:
      {==}
    case G.Flip{} Game.North{} Game.East{}:
      {==}
    case G.Flip{} Game.North{} Game.North{}:
      {==}
    case G.Flip{} Game.North{} Game.West{}:
      {==}
    case G.Flip{} Game.North{} Game.South{}:
      {==}
    case G.Flip{} Game.West{} Game.East{}:
      {==}
    case G.Flip{} Game.West{} Game.North{}:
      {==}
    case G.Flip{} Game.West{} Game.West{}:
      {==}
    case G.Flip{} Game.West{} Game.South{}:
      {==}
    case G.Flip{} Game.South{} Game.East{}:
      {==}
    case G.Flip{} Game.South{} Game.North{}:
      {==}
    case G.Flip{} Game.South{} Game.West{}:
      {==}
    case G.Flip{} Game.South{} Game.South{}:
      {==}
    case G.Swap{} Game.East{} Game.East{}:
      {==}
    case G.Swap{} Game.East{} Game.North{}:
      {==}
    case G.Swap{} Game.East{} Game.West{}:
      {==}
    case G.Swap{} Game.East{} Game.South{}:
      {==}
    case G.Swap{} Game.North{} Game.East{}:
      {==}
    case G.Swap{} Game.North{} Game.North{}:
      {==}
    case G.Swap{} Game.North{} Game.West{}:
      {==}
    case G.Swap{} Game.North{} Game.South{}:
      {==}
    case G.Swap{} Game.West{} Game.East{}:
      {==}
    case G.Swap{} Game.West{} Game.North{}:
      {==}
    case G.Swap{} Game.West{} Game.West{}:
      {==}
    case G.Swap{} Game.West{} Game.South{}:
      {==}
    case G.Swap{} Game.South{} Game.East{}:
      {==}
    case G.Swap{} Game.South{} Game.North{}:
      {==}
    case G.Swap{} Game.South{} Game.West{}:
      {==}
    case G.Swap{} Game.South{} Game.South{}:
      {==}
    case G.Spin{} Game.East{} Game.East{}:
      {==}
    case G.Spin{} Game.East{} Game.North{}:
      {==}
    case G.Spin{} Game.East{} Game.West{}:
      {==}
    case G.Spin{} Game.East{} Game.South{}:
      {==}
    case G.Spin{} Game.North{} Game.East{}:
      {==}
    case G.Spin{} Game.North{} Game.North{}:
      {==}
    case G.Spin{} Game.North{} Game.West{}:
      {==}
    case G.Spin{} Game.North{} Game.South{}:
      {==}
    case G.Spin{} Game.West{} Game.East{}:
      {==}
    case G.Spin{} Game.West{} Game.North{}:
      {==}
    case G.Spin{} Game.West{} Game.West{}:
      {==}
    case G.Spin{} Game.West{} Game.South{}:
      {==}
    case G.Spin{} Game.South{} Game.East{}:
      {==}
    case G.Spin{} Game.South{} Game.North{}:
      {==}
    case G.Spin{} Game.South{} Game.West{}:
      {==}
    case G.Spin{} Game.South{} Game.South{}:
      {==}

def turn_tn(t: G.Turn, a: Game.Rot, b: Game.Rot) -> {K.turn(G.tn(t, a), G.tn(t, b)) == C.turns(a, b) : Bool}:
  match t a b:
    case G.Same{} Game.East{} Game.East{}:
      {==}
    case G.Same{} Game.East{} Game.North{}:
      {==}
    case G.Same{} Game.East{} Game.West{}:
      {==}
    case G.Same{} Game.East{} Game.South{}:
      {==}
    case G.Same{} Game.North{} Game.East{}:
      {==}
    case G.Same{} Game.North{} Game.North{}:
      {==}
    case G.Same{} Game.North{} Game.West{}:
      {==}
    case G.Same{} Game.North{} Game.South{}:
      {==}
    case G.Same{} Game.West{} Game.East{}:
      {==}
    case G.Same{} Game.West{} Game.North{}:
      {==}
    case G.Same{} Game.West{} Game.West{}:
      {==}
    case G.Same{} Game.West{} Game.South{}:
      {==}
    case G.Same{} Game.South{} Game.East{}:
      {==}
    case G.Same{} Game.South{} Game.North{}:
      {==}
    case G.Same{} Game.South{} Game.West{}:
      {==}
    case G.Same{} Game.South{} Game.South{}:
      {==}
    case G.Flip{} Game.East{} Game.East{}:
      {==}
    case G.Flip{} Game.East{} Game.North{}:
      {==}
    case G.Flip{} Game.East{} Game.West{}:
      {==}
    case G.Flip{} Game.East{} Game.South{}:
      {==}
    case G.Flip{} Game.North{} Game.East{}:
      {==}
    case G.Flip{} Game.North{} Game.North{}:
      {==}
    case G.Flip{} Game.North{} Game.West{}:
      {==}
    case G.Flip{} Game.North{} Game.South{}:
      {==}
    case G.Flip{} Game.West{} Game.East{}:
      {==}
    case G.Flip{} Game.West{} Game.North{}:
      {==}
    case G.Flip{} Game.West{} Game.West{}:
      {==}
    case G.Flip{} Game.West{} Game.South{}:
      {==}
    case G.Flip{} Game.South{} Game.East{}:
      {==}
    case G.Flip{} Game.South{} Game.North{}:
      {==}
    case G.Flip{} Game.South{} Game.West{}:
      {==}
    case G.Flip{} Game.South{} Game.South{}:
      {==}
    case G.Swap{} Game.East{} Game.East{}:
      {==}
    case G.Swap{} Game.East{} Game.North{}:
      {==}
    case G.Swap{} Game.East{} Game.West{}:
      {==}
    case G.Swap{} Game.East{} Game.South{}:
      {==}
    case G.Swap{} Game.North{} Game.East{}:
      {==}
    case G.Swap{} Game.North{} Game.North{}:
      {==}
    case G.Swap{} Game.North{} Game.West{}:
      {==}
    case G.Swap{} Game.North{} Game.South{}:
      {==}
    case G.Swap{} Game.West{} Game.East{}:
      {==}
    case G.Swap{} Game.West{} Game.North{}:
      {==}
    case G.Swap{} Game.West{} Game.West{}:
      {==}
    case G.Swap{} Game.West{} Game.South{}:
      {==}
    case G.Swap{} Game.South{} Game.East{}:
      {==}
    case G.Swap{} Game.South{} Game.North{}:
      {==}
    case G.Swap{} Game.South{} Game.West{}:
      {==}
    case G.Swap{} Game.South{} Game.South{}:
      {==}
    case G.Spin{} Game.East{} Game.East{}:
      {==}
    case G.Spin{} Game.East{} Game.North{}:
      {==}
    case G.Spin{} Game.East{} Game.West{}:
      {==}
    case G.Spin{} Game.East{} Game.South{}:
      {==}
    case G.Spin{} Game.North{} Game.East{}:
      {==}
    case G.Spin{} Game.North{} Game.North{}:
      {==}
    case G.Spin{} Game.North{} Game.West{}:
      {==}
    case G.Spin{} Game.North{} Game.South{}:
      {==}
    case G.Spin{} Game.West{} Game.East{}:
      {==}
    case G.Spin{} Game.West{} Game.North{}:
      {==}
    case G.Spin{} Game.West{} Game.West{}:
      {==}
    case G.Spin{} Game.West{} Game.South{}:
      {==}
    case G.Spin{} Game.South{} Game.East{}:
      {==}
    case G.Spin{} Game.South{} Game.North{}:
      {==}
    case G.Spin{} Game.South{} Game.West{}:
      {==}
    case G.Spin{} Game.South{} Game.South{}:
      {==}

def back_tn(t: G.Turn, a: Game.Rot) -> {K.back(G.tn(t, a)) == G.tn(t, B.back(a)) : Game.Rot}:
  match t a:
    case G.Same{} Game.East{}:
      {==}
    case G.Same{} Game.North{}:
      {==}
    case G.Same{} Game.West{}:
      {==}
    case G.Same{} Game.South{}:
      {==}
    case G.Flip{} Game.East{}:
      {==}
    case G.Flip{} Game.North{}:
      {==}
    case G.Flip{} Game.West{}:
      {==}
    case G.Flip{} Game.South{}:
      {==}
    case G.Swap{} Game.East{}:
      {==}
    case G.Swap{} Game.North{}:
      {==}
    case G.Swap{} Game.West{}:
      {==}
    case G.Swap{} Game.South{}:
      {==}
    case G.Spin{} Game.East{}:
      {==}
    case G.Spin{} Game.North{}:
      {==}
    case G.Spin{} Game.West{}:
      {==}
    case G.Spin{} Game.South{}:
      {==}

def tn_un(t: G.Turn, a: Game.Rot) -> {G.tn(t, G.un(t, a)) == a : Game.Rot}:
  match t a:
    case G.Same{} Game.East{}:
      {==}
    case G.Same{} Game.North{}:
      {==}
    case G.Same{} Game.West{}:
      {==}
    case G.Same{} Game.South{}:
      {==}
    case G.Flip{} Game.East{}:
      {==}
    case G.Flip{} Game.North{}:
      {==}
    case G.Flip{} Game.West{}:
      {==}
    case G.Flip{} Game.South{}:
      {==}
    case G.Swap{} Game.East{}:
      {==}
    case G.Swap{} Game.North{}:
      {==}
    case G.Swap{} Game.West{}:
      {==}
    case G.Swap{} Game.South{}:
      {==}
    case G.Spin{} Game.East{}:
      {==}
    case G.Spin{} Game.North{}:
      {==}
    case G.Spin{} Game.West{}:
      {==}
    case G.Spin{} Game.South{}:
      {==}

def un_tn(t: G.Turn, a: Game.Rot) -> {G.un(t, G.tn(t, a)) == a : Game.Rot}:
  match t a:
    case G.Same{} Game.East{}:
      {==}
    case G.Same{} Game.North{}:
      {==}
    case G.Same{} Game.West{}:
      {==}
    case G.Same{} Game.South{}:
      {==}
    case G.Flip{} Game.East{}:
      {==}
    case G.Flip{} Game.North{}:
      {==}
    case G.Flip{} Game.West{}:
      {==}
    case G.Flip{} Game.South{}:
      {==}
    case G.Swap{} Game.East{}:
      {==}
    case G.Swap{} Game.North{}:
      {==}
    case G.Swap{} Game.West{}:
      {==}
    case G.Swap{} Game.South{}:
      {==}
    case G.Spin{} Game.East{}:
      {==}
    case G.Spin{} Game.North{}:
      {==}
    case G.Spin{} Game.West{}:
      {==}
    case G.Spin{} Game.South{}:
      {==}

def rot_flip(a: Game.Rot, b: Game.Rot) -> {P.same_rot(a, b) == P.same_rot(b, a) : Bool}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def to_yes(-a: Bool, -b: Bool, e: {a == b : Bool}, h: M.Yes(b)) -> M.Yes(a):
  %Equal.sym(Bool, a, b, e) : M.Yes(_)
  h

def of_yes(-a: Bool, -b: Bool, e: {a == b : Bool}, h: M.Yes(a)) -> M.Yes(b):
  %e : M.Yes(_)
  h

# ---- Stops as a block leaves them ----

# How an item can stand in a block of this kind.
def poised(b: B.Block, d: Game.Rot, +n: Nat) -> Bool:
  match b:
    case B.Smelter{}:
      K.east(d, n)
    case B.Node{}:
      K.east(d, n)
    case B.Conveyor{}:
      K.east(d, n)
    case B.Titanium{}:
      K.east(d, n)
    case B.Armored{}:
      K.east(d, n)
    case B.Plastanium{}:
      K.east(d, n)
    case B.Junction{}:
      K.zero(n)
    case B.Bridge{}:
      K.east(d, n)
    case B.Phase{}:
      K.east(d, n)
    case B.Sorter{}:
      Nat.is_lt(n, 3n)
    case B.Inverted{}:
      Nat.is_lt(n, 3n)
    case B.Router{}:
      K.east(d, n)
    case B.Distributor{}:
      K.east(d, n)
    case B.Overflow{}:
      Nat.is_lt(n, 3n)
    case B.Underflow{}:
      Nat.is_lt(n, 3n)
    case B.Unloader{}:
      K.east(d, n)
    case B.Driver{}:
      K.east(d, n)
    case B.Void{}:
      K.east(d, n)

def east_zero(d: Game.Rot, n: Nat, h: M.Yes(K.east(d, n))) -> M.Yes(K.east(Game.East{}, n)):
  match d n:
    case Game.East{} 0n:
      {==}
    case Game.East{} 1n+m:
      h
    case Game.North{} n:
      Empty.absurd(M.Yes(K.east(Game.East{}, n)), M.clash(h))
    case Game.West{} n:
      Empty.absurd(M.Yes(K.east(Game.East{}, n)), M.clash(h))
    case Game.South{} n:
      Empty.absurd(M.Yes(K.east(Game.East{}, n)), M.clash(h))

def pick_set(i: K.Item, +s: Maybe<&2, M.Item>) -> {K.pick(i, B.same_set(s, M.Coal{}), B.same_set(s, M.Sand{}), B.same_set(s, M.Silicon{})) == B.same_set(s, W.item_of(i)) : Bool}:
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      {==}

def pick_not(i: K.Item, +s: Maybe<&2, M.Item>) -> {K.pick(i, Bool.not(B.same_set(s, M.Coal{})), Bool.not(B.same_set(s, M.Sand{})), Bool.not(B.same_set(s, M.Silicon{}))) == Bool.not(B.same_set(s, W.item_of(i))) : Bool}:
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      {==}

def pick_lets(i: K.Item, +s: Maybe<&2, M.Item>) -> {K.pick(i, H.lets(s, M.Coal{}), H.lets(s, M.Sand{}), H.lets(s, M.Silicon{})) == H.lets(s, W.item_of(i)) : Bool}:
  match i:
    case K.Coal{}:
      {==}
    case K.Sand{}:
      {==}
    case K.Sil{}:
      {==}

def ahead_tn(b: Bool, +t: G.Turn, +d: Game.Rot, +o: Game.Rot) -> {K.ahead(b, G.tn(t, d), G.tn(t, o)) == C.ahead_or(b, d, o) : Bool}:
  match b:
    case True{}:
      rot_tn(t, d, o)
    case False{}:
      turn_tn(t, d, o)

def ways_tn(+t: G.Turn, +d: Game.Rot, +o: Game.Rot) -> {(K.rot(G.tn(t, d), G.tn(t, o)) || K.turn(G.tn(t, d), G.tn(t, o))) == (P.same_rot(o, d) || C.turns(d, o)) : Bool}:
  %Equal.sym(Bool, K.rot(G.tn(t, d), G.tn(t, o)), P.same_rot(o, d), rot_tn(t, d, o)) : {(_ || K.turn(G.tn(t, d), G.tn(t, o))) == (P.same_rot(o, d) || C.turns(d, o)) : Bool}
  %Equal.sym(Bool, K.turn(G.tn(t, d), G.tn(t, o)), C.turns(d, o), turn_tn(t, d, o)) : {(P.same_rot(o, d) || _) == (P.same_rot(o, d) || C.turns(d, o)) : Bool}
  {==}

def link_gives(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +i: K.Item, +d: Game.Rot, +n: Nat, +o: Game.Rot, -b: Bool, h: M.Yes(C.no_way(w) && b), +z: M.Yes(K.east(d, n))) -> M.Yes(K.ask(K.Give{i, Game.East{}, n, o}, W.link_kind(w, g, lx, ly, ts, m))):
  match w:
    case None{}:
      east_zero(d, n, z)
    case Some{v}:
      Empty.absurd(M.Yes(K.ask(K.Give{i, Game.East{}, n, o}, W.link_kind(Some{v}, g, lx, ly, ts, m))), M.clash(h))

def tray_gives(b: Bool, +r: Game.Rot, +i: K.Item, +d: Game.Rot, +n: Nat, +o: Game.Rot, +z: M.Yes(K.east(d, n))) -> M.Yes(K.ask(K.Give{i, Game.East{}, n, o}, W.tray_if(b, r))):
  match b:
    case True{}:
      east_zero(d, n, z)
    case False{}:
      east_zero(d, n, z)

# Block k gives item i to its side o: so does its kind.
def gives_ok(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +i: K.Item, +d: Game.Rot, +n: Nat, +o: Game.Rot, +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +c: M.Yes(C.can(B.block_of(t), t, ts, k, W.item_of(i))), +z: M.Yes(poised(B.block_of(t), d, n)), +h: M.Yes(C.gives(t, ts, k, d, o, W.item_of(i)))) ->
    M.Yes(K.ask(K.Give{i, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n, G.tn(G.turn_of(g), o)}, W.kind(t, k, g, lx, ly, ts, m))):
  match t:
    case B.Tile{b, +x, +y, +r, +s, +to, +ls}:
      match b:
        case B.Smelter{}:
          Empty.absurd(M.Yes(K.ask(K.Give{i, W.dir_if(W.steers(B.Smelter{}), G.tn(G.turn_of(g), d)), n, G.tn(G.turn_of(g), o)}, W.kind(B.Tile{B.Smelter{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(Equal.sym(Bool, True{}, False{}, no)))
        case B.Node{}:
          Empty.absurd(M.Yes(K.ask(K.Give{i, W.dir_if(W.steers(B.Node{}), G.tn(G.turn_of(g), d)), n, G.tn(G.turn_of(g), o)}, W.kind(B.Tile{B.Node{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Conveyor{}:
          M.joined(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), K.east(Game.East{}, n), to_yes(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), P.same_rot(o, r), rot_tn(G.turn_of(g), r, o), h), east_zero(d, n, z))
        case B.Titanium{}:
          M.joined(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), K.east(Game.East{}, n), to_yes(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), P.same_rot(o, r), rot_tn(G.turn_of(g), r, o), h), east_zero(d, n, z))
        case B.Armored{}:
          M.joined(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), K.east(Game.East{}, n), to_yes(K.rot(G.tn(G.turn_of(g), r), G.tn(G.turn_of(g), o)), P.same_rot(o, r), rot_tn(G.turn_of(g), r, o), h), east_zero(d, n, z))
        case B.Plastanium{}:
          tray_gives(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r), i, d, n, G.tn(G.turn_of(g), o), z)
        case B.Junction{}:
          M.joined(K.rot(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), K.zero(n), to_yes(K.rot(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), P.same_rot(o, d), rot_tn(G.turn_of(g), d, o), h), z)
        case B.Bridge{}:
          link_gives(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, s, to, ls}), g, lx, ly, ts, m, i, d, n, G.tn(G.turn_of(g), o), B.bit(B.open_sides(ts, k), o), h, z)
        case B.Phase{}:
          link_gives(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, s, to, ls}), g, lx, ly, ts, m, i, d, n, G.tn(G.turn_of(g), o), B.bit(B.open_sides(ts, k), o), h, z)
        case B.Sorter{}:
          M.joined(K.ahead(K.pick(i, B.same_set(s, M.Coal{}), B.same_set(s, M.Sand{}), B.same_set(s, M.Silicon{})), G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), Nat.is_lt(n, 3n), (%Equal.sym(Bool, K.pick(i, B.same_set(s, M.Coal{}), B.same_set(s, M.Sand{}), B.same_set(s, M.Silicon{})), B.same_set(s, W.item_of(i)), pick_set(i, s)) : M.Yes(K.ahead(_, G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)))
            to_yes(K.ahead(B.same_set(s, W.item_of(i)), G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), C.ahead_or(B.same_set(s, W.item_of(i)), d, o), ahead_tn(B.same_set(s, W.item_of(i)), G.turn_of(g), d, o), h)), z)
        case B.Inverted{}:
          M.joined(K.ahead(K.pick(i, Bool.not(B.same_set(s, M.Coal{})), Bool.not(B.same_set(s, M.Sand{})), Bool.not(B.same_set(s, M.Silicon{}))), G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), Nat.is_lt(n, 3n), (%Equal.sym(Bool, K.pick(i, Bool.not(B.same_set(s, M.Coal{})), Bool.not(B.same_set(s, M.Sand{})), Bool.not(B.same_set(s, M.Silicon{}))), Bool.not(B.same_set(s, W.item_of(i))), pick_not(i, s)) : M.Yes(K.ahead(_, G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)))
            to_yes(K.ahead(Bool.not(B.same_set(s, W.item_of(i))), G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), C.ahead_or(Bool.not(B.same_set(s, W.item_of(i))), d, o), ahead_tn(Bool.not(B.same_set(s, W.item_of(i))), G.turn_of(g), d, o), h)), z)
        case B.Router{}:
          east_zero(d, n, z)
        case B.Distributor{}:
          east_zero(d, n, z)
        case B.Overflow{}:
          M.joined(K.rot(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)) || K.turn(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), Nat.is_lt(n, 3n), to_yes(K.rot(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)) || K.turn(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), P.same_rot(o, d) || C.turns(d, o), ways_tn(G.turn_of(g), d, o), h), z)
        case B.Underflow{}:
          M.joined(K.rot(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)) || K.turn(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), Nat.is_lt(n, 3n), to_yes(K.rot(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)) || K.turn(G.tn(G.turn_of(g), d), G.tn(G.turn_of(g), o)), P.same_rot(o, d) || C.turns(d, o), ways_tn(G.turn_of(g), d, o), h), z)
        case B.Unloader{}:
          east_zero(d, n, z)
        case B.Driver{}:
          Empty.absurd(M.Yes(K.ask(K.Give{i, W.dir_if(W.steers(B.Driver{}), G.tn(G.turn_of(g), d)), n, G.tn(G.turn_of(g), o)}, W.kind(B.Tile{B.Driver{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
        case B.Void{}:
          Empty.absurd(M.Yes(K.ask(K.Give{i, W.dir_if(W.steers(B.Void{}), G.tn(G.turn_of(g), d)), n, G.tn(G.turn_of(g), o)}, W.kind(B.Tile{B.Void{}, x, y, r, s, to, ls}, k, g, lx, ly, ts, m))), M.clash(h))
