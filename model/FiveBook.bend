import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveCook.bend as Ck
import ./FiveEightGo.bend as G8
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveGive.bend as Fg
import ./FiveKay.bend as Co
import ./FiveLink.bend as Lk
import ./FiveMoves.bend as Fm
import ./FiveOven.bend as Ov
import ./FiveQuiet.bend as Qu
import ./FiveSeam.bend as Se
import ./FiveShip.bend as Sh
import ./FiveSixGo.bend as G
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The work and the silicon of a tick, from the record of its visits: each smelter
# works once or not at all, its dial shows it, and the silicon that leaves or
# stays holds all the work. Written by explore/three/gen/book5.py.

# p: the dials, n: the steps left of the five crafts, s: all silicon, sold too.
type Till is Data:
  Till{pa: U32, pr: U32, ph: U32, pl: U32, pe: U32, n: Nat, s: Nat}

def many(+s: F.Strip) -> Nat:
  Dr.many(F.s_due(s))

def lefts(+a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat) -> Nat:
  Nat.add(a, Nat.add(r, Nat.add(h, Nat.add(l, e))))

def goods(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat) -> Nat:
  Nat.add(x, Nat.add(Nat.add(a, Nat.add(r, Nat.add(h, Nat.add(l, e)))), Nat.add(c, Nat.add(j, i))))

def till_of(c: Ff.Core, +sold: Nat) -> Till:
  match c:
    case Ff.Core{ma, mr, mh, ml, me, la, lr, lh, ll, le, pa, pr, ph, pl, pe, sc, sj, si, sk, n1, n2, u, v, ys}:
      Till{pa, pr, ph, pl, pe, lefts(la, lr, lh, ll, le), goods(sold, ma, mr, mh, ml, me, many(sc), many(sj), many(si))}

def till(+z: F.Z) -> Till:
  till_of(Ff.core(z), F.z_sold(z))

def dial(w: F.Who, t: Till) -> U32:
  match w t:
    case F.A{} Till{pa, pr, ph, pl, pe, n, s}:
      pa
    case F.R{} Till{pa, pr, ph, pl, pe, n, s}:
      pr
    case F.H{} Till{pa, pr, ph, pl, pe, n, s}:
      ph
    case F.L{} Till{pa, pr, ph, pl, pe, n, s}:
      pl
    case F.E{} Till{pa, pr, ph, pl, pe, n, s}:
      pe

def t_n(t: Till) -> Nat:
  match t:
    case Till{pa, pr, ph, pl, pe, n, s}:
      n

def t_s(t: Till) -> Nat:
  match t:
    case Till{pa, pr, ph, pl, pe, n, s}:
      s

def same(+x: F.Z, +y: F.Z, +e: {Ff.core(x) == Ff.core(y) : Ff.Core}, +f: {F.z_sold(x) == F.z_sold(y) : Nat}) -> {till(x) == till(y) : Till}:
  %e : {till_of(Ff.core(x), F.z_sold(x)) == till_of(_, F.z_sold(y)) : Till}
  %f : {till_of(Ff.core(x), F.z_sold(x)) == till_of(Ff.core(x), _) : Till}
  {==}

# ---- Coal and sand that move sell nothing ----

def sold_put(w: F.Who, +x: F.Pot, +z: F.Z) -> {F.z_sold(F.set_pot(w, x, z)) == F.z_sold(z) : Nat}:
  match w:
    case F.A{}:
      {==}
    case F.R{}:
      {==}
    case F.H{}:
      {==}
    case F.L{}:
      {==}
    case F.E{}:
      {==}

def sold_either(b: Bool, +x: F.Z, +y: F.Z, +n: Nat, +e: {F.z_sold(x) == n : Nat}, +f: {F.z_sold(y) == n : Nat}) -> {F.z_sold(Fg.either(b, x, y)) == n : Nat}:
  match b:
    case True{}:
      e
    case False{}:
      f

def sold_fed(+o: En.Ore, +w: F.Who, +z: F.Z) -> {F.z_sold(Fg.fed(o, w, z)) == F.z_sold(z) : Nat}:
  sold_put(w, Fg.more(o, F.pot(w, z)), z)

