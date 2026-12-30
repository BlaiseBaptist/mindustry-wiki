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
import ./PasteServed.bend as Se
import ./PasteSame.bend as Sa
import ./PasteState.bend as Ss
import ./PasteOrder.bend as Or

# `any_order`: a print with one node is built in any order, with nothing else
# near. If it passes the tests of `fit`, its node then has an allowed list of links
# (PasteAny.Allowed), whichever of equally near buildings the game looks at first.
#
# ls are the buildings that the file's links ks lead to, nd says which blocks need
# power.

def none_even(ts: +List<B.Tile>) -> M.Yes(Li.even(ts, G.none_there(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      none_even(r)

def none_at(ts: +List<B.Tile>, i: Nat) -> {B.bool_at(G.none_there(ts), i) == False{} : Bool}:
  match ts i:
    case Nil{} _:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+j:
      none_at(r, j)

def bare(c: Bool, +a: Nat) -> {Nil{} == St.cell(c, False{}, a, Nil{}) : +List<Nat>}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def none_star(ts: +List<B.Tile>, +k: Nat, +a: Nat) -> {B.no_rows(ts) == St.rows_of(B.tlen(ts), k, a, Nil{}, Nil{}) : +List<B.Row>}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %none_star(r, 1n+k, a) : {B.no_rows(t <> r) == B.Row{St.cell(Nat.is_eq(k, a), False{}, a, Nil{})} <> _ : +List<B.Row>}
      %bare(Nat.is_eq(k, a), a) : {B.no_rows(t <> r) == B.Row{_} <> B.no_rows(r) : +List<B.Row>}
      {==}

# ---- At the end ----

# nd and the count of buildings say of block k what PasteAny.allowed asks.
def suits(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>) -> Bool:
  match qs ls:
    case Con{+q, r} Con{l, more}:
      (Po.imp(Sa.uses(B.block_of(q), l), Nat.is_lt(k, B.tlen(ts)) && B.bool_at(nd, k)) && Po.imp(St.any_near(ts, G.at(ts, k)), Li.beside(ts, 0n, a, q))) && suits(r, more, 1n+k, ts, a, nd)
    case _ _:
      True{}

def item_go(c: Bool, +p: Nat, +ts: +List<B.Tile>, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>, +k: Nat, +e: {Nat.is_eq(k, p) == c : Bool}, +l: M.Yes(Nat.is_lt(k, 1n+p)), +h: M.Yes(Se.item(ts, nd, th, xs, p)),
  r: @+y:M.Yes(Nat.is_lt(k, p)) -> M.Yes(Se.item(ts, nd, th, xs, k))) -> M.Yes(Se.item(ts, nd, th, xs, k)):
  match c:
    case True{}:
      %Equal.sym(Nat, k, p, A.eq_of_is_eq(k, p, e)) : M.Yes(Se.item(ts, nd, th, xs, _))
      h
    case False{}:
      r(An.below(k, p, l, e))

def item_at(m: Nat, +ts: +List<B.Tile>, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>, +k: Nat, +h: M.Yes(Se.served(m, ts, nd, th, xs)), +l: M.Yes(Nat.is_lt(k, m))) -> M.Yes(Se.item(ts, nd, th, xs, k)):
  match m:
    case 0n:
      Empty.absurd(M.Yes(Se.item(ts, nd, th, xs, k)), An.not_lt0(k, l))
    case 1n++p:
      +x = Se.item(ts, nd, th, xs, p)
      +y = Se.served(p, ts, nd, th, xs)
      item_go(Nat.is_eq(k, p), p, ts, nd, th, xs, k, {==}, l, M.left(x, y, h), +z => item_at(p, ts, nd, th, xs, k, M.right(x, y, h), z))

def all_there(ts: +List<B.Tile>, th: +List<Bool>, i: Nat, +h: M.Yes(Or.all_on(th)), +v: M.Yes(Li.even(ts, th)), +l: M.Yes(Nat.is_lt(i, B.tlen(ts)))) -> M.Yes(B.bool_at(th, i)):
  match ts th i:
    case Nil{} _ 0n:
      Empty.absurd(M.Yes(B.bool_at(th, 0n)), M.clash(l))
    case Nil{} _ 1n+j:
      Empty.absurd(M.Yes(B.bool_at(th, 1n+j)), M.clash(l))
    case Con{t, r} Nil{} j:
      Empty.absurd(M.Yes(False{}), M.clash(v))
    case Con{t, r} Con{+o, +os} 0n:
      M.left(o, Or.all_on(os), h)
    case Con{t, r} Con{+o, +os} 1n+j:
      all_there(r, os, j, M.right(o, Or.all_on(os), h), v, l)

def need_go(u: Bool, +lt: Bool, +n: Bool, +w: Bool, h: M.Yes(Po.imp(u, lt && n)), f: @+x:M.Yes(lt) -> M.Yes(Po.imp(n, w))) -> M.Yes(Po.imp(u, w)):
  match u lt n:
    case False{} _ _:
      {==}
    case True{} True{} True{}:
      f({==})
    case True{} True{} False{}:
      Empty.absurd(M.Yes(w), M.clash(h))
    case True{} False{} _:
      Empty.absurd(M.Yes(w), M.clash(h))

def reach_end(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +th: +List<Bool>, +xs: +List<Nat>, +h: M.Yes(suits(qs, ls, k, ts, a, nd)),
  +on: M.Yes(Or.all_on(th)), +v: M.Yes(Li.even(ts, th)), +s: M.Yes(Se.served(B.tlen(ts), ts, nd, th, xs))) -> M.Yes(Li.reached(qs, ls, k, ts, a, Nil{}, xs)):
  match qs ls:
    case Nil{} _:
      {==}
    case Con{q, r} Nil{}:
      {==}
    case Con{+q, +r} Con{+l, +more}:
      +u = Sa.uses(B.block_of(q), l)
      +lt = Nat.is_lt(k, B.tlen(ts))
      +n = B.bool_at(nd, k)
      +near = St.any_near(ts, G.at(ts, k))
      +side = Li.beside(ts, 0n, a, q)
      +hk = B.has_nat(xs, k)
      +one = Po.imp(u, lt && n) && Po.imp(near, side)
      +rest = suits(r, more, 1n+k, ts, a, nd)
      +h1 = {M.left(one, rest, h) : M.Yes(one)}
      Po.both(Po.imp(u, hk || side), Li.reached(r, more, 1n+k, ts, a, Nil{}, xs),
        need_go(u, lt, n, hk || side, M.left(Po.imp(u, lt && n), Po.imp(near, side), h1), +x => Po.imp_then(n, hk || near, hk || side,
          Ro.apply(B.bool_at(th, k), Po.imp(n, hk || near), item_at(B.tlen(ts), ts, nd, th, xs, k, s, x), all_there(ts, th, k, on, v, x)),
          Po.imp_or(hk, near, hk, side, Po.imp_self(hk), M.right(Po.imp(u, lt && n), Po.imp(near, side), h1)))),
        reach_end(r, more, 1n+k, ts, a, nd, th, xs, M.right(one, rest, h), on, v, s))

# The links that stand: a star of an allowed list.
def Done(+rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat) -> Data:
  Sigma<&2, &2, +List<Nat>, xs => M.Both({rs == St.star(B.tlen(ts), a, xs) : +List<B.Row>}, An.Allowed(ts, a, xs))>

def state_done(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +th: +List<Bool>, +on: M.Yes(Or.all_on(th)), +v: M.Yes(Li.even(ts, th)), +la: M.Yes(Nat.is_lt(a, B.tlen(ts))),
  +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +su: M.Yes(suits(ts, H.ways(ts, ts), 0n, ts, a, nd)), s: Ss.State(rs, ts, a, nd, th)) -> Done(rs, ts, a):
  (+xs, two) = s
  (+e, +y) = two
  +c = An.each(xs, ts, a, Nil{})
  +sv = Se.served(B.tlen(ts), ts, nd, th, xs)
  +d1 = Po.imp(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs))
  +d2 = Po.imp(B.bool_at(th, a), sv)
  +ex = {M.left(c, d1 && d2, y) : M.Yes(c)}
  (xs, (e, Po.both(c, Nat.is_lt(B.rlen(xs), 10n) && Li.reached(ts, H.ways(ts, ts), 0n, ts, a, Nil{}, xs), ex, Po.both(Nat.is_lt(B.rlen(xs), 10n), Li.reached(ts, H.ways(ts, ts), 0n, ts, a, Nil{}, xs), Co.few(xs, ts, a, ex, t),
    reach_end(ts, H.ways(ts, ts), 0n, ts, a, nd, th, xs, su, on, v, Or.on_then(B.bool_at(th, a), sv, all_there(ts, th, a, on, v, la), M.right(d1, d2, M.right(c, d1 && d2, y))))))))

def end_done(-rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))),
  +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +su: M.Yes(suits(ts, H.ways(ts, ts), 0n, ts, a, nd)), s: Or.End(rs, ts, a, nd)) -> Done(rs, ts, a):
  (+th, two) = s
  (+y, st) = two
  state_done(rs, ts, a, nd, th, M.left(Or.all_on(th), Li.even(ts, th), y), M.right(Or.all_on(th), Li.even(ts, th), y), la, t, su, st)

