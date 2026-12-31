import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyBelt.bend as Mb
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyFeed.bend as Fd
import ./PulvManyFour.bend as F
import ./PulvManyLoop.bend as Lo
import ./PulvManyMill.bend as Mi
import ./PulvManyOrder.bend as On
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySand.bend as Sa
import ./PulvManyState.bend as Fs
import ./PulvManySums.bend as S
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 4x2 of PulvManyFour. Written by explore/pulver/many/proof/tick.py and pre.py.

# ---- The evening: a belt that sleeps counts as rolled ----

def eve(c: Bool, +q: Nat) -> Nat:
  match c:
    case True{}:
      A.pred(q)
    case False{}:
      q

def asleep_low(nap: Nat, +low: U32, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}, dz: Ro.Drowsy(nap, low)) -> {low == M.one() : U32}:
  match nap:
    case 0n:
      Empty.absurd({low == M.one() : U32}, M.clash(now))
    case 1n+n:
      dz

def awake_no(nap: Nat, +zero: {nap == 0n : Nat}, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}) -> Empty:
  match nap:
    case 0n:
      M.clash(now)
    case 1n++n:
      A.succ_zero(n, zero)

def asleep_known(b: Li.Pos, +rs: +List<Ta.Page>, +clear: Ro.Clear(rs), +low: U32, +nap: Nat, +e: Nat, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}, n: M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low))) -> Ta.K(rs, b, low, e):
  match b:
    case Li.P0{}:
      (+ok, +z) = clear
      (n1, n2) = n
      %Equal.sym(U32, low, M.one(), asleep_low(nap, low, now, n2)) : Ta.K(rs, Li.P0{}, _, e)
      Ro.empty_known(rs, ok, z, e)
    case Li.P1{p}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P1{p}, low, e), awake_no(nap, n1, now))
    case Li.P2{p, q}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P2{p, q}, low, e), awake_no(nap, n1, now))
    case Li.P3{p, q, r}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P3{p, q, r}, low, e), awake_no(nap, n1, now))

def eve_ride(c: Bool, +rs: +List<Ta.Page>, +clear: Ro.Clear(rs), +b: Li.Pos, +low: U32, +nap: Nat, +q: Nat, +now: {Nat.is_eq(nap, 60n) == c : Bool}, +r: Ro.Riding(rs, b, low, nap, q)) -> Ro.Riding(rs, b, low, nap, eve(c, q)):
  match c:
    case True{}:
      Sa.ride_with(rs, b, low, nap, A.pred(q), Sa.nap_of_ride(rs, b, low, nap, q, r), asleep_known(b, rs, clear, low, nap, A.pred(q), now, Sa.nap_of_ride(rs, b, low, nap, q, r)))
    case False{}:
      r

def eve_duo(c: Bool, +s: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, 0n, 0n, M.ones(c), z)) -> Pa.Duo(s, w, x, eve(c, q), 0n, 0n, 0n, z):
  match c:
    case True{}:
      Pa.pair_roll(s, w, x, q, 0n, 0n, z, d)
    case False{}:
      d

def slept_flag(+u: Nat, +n: Nat, +zero: {0n == u : Nat}) -> {Nat.add(u, O.slept(n)) == M.ones(Nat.is_eq(n, 60n)) : Nat}:
  %zero : {Nat.add(_, O.slept(n)) == M.ones(Nat.is_eq(n, 60n)) : Nat}
  {==}

def day_sand(+rb: +List<Ta.Page>, +cb: Ro.Clear(rb), +z: Nat, +z4: T.Le(z, 4n), +ks: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +u0: Nat, +u1: Nat, +u9: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e9: {0n == u9 : Nat}, h: Fs.Sand(rb, z, ks, w, x, q, u0, u1, u9, F.Band{b, low, n})) ->
    M.Both(Pa.Duo(Pa.day(ks, eve(Nat.is_eq(n, 60n), q)), w, x, eve(Nat.is_eq(n, 60n), q), 1n, 1n, 1n, Pa.ahead(z)), Ro.Riding(rb, b, low, n, eve(Nat.is_eq(n, 60n), q))):
  (duo, +ride) = h
  (Pa.pair_day(ks, w, x, eve(Nat.is_eq(n, 60n), q), z, z4, eve_duo(Nat.is_eq(n, 60n), ks, w, x, q, z,
    (%Equal.sym(Nat, 0n, u0, e0) : Pa.Duo(ks, w, x, q, _, 0n, M.ones(Nat.is_eq(n, 60n)), z)
      (%Equal.sym(Nat, 0n, u1, e1) : Pa.Duo(ks, w, x, q, u0, _, M.ones(Nat.is_eq(n, 60n)), z)
        (%slept_flag(u9, n, e9) : Pa.Duo(ks, w, x, q, u0, u1, _, z); duo))))), eve_ride(Nat.is_eq(n, 60n), rb, cb, b, low, n, q, {==}, ride))

def eve_books(c: Bool, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +base: Nat, +got: Nat, +g4: T.Le(g, Nat.mul(40n, k)), +dry: Bo.Dry(M.ones(c), e, l), +h: Bo.Books(k, g, l, a, w, d, n, e, 0n, M.ones(c), base, got)) -> Bo.Books(k, g, l, a, w, d, n, eve(c, e), 0n, 0n, base, got):
  match c:
    case True{}:
      Bo.rolled(e, k, g, l, a, w, d, n, 0n, base, got, g4, dry, h)
    case False{}:
      h

