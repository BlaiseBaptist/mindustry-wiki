import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# A checker for certificates: that some step keeps a list of conditions, each of them
# "one of these inequalities holds". A script finds the certificate, the check is a
# computation, and keeps says once and for all that a passed check is a proof.
# Nothing here is about presses. Written by explore/graphite/proof/pre.py from sift.src.


def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# One of the inequalities holds.
def any(cl: +List<T.Claim>, +xs: +List<Nat>) -> Bool:
  match cl:
    case Nil{}:
      False{}
    case Con{T.Claim{a, b}, t}:
      Nat.is_le(T.value(a, xs), T.value(b, xs)) || any(t, xs)

# Every condition holds.
def Each(hs: +List<+List<T.Claim>>, +xs: +List<Nat>) -> Data:
  match hs:
    case Nil{}:
      Unit
    case Con{h, t}:
      M.Both(Yes(any(h, xs)), Each(t, xs))

# ---- Putting expressions in for the atoms ----

def pick(es: +List<T.Expr>, i: Nat) -> T.Expr:
  match es i:
    case Nil{} j:
      T.K{0n}
    case Con{e, t} 0n:
      e
    case Con{e, t} 1n+j:
      pick(t, j)

def put(e: T.Expr, +es: +List<T.Expr>) -> T.Expr:
  match e:
    case T.K{n}:
      T.K{n}
    case T.V{i}:
      pick(es, i)
    case T.Plus{a, b}:
      T.Plus{put(a, es), put(b, es)}
    case T.Times{k, a}:
      T.Times{k, put(a, es)}

def vals(es: +List<T.Expr>, +xs: +List<Nat>) -> +List<Nat>:
  match es:
    case Nil{}:
      Nil{}
    case Con{e, t}:
      T.value(e, xs) <> vals(t, xs)

def pick_val(es: +List<T.Expr>, i: Nat, +xs: +List<Nat>) -> {T.value(pick(es, i), xs) == T.atom(vals(es, xs), i) : Nat}:
  match es i:
    case Nil{} j:
      {==}
    case Con{e, t} 0n:
      {==}
    case Con{e, t} 1n+j:
      pick_val(t, j, xs)

def put_val(e: T.Expr, +es: +List<T.Expr>, +xs: +List<Nat>) -> {T.value(put(e, es), xs) == T.value(e, vals(es, xs)) : Nat}:
  match e:
    case T.K{n}:
      {==}
    case T.V{i}:
      pick_val(es, i, xs)
    case T.Plus{+a, +b}:
      %put_val(a, es, xs) : {Nat.add(T.value(put(a, es), xs), T.value(put(b, es), xs)) == Nat.add(_, T.value(b, vals(es, xs))) : Nat}
      %put_val(b, es, xs) : {Nat.add(T.value(put(a, es), xs), T.value(put(b, es), xs)) == Nat.add(T.value(put(a, es), xs), _) : Nat}
      {==}
    case T.Times{+k, +a}:
      %put_val(a, es, xs) : {Nat.mul(k, T.value(put(a, es), xs)) == Nat.mul(k, _) : Nat}
      {==}

# ---- Facts as two rows of numbers, the constant first ----

type Row is Data:
  Row{less: +List<Nat>, more: +List<Nat>}

def Fact(r: Row, +ys: +List<Nat>) -> Data:
  match r:
    case Row{l, m}:
      T.Le(T.dot(l, ys), T.dot(m, ys))

def All(fs: +List<Row>, +ys: +List<Nat>) -> Data:
  match fs:
    case Nil{}:
      Unit
    case Con{f, t}:
      M.Both(Fact(f, ys), All(t, ys))

def row(c: T.Claim, +es: +List<T.Expr>) -> Row:
  match c:
    case T.Claim{a, b}:
      Row{T.coefs(put(a, es)), T.coefs(put(b, es))}

def one_up(v: +List<Nat>) -> +List<Nat>:
  match v:
    case Nil{}:
      [1n]
    case Con{x, t}:
      (1n+x) <> t

