import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as AU
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Built.bend as Bu
import ./BuiltUp.bend as Bd
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./KeepUp.bend as KU
import ./Law.bend as L
import ./Machine.bend as M
import ./OneAny.bend as O
import ./Rate.bend as R
import ./Table.bend as Tb
import ./Timing.bend as T

# The 4x2 for one smelter keeps up in whatever order its blocks were built
# (built_one). Written by explore/audit/built.py from the last part of
# OneAny.bend; only the start differs. OneAny's invariant asks of the order that
# each block is in it once, and any other order has that too (Built.sum_same).

def filed() -> +List<Nat>:
  [0n, 1n, 2n, 3n, 5n, 6n, 7n]

def start_of(+build: +List<Nat>) -> F.U:
  F.U{F.z0(), build, 0n, 0n, 0n, False{}, False{}}

def is_sum(~f: Nat -> Bool, xs: +List<Nat>) -> {F.cf(~f, xs) == Bu.sum(~(x => M.ones(f(x))), xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(f(x)), z), F.cf(~f, r), Bu.sum(~(x => M.ones(f(x))), r), is_sum(~f, r))

def below() -> M.Listed(8n, filed()):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))

def as_filed(~f: Nat -> Bool, +build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> {F.cf(~f, filed()) == F.cf(~f, build) : Nat}:
  Equal.sym(Nat, F.cf(~f, build), F.cf(~f, filed()),
    Equal.trans(Nat, F.cf(~f, build), Bu.sum(~(x => M.ones(f(x))), build), F.cf(~f, filed()), is_sum(~f, build),
      Equal.trans(Nat, Bu.sum(~(x => M.ones(f(x))), build), Bu.sum(~(x => M.ones(f(x))), filed()), F.cf(~f, filed()),
        Bu.sum_same(~(x => M.ones(f(x))), build, filed(), 8n, so, below()),
        Equal.sym(Nat, F.cf(~f, filed()), Bu.sum(~(x => M.ones(f(x))), filed()), is_sum(~f, filed())))))

def counted(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed()))) -> F.Cn(build, Nil{}, 0n, 0n, 0n):
  %as_filed(~F.at0, build, so) : F.CnN(_, F.cf(~F.at1, build), F.cf(~F.at2, build), F.cf(~F.at3, build), F.cf(~F.big, build), F.cf(~F.any, build), 0n, 0n, 0n, 0n, 0n, 0n, F.zz(0n), F.zz(0n), F.zz(0n))
  %as_filed(~F.at1, build, so) : F.CnN(F.cf(~F.at0, filed()), _, F.cf(~F.at2, build), F.cf(~F.at3, build), F.cf(~F.big, build), F.cf(~F.any, build), 0n, 0n, 0n, 0n, 0n, 0n, F.zz(0n), F.zz(0n), F.zz(0n))
  %as_filed(~F.at2, build, so) : F.CnN(F.cf(~F.at0, filed()), F.cf(~F.at1, filed()), _, F.cf(~F.at3, build), F.cf(~F.big, build), F.cf(~F.any, build), 0n, 0n, 0n, 0n, 0n, 0n, F.zz(0n), F.zz(0n), F.zz(0n))
  %as_filed(~F.at3, build, so) : F.CnN(F.cf(~F.at0, filed()), F.cf(~F.at1, filed()), F.cf(~F.at2, filed()), _, F.cf(~F.big, build), F.cf(~F.any, build), 0n, 0n, 0n, 0n, 0n, 0n, F.zz(0n), F.zz(0n), F.zz(0n))
  %as_filed(~F.big, build, so) : F.CnN(F.cf(~F.at0, filed()), F.cf(~F.at1, filed()), F.cf(~F.at2, filed()), F.cf(~F.at3, filed()), _, F.cf(~F.any, build), 0n, 0n, 0n, 0n, 0n, 0n, F.zz(0n), F.zz(0n), F.zz(0n))
  %as_filed(~F.any, build, so) : F.CnN(F.cf(~F.at0, filed()), F.cf(~F.at1, filed()), F.cf(~F.at2, filed()), F.cf(~F.at3, filed()), F.cf(~F.big, filed()), _, 0n, 0n, 0n, 0n, 0n, 0n, F.zz(0n), F.zz(0n), F.zz(0n))
  F.cn_start()

