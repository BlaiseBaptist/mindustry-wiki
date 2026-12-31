import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriOrder.bend as On
import ./PulvTriSand.bend as Sa
import ./PulvTriState.bend as Fs
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The blocks of the 7x1 of PulvTri that do nothing in their turn: its sorter, its node, the
# two ends, and the empty belt before the inlet, which dozes and falls asleep.
# Written by explore/pulver/proof/triloop.py and pre.py, after PulvManyIdle of claude/bend2-pulver2.

def seen(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, F.parts(t, sp, s2, c0, c1, c2), i), F.parts(t, sp, s2, c0, c1, c2), tk, i, w)

def fall9(+f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(1n+f, done, Con{9n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Or.Ord(f, done, M.swap(rest), u0, u1, u2, u4, u5, u7, u8, n5, n7, n8):
  ((h0, (h1, (h2, (h4, (h5, (h7, h8)))))), (past, (room, fuel_))) = h
  +fuel = {fuel_ : T.Le(Nat.add(Nat.add(1n, Tu.tally(rest, Tu.Each{})), Nat.add(u0, Nat.add(u1, u2))), Nat.add(1n, f))}
  ((O.seat_nap(Tu.Of{0n}, 9n, done, rest, 1n, u0, u0, 1n, h0, {==}, {==}), (O.seat_nap(Tu.Of{1n}, 9n, done, rest, 1n, u1, u1, 1n, h1, {==}, {==}), (O.seat_nap(Tu.Of{2n}, 9n, done, rest, 1n, u2, u2, 1n, h2, {==}, {==}), (O.seat_nap(Tu.Of{4n}, 9n, done, rest, 1n, u4, u4, 1n, h4, {==}, {==}), (O.seat_nap(Tu.Of{5n}, 9n, done, rest, O.awake(n5), u5, u5, O.awake(n5), h5, {==}, {==}), (O.seat_nap(Tu.Of{7n}, 9n, done, rest, O.awake(n7), u7, u7, O.awake(n7), h7, {==}, {==}), O.seat_nap(Tu.Of{8n}, 9n, done, rest, O.awake(n8), u8, u8, O.awake(n8), h8, {==}, {==}))))))),
    (O.cnt_nap(Tu.Past{12n}, 9n, done, rest, 0n, past), (O.room_nap(9n, done, rest, Or.asleep(n5, n7, n8), Or.asleep(n5, n7, n8), 10n, room, A.le_succ(Or.asleep(n5, n7, n8))), Or.fuel_nap(rest, u0, u1, u2, f, fuel))))

def ord9(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(1n+f, done, Con{9n, rest}, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Or.Ord(f, Sa.put(c, 9n, done), Sa.left(c, rest), u0, u1, u2, u4, u5, u7, u8, n5, n7, n8):
  match c:
    case True{}:
      fall9(f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8, h)
    case False{}:
      Or.ord_go(9n, f, done, rest, u0, u1, u2, u4, u5, u7, u8, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8, h, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def work9(c: Bool, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +j: Nat, +done: +List<Nat>, +rest: +List<Nat>) -> {G.requeue(c, F.still(j), 9n, Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold}, done, rest)) == Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, j, sold}, Sa.put(c, 9n, done), Sa.left(c, rest)) : G.Work}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def idle3(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{3n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, seen(t, sp, s2, c0, c1, c2, tk, 3n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, B.Sides{+e1, +n1, +w1, +s1}, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, ks, B.Sides{e1, n1, w1, s1}, lf, bc, bi, bs, nb, sold}, (Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, (rest, (Con{3n, done}, ({==}, (Or.ord_go(3n, f, done, rest, u0, u1, u2, u4, u5, u7, u8, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle6(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{6n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, seen(t, sp, s2, c0, c1, c2, tk, 6n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold}, (Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, (rest, (Con{6n, done}, ({==}, (Or.ord_go(6n, f, done, rest, u0, u1, u2, u4, u5, u7, u8, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle10(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{10n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, seen(t, sp, s2, c0, c1, c2, tk, 10n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold}, (Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, (rest, (Con{10n, done}, ({==}, (Or.ord_go(10n, f, done, rest, u0, u1, u2, u4, u5, u7, u8, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def idle11(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{11n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, seen(t, sp, s2, c0, c1, c2, tk, 11n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      (ord, more) = good
      (Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold}, (Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, (rest, (Con{11n, done}, ({==}, (Or.ord_go(11n, f, done, rest, u0, u1, u2, u4, u5, u7, u8, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), more))))))

def doze9(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +j: Nat, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, Con{9n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.requeue(Nat.is_eq(j, 60n), F.still(j), 9n, Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold}, done, rest))):
  (ord, more) = good
  %Equal.sym(G.Work, G.requeue(Nat.is_eq(j, 60n), F.still(j), 9n, Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold}, done, rest)), Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, j, sold}, Sa.put(Nat.is_eq(j, 60n), 9n, done), Sa.left(Nat.is_eq(j, 60n), rest)), work9(Nat.is_eq(j, 60n), m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold, j, done, rest)) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, _)
  (Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, bs, j, sold}, (Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, (Sa.left(Nat.is_eq(j, 60n), rest), (Sa.put(Nat.is_eq(j, 60n), 9n, done), ({==}, (ord9(Nat.is_eq(j, 60n), f, done, rest, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord), more))))))

def idle9(xx: Fs.St, zz: Fs.Gh, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, xx, zz, Con{9n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, seen(t, sp, s2, c0, c1, c2, tk, 9n, Fs.whole(xx, done, rest))):
  match xx zz:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      doze9(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, sold, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8, f, done, rest, M.doze(Nat.is_lt(nb, 60n), nb), good)
