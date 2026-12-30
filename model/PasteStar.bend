import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Machine.bend as M
import ./PasteGame.bend as G
import ./PasteNode.bend as No
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro

# While a print with one node a is being built, every link has a at one end. The
# table is then `star`: a's row is xs, and those in xs have the row [a].
#
# - link_out, link_in: a new link between a and b makes it the star of xs and b.
# - joined_star: who is in one graph with a is in xs or touches a node.

def cell(own: Bool, listed: Bool, a: Nat, xs: +List<Nat>) -> +List<Nat>:
  match own listed:
    case True{} _:
      xs
    case False{} True{}:
      [a]
    case False{} False{}:
      Nil{}

# m rows from row k on; zs are those with a link back.
def rows_of(m: Nat, +k: Nat, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>) -> +List<B.Row>:
  match m:
    case 0n:
      Nil{}
    case 1n++p:
      B.Row{cell(Nat.is_eq(k, a), B.has_nat(zs, k), a, xs)} <> rows_of(p, 1n+k, a, xs, zs)

def star(+n: Nat, +a: Nat, +xs: +List<Nat>) -> +List<B.Row>:
  rows_of(n, 0n, a, xs, xs)

def star_at(m: Nat, +k: Nat, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>, i: Nat, +l: M.Yes(Nat.is_lt(i, m))) ->
    {B.row_at(rows_of(m, k, a, xs, zs), i) == cell(Nat.is_eq(Nat.add(i, k), a), B.has_nat(zs, Nat.add(i, k)), a, xs) : +List<Nat>}:
  match m i:
    case 0n 0n:
      Empty.absurd({B.row_at(Nil{}, 0n) == cell(Nat.is_eq(k, a), B.has_nat(zs, k), a, xs) : +List<Nat>}, M.clash(l))
    case 0n 1n++j:
      Empty.absurd({B.row_at(Nil{}, 1n+j) == cell(Nat.is_eq(1n+Nat.add(j, k), a), B.has_nat(zs, 1n+Nat.add(j, k)), a, xs) : +List<Nat>}, M.clash(l))
    case 1n++p 0n:
      {==}
    case 1n++p 1n++j:
      %A.add_succ(j, k) : {B.row_at(rows_of(p, 1n+k, a, xs, zs), j) == cell(Nat.is_eq(_, a), B.has_nat(zs, _), a, xs) : +List<Nat>}
      star_at(p, 1n+k, a, xs, zs, j, l)

def rows_long(m: Nat, +k: Nat, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>) -> {H.rows_len(rows_of(m, k, a, xs, zs)) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n++p:
      A.succ_cong(H.rows_len(rows_of(p, 1n+k, a, xs, zs)), p, rows_long(p, 1n+k, a, xs, zs))

# ---- Setting a row ----

def after(i: Nat, +k: Nat) -> M.Yes(Nat.is_lt(k, 1n+Nat.add(i, k))):
  match i:
    case 0n:
      A.lt_succ(k)
    case 1n++j:
      A.lt_trans(k, 1n+Nat.add(j, k), 2n+Nat.add(j, k), after(j, k), A.lt_succ(1n+Nat.add(j, k)))

def apart(+k: Nat, +b: Nat, c: Bool, +e: {Nat.is_eq(k, b) == c : Bool}, +l: M.Yes(Nat.is_lt(k, b))) -> {c == False{} : Bool}:
  match c:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false((%A.lt_irrefl(k) : {True{} == _ : Bool}
        Equal.sym(Bool, Nat.is_lt(k, k), True{}, (%Equal.sym(Nat, k, b, A.eq_of_is_eq(k, b, e)) : {Nat.is_lt(k, _) == True{} : Bool}
          l)))))

def ahead(+i: Nat, +k: Nat, -b: Nat, e: {1n+Nat.add(i, k) == b : Nat}) -> M.Yes(Nat.is_lt(k, b)):
  %e : M.Yes(Nat.is_lt(k, _))
  after(i, k)