def day_books(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +base: Nat, +got: Nat, +b: Nat, +hh: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(4n, k)), +owe: S.Owing(k, x, g, hh, b), h: Bo.Books(k, g, l, a, w, d, n, e, 0n, 0n, base, got)) -> Bo.Books(k, hh, Nat.add(b, l), a, w, Nat.add(d, x), n, e, 4n, 1n, Nat.add(base, x), got):
  (s, dn) = h
  (S.many_day(k, 4n, g, l, a, w, d, n, e, b, hh, x, hx, owe, s), S.done_day(k, base, got, d, x, dn))

def pred_low(e: Nat) -> T.Le(A.pred(e), e):
  match e:
    case 0n:
      {==}
    case 1n+c:
      A.le_succ(c)

def eve_low(c: Bool, +e: Nat, +e15: T.Le(e, 15n)) -> T.Le(eve(c, e), 15n):
  match c:
    case True{}:
      A.le_trans(A.pred(e), e, 15n, pred_low(e), e15)
    case False{}:
      e15

def none_four(+u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e2: {0n == u2 : Nat}, +e3: {0n == u3 : Nat}) -> {Fs.sum4(u0, u1, u2, u3) == 0n : Nat}:
  %e0 : {Fs.sum4(_, u1, u2, u3) == 0n : Nat}
  %e1 : {Fs.sum4(0n, _, u2, u3) == 0n : Nat}
  %e2 : {Fs.sum4(0n, 0n, _, u3) == 0n : Nat}
  %e3 : {Fs.sum4(0n, 0n, 0n, _) == 0n : Nat}
  {==}

# In the first tick there is no power, but nothing was asked for before it.
def Cool(warm: Bool, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      {d == 0n : Nat}

def day_cold(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(4n, k)), h: Cool(warm, d)) -> Bo.Cold(warm, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, h) : T.Le(Nat.add(_, x), Nat.mul(4n, k))
      hx

def day_scrap(+tk: B.Tick, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a: Nat, +w: Nat, +u: Nat, +got: Nat, +d: Nat, +e: Nat, +u8: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +ca: Ro.Clear(ra), +b: Nat, +hh: Nat, +xx: Nat, +hx: T.Le(xx, Nat.mul(4n, k)), +owe: S.Owing(k, xx, g, hh, b), +zu: {u == 0n : Nat}, +z8: {0n == u8 : Nat}, h: Fs.Scrap(tk, ra, k, g, l, base, a, w, u, got, d, e, u8, F.Band{x, low, nap})) ->
    M.Both(Ro.Riding(ra, x, low, nap, eve(Nat.is_eq(nap, 60n), e)), M.Both(T.Le(eve(Nat.is_eq(nap, 60n), e), 15n), Bo.Books(k, hh, Nat.add(b, l), a, w, Nat.add(d, xx), Li.count(x), eve(Nat.is_eq(nap, 60n), e), 4n, 1n, Nat.add(base, xx), got))):
  (+ride, ((+g4, (l5, (n3, e15))), (dry, (cold, books)))) = h
  (eve_ride(Nat.is_eq(nap, 60n), ra, ca, x, low, nap, e, {==}, ride), (eve_low(Nat.is_eq(nap, 60n), e, e15),
    day_books(k, g, l, a, w, d, Li.count(x), eve(Nat.is_eq(nap, 60n), e), base, got, b, hh, xx, hx, owe, eve_books(Nat.is_eq(nap, 60n), k, g, l, a, w, d, Li.count(x), e, base, got, g4, (%slept_flag(u8, nap, z8) : Bo.Dry(_, e, l); dry),
      (%zu : Bo.Books(k, g, l, a, w, d, Li.count(x), e, _, M.ones(Nat.is_eq(nap, 60n)), base, got); (%slept_flag(u8, nap, z8) : Bo.Books(k, g, l, a, w, d, Li.count(x), e, u, _, base, got); books))))))

# ---- What the pulverizers keep stays ----

def day_mine(s: Pa.Kept, +q: Nat) -> {Pa.mine(Pa.day(s, q)) == Pa.mine(s) : Nat}:
  match s:
    case Pa.Free{m}:
      {==}
    case Pa.Mine{r, soon}:
      {==}
    case Pa.Yours{r, soon}:
      {==}

def day_other(s: Pa.Kept, +q: Nat) -> {Pa.mine(Pa.flip(Pa.day(s, q))) == Pa.mine(Pa.flip(s)) : Nat}:
  match s:
    case Pa.Free{m}:
      {==}
    case Pa.Mine{r, soon}:
      {==}
    case Pa.Yours{r, soon}:
      {==}

def day_keeps(+s: Pa.Kept, +q: Nat) -> {Fs.pair_keeps(Pa.day(s, q)) == Fs.pair_keeps(s) : Nat}:
  %Equal.sym(Nat, Pa.mine(Pa.day(s, q)), Pa.mine(s), day_mine(s, q)) : {Nat.add(_, Pa.mine(Pa.flip(Pa.day(s, q)))) == Fs.pair_keeps(s) : Nat}
  %Equal.sym(Nat, Pa.mine(Pa.flip(Pa.day(s, q))), Pa.mine(Pa.flip(s)), day_other(s, q)) : {Nat.add(Pa.mine(s), _) == Fs.pair_keeps(s) : Nat}
  {==}

