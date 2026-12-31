import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
import ./PyraIn.bend as In
import ./WeaverLoop.bend as Lo
import ./WeaverOrder.bend as Or
import ./WeaverPace.bend as Pc
import ./WeaverPairExit.bend as Ex
import ./WeaverPairOrder.bend as Od
import ./WeaverPairSteps.bend as St
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./WeaverFeed.bend as Fe
import ./WeaverPairInv.bend as Iv
import ./WeaverPairOut.bend as Ot

# The turn of a weaver in the 4x3 with two weavers: what is true between its two halves
# (it cooks, then it offers from its store), and the second half.
# Written by explore/phase/gen_pairmix.py and fill.py.

# ---- Between the halves ----

# Like Iv.Inv, with the weaver's visit counted, and nothing said yet about its store.
def Mid_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat) -> Data:
  M.Both(Od.Ord(f, 0n <> done, todo, 0n, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Nat.mul(2n, Or.slept(Lo.nap(O)))),
  M.Both(M.Both(Iv.Cap(a0, s0), Iv.Cap(a1, s1)),
  M.Both(Lo.In_b(L, rsI, N, q, C1, E0, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), ul),
  M.Both(Lo.In_b(S, rsI, N, qc, C2, E1, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), us),
  M.Both(M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)),
  M.Both(Ex.Out(O, rsO, m, e, uo),
  M.Both(Ex.Pend(m, e, k0, k1, r0, r1, 0n, ub),
  M.Both(M.Both(Unit, Ex.Calm(m, e, ub, k1)),
  M.Both(T.Le(lag, Nat.add(top, Nat.mul(Nat.add(0n, ub), D))),
  M.Both(M.Both(Pc.Fresh(D, tq, lag, a0, r0, Pc.lead_of(L), ul, 0n), Pc.Fresh(D, tq, lag, a1, r1, Pc.lead_of(L), ul, ub)),
  M.Both(Lo.Cold(Lo.power(late, t), lag, tq),
  M.Both(Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V),
  M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
  M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D))),
  M.Both(Lo.Did(0n, w0, p0, g0, tm), Lo.Did(ub, w1, p1, g1, tm))))))))))))))))

def Mid_a_st(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, x: Iv.St) -> Data:
  match x:
    case Iv.St{+a0, +s0, +k0, +p0, +tn0, +a1, +s1, +k1, +p1, +tn1, +L, +S, +O, +x, +y, +done, +todo, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uo}:
      Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)

def moved_a(+oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, x: Iv.St) -> G.Moved:
  match x:
    case Iv.St{+a0, +s0, +k0, +p0, +tn0, +a1, +s1, +k1, +p1, +tn1, +L, +S, +O, +x, +y, +done, +todo, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uo}:
      G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)}

# The first half gives a state in short form. o..: the weaver before its turn.
def Cooked_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +w: G.Moved) -> Data:
  Sigma<&2, &2, Iv.St, x => M.Both({w == moved_a(oa, os, ok, op, otn, x) : G.Moved}, Mid_a_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, x))>

def Mid_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat) -> Data:
  M.Both(Od.Ord(f, 1n <> done, todo, ua, 0n, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Nat.mul(2n, Or.slept(Lo.nap(O)))),
  M.Both(M.Both(Iv.Cap(a0, s0), Iv.Cap(a1, s1)),
  M.Both(Lo.In_b(L, rsI, N, q, C1, E0, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(a0, a1), ul),
  M.Both(Lo.In_b(S, rsI, N, qc, C2, E1, Nat.mul(Nat.add(r0, r1), D), lag, Nat.add(s0, s1), us),
  M.Both(M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)),
  M.Both(Ex.Out(O, rsO, m, e, uo),
  M.Both(Ex.Pend(m, e, k0, k1, r0, r1, ua, 0n),
  M.Both(M.Both(Ex.Calm(m, e, ua, k0), Unit),
  M.Both(T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, 0n), D))),
  M.Both(M.Both(Pc.Fresh(D, tq, lag, a0, r0, Pc.lead_of(L), ul, ua), Pc.Fresh(D, tq, lag, a1, r1, Pc.lead_of(L), ul, 0n)),
  M.Both(Lo.Cold(Lo.power(late, t), lag, tq),
  M.Both(Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V),
  M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
  M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D))),
  M.Both(Lo.Did(ua, w0, p0, g0, tm), Lo.Did(0n, w1, p1, g1, tm))))))))))))))))

