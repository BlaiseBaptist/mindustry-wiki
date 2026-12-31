import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorRoom.bend as R
import ./FloorSlope.bend as Sl
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T

# HOW MANY TILES A PRINT NEEDS, by the kind of machine. Written by
# explore/floor/recipes.py. NAME_limit(m): for a copy that must do the work of m
# machines; the recipes' own files prove that. Up to the last of the rows it comes
# from a scan of all boxes, then from FloorSlope.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- The limits rise from the first on ----

def quarters_rise(+m: Nat, +s: Nat, +e: Nat) -> Le(Sl.quarters(2n, s, e), Sl.quarters(2n+m, s, e)):
  +c = {1n+Nat.mul(4n, Nat.mul(s, s)) : Nat}
  A.add_le_add_r(Nat.mul(2n, c), Nat.mul(2n+m, c), Nat.mul(4n, e), A.mul_le_mul_r(2n, 2n+m, c, A.zero_le(m)))

def right_max(a: Nat, b: Nat) -> Le(b, Nat.max(a, b)):
  match a b:
    case 0n +b:
      A.le_refl(b)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      right_max(p, q)

def rises(m: Nat, +rows: +List<Nat>, +u: Nat, +power: Bool, +c: Le(Ta.limit(rows, u, power, 1n), F.ceil(Sl.quarters(2n, 1n+u, R.bit(power)), 3n))) -> Le(Ta.limit(rows, u, power, 1n), Ta.limit(rows, u, power, 1n+m)):
  match m:
    case 0n:
      A.le_refl(Ta.limit(rows, u, power, 1n))
    case 1n++p:
      +x = {Sl.quarters(2n, 1n+u, R.bit(power)) : Nat}
      +y = {Sl.quarters(2n+p, 1n+u, R.bit(power)) : Nat}
      A.le_trans(Ta.limit(rows, u, power, 1n), F.ceil(x, 3n), Ta.limit(rows, u, power, 2n+p), c,
        A.le_trans(F.ceil(x, 3n), F.ceil(y, 3n), Ta.limit(rows, u, power, 2n+p),
          F.ceil_least(x, 3n, F.ceil(y, 3n), A.le_trans(x, y, Nat.mul(F.ceil(y, 3n), 4n), quarters_rise(p, 1n+u, R.bit(power)), F.ceil_enough(y, 3n))),
          right_max(Ta.row(rows, 2n+p), F.ceil(y, 3n))))

# ---- A scan, row by row ----

def row_add(+a: Nat, +r: +List<Nat>, +j: T.Job, +i: Nat, c: T.Clean(j, i, a), s: Yes(Ta.scanned(r, j, 1n+i))) -> Yes(Ta.scanned(a <> r, j, i)):
  R.and_i(T.shut_all(a, a, j, i, a), Ta.scanned(r, j, 1n+i), c, s)

# The same for the widths of one row: too much for the kernel in one piece.
def width_add(+p: Nat, +j: T.Job, +i: Nat, +a: Nat, c: Yes(T.shut_row(a, 1n+p, j, i, a)), s: Yes(T.shut_all(p, a, j, i, a))) -> Yes(T.shut_all(1n+p, a, j, i, a)):
  R.and_i(T.shut_row(a, 1n+p, j, i, a), T.shut_all(p, a, j, i, a), c, s)

def no_row(+j: T.Job, +i: Nat) -> Yes(Ta.scanned(Nil{}, j, i)):
  {==}