# a's own row.
def off_cell(c: Bool, +a: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +r: +List<B.Row>) -> {B.Row{cell(False{}, c, a, xs)} <> r == B.Row{cell(False{}, c, a, ys)} <> r : +List<B.Row>}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def own_past(m: Nat, +k: Nat, +a: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +zs: +List<Nat>, +l: M.Yes(Nat.is_lt(a, k))) -> {rows_of(m, k, a, xs, zs) == rows_of(m, k, a, ys, zs) : +List<B.Row>}:
  match m:
    case 0n:
      {==}
    case 1n++p:
      +no = {H.off_of(Nat.is_eq(k, a), H.eq_turn(a, k, (%Equal.sym(Bool, Nat.is_eq(a, k), False{}, apart(a, k, Nat.is_eq(a, k), {==}, l)) : M.Yes(Bool.not(_))
        {==}))) : {Nat.is_eq(k, a) == False{} : Bool}}
      %Equal.sym(Bool, Nat.is_eq(k, a), False{}, no) : {B.Row{cell(_, B.has_nat(zs, k), a, xs)} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{cell(_, B.has_nat(zs, k), a, ys)} <> rows_of(p, 1n+k, a, ys, zs) : +List<B.Row>}
      %own_past(p, 1n+k, a, xs, ys, zs, A.lt_trans(a, k, 1n+k, l, A.lt_succ(k))) : {B.Row{cell(False{}, B.has_nat(zs, k), a, xs)} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{cell(False{}, B.has_nat(zs, k), a, ys)} <> _ : +List<B.Row>}
      off_cell(B.has_nat(zs, k), a, xs, ys, rows_of(p, 1n+k, a, xs, zs))

def set_own(m: Nat, +k: Nat, +a: Nat, +xs: +List<Nat>, +ys: +List<Nat>, +zs: +List<Nat>, i: Nat, +e: {Nat.add(i, k) == a : Nat}) ->
    {B.set_row(rows_of(m, k, a, xs, zs), i, ys) == rows_of(m, k, a, ys, zs) : +List<B.Row>}:
  match m i:
    case 0n _:
      {==}
    case 1n++p 0n:
      +yes = {(%e : {Nat.is_eq(k, _) == True{} : Bool}
        A.is_eq_refl(k)) : {Nat.is_eq(k, a) == True{} : Bool}}
      %Equal.sym(Bool, Nat.is_eq(k, a), True{}, yes) : {B.Row{ys} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{cell(_, B.has_nat(zs, k), a, ys)} <> rows_of(p, 1n+k, a, ys, zs) : +List<B.Row>}
      %own_past(p, 1n+k, a, xs, ys, zs, (%e : M.Yes(Nat.is_lt(_, 1n+k))
        A.lt_succ(k))) : {B.Row{ys} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{ys} <> _ : +List<B.Row>}
      {==}
    case 1n++p 1n++j:
      +no = {apart(k, a, Nat.is_eq(k, a), {==}, ahead(j, k, a, e)) : {Nat.is_eq(k, a) == False{} : Bool}}
      %Equal.sym(Bool, Nat.is_eq(k, a), False{}, no) : {B.Row{cell(_, B.has_nat(zs, k), a, xs)} <> B.set_row(rows_of(p, 1n+k, a, xs, zs), j, ys) == B.Row{cell(_, B.has_nat(zs, k), a, ys)} <> rows_of(p, 1n+k, a, ys, zs) : +List<B.Row>}
      %set_own(p, 1n+k, a, xs, ys, zs, j, (%Equal.sym(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), A.add_succ(j, k)) : {_ == a : Nat}
        e)) : {B.Row{cell(False{}, B.has_nat(zs, k), a, xs)} <> B.set_row(rows_of(p, 1n+k, a, xs, zs), j, ys) == B.Row{cell(False{}, B.has_nat(zs, k), a, ys)} <> _ : +List<B.Row>}
      off_cell(B.has_nat(zs, k), a, xs, ys, B.set_row(rows_of(p, 1n+k, a, xs, zs), j, ys))

# The row of another building b.
def app_other(xs: +List<Nat>, +b: Nat, +x: Nat, +n: {Nat.is_eq(b, x) == False{} : Bool}) -> {B.has_nat(xs, x) == B.has_nat(List.append(&2, Nat, xs, [b]), x) : Bool}:
  match xs:
    case Nil{}:
      %Equal.sym(Bool, Nat.is_eq(b, x), False{}, n) : {False{} == (_ || False{}) : Bool}
      {==}
    case Con{+y, +r}:
      %app_other(r, b, x, n) : {(Nat.is_eq(y, x) || B.has_nat(r, x)) == (Nat.is_eq(y, x) || _) : Bool}
      {==}

