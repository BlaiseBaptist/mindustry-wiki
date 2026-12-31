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
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvSums.bend as S
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriDock.bend as Do
import ./PulvTriFeed.bend as Fd
import ./PulvTriFront.bend as Fr
import ./PulvTriLoop.bend as Lo
import ./PulvTriMill.bend as Mi
import ./PulvTriOrder.bend as On
import ./PulvTriSand.bend as Sa
import ./PulvTriState.bend as Fs
import ./PulvTriTime.bend as Ti
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 7x1 of PulvTri. Written by explore/pulver/proof/tritick.py and pre.py,
# after PulvManyTick of claude/bend2-pulver2.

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

def asleep_known(b: Li.Pos, +rs: +List<Ta.Page>, +clear: Ro.Clear(rs), +low: U32, +nap: Nat, +e: Nat, +now: {Nat.is_eq(nap, 60n) == True{} : Bool}, n: M.Both(Ro.Napped(b, nap), Ro.Drowsy(nap, low))) -> Ta.K(rs, b, low, e):
  match b:
    case Li.P0{}:
      (+ok, +z) = clear
      (n1, n2) = n
      %Equal.sym(U32, low, M.one(), asleep_low(nap, low, now, n2)) : Ta.K(rs, Li.P0{}, _, e)
      Ro.empty_known(rs, ok, z, e)
    case Li.P1{p}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P1{p}, low, e), Sa.awake_one(nap, n1, now))
    case Li.P2{p, q}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P2{p, q}, low, e), Sa.awake_one(nap, n1, now))
    case Li.P3{p, q, r}:
      (n1, n2) = n
      Empty.absurd(Ta.K(rs, Li.P3{p, q, r}, low, e), Sa.awake_one(nap, n1, now))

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

def day_flag(+n: Nat, +w: Nat, +x: Nat, +s: Pa.Kept, +q: Nat, +z: Nat, d: Pa.Duo(s, w, x, q, 1n, 1n, 1n, z)) -> Pa.Duo(s, w, x, q, 1n, 1n, Nat.add(O.awake(n), O.slept(n)), z):
  %Equal.sym(Nat, Nat.add(O.awake(n), O.slept(n)), 1n, Or.both_one(Nat.is_eq(n, 60n))) : Pa.Duo(s, w, x, q, 1n, 1n, _, z)
  d

def day_sand(+rb: +List<Ta.Page>, +cb: Ro.Clear(rb), +z: Nat, +z4: T.Le(z, 4n), +ks: Pa.Kept, +w: Nat, +x: Nat, +q: Nat, +u0: Nat, +u1: Nat, +u8: Nat, +b: Li.Pos, +low: U32, +n: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e8: {0n == u8 : Nat}, h: Fs.Sand(rb, z, ks, w, x, q, u0, u1, u8, F.Band{b, low, n})) ->
    Fs.Sand(rb, Pa.ahead(z), Pa.day(ks, eve(Nat.is_eq(n, 60n), q)), w, x, eve(Nat.is_eq(n, 60n), q), 1n, 1n, O.awake(n), F.Band{b, low, n}):
  (duo, +ride) = h
  (day_flag(n, w, x, Pa.day(ks, eve(Nat.is_eq(n, 60n), q)), eve(Nat.is_eq(n, 60n), q), Pa.ahead(z), Pa.pair_day(ks, w, x, eve(Nat.is_eq(n, 60n), q), z, z4, eve_duo(Nat.is_eq(n, 60n), ks, w, x, q, z,
    (%Equal.sym(Nat, 0n, u0, e0) : Pa.Duo(ks, w, x, q, _, 0n, M.ones(Nat.is_eq(n, 60n)), z)
      (%Equal.sym(Nat, 0n, u1, e1) : Pa.Duo(ks, w, x, q, u0, _, M.ones(Nat.is_eq(n, 60n)), z)
        (%slept_flag(u8, n, e8) : Pa.Duo(ks, w, x, q, u0, u1, _, z); duo)))))), eve_ride(Nat.is_eq(n, 60n), rb, cb, b, low, n, q, {==}, ride))

# ---- Conveyor 5 ----

def slept_none(+nap: Nat, +z: {nap == 0n : Nat}) -> {O.slept(nap) == 0n : Nat}:
  %Equal.sym(Nat, nap, 0n, z) : {O.slept(_) == 0n : Nat}
  {==}

def le_eve(+a: Nat, +w: Nat, +nap: Nat, +z: {nap == 0n : Nat}, le: T.Le(a, Nat.add(w, O.slept(nap)))) -> T.Le(a, Nat.add(w, 0n)):
  %slept_none(nap, z) : T.Le(a, Nat.add(w, _))
  le

def dock_eve(b: Li.Pos, +s2: U32, +low: U32, +nap: Nat, +n: Nat, +w: Nat, +d: Do.Dock(b, s2, low, nap, n, w, 0n, O.slept(nap))) -> Do.Dock(b, s2, low, nap, n, w, 0n, 0n):
  match b:
    case Li.P0{}:
      d
    case Li.P1{p}:
      (+z, (re, le)) = d
      (z, (re, le_eve(Nat.add(Nat.add(n, 24n), 0n), w, nap, z, le)))
    case Li.P2{p, q}:
      d
    case Li.P3{p, q, r}:
      d