def Mid_b_st(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, x: Iv.St) -> Data:
  match x:
    case Iv.St{+a0, +s0, +k0, +p0, +tn0, +a1, +s1, +k1, +p1, +tn1, +L, +S, +O, +x, +y, +done, +todo, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uo}:
      Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)

def moved_b(+oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, x: Iv.St) -> G.Moved:
  match x:
    case Iv.St{+a0, +s0, +k0, +p0, +tn0, +a1, +s1, +k1, +p1, +tn1, +L, +S, +O, +x, +y, +done, +todo, +sold, +r0, +r1, +m, +lag, +lagS, +w0, +w1, +ua, +ub, +ul, +us, +uo}:
      G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)}

# The first half gives a state in short form. o..: the weaver before its turn.
def Cooked_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +w: G.Moved) -> Data:
  Sigma<&2, &2, Iv.St, x => M.Both({w == moved_b(oa, os, ok, op, otn, x) : G.Moved}, Mid_b_st(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, x))>

# ---- Small laws ----

def twice(+n: Bool) -> T.Le(Nat.mul(2n, M.ones(n)), 1n+M.ones(n)):
  +h = {Lo.slept_most(n) : T.Le(M.ones(n), 1n)}
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.V{0n}, T.K{1n}}], [M.ones(n)], (h, Unit{}), {==})

def way_more(+b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +uo: Nat, +n: Nat, w: Ex.Way(b, low, rs, m, e, uo)) -> Ex.Way(b, low, rs, m, e, Nat.add(uo, n)):
  (+v, kg) = w
  (k, +g) = kg
  +x = {Ta.pred_le(Nat.add(Nat.mul(m, 5n), Nat.add(e, uo)), Nat.add(Nat.mul(m, 5n), Nat.add(e, Nat.add(uo, n))), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [], [Nat.mul(m, 5n), e, uo, n], Unit{}, {==})) : T.Le(Ex.due(m, e, uo), Ex.due(m, e, Nat.add(uo, n)))}
  (v, (k, A.le_trans(v, Ex.due(m, e, uo), Ex.due(m, e, Nat.add(uo, n)), g, x)))

def out_more(x: On.Bt, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +uo: Nat, +n: Nat, w: Ex.Out(x, rs, m, e, uo)) -> Ex.Out(x, rs, m, e, Nat.add(uo, n)):
  match x:
    case On.Bt{+b, +low, +nap}:
      (d, g) = w
      (d, way_more(b, low, rs, m, e, uo, n, g))

def sell_more(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +n2: Nat, +V: Nat, +h: T.Le(n, n2), +s: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, lagS, r, D, lag, n2, V):
  match tm:
    case M.Nominal{}:
      +g = {A.mul_le_mul_r(n, n2, V, h) : T.Le(Nat.mul(n, V), Nat.mul(n2, V))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{238n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.Times{238n, T.V{4n}}}}}, T.Claim{T.V{5n}, T.V{3n}}], [lagS, Nat.mul(r, D), lag, Nat.mul(n2, V), D, Nat.mul(n, V)], (s, (g, Unit{})), {==})
    case M.Float{}:
      Unit{}

def one_more.of(+n: Nat, +k: Nat, -X: Data, h: M.Both({k == n : Nat}, X)) -> T.Le(n, k):
  (x, y) = h
  A.le_of_eq(n, k, Equal.sym(Nat, k, n, x))

def one_more(+b: Li.Pos, +low: U32, +h: M.Yes(Li.takes(b, low))) -> T.Le(1n+Li.count(b), Li.count(Li.push(b))):
  one_more.of(1n+Li.count(b), Li.count(Li.push(b)), M.Yes(Li.some(Li.push(b))), Fe.push_count(b, low, h))

# ---- Mixer A ----

