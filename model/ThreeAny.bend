import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Rate.bend as R
import ./Stock.bend as St
import ./Table.bend as Tb
import ./ThreeDawn.bend as Da
import ./ThreeDusk.bend as Du
import ./ThreeFeed.bend as Fe
import ./ThreeGood.bend as G
import ./ThreePour.bend as Po
import ./ThreeRide.bend as Ri
import ./ThreeRuns.bend as Th
import ./ThreeTick.bend as Tk
import ./Timing.bend as T

# The 6x3 of 18 tiles and cost 192 with three smelters (ThreeGood.three) keeps
# up at every rate up to 4.5 silicon a second, however unevenly coal and sand
# come: the law three_any, with nothing left open.

# ---- The silicon in the print ----

def few_two(n: Nat, +h: T.Le(Nat.mul(36n, n), 86n)) -> T.Le(n, 2n):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n++x:
      T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{36n, T.Plus{T.K{3n}, T.V{0n}}}, T.K{86n}}], [x], (h, Unit{}), {==})

def few_one(n: Nat, +h: T.Le(Nat.mul(34n, n), 43n)) -> T.Le(n, 1n):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n++x:
      T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{34n, T.Plus{T.K{2n}, T.V{0n}}}, T.K{43n}}], [x], (h, Unit{}), {==})

def made_two(+n: Nat, +a: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(Nat.add(a, n), Nat.add(Nat.add(x, y), Nat.mul(2n, l))), +b: T.Le(x, 39n), +c: T.Le(y, 39n), +d: T.Le(l, 4n)) -> T.Le(n, 86n):
  T.lin(T.Claim{T.V{0n}, T.K{86n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Times{2n, T.V{4n}}}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{39n}}, T.Claim{T.V{4n}, T.K{4n}}, T.Claim{T.V{4n}, T.K{4n}}], [n, a, x, y, l], (h, (b, (c, (d, (d, Unit{}))))), {==})

def made_one(+n: Nat, +a: Nat, +x: Nat, +l: Nat, +h: T.Le(Nat.add(a, n), Nat.add(x, Nat.mul(1n, l))), +b: T.Le(x, 39n), +d: T.Le(l, 4n)) -> T.Le(n, 43n):
  T.lin(T.Claim{T.V{0n}, T.K{43n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{4n}}], [n, a, x, l], (h, (b, (d, Unit{}))), {==})

def nine(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +x: T.Le(Nat.add(a, b), 2n), +y: T.Le(c, 1n), +z: T.Le(d, 3n), +w: T.Le(e, 3n)) -> T.Le(Nat.add(Th.three(a, b, c), Th.three(d, e, 0n)), 9n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}, T.K{9n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{3n}}, T.Claim{T.V{4n}, T.K{3n}}], [a, b, c, d, e], (x, (y, (z, (w, Unit{})))), {==})

def left_low(+t: M.Timing, +c: Da.Cup, +h: Da.Ready(t, c)) -> T.Le(Da.c_left(c), 39n):
  Du.left_most(t, Da.c_left(c), Da.c_prog(c), Da.ready_craft(t, c, h))

def exit_held(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +top: Nat, x: Da.Exit(k, s, l, held, spare, top)) -> T.Le(Nat.add(Nat.mul(k, Dr.rear(Th.s_due(s))), held), Nat.add(spare, Nat.mul(k, l))):
  (a, r) = x
  (b, q) = r
  b

def exit_lag(+k: Nat, +s: Th.Strip, +l: Nat, +held: Nat, +spare: Nat, +c: Nat, x: Da.Exit(k, s, l, held, spare, B.rem5(c))) -> T.Le(l, 4n):
  (a, r) = x
  (b, q) = r
  (d, e) = q
  A.le_trans(l, B.rem5(c), 4n, e, Da.rem_most(c))

