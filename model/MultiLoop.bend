import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiRows.bend as Ro
import ./MultiSteps.bend as Se
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The rest of a tick, after the press: the two belts, the supply's belt and the sink
# in any order. The press is always the first of the update order and isn't visited
# again, so what is done is a list ds and then block 0.
# Written by explore/multi/fill.py from explore/multi/src.
#
# N: the work asked in a tick. q: what a coal is worth. lag: the work asked and not
# done. W: what the craft's steps to come are worth. R: ticks that surely pass before
# the one that ends the craft. top: the most the press may be behind.


def nap(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      n

def held(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      Li.count(b)

def In_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{b, low, n}:
      In.In(rs, N, q, 0n, E, W, lag, a, u, b, low, n)

# How often each belt is in the order; nothing is out of range.
def Ord(+ds: +List<Nat>, +todo: +List<Nat>, +n3: Nat, +n4: Nat) -> Data:
  M.Both(Or.Cnt(Tu.Of{3n}, ds, todo, Or.awake(n3)), M.Both(Or.Cnt(Tu.Of{4n}, ds, todo, Or.awake(n4)), M.Both(Or.Cnt(Tu.Of{0n}, ds, todo, 0n), M.Both(Or.Cnt(Tu.Past{7n}, ds, todo, 0n), Or.Room(ds, todo, Nat.add(Or.slept(n3), Or.slept(n4)), 4n)))))

type St is Data:
  St{a: Nat, I: On.Bt, O: On.Bt, z: Nat, ds: +List<Nat>, todo: +List<Nat>, sold: Nat}

def tail(+ds: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, ds, [0n])

def work_st(x: St, +p: U32, +tn: Nat) -> G.Work:
  match x:
    case St{a, I, O, z, +ds, todo, sold}:
      On.work(a, p, tn, I, O, z, tail(ds), todo, sold)

def Inv(x: St, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat) -> Data:
  match x:
    case St{+a, +I, +O, z, +ds, +todo, +sold}:
      M.Both(In_b(I, rs, N, q, E, W, lag, a, Tu.tally(todo, Tu.Of{3n})), M.Both(Ou.Out_b(O, ro, R, Tu.tally(todo, Tu.Of{4n})), M.Both(Ord(ds, todo, nap(I), nap(O)), {Nat.add(sold, held(O)) == sum : Nat})))

def size_of(x: St) -> Nat:
  match x:
    case St{a, I, O, z, ds, todo, sold}:
      Tu.tally(todo, Tu.Each{})

# After the visit of block i there is a state in short form again.
def Vis(+i: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> Data:
  Sigma<&2, &2, St, x => M.Both({Se.visit(tm, late, codes, t, i, On.work(a, p, tn, I, O, z, tail(ds), rest, sold)) == work_st(x, p, tn) : G.Work}, M.Both(Inv(x, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum), {size_of(x) == Tu.tally(rest, Tu.Each{}) : Nat}))>

# ---- The order ----

def ord_go(+i: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +n3: Nat, +n4: Nat, h: Ord(ds, Con{i, rest}, n3, n4)) -> Ord(Con{i, ds}, rest, n3, n4):
  (h3, r3) = h
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  (Or.cnt_go(Tu.Of{3n}, i, ds, rest, Or.awake(n3), h3), (Or.cnt_go(Tu.Of{4n}, i, ds, rest, Or.awake(n4), h4), (Or.cnt_go(Tu.Of{0n}, i, ds, rest, 0n, h0), (Or.cnt_go(Tu.Past{7n}, i, ds, rest, 0n, hp), Or.room_go(i, ds, rest, Nat.add(Or.slept(n3), Or.slept(n4)), 4n, hr)))))

def flag(c: Bool, +d: Bool, +h: {c == d : Bool}) -> {M.ones(Bool.not(c)) == M.ones(Bool.not(d)) : Nat}:
  Equal.cong(Bool, Nat, x => M.ones(Bool.not(x)), c, d, h)

# Only whether a belt sleeps counts.
def ord_same(+ds: +List<Nat>, +todo: +List<Nat>, +n3: Nat, +n4: Nat, +m3: Nat, +m4: Nat, +e3: {Nat.is_eq(n3, 60n) == Nat.is_eq(m3, 60n) : Bool}, +e4: {Nat.is_eq(n4, 60n) == Nat.is_eq(m4, 60n) : Bool}, h: Ord(ds, todo, n3, n4)) -> Ord(ds, todo, m3, m4):
  (h3, r3) = h
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  ((%e3 : Or.Cnt(Tu.Of{3n}, ds, todo, M.ones(Bool.not(_))); h3), ((%e4 : Or.Cnt(Tu.Of{4n}, ds, todo, M.ones(Bool.not(_))); h4), (h0, (hp, (%e3 : Or.Room(ds, todo, Nat.add(M.ones(_), Or.slept(m4)), 4n); %e4 : Or.Room(ds, todo, Nat.add(Or.slept(n3), M.ones(_)), 4n); hr)))))

def off_two(+a: Bool, +b: Bool, +h: {a == False{} : Bool}, +g: {b == False{} : Bool}) -> {a == b : Bool}:
  Equal.trans(Bool, a, False{}, b, h, Equal.sym(Bool, b, False{}, g))

# A belt that is visited is awake.
def own_3(+ds: +List<Nat>, +rest: +List<Nat>, +n3: Nat, +n4: Nat, h: Ord(ds, Con{3n, rest}, n3, n4)) -> {Nat.is_eq(n3, 60n) == False{} : Bool}:
  (h3, r3) = h
  M.fst({Nat.is_eq(n3, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{3n}), Tu.tally(rest, Tu.Of{3n})) == 0n : Nat}, Or.once(3n, ds, rest, n3, h3, {==}))

def own_4(+ds: +List<Nat>, +rest: +List<Nat>, +n3: Nat, +n4: Nat, h: Ord(ds, Con{4n, rest}, n3, n4)) -> {Nat.is_eq(n4, 60n) == False{} : Bool}:
  (h3, r3) = h
  (h4, r4) = r3
  M.fst({Nat.is_eq(n4, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(rest, Tu.Of{4n})) == 0n : Nat}, Or.once(4n, ds, rest, n4, h4, {==}))

def nap_cnt(+k: Tu.Meter, +i: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +v: Nat, +e: {Tu.one(k, i) == 0n : Nat}, +h: Or.Cnt(k, ds, Con{i, rest}, v)) -> Or.Cnt(k, ds, M.swap(rest), v):
  %e : {Nat.add(_, Nat.add(Tu.tally(ds, k), Tu.tally(M.swap(rest), k))) == v : Nat}
  Or.cnt_nap(k, i, ds, rest, v, h)

def nap_own(+k: Tu.Meter, +i: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +n: Nat, +m: Nat, +e: {Tu.one(k, i) == 1n : Nat}, +o: {Nat.is_eq(n, 60n) == False{} : Bool}, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +h: Or.Cnt(k, ds, Con{i, rest}, Or.awake(n))) -> Or.Cnt(k, ds, M.swap(rest), Or.awake(m)):
  %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, g) : Or.Cnt(k, ds, M.swap(rest), M.ones(Bool.not(_)))
  Equal.cong(Nat, Nat, A.pred, 1n+Nat.add(Tu.tally(ds, k), Tu.tally(M.swap(rest), k)), 1n,
    (%e : {Nat.add(_, Nat.add(Tu.tally(ds, k), Tu.tally(M.swap(rest), k))) == 1n : Nat}; %o : {Nat.add(Tu.one(k, i), Nat.add(Tu.tally(ds, k), Tu.tally(M.swap(rest), k))) == M.ones(Bool.not(_)) : Nat}; Or.cnt_nap(k, i, ds, rest, Or.awake(n), h)))

def slept_less(+a: Bool, +b: Bool, +s: Nat, +h: {b == True{} : Bool}) -> M.Both(T.Le(Nat.add(M.ones(b), s), 1n+Nat.add(M.ones(a), s)), T.Le(Nat.add(s, M.ones(b)), 1n+Nat.add(s, M.ones(a)))):
  %Equal.sym(Bool, b, True{}, h) : M.Both(T.Le(Nat.add(M.ones(_), s), 1n+Nat.add(M.ones(a), s)), T.Le(Nat.add(s, M.ones(_)), 1n+Nat.add(s, M.ones(a))))
  +x = {M.ones(a) : Nat}
  (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{0n}}}}, [], [s, M.ones(a)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}}, [], [s, M.ones(a)], Unit{}, {==}))

