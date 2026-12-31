import Base
import ./Arith.bend as A
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Machine.bend as M
import ./PulvDryRow.bend as W

# FOUR MACHINES IN A ROW OF SEVEN. If four of the seven places hold a machine
# beside a carrying block and some place holds neither, then there are two
# carrying blocks, far from each other, with two machines each (two_hubs). A table
# over the 2187 ways to fill the row. Written from dryTable.src with pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

type Vec is Data:
  Vec{a: W.Class, b: W.Class, c: W.Class, d: W.Class, e: W.Class, f: W.Class, g: W.Class}

def at(v: Vec, o: Nat) -> W.Class:
  match v:
    case Vec{a, b, c, d, e, f, g}:
      match o:
        case 0n:
          a
        case 1n:
          b
        case 2n:
          c
        case 3n:
          d
        case 4n:
          e
        case 5n:
          f
        case 6n:
          g
        case 7n+p:
          W.Non{}

def is_mac(k: W.Class) -> Bool:
  match k:
    case W.Mac{}:
      True{}
    case o:
      False{}

def is_car(k: W.Class) -> Bool:
  match k:
    case W.Car{}:
      True{}
    case o:
      False{}

def under(+v: Vec, o: Nat) -> Bool:
  match o:
    case 0n:
      False{}
    case 1n+p:
      is_car(at(v, p))

# A machine at o with a carrying block beside it.
def fed(+v: Vec, +o: Nat) -> Bool:
  Bool.and(is_mac(at(v, o)), Bool.or(is_car(at(v, 1n+o)), under(v, o)))

# A machine at o that isn't beside h.
def apart(+v: Vec, +h: Nat, +o: Nat) -> Bool:
  Bool.and(is_mac(at(v, o)), Bool.not(W.nigh(o, h)))

# What is asked of the places: Af: fed; Ar: a machine not beside h.
type Look is Data:
  Af{}
  Ar{h: Nat}

def sees(l: Look, +v: Vec, +o: Nat) -> Bool:
  match l:
    case Af{}:
      fed(v, o)
    case Ar{h}:
      apart(v, h, o)

def total(n: Nat, +l: Look, +v: Vec) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++m:
      Nat.add(R.bit(sees(l, v, m)), total(m, l, v))