# Its offer, for any state of the belts that bring items. tu: its turn number.
def gives_a(c: Bool, +tu: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, L: On.Bt, S: On.Bt, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Li.takes(vb, vbw) == c : Bool}) ->
    Ot.Gone(Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold), c, G.unload(Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), tu, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold))):
  match L S:
    case On.Bt{+lb, +lbw, +lbn} On.Bt{+sb, +sbw, +sbn}:
      Ot.gives_a(c, tu, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, lb, lbw, lbn, sb, sbw, sbn, vb, vbw, vbn, x, y, done, todo, sold, g)

# The outlet belt has got an item from the weaver.
def order_a(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +L: On.Bt, +S: On.Bt, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat,
  h: Od.Ord(f, 0n <> done, todo, 0n, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{vb, vbw, vbn})), Iv.naps(L, S, On.Bt{vb, vbw, vbn}, x, y), Nat.mul(2n, Or.slept(Lo.nap(On.Bt{vb, vbw, vbn}))))) -> Od.Ord(f, 0n <> done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), 0n, ub, ul, us, Nat.add(uo, M.ones(Nat.is_eq(vbn, 60n))), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{Li.push(vb), vbw, 0n})), Iv.naps(L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y), 0n):
  %Lo.ones_two(Nat.is_eq(vbn, 60n)) : Od.Ord(f, 0n <> done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), 0n, ub, ul, us, Nat.add(uo, M.ones(Nat.is_eq(vbn, 60n))), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), _, Iv.naps(L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y), 0n)
  Od.ord_wake_8(Nat.is_eq(vbn, 60n), f, 0n <> done, todo, 0n, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{vb, vbw, vbn})), Iv.naps(L, S, On.Bt{vb, vbw, vbn}, x, y), Nat.mul(2n, Or.slept(Lo.nap(On.Bt{vb, vbw, vbn}))), Iv.naps(L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y), 0n, h,
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [Or.slept(Lo.nap(On.Bt{vb, vbw, vbn})), Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(x), Or.slept(y)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.K{0n}}, T.Times{2n, T.V{0n}}}, [], [M.ones(Nat.is_eq(vbn, 60n))], Unit{}, {==}))

def order_end_a(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat,
  h: Od.Ord(f, 0n <> done, todo, 0n, ub, ul, us, uo, vl, vs, vo, s, Nat.mul(2n, o))) -> Od.Ord(f, 0n <> done, todo, 0n, ub, ul, us, uo, vl, vs, vo, s, o):
  Od.ord_less(f, 0n <> done, todo, 0n, ub, ul, us, uo, vl, vs, vo, s, Nat.mul(2n, o), s, o, h, A.le_refl(s), T.lin(T.Claim{T.V{0n}, T.Times{2n, T.V{0n}}}, [], [o], Unit{}, {==}))

def settled_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {G.settle(0n, G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, 0n <> done, todo, sold) : G.Work}:
  {==}

