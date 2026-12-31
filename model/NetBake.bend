import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveLanes.bend as Fl
import ./FourUp.bend as U
import ./Machine.bend as M
import ./NetCook.bend as Co
import ./NetFlows.bend as Fw
import ./NetLand.bend as L
import ./NetOven.bend as Ov
import ./NetPan.bend as Pa
import ./NetPut.bend as Pu
import ./NetShut.bend as Sh
import ./NetSlab.bend as Sl
import ./NetState.bend as S
import ./NetSums.bend as Su
import ./NetTie.bend as Ti
import ./NetSeam.bend as N
import ./Stock.bend as St
import ./Timing.bend as T

# What the visit of a smelter does to the silicon numbers of each group: to its
# own, by NetFlows.bakes, and nothing to another.

# ---- The plan of the groups ----

def onlys(rope: +List<Nat>, +belt: Nat) -> Bool:
  match rope:
    case Nil{}:
      True{}
    case Con{k, r}:
      Nat.is_eq(k, belt) && onlys(r, belt)

def outs(rope: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Bool:
  match rope:
    case Nil{}:
      True{}
    case Con{+k, r}:
      Ti.out(k, ms, belt, arm) && outs(r, ms, belt, arm)

def some(rope: +List<Nat>) -> Bool:
  match rope:
    case Nil{}:
      False{}
    case Con{k, r}:
      True{}

# The belts that a smelter of the group hands to: its belt, or none if an unloader does it.
def hands(arm: Maybe<&2, Nat>, +rope: +List<Nat>, +belt: Nat) -> Bool:
  match arm:
    case None{}:
      some(rope) && onlys(rope, belt)
    case Some{a}:
      Bool.not(some(rope))

# Smelter i, which hands to rope, is in the group, or it has nothing to do with it.
def tied_as(b: Bool, +i: Nat, +rope: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Bool:
  match b:
    case True{}:
      hands(arm, rope, belt)
    case False{}:
      Ti.out(i, ms, belt, arm) && outs(rope, ms, belt, arm)

def tied(+i: Nat, +rope: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Bool:
  tied_as(L.among(i, ms), i, rope, ms, belt, arm)

def arm_free(arm: Maybe<&2, Nat>, +ms: +List<Nat>) -> Bool:
  match arm:
    case None{}:
      True{}
    case Some{a}:
      Bool.not(L.among(a, ms))

# Its blocks are different ones.
def Own(+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Data:
  M.Both(M.Yes(Su.single(ms)), M.Both(M.No(L.among(belt, ms)), M.Both(M.Yes(Ti.not_arm(arm, belt)), M.Yes(arm_free(arm, ms)))))

def only_go(b: Bool, +belt: Nat, +k: Nat, +h: Nat, +r: +List<Nat>, +o: M.Yes(onlys(Con{h, r}, belt)), +a: M.Yes(b || L.among(k, r)), +q: {Nat.is_eq(k, h) == b : Bool}, more: @z:M.Yes(L.among(k, r)) -> {k == belt : Nat}) -> {k == belt : Nat}:
  match b:
    case True{}:
      Equal.trans(Nat, k, h, belt, A.eq_of_is_eq(k, h, q), A.eq_of_is_eq(h, belt, L.and_l(Nat.is_eq(h, belt), onlys(r, belt), o)))
    case False{}:
      more(a)

def out_go(b: Bool, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +k: Nat, +h: Nat, +r: +List<Nat>, +o: M.Yes(outs(Con{h, r}, ms, belt, arm)), +a: M.Yes(b || L.among(k, r)), +q: {Nat.is_eq(k, h) == b : Bool}, more: @z:M.Yes(L.among(k, r)) -> M.Yes(Ti.out(k, ms, belt, arm))) -> M.Yes(Ti.out(k, ms, belt, arm)):
  match b:
    case True{}:
      %Equal.sym(Nat, k, h, A.eq_of_is_eq(k, h, q)) : M.Yes(Ti.out(_, ms, belt, arm))
      L.and_l(Ti.out(h, ms, belt, arm), outs(r, ms, belt, arm), o)
    case False{}:
      more(a)

def only_is(rope: +List<Nat>, +belt: Nat, +k: Nat, +o: M.Yes(onlys(rope, belt)), +a: M.Yes(L.among(k, rope))) -> {k == belt : Nat}:
  match rope:
    case Nil{}:
      Empty.absurd({k == belt : Nat}, A.false_true(a))
    case Con{+h, +r}:
      only_go(Nat.is_eq(k, h), belt, k, h, r, o, a, {==}, z => only_is(r, belt, k, L.and_r(Nat.is_eq(h, belt), onlys(r, belt), o), z))

def out_is(rope: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +k: Nat, +o: M.Yes(outs(rope, ms, belt, arm)), +a: M.Yes(L.among(k, rope))) -> M.Yes(Ti.out(k, ms, belt, arm)):
  match rope:
    case Nil{}:
      Empty.absurd(M.Yes(Ti.out(k, ms, belt, arm)), A.false_true(a))
    case Con{+h, +r}:
      out_go(Nat.is_eq(k, h), ms, belt, arm, k, h, r, o, a, {==}, z => out_is(r, ms, belt, arm, k, L.and_r(Ti.out(h, ms, belt, arm), outs(r, ms, belt, arm), o), z))

def own_one(+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, h: Own(ms, belt, arm)) -> M.Yes(Su.single(ms)):
  (a, (b, (c, d))) = h
  a

def own_belt(+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, h: Own(ms, belt, arm)) -> M.No(L.among(belt, ms)):
  (a, (b, (c, d))) = h
  b

def own_arm(+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, h: Own(ms, belt, arm)) -> M.Yes(Ti.not_arm(arm, belt)):
  (a, (b, (c, d))) = h
  c

def own_free(+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, h: Own(ms, belt, arm)) -> M.Yes(arm_free(arm, ms)):
  (a, (b, (c, d))) = h
  d

# ---- Silicon falls on the belt ----

# n more on the belt, and nothing else.
def Grew(+n: Nat, +vs: +List<Su.Small>, +ws: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Data:
  M.Both({Su.owed(ws, ms) == Su.owed(vs, ms) : Nat}, M.Both({Su.lefts(ws, ms) == Su.lefts(vs, ms) : Nat}, M.Both({Su.idle(ws, ms) == Su.idle(vs, ms) : Bool}, M.Both({Fw.arm_at(ws, arm) == Fw.arm_at(vs, arm) : Su.Small},
    M.Both(T.Le(Su.s_of(Su.at(ws, belt)), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, n))), {Su.v_of(Su.at(ws, belt)) == Su.v_of(Su.at(vs, belt)) : Bool})))))

def grew_none(+vs: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Grew(0n, vs, vs, ms, belt, arm):
  ({==}, ({==}, ({==}, ({==}, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, [], [Su.s_of(Su.at(vs, belt))], Unit{}, {==}), {==})))))

def grew_more(+n: Nat, +vs: +List<Su.Small>, +ws: +List<Su.Small>, +us: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, a: Grew(n, vs, ws, ms, belt, arm), b: Grew(1n, ws, us, ms, belt, arm)) -> Grew(1n+n, vs, us, ms, belt, arm):
  (a1, (a2, (a3, (a4, (+a5, a6))))) = a
  (b1, (b2, (b3, (b4, (+b5, b6))))) = b
  (Equal.trans(Nat, Su.owed(us, ms), Su.owed(ws, ms), Su.owed(vs, ms), b1, a1), (Equal.trans(Nat, Su.lefts(us, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), b2, a2), (Equal.trans(Bool, Su.idle(us, ms), Su.idle(ws, ms), Su.idle(vs, ms), b3, a3),
    (Equal.trans(Su.Small, Fw.arm_at(us, arm), Fw.arm_at(ws, arm), Fw.arm_at(vs, arm), b4, a4),
      (T.lin(T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.Times{12n, T.Plus{T.K{1n}, T.V{3n}}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.Times{12n, T.V{3n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.K{12n}}}], [Su.s_of(Su.at(vs, belt)), Su.s_of(Su.at(ws, belt)), Su.s_of(Su.at(us, belt)), n], (a5, (b5, Unit{})), {==}),
        Equal.trans(Bool, Su.v_of(Su.at(us, belt)), Su.v_of(Su.at(ws, belt)), Su.v_of(Su.at(vs, belt)), b6, a6))))))

# What one more on belt k is in numbers.
def laid(+q: Fl.Gear, +zs: +List<S.Spot>, +ys: +List<S.Spot>, +fs: +List<S.Spot>, +k: Nat, +x: S.Slab, +load: M.Load, +flat: S.Flat(zs, fs), +e: {ys == S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs) : +List<S.Spot>}) -> {Ti.smalls(ys) == Su.put(k, Ti.small(S.OnSlab{Pu.loaded(x, load)}), Ti.smalls(zs)) : +List<Su.Small>}:
  %Equal.sym(+List<S.Spot>, ys, S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs), e) : {Ti.smalls(_) == Su.put(k, Ti.small(S.OnSlab{Pu.loaded(x, load)}), Ti.smalls(zs)) : +List<Su.Small>}
  %Equal.sym(+List<Su.Small>, Ti.smalls(zs), Ti.smalls(fs), Ti.flat_small(zs, fs, flat)) : {Ti.smalls(S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs)) == Su.put(k, Ti.small(S.OnSlab{Pu.loaded(x, load)}), _) : +List<Su.Small>}
  Ti.set_small(fs, k, S.OnSlab{Pu.loaded(x, load)})

