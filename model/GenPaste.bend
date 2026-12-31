import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLinks.bend as K
import ./GenLit.bend as Li
import ./GenRows.bend as Ro
import ./GenWired.bend as W
import ./Home.bend as H
import ./Machine.bend as M

# What GenLinks.build leaves of a print's links when it is pasted among any other
# blocks, in three steps:
# - before: buildings are finished, none of them a node of the print. Then the nodes
#   have no links (untouched).
# - nodes: the print's nodes are finished in the order of the file. If each finds a
#   building of its list (settles, a computation about the print alone), it gets the
#   same links as with nothing around it (tied).
# - later: any other buildings are finished. No link inside the print goes (kept).

# ---- Before: a node that isn't there gets no link ----

def contra(p: Bool, h: M.Yes(p), n: M.Yes(Bool.not(p))) -> Empty:
  match p:
    case True{}:
      M.clash(n)
    case False{}:
      M.clash(h)

def differs_go(+x: Nat, +y: Nat, c: Bool, +e: {Nat.is_eq(x, y) == c : Bool}, +xs: +List<Nat>, +h: M.Yes(B.has_nat(xs, x)), +n: M.Yes(Bool.not(B.has_nat(xs, y)))) -> M.Yes(Bool.not(c)):
  match c:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.Yes(False{}), contra(B.has_nat(xs, y), (%A.eq_of_is_eq(x, y, e) : M.Yes(B.has_nat(xs, _)); h), n))

def differs(+x: Nat, +y: Nat, +xs: +List<Nat>, +h: M.Yes(B.has_nat(xs, x)), +n: M.Yes(Bool.not(B.has_nat(xs, y)))) -> M.Yes(Bool.not(Nat.is_eq(x, y))):
  differs_go(x, y, Nat.is_eq(x, y), {==}, xs, h, n)

def differs_if(+x: Nat, +y: Nat, +xs: +List<Nat>, c: Bool, +e: {B.has_nat(xs, x) == c : Bool}, +n: M.Yes(Bool.not(B.has_nat(xs, y)))) -> M.Yes(Li.imp(c, Bool.not(Nat.is_eq(x, y)))):
  match c:
    case True{}:
      differs(x, y, xs, e, n)
    case False{}:
      {==}

def imp_any(b: Bool, -c: Bool, h: M.Yes(c)) -> M.Yes(Li.imp(b, c)):
  match b:
    case True{}:
      h
    case False{}:
      {==}

def imp_l(a: Bool, +b: Bool, -c: Bool, h: M.Yes(Li.imp(a, c))) -> M.Yes(Li.imp(Bool.and(a, b), c)):
  match a:
    case True{}:
      imp_any(b, c, h)
    case False{}:
      {==}

def imp_r(a: Bool, +b: Bool, -c: Bool, h: M.Yes(Li.imp(b, c))) -> M.Yes(Li.imp(Bool.and(a, b), c)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def imp_true(a: Bool) -> M.Yes(Li.imp(a, True{})):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def ghost_power(yes: Bool, t: G.Tile) -> M.Yes(Li.imp(G.has_power(G.block_of(K.ghost(yes, t))), yes)):
  match yes t:
    case True{} u:
      imp_true(G.has_power(G.block_of(u)))
    case False{} G.Tile{b, x, y, rot, item, to, links}:
      {==}

# Only finished blocks have power.
def at_power(ps: +List<G.Tile>, +k: Nat, +now: +List<Nat>, i: Nat) -> M.Yes(Li.imp(G.has_power(G.block_of(K.at(K.here(ps, k, now), i))), B.has_nat(now, Nat.add(i, k)))):
  match ps i:
    case Nil{} _:
      {==}
    case Con{t, r} 0n:
      ghost_power(B.has_nat(now, k), t)
    case Con{t, +r} 1n++j:
      %A.add_succ(j, k) : M.Yes(Li.imp(G.has_power(G.block_of(K.at(K.here(r, 1n+k, now), j))), B.has_nat(now, _)))
      at_power(r, 1n+k, now, j)

def spot_power(s: Maybe<&2, G.Spot>, +now: +List<Nat>) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{G.Spot{b, q}}:
      Li.imp(G.has_power(G.block_of(q)), B.has_nat(now, b))

def hit_power(yes: Bool, +k: Nat, +t: G.Tile, -f: Maybe<&2, G.Spot>, +now: +List<Nat>, h: M.Yes(spot_power(Some{G.Spot{k, t}}, now)), g: M.Yes(spot_power(f, now))) -> M.Yes(spot_power(G.hit(yes, k, t, u => f), now)):
  match yes:
    case True{}:
      h
    case False{}:
      g

def find_power(ps: +List<G.Tile>, +k: Nat, +now: +List<Nat>, +x: Nat, +y: Nat) -> M.Yes(spot_power(G.find(K.here(ps, k, now), k, x, y), now)):
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +g = K.ghost(B.has_nat(now, k), t)
      hit_power(G.covers(g, x, y), k, g, G.find(K.here(r, 1n+k, now), 1n+k, x, y), now, ghost_power(B.has_nat(now, k), t), find_power(r, 1n+k, now, x, y))

def link_clean(yes: Bool, +rs: +List<B.Row>, +k: Nat, +j: Nat, +a: Nat, +c: M.Yes(Ro.clean(rs, a)), +n: M.Yes(Bool.not(Nat.is_eq(k, a))), h: M.Yes(Li.imp(yes, Bool.not(Nat.is_eq(j, a))))) ->
    M.Yes(Ro.clean(K.link_if(yes, rs, k, j), a)):
  match yes:
    case True{}:
      Ro.clean_link(rs, a, k, j, c, n, h)
    case False{}:
      c

def toggle_clean(undo: Bool, ok: Bool, +rs: +List<B.Row>, +k: Nat, +j: Nat, +a: Nat, +c: M.Yes(Ro.clean(rs, a)), +n: M.Yes(Bool.not(Nat.is_eq(k, a))),
  g: M.Yes(Li.imp(undo, Bool.not(Nat.is_eq(j, a)))), h: M.Yes(Li.imp(ok, Bool.not(Nat.is_eq(j, a))))) -> M.Yes(Ro.clean(B.toggle_go(undo, ok, rs, k, j), a)):
  match undo ok:
    case True{} _:
      Ro.clean_unlink(rs, a, k, j, c, n, g)
    case False{} True{}:
      Ro.clean_link(rs, a, k, j, c, n, h)
    case False{} False{}:
      c

def relink_clean(s: Maybe<&2, G.Spot>, +rs: +List<B.Row>, +k: Nat, +pa: G.Tile, +x: Nat, +y: Nat, +a: Nat, +now: +List<Nat>, +na: M.Yes(Bool.not(B.has_nat(now, a))),
  +c: M.Yes(Ro.clean(rs, a)), +n: M.Yes(Bool.not(Nat.is_eq(k, a))), h: M.Yes(spot_power(s, now))) -> M.Yes(Ro.clean(G.relink(s, rs, k, pa, x, y), a)):
  match s:
    case None{}:
      c
    case Some{G.Spot{+j, +q}}:
      +ra = B.row_at(rs, k)
      +rb = B.row_at(rs, j)
      +no = Bool.not(Nat.is_eq(j, a))
      +hp = G.has_power(G.block_of(q))
      +more = (G.laser(pa, q) || (G.is_node(G.block_of(q)) && G.laser(q, pa))) &&
        ((Bool.not(G.is_node(G.block_of(q))) || (Nat.is_lt(B.rlen(rb), G.slots(G.block_of(q))) || B.has_nat(rb, k))) && Nat.is_lt(B.rlen(ra), G.slots(G.block_of(pa))))
      toggle_clean(G.own_tile(q, x, y) && B.has_nat(ra, j), W.fit(ra, rb, k, pa, j, q), rs, k, j, a, c, n,
        imp_r(G.own_tile(q, x, y), B.has_nat(ra, j), no, differs_if(j, a, ra, B.has_nat(ra, j), {==}, Ro.none_row(rs, a, k, Ro.clean_none(rs, a, c)))),
        imp_r(Bool.not(Nat.is_eq(k, j)), hp && more, no, imp_l(hp, more, no, Li.imp_then(hp, B.has_nat(now, j), no, h, differs_if(j, a, now, B.has_nat(now, j), {==}, na)))))

def links_clean(ks: +List<Game.Link>, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +pa: G.Tile, +a: Nat, +now: +List<Nat>, +na: M.Yes(Bool.not(B.has_nat(now, a))),
  +c: M.Yes(Ro.clean(rs, a)), +n: M.Yes(Bool.not(Nat.is_eq(k, a)))) -> M.Yes(Ro.clean(G.node_links(ks, K.here(ps, 0n, now), rs, k, pa), a)):
  match ks:
    case Nil{}:
      c
    case Con{Game.Link{+x, +y}, +r}:
      +s = G.find(K.here(ps, 0n, now), 0n, x, y)
      links_clean(r, ps, G.relink(s, rs, k, pa, x, y), k, pa, a, now, na, relink_clean(s, rs, k, pa, x, y, a, now, na, c, n, find_power(ps, 0n, now, x, y)), n)

def auto_clean(js: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, +a: Nat, +now: +List<Nat>, +na: M.Yes(Bool.not(B.has_nat(now, a))),
  +c: M.Yes(Ro.clean(rs, a)), +n: M.Yes(Bool.not(Nat.is_eq(k, a)))) -> M.Yes(Ro.clean(K.auto(js, seen, K.here(ps, 0n, now), rs, k, p), a)):
  match js:
    case Nil{}:
      c
    case Con{+j, +r}:
      +hs = K.here(ps, 0n, now)
      +q = K.at(hs, j)
      +hp = G.has_power(G.block_of(q))
      +more = Bool.not(Nat.is_eq(k, j)) && (K.reach_from(K.is_node_tile(p), seen, p, q) &&
        (Bool.not(B.is_side(G.touching(p, q))) && (K.free(p, rs, k) && (K.free(q, rs, j) && Bool.not(K.joined(hs, rs, j, k))))))
      +no = Bool.not(Nat.is_eq(j, a))
      auto_clean(r, seen, ps, K.link_if(K.links_to(seen, hs, rs, k, p, j, q), rs, k, j), k, p, a, now, na,
        link_clean(hp && more, rs, k, j, a, c, n, imp_l(hp, more, no, Li.imp_then(hp, B.has_nat(now, j), no,
          (%A.add_zero(j) : M.Yes(Li.imp(hp, B.has_nat(now, _))); at_power(ps, 0n, now, j)), differs_if(j, a, now, B.has_nat(now, j), {==}, na)))), n)

def auto_if_clean(yes: Bool, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, +a: Nat, +now: +List<Nat>, +na: M.Yes(Bool.not(B.has_nat(now, a))),
  +c: M.Yes(Ro.clean(rs, a)), +n: M.Yes(Bool.not(Nat.is_eq(k, a)))) -> M.Yes(Ro.clean(K.auto_if(yes, ties, seen, K.here(ps, 0n, now), rs, k, p), a)):
  match yes:
    case True{}:
      auto_clean(K.by_distance(ties, K.here(ps, 0n, now), p), seen, ps, rs, k, p, a, now, na, c, n)
    case False{}:
      c

def finish_clean(ks: Maybe<&2, +List<Game.Link>>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, +a: Nat, +now: +List<Nat>,
  +na: M.Yes(Bool.not(B.has_nat(now, a))), +c: M.Yes(Ro.clean(rs, a)), +n: M.Yes(Bool.not(Nat.is_eq(k, a)))) -> M.Yes(Ro.clean(K.finish_one(ks, ties, seen, K.here(ps, 0n, now), rs, k, p), a)):
  match ks:
    case Some{+links}:
      +r1 = G.node_links(links, K.here(ps, 0n, now), rs, k, p)
      auto_if_clean(K.linkless(B.row_at(r1, k)), ties, seen, ps, r1, k, p, a, now, na, links_clean(links, ps, rs, k, p, a, now, na, c, n), n)
    case None{}:
      auto_if_clean(G.uses_power(G.block_of(p)), ties, seen, ps, rs, k, p, a, now, na, c, n)

def nor(a: Bool, -b: Bool, h: M.Yes(Bool.not(a)), k: M.Yes(Bool.not(b))) -> M.Yes(Bool.not(a || b)):
  match a:
    case True{}:
      h
    case False{}:
      k

# What isn't built has no links, whatever else is.
def untouched(order: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +done: +List<Nat>, +rs: +List<B.Row>, +a: Nat,
  +n: M.Yes(Bool.not(B.has_nat(order, a))), +d: M.Yes(Bool.not(B.has_nat(done, a))), +c: M.Yes(Ro.clean(rs, a))) -> M.Yes(Ro.clean(K.build(order, ties, seen, ps, done, rs), a)):
  match order:
    case Nil{}:
      c
    case Con{+k, +r}:
      +now = {k <> done : +List<Nat>}
      +p = K.at(ps, k)
      +ka = {Ro.not_l(Nat.is_eq(k, a), B.has_nat(r, a), n) : M.Yes(Bool.not(Nat.is_eq(k, a)))}
      +na = {nor(Nat.is_eq(k, a), B.has_nat(done, a), ka, d) : M.Yes(Bool.not(B.has_nat(now, a)))}
      untouched(r, ties, seen, ps, now, K.finish_one(G.node_of(p), ties, seen, K.here(ps, 0n, now), rs, k, p), a, Ro.not_r(Nat.is_eq(k, a), B.has_nat(r, a), n), na,
        finish_clean(G.node_of(p), ties, seen, ps, rs, k, p, a, now, na, c, ka))

def none_start(ps: +List<G.Tile>, +a: Nat) -> M.Yes(Ro.none(G.no_rows(ps), a)):
  match ps:
    case Nil{}:
      {==}
    case Con{t, r}:
      none_start(r, a)

def clean_start(+ps: +List<G.Tile>, +a: Nat) -> M.Yes(Ro.clean(G.no_rows(ps), a)):
  Li.both(Ro.is_empty(B.row_at(G.no_rows(ps), a)), Ro.none(G.no_rows(ps), a),
    (%Equal.sym(+List<Nat>, B.row_at(G.no_rows(ps), a), Nil{}, W.none_row(ps, a)) : M.Yes(Ro.is_empty(_)); {==}), none_start(ps, a))

# ---- There is a row for every block ----

def long(ts: +List<G.Tile>, rs: +List<B.Row>) -> Bool:
  match ts rs:
    case Nil{} _:
      True{}
    case Con{t, r} Nil{}:
      False{}
    case Con{t, r} Con{x, s}:
      long(r, s)

def long_set(ts: +List<G.Tile>, rs: +List<B.Row>, i: Nat, +ys: +List<Nat>, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, B.set_row(rs, i, ys))):
  match ts rs i:
    case Nil{} _ _:
      {==}
    case Con{t, r} Nil{} j:
      Empty.absurd(M.Yes(long(t <> r, B.set_row(Nil{}, j, ys))), M.clash(h))
    case Con{t, r} Con{x, s} 0n:
      h
    case Con{t, r} Con{x, s} 1n+j:
      long_set(r, s, j, ys, h)

