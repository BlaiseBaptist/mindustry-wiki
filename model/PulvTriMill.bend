import Base
import ./Arith.bend as A
import ./Blocks.bend as B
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
import ./PulvTriOrder.bend as On
import ./PulvTriOut.bend as Ex
import ./PulvTriState.bend as Fs
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# Small laws for the turns of the pulverizers in the 7x1 of PulvTri. Written by
# explore/pulver/proof/pre.py from triMill.src, mostly PulvManyMill of claude/bend2-pulver2.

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

def ord_if5(gone: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +bc: F.Band, +n7: Nat, +n8: Nat, +spare: Or.Spare(todo, u0, u1, u2, f), h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), n7, n8)) ->
    Or.Ord(f, done, todo_if(gone, bc, 5n, todo), u0, u1, u2, u4, turns_if(gone, u5, bc), u7, u8, Fs.nap_of(band_if(gone, bc)), n7, n8):
  match gone:
    case True{}:
      %nap_more(bc) : Or.Ord(f, done, M.wake(Ex.naps(bc), 5n, todo), u0, u1, u2, u4, Nat.add(u5, O.slept(Fs.nap_of(bc))), u7, u8, _, n7, n8)
      %naps_is(bc) : Or.Ord(f, done, M.wake(_, 5n, todo), u0, u1, u2, u4, Nat.add(u5, O.slept(Fs.nap_of(bc))), u7, u8, 0n, n7, n8)
      Or.ord_wake5(f, done, todo, u0, u1, u2, u4, u5, u7, u8, Fs.nap_of(bc), n7, n8, spare, h)
    case False{}:
      h

def ord_if8(gone: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +bc: F.Band, +n7: Nat, +n8: Nat, +spare: Or.Spare(todo, u0, u1, u2, f), h: Or.Ord(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n7, n8, Fs.nap_of(bc))) ->
    Or.Ord(f, done, todo_if(gone, bc, 8n, todo), u0, u1, u2, u4, u5, u7, turns_if(gone, u8, bc), n7, n8, Fs.nap_of(band_if(gone, bc))):
  match gone:
    case True{}:
      %nap_more(bc) : Or.Ord(f, done, M.wake(Ex.naps(bc), 8n, todo), u0, u1, u2, u4, u5, u7, Nat.add(u8, O.slept(Fs.nap_of(bc))), n7, n8, _)
      %naps_is(bc) : Or.Ord(f, done, M.wake(_, 8n, todo), u0, u1, u2, u4, u5, u7, Nat.add(u8, O.slept(Fs.nap_of(bc))), n7, n8, 0n)
      Or.ord_wake8(f, done, todo, u0, u1, u2, u4, u5, u7, u8, n7, n8, Fs.nap_of(bc), spare, h)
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

# ---- What is known of a pulverizer ----

def pred_le(w: Nat) -> T.Le(A.pred(w), w):
  match w:
    case 0n:
      {==}
    case 1n+c:
      A.le_succ(c)

def did_lim(y: Nat, mk: Nat, +warm: Bool, +a: Nat, +w: Nat, +a2: Nat, +w2: Nat, +a10: T.Le(a, 10n), +w39: T.Le(w, 39n), did: Co.Did(y, mk, warm, a, w, a2, w2)) -> M.Both(T.Le(a2, 10n), T.Le(w2, 39n)):
  match y mk:
    case 0n +mk:
      (+ea, (+ew, rested)) = did
      ((%Equal.sym(Nat, a2, a, ea) : T.Le(_, 10n); a10), (%Equal.sym(Nat, w2, w, ew) : T.Le(_, 39n); w39))
    case 1n 0n:
      (on, (step, (some, (+le, ends)))) = did
      (A.le_trans(a2, a, 10n, le, a10), (%Equal.sym(Nat, w2, A.pred(w), ends) : T.Le(_, 39n); A.le_trans(A.pred(w), w, 39n, pred_le(w), w39)))
    case 1n 1n+c:
      (on, (step, (some, (+le, ends)))) = did
      (A.le_trans(a2, a, 10n, le, a10), (%Equal.sym(Nat, w2, 39n, ends) : T.Le(_, 39n); {==}))
    case 2n+c +mk:
      Empty.absurd(M.Both(T.Le(a2, 10n), T.Le(w2, 39n)), M.clash(did))

def mok_lim(x: F.Mill, r: Fs.Run, +t: M.Timing, +u: Nat, +h: Nat, +o: U32, m: Fs.Mok(t, u, h, o, x, r)) -> Bk.Lim(Fs.a_of(x), Fs.w_of(r)):
  match x r:
    case F.Mill{a, p, turn} Fs.Run{w, left, y, made}:
      (wound, (tal, (yet, lim))) = m
      lim

def flag_most(+u: Nat, b: F.Band, +h: T.Le(u, O.awake(Fs.nap_of(b)))) -> T.Le(Fs.flag(u, b), 1n):
  match b:
    case F.Band{x, low, +nap}:
      %Or.both_one(Nat.is_eq(nap, 60n)) : T.Le(Nat.add(u, O.slept(nap)), _)
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [u, O.slept(nap), O.awake(nap)], (h, Unit{}), {==})

def three(+u0: Nat, +u1: Nat, +u2: Nat, +x: T.Le(u0, 1n), +y: T.Le(u1, 1n), +z: T.Le(u2, 1n)) -> T.Le(Bk.sum3(u0, u1, u2), 3n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{3n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [u0, u1, u2], (x, (y, (z, Unit{}))), {==})
