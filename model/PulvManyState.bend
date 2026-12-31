import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyFour.bend as F
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# All that is known of the 4x2 of PulvManyFour within a tick. Written by
# explore/pulver/many/proof/pre.py from ManyState.src.
#
# Constant in a tick (Con): the timing, the speeds, the orders of the neighbours, tk the clock;
#   ra, rb: the lists of belt states, titanium and plain; k: a tick of work in the unit of PulvManySums;
#   g: what the supply owes, l: scrap at the inlet, base: work asked for so far, was: sand sold before this tick,
#   z: ticks to the next offer of a kept sand, h0 to h3: ticks of work of each
#   pulverizer before this tick, o0 to o3: its progress then.

type St is Data:
  St{m0: F.Mill, m1: F.Mill, m2: F.Mill, m3: F.Mill, ks: Pa.Kept, kn: Pa.Kept, fs: B.Sides, fg: B.Sides, fi: B.Sides, bi: F.Band, bs: F.Band, bn: F.Band, nb: Nat, sold: Nat}

# Of a pulverizer: w ticks in which its craft surely doesn't end, left: ticks to its end at most under Nominal timing,
# y: 1 if it did a tick of work in this tick, made: crafts so far.
type Run is Data:
  Run{w: Nat, left: Nat, y: Nat, made: Nat}

# d: how far the work is behind. e, qs, qn: visits until the entry of the belt in, of the
# south and of the north belt has room, at most. u: turns left in this tick.
type Gh is Data:
  Gh{r0: Run, r1: Run, r2: Run, r3: Run, d: Nat, e: Nat, qs: Nat, qn: Nat, u0: Nat, u1: Nat, u2: Nat, u3: Nat, u8: Nat, u9: Nat, u10: Nat}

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

def sum4(a: Nat, b: Nat, c: Nat, d: Nat) -> Nat:
  Nat.add(a, Nat.add(b, Nat.add(c, d)))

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
        M.Both(T.Le(a, 10n), M.Both(T.Le(w, 39n), T.Le(39n, Nat.add(Nat.mul(40n, a), w)))))))

def Ride(+rs: +List<Ta.Page>, b: F.Band, +e: Nat) -> Data:
  match b:
    case F.Band{+x, +low, +nap}:
      Ro.Riding(rs, x, low, nap, e)

def Sand(+rb: +List<Ta.Page>, +z: Nat, +ks: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +f: Nat, +h: Nat, +u: Nat, +b: F.Band) -> Data:
  M.Both(Pa.Duo(ks, w, x, q, f, h, flag(u, b), z), Ride(rb, b, q))

def Scrap(+tk: B.Tick, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a: Nat, +w: Nat, +u: Nat, +got: Nat, +d: Nat, +e: Nat, +u8: Nat, +bi: F.Band) -> Data:
  M.Both(Ride(ra, bi, e), M.Both(Bo.Limits(k, g, l, count_of(bi), e), M.Both(Bo.Dry(flag(u8, bi), e, l), M.Both(Bo.Cold(B.warm_of(tk), k, d),
    Bo.Books(k, g, l, a, w, d, count_of(bi), e, u, flag(u8, bi), base, got)))))

def pair_keeps(+s: Pa.Kept) -> Nat:
  Nat.add(Pa.mine(s), Pa.mine(Pa.flip(s)))

# The sand made is sold, on its way or kept.
def Sum(+was: Nat, +sold: Nat, +made: Nat, +bs: F.Band, +bn: F.Band, +ks: Pa.Kept, +kn: Pa.Kept) -> Data:
  T.Le(made, Nat.add(Nat.add(sold, was), Nat.add(Nat.add(count_of(bs), count_of(bn)), Nat.add(pair_keeps(ks), pair_keeps(kn)))))

def Good(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, x: St, z0: Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x z0:
    case St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold} Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      M.Both(Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, nap_of(bi), nap_of(bs), nap_of(bn)),
        M.Both(Mok(t, u0, h0, o0, m0, r0), M.Both(Mok(t, u1, h1, o1, m1, r1), M.Both(Mok(t, u2, h2, o2, m2, r2), M.Both(Mok(t, u3, h3, o3, m3, r3),
          M.Both(Sand(rb, z, ks, w_of(r0), w_of(r1), qs, u0, u1, u9, bs), M.Both(Sand(rb, z, kn, w_of(r2), w_of(r3), qn, u2, u3, u10, bn),
            M.Both(Scrap(tk, ra, k, g, l, base, sum4(a_of(m0), a_of(m1), a_of(m2), a_of(m3)), sum4(w_of(r0), w_of(r1), w_of(r2), w_of(r3)), sum4(u0, u1, u2, u3),
                sum4(Nat.add(y_of(r0), h0), Nat.add(y_of(r1), h1), Nat.add(y_of(r2), h2), Nat.add(y_of(r3), h3)), d, e, u8, bi),
              Sum(was, sold, sum4(made_of(r0), made_of(r1), made_of(r2), made_of(r3)), bs, bn, ks, kn)))))))))

def whole(x: St, +done: +List<Nat>, +todo: +List<Nat>) -> G.Work:
  match x:
    case St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold}:
      F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb, done, todo, sold)

# What comes of a turn: a state for which all of this holds again, with one turn less to go.
def Fine(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +f: Nat, +wo: G.Work) -> Type:
  &x:St -> &z0:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {wo == whole(x, done, todo) : G.Work} & Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, x, z0, todo, done)

# ---- Four numbers, one of them first ----
def pull1(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {sum4(a, b, c, d) == Nat.add(b, Nat.add(a, Nat.add(c, d))) : Nat}:
  A.le_antisym(sum4(a, b, c, d), Nat.add(b, Nat.add(a, Nat.add(c, d))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [], [a, b, c, d], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [], [b, a, c, d], Unit{}, {==}))

def pull2(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {sum4(a, b, c, d) == Nat.add(c, Nat.add(a, Nat.add(b, d))) : Nat}:
  A.le_antisym(sum4(a, b, c, d), Nat.add(c, Nat.add(a, Nat.add(b, d))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}}}, [], [a, b, c, d], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}}, [], [c, a, b, d], Unit{}, {==}))

def pull3(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {sum4(a, b, c, d) == Nat.add(d, Nat.add(a, Nat.add(b, c))) : Nat}:
  A.le_antisym(sum4(a, b, c, d), Nat.add(d, Nat.add(a, Nat.add(b, c))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [a, b, c, d], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}}}, [], [d, a, b, c], Unit{}, {==}))

def pull0(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {sum4(a, b, c, d) == Nat.add(a, Nat.add(b, Nat.add(c, d))) : Nat}:
  {==}
