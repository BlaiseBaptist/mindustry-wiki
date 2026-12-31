import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriFront.bend as Fr
import ./PulvTriMill.bend as Mi
import ./PulvTriOrder.bend as On
import ./PulvTriSand.bend as Sa
import ./PulvTriScrap.bend as Sc
import ./PulvTriState.bend as Fs
import ./PulvTriTime.bend as Ti
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A turn of the belt that brings the scrap, in the 7x1 of PulvTri: one of the first two
# pulverizers with less than 10 takes the front item, or both have 10.
# Written by explore/pulver/proof/pre.py from triTake.src.

def got(gone: Bool, first: Bool) -> Nat:
  match gone:
    case True{}:
      M.ones(first)
    case False{}:
      0n

def side(gone: Bool, +new: B.Sides, +old: B.Sides) -> B.Sides:
  match gone:
    case True{}:
      new
    case False{}:
      old

# The unloader's six turns begin anew where a scrap is taken.
def again(gone: Bool, +v: Nat) -> Nat:
  match gone:
    case True{}:
      6n
    case False{}:
      v

def six_left(+t: M.Timing, +v: Nat, +timer: U32, h: Ti.Timed(t, v, timer)) -> Ti.Near(t, 6n, timer):
  (a, b) = h
  ({==}, (Ti.six(t, timer), b))

def timed_again(gone: Bool, +t: M.Timing, +v: Nat, +timer: U32, +h: Ti.Near(t, v, timer)) -> Ti.Near(t, again(gone, v), timer):
  match gone:
    case True{}:
      (le, more) = h
      six_left(t, v, timer, more)
    case False{}:
      h

# ---- What a pulverizer gets ----

def Fit(gone: Bool, first: Bool, +a: Nat) -> Data:
  T.Le(Nat.add(got(gone, first), a), 10n)

def fits(gone: Bool, go: Bool, first: Bool, +a0: Nat, +a1: Nat, +le0: T.Le(a0, 10n), +le1: T.Le(a1, 10n), +can: Co.may(gone, go), +sh: Sc.Shared(go, first, a0, a1)) -> M.Both(Fit(gone, first, a0), Fit(gone, Bool.not(first), a1)):
  match gone go first:
    case False{} +go +first:
      (le0, le1)
    case True{} True{} True{}:
      (A.succ_le_of_lt(a0, 10n, sh), le1)
    case True{} True{} False{}:
      (le0, A.succ_le_of_lt(a1, 10n, sh))
    case True{} False{} +first:
      Empty.absurd(M.Both(Fit(True{}, first, a0), Fit(True{}, Bool.not(first), a1)), M.clash(can))

def mok_got(r: Fs.Run, +b: Nat, +t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +fit: T.Le(b, 10n), k: Fs.Mok(t, u, h, o, F.Mill{a, p, turn}, r)) -> Fs.Mok(t, u, h, o, F.Mill{b, p, turn}, r):
  match r:
    case Fs.Run{w, left, y, made}:
      (wound, (tal, (yet, (a10, w39)))) = k
      (wound, (tal, (yet, (fit, w39))))

def mok_ten(r: Fs.Run, +t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, k: Fs.Mok(t, u, h, o, F.Mill{a, p, turn}, r)) -> T.Le(a, 10n):
  match r:
    case Fs.Run{w, left, y, made}:
      (wound, (tal, (yet, (a10, w39)))) = k
      a10

# ---- The sums ----

# What the belt's visit does to the front item.
def Moves(gone: Bool, stuck: Bool, +e: Nat, +e2: Nat) -> Data:
  match gone stuck:
    case True{} stuck:
      {e2 == 13n : Nat}
    case False{} True{}:
      {e2 == 1n : Nat}
    case False{} False{}:
      M.Both({e == 1n+e2 : Nat}, T.Le(1n, e2))

