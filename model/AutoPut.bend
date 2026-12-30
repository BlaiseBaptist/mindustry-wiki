import Base
import ./Arith.bend as A
import ./AutoEntry.bend as Ey
import ./AutoGear.bend as Ge
import ./AutoLand.bend as La
import ./AutoLine.bend as Li
import ./AutoList.bend as Ls
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Stock.bend as St
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# An item goes into a block of the print, and all that is known of the others stays.

# v: the block whose update is under way. It still counts as listed.
def before(v: Maybe<&2, Nat>, todo: +List<Nat>) -> +List<Nat>:
  match v:
    case None{}:
      todo
    case Some{i}:
      i <> todo

def Stand(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, w: B.Work) -> Data:
  match w:
    case B.Work{+cells, +done, +todo, sold, +wrong, +lost}:
      M.Both(S.Blocks(e, xs, cells, before(v, todo), done), M.Both(M.No(wrong), M.No(lost)))

def Fuel(+n: Nat, +top: Nat, w: B.Work) -> Data:
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      S.Size(n, top, cells, todo, done)

# ---- The speeds ----

# The updates an item needs from the start or the middle, less one.
def path(side: Bool, quick: Bool) -> Nat:
  match side:
    case True{}:
      Sp.half(quick)
    case False{}:
      Sp.whole(quick)

def path_le(side: Bool, quick: Bool) -> T.Le(path(side, quick), Sp.whole(quick)):
  match side quick:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# The numbers of the belts as names: the checker would count a number out.
# sq, ss: the speeds. mid, start: where items enter. gs, gb: how far the last item has to be for one to enter.
type Sizes is Data:
  Sizes{sq: U32, ss: U32, mid: U32, start: U32, gs: U32, gb: U32}

def z_speed(z: Sizes, quick: Bool) -> U32:
  match z:
    case Sizes{sq, ss, mid, start, gs, gb}:
      M.pick(quick, sq, ss)

def z_entry(z: Sizes, side: Bool) -> U32:
  match z:
    case Sizes{sq, ss, mid, start, gs, gb}:
      M.pick(side, mid, start)

def z_free(z: Sizes, side: Bool) -> U32:
  match z:
    case Sizes{sq, ss, mid, start, gs, gb}:
      M.pick(side, gs, gb)

# An item is through in time from where it enters.
def Path(+r: Sp.Rule, +z: Sizes, +quick: Bool, +side: Bool) -> Data:
  Dr.Near(Sp.r_o(r), z_entry(z, side), Nat.mul(1n+path(side, quick), Sp.r_v(r, quick)))

def Room(+r: Sp.Rule, +z: Sizes, +quick: Bool, +side: Bool) -> Data:
  T.Le(Nat.add(Nat.mul(Sp.room(quick, side), Sp.r_v(r, quick)), T.val(z_free(z, side))), T.val(Sp.r_o(r)))

def Gear(+r: Sp.Rule, +z: Sizes, +quick: Bool) -> Data:
  M.Both(Fe.Belt(Sp.r_o(r), Sp.r_g(r), z_speed(z, quick), Sp.r_v(r, quick), Sp.apart(quick), Sp.whole(quick)), M.Both(M.Both(Path(r, z, quick, True{}), Path(r, z, quick, False{})), M.Both(Room(r, z, quick, True{}), Room(r, z, quick, False{}))))

# The names stand for the game's numbers.
def Named(+z: Sizes) -> Data:
  M.Both(M.Both({Sp.speed(True{}) == z_speed(z, True{}) : U32}, {Sp.speed(False{}) == z_speed(z, False{}) : U32}),
    M.Both(M.Both({M.entry(True{}) == z_entry(z, True{}) : U32}, {M.entry(False{}) == z_entry(z, False{}) : U32}), M.Both({Ge.side_room() == z_free(z, True{}) : U32}, {M.gap() == z_free(z, False{}) : U32})))

def Gears(+r: Sp.Rule, +z: Sizes) -> Data:
  M.Both(Named(z), M.Both(Gear(r, z, True{}), Gear(r, z, False{})))

def gear_at(quick: Bool, +r: Sp.Rule, +z: Sizes, +h: Gears(r, z)) -> Gear(r, z, quick):
  match quick:
    case True{}:
      (n, x) = h
      (a, b) = x
      a
    case False{}:
      (n, x) = h
      (a, b) = x
      b

