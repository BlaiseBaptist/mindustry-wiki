import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruTurn.bend as Tn
import ./MultiDuoClock.bend as Dk
import ./MultiDuoOne.bend as D
import ./MultiDuoOrder.bend as Or
import ./MultiDuoSteps.bend as Sc
import ./MultiDuoStockB.bend as St
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiQuickUp.bend as Qu
import ./PressClock.bend as Ck
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The turn of crucible B in the 6x4 for two (MultiDuoOne.bend): it stands still, works
# or ends a craft, and then hands out from its store if this is such a tick.
# Written by explore/multi/gen_duo_turn.py and fill.py.
#
# D: a step of work. V: a silicon, an eighth of a craft. qs, qc, qy: a sand, a coal,
# a pyratite. The craft ends within 1 + g ticks of work. f: ticks to the next tick
# with offers from the store. xs, xc, xy: what the other crucible holds, oth: what its
# steps to come are worth, M: its way out. lag: the work asked and not done by both.
# lo: the most of it after this turn, top: when a crucible lacks something.
# The silicon alone: 10 k + due(j, f) is at most the steps to come and 3 more before
# the turn, 4 after it, so the store is never full.


def Way(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{+b, +low, +n}:
      M.Both(Ta.K(ro, b, low, Nat.add(R, u)), In.Dry(b, low, n))

# The state after the crucible's turn.
type Pr is Data:
  Pr{s: Nat, c: Nat, k: Nat, y: Nat, p: U32, tn: Nat, O: On.Bt, rest: +List<Nat>, lag: Nat, g: Nat, j: Nat, r: Nat}

def Fine(x: Pr, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat) -> Data:
  match x:
    case Pr{+s2, +c2, +k2, +y2, +p2, +tn2, +O2, +rest2, +lag2, +g2, +j2, +r2}:
      M.Both({Sc.visit(tm, late, na, nb, t, 1n, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s2, c2, k2, y2, p2, tn2}, M, O2, S, C, Y, z0, z1, z3, Con{1n, done}, rest2, 0n) : G.Work},
        M.Both(M.Both(Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xs, s2), Tu.tally(rest2, Tu.Of{8n})), M.Both(Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xc, c2), Tu.tally(rest2, Tu.Of{9n})), Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xy, y2), Tu.tally(rest2, Tu.Of{10n})))),
          M.Both(M.Both(T.Le(s2, 30n), M.Both(T.Le(c2, 30n), T.Le(y2, 30n))),
            M.Both(M.Both(Way(O2, ro, A.pred(St.due(j2, f)), Tu.tally(rest2, Tu.Of{7n})), T.Le(1n, St.due(j2, f))),
              M.Both(M.Both(M.Both(Ck.Wound(tm, 1n+g2, 0n, p2), Dk.Rest(tm, r2, p2)), T.Le(1n+g2, 90n)),
                M.Both(Or.Ord(Nil{}, rest2, Lo.nap(M), Lo.nap(O2), Lo.nap(S), Lo.nap(C), Lo.nap(Y)),
                  M.Both(M.Both(T.Le(lag2, lo), T.Le(lag2, lag)),
                    M.Both(T.Le(Nat.add(Nat.mul(k2, 10n), St.due(j2, f)), 5n+r2),
                      T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(Nat.add(k2, Lo.held(O2)), V))))))))))))

def Turn(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat) -> Data:
  Sigma<&2, &2, Pr, x => Fine(x, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r)>

# ---- The model ----

def cooks(+rd: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat) -> G.Moved:
  G.cook(rd, Rs.silicon_crucible(), [s, c, k, y], p, tn, Ck.gain(tm), Ck.full(tm), D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n))

def turn_is(+rd: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == rd : Bool}) -> {Sc.visit(tm, late, na, nb, t, 1n, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == G.settle(1n, G.dump(B.fire_of(t), D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), cooks(rd, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r))) : G.Work}:
  %Equal.trans(Bool, ((True{} && (Tn.power(late, t) && Nat.is_lt(k, 23n))) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && (Nat.is_le(0n, k) && (Nat.is_le(1n, y) && True{}))))), (Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))), rd,
      Tn.ready_as(Tn.power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(0n, k), Nat.is_le(1n, y), A.zero_le(k)), e) :
    {Sc.visit(tm, late, na, nb, t, 1n, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == G.settle(1n, G.dump(B.fire_of(t), D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), cooks(_, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r))) : G.Work}
  {==}

# ---- The way out when the crucible has had its turn ----

def Calm(f: Nat, k: Nat, +j: Nat) -> Data:
  match f:
    case 0n:
      St.Calm(k, j)
    case 1n+i:
      Unit

def Norm(+ro: +List<Ta.Page>, +b: Li.Pos, +low: U32, +f: Nat, +x: Nat, +lim: Nat) -> Data:
  Sigma<&2, &2, Nat, j2 => M.Both(T.Le(1n, St.due(j2, f)), M.Both(Ta.K(ro, b, low, St.due(j2, f)), T.Le(Nat.add(x, St.due(j2, f)), lim)))>

