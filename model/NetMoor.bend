import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveLanes.bend as Fl
import ./FiveSilica.bend as Fsi
import ./FourUp.bend as U
import ./Machine.bend as M
import ./NetArm.bend as Ar
import ./NetBake.bend as Bk
import ./NetFlows.bend as Fw
import ./NetLand.bend as L
import ./NetLift.bend as Li
import ./NetPut.bend as Pu
import ./NetShip.bend as Shp
import ./NetShut.bend as Sh
import ./NetSlab.bend as Sl
import ./NetState.bend as S
import ./NetSums.bend as Su
import ./NetTie.bend as Ti
import ./Stock.bend as St
import ./Timing.bend as T

# What the visits of an outlet belt and of an unloader for silicon do to the
# silicon numbers of each group.

# ---- An outlet belt ----

def pred_of(a: Nat, b: Nat, h: St.OneOf(T.Le(1n+a, b), {a == 0n : Nat})) -> T.Le(a, A.pred(b)):
  match b h:
    case +b Inr{+e}:
      %Equal.sym(Nat, a, 0n, e) : T.Le(_, A.pred(b))
      A.zero_le(A.pred(b))
    case 0n Inl{+e}:
      Empty.absurd(T.Le(a, 0n), A.false_true(e))
    case 1n+c Inl{+e}:
      e

def rolled(+vs: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Bk.Own(ms, belt, arm), +old: Su.Small, +new: Su.Small, +g: {List.get(&2, Su.Small, vs, belt) == Some{old} : Maybe<&2, Su.Small>}, +hs: T.Le(Su.s_of(new), A.pred(Su.s_of(old))), +hv: {Su.v_of(new) == True{} : Bool}) -> Fw.Rolled(vs, Su.put(belt, new, vs), ms, belt, arm):
  (Su.owed_past(vs, ms, belt, new, Bk.own_belt(ms, belt, arm, own)), (Su.lefts_past(vs, ms, belt, new, Bk.own_belt(ms, belt, arm, own)), (Su.idle_past(vs, ms, belt, new, Bk.own_belt(ms, belt, arm, own)), (Ti.arm_past(vs, belt, new, arm, Bk.own_arm(ms, belt, arm, own)),
    (%Equal.sym(Su.Small, Su.at(Su.put(belt, new, vs), belt), new, Su.at_put(vs, belt, new, old, g)) : M.Both(T.Le(Su.s_of(_), A.pred(Su.s_of(Su.at(vs, belt)))), {Su.v_of(_) == True{} : Bool})
      %Equal.sym(Su.Small, Su.at(vs, belt), old, Su.at_get(vs, belt, old, g)) : M.Both(T.Le(Su.s_of(new), A.pred(Su.s_of(_))), {Su.v_of(new) == True{} : Bool})
      (hs, hv))))))

def rolled_at(+i: Nat, +belt: Nat, +e: {i == belt : Nat}, +vs: +List<Su.Small>, +ph: Nat, +ms: +List<Nat>, +arm: Maybe<&2, Nat>, +own: Bk.Own(ms, belt, arm), +old: Su.Small, +new: Su.Small, +g: {List.get(&2, Su.Small, vs, i) == Some{old} : Maybe<&2, Su.Small>}, +hs: T.Le(Su.s_of(new), A.pred(Su.s_of(old))), +hv: {Su.v_of(new) == True{} : Bool}, h: Su.Flows(vs, ph, Su.Group{ms, belt, arm})) -> Su.Flows(Su.put(i, new, vs), ph, Su.Group{ms, belt, arm}):
  %Equal.sym(Nat, i, belt, e) : Su.Flows(Su.put(_, new, vs), ph, Su.Group{ms, belt, arm})
  Fw.rolls(vs, Su.put(belt, new, vs), ph, ms, belt, arm, rolled(vs, ms, belt, arm, own, old, new, (%e : {List.get(&2, Su.Small, vs, _) == Some{old} : Maybe<&2, Su.Small>}
    g), hs, hv), h)

# The belt is the group's, or it has nothing to do with it.
def belt_as(b: Bool, +i: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Bool:
  match b:
    case True{}:
      True{}
    case False{}:
      Ti.out(i, ms, belt, arm)

def ship_as(b: Bool, +zs: +List<S.Spot>, +i: Nat, +x: S.Slab, +y: S.Slab, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Bk.Own(ms, belt, arm), +g: {S.get(zs, i) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}, +hs: T.Le(Sl.wait(y), A.pred(Sl.wait(x))), +hv: {S.s_seen(y) == True{} : Bool}, +e: {Nat.is_eq(i, belt) == b : Bool}, +ti: M.Yes(belt_as(b, i, ms, belt, arm)), h: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, arm})) -> Su.Flows(Su.put(i, Ti.small(S.OnSlab{y}), Ti.smalls(zs)), ph, Su.Group{ms, belt, arm}):
  match b:
    case True{}:
      rolled_at(i, belt, A.eq_of_is_eq(i, belt, e), Ti.smalls(zs), ph, ms, arm, own, Ti.small(S.OnSlab{x}), Ti.small(S.OnSlab{y}), Ti.get_small(zs, i, S.OnSlab{x}, g), hs, hv, h)
    case False{}:
      Ti.same_flows(Ti.smalls(zs), Su.put(i, Ti.small(S.OnSlab{y}), Ti.smalls(zs)), ph, ms, belt, arm, Ti.put_out(Ti.smalls(zs), i, Ti.small(S.OnSlab{y}), ms, belt, arm, ti), h)

