import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G
import ./GenLinePay.bend as Pa
import ./Machine.bend as M
import ./Timing.bend as T

# A line as a list of ties, one for each pair of blocks "from hands to to", and what keeps them (explore/genlines/README.md, (1)).
# Blocks are numbers: places in the lists of debts es, of free places rs, and of what the debts can fall to, zs.
# lag: k times the ticks that `from` needs from "to is open" to "from has room again".

type Tie is Data:
  Tie{from: Nat, to: Nat, lag: Nat}

def Ties(ts: +List<Tie>, +q: Nat, +es: +List<Nat>, +rs: +List<Nat>) -> Data:
  match ts:
    case Nil{}:
      Unit
    case Con{Tie{+v, +w, +lag}, r}:
      M.Both(Pa.Tied(q, lag, G.nth0(es, v), G.nth0(rs, v), G.nth0(es, w)), Ties(r, q, es, rs))

# n more at the place i.
def add_at(xs: +List<Nat>, i: Nat, +n: Nat) -> +List<Nat>:
  match xs i:
    case Nil{} i:
      Nil{}
    case Con{x, r} 0n:
      Nat.add(x, n) <> r
    case Con{x, r} 1n+p:
      x <> add_at(r, p, n)

def falls(+k: Nat, zs: +List<Nat>, es: +List<Nat>) -> +List<Nat>:
  match zs es:
    case Nil{} Nil{}:
      Nil{}
    case Nil{} Con{+e, r}:
      Pa.fall(k, 0n, e) <> falls(k, Nil{}, r)
    case Con{+z, r} Nil{}:
      Pa.fall(k, z, 0n) <> falls(k, r, Nil{})
    case Con{+z, r} Con{+e, s}:
      Pa.fall(k, z, e) <> falls(k, r, s)

# Checked once for a print: rest falls by the lag along each tie.
def rests_ok(ts: +List<Tie>, +zs: +List<Nat>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{Tie{v, w, lag}, r}:
      Nat.is_le(Nat.add(G.nth0(zs, w), lag), G.nth0(zs, v)) && rests_ok(r, zs)

# Whoever hands to w is v, and no block hands to itself.
def only_from(ts: +List<Tie>, +v: Nat, +w: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{Tie{+a, +b, lag}, r}:
      ((Nat.is_eq(v, a) || Bool.not(Nat.is_eq(w, b))) && Bool.not(Nat.is_eq(w, a) && Nat.is_eq(w, b))) && only_from(r, v, w)

# No block of the line hands to w.
def first(ts: +List<Tie>, +w: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{Tie{a, b, lag}, r}:
      Bool.not(Nat.is_eq(w, b)) && first(r, w)

# ---- What is at a place ----

def nth_nil(j: Nat) -> {G.nth0(Nil{}, j) == 0n : Nat}:
  match j:
    case 0n:
      {==}
    case 1n+p:
      {==}

def nth_add(xs: +List<Nat>, i: Nat, +n: Nat, j: Nat, inside: M.Yes(Nat.is_lt(i, M.len(xs)))) ->
  {G.nth0(add_at(xs, i, n), j) == Nat.add(G.nth0(xs, j), C.when(Nat.is_eq(i, j), n)) : Nat}:
  match xs i j:
    case Nil{} 0n +j:
      Empty.absurd({G.nth0(add_at(Nil{}, 0n, n), j) == Nat.add(G.nth0(Nil{}, j), C.when(Nat.is_eq(0n, j), n)) : Nat}, A.false_true(inside))
    case Nil{} 1n+ +p +j:
      Empty.absurd({G.nth0(add_at(Nil{}, 1n+p, n), j) == Nat.add(G.nth0(Nil{}, j), C.when(Nat.is_eq(1n+p, j), n)) : Nat}, A.false_true(inside))
    case Con{+x, r} 0n 0n:
      {==}
    case Con{+x, +r} 0n 1n+ +p:
      Equal.sym(Nat, Nat.add(G.nth0(r, p), 0n), G.nth0(r, p), A.add_zero(G.nth0(r, p)))
    case Con{+x, r} 1n+p 0n:
      Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x))
    case Con{x, r} 1n+p 1n+s:
      nth_add(r, p, n, s, inside)

def nth_falls(+k: Nat, zs: +List<Nat>, es: +List<Nat>, i: Nat) -> {G.nth0(falls(k, zs, es), i) == Pa.fall(k, G.nth0(zs, i), G.nth0(es, i)) : Nat}:
  match zs es i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+p:
      {==}
    case Nil{} Con{+e, r} 0n:
      {==}
    case Nil{} Con{+e, +r} 1n+ +p:
      %nth_nil(p) : {G.nth0(falls(k, Nil{}, r), p) == Pa.fall(k, _, G.nth0(r, p)) : Nat}
      nth_falls(k, Nil{}, r, p)
    case Con{+z, r} Nil{} 0n:
      {==}
    case Con{+z, +r} Nil{} 1n+ +p:
      %nth_nil(p) : {G.nth0(falls(k, r, Nil{}), p) == Pa.fall(k, G.nth0(r, p), _) : Nat}
      nth_falls(k, r, Nil{}, p)
    case Con{+z, r} Con{+e, s} 0n:
      {==}
    case Con{+z, r} Con{+e, s} 1n+p:
      nth_falls(k, r, s, p)

# ---- A tick ----

law ties_tick:
  for ts: +List<Tie>
  for +k: Nat
  for +q: Nat
  for +zs: +List<Nat>
  for +es: +List<Nat>
  for +rs: +List<Nat>
  for +ok: M.Yes(rests_ok(ts, zs))
  for h: Ties(ts, q, es, rs)
  Ties(ts, q, falls(k, zs, es), rs)

def ties_tick(ts, k, q, zs, es, rs, ok, h):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Tie{+v, +w, +lag}, +r}:
      (one, rest) = h
      +a = {Nat.is_le(Nat.add(G.nth0(zs, w), lag), G.nth0(zs, v)) : Bool}
      (%Equal.sym(Nat, G.nth0(falls(k, zs, es), v), Pa.fall(k, G.nth0(zs, v), G.nth0(es, v)), nth_falls(k, zs, es, v)) : Pa.Tied(q, lag, _, G.nth0(rs, v), G.nth0(falls(k, zs, es), w))
       %Equal.sym(Nat, G.nth0(falls(k, zs, es), w), Pa.fall(k, G.nth0(zs, w), G.nth0(es, w)), nth_falls(k, zs, es, w)) : Pa.Tied(q, lag, Pa.fall(k, G.nth0(zs, v), G.nth0(es, v)), G.nth0(rs, v), _)
       Pa.ticked(k, q, lag, G.nth0(zs, v), G.nth0(zs, w), G.nth0(es, v), G.nth0(rs, v), G.nth0(es, w), M.left(a, rests_ok(r, zs), ok), one),
       ties_tick(r, k, q, zs, es, rs, M.right(a, rests_ok(r, zs), ok), rest))