def silicon_nine(+f: Da.Fix, +x: Da.Past, +dn: Da.Dawn(f, x)) -> T.Le(Th.silicon(Da.dawn(x)), 9n):
  +a = Da.x_a(x)
  +b = Da.x_b(x)
  +c = Da.x_c(x)
  +t = Da.f_t(f)
  +o6 = {Da.dawn_o6(f, x, dn) : Da.Exit(2n, Da.x_out(x), Da.x_l6(x), Nat.mul(36n, Nat.add(Da.c_made(Da.x_a(x)), Da.c_made(Da.x_b(x)))), Nat.add(Da.c_left(Da.x_a(x)), Da.c_left(Da.x_b(x))), B.rem5(Da.x_clock(x)))}
  +o10 = {Da.dawn_o10(f, x, dn) : Da.Exit(1n, Da.x_side(x), Da.x_l10(x), Nat.mul(34n, Da.c_made(Da.x_c(x))), Da.c_left(Da.x_c(x)), B.rem5(Da.x_clock(x)))}
  nine(Da.c_made(a), Da.c_made(b), Da.c_made(c), Dr.many(Th.s_due(Da.x_out(x))), Dr.many(Th.s_due(Da.x_side(x))),
    few_two(Nat.add(Da.c_made(a), Da.c_made(b)), made_two(Nat.mul(36n, Nat.add(Da.c_made(a), Da.c_made(b))), Nat.mul(2n, Dr.rear(Th.s_due(Da.x_out(x)))), Da.c_left(a), Da.c_left(b), Da.x_l6(x),
      exit_held(2n, Da.x_out(x), Da.x_l6(x), Nat.mul(36n, Nat.add(Da.c_made(a), Da.c_made(b))), Nat.add(Da.c_left(a), Da.c_left(b)), B.rem5(Da.x_clock(x)), o6), left_low(t, a, Da.dawn_a(f, x, dn)), left_low(t, b, Da.dawn_b(f, x, dn)),
      exit_lag(2n, Da.x_out(x), Da.x_l6(x), Nat.mul(36n, Nat.add(Da.c_made(a), Da.c_made(b))), Nat.add(Da.c_left(a), Da.c_left(b)), Da.x_clock(x), o6))),
    few_one(Da.c_made(c), made_one(Nat.mul(34n, Da.c_made(c)), Nat.mul(1n, Dr.rear(Th.s_due(Da.x_side(x)))), Da.c_left(c), Da.x_l10(x),
      exit_held(1n, Da.x_side(x), Da.x_l10(x), Nat.mul(34n, Da.c_made(c)), Da.c_left(c), B.rem5(Da.x_clock(x)), o10), left_low(t, c, Da.dawn_c(f, x, dn)),
      exit_lag(1n, Da.x_side(x), Da.x_l10(x), Nat.mul(34n, Da.c_made(c)), Da.c_left(c), Da.x_clock(x), o10))),
    Da.many_most(Th.s_due(Da.x_out(x))), Da.many_most(Th.s_due(Da.x_side(x))))

def kept_low(t: M.Timing, +h0: Nat, +l: Nat, +si: Nat, +nom: {t == M.Nominal{} : M.Timing}, +k: Th.Kept(t, h0, 0n, l, si), +le: T.Le(si, 9n)) -> T.Le(h0, 477n):
  match t:
    case M.Float{}:
      Empty.absurd(T.Le(h0, 477n), A.false_true(Equal.cong(M.Timing, Bool, y => Du.is_nom(y), M.Float{}, M.Nominal{}, nom)))
    case M.Nominal{}:
      A.le_trans(h0, Nat.add(h0, Nat.add(0n, l)), 477n, A.le_add_r(h0, Nat.add(0n, l)), A.le_trans(Nat.add(h0, Nat.add(0n, l)), Nat.add(Nat.mul(40n, si), 117n), 477n, k,
        A.add_le_add_r(Nat.mul(40n, si), 360n, 117n, A.mul_le_mul_l(40n, si, 9n, le))))

def ride_done(a: Ri.Aim, g: Ri.Mind, r: Ri.Ride, +i: Ri.Inv(M.Nominal{}, a, g, r)) -> T.Le(Ri.done_on(a, g, r), 477n):
  match a g r:
    case Ri.Aim{+f, +n, +p, +b, +q} Ri.Mind{+x, +l, +dc, +m, +ds, +c, +d} Ri.Ride{+w, +pl, +s}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (fm, i4) = i3
      (dn, i5) = i4
      kept_low(Da.f_t(f), Da.x_h0(x), Th.lefts(Da.dawn(x)), Th.silicon(Da.dawn(x)), et, Da.dawn_kept(f, x, dn), silicon_nine(f, x, dn))

# ---- All ticks ----

def coal_ok(+a: Ri.Aim) -> T.Le(Ri.coal_most(a), Ri.coal_most(a)):
  A.le_refl(Ri.coal_most(a))

def sand_ok(+a: Ri.Aim) -> T.Le(Ri.sand_most(a), Ri.coal_most(a)):
  A.mul_le_mul_l(Ri.part(a), 697n, 1237n, {==})

def ride_behind(~t: M.Timing, +a: Ri.Aim, +g: Ri.Mind, +r: Ri.Ride, +i: Ri.Inv(t, a, g, r)) ->
    H.Behind(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), Ri.owes(a), Ri.part(a), Ri.coal_most(a), r):
  H.counted_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), ~Ri.Aim, ~Ri.Mind, ~(e => b => z => Ri.Inv(t, e, b, z)), ~(e => b => z => Ri.coal_on(e, b, z)), ~(e => b => z => Ri.sand_on(e, b, z)), ~(e => Ri.owes(e)), ~(e => Ri.part(e)), ~(e => Ri.coal_most(e)), ~(e => Ri.sand_most(e)), ~(e => Ri.coal_most(e)),
    ~(+e => +b => +z => +h => Ri.ride_turn(~t, e, b, z, Ri.ride(t, e, b, z, h))), ~coal_ok, ~sand_ok, a, g, r, i)