def inv0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +md1: O.Le(1n, md)) -> O.Inv(t, md, u1, u2, 0n, 0n, 39n, 70n, 0n, start_of(build)):
  (40n, (20n, (F.D0{}, (F.D0{}, (0n, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{40n}}, T.Plus{T.Plus{T.K{39n}, T.K{70n}}, T.Times{40n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{1n}}}}}, [], [], Unit{}, {==}), (F.k6(), ({==}, (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.V{2n}}], [Nat.mul(md, u1), Nat.mul(md, 0n), Nat.mul(Nat.mul(md, u1), 40n)], (A.le_of_eq(Nat.mul(40n, Nat.mul(md, u1)), Nat.mul(Nat.mul(md, u1), 40n), A.mul_comm(40n, Nat.mul(md, u1))), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{20n}}, T.Plus{T.Plus{T.K{39n}, T.K{70n}}, T.Times{20n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{1n}}}}}, [], [], Unit{}, {==}), (F.k6(), ({==}, (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{0n}}, T.Plus{T.Times{20n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.V{2n}}], [Nat.mul(md, u2), Nat.mul(md, 0n), Nat.mul(Nat.mul(md, u2), 20n)], (A.le_of_eq(Nat.mul(20n, Nat.mul(md, u2)), Nat.mul(Nat.mul(md, u2), 20n), A.mul_comm(20n, Nat.mul(md, u2))), Unit{}), {==}), (F.k6(), ({==}, (F.clk0(t), (md1, ({==}, counted(build, so)))))))))))))))))))

def beh0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +h3: M.Yes(F.has3(ks)), +sup1: O.Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: O.Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: O.Le(1n, md), +kdmd: O.Le(kd, md), +ow: O.Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, start_of(build))) ->
    O.Le(Nat.mul(kd, S.ticks(w)), Nat.add(Nat.mul(md, O.works(w, t, ks, start_of(build))), Nat.mul(71n, md))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{71n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{70n, T.V{2n}}}], [Nat.mul(kd, S.ticks(w)), Nat.mul(md, O.works(w, t, ks, start_of(build))), md, Nat.mul(md, 70n)], (O.beh(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, start_of(build), h3, sup1, sup2, md1, kdmd, inv0(build, so, t, md, 1n+gp1, 1n+gp2, md1), ow, O.step_of_w(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, start_of(build), h3, sup1, sup2, md1, kdmd, inv0(build, so, t, md, 1n+gp1, 1n+gp2, md1), ow)), (A.le_of_eq(Nat.mul(md, 70n), Nat.mul(70n, md), A.mul_comm(md, 70n)), Unit{})), {==})

def sel0(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +w: +List<S.Haul>, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +h3: M.Yes(F.has3(ks)), +sup1: O.Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: O.Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: O.Le(1n, md), +kdmd: O.Le(kd, md), +ow: O.Owes(w, M.Nominal{}, ks, gn1, gp1, gn2, gp2, 0n, 0n, start_of(build))) ->
    O.Le(O.works(w, M.Nominal{}, ks, start_of(build)), Nat.add(Nat.mul(40n, O.sells(w, M.Nominal{}, ks, start_of(build))), 79n)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.K{79n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.K{40n}}, T.K{39n}}}], [O.works(w, M.Nominal{}, ks, start_of(build)), O.sells(w, M.Nominal{}, ks, start_of(build))], (O.sel(w, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, start_of(build), h3, sup1, sup2, md1, kdmd, inv0(build, so, M.Nominal{}, md, 1n+gp1, 1n+gp2, md1), ow, O.step_of_w(w, M.Nominal{}, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, start_of(build), h3, sup1, sup2, md1, kdmd, inv0(build, so, M.Nominal{}, md, 1n+gp1, 1n+gp2, md1), ow)), Unit{}), {==})

def runs_N.at(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n)),
  +ow: O.Owes(w, M.Nominal{}, F.order_of(l), en, O.sixty(ed), fn, O.sixty(fd), 0n, 0n, start_of(build))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~B.silicon, w, O.plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(start_of(build))))), Nat.mul(225n, 1n+p))):
  %Equal.sym(Nat, S.gained(~B.silicon, w, O.plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(start_of(build))), O.sells(w, M.Nominal{}, F.order_of(l), start_of(build)), O.gain_sil(w, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), start_of(build))) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(225n, 1n+p)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, O.sells(w, M.Nominal{}, F.order_of(l), start_of(build)))), Nat.mul(225n, 1n+p)), O.end_N(a, p, S.ticks(w), O.works(w, M.Nominal{}, F.order_of(l), start_of(build)), O.sells(w, M.Nominal{}, F.order_of(l), start_of(build)), beh0(build, so, w, M.Nominal{}, Nat.mul(2n, a), Nat.mul(3n, 1n+p), F.order_of(l), en, O.sixty(ed), fn, O.sixty(fd), F.order_has3(l), F.sup_coal(a, p, en, ed, hc), F.sup_sand(a, p, fn, fd, hs), T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}), F.rate_fits(a, p, le), ow), sel0(build, so, w, Nat.mul(2n, a), Nat.mul(3n, 1n+p), F.order_of(l), en, O.sixty(ed), fn, O.sixty(fd), F.order_has3(l), F.sup_coal(a, p, en, ed, hc), F.sup_sand(a, p, fn, fd, hs), T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}), F.rate_fits(a, p, le), ow)))

