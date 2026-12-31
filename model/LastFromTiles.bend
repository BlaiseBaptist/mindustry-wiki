import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BlockPlace.bend as BP
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCanon.bend as KK
import ./LastCarry.bend as CA
import ./LastCheck.bend as V
import ./LastFire.bend as FI
import ./LastFromPlaces.bend as H
import ./LastFromTail.bend as TL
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

# From the view of a print to its written-out plan, part 3: every tile of the print is the block of its cell, and every cell has its tile.
# v: the print on one of the ten drawings. ks: one kind for each cell.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The kinds on the cells ----

def KAt(+ks: +List<K.K>, +j: Nat, +k: K.K) -> Data:
  {List.get(&2, K.K, ks, j) == Some{k} : Maybe<&2, K.K>}

# The view has these kinds.
def Kinds(vs: +List<V.View>, ks: +List<K.K>) -> Data:
  match vs ks:
    case Nil{} Nil{}:
      Unit
    case Con{V.View{k, e, n, w, s}, r} Con{k2, q}:
      M.Both(Yes(K.has([k2], k)), Kinds(r, q))
    case Nil{} Con{k2, q}:
      Empty
    case Con{x, r} Nil{}:
      Empty

def no_kind(-k: K.K, e: {None{} == Some{k} : Maybe<&2, K.K>}) -> Empty:
  M.clash((%e : {CA.has_k(None{}) == CA.has_k(_) : Bool}
    {==}))

def KindOf(+ks: +List<K.K>, +j: Nat, +x: K.K) -> Data:
  Sigma<&2, &2, K.K, k => M.Both(KAt(ks, j, k), Yes(K.has([k], x)))>

def kind_of(vs: +List<V.View>, ks: +List<K.K>, j: Nat, +x: K.K, +h: Kinds(vs, ks), +e: CA.Is(vs, j, x)) -> KindOf(ks, j, x):
  match vs ks j:
    case Nil{} Nil{} j:
      Empty.absurd(KindOf(Nil{}, j, x), no_kind(x, e))
    case Nil{} Con{k2, q} j:
      Empty.absurd(KindOf(k2 <> q, j, x), no_kind(x, e))
    case Con{y, r} Nil{} j:
      Empty.absurd(KindOf(Nil{}, j, x), h)
    case Con{V.View{+k, +pe, +pn, +pw, +ps}, +r} Con{+k2, +q} 0n:
      (k2, ({==}, (%CA.some_k(k, x, e) : Yes(K.has([k2], _))
        M.fst(Yes(K.has([k2], k)), Kinds(r, q), h))))
    case Con{V.View{+k, +pe, +pn, +pw, +ps}, +r} Con{+k2, +q} 1n+i:
      kind_of(r, q, i, x, M.snd(Yes(K.has([k2], k)), Kinds(r, q), h), e)

# ---- What a found tile covers ----

def CoverAt(m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat) -> Data:
  match m:
    case None{}:
      Unit
    case Some{B.Spot{k, t}}:
      Yes(B.covers(t, x, y))

def cover_go(c: Bool, +k: Nat, +t: B.Tile, m: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, +e: {B.covers(t, x, y) == c : Bool}, +h: CoverAt(m, x, y)) -> CoverAt(B.hit(c, k, t, _ => m), x, y):
  match c:
    case True{}:
      e
    case False{}:
      h

def find_cover(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> CoverAt(B.find(ts, k, x, y), x, y):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      cover_go(B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), x, y, {==}, find_cover(r, 1n+k, x, y))

def eq_refl(a: Nat) -> Yes(Nat.is_eq(a, a)):
  match a:
    case 0n:
      {==}
    case 1n+p:
      eq_refl(p)

def no_one(p: Nat, +h: Yes(M.inside(1n+p, 0n, 1n))) -> Empty:
  match p:
    case 0n:
      M.clash(h)
    case 1n+q:
      M.clash(h)

