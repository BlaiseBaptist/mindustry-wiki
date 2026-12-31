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
import ./Every.bend as EV
import ./LastFromBuilt.bend as FB
import ./LastFromCells.bend as FC
import ./LastFromPhase.bend as FP
import ./LastFire.bend as FI
import ./LastFromPlaces.bend as H
import ./LastFromPlan.bend as LP
import ./LastFromSlots.bend as S
import ./LastFromTail.bend as TL
import ./LastFromTiles.bend as FT
import ./LastFromView.bend as F
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./LastPlace.bend as G
import ./LastPlaced.bend as PD
import ./LastPlan.bend as Y
import ./LastPlanned.bend as PL
import ./LastRoles.bend as RO
import ./LastSorted.bend as D
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as SD
import ./LastView.bend as W
import ./LastWalk.bend as X
import ./LastWritten.bend as WR
import ./Machine.bend as M
import ./Ports.bend as P

# From the view of a print to its written-out plan, part 9: all tiles are slots, no two at one place, and every slot has its tile.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- One tile after the other ----

def drop(ts: +List<B.Tile>, k: Nat) -> +List<B.Tile>:
  match ts k:
    case Nil{} k:
      Nil{}
    case Con{t, r} 0n:
      t <> r
    case Con{t, r} 1n+j:
      drop(r, j)

def has_t(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      True{}

def tail_t(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      r

def drop_at(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +r: +List<B.Tile>, +e: {drop(ts, k) == t <> r : +List<B.Tile>}) -> C.At(ts, k, t):
  match ts k:
    case Nil{} +k:
      Empty.absurd(C.At(Nil{}, k, t), M.clash(Equal.cong(+List<B.Tile>, Bool, z => has_t(z), Nil{}, t <> r, e)))
    case Con{+u, +s} 0n:
      Equal.cong(+List<B.Tile>, Maybe<&2, B.Tile>, z => List.get(&2, B.Tile, z, 0n), u <> s, t <> r, e)
    case Con{+u, +s} 1n+j:
      drop_at(s, j, t, r, e)

def drop_zero(ts: +List<B.Tile>) -> {drop(ts, 0n) == ts : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      {==}

def drop_next(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +r: +List<B.Tile>, +e: {drop(ts, k) == t <> r : +List<B.Tile>}) -> {drop(ts, 1n+k) == r : +List<B.Tile>}:
  match ts k:
    case Nil{} +k:
      Empty.absurd({drop(Nil{}, 1n+k) == r : +List<B.Tile>}, M.clash(Equal.cong(+List<B.Tile>, Bool, z => has_t(z), Nil{}, t <> r, e)))
    case Con{+u, +s} 0n:
      Equal.trans(+List<B.Tile>, drop(s, 0n), s, r, drop_zero(s), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => tail_t(z), u <> s, t <> r, e))
    case Con{+u, +s} 1n+j:
      drop_next(s, j, t, r, e)

def modelled_at(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +h: Yes(B.all_modelled(ts)), +e: C.At(ts, k, t)) -> Yes(B.modelled(B.block_of(t)) || B.idle_driver(t)):
  match ts k:
    case Nil{} +k:
      Empty.absurd(Yes(B.modelled(B.block_of(t)) || B.idle_driver(t)), C.no_some(t, e))
    case Con{+u, +r} 0n:
      %C.some_eq(u, t, e) : Yes(B.modelled(B.block_of(_)) || B.idle_driver(_))
      M.left(B.modelled(B.block_of(u)) || B.idle_driver(u), B.all_modelled(r), h)
    case Con{+u, +r} 1n+j:
      modelled_at(r, j, t, M.right(B.modelled(B.block_of(u)) || B.idle_driver(u), B.all_modelled(r), h), e)

def no_void(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +h: Yes(B.modelled(b) || B.idle_driver(B.Tile{b, x, y, r, i, to, ls}))) -> {C.is_void(b) == False{} : Bool}:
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
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))