def less(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Shp.Moves(q, x, y)) -> T.Le(Sl.wait(y), A.pred(Sl.wait(x))):
  (a, (b, (c, d))) = h
  pred_of(Sl.wait(y), Sl.wait(x), Fsi.over_less(17n, Dr.rear(S.s_due(y)), Dr.rear(S.s_due(x)), b))

def seen_now(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Shp.Moves(q, x, y)) -> {S.s_seen(y) == True{} : Bool}:
  (a, (b, (c, d))) = h
  c

def awake(+y: S.Slab, +z: Nat, h: St.OneOf(M.Both({Dr.many(S.s_due(y)) == 0n : Nat}, {S.s_nap(y) == z : Nat}), {S.s_nap(y) == 0n : Nat})) -> St.OneOf({Dr.many(S.s_due(y)) == 0n : Nat}, {S.s_nap(y) == 0n : Nat}):
  match h:
    case Inl{h}:
      (a, b) = h
      Inl{a}
    case Inr{h}:
      Inr{h}

def belted(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Shp.Moves(q, x, y)) -> Ti.Belted(q, S.OnSlab{y}):
  (a, (b, (c, d))) = h
  (a, awake(y, M.doze(Nat.is_lt(S.s_nap(x), 60n), S.s_nap(x)), d))

law ship_flows:
  for +q: Fl.Gear
  for +zs: +List<S.Spot>
  for +i: Nat
  for +x: S.Slab
  for +y: S.Slab
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for +own: Bk.Own(ms, belt, arm)
  for +ti: M.Yes(belt_as(Nat.is_eq(i, belt), i, ms, belt, arm))
  for +g: {S.get(zs, i) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}
  for +mo: Shp.Moves(q, x, y)
  for h: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, arm})
  Su.Flows(Ti.smalls(S.set(i, S.OnSlab{y}, zs)), ph, Su.Group{ms, belt, arm})

def ship_flows(q, zs, i, x, y, ph, ms, belt, arm, own, ti, g, mo, h):
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(i, S.OnSlab{y}, zs)), Su.put(i, Ti.small(S.OnSlab{y}), Ti.smalls(zs)), Ti.set_small(zs, i, S.OnSlab{y})) : Su.Flows(_, ph, Su.Group{ms, belt, arm})
  ship_as(Nat.is_eq(i, belt), zs, i, x, y, ph, ms, belt, arm, own, g, less(q, x, y, mo), seen_now(q, x, y, mo), {==}, ti, h)

def ship_lanes(+q: Fl.Gear, +zs: +List<S.Spot>, +i: Nat, +x: S.Slab, +y: S.Slab, +la: Ti.Lanes(q, zs), +mo: Shp.Moves(q, x, y)) -> Ti.Lanes(q, S.set(i, S.OnSlab{y}, zs)):
  Ti.lanes_set(q, zs, i, S.OnSlab{y}, la, belted(q, x, y, mo))

# ---- An unloader ----

# v2: the smelters and the belt after it; then its own timer.
def lifted(+vs: +List<Su.Small>, +v2: +List<Su.Small>, +i: Nat, +ms: +List<Nat>, +belt: Nat, +n: Nat, +k1: Nat, +old: Su.Small, +own: Bk.Own(ms, belt, Some{i}), +go: {List.get(&2, Su.Small, v2, i) == Some{old} : Maybe<&2, Su.Small>}, +wi: Fw.Winds(n, Su.k_of(Su.at(vs, i)), k1), +re: Fw.Rests(n, Su.k_of(Su.at(vs, i)), Su.s_of(Su.at(vs, belt)), Su.owed(v2, ms)), h: Fw.Baked(vs, v2, ms, belt, Some{i}, n)) ->
    Fw.Lifted(vs, Su.put(i, Su.Arm{k1, True{}}, v2), ms, belt, i, n):
  (+f, (+ea, (+hs, hv))) = h
  +no = {Su.not_no(L.among(i, ms), Bk.own_free(ms, belt, Some{i}, own)) : M.No(L.among(i, ms))}
  ((%Equal.sym(Nat, Su.owed(Su.put(i, Su.Arm{k1, True{}}, v2), ms), Su.owed(v2, ms), Su.owed_past(v2, ms, i, Su.Arm{k1, True{}}, no)) : Su.Falls(n, _, Su.owed(vs, ms), Su.lefts(Su.put(i, Su.Arm{k1, True{}}, v2), ms), Su.lefts(vs, ms))
      %Equal.sym(Nat, Su.lefts(Su.put(i, Su.Arm{k1, True{}}, v2), ms), Su.lefts(v2, ms), Su.lefts_past(v2, ms, i, Su.Arm{k1, True{}}, no)) : Su.Falls(n, Su.owed(v2, ms), Su.owed(vs, ms), _, Su.lefts(vs, ms))
      f),
    ((%Equal.sym(Su.Small, Su.at(Su.put(i, Su.Arm{k1, True{}}, v2), i), Su.Arm{k1, True{}}, Su.at_put(v2, i, Su.Arm{k1, True{}}, old, go)) : {Su.v_of(_) == True{} : Bool}
        {==}),
      ((%Equal.sym(Su.Small, Su.at(Su.put(i, Su.Arm{k1, True{}}, v2), belt), Su.at(v2, belt), Su.at_past(v2, i, belt, Su.Arm{k1, True{}}, Su.neq(i, belt, Su.not_no(Nat.is_eq(i, belt), Bk.own_arm(ms, belt, Some{i}, own))))) : T.Le(Su.s_of(_), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, n)))
          hs),
        ((%Equal.sym(Su.Small, Su.at(Su.put(i, Su.Arm{k1, True{}}, v2), belt), Su.at(v2, belt), Su.at_past(v2, i, belt, Su.Arm{k1, True{}}, Su.neq(i, belt, Su.not_no(Nat.is_eq(i, belt), Bk.own_arm(ms, belt, Some{i}, own))))) : {Su.v_of(_) == Su.v_of(Su.at(vs, belt)) : Bool}
            hv),
          ((%Equal.sym(Su.Small, Su.at(Su.put(i, Su.Arm{k1, True{}}, v2), i), Su.Arm{k1, True{}}, Su.at_put(v2, i, Su.Arm{k1, True{}}, old, go)) : Fw.Winds(n, Su.k_of(Su.at(vs, i)), Su.k_of(_))
              wi),
            (%Equal.sym(Nat, Su.owed(Su.put(i, Su.Arm{k1, True{}}, v2), ms), Su.owed(v2, ms), Su.owed_past(v2, ms, i, Su.Arm{k1, True{}}, no)) : Fw.Rests(n, Su.k_of(Su.at(vs, i)), Su.s_of(Su.at(vs, belt)), _)
              re))))))

