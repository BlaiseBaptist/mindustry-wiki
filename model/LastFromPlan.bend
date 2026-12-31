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
import ./LastFromPhase.bend as FP
import ./LastFire.bend as FI
import ./LastFromPlaces.bend as H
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

# From the view of a print to its written-out plan, part 7: the plan that the view gives, and the print is built to it.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The plan ----

def under_at(m: Maybe<&2, B.Spot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{B.Spot{k, t}}:
      F.is_under(B.block_of(t))

# Whether an underflow gate stands on the cell.
def bit_m(+v: E.Env, m: Maybe<&2, G.Cell>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+c}:
      under_at(FC.seen_at(v, c))

def kd(m: Maybe<&2, K.K>) -> K.K:
  match m:
    case None{}:
      K.Inert{}
    case Some{k}:
      k

def slot_j(+v: E.Env, +ks: +List<K.K>, +j: Nat) -> Y.Slot:
  F.slot_of(kd(List.get(&2, K.K, ks, j)), F.spot_no(List.get(&2, G.Cell, FT.cells(v), j)), bit_m(v, List.get(&2, G.Cell, FT.cells(v), j)), FT.cells(v))

def six(+v: E.Env, +ks: +List<K.K>) -> +List<Y.Slot>:
  [slot_j(v, ks, 0n), slot_j(v, ks, 1n), slot_j(v, ks, 2n), slot_j(v, ks, 3n), slot_j(v, ks, 4n), slot_j(v, ks, 5n)]

def oven_slot(c: G.Cell) -> Y.Slot:
  F.slot_at(B.Smelter{}, F.spot(c), None{}, None{})

def oven_slots(os: +List<G.Cell>, +p: +List<Y.Slot>) -> +List<Y.Slot>:
  match os:
    case Nil{}:
      p
    case Con{c, r}:
      oven_slot(c) <> oven_slots(r, p)

def made(+v: E.Env, +ks: +List<K.K>) -> +List<Y.Slot>:
  oven_slots(G.ovens_of(E.frame(v)), six(v, ks))

# The end: its place and its stored link.
def e_of(+v: E.Env, +ie: Nat) -> Game.Link:
  BP.move_link(F.spot_no(List.get(&2, G.Cell, FT.cells(v), ie)), E.left(v), E.low(v))

def to_t(m: Maybe<&2, B.Tile>) -> Maybe<&2, Game.Link>:
  match m:
    case None{}:
      None{}
    case Some{B.Tile{b, x, y, r, i, to, ls}}:
      to

def eto_m(+v: E.Env, m: Maybe<&2, G.Cell>) -> Maybe<&2, Game.Link>:
  match m:
    case None{}:
      None{}
    case Some{+c}:
      to_t(List.get(&2, B.Tile, E.tiles_of(v), H.spot_k(FC.seen_at(v, c))))

def eto_of(+v: E.Env, +ie: Nat) -> Maybe<&2, Game.Link>:
  eto_m(v, List.get(&2, G.Cell, FT.cells(v), ie))

# ---- One tile and its slot ----

def LinkFine(k: K.K, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Data:
  match k:
    case K.End{}:
      Yes(D.same_spot(e, Game.Link{x, y}) && RO.same_to(to, eto))
    case K.Link{m, d}:
      Yes(RO.same_to(to, Some{BP.move_link(F.spot_no(List.get(&2, G.Cell, cs, m)), lx, ly)}))
    case o:
      Unit

def link_fit(k: K.K, +un: Bool, +sx: Nat, +sy: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +kn: Yes(F.known(k)), +h: LinkFine(k, x, y, to, cs, lx, ly, e, eto)) ->
    Yes(WR.link_ok(Y.Slot{F.slot_b(k, un), sx, sy, F.slot_set(k), F.slot_to(k, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)):
  match k un:
    case K.Inert{} +un:
      {==}
    case K.Hub{} +un:
      {==}
    case K.Gate{} True{}:
      {==}
    case K.Gate{} False{}:
      {==}
    case K.End{} +un:
      h
    case K.Link{+m, +d} +un:
      h
    case K.Cross{} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Cross{}, un), sx, sy, F.slot_set(K.Cross{}), F.slot_to(K.Cross{}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Tray{} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Tray{}, un), sx, sy, F.slot_set(K.Tray{}), F.slot_to(K.Tray{}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Load{+r2} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Load{r2}, un), sx, sy, F.slot_set(K.Load{r2}), F.slot_to(K.Load{r2}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Belt{+r2} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Belt{r2}, un), sx, sy, F.slot_set(K.Belt{r2}), F.slot_to(K.Belt{r2}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Arm{+r2} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Arm{r2}, un), sx, sy, F.slot_set(K.Arm{r2}), F.slot_to(K.Arm{r2}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Unl{+c2, +s2, +x2} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Unl{c2, s2, x2}, un), sx, sy, F.slot_set(K.Unl{c2, s2, x2}), F.slot_to(K.Unl{c2, s2, x2}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Sort{True{}, True{}, True{}} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Sort{True{}, True{}, True{}}, un), sx, sy, F.slot_set(K.Sort{True{}, True{}, True{}}), F.slot_to(K.Sort{True{}, True{}, True{}}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Sort{True{}, True{}, False{}} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Sort{True{}, True{}, False{}}, un), sx, sy, F.slot_set(K.Sort{True{}, True{}, False{}}), F.slot_to(K.Sort{True{}, True{}, False{}}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Sort{True{}, False{}, True{}} +un:
      {==}
    case K.Sort{True{}, False{}, False{}} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Sort{True{}, False{}, False{}}, un), sx, sy, F.slot_set(K.Sort{True{}, False{}, False{}}), F.slot_to(K.Sort{True{}, False{}, False{}}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Sort{False{}, True{}, True{}} +un:
      {==}
    case K.Sort{False{}, True{}, False{}} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Sort{False{}, True{}, False{}}, un), sx, sy, F.slot_set(K.Sort{False{}, True{}, False{}}), F.slot_to(K.Sort{False{}, True{}, False{}}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Sort{False{}, False{}, True{}} +un:
      Empty.absurd(Yes(WR.link_ok(Y.Slot{F.slot_b(K.Sort{False{}, False{}, True{}}, un), sx, sy, F.slot_set(K.Sort{False{}, False{}, True{}}), F.slot_to(K.Sort{False{}, False{}, True{}}, cs)}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)), M.clash(kn))
    case K.Sort{False{}, False{}, False{}} +un:
      {==}

def low_up(l: Nat, +a: Nat) -> {Nat.add(l, 1n+a) == 1n+Nat.add(l, a) : Nat}:
  match l:
    case 0n:
      {==}
    case 1n++m:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.add(m, 1n+a), 1n+Nat.add(m, a), low_up(m, a))

def down4(+x: Nat, +y: Nat, +e: {4n+x == 4n+y : Nat}) -> {x == y : Nat}:
  Equal.cong(Nat, Nat, z => A.pred(A.pred(A.pred(A.pred(z)))), 4n+x, 4n+y, e)

def coord(+l: Nat, i: Nat, +x: Nat, +p: Yes(Nat.is_lt(0n, i)), +e: {4n+x == Nat.add(3n+l, i) : Nat}) -> {x == Nat.add(l, A.pred(i)) : Nat}:
  match i:
    case 0n:
      Empty.absurd({x == Nat.add(l, 0n) : Nat}, M.clash(p))
    case 1n++a:
      down4(x, Nat.add(l, a), Equal.trans(Nat, 4n+x, Nat.add(3n+l, 1n+a), 4n+Nat.add(l, a), e, Equal.cong(Nat, Nat, z => 3n+z, Nat.add(l, 1n+a), 1n+Nat.add(l, a), low_up(l, a))))

def same_nat(+a: Nat, +b: Nat, +e: {a == b : Nat}) -> Yes(Nat.is_eq(a, b)):
  %e : Yes(Nat.is_eq(a, _))
  FT.eq_refl(a)

# The place of a tile that sits on c.
def spot_fit(c: G.Cell, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +p: Yes(S.pos(c)), +ex: {4n+x == G.sx(lx, c) : Nat}, +ey: {4n+y == G.sy(ly, c) : Nat}) -> {Game.Link{x, y} == BP.move_link(F.spot(c), lx, ly) : Game.Link}:
  match c:
    case G.Cell{+i, +j}:
      %coord(lx, i, x, M.left(Nat.is_lt(0n, i), Nat.is_lt(0n, j), p), ex) : {Game.Link{x, y} == Game.Link{_, Nat.add(ly, A.pred(j))} : Game.Link}
      %coord(ly, j, y, M.right(Nat.is_lt(0n, i), Nat.is_lt(0n, j), p), ey) : {Game.Link{x, y} == Game.Link{x, _} : Game.Link}
      {==}

def slot_go(sp: Game.Link, +sb: B.Block, +set: Maybe<&2, Maybe<&2, M.Item>>, +sto: Maybe<&2, Game.Link>, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +hs: F.Is(sb, set, b, i), +sf: Yes(D.same_spot(Game.Link{x, y}, BP.move_link(sp, lx, ly))),
    lk: @+sx:Nat -> @+sy:Nat -> Yes(WR.link_ok(Y.Slot{sb, sx, sy, set, sto}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto))) -> Yes(WR.is_slot(F.slot_at(sb, sp, set, sto), B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto)):
  match sp:
    case Game.Link{+sx, +sy}:
      +c1 = {Nat.is_eq(PL.code(b), PL.code(sb)) : Bool}
      +c2 = {D.same_spot(Game.Link{x, y}, Game.Link{Nat.add(lx, sx), Nat.add(ly, sy)}) : Bool}
      +c3 = {PL.set_ok(set, i) : Bool}
      M.joined(c1 && (c2 && c3), WR.link_ok(Y.Slot{sb, sx, sy, set, sto}, B.Tile{b, x, y, r, i, to, ls}, lx, ly, e, eto), M.joined(c1, c2 && c3, M.left(c1, c3, hs), M.joined(c2, c3, sf, M.right(c1, c3, hs))), lk(sx, sy))


# ---- The links of one tile ----

def spot_same(+a: Game.Link, +b: Game.Link, +e: {a == b : Game.Link}) -> Yes(D.same_spot(a, b)):
  %e : Yes(D.same_spot(a, _))
  D.spot_refl(a)

def to_refl(m: Maybe<&2, Game.Link>) -> Yes(RO.same_to(m, m)):
  match m:
    case None{}:
      {==}
    case Some{k}:
      D.spot_refl(k)

def link_or(m: Maybe<&2, Game.Link>) -> Game.Link:
  match m:
    case None{}:
      Game.Link{0n, 0n}
    case Some{k}:
      k

def lx_of(k: Game.Link) -> Nat:
  match k:
    case Game.Link{x, y}:
      x

def ly_of(k: Game.Link) -> Nat:
  match k:
    case Game.Link{x, y}:
      y

def some_to(m: Maybe<&2, Game.Link>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      True{}

# A stored link that leads to the cell c2, on the shifted print, is the one in the plan.
def to_fit(to: Maybe<&2, Game.Link>, +c2: G.Cell, +lx: Nat, +ly: Nat, +p: Yes(S.pos(c2)), +e: {B.shift_to(to) == Some{Game.Link{G.sx(lx, c2), G.sy(ly, c2)}} : Maybe<&2, Game.Link>}) -> Yes(RO.same_to(to, Some{BP.move_link(F.spot(c2), lx, ly)})):
  match to:
    case None{}:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(Maybe<&2, Game.Link>, Bool, z => some_to(z), None{}, Some{Game.Link{G.sx(lx, c2), G.sy(ly, c2)}}, e)))
    case Some{Game.Link{+a, +b}}:
      +u = {Some{Game.Link{4n+a, 4n+b}} : Maybe<&2, Game.Link>}
      +w = {Some{Game.Link{G.sx(lx, c2), G.sy(ly, c2)}} : Maybe<&2, Game.Link>}
      spot_same(Game.Link{a, b}, BP.move_link(F.spot(c2), lx, ly), spot_fit(c2, lx, ly, a, b, p, Equal.cong(Maybe<&2, Game.Link>, Nat, z => lx_of(link_or(z)), u, w, e), Equal.cong(Maybe<&2, Game.Link>, Nat, z => ly_of(link_or(z)), u, w, e)))

def link_l(+v: E.Env, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +b: B.Block, +x: Nat, +y: Nat, +x4: Nat, +y4: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, pm: @+c:G.Cell -> @+e:H.CAt(FT.cells(v), m, c) -> Yes(S.pos(c)),
    l: H.Leads(FC.us(v), FT.cells(v), E.left(v), E.low(v), b, x4, y4, B.shift_to(to), m)) -> Yes(RO.same_to(to, Some{BP.move_link(F.spot_no(List.get(&2, G.Cell, FT.cells(v), m)), E.left(v), E.low(v))})):
  (+k2, h1) = l
  (+q, h2) = h1
  (+c2, h3) = h2
  (+ec, h4) = h3
  (+et, h5) = h4
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, FT.cells(v), m), Some{c2}, ec) : Yes(RO.same_to(to, Some{BP.move_link(F.spot_no(_), E.left(v), E.low(v))}))
  to_fit(to, c2, E.left(v), E.low(v), pm(c2, ec), et)

