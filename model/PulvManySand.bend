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
import ./PulvManyState.bend as Fs
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A turn of each of the two belts that take the sand away, in the 4x2 of PulvManyFour.
# Written by explore/pulver/many/proof/pre.py from ManySand.src.

# ---- A belt's turn ends, c: it falls asleep ----

def put(c: Bool, +i: Nat, +done: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      done
    case False{}:
      i <> done

def left(c: Bool, +rest: +List<Nat>) -> +List<Nat>:
  match c:
    case True{}:
      M.swap(rest)
    case False{}:
      rest

def less(c: Bool, +q: Nat) -> Nat:
  match c:
    case True{}:
      q
    case False{}:
      A.pred(q)

def sub_none(c: Nat) -> {Nat.sub(c, 0n) == c : Nat}:
  match c:
    case 0n:
      {==}
    case 1n+k:
      {==}

def sub_pred(q: Nat) -> {Nat.sub(q, 1n) == A.pred(q) : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+c:
      sub_none(c)

def less_low(c: Bool, +q: Nat) -> T.Le(A.pred(q), less(c, q)):
  match c:
    case True{}:
      Ms.pred_le(q)
    case False{}:
      A.le_refl(A.pred(q))

def duo_roll(c: Bool, +s: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +f: Nat, +h: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, f, h, 1n, z)) -> Pa.Duo(s, w, x, less(c, q), f, h, M.ones(c), z):
  match c:
    case True{}:
      d
    case False{}:
      Pa.pair_roll(s, w, x, q, f, h, z, d)

def nap_of_ride(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, r: Ro.Riding(rs, b, low, nap, q)) -> M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low)):
  (n, (n2, k)) = r
  (n, n2)

def ride_with(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, n: M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low)), k: Ta.K(rs, b, low, q)) -> Ro.Riding(rs, b, low, nap, q):
  (n1, n2) = n
  (n1, (n2, k))

def ride_roll(+c: Bool, +rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, +r: Ro.Riding(rs, b, low, nap, Nat.sub(q, 1n))) -> Ro.Riding(rs, b, low, nap, less(c, q)):
  ride_with(rs, b, low, nap, less(c, q), nap_of_ride(rs, b, low, nap, Nat.sub(q, 1n), r), Ta.k_more(rs, b, low, Nat.sub(q, 1n), less(c, q), Mi.known(rs, b, low, nap, Nat.sub(q, 1n), r), (%Equal.sym(Nat, Nat.sub(q, 1n), A.pred(q), sub_pred(q)) : T.Le(_, less(c, q)); less_low(c, q))))

# Nothing is refused where everything is taken.
def not_stuck(stuck: Bool, +rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, +most: Nat, +can: Co.may(stuck, False{}), r: Ro.Riding(rs, b, low, nap, Co.shut_for(stuck, q, most))) -> Ro.Riding(rs, b, low, nap, q):
  match stuck:
    case True{}:
      Empty.absurd(Ro.Riding(rs, b, low, nap, q), M.clash(can))
    case False{}:
      r

def sold_more(+gone: Bool, +sold: Nat, +was: Nat, +x: Li.Pos, +b2: Li.Pos, +o: Nat, +kept: Nat, +made: Nat, +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, h: T.Le(made, Nat.add(Nat.add(sold, was), Nat.add(Nat.add(Li.count(x), o), kept)))) -> T.Le(made, Nat.add(Nat.add(Nat.add(M.ones(gone), sold), was), Nat.add(Nat.add(Li.count(b2), o), kept))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{7n}, T.V{5n}}, T.V{6n}}}}, T.Claim{T.V{7n}, T.Plus{T.V{4n}, T.V{1n}}}], [made, M.ones(gone), sold, was, Li.count(b2), o, kept, Li.count(x)], (h, (A.le_of_eq(Li.count(x), Nat.add(Li.count(b2), M.ones(gone)), Equal.sym(Nat, Nat.add(Li.count(b2), M.ones(gone)), Li.count(x), cnt)), Unit{})), {==})

