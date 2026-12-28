import Base
import ./Machine.bend as M
import ./Arith.bend as A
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

# The coal belt (cell 1) and the sand belt (cell 2) hand items to the smelter.
# On the full Work, a coal belt only changes the smelter's coal; the lemmas
# below run it on a one-cell Work whose smelter has only that count
# (cmini) and put the other fields back (relab, upc).

def relab_c(+s: Nat, +m: Nat, +pr: U32, +t: Nat, x: M.Cell) -> M.Cell:
  match x:
    case M.Smelt{c, s0, m0, p0, t0}:
      M.Smelt{c, s, m, pr, t}
    case M.Belt{l, lo, n}:
      M.Belt{l, lo, n}
    case M.Still{}:
      M.Still{}

def upc(f: F0, +s: Nat, +m: Nat, +pr: U32, +t: Nat, w: M.Work) -> M.Work:
  match w:
    case M.Work{cm, dm, tm, sm, wm, lm}:
      at0(relab_c(s, m, pr, t, hd(cm)), f)

def upcm(f: F0, +s: Nat, +m: Nat, +pr: U32, +t: Nat, x: M.Moved) -> M.Moved:
  match x:
    case M.Moved{b, w}:
      M.Moved{b, upc(f, s, m, pr, t, w)}

def cmini(c: Nat) -> M.Work:
  mini0(M.Smelt{c, 0n, 0n, 0, 0n})

def cfull(c: Nat, s: Nat, m: Nat, pr: U32, t: Nat, f: F0) -> M.Work:
  at0(M.Smelt{c, s, m, pr, t}, f)