# No carrying block at a place below n but h and a.
def only(n: Nat, +v: Vec, +h: Nat, +a: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(Bool.or(Bool.not(is_car(at(v, m))), Bool.or(Nat.is_eq(m, h), Nat.is_eq(m, a))), only(m, v, h, a))

# Carrying blocks at 1 + h and at a, two machines beside the first, two more elsewhere.
def hub(+v: Vec, +h: Nat, +a: Nat) -> Bool:
  Bool.and(Bool.and(is_car(at(v, 1n+h)), is_car(at(v, a))), Bool.and(Bool.and(is_mac(at(v, h)), is_mac(at(v, 2n+h))), Bool.and(only(7n, v, 1n+h, a), Nat.is_le(total(7n, Ar{1n+h}, v), 2n))))

def two(+v: Vec) -> Bool:
  Bool.or(Bool.and(hub(v, 0n, 4n), hub(v, 3n, 1n)), Bool.or(Bool.and(hub(v, 1n, 5n), hub(v, 4n, 2n)), Bool.and(hub(v, 0n, 5n), hub(v, 4n, 1n))))

def gap(n: Nat, +v: Vec) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n++m:
      Bool.or(W.is_non(at(v, m)), gap(m, v))

def fine(+v: Vec) -> Bool:
  Bool.or(Bool.not(Bool.and(Nat.is_le(4n, total(7n, Af{}, v)), gap(7n, v))), two(v))

def fine7(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, +e: W.Class, +f: W.Class) -> Bool:
  Bool.and(fine(Vec{a, b, c, d, e, f, W.Mac{}}), Bool.and(fine(Vec{a, b, c, d, e, f, W.Car{}}), fine(Vec{a, b, c, d, e, f, W.Non{}})))

def fine6(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, +e: W.Class) -> Bool:
  Bool.and(fine7(a, b, c, d, e, W.Mac{}), Bool.and(fine7(a, b, c, d, e, W.Car{}), fine7(a, b, c, d, e, W.Non{})))

def fine5(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class) -> Bool:
  Bool.and(fine6(a, b, c, d, W.Mac{}), Bool.and(fine6(a, b, c, d, W.Car{}), fine6(a, b, c, d, W.Non{})))

def fine4(+a: W.Class, +b: W.Class, +c: W.Class) -> Bool:
  Bool.and(fine5(a, b, c, W.Mac{}), Bool.and(fine5(a, b, c, W.Car{}), fine5(a, b, c, W.Non{})))

def fine3(+a: W.Class, +b: W.Class) -> Bool:
  Bool.and(fine4(a, b, W.Mac{}), Bool.and(fine4(a, b, W.Car{}), fine4(a, b, W.Non{})))

def all_Mac_Mac() -> Yes(fine3(W.Mac{}, W.Mac{})):
  {==}

def all_Mac_Car() -> Yes(fine3(W.Mac{}, W.Car{})):
  {==}

def all_Mac_Non() -> Yes(fine3(W.Mac{}, W.Non{})):
  {==}

def all_Car_Mac() -> Yes(fine3(W.Car{}, W.Mac{})):
  {==}

def all_Car_Car() -> Yes(fine3(W.Car{}, W.Car{})):
  {==}

def all_Car_Non() -> Yes(fine3(W.Car{}, W.Non{})):
  {==}

def all_Non_Mac() -> Yes(fine3(W.Non{}, W.Mac{})):
  {==}

def all_Non_Car() -> Yes(fine3(W.Non{}, W.Car{})):
  {==}

def all_Non_Non() -> Yes(fine3(W.Non{}, W.Non{})):
  {==}

def pick4(+a: W.Class, +b: W.Class, c: W.Class, x: Yes(fine4(a, b, W.Mac{})), y: Yes(fine4(a, b, W.Car{})), z: Yes(fine4(a, b, W.Non{}))) -> Yes(fine4(a, b, c)):
  match c:
    case W.Mac{}:
      x
    case W.Car{}:
      y
    case W.Non{}:
      z

def pick5(+a: W.Class, +b: W.Class, +c: W.Class, d: W.Class, x: Yes(fine5(a, b, c, W.Mac{})), y: Yes(fine5(a, b, c, W.Car{})), z: Yes(fine5(a, b, c, W.Non{}))) -> Yes(fine5(a, b, c, d)):
  match d:
    case W.Mac{}:
      x
    case W.Car{}:
      y
    case W.Non{}:
      z

def pick6(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, e: W.Class, x: Yes(fine6(a, b, c, d, W.Mac{})), y: Yes(fine6(a, b, c, d, W.Car{})), z: Yes(fine6(a, b, c, d, W.Non{}))) -> Yes(fine6(a, b, c, d, e)):
  match e:
    case W.Mac{}:
      x
    case W.Car{}:
      y
    case W.Non{}:
      z

def pick7(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, +e: W.Class, f: W.Class, x: Yes(fine7(a, b, c, d, e, W.Mac{})), y: Yes(fine7(a, b, c, d, e, W.Car{})), z: Yes(fine7(a, b, c, d, e, W.Non{}))) -> Yes(fine7(a, b, c, d, e, f)):
  match f:
    case W.Mac{}:
      x
    case W.Car{}:
      y
    case W.Non{}:
      z

def pick8(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, +e: W.Class, +f: W.Class, g: W.Class, x: Yes(fine(Vec{a, b, c, d, e, f, W.Mac{}})), y: Yes(fine(Vec{a, b, c, d, e, f, W.Car{}})), z: Yes(fine(Vec{a, b, c, d, e, f, W.Non{}}))) -> Yes(fine(Vec{a, b, c, d, e, f, g})):
  match g:
    case W.Mac{}:
      x
    case W.Car{}:
      y
    case W.Non{}:
      z

def start(a: W.Class, b: W.Class) -> Yes(fine3(a, b)):
  match a b:
    case W.Mac{} W.Mac{}:
      all_Mac_Mac()
    case W.Mac{} W.Car{}:
      all_Mac_Car()
    case W.Mac{} W.Non{}:
      all_Mac_Non()
    case W.Car{} W.Mac{}:
      all_Car_Mac()
    case W.Car{} W.Car{}:
      all_Car_Car()
    case W.Car{} W.Non{}:
      all_Car_Non()
    case W.Non{} W.Mac{}:
      all_Non_Mac()
    case W.Non{} W.Car{}:
      all_Non_Car()
    case W.Non{} W.Non{}:
      all_Non_Non()

def step4(+a: W.Class, +b: W.Class, c: W.Class, +y: Yes(fine3(a, b))) -> Yes(fine4(a, b, c)):
  +x1 = {fine4(a, b, W.Mac{}) : Bool}
  +x2 = {fine4(a, b, W.Car{}) : Bool}
  +x3 = {fine4(a, b, W.Non{}) : Bool}
  pick4(a, b, c, R.and_l(x1, Bool.and(x2, x3), y), R.and_l(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)), R.and_r(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)))

