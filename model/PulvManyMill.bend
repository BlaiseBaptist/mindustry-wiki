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
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManyState.bend as Fs
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# The turn of each of the four pulverizers in the 4x2 of PulvManyFour.
# Written by explore/pulver/many/proof/pre.py from ManyMill.src.

def known(+rs: +List<Ta.Page>, +x: Li.Pos, +low: U32, +nap: Nat, +e: Nat, r: Ro.Riding(rs, x, low, nap, e)) -> Ta.K(rs, x, low, e):
  (n, (n2, k)) = r
  k

# ---- The belt out when a sand may get on ----

def band_if(gone: Bool, +b: F.Band) -> F.Band:
  match gone:
    case True{}:
      Ex.more(b)
    case False{}:
      b

def turns_if(gone: Bool, +u: Nat, +b: F.Band) -> Nat:
  match gone:
    case True{}:
      Nat.add(u, O.slept(Fs.nap_of(b)))
    case False{}:
      u

def todo_if(gone: Bool, +b: F.Band, +i: Nat, +todo: +List<Nat>) -> +List<Nat>:
  match gone:
    case True{}:
      M.wake(Ex.naps(b), i, todo)
    case False{}:
      todo

def flag_more(b: F.Band, +u: Nat) -> {Fs.flag(Nat.add(u, O.slept(Fs.nap_of(b))), Ex.more(b)) == Fs.flag(u, b) : Nat}:
  match b:
    case F.Band{+x, +low, +nap}:
      A.add_zero(Nat.add(u, O.slept(nap)))

def flag_if(gone: Bool, +b: F.Band, +u: Nat) -> {Fs.flag(turns_if(gone, u, b), band_if(gone, b)) == Fs.flag(u, b) : Nat}:
  match gone:
    case True{}:
      flag_more(b, u)
    case False{}:
      {==}

def no_and(a: Bool, +h: {a == False{} : Bool}) -> {(a && True{}) == False{} : Bool}:
  match a:
    case True{}:
      h
    case False{}:
      {==}

def shut_now(b: F.Band, +rb: +List<Ta.Page>, +s2: U32, +q: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +no: {Ex.full(b) == False{} : Bool}, r: Fs.Ride(rb, b, q)) -> T.Le(1n, q):
  match b:
    case F.Band{+x, +low, +nap}:
      (fine, up) = road
      Ta.k_shut(rb, s2, 35n, True{}, fine, x, low, q, known(rb, x, low, nap, q, r), no_and(Li.takes(x, low), no))

def gate_now(go: Bool, +b: F.Band, +rb: +List<Ta.Page>, +s2: U32, +q: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +its: {Ex.full(b) == go : Bool}, r: Fs.Ride(rb, b, q)) -> Co.Gate(go, q, Nat.add(q, 12n)):
  match go:
    case True{}:
      A.le_refl(Nat.add(q, 12n))
    case False{}:
      shut_now(b, rb, s2, q, road, its, r)

def ride_more(b: F.Band, +rb: +List<Ta.Page>, +s2: U32, +q: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +yes: M.Yes(Ex.full(b)), r: Fs.Ride(rb, b, q)) -> Fs.Ride(rb, Ex.more(b), Nat.add(q, 12n)):
  match b:
    case F.Band{+x, +low, +nap}:
      (+fine, +up) = road
      (Ro.no_nap(Li.push(x)), (Unit{}, Mb.k_rise(rb, s2, 35n, 12n, fine, up, x, low, q, known(rb, x, low, nap, q, r), yes)))

def ride_if(gone: Bool, +b: F.Band, +rb: +List<Ta.Page>, +s2: U32, +q: Nat, +road: Mb.Road(rb, s2, 35n, 12n), +can: Co.may(gone, Ex.full(b)), r: Fs.Ride(rb, b, q)) -> Fs.Ride(rb, band_if(gone, b), Co.shut_for(gone, q, Nat.add(q, 12n))):
  match gone:
    case True{}:
      ride_more(b, rb, s2, q, road, can, r)
    case False{}:
      r

def push_count(x: Li.Pos, +low: U32, +h: M.Yes(Li.takes(x, low))) -> {Li.count(Li.push(x)) == 1n+Li.count(x) : Nat}:
  match x:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      Empty.absurd({3n == 4n : Nat}, M.clash(h))

