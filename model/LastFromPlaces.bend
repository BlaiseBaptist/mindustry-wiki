import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCanon.bend as KK
import ./LastCarry.bend as CA
import ./LastCheck.bend as V
import ./LastFromView.bend as F
import ./LastPairs.bend as Q
import ./LastPlace.bend as G
import ./LastSorted.bend as D
import ./LastStand.bend as T
import ./LastView.bend as W
import ./Machine.bend as M

# From the view of a print to its written-out plan, part 2: where the link of a phase conveyor leads.
# us: the print's own tiles. tl: the tiles outside, none of them a bridge.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def St(us: +List<B.Tile>, tl: +List<B.Tile>) -> +List<B.Tile>:
  List.append(&2, B.Tile, us, tl)

# ---- Looking up ----

def Got(+ts: +List<B.Tile>, +k0: Nat, +k: Nat, +q: B.Tile) -> Type:
  &i:Nat -> M.Both({k == Nat.add(k0, i) : Nat}, C.At(ts, i, q))

def got_more(+t: B.Tile, +r: +List<B.Tile>, +k0: Nat, +k: Nat, +q: B.Tile, h: Got(r, 1n+k0, k, q)) -> Got(t <> r, k0, k, q):
  (+i, h2) = h
  (+e, +a) = h2
  (1n+i, (Equal.trans(Nat, k, 1n+Nat.add(k0, i), Nat.add(k0, 1n+i), e, Equal.sym(Nat, Nat.add(k0, 1n+i), 1n+Nat.add(k0, i), A.add_succ(k0, i))), a))