def one_grew(+vs: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Own(ms, belt, arm), +old: Su.Small, +new: Su.Small, +g: {List.get(&2, Su.Small, vs, belt) == Some{old} : Maybe<&2, Su.Small>}, +hs: T.Le(Su.s_of(new), Nat.add(Su.s_of(old), 12n)), +hv: {Su.v_of(new) == Su.v_of(old) : Bool}) -> Grew(1n, vs, Su.put(belt, new, vs), ms, belt, arm):
  (Su.owed_past(vs, ms, belt, new, own_belt(ms, belt, arm, own)), (Su.lefts_past(vs, ms, belt, new, own_belt(ms, belt, arm, own)), (Su.idle_past(vs, ms, belt, new, own_belt(ms, belt, arm, own)), (Ti.arm_past(vs, belt, new, arm, own_arm(ms, belt, arm, own)),
    (%Equal.sym(Su.Small, Su.at(Su.put(belt, new, vs), belt), new, Su.at_put(vs, belt, new, old, g)) : M.Both(T.Le(Su.s_of(_), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, 1n))), {Su.v_of(_) == Su.v_of(Su.at(vs, belt)) : Bool})
      %Equal.sym(Su.Small, Su.at(vs, belt), old, Su.at_get(vs, belt, old, g)) : M.Both(T.Le(Su.s_of(new), Nat.add(Su.s_of(_), Nat.mul(12n, 1n))), {Su.v_of(new) == Su.v_of(_) : Bool})
      (hs, hv))))))

