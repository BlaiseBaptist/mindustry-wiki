import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruLoop.bend as Lc
import ./MultiCruOne.bend as Cu
import ./MultiCruOrder.bend as Or
import ./MultiCruSteps.bend as Sc
import ./MultiCruStock.bend as St
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiSteps.bend as Se
import ./PressClock.bend as Ck
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraPairExit.bend as Ex
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The crucible's turn, the first of a tick: it stands still, works or ends a craft,
# and then hands out from its store if this is such a tick.
# Written by explore/multi/fill.py from explore/multi/src.
#
# D: a step of work. V: a silicon, an eighth of a craft. qs, qc, qy: a sand, a coal,
# a pyratite. The craft ends within 1 + g ticks of work. f: ticks to the next tick
# with offers from the store. lag: the work asked and not done, with this tick's.
# top: the most of it when the crucible has had its turn. Kp: the most of it with
# what waits in the store.


# The state after the crucible's turn.
type Pr is Data:
  Pr{s: Nat, c: Nat, k: Nat, y: Nat, p: U32, tn: Nat, O: On.Bt, rest: +List<Nat>, lag: Nat, g: Nat, j: Nat}

def Fine(x: Pr, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat) -> Data:
  match x:
    case Pr{+s2, +c2, +k2, +y2, +p2, +tn2, +O2, +rest2, +lag2, +g2, +j2}:
      M.Both({Sc.visit(tm, late, codes, t, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == Cu.work(Cu.Kt{s2, c2, k2, y2, p2, tn2}, S, C, Y, O2, z0, z1, z3, [0n], rest2, 0n) : G.Work},
        M.Both(Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g2, D), lag2, s2, Tu.tally(rest2, Tu.Of{4n})),
          M.Both(Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g2, D), lag2, c2, Tu.tally(rest2, Tu.Of{5n})),
            M.Both(Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g2, D), lag2, y2, Tu.tally(rest2, Tu.Of{6n})),
              M.Both(M.Both(Lc.Way(O2, ro, A.pred(St.due(j2, f)), Tu.tally(rest2, Tu.Of{7n})), M.Both(T.Le(1n, St.due(j2, f)), T.Le(j2, 7n))),
                M.Both(M.Both(Ck.Wound(tm, 1n+g2, 0n, p2), T.Le(1n+g2, 90n)),
                  M.Both(Or.Ord(Nil{}, rest2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O2)),
                    M.Both(T.Le(lag2, top),
                      M.Both(T.Le(Nat.add(lag2, Nat.add(Nat.add(Nat.mul(k2, V), Nat.mul(St.due(j2, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g2, D))),
                        T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(Nat.add(k2, Lo.held(O2)), V)))))))))))))

def Turn(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat) -> Data:
  Sigma<&2, &2, Pr, x => Fine(x, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j)>

# ---- The model ----

def power(+late: Bool, +t: B.Tick) -> Bool:
  Bool.not(late) || B.warm_of(t)

def cooks(+r: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat) -> G.Moved:
  G.cook(r, Rs.silicon_crucible(), [s, c, k, y], p, tn, Ck.gain(tm), Ck.full(tm), Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n))

def ready_as(pw: Bool, rm: Bool, a: Bool, b: Bool, z: Bool, d: Bool, +h: {z == True{} : Bool}) -> {((True{} && (pw && rm)) && (a && (b && (z && (d && True{}))))) == (pw && (rm && (a && (b && d)))) : Bool}:
  match pw rm a b z d:
    case False{} rm a b z d:
      {==}
    case True{} False{} a b z d:
      {==}
    case True{} True{} False{} b z d:
      {==}
    case True{} True{} True{} False{} z d:
      {==}
    case True{} True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{} False{} +d:
      Empty.absurd({(False{} && (d && True{})) == d : Bool}, A.false_true(h))

def turn_is(+r: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == r : Bool}) -> {Sc.visit(tm, late, codes, t, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == G.settle(0n, G.dump(B.fire_of(t), Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), cooks(r, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j))) : G.Work}:
  %Equal.trans(Bool, ((True{} && (power(late, t) && Nat.is_lt(k, 23n))) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && (Nat.is_le(0n, k) && (Nat.is_le(1n, y) && True{}))))), (power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))), r,
      ready_as(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(0n, k), Nat.is_le(1n, y), A.zero_le(k)), e) :
    {Sc.visit(tm, late, codes, t, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == G.settle(0n, G.dump(B.fire_of(t), Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), cooks(_, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j))) : G.Work}
  {==}

# ---- The belt outside when the crucible has had its turn ----

def Calm(f: Nat, k: Nat, +j: Nat) -> Data:
  match f:
    case 0n:
      St.Calm(k, j)
    case 1n+i:
      Unit

def Norm(+ro: +List<Ta.Page>, +N: Nat, +b: Li.Pos, +low: U32, +f: Nat, +l: Nat, +x: Nat, +d: Nat, +lim: Nat) -> Data:
  Sigma<&2, &2, Nat, j2 => M.Both(T.Le(j2, 7n), M.Both(T.Le(1n, St.due(j2, f)), M.Both(Ta.K(ro, b, low, St.due(j2, f)), T.Le(Nat.add(l, Nat.add(Nat.add(x, Nat.mul(St.due(j2, f), N)), d)), lim))))>

def due_7(+f: Nat) -> T.Le(35n, St.due(7n, f)):
  A.le_add_r(35n, f)

