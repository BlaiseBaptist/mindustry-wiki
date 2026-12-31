import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./MultiDuoRounds.bend as Fe
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# The rounds of a feed and the item's inequality together: after the start of a
# tick a belt is as PyraIn.In says again, with what the supply still owes. After
# PyraFill.bend, but an item that goes in adds five visits to the belt's wait.
# Written by explore/multi/gen_duo_five.py and fill.py from explore/multi/src.


# What waits and is owed after the start of the tick.
def now(+lv: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +q: Nat, +ew: Nat) -> Nat:
  Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew)

def refused(o: Bool, t: Bool, +j: Bool, +h: {(o && t) == False{} : Bool}, +y: M.Yes(o)) -> M.No(t && j):
  match o t:
    case True{} True{}:
      Empty.absurd({j == False{} : Bool}, A.true_false(h))
    case True{} False{}:
      {==}
    case False{} t:
      Empty.absurd({(t && j) == False{} : Bool}, A.false_true(y))

def shut(full: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +lv: Nat, +b: Li.Pos, +low: U32, +w: Nat, +k: Ta.K(rs, b, low, w), +e: {Nat.is_le(5n, lv) == full : Bool}, +o: {Fe.open(lv, b, low) == False{} : Bool}) -> Cr.Shut(full, w):
  match full:
    case False{}:
      Unit{}
    case True{}:
      Ta.k_shut(rs, speed, most, True{}, ok, b, low, w, k, refused(Nat.is_le(1n, lv), Li.takes(b, low), True{}, o, A.le_trans(1n, 5n, lv, {==}, e)))

def closed(o: Bool, t: Bool, +h: {(o && t) == False{} : Bool}, +y: M.Yes(t)) -> {o == False{} : Bool}:
  match o t:
    case False{} t:
      {==}
    case True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(y))

def none_full(lv: Nat, +h: {Nat.is_le(1n, lv) == False{} : Bool}) -> {Nat.is_le(5n, lv) == False{} : Bool}:
  match lv:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd({Nat.is_le(5n, 1n+k) == False{} : Bool}, A.true_false(Equal.trans(Bool, True{}, Nat.is_le(0n, k), False{}, Equal.sym(Bool, Nat.is_le(0n, k), True{}, A.zero_le(k)), h)))


# The belt sleeps, so it is empty and nothing waits.
def slept(b: Li.Pos, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +lag: Nat, +lv: Nat, +came: Bool, +low: U32, +n: Nat, +c: {Nat.is_eq(n, 60n) == True{} : Bool}, +o: {Fe.open(lv, b, low) == False{} : Bool}, +ee: T.Le(E, Nat.mul(5n, q)), +ez: T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), +sd: Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, E, N, 0n),
  +w: Nat, +i: Su.Item(N, q, C, E, R, a, Li.count(b), lag, w, 0n), d: In.Dry(b, low, n)) -> In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, 0n, b, low, n):
  match b:
    case Li.P0{}:
      (+d1, +d2) = d
      +t = {(%Equal.sym(U32, low, M.one(), d1) : M.Yes(Li.takes(Li.P0{}, _)); {==}) : M.Yes(Li.takes(Li.P0{}, low))}
      +f = {none_full(lv, closed(Nat.is_le(1n, lv), Li.takes(Li.P0{}, low), o, t)) : {Nat.is_le(5n, lv) == False{} : Bool}}
      +s = {(%f : Cr.Side(_, now(lv, gn, gp, came, g, q, ew), q, E, N, 0n); sd) : T.Le(Nat.add(E, N), Nat.add(0n, now(lv, gn, gp, came, g, q, ew)))}
      (0n, (((Ta.Ix{0n, 0n}, ((%Equal.sym(U32, low, M.one(), d1) : M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, _)); iI), A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, jI)))), (Cr.item_slept(N, q, C, E, R, a, 0n, lag, w, i, ee, now(lv, gn, gp, came, g, q, ew), ez, s), (d1, d2))))
    case Li.P1{h0}:
      Empty.absurd(In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, 0n, Li.P1{h0}, low, n), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; c)))
    case Li.P2{h0, h1}:
      Empty.absurd(In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, 0n, Li.P2{h0, h1}, low, n), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; c)))
    case Li.P3{h0, h1, h2}:
      Empty.absurd(In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, 0n, Li.P3{h0, h1, h2}, low, n), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; c)))

