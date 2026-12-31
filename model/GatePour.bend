import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./Ports.bend as P
import ./Rate.bend as R
import ./GateDawn.bend as Da
import ./GateDusk.bend as Du
import ./GateBelt.bend as Gb
import ./GateIn.bend as In
import ./GateStock.bend as St
import ./GateRuns.bend as Th
import ./Timing.bend as T

# A whole tick of the 4x3 print, from the state between two ticks to the next
# one, for one item or none at each inlet: the feeds (GateIn), the updates
# (GateRuns.loop_is) and the end of the tick (GateDusk) put together.

def d8(+f: Da.Fix, +x: Da.Past) -> In.Dock:
  Da.dock(f, x)

def d9(+f: Da.Fix, +x: Da.Past, +s8: Th.Strip, +w8: Bool) -> In.Dock:
  In.Dock{Da.env(f, x, 0n, 0n, 0n), In.with_coal(Da.dawn(x), s8), M.wake(w8, 6n, Da.x_todo(x))}

# The feeds, a and b items at the inlets.
def fill8(+f: Da.Fix, +x: Da.Past, +a: Nat) -> B.Fill:
  B.fill.go(6n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Some{6n}, Game.West{}, 7n, 1n, M.Coal{}, B.Fill{a, 0n, Th.work_at(Da.dawn(x), Da.x_todo(x))})

def fill9(+f: Da.Fix, +x: Da.Past, +b: Nat, +w: B.Work) -> B.Fill:
  B.fill.go(6n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Some{2n}, Game.North{}, 8n, 1n, M.Sand{}, B.Fill{b, 0n, w})

def z_in(+x: Da.Past, +s8: Th.Strip, +s9: Th.Strip) -> Th.Z:
  In.with_sand(In.with_coal(Da.dawn(x), s8), s9)

def todo_in(+x: Da.Past, +w8: Bool, +w9: Bool) -> +List<Nat>:
  M.wake(w9, 2n, M.wake(w8, 6n, Da.x_todo(x)))

# r: items left at the inlet, k: items that went in, s: the belt then.
def Coal8(+f: Da.Fix, +x: Da.Past, +a: Nat, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool) -> Data:
  M.Both({fill8(f, x, a) == B.Fill{r8, k8, In.coal_work(d8(f, x), s8, w8)} : B.Fill}, M.Both(In.CoalGrew(d8(f, x), k8, s8, w8), {Nat.add(r8, k8) == a : Nat}))

def Sand9(+f: Da.Fix, +x: Da.Past, +b: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool) -> Data:
  M.Both({fill9(f, x, b, In.coal_work(d8(f, x), s8, w8)) == B.Fill{r9, k9, Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9))} : B.Fill}, M.Both(In.SandGrew(d8(f, x), k9, s9, w9), {Nat.add(r9, k9) == b : Nat}))

def Coals(+f: Da.Fix, +x: Da.Past, +a: Nat) -> Type:
  &r8:Nat -> &k8:Nat -> &s8:Th.Strip -> &w8:Bool -> (Coal8(f, x, a, r8, k8, s8, w8) & (T.Le(1n+r8, 1n) | In.CoalShut(d8(f, x), Th.s_load(s8))))

def Sands(+f: Da.Fix, +x: Da.Past, +b: Nat, +s8: Th.Strip, +w8: Bool) -> Type:
  &r9:Nat -> &k9:Nat -> &s9:Th.Strip -> &w9:Bool -> (Sand9(f, x, b, s8, w8, r9, k9, s9, w9) & (T.Le(1n+r9, 1n) | In.SandShut(d8(f, x), Th.s_load(s9))))

def sum_one(+r: Nat, +k: Nat, +a: Nat, +e: {Nat.add(r, Nat.mul(k, 1n)) == a : Nat}) -> {Nat.add(r, k) == a : Nat}:
  %A.mul_one(k) : {Nat.add(r, _) == a : Nat}
  e

def coal_shut_by(+f: Da.Fix, +x: Da.Past, +r: Nat, +l: M.Load, +m: M.Load, +e: {l == m : M.Load}, h: T.Le(1n+r, 1n) | In.CoalShut(d8(f, x), m)) -> T.Le(1n+r, 1n) | In.CoalShut(d8(f, x), l):
  %Equal.sym(M.Load, l, m, e) : T.Le(1n+r, 1n) | In.CoalShut(d8(f, x), _)
  h

