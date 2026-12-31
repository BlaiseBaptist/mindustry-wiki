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
import ./GateStock.bend as St
import ./Table.bend as Tb
import ./GateDawn.bend as Da
import ./GateDusk.bend as Du
import ./ThreeFeed.bend as Fe
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GateFeed.bend as Fd
import ./GatePrint.bend as Gp
import ./GateStart.bend as Go
import ./GatePour.bend as Po
import ./GateRide.bend as Ri
import ./GateRuns.bend as Th
import ./GateTick.bend as Tk
import ./Timing.bend as T

# The 4x3 of 12 tiles and cost 126 with two smelters (GatePrint.two) keeps up at every
# rate from 30/19 to 2 silicon a second, however unevenly coal and sand come: the law
# gate_any, with nothing left open. The frame follows ThreeAny.bend.

# ---- The silicon in the print ----

def few_two(n: Nat, +h: T.Le(Nat.mul(40n, n), 141n)) -> T.Le(n, 3n):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n++x:
      T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{40n, T.Plus{T.K{4n}, T.V{0n}}}, T.K{141n}}], [x], (h, Unit{}), {==})

# What the outlet still owes the smelters bounds the silicon they hold.
def made_two(+a: Nat, +b: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(Nat.add(Nat.mul(3n, l), Nat.add(Nat.mul(40n, a), Nat.mul(80n, b))), Nat.add(Nat.add(x, Nat.mul(2n, y)), 24n)), +c: T.Le(x, 39n), +d: T.Le(y, 39n)) -> T.Le(Nat.mul(40n, Nat.add(a, b)), 141n):
  T.lin(T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{141n}}, [T.Claim{T.Plus{T.Times{3n, T.V{4n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Times{80n, T.V{1n}}}}, T.Plus{T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}, T.K{24n}}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{39n}}],
    [a, b, x, y, l], (h, (c, (d, (d, Unit{})))), {==})

def six(+a: Nat, +b: Nat, +c: Nat, +x: T.Le(Nat.add(a, b), 3n), +y: T.Le(c, 3n)) -> T.Le(Nat.add(Nat.add(a, b), Nat.add(c, 0n)), 6n):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{3n}}, T.Claim{T.V{2n}, T.K{3n}}], [a, b, c], (x, (y, Unit{})), {==})

def left_low(+t: M.Timing, +c: Da.Cup, +h: Da.Ready(t, c)) -> T.Le(Da.c_left(c), 39n):
  Du.left_most(t, Da.c_left(c), Da.c_prog(c), Da.ready_craft(t, c, h))

def silicon_six(+f: Da.Fix, +x: Da.Past, +dn: Da.Dawn(f, x)) -> T.Le(Th.silicon(Da.dawn(x)), 6n):
  +a = Da.x_a(x)
  +b = Da.x_b(x)
  +t = Da.f_t(f)
  six(Da.c_made(a), Da.c_made(b), Dr.many(Th.s_due(Da.x_out(x))),
    few_two(Nat.add(Da.c_made(a), Da.c_made(b)), made_two(Da.c_made(a), Da.c_made(b), Da.c_left(a), Da.c_left(b), Th.s_room(Da.x_out(x)), Da.dawn_pot(f, x, dn), left_low(t, a, Da.dawn_a(f, x, dn)), left_low(t, b, Da.dawn_b(f, x, dn)))),
    Da.many_most(Th.s_due(Da.x_out(x))))

def kept_low(t: M.Timing, +h0: Nat, +l: Nat, +si: Nat, +nom: {t == M.Nominal{} : M.Timing}, +k: Th.Kept(t, h0, 0n, l, si), +le: T.Le(si, 6n)) -> T.Le(h0, 318n):
  match t:
    case M.Float{}:
      Empty.absurd(T.Le(h0, 318n), A.false_true(Equal.cong(M.Timing, Bool, y => Du.is_nom(y), M.Float{}, M.Nominal{}, nom)))
    case M.Nominal{}:
      A.le_trans(h0, Nat.add(h0, Nat.add(0n, l)), 318n, A.le_add_r(h0, Nat.add(0n, l)), A.le_trans(Nat.add(h0, Nat.add(0n, l)), Nat.add(Nat.mul(40n, si), 78n), 318n, k,
        A.add_le_add_r(Nat.mul(40n, si), 240n, 78n, A.mul_le_mul_l(40n, si, 6n, le))))

