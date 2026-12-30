
# ---- The claim ----

def half(+x: Nat, +y: Nat, c: Bool, +e: {Nat.is_le(x, y) == c : Bool}, +h: Le(Nat.add(x, x), 1n+Nat.add(y, y))) -> Le(x, y):
  match c:
    case True{}:
      e
    case False{}:
      Empty.absurd(Le(x, y), A.true_false(Equal.sym(Bool, False{}, True{}, 
        @lin{{1 <= 0 ||| x + x <= 1 + (y + y) :: h ||| 1 + y <= x :: A.succ_le_of_lt(y, x, A.lt_of_le_false(x, y, e))}})))

# Work into silicon, from smelter ticks to items: 225 (1 + p) covers what is lost.
def end_N(+a: Nat, +p: Nat, +n: Nat, +w: Nat, +s: Nat, +h1: Le(Nat.mul(Nat.mul(2n, a), n), Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p)))), +h2: Le(w, Nat.add(Nat.mul(40n, s), 79n))) ->
    Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(225n, 1n+p))):
  +h3 = {A.le_trans(Nat.mul(1n+p, w), Nat.mul(1n+p, Nat.add(Nat.mul(40n, s), 79n)), Nat.add(Nat.mul(40n, Nat.mul(1n+p, s)), Nat.mul(79n, 1n+p)), A.mul_le_mul_l(1n+p, w, Nat.add(Nat.mul(40n, s), 79n), h2),
    @lin{{z <= 40*es + 79*e ||| z <= x + y :: A.le_of_eq(Nat.mul(1n+p, Nat.add(Nat.mul(40n, s), 79n)), Nat.add(Nat.mul(1n+p, Nat.mul(40n, s)), Nat.mul(1n+p, 79n)), A.mul_add(1n+p, Nat.mul(40n, s), 79n)) ||| x <= 40*es :: A.le_of_eq(Nat.mul(1n+p, Nat.mul(40n, s)), Nat.mul(40n, Nat.mul(1n+p, s)), R.mul_left(1n+p, 40n, s)) ||| y <= 79*e :: A.le_of_eq(Nat.mul(1n+p, 79n), Nat.mul(79n, 1n+p), A.mul_comm(1n+p, 79n)) ||| z := Nat.mul(1n+p, Nat.add(Nat.mul(40n, s), 79n)) ||| es := Nat.mul(1n+p, s) ||| e := 1n+p ||| x := Nat.mul(1n+p, Nat.mul(40n, s)) ||| y := Nat.mul(1n+p, 79n)}}) : Le(Nat.mul(1n+p, w), Nat.add(Nat.mul(40n, Nat.mul(1n+p, s)), Nat.mul(79n, 1n+p)))}
  +h4 = {half(Nat.mul(a, n), Nat.add(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(225n, 1n+p)), Nat.is_le(Nat.mul(a, n), Nat.add(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(225n, 1n+p))), {==},
    @lin{{an + an <= 1 + ((60*es + 225*e) + (60*es + 225*e)) ||| 2*an <= tn :: A.le_of_eq(Nat.mul(2n, Nat.mul(a, n)), Nat.mul(Nat.mul(2n, a), n), Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), n), Nat.mul(2n, Nat.mul(a, n)), A.mul_assoc(2n, a, n))) ||| tn <= dw + 71*(3*e) :: h1 ||| dw <= 3*ew :: A.le_of_eq(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(3n, Nat.mul(1n+p, w)), A.mul_assoc(3n, 1n+p, w)) ||| 3*ew <= 3*(40*es + 79*e) :: A.mul_le_mul_l(3n, Nat.mul(1n+p, w), Nat.add(Nat.mul(40n, Nat.mul(1n+p, s)), Nat.mul(79n, 1n+p)), h3) ||| an := Nat.mul(a, n) ||| es := Nat.mul(1n+p, s) ||| ew := Nat.mul(1n+p, w) ||| e := 1n+p ||| tn := Nat.mul(Nat.mul(2n, a), n) ||| dw := Nat.mul(Nat.mul(3n, 1n+p), w)}}) :
      Le(Nat.mul(a, n), Nat.add(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(225n, 1n+p)))}
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(225n, 1n+p)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+p), s), Nat.mul(60n, Nat.mul(1n+p, s)), A.mul_assoc(60n, 1n+p, s)) : Le(Nat.mul(a, n), Nat.add(_, Nat.mul(225n, 1n+p)))
  h4