# The second half changes nothing.
def stays_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +cal: Ex.Calm(m, e, 0n, k0), +h: {G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)} : G.Moved}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)}))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (zA, zB) = vz
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)}), G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)}, h) : Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, _))
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, 0n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, 0n, ub, ul, us, uo}, (settled_a(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, oa, os, ok, op, otn, L, S, O, x, y, done, todo, sold),
    (order_end_a(f, done, todo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), vo), (vq, (vl, (vs, (vk, (vu, (vp, ((cal, zB), (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def pend_a(+m: Nat, +e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +ua: Nat, +ub: Nat, +h: Ex.Pend(m, e, 1n+k0, k1, r0, r1, 0n, ub)) -> Ex.Pend(3n+m, e, k0, k1, r0, r1, 0n, ub):
  T.lin(T.Claim{T.Plus{T.Times{240n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.K{3n}, T.V{2n}}}, T.Plus{T.Times{16n, T.V{3n}}, T.Times{3n, T.Plus{T.K{0n}, T.V{4n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{240n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.Times{16n, T.V{3n}}, T.Times{3n, T.Plus{T.K{0n}, T.V{4n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{5n}, T.V{6n}}}}}], [k0, k1, m, e, ub, r0, r1], (h, Unit{}), {==})

def store_a(+k0: Nat, +k1: Nat, +b: Li.Pos, +low: U32, +h: M.Yes(Li.takes(b, low))) -> T.Le(Nat.add(Li.count(b), Nat.add(1n+k0, k1)), Nat.add(Li.count(Li.push(b)), Nat.add(k0, k1))):
  +g = {one_more(b, low, h) : T.Le(1n+Li.count(b), Li.count(Li.push(b)))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}], [Li.count(b), k0, k1, Li.count(Li.push(b))], (g, Unit{}), {==})

# The second half puts an item on the belt.
def puts_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, 1n+k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +tk: M.Yes(Li.takes(vb, vbw)), +g: Nat, +h: {G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, g}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)} : G.Moved}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}), G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, g}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)}, h) : Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, _))
  (Iv.St{a0, s0, k0, p0, g, a1, s1, k1, p1, tn1, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, 0n <> done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold, r0, r1, 3n+m, lag, lagS, w0, w1, 0n, ub, ul, us, Nat.add(uo, M.ones(Nat.is_eq(vbn, 60n)))}, (settled_a(tm, late, ca, cb, t, a0, s0, k0, p0, g, a1, s1, k1, p1, tn1, oa, os, ok, op, otn, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold),
    (order_a(f, done, todo, ua, ub, ul, us, uo, L, S, vb, vbw, vbn, x, y, vo), (vq, (vl, (vs, (vk, (out_more(On.Bt{Li.push(vb), vbw, 0n}, rsO, 3n+m, e, uo, M.ones(Nat.is_eq(vbn, 60n)), Ex.out_put(rsO, On.slow(), mO, okO, jO, upO, vb, vbw, vbn, m, e, uo, vu, tk)), (pend_a(m, e, k0, k1, r0, r1, ua, ub, vp), ((Ex.calm_more(3n+m, e, 0n, k0, A.zero_le(2n+m)), Ex.calm_more(3n+m, e, ub, k1, A.zero_le(2n+m))), (vw, (vx, (vh, (sell_more(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Li.count(vb), Nat.add(1n+k0, k1)), Nat.add(Li.count(Li.push(vb)), Nat.add(k0, k1)), V, store_a(k0, k1, vb, vbw, tk), ve), (vm, (vn, vd))))))))))))))))

def puts_a.go(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, 1n+k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +tk: M.Yes(Li.takes(vb, vbw)), +fi: {B.fire_of(t) == True{} : Bool},
  gv: Ot.Gone(Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold), True{}, G.unload(Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), tn0, G.only(2n, None{}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)))) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  (+g, +h) = gv
  puts_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, tk, g, (%Equal.sym(Bool, B.fire_of(t), True{}, fi) : {G.dump(_, Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, g}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)} : G.Moved};
    %Ta.sub_none(k0) : {G.dump(True{}, Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a0, s0, _, p0, g}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)} : G.Moved};
    St.dumps(Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), a0, s0, k0, p0, tn0, Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Some{G.Sent{g, 2n, Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)}}, h)))

def waits_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, 1n+k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +fi: {B.fire_of(t) == True{} : Bool}, +lm: T.Le(1n, m), +h: {G.unload(Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), tn0, G.only(2n, None{}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Sent>}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  stays_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, oa, os, ok, op, otn, a0, s0, 1n+k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, Ex.calm_more(m, e, 0n, 1n+k0, lm), (%Equal.sym(Bool, B.fire_of(t), True{}, fi) : {G.dump(_, Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)} : G.Moved};
    St.dumps(Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), a0, s0, k0, p0, tn0, Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), None{}, h)))

def uo_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> T.Le(uo, 1n):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  Lo.seat_most(Tu.Of{8n}, 0n <> done, todo, Or.awake(Lo.nap(O)), uo, 1n, Od.seat_8(f, 0n <> done, todo, 0n, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Nat.mul(2n, Or.slept(Lo.nap(O))), vo), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))

def way_a(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Ex.Way(vb, vbw, rsO, m, e, uo):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (d, g) = vu
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  g

def at_zero_a(+e: Nat, +t: B.Tick, +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +c: Bool, +fi: {B.fire_of(t) == c : Bool}) -> {Nat.is_eq(e, 0n) == c : Bool}:
  %fF : {_ == c : Bool}
  fi

def shut_a(+rs: +List<Ta.Page>, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, True{})), +b: Li.Pos, +low: U32, +m: Nat, e: Nat, +uo: Nat, w: Ex.Way(b, low, rs, m, e, uo), +h: M.No(Li.takes(b, low)), +hu: T.Le(uo, 1n), +z: {Nat.is_eq(e, 0n) == True{} : Bool}) -> T.Le(1n, m):
  match e:
    case 0n:
      Ex.shut_more(rs, On.slow(), mO, ok, b, low, m, uo, w, h, hu)
    case 1n+j:
      Empty.absurd(T.Le(1n, m), M.clash(z))