def speed_at(quick: Bool, +r: Sp.Rule, +z: Sizes, +h: Gears(r, z)) -> {Sp.speed(quick) == z_speed(z, quick) : U32}:
  match quick:
    case True{}:
      (n, x) = h
      (a, b) = n
      (c, d) = a
      c
    case False{}:
      (n, x) = h
      (a, b) = n
      (c, d) = a
      d

def entry_at(side: Bool, +r: Sp.Rule, +z: Sizes, +h: Gears(r, z)) -> {M.entry(side) == z_entry(z, side) : U32}:
  match side:
    case True{}:
      (n, x) = h
      (a, b) = n
      (c, d) = b
      (f, g) = c
      f
    case False{}:
      (n, x) = h
      (a, b) = n
      (c, d) = b
      (f, g) = c
      g

def near_at(side: Bool, +quick: Bool, +r: Sp.Rule, +z: Sizes, g: Gear(r, z, quick)) -> Path(r, z, quick, side):
  match side:
    case True{}:
      (a, b) = g
      (c, d) = b
      (x, y) = c
      x
    case False{}:
      (a, b) = g
      (c, d) = b
      (x, y) = c
      y

def room_at(side: Bool, +quick: Bool, +r: Sp.Rule, +z: Sizes, g: Gear(r, z, quick)) -> Room(r, z, quick, side):
  match side:
    case True{}:
      (a, b) = g
      (c, d) = b
      (x, y) = d
      x
    case False{}:
      (a, b) = g
      (c, d) = b
      (x, y) = d
      y

def belt_at(+quick: Bool, +r: Sp.Rule, +z: Sizes, g: Gear(r, z, quick)) -> Fe.Belt(Sp.r_o(r), Sp.r_g(r), z_speed(z, quick), Sp.r_v(r, quick), Sp.apart(quick), Sp.whole(quick)):
  (a, b) = g
  a

# ---- A belt takes an item ----

def entry_in(side: Bool) -> T.Below(M.entry(side), M.one()):
  match side:
    case True{}:
      {==}
    case False{}:
      {==}

def low_le.at(b: Bool, +p: U32, +q: U32, +e: {U32.is_lt(q, p) == b : Bool}) -> T.Le(T.val(M.pick(b, q, p)), T.val(p)):
  match b:
    case True{}:
      A.le_trans(T.val(q), 1n+T.val(q), T.val(p), A.le_succ(T.val(q)), T.lt_val(q, p, e))
    case False{}:
      A.le_refl(T.val(p))

def low_le(+p: U32, +q: U32) -> T.Le(T.val(M.lower(p, q)), T.val(p)):
  low_le.at(U32.is_lt(q, p), p, q, {==})

# The new item is no further than the ones before it, or than low.
def low_one(+o: U32, +low: U32, +e: {Dr.lowest(M.Empty{}) == o : U32}, +h: T.Le(T.val(Dr.lowest(M.Empty{})), T.val(low))) -> T.Le(T.val(o), T.val(low)):
  %e : T.Le(T.val(_), T.val(low))
  h

def lowest_in(load: M.Load, +item: M.Item, +y: U32, +next: M.Load, +low: U32, +o: U32, +e: {Dr.lowest(M.Empty{}) == o : U32}, +ty: T.Below(y, o), +h: T.Le(T.val(Dr.lowest(load)), T.val(low)), +in: {M.push(load, item, y) == Some{next} : Maybe<&2, M.Load>}) ->
    T.Le(T.val(Dr.lowest(next)), T.val(low)):
  match load:
    case M.Empty{}:
      %En.unsome(M.One{item, y}, next, in) : T.Le(T.val(Dr.lowest(_)), T.val(low))
      A.le_trans(T.val(y), T.val(o), T.val(low), T.le_val(y, o, ty), low_one(o, low, e, h))
    case M.One{+a, +p}:
      %En.unsome(M.Two{a, p, item, y}, next, in) : T.Le(T.val(Dr.lowest(_)), T.val(low))
      A.le_trans(T.val(M.lower(p, y)), T.val(p), T.val(low), low_le(p, y), h)
    case M.Two{+a, +p, +b, +q}:
      %En.unsome(M.Three{a, p, b, q, item, y}, next, in) : T.Le(T.val(Dr.lowest(_)), T.val(low))
      A.le_trans(T.val(M.lower(M.lower(p, q), y)), T.val(M.lower(p, q)), T.val(low), low_le(M.lower(p, q), y), h)
    case M.Three{+a, +p, +b, +q, +k, +r}:
      Empty.absurd(T.Le(T.val(Dr.lowest(next)), T.val(low)), En.full_no(next, in))