def ord_nap_3(+ds: +List<Nat>, +rest: +List<Nat>, +n3: Nat, +n4: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n3, 60n) == False{} : Bool}, h: Ord(ds, Con{3n, rest}, n3, n4)) -> Ord(ds, M.swap(rest), m, n4):
  (h3, r3) = h
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  (nap_own(Tu.Of{3n}, 3n, ds, rest, n3, m, {==}, o, g, h3), (nap_cnt(Tu.Of{4n}, 3n, ds, rest, Or.awake(n4), {==}, h4), (nap_cnt(Tu.Of{0n}, 3n, ds, rest, 0n, {==}, h0), (nap_cnt(Tu.Past{7n}, 3n, ds, rest, 0n, {==}, hp),
    Or.room_nap(3n, ds, rest, Nat.add(Or.slept(n3), Or.slept(n4)), Nat.add(Or.slept(m), Or.slept(n4)), 4n, hr,
      M.fst(T.Le(Nat.add(Or.slept(m), Or.slept(n4)), 1n+Nat.add(Or.slept(n3), Or.slept(n4))), T.Le(Nat.add(Or.slept(n4), Or.slept(m)), 1n+Nat.add(Or.slept(n4), Or.slept(n3))), slept_less(Nat.is_eq(n3, 60n), Nat.is_eq(m, 60n), Or.slept(n4), g)))))))