def one_on(m: Nat) -> {1n+m == Nat.add(m, 1n) : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+c:
      Equal.cong(Nat, Nat, y => 1n+y, 1n+c, Nat.add(c, 1n), one_on(c))

def none_on(m: Nat) -> {m == Nat.add(m, 0n) : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+c:
      Equal.cong(Nat, Nat, y => 1n+y, c, Nat.add(c, 0n), none_on(c))

def dry_none(n: Nat, +l: Nat, +z: {n == 0n : Nat}, +dry: Fs.Dry(1n, n, l)) -> {l == 0n : Nat}:
  match n:
    case 0n:
      dry
    case 1n+c:
      Empty.absurd({l == 0n : Nat}, M.clash((%z : T.Le(1n, _); A.zero_le(c))))

def dry_any(m: Nat, +l: Nat, +z: {l == 0n : Nat}) -> Fs.Dry(1n, m, l):
  match m:
    case 0n:
      z
    case 1n+c:
      Unit{}

# The belt was empty.
def visit_none(c: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +e: Nat, +e2: Nat, +v: Nat, +h: Nat, +u: Nat, +got_: Nat, +n: Nat, +z: {n == 0n : Nat}, +dry: Fs.Dry(1n, n, l), h0: Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, 1n, h, u, got_)) -> Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, M.ones(c), h, u, got_):
  match c:
    case True{}:
      h0
    case False{}:
      Bk.dries(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, 1n, h, u, got_, z, dry_none(n, l, z, dry), h0)

# It had something.
def visit(gone: Bool, stuck: Bool, go: Bool, first: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +e: Nat, +e2: Nat, +v: Nat, +h: Nat, +u: Nat, +got_: Nat, +n: Nat, +m: Nat, +cnt: {Nat.add(m, M.ones(gone)) == n : Nat}, +can: Co.may(gone, go), +jam: Co.may(stuck, Bool.not(go)), +sh: Sc.Shared(go, first, a0, a1), +h1: T.Le(h, 1n), +goes: Moves(gone, stuck, e, e2), +h0: Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, 1n, h, u, got_)) ->
    Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, again(gone, v), 0n, h, u, got_):
  match gone stuck go first:
    case True{} +stuck True{} True{}:
      %Equal.sym(Nat, e2, 13n, goes) : Bk.Books(k, g, l, base, 1n+a0, a1, a2, w0, w1, w2, d, m, _, 6n, 0n, h, u, got_)
      Bk.handed0(k, g, l, base, a0, a1, a2, w0, w1, w2, d, m, e, v, 1n, h, u, got_, sh, {==}, (%Equal.sym(Nat, 1n+m, n, Equal.trans(Nat, 1n+m, Nat.add(m, 1n), n, one_on(m), cnt)) : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, _, e, v, 1n, h, u, got_); h0))
    case True{} +stuck True{} False{}:
      %Equal.sym(Nat, e2, 13n, goes) : Bk.Books(k, g, l, base, a0, 1n+a1, a2, w0, w1, w2, d, m, _, 6n, 0n, h, u, got_)
      Bk.handed1(k, g, l, base, a0, a1, a2, w0, w1, w2, d, m, e, v, 1n, h, u, got_, sh, {==}, (%Equal.sym(Nat, 1n+m, n, Equal.trans(Nat, 1n+m, Nat.add(m, 1n), n, one_on(m), cnt)) : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, _, e, v, 1n, h, u, got_); h0))
    case True{} +stuck False{} +first:
      Empty.absurd(Bk.Books(k, g, l, base, Nat.add(got(True{}, first), a0), Nat.add(got(True{}, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, 6n, 0n, h, u, got_), M.clash(can))
    case False{} True{} False{} first:
      (+e0, +e1) = sh
      %Equal.sym(Nat, e2, 1n, goes) : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, m, _, v, 0n, h, u, got_)
      %Equal.sym(Nat, m, n, Equal.trans(Nat, m, Nat.add(m, 0n), n, none_on(m), cnt)) : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, _, 1n, v, 0n, h, u, got_)
      Bk.refused(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, 1n, h, u, got_, e0, e1, h1, h0)
    case False{} True{} True{} first:
      Empty.absurd(Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, m, e2, v, 0n, h, u, got_), M.clash(jam))
    case False{} False{} go first:
      (+ee, +some) = goes
      %Equal.sym(Nat, m, n, Equal.trans(Nat, m, Nat.add(m, 0n), n, none_on(m), cnt)) : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, _, e2, v, 0n, h, u, got_)
      Bk.slides(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e2, v, h, u, got_, some, (%ee : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, _, v, 1n, h, u, got_); h0))