def ride_done(a: Ri.Aim, g: Ri.Mind, r: Ri.Ride, +i: Ri.Inv(M.Nominal{}, a, g, r)) -> T.Le(Ri.done_on(a, g, r), 318n):
  match a g r:
    case Ri.Aim{+f, +n, +p, +b, +q} Ri.Mind{+x, +l, +dc, +m, +ds, +c, +d} Ri.Ride{+w, +pl, +s}:
      (et, i1) = i
      (ep, i2) = i1
      (es, i3) = i2
      (fm, i4) = i3
      (dn, i5) = i4
      kept_low(Da.f_t(f), Da.x_h0(x), Th.lefts(Da.dawn(x)), Th.silicon(Da.dawn(x)), et, Da.dawn_kept(f, x, dn), silicon_six(f, x, dn))

# ---- All ticks ----

def coal_ok(+a: Ri.Aim) -> T.Le(Ri.coal_most(a), Ri.coal_most(a)):
  A.le_refl(Ri.coal_most(a))

def sand_ok(+a: Ri.Aim) -> T.Le(Ri.sand_most(a), Ri.coal_most(a)):
  A.add_le_add_l(1n, Nat.mul(Ri.part(a), 458n), Nat.mul(Ri.part(a), 798n), A.mul_le_mul_l(Ri.part(a), 458n, 798n, {==}))

def ride_behind(~t: M.Timing, +a: Ri.Aim, +g: Ri.Mind, +r: Ri.Ride, +i: Ri.Inv(t, a, g, r)) ->
    H.Behind(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), Ri.owes(a), Ri.part(a), Ri.coal_most(a), r):
  H.counted_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(t, Ri.now(z))), ~Ri.Aim, ~Ri.Mind, ~(e => b => z => Ri.Inv(t, e, b, z)), ~(e => b => z => Ri.coal_on(e, b, z)), ~(e => b => z => Ri.sand_on(e, b, z)), ~(e => Ri.owes(e)), ~(e => Ri.part(e)), ~(e => Ri.coal_most(e)), ~(e => Ri.sand_most(e)), ~(e => Ri.coal_most(e)),
    ~(+e => +b => +z => +h => Ri.ride_turn(~t, e, b, z, Ri.ride(t, e, b, z, h))), ~coal_ok, ~sand_ok, a, g, r, i)

def ride_sells(+a: Ri.Aim, +g: Ri.Mind, +r: Ri.Ride, +i: Ri.Inv(M.Nominal{}, a, g, r)) ->
    H.Sells(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), 318n, r):
  H.sells_by(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), ~(z => B.silicon(Ri.now(z))), ~Ri.Aim, ~Ri.Mind, ~(e => b => z => Ri.Inv(M.Nominal{}, e, b, z)), ~(e => b => z => Ri.done_on(e, b, z)), ~(e => 318n),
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
    I.covers(Nat.mul(R.num(R.per_tick(r)), S.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, S.gained(~B.silicon, w, m, s))), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 318n)), Ri.coal_most(a)))):
  +x = {Ri.Ride{w, m, s} : Ri.Ride}
  +t = S.ticks(w)
  +v = {C.made(~Ri.Ride, ~Ri.next, ~(z => Tk.labour(M.Nominal{}, Ri.now(z))), t, x) : Nat}
  silicon_least(r, t, v, C.made(~Ri.Ride, ~Ri.next, ~(z => B.silicon(Ri.now(z))), t, x), S.gained(~B.silicon, w, m, s), Ri.coal_most(a), 318n,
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
  Th.Strip{M.Empty{}, M.one(), 0n, Dr.D0{}, 0n}

def new_sides() -> B.Sides:
  B.Sides{False{}, False{}, False{}, False{}}

def new_past() -> Da.Past:
  Da.Past{new_cup(), new_cup(), new_sides(), new_strip(), new_strip(), new_strip(), 0n, 0n, [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], 0n, 0n, 0n, 0n, False{}, 0n}

def craft_new(t: M.Timing) -> Cr.Craft(t, 39n, 0):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

def kept_new(t: M.Timing) -> Th.Kept(t, 0n, 0n, 78n, 0n):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      {==}

def rest_new(+owed: Nat, +q: Nat, +p: Nat, +full: Nat, +x: Nat, +d: Nat) -> St.Rest(owed, q, p, full, 0n, x, d, 0n):
  (A.zero_le(Nat.mul(5n, q)), (0n, (A.zero_le(Nat.add(d, 0n)), Inl{A.zero_le(Nat.mul(5n, q))})))

def dawn_new(+f: Da.Fix) -> Da.Dawn(f, new_past()):
  (({==}, ({==}, craft_new(Da.f_t(f)))), (({==}, ({==}, craft_new(Da.f_t(f)))), ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})), ((Unit{}, ({==}, Inl{{==}})), (rest_new(Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), 40n, 798n, 78n, 7n), ({==}, (rest_new(Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), 20n, 458n, 78n, 17n), ({==}, (Unit{}, (Unit{}, (Inr{{==}}, (Inl{({==}, {==})}, ({==}, (Inr{{==}}, ({==}, (Inl{{==}}, (Inl{{==}}, (kept_new(Da.f_t(f)), ({==}, ({==}, ({==}, ({==}, ({==}, (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{})))))))), {==})))))))))))))))))))))))))

