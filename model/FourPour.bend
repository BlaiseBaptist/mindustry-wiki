import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourBoard.bend as F
import ./FourDawn.bend as Da
import ./FourDusk.bend as Du
import ./FourFacts.bend as Ff
import ./FourFeed.bend as Fe
import ./FourMoves.bend as Fm
import ./FourRun.bend as Ru
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the 24-tile print, from the state between two ticks to the next one,
# for one item or none at each inlet: the feeds (FourFeed), the updates (FourRun)
# and the end of the tick (FourDusk). After model/ThreePour.bend of
# claude/bend2-three 5a1cb2b.

def fill8(+f: Da.Fix, +x: Da.Past, +a: Nat) -> B.Fill:
  Fe.go(6n, En.Coal{}, Da.f_t(f), Da.f_l(f), Da.tick(x), B.Fill{a, 0n, F.work_at(Da.p_b(x), Da.dawn(x), Da.p_todo(x))})

def fill9(+f: Da.Fix, +x: Da.Past, +a: Nat, +w: B.Work) -> B.Fill:
  Fe.go(6n, En.Sand{}, Da.f_t(f), Da.f_l(f), Da.tick(x), B.Fill{a, 0n, w})

def Coals(+f: Da.Fix, +x: Da.Past, +a: Nat) -> Type:
  Fe.Grown(En.Coal{}, Da.p_b(x), Da.dawn(x), Da.p_todo(x), a, fill8(f, x, a))

def Sands(+f: Da.Fix, +x: Da.Past, +a: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides) -> Type:
  Fe.Grown(En.Sand{}, Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x), a, fill9(f, x, a, F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x))))

def ten_coal(+f: Da.Fix, +x: Da.Past, +dn: Da.Dawn(f, x)) -> T.Le(F.k_n(F.z_x(Da.p_z(x))), 10n):
  M.snd(T.Le(F.k_n(F.z_p(Da.p_z(x))), 10n), T.Le(F.k_n(F.z_x(Da.p_z(x))), 10n), Da.dawn_coal_ten(f, x, dn))

def ten_sand(+f: Da.Fix, +x: Da.Past, +dn: Da.Dawn(f, x)) -> T.Le(F.k_n(F.z_y(Da.p_z(x))), 10n):
  M.snd(T.Le(F.k_n(F.z_q(Da.p_z(x))), 10n), T.Le(F.k_n(F.z_y(Da.p_z(x))), 10n), Da.dawn_sand_ten(f, x, dn))

def none_in(o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>) -> {F.work_at(b, z, todo) == F.work_at(b, Fe.grow(o, 0n, F.z_f1(z), F.z_f2(z), z), todo) : B.Work}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def fill_from(+o: En.Ore, +t: M.Timing, +l: B.Luck, +k: B.Tick, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +le: T.Le(a, 6n), +ten: T.Le(F.k_n(F.head(o, z)), 10n)) -> Fe.Grown(o, b, z, todo, a, Fe.go(6n, o, t, l, k, B.Fill{a, 0n, F.work_at(b, z, todo)})):
  Fe.grown_as(o, b, z, todo, Nat.add(a, 0n), a, Fe.go(6n, o, t, l, k, B.Fill{a, 0n, F.work_at(b, Fe.grow(o, 0n, F.z_f1(z), F.z_f2(z), z), todo)}), Fe.go(6n, o, t, l, k, B.Fill{a, 0n, F.work_at(b, z, todo)}),
    Equal.cong(B.Work, B.Fill, w => Fe.go(6n, o, t, l, k, B.Fill{a, 0n, w}), F.work_at(b, z, todo), F.work_at(b, Fe.grow(o, 0n, F.z_f1(z), F.z_f2(z), z), todo), none_in(o, b, z, todo)),
    A.add_zero(a), Fe.grown(6n, o, t, l, k, b, z, todo, a, 0n, F.z_f1(z), F.z_f2(z), le, ten))

def six(c: Bool, +l: Nat, +h: T.Le(l, 5n)) -> T.Le(Nat.add(M.ones(c), l), 6n):
  match c:
    case True{}:
      h
    case False{}:
      A.le_trans(l, 5n, 6n, h, {==})