def new_other(c: Bool, +xs: +List<Nat>, +b: Nat, +x: Nat, +n: {Nat.is_eq(b, x) == False{} : Bool}) -> {B.has_nat(xs, x) == B.has_nat(B.add_new(c, xs, b), x) : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      app_other(xs, b, x, n)

def with_other(+xs: +List<Nat>, +b: Nat, +x: Nat, +n: {Nat.is_eq(b, x) == False{} : Bool}) -> {B.has_nat(xs, x) == B.has_nat(B.with(xs, b), x) : Bool}:
  new_other(B.has_nat(xs, b), xs, b, x, n)

def back_past(m: Nat, +k: Nat, +a: Nat, +b: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +l: M.Yes(Nat.is_lt(b, k))) -> {rows_of(m, k, a, xs, zs) == rows_of(m, k, a, xs, B.with(zs, b)) : +List<B.Row>}:
  match m:
    case 0n:
      {==}
    case 1n++p:
      %back_past(p, 1n+k, a, b, xs, zs, A.lt_trans(b, k, 1n+k, l, A.lt_succ(k))) : {rows_of(1n+p, k, a, xs, zs) == B.Row{cell(Nat.is_eq(k, a), B.has_nat(B.with(zs, b), k), a, xs)} <> _ : +List<B.Row>}
      %with_other(zs, b, k, apart(b, k, Nat.is_eq(b, k), {==}, l)) : {rows_of(1n+p, k, a, xs, zs) == B.Row{cell(Nat.is_eq(k, a), _, a, xs)} <> rows_of(p, 1n+k, a, xs, zs) : +List<B.Row>}
      {==}

def set_back(m: Nat, +k: Nat, +a: Nat, +b: Nat, +xs: +List<Nat>, +zs: +List<Nat>, i: Nat, +e: {Nat.add(i, k) == b : Nat}, +ab: {Nat.is_eq(b, a) == False{} : Bool}) ->
    {B.set_row(rows_of(m, k, a, xs, zs), i, [a]) == rows_of(m, k, a, xs, B.with(zs, b)) : +List<B.Row>}:
  match m i:
    case 0n _:
      {==}
    case 1n++p 0n:
      +kb = {Equal.sym(Nat, k, b, e) : {b == k : Nat}}
      %back_past(p, 1n+k, a, b, xs, zs, (%e : M.Yes(Nat.is_lt(_, 1n+k))
        A.lt_succ(k))) : {B.Row{[a]} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{cell(Nat.is_eq(k, a), B.has_nat(B.with(zs, b), k), a, xs)} <> _ : +List<B.Row>}
      %kb : {B.Row{[a]} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{cell(Nat.is_eq(_, a), B.has_nat(B.with(zs, b), _), a, xs)} <> rows_of(p, 1n+k, a, xs, zs) : +List<B.Row>}
      %Equal.sym(Bool, Nat.is_eq(b, a), False{}, ab) : {B.Row{[a]} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{cell(_, B.has_nat(B.with(zs, b), b), a, xs)} <> rows_of(p, 1n+k, a, xs, zs) : +List<B.Row>}
      %Equal.sym(Bool, B.has_nat(B.with(zs, b), b), True{}, Ro.with_last(zs, b)) : {B.Row{[a]} <> rows_of(p, 1n+k, a, xs, zs) == B.Row{cell(False{}, _, a, xs)} <> rows_of(p, 1n+k, a, xs, zs) : +List<B.Row>}
      {==}
    case 1n++p 1n++j:
      +kb = {apart(k, b, Nat.is_eq(k, b), {==}, ahead(j, k, b, e)) : {Nat.is_eq(k, b) == False{} : Bool}}
      +bk = {H.off_of(Nat.is_eq(b, k), H.eq_turn(k, b, (%Equal.sym(Bool, Nat.is_eq(k, b), False{}, kb) : M.Yes(Bool.not(_))
        {==}))) : {Nat.is_eq(b, k) == False{} : Bool}}
      +was = {B.Row{cell(Nat.is_eq(k, a), B.has_nat(zs, k), a, xs)} <> B.set_row(rows_of(p, 1n+k, a, xs, zs), j, [a]) : +List<B.Row>}
      %with_other(zs, b, k, bk) : {was == B.Row{cell(Nat.is_eq(k, a), _, a, xs)} <> rows_of(p, 1n+k, a, xs, B.with(zs, b)) : +List<B.Row>}
      %set_back(p, 1n+k, a, b, xs, zs, j, (%Equal.sym(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), A.add_succ(j, k)) : {_ == b : Nat}
        e), ab) : {was == B.Row{cell(Nat.is_eq(k, a), B.has_nat(zs, k), a, xs)} <> _ : +List<B.Row>}
      {==}

