import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteGame.bend as G
import ./PasteNode.bend as No
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteStar.bend as St

# The list of a node's links while it grows: `with_each` (one more allowed link
# keeps it allowed) and `few` (it is never longer than the number of buildings
# that the node can be linked to).

def able(+ts: +List<B.Tile>, +a: Nat, +j: Nat) -> Bool:
  An.can(G.at(ts, a), G.at(ts, j), a, j, B.tlen(ts))

# ---- One more ----

def snoc_each(xs: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>, +j: Nat, +h: M.Yes(An.each(xs, ts, a, seen)), +c: M.Yes(able(ts, a, j)),
  +w: M.Yes(No.new_one(j, List.append(&2, Nat, seen, xs)))) -> M.Yes(An.each(List.append(&2, Nat, xs, [j]), ts, a, seen)):
  match xs:
    case Nil{}:
      Po.both(able(ts, a, j) && No.new_one(j, seen), True{}, Po.both(able(ts, a, j), No.new_one(j, seen), c, (%Equal.sym(+List<Nat>, seen, List.append(&2, Nat, seen, Nil{}), No.app_nil(seen)) : M.Yes(No.new_one(j, _))
        w)), {==})
    case Con{+x, +r}:
      +one = able(ts, a, x) && No.new_one(x, seen)
      +next = List.append(&2, Nat, seen, [x])
      Po.both(one, An.each(List.append(&2, Nat, r, [j]), ts, a, next), M.left(one, An.each(r, ts, a, next), h),
        snoc_each(r, ts, a, next, j, M.right(one, An.each(r, ts, a, next), h), c, (%Equal.sym(+List<Nat>, List.append(&2, Nat, next, r), List.append(&2, Nat, seen, x <> r), No.app_more(seen, x, r)) : M.Yes(No.new_one(j, _))
          w)))

def with_go(c: Bool, +xs: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +j: Nat, +e: {B.has_nat(xs, j) == c : Bool}, +h: M.Yes(An.each(xs, ts, a, Nil{})), +y: M.Yes(able(ts, a, j)),
  +r: M.Yes(Nat.is_lt(B.rlen(xs), 10n))) -> M.Yes(An.each(B.add_new(c, xs, j), ts, a, Nil{})):
  match c:
    case True{}:
      h
    case False{}:
      snoc_each(xs, ts, a, Nil{}, j, h, y, Po.both(Bool.not(B.has_nat(xs, j)), Nat.is_lt(B.rlen(xs), 10n), (%Equal.sym(Bool, B.has_nat(xs, j), False{}, e) : M.Yes(Bool.not(_))
        {==}), r))

def with_each(+xs: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +j: Nat, +h: M.Yes(An.each(xs, ts, a, Nil{})), +y: M.Yes(able(ts, a, j)), +r: M.Yes(Nat.is_lt(B.rlen(xs), 10n))) ->
    M.Yes(An.each(B.with(xs, j), ts, a, Nil{})):
  with_go(B.has_nat(xs, j), xs, ts, a, j, {==}, h, y, r)

def with_all(+xs: +List<Nat>, +j: Nat) -> M.Yes(Po.has_all(xs, B.with(xs, j))):
  Ro.all_with(xs, xs, j, No.all_self(xs))

# ---- How many there are ----

def flag(+ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>, +k: Nat) -> Bool:
  able(ts, a, k) && Bool.not(B.has_nat(seen, k))

# Buildings from k on, m of them, that the node can still be linked to.
def open_ones(m: Nat, +k: Nat, +ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>) -> Nat:
  match m:
    case 0n:
      0n
    case 1n+p:
      Nat.add(M.ones(flag(ts, a, seen, k)), open_ones(p, 1n+k, ts, a, seen))

def flag_same(+ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>, +j: Nat, +k: Nat, +n: {Nat.is_eq(j, k) == False{} : Bool}) ->
    {flag(ts, a, seen, k) == flag(ts, a, List.append(&2, Nat, seen, [j]), k) : Bool}:
  %St.app_other(seen, j, k, n) : {flag(ts, a, seen, k) == (able(ts, a, k) && Bool.not(_)) : Bool}
  {==}

def open_past(m: Nat, +k: Nat, +ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>, +j: Nat, +l: M.Yes(Nat.is_lt(j, k))) ->
    {open_ones(m, k, ts, a, seen) == open_ones(m, k, ts, a, List.append(&2, Nat, seen, [j])) : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      +next = List.append(&2, Nat, seen, [j])
      %flag_same(ts, a, seen, j, k, St.apart(j, k, Nat.is_eq(j, k), {==}, l)) : {open_ones(1n+p, k, ts, a, seen) == Nat.add(M.ones(_), open_ones(p, 1n+k, ts, a, next)) : Nat}
      %open_past(p, 1n+k, ts, a, seen, j, A.lt_trans(j, k, 1n+k, l, A.lt_succ(k))) : {open_ones(1n+p, k, ts, a, seen) == Nat.add(M.ones(flag(ts, a, seen, k)), _) : Nat}
      {==}

def flag_off(+ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>, +j: Nat, c: Bool) -> {(c && Bool.not(B.has_nat(List.append(&2, Nat, seen, [j]), j))) == False{} : Bool}:
  match c:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, B.has_nat(List.append(&2, Nat, seen, [j]), j), True{}, Ro.app_last(seen, j)) : {Bool.not(_) == False{} : Bool}
      {==}

