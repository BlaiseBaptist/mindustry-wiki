import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# A belt that hands its items to something that isn't a belt: the titanium belts
# outside that bring the items of a print, and the conveyor outside that takes
# what it makes. Every state such a belt can be in is in a list, with the number of
# visits until it takes another item from behind (for the conveyor: until it is empty). The kernel checks that nothing
# that can happen to the belt leads out of the list (`closed`).
# Written by explore/pyratite/gen_belt.py from explore/pyratite/belt.bend.

# The places of the items, front first. They are all of one kind.
type Pos is Data:
  P0{}
  P1{p: U32}
  P2{p: U32, q: U32}
  P3{p: U32, q: U32, r: U32}

# low: the place of the last item at the last visit. wait: see above. Then the
# places in the list of what comes next: after a visit at which the front item
# leaves if it can, after one at which it doesn't, and when an item comes.
type Row is Data:
  Row{pos: Pos, low: U32, wait: Nat, go: Nat, held: Nat, more: Nat}

def load(+i: Nat, b: Pos) -> G.Load:
  match b:
    case P0{}:
      G.Empty{}
    case P1{p}:
      G.One{i, p}
    case P2{p, q}:
      G.Two{i, p, i, q}
    case P3{p, q, r}:
      G.Three{i, p, i, q, i, r}

def count(b: Pos) -> Nat:
  match b:
    case P0{}:
      0n
    case P1{p}:
      1n
    case P2{p, q}:
      2n
    case P3{p, q, r}:
      3n

def push(b: Pos) -> Pos:
  match b:
    case P0{}:
      P1{0}
    case P1{p}:
      P2{p, 0}
    case P2{p, q}:
      P3{p, q, 0}
    case P3{p, q, r}:
      P3{p, q, r}

# ---- A visit ----

# The belt after a visit, and whether an item left.
type Slid is Data:
  Slid{pos: Pos, low: U32, gone: Bool}

def head(b: Pos, speed: U32) -> U32:
  match b:
    case P0{}:
      0
    case P1{p}:
      M.lead(p, speed, M.one())
    case P2{p, q}:
      M.lead(p, speed, M.one())
    case P3{p, q, r}:
      M.lead(p, speed, M.one())

# The front item is at the end of the belt when it has moved.
def at_end(b: Pos, speed: U32) -> Bool:
  U32.is_le(M.one(), head(b, speed))

# The next item, one visit later: it isn't there yet.
def second(b: Pos, speed: U32) -> U32:
  match b:
    case P0{}:
      0
    case P1{p}:
      0
    case P2{p, q}:
      M.lead(q, speed, M.one())
    case P3{p, q, r}:
      M.lead(q, speed, M.one())

def two(+p: U32, +q: U32) -> Slid:
  Slid{P2{p, q}, M.lower(p, q), False{}}

def three(+p: U32, +q: U32, +r: U32) -> Slid:
  Slid{P3{p, q, r}, M.lower(M.lower(p, q), r), False{}}

def one(+q: U32) -> Slid:
  Slid{P1{q}, q, True{}}

def duo(+q: U32, +r: U32) -> Slid:
  Slid{P2{q, r}, M.lower(q, r), True{}}

# The front item stays on the belt.
def stay(b: Pos, +speed: U32) -> Slid:
  match b:
    case P0{}:
      Slid{P0{}, M.one(), False{}}
    case P1{p}:
      +p1 = M.lead(p, speed, M.one())
      Slid{P1{p1}, p1, False{}}
    case P2{p, q}:
      +p1 = M.lead(p, speed, M.one())
      two(p1, M.follow(q, p1, speed, M.one()))
    case P3{p, q, r}:
      +p1 = M.lead(p, speed, M.one())
      +q1 = M.follow(q, p1, speed, M.one())
      three(p1, q1, M.follow(r, q1, speed, M.one()))

