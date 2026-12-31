import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidOne.bend as Q0
import ./FourRuns.bend as Fo
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as Z
import ./PlastOilMetal.bend as P
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./Timing.bend as T

# The plastanium compressor's turn, beside the spore press.
# Written by explore/plastoil/join/join.py from explore/plast/proof/craft.src.

def dump_same(f: Bool, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +w: G.Work) ->
    {G.dump(f, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Moved{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}, w}) == G.Moved{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}, w} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}


# After its turn the compressor is a new state.
def press_ends(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a0: Nat, +pz: U32, +t0: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), made: P0.Made(t, B.warm_of(tk), wb, p0, k, g, l, base, was, a, p, left, wait, d, P0.len(r), e, 0n, f1, Nat.add(P0.out(u), Nat.add(sold, was))),
  rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), lv: P0.Leaving(o1, v, u, eo, wait, 0n, f2), few: T.Le(Nat.add(M.len(rest), 0n), m)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Moved{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}, G.Work{K.cells(zz, qz, a0, pz, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  %Equal.sym(G.Moved, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Moved{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}, G.Work{K.cells(zz, qz, a0, pz, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}), G.Moved{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}, G.Work{K.cells(zz, qz, a0, pz, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, dump_same(B.fire_of(tk), zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, G.Work{K.cells(zz, qz, a0, pz, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})) :
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, _))
  (P0.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P0.Gh{left, wait, d, e, eo, 0n, f1, f2}, (rest, (0n <> done, ({==}, ((five, (made, (rid, lv))), few))))))

# ---- Where the plastanium goes ----

def next_turn(o: Fo.Three) -> Nat:
  match o:
    case Fo.H1{Fo.T12{}}:
      2n
    case Fo.H1{Fo.T21{}}:
      3n
    case Fo.H2{Fo.T12{}}:
      1n
    case Fo.H2{Fo.T21{}}:
      1n
    case Fo.H3{Fo.T12{}}:
      3n
    case Fo.H3{Fo.T21{}}:
      2n


# Onto the belt out, whatever the order of the neighbours and whoever's turn it is: the belt in faces the compressor.
def goes_out(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, qz: Q0.St, +t: M.Timing, o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +a: Nat, +p: U32, turn: Nat, r: P0.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +at: Nat) ->
    {G.unload(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), turn, G.only(1n, None{}), G.Work{K.cells(zz, qz, a, p, at, r, low1, n1, P0.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}) ==
      Some{G.Sent{next_turn(o), 1n, G.Work{K.cells(zz, qz, a, p, at, r, low1, n1, P0.O1{268435456}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 2n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}:
  match qz o turn r:
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 0n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 0n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 0n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 0n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 1n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 1n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 1n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 1n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 2n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 2n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 2n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 2n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 3n+x P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 3n+x P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 3n+x P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T12{}} 3n+x P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 0n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 0n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 0n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 0n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 1n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 1n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 1n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 1n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 2n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 2n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 2n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 2n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 3n+x P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 3n+x P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 3n+x P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H1{Fo.T21{}} 3n+x P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 0n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 0n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 0n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 0n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 1n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 1n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 1n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 1n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 2n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 2n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 2n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 2n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 3n+x P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 3n+x P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 3n+x P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T12{}} 3n+x P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 0n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 0n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 0n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 0n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 1n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 1n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 1n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 1n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 2n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 2n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 2n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 2n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 3n+x P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 3n+x P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 3n+x P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H2{Fo.T21{}} 3n+x P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 0n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 0n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 0n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 0n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 1n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 1n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 1n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 1n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 2n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 2n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 2n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 2n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 3n+x P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 3n+x P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 3n+x P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T12{}} 3n+x P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 0n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 0n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 0n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 0n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 1n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 1n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 1n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 1n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 2n P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 2n P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 2n P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 2n P0.R3{p1, p2, p3}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 3n+x P0.R0{}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 3n+x P0.R1{p1}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 3n+x P0.R2{p1, p2}:
      {==}
    case Q0.St{za, zp, zt, zr, zl, zn1, zn3} Fo.H3{Fo.T21{}} 3n+x P0.R3{p1, p2, p3}:
      {==}

# ---- Small sums ----

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def still_room(wait: Nat, +eo: Nat, +f2: Nat, h: T.Le(Nat.add(eo, 1n), Nat.add(wait, f2))) -> T.Le(Nat.add(eo, 0n), Nat.add(A.pred(wait), f2)):
  match wait:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}], [eo, f2], (h, Unit{}), {==})
    case 1n++w:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}], [eo, w, f2], (h, Unit{}), {==})

