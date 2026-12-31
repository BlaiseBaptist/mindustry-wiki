import Base
import ./Arith.bend as A
import ./AutoCaps.bend as Ca
import ./AutoCount.bend as Co
import ./AutoFire.bend as Fi
import ./AutoFlow.bend as Fw
import ./AutoFull.bend as Fl
import ./AutoGoes.bend as Go
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoRun.bend as Ru
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTall.bend as Tl
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# When a smelter lacks an item, and when a line is stuck: what that says about the sums.

# What a smelter that lacks the item holds at most.
def short(item: M.Item) -> Nat:
  Nat.sub(Sp.need(item), 1n)

# Checked of a print: with one smelter short the line and the smelters hold less than brim.
def room_ok(+p: Pl.Plan, +item: M.Item) -> Bool:
  Nat.is_le(1n+Nat.add(Ca.caps(Pl.p_kinds(p), item), Nat.add(Nat.mul(short(item), Sp.worth(item)), 40n)), Nat.add(Pl.brim(Pl.p_k(p), item, Pl.by_link(p, item)), Nat.add(Nat.mul(10n, Sp.worth(item)), 40n)))

def short_num(+m: Nat, +s: Nat, +caps: Nat, +n: Nat, +b: Nat, +c: Nat, +v: Nat, +one: T.Le(1n, m), +h: T.Le(Nat.add(s, Nat.mul(m, c)), Nat.add(Nat.mul(m, caps), v)), +hv: T.Le(v, Nat.mul(m, n)), +ok: T.Le(1n+Nat.add(caps, n), Nat.add(b, c))) -> T.Le(1n+s, Nat.mul(m, b)):
  +u = {(%A.mul_add(m, b, c) : T.Le(Nat.mul(m, 1n+Nat.add(caps, n)), _)
    A.mul_le_mul_l(m, 1n+Nat.add(caps, n), Nat.add(b, c), ok)) : T.Le(Nat.mul(m, 1n+Nat.add(caps, n)), Nat.add(Nat.mul(m, b), Nat.mul(m, c)))}
  +z = {(%A.mul_succ(m, Nat.add(caps, n)) : T.Le(_, Nat.add(Nat.mul(m, b), Nat.mul(m, c)))
    u) : T.Le(Nat.add(m, Nat.mul(m, Nat.add(caps, n))), Nat.add(Nat.mul(m, b), Nat.mul(m, c)))}
  +y = {(%A.mul_add(m, caps, n) : T.Le(Nat.add(m, _), Nat.add(Nat.mul(m, b), Nat.mul(m, c)))
    z) : T.Le(Nat.add(m, Nat.add(Nat.mul(m, caps), Nat.mul(m, n))), Nat.add(Nat.mul(m, b), Nat.mul(m, c)))}
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{5n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.V{2n}, T.V{3n}}}],
    [m, s, Nat.mul(m, b), Nat.mul(m, c), Nat.mul(m, caps), Nat.mul(m, n), v], (one, (h, (hv, (y, Unit{})))), {==})

def craft_of(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, h: Sp.Fit(r, p, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}, c, c0)) -> Cr.Craft(Sp.r_t(r), rest, Sp.clock_of(c)):
  (ep, h1) = h
  (ec, h2) = h1
  (tens, h3) = h2
  (cr, h4) = h3
  cr

law starve_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +item: M.Item
  for +fresh: Bool
  for +did: Bool
  for +o: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +st: Pu.Stand(e, v, xs, w)
  for +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}
  for +lack: T.Le(Ta.amount(item, coal, sand), short(item))
  for +one: T.Le(1n, Sp.r_m(S.h_r(e)))
  for +ok: M.Yes(room_ok(S.h_p(e), item))
  T.Le(1n+Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Nat.mul(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, Pl.by_link(S.h_p(e), item))))