def coals(+f: Da.Fix, +x: Da.Past, +a: Nat, +dn: Da.Dawn(f, x), +le: T.Le(a, 6n)) -> Coals(f, x, a):
  fill_from(En.Coal{}, Da.f_t(f), Da.f_l(f), Da.tick(x), Da.p_b(x), Da.dawn(x), Da.p_todo(x), a, le, ten_coal(f, x, dn))

def sands(+f: Da.Fix, +x: Da.Past, +a: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +dn: Da.Dawn(f, x), +le: T.Le(a, 6n)) -> Sands(f, x, a, k8, g1, g2):
  fill_from(En.Sand{}, Da.f_t(f), Da.f_l(f), Da.tick(x), Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x), a, le, ten_sand(f, x, dn))

# ---- The machine's tick ----

# c, d: the items that come, l, m: the items that wait.
def state(+x: Da.Past, +l: Nat, +m: Nat) -> B.State:
  B.State{F.cells(Da.p_b(x), Da.dawn(x)), Da.p_todo(x), [l, m], Da.p_clock(x), F.had_of(Da.p_b(x)), False{}}

def live(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool) -> B.Live:
  B.Live{F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)}

def shut_down(+x: Da.Past, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work) -> B.After:
  B.close(B.Pour{[Nat.min(r8, 5n), Nat.min(r9, 5n)], P.plus(k8, 0n), P.plus(k9, 0n), w}, B.later(Da.p_clock(x)), False{})

def with9(+f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, fl: B.Fill) -> B.After:
  match fl:
    case B.Fill{+r9, +k9, +w}:
      shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), w))

def with8(+f: Da.Fix, +x: Da.Past, +m: Nat, +d: Bool, fl: B.Fill) -> B.After:
  match fl:
    case B.Fill{+r8, +k8, +w}:
      with9(f, x, r8, k8, fill9(f, x, Nat.add(M.ones(d), m), w))

def by9(+f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, +w0: B.Work, +fl: B.Fill) -> {B.close(B.ran(F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), B.absorb(B.capped(1n, fl), B.Pour{[Nat.min(r8, 5n)], P.plus(k8, 0n), 0n, w0}, M.Sand{})), B.later(Da.p_clock(x)), False{}) == with9(f, x, r8, k8, fl) : B.After}:
  match fl:
    case B.Fill{+r9, +k9, +w}:
      {==}

def feed9(+d: Bool) -> B.Feed:
  B.Feed{Some{12n}, Game.North{}, 14n, M.Sand{}, R.Rate{M.ones(d), 0n}}

def by8(+f: Da.Fix, +x: Da.Past, +m: Nat, +d: Bool, +w0: B.Work, +fl: B.Fill) -> {B.close(B.ran(F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), B.pour([feed9(d)], F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), [m], B.absorb(B.capped(1n, fl), B.Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))), B.later(Da.p_clock(x)), False{}) == with8(f, x, m, d, fl) : B.After}:
  match fl:
    case B.Fill{+r8, +k8, +w}:
      by9(f, x, r8, k8, w, fill9(f, x, Nat.add(M.ones(d), m), w))

def tick_with(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool) -> {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)) == with8(f, x, m, d, fill8(f, x, Nat.add(M.ones(c), l))) : B.After}:
  by8(f, x, m, d, F.work_at(Da.p_b(x), Da.dawn(x), Da.p_todo(x)), fill8(f, x, Nat.add(M.ones(c), l)))