def ride_sells(+a: Ri.Aim, +g: Ri.Mind, +r: Ri.Ride, +i: Ri.Inv(M.Nominal{}, a, g, r)) ->
    H.Sells(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), 477n, r):
  H.sells_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Ri.Aim, ~Ri.Mind, ~(e => b => z => Ri.Inv(M.Nominal{}, e, b, z)), ~(e => b => z => Ri.done_on(e, b, z)), ~(e => 477n),
    ~(+e => +b => +z => +h => Ri.ride_stage(e, b, z, Ri.ride(M.Nominal{}, e, b, z, h))), ~(+e => +b => +z => +h => ride_done(e, b, z, h)), a, g, r, i)

# ---- From work to silicon a second ----

def one_times(+a: Nat) -> {Nat.mul(1n, a) == a : Nat}:
  A.add_zero(a)

def silicon_least(r: R.Rate, +t: Nat, +w: Nat, +si: Nat, +got: Nat, +most: Nat, +kept: Nat, +lag: T.Le(Nat.mul(H.owed_of(r), t), Nat.add(Nat.mul(H.per_of(r), w), most)),
  +sells: T.Le(w, Nat.add(Nat.mul(40n, si), kept)), +e: {si == got : Nat}) ->
    I.covers(Nat.mul(R.num(R.per_tick(r)), t), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, got)), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), kept)), most))):
  match r:
    case R.Rate{+a, +p}:
      %e : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, 1n+p), kept)), most)))
      A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, si)), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, 1n+p), kept)), most)),
        H.sold_from(a, 1n+p, 1n, t, w, si, kept, most,
          (%Equal.sym(Nat, Nat.mul(1n, 1n+p), 1n+p, one_times(1n+p)) : T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(Nat.mul(Nat.mul(3n, _), w), most)); lag), sells))

def labour_least(r: R.Rate, +t: Nat, +w: Nat, +got: Nat, +most: Nat, +lag: T.Le(Nat.mul(H.owed_of(r), t), Nat.add(Nat.mul(H.per_of(r), w), most)), +e: {w == got : Nat}) ->
    I.covers(Nat.mul(R.num(R.per_tick(T.labour(r))), t), Nat.add(Nat.mul(R.den(R.per_tick(T.labour(r))), Nat.mul(1n, got)), Nat.mul(20n, most))):
  match r:
    case R.Rate{+a, +p}:
      %e : I.covers(Nat.mul(Nat.mul(40n, a), t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(20n, most)))
      A.covers_of_le(Nat.mul(Nat.mul(40n, a), t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, w)), Nat.mul(20n, most)),
        H.twenty(a, 1n+p, 1n, t, w, most,
          (%Equal.sym(Nat, Nat.mul(1n, 1n+p), 1n+p, one_times(1n+p)) : T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(Nat.mul(Nat.mul(3n, _), w), most)); lag)))

def silicon_from(+r: R.Rate, +a: Ri.Aim, +g: Ri.Mind, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, +eo: {Ri.owes(a) == H.owed_of(r) : Nat}, +ep: {Ri.part(a) == H.per_of(r) : Nat}, +i: Ri.Inv(M.Nominal{}, a, g, Ri.Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(r)), S.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, S.gained(~B.silicon, w, m, s))), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 477n)), Ri.coal_most(a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), t, x) : Nat}
  silicon_least(r, t, v, C.made(~Ri.Ride, ~Ri.next, ~(z => B.silicon(Ri.now(z))), t, x), S.gained(~B.silicon, w, m, s), Ri.coal_most(a), 477n,
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), Ri.coal_most(a)));
     %ep : T.Le(Nat.mul(Ri.owes(a), t), Nat.add(Nat.mul(_, v), Ri.coal_most(a)));
     ride_behind(~M.Nominal{}, a, g, x, i)(t)),
    ride_sells(a, g, x, i)(t), Ri.made_gained(~B.silicon, w, m, s))

def labour_from(+r: R.Rate, +a: Ri.Aim, +g: Ri.Mind, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, +eo: {Ri.owes(a) == H.owed_of(r) : Nat}, +ep: {Ri.part(a) == H.per_of(r) : Nat}, +i: Ri.Inv(M.Float{}, a, g, Ri.Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(T.labour(r))), S.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(T.labour(r))), Nat.mul(1n, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s))), Nat.mul(20n, Ri.coal_most(a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Float{}, Ri.now(z))), t, x) : Nat}
  labour_least(r, t, v, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s), Ri.coal_most(a),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), Ri.coal_most(a)));
     %ep : T.Le(Nat.mul(Ri.owes(a), t), Nat.add(Nat.mul(_, v), Ri.coal_most(a)));
     ride_behind(~M.Float{}, a, g, x, i)(t)),
    Ri.made_gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s))

