import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriDock.bend as Do
import ./PulvTriFront.bend as Fr
import ./PulvTriTime.bend as Ti
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# All that is known of the 7x1 of PulvTri within a tick. Written by
# explore/pulver/proof/pre.py from triState.src, after PulvManyState of claude/bend2-pulver2.
#
# Constant in a tick (Con): the timing, the speeds, the orders of the neighbours, tk the clock;
#   ra, rb: the lists of belt states, titanium and plain; k: a tick of work in the unit of PulvPool;
#   g: what the supply owes, l: scrap at the inlet, base: work asked for so far, was: sand sold before this tick,
#   z: ticks to the next offer of a kept sand, h0 to h2: ticks of work of each
#   pulverizer before this tick, o0 to o2: its progress then.

type St is Data:
  St{m0: F.Mill, m1: F.Mill, m2: F.Mill, ks: Pa.Kept, fs: B.Sides, lf: F.Lift, bc: F.Band, bi: F.Band, bs: F.Band, nb: Nat, sold: Nat}

# Of a pulverizer: w ticks in which its craft surely doesn't end, left: ticks to its end at most under Nominal timing,
# y: 1 if it did a tick of work in this tick, made: crafts so far.
type Run is Data:
  Run{w: Nat, left: Nat, y: Nat, made: Nat}

# d: how far the work is behind. e: visits until the first scrap on the belt is offered, at most. v: turns until
# the unloader is due. qs: visits until the entry of belt 8 has room. qc: until the
# sand on conveyor 5 leaves. u: turns left in this tick.
type Gh is Data:
  Gh{r0: Run, r1: Run, r2: Run, d: Nat, e: Nat, v: Nat, qs: Nat, qc: Nat, u0: Nat, u1: Nat, u2: Nat, u4: Nat, u5: Nat, u7: Nat, u8: Nat}

def a_of(x: F.Mill) -> Nat:
  match x:
    case F.Mill{a, p, turn}:
      a

def w_of(r: Run) -> Nat:
  match r:
    case Run{w, left, y, made}:
      w

def y_of(r: Run) -> Nat:
  match r:
    case Run{w, left, y, made}:
      y

def made_of(r: Run) -> Nat:
  match r:
    case Run{w, left, y, made}:
      made

def nap_of(b: F.Band) -> Nat:
  match b:
    case F.Band{x, low, nap}:
      nap

def count_of(b: F.Band) -> Nat:
  match b:
    case F.Band{x, low, nap}:
      Li.count(x)

# 1 if the belt has its turn, or sleeps through this tick.
def flag(+u: Nat, +b: F.Band) -> Nat:
  Nat.add(u, O.slept(nap_of(b)))

def Yet(u: Nat, +t: M.Timing, +y: Nat, +o: U32, +p: U32) -> Data:
  match u:
    case 0n:
      Co.Pace(t, y, o, p)
    case 1n+c:
      M.Both({y == 0n : Nat}, {p == o : U32})

def Mok(+t: M.Timing, +u: Nat, +h: Nat, +o: U32, x: F.Mill, r: Run) -> Data:
  match x r:
    case F.Mill{+a, +p, turn} Run{+w, +left, +y, +made}:
      M.Both(C.Wound(t, left, w, p), M.Both(Co.Tally(t, Nat.add(y, h), left, made), M.Both(Yet(u, t, y, o, p),
        M.Both(T.Le(a, 10n), T.Le(w, 39n)))))

def Ride(+rs: +List<Ta.Page>, b: F.Band, +e: Nat) -> Data:
  match b:
    case F.Band{+x, +low, +nap}:
      Ro.Riding(rs, x, low, nap, e)

# Belt 8 and the first two, which share it.
def Sand(+rb: +List<Ta.Page>, +z: Nat, +ks: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +f: Nat, +h: Nat, +u: Nat, +b: F.Band) -> Data:
  M.Both(Pa.Duo(ks, w, x, q, f, h, flag(u, b), z), Ride(rb, b, q))

# Conveyor 5 and the third.
def Dock5(b: F.Band, +s2: U32, +qc: Nat, +w: Nat, +f: Nat, +u: Nat) -> Data:
  match b:
    case F.Band{+x, +low, +nap}:
      M.Both(Do.Dock(x, s2, low, nap, qc, w, f, Nat.add(u, O.slept(nap))), Ro.Napped(x, nap))

def Lead7(b: F.Band, +ra: +List<Ta.Page>, +sp: U32, +e: Nat) -> Data:
  match b:
    case F.Band{+x, +low, +nap}:
      Fr.Known(ra, sp, x, low, nap, e)

# While it has its turn and is empty, the inlet is empty too.
def Dry(f: Nat, n: Nat, +l: Nat) -> Data:
  match f n:
    case 1n+c 0n:
      {l == 0n : Nat}
    case f n:
      Unit

def Scrap(+ra: +List<Ta.Page>, +sp: U32, +t: M.Timing, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +u: Nat, +got: Nat, +d: Nat, +e: Nat, +v: Nat, +u4: Nat, +u7: Nat, +bi: F.Band, +lf: F.Lift) -> Data:
  M.Both(Lead7(bi, ra, sp, e), M.Both(Ti.Timed(t, v, Ti.timer_of(lf)), M.Both(Dry(flag(u7, bi), count_of(bi), l), M.Both(Bk.Cold(warm, k, d),
    Bk.Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, count_of(bi), e, v, flag(u7, bi), u4, u, got)))))

def pair_keeps(+s: Pa.Kept) -> Nat:
  Nat.add(Pa.mine(s), Pa.mine(Pa.flip(s)))

# The sand made is sold, on its way or kept.
def Sum(+was: Nat, +sold: Nat, +made: Nat, +bs: F.Band, +bc: F.Band, +ks: Pa.Kept) -> Data:
  T.Le(made, Nat.add(Nat.add(sold, was), Nat.add(Nat.add(count_of(bs), count_of(bc)), pair_keeps(ks))))

def Good(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, x: St, z0: Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x z0:
    case St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold} Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      M.Both(Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, nap_of(bc), nap_of(bi), nap_of(bs)),
        M.Both(Mok(t, u0, h0, o0, m0, r0), M.Both(Mok(t, u1, h1, o1, m1, r1), M.Both(Mok(t, u2, h2, o2, m2, r2),
          M.Both(Sand(rb, z, ks, w_of(r0), w_of(r1), qs, u0, u1, u8, bs), M.Both(Dock5(bc, s2, qc, w_of(r2), u2, u5),
            M.Both(Scrap(ra, sp, t, B.warm_of(tk), k, g, l, base, a_of(m0), a_of(m1), a_of(m2), w_of(r0), w_of(r1), w_of(r2), Bk.sum3(u0, u1, u2),
                Bk.sum3(Nat.add(y_of(r0), h0), Nat.add(y_of(r1), h1), Nat.add(y_of(r2), h2)), d, e, v, u4, u7, bi, lf),
              Sum(was, sold, Bk.sum3(made_of(r0), made_of(r1), made_of(r2)), bs, bc, ks))))))))

def whole(x: St, +done: +List<Nat>, +todo: +List<Nat>) -> G.Work:
  match x:
    case St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold}:
      F.work(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb, done, todo, sold)

# What comes of a turn: a state for which all of this holds again, with one turn less to go.
def Fine(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +f: Nat, +wo: G.Work) -> Type:
  &x:St -> &z0:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {wo == whole(x, done, todo) : G.Work} & Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, x, z0, todo, done)
