import Base
import ./Arith.bend as A
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteSame.bend as Sa

# A node a that gets the links ks, which lead to the buildings xs.
#
# - row_is: if each link leads to a power user in reach that it didn't have yet,
#   and the node had none before, its links are then exactly xs, and each of them
#   is linked to the node.
# - lit_by: if the node has power, so has every building that it is linked to or
#   touches.

# A link found building b: it is j, uses power and is in reach of the node.
def spot_is(s: Maybe<&2, B.Spot>, +j: Nat, +a: Nat, +pa: B.Tile, +n: Nat) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{+b, +q}}:
      Bool.and(Nat.is_eq(b, j), Bool.and(Bool.not(Nat.is_eq(a, b)), Bool.and(B.has_power(B.block_of(q)), Bool.and(B.laser(pa, q),
        Bool.and(Bool.not(B.is_node(B.block_of(q))), Nat.is_lt(b, n))))))

def new_one(+j: Nat, +seen: +List<Nat>) -> Bool:
  Bool.and(Bool.not(B.has_nat(seen, j)), Nat.is_lt(B.rlen(seen), 10n))

def pairs(ks: +List<Game.Link>, xs: +List<Nat>, +ps: +List<B.Tile>, +a: Nat, +pa: B.Tile, +n: Nat, +seen: +List<Nat>) -> Bool:
  match ks xs:
    case Nil{} Nil{}:
      True{}
    case Con{Game.Link{+tx, +ty}, ks2} Con{+j, xs2}:
      Bool.and(Bool.and(spot_is(B.find(ps, 0n, tx, ty), j, a, pa, n), new_one(j, seen)), pairs(ks2, xs2, ps, a, pa, n, List.append(&2, Nat, seen, [j])))
    case _ _:
      False{}

def back(xs: +List<Nat>, +rs: +List<B.Row>, +a: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, r}:
      Bool.and(B.has_nat(B.row_at(rs, x), a), back(r, rs, a))

# The links of node a are xs, and they lead both ways.
def Holds(+rs: +List<B.Row>, +a: Nat, +n: Nat, +xs: +List<Nat>) -> Data:
  M.Both({B.row_at(rs, a) == xs : +List<Nat>}, M.Both({H.rows_len(rs) == n : Nat}, M.Yes(back(xs, rs, a))))

def first(-P: Data, -Q: Data, h: M.Both(P, Q)) -> P:
  (p, q) = h
  p

def second(-P: Data, -Q: Data, h: M.Both(P, Q)) -> Q:
  (p, q) = h
  q

def the_row(+rs: +List<B.Row>, +a: Nat, +n: Nat, +xs: +List<Nat>, +h: Holds(rs, a, n, xs)) -> {B.row_at(rs, a) == xs : +List<Nat>}:
  first({B.row_at(rs, a) == xs : +List<Nat>}, M.Both({H.rows_len(rs) == n : Nat}, M.Yes(back(xs, rs, a))), h)

def the_rest(+rs: +List<B.Row>, +a: Nat, +n: Nat, +xs: +List<Nat>, +h: Holds(rs, a, n, xs)) -> M.Both({H.rows_len(rs) == n : Nat}, M.Yes(back(xs, rs, a))):
  second({B.row_at(rs, a) == xs : +List<Nat>}, M.Both({H.rows_len(rs) == n : Nat}, M.Yes(back(xs, rs, a))), h)

def the_len(+rs: +List<B.Row>, +a: Nat, +n: Nat, +xs: +List<Nat>, +h: Holds(rs, a, n, xs)) -> {H.rows_len(rs) == n : Nat}:
  first({H.rows_len(rs) == n : Nat}, M.Yes(back(xs, rs, a)), the_rest(rs, a, n, xs, h))

def goes_back(+rs: +List<B.Row>, +a: Nat, +n: Nat, +xs: +List<Nat>, +h: Holds(rs, a, n, xs)) -> M.Yes(back(xs, rs, a)):
  second({H.rows_len(rs) == n : Nat}, M.Yes(back(xs, rs, a)), the_rest(rs, a, n, xs, h))

# ---- Rows ----