def pos_go(+m: Maybe<&2, G.Cell>, +c: G.Cell, +e: {m == Some{c} : Maybe<&2, G.Cell>}, +h: Yes(S.pos_m(m))) -> Yes(S.pos(c)):
  (%e : Yes(S.pos_m(_))
    h)

def lt_none(q: Nat, +h: Yes(Nat.is_lt(q, 0n))) -> Empty:
  match q:
    case 0n:
      M.clash(h)
    case 1n+p:
      M.clash(h)

def six_sel(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, j: Nat, +lj: Yes(Nat.is_lt(j, 6n)), +h0: Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 0n)), +h1: Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n)), +h2: Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n)), +h3: Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n)), +h4: Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n)), +h5: Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))) -> Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, j)):
  match j:
    case 0n:
      h0
    case 1n:
      h1
    case 2n:
      h2
    case 3n:
      h3
    case 4n:
      h4
    case 5n:
      h5
    case 6n++q:
      Empty.absurd(Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 6n+q)), lt_none(q, lj))

def six_get(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, j: Nat, +lj: Yes(Nat.is_lt(j, 6n)), +t: Yes(S.table(cs, ks, jl, ml, m2, ie, ii))) -> Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, j)):
  +t0 = {M.right(S.six(ks) && S.chain(cs, ks, jl, ml, m2, ie, ii), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 0n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)))))), t) : Yes((S.good_j(cs, ks, jl, ml, m2, ie, ii, 0n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)))))))}
  +t1 = {M.right(S.good_j(cs, ks, jl, ml, m2, ie, ii, 0n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))), t0) : Yes((S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))))}
  +t2 = {M.right(S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)))), t1) : Yes((S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)))))}
  +t3 = {M.right(S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))), t2) : Yes((S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))}
  +t4 = {M.right(S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)), t3) : Yes((S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)))}
  +t5 = {M.right(S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n), S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n), t4) : Yes(S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))}
  six_sel(cs, ks, jl, ml, m2, ie, ii, j, lj, M.left(S.good_j(cs, ks, jl, ml, m2, ie, ii, 0n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))), t0), M.left(S.good_j(cs, ks, jl, ml, m2, ie, ii, 1n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)))), t1), M.left(S.good_j(cs, ks, jl, ml, m2, ie, ii, 2n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n))), t2), M.left(S.good_j(cs, ks, jl, ml, m2, ie, ii, 3n), (S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n)), t3), M.left(S.good_j(cs, ks, jl, ml, m2, ie, ii, 4n), S.good_j(cs, ks, jl, ml, m2, ie, ii, 5n), t4), t5)