# Nothing went in.
def stood.at(sl: Bool, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +lag: Nat, +lv: Nat, +came: Bool, +b: Li.Pos, +low: U32, +n: Nat, +c: {Nat.is_eq(n, 60n) == sl : Bool}, +o: {Fe.open(lv, b, low) == False{} : Bool}, +ee: T.Le(E, Nat.mul(5n, q)), +ez: T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), +sd: Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, E, N, 0n),
  old: In.In(rs, N, q, C, E, R, lag, a, 0n, b, low, n)) -> In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, M.ones(Bool.not(sl)), b, low, n):
  match sl:
    case True{}:
      (+w, r1) = old
      (+k, r2) = r1
      (+i, d) = r2
      slept(b, rs, speed, most, ok, iI, jI, gn, gp, g, q, ew, N, C, E, R, a, lag, lv, came, low, n, c, o, ee, ez, sd, w, i, d)
    case False{}:
      (+w, r1) = old
      (+k, r2) = r1
      (+i, d) = r2
      (w, (k, (Cr.item_stood(Nat.is_le(5n, lv), N, q, C, E, R, a, Li.count(b), lag, w, i, ee, now(lv, gn, gp, came, g, q, ew), ez, sd, shut(Nat.is_le(5n, lv), rs, speed, most, ok, iI, jI, lv, b, low, w, k, {==}, o)), d)))

def stood(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +lag: Nat, +lv: Nat, +came: Bool, +b: Li.Pos, +low: U32, +n: Nat, +o: {Fe.open(lv, b, low) == False{} : Bool}, +ee: T.Le(E, Nat.mul(5n, q)), +ez: T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), +sd: Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, E, N, 0n),
  old: In.In(rs, N, q, C, E, R, lag, a, 0n, b, low, n)) -> In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Or.awake(n), b, low, n):
  stood.at(Nat.is_eq(n, 60n), rs, speed, most, ok, iI, jI, gn, gp, g, q, ew, N, C, E, R, a, lag, lv, came, b, low, n, {==}, o, ee, ez, sd, old)

def dry_some(b: Li.Pos, +low: U32, +n: Nat, +s: M.Yes(Li.some(b)), +z: {n == 0n : Nat}) -> In.Dry(b, low, n):
  match b:
    case Li.P0{}:
      Empty.absurd(In.Dry(Li.P0{}, low, n), M.clash(s))
    case Li.P1{h0}:
      z
    case Li.P2{h0, h1}:
      z
    case Li.P3{h0, h1, h2}:
      z

def five_turn(+k: Nat, +N: Nat) -> T.Le(Nat.mul(Nat.mul(5n, 1n+k), N), Nat.mul(1n+k, Nat.mul(5n, N))):
  A.le_of_eq(Nat.mul(Nat.mul(5n, 1n+k), N), Nat.mul(1n+k, Nat.mul(5n, N)),
    Equal.trans(Nat, Nat.mul(Nat.mul(5n, 1n+k), N), Nat.mul(Nat.mul(1n+k, 5n), N), Nat.mul(1n+k, Nat.mul(5n, N)),
      Equal.cong(Nat, Nat, m => Nat.mul(m, N), Nat.mul(5n, 1n+k), Nat.mul(1n+k, 5n), A.mul_comm(5n, 1n+k)), A.mul_assoc(1n+k, 5n, N)))