# ---- The start ----

def new_cup() -> Da.Cup:
  Da.Cup{0n, 0n, 0n, 0, 0n, 39n}

def new_strip() -> Th.Strip:
  Th.Strip{M.Empty{}, M.one(), 0n, Dr.D0{}}

def new_sides() -> B.Sides:
  B.Sides{False{}, False{}, False{}, False{}}

def new_past() -> Da.Past:
  Da.Past{new_cup(), new_cup(), new_cup(), new_sides(), new_sides(), new_sides(), new_strip(), new_strip(), new_strip(), new_strip(), 0n, 0n, 0n, 0n,
    [0n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n], 0n, 0n, 0n, 0n, False{}}

def craft_new(t: M.Timing) -> Cr.Craft(t, 39n, 0):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

def kept_new(t: M.Timing) -> Th.Kept(t, 0n, 0n, 117n, 0n):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      {==}

def rest_new(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +x: Nat) -> St.Rest(owed, q, p, full, 0n, x, 0n):
  (A.zero_le(Nat.mul(5n, q)), (0n, ({==}, Inl{A.zero_le(Nat.mul(5n, q))})))

def dawn_new(+f: Da.Fix) -> Da.Dawn(f, new_past()):
  (({==}, ({==}, craft_new(Da.f_t(f)))), (({==}, ({==}, craft_new(Da.f_t(f)))), (({==}, ({==}, craft_new(Da.f_t(f)))),
    ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})),
      (rest_new(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 1237n, 117n), ({==}, (rest_new(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 697n, 117n), ({==}, (Inr{{==}},
        ((Inr{({==}, {==})}, ({==}, (Inl{{==}}, {==}))), ((Inr{({==}, {==})}, ({==}, (Inl{{==}}, {==}))), (kept_new(Da.f_t(f)),
          ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))))), {==})))))))))))))))))))))))

def per_some(r: R.Rate) -> T.Le(1n, H.per_of(r)):
  match r:
    case R.Rate{a, +p}:
      A.zero_le(Nat.add(p, Nat.mul(2n, 1n+p)))

# r is at most 4.5 a second: three smelters craft once in 40 ticks each.
def three_full(r: R.Rate, +h: R.Le(r, Tb.rate(90n))) -> T.Le(H.owed_of(r), Nat.mul(3n, H.per_of(r))):
  match r:
    case R.Rate{+a, +p}:
      Fe.owed_half(a, 1n+p, h)

def belt_speed(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, h: Fe.Belt(o, g, s, v, c, j)) -> Dr.Speed(o, g, s, v, c):
  (a, b) = h
  a

def belt_wide(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, h: Fe.Belt(o, g, s, v, c, j)) -> Dr.Wide(o, v, c, j):
  (a, b) = h
  b

def fits_by(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(3n, m)), +a: T.Le(20n, p), +b: T.Le(Nat.add(full, 19n), Nat.mul(36n, p))) -> St.Fits(m, owed, p, full):
  ((one, few), (a, b))

def seven_at(+e1: U32, +o: U32, +e2: U32, +g: U32, +e3: Nat, +v: Nat, +x: {o == e1 : U32}, +y: {g == e2 : U32}, +z: {v == e3 : Nat}, +h: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o))) -> T.Le(Nat.add(Nat.mul(7n, e3), T.val(e2)), T.val(e1)):
  %x : T.Le(Nat.add(Nat.mul(7n, e3), T.val(e2)), T.val(_))
  %y : T.Le(Nat.add(Nat.mul(7n, e3), T.val(_)), T.val(o))
  %z : T.Le(Nat.add(Nat.mul(7n, _), T.val(g)), T.val(o))
  h