def sand_shut_by(+f: Da.Fix, +x: Da.Past, +r: Nat, +l: M.Load, +m: M.Load, +e: {l == m : M.Load}, h: T.Le(1n+r, 1n) | In.SandShut(d8(f, x), m)) -> T.Le(1n+r, 1n) | In.SandShut(d8(f, x), l):
  %Equal.sym(M.Load, l, m, e) : T.Le(1n+r, 1n) | In.SandShut(d8(f, x), _)
  h

def coal_at(+f: Da.Fix, +x: Da.Past, +a: Nat, +r: Nat, +k: Nat, +load: M.Load, +w: B.Work, +is0: {fill8(f, x, a) == B.Fill{r, k, w} : B.Fill}, +sum: {Nat.add(r, Nat.mul(k, 1n)) == a : Nat}, sh: T.Le(1n+r, 1n) | In.CoalShut(d8(f, x), load), p: In.CoalAt(d8(f, x), k, load, w)) -> Coals(f, x, a):
  (+s8, p1) = p
  (+w8, p2) = p1
  (+el, p3) = p2
  (+ew, p4) = p3
  (fm, gr) = p4
  (r, (k, (s8, (w8, ((Equal.trans(B.Fill, fill8(f, x, a), B.Fill{r, k, w}, B.Fill{r, k, In.coal_work(d8(f, x), s8, w8)}, is0, Equal.cong(B.Work, B.Fill, y => B.Fill{r, k, y}, w, In.coal_work(d8(f, x), s8, w8), ew)), (gr, sum_one(r, k, a, sum))),
    coal_shut_by(f, x, r, Th.s_load(s8), load, el, sh))))))

def coal_from(+f: Da.Fix, +x: Da.Past, +a: Nat, +fl: B.Fill, +is0: {fill8(f, x, a) == fl : B.Fill}, h: Arr.Filled(~In.Dock, ~(y => m => l => v => In.CoalAt(y, m, l, v)), ~(y => In.coal_site(y)), ~(y => l => In.CoalShut(y, l)), d8(f, x), 1n, a, fl)) -> Coals(f, x, a):
  match fl:
    case B.Fill{+r, +k, +w}:
      (+load, h1) = h
      (p, h2) = h1
      (+sum, sh) = h2
      coal_at(f, x, a, r, k, load, w, is0, sum, sh, p)

# The coal that came changes nothing for the sand.
def regrew(k: Nat, +f: Da.Fix, +x: Da.Past, +s8: Th.Strip, +w8: Bool, +s9: Th.Strip, +w9: Bool, gr: In.SandGrew(d9(f, x, s8, w8), k, s9, w9)) -> In.SandGrew(d8(f, x), k, s9, w9):
  match k:
    case 0n:
      gr
    case 1n+m:
      gr

def sand_at(+f: Da.Fix, +x: Da.Past, +b: Nat, +s8: Th.Strip, +w8: Bool, +r: Nat, +k: Nat, +load: M.Load, +w: B.Work, +is0: {fill9(f, x, b, In.coal_work(d8(f, x), s8, w8)) == B.Fill{r, k, w} : B.Fill}, +sum: {Nat.add(r, Nat.mul(k, 1n)) == b : Nat}, sh: T.Le(1n+r, 1n) | In.SandShut(d8(f, x), load), p: In.SandAt(d9(f, x, s8, w8), k, load, w)) -> Sands(f, x, b, s8, w8):
  (+s9, p1) = p
  (+w9, p2) = p1
  (+el, p3) = p2
  (+ew, p4) = p3
  (fm, gr) = p4
  (r, (k, (s9, (w9, ((Equal.trans(B.Fill, fill9(f, x, b, In.coal_work(d8(f, x), s8, w8)), B.Fill{r, k, w}, B.Fill{r, k, Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9))}, is0, Equal.cong(B.Work, B.Fill, y => B.Fill{r, k, y}, w, Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9)), ew)), (regrew(k, f, x, s8, w8, s9, w9, gr), sum_one(r, k, b, sum))),
    sand_shut_by(f, x, r, Th.s_load(s9), load, el, sh))))))

def sand_from(+f: Da.Fix, +x: Da.Past, +b: Nat, +s8: Th.Strip, +w8: Bool, +fl: B.Fill, +is0: {fill9(f, x, b, In.coal_work(d8(f, x), s8, w8)) == fl : B.Fill}, h: Arr.Filled(~In.Dock, ~(y => m => l => v => In.SandAt(y, m, l, v)), ~(y => In.sand_site(y)), ~(y => l => In.SandShut(y, l)), d9(f, x, s8, w8), 1n, b, fl)) -> Sands(f, x, b, s8, w8):
  match fl:
    case B.Fill{+r, +k, +w}:
      (+load, h1) = h
      (p, h2) = h1
      (+sum, sh) = h2
      sand_at(f, x, b, s8, w8, r, k, load, w, is0, sum, sh, p)

