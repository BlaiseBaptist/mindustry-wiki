import Base
import ../../model/Machine.bend as M
import ../../model/NodeCell.bend as N
import ../../model/SharedSize.bend as S

# Which columns of the three strips (four smelters in 11 x 2, SharedSize.left_22) can hold the node of which smelter.
# Row 1 and row 2 of a column do the same. Drawings mirrored or turned are the same up to the order.

def reach(cs: +List<S.Cell>, +v: S.Cell, +w: S.Cell) -> +List<Nat>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      Nat.add(M.ones(N.near(v, c)), M.ones(N.near(w, c))) <> reach(r, v, w)

def col(cs: +List<S.Cell>, +i: Nat) -> +List<Nat>:
  reach(cs, S.Cell{i, 1n}, S.Cell{i, 2n})

def a() -> +List<S.Cell>:
  [S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}]

def b() -> +List<S.Cell>:
  [S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{10n, 1n}]

def c() -> +List<S.Cell>:
  [S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{10n, 1n}]

def a_3() -> {col(a(), 3n) == [2n, 2n, 2n, 2n] : +List<Nat>}:
  {==}

def a_8() -> {col(a(), 8n) == [2n, 2n, 2n, 2n] : +List<Nat>}:
  {==}

def a_11() -> {col(a(), 11n) == [0n, 2n, 2n, 2n] : +List<Nat>}:
  {==}

def b_3() -> {col(b(), 3n) == [2n, 2n, 2n, 0n] : +List<Nat>}:
  {==}

def b_8() -> {col(b(), 8n) == [2n, 2n, 2n, 2n] : +List<Nat>}:
  {==}

def b_9() -> {col(b(), 9n) == [0n, 2n, 2n, 2n] : +List<Nat>}:
  {==}

def c_3() -> {col(c(), 3n) == [2n, 2n, 2n, 0n] : +List<Nat>}:
  {==}

def c_6() -> {col(c(), 6n) == [2n, 2n, 2n, 2n] : +List<Nat>}:
  {==}

def c_9() -> {col(c(), 9n) == [0n, 2n, 2n, 2n] : +List<Nat>}:
  {==}