def norm(k: Nat, j: Nat, f: Nat, +ro: +List<Ta.Page>, +b: Li.Pos, +low: U32, +r: Nat, ko: Ta.K(ro, b, low, St.due(j, f)), +q: Calm(f, k, j), +h: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 5n+r)) -> Norm(ro, b, low, f, Nat.mul(k, 10n), 5n+r):
  match k j f:
    case +k +j 1n++i:
      (j, (A.le_trans(1n, 1n+i, St.due(j, 1n+i), A.zero_le(i), A.le_add_l(Nat.mul(j, 5n), 1n+i)), (ko, h)))
    case +k 1n++j 0n:
      (1n+j, ({==}, (ko, h)))
    case 0n 0n 0n:
      (1n, ({==}, (Ta.k_more(ro, b, low, 0n, 5n, ko, {==}), A.zero_le(r))))
    case 1n++k 0n 0n:
      Empty.absurd(Norm(ro, b, low, 0n, Nat.mul(1n+k, 10n), 5n+r), M.clash(q))

def way_none(+ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +R: Nat, +u: Nat, +n: Nat, +g: T.Le(n, 60n)) -> Way(On.Bt{Li.P0{}, M.one(), n}, ro, R, u):
  ((Ta.Ix{0n, 0n}, (iO, A.le_trans(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, Nat.add(R, u), A.le_of_eq(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO), A.zero_le(Nat.add(R, u))))), ({==}, g))

def asleep(b: Li.Pos, +ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +low: U32, +n: Nat, +R: Nat, +u: Nat, +h: {Nat.is_eq(n, 60n) == True{} : Bool}, d: In.Dry(b, low, n)) -> Way(On.Bt{b, low, n}, ro, R, u):
  match b:
    case Li.P0{}:
      (+d1, d2) = d
      %Equal.sym(U32, low, M.one(), d1) : Way(On.Bt{Li.P0{}, _, n}, ro, R, u)
      way_none(ro, iO, jO, R, u, n, d2)
    case Li.P1{h0}:
      Empty.absurd(Way(On.Bt{Li.P1{h0}, low, n}, ro, R, u), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; h)))
    case Li.P2{h0, h1}:
      Empty.absurd(Way(On.Bt{Li.P2{h0, h1}, low, n}, ro, R, u), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; h)))
    case Li.P3{h0, h1, h2}:
      Empty.absurd(Way(On.Bt{Li.P3{h0, h1, h2}, low, n}, ro, R, u), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; h)))

def goes(z: Bool, +ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +b: Li.Pos, +low: U32, +n: Nat, +d: Nat, +h1: T.Le(1n, d), +e: {Nat.is_eq(n, 60n) == z : Bool}, k: Ta.K(ro, b, low, d), dr: In.Dry(b, low, n)) -> Way(On.Bt{b, low, n}, ro, A.pred(d), M.ones(Bool.not(z))):
  match z:
    case True{}:
      asleep(b, ro, iO, jO, low, n, A.pred(d), 0n, e, dr)
    case False{}:
      ((%Tn.one_more(d, h1) : Ta.K(ro, b, low, _); k), dr)

def way_as(+x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, +v: Nat, +e: {u == v : Nat}, i: Way(x, ro, R, u)) -> Way(x, ro, R, v):
  %e : Way(x, ro, R, _)
  i

# ---- How often a belt comes ----

def of_6(+rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, or: Or.Ord(Nil{}, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{6n}) == Po.awake(n6) : Nat}:
  Or.of_6(Nil{}, rest, n6, n7, n8, n9, n10, {==}, or)

def of_7(+rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, or: Or.Ord(Nil{}, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{7n}) == Po.awake(n7) : Nat}:
  Or.of_7(Nil{}, rest, n6, n7, n8, n9, n10, {==}, or)

def of_8(+rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, or: Or.Ord(Nil{}, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{8n}) == Po.awake(n8) : Nat}:
  Or.of_8(Nil{}, rest, n6, n7, n8, n9, n10, {==}, or)

def of_9(+rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, or: Or.Ord(Nil{}, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{9n}) == Po.awake(n9) : Nat}:
  Or.of_9(Nil{}, rest, n6, n7, n8, n9, n10, {==}, or)

def of_10(+rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, or: Or.Ord(Nil{}, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{10n}) == Po.awake(n10) : Nat}:
  Or.of_10(Nil{}, rest, n6, n7, n8, n9, n10, {==}, or)

# ---- What the turn leaves ----