def day_cells(+m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: F.Band, +bs: F.Band, +bn: F.Band, +nb: Nat, +q: Nat, +r: Nat) -> {F.cells(m0, m1, m2, m3, Pa.day(ks, q), Pa.day(kn, r), fs, fg, fi, bi, bs, bn, nb) == F.cells(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb) : +List<G.Cell>}:
  %Equal.sym(G.Cell, F.mill(Pa.day(ks, q), m0), F.mill(ks, m0), Mi.mill_same(m0, ks, Pa.day(ks, q), day_mine(ks, q))) : {[_, F.mill(Pa.flip(Pa.day(ks, q)), m1), F.mill(Pa.day(kn, r), m2), F.mill(Pa.flip(Pa.day(kn, r)), m3), F.flips(fs), G.Still{}, F.flips(fg), F.flips(fi), F.band(1n, bi), F.band(0n, bs), F.band(0n, bn), F.still(nb), G.Still{}, G.Still{}] == F.cells(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb) : +List<G.Cell>}
  %Equal.sym(G.Cell, F.mill(Pa.flip(Pa.day(ks, q)), m1), F.mill(Pa.flip(ks), m1), Mi.mill_same(m1, Pa.flip(ks), Pa.flip(Pa.day(ks, q)), day_other(ks, q))) : {[F.mill(ks, m0), _, F.mill(Pa.day(kn, r), m2), F.mill(Pa.flip(Pa.day(kn, r)), m3), F.flips(fs), G.Still{}, F.flips(fg), F.flips(fi), F.band(1n, bi), F.band(0n, bs), F.band(0n, bn), F.still(nb), G.Still{}, G.Still{}] == F.cells(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb) : +List<G.Cell>}
  %Equal.sym(G.Cell, F.mill(Pa.day(kn, r), m2), F.mill(kn, m2), Mi.mill_same(m2, kn, Pa.day(kn, r), day_mine(kn, r))) : {[F.mill(ks, m0), F.mill(Pa.flip(ks), m1), _, F.mill(Pa.flip(Pa.day(kn, r)), m3), F.flips(fs), G.Still{}, F.flips(fg), F.flips(fi), F.band(1n, bi), F.band(0n, bs), F.band(0n, bn), F.still(nb), G.Still{}, G.Still{}] == F.cells(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb) : +List<G.Cell>}
  %Equal.sym(G.Cell, F.mill(Pa.flip(Pa.day(kn, r)), m3), F.mill(Pa.flip(kn), m3), Mi.mill_same(m3, Pa.flip(kn), Pa.flip(Pa.day(kn, r)), day_other(kn, r))) : {[F.mill(ks, m0), F.mill(Pa.flip(ks), m1), F.mill(kn, m2), _, F.flips(fs), G.Still{}, F.flips(fg), F.flips(fi), F.band(1n, bi), F.band(0n, bs), F.band(0n, bn), F.still(nb), G.Still{}, G.Still{}] == F.cells(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb) : +List<G.Cell>}
  {==}

# ---- At most five wait ----

def Capped(+lv: Nat) -> Type:
  &lv2:Nat -> {Nat.min(lv, 5n) == lv2 : Nat} & (({lv == lv2 : Nat} & M.Both({Nat.is_le(5n, lv2) == False{} : Bool}, T.Le(lv2, 5n))) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))

def cap_five(q: Nat) -> {Nat.min(5n+q, 5n) == 5n : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+x:
      {==}

def cap_at(lv: Nat) -> Capped(lv):
  match lv:
    case 0n:
      (0n, ({==}, Inl{({==}, ({==}, {==}))}))
    case 1n:
      (1n, ({==}, Inl{({==}, ({==}, {==}))}))
    case 2n:
      (2n, ({==}, Inl{({==}, ({==}, {==}))}))
    case 3n:
      (3n, ({==}, Inl{({==}, ({==}, {==}))}))
    case 4n:
      (4n, ({==}, Inl{({==}, ({==}, {==}))}))
    case 5n++q:
      (5n, (cap_five(q), Inr{(q, ({==}, {==}))}))

# What the supply still owes: nothing to a full inlet.
def kept(full: Bool, +h: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      h

def full_books(e: Nat, +k: Nat, +g: Nat, +q: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +base: Nat, +got: Nat, wet: Bo.Wet(e, 5n+q), h: Bo.Books(k, g, 5n+q, a, w, d, n, e, 4n, 1n, base, got)) -> M.Both(Bo.Wet(e, 5n), Bo.Books(k, 0n, 5n, a, w, d, n, e, 4n, 1n, base, got)):
  match e:
    case 0n:
      Empty.absurd(M.Both(Bo.Wet(0n, 5n), Bo.Books(k, 0n, 5n, a, w, d, n, 0n, 4n, 1n, base, got)), A.succ_zero(4n+q, wet))
    case 1n+c:
      (s, dn) = h
      (Unit{}, (S.many_full(k, 4n, g, 5n+q, a, w, d, n, c, 4n, s), dn))

def cap_books(+k: Nat, +g: Nat, +lv: Nat, +lv2: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +base: Nat, +got: Nat, wet: Bo.Wet(e, lv), h: Bo.Books(k, g, lv, a, w, d, n, e, 4n, 1n, base, got),
  or: ({lv == lv2 : Nat} & M.Both({Nat.is_le(5n, lv2) == False{} : Bool}, T.Le(lv2, 5n))) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> M.Both(T.Le(lv2, 5n), M.Both(Bo.Wet(e, lv2), Bo.Books(k, kept(Nat.is_le(5n, lv2), g), lv2, a, w, d, n, e, 4n, 1n, base, got))):
  match or:
    case Inl{both}:
      (+same, (no, l5)) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(T.Le(lv2, 5n), M.Both(Bo.Wet(e, lv2), Bo.Books(k, kept(_, g), lv2, a, w, d, n, e, 4n, 1n, base, got)))
      (l5, ((%same : Bo.Wet(e, _); wet), (%same : Bo.Books(k, g, _, a, w, d, n, e, 4n, 1n, base, got); h)))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(T.Le(_, 5n), M.Both(Bo.Wet(e, _), Bo.Books(k, kept(Nat.is_le(5n, _), g), _, a, w, d, n, e, 4n, 1n, base, got)))
      ({==}, full_books(e, k, g, q, a, w, d, n, base, got, (%big : Bo.Wet(e, _); wet), (%big : Bo.Books(k, g, _, a, w, d, n, e, 4n, 1n, base, got); h)))

def three_most(b: Li.Pos) -> T.Le(Li.count(b), 3n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

# ---- From the evening to the next evening ----

def state_of(xx: Fs.St, +done: +List<Nat>, +lv: Nat, +now: Nat, +warm: Bool) -> G.State:
  match xx:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold}:
      G.State{F.cells(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, warm, False{}}

def sold_of(xx: Fs.St) -> Nat:
  match xx:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold}:
      sold

def Evening(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +now: Nat, +r: G.After) -> Type:
  &lv:Nat -> &xx:Fs.St -> &zz:Fs.Gh -> &f:Nat -> &done:+List<Nat> -> {r == G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)} : G.After} & Fs.Good(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, kept(Nat.is_le(5n, lv), hh), lv, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, xx, zz, Nil{}, done)

def close_is(xx: Fs.St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> {G.close(G.Pour{[lv], Fs.whole(xx, done, Nil{})}, now, False{}) == G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)} : G.After}:
  match xx:
    case Fs.St{+m0, +m1, +m2, +m3, +ks, +kn, +fs, +fg, +fi, +bi, +bs, +bn, +nb, +sold}:
      {==}

