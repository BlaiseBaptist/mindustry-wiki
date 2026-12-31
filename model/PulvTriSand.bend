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
import ./PulvTriDock.bend as Do
import ./PulvTriMill.bend as Mi
import ./PulvTriOrder.bend as On
import ./PulvTriState.bend as Fs
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A turn of each of the two conveyors that take the sand away, in the 7x1 of PulvTri.
# Written by explore/pulver/proof/tribelts.py and pre.py, after PulvManySand of claude/bend2-pulver2.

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
      Mi.pred_le(q)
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

# A belt with an item doesn't fall asleep.
def dock_nap(b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +f: Nat, +h: Nat, +d: Do.Dock(b, sp, low, nap, n, w, f, h)) -> Ro.Napped(b, nap):
  match b:
    case Li.P0{}:
      Unit{}
    case Li.P1{p}:
      (z, more) = d
      z
    case Li.P2{p, q}:
      Empty.absurd(Ro.Napped(Li.P2{p, q}, nap), M.clash(d))
    case Li.P3{p, q, r}:
      Empty.absurd(Ro.Napped(Li.P3{p, q, r}, nap), M.clash(d))

def awake_one(+nap: Nat, +z: {nap == 0n : Nat}, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Empty:
  M.clash((%z : {Nat.is_eq(_, 60n) == True{} : Bool}; now))

def dock_rest(c: Bool, b: Li.Pos, +sp: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +f: Nat, +now: {Nat.is_eq(nap, 60n) == c : Bool}, +d: Do.Dock(b, sp, low, nap, n, w, f, 0n)) -> Do.Dock(b, sp, low, nap, n, w, f, M.ones(c)):
  match c b:
    case False{} b:
      d
    case True{} Li.P0{}:
      d
    case True{} Li.P1{p}:
      (z, more) = d
      Empty.absurd(Do.Dock(Li.P1{p}, sp, low, nap, n, w, f, 1n), awake_one(nap, z, now))
    case True{} Li.P2{p, q}:
      d
    case True{} Li.P3{p, q, r}:
      d

def sold_more8(+gone: Bool, +sold: Nat, +was: Nat, +x: Li.Pos, +b2: Li.Pos, +o: Nat, +kept: Nat, +made: Nat, +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, h: T.Le(made, Nat.add(Nat.add(sold, was), Nat.add(Nat.add(Li.count(x), o), kept)))) -> T.Le(made, Nat.add(Nat.add(Nat.add(M.ones(gone), sold), was), Nat.add(Nat.add(Li.count(b2), o), kept))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{7n}, T.V{5n}}, T.V{6n}}}}, T.Claim{T.V{7n}, T.Plus{T.V{4n}, T.V{1n}}}], [made, M.ones(gone), sold, was, Li.count(b2), o, kept, Li.count(x)], (h, (A.le_of_eq(Li.count(x), Nat.add(Li.count(b2), M.ones(gone)), Equal.sym(Nat, Nat.add(Li.count(b2), M.ones(gone)), Li.count(x), cnt)), Unit{})), {==})

def sold_more5(+gone: Bool, +sold: Nat, +was: Nat, +x: Li.Pos, +b2: Li.Pos, +o: Nat, +kept: Nat, +made: Nat, +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, h: T.Le(made, Nat.add(Nat.add(sold, was), Nat.add(Nat.add(o, Li.count(x)), kept)))) -> T.Le(made, Nat.add(Nat.add(Nat.add(M.ones(gone), sold), was), Nat.add(Nat.add(o, Li.count(b2)), kept))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{7n}}, T.V{6n}}}}, T.Claim{T.V{7n}, T.Plus{T.V{5n}, T.V{1n}}}], [made, M.ones(gone), sold, was, o, Li.count(b2), kept, Li.count(x)], (h, (A.le_of_eq(Li.count(x), Nat.add(Li.count(b2), M.ones(gone)), Equal.sym(Nat, Nat.add(Li.count(b2), M.ones(gone)), Li.count(x), cnt)), Unit{})), {==})


# ---- Belt 8 ----