def last(+k2: Nat, +tn2: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat, +rest2: +List<Nat>, +j3: Nat, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +r2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +vis: {Sc.visit(tm, late, na, nb, t, 1n, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == G.settle(1n, St.moved(St.Sk{k2, tn2, b2, low2, nap2, rest2, j3}, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, s2, c2, y2, p2, S, C, Y, z0, z1, z3, done, 0n)) : G.Work}, +n8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xs, s2), Tu.tally(rest, Tu.Of{8n})), +n9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xc, c2), Tu.tally(rest, Tu.Of{9n})), +n10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xy, y2), Tu.tally(rest, Tu.Of{10n})), +full2: M.Both(T.Le(s2, 30n), M.Both(T.Le(c2, 30n), T.Le(y2, 30n))), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +w2: M.Both(Ck.Wound(tm, 1n+g2, 0n, p2), Dk.Rest(tm, r2, p2)), +g90: T.Le(1n+g2, 90n), +hl2: M.Both(T.Le(lag2, lo), T.Le(lag2, lag)), +psi2: T.Le(Z2, 5n+r2), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V)))),
  +dr2: In.Dry(b2, low2, nap2), +ct: {Nat.add(k2, Li.count(b2)) == tot2 : Nat}, +or2: Or.Ord(Nil{}, rest2, Lo.nap(M), nap2, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), nm: Norm(ro, b2, low2, f, Nat.mul(k2, 10n), 5n+r2)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  (+j2, u1) = nm
  (+d1, u2) = u1
  (kk, psi3) = u2
  (Pr{s2, c2, k2, y2, p2, tn2, On.Bt{b2, low2, nap2}, rest2, lag2, g2, j2, r2}, (vis,
    ((Tn.in_new(S, 8n, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xs, s2), rest, rest2, Po.awake(Lo.nap(S)), of_8(rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), of_8(rest2, Lo.nap(M), nap2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or2), n8), (Tn.in_new(C, 9n, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xc, c2), rest, rest2, Po.awake(Lo.nap(C)), of_9(rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), of_9(rest2, Lo.nap(M), nap2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or2), n9), Tn.in_new(Y, 10n, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xy, y2), rest, rest2, Po.awake(Lo.nap(Y)), of_10(rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), of_10(rest2, Lo.nap(M), nap2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or2), n10))),
      (full2, ((way_as(On.Bt{b2, low2, nap2}, ro, A.pred(St.due(j2, f)), Po.awake(nap2), Tu.tally(rest2, Tu.Of{7n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{7n}), Po.awake(nap2), of_7(rest2, Lo.nap(M), nap2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or2)), goes(Nat.is_eq(nap2, 60n), ro, iO, jO, b2, low2, nap2, St.due(j2, f), d1, {==}, kk, dr2)), d1),
        ((w2, g90), (or2, (hl2, (psi3, (%Equal.sym(Nat, Nat.add(k2, Li.count(b2)), tot2, ct) : T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(_, V)))); book))))))))))

def calm_as(z: Bool, f: Nat, +k2: Nat, +tn2: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat, +rest2: +List<Nat>, +j3: Nat, +h: {z == Nat.is_eq(f, 0n) : Bool}, q: St.calm_when(z, St.Sk{k2, tn2, b2, low2, nap2, rest2, j3})) -> Calm(f, k2, j3):
  match z f:
    case True{} 0n:
      q
    case False{} 0n:
      Empty.absurd(St.Calm(k2, j3), A.false_true(h))
    case z 1n+i:
      Unit{}

def when(z: Bool, f: Nat, +h: {z == Nat.is_eq(f, 0n) : Bool}) -> St.When(z, f):
  match z f:
    case True{} 0n:
      {==}
    case True{} 1n+i:
      Empty.absurd({1n+i == 0n : Nat}, A.true_false(h))
    case False{} f:
      Unit{}

def after(x: St.Sk, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +r2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +vis: {Sc.visit(tm, late, na, nb, t, 1n, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == G.settle(1n, St.moved(x, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, s2, c2, y2, p2, S, C, Y, z0, z1, z3, done, 0n)) : G.Work}, +n8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xs, s2), Tu.tally(rest, Tu.Of{8n})), +n9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xc, c2), Tu.tally(rest, Tu.Of{9n})), +n10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xy, y2), Tu.tally(rest, Tu.Of{10n})), +full2: M.Both(T.Le(s2, 30n), M.Both(T.Le(c2, 30n), T.Le(y2, 30n))), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +w2: M.Both(Ck.Wound(tm, 1n+g2, 0n, p2), Dk.Rest(tm, r2, p2)), +g90: T.Le(1n+g2, 90n), +hl2: M.Both(T.Le(lag2, lo), T.Le(lag2, lag)), +psi2: T.Le(Z2, 5n+r2), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V)))), h: St.Hold(x, ro, f, Lo.nap(M), Lo.nap(S), Lo.nap(C), Lo.nap(Y), done, tot2, Z2), q: St.calm_when(B.fire_of(t), x)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  match x:
    case St.Sk{+k2, +tn2, +b2, +low2, +nap2, +rest2, +j3}:
      (kw, u1) = h
      (dr2, u2) = u1
      (ct, u3) = u2
      (+zz, or2) = u3
      last(k2, tn2, b2, low2, nap2, rest2, j3, s2, c2, y2, p2, g2, lag2, tot2, Z2, r2, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, vis, n8, n9, n10, full2, or, w2, g90, hl2, psi2, book, dr2, ct, or2,
        norm(k2, j3, f, ro, b2, low2, r2, kw, calm_as(B.fire_of(t), f, k2, tn2, b2, low2, nap2, rest2, j3, hf, q), A.le_trans(Nat.add(Nat.mul(k2, 10n), St.due(j3, f)), Z2, 5n+r2, zz, psi2)))

