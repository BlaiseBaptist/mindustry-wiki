import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFlood.bend as X
import ./FloorFine.bend as FF
import ./FloorFlow.bend as O
import ./FloorKind.bend as KD
import ./FloorMade.bend as D
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./FloorStill.bend as F
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./PulvDry.bend as Z
import ./PulvDryFlood.bend as Y
import ./PulvDryPart.bend as C
import ./Rate.bend as Rate

# A PRINT WITH A ZONE THAT NOTHING REACHES (dry_enough). If the tiles say that
# nothing hands to a hub and to the two machines beside it, these two make
# nothing, and what a print delivers is made by its other machines.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- Lists from a place on ----

def pdrop(k: Nat, xs: +List<G.Part>) -> +List<G.Part>:
  match k xs:
    case 0n xs:
      xs
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{x, r}:
      pdrop(p, r)

def pdrop_get(k: Nat, xs: +List<G.Part>, +x: G.Part, +r: +List<G.Part>, e: {pdrop(k, xs) == x <> r : +List<G.Part>}) -> {List.get(&2, G.Part, xs, k) == Some{x} : Maybe<&2, G.Part>}:
  match k xs:
    case 0n Nil{}:
      Equal.cong(+List<G.Part>, Maybe<&2, G.Part>, z => List.get(&2, G.Part, z, 0n), Nil{}, x <> r, e)
    case 0n Con{d, q}:
      Equal.cong(+List<G.Part>, Maybe<&2, G.Part>, z => List.get(&2, G.Part, z, 0n), d <> q, x <> r, e)
    case 1n+p Nil{}:
      Equal.cong(+List<G.Part>, Maybe<&2, G.Part>, z => List.get(&2, G.Part, z, 0n), Nil{}, x <> r, e)
    case 1n+p Con{d, q}:
      pdrop_get(p, q, x, r, e)

def ptail(xs: +List<G.Part>) -> +List<G.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def pdrop_tail(k: Nat, xs: +List<G.Part>) -> {pdrop(1n+k, xs) == ptail(pdrop(k, xs)) : +List<G.Part>}:
  match k xs:
    case 0n Nil{}:
      {==}
    case 0n Con{c, r}:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{c, r}:
      pdrop_tail(p, r)

def pdrop_next(+k: Nat, +xs: +List<G.Part>, +x: G.Part, +r: +List<G.Part>, e: {pdrop(k, xs) == x <> r : +List<G.Part>}) -> {pdrop(1n+k, xs) == r : +List<G.Part>}:
  Equal.trans(+List<G.Part>, pdrop(1n+k, xs), ptail(pdrop(k, xs)), r, pdrop_tail(k, xs), Equal.cong(+List<G.Part>, +List<G.Part>, z => ptail(z), pdrop(k, xs), x <> r, e))

def tile_or(m: Maybe<&2, G.Tile>, a: G.Tile) -> G.Tile:
  match m:
    case None{}:
      a
    case Some{c}:
      c

def has_tile(m: Maybe<&2, G.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{c}:
      True{}

def some_tile(+a: G.Tile, +b: G.Tile, e: {Some{a} == Some{b} : Maybe<&2, G.Tile>}) -> {a == b : G.Tile}:
  Equal.cong(Maybe<&2, G.Tile>, G.Tile, m => tile_or(m, a), Some{a}, Some{b}, e)

# ---- What the tiles must be like ----

# The tiles of the zone.
type Trio is Data:
  Trio{h: G.Tile, p: G.Tile, q: G.Tile}

# t at i is of the zone or hands nothing to it. A machine doesn't touch the hub.
def tile_ok(+t: G.Tile, +i: Nat, +ps: +List<G.Tile>, +zo: Z.Zone, u: Trio) -> Bool:
  match u:
    case Trio{+th, +tp, +tq}:
      Bool.or(Bool.not(Z.off(zo, Some{i})), Bool.and(Bool.and(Bool.and(C.one(t, ps, Z.left_of(zo), tp), C.one(t, ps, Z.right_of(zo), tq)), C.one(t, ps, Z.hub_of(zo), th)), Bool.or(Bool.not(V.tile_fac(t)), V.misses(t, th))))

# What touches the hub: its two machines, else no machine and no plastanium conveyor.
def by_hub(fc: Bool, +t: G.Tile, +i: Nat, +zo: Z.Zone) -> Bool:
  match fc:
    case True{}:
      Bool.not(Z.off_two(zo, Some{i}))
    case False{}:
      Bool.not(G.tray_tile(Some{t}))

def side_ok(+t: G.Tile, +i: Nat, +zo: Z.Zone, +th: G.Tile) -> Bool:
  Bool.or(V.misses(th, t), by_hub(V.tile_fac(t), t, i, zo))

def hub_tile(u: Trio) -> G.Tile:
  match u:
    case Trio{h, p, q}:
      h

def tiles_ok(qs: +List<G.Tile>, +i: Nat, +ps: +List<G.Tile>, +zo: Z.Zone, +u: Trio) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(Bool.and(tile_ok(t, i, ps, zo, u), side_ok(t, i, zo, hub_tile(u))), tiles_ok(r, 1n+i, ps, zo, u))

def ok_at(qs: +List<G.Tile>, j: Nat, +i: Nat, +n: Nat, +ps: +List<G.Tile>, +zo: Z.Zone, +u: Trio, +t: G.Tile, +s: {Nat.add(j, i) == n : Nat}, e: {List.get(&2, G.Tile, qs, j) == Some{t} : Maybe<&2, G.Tile>}, +y: Yes(tiles_ok(qs, i, ps, zo, u))) ->
    Yes(Bool.and(tile_ok(t, n, ps, zo, u), side_ok(t, n, zo, hub_tile(u)))):
  match qs j:
    case Nil{} j:
      Empty.absurd(Yes(Bool.and(tile_ok(t, n, ps, zo, u), side_ok(t, n, zo, hub_tile(u)))), M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => has_tile(z), None{}, Some{t}, e)))
    case Con{+a, +r} 0n:
      +b = {Bool.and(tile_ok(a, i, ps, zo, u), side_ok(a, i, zo, hub_tile(u))) : Bool}
      %s : Yes(Bool.and(tile_ok(t, _, ps, zo, u), side_ok(t, _, zo, hub_tile(u))))
      %some_tile(a, t, e) : Yes(Bool.and(tile_ok(_, i, ps, zo, u), side_ok(_, i, zo, hub_tile(u))))
      R.and_l(b, tiles_ok(r, 1n+i, ps, zo, u), y)
    case Con{+a, +r} 1n++p:
      ok_at(r, p, 1n+i, n, ps, zo, u, t, Equal.trans(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), n, A.add_succ(p, i), s), e, R.and_r(Bool.and(tile_ok(a, i, ps, zo, u), side_ok(a, i, zo, hub_tile(u))), tiles_ok(r, 1n+i, ps, zo, u), y))

# ---- From one place to the zone ----

def three_ways(ws: +List<B.Way>, +zo: Z.Zone, +a: Yes(F.off_ways(ws, Z.left_of(zo))), +b: Yes(F.off_ways(ws, Z.right_of(zo))), +c: Yes(F.off_ways(ws, Z.hub_of(zo)))) -> Yes(Z.off_ways(ws, zo)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, d}, +r}:
      +x = {F.off(Z.left_of(zo), Some{j}) : Bool}
      +y = {F.off(Z.right_of(zo), Some{j}) : Bool}
      +w = {F.off(Z.hub_of(zo), Some{j}) : Bool}
      R.and_i(Z.off(zo, Some{j}), Z.off_ways(r, zo), R.and_i(Bool.and(x, y), w, R.and_i(x, y, R.and_l(x, F.off_ways(r, Z.left_of(zo)), a), R.and_l(y, F.off_ways(r, Z.right_of(zo)), b)), R.and_l(w, F.off_ways(r, Z.hub_of(zo)), c)),
        three_ways(r, zo, R.and_r(x, F.off_ways(r, Z.left_of(zo)), a), R.and_r(y, F.off_ways(r, Z.right_of(zo)), b), R.and_r(w, F.off_ways(r, Z.hub_of(zo)), c)))