def speed_one(+r: Sp.Rule, +z: Sizes, +quick: Bool, g: Gear(r, z, quick)) -> {M.one() == Sp.r_o(r) : U32}:
  (a, b) = g
  (c, d) = a
  Dr.speed_one(Sp.r_o(r), Sp.r_g(r), z_speed(z, quick), Sp.r_v(r, quick), Sp.apart(quick), c)

# What an entry makes of a belt.
def Grew(+r: Sp.Rule, +item: M.Item, +quick: Bool, +part: B.Part, +cell: B.Cell, +due: Dr.Due, +side: Bool, +next: M.Load) -> Data:
  M.Both(Sp.Runs(r, item, quick, part, B.Belt{next, Sp.low_of(cell), 0n}, En.added(due, Sp.apart(quick), path(side, quick))),
    M.Both({Dr.many(En.added(due, Sp.apart(quick), path(side, quick))) == 1n+Dr.many(due) : Nat}, En.Grown(Sp.apart(quick), path(side, quick), Dr.rear(due), Dr.rear(En.added(due, Sp.apart(quick), path(side, quick))))))

law grew_is:
  for +r: Sp.Rule
  for +item: M.Item
  for +quick: Bool
  for +part: B.Part
  for +cell: B.Cell
  for +due: Dr.Due
  for +side: Bool
  for +next: M.Load
  for +z: Sizes
  for +g: Gears(r, z)
  for +runs: Sp.Runs(r, item, quick, part, cell, due)
  for +in: {M.push(Sp.load_of(cell), item, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}
  Grew(r, item, quick, part, cell, due, side, next)

def grew_go(+r: Sp.Rule, +item: M.Item, +quick: Bool, +part: B.Part, +cell: B.Cell, +due: Dr.Due, +side: Bool, +next: M.Load, +a: {part == Sp.belt_part(quick, part) : B.Part}, +low: T.Le(T.val(Dr.lowest(next)), T.val(Sp.low_of(cell))),
  came: Ey.Came(Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), Sp.whole(quick), path(side, quick), item, due, next)) -> Grew(r, item, quick, part, cell, due, side, next):
  (row2, y1) = came
  (many, y2) = y1
  (tall2, gr) = y2
  ((a, ({==}, (row2, (tall2, (low, Inl{{==}}))))), (many, gr))

# y: where it enters.
def grew_by(+r: Sp.Rule, +item: M.Item, +quick: Bool, +part: B.Part, +cell: B.Cell, +due: Dr.Due, +side: Bool, +next: M.Load, +y: U32, +one: {M.one() == Sp.r_o(r) : U32}, +ty: T.Below(y, M.one()), +near: Dr.Near(Sp.r_o(r), y, Nat.mul(1n+path(side, quick), Sp.r_v(r, quick))),
  +in: {M.push(Sp.load_of(cell), item, y) == Some{next} : Maybe<&2, M.Load>}, runs: Sp.Runs(r, item, quick, part, cell, due)) -> Grew(r, item, quick, part, cell, due, side, next):
  (a, x1) = runs
  (b, x2) = x1
  (row, x3) = x2
  (tall, x4) = x3
  (lw, x5) = x4
  grew_go(r, item, quick, part, cell, due, side, next, a, lowest_in(Sp.load_of(cell), item, y, next, Sp.low_of(cell), Sp.r_o(r), one, (%one : T.Below(y, _)
      ty), lw, in),
    Ey.came_is(Sp.load_of(cell), due, next, Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), Sp.whole(quick), path(side, quick), item, y, near, path_le(side, quick), ty, row, tall, in))

def grew_is(r, item, quick, part, cell, due, side, next, z, g, runs, in):
  grew_by(r, item, quick, part, cell, due, side, next, z_entry(z, side), speed_one(r, z, quick, gear_at(quick, r, z, g)),
    (%entry_at(side, r, z, g) : T.Below(_, M.one())
      entry_in(side)), near_at(side, quick, r, z, gear_at(quick, r, z, g)),
    (%entry_at(side, r, z, g) : {M.push(Sp.load_of(cell), item, _) == Some{next} : Maybe<&2, M.Load>}
      in), runs)

# ---- A belt takes none ----