# From what the craft leaves to what the turn leaves.
def handed(+rd: Bool, +x: St.Sk, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +r2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == rd : Bool}, +e1: {cooks(rd, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r) == St.moved(x, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, s2, c2, y2, p2, S, C, Y, z0, z1, z3, done, 0n) : G.Moved}, +n8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xs, s2), Tu.tally(rest, Tu.Of{8n})), +n9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xc, c2), Tu.tally(rest, Tu.Of{9n})), +n10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xy, y2), Tu.tally(rest, Tu.Of{10n})), +full2: M.Both(T.Le(s2, 30n), M.Both(T.Le(c2, 30n), T.Le(y2, 30n))), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +w2: M.Both(Ck.Wound(tm, 1n+g2, 0n, p2), Dk.Rest(tm, r2, p2)), +g90: T.Le(1n+g2, 90n), +hl2: M.Both(T.Le(lag2, lo), T.Le(lag2, lag)), +psi2: T.Le(Z2, 5n+r2), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V)))), dm: St.Dumped(B.fire_of(t), G.dump(B.fire_of(t), D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), St.moved(x, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, s2, c2, y2, p2, S, C, Y, z0, z1, z3, done, 0n)), Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, s2, c2, y2, p2, S, C, Y, z0, z1, z3, done, 0n, ro, f, Lo.nap(M), Lo.nap(S), Lo.nap(C), Lo.nap(Y), tot2, Z2)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  (+x2, u1) = dm
  (+e2, u2) = u1
  (h, q) = u2
  after(x2, s2, c2, y2, p2, g2, lag2, tot2, Z2, r2, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r,
    (%e2 : {Sc.visit(tm, late, na, nb, t, 1n, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == G.settle(1n, _) : G.Work}; %e1 : {Sc.visit(tm, late, na, nb, t, 1n, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == G.settle(1n, G.dump(B.fire_of(t), D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), _)) : G.Work}; turn_is(rd, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, e)), n8, n9, n10, full2, or, w2, g90, hl2, psi2, book, h, q)

def finish(+rd: Bool, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +r2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == rd : Bool}, sk: St.Step(cooks(rd, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r), Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, s2, c2, y2, p2, S, C, Y, z0, z1, z3, done, 0n, ro, f, Lo.nap(M), Lo.nap(S), Lo.nap(C), Lo.nap(Y), tot2, Z2), +n8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xs, s2), Tu.tally(rest, Tu.Of{8n})), +n9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xc, c2), Tu.tally(rest, Tu.Of{9n})), +n10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g2, D)), lag2, Nat.add(xy, y2), Tu.tally(rest, Tu.Of{10n})), +full2: M.Both(T.Le(s2, 30n), M.Both(T.Le(c2, 30n), T.Le(y2, 30n))), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +w2: M.Both(Ck.Wound(tm, 1n+g2, 0n, p2), Dk.Rest(tm, r2, p2)), +g90: T.Le(1n+g2, 90n), +hl2: M.Both(T.Le(lag2, lo), T.Le(lag2, lag)), +psi2: T.Le(Z2, 5n+r2), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V))))) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  (+x, u1) = sk
  (+e1, h) = u1
  handed(rd, x, s2, c2, y2, p2, g2, lag2, tot2, Z2, r2, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, e, e1, n8, n9, n10, full2, or, w2, g90, hl2, psi2, book, St.store(B.fire_of(t), x, tm, late, na, nb, t, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, s2, c2, y2, p2, S, C, Y, z0, z1, z3, done, 0n, ro, f, Lo.nap(M), Lo.nap(S), Lo.nap(C), Lo.nap(Y), okO, jO, up, tot2, Z2, when(B.fire_of(t), f, hf), h))

# ---- It stands still ----


def idles(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +i8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n})), +i9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n})), +i10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n})), +full: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n))), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +w: Ck.Wound(tm, 1n+g, 0n, p), +rl: Dk.Rest(tm, r, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +hl: T.Le(lag, Nat.add(D, lo)), +psi: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r), +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == False{} : Bool}, +ht: T.Le(lag, top)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  +x = {Nat.mul(Nat.add(k, Li.count(b)), V) : Nat}
  +v = {Nat.mul(1n+g, D) : Nat}
  finish(False{}, s, c, y, p, g, lag, Nat.add(k, Li.count(b)), Nat.add(Nat.mul(k, 10n), St.due(j, f)), r, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, e, (St.Sk{k, tn, b, low, nap, rest, j}, ({==}, (ko, (dr, ({==}, (A.le_refl(Nat.add(Nat.mul(k, 10n), St.due(j, f))), or)))))), i8, i9, i10, full, or, (w, rl), g90, (A.le_trans(lag, top, lo, ht, tl), A.le_refl(lag)), A.le_trans(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r, 5n+r, psi, A.le_succ(4n+r)),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}}, [], [lag, Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g, D)], Unit{}, {==}))

# ---- It works ----