def day_dock(+b: Li.Pos, +low: U32, +nap: Nat, +s2: U32, +n: Nat, +w: Nat, +u2: Nat, +u5: Nat, +e2: {0n == u2 : Nat}, +e5: {0n == u5 : Nat}, h: Fs.Dock5(F.Band{b, low, nap}, s2, n, w, u2, u5)) -> Fs.Dock5(F.Band{b, low, nap}, s2, n, w, 1n, O.awake(nap)):
  (dk, np) = h
  ((%Equal.sym(Nat, Nat.add(O.awake(nap), O.slept(nap)), 1n, Or.both_one(Nat.is_eq(nap, 60n))) : Do.Dock(b, s2, low, nap, n, w, 1n, _)
    Do.dock_day(b, s2, low, nap, n, w, dock_eve(b, s2, low, nap, n, w, (%Equal.sym(Nat, 0n, u2, e2) : Do.Dock(b, s2, low, nap, n, w, _, O.slept(nap)); (%Equal.sym(Nat, 0n, u5, e5) : Do.Dock(b, s2, low, nap, n, w, u2, Nat.add(_, O.slept(nap))); dk))))), np)

# ---- The scrap ----

# An empty belt in the evening leaves nothing at the inlet.
def eve_pool(c: Bool, b: Li.Pos, +k: Nat, +g: Nat, +l: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +nap: Nat, +now: {Nat.is_eq(nap, 60n) == c : Bool}, n: Ro.Napped(b, nap), +dry: Fs.Dry(M.ones(c), Li.count(b), l), +h: Po.Pool(k, g, Nat.add(Li.count(b), l), s, r, d, e, v, 0n, M.ones(c), 0n)) -> Po.Pool(k, g, Nat.add(Li.count(b), l), s, r, d, e, v, 0n, 0n, 0n):
  match c b:
    case False{} b:
      h
    case True{} Li.P0{}:
      %Equal.sym(Nat, l, 0n, dry) : Po.Pool(k, g, _, s, r, d, e, v, 0n, 0n, 0n)
      Po.dry(k, g, s, r, d, e, v, 0n, 1n, 0n, (%dry : Po.Pool(k, g, _, s, r, d, e, v, 0n, 1n, 0n); h))
    case True{} Li.P1{p}:
      Empty.absurd(Po.Pool(k, g, Nat.add(1n, l), s, r, d, e, v, 0n, 0n, 0n), Sa.awake_one(nap, n, now))
    case True{} Li.P2{p, q}:
      Empty.absurd(Po.Pool(k, g, Nat.add(2n, l), s, r, d, e, v, 0n, 0n, 0n), Sa.awake_one(nap, n, now))
    case True{} Li.P3{p, q, r9}:
      Empty.absurd(Po.Pool(k, g, Nat.add(3n, l), s, r, d, e, v, 0n, 0n, 0n), Sa.awake_one(nap, n, now))

# In the first tick there is no power, but nothing was asked for before it.
def Cool(warm: Bool, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      {d == 0n : Nat}

def day_cold(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(3n, k)), h: Cool(warm, d)) -> Bk.Cold(warm, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, h) : T.Le(Nat.add(_, x), Nat.mul(3n, k))
      hx

def swap(+n: Nat, +b: Nat, +l: Nat) -> {Nat.add(b, Nat.add(n, l)) == Nat.add(n, Nat.add(b, l)) : Nat}:
  A.add_left_comm(b, n, l)

def none_three(+u0: Nat, +u1: Nat, +u2: Nat, +e0: {0n == u0 : Nat}, +e1: {0n == u1 : Nat}, +e2: {0n == u2 : Nat}) -> {0n == Bk.sum3(u0, u1, u2) : Nat}:
  %e0 : {0n == Bk.sum3(_, u1, u2) : Nat}
  %e1 : {0n == Bk.sum3(0n, _, u2) : Nat}
  %e2 : {0n == Bk.sum3(0n, 0n, _) : Nat}
  {==}

def napped_of(+ra: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, r: Ro.Riding(ra, b, low, nap, 15n)) -> Ro.Napped(b, nap):
  (n1, more) = r
  n1