# What the supply owes after the tick is at most one scrap, unless the inlet is full.
def state_in(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def Low(+k: Nat, +hh: Nat, +r: G.After) -> Data:
  T.Le(kept(Nat.is_le(5n, Any.nth_nat(GL.levels_of(state_in(r)), 0n)), hh), Nat.mul(40n, k))

def low_is(w: G.Work, +k: Nat, +hh: Nat, +lv: Nat, +now: Nat, h: Low(k, hh, G.close(G.Pour{[lv], w}, now, False{}))) -> T.Le(kept(Nat.is_le(5n, lv), hh), Nat.mul(40n, k)):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      h

def Dusk(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +now: Nat, +r: G.After) -> Type:
  Low(k, hh, r) -> Evening(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, now, r)

def after_turns(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +lv: Nat, +now: Nat, +wo: G.Work, ended: Lo.Ended(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, kept(Nat.is_le(5n, lv), hh), lv, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, wo)) -> Evening(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, now, G.close(G.Pour{[lv], wo}, now, False{})):
  (+xx, more1) = ended
  (+zz, more2) = more1
  (+f, more3) = more2
  (+done, more4) = more3
  (its, good) = more4
  %Equal.sym(G.Work, wo, Fs.whole(xx, done, Nil{}), its) : Evening(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, now, G.close(G.Pour{[lv], _}, now, False{}))
  %Equal.sym(G.After, G.close(G.Pour{[lv], Fs.whole(xx, done, Nil{})}, now, False{}), G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)}, close_is(xx, done, lv, now)) : Evening(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, now, _)
  (lv, (xx, (zz, (f, (done, ({==}, good))))))

def dry_day(f: Nat, +e: Nat, +l: Nat, +one: {f == 1n : Nat}, wet: Bo.Wet(e, l)) -> Bo.Dry(f, e, l):
  match f:
    case 0n:
      Unit{}
    case 1n+c:
      wet