def slot_here(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(FB.all_pos(G.ovens_of(E.frame(v)))), +mo: Yes(B.all_modelled(E.tiles_of(v))), +k: Nat, u: B.Tile, +e: C.At(E.tiles_of(v), k, u)) -> Yes(WR.some_slot(LP.made(v, ks), u, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  match u:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      FB.own_slot(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, k, b, x, y, r, i, to, ls, e, no_void(b, x, y, r, i, to, ls, modelled_at(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}, mo, e)), FC.bit(W.is_oven(b)))

def slots_from(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(FB.all_pos(G.ovens_of(E.frame(v)))), +mo: Yes(B.all_modelled(E.tiles_of(v))), rs: +List<B.Tile>, +k: Nat, +e: {drop(E.tiles_of(v), k) == rs : +List<B.Tile>}) -> Yes(WR.all_slots(rs, LP.made(v, ks), E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  match rs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      M.joined(WR.some_slot(LP.made(v, ks), u, E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie)), WR.all_slots(r, LP.made(v, ks), E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie)), slot_here(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, mo, k, u, drop_at(E.tiles_of(v), k, u, r, e)), slots_from(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, mo, r, 1n+k, drop_next(E.tiles_of(v), k, u, r, e)))

# Every tile of the print is one of the plan's blocks.
def all_are(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +po: Yes(FB.all_pos(G.ovens_of(E.frame(v)))), +mo: Yes(B.all_modelled(E.tiles_of(v)))) -> Yes(WR.all_slots(E.tiles_of(v), LP.made(v, ks), E.left(v), E.low(v), LP.e_of(v, ie), LP.eto_of(v, ie))):
  slots_from(v, ks, n, dr, jl, ml, m2, ie, ii, t, po, mo, E.tiles_of(v), 0n, drop_zero(E.tiles_of(v)))

# ---- No two tiles at one place ----

def lt_up(n: Nat, +z: Nat) -> Yes(Nat.is_lt(n, Nat.add(n, 1n+z))):
  match n:
    case 0n:
      {==}
    case 1n+p:
      lt_up(p, z)

def size_up(b: B.Block, +n: Nat) -> Yes(M.inside(n, n, B.size(b))):
  match b:
    case B.Smelter{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 2n)), FP.le_self(n), lt_up(n, 1n))
    case B.Node{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Conveyor{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Titanium{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Armored{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Plastanium{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Junction{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Bridge{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Phase{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Sorter{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Inverted{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Router{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Distributor{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 2n)), FP.le_self(n), lt_up(n, 1n))
    case B.Overflow{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Underflow{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Unloader{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))
    case B.Driver{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 3n)), FP.le_self(n), lt_up(n, 2n))
    case B.Void{}:
      M.joined(Nat.is_le(n, n), Nat.is_lt(n, Nat.add(n, 1n)), FP.le_self(n), lt_up(n, 0n))

def own_corner(t: B.Tile) -> Yes(C.over_link(t, D.corner(t))):
  match t:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      M.joined(M.inside(x, x, B.size(b)), M.inside(y, y, B.size(b)), size_up(b, x), size_up(b, y))

def Among(+ts: +List<B.Tile>, +p: Game.Link) -> Type:
  &k:Nat -> (&t:B.Tile -> M.Both(C.At(ts, k, t), {D.corner(t) == p : Game.Link}))

def among_more(+u: B.Tile, +r: +List<B.Tile>, +p: Game.Link, a: Among(r, p)) -> Among(u <> r, p):
  (+k, a1) = a
  (1n+k, a1)

def among_get(ts: +List<B.Tile>, +p: Game.Link, +h: Yes(D.among(D.corners(ts), p))) -> Among(ts, p):
  match ts:
    case Nil{}:
      Empty.absurd(Among(Nil{}, p), M.clash(h))
    case Con{+u, +r}:
      C.or_do(D.same_spot(D.corner(u), p), D.among(D.corners(r), p), Among(u <> r, p), h, +z => (0n, (u, ({==}, D.spot_true(D.corner(u), p, z)))), +z => among_more(u, r, p, among_get(r, p, z)))

def among_at(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +e: C.At(ts, k, t)) -> Yes(D.among(D.corners(ts), D.corner(t))):
  match ts k:
    case Nil{} +k:
      Empty.absurd(Yes(False{}), C.no_some(t, e))
    case Con{+u, +r} 0n:
      C.or_l(D.same_spot(D.corner(u), D.corner(t)), D.among(D.corners(r), D.corner(t)), (%C.some_eq(u, t, e) : Yes(D.same_spot(D.corner(u), D.corner(_)))
        D.spot_refl(D.corner(u))))
    case Con{+u, +r} 1n+j:
      C.or_r(D.same_spot(D.corner(u), D.corner(t)), D.among(D.corners(r), D.corner(t)), among_at(r, j, t, e))

def two_no(+u: B.Tile, +r: +List<B.Tile>, +ap: Yes(B.apart(u <> r)), a: Among(r, D.corner(u))) -> Empty:
  (+k, a1) = a
  (+t, a2) = a1
  (+e, +c) = a2
  +p = {D.corner(u) : Game.Link}
  +f1 = {C.found_at(u <> r, 0n, u, p, {==}, own_corner(u), ap) : {C.find_at(u <> r, p, 0n) == Some{B.Spot{0n, u}} : Maybe<&2, B.Spot>}}
  +f2 = {C.found_at(u <> r, 1n+k, t, p, e, (%c : Yes(C.over_link(t, _))
    own_corner(t)), ap) : {C.find_at(u <> r, p, 0n) == Some{B.Spot{1n+k, t}} : Maybe<&2, B.Spot>}}
  M.clash(Equal.cong(Maybe<&2, B.Spot>, Bool, z => Nat.is_eq(H.spot_k(z), 0n), Some{B.Spot{1n+k, t}}, Some{B.Spot{0n, u}}, Equal.trans(Maybe<&2, B.Spot>, Some{B.Spot{1n+k, t}}, C.find_at(u <> r, p, 0n), Some{B.Spot{0n, u}}, Equal.sym(Maybe<&2, B.Spot>, C.find_at(u <> r, p, 0n), Some{B.Spot{1n+k, t}}, f2), f1)))

def not_among(b: Bool, f: @+z:Yes(b) -> Empty) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), f({==}))
    case False{}:
      {==}

def once_apart(ts: +List<B.Tile>, +ap: Yes(B.apart(ts))) -> Yes(D.once(D.corners(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      M.joined(Bool.not(D.among(D.corners(r), D.corner(u))), D.once(D.corners(r)), not_among(D.among(D.corners(r), D.corner(u)), +z => two_no(u, r, ap, among_get(r, D.corner(u), z))), once_apart(r, M.right(B.clear_of(r, u), B.apart(r), ap)))

# ---- Every slot has its tile ----

def Unshift(+ts: +List<B.Tile>, +k: Nat, +t: B.Tile) -> Type:
  &u:B.Tile -> M.Both(C.At(ts, k, u), {C.shift_one(u) == t : B.Tile})

def unshift_at(ts: +List<B.Tile>, k: Nat, +t: B.Tile, +e: C.At(B.shift(ts), k, t)) -> Unshift(ts, k, t):
  match ts k:
    case Nil{} +k:
      Empty.absurd(Unshift(Nil{}, k, t), C.no_some(t, e))
    case Con{B.Tile{+b, +x, +y, +r, +i, +to, +ls}, +s} 0n:
      (B.Tile{b, x, y, r, i, to, ls}, ({==}, C.some_eq(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, t, e)))
    case Con{B.Tile{+b, +x, +y, +r, +i, +to, +ls}, +s} 1n+j:
      unshift_at(s, j, t, e)

def corner_up(u: B.Tile, +c: G.Cell, +lx: Nat, +ly: Nat, +p: Yes(S.pos(c)), +h: T.Sits(C.shift_one(u), lx, ly, c)) -> {D.corner(u) == BP.move_link(F.spot(c), lx, ly) : Game.Link}:
  match u:
    case B.Tile{b, +x, +y, r, i, to, ls}:
      LP.spot_fit(c, lx, ly, x, y, p, M.fst({4n+x == G.sx(lx, c) : Nat}, {4n+y == G.sy(ly, c) : Nat}, h), M.snd({4n+x == G.sx(lx, c) : Nat}, {4n+y == G.sy(ly, c) : Nat}, h))

def there_u(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +p: Yes(S.pos(c)), +si: T.Sits(t, E.left(v), E.low(v), c), u: Unshift(E.tiles_of(v), k, t)) -> Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot(c), E.left(v), E.low(v)))):
  (+u0, h) = u
  (+e, +q) = h
  %corner_up(u0, c, E.left(v), E.low(v), p, (%Equal.sym(B.Tile, C.shift_one(u0), t, q) : T.Sits(_, E.left(v), E.low(v), c)
    si)) : Yes(D.among(D.corners(E.tiles_of(v)), _))
  among_at(E.tiles_of(v), k, u0, e)

def there_h(+v: E.Env, +k: Nat, +t: B.Tile, +c: G.Cell, +kj: K.K, +p: Yes(S.pos(c)), +h: FC.Tiled(v, k, t, c, kj)) -> Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot(c), E.left(v), E.low(v)))):
  there_u(v, k, t, c, p, FP.tiled_sits(v, k, t, c, kj, h), unshift_at(E.tiles_of(v), k, t, C.low_at(FC.us(v), k, FC.tl(v), t, FP.tiled_at(v, k, t, c, kj, h), FP.tiled_lt(v, k, t, c, kj, h))))

def there_t(+v: E.Env, +c: G.Cell, +kj: K.K, +p: Yes(S.pos(c)), o: FC.TileOf(v, c, kj)) -> Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot(c), E.left(v), E.low(v)))):
  (+k, o1) = o
  (+t, h) = o1
  there_h(v, k, t, c, kj, p, h)

