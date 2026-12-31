#!/usr/bin/env python3
"""Writes model/BlastPairFeed.bend: a tick with any arrivals is one of a steady rate for the feeds of the 2x6."""
from parts import write
o='''
# d = 1 + p. An inlet guarantees n / d of an item a tick. w whole items wait there, and it owes
# g / d of an item (AnySupply.owed). A feed of a steady rate with d w + g waiting puts the same
# items on the belt as one of whole items with w waiting, and leaves d w1 + y where that one leaves w1.

# What is owed after the feeds, if v items wait then. b: whether an item came.
def due_of(+v: Nat, +n: Nat, +p: Nat, +b: Bool, +g: Nat) -> Nat:
  S.owed(Nat.is_le(5n, v), R.Rate{n, p}, b, g)

def scale(+p: Nat, +y: Nat, f: Fd) -> Fd:
  match f:
    case Fd{+v, count, b, i, todo}:
      Fd{Nat.add(Nat.mul(1n+p, v), y), count, b, i, todo}

# The same, with the debt as it is counted.
def scaled(+n: Nat, +p: Nat, +b: Bool, +g: Nat, f: Fd) -> Fd:
  match f:
    case Fd{+v, count, bb, i, todo}:
      Fd{Nat.add(Nat.mul(1n+p, v), due_of(v, n, p, b, g)), count, bb, i, todo}

def le_false(+a: Nat, +b: Nat, +h: T.Le(1n+b, a)) -> M.No(Nat.is_le(a, b)):
  le_false.if(Nat.is_le(a, b), a, b, {==}, h)

def le_false.if(c: Bool, +a: Nat, +b: Nat, +e: {Nat.is_le(a, b) == c : Bool}, +h: T.Le(1n+b, a)) -> M.No(Nat.is_le(a, b)):
  match c:
    case True{}:
      is_clash(M.No(Nat.is_le(a, b)), @lin{1 <= 0 ;; A: a ;; B: b ;; 1 + B <= A := h ;; A <= B := e}@)
    case False{}:
      e

def sub_back(+a: Nat, +x: Nat) -> {Nat.sub(Nat.add(a, x), a) == x : Nat}:
  +e = {A.add_sub_of_le(a, Nat.add(a, x), A.le_add_r(a, x)) : {Nat.add(a, Nat.sub(Nat.add(a, x), a)) == Nat.add(a, x) : Nat}}
  A.le_antisym(Nat.sub(Nat.add(a, x), a), x, @lin{Y <= X ;; Y: Nat.sub(Nat.add(a, x), a) ;; X: x ;; AA: a ;; AA + Y <= AA + X := A.le_of_eq(Nat.add(a, Nat.sub(Nat.add(a, x), a)), Nat.add(a, x), e)}@,
    @lin{X <= Y ;; Y: Nat.sub(Nat.add(a, x), a) ;; X: x ;; AA: a ;; AA + X <= AA + Y := A.le_of_eq(Nat.add(a, x), Nat.add(a, Nat.sub(Nat.add(a, x), a)), Equal.sym(Nat, Nat.add(a, Nat.sub(Nat.add(a, x), a)), Nat.add(a, x), e))}@)

# d (1 + l) + y is d more than d l + y.
def one_less(+p: Nat, +l: Nat, +y: Nat) -> {Nat.add(Nat.mul(1n+p, 1n+l), y) == Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)) : Nat}:
  %Equal.sym(Nat, Nat.mul(1n+p, 1n+l), Nat.add(1n+p, Nat.mul(1n+p, l)), A.mul_succ(1n+p, l)) : {Nat.add(_, y) == Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)) : Nat}
  A.add_assoc(1n+p, Nat.mul(1n+p, l), y)

def fed_both(c: Bool, +p: Nat, +y: Nat, +l: Nat, +k: Nat, +count: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>) ->
    {mfed(c, k, Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)), 1n+p, count, b, i, todo) == scale(p, y, mfed(c, k, 1n+l, 1n, count, b, i, todo)) : Fd}:
  match c:
    case True{}:
      %Equal.sym(Nat, Nat.sub(Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)), 1n+p), Nat.add(Nat.mul(1n+p, l), y), sub_back(1n+p, Nat.add(Nat.mul(1n+p, l), y))) :
        {Fd{_, 1n+count, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)} == scale(p, y, mfed(True{}, k, 1n+l, 1n, count, b, i, todo)) : Fd}
      %Equal.sym(Nat, Nat.sub(1n+l, 1n), l, sub_back(1n, l)) :
        {Fd{Nat.add(Nat.mul(1n+p, l), y), 1n+count, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)} == Fd{Nat.add(Nat.mul(1n+p, _), y), 1n+count, pushed(b, 0), 0n, M.wake(Nat.is_eq(i, 60n), k, todo)} : Fd}
      {==}
    case False{}:
      %Equal.sym(Nat, Nat.add(Nat.mul(1n+p, 1n+l), y), Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)), one_less(p, l, y)) :
        {Fd{Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)), count, b, i, todo} == Fd{_, count, b, i, todo} : Fd}
      {==}

def fed_step(l: Nat, +p: Nat, +y: Nat, +hy: T.Le(y, p), +k: Nat, +open: Bool, +count: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>) ->
    {mfed(Nat.is_le(1n+p, Nat.add(Nat.mul(1n+p, l), y)) && can(open, b), k, Nat.add(Nat.mul(1n+p, l), y), 1n+p, count, b, i, todo) == scale(p, y, mfed(Nat.is_le(1n, l) && can(open, b), k, l, 1n, count, b, i, todo)) : Fd}:
  match l:
    case 0n:
      %Equal.sym(Bool, Nat.is_le(1n+p, Nat.add(Nat.mul(1n+p, 0n), y)), False{}, le_false(1n+p, Nat.add(Nat.mul(1n+p, 0n), y), @lin{1 + (Z + Y) <= 1 + P ;; Z: Nat.mul(1n+p, 0n) ;; Y: y ;; P: p ;; Z <= 0 := A.le_of_eq(Nat.mul(1n+p, 0n), 0n, A.mul_zero(1n+p)) ;; Y <= P := hy}@)) :
        {mfed(_ && can(open, b), k, Nat.add(Nat.mul(1n+p, 0n), y), 1n+p, count, b, i, todo) == scale(p, y, mfed(Nat.is_le(1n, 0n) && can(open, b), k, 0n, 1n, count, b, i, todo)) : Fd}
      {==}
    case 1n+(+l):
      %Equal.sym(Nat, Nat.add(Nat.mul(1n+p, 1n+l), y), Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)), one_less(p, l, y)) :
        {mfed(Nat.is_le(1n+p, _) && can(open, b), k, _, 1n+p, count, b, i, todo) == scale(p, y, mfed(Nat.is_le(1n, 1n+l) && can(open, b), k, 1n+l, 1n, count, b, i, todo)) : Fd}
      %Equal.sym(Bool, Nat.is_le(1n+p, Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y))), True{}, A.le_add_r(1n+p, Nat.add(Nat.mul(1n+p, l), y))) :
        {mfed(_ && can(open, b), k, Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)), 1n+p, count, b, i, todo) == scale(p, y, mfed(Nat.is_le(1n, 1n+l) && can(open, b), k, 1n+l, 1n, count, b, i, todo)) : Fd}
      %Equal.sym(Bool, Nat.is_le(1n, 1n+l), True{}, A.zero_le(l)) :
        {mfed(True{} && can(open, b), k, Nat.add(1n+p, Nat.add(Nat.mul(1n+p, l), y)), 1n+p, count, b, i, todo) == scale(p, y, mfed(_ && can(open, b), k, 1n+l, 1n, count, b, i, todo)) : Fd}
      fed_both(can(open, b), p, y, l, k, count, b, i, todo)

def fed_go(r: Nat, +p: Nat, +y: Nat, +hy: T.Le(y, p), +k: Nat, +open: Bool, f: Fd) -> {mfill.go(r, k, open, 1n+p, scale(p, y, f)) == scale(p, y, mfill.go(r, k, open, 1n, f)) : Fd}:
  match r f:
    case 0n Fd{+l, +count, +b, +i, +todo}:
      {==}
    case 1n+(+r) Fd{+l, +count, +b, +i, +todo}:
      %Equal.sym(Fd, mfed(Nat.is_le(1n+p, Nat.add(Nat.mul(1n+p, l), y)) && can(open, b), k, Nat.add(Nat.mul(1n+p, l), y), 1n+p, count, b, i, todo), scale(p, y, mfed(Nat.is_le(1n, l) && can(open, b), k, l, 1n, count, b, i, todo)), fed_step(l, p, y, hy, k, open, count, b, i, todo)) :
        {mfill.go(r, k, open, 1n+p, _) == scale(p, y, mfill.go(r, k, open, 1n, mfed(Nat.is_le(1n, l) && can(open, b), k, l, 1n, count, b, i, todo))) : Fd}
      fed_go(r, p, y, hy, k, open, mfed(Nat.is_le(1n, l) && can(open, b), k, l, 1n, count, b, i, todo))

def min_low(a: Nat, b: Nat, +h: T.Le(a, b)) -> {Nat.min(a, b) == a : Nat}:
  match a b:
    case 0n b:
      {==}
    case 1n+a 0n:
      is_clash({Nat.min(1n+a, 0n) == 1n+a : Nat}, h)
    case 1n+(+a) 1n+(+b):
      Equal.cong(Nat, Nat, x => 1n+x, Nat.min(a, b), a, min_low(a, b, h))

def min_high(a: Nat, b: Nat, +h: T.Le(b, a)) -> {Nat.min(a, b) == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+b:
      is_clash({Nat.min(0n, 1n+b) == 1n+b : Nat}, h)
    case 1n+a 0n:
      {==}
    case 1n+(+a) 1n+(+b):
      Equal.cong(Nat, Nat, x => 1n+x, Nat.min(a, b), b, min_high(a, b, h))

def five_same(+d: Nat) -> {Nat.mul(5n, d) == Nat.add(Nat.mul(d, 5n), 0n) : Nat}:
  +c = {A.mul_comm(5n, d) : {Nat.mul(5n, d) == Nat.mul(d, 5n) : Nat}}
  A.le_antisym(Nat.mul(5n, d), Nat.add(Nat.mul(d, 5n), 0n), @lin{X <= Y + 0 ;; X: Nat.mul(5n, d) ;; Y: Nat.mul(d, 5n) ;; X <= Y := A.le_of_eq(Nat.mul(5n, d), Nat.mul(d, 5n), c)}@,
    @lin{Y + 0 <= X ;; X: Nat.mul(5n, d) ;; Y: Nat.mul(d, 5n) ;; Y <= X := A.le_of_eq(Nat.mul(d, 5n), Nat.mul(5n, d), Equal.sym(Nat, Nat.mul(5n, d), Nat.mul(d, 5n), c))}@)

# The cap of five items.
def cap_level(c: Bool, +v: Nat, +n: Nat, +p: Nat, +b: Bool, +g: Nat, +e: {Nat.is_le(5n, v) == c : Bool}, +hy: T.Le(S.owed(False{}, R.Rate{n, p}, b, g), p)) ->
    {Nat.min(Nat.add(Nat.mul(1n+p, v), S.owed(False{}, R.Rate{n, p}, b, g)), Nat.mul(5n, 1n+p)) == Nat.add(Nat.mul(1n+p, Nat.min(v, 5n)), due_of(Nat.min(v, 5n), n, p, b, g)) : Nat}:
  match c:
    case True{}:
      +y = {S.owed(False{}, R.Rate{n, p}, b, g) : Nat}
      %Equal.sym(Nat, Nat.min(v, 5n), 5n, min_high(v, 5n, e)) : {Nat.min(Nat.add(Nat.mul(1n+p, v), y), Nat.mul(5n, 1n+p)) == Nat.add(Nat.mul(1n+p, _), due_of(_, n, p, b, g)) : Nat}
      %Equal.sym(Nat, Nat.min(Nat.add(Nat.mul(1n+p, v), y), Nat.mul(5n, 1n+p)), Nat.mul(5n, 1n+p), min_high(Nat.add(Nat.mul(1n+p, v), y), Nat.mul(5n, 1n+p),
          @lin{D5 <= DV + Y ;; D5: Nat.mul(5n, 1n+p) ;; E5: Nat.mul(1n+p, 5n) ;; DV: Nat.mul(1n+p, v) ;; Y: y ;; D5 <= E5 := same_l(Nat.mul(5n, 1n+p), Nat.mul(1n+p, 5n), swap_mul(5n, 1n+p)) ;; E5 <= DV := mul_up(1n+p, 5n, v, e)}@)) :
        {_ == Nat.add(Nat.mul(1n+p, 5n), 0n) : Nat}
      five_same(1n+p)
    case False{}:
      +y = {S.owed(False{}, R.Rate{n, p}, b, g) : Nat}
      +v4 = {A.succ_le_of_lt(v, 5n, A.lt_of_le_false(5n, v, e)) : T.Le(1n+v, 5n)}
      %Equal.sym(Nat, Nat.min(v, 5n), v, min_low(v, 5n, @lin{V <= 5 ;; V: v ;; 1 + V <= 5 := v4}@)) : {Nat.min(Nat.add(Nat.mul(1n+p, v), y), Nat.mul(5n, 1n+p)) == Nat.add(Nat.mul(1n+p, _), due_of(_, n, p, b, g)) : Nat}
      %Equal.sym(Bool, Nat.is_le(5n, v), False{}, e) : {Nat.min(Nat.add(Nat.mul(1n+p, v), y), Nat.mul(5n, 1n+p)) == Nat.add(Nat.mul(1n+p, v), S.owed(_, R.Rate{n, p}, b, g)) : Nat}
      min_low(Nat.add(Nat.mul(1n+p, v), y), Nat.mul(5n, 1n+p),
        @lin{DV + Y <= D5 ;; D5: Nat.mul(5n, 1n+p) ;; E5: Nat.mul(1n+p, 5n) ;; DV: Nat.mul(1n+p, v) ;; E1: Nat.mul(1n+p, 1n+v) ;; Y: y ;; P: p ;; E5 <= D5 := same_r(Nat.mul(5n, 1n+p), Nat.mul(1n+p, 5n), swap_mul(5n, 1n+p)) ;; E1 <= E5 := mul_up(1n+p, 1n+v, 5n, v4) ;;
          (1 + P) + DV <= E1 := A.le_of_eq(Nat.add(1n+p, Nat.mul(1n+p, v)), Nat.mul(1n+p, 1n+v), Equal.sym(Nat, Nat.mul(1n+p, 1n+v), Nat.add(1n+p, Nat.mul(1n+p, v)), A.mul_succ(1n+p, v))) ;; Y <= P := hy}@)

def cap_scaled(f: Fd, +n: Nat, +p: Nat, +b: Bool, +g: Nat, +hy: T.Le(S.owed(False{}, R.Rate{n, p}, b, g), p)) -> {mcap(1n+p, scale(p, S.owed(False{}, R.Rate{n, p}, b, g), f)) == scaled(n, p, b, g, mcap(1n, f)) : Fd}:
  match f:
    case Fd{+v, +count, +bb, +i, +todo}:
      %Equal.sym(Nat, Nat.min(Nat.add(Nat.mul(1n+p, v), S.owed(False{}, R.Rate{n, p}, b, g)), Nat.mul(5n, 1n+p)), Nat.add(Nat.mul(1n+p, Nat.min(v, 5n)), due_of(Nat.min(v, 5n), n, p, b, g)), cap_level(Nat.is_le(5n, v), v, n, p, b, g, {==}, hy)) :
        {Fd{_, count, bb, i, todo} == Fd{Nat.add(Nat.mul(1n+p, Nat.min(v, 5n)), due_of(Nat.min(v, 5n), n, p, b, g)), count, bb, i, todo} : Fd}
      {==}

# num: what a steady supply brings in this tick to come to the same.
def fill_scaled(+k: Nat, +open: Bool, +num: Nat, +n: Nat, +p: Nat, +b: Bool, +g: Nat, +w: Nat, +bb: Pos, +i: Nat, +todo: +List<Nat>, +hy: T.Le(S.owed(False{}, R.Rate{n, p}, b, g), p),
  +e: {Nat.add(num, Nat.add(Nat.mul(1n+p, w), g)) == Nat.add(Nat.mul(1n+p, Nat.add(M.ones(b), w)), S.owed(False{}, R.Rate{n, p}, b, g)) : Nat}) ->
    {mfill(k, open, num, 1n+p, Nat.add(Nat.mul(1n+p, w), g), bb, i, todo) == scaled(n, p, b, g, mfill(k, open, M.ones(b), 1n, w, bb, i, todo)) : Fd}:
  +y = {S.owed(False{}, R.Rate{n, p}, b, g) : Nat}
  %Equal.sym(Nat, Nat.add(num, Nat.add(Nat.mul(1n+p, w), g)), Nat.add(Nat.mul(1n+p, Nat.add(M.ones(b), w)), y), e) :
    {mcap(1n+p, mfill.go(6n, k, open, 1n+p, Fd{_, 0n, bb, i, todo})) == scaled(n, p, b, g, mcap(1n, mfill.go(6n, k, open, 1n, Fd{Nat.add(M.ones(b), w), 0n, bb, i, todo}))) : Fd}
  %Equal.sym(Fd, mfill.go(6n, k, open, 1n+p, scale(p, y, Fd{Nat.add(M.ones(b), w), 0n, bb, i, todo})), scale(p, y, mfill.go(6n, k, open, 1n, Fd{Nat.add(M.ones(b), w), 0n, bb, i, todo})), fed_go(6n, p, y, hy, k, open, Fd{Nat.add(M.ones(b), w), 0n, bb, i, todo})) :
    {mcap(1n+p, _) == scaled(n, p, b, g, mcap(1n, mfill.go(6n, k, open, 1n, Fd{Nat.add(M.ones(b), w), 0n, bb, i, todo}))) : Fd}
  cap_scaled(mfill.go(6n, k, open, 1n, Fd{Nat.add(M.ones(b), w), 0n, bb, i, todo}), n, p, b, g, hy)

# ---- The steady supply ----

# It brings n or more: more where an early item wipes out what was owed.
def Pick(+n: Nat, +p: Nat, +b: Bool, +g: Nat, +w: Nat) -> Data:
  Sigma<&2, &2, Nat, +k => M.Both(T.Le(n, k), {Nat.add(k, Nat.add(Nat.mul(1n+p, w), g)) == Nat.add(Nat.mul(1n+p, Nat.add(M.ones(b), w)), S.owed(False{}, R.Rate{n, p}, b, g)) : Nat})>

def eq_of(+a: Nat, +b: Nat, +x: T.Le(a, b), +y: T.Le(b, a)) -> {a == b : Nat}:
  A.le_antisym(a, b, x, y)

def pick.at(c: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +e: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}) -> Pick(n, p, True{}, g, w):
  match c:
    case True{}:
      +z = {Nat.mul(1n+p, w) : Nat}
      +m1 = {A.mul_succ(1n+p, w) : {Nat.mul(1n+p, 1n+w) == Nat.add(1n+p, z) : Nat}}
      +o = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      +s = {A.add_sub_of_le(1n+p, Nat.add(n, g), e) : {Nat.add(1n+p, o) == Nat.add(n, g) : Nat}}
      (n, (A.le_refl(n), eq_of(Nat.add(n, Nat.add(z, g)), Nat.add(Nat.mul(1n+p, 1n+w), o),
        @lin{N + (Z + G) <= Y + O ;; N: n ;; Z: z ;; G: g ;; Y: Nat.mul(1n+p, 1n+w) ;; O: o ;; P: p ;; (1 + P) + Z <= Y := A.le_of_eq(Nat.add(1n+p, z), Nat.mul(1n+p, 1n+w), Equal.sym(Nat, Nat.mul(1n+p, 1n+w), Nat.add(1n+p, z), m1)) ;; N + G <= (1 + P) + O := A.le_of_eq(Nat.add(n, g), Nat.add(1n+p, o), Equal.sym(Nat, Nat.add(1n+p, o), Nat.add(n, g), s))}@,
        @lin{Y + O <= N + (Z + G) ;; N: n ;; Z: z ;; G: g ;; Y: Nat.mul(1n+p, 1n+w) ;; O: o ;; P: p ;; Y <= (1 + P) + Z := A.le_of_eq(Nat.mul(1n+p, 1n+w), Nat.add(1n+p, z), m1) ;; (1 + P) + O <= N + G := A.le_of_eq(Nat.add(1n+p, o), Nat.add(n, g), s)}@)))
    case False{}:
      +z = {Nat.mul(1n+p, w) : Nat}
      +m1 = {A.mul_succ(1n+p, w) : {Nat.mul(1n+p, 1n+w) == Nat.add(1n+p, z) : Nat}}
      +o = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      +l = {A.succ_le_of_lt(Nat.add(n, g), 1n+p, A.lt_of_le_false(1n+p, Nat.add(n, g), e)) : T.Le(1n+Nat.add(n, g), 1n+p)}
      +q = {Nat.sub(1n+p, g) : Nat}
      +s = {A.add_sub_of_le(g, 1n+p, @lin{G <= 1 + P ;; G: g ;; N: n ;; P: p ;; 1 + (N + G) <= 1 + P := l}@) : {Nat.add(g, q) == 1n+p : Nat}}
      +o0 = {S.sub_none(Nat.add(n, g), 1n+p, e) : {o == 0n : Nat}}
      (q, (@lin{N <= Q ;; N: n ;; Q: q ;; G: g ;; P: p ;; 1 + (N + G) <= 1 + P := l ;; 1 + P <= G + Q := A.le_of_eq(1n+p, Nat.add(g, q), Equal.sym(Nat, Nat.add(g, q), 1n+p, s))}@, eq_of(Nat.add(q, Nat.add(z, g)), Nat.add(Nat.mul(1n+p, 1n+w), o),
        @lin{Q + (Z + G) <= Y + O ;; Q: q ;; Z: z ;; G: g ;; Y: Nat.mul(1n+p, 1n+w) ;; O: o ;; P: p ;; (1 + P) + Z <= Y := A.le_of_eq(Nat.add(1n+p, z), Nat.mul(1n+p, 1n+w), Equal.sym(Nat, Nat.mul(1n+p, 1n+w), Nat.add(1n+p, z), m1)) ;; G + Q <= 1 + P := A.le_of_eq(Nat.add(g, q), 1n+p, s)}@,
        @lin{Y + O <= Q + (Z + G) ;; Q: q ;; Z: z ;; G: g ;; Y: Nat.mul(1n+p, 1n+w) ;; O: o ;; P: p ;; Y <= (1 + P) + Z := A.le_of_eq(Nat.mul(1n+p, 1n+w), Nat.add(1n+p, z), m1) ;; 1 + P <= G + Q := A.le_of_eq(1n+p, Nat.add(g, q), Equal.sym(Nat, Nat.add(g, q), 1n+p, s)) ;; O <= 0 := A.le_of_eq(o, 0n, o0)}@)))

def pick(b: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat) -> Pick(n, p, b, g, w):
  match b:
    case True{}:
      pick.at(Nat.is_le(1n+p, Nat.add(n, g)), n, p, g, w, {==})
    case False{}:
      (n, (A.le_refl(n), eq_of(Nat.add(n, Nat.add(Nat.mul(1n+p, w), g)), Nat.add(Nat.mul(1n+p, w), Nat.add(n, g)), @lin{N + (Z + G) <= Z + (N + G) ;; N: n ;; Z: Nat.mul(1n+p, w) ;; G: g}@, @lin{Z + (N + G) <= N + (Z + G) ;; N: n ;; Z: Nat.mul(1n+p, w) ;; G: g}@)))

# ---- What is owed stays below an item ----

# An inlet owes less than an item, and nothing where five or more wait.
def Calm(+p: Nat, +w: Nat, +g: Nat) -> Data:
  M.Both(T.Le(g, p), Either<&2, &2, T.Le(w, 4n), T.Le(g, 0n)>)

def lev(f: Fd) -> Nat:
  match f:
    case Fd{v, count, b, i, todo}:
      v

def lev_go(r: Nat, +k: Nat, +open: Bool, f: Fd) -> T.Le(lev(mfill.go(r, k, open, 1n, f)), lev(f)):
  match r f:
    case 0n Fd{+v, count, b, i, todo}:
      A.le_refl(v)
    case 1n+(+r) Fd{+v, +count, +b, +i, +todo}:
      A.le_trans(lev(mfill.go(r, k, open, 1n, mfed(Nat.is_le(1n, v) && can(open, b), k, v, 1n, count, b, i, todo))), lev(mfed(Nat.is_le(1n, v) && can(open, b), k, v, 1n, count, b, i, todo)), v,
        lev_go(r, k, open, mfed(Nat.is_le(1n, v) && can(open, b), k, v, 1n, count, b, i, todo)), lev_fed(Nat.is_le(1n, v) && can(open, b), k, v, count, b, i, todo))

def lev_fed(c: Bool, +k: Nat, v: Nat, +count: Nat, +b: Pos, +i: Nat, +todo: +List<Nat>) -> T.Le(lev(mfed(c, k, v, 1n, count, b, i, todo)), v):
  match c v:
    case True{} 0n:
      {==}
    case True{} 1n+(+v):
      %Equal.sym(Nat, Nat.sub(1n+v, 1n), v, sub_back(1n, v)) : T.Le(_, 1n+v)
      A.le_succ(v)
    case False{} +v:
      A.le_refl(v)

def lev_cap(f: Fd) -> T.Le(lev(mcap(1n, f)), lev(f)):
  match f:
    case Fd{+v, count, b, i, todo}:
      F.min_le_l(v, 5n)

def lev_fill(+k: Nat, +open: Bool, +num: Nat, +w: Nat, +bb: Pos, +i: Nat, +todo: +List<Nat>) -> T.Le(lev(mfill(k, open, num, 1n, w, bb, i, todo)), Nat.add(num, w)):
  A.le_trans(lev(mfill(k, open, num, 1n, w, bb, i, todo)), lev(mfill.go(6n, k, open, 1n, Fd{Nat.add(num, w), 0n, bb, i, todo})), Nat.add(num, w), lev_cap(mfill.go(6n, k, open, 1n, Fd{Nat.add(num, w), 0n, bb, i, todo})),
    lev_go(6n, k, open, Fd{Nat.add(num, w), 0n, bb, i, todo}))

def low_full(b: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +e: T.Le(5n, v), +hn: T.Le(n, p), +calm: Calm(p, w, g), +up: T.Le(v, Nat.add(M.ones(b), w))) -> T.Le(S.owed(False{}, R.Rate{n, p}, b, g), p):
  match b:
    case True{}:
      (+gp, z) = calm
      low_sub(Nat.is_le(1n+p, Nat.add(n, g)), n, p, g, {==}, hn, gp)
    case False{}:
      (gp, z) = calm
      match z:
        case Inl{+z}:
          is_clash(T.Le(Nat.add(n, g), p), @lin{5 <= 4 ;; V: v ;; W: w ;; 5 <= V := e ;; V <= W := up ;; W <= 4 := z}@)
        case Inr{+z}:
          @lin{N + G <= P ;; N: n ;; G: g ;; P: p ;; N <= P := hn ;; G <= 0 := z}@

# v: the items that wait after the tick; an item more came at most.
def low_owed(c: Bool, b: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +e: {Nat.is_le(5n, v) == c : Bool}, +hn: T.Le(n, p), +calm: Calm(p, w, g), +up: T.Le(v, Nat.add(M.ones(b), w)), +ok: T.Le(S.owed(c, R.Rate{n, p}, b, g), p)) ->
    T.Le(S.owed(False{}, R.Rate{n, p}, b, g), p):
  match c:
    case False{}:
      ok
    case True{}:
      low_full(b, n, p, g, w, v, e, hn, calm, up)

def low_sub(c: Bool, +n: Nat, +p: Nat, +g: Nat, +e: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}, +hn: T.Le(n, p), +gp: T.Le(g, p)) -> T.Le(Nat.sub(Nat.add(n, g), 1n+p), p):
  match c:
    case True{}:
      @lin{O <= P ;; O: Nat.sub(Nat.add(n, g), 1n+p) ;; N: n ;; G: g ;; P: p ;; (1 + P) + O <= N + G := A.le_of_eq(Nat.add(1n+p, Nat.sub(Nat.add(n, g), 1n+p)), Nat.add(n, g), A.add_sub_of_le(1n+p, Nat.add(n, g), e)) ;; N <= P := hn ;; G <= P := gp}@
    case False{}:
      %Equal.sym(Nat, Nat.sub(Nat.add(n, g), 1n+p), 0n, S.sub_none(Nat.add(n, g), 1n+p, e)) : T.Le(_, p)
      A.zero_le(p)

def calm_on(c: Bool, +n: Nat, +p: Nat, +b: Bool, +g: Nat, +v: Nat, +e: {Nat.is_le(5n, v) == c : Bool}, +ok: T.Le(S.owed(c, R.Rate{n, p}, b, g), p)) -> Calm(p, v, S.owed(c, R.Rate{n, p}, b, g)):
  match c:
    case True{}:
      (ok, Inr{{==}})
    case False{}:
      (ok, Inl{@lin{V <= 4 ;; V: v ;; 1 + V <= 5 := A.succ_le_of_lt(v, 5n, A.lt_of_le_false(5n, v, e))}@})

# ---- The feed's law for any arrivals ----

# b: whether an item comes. w, o: what waits and what is owed before.
def feed_any(+m: Nat, +l: Nat, +n: Nat, +p: Nat, +b: Bool, +o: Nat, +w: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +bb: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +hn: T.Le(n, p), +calm: Calm(p, w, o), +hl: T.Le(l, Nat.mul(2n, m)),
  +ok: T.Le(due_of(lev(mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo)), n, p, b, o), p), +use: T.Le(Nat.mul(l, 1n+p), Nat.mul(Nat.mul(80n, m), n)), +hc: T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, w), o))),
  +hb: Belt_f(e, bb, lo), +he: Ends(bb, lo), +hg: T.Le(g, Nat.mul(400n, m)), +kk: K_k(m, l, held_k(Nat.add(s, size(bb)), c), g, len_f(e, bb), 4n, 1n), +pk: Pick(n, p, b, o, w)) ->
    Fed_k(m, l, 1n+p, s, c, lo, stock_k(m, Nat.add(s, size(bb)), c, g), scaled(n, p, b, o, mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo))):
  (+num, +p1) = pk
  (+more, +sm) = p1
  +f = {mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo) : Fd}
  +hy = {low_owed(Nat.is_le(5n, lev(f)), b, n, p, o, w, lev(f), {==}, hn, calm, lev_fill(k, U32.is_le(M.gap(), lo), M.ones(b), w, bb, i, todo), ok) : T.Le(S.owed(False{}, R.Rate{n, p}, b, o), p)}
  %fill_scaled(k, U32.is_le(M.gap(), lo), num, n, p, b, o, w, bb, i, todo, hy, sm) : Fed_k(m, l, 1n+p, s, c, lo, stock_k(m, Nat.add(s, size(bb)), c, g), _)
  feed_k(m, l, num, 1n+p, s, c, lo, k, Nat.add(Nat.mul(1n+p, w), o), bb, i, todo, g, e, 4n, {==}, hl,
    A.le_trans(Nat.mul(l, 1n+p), Nat.mul(Nat.mul(80n, m), n), Nat.mul(Nat.mul(80n, m), num), use, mul_up(Nat.mul(80n, m), n, num, more)), hc, hb, he, hg, kk)
'''
NOTE='''# Any arrivals at an inlet of the 2x6 with two mixers: a tick of them is a tick of a steady
# rate, not below the guaranteed one, with the same items on the belt (fill_scaled, pick). So
# the law of the supply line (BlastPairLine.feed_k) holds for any arrivals: feed_any.
# Written by explore/blast/two/feed.py.'''
if __name__=='__main__':
    write('BlastPairFeed',NOTE,[('Ln','BlastPairLine'),('Two','TwoRuns')],o,[('S','AnySupply'),('F','FourRuns')])