def put_at(+k: Nat, +belt: Nat, +e: {k == belt : Nat}, +vs: +List<Su.Small>, +ms: +List<Nat>, +arm: Maybe<&2, Nat>, +own: Own(ms, belt, arm), +old: Su.Small, +new: Su.Small, +g: {List.get(&2, Su.Small, vs, k) == Some{old} : Maybe<&2, Su.Small>}, +hs: T.Le(Su.s_of(new), Nat.add(Su.s_of(old), 12n)), +hv: {Su.v_of(new) == Su.v_of(old) : Bool}) -> Grew(1n, vs, Su.put(k, new, vs), ms, belt, arm):
  %Equal.sym(Nat, k, belt, e) : Grew(1n, vs, Su.put(_, new, vs), ms, belt, arm)
  one_grew(vs, ms, belt, arm, own, old, new, (%e : {List.get(&2, Su.Small, vs, _) == Some{old} : Maybe<&2, Su.Small>}
    g), hs, hv)

def more_wait(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Sl.More(q, x, y)) -> T.Le(Sl.wait(y), Nat.add(Sl.wait(x), 12n)):
  (a, (b, (c, (d, e)))) = h
  b

def more_seen(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Sl.More(q, x, y)) -> {S.s_seen(y) == S.s_seen(x) : Bool}:
  (a, (b, (c, (d, e)))) = h
  e

def more_belted(+q: Fl.Gear, +x: S.Slab, +y: S.Slab, h: Sl.More(q, x, y)) -> Ti.Belted(q, S.OnSlab{y}):
  (a, (b, (c, (d, e)))) = h
  (a, Inr{d})

def slat_of(+q: Fl.Gear, +x: S.Slab, h: Ti.Belted(q, S.OnSlab{x})) -> Sl.Slat(q, x):
  (a, b) = h
  a

def lay_grew(+q: Fl.Gear, +fit: Fl.Fit(q), +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Own(ms, belt, arm), +o: M.Yes(onlys(rope, belt)), +la: Ti.Lanes(q, zs), h: Pa.Laying(rope, zs, todo, ys, td)) -> Grew(1n, Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm):
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<Su.Small>, Ti.smalls(ys), Su.put(k, Ti.small(S.OnSlab{Pu.loaded(x, load)}), Ti.smalls(zs)), laid(q, zs, ys, fs, k, x, load, flat, e)) : Grew(1n, Ti.smalls(zs), _, ms, belt, arm)
  +mo = {Sl.one_more(x, q, fit, load, slat_of(q, x, Ti.lanes_at(q, zs, k, S.OnSlab{x}, la, g)), op, pu) : Sl.More(q, x, Pu.loaded(x, load))}
  put_at(k, belt, only_is(rope, belt, k, o, am), Ti.smalls(zs), ms, arm, own, Ti.small(S.OnSlab{x}), Ti.small(S.OnSlab{Pu.loaded(x, load)}), Ti.get_small(zs, k, S.OnSlab{x}, g), more_wait(q, x, Pu.loaded(x, load), mo), more_seen(q, x, Pu.loaded(x, load), mo))

def lay_same(+q: Fl.Gear, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +o: M.Yes(outs(rope, ms, belt, arm)), h: Pa.Laying(rope, zs, todo, ys, td)) -> Ti.Same(Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm):
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<Su.Small>, Ti.smalls(ys), Su.put(k, Ti.small(S.OnSlab{Pu.loaded(x, load)}), Ti.smalls(zs)), laid(q, zs, ys, fs, k, x, load, flat, e)) : Ti.Same(Ti.smalls(zs), _, ms, belt, arm)
  Ti.put_out(Ti.smalls(zs), k, Ti.small(S.OnSlab{Pu.loaded(x, load)}), ms, belt, arm, out_is(rope, ms, belt, arm, k, o, am))

def lay_lanes(+q: Fl.Gear, +fit: Fl.Fit(q), +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +la: Ti.Lanes(q, zs), h: Pa.Laying(rope, zs, todo, ys, td)) -> Ti.Lanes(q, ys):
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  +mo = {Sl.one_more(x, q, fit, load, slat_of(q, x, Ti.lanes_at(q, zs, k, S.OnSlab{x}, la, g)), op, pu) : Sl.More(q, x, Pu.loaded(x, load))}
  %Equal.sym(+List<S.Spot>, ys, S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs), e) : Ti.Lanes(q, _)
  Ti.lanes_set(q, fs, k, S.OnSlab{Pu.loaded(x, load)}, Ti.lanes_flat(q, zs, fs, flat, la), more_belted(q, x, Pu.loaded(x, load), mo))

def is_stove(s: S.Spot) -> Bool:
  match s:
    case S.OnStove{x}:
      True{}
    case o:
      False{}

