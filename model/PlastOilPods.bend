import Base
import ./Blocks.bend as B
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FourRuns.bend as Fo
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as C
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./Timing.bend as T

# The press's half of plastanium with its own oil: what is true of it all the time.
# FluidOne.bend's facts, beside any state xc of the compressor's half with hc0, hc1 and
# hc2 for whether the compressor and its two belts still have their turn.
# Written by explore/plastoil/join/join.py from pods.src.

def work(+xc: P0.St, +z: C.Brew, x: Q0.St, +rest: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case Q0.St{+a, +p, +turn, +r, +low, +n1, +n3}:
      G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}

# What was asked for is done, or behind (d).
def owes(t: Bool, +k: Nat, +c: Nat, +base: Nat, +left: Nat, +d: Nat, +n: Nat) -> Data:
  Q0.owes(t, k, c, base, left, d, n)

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

# Before the press's turn (f0 = 1) nothing is counted, after it no more than the law counts.
def Did(f0: Nat, +z: C.Brew, +p0: U32, +p: U32, +was: Nat, +n: Nat) -> Data:
  match f0:
    case 0n:
      T.Le(n, Nat.add(seen(z, p0, p), was))
    case 1n+x:
      M.Both({p == p0 : U32}, {n == was : Nat})

def Good(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +w: Bool, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, x: Q0.St, y: Q0.Gh, +rest: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case Q0.St{+a, +p, +turn, +r, +low, +n1, +n3} Q0.Gh{+left, +d, +row, +f0, +f1, +n}:
      M.Both(V.Three(xc, hc0, hc1, hc2, rest, done, Q0.nap1(r, n1), n3, f0, f1), M.Both(S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, f1, 0n),
        M.Both(M.Both(M.Both(Owes(z, k, base, left, d, n), C.Wound(z, left, p)), Did(f0, z, p0, p, was, n)), M.Both(Q0.Rides(o1, v, r, row, low), Q0.Cool(w, k, d)))))

# x is such a state.
def Fine(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +m: Nat, +j: G.Work) -> Type:
  &x:Q0.St -> &y:Q0.Gh -> &rest:+List<Nat> -> &done:+List<Nat> -> {j == work(xc, z, x, rest, done) : G.Work} & M.Both(Good(xc, hc0, hc1, hc2, z, w, o1, v, k, E, h, g, l, base, was, p0, x, y, rest, done), Q0.Few(m, y, rest))