# The same for the work itself: 71 lost ticks at most, in units of the labour.
def end_F(+a: Nat, +p: Nat, +n: Nat, +w: Nat, +h1: Le(Nat.mul(Nat.mul(2n, a), n), Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p))))) ->
    Le(Nat.mul(Nat.mul(40n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, w)), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))))):
  %Equal.sym(Nat, Nat.mul(1n, w), w, A.one_mul(w)) : Le(Nat.mul(Nat.mul(40n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))))
  @lin{{fn <= sw + 20*k ||| fn <= 40*an :: A.le_of_eq(Nat.mul(Nat.mul(40n, a), n), Nat.mul(40n, Nat.mul(a, n)), A.mul_assoc(40n, a, n)) ||| 20*(2*an) <= 20*(dw + k) :: A.mul_le_mul_l(20n, Nat.mul(2n, Nat.mul(a, n)), Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p))),
      (%A.mul_assoc(2n, a, n) : Le(_, Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p)))); h1))
    ||| 20*dw <= 20*(3*ew) :: A.mul_le_mul_l(20n, Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(3n, Nat.mul(1n+p, w)), A.le_of_eq(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(3n, Nat.mul(1n+p, w)), A.mul_assoc(3n, 1n+p, w)))
    ||| 60*ew <= sw :: A.le_of_eq(Nat.mul(60n, Nat.mul(1n+p, w)), Nat.mul(Nat.mul(60n, 1n+p), w), Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+p), w), Nat.mul(60n, Nat.mul(1n+p, w)), A.mul_assoc(60n, 1n+p, w)))
    ||| fn := Nat.mul(Nat.mul(40n, a), n) ||| sw := Nat.mul(Nat.mul(60n, 1n+p), w) ||| k := Nat.mul(71n, Nat.mul(3n, 1n+p)) ||| an := Nat.mul(a, n) ||| dw := Nat.mul(Nat.mul(3n, 1n+p), w) ||| ew := Nat.mul(1n+p, w)}}

# The guarantee of an inlet, its last field: per_tick(R.Rate{n, d}) is R.Rate{n, sixty(d)}.
def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def guard(+cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) -> +List<R.Rate>:
  [R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})]

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs_N.at(+w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n)),
  +ow: Owes(w, M.Nominal{}, order_of(l), en, sixty(ed), fn, sixty(fd), 0n, 0n, u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~B.silicon, w, plant_of(gain_of(M.Nominal{}), full_of(M.Nominal{}), order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), state(u0())))), Nat.mul(225n, 1n+p))):
  %Equal.sym(Nat, S.gained(~B.silicon, w, plant_of(gain_of(M.Nominal{}), full_of(M.Nominal{}), order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), state(u0())), sells(w, M.Nominal{}, order_of(l), u0()), gain_sil(w, order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(225n, 1n+p)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, sells(w, M.Nominal{}, order_of(l), u0()))), Nat.mul(225n, 1n+p)), end_N(a, p, S.ticks(w), works(w, M.Nominal{}, order_of(l), u0()), sells(w, M.Nominal{}, order_of(l), u0()), beh0(w, M.Nominal{}, Nat.mul(2n, a), Nat.mul(3n, 1n+p), order_of(l), en, sixty(ed), fn, sixty(fd), order_has3(l), sup_coal(a, p, en, ed, hc), sup_sand(a, p, fn, fd, hs), @lin{{1 <= 3*(1 + p)}}, rate_fits(a, p, le), ow), sel0(w, Nat.mul(2n, a), Nat.mul(3n, 1n+p), order_of(l), en, sixty(ed), fn, sixty(fd), order_has3(l), sup_coal(a, p, en, ed, hc), sup_sand(a, p, fn, fd, hs), @lin{{1 <= 3*(1 + p)}}, rate_fits(a, p, le), ow)))

