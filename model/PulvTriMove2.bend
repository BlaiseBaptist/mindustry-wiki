import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriDock.bend as Do
import ./PulvTriFront.bend as Fr
import ./PulvTriMill.bend as Mi
import ./PulvTriOrder.bend as On
import ./PulvTriOut.bend as Ex
import ./PulvTriSolo.bend as So
import ./PulvTriState.bend as Fs
import ./PulvTriTime.bend as Ti
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A turn of pulverizer 2 in the 7x1 of PulvTri keeps all that PulvTriState says of the
# state. Written by explore/pulver/proof/trimills.py and pre.py, after claude/bend2-pulver2.

def dock_if(gone: Bool, +b: F.Band) -> F.Band:
  match gone:
    case True{}:
      F.Band{Li.P1{M.middle()}, M.one(), 0n}
    case False{}:
      b

def nap_more(b: F.Band) -> {Fs.nap_of(Ex.more(b)) == 0n : Nat}:
  match b:
    case F.Band{x, low, nap}:
      {==}

def nap_same(gone: Bool, +b: F.Band) -> {Fs.nap_of(Mi.band_if(gone, b)) == Fs.nap_of(dock_if(gone, b)) : Nat}:
  match gone:
    case True{}:
      nap_more(b)
    case False{}:
      {==}

def shut_if(gone: Bool, +q: Nat) -> Nat:
  match gone:
    case True{}:
      15n
    case False{}:
      q

def work2(gone: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +a: Nat, +p: U32, +turn: Nat, +j: Nat, +a2: Nat, +p2: U32) -> {G.settle(2n, G.Moved{So.oven(a2, p2, j), Co.after(gone, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(bc), 5n, rest), sold))}) == Fs.whole(Fs.St{m0, m1, F.Mill{a2, p2, j}, ks, fs, lf, dock_if(gone, bc), bi, bs, nb, sold}, Con{2n, done}, Mi.todo_if(gone, bc, 5n, rest)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

# The conveyor is empty when a sand comes.
def Bare(gone: Bool, +bc: F.Band) -> Data:
  match gone:
    case True{}:
      {Fs.count_of(bc) == 0n : Nat}
    case False{}:
      Unit

def gets(gone: Bool, +bc: F.Band, +no: Bare(gone, bc)) -> T.Le(Nat.add(M.ones(gone), Fs.count_of(bc)), Fs.count_of(dock_if(gone, bc))):
  match gone:
    case True{}:
      %Equal.sym(Nat, Fs.count_of(bc), 0n, no) : T.Le(1n+_, 1n)
      {==}
    case False{}:
      A.le_refl(Fs.count_of(bc))

def sand2(+gone: Bool, +ks: Pa.Kept, +bs: F.Band, +bc: F.Band, +was: Nat, +sold: Nat, +r0: Fs.Run, +r1: Fs.Run, +made: Nat, +mk: Nat, +no: Bare(gone, bc), +cnt: {M.ones(gone) == mk : Nat},
  h: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), made), bs, bc, ks)) -> Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Nat.add(mk, made)), bs, dock_if(gone, bc), ks):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.V{8n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{9n}}, T.V{8n}}}}, T.Claim{T.Plus{T.V{10n}, T.V{9n}}, T.V{7n}}, T.Claim{T.V{2n}, T.V{10n}}], [Fs.made_of(r0), Fs.made_of(r1), mk, made, sold, was, Fs.count_of(bs), Fs.count_of(dock_if(gone, bc)), Fs.pair_keeps(ks), Fs.count_of(bc), M.ones(gone)], (h, (gets(gone, bc, no), (A.le_of_eq(mk, M.ones(gone), Equal.sym(Nat, M.ones(gone), mk, cnt)), Unit{}))), {==})

