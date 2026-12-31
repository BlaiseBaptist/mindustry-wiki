import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./GenWetRecipes.bend as Wr
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastTurns.bend as U
import ./Timing.bend as T

# One plastanium compressor with a belt in, a belt out and a node (2 by 4): what each block does
# in its turn, and that the sums of PlastSums.bend go with it.
# Written by explore/plast/proof/pre.py from one.src.
#
# Block 0 is the compressor, 1 the belt in, 2 the belt out, 3 the power node, 4 the belt
# outside that would bring the titanium (always empty; a feed holds the titanium itself),
# 5 takes the plastanium. Any order of updates, any order of the compressor's neighbours,
# both timings. wb: the ticks it has worked before this one, p0: its progress before it.
# From explore/graphite/proof/one.src of claude/bend2-graphite fb20c37a.


# ---- The print and its states ----

def press() -> G.Maker:
  Wr.plastanium_compressor()

def sides(+o: Fo.Three) -> +List<B.Way>:
  Fo.three(o, B.Way{1n, Game.South{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.North{}})

def parts(+t: M.Timing, +o: Fo.Three, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(t), C.full(t), sides(o)}, G.Track{s, False{}, Game.North{}, Some{0n}, False{}},
    G.Track{s, False{}, Game.East{}, Some{5n}, False{}}, G.Fixed{}, G.Track{s, False{}, Game.North{}, f3, al}, G.Sink{1n}]

# The titanium on the belt in, front first, and the plastanium on the belt out.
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
      G.Belt{G.One{0n, p}, low, 0n}
    case R2{p, q}:
      G.Belt{G.Two{0n, p, 0n, q}, low, 0n}
    case R3{p, q, z}:
      G.Belt{G.Three{0n, p, 0n, q, 0n, z}, low, 0n}

def belt2(u: Out, +low: U32, +nap: Nat) -> G.Cell:
  match u:
    case O0{}:
      G.Belt{G.Empty{}, M.one(), nap}
    case O1{x}:
      G.Belt{G.One{1n, x}, low, 0n}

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

# What is only counted: see PlastSums.
type Gh is Data:
  Gh{left: Nat, wait: Nat, d: Nat, e: Nat, eo: Nat, f0: Nat, f1: Nat, f2: Nat}

def cells(+a: Nat, +p: U32, +turn: Nat, +r: Ride, +low1: U32, +n1: Nat, +u: Out, +low2: U32, +n2: Nat, +n3: Nat) -> +List<G.Cell>:
  [G.Craft{press(), [a, 0n], p, turn}, belt1(r, low1, n1), belt2(u, low2, n2), G.Still{}, G.Belt{G.Empty{}, M.one(), n3}, G.Still{}]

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

# While the belt is empty and still has its turn, no titanium waits outside.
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

# The plastanium is off the belt before the next is made.
def Leaving(+o1: U32, +v: Nat, u: Out, +eo: Nat, +wait: Nat, +f0: Nat, +f2: Nat) -> Data:
  match u:
    case O0{}:
      Unit
    case O1{+x}:
      M.Both(M.Both(In(x), D.Near(o1, x, Nat.mul(eo, v))), M.Both(T.Le(1n, eo), T.Le(Nat.add(eo, f0), Nat.add(wait, f2))))

def Made(+t: M.Timing, +wm: Bool, +wb: Nat, +p0: U32, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat, +s: Nat) -> Data:
  M.Both(S.Stock(k, g, l, a, left, d, n, e, f0, f1), M.Both(S.Pay(t, wm, k, base, left, d, s, wb, p0, p, f0), C.Wound(t, left, wait, p)))

def Good(+t: M.Timing, +o1: U32, +v: Nat, +k: Nat, +wm: Bool, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, x: St, y: Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      M.Both(U.Five(todo, done, nap1(r, n1), nap2(u, n2), n3, f0, f1, f2), M.Both(Made(t, wm, wb, p0, k, g, l, base, was, a, p, left, wait, d, len(r), e, f0, f1, Nat.add(out(u), Nat.add(sold, was))),
        M.Both(M.Both(Riding(o1, v, r, e), Dry(r, f1, l)), Leaving(o1, v, u, eo, wait, f0, f2))))

def f0_of(y: Gh) -> Nat:
  match y:
    case Gh{left, wait, d, e, eo, f0, f1, f2}:
      f0

# m: at most this many more turns.
def Few(+m: Nat, y: Gh, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(M.len(todo), f0_of(y)), m)

# w is such a state.
def Fine(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +m: Nat, +w: G.Work) -> Type:
  &x:St -> &y:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {w == work(x, todo, done) : G.Work} & M.Both(Good(t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, x, y, todo, done), Few(m, y, todo))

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

