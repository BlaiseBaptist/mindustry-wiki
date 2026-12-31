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
import ./PulvManyMills.bend as Ms
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySand.bend as Sa
import ./PulvManyState.bend as Fs
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The blocks of the 4x2 of PulvManyFour that do nothing in their turn: its sorter,
# gate, inverted sorter and node, the two ends, and the empty belt before the inlet, which
# dozes and falls asleep. Written by explore/pulver/many/proof/loop.py and pre.py.

def seen(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, F.parts(t, sp, s2, c0, c1, c2, c3), i), F.parts(t, sp, s2, c0, c1, c2, c3), tk, i, w)

def fall11(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(1n+f, done, Con{11n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Or.Ord(f, done, M.swap(rest), u0, u1, u2, u3, u8, u9, u10, n8, n9, n10):
  ((h0, (h1, (h2, (h3, (h8, (h9, h10)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, Nat.add(u2, u3)))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 11n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 11n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 11n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{3n}, 11n, done, rest, 1n, u3, u3, 1n, h3, {==}, {==}), (O.seat_nap(Tu.Of{8n}, 11n, done, rest, O.awake(n8), u8, u8, O.awake(n8), h8, {==}, {==}), (O.seat_nap(Tu.Of{9n}, 11n, done, rest, O.awake(n9), u9, u9, O.awake(n9), h9, {==}, {==}), O.seat_nap(Tu.Of{10n}, 11n, done, rest, O.awake(n10), u10, u10, O.awake(n10), h10, {==}, {==}))))))),
    (O.cnt_nap(Tu.Past{14n}, 11n, done, rest, 0n, past), (O.room_nap(11n, done, rest, Or.asleep(n8, n9, n10), Or.asleep(n8, n9, n10), 10n, room, A.le_succ(Or.asleep(n8, n9, n10))), Or.fuel_nap(rest, u0, u1, u2, u3, f, fuel))))

def ord11(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(1n+f, done, Con{11n, rest}, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Or.Ord(f, Sa.put(c, 11n, done), Sa.left(c, rest), u0, u1, u2, u3, u8, u9, u10, n8, n9, n10):
  match c:
    case True{}:
      fall11(f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10, h)
    case False{}:
      Or.ord_go(11n, f, done, rest, u0, u1, u2, u3, u8, u9, u10, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10, h, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def work11(c: Bool, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +sold: Nat, +j: Nat, +done: +List<Nat>, +rest: +List<Nat>) -> {G.requeue(c, F.still(j), 11n, Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold}, done, rest)) == Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, j, sold}, Sa.put(c, 11n, done), Sa.left(c, rest)) : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def idle4(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{4n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, seen(t, sp, s2, c0, c1, c2, c3, tk, 4n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, B.Sides{+e1, +n1, +w1, +s1}, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, m3, ks, kn, B.Sides{e1, n1, w1, s1}, fg, fi, bi, bs, bn, nb, sold}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, (rest, (Con{4n, done}, ({==}, (Or.ord_go(4n, f, done, rest, u0, u1, u2, u3, u8, u9, u10, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle5(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{5n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, seen(t, sp, s2, c0, c1, c2, c3, tk, 5n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, (rest, (Con{5n, done}, ({==}, (Or.ord_go(5n, f, done, rest, u0, u1, u2, u3, u8, u9, u10, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle6(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{6n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, seen(t, sp, s2, c0, c1, c2, c3, tk, 6n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, B.Sides{+e1, +n1, +w1, +s1}, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, m3, ks, kn, fs, B.Sides{e1, n1, w1, s1}, fi, bi, bs, bn, nb, sold}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, (rest, (Con{6n, done}, ({==}, (Or.ord_go(6n, f, done, rest, u0, u1, u2, u3, u8, u9, u10, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle7(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{7n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, seen(t, sp, s2, c0, c1, c2, c3, tk, 7n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, B.Sides{+e1, +n1, +w1, +s1}, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, B.Sides{e1, n1, w1, s1}, bi, bs, bn, nb, sold}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, (rest, (Con{7n, done}, ({==}, (Or.ord_go(7n, f, done, rest, u0, u1, u2, u3, u8, u9, u10, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle12(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{12n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, seen(t, sp, s2, c0, c1, c2, c3, tk, 12n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, (rest, (Con{12n, done}, ({==}, (Or.ord_go(12n, f, done, rest, u0, u1, u2, u3, u8, u9, u10, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle13(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{13n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, seen(t, sp, s2, c0, c1, c2, c3, tk, 13n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, (rest, (Con{13n, done}, ({==}, (Or.ord_go(13n, f, done, rest, u0, u1, u2, u3, u8, u9, u10, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def doze11(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +sold: Nat, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +j: Nat, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold}, Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, Con{11n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.requeue(Nat.is_eq(j, 60n), F.still(j), 11n, Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold}, done, rest))):
  (ord, more) = good
  %Equal.sym(G.Work, G.requeue(Nat.is_eq(j, 60n), F.still(j), 11n, Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold}, done, rest)), Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, j, sold}, Sa.put(Nat.is_eq(j, 60n), 11n, done), Sa.left(Nat.is_eq(j, 60n), rest)), work11(Nat.is_eq(j, 60n), m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, j, done, rest)) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, _)
  (Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, j, sold}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10}, (Sa.left(Nat.is_eq(j, 60n), rest), (Sa.put(Nat.is_eq(j, 60n), 11n, done), ({==}, (ord11(Nat.is_eq(j, 60n), f, done, rest, u0, u1, u2, u3, u8, u9, u10, Fs.nap_of(bi), Fs.nap_of(bs), Fs.nap_of(bn), ord), more))))))

def idle11(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, xx, zz, Con{11n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, seen(t, sp, s2, c0, c1, c2, c3, tk, 11n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      doze11(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, sold, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10, f, done, rest, M.doze(Nat.is_lt(nb, 60n), nb), good)