def two(b: Bool, +zs: +List<S.Spot>, +k: Nat, +i: Nat, +x: S.Slab, +y: S.Stove, +g: {S.get(zs, k) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}, +gy: {S.get(zs, i) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, +e: {Nat.is_eq(k, i) == b : Bool}) -> M.No(Nat.is_eq(k, i)):
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd(M.No(Nat.is_eq(k, i)), A.false_true(Equal.cong(S.Spot, Bool, z => is_stove(z), S.OnSlab{x}, S.OnStove{y}, S.spot_eq(S.OnSlab{x}, S.OnStove{y}, Equal.trans(Maybe<&2, S.Spot>, Some{S.OnSlab{x}}, S.get(zs, k), Some{S.OnStove{y}}, Equal.sym(Maybe<&2, S.Spot>, S.get(zs, k), Some{S.OnSlab{x}}, g),
        (%Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, e)) : {S.get(zs, _) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}
          gy))))))

# A smelter stays as it is.
def lay_keeps(+rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +i: Nat, +y: S.Stove, +gy: {S.get(zs, i) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, h: Pa.Laying(rope, zs, todo, ys, td)) -> {S.get(ys, i) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}:
  (+k, (+x, (+load, (+fs, (+am, (+g, (+op, (+pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs), e) : {S.get(_, i) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}
  Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs), i), S.get(fs, i), Some{S.OnStove{y}}, S.get_past(fs, k, i, S.OnSlab{Pu.loaded(x, load)}, two(Nat.is_eq(k, i), zs, k, i, x, y, g, gy, {==})), S.flat_get(zs, fs, i, S.OnStove{y}, flat, gy, {==}))

# ---- n of them ----

def not_in(rope: +List<Nat>, +k: Nat, +no: M.No(some(rope)), +a: M.Yes(L.among(k, rope))) -> Empty:
  match rope:
    case Nil{}:
      A.false_true(a)
    case Con{+x, +r}:
      A.true_false(no)

def pour_next(+m: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Own(ms, belt, arm), +o: M.Yes(onlys(rope, belt)), +ns: +List<S.Spot>, +mt: +List<Nat>, +l: Pa.Laying(rope, ns, mt, ys, td), h: M.Both(Grew(m, Ti.smalls(zs), Ti.smalls(ns), ms, belt, arm), Ti.Lanes(q, ns))) -> M.Both(Grew(1n+m, Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm), Ti.Lanes(q, ys)):
  (+a, +la) = h
  (grew_more(m, Ti.smalls(zs), Ti.smalls(ns), Ti.smalls(ys), ms, belt, arm, a, lay_grew(q, fit, rope, ns, mt, ys, td, ms, belt, arm, own, o, la, l)), lay_lanes(q, fit, rope, ns, mt, ys, td, la, l))

def lay_none(+n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +no: M.No(some(rope)), h: Pa.Laying(rope, zs, todo, ys, td)) -> {n == 0n : Nat}:
  (+k, (+x, (+load, (+fs, (+am, r))))) = h
  Empty.absurd({n == 0n : Nat}, not_in(rope, k, no, am))

def pour_grew(n: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Own(ms, belt, arm), +o: M.Yes(onlys(rope, belt)), +la: Ti.Lanes(q, zs), h: Pa.Poured(n, rope, zs, todo, ys, td)) -> M.Both(Grew(n, Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm), Ti.Lanes(q, ys)):
  match n h:
    case 0n h:
      (+flat, et) = h
      (%Ti.flat_small(zs, ys, flat) : Grew(0n, Ti.smalls(zs), _, ms, belt, arm)
        grew_none(Ti.smalls(zs), ms, belt, arm), Ti.lanes_flat(q, zs, ys, flat, la))
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      pour_next(m, q, fit, rope, zs, todo, ys, td, ms, belt, arm, own, o, ns, mt, l, pour_grew(m, q, fit, rope, zs, todo, ns, mt, ms, belt, arm, own, o, la, p))

def pour_same(n: Nat, +q: Fl.Gear, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +o: M.Yes(outs(rope, ms, belt, arm)), h: Pa.Poured(n, rope, zs, todo, ys, td)) -> Ti.Same(Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm):
  match n h:
    case 0n h:
      (+flat, et) = h
      %Ti.flat_small(zs, ys, flat) : Ti.Same(Ti.smalls(zs), _, ms, belt, arm)
      Ti.same_refl(Ti.smalls(zs), ms, belt, arm)
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      Ti.same_then(Ti.smalls(zs), Ti.smalls(ns), Ti.smalls(ys), ms, belt, arm, pour_same(m, q, rope, zs, todo, ns, mt, ms, belt, arm, o, p), lay_same(q, rope, ns, mt, ys, td, ms, belt, arm, o, l))

def pour_lanes(n: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +la: Ti.Lanes(q, zs), h: Pa.Poured(n, rope, zs, todo, ys, td)) -> Ti.Lanes(q, ys):
  match n h:
    case 0n h:
      (+flat, et) = h
      Ti.lanes_flat(q, zs, ys, flat, la)
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      lay_lanes(q, fit, rope, ns, mt, ys, td, pour_lanes(m, q, fit, rope, zs, todo, ns, mt, la, p), l)

def pour_keeps(n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +i: Nat, +y: S.Stove, +gy: {S.get(zs, i) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, h: Pa.Poured(n, rope, zs, todo, ys, td)) -> {S.get(ys, i) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}:
  match n h:
    case 0n h:
      (+flat, et) = h
      S.flat_get(zs, ys, i, S.OnStove{y}, flat, gy, {==})
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      lay_keeps(rope, ns, mt, ys, td, i, y, pour_keeps(m, rope, zs, todo, ns, mt, i, y, gy, p), l)

# With no belt nothing goes.
def pour_none(n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +no: M.No(some(rope)), h: Pa.Poured(n, rope, zs, todo, ys, td)) -> {n == 0n : Nat}:
  match n h:
    case 0n h:
      {==}
    case 1n++m h:
      (+ns, (+mt, (+p, l))) = h
      lay_none(1n+m, rope, ns, mt, ys, td, no, l)

# ---- The smelter itself ----

def near_l(t: M.Timing, +left: Nat, +l: Nat, h: Co.Down(t, left, l)) -> T.Le(left, 1n+l):
  match t h:
    case M.Nominal{} h:
      A.le_of_eq(left, 1n+l, h)
    case M.Float{} Inl{h}:
      A.le_of_eq(left, 1n+l, h)
    case M.Float{} Inr{h}:
      (+e, f) = h
      %Equal.sym(Nat, left, 0n, e) : T.Le(_, 1n+l)
      A.zero_le(1n+l)

def fall_step(+m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +h1: T.Le(Nat.add(m, n), made), +h2: T.Le(left, 1n+l)) -> Su.Falls(n, Su.owes(Su.Pot{m, l, True{}}), Su.owes(Su.Pot{made, left, False{}}), l, left):
  T.lin(T.Claim{T.Plus{T.Times{600n, T.V{1n}}, T.Plus{T.Plus{T.Times{600n, T.V{0n}}, T.K{0n}}, T.Times{15n, T.V{3n}}}}, T.Plus{T.Plus{T.Times{600n, T.V{2n}}, T.K{15n}}, T.Times{15n, T.V{4n}}}}, [T.Claim{T.Times{600n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{600n, T.V{2n}}}, T.Claim{T.Times{15n, T.V{3n}}, T.Times{15n, T.Plus{T.K{1n}, T.V{4n}}}}], [m, n, made, left, l], (A.mul_le_mul_l(600n, Nat.add(m, n), made, h1), (A.mul_le_mul_l(15n, left, 1n+l, h2), Unit{})), {==})

def fall_end(+m: Nat, +n: Nat, +made: Nat, +left: Nat, +l: Nat, +h1: T.Le(Nat.add(m, n), 1n+made), +e0: {left == 0n : Nat}, +e1: {l == 39n : Nat}) -> Su.Falls(n, Su.owes(Su.Pot{m, l, True{}}), Su.owes(Su.Pot{made, left, False{}}), l, left):
  %Equal.sym(Nat, left, 0n, e0) : Su.Falls(n, Su.owes(Su.Pot{m, l, True{}}), Su.owes(Su.Pot{made, _, False{}}), l, _)
  %Equal.sym(Nat, l, 39n, e1) : Su.Falls(n, Su.owes(Su.Pot{m, _, True{}}), Su.owes(Su.Pot{made, 0n, False{}}), _, 0n)
  T.lin(T.Claim{T.Plus{T.Times{600n, T.V{1n}}, T.Plus{T.Plus{T.Times{600n, T.V{0n}}, T.K{0n}}, T.Times{15n, T.K{0n}}}}, T.Plus{T.Plus{T.Times{600n, T.V{2n}}, T.K{15n}}, T.Times{15n, T.K{39n}}}}, [T.Claim{T.Times{600n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{600n, T.Plus{T.K{1n}, T.V{2n}}}}], [m, n, made], (A.mul_le_mul_l(600n, Nat.add(m, n), 1n+made, h1), Unit{}), {==})

# A craft's 40 steps are worth 15 each, and 600 the silicon that it makes.
def falls(+t: M.Timing, +rd: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +pr: U32, +a: Nat, +s: Nat, +m: Nat, +n: Nat, +l: Nat, +pq: U32, +d: Nat, h: Co.Did(t, rd, coal, sand, made, left, pr, a, s, Nat.add(m, n), l, pq, d)) -> Su.Falls(n, Su.owes(Su.Pot{m, l, True{}}), Su.owes(Su.Pot{made, left, False{}}), l, left):
  match h:
    case Inl{h}:
      (e1, (e2, (e3, (+e4, (+e5, r))))) = h
      fall_step(m, n, made, left, l, A.le_of_eq(Nat.add(m, n), made, e5), (%Equal.sym(Nat, l, left, e4) : T.Le(left, 1n+_)
        A.le_succ(left)))
    case Inr{Inl{h}}:
      (e1, (e2, (e3, (e4, (+e5, r))))) = h
      fall_step(m, n, made, left, l, A.le_of_eq(Nat.add(m, n), made, e5), near_l(t, left, l, e4))
    case Inr{Inr{h}}:
      (e1, (e2, (e3, ((+z0, z1), (+e5, r))))) = h
      fall_end(m, n, made, left, l, A.le_of_eq(Nat.add(m, n), 1n+made, e5), z0, z1)

def pot_small(x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +pq: U32, +turn: Nat, +l: Nat, +d: Nat) -> {Ti.small(S.OnStove{Ov.pot(x, a, s, m, pq, turn, l, d)}) == Su.Pot{m, l, True{}} : Su.Small}:
  match x:
    case S.Stove{coal, sand, made, prog, turn0, left, seen, did, from}:
      {==}

def apart(b: Bool, +i: Nat, +j: Nat, +ms: +List<Nat>, +a: M.Yes(L.among(i, ms)), +o: M.No(L.among(j, ms)), +e: {Nat.is_eq(j, i) == b : Bool}) -> M.No(Nat.is_eq(j, i)):
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd(M.No(Nat.is_eq(j, i)), U.yes_no(L.among(i, ms), a, (%A.eq_of_is_eq(j, i, e) : M.No(L.among(_, ms))
        o)))

def not_yes(b: Bool, +h: M.No(b)) -> M.Yes(Bool.not(b)):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.Yes(Bool.not(True{})), A.true_false(h))

def arm_off(arm: Maybe<&2, Nat>, +i: Nat, +ms: +List<Nat>, +a: M.Yes(L.among(i, ms)), +o: M.Yes(arm_free(arm, ms))) -> M.Yes(Ti.not_arm(arm, i)):
  match arm:
    case None{}:
      {==}
    case Some{+j}:
      not_yes(Nat.is_eq(j, i), apart(Nat.is_eq(j, i), i, j, ms, a, Su.not_no(L.among(j, ms), o), {==}))

def baked(+vs: +List<Su.Small>, +v1: +List<Su.Small>, +i: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +n: Nat, +old: Su.Small, +new: Su.Small, +own: Own(ms, belt, arm), +am: M.Yes(L.among(i, ms)), +g: {List.get(&2, Su.Small, v1, i) == Some{old} : Maybe<&2, Su.Small>}, +f: Su.Falls(n, Su.owes(new), Su.owes(old), Su.l_of(new), Su.l_of(old)), h: Grew(n, vs, v1, ms, belt, arm)) -> Fw.Baked(vs, Su.put(i, new, v1), ms, belt, arm, n):
  (+eo, (+el, (+ei, (+ea, (+hs, hv))))) = h
  ((%eo : Su.Falls(n, Su.owed(Su.put(i, new, v1), ms), _, Su.lefts(Su.put(i, new, v1), ms), Su.lefts(vs, ms))
      %el : Su.Falls(n, Su.owed(Su.put(i, new, v1), ms), Su.owed(v1, ms), Su.lefts(Su.put(i, new, v1), ms), _)
      Su.sums(n, v1, i, ms, old, new, g, f, am, own_one(ms, belt, arm, own))),
    (Equal.trans(Su.Small, Fw.arm_at(Su.put(i, new, v1), arm), Fw.arm_at(v1, arm), Fw.arm_at(vs, arm), Ti.arm_past(v1, i, new, arm, arm_off(arm, i, ms, am, own_free(ms, belt, arm, own))), ea),
      (%Equal.sym(Su.Small, Su.at(Su.put(i, new, v1), belt), Su.at(v1, belt), Su.at_past(v1, i, belt, new, apart(Nat.is_eq(belt, i), i, belt, ms, am, own_belt(ms, belt, arm, own), {==}))) :
          M.Both(T.Le(Su.s_of(_), Nat.add(Su.s_of(Su.at(vs, belt)), Nat.mul(12n, n))), {Su.v_of(_) == Su.v_of(Su.at(vs, belt)) : Bool})
        (hs, hv))))

# With an unloader nothing goes by hand; without one there is a belt.
def hand_none(arm: Maybe<&2, Nat>, +n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +belt: Nat, +ha: M.Yes(hands(arm, rope, belt)), +po: Pa.Poured(n, rope, zs, todo, ys, td)) -> St.OneOf({n == 0n : Nat}, {Fw.is_arm(arm) == False{} : Bool}):
  match arm:
    case None{}:
      Inr{{==}}
    case Some{a}:
      Inl{pour_none(n, rope, zs, todo, ys, td, Su.not_no(some(rope), ha), po)}

def hands_only(arm: Maybe<&2, Nat>, rope: +List<Nat>, +belt: Nat, +ha: M.Yes(hands(arm, rope, belt))) -> M.Yes(onlys(rope, belt)):
  match arm rope:
    case None{} +rope:
      L.and_r(some(rope), onlys(rope, belt), ha)
    case Some{a} Nil{}:
      {==}
    case Some{a} Con{+x, +r}:
      Empty.absurd(M.Yes(onlys(Con{x, r}, belt)), A.false_true(ha))

def hands_some(arm: Maybe<&2, Nat>, +rope: +List<Nat>, +belt: Nat, +ha: M.Yes(hands(arm, rope, belt)), +o: {Fw.is_arm(arm) == False{} : Bool}) -> M.Yes(some(rope)):
  match arm:
    case None{}:
      L.and_l(some(rope), onlys(rope, belt), ha)
    case Some{a}:
      Empty.absurd(M.Yes(some(rope)), A.true_false(o))

# The belt is shut.
def jam_belt(+q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +belt: Nat, +la: Ti.Lanes(q, zs), h: Sh.Jam(zs, belt)) -> T.Le(1n, Su.s_of(Su.at(Ti.smalls(zs), belt))):
  (+x, (+g, sh)) = h
  %Equal.sym(Su.Small, Su.at(Ti.smalls(zs), belt), Ti.small(S.OnSlab{x}), Su.at_get(Ti.smalls(zs), belt, Ti.small(S.OnSlab{x}), Ti.get_small(zs, belt, S.OnSlab{x}, g))) : T.Le(1n, Su.s_of(_))
  Sl.jam_waits(x, q, fit, slat_of(q, x, Ti.lanes_at(q, zs, belt, S.OnSlab{x}, la, g)), sh)

def jams_belt(rope: +List<Nat>, +q: Fl.Gear, +fit: Fl.Fit(q), +zs: +List<S.Spot>, +belt: Nat, +la: Ti.Lanes(q, zs), +so: M.Yes(some(rope)), +on: M.Yes(onlys(rope, belt)), h: Sh.Jams(zs, rope)) -> T.Le(1n, Su.s_of(Su.at(Ti.smalls(zs), belt))):
  match rope:
    case Nil{}:
      Empty.absurd(T.Le(1n, Su.s_of(Su.at(Ti.smalls(zs), belt))), A.false_true(so))
    case Con{+k, +r}:
      (+j, r1) = h
      jam_belt(q, fit, zs, belt, la, (%A.eq_of_is_eq(k, belt, L.and_l(Nat.is_eq(k, belt), onlys(r, belt), on)) : Sh.Jam(zs, _)
        j))

# On an offer tick with an open belt nothing stays.
def clean(+q: Fl.Gear, +fit: Fl.Fit(q), +fire: Bool, +rope: +List<Nat>, +zs: +List<S.Spot>, +belt: Nat, +m: Nat, +n: Nat, +la: Ti.Lanes(q, zs), +so: M.Yes(some(rope)), +on: M.Yes(onlys(rope, belt)), +fi: M.Yes(fire), +s0: {Su.s_of(Su.at(Ti.smalls(zs), belt)) == 0n : Nat}, +n0: {n == 0n : Nat},
  h: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Sh.Jams(zs, rope))))) -> M.Yes(Nat.is_eq(m, 0n)):
  match h:
    case Inl{e}:
      Empty.absurd(M.Yes(Nat.is_eq(m, 0n)), U.yes_no(fire, fi, e))
    case Inr{Inl{+e}}:
      %Equal.sym(Nat, m, 0n, e) : M.Yes(Nat.is_eq(_, 0n))
      {==}
    case Inr{Inr{Inl{+e}}}:
      Empty.absurd(M.Yes(Nat.is_eq(m, 0n)), A.false_true((%n0 : T.Le(1n, _)
        e)))
    case Inr{Inr{Inr{e}}}:
      Empty.absurd(M.Yes(Nat.is_eq(m, 0n)), A.false_true((%s0 : T.Le(1n, _)
        jams_belt(rope, q, fit, zs, belt, la, so, on, e))))

def old_small(x: S.Stove, +sn: M.No(S.v_seen(x))) -> {Ti.small(S.OnStove{x}) == Su.Pot{S.v_made(x), S.v_left(x), False{}} : Su.Small}:
  match x:
    case S.Stove{+coal, +sand, +made, +prog, +turn, +left, +seen, +did, +from}:
      %Equal.sym(Bool, seen, False{}, sn) : {Su.Pot{made, left, _} == Su.Pot{made, left, False{}} : Su.Small}
      {==}

def fired_as(+fire: Bool, +m: Nat, +n: Nat, +t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, h: Co.Fired(fire, m, n, Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold})) -> St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Sh.Jams(zs, rope)))):
  h

