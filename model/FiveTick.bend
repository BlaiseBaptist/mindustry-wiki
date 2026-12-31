import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBoard.bend as P5
import ./FiveKay.bend as Co
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveIn.bend as In
import ./FivePour.bend as Po
import ./FiveRun.bend as Ru
import ./FiveSandIn.bend as Sd
import ./FiveState.bend as F
import ./FiveTurn.bend as Tn
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./Ports.bend as P
import ./Rate.bend as R
import ./Stock.bend as St
import ./Timing.bend as T

# One tick of the print with five smelters, whole: from the state between two
# ticks to the next one, with the record of all visits. No smelter is full.

# l, m: the coal and the sand that wait at the inlets.
def state(+b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat) -> B.State:
  B.State{F.cells(b, Du.clean(z)), todo, [l, m], c, F.had_of(b), False{}}

def plant(+f: Du.Fix, +x: Bool, +y: Bool) -> B.Plant:
  P5.plant(Du.f_t(f), Du.f_l(f), R.Rate{M.ones(x), 0n}, R.Rate{M.ones(y), 0n})

def shut_down(+c: Nat, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work) -> B.After:
  B.close(B.Pour{[Nat.min(r8, 5n), Nat.min(r9, 5n)], P.plus(k8, 0n), P.plus(k9, 0n), w}, B.later(c), False{})

def with9(+f: Du.Fix, +b: F.Beat, +c: Nat, +r8: Nat, +k8: Nat, fl: B.Fill) -> B.After:
  match fl:
    case B.Fill{+r9, +k9, +w}:
      shut_down(c, r8, k8, r9, k9, B.run(88n, Po.ps(f), Po.tk(b, c), w))

def with8(+f: Du.Fix, +b: F.Beat, +c: Nat, +m: Nat, +y: Bool, fl: B.Fill) -> B.After:
  match fl:
    case B.Fill{+r8, +k8, +w}:
      with9(f, b, c, r8, k8, Po.fill14(f, b, c, Nat.add(M.ones(y), m), w))

def by9(+f: Du.Fix, +b: F.Beat, +c: Nat, +r8: Nat, +k8: Nat, +w0: B.Work, +fl: B.Fill) -> {B.close(B.ran(Po.ps(f), Po.tk(b, c), B.absorb(B.capped(1n, fl), B.Pour{[Nat.min(r8, 5n)], P.plus(k8, 0n), 0n, w0}, M.Sand{})), B.later(c), False{}) == with9(f, b, c, r8, k8, fl) : B.After}:
  match fl:
    case B.Fill{+r9, +k9, +w}:
      {==}

def feed14(+y: Bool) -> B.Feed:
  B.Feed{Some{14n}, Game.South{}, 18n, M.Sand{}, R.Rate{M.ones(y), 0n}}

def by8(+f: Du.Fix, +b: F.Beat, +c: Nat, +m: Nat, +y: Bool, +w0: B.Work, +fl: B.Fill) -> {B.close(B.ran(Po.ps(f), Po.tk(b, c), B.pour([feed14(y)], Po.ps(f), Po.tk(b, c), [m], B.absorb(B.capped(1n, fl), B.Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))), B.later(c), False{}) == with8(f, b, c, m, y, fl) : B.After}:
  match fl:
    case B.Fill{+r8, +k8, +w}:
      by9(f, b, c, r8, k8, w, Po.fill14(f, b, c, Nat.add(M.ones(y), m), w))

def tick_with(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat, +x: Bool, +y: Bool) -> {B.tick(plant(f, x, y), state(b, c, z, todo, l, m)) == with8(f, b, c, m, y, Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l))) : B.After}:
  by8(f, b, c, m, y, F.work_at(b, Du.clean(z), todo), Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l)))

# The print after both feeds.
def z_in(+z: F.Z, +s: F.Strip, +k9: Nat) -> F.Z:
  Sd.grow(k9, Po.coal_z(z, s))