# That it doesn't hold.
def denied(r: Row) -> Row:
  match r:
    case Row{l, m}:
      Row{one_up(m), l}

# fs with weights: the sum of the left sides, then of the right sides.
def lefts(ws: +List<Nat>, fs: +List<Row>) -> +List<Nat>:
  match ws fs:
    case Con{0n, s} Con{f, t}:
      lefts(s, t)
    case Con{1n+w, s} Con{Row{l, m}, t}:
      T.join(T.grow(1n+w, l), lefts(s, t))
    case _ _:
      Nil{}

def rights(ws: +List<Nat>, fs: +List<Row>) -> +List<Nat>:
  match ws fs:
    case Con{0n, s} Con{f, t}:
      rights(s, t)
    case Con{1n+w, s} Con{Row{l, m}, t}:
      T.join(T.grow(1n+w, m), rights(s, t))
    case _ _:
      Nil{}

# ---- The certificate ----

# Sum: with these weights the facts can't all hold. Open: condition i, then one Next for
# each of its inequalities, then Last. Cut: either it holds or it doesn't.
type Cert is Data:
  Sum{weights: +List<Nat>}
  Open{i: Nat, rest: Cert}
  Cut{fact: Row, yes: Cert, no: Cert}
  Next{this: Cert, rest: Cert}
  Last{}

def nth(hs: +List<+List<T.Claim>>, i: Nat) -> +List<T.Claim>:
  match hs i:
    case Nil{} j:
      [T.Claim{T.K{0n}, T.K{0n}}]
    case Con{h, t} 0n:
      h
    case Con{h, t} 1n+j:
      nth(t, j)

# No values for which all of hs, all of fs and one of cl hold.
def none(c: Cert, +hs: +List<+List<T.Claim>>, +es: +List<T.Expr>, +fs: +List<Row>, cl: +List<T.Claim>) -> Bool:
  match c cl:
    case Sum{+ws} cl:
      T.under(one_up(rights(ws, fs)), lefts(ws, fs))
    case Open{i, rest} cl:
      none(rest, hs, es, fs, nth(hs, i))
    case Cut{+f, yes, no} cl:
      none(yes, hs, es, f <> fs, [T.Claim{T.K{0n}, T.K{0n}}]) && none(no, hs, es, denied(f) <> fs, [T.Claim{T.K{0n}, T.K{0n}}])
    case Next{this, rest} Con{h, t}:
      none(this, hs, es, row(h, es) <> fs, [T.Claim{T.K{0n}, T.K{0n}}]) && none(rest, hs, es, fs, t)
    case Next{this, rest} Nil{}:
      True{}
    case Last{} Nil{}:
      True{}
    case Last{} Con{h, t}:
      False{}

# ---- Why a passed check is a proof ----

def not_up(n: Nat, h: T.Le(1n+n, n)) -> Empty:
  match n:
    case 0n:
      M.clash(h)
    case 1n+k:
      not_up(k, h)

def up_of_not(a: Nat, b: Nat, no: {Nat.is_le(a, b) == False{} : Bool}) -> T.Le(1n+b, a):
  match a b:
    case 0n 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(no))
    case 0n 1n++j:
      Empty.absurd(T.Le(2n+j, 0n), A.true_false(no))
    case 1n+k 0n:
      A.zero_le(k)
    case 1n+k 1n+j:
      up_of_not(k, j, no)

def any_nth(hs: +List<+List<T.Claim>>, i: Nat, +ys: +List<Nat>, h: Each(hs, ys)) -> Yes(any(nth(hs, i), ys)):
  match hs i:
    case Nil{} j:
      {==}
    case Con{+c, +t} 0n:
      (a, b) = h
      a
    case Con{+c, +t} 1n+j:
      (a, b) = h
      any_nth(t, j, ys, b)

