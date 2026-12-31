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
import ./PasteState.bend as Ss

# `any_order`: a print with one node is built in any order, with nothing else
# near. If it passes the tests of `fit`, its node then has an allowed list of links
# (PasteAny.Allowed), whichever of equally near buildings the game looks at first.

def empty_is(xs: +List<Nat>, h: M.Yes(Ro.is_empty(xs))) -> {xs == Nil{} : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      Empty.absurd({x <> r == Nil{} : +List<Nat>}, M.clash(h))

def away_none(ls: +List<Nat>) -> M.Yes(Ow.away(ls, Nil{})):
  match ls:
    case Nil{}:
      {==}
    case Con{j, r}:
      away_none(r)

def yes_not(b: Bool, e: {b == False{} : Bool}) -> M.Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(False{}), A.true_false(e))
    case False{}:
      {==}

# ---- One building ----

def node_step(+rs: +List<B.Row>, +ties: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +ks: +List<Game.Link>, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +v: M.Yes(Li.even(ts, th)), +f: M.Yes(Se.facts(B.tlen(ts), ts, a, ls, nd)),
  +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(S.lone(ts, 0n, a)),
  +nf: {B.node_of(G.at(ts, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>}, +fl: M.Yes(Ow.files(ks, ls, ts, a)),
  +old: {B.bool_at(th, a) == False{} : Bool}, s: Ss.State(rs, ts, a, nd, th)) ->
    Ss.State(G.finish_one(B.node_of(G.at(ts, a)), ties, G.so_far(ts, G.finished(th, a)), rs, a, G.at(ts, a)), ts, a, nd, G.finished(th, a)):
  (+xs, two) = s
  (+e, +y) = two
  +n = B.tlen(ts)
  +now = G.finished(th, a)
  +ps = G.so_far(ts, now)
  +pa = G.at(ts, a)
  +c = An.each(xs, ts, a, Nil{})
  +d1 = Po.imp(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs))
  +d2 = Po.imp(B.bool_at(th, a), Se.served(n, ts, nd, th, xs))
  +none = {empty_is(xs, Ro.apply(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs), M.left(d1, d2, M.right(c, d1 && d2, y)), yes_not(B.bool_at(th, a), old))) : {xs == Nil{} : +List<Nat>}}
  +rs0 = {(%none : {rs == St.star(n, a, _) : +List<B.Row>}
    e) : {rs == St.star(n, a, Nil{}) : +List<B.Row>}}
  +v2 = {Fa.fin_even(ts, th, a, v) : M.Yes(Li.even(ts, now))}
  %Equal.sym(Maybe<&2, +List<Game.Link>>, B.node_of(pa), Some{ks}, nf) : Ss.State(G.finish_one(_, ties, ps, rs, a, pa), ts, a, nd, now)
  %Equal.sym(+List<B.Row>, rs, St.star(n, a, Nil{}), rs0) : Ss.State(G.after_config(ties, ps, B.node_links(ks, ps, _, a, pa), a, pa), ts, a, nd, now)
  Ss.node_end(B.node_links(ks, ps, St.star(n, a, Nil{}), a, pa), ties, ts, a, ls, nd, now, Fa.fin_here(ts, th, a, v, la), f, v2, na, la, t, ln,
    Ow.node_file(ks, ls, ts, now, a, Nil{}, v2, la, t, {==}, away_none(ls), fl))

def no_need(us: Bool, +nd: Bool, +x: Bool, +w: Bool, +e: {us == False{} : Bool}, h: M.Yes(Po.imp(nd, us && x))) -> M.Yes(Po.imp(nd, w)):
  match us nd:
    case True{} _:
      Empty.absurd(M.Yes(Po.imp(nd, w)), A.true_false(e))
    case False{} True{}:
      Empty.absurd(M.Yes(w), M.clash(h))
    case False{} False{}:
      {==}