def day_pool(+k: Nat, +g: Nat, +l: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +ra: +List<Ta.Page>, +x: Li.Pos, +low: U32, +nap: Nat, +b: Nat, +hh: Nat, +xx: Nat, +hx: T.Le(xx, Nat.mul(3n, k)), +g40: T.Le(g, Nat.mul(40n, k)), +owe: T.Le(Nat.add(g, xx), Nat.add(hh, Nat.mul(40n, Nat.mul(b, k)))), +u: Nat, +u4: Nat, +u7: Nat, +zu: {0n == u : Nat}, +z4: {0n == u4 : Nat}, +z7: {0n == u7 : Nat},
  ride: Ro.Riding(ra, x, low, nap, 15n), dry: Fs.Dry(Nat.add(u7, O.slept(nap)), Li.count(x), l), h: Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, u, Nat.add(u7, O.slept(nap)), u4)) -> Po.Pool(k, hh, Nat.add(Li.count(x), Nat.add(b, l)), s, r, Nat.add(d, xx), e, v, 3n, 1n, 1n):
  %swap(Li.count(x), b, l) : Po.Pool(k, hh, _, s, r, Nat.add(d, xx), e, v, 3n, 1n, 1n)
  Po.day(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, hh, b, xx, hx, g40, owe, eve_pool(Nat.is_eq(nap, 60n), x, k, g, l, s, r, d, e, v, nap, {==}, napped_of(ra, x, low, nap, ride),
    (%slept_flag(u7, nap, z7) : Fs.Dry(_, Li.count(x), l); dry),
    (%Equal.sym(Nat, 0n, u, zu) : Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, _, M.ones(Nat.is_eq(nap, 60n)), 0n)
      (%Equal.sym(Nat, 0n, u4, z4) : Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, u, M.ones(Nat.is_eq(nap, 60n)), _)
        (%slept_flag(u7, nap, z7) : Po.Pool(k, g, Nat.add(Li.count(x), l), s, r, d, e, v, u, _, u4); h)))))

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

def day_cells(+m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bi: F.Band, +bs: F.Band, +nb: Nat, +q: Nat) -> {F.cells(m0, m1, m2, Pa.day(ks, q), fs, lf, bc, bi, bs, nb) == F.cells(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb) : +List<G.Cell>}:
  %Equal.sym(G.Cell, F.mill(Pa.day(ks, q), m0), F.mill(ks, m0), Mi.mill_same(m0, ks, Pa.day(ks, q), day_mine(ks, q))) : {[_, F.mill(Pa.flip(Pa.day(ks, q)), m1), F.mill(Pa.Free{True{}}, m2), F.flips(fs), F.lift(lf), F.band(0n, bc), G.Still{}, F.band(1n, bi), F.band(0n, bs), F.still(nb), G.Still{}, G.Still{}] == F.cells(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb) : +List<G.Cell>}
  %Equal.sym(G.Cell, F.mill(Pa.flip(Pa.day(ks, q)), m1), F.mill(Pa.flip(ks), m1), Mi.mill_same(m1, Pa.flip(ks), Pa.flip(Pa.day(ks, q)), day_other(ks, q))) : {[F.mill(ks, m0), _, F.mill(Pa.Free{True{}}, m2), F.flips(fs), F.lift(lf), F.band(0n, bc), G.Still{}, F.band(1n, bi), F.band(0n, bs), F.still(nb), G.Still{}, G.Still{}] == F.cells(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb) : +List<G.Cell>}
  {==}

# ---- At most five wait ----