# What a crucible pays with m items when a craft ends, or with none, beside the other's.
def beside(+a: Nat, +a2: Nat, +x: Nat, +q: Nat, +old: Nat, +new: Nat, +oth: Nat, +u: Nat, +h: T.Le(Nat.add(Nat.mul(a, q), old), Nat.add(u, Nat.add(Nat.mul(a2, q), new)))) -> T.Le(Nat.add(Nat.mul(Nat.add(x, a), q), Nat.add(oth, old)), Nat.add(u, Nat.add(Nat.mul(Nat.add(x, a2), q), Nat.add(oth, new)))):
  +d1 = {Nat.mul(a, q) : Nat}
  +d2 = {Nat.mul(a2, q) : Nat}
  +d3 = {Nat.mul(x, q) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.add(x, a), q), Nat.add(Nat.mul(x, q), Nat.mul(a, q)), A.add_mul(x, a, q)) : T.Le(Nat.add(_, Nat.add(oth, old)), Nat.add(u, Nat.add(Nat.mul(Nat.add(x, a2), q), Nat.add(oth, new))))
  %Equal.sym(Nat, Nat.mul(Nat.add(x, a2), q), Nat.add(Nat.mul(x, q), Nat.mul(a2, q)), A.add_mul(x, a2, q)) : T.Le(Nat.add(Nat.add(Nat.mul(x, q), Nat.mul(a, q)), Nat.add(oth, old)), Nat.add(u, Nat.add(_, Nat.add(oth, new))))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}], [Nat.mul(x, q), Nat.mul(a, q), oth, old, u, Nat.mul(a2, q), new], (h, Unit{}), {==})

def paid(+a: Nat, +q: Nat, +D: Nat, +i: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(2n+i, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(1n+i, D)))):
  +d1 = {Nat.mul(a, q) : Nat}
  +v = {Nat.mul(i, D) : Nat}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Nat.mul(a, q), D, Nat.mul(i, D)], Unit{}, {==})

def pred_up(r: Nat) -> T.Le(4n+r, 5n+A.pred(r)):
  match r:
    case 0n:
      {==}
    case 1n++q:
      A.le_refl(q)

def steps(+i: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +j: Nat, +oth: Nat, +r: Nat, +i8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(2n+i, D)), lag, Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n})), +i9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(2n+i, D)), lag, Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n})), +i10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(2n+i, D)), lag, Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n})), +full: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n))),
  +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +w2: Ck.Wound(tm, 1n+i, 0n, Ck.cut(Ck.stepped(tm, p))), +rl2: Dk.Rest(tm, A.pred(r), Ck.cut(Ck.stepped(tm, p))), +g90: T.Le(2n+i, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +hl: T.Le(lag, Nat.add(D, lo)), +psi: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r), +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, 1n+i, j, oth, r):
  +x = {Nat.mul(Nat.add(k, Li.count(b)), V) : Nat}
  +v = {Nat.mul(i, D) : Nat}
  +m = {Nat.sub(lag, D) : Nat}
  +us = {Su.up(lag, D) : T.Le(lag, Nat.add(m, D))}
  finish(True{}, s, c, y, Ck.cut(Ck.stepped(tm, p)), i, Nat.sub(lag, D), Nat.add(k, Li.count(b)), Nat.add(Nat.mul(k, 10n), St.due(j, f)), A.pred(r), tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, 1n+i, j, oth, r, e,
    (St.Sk{k, tn, b, low, nap, rest, j}, ((%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), True{}, l) : {G.heat(_, Rs.silicon_crucible(), [s, c, k, y], Ck.stepped(tm, p), Ck.full(tm), tn, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) == G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, k, y], Ck.cut(Ck.stepped(tm, p)), tn}, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)} : G.Moved}; {==}),
      (ko, (dr, ({==}, (A.le_refl(Nat.add(Nat.mul(k, 10n), St.due(j, f))), or)))))),
    Be.works_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+i, D)), Nat.add(oth, Nat.mul(2n+i, D)), lag, Nat.add(xs, s), Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n}), D, i8, beside(s, s, xs, qs, Nat.mul(2n+i, D), Nat.mul(1n+i, D), oth, D, paid(s, qs, D, i))),
    Be.works_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+i, D)), Nat.add(oth, Nat.mul(2n+i, D)), lag, Nat.add(xc, c), Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n}), D, i9, beside(c, c, xc, qc, Nat.mul(2n+i, D), Nat.mul(1n+i, D), oth, D, paid(c, qc, D, i))),
    Be.works_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+i, D)), Nat.add(oth, Nat.mul(2n+i, D)), lag, Nat.add(xy, y), Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n}), D, i10, beside(y, y, xy, qy, Nat.mul(2n+i, D), Nat.mul(1n+i, D), oth, D, paid(y, qy, D, i))),
    full, or, (w2, rl2), A.le_trans(1n+i, 2n+i, 90n, A.le_succ(1n+i), g90), (Su.down(lag, D, lo, hl), Su.down(lag, D, lag, A.le_add_l(D, lag))), A.le_trans(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r, 5n+A.pred(r), psi, pred_up(r)),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}], [lag, Nat.mul(Nat.add(k, Li.count(b)), V), D, Nat.mul(i, D), Nat.sub(lag, D)], (us, Unit{}), {==}))

def steps.to(g: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +j: Nat, +oth: Nat, +r: Nat, +i8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n})), +i9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n})), +i10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n})), +full: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n))), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +w: Ck.Wound(tm, 1n+g, 0n, p), +rl: Dk.Rest(tm, r, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +hl: T.Le(lag, Nat.add(D, lo)), +psi: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r), +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}, wo: M.Both(T.Le(1n, g), Ck.Wound(tm, g, 0n, Ck.cut(Ck.stepped(tm, p))))) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  match g:
    case 0n:
      (w1, w2) = wo
      Empty.absurd(Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, 0n, j, oth, r), A.false_true(w1))
    case 1n++i:
      (w1, w2) = wo
      steps(i, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, j, oth, r, i8, i9, i10, full, ko, dr, w2, Dk.rest_on(tm, r, p, Ck.low_of(tm, 2n+i, 0n, p, w), rl), g90, or, hl, psi, e, l)