def step5(+a: W.Class, +b: W.Class, +c: W.Class, d: W.Class, +y: Yes(fine4(a, b, c))) -> Yes(fine5(a, b, c, d)):
  +x1 = {fine5(a, b, c, W.Mac{}) : Bool}
  +x2 = {fine5(a, b, c, W.Car{}) : Bool}
  +x3 = {fine5(a, b, c, W.Non{}) : Bool}
  pick5(a, b, c, d, R.and_l(x1, Bool.and(x2, x3), y), R.and_l(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)), R.and_r(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)))

def step6(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, e: W.Class, +y: Yes(fine5(a, b, c, d))) -> Yes(fine6(a, b, c, d, e)):
  +x1 = {fine6(a, b, c, d, W.Mac{}) : Bool}
  +x2 = {fine6(a, b, c, d, W.Car{}) : Bool}
  +x3 = {fine6(a, b, c, d, W.Non{}) : Bool}
  pick6(a, b, c, d, e, R.and_l(x1, Bool.and(x2, x3), y), R.and_l(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)), R.and_r(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)))

def step7(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, +e: W.Class, f: W.Class, +y: Yes(fine6(a, b, c, d, e))) -> Yes(fine7(a, b, c, d, e, f)):
  +x1 = {fine7(a, b, c, d, e, W.Mac{}) : Bool}
  +x2 = {fine7(a, b, c, d, e, W.Car{}) : Bool}
  +x3 = {fine7(a, b, c, d, e, W.Non{}) : Bool}
  pick7(a, b, c, d, e, f, R.and_l(x1, Bool.and(x2, x3), y), R.and_l(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)), R.and_r(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)))

def last(+a: W.Class, +b: W.Class, +c: W.Class, +d: W.Class, +e: W.Class, +f: W.Class, g: W.Class, +y: Yes(fine7(a, b, c, d, e, f))) -> Yes(fine(Vec{a, b, c, d, e, f, g})):
  +x1 = {fine(Vec{a, b, c, d, e, f, W.Mac{}}) : Bool}
  +x2 = {fine(Vec{a, b, c, d, e, f, W.Car{}}) : Bool}
  +x3 = {fine(Vec{a, b, c, d, e, f, W.Non{}}) : Bool}
  pick8(a, b, c, d, e, f, g, R.and_l(x1, Bool.and(x2, x3), y), R.and_l(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)), R.and_r(x2, x3, R.and_r(x1, Bool.and(x2, x3), y)))

law two_hubs:
  for v: Vec
  for m: Yes(Nat.is_le(4n, total(7n, Af{}, v)))
  for o: Yes(gap(7n, v))
  Yes(two(v))

def two_hubs(v, m, o):
  match v:
    case Vec{+a, +b, +c, +d, +e, +f, +g}:
      +w = {Vec{a, b, c, d, e, f, g} : Vec}
      +p = {Bool.and(Nat.is_le(4n, total(7n, Af{}, w)), gap(7n, w)) : Bool}
      T.or_no(Bool.not(p), two(w), last(a, b, c, d, e, f, g, step7(a, b, c, d, e, f, step6(a, b, c, d, e, step5(a, b, c, d, step4(a, b, c, start(a, b)))))),
        T.twice_not(p, R.and_i(Nat.is_le(4n, total(7n, Af{}, w)), gap(7n, w), m, o)))