def dot_up(v: +List<Nat>, +xs: +List<Nat>) -> {T.dot(one_up(v), 1n <> xs) == 1n+T.dot(v, 1n <> xs) : Nat}:
  match v:
    case Nil{}:
      {==}
    case Con{x, t}:
      {==}

def dot_row(+e: T.Expr, +es: +List<T.Expr>, +xs: +List<Nat>) -> {T.dot(T.coefs(put(e, es)), 1n <> xs) == T.value(e, vals(es, xs)) : Nat}:
  Equal.trans(Nat, T.dot(T.coefs(put(e, es)), 1n <> xs), T.value(put(e, es), xs), T.value(e, vals(es, xs)), T.value_dot(put(e, es), xs), put_val(e, es, xs))

def row_fact(+a: T.Expr, +b: T.Expr, +es: +List<T.Expr>, +xs: +List<Nat>, h: T.Le(T.value(a, vals(es, xs)), T.value(b, vals(es, xs)))) -> Fact(row(T.Claim{a, b}, es), 1n <> xs):
  %Equal.sym(Nat, T.dot(T.coefs(put(a, es)), 1n <> xs), T.value(a, vals(es, xs)), dot_row(a, es, xs)) : T.Le(_, T.dot(T.coefs(put(b, es)), 1n <> xs))
  %Equal.sym(Nat, T.dot(T.coefs(put(b, es)), 1n <> xs), T.value(b, vals(es, xs)), dot_row(b, es, xs)) : T.Le(T.value(a, vals(es, xs)), _)
  h

def summed(ws: +List<Nat>, fs: +List<Row>, +ys: +List<Nat>, h: All(fs, ys)) -> T.Le(T.dot(lefts(ws, fs), ys), T.dot(rights(ws, fs), ys)):
  match ws fs:
    case Nil{} +fs:
      {==}
    case Con{0n, +s} Nil{}:
      {==}
    case Con{1n++w, +s} Nil{}:
      {==}
    case Con{0n, +s} Con{+f, +t}:
      (a, b) = h
      summed(s, t, ys, b)
    case Con{1n++w, +s} Con{Row{+l, +m}, +t}:
      (a, b) = h
      %Equal.sym(Nat, T.dot(T.join(T.grow(1n+w, l), lefts(s, t)), ys), Nat.add(T.dot(T.grow(1n+w, l), ys), T.dot(lefts(s, t), ys)), T.dot_join(T.grow(1n+w, l), lefts(s, t), ys)) : T.Le(_, T.dot(T.join(T.grow(1n+w, m), rights(s, t)), ys))
      %Equal.sym(Nat, T.dot(T.join(T.grow(1n+w, m), rights(s, t)), ys), Nat.add(T.dot(T.grow(1n+w, m), ys), T.dot(rights(s, t), ys)), T.dot_join(T.grow(1n+w, m), rights(s, t), ys)) : T.Le(Nat.add(T.dot(T.grow(1n+w, l), ys), T.dot(lefts(s, t), ys)), _)
      %Equal.sym(Nat, T.dot(T.grow(1n+w, l), ys), Nat.mul(1n+w, T.dot(l, ys)), T.dot_grow(l, 1n+w, ys)) : T.Le(Nat.add(_, T.dot(lefts(s, t), ys)), Nat.add(T.dot(T.grow(1n+w, m), ys), T.dot(rights(s, t), ys)))
      %Equal.sym(Nat, T.dot(T.grow(1n+w, m), ys), Nat.mul(1n+w, T.dot(m, ys)), T.dot_grow(m, 1n+w, ys)) : T.Le(Nat.add(Nat.mul(1n+w, T.dot(l, ys)), T.dot(lefts(s, t), ys)), Nat.add(_, T.dot(rights(s, t), ys)))
      A.add_le_add(Nat.mul(1n+w, T.dot(l, ys)), Nat.mul(1n+w, T.dot(m, ys)), T.dot(lefts(s, t), ys), T.dot(rights(s, t), ys), A.mul_le_mul_l(1n+w, T.dot(l, ys), T.dot(m, ys), a), summed(s, t, ys, b))

