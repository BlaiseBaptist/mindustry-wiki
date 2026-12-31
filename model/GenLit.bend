import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# PastePower of claude/bend2-paste (99a01bc) for GenBlocks: more never takes power
# away. ts are the blocks of a print, rs its links, on who has power to begin with.
# If every block of ts that needs power gets it (all_lit), so it does with more
# links, with more blocks ws near, of any kind, and with more that has power to
# begin with: `lit_more`.

def imp(a: Bool, b: Bool) -> Bool:
  match a:
    case True{}:
      b
    case False{}:
      True{}

def both(a: Bool, -b: Bool, h: M.Yes(a), k: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      k
    case False{}:
      h

def imp_self(a: Bool) -> M.Yes(imp(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def imp_or(+a: Bool, +b: Bool, +c: Bool, +d: Bool, h: M.Yes(imp(a, c)), k: M.Yes(imp(b, d))) -> M.Yes(imp(a || b, c || d)):
  match a b c:
    case True{} _ True{}:
      {==}
    case True{} _ False{}:
      Empty.absurd(M.Yes(d), M.clash(h))
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      k
    case False{} False{} _:
      {==}

def imp_and(+a: Bool, +b: Bool, +c: Bool, +d: Bool, h: M.Yes(imp(a, c)), k: M.Yes(imp(b, d))) -> M.Yes(imp(a && b, c && d)):
  match a b c:
    case True{} True{} True{}:
      k
    case True{} True{} False{}:
      h
    case True{} False{} _:
      {==}
    case False{} _ _:
      {==}

# ---- More of everything ----

# Each block on in a is on in b.
def fewer(a: +List<Bool>, b: +List<Bool>) -> Bool:
  match a b:
    case Con{x, r} Con{y, s}:
      Bool.and(imp(x, y), fewer(r, s))
    case Nil{} _:
      True{}
    case Con{x, r} Nil{}:
      False{}

# Each link in rs is in rs2.
def has_all(xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Bool.and(B.has_nat(ys, x), has_all(r, ys))

def rows_in(rs: +List<B.Row>, rs2: +List<B.Row>) -> Bool:
  match rs rs2:
    case Con{B.Row{xs}, r} Con{B.Row{+ys}, s}:
      Bool.and(has_all(xs, ys), rows_in(r, s))
    case Nil{} _:
      True{}
    case Con{x, r} Nil{}:
      False{}

def fewer_self(a: +List<Bool>) -> M.Yes(fewer(a, a)):
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      both(imp(x, x), fewer(r, r), imp_self(x), fewer_self(r))

def has_go(+x: Nat, +j: Nat, +ys: +List<Nat>, +rest: Bool, c: Bool, +ec: {Nat.is_eq(x, j) == c : Bool}, +h: M.Yes(B.has_nat(ys, x)), k: M.Yes(imp(rest, B.has_nat(ys, j)))) ->
    M.Yes(imp(c || rest, B.has_nat(ys, j))):
  match c:
    case True{}:
      %A.eq_of_is_eq(x, j, ec) : M.Yes(B.has_nat(ys, _))
      h
    case False{}:
      k

def has_in(xs: +List<Nat>, +ys: +List<Nat>, +j: Nat, +h: M.Yes(has_all(xs, ys))) -> M.Yes(imp(B.has_nat(xs, j), B.has_nat(ys, j))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      has_go(x, j, ys, B.has_nat(r, j), Nat.is_eq(x, j), {==}, M.left(B.has_nat(ys, x), has_all(r, ys), h),
        has_in(r, ys, j, M.right(B.has_nat(ys, x), has_all(r, ys), h)))

def row_in(rs: +List<B.Row>, rs2: +List<B.Row>, i: Nat, +h: M.Yes(rows_in(rs, rs2))) -> M.Yes(has_all(B.row_at(rs, i), B.row_at(rs2, i))):
  match rs rs2:
    case Nil{} _:
      {==}
    case Con{x, r} Nil{}:
      Empty.absurd(M.Yes(has_all(B.row_at(x <> r, i), B.row_at(Nil{}, i))), M.clash(h))
    case Con{B.Row{+xs}, +r} Con{B.Row{+ys}, +s}:
      match i:
        case 0n:
          M.left(has_all(xs, ys), rows_in(r, s), h)
        case 1n+k:
          row_in(r, s, k, M.right(has_all(xs, ys), rows_in(r, s), h))

# ---- More blocks ----

def joined(+ts: +List<G.Tile>, +ws: +List<G.Tile>) -> +List<G.Tile>:
  List.append(&2, G.Tile, ts, ws)

# on speaks of blocks of ts only.
def fits(on: +List<Bool>, ts: +List<G.Tile>) -> Bool:
  match on ts:
    case Nil{} _:
      True{}
    case Con{o, r} Nil{}:
      False{}
    case Con{o, r} Con{t, s}:
      fits(r, s)

def any_more(ts: +List<G.Tile>, on: +List<Bool>, on2: +List<Bool>, +ws: +List<G.Tile>, +k: Nat, +t: G.Tile, +mine: +List<Nat>, +mine2: +List<Nat>,
  +h: M.Yes(fewer(on, on2)), +m: M.Yes(has_all(mine, mine2))) -> M.Yes(imp(G.any_on(ts, on, k, t, mine), G.any_on(joined(ts, ws), on2, k, t, mine2))):
  match ts on on2:
    case Nil{} _ _:
      {==}
    case Con{p, r} Nil{} _:
      {==}
    case Con{p, r} Con{o, os} Nil{}:
      Empty.absurd(M.Yes(imp(G.any_on(p <> r, o <> os, k, t, mine), False{})), M.clash(h))
    case Con{+p, +r} Con{+o, +os} Con{+u, +us}:
      +n = G.near_power(t, p)
      imp_or(o && (B.has_nat(mine, k) || n), G.any_on(r, os, 1n+k, t, mine), u && (B.has_nat(mine2, k) || n), G.any_on(joined(r, ws), us, 1n+k, t, mine2),
        imp_and(o, B.has_nat(mine, k) || n, u, B.has_nat(mine2, k) || n, M.left(imp(o, u), fewer(os, us), h),
          imp_or(B.has_nat(mine, k), n, B.has_nat(mine2, k), n, has_in(mine, mine2, k, m), imp_self(n))),
        any_more(r, os, us, ws, 1n+k, t, mine, mine2, M.right(imp(o, u), fewer(os, us), h), m))

def round_more(qs: +List<G.Tile>, old: +List<Bool>, old2: +List<Bool>, +vs: +List<G.Tile>, +k: Nat, +ts: +List<G.Tile>, +ws: +List<G.Tile>, +on: +List<Bool>, +on2: +List<Bool>,
  +rs: +List<B.Row>, +rs2: +List<B.Row>, +o: M.Yes(fewer(old, old2)), +h: M.Yes(fewer(on, on2)), +r: M.Yes(rows_in(rs, rs2))) ->
    M.Yes(fewer(G.round(qs, old, k, ts, on, rs), G.round(joined(qs, vs), old2, k, joined(ts, ws), on2, rs2))):
  match qs old old2:
    case Nil{} _ _:
      {==}
    case Con{q, m} Nil{} _:
      {==}
    case Con{q, m} Con{x, xs} Nil{}:
      Empty.absurd(M.Yes(fewer(G.round(q <> m, x <> xs, k, ts, on, rs), Nil{})), M.clash(o))
    case Con{+q, +m} Con{+x, +xs} Con{+y, +ys}:
      +a = G.any_on(ts, on, 0n, q, B.row_at(rs, k))
      +b = G.any_on(joined(ts, ws), on2, 0n, q, B.row_at(rs2, k))
      both(imp(x || a, y || b), fewer(G.round(m, xs, 1n+k, ts, on, rs), G.round(joined(m, vs), ys, 1n+k, joined(ts, ws), on2, rs2)),
        imp_or(x, a, y, b, M.left(imp(x, y), fewer(xs, ys), o), any_more(ts, on, on2, ws, 0n, q, B.row_at(rs, k), B.row_at(rs2, k), h, row_in(rs, rs2, k, r))),
        round_more(m, xs, ys, vs, 1n+k, ts, ws, on, on2, rs, rs2, M.right(imp(x, y), fewer(xs, ys), o), h, r))

# ---- More rounds ----

def or_l(+x: Bool, y: Bool, -b: Bool, h: M.Yes(imp(x, y))) -> M.Yes(imp(x, y || b)):
  match x y:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(M.Yes(b), M.clash(h))
    case False{} _:
      {==}

def round_keeps(qs: +List<G.Tile>, on: +List<Bool>, old: +List<Bool>, +vs: +List<G.Tile>, +k: Nat, +ps: +List<G.Tile>, +now: +List<Bool>, +rs: +List<B.Row>,
  +f: M.Yes(fits(on, qs)), +h: M.Yes(fewer(on, old))) -> M.Yes(fewer(on, G.round(joined(qs, vs), old, k, ps, now, rs))):
  match qs on old:
    case _ Nil{} _:
      {==}
    case Nil{} Con{x, r} o:
      Empty.absurd(M.Yes(fewer(x <> r, G.round(joined(Nil{}, vs), o, k, ps, now, rs))), M.clash(f))
    case Con{q, m} Con{x, r} Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+q, +m} Con{+x, +r} Con{+y, +ys}:
      +b = G.any_on(ps, now, 0n, q, B.row_at(rs, k))
      both(imp(x, y || b), fewer(r, G.round(joined(m, vs), ys, 1n+k, ps, now, rs)), or_l(x, y, b, M.left(imp(x, y), fewer(r, ys), h)),
        round_keeps(m, r, ys, vs, 1n+k, ps, now, rs, f, M.right(imp(x, y), fewer(r, ys), h)))

def spread_keeps(n: Nat, +ts: +List<G.Tile>, +ws: +List<G.Tile>, +rs: +List<B.Row>, +on: +List<Bool>, +on2: +List<Bool>, +f: M.Yes(fits(on, ts)), +h: M.Yes(fewer(on, on2))) ->
    M.Yes(fewer(on, G.spread(n, joined(ts, ws), rs, on2))):
  match n:
    case 0n:
      h
    case 1n+m:
      +ps = joined(ts, ws)
      spread_keeps(m, ts, ws, rs, on, G.round(ps, on2, 0n, ps, on2, rs), f, round_keeps(ts, on, on2, ws, 0n, ps, on2, rs, f, h))

def round_fits(qs: +List<G.Tile>, old: +List<Bool>, +k: Nat, +ps: +List<G.Tile>, +on: +List<Bool>, +rs: +List<B.Row>) -> M.Yes(fits(G.round(qs, old, k, ps, on, rs), qs)):
  match qs old:
    case Nil{} _:
      {==}
    case Con{q, m} Nil{}:
      {==}
    case Con{q, m} Con{o, os}:
      round_fits(m, os, 1n+k, ps, on, rs)

law spread_more:
  for f: Nat
  for n: Nat
  for +ts: +List<G.Tile>
  for +ws: +List<G.Tile>
  for +rs: +List<B.Row>
  for +rs2: +List<B.Row>
  for +on: +List<Bool>
  for +on2: +List<Bool>
  for +l: M.Yes(Nat.is_le(f, n))
  for +t: M.Yes(fits(on, ts))
  for +h: M.Yes(fewer(on, on2))
  for +r: M.Yes(rows_in(rs, rs2))
  M.Yes(fewer(G.spread(f, ts, rs, on), G.spread(n, joined(ts, ws), rs2, on2)))

def spread_more(f, n, ts, ws, rs, rs2, on, on2, l, t, h, r):
  match f n:
    case 0n m:
      spread_keeps(m, ts, ws, rs2, on, on2, t, h)
    case 1n+g 0n:
      Empty.absurd(M.Yes(fewer(G.spread(1n+g, ts, rs, on), on2)), M.clash(l))
    case 1n+g 1n+m:
      +ps = joined(ts, ws)
      spread_more(g, m, ts, ws, rs, rs2, G.round(ts, on, 0n, ts, on, rs), G.round(ps, on2, 0n, ps, on2, rs2), l, round_fits(ts, on, 0n, ts, on, rs),
        round_more(ts, on, on2, ws, 0n, ts, ws, on, on2, rs, rs2, h, h, r), r)

# ---- Nothing that needs power is without ----

# Power does something for a maker that uses it and a phase conveyor with a link.
def goes(to: Maybe<&2, Game.Link>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{l}:
      True{}

def needs(t: G.Tile) -> Bool:
  match t:
    case G.Tile{G.Factory{k}, x, y, rot, item, to, links}:
      G.power_of(k)
    case G.Tile{G.Phase{}, x, y, rot, item, to, links}:
      goes(to)
    case G.Tile{b, x, y, rot, item, to, links}:
      False{}

# on: which of these blocks have power, in the same order.
def all_lit(ts: +List<G.Tile>, on: +List<Bool>) -> Bool:
  match ts on:
    case Nil{} _:
      True{}
    case Con{t, r} Nil{}:
      Bool.and(imp(needs(t), False{}), all_lit(r, Nil{}))
    case Con{t, r} Con{o, os}:
      Bool.and(imp(needs(t), o), all_lit(r, os))

def imp_then(+a: Bool, +b: Bool, +c: Bool, h: M.Yes(imp(a, b)), k: M.Yes(imp(b, c))) -> M.Yes(imp(a, c)):
  match a b:
    case True{} True{}:
      k
    case True{} False{}:
      Empty.absurd(M.Yes(c), M.clash(h))
    case False{} _:
      {==}

def none_lit(ts: +List<G.Tile>, on: +List<Bool>, +f: M.Yes(all_lit(ts, Nil{}))) -> M.Yes(all_lit(ts, on)):
  match ts on:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      f
    case Con{+t, +r} Con{+o, +os}:
      +u = needs(t)
      both(imp(u, o), all_lit(r, os), imp_then(u, False{}, o, M.left(imp(u, False{}), all_lit(r, Nil{}), f), {==}), none_lit(r, os, M.right(imp(u, False{}), all_lit(r, Nil{}), f)))

def all_more(ts: +List<G.Tile>, on: +List<Bool>, on2: +List<Bool>, +h: M.Yes(fewer(on, on2)), +f: M.Yes(all_lit(ts, on))) -> M.Yes(all_lit(ts, on2)):
  match ts on on2:
    case Nil{} _ _:
      {==}
    case Con{t, r} Nil{} v:
      none_lit(t <> r, v, f)
    case Con{t, r} Con{o, os} Nil{}:
      Empty.absurd(M.Yes(all_lit(t <> r, Nil{})), M.clash(h))
    case Con{+t, +r} Con{+o, +os} Con{+v, +vs}:
      +u = needs(t)
      both(imp(u, v), all_lit(r, vs), imp_then(u, o, v, M.left(imp(u, o), all_lit(r, os), f), M.left(imp(o, v), fewer(os, vs), h)),
        all_more(r, os, vs, M.right(imp(o, v), fewer(os, vs), h), M.right(imp(u, o), all_lit(r, os), f)))

# rs and rs2 are the links, on and on2 what has power from outside: the grid's nodes
# with a slot left. f and n: how often the power is handed on.
law lit_more:
  for +f: Nat
  for +n: Nat
  for +ts: +List<G.Tile>
  for +ws: +List<G.Tile>
  for +rs: +List<B.Row>
  for +rs2: +List<B.Row>
  for +on: +List<Bool>
  for +on2: +List<Bool>
  for +l: M.Yes(Nat.is_le(f, n))
  for +t: M.Yes(fits(on, ts))
  for +h: M.Yes(fewer(on, on2))
  for +r: M.Yes(rows_in(rs, rs2))
  for +a: M.Yes(all_lit(ts, G.spread(f, ts, rs, on)))
  M.Yes(all_lit(ts, G.spread(n, joined(ts, ws), rs2, on2)))

def lit_more(f, n, ts, ws, rs, rs2, on, on2, l, t, h, r, a):
  all_more(ts, G.spread(f, ts, rs, on), G.spread(n, joined(ts, ws), rs2, on2), spread_more(f, n, ts, ws, rs, rs2, on, on2, l, t, h, r), a)