def starve_go(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +fresh: Bool, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +st: Pu.Stand(e, v, xs, w), +lack: T.Le(Ta.amount(item, coal, sand), short(item)), +one: T.Le(1n, Sp.r_m(S.h_r(e))), +ok: M.Yes(room_ok(S.h_p(e), item)),
  +la: Ca.Lacks(Sp.r_m(S.h_r(e)), item, xs, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}), fo: Sp.Found(S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) ->
    T.Le(1n+Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Nat.mul(Sp.r_m(S.h_r(e)), Pl.brim(Pl.p_k(S.h_p(e)), item, Pl.by_link(S.h_p(e), item)))):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gl, r4) = r3
  (fit, q) = r4
  short_num(Sp.r_m(S.h_r(e)), Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Ca.caps(Pl.p_kinds(S.h_p(e)), item), Nat.add(Nat.mul(short(item), Sp.worth(item)), 40n), Pl.brim(Pl.p_k(S.h_p(e)), item, Pl.by_link(S.h_p(e), item)), Nat.add(Nat.mul(10n, Sp.worth(item)), 40n), Ta.val(Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}), one,
    (%Go.stand_kinds(e, v, xs, w, st) : T.Le(Nat.add(Ta.sum(xs, Ta.InLine{item, Sp.r_m(S.h_r(e))}), Nat.mul(Sp.r_m(S.h_r(e)), Nat.add(Nat.mul(10n, Sp.worth(item)), 40n))), Nat.add(Nat.mul(Sp.r_m(S.h_r(e)), Ca.caps(_, item)), Ta.val(Ta.InLine{item, Sp.r_m(S.h_r(e))}, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest})))
      la),
    Ca.melt_cap(Sp.r_t(S.h_r(e)), Sp.r_m(S.h_r(e)), item, fresh, did, o, g, coal, sand, made, steps, rest, short(item), Sp.clock_of(c), lack, craft_of(S.h_r(e), p, c, c0, fresh, did, o, g, coal, sand, made, steps, rest, fit)), ok)

def lacks_at(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, w: B.Work, +j: Nat, +item: M.Item, +y: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, j) == Some{y} : Maybe<&2, Sp.Spot>}, st: Pu.Stand(e, v, xs, w)) -> Ca.Lacks(Sp.r_m(S.h_r(e)), item, xs, y):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      (b, fl) = st
      Ca.sum_lack(S.h_parts(e), xs, cells, S.h_olds(e), j, S.h_r(e), Pu.before(v, todo), done, 0n, item, S.b_good(e, xs, cells, Pu.before(v, todo), done, b), y, get)

def starve_is(e, v, xs, w, j, item, fresh, did, o, g, coal, sand, made, steps, rest, st, get, lack, one, ok):
  starve_go(e, v, xs, w, j, item, fresh, did, o, g, coal, sand, made, steps, rest, st, lack, one, ok, lacks_at(e, v, xs, w, j, item, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}, get, st),
    Fi.found(e, v, xs, w, j, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}, get, st))

# ---- A stuck line ----

# mt: 10 pieces for each of the k smelters. n: items on the head, q: an item's worth, b: brim. l: the updates to wait.
def five_n(+m: Nat, +n: Nat, +w: Nat) -> {Nat.mul(m, Nat.mul(Nat.add(5n, n), w)) == Nat.add(Nat.mul(5n, Nat.mul(m, w)), Nat.mul(Nat.mul(m, w), n)) : Nat}:
  %A.mul_comm(n, Nat.mul(m, w)) : {Nat.mul(m, Nat.mul(Nat.add(5n, n), w)) == Nat.add(Nat.mul(5n, Nat.mul(m, w)), _) : Nat}
  %A.add_mul(5n, n, Nat.mul(m, w)) : {Nat.mul(m, Nat.mul(Nat.add(5n, n), w)) == _ : Nat}
  Equal.sym(Nat, Nat.mul(Nat.add(5n, n), Nat.mul(m, w)), Nat.mul(m, Nat.mul(Nat.add(5n, n), w)), Ca.eight(Nat.add(5n, n), m, w))

