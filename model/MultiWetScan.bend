import Base
import ./Arith.bend as A
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T

# FloorTouch for a print that drinks: every such print has a pipe, for its source
# has to come in at one (GenLiquids.source_in), and a pipe carries no items. So the
# scan takes two tiles away from those that may carry, one of a power node and one
# of a pipe. The machines need power here.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What the scan asks ----

# c is free, and it isn't the pipe's tile p.
def free(+gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +s: Nat, +c: T.Cell) -> Bool:
  Bool.and(T.free(gs, Some{v}, s, c), Bool.not(T.same(p, c)))

def frees(cs: +List<T.Cell>, +gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +s: Nat) -> +List<T.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      T.keep(free(gs, v, p, s, c), c, frees(r, gs, v, p, s))

def good(+j: T.Job, +gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +w: Nat, +h: Nat) -> Bool:
  T.good.go(frees(T.cells(w, h), gs, v, p, T.side(j)), j, gs, w, h)

def no_pipe(ps: +List<T.Cell>, +j: T.Job, +gs: +List<T.Cell>, +v: T.Cell, +w: Nat, +h: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      Bool.and(Bool.or(Bool.or(T.same(v, p), T.under(gs, T.side(j), p)), Bool.not(good(j, gs, v, p, w, h))), no_pipe(r, j, gs, v, w, h))

def no_node(vs: +List<T.Cell>, +j: T.Job, +gs: +List<T.Cell>, +w: Nat, +h: Nat) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      Bool.and(Bool.or(T.under(gs, T.side(j), v), no_pipe(T.cells(w, h), j, gs, v, w, h)), no_node(r, j, gs, w, h))

def bad(+j: T.Job, +gs: +List<T.Cell>, +w: Nat, +h: Nat) -> Bool:
  no_node(T.cells(w, h), j, gs, w, h)

def leaf(+k: Nat, +j: T.Job, +w: Nat, +h: Nat, +gs: +List<T.Cell>) -> Bool:
  Bool.or(Bool.not(Nat.is_le(k, T.len(gs))), bad(j, gs, w, h))

def scan(cs: +List<T.Cell>, +k: Nat, +j: T.Job, +w: Nat, +h: Nat, +gs: +List<T.Cell>) -> Bool:
  match cs:
    case Nil{}:
      leaf(k, j, w, h, gs)
    case Con{+c, +r}:
      Bool.and(scan(r, k, j, w, h, gs), Bool.or(T.hits(gs, T.side(j), c), scan(r, k, j, w, h, c <> gs)))

def shut(+j: T.Job, +k: Nat, +a: Nat, +w: Nat, +h: Nat) -> Bool:
  Bool.or(Nat.is_le(a, Nat.mul(w, h)), Bool.or(Bool.not(T.room(j, k, w, h)), scan(T.spots(j, w, h), k, j, w, h, Nil{})))

def shut_row(h: Nat, +w: Nat, +j: T.Job, +k: Nat, +a: Nat) -> Bool:
  match h:
    case 0n:
      shut(j, k, a, w, 0n)
    case 1n++p:
      Bool.and(shut(j, k, a, w, 1n+p), shut_row(p, w, j, k, a))

def shut_all(w: Nat, +top: Nat, +j: T.Job, +k: Nat, +a: Nat) -> Bool:
  match w:
    case 0n:
      shut_row(top, 0n, j, k, a)
    case 1n++p:
      Bool.and(shut_row(top, 1n+p, j, k, a), shut_all(p, top, j, k, a))

# In no box of less than a tiles do k machines stand as the job asks, with a tile
# for a node and one for a pipe besides.
def Clean(+j: T.Job, +k: Nat, +a: Nat) -> Data:
  Yes(shut_all(a, a, j, k, a))

# ---- The machines of a print are one of those gone through ----

def met_go(b: Bool, +r: +List<T.Cell>, +k: Nat, +j: T.Job, +w: Nat, +h: Nat, +c: T.Cell, +acc: +List<T.Cell>, +gs: +List<T.Cell>, +a: Yes(R.apart(T.squares(gs, T.side(j)))), +i: Yes(T.all_in(acc, gs)), e: {T.has(gs, c) == b : Bool},
    +y: Yes(Bool.and(scan(r, k, j, w, h, acc), Bool.or(T.hits(acc, T.side(j), c), scan(r, k, j, w, h, c <> acc))))) -> Yes(scan(r, k, j, w, h, T.keep(b, c, acc))):
  match b:
    case True{}:
      T.either(T.hits(acc, T.side(j), c), scan(r, k, j, w, h, c <> acc), Yes(scan(r, k, j, w, h, c <> acc)),
        R.and_r(scan(r, k, j, w, h, acc), Bool.or(T.hits(acc, T.side(j), c), scan(r, k, j, w, h, c <> acc)), y),
        z => Empty.absurd(Yes(scan(r, k, j, w, h, c <> acc)), T.no_hits(acc, gs, T.side(j), c, a, i, e, z)),
        z => z)
    case False{}:
      R.and_l(scan(r, k, j, w, h, acc), Bool.or(T.hits(acc, T.side(j), c), scan(r, k, j, w, h, c <> acc)), y)

def met(cs: +List<T.Cell>, +k: Nat, +j: T.Job, +w: Nat, +h: Nat, +acc: +List<T.Cell>, +gs: +List<T.Cell>, +a: Yes(R.apart(T.squares(gs, T.side(j)))), +i: Yes(T.all_in(acc, gs)), +y: Yes(scan(cs, k, j, w, h, acc))) ->
    Yes(leaf(k, j, w, h, T.gather(cs, gs, acc))):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      met(r, k, j, w, h, T.keep(T.has(gs, c), c, acc), gs, a, T.keep_in(T.has(gs, c), c, acc, gs, {==}, i), met_go(T.has(gs, c), r, k, j, w, h, c, acc, gs, a, i, {==}, y))

# ---- The tiles that carry are free in the drawing ----

# All that a print shows: its machines, nodes and carrying blocks lie apart, the
# drawing's node v is on a node, and none of them is over the pipe's tile p.
def carries_free(+ps: +List<T.Cell>, +gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +s: Nat, +ns: +List<R.Sq>, +os: +List<R.Sq>, +c: T.Cell, +a: Yes(R.apart(R.join(T.squares(gs, s), R.join(ns, os)))),
    +i: Yes(T.all_in(ps, gs)), +o: Yes(T.held(ns, v)), +n: Yes(Bool.not(T.held(R.join(T.squares(gs, s), R.join(ns, os)), p))), +y: Yes(T.held(os, c))) -> Yes(free(ps, v, p, s, c)):
  R.and_i(T.free(ps, Some{v}, s, c), Bool.not(T.same(p, c)),
    T.carries_free(ps, gs, Some{v}, s, ns, os, c, a, i, o, y),
    T.not_i(T.same(p, c), z => R.not_both(T.held(R.join(T.squares(gs, s), R.join(ns, os)), p),
      T.held_r(T.squares(gs, s), R.join(ns, os), p, T.held_r(ns, os, p, (%Equal.sym(T.Cell, p, c, T.same_eq(p, c, z)) : Yes(T.held(os, _)); y))), n)))

def carried_in(cs: +List<T.Cell>, +ps: +List<T.Cell>, +gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +s: Nat, +ns: +List<R.Sq>, +os: +List<R.Sq>, +a: Yes(R.apart(R.join(T.squares(gs, s), R.join(ns, os)))),
    +i: Yes(T.all_in(ps, gs)), +o: Yes(T.held(ns, v)), +n: Yes(Bool.not(T.held(R.join(T.squares(gs, s), R.join(ns, os)), p)))) -> Yes(T.all_in(T.carried(cs, os), frees(cs, ps, v, p, s))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      T.keep_all(T.held(os, c), free(ps, v, p, s, c), c, T.carried(r, os), frees(r, ps, v, p, s), +y => carries_free(ps, gs, v, p, s, ns, os, c, a, i, o, n, y), carried_in(r, ps, gs, v, p, s, ns, os, a, i, o, n))

def carried_rim(cs: +List<T.Cell>, +ps: +List<T.Cell>, +gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +s: Nat, +ns: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +a: Yes(R.apart(R.join(T.squares(gs, s), R.join(ns, os)))),
    +i: Yes(T.all_in(ps, gs)), +o: Yes(T.held(ns, v)), +n: Yes(Bool.not(T.held(R.join(T.squares(gs, s), R.join(ns, os)), p)))) -> Yes(Nat.is_le(T.rim(T.carried(cs, os), w, h), T.rim(frees(cs, ps, v, p, s), w, h))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      T.keep_rim(T.held(os, c), free(ps, v, p, s, c), c, T.carried(r, os), frees(r, ps, v, p, s), w, h, +y => carries_free(ps, gs, v, p, s, ns, os, c, a, i, o, n, y), carried_rim(r, ps, gs, v, p, s, ns, os, w, h, a, i, o, n))

def print_good(+j: T.Job, +ps: +List<T.Cell>, +gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +ns: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +a: Yes(R.apart(R.join(T.squares(gs, T.side(j)), R.join(ns, os)))),
    +i: Yes(T.all_in(ps, gs)), +o: Yes(T.held(ns, v)), +n: Yes(Bool.not(T.held(R.join(T.squares(gs, T.side(j)), R.join(ns, os)), p))), y: T.Carries(j, gs, os, w, h)) -> Yes(good(j, ps, v, p, w, h)):
  T.good_up(j, T.carried(T.cells(w, h), os), frees(T.cells(w, h), ps, v, p, T.side(j)), ps, gs, w, h, i,
    carried_in(T.cells(w, h), ps, gs, v, p, T.side(j), ns, os, a, i, o, n), carried_rim(T.cells(w, h), ps, gs, v, p, T.side(j), ns, os, w, h, a, i, o, n), y)

# ---- The box is one of those gone through ----

def Gone(+j: T.Job, +ps: +List<T.Cell>, +v: T.Cell, +w: Nat, +h: Nat, +p: T.Cell) -> Bool:
  Bool.or(Bool.or(T.same(v, p), T.under(ps, T.side(j), p)), Bool.not(good(j, ps, v, p, w, h)))

def no_pipe_at(cs: +List<T.Cell>, +j: T.Job, +ps: +List<T.Cell>, +v: T.Cell, +w: Nat, +h: Nat, +p: T.Cell, m: Yes(T.has(cs, p)), +y: Yes(no_pipe(cs, j, ps, v, w, h))) -> Yes(Gone(j, ps, v, w, h, p)):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(Gone(j, ps, v, w, h, p)), A.false_true(m))
    case Con{+b, +r}:
      T.either(T.same(b, p), T.has(r, p), Yes(Gone(j, ps, v, w, h, p)), m,
        +z => (%T.same_eq(b, p, z) : Yes(Gone(j, ps, v, w, h, _)); R.and_l(Gone(j, ps, v, w, h, b), no_pipe(r, j, ps, v, w, h), y)),
        z => no_pipe_at(r, j, ps, v, w, h, p, z, R.and_r(Gone(j, ps, v, w, h, b), no_pipe(r, j, ps, v, w, h), y)))

def no_node_at(cs: +List<T.Cell>, +j: T.Job, +ps: +List<T.Cell>, +w: Nat, +h: Nat, +v: T.Cell, m: Yes(T.has(cs, v)), +y: Yes(no_node(cs, j, ps, w, h))) -> Yes(Bool.or(T.under(ps, T.side(j), v), no_pipe(T.cells(w, h), j, ps, v, w, h))):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(Bool.or(T.under(ps, T.side(j), v), no_pipe(T.cells(w, h), j, ps, v, w, h))), A.false_true(m))
    case Con{+b, +r}:
      T.either(T.same(b, v), T.has(r, v), Yes(Bool.or(T.under(ps, T.side(j), v), no_pipe(T.cells(w, h), j, ps, v, w, h))), m,
        +z => (%T.same_eq(b, v, z) : Yes(Bool.or(T.under(ps, T.side(j), _), no_pipe(T.cells(w, h), j, ps, _, w, h)));
          R.and_l(Bool.or(T.under(ps, T.side(j), b), no_pipe(T.cells(w, h), j, ps, b, w, h)), no_node(r, j, ps, w, h), y)),
        z => no_node_at(r, j, ps, w, h, v, z, R.and_r(Bool.or(T.under(ps, T.side(j), b), no_pipe(T.cells(w, h), j, ps, b, w, h)), no_node(r, j, ps, w, h), y)))

def not_bad(+j: T.Job, +ps: +List<T.Cell>, +gs: +List<T.Cell>, +v: T.Cell, +p: T.Cell, +ns: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +a: Yes(R.apart(R.join(T.squares(gs, T.side(j)), R.join(ns, os)))),
    +i: Yes(T.all_in(ps, gs)), +o: Yes(T.held(ns, v)), +n: Yes(Bool.not(T.held(R.join(T.squares(gs, T.side(j)), R.join(ns, os)), p))), +hv: Yes(T.has(T.cells(w, h), v)), +hp: Yes(T.has(T.cells(w, h), p)),
    +y: T.Carries(j, gs, os, w, h), b: Yes(bad(j, ps, w, h))) -> Empty:
  +ms = {T.squares(gs, T.side(j)) : +List<R.Sq>}
  T.either(T.under(ps, T.side(j), v), no_pipe(T.cells(w, h), j, ps, v, w, h), Empty, no_node_at(T.cells(w, h), j, ps, w, h, v, hv, b),
    z => T.clash(ms, R.join(ns, os), v, a, T.under_times(gs, T.side(j), v, T.under_up(ps, gs, T.side(j), v, i, z)), T.held_l(ns, os, v, o)),
    z => T.either(Bool.or(T.same(v, p), T.under(ps, T.side(j), p)), Bool.not(good(j, ps, v, p, w, h)), Empty, no_pipe_at(T.cells(w, h), j, ps, v, w, h, p, hp, z),
      x => T.either(T.same(v, p), T.under(ps, T.side(j), p), Empty, x,
        +e => R.not_both(T.held(R.join(ms, R.join(ns, os)), p), T.held_r(ms, R.join(ns, os), p, T.held_l(ns, os, p, (%T.same_eq(v, p, e) : Yes(T.held(ns, _)); o))), n),
        e => R.not_both(T.held(R.join(ms, R.join(ns, os)), p), T.held_l(ms, R.join(ns, os), p, T.under_times(gs, T.side(j), p, T.under_up(ps, gs, T.side(j), p, i, e))), n)),
      x => R.not_both(good(j, ps, v, p, w, h), print_good(j, ps, gs, v, p, ns, os, w, h, a, i, o, n, y), x)))

def row_at(t: Nat, +h: Nat, +w: Nat, +j: T.Job, +k: Nat, +a: Nat, +l: Yes(Nat.is_le(h, t)), +c: Yes(shut_row(t, w, j, k, a)), o: {h == t : Nat} | ({h == t : Nat} -> Empty)) -> Yes(shut(j, k, a, w, h)):
  match t o:
    case 0n o:
      %Equal.sym(Nat, h, 0n, A.le_zero(h, l)) : Yes(shut(j, k, a, w, _))
      c
    case 1n++p Inl{x}:
      %Equal.sym(Nat, h, 1n+p, x) : Yes(shut(j, k, a, w, _))
      R.and_l(shut(j, k, a, w, 1n+p), shut_row(p, w, j, k, a), c)
    case 1n++p Inr{y}:
      row_at(p, h, w, j, k, a, R.less(h, p, l, y), R.and_r(shut(j, k, a, w, 1n+p), shut_row(p, w, j, k, a), c), A.dec_eq(h, p))

def grid_at(t: Nat, +w: Nat, +h: Nat, +top: Nat, +j: T.Job, +k: Nat, +a: Nat, +l: Yes(Nat.is_le(w, t)), +m: Yes(Nat.is_le(h, top)), +c: Yes(shut_all(t, top, j, k, a)),
    o: {w == t : Nat} | ({w == t : Nat} -> Empty)) -> Yes(shut(j, k, a, w, h)):
  match t o:
    case 0n o:
      row_at(top, h, w, j, k, a, m, (%Equal.sym(Nat, w, 0n, A.le_zero(w, l)) : Yes(shut_row(top, _, j, k, a)); c), A.dec_eq(h, top))
    case 1n++p Inl{x}:
      row_at(top, h, w, j, k, a, m, (%Equal.sym(Nat, w, 1n+p, x) : Yes(shut_row(top, _, j, k, a)); R.and_l(shut_row(top, 1n+p, j, k, a), shut_all(p, top, j, k, a), c)), A.dec_eq(h, top))
    case 1n++p Inr{y}:
      grid_at(p, w, h, top, j, k, a, R.less(w, p, l, y), m, R.and_r(shut_row(top, 1n+p, j, k, a), shut_all(p, top, j, k, a), c), A.dec_eq(w, p))

def small(+w: Nat, +h: Nat, +j: T.Job, +k: Nat, +a: Nat, +p: Yes(Nat.is_lt(0n, Nat.mul(w, h))), c: Clean(j, k, a), o: Yes(Nat.is_le(a, Nat.mul(w, h))) | Yes(Nat.is_lt(Nat.mul(w, h), a))) -> Yes(shut(j, k, a, w, h)):
  match o:
    case Inl{x}:
      T.or_l(Nat.is_le(a, Nat.mul(w, h)), Bool.or(Bool.not(T.room(j, k, w, h)), scan(T.spots(j, w, h), k, j, w, h, Nil{})), x)
    case Inr{+x}:
      +z = {A.lt_le(Nat.mul(w, h), a, x) : Yes(Nat.is_le(Nat.mul(w, h), a))}
      grid_at(a, w, h, a, j, k, a, A.le_trans(w, Nat.mul(w, h), a, A.factor_le_l(w, h, p), z), A.le_trans(h, Nat.mul(w, h), a, A.factor_le_r(w, h, p), z), c, A.dec_eq(w, a))

# THE LIMIT, as FloorTouch.limit for machines with power, with a tile p of the box
# that no machine, node or carrying block is on: the pipe's.
law limit:
  for +q: Nat
  for +ports: Nat
  for +deep: Bool
  for +n: Nat
  for +a: Nat
  for c: Clean(T.Job{q, True{}, ports, deep}, 1n+n, a)
  for +gs: +List<T.Cell>
  for +ns: +List<R.Sq>
  for +os: +List<R.Sq>
  for +v: T.Cell
  for +p: T.Cell
  for +w: Nat
  for +h: Nat
  for +ap: Yes(R.apart(R.join(T.squares(gs, 1n+q), R.join(ns, os))))
  for +ins: Yes(R.inside(R.join(T.squares(gs, 1n+q), R.join(ns, os)), w, h))
  for +hn: Yes(Nat.is_le(1n+n, T.len(gs)))
  for +tap: Yes(T.held(ns, v))
  for +hp: Yes(T.has(T.cells(w, h), p))
  for +np: Yes(Bool.not(T.held(R.join(T.squares(gs, 1n+q), R.join(ns, os)), p)))
  for +ca: T.Carries(T.Job{q, True{}, ports, deep}, gs, os, w, h)
  Yes(Nat.is_le(a, Nat.mul(w, h)))

def limit(q, ports, deep, n, a, c, gs, ns, os, v, p, w, h, ap, ins, hn, tap, hp, np, ca):
  +k = {1n+n : Nat}
  +s = {1n+q : Nat}
  +j = {T.Job{q, True{}, ports, deep} : T.Job}
  +sp = {T.cells(Nat.sub(w, q), Nat.sub(h, q)) : +List<T.Cell>}
  +ps = {T.gather(sp, gs, Nil{}) : +List<T.Cell>}
  +f = {R.room(T.squares(gs, s), R.join(ns, os), w, h, q, k, 1n, ap, ins, T.sides(gs, s), (%T.same_len(gs, s) : Yes(Nat.is_le(k, _)); hn), T.need(True{}, ns, os, v, tap)) :
    Yes(R.fits(w, h, q, k, 1n))}
  +sh = {small(w, h, j, k, a, R.has_sides(w, h, q, n, 1n, f), c, A.le_or_gt(a, Nat.mul(w, h))) : Yes(shut(j, k, a, w, h))}
  +ma = {T.head_apart(T.squares(gs, s), R.join(ns, os), ap) : Yes(R.apart(T.squares(gs, s)))}
  T.either(Nat.is_le(a, Nat.mul(w, h)), Bool.or(Bool.not(R.fits(w, h, q, k, 1n)), scan(sp, k, j, w, h, Nil{})), Yes(Nat.is_le(a, Nat.mul(w, h))), sh,
    x => x,
    x => Empty.absurd(Yes(Nat.is_le(a, Nat.mul(w, h))),
      not_bad(j, ps, gs, v, p, ns, os, w, h, ap, T.gather_in(sp, gs, Nil{}, {==}), tap, np, T.tap_in(True{}, ns, os, v, w, h, T.tail_inside(T.squares(gs, s), R.join(ns, os), w, h, ins), tap), hp, ca,
        T.or_no(Bool.not(Nat.is_le(k, T.len(ps))), bad(j, ps, w, h),
          met(sp, k, j, w, h, Nil{}, gs, ma, {==}, T.or_no(Bool.not(R.fits(w, h, q, k, 1n)), scan(sp, k, j, w, h, Nil{}), x, T.twice_not(R.fits(w, h, q, k, 1n), f))),
          T.twice_not(Nat.is_le(k, T.len(ps)), A.le_trans(k, T.len(gs), T.len(ps), hn, T.all_there(gs, sp, q, ma, T.in_spots(gs, R.join(ns, os), q, w, h, ins)))))))