def after_none(+gone: Bool, +first: Bool, +c: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +e: Nat, +e2: Nat, +v: Nat, +h: Nat, +u: Nat, +got_: Nat, +n: Nat, +m: Nat, +z: {n == 0n : Nat}, +cnt: {Nat.add(m, M.ones(gone)) == n : Nat}, +dry: Fs.Dry(1n, n, l), +no: {gone == False{} : Bool}, +ee: {e2 == e : Nat}, +h0: Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, 1n, h, u, got_)) -> Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, again(gone, v), M.ones(c), h, u, got_):
  %Equal.sym(Bool, gone, False{}, no) : Bk.Books(k, g, l, base, Nat.add(got(_, first), a0), Nat.add(got(_, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, again(_, v), M.ones(c), h, u, got_)
  %Equal.sym(Nat, e2, e, ee) : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, m, _, v, M.ones(c), h, u, got_)
  %Equal.sym(Nat, m, n, Equal.trans(Nat, m, Nat.add(m, 0n), n, none_on(m), (%no : {Nat.add(m, M.ones(_)) == n : Nat}; cnt))) : Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, _, e, v, M.ones(c), h, u, got_)
  visit_none(c, k, g, l, base, a0, a1, a2, w0, w1, w2, d, e, e2, v, h, u, got_, n, z, dry, h0)

def awake_is(c: Bool, +nap: Nat, +now: {Nat.is_eq(nap, 60n) == c : Bool}, +z: {nap == 0n : Nat}) -> {0n == M.ones(c) : Nat}:
  match c:
    case True{}:
      Empty.absurd({0n == 1n : Nat}, Sa.awake_one(nap, z, now))
    case False{}:
      {==}

def none_goes(gone: Bool, stuck: Bool, +e: Nat, +e2: Nat, +n1: M.No(gone), +n2: M.No(stuck), goes: Fr.Goes(gone, stuck, Li.P0{}, e, e2)) -> {e2 == e : Nat}:
  match gone stuck:
    case True{} stuck:
      Empty.absurd({e2 == e : Nat}, A.true_false(n1))
    case False{} True{}:
      Empty.absurd({e2 == e : Nat}, A.true_false(n2))
    case False{} False{}:
      goes

def some_goes1(gone: Bool, stuck: Bool, +p: U32, +q: U32, +r: U32, +e: Nat, +e2: Nat, goes: Fr.Goes(gone, stuck, Li.P1{p}, e, e2)) -> Moves(gone, stuck, e, e2):
  match gone stuck:
    case True{} stuck:
      goes
    case False{} True{}:
      goes
    case False{} False{}:
      goes

def some_goes2(gone: Bool, stuck: Bool, +p: U32, +q: U32, +r: U32, +e: Nat, +e2: Nat, goes: Fr.Goes(gone, stuck, Li.P2{p, q}, e, e2)) -> Moves(gone, stuck, e, e2):
  match gone stuck:
    case True{} stuck:
      goes
    case False{} True{}:
      goes
    case False{} False{}:
      goes

def some_goes3(gone: Bool, stuck: Bool, +p: U32, +q: U32, +r: U32, +e: Nat, +e2: Nat, goes: Fr.Goes(gone, stuck, Li.P3{p, q, r}, e, e2)) -> Moves(gone, stuck, e, e2):
  match gone stuck:
    case True{} stuck:
      goes
    case False{} True{}:
      goes
    case False{} False{}:
      goes

