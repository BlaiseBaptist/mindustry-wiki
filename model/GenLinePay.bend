import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Subtraction and the larger of two, and how a debt falls: for GenLineBank and GenLineServe. Nothing here is about real blocks.

# A tick for a debt: k less, but not under rest.
def fall(+k: Nat, +rest: Nat, +debt: Nat) -> Nat:
  Nat.max(rest, Nat.sub(debt, k))

# ---- Subtraction and the larger of two ----

def le_max_a(a: Nat, b: Nat) -> T.Le(a, Nat.max(a, b)):
  match a b:
    case 0n +b:
      A.zero_le(b)
    case 1n+ +p 0n:
      A.le_refl(1n+p)
    case 1n+p 1n+r:
      le_max_a(p, r)

def le_max_b(a: Nat, b: Nat) -> T.Le(b, Nat.max(a, b)):
  match a b:
    case 0n +b:
      A.le_refl(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+r:
      le_max_b(p, r)

def max_le(a: Nat, b: Nat, c: Nat, x: T.Le(a, c), y: T.Le(b, c)) -> T.Le(Nat.max(a, b), c):
  match a b c:
    case 0n b c:
      y
    case 1n+p 0n c:
      x
    case 1n+p 1n+r 0n:
      x
    case 1n+p 1n+r 1n+s:
      max_le(p, r, s, x, y)

def sub_zero(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_most(k: Nat, a: Nat) -> T.Le(a, Nat.add(Nat.sub(a, k), k)):
  match k a:
    case 0n +a:
      %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : T.Le(a, Nat.add(_, 0n))
      A.le_add_r(a, 0n)
    case 1n+ +p 0n:
      {==}
    case 1n+ +p 1n+ +r:
      %Equal.sym(Nat, Nat.add(Nat.sub(r, p), 1n+p), 1n+Nat.add(Nat.sub(r, p), p), A.add_succ(Nat.sub(r, p), p)) : T.Le(1n+r, _)
      sub_most(p, r)

def sub_low(k: Nat, a: Nat, +b: Nat, h: T.Le(a, Nat.add(b, k))) -> T.Le(Nat.sub(a, k), b):
  match k a:
    case 0n +a:
      %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : T.Le(_, b)
      %A.add_zero(b) : T.Le(a, _)
      h
    case 1n+p 0n:
      A.zero_le(b)
    case 1n+ +p 1n+ +r:
      sub_low(p, r, b, (%A.add_succ(b, p) : T.Le(1n+r, _)
        h))

def back_low(lag: Nat, top: Nat, h: T.Le(lag, top)) -> T.Le(Nat.add(Nat.sub(top, lag), lag), top):
  match lag top:
    case 0n +top:
      %Equal.sym(Nat, Nat.sub(top, 0n), top, sub_zero(top)) : T.Le(Nat.add(_, 0n), top)
      %Equal.sym(Nat, Nat.add(top, 0n), top, A.add_zero(top)) : T.Le(_, top)
      A.le_refl(top)
    case 1n+p 0n:
      h
    case 1n+ +p 1n+ +r:
      %Equal.sym(Nat, Nat.add(Nat.sub(r, p), 1n+p), 1n+Nat.add(Nat.sub(r, p), p), A.add_succ(Nat.sub(r, p), p)) : T.Le(_, 1n+r)
      back_low(p, r, h)