def tab_t(+v: E.Env, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, t: S.Tab(v, ks, jl, ml, m2, ie, ii)) -> Yes(S.table(FT.cells(v), ks, jl, ml, m2, ie, ii)):
  (a, b) = t
  a

def cell_pos(+v: E.Env, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +m: Nat, +lm: Yes(Nat.is_lt(m, 6n)), +c: G.Cell, +e: H.CAt(FT.cells(v), m, c)) -> Yes(S.pos(c)):
  +cs = {FT.cells(v) : +List<G.Cell>}
  pos_go(List.get(&2, G.Cell, cs, m), c, e, M.right(S.good_m(List.get(&2, K.K, ks, m), m, jl, ml, m2, ie, ii), S.pos_m(List.get(&2, G.Cell, cs, m)), six_get(cs, ks, jl, ml, m2, ie, ii, m, lm, tab_t(v, ks, jl, ml, m2, ie, ii, t))))

def link_link(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +j: Nat, +c: G.Cell, +m: Nat, +d: Game.Rot,
    +ec: H.CAt(FT.cells(v), j, c), +ek: FT.KAt(ks, j, K.Link{m, d}), +si: T.Sits(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, E.left(v), E.low(v), c), +ha: Yes(K.has([K.Link{m, d}], E.kind(v, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, k))), +sn: {FC.seen_at(v, c) == Some{B.Spot{k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}}} : Maybe<&2, B.Spot>}, +gd: S.Good(FT.cells(v), ks, jl, ml, m2, ie, ii, j, K.Link{m, d}, c)) -> LinkFine(K.Link{m, d}, x, y, to, FT.cells(v), E.left(v), E.low(v), e_of(v, ie), eto_of(v, ie)):
  +g = {E.frame(v) : G.Frame}
  +lm = {S.gd_near(FT.cells(v), ks, jl, ml, m2, ie, ii, j, K.Link{m, d}, c, gd) : Yes(Nat.is_lt(m, 6n))}
  link_l(v, ks, jl, ml, m2, ie, ii, t, b, x, y, 4n+x, 4n+y, to, m, +c2 => +e2 => cell_pos(v, ks, jl, ml, m2, ie, ii, t, m, lm, c2, e2),
    H.leads(FC.us(v), FC.tl(v), FC.tail_no(v, dr), g, E.left(v), E.low(v), b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls), m, d, lm, H.is_link(b, FC.us(v), FC.tl(v), g, E.left(v), E.low(v), 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls), k, m, d, ha)))