# After the feeds.
def fed_tick(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +e8: {fill8(f, x, Nat.add(M.ones(c), l)) == B.Fill{r8, k8, F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x))} : B.Fill},
  +e9: {fill9(f, x, Nat.add(M.ones(d), m), F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x))) == B.Fill{r9, k9, F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x))} : B.Fill}) ->
    {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)) == shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))) : B.After}:
  Equal.trans(B.After, B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), state(x, l, m)), with8(f, x, m, d, fill8(f, x, Nat.add(M.ones(c), l))), shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))), tick_with(f, x, l, m, c, d),
    Equal.trans(B.After, with8(f, x, m, d, fill8(f, x, Nat.add(M.ones(c), l))), with9(f, x, r8, k8, fill9(f, x, Nat.add(M.ones(d), m), F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x)))), shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))),
      Equal.cong(B.Fill, B.After, y => with8(f, x, m, d, y), fill8(f, x, Nat.add(M.ones(c), l)), B.Fill{r8, k8, F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x))}, e8),
      Equal.cong(B.Fill, B.After, y => with9(f, x, r8, k8, y), fill9(f, x, Nat.add(M.ones(d), m), F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x))), B.Fill{r9, k9, F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x))}, e9)))

# ---- The end of the tick ----

def seen_link(+o: En.Ore, +b: F.Beat, +k: F.Tank, +e: {F.k_seen(k) == True{} : Bool}) -> {F.link_cell(o, b, k) == F.link_cell(o, F.after(b), Da.fresh_tank(k)) : B.Cell}:
  %Equal.sym(Bool, F.k_seen(k), True{}, e) : {F.link_at(o, F.now_of(_, b), k) == F.link_cell(o, F.after(b), Da.fresh_tank(k)) : B.Cell}
  {==}

def two_links(+z: F.Z, +c1: B.Cell, +c2: B.Cell) -> +List<B.Cell>:
  [F.smelt(F.z_a(z)), F.smelt(F.z_c(z)), F.smelt(F.z_d(z)), F.smelt(F.z_e(z)), F.end_cell(En.Coal{}, F.z_p(z)), F.end_cell(En.Sand{}, F.z_q(z)), F.flips(F.z_f1(z)), F.flips(F.z_f2(z)), F.belt_of(F.z_h1(z)), F.belt_of(F.z_h2(z)),
   B.Still{}, c1, c2, F.bare(F.z_n3(z)), F.bare(F.z_n4(z)), B.Still{}, B.Still{}]

# The cells are those of the next tick's start.
def cells_next(+b: F.Beat, +z: F.Z, +ex: {F.k_seen(F.z_x(z)) == True{} : Bool}, +ey: {F.k_seen(F.z_y(z)) == True{} : Bool}) -> {F.cells(b, z) == F.cells(F.after(b), Da.fresh(z)) : +List<B.Cell>}:
  Equal.trans(+List<B.Cell>, two_links(z, F.link_cell(En.Coal{}, b, F.z_x(z)), F.link_cell(En.Sand{}, b, F.z_y(z))), two_links(z, F.link_cell(En.Coal{}, F.after(b), Da.fresh_tank(F.z_x(z))), F.link_cell(En.Sand{}, b, F.z_y(z))), two_links(z, F.link_cell(En.Coal{}, F.after(b), Da.fresh_tank(F.z_x(z))), F.link_cell(En.Sand{}, F.after(b), Da.fresh_tank(F.z_y(z)))),
    Equal.cong(B.Cell, +List<B.Cell>, y => two_links(z, y, F.link_cell(En.Sand{}, b, F.z_y(z))), F.link_cell(En.Coal{}, b, F.z_x(z)), F.link_cell(En.Coal{}, F.after(b), Da.fresh_tank(F.z_x(z))), seen_link(En.Coal{}, b, F.z_x(z), ex)),
    Equal.cong(B.Cell, +List<B.Cell>, y => two_links(z, F.link_cell(En.Coal{}, F.after(b), Da.fresh_tank(F.z_x(z))), y), F.link_cell(En.Sand{}, b, F.z_y(z)), F.link_cell(En.Sand{}, F.after(b), Da.fresh_tank(F.z_y(z))), seen_link(En.Sand{}, b, F.z_y(z), ey)))

def had_next(b: F.Beat) -> {True{} == F.had_of(F.after(b)) : Bool}:
  match b:
    case F.Cold{}:
      {==}
    case F.Rest{}:
      {==}
    case F.Go{}:
      {==}