def Capped(+lv: Nat) -> Type:
  &lv2:Nat -> {Nat.min(lv, 5n) == lv2 : Nat} & (({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))

def cap_five(q: Nat) -> {Nat.min(5n+q, 5n) == 5n : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+x:
      {==}

def cap_at(lv: Nat) -> Capped(lv):
  match lv:
    case 0n:
      (0n, ({==}, Inl{({==}, {==})}))
    case 1n:
      (1n, ({==}, Inl{({==}, {==})}))
    case 2n:
      (2n, ({==}, Inl{({==}, {==})}))
    case 3n:
      (3n, ({==}, Inl{({==}, {==})}))
    case 4n:
      (4n, ({==}, Inl{({==}, {==})}))
    case 5n++q:
      (5n, (cap_five(q), Inr{(q, ({==}, {==}))}))

# What the supply still owes: nothing to a full inlet.
def kept(full: Bool, +h: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      h

def six(c: Nat, +q: Nat) -> {1n+Nat.add(c, 5n+q) == 6n+Nat.add(c, q) : Nat}:
  match c:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, y => 1n+y, 1n+Nat.add(p, 5n+q), 6n+Nat.add(p, q), six(p, q))

def full_pool(n: Nat, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +q: Nat, +full: Po.Brim(s, r), +wet: Fd.Wet(n, 5n+q), +h: Po.Pool(k, g, Nat.add(n, 5n+q), s, r, d, e, v, 3n, 1n, 1n)) -> M.Both(Fd.Wet(n, 5n), Po.Pool(k, 0n, Nat.add(n, 5n), s, r, d, e, v, 3n, 1n, 1n)):
  match n:
    case 0n:
      Empty.absurd(M.Both(Fd.Wet(0n, 5n), Po.Pool(k, 0n, 5n, s, r, d, e, v, 3n, 1n, 1n)), A.succ_zero(4n+q, wet))
    case 1n++c:
      (Unit{}, (%Equal.sym(Nat, 1n+Nat.add(c, 5n), 6n+Nat.add(c, 0n), six(c, 0n)) : Po.Pool(k, 0n, _, s, r, d, e, v, 3n, 1n, 1n)
        Po.brims(k, g, Nat.add(c, q), Nat.add(c, 0n), s, r, d, e, v, full, (%six(c, q) : Po.Pool(k, g, _, s, r, d, e, v, 3n, 1n, 1n); h))))

def cap_pool(+k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +n: Nat, +lv: Nat, +lv2: Nat, +full: Po.Brim(s, r), wet: Fd.Wet(n, lv), h: Po.Pool(k, g, Nat.add(n, lv), s, r, d, e, v, 3n, 1n, 1n), or: ({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> M.Both(Fd.Wet(n, lv2), Po.Pool(k, kept(Nat.is_le(5n, lv2), g), Nat.add(n, lv2), s, r, d, e, v, 3n, 1n, 1n)):
  match or:
    case Inl{both}:
      (+eq, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(Fd.Wet(n, lv2), Po.Pool(k, kept(_, g), Nat.add(n, lv2), s, r, d, e, v, 3n, 1n, 1n))
      ((%eq : Fd.Wet(n, _); wet), (%eq : Po.Pool(k, g, Nat.add(n, _), s, r, d, e, v, 3n, 1n, 1n); h))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(Fd.Wet(n, _), Po.Pool(k, kept(Nat.is_le(5n, _), g), Nat.add(n, _), s, r, d, e, v, 3n, 1n, 1n))
      full_pool(n, k, g, s, r, d, e, v, q, full, (%big : Fd.Wet(n, _); wet), (%big : Po.Pool(k, g, Nat.add(n, _), s, r, d, e, v, 3n, 1n, 1n); h))

# ---- From the evening to the next evening ----

def state_of(xx: Fs.St, +done: +List<Nat>, +lv: Nat, +now: Nat, +warm: Bool) -> G.State:
  match xx:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold}:
      G.State{F.cells(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, warm, False{}}

def sold_of(xx: Fs.St) -> Nat:
  match xx:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold}:
      sold

def Evening(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +now: Nat, +r: G.After) -> Type:
  &lv:Nat -> &xx:Fs.St -> &zz:Fs.Gh -> &f:Nat -> &done:+List<Nat> -> {r == G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)} : G.After} & Fs.Good(t, sp, s2, c0, c1, c2, tk, ra, rb, k, kept(Nat.is_le(5n, lv), hh), lv, base, was, z, h0, h1, h2, o0, o1, o2, f, xx, zz, Nil{}, done)

def close_is(xx: Fs.St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> {G.close(G.Pour{[lv], Fs.whole(xx, done, Nil{})}, now, False{}) == G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)} : G.After}:
  match xx:
    case Fs.St{+m0, +m1, +m2, +ks, +fs, +lf, +bc, +bi, +bs, +nb, +sold}:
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

def Dusk(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +now: Nat, +r: G.After) -> Type:
  Low(k, hh, r) -> Evening(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, o0, o1, o2, now, r)

def after_turns(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +lv: Nat, +now: Nat, +wo: G.Work, ended: Lo.Ended(t, sp, s2, c0, c1, c2, tk, ra, rb, k, kept(Nat.is_le(5n, lv), hh), lv, base, was, z, h0, h1, h2, o0, o1, o2, wo)) -> Evening(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, o0, o1, o2, now, G.close(G.Pour{[lv], wo}, now, False{})):
  (+xx, more1) = ended
  (+zz, more2) = more1
  (+f, more3) = more2
  (+done, more4) = more3
  (its, good) = more4
  %Equal.sym(G.Work, wo, Fs.whole(xx, done, Nil{}), its) : Evening(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, o0, o1, o2, now, G.close(G.Pour{[lv], _}, now, False{}))
  %Equal.sym(G.After, G.close(G.Pour{[lv], Fs.whole(xx, done, Nil{})}, now, False{}), G.After{state_of(xx, done, lv, now, True{}), sold_of(xx)}, close_is(xx, done, lv, now)) : Evening(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, o0, o1, o2, now, _)
  (lv, (xx, (zz, (f, (done, ({==}, good))))))

def dry_day(f: Nat, n: Nat, +l: Nat, +one: {f == 1n : Nat}, wet: Fd.Wet(n, l)) -> Fs.Dry(f, n, l):
  match f n:
    case 0n n:
      Unit{}
    case 1n+c 0n:
      wet
    case 1n+c 1n+m:
      Unit{}

def turns(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +b5: Li.Pos, +l5: U32, +n5: Nat, +b8: Li.Pos, +l8: U32, +n8: Nat, +nb: Nat, +w0: Nat, +j0: Nat, +q0: Nat, +w1: Nat, +j1: Nat, +q1: Nat, +w2: Nat, +j2: Nat, +q2: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +now: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +k0: Fs.Mok(t, 1n, h0, p0, F.Mill{a0, p0, t0}, Fs.Run{w0, j0, 0n, q0}), +k1: Fs.Mok(t, 1n, h1, p1, F.Mill{a1, p1, t1}, Fs.Run{w1, j1, 0n, q1}), +k2: Fs.Mok(t, 1n, h2, p2, F.Mill{a2, p2, t2}, Fs.Run{w2, j2, 0n, q2}), +ss: Fs.Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n8), F.Band{b8, l8, n8}), +dk: Fs.Dock5(F.Band{b5, l5, n5}, s2, qc, w2, 1n, O.awake(n5)), +timed: Ti.Near(t, v, Ti.timer_of(lf)), +cold: Bk.Cold(B.warm_of(tk), k, d), +dn: S.Done(k, base, Bk.sum3(h0, h1, h2), d), +su: Fs.Sum(was, 0n, Bk.sum3(q0, q1, q2), F.Band{b8, l8, n8}, F.Band{b5, l5, n5}, ks), +lv2: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat, +ord: Or.Ord(48n, Nil{}, todo, 1n, 1n, 1n, 1n, O.awake(n5), u7, O.awake(n8), n5, nap, n8), +one: {Nat.add(u7, O.slept(nap)) == 1n : Nat}, +known: Fr.Known(ra, sp, x, low, nap, e), cb2: M.Both(Fd.Wet(Li.count(x), lv2), Po.Pool(k, kept(Nat.is_le(5n, lv2), hh), Nat.add(Li.count(x), lv2), Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, e, v, 3n, 1n, 1n))) -> Dusk(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, p0, p1, p2, now, G.close(G.Pour{[lv2], G.run(48n, F.parts(t, sp, s2, c0, c1, c2), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, todo))}, now, False{})):
  (+wet, +pool) = cb2
  few => after_turns(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, p0, p1, p2, lv2, now, G.run(48n, F.parts(t, sp, s2, c0, c1, c2), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, todo)),
    Lo.loop(48n, todo, Fs.St{F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{x, low, nap}, F.Band{b8, l8, n8}, nb, 0n}, Fs.Gh{Fs.Run{w0, j0, 0n, q0}, Fs.Run{w1, j1, 0n, q1}, Fs.Run{w2, j2, 0n, q2}, d, e, v, qs, qc, 1n, 1n, 1n, 1n, O.awake(n5), u7, O.awake(n8)}, t, sp, s2, c0, c1, c2, tk, ra, rb, k, kept(Nat.is_le(5n, lv2), hh), lv2, base, was, z, h0, h1, h2, p0, p1, p2, Nil{}, fast, ok, slow, same, ca, cb, beat, low_is(G.run(48n, F.parts(t, sp, s2, c0, c1, c2), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, todo)), k, hh, lv2, now, few),
      (ord, (k0, (k1, (k2, (ss, (dk, ((known, (timed, (dry_day(Nat.add(u7, O.slept(nap)), Li.count(x), lv2, one, wet), (cold, ((%Equal.sym(Nat, Nat.add(u7, O.slept(nap)), 1n, one) : Po.Pool(k, kept(Nat.is_le(5n, lv2), hh), Nat.add(Li.count(x), lv2), Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, e, v, 3n, _, 1n); pool), dn))))), su)))))))))