def full_num(+m: Nat, +k: Nat, +w: Nat, +b: Nat, +l: Nat, +n: Nat, +owed: Nat, +g: Nat, +y: Nat, +s: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +hg: T.Le(Nat.mul(5n, Nat.mul(m, w)), Nat.add(g, Nat.mul(l, owed))),
  +hs: T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, w), k), y)), Nat.add(Nat.mul(Nat.mul(m, w), n), g)), s), +ok: T.Le(Nat.add(b, Nat.mul(l, k)), Nat.add(Nat.mul(Nat.mul(10n, w), k), Nat.mul(Nat.add(5n, n), w)))) -> T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, y)), s):
  +a = {Nat.mul(Nat.mul(10n, w), k) : Nat}
  +o1 = {A.mul_le_mul_l(m, Nat.add(b, Nat.mul(l, k)), Nat.add(a, Nat.mul(Nat.add(5n, n), w)), ok) : T.Le(Nat.mul(m, Nat.add(b, Nat.mul(l, k))), Nat.mul(m, Nat.add(a, Nat.mul(Nat.add(5n, n), w))))}
  +o2 = {(%A.mul_add(m, b, Nat.mul(l, k)) : T.Le(_, Nat.mul(m, Nat.add(a, Nat.mul(Nat.add(5n, n), w))))
    o1) : T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, Nat.mul(l, k))), Nat.mul(m, Nat.add(a, Nat.mul(Nat.add(5n, n), w))))}
  +o3 = {(%A.mul_add(m, a, Nat.mul(Nat.add(5n, n), w)) : T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, Nat.mul(l, k))), _)
    o2) : T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, Nat.mul(l, k))), Nat.add(Nat.mul(m, a), Nat.mul(m, Nat.mul(Nat.add(5n, n), w))))}
  +o4 = {(%five_n(m, n, w) : T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, Nat.mul(l, k))), Nat.add(Nat.mul(m, a), _))
    o3) : T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, Nat.mul(l, k))), Nat.add(Nat.mul(m, a), Nat.add(Nat.mul(5n, Nat.mul(m, w)), Nat.mul(Nat.mul(m, w), n))))}
  +w1 = {(%Ca.eight(l, m, k) : T.Le(Nat.mul(l, owed), _)
    A.mul_le_mul_l(l, owed, Nat.mul(m, k), hw)) : T.Le(Nat.mul(l, owed), Nat.mul(m, Nat.mul(l, k)))}
  +s1 = {(%A.mul_add(m, a, y) : T.Le(Nat.add(_, Nat.add(Nat.mul(Nat.mul(m, w), n), g)), s)
    hs) : T.Le(Nat.add(Nat.add(Nat.mul(m, a), Nat.mul(m, y)), Nat.add(Nat.mul(Nat.mul(m, w), n), g)), s)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{8n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Claim{T.V{6n}, T.V{2n}}, T.Claim{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{7n}}}, T.V{8n}}],
    [Nat.mul(m, b), Nat.mul(m, y), Nat.mul(m, Nat.mul(l, k)), Nat.mul(m, a), Nat.mul(5n, Nat.mul(m, w)), Nat.mul(Nat.mul(m, w), n), Nat.mul(l, owed), g, s], (o4, (w1, (hg, (s1, Unit{})))), {==})

def line_tail(+k: Nat, +item: M.Item, +quick: Bool, +h: M.Yes(Pl.line_ok(k, item, quick))) -> M.Both(M.Yes(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item))))), M.Yes(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item)))))):
  +a = {M.right((Nat.is_le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, Sp.worth(item))) && Nat.is_le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{})), k), Nat.mul(1n, Sp.worth(item)))), Nat.is_le(Nat.mul(Nat.sub(1n+Nat.add(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.apart(quick)), Sp.room(quick, False{})), k), Nat.mul(4n, Sp.worth(item))) && (Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))) && Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item))))), h) : M.Yes(Nat.is_le(Nat.mul(Nat.sub(1n+Nat.add(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.apart(quick)), Sp.room(quick, False{})), k), Nat.mul(4n, Sp.worth(item))) && (Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))) && Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item))))))}
  +b = {M.right(Nat.is_le(Nat.mul(Nat.sub(1n+Nat.add(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.apart(quick)), Sp.room(quick, False{})), k), Nat.mul(4n, Sp.worth(item))), Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))) && Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item)))), a) : M.Yes(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))) && Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item)))))}
  (M.left(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))), Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item)))), b), M.right(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))), Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item)))), b))

def rear_as(+quick: Bool, +g: Nat, +owed: Nat, +q: Nat, +r: Nat, +r2: Nat, +e: {r == r2 : Nat}, +h: T.Le(Nat.mul(5n, q), Nat.add(g, Nat.mul(Li.wait(r, Sp.room(quick, False{})), owed)))) -> T.Le(Nat.mul(5n, q), Nat.add(g, Nat.mul(Li.wait(r2, Sp.room(quick, False{})), owed))):
  %e : T.Le(Nat.mul(5n, q), Nat.add(g, Nat.mul(Li.wait(_, Sp.room(quick, False{})), owed)))
  h

def none_left(quick: Bool, +g: Nat, +owed: Nat, +q: Nat, +h: T.Le(Nat.mul(5n, q), Nat.add(g, Nat.mul(Li.wait(0n, Sp.room(quick, False{})), owed)))) -> T.Le(Nat.mul(5n, q), g):
  match quick:
    case True{}:
      (%A.add_zero(g) : T.Le(Nat.mul(5n, q), _)
        h)
    case False{}:
      (%A.add_zero(g) : T.Le(Nat.mul(5n, q), _)
        h)