def ord_nap_4(+ds: +List<Nat>, +rest: +List<Nat>, +n3: Nat, +n4: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n4, 60n) == False{} : Bool}, h: Ord(ds, Con{4n, rest}, n3, n4)) -> Ord(ds, M.swap(rest), n3, m):
  (h3, r3) = h
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  (nap_cnt(Tu.Of{3n}, 4n, ds, rest, Or.awake(n3), {==}, h3), (nap_own(Tu.Of{4n}, 4n, ds, rest, n4, m, {==}, o, g, h4), (nap_cnt(Tu.Of{0n}, 4n, ds, rest, 0n, {==}, h0), (nap_cnt(Tu.Past{7n}, 4n, ds, rest, 0n, {==}, hp),
    Or.room_nap(4n, ds, rest, Nat.add(Or.slept(n3), Or.slept(n4)), Nat.add(Or.slept(n3), Or.slept(m)), 4n, hr,
      M.snd(T.Le(Nat.add(Or.slept(m), Or.slept(n3)), 1n+Nat.add(Or.slept(n4), Or.slept(n3))), T.Le(Nat.add(Or.slept(n3), Or.slept(m)), 1n+Nat.add(Or.slept(n3), Or.slept(n4))), slept_less(Nat.is_eq(n4, 60n), Nat.is_eq(m, 60n), Or.slept(n3), g)))))))

def ord_nap_5(+ds: +List<Nat>, +rest: +List<Nat>, +n3: Nat, +n4: Nat, h: Ord(ds, Con{5n, rest}, n3, n4)) -> Ord(ds, M.swap(rest), n3, n4):
  (h3, r3) = h
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  (nap_cnt(Tu.Of{3n}, 5n, ds, rest, Or.awake(n3), {==}, h3), (nap_cnt(Tu.Of{4n}, 5n, ds, rest, Or.awake(n4), {==}, h4), (nap_cnt(Tu.Of{0n}, 5n, ds, rest, 0n, {==}, h0), (nap_cnt(Tu.Past{7n}, 5n, ds, rest, 0n, {==}, hp),
    Or.room_nap(5n, ds, rest, Nat.add(Or.slept(n3), Or.slept(n4)), Nat.add(Or.slept(n3), Or.slept(n4)), 4n, hr, A.le_succ(Nat.add(Or.slept(n3), Or.slept(n4))))))))

# ---- Swapping the order changes no count ----

def in_swap(+rest: +List<Nat>, x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, i: In_b(x, rs, N, q, E, W, lag, a, Tu.tally(rest, Tu.Of{3n}))) -> In_b(x, rs, N, q, E, W, lag, a, Tu.tally(M.swap(rest), Tu.Of{3n})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{3n}), Tu.tally(rest, Tu.Of{3n}), Tu.tally_swap(rest, Tu.Of{3n})) : In_b(x, rs, N, q, E, W, lag, a, _)
  i

def out_swap(+rest: +List<Nat>, x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, i: Ou.Out_b(x, ro, R, Tu.tally(rest, Tu.Of{4n}))) -> Ou.Out_b(x, ro, R, Tu.tally(M.swap(rest), Tu.Of{4n})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{4n}), Tu.tally(rest, Tu.Of{4n}), Tu.tally_swap(rest, Tu.Of{4n})) : Ou.Out_b(x, ro, R, _)
  i

# ---- The sorter, the node, the supply's belt and the sink ----