def caps(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +b5: Li.Pos, +l5: U32, +n5: Nat, +b8: Li.Pos, +l8: U32, +n8: Nat, +nb: Nat, +w0: Nat, +j0: Nat, +q0: Nat, +w1: Nat, +j1: Nat, +q1: Nat, +w2: Nat, +j2: Nat, +q2: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +now: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +k0: Fs.Mok(t, 1n, h0, p0, F.Mill{a0, p0, t0}, Fs.Run{w0, j0, 0n, q0}), +k1: Fs.Mok(t, 1n, h1, p1, F.Mill{a1, p1, t1}, Fs.Run{w1, j1, 0n, q1}), +k2: Fs.Mok(t, 1n, h2, p2, F.Mill{a2, p2, t2}, Fs.Run{w2, j2, 0n, q2}), +ss: Fs.Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n8), F.Band{b8, l8, n8}), +dk: Fs.Dock5(F.Band{b5, l5, n5}, s2, qc, w2, 1n, O.awake(n5)), +timed: Ti.Near(t, v, Ti.timer_of(lf)), +cold: Bk.Cold(B.warm_of(tk), k, d), +dn: S.Done(k, base, Bk.sum3(h0, h1, h2), d), +su: Fs.Sum(was, 0n, Bk.sum3(q0, q1, q2), F.Band{b8, l8, n8}, F.Band{b5, l5, n5}, ks), +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat, fed: Fd.Feeding(ra, sp, k, hh, Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, v, e, n5, n8, lv, x, low, nap, todo, u7), wet: Fd.Wet(Li.count(x), lv), fit: Capped(lv)) -> Dusk(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, p0, p1, p2, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(48n, F.parts(t, sp, s2, c0, c1, c2), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, todo))}, now, False{})):
  (+ord, (+one, (+known, pool))) = fed
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Dusk(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, p0, p1, p2, now, G.close(G.Pour{[_], G.run(48n, F.parts(t, sp, s2, c0, c1, c2), tk, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, todo))}, now, False{}))
  turns(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, fs, lf, b5, l5, n5, b8, l8, n8, nb, w0, j0, q0, w1, j1, q1, w2, j2, q2, d, e, v, qs, qc, now, fast, ok, slow, same, ca, cb, beat, k0, k1, k2, ss, dk, timed, cold, dn, su, lv2, x, low, nap, todo, u7, ord, one, known, cap_pool(k, hh, Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, e, v, Li.count(x), lv, lv2, Bk.brims(a0, a1, a2, w0, w1, w2), wet, pool, or))