def long_link(+ts: +List<G.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, B.link(rs, a, b))):
  +one = B.link_one(rs, a, b)
  long_set(ts, one, b, B.with(B.row_at(one, b), a), long_set(ts, rs, a, B.with(B.row_at(rs, a), b), h))

def long_toggle(undo: Bool, ok: Bool, +ts: +List<G.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, B.toggle_go(undo, ok, rs, a, b))):
  match undo ok:
    case True{} _:
      +one = B.unlink_one(rs, a, b)
      long_set(ts, one, b, B.without(B.row_at(one, b), a), long_set(ts, rs, a, B.without(B.row_at(rs, a), b), h))
    case False{} True{}:
      long_link(ts, rs, a, b, h)
    case False{} False{}:
      h

def long_relink(s: Maybe<&2, G.Spot>, +ts: +List<G.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: G.Tile, +x: Nat, +y: Nat, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, G.relink(s, rs, a, pa, x, y))):
  match s:
    case None{}:
      h
    case Some{G.Spot{+j, +q}}:
      long_toggle(G.own_tile(q, x, y) && B.has_nat(B.row_at(rs, a), j), W.fit(B.row_at(rs, a), B.row_at(rs, j), a, pa, j, q), ts, rs, a, j, h)

def long_links(ks: +List<Game.Link>, +ts: +List<G.Tile>, +hs: +List<G.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: G.Tile, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, G.node_links(ks, hs, rs, a, pa))):
  match ks:
    case Nil{}:
      h
    case Con{Game.Link{+x, +y}, +r}:
      long_links(r, ts, hs, G.relink(G.find(hs, 0n, x, y), rs, a, pa, x, y), a, pa, long_relink(G.find(hs, 0n, x, y), ts, rs, a, pa, x, y, h))

def long_if(yes: Bool, +ts: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +j: Nat, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, K.link_if(yes, rs, k, j))):
  match yes:
    case True{}:
      long_link(ts, rs, k, j, h)
    case False{}:
      h

def long_auto(js: +List<Nat>, +ts: +List<G.Tile>, +seen: Nat, +hs: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, K.auto(js, seen, hs, rs, k, p))):
  match js:
    case Nil{}:
      h
    case Con{+j, +r}:
      +yes = K.links_to(seen, hs, rs, k, p, j, K.at(hs, j))
      long_auto(r, ts, seen, hs, K.link_if(yes, rs, k, j), k, p, long_if(yes, ts, rs, k, j, h))

def long_auto_if(yes: Bool, +ts: +List<G.Tile>, +ties: +List<Nat>, +seen: Nat, +hs: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, h: M.Yes(long(ts, rs))) -> M.Yes(long(ts, K.auto_if(yes, ties, seen, hs, rs, k, p))):
  match yes:
    case True{}:
      long_auto(K.by_distance(ties, hs, p), ts, seen, hs, rs, k, p, h)
    case False{}:
      h

def long_finish(ks: Maybe<&2, +List<Game.Link>>, +ts: +List<G.Tile>, +ties: +List<Nat>, +seen: Nat, +hs: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, h: M.Yes(long(ts, rs))) ->
    M.Yes(long(ts, K.finish_one(ks, ties, seen, hs, rs, k, p))):
  match ks:
    case Some{+links}:
      +r1 = G.node_links(links, hs, rs, k, p)
      long_auto_if(K.linkless(B.row_at(r1, k)), ts, ties, seen, hs, r1, k, p, long_links(links, ts, hs, rs, k, p, h))
    case None{}:
      long_auto_if(G.uses_power(G.block_of(p)), ts, ties, seen, hs, rs, k, p, h)