def idle_on(+n: Nat, +vs: +List<Su.Small>, +v1: +List<Su.Small>, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, h: Grew(n, vs, v1, ms, belt, arm), +id: M.Yes(Su.idle(vs, ms))) -> M.Yes(Su.idle(v1, ms)):
  (eo, (el, (+ei, r))) = h
  %Equal.sym(Bool, Su.idle(v1, ms), Su.idle(vs, ms), ei) : M.Yes(_)
  id

def tied_go(a: Bool, +q: Fl.Gear, +fit: Fl.Fit(q), +t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +k: B.Tick, +i: Nat, +near: +List<B.Way>, +ws: +List<B.Way>, +rope: +List<Nat>, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +x: S.Stove, +m: Nat, +l: Nat, +n: Nat, +ys: +List<S.Spot>, +td: +List<Nat>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>, +own: Own(ms, belt, arm), +la: Ti.Lanes(q, zs), +g: {S.get(zs, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}, +sn: M.No(S.v_seen(x)), +f: Su.Falls(n, Su.owes(Su.Pot{m, l, True{}}), Su.owes(Su.Pot{S.v_made(x), S.v_left(x), False{}}), l, S.v_left(x)),
  +po: Pa.Poured(n, rope, zs, todo, ys, td), +fr: Co.Fired(B.fire_of(k), m, n, Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold}), fi: @+e:{ph == 0n : Nat} -> M.Yes(B.fire_of(k)), +q1: {L.among(i, ms) == a : Bool}, +ti: M.Yes(tied_as(a, i, rope, ms, belt, arm)), h: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, arm})) -> Su.Flows(Su.put(i, Su.Pot{m, l, True{}}, Ti.smalls(ys)), ph, Su.Group{ms, belt, arm}):
  match a:
    case False{}:
      +ou = {L.and_l(Ti.out(i, ms, belt, arm), outs(rope, ms, belt, arm), ti) : M.Yes(Ti.out(i, ms, belt, arm))}
      Ti.same_flows(Ti.smalls(zs), Su.put(i, Su.Pot{m, l, True{}}, Ti.smalls(ys)), ph, ms, belt, arm, Ti.same_then(Ti.smalls(zs), Ti.smalls(ys), Su.put(i, Su.Pot{m, l, True{}}, Ti.smalls(ys)), ms, belt, arm, pour_same(n, q, rope, zs, todo, ys, td, ms, belt, arm, L.and_r(Ti.out(i, ms, belt, arm), outs(rope, ms, belt, arm), ti), po), Ti.put_out(Ti.smalls(ys), i, Su.Pot{m, l, True{}}, ms, belt, arm, ou)), h)
    case True{}:
      +gy = {(%old_small(x, sn) : {List.get(&2, Su.Small, Ti.smalls(ys), i) == Some{_} : Maybe<&2, Su.Small>}
        Ti.get_small(ys, i, S.OnStove{x}, pour_keeps(n, rope, zs, todo, ys, td, i, x, g, po))) : {List.get(&2, Su.Small, Ti.smalls(ys), i) == Some{Su.Pot{S.v_made(x), S.v_left(x), False{}}} : Maybe<&2, Su.Small>}}
      +on = {hands_only(arm, rope, belt, ti) : M.Yes(onlys(rope, belt))}
      +gw = {M.fst(Grew(n, Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm), Ti.Lanes(q, ys), pour_grew(n, q, fit, rope, zs, todo, ys, td, ms, belt, arm, own, on, la, po)) : Grew(n, Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm)}
      Fw.bakes(Ti.smalls(zs), Su.put(i, Su.Pot{m, l, True{}}, Ti.smalls(ys)), ph, ms, belt, arm, n, hand_none(arm, n, rope, zs, todo, ys, td, belt, ti, po),
        e0 => s0 => +id => n0 => ar => Su.idle_put(Ti.smalls(ys), ms, i, Su.Pot{S.v_made(x), S.v_left(x), False{}}, Su.Pot{m, l, True{}}, gy, clean(q, fit, B.fire_of(k), rope, zs, belt, m, n, la, hands_some(arm, rope, belt, ti, ar), on, fi(e0), s0, n0, fired_as(B.fire_of(k), m, n, t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, fr)), idle_on(n, Ti.smalls(zs), Ti.smalls(ys), ms, belt, arm, gw, id)),
        baked(Ti.smalls(zs), Ti.smalls(ys), i, ms, belt, arm, n, Su.Pot{S.v_made(x), S.v_left(x), False{}}, Su.Pot{m, l, True{}}, own, q1, gy, f, gw), h)