def spot_k(m: Maybe<&2, B.Spot>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{B.Spot{k, t}}:
      k

def spot_t(m: Maybe<&2, B.Spot>, d: B.Tile) -> B.Tile:
  match m:
    case None{}:
      d
    case Some{B.Spot{k, t}}:
      t

def got_here(+k0: Nat, +t: B.Tile, +r: +List<B.Tile>, +k: Nat, +q: B.Tile, +e: {Some{B.Spot{k0, t}} == Some{B.Spot{k, q}} : Maybe<&2, B.Spot>}) -> Got(t <> r, k0, k, q):
  +h = {Equal.cong(Maybe<&2, B.Spot>, Nat, z => spot_k(z), Some{B.Spot{k0, t}}, Some{B.Spot{k, q}}, e) : {k0 == k : Nat}}
  (0n, (Equal.trans(Nat, k, k0, Nat.add(k0, 0n), Equal.sym(Nat, k0, k, h), Equal.sym(Nat, Nat.add(k0, 0n), k0, A.add_zero(k0))),
    Equal.cong(B.Tile, Maybe<&2, B.Tile>, z => Some{z}, t, q, Equal.cong(Maybe<&2, B.Spot>, B.Tile, z => spot_t(z, t), Some{B.Spot{k0, t}}, Some{B.Spot{k, q}}, e))))

def got_go(c: Bool, +t: B.Tile, +r: +List<B.Tile>, +k0: Nat, +x: Nat, +y: Nat, +k: Nat, +q: B.Tile, +e: {B.hit(c, k0, t, _ => B.find(r, 1n+k0, x, y)) == Some{B.Spot{k, q}} : Maybe<&2, B.Spot>},
    more: @+z:{B.find(r, 1n+k0, x, y) == Some{B.Spot{k, q}} : Maybe<&2, B.Spot>} -> Got(r, 1n+k0, k, q)) -> Got(t <> r, k0, k, q):
  match c:
    case True{}:
      got_here(k0, t, r, k, q, e)
    case False{}:
      got_more(t, r, k0, k, q, more(e))

def some_spot(m: Maybe<&2, B.Spot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{s}:
      True{}

# What is found is on the list.
def got(ts: +List<B.Tile>, +k0: Nat, +x: Nat, +y: Nat, +k: Nat, +q: B.Tile, +e: {B.find(ts, k0, x, y) == Some{B.Spot{k, q}} : Maybe<&2, B.Spot>}) -> Got(ts, k0, k, q):
  match ts:
    case Nil{}:
      Empty.absurd(Got(Nil{}, k0, k, q), M.clash(Equal.cong(Maybe<&2, B.Spot>, Bool, z => some_spot(z), None{}, Some{B.Spot{k, q}}, e)))
    case Con{+t, +r}:
      got_go(B.covers(t, x, y), t, r, k0, x, y, k, q, e, +z => got(r, 1n+k0, x, y, k, q, z))

def got_at(+ts: +List<B.Tile>, +k: Nat, +q: B.Tile, h: Got(ts, 0n, k, q)) -> C.At(ts, k, q):
  (+i, h2) = h
  (+e, +a) = h2
  %Equal.sym(Nat, k, i, e) : C.At(ts, _, q)
  a

def bare_no(tl: +List<B.Tile>, k: Nat, +q: B.Tile, +bt: Yes(Q.bare(tl)), +e: C.At(tl, k, q), +br: Yes(KK.bridges(B.block_of(q)))) -> Empty:
  match tl k:
    case Nil{} 0n:
      C.no_some(q, e)
    case Nil{} 1n+j:
      C.no_some(q, e)
    case Con{+t, +r} 0n:
      D.both_ways(KK.bridges(B.block_of(q)), (%C.some_eq(t, q, e) : Yes(Bool.not(KK.bridges(B.block_of(_))))
        M.left(Bool.not(KK.bridges(B.block_of(t))), Q.bare(r), bt)), br)
    case Con{+t, +r} 1n+j:
      bare_no(r, j, q, M.right(Bool.not(KK.bridges(B.block_of(t))), Q.bare(r), bt), e, br)

# A bridge on the whole list is one of the print's own.
def own_at(us: +List<B.Tile>, +tl: +List<B.Tile>, k: Nat, +q: B.Tile, +bt: Yes(Q.bare(tl)), +e: C.At(St(us, tl), k, q), +br: Yes(KK.bridges(B.block_of(q)))) -> C.At(us, k, q):
  match us k:
    case Nil{} k:
      Empty.absurd(C.At(Nil{}, k, q), bare_no(tl, k, q, bt, e, br))
    case Con{t, r} 0n:
      e
    case Con{t, +r} 1n+j:
      own_at(r, tl, j, q, bt, e, br)

# ---- Cells by their number ----

def CAt(+cs: +List<G.Cell>, +j: Nat, +c: G.Cell) -> Data:
  {List.get(&2, G.Cell, cs, j) == Some{c} : Maybe<&2, G.Cell>}

def CellOf(+cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +k0: Nat, +m: Nat) -> Type:
  &i:Nat -> (&c:G.Cell -> M.Both({m == Nat.add(k0, i) : Nat}, M.Both(CAt(cs, i, c), M.Both({x == G.sx(lx, c) : Nat}, {y == G.sy(ly, c) : Nat}))))

def cell_more(+c0: G.Cell, +r: +List<G.Cell>, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +k0: Nat, +m: Nat, h: CellOf(r, lx, ly, x, y, 1n+k0, m)) -> CellOf(c0 <> r, lx, ly, x, y, k0, m):
  (+i, h2) = h
  (+c, h3) = h2
  (+e, +a) = h3
  (1n+i, (c, (Equal.trans(Nat, m, 1n+Nat.add(k0, i), Nat.add(k0, 1n+i), e, Equal.sym(Nat, Nat.add(k0, 1n+i), 1n+Nat.add(k0, i), A.add_succ(k0, i))), a)))

def cell_go(b: Bool, +c: G.Cell, +r: +List<G.Cell>, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +k0: Nat, +m: Nat, +eb: {Nat.is_eq(x, G.sx(lx, c)) && Nat.is_eq(y, G.sy(ly, c)) == b : Bool}, +e: {G.num_or(b, k0, G.cell_no(r, lx, ly, x, y, 1n+k0)) == m : Nat},
    more: @+z:{G.cell_no(r, lx, ly, x, y, 1n+k0) == m : Nat} -> CellOf(r, lx, ly, x, y, 1n+k0, m)) -> CellOf(c <> r, lx, ly, x, y, k0, m):
  match b:
    case True{}:
      (0n, (c, (Equal.trans(Nat, m, k0, Nat.add(k0, 0n), Equal.sym(Nat, k0, m, e), Equal.sym(Nat, Nat.add(k0, 0n), k0, A.add_zero(k0))), ({==}, (C.nat_true(x, G.sx(lx, c), M.left(Nat.is_eq(x, G.sx(lx, c)), Nat.is_eq(y, G.sy(ly, c)), eb)),
        C.nat_true(y, G.sy(ly, c), M.right(Nat.is_eq(x, G.sx(lx, c)), Nat.is_eq(y, G.sy(ly, c)), eb)))))))
    case False{}:
      cell_more(c, r, lx, ly, x, y, k0, m, more(e))

def cell_of(cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +k0: Nat, +m: Nat, +e: {G.cell_no(cs, lx, ly, x, y, k0) == m : Nat}, +lt: Yes(Nat.is_lt(m, 9n))) -> CellOf(cs, lx, ly, x, y, k0, m):
  match cs:
    case Nil{}:
      Empty.absurd(CellOf(Nil{}, lx, ly, x, y, k0, m), M.clash((%Equal.sym(Nat, 9n, m, e) : Yes(Nat.is_lt(_, 9n))
        lt)))
    case Con{+c, +r}:
      cell_go(Nat.is_eq(x, G.sx(lx, c)) && Nat.is_eq(y, G.sy(ly, c)), c, r, lx, ly, x, y, k0, m, {==}, e, +z => cell_of(r, lx, ly, x, y, 1n+k0, m, z, lt))

# ---- Where a link leads ----

# What Blocks.link_hit asks of the tile q at tx, ty.
def hits(+b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, q: B.Tile) -> Bool:
  match q:
    case B.Tile{qb, qx, qy, r, i, qto, ls}:
      B.same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qto, x, y)))))))

