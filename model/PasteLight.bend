import Base
import ./Arith.bend as A
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteNode.bend as No
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteSame.bend as Sa

# If node a takes the grid, every building that it is linked to or that touches
# it has power: `lit_by`.

def pick(c: Bool, a: Bool, b: Bool) -> Bool:
  match c:
    case True{}:
      a
    case False{}:
      b

# Building a, counted from k, stands and is on.
def on_at(ps: +List<B.Tile>, on: +List<Bool>, +k: Nat, +a: Nat) -> Bool:
  match ps on:
    case Con{p, r} Con{o, os}:
      pick(Nat.is_eq(k, a), o, on_at(r, os, 1n+k, a))
    case _ _:
      False{}

# Building a, counted from k, shares power with q by touching it.
def beside(ps: +List<B.Tile>, +k: Nat, +a: Nat, +q: B.Tile) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      pick(Nat.is_eq(k, a), B.near_power(q, p), beside(r, 1n+k, a, q))

def even(ps: +List<B.Tile>, on: +List<Bool>) -> Bool:
  match ps on:
    case Nil{} Nil{}:
      True{}
    case Con{p, r} Con{o, os}:
      even(r, os)
    case _ _:
      False{}

def hit_here(has: Bool, o: Bool, near: Bool, hk: Bool, +more: Bool, e: M.Yes(Bool.not(Bool.xor(hk, has))), s: M.Yes(o), h: M.Yes(has || near)) ->
    M.Yes((o && (hk || near)) || more):
  match has o near hk:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      Empty.absurd(M.Yes(more), M.clash(e))
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} x:
      Empty.absurd(M.Yes((x || False{}) || more), M.clash(h))
    case True{} False{} x y:
      Empty.absurd(M.Yes(more), M.clash(s))
    case False{} False{} x y:
      Empty.absurd(M.Yes(more), M.clash(s))

def hit_go(c: Bool, +has: Bool, +o: Bool, +near: Bool, +os: Bool, +ns: Bool, +hk: Bool, +more: Bool, +e: M.Yes(Po.imp(c, Bool.not(Bool.xor(hk, has)))),
  +s: M.Yes(pick(c, o, os)), +h: M.Yes(has || pick(c, near, ns)), r: @+s2:M.Yes(os) -> @+h2:M.Yes(has || ns) -> M.Yes(more)) -> M.Yes((o && (hk || near)) || more):
  match c:
    case True{}:
      hit_here(has, o, near, hk, more, e, s, h)
    case False{}:
      Ro.or_r(o && (hk || near), more, r(s, h))

def xor_self(a: Bool) -> M.Yes(Bool.not(Bool.xor(a, a))):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def same_has(+k: Nat, +a: Nat, +mine: +List<Nat>, c: Bool, +e: {Nat.is_eq(k, a) == c : Bool}) -> M.Yes(Po.imp(c, Bool.not(Bool.xor(B.has_nat(mine, k), B.has_nat(mine, a))))):
  match c:
    case True{}:
      %A.eq_of_is_eq(k, a, e) : M.Yes(Bool.not(Bool.xor(B.has_nat(mine, k), B.has_nat(mine, _))))
      xor_self(B.has_nat(mine, k))
    case False{}:
      {==}

def any_hit(ps: +List<B.Tile>, on: +List<Bool>, +k: Nat, +a: Nat, +q: B.Tile, +mine: +List<Nat>, +s: M.Yes(on_at(ps, on, k, a)), +h: M.Yes(B.has_nat(mine, a) || beside(ps, k, a, q))) ->
    M.Yes(B.any_on(ps, on, k, q, mine)):
  match ps on:
    case Nil{} _:
      Empty.absurd(M.Yes(False{}), M.clash(s))
    case Con{p, r} Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(s))
    case Con{+p, +r} Con{+o, +os}:
      hit_go(Nat.is_eq(k, a), B.has_nat(mine, a), o, B.near_power(q, p), on_at(r, os, 1n+k, a), beside(r, 1n+k, a, q), B.has_nat(mine, k), B.any_on(r, os, 1n+k, q, mine),
        same_has(k, a, mine, Nat.is_eq(k, a), {==}), s, h, +s2 => +h2 => any_hit(r, os, 1n+k, a, q, mine, s2, h2))

# ---- One round ----

# Every user of power is on already, or is linked to a or touches it.
def near_all(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, old: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +a: Nat, +rs: +List<B.Row>) -> Bool:
  match qs ls old:
    case Con{+q, r} Con{l, more} Con{o, os}:
      Bool.and(Po.imp(Sa.uses(B.block_of(q), l), o || (B.has_nat(B.row_at(rs, k), a) || beside(ps, 0n, a, q))), near_all(r, more, os, 1n+k, ps, a, rs))
    case _ _ _:
      True{}