def belt_speed(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, h: Fe.Belt(o, g, s, v, c, j)) -> Dr.Speed(o, g, s, v, c):
  (a, b) = h
  a

def belt_wide(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, h: Fe.Belt(o, g, s, v, c, j)) -> Dr.Wide(o, v, c, j):
  (a, b) = h
  b

def Others(+f: Da.Fix) -> Data:
  M.Both(Gb.Marks(Da.f_o(f), Da.f_g(f), Da.f_gg(f), Da.f_qq(f), Da.f_pp(f)), M.Both({M.side_gap() == Da.f_sg(f) : U32}, M.Both(T.Le(Nat.add(1n+T.val(Da.f_sg(f)), Nat.mul(8n, Da.f_u(f))), T.val(Da.f_o(f))), M.Both(M.Both({M.entry(True{}) == Da.f_md(f) : U32}, Dr.Near(Da.f_o(f), Da.f_md(f), Nat.mul(16n, Da.f_u(f)))), M.Both(T.Le(Nat.add(Nat.mul(7n, Da.f_v(f)), T.val(Da.f_g(f))), T.val(Da.f_o(f))), M.Both(T.Le(Nat.add(Nat.mul(17n, Da.f_u(f)), T.val(Da.f_g(f))), T.val(Da.f_o(f))), M.Both(Gd.Room(Da.f_o(f), Da.f_g(f), Da.f_pp(f), Da.f_v(f), 5n, 3n, 8n), M.Both(Gd.Room(Da.f_o(f), Da.f_g(f), Da.f_pp(f), Da.f_u(f), 12n, 6n, 18n), M.Both(T.Le(1n, Da.f_m(f)), M.Both(T.Le(Nat.mul(3n, Da.f_owed(f)), Nat.mul(4n, Da.f_m(f))), M.Both(T.Le(Nat.mul(6n, Da.f_owed(f)), Nat.mul(Da.f_m(f), 40n)), M.Both(T.Le(Nat.mul(13n, Da.f_owed(f)), Nat.mul(Da.f_m(f), 20n)), T.Le(Nat.mul(Da.f_m(f), 20n), Nat.mul(19n, Da.f_owed(f)))))))))))))))

def firm_by(+f: Da.Fix, +m: Nat, +owed: Nat, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, +eo: {o == Da.f_o(f) : U32}, +eg: {g == Da.f_g(f) : U32}, +ev: {v == Da.f_v(f) : Nat}, +eu: {u == Da.f_u(f) : Nat}, +esg: {sg == Da.f_sg(f) : U32}, +emd: {md == Da.f_md(f) : U32}, +egg: {gg == Da.f_gg(f) : U32}, +eqq: {qq == Da.f_qq(f) : U32}, +epp: {pp == Da.f_pp(f) : U32}, +kit: Fd.Kit(o, g, v, u, sg, md, gg, qq, pp), +rest: M.Both(Dr.Wide(Da.f_o(f), Da.f_v(f), 5n, 12n), M.Both(Dr.Wide(Da.f_o(f), Da.f_u(f), 12n, 28n), Others(f)))) -> Da.Firm(f):
  (qw, r1) = rest
  (sw, r2) = r1
  (Da.speed_at(Da.f_o(f), o, Da.f_g(f), g, 43003360, Da.f_v(f), v, 5n, eo, eg, ev, belt_speed(o, g, 43003360, v, 5n, 12n, Fd.kit_quick(o, g, v, u, sg, md, gg, qq, pp, kit))), (qw, (Da.speed_at(Da.f_o(f), o, Da.f_g(f), g, 18790482, Da.f_u(f), u, 12n, eo, eg, eu, belt_speed(o, g, 18790482, u, 12n, 28n, Fd.kit_slow(o, g, v, u, sg, md, gg, qq, pp, kit))), (sw, r2))))