def sold_more2(+gone: Bool, +sold: Nat, +was: Nat, +x: Li.Pos, +b2: Li.Pos, +o: Nat, +kept: Nat, +made: Nat, +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, h: T.Le(made, Nat.add(Nat.add(sold, was), Nat.add(Nat.add(o, Li.count(x)), kept)))) -> T.Le(made, Nat.add(Nat.add(Nat.add(M.ones(gone), sold), was), Nat.add(Nat.add(o, Li.count(b2)), kept))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{7n}}, T.V{6n}}}}, T.Claim{T.V{7n}, T.Plus{T.V{5n}, T.V{1n}}}], [made, M.ones(gone), sold, was, o, Li.count(b2), kept, Li.count(x)], (h, (A.le_of_eq(Li.count(x), Nat.add(Li.count(b2), M.ones(gone)), Equal.sym(Nat, Nat.add(Li.count(b2), M.ones(gone)), Li.count(x), cnt)), Unit{})), {==})


# ---- The belt to the south ----

def work9(gone: Bool, c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bn: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +x: Li.Pos, +low: U32, +nap: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat) -> {G.requeue(c, Ro.belt(0n, b2, low2, nap2), 9n, Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, 1n+sold))) == Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{b2, low2, nap2}, bn, nb, Nat.add(M.ones(gone), sold)}, put(c, 9n, done), left(c, rest)) : G.Work}:
  match gone c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def ord9(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.After9(c, f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Or.Ord(f, put(c, 9n, done), left(c, rest), u0, u1, u2, u3, u8, 0n, u10, n8, n9, n10):
  match c:
    case True{}:
      h
    case False{}:
      h

def end9(+c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bn: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u10: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +gone: Bool, +b2: Li.Pos, +low2: U32, +nap2: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +ordn: Or.Ord(f, put(c, 9n, done), left(c, rest), u0, u1, u2, u3, u8, 0n, u10, Fs.nap_of(bi), nap2, Fs.nap_of(bn)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +k3: Fs.Mok(t, u3, h3, o3, m3, r3),
  duo: Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, 1n, z), ride: Ro.Riding(rb, b2, low2, nap2, Nat.sub(qs, 1n)), +other: Fs.Sand(rb, z, kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, u10, bn), +scrap: Fs.Scrap(tk, ra, k, g, l, base, Fs.sum4(Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.a_of(m3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), d, e, u8, bi), +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, +sum: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), F.Band{x, low, nap}, bn, ks, kn)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(9n, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, 1n+sold))})):
  %Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.requeue(_, Ro.belt(0n, b2, low2, nap2), 9n, Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, 1n+sold))))
  %Equal.sym(G.Work, G.requeue(c, Ro.belt(0n, b2, low2, nap2), 9n, Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, 1n+sold))), Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{b2, low2, nap2}, bn, nb, Nat.add(M.ones(gone), sold)}, put(c, 9n, done), left(c, rest)), work9(gone, c, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bn, nb, sold, done, rest, x, low, nap, b2, low2, nap2)) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, _)
  (Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{b2, low2, nap2}, bn, nb, Nat.add(M.ones(gone), sold)}, (Fs.Gh{r0, r1, r2, r3, d, e, less(c, qs), qn, u0, u1, u2, u3, u8, 0n, u10}, (left(c, rest), (put(c, 9n, done), ({==}, (ordn, (k0, (k1, (k2, (k3, (((%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), less(c, qs), u0, u1, M.ones(_), z); duo_roll(c, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, z, duo)), ride_roll(c, rb, b2, low2, nap2, qs, ride)), (other, (scrap, sold_more(gone, sold, was, x, b2, Fs.count_of(bn), Nat.add(Fs.pair_keeps(ks), Fs.pair_keeps(kn)), Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), cnt, sum))))))))))))))