def more_count(b: F.Band, +yes: M.Yes(Ex.full(b))) -> {Fs.count_of(Ex.more(b)) == 1n+Fs.count_of(b) : Nat}:
  match b:
    case F.Band{+x, +low, +nap}:
      push_count(x, low, yes)

def count_if(gone: Bool, +b: F.Band, +can: Co.may(gone, Ex.full(b))) -> {Fs.count_of(band_if(gone, b)) == Nat.add(M.ones(gone), Fs.count_of(b)) : Nat}:
  match gone:
    case True{}:
      more_count(b, can)
    case False{}:
      {==}

# ---- The order ----

def nap_more(b: F.Band) -> {0n == Fs.nap_of(Ex.more(b)) : Nat}:
  match b:
    case F.Band{x, low, nap}:
      {==}

def naps_is(b: F.Band) -> {Nat.is_eq(Fs.nap_of(b), 60n) == Ex.naps(b) : Bool}:
  match b:
    case F.Band{x, low, nap}:
      {==}

def ord_if9(gone: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +bs: F.Band, +bn: F.Band, +spare: Or.Spare(todo, u0, u1, u2, u3, f), h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, Fs.nap_of(bs), Fs.nap_of(bn))) ->
    Or.Ord(f, done, todo_if(gone, bs, 9n, todo), u0, u1, u2, u3, u8, turns_if(gone, u9, bs), u10, n8, Fs.nap_of(band_if(gone, bs)), Fs.nap_of(bn)):
  match gone:
    case True{}:
      %nap_more(bs) : Or.Ord(f, done, M.wake(Ex.naps(bs), 9n, todo), u0, u1, u2, u3, u8, Nat.add(u9, O.slept(Fs.nap_of(bs))), u10, n8, _, Fs.nap_of(bn))
      %naps_is(bs) : Or.Ord(f, done, M.wake(_, 9n, todo), u0, u1, u2, u3, u8, Nat.add(u9, O.slept(Fs.nap_of(bs))), u10, n8, 0n, Fs.nap_of(bn))
      Or.ord_wake9(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, Fs.nap_of(bs), Fs.nap_of(bn), spare, h)
    case False{}:
      h

def ord_if10(gone: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +bs: F.Band, +bn: F.Band, +spare: Or.Spare(todo, u0, u1, u2, u3, f), h: Or.Ord(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, Fs.nap_of(bs), Fs.nap_of(bn))) ->
    Or.Ord(f, done, todo_if(gone, bn, 10n, todo), u0, u1, u2, u3, u8, u9, turns_if(gone, u10, bn), n8, Fs.nap_of(bs), Fs.nap_of(band_if(gone, bn))):
  match gone:
    case True{}:
      %nap_more(bn) : Or.Ord(f, done, M.wake(Ex.naps(bn), 10n, todo), u0, u1, u2, u3, u8, u9, Nat.add(u10, O.slept(Fs.nap_of(bn))), n8, Fs.nap_of(bs), _)
      %naps_is(bn) : Or.Ord(f, done, M.wake(_, 10n, todo), u0, u1, u2, u3, u8, u9, Nat.add(u10, O.slept(Fs.nap_of(bn))), n8, Fs.nap_of(bs), 0n)
      Or.ord_wake10(f, done, todo, u0, u1, u2, u3, u8, u9, u10, n8, Fs.nap_of(bs), Fs.nap_of(bn), spare, h)
    case False{}:
      h

# ---- The blocks ----

def flip2(s: Pa.Kept) -> {Pa.mine(Pa.flip(Pa.flip(s))) == Pa.mine(s) : Nat}:
  match s:
    case Pa.Free{m}:
      {==}
    case Pa.Mine{r, soon}:
      {==}
    case Pa.Yours{r, soon}:
      {==}

def mill_same(x: F.Mill, +s: Pa.Kept, +s2: Pa.Kept, +e: {Pa.mine(s2) == Pa.mine(s) : Nat}) -> {F.mill(s2, x) == F.mill(s, x) : G.Cell}:
  match x:
    case F.Mill{+a, +p, +turn}:
      %e : {F.mill(s2, F.Mill{a, p, turn}) == G.Craft{Rs.pulverizer(), [_, a], p, turn} : G.Cell}
      {==}