def after(x: Li.Pos, +gone: Bool, +stuck: Bool, +go: Bool, +first: Bool, +c: Bool, +nap2: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +e: Nat, +e2: Nat, +v: Nat, +h: Nat, +u: Nat, +got_: Nat, +m: Nat, +cnt: {Nat.add(m, M.ones(gone)) == Li.count(x) : Nat}, +can: Co.may(gone, go), +jam: Co.may(stuck, Bool.not(go)), +sh: Sc.Shared(go, first, a0, a1), +h1: T.Le(h, 1n), +dry: Fs.Dry(1n, Li.count(x), l), +rests: Fr.Rests(x, gone, stuck, nap2), +goes: Fr.Goes(gone, stuck, x, e, e2), +h0: Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, Li.count(x), e, v, 1n, h, u, got_)) -> Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, again(gone, v), M.ones(c), h, u, got_):
  match x:
    case Li.P0{}:
      (+n1, +n2) = rests
      after_none(gone, first, c, k, g, l, base, a0, a1, a2, w0, w1, w2, d, e, e2, v, h, u, got_, 0n, m, {==}, cnt, dry, n1, none_goes(gone, stuck, e, e2, n1, n2, goes), h0)
    case Li.P1{+p}:
      %awake_is(c, nap2, now, rests) : Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, again(gone, v), _, h, u, got_)
      visit(gone, stuck, go, first, k, g, l, base, a0, a1, a2, w0, w1, w2, d, e, e2, v, h, u, got_, 1n, m, cnt, can, jam, sh, h1, some_goes1(gone, stuck, p, p, p, e, e2, goes), h0)
    case Li.P2{+p, +q}:
      %awake_is(c, nap2, now, rests) : Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, again(gone, v), _, h, u, got_)
      visit(gone, stuck, go, first, k, g, l, base, a0, a1, a2, w0, w1, w2, d, e, e2, v, h, u, got_, 2n, m, cnt, can, jam, sh, h1, some_goes2(gone, stuck, p, q, q, e, e2, goes), h0)
    case Li.P3{+p, +q, +r}:
      %awake_is(c, nap2, now, rests) : Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, w0, w1, w2, d, m, e2, again(gone, v), _, h, u, got_)
      visit(gone, stuck, go, first, k, g, l, base, a0, a1, a2, w0, w1, w2, d, e, e2, v, h, u, got_, 3n, m, cnt, can, jam, sh, h1, some_goes3(gone, stuck, p, q, r, e, e2, goes), h0)

def dry_after(c: Bool, x: Li.Pos, +gone: Bool, +stuck: Bool, +nap2: Nat, +m: Nat, +l: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +rests: Fr.Rests(x, gone, stuck, nap2), +dry: Fs.Dry(1n, Li.count(x), l)) -> Fs.Dry(M.ones(c), m, l):
  match c x:
    case False{} x:
      Unit{}
    case True{} Li.P0{}:
      dry_any(m, l, dry)
    case True{} Li.P1{p}:
      Empty.absurd(Fs.Dry(1n, m, l), Sa.awake_one(nap2, rests, now))
    case True{} Li.P2{p, q}:
      Empty.absurd(Fs.Dry(1n, m, l), Sa.awake_one(nap2, rests, now))
    case True{} Li.P3{p, q, r}:
      Empty.absurd(Fs.Dry(1n, m, l), Sa.awake_one(nap2, rests, now))

# ---- The belt in ----