def fin9(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bn: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u10: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +r: G.Moved, +was9: {Nat.is_eq(nap, 60n) == False{} : Bool}, +ord: Or.Ord(1n+f, done, Con{9n, rest}, u0, u1, u2, u3, u8, 1n, u10, Fs.nap_of(bi), nap, Fs.nap_of(bn)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +k3: Fs.Mok(t, u3, h3, o3, m3, r3),
  duo: Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, 1n, z), +other: Fs.Sand(rb, z, kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, u10, bn), +scrap: Fs.Scrap(tk, ra, k, g, l, base, Fs.sum4(Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.a_of(m3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), d, e, u8, bi), +sum: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), F.Band{x, low, nap}, bn, ks, kn), rolled: Ro.Rolled(F.parts(t, sp, s2, c0, c1, c2, c3), tk, B.Lane{9n, Some{12n}, Game.South{}}, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, 1n+sold), True{}, rb, s2, 35n, 12n, 0n, x, qs, r)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(9n, r)):
  (+b2, x1) = rolled
  (+low2, x2) = x1
  (+nap2, x3) = x2
  (+gone, x4) = x3
  (+stuck, x5) = x4
  (its, (can, (+jam, (+cnt, (held, ride))))) = x5
  %Equal.sym(G.Moved, r, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, 1n+sold))}, its) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(9n, _))
  end9(Nat.is_eq(nap2, 60n), t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bn, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u10, x, low, nap, gone, b2, low2, nap2, {==}, ord9(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u3, u8, 0n, u10, Fs.nap_of(bi), nap2, Fs.nap_of(bn), Or.ord_belt9(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u3, u8, 0n, u10, Fs.nap_of(bi), nap, Fs.nap_of(bn), nap2, was9, {==}, ord)), k0, k1, k2, k3,
    duo, not_stuck(stuck, rb, b2, low2, nap2, Nat.sub(qs, 1n), 35n, jam, ride), other, scrap, cnt, sum)

def go9(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bn: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u10: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +clear: Ro.Clear(rb), own: M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {u == 1n : Nat}), +ord: Or.Ord(1n+f, done, Con{9n, rest}, u0, u1, u2, u3, u8, u, u10, Fs.nap_of(bi), nap, Fs.nap_of(bn)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +k3: Fs.Mok(t, u3, h3, o3, m3, r3),
  this: M.Both(Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, Fs.flag(u, F.Band{x, low, nap}), z), Ro.Riding(rb, x, low, nap, qs)), +other: Fs.Sand(rb, z, kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, u10, bn), +scrap: Fs.Scrap(tk, ra, k, g, l, base, Fs.sum4(Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.a_of(m3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), d, e, u8, bi), +sum: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), F.Band{x, low, nap}, bn, ks, kn)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(9n, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{12n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 9n, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold)))):
  (+no, +one) = own
  (duo, +ride) = this
  fin9(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bn, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u10, x, low, nap, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{12n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 9n, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold)), no, (%one : Or.Ord(1n+f, done, Con{9n, rest}, u0, u1, u2, u3, u8, _, u10, Fs.nap_of(bi), nap, Fs.nap_of(bn)); ord), k0, k1, k2, k3, (%no : Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, Nat.add(1n, M.ones(_)), z); (%one : Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, Nat.add(_, M.ones(Nat.is_eq(nap, 60n))), z); duo)), other, scrap, sum,
    Ro.belt_turn(x, F.parts(t, sp, s2, c0, c1, c2, c3), tk, B.Lane{9n, Some{12n}, Game.South{}}, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, 1n+sold), True{}, rb, s2, 35n, 12n, 0n, low, nap, qs, road, clear, ride, {==}))

def turn9(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bn: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u10: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +clear: Ro.Clear(rb), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, sold}, Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u, u10}, Con{9n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(9n, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{12n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 9n, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, F.Band{x, low, nap}, bn, nb, done, rest, sold)))):
  (+ord, (k0, (k1, (k2, (k3, (ss, (sn, (sc, su)))))))) = good
  go9(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bn, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u10, x, low, nap, u, road, clear, On.own9(1n+f, done, rest, u0, u1, u2, u3, u8, u, u10, Fs.nap_of(bi), nap, Fs.nap_of(bn), ord), ord, k0, k1, k2, k3, ss, sn, sc, su)

