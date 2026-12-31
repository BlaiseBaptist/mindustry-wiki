import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Only the power reads the links that a node lists (GenBlocks.wire). bare takes
# them away, and for each other function f of GenBlocks.bend and GenLaw.bend that
# sees the tiles, f_bare says that it does the same with bare tiles.
# explore/recipe/paste/bare.py wrote them from the text of those files, and the
# checker checks each. The last ones are about a whole design.

def bare(t: G.Tile) -> G.Tile:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{b, x, y, rot, item, to, Nil{}}

def bares(ts: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      bare(t) <> bares(r)

def barem(t: Maybe<&2, G.Tile>) -> Maybe<&2, G.Tile>:
  match t:
    case None{}:
      None{}
    case Some{x}:
      Some{bare(x)}

def spotm(s: Maybe<&2, G.Spot>) -> Maybe<&2, G.Spot>:
  match s:
    case None{}:
      None{}
    case Some{G.Spot{k, t}}:
      Some{G.Spot{k, bare(t)}}

def get_bare(ts: +List<G.Tile>, k: Nat) -> {List.get(&2, G.Tile, bares(ts), k) == barem(List.get(&2, G.Tile, ts, k)) : Maybe<&2, G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      match k:
        case 0n:
          {==}
        case 1n+j:
          get_bare(r, j)

def tile_at_bare(ts: +List<G.Tile>, i: Maybe<&2, Nat>) -> {G.tile_at(bares(ts), i) == barem(G.tile_at(ts, i)) : Maybe<&2, G.Tile>}:
  match i:
    case None{}:
      {==}
    case Some{k}:
      get_bare(ts, k)

def length_bare(ts: +List<G.Tile>) -> {List.length(&2, G.Tile, bares(ts)) == List.length(&2, G.Tile, ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      %length_bare(r) : {1n+List.length(&2, G.Tile, bares(r)) == 1n+_ : Nat}
      {==}

# ---- The functions, one by one ----
