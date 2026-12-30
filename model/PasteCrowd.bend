import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteCount.bend as Co
import ./PasteEnd.bend as En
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

# ---- Before the node stands ----

def Bare(+rs: +List<B.Row>, +a: Nat) -> Data:
  Row(rs, a, Nil{})

# b is another building than a, or has no power.
def fine(hit: Maybe<&2, B.Spot>, +a: Nat) -> Bool:
  match hit:
    case None{}:
      True{}
    case Some{B.Spot{b, q}}:
      Po.imp(B.has_power(B.block_of(q)), Bool.not(Nat.is_eq(b, a)))

def hit_fine(c: Bool, +k: Nat, +t: B.Tile, -f: Maybe<&2, B.Spot>, +a: Nat, +h: M.Yes(Po.imp(B.has_power(B.block_of(t)), Bool.not(Nat.is_eq(k, a)))), +g: M.Yes(fine(f, a))) -> M.Yes(fine(B.hit(c, k, t, u => f), a)):
  match c:
    case True{}:
      h
    case False{}:
      g

# Counted from k: a has no power.
def dead(ps: +List<B.Tile>, +k: Nat, +a: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{t, r}:
      Po.imp(B.has_power(B.block_of(t)), Bool.not(Nat.is_eq(k, a))) && dead(r, 1n+k, a)

# Counted from k: a doesn't stand.
def unbuilt(th: +List<Bool>, +k: Nat, +a: Nat) -> Bool:
  match th:
    case Nil{}:
      True{}
    case Con{o, r}:
      Po.imp(o, Bool.not(Nat.is_eq(k, a))) && unbuilt(r, 1n+k, a)

def find_fine(ps: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +a: Nat, +h: M.Yes(dead(ps, k, a))) -> M.Yes(fine(B.find(ps, k, x, y), a)):
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +c = Po.imp(B.has_power(B.block_of(t)), Bool.not(Nat.is_eq(k, a)))
      hit_fine(B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), a, M.left(c, dead(r, 1n+k, a), h), find_fine(r, 1n+k, x, y, a, M.right(c, dead(r, 1n+k, a), h)))

def dead_far(ps: +List<B.Tile>, +k: Nat, +a: Nat, j: Nat, +h: M.Yes(dead(ps, k, a))) -> M.Yes(Po.imp(B.has_power(B.block_of(G.at(ps, j))), Bool.not(Nat.is_eq(Nat.add(j, k), a)))):
  match ps j:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{+t, +r} 0n:
      M.left(Po.imp(B.has_power(B.block_of(t)), Bool.not(Nat.is_eq(k, a))), dead(r, 1n+k, a), h)
    case Con{+t, +r} 1n++i:
      %A.add_succ(i, k) : M.Yes(Po.imp(B.has_power(B.block_of(G.at(r, i))), Bool.not(Nat.is_eq(_, a))))
      dead_far(r, 1n+k, a, i, M.right(Po.imp(B.has_power(B.block_of(t)), Bool.not(Nat.is_eq(k, a))), dead(r, 1n+k, a), h))

def dead_at(+ps: +List<B.Tile>, +a: Nat, +j: Nat, +h: M.Yes(dead(ps, 0n, a))) -> M.Yes(Po.imp(B.has_power(B.block_of(G.at(ps, j))), Bool.not(Nat.is_eq(j, a)))):
  %A.add_zero(j) : M.Yes(Po.imp(B.has_power(B.block_of(G.at(ps, j))), Bool.not(Nat.is_eq(_, a))))
  dead_far(ps, 0n, a, j, h)

