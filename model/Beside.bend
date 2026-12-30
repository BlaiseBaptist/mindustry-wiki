import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./SharedSize.bend as S

# Two tiles that lie side by side touch: a block of size one and the block in the next cell, and a
# block of size one on the ring round a smelter and that smelter.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def side_touched(m: Maybe<&2, Game.Rot>, +h: Yes(B.is_side(m))) -> Yes(W.touched(m)):
  match m:
    case None{}:
      h
    case Some{d}:
      {==}

def plus1(+z: Nat) -> {1n+z == Nat.add(z, 1n) : Nat}:
  A.add_comm(1n, z)

def plus2(+z: Nat) -> {2n+z == Nat.add(z, 2n) : Nat}:
  A.add_comm(2n, z)

# n is the size of the second block, the first has size one.
def meet(+n: Nat, +x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Maybe<&2, Game.Rot>:
  M.toward((Nat.is_lt(y, Nat.add(n, v)) && Nat.is_lt(v, 1n+y)) && Nat.is_eq(u, 1n+x), (Nat.is_lt(x, Nat.add(n, u)) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(v, 1n+y),
    (Nat.is_lt(y, Nat.add(n, v)) && Nat.is_lt(v, 1n+y)) && Nat.is_eq(Nat.add(n, u), x), (Nat.is_lt(x, Nat.add(n, u)) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(Nat.add(n, v), y))

def meet_is(+n: Nat, +b: B.Block, +c: B.Block, +x: Nat, +y: Nat, +u: Nat, +v: Nat, r1: Game.Rot, i1: Maybe<&2, M.Item>, t1: Maybe<&2, Game.Link>, l1: +List<Game.Link>, r2: Game.Rot, i2: Maybe<&2, M.Item>, t2: Maybe<&2, Game.Link>, l2: +List<Game.Link>,
    +sb: {B.size(b) == 1n : Nat}, +sc: {B.size(c) == n : Nat}, +h: Yes(B.is_side(meet(n, x, y, u, v)))) -> Yes(B.is_side(B.touching(B.Tile{b, x, y, r1, i1, t1, l1}, B.Tile{c, u, v, r2, i2, t2, l2}))):
  %Equal.sym(Nat, B.size(b), 1n, sb) : Yes(B.is_side(M.toward((Nat.is_lt(y, Nat.add(v, B.size(c))) && Nat.is_lt(v, Nat.add(y, _))) && Nat.is_eq(u, Nat.add(x, _)), (Nat.is_lt(x, Nat.add(u, B.size(c))) && Nat.is_lt(u, Nat.add(x, _))) && Nat.is_eq(v, Nat.add(y, _)),
    (Nat.is_lt(y, Nat.add(v, B.size(c))) && Nat.is_lt(v, Nat.add(y, _))) && Nat.is_eq(Nat.add(u, B.size(c)), x), (Nat.is_lt(x, Nat.add(u, B.size(c))) && Nat.is_lt(u, Nat.add(x, _))) && Nat.is_eq(Nat.add(v, B.size(c)), y))))
  %Equal.sym(Nat, B.size(c), n, sc) : Yes(B.is_side(M.toward((Nat.is_lt(y, Nat.add(v, _)) && Nat.is_lt(v, Nat.add(y, 1n))) && Nat.is_eq(u, Nat.add(x, 1n)), (Nat.is_lt(x, Nat.add(u, _)) && Nat.is_lt(u, Nat.add(x, 1n))) && Nat.is_eq(v, Nat.add(y, 1n)),
    (Nat.is_lt(y, Nat.add(v, _)) && Nat.is_lt(v, Nat.add(y, 1n))) && Nat.is_eq(Nat.add(u, _), x), (Nat.is_lt(x, Nat.add(u, _)) && Nat.is_lt(u, Nat.add(x, 1n))) && Nat.is_eq(Nat.add(v, _), y))))
  %plus1(x) : Yes(B.is_side(M.toward((Nat.is_lt(y, Nat.add(v, n)) && Nat.is_lt(v, Nat.add(y, 1n))) && Nat.is_eq(u, _), (Nat.is_lt(x, Nat.add(u, n)) && Nat.is_lt(u, _)) && Nat.is_eq(v, Nat.add(y, 1n)),
    (Nat.is_lt(y, Nat.add(v, n)) && Nat.is_lt(v, Nat.add(y, 1n))) && Nat.is_eq(Nat.add(u, n), x), (Nat.is_lt(x, Nat.add(u, n)) && Nat.is_lt(u, _)) && Nat.is_eq(Nat.add(v, n), y))))
  %plus1(y) : Yes(B.is_side(M.toward((Nat.is_lt(y, Nat.add(v, n)) && Nat.is_lt(v, _)) && Nat.is_eq(u, 1n+x), (Nat.is_lt(x, Nat.add(u, n)) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(v, _),
    (Nat.is_lt(y, Nat.add(v, n)) && Nat.is_lt(v, _)) && Nat.is_eq(Nat.add(u, n), x), (Nat.is_lt(x, Nat.add(u, n)) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(Nat.add(v, n), y))))
  %A.add_comm(n, u) : Yes(B.is_side(M.toward((Nat.is_lt(y, Nat.add(v, n)) && Nat.is_lt(v, 1n+y)) && Nat.is_eq(u, 1n+x), (Nat.is_lt(x, _) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(v, 1n+y),
    (Nat.is_lt(y, Nat.add(v, n)) && Nat.is_lt(v, 1n+y)) && Nat.is_eq(_, x), (Nat.is_lt(x, _) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(Nat.add(v, n), y))))
  %A.add_comm(n, v) : Yes(B.is_side(M.toward((Nat.is_lt(y, _) && Nat.is_lt(v, 1n+y)) && Nat.is_eq(u, 1n+x), (Nat.is_lt(x, Nat.add(n, u)) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(v, 1n+y),
    (Nat.is_lt(y, _) && Nat.is_lt(v, 1n+y)) && Nat.is_eq(Nat.add(n, u), x), (Nat.is_lt(x, Nat.add(n, u)) && Nat.is_lt(u, 1n+x)) && Nat.is_eq(_, y))))
  h

def lt_two(+y: Nat) -> Yes(Nat.is_lt(y, 2n+y)):
  A.lt_trans(y, 1n+y, 2n+y, A.lt_succ(y), A.lt_succ(y))

def one_east(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(1n, a, b, 1n+a, b))):
  PF.toward_i((Nat.is_lt(b, Nat.add(1n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(1n+a, 1n+a), (Nat.is_lt(a, Nat.add(1n, 1n+a)) && Nat.is_lt(1n+a, 1n+a)) && Nat.is_eq(b, 1n+b), (Nat.is_lt(b, Nat.add(1n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(Nat.add(1n, 1n+a), a), (Nat.is_lt(a, Nat.add(1n, 1n+a)) && Nat.is_lt(1n+a, 1n+a)) && Nat.is_eq(Nat.add(1n, b), b), Inl{Inl{Pl.and_i(Nat.is_lt(b, 1n+b) && Nat.is_lt(b, 1n+b), Nat.is_eq(1n+a, 1n+a), Pl.and_i(Nat.is_lt(b, 1n+b), Nat.is_lt(b, 1n+b), A.lt_succ(b), A.lt_succ(b)), M.nat_same(1n+a))}})

def one_north(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(1n, a, b, a, 1n+b))):
  PF.toward_i((Nat.is_lt(b, Nat.add(1n, 1n+b)) && Nat.is_lt(1n+b, 1n+b)) && Nat.is_eq(a, 1n+a), (Nat.is_lt(a, Nat.add(1n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(1n+b, 1n+b), (Nat.is_lt(b, Nat.add(1n, 1n+b)) && Nat.is_lt(1n+b, 1n+b)) && Nat.is_eq(Nat.add(1n, a), a), (Nat.is_lt(a, Nat.add(1n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(Nat.add(1n, 1n+b), b), Inl{Inr{Pl.and_i(Nat.is_lt(a, 1n+a) && Nat.is_lt(a, 1n+a), Nat.is_eq(1n+b, 1n+b), Pl.and_i(Nat.is_lt(a, 1n+a), Nat.is_lt(a, 1n+a), A.lt_succ(a), A.lt_succ(a)), M.nat_same(1n+b))}})

def one_west(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(1n, 1n+a, b, a, b))):
  PF.toward_i((Nat.is_lt(b, Nat.add(1n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(a, 1n+1n+a), (Nat.is_lt(1n+a, Nat.add(1n, a)) && Nat.is_lt(a, 1n+1n+a)) && Nat.is_eq(b, 1n+b), (Nat.is_lt(b, Nat.add(1n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(Nat.add(1n, a), 1n+a), (Nat.is_lt(1n+a, Nat.add(1n, a)) && Nat.is_lt(a, 1n+1n+a)) && Nat.is_eq(Nat.add(1n, b), b), Inr{Inl{Pl.and_i(Nat.is_lt(b, 1n+b) && Nat.is_lt(b, 1n+b), Nat.is_eq(1n+a, 1n+a), Pl.and_i(Nat.is_lt(b, 1n+b), Nat.is_lt(b, 1n+b), A.lt_succ(b), A.lt_succ(b)), M.nat_same(1n+a))}})

def one_south(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(1n, a, 1n+b, a, b))):
  PF.toward_i((Nat.is_lt(1n+b, Nat.add(1n, b)) && Nat.is_lt(b, 1n+1n+b)) && Nat.is_eq(a, 1n+a), (Nat.is_lt(a, Nat.add(1n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(b, 1n+1n+b), (Nat.is_lt(1n+b, Nat.add(1n, b)) && Nat.is_lt(b, 1n+1n+b)) && Nat.is_eq(Nat.add(1n, a), a), (Nat.is_lt(a, Nat.add(1n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(Nat.add(1n, b), 1n+b), Inr{Inr{Pl.and_i(Nat.is_lt(a, 1n+a) && Nat.is_lt(a, 1n+a), Nat.is_eq(1n+b, 1n+b), Pl.and_i(Nat.is_lt(a, 1n+a), Nat.is_lt(a, 1n+a), A.lt_succ(a), A.lt_succ(a)), M.nat_same(1n+b))}})

def two_east0(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, a, b, 1n+a, b))):
  PF.toward_i((Nat.is_lt(b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(1n+a, 1n+a), (Nat.is_lt(a, Nat.add(2n, 1n+a)) && Nat.is_lt(1n+a, 1n+a)) && Nat.is_eq(b, 1n+b), (Nat.is_lt(b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(Nat.add(2n, 1n+a), a), (Nat.is_lt(a, Nat.add(2n, 1n+a)) && Nat.is_lt(1n+a, 1n+a)) && Nat.is_eq(Nat.add(2n, b), b), Inl{Inl{Pl.and_i(Nat.is_lt(b, 2n+b) && Nat.is_lt(b, 1n+b), Nat.is_eq(1n+a, 1n+a), Pl.and_i(Nat.is_lt(b, 2n+b), Nat.is_lt(b, 1n+b), lt_two(b), A.lt_succ(b)), M.nat_same(1n+a))}})

def two_east1(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, a, 1n+b, 1n+a, b))):
  PF.toward_i((Nat.is_lt(1n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+1n+b)) && Nat.is_eq(1n+a, 1n+a), (Nat.is_lt(a, Nat.add(2n, 1n+a)) && Nat.is_lt(1n+a, 1n+a)) && Nat.is_eq(b, 1n+1n+b), (Nat.is_lt(1n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+1n+b)) && Nat.is_eq(Nat.add(2n, 1n+a), a), (Nat.is_lt(a, Nat.add(2n, 1n+a)) && Nat.is_lt(1n+a, 1n+a)) && Nat.is_eq(Nat.add(2n, b), 1n+b), Inl{Inl{Pl.and_i(Nat.is_lt(1n+b, 2n+b) && Nat.is_lt(b, 1n+1n+b), Nat.is_eq(1n+a, 1n+a), Pl.and_i(Nat.is_lt(1n+b, 2n+b), Nat.is_lt(b, 1n+1n+b), A.lt_succ(b), lt_two(b)), M.nat_same(1n+a))}})

def two_north0(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, a, b, a, 1n+b))):
  PF.toward_i((Nat.is_lt(b, Nat.add(2n, 1n+b)) && Nat.is_lt(1n+b, 1n+b)) && Nat.is_eq(a, 1n+a), (Nat.is_lt(a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(1n+b, 1n+b), (Nat.is_lt(b, Nat.add(2n, 1n+b)) && Nat.is_lt(1n+b, 1n+b)) && Nat.is_eq(Nat.add(2n, a), a), (Nat.is_lt(a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(Nat.add(2n, 1n+b), b), Inl{Inr{Pl.and_i(Nat.is_lt(a, 2n+a) && Nat.is_lt(a, 1n+a), Nat.is_eq(1n+b, 1n+b), Pl.and_i(Nat.is_lt(a, 2n+a), Nat.is_lt(a, 1n+a), lt_two(a), A.lt_succ(a)), M.nat_same(1n+b))}})

def two_north1(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, 1n+a, b, a, 1n+b))):
  PF.toward_i((Nat.is_lt(b, Nat.add(2n, 1n+b)) && Nat.is_lt(1n+b, 1n+b)) && Nat.is_eq(a, 1n+1n+a), (Nat.is_lt(1n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+1n+a)) && Nat.is_eq(1n+b, 1n+b), (Nat.is_lt(b, Nat.add(2n, 1n+b)) && Nat.is_lt(1n+b, 1n+b)) && Nat.is_eq(Nat.add(2n, a), 1n+a), (Nat.is_lt(1n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+1n+a)) && Nat.is_eq(Nat.add(2n, 1n+b), b), Inl{Inr{Pl.and_i(Nat.is_lt(1n+a, 2n+a) && Nat.is_lt(a, 1n+1n+a), Nat.is_eq(1n+b, 1n+b), Pl.and_i(Nat.is_lt(1n+a, 2n+a), Nat.is_lt(a, 1n+1n+a), A.lt_succ(a), lt_two(a)), M.nat_same(1n+b))}})

def two_west0(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, 2n+a, b, a, b))):
  PF.toward_i((Nat.is_lt(b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(a, 1n+2n+a), (Nat.is_lt(2n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+2n+a)) && Nat.is_eq(b, 1n+b), (Nat.is_lt(b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+b)) && Nat.is_eq(Nat.add(2n, a), 2n+a), (Nat.is_lt(2n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+2n+a)) && Nat.is_eq(Nat.add(2n, b), b), Inr{Inl{Pl.and_i(Nat.is_lt(b, 2n+b) && Nat.is_lt(b, 1n+b), Nat.is_eq(2n+a, 2n+a), Pl.and_i(Nat.is_lt(b, 2n+b), Nat.is_lt(b, 1n+b), lt_two(b), A.lt_succ(b)), M.nat_same(2n+a))}})

def two_west1(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, 2n+a, 1n+b, a, b))):
  PF.toward_i((Nat.is_lt(1n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+1n+b)) && Nat.is_eq(a, 1n+2n+a), (Nat.is_lt(2n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+2n+a)) && Nat.is_eq(b, 1n+1n+b), (Nat.is_lt(1n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+1n+b)) && Nat.is_eq(Nat.add(2n, a), 2n+a), (Nat.is_lt(2n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+2n+a)) && Nat.is_eq(Nat.add(2n, b), 1n+b), Inr{Inl{Pl.and_i(Nat.is_lt(1n+b, 2n+b) && Nat.is_lt(b, 1n+1n+b), Nat.is_eq(2n+a, 2n+a), Pl.and_i(Nat.is_lt(1n+b, 2n+b), Nat.is_lt(b, 1n+1n+b), A.lt_succ(b), lt_two(b)), M.nat_same(2n+a))}})

def two_south0(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, a, 2n+b, a, b))):
  PF.toward_i((Nat.is_lt(2n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+2n+b)) && Nat.is_eq(a, 1n+a), (Nat.is_lt(a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(b, 1n+2n+b), (Nat.is_lt(2n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+2n+b)) && Nat.is_eq(Nat.add(2n, a), a), (Nat.is_lt(a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+a)) && Nat.is_eq(Nat.add(2n, b), 2n+b), Inr{Inr{Pl.and_i(Nat.is_lt(a, 2n+a) && Nat.is_lt(a, 1n+a), Nat.is_eq(2n+b, 2n+b), Pl.and_i(Nat.is_lt(a, 2n+a), Nat.is_lt(a, 1n+a), lt_two(a), A.lt_succ(a)), M.nat_same(2n+b))}})

def two_south1(+a: Nat, +b: Nat) -> Yes(B.is_side(meet(2n, 1n+a, 2n+b, a, b))):
  PF.toward_i((Nat.is_lt(2n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+2n+b)) && Nat.is_eq(a, 1n+1n+a), (Nat.is_lt(1n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+1n+a)) && Nat.is_eq(b, 1n+2n+b), (Nat.is_lt(2n+b, Nat.add(2n, b)) && Nat.is_lt(b, 1n+2n+b)) && Nat.is_eq(Nat.add(2n, a), 1n+a), (Nat.is_lt(1n+a, Nat.add(2n, a)) && Nat.is_lt(a, 1n+1n+a)) && Nat.is_eq(Nat.add(2n, b), 2n+b), Inr{Inr{Pl.and_i(Nat.is_lt(1n+a, 2n+a) && Nat.is_lt(a, 1n+1n+a), Nat.is_eq(2n+b, 2n+b), Pl.and_i(Nat.is_lt(1n+a, 2n+a), Nat.is_lt(a, 1n+1n+a), A.lt_succ(a), lt_two(a)), M.nat_same(2n+b))}})

# The block of size one in the next cell.
def next_to(d: Game.Rot, +b: B.Block, +c: B.Block, +x: Nat, +y: Nat, r1: Game.Rot, i1: Maybe<&2, M.Item>, t1: Maybe<&2, Game.Link>, l1: +List<Game.Link>, r2: Game.Rot, t2: Maybe<&2, Game.Link>, +sb: {B.size(b) == 1n : Nat}, +sc: {B.size(c) == 1n : Nat}) ->
    Yes(B.is_side(B.touching(B.Tile{b, 1n+x, 1n+y, r1, i1, t1, l1}, B.outside(c, C.cell_by(1n+x, 1n+y, d), r2, t2)))):
  match d:
    case Game.East{}:
      meet_is(1n, b, c, 1n+x, 1n+y, 2n+x, 1n+y, r1, i1, t1, l1, r2, None{}, t2, Nil{}, sb, sc, one_east(1n+x, 1n+y))
    case Game.North{}:
      meet_is(1n, b, c, 1n+x, 1n+y, 1n+x, 2n+y, r1, i1, t1, l1, r2, None{}, t2, Nil{}, sb, sc, one_north(1n+x, 1n+y))
    case Game.West{}:
      meet_is(1n, b, c, 1n+x, 1n+y, x, 1n+y, r1, i1, t1, l1, r2, None{}, t2, Nil{}, sb, sc, one_west(x, 1n+y))
    case Game.South{}:
      meet_is(1n, b, c, 1n+x, 1n+y, 1n+x, y, r1, i1, t1, l1, r2, None{}, t2, Nil{}, sb, sc, one_south(1n+x, y))

# ---- The ring round a smelter ----

def in_one(+a: Nat, +x: Nat, +h: Yes(M.inside(x, a, 1n))) -> {a == x : Nat}:
  A.le_antisym(a, x, M.left(Nat.is_le(a, x), Nat.is_lt(x, Nat.add(a, 1n)), h), PF.lt_succ_e(x, a, (%A.add_comm(a, 1n) : Yes(Nat.is_lt(x, _))
    M.right(Nat.is_le(a, x), Nat.is_lt(x, Nat.add(a, 1n)), h))))

def far2(+p: Nat, +g: Nat) -> {2n+Nat.add(p, g) == Nat.add(p, 2n+g) : Nat}:
  %Equal.sym(Nat, Nat.add(p, 2n+g), 1n+Nat.add(p, 1n+g), A.add_succ(p, 1n+g)) : {2n+Nat.add(p, g) == _ : Nat}
  %Equal.sym(Nat, Nat.add(p, 1n+g), 1n+Nat.add(p, g), A.add_succ(p, g)) : {2n+Nat.add(p, g) == 1n+_ : Nat}
  {==}

def far1(+p: Nat, +g: Nat) -> {1n+Nat.add(p, g) == Nat.add(p, 1n+g) : Nat}:
  Equal.sym(Nat, Nat.add(p, 1n+g), 1n+Nat.add(p, g), A.add_succ(p, g))

def sided(+p: Nat, +q: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat) -> Bool:
  B.is_side(meet(2n, Nat.add(p, a), Nat.add(q, b), Nat.add(p, g), Nat.add(q, l)))

# The smelter's own cells.
def own(+p: Nat, +q: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat) -> Bool:
  M.inside(Nat.add(p, a), Nat.add(p, g), 2n) && M.inside(Nat.add(q, b), Nat.add(q, l), 2n)

def in_self(+x: Nat) -> Yes(M.inside(x, x, 2n)):
  %A.add_comm(2n, x) : Yes(Nat.is_le(x, x) && Nat.is_lt(x, _))
  Pl.and_i(Nat.is_le(x, x), Nat.is_lt(x, 2n+x), A.le_refl(x), lt_two(x))

def in_next(+p: Nat, +g: Nat) -> Yes(M.inside(Nat.add(p, 1n+g), Nat.add(p, g), 2n)):
  %far1(p, g) : Yes(M.inside(_, Nat.add(p, g), 2n))
  %A.add_comm(2n, Nat.add(p, g)) : Yes(Nat.is_le(Nat.add(p, g), 1n+Nat.add(p, g)) && Nat.is_lt(1n+Nat.add(p, g), _))
  Pl.and_i(Nat.is_le(Nat.add(p, g), 1n+Nat.add(p, g)), Nat.is_lt(Nat.add(p, g), 1n+Nat.add(p, g)), A.lt_le(Nat.add(p, g), 1n+Nat.add(p, g), A.lt_succ(Nat.add(p, g))), A.lt_succ(Nat.add(p, g)))

def clash_own(-Z: Type, +p: Nat, +q: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +h: Yes(own(p, q, g, l, a, b)), +n: No(own(p, q, g, l, a, b))) -> Z:
  Empty.absurd(Z, M.clash(Equal.trans(Bool, False{}, own(p, q, g, l, a, b), True{}, Equal.sym(Bool, own(p, q, g, l, a, b), False{}, n), h)))

def left(g: Nat, +p: Nat, +q: Nat, +l: Nat, +n: No(own(p, q, g, l, A.pred(g), l))) -> Yes(sided(p, q, g, l, A.pred(g), l)):
  match g:
    case 0n:
      clash_own(Yes(sided(p, q, 0n, l, 0n, l)), p, q, 0n, l, 0n, l, Pl.and_i(M.inside(Nat.add(p, 0n), Nat.add(p, 0n), 2n), M.inside(Nat.add(q, l), Nat.add(q, l), 2n), in_self(Nat.add(p, 0n)), in_self(Nat.add(q, l))), n)
    case 1n++g:
      %far1(p, g) : Yes(B.is_side(meet(2n, Nat.add(p, g), Nat.add(q, l), _, Nat.add(q, l))))
      two_east0(Nat.add(p, g), Nat.add(q, l))

def left1(g: Nat, +p: Nat, +q: Nat, +l: Nat, +n: No(own(p, q, g, l, A.pred(g), 1n+l))) -> Yes(sided(p, q, g, l, A.pred(g), 1n+l)):
  match g:
    case 0n:
      clash_own(Yes(sided(p, q, 0n, l, 0n, 1n+l)), p, q, 0n, l, 0n, 1n+l, Pl.and_i(M.inside(Nat.add(p, 0n), Nat.add(p, 0n), 2n), M.inside(Nat.add(q, 1n+l), Nat.add(q, l), 2n), in_self(Nat.add(p, 0n)), in_next(q, l)), n)
    case 1n++g:
      %far1(p, g) : Yes(B.is_side(meet(2n, Nat.add(p, g), Nat.add(q, 1n+l), _, Nat.add(q, l))))
      %far1(q, l) : Yes(B.is_side(meet(2n, Nat.add(p, g), _, 1n+Nat.add(p, g), Nat.add(q, l))))
      two_east1(Nat.add(p, g), Nat.add(q, l))

def low(l: Nat, +p: Nat, +q: Nat, +g: Nat, +n: No(own(p, q, g, l, g, A.pred(l)))) -> Yes(sided(p, q, g, l, g, A.pred(l))):
  match l:
    case 0n:
      clash_own(Yes(sided(p, q, g, 0n, g, 0n)), p, q, g, 0n, g, 0n, Pl.and_i(M.inside(Nat.add(p, g), Nat.add(p, g), 2n), M.inside(Nat.add(q, 0n), Nat.add(q, 0n), 2n), in_self(Nat.add(p, g)), in_self(Nat.add(q, 0n))), n)
    case 1n++l:
      %far1(q, l) : Yes(B.is_side(meet(2n, Nat.add(p, g), Nat.add(q, l), Nat.add(p, g), _)))
      two_north0(Nat.add(p, g), Nat.add(q, l))

def low1(l: Nat, +p: Nat, +q: Nat, +g: Nat, +n: No(own(p, q, g, l, 1n+g, A.pred(l)))) -> Yes(sided(p, q, g, l, 1n+g, A.pred(l))):
  match l:
    case 0n:
      clash_own(Yes(sided(p, q, g, 0n, 1n+g, 0n)), p, q, g, 0n, 1n+g, 0n, Pl.and_i(M.inside(Nat.add(p, 1n+g), Nat.add(p, g), 2n), M.inside(Nat.add(q, 0n), Nat.add(q, 0n), 2n), in_next(p, g), in_self(Nat.add(q, 0n))), n)
    case 1n++l:
      %far1(q, l) : Yes(B.is_side(meet(2n, Nat.add(p, 1n+g), Nat.add(q, l), Nat.add(p, g), _)))
      %far1(p, g) : Yes(B.is_side(meet(2n, _, Nat.add(q, l), Nat.add(p, g), 1n+Nat.add(q, l))))
      two_north1(Nat.add(p, g), Nat.add(q, l))

def right(+p: Nat, +q: Nat, +g: Nat, +l: Nat) -> Yes(sided(p, q, g, l, 2n+g, l)):
  %far2(p, g) : Yes(B.is_side(meet(2n, _, Nat.add(q, l), Nat.add(p, g), Nat.add(q, l))))
  two_west0(Nat.add(p, g), Nat.add(q, l))

def right1(+p: Nat, +q: Nat, +g: Nat, +l: Nat) -> Yes(sided(p, q, g, l, 2n+g, 1n+l)):
  %far2(p, g) : Yes(B.is_side(meet(2n, _, Nat.add(q, 1n+l), Nat.add(p, g), Nat.add(q, l))))
  %far1(q, l) : Yes(B.is_side(meet(2n, 2n+Nat.add(p, g), _, Nat.add(p, g), Nat.add(q, l))))
  two_west1(Nat.add(p, g), Nat.add(q, l))

def high(+p: Nat, +q: Nat, +g: Nat, +l: Nat) -> Yes(sided(p, q, g, l, g, 2n+l)):
  %far2(q, l) : Yes(B.is_side(meet(2n, Nat.add(p, g), _, Nat.add(p, g), Nat.add(q, l))))
  two_south0(Nat.add(p, g), Nat.add(q, l))

def high1(+p: Nat, +q: Nat, +g: Nat, +l: Nat) -> Yes(sided(p, q, g, l, 1n+g, 2n+l)):
  %far2(q, l) : Yes(B.is_side(meet(2n, Nat.add(p, 1n+g), _, Nat.add(p, g), Nat.add(q, l))))
  %far1(p, g) : Yes(B.is_side(meet(2n, _, 2n+Nat.add(q, l), Nat.add(p, g), Nat.add(q, l))))
  two_south1(Nat.add(p, g), Nat.add(q, l))

# What holds at c and is in the list holds where it is.
def at_cell(-P: Nat -> Nat -> Type, +i: Nat, +j: Nat, +a: Nat, +b: Nat, +h: Yes(Nat.is_eq(i, a) && Nat.is_eq(j, b)), p: P(i)(j)) -> P(a)(b):
  %M.nat_sound(i, a, M.left(Nat.is_eq(i, a), Nat.is_eq(j, b), h)) : P(_)(b)
  %M.nat_sound(j, b, M.right(Nat.is_eq(i, a), Nat.is_eq(j, b), h)) : P(i)(_)
  p

def back_cell(+i: Nat, +j: Nat, +a: Nat, +b: Nat, +h: Yes(Nat.is_eq(i, a) && Nat.is_eq(j, b)), +p: Nat, +q: Nat, +g: Nat, +l: Nat, +n: No(own(p, q, g, l, a, b))) -> No(own(p, q, g, l, i, j)):
  %Equal.sym(Nat, i, a, M.nat_sound(i, a, M.left(Nat.is_eq(i, a), Nat.is_eq(j, b), h))) : No(own(p, q, g, l, _, j))
  %Equal.sym(Nat, j, b, M.nat_sound(j, b, M.right(Nat.is_eq(i, a), Nat.is_eq(j, b), h))) : No(own(p, q, g, l, a, _))
  n

def round(+p: Nat, +q: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +h: Yes(S.has(S.ring(S.Cell{g, l}), S.Cell{a, b})), +n: No(own(p, q, g, l, a, b))) -> Yes(sided(p, q, g, l, a, b)):
  S.either((Nat.is_eq(A.pred(g), a) && Nat.is_eq(l, b)), ((Nat.is_eq(A.pred(g), a) && Nat.is_eq(1n+l, b)) || ((Nat.is_eq(2n+g, a) && Nat.is_eq(l, b)) || ((Nat.is_eq(2n+g, a) && Nat.is_eq(1n+l, b)) || ((Nat.is_eq(g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(g, a) && Nat.is_eq(2n+l, b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)) || False{}))))))), Yes(sided(p, q, g, l, a, b)), h,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), A.pred(g), l, a, b, y, left(g, p, q, l, back_cell(A.pred(g), l, a, b, y, p, q, g, l, n))),
    +z => S.either((Nat.is_eq(A.pred(g), a) && Nat.is_eq(1n+l, b)), ((Nat.is_eq(2n+g, a) && Nat.is_eq(l, b)) || ((Nat.is_eq(2n+g, a) && Nat.is_eq(1n+l, b)) || ((Nat.is_eq(g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(g, a) && Nat.is_eq(2n+l, b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)) || False{})))))), Yes(sided(p, q, g, l, a, b)), z,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), A.pred(g), 1n+l, a, b, y, left1(g, p, q, l, back_cell(A.pred(g), 1n+l, a, b, y, p, q, g, l, n))),
    +z => S.either((Nat.is_eq(2n+g, a) && Nat.is_eq(l, b)), ((Nat.is_eq(2n+g, a) && Nat.is_eq(1n+l, b)) || ((Nat.is_eq(g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(g, a) && Nat.is_eq(2n+l, b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)) || False{}))))), Yes(sided(p, q, g, l, a, b)), z,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), 2n+g, l, a, b, y, right(p, q, g, l)),
    +z => S.either((Nat.is_eq(2n+g, a) && Nat.is_eq(1n+l, b)), ((Nat.is_eq(g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(g, a) && Nat.is_eq(2n+l, b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)) || False{})))), Yes(sided(p, q, g, l, a, b)), z,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), 2n+g, 1n+l, a, b, y, right1(p, q, g, l)),
    +z => S.either((Nat.is_eq(g, a) && Nat.is_eq(A.pred(l), b)), ((Nat.is_eq(1n+g, a) && Nat.is_eq(A.pred(l), b)) || ((Nat.is_eq(g, a) && Nat.is_eq(2n+l, b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)) || False{}))), Yes(sided(p, q, g, l, a, b)), z,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), g, A.pred(l), a, b, y, low(l, p, q, g, back_cell(g, A.pred(l), a, b, y, p, q, g, l, n))),
    +z => S.either((Nat.is_eq(1n+g, a) && Nat.is_eq(A.pred(l), b)), ((Nat.is_eq(g, a) && Nat.is_eq(2n+l, b)) || ((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)) || False{})), Yes(sided(p, q, g, l, a, b)), z,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), 1n+g, A.pred(l), a, b, y, low1(l, p, q, g, back_cell(1n+g, A.pred(l), a, b, y, p, q, g, l, n))),
    +z => S.either((Nat.is_eq(g, a) && Nat.is_eq(2n+l, b)), ((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)) || False{}), Yes(sided(p, q, g, l, a, b)), z,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), g, 2n+l, a, b, y, high(p, q, g, l)),
    +z => S.either((Nat.is_eq(1n+g, a) && Nat.is_eq(2n+l, b)), False{}, Yes(sided(p, q, g, l, a, b)), z,
    +y => at_cell(i => j => Yes(sided(p, q, g, l, i, j)), 1n+g, 2n+l, a, b, y, high1(p, q, g, l)),
    +z => Empty.absurd(Yes(sided(p, q, g, l, a, b)), M.clash(z))))))))))

def round_tiles(+p: Nat, +q: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, t: B.Tile, s: B.Tile, +h: Yes(S.has(S.ring(S.Cell{g, l}), S.Cell{a, b})), +one: {B.size(B.block_of(t)) == 1n : Nat}, +kc: Yes(S.corner(s, p, q, S.Cell{g, l})),
    +c: Yes(B.covers(t, Nat.add(p, a), Nat.add(q, b))), +n: No(B.covers(s, Nat.add(p, a), Nat.add(q, b)))) -> Yes(W.touched(B.touching(t, s))):
  match t:
    case B.Tile{+b1, +x, +y, +r1, +i1, +t1, +l1}:
      match s:
        case B.Tile{+b2, +u, +v, +r2, +i2, +t2, +l2}:
          +xa = {Nat.add(p, a) : Nat}
          +yb = {Nat.add(q, b) : Nat}
          +c1 = {(%one : Yes(M.inside(xa, x, _) && M.inside(yb, y, _)) c) : Yes(M.inside(xa, x, 1n) && M.inside(yb, y, 1n))}
          +ex = {in_one(x, xa, M.left(M.inside(xa, x, 1n), M.inside(yb, y, 1n), c1)) : {x == xa : Nat}}
          +ey = {in_one(y, yb, M.right(M.inside(xa, x, 1n), M.inside(yb, y, 1n), c1)) : {y == yb : Nat}}
          +sm = {M.left(PF.smelts(b2), Nat.is_eq(u, Nat.add(p, g)) && Nat.is_eq(v, Nat.add(q, l)), kc) : Yes(PF.smelts(b2))}
          +kx = {M.right(PF.smelts(b2), Nat.is_eq(u, Nat.add(p, g)) && Nat.is_eq(v, Nat.add(q, l)), kc) : Yes(Nat.is_eq(u, Nat.add(p, g)) && Nat.is_eq(v, Nat.add(q, l)))}
          +eu = {M.nat_sound(u, Nat.add(p, g), M.left(Nat.is_eq(u, Nat.add(p, g)), Nat.is_eq(v, Nat.add(q, l)), kx)) : {u == Nat.add(p, g) : Nat}}
          +ev = {M.nat_sound(v, Nat.add(q, l), M.right(Nat.is_eq(u, Nat.add(p, g)), Nat.is_eq(v, Nat.add(q, l)), kx)) : {v == Nat.add(q, l) : Nat}}
          +sz = {S.smelt_size(b2, sm) : {B.size(b2) == 2n : Nat}}
          +n1 = {(%sz : No(M.inside(xa, u, _) && M.inside(yb, v, _)) n) : No(M.inside(xa, u, 2n) && M.inside(yb, v, 2n))}
          +n2 = {(%eu : No(M.inside(xa, _, 2n) && M.inside(yb, v, 2n)) n1) : No(M.inside(xa, Nat.add(p, g), 2n) && M.inside(yb, v, 2n))}
          +n3 = {(%ev : No(M.inside(xa, Nat.add(p, g), 2n) && M.inside(yb, _, 2n)) n2) : No(own(p, q, g, l, a, b))}
          side_touched(B.touching(B.Tile{b1, x, y, r1, i1, t1, l1}, B.Tile{b2, u, v, r2, i2, t2, l2}), meet_is(2n, b1, b2, x, y, u, v, r1, i1, t1, l1, r2, i2, t2, l2, one, sz,
            (%Equal.sym(Nat, x, xa, ex) : Yes(B.is_side(meet(2n, _, y, u, v)))
              %Equal.sym(Nat, y, yb, ey) : Yes(B.is_side(meet(2n, xa, _, u, v)))
              %Equal.sym(Nat, u, Nat.add(p, g), eu) : Yes(B.is_side(meet(2n, xa, yb, _, v)))
              %Equal.sym(Nat, v, Nat.add(q, l), ev) : Yes(B.is_side(meet(2n, xa, yb, Nat.add(p, g), _)))
              round(p, q, g, l, a, b, h, n3))))