def turns(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +b9: Li.Pos, +l9: U32, +n9: Nat, +b10: Li.Pos, +l10: U32, +n10: Nat, +nb: Nat, +w0: Nat, +v0: Nat, +q0: Nat, +w1: Nat, +v1: Nat, +q1: Nat, +w2: Nat, +v2: Nat, +q2: Nat, +w3: Nat, +v3: Nat, +q3: Nat, +d: Nat, +qs: Nat, +qn: Nat, +now: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +k0: Fs.Mok(t, 1n, h0, p0, F.Mill{a0, p0, t0}, Fs.Run{w0, v0, 0n, q0}), +k1: Fs.Mok(t, 1n, h1, p1, F.Mill{a1, p1, t1}, Fs.Run{w1, v1, 0n, q1}), +k2: Fs.Mok(t, 1n, h2, p2, F.Mill{a2, p2, t2}, Fs.Run{w2, v2, 0n, q2}), +k3: Fs.Mok(t, 1n, h3, p3, F.Mill{a3, p3, t3}, Fs.Run{w3, v3, 0n, q3}), +ss: Fs.Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n9), F.Band{b9, l9, n9}), +sn: Fs.Sand(rb, z, kn, w2, w3, qn, 1n, 1n, O.awake(n10), F.Band{b10, l10, n10}), +cold: Bo.Cold(B.warm_of(tk), k, d), +su: Fs.Sum(was, 0n, Fs.sum4(q0, q1, q2, q3), F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, ks, kn), +lv2: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u8: Nat, +e: Nat, +ord: Or.Ord(56n, Nil{}, todo, 1n, 1n, 1n, 1n, u8, O.awake(n9), O.awake(n10), nap, n9, n10), +one: {Nat.add(u8, O.slept(nap)) == 1n : Nat}, +ride: Ro.Riding(ra, x, low, nap, e), +e15: T.Le(e, 15n), cb2: M.Both(T.Le(lv2, 5n), M.Both(Bo.Wet(e, lv2), Bo.Books(k, kept(Nat.is_le(5n, lv2), hh), lv2, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), d, Li.count(x), e, 4n, 1n, base, Fs.sum4(h0, h1, h2, h3))))) -> Dusk(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, p0, p1, p2, p3, now, G.close(G.Pour{[lv2], G.run(56n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, todo))}, now, False{})):
  (+l5, (wet, books)) = cb2
  few => after_turns(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, p0, p1, p2, p3, lv2, now, G.run(56n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, todo)),
    Lo.loop(56n, todo, Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, 0n}, Fs.Gh{Fs.Run{w0, v0, 0n, q0}, Fs.Run{w1, v1, 0n, q1}, Fs.Run{w2, v2, 0n, q2}, Fs.Run{w3, v3, 0n, q3}, d, e, qs, qn, 1n, 1n, 1n, 1n, u8, O.awake(n9), O.awake(n10)}, t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, kept(Nat.is_le(5n, lv2), hh), lv2, base, was, z, h0, h1, h2, h3, p0, p1, p2, p3, Nil{}, fast, slow, ca, cb, beat,
      (ord, (k0, (k1, (k2, (k3, (ss, (sn, ((ride, ((low_is(G.run(56n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, todo)), k, hh, lv2, now, few), (l5, (three_most(x), e15))), (dry_day(Nat.add(u8, O.slept(nap)), e, lv2, one, wet), (cold, (%Equal.sym(Nat, Nat.add(u8, O.slept(nap)), 1n, one) : Bo.Books(k, kept(Nat.is_le(5n, lv2), hh), lv2, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), d, Li.count(x), e, 4n, _, base, Fs.sum4(h0, h1, h2, h3)); books))))), su))))))))))

def caps(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +b9: Li.Pos, +l9: U32, +n9: Nat, +b10: Li.Pos, +l10: U32, +n10: Nat, +nb: Nat, +w0: Nat, +v0: Nat, +q0: Nat, +w1: Nat, +v1: Nat, +q1: Nat, +w2: Nat, +v2: Nat, +q2: Nat, +w3: Nat, +v3: Nat, +q3: Nat, +d: Nat, +qs: Nat, +qn: Nat, +now: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +k0: Fs.Mok(t, 1n, h0, p0, F.Mill{a0, p0, t0}, Fs.Run{w0, v0, 0n, q0}), +k1: Fs.Mok(t, 1n, h1, p1, F.Mill{a1, p1, t1}, Fs.Run{w1, v1, 0n, q1}), +k2: Fs.Mok(t, 1n, h2, p2, F.Mill{a2, p2, t2}, Fs.Run{w2, v2, 0n, q2}), +k3: Fs.Mok(t, 1n, h3, p3, F.Mill{a3, p3, t3}, Fs.Run{w3, v3, 0n, q3}), +ss: Fs.Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n9), F.Band{b9, l9, n9}), +sn: Fs.Sand(rb, z, kn, w2, w3, qn, 1n, 1n, O.awake(n10), F.Band{b10, l10, n10}), +cold: Bo.Cold(B.warm_of(tk), k, d), +su: Fs.Sum(was, 0n, Fs.sum4(q0, q1, q2, q3), F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, ks, kn), +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u8: Nat, +e: Nat, fed: Fd.Feeding(ra, k, hh, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), d, base, Fs.sum4(h0, h1, h2, h3), n9, n10, lv, x, low, nap, todo, u8, e), wet: Bo.Wet(e, lv), fit: Capped(lv)) -> Dusk(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, p0, p1, p2, p3, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(56n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, todo))}, now, False{})):
  (+ord, (+one, (+ride, (+e15, books)))) = fed
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Dusk(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, p0, p1, p2, p3, now, G.close(G.Pour{[_], G.run(56n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, todo))}, now, False{}))
  turns(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, fs, fg, fi, b9, l9, n9, b10, l10, n10, nb, w0, v0, q0, w1, v1, q1, w2, v2, q2, w3, v3, q3, d, qs, qn, now, fast, slow, ca, cb, beat, k0, k1, k2, k3, ss, sn, cold, su, lv2, x, low, nap, todo, u8, e, ord, one, ride, e15, cap_books(k, hh, lv, lv2, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), d, Li.count(x), e, base, Fs.sum4(h0, h1, h2, h3), wet, books, or))