# ---- A craft ends ----


def heated(+k1: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +e: {k1 == k : Nat}) ->
    {G.offload(8n, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, done, 0n)) ==
     G.offload(8n, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), G.Moved{G.Craft{Rs.silicon_crucible(), [Nat.sub(s, 6n), Nat.sub(c, 4n), k1, Nat.sub(y, 1n)], Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), tn}, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)}) : G.Moved}:
  %Equal.sym(Nat, k1, k, e) : {G.offload(8n, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, done, 0n)) == G.offload(8n, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), G.Moved{G.Craft{Rs.silicon_crucible(), [Nat.sub(s, 6n), Nat.sub(c, 4n), _, Nat.sub(y, 1n)], Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), tn}, D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)}) : G.Moved}
  {==}

def step_as(+y0: G.Moved, +y1: G.Moved, +e: {y0 == y1 : G.Moved}, +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +f: Nat, +nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +tot: Nat, +Z: Nat, h: St.Step(y0, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, tot, Z)) -> St.Step(y1, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, tot, Z):
  %e : St.Step(_, m0, x, M, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, f, nm, n8, n9, n10, tot, Z)
  h

def fewer(+a: Nat, +m: Nat, +h: T.Le(a, 30n)) -> T.Le(Nat.sub(a, m), 30n):
  Su.down(a, m, 30n, A.le_trans(a, 30n, Nat.add(m, 30n), h, A.le_add_l(m, 30n)))

def fewer3(+s: Nat, +c: Nat, +y: Nat, h: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n)))) -> M.Both(T.Le(Nat.sub(s, 6n), 30n), M.Both(T.Le(Nat.sub(c, 4n), 30n), T.Le(Nat.sub(y, 1n), 30n))):
  (a, r) = h
  (b, d) = r
  (fewer(s, 6n, a), (fewer(c, 4n, b), fewer(y, 1n, d)))

def over(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +i8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n})), +i9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n})), +i10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n})), +full: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n))), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +w: Ck.Wound(tm, 1n+g, 0n, p), +rl: Dk.Rest(tm, r, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +hl: T.Le(lag, Nat.add(D, lo)), +psi: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r), +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +s6: T.Le(6n, s), +c4: T.Le(4n, c), +y1: T.Le(1n, y)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  +u = {Nat.mul(1n+g, D) : Nat}
  +x = {Nat.mul(Nat.add(k, Li.count(b)), V) : Nat}
  +v = {Nat.mul(g, D) : Nat}
  +m = {Nat.sub(lag, Nat.mul(1n+g, D)) : Nat}
  +us = {Su.up(lag, u) : T.Le(lag, Nat.add(m, u))}
  +nd = {Nat.mul(90n, D) : Nat}
  finish(True{}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), 89n, Nat.sub(lag, Nat.mul(1n+g, D)), Nat.add(8n, Nat.add(k, Li.count(b))), Nat.add(80n, Nat.add(Nat.mul(k, 10n), St.due(j, f))), 80n, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, e,
    step_as(G.offload(8n, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, done, 0n)), cooks(True{}, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r),
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), False{}, l) : {G.offload(8n, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, done, 0n)) == G.heat(_, Rs.silicon_crucible(), [s, c, k, y], Ck.stepped(tm, p), Ck.full(tm), tn, D.parts(tm, late, na, nb), t, 1n, B.permute(nb, D.sides_b()), D.work(Cu.Kt{xs, xc, xk, xy, xp, xt}, Cu.Kt{s, c, k, y, p, tn}, M, On.Bt{b, low, nap}, S, C, Y, z0, z1, z3, done, rest, 0n)) : G.Moved};
        heated(Nat.sub(k, 0n), tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, l, Ta.sub_none(k))),
      Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, done, 0n, ro, f, Lo.nap(M), Lo.nap(S), Lo.nap(C), Lo.nap(Y), Nat.add(8n, Nat.add(k, Li.count(b))), Nat.add(80n, Nat.add(Nat.mul(k, 10n), St.due(j, f))),
      St.ends(8n, St.Sk{k, tn, b, low, nap, rest, j}, tm, late, na, nb, t, Cu.Kt{s, c, k, y, p, tn}, Cu.Kt{xs, xc, xk, xy, xp, xt}, M, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, done, 0n, ro, f, Lo.nap(M), Lo.nap(S), Lo.nap(C), Lo.nap(Y), okO, jO, up, Nat.add(k, Li.count(b)), Nat.add(Nat.mul(k, 10n), St.due(j, f)), Nat.add(8n, Nat.add(k, Li.count(b))), Nat.add(80n, Nat.add(Nat.mul(k, 10n), St.due(j, f))), {==}, A.le_refl(Nat.add(80n, Nat.add(Nat.mul(k, 10n), St.due(j, f)))), (ko, (dr, ({==}, (A.le_refl(Nat.add(Nat.mul(k, 10n), St.due(j, f))), or)))))),
    Be.works_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(90n, D)), Nat.add(oth, u), lag, Nat.add(xs, Nat.sub(s, 6n)), Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n}), u, i8, beside(s, Nat.sub(s, 6n), xs, qs, u, Nat.mul(90n, D), oth, u, Be.pays(6n, s, qs, u, Nat.mul(90n, D), s6, ps))),
    Be.works_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(90n, D)), Nat.add(oth, u), lag, Nat.add(xc, Nat.sub(c, 4n)), Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n}), u, i9, beside(c, Nat.sub(c, 4n), xc, qc, u, Nat.mul(90n, D), oth, u, Be.pays(4n, c, qc, u, Nat.mul(90n, D), c4, pc))),
    Be.works_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(90n, D)), Nat.add(oth, u), lag, Nat.add(xy, Nat.sub(y, 1n)), Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n}), u, i10, beside(y, Nat.sub(y, 1n), xy, qy, u, Nat.mul(90n, D), oth, u, Be.pays(1n, y, qy, u, Nat.mul(90n, D), y1, py))),
    fewer3(s, c, y, full), or, (Tn.fresh(tm, Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), Ck.wound_over(tm, 1n+g, 0n, p, w, l)), Dk.rest_new(tm, p, Ck.low_of(tm, 1n+g, 0n, p, w), l)), {==},
    (Su.down(lag, u, lo, T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}], [lag, D, Nat.mul(g, D), lo], (hl, Unit{}), {==})), Su.down(lag, u, lag, A.le_add_l(u, lag))), A.le_trans(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n, 5n, (%Dk.rest_none(tm, r, p, Ck.low_of(tm, 1n+g, 0n, p, w), l, rl) : T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+_); psi), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.V{1n}}}}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{8n, T.V{5n}}}], [lag, Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(90n, D), Nat.sub(lag, Nat.mul(1n+g, D)), Nat.mul(1n+g, D), V], (us, (v1, Unit{})), {==}))