def fed_tick(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat, +x: Bool, +y: Bool, +r8: Nat, +k8: Nat, +w8: B.Work, +r9: Nat, +k9: Nat, +w9: B.Work, +e8: {Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l)) == B.Fill{r8, k8, w8} : B.Fill},
  +e9: {Po.fill14(f, b, c, Nat.add(M.ones(y), m), w8) == B.Fill{r9, k9, w9} : B.Fill}) -> {B.tick(plant(f, x, y), state(b, c, z, todo, l, m)) == shut_down(c, r8, k8, r9, k9, B.run(88n, Po.ps(f), Po.tk(b, c), w9)) : B.After}:
  Equal.trans(B.After, B.tick(plant(f, x, y), state(b, c, z, todo, l, m)), with8(f, b, c, m, y, Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l))), shut_down(c, r8, k8, r9, k9, B.run(88n, Po.ps(f), Po.tk(b, c), w9)), tick_with(f, b, c, z, todo, l, m, x, y),
    Equal.trans(B.After, with8(f, b, c, m, y, Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l))), with9(f, b, c, r8, k8, Po.fill14(f, b, c, Nat.add(M.ones(y), m), w8)), shut_down(c, r8, k8, r9, k9, B.run(88n, Po.ps(f), Po.tk(b, c), w9)),
      Equal.cong(B.Fill, B.After, v => with8(f, b, c, m, y, v), Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l)), B.Fill{r8, k8, w8}, e8),
      Equal.cong(B.Fill, B.After, v => with9(f, b, c, r8, k8, v), Po.fill14(f, b, c, Nat.add(M.ones(y), m), w8), B.Fill{r9, k9, w9}, e9)))

# After the visits: the state for the next tick.
def next_state(+b: F.Beat, +c: Nat, +z2: F.Z, +r8: Nat, +r9: Nat) -> B.State:
  state(F.after(b), B.later(c), z2, Tn.back(F.z_done(z2)), Nat.min(r8, 5n), Nat.min(r9, 5n))

def had_after(b: F.Beat) -> {True{} == F.had_of(F.after(b)) : Bool}:
  match b:
    case F.Cold{}:
      {==}
    case F.Rest{}:
      {==}
    case F.Go{}:
      {==}

def closed(+c: Nat, +todo: +List<Nat>, +l: Nat, +m: Nat, +so: Nat, +kc: Nat, +ks: Nat, +cs: +List<B.Cell>, +h: Bool) -> B.After:
  B.After{B.State{cs, todo, [l, m], c, h, False{}}, M.Report{so, kc, ks}}

def over_tick(+b: F.Beat, +c: Nat, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work, +z2: F.Z, +e: {w == F.work_at(b, z2, Nil{}) : B.Work}, +sn: {F.k_seen(F.z_y(z2)) == True{} : Bool}) ->
    {shut_down(c, r8, k8, r9, k9, w) == B.After{next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After}:
  %Equal.sym(B.Work, w, F.work_at(b, z2, Nil{}), e) : {shut_down(c, r8, k8, r9, k9, _) == B.After{next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After}
  %had_after(b) : {shut_down(c, r8, k8, r9, k9, F.work_at(b, z2, Nil{})) == closed(B.later(c), Tn.back(F.z_done(z2)), Nat.min(r8, 5n), Nat.min(r9, 5n), F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n), F.cells(F.after(b), Du.clean(z2)), _) : B.After}
  %Equal.sym(+List<B.Cell>, F.cells(F.after(b), Du.clean(z2)), F.cells(b, z2), Du.cells_same(b, z2, sn)) : {shut_down(c, r8, k8, r9, k9, F.work_at(b, z2, Nil{})) == closed(B.later(c), Tn.back(F.z_done(z2)), Nat.min(r8, 5n), Nat.min(r9, 5n), F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n), _, True{}) : B.After}
  {==}

# ---- The whole tick ----

# r8, k8: the coal that waits and that came in, s: the coal belt then, r9, k9: the
# same for sand, ms: the visits, z2: the print after them.
def Went(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat, +x: Bool, +y: Bool, +r8: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +r9: Nat, +k9: Nat, +ms: +List<Ff.Mark>, +z2: F.Z) -> Data:
  M.Both({B.tick(plant(f, x, y), state(b, c, z, todo, l, m)) == B.After{next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After},
    M.Both(Po.Coal13(f, b, c, z, todo, Nat.add(M.ones(x), l), r8, k8, s, woke), M.Both(M.Both({Nat.add(r9, k9) == Nat.add(M.ones(y), m) : Nat}, M.Both(Sd.Kept(k9, F.k_n(F.z_y(z))), St.OneOf(T.Le(1n+r9, 1n), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))))),
      M.Both(Du.Dawn(f, F.after(b), B.later(c), z2, Tn.back(F.z_done(z2))), M.Both(Ff.Facts(Du.env(f, b, c), Ff.core(z2), F.z_done(z2), Nil{}), Ff.Runs(Du.env(f, b, c), ms, z_in(z, s, k9), z2))))))

def Day(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat, +x: Bool, +y: Bool) -> Data:
  Sigma<&2, &2, Nat, +r8 => Sigma<&2, &2, Nat, +k8 => Sigma<&2, &2, F.Strip, +s => Sigma<&2, &2, Bool, +woke => Sigma<&2, &2, Nat, +r9 => Sigma<&2, &2, Nat, +k9 => Sigma<&2, &2, +List<Ff.Mark>, +ms => Sigma<&2, &2, F.Z, +z2 =>
    Went(f, b, c, z, todo, l, m, x, y, r8, k8, s, woke, r9, k9, ms, z2)>>>>>>>>