def firm_by(+f: Da.Fix, +m: Nat, +owed: Nat, +o: U32, +g: U32, +v: Nat, +u: Nat, +em: {m == Da.f_m(f) : Nat}, +ew: {owed == Da.f_owed(f) : Nat}, +eo: {o == Da.f_o(f) : U32}, +eg: {g == Da.f_g(f) : U32}, +ev: {v == Da.f_v(f) : Nat}, +eu: {u == Da.f_u(f) : Nat},
  +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(3n, m)), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n), +sb: Fe.Belt(o, g, 18790482, u, 12n, 28n), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o))) -> Da.Firm(f):
  (Da.speed_at(Da.f_o(f), o, Da.f_g(f), g, 43003360, Da.f_v(f), v, 5n, eo, eg, ev, belt_speed(o, g, 43003360, v, 5n, 12n, qb)), (Da.wide_at(Da.f_o(f), o, Da.f_v(f), v, 5n, 12n, eo, ev, belt_wide(o, g, 43003360, v, 5n, 12n, qb)),
    (Da.speed_at(Da.f_o(f), o, Da.f_g(f), g, 18790482, Da.f_u(f), u, 12n, eo, eg, eu, belt_speed(o, g, 18790482, u, 12n, 28n, sb)), (Da.wide_at(Da.f_o(f), o, Da.f_u(f), u, 12n, 28n, eo, eu, belt_wide(o, g, 18790482, u, 12n, 28n, sb)),
      (Da.fits_at(Da.f_m(f), m, Da.f_owed(f), owed, 40n, 1237n, em, ew, fits_by(m, owed, 40n, 1237n, one, few, {==}, {==})), (Da.fits_at(Da.f_m(f), m, Da.f_owed(f), owed, 20n, 697n, em, ew, fits_by(m, owed, 20n, 697n, one, few, {==}, {==})),
        seven_at(Da.f_o(f), o, Da.f_g(f), g, Da.f_v(f), v, eo, eg, ev, seven)))))))

def firm_fix(+t: M.Timing, +l: B.Luck, +m: Nat, +owed: Nat, +o: U32, +g: U32, +v: Nat, +u: Nat, +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(3n, m)), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n), +sb: Fe.Belt(o, g, 18790482, u, 12n, 28n), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o))) -> Da.Firm(Da.Fix{t, l, m, owed, o, g, v, u}):
  firm_by(Da.Fix{t, l, m, owed, o, g, v, u}, m, owed, o, g, v, u, {==}, {==}, {==}, {==}, {==}, {==}, one, few, qb, sb, seven)

# o, g, v, u: the belts' measures. They stay variables up to three_by: put in,
# they are numbers too large for the kernel to compare.
def fix_of(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat) -> Da.Fix:
  Da.Fix{t, l, H.per_of(r), H.owed_of(r), o, g, v, u}

def firm_as(+a: Da.Fix, +f: Da.Fix, +e: {a == f : Da.Fix}, +h: Da.Firm(a)) -> Da.Firm(f):
  %e : Da.Firm(_)
  h

def firm(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +top: R.Le(r, Tb.rate(90n)), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n), +sb: Fe.Belt(o, g, 18790482, u, 12n, 28n), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o))) -> Da.Firm(fix_of(t, l, r, o, g, v, u)):
  firm_as(Da.Fix{t, l, H.per_of(r), H.owed_of(r), o, g, v, u}, fix_of(t, l, r, o, g, v, u), {==}, firm_fix(t, l, H.per_of(r), H.owed_of(r), o, g, v, u, per_some(r), three_full(r, top), qb, sb, seven))

def drawn_out(+k: Nat, +a: Nat, +j: Nat, +q: Nat) -> {Nat.mul(Nat.mul(k, a), Nat.mul(j, q)) == Nat.mul(k, Nat.mul(j, Nat.mul(a, q))) : Nat}:
  %R.mul_left(a, j, q) : {Nat.mul(Nat.mul(k, a), Nat.mul(j, q)) == Nat.mul(k, _) : Nat}
  A.mul_assoc(k, a, Nat.mul(j, q))

# m k n, with m = 3 d.
def drawn_deep(+k: Nat, +j: Nat, +d: Nat, +n: Nat) -> {Nat.mul(Nat.mul(Nat.mul(j, d), k), n) == Nat.mul(k, Nat.mul(j, Nat.mul(n, d))) : Nat}:
  %A.mul_comm(k, Nat.mul(j, d)) : {Nat.mul(_, n) == Nat.mul(k, Nat.mul(j, Nat.mul(n, d))) : Nat}
  %A.mul_comm(d, n) : {Nat.mul(Nat.mul(k, Nat.mul(j, d)), n) == Nat.mul(k, Nat.mul(j, _)) : Nat}
  %A.mul_assoc(j, d, n) : {Nat.mul(Nat.mul(k, Nat.mul(j, d)), n) == Nat.mul(k, _) : Nat}
  A.mul_assoc(k, Nat.mul(j, d), n)

# a = x j k / (i h) in the two forms the counts use.
def two_ways(+k: Nat, +j: Nat, +i: Nat, +h: Nat, +x: Nat, +y: Nat, +e: {Nat.mul(k, j) == Nat.mul(i, h) : Nat}, +le: T.Le(x, y)) -> T.Le(Nat.mul(k, Nat.mul(j, x)), Nat.mul(i, Nat.mul(h, y))):
  %A.mul_assoc(k, j, x) : T.Le(_, Nat.mul(i, Nat.mul(h, y)))
  %A.mul_assoc(i, h, y) : T.Le(Nat.mul(Nat.mul(k, j), x), _)
  %e : T.Le(Nat.mul(Nat.mul(k, j), x), Nat.mul(_, y))
  A.mul_le_mul_l(Nat.mul(k, j), x, y, le)

