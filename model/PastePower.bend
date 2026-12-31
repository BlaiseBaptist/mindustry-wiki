import Base
import ./Arith.bend as A
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./PasteSame.bend as Sa
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule

# More links never take power away, as long as the grid keeps its slot
# (spread_more). So a design in which every smelter and every linked bridge end
# has power runs the same with any further links (more_links).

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

# ---- Power spreads at least as far ----

def any_more(ps: +List<B.Tile>, on: +List<Bool>, on2: +List<Bool>, +k: Nat, +t: B.Tile, +mine: +List<Nat>, +mine2: +List<Nat>,
  +h: M.Yes(fewer(on, on2)), +m: M.Yes(has_all(mine, mine2))) -> M.Yes(imp(B.any_on(ps, on, k, t, mine), B.any_on(ps, on2, k, t, mine2))):
  match ps on on2:
    case Nil{} _ _:
      {==}
    case Con{p, r} Nil{} _:
      {==}
    case Con{p, r} Con{o, os} Nil{}:
      Empty.absurd(M.Yes(imp(B.any_on(p <> r, o <> os, k, t, mine), False{})), M.clash(h))
    case Con{+p, +r} Con{+o, +os} Con{+u, +us}:
      +n = B.near_power(t, p)
      imp_or(o && (B.has_nat(mine, k) || n), B.any_on(r, os, 1n+k, t, mine), u && (B.has_nat(mine2, k) || n), B.any_on(r, us, 1n+k, t, mine2),
        imp_and(o, B.has_nat(mine, k) || n, u, B.has_nat(mine2, k) || n, M.left(imp(o, u), fewer(os, us), h),
          imp_or(B.has_nat(mine, k), n, B.has_nat(mine2, k), n, has_in(mine, mine2, k, m), imp_self(n))),
        any_more(r, os, us, 1n+k, t, mine, mine2, M.right(imp(o, u), fewer(os, us), h), m))

def round_more(qs: +List<B.Tile>, old: +List<Bool>, old2: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +on2: +List<Bool>,
  +rs: +List<B.Row>, +rs2: +List<B.Row>, +o: M.Yes(fewer(old, old2)), +h: M.Yes(fewer(on, on2)), +r: M.Yes(rows_in(rs, rs2))) ->
    M.Yes(fewer(B.round(qs, old, k, ps, on, rs), B.round(qs, old2, k, ps, on2, rs2))):
  match qs old old2:
    case Nil{} _ _:
      {==}
    case Con{q, m} Nil{} _:
      {==}
    case Con{q, m} Con{x, xs} Nil{}:
      Empty.absurd(M.Yes(fewer(B.round(q <> m, x <> xs, k, ps, on, rs), Nil{})), M.clash(o))
    case Con{+q, +m} Con{+x, +xs} Con{+y, +ys}:
      +a = B.any_on(ps, on, 0n, q, B.row_at(rs, k))
      +b = B.any_on(ps, on2, 0n, q, B.row_at(rs2, k))
      both(imp(x || a, y || b), fewer(B.round(m, xs, 1n+k, ps, on, rs), B.round(m, ys, 1n+k, ps, on2, rs2)),
        imp_or(x, a, y, b, M.left(imp(x, y), fewer(xs, ys), o), any_more(ps, on, on2, 0n, q, B.row_at(rs, k), B.row_at(rs2, k), h, row_in(rs, rs2, k, r))),
        round_more(m, xs, ys, 1n+k, ps, on, on2, rs, rs2, M.right(imp(x, y), fewer(xs, ys), o), h, r))

law spread_more:
  for f: Nat
  for +ps: +List<B.Tile>
  for +rs: +List<B.Row>
  for +rs2: +List<B.Row>
  for +on: +List<Bool>
  for +on2: +List<Bool>
  for +h: M.Yes(fewer(on, on2))
  for +r: M.Yes(rows_in(rs, rs2))
  M.Yes(fewer(B.spread(f, ps, rs, on), B.spread(f, ps, rs2, on2)))

