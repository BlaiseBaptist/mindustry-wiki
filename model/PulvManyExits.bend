import Base
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvManyFour.bend as F
import ./PulvManyOut.bend as Mo
import ./PulvManyPair.bend as Pa
import ./PyraLine.bend as Li

# PulvManyOut for whole states: what PulvManyCook.pulverizer_turn asks for.
# Written by explore/pulver/many/proof/pre.py from ManyExits.src.

def full(x: F.Band) -> Bool:
  match x:
    case F.Band{b, low, nap}:
      Li.takes(b, low)

# A sand more on the belt.
def more(x: F.Band) -> F.Band:
  match x:
    case F.Band{b, low, nap}:
      F.Band{Li.push(b), low, 0n}

def naps(x: F.Band) -> Bool:
  match x:
    case F.Band{b, low, nap}:
      Nat.is_eq(nap, 60n)

def exits0(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick) -> Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2, c3), 0n, B.permute(c0, F.near0()), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, done, todo, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, more(bs), bn, nb, done, M.wake(naps(bs), 9n, todo), sold), full(bs)):
  match m0 m1 m2 m3 ks kn fs fg fi bi bs bn:
    case F.Mill{+a0, +p0, +t0} F.Mill{+a1, +p1, +t1} F.Mill{+a2, +p2, +t2} F.Mill{+a3, +p3, +t3} +ks +kn B.Sides{+e4, +n4, +w4, +s4} B.Sides{+e6, +n6, +w6, +s6} B.Sides{+e7, +n7, +w7, +s7} F.Band{+b8, +l8, +z8} F.Band{+b9, +l9, +z9} F.Band{+b10, +l10, +z10}:
      +turn => Mo.exit0.at(Li.takes(b9, l9), t, sp, s2, c0, c1, c2, c3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, b8, l8, z8, b9, l9, z9, b10, l10, z10, nb, tk, done, todo, sold, turn, {==})

def exits1(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick) -> Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2, c3), 1n, B.permute(c1, F.near1()), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, done, todo, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, more(bs), bn, nb, done, M.wake(naps(bs), 9n, todo), sold), full(bs)):
  match m0 m1 m2 m3 ks kn fs fg fi bi bs bn:
    case F.Mill{+a0, +p0, +t0} F.Mill{+a1, +p1, +t1} F.Mill{+a2, +p2, +t2} F.Mill{+a3, +p3, +t3} +ks +kn B.Sides{+e4, +n4, +w4, +s4} B.Sides{+e6, +n6, +w6, +s6} B.Sides{+e7, +n7, +w7, +s7} F.Band{+b8, +l8, +z8} F.Band{+b9, +l9, +z9} F.Band{+b10, +l10, +z10}:
      +turn => Mo.exit1.at(Li.takes(b9, l9), t, sp, s2, c0, c1, c2, c3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, b8, l8, z8, b9, l9, z9, b10, l10, z10, nb, tk, done, todo, sold, turn, {==})

def exits2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick) -> Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2, c3), 2n, B.permute(c2, F.near2()), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, done, todo, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, more(bn), nb, done, M.wake(naps(bn), 10n, todo), sold), full(bn)):
  match m0 m1 m2 m3 ks kn fs fg fi bi bs bn:
    case F.Mill{+a0, +p0, +t0} F.Mill{+a1, +p1, +t1} F.Mill{+a2, +p2, +t2} F.Mill{+a3, +p3, +t3} +ks +kn B.Sides{+e4, +n4, +w4, +s4} B.Sides{+e6, +n6, +w6, +s6} B.Sides{+e7, +n7, +w7, +s7} F.Band{+b8, +l8, +z8} F.Band{+b9, +l9, +z9} F.Band{+b10, +l10, +z10}:
      +turn => Mo.exit2.at(Li.takes(b10, l10), t, sp, s2, c0, c1, c2, c3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, b8, l8, z8, b9, l9, z9, b10, l10, z10, nb, tk, done, todo, sold, turn, {==})

def exits3(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +tk: B.Tick) -> Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2, c3), 3n, B.permute(c3, F.near3()), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, done, todo, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, more(bn), nb, done, M.wake(naps(bn), 10n, todo), sold), full(bn)):
  match m0 m1 m2 m3 ks kn fs fg fi bi bs bn:
    case F.Mill{+a0, +p0, +t0} F.Mill{+a1, +p1, +t1} F.Mill{+a2, +p2, +t2} F.Mill{+a3, +p3, +t3} +ks +kn B.Sides{+e4, +n4, +w4, +s4} B.Sides{+e6, +n6, +w6, +s6} B.Sides{+e7, +n7, +w7, +s7} F.Band{+b8, +l8, +z8} F.Band{+b9, +l9, +z9} F.Band{+b10, +l10, +z10}:
      +turn => Mo.exit3.at(Li.takes(b10, l10), t, sp, s2, c0, c1, c2, c3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, b8, l8, z8, b9, l9, z9, b10, l10, z10, nb, tk, done, todo, sold, turn, {==})

