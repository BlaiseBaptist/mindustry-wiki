import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidSums.bend as S
import ./FluidTurns.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./Timing.bend as T

# One maker of slag, oil or cryofluid with one belt in: the print's states, and the
# sums of FluidSums.bend that go with them.
# Written by explore/fluids/proof/pre.py from one.src.
#
# Block 0 is the maker, 1 the belt in, 2 the power node (it has no turn), 3 the belt
# outside that would bring the item (always empty; a feed holds the items itself).
# Any order of updates, any order of the maker's neighbours. The liquid runs off
# through pipes that are not in the model (GenPour says why that is enough).


# ---- The print and its states ----

def name(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      11n
    case C.Oil{}:
      14n
    case C.Cryo{}:
      8n

def size(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      1n
    case C.Oil{}:
      2n
    case C.Cryo{}:
      2n

def cost(z: C.Brew) -> Nat:
  match z:
    case C.Slag{}:
      110n
    case C.Oil{}:
      65n
    case C.Cryo{}:
      165n

def maker(+z: C.Brew) -> G.Maker:
  G.Maker{name(z), size(z), cost(z), True{}, C.span(z), C.gain(z), C.full(z), 10n, 3n, [1n, 0n], 1n, 0n}

def parts(+z: C.Brew, +ws: +List<B.Way>, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}, G.Track{s, False{}, Game.East{}, Some{0n}, False{}}, G.Fixed{}, G.Track{18790482, False{}, Game.East{}, f3, al}]

# The items on the belt, front first.
type Ride is Data:
  R0{}
  R1{p: U32}
  R2{p: U32, q: U32}
  R3{p: U32, q: U32, r: U32}

def belt1(r: Ride, +low: U32, +nap: Nat) -> G.Cell:
  match r:
    case R0{}:
      G.Belt{G.Empty{}, M.one(), nap}
    case R1{p}:
      G.Belt{G.One{0n, p}, low, 0n}
    case R2{p, q}:
      G.Belt{G.Two{0n, p, 0n, q}, low, 0n}
    case R3{p, q, y}:
      G.Belt{G.Three{0n, p, 0n, q, 0n, y}, low, 0n}

def nap1(r: Ride, +nap: Nat) -> Nat:
  match r:
    case R0{}:
      nap
    case R1{p}:
      0n
    case R2{p, q}:
      0n
    case R3{p, q, y}:
      0n

type St is Data:
  St{a: Nat, p: U32, turn: Nat, r: Ride, low: U32, n1: Nat, n3: Nat}

# What is only counted: see FluidSums. n: what was done up to now.
type Gh is Data:
  Gh{left: Nat, d: Nat, row: S.Row, f0: Nat, f1: Nat, n: Nat}

def cells(+z: C.Brew, +a: Nat, +p: U32, +turn: Nat, +r: Ride, +low: U32, +n1: Nat, +n3: Nat) -> +List<G.Cell>:
  [G.Craft{maker(z), [a, 0n], p, turn}, belt1(r, low, n1), G.Still{}, G.Belt{G.Empty{}, M.one(), n3}]

def work(+z: C.Brew, x: St, +rest: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case St{+a, +p, +turn, +r, +low, +n1, +n3}:
      G.Work{cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}}

# ---- What is true all the time ----

def In(+p: U32) -> Data:
  T.Below(p, M.one())

def Near(+o1: U32, +v: Nat, +p: U32, +e: Nat) -> Data:
  D.Near(o1, p, Nat.mul(e, v))

# Each item is where its deadline says, and so is the free room behind the last (low).
def Rides(+o1: U32, +v: Nat, r: Ride, row: S.Row, +low: U32) -> Data:
  match r row:
    case R0{} S.W0{}:
      Unit
    case R1{+p} S.W1{+e}:
      M.Both(M.Both(In(p), Near(o1, v, p, e)), Near(o1, v, low, e))
    case R2{+p, +q} S.W2{+e, +f}:
      M.Both(M.Both(In(p), Near(o1, v, p, e)), M.Both(M.Both(In(q), Near(o1, v, q, f)), Near(o1, v, low, f)))
    case R3{+p, +q, +y} S.W3{+e, +f, +i}:
      M.Both(M.Both(In(p), Near(o1, v, p, e)), M.Both(M.Both(In(q), Near(o1, v, q, f)), M.Both(M.Both(In(y), Near(o1, v, y, i)), Near(o1, v, low, i))))
    case _ _:
      Empty

# What was asked for is done, or behind (d).
def owes(t: Bool, +k: Nat, +c: Nat, +base: Nat, +left: Nat, +d: Nat, +n: Nat) -> Data:
  match t:
    case False{}:
      S.Paid(k, c, base, left, d, n)
    case True{}:
      S.Spent(k, base, d, n)

def Owes(+z: C.Brew, +k: Nat, +base: Nat, +left: Nat, +d: Nat, +n: Nat) -> Data:
  owes(C.by_tick(z), k, C.span(z), base, left, d, n)

# What the law counts in a tick that took the progress from p0 to p.
def seen_as(t: Bool, +z: C.Brew, +p0: U32, +p: U32) -> Bool:
  match t:
    case False{}:
      U32.is_lt(p, p0)
    case True{}:
      C.one_step(z, p0, p)

def seen(+z: C.Brew, +p0: U32, +p: U32) -> Nat:
  M.ones(seen_as(C.by_tick(z), z, p0, p))

# Before the maker's turn (f0 = 1) nothing is counted, after it no more than the law counts.
def Did(f0: Nat, +z: C.Brew, +p0: U32, +p: U32, +was: Nat, +n: Nat) -> Data:
  match f0:
    case 0n:
      T.Le(n, Nat.add(seen(z, p0, p), was))
    case 1n+x:
      M.Both({p == p0 : U32}, {n == was : Nat})

# In the first tick there is no power, and hardly anything is asked for.
def Cool(w: Bool, +k: Nat, +d: Nat) -> Data:
  match w:
    case True{}:
      Unit
    case False{}:
      T.Le(d, Nat.mul(1n, k))

def Good(+z: C.Brew, +w: Bool, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, x: St, y: Gh, +rest: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case St{+a, +p, +turn, +r, +low, +n1, +n3} Gh{+left, +d, +row, +f0, +f1, +n}:
      M.Both(U.Three(rest, done, nap1(r, n1), n3, f0, f1), M.Both(S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, f1, 0n), M.Both(M.Both(M.Both(Owes(z, k, base, left, d, n), C.Wound(z, left, p)), Did(f0, z, p0, p, was, n)), M.Both(Rides(o1, v, r, row, low), Cool(w, k, d)))))

def f0_of(y: Gh) -> Nat:
  match y:
    case Gh{left, d, row, f0, f1, n}:
      f0

# m: at most this many more turns.
def Few(+m: Nat, y: Gh, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(M.len(todo), f0_of(y)), m)

# x is such a state.
def Fine(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +m: Nat, +j: G.Work) -> Type:
  &x:St -> &y:Gh -> &rest:+List<Nat> -> &done:+List<Nat> -> {j == work(z, x, rest, done) : G.Work} & M.Both(Good(z, w, o1, v, k, E, h, g, l, base, was, p0, x, y, rest, done), Few(m, y, rest))

# A belt's step (Speed), E visits for the whole of it, and how far the last item is
# when there is no room behind it.
def Gear(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat) -> Data:
  M.Both(D.Speed(o1, gp, s, v, h), M.Both(T.Le(T.val(o1), Nat.mul(E, v)),
    M.Both(T.Le(Nat.add(T.val(gp), Nat.mul(Nat.sub(E, h), v)), T.val(o1)), M.Both(T.Le(E, Nat.add(Nat.sub(E, h), h)), T.Le(E, Nat.mul(3n, h))))))

def gear_speed(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, o: Gear(s, o1, gp, v, E, h)) -> D.Speed(o1, gp, s, v, h):
  (a, b) = o
  a

def gear_wide(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, o: Gear(s, o1, gp, v, E, h)) -> T.Le(T.val(o1), Nat.mul(E, v)):
  (a, (b, c)) = o
  b

# Wherever an item is, E visits are enough.
def anywhere(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +p: U32, +o: Gear(s, o1, gp, v, E, h)) -> Near(o1, v, p, E):
  A.le_trans(T.val(o1), Nat.mul(E, v), Nat.add(T.val(p), Nat.mul(E, v)), gear_wide(s, o1, gp, v, E, h, o), A.le_add_l(T.val(p), Nat.mul(E, v)))

def in_lead(+p: U32, +s: U32) -> In(M.lead(p, s, M.one())):
  D.cut_in(M.lower(M.rounded((p + s : U32)), M.one()))

def in_follow(+q: U32, +p: U32, +s: U32) -> In(M.follow(q, p, s, M.one())):
  D.cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one()))