def link_end(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +j: Nat, +c: G.Cell,
    +ec: H.CAt(FT.cells(v), j, c), +ek: FT.KAt(ks, j, K.End{}), +si: T.Sits(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, E.left(v), E.low(v), c), +ha: Yes(K.has([K.End{}], E.kind(v, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, k))), +sn: {FC.seen_at(v, c) == Some{B.Spot{k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}}} : Maybe<&2, B.Spot>}, +gd: S.Good(FT.cells(v), ks, jl, ml, m2, ie, ii, j, K.End{}, c)) -> LinkFine(K.End{}, x, y, to, FT.cells(v), E.left(v), E.low(v), e_of(v, ie), eto_of(v, ie)):
  +cs = {FT.cells(v) : +List<G.Cell>}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +je = {C.nat_true(j, ie, S.gd_end(cs, ks, jl, ml, m2, ie, ii, j, K.End{}, c, gd)) : {j == ie : Nat}}
  %je : Yes(D.same_spot(e_of(v, _), Game.Link{x, y}) && RO.same_to(to, eto_of(v, _)))
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cs, j), Some{c}, ec) : Yes(D.same_spot(BP.move_link(F.spot_no(_), lx, ly), Game.Link{x, y}) && RO.same_to(to, eto_m(v, _)))
  +sp = {spot_fit(c, lx, ly, x, y, S.gd_pos(cs, ks, jl, ml, m2, ie, ii, j, K.End{}, c, gd), M.fst({4n+x == G.sx(E.left(v), c) : Nat}, {4n+y == G.sy(E.low(v), c) : Nat}, si), M.snd({4n+x == G.sx(E.left(v), c) : Nat}, {4n+y == G.sy(E.low(v), c) : Nat}, si)) : {Game.Link{x, y} == BP.move_link(F.spot(c), lx, ly) : Game.Link}}
  M.joined(D.same_spot(BP.move_link(F.spot(c), lx, ly), Game.Link{x, y}), RO.same_to(to, eto_m(v, Some{c})), spot_same(BP.move_link(F.spot(c), lx, ly), Game.Link{x, y}, Equal.sym(Game.Link, Game.Link{x, y}, BP.move_link(F.spot(c), lx, ly), sp)),
    (%Equal.sym(Maybe<&2, B.Spot>, FC.seen_at(v, c), Some{B.Spot{k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}}}, sn) : Yes(RO.same_to(to, to_t(List.get(&2, B.Tile, E.tiles_of(v), H.spot_k(_)))))
      %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, E.tiles_of(v), k), Some{B.Tile{b, x, y, r, i, to, ls}}, e0) : Yes(RO.same_to(to, to_t(_)))
      to_refl(to)))