def fact_parts(+ts: +List<B.Tile>, +a: Nat, +ls: +List<Nat>, +nd: +List<Bool>, +u: Nat, +h: M.Yes(Se.fact(ts, a, ls, nd, u))) ->
    M.Both(M.Yes(Po.imp(B.uses_power(B.block_of(G.at(ts, u))), Co.able(ts, a, u) && G.in_box(G.at(ts, u), G.at(ts, a)))),
      M.Yes(Po.imp(B.bool_at(nd, u), B.uses_power(B.block_of(G.at(ts, u))) && (St.any_near(ts, G.at(ts, u)) || B.has_nat(ls, u))))):
  +us = B.uses_power(B.block_of(G.at(ts, u)))
  +x = Po.imp(us, Co.able(ts, a, u) && G.in_box(G.at(ts, u), G.at(ts, a)))
  +y = Po.imp(B.bool_at(nd, u), us && (St.any_near(ts, G.at(ts, u)) || B.has_nat(ls, u)))
  (M.left(x, y, h), M.right(x, y, h))

def on_then(on: Bool, +sv: Bool, +e: {on == True{} : Bool}, h: M.Yes(Po.imp(on, sv))) -> M.Yes(sv):
  match on:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(sv), A.false_true(e))

# A block k other than the node; us: it uses power, on: the node stands.
def user_step(us: Bool, on: Bool, +ties: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +ks: +List<Game.Link>, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +v: M.Yes(Li.even(ts, th)), +f: M.Yes(Se.facts(B.tlen(ts), ts, a, ls, nd)),
  +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(S.lone(ts, 0n, a)),
  +nf: {B.node_of(G.at(ts, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>}, +fl: M.Yes(Ow.files(ks, ls, ts, a)),
  +xs: +List<Nat>, +k: Nat, +lk: M.Yes(Nat.is_lt(k, B.tlen(ts))), +ka: {Nat.is_eq(k, a) == False{} : Bool}, +nk: {G.is_node_tile(G.at(ts, k)) == False{} : Bool},
  +eu: {B.uses_power(B.block_of(G.at(ts, k))) == us : Bool}, +eo: {B.bool_at(th, a) == on : Bool}, +y: M.Yes(Ss.inv(ts, a, nd, th, xs)), +ti: M.Yes(B.has_nat(ties, a))) ->
    Ss.State(G.auto_if(us, ties, G.so_far(ts, G.finished(th, k)), St.star(B.tlen(ts), a, xs), k, G.at(ts, k)), ts, a, nd, G.finished(th, k)):
  match us on:
    case False{} True{}:
      +n = B.tlen(ts)
      +now = G.finished(th, k)
      +ps = G.so_far(ts, now)
      +pk = G.at(ts, k)
      +rs = St.star(n, a, xs)
      +sv = Se.served(n, ts, nd, th, xs)
      +c = An.each(xs, ts, a, Nil{})
      +d1 = Po.imp(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs))
      +d2 = Po.imp(B.bool_at(th, a), sv)
      +ex = {M.left(c, d1 && d2, y) : M.Yes(c)}
      +y2 = {M.right(c, d1 && d2, y) : M.Yes(d1 && d2)}
      +p1 = Po.imp(B.uses_power(B.block_of(pk)), Co.able(ts, a, k) && G.in_box(pk, G.at(ts, a)))
      +p2 = Po.imp(B.bool_at(nd, k), B.uses_power(B.block_of(pk)) && (St.any_near(ts, pk) || B.has_nat(ls, k)))
      +fk = {fact_parts(ts, a, ls, nd, k, Se.fact_at(n, ts, a, ls, nd, k, f, lk)) : M.Both(M.Yes(p1), M.Yes(p2))}
      +tnow = {Equal.trans(Bool, B.bool_at(now, a), B.bool_at(th, a), True{}, Fa.fin_other(th, k, a, ka), eo) : {B.bool_at(now, a) == True{} : Bool}}
      Ss.state_on(rs, ts, a, nd, now, xs, {==}, tnow, ex, Se.served_new(n, ts, nd, th, xs, xs, k, No.all_self(xs),
        no_need(B.uses_power(B.block_of(pk)), B.bool_at(nd, k), St.any_near(ts, pk) || B.has_nat(ls, k), S.want(ts, k, xs), eu, No.second(M.Yes(p1), M.Yes(p2), fk)), on_then(B.bool_at(th, a), sv, eo, M.right(d1, d2, y2))))
    case False{} False{}:
      +n = B.tlen(ts)
      +now = G.finished(th, k)
      +ps = G.so_far(ts, now)
      +pk = G.at(ts, k)
      +rs = St.star(n, a, xs)
      +sv = Se.served(n, ts, nd, th, xs)
      +c = An.each(xs, ts, a, Nil{})
      +d1 = Po.imp(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs))
      +d2 = Po.imp(B.bool_at(th, a), sv)
      +ex = {M.left(c, d1 && d2, y) : M.Yes(c)}
      +y2 = {M.right(c, d1 && d2, y) : M.Yes(d1 && d2)}
      +p1 = Po.imp(B.uses_power(B.block_of(pk)), Co.able(ts, a, k) && G.in_box(pk, G.at(ts, a)))
      +p2 = Po.imp(B.bool_at(nd, k), B.uses_power(B.block_of(pk)) && (St.any_near(ts, pk) || B.has_nat(ls, k)))
      +fk = {fact_parts(ts, a, ls, nd, k, Se.fact_at(n, ts, a, ls, nd, k, f, lk)) : M.Both(M.Yes(p1), M.Yes(p2))}
      +tnow = {Equal.trans(Bool, B.bool_at(now, a), B.bool_at(th, a), False{}, Fa.fin_other(th, k, a, ka), eo) : {B.bool_at(now, a) == False{} : Bool}}
      Ss.state_off(rs, ts, a, nd, now, xs, {==}, tnow, ex, Ro.apply(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs), M.left(d1, d2, y2), yes_not(B.bool_at(th, a), eo)))
    case True{} True{}:
      +n = B.tlen(ts)
      +now = G.finished(th, k)
      +ps = G.so_far(ts, now)
      +pk = G.at(ts, k)
      +rs = St.star(n, a, xs)
      +sv = Se.served(n, ts, nd, th, xs)
      +c = An.each(xs, ts, a, Nil{})
      +d1 = Po.imp(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs))
      +d2 = Po.imp(B.bool_at(th, a), sv)
      +ex = {M.left(c, d1 && d2, y) : M.Yes(c)}
      +y2 = {M.right(c, d1 && d2, y) : M.Yes(d1 && d2)}
      +p1 = Po.imp(B.uses_power(B.block_of(pk)), Co.able(ts, a, k) && G.in_box(pk, G.at(ts, a)))
      +p2 = Po.imp(B.bool_at(nd, k), B.uses_power(B.block_of(pk)) && (St.any_near(ts, pk) || B.has_nat(ls, k)))
      +fk = {fact_parts(ts, a, ls, nd, k, Se.fact_at(n, ts, a, ls, nd, k, f, lk)) : M.Both(M.Yes(p1), M.Yes(p2))}
      +tnow = {Equal.trans(Bool, B.bool_at(now, a), B.bool_at(th, a), True{}, Fa.fin_other(th, k, a, ka), eo) : {B.bool_at(now, a) == True{} : Bool}}
      +ab = Co.able(ts, a, k)
      +bx = G.in_box(pk, G.at(ts, a))
      +both = {Ro.apply(B.uses_power(B.block_of(pk)), ab && bx, No.first(M.Yes(p1), M.Yes(p2), fk), eu) : M.Yes(ab && bx)}
      +js = G.by_distance(ties, ps, pk)
      Ss.user_end(G.auto(js, ps, rs, k, pk), ts, a, nd, th, xs, k, B.has_nat(js, a), Ro.apply(B.has_nat(ties, a), B.has_nat(js, a), Ss.in_sorted(ties, ps, pk, a), ti), tnow, on_then(B.bool_at(th, a), sv, eo, M.right(d1, d2, y2)),
        Au.user_auto(js, ts, now, a, k, xs, Fa.fin_even(ts, th, k, v), Fa.fin_here(ts, th, k, v, lk), tnow, nk, na, ka, M.left(ab, bx, both), la, t, ln, M.right(ab, bx, both), ex))
    case True{} False{}:
      +n = B.tlen(ts)
      +now = G.finished(th, k)
      +ps = G.so_far(ts, now)
      +pk = G.at(ts, k)
      +rs = St.star(n, a, xs)
      +sv = Se.served(n, ts, nd, th, xs)
      +c = An.each(xs, ts, a, Nil{})
      +d1 = Po.imp(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs))
      +d2 = Po.imp(B.bool_at(th, a), sv)
      +ex = {M.left(c, d1 && d2, y) : M.Yes(c)}
      +y2 = {M.right(c, d1 && d2, y) : M.Yes(d1 && d2)}
      +p1 = Po.imp(B.uses_power(B.block_of(pk)), Co.able(ts, a, k) && G.in_box(pk, G.at(ts, a)))
      +p2 = Po.imp(B.bool_at(nd, k), B.uses_power(B.block_of(pk)) && (St.any_near(ts, pk) || B.has_nat(ls, k)))
      +fk = {fact_parts(ts, a, ls, nd, k, Se.fact_at(n, ts, a, ls, nd, k, f, lk)) : M.Both(M.Yes(p1), M.Yes(p2))}
      +tnow = {Equal.trans(Bool, B.bool_at(now, a), B.bool_at(th, a), False{}, Fa.fin_other(th, k, a, ka), eo) : {B.bool_at(now, a) == False{} : Bool}}
      Ss.state_off(G.auto(G.by_distance(ties, ps, pk), ps, rs, k, pk), ts, a, nd, now, xs, Ss.idle(G.by_distance(ties, ps, pk), ts, now, a, k, rs, Fa.fin_even(ts, th, k, v), ln, tnow, nk), tnow, ex,
        Ro.apply(Bool.not(B.bool_at(th, a)), Ro.is_empty(xs), M.left(d1, d2, y2), yes_not(B.bool_at(th, a), eo)))