# The front item leaves.
def pass(b: Pos, +speed: U32) -> Slid:
  match b:
    case P0{}:
      Slid{P0{}, M.one(), False{}}
    case P1{p}:
      Slid{P0{}, M.one(), True{}}
    case P2{p, q}:
      one(M.lead(q, speed, M.one()))
    case P3{p, q, r}:
      +q1 = M.lead(q, speed, M.one())
      duo(q1, M.follow(r, q1, speed, M.one()))

# ---- The lists ----

def same(a: Pos, b: Pos) -> Bool:
  match a b:
    case P0{} P0{}:
      True{}
    case P1{p} P1{x}:
      U32.is_eq(p, x)
    case P2{p, q} P2{x, y}:
      U32.is_eq(p, x) && U32.is_eq(q, y)
    case P3{p, q, r} P3{x, y, z}:
      U32.is_eq(p, x) && (U32.is_eq(q, y) && U32.is_eq(r, z))
    case _ _:
      False{}

def is_row(r: Maybe<&2, Row>, b: Pos, low: U32) -> Bool:
  match r:
    case None{}:
      False{}
    case Some{Row{pos, l, n, x, y, z}}:
      U32.is_eq(l, low) && same(pos, b)

# The state at place i of the list.
def at(rs: +List<Row>, i: Nat, b: Pos, low: U32) -> Bool:
  is_row(List.get(&2, Row, rs, i), b, low)

def wait_in(r: Maybe<&2, Row>) -> Nat:
  match r:
    case None{}:
      0n
    case Some{Row{pos, l, n, x, y, z}}:
      n

def wait(rs: +List<Row>, i: Nat) -> Nat:
  wait_in(List.get(&2, Row, rs, i))

def slid_at(s: Slid, +rs: +List<Row>, +i: Nat, most: Nat) -> Bool:
  match s:
    case Slid{b, low, gone}:
      at(rs, i, b, low) && Nat.is_le(wait(rs, i), most)

def takes(b: Pos, low: U32) -> Bool:
  Nat.is_lt(count(b), 3n) && U32.is_le(M.gap(), low)

# An item may come: always if the belt takes it, or only onto an empty belt.
def comes(b: Pos, jam: Bool) -> Bool:
  jam || Nat.is_eq(count(b), 0n)

def imp(a: Bool, b: Bool) -> Bool:
  Bool.not(a) || b

# What is checked of a row. most: no wait is longer. jam: the front
# item may be refused, and items may come close behind each other.
def fine(r: Row, +rs: +List<Row>, +speed: U32, +most: Nat, +jam: Bool) -> Bool:
  match r:
    case Row{+b, +low, +n, +x, +y, +z}:
      (takes(b, low) || Nat.is_lt(0n, n)) &&
        (imp(takes(b, low) && comes(b, jam), at(rs, z, push(b), low) && Nat.is_le(wait(rs, z), most)) &&
          (Nat.is_le(n, most) &&
            (Bool.not(U32.is_le(M.one(), second(b, speed))) &&
              (imp(at_end(b, speed), slid_at(pass(b, speed), rs, x, Nat.sub(n, 1n))) &&
                (imp(Bool.not(at_end(b, speed)), slid_at(stay(b, speed), rs, x, Nat.sub(n, 1n))) &&
                  imp(jam, slid_at(stay(b, speed), rs, y, most)))))))

def all_fine(xs: +List<Row>, +rs: +List<Row>, +speed: U32, +most: Nat, +jam: Bool) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      fine(r, rs, speed, most, jam) && all_fine(rest, rs, speed, most, jam)

# The titanium belts that bring the items.
def ins() -> +List<Row>:
  [ROWS_IN]

# The conveyor that takes the product. Nothing stands in its way.
def outs() -> +List<Row>:
  [ROWS_OUT]

def ins_closed() -> M.Yes(all_fine(ins(), ins(), 43003360, MOST_INn, True{})):
  {==}

def outs_closed() -> M.Yes(all_fine(outs(), outs(), 18790482, MOST_OUTn, False{})):
  {==}
