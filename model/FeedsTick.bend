import Base
import ./Machine.bend as M
import ./Rate.bend as R

# One tick of the 4x2 print, cell by cell.
#
# Machine.tick threads one Work through every update. Each update reads and
# writes only a few cells: a feeder belt (cells 1 and 2) hands items to the
# smelter (cell 0), the smelter hands silicon to the exit belt (cell 3), the
# exit belt hands it to the sink. Here each update is run on a small Work that
# holds only the cells it touches, and lifted back. The lemmas below show that
# the lift is exact, whatever the other cells, the update order and the sold
# count are. Nothing here depends on the feed rates.

# The parts of the print
# ----------------------

def speed() -> U32:
  18790482

def oven_part() -> M.Part:
  M.Oven{True{}, 1, 40, [M.Into{3n, False{}}]}

def track(e: M.Exit) -> M.Part:
  M.Track{speed(), e, False{}}

def into0() -> M.Exit:
  M.Into{0n, False{}}

def parts() -> +List<M.Part>:
  [oven_part(), track(into0()), track(into0()), track(M.Sink{}), M.Fixed{}, track(M.Wall{}), track(M.Wall{}), M.Fixed{}]

def mach(rc: R.Rate, rs: R.Rate) -> M.Machine:
  M.Machine{parts(), M.Feed{Some{1n}, rc}, M.Feed{Some{2n}, rs}}

# Belts that hand items to the smelter (cell 0)
# ---------------------------------------------

# Everything of a Work but cell 0.
type F0 is Data:
  F0{rest: +List<M.Cell>, done: +List<Nat>, todo: +List<Nat>, sold: Nat, wrong: Bool, lost: Bool}

def smelt(c: Nat, s: Nat, m: Nat, p: U32, t: Nat) -> M.Cell:
  M.Smelt{c, s, m, p, t}

def at0(sm: M.Cell, f: F0) -> M.Work:
  match f:
    case F0{rest, d, t, s, w, l}:
      M.Work{sm <> rest, d, t, s, w, l}

def mini0(sm: M.Cell) -> M.Work:
  M.Work{[sm], Nil{}, Nil{}, 0n, False{}, False{}}

def hd(cs: +List<M.Cell>) -> M.Cell:
  match cs:
    case Con{x, r}:
      x
    case Nil{}:
      M.Still{}

def up0(f: F0, w: M.Work) -> M.Work:
  match w:
    case M.Work{cm, dm, tm, sm, wm, lm}:
      at0(hd(cm), f)

def upm0(f: F0, m: M.Moved) -> M.Moved:
  match m:
    case M.Moved{c, w}:
      M.Moved{c, up0(f, w)}

def upo0(f: F0, o: Maybe<&2, M.Work>) -> Maybe<&2, M.Work>:
  match o:
    case Some{w}:
      Some{up0(f, w)}
    case None{}:
      None{}