def dead_so_far(ws: +List<B.Tile>, th: +List<Bool>, +k: Nat, +a: Nat, +h: M.Yes(unbuilt(th, k, a))) -> M.Yes(dead(G.so_far(ws, th), k, a)):
  match ws th:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      {==}
    case Con{+t, +r} Con{+o, +os}:
      +no = Bool.not(Nat.is_eq(k, a))
      +pw = B.has_power(B.block_of(G.ghost(o, t)))
      Po.both(Po.imp(pw, no), dead(G.so_far(r, os), 1n+k, a), Po.imp_then(pw, o, no, Fa.ghost_power(o, t), M.left(Po.imp(o, no), unbuilt(os, 1n+k, a), h)),
        dead_so_far(r, os, 1n+k, a, M.right(Po.imp(o, no), unbuilt(os, 1n+k, a), h)))

def unbuilt_fin(th: +List<Bool>, j: Nat, +k: Nat, +a: Nat, +h: M.Yes(unbuilt(th, k, a)), +n: M.Yes(Bool.not(Nat.is_eq(Nat.add(j, k), a)))) -> M.Yes(unbuilt(G.finished(th, j), k, a)):
  match th j:
    case Nil{} _:
      {==}
    case Con{+o, +r} 0n:
      +c = Po.imp(o, Bool.not(Nat.is_eq(k, a)))
      Po.both(Bool.not(Nat.is_eq(k, a)), unbuilt(r, 1n+k, a), n, M.right(c, unbuilt(r, 1n+k, a), h))
    case Con{+o, +r} 1n++i:
      +c = Po.imp(o, Bool.not(Nat.is_eq(k, a)))
      Po.both(c, unbuilt(G.finished(r, i), 1n+k, a), M.left(c, unbuilt(r, 1n+k, a), h), unbuilt_fin(r, i, 1n+k, a, M.right(c, unbuilt(r, 1n+k, a), h),
        (%Equal.sym(Nat, Nat.add(i, 1n+k), 1n+Nat.add(i, k), A.add_succ(i, k)) : M.Yes(Bool.not(Nat.is_eq(_, a)))
         n)))

def unbuilt_none(ws: +List<B.Tile>, +k: Nat, +a: Nat) -> M.Yes(unbuilt(G.none_there(ws), k, a)):
  match ws:
    case Nil{}:
      {==}
    case Con{t, +r}:
      unbuilt_none(r, 1n+k, a)

# ---- Links between others ----

def bare_link(+rs: +List<B.Row>, +a: Nat, +k: Nat, +j: Nat, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +nj: M.Yes(Bool.not(Nat.is_eq(j, a))), +h: Bare(rs, a)) -> Bare(B.link(rs, k, j), a):
  +mid = B.link_one(rs, k, j)
  one_other(mid, a, j, B.with(B.row_at(mid, j), k), Nil{}, nj, one_other(rs, a, k, B.with(B.row_at(rs, k), j), Nil{}, nk, h))

def off_one(c: Bool, +mid: +List<B.Row>, +a: Nat, +j: Nat, +k: Nat, +e: {Nat.is_eq(j, a) == c : Bool}, +h: Bare(mid, a)) -> Bare(B.unlink_one(mid, j, k), a):
  match c:
    case True{}:
      (+em, +r) = h
      %Equal.sym(Nat, j, a, A.eq_of_is_eq(j, a, e)) : Bare(B.unlink_one(mid, _, k), a)
      %Equal.sym(+List<Nat>, B.row_at(mid, a), Nil{}, em) : Bare(B.set_row(mid, a, B.without(_, k)), a)
      one_here(mid, a, Nil{}, r)
    case False{}:
      one_other(mid, a, j, B.without(B.row_at(mid, j), k), Nil{}, Or.yes_not(Nat.is_eq(j, a), e), h)

def bare_unlink(+rs: +List<B.Row>, +a: Nat, +k: Nat, +j: Nat, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +h: Bare(rs, a)) -> Bare(B.unlink(rs, k, j), a):
  off_one(Nat.is_eq(j, a), B.unlink_one(rs, k, j), a, j, k, {==}, one_other(rs, a, k, B.without(B.row_at(rs, k), j), Nil{}, nk, h))