# A block of size 1 covers its own place only.
def one_in(u: Nat, x: Nat, +h: Yes(M.inside(u, x, 1n))) -> {x == u : Nat}:
  match u x:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({1n+q == 0n : Nat}, M.clash(h))
    case 1n+p 0n:
      Empty.absurd({0n == 1n+p : Nat}, no_one(p, h))
    case 1n++p 1n++q:
      Equal.cong(Nat, Nat, n => 1n+n, q, p, one_in(p, q, h))

def one_covers(t: B.Tile, +lx: Nat, +ly: Nat, +c: G.Cell, +z: {B.size(B.block_of(t)) == 1n : Nat}, +h: Yes(B.covers(t, G.sx(lx, c), G.sy(ly, c)))) -> T.Sits(t, lx, ly, c):
  match t:
    case B.Tile{+b, +x, +y, r, i, to, ls}:
      +g = {(%z : Yes(M.inside(G.sx(lx, c), x, _) && M.inside(G.sy(ly, c), y, _))
        h) : Yes(M.inside(G.sx(lx, c), x, 1n) && M.inside(G.sy(ly, c), y, 1n))}
      (one_in(G.sx(lx, c), x, M.left(M.inside(G.sx(lx, c), x, 1n), M.inside(G.sy(ly, c), y, 1n), g)), one_in(G.sy(ly, c), y, M.right(M.inside(G.sx(lx, c), x, 1n), M.inside(G.sy(ly, c), y, 1n), g)))

# ---- The table of a drawing ----

def cell_is(m: Maybe<&2, G.Cell>, c: G.Cell) -> Bool:
  match m c:
    case None{} c:
      False{}
    case Some{G.Cell{i, j}} G.Cell{a, b}:
      Nat.is_eq(i, a) && Nat.is_eq(j, b)

def cell_true(m: Maybe<&2, G.Cell>, c: G.Cell, +h: Yes(cell_is(m, c))) -> {m == Some{c} : Maybe<&2, G.Cell>}:
  match m c:
    case None{} +c:
      Empty.absurd({None{} == Some{c} : Maybe<&2, G.Cell>}, M.clash(h))
    case Some{G.Cell{+i, +j}} G.Cell{+a, +b}:
      %C.nat_true(i, a, M.left(Nat.is_eq(i, a), Nat.is_eq(j, b), h)) : {Some{G.Cell{i, j}} == Some{G.Cell{_, b}} : Maybe<&2, G.Cell>}
      %C.nat_true(j, b, M.right(Nat.is_eq(i, a), Nat.is_eq(j, b), h)) : {Some{G.Cell{i, j}} == Some{G.Cell{i, _}} : Maybe<&2, G.Cell>}
      {==}