def norm(c7: Bool, k: Nat, j: Nat, f: Nat, +ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +N: Nat, +V: Nat, +b: Li.Pos, +low: U32, +l: Nat, +d: Nat, +lim: Nat, +top: Nat,
  ko: Ta.K(ro, b, low, St.due(j, f)), +e7: {Nat.is_le(j, 7n) == c7 : Bool}, +q: Calm(f, k, j), +hl: T.Le(l, top), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), d)), lim), +h: T.Le(Nat.add(l, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), d)), lim)) -> Norm(ro, N, b, low, f, l, Nat.mul(k, V), d, lim):
  match c7 k j f:
    case False{} +k +j +f:
      +x = {Nat.mul(k, V) : Nat}
      +u = {Nat.mul(St.due(7n, f), N) : Nat}
      +v = {Nat.mul(St.due(j, f), N) : Nat}
      +m = {A.mul_le_mul_r(St.due(7n, f), St.due(j, f), N, A.add_le_add_r(35n, Nat.mul(j, 5n), f, A.mul_le_mul_r(7n, j, 5n, Su.not_le(j, 7n, e7)))) : T.Le(Nat.mul(St.due(7n, f), N), Nat.mul(St.due(j, f), N))}
      (7n, ({==}, ({==}, (Ta.k_more(ro, b, low, 35n, St.due(7n, f), Ta.k_most(ro, On.slow(), 35n, True{}, okO, b, low, St.due(j, f), ko), due_7(f)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.V{4n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}}, T.V{4n}}, T.Claim{T.V{2n}, T.V{5n}}], [l, Nat.mul(k, V), Nat.mul(St.due(7n, f), N), d, lim, Nat.mul(St.due(j, f), N)], (h, (m, Unit{})), {==})))))
    case True{} +k +j 1n++i:
      (j, (e7, (A.le_trans(1n, 1n+i, St.due(j, 1n+i), A.zero_le(i), A.le_add_l(Nat.mul(j, 5n), 1n+i)), (ko, h))))
    case True{} +k 1n++j 0n:
      (1n+j, (e7, ({==}, (ko, h))))
    case True{} 0n 0n 0n:
      (7n, ({==}, ({==}, (Ta.k_most(ro, On.slow(), 35n, True{}, okO, b, low, 0n, ko), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{0n}, T.Times{35n, T.V{1n}}}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.V{0n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.Times{39n, T.V{1n}}, T.V{2n}}}, T.V{3n}}], [l, N, d, lim, top], (hl, (hr, Unit{})), {==})))))
    case True{} 1n++k 0n 0n:
      Empty.absurd(Norm(ro, N, b, low, 0n, l, Nat.mul(1n+k, V), d, lim), M.clash(q))

def one_more(d: Nat, +h: T.Le(1n, d)) -> {d == Nat.add(A.pred(d), 1n) : Nat}:
  match d:
    case 0n:
      Empty.absurd({0n == 1n : Nat}, M.clash(h))
    case 1n++k:
      Equal.sym(Nat, Nat.add(k, 1n), 1n+k, Equal.trans(Nat, Nat.add(k, 1n), 1n+Nat.add(k, 0n), 1n+k, A.add_succ(k, 0n), Equal.cong(Nat, Nat, x => 1n+x, Nat.add(k, 0n), k, A.add_zero(k))))

def asleep(b: Li.Pos, +ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +low: U32, +n: Nat, +R: Nat, +u: Nat, +h: {Nat.is_eq(n, 60n) == True{} : Bool}, d: In.Dry(b, low, n)) -> Lc.Way(On.Bt{b, low, n}, ro, R, u):
  match b:
    case Li.P0{}:
      (+d1, d2) = d
      %Equal.sym(U32, low, M.one(), d1) : Lc.Way(On.Bt{Li.P0{}, _, n}, ro, R, u)
      Lc.way_none(ro, iO, jO, R, u, n, d2)
    case Li.P1{h0}:
      Empty.absurd(Lc.Way(On.Bt{Li.P1{h0}, low, n}, ro, R, u), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; h)))
    case Li.P2{h0, h1}:
      Empty.absurd(Lc.Way(On.Bt{Li.P2{h0, h1}, low, n}, ro, R, u), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; h)))
    case Li.P3{h0, h1, h2}:
      Empty.absurd(Lc.Way(On.Bt{Li.P3{h0, h1, h2}, low, n}, ro, R, u), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; h)))

def goes(z: Bool, +ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +b: Li.Pos, +low: U32, +n: Nat, +d: Nat, +h1: T.Le(1n, d), +e: {Nat.is_eq(n, 60n) == z : Bool}, k: Ta.K(ro, b, low, d), dr: In.Dry(b, low, n)) -> Lc.Way(On.Bt{b, low, n}, ro, A.pred(d), M.ones(Bool.not(z))):
  match z:
    case True{}:
      asleep(b, ro, iO, jO, low, n, A.pred(d), 0n, e, dr)
    case False{}:
      ((%one_more(d, h1) : Ta.K(ro, b, low, _); k), dr)

def way_as(+x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, +v: Nat, +e: {u == v : Nat}, i: Lc.Way(x, ro, R, u)) -> Lc.Way(x, ro, R, v):
  %e : Lc.Way(x, ro, R, _)
  i

# ---- How often a belt comes ----

def of_4(+rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(Nil{}, rest, n4, n5, n6, n7)) -> {Tu.tally(rest, Tu.Of{4n}) == Po.awake(n4) : Nat}:
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  c0

def of_5(+rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(Nil{}, rest, n4, n5, n6, n7)) -> {Tu.tally(rest, Tu.Of{5n}) == Po.awake(n5) : Nat}:
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  c1

def of_6(+rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(Nil{}, rest, n4, n5, n6, n7)) -> {Tu.tally(rest, Tu.Of{6n}) == Po.awake(n6) : Nat}:
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  c2

def of_7(+rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(Nil{}, rest, n4, n5, n6, n7)) -> {Tu.tally(rest, Tu.Of{7n}) == Po.awake(n7) : Nat}:
  (c0, r0) = or
  (c1, r1) = r0
  (c2, r2) = r1
  (c3, r3) = r2
  c3

# ---- What the turn leaves ----