def coal_use(r: R.Rate, c: R.Rate, +h: R.Le(r, c)) -> T.Le(Nat.mul(H.owed_of(r), R.den(R.per_tick(c))), Nat.mul(Nat.mul(H.per_of(r), 40n), R.num(R.per_tick(c)))):
  match r c:
    case R.Rate{+a, +p} R.Rate{+n, +q}:
      %Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(2n, Nat.mul(60n, Nat.mul(a, 1n+q))), drawn_out(2n, a, 60n, 1n+q)) : T.Le(_, Nat.mul(Nat.mul(Nat.mul(3n, 1n+p), 40n), n))
      %Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(3n, 1n+p), 40n), n), Nat.mul(40n, Nat.mul(3n, Nat.mul(n, 1n+p))), drawn_deep(40n, 3n, 1n+p, n)) : T.Le(Nat.mul(2n, Nat.mul(60n, Nat.mul(a, 1n+q))), _)
      two_ways(2n, 60n, 40n, 3n, Nat.mul(a, 1n+q), Nat.mul(n, 1n+p), {==}, h)

def sand_use(r: R.Rate, s: R.Rate, +h: R.Le(R.scale(2n, r), s)) -> T.Le(Nat.mul(H.owed_of(r), R.den(R.per_tick(s))), Nat.mul(Nat.mul(H.per_of(r), 20n), R.num(R.per_tick(s)))):
  match r s:
    case R.Rate{+a, +p} R.Rate{+n, +q}:
      %A.one_mul(Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q))) : T.Le(_, Nat.mul(Nat.mul(Nat.mul(3n, 1n+p), 20n), n))
      %R.mul_left(60n, Nat.mul(2n, a), 1n+q) : T.Le(Nat.mul(1n, _), Nat.mul(Nat.mul(Nat.mul(3n, 1n+p), 20n), n))
      %Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(3n, 1n+p), 20n), n), Nat.mul(20n, Nat.mul(3n, Nat.mul(n, 1n+p))), drawn_deep(20n, 3n, 1n+p, n)) : T.Le(Nat.mul(1n, Nat.mul(60n, Nat.mul(Nat.mul(2n, a), 1n+q))), _)
      two_ways(1n, 60n, 20n, 3n, Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(n, 1n+p), {==}, h)

# An inlet block carries less than an item a tick.
def under_one(+a: Nat, +p: Nat, +h: R.Le(R.Rate{a, p}, R.Rate{30n, 0n})) -> T.Le(a, Nat.add(p, Nat.mul(59n, 1n+p))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{59n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{2n}, T.Times{30n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.V{0n}, T.V{2n}}], [a, p, Nat.mul(a, 1n)],
    (h, (A.le_of_eq(a, Nat.mul(a, 1n), Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a))), Unit{})), {==})

def aim(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, gc: R.Rate, gd: R.Rate) -> Ri.Aim:
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      Ri.Aim{fix_of(t, l, r, o, g, v, u), a, Nat.add(p, Nat.mul(59n, 1n+p)), b, Nat.add(q, Nat.mul(59n, 1n+q))}

def mind(+c: R.Rate, +s: R.Rate) -> Ri.Mind:
  Ri.Mind{new_past(), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}

def plant0(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Plant:
  Th.plant(t, l, R.per_tick(c), R.per_tick(s))

def state0() -> B.State:
  Po.state(new_past(), 0n, 0n)

def covered_new(+k: Nat, +u: Nat) -> T.Le(Nat.mul(0n, u), Nat.mul(k, Nat.add(Nat.mul(0n, u), 0n))):
  A.zero_le(Nat.mul(k, 0n))

def inv_as(+t: M.Timing, +t2: M.Timing, +a: Ri.Aim, +a2: Ri.Aim, +g: Ri.Mind, +g2: Ri.Mind, +r: Ri.Ride, +r2: Ri.Ride, +et: {t == t2 : M.Timing}, +e: {a == a2 : Ri.Aim}, +h: {g == g2 : Ri.Mind}, +k: {r == r2 : Ri.Ride}, +i: Ri.Inv(t, a, g, r)) -> Ri.Inv(t2, a2, g2, r2):
  %et : Ri.Inv(_, a2, g2, r2)
  %e : Ri.Inv(t, _, g2, r2)
  %h : Ri.Inv(t, a, _, r2)
  %k : Ri.Inv(t, a, g, _)
  i

def side_new(+owed: Nat, +k: Nat, +n: Nat, +p: Nat, +log: +List<S.Seen>, +a: T.Le(n, p), +b: T.Le(Nat.mul(owed, 1n+p), Nat.mul(k, n)), +s: M.Yes(S.settles(log, R.Rate{n, p}, 0n))) -> Ri.Side(owed, k, n, p, 0n, 0n, 0n, log):
  (a, (b, (covered_new(k, 1n+p), (A.zero_le(p), s))))

def inv_new(+f: Da.Fix, +n: Nat, +p: Nat, +b: Nat, +q: Nat, +c: R.Rate, +d: R.Rate, +w: +List<S.Haul>, +fm: Da.Firm(f),
  +s1: Ri.Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), n, p, 0n, 0n, 0n, S.seen(w, 0n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(new_past(), 0n, 0n))), +s2: Ri.Side(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), b, q, 0n, 0n, 0n, S.seen(w, 1n, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(new_past(), 0n, 0n)))) ->
    Ri.Inv(Da.f_t(f), Ri.Aim{f, n, p, b, q}, Ri.Mind{new_past(), 0n, 0n, 0n, 0n, c, d}, Ri.Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(new_past(), 0n, 0n)}):
  ({==}, ({==}, ({==}, (fm, (dawn_new(f), (s1, s2))))))