# ---- One link ----

def back_row(c: Bool, +a: Nat, +xs: +List<Nat>) -> {B.with(cell(False{}, c, a, xs), a) == [a] : +List<Nat>}:
  match c:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(a, a), True{}, A.is_eq_refl(a)) : {B.add_new(_ || False{}, [a], a) == [a] : +List<Nat>}
      {==}

def zero_at(-m: Nat, +k: Nat, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +i: Nat, h: {B.row_at(rows_of(m, k, a, xs, zs), i) == cell(Nat.is_eq(Nat.add(i, 0n), a), B.has_nat(zs, Nat.add(i, 0n)), a, xs) : +List<Nat>}) ->
    {B.row_at(rows_of(m, k, a, xs, zs), i) == cell(Nat.is_eq(i, a), B.has_nat(zs, i), a, xs) : +List<Nat>}:
  %A.add_zero(i) : {B.row_at(rows_of(m, k, a, xs, zs), i) == cell(Nat.is_eq(_, a), B.has_nat(zs, _), a, xs) : +List<Nat>}
  h

def row_of(+n: Nat, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +i: Nat, +l: M.Yes(Nat.is_lt(i, n))) ->
    {B.row_at(rows_of(n, 0n, a, xs, zs), i) == cell(Nat.is_eq(i, a), B.has_nat(zs, i), a, xs) : +List<Nat>}:
  zero_at(n, 0n, a, xs, zs, i, star_at(n, 0n, a, xs, zs, i, l))

def own_row(+n: Nat, +a: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +l: M.Yes(Nat.is_lt(a, n))) -> {B.row_at(rows_of(n, 0n, a, xs, zs), a) == xs : +List<Nat>}:
  %Equal.sym(+List<Nat>, B.row_at(rows_of(n, 0n, a, xs, zs), a), cell(Nat.is_eq(a, a), B.has_nat(zs, a), a, xs), row_of(n, a, xs, zs, a, l)) : {_ == xs : +List<Nat>}
  %Equal.sym(Bool, Nat.is_eq(a, a), True{}, A.is_eq_refl(a)) : {cell(_, B.has_nat(zs, a), a, xs) == xs : +List<Nat>}
  {==}

def one_own(+n: Nat, +a: Nat, +b: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +l: M.Yes(Nat.is_lt(a, n))) ->
    {B.link_one(rows_of(n, 0n, a, xs, zs), a, b) == rows_of(n, 0n, a, B.with(xs, b), zs) : +List<B.Row>}:
  +rs = rows_of(n, 0n, a, xs, zs)
  %Equal.sym(+List<Nat>, B.row_at(rs, a), xs, own_row(n, a, xs, zs, l)) : {B.set_row(rs, a, B.with(_, b)) == rows_of(n, 0n, a, B.with(xs, b), zs) : +List<B.Row>}
  set_own(n, 0n, a, xs, B.with(xs, b), zs, a, A.add_zero(a))