# ---- An item leaves v for a maker, or for a block that isn't of the line ----

def left_at(b: Bool, +q: Nat, +lag: Nat, +v: Nat, +room: Nat, +w: Nat, +h: Pa.Tied(q, lag, v, room, w)) -> Pa.Tied(q, lag, v, Nat.add(room, C.when(b, 1n)), w):
  match b:
    case True{}:
      %A.add_comm(1n, room) : Pa.Tied(q, lag, v, _, w)
      Pa.aside(q, lag, v, room, w, h)
    case False{}:
      %Equal.sym(Nat, Nat.add(room, 0n), room, A.add_zero(room)) : Pa.Tied(q, lag, v, _, w)
      h

law ties_left:
  for ts: +List<Tie>
  for +q: Nat
  for +es: +List<Nat>
  for +rs: +List<Nat>
  for +i: Nat
  for +inside: M.Yes(Nat.is_lt(i, M.len(rs)))
  for h: Ties(ts, q, es, rs)
  Ties(ts, q, es, add_at(rs, i, 1n))

def ties_left(ts, q, es, rs, i, inside, h):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Tie{+v, +w, +lag}, +r}:
      (one, rest) = h
      (%Equal.sym(Nat, G.nth0(add_at(rs, i, 1n), v), Nat.add(G.nth0(rs, v), C.when(Nat.is_eq(i, v), 1n)), nth_add(rs, i, 1n, v, inside)) : Pa.Tied(q, lag, G.nth0(es, v), _, G.nth0(es, w))
       left_at(Nat.is_eq(i, v), q, lag, G.nth0(es, v), G.nth0(rs, v), G.nth0(es, w), one),
       ties_left(r, q, es, rs, i, inside, rest))

# ---- An item goes from v to w ----