def one_cr(r: Bool, +p: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.one.go(M.stored(M.add_coal(r, c, s, m, pr, t), False{}, 0n, cfull(c, s, m, pr, t, f)), M.Coal{}, p, cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.one.go(M.stored(M.add_coal(r, c, 0n, 0n, 0, 0n), False{}, 0n, cmini(c)), M.Coal{}, p, cmini(c))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move1_ce(e: Bool, +p: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.one.go(M.exits(e, into0(), M.Coal{}, cfull(c, s, m, pr, t, f)), M.Coal{}, p, cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.one.go(M.exits(e, into0(), M.Coal{}, cmini(c)), M.Coal{}, p, cmini(c))) : M.Moved}:
  match e:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          one_cr(Nat.is_lt(c, 10n), p, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move1_c(+p: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move1(M.Coal{}, p, into0(), cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.move1(M.Coal{}, p, into0(), cmini(c))) : M.Moved}:
  move1_ce(U32.is_le(M.one(), p), p, c, s, m, pr, t, f)

def two_cr(r: Bool, +p: U32, +q: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.two.go(M.stored(M.add_coal(r, c, s, m, pr, t), False{}, 0n, cfull(c, s, m, pr, t, f)), M.Coal{}, p, M.Coal{}, q, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.two.go(M.stored(M.add_coal(r, c, 0n, 0n, 0, 0n), False{}, 0n, cmini(c)), M.Coal{}, p, M.Coal{}, q, sp, li, into0(), cmini(c))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move1_c(M.lead(q, sp, li), 1n+c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move2_ce(e: Bool, +p: U32, +q: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.two.go(M.exits(e, into0(), M.Coal{}, cfull(c, s, m, pr, t, f)), M.Coal{}, p, M.Coal{}, q, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.two.go(M.exits(e, into0(), M.Coal{}, cmini(c)), M.Coal{}, p, M.Coal{}, q, sp, li, into0(), cmini(c))) : M.Moved}:
  match e:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          two_cr(Nat.is_lt(c, 10n), p, q, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move2_c(+p: U32, +q: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move2(M.Coal{}, p, M.Coal{}, q, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.move2(M.Coal{}, p, M.Coal{}, q, sp, li, into0(), cmini(c))) : M.Moved}:
  move2_ce(U32.is_le(M.one(), p), p, q, sp, li, c, s, m, pr, t, f)

def three_cr(r: Bool, +p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.three.go(M.stored(M.add_coal(r, c, s, m, pr, t), False{}, 0n, cfull(c, s, m, pr, t, f)), M.Coal{}, p, M.Coal{}, q, M.Coal{}, y, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.three.go(M.stored(M.add_coal(r, c, 0n, 0n, 0, 0n), False{}, 0n, cmini(c)), M.Coal{}, p, M.Coal{}, q, M.Coal{}, y, sp, li, into0(), cmini(c))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move2_c(M.lead(q, sp, li), y, sp, li, 1n+c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move3_ce(e: Bool, +p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.three.go(M.exits(e, into0(), M.Coal{}, cfull(c, s, m, pr, t, f)), M.Coal{}, p, M.Coal{}, q, M.Coal{}, y, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.three.go(M.exits(e, into0(), M.Coal{}, cmini(c)), M.Coal{}, p, M.Coal{}, q, M.Coal{}, y, sp, li, into0(), cmini(c))) : M.Moved}:
  match e:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          three_cr(Nat.is_lt(c, 10n), p, q, y, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move3_c(+p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move3(M.Coal{}, p, M.Coal{}, q, M.Coal{}, y, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.move3(M.Coal{}, p, M.Coal{}, q, M.Coal{}, y, sp, li, into0(), cmini(c))) : M.Moved}:
  move3_ce(U32.is_le(M.one(), p), p, q, y, sp, li, c, s, m, pr, t, f)

# A belt load that carries one kind of item: only the positions vary.
type CL is Data:
  CE{}
  C1{p: U32}
  C2{p: U32, q: U32}
  C3{p: U32, q: U32, y: U32}

def cload(+it: M.Item, cl: CL) -> M.Load:
  match cl:
    case CE{}:
      M.Empty{}
    case C1{p}:
      M.One{it, p}
    case C2{p, q}:
      M.Two{it, p, it, q}
    case C3{p, q, y}:
      M.Three{it, p, it, q, it, y}

# A coal belt feeding the smelter, on the full Work, is the same belt run on cmini.
def roll_c(cl: CL, +nap: Nat, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.roll(cload(M.Coal{}, cl), nap, sp, into0(), li, cfull(c, s, m, pr, t, f)) ==
     upcm(f, s, m, pr, t, M.roll(cload(M.Coal{}, cl), nap, sp, into0(), li, cmini(c))) : M.Moved}:
  match cl:
    case CE{}:
      {==}
    case C1{p}:
      move1_c(M.lead(p, sp, li), c, s, m, pr, t, f)
    case C2{p, q}:
      move2_c(M.lead(p, sp, li), q, sp, li, c, s, m, pr, t, f)
    case C3{p, q, y}:
      move3_c(M.lead(p, sp, li), q, y, sp, li, c, s, m, pr, t, f)

def relab_s(+c: Nat, +m: Nat, +pr: U32, +t: Nat, x: M.Cell) -> M.Cell:
  match x:
    case M.Smelt{c0, s, m0, p0, t0}:
      M.Smelt{c, s, m, pr, t}
    case M.Belt{l, lo, n}:
      M.Belt{l, lo, n}
    case M.Still{}:
      M.Still{}

def ups(f: F0, +c: Nat, +m: Nat, +pr: U32, +t: Nat, w: M.Work) -> M.Work:
  match w:
    case M.Work{cm, dm, tm, sm, wm, lm}:
      at0(relab_s(c, m, pr, t, hd(cm)), f)

def upsm(f: F0, +c: Nat, +m: Nat, +pr: U32, +t: Nat, x: M.Moved) -> M.Moved:
  match x:
    case M.Moved{b, w}:
      M.Moved{b, ups(f, c, m, pr, t, w)}

def smini(s: Nat) -> M.Work:
  mini0(M.Smelt{0n, s, 0n, 0, 0n})

def one_sr(r: Bool, +p: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.one.go(M.stored(M.add_sand(r, c, s, m, pr, t), False{}, 0n, cfull(c, s, m, pr, t, f)), M.Sand{}, p, cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.one.go(M.stored(M.add_sand(r, 0n, s, 0n, 0, 0n), False{}, 0n, smini(s)), M.Sand{}, p, smini(s))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move1_se(e: Bool, +p: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.one.go(M.exits(e, into0(), M.Sand{}, cfull(c, s, m, pr, t, f)), M.Sand{}, p, cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.one.go(M.exits(e, into0(), M.Sand{}, smini(s)), M.Sand{}, p, smini(s))) : M.Moved}:
  match e:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          one_sr(Nat.is_lt(s, 10n), p, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move1_s(+p: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move1(M.Sand{}, p, into0(), cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.move1(M.Sand{}, p, into0(), smini(s))) : M.Moved}:
  move1_se(U32.is_le(M.one(), p), p, c, s, m, pr, t, f)

def two_sr(r: Bool, +p: U32, +q: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.two.go(M.stored(M.add_sand(r, c, s, m, pr, t), False{}, 0n, cfull(c, s, m, pr, t, f)), M.Sand{}, p, M.Sand{}, q, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.two.go(M.stored(M.add_sand(r, 0n, s, 0n, 0, 0n), False{}, 0n, smini(s)), M.Sand{}, p, M.Sand{}, q, sp, li, into0(), smini(s))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move1_s(M.lead(q, sp, li), c, 1n+s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move2_se(e: Bool, +p: U32, +q: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.two.go(M.exits(e, into0(), M.Sand{}, cfull(c, s, m, pr, t, f)), M.Sand{}, p, M.Sand{}, q, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.two.go(M.exits(e, into0(), M.Sand{}, smini(s)), M.Sand{}, p, M.Sand{}, q, sp, li, into0(), smini(s))) : M.Moved}:
  match e:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          two_sr(Nat.is_lt(s, 10n), p, q, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move2_s(+p: U32, +q: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move2(M.Sand{}, p, M.Sand{}, q, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.move2(M.Sand{}, p, M.Sand{}, q, sp, li, into0(), smini(s))) : M.Moved}:
  move2_se(U32.is_le(M.one(), p), p, q, sp, li, c, s, m, pr, t, f)

def three_sr(r: Bool, +p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.three.go(M.stored(M.add_sand(r, c, s, m, pr, t), False{}, 0n, cfull(c, s, m, pr, t, f)), M.Sand{}, p, M.Sand{}, q, M.Sand{}, y, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.three.go(M.stored(M.add_sand(r, 0n, s, 0n, 0, 0n), False{}, 0n, smini(s)), M.Sand{}, p, M.Sand{}, q, M.Sand{}, y, sp, li, into0(), smini(s))) : M.Moved}:
  match r:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          move2_s(M.lead(q, sp, li), y, sp, li, c, 1n+s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move3_se(e: Bool, +p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.three.go(M.exits(e, into0(), M.Sand{}, cfull(c, s, m, pr, t, f)), M.Sand{}, p, M.Sand{}, q, M.Sand{}, y, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.three.go(M.exits(e, into0(), M.Sand{}, smini(s)), M.Sand{}, p, M.Sand{}, q, M.Sand{}, y, sp, li, into0(), smini(s))) : M.Moved}:
  match e:
    case True{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          three_sr(Nat.is_lt(s, 10n), p, q, y, sp, li, c, s, m, pr, t, F0{rest, d, td, so, wr, lo})
    case False{}:
      match f:
        case F0{rest, d, td, so, wr, lo}:
          {==}

def move3_s(+p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.move3(M.Sand{}, p, M.Sand{}, q, M.Sand{}, y, sp, li, into0(), cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.move3(M.Sand{}, p, M.Sand{}, q, M.Sand{}, y, sp, li, into0(), smini(s))) : M.Moved}:
  move3_se(U32.is_le(M.one(), p), p, q, y, sp, li, c, s, m, pr, t, f)

# A sand belt feeding the smelter, on the full Work, is the same belt run on smini.
def roll_s(cl: CL, +nap: Nat, +sp: U32, +li: U32, +c: Nat, +s: Nat, +m: Nat, +pr: U32, +t: Nat, f: F0) ->
    {M.roll(cload(M.Sand{}, cl), nap, sp, into0(), li, cfull(c, s, m, pr, t, f)) ==
     upsm(f, c, m, pr, t, M.roll(cload(M.Sand{}, cl), nap, sp, into0(), li, smini(s))) : M.Moved}:
  match cl:
    case CE{}:
      {==}
    case C1{p}:
      move1_s(M.lead(p, sp, li), c, s, m, pr, t, f)
    case C2{p, q}:
      move2_s(M.lead(p, sp, li), q, sp, li, c, s, m, pr, t, f)
    case C3{p, q, y}:
      move3_s(M.lead(p, sp, li), q, y, sp, li, c, s, m, pr, t, f)

# The exit belt (cell 3) sells silicon to the sink
# -------------------------------------------------
#
# It reads no cell: on the full Work it only adds to the sold count.

def fw(g: M.Work, k: Nat) -> M.Work:
  match g:
    case M.Work{cells, d, td, so, wr, lo}:
      M.Work{cells, d, td, Nat.add(k, so), wr, lo}

def mw(k: Nat) -> M.Work:
  M.Work{Nil{}, Nil{}, Nil{}, k, False{}, False{}}

def lift3(g: M.Work, w: M.Work) -> M.Work:
  match g:
    case M.Work{cells, d, td, so, wr, lo}:
      match w:
        case M.Work{c2, d2, t2, so2, wr2, lo2}:
          M.Work{cells, d, td, Nat.add(so2, so), Bool.or(wr2, wr), lo}

def lift3m(g: M.Work, x: M.Moved) -> M.Moved:
  match x:
    case M.Moved{b, w}:
      M.Moved{b, lift3(g, w)}

def sink() -> M.Exit:
  M.Sink{}

def move1_ke(e: Bool, +p: U32, g: M.Work, +k: Nat) ->
    {M.one.go(M.exits(e, sink(), M.Silicon{}, fw(g, k)), M.Silicon{}, p, fw(g, k)) ==
     lift3m(g, M.one.go(M.exits(e, sink(), M.Silicon{}, mw(k)), M.Silicon{}, p, mw(k))) : M.Moved}:
  match e:
    case True{}:
      match g:
        case M.Work{cells, d, td, so, wr, lo}:
          {==}
    case False{}:
      match g:
        case M.Work{cells, d, td, so, wr, lo}:
          {==}

def move1_k(+p: U32, g: M.Work, +k: Nat) ->
    {M.move1(M.Silicon{}, p, sink(), fw(g, k)) == lift3m(g, M.move1(M.Silicon{}, p, sink(), mw(k))) : M.Moved}:
  move1_ke(U32.is_le(M.one(), p), p, g, k)

def move2_ke(e: Bool, +p: U32, +q: U32, +sp: U32, +li: U32, g: M.Work, +k: Nat) ->
    {M.two.go(M.exits(e, sink(), M.Silicon{}, fw(g, k)), M.Silicon{}, p, M.Silicon{}, q, sp, li, sink(), fw(g, k)) ==
     lift3m(g, M.two.go(M.exits(e, sink(), M.Silicon{}, mw(k)), M.Silicon{}, p, M.Silicon{}, q, sp, li, sink(), mw(k))) : M.Moved}:
  match e:
    case True{}:
      match g:
        case M.Work{cells, d, td, so, wr, lo}:
          move1_k(M.lead(q, sp, li), M.Work{cells, d, td, so, wr, lo}, 1n+k)
    case False{}:
      match g:
        case M.Work{cells, d, td, so, wr, lo}:
          {==}

def move2_k(+p: U32, +q: U32, +sp: U32, +li: U32, g: M.Work, +k: Nat) ->
    {M.move2(M.Silicon{}, p, M.Silicon{}, q, sp, li, sink(), fw(g, k)) ==
     lift3m(g, M.move2(M.Silicon{}, p, M.Silicon{}, q, sp, li, sink(), mw(k))) : M.Moved}:
  move2_ke(U32.is_le(M.one(), p), p, q, sp, li, g, k)

def move3_ke(e: Bool, +p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, g: M.Work, +k: Nat) ->
    {M.three.go(M.exits(e, sink(), M.Silicon{}, fw(g, k)), M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, y, sp, li, sink(), fw(g, k)) ==
     lift3m(g, M.three.go(M.exits(e, sink(), M.Silicon{}, mw(k)), M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, y, sp, li, sink(), mw(k))) : M.Moved}:
  match e:
    case True{}:
      match g:
        case M.Work{cells, d, td, so, wr, lo}:
          move2_k(M.lead(q, sp, li), y, sp, li, M.Work{cells, d, td, so, wr, lo}, 1n+k)
    case False{}:
      match g:
        case M.Work{cells, d, td, so, wr, lo}:
          {==}

def move3_k(+p: U32, +q: U32, +y: U32, +sp: U32, +li: U32, g: M.Work, +k: Nat) ->
    {M.move3(M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, y, sp, li, sink(), fw(g, k)) ==
     lift3m(g, M.move3(M.Silicon{}, p, M.Silicon{}, q, M.Silicon{}, y, sp, li, sink(), mw(k))) : M.Moved}:
  move3_ke(U32.is_le(M.one(), p), p, q, y, sp, li, g, k)

def roll_k(cl: CL, +nap: Nat, +sp: U32, +li: U32, g: M.Work) ->
    {M.roll(cload(M.Silicon{}, cl), nap, sp, sink(), li, fw(g, 0n)) ==
     lift3m(g, M.roll(cload(M.Silicon{}, cl), nap, sp, sink(), li, mw(0n))) : M.Moved}:
  match cl:
    case CE{}:
      match g:
        case M.Work{cells, d, td, so, wr, lo}:
          {==}
    case C1{p}:
      move1_k(M.lead(p, sp, li), g, 0n)
    case C2{p, q}:
      move2_k(M.lead(p, sp, li), q, sp, li, g, 0n)
    case C3{p, q, y}:
      move3_k(M.lead(p, sp, li), q, y, sp, li, g, 0n)