def after_feed(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +b9: Li.Pos, +l9: U32, +n9: Nat, +b10: Li.Pos, +l10: U32, +n10: Nat, +nb: Nat, +w0: Nat, +v0: Nat, +q0: Nat, +w1: Nat, +v1: Nat, +q1: Nat, +w2: Nat, +v2: Nat, +q2: Nat, +w3: Nat, +v3: Nat, +q3: Nat, +d: Nat, +qs: Nat, +qn: Nat, +now: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +k0: Fs.Mok(t, 1n, h0, p0, F.Mill{a0, p0, t0}, Fs.Run{w0, v0, 0n, q0}), +k1: Fs.Mok(t, 1n, h1, p1, F.Mill{a1, p1, t1}, Fs.Run{w1, v1, 0n, q1}), +k2: Fs.Mok(t, 1n, h2, p2, F.Mill{a2, p2, t2}, Fs.Run{w2, v2, 0n, q2}), +k3: Fs.Mok(t, 1n, h3, p3, F.Mill{a3, p3, t3}, Fs.Run{w3, v3, 0n, q3}), +ss: Fs.Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n9), F.Band{b9, l9, n9}), +sn: Fs.Sand(rb, z, kn, w2, w3, qn, 1n, 1n, O.awake(n10), F.Band{b10, l10, n10}), +cold: Bo.Cold(B.warm_of(tk), k, d), +su: Fs.Sum(was, 0n, Fs.sum4(q0, q1, q2, q3), F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, ks, kn), +w00: G.Work, +f: G.Fill, fed: Fd.Fed(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, ra, k, hh, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), d, base, Fs.sum4(h0, h1, h2, h3), n9, n10, f)) -> Dusk(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, p0, p1, p2, p3, now, G.close(G.ran(F.parts(t, sp, s2, c0, c1, c2, c3), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, w00})), now, False{})):
  (+lv, y1) = fed
  (+ct, y2) = y1
  (+x, y3) = y2
  (+low, y4) = y3
  (+nap, y5) = y4
  (+todo, y6) = y5
  (+u8, y7) = y6
  (+e, y8) = y7
  (eqn, (feeding, wet)) = y8
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, todo)}, eqn) : Dusk(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, p0, p1, p2, p3, now, G.close(G.ran(F.parts(t, sp, s2, c0, c1, c2, c3), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, w00})), now, False{}))
  caps(t, sp, s2, c0, c1, c2, c3, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, h3, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, fs, fg, fi, b9, l9, n9, b10, l10, n10, nb, w0, v0, q0, w1, v1, q1, w2, v2, q2, w3, v3, q3, d, qs, qn, now, fast, slow, ca, cb, beat, k0, k1, k2, k3, ss, sn, cold, su, lv, x, low, nap, todo, u8, e, feeding, wet, cap_at(lv))

# A pulverizer in the morning: its tick of work is still to come.
def day_mok(+t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, m: Fs.Mok(t, u, h, o, F.Mill{a, p, turn}, Fs.Run{w, v, y, q})) -> Fs.Mok(t, 1n, Nat.add(y, h), p, F.Mill{a, p, turn}, Fs.Run{w, v, 0n, q}):
  (wound, (tal, (yet, lim))) = m
  (wound, (tal, (({==}, {==}), lim)))

def day_flag(+n: Nat, +w: Nat, +x: Nat, +s: Pa.Kept, +q: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, 1n, 1n, 1n, z)) -> Pa.Duo(s, w, x, q, 1n, 1n, Nat.add(O.awake(n), O.slept(n)), z):
  %Equal.sym(Nat, Nat.add(O.awake(n), O.slept(n)), 1n, Or.both_one(Nat.is_eq(n, 60n))) : Pa.Duo(s, w, x, q, 1n, 1n, _, z)
  d

def with_flag(+rb: +List<Ta.Page>, +n: Nat, +w: Nat, +x: Nat, +s: Pa.Kept, +q: Nat, +z: Nat, +b: Li.Pos, +low: U32, h: M.Both(Pa.Duo(s, w, x, q, 1n, 1n, 1n, z), Ro.Riding(rb, b, low, n, q))) -> Fs.Sand(rb, z, s, w, x, q, 1n, 1n, O.awake(n), F.Band{b, low, n}):
  (duo, ride) = h
  (day_flag(n, w, x, s, q, z, duo), ride)

def day_sum(+ks: Pa.Kept, +kn: Pa.Kept, +q: Nat, +r: Nat, +was: Nat, +sold: Nat, +made: Nat, +bs: F.Band, +bn: F.Band, h: Fs.Sum(was, sold, made, bs, bn, ks, kn)) -> Fs.Sum(Nat.add(sold, was), 0n, made, bs, bn, Pa.day(ks, q), Pa.day(kn, r)):
  %Equal.sym(Nat, Fs.pair_keeps(Pa.day(ks, q)), Fs.pair_keeps(ks), day_keeps(ks, q)) : T.Le(made, Nat.add(Nat.add(0n, Nat.add(sold, was)), Nat.add(Nat.add(Fs.count_of(bs), Fs.count_of(bn)), Nat.add(_, Fs.pair_keeps(Pa.day(kn, r))))))
  %Equal.sym(Nat, Fs.pair_keeps(Pa.day(kn, r)), Fs.pair_keeps(kn), day_keeps(kn, r)) : T.Le(made, Nat.add(Nat.add(0n, Nat.add(sold, was)), Nat.add(Nat.add(Fs.count_of(bs), Fs.count_of(bn)), Nat.add(Fs.pair_keeps(ks), _))))
  h

def feeding(+ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: Nat, ord: Or.Ord(56n, Nil{}, todo, 1n, 1n, 1n, 1n, O.awake(nap), O.awake(n9), O.awake(n10), nap, n9, n10),
  h: M.Both(Ro.Riding(ra, x, low, nap, e), M.Both(T.Le(e, 15n), Bo.Books(k, g, lv, a, w, d, Li.count(x), e, 4n, 1n, base, got)))) -> Fd.Feeding(ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, O.awake(nap), e):
  (ride, (e15, books)) = h
  (ord, (Or.both_one(Nat.is_eq(nap, 60n)), (ride, (e15, books))))