def work8(gone: Bool, c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bc: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +x: Li.Pos, +low: U32, +nap: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat) -> {G.requeue(c, Ro.belt(0n, b2, low2, nap2), 8n, Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, 1n+sold))) == Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, F.Band{b2, low2, nap2}, nb, Nat.add(M.ones(gone), sold)}, put(c, 8n, done), left(c, rest)) : G.Work}:
  match gone c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def ord8(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.After8(c, f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Or.Ord(f, put(c, 8n, done), left(c, rest), u0, u1, u2, u4, u5, u7, 0n, n5, n7, n8):
  match c:
    case True{}:
      h
    case False{}:
      h

def end8(+c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bc: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +gone: Bool, +b2: Li.Pos, +low2: U32, +nap2: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +ordn: Or.Ord(f, put(c, 8n, done), left(c, rest), u0, u1, u2, u4, u5, u7, 0n, Fs.nap_of(bc), Fs.nap_of(bi), nap2), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +other: Fs.Dock5(bc, s2, qc, Fs.w_of(r2), u2, u5), +scrap: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), d, e, v, u4, u7, bi, lf), duo: Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, 1n, z), ride: Ro.Riding(rb, b2, low2, nap2, Nat.sub(qs, 1n)), +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), F.Band{x, low, nap}, bc, ks)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(8n, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, 1n+sold))})):
  %Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.requeue(_, Ro.belt(0n, b2, low2, nap2), 8n, Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, 1n+sold))))
  %Equal.sym(G.Work, G.requeue(c, Ro.belt(0n, b2, low2, nap2), 8n, Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, 1n+sold))), Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, F.Band{b2, low2, nap2}, nb, Nat.add(M.ones(gone), sold)}, put(c, 8n, done), left(c, rest)), work8(gone, c, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, m2, ks, fs, lf, bi, bc, nb, sold, done, rest, x, low, nap, b2, low2, nap2)) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, _)
  (Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, F.Band{b2, low2, nap2}, nb, Nat.add(M.ones(gone), sold)}, (Fs.Gh{r0, r1, r2, d, e, v, less(c, qs), qc, u0, u1, u2, u4, u5, u7, 0n}, (left(c, rest), (put(c, 8n, done), ({==}, (ordn, (k0, (k1, (k2, (((%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), less(c, qs), u0, u1, M.ones(_), z); duo_roll(c, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, z, duo)), ride_roll(c, rb, b2, low2, nap2, qs, ride)), (other, (scrap, sold_more8(gone, sold, was, x, b2, Fs.count_of(bc), Fs.pair_keeps(ks), Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), cnt, sum)))))))))))))

def fin8(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bc: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +r: G.Moved, +was9: {Nat.is_eq(nap, 60n) == False{} : Bool}, +ord: Or.Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u4, u5, u7, 1n, Fs.nap_of(bc), Fs.nap_of(bi), nap), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +other: Fs.Dock5(bc, s2, qc, Fs.w_of(r2), u2, u5), +scrap: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), d, e, v, u4, u7, bi, lf), this: Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, 1n, z), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), F.Band{x, low, nap}, bc, ks), rolled: Ro.Rolled(F.parts(t, sp, s2, c0, c1, c2), tk, B.Lane{8n, Some{10n}, Game.South{}}, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, 1n+sold), True{}, rb, s2, 35n, 12n, 0n, x, qs, r)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(8n, r)):
  (+b2, x1) = rolled
  (+low2, x2) = x1
  (+nap2, x3) = x2
  (+gone, x4) = x3
  (+stuck, x5) = x4
  (its, (can, (+jam, (+cnt, (held, ride))))) = x5
  %Equal.sym(G.Moved, r, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, 1n+sold))}, its) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(8n, _))
  end8(Nat.is_eq(nap2, 60n), t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bc, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, x, low, nap, gone, b2, low2, nap2, {==}, ord8(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u4, u5, u7, 0n, Fs.nap_of(bc), Fs.nap_of(bi), nap2, Or.ord_belt8(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u4, u5, u7, 0n, Fs.nap_of(bc), Fs.nap_of(bi), nap, nap2, was9, {==}, ord)), k0, k1, k2, other, scrap, this, not_stuck(stuck, rb, b2, low2, nap2, Nat.sub(qs, 1n), 35n, jam, ride), cnt, sum)