# ---- The crucible's turn ----


# There is always room for the next craft.
def roomy(+k: Nat, +d: Nat, +r: Nat, +h: T.Le(23n, k), +r80: T.Le(r, 80n), +psi: T.Le(Nat.add(Nat.mul(k, 10n), d), 4n+r)) -> Empty:
  A.false_true(A.le_trans(230n, 4n+r, 84n, A.le_trans(230n, Nat.add(Nat.mul(k, 10n), d), 4n+r, A.le_trans(230n, Nat.mul(k, 10n), Nat.add(Nat.mul(k, 10n), d), A.mul_le_mul_r(23n, k, 10n, h), A.le_add_r(Nat.mul(k, 10n), d)), psi), r80))

# A crucible that lacks an item: both together hold little enough of it.
def lack(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +E: Nat, +w: Nat, +oth: Nat, +lag: Nat, +a: Nat, +xa: Nat, +u: Nat, +D: Nat, i: Be.In_b(x, rs, N, q, Cq, E, Nat.add(oth, w), lag, Nat.add(xa, a), u), +ee: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +ha: T.Le(a, few), +hx: T.Le(xa, 30n), +hw: T.Le(w, Nat.mul(90n, D)), +ho: T.Le(oth, Nat.mul(90n, D)),
  +h: T.Le(Nat.add(Nat.mul(Nat.add(30n, few), q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(180n, D), Cq))), top)) -> T.Le(lag, top):
  +nd = {Nat.mul(90n, D) : Nat}
  Be.idle_b(x, rs, N, q, Cq, E, Nat.add(oth, w), lag, Nat.add(xa, a), u, i, ee, Nat.add(30n, few), top, Nat.mul(180n, D), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{30n}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{0n}, T.K{30n}}], [xa, a, few], (ha, (hx, Unit{})), {==}),
    A.le_trans(Nat.add(oth, w), Nat.add(nd, nd), Nat.mul(180n, D), A.add_le_add(oth, nd, w, nd, ho, hw), A.le_of_eq(Nat.add(nd, nd), Nat.mul(180n, D), Equal.sym(Nat, Nat.mul(180n, D), Nat.add(nd, nd), A.add_mul(90n, 90n, D)))), h)

def works(rd: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +i8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n})), +i9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n})), +i10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n})), +full: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n))), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +w: Ck.Wound(tm, 1n+g, 0n, p), +rl: Dk.Rest(tm, r, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +hl: T.Le(lag, Nat.add(D, lo)), +psi: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r), +e: {(Tn.power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +s6: T.Le(6n, s), +c4: T.Le(4n, c), +y1: T.Le(1n, y), +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == rd : Bool}) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  match rd:
    case True{}:
      steps.to(g, tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, e, l, Ck.wound_on(tm, g, 0n, p, w, l))
    case False{}:
      over(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, e, l, s6, c4, y1)

def third(+a: Nat, +b: Nat, +c: Nat, h: M.Both(T.Le(a, 30n), M.Both(T.Le(b, 30n), T.Le(c, 30n)))) -> T.Le(c, 30n):
  (x, r) = h
  (y, z) = r
  z

