import Base
import ./Arith.bend as A
import ./Machine.bend as M

# Boolean equality on the values a belt table holds, and proofs that it is
# sound: a table checked once by evaluation then gives equations.

def beq(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case _ _:
      False{}

def and_l(a: Bool, -b: Bool, e: {Bool.and(a, b) == True{} : Bool}) -> {a == True{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      e

def and_r(a: Bool, -b: Bool, e: {Bool.and(a, b) == True{} : Bool}) -> {b == True{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd({b == True{} : Bool}, A.false_true(e))

def weq(n: Nat, a: Word(n), b: Word(n)) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      match a b:
        case WCon{x, at} WCon{y, bt}:
          Bool.and(beq(x, y), weq(p, at, bt))

def weq_ok(n: Nat, a: Word(n), b: Word(n), e: {weq(n, a, b) == True{} : Bool}) -> {a == b : Word(n)}:
  match n:
    case 0n:
      match a b:
        case WNil{} WNil{}:
          {==}
    case 1n+p:
      match a b:
        case WCon{True{}, at} WCon{True{}, bt}:
          Equal.cong(Word(p), Word(1n+p), z => WCon{True{}, z}, at, bt, weq_ok(p, at, bt, e))
        case WCon{False{}, at} WCon{False{}, bt}:
          Equal.cong(Word(p), Word(1n+p), z => WCon{False{}, z}, at, bt, weq_ok(p, at, bt, e))
        case WCon{True{}, at} WCon{False{}, bt}:
          Empty.absurd({WCon{True{}, at} == WCon{False{}, bt} : Word(1n+p)}, A.false_true(e))
        case WCon{False{}, at} WCon{True{}, bt}:
          Empty.absurd({WCon{False{}, at} == WCon{True{}, bt} : Word(1n+p)}, A.false_true(e))

def ueq(a: U32, b: U32) -> Bool:
  match a b:
    case U32{x} U32{y}:
      weq(32n, x, y)

def ueq_ok(a: U32, b: U32, e: {ueq(a, b) == True{} : Bool}) -> {a == b : U32}:
  match a b:
    case U32{x} U32{y}:
      Equal.cong(Word(32n), U32, z => U32{z}, x, y, weq_ok(32n, x, y, e))