def in_new(x: On.Bt, +i: Nat, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +rest: +List<Nat>, +rest2: +List<Nat>, +v: Nat, +e: {Tu.tally(rest, Tu.Of{i}) == v : Nat}, +e2: {Tu.tally(rest2, Tu.Of{i}) == v : Nat}, h: Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest, Tu.Of{i}))) -> Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest2, Tu.Of{i})):
  Be.in_as(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest, Tu.Of{i}), Tu.tally(rest2, Tu.Of{i}), Equal.trans(Nat, Tu.tally(rest, Tu.Of{i}), v, Tu.tally(rest2, Tu.Of{i}), e, Equal.sym(Nat, Tu.tally(rest2, Tu.Of{i}), v, e2)), h)

def small(+Kp: Nat, +D: Nat, +g: Nat, +x: Nat, +h: T.Le(x, Nat.add(Kp, D))) -> T.Le(x, Nat.add(Kp, Nat.mul(1n+g, D))):
  +y = {Nat.mul(g, D) : Nat}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [x, Kp, D, Nat.mul(g, D)], (h, Unit{}), {==})

# The sum under the bound Z.
def under(+l: Nat, +x: Nat, +Z: Nat, +d: Nat, +lim: Nat, +h: T.Le(x, Z), +g: T.Le(Nat.add(l, Nat.add(Z, d)), lim)) -> T.Le(Nat.add(l, Nat.add(x, d)), lim):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}, T.V{3n}}], [l, x, d, lim, Z], (h, (g, Unit{})), {==})

def last(+k2: Nat, +tn2: Nat, +b2: Li.Pos, +low2: U32, +nap2: Nat, +rest2: +List<Nat>, +j3: Nat, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +vis: {Sc.visit(tm, late, codes, t, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == G.settle(0n, St.moved(St.Sk{k2, tn2, b2, low2, nap2, rest2, j3}, Cu.Kt{s, c, k, y, p, tn}, s2, c2, y2, p2, S, C, Y, z0, z1, z3, Nil{}, 0n)) : G.Work}, +n4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g2, D), lag2, s2, Tu.tally(rest, Tu.Of{4n})), +n5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g2, D), lag2, c2, Tu.tally(rest, Tu.Of{5n})), +n6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g2, D), lag2, y2, Tu.tally(rest, Tu.Of{6n})), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +w2: Ck.Wound(tm, 1n+g2, 0n, p2), +g90: T.Le(1n+g2, 90n), +hl2: T.Le(lag2, top), +psi2: T.Le(Nat.add(lag2, Nat.add(Z2, Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g2, D))), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V)))),
  +dr2: In.Dry(b2, low2, nap2), +ct: {Nat.add(k2, Li.count(b2)) == tot2 : Nat}, +or2: Or.Ord(Nil{}, rest2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap2), nm: Norm(ro, N, b2, low2, f, lag2, Nat.mul(k2, V), Nat.mul(90n, D), Nat.add(Kp, Nat.mul(1n+g2, D)))) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  (+j2, r) = nm
  (+jj, r2) = r
  (+d1, r3) = r2
  (kk, psi3) = r3
  (Pr{s2, c2, k2, y2, p2, tn2, On.Bt{b2, low2, nap2}, rest2, lag2, g2, j2}, (vis,
    (in_new(S, 4n, rs, N, qs, Cs, Es, Nat.mul(1n+g2, D), lag2, s2, rest, rest2, Po.awake(Lo.nap(S)), of_4(rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap, or), of_4(rest2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap2, or2), n4),
      (in_new(C, 5n, rs, N, qc, Cc, Ec, Nat.mul(1n+g2, D), lag2, c2, rest, rest2, Po.awake(Lo.nap(C)), of_5(rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap, or), of_5(rest2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap2, or2), n5),
        (in_new(Y, 6n, rs, N, qy, Cy, Ey, Nat.mul(1n+g2, D), lag2, y2, rest, rest2, Po.awake(Lo.nap(Y)), of_6(rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap, or), of_6(rest2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap2, or2), n6),
          ((way_as(On.Bt{b2, low2, nap2}, ro, A.pred(St.due(j2, f)), Po.awake(nap2), Tu.tally(rest2, Tu.Of{7n}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{7n}), Po.awake(nap2), of_7(rest2, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap2, or2)), goes(Nat.is_eq(nap2, 60n), ro, iO, jO, b2, low2, nap2, St.due(j2, f), d1, {==}, kk, dr2)), (d1, jj)),
            ((w2, g90), (or2, (hl2, (psi3, (%Equal.sym(Nat, Nat.add(k2, Li.count(b2)), tot2, ct) : T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(_, V)))); book)))))))))))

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

def after(x: St.Sk, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +vis: {Sc.visit(tm, late, codes, t, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == G.settle(0n, St.moved(x, Cu.Kt{s, c, k, y, p, tn}, s2, c2, y2, p2, S, C, Y, z0, z1, z3, Nil{}, 0n)) : G.Work}, +n4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g2, D), lag2, s2, Tu.tally(rest, Tu.Of{4n})), +n5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g2, D), lag2, c2, Tu.tally(rest, Tu.Of{5n})), +n6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g2, D), lag2, y2, Tu.tally(rest, Tu.Of{6n})), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +w2: Ck.Wound(tm, 1n+g2, 0n, p2), +g90: T.Le(1n+g2, 90n), +hl2: T.Le(lag2, top), +psi2: T.Le(Nat.add(lag2, Nat.add(Z2, Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g2, D))), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V)))), h: St.Hold(x, ro, N, V, f, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Nil{}, tot2, Z2), q: St.calm_when(B.fire_of(t), x)) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  match x:
    case St.Sk{+k2, +tn2, +b2, +low2, +nap2, +rest2, +j3}:
      (kw, r) = h
      (dr2, r2) = r
      (ct, r3) = r2
      (+zz, or2) = r3
      last(k2, tn2, b2, low2, nap2, rest2, j3, s2, c2, y2, p2, g2, lag2, tot2, Z2, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, vis, n4, n5, n6, or, w2, g90, hl2, psi2, book, dr2, ct, or2,
        norm(Nat.is_le(j3, 7n), k2, j3, f, ro, okO, N, V, b2, low2, lag2, Nat.mul(90n, D), Nat.add(Kp, Nat.mul(1n+g2, D)), top, kw, {==}, calm_as(B.fire_of(t), f, k2, tn2, b2, low2, nap2, rest2, j3, hf, q), hl2,
          small(Kp, D, g2, Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), hr), under(lag2, Nat.add(Nat.mul(k2, V), Nat.mul(St.due(j3, f), N)), Z2, Nat.mul(90n, D), Nat.add(Kp, Nat.mul(1n+g2, D)), zz, psi2)))