def five_more(+k: Nat, +N: Nat, +q: Nat, +w: Nat, +v: Nat, +h: T.Le(v, Nat.add(w, Nat.mul(5n, 1n+k))), +hT: T.Le(Nat.mul(5n, N), q)) -> T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(1n+k, q))):
  +a = {A.mul_le_mul_r(v, Nat.add(w, Nat.mul(5n, 1n+k)), N, h) : T.Le(Nat.mul(v, N), Nat.mul(Nat.add(w, Nat.mul(5n, 1n+k)), N))}
  +b = {(%A.add_mul(w, Nat.mul(5n, 1n+k), N) : T.Le(Nat.mul(v, N), _); a) : T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(Nat.mul(5n, 1n+k), N)))}
  +c = {five_turn(k, N) : T.Le(Nat.mul(Nat.mul(5n, 1n+k), N), Nat.mul(1n+k, Nat.mul(5n, N)))}
  +d = {A.mul_le_mul_l(1n+k, Nat.mul(5n, N), q, hT) : T.Le(Nat.mul(1n+k, Nat.mul(5n, N)), Nat.mul(1n+k, q))}
  +x = {Nat.mul(Nat.mul(5n, 1n+k), N) : Nat}
  +y = {Nat.mul(1n+k, Nat.mul(5n, N)) : Nat}
  +z = {Nat.mul(1n+k, q) : Nat}
  +s = {Nat.mul(v, N) : Nat}
  +r = {Nat.mul(w, N) : Nat}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(v, N), Nat.mul(w, N), Nat.mul(1n+k, q), Nat.mul(Nat.mul(5n, 1n+k), N), Nat.mul(1n+k, Nat.mul(5n, N))], (b, (c, (d, Unit{}))), {==})

# The maker's inequality when k + 1 items went in and the belt needs v visits now.
def fed_five(full: Bool, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +v: Nat, +z: Nat, +k: Nat, +i: Su.Item(N, q, C, E, R, a, n, lag, w, 0n), +e: T.Le(E, Nat.mul(5n, q)), +sd: Cr.Side(full, z, q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q),
  +hv: T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(1n+k, q))), +h3: T.Le(Nat.mul(v, N), Nat.mul(5n, q))) -> Su.Item(N, q, C, z, R, a, Nat.add(n, 1n+k), Nat.add(lag, N), v, 1n):
  (+i1, r) = i
  (+i2, i3) = r
  +m = {(%A.add_mul(n, 1n+k, q) : T.Le(_, Nat.mul(Nat.add(n, 1n+k), q)); A.le_refl(Nat.mul(Nat.add(n, 1n+k), q))) : T.Le(Nat.add(Nat.mul(n, q), Nat.mul(1n+k, q)), Nat.mul(Nat.add(n, 1n+k), q))}
  (Cr.item_fed.one(full, N, q, C, E, R, a, n, lag, z, k, i1, e, sd, hN, m),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.Plus{T.V{1n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{8n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{9n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.K{0n}}}}, T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.V{4n}}, T.Claim{T.V{2n}, T.Plus{T.V{8n}, T.V{10n}}}], [lag, N, Nat.mul(v, N), Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, q, Nat.mul(w, N), Nat.mul(n, q), Nat.mul(1n+k, q)], (i2, (m, (hv, Unit{}))), {==}), h3))

# Items went in.
def went_in(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +lag: Nat, +lv: Nat, +came: Bool, +k: Nat, +b: Li.Pos, +low: U32, +n: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, ct: {Li.count(b2) == Nat.add(Li.count(b), 1n+k) : Nat}, so: M.Yes(Li.some(b2)), +w: Nat, kk: Ta.K(rs, b2, low2, Nat.add(w, Nat.mul(5n, 1n+k))), z2: {n2 == 0n : Nat},
  +ee: T.Le(E, Nat.mul(5n, q)), +sd: Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q), +hT: T.Le(Nat.mul(5n, N), q), +hM: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +i: Su.Item(N, q, C, E, R, a, Li.count(b), lag, w, 0n)) ->
    In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Or.awake(n2), b2, low2, n2):
  (+j, p) = kk
  (+at, +e) = p
  +v = {Ta.wait(rs, j) : Nat}
  +vm = {Ta.fact3(rs, speed, most, True{}, b2, low2, Ta.wait(rs, j), Ta.go_in(Ta.look(rs, j)), Ta.held_in(Ta.look(rs, j)), Ta.more_in(Ta.look(rs, j)), Ta.fine_at(rs, speed, most, True{}, ok, j, b2, low2, at)) : T.Le(v, most)}
  %Equal.sym(Nat, n2, 0n, z2) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Or.awake(_), b2, low2, _)
  (v, ((j, (at, A.le_refl(v))), ((%Equal.sym(Nat, Li.count(b2), Nat.add(Li.count(b), 1n+k), ct) : Su.Item(N, q, C, now(lv, gn, gp, came, g, q, ew), R, a, _, Nat.add(lag, N), v, 1n);
    fed_five(Nat.is_le(5n, lv), gn, gp, g, q, ew, N, C, E, R, a, Li.count(b), lag, w, v, now(lv, gn, gp, came, g, q, ew), k, i, ee, sd, hN, five_more(k, N, q, w, v, e, hT), A.le_trans(Nat.mul(v, N), Nat.mul(most, N), Nat.mul(5n, q), A.mul_le_mul_r(v, most, N, vm), hM))), dry_some(b2, low2, 0n, so, {==}))))