# ---- The belt to the north ----

def work10(gone: Bool, c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +x: Li.Pos, +low: U32, +nap: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat) -> {G.requeue(c, Ro.belt(0n, b2, low2, nap2), 10n, Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, 1n+sold))) == Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{b2, low2, nap2}, nb, Nat.add(M.ones(gone), sold)}, put(c, 10n, done), left(c, rest)) : G.Work}:
  match gone c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def ord10(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.After10(c, f, done, rest, u0, u1, u2, u3, u8, u9, u10, n8, n9, n10)) -> Or.Ord(f, put(c, 10n, done), left(c, rest), u0, u1, u2, u3, u8, u9, 0n, n8, n9, n10):
  match c:
    case True{}:
      h
    case False{}:
      h

def end10(+c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +gone: Bool, +b2: Li.Pos, +low2: U32, +nap2: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +ordn: Or.Ord(f, put(c, 10n, done), left(c, rest), u0, u1, u2, u3, u8, u9, 0n, Fs.nap_of(bi), Fs.nap_of(bs), nap2), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +k3: Fs.Mok(t, u3, h3, o3, m3, r3),
  duo: Pa.Duo(kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, 1n, z), ride: Ro.Riding(rb, b2, low2, nap2, Nat.sub(qn, 1n)), +other: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u9, bs), +scrap: Fs.Scrap(tk, ra, k, g, l, base, Fs.sum4(Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.a_of(m3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), d, e, u8, bi), +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, +sum: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), bs, F.Band{x, low, nap}, ks, kn)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(10n, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, 1n+sold))})):
  %Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.requeue(_, Ro.belt(0n, b2, low2, nap2), 10n, Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, 1n+sold))))
  %Equal.sym(G.Work, G.requeue(c, Ro.belt(0n, b2, low2, nap2), 10n, Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, 1n+sold))), Fs.whole(Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{b2, low2, nap2}, nb, Nat.add(M.ones(gone), sold)}, put(c, 10n, done), left(c, rest)), work10(gone, c, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, nb, sold, done, rest, x, low, nap, b2, low2, nap2)) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, _)
  (Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{b2, low2, nap2}, nb, Nat.add(M.ones(gone), sold)}, (Fs.Gh{r0, r1, r2, r3, d, e, qs, less(c, qn), u0, u1, u2, u3, u8, u9, 0n}, (left(c, rest), (put(c, 10n, done), ({==}, (ordn, (k0, (k1, (k2, (k3, (other, (((%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Pa.Duo(kn, Fs.w_of(r2), Fs.w_of(r3), less(c, qn), u2, u3, M.ones(_), z); duo_roll(c, kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, z, duo)), ride_roll(c, rb, b2, low2, nap2, qn, ride)), (scrap, sold_more2(gone, sold, was, x, b2, Fs.count_of(bs), Nat.add(Fs.pair_keeps(ks), Fs.pair_keeps(kn)), Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), cnt, sum))))))))))))))