# From what the craft leaves to what the turn leaves.
def handed(+r: Bool, +x: St.Sk, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == r : Bool}, +e1: {cooks(r, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j) == St.moved(x, Cu.Kt{s, c, k, y, p, tn}, s2, c2, y2, p2, S, C, Y, z0, z1, z3, Nil{}, 0n) : G.Moved}, +n4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g2, D), lag2, s2, Tu.tally(rest, Tu.Of{4n})), +n5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g2, D), lag2, c2, Tu.tally(rest, Tu.Of{5n})), +n6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g2, D), lag2, y2, Tu.tally(rest, Tu.Of{6n})), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +w2: Ck.Wound(tm, 1n+g2, 0n, p2), +g90: T.Le(1n+g2, 90n), +hl2: T.Le(lag2, top), +psi2: T.Le(Nat.add(lag2, Nat.add(Z2, Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g2, D))), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V)))), dm: St.Dumped(B.fire_of(t), G.dump(B.fire_of(t), Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), St.moved(x, Cu.Kt{s, c, k, y, p, tn}, s2, c2, y2, p2, S, C, Y, z0, z1, z3, Nil{}, 0n)), Cu.Kt{s, c, k, y, p, tn}, s2, c2, y2, p2, S, C, Y, z0, z1, z3, Nil{}, 0n, ro, N, V, f, Lo.nap(S), Lo.nap(C), Lo.nap(Y), tot2, Z2)) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  (+x2, r1) = dm
  (+e2, r2) = r1
  (h, q) = r2
  after(x2, s2, c2, y2, p2, g2, lag2, tot2, Z2, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j,
    (%e2 : {Sc.visit(tm, late, codes, t, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == G.settle(0n, _) : G.Work}; %e1 : {Sc.visit(tm, late, codes, t, 0n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == G.settle(0n, G.dump(B.fire_of(t), Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), _)) : G.Work}; turn_is(r, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, e)), n4, n5, n6, or, w2, g90, hl2, psi2, book, h, q)

def finish(+r: Bool, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +g2: Nat, +lag2: Nat, +tot2: Nat, +Z2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == r : Bool}, sk: St.Step(cooks(r, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j), Cu.Kt{s, c, k, y, p, tn}, s2, c2, y2, p2, S, C, Y, z0, z1, z3, Nil{}, 0n, ro, N, V, f, Lo.nap(S), Lo.nap(C), Lo.nap(Y), tot2, Z2), +n4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g2, D), lag2, s2, Tu.tally(rest, Tu.Of{4n})), +n5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g2, D), lag2, c2, Tu.tally(rest, Tu.Of{5n})), +n6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g2, D), lag2, y2, Tu.tally(rest, Tu.Of{6n})), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +w2: Ck.Wound(tm, 1n+g2, 0n, p2), +g90: T.Le(1n+g2, 90n), +hl2: T.Le(lag2, top), +psi2: T.Le(Nat.add(lag2, Nat.add(Z2, Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g2, D))), +book: T.Le(Nat.add(lag, Nat.add(Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+g, D), Nat.mul(tot2, V))))) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  (+x, r1) = sk
  (+e1, h) = r1
  handed(r, x, s2, c2, y2, p2, g2, lag2, tot2, Z2, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, e, e1, n4, n5, n6, or, w2, g90, hl2, psi2, book, St.store(B.fire_of(t), x, late, Ck.gain(tm), Ck.full(tm), codes, t, Cu.Kt{s, c, k, y, p, tn}, s2, c2, y2, p2, S, C, Y, z0, z1, z3, Nil{}, 0n, ro, N, V, f, Lo.nap(S), Lo.nap(C), Lo.nap(Y), okO, jO, up, hV, tot2, Z2, when(B.fire_of(t), f, hf), h))

# ---- It stands still ----


def idles(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +i4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), lag, s, Tu.tally(rest, Tu.Of{4n})), +i5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), lag, c, Tu.tally(rest, Tu.Of{5n})), +i6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), lag, y, Tu.tally(rest, Tu.Of{6n})), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +j7: T.Le(j, 7n), +w: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +hl: T.Le(lag, Nat.add(top, N)), +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D))), +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == False{} : Bool}, +ht: T.Le(lag, top)) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  +x = {Nat.mul(Nat.add(k, Li.count(b)), V) : Nat}
  +v = {Nat.mul(1n+g, D) : Nat}
  finish(False{}, s, c, y, p, g, lag, Nat.add(k, Li.count(b)), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, e, (St.Sk{k, tn, b, low, nap, rest, j}, ({==}, (ko, (dr, ({==}, (A.le_refl(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N))), or)))))), i4, i5, i6, or, w, g90, ht, psi,
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}}, [], [lag, Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(1n+g, D)], Unit{}, {==}))

# ---- It works ----