def after_feed(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +hh: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +b5: Li.Pos, +l5: U32, +n5: Nat, +b8: Li.Pos, +l8: U32, +n8: Nat, +nb: Nat, +w0: Nat, +j0: Nat, +q0: Nat, +w1: Nat, +j1: Nat, +q1: Nat, +w2: Nat, +j2: Nat, +q2: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +now: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(tk), z), +k0: Fs.Mok(t, 1n, h0, p0, F.Mill{a0, p0, t0}, Fs.Run{w0, j0, 0n, q0}), +k1: Fs.Mok(t, 1n, h1, p1, F.Mill{a1, p1, t1}, Fs.Run{w1, j1, 0n, q1}), +k2: Fs.Mok(t, 1n, h2, p2, F.Mill{a2, p2, t2}, Fs.Run{w2, j2, 0n, q2}), +ss: Fs.Sand(rb, z, ks, w0, w1, qs, 1n, 1n, O.awake(n8), F.Band{b8, l8, n8}), +dk: Fs.Dock5(F.Band{b5, l5, n5}, s2, qc, w2, 1n, O.awake(n5)), +timed: Ti.Near(t, v, Ti.timer_of(lf)), +cold: Bk.Cold(B.warm_of(tk), k, d), +dn: S.Done(k, base, Bk.sum3(h0, h1, h2), d), +su: Fs.Sum(was, 0n, Bk.sum3(q0, q1, q2), F.Band{b8, l8, n8}, F.Band{b5, l5, n5}, ks), +w00: G.Work, +f: G.Fill, fed: Fd.Fed(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, ra, sp, k, hh, Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, v, e, n5, n8, f)) -> Dusk(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, p0, p1, p2, now, G.close(G.ran(F.parts(t, sp, s2, c0, c1, c2), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, w00})), now, False{})):
  (+lv, y1) = fed
  (+ct, y2) = y1
  (+x, y3) = y2
  (+low, y4) = y3
  (+nap, y5) = y4
  (+todo, y6) = y5
  (+u7, y8) = y6
  (eqn, (feeding, wet)) = y8
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, todo)}, eqn) : Dusk(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, p0, p1, p2, now, G.close(G.ran(F.parts(t, sp, s2, c0, c1, c2), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, w00})), now, False{}))
  caps(t, sp, s2, c0, c1, c2, tk, ra, rb, k, hh, base, was, z, h0, h1, h2, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, fs, lf, b5, l5, n5, b8, l8, n8, nb, w0, j0, q0, w1, j1, q1, w2, j2, q2, d, e, v, qs, qc, now, fast, ok, slow, same, ca, cb, beat, k0, k1, k2, ss, dk, timed, cold, dn, su, lv, x, low, nap, todo, u7, feeding, wet, cap_at(lv))

# A pulverizer in the morning: its tick of work is still to come.
def day_mok(+t: M.Timing, +u: Nat, +h: Nat, +o: U32, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +y: Nat, +q: Nat, m: Fs.Mok(t, u, h, o, F.Mill{a, p, turn}, Fs.Run{w, v, y, q})) -> Fs.Mok(t, 1n, Nat.add(y, h), p, F.Mill{a, p, turn}, Fs.Run{w, v, 0n, q}):
  (wound, (tal, (yet, lim))) = m
  (wound, (tal, (({==}, {==}), lim)))

def day_sum(+ks: Pa.Kept, +q: Nat, +was: Nat, +sold: Nat, +made: Nat, +bs: F.Band, +bc: F.Band, h: Fs.Sum(was, sold, made, bs, bc, ks)) -> Fs.Sum(Nat.add(sold, was), 0n, made, bs, bc, Pa.day(ks, q)):
  %Equal.sym(Nat, Fs.pair_keeps(Pa.day(ks, q)), Fs.pair_keeps(ks), day_keeps(ks, q)) : T.Le(made, Nat.add(Nat.add(0n, Nat.add(sold, was)), Nat.add(Nat.add(Fs.count_of(bs), Fs.count_of(bc)), _)))
  h

def ride_in(+ra: +List<Ta.Page>, +sp: U32, +x: Li.Pos, +low: U32, +nap: Nat, +e: Nat, h: Fr.Known(ra, sp, x, low, nap, e)) -> Ro.Riding(ra, x, low, nap, 15n):
  (r, f) = h
  r

