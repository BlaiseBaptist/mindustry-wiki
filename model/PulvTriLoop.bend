import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriDraw.bend as Dr
import ./PulvTriFront.bend as Fr
import ./PulvTriIdle.bend as Id
import ./PulvTriMove0.bend as V0
import ./PulvTriMove1.bend as V1
import ./PulvTriMove2.bend as V2
import ./PulvTriOrder.bend as On
import ./PulvTriSand.bend as Sa
import ./PulvTriState.bend as Fs
import ./PulvTriTake.bend as Tk
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# All turns of a tick in the 7x1 of PulvTri, in any order: what PulvTriState says holds
# at the end. Written by explore/pulver/proof/triloop.py and pre.py, after PulvManyLoop of claude/bend2-pulver2.

def at0(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{0n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 0n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{F.Mill{+a, +p, +turn}, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{Fs.Run{+w, +left, +y0, +made}, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      V0.turn0(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r1, u1, r2, u2, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, y0, u0, slow, same, beat, g40, good)

def at1(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{1n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 1n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, F.Mill{+a, +p, +turn}, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, Fs.Run{+w, +left, +y0, +made}, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      V1.turn1(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m2, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r2, u2, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, y0, u1, slow, same, beat, g40, good)

def at2(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{2n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 2n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, F.Mill{+a, +p, +turn}, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, Fs.Run{+w, +left, +y0, +made}, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      V2.turn2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, y0, u2, slow, same, beat, g40, good)

def at5(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{5n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 5n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, F.Band{+x, +low, +nap}, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      Sa.turn5(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bs, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u7, u8, x, low, nap, u5, good)

def at8(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{8n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 8n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, F.Band{+x, +low, +nap}, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      Sa.turn8(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bc, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, x, low, nap, u8, slow, cb, good)

def at4(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{4n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 4n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, +ks, +fs, F.Lift{+timer, +west, +lu, +lv}, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      Dr.turn4(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, a1, p1, t1, a2, p2, t2, ks, fs, timer, west, lu, lv, bc, bi, bs, nb, done, rest, sold, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u5, u7, u8, u4, good)

def at7(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{7n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 7n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, +ks, B.Sides{+e3, +n3, +w3, +s3}, +lf, +bc, F.Band{+x, +low, +nap}, F.Band{+b8, +l8, +z8}, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      Tk.turn7(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, done, rest, sold, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u8, u7, fast, ok, ca, good)

def outside(xx: Fs.St, zz: Fs.Gh, +j: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{12n+j, rest}, done)) -> Empty:
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      (ord, more) = good
      On.none_outside(j, 1n+f, done, rest, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord)

def step(i: Nat, +xx: Fs.St, +zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{i, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, i, Fs.whole(xx, done, rest))):
  match i:
    case 0n:
      at0(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good)
    case 1n:
      at1(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good)
    case 2n:
      at2(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good)
    case 3n:
      Id.idle3(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, good)
    case 4n:
      at4(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good)
    case 5n:
      at5(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good)
    case 6n:
      Id.idle6(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, good)
    case 7n:
      at7(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good)
    case 8n:
      at8(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good)
    case 9n:
      Id.idle9(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, good)
    case 10n:
      Id.idle10(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, good)
    case 11n:
      Id.idle11(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, good)
    case 12n++j:
      Empty.absurd(Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, 12n+j, Fs.whole(xx, done, rest))), outside(xx, zz, j, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, good))

def Ended(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +wo: G.Work) -> Type:
  &xx:Fs.St -> &zz:Fs.Gh -> &f:Nat -> &done:+List<Nat> -> {wo == Fs.whole(xx, done, Nil{}) : G.Work} & Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, xx, zz, Nil{}, done)

def turn_on(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +wo: G.Work, fine: Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, wo), then: @+xx:Fs.St -> @+zz:Fs.Gh -> @+todo:+List<Nat> -> @+done:+List<Nat> -> @+good:Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, xx, zz, todo, done) -> Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, G.run(f, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, todo)))) -> Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, G.run(f, F.parts(t, sp, s2, c0, c1, c2), tk, wo)):
  (+xx, more1) = fine
  (+zz, more2) = more1
  (+todo, more3) = more2
  (+done, more4) = more3
  (its, good_) = more4
  +good = {good_ : Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, xx, zz, todo, done)}
  %Equal.sym(G.Work, wo, Fs.whole(xx, done, todo), its) : Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, G.run(f, F.parts(t, sp, s2, c0, c1, c2), tk, _))
  then(xx, zz, todo, done, good)

def spent(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 0n, xx, zz, Con{i, rest}, done)) -> Empty:
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      ((seats, (past, (room, fuel))), more) = good
      M.clash(fuel)

def nil_run(g: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +tk: B.Tick, +done: +List<Nat>, +sold: Nat) -> {G.run(g, F.parts(t, sp, s2, c0, c1, c2), tk, F.work(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, done, Nil{}, sold)) == F.work(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, done, Nil{}, sold) : G.Work}:
  match g:
    case 0n:
      {==}
    case 1n+h:
      {==}

def nothing(xx: Fs.St, +g: Nat, +done: +List<Nat>, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick) -> {G.run(g, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, Nil{})) == Fs.whole(xx, done, Nil{}) : G.Work}:
  match xx:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold}:
      nil_run(g, t, sp, s2, c0, c1, c2, m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, tk, done, sold)

def go_run(xx: Fs.St, +i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick) -> {G.run(1n+f, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, Con{i, rest})) == G.run(f, F.parts(t, sp, s2, c0, c1, c2), tk, Id.seen(t, sp, s2, c0, c1, c2, tk, i, Fs.whole(xx, done, rest))) : G.Work}:
  match xx:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold}:
      {==}