def three_partners(ws: +List<B.Partner>, +zo: Z.Zone, +a: Yes(F.off_partners(ws, Z.left_of(zo))), +b: Yes(F.off_partners(ws, Z.right_of(zo))), +c: Yes(F.off_partners(ws, Z.hub_of(zo)))) -> Yes(Z.off_partners(ws, zo)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Partner{+j, d, us}, +r}:
      +x = {F.off(Z.left_of(zo), Some{j}) : Bool}
      +y = {F.off(Z.right_of(zo), Some{j}) : Bool}
      +w = {F.off(Z.hub_of(zo), Some{j}) : Bool}
      R.and_i(Z.off(zo, Some{j}), Z.off_partners(r, zo), R.and_i(Bool.and(x, y), w, R.and_i(x, y, R.and_l(x, F.off_partners(r, Z.left_of(zo)), a), R.and_l(y, F.off_partners(r, Z.right_of(zo)), b)), R.and_l(w, F.off_partners(r, Z.hub_of(zo)), c)),
        three_partners(r, zo, R.and_r(x, F.off_partners(r, Z.left_of(zo)), a), R.and_r(y, F.off_partners(r, Z.right_of(zo)), b), R.and_r(w, F.off_partners(r, Z.hub_of(zo)), c)))

def three_one(+j: Maybe<&2, Nat>, +zo: Z.Zone, a: Yes(F.off(Z.left_of(zo), j)), b: Yes(F.off(Z.right_of(zo), j)), c: Yes(F.off(Z.hub_of(zo), j))) -> Yes(Z.off(zo, j)):
  R.and_i(Z.off_two(zo, j), Z.off_hub(zo, j), R.and_i(F.off(Z.left_of(zo), j), F.off(Z.right_of(zo), j), a, b), c)

def three_four(f: B.Four, +zo: Z.Zone, +a: Yes(F.off_four(f, Z.left_of(zo))), +b: Yes(F.off_four(f, Z.right_of(zo))), +c: Yes(F.off_four(f, Z.hub_of(zo)))) -> Yes(Z.off_four(f, zo)):
  match f:
    case B.Four{+e, +n, +w, +s}:
      +l1 = {Bool.and(F.off(Z.left_of(zo), e), F.off(Z.left_of(zo), n)) : Bool}
      +l2 = {Bool.and(F.off(Z.left_of(zo), w), F.off(Z.left_of(zo), s)) : Bool}
      +l3 = {R.and_l(l1, l2, a) : Yes(l1)}
      +l4 = {R.and_r(l1, l2, a) : Yes(l2)}
      +le = {R.and_l(F.off(Z.left_of(zo), e), F.off(Z.left_of(zo), n), l3) : Yes(F.off(Z.left_of(zo), e))}
      +ln = {R.and_r(F.off(Z.left_of(zo), e), F.off(Z.left_of(zo), n), l3) : Yes(F.off(Z.left_of(zo), n))}
      +lw = {R.and_l(F.off(Z.left_of(zo), w), F.off(Z.left_of(zo), s), l4) : Yes(F.off(Z.left_of(zo), w))}
      +ls = {R.and_r(F.off(Z.left_of(zo), w), F.off(Z.left_of(zo), s), l4) : Yes(F.off(Z.left_of(zo), s))}
      +m1 = {Bool.and(F.off(Z.right_of(zo), e), F.off(Z.right_of(zo), n)) : Bool}
      +m2 = {Bool.and(F.off(Z.right_of(zo), w), F.off(Z.right_of(zo), s)) : Bool}
      +m3 = {R.and_l(m1, m2, b) : Yes(m1)}
      +m4 = {R.and_r(m1, m2, b) : Yes(m2)}
      +me = {R.and_l(F.off(Z.right_of(zo), e), F.off(Z.right_of(zo), n), m3) : Yes(F.off(Z.right_of(zo), e))}
      +mn = {R.and_r(F.off(Z.right_of(zo), e), F.off(Z.right_of(zo), n), m3) : Yes(F.off(Z.right_of(zo), n))}
      +mw = {R.and_l(F.off(Z.right_of(zo), w), F.off(Z.right_of(zo), s), m4) : Yes(F.off(Z.right_of(zo), w))}
      +ms = {R.and_r(F.off(Z.right_of(zo), w), F.off(Z.right_of(zo), s), m4) : Yes(F.off(Z.right_of(zo), s))}
      +o1 = {Bool.and(F.off(Z.hub_of(zo), e), F.off(Z.hub_of(zo), n)) : Bool}
      +o2 = {Bool.and(F.off(Z.hub_of(zo), w), F.off(Z.hub_of(zo), s)) : Bool}
      +o3 = {R.and_l(o1, o2, c) : Yes(o1)}
      +o4 = {R.and_r(o1, o2, c) : Yes(o2)}
      +oe = {R.and_l(F.off(Z.hub_of(zo), e), F.off(Z.hub_of(zo), n), o3) : Yes(F.off(Z.hub_of(zo), e))}
      +on = {R.and_r(F.off(Z.hub_of(zo), e), F.off(Z.hub_of(zo), n), o3) : Yes(F.off(Z.hub_of(zo), n))}
      +ow = {R.and_l(F.off(Z.hub_of(zo), w), F.off(Z.hub_of(zo), s), o4) : Yes(F.off(Z.hub_of(zo), w))}
      +os = {R.and_r(F.off(Z.hub_of(zo), w), F.off(Z.hub_of(zo), s), o4) : Yes(F.off(Z.hub_of(zo), s))}
      R.and_i(Bool.and(Z.off(zo, e), Z.off(zo, n)), Bool.and(Z.off(zo, w), Z.off(zo, s)),
        R.and_i(Z.off(zo, e), Z.off(zo, n), three_one(e, zo, le, me, oe), three_one(n, zo, ln, mn, on)),
        R.and_i(Z.off(zo, w), Z.off(zo, s), three_one(w, zo, lw, mw, ow), three_one(s, zo, ls, ms, os)))

def three_link(to: Maybe<&2, B.Way>, +ws: +List<B.Way>, +zo: Z.Zone, +a: Yes(F.off_link(to, ws, Z.left_of(zo))), +b: Yes(F.off_link(to, ws, Z.right_of(zo))), +c: Yes(F.off_link(to, ws, Z.hub_of(zo)))) -> Yes(Z.off_link(to, ws, zo)):
  match to:
    case None{}:
      three_ways(ws, zo, a, b, c)
    case Some{B.Way{+j, d}}:
      three_one(Some{j}, zo, a, b, c)

def hub_ways(ws: +List<B.Way>, +zo: Z.Zone, +y: Yes(F.off_ways(ws, Z.hub_of(zo)))) -> Yes(Z.off_hubs(ws, zo)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, d}, +r}:
      +w = {F.off(Z.hub_of(zo), Some{j}) : Bool}
      R.and_i(w, Z.off_hubs(r, zo), R.and_l(w, F.off_ways(r, Z.hub_of(zo)), y), hub_ways(r, zo, R.and_r(w, F.off_ways(r, Z.hub_of(zo)), y)))

# A machine's ways miss the hub.
def oven_near(p: G.Part, +k: Nat) -> Bool:
  match p:
    case G.Oven{powered, late, gain, full, near}:
      F.off_ways(near, k)
    case o:
      True{}

def three_part(p: G.Part, +zo: Z.Zone, +a: Yes(F.avoids(p, Z.left_of(zo))), +b: Yes(F.avoids(p, Z.right_of(zo))), +c: Yes(F.avoids(p, Z.hub_of(zo))), +n: Yes(oven_near(p, Z.hub_of(zo)))) -> Yes(Z.avoids(p, zo)):
  match p:
    case G.Track{+sp, +ar, +ro, +fr, +al}:
      three_one(fr, zo, a, b, c)
    case G.Oven{+pw, +lt, +gn, +fu, +nr}:
      hub_ways(nr, zo, n)
    case G.Hub{+nr}:
      three_ways(nr, zo, a, b, c)
    case G.Cross{+nr}:
      three_four(nr, zo, a, b, c)
    case G.Gate{+kd, +it, +nr}:
      three_four(nr, zo, a, b, c)
    case G.Span{+ph, +pw, +to, +op, +nr}:
      three_link(to, nr, zo, a, b, c)
    case G.Stack{+dk, +fr, +nr}:
      +l1 = {R.and_l(F.off(Z.left_of(zo), fr), F.off_ways(nr, Z.left_of(zo)), a) : Yes(F.off(Z.left_of(zo), fr))}
      +l2 = {R.and_r(F.off(Z.left_of(zo), fr), F.off_ways(nr, Z.left_of(zo)), a) : Yes(F.off_ways(nr, Z.left_of(zo)))}
      +m1 = {R.and_l(F.off(Z.right_of(zo), fr), F.off_ways(nr, Z.right_of(zo)), b) : Yes(F.off(Z.right_of(zo), fr))}
      +m2 = {R.and_r(F.off(Z.right_of(zo), fr), F.off_ways(nr, Z.right_of(zo)), b) : Yes(F.off_ways(nr, Z.right_of(zo)))}
      +o1 = {R.and_l(F.off(Z.hub_of(zo), fr), F.off_ways(nr, Z.hub_of(zo)), c) : Yes(F.off(Z.hub_of(zo), fr))}
      +o2 = {R.and_r(F.off(Z.hub_of(zo), fr), F.off_ways(nr, Z.hub_of(zo)), c) : Yes(F.off_ways(nr, Z.hub_of(zo)))}
      R.and_i(Z.off(zo, fr), Z.off_ways(nr, zo), three_one(fr, zo, l1, m1, o1), three_ways(nr, zo, l2, m2, o2))
    case G.Lifter{+it, +ks, +gr, +un, +fu}:
      {==}
    case G.Sink{+gl}:
      {==}
    case G.Fixed{}:
      {==}