def toggle_bare(u: Bool, c1: Bool, c2: Bool, +x: Bool, +rs: +List<B.Row>, +a: Nat, +k: Nat, +j: Nat, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +nj: M.Yes(Po.imp(c2, Bool.not(Nat.is_eq(j, a)))), +h: Bare(rs, a)) ->
    Bare(B.toggle_go(u, c1 && (c2 && x), rs, k, j), a):
  match u c1 c2 x:
    case True{} _ _ _:
      bare_unlink(rs, a, k, j, nk, h)
    case False{} True{} True{} True{}:
      bare_link(rs, a, k, j, nk, nj, h)
    case False{} True{} True{} False{}:
      h
    case False{} True{} False{} _:
      h
    case False{} False{} _ _:
      h

def relink_bare(hit: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +k: Nat, +pk: B.Tile, +x: Nat, +y: Nat, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +f: M.Yes(fine(hit, a)), +h: Bare(rs, a)) -> Bare(B.relink(hit, rs, k, pk, x, y), a):
  match hit:
    case None{}:
      h
    case Some{B.Spot{+j, +q}}:
      toggle_bare(B.own_tile(q, x, y) && B.has_nat(B.row_at(rs, k), j), Bool.not(Nat.is_eq(k, j)), B.has_power(B.block_of(q)),
        (B.laser(pk, q) || (B.is_node(B.block_of(q)) && B.laser(q, pk))) &&
          ((Bool.not(B.is_node(B.block_of(q))) || (Nat.is_lt(B.rlen(B.row_at(rs, j)), 10n) || B.has_nat(B.row_at(rs, j), k))) && Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)),
        rs, a, k, j, nk, f, h)

def file_bare(ks: +List<Game.Link>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +k: Nat, +pk: B.Tile, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +d: M.Yes(dead(ps, 0n, a)), +h: Bare(rs, a)) -> Bare(B.node_links(ks, ps, rs, k, pk), a):
  match ks:
    case Nil{}:
      h
    case Con{Game.Link{+x, +y}, +r}:
      file_bare(r, ps, B.relink(B.find(ps, 0n, x, y), rs, k, pk, x, y), a, k, pk, nk, d, relink_bare(B.find(ps, 0n, x, y), rs, a, k, pk, x, y, nk, find_fine(ps, 0n, x, y, a, d), h))

def if_bare(l1: Bool, l2: Bool, +x: Bool, +rs: +List<B.Row>, +a: Nat, +k: Nat, +j: Nat, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +nj: M.Yes(Po.imp(l2, Bool.not(Nat.is_eq(j, a)))), +h: Bare(rs, a)) -> Bare(G.link_if(l1 && (l2 && x), rs, k, j), a):
  match l1 l2 x:
    case True{} True{} True{}:
      bare_link(rs, a, k, j, nk, nj, h)
    case True{} True{} False{}:
      h
    case True{} False{} _:
      h
    case False{} _ _:
      h

def auto_bare(js: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +k: Nat, +pk: B.Tile, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +d: M.Yes(dead(ps, 0n, a)), +h: Bare(rs, a)) -> Bare(G.auto(js, ps, rs, k, pk), a):
  match js:
    case Nil{}:
      h
    case Con{+j, +r}:
      +q = G.at(ps, j)
      auto_bare(r, ps, G.link_if(G.links_to(ps, rs, k, pk, j, q), rs, k, j), a, k, pk, nk, d,
        if_bare(Bool.not(Nat.is_eq(k, j)), B.has_power(B.block_of(q)), G.reaches(pk, q) && (Bool.not(B.is_side(B.touching(pk, q))) && (G.free(pk, rs, k) && (G.free(q, rs, j) && Bool.not(G.joined(ps, rs, j, k))))),
          rs, a, k, j, nk, dead_at(ps, a, j, d), h))

