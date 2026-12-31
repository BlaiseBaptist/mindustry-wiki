import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Oc
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./SurgeFeed.bend as Fe
import ./SurgeSoft.bend as Sf
import ./Timing.bend as T

# The rounds of a feed and the item's inequality together: after the start of a
# tick a belt is as PyraIn.In says again, with what the supply still owes.
# Written by explore/surge/gen/gen_feed.py and fill.py.



# Items went onto the belt (k + 1), which now needs v visits, at most step more for each.
def item_fed(full: Bool, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, i: Su.Item(N, q, C, E, R, a, n, lag, w, 0n), +e: T.Le(E, Nat.mul(5n, q)), +z: Nat, +k: Nat, +step: Nat, +most: Nat, +v: Nat,
  +hv: T.Le(v, Nat.add(w, Nat.mul(1n+k, step))), +hm: T.Le(v, most), +sd: Cr.Side(full, z, q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q), +hS: T.Le(Nat.mul(step, N), q), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q))) -> Su.Item(N, q, C, z, R, a, Nat.add(n, 1n+k), Nat.add(lag, N), v, 1n):
  (+i1, r) = i
  (+i2, i3) = r
  +m = {(%A.add_mul(n, 1n+k, q) : T.Le(_, Nat.mul(Nat.add(n, 1n+k), q)); A.le_refl(Nat.mul(Nat.add(n, 1n+k), q))) : T.Le(Nat.add(Nat.mul(n, q), Nat.mul(1n+k, q)), Nat.mul(Nat.add(n, 1n+k), q))}
  +x = {(%A.add_mul(w, Nat.mul(1n+k, step), N) : T.Le(Nat.mul(v, N), _); A.mul_le_mul_r(v, Nat.add(w, Nat.mul(1n+k, step)), N, hv)) : T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(Nat.mul(1n+k, step), N)))}
  +y = {(%Equal.sym(Nat, Nat.mul(Nat.mul(1n+k, step), N), Nat.mul(1n+k, Nat.mul(step, N)), A.mul_assoc(1n+k, step, N)) : T.Le(_, Nat.mul(1n+k, q)); A.mul_le_mul_l(1n+k, Nat.mul(step, N), q, hS)) : T.Le(Nat.mul(Nat.mul(1n+k, step), N), Nat.mul(1n+k, q))}
  (Cr.item_fed.one(full, N, q, C, E, R, a, n, lag, z, k, i1, e, sd, hN, m),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.Plus{T.V{1n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{8n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.V{6n}}, T.Times{4n, T.V{7n}}}, T.V{9n}}}, T.Claim{T.V{9n}, T.Plus{T.V{7n}, T.V{8n}}}], [lag, N, Nat.mul(v, N), Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, q, Nat.mul(k, q), Nat.mul(Nat.mul(1n+k, step), N)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.V{6n}}, T.Times{4n, T.V{7n}}}, T.V{8n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{9n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{10n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.K{0n}}}}, T.Claim{T.Plus{T.V{10n}, T.Plus{T.V{7n}, T.V{2n}}}, T.V{4n}}, T.Claim{T.V{1n}, T.Plus{T.V{9n}, T.V{8n}}}], [lag, Nat.mul(v, N), Nat.mul(k, q), Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, q, Nat.mul(Nat.mul(1n+k, step), N), Nat.mul(w, N), Nat.mul(n, q)], (i2, (m, (x, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(lag, Nat.mul(v, N)), Nat.mul(k, q)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q)), R), C), Nat.mul(4n, q)), Nat.mul(Nat.mul(1n+k, step), N)))}, (y, Unit{})), {==}),
      A.le_trans(Nat.mul(v, N), Nat.mul(most, N), Nat.mul(5n, q), A.mul_le_mul_r(v, most, N, hm), h5)))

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
  old: In.In(rs, N, q, C, E, R, lag, a, 0n, b, low, n)) -> In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Oc.awake(n), b, low, n):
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

