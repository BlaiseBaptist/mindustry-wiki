import Base

# PasteRows of claude/bend2-paste (99a01bc), with the lemmas of GenLit.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Home.bend as H
import ./Machine.bend as M
import ./GenLit.bend as Li

# The table of power links while buildings are finished one after another: what
# a link adds, what it leaves alone, and that a building that isn't there yet
# (`clean`) has no links.

def is_empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

def apply(a: Bool, -b: Bool, h: M.Yes(Li.imp(a, b)), x: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(x))

def not_false(b: Bool, h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{}:
      {==}

def or_r(a: Bool, -b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# ---- One row ----

def app_has(xs: +List<Nat>, +b: Nat, +x: Nat) -> M.Yes(Li.imp(B.has_nat(xs, x), B.has_nat(List.append(&2, Nat, xs, [b]), x))):
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      Li.imp_or(Nat.is_eq(y, x), B.has_nat(r, x), Nat.is_eq(y, x), B.has_nat(List.append(&2, Nat, r, [b]), x), Li.imp_self(Nat.is_eq(y, x)), app_has(r, b, x))

def app_last(xs: +List<Nat>, +b: Nat) -> M.Yes(B.has_nat(List.append(&2, Nat, xs, [b]), b)):
  match xs:
    case Nil{}:
      %Equal.sym(Bool, Nat.is_eq(b, b), True{}, A.is_eq_refl(b)) : M.Yes(_ || False{})
      {==}
    case Con{+y, +r}:
      or_r(Nat.is_eq(y, b), B.has_nat(List.append(&2, Nat, r, [b]), b), app_last(r, b))

def new_has(c: Bool, +xs: +List<Nat>, +b: Nat, +x: Nat) -> M.Yes(Li.imp(B.has_nat(xs, x), B.has_nat(B.add_new(c, xs, b), x))):
  match c:
    case True{}:
      Li.imp_self(B.has_nat(xs, x))
    case False{}:
      app_has(xs, b, x)

def new_last(c: Bool, +xs: +List<Nat>, +b: Nat, +e: {B.has_nat(xs, b) == c : Bool}) -> M.Yes(B.has_nat(B.add_new(c, xs, b), b)):
  match c:
    case True{}:
      e
    case False{}:
      app_last(xs, b)

def with_last(+xs: +List<Nat>, +b: Nat) -> M.Yes(B.has_nat(B.with(xs, b), b)):
  new_last(B.has_nat(xs, b), xs, b, {==})

def all_with(ys: +List<Nat>, +xs: +List<Nat>, +b: Nat, +h: M.Yes(Li.has_all(ys, xs))) -> M.Yes(Li.has_all(ys, B.with(xs, b))):
  match ys:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      Li.both(B.has_nat(B.with(xs, b), y), Li.has_all(r, B.with(xs, b)),
        apply(B.has_nat(xs, y), B.has_nat(B.with(xs, b), y), new_has(B.has_nat(xs, b), xs, b, y), M.left(B.has_nat(xs, y), Li.has_all(r, xs), h)),
        all_with(r, xs, b, M.right(B.has_nat(xs, y), Li.has_all(r, xs), h)))

def drop_has(c: Bool, +y: Nat, +b: Nat, +x: Nat, +more: Bool, +w: +List<Nat>, +e: {Nat.is_eq(y, b) == c : Bool}, +n: M.Yes(Bool.not(Nat.is_eq(b, x))),
  +h: M.Yes(Li.imp(more, B.has_nat(w, x)))) -> M.Yes(Li.imp(Nat.is_eq(y, x) || more, B.has_nat(B.drop_if(c, y, w), x))):
  match c:
    case True{}:
      %Equal.sym(Nat, y, b, A.eq_of_is_eq(y, b, e)) : M.Yes(Li.imp(Nat.is_eq(_, x) || more, B.has_nat(w, x)))
      %Equal.sym(Bool, Nat.is_eq(b, x), False{}, not_false(Nat.is_eq(b, x), n)) : M.Yes(Li.imp(_ || more, B.has_nat(w, x)))
      h
    case False{}:
      Li.imp_or(Nat.is_eq(y, x), more, Nat.is_eq(y, x), B.has_nat(w, x), Li.imp_self(Nat.is_eq(y, x)), h)

def without_has(xs: +List<Nat>, +b: Nat, +x: Nat, +n: M.Yes(Bool.not(Nat.is_eq(b, x)))) -> M.Yes(Li.imp(B.has_nat(xs, x), B.has_nat(B.without(xs, b), x))):
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      drop_has(Nat.is_eq(y, b), y, b, x, B.has_nat(r, x), B.without(r, b), {==}, n, without_has(r, b, x, n))

def not_l(a: Bool, -b: Bool, h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(a)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def not_r(a: Bool, +b: Bool, h: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(Bool.not(b)), M.clash(h))
    case False{}:
      h

def all_without(ys: +List<Nat>, +xs: +List<Nat>, +b: Nat, +h: M.Yes(Li.has_all(ys, xs)), +n: M.Yes(Bool.not(B.has_nat(ys, b)))) ->
    M.Yes(Li.has_all(ys, B.without(xs, b))):
  match ys:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      Li.both(B.has_nat(B.without(xs, b), y), Li.has_all(r, B.without(xs, b)),
        apply(B.has_nat(xs, y), B.has_nat(B.without(xs, b), y), without_has(xs, b, y, H.eq_turn(y, b, not_l(Nat.is_eq(y, b), B.has_nat(r, b), n))), M.left(B.has_nat(xs, y), Li.has_all(r, xs), h)),
        all_without(r, xs, b, M.right(B.has_nat(xs, y), Li.has_all(r, xs), h), not_r(Nat.is_eq(y, b), B.has_nat(r, b), n)))

def with_off_go(c: Bool, +xs: +List<Nat>, +b: Nat, +x: Nat, +e: M.Yes(Bool.not(B.has_nat(xs, x))), +ne: M.Yes(Bool.not(Nat.is_eq(b, x)))) ->
    M.Yes(Bool.not(B.has_nat(B.add_new(c, xs, b), x))):
  match c:
    case True{}:
      e
    case False{}:
      H.add_has(xs, b, x, e, ne)

def with_off(+xs: +List<Nat>, +b: Nat, +x: Nat, +e: M.Yes(Bool.not(B.has_nat(xs, x))), +ne: M.Yes(Bool.not(Nat.is_eq(b, x)))) ->
    M.Yes(Bool.not(B.has_nat(B.with(xs, b), x))):
  with_off_go(B.has_nat(xs, b), xs, b, x, e, ne)

def app_long(xs: +List<Nat>, +b: Nat, +c: Nat, +h: M.Yes(Nat.is_le(B.rlen(xs), c))) -> M.Yes(Nat.is_le(B.rlen(List.append(&2, Nat, xs, [b])), 1n+c)):
  match xs c:
    case Nil{} _:
      h
    case Con{y, r} 0n:
      Empty.absurd(M.Yes(Nat.is_le(B.rlen(List.append(&2, Nat, y <> r, [b])), 1n)), M.clash(h))
    case Con{y, +r} 1n+d:
      app_long(r, b, d, h)

def new_long(c: Bool, +xs: +List<Nat>, +b: Nat, +n: Nat, +h: M.Yes(Nat.is_le(B.rlen(xs), n))) -> M.Yes(Nat.is_le(B.rlen(B.add_new(c, xs, b)), 1n+n)):
  match c:
    case True{}:
      A.le_trans(B.rlen(xs), n, 1n+n, h, A.le_succ(n))
    case False{}:
      app_long(xs, b, n, h)

# ---- The table ----

def in_range(rs: +List<B.Row>, i: Nat) -> Bool:
  match rs i:
    case Nil{} _:
      False{}
    case Con{x, r} 0n:
      True{}
    case Con{x, r} 1n+j:
      in_range(r, j)

def range_set(rs: +List<B.Row>, a: Nat, +ys: +List<Nat>, i: Nat) -> {in_range(B.set_row(rs, a, ys), i) == in_range(rs, i) : Bool}:
  match rs a i:
    case Nil{} _ _:
      {==}
    case Con{x, r} 0n 0n:
      {==}
    case Con{x, r} 0n 1n+j:
      {==}
    case Con{x, r} 1n+b 0n:
      {==}
    case Con{x, r} 1n+b 1n+j:
      range_set(r, b, ys, j)

def set_here(rs: +List<B.Row>, a: Nat, +ys: +List<Nat>, +h: M.Yes(in_range(rs, a))) -> {B.row_at(B.set_row(rs, a, ys), a) == ys : +List<Nat>}:
  match rs a:
    case Nil{} b:
      Empty.absurd({B.row_at(B.set_row(Nil{}, b, ys), b) == ys : +List<Nat>}, M.clash(h))
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+b:
      set_here(r, b, ys, h)

def set_other(rs: +List<B.Row>, a: Nat, +ys: +List<Nat>, i: Nat, +n: M.Yes(Bool.not(Nat.is_eq(a, i)))) -> {B.row_at(B.set_row(rs, a, ys), i) == B.row_at(rs, i) : +List<Nat>}:
  match rs a i:
    case Nil{} _ _:
      {==}
    case Con{x, r} 0n 0n:
      Empty.absurd({ys == B.row_at(x <> r, 0n) : +List<Nat>}, M.clash(n))
    case Con{x, r} 0n 1n+j:
      {==}
    case Con{x, r} 1n+b 0n:
      {==}
    case Con{x, r} 1n+b 1n+j:
      set_other(r, b, ys, j, n)

def set_in(rs0: +List<B.Row>, rs: +List<B.Row>, i: Nat, +ys: +List<Nat>, +h: M.Yes(Li.rows_in(rs0, rs)), +y: M.Yes(Li.has_all(B.row_at(rs0, i), ys))) ->
    M.Yes(Li.rows_in(rs0, B.set_row(rs, i, ys))):
  match rs0 rs i:
    case Nil{} _ _:
      {==}
    case Con{x, r} Nil{} j:
      Empty.absurd(M.Yes(Li.rows_in(x <> r, B.set_row(Nil{}, j, ys))), M.clash(h))
    case Con{B.Row{+as}, +r} Con{B.Row{+bs}, +s} 0n:
      Li.both(Li.has_all(as, ys), Li.rows_in(r, s), y, M.right(Li.has_all(as, bs), Li.rows_in(r, s), h))
    case Con{B.Row{+as}, +r} Con{B.Row{+bs}, +s} 1n+j:
      Li.both(Li.has_all(as, bs), Li.rows_in(r, B.set_row(s, j, ys)), M.left(Li.has_all(as, bs), Li.rows_in(r, s), h),
        set_in(r, s, j, ys, M.right(Li.has_all(as, bs), Li.rows_in(r, s), h), y))

def link_one_in(+rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h: M.Yes(Li.rows_in(rs0, rs))) -> M.Yes(Li.rows_in(rs0, B.link_one(rs, a, b))):
  set_in(rs0, rs, a, B.with(B.row_at(rs, a), b), h, all_with(B.row_at(rs0, a), B.row_at(rs, a), b, Li.row_in(rs0, rs, a, h)))

def link_in(+rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h: M.Yes(Li.rows_in(rs0, rs))) -> M.Yes(Li.rows_in(rs0, B.link(rs, a, b))):
  link_one_in(rs0, B.link_one(rs, a, b), b, a, link_one_in(rs0, rs, a, b, h))

def unlink_one_in(+rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h: M.Yes(Li.rows_in(rs0, rs)), +n: M.Yes(Bool.not(B.has_nat(B.row_at(rs0, a), b)))) ->
    M.Yes(Li.rows_in(rs0, B.unlink_one(rs, a, b))):
  set_in(rs0, rs, a, B.without(B.row_at(rs, a), b), h, all_without(B.row_at(rs0, a), B.row_at(rs, a), b, Li.row_in(rs0, rs, a, h), n))

# ---- A building without links ----

def none(rs: +List<B.Row>, +a: Nat) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{B.Row{xs}, r}:
      Bool.and(Bool.not(B.has_nat(xs, a)), none(r, a))

def clean(+rs: +List<B.Row>, +a: Nat) -> Bool:
  Bool.and(is_empty(B.row_at(rs, a)), none(rs, a))

def none_row(rs: +List<B.Row>, +a: Nat, i: Nat, +h: M.Yes(none(rs, a))) -> M.Yes(Bool.not(B.has_nat(B.row_at(rs, i), a))):
  match rs i:
    case Nil{} _:
      {==}
    case Con{B.Row{+xs}, r} 0n:
      M.left(Bool.not(B.has_nat(xs, a)), none(r, a), h)
    case Con{B.Row{+xs}, +r} 1n+j:
      none_row(r, a, j, M.right(Bool.not(B.has_nat(xs, a)), none(r, a), h))

def none_set(rs: +List<B.Row>, +a: Nat, i: Nat, +ys: +List<Nat>, +h: M.Yes(none(rs, a)), +y: M.Yes(Bool.not(B.has_nat(ys, a)))) -> M.Yes(none(B.set_row(rs, i, ys), a)):
  match rs i:
    case Nil{} _:
      {==}
    case Con{B.Row{+xs}, +r} 0n:
      Li.both(Bool.not(B.has_nat(ys, a)), none(r, a), y, M.right(Bool.not(B.has_nat(xs, a)), none(r, a), h))
    case Con{B.Row{+xs}, +r} 1n+j:
      Li.both(Bool.not(B.has_nat(xs, a)), none(B.set_row(r, j, ys), a), M.left(Bool.not(B.has_nat(xs, a)), none(r, a), h),
        none_set(r, a, j, ys, M.right(Bool.not(B.has_nat(xs, a)), none(r, a), h), y))

def empty_off(xs: +List<Nat>, +b: Nat, h: M.Yes(is_empty(xs))) -> M.Yes(Bool.not(B.has_nat(xs, b))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Empty.absurd(M.Yes(Bool.not(B.has_nat(x <> r, b))), M.clash(h))

# A row other than its own that doesn't name it.
def clean_set(+rs: +List<B.Row>, +c: Nat, +a: Nat, +ys: +List<Nat>, +h: M.Yes(clean(rs, c)), +n: M.Yes(Bool.not(Nat.is_eq(a, c))), +y: M.Yes(Bool.not(B.has_nat(ys, c)))) ->
    M.Yes(clean(B.set_row(rs, a, ys), c)):
  Li.both(is_empty(B.row_at(B.set_row(rs, a, ys), c)), none(B.set_row(rs, a, ys), c),
    (%Equal.sym(+List<Nat>, B.row_at(B.set_row(rs, a, ys), c), B.row_at(rs, c), set_other(rs, a, ys, c, n)) : M.Yes(is_empty(_))
     M.left(is_empty(B.row_at(rs, c)), none(rs, c), h)),
    none_set(rs, c, a, ys, M.right(is_empty(B.row_at(rs, c)), none(rs, c), h), y))

def clean_none(+rs: +List<B.Row>, +c: Nat, +h: M.Yes(clean(rs, c))) -> M.Yes(none(rs, c)):
  M.right(is_empty(B.row_at(rs, c)), none(rs, c), h)

def clean_link(+rs: +List<B.Row>, +c: Nat, +a: Nat, +b: Nat, +h: M.Yes(clean(rs, c)), +na: M.Yes(Bool.not(Nat.is_eq(a, c))), +nb: M.Yes(Bool.not(Nat.is_eq(b, c)))) ->
    M.Yes(clean(B.link(rs, a, b), c)):
  +one = B.link_one(rs, a, b)
  +h1 = {clean_set(rs, c, a, B.with(B.row_at(rs, a), b), h, na, with_off(B.row_at(rs, a), b, c, none_row(rs, c, a, clean_none(rs, c, h)), nb)) : M.Yes(clean(one, c))}
  clean_set(one, c, b, B.with(B.row_at(one, b), a), h1, nb, with_off(B.row_at(one, b), a, c, none_row(one, c, b, clean_none(one, c, h1)), na))

def clean_unlink(+rs: +List<B.Row>, +c: Nat, +a: Nat, +b: Nat, +h: M.Yes(clean(rs, c)), +na: M.Yes(Bool.not(Nat.is_eq(a, c))), +nb: M.Yes(Bool.not(Nat.is_eq(b, c)))) ->
    M.Yes(clean(B.unlink(rs, a, b), c)):
  +one = B.unlink_one(rs, a, b)
  +h1 = {clean_set(rs, c, a, B.without(B.row_at(rs, a), b), h, na, H.without_new(B.row_at(rs, a), b, c, none_row(rs, c, a, clean_none(rs, c, h)))) : M.Yes(clean(one, c))}
  clean_set(one, c, b, B.without(B.row_at(one, b), a), h1, nb, H.without_new(B.row_at(one, b), a, c, none_row(one, c, b, clean_none(one, c, h1))))

# Links that a building without links gets take none of the others away.
def unlink_in(+rs0: +List<B.Row>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +c: M.Yes(clean(rs0, a)), +h: M.Yes(Li.rows_in(rs0, rs))) -> M.Yes(Li.rows_in(rs0, B.unlink(rs, a, b))):
  unlink_one_in(rs0, B.unlink_one(rs, a, b), b, a, unlink_one_in(rs0, rs, a, b, h, empty_off(B.row_at(rs0, a), b, M.left(is_empty(B.row_at(rs0, a)), none(rs0, a), c))),
    none_row(rs0, a, b, clean_none(rs0, a, c)))