def all_cons(ys: +List<Nat>, +xs: +List<Nat>, +x: Nat, +h: M.Yes(Po.has_all(ys, xs))) -> M.Yes(Po.has_all(ys, x <> xs)):
  match ys:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      Po.both(B.has_nat(x <> xs, y), Po.has_all(r, x <> xs), Ro.or_r(Nat.is_eq(x, y), B.has_nat(xs, y), M.left(B.has_nat(xs, y), Po.has_all(r, xs), h)),
        all_cons(r, xs, x, M.right(B.has_nat(xs, y), Po.has_all(r, xs), h)))

def or_l(a: Bool, +b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

def all_self(xs: +List<Nat>) -> M.Yes(Po.has_all(xs, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Po.both(B.has_nat(x <> r, x), Po.has_all(r, x <> r), or_l(Nat.is_eq(x, x), B.has_nat(r, x), A.is_eq_refl(x)), all_cons(r, r, x, all_self(r)))

def rows_self(rs: +List<B.Row>) -> M.Yes(Po.rows_in(rs, rs)):
  match rs:
    case Nil{}:
      {==}
    case Con{B.Row{+xs}, +r}:
      Po.both(Po.has_all(xs, xs), Po.rows_in(r, r), all_self(xs), rows_self(r))

def back_in(xs: +List<Nat>, +rs: +List<B.Row>, +ss: +List<B.Row>, +a: Nat, +h: M.Yes(Po.rows_in(rs, ss)), +b: M.Yes(back(xs, rs, a))) -> M.Yes(back(xs, ss, a)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +was = B.has_nat(B.row_at(rs, x), a)
      Po.both(B.has_nat(B.row_at(ss, x), a), back(r, ss, a),
        Ro.apply(was, B.has_nat(B.row_at(ss, x), a), Po.has_in(B.row_at(rs, x), B.row_at(ss, x), a, Po.row_in(rs, ss, x, h)), M.left(was, back(r, rs, a), b)),
        back_in(r, rs, ss, a, h, M.right(was, back(r, rs, a), b)))

def back_app(xs: +List<Nat>, +b: Nat, +rs: +List<B.Row>, +a: Nat, +h: M.Yes(back(xs, rs, a)), +y: M.Yes(B.has_nat(B.row_at(rs, b), a))) -> M.Yes(back(List.append(&2, Nat, xs, [b]), rs, a)):
  match xs:
    case Nil{}:
      Po.both(B.has_nat(B.row_at(rs, b), a), True{}, y, {==})
    case Con{+x, +r}:
      +was = B.has_nat(B.row_at(rs, x), a)
      Po.both(was, back(List.append(&2, Nat, r, [b]), rs, a), M.left(was, back(r, rs, a), h), back_app(r, b, rs, a, M.right(was, back(r, rs, a), h), y))

# Whatever holds of a building in the row holds of j if j is that one.
def back_go(+x: Nat, +j: Nat, +rs: +List<B.Row>, +a: Nat, c: Bool, +more: Bool, +e: {Nat.is_eq(x, j) == c : Bool}, +h: M.Yes(B.has_nat(B.row_at(rs, x), a)),
  r: M.Yes(Po.imp(more, B.has_nat(B.row_at(rs, j), a)))) -> M.Yes(Po.imp(c || more, B.has_nat(B.row_at(rs, j), a))):
  match c:
    case True{}:
      %A.eq_of_is_eq(x, j, e) : M.Yes(B.has_nat(B.row_at(rs, _), a))
      h
    case False{}:
      r

def back_or(xs: +List<Nat>, +rs: +List<B.Row>, +a: Nat, +j: Nat, +h: M.Yes(back(xs, rs, a))) -> M.Yes(Po.imp(B.has_nat(xs, j), B.has_nat(B.row_at(rs, j), a))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +was = B.has_nat(B.row_at(rs, x), a)
      back_go(x, j, rs, a, Nat.is_eq(x, j), B.has_nat(r, j), {==}, M.left(was, back(r, rs, a), h), back_or(r, rs, a, j, M.right(was, back(r, rs, a), h)))

def ranged(rs: +List<B.Row>, i: Nat, h: M.Yes(Nat.is_lt(i, H.rows_len(rs)))) -> M.Yes(Ro.in_range(rs, i)):
  match rs i:
    case Nil{} 0n:
      h
    case Nil{} 1n+j:
      h
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+j:
      ranged(r, j, h)

# ---- One link ----

def link_case(u: Bool, k: Bool, -rs: +List<B.Row>, -a: Nat, -b: Nat, +n: {u == False{} : Bool}, +y: M.Yes(k)) -> {B.toggle_go(u, k, rs, a, b) == B.link(rs, a, b) : +List<B.Row>}:
  match u k:
    case True{} _:
      Empty.absurd({B.unlink(rs, a, b) == B.link(rs, a, b) : +List<B.Row>}, A.true_false(n))
    case False{} True{}:
      {==}
    case False{} False{}:
      Empty.absurd({rs == B.link(rs, a, b) : +List<B.Row>}, M.clash(y))

def new_row(c: Bool, +xs: +List<Nat>, +b: Nat, +e: {c == False{} : Bool}) -> {B.add_new(c, xs, b) == List.append(&2, Nat, xs, [b]) : +List<Nat>}:
  match c:
    case True{}:
      Empty.absurd({xs == List.append(&2, Nat, xs, [b]) : +List<Nat>}, A.true_false(e))
    case False{}:
      {==}

def link_holds(+rs: +List<B.Row>, +a: Nat, +b: Nat, +n: Nat, +xs: +List<Nat>, +h: Holds(rs, a, n, xs), +ra: M.Yes(Nat.is_lt(a, n)), +rb: M.Yes(Nat.is_lt(b, n)),
  +ab: M.Yes(Bool.not(Nat.is_eq(a, b))), +new: M.Yes(Bool.not(B.has_nat(xs, b)))) -> Holds(B.link(rs, a, b), a, n, List.append(&2, Nat, xs, [b])):
  +row = {the_row(rs, a, n, xs, h) : {B.row_at(rs, a) == xs : +List<Nat>}}
  +len = {the_len(rs, a, n, xs, h) : {H.rows_len(rs) == n : Nat}}
  +bk = {goes_back(rs, a, n, xs, h) : M.Yes(back(xs, rs, a))}
  +wa = B.with(B.row_at(rs, a), b)
  +one = B.set_row(rs, a, wa)
  +wb = B.with(B.row_at(one, b), a)
  +two = B.set_row(one, b, wb)
  +ba = {H.eq_turn(a, b, ab) : M.Yes(Bool.not(Nat.is_eq(b, a)))}
  +l1 = {H.set_len(rs, a, wa) : {H.rows_len(one) == H.rows_len(rs) : Nat}}
  +in_a = {ranged(rs, a, (%Equal.sym(Nat, H.rows_len(rs), n, len) : M.Yes(Nat.is_lt(a, _))
    ra)) : M.Yes(Ro.in_range(rs, a))}
  +in_b = {ranged(one, b, (%Equal.sym(Nat, H.rows_len(one), H.rows_len(rs), l1) : M.Yes(Nat.is_lt(b, _))
    %Equal.sym(Nat, H.rows_len(rs), n, len) : M.Yes(Nat.is_lt(b, _))
    rb)) : M.Yes(Ro.in_range(one, b))}
  ((%Equal.sym(+List<Nat>, B.row_at(two, a), B.row_at(one, a), Ro.set_other(one, b, wb, a, ba)) : {_ == List.append(&2, Nat, xs, [b]) : +List<Nat>}
    %Equal.sym(+List<Nat>, B.row_at(one, a), wa, Ro.set_here(rs, a, wa, in_a)) : {_ == List.append(&2, Nat, xs, [b]) : +List<Nat>}
    %Equal.sym(+List<Nat>, B.row_at(rs, a), xs, row) : {B.with(_, b) == List.append(&2, Nat, xs, [b]) : +List<Nat>}
    new_row(B.has_nat(xs, b), xs, b, Ro.not_false(B.has_nat(xs, b), new))),
   ((%Equal.sym(Nat, H.rows_len(two), H.rows_len(one), H.set_len(one, b, wb)) : {_ == n : Nat}
     %Equal.sym(Nat, H.rows_len(one), H.rows_len(rs), l1) : {_ == n : Nat}
     len),
    back_app(xs, b, two, a, back_in(xs, rs, two, a, Ro.link_in(rs, rs, a, b, rows_self(rs)), bk),
      (%Equal.sym(+List<Nat>, B.row_at(two, b), wb, Ro.set_here(one, b, wb, in_b)) : M.Yes(B.has_nat(_, a))
       Ro.with_last(B.row_at(one, b), a)))))

def and_no(a: Bool, b: Bool, e: {b == False{} : Bool}) -> {(a && b) == False{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      {==}

def relink_holds(s: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat, +j: Nat, +n: Nat, +xs: +List<Nat>, +h: Holds(rs, a, n, xs),
  +ra: M.Yes(Nat.is_lt(a, n)), +ok: M.Yes(spot_is(s, j, a, pa, n)), +new: M.Yes(new_one(j, xs))) -> Holds(B.relink(s, rs, a, pa, tx, ty), a, n, List.append(&2, Nat, xs, [j])):
  match s:
    case None{}:
      Empty.absurd(Holds(rs, a, n, List.append(&2, Nat, xs, [j])), M.clash(ok))
    case Some{B.Spot{+b, +q}}:
      +c1 = Nat.is_eq(b, j)
      +c2 = Bool.not(Nat.is_eq(a, b))
      +c3 = B.has_power(B.block_of(q))
      +c4 = B.laser(pa, q)
      +c5 = Bool.not(B.is_node(B.block_of(q)))
      +c6 = Nat.is_lt(b, n)
      +r1 = {M.right(c1, c2 && (c3 && (c4 && (c5 && c6))), ok) : M.Yes(c2 && (c3 && (c4 && (c5 && c6))))}
      +r2 = {M.right(c2, c3 && (c4 && (c5 && c6)), r1) : M.Yes(c3 && (c4 && (c5 && c6)))}
      +r3 = {M.right(c3, c4 && (c5 && c6), r2) : M.Yes(c4 && (c5 && c6))}
      +r4 = {M.right(c4, c5 && c6, r3) : M.Yes(c5 && c6)}
      +bj = {A.eq_of_is_eq(b, j, M.left(c1, c2 && (c3 && (c4 && (c5 && c6))), ok)) : {b == j : Nat}}
      +ab = {M.left(c2, c3 && (c4 && (c5 && c6)), r1) : M.Yes(c2)}
      +fresh = {(%Equal.sym(Nat, b, j, bj) : M.Yes(Bool.not(B.has_nat(xs, _)))
        M.left(Bool.not(B.has_nat(xs, j)), Nat.is_lt(B.rlen(xs), 10n), new)) : M.Yes(Bool.not(B.has_nat(xs, b)))}
      +row = {the_row(rs, a, n, xs, h) : {B.row_at(rs, a) == xs : +List<Nat>}}
      +row_has = {(%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, row) : {B.has_nat(_, b) == False{} : Bool}
        Ro.not_false(B.has_nat(xs, b), fresh)) : {B.has_nat(B.row_at(rs, a), b) == False{} : Bool}}
      +room = {(%Equal.sym(+List<Nat>, B.row_at(rs, a), xs, row) : M.Yes(Nat.is_lt(B.rlen(_), 10n))
        M.right(Bool.not(B.has_nat(xs, j)), Nat.is_lt(B.rlen(xs), 10n), new)) : M.Yes(Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))}
      +far = B.is_node(B.block_of(q)) && B.laser(q, pa)
      +slot = Nat.is_lt(B.rlen(B.row_at(rs, b)), 10n) || B.has_nat(B.row_at(rs, b), a)
      +full = Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)
      %Equal.sym(+List<B.Row>, B.relink(Some{B.Spot{b, q}}, rs, a, pa, tx, ty), B.link(rs, a, b),
        link_case(B.own_tile(q, tx, ty) && B.has_nat(B.row_at(rs, a), b), c2 && (c3 && ((c4 || far) && ((c5 || slot) && full))), rs, a, b,
          and_no(B.own_tile(q, tx, ty), B.has_nat(B.row_at(rs, a), b), row_has),
          Po.both(c2, c3 && ((c4 || far) && ((c5 || slot) && full)), ab, Po.both(c3, (c4 || far) && ((c5 || slot) && full), M.left(c3, c4 && (c5 && c6), r2),
            Po.both(c4 || far, (c5 || slot) && full, or_l(c4, far, M.left(c4, c5 && c6, r3)), Po.both(c5 || slot, full, or_l(c5, slot, M.left(c5, c6, r4)), room)))))) :
        Holds(_, a, n, List.append(&2, Nat, xs, [j]))
      %bj : Holds(B.link(rs, a, b), a, n, List.append(&2, Nat, xs, [_]))
      link_holds(rs, a, b, n, xs, h, ra, M.right(c5, c6, r4), ab, fresh)

def app_more(xs: +List<Nat>, +j: Nat, +ys: +List<Nat>) -> {List.append(&2, Nat, List.append(&2, Nat, xs, [j]), ys) == List.append(&2, Nat, xs, j <> ys) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %app_more(r, j, ys) : {List.append(&2, Nat, List.append(&2, Nat, x <> r, [j]), ys) == x <> _ : +List<Nat>}
      {==}

def app_nil(xs: +List<Nat>) -> {xs == List.append(&2, Nat, xs, Nil{}) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %app_nil(r) : {x <> r == x <> _ : +List<Nat>}
      {==}

def pairs_none(k: Game.Link, r: +List<Game.Link>, +ps: +List<B.Tile>, +a: Nat, +pa: B.Tile, +n: Nat, +seen: +List<Nat>, h: M.Yes(pairs(k <> r, Nil{}, ps, a, pa, n, seen))) -> M.Yes(False{}):
  match k:
    case Game.Link{tx, ty}:
      h

law row_is:
  for ks: +List<Game.Link>
  for xs: +List<Nat>
  for +ps: +List<B.Tile>
  for +rs: +List<B.Row>
  for +a: Nat
  for +pa: B.Tile
  for +n: Nat
  for +seen: +List<Nat>
  for +h: Holds(rs, a, n, seen)
  for +ra: M.Yes(Nat.is_lt(a, n))
  for +ok: M.Yes(pairs(ks, xs, ps, a, pa, n, seen))
  Holds(B.node_links(ks, ps, rs, a, pa), a, n, List.append(&2, Nat, seen, xs))

def row_is(ks, xs, ps, rs, a, pa, n, seen, h, ra, ok):
  match ks xs:
    case Nil{} Nil{}:
      %app_nil(seen) : Holds(rs, a, n, _)
      h
    case Nil{} Con{x, r}:
      Empty.absurd(Holds(rs, a, n, List.append(&2, Nat, seen, x <> r)), M.clash(ok))
    case Con{k, r} Nil{}:
      Empty.absurd(Holds(B.node_links(k <> r, ps, rs, a, pa), a, n, List.append(&2, Nat, seen, Nil{})), M.clash(pairs_none(k, r, ps, a, pa, n, seen, ok)))
    case Con{Game.Link{+tx, +ty}, +ks2} Con{+j, +xs2}:
      +s = B.find(ps, 0n, tx, ty)
      +c = spot_is(s, j, a, pa, n)
      +d = new_one(j, seen)
      +more = pairs(ks2, xs2, ps, a, pa, n, List.append(&2, Nat, seen, [j]))
      +cd = {M.left(c && d, more, ok) : M.Yes(c && d)}
      %app_more(seen, j, xs2) : Holds(B.node_links(Game.Link{tx, ty} <> ks2, ps, rs, a, pa), a, n, _)
      row_is(ks2, xs2, ps, B.relink(s, rs, a, pa, tx, ty), a, pa, n, List.append(&2, Nat, seen, [j]),
        relink_holds(s, rs, a, pa, tx, ty, j, n, seen, h, ra, M.left(c, d, cd), M.right(c, d, cd)), ra, M.right(c && d, more, ok))