def one_back(+n: Nat, +a: Nat, +b: Nat, +xs: +List<Nat>, +zs: +List<Nat>, +l: M.Yes(Nat.is_lt(b, n)), +ba: {Nat.is_eq(b, a) == False{} : Bool}) ->
    {B.link_one(rows_of(n, 0n, a, xs, zs), b, a) == rows_of(n, 0n, a, xs, B.with(zs, b)) : +List<B.Row>}:
  +rs = rows_of(n, 0n, a, xs, zs)
  %Equal.sym(+List<Nat>, B.row_at(rs, b), cell(Nat.is_eq(b, a), B.has_nat(zs, b), a, xs), row_of(n, a, xs, zs, b, l)) : {B.set_row(rs, b, B.with(_, a)) == rows_of(n, 0n, a, xs, B.with(zs, b)) : +List<B.Row>}
  %Equal.sym(Bool, Nat.is_eq(b, a), False{}, ba) : {B.set_row(rs, b, B.with(cell(_, B.has_nat(zs, b), a, xs), a)) == rows_of(n, 0n, a, xs, B.with(zs, b)) : +List<B.Row>}
  %Equal.sym(+List<Nat>, B.with(cell(False{}, B.has_nat(zs, b), a, xs), a), [a], back_row(B.has_nat(zs, b), a, xs)) : {B.set_row(rs, b, _) == rows_of(n, 0n, a, xs, B.with(zs, b)) : +List<B.Row>}
  set_back(n, 0n, a, b, xs, zs, b, A.add_zero(b), ba)

law link_out:
  for +n: Nat
  for +a: Nat
  for +b: Nat
  for +xs: +List<Nat>
  for +la: M.Yes(Nat.is_lt(a, n))
  for +lb: M.Yes(Nat.is_lt(b, n))
  for +ba: {Nat.is_eq(b, a) == False{} : Bool}
  {B.link(star(n, a, xs), a, b) == star(n, a, B.with(xs, b)) : +List<B.Row>}

def link_out(n, a, b, xs, la, lb, ba):
  %Equal.sym(+List<B.Row>, B.link_one(star(n, a, xs), a, b), rows_of(n, 0n, a, B.with(xs, b), xs), one_own(n, a, b, xs, xs, la)) : {B.link_one(_, b, a) == star(n, a, B.with(xs, b)) : +List<B.Row>}
  one_back(n, a, b, B.with(xs, b), xs, lb, ba)

law link_in:
  for +n: Nat
  for +a: Nat
  for +b: Nat
  for +xs: +List<Nat>
  for +la: M.Yes(Nat.is_lt(a, n))
  for +lb: M.Yes(Nat.is_lt(b, n))
  for +ba: {Nat.is_eq(b, a) == False{} : Bool}
  {B.link(star(n, a, xs), b, a) == star(n, a, B.with(xs, b)) : +List<B.Row>}

def link_in(n, a, b, xs, la, lb, ba):
  %Equal.sym(+List<B.Row>, B.link_one(star(n, a, xs), b, a), rows_of(n, 0n, a, xs, B.with(xs, b)), one_back(n, a, b, xs, xs, lb, ba)) : {B.link_one(_, a, b) == star(n, a, B.with(xs, b)) : +List<B.Row>}
  one_own(n, a, b, xs, B.with(xs, b), la)

# ---- Who is in one graph with a ----

def any_near(ps: +List<B.Tile>, +q: B.Tile) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      B.near_power(q, p) || any_near(r, q)

# Building k, the tile q, is a itself, in xs, or touches a node.
def tied(+ps: +List<B.Tile>, +a: Nat, +xs: +List<Nat>, +k: Nat, +q: B.Tile) -> Bool:
  (Nat.is_eq(k, a) || B.has_nat(xs, k)) || any_near(ps, q)

def all_tied(qs: +List<B.Tile>, on: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +a: Nat, +xs: +List<Nat>) -> Bool:
  match qs on:
    case Con{+q, r} Con{o, os}:
      Bool.and(Po.imp(o, tied(ps, a, xs, k, q)), all_tied(r, os, 1n+k, ps, a, xs))
    case _ _:
      True{}

def yes_imp(b: Bool) -> M.Yes(Po.imp(b, True{})):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def cell_has(own: Bool, listed: Bool, +a: Nat, +xs: +List<Nat>, +j: Nat) -> M.Yes(Po.imp(B.has_nat(cell(own, listed, a, xs), j), own || listed)):
  match own listed:
    case True{} _:
      yes_imp(B.has_nat(xs, j))
    case False{} True{}:
      yes_imp(B.has_nat([a], j))
    case False{} False{}:
      {==}

