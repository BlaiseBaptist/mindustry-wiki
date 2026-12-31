import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenFiles.bend as Gf
import ./GenLaw.bend as L
import ./GenPlace.bend as S
import ./Ports.bend as P

# The game adds power links when a file is pasted, and may drop some. GenFiles
# counts what stands without that. Here: whatever the links of nodes, bridges and
# drivers are in the end, no pasted file scores better than the best print. It is
# PasteBest.floor_pasted (claude/bend2-paste) for every recipe. That the best
# print itself still works with other links is not here: see GEN.md.

# A tile without its links.
def plain(t: G.Tile) -> G.Tile:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{b, x, y, rot, item, None{}, Nil{}}

def plains(ts: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      plain(t) <> plains(r)

# The same blocks at the same places with the same settings, in the same order.
def Relinked(+ts: +List<G.Tile>, +us: +List<G.Tile>) -> Data:
  {plains(ts) == plains(us) : +List<G.Tile>}

def plain_bounds(ts: +List<G.Tile>) -> {L.bounds(plains(ts)) == L.bounds(ts) : B.Bounds}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, rot, item, to, links}, Nil{}}:
      {==}
    case Con{G.Tile{+b, +x, +y, rot, item, to, links}, Con{+u, +r}}:
      %Equal.sym(B.Bounds, L.bounds(plains(u <> r)), L.bounds(u <> r), plain_bounds(u <> r)) :
        {B.widen(_, x, y, G.size(b)) == B.widen(L.bounds(u <> r), x, y, G.size(b)) : B.Bounds}
      {==}

def same_bounds(+ts: +List<G.Tile>, +us: +List<G.Tile>, same: Relinked(ts, us)) -> {L.bounds(ts) == L.bounds(us) : B.Bounds}:
  %plain_bounds(ts) : {_ == L.bounds(us) : B.Bounds}
  %plain_bounds(us) : {L.bounds(plains(ts)) == _ : B.Bounds}
  Equal.cong(+List<G.Tile>, B.Bounds, x => L.bounds(x), plains(ts), plains(us), same)

def tiles(l: G.Layout) -> +List<G.Tile>:
  match l:
    case G.Layout{w, h, ts}:
      ts

# What stands: us, with these ports.
def standing(+us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> G.Design:
  G.Design{G.Layout{0n, 0n, us}, ins, outs, grid}

def layout_area(l: G.Layout, +us: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, same: Relinked(us, tiles(l))) ->
    {X.area(standing(us, ins, outs, grid)) == X.area(G.Design{l, ins, outs, grid}) : Nat}:
  match l:
    case G.Layout{w, h, +ts}:
      Equal.cong(B.Bounds, Nat, b => F.area_of(b), L.bounds(us), L.bounds(ts), same_bounds(us, ts, same))

# l: what any file says. us: what stands after a paste, which is what GenPlace
# builds, with any links at all. If n copies of it serve q, then its file scores
# no better than p.
law floor_pasted:
  for +m: Gf.Measure
  for +q: L.Request
  for +p: F.Plan
  for floor: X.Floor(q, p)
  for +l: G.Layout
  for +us: +List<G.Tile>
  for +same: Relinked(us, tiles(S.built(l)))
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +grid: +List<Game.Link>
  for +n: Nat
  for +pos: Gf.Yes(Nat.is_lt(0n, n))
  for works: L.works(q, standing(us, ins, outs, grid), n)
  F.Beats(p, F.Plan{Gf.area(m, l), n})

def floor_pasted(m, q, p, floor, l, us, same, ins, outs, grid, n, pos, works):
  +a = {X.area(standing(us, ins, outs, grid)) : Nat}
  F.beats_trans(p, F.Plan{a, n}, F.Plan{Gf.area(m, l), n}, floor(standing(us, ins, outs, grid), n, pos, works),
    F.bigger(a, Gf.area(m, l), n,
      %Equal.sym(Nat, a, X.area(S.pasted(l, ins, outs, grid)), layout_area(S.built(l), us, ins, outs, grid, same)) : Gf.Yes(Nat.is_le(_, Gf.area(m, l)))
      Gf.no_larger(m, l, ins, outs, grid)))