def ticked(+b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +hh: Nat, +xx: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +x: Li.Pos, +low: U32, +nap: Nat, +b5: Li.Pos, +l5: U32, +n5: Nat, +b8: Li.Pos, +l8: U32, +n8: Nat, +nb: Nat, +sold: Nat, +w0: Nat, +j0: Nat, +y0: Nat, +q0: Nat, +w1: Nat, +j1: Nat, +y1: Nat, +q1: Nat, +w2: Nat, +j2: Nat, +y2: Nat, +q2: Nat, +d: Nat, +e: Nat, +v: Nat, +qs: Nat, +qc: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +u7: Nat, +u8: Nat, +f: Nat, +done: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), +z4_: T.Le(z, 4n), +hx: T.Le(xx, Nat.mul(3n, k)), +g40: T.Le(g, Nat.mul(40n, k)), +owe: T.Le(Nat.add(g, xx), Nat.add(hh, Nat.mul(40n, Nat.mul(M.ones(b), k)))), +cool: Cool(warm, d), +ord: Or.Ord(f, done, Nil{}, u0, u1, u2, u4, u5, u7, u8, n5, nap, n8), k0: Fs.Mok(t, u0, h0, o0, F.Mill{a0, p0, t0}, Fs.Run{w0, j0, y0, q0}), k1: Fs.Mok(t, u1, h1, o1, F.Mill{a1, p1, t1}, Fs.Run{w1, j1, y1, q1}), k2: Fs.Mok(t, u2, h2, o2, F.Mill{a2, p2, t2}, Fs.Run{w2, j2, y2, q2}),
  ss: Fs.Sand(rb, z, ks, w0, w1, qs, u0, u1, u8, F.Band{b8, l8, n8}), dk: Fs.Dock5(F.Band{b5, l5, n5}, s2, qc, w2, u2, u5), sc: Fs.Scrap(ra, sp, t, B.warm_of(tk0), k, g, l, base, a0, a1, a2, w0, w1, w2, Bk.sum3(u0, u1, u2), Bk.sum3(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2)), d, e, v, u4, u7, F.Band{x, low, nap}, lf), su: Fs.Sum(was, sold, Bk.sum3(q0, q1, q2), F.Band{b8, l8, n8}, F.Band{b5, l5, n5}, ks), zs: M.Both({0n == u0 : Nat}, M.Both({0n == u1 : Nat}, M.Both({0n == u2 : Nat}, M.Both({0n == u4 : Nat}, M.Both({0n == u5 : Nat}, M.Both({0n == u7 : Nat}, {0n == u8 : Nat}))))))) -> Dusk(t, sp, s2, c0, c1, c2, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), p0, p1, p2, B.later(clock), G.tick(G.Plant{F.parts(t, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, G.State{F.cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{x, low, nap}, F.Band{b8, l8, n8}, nb), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  (+known, (+timed, (+dry, (cold, (pool, dn))))) = sc
  (+z0, (+z1, (+z2, (+z4, (+z5, (+z7, z8_)))))) = zs
  +z8 = {z8_ : {0n == u8 : Nat}}
  %day_cells(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, ks, fs, lf, F.Band{b5, l5, n5}, F.Band{x, low, nap}, F.Band{b8, l8, n8}, nb, eve(Nat.is_eq(n8, 60n), qs)) : Dusk(t, sp, s2, c0, c1, c2, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), p0, p1, p2, B.later(clock), G.tick(G.Plant{F.parts(t, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, G.State{_, List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}))
  after_feed(t, sp, s2, c0, c1, c2, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), a0, p0, t0, a1, p1, t1, a2, p2, t2, Pa.day(ks, eve(Nat.is_eq(n8, 60n), qs)), fs, lf, b5, l5, n5, b8, l8, n8, nb, w0, j0, q0, w1, j1, q1, w2, j2, q2, Nat.add(d, xx), e, v, eve(Nat.is_eq(n8, 60n), qs), qc, B.later(clock), fast, ok, slow, same, ca, cb, beat,
    day_mok(t, u0, h0, o0, a0, p0, t0, w0, j0, y0, q0, k0), day_mok(t, u1, h1, o1, a1, p1, t1, w1, j1, y1, q1, k1), day_mok(t, u2, h2, o2, a2, p2, t2, w2, j2, y2, q2, k2),
    day_sand(rb, cb, z, z4_, ks, w0, w1, qs, u0, u1, u8, b8, l8, n8, z0, z1, z8, ss), day_dock(b5, l5, n5, s2, qc, w2, u2, u5, z2, z5, dk), timed, day_cold(warm, k, d, xx, hx, cool),
    S.done_day(k, base, Bk.sum3(Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2)), d, xx, dn), day_sum(ks, eve(Nat.is_eq(n8, 60n), qs), was, sold, Bk.sum3(q0, q1, q2), F.Band{b8, l8, n8}, F.Band{b5, l5, n5}, su), Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, Pa.day(ks, eve(Nat.is_eq(n8, 60n), qs)), fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, List.reverse.go(&2, Nat, done, Nil{})),
    G.fill.go(6n, F.parts(t, sp, s2, c0, c1, c2), B.tick_of(B.later(clock), warm), Some{7n}, Game.South{}, 9n, 1n, 1n, G.Fill{Nat.add(M.ones(b), l), 0n, Fd.full_of(F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, Pa.day(ks, eve(Nat.is_eq(n8, 60n), qs)), fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, x, low, nap, List.reverse.go(&2, Nat, done, Nil{}))}),
    Fd.feeds(t, s2, c0, c1, c2, B.tick_of(B.later(clock), warm), F.Mill{a0, p0, t0}, F.Mill{a1, p1, t1}, F.Mill{a2, p2, t2}, Pa.day(ks, eve(Nat.is_eq(n8, 60n), qs)), fs, lf, F.Band{b5, l5, n5}, F.Band{b8, l8, n8}, nb, ra, sp, k, hh, Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), Nat.add(d, xx), v, e, n5, n8, Nat.add(M.ones(b), l), x, low, nap, List.reverse.go(&2, Nat, done, Nil{}), O.awake(nap), fast, ok,
      (On.morning(f, done, u0, u1, u2, u4, u5, u7, u8, n5, nap, n8, ord), (Or.both_one(Nat.is_eq(nap, 60n)), (known,
        day_pool(k, g, l, Bk.mode(a0, a1, a2), Bk.rest(a0, a1, a2, w0, w1, w2), d, e, v, ra, x, low, nap, M.ones(b), hh, xx, hx, g40, owe, Bk.sum3(u0, u1, u2), u4, u7, none_three(u0, u1, u2, z0, z1, z2), z4, z7, ride_in(ra, sp, x, low, nap, e, known), dry, pool))))))