def fires_a(c: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, 1n+k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +fi: {B.fire_of(t) == True{} : Bool}, +tk: {Li.takes(vb, vbw) == c : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, 1n+k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  match c:
    case True{}:
      puts_a.go(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, tk, fi, gives_a(True{}, tn0, tm, late, ca, cb, t, oa, os, ok, op, otn, a1, s1, k1, p1, tn1, L, S, vb, vbw, vbn, x, y, done, todo, sold, tk))
    case False{}:
      waits_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, fi, shut_a(rsO, mO, okO, vb, vbw, m, e, uo, way_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, 1n+k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv), tk, uo_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, 1n+k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv), at_zero_a(e, t, fF, True{}, fi)),
        gives_a(False{}, tn0, tm, late, ca, cb, t, oa, os, ok, op, otn, a1, s1, k1, p1, tn1, L, S, vb, vbw, vbn, x, y, done, todo, sold, tk))

# The second half of the turn.
def dump_a(c: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +inv: Mid_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +fi: {B.fire_of(t) == c : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(0n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), G.Moved{Pa.mix(Pa.Mx{a0, s0, k0, p0, tn0}), Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold)}))):
  match c k0 O:
    case False{} +k0 +O:
      stays_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, Ex.calm_early(m, e, 0n, k0, at_zero_a(e, t, fF, False{}, fi)),
        St.no_dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), a0, s0, k0, p0, tn0, Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold), (%Equal.sym(Bool, B.fire_of(t), False{}, fi) : {Bool.not(_) || Nat.is_eq(k0, 0n) == True{} : Bool}; {==})))
    case True{} 0n +O:
      stays_a(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, oa, os, ok, op, otn, a0, s0, 0n, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, Ex.calm_none(m, e, 0n),
        St.no_dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 0n, Pa.near(ca, Pa.sides_a()), a0, s0, 0n, p0, tn0, Pa.work(Pa.Mx{oa, os, ok, op, otn}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, done, todo, sold), Lo.or_right(Bool.not(B.fire_of(t)), True{}, {==})))
    case True{} 1n++k0 On.Bt{+vb, +vbw, +vbn}:
      fires_a(Li.takes(vb, vbw), tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, fi, {==})

# ---- Mixer B ----

# Its offer, for any state of the belts that bring items. tu: its turn number.
def gives_b(c: Bool, +tu: Nat, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, L: On.Bt, S: On.Bt, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +g: {Li.takes(vb, vbw) == c : Bool}) ->
    Ot.Gone(Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold), c, G.unload(Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), tu, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold))):
  match L S:
    case On.Bt{+lb, +lbw, +lbn} On.Bt{+sb, +sbw, +sbn}:
      Ot.gives_b(c, tu, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, lb, lbw, lbn, sb, sbw, sbn, vb, vbw, vbn, x, y, done, todo, sold, g)

# The outlet belt has got an item from the weaver.
def order_b(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +L: On.Bt, +S: On.Bt, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +x: Nat, +y: Nat,
  h: Od.Ord(f, 1n <> done, todo, ua, 0n, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{vb, vbw, vbn})), Iv.naps(L, S, On.Bt{vb, vbw, vbn}, x, y), Nat.mul(2n, Or.slept(Lo.nap(On.Bt{vb, vbw, vbn}))))) -> Od.Ord(f, 1n <> done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), ua, 0n, ul, us, Nat.add(uo, M.ones(Nat.is_eq(vbn, 60n))), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{Li.push(vb), vbw, 0n})), Iv.naps(L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y), 0n):
  %Lo.ones_two(Nat.is_eq(vbn, 60n)) : Od.Ord(f, 1n <> done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), ua, 0n, ul, us, Nat.add(uo, M.ones(Nat.is_eq(vbn, 60n))), Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), _, Iv.naps(L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y), 0n)
  Od.ord_wake_8(Nat.is_eq(vbn, 60n), f, 1n <> done, todo, ua, 0n, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{vb, vbw, vbn})), Iv.naps(L, S, On.Bt{vb, vbw, vbn}, x, y), Nat.mul(2n, Or.slept(Lo.nap(On.Bt{vb, vbw, vbn}))), Iv.naps(L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y), 0n, h,
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [Or.slept(Lo.nap(On.Bt{vb, vbw, vbn})), Or.slept(Lo.nap(L)), Or.slept(Lo.nap(S)), Or.slept(x), Or.slept(y)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.K{0n}}, T.Times{2n, T.V{0n}}}, [], [M.ones(Nat.is_eq(vbn, 60n))], Unit{}, {==}))