def never(+l: +List<Nat>, +r: +List<Nat>, +xs: +List<Nat>, +ok: Yes(T.under(one_up(r), l)), +h: T.Le(T.dot(l, 1n <> xs), T.dot(r, 1n <> xs))) -> Empty:
  not_up(T.dot(r, 1n <> xs), A.le_trans(1n+T.dot(r, 1n <> xs), T.dot(l, 1n <> xs), T.dot(r, 1n <> xs),
    (%dot_up(r, xs) : T.Le(_, T.dot(l, 1n <> xs))
      T.dot_under(one_up(r), l, 1n <> xs, ok)), h))

def denied_fact(+l: +List<Nat>, +m: +List<Nat>, +xs: +List<Nat>, +no: {Nat.is_le(T.dot(l, 1n <> xs), T.dot(m, 1n <> xs)) == False{} : Bool}) -> Fact(denied(Row{l, m}), 1n <> xs):
  %Equal.sym(Nat, T.dot(one_up(m), 1n <> xs), 1n+T.dot(m, 1n <> xs), dot_up(m, xs)) : T.Le(_, T.dot(l, 1n <> xs))
  up_of_not(T.dot(l, 1n <> xs), T.dot(m, 1n <> xs), no)


def cut_two(x: Bool, +yes: Cert, +no: Cert, +hs: +List<+List<T.Claim>>, +es: +List<T.Expr>, +fs: +List<Row>, +l: +List<Nat>, +m: +List<Nat>, +xs: +List<Nat>, +all: All(fs, 1n <> xs), +ex: {Nat.is_le(T.dot(l, 1n <> xs), T.dot(m, 1n <> xs)) == x : Bool},
  +oky: Yes(none(yes, hs, es, Row{l, m} <> fs, [T.Claim{T.K{0n}, T.K{0n}}])), +okn: Yes(none(no, hs, es, denied(Row{l, m}) <> fs, [T.Claim{T.K{0n}, T.K{0n}}])),
  onyes: @+gs:+List<Row> -> @+all2:All(gs, 1n <> xs) -> @+ok2:Yes(none(yes, hs, es, gs, [T.Claim{T.K{0n}, T.K{0n}}])) -> Empty,
  onno: @+gs:+List<Row> -> @+all2:All(gs, 1n <> xs) -> @+ok2:Yes(none(no, hs, es, gs, [T.Claim{T.K{0n}, T.K{0n}}])) -> Empty) -> Empty:
  match x:
    case True{}:
      onyes(Row{l, m} <> fs, (ex, all), oky)
    case False{}:
      onno(denied(Row{l, m}) <> fs, (denied_fact(l, m, xs, ex), all), okn)

def next_two(x: Bool, +this: Cert, +rest: Cert, +hs: +List<+List<T.Claim>>, +es: +List<T.Expr>, +fs: +List<Row>, +a: T.Expr, +b: T.Expr, +t: +List<T.Claim>, +xs: +List<Nat>, +all: All(fs, 1n <> xs), +ex: {Nat.is_le(T.value(a, vals(es, xs)), T.value(b, vals(es, xs))) == x : Bool},
  +here: Yes(x || any(t, vals(es, xs))), +okt: Yes(none(this, hs, es, row(T.Claim{a, b}, es) <> fs, [T.Claim{T.K{0n}, T.K{0n}}])),
  onthis: @+gs:+List<Row> -> @+all2:All(gs, 1n <> xs) -> @+ok2:Yes(none(this, hs, es, gs, [T.Claim{T.K{0n}, T.K{0n}}])) -> Empty,
  onrest: @+here2:Yes(any(t, vals(es, xs))) -> Empty) -> Empty:
  match x:
    case True{}:
      onthis(row(T.Claim{a, b}, es) <> fs, (row_fact(a, b, es, xs, ex), all), okt)
    case False{}:
      onrest(here)