def coals(+f: Da.Fix, +x: Da.Past, +a: Nat, +dn: Da.Dawn(f, x), +fm: Da.Firm(f)) -> Coals(f, x, a):
  coal_from(f, x, a, fill8(f, x, a), {==}, In.coal_fills(d8(f, x), 1n, a, Da.coal_firm(f, x, fm, dn)))

def sands(+f: Da.Fix, +x: Da.Past, +b: Nat, +s8: Th.Strip, +w8: Bool, +dn: Da.Dawn(f, x), +fm: Da.Firm(f)) -> Sands(f, x, b, s8, w8):
  sand_from(f, x, b, s8, w8, fill9(f, x, b, In.coal_work(d8(f, x), s8, w8)), {==}, In.sand_fills(d9(f, x, s8, w8), 1n, b, Da.sand_firm(f, x, fm, dn)))

# ---- The machine's tick ----

# c, d: the items that come, l, m: the items that wait.
def state(+x: Da.Past, +l: Nat, +m: Nat) -> B.State:
  B.State{Th.cells(Da.dawn(x)), Da.x_todo(x), [l, m], Da.x_clock(x), Da.x_warm(x), False{}}

def live(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool) -> B.Live:
  B.Live{Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)}

def shut_down(+f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work) -> B.After:
  B.close(B.Pour{[Nat.min(r8, 5n), Nat.min(r9, 5n)], P.plus(k8, 0n), P.plus(k9, 0n), w}, B.later(Da.x_clock(x)), False{})

def with9(+f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, fl: B.Fill) -> B.After:
  match fl:
    case B.Fill{+r9, +k9, +w}:
      shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), w))

def with8(+f: Da.Fix, +x: Da.Past, +m: Nat, +d: Bool, fl: B.Fill) -> B.After:
  match fl:
    case B.Fill{+r8, +k8, +w}:
      with9(f, x, r8, k8, fill9(f, x, Nat.add(M.ones(d), m), w))

def by9(+f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, +w0: B.Work, +fl: B.Fill) -> {B.close(B.ran(Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), B.absorb(B.capped(1n, fl), B.Pour{[Nat.min(r8, 5n)], P.plus(k8, 0n), 0n, w0}, M.Sand{})), B.later(Da.x_clock(x)), False{}) == with9(f, x, r8, k8, fl) : B.After}:
  match fl:
    case B.Fill{+r9, +k9, +w}:
      {==}

def feed9(+d: Bool) -> B.Feed:
  B.Feed{Some{2n}, Game.North{}, 8n, M.Sand{}, R.Rate{M.ones(d), 0n}}

def by8(+f: Da.Fix, +x: Da.Past, +m: Nat, +d: Bool, +w0: B.Work, +fl: B.Fill) -> {B.close(B.ran(Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), B.pour([feed9(d)], Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), [m], B.absorb(B.capped(1n, fl), B.Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))), B.later(Da.x_clock(x)), False{}) == with8(f, x, m, d, fl) : B.After}:
  match fl:
    case B.Fill{+r8, +k8, +w}:
      by9(f, x, r8, k8, w, fill9(f, x, Nat.add(M.ones(d), m), w))

def tick_with(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool) -> {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)) == with8(f, x, m, d, fill8(f, x, Nat.add(M.ones(c), l))) : B.After}:
  by8(f, x, m, d, Th.work_at(Da.dawn(x), Da.x_todo(x)), fill8(f, x, Nat.add(M.ones(c), l)))

# After the feeds.
def fed_tick(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +e8: {fill8(f, x, Nat.add(M.ones(c), l)) == B.Fill{r8, k8, In.coal_work(d8(f, x), s8, w8)} : B.Fill},
  +e9: {fill9(f, x, Nat.add(M.ones(d), m), In.coal_work(d8(f, x), s8, w8)) == B.Fill{r9, k9, Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9))} : B.Fill}) ->
    {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)) == shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9)))) : B.After}:
  Equal.trans(B.After, B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)), with8(f, x, m, d, fill8(f, x, Nat.add(M.ones(c), l))), shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9)))), tick_with(f, x, l, m, c, d),
    Equal.trans(B.After, with8(f, x, m, d, fill8(f, x, Nat.add(M.ones(c), l))), with9(f, x, r8, k8, fill9(f, x, Nat.add(M.ones(d), m), In.coal_work(d8(f, x), s8, w8))), shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9)))),
      Equal.cong(B.Fill, B.After, y => with8(f, x, m, d, y), fill8(f, x, Nat.add(M.ones(c), l)), B.Fill{r8, k8, In.coal_work(d8(f, x), s8, w8)}, e8),
      Equal.cong(B.Fill, B.After, y => with9(f, x, r8, k8, y), fill9(f, x, Nat.add(M.ones(d), m), In.coal_work(d8(f, x), s8, w8)), B.Fill{r9, k9, Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9))}, e9)))