# ---- The parts of the site ----

def oven_oven(tm: M.Timing, +mk: G.Maker, +on: Bool, +ws: +List<B.Way>, +k: Nat, y: Yes(F.off_ways(ws, k))) -> Yes(oven_near(G.oven(tm, mk, on, ws), k)):
  match tm:
    case M.Float{}:
      y
    case M.Nominal{}:
      y

def oven_lift(tm: M.Timing, +it: Maybe<&2, Nat>, +r: G.Recipe, +k: Nat) -> Yes(oven_near(G.lifter_part(tm, it, r), k)):
  match tm:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def oven_part(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +k: Nat, y: Yes(V.is_fac(b)) -> Yes(F.off_ways(ws, k))) -> Yes(oven_near(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws), k)):
  match b:
    case G.Factory{+mk}:
      oven_oven(tm, mk, on, ws, k, y({==}))
    case G.Unloader{}:
      oven_lift(tm, it, r, k)
    case G.Junction{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def oven_full(tray: Bool, +p: G.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>, +k: Nat, y: Yes(oven_near(p, k))) -> Yes(oven_near(G.stacked(tray, p, dock, front, ws), k)):
  match tray:
    case True{}:
      {==}
    case False{}:
      y

def is_stack_go(p: G.Part) -> Bool:
  Z.is_stack(Some{p})

def no_stack_oven(tm: M.Timing, +mk: G.Maker, +on: Bool, +ws: +List<B.Way>) -> Yes(Bool.not(is_stack_go(G.oven(tm, mk, on, ws)))):
  match tm:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def no_stack_lift(tm: M.Timing, +it: Maybe<&2, Nat>, +r: G.Recipe) -> Yes(Bool.not(is_stack_go(G.lifter_part(tm, it, r)))):
  match tm:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def no_stack(b: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) -> Yes(Bool.not(is_stack_go(G.part_of(b, rot, it, t, r, tm, ps, i, on, ws)))):
  match b:
    case G.Factory{+mk}:
      no_stack_oven(tm, mk, on, ws)
    case G.Unloader{}:
      no_stack_lift(tm, it, r)
    case G.Junction{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def flat_full(any: Bool, tray: Bool, +p: G.Part, +dock: B.Dock, +front: Maybe<&2, Nat>, +ws: +List<B.Way>, n: Yes(Bool.not(tray)), y: Yes(Bool.not(is_stack_go(p)))) -> Yes(Bool.not(is_stack_go(G.stacked(Bool.and(any, tray), p, dock, front, ws)))):
  match any tray:
    case True{} True{}:
      Empty.absurd(Yes(False{}), M.clash(n))
    case True{} False{}:
      y
    case False{} tray:
      y

# What a place needs: the tile t at i.
def full_dry(+any: Bool, +t: G.Tile, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +zo: Z.Zone, +th: G.Tile, +tp: G.Tile, +tq: G.Tile,
  +eh: {List.get(&2, G.Tile, ps, Z.hub_of(zo)) == Some{th} : Maybe<&2, G.Tile>}, +ep: {List.get(&2, G.Tile, ps, Z.left_of(zo)) == Some{tp} : Maybe<&2, G.Tile>}, +eq: {List.get(&2, G.Tile, ps, Z.right_of(zo)) == Some{tq} : Maybe<&2, G.Tile>},
  +y: Yes(tile_ok(t, i, ps, zo, Trio{th, tp, tq}))) -> Yes(Z.at(Some{i}, Some{C.full(any, t, r, tm, ps, on, os, i)}, zo)):
  +f = {C.full(any, t, r, tm, ps, on, os, i) : G.Part}
  +n = {Bool.not(Z.off(zo, Some{i})) : Bool}
  +cp = {C.one(t, ps, Z.left_of(zo), tp) : Bool}
  +cq = {C.one(t, ps, Z.right_of(zo), tq) : Bool}
  +ch = {C.one(t, ps, Z.hub_of(zo), th) : Bool}
  +nf = {Bool.not(V.tile_fac(t)) : Bool}
  +cm = {Bool.or(nf, V.misses(t, th)) : Bool}
  +ws = {C.ways_of(t, ps, os, i) : +List<B.Way>}
  T.either(n, Bool.and(Bool.and(Bool.and(cp, cq), ch), cm), Yes(Bool.or(n, Z.avoids(f, zo))), y, a => T.or_l(n, Z.avoids(f, zo), a),
    +a => T.or_r(n, Z.avoids(f, zo), three_part(f, zo,
      C.part_one(any, t, r, tm, ps, on, os, i, Z.left_of(zo), tp, ep, R.and_l(cp, cq, R.and_l(Bool.and(cp, cq), ch, R.and_l(Bool.and(Bool.and(cp, cq), ch), cm, a)))),
      C.part_one(any, t, r, tm, ps, on, os, i, Z.right_of(zo), tq, eq, R.and_r(cp, cq, R.and_l(Bool.and(cp, cq), ch, R.and_l(Bool.and(Bool.and(cp, cq), ch), cm, a)))),
      C.part_one(any, t, r, tm, ps, on, os, i, Z.hub_of(zo), th, eh, R.and_r(Bool.and(cp, cq), ch, R.and_l(Bool.and(Bool.and(cp, cq), ch), cm, a))),
      oven_full(Bool.and(any, G.tray_tile(Some{t})), C.plain(t, r, tm, ps, on, os, i), B.dock_at(B.docks_of(G.docks(ps, os)), Some{i}), B.pick4(B.four(ws), G.rot_get(Some{t})), ws, Z.hub_of(zo),
        oven_part(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws, Z.hub_of(zo),
          z => C.ways_off(t, th, os, i, ps, Z.hub_of(zo), eh, T.or_no(nf, V.misses(t, th), R.and_r(Bool.and(Bool.and(cp, cq), ch), cm, a), T.twice_not(V.tile_fac(t), z))))))))

def at_none(+zo: Z.Zone, +i: Nat) -> Yes(Z.at(Some{i}, None{}, zo)):
  T.or_r(Bool.not(Z.off(zo, Some{i})), True{}, {==})

def tiles_at(m: Maybe<&2, G.Tile>, +any: Bool, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +zo: Z.Zone, +th: G.Tile, +tp: G.Tile, +tq: G.Tile,
  +eh: {List.get(&2, G.Tile, ps, Z.hub_of(zo)) == Some{th} : Maybe<&2, G.Tile>}, +ep: {List.get(&2, G.Tile, ps, Z.left_of(zo)) == Some{tp} : Maybe<&2, G.Tile>}, +eq: {List.get(&2, G.Tile, ps, Z.right_of(zo)) == Some{tq} : Maybe<&2, G.Tile>},
  +e: {List.get(&2, G.Tile, ps, i) == m : Maybe<&2, G.Tile>}, +y: Yes(tiles_ok(ps, 0n, ps, zo, Trio{th, tp, tq}))) -> Yes(Z.at(Some{i}, C.full_at(m, any, r, tm, ps, on, os, i), zo)):
  match m:
    case None{}:
      at_none(zo, i)
    case Some{+t}:
      full_dry(any, t, r, tm, ps, on, os, i, zo, th, tp, tq, eh, ep, eq,
        R.and_l(tile_ok(t, i, ps, zo, Trio{th, tp, tq}), side_ok(t, i, zo, th), ok_at(ps, i, 0n, i, ps, zo, Trio{th, tp, tq}, t, A.add_zero(i), e, y)))

def lone_dry(xs: +List<G.Part>, +i: Nat, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +zo: Z.Zone, +th: G.Tile, +tp: G.Tile, +tq: G.Tile,
  +eh: {List.get(&2, G.Tile, ps, Z.hub_of(zo)) == Some{th} : Maybe<&2, G.Tile>}, +ep: {List.get(&2, G.Tile, ps, Z.left_of(zo)) == Some{tp} : Maybe<&2, G.Tile>}, +eq: {List.get(&2, G.Tile, ps, Z.right_of(zo)) == Some{tq} : Maybe<&2, G.Tile>},
  +e: {pdrop(i, V.plant_parts(r, ps, tm, on, os)) == xs : +List<G.Part>}, +y: Yes(tiles_ok(ps, 0n, ps, zo, Trio{th, tp, tq}))) -> Yes(Z.lone_from(xs, i, zo)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      +al = {V.plant_parts(r, ps, tm, on, os) : +List<G.Part>}
      R.and_i(Z.at(Some{i}, Some{x}, zo), Z.lone_from(rest, 1n+i, zo),
        (%pdrop_get(i, al, x, rest, e) : Yes(Z.at(Some{i}, _, zo));
          (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, al, i), C.full_at(List.get(&2, G.Tile, ps, i), G.has_tray(ps), r, tm, ps, on, os, i), C.part_get(r, ps, tm, on, os, i)) : Yes(Z.at(Some{i}, _, zo));
            tiles_at(List.get(&2, G.Tile, ps, i), G.has_tray(ps), r, tm, ps, on, os, i, zo, th, tp, tq, eh, ep, eq, {==}, y))),
        lone_dry(rest, 1n+i, r, tm, ps, on, os, zo, th, tp, tq, eh, ep, eq, pdrop_next(i, al, x, rest, e), y))

# ---- The blocks beside the hub ----

def cons_if(yes: Bool, i: Nat, r: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      i <> r
    case False{}:
      r

# The places of the blocks that touch the hub and aren't machines.
def beside(qs: +List<G.Tile>, +i: Nat, +th: G.Tile) -> +List<Nat>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      cons_if(Bool.and(Bool.not(V.tile_fac(t)), B.is_side(G.touching(th, t))), i, beside(r, 1n+i, th))

def clean_if(yes: Bool, +nf: Bool, +i: Nat, +bs: +List<Nat>, +cs: +List<G.Cell>, a: Yes(nf) -> Yes(KD.clean(cs, i)), n: Yes(yes) -> Yes(nf), +y: Yes(Z.all_clean(bs, cs))) -> Yes(Z.all_clean(cons_if(yes, i, bs), cs)):
  match yes:
    case True{}:
      R.and_i(KD.clean(cs, i), Z.all_clean(bs, cs), a(n({==})), y)
    case False{}:
      y

def beside_clean(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +th: G.Tile, +e: {V.tdrop(i, ps) == qs : +List<G.Tile>}) -> Yes(Z.all_clean(beside(qs, i, th), G.cells(ps, 0n, r, ps, os, us))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      +nf = {Bool.not(V.tile_fac(t)) : Bool}
      +sd = {B.is_side(G.touching(th, t)) : Bool}
      clean_if(Bool.and(nf, sd), nf, i, beside(rest, 1n+i, th), cs,
        z => V.cells_bare(ps, i, 0n, r, ps, os, us, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, i), Some{t}, V.tdrop_get(i, ps, t, rest, e)) : Yes(Bool.not(V.some_fac(_))); z)),
        z => R.and_l(nf, sd, z), beside_clean(rest, 1n+i, r, ps, os, us, th, V.tdrop_next(i, ps, t, rest, e)))