def not_over(+sg: U32, +gs: U32, +low: U32, +u: T.Under(sg, gs), +no: M.No(U32.is_lt(sg, low))) -> T.Le(1n+T.val(low), T.val(gs)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}], [T.val(low), T.val(gs), T.val(sg)], (T.nlt_val(sg, low, no), (T.lt_val(sg, gs, u), Unit{})), {==})

def side_is(+z: Sizes, h: Named(z)) -> {Ge.side_room() == z_free(z, True{}) : U32}:
  (a, b) = h
  (c, d) = b
  (x, y) = d
  x

def back_is(+z: Sizes, h: Named(z)) -> {M.gap() == z_free(z, False{}) : U32}:
  (a, b) = h
  (c, d) = b
  (x, y) = d
  y

def closed_low(side: Bool, +low: U32, +z: Sizes, h: Named(z), +no: M.No(M.open(low, side))) -> T.Le(1n+T.val(low), T.val(z_free(z, side))):
  match side:
    case True{}:
      not_over(M.side_gap(), z_free(z, True{}), low, (%side_is(z, h) : T.Under(M.side_gap(), _)
        {==}), no)
    case False{}:
      T.nle_val(z_free(z, False{}), low, (%back_is(z, h) : M.No(U32.is_le(_, low))
        no))

def room_two(side: Bool, quick: Bool) -> T.Le(1n+Sp.room(quick, side), Nat.add(Sp.apart(quick), Sp.apart(quick))):
  match side quick:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def full_many(load: M.Load, d: Dr.Due, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +row: Dr.Row(o, v, c, it, d, load), +h: {La.load_full(load) == True{} : Bool}) -> T.Le(3n, Dr.many(d)):
  match load d:
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D3{+e, +f, +g}:
      {==}
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D0{}:
      Empty.absurd(T.Le(3n, 0n), row)
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D1{+e}:
      Empty.absurd(T.Le(3n, 1n), row)
    case M.Three{+a, +p, +b, +q, +k, +r} Dr.D2{+e, +f}:
      Empty.absurd(T.Le(3n, 2n), row)
    case M.Empty{} d:
      Empty.absurd(T.Le(3n, Dr.many(d)), M.clash(h))
    case M.One{a, p} d:
      Empty.absurd(T.Le(3n, Dr.many(d)), M.clash(h))
    case M.Two{a, p, b, q} d:
      Empty.absurd(T.Le(3n, Dr.many(d)), M.clash(h))

def shut_why(+r: Sp.Rule, +quick: Bool, +z: Sizes, +load: M.Load, +low: U32, +side: Bool, +due: Dr.Due, +item: M.Item, +n: Named(z), +row: Dr.Row(Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), item, due, load), +lw: T.Le(T.val(Dr.lowest(load)), T.val(low)), h: La.Shut(load, low, side)) ->
    T.Le(1n+T.val(Dr.lowest(load)), T.val(z_free(z, side))) | T.Le(3n, Dr.many(due)):
  match h:
    case Inl{+no}:
      Inl{T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}], [T.val(Dr.lowest(load)), T.val(z_free(z, side)), T.val(low)], (lw, (closed_low(side, low, z, n, no), Unit{})), {==})}
    case Inr{+f}:
      Inr{full_many(load, due, Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), item, row, f)}

# Its last item has more than the room still to go.
law full_is:
  for +r: Sp.Rule
  for +item: M.Item
  for +quick: Bool
  for +part: B.Part
  for +cell: B.Cell
  for +due: Dr.Due
  for +side: Bool
  for +z: Sizes
  for +g: Gears(r, z)
  for +some: T.Le(1n, Dr.many(due))
  for runs: Sp.Runs(r, item, quick, part, cell, due)
  for shut: La.Shut(Sp.load_of(cell), Sp.low_of(cell), side)
  T.Le(1n+Sp.room(quick, side), Dr.rear(due))

def full_is(r, item, quick, part, cell, due, side, z, g, some, runs, shut):
  (a, x1) = runs
  (b, x2) = x1
  (+row, x3) = x2
  (tall, x4) = x3
  (+lw, x5) = x4
  Ey.shut_near(Sp.load_of(cell), due, Sp.r_o(r), z_free(z, side), Sp.r_v(r, quick), Sp.apart(quick), Sp.room(quick, side), item, room_at(side, quick, r, z, gear_at(quick, r, z, g)), room_two(side, quick), row, some,
    shut_why(r, quick, z, Sp.load_of(cell), Sp.low_of(cell), side, due, item, M.fst(Named(z), M.Both(Gear(r, z, True{}), Gear(r, z, False{})), g), row, lw, shut))
