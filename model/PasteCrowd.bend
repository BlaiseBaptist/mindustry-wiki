import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteCount.bend as Co
import ./PasteFar.bend as Fa
import ./PasteGame.bend as G
import ./PasteLight.bend as Li
import ./PasteNode.bend as No
import ./PasteOrder.bend as Or
import ./PasteOwn.bend as Ow
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteStar.bend as St
import ./PasteStep.bend as S

# A print with one node is pasted among other blocks ws, of any kind and number,
# with any nodes and batteries. `crowded`: if its node a is finished last, as the
# game queues it, the node has exactly the links of the file. ls: the places of
# the buildings that the file's links ks lead to.

# ---- The node's own row ----

def Row(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>) -> Data:
  M.Both({B.row_at(rs, a) == xs : +List<Nat>}, M.Yes(Ro.in_range(rs, a)))

def one_other(+rs: +List<B.Row>, +a: Nat, +k: Nat, +ys: +List<Nat>, +xs: +List<Nat>, +n: M.Yes(Bool.not(Nat.is_eq(k, a))), +h: Row(rs, a, xs)) -> Row(B.set_row(rs, k, ys), a, xs):
  (+e, +r) = h
  (Equal.trans(+List<Nat>, B.row_at(B.set_row(rs, k, ys), a), B.row_at(rs, a), xs, Ro.set_other(rs, k, ys, a, n), e),
    (%Equal.sym(Bool, Ro.in_range(B.set_row(rs, k, ys), a), Ro.in_range(rs, a), Ro.range_set(rs, k, ys, a)) : M.Yes(_)
      r))

def one_here(+rs: +List<B.Row>, +a: Nat, +ys: +List<Nat>, +r: M.Yes(Ro.in_range(rs, a))) -> Row(B.set_row(rs, a, ys), a, ys):
  (Ro.set_here(rs, a, ys, r),
    (%Equal.sym(Bool, Ro.in_range(B.set_row(rs, a, ys), a), Ro.in_range(rs, a), Ro.range_set(rs, a, ys, a)) : M.Yes(_)
      r))

def row_link(+rs: +List<B.Row>, +a: Nat, +j: Nat, +xs: +List<Nat>, +n: M.Yes(Bool.not(Nat.is_eq(j, a))), +h: Row(rs, a, xs)) -> Row(B.link(rs, a, j), a, B.with(xs, j)):
  (+e, +r) = h
  +mid = B.link_one(rs, a, j)
  one_other(mid, a, j, B.with(B.row_at(mid, j), a), B.with(xs, j), n,
    (%e : Row(mid, a, B.with(_, j))
     one_here(rs, a, B.with(B.row_at(rs, a), j), r)))

def ends(ls: +List<Nat>, +xs: +List<Nat>) -> +List<Nat>:
  match ls:
    case Nil{}:
      xs
    case Con{+j, r}:
      ends(r, B.with(xs, j))

def small(ls: +List<Nat>, +xs: +List<Nat>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+j, r}:
      Nat.is_lt(B.rlen(xs), 10n) && small(r, B.with(xs, j))

def stand(ls: +List<Nat>, +th: +List<Bool>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+j, r}:
      B.bool_at(th, j) && stand(r, th)

# The node applies the file's links; all they lead to stands.
law node_exact:
  for ks: +List<Game.Link>
  for ls: +List<Nat>
  for +ws: +List<B.Tile>
  for +th: +List<Bool>
  for +a: Nat
  for +xs: +List<Nat>
  for +rs: +List<B.Row>
  for +v: M.Yes(Li.even(ws, th))
  for +aw: M.Yes(Ow.away(ls, xs))
  for +f: M.Yes(Ow.files(ks, ls, ws, a))
  for +sm: M.Yes(small(ls, xs))
  for +up: M.Yes(stand(ls, th))
  for +h: Row(rs, a, xs)
  Row(B.node_links(ks, G.so_far(ws, th), rs, a, G.at(ws, a)), a, ends(ls, xs))

def node_exact(ks, ls, ws, th, a, xs, rs, v, aw, f, sm, up, h):
  match ks ls:
    case Nil{} Nil{}:
      h
    case Nil{} Con{+j, +r}:
      Empty.absurd(Row(rs, a, ends(j <> r, xs)), M.clash(f))
    case Con{+k, +r} Nil{}:
      Empty.absurd(Row(B.node_links(k <> r, G.so_far(ws, th), rs, a, G.at(ws, a)), a, xs), M.clash(Ow.files_none(k, r, ws, a, f)))
    case Con{Game.Link{+x, +y}, +kr} Con{+j, +lr}:
      (+e, +rg) = h
      +ps = G.so_far(ws, th)
      +pa = G.at(ws, a)
      +c1 = Fa.hits(ws, 0n, x, y, j)
      +c2 = Co.able(ws, a, j)
      +c3 = Bool.not(B.has_nat(lr, j))
      +g = Ow.files(kr, lr, ws, a)
      +new = Bool.not(B.has_nat(xs, j))
      +room = Nat.is_lt(B.rlen(xs), 10n)
      +hh = {M.left(c1 && (c2 && c3), g, f) : M.Yes(c1 && (c2 && c3))}
      +h23 = {M.right(c1, c2 && c3, hh) : M.Yes(c2 && c3)}
      +ab = {M.left(c2, c3, h23) : M.Yes(c2)}
      +found = {(%S.stands_at(ws, th, j, v, M.left(B.bool_at(th, j), stand(lr, th), up)) : {B.find(ps, 0n, x, y) == Some{B.Spot{j, _}} : Maybe<&2, B.Spot>}
        %A.add_zero(j) : {B.find(ps, 0n, x, y) == Some{B.Spot{_, G.at(ps, j)}} : Maybe<&2, B.Spot>}
        Fa.finds(ws, th, 0n, x, y, j, v, M.left(c1, c2 && c3, hh))) : {B.find(ps, 0n, x, y) == Some{B.Spot{j, G.at(ws, j)}} : Maybe<&2, B.Spot>}}
      %Equal.sym(Maybe<&2, B.Spot>, B.find(ps, 0n, x, y), Some{B.Spot{j, G.at(ws, j)}}, found) : Row(B.node_links(kr, ps, B.relink(_, rs, a, pa, x, y), a, pa), a, ends(lr, B.with(xs, j)))
      %Equal.sym(+List<B.Row>, B.relink(Some{B.Spot{j, G.at(ws, j)}}, rs, a, pa, x, y), B.link(rs, a, j), Ow.tile_links(ws, a, j, rs, x, y, ab,
        (%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, e) : {B.has_nat(_, j) == False{} : Bool}
         Ro.not_false(B.has_nat(xs, j), M.left(new, Ow.away(lr, xs), aw))),
        (%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, e) : M.Yes(Nat.is_lt(B.rlen(_), 10n))
         M.left(room, small(lr, B.with(xs, j)), sm)))) : Row(B.node_links(kr, ps, _, a, pa), a, ends(lr, B.with(xs, j)))
      node_exact(kr, lr, ws, th, a, B.with(xs, j), B.link(rs, a, j), v,
        Ow.away_with(lr, xs, j, M.right(new, Ow.away(lr, xs), aw), M.right(c2, c3, h23)),
        M.right(c1 && (c2 && c3), g, f), M.right(room, small(lr, B.with(xs, j)), sm), M.right(B.bool_at(th, j), stand(lr, th), up),
        row_link(rs, a, j, xs, Or.yes_not(Nat.is_eq(j, a), Ow.able_other(ws, a, j, ab)), h))