def spread_more(f, ps, rs, rs2, on, on2, h, r):
  match f:
    case 0n:
      h
    case 1n+g:
      spread_more(g, ps, rs, rs2, B.round(ps, on, 0n, ps, on, rs), B.round(ps, on2, 0n, ps, on2, rs2),
        round_more(ps, on, on2, 0n, ps, on, on2, rs, rs2, h, h, r), r)

# ---- Nothing that uses power is without ----

# Every block that uses power has it.
def full(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +on: +List<Bool>) -> Bool:
  match qs ls:
    case Con{t, r} Con{l, more}:
      Bool.and(imp(Sa.uses(B.block_of(t), l), B.bool_at(on, k)), full(r, more, 1n+k, on))
    case _ _:
      True{}

def bool_more(on: +List<Bool>, on2: +List<Bool>, k: Nat, +h: M.Yes(fewer(on, on2))) -> M.Yes(imp(B.bool_at(on, k), B.bool_at(on2, k))):
  match on on2:
    case Nil{} _:
      {==}
    case Con{x, r} Nil{}:
      Empty.absurd(M.Yes(imp(B.bool_at(x <> r, k), B.bool_at(Nil{}, k))), M.clash(h))
    case Con{+x, +r} Con{+y, +s}:
      match k:
        case 0n:
          M.left(imp(x, y), fewer(r, s), h)
        case 1n+j:
          bool_more(r, s, j, M.right(imp(x, y), fewer(r, s), h))

def imp_then(+a: Bool, +b: Bool, +c: Bool, h: M.Yes(imp(a, b)), k: M.Yes(imp(b, c))) -> M.Yes(imp(a, c)):
  match a b:
    case True{} True{}:
      k
    case True{} False{}:
      Empty.absurd(M.Yes(c), M.clash(h))
    case False{} _:
      {==}

def full_more(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +on: +List<Bool>, +on2: +List<Bool>, +h: M.Yes(fewer(on, on2)),
  +f: M.Yes(full(qs, ls, k, on))) -> M.Yes(full(qs, ls, k, on2)):
  match qs ls:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      {==}
    case Con{+t, +r} Con{+l, +more}:
      +u = Sa.uses(B.block_of(t), l)
      both(imp(u, B.bool_at(on2, k)), full(r, more, 1n+k, on2),
        imp_then(u, B.bool_at(on, k), B.bool_at(on2, k), M.left(imp(u, B.bool_at(on, k)), full(r, more, 1n+k, on), f), bool_more(on, on2, k, h)),
        full_more(r, more, 1n+k, on, on2, h, M.right(imp(u, B.bool_at(on, k)), full(r, more, 1n+k, on), f)))

def both_on(u: Bool, +a: Bool, +b: Bool, h: M.Yes(imp(u, a)), k: M.Yes(imp(u, b))) -> {Bool.and(u, a) == Bool.and(u, b) : Bool}:
  match u:
    case True{}:
      %Equal.sym(Bool, b, True{}, k) : {a == _ : Bool}
      h
    case False{}:
      {==}

# With nothing left without power, it doesn't matter how it got it.
def full_same(qs: +List<B.Tile>, ls: +List<Maybe<&2, B.Way>>, +k: Nat, +on: +List<Bool>, +on2: +List<Bool>, +f: M.Yes(full(qs, ls, k, on)),
  +g: M.Yes(full(qs, ls, k, on2))) -> {Sa.served(qs, ls, k, on) == Sa.served(qs, ls, k, on2) : +List<Bool>}:
  match qs ls:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      {==}
    case Con{+t, +r} Con{+l, +more}:
      +u = Sa.uses(B.block_of(t), l)
      +a = B.bool_at(on, k)
      +b = B.bool_at(on2, k)
      +was = Sa.served(t <> r, l <> more, k, on)
      %full_same(r, more, 1n+k, on, on2, M.right(imp(u, a), full(r, more, 1n+k, on), f), M.right(imp(u, b), full(r, more, 1n+k, on2), g)) :
        {was == Bool.and(u, b) <> _ : +List<Bool>}
      %both_on(u, a, b, M.left(imp(u, a), full(r, more, 1n+k, on), f), M.left(imp(u, b), full(r, more, 1n+k, on2), g)) :
        {was == _ <> Sa.served(r, more, 1n+k, on) : +List<Bool>}
      {==}