def auto_if_bare(yes: Bool, +ties: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +k: Nat, +pk: B.Tile, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +d: M.Yes(dead(ps, 0n, a)), +h: Bare(rs, a)) -> Bare(G.auto_if(yes, ties, ps, rs, k, pk), a):
  match yes:
    case True{}:
      auto_bare(G.by_distance(ties, ps, pk), ps, rs, a, k, pk, nk, d, h)
    case False{}:
      h

def finish_bare(ks: Maybe<&2, +List<Game.Link>>, +ties: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +k: Nat, +pk: B.Tile, +nk: M.Yes(Bool.not(Nat.is_eq(k, a))), +d: M.Yes(dead(ps, 0n, a)), +h: Bare(rs, a)) -> Bare(G.finish_one(ks, ties, ps, rs, k, pk), a):
  match ks:
    case Some{+links}:
      +rs2 = B.node_links(links, ps, rs, k, pk)
      auto_if_bare(G.linkless(B.row_at(rs2, k)), ties, ps, rs2, a, k, pk, nk, d, file_bare(links, ps, rs, a, k, pk, nk, d, h))
    case None{}:
      auto_if_bare(B.uses_power(B.block_of(pk)), ties, ps, rs, a, k, pk, nk, d, h)

# ---- The whole paste ----

def start_row(ws: +List<B.Tile>, a: Nat, +l: M.Yes(Nat.is_lt(a, B.tlen(ws)))) -> Bare(B.no_rows(ws), a):
  match ws a:
    case Nil{} 0n:
      Empty.absurd(Bare(Nil{}, 0n), M.clash(l))
    case Nil{} 1n+b:
      Empty.absurd(Bare(Nil{}, 1n+b), M.clash(l))
    case Con{t, r} 0n:
      ({==}, {==})
    case Con{t, r} 1n+b:
      start_row(r, b, l)

# order names places of the n buildings, never a.
def others(order: +List<Nat>, +n: Nat, +a: Nat) -> Bool:
  match order:
    case Nil{}:
      True{}
    case Con{+k, r}:
      (Bool.not(Nat.is_eq(k, a)) && Nat.is_lt(k, n)) && others(r, n, a)

# Each of ls stands or is still to come.
def due(ls: +List<Nat>, +th: +List<Bool>, +order: +List<Nat>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+j, r}:
      (B.bool_at(th, j) || B.has_nat(order, j)) && due(r, th, order)

def or_no(a: Bool, h: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def due_none(ls: +List<Nat>, +th: +List<Bool>, +h: M.Yes(due(ls, th, Nil{}))) -> M.Yes(stand(ls, th)):
  match ls:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +c = B.bool_at(th, j) || False{}
      Po.both(B.bool_at(th, j), stand(r, th), or_no(B.bool_at(th, j), M.left(c, due(r, th, Nil{}), h)), due_none(r, th, M.right(c, due(r, th, Nil{}), h)))

def due_one(c: Bool, +ws: +List<B.Tile>, +th: +List<Bool>, +k: Nat, +o: +List<Nat>, +j: Nat, +e: {Nat.is_eq(k, j) == c : Bool}, +v: M.Yes(Li.even(ws, th)), +l: M.Yes(Nat.is_lt(k, B.tlen(ws))), +h: M.Yes(B.bool_at(th, j) || (c || B.has_nat(o, j)))) ->
    M.Yes(B.bool_at(G.finished(th, k), j) || B.has_nat(o, j)):
  match c:
    case True{}:
      %A.eq_of_is_eq(k, j, e) : M.Yes(B.bool_at(G.finished(th, k), _) || B.has_nat(o, _))
      No.or_l(B.bool_at(G.finished(th, k), k), B.has_nat(o, k), Fa.fin_here(ws, th, k, v, l))
    case False{}:
      %Equal.sym(Bool, B.bool_at(G.finished(th, k), j), B.bool_at(th, j), Fa.fin_other(th, k, j, e)) : M.Yes(_ || B.has_nat(o, j))
      h

def due_next(ls: +List<Nat>, +ws: +List<B.Tile>, +th: +List<Bool>, +k: Nat, +o: +List<Nat>, +v: M.Yes(Li.even(ws, th)), +l: M.Yes(Nat.is_lt(k, B.tlen(ws))), +h: M.Yes(due(ls, th, k <> o))) -> M.Yes(due(ls, G.finished(th, k), o)):
  match ls:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +c = B.bool_at(th, j) || (Nat.is_eq(k, j) || B.has_nat(o, j))
      Po.both(B.bool_at(G.finished(th, k), j) || B.has_nat(o, j), due(r, G.finished(th, k), o), due_one(Nat.is_eq(k, j), ws, th, k, o, j, {==}, v, l, M.left(c, due(r, th, k <> o), h)),
        due_next(r, ws, th, k, o, v, l, M.right(c, due(r, th, k <> o), h)))

def or_wide(a: Bool, +b: Bool, h: M.Yes(a || False{})) -> M.Yes(a || (b || False{})):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b || False{}), M.clash(h))