def Hit(+ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +k: Nat) -> Type:
  &tx:Nat -> (&ty:Nat -> (&q:B.Tile -> M.Both({to == Some{Game.Link{tx, ty}} : Maybe<&2, Game.Link>}, M.Both(C.At(ts, k, q), Yes(hits(b, x, y, tx, ty, q))))))

def way_k(m: Maybe<&2, B.Way>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{B.Way{k, d}}:
      k

def some_way(m: Maybe<&2, B.Way>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{w}:
      True{}

def was_yes(c: Bool, +w: B.Way, +z: B.Way, +e: {B.way_or(c, w) == Some{z} : Maybe<&2, B.Way>}) -> M.Both(Yes(c), {way_k(Some{w}) == way_k(Some{z}) : Nat}):
  match c:
    case True{}:
      ({==}, Equal.cong(Maybe<&2, B.Way>, Nat, u => way_k(u), Some{w}, Some{z}, e))
    case False{}:
      Empty.absurd(M.Both(Yes(False{}), {way_k(Some{w}) == way_k(Some{z}) : Nat}), M.clash(Equal.cong(Maybe<&2, B.Way>, Bool, u => some_way(u), None{}, Some{z}, e)))

def hit_go(m: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +k: Nat, +d: Game.Rot, +em: {B.find(ts, 0n, tx, ty) == m : Maybe<&2, B.Spot>}, +e: {B.link_hit(m, b, x, y, tx, ty) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> Hit(ts, b, x, y, Some{Game.Link{tx, ty}}, k):
  match m:
    case None{}:
      Empty.absurd(Hit(ts, b, x, y, Some{Game.Link{tx, ty}}, k), M.clash(Equal.cong(Maybe<&2, B.Way>, Bool, u => some_way(u), None{}, Some{B.Way{k, d}}, e)))
    case Some{B.Spot{+i, B.Tile{+qb, +qx, +qy, +r, +s, +qto, +ls}}}:
      +q = {B.Tile{qb, qx, qy, r, s, qto, ls} : B.Tile}
      +h = {was_yes(hits(b, x, y, tx, ty, q), B.Way{i, B.link_dir(x, y, tx, ty)}, B.Way{k, d}, e) : M.Both(Yes(hits(b, x, y, tx, ty, q)), {i == k : Nat})}
      (tx, (ty, (q, ({==}, ((%M.snd(Yes(hits(b, x, y, tx, ty, q)), {i == k : Nat}, h) : C.At(ts, _, q)
        got_at(ts, i, q, got(ts, 0n, tx, ty, i, q, em))), M.fst(Yes(hits(b, x, y, tx, ty, q)), {i == k : Nat}, h))))))

def hit_of(+ts: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Nat, +d: Game.Rot, +e: {B.link_way(ts, B.Tile{b, x, y, r, i, to, ls}) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> Hit(ts, b, x, y, to, k):
  match to:
    case None{}:
      Empty.absurd(Hit(ts, b, x, y, None{}, k), M.clash(Equal.cong(Maybe<&2, B.Way>, Bool, u => some_way(u), None{}, Some{B.Way{k, d}}, e)))
    case Some{Game.Link{+tx, +ty}}:
      hit_go(B.find(ts, 0n, tx, ty), ts, b, x, y, tx, ty, k, d, {==}, e)

# The link of a tile of kind Link m leads to the cell number m, where a tile of the print stands.
def Leads(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat) -> Type:
  &k:Nat -> (&q:B.Tile -> (&c:G.Cell -> M.Both(CAt(cs, m, c), M.Both({to == Some{Game.Link{G.sx(lx, c), G.sy(ly, c)}} : Maybe<&2, Game.Link>}, M.Both(C.At(us, k, q), M.Both(T.Sits(q, lx, ly, c), Yes(hits(b, x, y, G.sx(lx, c), G.sy(ly, c), q))))))))

# ---- A tile of kind Link ----

def kind(+us: +List<B.Tile>, +tl: +List<B.Tile>, +g: G.Frame, +lx: Nat, +ly: Nat, +t: B.Tile, +kk: Nat) -> K.K:
  W.kind(t, kk, g, lx, ly, St(us, tl), B.tlen(us))

def Linked(+us: +List<B.Tile>, +tl: +List<B.Tile>, +g: G.Frame, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +m: Nat, +d: Game.Rot) -> Type:
  &w:B.Way -> M.Both(Yes(KK.bridges(b)), M.Both({B.link_way(St(us, tl), B.Tile{b, x, y, r, i, to, ls}) == Some{w} : Maybe<&2, B.Way>}, Yes(K.has([K.Link{m, d}], W.link_kind(Some{w}, g, lx, ly, St(us, tl), B.tlen(us))))))

def linked_go(m0: Maybe<&2, B.Way>, +us: +List<B.Tile>, +tl: +List<B.Tile>, +g: G.Frame, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +m: Nat, +d: Game.Rot, +br: Yes(KK.bridges(b)),
    +e: {B.link_way(St(us, tl), B.Tile{b, x, y, r, i, to, ls}) == m0 : Maybe<&2, B.Way>}, +h: Yes(K.has([K.Link{m, d}], W.link_kind(m0, g, lx, ly, St(us, tl), B.tlen(us))))) -> Linked(us, tl, g, lx, ly, b, x, y, r, i, to, ls, m, d):
  match m0:
    case None{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, b, x, y, r, i, to, ls, m, d), M.clash(h))
    case Some{+w}:
      (w, (br, (e, h)))

def is_link(b: B.Block, +us: +List<B.Tile>, +tl: +List<B.Tile>, +g: G.Frame, +lx: Nat, +ly: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +m: Nat, +d: Game.Rot,
    +h: Yes(K.has([K.Link{m, d}], kind(us, tl, g, lx, ly, B.Tile{b, x, y, r, i, to, ls}, kk)))) -> Linked(us, tl, g, lx, ly, b, x, y, r, i, to, ls, m, d):
  match b:
    case B.Smelter{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Smelter{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Node{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Node{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Conveyor{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Conveyor{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Titanium{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Armored{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Armored{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Plastanium{}, x, y, r, i, to, ls, m, d), F.no_tray(CL.loads_xy(B.docks_of(B.docks(St(us, tl), Nil{})), St(us, tl), x, y), G.tn(G.turn_of(g), r), K.Link{m, d}, {==}, h))
    case B.Junction{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Junction{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Bridge{}:
      linked_go(B.link_way(St(us, tl), B.Tile{B.Bridge{}, x, y, r, i, to, ls}), us, tl, g, lx, ly, B.Bridge{}, x, y, r, i, to, ls, m, d, {==}, {==}, h)
    case B.Phase{}:
      linked_go(B.link_way(St(us, tl), B.Tile{B.Phase{}, x, y, r, i, to, ls}), us, tl, g, lx, ly, B.Phase{}, x, y, r, i, to, ls, m, d, {==}, {==}, h)
    case B.Sorter{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Sorter{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Inverted{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Inverted{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Router{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Router{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Distributor{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Overflow{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Overflow{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Underflow{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Underflow{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Unloader{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Unloader{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Driver{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Driver{}, x, y, r, i, to, ls, m, d), M.clash(h))
    case B.Void{}:
      Empty.absurd(Linked(us, tl, g, lx, ly, B.Void{}, x, y, r, i, to, ls, m, d), M.clash(h))

def code_no(+m: Nat, +n: Nat, +d: Game.Rot, +e: Game.Rot, +h: Yes(K.has([K.Link{m, d}], K.Link{n, e}))) -> {m == n : Nat}:
  +p = {Nat.is_eq(K.rot_code(d), K.rot_code(e)) : Bool}
  +q = {Nat.is_eq(m, n) : Bool}
  C.nat_true(m, n, M.left(q, True{}, M.right(p, q && True{}, C.or_do(p && (q && True{}), False{}, Yes(p && (q && True{})), h, z => z, z => Empty.absurd(Yes(p && (q && True{})), M.clash(z))))))

def span_two(+a: B.Block, b: B.Block, +h: Yes(B.same_span(a, b))) -> Yes(KK.bridges(b)):
  match a b:
    case B.Smelter{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Smelter{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Smelter{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Smelter{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Smelter{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Smelter{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Smelter{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Smelter{} B.Bridge{}:
      {==}
    case B.Smelter{} B.Phase{}:
      {==}
    case B.Smelter{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Smelter{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Smelter{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Smelter{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Smelter{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Smelter{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Smelter{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Smelter{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Smelter{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Node{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Node{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Node{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Node{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Node{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Node{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Node{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Node{} B.Bridge{}:
      {==}
    case B.Node{} B.Phase{}:
      {==}
    case B.Node{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Node{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Node{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Node{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Node{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Node{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Node{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Node{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Node{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Conveyor{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Conveyor{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Conveyor{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Conveyor{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Conveyor{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Conveyor{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Conveyor{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Conveyor{} B.Bridge{}:
      {==}
    case B.Conveyor{} B.Phase{}:
      {==}
    case B.Conveyor{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Conveyor{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Conveyor{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Conveyor{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Conveyor{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Conveyor{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Conveyor{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Conveyor{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Conveyor{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Titanium{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Titanium{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Titanium{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Titanium{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Titanium{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Titanium{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Titanium{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Titanium{} B.Bridge{}:
      {==}
    case B.Titanium{} B.Phase{}:
      {==}
    case B.Titanium{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Titanium{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Titanium{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Titanium{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Titanium{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Titanium{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Titanium{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Titanium{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Titanium{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Armored{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Armored{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Armored{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Armored{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Armored{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Armored{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Armored{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Armored{} B.Bridge{}:
      {==}
    case B.Armored{} B.Phase{}:
      {==}
    case B.Armored{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Armored{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Armored{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Armored{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Armored{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Armored{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Armored{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Armored{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Armored{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Plastanium{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Plastanium{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Plastanium{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Plastanium{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Plastanium{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Plastanium{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Plastanium{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Plastanium{} B.Bridge{}:
      {==}
    case B.Plastanium{} B.Phase{}:
      {==}
    case B.Plastanium{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Plastanium{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Plastanium{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Plastanium{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Plastanium{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Plastanium{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Plastanium{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Plastanium{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Plastanium{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Junction{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Junction{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Junction{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Junction{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Junction{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Junction{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Junction{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Junction{} B.Bridge{}:
      {==}
    case B.Junction{} B.Phase{}:
      {==}
    case B.Junction{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Junction{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Junction{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Junction{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Junction{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Junction{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Junction{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Junction{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Junction{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Bridge{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Bridge{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Bridge{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Bridge{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Bridge{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Bridge{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Bridge{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Bridge{} B.Bridge{}:
      {==}
    case B.Bridge{} B.Phase{}:
      {==}
    case B.Bridge{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Bridge{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Bridge{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Bridge{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Bridge{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Bridge{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Bridge{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Bridge{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Bridge{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Phase{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Phase{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Phase{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Phase{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Phase{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Phase{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Phase{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Phase{} B.Bridge{}:
      {==}
    case B.Phase{} B.Phase{}:
      {==}
    case B.Phase{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Phase{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Phase{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Phase{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Phase{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Phase{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Phase{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Phase{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Phase{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Sorter{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Sorter{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Sorter{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Sorter{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Sorter{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Sorter{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Sorter{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Sorter{} B.Bridge{}:
      {==}
    case B.Sorter{} B.Phase{}:
      {==}
    case B.Sorter{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Sorter{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Sorter{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Sorter{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Sorter{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Sorter{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Sorter{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Sorter{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Sorter{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Inverted{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Inverted{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Inverted{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Inverted{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Inverted{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Inverted{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Inverted{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Inverted{} B.Bridge{}:
      {==}
    case B.Inverted{} B.Phase{}:
      {==}
    case B.Inverted{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Inverted{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Inverted{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Inverted{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Inverted{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Inverted{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Inverted{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Inverted{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Inverted{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Router{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Router{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Router{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Router{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Router{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Router{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Router{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Router{} B.Bridge{}:
      {==}
    case B.Router{} B.Phase{}:
      {==}
    case B.Router{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Router{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Router{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Router{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Router{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Router{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Router{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Router{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Router{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Distributor{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Distributor{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Distributor{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Distributor{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Distributor{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Distributor{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Distributor{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Distributor{} B.Bridge{}:
      {==}
    case B.Distributor{} B.Phase{}:
      {==}
    case B.Distributor{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Distributor{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Distributor{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Distributor{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Distributor{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Distributor{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Distributor{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Distributor{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Distributor{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Overflow{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Overflow{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Overflow{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Overflow{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Overflow{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Overflow{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Overflow{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Overflow{} B.Bridge{}:
      {==}
    case B.Overflow{} B.Phase{}:
      {==}
    case B.Overflow{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Overflow{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Overflow{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Overflow{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Overflow{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Overflow{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Overflow{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Overflow{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Overflow{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Underflow{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Underflow{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Underflow{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Underflow{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Underflow{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Underflow{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Underflow{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Underflow{} B.Bridge{}:
      {==}
    case B.Underflow{} B.Phase{}:
      {==}
    case B.Underflow{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Underflow{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Underflow{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Underflow{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Underflow{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Underflow{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Underflow{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Underflow{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Underflow{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Unloader{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Unloader{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Unloader{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Unloader{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Unloader{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Unloader{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Unloader{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Unloader{} B.Bridge{}:
      {==}
    case B.Unloader{} B.Phase{}:
      {==}
    case B.Unloader{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Unloader{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Unloader{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Unloader{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Unloader{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Unloader{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Unloader{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Unloader{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Unloader{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Driver{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Driver{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Driver{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Driver{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Driver{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Driver{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Driver{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Driver{} B.Bridge{}:
      {==}
    case B.Driver{} B.Phase{}:
      {==}
    case B.Driver{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Driver{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Driver{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Driver{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Driver{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Driver{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Driver{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Driver{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Driver{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))
    case B.Void{} B.Smelter{}:
      Empty.absurd(Yes(KK.bridges(B.Smelter{})), M.clash(h))
    case B.Void{} B.Node{}:
      Empty.absurd(Yes(KK.bridges(B.Node{})), M.clash(h))
    case B.Void{} B.Conveyor{}:
      Empty.absurd(Yes(KK.bridges(B.Conveyor{})), M.clash(h))
    case B.Void{} B.Titanium{}:
      Empty.absurd(Yes(KK.bridges(B.Titanium{})), M.clash(h))
    case B.Void{} B.Armored{}:
      Empty.absurd(Yes(KK.bridges(B.Armored{})), M.clash(h))
    case B.Void{} B.Plastanium{}:
      Empty.absurd(Yes(KK.bridges(B.Plastanium{})), M.clash(h))
    case B.Void{} B.Junction{}:
      Empty.absurd(Yes(KK.bridges(B.Junction{})), M.clash(h))
    case B.Void{} B.Bridge{}:
      {==}
    case B.Void{} B.Phase{}:
      {==}
    case B.Void{} B.Sorter{}:
      Empty.absurd(Yes(KK.bridges(B.Sorter{})), M.clash(h))
    case B.Void{} B.Inverted{}:
      Empty.absurd(Yes(KK.bridges(B.Inverted{})), M.clash(h))
    case B.Void{} B.Router{}:
      Empty.absurd(Yes(KK.bridges(B.Router{})), M.clash(h))
    case B.Void{} B.Distributor{}:
      Empty.absurd(Yes(KK.bridges(B.Distributor{})), M.clash(h))
    case B.Void{} B.Overflow{}:
      Empty.absurd(Yes(KK.bridges(B.Overflow{})), M.clash(h))
    case B.Void{} B.Underflow{}:
      Empty.absurd(Yes(KK.bridges(B.Underflow{})), M.clash(h))
    case B.Void{} B.Unloader{}:
      Empty.absurd(Yes(KK.bridges(B.Unloader{})), M.clash(h))
    case B.Void{} B.Driver{}:
      Empty.absurd(Yes(KK.bridges(B.Driver{})), M.clash(h))
    case B.Void{} B.Void{}:
      Empty.absurd(Yes(KK.bridges(B.Void{})), M.clash(h))

def lt_nine(+m: Nat, +h: Yes(Nat.is_lt(m, 6n))) -> Yes(Nat.is_lt(m, 9n)):
  A.lt_le_trans(m, 6n, 9n, h, {==})

def leads_at(+us: +List<B.Tile>, +cs: +List<G.Cell>, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +k: Nat, +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qto: Maybe<&2, Game.Link>, +qls: +List<Game.Link>, +tx: Nat, +ty: Nat,
    +et: {to == Some{Game.Link{tx, ty}} : Maybe<&2, Game.Link>}, +e: C.At(us, k, B.Tile{qb, qx, qy, qr, qi, qto, qls}), +hq: Yes(hits(b, x, y, tx, ty, B.Tile{qb, qx, qy, qr, qi, qto, qls})), c: CellOf(cs, lx, ly, qx, qy, 0n, m)) -> Leads(us, cs, lx, ly, b, x, y, to, m):
  (+i, h1) = c
  (+c0, h2) = h1
  (+em, +h3) = h2
  +ec = {M.fst(CAt(cs, i, c0), M.Both({qx == G.sx(lx, c0) : Nat}, {qy == G.sy(ly, c0) : Nat}), h3) : CAt(cs, i, c0)}
  +h4 = {M.snd(CAt(cs, i, c0), M.Both({qx == G.sx(lx, c0) : Nat}, {qy == G.sy(ly, c0) : Nat}), h3) : M.Both({qx == G.sx(lx, c0) : Nat}, {qy == G.sy(ly, c0) : Nat})}
  +ex = {M.fst({qx == G.sx(lx, c0) : Nat}, {qy == G.sy(ly, c0) : Nat}, h4) : {qx == G.sx(lx, c0) : Nat}}
  +ey = {M.snd({qx == G.sx(lx, c0) : Nat}, {qy == G.sy(ly, c0) : Nat}, h4) : {qy == G.sy(ly, c0) : Nat}}
  +q = {B.Tile{qb, qx, qy, qr, qi, qto, qls} : B.Tile}
  +rest = {(Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qto, x, y)))) : Bool}
  +h5 = {M.right(B.same_span(b, qb), Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && rest), hq) : Yes(Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && rest))}
  +fx = {Equal.trans(Nat, tx, qx, G.sx(lx, c0), Equal.sym(Nat, qx, tx, C.nat_true(qx, tx, M.left(Nat.is_eq(qx, tx), Nat.is_eq(qy, ty) && rest, h5))), ex) : {tx == G.sx(lx, c0) : Nat}}
  +fy = {Equal.trans(Nat, ty, qy, G.sy(ly, c0), Equal.sym(Nat, qy, ty, C.nat_true(qy, ty, M.left(Nat.is_eq(qy, ty), rest, M.right(Nat.is_eq(qx, tx), Nat.is_eq(qy, ty) && rest, h5)))), ey) : {ty == G.sy(ly, c0) : Nat}}
  (k, (q, (c0, ((%Equal.sym(Nat, m, i, em) : CAt(cs, _, c0)
    ec), ((%fx : {to == Some{Game.Link{_, G.sy(ly, c0)}} : Maybe<&2, Game.Link>}
      %fy : {to == Some{Game.Link{tx, _}} : Maybe<&2, Game.Link>}
      et), (e, ((ex, ey), (%fx : Yes(hits(b, x, y, _, G.sy(ly, c0), q))
        %fy : Yes(hits(b, x, y, tx, _, q))
        hq))))))))

def spot_corner(q: B.Tile) -> {W.spot_of(Some{q}, True{}) == D.corner(q) : Game.Link}:
  match q:
    case B.Tile{b, x, y, r, i, None{}, ls}:
      {==}
    case B.Tile{b, x, y, r, i, Some{l}, ls}:
      {==}

def spot_in(+q: B.Tile, m: Maybe<&2, B.Tile>, own: Bool, +e: {m == Some{q} : Maybe<&2, B.Tile>}, +o: Yes(own)) -> {W.spot_of(m, own) == D.corner(q) : Game.Link}:
  match own:
    case False{}:
      Empty.absurd({W.spot_of(m, False{}) == D.corner(q) : Game.Link}, M.clash(o))
    case True{}:
      %Equal.sym(Maybe<&2, B.Tile>, m, Some{q}, e) : {W.spot_of(_, True{}) == D.corner(q) : Game.Link}
      spot_corner(q)

def leads_tile(q: B.Tile, +us: +List<B.Tile>, +tl: +List<B.Tile>, +bt: Yes(Q.bare(tl)), +g: G.Frame, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +d: Game.Rot, +k: Nat, +d2: Game.Rot, +lm: Yes(Nat.is_lt(m, 6n)),
    +hk: Yes(K.has([K.Link{m, d}], W.link_kind(Some{B.Way{k, d2}}, g, lx, ly, St(us, tl), B.tlen(us)))), +tx: Nat, +ty: Nat, +et: {to == Some{Game.Link{tx, ty}} : Maybe<&2, Game.Link>}, +e: C.At(St(us, tl), k, q), +hq: Yes(hits(b, x, y, tx, ty, q))) -> Leads(us, G.cells_of(g), lx, ly, b, x, y, to, m):
  match q:
    case B.Tile{+qb, +qx, +qy, +qr, +qi, +qto, +qls}:
      +q0 = {B.Tile{qb, qx, qy, qr, qi, qto, qls} : B.Tile}
      +cs = {G.cells_of(g) : +List<G.Cell>}
      +rest = {Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qto, x, y)))))) : Bool}
      +ow = {own_at(us, tl, k, q0, bt, e, span_two(b, qb, M.left(B.same_span(b, qb), rest, hq))) : C.At(us, k, q0)}
      +own = {Nat.is_lt(k, B.tlen(us)) : Bool}
      +no = {W.no_of(cs, lx, ly, W.spot_of(List.get(&2, B.Tile, St(us, tl), k), own)) : Nat}
      +hm = {code_no(m, no, d, G.tn(G.turn_of(g), d2), hk) : {m == no : Nat}}
      +en = {Equal.trans(Nat, G.cell_no(cs, lx, ly, qx, qy, 0n), no, m, Equal.cong(Game.Link, Nat, z => W.no_of(cs, lx, ly, z), Game.Link{qx, qy}, W.spot_of(List.get(&2, B.Tile, St(us, tl), k), own),
        Equal.sym(Game.Link, W.spot_of(List.get(&2, B.Tile, St(us, tl), k), own), Game.Link{qx, qy}, spot_in(q0, List.get(&2, B.Tile, St(us, tl), k), own, e, C.at_short(us, k, q0, ow)))), Equal.sym(Nat, m, no, hm)) : {G.cell_no(cs, lx, ly, qx, qy, 0n) == m : Nat}}
      leads_at(us, cs, lx, ly, b, x, y, to, m, k, qb, qx, qy, qr, qi, qto, qls, tx, ty, et, ow, hq, cell_of(cs, lx, ly, qx, qy, 0n, m, en, lt_nine(m, lm)))

def leads_hit(+us: +List<B.Tile>, +tl: +List<B.Tile>, +bt: Yes(Q.bare(tl)), +g: G.Frame, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +to: Maybe<&2, Game.Link>, +m: Nat, +d: Game.Rot, +k: Nat, +d2: Game.Rot, +lm: Yes(Nat.is_lt(m, 6n)),
    +hk: Yes(K.has([K.Link{m, d}], W.link_kind(Some{B.Way{k, d2}}, g, lx, ly, St(us, tl), B.tlen(us)))), h: Hit(St(us, tl), b, x, y, to, k)) -> Leads(us, G.cells_of(g), lx, ly, b, x, y, to, m):
  (+tx, h1) = h
  (+ty, h2) = h1
  (+q, h3) = h2
  (+et, +h4) = h3
  +e = {M.fst(C.At(St(us, tl), k, q), Yes(hits(b, x, y, tx, ty, q)), h4) : C.At(St(us, tl), k, q)}
  +hq = {M.snd(C.At(St(us, tl), k, q), Yes(hits(b, x, y, tx, ty, q)), h4) : Yes(hits(b, x, y, tx, ty, q))}
  leads_tile(q, us, tl, bt, g, lx, ly, b, x, y, to, m, d, k, d2, lm, hk, tx, ty, et, e, hq)

def leads_way(w: B.Way, +us: +List<B.Tile>, +tl: +List<B.Tile>, +bt: Yes(Q.bare(tl)), +g: G.Frame, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +m: Nat, +d: Game.Rot, +lm: Yes(Nat.is_lt(m, 6n)),
    +e: {B.link_way(St(us, tl), B.Tile{b, x, y, r, i, to, ls}) == Some{w} : Maybe<&2, B.Way>}, +hk: Yes(K.has([K.Link{m, d}], W.link_kind(Some{w}, g, lx, ly, St(us, tl), B.tlen(us))))) -> Leads(us, G.cells_of(g), lx, ly, b, x, y, to, m):
  match w:
    case B.Way{+k, +d2}:
      leads_hit(us, tl, bt, g, lx, ly, b, x, y, to, m, d, k, d2, lm, hk, hit_of(St(us, tl), b, x, y, r, i, to, ls, k, d2, e))

# Where the link of a tile of kind Link m leads.
def leads(+us: +List<B.Tile>, +tl: +List<B.Tile>, +bt: Yes(Q.bare(tl)), +g: G.Frame, +lx: Nat, +ly: Nat, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +m: Nat, +d: Game.Rot, +lm: Yes(Nat.is_lt(m, 6n)),
    h: Linked(us, tl, g, lx, ly, b, x, y, r, i, to, ls, m, d)) -> Leads(us, G.cells_of(g), lx, ly, b, x, y, to, m):
  (+w, h1) = h
  (+br, +h2) = h1
  +e = {M.fst({B.link_way(St(us, tl), B.Tile{b, x, y, r, i, to, ls}) == Some{w} : Maybe<&2, B.Way>}, Yes(K.has([K.Link{m, d}], W.link_kind(Some{w}, g, lx, ly, St(us, tl), B.tlen(us)))), h2) : {B.link_way(St(us, tl), B.Tile{b, x, y, r, i, to, ls}) == Some{w} : Maybe<&2, B.Way>}}
  +hk = {M.snd({B.link_way(St(us, tl), B.Tile{b, x, y, r, i, to, ls}) == Some{w} : Maybe<&2, B.Way>}, Yes(K.has([K.Link{m, d}], W.link_kind(Some{w}, g, lx, ly, St(us, tl), B.tlen(us)))), h2) : Yes(K.has([K.Link{m, d}], W.link_kind(Some{w}, g, lx, ly, St(us, tl), B.tlen(us))))}
  leads_way(w, us, tl, bt, g, lx, ly, b, x, y, r, i, to, ls, m, d, lm, e, hk)