def open_less(m: Nat, +k: Nat, +ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>, i: Nat, +j: Nat, +e: {Nat.add(i, k) == j : Nat}, +l: M.Yes(Nat.is_lt(i, m)), +f: M.Yes(flag(ts, a, seen, j))) ->
    {open_ones(m, k, ts, a, seen) == 1n+open_ones(m, k, ts, a, List.append(&2, Nat, seen, [j])) : Nat}:
  match m i:
    case 0n 0n:
      Empty.absurd({0n == 1n : Nat}, M.clash(l))
    case 0n 1n+h:
      Empty.absurd({0n == 1n : Nat}, M.clash(l))
    case 1n++p 0n:
      +next = List.append(&2, Nat, seen, [j])
      +jk = {Equal.sym(Nat, k, j, e) : {j == k : Nat}}
      %open_past(p, 1n+k, ts, a, seen, j, (%e : M.Yes(Nat.is_lt(_, 1n+k))
        A.lt_succ(k))) : {open_ones(1n+p, k, ts, a, seen) == 1n+Nat.add(M.ones(flag(ts, a, next, k)), _) : Nat}
      %jk : {Nat.add(M.ones(flag(ts, a, seen, _)), open_ones(p, 1n+k, ts, a, seen)) == 1n+Nat.add(M.ones(flag(ts, a, next, _)), open_ones(p, 1n+k, ts, a, seen)) : Nat}
      %Equal.sym(Bool, flag(ts, a, next, j), False{}, flag_off(ts, a, seen, j, able(ts, a, j))) : {Nat.add(M.ones(flag(ts, a, seen, j)), open_ones(p, 1n+k, ts, a, seen)) == 1n+Nat.add(M.ones(_), open_ones(p, 1n+k, ts, a, seen)) : Nat}
      %Equal.sym(Bool, flag(ts, a, seen, j), True{}, f) : {Nat.add(M.ones(_), open_ones(p, 1n+k, ts, a, seen)) == 1n+open_ones(p, 1n+k, ts, a, seen) : Nat}
      {==}
    case 1n++p 1n++h:
      +next = List.append(&2, Nat, seen, [j])
      +kj = {St.apart(k, j, Nat.is_eq(k, j), {==}, St.ahead(h, k, j, e)) : {Nat.is_eq(k, j) == False{} : Bool}}
      +jk = {Ro.not_false(Nat.is_eq(j, k), H.eq_turn(k, j, (%Equal.sym(Bool, Nat.is_eq(k, j), False{}, kj) : M.Yes(Bool.not(_))
        {==}))) : {Nat.is_eq(j, k) == False{} : Bool}}
      +ih = {open_less(p, 1n+k, ts, a, seen, h, j, (%Equal.sym(Nat, Nat.add(h, 1n+k), 1n+Nat.add(h, k), A.add_succ(h, k)) : {_ == j : Nat}
        e), l, f) : {open_ones(p, 1n+k, ts, a, seen) == 1n+open_ones(p, 1n+k, ts, a, next) : Nat}}
      %flag_same(ts, a, seen, j, k, jk) : {open_ones(1n+p, k, ts, a, seen) == 1n+Nat.add(M.ones(_), open_ones(p, 1n+k, ts, a, next)) : Nat}
      %A.add_succ(M.ones(flag(ts, a, seen, k)), open_ones(p, 1n+k, ts, a, next)) : {open_ones(1n+p, k, ts, a, seen) == _ : Nat}
      %ih : {open_ones(1n+p, k, ts, a, seen) == Nat.add(M.ones(flag(ts, a, seen, k)), _) : Nat}
      {==}

def able_lt(+ts: +List<B.Tile>, +a: Nat, +j: Nat, +h: M.Yes(able(ts, a, j))) -> M.Yes(Nat.is_lt(j, B.tlen(ts))):
  +q = G.at(ts, j)
  M.left(Nat.is_lt(j, B.tlen(ts)), Bool.not(Nat.is_eq(a, j)) && (B.has_power(B.block_of(q)) && (B.laser(G.at(ts, a), q) && Bool.not(B.is_node(B.block_of(q))))), h)

def few_go(xs: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>, +h: M.Yes(An.each(xs, ts, a, seen))) -> M.Yes(Nat.is_le(B.rlen(xs), open_ones(B.tlen(ts), 0n, ts, a, seen))):
  match xs:
    case Nil{}:
      A.le_add_r(0n, open_ones(B.tlen(ts), 0n, ts, a, seen))
    case Con{+j, +r}:
      +next = List.append(&2, Nat, seen, [j])
      +c = able(ts, a, j)
      +w = No.new_one(j, seen)
      +cw = {M.left(c && w, An.each(r, ts, a, next), h) : M.Yes(c && w)}
      +yes = {M.left(c, w, cw) : M.Yes(c)}
      %Equal.sym(Nat, open_ones(B.tlen(ts), 0n, ts, a, seen), 1n+open_ones(B.tlen(ts), 0n, ts, a, next),
        open_less(B.tlen(ts), 0n, ts, a, seen, j, j, A.add_zero(j), able_lt(ts, a, j, yes), Po.both(c, Bool.not(B.has_nat(seen, j)), yes, M.left(Bool.not(B.has_nat(seen, j)), Nat.is_lt(B.rlen(seen), 10n), M.right(c, w, cw))))) :
        M.Yes(Nat.is_le(1n+B.rlen(r), _))
      few_go(r, ts, a, next, M.right(c && w, An.each(r, ts, a, next), h))

law few:
  for +xs: +List<Nat>
  for +ts: +List<B.Tile>
  for +a: Nat
  for +h: M.Yes(An.each(xs, ts, a, Nil{}))
  for +t: M.Yes(Nat.is_lt(open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n))
  M.Yes(Nat.is_lt(B.rlen(xs), 10n))

def few(xs, ts, a, h, t):
  A.le_lt_trans(B.rlen(xs), open_ones(B.tlen(ts), 0n, ts, a, Nil{}), 10n, few_go(xs, ts, a, Nil{}, h), t)