def ticked(+b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +hh: Nat, +xx: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +x: Li.Pos, +low: U32, +nap: Nat, +b9: Li.Pos, +l9: U32, +n9: Nat, +b10: Li.Pos, +l10: U32, +n10: Nat, +nb: Nat, +sold: Nat, +w0: Nat, +v0: Nat, +y0: Nat, +q0: Nat, +w1: Nat, +v1: Nat, +y1: Nat, +q1: Nat, +w2: Nat, +v2: Nat, +y2: Nat, +q2: Nat, +w3: Nat, +v3: Nat, +y3: Nat, +q3: Nat, +d: Nat, +e: Nat, +qs: Nat, +qn: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u8: Nat, +u9: Nat, +u10: Nat, +f: Nat, +done: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), +z4: T.Le(z, 4n), +hx: T.Le(xx, Nat.mul(4n, k)), +owe: S.Owing(k, xx, g, hh, M.ones(b)), +cool: Cool(warm, d), +ord: Or.Ord(f, done, Nil{}, u0, u1, u2, u3, u8, u9, u10, nap, n9, n10), k0: Fs.Mok(t, u0, h0, o0, F.Mill{a0, p0, t0}, Fs.Run{w0, v0, y0, q0}), k1: Fs.Mok(t, u1, h1, o1, F.Mill{a1, p1, t1}, Fs.Run{w1, v1, y1, q1}), k2: Fs.Mok(t, u2, h2, o2, F.Mill{a2, p2, t2}, Fs.Run{w2, v2, y2, q2}), k3: Fs.Mok(t, u3, h3, o3, F.Mill{a3, p3, t3}, Fs.Run{w3, v3, y3, q3}),
  ss: Fs.Sand(rb, z, ks, w0, w1, qs, u0, u1, u9, F.Band{b9, l9, n9}), sn: Fs.Sand(rb, z, kn, w2, w3, qn, u2, u3, u10, F.Band{b10, l10, n10}), sc: Fs.Scrap(tk0, ra, k, g, l, base, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), d, e, u8, F.Band{x, low, nap}), su: Fs.Sum(was, sold, Fs.sum4(q0, q1, q2, q3), F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, ks, kn),
  zs: M.Both({0n == u0 : Nat}, M.Both({0n == u1 : Nat}, M.Both({0n == u2 : Nat}, M.Both({0n == u3 : Nat}, M.Both({0n == u8 : Nat}, M.Both({0n == u9 : Nat}, {0n == u10 : Nat}))))))) -> Dusk(t, sp, s2, c0, c1, c2, c3, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3), p0, p1, p2, p3, B.later(clock), G.tick(G.Plant{F.parts(t, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, G.State{F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  (+z0, (+z1, (+z2, (+z3, (+z8, (+z9, z10)))))) = zs
  %day_cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, ks, kn, fs, fg, fi, F.Band{x, low, nap}, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, eve(Nat.is_eq(n9, 60n), qs), eve(Nat.is_eq(n10, 60n), qn)) : Dusk(t, sp, s2, c0, c1, c2, c3, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3), p0, p1, p2, p3, B.later(clock), G.tick(G.Plant{F.parts(t, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, G.State{_, List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}))
  after_feed(t, sp, s2, c0, c1, c2, c3, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3), a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, Pa.day(ks, eve(Nat.is_eq(n9, 60n), qs)), Pa.day(kn, eve(Nat.is_eq(n10, 60n), qn)), fs, fg, fi, b9, l9, n9, b10, l10, n10, nb, w0, v0, q0, w1, v1, q1, w2, v2, q2, w3, v3, q3, Nat.add(d, xx), eve(Nat.is_eq(n9, 60n), qs), eve(Nat.is_eq(n10, 60n), qn), B.later(clock), fast, slow, ca, cb, beat,
    day_mok(t, u0, h0, o0, a0, p0, t0, w0, v0, y0, q0, k0), day_mok(t, u1, h1, o1, a1, p1, t1, w1, v1, y1, q1, k1), day_mok(t, u2, h2, o2, a2, p2, t2, w2, v2, y2, q2, k2), day_mok(t, u3, h3, o3, a3, p3, t3, w3, v3, y3, q3, k3),
    with_flag(rb, n9, w0, w1, Pa.day(ks, eve(Nat.is_eq(n9, 60n), qs)), eve(Nat.is_eq(n9, 60n), qs), Pa.ahead(z), b9, l9, day_sand(rb, cb, z, z4, ks, w0, w1, qs, u0, u1, u9, b9, l9, n9, z0, z1, z9, ss)),
    with_flag(rb, n10, w2, w3, Pa.day(kn, eve(Nat.is_eq(n10, 60n), qn)), eve(Nat.is_eq(n10, 60n), qn), Pa.ahead(z), b10, l10, day_sand(rb, cb, z, z4, kn, w2, w3, qn, u2, u3, u10, b10, l10, n10, z2, z3, z10, sn)),
    day_cold(warm, k, d, xx, hx, cool), day_sum(ks, kn, eve(Nat.is_eq(n9, 60n), qs), eve(Nat.is_eq(n10, 60n), qn), was, sold, Fs.sum4(q0, q1, q2, q3), F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, su), Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, Pa.day(ks, eve(Nat.is_eq(n9, 60n), qs)), Pa.day(kn, eve(Nat.is_eq(n10, 60n), qn)), fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, List.reverse.go(&2, Nat, done, Nil{})),
    G.fill.go(6n, F.parts(t, sp, s2, c0, c1, c2, c3), B.tick_of(B.later(clock), warm), Some{8n}, Game.South{}, 11n, 1n, 1n, G.Fill{Nat.add(M.ones(b), l), 0n, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, Pa.day(ks, eve(Nat.is_eq(n9, 60n), qs)), Pa.day(kn, eve(Nat.is_eq(n10, 60n), qn)), fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, x, low, nap, List.reverse.go(&2, Nat, done, Nil{}))}),
    Fd.feeds(t, sp, s2, c0, c1, c2, c3, B.tick_of(B.later(clock), warm), F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, F.Mill{a3, p3, t3}, Pa.day(ks, eve(Nat.is_eq(n9, 60n), qs)), Pa.day(kn, eve(Nat.is_eq(n10, 60n), qn)), fs, fg, fi, F.Band{b9, l9, n9}, F.Band{b10, l10, n10}, nb, ra, k, hh, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), Nat.add(d, xx), Nat.add(base, xx), Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), n9, n10, Nat.add(M.ones(b), l), x, low, nap, List.reverse.go(&2, Nat, done, Nil{}), O.awake(nap), eve(Nat.is_eq(nap, 60n), e), fast,
      feeding(ra, k, hh, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), Nat.add(d, xx), Nat.add(base, xx), Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), n9, n10, Nat.add(M.ones(b), l), x, low, nap, List.reverse.go(&2, Nat, done, Nil{}), eve(Nat.is_eq(nap, 60n), e), On.morning(f, done, u0, u1, u2, u3, u8, u9, u10, nap, n9, n10, ord),
        day_scrap(tk0, ra, k, g, l, base, Fs.sum4(a0, a1, a2, a3), Fs.sum4(w0, w1, w2, w3), Fs.sum4(u0, u1, u2, u3), Fs.sum4(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3)), d, e, u8, x, low, nap, ca, M.ones(b), hh, xx, hx, owe, none_four(u0, u1, u2, u3, z0, z1, z2, z3), z8, sc))))