def work7(gone: Bool, c: Bool, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +x: Li.Pos, +low: U32, +nap: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +first: Bool, +fs2: B.Sides, +b2: Li.Pos, +low2: U32, +nap2: Nat) -> {G.requeue(c, Ro.belt(1n, b2, low2, nap2), 7n, Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), F.work(F.Mill{Nat.add(M.ones(first), a0), p0, t0}, F.Mill{Nat.add(M.ones(Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, fs2, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold))) == Fs.whole(Fs.St{F.Mill{Nat.add(got(gone, first), a0), p0, t0}, F.Mill{Nat.add(got(gone, Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, side(gone, fs2, B.Sides{e3, n3, w3, s3}), lf, bc, F.Band{b2, low2, nap2}, F.Band{b8, l8, z8}, nb, sold}, Sa.put(c, 7n, done), Sa.left(c, rest)) : G.Work}:
  match gone c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def ord7(c: Bool, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.After7(c, f, done, rest, u0, u1, u2, u4, u5, u7, u8, n5, n7, n8)) -> Or.Ord(f, Sa.put(c, 7n, done), Sa.left(c, rest), u0, u1, u2, u4, u5, 0n, u8, n5, n7, n8):
  match c:
    case True{}:
      h
    case False{}:
      h

def end7(+c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +x: Li.Pos, +low: U32, +nap: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u8: Nat, +first: Bool, +fs2: B.Sides, +gone: Bool, +stuck: Bool, +e2: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat, +now: {Nat.is_eq(nap2, 60n) == c : Bool}, +ordn: Or.Ord(f, Sa.put(c, 7n, done), Sa.left(c, rest), u0, u1, u2, u4, u5, 0n, u8, Fs.nap_of(bc), nap2, Fs.nap_of(F.Band{b8, l8, z8})),
  +k0: Fs.Mok(t, u0, h0, o0, F.Mill{Nat.add(got(gone, first), a0), p0, t0}, r0), +k1: Fs.Mok(t, u1, h1, o1, F.Mill{Nat.add(got(gone, Bool.not(first)), a1), p1, t1}, r1), +k2: Fs.Mok(t, u2, h2, o2, F.Mill{a2, p2, t2}, r2), +ss: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, F.Band{b8, l8, z8}), +dk: Fs.Dock5(bc, s2, qc, Fs.w_of(r2), u2, u5), +lead: Fr.Known(ra, sp, b2, low2, nap2, e2), +timed: Ti.Near(t, again(gone, v), Ti.timer_of(lf)), +dry: Fs.Dry(M.ones(c), Li.count(b2), l), +cold: Bk.Cold(B.warm_of(tk), k, d), +books: Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), d, Li.count(b2), e2, again(gone, v),  M.ones(c), u4, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2))), +su: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), F.Band{b8, l8, z8}, bc, ks)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(7n, G.Moved{Ro.belt(1n, b2, low2, nap2), Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), F.work(F.Mill{Nat.add(M.ones(first), a0), p0, t0}, F.Mill{Nat.add(M.ones(Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, fs2, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold))})):
  %Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.requeue(_, Ro.belt(1n, b2, low2, nap2), 7n, Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), F.work(F.Mill{Nat.add(M.ones(first), a0), p0, t0}, F.Mill{Nat.add(M.ones(Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, fs2, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold))))
  %Equal.sym(G.Work, G.requeue(c, Ro.belt(1n, b2, low2, nap2), 7n, Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), F.work(F.Mill{Nat.add(M.ones(first), a0), p0, t0}, F.Mill{Nat.add(M.ones(Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, fs2, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold))), Fs.whole(Fs.St{F.Mill{Nat.add(got(gone, first), a0), p0, t0}, F.Mill{Nat.add(got(gone, Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, side(gone, fs2, B.Sides{e3, n3, w3, s3}), lf, bc, F.Band{b2, low2, nap2}, F.Band{b8, l8, z8}, nb, sold}, Sa.put(c, 7n, done), Sa.left(c, rest)), work7(gone, c, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, done, rest, sold, first, fs2, b2, low2, nap2)) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, _)
  (Fs.St{F.Mill{Nat.add(got(gone, first), a0), p0, t0}, F.Mill{Nat.add(got(gone, Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, side(gone, fs2, B.Sides{e3, n3, w3, s3}), lf, bc, F.Band{b2, low2, nap2}, F.Band{b8, l8, z8}, nb, sold}, (Fs.Gh{r0, r1, r2, d, e2, again(gone, v), qs, qc, u0, u1, u2, u4, u5, 0n, u8}, (Sa.left(c, rest), (Sa.put(c, 7n, done), ({==}, (ordn, (k0, (k1, (k2, (ss, (dk, ((lead, (timed, ((%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Fs.Dry(M.ones(_), Li.count(b2), l); dry), (cold,
    (%Equal.sym(Bool, Nat.is_eq(nap2, 60n), c, now) : Bk.Books(k, g, l, base, Nat.add(got(gone, first), a0), Nat.add(got(gone, Bool.not(first)), a1), a2, Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), d, Li.count(b2), e2, again(gone, v),  M.ones(_), u4, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2))); books))))), su))))))))))))

def fin7(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +x: Li.Pos, +low: U32, +nap: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u8: Nat, +first: Bool, +fs2: B.Sides, +go: Bool, +sh: Sc.Shared(go, first, a0, a1), +r: G.Moved, +was7: {Nat.is_eq(nap, 60n) == False{} : Bool}, +ord: Or.Ord(1n+f, done, Con{7n, rest}, u0, u1, u2, u4, u5, 1n, u8, Fs.nap_of(bc), nap, Fs.nap_of(F.Band{b8, l8, z8})),
  +k0: Fs.Mok(t, u0, h0, o0, F.Mill{a0, p0, t0}, r0), +k1: Fs.Mok(t, u1, h1, o1, F.Mill{a1, p1, t1}, r1), +k2: Fs.Mok(t, u2, h2, o2, F.Mill{a2, p2, t2}, r2), +ss: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, F.Band{b8, l8, z8}), +dk: Fs.Dock5(bc, s2, qc, Fs.w_of(r2), u2, u5), +timed: Ti.Near(t, v, Ti.timer_of(lf)), +dry: Fs.Dry(1n, Li.count(x), l), +cold: Bk.Cold(B.warm_of(tk), k, d), +books: Bk.Books(k, g, l, base, a0, a1, a2, Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), d, Li.count(x), e, v, 1n, u4, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2))), +su: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), F.Band{b8, l8, z8}, bc, ks),
  rolled: Fr.Rolled(F.parts(t, sp, s2, c0, c1, c2), tk, B.Lane{7n, Some{3n}, Game.South{}}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), F.work(F.Mill{Nat.add(M.ones(first), a0), p0, t0}, F.Mill{Nat.add(M.ones(Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, fs2, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), go, ra, sp, 1n, x, e, r)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(7n, r)):
  (+b2, x1) = rolled
  (+low2, x2) = x1
  (+nap2, x3) = x2
  (+gone, x4) = x3
  (+stuck, x5) = x4
  (+e2, x6) = x5
  (its, (+can, (+jam, (+cnt, (+rg, lead))))) = x6
  %Equal.sym(G.Moved, r, G.Moved{Ro.belt(1n, b2, low2, nap2), Co.after(gone, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), F.work(F.Mill{Nat.add(M.ones(first), a0), p0, t0}, F.Mill{Nat.add(M.ones(Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, fs2, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold))}, its) : Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(7n, _))
  end7(Nat.is_eq(nap2, 60n), t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, done, rest, sold, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u8, first, fs2, gone, stuck, e2, b2, low2, nap2, {==}, ord7(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u4, u5, 0n, u8, Fs.nap_of(bc), nap2, Fs.nap_of(F.Band{b8, l8, z8}), Or.ord_belt7(Nat.is_eq(nap2, 60n), f, done, rest, u0, u1, u2, u4, u5, 0n, u8, Fs.nap_of(bc), nap, Fs.nap_of(F.Band{b8, l8, z8}), nap2, was7, {==}, ord)),
    mok_got(r0, Nat.add(got(gone, first), a0), t, u0, h0, o0, a0, p0, t0, T.first(Fit(gone, first, a0), Fit(gone, Bool.not(first), a1), fits(gone, go, first, a0, a1, mok_ten(r0, t, u0, h0, o0, a0, p0, t0, k0), mok_ten(r1, t, u1, h1, o1, a1, p1, t1, k1), can, sh)), k0), mok_got(r1, Nat.add(got(gone, Bool.not(first)), a1), t, u1, h1, o1, a1, p1, t1, T.second(Fit(gone, first, a0), Fit(gone, Bool.not(first), a1), fits(gone, go, first, a0, a1, mok_ten(r0, t, u0, h0, o0, a0, p0, t0, k0), mok_ten(r1, t, u1, h1, o1, a1, p1, t1, k1), can, sh)), k1), k2, ss, dk, lead, timed_again(gone, t, v, Ti.timer_of(lf), timed), dry_after(Nat.is_eq(nap2, 60n), x, gone, stuck, nap2, Li.count(b2), l, {==}, T.first(Fr.Rests(x, gone, stuck, nap2), Fr.Goes(gone, stuck, x, e, e2), rg), dry), cold,
    after(x, gone, stuck, go, first, Nat.is_eq(nap2, 60n), nap2, {==}, k, g, l, base, a0, a1, a2, Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), d, e, e2, v, u4, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), Li.count(b2), cnt, can, jam, sh, On.most4(1n+f, done, Con{7n, rest}, u0, u1, u2, u4, u5, 1n, u8, Fs.nap_of(bc), nap, Fs.nap_of(F.Band{b8, l8, z8}), ord), dry, T.first(Fr.Rests(x, gone, stuck, nap2), Fr.Goes(gone, stuck, x, e, e2), rg), T.second(Fr.Rests(x, gone, stuck, nap2), Fr.Goes(gone, stuck, x, e, e2), rg), books), su)

