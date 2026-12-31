import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PulvClock.bend as C
import ./PulvSums.bend as S
import ./PulvTurns.bend as U
import ./Timing.bend as T

# One pulverizer with an unset sorter and a power node (3 by 1): its states and
# what is true of them all the time. Written by explore/pulver/proof/pre.py from
# one.src, after PressOne of claude/bend2-graphite.
#
# Block 0 is the pulverizer, 1 the sorter, 2 the node, 3 the belt outside that
# brings scrap from the north, 4 the belt outside that takes sand to the south,
# 5 the belt before 3 (always empty; the feed holds the scrap itself), 6 takes
# the sand. Any order of updates, both timings.


# ---- The print and its states ----

def oven() -> G.Maker:
  Rs.pulverizer()

def sides() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}]

def parts(+t: M.Timing, +s: U32, +s2: U32) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(t), C.full(t), sides()}, G.Gate{B.Sort{}, None{}, B.Four{Some{2n}, Some{3n}, Some{0n}, Some{4n}}}, G.Fixed{},
    G.Track{s, False{}, Game.South{}, Some{1n}, False{}}, G.Track{s2, False{}, Game.South{}, Some{6n}, False{}}, G.Track{s2, False{}, Game.South{}, Some{3n}, True{}}, G.Sink{0n}]

# The scrap on the belt in, front first, and the sand on the belt out.
type Ride is Data:
  R0{}
  R1{p: U32}
  R2{p: U32, q: U32}
  R3{p: U32, q: U32, r: U32}

type Out is Data:
  O0{}
  O1{x: U32}

def len(r: Ride) -> Nat:
  match r:
    case R0{}:
      0n
    case R1{p}:
      1n
    case R2{p, q}:
      2n
    case R3{p, q, z}:
      3n

def out(u: Out) -> Nat:
  match u:
    case O0{}:
      0n
    case O1{x}:
      1n

def belt1(r: Ride, +low: U32, +nap: Nat) -> G.Cell:
  match r:
    case R0{}:
      G.Belt{G.Empty{}, M.one(), nap}
    case R1{p}:
      G.Belt{G.One{1n, p}, low, 0n}
    case R2{p, q}:
      G.Belt{G.Two{1n, p, 1n, q}, low, 0n}
    case R3{p, q, z}:
      G.Belt{G.Three{1n, p, 1n, q, 1n, z}, low, 0n}

def belt2(u: Out, +low: U32, +nap: Nat) -> G.Cell:
  match u:
    case O0{}:
      G.Belt{G.Empty{}, M.one(), nap}
    case O1{x}:
      G.Belt{G.One{0n, x}, low, 0n}

def nap1(r: Ride, +nap: Nat) -> Nat:
  match r:
    case R0{}:
      nap
    case R1{p}:
      0n
    case R2{p, q}:
      0n
    case R3{p, q, z}:
      0n

def nap2(u: Out, +nap: Nat) -> Nat:
  match u:
    case O0{}:
      nap
    case O1{x}:
      0n

type St is Data:
  St{a: Nat, p: U32, turn: Nat, r: Ride, low1: U32, n1: Nat, u: Out, low2: U32, n2: Nat, n3: Nat, sold: Nat}

# What is only counted: see PulvSums. left: ticks the craft has to go at most.
# eo: visits until the sand is off the belt out. y: 1 if there was work this tick.
type Gh is Data:
  Gh{left: Nat, w: Nat, d: Nat, e: Nat, eo: Nat, y: Nat, f0: Nat, f1: Nat, f2: Nat}

def cells(+a: Nat, +p: U32, +turn: Nat, +r: Ride, +low1: U32, +n1: Nat, +u: Out, +low2: U32, +n2: Nat, +n3: Nat) -> +List<G.Cell>:
  [G.Craft{oven(), [0n, a], p, turn}, G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, belt1(r, low1, n1), belt2(u, low2, n2), G.Belt{G.Empty{}, M.one(), n3}, G.Still{}]