def sold_shift(+o: En.Ore, +to: F.Who, +from: F.Who, +z: F.Z) -> {F.z_sold(G.shift(o, to, from, z)) == F.z_sold(z) : Nat}:
  Equal.trans(Nat, F.z_sold(G.shift(o, to, from, z)), F.z_sold(Fg.fed(o, to, z)), F.z_sold(z), sold_put(from, G.drop(o, F.pot(from, z)), Fg.fed(o, to, z)), sold_fed(o, to, z))

def sold_pour(n: Nat, +z: F.Z) -> {F.z_sold(Co.pour(n, z)) == F.z_sold(z) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.trans(Nat, F.z_sold(Co.one_coal(Co.pour(m, z))), F.z_sold(Co.pour(m, z)), F.z_sold(z),
        sold_either(Fg.room(En.Coal{}, F.L{}, Co.pour(m, z)), Fg.fed(En.Coal{}, F.L{}, Co.pour(m, z)), Fg.fed(En.Coal{}, F.H{}, Co.pour(m, z)), F.z_sold(Co.pour(m, z)), sold_fed(En.Coal{}, F.L{}, Co.pour(m, z)), sold_fed(En.Coal{}, F.H{}, Co.pour(m, z))), sold_pour(m, z))

def sold_eats(x: En5.Went, +z: F.Z) -> {F.z_sold(En5.eats(x, z)) == F.z_sold(z) : Nat}:
  match x:
    case En5.Kept{}:
      {==}
    case En5.East{}:
      sold_fed(En.Sand{}, F.E{}, z)
    case En5.Gate{}:
      sold_either(Fg.room(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.L{}, z), F.z_sold(z), sold_fed(En.Sand{}, F.H{}, z), sold_fed(En.Sand{}, F.L{}, z))

def sold_filled(b: Bool, +z: F.Z) -> {F.z_sold(Lk.filled(b, z)) == F.z_sold(z) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def sold_moved(+o: En.Ore, x: G.Way6, +z: F.Z) -> {F.z_sold(G.moved(o, x, z)) == F.z_sold(z) : Nat}:
  match x:
    case G.Keep{}:
      {==}
    case G.AR{}:
      sold_shift(o, F.A{}, F.R{}, z)
    case G.AH{}:
      sold_shift(o, F.A{}, F.H{}, z)
    case G.RH{}:
      sold_shift(o, F.R{}, F.H{}, z)
    case G.HR{}:
      sold_shift(o, F.H{}, F.R{}, z)

def sold_moved8(+o: En.Ore, x: G8.Way8, +z: F.Z) -> {F.z_sold(G8.moved8(o, x, z)) == F.z_sold(z) : Nat}:
  match x:
    case G8.Stay{}:
      {==}
    case G8.Go{+p, +q}:
      sold_shift(o, G8.who(p), G8.who(q), z)

# ---- Any visit but a smelter's leaves the till as it is ----


def ship_c(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +y: Nat, +m: Nat, +q: {Nat.add(y, m) == Nat.add(x, c) : Nat}) -> {goods(y, a, r, h, l, e, m, j, i) == goods(x, a, r, h, l, e, c, j, i) : Nat}:
  A.le_antisym(goods(y, a, r, h, l, e, m, j, i), goods(x, a, r, h, l, e, c, j, i), T.lin(T.Claim{T.Plus{T.V{9n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{10n}, T.Plus{T.V{7n}, T.V{8n}}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.Plus{T.V{0n}, T.V{6n}}}], [x, a, r, h, l, e, c, j, i, y, m], (A.le_of_eq(Nat.add(y, m), Nat.add(x, c), q), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}, T.Plus{T.V{9n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{10n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.Plus{T.V{9n}, T.V{10n}}}], [x, a, r, h, l, e, c, j, i, y, m], (A.le_of_eq(Nat.add(x, c), Nat.add(y, m), Equal.sym(Nat, Nat.add(y, m), Nat.add(x, c), q)), Unit{}), {==}))

def ship_j(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +y: Nat, +m: Nat, +q: {Nat.add(y, m) == Nat.add(x, j) : Nat}) -> {goods(y, a, r, h, l, e, c, m, i) == goods(x, a, r, h, l, e, c, j, i) : Nat}:
  A.le_antisym(goods(y, a, r, h, l, e, c, m, i), goods(x, a, r, h, l, e, c, j, i), T.lin(T.Claim{T.Plus{T.V{9n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{10n}, T.V{8n}}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.Plus{T.V{0n}, T.V{7n}}}], [x, a, r, h, l, e, c, j, i, y, m], (A.le_of_eq(Nat.add(y, m), Nat.add(x, j), q), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}, T.Plus{T.V{9n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{10n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{7n}}, T.Plus{T.V{9n}, T.V{10n}}}], [x, a, r, h, l, e, c, j, i, y, m], (A.le_of_eq(Nat.add(x, j), Nat.add(y, m), Equal.sym(Nat, Nat.add(y, m), Nat.add(x, j), q)), Unit{}), {==}))

def ship_i(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +y: Nat, +m: Nat, +q: {Nat.add(y, m) == Nat.add(x, i) : Nat}) -> {goods(y, a, r, h, l, e, c, j, m) == goods(x, a, r, h, l, e, c, j, i) : Nat}:
  A.le_antisym(goods(y, a, r, h, l, e, c, j, m), goods(x, a, r, h, l, e, c, j, i), T.lin(T.Claim{T.Plus{T.V{9n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{10n}}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.Plus{T.V{0n}, T.V{8n}}}], [x, a, r, h, l, e, c, j, i, y, m], (A.le_of_eq(Nat.add(y, m), Nat.add(x, i), q), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}, T.Plus{T.V{9n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{10n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{8n}}, T.Plus{T.V{9n}, T.V{10n}}}], [x, a, r, h, l, e, c, j, i, y, m], (A.le_of_eq(Nat.add(x, i), Nat.add(y, m), Equal.sym(Nat, Nat.add(y, m), Nat.add(x, i), q)), Unit{}), {==}))

def carry(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +m: Nat, +q: {h == 1n+m : Nat}) -> {goods(x, a, r, m, l, e, c, 1n+j, i) == goods(x, a, r, h, l, e, c, j, i) : Nat}:
  A.le_antisym(goods(x, a, r, m, l, e, c, 1n+j, i), goods(x, a, r, h, l, e, c, j, i), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{9n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.V{8n}}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{9n}}, T.V{3n}}], [x, a, r, h, l, e, c, j, i, m], (A.le_of_eq(1n+m, h, Equal.sym(Nat, h, 1n+m, q)), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{9n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.V{8n}}}}}}, [T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{9n}}}], [x, a, r, h, l, e, c, j, i, m], (A.le_of_eq(h, 1n+m, q), Unit{}), {==}))