def full_down(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +b: Bool, +on: +List<Bool>, +h: M.Yes(Po.full(qs, ls, k, on))) -> M.Yes(Po.full(qs, ls, 1n+k, b <> on)):
  match qs ls:
    case Nil{} _:
      {==}
    case Con{q, r} Nil{}:
      {==}
    case Con{+q, +r} Con{+l, +more}:
      +c = Po.imp(Sa.uses(B.block_of(q), l), B.bool_at(on, k))
      Po.both(c, Po.full(r, more, 2n+k, b <> on), M.left(c, Po.full(r, more, 1n+k, on), h), full_down(r, more, 1n+k, b, on, M.right(c, Po.full(r, more, 1n+k, on), h)))

def or_go(o: Bool, +near: Bool, +any: Bool, h: M.Yes(o || near), f: @+y:M.Yes(near) -> M.Yes(any)) -> M.Yes(o || any):
  match o:
    case True{}:
      {==}
    case False{}:
      f(h)

def imp_go(u: Bool, +near: Bool, +o: Bool, +any: Bool, h: M.Yes(Po.imp(u, o || near)), f: @+y:M.Yes(near) -> M.Yes(any)) -> M.Yes(Po.imp(u, o || any)):
  match u:
    case True{}:
      or_go(o, near, any, h, f)
    case False{}:
      {==}

def round_full(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, old: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, +a: Nat,
  +s: M.Yes(on_at(ps, on, 0n, a)), +v: M.Yes(even(qs, old)), +h: M.Yes(near_all(qs, ls, old, k, ps, a, rs))) -> M.Yes(Po.full(qs, ls, 0n, B.round(qs, old, k, ps, on, rs))):
  match qs ls old:
    case Nil{} _ _:
      {==}
    case Con{q, r} Nil{} _:
      {==}
    case Con{q, r} Con{l, more} Nil{}:
      Empty.absurd(M.Yes(Po.full(q <> r, l <> more, 0n, Nil{})), M.clash(v))
    case Con{+q, +r} Con{+l, +more} Con{+o, +os}:
      +u = Sa.uses(B.block_of(q), l)
      +mine = B.row_at(rs, k)
      +near = B.has_nat(mine, a) || beside(ps, 0n, a, q)
      +any = B.any_on(ps, on, 0n, q, mine)
      +rest = B.round(r, os, 1n+k, ps, on, rs)
      +hs = near_all(r, more, os, 1n+k, ps, a, rs)
      Po.both(Po.imp(u, o || any), Po.full(r, more, 1n, (o || any) <> rest),
        imp_go(u, near, o, any, M.left(Po.imp(u, o || near), hs, h), +y => any_hit(ps, on, 0n, a, q, mine, s, y)),
        full_down(r, more, 0n, o || any, rest, round_full(r, more, os, 1n+k, ps, on, rs, a, s, v, M.right(Po.imp(u, o || near), hs, h))))

# ---- The rounds after it ----

def imp_l(o: Bool, -b: Bool) -> M.Yes(Po.imp(o, o || b)):
  match o:
    case True{}:
      {==}
    case False{}:
      {==}

def round_keeps(qs: +List<B.Tile>, old: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, +v: M.Yes(even(qs, old))) ->
    M.Yes(Po.fewer(old, B.round(qs, old, k, ps, on, rs)) && even(qs, B.round(qs, old, k, ps, on, rs))):
  match qs old:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{o, os}:
      Empty.absurd(M.Yes(False{} && False{}), M.clash(v))
    case Con{q, r} Nil{}:
      Empty.absurd(M.Yes(True{} && False{}), M.clash(v))
    case Con{+q, +r} Con{+o, +os}:
      +any = B.any_on(ps, on, 0n, q, B.row_at(rs, k))
      +rest = B.round(r, os, 1n+k, ps, on, rs)
      +ih = {round_keeps(r, os, 1n+k, ps, on, rs, v) : M.Yes(Po.fewer(os, rest) && even(r, rest))}
      Po.both(Po.imp(o, o || any) && Po.fewer(os, rest), even(r, rest), Po.both(Po.imp(o, o || any), Po.fewer(os, rest), imp_l(o, any), M.left(Po.fewer(os, rest), even(r, rest), ih)),
        M.right(Po.fewer(os, rest), even(r, rest), ih))