def order_end_b(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat,
  h: Od.Ord(f, 1n <> done, todo, ua, 0n, ul, us, uo, vl, vs, vo, s, Nat.mul(2n, o))) -> Od.Ord(f, 1n <> done, todo, ua, 0n, ul, us, uo, vl, vs, vo, s, o):
  Od.ord_less(f, 1n <> done, todo, ua, 0n, ul, us, uo, vl, vs, vo, s, Nat.mul(2n, o), s, o, h, A.le_refl(s), T.lin(T.Claim{T.V{0n}, T.Times{2n, T.V{0n}}}, [], [o], Unit{}, {==}))

def settled_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> {G.settle(1n, G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)}) == Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{a1, s1, k1, p1, tn1}, L, S, O, x, y, 1n <> done, todo, sold) : G.Work}:
  {==}

# The second half changes nothing.
def stays_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +cal: Ex.Calm(m, e, 0n, k1), +h: {G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)} : G.Moved}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)}))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (zA, zB) = vz
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)}), G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)}, h) : Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, _))
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, 1n <> done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, 0n, ul, us, uo}, (settled_b(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, oa, os, ok, op, otn, L, S, O, x, y, done, todo, sold),
    (order_end_b(f, done, todo, ua, ub, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Or.slept(Lo.nap(O)), vo), (vq, (vl, (vs, (vk, (vu, (vp, ((zA, cal), (vw, (vx, (vh, (ve, (vm, (vn, vd))))))))))))))))

def pend_b(+m: Nat, +e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +ua: Nat, +ub: Nat, +h: Ex.Pend(m, e, k0, 1n+k1, r0, r1, ua, 0n)) -> Ex.Pend(3n+m, e, k0, k1, r0, r1, ua, 0n):
  T.lin(T.Claim{T.Plus{T.Times{240n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.K{3n}, T.V{2n}}}, T.Plus{T.Times{16n, T.V{3n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{240n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.Times{16n, T.V{3n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{5n}, T.V{6n}}}}}], [k0, k1, m, e, ua, r0, r1], (h, Unit{}), {==})

def store_b(+k0: Nat, +k1: Nat, +b: Li.Pos, +low: U32, +h: M.Yes(Li.takes(b, low))) -> T.Le(Nat.add(Li.count(b), Nat.add(k0, 1n+k1)), Nat.add(Li.count(Li.push(b)), Nat.add(k0, k1))):
  +g = {one_more(b, low, h) : T.Le(1n+Li.count(b), Li.count(Li.push(b)))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}], [Li.count(b), k0, k1, Li.count(Li.push(b))], (g, Unit{}), {==})

# The second half puts an item on the belt.
def puts_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, 1n+k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +tk: M.Yes(Li.takes(vb, vbw)), +g: Nat, +h: {G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, g}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)} : G.Moved}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}), G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, g}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)}, h) : Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, _))
  (Iv.St{a0, s0, k0, p0, tn0, a1, s1, k1, p1, g, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, 1n <> done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold, r0, r1, 3n+m, lag, lagS, w0, w1, ua, 0n, ul, us, Nat.add(uo, M.ones(Nat.is_eq(vbn, 60n)))}, (settled_b(tm, late, ca, cb, t, a0, s0, k0, p0, tn0, a1, s1, k1, p1, g, oa, os, ok, op, otn, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold),
    (order_b(f, done, todo, ua, ub, ul, us, uo, L, S, vb, vbw, vbn, x, y, vo), (vq, (vl, (vs, (vk, (out_more(On.Bt{Li.push(vb), vbw, 0n}, rsO, 3n+m, e, uo, M.ones(Nat.is_eq(vbn, 60n)), Ex.out_put(rsO, On.slow(), mO, okO, jO, upO, vb, vbw, vbn, m, e, uo, vu, tk)), (pend_b(m, e, k0, k1, r0, r1, ua, ub, vp), ((Ex.calm_more(3n+m, e, ua, k0, A.zero_le(2n+m)), Ex.calm_more(3n+m, e, 0n, k1, A.zero_le(2n+m))), (vw, (vx, (vh, (sell_more(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Li.count(vb), Nat.add(k0, 1n+k1)), Nat.add(Li.count(Li.push(vb)), Nat.add(k0, k1)), V, store_b(k0, k1, vb, vbw, tk), ve), (vm, (vn, vd))))))))))))))))