def In_of(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat) -> Data:
  match x:
    case Fe.Fr{+lv, count, b, low, +n, k}:
      M.Both(In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, lag, a, Or.awake(n), b, low, n), T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)))

# THE START OF A TICK FOR ONE BELT. level: what waited before; came: an item came.
def fill_in(x: Fe.Fr, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +hN: T.Le(N, q), +hT: T.Le(Nat.mul(5n, N), q), +hM: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +C: Nat, +R: Nat, +a: Nat, +lag: Nat, +level: Nat, +came: Bool, +b: Li.Pos, +low: U32, +n: Nat, +o: T.Le(Cr.acct(Fe.level_of(x), gn, gp, came, g), gp), +ee: T.Le(Cr.credit(level, g, q, ew), Nat.mul(5n, q)),
  +w: Nat, +kw: Ta.K(rs, b, low, w), +iw: Su.Item(N, q, C, Cr.credit(level, g, q, ew), R, a, Li.count(b), lag, w, 0n), +dw: In.Dry(b, low, n), went: Fe.Went(rs, w, Nat.add(M.ones(came), level), b, low, n, x)) -> In_of(x, rs, N, q, C, ew, gn, gp, g, came, R, Nat.add(lag, N), a):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, +op) = went
      (+e1, r1) = e
      (+e2, r2) = r1
      (f3, f4) = r2
      +e3 = {f3 : {low2 == low : U32}}
      +af = {Cr.after(came, gn, gp, g, q, ew, N, fq, fg, fn, level, lv, 0n, Equal.trans(Nat, Nat.add(M.ones(came), level), lv, Nat.add(lv, 0n), Equal.sym(Nat, lv, Nat.add(M.ones(came), level), e1), Equal.sym(Nat, Nat.add(lv, 0n), lv, A.add_zero(lv))), o) : Cr.After(lv, q, ew, gn, gp, came, g, level, N, 0n)}
      +ez = {M.fst(T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, 0n), af) : T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q))}
      +sd = {M.snd(T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, 0n), af) : Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, 0n)}
      +op2 = {(%e2 : {Fe.open(lv, _, low2) == False{} : Bool}; op) : {Fe.open(lv, b, low2) == False{} : Bool}}
      +op3 = {(%e3 : {Fe.open(lv, b, _) == False{} : Bool}; op2) : {Fe.open(lv, b, low) == False{} : Bool}}
      ((%Equal.sym(Li.Pos, b2, b, e2) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Or.awake(n2), _, low2, n2);
        %Equal.sym(U32, low2, low, e3) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Or.awake(n2), b, _, n2);
        %Equal.sym(Nat, n2, n, f4) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Or.awake(_), b, low, _);
        stood(rs, speed, most, ok, iI, jI, gn, gp, g, q, ew, N, C, Cr.credit(level, g, q, ew), R, a, lag, lv, came, b, low, n, op3, ee, ez, sd, (w, (kw, (iw, dw))))), ez)
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, +op) = went
      (+e1, r1) = e
      (cs, r2) = r1
      (c0, so) = cs
      (kk, e4) = r2
      +af = {Cr.after(came, gn, gp, g, q, ew, N, fq, fg, fn, level, lv, 1n+k, e1, o) : Cr.After(lv, q, ew, gn, gp, came, g, level, N, 1n+k)}
      +ez = {M.fst(T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, Nat.mul(1n+k, q)), af) : T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q))}
      +sd = {M.snd(T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, Nat.mul(1n+k, q)), af) : Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, Nat.mul(1n+k, q))}
      (went_in(rs, speed, most, ok, iI, jI, gn, gp, g, q, ew, N, C, Cr.credit(level, g, q, ew), R, a, lag, lv, came, k, b, low, n, b2, low2, n2, c0, so, w, kk, e4, ee, sd, hN, hT, hM, iw), ez)
