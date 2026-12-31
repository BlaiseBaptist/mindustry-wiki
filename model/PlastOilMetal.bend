import Base
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidOne.bend as Q0
import ./FourRuns.bend as Fo
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./Timing.bend as T

# The compressor's half of plastanium with its own oil: what is true of it all the time.
# PlastOne.bend's facts, beside any state qz of the press's half with cz0 and cz1 for
# whether the press and its belt still have their turn. Fine: a turn of a block of this half
# changes nothing of the other. Written by explore/plastoil/join/join.py from metal.src.

def work(+zz: Z.Brew, +qz: Q0.St, x: P0.St, +todo: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, todo, sold, False{}, False{}}

def Good(+qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o1: U32, +v: Nat, +k: Nat, +wm: Bool, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, x: P0.St, y: P0.Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case P0.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P0.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      M.Both(V.Five(qz, cz0, cz1, todo, done, P0.nap1(r, n1), P0.nap2(u, n2), n3, f0, f1, f2), M.Both(P0.Made(t, wm, wb, p0, k, g, l, base, was, a, p, left, wait, d, P0.len(r), e, f0, f1, Nat.add(P0.out(u), Nat.add(sold, was))),
        M.Both(M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), P0.Leaving(o1, v, u, eo, wait, f0, f2))))

# w is such a state.
def Fine(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +m: Nat, +w: G.Work) -> Type:
  &x:P0.St -> &y:P0.Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {w == work(zz, qz, x, todo, done) : G.Work} & M.Both(Good(qz, cz0, cz1, t, o1, v, k, B.warm_of(tk), wb, p0, g, l, base, was, x, y, todo, done), P0.Few(m, y, todo))