def bit_top(b: Bool, +l: Nat) -> T.Le(Su.owes(Su.Pot{0n, l, b}), 15n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def bit_up(+m: Nat, +b: Bool, +e: {m == 0n : Nat}, +l: Nat) -> T.Le(Su.owes(Su.Pot{m, l, b}), 15n):
  %Equal.sym(Nat, m, 0n, e) : T.Le(Su.owes(Su.Pot{_, l, b}), 15n)
  bit_top(b, l)

def dry_add(+x: Su.Small, +o: Nat, +k: Nat, +h1: T.Le(Su.owes(x), 15n), +h2: T.Le(o, Nat.mul(15n, k))) -> T.Le(Nat.add(Su.owes(x), o), Nat.mul(15n, 1n+k)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{15n, T.Plus{T.K{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.K{15n}}, T.Claim{T.V{1n}, T.Times{15n, T.V{2n}}}], [Su.owes(x), o, k], (h1, (h2, Unit{})), {==})

# Empty smelters owe a visit each.
def dry_owes(+zs: +List<S.Spot>, ms: +List<Nat>, h: Li.Dries(zs, ms)) -> T.Le(Su.owed(Ti.smalls(zs), ms), Nat.mul(15n, M.len(ms))):
  match ms:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      ((+y, (+g, e)), more) = h
      dry_add(Su.at(Ti.smalls(zs), c), Su.owed(Ti.smalls(zs), r), M.len(r), (%Equal.sym(Su.Small, Su.at(Ti.smalls(zs), c), Ti.small(S.OnStove{y}), Su.at_get(Ti.smalls(zs), c, Ti.small(S.OnStove{y}), Ti.get_small(zs, c, S.OnStove{y}, g))) : T.Le(Su.owes(_), 15n)
        bit_up(S.v_made(y), S.v_seen(y), e, S.v_left(y))), dry_owes(zs, r, more))

def dry_all(+zs: +List<S.Spot>, +ms: +List<Nat>, +two: T.Le(M.len(ms), 2n), +h: T.Le(Su.owed(Ti.smalls(zs), ms), Nat.mul(15n, M.len(ms)))) -> T.Le(Su.owed(Ti.smalls(zs), ms), 160n):
  T.lin(T.Claim{T.V{0n}, T.K{160n}}, [T.Claim{T.V{0n}, T.Times{15n, T.V{1n}}}, T.Claim{T.Times{15n, T.V{1n}}, T.K{30n}}], [Su.owed(Ti.smalls(zs), ms), M.len(ms)], (h, (A.mul_le_mul_l(15n, M.len(ms), 2n, two), Unit{})), {==})

def k_at(+zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +si: {S.c_item(x) == M.Silicon{} : M.Item}) -> {Su.k_of(Su.at(Ti.smalls(zs), i)) == S.c_k(x) : Nat}:
  %Equal.sym(Su.Small, Su.at(Ti.smalls(zs), i), Ti.small(S.OnClaw{x}), Su.at_get(Ti.smalls(zs), i, Ti.small(S.OnClaw{x}), Ti.get_small(zs, i, S.OnClaw{x}, g))) : {Su.k_of(_) == S.c_k(x) : Nat}
  %Equal.sym(M.Item, S.c_item(x), M.Silicon{}, si) : {Su.k_of(Ti.claw_small(_, S.c_k(x), S.c_seen(x))) == S.c_k(x) : Nat}
  {==}

def arm_small(x: S.Claw, +time: U32, +last: M.Item, +qs: +List<B.Partner>, +k1: Nat, +us: +List<Nat>, +si: {S.c_item(x) == M.Silicon{} : M.Item}) -> {Ti.small(S.OnClaw{Ar.claw(x, time, last, qs, k1, us)}) == Su.Arm{k1, True{}} : Su.Small}:
  match x:
    case S.Claw{+item, time0, last0, ps0, k0, us0, seen}:
      %Equal.sym(M.Item, item, M.Silicon{}, si) : {Ti.claw_small(_, k1, True{}) == Su.Arm{k1, True{}} : Su.Small}
      {==}

# Nothing moved.
def still(+vs: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Fw.Baked(vs, vs, ms, belt, arm, 0n):
  (T.lin(T.Claim{T.Plus{T.Times{600n, T.K{0n}}, T.Plus{T.V{0n}, T.Times{15n, T.V{1n}}}}, T.Plus{T.V{0n}, T.Times{15n, T.V{1n}}}}, [], [Su.owed(vs, ms), Su.lefts(vs, ms)], Unit{}, {==}), ({==}, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, [], [Su.s_of(Su.at(vs, belt))], Unit{}, {==}), {==})))

def wind_yes(+k: Nat, +k1: Nat, +s: Nat, +o: Nat, +a: T.Le(1n, k1), +b: {k == 1n+k1 : Nat}) -> M.Both(Fw.Winds(0n, k, k1), Fw.Rests(0n, k, s, o)):
  %Equal.sym(Nat, k, 1n+k1, b) : M.Both(Fw.Winds(0n, _, k1), Fw.Rests(0n, _, s, o))
  (Inr{A.le_refl(1n+k1)}, Inl{a})

def why(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +ms: +List<Nat>, +belt: Nat, +la: Ti.Lanes(q, zs), +two: T.Le(M.len(ms), 2n), h: Either<&2, &2, Sh.Jam(zs, belt), Li.Dries(zs, ms)>) -> St.OneOf(T.Le(1n, Su.s_of(Su.at(Ti.smalls(zs), belt))), T.Le(Su.owed(Ti.smalls(zs), ms), 160n)):
  match h:
    case Inl{h}:
      Inl{Bk.jam_belt(q, fit, zs, belt, la, h)}
    case Inr{h}:
      Inr{dry_all(zs, ms, two, dry_owes(zs, ms, h))}

def wait_winds(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +ms: +List<Nat>, +belt: Nat, +k: Nat, +k1: Nat, +la: Ti.Lanes(q, zs), +two: T.Le(M.len(ms), 2n), h: Li.Waits(zs, ms, belt, k, k1)) -> M.Both(Fw.Winds(0n, k, k1), Fw.Rests(0n, k, Su.s_of(Su.at(Ti.smalls(zs), belt)), Su.owed(Ti.smalls(zs), ms))):
  match h:
    case Inl{h}:
      (+a, b) = h
      wind_yes(k, k1, Su.s_of(Su.at(Ti.smalls(zs), belt)), Su.owed(Ti.smalls(zs), ms), a, b)
    case Inr{h}:
      ((+a, b), c) = h
      (Inl{A.le_of_eq(k1, 1n, b)}, Inr{why(q, fit, zs, ms, belt, la, two, c)})

def lift_wait(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +k1: Nat, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +own: Bk.Own(ms, belt, Some{i}), +two: T.Le(M.len(ms), 2n), +la: Ti.Lanes(q, zs), +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +si: {S.c_item(x) == M.Silicon{} : M.Item}, h: M.Both(Fw.Winds(0n, S.c_k(x), k1), Fw.Rests(0n, S.c_k(x), Su.s_of(Su.at(Ti.smalls(zs), belt)), Su.owed(Ti.smalls(zs), ms))), f: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, Some{i}})) -> Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(zs)), ph, Su.Group{ms, belt, Some{i}}):
  (+wi, +re) = h
  Fw.lifts(Ti.smalls(zs), Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(zs)), ph, ms, belt, i, 0n, lifted(Ti.smalls(zs), Ti.smalls(zs), i, ms, belt, 0n, k1, Ti.small(S.OnClaw{x}), own, Ti.get_small(zs, i, S.OnClaw{x}, g),
    (%Equal.sym(Nat, Su.k_of(Su.at(Ti.smalls(zs), i)), S.c_k(x), k_at(zs, i, x, g, si)) : Fw.Winds(0n, _, k1)
      wi), (%Equal.sym(Nat, Su.k_of(Su.at(Ti.smalls(zs), i)), S.c_k(x), k_at(zs, i, x, g, si)) : Fw.Rests(0n, _, Su.s_of(Su.at(Ti.smalls(zs), belt)), Su.owed(Ti.smalls(zs), ms))
      re), still(Ti.smalls(zs), ms, belt, Some{i})), f)