def end2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +gone: Bool, +j: Nat, +a2: Nat, +p2: U32, +w2: Nat, +left2: Nat, +y: Nat, +mk: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), +spare: Or.Spare(rest, u0, u1, 0n, f), +ordn: Or.Ord(f, Con{2n, done}, rest, u0, u1, 0n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +sand: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, bs), +lead: Fs.Lead7(bi, ra, sp, e), +timed: Ti.Timed(t, v, Ti.timer_of(lf)), +dry: Fs.Dry(Fs.flag(u7, bi), Fs.count_of(bi), l), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), made), bs, bc, ks), +bare: Bare(gone, bc), +cnt: {M.ones(gone) == mk : Nat}, dn: Fs.Dock5(dock_if(gone, bc), s2, shut_if(gone, qc), w2, 0n, Mi.turns_if(gone, u5, bc)), mine: Fs.Mok(t, 0n, h2, o2, F.Mill{a2, p2, j}, Fs.Run{w2, left2, y, Nat.add(mk, made)}), tn: Bk.Turn(B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), a2, Fs.w_of(r0), Fs.w_of(r1), w2, d, Fs.count_of(bi), e, v, Fs.flag(u7, bi), u4, Bk.sum3(u0, u1, 0n), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(y, h2)))) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, G.Moved{So.oven(a2, p2, j), Co.after(gone, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(bc), 5n, rest), sold))})):
  (+c, (books, cold)) = tn
  %Equal.sym(G.Work, G.settle(2n, G.Moved{So.oven(a2, p2, j), Co.after(gone, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(bc), 5n, rest), sold))}), Fs.whole(Fs.St{m0, m1, F.Mill{a2, p2, j}, ks, fs, lf, dock_if(gone, bc), bi, bs, nb, sold}, Con{2n, done}, Mi.todo_if(gone, bc, 5n, rest)), work2(gone, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, a, p, turn, j, a2, p2)) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, _)
  (Fs.St{m0, m1, F.Mill{a2, p2, j}, ks, fs, lf, dock_if(gone, bc), bi, bs, nb, sold}, (Fs.Gh{r0, r1, Fs.Run{w2, left2, y, Nat.add(mk, made)}, c, e, v, qs, shut_if(gone, qc), u0, u1, 0n, u4, Mi.turns_if(gone, u5, bc), u7, u8}, (Mi.todo_if(gone, bc, 5n, rest), (Con{2n, done}, ({==}, ((%nap_same(gone, bc) : Or.Ord(f, Con{2n, done}, Mi.todo_if(gone, bc, 5n, rest), u0, u1, 0n, u4, Mi.turns_if(gone, u5, bc), u7, u8, _, Fs.nap_of(bi), Fs.nap_of(bs)); Mi.ord_if5(gone, f, Con{2n, done}, rest, u0, u1, 0n, u4, u5, u7, u8, bc, Fs.nap_of(bi), Fs.nap_of(bs), spare, ordn)), (k0, (k1, (mine, (sand, (dn, ((lead, (timed, (dry, (cold, books)))), sand2(gone, ks, bs, bc, was, sold, r0, r1, made, mk, bare, cnt, sum)))))))))))))

def bare(gone: Bool, b: F.Band, +s2: U32, +n: Nat, +w: Nat, +mk: Nat, +w2: Nat, +u5: Nat, +h1: T.Le(Fs.flag(u5, b), 1n), +lf: So.Left(gone, w, mk, w2), +dock: Fs.Dock5(b, s2, n, w, 1n, u5)) -> Bare(gone, b):
  match gone b:
    case True{} F.Band{+x, +low, +nap}:
      (+z, more) = lf
      (dk, n0) = dock
      Equal.cong(Li.Pos, Nat, y => Li.count(y), x, Li.P0{}, T.first({x == Li.P0{} : Li.Pos}, {low == M.one() : U32}, Do.is_free(x, s2, low, nap, n, w, 1n, Nat.add(u5, O.slept(nap)), h1, z, dk)))
    case False{} b:
      Unit{}

def ones_is(gone: Bool, +w: Nat, +mk: Nat, +w2: Nat, lf: So.Left(gone, w, mk, w2)) -> {M.ones(gone) == mk : Nat}:
  match gone:
    case True{}:
      (z, (e, i)) = lf
      Equal.sym(Nat, mk, 1n, e)
    case False{}:
      (e, i) = lf
      Equal.sym(Nat, mk, 0n, e)