def star_has(m: Nat, +k: Nat, +a: Nat, +xs: +List<Nat>, i: Nat, +j: Nat) ->
    M.Yes(Po.imp(B.has_nat(B.row_at(rows_of(m, k, a, xs, xs), i), j), Nat.is_eq(Nat.add(i, k), a) || B.has_nat(xs, Nat.add(i, k)))):
  match m i:
    case 0n _:
      {==}
    case 1n++p 0n:
      cell_has(Nat.is_eq(k, a), B.has_nat(xs, k), a, xs, j)
    case 1n++p 1n++h:
      %A.add_succ(h, k) : M.Yes(Po.imp(B.has_nat(B.row_at(rows_of(p, 1n+k, a, xs, xs), h), j), Nat.is_eq(_, a) || B.has_nat(xs, _)))
      star_has(p, 1n+k, a, xs, h, j)

def links_tied(+n: Nat, +a: Nat, +xs: +List<Nat>, +i: Nat, +j: Nat) -> M.Yes(Po.imp(B.has_nat(B.row_at(star(n, a, xs), i), j), Nat.is_eq(i, a) || B.has_nat(xs, i))):
  %A.add_zero(i) : M.Yes(Po.imp(B.has_nat(B.row_at(star(n, a, xs), i), j), Nat.is_eq(_, a) || B.has_nat(xs, _)))
  star_has(n, 0n, a, xs, i, j)

# (o and (h or n)) or more, where h gives t, n gives s and more gives t or s.
def imp_r(s: Bool, +n: Bool) -> M.Yes(Po.imp(s, n || s)):
  match s:
    case True{}:
      Ro.or_r(n, True{}, {==})
    case False{}:
      {==}

def turn(n: Bool, +t: Bool, +s: Bool) -> M.Yes(Po.imp(n || (t || s), t || (n || s))):
  match n:
    case True{}:
      Ro.or_r(t, True{}, {==})
    case False{}:
      Po.imp_self(t || s)

def step_go(o: Bool, h: Bool, +n: Bool, +more: Bool, +t: Bool, +s: Bool, +x: M.Yes(Po.imp(h, t)), +y: M.Yes(Po.imp(more, t || s))) -> M.Yes(Po.imp((o && (h || n)) || more, t || (n || s))):
  match o h:
    case False{} _:
      Po.imp_then(more, t || s, t || (n || s), y, Po.imp_or(t, s, t, n || s, Po.imp_self(t), imp_r(s, n)))
    case True{} True{}:
      No.or_l(t, n || s, x)
    case True{} False{}:
      Po.imp_then(n || more, n || (t || s), t || (n || s), Po.imp_or(n, more, n, t || s, Po.imp_self(n), y), turn(n, t, s))

def any_tied(ps: +List<B.Tile>, on: +List<Bool>, +j: Nat, +q: B.Tile, +n: Nat, +a: Nat, +xs: +List<Nat>, +k: Nat) ->
    M.Yes(Po.imp(B.any_on(ps, on, j, q, B.row_at(star(n, a, xs), k)), (Nat.is_eq(k, a) || B.has_nat(xs, k)) || any_near(ps, q))):
  match ps on:
    case Nil{} _:
      {==}
    case Con{p, r} Nil{}:
      {==}
    case Con{+p, +r} Con{+o, +os}:
      +mine = B.row_at(star(n, a, xs), k)
      step_go(o, B.has_nat(mine, j), B.near_power(q, p), B.any_on(r, os, 1n+j, q, mine), Nat.is_eq(k, a) || B.has_nat(xs, k), any_near(r, q), links_tied(n, a, xs, k, j), any_tied(r, os, 1n+j, q, n, a, xs, k))

def two_imp(a: Bool, +b: Bool, +c: Bool, x: M.Yes(Po.imp(a, c)), y: M.Yes(Po.imp(b, c))) -> M.Yes(Po.imp(a || b, c)):
  match a:
    case True{}:
      x
    case False{}:
      y

def round_tied(qs: +List<B.Tile>, old: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +a: Nat, +xs: +List<Nat>, +h: M.Yes(all_tied(qs, old, k, ps, a, xs))) ->
    M.Yes(all_tied(qs, B.round(qs, old, k, ps, on, star(n, a, xs)), k, ps, a, xs)):
  match qs old:
    case Nil{} _:
      {==}
    case Con{q, r} Nil{}:
      {==}
    case Con{+q, +r} Con{+o, +os}:
      +rs = star(n, a, xs)
      +t = tied(ps, a, xs, k, q)
      +any = B.any_on(ps, on, 0n, q, B.row_at(rs, k))
      +hs = all_tied(r, os, 1n+k, ps, a, xs)
      Po.both(Po.imp(o || any, t), all_tied(r, B.round(r, os, 1n+k, ps, on, rs), 1n+k, ps, a, xs),
        two_imp(o, any, t, M.left(Po.imp(o, t), hs, h), any_tied(ps, on, 0n, q, n, a, xs, k)), round_tied(r, os, 1n+k, ps, on, n, a, xs, M.right(Po.imp(o, t), hs, h)))

