import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyExits.bend as Ex
import ./PulvManyFour.bend as F
import ./PulvManyMill.bend as Mi
import ./PulvManyIdle.bend as Id
import ./PulvManyMills.bend as Ms
import ./PulvManyMove0.bend as V0
import ./PulvManyMove1.bend as V1
import ./PulvManyMove2.bend as V2
import ./PulvManyMove3.bend as V3
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySand.bend as Sa
import ./PulvManyState.bend as Fs
import ./PulvManyTake.bend as Tk
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# All turns of a tick in the 4x2 of PulvManyFour, in any order: what PulvManyState says holds
# at the end. Written by explore/pulver/many/proof/loop.py and pre.py.

def at0(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{0n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 0n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{F.Mill{+a, +p, +turn}, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{Fs.Run{+w, +left, +y0, +made}, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      V0.turn0(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, done, rest, a, p, turn, r1, u1, r2, u2, r3, u3, u8, u9, u10, d, e, qs, qn, f, w, left, made, u0, y0, slow, beat, good)

def at1(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{1n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 1n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, F.Mill{+a, +p, +turn}, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, Fs.Run{+w, +left, +y0, +made}, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      V1.turn1(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, m0, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, done, rest, a, p, turn, r0, u0, r2, u2, r3, u3, u8, u9, u10, d, e, qs, qn, f, w, left, made, u1, y0, slow, beat, good)

def at2(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{2n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 2n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, F.Mill{+a, +p, +turn}, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, Fs.Run{+w, +left, +y0, +made}, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      V2.turn2(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, m0, m1, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, done, rest, a, p, turn, r0, u0, r1, u1, r3, u3, u8, u9, u10, d, e, qs, qn, f, w, left, made, u2, y0, slow, beat, good)

def at3(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{3n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 3n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, F.Mill{+a, +p, +turn}, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, Fs.Run{+w, +left, +y0, +made}, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      V3.turn3(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, m0, m1, m2, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, done, rest, a, p, turn, r0, u0, r1, u1, r2, u2, u8, u9, u10, d, e, qs, qn, f, w, left, made, u3, y0, slow, beat, good)

def at9(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{9n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 9n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, F.Band{+x, +low, +nap}, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      Sa.turn9(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bn, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u10, x, low, nap, u9, slow, cb, good)

def at10(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{10n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 10n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, F.Band{+x, +low, +nap}, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      Sa.turn10(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, x, low, nap, u10, slow, cb, good)

def at8(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{8n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 8n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, B.Sides{+e4, +n4, +w4, +s4}, B.Sides{+e6, +n6, +w6, +s6}, B.Sides{+e7, +n7, +w7, +s7}, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +z9}, F.Band{+b10, +l10, +z10}, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      Tk.turn8(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, x, low, nap, b9, l9, z9, b10, l10, z10, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u9, u10, u8, fast, ca, good)

def outside(xx: Fs.St, zz: Fs.Gh, +j: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{14n+j, rest}, done)) -> Empty:
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (ord, more) = good
      On.none_outside(j, 1n+f, done, rest, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord)

def step(i: Nat, +xx: Fs.St, +zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{i, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, i, Fs.whole(xx, done, rest))):
  match i:
    case 0n:
      at0(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good)
    case 1n:
      at1(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good)
    case 2n:
      at2(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good)
    case 3n:
      at3(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good)
    case 4n:
      Id.idle4(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good)
    case 5n:
      Id.idle5(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good)
    case 6n:
      Id.idle6(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good)
    case 7n:
      Id.idle7(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good)
    case 8n:
      at8(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good)
    case 9n:
      at9(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good)
    case 10n:
      at10(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good)
    case 11n:
      Id.idle11(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good)
    case 12n:
      Id.idle12(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good)
    case 13n:
      Id.idle13(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good)
    case 14n++j:
      Empty.absurd(Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, 14n+j, Fs.whole(xx, done, rest))), outside(xx, zz, j, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, good))

def Ended(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +wo: G.Work) -> Type:
  &xx:Fs.St -> &zz:Fs.Gh -> &f:Nat -> &done:+List<Nat> -> {wo == Fs.whole(xx, done, Nil{}) : G.Work} & Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, xx, zz, Nil{}, done)

def turn_on(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +wo: G.Work, fine: Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, wo), then: @+xx:Fs.St -> @+zz:Fs.Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+good:Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, xx, zz, todo, done) -> Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, G.run(f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, todo)))) -> Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, G.run(f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, wo)):
  (+xx, more1) = fine
  (+zz, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, good_) = more4
  +good = {good_ : Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, xx, zz, todo, done)}
  %Equal.sym(G.Work, wo, Fs.whole(xx, done, todo), its) : Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, G.run(f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, _))
  then(xx, zz, todo, done, good)

def spent(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 0n, xx, zz, Con{i, rest}, done)) -> Empty:
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      ((seats, (past, (room, fuel))), more) = good
      M.clash(fuel)

def nil_run(g: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +sold: Nat) -> {G.run(g, F.parts(t, sp, s2, c0, c1, c2, c3), tk, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, done, Nil{}, sold)) == F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, done, Nil{}, sold) : G.Work}:
  match g:
    case 0n:
      {==}
    case 1n+h:
      {==}

def nothing(xx: Fs.St, +g: Nat, +done: +List<Nat>, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick) -> {G.run(g, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, Nil{})) == Fs.whole(xx, done, Nil{}) : G.Work}:
  match xx:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold}:
      nil_run(g, t, sp, s2, c0, c1, c2, c3, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, tk, done, sold)

def go_run(xx: Fs.St, +i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick) -> {G.run(1n+f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, Con{i, rest})) == G.run(f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, i, Fs.whole(xx, done, rest))) : G.Work}:
  match xx:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold}:
      {==}

def loop(fuel: Nat, todo: +List<Nat>, +xx: Fs.St, +zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +done: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, fuel, xx, zz, todo, done)) -> Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, G.run(fuel, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, todo))):
  match fuel todo:
    case 0n Nil{}:
      %Equal.sym(G.Work, G.run(0n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, Nil{})), Fs.whole(xx, done, Nil{}), nothing(xx, 0n, done, t, sp, s2, c0, c1, c2, c3, tk)) : Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, _)
      (xx, (zz, (0n, (done, ({==}, good)))))
    case 1n++f Nil{}:
      %Equal.sym(G.Work, G.run(1n+f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, Nil{})), Fs.whole(xx, done, Nil{}), nothing(xx, 1n+f, done, t, sp, s2, c0, c1, c2, c3, tk)) : Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, _)
      (xx, (zz, (1n+f, (done, ({==}, good)))))
    case 0n Con{+i, +rest}:
      Empty.absurd(Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, G.run(0n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, Con{i, rest}))), spent(xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, i, rest, done, good))
    case 1n++f Con{+i, +rest}:
      %Equal.sym(G.Work, G.run(1n+f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fs.whole(xx, done, Con{i, rest})), G.run(f, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, i, Fs.whole(xx, done, rest))), go_run(xx, i, f, done, rest, t, sp, s2, c0, c1, c2, c3, tk)) : Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, _)
      turn_on(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, Id.seen(t, sp, s2, c0, c1, c2, c3, tk, i, Fs.whole(xx, done, rest)), step(i, xx, zz, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, done, rest, fast, slow, ca, cb, beat, good), (+x2 => +z2 => +todo2 => +done2 => +good2 => loop(f, todo2, x2, z2, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, done2, fast, slow, ca, cb, beat, good2)))