def dock_in(+p: U32, +e: {M.middle() == p : U32}, +s2: U32, +slow: {18790482 == s2 : U32}, +w2: Nat, +i: {w2 == 39n : Nat}, +h: Nat) -> Do.Dock(Li.P1{p}, s2, M.one(), 0n, 15n, w2, 0n, h):
  %Equal.sym(Nat, w2, 39n, i) : Do.Dock(Li.P1{p}, s2, M.one(), 0n, 15n, _, 0n, h)
  Do.dock_in(p, s2, h, (%slow : M.Yes(Fr.reach(15n, p, _)); Do.from_middle(p, e)))

def dock_new(gone: Bool, b: F.Band, +s2: U32, +slow: {18790482 == s2 : U32}, +n: Nat, +w: Nat, +mk: Nat, +w2: Nat, +u5: Nat, lf: So.Left(gone, w, mk, w2), +dock: Fs.Dock5(b, s2, n, w, 1n, u5)) -> Fs.Dock5(dock_if(gone, b), s2, shut_if(gone, n), w2, 0n, Mi.turns_if(gone, u5, b)):
  match gone b:
    case True{} +b:
      (z, (e, i)) = lf
      (dock_in(M.middle(), {==}, s2, slow, w2, i, Nat.add(Mi.turns_if(True{}, u5, b), 0n)), {==})
    case False{} F.Band{+x, +low, +nap}:
      (e, i) = lf
      (dk, n0) = dock
      (Do.dock_on(x, s2, low, nap, n, w, Nat.add(u5, O.slept(nap)), w2, i, dk), n0)

def mid2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +gone: Bool, +j: Nat, +a2: Nat, +p2: U32, +w2: Nat, +left2: Nat, +y: Nat, +mk: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), +spare: Or.Spare(rest, u0, u1, 0n, f), +ordn: Or.Ord(f, Con{2n, done}, rest, u0, u1, 0n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +sand: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, bs), +lead: Fs.Lead7(bi, ra, sp, e), +timed: Ti.Timed(t, v, Ti.timer_of(lf)), +dry: Fs.Dry(Fs.flag(u7, bi), Fs.count_of(bi), l), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), made), bs, bc, ks), +dock: Fs.Dock5(bc, s2, qc, w, 1n, u5), +flag5: T.Le(Fs.flag(u5, bc), 1n), +po: {p == o2 : U32}, +a10: T.Le(a, 10n), +w39: T.Le(w, 39n), +flag7: T.Le(Fs.flag(u7, bi), 1n), +turns: T.Le(Bk.sum3(u0, u1, 1n), 3n), +cold: Bk.Cold(B.warm_of(tk), k, d), +books: Bk.Books(k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), a, Fs.w_of(r0), Fs.w_of(r1), w, d, Fs.count_of(bi), e, v, Fs.flag(u7, bi), u4, Bk.sum3(u0, u1, 1n), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), h2)), +lft: So.Left(gone, w, mk, w2), wound: C.Wound(t, left2, w2, p2), tal: Co.Tally(t, Nat.add(y, h2), left2, Nat.add(mk, made)), pace: Co.Pace(t, y, p, p2), +did: Co.Did(y, mk, B.warm_of(tk), a, w, a2, w2)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, G.Moved{So.oven(a2, p2, j), Co.after(gone, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(bc), 5n, rest), sold))})):
  end2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, gone, j, a2, p2, w2, left2, y, mk, road, slow, beat, g40, spare, ordn, k0, k1, sand, lead, timed, dry, sum, bare(gone, bc, s2, qc, w, mk, w2, u5, flag5, lft, dock), ones_is(gone, w, mk, w2, lft), dock_new(gone, bc, s2, slow, qc, w, mk, w2, u5, lft, dock), (wound, (tal, ((%po : Co.Pace(t, y, _, p2); pace), Mi.did_lim(y, mk, B.warm_of(tk), a, w, a2, w2, a10, w39, did)))), Bk.mill_turn2(y, mk, B.warm_of(tk), k, g, l, base, d, Fs.count_of(bi), e, v, Fs.flag(u7, bi), u4, Fs.a_of(m0), Fs.w_of(r0), u0, Nat.add(Fs.y_of(r0), h0), Fs.a_of(m1), Fs.w_of(r1), u1, Nat.add(Fs.y_of(r1), h1), a, w, h2, a2, w2, g40, flag7, w39, Mi.mok_lim(m0, r0, t, u0, h0, o0, k0), Mi.mok_lim(m1, r1, t, u1, h1, o1, k1), turns, cold, did, books))