def flat_go(yes: Bool, +i: Nat, +bs: +List<Nat>, +xs: +List<G.Part>, a: Yes(yes) -> Yes(Bool.not(Z.is_stack(List.get(&2, G.Part, xs, i)))), +y: Yes(Z.flat(bs, xs))) -> Yes(Z.flat(cons_if(yes, i, bs), xs)):
  match yes:
    case True{}:
      R.and_i(Bool.not(Z.is_stack(List.get(&2, G.Part, xs, i))), Z.flat(bs, xs), a({==}), y)
    case False{}:
      y

def flat_if(+nf: Bool, +sd: Bool, +i: Nat, +bs: +List<Nat>, +xs: +List<G.Part>, a: Yes(Bool.and(nf, sd)) -> Yes(Bool.not(Z.is_stack(List.get(&2, G.Part, xs, i)))), +y: Yes(Z.flat(bs, xs))) -> Yes(Z.flat(cons_if(Bool.and(nf, sd), i, bs), xs)):
  flat_go(Bool.and(nf, sd), i, bs, xs, a, y)

def tray_no(fc: Bool, +t: G.Tile, +i: Nat, +zo: Z.Zone, +sd: Bool, y: Yes(Bool.or(Bool.not(sd), by_hub(fc, t, i, zo))), z: Yes(Bool.and(Bool.not(fc), sd))) -> Yes(Bool.not(G.tray_tile(Some{t}))):
  match fc sd:
    case False{} True{}:
      y
    case False{} False{}:
      Empty.absurd(Yes(Bool.not(G.tray_tile(Some{t}))), M.clash(z))
    case True{} sd:
      Empty.absurd(Yes(Bool.not(G.tray_tile(Some{t}))), M.clash(z))

def beside_flat(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +tm: M.Timing, +ps: +List<G.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +zo: Z.Zone, +u: Trio, +e: {V.tdrop(i, ps) == qs : +List<G.Tile>}, +y: Yes(tiles_ok(ps, 0n, ps, zo, u))) -> Yes(Z.flat(beside(qs, i, hub_tile(u)), V.plant_parts(r, ps, tm, on, os))):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +xs = {V.plant_parts(r, ps, tm, on, os) : +List<G.Part>}
      +th = {hub_tile(u) : G.Tile}
      +g = {V.tdrop_get(i, ps, t, rest, e) : {List.get(&2, G.Tile, ps, i) == Some{t} : Maybe<&2, G.Tile>}}
      +ws = {C.ways_of(t, ps, os, i) : +List<B.Way>}
      flat_if(Bool.not(V.tile_fac(t)), B.is_side(G.touching(th, t)), i, beside(rest, 1n+i, th), xs,
        z => (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, xs, i), C.full_at(List.get(&2, G.Tile, ps, i), G.has_tray(ps), r, tm, ps, on, os, i), C.part_get(r, ps, tm, on, os, i)) : Yes(Bool.not(Z.is_stack(_)));
          (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, i), Some{t}, g) : Yes(Bool.not(Z.is_stack(C.full_at(_, G.has_tray(ps), r, tm, ps, on, os, i))));
            flat_full(G.has_tray(ps), G.tray_tile(Some{t}), C.plain(t, r, tm, ps, on, os, i), B.dock_at(B.docks_of(G.docks(ps, os)), Some{i}), B.pick4(B.four(ws), G.rot_get(Some{t})), ws,
              tray_no(V.tile_fac(t), t, i, zo, B.is_side(G.touching(th, t)), R.and_r(tile_ok(t, i, ps, zo, u), side_ok(t, i, zo, th), ok_at(ps, i, 0n, i, ps, zo, u, t, A.add_zero(i), g, y)), z),
              no_stack(G.block_of(t), G.rot_of(t), G.set_of(t), t, r, tm, ps, i, B.bool_at(on, i), ws)))),
        beside_flat(rest, 1n+i, r, tm, ps, on, os, zo, u, V.tdrop_next(i, ps, t, rest, e), y))

# ---- The hub's own ways lead to poor places ----

def listed_more(yes: Bool, +i: Nat, +bs: +List<Nat>, +j: Nat, y: Yes(Z.listed(bs, j))) -> Yes(Z.listed(cons_if(yes, i, bs), j)):
  match yes:
    case True{}:
      T.or_r(Nat.is_eq(j, i), Z.listed(bs, j), y)
    case False{}:
      y

def listed_here(yes: Bool, +i: Nat, +bs: +List<Nat>, y: Yes(yes)) -> Yes(Z.listed(cons_if(yes, i, bs), i)):
  match yes:
    case True{}:
      T.or_l(Nat.is_eq(i, i), Z.listed(bs, i), A.is_eq_refl(i))
    case False{}:
      Empty.absurd(Yes(Z.listed(bs, i)), M.clash(y))

