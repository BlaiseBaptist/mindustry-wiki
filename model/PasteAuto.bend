import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteCount.bend as Co
import ./PasteFar.bend as Fa
import ./PasteGame.bend as G
import ./PasteLight.bend as Li
import ./PasteNode.bend as No
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteStar.bend as St
import ./PasteStep.bend as S

# One building of a one-node print is finished and looks for links by itself:
# `user_auto` for a power user, `node_auto` for the node. Whatever buildings js it
# looks at and in whatever order, the links stay the star of an allowed list, none
# is lost, and a user that looked at the node is linked to it or touches it.

def want_more(+ts: +List<B.Tile>, +u: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +h: M.Yes(Po.has_all(xs, ys))) -> M.Yes(Po.imp(S.want(ts, u, xs), S.want(ts, u, ys))):
  +near = St.any_near(ts, G.at(ts, u))
  Po.imp_or(B.has_nat(xs, u), near, B.has_nat(ys, u), near, Po.has_in(xs, ys, u, h), Po.imp_self(near))

def all_then(xs: +List<Nat>, +ys: +List<Nat>, +zs: +List<Nat>, +h: M.Yes(Po.has_all(xs, ys)), +k: M.Yes(Po.has_all(ys, zs))) -> M.Yes(Po.has_all(xs, zs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Po.both(B.has_nat(zs, x), Po.has_all(r, zs), Ro.apply(B.has_nat(ys, x), B.has_nat(zs, x), Po.has_in(ys, zs, x, k), M.left(B.has_nat(ys, x), Po.has_all(r, ys), h)),
        all_then(r, ys, zs, M.right(B.has_nat(ys, x), Po.has_all(r, ys), h), k))

def imp_yes(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(Po.imp(a, b)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

# From a longer list of links back to xs.
def back_to(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +u: Nat, +need: Bool, +n2: Bool, +h: M.Yes(Po.has_all(xs, zs)), +w: M.Yes(S.want(ts, u, zs)),
  l: S.Linked(rs, ts, a, zs, u, need)) -> S.Linked(rs, ts, a, xs, u, n2):
  (+ys, two) = l
  (+e, +y) = two
  +w1 = Po.imp(need, S.want(ts, u, ys))
  +hy = {M.right(An.each(ys, ts, a, Nil{}), Po.has_all(zs, ys) && w1, y) : M.Yes(Po.has_all(zs, ys) && w1)}
  +hz = {M.left(Po.has_all(zs, ys), w1, hy) : M.Yes(Po.has_all(zs, ys))}
  (ys, (e, Po.both(An.each(ys, ts, a, Nil{}), Po.has_all(xs, ys) && Po.imp(n2, S.want(ts, u, ys)), M.left(An.each(ys, ts, a, Nil{}), Po.has_all(zs, ys) && w1, y),
    Po.both(Po.has_all(xs, ys), Po.imp(n2, S.want(ts, u, ys)), all_then(xs, zs, ys, h, hz),
      imp_yes(n2, S.want(ts, u, ys), Ro.apply(S.want(ts, u, zs), S.want(ts, u, ys), want_more(ts, u, zs, ys, hz), w))))))

def or_left(w: Bool, -l: Bool, e: {l == False{} : Bool}, h: M.Yes(w || l)) -> M.Yes(w):
  match w:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), A.true_false(Equal.trans(Bool, True{}, l, False{}, Equal.sym(Bool, l, True{}, h), e)))

def ghost_no(o: Bool, t: B.Tile, +h: {G.is_node_tile(t) == False{} : Bool}) -> {G.is_node_tile(G.ghost(o, t)) == False{} : Bool}:
  match o:
    case True{}:
      h
    case False{}:
      match t:
        case B.Tile{b, x, y, rot, item, to, links}:
          {==}

def not_node(+ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +j: Nat, +v: M.Yes(Li.even(ts, th)), +ln: M.Yes(S.lone(ts, 0n, a)), +e: {Nat.is_eq(j, a) == False{} : Bool}) ->
    {G.is_node_tile(G.at(G.so_far(ts, th), j)) == False{} : Bool}:
  +q = G.at(ts, j)
  %Equal.sym(B.Tile, G.at(G.so_far(ts, th), j), G.ghost(B.bool_at(th, j), q), Fa.ghosts(ts, th, j, v)) : {G.is_node_tile(_) == False{} : Bool}
  ghost_no(B.bool_at(th, j), q, Fa.contra(G.is_node_tile(q), Nat.is_eq(j, a), S.lone_at(ts, a, j, ln), (%Equal.sym(Bool, Nat.is_eq(j, a), False{}, e) : M.Yes(Bool.not(_))
    {==})))

def user_linked(l: Bool, +ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +u: Nat, +xs: +List<Nat>, +r: +List<Nat>, +ua: {Nat.is_eq(u, a) == False{} : Bool}, +au: M.Yes(Co.able(ts, a, u)),
  +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ex: M.Yes(An.each(xs, ts, a, Nil{})),
  +h: M.Yes(S.want(ts, u, xs) || l),
  ih: @+zs:+List<Nat> -> @+ez:M.Yes(An.each(zs, ts, a, Nil{})) -> S.Linked(G.auto(r, G.so_far(ts, th), St.star(B.tlen(ts), a, zs), u, G.at(ts, u)), ts, a, zs, u, B.has_nat(r, a))) ->
    S.Linked(G.auto(r, G.so_far(ts, th), G.link_if(l, St.star(B.tlen(ts), a, xs), u, a), u, G.at(ts, u)), ts, a, xs, u, True{}):
  match l:
    case True{}:
      +n = B.tlen(ts)
      +zs = B.with(xs, u)
      %Equal.sym(+List<B.Row>, B.link(St.star(n, a, xs), u, a), St.star(n, a, zs), St.link_in(n, a, u, xs, la, Co.able_lt(ts, a, u, au), ua)) :
        S.Linked(G.auto(r, G.so_far(ts, th), _, u, G.at(ts, u)), ts, a, xs, u, True{})
      back_to(G.auto(r, G.so_far(ts, th), St.star(n, a, zs), u, G.at(ts, u)), ts, a, xs, zs, u, B.has_nat(r, a), True{}, Co.with_all(xs, u),
        No.or_l(B.has_nat(zs, u), St.any_near(ts, G.at(ts, u)), Ro.with_last(xs, u)), ih(zs, Co.with_each(xs, ts, a, u, ex, au, Co.few(xs, ts, a, ex, t))))
    case False{}:
      back_to(G.auto(r, G.so_far(ts, th), St.star(B.tlen(ts), a, xs), u, G.at(ts, u)), ts, a, xs, xs, u, B.has_nat(r, a), True{}, No.all_self(xs), or_left(S.want(ts, u, xs), False{}, {==}, h), ih(xs, ex))

def user_one(c: Bool, +j: Nat, +r: +List<Nat>, +ts: +List<B.Tile>, +th: +List<Bool>, +a: Nat, +u: Nat, +xs: +List<Nat>, +v: M.Yes(Li.even(ts, th)), +tu: M.Yes(B.bool_at(th, u)), +ta: M.Yes(B.bool_at(th, a)),
  +nu: {G.is_node_tile(G.at(ts, u)) == False{} : Bool}, +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +ua: {Nat.is_eq(u, a) == False{} : Bool}, +au: M.Yes(Co.able(ts, a, u)),
  +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(S.lone(ts, 0n, a)), +bx: M.Yes(G.in_box(G.at(ts, u), G.at(ts, a))), +ex: M.Yes(An.each(xs, ts, a, Nil{})), +e: {Nat.is_eq(j, a) == c : Bool},
  ih: @+zs:+List<Nat> -> @+ez:M.Yes(An.each(zs, ts, a, Nil{})) -> S.Linked(G.auto(r, G.so_far(ts, th), St.star(B.tlen(ts), a, zs), u, G.at(ts, u)), ts, a, zs, u, B.has_nat(r, a))) ->
    S.Linked(G.auto(r, G.so_far(ts, th), G.link_if(G.links_to(G.so_far(ts, th), St.star(B.tlen(ts), a, xs), u, G.at(ts, u), j, G.at(G.so_far(ts, th), j)), St.star(B.tlen(ts), a, xs), u, j), u, G.at(ts, u)),
      ts, a, xs, u, c || B.has_nat(r, a)):
  match c:
    case False{}:
      +ps = G.so_far(ts, th)
      +rs = St.star(B.tlen(ts), a, xs)
      %Equal.sym(Bool, G.links_to(ps, rs, u, G.at(ts, u), j, G.at(ps, j)), False{}, S.user_link(ts, a, u, ps, rs, j, G.at(ps, j), nu, not_node(ts, th, a, j, v, ln, e))) :
        S.Linked(G.auto(r, ps, G.link_if(_, rs, u, j), u, G.at(ts, u)), ts, a, xs, u, B.has_nat(r, a))
      ih(xs, ex)
    case True{}:
      +ps = G.so_far(ts, th)
      +rs = St.star(B.tlen(ts), a, xs)
      %Equal.sym(Nat, j, a, A.eq_of_is_eq(j, a, e)) : S.Linked(G.auto(r, ps, G.link_if(G.links_to(ps, rs, u, G.at(ts, u), _, G.at(ps, _)), rs, u, _), u, G.at(ts, u)), ts, a, xs, u, True{})
      %Equal.sym(B.Tile, G.at(ps, a), G.at(ts, a), S.stands_at(ts, th, a, v, ta)) : S.Linked(G.auto(r, ps, G.link_if(G.links_to(ps, rs, u, G.at(ts, u), a, _), rs, u, a), u, G.at(ts, u)), ts, a, xs, u, True{})
      user_linked(G.links_to(ps, rs, u, G.at(ts, u), a, G.at(ts, a)), ts, th, a, u, xs, r, ua, au, la, t, ex, S.user_wants(ts, th, a, u, xs, v, tu, ta, nu, na, ua, au, la, t, ln, bx, ex), ih)

law user_auto:
  for js: +List<Nat>
  for +ts: +List<B.Tile>
  for +th: +List<Bool>
  for +a: Nat
  for +u: Nat
  for +xs: +List<Nat>
  for +v: M.Yes(Li.even(ts, th))
  for +tu: M.Yes(B.bool_at(th, u))
  for +ta: M.Yes(B.bool_at(th, a))
  for +nu: {G.is_node_tile(G.at(ts, u)) == False{} : Bool}
  for +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}
  for +ua: {Nat.is_eq(u, a) == False{} : Bool}
  for +au: M.Yes(Co.able(ts, a, u))
  for +la: M.Yes(Nat.is_lt(a, B.tlen(ts)))
  for +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n))
  for +ln: M.Yes(S.lone(ts, 0n, a))
  for +bx: M.Yes(G.in_box(G.at(ts, u), G.at(ts, a)))
  for +ex: M.Yes(An.each(xs, ts, a, Nil{}))
  S.Linked(G.auto(js, G.so_far(ts, th), St.star(B.tlen(ts), a, xs), u, G.at(ts, u)), ts, a, xs, u, B.has_nat(js, a))

def user_auto(js, ts, th, a, u, xs, v, tu, ta, nu, na, ua, au, la, t, ln, bx, ex):
  match js:
    case Nil{}:
      (xs, ({==}, Po.both(An.each(xs, ts, a, Nil{}), Po.has_all(xs, xs) && True{}, ex, Po.both(Po.has_all(xs, xs), True{}, No.all_self(xs), {==}))))
    case Con{+j, +r}:
      user_one(Nat.is_eq(j, a), j, r, ts, th, a, u, xs, v, tu, ta, nu, na, ua, au, la, t, ln, bx, ex, {==}, +zs => +ez => user_auto(r, ts, th, a, u, zs, v, tu, ta, nu, na, ua, au, la, t, ln, bx, ez))