def fin2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), +spare: Or.Spare(rest, u0, u1, 0n, f), +ordn: Or.Ord(f, Con{2n, done}, rest, u0, u1, 0n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +sand: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, bs), +lead: Fs.Lead7(bi, ra, sp, e), +timed: Ti.Timed(t, v, Ti.timer_of(lf)), +dry: Fs.Dry(Fs.flag(u7, bi), Fs.count_of(bi), l), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), made), bs, bc, ks), +dock: Fs.Dock5(bc, s2, qc, w, 1n, u5), +flag5: T.Le(Fs.flag(u5, bc), 1n), +po: {p == o2 : U32}, +a10: T.Le(a, 10n), +w39: T.Le(w, 39n), +flag7: T.Le(Fs.flag(u7, bi), 1n), +turns: T.Le(Bk.sum3(u0, u1, 1n), 3n), +cold: Bk.Cold(B.warm_of(tk), k, d), +books: Bk.Books(k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), a, Fs.w_of(r0), Fs.w_of(r1), w, d, Fs.count_of(bi), e, v, Fs.flag(u7, bi), u4, Bk.sum3(u0, u1, 1n), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), h2)), +r: G.Moved, td: So.Cooked(t, tk, F.parts(t, sp, s2, c0, c1, c2), 2n, B.permute(c2, F.near2()), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(bc), 5n, rest), sold), a, w, h2, made, p, r)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, r)):
  (+j, x3) = td
  (+gone, x4) = x3
  (+a2, x5) = x4
  (+p2, x6) = x5
  (+w2, x7) = x6
  (+left2, x8) = x7
  (+y, x9) = x8
  (+mk, xa) = x9
  (its, (+lft, (wound, (tal, (pace, did))))) = xa
  %Equal.sym(G.Moved, r, G.Moved{So.oven(a2, p2, j), Co.after(gone, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(bc), 5n, rest), sold))}, its) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, _))
  mid2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, gone, j, a2, p2, w2, left2, y, mk, road, slow, beat, g40, spare, ordn, k0, k1, sand, lead, timed, dry, sum, dock, flag5, po, a10, w39, flag7, turns, cold, books, lft, wound, tal, pace, did)

def one2(+u0: Nat, +u1: Nat) -> {Nat.add(u0, Nat.add(u1, 1n)) == 1n+Nat.add(u0, Nat.add(u1, 0n)) : Nat}:
  Equal.sym(Nat, 1n+Bk.sum3(u0, u1, 0n), Bk.sum3(u0, u1, 1n), Bk.up2(u0, u1, 0n))

# What the conveyor says when a craft can end.
def way_out(b: F.Band, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +n: Nat, +u5: Nat, +h1: T.Le(Fs.flag(u5, b), 1n), +dock: Fs.Dock5(b, s2, n, w, 1n, u5), +zz: {w == 0n : Nat}) ->
    Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2), 2n, B.permute(c2, F.near2()), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, b, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(b), 5n, rest), sold), True{}):
  match b:
    case F.Band{+x, +low, +nap}:
      (dk, n0) = dock
      +el = {Do.is_free(x, s2, low, nap, n, w, 1n, Nat.add(u5, O.slept(nap)), h1, zz, dk) : M.Both({x == Li.P0{} : Li.Pos}, {low == M.one() : U32})}
      %Equal.sym(Li.Pos, x, Li.P0{}, T.first({x == Li.P0{} : Li.Pos}, {low == M.one() : U32}, el)) : Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2), 2n, B.permute(c2, F.near2()), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{_, low, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Nat.is_eq(nap, 60n), 5n, rest), sold), True{})
      %Equal.sym(U32, low, M.one(), T.second({x == Li.P0{} : Li.Pos}, {low == M.one() : U32}, el)) : Co.Exits(t, tk, F.parts(t, sp, s2, c0, c1, c2), 2n, B.permute(c2, F.near2()), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P0{}, _, nap}, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Nat.is_eq(nap, 60n), 5n, rest), sold), True{})
      Ex.exits2(t, sp, s2, c0, c1, c2, m0, m1, F.Mill{a, p, turn}, ks, fs, lf, nap, bi, bs, nb, done, rest, sold, tk)