# Items went in.
def went_two(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +lag: Nat, +lv: Nat, +came: Bool, +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +k: Nat, +b: Li.Pos, +low: U32, +n: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +w: Nat, +ct: {Li.count(b2) == Nat.add(Li.count(b), 1n+k) : Nat}, +so: M.Yes(Li.some(b2)), kk: Sf.Two(rs, b2, low2, Nat.add(w, Nat.mul(1n+k, step)), most), +z2: {n2 == 0n : Nat},
  +ee: T.Le(E, Nat.mul(5n, q)), +sd: Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q), +hS: T.Le(Nat.mul(step, N), q), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), i: Su.Item(N, q, C, E, R, a, Li.count(b), lag, w, 0n)) ->
    In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Oc.awake(n2), b2, low2, n2):
  (+v, r1) = kk
  (+k1, r2) = r1
  (hv, hm) = r2
  %Equal.sym(Nat, n2, 0n, z2) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Oc.awake(_), b2, low2, _)
  (v, (k1, ((%Equal.sym(Nat, Li.count(b2), Nat.add(Li.count(b), 1n+k), ct) : Su.Item(N, q, C, now(lv, gn, gp, came, g, q, ew), R, a, _, Nat.add(lag, N), v, 1n); item_fed(Nat.is_le(5n, lv), N, q, C, E, R, a, Li.count(b), lag, w, i, ee, now(lv, gn, gp, came, g, q, ew), k, step, most, v, hv, hm, sd, hN, hS, h5)), dry_some(b2, low2, 0n, so, {==}))))

def In_of(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +R: Nat, +lag: Nat, +a: Nat) -> Data:
  match x:
    case Fe.Fr{+lv, count, b, low, +n, k}:
      M.Both(In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, lag, a, Oc.awake(n), b, low, n), T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)))

# THE START OF A TICK FOR ONE BELT. level: what waited before; came: an item came.
def fill_in(x: Fe.Fr, +rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +gn: Nat, +gp: Nat, +g: Nat, +q: Nat, +ew: Nat, +N: Nat, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +hN: T.Le(N, q), +hS: T.Le(Nat.mul(step, N), q), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +C: Nat, +R: Nat, +a: Nat, +lag: Nat, +level: Nat, +came: Bool, +b: Li.Pos, +low: U32, +n: Nat, +o: T.Le(Cr.acct(Fe.level_of(x), gn, gp, came, g), gp), +ee: T.Le(Cr.credit(level, g, q, ew), Nat.mul(5n, q)),
  +w: Nat, +kw: Ta.K(rs, b, low, w), +it: Su.Item(N, q, C, Cr.credit(level, g, q, ew), R, a, Li.count(b), lag, w, 0n), dr: In.Dry(b, low, n), went: Fe.Went(rs, step, w, Nat.add(M.ones(came), level), b, low, n, x)) -> In_of(x, rs, N, q, C, ew, gn, gp, g, came, R, Nat.add(lag, N), a):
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
      ((%Equal.sym(Li.Pos, b2, b, e2) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Oc.awake(n2), _, low2, n2);
        %Equal.sym(U32, low2, low, e3) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Oc.awake(n2), b, _, n2);
        %Equal.sym(Nat, n2, n, f4) : In.In(rs, N, q, C, now(lv, gn, gp, came, g, q, ew), R, Nat.add(lag, N), a, Oc.awake(_), b, low, _);
        stood(rs, speed, most, ok, iI, jI, gn, gp, g, q, ew, N, C, Cr.credit(level, g, q, ew), R, a, lag, lv, came, b, low, n, op3, ee, ez, sd, (w, (kw, (it, dr))))), ez)
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, +op) = went
      (+e1, r1) = e
      (cs, r2) = r1
      (c0, so) = cs
      (kk, e4) = r2
      +af = {Cr.after(came, gn, gp, g, q, ew, N, fq, fg, fn, level, lv, 1n+k, e1, o) : Cr.After(lv, q, ew, gn, gp, came, g, level, N, 1n+k)}
      +ez = {M.fst(T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, Nat.mul(1n+k, q)), af) : T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q))}
      +sd = {M.snd(T.Le(now(lv, gn, gp, came, g, q, ew), Nat.mul(5n, q)), Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, Nat.mul(1n+k, q)), af) : Cr.Side(Nat.is_le(5n, lv), now(lv, gn, gp, came, g, q, ew), q, Cr.credit(level, g, q, ew), N, Nat.mul(1n+k, q))}
      (went_two(rs, speed, most, ok, iI, jI, gn, gp, g, q, ew, N, C, Cr.credit(level, g, q, ew), R, a, lag, lv, came, step, sf, k, b, low, n, b2, low2, n2, w, c0, so, Sf.k_two(rs, speed, most, ok, b2, low2, Nat.add(w, Nat.mul(1n+k, step)), kk), e4, ee, sd, hN, hS, h5, it), ez)