# What waits after the tick does not depend on the updates.
def levels_shut(+f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work) -> {S.levels_of(S.state_of(shut_down(f, x, r8, k8, r9, k9, w))) == [Nat.min(r8, 5n), Nat.min(r9, 5n)] : +List<Nat>}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

# After the updates.
def over_tick(+f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work, +z: Th.Z, +hc: Nat, +hs: Nat, +ag: Nat, +e: {B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), w) == Th.work_at(z, Nil{}) : B.Work}) ->
    {shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), w)) == B.After{state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After}:
  Equal.cong(B.Work, B.After, y => shut_down(f, x, r8, k8, r9, k9, y), B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), w), Th.work_at(z, Nil{}), e)

def facts_hold(+e: Th.Env, +n: Nat, +z: Th.Z, +todo: +List<Nat>, +g: Th.Gear(e), +fa: Th.Facts(e, n, z, todo)) -> Th.Holds(e, n, Th.work_at(z, todo)):
  (z, (todo, ({==}, (g, fa))))

def over_by(+fuel: Nat, +e: Th.Env, +w: B.Work, +ps: +List<B.Part>, +k: B.Tick, +ep: {Or.parts_of(Th.hall(e)) == ps : +List<B.Part>}, +ek: {Or.tick_of(Th.hall(e)) == k : B.Tick}, +h: Th.Holds(e, fuel, w)) -> Th.Over(e, B.run(fuel, ps, k, w)):
  %ep : Th.Over(e, B.run(fuel, _, k, w))
  %ek : Th.Over(e, B.run(fuel, Or.parts_of(Th.hall(e)), _, w))
  Th.loop_is(fuel, e, w, h)

def facts_in(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +yg: Da.Young2(f, x, s9, hs, ag), +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +g8: In.CoalGrew(d8(f, x), k8, s8, w8), +g9: In.SandGrew(d8(f, x), k9, s9, w9),
  cc: Arr.Arrival(Da.x_gc(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), k8, hc, In.CoalShut(d8(f, x), Th.s_load(s8))), cs: Arr.Arrival(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, hs, In.SandShut(d8(f, x), Th.s_load(s9)))) ->
    Th.Facts(Da.env(f, x, hc, hs, ag), 40n, In.with_sand(In.with_coal(Da.dawn(x), s8), s9), M.wake(w9, 2n, M.wake(w8, 6n, Da.x_todo(x)))):
  Da.fed_facts(f, x, k8, s8, w8, k9, s9, w9, dn, g8, g9, hc, hs, ag, fm, yg, cc, cs)

def holds_in(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +yg: Da.Young2(f, x, s9, hs, ag), +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +g8: In.CoalGrew(d8(f, x), k8, s8, w8), +g9: In.SandGrew(d8(f, x), k9, s9, w9),
  cc: Arr.Arrival(Da.x_gc(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), k8, hc, In.CoalShut(d8(f, x), Th.s_load(s8))), cs: Arr.Arrival(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, hs, In.SandShut(d8(f, x), Th.s_load(s9)))) ->
    Th.Holds(Da.env(f, x, hc, hs, ag), 40n, Th.work_at(z_in(x, s8, s9), todo_in(x, w8, w9))):
  facts_hold(Da.env(f, x, hc, hs, ag), 40n, z_in(x, s8, s9), todo_in(x, w8, w9), Da.gear_dawn(f, x, hc, hs, ag, fm, M.fst(T.Le(ag, 18n), M.Both(T.Le(Nat.mul(ag, Da.f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s9)) == 0n : Nat}, Gb.Young(Da.ladder(ag), Th.s_load(s9)))), yg)), facts_in(f, x, hc, hs, ag, r8, k8, s8, w8, r9, k9, s9, w9, yg, dn, fm, g8, g9, cc, cs))

def over_in(+n: Nat, +f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +ag: Nat, +w: B.Work, +h: Th.Holds(Da.env(f, x, hc, hs, ag), n, w)) -> Th.Over(Da.env(f, x, hc, hs, ag), B.run(n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), w)):
  over_by(n, Da.env(f, x, hc, hs, ag), w, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), {==}, {==}, h)