# What is known of a pulverizer that still has its turn.
def Now(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +w: Nat, +left: Nat, +made: Nat) -> Data:
  M.Both({p == o : U32}, M.Both(C.Wound(t, left, w, p), M.Both(Co.Tally(t, h, left, made), M.Both(T.Le(a, 10n), T.Le(w, 39n)))))

def now_of(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, m: Fs.Mok(t, 1n, h, o, F.Mill{a, p, turn}, Fs.Run{w, left, 0n, made})) -> Now(t, h, o, a, p, w, left, made):
  (wound, (tal, ((y0, po), lim))) = m
  (po, (wound, (tal, lim)))

def do2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), +ord: Or.Ord(1n+f, done, Con{2n, rest}, u0, u1, 1n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs)), +k0: Fs.Mok(t, u0, h0, o0, m0, r0), +k1: Fs.Mok(t, u1, h1, o1, m1, r1), +sand: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, bs), +dock: Fs.Dock5(bc, s2, qc, w, 1n, u5), sc: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, Fs.a_of(m0), Fs.a_of(m1), a, Fs.w_of(r0), Fs.w_of(r1), w, Bk.sum3(u0, u1, 1n), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), h2), d, e, v, u4, u7, bi, lf), +sum: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), made), bs, bc, ks), mine: Now(t, h2, o2, a, p, w, left, made)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, G.update(Some{F.cook_part(t, F.near2(), c2)}, So.oven(a, p, turn), F.parts(t, sp, s2, c0, c1, c2), tk, 2n, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold)))):
  
  (+lead, (+timed, (+dry, (+cold, books)))) = sc
  (+po, (+wound, (+tal, (+a10, w39)))) = mine
  fin2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, road, slow, beat, g40, Or.ord_spare(2n, f, done, rest, u0, u1, 1n, u4, u5, u7, u8, u0, u1, 0n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord, one2(u0, u1)), Or.ord_go(2n, f, done, rest, u0, u1, 1n, u4, u5, u7, u8, u0, u1, 0n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord, {==}, {==}, {==}, {==}, {==}, {==}, {==}), k0, k1, sand, lead, timed, dry, sum, dock, Mi.flag_most(u5, bc, On.most5(1n+f, done, Con{2n, rest}, u0, u1, 1n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord)), po, a10, w39, Mi.flag_most(u7, bi, On.most7(1n+f, done, Con{2n, rest}, u0, u1, 1n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord)), Mi.three(u0, u1, 1n, On.most0(1n+f, done, Con{2n, rest}, u0, u1, 1n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord), On.most1(1n+f, done, Con{2n, rest}, u0, u1, 1n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord), {==}), cold, books, G.update(Some{F.cook_part(t, F.near2(), c2)}, So.oven(a, p, turn), F.parts(t, sp, s2, c0, c1, c2), tk, 2n, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold)),
    So.solo_turn(t, tk, F.parts(t, sp, s2, c0, c1, c2), 2n, B.permute(c2, F.near2()), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold), F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, F.Band{Li.P1{M.middle()}, M.one(), 0n}, bi, bs, nb, done, M.wake(Ex.naps(bc), 5n, rest), sold), a, w, h2, made, p, turn, left, wound, tal, zz => way_out(bc, t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bi, bs, nb, sold, done, rest, a, p, turn, w, qc, u5, Mi.flag_most(u5, bc, On.most5(1n+f, done, Con{2n, rest}, u0, u1, 1n, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord)), dock, zz)))