# The first of the tiles of a seat for a distributor that isn't one of the kind Hub.
def not_hub(m: Maybe<&2, K.K>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      Bool.not(K.same_code(K.code(k), K.code(K.Hub{})))

def some_not_hub(js: +List<Nat>, +ks: +List<K.K>) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{j, r}:
      not_hub(List.get(&2, K.K, ks, j)) || some_not_hub(r, ks)

def seat_fine(p: G.Seat, +cs: +List<G.Cell>, +ks: +List<K.K>) -> Bool:
  match p:
    case G.Seat{0n, c, js}:
      False{}
    case G.Seat{1n, c, Nil{}}:
      False{}
    case G.Seat{1n, c, Con{j, r}}:
      cell_is(List.get(&2, G.Cell, cs, j), c)
    case G.Seat{2n, c, js}:
      some_not_hub(js, ks)
    case G.Seat{3n+n, c, js}:
      False{}

def seats_fine(ps: +List<G.Seat>, +cs: +List<G.Cell>, +ks: +List<K.K>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      seat_fine(p, cs, ks) && seats_fine(r, cs, ks)

def fine_at(ps: +List<G.Seat>, s: Nat, +p: G.Seat, +cs: +List<G.Cell>, +ks: +List<K.K>, h: E.SeatNo(ps, s, p), +f: Yes(seats_fine(ps, cs, ks))) -> Yes(seat_fine(p, cs, ks)):
  match ps s:
    case Nil{} s:
      Empty.absurd(Yes(seat_fine(p, cs, ks)), h)
    case Con{+q, +r} 0n:
      %h : Yes(seat_fine(_, cs, ks))
      M.left(seat_fine(q, cs, ks), seats_fine(r, cs, ks), f)
    case Con{+q, +r} 1n+i:
      fine_at(r, i, p, cs, ks, h, M.right(seat_fine(q, cs, ks), seats_fine(r, cs, ks), f))

# ---- What is known of the print ----

def cells(+v: E.Env) -> +List<G.Cell>:
  G.cells_of(E.frame(v))

def Known(+v: E.Env, +ks: +List<K.K>) -> Data:
  M.Both(E.Facts(v), M.Both(PD.Laid(v), M.Both(Kinds(E.view(v), ks), Yes(seats_fine(G.seats_of(E.frame(v)), cells(v), ks)))))

def n_facts(+v: E.Env, +ks: +List<K.K>, n: Known(v, ks)) -> E.Facts(v):
  (a, r) = n
  a

def n_laid(+v: E.Env, +ks: +List<K.K>, n: Known(v, ks)) -> PD.Laid(v):
  (a, r) = n
  (b, r2) = r
  b

def n_kinds(+v: E.Env, +ks: +List<K.K>, n: Known(v, ks)) -> Kinds(E.view(v), ks):
  (a, r) = n
  (b, r2) = r
  (c, d) = r2
  c

def n_fine(+v: E.Env, +ks: +List<K.K>, n: Known(v, ks)) -> Yes(seats_fine(G.seats_of(E.frame(v)), cells(v), ks)):
  (a, r) = n
  (b, r2) = r
  (c, d) = r2
  d

# Tile k of the site, the print's own tile t, stands on cell c, number j, of kind kj.
def On(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +j: Nat, +c: G.Cell, +kj: K.K) -> Data:
  M.Both(H.CAt(cells(v), j, c), M.Both(KAt(ks, j, kj), M.Both(T.Sits(t, E.left(v), E.low(v), c), M.Both(Yes(K.has([kj], E.kind(v, t, k))), {B.size(B.block_of(t)) == 1n : Nat}))))

def OnCell(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile) -> Type:
  &j:Nat -> (&c:G.Cell -> (&kj:K.K -> On(v, ks, k, t, j, c, kj)))

# ---- From the seat to the cell ----

def not_two(+s: Nat, +e: {s == 2n : Nat}, +h: {Nat.is_eq(s, 2n) == False{} : Bool}) -> Empty:
  M.clash(Equal.trans(Bool, False{}, Nat.is_eq(s, 2n), True{}, Equal.sym(Bool, Nat.is_eq(s, 2n), False{}, h), (%Equal.sym(Nat, s, 2n, e) : {Nat.is_eq(_, 2n) == True{} : Bool}
    {==})))

# A block of size 2 that is no smelter is a distributor.
def two_hub(b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +no: {W.is_oven(b) == False{} : Bool}, +z: {B.size(b) == 2n : Nat}) ->
    {W.kind(B.Tile{b, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}:
  match b:
    case B.Smelter{}:
      Empty.absurd({W.kind(B.Tile{B.Smelter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case B.Node{}:
      Empty.absurd({W.kind(B.Tile{B.Node{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Node{}), z, {==}))
    case B.Conveyor{}:
      Empty.absurd({W.kind(B.Tile{B.Conveyor{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Conveyor{}), z, {==}))
    case B.Titanium{}:
      Empty.absurd({W.kind(B.Tile{B.Titanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Titanium{}), z, {==}))
    case B.Armored{}:
      Empty.absurd({W.kind(B.Tile{B.Armored{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Armored{}), z, {==}))
    case B.Plastanium{}:
      Empty.absurd({W.kind(B.Tile{B.Plastanium{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Plastanium{}), z, {==}))
    case B.Junction{}:
      Empty.absurd({W.kind(B.Tile{B.Junction{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Junction{}), z, {==}))
    case B.Bridge{}:
      Empty.absurd({W.kind(B.Tile{B.Bridge{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Bridge{}), z, {==}))
    case B.Phase{}:
      Empty.absurd({W.kind(B.Tile{B.Phase{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Phase{}), z, {==}))
    case B.Sorter{}:
      Empty.absurd({W.kind(B.Tile{B.Sorter{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Sorter{}), z, {==}))
    case B.Inverted{}:
      Empty.absurd({W.kind(B.Tile{B.Inverted{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Inverted{}), z, {==}))
    case B.Router{}:
      Empty.absurd({W.kind(B.Tile{B.Router{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Router{}), z, {==}))
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      Empty.absurd({W.kind(B.Tile{B.Overflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Overflow{}), z, {==}))
    case B.Underflow{}:
      Empty.absurd({W.kind(B.Tile{B.Underflow{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Underflow{}), z, {==}))
    case B.Unloader{}:
      Empty.absurd({W.kind(B.Tile{B.Unloader{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Unloader{}), z, {==}))
    case B.Driver{}:
      Empty.absurd({W.kind(B.Tile{B.Driver{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Driver{}), z, {==}))
    case B.Void{}:
      Empty.absurd({W.kind(B.Tile{B.Void{}, x, y, r, i, to, ls}, k, g, lx, ly, ts, n) == K.Hub{} : K.K}, not_two(B.size(B.Void{}), z, {==}))

def two_hub_t(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +z: {B.size(B.block_of(t)) == 2n : Nat}) -> {W.kind(t, k, g, lx, ly, ts, n) == K.Hub{} : K.K}:
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      two_hub(b, x, y, r, i, to, ls, k, g, lx, ly, ts, n, no, z)

def hub_no(+k: K.K, +m: Maybe<&2, K.K>, +e: {m == Some{k} : Maybe<&2, K.K>}, +h: Yes(K.has([k], K.Hub{})), +y: Yes(not_hub(m))) -> Empty:
  +c = {K.same_code(K.code(k), K.code(K.Hub{})) : Bool}
  +y2 = {(%e : Yes(not_hub(_))
    y) : Yes(Bool.not(c))}
  C.or_do(c, False{}, Empty, h, +z => D.both_ways(c, y2, z), +z => M.clash(z))

def hub_no_of(+ks: +List<K.K>, +j: Nat, k: KindOf(ks, j, K.Hub{}), +y: Yes(not_hub(List.get(&2, K.K, ks, j)))) -> Empty:
  (+k0, h) = k
  (+e, +g) = h
  hub_no(k0, List.get(&2, K.K, ks, j), e, g, y)

def all_hub(js: +List<Nat>, +vs: +List<V.View>, +ks: +List<K.K>, +kn: Kinds(vs, ks), a: CA.Are(js, vs, K.Hub{}), +y: Yes(some_not_hub(js, ks))) -> Empty:
  match js:
    case Nil{}:
      M.clash(y)
    case Con{+j, +r}:
      (+i, +a2) = a
      C.or_do(not_hub(List.get(&2, K.K, ks, j)), some_not_hub(r, ks), Empty, y, +z => hub_no_of(ks, j, kind_of(vs, ks, j, K.Hub{}, kn, i), z), +z => all_hub(r, vs, ks, kn, a2, z))

def on_with(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, +j: Nat, +c: G.Cell, +ec: Yes(cell_is(List.get(&2, G.Cell, cells(v), j), c)), +s: T.Sits(t, E.left(v), E.low(v), c), +z: {B.size(B.block_of(t)) == 1n : Nat}, h: KindOf(ks, j, E.kind(v, t, k))) -> OnCell(v, ks, k, t):
  (+kj, h2) = h
  (+a, +b) = h2
  (j, (c, (kj, (cell_true(List.get(&2, G.Cell, cells(v), j), c, ec), (a, (s, (b, z)))))))

def on_seat(+v: E.Env, +ks: +List<K.K>, +k: Nat, +t: B.Tile, p: G.Seat, +kn: Kinds(E.view(v), ks), +f: Yes(seat_fine(p, cells(v), ks)), +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +s: T.Sits(t, E.left(v), E.low(v), G.at_of(p)), +z: {B.size(B.block_of(t)) == G.size_of(p) : Nat},
    a: CA.Are(G.js_of(p), E.view(v), E.kind(v, t, k))) -> OnCell(v, ks, k, t):
  match p:
    case G.Seat{0n, c, js}:
      Empty.absurd(OnCell(v, ks, k, t), M.clash(f))
    case G.Seat{1n, c, Nil{}}:
      Empty.absurd(OnCell(v, ks, k, t), M.clash(f))
    case G.Seat{1n, +c, Con{+j, r}}:
      (+i, a2) = a
      on_with(v, ks, k, t, j, c, f, s, z, kind_of(E.view(v), ks, j, E.kind(v, t, k), kn, i))
    case G.Seat{2n, c, +js}:
      Empty.absurd(OnCell(v, ks, k, t), all_hub(js, E.view(v), ks, kn, {%two_hub_t(t, k, E.frame(v), E.left(v), E.low(v), E.site(v), E.own(v), no, z) : CA.Are(js, E.view(v), _)
        a : CA.Are(js, E.view(v), K.Hub{})}, f))
    case G.Seat{3n+n, c, js}:
      Empty.absurd(OnCell(v, ks, k, t), M.clash(f))

def seat_no(+v: E.Env, +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, h: E.Seated(v, k, t, s, p)) -> E.SeatNo(G.seats_of(E.frame(v)), s, p):
  (a, r) = h
  (b, r2) = r
  (c, r3) = r2
  (d, r4) = r3
  (e, r5) = r4
  (f, g) = r5
  g

def fired_oven(+v: E.Env, +k: Nat, +t: B.Tile, +q: Nat, +c: G.Cell, h: FI.Fired(v, k, t, q, c)) -> {W.is_oven(B.block_of(t)) == True{} : Bool}:
  (a, r) = h
  (b, r2) = r
  (d, r3) = r2
  d

def outer_lt(+v: E.Env, +k: Nat, +t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, h: X.Outer(v, k, t, b, x, y, s, l, u, z, q)) -> {Nat.is_lt(k, E.own(v)) == False{} : Bool}:
  (a, r) = h
  (d, r2) = r
  d

# An own block that is neither smelter nor item void stands on a cell.
def on_found(+v: E.Env, +ks: +List<K.K>, +n: Known(v, ks), +k: Nat, +t: B.Tile, +s: Nat, +p: G.Seat, +h: E.Seated(v, k, t, s, p)) -> OnCell(v, ks, k, t):
  on_seat(v, ks, k, t, p, n_kinds(v, ks, n), fine_at(G.seats_of(E.frame(v)), s, p, cells(v), ks, seat_no(v, k, t, s, p, h), n_fine(v, ks, n)), E.s_no(v, k, t, s, p, h), E.s_sits(v, k, t, s, p, h), E.s_size(v, k, t, s, p, h), E.are_of(v, n_facts(v, ks, n), k, t, s, p, h))

def oven_no(b: Bool, +n: {b == False{} : Bool}, +y: {b == True{} : Bool}) -> Empty:
  M.clash(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, n), y))

def on_go(+v: E.Env, +ks: +List<K.K>, +n: Known(v, ks), +k: Nat, +t: B.Tile, +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, f: PD.Found(v, k, t), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}, +lt: Yes(Nat.is_lt(k, E.own(v)))) -> OnCell(v, ks, k, t):
  (w, h) = f
  match w:
    case X.Sit{+s, +p}:
      on_found(v, ks, n, k, t, s, p, h)
    case X.Oven{+q, +c}:
      Empty.absurd(OnCell(v, ks, k, t), oven_no(W.is_oven(B.block_of(t)), no, fired_oven(v, k, t, q, c, h)))
    case X.Out{+b, +x, +y, +s, +l, +u, +z, +q}:
      Empty.absurd(OnCell(v, ks, k, t), oven_no(Nat.is_lt(k, E.own(v)), outer_lt(v, k, t, b, x, y, s, l, u, z, q, h), lt))

def on_cell(+v: E.Env, +ks: +List<K.K>, +n: Known(v, ks), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: Yes(Nat.is_lt(k, E.own(v))), +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> OnCell(v, ks, k, t):
  on_go(v, ks, n, k, t, no, PD.own_found(v, n_laid(v, ks, n), k, t, e, lt, nv), nv, lt)