def firm_fix(+t: M.Timing, +l: B.Luck, +m: Nat, +owed: Nat, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, +kit: Fd.Kit(o, g, v, u, sg, md, gg, qq, pp), +ask: Fd.Ask(m, owed)) -> Da.Firm(Da.Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}):
  firm_by(Da.Fix{t, l, m, owed, o, g, v, u, sg, md, gg, qq, pp}, m, owed, o, g, v, u, sg, md, gg, qq, pp, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, kit,
    (belt_wide(o, g, 43003360, v, 5n, 12n, Fd.kit_quick(o, g, v, u, sg, md, gg, qq, pp, kit)), (belt_wide(o, g, 18790482, u, 12n, 28n, Fd.kit_slow(o, g, v, u, sg, md, gg, qq, pp, kit)), (Fd.kit_marks(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.kit_side(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.kit_far(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.kit_mid(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.kit_seven(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.kit_teen(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.kit_rq(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.kit_rs(o, g, v, u, sg, md, gg, qq, pp, kit), (Fd.ask_one(m, owed, ask), (Fd.ask_four(m, owed, ask), (Fd.ask_coal(m, owed, ask), (Fd.ask_sand(m, owed, ask), Fd.ask_least(m, owed, ask))))))))))))))))

# o to pp: the belts' measures. They stay variables up to gate_by: put in,
# they are numbers too large for the kernel to compare.
def fix_of(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32) -> Da.Fix:
  Da.Fix{t, l, H.per_of(r), H.owed_of(r), o, g, v, u, sg, md, gg, qq, pp}

def firm_as(+a: Da.Fix, +f: Da.Fix, +e: {a == f : Da.Fix}, +h: Da.Firm(a)) -> Da.Firm(f):
  %e : Da.Firm(_)
  h

def firm(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, +from: R.Le(Gp.least(), r), +top: R.Le(r, Gp.most()), +kit: Fd.Kit(o, g, v, u, sg, md, gg, qq, pp)) -> Da.Firm(fix_of(t, l, r, o, g, v, u, sg, md, gg, qq, pp)):
  firm_as(Da.Fix{t, l, H.per_of(r), H.owed_of(r), o, g, v, u, sg, md, gg, qq, pp}, fix_of(t, l, r, o, g, v, u, sg, md, gg, qq, pp), {==}, firm_fix(t, l, H.per_of(r), H.owed_of(r), o, g, v, u, sg, md, gg, qq, pp, kit, Fd.asked(r, from, top)))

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

def aim(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, gc: R.Rate, gd: R.Rate) -> Ri.Aim:
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      Ri.Aim{fix_of(t, l, r, o, g, v, u, sg, md, gg, qq, pp), a, Nat.add(p, Nat.mul(59n, 1n+p)), b, Nat.add(q, Nat.mul(59n, 1n+q))}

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