# A tile at place j+i that touches the hub, no machine, is listed.
def beside_has(qs: +List<G.Tile>, j: Nat, +i: Nat, +n: Nat, +th: G.Tile, +t: G.Tile, +s: {Nat.add(j, i) == n : Nat}, e: {List.get(&2, G.Tile, qs, j) == Some{t} : Maybe<&2, G.Tile>}, +a: Yes(Bool.and(Bool.not(V.tile_fac(t)), B.is_side(G.touching(th, t))))) -> Yes(Z.listed(beside(qs, i, th), n)):
  match qs j:
    case Nil{} j:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => has_tile(z), None{}, Some{t}, e)))
    case Con{+b, +r} 0n:
      %s : Yes(Z.listed(beside(b <> r, i, th), _))
      listed_here(Bool.and(Bool.not(V.tile_fac(b)), B.is_side(G.touching(th, b))), i, beside(r, 1n+i, th),
        (%Equal.sym(G.Tile, b, t, some_tile(b, t, e)) : Yes(Bool.and(Bool.not(V.tile_fac(_)), B.is_side(G.touching(th, _)))); a))
    case Con{+b, +r} 1n++p:
      listed_more(Bool.and(Bool.not(V.tile_fac(b)), B.is_side(G.touching(th, b))), i, beside(r, 1n+i, th), n,
        beside_has(r, p, 1n+i, n, th, t, Equal.trans(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), n, A.add_succ(p, i), s), e, a))

def poor_go(fc: Bool, +sd: Bool, +t: G.Tile, +i: Nat, +zo: Z.Zone, y: Yes(Bool.or(Bool.not(sd), by_hub(fc, t, i, zo))), l: Yes(Bool.and(Bool.not(fc), sd)) -> Yes(Z.listed(Z.beside_of(zo), i)), z: Yes(sd)) -> Yes(Z.poor(zo, i)):
  match fc sd:
    case True{} True{}:
      T.or_l(Bool.not(Z.off_two(zo, Some{i})), Z.listed(Z.beside_of(zo), i), y)
    case False{} True{}:
      T.or_r(Bool.not(Z.off_two(zo, Some{i})), Z.listed(Z.beside_of(zo), i), l({==}))
    case fc False{}:
      Empty.absurd(Yes(Z.poor(zo, i)), M.clash(z))

def poor_way(side: Maybe<&2, Game.Rot>, +j: Nat, +rest: +List<B.Way>, +zo: Z.Zone, a: Yes(B.is_side(side)) -> Yes(Z.poor(zo, j)), +y: Yes(C.poor_ways(rest, zo))) -> Yes(C.poor_ways(B.way_if(side, j, rest), zo)):
  match side:
    case None{}:
      y
    case Some{+d}:
      R.and_i(Z.poor(zo, j), C.poor_ways(rest, zo), a({==}), y)

def poor_near(qs: +List<G.Tile>, +i: Nat, +ps: +List<G.Tile>, +zo: Z.Zone, +u: Trio, +b: {beside(ps, 0n, hub_tile(u)) == Z.beside_of(zo) : +List<Nat>}, +e: {V.tdrop(i, ps) == qs : +List<G.Tile>}, +y: Yes(tiles_ok(ps, 0n, ps, zo, u))) -> Yes(C.poor_ways(G.near(qs, i, hub_tile(u)), zo)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +th = {hub_tile(u) : G.Tile}
      +g = {V.tdrop_get(i, ps, t, rest, e) : {List.get(&2, G.Tile, ps, i) == Some{t} : Maybe<&2, G.Tile>}}
      poor_way(G.touching(th, t), i, G.near(rest, 1n+i, th), zo,
        z => poor_go(V.tile_fac(t), B.is_side(G.touching(th, t)), t, i, zo, R.and_r(tile_ok(t, i, ps, zo, u), side_ok(t, i, zo, th), ok_at(ps, i, 0n, i, ps, zo, u, t, A.add_zero(i), g, y)),
          a => (%b : Yes(Z.listed(_, i)); beside_has(ps, i, 0n, i, th, t, A.add_zero(i), g, a)), z),
        poor_near(rest, 1n+i, ps, zo, u, b, V.tdrop_next(i, ps, t, rest, e), y))

def poor_ranks(xs: +List<B.Partner>, +all: +List<B.Partner>, +zo: Z.Zone, +y: Yes(Z.poor_partners(xs, zo))) -> Yes(Z.poor_partners(B.ranks.go(xs, all), zo)):
  match xs:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, dir, used}, +r}:
      R.and_i(Z.poor(zo, to), Z.poor_partners(B.ranks.go(r, all), zo), R.and_l(Z.poor(zo, to), Z.poor_partners(r, zo), y), poor_ranks(r, all, zo, R.and_r(Z.poor(zo, to), Z.poor_partners(r, zo), y)))

def poor_list(ws: +List<B.Way>, +used: +List<Nat>, +zo: Z.Zone, +y: Yes(C.poor_ways(ws, zo))) -> Yes(Z.poor_partners(B.partners(ws, used), zo)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, dir}, +r}:
      R.and_i(Z.poor(zo, to), Z.poor_partners(B.partners(r, P.tail0(used)), zo), R.and_l(Z.poor(zo, to), C.poor_ways(r, zo), y), poor_list(r, P.tail0(used), zo, R.and_r(Z.poor(zo, to), C.poor_ways(r, zo), y)))

# ---- The cells at the start ----

def zero_zeros(n: Nat) -> Yes(Z.zero(G.zeros0(n))):
  match n:
    case 0n:
      {==}
    case 1n+p:
      zero_zeros(p)

def flips_blank(rot: Game.Rot, +zo: Z.Zone) -> Yes(Z.blank(G.flips_of(rot), zo)):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_blank(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +used: +List<Nat>, +zo: Z.Zone, y: Yes(Bool.not(V.is_fac(b))), +w: Yes(C.poor_ways(ws, zo))) -> Yes(Z.blank(G.fresh(b, rot, r, ws, used), zo)):
  match b:
    case G.Factory{+mk}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case G.Unloader{}:
      poor_ranks(B.partners(ws, used), B.partners(ws, used), zo, poor_list(ws, used, zo, w))
    case G.Bridge{}:
      R.and_i(Z.zero(G.zeros0(G.kinds_of(r))), True{}, zero_zeros(G.kinds_of(r)), {==})
    case G.Phase{}:
      R.and_i(Z.zero(G.zeros0(G.kinds_of(r))), True{}, zero_zeros(G.kinds_of(r)), {==})
    case G.Sorter{}:
      flips_blank(rot, zo)
    case G.Inverted{}:
      flips_blank(rot, zo)
    case G.Overflow{}:
      flips_blank(rot, zo)
    case G.Underflow{}:
      flips_blank(rot, zo)
    case G.Junction{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def fresh_idle(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +used: +List<Nat>, +g: Nat, +h: Yes(V.fac_proper(b, g, G.kinds_of(r))), y: Yes(V.is_fac(b))) -> Yes(Z.idle(G.fresh(b, rot, r, ws, used), g)):
  match b:
    case G.Factory{+mk}:
      +n = {G.zeros0(G.kinds_of(r)) : +List<Nat>}
      R.and_i(Z.zero(n), Bool.and(Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(mk), g))), Bool.not(G.affords(n, G.needs_of(mk)))), Z.unmoved(mk, 0)), zero_zeros(G.kinds_of(r)),
        R.and_r(Nat.is_eq(G.makes_of(mk), g), F.waits(G.Craft{mk, n, 0, 0n}, g), h))
    case G.Unloader{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Unloader{}, rot, r, ws, used), g)), M.clash(y))
    case G.Bridge{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Bridge{}, rot, r, ws, used), g)), M.clash(y))
    case G.Phase{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Phase{}, rot, r, ws, used), g)), M.clash(y))
    case G.Sorter{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Sorter{}, rot, r, ws, used), g)), M.clash(y))
    case G.Inverted{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Inverted{}, rot, r, ws, used), g)), M.clash(y))
    case G.Overflow{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Overflow{}, rot, r, ws, used), g)), M.clash(y))
    case G.Underflow{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Underflow{}, rot, r, ws, used), g)), M.clash(y))
    case G.Junction{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Junction{}, rot, r, ws, used), g)), M.clash(y))
    case G.Conveyor{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Conveyor{}, rot, r, ws, used), g)), M.clash(y))
    case G.Titanium{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Titanium{}, rot, r, ws, used), g)), M.clash(y))
    case G.Armored{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Armored{}, rot, r, ws, used), g)), M.clash(y))
    case G.Router{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Router{}, rot, r, ws, used), g)), M.clash(y))
    case G.Distributor{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Distributor{}, rot, r, ws, used), g)), M.clash(y))
    case G.Node{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Node{}, rot, r, ws, used), g)), M.clash(y))
    case G.Large{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Large{}, rot, r, ws, used), g)), M.clash(y))
    case G.Plastanium{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Plastanium{}, rot, r, ws, used), g)), M.clash(y))
    case G.Driver{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Driver{}, rot, r, ws, used), g)), M.clash(y))
    case G.Void{}:
      Empty.absurd(Yes(Z.idle(G.fresh(G.Void{}, rot, r, ws, used), g)), M.clash(y))