def begun(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +build: +List<Nat>) -> B.Live:
  L.start(L.Built{build}, B.Job{F.p4x2(cn, cd, sn, sd), t, l})

def live_of(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +build: +List<Nat>) -> B.Live:
  F.emb(F.Run{F.Env{F.order_of(l), F.gain_of(t), F.full_of(t), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, start_of(build)})

def begins(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +build: +List<Nat>) -> {begun(t, l, cn, cd, sn, sd, build) == live_of(t, l, cn, cd, sn, sd, build) : B.Live}:
  Equal.cong(B.Live, B.Live, x => L.reorder(x, build), B.init(B.Job{F.p4x2(cn, cd, sn, sd), t, l}), F.emb(F.run0(t, l, cn, cd, sn, sd)), F.init_eq(t, l, cn, cd, sn, sd))

def runs_N(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n))) ->
    S.sure_from(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, O.guard(en, ed, fn, fd), begun(M.Nominal{}, l, cn, cd, sn, sd, build)):
  %Equal.sym(B.Live, begun(M.Nominal{}, l, cn, cd, sn, sd, build), live_of(M.Nominal{}, l, cn, cd, sn, sd, build), begins(M.Nominal{}, l, cn, cd, sn, sd, build)) : S.sure_from(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, O.guard(en, ed, fn, fd), _)
  (Nat.mul(225n, 1n+p), +w => fair => runs_N.at(build, so, w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    O.owes_fair(w, M.Nominal{}, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, O.sixty(ed), fn, O.sixty(fd), start_of(build), fair)))

def runs_F.at(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n)),
  +ow: O.Owes(w, M.Float{}, F.order_of(l), en, O.sixty(ed), fn, O.sixty(fd), 0n, 0n, start_of(build))) ->
    I.covers(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, O.plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(start_of(build))))), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))))):
  %Equal.sym(Nat, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, O.plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(start_of(build))), O.works(w, M.Float{}, F.order_of(l), start_of(build)), O.gain_work(w, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), start_of(build))) :
    I.covers(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))))
  A.covers_of_le(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, O.works(w, M.Float{}, F.order_of(l), start_of(build)))), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))), O.end_F(a, p, S.ticks(w), O.works(w, M.Float{}, F.order_of(l), start_of(build)), beh0(build, so, w, M.Float{}, Nat.mul(2n, a), Nat.mul(3n, 1n+p), F.order_of(l), en, O.sixty(ed), fn, O.sixty(fd), F.order_has3(l), F.sup_coal(a, p, en, ed, hc), F.sup_sand(a, p, fn, fd, hs), T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}), F.rate_fits(a, p, le), ow)))

def runs_F(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n))) ->
    S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, O.guard(en, ed, fn, fd), begun(M.Float{}, l, cn, cd, sn, sd, build)):
  %Equal.sym(B.Live, begun(M.Float{}, l, cn, cd, sn, sd, build), live_of(M.Float{}, l, cn, cd, sn, sd, build), begins(M.Float{}, l, cn, cd, sn, sd, build)) : S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, O.guard(en, ed, fn, fd), _)
  (Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))), +w => fair => runs_F.at(build, so, w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    O.owes_fair(w, M.Float{}, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, O.sixty(ed), fn, O.sixty(fd), start_of(build), fair)))

def one_steady(+build: +List<Nat>, +so: M.Yes(L.shuffled(build, filed())), r: R.Rate, c: R.Rate, s: R.Rate, gc: R.Rate, gd: R.Rate, +l: B.Luck, +le: R.Le(r, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), r, gc, gd)) ->
    AU.SteadyAny(Bd.begin(Tb.chosen(1n), c, s, M.Nominal{}, l, build), Bd.begin(Tb.chosen(1n), c, s, M.Float{}, l, build), r, S.asked(Tb.made(Tb.chosen(1n), gc, gd))):
  match r c s gc gd:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+h1, +h2) = g
      (+hc, +hs) = h1
      (runs_N(build, so, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le), runs_F(build, so, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le))

# OneAny.one_any for every order of the blocks: the smelter, the three belts of
# the print, the two belts outside that bring the supply and the one behind the
# outlet.
law built_one:
  Bd.AnyBuilt(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)), filed())

def built_one():
  +build => +so => +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    one_steady(build, so, r, c, s, gc, gd, l, R.trans(r, Tb.rate(Tb.units_at(1n)), Tb.most(1n), le, {==}), g)