def go8(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bc: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +clear: Ro.Clear(rb), own: M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {u == 1n : Nat}), +ord: Or.Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u4, u5, u7, u, Fs.nap_of(bc), Fs.nap_of(bi), nap), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +other: Fs.Dock5(bc, s2, qc, Fs.w_of(r2), u2, u5), +scrap: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), d, e, v, u4, u7, bi, lf), this0: M.Both(Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, Fs.flag(u, F.Band{x, low, nap}), z), Ro.Riding(rb, x, low, nap, qs)), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), F.Band{x, low, nap}, bc, ks)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(8n, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{10n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 8n, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold)))):
  (+no, +one) = own
  (this, +ride) = this0
  fin8(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bc, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, x, low, nap, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{10n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 8n, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold)), no, (%one : Or.Ord(1n+f, done, Con{8n, rest}, u0, u1, u2, u4, u5, u7, _, Fs.nap_of(bc), Fs.nap_of(bi), nap); ord), k0, k1, k2, other, scrap, (%no : Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, Nat.add(1n, M.ones(_)), z); (%one : Pa.Duo(ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, Nat.add(_, M.ones(Nat.is_eq(nap, 60n))), z); this)), sum,
    Ro.belt_turn(x, F.parts(t, sp, s2, c0, c1, c2), tk, B.Lane{8n, Some{10n}, Game.South{}}, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, 1n+sold), True{}, rb, s2, 35n, 12n, 0n, low, nap, qs, road, clear, ride, {==}))

def turn8(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bc: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +clear: Ro.Clear(rb), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, sold}, Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u}, Con{8n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(8n, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{10n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 8n, F.work(m0, m1, m2, ks, fs, lf, bc, bi, F.Band{x, low, nap}, nb, done, rest, sold)))):
  (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
  go8(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bc, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, x, low, nap, u, road, clear, On.own8(1n+f, done, rest, u0, u1, u2, u4, u5, u7, u, Fs.nap_of(bc), Fs.nap_of(bi), nap, ord), ord, k0, k1, k2, dk, sc, ss, su)

# ---- Belt 5 ----

def work5(gone: Bool, c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +x: Li.Pos, +low: U32, +nap: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat) -> {G.requeue(c, Ro.belt(0n, b2, low2, nap2), 5n, Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, 1n+sold))) == Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, F.Band{b2, low2, nap2}, bi, bs, nb, Nat.add(M.ones(gone), sold)}, put(c, 5n, done), left(c, rest)) : G.Work}:
  match gone c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def ord5(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.After5(c, f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Or.Ord(f, put(c, 5n, done), left(c, rest), u0, u1, u2, u4, 0n, u7, u8, n5, n7, n8):
  match c:
    case True{}:
      h
    case False{}:
      h

def end5(+c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u7: Nat, +u8: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +gone: Bool, +b2: Li.Pos, +low2: U32, +nap2: Nat, +n2: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +ordn: Or.Ord(f, put(c, 5n, done), left(c, rest), u0, u1, u2, u4, 0n, u7, u8, nap2, Fs.nap_of(bi), Fs.nap_of(bs)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +other: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, bs), +scrap: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), d, e, v, u4, u7, bi, lf), ride: Do.Dock(b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, M.ones(c)), +nap5: Ro.Napped(b2, nap2), +cnt: {Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), bs, F.Band{x, low, nap}, ks)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(5n, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, 1n+sold))})):
  %Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.requeue(_, Ro.belt(0n, b2, low2, nap2), 5n, Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, 1n+sold))))
  %Equal.sym(G.Work, G.requeue(c, Ro.belt(0n, b2, low2, nap2), 5n, Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, 1n+sold))), Fs.whole(Fs.St{m0, m1, m2, ks, fs, lf, F.Band{b2, low2, nap2}, bi, bs, nb, Nat.add(M.ones(gone), sold)}, put(c, 5n, done), left(c, rest)), work5(gone, c, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, m2, ks, fs, lf, bi, bs, nb, sold, done, rest, x, low, nap, b2, low2, nap2)) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, _)
  (Fs.St{m0, m1, m2, ks, fs, lf, F.Band{b2, low2, nap2}, bi, bs, nb, Nat.add(M.ones(gone), sold)}, (Fs.Gh{r0, r1, r2, d, e, v, qs, n2, u0, u1, u2, u4, 0n, u7, u8}, (left(c, rest), (put(c, 5n, done), ({==}, (ordn, (k0, (k1, (k2, (other, (((%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Do.Dock(b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, M.ones(_)); ride), nap5), (scrap, sold_more5(gone, sold, was, x, b2, Fs.count_of(bs), Fs.pair_keeps(ks), Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), cnt, sum)))))))))))))