def long_build(order: +List<Nat>, +ts: +List<G.Tile>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +done: +List<Nat>, +rs: +List<B.Row>, h: M.Yes(long(ts, rs))) ->
    M.Yes(long(ts, K.build(order, ties, seen, ps, done, rs))):
  match order:
    case Nil{}:
      h
    case Con{+k, +r}:
      +now = {k <> done : +List<Nat>}
      +p = K.at(ps, k)
      long_build(r, ts, ties, seen, ps, now, K.finish_one(G.node_of(p), ties, seen, K.here(ps, 0n, now), rs, k, p), long_finish(G.node_of(p), ts, ties, seen, K.here(ps, 0n, now), rs, k, p, h))

def long_start(ts: +List<G.Tile>, +ws: +List<G.Tile>) -> M.Yes(long(ts, G.no_rows(Li.joined(ts, ws)))):
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      long_start(r, ws)

# ---- The print's own nodes: the same links as on empty ground ----

def node_at(ts: +List<G.Tile>, i: Nat) -> Bool:
  match ts i:
    case Nil{} _:
      False{}
    case Con{t, r} 0n:
      K.is_node_tile(t)
    case Con{t, r} 1n+j:
      node_at(r, j)

# The links of a node are the same; other blocks may have more.
def kin(node: Bool, xs: +List<Nat>, ys: +List<Nat>) -> Bool:
  match node:
    case True{}:
      M.same_nats(xs, ys)
    case False{}:
      Li.has_all(xs, ys)

def kin_at(ts: +List<G.Tile>, i: Nat, xs: +List<Nat>, ys: +List<Nat>) -> Bool:
  match ts i:
    case Nil{} _:
      True{}
    case Con{t, r} 0n:
      kin(K.is_node_tile(t), xs, ys)
    case Con{t, r} 1n+j:
      kin_at(r, j, xs, ys)

# rs0: the links of the print alone; rs: those among other blocks.
def tied(ts: +List<G.Tile>, rs0: +List<B.Row>, rs: +List<B.Row>) -> Bool:
  match ts rs0 rs:
    case Nil{} Nil{} _:
      True{}
    case Nil{} Con{x, a} _:
      False{}
    case Con{t, r} Nil{} _:
      False{}
    case Con{t, r} Con{x, a} Nil{}:
      False{}
    case Con{t, r} Con{B.Row{xs}, a} Con{B.Row{ys}, b}:
      kin(K.is_node_tile(t), xs, ys) && tied(r, a, b)

def nats_eq(xs: +List<Nat>, ys: +List<Nat>, +h: M.Yes(M.same_nats(xs, ys))) -> {xs == ys : +List<Nat>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, s}:
      Empty.absurd({Nil{} == y <> s : +List<Nat>}, M.clash(h))
    case Con{x, r} Nil{}:
      Empty.absurd({x <> r == Nil{} : +List<Nat>}, M.clash(h))
    case Con{+x, +r} Con{+y, +s}:
      %nats_eq(r, s, M.right(Nat.is_eq(x, y), M.same_nats(r, s), h)) : {x <> r == y <> _ : +List<Nat>}
      %A.eq_of_is_eq(x, y, M.left(Nat.is_eq(x, y), M.same_nats(r, s), h)) : {x <> r == _ <> r : +List<Nat>}
      {==}