def vis_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a, I, O, z, ds, Con{1n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(1n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  (i, r) = inv
  (o, r2) = r
  (or, s) = r2
  (St{a, I, O, z, 1n <> ds, rest, sold}, (Se.still_1(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, O), ((i, (o, (ord_go(1n, ds, rest, nap(I), nap(O), or), s))), {==})))

def vis_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a, I, O, z, ds, Con{2n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(2n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  (i, r) = inv
  (o, r2) = r
  (or, s) = r2
  (St{a, I, O, z, 2n <> ds, rest, sold}, (Se.still_2(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, O), ((i, (o, (ord_go(2n, ds, rest, nap(I), nap(O), or), s))), {==})))

def vis_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a, I, O, z, ds, Con{6n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(6n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  (i, r) = inv
  (o, r2) = r
  (or, s) = r2
  (St{a, I, O, z, 6n <> ds, rest, sold}, (Se.still_6(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, O), ((i, (o, (ord_go(6n, ds, rest, nap(I), nap(O), or), s))), {==})))

def vis_5.at(c: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z), 60n) == c : Bool}, inv: Inv(St{a, I, O, z, ds, Con{5n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(5n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  match c:
    case False{}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      (St{a, I, O, Se.tire(z), 5n <> ds, rest, sold}, (Se.supply.at(False{}, tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, O, e), ((i, (o, (ord_go(5n, ds, rest, nap(I), nap(O), or), s))), {==})))
    case True{}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      (St{a, I, O, Se.tire(z), ds, M.swap(rest), sold}, (Se.supply.at(True{}, tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, O, e),
        ((in_swap(rest, I, rs, N, q, E, W, lag, a, i), (out_swap(rest, O, ro, R, o), (ord_nap_5(ds, rest, nap(I), nap(O), or), s))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a, I, O, z, ds, Con{5n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(5n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  vis_5.at(Nat.is_eq(Se.tire(z), 60n), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold, {==}, inv)

# ---- An empty belt ----

def lt_of.at(n: Nat, m: Nat, +h: T.Le(n, m), +e: {Nat.is_eq(n, m) == False{} : Bool}) -> {Nat.is_lt(n, m) == True{} : Bool}:
  match n m:
    case 0n 0n:
      Empty.absurd({Nat.is_lt(0n, 0n) == True{} : Bool}, A.true_false(e))
    case 0n 1n+m:
      {==}
    case 1n+n 0n:
      Empty.absurd({Nat.is_lt(1n+n, 0n) == True{} : Bool}, A.false_true(h))
    case 1n+n 1n+m:
      lt_of.at(n, m, h, e)

def lt_of(+n: Nat, +h: T.Le(n, 60n), +e: {Nat.is_eq(n, 60n) == False{} : Bool}) -> {Nat.is_lt(n, 60n) == True{} : Bool}:
  lt_of.at(n, 60n, h, e)

def lt_le(n: Nat, m: Nat, +h: {Nat.is_lt(n, m) == True{} : Bool}) -> T.Le(1n+n, m):
  match n m:
    case 0n 0n:
      Empty.absurd(T.Le(1n, 0n), A.false_true(h))
    case 0n 1n+m:
      A.zero_le(m)
    case 1n+n 0n:
      Empty.absurd(T.Le(2n+n, 0n), A.false_true(h))
    case 1n+n 1n+m:
      lt_le(n, m, h)

def dry_le(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, 0n, E, W, lag, a, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, d) = r2
  (d1, d2) = d
  d2

def dry_le4(+ro: +List<Ta.Page>, +R: Nat, +u: Nat, +low: U32, +n: Nat, o: Ou.Out(ro, R, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = o
  (k, r2) = r
  (it, d) = r2
  (d1, d2) = d
  d2

def dry_3(c: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +low: U32, +n: Nat, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(1n+n, 60n) == c : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a, On.Bt{Li.P0{}, low, n}, O, z, ds, Con{3n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(3n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, On.Bt{Li.P0{}, low, n}, O, z, ds, rest, sold):
  match c:
    case False{}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      (St{a, On.Bt{Li.P0{}, M.one(), 1n+n}, O, z, 3n <> ds, rest, sold}, (Se.idle_3(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, O, low, n, l, g),
        ((In.in_nap(rs, N, q, 0n, E, W, lag, a, Tu.tally(rest, Tu.Of{3n}), low, n, 1n+n, ee, i, iI, jI, lt_le(n, 60n, l)),
          (o, (ord_same(3n <> ds, rest, n, nap(O), 1n+n, nap(O), off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, ord_go(3n, ds, rest, n, nap(O), or)), s))), {==})))
    case True{}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      (St{a, On.Bt{Li.P0{}, M.one(), 1n+n}, O, z, ds, M.swap(rest), sold}, (Se.sleep_3(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, O, low, n, l, g),
        ((in_swap(rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, q, E, W, lag, a, In.in_nap(rs, N, q, 0n, E, W, lag, a, Tu.tally(rest, Tu.Of{3n}), low, n, 1n+n, ee, i, iI, jI, lt_le(n, 60n, l))),
          (out_swap(rest, O, ro, R, o), (ord_nap_3(ds, rest, n, nap(O), 1n+n, g, w, or), s))), Tu.tally_swap(rest, Tu.Each{}))))

def dry_4(c: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +low: U32, +n: Nat, +I: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +g: {Nat.is_eq(1n+n, 60n) == c : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a, I, On.Bt{Li.P0{}, low, n}, z, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(4n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, On.Bt{Li.P0{}, low, n}, z, ds, rest, sold):
  match c:
    case False{}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      (St{a, I, On.Bt{Li.P0{}, M.one(), 1n+n}, z, 4n <> ds, rest, sold}, (Se.idle_4(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, low, n, l, g),
        ((i, (Ou.out_empty(ro, iO, jO, R, Tu.tally(rest, Tu.Of{4n}), 1n+n, lt_le(n, 60n, l)),
          (ord_same(4n <> ds, rest, nap(I), n, nap(I), 1n+n, {==}, off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), ord_go(4n, ds, rest, nap(I), n, or)), s))), {==})))
    case True{}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      (St{a, I, On.Bt{Li.P0{}, M.one(), 1n+n}, z, ds, M.swap(rest), sold}, (Se.sleep_4(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, low, n, l, g),
        ((in_swap(rest, I, rs, N, q, E, W, lag, a, i),
          (Ou.out_empty(ro, iO, jO, R, Tu.tally(M.swap(rest), Tu.Of{4n}), 1n+n, lt_le(n, 60n, l)), (ord_nap_4(ds, rest, nap(I), n, 1n+n, g, w, or), s))), Tu.tally_swap(rest, Tu.Each{}))))

# ---- A belt with items ----

def slid_nap(v: Li.Slid) -> {nap(Se.bt(v)) == 0n : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def slid_in(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, 0n, E, W, lag, a, u)) -> In_b(Se.bt(v), rs, N, q, E, W, lag, a, u):
  match v:
    case Li.Slid{b, low, g}:
      i

def slid_held(v: Li.Slid) -> {In.left(v) == held(Se.bt(v)) : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def awake_slid(+v: Li.Slid, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}) -> {Nat.is_eq(n, 60n) == Nat.is_eq(nap(Se.bt(v)), 60n) : Bool}:
  %Equal.sym(Nat, nap(Se.bt(v)), 0n, slid_nap(v)) : {Nat.is_eq(n, 60n) == Nat.is_eq(_, 60n) : Bool}
  w

def not_lt(a: Nat, m: Nat, h: M.No(Nat.is_lt(a, m))) -> T.Le(m, a):
  match a m:
    case +a 0n:
      A.zero_le(a)
    case 0n 1n+m:
      Empty.absurd(T.Le(1n+m, 0n), A.true_false(h))
    case 1n+a 1n+m:
      not_lt(a, m, h)

def two_in(+rs: +List<Ta.Page>, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, 0n, E, W, lag, a, u, b, low, n)) -> M.No(U32.is_le(M.one(), Li.second(b, On.quick()))):
  (+w, r) = i
  (k, r2) = r
  (+j, p) = k
  (+at, e) = p
  Ta.yes_not(U32.is_le(M.one(), Li.second(b, On.quick())), Ta.fact4(rs, On.quick(), most, True{}, b, low, Ta.wait(rs, j), Ta.go_in(Ta.look(rs, j)), Ta.held_in(Ta.look(rs, j)), Ta.more_in(Ta.look(rs, j)), Ta.fine_at(rs, On.quick(), most, True{}, ok, j, b, low, at)))

# The new state from its parts.
def put_3(+v: Li.Slid, +a2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +b: Li.Pos, +low: U32, +n: Nat, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +e: {Se.visit(tm, late, codes, t, 3n, On.work(a, p, tn, On.Bt{b, low, n}, O, z, tail(ds), rest, sold)) == On.work(a2, p, tn, Se.bt(v), O, z, 3n <> tail(ds), rest, sold) : G.Work},
  i: In.In_s(v, rs, N, q, 0n, E, W, lag, a2, Tu.tally(rest, Tu.Of{3n})), o: Ou.Out_b(O, ro, R, Tu.tally(rest, Tu.Of{4n})), or: Ord(ds, Con{3n, rest}, n, nap(O)), s: {Nat.add(sold, held(O)) == sum : Nat}) -> Vis(3n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, On.Bt{b, low, n}, O, z, ds, rest, sold):
  (St{a2, Se.bt(v), O, z, 3n <> ds, rest, sold}, (e, ((slid_in(v, rs, N, q, E, W, lag, a2, Tu.tally(rest, Tu.Of{3n}), i), (o, (ord_same(3n <> ds, rest, n, nap(O), nap(Se.bt(v)), nap(O), awake_slid(v, n, w), {==}, ord_go(3n, ds, rest, n, nap(O), or)), s))), {==})))

def wet_3(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +b: Li.Pos, +low: U32, +n: Nat, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +i: In.In(rs, N, q, 0n, E, W, lag, a, 1n+Tu.tally(rest, Tu.Of{3n}), b, low, n), o: Ou.Out_b(O, ro, R, Tu.tally(rest, Tu.Of{4n})), or: Ord(ds, Con{3n, rest}, n, nap(O)), s: {Nat.add(sold, held(O)) == sum : Nat}, +e1: {Li.at_end(b, On.quick()) == c1 : Bool}, +e2: {Nat.is_lt(a, 20n) == c2 : Bool}) -> Vis(3n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, On.Bt{b, low, n}, O, z, ds, rest, sold):
  match c1 c2:
    case False{} c2:
      put_3(Li.stay(b, On.quick()), a, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, b, low, n, O, z, ds, rest, sold, w, Se.coal_stays(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, O, b, low, n, so, e1),
        In.in_on(rs, On.quick(), most, okI, N, q, 0n, E, W, lag, a, Tu.tally(rest, Tu.Of{3n}), b, low, n, ee, i, e1), o, or, s)
    case True{} True{}:
      put_3(Li.pass(b, On.quick()), 1n+a, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, b, low, n, O, z, ds, rest, sold, w, Se.coal_goes(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, O, b, low, n, so, e1, two_in(rs, most, okI, N, q, E, W, lag, a, 1n+Tu.tally(rest, Tu.Of{3n}), b, low, n, i), e2),
        In.in_pass(rs, On.quick(), most, okI, N, q, 0n, E, W, lag, a, Tu.tally(rest, Tu.Of{3n}), b, low, n, ee, i, so, e1), o, or, s)
    case True{} False{}:
      put_3(Li.stay(b, On.quick()), a, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, b, low, n, O, z, ds, rest, sold, w, Se.coal_waits(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, O, b, low, n, so, e2),
        In.in_held(rs, On.quick(), most, okI, N, q, 0n, E, W, lag, a, Tu.tally(rest, Tu.Of{3n}), b, low, n, i, so, A.le_trans(10n, 20n, a, {==}, not_lt(a, 20n, e2)), top, ht, h5, h4), o, or, s)

def vis_3.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +low: U32, +n: Nat, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a, On.Bt{b, low, n}, O, z, ds, Con{3n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(3n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, On.Bt{b, low, n}, O, z, ds, rest, sold):
  match b:
    case Li.P0{}:
      (+i, r) = inv
      +l = {lt_of(n, dry_le(rs, N, q, E, W, lag, a, 1n+Tu.tally(rest, Tu.Of{3n}), low, n, i), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_3(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, low, n, O, z, ds, rest, sold, {==}, l, w, (i, r))
    case Li.P1{+h0}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      wet_3(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(a, 20n), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, Li.P1{h0}, low, n, O, z, ds, rest, sold, {==}, w, i, o, or, s, {==}, {==})
    case Li.P2{+h0, +h1}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      wet_3(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(a, 20n), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, Li.P2{h0, h1}, low, n, O, z, ds, rest, sold, {==}, w, i, o, or, s, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      wet_3(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(a, 20n), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, Li.P3{h0, h1, h2}, low, n, O, z, ds, rest, sold, {==}, w, i, o, or, s, {==}, {==})

def awake_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {nap(I) == n : Nat}, inv: Inv(St{a, I, O, z, ds, Con{3n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (i, r) = inv
  (o, r2) = r
  (or, s) = r2
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  own_3(ds, rest, nap(I), nap(O), or)

def vis_3(I: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{a, I, O, z, ds, Con{3n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(3n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  match I:
    case On.Bt{+b, +low, +n}:
      vis_3.b(b, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, low, n, O, z, ds, rest, sold, awake_3(tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, On.Bt{b, low, n}, O, z, ds, rest, sold, n, {==}, inv), inv)

def put_4(+v: Li.Slid, +sold2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +b: Li.Pos, +low: U32, +n: Nat, +I: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +e: {Se.visit(tm, late, codes, t, 4n, On.work(a, p, tn, I, On.Bt{b, low, n}, z, tail(ds), rest, sold)) == On.work(a, p, tn, I, Se.bt(v), z, 4n <> tail(ds), rest, sold2) : G.Work},
  i: In_b(I, rs, N, q, E, W, lag, a, Tu.tally(rest, Tu.Of{3n})), o: Ou.Out_s(v, ro, R, Tu.tally(rest, Tu.Of{4n})), or: Ord(ds, Con{4n, rest}, nap(I), n), s: {Nat.add(sold2, held(Se.bt(v))) == sum : Nat}) -> Vis(4n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, On.Bt{b, low, n}, z, ds, rest, sold):
  (St{a, I, Se.bt(v), z, 4n <> ds, rest, sold2}, (e, ((i, (Ou.bt_out(v, ro, R, Tu.tally(rest, Tu.Of{4n}), o), (ord_same(4n <> ds, rest, nap(I), n, nap(I), nap(Se.bt(v)), {==}, awake_slid(v, n, w), ord_go(4n, ds, rest, nap(I), n, or)), s))), {==})))

def stay_sum(+v: Li.Slid, +c: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, c) == sum : Nat}) -> {Nat.add(sold, held(Se.bt(v))) == sum : Nat}:
  %Equal.trans(Nat, c, In.left(v), held(Se.bt(v)), e, slid_held(v)) : {Nat.add(sold, _) == sum : Nat}
  s

def pass_sum(+v: Li.Slid, +c: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, c) == sum : Nat}) -> {Nat.add(1n+sold, held(Se.bt(v))) == sum : Nat}:
  %Equal.trans(Nat, A.pred(c), In.left(v), held(Se.bt(v)), e, slid_held(v)) : {1n+Nat.add(sold, _) == sum : Nat}
  %A.add_succ(sold, A.pred(c)) : {_ == sum : Nat}
  %f : {Nat.add(sold, _) == sum : Nat}
  s

def wet_4(c1: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +b: Li.Pos, +low: U32, +n: Nat, +I: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, i: In_b(I, rs, N, q, E, W, lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out(ro, R, 1n+Tu.tally(rest, Tu.Of{4n}), b, low, n), or: Ord(ds, Con{4n, rest}, nap(I), n), +s: {Nat.add(sold, Li.count(b)) == sum : Nat}, +e1: {Li.at_end(b, On.slow()) == c1 : Bool}) -> Vis(4n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, On.Bt{b, low, n}, z, ds, rest, sold):
  match c1:
    case False{}:
      put_4(Li.stay(b, On.slow()), sold, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, b, low, n, I, z, ds, rest, sold, w, Se.stone_stays(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, b, low, n, so, e1),
        i, Ou.out_on(ro, okO, R, Tu.tally(rest, Tu.Of{4n}), b, low, n, o, e1), or, stay_sum(Li.stay(b, On.slow()), Li.count(b), sold, sum, In.stay_left(b, On.slow()), s))
    case True{}:
      put_4(Li.pass(b, On.slow()), 1n+sold, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, b, low, n, I, z, ds, rest, sold, w, Se.stone_goes(tm, late, codes, t, a, p, tn, z, tail(ds), rest, sold, I, b, low, n, so, e1, Ou.second(ro, okO, R, 1n+Tu.tally(rest, Tu.Of{4n}), b, low, n, o)),
        i, Ou.out_pass(ro, okO, R, Tu.tally(rest, Tu.Of{4n}), b, low, n, o, e1), or, pass_sum(Li.pass(b, On.slow()), Li.count(b), sold, sum, In.full_count(b, so), In.pass_left(b, On.slow()), s))

def vis_4.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +low: U32, +n: Nat, +I: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a, I, On.Bt{b, low, n}, z, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(4n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, On.Bt{b, low, n}, z, ds, rest, sold):
  match b:
    case Li.P0{}:
      (i, r) = inv
      (+o, r2) = r
      +l = {lt_of(n, dry_le4(ro, R, 1n+Tu.tally(rest, Tu.Of{4n}), low, n, o), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_4(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, low, n, I, z, ds, rest, sold, {==}, l, w, (i, (o, r2)))
    case Li.P1{+h0}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      wet_4(Li.at_end(Li.P1{h0}, On.slow()), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, Li.P1{h0}, low, n, I, z, ds, rest, sold, {==}, w, i, o, or, s, {==})
    case Li.P2{+h0, +h1}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      wet_4(Li.at_end(Li.P2{h0, h1}, On.slow()), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, Li.P2{h0, h1}, low, n, I, z, ds, rest, sold, {==}, w, i, o, or, s, {==})
    case Li.P3{+h0, +h1, +h2}:
      (i, r) = inv
      (o, r2) = r
      (or, s) = r2
      wet_4(Li.at_end(Li.P3{h0, h1, h2}, On.slow()), tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, Li.P3{h0, h1, h2}, low, n, I, z, ds, rest, sold, {==}, w, i, o, or, s, {==})

def awake_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {nap(O) == n : Nat}, inv: Inv(St{a, I, O, z, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (i, r) = inv
  (o, r2) = r
  (or, s) = r2
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  own_4(ds, rest, nap(I), nap(O), or)

def vis_4(O: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +I: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{a, I, O, z, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(4n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  match O:
    case On.Bt{+b, +low, +n}:
      vis_4.b(b, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, low, n, I, z, ds, rest, sold, awake_4(tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, On.Bt{b, low, n}, z, ds, rest, sold, n, {==}, inv), inv)

# ---- Whichever block is next ----

def not_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a, I, O, z, ds, Con{0n, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Empty:
  (i, r) = inv
  (o, r2) = r
  (or, s) = r2
  (h3, r3) = or
  (h4, r4) = r3
  (h0, r0) = r4
  Or.in_range.at(Tu.tally(ds, Tu.Of{0n}), Tu.tally(rest, Tu.Of{0n}), h0)

def not_7(+k: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a, I, O, z, ds, Con{7n+k, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Empty:
  (i, r) = inv
  (o, r2) = r
  (or, s) = r2
  (h3, r3) = or
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  Or.in_range(7n+k, 7n, ds, rest, hp, A.zero_le(k))

def visits(i: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{a, I, O, z, ds, Con{i, rest}, sold}, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum)) -> Vis(i, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold):
  match i:
    case 0n:
      Empty.absurd(Vis(0n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold), not_0(tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold, inv))
    case 1n:
      vis_1(tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold, inv)
    case 2n:
      vis_2(tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold, inv)
    case 3n:
      vis_3(I, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, O, z, ds, rest, sold, inv)
    case 4n:
      vis_4(O, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, I, z, ds, rest, sold, inv)
    case 5n:
      vis_5(tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold, inv)
    case 6n:
      vis_6(tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold, inv)
    case 7n++k:
      Empty.absurd(Vis(7n+k, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold), not_7(k, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold, inv))

# ---- The loop ----

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{a, I, O, z, ds, todo, sold}:
      todo

def End(+f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +x: St) -> Data:
  Sigma<&2, &2, St, y => M.Both({G.run(f, Se.parts(tm, late, codes), t, work_st(x, p, tn)) == work_st(y, p, tn) : G.Work}, M.Both(Inv(y, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum), {todo_of(y) == Nil{} : +List<Nat>}))>

def onward(+f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +i: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +x: St, +e: {Se.visit(tm, late, codes, t, i, On.work(a, p, tn, I, O, z, tail(ds), rest, sold)) == work_st(x, p, tn) : G.Work}, n: End(f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, x)) -> End(1n+f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, St{a, I, O, z, ds, Con{i, rest}, sold}):
  (+y, r) = n
  (+g, r2) = r
  (y, ((%Equal.sym(G.Work, Se.visit(tm, late, codes, t, i, On.work(a, p, tn, I, O, z, tail(ds), rest, sold)), work_st(x, p, tn), e) : {G.run(f, Se.parts(tm, late, codes), t, _) == work_st(y, p, tn) : G.Work}; g), r2))

def fits(+a: Nat, +b: Nat, +f: Nat, +g: {a == b : Nat}, +l: T.Le(b, f)) -> T.Le(a, f):
  %Equal.sym(Nat, a, b, g) : T.Le(_, f)
  l

def loop.next(+f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), +i: Nat, +a: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, v: Vis(i, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, a, I, O, z, ds, rest, sold), +l: T.Le(Tu.tally(rest, Tu.Each{}), f), go: @+x:St -> Inv(x, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum) -> T.Le(size_of(x), f) -> End(f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, x)) -> End(1n+f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, St{a, I, O, z, ds, Con{i, rest}, sold}):
  (+x, r) = v
  (+e, r2) = r
  (n, g) = r2
  onward(f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, i, a, I, O, z, ds, rest, sold, x, e, go(x, n, fits(size_of(x), Tu.tally(rest, Tu.Each{}), f, g, l)))

# All the visits that are left. f: fuel.
def loop(f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +ht: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), 0n)), x: St, +inv: Inv(x, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum), +l: T.Le(size_of(x), f)) -> End(f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, x):
  match f x:
    case 0n St{+a, +I, +O, +z, +ds, Nil{}, +sold}:
      (St{a, I, O, z, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 0n St{+a, +I, +O, +z, +ds, Con{+i, +rest}, +sold}:
      Empty.absurd(End(0n, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, St{a, I, O, z, ds, Con{i, rest}, sold}), A.false_true(l))
    case 1n++f St{+a, +I, +O, +z, +ds, Nil{}, +sold}:
      (St{a, I, O, z, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 1n++f St{+a, +I, +O, +z, +ds, Con{+i, +rest}, +sold}:
      loop.next(f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, i, a, I, O, z, ds, rest, sold, visits(i, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, a, I, O, z, ds, rest, sold, inv), l, y => m => k => loop(f, tm, late, codes, t, rs, ro, N, q, E, W, lag, R, top, most, p, tn, sum, okI, iI, jI, okO, iO, jO, ee, ht, h5, h4, y, m, k))