def spread_tied(f: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +a: Nat, +xs: +List<Nat>, +h: M.Yes(all_tied(ps, on, 0n, ps, a, xs))) ->
    M.Yes(all_tied(ps, B.spread(f, ps, star(n, a, xs), on), 0n, ps, a, xs)):
  match f:
    case 0n:
      h
    case 1n+g:
      spread_tied(g, ps, B.round(ps, on, 0n, ps, on, star(n, a, xs)), n, a, xs, round_tied(ps, on, 0n, ps, on, n, a, xs, h))

def imp_two(x: Bool, +y: Bool, +z: Bool) -> M.Yes(Po.imp(x, (x || y) || z)):
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def only_tied(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +a: Nat, +xs: +List<Nat>) -> M.Yes(all_tied(qs, G.only(qs, k, a), k, ps, a, xs)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      Po.both(Po.imp(Nat.is_eq(k, a), tied(ps, a, xs, k, q)), all_tied(r, G.only(r, 1n+k, a), 1n+k, ps, a, xs), imp_two(Nat.is_eq(k, a), B.has_nat(xs, k), any_near(ps, q)), only_tied(r, 1n+k, ps, a, xs))

def tied_at(qs: +List<B.Tile>, on: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +a: Nat, +xs: +List<Nat>, i: Nat, +h: M.Yes(all_tied(qs, on, k, ps, a, xs)), +l: M.Yes(Nat.is_lt(i, B.tlen(qs)))) ->
    M.Yes(Po.imp(B.bool_at(on, i), tied(ps, a, xs, Nat.add(i, k), G.at(qs, i)))):
  match qs on i:
    case Nil{} _ 0n:
      Empty.absurd(M.Yes(Po.imp(B.bool_at(on, 0n), tied(ps, a, xs, k, G.at(Nil{}, 0n)))), M.clash(l))
    case Nil{} _ 1n++j:
      Empty.absurd(M.Yes(Po.imp(B.bool_at(on, 1n+j), tied(ps, a, xs, 1n+Nat.add(j, k), G.at(Nil{}, 1n+j)))), M.clash(l))
    case Con{q, r} Nil{} _:
      {==}
    case Con{+q, +r} Con{+o, +os} 0n:
      M.left(Po.imp(o, tied(ps, a, xs, k, q)), all_tied(r, os, 1n+k, ps, a, xs), h)
    case Con{+q, +r} Con{+o, +os} 1n++j:
      %A.add_succ(j, k) : M.Yes(Po.imp(B.bool_at(os, j), tied(ps, a, xs, _, G.at(r, j))))
      tied_at(r, os, 1n+k, ps, a, xs, j, M.right(Po.imp(o, tied(ps, a, xs, k, q)), all_tied(r, os, 1n+k, ps, a, xs), h), l)

law joined_star:
  for +ps: +List<B.Tile>
  for +n: Nat
  for +a: Nat
  for +xs: +List<Nat>
  for +u: Nat
  for +l: M.Yes(Nat.is_lt(u, B.tlen(ps)))
  M.Yes(Po.imp(G.joined(ps, star(n, a, xs), a, u), tied(ps, a, xs, u, G.at(ps, u))))

def joined_star(ps, n, a, xs, u, l):
  +on = B.spread(B.members(ps), ps, star(n, a, xs), G.only(ps, 0n, a))
  %A.add_zero(u) : M.Yes(Po.imp(B.bool_at(on, u), tied(ps, a, xs, _, G.at(ps, u))))
  tied_at(ps, on, 0n, ps, a, xs, u, spread_tied(B.members(ps), ps, G.only(ps, 0n, a), n, a, xs, only_tied(ps, 0n, ps, a, xs)), l)