def known_two(k: K.K, +h: Yes(F.known(k))) -> Yes(FC.live(k) || S.is_inert(k)):
  match k:
    case K.Inert{}:
      {==}
    case K.Hub{}:
      {==}
    case K.Gate{}:
      {==}
    case K.End{}:
      {==}
    case K.Link{+m, +d}:
      {==}
    case K.Cross{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case K.Tray{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case K.Load{+r2}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case K.Belt{+r2}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case K.Arm{+r2}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case K.Unl{+c2, +s2, +x2}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case K.Sort{+c2, +s2, +x2}:
      {==}

# The node is on its cell.
def NodeHere(+v: E.Env, +ii: Nat) -> Data:
  Yes(D.among(D.corners(E.tiles_of(v)), LP.e_of(v, ii)))

def cell_go(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +no: NodeHere(v, ii), +j: Nat, mk: Maybe<&2, K.K>, mc: Maybe<&2, G.Cell>, +ek: {List.get(&2, K.K, ks, j) == mk : Maybe<&2, K.K>}, +ec: {List.get(&2, G.Cell, FT.cells(v), j) == mc : Maybe<&2, G.Cell>},
    +g: Yes(S.good_m(mk, j, jl, ml, m2, ie, ii) && S.pos_m(mc))) -> Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot_no(mc), E.left(v), E.low(v)))):
  match mk mc:
    case None{} +mc:
      Empty.absurd(Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot_no(mc), E.left(v), E.low(v)))), M.clash(g))
    case Some{+k} None{}:
      Empty.absurd(Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot_no(None{}), E.left(v), E.low(v)))), M.clash(M.right(S.good_k(k, j, jl, ml, m2, ie, ii), False{}, g)))
    case Some{+k} Some{+c}:
      +gd = {S.good(FT.cells(v), ks, jl, ml, m2, ie, ii, j, k, c, LP.tab_t(v, ks, jl, ml, m2, ie, ii, t), ek, ec) : S.Good(FT.cells(v), ks, jl, ml, m2, ie, ii, j, k, c)}
      C.or_do(FC.live(k), S.is_inert(k), Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot(c), E.left(v), E.low(v)))), known_two(k, S.gd_known(FT.cells(v), ks, jl, ml, m2, ie, ii, j, k, c, gd)),
        +z => there_t(v, c, k, S.gd_pos(FT.cells(v), ks, jl, ml, m2, ie, ii, j, k, c, gd), FC.tile_of(v, ks, n, dr, j, c, k, ec, ek, z)),
        +z => (%ec : Yes(D.among(D.corners(E.tiles_of(v)), BP.move_link(F.spot_no(_), E.left(v), E.low(v))))
          %Equal.sym(Nat, j, ii, C.nat_true(j, ii, S.not_or(S.is_inert(k), Nat.is_eq(j, ii), z, S.gd_inert(FT.cells(v), ks, jl, ml, m2, ie, ii, j, k, c, gd)))) : Yes(D.among(D.corners(E.tiles_of(v)), LP.e_of(v, _)))
          no))