def fin10(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +r: G.Moved, +was9: {Nat.is_eq(nap, 60n) == False{} : Bool}, +ord: Or.Ord(1n+f, done, Con{10n, rest}, u0, u1, u2, u3, u8, u9, 1n, Fs.nap_of(bi), Fs.nap_of(bs), nap), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +k3: Fs.Mok(t, u3, h3, o3, m3, r3),
  duo: Pa.Duo(kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, 1n, z), +other: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u9, bs), +scrap: Fs.Scrap(tk, ra, k, g, l, base, Fs.sum4(Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.a_of(m3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), d, e, u8, bi), +sum: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), bs, F.Band{x, low, nap}, ks, kn), rolled: Ro.Rolled(F.parts(t, sp, s2, c0, c1, c2, c3), tk, B.Lane{10n, Some{13n}, Game.North{}}, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, 1n+sold), True{}, rb, s2, 35n, 12n, 0n, x, qn, r)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(10n, r)):
  (+b2, x1) = rolled
  (+low2, x2) = x1
  (+nap2, x3) = x2
  (+gone, x4) = x3
  (+stuck, x5) = x4
  (its, (can, (+jam, (+cnt, (held, ride))))) = x5
  %Equal.sym(G.Moved, r, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, 1n+sold))}, its) : Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(10n, _))
  end10(Nat.is_eq(nap2, 60n), t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, x, low, nap, gone, b2, low2, nap2, {==}, ord10(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u3, u8, u9, 0n, Fs.nap_of(bi), Fs.nap_of(bs), nap2, Or.ord_belt10(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u3, u8, u9, 0n, Fs.nap_of(bi), Fs.nap_of(bs), nap, nap2, was9, {==}, ord)), k0, k1, k2, k3,
    duo, not_stuck(stuck, rb, b2, low2, nap2, Nat.sub(qn, 1n), 35n, jam, ride), other, scrap, cnt, sum)

def go10(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +clear: Ro.Clear(rb), own: M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {u == 1n : Nat}), +ord: Or.Ord(1n+f, done, Con{10n, rest}, u0, u1, u2, u3, u8, u9, u, Fs.nap_of(bi), Fs.nap_of(bs), nap), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +k3: Fs.Mok(t, u3, h3, o3, m3, r3),
  this: M.Both(Pa.Duo(kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, Fs.flag(u, F.Band{x, low, nap}), z), Ro.Riding(rb, x, low, nap, qn)), +other: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u9, bs), +scrap: Fs.Scrap(tk, ra, k, g, l, base, Fs.sum4(Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.a_of(m3)), Fs.sum4(Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Fs.w_of(r3)), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2), Nat.add(Fs.y_of(r3), h3)), d, e, u8, bi), +sum: Fs.Sum(was, sold, Fs.sum4(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2), Fs.made_of(r3)), bs, F.Band{x, low, nap}, ks, kn)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(10n, G.update(Some{G.Track{s2, False{}, Game.North{}, Some{13n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 10n, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold)))):
  (+no, +one) = own
  (duo, +ride) = this
  fin10(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, x, low, nap, G.update(Some{G.Track{s2, False{}, Game.North{}, Some{13n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 10n, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold)), no, (%one : Or.Ord(1n+f, done, Con{10n, rest}, u0, u1, u2, u3, u8, u9, _, Fs.nap_of(bi), Fs.nap_of(bs), nap); ord), k0, k1, k2, k3, (%no : Pa.Duo(kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, Nat.add(1n, M.ones(_)), z); (%one : Pa.Duo(kn, Fs.w_of(r2), Fs.w_of(r3), qn, u2, u3, Nat.add(_, M.ones(Nat.is_eq(nap, 60n))), z); duo)), other, scrap, sum,
    Ro.belt_turn(x, F.parts(t, sp, s2, c0, c1, c2, c3), tk, B.Lane{10n, Some{13n}, Game.North{}}, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, 1n+sold), True{}, rb, s2, 35n, 12n, 0n, low, nap, qn, road, clear, ride, {==}))

def turn10(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +r3: Fs.Run, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +clear: Ro.Clear(rb), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, 1n+f, Fs.St{m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, sold}, Fs.Gh{r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u}, Con{10n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, G.settle(10n, G.update(Some{G.Track{s2, False{}, Game.North{}, Some{13n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2, c3), tk, 10n, F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, F.Band{x, low, nap}, nb, done, rest, sold)))):
  (+ord, (k0, (k1, (k2, (k3, (ss, (sn, (sc, su)))))))) = good
  go10(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, nb, sold, done, rest, r0, r1, r2, r3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, x, low, nap, u, road, clear, On.own10(1n+f, done, rest, u0, u1, u2, u3, u8, u9, u, Fs.nap_of(bi), Fs.nap_of(bs), nap, ord), ord, k0, k1, k2, k3, sn, ss, sc, su)