def step(c: Bool, +rs: +List<B.Row>, +ties: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +ks: +List<Game.Link>, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +v: M.Yes(Li.even(ts, th)), +f: M.Yes(Se.facts(B.tlen(ts), ts, a, ls, nd)),
  +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(S.lone(ts, 0n, a)),
  +nf: {B.node_of(G.at(ts, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>}, +fl: M.Yes(Ow.files(ks, ls, ts, a)),
  +k: Nat, +lk: M.Yes(Nat.is_lt(k, B.tlen(ts))), +new: M.Yes(Bool.not(B.bool_at(th, k))), +ec: {Nat.is_eq(k, a) == c : Bool}, +ti: M.Yes(B.has_nat(ties, a)), s: Ss.State(rs, ts, a, nd, th)) ->
    Ss.State(G.finish_one(B.node_of(G.at(ts, k)), ties, G.so_far(ts, G.finished(th, k)), rs, k, G.at(ts, k)), ts, a, nd, G.finished(th, k)):
  match c:
    case True{}:
      +ka = {A.eq_of_is_eq(k, a, ec) : {k == a : Nat}}
      %Equal.sym(Nat, k, a, ka) : Ss.State(G.finish_one(B.node_of(G.at(ts, _)), ties, G.so_far(ts, G.finished(th, _)), rs, _, G.at(ts, _)), ts, a, nd, G.finished(th, _))
      node_step(rs, ties, ts, a, ks, ls, nd, th, v, f, na, la, t, ln, nf, fl, (%ka : {B.bool_at(th, _) == False{} : Bool}
        Ro.not_false(B.bool_at(th, k), new)), s)
    case False{}:
      (+xs, two) = s
      (+e, +y) = two
      +ps = G.so_far(ts, G.finished(th, k))
      +pk = G.at(ts, k)
      +nk = {Fa.contra(G.is_node_tile(pk), Nat.is_eq(k, a), S.lone_at(ts, a, k, ln), yes_not(Nat.is_eq(k, a), ec)) : {G.is_node_tile(pk) == False{} : Bool}}
      %Equal.sym(Maybe<&2, +List<Game.Link>>, B.node_of(pk), None{}, Ss.not_filed(pk, nk)) : Ss.State(G.finish_one(_, ties, ps, rs, k, pk), ts, a, nd, G.finished(th, k))
      %Equal.sym(+List<B.Row>, rs, St.star(B.tlen(ts), a, xs), e) : Ss.State(G.auto_if(B.uses_power(B.block_of(pk)), ties, ps, _, k, pk), ts, a, nd, G.finished(th, k))
      user_step(B.uses_power(B.block_of(pk)), B.bool_at(th, a), ties, ts, a, ks, ls, nd, th, v, f, na, la, t, ln, nf, fl, xs, k, lk, ec, nk, {==}, {==}, y, ti)

# ---- The whole order ----

def all_on(th: +List<Bool>) -> Bool:
  match th:
    case Nil{}:
      True{}
    case Con{o, r}:
      o && all_on(r)

# The order finishes each building that isn't in th once.
def runs(order: +List<Nat>, +n: Nat, +th: +List<Bool>) -> Bool:
  match order:
    case Nil{}:
      all_on(th)
    case Con{+k, r}:
      (Nat.is_lt(k, n) && Bool.not(B.bool_at(th, k))) && runs(r, n, G.finished(th, k))

def End(+rs: +List<B.Row>, +ts: +List<B.Tile>, +a: Nat, +nd: +List<Bool>) -> Data:
  Sigma<&2, &2, +List<Bool>, th => M.Both(M.Yes(all_on(th) && Li.even(ts, th)), Ss.State(rs, ts, a, nd, th))>

def build_ends(order: +List<Nat>, +rs: +List<B.Row>, +ties: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +ks: +List<Game.Link>, +ls: +List<Nat>, +nd: +List<Bool>, +th: +List<Bool>, +v: M.Yes(Li.even(ts, th)), +f: M.Yes(Se.facts(B.tlen(ts), ts, a, ls, nd)),
  +na: {G.is_node_tile(G.at(ts, a)) == True{} : Bool}, +la: M.Yes(Nat.is_lt(a, B.tlen(ts))), +t: M.Yes(Nat.is_lt(Co.open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n)), +ln: M.Yes(S.lone(ts, 0n, a)),
  +nf: {B.node_of(G.at(ts, a)) == Some{ks} : Maybe<&2, +List<Game.Link>>}, +fl: M.Yes(Ow.files(ks, ls, ts, a)),
  +ti: M.Yes(B.has_nat(ties, a)), +r: M.Yes(runs(order, B.tlen(ts), th)), s: Ss.State(rs, ts, a, nd, th)) -> End(G.build(order, ties, ts, th, rs), ts, a, nd):
  match order:
    case Nil{}:
      (th, (Po.both(all_on(th), Li.even(ts, th), r, v), s))
    case Con{+k, +more}:
      +lt = Nat.is_lt(k, B.tlen(ts))
      +new = Bool.not(B.bool_at(th, k))
      +now = G.finished(th, k)
      +h = {M.left(lt && new, runs(more, B.tlen(ts), now), r) : M.Yes(lt && new)}
      build_ends(more, G.finish_one(B.node_of(G.at(ts, k)), ties, G.so_far(ts, now), rs, k, G.at(ts, k)), ties, ts, a, ks, ls, nd, now, Fa.fin_even(ts, th, k, v), f, na, la, t, ln, nf, fl, ti, M.right(lt && new, runs(more, B.tlen(ts), now), r),
        step(Nat.is_eq(k, a), rs, ties, ts, a, ks, ls, nd, th, v, f, na, la, t, ln, nf, fl, k, M.left(lt, new, h), M.right(lt, new, h), {==}, ti, s))