def leaving_on(u: P0.Out, +o1: U32, +v: Nat, +eo: Nat, +wait: Nat, +f2: Nat, h: P0.Leaving(o1, v, u, eo, wait, 1n, f2)) -> P0.Leaving(o1, v, u, eo, A.pred(wait), 0n, f2):
  match u:
    case P0.O0{}:
      Unit{}
    case P0.O1{+x}:
      (a, (b, c)) = h
      (a, (b, still_room(wait, eo, f2, c)))

def leaving_idle(u: P0.Out, +o1: U32, +v: Nat, +eo: Nat, +wait: Nat, +f2: Nat, h: P0.Leaving(o1, v, u, eo, wait, 1n, f2)) -> P0.Leaving(o1, v, u, eo, wait, 0n, f2):
  match u:
    case P0.O0{}:
      Unit{}
    case P0.O1{+x}:
      (a, (b, c)) = h
      (a, (b, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}], [eo, wait, f2], (c, Unit{}), {==})))

def fewer(+x: Nat, +m: Nat, +h: T.Le(Nat.add(x, 1n), m)) -> T.Le(Nat.add(x, 0n), m):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}], [x, m], (h, Unit{}), {==})

def woken_sum(+x: Nat, +y: Nat, +m: Nat, +h: T.Le(x, Nat.add(1n, y)), +g: T.Le(Nat.add(y, 1n), m)) -> T.Le(Nat.add(x, 0n), m):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.K{1n}}, T.V{1n}}], [x, m, y], (h, (g, Unit{})), {==})

def out_time(+f: Nat) -> T.Le(Nat.add(29n, 0n), Nat.add(40n, f)):
  T.lin(T.Claim{T.Plus{T.K{29n}, T.K{0n}}, T.Plus{T.K{40n}, T.V{0n}}}, [], [f], Unit{}, {==})

def woken_few(b: Bool, +rest: +List<Nat>, +m: Nat, +h: T.Le(Nat.add(M.len(rest), 1n), m)) -> T.Le(Nat.add(M.len(M.wake(b, 2n, rest)), 0n), m):
  +c = b
  woken_sum(M.len(M.wake(c, 2n, rest)), M.len(rest), m, O.len_woke(c, 2n, rest), h)

# A craft can't end while plastanium is on the belt out.
def no_wait(+eo: Nat, +f2: Nat, +some: T.Le(1n, eo), +most: T.Le(f2, 1n), +h: T.Le(Nat.add(eo, 1n), Nat.add(0n, f2))) -> T.Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}], [eo, f2], (some, (most, (h, Unit{}))), {==})

def blocked(wait: Nat, +t: M.Timing, +left: Nat, +p: U32, +eo: Nat, +f2: Nat, +some: T.Le(1n, eo), +most: T.Le(f2, 1n), +h: T.Le(Nat.add(eo, 1n), Nat.add(wait, f2)), w: C.Wound(t, left, wait, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> Empty:
  match wait:
    case 0n:
      M.clash(no_wait(eo, f2, some, most, h))
    case 1n++j:
      A.true_false(Equal.trans(Bool, True{}, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), True{}, C.calm_on(t, left, j, p, w)), ends))

# ---- A craft in work ----


def no_left(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat, st: S.Stock(k, g, l, a, 0n, d, n, e, f0, f1)) -> Empty:
  ((x, y), z) = st
  M.clash(y)

def goes_on_by(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +c: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), paid: @+y:Nat -> @+less:T.Le(d, Nat.add(y, Nat.mul(1n, k))) -> S.Pay(t, B.warm_of(tk), k, base, c, y, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, C.cut(C.stepped(t, p)), 0n), rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), few: T.Le(Nat.add(M.len(rest), 1n), m),
  wound: C.Wound(t, c, A.pred(wait), C.cut(C.stepped(t, p))), did: S.Worked(k, g, l, 2n+b, c, d, P0.len(r), e, f1, Nat.mul(1n, k))) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Moved{G.Craft{K.press(), [2n+b, 0n, 0n, 0n], C.cut(C.stepped(t, p)), turn}, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (+less, st) = both
  press_ends(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, 2n+b, p, turn, 2n+b, C.cut(C.stepped(t, p)), turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, c, A.pred(wait), y, e, eo, f1, f2, rest, done, m,
    five, (st, (paid(y, less), wound)), rid, leaving_on(u, o1, v, eo, wait, f2, lv), fewer(M.len(rest), m, few))

# A tick of it. With one tick left at least, a craft of the floats may still take one more.
def goes_on(left: Nat, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 2n+b, left, d, P0.len(r), e, 1n, f1), +paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, 1n), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Moved{G.Craft{K.press(), [2n+b, 0n, 0n, 0n], C.cut(C.stepped(t, p)), turn}, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  match left:
    case 0n:
      Empty.absurd(P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Moved{G.Craft{K.press(), [2n+b, 0n, 0n, 0n], C.cut(C.stepped(t, p)), turn}, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))), no_left(k, g, l, 2n+b, d, P0.len(r), e, 1n, f1, st))
    case 1n:
      +both = {C.wound_on(t, 1n, wait, p, wound, on) : M.Both({t == M.Float{} : M.Timing}, C.Wound(t, 1n, A.pred(wait), C.cut(C.stepped(t, p))))}
      +its = {T.first({t == M.Float{} : M.Timing}, C.Wound(t, 1n, A.pred(wait), C.cut(C.stepped(t, p))), both) : {t == M.Float{} : M.Timing}}
      goes_on_by(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, 1n, wait, d, e, eo, f1, f2, rest, done, m, five,
        +y => +less => S.pay_late(t, B.warm_of(tk), k, base, 1n, d, y, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, less, on, its, paid), rid, lv, few,
        T.second({t == M.Float{} : M.Timing}, C.Wound(t, 1n, A.pred(wait), C.cut(C.stepped(t, p))), both),
        S.stock_late(k, g, l, b, 1n, d, P0.len(r), e, f1, st))
    case 2n++j:
      goes_on_by(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, 1n+j, wait, d, e, eo, f1, f2, rest, done, m, five,
        +y => +less => S.pay_work(t, B.warm_of(tk), k, base, 1n+j, d, y, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, less, on, paid), rid, lv, few,
        C.wound_on(t, 2n+j, wait, p, wound, on),
        S.stock_work(k, g, l, b, 1n+j, d, P0.len(r), e, f1, A.zero_le(j), st))