def due_wide(ls: +List<Nat>, +th: +List<Bool>, +k: Nat, +h: M.Yes(due(ls, th, Nil{}))) -> M.Yes(due(ls, th, [k])):
  match ls:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +c = B.bool_at(th, j) || False{}
      Po.both(B.bool_at(th, j) || (Nat.is_eq(k, j) || False{}), due(r, th, [k]), or_wide(B.bool_at(th, j), Nat.is_eq(k, j), M.left(c, due(r, th, Nil{}), h)), due_wide(r, th, k, M.right(c, due(r, th, Nil{}), h)))

def held(+ties: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +xs: +List<Nat>, +ne: {G.linkless(xs) == False{} : Bool}, +h: Row(rs, a, xs)) -> Row(G.after_config(ties, ps, rs, a, pa), a, xs):
  (+e, +r) = h
  %Equal.sym(+List<Nat>, B.row_at(rs, a), xs, e) : Row(G.auto_if(G.linkless(_), ties, ps, rs, a, pa), a, xs)
  %Equal.sym(Bool, G.linkless(xs), False{}, ne) : Row(G.auto_if(_, ties, ps, rs, a, pa), a, xs)
  (e, r)

def last_step(+ties: +List<Nat>, +ws: +List<B.Tile>, +a: Nat, +ks: +List<Game.Link>, +ls: +List<Nat>, +th: +List<Bool>, +rs: +List<B.Row>, +v: M.Yes(Li.even(ws, th)), +nf: {B.node_of(G.at(ws, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>},
  +f: M.Yes(Ow.files(ks, ls, ws, a)), +sm: M.Yes(small(ls, Nil{})), +ne: {G.linkless(ends(ls, Nil{})) == False{} : Bool}, +up: M.Yes(stand(ls, th)), +h: Bare(rs, a)) ->
    Row(G.finish_one(B.node_of(G.at(ws, a)), ties, G.so_far(ws, th), rs, a, G.at(ws, a)), a, ends(ls, Nil{})):
  +ps = G.so_far(ws, th)
  +pa = G.at(ws, a)
  %Equal.sym(Maybe<&2, +List<Game.Link>>, B.node_of(pa), Some{ks}, nf) : Row(G.finish_one(_, ties, ps, rs, a, pa), a, ends(ls, Nil{}))
  held(ties, ps, B.node_links(ks, ps, rs, a, pa), a, pa, ends(ls, Nil{}), ne, node_exact(ks, ls, ws, th, a, Nil{}, rs, v, Or.away_none(ls), f, sm, up, h))

def build_last(order: +List<Nat>, +ties: +List<Nat>, +ws: +List<B.Tile>, +a: Nat, +ks: +List<Game.Link>, +ls: +List<Nat>, +th: +List<Bool>, +rs: +List<B.Row>, +v: M.Yes(Li.even(ws, th)), +ub: M.Yes(unbuilt(th, 0n, a)), +la: M.Yes(Nat.is_lt(a, B.tlen(ws))),
  +nf: {B.node_of(G.at(ws, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>}, +f: M.Yes(Ow.files(ks, ls, ws, a)), +sm: M.Yes(small(ls, Nil{})), +ne: {G.linkless(ends(ls, Nil{})) == False{} : Bool},
  +od: M.Yes(others(order, B.tlen(ws), a)), +na: M.Yes(due(ls, th, order)), +h: Bare(rs, a)) ->
    Row(G.build(List.append(&2, Nat, order, [a]), ties, ws, th, rs), a, ends(ls, Nil{})):
  match order:
    case Nil{}:
      last_step(ties, ws, a, ks, ls, G.finished(th, a), rs, Fa.fin_even(ws, th, a, v), nf, f, sm, ne,
        due_none(ls, G.finished(th, a), due_next(ls, ws, th, a, Nil{}, v, la, due_wide(ls, th, a, na))), h)
    case Con{+k, +r}:
      +n = B.tlen(ws)
      +c1 = Bool.not(Nat.is_eq(k, a))
      +c2 = Nat.is_lt(k, n)
      +c = {M.left(c1 && c2, others(r, n, a), od) : M.Yes(c1 && c2)}
      +nk = {M.left(c1, c2, c) : M.Yes(c1)}
      +now = G.finished(th, k)
      +ub2 = {unbuilt_fin(th, k, 0n, a, ub, (%Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : M.Yes(Bool.not(Nat.is_eq(_, a)))
        nk)) : M.Yes(unbuilt(now, 0n, a))}
      build_last(r, ties, ws, a, ks, ls, now, G.finish_one(B.node_of(G.at(ws, k)), ties, G.so_far(ws, now), rs, k, G.at(ws, k)), Fa.fin_even(ws, th, k, v), ub2, la, nf, f, sm, ne,
        M.right(c1 && c2, others(r, n, a), od), due_next(ls, ws, th, k, r, v, M.right(c1, c2, c), na),
        finish_bare(B.node_of(G.at(ws, k)), ties, G.so_far(ws, now), rs, a, k, G.at(ws, k), nk, dead_so_far(ws, now, 0n, a, ub2), h))

# Among any other blocks, everything built in any order and the node last: the
# node has the file's links and no others. (Others can still be linked to the
# print's smelters by their own nodes.)
law crowded:
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ws: +List<B.Tile>
  for +a: Nat
  for +ks: +List<Game.Link>
  for +ls: +List<Nat>
  for +la: M.Yes(Nat.is_lt(a, B.tlen(ws)))
  for +nf: {B.node_of(G.at(ws, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>}
  for +f: M.Yes(Ow.files(ks, ls, ws, a))
  for +sm: M.Yes(small(ls, Nil{}))
  for +ne: {G.linkless(ends(ls, Nil{})) == False{} : Bool}
  for +od: M.Yes(others(order, B.tlen(ws), a))
  for +na: M.Yes(due(ls, G.none_there(ws), order))
  {B.row_at(G.links_made(List.append(&2, Nat, order, [a]), ties, ws), a) == ends(ls, Nil{}) : +List<Nat>}

def crowded(order, ties, ws, a, ks, ls, la, nf, f, sm, ne, od, na):
  No.first({B.row_at(G.links_made(List.append(&2, Nat, order, [a]), ties, ws), a) == ends(ls, Nil{}) : +List<Nat>}, M.Yes(Ro.in_range(G.links_made(List.append(&2, Nat, order, [a]), ties, ws), a)),
    build_last(order, ties, ws, a, ks, ls, G.none_there(ws), B.no_rows(ws), En.none_even(ws), unbuilt_none(ws, 0n, a), la, nf, f, sm, ne, od, na, start_row(ws, a, la)))