def work(x: St, +todo: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      G.Work{cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, todo, sold, False{}, False{}}

# ---- What is true all the time ----

def In(+p: U32) -> Data:
  T.Below(p, M.one())

def Riding(+o1: U32, +v: Nat, r: Ride, +e: Nat) -> Data:
  match r:
    case R0{}:
      {e == 29n : Nat}
    case R1{+p}:
      M.Both(In(p), D.Near(o1, p, Nat.mul(e, v)))
    case R2{+p, +q}:
      M.Both(M.Both(In(p), D.Near(o1, p, Nat.mul(e, v))), In(q))
    case R3{+p, +q, +z}:
      M.Both(M.Both(In(p), D.Near(o1, p, Nat.mul(e, v))), M.Both(In(q), In(z)))

# While the belt is empty and still has its turn, no scrap waits outside.
def Dry(r: Ride, f1: Nat, +l: Nat) -> Data:
  match r:
    case R0{}:
      match f1:
        case 0n:
          Unit
        case 1n+x:
          {l == 0n : Nat}
    case R1{p}:
      Unit
    case R2{p, q}:
      Unit
    case R3{p, q, z}:
      Unit

# The sand is off the belt before the next is made.
def Leaving(+o1: U32, +v: Nat, u: Out, +eo: Nat, +w: Nat, +f0: Nat, +f2: Nat) -> Data:
  match u:
    case O0{}:
      Unit
    case O1{+x}:
      M.Both(M.Both(In(x), D.Near(o1, x, Nat.mul(eo, v))), M.Both(T.Le(1n, eo), T.Le(Nat.add(eo, f0), Nat.add(w, f2))))

# The progress a full tick of work leads to from p0, as GenLaw.paced counts it.
def turned(+t: M.Timing, +p0: U32) -> U32:
  C.cut(M.pick(U32.is_lt(C.stepped(t, p0), C.full(t)), C.stepped(t, p0), (C.stepped(t, p0) - C.full(t) : U32)))

# p0: the progress at the start of the tick.
def Pace(+t: M.Timing, f0: Nat, y: Nat, +p0: U32, +p: U32) -> Data:
  match f0 y:
    case 0n 0n:
      Unit
    case 0n 1n:
      {p == turned(t, p0) : U32}
    case 0n 2n+x:
      M.Yes(False{})
    case 1n+x +z:
      M.Both({p == p0 : U32}, {z == 0n : Nat})

# In the very first tick there is no power yet, but then nothing is behind either.
def Chill(warm: Bool, f0: Nat, +k: Nat, +d: Nat) -> Data:
  match warm f0:
    case True{} z:
      Unit
    case False{} 0n:
      Unit
    case False{} 1n+x:
      T.Le(d, Nat.mul(80n, k))

def Made(+t: M.Timing, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +had: Nat, +a: Nat, +p: U32, +left: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +y: Nat, +f0: Nat, +f1: Nat, +made: Nat) -> Data:
  M.Both(S.Stock(k, g, l, a, w, d, n, e, f0, f1), M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, made)), C.Wound(t, left, w, p)))

def Good(+t: M.Timing, +tk: B.Tick, +o1: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, x: St, y: Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} Gh{+left, +w, +d, +e, +eo, +y1, +f0, +f1, +f2}:
      M.Both(U.Five(todo, done, nap1(r, n1), nap2(u, n2), n3, f0, f1, f2), M.Both(Made(t, k, g, l, base, had, a, p, left, w, d, len(r), e, y1, f0, f1, Nat.add(out(u), Nat.add(sold, was))),
        M.Both(M.Both(Pace(t, f0, y1, p0, p), Chill(B.warm_of(tk), f0, k, d)), M.Both(M.Both(Riding(o1, v, r, e), Dry(r, f1, l)), Leaving(o1, v, u, eo, w, f0, f2)))))

def f0_of(y: Gh) -> Nat:
  match y:
    case Gh{left, w, d, e, eo, y1, f0, f1, f2}:
      f0

# m: at most this many more turns.
def Few(+m: Nat, y: Gh, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(M.len(todo), f0_of(y)), m)

# z is such a state.
def Fine(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +m: Nat, +z: G.Work) -> Type:
  &x:St -> &y:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {z == work(x, todo, done) : G.Work} & M.Both(Good(t, tk, o1, v, k, g, l, base, was, p0, had, x, y, todo, done), Few(m, y, todo))

# A belt's step, and that 29 of them are enough.
def Gear(+s: U32, +o1: U32, +gp: U32, +v: Nat) -> Data:
  M.Both(D.Speed(o1, gp, s, v, 12n), T.Le(T.val(o1), Nat.mul(29n, v)))

def gear_speed(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Gear(s, o1, gp, v)) -> D.Speed(o1, gp, s, v, 12n):
  (a, b) = h
  a

def gear_wide(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Gear(s, o1, gp, v)) -> T.Le(T.val(o1), Nat.mul(29n, v)):
  (a, b) = h
  b

def in_lead(+p: U32, +s: U32) -> In(M.lead(p, s, M.one())):
  D.cut_in(M.lower(M.rounded((p + s : U32)), M.one()))

def in_follow(+q: U32, +p: U32, +s: U32) -> In(M.follow(q, p, s, M.one())):
  D.cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one()))

# Wherever an item is, 29 steps are enough.
def anywhere(+s: U32, +o1: U32, +gp: U32, +v: Nat, +p: U32, +h: Gear(s, o1, gp, v)) -> D.Near(o1, p, Nat.mul(29n, v)):
  A.le_trans(T.val(o1), Nat.mul(29n, v), Nat.add(T.val(p), Nat.mul(29n, v)), gear_wide(s, o1, gp, v, h), A.le_add_l(T.val(p), Nat.mul(29n, v)))

def ones_yes(+n: Nat, +c: Bool, +e: {Nat.is_eq(n, 60n) == c : Bool}) -> {O.rests(n) == M.ones(c) : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(n, 60n), c, e)

def swap_few(+rest: +List<Nat>, +f: Nat, +m: Nat, +h: T.Le(Nat.add(M.len(rest), f), m)) -> T.Le(Nat.add(M.len(M.swap(rest)), f), m):
  %Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), O.len_swap(rest)) : T.Le(Nat.add(_, f), m)
  h

def pred_step(e: Nat, h: T.Le(1n, e)) -> T.Le(1n+A.pred(e), e):
  match e:
    case 0n:
      Empty.absurd(T.Le(1n+A.pred(0n), 0n), M.clash(h))
    case 1n++x:
      A.le_refl(x)