def go7(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +x: Li.Pos, +low: U32, +nap: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u8: Nat, +u: Nat, +road: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +clear: Ro.Clear(ra), own: M.Both({Nat.is_eq(nap, 60n) == False{} : Bool}, {u == 1n : Nat}), +ord: Or.Ord(1n+f, done, Con{7n, rest}, u0, u1, u2, u4, u5, u, u8, Fs.nap_of(bc), nap, Fs.nap_of(F.Band{b8, l8, z8})),
  +k0: Fs.Mok(t, u0, h0, o0, F.Mill{a0, p0, t0}, r0), +k1: Fs.Mok(t, u1, h1, o1, F.Mill{a1, p1, t1}, r1), +k2: Fs.Mok(t, u2, h2, o2, F.Mill{a2, p2, t2}, r2), +ss: Fs.Sand(rb, z, ks, Fs.w_of(r0), Fs.w_of(r1), qs, u0, u1, u8, F.Band{b8, l8, z8}), +dk: Fs.Dock5(bc, s2, qc, Fs.w_of(r2), u2, u5), sc: Fs.Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, a0, a1, a2, Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2)), d, e, v, u4, u, F.Band{x, low, nap}, lf), +su: Fs.Sum(was, sold, Bk.sum3(Fs.made_of(r0), Fs.made_of(r1), Fs.made_of(r2)), F.Band{b8, l8, z8}, bc, ks),
  handed: Sc.Handed(t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, tk, done, rest, sold, Li.offer(1n, F.parts(t, sp, s2, c0, c1, c2), tk, B.Lane{7n, Some{3n}, Game.South{}}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold)))) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(7n, G.update(Some{G.Track{sp, False{}, Game.South{}, Some{3n}, False{}}}, Ro.belt(1n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 7n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold)))):
  (+no, +one) = own
  (+lead, (+timed, (dry, (+cold, books)))) = sc
  (+go, y1) = handed
  (+first, y2) = y1
  (+fs2, y3) = y2
  (ask, +sh) = y3
  fin7(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, done, rest, sold, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u8, first, fs2, go, sh, G.update(Some{G.Track{sp, False{}, Game.South{}, Some{3n}, False{}}}, Ro.belt(1n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 7n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold)), no, (%one : Or.Ord(1n+f, done, Con{7n, rest}, u0, u1, u2, u4, u5, _, u8, Fs.nap_of(bc), nap, Fs.nap_of(F.Band{b8, l8, z8})); ord), k0, k1, k2, ss, dk, timed,
    (%no : Fs.Dry(Nat.add(1n, M.ones(_)), Li.count(x), l); (%one : Fs.Dry(Nat.add(_, M.ones(Nat.is_eq(nap, 60n))), Li.count(x), l); dry)), cold,
    (%no : Bk.Books(k, g, l, base, a0, a1, a2, Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), d, Li.count(x), e, v,  Nat.add(1n, M.ones(_)), u4, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2))); (%one : Bk.Books(k, g, l, base, a0, a1, a2, Fs.w_of(r0), Fs.w_of(r1), Fs.w_of(r2), d, Li.count(x), e, v,  Nat.add(_, M.ones(Nat.is_eq(nap, 60n))), u4, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(Fs.y_of(r0), h0), Nat.add(Fs.y_of(r1), h1), Nat.add(Fs.y_of(r2), h2))); books)), su,
    Fr.front_turn(x, F.parts(t, sp, s2, c0, c1, c2), tk, B.Lane{7n, Some{3n}, Game.South{}}, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), F.work(F.Mill{Nat.add(M.ones(first), a0), p0, t0}, F.Mill{Nat.add(M.ones(Bool.not(first)), a1), p1, t1}, F.Mill{a2, p2, t2}, ks, fs2, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold), go, ra, sp, 1n, low, nap, e, road, ok, clear, lead, ask))