def d_of(zz: Fs.Gh) -> Nat:
  match zz:
    case Fs.Gh{+r0, +r1, +r2, +r3, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      d

# The evening of the next tick after a state s.
def Next(s: Fs.St, zz: Fs.Gh, +b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +hh: Nat, +xx: Nat, +r: G.After) -> Type:
  match s zz:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold} Fs.Gh{Fs.Run{+w0, +v0, +y0, +q0}, Fs.Run{+w1, +v1, +y1, +q1}, Fs.Run{+w2, +v2, +y2, +q2}, Fs.Run{+w3, +v3, +y3, +q3}, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10}:
      Dusk(t, sp, s2, c0, c1, c2, c3, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), Nat.add(y3, h3), p0, p1, p2, p3, B.later(clock), r)

# g: what is owed before the tick, hh: after it, unless the inlet is full then. xx: what the tick asks for.
# What was known in the evening of a tick is known in the evening of the next.
def tick_ok(zz: Fs.Gh, s: Fs.St, +b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +h3: Nat, +o0: U32, +o1: U32, +o2: U32, +o3: U32, +hh: Nat, +xx: Nat, +f: Nat, +done: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +slow: Mb.Road(rb, s2, 35n, 12n), +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), +z4: T.Le(z, 4n), +hx: T.Le(xx, Nat.mul(4n, k)), +owe: S.Owing(k, xx, g, hh, M.ones(b)), cool: Cool(warm, d_of(zz)), good: Fs.Good(t, sp, s2, c0, c1, c2, c3, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, f, s, zz, Nil{}, done)) -> Next(s, zz, b, clock, warm, gauge, t, sp, s2, c0, c1, c2, c3, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, hh, xx, G.tick(G.Plant{F.parts(t, sp, s2, c0, c1, c2, c3), [G.Feed{Some{8n}, Game.South{}, 11n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, state_of(s, done, l, clock, warm))):
  match zz s:
    case Fs.Gh{Fs.Run{+w0, +v0, +y0, +q0}, Fs.Run{+w1, +v1, +y1, +q1}, Fs.Run{+w2, +v2, +y2, +q2}, Fs.Run{+w3, +v3, +y3, +q3}, +d, +e, +qs, +qn, +u0, +u1, +u2, +u3, +u8, +u9, +u10} Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, F.Mill{+a3, +p3, +t3}, +ks, +kn, +fs, +fg, +fi, F.Band{+x, +low, +nap}, F.Band{+b9, +l9, +n9}, F.Band{+b10, +l10, +n10}, +nb, +sold}:
      (+ord, (k0, (k1, (k2, (k3, (ss, (sn, (sc, su)))))))) = good
      ticked(b, clock, warm, gauge, t, sp, s2, c0, c1, c2, c3, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, h3, o0, o1, o2, o3, hh, xx, a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, fs, fg, fi, x, low, nap, b9, l9, n9, b10, l10, n10, nb, sold, w0, v0, y0, q0, w1, v1, y1, q1, w2, v2, y2, q2, w3, v3, y3, q3, d, e, qs, qn, u0, u1, u2, u3, u8, u9, u10, f, done, fast, slow, ca, cb, beat, z4, hx, owe, cool, ord, k0, k1, k2, k3, ss, sn, sc, su, On.all_done(f, done, u0, u1, u2, u3, u8, u9, u10, nap, n9, n10, ord))