def loop(fuel: Nat, todo: +List<Nat>, +xx: Fs.St, +zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +done: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), +good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, fuel, xx, zz, todo, done)) -> Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, G.run(fuel, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, todo))):
  match fuel todo:
    case 0n Nil{}:
      %Equal.sym(G.Work, G.run(0n, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, Nil{})), Fs.whole(xx, done, Nil{}), nothing(xx, 0n, done, t, sp, s2, c0, c1, c2, tk)) : Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, _)
      (xx, (zz, (0n, (done, ({==}, good)))))
    case 1n++f Nil{}:
      %Equal.sym(G.Work, G.run(1n+f, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, Nil{})), Fs.whole(xx, done, Nil{}), nothing(xx, 1n+f, done, t, sp, s2, c0, c1, c2, tk)) : Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, _)
      (xx, (zz, (1n+f, (done, ({==}, good)))))
    case 0n Con{+i, +rest}:
      Empty.absurd(Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, G.run(0n, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, Con{i, rest}))), spent(xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, i, rest, done, good))
    case 1n++f Con{+i, +rest}:
      %Equal.sym(G.Work, G.run(1n+f, F.parts(t, sp, s2, c0, c1, c2), tk, Fs.whole(xx, done, Con{i, rest})), G.run(f, F.parts(t, sp, s2, c0, c1, c2), tk, Id.seen(t, sp, s2, c0, c1, c2, tk, i, Fs.whole(xx, done, rest))), go_run(xx, i, f, done, rest, t, sp, s2, c0, c1, c2, tk)) : Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, _)
      turn_on(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, Id.seen(t, sp, s2, c0, c1, c2, tk, i, Fs.whole(xx, done, rest)), step(i, xx, zz, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, done, rest, fast, ok, slow, same, ca, cb, beat, g40, good), (+x2 => +z2 => +todo2 => +done2 => +good2 => loop(f, todo2, x2, z2, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, done2, fast, ok, slow, same, ca, cb, beat, g40, good2)))