# One tie from a to b: at_w: a is w, at_v: a is v, on_w: b is w.
def went_at(at_w: Bool, at_v: Bool, on_w: Bool, +q: Nat, +lag: Nat, +a: Nat, +room: Nat, +b: Nat, +apart: M.No(at_w && at_v),
  +tree: M.Yes((at_v || Bool.not(on_w)) && Bool.not(at_w && on_w)), h: Pa.Tied(q, lag, a, Nat.add(room, C.when(at_w, 1n)), b)) ->
    Pa.Tied(q, lag, Nat.add(a, C.when(at_w, q)), Nat.add(room, C.when(at_v, 1n)), Nat.add(b, C.when(on_w, q))):
  match at_w at_v on_w:
    case True{} True{} +on_w:
      Empty.absurd(Pa.Tied(q, lag, Nat.add(a, C.when(True{}, q)), Nat.add(room, C.when(True{}, 1n)), Nat.add(b, C.when(on_w, q))), A.true_false(apart))
    case True{} False{} True{}:
      Empty.absurd(Pa.Tied(q, lag, Nat.add(a, C.when(True{}, q)), Nat.add(room, C.when(False{}, 1n)), Nat.add(b, C.when(True{}, q))), A.false_true(tree))
    case True{} False{} False{}:
      %Equal.sym(Nat, Nat.add(room, 0n), room, A.add_zero(room)) : Pa.Tied(q, lag, Nat.add(a, q), _, Nat.add(b, 0n))
      %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) : Pa.Tied(q, lag, Nat.add(a, q), room, _)
      Pa.came(q, lag, a, room, b, (%A.add_comm(room, 1n) : Pa.Tied(q, lag, a, _, b)
        h))
    case False{} True{} True{}:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : Pa.Tied(q, lag, _, Nat.add(room, 1n), Nat.add(b, q))
      %A.add_comm(1n, room) : Pa.Tied(q, lag, a, _, Nat.add(b, q))
      Pa.went(q, lag, a, room, b, (%A.add_zero(room) : Pa.Tied(q, lag, a, _, b)
        h))
    case False{} True{} False{}:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : Pa.Tied(q, lag, _, Nat.add(room, 1n), Nat.add(b, 0n))
      %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) : Pa.Tied(q, lag, a, Nat.add(room, 1n), _)
      %A.add_comm(1n, room) : Pa.Tied(q, lag, a, _, b)
      Pa.aside(q, lag, a, room, b, (%A.add_zero(room) : Pa.Tied(q, lag, a, _, b)
        h))
    case False{} False{} True{}:
      Empty.absurd(Pa.Tied(q, lag, Nat.add(a, C.when(False{}, q)), Nat.add(room, C.when(False{}, 1n)), Nat.add(b, C.when(True{}, q))), A.false_true(tree))
    case False{} False{} False{}:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : Pa.Tied(q, lag, _, Nat.add(room, 0n), Nat.add(b, 0n))
      %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) : Pa.Tied(q, lag, a, Nat.add(room, 0n), _)
      h

# rs: the free places without the one that the item takes at w. Before, w has one more; after, v has one more.
law ties_went:
  for ts: +List<Tie>
  for +q: Nat
  for +es: +List<Nat>
  for +rs: +List<Nat>
  for +v: Nat
  for +w: Nat
  for +vin: M.Yes(Nat.is_lt(v, M.len(rs)))
  for +win: M.Yes(Nat.is_lt(w, M.len(rs)))
  for +wen: M.Yes(Nat.is_lt(w, M.len(es)))
  for +apart: M.No(Nat.is_eq(w, v))
  for +tree: M.Yes(only_from(ts, v, w))
  for h: Ties(ts, q, es, add_at(rs, w, 1n))
  Ties(ts, q, add_at(es, w, q), add_at(rs, v, 1n))

def not_both(b1: Bool, b2: Bool, +w: Nat, +v: Nat, +a: Nat, +e1: {Nat.is_eq(w, a) == b1 : Bool}, +e2: {Nat.is_eq(v, a) == b2 : Bool}, +apart: M.No(Nat.is_eq(w, v))) -> M.No(b1 && b2):
  match b1 b2:
    case True{} True{}:
      +same = {Equal.trans(Nat, w, a, v, A.eq_of_is_eq(w, a, e1), Equal.sym(Nat, v, a, A.eq_of_is_eq(v, a, e2))) : {w == v : Nat}}
      %A.is_eq_of_eq(w, v, same) : M.No(_)
      apart
    case True{} False{}:
      {==}
    case False{} b2:
      {==}