def stored0(got: Maybe<&2, M.Cell>, +sm: M.Cell, f: F0) ->
    {M.stored(got, False{}, 0n, at0(sm, f)) == upo0(f, M.stored(got, False{}, 0n, mini0(sm))) : Maybe<&2, M.Work>}:
  match got:
    case Some{x}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}
    case None{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

# Handing an item to the smelter.
def exits0(e: Bool, +a: M.Item, +c: Nat, +s: Nat, +m: Nat, +p: U32, +t: Nat, +f: F0) ->
    {M.exits(e, into0(), a, at0(smelt(c, s, m, p, t), f)) ==
     upo0(f, M.exits(e, into0(), a, mini0(smelt(c, s, m, p, t)))) : Maybe<&2, M.Work>}:
  match e:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          stored0(M.receive(smelt(c, s, m, p, t), False{}, a), smelt(c, s, m, p, t), F0{rest, d, td, so, wr, lo})
    case False{}:
      {==}

def one0(left: Maybe<&2, M.Work>, +a: M.Item, +p: U32, +sm: M.Cell, f: F0) ->
    {M.one.go(upo0(f, left), a, p, at0(sm, f)) == upm0(f, M.one.go(left, a, p, mini0(sm))) : M.Moved}:
  match left:
    case Some{v}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}
    case None{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move1_0(+a: M.Item, +p: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, +f: F0) ->
    {M.move1(a, p, into0(), at0(smelt(c, s, m, pr, t), f)) ==
     upm0(f, M.move1(a, p, into0(), mini0(smelt(c, s, m, pr, t)))) : M.Moved}:
  +sm = smelt(c, s, m, pr, t)
  +lm = M.exits(U32.is_le(M.one(), p), into0(), a, mini0(sm))
  Equal.trans(M.Moved, M.one.go(M.exits(U32.is_le(M.one(), p), into0(), a, at0(sm, f)), a, p, at0(sm, f)),
    M.one.go(upo0(f, lm), a, p, at0(sm, f)), upm0(f, M.one.go(lm, a, p, mini0(sm))),
    Equal.cong(Maybe<&2, M.Work>, M.Moved, x => M.one.go(x, a, p, at0(sm, f)),
      M.exits(U32.is_le(M.one(), p), into0(), a, at0(sm, f)), upo0(f, lm), exits0(U32.is_le(M.one(), p), a, c, s, m, pr, t, f)),
    one0(lm, a, p, sm, f))

def full0(+c: Nat, +s: Nat, +m: Nat, +p: U32, +t: Nat, f: F0) -> M.Work:
  at0(smelt(c, s, m, p, t), f)

def small0(+c: Nat, +s: Nat, +m: Nat, +p: U32, +t: Nat) -> M.Work:
  mini0(smelt(c, s, m, p, t))

# Two items on the belt: after the front one enters, the second moves as one.
def two_c(r: Bool, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.two.go(M.stored(M.add_coal(r, c, s, m, pr, t), False{}, 0n, full0(c, s, m, pr, t, f)), a, p, b, q, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.two.go(M.stored(M.add_coal(r, c, s, m, pr, t), False{}, 0n, small0(c, s, m, pr, t)), a, p, b, q, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move1_0(b, M.lead(q, sp, li), 1n+c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      {==}

def two_s(r: Bool, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.two.go(M.stored(M.add_sand(r, c, s, m, pr, t), False{}, 0n, full0(c, s, m, pr, t, f)), a, p, b, q, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.two.go(M.stored(M.add_sand(r, c, s, m, pr, t), False{}, 0n, small0(c, s, m, pr, t)), a, p, b, q, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move1_0(b, M.lead(q, sp, li), c, 1n+s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      {==}

def move2_e(e: Bool, a: M.Item, +p: U32, +b: M.Item, +q: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.two.go(M.exits(e, into0(), a, full0(c, s, m, pr, t, f)), a, p, b, q, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.two.go(M.exits(e, into0(), a, small0(c, s, m, pr, t)), a, p, b, q, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  match e:
    case True{}:
      match a:
        case M.Coal{}:
          match f:
            case F0{rest, d, td, so, wr, lo}:
              two_c(Nat.is_lt(c, 10n), M.Coal{}, p, b, q, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
        case M.Sand{}:
          match f:
            case F0{rest, d, td, so, wr, lo}:
              two_s(Nat.is_lt(s, 10n), M.Sand{}, p, b, q, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
        case M.Silicon{}:
          match f:
            case F0{rest, d, td, so, wr, lo}:
              {==}
    case False{}:
      {==}

def move2_0(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move2(a, p, b, q, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.move2(a, p, b, q, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  move2_e(U32.is_le(M.one(), p), a, p, b, q, sp, li, c, s, m, pr, t, f)

def three_c(r: Bool, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +x: M.Item, +y: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.three.go(M.stored(M.add_coal(r, c, s, m, pr, t), False{}, 0n, full0(c, s, m, pr, t, f)), a, p, b, q, x, y, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.three.go(M.stored(M.add_coal(r, c, s, m, pr, t), False{}, 0n, small0(c, s, m, pr, t)), a, p, b, q, x, y, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move2_0(b, M.lead(q, sp, li), x, y, sp, li, 1n+c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      {==}

def three_s(r: Bool, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +x: M.Item, +y: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.three.go(M.stored(M.add_sand(r, c, s, m, pr, t), False{}, 0n, full0(c, s, m, pr, t, f)), a, p, b, q, x, y, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.three.go(M.stored(M.add_sand(r, c, s, m, pr, t), False{}, 0n, small0(c, s, m, pr, t)), a, p, b, q, x, y, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move2_0(b, M.lead(q, sp, li), x, y, sp, li, c, 1n+s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      {==}

def move3_e(e: Bool, a: M.Item, +p: U32, +b: M.Item, +q: U32, +x: M.Item, +y: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.three.go(M.exits(e, into0(), a, full0(c, s, m, pr, t, f)), a, p, b, q, x, y, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.three.go(M.exits(e, into0(), a, small0(c, s, m, pr, t)), a, p, b, q, x, y, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  match e:
    case True{}:
      match a:
        case M.Coal{}:
          match f:
            case F0{rest, d, td, so, wr, lo}:
              three_c(Nat.is_lt(c, 10n), M.Coal{}, p, b, q, x, y, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
        case M.Sand{}:
          match f:
            case F0{rest, d, td, so, wr, lo}:
              three_s(Nat.is_lt(s, 10n), M.Sand{}, p, b, q, x, y, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
        case M.Silicon{}:
          match f:
            case F0{rest, d, td, so, wr, lo}:
              {==}
    case False{}:
      {==}

def move3_0(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +x: M.Item, +y: U32, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move3(a, p, b, q, x, y, sp, li, into0(), full0(c, s, m, pr, t, f)) ==
     upm0(f, M.move3(a, p, b, q, x, y, sp, li, into0(), small0(c, s, m, pr, t))) : M.Moved}:
  move3_e(U32.is_le(M.one(), p), a, p, b, q, x, y, sp, li, c, s, m, pr, t, f)

# A belt feeding the smelter only touches cell 0.
def roll0(load: M.Load, +nap: Nat, +sp: U32, +li: U32,
    +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.roll(load, nap, sp, into0(), li, full0(c, s, m, pr, t, f)) ==
     upm0(f, M.roll(load, nap, sp, into0(), li, small0(c, s, m, pr, t))) : M.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{a, p}:
      move1_0(a, M.lead(p, sp, li), c, s, m, pr, t, f)
    case M.Two{a, p, b, q}:
      move2_0(a, M.lead(p, sp, li), b, q, sp, li, c, s, m, pr, t, f)
    case M.Three{a, p, b, q, x, y}:
      move3_0(a, M.lead(p, sp, li), b, q, x, y, sp, li, c, s, m, pr, t, f)