def spread_full(f: Nat, +qs: +List<B.Tile>, +ls: +List<Maybe<&2, B.Way>>, +ps: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, +v: M.Yes(even(ps, on)),
  +h: M.Yes(Po.full(qs, ls, 0n, on))) -> M.Yes(Po.full(qs, ls, 0n, B.spread(f, ps, rs, on))):
  match f:
    case 0n:
      h
    case 1n+g:
      +next = B.round(ps, on, 0n, ps, on, rs)
      +k = {round_keeps(ps, on, 0n, ps, on, rs, v) : M.Yes(Po.fewer(on, next) && even(ps, next))}
      spread_full(g, qs, ls, ps, next, rs, M.right(Po.fewer(on, next), even(ps, next), k), Po.full_more(qs, ls, 0n, on, next, M.left(Po.fewer(on, next), even(ps, next), k), h))

# ---- The grid ----

def first_even(ps: +List<B.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> M.Yes(even(ps, B.lit_first(ps, k, nodes, own, rs))):
  match ps:
    case Nil{}:
      {==}
    case Con{p, +r}:
      first_even(r, 1n+k, nodes, own, rs)

def numbered(ps: +List<B.Tile>, +k: Nat, +a: Nat) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      pick(Nat.is_eq(k, a), True{}, numbered(r, 1n+k, a))

def first_go(c: Bool, +k: Nat, +a: Nat, +nodes: +List<Nat>, +own: Bool, +rs: +List<B.Row>, +more: Bool, +n: Bool, +e: {Nat.is_eq(k, a) == c : Bool}, +g: M.Yes(B.has_nat(nodes, a) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)),
  +i: M.Yes(pick(c, True{}, n)), r: @+y:M.Yes(n) -> M.Yes(more)) -> M.Yes(pick(c, (B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)) || own, more)):
  match c:
    case True{}:
      %Equal.sym(Nat, k, a, A.eq_of_is_eq(k, a, e)) : M.Yes((B.has_nat(nodes, _) && Nat.is_lt(B.rlen(B.row_at(rs, _)), 10n)) || own)
      No.or_l(B.has_nat(nodes, a) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n), own, g)
    case False{}:
      r(i)

def first_on(ps: +List<B.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +a: Nat, +i: M.Yes(numbered(ps, k, a)),
  +g: M.Yes(B.has_nat(nodes, a) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))) -> M.Yes(on_at(ps, B.lit_first(ps, k, nodes, own, rs), k, a)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(i))
    case Con{p, +r}:
      first_go(Nat.is_eq(k, a), k, a, nodes, B.has_nat(own, k), rs, on_at(r, B.lit_first(r, 1n+k, nodes, own, rs), 1n+k, a), numbered(r, 1n+k, a), {==}, g, i,
        +y => first_on(r, 1n+k, nodes, own, rs, a, y, g))

def some_go(m: Nat, +ls: +List<Maybe<&2, B.Way>>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +on: +List<Bool>, +m1: M.Yes(Nat.is_lt(0n, m)), +s: M.Yes(on_at(ps, on, 0n, a)), +v: M.Yes(even(ps, on)),
  +h: M.Yes(near_all(ps, ls, on, 0n, ps, a, rs))) -> M.Yes(Po.full(ps, ls, 0n, B.spread(m, ps, rs, on))):
  match m:
    case 0n:
      Empty.absurd(M.Yes(Po.full(ps, ls, 0n, on)), M.clash(m1))
    case 1n+f:
      +next = B.round(ps, on, 0n, ps, on, rs)
      spread_full(f, ps, ls, ps, next, rs, M.right(Po.fewer(on, next), even(ps, next), round_keeps(ps, on, 0n, ps, on, rs, v)), round_full(ps, ls, on, 0n, ps, on, rs, a, s, v, h))

law lit_by:
  for +ps: +List<B.Tile>
  for +ls: +List<Maybe<&2, B.Way>>
  for +nodes: +List<Nat>
  for +own: +List<Nat>
  for +rs: +List<B.Row>
  for +a: Nat
  for +m1: M.Yes(Nat.is_lt(0n, B.members(ps)))
  for +i: M.Yes(numbered(ps, 0n, a))
  for +g: M.Yes(B.has_nat(nodes, a) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))
  for +h: M.Yes(near_all(ps, ls, B.lit_first(ps, 0n, nodes, own, rs), 0n, ps, a, rs))
  M.Yes(Po.full(ps, ls, 0n, Pl.power_with(ps, nodes, own, rs)))

def lit_by(ps, ls, nodes, own, rs, a, m1, i, g, h):
  some_go(B.members(ps), ls, ps, rs, a, B.lit_first(ps, 0n, nodes, own, rs), m1, first_on(ps, 0n, nodes, own, rs, a, i, g), first_even(ps, 0n, nodes, own, rs), h)

# ---- From the node's links ----