def swap_few(+rest: +List<Nat>, +f: Nat, +m: Nat, +o: T.Le(Nat.add(M.len(rest), f), m)) -> T.Le(Nat.add(M.len(M.swap(rest)), f), m):
  %Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), O.len_swap(rest)) : T.Le(Nat.add(_, f), m)
  o

# A later deadline fits too.
def further(+s: U32, +gp: U32, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +p: U32, +e: Nat, +gear: Gear(s, o1, gp, v, E, h), +o: Near(o1, v, p, e)) -> Near(o1, v, p, Nat.add(e, h)):
  D.longer(o1, p, v, e, Nat.add(e, h), o, A.le_add_r(e, h))

# New deadlines: E, E + h, E + 2 h fit wherever the items are.
def rides_anew(r: Ride, row: S.Row, +s: U32, +gp: U32, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +gear: Gear(s, o1, gp, v, E, h), o: Rides(o1, v, r, row, low)) -> Rides(o1, v, r, S.anew(row, E, h), low):
  match r row:
    case R0{} S.W0{}:
      Unit{}
    case R1{+p} S.W1{e}:
      ((i, a), b) = o
      ((i, anywhere(s, o1, gp, v, E, h, p, gear)), anywhere(s, o1, gp, v, E, h, low, gear))
    case R2{+p, +q} S.W2{e, f}:
      ((i, a), ((j, b), c)) = o
      ((i, anywhere(s, o1, gp, v, E, h, p, gear)), ((j, further(s, gp, o1, v, E, h, q, E, gear, anywhere(s, o1, gp, v, E, h, q, gear))), further(s, gp, o1, v, E, h, low, E, gear, anywhere(s, o1, gp, v, E, h, low, gear))))
    case R3{+p, +q, +y} S.W3{e, f, i}:
      ((i1, a), ((i2, b), ((i3, c), d))) = o
      ((i1, anywhere(s, o1, gp, v, E, h, p, gear)), ((i2, further(s, gp, o1, v, E, h, q, E, gear, anywhere(s, o1, gp, v, E, h, q, gear))),
        ((i3, further(s, gp, o1, v, E, h, y, Nat.add(E, h), gear, further(s, gp, o1, v, E, h, y, E, gear, anywhere(s, o1, gp, v, E, h, y, gear)))),
          further(s, gp, o1, v, E, h, low, Nat.add(E, h), gear, further(s, gp, o1, v, E, h, low, E, gear, anywhere(s, o1, gp, v, E, h, low, gear))))))
    case R0{} S.W1{e}:
      Empty.absurd(Rides(o1, v, R0{}, S.W1{E}, low), o)
    case R0{} S.W2{e, f}:
      Empty.absurd(Rides(o1, v, R0{}, S.W2{E, Nat.add(E, h)}, low), o)
    case R0{} S.W3{e, f, i}:
      Empty.absurd(Rides(o1, v, R0{}, S.W3{E, Nat.add(E, h), Nat.add(Nat.add(E, h), h)}, low), o)
    case R1{p} S.W0{}:
      Empty.absurd(Rides(o1, v, R1{p}, S.W0{}, low), o)
    case R1{p} S.W2{e, f}:
      Empty.absurd(Rides(o1, v, R1{p}, S.W2{E, Nat.add(E, h)}, low), o)
    case R1{p} S.W3{e, f, i}:
      Empty.absurd(Rides(o1, v, R1{p}, S.W3{E, Nat.add(E, h), Nat.add(Nat.add(E, h), h)}, low), o)
    case R2{p, q} S.W0{}:
      Empty.absurd(Rides(o1, v, R2{p, q}, S.W0{}, low), o)
    case R2{p, q} S.W1{e}:
      Empty.absurd(Rides(o1, v, R2{p, q}, S.W1{E}, low), o)
    case R2{p, q} S.W3{e, f, i}:
      Empty.absurd(Rides(o1, v, R2{p, q}, S.W3{E, Nat.add(E, h), Nat.add(Nat.add(E, h), h)}, low), o)
    case R3{p, q, y} S.W0{}:
      Empty.absurd(Rides(o1, v, R3{p, q, y}, S.W0{}, low), o)
    case R3{p, q, y} S.W1{e}:
      Empty.absurd(Rides(o1, v, R3{p, q, y}, S.W1{E}, low), o)
    case R3{p, q, y} S.W2{e, f}:
      Empty.absurd(Rides(o1, v, R3{p, q, y}, S.W2{E, Nat.add(E, h)}, low), o)

def rides_kept(+r: Ride, +row: S.Row, +two: S.Row, +s: U32, +gp: U32, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +gear: Gear(s, o1, gp, v, E, h), o: Rides(o1, v, r, row, low), or: S.Kept(row, two, E, h)) -> Rides(o1, v, r, two, low):
  match or:
    case Inl{same}:
      %same : Rides(o1, v, r, _, low)
      o
    case Inr{new}:
      %new : Rides(o1, v, r, _, low)
      rides_anew(r, row, s, gp, o1, v, E, h, low, gear, o)