def puts_b.go(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, 1n+k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +tk: M.Yes(Li.takes(vb, vbw)), +fi: {B.fire_of(t) == True{} : Bool},
  gv: Ot.Gone(Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold), True{}, G.unload(Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), tn1, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)))) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  (+g, +h) = gv
  puts_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, tk, g, (%Equal.sym(Bool, B.fire_of(t), True{}, fi) : {G.dump(_, Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, g}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)} : G.Moved};
    %Ta.sub_none(k1) : {G.dump(True{}, Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a1, s1, _, p1, g}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)} : G.Moved};
    St.dumps(Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), a1, s1, k1, p1, tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), Some{G.Sent{g, 2n, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{Li.push(vb), vbw, 0n}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)}}, h)))

def waits_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, 1n+k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +fi: {B.fire_of(t) == True{} : Bool}, +lm: T.Le(1n, m), +h: {G.unload(Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), tn1, G.only(2n, None{}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Sent>}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  stays_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, 1n+k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, Ex.calm_more(m, e, 0n, 1n+k1, lm), (%Equal.sym(Bool, B.fire_of(t), True{}, fi) : {G.dump(_, Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}) == G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)} : G.Moved};
    St.dumps(Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), a1, s1, k1, p1, tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold), None{}, h)))

def uo_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> T.Le(uo, 1n):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  Lo.seat_most(Tu.Of{8n}, 1n <> done, todo, Or.awake(Lo.nap(O)), uo, 1n, Od.seat_8(f, 1n <> done, todo, ua, 0n, ul, us, uo, Or.awake(Lo.nap(L)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(O)), Iv.naps(L, S, O, x, y), Nat.mul(2n, Or.slept(Lo.nap(O))), vo), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))

def way_b(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo)) -> Ex.Way(vb, vbw, rsO, m, e, uo):
  (vo, r_0) = inv
  (vq, r_1) = r_0
  (vl, r_2) = r_1
  (vs, r_3) = r_2
  (vk, r_4) = r_3
  (vu, r_5) = r_4
  (d, g) = vu
  (vp, r_6) = r_5
  (vz, r_7) = r_6
  (vw, r_8) = r_7
  (vx, r_9) = r_8
  (vh, r_10) = r_9
  (ve, r_11) = r_10
  (vm, r_12) = r_11
  (vn, vd) = r_12
  g

def at_zero_b(+e: Nat, +t: B.Tick, +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +c: Bool, +fi: {B.fire_of(t) == c : Bool}) -> {Nat.is_eq(e, 0n) == c : Bool}:
  %fF : {_ == c : Bool}
  fi

def shut_b(+rs: +List<Ta.Page>, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, True{})), +b: Li.Pos, +low: U32, +m: Nat, e: Nat, +uo: Nat, w: Ex.Way(b, low, rs, m, e, uo), +h: M.No(Li.takes(b, low)), +hu: T.Le(uo, 1n), +z: {Nat.is_eq(e, 0n) == True{} : Bool}) -> T.Le(1n, m):
  match e:
    case 0n:
      Ex.shut_more(rs, On.slow(), mO, ok, b, low, m, uo, w, h, hu)
    case 1n+j:
      Empty.absurd(T.Le(1n, m), M.clash(z))