def turn7(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: F.Lift, +bc: F.Band, +x: Li.Pos, +low: U32, +nap: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +r0: Fs.Run, +r1: Fs.Run, +r2: Fs.Run, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u8: Nat, +u: Nat, +road: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +clear: Ro.Clear(ra), good: Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, 1n+f, Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, sold}, Fs.Gh{r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u, u8}, Con{7n, rest}, done)) -> Fs.Fine(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, G.settle(7n, G.update(Some{G.Track{sp, False{}, Game.South{}, Some{3n}, False{}}}, Ro.belt(1n, x, low, nap), F.parts(t, sp, s2, c0, c1, c2), tk, 7n, F.work(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, B.Sides{e3, n3, w3, s3}, lf, bc, F.Band{x, low, nap}, F.Band{b8, l8, z8}, nb, done, rest, sold)))):
  (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
  go7(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, done, rest, sold, r0, r1, r2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u8, u, road, ok, clear, On.own7(1n+f, done, rest, u0, u1, u2, u4, u5, u, u8, Fs.nap_of(bc), nap, Fs.nap_of(F.Band{b8, l8, z8}), ord), ord, k0, k1, k2, ss, dk, sc, su, Sc.scrap_goes(t, sp, s2, c0, c1, c2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, x, low, nap, b8, l8, z8, nb, tk, done, rest, sold))