def starts(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, gc: R.Rate, gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, +from: R.Le(Gp.least(), r), +top: R.Le(r, Gp.most()), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd),
  +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +kit: Fd.Kit(o, g, v, u, sg, md, gg, qq, pp),
  +set: M.Both(M.Yes(S.settles(S.seen(w, 0n, plant0(t, l, c, s), state0()), R.per_tick(gc), 0n)), M.Yes(S.settles(S.seen(w, 1n, plant0(t, l, c, s), state0()), R.per_tick(gd), 0n)))) ->
    Ri.Inv(t, aim(t, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd), mind(c, s), Ri.Ride{w, plant0(t, l, c, s), state0()}):
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      (x, y) = set
      +f = fix_of(t, l, r, o, g, v, u, sg, md, gg, qq, pp)
      +p2 = {Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
      +q2 = {Nat.add(q, Nat.mul(59n, 1n+q)) : Nat}
      inv_as(Da.f_t(f), t, Ri.Aim{f, a, p2, b, q2}, aim(t, l, r, o, g, v, u, sg, md, gg, qq, pp, R.Rate{a, p}, R.Rate{b, q}), Ri.Mind{new_past(), 0n, 0n, 0n, 0n, R.per_tick(c), R.per_tick(s)}, mind(c, s),
        Ri.Ride{w, Th.plant(Da.f_t(f), Da.f_l(f), R.per_tick(c), R.per_tick(s)), Po.state(new_past(), 0n, 0n)}, Ri.Ride{w, plant0(t, l, c, s), state0()}, {==}, {==}, {==}, {==},
        inv_new(f, a, p2, b, q2, R.per_tick(c), R.per_tick(s), w, firm(t, l, r, o, g, v, u, sg, md, gg, qq, pp, from, top, kit),
          side_new(H.owed_of(r), Nat.mul(H.per_of(r), 40n), a, p2, S.seen(w, 0n, plant0(t, l, c, s), state0()), under_one(a, p, oc), coal_use(r, R.Rate{a, p}, hc), x),
          side_new(H.owed_of(r), Nat.mul(H.per_of(r), 20n), b, q2, S.seen(w, 1n, plant0(t, l, c, s), state0()), under_one(b, q, od), sand_use(r, R.Rate{b, q}, hd), y)))

def aim_owes(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, gc: R.Rate, gd: R.Rate) -> {Ri.owes(aim(t, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd)) == H.owed_of(r) : Nat}:
  match gc gd:
    case R.Rate{a, p} R.Rate{b, q}:
      {==}

def aim_part(+t: M.Timing, +l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, gc: R.Rate, gd: R.Rate) -> {Ri.part(aim(t, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd)) == H.per_of(r) : Nat}:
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

# At any r from 30/19 to 2 silicon a second, for any two guarantees that hold what r uses.
def steady_any(+l: B.Luck, +r: R.Rate, +o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +from: R.Le(Gp.least(), r), +top: R.Le(r, Gp.most()), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}), +kit: Fd.Kit(o, g, v, u, sg, md, gg, qq, pp)) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 318n)), Ri.coal_most(aim(M.Nominal{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd))), +w => fair =>
      silicon_from(r, aim(M.Nominal{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd), mind(c, s), w, plant0(M.Nominal{}, l, c, s), state0(), aim_owes(M.Nominal{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd), aim_part(M.Nominal{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd),
        starts(M.Nominal{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd, c, s, w, from, top, hc, hd, oc, od, kit, settled0(M.Nominal{}, l, gc, gd, c, s, w, fair)))),
    (Nat.mul(20n, Ri.coal_most(aim(M.Float{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd))), +w => fair =>
      labour_from(r, aim(M.Float{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd), mind(c, s), w, plant0(M.Float{}, l, c, s), state0(), aim_owes(M.Float{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd), aim_part(M.Float{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd),
        starts(M.Float{}, l, r, o, g, v, u, sg, md, gg, qq, pp, gc, gd, c, s, w, from, top, hc, hd, oc, od, kit, settled0(M.Float{}, l, gc, gd, c, s, w, fair)))))

# ---- The print of the table ----

def begin_is(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(t, l, c, s) == K.begin(Gp.two(), c, s, t, l) : B.Live}:
  Equal.sym(B.Live, K.begin(Gp.two(), c, s, t, l), live0(t, l, c, s), Go.init_is(t, l, c, s))

def asks(+c: R.Rate, +s: R.Rate) -> {[R.per_tick(c), R.per_tick(s)] == S.asked(Tb.made(Gp.two(), c, s)) : +List<R.Rate>}:
  {==}

def any_as(-x: B.Live, -y: B.Live, -u: B.Live, -v: B.Live, -r: R.Rate, -gs: +List<R.Rate>, -hs: +List<R.Rate>, e: {x == u : B.Live}, f: {y == v : B.Live}, i: {gs == hs : +List<R.Rate>}, h: Up.SteadyAny(x, y, r, gs)) -> Up.SteadyAny(u, v, r, hs):
  %e : Up.SteadyAny(_, v, r, hs)
  %f : Up.SteadyAny(x, _, r, hs)
  %i : Up.SteadyAny(x, y, r, _)
  h

def gate_by(+r: R.Rate, +from: R.Le(Gp.least(), r), +le: R.Le(r, Gp.most()), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, g: K.Enough(Tb.base_of(Gp.two()), r, gc, gd), +l: B.Luck) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  (x, y) = g
  (a, b) = x
  (o, q) = y
  steady_any(l, r, M.one(), M.gap(), T.val(43003328), T.val(18790450), M.side_gap(), M.entry(True{}), Fd.g_low(), Fd.g_mid(), Fd.g_far(), gc, gd, c, s, from, le, a, b,
    R.trans(gc, Tb.first_cap(Tb.base_of(Gp.two())), R.Rate{30n, 0n}, o, {==}), R.trans(gd, Tb.second_cap(Tb.base_of(Gp.two())), R.Rate{30n, 0n}, q, {==}), Fd.the_kit())

# The 4x3 of 12 tiles and cost 126 keeps up at every rate from 30/19 to 2 silicon
# a second, both timings, every luck, for every pattern of arrivals that keeps the
# guarantee. Nothing is left open.
law gate_any:
  Gp.AnyFrom(Gp.two(), Gp.least(), Gp.most())

def gate_any():
  +r => +some => +from => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    any_as(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), K.begin(Gp.two(), c, s, M.Nominal{}, l), K.begin(Gp.two(), c, s, M.Float{}, l), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(Gp.two(), gc, gd)), begin_is(M.Nominal{}, l, c, s), begin_is(M.Float{}, l, c, s), asks(gc, gd),
      gate_by(r, from, le, c, s, gc, gd, g, l))