# d: where the items of the stuck head are. The credit was cut to g2 from g.
def stuck_go(d: Dr.Due, +quick: Bool, +item: M.Item, +m: Nat, +k: Nat, +owed: Nat, +g: Nat, +g2: Nat, +y: Nat, +s: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +le: T.Le(g2, g), +five: T.Le(g, Nat.mul(5n, Nat.mul(m, Sp.worth(item)))), +hg: T.Le(Nat.mul(5n, Nat.mul(m, Sp.worth(item))), Nat.add(g2, Nat.mul(Li.wait(Dr.rear(d), Sp.room(quick, False{})), owed))),
  +some: T.Le(1n, Dr.many(d)), +ja: {d == Dr.jam(d, Sp.apart(quick), Sp.whole(quick)) : Dr.Due}, +hs: T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), y)), Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), Dr.many(d)), g2)), s), +ok: M.Yes(Pl.line_ok(k, item, quick))) ->
    St.OneOf({g2 == g : Nat}, T.Le(Nat.add(Nat.mul(m, Pl.brim(k, item, False{})), Nat.mul(m, y)), s)):
  match d:
    case Dr.D0{}:
      Empty.absurd(St.OneOf({g2 == g : Nat}, T.Le(Nat.add(Nat.mul(m, Pl.brim(k, item, False{})), Nat.mul(m, y)), s)), A.false_true(some))
    case Dr.D1{+e}:
      Inl{A.le_antisym(g2, g, le, A.le_trans(g, Nat.mul(5n, Nat.mul(m, Sp.worth(item))), g2, five, none_left(quick, g2, owed, Nat.mul(m, Sp.worth(item)), rear_as(quick, g2, owed, Nat.mul(m, Sp.worth(item)), e, 0n, Equal.cong(Dr.Due, Nat, x => Dr.rear(x), Dr.D1{e}, Dr.D1{0n}, ja), hg))))}
    case Dr.D2{+e, +f}:
      Inr{full_num(m, k, Sp.worth(item), Pl.brim(k, item, False{}), Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), 2n, owed, g2, y, s, hw, rear_as(quick, g2, owed, Nat.mul(m, Sp.worth(item)), f, Sp.whole(quick), Equal.cong(Dr.Due, Nat, x => Dr.rear(x), Dr.D2{e, f}, Dr.D2{0n, Sp.whole(quick)}, ja), hg), hs,
        M.fst(M.Yes(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item))))), M.Yes(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item))))), line_tail(k, item, quick, ok)))}
    case Dr.D3{+e, +f, +h}:
      Inr{full_num(m, k, Sp.worth(item), Pl.brim(k, item, False{}), Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), 3n, owed, g2, y, s, hw, rear_as(quick, g2, owed, Nat.mul(m, Sp.worth(item)), h, Nat.add(Sp.whole(quick), Sp.apart(quick)), Equal.cong(Dr.Due, Nat, x => Dr.rear(x), Dr.D3{e, f, h}, Dr.D3{0n, Sp.whole(quick), Nat.add(Sp.whole(quick), Sp.apart(quick))}, ja), hg), hs,
        M.snd(M.Yes(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item))))), M.Yes(Nat.is_le(Nat.add(Pl.brim(k, item, False{}), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item))))), line_tail(k, item, quick, ok)))}

def same_self(item: M.Item) -> {M.same_item(item, item) == True{} : Bool}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def less_num(+g: Nat, +g2: Nat, +s: Nat, +s2: Nat, +le: T.Le(g2, g), +e: {Nat.add(g, s2) == Nat.add(g2, s) : Nat}) -> T.Le(s2, s):
  T.lin(T.Claim{T.V{3n}, T.V{2n}}, [T.Claim{T.V{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{2n}}}], [g, g2, s, s2], (le, (A.le_of_eq(Nat.add(g, s2), Nat.add(g2, s), e), Unit{})), {==})

def same_num(+g: Nat, +s: Nat, +s2: Nat, +e: {Nat.add(g, s2) == Nat.add(g, s) : Nat}) -> {s2 == s : Nat}:
  A.le_antisym(s2, s, less_num(g, g, s, s2, A.le_refl(g), e), less_num(g, g, s2, s, A.le_refl(g), Equal.sym(Nat, Nat.add(g, s2), Nat.add(g, s), e)))