# ---- One silicon goes ----

def sub_none(p: Nat) -> {Nat.sub(p, 0n) == p : Nat}:
  match p:
    case 0n:
      {==}
    case 1n+q:
      {==}

def drop_fall(m: Nat, +o: Nat, +l: Nat, +h: T.Le(1n, m)) -> Su.Falls(1n, Nat.add(Nat.mul(600n, Nat.sub(m, 1n)), o), Nat.add(Nat.mul(600n, m), o), l, l):
  match m:
    case 0n:
      Empty.absurd(Su.Falls(1n, Nat.add(Nat.mul(600n, Nat.sub(0n, 1n)), o), Nat.add(Nat.mul(600n, 0n), o), l, l), A.false_true(h))
    case 1n++p:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, sub_none(p)) : Su.Falls(1n, Nat.add(Nat.mul(600n, _), o), Nat.add(Nat.mul(600n, 1n+p), o), l, l)
      T.lin(T.Claim{T.Plus{T.Times{600n, T.K{1n}}, T.Plus{T.Plus{T.Times{600n, T.V{0n}}, T.V{1n}}, T.Times{15n, T.V{2n}}}}, T.Plus{T.Plus{T.Times{600n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Times{15n, T.V{2n}}}}, [], [p, o, l], Unit{}, {==})

def drop_as(+m: Nat, +l: Nat, b: Bool, +h: T.Le(1n, m)) -> Su.Falls(1n, Su.owes(Su.Pot{Nat.sub(m, 1n), l, b}), Su.owes(Su.Pot{m, l, b}), l, l):
  match b:
    case True{}:
      drop_fall(m, 0n, l, h)
    case False{}:
      drop_fall(m, 15n, l, h)

def drop(y: S.Stove, +h: T.Le(1n, S.v_made(y))) -> Su.Falls(1n, Su.owes(Ti.small(S.OnStove{Li.spent(y)})), Su.owes(Ti.small(S.OnStove{y})), Su.l_of(Ti.small(S.OnStove{Li.spent(y)})), Su.l_of(Ti.small(S.OnStove{y}))):
  match y:
    case S.Stove{coal, sand, +made, prog, turn, +left, +seen, did, from}:
      drop_as(made, left, seen, h)

def Sent(+zs: +List<S.Spot>, +ms: +List<Nat>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load) -> Data:
  M.Both(M.Yes(L.among(c, ms)), M.Both({S.get(zs, c) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, M.Both(T.Le(1n, S.v_made(y)), M.Both({S.get(zs, belt) == Some{S.OnSlab{z}} : Maybe<&2, S.Spot>}, M.Both(M.Yes(M.open(S.s_low(z), False{})), {M.push(S.s_load(z), M.Silicon{}, M.entry(False{})) == Some{load} : Maybe<&2, M.Load>})))))

def sent_small(+zs: +List<S.Spot>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load) -> {Ti.smalls(S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs))) == Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs))) : +List<Su.Small>}:
  Equal.trans(+List<Su.Small>, Ti.smalls(S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs))), Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Ti.smalls(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs))), Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs))), Ti.set_small(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs), c, S.OnStove{Li.spent(y)}),
    Equal.cong(+List<Su.Small>, +List<Su.Small>, u => Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), u), Ti.smalls(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs)), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs)), Ti.set_small(zs, belt, S.OnSlab{Pu.loaded(z, load)})))