law oven_flows:
  for +q: Fl.Gear
  for +fit: Fl.Fit(q)
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +b: N.Beat
  for +k: B.Tick
  for +i: Nat
  for +near: +List<B.Way>
  for +ws: +List<B.Way>
  for +rope: +List<Nat>
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +x: S.Stove
  for +m: Nat
  for +l: Nat
  for +n: Nat
  for +ys: +List<S.Spot>
  for +td: +List<Nat>
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for +a: Nat
  for +s: Nat
  for +pq: U32
  for +turn: Nat
  for +d: Nat
  for +own: Own(ms, belt, arm)
  for +ti: M.Yes(tied(i, rope, ms, belt, arm))
  for +la: Ti.Lanes(q, zs)
  for +g: {S.get(zs, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}
  for +sn: M.No(S.v_seen(x))
  for did: Co.Did(t, Ov.ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, Nat.add(m, n), l, pq, d)
  for +fr: Co.Fired(B.fire_of(k), m, n, Pa.Hand{t, ps, b, k, i, near, ws, rope, zs, done, todo, sold})
  for +po: Pa.Poured(n, rope, zs, todo, ys, td)
  for fi: @+e:{ph == 0n : Nat} -> M.Yes(B.fire_of(k))
  for h: Su.Flows(Ti.smalls(zs), ph, Su.Group{ms, belt, arm})
  Su.Flows(Ti.smalls(S.set(i, S.OnStove{Ov.pot(x, a, s, m, pq, turn, l, d)}, ys)), ph, Su.Group{ms, belt, arm})

def oven_flows(q, fit, t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, m, l, n, ys, td, ph, ms, belt, arm, a, s, pq, turn, d, own, ti, la, g, sn, did, fr, po, fi, h):
  %Equal.sym(+List<Su.Small>, Ti.smalls(S.set(i, S.OnStove{Ov.pot(x, a, s, m, pq, turn, l, d)}, ys)), Su.put(i, Ti.small(S.OnStove{Ov.pot(x, a, s, m, pq, turn, l, d)}), Ti.smalls(ys)), Ti.set_small(ys, i, S.OnStove{Ov.pot(x, a, s, m, pq, turn, l, d)})) : Su.Flows(_, ph, Su.Group{ms, belt, arm})
  %Equal.sym(Su.Small, Ti.small(S.OnStove{Ov.pot(x, a, s, m, pq, turn, l, d)}), Su.Pot{m, l, True{}}, pot_small(x, a, s, m, pq, turn, l, d)) : Su.Flows(Su.put(i, _, Ti.smalls(ys)), ph, Su.Group{ms, belt, arm})
  tied_go(L.among(i, ms), q, fit, t, ps, b, k, i, near, ws, rope, zs, done, todo, sold, x, m, l, n, ys, td, ph, ms, belt, arm, own, la, g, sn, falls(t, Ov.ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, m, n, l, pq, d, did), po, fr, fi, {==}, ti, h)

# The belts stay in order.
def oven_lanes(n: Nat, +q: Fl.Gear, +fit: Fl.Fit(q), +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +i: Nat, +y: S.Stove, +la: Ti.Lanes(q, zs), h: Pa.Poured(n, rope, zs, todo, ys, td)) -> Ti.Lanes(q, S.set(i, S.OnStove{y}, ys)):
  Ti.lanes_set(q, ys, i, S.OnStove{y}, pour_lanes(n, q, fit, rope, zs, todo, ys, td, la, h), Unit{})