def link_fine(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: S.Tab(v, ks, jl, ml, m2, ie, ii), +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e0: C.At(E.tiles_of(v), k, B.Tile{b, x, y, r, i, to, ls}), +j: Nat, +c: G.Cell, kj: K.K,
    +ec: H.CAt(FT.cells(v), j, c), +ek: FT.KAt(ks, j, kj), +si: T.Sits(B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, E.left(v), E.low(v), c), +ha: Yes(K.has([kj], E.kind(v, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}, k))), +sn: {FC.seen_at(v, c) == Some{B.Spot{k, B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}}} : Maybe<&2, B.Spot>}, +gd: S.Good(FT.cells(v), ks, jl, ml, m2, ie, ii, j, kj, c)) -> LinkFine(kj, x, y, to, FT.cells(v), E.left(v), E.low(v), e_of(v, ie), eto_of(v, ie)):
  match kj:
    case K.Inert{}:
      Unit{}
    case K.Hub{}:
      Unit{}
    case K.Gate{}:
      Unit{}
    case K.End{}:
      link_end(v, ks, n, dr, jl, ml, m2, ie, ii, t, k, b, x, y, r, i, to, ls, e0, j, c, ec, ek, si, ha, sn, gd)
    case K.Link{+m, +d}:
      link_link(v, ks, n, dr, jl, ml, m2, ie, ii, t, k, b, x, y, r, i, to, ls, e0, j, c, m, d, ec, ek, si, ha, sn, gd)
    case K.Cross{}:
      Unit{}
    case K.Tray{}:
      Unit{}
    case K.Load{+r2}:
      Unit{}
    case K.Belt{+r2}:
      Unit{}
    case K.Arm{+r2}:
      Unit{}
    case K.Unl{+c2, +s2, +x2}:
      Unit{}
    case K.Sort{+c2, +s2, +x2}:
      Unit{}