def cell_there(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +no: NodeHere(v, ii), +j: Nat, +lj: Yes(Nat.is_lt(j, 6n))) -> Yes(D.among(D.corners(E.tiles_of(v)), LP.e_of(v, j))):
  cell_go(v, ks, n, dr, jl, ml, m2, ie, ii, t, no, j, List.get(&2, K.K, ks, j), List.get(&2, G.Cell, FT.cells(v), j), {==}, {==}, LP.six_get(FT.cells(v), ks, jl, ml, m2, ie, ii, j, lj, LP.tab_t(v, ks, jl, ml, m2, ie, ii, t)))

def corner_is(+b: B.Block, sp: Game.Link, +set: Maybe<&2, Maybe<&2, M.Item>>, +to: Maybe<&2, Game.Link>, +lx: Nat, +ly: Nat) -> {WR.slot_corner(F.slot_at(b, sp, set, to), lx, ly) == BP.move_link(sp, lx, ly) : Game.Link}:
  match sp:
    case Game.Link{x, y}:
      {==}

def add_corner(+cs: +List<Game.Link>, +s: Y.Slot, +p: +List<Y.Slot>, +lx: Nat, +ly: Nat, +q: Game.Link, +e: {WR.slot_corner(s, lx, ly) == q : Game.Link}, +h: Yes(D.among(cs, q)), +r: Yes(D.all_among(WR.corners(p, lx, ly), cs))) -> Yes(D.all_among(WR.corners(s <> p, lx, ly), cs)):
  %Equal.sym(+List<Game.Link>, WR.corners(s <> p, lx, ly), WR.slot_corner(s, lx, ly) <> WR.corners(p, lx, ly), WR.corners_is(s, p, lx, ly)) : Yes(D.all_among(_, cs))
  M.joined(D.among(cs, WR.slot_corner(s, lx, ly)), D.all_among(WR.corners(p, lx, ly), cs), (%Equal.sym(Game.Link, WR.slot_corner(s, lx, ly), q, e) : Yes(D.among(cs, _))
    h), r)