# Another place than the belt and the smelter.
def past(+zs: +List<S.Spot>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load, +i: Nat, +s: S.Spot, +nc: M.No(Nat.is_eq(c, i)), +nb: M.No(Nat.is_eq(belt, i)), +g: {S.get(zs, i) == Some{s} : Maybe<&2, S.Spot>}) -> {S.get(S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs)), i) == Some{s} : Maybe<&2, S.Spot>}:
  Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs)), i), S.get(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs), i), Some{s}, S.get_past(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs), c, i, S.OnStove{Li.spent(y)}, nc),
    Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs), i), S.get(zs, i), Some{s}, S.get_past(zs, belt, i, S.OnSlab{Pu.loaded(z, load)}, nb), g))

def sent_go(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +k1: Nat, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +c: Nat, +y: S.Stove, +z: S.Slab, +load: M.Load, +own: Bk.Own(ms, belt, Some{i}), +la: Ti.Lanes(q, zs), +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +hk: T.Le(k1, 6n), h: Sent(zs, ms, belt, c, y, z, load), f: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, Some{i}})) -> Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs)))), ph, Su.Group{ms, belt, Some{i}}):
  (+am, (+gc, (+hm, (+gb, (+op, pu))))) = h
  +mo = {Sl.one_more(z, q, fit, load, Bk.slat_of(q, z, Ti.lanes_at(q, zs, belt, S.OnSlab{z}, la, gb)), op, pu) : Sl.More(q, z, Pu.loaded(z, load))}
  +ci = {Su.neq(i, c, Bk.apart(Nat.is_eq(i, c), c, i, ms, am, Su.not_no(L.among(i, ms), Bk.own_free(ms, belt, Some{i}, own)), {==})) : M.No(Nat.is_eq(c, i))}
  +bi = {Su.neq(i, belt, Su.not_no(Nat.is_eq(i, belt), Bk.own_arm(ms, belt, Some{i}, own))) : M.No(Nat.is_eq(belt, i))}
  +bc = {Bk.apart(Nat.is_eq(belt, c), c, belt, ms, am, Bk.own_belt(ms, belt, Some{i}, own), {==}) : M.No(Nat.is_eq(belt, c))}
  Fw.lifts(Ti.smalls(zs), Su.put(i, Su.Arm{k1, True{}}, Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs)))), ph, ms, belt, i, 1n, lifted(Ti.smalls(zs), Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs))), i, ms, belt, 1n, k1, Ti.small(S.OnClaw{x}), own,
      (%sent_small(zs, belt, c, y, z, load) : {List.get(&2, Su.Small, _, i) == Some{Ti.small(S.OnClaw{x})} : Maybe<&2, Su.Small>}
        Ti.get_small(S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs)), i, S.OnClaw{x}, past(zs, belt, c, y, z, load, i, S.OnClaw{x}, ci, bi, g))),
      hk, Unit{},
      Bk.baked(Ti.smalls(zs), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs)), c, ms, belt, Some{i}, 1n, Ti.small(S.OnStove{y}), Ti.small(S.OnStove{Li.spent(y)}), own, am,
        (%Ti.set_small(zs, belt, S.OnSlab{Pu.loaded(z, load)}) : {List.get(&2, Su.Small, _, c) == Some{Ti.small(S.OnStove{y})} : Maybe<&2, Su.Small>}
          Ti.get_small(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs), c, S.OnStove{y}, Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs), c), S.get(zs, c), Some{S.OnStove{y}}, S.get_past(zs, belt, c, S.OnSlab{Pu.loaded(z, load)}, bc), gc))),
        drop(y, hm),
        Bk.one_grew(Ti.smalls(zs), ms, belt, Some{i}, own, Ti.small(S.OnSlab{z}), Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.get_small(zs, belt, S.OnSlab{z}, gb), Bk.more_wait(q, z, Pu.loaded(z, load), mo), Bk.more_seen(q, z, Pu.loaded(z, load), mo)))), f)