# Its end: the plastanium goes on the empty belt out.

def over_by(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v),
  +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), n2, n3, 0n, f1, f2), paid: S.Pay(t, B.warm_of(tk), k, base, 1n, d, Nat.add(sold, was), wb, p0, p, 1n), +wound: C.Wound(t, 60n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +few: T.Le(Nat.add(M.len(rest), 1n), m),
  +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), did: S.Worked(k, g, l, b, 60n, d, P0.len(r), e, f1, Nat.mul(1n, k))) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Moved{G.Craft{K.press(), [b, 0n, 0n, 0n], C.cut((C.stepped(t, p) - C.full(t) : U32)), next_turn(o)}, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, P0.O1{268435456}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 2n, rest), sold, False{}, False{}}}))):
  (+y, both) = did
  (+less, st) = both
  +todo = {M.wake(Nat.is_eq(n2, 60n), 2n, rest) : +List<Nat>}
  press_ends(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, 2n+b, p, turn, b, C.cut((C.stepped(t, p) - C.full(t) : U32)), next_turn(o), P0.O1{268435456}, M.one(), 0n, g, l, base, was, r, low1, n1, n3, sold, 60n, 40n, y, e, 29n, f1, L.count(todo, 2n), todo, done, m,
    V.five_woke2(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), n2, n3, 0n, f1, f2, five), (st, (S.pay_over(t, B.warm_of(tk), k, base, d, y, Nat.add(sold, was), wb, p0, p, less, ends, paid), wound)), rid,
    (({==}, P0.anywhere(s, o1, gp, v, 268435456, gear)), ({==}, out_time(L.count(todo, 2n)))), woken_few(Nat.is_eq(n2, 60n), rest, m, few))

def craft_over(u: P0.Out, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +most: T.Le(f2, 1n), +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 2n+b, left, d, P0.len(r), e, 1n, f1), +paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, 1n), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.crafted(G.unload(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), turn, G.only(1n, None{}), G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), K.press(), [b, 0n, 0n, 0n], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match u:
    case P0.O0{}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), turn, G.only(1n, None{}), G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, P0.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Sent{next_turn(o), 1n, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, P0.O1{268435456}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 2n, rest), sold, False{}, False{}}}}, goes_out(zz, wz, fz, az, qz, t, o, tk, s, f3, al, 2n+b, p, turn, r, low1, n1, low2, n2, n3, sold, rest, done, turn)) :
        P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.crafted(_, K.press(), [b, 0n, 0n, 0n], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, P0.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      +both = {C.wound_over(t, left, wait, p, wound, ends) : M.Both({left == 1n : Nat}, C.Wound(t, 60n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))))}
      +is1 = {T.first({left == 1n : Nat}, C.Wound(t, 60n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), both) : {left == 1n : Nat}}
      over_by(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, b, p, turn, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear, five, (%is1 : S.Pay(t, B.warm_of(tk), k, base, _, d, Nat.add(sold, was), wb, p0, p, 1n); paid), T.second({left == 1n : Nat}, C.Wound(t, 60n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), both), rid, few, ends,
        S.stock_over(k, g, l, b, 1n, d, P0.len(r), e, f1, (%is1 : S.Stock(k, g, l, 2n+b, _, d, P0.len(r), e, 1n, f1); st)))
    case P0.O1{+x}:
      (near, (some, room)) = lv
      Empty.absurd(P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.crafted(G.unload(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), turn, G.only(1n, None{}), G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, P0.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}), K.press(), [b, 0n, 0n, 0n], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, P0.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}})))), blocked(wait, t, left, p, eo, f2, some, most, room, wound, ends))