# With at most 30 silicon in store and the belt open soon the sum is small whatever was asked.
def low_sum(+k: Nat, +d: Nat, +V: Nat, +N: Nat, +w: Nat, +lim: Nat, +hk: T.Le(k, 22n), +hd: T.Le(d, 39n), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), w)), lim)) -> T.Le(Nat.add(Nat.add(Nat.mul(8n, V), Nat.add(Nat.mul(k, V), Nat.mul(d, N))), w), lim):
  +x = {Nat.mul(k, V) : Nat}
  +v = {Nat.mul(d, N) : Nat}
  +m1 = {A.mul_le_mul_r(k, 22n, V, hk) : T.Le(Nat.mul(k, V), Nat.mul(22n, V))}
  +m2 = {A.mul_le_mul_r(d, 39n, N, hd) : T.Le(Nat.mul(d, N), Nat.mul(39n, N))}
  T.lin(T.Claim{T.Plus{T.Plus{T.Times{8n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, T.V{4n}}, [T.Claim{T.V{1n}, T.Times{22n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{39n, T.V{5n}}}, T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Plus{T.Times{39n, T.V{5n}}, T.V{3n}}}, T.V{4n}}], [V, Nat.mul(k, V), Nat.mul(d, N), w, lim, N], (m1, (m2, (hs, Unit{}))), {==})

def due_39(+j: Nat, +f: Nat, +hj: T.Le(j, 7n), +hf: T.Le(f, 4n)) -> T.Le(St.due(j, f), 39n):
  A.add_le_add(Nat.mul(j, 5n), 35n, f, 4n, A.mul_le_mul_r(j, 7n, 5n, hj), hf)

def less8(+V: Nat, +z: Nat, +w: Nat, +lim: Nat, +h: T.Le(Nat.add(Nat.add(Nat.mul(8n, V), z), w), lim)) -> T.Le(Nat.add(z, w), lim):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.Times{8n, T.V{3n}}, T.V{0n}}, T.V{1n}}, T.V{2n}}], [z, w, lim, V], (h, Unit{}), {==})

def steps(+i: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +j: Nat,
  +i4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(2n+i, D), lag, s, Tu.tally(rest, Tu.Of{4n})), +i5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(2n+i, D), lag, c, Tu.tally(rest, Tu.Of{5n})), +i6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(2n+i, D), lag, y, Tu.tally(rest, Tu.Of{6n})),
  +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +j7: T.Le(j, 7n), +w2: Ck.Wound(tm, 1n+i, 0n, Ck.cut(Ck.stepped(tm, p))), +g90: T.Le(2n+i, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +hl: T.Le(lag, Nat.add(top, N)),
  +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(2n+i, D))), +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}, +k22: T.Le(k, 22n)) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, 1n+i, j):
  +x = {Nat.mul(Nat.add(k, Li.count(b)), V) : Nat}
  +v = {Nat.mul(i, D) : Nat}
  +m = {Nat.sub(lag, D) : Nat}
  +us = {Su.up(lag, D) : T.Le(lag, Nat.add(m, D))}
  +Z = {Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)) : Nat}
  +nd = {Nat.mul(90n, D) : Nat}
  +a4 = {Nat.mul(s, qs) : Nat}
  +a5 = {Nat.mul(c, qc) : Nat}
  +a6 = {Nat.mul(y, qy) : Nat}
  finish(True{}, s, c, y, Ck.cut(Ck.stepped(tm, p)), i, Nat.sub(lag, D), Nat.add(k, Li.count(b)), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, 1n+i, j, e,
    (St.Sk{k, tn, b, low, nap, rest, j}, ((%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), True{}, l) : {G.heat(_, Rs.silicon_crucible(), [s, c, k, y], Ck.stepped(tm, p), Ck.full(tm), tn, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) == G.Moved{G.Craft{Rs.silicon_crucible(), [s, c, k, y], Ck.cut(Ck.stepped(tm, p)), tn}, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)} : G.Moved}; {==}),
      (ko, (dr, ({==}, (A.le_refl(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N))), or)))))),
    Be.works_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+i, D), Nat.mul(2n+i, D), lag, s, s, Tu.tally(rest, Tu.Of{4n}), D, i4, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Nat.mul(s, qs), D, Nat.mul(i, D)], Unit{}, {==})),
    Be.works_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+i, D), Nat.mul(2n+i, D), lag, c, c, Tu.tally(rest, Tu.Of{5n}), D, i5, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Nat.mul(c, qc), D, Nat.mul(i, D)], Unit{}, {==})),
    Be.works_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+i, D), Nat.mul(2n+i, D), lag, y, y, Tu.tally(rest, Tu.Of{6n}), D, i6, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Nat.mul(y, qy), D, Nat.mul(i, D)], Unit{}, {==})),
    or, w2, A.le_trans(1n+i, 2n+i, 90n, A.le_succ(1n+i), g90),
    Su.down(lag, D, top, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [lag, D, top, N], (hl, (hN, Unit{})), {==})),
    Su.down2(lag, D, Nat.add(Z, nd), Nat.add(Kp, Nat.mul(1n+i, D)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.Plus{T.V{3n}, T.V{5n}}}}}], [lag, Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D), D, Kp, Nat.mul(i, D)], (psi, Unit{}), {==}),
      small(Kp, D, i, Nat.add(Z, nd), less8(V, Z, nd, Nat.add(Kp, D), low_sum(k, St.due(j, f), V, N, nd, Nat.add(Kp, D), k22, due_39(j, f, j7, f4), hs)))),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}], [lag, Nat.mul(Nat.add(k, Li.count(b)), V), D, Nat.mul(i, D), Nat.sub(lag, D)], (us, Unit{}), {==}))