# ---- The unloader's group, or another ----

def equal_lists(xs: +List<Nat>, ys: +List<Nat>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Nil{} Con{y, r}:
      False{}
    case Con{x, r} Nil{}:
      False{}
    case Con{x, r} Con{y, w}:
      Nat.is_eq(x, y) && equal_lists(r, w)

def lists_are(xs: +List<Nat>, ys: +List<Nat>, +h: M.Yes(equal_lists(xs, ys))) -> {xs == ys : +List<Nat>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+y, +r}:
      Empty.absurd({Nil{} == Con{y, r} : +List<Nat>}, A.false_true(h))
    case Con{+x, +r} Nil{}:
      Empty.absurd({Con{x, r} == Nil{} : +List<Nat>}, A.false_true(h))
    case Con{+x, +r} Con{+y, +w}:
      %A.eq_of_is_eq(x, y, L.and_l(Nat.is_eq(x, y), equal_lists(r, w), h)) : {Con{x, r} == Con{_, w} : +List<Nat>}
      Equal.cong(+List<Nat>, +List<Nat>, u => Con{x, u}, r, w, lists_are(r, w, L.and_r(Nat.is_eq(x, y), equal_lists(r, w), h)))

# Unloader i takes from pots and gives to belt j.
def mine(+i: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, arm: Maybe<&2, Nat>) -> Bool:
  match arm:
    case None{}:
      False{}
    case Some{a}:
      Nat.is_eq(i, a) && (equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)))

def apart_of(+i: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Bool:
  Ti.out(i, ms, belt, arm) && (Bk.outs(pots, ms, belt, arm) && Ti.out(j, ms, belt, arm))

def armed_as(b: Bool, +i: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Bool:
  match b:
    case True{}:
      True{}
    case False{}:
      apart_of(i, pots, j, ms, belt, arm)

def armed(+i: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Bool:
  armed_as(mine(i, pots, j, ms, belt, arm), i, pots, j, ms, belt, arm)


def sent_own(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +own: Bk.Own(ms, belt, Some{i}), +la: Ti.Lanes(q, zs), +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +hk: T.Le(k1, 6n), h: Li.Sends(zs, todo, ms, belt, ys, td), f: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, Some{i}})) -> Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(ys)), ph, Su.Group{ms, belt, Some{i}}):
  (+c, (+y, (+z, (+load, (+am, (+ne, (+gc, (+hm, (+gb, (+op, (+pu, (+e, et)))))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs)), e) : Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(_)), ph, Su.Group{ms, belt, Some{i}})
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(c, S.OnStove{Li.spent(y)}, S.set(belt, S.OnSlab{Pu.loaded(z, load)}, zs))), Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(belt, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs))), sent_small(zs, belt, c, y, z, load)) : Su.Flows(Su.put(i, Su.Arm{k1, True{}}, _), ph, Su.Group{ms, belt, Some{i}})
  sent_go(q, fit, zs, i, x, k1, ph, ms, belt, c, y, z, load, own, la, g, hk, (am, (gc, (hm, (gb, (op, pu))))), f)

def lift_own(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +own: Bk.Own(ms, belt, Some{i}), +two: T.Le(M.len(ms), 2n), +la: Ti.Lanes(q, zs), +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +si: {S.c_item(x) == M.Silicon{} : M.Item}, h: Li.How(zs, todo, ms, belt, S.c_k(x), k1, ys, td), f: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, Some{i}})) -> Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(ys)), ph, Su.Group{ms, belt, Some{i}}):
  match h:
    case Inl{h}:
      (+e, (et, w)) = h
      %Equal.sym(+List<S.Spot>, ys, zs, e) : Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(_)), ph, Su.Group{ms, belt, Some{i}})
      lift_wait(q, fit, zs, i, x, k1, ph, ms, belt, own, two, la, g, si, wait_winds(q, fit, zs, ms, belt, S.c_k(x), k1, la, two, w), f)
    case Inr{h}:
      (k0, ((lo, hi), se)) = h
      sent_own(q, fit, zs, todo, i, x, k1, ys, td, ph, ms, belt, own, la, g, hi, se, f)

def sent_past(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +op: M.Yes(Bk.outs(pots, ms, belt, arm)), +oj: M.Yes(Ti.out(j, ms, belt, arm)), h: Li.Sends(zs, todo, pots, j, ys, td)) -> Ti.Same(Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm):
  (+c, (+y, (+z, (+load, (+am, (+ne, (+gc, (+hm, (+gb, (+o, (+pu, (+e, et)))))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, S.set(c, S.OnStove{Li.spent(y)}, S.set(j, S.OnSlab{Pu.loaded(z, load)}, zs)), e) : Ti.Same(Ti.smalls(zs), Ti.smalls(_), ms, belt, arm)
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(c, S.OnStove{Li.spent(y)}, S.set(j, S.OnSlab{Pu.loaded(z, load)}, zs))), Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(j, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs))), sent_small(zs, j, c, y, z, load)) : Ti.Same(Ti.smalls(zs), _, ms, belt, arm)
  Ti.same_then(Ti.smalls(zs), Su.put(j, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs)), Su.put(c, Ti.small(S.OnStove{Li.spent(y)}), Su.put(j, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs))), ms, belt, arm, Ti.put_out(Ti.smalls(zs), j, Ti.small(S.OnSlab{Pu.loaded(z, load)}), ms, belt, arm, oj), Ti.put_out(Su.put(j, Ti.small(S.OnSlab{Pu.loaded(z, load)}), Ti.smalls(zs)), c, Ti.small(S.OnStove{Li.spent(y)}), ms, belt, arm, Bk.out_is(pots, ms, belt, arm, c, op, am)))