# ---- The compressor's turn ----

def heats(c: Bool, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +b: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +gear: P0.Gear(s, o1, gp, v), +most: T.Le(f2, 1n), +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 2n+b, left, d, P0.len(r), e, 1n, f1), +paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, 1n), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.heat(c, K.press(), [2n+b, 0n, 0n, 0n], C.stepped(t, p), C.full(t), turn, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      goes_on(left, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, wait, d, e, eo, f1, f2, rest, done, m, ec, five, st, paid, wound, rid, lv, few)
    case False{}:
      %Equal.sym(Nat, Nat.sub(b, 0n), b, sub_zero(b)) : P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.crafted(G.unload(K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), turn, G.only(1n, None{}), G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), K.press(), [_, 0n, 0n, 0n], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      craft_over(u, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, b, p, turn, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear, ec, most, five, st, paid, wound, rid, lv, few)

def two_there(b: Nat) -> {(Nat.is_le(2n, 2n+b) && True{}) == True{} : Bool}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}


# Nothing to do, or no power yet.
def rests(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, st: S.Stock(k, g, l, a, left, d, P0.len(r), e, 0n, f1), +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), +paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, 1n), +wound: C.Wound(t, left, wait, p),
  +rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) -> P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.cook( False{}, K.press(), [a, 0n, 0n, 0n], p, turn, C.gain(t), C.full(t), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  press_ends(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, a, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, five, (st, (S.pay_wait(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, paid), wound)), rid, leaving_idle(u, o1, v, eo, wait, f2, lv), fewer(M.len(rest), m, few))

def powered(a: Nat, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), +most: T.Le(f2, 1n), +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, a, left, d, P0.len(r), e, 1n, f1), +paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, 1n), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.cook( G.affords([a, 0n], [2n, 0n]), K.press(), [a, 0n, 0n, 0n], p, turn, C.gain(t), C.full(t), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match a:
    case 0n:
      rests(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, 0n, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, S.stock_wait(k, g, l, 0n, left, d, P0.len(r), e, 1n, f1, {==}, st), five, paid, wound, rid, lv, few)
    case 1n:
      rests(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, 1n, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, S.stock_wait(k, g, l, 1n, left, d, P0.len(r), e, 1n, f1, {==}, st), five, paid, wound, rid, lv, few)
    case 2n++b:
      %Equal.sym(Bool, (Nat.is_le(2n, 2n+b) && True{}), True{}, two_there(b)) : P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.cook( _, K.press(), [2n+b, 0n, 0n, 0n], p, turn, C.gain(t), C.full(t), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Work{K.cells(zz, qz, 2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      heats(U32.is_lt(C.stepped(t, p), C.full(t)), zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, {==}, gear, most, five, st, paid, wound, rid, lv, few)

def cooks(wm: Bool, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +ew: {B.warm_of(tk) == wm : Bool}, +a: Nat, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), +most: T.Le(f2, 1n), +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, a, left, d, P0.len(r), e, 1n, f1), +paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, 1n), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.cook( ((True{} && ((Bool.not(True{}) || wm) && G.has_room(K.press(), 0n))) && G.affords([a, 0n], [2n, 0n])), K.press(), [a, 0n, 0n, 0n], p, turn, C.gain(t), C.full(t), K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, K.sides(o), G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match wm:
    case True{}:
      powered(a, zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear, most, five, st, paid, wound, rid, lv, few)
    case False{}:
      rests(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m,
        S.stock_cold(k, g, l, a, left, d, P0.len(r), e, 1n, f1, (%ew : S.Chill(_, k, d); S.ice_of(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, paid)), st), five, paid, wound, rid, lv, few)

def press_turn(+a: Nat, +zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +p: U32, +turn: Nat, +u: P0.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P0.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P0.Gear(s, o1, gp, v), +most: T.Le(f2, 1n), +five: V.Five(qz, cz0, cz1, rest, 0n <> done, P0.nap1(r, n1), P0.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, a, left, d, P0.len(r), e, 1n, f1), +paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P0.out(u), Nat.add(sold, was)), wb, p0, p, 1n), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P0.Riding(o1, v, r, e), P0.Dry(r, f1, l)), +lv: P0.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{G.Craft{K.press(), [a, 0n, 0n, 0n], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), K.sides(o)}}, K.parts(t, zz, o, wz, s, f3, al, fz, az), tk, 0n, G.Work{K.cells(zz, qz, a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  cooks(B.warm_of(tk), zz, wz, fz, az, qz, cz0, cz1, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, {==}, a, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear, most, five, st, paid, wound, rid, lv, few)