def steps.to(g: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +j: Nat, +i4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), lag, s, Tu.tally(rest, Tu.Of{4n})), +i5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), lag, c, Tu.tally(rest, Tu.Of{5n})), +i6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), lag, y, Tu.tally(rest, Tu.Of{6n})), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +j7: T.Le(j, 7n), +w: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +hl: T.Le(lag, Nat.add(top, N)), +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D))), +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}, +k22: T.Le(k, 22n), wo: M.Both(T.Le(1n, g), Ck.Wound(tm, g, 0n, Ck.cut(Ck.stepped(tm, p))))) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  match g:
    case 0n:
      (w1, w2) = wo
      Empty.absurd(Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, 0n, j), A.false_true(w1))
    case 1n++i:
      (w1, w2) = wo
      steps(i, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, j, i4, i5, i6, ko, dr, j7, w2, g90, or, hl, psi, e, l, k22)

# ---- A craft ends ----


def fresh(+tm: M.Timing, +p: U32, h: Ck.Wound(tm, 90n, 40n, p)) -> Ck.Wound(tm, 90n, 0n, p):
  (a, b) = h
  (a, Unit{})

def heated(+k1: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +e: {k1 == k : Nat}) ->
    {G.offload(8n, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, Nil{}, 0n)) ==
     G.offload(8n, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), G.Moved{G.Craft{Rs.silicon_crucible(), [Nat.sub(s, 6n), Nat.sub(c, 4n), k1, Nat.sub(y, 1n)], Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), tn}, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)}) : G.Moved}:
  %Equal.sym(Nat, k1, k, e) : {G.offload(8n, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, Nil{}, 0n)) == G.offload(8n, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), G.Moved{G.Craft{Rs.silicon_crucible(), [Nat.sub(s, 6n), Nat.sub(c, 4n), _, Nat.sub(y, 1n)], Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), tn}, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)}) : G.Moved}
  {==}

def step_as(+y0: G.Moved, +y1: G.Moved, +e: {y0 == y1 : G.Moved}, +m0: Cu.Kt, +s: Nat, +c: Nat, +y: Nat, +p: U32, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +ro: +List<Ta.Page>, +N: Nat, +V: Nat, +f: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +tot: Nat, +Z: Nat, h: St.Step(y0, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, tot, Z)) -> St.Step(y1, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, tot, Z):
  %e : St.Step(_, m0, s, c, y, p, S, C, Y, z0, z1, z3, done, sold, ro, N, V, f, n4, n5, n6, tot, Z)
  h

def over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +i4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), lag, s, Tu.tally(rest, Tu.Of{4n})), +i5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), lag, c, Tu.tally(rest, Tu.Of{5n})), +i6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), lag, y, Tu.tally(rest, Tu.Of{6n})), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +j7: T.Le(j, 7n), +w: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +hl: T.Le(lag, Nat.add(top, N)), +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D))), +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +k22: T.Le(k, 22n), +s6: T.Le(6n, s), +c4: T.Le(4n, c), +y1: T.Le(1n, y)) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  +u = {Nat.mul(1n+g, D) : Nat}
  +x = {Nat.mul(Nat.add(k, Li.count(b)), V) : Nat}
  +v = {Nat.mul(g, D) : Nat}
  +m = {Nat.sub(lag, Nat.mul(1n+g, D)) : Nat}
  +us = {Su.up(lag, u) : T.Le(lag, Nat.add(m, u))}
  +Z = {Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)) : Nat}
  +nd = {Nat.mul(90n, D) : Nat}
  +V8 = {Nat.mul(8n, V) : Nat}
  finish(True{}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), 89n, Nat.sub(lag, Nat.mul(1n+g, D)), Nat.add(8n, Nat.add(k, Li.count(b))), Nat.add(Nat.mul(8n, V), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N))), tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, e,
    step_as(G.offload(8n, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, Nil{}, 0n)), cooks(True{}, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j),
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), False{}, l) : {G.offload(8n, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), St.moved(St.Sk{k, tn, b, low, nap, rest, j}, Cu.Kt{s, c, k, y, p, tn}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, Nil{}, 0n)) == G.heat(_, Rs.silicon_crucible(), [s, c, k, y], Ck.stepped(tm, p), Ck.full(tm), tn, Sc.parts(tm, late, codes), t, 0n, Sc.near(codes), Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, nap}, z0, z1, z3, Nil{}, rest, 0n)) : G.Moved};
        heated(Nat.sub(k, 0n), tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, l, Ta.sub_none(k))),
      Cu.Kt{s, c, k, y, p, tn}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, Nil{}, 0n, ro, N, V, f, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Nat.add(8n, Nat.add(k, Li.count(b))), Nat.add(Nat.mul(8n, V), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N))),
      St.ends(8n, St.Sk{k, tn, b, low, nap, rest, j}, late, Ck.gain(tm), Ck.full(tm), codes, t, Cu.Kt{s, c, k, y, p, tn}, Nat.sub(s, 6n), Nat.sub(c, 4n), Nat.sub(y, 1n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), S, C, Y, z0, z1, z3, Nil{}, 0n, ro, N, V, f, Lo.nap(S), Lo.nap(C), Lo.nap(Y), okO, jO, up, hV, Nat.add(k, Li.count(b)), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.add(8n, Nat.add(k, Li.count(b))), Nat.add(Nat.mul(8n, V), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N))), {==}, A.le_refl(Nat.add(Nat.mul(8n, V), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)))), (ko, (dr, ({==}, (A.le_refl(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N))), or)))))),
    Be.works_b(S, rs, N, qs, Cs, Es, Nat.mul(90n, D), u, lag, Nat.sub(s, 6n), s, Tu.tally(rest, Tu.Of{4n}), u, i4, Be.pays(6n, s, qs, u, Nat.mul(90n, D), s6, ps)),
    Be.works_b(C, rs, N, qc, Cc, Ec, Nat.mul(90n, D), u, lag, Nat.sub(c, 4n), c, Tu.tally(rest, Tu.Of{5n}), u, i5, Be.pays(4n, c, qc, u, Nat.mul(90n, D), c4, pc)),
    Be.works_b(Y, rs, N, qy, Cy, Ey, Nat.mul(90n, D), u, lag, Nat.sub(y, 1n), y, Tu.tally(rest, Tu.Of{6n}), u, i6, Be.pays(1n, y, qy, u, Nat.mul(90n, D), y1, py)),
    or, fresh(tm, Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), Ck.wound_over(tm, 1n+g, 0n, p, w, l)), {==},
    Su.down(lag, u, top, T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{1n}}], [lag, D, Nat.mul(g, D), top, N], (hl, (hN, Unit{})), {==})),
    Su.down2(lag, u, Nat.add(Nat.add(V8, Z), nd), Nat.add(Kp, nd), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{5n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{3n}}], [lag, Nat.mul(8n, V), Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D), Nat.mul(1n+g, D), Kp], (psi, (v2, Unit{})), {==}),
      small(Kp, D, 89n, Nat.add(Nat.add(V8, Z), nd), low_sum(k, St.due(j, f), V, N, nd, Nat.add(Kp, D), k22, due_39(j, f, j7, f4), hs))),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.Plus{T.V{5n}, T.V{1n}}}}}}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{8n, T.V{5n}}}], [lag, Nat.mul(Nat.add(k, Li.count(b)), V), Nat.mul(90n, D), Nat.sub(lag, Nat.mul(1n+g, D)), Nat.mul(1n+g, D), V], (us, (v1, Unit{})), {==}))