# What is left: the state after the tick and its report.
def left_of(+x: Da.Past, +hc: Nat, +hs: Nat, +z: F.Z, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat) -> B.After:
  B.After{state(Du.dusk(x, z, hc, hs), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{F.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}}

def end_at(+x: Da.Past, +hc: Nat, +hs: Nat, +z: F.Z, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +ex: {F.k_seen(F.z_x(z)) == True{} : Bool}, +ey: {F.k_seen(F.z_y(z)) == True{} : Bool}) ->
    {shut_down(x, r8, k8, r9, k9, F.work_at(Da.p_b(x), z, Nil{})) == left_of(x, hc, hs, z, r8, k8, r9, k9) : B.After}:
  %cells_next(Da.p_b(x), z, ex, ey) : {shut_down(x, r8, k8, r9, k9, F.work_at(Da.p_b(x), z, Nil{})) == B.After{B.State{_, List.reverse.go(&2, Nat, F.z_done(z), Nil{}), [Nat.min(r8, 5n), Nat.min(r9, 5n)], B.later(Da.p_clock(x)), F.had_of(F.after(Da.p_b(x))), False{}}, M.Report{F.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After}
  %had_next(Da.p_b(x)) : {shut_down(x, r8, k8, r9, k9, F.work_at(Da.p_b(x), z, Nil{})) == B.After{B.State{F.cells(Da.p_b(x), z), List.reverse.go(&2, Nat, F.z_done(z), Nil{}), [Nat.min(r8, 5n), Nat.min(r9, 5n)], B.later(Da.p_clock(x)), _, False{}}, M.Report{F.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After}
  {==}

def over_end(+x: Da.Past, +hc: Nat, +hs: Nat, +v: B.Work, +z: F.Z, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +ez: {v == F.work_at(Da.p_b(x), z, Nil{}) : B.Work}, +ex: {F.k_seen(F.z_x(z)) == True{} : Bool}, +ey: {F.k_seen(F.z_y(z)) == True{} : Bool}) ->
    {shut_down(x, r8, k8, r9, k9, v) == left_of(x, hc, hs, z, r8, k8, r9, k9) : B.After}:
  Equal.trans(B.After, shut_down(x, r8, k8, r9, k9, v), shut_down(x, r8, k8, r9, k9, F.work_at(Da.p_b(x), z, Nil{})), left_of(x, hc, hs, z, r8, k8, r9, k9),
    Equal.cong(B.Work, B.After, y => shut_down(x, r8, k8, r9, k9, y), v, F.work_at(Da.p_b(x), z, Nil{}), ez), end_at(x, hc, hs, z, r8, k8, r9, k9, ex, ey))

# ---- The updates ----

def facts_hold(+e: Ff.Env, +n: Nat, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +eb: {b == Ff.e_b(e) : F.Beat}, +g: Ff.Gear(e), +fa: Ff.Facts(e, z, todo), +fu: Ff.Fuel(n, z, todo)) -> Ff.Holds(e, n, F.work_at(b, z, todo)):
  (z, (todo, (Equal.cong(F.Beat, B.Work, y => F.work_at(y, z, todo), b, Ff.e_b(e), eb), (g, (fa, fu)))))

def over_by(+fuel: Nat, +e: Ff.Env, +w: B.Work, +ps: +List<B.Part>, +k: B.Tick, +ep: {Ff.plan(e) == ps : +List<B.Part>}, +ek: {Ff.e_k(e) == k : B.Tick}, +h: Ff.Holds(e, fuel, w)) -> Ru.Over(e, B.run(fuel, ps, k, w)):
  %ep : Ru.Over(e, B.run(fuel, _, k, w))
  %ek : Ru.Over(e, B.run(fuel, Ff.plan(e), _, w))
  Ru.run_over(fuel, e, w, h)

def over_in(+n: Nat, +f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +kc: Nat, +ks: Nat, +w: B.Work, +h: Ff.Holds(Da.env(f, x, hc, hs, kc, ks), n, w)) -> Ru.Over(Da.env(f, x, hc, hs, kc, ks), B.run(n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), w)):
  over_by(n, Da.env(f, x, hc, hs, kc, ks), w, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), {==}, {==}, h)