def runs_N(+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n))) ->
    S.sure_from(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), B.init(B.Job{p4x2(cn, cd, sn, sd), M.Nominal{}, l})):
  %Equal.sym(B.Live, B.init(B.Job{p4x2(cn, cd, sn, sd), M.Nominal{}, l}), emb(run0(M.Nominal{}, l, cn, cd, sn, sd)), init_eq(M.Nominal{}, l, cn, cd, sn, sd)) : S.sure_from(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), _)
  (Nat.mul(225n, 1n+p), +w => fair => runs_N.at(w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    owes_fair(w, M.Nominal{}, order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, sixty(ed), fn, sixty(fd), u0(), fair)))

def runs_F.at(+w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n)),
  +ow: Owes(w, M.Float{}, order_of(l), en, sixty(ed), fn, sixty(fd), 0n, 0n, u0())) ->
    I.covers(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, plant_of(gain_of(M.Float{}), full_of(M.Float{}), order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), state(u0())))), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))))):
  %Equal.sym(Nat, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, plant_of(gain_of(M.Float{}), full_of(M.Float{}), order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), state(u0())), works(w, M.Float{}, order_of(l), u0()), gain_work(w, order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), u0())) :
    I.covers(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))))
  A.covers_of_le(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, works(w, M.Float{}, order_of(l), u0()))), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))), end_F(a, p, S.ticks(w), works(w, M.Float{}, order_of(l), u0()), beh0(w, M.Float{}, Nat.mul(2n, a), Nat.mul(3n, 1n+p), order_of(l), en, sixty(ed), fn, sixty(fd), order_has3(l), sup_coal(a, p, en, ed, hc), sup_sand(a, p, fn, fd, hs), @lin{{1 <= 3*(1 + p)}}, rate_fits(a, p, le), ow)))

def runs_F(+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n))) ->
    S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, guard(en, ed, fn, fd), B.init(B.Job{p4x2(cn, cd, sn, sd), M.Float{}, l})):
  %Equal.sym(B.Live, B.init(B.Job{p4x2(cn, cd, sn, sd), M.Float{}, l}), emb(run0(M.Float{}, l, cn, cd, sn, sd)), init_eq(M.Float{}, l, cn, cd, sn, sd)) : S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, guard(en, ed, fn, fd), _)
  (Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))), +w => fair => runs_F.at(w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    owes_fair(w, M.Float{}, order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, sixty(ed), fn, sixty(fd), u0(), fair)))

def one_steady(r: R.Rate, c: R.Rate, s: R.Rate, gc: R.Rate, gd: R.Rate, +l: B.Luck, +le: R.Le(r, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), r, gc, gd)) ->
    AU.SteadyAny(KU.begin(Tb.chosen(1n), c, s, M.Nominal{}, l), KU.begin(Tb.chosen(1n), c, s, M.Float{}, l), r, S.asked(Tb.made(Tb.chosen(1n), gc, gd))):
  match r c s gc gd:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+h1, +h2) = g
      (+hc, +hs) = h1
      (runs_N(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le), runs_F(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le))

# The 4x2 for one smelter, at any rate up to 1.5 silicon a second, keeps up for
# every arrival pattern of coal and sand that keeps the guarantee, for every luck.
law one_any:
  AU.AnyUp(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)))

def one_any():
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    one_steady(r, c, s, gc, gd, l, R.trans(r, Tb.rate(Tb.units_at(1n)), Tb.most(1n), le, {==}), g)