# ---- The crucible's turn ----

# There may be no power in the first ticks.
def few(n: Nat, a: Nat, +h: {Nat.is_le(1n+n, a) == False{} : Bool}) -> T.Le(a, n):
  match n a:
    case +n 0n:
      A.zero_le(n)
    case 0n 1n++i:
      Empty.absurd(T.Le(1n+i, 0n), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(0n, i), False{}, Equal.sym(Bool, Nat.is_le(0n, i), True{}, A.zero_le(i)), h)))
    case 1n+n 1n+i:
      few(n, i, h)

def conj(+A1: Bool, +B1: Bool, +C1: Bool, +D1: Bool, +E1: Bool, +a: Bool, +b: Bool, +c: Bool, +d: Bool, +e: Bool, +ha: {A1 == a : Bool}, +hb: {B1 == b : Bool}, +hc: {C1 == c : Bool}, +hd: {D1 == d : Bool}, +he: {E1 == e : Bool}) ->
    {(A1 && (B1 && (C1 && (D1 && E1)))) == (a && (b && (c && (d && e)))) : Bool}:
  %ha : {(A1 && (B1 && (C1 && (D1 && E1)))) == (_ && (b && (c && (d && e)))) : Bool}
  %hb : {(A1 && (B1 && (C1 && (D1 && E1)))) == (A1 && (_ && (c && (d && e)))) : Bool}
  %hc : {(A1 && (B1 && (C1 && (D1 && E1)))) == (A1 && (B1 && (_ && (d && e)))) : Bool}
  %hd : {(A1 && (B1 && (C1 && (D1 && E1)))) == (A1 && (B1 && (C1 && (_ && e)))) : Bool}
  %he : {(A1 && (B1 && (C1 && (D1 && E1)))) == (A1 && (B1 && (C1 && (D1 && _)))) : Bool}
  {==}


# Too much waits in store: then less than top was asked.
def jam(+k: Nat, +V: Nat, +d: Nat, +N: Nat, +D: Nat, +g: Nat, +lag: Nat, +top: Nat, +Kp: Nat, +h23: T.Le(23n, k), +g90: T.Le(1n+g, 90n), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(d, N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D)))) -> T.Le(lag, top):
  +x = {Nat.mul(k, V) : Nat}
  +v = {Nat.mul(d, N) : Nat}
  +u = {Nat.mul(1n+g, D) : Nat}
  +nd = {Nat.mul(90n, D) : Nat}
  +m = {A.mul_le_mul_r(1n+g, 90n, D, g90) : T.Le(Nat.mul(1n+g, D), Nat.mul(90n, D))}
  +m2 = {A.mul_le_mul_r(23n, k, V, h23) : T.Le(Nat.mul(23n, V), Nat.mul(k, V))}
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Times{23n, T.V{3n}}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.Times{23n, T.V{3n}}, T.V{1n}}}], [lag, top, Nat.mul(d, N), V, Kp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{23n, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{5n}}}, T.Plus{T.V{3n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{5n}}, T.Claim{T.Times{23n, T.V{2n}}, T.V{4n}}], [lag, Nat.mul(d, N), V, Kp, Nat.mul(k, V), Nat.mul(90n, D), Nat.mul(1n+g, D)], (psi, (m, (m2, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(lag, Nat.mul(d, N)), Nat.mul(23n, V)), Kp)}, (hk, Unit{})), {==})

def works(r: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +i4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), lag, s, Tu.tally(rest, Tu.Of{4n})), +i5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), lag, c, Tu.tally(rest, Tu.Of{5n})), +i6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), lag, y, Tu.tally(rest, Tu.Of{6n})), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +j7: T.Le(j, 7n), +w: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +hl: T.Le(lag, Nat.add(top, N)), +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D))), +e: {(power(late, t) && (Nat.is_lt(k, 23n) && (Nat.is_le(6n, s) && (Nat.is_le(4n, c) && Nat.is_le(1n, y))))) == True{} : Bool}, +k22: T.Le(k, 22n), +s6: T.Le(6n, s), +c4: T.Le(4n, c), +y1: T.Le(1n, y), +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == r : Bool}) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  match r:
    case True{}:
      steps.to(g, tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, e, l, k22, Ck.wound_on(tm, g, 0n, p, w, l))
    case False{}:
      over(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, e, l, k22, s6, c4, y1)