def sound(c: Cert, +hs: +List<+List<T.Claim>>, +es: +List<T.Expr>, +fs: +List<Row>, cl: +List<T.Claim>, +xs: +List<Nat>, +ok: Yes(none(c, hs, es, fs, cl)), +each: Each(hs, vals(es, xs)), +all: All(fs, 1n <> xs), +here: Yes(any(cl, vals(es, xs)))) -> Empty:
  match c cl:
    case Sum{+ws} cl:
      never(lefts(ws, fs), rights(ws, fs), xs, ok, summed(ws, fs, 1n <> xs, all))
    case Open{+i, +rest} cl:
      sound(rest, hs, es, fs, nth(hs, i), xs, ok, each, all, any_nth(hs, i, vals(es, xs), each))
    case Cut{Row{+l, +m}, +yes, +no} cl:
      cut_two(Nat.is_le(T.dot(l, 1n <> xs), T.dot(m, 1n <> xs)), yes, no, hs, es, fs, l, m, xs, all, {==},
        M.left(none(yes, hs, es, Row{l, m} <> fs, [T.Claim{T.K{0n}, T.K{0n}}]), none(no, hs, es, denied(Row{l, m}) <> fs, [T.Claim{T.K{0n}, T.K{0n}}]), ok),
        M.right(none(yes, hs, es, Row{l, m} <> fs, [T.Claim{T.K{0n}, T.K{0n}}]), none(no, hs, es, denied(Row{l, m}) <> fs, [T.Claim{T.K{0n}, T.K{0n}}]), ok),
        +gs => +a2 => +o2 => sound(yes, hs, es, gs, [T.Claim{T.K{0n}, T.K{0n}}], xs, o2, each, a2, {==}), +gs => +a2 => +o2 => sound(no, hs, es, gs, [T.Claim{T.K{0n}, T.K{0n}}], xs, o2, each, a2, {==}))
    case Next{+this, +rest} Con{T.Claim{+a, +b}, +t}:
      next_two(Nat.is_le(T.value(a, vals(es, xs)), T.value(b, vals(es, xs))), this, rest, hs, es, fs, a, b, t, xs, all, {==}, here,
        M.left(none(this, hs, es, row(T.Claim{a, b}, es) <> fs, [T.Claim{T.K{0n}, T.K{0n}}]), none(rest, hs, es, fs, t), ok),
        +gs => +a2 => +o2 => sound(this, hs, es, gs, [T.Claim{T.K{0n}, T.K{0n}}], xs, o2, each, a2, {==}),
        +h2 => sound(rest, hs, es, fs, t, xs, M.right(none(this, hs, es, row(T.Claim{a, b}, es) <> fs, [T.Claim{T.K{0n}, T.K{0n}}]), none(rest, hs, es, fs, t), ok), each, all, h2))
    case Next{this, rest} Nil{}:
      M.clash(here)
    case Last{} Nil{}:
      M.clash(here)
    case Last{} Con{h, t}:
      M.clash(ok)

# ---- A step: es are the values before it, es2 after it ----

def denies(cl: +List<T.Claim>, +es2: +List<T.Expr>) -> +List<Row>:
  match cl:
    case Nil{}:
      Nil{}
    case Con{c, t}:
      denied(row(c, es2)) <> denies(t, es2)