def how_past(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +op: M.Yes(Bk.outs(pots, ms, belt, arm)), +oj: M.Yes(Ti.out(j, ms, belt, arm)), h: Li.How(zs, todo, pots, j, S.c_k(x), k1, ys, td)) -> Ti.Same(Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm):
  match h:
    case Inl{h}:
      (+e, r) = h
      %Equal.sym(+List<S.Spot>, ys, zs, e) : Ti.Same(Ti.smalls(zs), Ti.smalls(_), ms, belt, arm)
      Ti.same_refl(Ti.smalls(zs), ms, belt, arm)
    case Inr{h}:
      (k0, (hk, se)) = h
      sent_past(q, fit, zs, todo, i, x, k1, ys, td, ph, pots, j, ms, belt, arm, op, oj, se)

def mine_is(+i: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +h: M.Yes(mine(i, pots, j, ms, belt, arm))) -> M.Both({arm == Some{i} : Maybe<&2, Nat>}, M.Both({pots == ms : +List<Nat>}, M.Both({j == belt : Nat}, T.Le(M.len(ms), 2n)))):
  match arm:
    case None{}:
      Empty.absurd(M.Both({None{} == Some{i} : Maybe<&2, Nat>}, M.Both({pots == ms : +List<Nat>}, M.Both({j == belt : Nat}, T.Le(M.len(ms), 2n)))), A.false_true(h))
    case Some{+a}:
      +r = {L.and_r(Nat.is_eq(i, a), equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)), h) : M.Yes(equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)))}
      +s = {L.and_r(equal_lists(pots, ms), Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n), r) : M.Yes(Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n))}
      (Equal.cong(Nat, Maybe<&2, Nat>, u => Some{u}, a, i, Equal.sym(Nat, i, a, A.eq_of_is_eq(i, a, L.and_l(Nat.is_eq(i, a), equal_lists(pots, ms) && (Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n)), h)))),
        (lists_are(pots, ms, L.and_l(equal_lists(pots, ms), Nat.is_eq(j, belt) && Nat.is_le(M.len(ms), 2n), r)), (A.eq_of_is_eq(j, belt, L.and_l(Nat.is_eq(j, belt), Nat.is_le(M.len(ms), 2n), s)), L.and_r(Nat.is_eq(j, belt), Nat.is_le(M.len(ms), 2n), s))))

def lift_mine(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Bk.Own(ms, belt, arm), +la: Ti.Lanes(q, zs), +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +si: {S.c_item(x) == M.Silicon{} : M.Item}, +h: Li.How(zs, todo, pots, j, S.c_k(x), k1, ys, td), +f: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, arm}), m: M.Both({arm == Some{i} : Maybe<&2, Nat>}, M.Both({pots == ms : +List<Nat>}, M.Both({j == belt : Nat}, T.Le(M.len(ms), 2n))))) -> Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(ys)), ph, Su.Group{ms, belt, arm}):
  (+ea, (+ep, (+ej, two))) = m
  %Equal.sym(Maybe<&2, Nat>, arm, Some{i}, ea) : Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(ys)), ph, Su.Group{ms, belt, _})
  lift_own(q, fit, zs, todo, i, x, k1, ys, td, ph, ms, belt, (%ea : Bk.Own(ms, belt, _)
    own), two, la, g, si, (%ep : Li.How(zs, todo, _, belt, S.c_k(x), k1, ys, td)
      %ej : Li.How(zs, todo, pots, _, S.c_k(x), k1, ys, td)
      h), (%ea : Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, _})
    f))

def lift_as(b: Bool, +q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +pots: +List<Nat>, +j: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Bk.Own(ms, belt, arm), +la: Ti.Lanes(q, zs), +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +si: {S.c_item(x) == M.Silicon{} : M.Item}, +h: Li.How(zs, todo, pots, j, S.c_k(x), k1, ys, td), +f: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, arm}), +e: {mine(i, pots, j, ms, belt, arm) == b : Bool}, +ar: M.Yes(armed_as(b, i, pots, j, ms, belt, arm))) -> Su.Flows(Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(ys)), ph, Su.Group{ms, belt, arm}):
  match b:
    case True{}:
      lift_mine(q, fit, zs, todo, i, x, k1, ys, td, ph, pots, j, ms, belt, arm, own, la, g, si, h, f, mine_is(i, pots, j, ms, belt, arm, e))
    case False{}:
      +r = {L.and_r(Ti.out(i, ms, belt, arm), Bk.outs(pots, ms, belt, arm) && Ti.out(j, ms, belt, arm), ar) : M.Yes(Bk.outs(pots, ms, belt, arm) && Ti.out(j, ms, belt, arm))}
      Ti.same_flows(Ti.smalls(zs), Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(ys)), ph, ms, belt, arm, Ti.same_then(Ti.smalls(zs), Ti.smalls(ys), Su.put(i, Su.Arm{k1, True{}}, Ti.smalls(ys)), ms, belt, arm, how_past(q, fit, zs, todo, i, x, k1, ys, td, ph, pots, j, ms, belt, arm, L.and_l(Bk.outs(pots, ms, belt, arm), Ti.out(j, ms, belt, arm), r), L.and_r(Bk.outs(pots, ms, belt, arm), Ti.out(j, ms, belt, arm), r), h),
        Ti.put_out(Ti.smalls(ys), i, Su.Arm{k1, True{}}, ms, belt, arm, L.and_l(Ti.out(i, ms, belt, arm), Bk.outs(pots, ms, belt, arm) && Ti.out(j, ms, belt, arm), ar))), f)