def starts(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, gc: R.Rate, gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, +top: R.Le(r, Tb.rate(90n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd),
  +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n), +sb: Fe.Belt(o, g, 18790482, u, 12n, 28n), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o)),
  +set: M.Both(M.Yes(S.settles(S.seen(w, 0n, plant0(t, l, c, s), state0()), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, plant0(t, l, c, s), state0()), R.per_tick(gd), 0n)))) ->
    Ri.Inv(t, aim(t, l, r, o, g, v, u, gc, gd), mind(c, s), Ri.Ride{w, plant0(t, l, c, s), state0()}):
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      (x, y) = set
      +f = fix_of(t, l, r, o, g, v, u)
      +p2 = {Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
      +q2 = {Nat.add(q, Nat.mul(59n, 1n+q)) : Nat}
      inv_as(Da.f_t(f), t, Ri.Aim{f, a, p2, b, q2}, aim(t, l, r, o, g, v, u, R.Rate{a, p}, R.Rate{b, q}), Ri.Mind{new_past(), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}, mind(c, s),
        Ri.Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), R.per_tick(c), R.per_tick(s)), Po.state(new_past(), 0n, 0n)}, Ri.Ride{w, plant0(t, l, c, s), state0()}, {==}, {==}, {==}, {==},
        inv_new(f, a, p2, b, q2, R.per_tick(c), R.per_tick(s), w, firm(t, l, r, o, g, v, u, top, qb, sb, seven),
          side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, p2, S.seen(w, 0n, plant0(t, l, c, s), state0()), under_one(a, p, oc), coal_use(r, R.Rate{a, p}, hc), x),
          side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, q2, S.seen(w, 1n, plant0(t, l, c, s), state0()), under_one(b, q, od), sand_use(r, R.Rate{b, q}, hd), y)))

def aim_owes(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, gc: R.Rate, gd: R.Rate) -> {Ri.owes(aim(t, l, r, o, g, v, u, gc, gd)) == H.owed_of(r) : Nat}:
  match gc gd:
    case R.Rate{a, p} R.Rate{b, q}:
      {==}

def aim_part(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, gc: R.Rate, gd: R.Rate) -> {Ri.part(aim(t, l, r, o, g, v, u, gc, gd)) == H.per_of(r) : Nat}:
  match gc gd:
    case R.Rate{a, p} R.Rate{b, q}:
      {==}

# The guarantee, for both inlets. A proof of it can be used only once.
def both_settled(a: Bool, b: Bool, +g1: R.Rate, +g2: R.Rate, +w: +List<S.Haul>, +m: B.Plant, +s: B.State,
  +ea: {S.settles(S.seen(w, 0n, m, s), g1, 0n) == a : Bool}, +eb: {S.settles(S.seen(w, 1n, m, s), g2, 0n) == b : Bool}, h: S.Fair([g1, g2], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case False{} b:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), M.clash(S.enough_settled(g1, S.seen(w, 0n, m, s), False{}, ea, h(0n))))
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), M.clash(S.enough_settled(g2, S.seen(w, 1n, m, s), False{}, eb, h(1n))))

def settled0(+t: M.Timing, +l: B.Luck, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, fair: S.Fair([R.per_tick(gc), R.per_tick(gd)], w, plant0(t, l, c, s), state0())) ->
    M.Both(M.Yes(S.settles(S.seen(w, 0n, plant0(t, l, c, s), state0()), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, plant0(t, l, c, s), state0()), R.per_tick(gd), 0n))):
  both_settled(S.settles(S.seen(w, 0n, plant0(t, l, c, s), state0()), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, plant0(t, l, c, s), state0()), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, plant0(t, l, c, s), state0(), {==}, {==}, fair)