def fuel_in(+e: Ff.Env, +c: Ff.Core, +todo: +List<Nat>, fa: Ff.Facts(e, c, Nil{}, todo)) -> Ff.Fuel(88n, c, todo):
  (+od, r) = fa
  (+on, r2) = r
  Tn.fuel_all(c, todo, Nil{}, od, on)

def holds_in(+e: Ff.Env, +z: F.Z, +todo: +List<Nat>, +n0: {F.z_done(z) == Nil{} : +List<Nat>}, +fa: Ff.Facts(e, Ff.core(z), Nil{}, todo)) -> Ff.Holds(e, 88n, z, F.work_at(Ff.e_b(e), z, todo)):
  (z, (todo, (Nil{}, ({==}, ((%Equal.sym(+List<Nat>, F.z_done(z), Nil{}, n0) : Ff.Facts(e, Ff.core(z), _, todo)
    fa), (fuel_in(e, Ff.core(z), todo, fa), {==}))))))

def Coal13b(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +r: Nat, +k: Nat, +s: F.Strip, +woke: Bool) -> Data:
  M.Both(In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k, F.z_k(z), s, woke), M.Both({Nat.add(r, k) == a : Nat}, St.OneOf(T.Le(1n+r, 1n), In.CoalShut(Po.dock(f, b, c, z, todo), F.s_load(s)))))

def grew_of(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +r: Nat, +k: Nat, +s: F.Strip, +woke: Bool, h: Po.Coal13(f, b, c, z, todo, a, r, k, s, woke)) -> In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k, F.z_k(z), s, woke):
  (e, q) = h
  (g, r1) = q
  g

def six_most(y: Bool, +m: Nat, +h: T.Le(m, 5n)) -> T.Le(Nat.add(M.ones(y), m), 6n):
  match y:
    case True{}:
      h
    case False{}:
      A.le_trans(m, 5n, 6n, h, {==})

def facts_of(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, dn: Du.Dawn(f, b, c, z, todo)) -> Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo):
  (h, q) = dn
  (fa, lw) = q
  fa

def one_of(-X: Data, -Y: Data, h: X | Y) -> St.OneOf(X, Y):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{a}:
      Inr{a}

def day_end(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat, +x: Bool, +y: Bool, +hc: T.Le(c, 19n), +r8: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +c13: Po.Coal13(f, b, c, z, todo, Nat.add(M.ones(x), l), r8, k8, s, woke), +r9: Nat, +k9: Nat,
  +e8: {Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l)) == B.Fill{r8, k8, F.work_at(b, Po.coal_z(z, s), M.wake(woke, 13n, todo))} : B.Fill},
  +e9: {Po.fill14(f, b, c, Nat.add(M.ones(y), m), F.work_at(b, Po.coal_z(z, s), M.wake(woke, 13n, todo))) == B.Fill{r9, k9, F.work_at(b, z_in(z, s, k9), M.wake(woke, 13n, todo))} : B.Fill}, +su: {Nat.add(r9, k9) == Nat.add(M.ones(y), m) : Nat}, +ke: Sd.Kept(k9, F.k_n(F.z_y(z))),
  sh: T.Le(1n+r9, 1n) | T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z)))), o: Ru.Over(Du.env(f, b, c), z_in(z, s, k9), B.run(88n, Po.ps(f), Po.tk(b, c), F.work_at(b, z_in(z, s, k9), M.wake(woke, 13n, todo))))) -> Day(f, b, c, z, todo, l, m, x, y):
  (+z2, o1) = o
  (+ms, o2) = o1
  (+ew, o3) = o2
  (+fa, runs) = o3
  +ni = {Du.night(f, b, c, z2, hc, fa) : Du.Night(f, b, c, z2)}
  (r8, (k8, (s, (woke, (r9, (k9, (ms, (z2, (Equal.trans(B.After, B.tick(plant(f, x, y), state(b, c, z, todo, l, m)), shut_down(c, r8, k8, r9, k9, B.run(88n, Po.ps(f), Po.tk(b, c), F.work_at(b, z_in(z, s, k9), M.wake(woke, 13n, todo)))), B.After{next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}},
      fed_tick(f, b, c, z, todo, l, m, x, y, r8, k8, F.work_at(b, Po.coal_z(z, s), M.wake(woke, 13n, todo)), r9, k9, F.work_at(b, z_in(z, s, k9), M.wake(woke, 13n, todo)), e8, e9),
      over_tick(b, c, r8, k8, r9, k9, B.run(88n, Po.ps(f), Po.tk(b, c), F.work_at(b, z_in(z, s, k9), M.wake(woke, 13n, todo))), z2, ew, M.snd(Du.Dawn(f, F.after(b), B.later(c), z2, Tn.back(F.z_done(z2))), {F.k_seen(F.z_y(z2)) == True{} : Bool}, ni))),
    (c13, ((su, (ke, one_of(T.Le(1n+r9, 1n), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z)))), sh))), (M.fst(Du.Dawn(f, F.after(b), B.later(c), z2, Tn.back(F.z_done(z2))), {F.k_seen(F.z_y(z2)) == True{} : Bool}, ni), (fa, runs)))))))))))))