def fires_b(c: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, +k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vb: Li.Pos, +vbw: U32, +vbn: Nat, +inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, 1n+k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +fi: {B.fire_of(t) == True{} : Bool}, +tk: {Li.takes(vb, vbw) == c : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, 1n+k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold)}))):
  match c:
    case True{}:
      puts_b.go(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, tk, fi, gives_b(True{}, tn1, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, oa, os, ok, op, otn, L, S, vb, vbw, vbn, x, y, done, todo, sold, tk))
    case False{}:
      waits_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, fi, shut_b(rsO, mO, okO, vb, vbw, m, e, uo, way_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, 1n+k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv), tk, uo_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, 1n+k1, p1, tn1, L, S, On.Bt{vb, vbw, vbn}, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv), at_zero_b(e, t, fF, True{}, fi)),
        gives_b(False{}, tn1, tm, late, ca, cb, t, a0, s0, k0, p0, tn0, oa, os, ok, op, otn, L, S, vb, vbw, vbn, x, y, done, todo, sold, tk))

# The second half of the turn.
def dump_b(c: Bool, +tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsO: +List<Ta.Page>, +e: Nat, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +tq: Nat, +E0: Nat, +E1: Nat, +g0: U32, +g1: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{})), +upO: M.Yes(Ex.rises(rsO, rsO)), +paI: M.Yes(Pc.pages_pace(rsI, On.quick())), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, qc)), +f5: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1)), +f4C: T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top), +f9C: T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top), +fA: T.Le(q, Nat.mul(12n, D)), +fq: T.Le(Nat.mul(10n, q), Nat.mul(120n, D)), +fc: T.Le(Nat.mul(4n, qc), Nat.mul(120n, D)), +fV: T.Le(Nat.mul(120n, D), V), +fF: {B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}, +f: Nat, +oa: Nat, +os: Nat, +ok: Nat, +op: U32, +otn: Nat, +a0: Nat, +s0: Nat, +k0: Nat, +p0: U32, +tn0: Nat, +a1: Nat, +s1: Nat, k1: Nat, +p1: U32, +tn1: Nat, +L: On.Bt, +S: On.Bt, O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r0: Nat, +r1: Nat, +m: Nat, +lag: Nat, +lagS: Nat, +w0: Nat, +w1: Nat, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +inv: Mid_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo), +fi: {B.fire_of(t) == c : Bool}) -> Iv.Res(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, G.settle(1n, G.dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), G.Moved{Pa.mix(Pa.Mx{a1, s1, k1, p1, tn1}), Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold)}))):
  match c k1 O:
    case False{} +k1 +O:
      stays_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, Ex.calm_early(m, e, 0n, k1, at_zero_b(e, t, fF, False{}, fi)),
        St.no_dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), a1, s1, k1, p1, tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold), (%Equal.sym(Bool, B.fire_of(t), False{}, fi) : {Bool.not(_) || Nat.is_eq(k1, 0n) == True{} : Bool}; {==})))
    case True{} 0n +O:
      stays_b(tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, 0n, p1, tn1, L, S, O, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, inv, Ex.calm_none(m, e, 0n),
        St.no_dump(B.fire_of(t), Pa.parts(tm, late, ca, cb), t, 1n, Pa.near(cb, Pa.sides_b()), a1, s1, 0n, p1, tn1, Pa.work(Pa.Mx{a0, s0, k0, p0, tn0}, Pa.Mx{oa, os, ok, op, otn}, L, S, O, x, y, done, todo, sold), Lo.or_right(Bool.not(B.fire_of(t)), True{}, {==})))
    case True{} 1n++k1 On.Bt{+vb, +vbw, +vbn}:
      fires_b(Li.takes(vb, vbw), tm, late, ca, cb, t, rsI, rsO, e, N, D, q, qc, C1, C2, V, top, tq, E0, E1, g0, g1, sum0, lag0, mI, mO, okI, okO, upO, paI, iI, iO, jI, jO, fE0, fE1, f5, f5C, f4, f4C, f9, f9C, ft, fA, fq, fc, fV, fF, f, oa, os, ok, op, otn, a0, s0, k0, p0, tn0, a1, s1, k1, p1, tn1, L, S, x, y, done, todo, sold, r0, r1, m, lag, lagS, w0, w1, ua, ub, ul, us, uo, vb, vbw, vbn, inv, fi, {==})

