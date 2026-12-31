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
import ./PasteAuto.bend as Au
import ./PasteOwn.bend as Ow

# `any_order`: a print with one node is built in any order and nothing else is
# near. If it passes the tests of `fit`, its node then has an allowed list of links
# (PasteAny.Allowed), whichever of equally near buildings the game looks at first.

# ---- Tests on every building ----

# Each power user can be linked to the node and finds it. nd are the blocks that
# need power: each touches the node or is among the file's links ls.
def fact(+ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +u: Nat) -> Bool:
  Po.imp(B.uses_power(B.block_of(G.at(ts, u))), Co.able(ts, a, u) && G.in_box(G.at(ts, u), G.at(ts, a))) &&
    Po.imp(B.bool_at(nd, u), B.uses_power(B.block_of(G.at(ts, u))) && (St.any_near(ts, G.at(ts, u)) || B.has_nat(ls, u)))

def facts(m: Nat, +ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>) -> Bool:
  match m:
    case 0n:
      True{}
    case 1n++k:
      fact(ts, a, ls, nd, k) && facts(k, ts, a, ls, nd)

def fact_go(c: Bool, +k: Nat, +ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +u: Nat, +e: {Nat.is_eq(u, k) == c : Bool}, +l: M.Yes(Nat.is_lt(u, 1n+k)), +h: M.Yes(fact(ts, a, ls, nd, k)),
  r: @+y:M.Yes(Nat.is_lt(u, k)) -> M.Yes(fact(ts, a, ls, nd, u))) -> M.Yes(fact(ts, a, ls, nd, u)):
  match c:
    case True{}:
      %Equal.sym(Nat, u, k, A.eq_of_is_eq(u, k, e)) : M.Yes(fact(ts, a, ls, nd, _))
      h
    case False{}:
      r(An.below(u, k, l, e))

def fact_at(m: Nat, +ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +u: Nat, +h: M.Yes(facts(m, ts, a, ls, nd)), +l: M.Yes(Nat.is_lt(u, m))) -> M.Yes(fact(ts, a, ls, nd, u)):
  match m:
    case 0n:
      Empty.absurd(M.Yes(fact(ts, a, ls, nd, u)), An.not_lt0(u, l))
    case 1n++k:
      +x = fact(ts, a, ls, nd, k)
      +y = facts(k, ts, a, ls, nd)
      fact_go(Nat.is_eq(u, k), k, ts, a, ls, nd, u, {==}, l, M.left(x, y, h), +z => fact_at(k, ts, a, ls, nd, u, M.right(x, y, h), z))

# ---- Who has power so far ----

def item(+ts: +List<B.Tile>, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>, +k: Nat) -> Bool:
  Po.imp(B.bool_at(th, k), Po.imp(B.bool_at(nd, k), S.want(ts, k, xs)))

def served(m: Nat, +ts: +List<B.Tile>, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>) -> Bool:
  match m:
    case 0n:
      True{}
    case 1n++k:
      item(ts, nd, th, xs, k) && served(k, ts, nd, th, xs)

def imp_ex(a: Bool, +b: Bool, +c: Bool, f: @+h:M.Yes(b) -> M.Yes(c), h: M.Yes(Po.imp(a, b))) -> M.Yes(Po.imp(a, c)):
  match a:
    case True{}:
      f(h)
    case False{}:
      {==}

# Building u is new; the others keep what they had.
def item_new(c: Bool, +ts: +List<B.Tile>, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>, +ys: +List<Nat>, +u: Nat, +k: Nat, +e: {Nat.is_eq(u, k) == c : Bool}, +h: M.Yes(Po.has_all(xs, ys)),
  +w: M.Yes(Po.imp(B.bool_at(nd, u), S.want(ts, u, ys))), +i: M.Yes(item(ts, nd, th, xs, k))) -> M.Yes(item(ts, nd, G.finished(th, u), ys, k)):
  match c:
    case True{}:
      %A.eq_of_is_eq(u, k, e) : M.Yes(item(ts, nd, G.finished(th, u), ys, _))
      Au.imp_yes(B.bool_at(G.finished(th, u), u), Po.imp(B.bool_at(nd, u), S.want(ts, u, ys)), w)
    case False{}:
      %Equal.sym(Bool, B.bool_at(G.finished(th, u), k), B.bool_at(th, k), Fa.fin_other(th, u, k, e)) : M.Yes(Po.imp(_, Po.imp(B.bool_at(nd, k), S.want(ts, k, ys))))
      imp_ex(B.bool_at(th, k), Po.imp(B.bool_at(nd, k), S.want(ts, k, xs)), Po.imp(B.bool_at(nd, k), S.want(ts, k, ys)),
        +j => Po.imp_then(B.bool_at(nd, k), S.want(ts, k, xs), S.want(ts, k, ys), j, Au.want_more(ts, k, xs, ys, h)), i)

def served_new(m: Nat, +ts: +List<B.Tile>, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>, +ys: +List<Nat>, +u: Nat, +h: M.Yes(Po.has_all(xs, ys)),
  +w: M.Yes(Po.imp(B.bool_at(nd, u), S.want(ts, u, ys))), +i: M.Yes(served(m, ts, nd, th, xs))) -> M.Yes(served(m, ts, nd, G.finished(th, u), ys)):
  match m:
    case 0n:
      {==}
    case 1n++k:
      +x = item(ts, nd, th, xs, k)
      +y = served(k, ts, nd, th, xs)
      Po.both(item(ts, nd, G.finished(th, u), ys, k), served(k, ts, nd, G.finished(th, u), ys), item_new(Nat.is_eq(u, k), ts, nd, th, xs, ys, u, k, {==}, h, w, M.left(x, y, i)),
        served_new(k, ts, nd, th, xs, ys, u, h, w, M.right(x, y, i)))