def fresh_at(m: Maybe<&2, G.Tile>, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +i: Nat) -> Maybe<&2, G.Cell>:
  match m:
    case None{}:
      None{}
    case Some{+t}:
      Some{G.fresh(G.block_of(t), G.rot_of(t), r, C.ways_of(t, ps, os, i), B.row_at(us, i))}

def cells_get(qs: +List<G.Tile>, j: Nat, +i: Nat, +n: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +s: {Nat.add(j, i) == n : Nat}) -> {List.get(&2, G.Cell, G.cells(qs, i, r, ps, os, us), j) == fresh_at(List.get(&2, G.Tile, qs, j), r, ps, os, us, n) : Maybe<&2, G.Cell>}:
  match qs j:
    case Nil{} j:
      {==}
    case Con{+t, +rest} 0n:
      %s : {List.get(&2, G.Cell, G.cells(t <> rest, i, r, ps, os, us), 0n) == fresh_at(Some{t}, r, ps, os, us, _) : Maybe<&2, G.Cell>}
      {==}
    case Con{+t, +rest} 1n++p:
      cells_get(rest, p, 1n+i, n, r, ps, os, us, Equal.trans(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), n, A.add_succ(p, i), s))

def proper_at(qs: +List<G.Tile>, j: Nat, +g: Nat, +n: Nat, +t: G.Tile, e: {List.get(&2, G.Tile, qs, j) == Some{t} : Maybe<&2, G.Tile>}, +y: Yes(V.all_proper(qs, g, n))) -> Yes(V.fac_proper(G.block_of(t), g, n)):
  match qs j:
    case Nil{} j:
      Empty.absurd(Yes(V.fac_proper(G.block_of(t), g, n)), M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => has_tile(z), None{}, Some{t}, e)))
    case Con{+a, +r} 0n:
      %some_tile(a, t, e) : Yes(V.fac_proper(G.block_of(_), g, n))
      R.and_l(V.fac_proper(G.block_of(a), g, n), V.all_proper(r, g, n), y)
    case Con{+a, +r} 1n+p:
      proper_at(r, p, g, n, t, e, R.and_r(V.fac_proper(G.block_of(a), g, n), V.all_proper(r, g, n), y))

def idle_start(+r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +g: Nat, +k: Nat, +t: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{t} : Maybe<&2, G.Tile>}, +f: Yes(V.tile_fac(t)), +h: Yes(V.all_proper(ps, g, G.kinds_of(r)))) -> Yes(Z.idle_at(List.get(&2, G.Cell, G.cells(ps, 0n, r, ps, os, us), k), g)):
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells(ps, 0n, r, ps, os, us), k), fresh_at(List.get(&2, G.Tile, ps, k), r, ps, os, us, k), cells_get(ps, k, 0n, k, r, ps, os, us, A.add_zero(k))) : Yes(Z.idle_at(_, g))
  %Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{t}, e) : Yes(Z.idle_at(fresh_at(_, r, ps, os, us, k), g))
  fresh_idle(G.block_of(t), G.rot_of(t), r, C.ways_of(t, ps, os, k), B.row_at(us, k), g, proper_at(ps, k, g, G.kinds_of(r), t, e, h), f)

def blank_start(+r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +zo: Z.Zone, +u: Trio, +e: {List.get(&2, G.Tile, ps, Z.hub_of(zo)) == Some{hub_tile(u)} : Maybe<&2, G.Tile>}, +f: Yes(Bool.not(V.tile_fac(hub_tile(u)))),
  +b: {beside(ps, 0n, hub_tile(u)) == Z.beside_of(zo) : +List<Nat>}, +y: Yes(tiles_ok(ps, 0n, ps, zo, u))) -> Yes(Z.blank_at(List.get(&2, G.Cell, G.cells(ps, 0n, r, ps, os, us), Z.hub_of(zo)), zo)):
  +k = {Z.hub_of(zo) : Nat}
  +t = {hub_tile(u) : G.Tile}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells(ps, 0n, r, ps, os, us), k), fresh_at(List.get(&2, G.Tile, ps, k), r, ps, os, us, k), cells_get(ps, k, 0n, k, r, ps, os, us, A.add_zero(k))) : Yes(Z.blank_at(_, zo))
  %Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{t}, e) : Yes(Z.blank_at(fresh_at(_, r, ps, os, us, k), zo))
  fresh_blank(G.block_of(t), G.rot_of(t), r, C.ways_of(t, ps, os, k), B.row_at(us, k), zo, f, C.poor_permute(B.row_at(os, k), G.near(ps, 0n, t), zo, poor_near(ps, 0n, ps, zo, u, b, {==}, y)))

# ---- Each cell is fine ----

# An unloader's partners outside the zone.
def lift_ways(b: G.Block, +i: Nat, +zo: Z.Zone, +ws: +List<B.Way>) -> Bool:
  match b:
    case G.Unloader{}:
      Bool.or(Bool.not(Z.off_hub(zo, Some{i})), Z.off_ways(ws, zo))
    case o:
      True{}

def zone_partners(ws: +List<B.Way>, +used: +List<Nat>, +zo: Z.Zone, +y: Yes(Z.off_ways(ws, zo))) -> Yes(Z.off_partners(B.partners(ws, used), zo)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, dir}, +r}:
      R.and_i(Z.off(zo, Some{to}), Z.off_partners(B.partners(r, P.tail0(used)), zo), R.and_l(Z.off(zo, Some{to}), Z.off_ways(r, zo), y), zone_partners(r, P.tail0(used), zo, R.and_r(Z.off(zo, Some{to}), Z.off_ways(r, zo), y)))

def zone_ranks(xs: +List<B.Partner>, +all: +List<B.Partner>, +zo: Z.Zone, +y: Yes(Z.off_partners(xs, zo))) -> Yes(Z.off_partners(B.ranks.go(xs, all), zo)):
  match xs:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, dir, used}, +r}:
      R.and_i(Z.off(zo, Some{to}), Z.off_partners(B.ranks.go(r, all), zo), R.and_l(Z.off(zo, Some{to}), Z.off_partners(r, zo), y), zone_ranks(r, all, zo, R.and_r(Z.off(zo, Some{to}), Z.off_partners(r, zo), y)))

def flips_fit(rot: Game.Rot, +i: Nat, +zo: Z.Zone, +g: Nat) -> Yes(Z.fine(Some{i}, G.flips_of(rot), zo, g)):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_fit(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +used: +List<Nat>, +i: Nat, +zo: Z.Zone, +g: Nat, +n: Nat, +h: Yes(V.fac_proper(b, g, n)), +y: Yes(lift_ways(b, i, zo, ws))) -> Yes(Z.fine(Some{i}, G.fresh(b, rot, r, ws, used), zo, g)):
  match b:
    case G.Factory{+mk}:
      R.and_l(Nat.is_eq(G.makes_of(mk), g), F.waits(G.Craft{mk, G.zeros0(n), 0, 0n}, g), h)
    case G.Unloader{}:
      +nh = {Bool.not(Z.off_hub(zo, Some{i})) : Bool}
      +ps = {B.partners(ws, used) : +List<B.Partner>}
      T.either(nh, Z.off_ways(ws, zo), Yes(Bool.or(nh, Z.off_partners(B.ranks(ps), zo))), y, a => T.or_l(nh, Z.off_partners(B.ranks(ps), zo), a),
        a => T.or_r(nh, Z.off_partners(B.ranks(ps), zo), zone_ranks(ps, ps, zo, zone_partners(ws, used, zo, a))))
    case G.Sorter{}:
      flips_fit(rot, i, zo, g)
    case G.Inverted{}:
      flips_fit(rot, i, zo, g)
    case G.Overflow{}:
      flips_fit(rot, i, zo, g)
    case G.Underflow{}:
      flips_fit(rot, i, zo, g)
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def unl_misses(b: G.Block, +m: Bool, +x: Bool, +w: Bool, y: Yes(Bool.or(Bool.or(Bool.not(L.is_port(b)), m), Bool.or(Bool.and(C.is_belt(b), x), Bool.and(C.is_span(b), w)))), z: {b == G.Unloader{} : G.Block}) -> Yes(m):
  F.only_off(m, (%z : Yes(Bool.or(Bool.or(Bool.not(L.is_port(_)), m), Bool.or(Bool.and(C.is_belt(_), x), Bool.and(C.is_span(_), w)))); y))

