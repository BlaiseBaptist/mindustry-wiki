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
import ./Machine.bend as M
import ./Ports.bend as P

# What the six free tiles of a design are on the strip of LastBoard.

# ---- What a block is on the strip ----

def item_of(i: K.Item) -> M.Item:
  match i:
    case K.Coal{}:
      M.Coal{}
    case K.Sand{}:
      M.Sand{}
    case K.Sil{}:
      M.Silicon{}

# r: where it faces.
def tray_if(loads: Bool, r: Game.Rot) -> K.K:
  match loads:
    case True{}:
      K.Load{r}
    case False{}:
      K.Tray{}

# The place that stands for a block on the strip: its own, or for a bridge outside an inlet the
# place of that inlet.
def spot_of(t: Maybe<&2, B.Tile>, own: Bool) -> Game.Link:
  match t own:
    case None{} own:
      Game.Link{0n, 0n}
    case Some{B.Tile{b, x, y, r, i, to, ls}} True{}:
      Game.Link{x, y}
    case Some{B.Tile{b, x, y, r, i, None{}, ls}} False{}:
      Game.Link{0n, 0n}
    case Some{B.Tile{b, x, y, r, i, Some{l}, ls}} False{}:
      l

def no_of(cs: +List<G.Cell>, +lx: Nat, +ly: Nat, l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      G.cell_no(cs, lx, ly, x, y, 0n)

# ts: the site. n: how many of its blocks are the print's own.
def link_kind(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat) -> K.K:
  match w:
    case None{}:
      K.End{}
    case Some{B.Way{+k, d}}:
      K.Link{no_of(G.cells_of(g), lx, ly, spot_of(List.get(&2, B.Tile, ts, k), Nat.is_lt(k, n))), G.tn(G.turn_of(g), d)}

# Block k of the site, the tile t.
def kind(+t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat) -> K.K:
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      match b:
        case B.Smelter{}:
          K.Inert{}
        case B.Node{}:
          K.Inert{}
        case B.Conveyor{}:
          K.Belt{G.tn(G.turn_of(g), r)}
        case B.Titanium{}:
          K.Belt{G.tn(G.turn_of(g), r)}
        case B.Armored{}:
          K.Arm{G.tn(G.turn_of(g), r)}
        case B.Plastanium{}:
          tray_if(CL.loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), G.tn(G.turn_of(g), r))
        case B.Junction{}:
          K.Cross{}
        case B.Bridge{}:
          link_kind(B.link_way(ts, B.Tile{B.Bridge{}, x, y, r, i, to, ls}), g, lx, ly, ts, n)
        case B.Phase{}:
          link_kind(B.link_way(ts, B.Tile{B.Phase{}, x, y, r, i, to, ls}), g, lx, ly, ts, n)
        case B.Sorter{}:
          K.Sort{B.same_set(i, M.Coal{}), B.same_set(i, M.Sand{}), B.same_set(i, M.Silicon{})}
        case B.Inverted{}:
          K.Sort{Bool.not(B.same_set(i, M.Coal{})), Bool.not(B.same_set(i, M.Sand{})), Bool.not(B.same_set(i, M.Silicon{}))}
        case B.Router{}:
          K.Hub{}
        case B.Distributor{}:
          K.Hub{}
        case B.Overflow{}:
          K.Gate{}
        case B.Underflow{}:
          K.Gate{}
        case B.Unloader{}:
          K.Unl{H.lets(i, M.Coal{}), H.lets(i, M.Sand{}), H.lets(i, M.Silicon{})}
        case B.Driver{}:
          K.Inert{}
        case B.Void{}:
          K.Inert{}

def kind_at(s: Maybe<&2, B.Spot>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat) -> K.K:
  match s:
    case None{}:
      K.Inert{}
    case Some{B.Spot{k, t}}:
      kind(t, k, g, lx, ly, ts, n)

# ---- Ports ----

def port_here(+x: Nat, +y: Nat, +s: Game.Rot, +u: Nat, +v: Nat, +d: Game.Rot) -> Bool:
  P.same_rot(s, d) && (Nat.is_eq(4n+u, x) && Nat.is_eq(4n+v, y))

# Some inlet for the item stands at the site place x, y, on its side s.
def has_in(ins: +List<P.Inlet>, +i: M.Item, +x: Nat, +y: Nat, +s: Game.Rot) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{u, v, d, k, q}, r}:
      (M.same_item(k, i) && port_here(x, y, s, u, v, d)) || has_in(r, i, x, y, s)

def has_out(os: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{P.Outlet{u, v, d}, r}:
      port_here(x, y, s, u, v, d) || has_out(r, x, y, s)

def port_by(coal: Bool, sand: Bool, out: Bool) -> K.Port:
  match coal sand out:
    case True{} _ _:
      K.In{K.Coal{}}
    case False{} True{} _:
      K.In{K.Sand{}}
    case False{} False{} True{}:
      K.Way{}
    case False{} False{} False{}:
      K.Shut{}

def port(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +x: Nat, +y: Nat, +s: Game.Rot) -> K.Port:
  port_by(has_in(ins, M.Coal{}, x, y, s), has_in(ins, M.Sand{}, x, y, s), has_out(os, x, y, s))

# ---- The view ----

def view_at(+c: G.Cell, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> V.View:
  V.View{kind_at(B.find(ts, 0n, G.sx(lx, c), G.sy(ly, c)), g, lx, ly, ts, n),
    port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), Game.East{})), port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), Game.North{})),
    port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), Game.West{})), port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), Game.South{}))}

def view(cs: +List<G.Cell>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> +List<V.View>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      view_at(c, g, lx, ly, ts, n, ins, os) <> view(r, g, lx, ly, ts, n, ins, os)

# ---- Stops ----

# Blocks that pass an item on in the direction it came.
def steers(+b: B.Block) -> Bool:
  C.is_gate(b) || C.is_junction(b)

def dir_if(yes: Bool, d: Game.Rot) -> Game.Rot:
  match yes:
    case True{}:
      d
    case False{}:
      Game.East{}

def is_oven(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case o:
      False{}

def stop_if(oven: Bool, q: Nat, s: K.Stop) -> K.Stop:
  match oven:
    case True{}:
      K.Oven{q}
    case False{}:
      s

# Where a stop of the design lies on the strip.
def stop_in(m: Maybe<&2, B.Tile>, +own: Bool, +g: G.Frame, +lx: Nat, +ly: Nat, +d: Game.Rot, +n: Nat) -> K.Stop:
  match m:
    case None{}:
      K.Oven{9n}
    case Some{+t}:
      stop_if(is_oven(B.block_of(t)), no_of(G.ovens_of(g), lx, ly, spot_of(Some{t}, own)),
        K.At{no_of(G.cells_of(g), lx, ly, spot_of(Some{t}, own)), dir_if(steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n})

def stop(+g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, a: C.Stop) -> K.Stop:
  match a:
    case C.Stop{+i, +d, +n}:
      stop_in(List.get(&2, B.Tile, ts, i), Nat.is_lt(i, m), g, lx, ly, d, n)