# The node is new: who stands and needs power touches it or is among its links.
def up_head(o: Bool, +j: Nat, +r: +List<Nat>, +u: Nat, c: Bool, +e: {Nat.is_eq(j, u) == c : Bool}, +y: M.Yes(Po.imp(c, o)), h: M.Yes(Po.imp(True{}, True{})), +i: M.Yes(Po.imp(B.has_nat(r, u), True{}))) -> M.Yes(Po.imp(c, B.has_nat(Ow.up_go(o, j, r), u))):
  match o c:
    case True{} True{}:
      No.or_l(Nat.is_eq(j, u), B.has_nat(r, u), e)
    case True{} False{}:
      {==}
    case False{} True{}:
      Empty.absurd(M.Yes(B.has_nat(r, u)), M.clash(y))
    case False{} False{}:
      {==}

def up_tail(o: Bool, +j: Nat, +r: +List<Nat>, +u: Nat) -> M.Yes(Po.imp(B.has_nat(r, u), B.has_nat(Ow.up_go(o, j, r), u))):
  match o:
    case True{}:
      St.imp_r(B.has_nat(r, u), Nat.is_eq(j, u))
    case False{}:
      Po.imp_self(B.has_nat(r, u))

def same_up(c: Bool, +th: +List<Bool>, +j: Nat, +u: Nat, +e: {Nat.is_eq(j, u) == c : Bool}, +y: M.Yes(B.bool_at(th, u))) -> M.Yes(Po.imp(c, B.bool_at(th, j))):
  match c:
    case True{}:
      %Equal.sym(Nat, j, u, A.eq_of_is_eq(j, u, e)) : M.Yes(B.bool_at(th, _))
      y
    case False{}:
      {==}

def up_has(ls: +List<Nat>, +th: +List<Bool>, +u: Nat, +y: M.Yes(B.bool_at(th, u))) -> M.Yes(Po.imp(B.has_nat(ls, u), B.has_nat(Ow.up(ls, th), u))):
  match ls:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +o = B.bool_at(th, j)
      +s = Ow.up(r, th)
      +end = B.has_nat(Ow.up_go(o, j, s), u)
      St.two_imp(Nat.is_eq(j, u), B.has_nat(r, u), end, up_head(o, j, s, u, Nat.is_eq(j, u), {==}, same_up(Nat.is_eq(j, u), th, j, u, {==}, y), {==}, St.yes_imp(B.has_nat(s, u))),
        Po.imp_then(B.has_nat(r, u), B.has_nat(s, u), end, up_has(r, th, u, y), up_tail(o, j, s, u)))

def or_turn(a: Bool, b: Bool, +c: Bool, h: M.Yes(a || b), f: M.Yes(Po.imp(b, c))) -> M.Yes(c || a):
  match a b:
    case True{} _:
      Ro.or_r(c, True{}, {==})
    case False{} True{}:
      No.or_l(c, False{}, f)
    case False{} False{}:
      Empty.absurd(M.Yes(c || False{}), M.clash(h))

def item_node(o: Bool, +ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +ys: +List<Nat>, +k: Nat, +e: {B.bool_at(th, k) == o : Bool}, +f: M.Yes(fact(ts, a, ls, nd, k)), +h: M.Yes(Po.has_all(Ow.up(ls, th), ys))) ->
    M.Yes(Po.imp(o, Po.imp(B.bool_at(nd, k), S.want(ts, k, ys)))):
  match o:
    case False{}:
      {==}
    case True{}:
      +pk = G.at(ts, k)
      +us = B.uses_power(B.block_of(pk))
      +near = St.any_near(ts, pk)
      +p1 = Po.imp(us, Co.able(ts, a, k) && G.in_box(pk, G.at(ts, a)))
      +n = B.bool_at(nd, k)
      +hk = B.has_nat(ls, k)
      imp_ex(n, us && (near || hk), S.want(ts, k, ys),
        +j => or_turn(near, hk, B.has_nat(ys, k), M.right(us, near || hk, j), Po.imp_then(hk, B.has_nat(Ow.up(ls, th), k), B.has_nat(ys, k), up_has(ls, th, k, e), Po.has_in(Ow.up(ls, th), ys, k, h))),
        M.right(p1, Po.imp(n, us && (near || hk)), f))

def served_node(m: Nat, +ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +ys: +List<Nat>, +f: M.Yes(facts(m, ts, a, ls, nd)), +h: M.Yes(Po.has_all(Ow.up(ls, th), ys))) -> M.Yes(served(m, ts, nd, th, ys)):
  match m:
    case 0n:
      {==}
    case 1n++k:
      +x = fact(ts, a, ls, nd, k)
      +y = facts(k, ts, a, ls, nd)
      Po.both(item(ts, nd, th, ys, k), served(k, ts, nd, th, ys), item_node(B.bool_at(th, k), ts, a, ls, nd, th, ys, k, {==}, M.left(x, y, f), h), served_node(k, ts, a, ls, nd, th, ys, M.right(x, y, f), h))