# The three machines' and hub's places are none of the unloader's partners.
def lift_off(+t: G.Tile, +i: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +k: Nat, +tk: G.Tile, +e: {List.get(&2, G.Tile, ps, k) == Some{tk} : Maybe<&2, G.Tile>}, +o: Yes(C.one(t, ps, k, tk)), +z: {G.block_of(t) == G.Unloader{} : G.Block}) -> Yes(F.off_ways(C.ways_of(t, ps, os, i), k)):
  C.ways_off(t, tk, os, i, ps, k, e, unl_misses(G.block_of(t), V.misses(t, tk), Bool.not(C.rot_is(G.touching(t, tk), G.rot_of(t))), C.some_way(G.link_way(ps, t)),
    R.and_r(V.way_ok(G.link_way(ps, t), k), Bool.or(V.off_tile(t, tk), Bool.or(C.points_off(t, tk), C.linked(t, ps))), o), z))

# No unloader stands where a machine is.
def unl_fac(b: G.Block, e: {b == G.Unloader{} : G.Block}, y: Yes(V.is_fac(b))) -> Empty:
  M.clash((%e : Yes(V.is_fac(_)); y))

def not_there(+i: Nat, +k: Nat, +ps: +List<G.Tile>, +t: G.Tile, +tk: G.Tile, +et: {List.get(&2, G.Tile, ps, i) == Some{t} : Maybe<&2, G.Tile>}, +ek: {List.get(&2, G.Tile, ps, k) == Some{tk} : Maybe<&2, G.Tile>}, +fk: Yes(V.tile_fac(tk)), +z: {G.block_of(t) == G.Unloader{} : G.Block}) -> Yes(Bool.not(Nat.is_eq(i, k))):
  T.not_i(Nat.is_eq(i, k), y => unl_fac(G.block_of(t), z,
    (%Equal.sym(G.Tile, t, tk, some_tile(t, tk, Equal.trans(Maybe<&2, G.Tile>, Some{t}, List.get(&2, G.Tile, ps, i), Some{tk}, Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, i), Some{t}, et),
      (%Equal.sym(Nat, i, k, A.eq_of_is_eq(i, k, y)) : {List.get(&2, G.Tile, ps, _) == Some{tk} : Maybe<&2, G.Tile>}; ek)))) : Yes(V.tile_fac(_)); fk)))

def hub_only(a: Bool, b: Bool, +h: Bool, y: Yes(Bool.not(Bool.and(Bool.and(Bool.not(a), Bool.not(b)), h))), na: Yes(Bool.not(a)), nb: Yes(Bool.not(b))) -> Yes(Bool.not(h)):
  match a b:
    case False{} False{}:
      y
    case True{} b:
      Empty.absurd(Yes(Bool.not(h)), M.clash(na))
    case False{} True{}:
      Empty.absurd(Yes(Bool.not(h)), M.clash(nb))

def lift_go(b: G.Block, +t: G.Tile, +i: Nat, +ps: +List<G.Tile>, +os: +List<B.Row>, +zo: Z.Zone, +th: G.Tile, +tp: G.Tile, +tq: G.Tile,
  +eh: {List.get(&2, G.Tile, ps, Z.hub_of(zo)) == Some{th} : Maybe<&2, G.Tile>}, +ep: {List.get(&2, G.Tile, ps, Z.left_of(zo)) == Some{tp} : Maybe<&2, G.Tile>}, +eq: {List.get(&2, G.Tile, ps, Z.right_of(zo)) == Some{tq} : Maybe<&2, G.Tile>},
  +fp: Yes(V.tile_fac(tp)), +fq: Yes(V.tile_fac(tq)), +et: {List.get(&2, G.Tile, ps, i) == Some{t} : Maybe<&2, G.Tile>},
  +y: Yes(tile_ok(t, i, ps, zo, Trio{th, tp, tq})), z: {G.block_of(t) == b : G.Block}) -> Yes(lift_ways(b, i, zo, C.ways_of(t, ps, os, i))):
  match b:
    case G.Unloader{}:
      +z1 = {z : {G.block_of(t) == G.Unloader{} : G.Block}}
      +n = {Bool.not(Z.off(zo, Some{i})) : Bool}
      +nh = {Bool.not(Z.off_hub(zo, Some{i})) : Bool}
      +ws = {C.ways_of(t, ps, os, i) : +List<B.Way>}
      +cp = {C.one(t, ps, Z.left_of(zo), tp) : Bool}
      +cq = {C.one(t, ps, Z.right_of(zo), tq) : Bool}
      +ch = {C.one(t, ps, Z.hub_of(zo), th) : Bool}
      +cm = {Bool.or(Bool.not(V.tile_fac(t)), V.misses(t, th)) : Bool}
      T.either(n, Bool.and(Bool.and(Bool.and(cp, cq), ch), cm), Yes(Bool.or(nh, Z.off_ways(ws, zo))), y,
        a => T.or_l(nh, Z.off_ways(ws, zo), hub_only(Nat.is_eq(i, Z.left_of(zo)), Nat.is_eq(i, Z.right_of(zo)), Z.off_hub(zo, Some{i}), a,
          not_there(i, Z.left_of(zo), ps, t, tp, et, ep, fp, z1), not_there(i, Z.right_of(zo), ps, t, tq, et, eq, fq, z1))),
        +a => T.or_r(nh, Z.off_ways(ws, zo), three_ways(ws, zo,
          lift_off(t, i, ps, os, Z.left_of(zo), tp, ep, R.and_l(cp, cq, R.and_l(Bool.and(cp, cq), ch, R.and_l(Bool.and(Bool.and(cp, cq), ch), cm, a))), z1),
          lift_off(t, i, ps, os, Z.right_of(zo), tq, eq, R.and_r(cp, cq, R.and_l(Bool.and(cp, cq), ch, R.and_l(Bool.and(Bool.and(cp, cq), ch), cm, a))), z1),
          lift_off(t, i, ps, os, Z.hub_of(zo), th, eh, R.and_r(Bool.and(cp, cq), ch, R.and_l(Bool.and(Bool.and(cp, cq), ch), cm, a)), z1))))
    case G.Factory{+mk}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}

def cells_dry(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +zo: Z.Zone, +g: Nat, +th: G.Tile, +tp: G.Tile, +tq: G.Tile,
  +eh: {List.get(&2, G.Tile, ps, Z.hub_of(zo)) == Some{th} : Maybe<&2, G.Tile>}, +ep: {List.get(&2, G.Tile, ps, Z.left_of(zo)) == Some{tp} : Maybe<&2, G.Tile>}, +eq: {List.get(&2, G.Tile, ps, Z.right_of(zo)) == Some{tq} : Maybe<&2, G.Tile>},
  +fp: Yes(V.tile_fac(tp)), +fq: Yes(V.tile_fac(tq)), +e: {V.tdrop(i, ps) == qs : +List<G.Tile>}, +y: Yes(tiles_ok(ps, 0n, ps, zo, Trio{th, tp, tq})), +h: Yes(V.all_proper(qs, g, G.kinds_of(r)))) -> Yes(Z.all_fine(G.cells(qs, i, r, ps, os, us), i, zo, g)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {C.ways_of(t, ps, os, i) : +List<B.Way>}
      +n = {G.kinds_of(r) : Nat}
      +et = {V.tdrop_get(i, ps, t, rest, e) : {List.get(&2, G.Tile, ps, i) == Some{t} : Maybe<&2, G.Tile>}}
      R.and_i(Z.fine(Some{i}, G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)), zo, g), Z.all_fine(G.cells(rest, 1n+i, r, ps, os, us), 1n+i, zo, g),
        fresh_fit(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), i, zo, g, n, R.and_l(V.fac_proper(G.block_of(t), g, n), V.all_proper(rest, g, n), h),
          lift_go(G.block_of(t), t, i, ps, os, zo, th, tp, tq, eh, ep, eq, fp, fq, et, R.and_l(tile_ok(t, i, ps, zo, Trio{th, tp, tq}), side_ok(t, i, zo, th), ok_at(ps, i, 0n, i, ps, zo, Trio{th, tp, tq}, t, A.add_zero(i), et, y)), {==})),
        cells_dry(rest, 1n+i, r, ps, os, us, zo, g, th, tp, tq, eh, ep, eq, fp, fq, V.tdrop_next(i, ps, t, rest, e), y, R.and_r(V.fac_proper(G.block_of(t), g, n), V.all_proper(rest, g, n), h)))