def nats_self(xs: +List<Nat>) -> M.Yes(M.same_nats(xs, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Li.both(Nat.is_eq(x, x), M.same_nats(r, r), A.is_eq_refl(x), nats_self(r))

def nats_same(+xs: +List<Nat>, +ys: +List<Nat>, +e: {xs == ys : +List<Nat>}) -> M.Yes(M.same_nats(xs, ys)):
  %e : M.Yes(M.same_nats(xs, _))
  nats_self(xs)

def all_app(xs: +List<Nat>, +zs: +List<Nat>, +b: Nat, +h: M.Yes(Li.has_all(xs, zs)), +g: M.Yes(B.has_nat(zs, b))) -> M.Yes(Li.has_all(List.append(&2, Nat, xs, [b]), zs)):
  match xs:
    case Nil{}:
      Li.both(B.has_nat(zs, b), True{}, g, {==})
    case Con{+x, +r}:
      Li.both(B.has_nat(zs, x), Li.has_all(List.append(&2, Nat, r, [b]), zs), M.left(B.has_nat(zs, x), Li.has_all(r, zs), h), all_app(r, zs, b, M.right(B.has_nat(zs, x), Li.has_all(r, zs), h), g))

def new_all(c: Bool, +xs: +List<Nat>, +zs: +List<Nat>, +b: Nat, +h: M.Yes(Li.has_all(xs, zs)), +g: M.Yes(B.has_nat(zs, b))) -> M.Yes(Li.has_all(B.add_new(c, xs, b), zs)):
  match c:
    case True{}:
      h
    case False{}:
      all_app(xs, zs, b, h, g)

def kin_with(node: Bool, +xs: +List<Nat>, +ys: +List<Nat>, +b: Nat, +h: M.Yes(kin(node, xs, ys))) -> M.Yes(kin(node, B.with(xs, b), B.with(ys, b))):
  match node:
    case True{}:
      nats_same(B.with(xs, b), B.with(ys, b), Equal.cong(+List<Nat>, +List<Nat>, z => B.with(z, b), xs, ys, nats_eq(xs, ys, h)))
    case False{}:
      new_all(B.has_nat(xs, b), xs, B.with(ys, b), b, Ro.all_with(xs, ys, b, h), Ro.with_last(ys, b))

def drop_all(c: Bool, +x: Nat, +b: Nat, +e: {Nat.is_eq(x, b) == c : Bool}, +rest: +List<Nat>, +ys: +List<Nat>, +h: M.Yes(B.has_nat(ys, x)), +g: M.Yes(Li.has_all(rest, B.without(ys, b)))) ->
    M.Yes(Li.has_all(B.drop_if(c, x, rest), B.without(ys, b))):
  match c:
    case True{}:
      g
    case False{}:
      Li.both(B.has_nat(B.without(ys, b), x), Li.has_all(rest, B.without(ys, b)),
        Ro.apply(B.has_nat(ys, x), B.has_nat(B.without(ys, b), x), Ro.without_has(ys, b, x, H.eq_turn(x, b, (%Equal.sym(Bool, Nat.is_eq(x, b), False{}, e) : M.Yes(Bool.not(_)); {==}))), h), g)

def all_off(xs: +List<Nat>, +ys: +List<Nat>, +b: Nat, +h: M.Yes(Li.has_all(xs, ys))) -> M.Yes(Li.has_all(B.without(xs, b), B.without(ys, b))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      drop_all(Nat.is_eq(x, b), x, b, {==}, B.without(r, b), ys, M.left(B.has_nat(ys, x), Li.has_all(r, ys), h), all_off(r, ys, b, M.right(B.has_nat(ys, x), Li.has_all(r, ys), h)))

def kin_without(node: Bool, +xs: +List<Nat>, +ys: +List<Nat>, +b: Nat, +h: M.Yes(kin(node, xs, ys))) -> M.Yes(kin(node, B.without(xs, b), B.without(ys, b))):
  match node:
    case True{}:
      nats_same(B.without(xs, b), B.without(ys, b), Equal.cong(+List<Nat>, +List<Nat>, z => B.without(z, b), xs, ys, nats_eq(xs, ys, h)))
    case False{}:
      all_off(xs, ys, b, h)

def at_with(ts: +List<G.Tile>, i: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +b: Nat, +h: M.Yes(kin_at(ts, i, xs, ys))) -> M.Yes(kin_at(ts, i, B.with(xs, b), B.with(ys, b))):
  match ts i:
    case Nil{} _:
      {==}
    case Con{t, r} 0n:
      kin_with(K.is_node_tile(t), xs, ys, b, h)
    case Con{t, r} 1n+j:
      at_with(r, j, xs, ys, b, h)

def at_without(ts: +List<G.Tile>, i: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +b: Nat, +h: M.Yes(kin_at(ts, i, xs, ys))) -> M.Yes(kin_at(ts, i, B.without(xs, b), B.without(ys, b))):
  match ts i:
    case Nil{} _:
      {==}
    case Con{t, r} 0n:
      kin_without(K.is_node_tile(t), xs, ys, b, h)
    case Con{t, r} 1n+j:
      at_without(r, j, xs, ys, b, h)

def tied_row(ts: +List<G.Tile>, rs0: +List<B.Row>, rs: +List<B.Row>, i: Nat, +h: M.Yes(tied(ts, rs0, rs))) -> M.Yes(kin_at(ts, i, B.row_at(rs0, i), B.row_at(rs, i))):
  match ts rs0 rs i:
    case Nil{} _ _ _:
      {==}
    case Con{t, r} Nil{} b j:
      Empty.absurd(M.Yes(kin_at(t <> r, j, B.row_at(Nil{}, j), B.row_at(b, j))), M.clash(h))
    case Con{t, r} Con{x, a} Nil{} j:
      Empty.absurd(M.Yes(kin_at(t <> r, j, B.row_at(x <> a, j), B.row_at(Nil{}, j))), M.clash(h))
    case Con{+t, +r} Con{B.Row{+xs}, +a} Con{B.Row{+ys}, +b} 0n:
      M.left(kin(K.is_node_tile(t), xs, ys), tied(r, a, b), h)
    case Con{+t, +r} Con{B.Row{+xs}, +a} Con{B.Row{+ys}, +b} 1n+j:
      tied_row(r, a, b, j, M.right(kin(K.is_node_tile(t), xs, ys), tied(r, a, b), h))

def tied_set(ts: +List<G.Tile>, rs0: +List<B.Row>, rs: +List<B.Row>, i: Nat, +us: +List<Nat>, +vs: +List<Nat>, +h: M.Yes(tied(ts, rs0, rs)), +k: M.Yes(kin_at(ts, i, us, vs))) ->
    M.Yes(tied(ts, B.set_row(rs0, i, us), B.set_row(rs, i, vs))):
  match ts rs0 rs i:
    case Nil{} Nil{} _ _:
      {==}
    case Nil{} Con{x, a} b j:
      Empty.absurd(M.Yes(tied(Nil{}, B.set_row(x <> a, j, us), B.set_row(b, j, vs))), M.clash(h))
    case Con{t, r} Nil{} b j:
      Empty.absurd(M.Yes(tied(t <> r, B.set_row(Nil{}, j, us), B.set_row(b, j, vs))), M.clash(h))
    case Con{t, r} Con{x, a} Nil{} j:
      Empty.absurd(M.Yes(tied(t <> r, B.set_row(x <> a, j, us), B.set_row(Nil{}, j, vs))), M.clash(h))
    case Con{+t, +r} Con{B.Row{+xs}, +a} Con{B.Row{+ys}, +b} 0n:
      Li.both(kin(K.is_node_tile(t), us, vs), tied(r, a, b), k, M.right(kin(K.is_node_tile(t), xs, ys), tied(r, a, b), h))
    case Con{+t, +r} Con{B.Row{+xs}, +a} Con{B.Row{+ys}, +b} 1n++j:
      Li.both(kin(K.is_node_tile(t), xs, ys), tied(r, B.set_row(a, j, us), B.set_row(b, j, vs)), M.left(kin(K.is_node_tile(t), xs, ys), tied(r, a, b), h),
        tied_set(r, a, b, j, us, vs, M.right(kin(K.is_node_tile(t), xs, ys), tied(r, a, b), h), k))

def tied_one(+ts: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h: M.Yes(tied(ts, rs0, rs))) -> M.Yes(tied(ts, B.link_one(rs0, a, b), B.link_one(rs, a, b))):
  tied_set(ts, rs0, rs, a, B.with(B.row_at(rs0, a), b), B.with(B.row_at(rs, a), b), h, at_with(ts, a, B.row_at(rs0, a), B.row_at(rs, a), b, tied_row(ts, rs0, rs, a, h)))

def tied_off(+ts: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h: M.Yes(tied(ts, rs0, rs))) -> M.Yes(tied(ts, B.unlink_one(rs0, a, b), B.unlink_one(rs, a, b))):
  tied_set(ts, rs0, rs, a, B.without(B.row_at(rs0, a), b), B.without(B.row_at(rs, a), b), h, at_without(ts, a, B.row_at(rs0, a), B.row_at(rs, a), b, tied_row(ts, rs0, rs, a, h)))

def tied_toggle(undo: Bool, ok: Bool, +ts: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h: M.Yes(tied(ts, rs0, rs))) ->
    M.Yes(tied(ts, B.toggle_go(undo, ok, rs0, a, b), B.toggle_go(undo, ok, rs, a, b))):
  match undo ok:
    case True{} _:
      tied_off(ts, B.unlink_one(rs0, a, b), B.unlink_one(rs, a, b), b, a, tied_off(ts, rs0, rs, a, b, h))
    case False{} True{}:
      tied_one(ts, B.link_one(rs0, a, b), B.link_one(rs, a, b), b, a, tied_one(ts, rs0, rs, a, b, h))
    case False{} False{}:
      h

def kin_eq(node: Bool, +xs: +List<Nat>, +ys: +List<Nat>, n: M.Yes(node), h: M.Yes(kin(node, xs, ys))) -> {xs == ys : +List<Nat>}:
  match node:
    case True{}:
      nats_eq(xs, ys, h)
    case False{}:
      Empty.absurd({xs == ys : +List<Nat>}, M.clash(n))

def node_eq(ts: +List<G.Tile>, i: Nat, +xs: +List<Nat>, +ys: +List<Nat>, n: M.Yes(node_at(ts, i)), h: M.Yes(kin_at(ts, i, xs, ys))) -> {xs == ys : +List<Nat>}:
  match ts i:
    case Nil{} j:
      Empty.absurd({xs == ys : +List<Nat>}, M.clash(n))
    case Con{t, r} 0n:
      kin_eq(K.is_node_tile(t), xs, ys, n, h)
    case Con{t, r} 1n+j:
      node_eq(r, j, xs, ys, n, h)

def same_row(+ts: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +i: Nat, +n: M.Yes(node_at(ts, i)), +h: M.Yes(tied(ts, rs0, rs))) -> {B.row_at(rs0, i) == B.row_at(rs, i) : +List<Nat>}:
  node_eq(ts, i, B.row_at(rs0, i), B.row_at(rs, i), n, tied_row(ts, rs0, rs, i, h))

# Only a node's slots are counted, and its links are the same.
def room(+xs: +List<Nat>, +s: Nat, +a: Nat) -> Bool:
  Nat.is_lt(B.rlen(xs), s) || B.has_nat(xs, a)

def slot_same(node: Bool, +ts: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +b: Nat, +s: Nat, +a: Nat, n: M.Yes(Li.imp(node, node_at(ts, b))), +h: M.Yes(tied(ts, rs0, rs))) ->
    {Bool.not(node) || room(B.row_at(rs0, b), s, a) == Bool.not(node) || room(B.row_at(rs, b), s, a) : Bool}:
  match node:
    case True{}:
      Equal.cong(+List<Nat>, Bool, z => False{} || (Nat.is_lt(B.rlen(z), s) || B.has_nat(z, a)), B.row_at(rs0, b), B.row_at(rs, b), same_row(ts, rs0, rs, b, n, h))
    case False{}:
      {==}

# If the block found is a node, it is one of ts.
def spot_node(s: Maybe<&2, G.Spot>, +ts: +List<G.Tile>) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{G.Spot{b, q}}:
      Li.imp(G.is_node(G.block_of(q)), node_at(ts, b))

def relink_tied(s: Maybe<&2, G.Spot>, +ts: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +pa: G.Tile, +x: Nat, +y: Nat,
  +h: M.Yes(tied(ts, rs0, rs)), +n: M.Yes(node_at(ts, a)), +g: M.Yes(spot_node(s, ts))) -> M.Yes(tied(ts, G.relink(s, rs0, a, pa, x, y), G.relink(s, rs, a, pa, x, y))):
  match s:
    case None{}:
      h
    case Some{G.Spot{+b, +q}}:
      +own = G.own_tile(q, x, y)
      +ra0 = B.row_at(rs0, a)
      +ra = B.row_at(rs, a)
      +rb0 = B.row_at(rs0, b)
      +rb = B.row_at(rs, b)
      +nq = G.is_node(G.block_of(q))
      +sq = G.slots(G.block_of(q))
      +out = B.toggle_go(own && B.has_nat(ra0, b), W.fit(ra0, rb0, a, pa, b, q), rs0, a, b)
      %same_row(ts, rs0, rs, a, n, h) : M.Yes(tied(ts, out, B.toggle_go(own && B.has_nat(_, b), W.fit(_, rb, a, pa, b, q), rs, a, b)))
      %slot_same(nq, ts, rs0, rs, b, sq, a, g, h) :
        M.Yes(tied(ts, out, B.toggle_go(own && B.has_nat(ra0, b), Bool.not(Nat.is_eq(a, b)) && (G.has_power(G.block_of(q)) && ((G.laser(pa, q) || (nq && G.laser(q, pa))) &&
          (_ && Nat.is_lt(B.rlen(ra0), G.slots(G.block_of(pa)))))), rs, a, b)))
      tied_toggle(own && B.has_nat(ra0, b), W.fit(ra0, rb0, a, pa, b, q), ts, rs0, rs, a, b, h)

# The same, counted from k.
def node_in(ts: +List<G.Tile>, +k: Nat, +b: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      (Nat.is_eq(k, b) && K.is_node_tile(t)) || node_in(r, 1n+k, b)

def in_zero(ts: +List<G.Tile>, +k: Nat) -> {node_in(ts, 1n+k, 0n) == False{} : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      in_zero(r, 1n+k)

def in_next(ts: +List<G.Tile>, +k: Nat, +b: Nat) -> {node_in(ts, 1n+k, 1n+b) == node_in(ts, k, b) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(Bool, Bool, z => (Nat.is_eq(k, b) && K.is_node_tile(t)) || z, node_in(r, 2n+k, 1n+b), node_in(r, 1n+k, b), in_next(r, 1n+k, b))

def or_none(a: Bool) -> {a || False{} == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def in_at(ts: +List<G.Tile>, b: Nat) -> {node_in(ts, 0n, b) == node_at(ts, b) : Bool}:
  match ts b:
    case Nil{} _:
      {==}
    case Con{+t, +r} 0n:
      %Equal.sym(Bool, node_in(r, 1n, 0n), False{}, in_zero(r, 0n)) : {K.is_node_tile(t) || _ == K.is_node_tile(t) : Bool}
      or_none(K.is_node_tile(t))
    case Con{+t, +r} 1n++j:
      Equal.trans(Bool, node_in(r, 1n, 1n+j), node_in(r, 0n, j), node_at(r, j), in_next(r, 0n, j), in_at(r, j))

def spot_in(s: Maybe<&2, G.Spot>, +ts: +List<G.Tile>, +k: Nat) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{G.Spot{b, q}}:
      Li.imp(G.is_node(G.block_of(q)), node_in(ts, k, b))

def ghost_node(yes: Bool, t: G.Tile) -> M.Yes(Li.imp(G.is_node(G.block_of(K.ghost(yes, t))), K.is_node_tile(t))):
  match yes t:
    case True{} u:
      Li.imp_self(K.is_node_tile(u))
    case False{} G.Tile{b, x, y, rot, item, to, links}:
      {==}

def imp_more(a: Bool, b: Bool, -c: Bool, h: M.Yes(Li.imp(a, c))) -> M.Yes(Li.imp(a, b || c)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      h
    case False{} _:
      {==}

def spot_later(s: Maybe<&2, G.Spot>, +t: G.Tile, +r: +List<G.Tile>, +k: Nat, h: M.Yes(spot_in(s, r, 1n+k))) -> M.Yes(spot_in(s, t <> r, k)):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+b, +q}}:
      imp_more(G.is_node(G.block_of(q)), Nat.is_eq(k, b) && K.is_node_tile(t), node_in(r, 1n+k, b), h)

def imp_first(a: Bool, b: Bool, -c: Bool, h: M.Yes(Li.imp(a, b))) -> M.Yes(Li.imp(a, b || c)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(M.Yes(c), M.clash(h))
    case False{} _:
      {==}

def hit_in(yes: Bool, +k: Nat, +g: G.Tile, -f: Maybe<&2, G.Spot>, +ts: +List<G.Tile>, h: M.Yes(spot_in(Some{G.Spot{k, g}}, ts, k)), i: M.Yes(spot_in(f, ts, k))) -> M.Yes(spot_in(G.hit(yes, k, g, u => f), ts, k)):
  match yes:
    case True{}:
      h
    case False{}:
      i

def find_in(ts: +List<G.Tile>, +k: Nat, +now: +List<Nat>, +x: Nat, +y: Nat) -> M.Yes(spot_in(G.find(K.here(ts, k, now), k, x, y), ts, k)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +g = K.ghost(B.has_nat(now, k), t)
      +rest = G.find(K.here(r, 1n+k, now), 1n+k, x, y)
      hit_in(G.covers(g, x, y), k, g, rest, t <> r,
        (%Equal.sym(Bool, Nat.is_eq(k, k), True{}, A.is_eq_refl(k)) : M.Yes(Li.imp(G.is_node(G.block_of(g)), (_ && K.is_node_tile(t)) || node_in(r, 1n+k, k)))
         imp_first(G.is_node(G.block_of(g)), K.is_node_tile(t), node_in(r, 1n+k, k), ghost_node(B.has_nat(now, k), t))),
        spot_later(rest, t, r, k, find_in(r, 1n+k, now, x, y)))

def spot_ok(s: Maybe<&2, G.Spot>, +ts: +List<G.Tile>, h: M.Yes(spot_in(s, ts, 0n))) -> M.Yes(spot_node(s, ts)):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+b, +q}}:
      %in_at(ts, b) : M.Yes(Li.imp(G.is_node(G.block_of(q)), _))
      h

def links_tied(ks: +List<Game.Link>, +ts: +List<G.Tile>, +now: +List<Nat>, +vs: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +pa: G.Tile,
  +h: M.Yes(tied(ts, rs0, rs)), +n: M.Yes(node_at(ts, a)), +l: M.Yes(W.all_land(ks, K.here(ts, 0n, now)))) ->
    M.Yes(tied(ts, G.node_links(ks, K.here(ts, 0n, now), rs0, a, pa), G.node_links(ks, Li.joined(K.here(ts, 0n, now), vs), rs, a, pa))):
  match ks:
    case Nil{}:
      h
    case Con{Game.Link{+x, +y}, +r}:
      +hs = K.here(ts, 0n, now)
      +s = G.find(hs, 0n, x, y)
      +f = W.found(s)
      %Equal.sym(Maybe<&2, G.Spot>, G.find(Li.joined(hs, vs), 0n, x, y), s, W.find_app(hs, vs, 0n, x, y, M.left(f, W.all_land(r, hs), l))) :
        M.Yes(tied(ts, G.node_links(r, hs, G.relink(s, rs0, a, pa, x, y), a, pa), G.node_links(r, Li.joined(hs, vs), G.relink(_, rs, a, pa, x, y), a, pa)))
      links_tied(r, ts, now, vs, G.relink(s, rs0, a, pa, x, y), G.relink(s, rs, a, pa, x, y), a, pa,
        relink_tied(s, ts, rs0, rs, a, pa, x, y, h, n, spot_ok(s, ts, find_in(ts, 0n, now, x, y))), n, M.right(f, W.all_land(r, hs), l))

# ---- What stands, with other blocks added ----

def here_app(ts: +List<G.Tile>, +ws: +List<G.Tile>, +k: Nat, +now: +List<Nat>) ->
    {K.here(Li.joined(ts, ws), k, now) == Li.joined(K.here(ts, k, now), K.here(ws, Nat.add(G.tlen(ts), k), now)) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +g = K.ghost(B.has_nat(now, k), t)
      %A.add_succ(G.tlen(r), k) : {g <> K.here(Li.joined(r, ws), 1n+k, now) == g <> Li.joined(K.here(r, 1n+k, now), K.here(ws, _, now)) : +List<G.Tile>}
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => g <> z, K.here(Li.joined(r, ws), 1n+k, now), Li.joined(K.here(r, 1n+k, now), K.here(ws, Nat.add(G.tlen(r), 1n+k), now)), here_app(r, ws, 1n+k, now))

def bool_eq(a: Bool, b: Bool, h: M.Yes(M.same_bool(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

# d and e hold the same blocks of the print.
def agree(ts: +List<G.Tile>, +k: Nat, +d: +List<Nat>, +e: +List<Nat>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      M.same_bool(B.has_nat(d, k), B.has_nat(e, k)) && agree(r, 1n+k, d, e)

def here_same(ts: +List<G.Tile>, +k: Nat, +d: +List<Nat>, +e: +List<Nat>, +g: M.Yes(agree(ts, k, d, e))) -> {K.here(ts, k, d) == K.here(ts, k, e) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +s = M.same_bool(B.has_nat(d, k), B.has_nat(e, k))
      %here_same(r, 1n+k, d, e, M.right(s, agree(r, 1n+k, d, e), g)) : {K.here(t <> r, k, d) == K.ghost(B.has_nat(e, k), t) <> _ : +List<G.Tile>}
      %bool_eq(B.has_nat(d, k), B.has_nat(e, k), M.left(s, agree(r, 1n+k, d, e), g)) : {K.here(t <> r, k, d) == K.ghost(_, t) <> K.here(r, 1n+k, d) : +List<G.Tile>}
      {==}

def or_same(c: Bool, +a: Bool, +b: Bool, h: M.Yes(M.same_bool(a, b))) -> M.Yes(M.same_bool(c || a, c || b)):
  match c:
    case True{}:
      {==}
    case False{}:
      h

def agree_more(ts: +List<G.Tile>, +k: Nat, +d: +List<Nat>, +e: +List<Nat>, +j: Nat, +g: M.Yes(agree(ts, k, d, e))) -> M.Yes(agree(ts, k, j <> d, j <> e)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +s = M.same_bool(B.has_nat(d, k), B.has_nat(e, k))
      Li.both(M.same_bool(Nat.is_eq(j, k) || B.has_nat(d, k), Nat.is_eq(j, k) || B.has_nat(e, k)), agree(r, 1n+k, j <> d, j <> e),
        or_same(Nat.is_eq(j, k), B.has_nat(d, k), B.has_nat(e, k), M.left(s, agree(r, 1n+k, d, e), g)), agree_more(r, 1n+k, d, e, j, M.right(s, agree(r, 1n+k, d, e), g)))

def at_app(ts: +List<G.Tile>, +ws: +List<G.Tile>, i: Nat, n: M.Yes(node_at(ts, i))) -> {K.at(Li.joined(ts, ws), i) == K.at(ts, i) : G.Tile}:
  match ts i:
    case Nil{} j:
      Empty.absurd({K.at(ws, j) == K.at(Nil{}, j) : G.Tile}, M.clash(n))
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+j:
      at_app(r, ws, j, n)

# ---- One node after another ----

# The links that node k gets on empty ground, hs standing.
def filed(ks: Maybe<&2, +List<Game.Link>>, +hs: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +t: G.Tile) -> +List<B.Row>:
  match ks:
    case None{}:
      rs
    case Some{links}:
      G.node_links(links, hs, rs, k, t)

# All its links lead to blocks of the print, and it has one then.
def settled(ks: Maybe<&2, +List<Game.Link>>, +hs: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +t: G.Tile) -> Bool:
  match ks:
    case None{}:
      False{}
    case Some{+links}:
      W.all_land(links, hs) && Bool.not(K.linkless(B.row_at(G.node_links(links, hs, rs, k, t), k)))

# The links of the print alone after the nodes in order.
def own_links(order: +List<Nat>, +ts: +List<G.Tile>, +done: +List<Nat>, +rs: +List<B.Row>) -> +List<B.Row>:
  match order:
    case Nil{}:
      rs
    case Con{+k, r}:
      +now = {k <> done : +List<Nat>}
      +t = K.at(ts, k)
      own_links(r, ts, now, filed(G.node_of(t), K.here(ts, 0n, now), rs, k, t))

def settles(order: +List<Nat>, +ts: +List<G.Tile>, +done: +List<Nat>, +rs: +List<B.Row>) -> Bool:
  match order:
    case Nil{}:
      True{}
    case Con{+k, r}:
      +now = {k <> done : +List<Nat>}
      +t = K.at(ts, k)
      +hs = K.here(ts, 0n, now)
      node_at(ts, k) && (settled(G.node_of(t), hs, rs, k, t) && settles(r, ts, now, filed(G.node_of(t), hs, rs, k, t)))

def finish_tied(ks: Maybe<&2, +List<Game.Link>>, +ties: +List<Nat>, +seen: Nat, +ts: +List<G.Tile>, +now: +List<Nat>, +vs: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +k: Nat, +t: G.Tile,
  +h: M.Yes(tied(ts, rs0, rs)), +n: M.Yes(node_at(ts, k)), +s: M.Yes(settled(ks, K.here(ts, 0n, now), rs0, k, t))) ->
    M.Yes(tied(ts, filed(ks, K.here(ts, 0n, now), rs0, k, t), K.finish_one(ks, ties, seen, Li.joined(K.here(ts, 0n, now), vs), rs, k, t))):
  match ks:
    case None{}:
      Empty.absurd(M.Yes(tied(ts, rs0, K.finish_one(None{}, ties, seen, Li.joined(K.here(ts, 0n, now), vs), rs, k, t))), M.clash(s))
    case Some{+links}:
      +hs = K.here(ts, 0n, now)
      +all = Li.joined(hs, vs)
      +l = W.all_land(links, hs)
      +a = G.node_links(links, hs, rs0, k, t)
      +b = G.node_links(links, all, rs, k, t)
      +g = {links_tied(links, ts, now, vs, rs0, rs, k, t, h, n, M.left(l, Bool.not(K.linkless(B.row_at(a, k))), s)) : M.Yes(tied(ts, a, b))}
      %same_row(ts, a, b, k, n, g) : M.Yes(tied(ts, a, K.auto_if(K.linkless(_), ties, seen, all, b, k, t)))
      %Equal.sym(Bool, K.linkless(B.row_at(a, k)), False{}, Ro.not_false(K.linkless(B.row_at(a, k)), M.right(l, Bool.not(K.linkless(B.row_at(a, k))), s))) :
        M.Yes(tied(ts, a, K.auto_if(_, ties, seen, all, b, k, t)))
      g

def nodes_tied(order: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ts: +List<G.Tile>, +ws: +List<G.Tile>, +done0: +List<Nat>, +done: +List<Nat>, +rs0: +List<B.Row>, +rs: +List<B.Row>,
  +h: M.Yes(tied(ts, rs0, rs)), +g: M.Yes(agree(ts, 0n, done, done0)), +s: M.Yes(settles(order, ts, done0, rs0))) ->
    M.Yes(tied(ts, own_links(order, ts, done0, rs0), K.build(order, ties, seen, Li.joined(ts, ws), done, rs))):
  match order:
    case Nil{}:
      h
    case Con{+k, +r}:
      +ps = Li.joined(ts, ws)
      +now0 = {k <> done0 : +List<Nat>}
      +now = {k <> done : +List<Nat>}
      +t = K.at(ts, k)
      +ks = G.node_of(t)
      +hs = K.here(ts, 0n, now0)
      +vs = K.here(ws, Nat.add(G.tlen(ts), 0n), now)
      +rs1 = filed(ks, hs, rs0, k, t)
      +more = settled(ks, hs, rs0, k, t) && settles(r, ts, now0, rs1)
      +n = {M.left(node_at(ts, k), more, s) : M.Yes(node_at(ts, k))}
      +m = {M.right(node_at(ts, k), more, s) : M.Yes(more)}
      +out = own_links(r, ts, now0, rs1)
      +gg = {agree_more(ts, 0n, done, done0, k, g) : M.Yes(agree(ts, 0n, now, now0))}
      %Equal.sym(G.Tile, K.at(ps, k), t, at_app(ts, ws, k, n)) :
        M.Yes(tied(ts, out, K.build(r, ties, seen, ps, now, K.finish_one(G.node_of(_), ties, seen, K.here(ps, 0n, now), rs, k, _))))
      %Equal.sym(+List<G.Tile>, K.here(ps, 0n, now), Li.joined(K.here(ts, 0n, now), vs), here_app(ts, ws, 0n, now)) :
        M.Yes(tied(ts, out, K.build(r, ties, seen, ps, now, K.finish_one(ks, ties, seen, _, rs, k, t))))
      %Equal.sym(+List<G.Tile>, K.here(ts, 0n, now), hs, here_same(ts, 0n, now, now0, gg)) :
        M.Yes(tied(ts, out, K.build(r, ties, seen, ps, now, K.finish_one(ks, ties, seen, Li.joined(_, vs), rs, k, t))))
      nodes_tied(r, ties, seen, ts, ws, now0, now, rs1, K.finish_one(ks, ties, seen, Li.joined(hs, vs), rs, k, t),
        finish_tied(ks, ties, seen, ts, now0, vs, rs0, rs, k, t, h, n, M.left(settled(ks, hs, rs0, k, t), settles(r, ts, now0, rs1), m)), gg, M.right(settled(ks, hs, rs0, k, t), settles(r, ts, now0, rs1), m))

# ---- Later: no link goes ----

def kept_toggle(undo: Bool, ok: Bool, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +c: M.Yes(Ro.clean(rs0, a)), +h: M.Yes(Li.rows_in(rs0, rs))) -> M.Yes(Li.rows_in(rs0, B.toggle_go(undo, ok, rs, a, b))):
  match undo ok:
    case True{} _:
      Ro.unlink_in(rs0, rs, a, b, c, h)
    case False{} True{}:
      Ro.link_in(rs0, rs, a, b, h)
    case False{} False{}:
      h

def kept_relink(s: Maybe<&2, G.Spot>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +pa: G.Tile, +x: Nat, +y: Nat, +c: M.Yes(Ro.clean(rs0, a)), +h: M.Yes(Li.rows_in(rs0, rs))) ->
    M.Yes(Li.rows_in(rs0, G.relink(s, rs, a, pa, x, y))):
  match s:
    case None{}:
      h
    case Some{G.Spot{+j, +q}}:
      kept_toggle(G.own_tile(q, x, y) && B.has_nat(B.row_at(rs, a), j), W.fit(B.row_at(rs, a), B.row_at(rs, j), a, pa, j, q), rs0, rs, a, j, c, h)

def kept_links(ks: +List<Game.Link>, +hs: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +pa: G.Tile, +c: M.Yes(Ro.clean(rs0, a)), +h: M.Yes(Li.rows_in(rs0, rs))) ->
    M.Yes(Li.rows_in(rs0, G.node_links(ks, hs, rs, a, pa))):
  match ks:
    case Nil{}:
      h
    case Con{Game.Link{+x, +y}, +r}:
      kept_links(r, hs, rs0, G.relink(G.find(hs, 0n, x, y), rs, a, pa, x, y), a, pa, c, kept_relink(G.find(hs, 0n, x, y), rs0, rs, a, pa, x, y, c, h))

def kept_if(yes: Bool, +rs0: +List<B.Row>, +rs: +List<B.Row>, +k: Nat, +j: Nat, +h: M.Yes(Li.rows_in(rs0, rs))) -> M.Yes(Li.rows_in(rs0, K.link_if(yes, rs, k, j))):
  match yes:
    case True{}:
      Ro.link_in(rs0, rs, k, j, h)
    case False{}:
      h

def kept_auto(js: +List<Nat>, +seen: Nat, +hs: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, +h: M.Yes(Li.rows_in(rs0, rs))) ->
    M.Yes(Li.rows_in(rs0, K.auto(js, seen, hs, rs, k, p))):
  match js:
    case Nil{}:
      h
    case Con{+j, +r}:
      +yes = K.links_to(seen, hs, rs, k, p, j, K.at(hs, j))
      kept_auto(r, seen, hs, rs0, K.link_if(yes, rs, k, j), k, p, kept_if(yes, rs0, rs, k, j, h))

def kept_auto_if(yes: Bool, +ties: +List<Nat>, +seen: Nat, +hs: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, +h: M.Yes(Li.rows_in(rs0, rs))) ->
    M.Yes(Li.rows_in(rs0, K.auto_if(yes, ties, seen, hs, rs, k, p))):
  match yes:
    case True{}:
      kept_auto(K.by_distance(ties, hs, p), seen, hs, rs0, rs, k, p, h)
    case False{}:
      h

def kept_finish(ks: Maybe<&2, +List<Game.Link>>, +ties: +List<Nat>, +seen: Nat, +hs: +List<G.Tile>, +rs0: +List<B.Row>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile,
  +c: M.Yes(Ro.clean(rs0, k)), +h: M.Yes(Li.rows_in(rs0, rs))) -> M.Yes(Li.rows_in(rs0, K.finish_one(ks, ties, seen, hs, rs, k, p))):
  match ks:
    case Some{+links}:
      +r1 = G.node_links(links, hs, rs, k, p)
      kept_auto_if(K.linkless(B.row_at(r1, k)), ties, seen, hs, rs0, r1, k, p, kept_links(links, hs, rs0, rs, k, p, c, h))
    case None{}:
      kept_auto_if(G.uses_power(G.block_of(p)), ties, seen, hs, rs0, rs, k, p, h)

# All links lead to the first n blocks.
def all_below(xs: +List<Nat>, +n: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Nat.is_lt(x, n) && all_below(r, n)

def inside(rs: +List<B.Row>, +n: Nat) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{B.Row{xs}, r}:
      all_below(xs, n) && inside(r, n)

def below_ne(+x: Nat, +k: Nat, c: Bool, +e: {Nat.is_eq(x, k) == c : Bool}, +l: M.Yes(Nat.is_lt(x, k))) -> M.Yes(Bool.not(c)):
  match c:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.Yes(False{}), M.clash((%A.lt_irrefl(k) : {_ == True{} : Bool}; (%A.eq_of_is_eq(x, k, e) : M.Yes(Nat.is_lt(_, k)); l))))

def below_off(xs: +List<Nat>, +n: Nat, +k: Nat, +h: M.Yes(all_below(xs, n)), +l: M.Yes(Nat.is_le(n, k))) -> M.Yes(Bool.not(B.has_nat(xs, k))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      nor(Nat.is_eq(x, k), B.has_nat(r, k), below_ne(x, k, Nat.is_eq(x, k), {==}, A.lt_le_trans(x, n, k, M.left(Nat.is_lt(x, n), all_below(r, n), h), l)),
        below_off(r, n, k, M.right(Nat.is_lt(x, n), all_below(r, n), h), l))

def none_out(rs: +List<B.Row>, +n: Nat, +k: Nat, +h: M.Yes(inside(rs, n)), +l: M.Yes(Nat.is_le(n, k))) -> M.Yes(Ro.none(rs, k)):
  match rs:
    case Nil{}:
      {==}
    case Con{B.Row{+xs}, +r}:
      Li.both(Bool.not(B.has_nat(xs, k)), Ro.none(r, k), below_off(xs, n, k, M.left(all_below(xs, n), inside(r, n), h), l), none_out(r, n, k, M.right(all_below(xs, n), inside(r, n), h), l))

def row_out(rs: +List<B.Row>, ts: +List<G.Tile>, i: Nat, +e: M.Yes(W.even(rs, ts)), +l: M.Yes(Nat.is_le(G.tlen(ts), i))) -> M.Yes(Ro.is_empty(B.row_at(rs, i))):
  match rs ts i:
    case Nil{} _ _:
      {==}
    case Con{x, r} Nil{} j:
      Empty.absurd(M.Yes(Ro.is_empty(B.row_at(x <> r, j))), M.clash(e))
    case Con{x, r} Con{t, s} 0n:
      Empty.absurd(M.Yes(Ro.is_empty(B.row_at(x <> r, 0n))), M.clash(l))
    case Con{x, r} Con{t, s} 1n+j:
      row_out(r, s, j, e, l)

def clean_out(+rs: +List<B.Row>, +ts: +List<G.Tile>, +k: Nat, +e: M.Yes(W.even(rs, ts)), +i: M.Yes(inside(rs, G.tlen(ts))), +l: M.Yes(Nat.is_le(G.tlen(ts), k))) -> M.Yes(Ro.clean(rs, k)):
  Li.both(Ro.is_empty(B.row_at(rs, k)), Ro.none(rs, k), row_out(rs, ts, k, e, l), none_out(rs, G.tlen(ts), k, i, l))

# None of these is one of the first n.
def beyond(order: +List<Nat>, +n: Nat) -> Bool:
  match order:
    case Nil{}:
      True{}
    case Con{k, r}:
      Nat.is_le(n, k) && beyond(r, n)

def kept(order: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ts: +List<G.Tile>, +ps: +List<G.Tile>, +done: +List<Nat>, +rs0: +List<B.Row>, +rs: +List<B.Row>,
  +h: M.Yes(Li.rows_in(rs0, rs)), +e: M.Yes(W.even(rs0, ts)), +i: M.Yes(inside(rs0, G.tlen(ts))), +b: M.Yes(beyond(order, G.tlen(ts)))) ->
    M.Yes(Li.rows_in(rs0, K.build(order, ties, seen, ps, done, rs))):
  match order:
    case Nil{}:
      h
    case Con{+k, +r}:
      +now = {k <> done : +List<Nat>}
      +p = K.at(ps, k)
      +f = Nat.is_le(G.tlen(ts), k)
      kept(r, ties, seen, ts, ps, now, rs0, K.finish_one(G.node_of(p), ties, seen, K.here(ps, 0n, now), rs, k, p),
        kept_finish(G.node_of(p), ties, seen, K.here(ps, 0n, now), rs0, rs, k, p, clean_out(rs0, ts, k, e, i, M.left(f, beyond(r, G.tlen(ts)), b)), h), e, i, M.right(f, beyond(r, G.tlen(ts)), b))

# ---- From the first step to the second ----

# order holds all blocks of the print but its nodes, and none of these.
def ready(ts: +List<G.Tile>, +k: Nat, +order: +List<Nat>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      M.same_bool(B.has_nat(order, k), Bool.not(K.is_node_tile(t))) && ready(r, 1n+k, order)

def bare_from(ts: +List<G.Tile>, +k: Nat, +rs: +List<B.Row>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Li.imp(K.is_node_tile(t), Ro.is_empty(B.row_at(rs, k))) && bare_from(r, 1n+k, rs)

def bare_one(node: Bool, +o1: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +k: Nat, +h: M.Yes(M.same_bool(B.has_nat(o1, k), Bool.not(node)))) ->
    M.Yes(Li.imp(node, Ro.is_empty(B.row_at(K.build(o1, ties, seen, ps, Nil{}, G.no_rows(ps)), k)))):
  match node:
    case True{}:
      +end = K.build(o1, ties, seen, ps, Nil{}, G.no_rows(ps))
      M.left(Ro.is_empty(B.row_at(end, k)), Ro.none(end, k), untouched(o1, ties, seen, ps, Nil{}, G.no_rows(ps), k,
        (%Equal.sym(Bool, B.has_nat(o1, k), False{}, bool_eq(B.has_nat(o1, k), False{}, h)) : M.Yes(Bool.not(_)); {==}), {==}, clean_start(ps, k)))
    case False{}:
      {==}

def bare_all(ts: +List<G.Tile>, +k: Nat, +o1: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +h: M.Yes(ready(ts, k, o1))) ->
    M.Yes(bare_from(ts, k, K.build(o1, ties, seen, ps, Nil{}, G.no_rows(ps)))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +end = K.build(o1, ties, seen, ps, Nil{}, G.no_rows(ps))
      +a = M.same_bool(B.has_nat(o1, k), Bool.not(K.is_node_tile(t)))
      Li.both(Li.imp(K.is_node_tile(t), Ro.is_empty(B.row_at(end, k))), bare_from(r, 1n+k, end), bare_one(K.is_node_tile(t), o1, ties, seen, ps, k, M.left(a, ready(r, 1n+k, o1), h)),
        bare_all(r, 1n+k, o1, ties, seen, ps, M.right(a, ready(r, 1n+k, o1), h)))

def bare_drop(ts: +List<G.Tile>, +k: Nat, +x: B.Row, +rs: +List<B.Row>, +h: M.Yes(bare_from(ts, 1n+k, x <> rs))) -> M.Yes(bare_from(ts, k, rs)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = Li.imp(K.is_node_tile(t), Ro.is_empty(B.row_at(rs, k)))
      Li.both(a, bare_from(r, 1n+k, rs), M.left(a, bare_from(r, 2n+k, x <> rs), h), bare_drop(r, 1n+k, x, rs, M.right(a, bare_from(r, 2n+k, x <> rs), h)))

def kin_none(node: Bool, ys: +List<Nat>, h: M.Yes(Li.imp(node, Ro.is_empty(ys)))) -> M.Yes(kin(node, Nil{}, ys)):
  match node ys:
    case True{} Nil{}:
      {==}
    case True{} Con{y, s}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case False{} _:
      {==}

def tied_start(ts: +List<G.Tile>, rs: +List<B.Row>, +h: M.Yes(bare_from(ts, 0n, rs)), +l: M.Yes(long(ts, rs))) -> M.Yes(tied(ts, G.no_rows(ts), rs)):
  match ts rs:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      Empty.absurd(M.Yes(tied(t <> r, G.no_rows(t <> r), Nil{})), M.clash(l))
    case Con{+t, +r} Con{B.Row{+ys}, +s}:
      +a = Li.imp(K.is_node_tile(t), Ro.is_empty(ys))
      Li.both(kin(K.is_node_tile(t), Nil{}, ys), tied(r, G.no_rows(r), s), kin_none(K.is_node_tile(t), ys, M.left(a, bare_from(r, 1n, B.Row{ys} <> s), h)),
        tied_start(r, s, bare_drop(r, 0n, B.Row{ys}, s, M.right(a, bare_from(r, 1n, B.Row{ys} <> s), h)), l))

def done_by(order: +List<Nat>, +done: +List<Nat>) -> +List<Nat>:
  match order:
    case Nil{}:
      done
    case Con{k, r}:
      done_by(r, k <> done)

def or_swap(a: Bool, b: Bool, +c: Bool) -> {b || (a || c) == (a || b) || c : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def done_has(order: +List<Nat>, +done: +List<Nat>, +i: Nat) -> {B.has_nat(done_by(order, done), i) == B.has_nat(order, i) || B.has_nat(done, i) : Bool}:
  match order:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      Equal.trans(Bool, B.has_nat(done_by(r, k <> done), i), B.has_nat(r, i) || (Nat.is_eq(k, i) || B.has_nat(done, i)), (Nat.is_eq(k, i) || B.has_nat(r, i)) || B.has_nat(done, i),
        done_has(r, k <> done, i), or_swap(Nat.is_eq(k, i), B.has_nat(r, i), B.has_nat(done, i)))

def two_same(a: Bool, b: Bool, c: Bool, h: M.Yes(M.same_bool(a, c)), g: M.Yes(M.same_bool(b, c))) -> M.Yes(M.same_bool(a, b)):
  match a b c:
    case True{} True{} _:
      {==}
    case False{} False{} _:
      {==}
    case True{} False{} True{}:
      g
    case True{} False{} False{}:
      h
    case False{} True{} True{}:
      h
    case False{} True{} False{}:
      g

def ready_agree(ts: +List<G.Tile>, +k: Nat, +o1: +List<Nat>, +us: +List<Nat>, +h: M.Yes(ready(ts, k, o1)), +g: M.Yes(ready(ts, k, us))) -> M.Yes(agree(ts, k, done_by(o1, Nil{}), us)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +n = Bool.not(K.is_node_tile(t))
      +o = B.has_nat(o1, k)
      +u = B.has_nat(us, k)
      Li.both(M.same_bool(B.has_nat(done_by(o1, Nil{}), k), u), agree(r, 1n+k, done_by(o1, Nil{}), us),
        (%Equal.sym(Bool, B.has_nat(done_by(o1, Nil{}), k), o || False{}, done_has(o1, Nil{}, k)) : M.Yes(M.same_bool(_, u))
         %Equal.sym(Bool, o || False{}, o, or_none(o)) : M.Yes(M.same_bool(_, u))
         two_same(o, u, n, M.left(M.same_bool(o, n), ready(r, 1n+k, o1), h), M.left(M.same_bool(u, n), ready(r, 1n+k, us), g))),
        ready_agree(r, 1n+k, o1, us, M.right(M.same_bool(o, n), ready(r, 1n+k, o1), h), M.right(M.same_bool(u, n), ready(r, 1n+k, us), g)))

def build_app(o1: +List<Nat>, +o2: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +done: +List<Nat>, +rs: +List<B.Row>) ->
    {K.build(List.append(&2, Nat, o1, o2), ties, seen, ps, done, rs) == K.build(o2, ties, seen, ps, done_by(o1, done), K.build(o1, ties, seen, ps, done, rs)) : +List<B.Row>}:
  match o1:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      +now = {k <> done : +List<Nat>}
      +p = K.at(ps, k)
      build_app(r, o2, ties, seen, ps, now, K.finish_one(G.node_of(p), ties, seen, K.here(ps, 0n, now), rs, k, p))

def kin_all(node: Bool, +xs: +List<Nat>, +ys: +List<Nat>, +h: M.Yes(kin(node, xs, ys))) -> M.Yes(Li.has_all(xs, ys)):
  match node:
    case True{}:
      %nats_eq(xs, ys, h) : M.Yes(Li.has_all(xs, _))
      W.all_self(xs)
    case False{}:
      h

def tied_in(ts: +List<G.Tile>, rs0: +List<B.Row>, rs: +List<B.Row>, +h: M.Yes(tied(ts, rs0, rs))) -> M.Yes(Li.rows_in(rs0, rs)):
  match ts rs0 rs:
    case Nil{} Nil{} _:
      {==}
    case Nil{} Con{x, a} b:
      Empty.absurd(M.Yes(Li.rows_in(x <> a, b)), M.clash(h))
    case Con{t, r} Nil{} _:
      {==}
    case Con{t, r} Con{x, a} Nil{}:
      Empty.absurd(M.Yes(Li.rows_in(x <> a, Nil{})), M.clash(h))
    case Con{+t, +r} Con{B.Row{+xs}, +a} Con{B.Row{+ys}, +b}:
      +k = kin(K.is_node_tile(t), xs, ys)
      Li.both(Li.has_all(xs, ys), Li.rows_in(a, b), kin_all(K.is_node_tile(t), xs, ys, M.left(k, tied(r, a, b), h)), tied_in(r, a, b, M.right(k, tied(r, a, b), h)))

# ---- The laws ----

def users(+ts: +List<G.Tile>) -> +List<Nat>:
  K.those(ts, 0n, False{})

def nodes(+ts: +List<G.Tile>) -> +List<Nat>:
  K.those(ts, 0n, True{})

# The links inside the print when the file ts is pasted on empty ground.
def file_links(+ts: +List<G.Tile>) -> +List<B.Row>:
  own_links(nodes(ts), ts, users(ts), G.no_rows(ts))

# A test of the file: each node, when it is finished in the queue's order, finds
# something of its list, and all lists lead to blocks of the print.
def queue_ok(+ts: +List<G.Tile>) -> Bool:
  ready(ts, 0n, users(ts)) && (settles(nodes(ts), ts, users(ts), G.no_rows(ts)) && (W.even(file_links(ts), ts) && inside(file_links(ts), G.tlen(ts))))

# Right after the print is finished its nodes have exactly the file's links,
# whatever stands around it and in whatever order that and the print's other blocks
# were built.
law as_filed:
  for +ts: +List<G.Tile>
  for +ws: +List<G.Tile>
  for +ties: +List<Nat>
  for +seen: Nat
  for +o1: +List<Nat>
  for +q: M.Yes(queue_ok(ts))
  for +r: M.Yes(ready(ts, 0n, o1))
  M.Yes(tied(ts, file_links(ts), K.links_made(List.append(&2, Nat, o1, nodes(ts)), ties, seen, Li.joined(ts, ws))))

def as_filed(ts, ws, ties, seen, o1, q, r):
  +ps = Li.joined(ts, ws)
  +us = users(ts)
  +first = K.build(o1, ties, seen, ps, Nil{}, G.no_rows(ps))
  +a = ready(ts, 0n, us)
  +b = settles(nodes(ts), ts, us, G.no_rows(ts))
  +c = W.even(file_links(ts), ts) && inside(file_links(ts), G.tlen(ts))
  %Equal.sym(+List<B.Row>, K.links_made(List.append(&2, Nat, o1, nodes(ts)), ties, seen, ps), K.build(nodes(ts), ties, seen, ps, done_by(o1, Nil{}), first), build_app(o1, nodes(ts), ties, seen, ps, Nil{}, G.no_rows(ps))) :
    M.Yes(tied(ts, file_links(ts), _))
  nodes_tied(nodes(ts), ties, seen, ts, ws, us, done_by(o1, Nil{}), G.no_rows(ts), first,
    tied_start(ts, first, bare_all(ts, 0n, o1, ties, seen, ps, r), long_build(o1, ts, ties, seen, ps, Nil{}, G.no_rows(ps), long_start(ts, ws))),
    ready_agree(ts, 0n, o1, us, r, M.left(a, b && c, q)), M.left(b, c, M.right(a, b && c, q)))

# And whatever is built after it takes none of them away.
law links_stay:
  for +ts: +List<G.Tile>
  for +ws: +List<G.Tile>
  for +ties: +List<Nat>
  for +seen: Nat
  for +o1: +List<Nat>
  for +o2: +List<Nat>
  for +q: M.Yes(queue_ok(ts))
  for +r: M.Yes(ready(ts, 0n, o1))
  for +b: M.Yes(beyond(o2, G.tlen(ts)))
  M.Yes(Li.rows_in(file_links(ts), K.links_made(List.append(&2, Nat, List.append(&2, Nat, o1, nodes(ts)), o2), ties, seen, Li.joined(ts, ws))))

def links_stay(ts, ws, ties, seen, o1, o2, q, r, b):
  +ps = Li.joined(ts, ws)
  +o = List.append(&2, Nat, o1, nodes(ts))
  +x = ready(ts, 0n, users(ts))
  +y = settles(nodes(ts), ts, users(ts), G.no_rows(ts))
  +e = W.even(file_links(ts), ts)
  +i = inside(file_links(ts), G.tlen(ts))
  +c = {M.right(y, e && i, M.right(x, y && (e && i), q)) : M.Yes(e && i)}
  %Equal.sym(+List<B.Row>, K.links_made(List.append(&2, Nat, o, o2), ties, seen, ps), K.build(o2, ties, seen, ps, done_by(o, Nil{}), K.links_made(o, ties, seen, ps)), build_app(o, o2, ties, seen, ps, Nil{}, G.no_rows(ps))) :
    M.Yes(Li.rows_in(file_links(ts), _))
  kept(o2, ties, seen, ts, ps, done_by(o, Nil{}), file_links(ts), K.links_made(o, ties, seen, ps),
    tied_in(ts, file_links(ts), K.links_made(o, ties, seen, ps), as_filed(ts, ws, ties, seen, o1, q, r)), M.left(e, i, c), M.right(e, i, c), b)