# Every user of power is among xs, touches the node, or is among own: those have
# power of their own.
def reached(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +ps: +List<B.Tile>, +a: Nat, +own: +List<Nat>, +xs: +List<Nat>) -> Bool:
  match qs ls:
    case Con{+q, r} Con{l, more}:
      Bool.and(Po.imp(Sa.uses(B.block_of(q), l), B.has_nat(own, k) || (B.has_nat(xs, k) || beside(ps, 0n, a, q))), reached(r, more, 1n+k, ps, a, own, xs))
    case _ _:
      True{}

def imp_left(+a: Bool, +b: Bool, +c: Bool, h: M.Yes(Po.imp(a, b))) -> M.Yes(Po.imp(a || c, b || c)):
  Po.imp_or(a, c, b, c, h, Po.imp_self(c))

def all_imp(x: Bool) -> M.Yes(Po.imp(x, True{})):
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def wider(own: Bool, +g: Bool, +x: Bool, +y: Bool, h: M.Yes(Po.imp(x, y))) -> M.Yes(Po.imp(own || x, (g || own) || y)):
  match own g:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      all_imp(x)
    case False{} False{}:
      h

def reached_near(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +ps: +List<B.Tile>, +a: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +xs: +List<Nat>, +rs: +List<B.Row>, +b: M.Yes(No.back(xs, rs, a)),
  +h: M.Yes(reached(qs, ls, k, ps, a, own, xs))) -> M.Yes(near_all(qs, ls, B.lit_first(qs, k, nodes, own, rs), k, ps, a, rs)):
  match qs ls:
    case Nil{} _:
      {==}
    case Con{q, r} Nil{}:
      {==}
    case Con{+q, +r} Con{+l, +more}:
      +u = Sa.uses(B.block_of(q), l)
      +side = beside(ps, 0n, a, q)
      +mine = B.has_nat(own, k)
      +g = B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)
      +x = B.has_nat(xs, k) || side
      +y = B.has_nat(B.row_at(rs, k), a) || side
      +h1 = Po.imp(u, mine || x)
      +h2 = reached(r, more, 1n+k, ps, a, own, xs)
      Po.both(Po.imp(u, (g || mine) || y), near_all(r, more, B.lit_first(r, 1n+k, nodes, own, rs), 1n+k, ps, a, rs),
        Po.imp_then(u, mine || x, (g || mine) || y, M.left(h1, h2, h), wider(mine, g, x, y, imp_left(B.has_nat(xs, k), B.has_nat(B.row_at(rs, k), a), side, No.back_or(xs, rs, a, k, b)))),
        reached_near(r, more, 1n+k, ps, a, nodes, own, xs, rs, b, M.right(h1, h2, h)))

# With links to xs that pass the test of `row_is`, all users of power have it.
law links_light:
  for +ks: +List<Game.Link>
  for +xs: +List<Nat>
  for +ps: +List<B.Tile>
  for +sk: +List<B.Tile>
  for +ls: +List<Maybe<&2, B.Way>>
  for +nodes: +List<Nat>
  for +own: +List<Nat>
  for +a: Nat
  for +pa: B.Tile
  for +n: Nat
  for +zero: No.Holds(B.no_rows(ps), a, n, Nil{})
  for +ra: M.Yes(Nat.is_lt(a, n))
  for +ok: M.Yes(No.pairs(ks, xs, ps, a, pa, n, Nil{}))
  for +m1: M.Yes(Nat.is_lt(0n, B.members(sk)))
  for +i: M.Yes(numbered(sk, 0n, a))
  for +g: M.Yes(B.has_nat(nodes, a))
  for +few: M.Yes(Nat.is_lt(B.rlen(xs), 10n))
  for +h: M.Yes(reached(sk, ls, 0n, sk, a, own, xs))
  M.Yes(Po.full(sk, ls, 0n, Pl.power_with(sk, nodes, own, B.node_links(ks, ps, B.no_rows(ps), a, pa))))

def links_light(ks, xs, ps, sk, ls, nodes, own, a, pa, n, zero, ra, ok, m1, i, g, few, h):
  +rs = B.node_links(ks, ps, B.no_rows(ps), a, pa)
  +now = {No.row_is(ks, xs, ps, B.no_rows(ps), a, pa, n, Nil{}, zero, ra, ok) : No.Holds(rs, a, n, xs)}
  lit_by(sk, ls, nodes, own, rs, a, m1, i,
    Po.both(B.has_nat(nodes, a), Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n), g,
      (%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, No.the_row(rs, a, n, xs, now)) : M.Yes(Nat.is_lt(B.rlen(_), 10n))
       few)),
    reached_near(sk, ls, 0n, sk, a, nodes, own, xs, rs, No.goes_back(rs, a, n, xs, now), h))