# ---- What comes in ----

def feeds_dry(fs: +List<G.Feed>, +zo: Z.Zone, +a: Yes(F.off_feeds(fs, Z.left_of(zo))), +b: Yes(F.off_feeds(fs, Z.right_of(zo))), +c: Yes(F.off_feeds(fs, Z.hub_of(zo)))) -> Yes(Z.off_feeds(fs, zo)):
  match fs:
    case Nil{}:
      {==}
    case Con{G.Feed{+j, dir, back, item, rate}, +r}:
      +x = {F.off(Z.left_of(zo), j) : Bool}
      +y = {F.off(Z.right_of(zo), j) : Bool}
      +w = {F.off(Z.hub_of(zo), j) : Bool}
      R.and_i(Z.off(zo, j), Z.off_feeds(r, zo), three_one(j, zo, R.and_l(x, F.off_feeds(r, Z.left_of(zo)), a), R.and_l(y, F.off_feeds(r, Z.right_of(zo)), b), R.and_l(w, F.off_feeds(r, Z.hub_of(zo)), c)),
        feeds_dry(r, zo, R.and_r(x, F.off_feeds(r, Z.left_of(zo)), a), R.and_r(y, F.off_feeds(r, Z.right_of(zo)), b), R.and_r(w, F.off_feeds(r, Z.hub_of(zo)), c)))

def feeds_off(+ins: +List<G.Inlet>, +ts: +List<G.Tile>, +z: Nat, +k: Nat, +o: Yes(V.leads_off(G.leads_of(G.leads(ins, ts, G.tlen(ts))), k))) -> Yes(F.off_feeds(V.feeds_at(ins, ts, z), k)):
  +ls = {G.leads_of(G.leads(ins, ts, G.tlen(ts))) : +List<G.Lead>}
  V.feeds_ok(G.grouped(ls), z, k, V.both_off(G.group(ls, G.first_item(ls), True{}), G.group(ls, G.first_item(ls), False{}), k, V.group_off(ls, G.first_item(ls), True{}, k, o), V.group_off(ls, G.first_item(ls), False{}, k, o)))

# ---- The marks ----

def kind_mark(fc: Bool) -> W.Mark:
  match fc:
    case True{}:
      W.May{}
    case False{}:
      W.Bare{}

def kinds(qs: +List<G.Tile>) -> +List<W.Mark>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      kind_mark(V.tile_fac(t)) <> kinds(r)

def kind_says(fc: Bool, +m: G.Plant, +cs: +List<G.Cell>, +i: Nat, +g: Nat, y: Yes(Bool.not(fc)) -> Yes(KD.clean(cs, i))) -> Yes(W.says(kind_mark(fc), m, cs, i, g)):
  match fc:
    case True{}:
      {==}
    case False{}:
      y({==})

def kinds_say(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +m: G.Plant, +g: Nat, +e: {V.tdrop(i, ps) == qs : +List<G.Tile>}) -> Yes(W.all_say(kinds(qs), m, G.cells(ps, 0n, r, ps, os, us), i, g)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +cs = {G.cells(ps, 0n, r, ps, os, us) : +List<G.Cell>}
      R.and_i(W.says(kind_mark(V.tile_fac(t)), m, cs, i, g), W.all_say(kinds(rest), m, cs, 1n+i, g),
        kind_says(V.tile_fac(t), m, cs, i, g, z => V.cells_bare(ps, i, 0n, r, ps, os, us, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, i), Some{t}, V.tdrop_get(i, ps, t, rest, e)) : Yes(Bool.not(V.some_fac(_))); z))),
        kinds_say(rest, 1n+i, r, ps, os, us, m, g, V.tdrop_next(i, ps, t, rest, e)))

# The machines outside the zone.
def rest_of(qs: +List<G.Tile>, +i: Nat, +zo: Z.Zone) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(R.bit(Bool.and(V.tile_fac(t), Z.off_two(zo, Some{i}))), rest_of(r, 1n+i, zo))

def mark_bit(fc: Bool, o: Bool) -> {W.one(Y.cross_one(o, kind_mark(fc))) == R.bit(Bool.and(fc, o)) : Nat}:
  match fc o:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def nth_kind(qs: +List<G.Tile>, j: Nat, +i: Nat, +n: Nat, +zo: Z.Zone, +t: G.Tile, +s: {Nat.add(j, i) == n : Nat}, e: {List.get(&2, G.Tile, qs, j) == Some{t} : Maybe<&2, G.Tile>}) -> {D.nth_mark(Y.crossed(kinds(qs), i, zo), j) == R.bit(Bool.and(V.tile_fac(t), Z.off_two(zo, Some{n}))) : Nat}:
  match qs j:
    case Nil{} j:
      Empty.absurd({D.nth_mark(Nil{}, j) == R.bit(Bool.and(V.tile_fac(t), Z.off_two(zo, Some{n}))) : Nat}, M.clash(Equal.cong(Maybe<&2, G.Tile>, Bool, z => has_tile(z), None{}, Some{t}, e)))
    case Con{+a, +r} 0n:
      %s : {W.one(Y.cross_one(Z.off_two(zo, Some{i}), kind_mark(V.tile_fac(a)))) == R.bit(Bool.and(V.tile_fac(t), Z.off_two(zo, Some{_}))) : Nat}
      %some_tile(a, t, e) : {W.one(Y.cross_one(Z.off_two(zo, Some{i}), kind_mark(V.tile_fac(a)))) == R.bit(Bool.and(V.tile_fac(_), Z.off_two(zo, Some{i}))) : Nat}
      mark_bit(V.tile_fac(a), Z.off_two(zo, Some{i}))
    case Con{+a, +r} 1n++p:
      nth_kind(r, p, 1n+i, n, zo, t, Equal.trans(Nat, Nat.add(p, 1n+i), 1n+Nat.add(p, i), n, A.add_succ(p, i), s), e)

def order_rest(qs: +List<G.Tile>, +i: Nat, +ps: +List<G.Tile>, +parts: +List<G.Part>, +zo: Z.Zone, +e: {V.tdrop(i, ps) == qs : +List<G.Tile>}) -> Le(D.turns(D.Crew{parts, Y.crossed(kinds(ps), 0n, zo)}, G.order(qs, i)), rest_of(qs, i, zo)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ms = {Y.crossed(kinds(ps), 0n, zo) : +List<W.Mark>}
      +u = {D.Crew{parts, ms} : D.Crew}
      +js = {G.order(rest, 1n+i) : +List<Nat>}
      +a = {R.bit(Bool.and(V.tile_fac(t), Z.off_two(zo, Some{i}))) : Nat}
      +h = {(%nth_kind(ps, i, 0n, i, zo, t, A.add_zero(i), V.tdrop_get(i, ps, t, rest, e)) : Le(D.turn_of(u, i), _); X.worth_le(D.is_track(List.get(&2, G.Part, parts, i)), D.nth_mark(ms, i))) : Le(D.turn_of(u, i), a)}
      A.le_trans(D.turns(u, B.cons_nat(G.updates(G.block_of(t)), i, js)), Nat.add(D.turn_of(u, i), D.turns(u, js)), Nat.add(a, rest_of(rest, 1n+i, zo)),
        X.cons_turns(G.updates(G.block_of(t)), u, i, js), A.add_le_add(D.turn_of(u, i), a, D.turns(u, js), rest_of(rest, 1n+i, zo), h, order_rest(rest, 1n+i, ps, parts, zo, V.tdrop_next(i, ps, t, rest, e))))