def line_same(+m: Nat, +b: Nat, +g: Nat, +g2: Nat, +s: Nat, +s2: Nat, +y: Nat, +e: {Nat.add(g, s2) == Nat.add(g2, s) : Nat}, +le: T.Le(g2, g), h: St.OneOf({g2 == g : Nat}, T.Le(Nat.add(Nat.mul(m, b), Nat.mul(m, y)), s2))) -> Tl.Line(m, b, s, s2, y):
  match h:
    case Inl{+x}:
      (less_num(g, g2, s, s2, le, e), Inl{same_num(g, s, s2, (%x : {Nat.add(g, s2) == Nat.add(_, s) : Nat}
        e))})
    case Inr{x}:
      (less_num(g, g2, s, s2, le, e), Inr{x})

def head_full(+m: Nat, +zs: +List<Sp.Spot>, +i: Nat, +item: M.Item, +quick: Bool, +k: Nat, +g: Nat, +d: Dr.Due, +get: {List.get(&2, Sp.Spot, zs, i) == Some{Sp.Head{False{}, item, quick, d, g}} : Maybe<&2, Sp.Spot>}, +hk: {Ca.melts(Pl.kinds_of(zs)) == k : Nat}, +fu: Fl.Full(zs, item)) ->
    T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Ta.sum(zs, Ta.Yet{}))), Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), Dr.many(d)), g)), Ta.sum(zs, Ta.InLine{item, m})):
  %hk : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), _), Ta.sum(zs, Ta.Yet{}))), Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), Dr.many(d)), g)), Ta.sum(zs, Ta.InLine{item, m}))
  (%same_self(item) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Ca.melts(Pl.kinds_of(zs))), Ta.sum(zs, Ta.Yet{}))), Ta.when(_, Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), Dr.many(d)), g))), Ta.sum(zs, Ta.InLine{item, m}))
    Ca.full_head(zs, i, item, m, False{}, item, quick, d, g, get, fu))

# r: the numbers of the print. The head's update changed the sum from s to that of zs.
law stuck_is:
  for +r: Sp.Rule
  for +zs: +List<Sp.Spot>
  for +i: Nat
  for +item: M.Item
  for +quick: Bool
  for +k: Nat
  for +g: Nat
  for +g2: Nat
  for +d: Dr.Due
  for +s: Nat
  for +get: {List.get(&2, Sp.Spot, zs, i) == Some{Sp.Head{False{}, item, quick, d, g2}} : Maybe<&2, Sp.Spot>}
  for +hk: {Ca.melts(Pl.kinds_of(zs)) == k : Nat}
  for +hw: T.Le(Sp.r_owed(r), Nat.mul(Sp.r_m(r), k))
  for +five: T.Le(g, Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item))))
  for +ok: M.Yes(Pl.line_ok(k, item, quick))
  for +e: {Nat.add(g, Ta.sum(zs, Ta.InLine{item, Sp.r_m(r)})) == Nat.add(g2, s) : Nat}
  for credit: Ru.Credit(r, item, quick, g, g2, d, zs)
  Tl.Line(Sp.r_m(r), Pl.brim(k, item, False{}), s, Ta.sum(zs, Ta.InLine{item, Sp.r_m(r)}), Ta.sum(zs, Ta.Yet{}))

def stuck_is(r, zs, i, item, quick, k, g, g2, d, s, get, hk, hw, five, ok, e, credit):
  match credit:
    case Inl{+x}:
      line_same(Sp.r_m(r), Pl.brim(k, item, False{}), g, g2, s, Ta.sum(zs, Ta.InLine{item, Sp.r_m(r)}), Ta.sum(zs, Ta.Yet{}), e, A.le_of_eq(g2, g, x), Inl{x})
    case Inr{h}:
      (+le, h1) = h
      (hg, h2) = h1
      (some, h3) = h2
      (ja, fu) = h3
      line_same(Sp.r_m(r), Pl.brim(k, item, False{}), g, g2, s, Ta.sum(zs, Ta.InLine{item, Sp.r_m(r)}), Ta.sum(zs, Ta.Yet{}), e, le,
        stuck_go(d, quick, item, Sp.r_m(r), k, Sp.r_owed(r), g, g2, Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.InLine{item, Sp.r_m(r)}), hw, le, five, hg, some, ja, head_full(Sp.r_m(r), zs, i, item, quick, k, g2, d, get, hk, fu), ok))