law any_order:
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ts: +List<B.Tile>
  for +a: Nat
  for +ks: +List<Game.Link>
  for +ls: +List<Nat>
  for +nd: +List<Bool>
  for +f: M.Yes(Se.facts(B.tlen(ts), ts, a, ls, nd))
  for +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}
  for +la: M.Yes(Nat.is_lt(a, B.tlen(ts)))
  for +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n))
  for +ln: M.Yes(S.lone(ts, 0n, a))
  for +nf: {B.node_of(G.at(ts, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>}
  for +fl: M.Yes(Ow.files(ks, ls, ts, a))
  for +su: M.Yes(suits(ts, H.ways(ts, ts), 0n, ts, a, nd))
  for +ti: M.Yes(B.has_nat(ties, a))
  for +r: M.Yes(Or.runs(order, B.tlen(ts), G.none_there(ts)))
  Done(G.links_made(order, ties, ts), ts, a)

def any_order(order, ties, ts, a, ks, ls, nd, f, na, la, t, ln, nf, fl, su, ti, r):
  end_done(G.links_made(order, ties, ts), ts, a, nd, la, t, su, Or.build_ends(order, B.no_rows(ts), ties, ts, a, ks, ls, nd, G.none_there(ts), none_even(ts), f, na, la, t, ln, nf, fl, ti, r,
    Ss.state_off(B.no_rows(ts), ts, a, nd, G.none_there(ts), Nil{}, none_star(ts, 0n, a), none_at(ts, a), {==}, {==})))