def sub_one(+a: Nat, h: T.Le(1n, a)) -> {a == 1n+Nat.sub(a, 1n) : Nat}:
  Equal.sym(Nat, 1n+Nat.sub(a, 1n), a, A.add_sub_of_le(1n, a, h))

def at_still(ev: Ff.Ev) -> Bool:
  match ev:
    case Ff.Cook{a, b}:
      False{}
    case c:
      True{}

def roll_same(w: Sh.Ship, +e: Ff.Env, +y: F.Z, +s: F.Strip, +sd: Nat, +q: {Nat.add(sd, many(s)) == Nat.add(F.z_sold(y), many(Sh.strip(w, y))) : Nat}) -> {till(Sh.after(w, y, s, sd)) == till(y) : Till}:
  match w:
    case Sh.Cee{}:
      %Equal.sym(Nat, goods(sd, F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(s), many(F.z_j(y)), many(F.z_i(y))), goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y))), ship_c(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y)), sd, many(s), q)) : {Till{F.p_prog(F.z_a(y)), F.p_prog(F.z_r(y)), F.p_prog(F.z_h(y)), F.p_prog(F.z_l(y)), F.p_prog(F.z_e(y)), lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y))), _} == till(y) : Till}
      {==}
    case Sh.Jay{}:
      %Equal.sym(Nat, goods(sd, F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(s), many(F.z_i(y))), goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y))), ship_j(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y)), sd, many(s), q)) : {Till{F.p_prog(F.z_a(y)), F.p_prog(F.z_r(y)), F.p_prog(F.z_h(y)), F.p_prog(F.z_l(y)), F.p_prog(F.z_e(y)), lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y))), _} == till(y) : Till}
      {==}
    case Sh.Eye{}:
      %Equal.sym(Nat, goods(sd, F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(s)), goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y))), ship_i(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y)), sd, many(s), q)) : {Till{F.p_prog(F.z_a(y)), F.p_prog(F.z_r(y)), F.p_prog(F.z_h(y)), F.p_prog(F.z_l(y)), F.p_prog(F.z_e(y)), lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y))), _} == till(y) : Till}
      {==}