law lift_flows:
  for +q: Fl.Gear
  for +fit: Fl.Fit(q)
  for +zs: +List<S.Spot>
  for +todo: +List<Nat>
  for +i: Nat
  for +x: S.Claw
  for +k1: Nat
  for +ys: +List<S.Spot>
  for +td: +List<Nat>
  for +ph: Nat
  for +pots: +List<Nat>
  for +j: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for +time: U32
  for +last: M.Item
  for +qs: +List<B.Partner>
  for +us: +List<Nat>
  for +own: Bk.Own(ms, belt, arm)
  for +ar: M.Yes(armed(i, pots, j, ms, belt, arm))
  for +la: Ti.Lanes(q, zs)
  for +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}
  for +si: {S.c_item(x) == M.Silicon{} : M.Item}
  for +h: Li.How(zs, todo, pots, j, S.c_k(x), k1, ys, td)
  for +f: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, arm})
  Su.Flows(Ti.smalls(S.set(i, S.OnClaw{Ar.claw(x, time, last, qs, k1, us)}, ys)), ph, Su.Group{ms, belt, arm})

def lift_flows(q, fit, zs, todo, i, x, k1, ys, td, ph, pots, j, ms, belt, arm, time, last, qs, us, own, ar, la, g, si, h, f):
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(i, S.OnClaw{Ar.claw(x, time, last, qs, k1, us)}, ys)), Su.put(i, Ti.small(S.OnClaw{Ar.claw(x, time, last, qs, k1, us)}), Ti.smalls(ys)), Ti.set_small(ys, i, S.OnClaw{Ar.claw(x, time, last, qs, k1, us)})) : Su.Flows(_, ph, Su.Group{ms, belt, arm})
  %Equal.sym(Su.Small, Ti.small(S.OnClaw{Ar.claw(x, time, last, qs, k1, us)}), Su.Arm{k1, True{}}, arm_small(x, time, last, qs, k1, us, si)) : Su.Flows(Su.put(i, _, Ti.smalls(ys)), ph, Su.Group{ms, belt, arm})
  lift_as(mine(i, pots, j, ms, belt, arm), q, fit, zs, todo, i, x, k1, ys, td, ph, pots, j, ms, belt, arm, own, la, g, si, h, f, {==}, ar)

def sent_lanes(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +pots: +List<Nat>, +j: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +la: Ti.Lanes(q, zs), h: Li.Sends(zs, todo, pots, j, ys, td)) -> Ti.Lanes(q, ys):
  (+c, (+y, (+z, (+load, (+am, (+ne, (+gc, (+hm, (+gb, (+op, (+pu, (+e, et)))))))))))) = h
  +mo = {Sl.one_more(z, q, fit, load, Bk.slat_of(q, z, Ti.lanes_at(q, zs, j, S.OnSlab{z}, la, gb)), op, pu) : Sl.More(q, z, Pu.loaded(z, load))}
  %Equal.sym(+List<S.Spot>, ys, S.set(c, S.OnStove{Li.spent(y)}, S.set(j, S.OnSlab{Pu.loaded(z, load)}, zs)), e) : Ti.Lanes(q, _)
  Ti.lanes_set(q, S.set(j, S.OnSlab{Pu.loaded(z, load)}, zs), c, S.OnStove{Li.spent(y)}, Ti.lanes_set(q, zs, j, S.OnSlab{Pu.loaded(z, load)}, la, Bk.more_belted(q, z, Pu.loaded(z, load), mo)), Unit{})

def how_lanes(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +pots: +List<Nat>, +j: Nat, +la: Ti.Lanes(q, zs), h: Li.How(zs, todo, pots, j, S.c_k(x), k1, ys, td)) -> Ti.Lanes(q, ys):
  match h:
    case Inl{h}:
      (+e, r) = h
      %Equal.sym(+List<S.Spot>, ys, zs, e) : Ti.Lanes(q, _)
      la
    case Inr{h}:
      (k0, (hk, se)) = h
      sent_lanes(q, fit, zs, todo, pots, j, ys, td, la, se)

def lift_lanes(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +todo: +List<Nat>, +i: Nat, +x: S.Claw, +k1: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +pots: +List<Nat>, +j: Nat, +y: S.Claw, +la: Ti.Lanes(q, zs), +h: Li.How(zs, todo, pots, j, S.c_k(x), k1, ys, td)) -> Ti.Lanes(q, S.set(i, S.OnClaw{y}, ys)):
  Ti.lanes_set(q, ys, i, S.OnClaw{y}, how_lanes(q, fit, zs, todo, i, x, k1, ys, td, ph, pots, j, la, h), Unit{})