def go2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, Fs.Run{w, left, 0n, made}, d, e, v, qs, qc, u0, u1, 1n, u4, u5, u7, u8}, Con{2n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, G.update(Some{F.cook_part(t, F.near2(), c2)}, So.oven(a, p, turn), F.parts(t, sp, s2, c0, c1, c2), tk, 2n, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold)))):
  (ord, (k0, (k1, (k2, (ss, (dock, (sc, sum))))))) = good
  do2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, road, slow, beat, g40, ord, k0, k1, ss, dock, sc, sum, now_of(t, h2, o2, a, p, turn, w, left, made, k2))

def no_work(+t: M.Timing, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, r: Fs.Run, m: Fs.Mok(t, 1n, h, o, F.Mill{a, p, turn}, r)) -> {Fs.y_of(r) == 0n : Nat}:
  match r:
    case Fs.Run{w, left, y, made}:
      (wound, (tal, ((e, po), lim))) = m
      e

def its2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +y0: Nat, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, Fs.Run{w, left, y0, made}, d, e, v, qs, qc, u0, u1, 1n, u4, u5, u7, u8}, Con{2n, rest}, done)) -> {y0 == 0n : Nat}:
  (ord, (k0, (k1, (k2, more)))) = good
  no_work(t, h2, o2, a, p, turn, Fs.Run{w, left, y0, made}, k2)

def now2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +y0: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), +good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, Fs.Run{w, left, y0, made}, d, e, v, qs, qc, u0, u1, 1n, u4, u5, u7, u8}, Con{2n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, G.update(Some{F.cook_part(t, F.near2(), c2)}, So.oven(a, p, turn), F.parts(t, sp, s2, c0, c1, c2), tk, 2n, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold)))):
  go2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, road, slow, beat, g40, (%its2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, y0, good) : Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, Fs.Run{w, left, _, made}, d, e, v, qs, qc, u0, u1, 1n, u4, u5, u7, u8}, Con{2n, rest}, done); good))

def has2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +y0: Nat, +u2: Nat, good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, Fs.Run{w, left, y0, made}, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, Con{2n, rest}, done)) -> {u2 == 1n : Nat}:
  (ord, more) = good
  T.second({Nat.is_eq(0n, 60n) == False{} : Bool}, {u2 == 1n : Nat}, On.own2(1n+f, done, rest, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), Fs.nap_of(bi), Fs.nap_of(bs), ord))

def turn2(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +m0: F.Mill, +m1: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +sold: Nat, +done: +List<Nat>, +rest: +List<Nat>, +r0: Fs.Run, +u0: Nat, +r1: Fs.Run, +u1: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +left: Nat, +made: Nat, +y0: Nat, +u2: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +slow: {18790482 == s2 : U32}, +beat: Co.Beat(B.fire_of(tk), z), +g40: T.Le(g, Nat.mul(40n, k)), +good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, Fs.Run{w, left, y0, made}, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8}, Con{2n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(2n, G.update(Some{F.cook_part(t, F.near2(), c2)}, So.oven(a, p, turn), F.parts(t, sp, s2, c0, c1, c2), tk, 2n, F.work(m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, done, rest, sold)))):
  now2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, y0, road, slow, beat, g40, (%has2(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, m0, m1, ks, fs, lf, bc, bi, bs, nb, sold, done, rest, r0, u0, r1, u1, d, e, v, qs, qc, u4, u5, u7, u8, f, a, p, turn, w, left, made, y0, u2, good) : Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{m0, m1, F.Mill{a, p, turn}, ks, fs, lf, bc, bi, bs, nb, sold}, Fs.Gh{r0, r1, Fs.Run{w, left, y0, made}, d, e, v, qs, qc, u0, u1, _, u4, u5, u7, u8}, Con{2n, rest}, done); good))