def second(+a: Nat, +b: Nat, +c: Nat, h: M.Both(T.Le(a, 30n), M.Both(T.Le(b, 30n), T.Le(c, 30n)))) -> T.Le(b, 30n):
  (x, r) = h
  (y, z) = r
  y

def first(+a: Nat, +b: Nat, +c: Nat, h: M.Both(T.Le(a, 30n), M.Both(T.Le(b, 30n), T.Le(c, 30n)))) -> T.Le(a, 30n):
  (x, r) = h
  x

def choose(q1: Bool, q2: Bool, q3: Bool, q4: Bool, q5: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +i8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n})), +i9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n})), +i10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n})), +full: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n))), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +w: Ck.Wound(tm, 1n+g, 0n, p), +rl: Dk.Rest(tm, r, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +hl: T.Le(lag, Nat.add(D, lo)), +psi: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r), +fx: M.Both(T.Le(xs, 30n), M.Both(T.Le(xc, 30n), T.Le(xy, 30n))), +o90: T.Le(oth, Nat.mul(90n, D)), +e1: {Tn.power(late, t) == q1 : Bool}, +e2: {Nat.is_lt(k, 23n) == q2 : Bool}, +e3: {Nat.is_le(6n, s) == q3 : Bool}, +e4: {Nat.is_le(4n, c) == q4 : Bool}, +e5: {Nat.is_le(1n, y) == q5 : Bool}, +cold: Tn.Cold(q1, lag, top)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  match q1 q2 q3 q4 q5:
    case False{} +q2 +q3 +q4 +q5:
      idles(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, Tn.conj(Tn.power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), False{}, q2, q3, q4, q5, e1, e2, e3, e4, e5), cold)
    case True{} False{} +q3 +q4 +q5:
      Empty.absurd(Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r), roomy(k, St.due(j, f), r, Lo.not_lt(k, 23n, e2), Dk.rest_most(tm, r, p, rl), psi))
    case True{} True{} False{} +q4 +q5:
      idles(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, Tn.conj(Tn.power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, False{}, q4, q5, e1, e2, e3, e4, e5), lack(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), oth, lag, s, xs, Tu.tally(rest, Tu.Of{8n}), D, i8, ees, 5n, top, Tn.few(5n, s, e3), first(xs, xc, xy, fx), A.mul_le_mul_r(1n+g, 90n, D, g90), o90, ds))
    case True{} True{} True{} False{} +q5:
      idles(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, Tn.conj(Tn.power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, True{}, False{}, q5, e1, e2, e3, e4, e5), lack(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), oth, lag, c, xc, Tu.tally(rest, Tu.Of{9n}), D, i9, eec, 3n, top, Tn.few(3n, c, e4), second(xs, xc, xy, fx), A.mul_le_mul_r(1n+g, 90n, D, g90), o90, dc))
    case True{} True{} True{} True{} False{}:
      idles(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, Tn.conj(Tn.power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, True{}, True{}, False{}, e1, e2, e3, e4, e5), lack(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), oth, lag, y, xy, Tu.tally(rest, Tu.Of{10n}), D, i10, eey, 0n, top, Tn.few(0n, y, e5), third(xs, xc, xy, fx), A.mul_le_mul_r(1n+g, 90n, D, g90), o90, dy))
    case True{} True{} True{} True{} True{}:
      works(U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, Tn.conj(Tn.power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, True{}, True{}, True{}, e1, e2, e3, e4, e5), e3, e4, e5, {==})

def turn(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +lo: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(35n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(180n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(180n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(30n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(180n, D), Cy))), top), +tl: T.Le(top, lo), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +xs: Nat, +xc: Nat, +xk: Nat, +xy: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +oth: Nat, +r: Nat, +i8: Be.In_b(S, rs, N, qs, Cs, Es, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xs, s), Tu.tally(rest, Tu.Of{8n})), +i9: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xc, c), Tu.tally(rest, Tu.Of{9n})), +i10: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.add(oth, Nat.mul(1n+g, D)), lag, Nat.add(xy, y), Tu.tally(rest, Tu.Of{10n})), +full: M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n))), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +w: Ck.Wound(tm, 1n+g, 0n, p), +rl: Dk.Rest(tm, r, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(M), nap, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +hl: T.Le(lag, Nat.add(D, lo)), +psi: T.Le(Nat.add(Nat.mul(k, 10n), St.due(j, f)), 4n+r), +fx: M.Both(T.Le(xs, 30n), M.Both(T.Le(xc, 30n), T.Le(xy, 30n))), +o90: T.Le(oth, Nat.mul(90n, D)), +cold: Tn.Cold(Tn.power(late, t), lag, top)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r):
  choose(Tn.power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), tm, late, na, nb, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, lo, f, okO, iO, jO, up, v1, ees, eec, eey, ps, pc, py, ds, dc, dy, tl, hf, s, c, k, y, p, tn, xs, xc, xk, xy, xp, xt, M, S, C, Y, b, low, nap, z0, z1, z3, done, rest, lag, g, j, oth, r, i8, i9, i10, full, ko, dr, w, rl, g90, or, hl, psi, fx, o90, {==}, {==}, {==}, {==}, {==}, cold)