def day_sand(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat, +x: Bool, +y: Bool, +fm: Du.Firm(f), +hc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo), +r8: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +c13: Po.Coal13(f, b, c, z, todo, Nat.add(M.ones(x), l), r8, k8, s, woke),
  g: Sd.Grown(b, Po.coal_z(z, s), M.wake(woke, 13n, todo), Nat.add(Nat.add(M.ones(y), m), 0n), Po.fill14(f, b, c, Nat.add(M.ones(y), m), F.work_at(b, Po.coal_z(z, s), M.wake(woke, 13n, todo))))) -> Day(f, b, c, z, todo, l, m, x, y):
  (+r9, g1) = g
  (+k9, g2) = g1
  (+e9, g3) = g2
  (+su, g4) = g3
  (+ke, sh) = g4
  day_end(f, b, c, z, todo, l, m, x, y, hc, r8, k8, s, woke, c13, r9, k9, M.fst({Po.fill13(f, b, c, z, todo, Nat.add(M.ones(x), l)) == B.Fill{r8, k8, F.work_at(b, Po.coal_z(z, s), M.wake(woke, 13n, todo))} : B.Fill}, Coal13b(f, b, c, z, todo, Nat.add(M.ones(x), l), r8, k8, s, woke), c13), e9,
    (%A.add_zero(Nat.add(M.ones(y), m)) : {Nat.add(r9, k9) == _ : Nat}
      su), ke, sh,
    Ru.run_over(88n, Du.env(f, b, c), z_in(z, s, k9), F.work_at(b, z_in(z, s, k9), M.wake(woke, 13n, todo)), Du.gear(f, b, c, fm, hc),
      holds_in(Du.env(f, b, c), z_in(z, s, k9), M.wake(woke, 13n, todo), {==}, Po.fed_facts(k8, Du.env(f, b, c), F.p_made(F.z_a(z)), F.p_made(F.z_r(z)), F.p_made(F.z_h(z)), F.p_made(F.z_l(z)), F.p_made(F.z_e(z)), F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z)), F.z_c(z), F.z_j(z), F.z_i(z), F.z_k(z), F.z_n1(z), F.z_n2(z), F.z_u(z), F.z_v(z), False{}, todo, s, woke, grew_of(f, b, c, z, todo, Nat.add(M.ones(x), l), r8, k8, s, woke, c13), fa))))

def day_coal(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +l: Nat, +m: Nat, +x: Bool, +y: Bool, +fm: Du.Firm(f), +hc: T.Le(c, 19n), +hm: T.Le(m, 5n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo), h: Po.Coals(f, b, c, z, todo, Nat.add(M.ones(x), l))) -> Day(f, b, c, z, todo, l, m, x, y):
  (+r8, h1) = h
  (+k8, h2) = h1
  (+s, h3) = h2
  (+woke, c13) = h3
  day_sand(f, b, c, z, todo, l, m, x, y, fm, hc, fa, r8, k8, s, woke, c13, Sd.grown(6n, Du.f_t(f), Du.f_l(f), Po.tk(b, c), b, Po.coal_z(z, s), M.wake(woke, 13n, todo), Nat.add(M.ones(y), m), 0n, six_most(y, m, hm), Inl{{==}}))

# A tick with x coal and y sand at the inlets.
law day:
  for +f: Du.Fix
  for +b: F.Beat
  for +c: Nat
  for +z: F.Z
  for +todo: +List<Nat>
  for +l: Nat
  for +m: Nat
  for +x: Bool
  for +y: Bool
  for +fm: Du.Firm(f)
  for +dn: Du.Dawn(f, b, c, z, todo)
  for +hm: T.Le(m, 5n)
  Day(f, b, c, z, todo, l, m, x, y)

def day(f, b, c, z, todo, l, m, x, y, fm, dn, hm):
  day_coal(f, b, c, z, todo, l, m, x, y, fm, M.fst(T.Le(c, 19n), M.Both(Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo), {F.s_low(F.z_k(z)) == Dr.lowest(F.s_load(F.z_k(z))) : U32}), dn), hm, facts_of(f, b, c, z, todo, dn), Po.coals(f, b, c, z, todo, Nat.add(M.ones(x), l), fm, dn))