def six_same(+e: Ff.Env, +m: F.Arm, +y: F.Z, u: Ff.Lift6, does: Ff.Does6(e, y, m, u)) -> {till(Ff.after(e, Ff.Six{m, u}, y)) == till(y) : Till}:
  match u:
    case Ff.Wait6{}:
      {==}
    case Ff.Idle6{}:
      {==}
    case Ff.Ore6{+o, +x}:
      same(G.moved(o, x, y), y, Ff.core_moved(o, x, y), sold_moved(o, x, y))
    case Ff.Sil6{+next, +gg}:
      (a, (b, (c, (d, (+some, more))))) = does
      %Equal.sym(Nat, many(Fm.fuller(Fm.X{}, F.z_j(y), next)), 1n+many(F.z_j(y)), more) : {Till{F.p_prog(F.z_a(y)), F.p_prog(F.z_r(y)), F.p_prog(F.z_h(y)), F.p_prog(F.z_l(y)), F.p_prog(F.z_e(y)), lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y))), goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), Nat.sub(F.p_made(F.z_h(y)), 1n), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), _, many(F.z_i(y)))} == till(y) : Till}
      %Equal.sym(Nat, goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), Nat.sub(F.p_made(F.z_h(y)), 1n), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), 1n+many(F.z_j(y)), many(F.z_i(y))), goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y))), carry(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), many(F.z_c(y)), many(F.z_j(y)), many(F.z_i(y)), Nat.sub(F.p_made(F.z_h(y)), 1n), sub_one(F.p_made(F.z_h(y)), some))) : {Till{F.p_prog(F.z_a(y)), F.p_prog(F.z_r(y)), F.p_prog(F.z_h(y)), F.p_prog(F.z_l(y)), F.p_prog(F.z_e(y)), lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y))), _} == till(y) : Till}
      {==}

def eight_same(+e: Ff.Env, +m: F.Arm, +y: F.Z, u: Ff.Lift8) -> {till(Ff.after(e, Ff.Eight{m, u}, y)) == till(y) : Till}:
  match u:
    case Ff.Wait8{}:
      {==}
    case Ff.Idle8{}:
      {==}
    case Ff.Ore8{+o, +x}:
      same(G8.moved8(o, x, y), y, Ff.core_moved8(o, x, y), sold_moved8(o, x, y))

def bare_same(w: Qu.Bare, +y: F.Z) -> {till(Qu.after(w, y)) == till(y) : Till}:
  match w:
    case Qu.B17{}:
      {==}
    case Qu.B18{}:
      {==}

def quiet(+e: Ff.Env, ev: Ff.Ev, +y: F.Z, +n: {at_still(ev) == True{} : Bool}, does: Ff.Does(e, ev, y)) -> {till(Ff.after(e, ev, y)) == till(y) : Till}:
  match ev:
    case Ff.Cook{+w, +o}:
      Empty.absurd({till(Ff.after(e, Ff.Cook{w, o}, y)) == till(y) : Till}, A.false_true(n))
    case Ff.Coal{+s, +g}:
      same(Co.pour(g, y), y, Ff.core_pour(g, y), sold_pour(g, y))
    case Ff.Roll{+w, +s, +sd}:
      roll_same(w, e, y, s, sd, does)
    case Ff.End{}:
      same(En5.eats(En5.goes(Ff.e_l(e), y), y), y, Ff.core_eats(En5.goes(Ff.e_l(e), y), y), sold_eats(En5.goes(Ff.e_l(e), y), y))
    case Ff.Link{}:
      same(Lk.filled(Lk.sends(Ff.e_b(e), y), y), y, Ff.core_filled(Lk.sends(Ff.e_b(e), y), y), sold_filled(Lk.sends(Ff.e_b(e), y), y))
    case Ff.Six{+m, +u}:
      six_same(e, m, y, u, does)
    case Ff.Eight{+m, +u}:
      eight_same(e, m, y, u)
    case Ff.Bare{+w}:
      bare_same(w, y)
    case Ff.Outlet{+w}:
      {==}