def oven_corners(os: +List<G.Cell>, +p: +List<Y.Slot>, +cs: +List<Game.Link>, +lx: Nat, +ly: Nat, +a: Yes(D.all_among(WR.corners(LP.oven_slots(os, Nil{}), lx, ly), cs)), +h: Yes(D.all_among(WR.corners(p, lx, ly), cs))) -> Yes(D.all_among(WR.corners(LP.oven_slots(os, p), lx, ly), cs)):
  match os:
    case Nil{}:
      h
    case Con{G.Cell{+i, +j}, +r}:
      +q = {BP.move_link(F.spot(G.Cell{i, j}), lx, ly) : Game.Link}
      +m = {D.all_among(WR.corners(LP.oven_slots(r, Nil{}), lx, ly), cs) : Bool}
      M.joined(D.among(cs, q), D.all_among(WR.corners(LP.oven_slots(r, p), lx, ly), cs), M.left(D.among(cs, q), m, a), oven_corners(r, p, cs, lx, ly, M.right(D.among(cs, q), m, a), h))

def slot_place(+v: E.Env, +ks: +List<K.K>, +j: Nat) -> {WR.slot_corner(LP.slot_j(v, ks, j), E.left(v), E.low(v)) == LP.e_of(v, j) : Game.Link}:
  +k = {LP.kd(List.get(&2, K.K, ks, j)) : K.K}
  +cs = {FT.cells(v) : +List<G.Cell>}
  corner_is(F.slot_b(k, LP.bit_m(v, List.get(&2, G.Cell, cs, j))), F.spot_no(List.get(&2, G.Cell, cs, j)), F.slot_set(k), F.slot_to(k, cs), E.left(v), E.low(v))