def d_of(zz: Fs.Gh) -> Nat:
  match zz:
    case Fs.Gh{+r0, +r1, +r2, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      d

# The evening of the next tick after a state s.
def Next(s: Fs.St, zz: Fs.Gh, +b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +hh: Nat, +xx: Nat, +r: G.After) -> Type:
  match s zz:
    case Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, +ks, +fs, +lf, F.Band{+b5, +l5, +n5}, F.Band{+x, +low, +nap}, F.Band{+b8, +l8, +n8}, +nb, +sold} Fs.Gh{Fs.Run{+w0, +j0, +y0, +q0}, Fs.Run{+w1, +j1, +y1, +q1}, Fs.Run{+w2, +j2, +y2, +q2}, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8}:
      Dusk(t, sp, s2, c0, c1, c2, B.tick_of(B.later(clock), warm), ra, rb, k, hh, Nat.add(base, xx), Nat.add(sold, was), Pa.ahead(z), Nat.add(y0, h0), Nat.add(y1, h1), Nat.add(y2, h2), p0, p1, p2, B.later(clock), r)

# g: what is owed before the tick, hh: after it, unless the inlet is full then. xx: what the tick asks for.
# What was known in the evening of a tick is known in the evening of the next.
def tick_ok(zz: Fs.Gh, s: Fs.St, +b: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk0: B.Tick, +ra: +List<Ta.Page>, +rb: +List<Ta.Page>, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +z: Nat, +h0: Nat, +h1: Nat, +h2: Nat, +o0: U32, +o1: U32, +o2: U32, +hh: Nat, +xx: Nat, +f: Nat, +done: +List<Nat>, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +slow: Mb.Road(rb, s2, 35n, 12n), +same: {18790482 == s2 : U32}, +ca: Ro.Clear(ra), +cb: Ro.Clear(rb), +beat: Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), +z4_: T.Le(z, 4n), +hx: T.Le(xx, Nat.mul(3n, k)), +g40: T.Le(g, Nat.mul(40n, k)), +owe: T.Le(Nat.add(g, xx), Nat.add(hh, Nat.mul(40n, Nat.mul(M.ones(b), k)))), cool: Cool(warm, d_of(zz)), good: Fs.Good(t, sp, s2, c0, c1, c2, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, f, s, zz, Nil{}, done)) -> Next(s, zz, b, clock, warm, gauge, t, sp, s2, c0, c1, c2, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, hh, xx, G.tick(G.Plant{F.parts(t, sp, s2, c0, c1, c2), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, state_of(s, done, l, clock, warm))):
  match zz s:
    case Fs.Gh{Fs.Run{+w0, +j0, +y0, +q0}, Fs.Run{+w1, +j1, +y1, +q1}, Fs.Run{+w2, +j2, +y2, +q2}, +d, +e, +v, +qs, +qc, +u0, +u1, +u2, +u4, +u5, +u7, +u8} Fs.St{F.Mill{+a0, +p0, +t0}, F.Mill{+a1, +p1, +t1}, F.Mill{+a2, +p2, +t2}, +ks, +fs, +lf, F.Band{+b5, +l5, +n5}, F.Band{+x, +low, +nap}, F.Band{+b8, +l8, +n8}, +nb, +sold}:
      (+ord, (k0, (k1, (k2, (ss, (dk, (sc, su))))))) = good
      ticked(b, clock, warm, gauge, t, sp, s2, c0, c1, c2, tk0, ra, rb, k, g, l, base, was, z, h0, h1, h2, o0, o1, o2, hh, xx, a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, fs, lf, x, low, nap, b5, l5, n5, b8, l8, n8, nb, sold, w0, j0, y0, q0, w1, j1, y1, q1, w2, j2, y2, q2, d, e, v, qs, qc, u0, u1, u2, u4, u5, u7, u8, f, done, fast, ok, slow, same, ca, cb, beat, z4_, hx, g40, owe, cool, ord, k0, k1, k2, ss, dk, sc, su, On.all_done(f, done, u0, u1, u2, u4, u5, u7, u8, n5, nap, n8, ord))