def ties_went(ts, q, es, rs, v, w, vin, win, wen, apart, tree, h):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Tie{+a, +b, +lag}, +r}:
      (one, rest) = h
      +p = {(Nat.is_eq(v, a) || Bool.not(Nat.is_eq(w, b))) && Bool.not(Nat.is_eq(w, a) && Nat.is_eq(w, b)) : Bool}
      (%Equal.sym(Nat, G.nth0(add_at(es, w, q), a), Nat.add(G.nth0(es, a), C.when(Nat.is_eq(w, a), q)), nth_add(es, w, q, a, wen)) : Pa.Tied(q, lag, _, G.nth0(add_at(rs, v, 1n), a), G.nth0(add_at(es, w, q), b))
       %Equal.sym(Nat, G.nth0(add_at(rs, v, 1n), a), Nat.add(G.nth0(rs, a), C.when(Nat.is_eq(v, a), 1n)), nth_add(rs, v, 1n, a, vin)) : Pa.Tied(q, lag, Nat.add(G.nth0(es, a), C.when(Nat.is_eq(w, a), q)), _, G.nth0(add_at(es, w, q), b))
       %Equal.sym(Nat, G.nth0(add_at(es, w, q), b), Nat.add(G.nth0(es, b), C.when(Nat.is_eq(w, b), q)), nth_add(es, w, q, b, wen)) : Pa.Tied(q, lag, Nat.add(G.nth0(es, a), C.when(Nat.is_eq(w, a), q)), Nat.add(G.nth0(rs, a), C.when(Nat.is_eq(v, a), 1n)), _)
       went_at(Nat.is_eq(w, a), Nat.is_eq(v, a), Nat.is_eq(w, b), q, lag, G.nth0(es, a), G.nth0(rs, a), G.nth0(es, b), not_both(Nat.is_eq(w, a), Nat.is_eq(v, a), w, v, a, {==}, {==}, apart), M.left(p, only_from(r, v, w), tree),
         (%nth_add(rs, w, 1n, a, win) : Pa.Tied(q, lag, G.nth0(es, a), _, G.nth0(es, b))
          one)),
       ties_went(r, q, es, rs, v, w, vin, win, wen, apart, M.right(p, only_from(r, v, w), tree), rest))

# ---- An item comes in from outside, at a block w that no other hands to ----

def came_at(at_w: Bool, on_w: Bool, +q: Nat, +lag: Nat, +a: Nat, +room: Nat, +b: Nat, +tree: M.Yes(Bool.not(on_w)), h: Pa.Tied(q, lag, a, Nat.add(room, C.when(at_w, 1n)), b)) ->
    Pa.Tied(q, lag, Nat.add(a, C.when(at_w, q)), room, Nat.add(b, C.when(on_w, q))):
  match at_w on_w:
    case +at_w True{}:
      Empty.absurd(Pa.Tied(q, lag, Nat.add(a, C.when(at_w, q)), room, Nat.add(b, C.when(True{}, q))), A.false_true(tree))
    case True{} False{}:
      %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) : Pa.Tied(q, lag, Nat.add(a, q), room, _)
      Pa.came(q, lag, a, room, b, (%A.add_comm(room, 1n) : Pa.Tied(q, lag, a, _, b)
        h))
    case False{} False{}:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : Pa.Tied(q, lag, _, room, Nat.add(b, 0n))
      %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) : Pa.Tied(q, lag, a, room, _)
      %A.add_zero(room) : Pa.Tied(q, lag, a, _, b)
      h

law ties_came:
  for ts: +List<Tie>
  for +q: Nat
  for +es: +List<Nat>
  for +rs: +List<Nat>
  for +w: Nat
  for +win: M.Yes(Nat.is_lt(w, M.len(rs)))
  for +wen: M.Yes(Nat.is_lt(w, M.len(es)))
  for +head: M.Yes(first(ts, w))
  for h: Ties(ts, q, es, add_at(rs, w, 1n))
  Ties(ts, q, add_at(es, w, q), rs)

def ties_came(ts, q, es, rs, w, win, wen, head, h):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Tie{+a, +b, +lag}, +r}:
      (one, rest) = h
      +p = {Bool.not(Nat.is_eq(w, b)) : Bool}
      (%Equal.sym(Nat, G.nth0(add_at(es, w, q), a), Nat.add(G.nth0(es, a), C.when(Nat.is_eq(w, a), q)), nth_add(es, w, q, a, wen)) : Pa.Tied(q, lag, _, G.nth0(rs, a), G.nth0(add_at(es, w, q), b))
       %Equal.sym(Nat, G.nth0(add_at(es, w, q), b), Nat.add(G.nth0(es, b), C.when(Nat.is_eq(w, b), q)), nth_add(es, w, q, b, wen)) : Pa.Tied(q, lag, Nat.add(G.nth0(es, a), C.when(Nat.is_eq(w, a), q)), G.nth0(rs, a), _)
       came_at(Nat.is_eq(w, a), Nat.is_eq(w, b), q, lag, G.nth0(es, a), G.nth0(rs, a), G.nth0(es, b), M.left(p, first(r, w), head),
         (%nth_add(rs, w, 1n, a, win) : Pa.Tied(q, lag, G.nth0(es, a), _, G.nth0(es, b))
          one)),
       ties_came(r, q, es, rs, w, win, wen, M.right(p, first(r, w), head), rest))