# The smelters are on their cells.
def OvensHere(+v: E.Env) -> Data:
  Yes(D.all_among(WR.corners(LP.oven_slots(G.ovens_of(E.frame(v)), Nil{}), E.left(v), E.low(v)), D.corners(E.tiles_of(v))))

def all_there(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +no: NodeHere(v, ii), +ov: OvensHere(v)) -> Yes(D.all_among(WR.corners(LP.made(v, ks), E.left(v), E.low(v)), D.corners(E.tiles_of(v)))):
  +cs = {D.corners(E.tiles_of(v)) : +List<Game.Link>}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +c0 = {cell_there(v, ks, n, dr, jl, ml, m2, ie, ii, t, no, 0n, {==}) : Yes(D.among(cs, LP.e_of(v, 0n)))}
  +c1 = {cell_there(v, ks, n, dr, jl, ml, m2, ie, ii, t, no, 1n, {==}) : Yes(D.among(cs, LP.e_of(v, 1n)))}
  +c2 = {cell_there(v, ks, n, dr, jl, ml, m2, ie, ii, t, no, 2n, {==}) : Yes(D.among(cs, LP.e_of(v, 2n)))}
  +c3 = {cell_there(v, ks, n, dr, jl, ml, m2, ie, ii, t, no, 3n, {==}) : Yes(D.among(cs, LP.e_of(v, 3n)))}
  +c4 = {cell_there(v, ks, n, dr, jl, ml, m2, ie, ii, t, no, 4n, {==}) : Yes(D.among(cs, LP.e_of(v, 4n)))}
  +c5 = {cell_there(v, ks, n, dr, jl, ml, m2, ie, ii, t, no, 5n, {==}) : Yes(D.among(cs, LP.e_of(v, 5n)))}
  oven_corners(G.ovens_of(E.frame(v)), LP.six(v, ks), cs, lx, ly, ov, add_corner(cs, LP.slot_j(v, ks, 0n), [LP.slot_j(v, ks, 1n), LP.slot_j(v, ks, 2n), LP.slot_j(v, ks, 3n), LP.slot_j(v, ks, 4n), LP.slot_j(v, ks, 5n)], lx, ly, LP.e_of(v, 0n), slot_place(v, ks, 0n), c0, add_corner(cs, LP.slot_j(v, ks, 1n), [LP.slot_j(v, ks, 2n), LP.slot_j(v, ks, 3n), LP.slot_j(v, ks, 4n), LP.slot_j(v, ks, 5n)], lx, ly, LP.e_of(v, 1n), slot_place(v, ks, 1n), c1, add_corner(cs, LP.slot_j(v, ks, 2n), [LP.slot_j(v, ks, 3n), LP.slot_j(v, ks, 4n), LP.slot_j(v, ks, 5n)], lx, ly, LP.e_of(v, 2n), slot_place(v, ks, 2n), c2, add_corner(cs, LP.slot_j(v, ks, 3n), [LP.slot_j(v, ks, 4n), LP.slot_j(v, ks, 5n)], lx, ly, LP.e_of(v, 3n), slot_place(v, ks, 3n), c3, add_corner(cs, LP.slot_j(v, ks, 4n), [LP.slot_j(v, ks, 5n)], lx, ly, LP.e_of(v, 4n), slot_place(v, ks, 4n), c4, add_corner(cs, LP.slot_j(v, ks, 5n), Nil{}, lx, ly, LP.e_of(v, 5n), slot_place(v, ks, 5n), c5, {==})))))))