def deny_first(x: Bool, +a: T.Expr, +b: T.Expr, +t: +List<T.Claim>, +es2: +List<T.Expr>, +xs: +List<Nat>, +ex: {Nat.is_le(T.value(a, vals(es2, xs)), T.value(b, vals(es2, xs))) == x : Bool},
  +no: {x || any(t, vals(es2, xs)) == False{} : Bool}, more: @+n2:{any(t, vals(es2, xs)) == False{} : Bool} -> All(denies(t, es2), 1n <> xs)) -> All(denies(T.Claim{a, b} <> t, es2), 1n <> xs):
  match x:
    case True{}:
      Empty.absurd(All(denies(T.Claim{a, b} <> t, es2), 1n <> xs), A.true_false(no))
    case False{}:
      (denied_fact(T.coefs(put(a, es2)), T.coefs(put(b, es2)), xs,
        (%Equal.sym(Nat, T.dot(T.coefs(put(a, es2)), 1n <> xs), T.value(a, vals(es2, xs)), dot_row(a, es2, xs)) : {Nat.is_le(_, T.dot(T.coefs(put(b, es2)), 1n <> xs)) == False{} : Bool}
          (%Equal.sym(Nat, T.dot(T.coefs(put(b, es2)), 1n <> xs), T.value(b, vals(es2, xs)), dot_row(b, es2, xs)) : {Nat.is_le(T.value(a, vals(es2, xs)), _) == False{} : Bool}
            ex))), more(no))

def denies_hold(cl: +List<T.Claim>, +es2: +List<T.Expr>, +xs: +List<Nat>, +no: {any(cl, vals(es2, xs)) == False{} : Bool}) -> All(denies(cl, es2), 1n <> xs):
  match cl:
    case Nil{}:
      Unit{}
    case Con{T.Claim{+a, +b}, +t}:
      deny_first(Nat.is_le(T.value(a, vals(es2, xs)), T.value(b, vals(es2, xs))), a, b, t, es2, xs, {==}, no, +n2 => denies_hold(t, es2, xs, n2))

def by_no(x: Bool, no: @+e:{x == False{} : Bool} -> Empty) -> Yes(x):
  match x:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), no({==}))

def one_kept(+g: +List<T.Claim>, +c: Cert, +hs: +List<+List<T.Claim>>, +es: +List<T.Expr>, +es2: +List<T.Expr>, +xs: +List<Nat>, +ok: Yes(none(c, hs, es, denies(g, es2), [T.Claim{T.K{0n}, T.K{0n}}])), +each: Each(hs, vals(es, xs))) -> Yes(any(g, vals(es2, xs))):
  by_no(any(g, vals(es2, xs)), +e => sound(c, hs, es, denies(g, es2), [T.Claim{T.K{0n}, T.K{0n}}], xs, ok, each, denies_hold(g, es2, xs, e), {==}))

def passes(gs: +List<+List<T.Claim>>, cs: +List<Cert>, +hs: +List<+List<T.Claim>>, +es: +List<T.Expr>, +es2: +List<T.Expr>) -> Bool:
  match gs cs:
    case Nil{} cs:
      True{}
    case Con{+g, t} Nil{}:
      False{}
    case Con{+g, t} Con{c, u}:
      none(c, hs, es, denies(g, es2), [T.Claim{T.K{0n}, T.K{0n}}]) && passes(t, u, hs, es, es2)

# WHAT A PASSED CHECK MEANS: whatever the numbers xs, if hs hold before, gs hold after.
def keeps(gs: +List<+List<T.Claim>>, cs: +List<Cert>, +hs: +List<+List<T.Claim>>, +es: +List<T.Expr>, +es2: +List<T.Expr>, +xs: +List<Nat>, +ok: Yes(passes(gs, cs, hs, es, es2)), +each: Each(hs, vals(es, xs))) -> Each(gs, vals(es2, xs)):
  match gs cs:
    case Nil{} cs:
      Unit{}
    case Con{+g, +t} Nil{}:
      Empty.absurd(Each(g <> t, vals(es2, xs)), M.clash(ok))
    case Con{+g, +t} Con{+c, +u}:
      (one_kept(g, c, hs, es, es2, xs, M.left(none(c, hs, es, denies(g, es2), [T.Claim{T.K{0n}, T.K{0n}}]), passes(t, u, hs, es, es2), ok), each),
        keeps(t, u, hs, es, es2, xs, M.right(none(c, hs, es, denies(g, es2), [T.Claim{T.K{0n}, T.K{0n}}]), passes(t, u, hs, es, es2), ok), each))