def live0(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{plant0(t, l, c, s), state0()}

# At any r up to 4.5 silicon a second, for any two guarantees that hold what r uses.
def steady_any(+l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, Tb.rate(90n)), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +qb: Fe.Belt(o, g, 43003360, v, 5n, 12n), +sb: Fe.Belt(o, g, 18790482, u, 12n, 28n), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o))) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 477n)), Ri.coal_most(aim(M.Nominal{}, l, r, o, g, v, u, gc, gd))), +w => fair =>
      silicon_from(r, aim(M.Nominal{}, l, r, o, g, v, u, gc, gd), mind(c, s), w, plant0(M.Nominal{}, l, c, s), state0(), aim_owes(M.Nominal{}, l, r, o, g, v, u, gc, gd), aim_part(M.Nominal{}, l, r, o, g, v, u, gc, gd),
        starts(M.Nominal{}, l, r, o, g, v, u, gc, gd, c, s, w, top, hc, hd, oc, od, qb, sb, seven, settled0(M.Nominal{}, l, gc, gd, c, s, w, fair)))),
    (Nat.mul(20n, Ri.coal_most(aim(M.Float{}, l, r, o, g, v, u, gc, gd))), +w => fair =>
      labour_from(r, aim(M.Float{}, l, r, o, g, v, u, gc, gd), mind(c, s), w, plant0(M.Float{}, l, c, s), state0(), aim_owes(M.Float{}, l, r, o, g, v, u, gc, gd), aim_part(M.Float{}, l, r, o, g, v, u, gc, gd),
        starts(M.Float{}, l, r, o, g, v, u, gc, gd, c, s, w, top, hc, hd, oc, od, qb, sb, seven, settled0(M.Float{}, l, gc, gd, c, s, w, fair)))))

# ---- The print of the table ----

def design_is(+c: R.Rate, +s: R.Rate) -> {Th.three_fed(c, s) == Tb.made(G.three(), c, s) : B.Design}:
  {==}

def begin_is(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(t, l, c, s) == K.begin(G.three(), c, s, t, l) : B.Live}:
  Equal.trans(B.Live, live0(t, l, c, s), B.init(B.Job{Th.three_fed(c, s), t, l}), K.begin(G.three(), c, s, t, l),
    Equal.sym(B.Live, B.init(B.Job{Th.three_fed(c, s), t, l}), live0(t, l, c, s), Th.init_is(t, l, c, s)),
    Equal.cong(B.Design, B.Live, d => B.init(B.Job{d, t, l}), Th.three_fed(c, s), Tb.made(G.three(), c, s), design_is(c, s)))

def asks(+c: R.Rate, +s: R.Rate) -> {[R.per_tick(c), R.per_tick(s)] == S.asked(Tb.made(G.three(), c, s)) : +List<R.Rate>}:
  {==}

def any_as(-x: B.Live, -y: B.Live, -u: B.Live, -v: B.Live, -r: R.Rate, -gs: +List<R.Rate>, -hs: +List<R.Rate>, e: {x == u : B.Live}, f: {y == v : B.Live}, i: {gs == hs : +List<R.Rate>}, h: Up.SteadyAny(x, y, r, gs)) -> Up.SteadyAny(u, v, r, hs):
  %e : Up.SteadyAny(_, v, r, hs)
  %f : Up.SteadyAny(x, _, r, hs)
  %i : Up.SteadyAny(x, y, r, _)
  h

def three_by(+r: R.Rate, +le: R.Le(r, Tb.rate(90n)), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, g: K.Enough(Tb.base_of(G.three()), r, gc, gd), +l: B.Luck) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  (x, y) = g
  (a, b) = x
  (o, q) = y
  steady_any(l, r, M.one(), M.gap(), T.val(43003328), T.val(18790450), gc, gd, c, s, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(G.three())), R.Rate{30n, 0n}, o, {==}), R.trans(gd, Tb.second_cap(Tb.base_of(G.three())), R.Rate{30n, 0n}, q, {==}), Fe.quick_belt(), Fe.slow_belt(), Fe.quick_seven())

# The 6x3 of cost 192 keeps up at every rate up to 4.5 a second, for every
# pattern of arrivals that keeps the guarantee. Nothing is left open.
law three_any:
  Up.AnyUp(G.three(), Tb.rate(90n))

def three_any():
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    any_as(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), K.begin(G.three(), c, s, M.Nominal{}, l), K.begin(G.three(), c, s, M.Float{}, l), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(G.three(), gc, gd)), begin_is(M.Nominal{}, l, c, s), begin_is(M.Float{}, l, c, s), asks(gc, gd),
      three_by(r, le, c, s, gc, gd, g, l))