def fin5(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u7: Nat, +u8: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +r: G.Moved, +was9: {Nat.is_eq(nap, 60n) == False{} : Bool}, +ord: Or.Ord(1n+f, done, Con{5n, rest}, u0, u1, u2, u4, 1n, u7, u8, nap, Fs.nap_of(bi), Fs.nap_of(bs)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +other: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, bs), +scrap: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), d, e, v, u4, u7, bi, lf), this: Do.Dock(x, s2, low, nap, qc, Fs.w_of(r2), u2, 1n), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), bs, F.Band{x, low, nap}, ks), rolled: Do.Docked(F.parts(t, sp, s2, c0, c1, c2), tk, B.Lane{5n, Some{11n}, Game.South{}}, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, 1n+sold), s2, 0n, x, Fs.w_of(r2), u2, r)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(5n, r)):
  (+b2, x1) = rolled
  (+low2, x2) = x1
  (+nap2, x3) = x2
  (+gone, x4) = x3
  (+n2, x5) = x4
  (its, both_) = x5
  +both = {both_ : M.Both({Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, Do.Dock(b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, 0n))}
  %Equal.sym(G.Moved, r, G.Moved{Ro.belt(0n, b2, low2, nap2), Co.after(gone, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, 1n+sold))}, its) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(5n, _))
  end5(Nat.is_eq(nap2, 60n), t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bs, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u7, u8, x, low, nap, gone, b2, low2, nap2, n2, {==}, ord5(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u4, 0n, u7, u8, nap2, Fs.nap_of(bi), Fs.nap_of(bs), Or.ord_belt5(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u4, 0n, u7, u8, nap, Fs.nap_of(bi), Fs.nap_of(bs), nap2, was9, {==}, ord)), k0, k1, k2, other, scrap, dock_rest(Nat.is_eq(nap2, 60n), b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, {==}, T.second({Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, Do.Dock(b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, 0n), both)), dock_nap(b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, 0n, T.second({Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, Do.Dock(b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, 0n), both)), T.first({Nat.add(Li.count(b2), M.ones(gone)) == Li.count(x) : Nat}, Do.Dock(b2, s2, low2, nap2, n2, Fs.w_of(r2), u2, 0n), both), sum)

def go5(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u7: Nat, +u8: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, own: M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {u == 1n : Nat}), +ord: Or.Ord(1n+f, done, Con{5n, rest}, u0, u1, u2, u4, u, u7, u8, nap, Fs.nap_of(bi), Fs.nap_of(bs)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +k2: Fs.Mok(t, u2, h2, o2, m2, r2), +other: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, bs), +scrap: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), Fs.a_of(m2), Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), d, e, v, u4, u7, bi, lf), this0: Fs.Dock5(F.Band{x, low, nap}, s2, qc, Fs.w_of(r2), u2, u), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), bs, F.Band{x, low, nap}, ks)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(5n, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{11n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 5n, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold)))):
  (+no, +one) = own
  (+this, n0) = this0
  fin5(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bs, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u7, u8, x, low, nap, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{11n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 5n, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold)), no, (%one : Or.Ord(1n+f, done, Con{5n, rest}, u0, u1, u2, u4, _, u7, u8, nap, Fs.nap_of(bi), Fs.nap_of(bs)); ord), k0, k1, k2, other, scrap, (%no : Do.Dock(x, s2, low, nap, qc, Fs.w_of(r2), u2, Nat.add(1n, M.ones(_))); (%one : Do.Dock(x, s2, low, nap, qc, Fs.w_of(r2), u2, Nat.add(_, M.ones(Nat.is_eq(nap, 60n)))); this)), sum,
    Do.dock_turn(x, F.parts(t, sp, s2, c0, c1, c2), tk, B.Lane{5n, Some{11n}, Game.South{}}, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, 1n+sold), s2, 0n, low, nap, qc, Fs.w_of(r2), u2, {==}, (%no : Do.Dock(x, s2, low, nap, qc, Fs.w_of(r2), u2, Nat.add(1n, M.ones(_))); (%one : Do.Dock(x, s2, low, nap, qc, Fs.w_of(r2), u2, Nat.add(_, M.ones(Nat.is_eq(nap, 60n)))); this))))

def turn5(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u7: Nat, +u8: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +u: Nat, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, sold}, Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u, u7, u8}, Con{5n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(5n, G.update(Some{G.Track{s2, False{}, Game.South{}, Some{11n}, False{}}}, Ro.belt(0n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 5n, F.work(m0, m1, m2, ks, fs, lf, F.Band{x, low, nap}, bi, bs, nb, done, rest, sold)))):
  (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
  go5(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, m0, m1, m2, ks, fs, lf, bi, bs, nb, sold, done, rest, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u7, u8, x, low, nap, u, On.own5(1n+f, done, rest, u0, u1, u2, u4, u, u7, u8, nap, Fs.nap_of(bi), Fs.nap_of(bs), ord), ord, k0, k1, k2, ss, sc, dk, su)