def Cold(on: Bool, +lag: Nat, +top: Nat) -> Data:
  match on:
    case True{}:
      Unit
    case False{}:
      T.Le(lag, top)

def choose(q1: Bool, q2: Bool, q3: Bool, q4: Bool, q5: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +i4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), lag, s, Tu.tally(rest, Tu.Of{4n})), +i5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), lag, c, Tu.tally(rest, Tu.Of{5n})), +i6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), lag, y, Tu.tally(rest, Tu.Of{6n})), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +j7: T.Le(j, 7n), +w: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +hl: T.Le(lag, Nat.add(top, N)), +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D))), +e1: {power(late, t) == q1 : Bool}, +e2: {Nat.is_lt(k, 23n) == q2 : Bool}, +e3: {Nat.is_le(6n, s) == q3 : Bool}, +e4: {Nat.is_le(4n, c) == q4 : Bool}, +e5: {Nat.is_le(1n, y) == q5 : Bool}, +cold: Cold(q1, lag, top)) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  match q1 q2 q3 q4 q5:
    case False{} +q2 +q3 +q4 +q5:
      idles(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, conj(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), False{}, q2, q3, q4, q5, e1, e2, e3, e4, e5), cold)
    case True{} False{} +q3 +q4 +q5:
      idles(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, conj(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, False{}, q3, q4, q5, e1, e2, e3, e4, e5), jam(k, V, St.due(j, f), N, D, g, lag, top, Kp, Lo.not_lt(k, 23n, e2), g90, hk, psi))
    case True{} True{} False{} +q4 +q5:
      idles(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, conj(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, False{}, q4, q5, e1, e2, e3, e4, e5), Be.idle_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), lag, s, Tu.tally(rest, Tu.Of{4n}), i4, ees, 5n, top, Nat.mul(90n, D), few(5n, s, e3), A.mul_le_mul_r(1n+g, 90n, D, g90), ds))
    case True{} True{} True{} False{} +q5:
      idles(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, conj(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, True{}, False{}, q5, e1, e2, e3, e4, e5), Be.idle_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), lag, c, Tu.tally(rest, Tu.Of{5n}), i5, eec, 3n, top, Nat.mul(90n, D), few(3n, c, e4), A.mul_le_mul_r(1n+g, 90n, D, g90), dc))
    case True{} True{} True{} True{} False{}:
      idles(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, conj(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, True{}, True{}, False{}, e1, e2, e3, e4, e5), Be.idle_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), lag, y, Tu.tally(rest, Tu.Of{6n}), i6, eey, 0n, top, Nat.mul(90n, D), few(0n, y, e5), A.mul_le_mul_r(1n+g, 90n, D, g90), dy))
    case True{} True{} True{} True{} True{}:
      works(U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, conj(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), True{}, True{}, True{}, True{}, True{}, e1, e2, e3, e4, e5), Lo.lt_le(k, 23n, e2), e3, e4, e5, {==})

def turn(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +top: Nat, +Kp: Nat, +f: Nat, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +hN: T.Le(N, D), +hV: T.Le(Nat.mul(15n, N), V), +v1: T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), +v2: T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), +ees: T.Le(Es, Nat.mul(5n, qs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +ps: T.Le(Nat.mul(6n, qs), Nat.mul(90n, D)), +pc: T.Le(Nat.mul(4n, qc), Nat.mul(90n, D)), +py: T.Le(Nat.mul(1n, qy), Nat.mul(90n, D)), +ds: T.Le(Nat.add(Nat.mul(5n, qs), Nat.add(Nat.mul(8n, qs), Nat.add(Nat.mul(90n, D), Cs))), top), +dc: T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(90n, D), Cc))), top), +dy: T.Le(Nat.add(Nat.mul(0n, qy), Nat.add(Nat.mul(8n, qy), Nat.add(Nat.mul(90n, D), Cy))), top), +hk: T.Le(Kp, Nat.add(Nat.mul(23n, V), top)), +hs: T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hr: T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), +hf: {B.fire_of(t) == Nat.is_eq(f, 0n) : Bool}, +f4: T.Le(f, 4n), +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +b: Li.Pos, +low: U32, +nap: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +i4: Be.In_b(S, rs, N, qs, Cs, Es, Nat.mul(1n+g, D), lag, s, Tu.tally(rest, Tu.Of{4n})), +i5: Be.In_b(C, rs, N, qc, Cc, Ec, Nat.mul(1n+g, D), lag, c, Tu.tally(rest, Tu.Of{5n})), +i6: Be.In_b(Y, rs, N, qy, Cy, Ey, Nat.mul(1n+g, D), lag, y, Tu.tally(rest, Tu.Of{6n})), +ko: Ta.K(ro, b, low, St.due(j, f)), +dr: In.Dry(b, low, nap), +j7: T.Le(j, 7n), +w: Ck.Wound(tm, 1n+g, 0n, p), +g90: T.Le(1n+g, 90n), +or: Or.Ord(Nil{}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), nap), +hl: T.Le(lag, Nat.add(top, N)), +psi: T.Le(Nat.add(lag, Nat.add(Nat.add(Nat.mul(k, V), Nat.mul(St.due(j, f), N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D))), +cold: Cold(power(late, t), lag, top)) -> Turn(tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j):
  choose(power(late, t), Nat.is_lt(k, 23n), Nat.is_le(6n, s), Nat.is_le(4n, c), Nat.is_le(1n, y), tm, late, codes, t, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, top, Kp, f, okO, iO, jO, up, hN, hV, v1, v2, ees, eec, eey, ps, pc, py, ds, dc, dy, hk, hs, hr, hf, f4, s, c, k, y, p, tn, S, C, Y, b, low, nap, z0, z1, z3, rest, lag, g, j, i4, i5, i6, ko, dr, j7, w, g90, or, hl, psi, {==}, {==}, {==}, {==}, {==}, cold)
