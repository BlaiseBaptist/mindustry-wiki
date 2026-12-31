import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T
import ./Rate.bend as R
import ./KilnPairTick.bend as Tk1
import ./KilnPairFeed.bend as Fe
import ./KilnPairOven.bend as Ov1
import ./KilnPair.bend as Pair
import ./TwoRuns.bend as Two
import ../Inventory.bend as I
import ./KilnAny.bend as An
import ./KilnClock.bend as K
import ./AnySupply.bend as S
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U

# The best print known for two kilns, the 2x6 of 12 tiles and cost 257, keeps up at every
# rate up to the kilns' 4 metaglass a second, whatever pattern lead and sand come in, for
# every luck, and delivers under both timings (AnyUp of GenUp for the recipe metaglass).
# It never falls more than 26.9 items behind. Written by explore/metaglass/two/any.py
# after KilnAny.bend.


def v1_of(u: Two.U) -> Nat:
  match u:
    case Two.U{z, order, v1, v2, clock, warm, fault}:
      v1

def v2_of(u: Two.U) -> Nat:
  match u:
    case Two.U{z, order, v1, v2, clock, warm, fault}:
      v2

# A tick of the short machine with these arrivals.
def tock(+t: M.Timing, +e1: Bool, +e2: Bool, +x: S.Haul, +u: Two.U) -> Two.Tk:
  Pair.mtick(K.gain_of(t), K.full_of(t), e1, e2, Tk1.rb(An.b1_of(x)), Tk1.rb(An.b2_of(x)), u)

# The metaglass in the ticks of w.
def sells(w: +List<S.Haul>, +t: M.Timing, +e1: Bool, +e2: Bool, +u: Two.U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+x, rest}:
      Nat.add(Two.msold(tock(t, e1, e2, x, u)), sells(rest, t, e1, e2, Two.u_of(tock(t, e1, e2, x, u))))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, +t: M.Timing, +e1: Bool, +e2: Bool, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +u: Two.U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+x, rest}:
      M.Both(T.Le(Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), da), M.Both(T.Le(Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), db), Owes(rest, t, e1, e2, ga, da, gb, db, Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), Two.u_of(tock(t, e1, e2, x, u)))))

# ---- What waits at the inlets after a tick ----

def v1_mt3(st: Two.St, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +now: Nat, +fault: Bool) -> {v1_of(Two.u_of(Two.mt3(st, v1, v2, q1, q2, now, fault))) == v1 : Nat}:
  match st:
    case Two.St{z, done, todo, sold, lost}:
      {==}

def v2_mt3(st: Two.St, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +now: Nat, +fault: Bool) -> {v2_of(Two.u_of(Two.mt3(st, v1, v2, q1, q2, now, fault))) == v2 : Nat}:
  match st:
    case Two.St{z, done, todo, sold, lost}:
      {==}

def v1_mt2(f2: Two.Fd, +v1: Nat, +q1: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +now: Nat, +fault: Bool) -> {v1_of(Two.u_of(Pair.mt2(f2, v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault))) == v1 : Nat}:
  match f2:
    case Two.Fd{+v2, +q2, +bs, +ns, +todo}:
      v1_mt3(Pair.mrun(44n, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), v1, v2, q1, q2, now, fault)

def v2_mt2(f2: Two.Fd, +v1: Nat, +q1: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +now: Nat, +fault: Bool) -> {v2_of(Two.u_of(Pair.mt2(f2, v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault))) == Fe.lev(f2) : Nat}:
  match f2:
    case Two.Fd{+v2, +q2, +bs, +ns, +todo}:
      v2_mt3(Pair.mrun(44n, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), v1, v2, q1, q2, now, fault)

def v1_mt1(f1: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r2: R.Rate, +v2: Nat, +t: B.Tick, +now: Nat, +fault: Bool) -> {v1_of(Two.u_of(Pair.mt1(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault))) == Fe.lev(f1) : Nat}:
  match f1:
    case Two.Fd{+v1, +q1, +bc, +nc, +todo}:
      v1_mt2(Two.mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault)

def all2_of(f1: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +bb: Bool, +v2: Nat, +t: B.Tick, +now: Nat, +fault: Bool, +gb: Nat, +db: Nat, +ob: Nat, +ok: T.Le(Fe.due_of(v2_of(Two.u_of(Pair.mt1(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, Tk1.rb(bb), v2, t, now, fault))), gb, db, bb, ob), db)) -> Tk1.All2(f1, gb, db, bb, ob, v2, bs, ls, ns):
  match f1:
    case Two.Fd{+v1, +q1, +bc, +nc, +todo}:
      %v2_mt2(Two.mfill(7n, U32.is_le(M.gap(), ls), M.ones(bb), 1n, v2, bs, ns, todo), v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault) : T.Le(Fe.due_of(_, gb, db, bb, ob), db)
      ok

# ---- From tick to tick ----

# The state with some ledger.
def Good(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +u: Two.U) -> Data:
  Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +tt => Sigma<&2, &2, Nat, +k => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => Tk1.State(t, m, l, dm, da, db, oa, ob, s0, c1, c2, tt, k, ec, es, gc, gs, u)>>>>>>>>

def no_fault(u: Two.U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +tt: Nat, +k: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat, +hy: Tk1.State(t, m, l, dm, da, db, oa, ob, s0, c1, c2, tt, k, ec, es, gc, gs, u)) -> {Two.fault_of(u) == False{} : Bool}:
  match u:
    case Two.U{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+ck1, +i_0) = hy
      (+ck2, +i_1) = i_0
      (+ca, +i_2) = i_1
      (+cb, +i_3) = i_2
      (+sc, +i_4) = i_3
      (+ss, +i_5) = i_4
      (+la, +i_6) = i_5
      (+lb, +i_7) = i_6
      (+cold, +i_8) = i_7
      (+far, +i_9) = i_8
      (+reach, +i_10) = i_9
      (+k8, +i_11) = i_10
      (+room, +i_12) = i_11
      (+debt, +i_13) = i_12
      (+fo, +od) = i_13
      fo

def sold_same(+z: Bool, +sold: Nat, +e: {z == False{} : Bool}) -> {sold == M.deliver(z, sold) : Nat}:
  %Equal.sym(Bool, z, False{}, e) : {sold == M.deliver(_, sold) : Nat}
  {==}

def next_of(r: Two.Tk, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hy: Tk1.Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, r)) ->
    Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1_of(Two.u_of(r)), ga, da, ba, oa), Fe.due_of(v2_of(Two.u_of(r)), gb, db, bb, ob), Nat.add(Two.msold(r), s0), Two.u_of(r)):
  match r:
    case Two.Tk{Two.U{+z, +order, +v1, +v2, +clock, +warm, +fault}, +sold, x1, x2}:
      (+c1, +g_0) = hy
      (+c2, +g_1) = g_0
      (+tt, +g_2) = g_1
      (+k, +g_3) = g_2
      (+ec, +g_4) = g_3
      (+es, +g_5) = g_4
      (+gc, +g_6) = g_5
      (+gs, +hz) = g_6
      %sold_same(fault, sold, no_fault(Two.U{z, order, v1, v2, clock, warm, fault}, t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), c1, c2, tt, k, ec, es, gc, gs, hz)) :
        Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(_, s0), Two.U{z, order, v1, v2, clock, warm, fault})
      hy

def goes(u: Two.U, +t: M.Timing, +e1: Bool, +e2: Bool, +ba: Bool, +bb: Bool, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(2n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)),
  +w1: T.Le(Fe.due_of(v1_of(Two.u_of(Pair.mtick(K.gain_of(t), K.full_of(t), e1, e2, Tk1.rb(ba), Tk1.rb(bb), u))), ga, da, ba, oa), da), +w2: T.Le(Fe.due_of(v2_of(Two.u_of(Pair.mtick(K.gain_of(t), K.full_of(t), e1, e2, Tk1.rb(ba), Tk1.rb(bb), u))), gb, db, bb, ob), db), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    Tk1.Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Pair.mtick(K.gain_of(t), K.full_of(t), e1, e2, Tk1.rb(ba), Tk1.rb(bb), u)):
  match u:
    case Two.U{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+c1, +g_0) = gd
      (+c2, +g_1) = g_0
      (+tt, +g_2) = g_1
      (+k, +g_3) = g_2
      (+ec, +g_4) = g_3
      (+es, +g_5) = g_4
      (+gc, +g_6) = g_5
      (+gs, +hy) = g_6
      +f1 = {Two.mfill(6n, U32.is_le(M.gap(), lc), M.ones(ba), 1n, v1, bc, nc, order) : Two.Fd}
      +ok1 = {(%v1_mt1(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, Tk1.rb(bb), v2, B.tick_of(B.later(clock), warm), B.later(clock), fault) : T.Le(Fe.due_of(_, ga, da, ba, oa), da); w1) : T.Le(Fe.due_of(Fe.lev(f1), ga, da, ba, oa), da)}
      Tk1.tick_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e1, e2, hn1, hn2, use1, use2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, order, v1, v2, clock, warm, fault, c1, c2, tt, k, ec, es, gc, gs, ok1,
        all2_of(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, K.gain_of(t), K.full_of(t), e1, e2, bb, v2, B.tick_of(B.later(clock), warm), B.later(clock), fault, gb, db, ob, w2), hy)

def near_owe(+m: Nat, +dm: Nat, +a: Nat, +b: Nat, +b1: Nat, +le: T.Le(b, b1), +h: Ov1.Owe(m, dm, a, b)) -> T.Le(dm, Nat.mul(m, b1)):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [dm, Nat.mul(m, b1), Nat.mul(m, a), Nat.mul(m, b)], (h, (Two.mul_up(m, b, b1, le), Unit{})), {==})

# ---- For ever ----

def near_room(+m: Nat, +dm: Nat, +mm: Nat, +q: Nat, +k: Nat, +s0: Nat, +n: Nat, +c: Nat, +n3: T.Le(n, 3n), +debt: Ov1.Debt(m, dm, 599n, mm, Nat.add(s0, n), c), h: Tk1.Room1(m, dm, mm, q, k, Nat.add(s0, n))) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 807n))):
  match h:
    case Inl{+z}:
      near_owe(m, dm, c, Nat.add(Nat.mul(30n, Nat.add(Nat.add(s0, n), mm)), 599n), Nat.add(Nat.mul(30n, s0), 807n), T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.K{599n}}, T.Plus{T.Times{30n, T.V{0n}}, T.K{807n}}}, [T.Claim{T.Plus{T.Times{30n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{90n}}, T.Claim{T.V{2n}, T.K{0n}}], [s0, n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.K{90n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.K{90n}}, [T.Claim{T.Times{29n, T.V{0n}}, T.K{87n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{0n}}], [n, mm], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.K{87n}}, [T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, [T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, [T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, [T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, [T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, [T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, [T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, [T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, [T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, [T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], (n3, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(3n, n), 9n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(5n, n), 15n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(7n, n), 21n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(9n, n), 27n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(11n, n), 33n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(13n, n), 39n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(15n, n), 45n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(17n, n), 51n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(19n, n), 57n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(21n, n), 63n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(23n, n), 69n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(25n, n), 75n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(27n, n), 81n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(29n, n), 87n)}, (n3, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), mm), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(3n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(5n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(7n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(9n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(11n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(13n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(15n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(17n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(19n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(21n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(23n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(25n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(27n, mm)), 90n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n), Nat.mul(29n, mm)), 90n)}, (z, Unit{})), {==}), debt)
    case Inr{+z}:
      near_owe(m, dm, Nat.mul(2n, 1n+Ov1.far_off(q, k)), Nat.add(Nat.mul(30n, Nat.add(s0, n)), 717n), Nat.add(Nat.mul(30n, s0), 807n), T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{717n}}, T.Plus{T.Times{30n, T.V{0n}}, T.K{807n}}}, [T.Claim{T.Times{29n, T.V{1n}}, T.K{87n}}, T.Claim{T.V{1n}, T.K{3n}}], [s0, n], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.K{87n}}, [T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, [T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, [T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, [T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, [T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, [T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, [T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, [T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, [T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, [T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n], (n3, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(3n, n), 9n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(5n, n), 15n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(7n, n), 21n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(9n, n), 27n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(11n, n), 33n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(13n, n), 39n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(15n, n), 45n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(17n, n), 51n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(19n, n), 57n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(21n, n), 63n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(23n, n), 69n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(25n, n), 75n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(27n, n), 81n)}, (n3, (n3, Unit{}))), {==}) : T.Le(Nat.mul(29n, n), 87n)}, (n3, Unit{})), {==}), z)

# So far no more is owed than is delivered, and 807 ticks of work: 26 metaglass and a part.
def near_done(u: Two.U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 807n))):
  match u:
    case Two.U{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+c1, +g_0) = gd
      (+c2, +g_1) = g_0
      (+tt, +g_2) = g_1
      (+k, +g_3) = g_2
      (+ec, +g_4) = g_3
      (+es, +g_5) = g_4
      (+gc, +g_6) = g_5
      (+gs, +hy) = g_6
      (+ck1, +i_0) = hy
      (+ck2, +i_1) = i_0
      (+ca, +i_2) = i_1
      (+cb, +i_3) = i_2
      (+sc, +i_4) = i_3
      (+ss, +i_5) = i_4
      (+la, +i_6) = i_5
      (+lb, +i_7) = i_6
      (+cold, +i_8) = i_7
      (+far, +i_9) = i_8
      (+reach, +i_10) = i_9
      (+k8, +i_11) = i_10
      (+room, +i_12) = i_11
      (+debt, +i_13) = i_12
      (+fo, +od) = i_13
      near_room(m, dm, Nat.add(m1, m2), Tk1.until(B.later(clock)), k, s0, Two.size(bo), Nat.add(c1, c2), Two.size_most(bo), debt, room)

def step_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 807n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 807n))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [dm, Nat.mul(l, 1n+n), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 807n)), l, Nat.mul(l, n), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 807n))], (A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)), (h, (Two.mul_up(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 807n), Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 807n), T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.K{807n}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, T.K{807n}}}, [], [b, a, s0], Unit{}, {==})), Unit{}))), {==})

# After w what is delivered is behind by no more than 807 ticks of a kiln's work, whatever comes.
def beh(w: +List<S.Haul>, +t: M.Timing, +e1: Bool, +e2: Bool, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +u: Two.U, +hl: T.Le(l, Nat.mul(2n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)), +ow: Owes(w, t, e1, e2, ga, da, gb, db, oa, ob, u), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(w, t, e1, e2, u), s0)), 807n))):
  match w:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.V{2n}}], [dm, Nat.mul(l, 0n), Nat.mul(m, Nat.add(Nat.mul(30n, s0), 807n))], (A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)), (near_done(u, t, m, l, dm, da, db, oa, ob, s0, gd), Unit{})), {==})
    case Con{+x, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {next_of(tock(t, e1, e2, x, u), t, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, goes(u, t, e1, e2, An.b1_of(x), An.b2_of(x), m, l, dm, ga, da, gb, db, oa, ob, s0, hl, hn1, hn2, use1, use2, w1, w2, gd)) :
        Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Two.msold(tock(t, e1, e2, x, u)), s0), Two.u_of(tock(t, e1, e2, x, u)))}
      +r = {beh(rest, t, e1, e2, m, l, Nat.add(l, dm), ga, da, gb, db, Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Two.msold(tock(t, e1, e2, x, u)), s0), Two.u_of(tock(t, e1, e2, x, u)), hl, hn1, hn2, use1, use2, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(rest, t, e1, e2, Two.u_of(tock(t, e1, e2, x, u))), Nat.add(Two.msold(tock(t, e1, e2, x, u)), s0))), 807n)))}
      step_sum(m, l, dm, S.ticks(rest), Two.msold(tock(t, e1, e2, x, u)), sells(rest, t, e1, e2, Two.u_of(tock(t, e1, e2, x, u))), s0, r)

# The start.
def store0(+m: Nat, +l: Nat, +p: Nat) -> Tk1.Store(m, l, p, 0n, 0n, 0n, Two.Sk{0n, 0n, False{}}, Two.P0{}, M.one(), 0n, 58n):
  (({==}, {==}), (A.zero_le(Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, 0n), 0n))), (A.zero_le(Nat.mul(150n, m)), ((Unit{}, (Two.low_one(), Unit{})), (Unit{},
    Inl{T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{150n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{2n}}}], [Nat.mul(l, 1n), m, l], (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}), {==})})))))

def good0(+t: M.Timing, +m: Nat, +l: Nat, +da: Nat, +db: Nat) -> Good(t, m, l, 0n, da, db, 0n, 0n, 0n, Two.u0()):
  (29n, (29n, (0n, (0n, (0n, (0n, (0n, (0n, (K.clk0(t), (K.clk0(t), ((A.zero_le(da), Inr{{==}}), ((A.zero_le(db), Inr{{==}}), (store0(m, l, da), (store0(m, l, db), (A.zero_le(Nat.add(Nat.mul(m, 0n), 0n)), (A.zero_le(Nat.add(Nat.mul(m, 0n), 0n)), (Inr{{==}}, ((0n, ((Unit{}, Two.low_one_o()), {==})), (Inl{{==}}, ({==}, (Inl{{==}}, (Two.mul_up(m, 58n, 599n, {==}), ({==}, (({==}, {==}), (({==}, {==}), (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, ({==}, ({==}, {==}))))))))))))))))))))))))))))))

# ---- The model and the short machine, with arrivals ----

def plant_of(+g: U32, +fu: U32, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate) -> G.Plant:
  G.Plant{Pair.parts(g, fu, e1, e2), Pair.feeds2(q1, q2), 0n}

def run_of(+t: M.Timing, +e1: Bool, +e2: Bool, +x: S.Haul, +u: Two.U) -> Two.Run:
  Two.Run{Two.Env{K.gain_of(t), K.full_of(t), e1, e2, Tk1.rb(An.b1_of(x)), Tk1.rb(An.b2_of(x))}, u}

def after_eq(+t: M.Timing, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +u: Two.U) -> {L.after(plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), x, Pair.state(u)) == Pair.state(Two.u_of(tock(t, e1, e2, x, u))) : G.State}:
  %Equal.sym(G.Live, G.step(Pair.emb(run_of(t, e1, e2, x, u))), Pair.emb(Pair.mstep(run_of(t, e1, e2, x, u))), Pair.step_eq(run_of(t, e1, e2, x, u))) : {L.live_state(_) == Pair.state(Two.u_of(tock(t, e1, e2, x, u))) : G.State}
  {==}

def gain_sil(w: +List<S.Haul>, +t: M.Timing, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate, +u: Two.U) -> {L.gained(~G.report, w, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)) == sells(w, t, e1, e2, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      %Equal.sym(G.State, L.after(plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), x, Pair.state(u)), Pair.state(Two.u_of(tock(t, e1, e2, x, u))), after_eq(t, e1, e2, q1, q2, x, u)) :
        {Nat.add(G.report(Pair.emb(run_of(t, e1, e2, x, u))), L.gained(~G.report, rest, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), _)) == sells(Con{x, rest}, t, e1, e2, u) : Nat}
      %Equal.sym(Nat, L.gained(~G.report, rest, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), sells(rest, t, e1, e2, Two.u_of(tock(t, e1, e2, x, u))), gain_sil(rest, t, e1, e2, q1, q2, Two.u_of(tock(t, e1, e2, x, u)))) :
        {Nat.add(G.report(Pair.emb(run_of(t, e1, e2, x, u))), _) == sells(Con{x, rest}, t, e1, e2, u) : Nat}
      %Equal.sym(Nat, G.report(Pair.emb(run_of(t, e1, e2, x, u))), Two.msold(tock(t, e1, e2, x, u)), Pair.glass_eq(run_of(t, e1, e2, x, u))) :
        {Nat.add(_, sells(rest, t, e1, e2, Two.u_of(tock(t, e1, e2, x, u)))) == sells(Con{x, rest}, t, e1, e2, u) : Nat}
      {==}

# ---- The guarantee on the short machine ----

def look1(x: S.Haul, u: Two.U) -> {L.look(0n, x, Pair.state(u)) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(u))} : S.Seen}:
  match x:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match u:
            case Two.U{z, order, v1, v2, clock, warm, fault}:
              {==}
        case Con{b, r}:
          match u:
            case Two.U{z, order, v1, v2, clock, warm, fault}:
              {==}

def log1(+t: M.Timing, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +rest: +List<S.Haul>, +u: Two.U) -> {L.seen(Con{x, rest}, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Two.u_of(tock(t, e1, e2, x, u))))} <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), x, Pair.state(u)), Pair.state(Two.u_of(tock(t, e1, e2, x, u))), after_eq(t, e1, e2, q1, q2, x, u)) : {L.look(0n, x, _) <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), _) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Two.u_of(tock(t, e1, e2, x, u))))} <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(0n, x, Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Two.u_of(tock(t, e1, e2, x, u))))}, look1(x, Two.u_of(tock(t, e1, e2, x, u)))) : {_ <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Two.u_of(tock(t, e1, e2, x, u))))} <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) : +List<S.Seen>}
  {==}

def look2(x: S.Haul, u: Two.U) -> {L.look(1n, x, Pair.state(u)) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(u))} : S.Seen}:
  match x:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match u:
            case Two.U{z, order, v1, v2, clock, warm, fault}:
              {==}
        case Con{b, Nil{}}:
          match u:
            case Two.U{z, order, v1, v2, clock, warm, fault}:
              {==}
        case Con{b, Con{b2, r}}:
          match u:
            case Two.U{z, order, v1, v2, clock, warm, fault}:
              {==}

def log2(+t: M.Timing, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +rest: +List<S.Haul>, +u: Two.U) -> {L.seen(Con{x, rest}, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Two.u_of(tock(t, e1, e2, x, u))))} <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), x, Pair.state(u)), Pair.state(Two.u_of(tock(t, e1, e2, x, u))), after_eq(t, e1, e2, q1, q2, x, u)) : {L.look(1n, x, _) <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), _) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Two.u_of(tock(t, e1, e2, x, u))))} <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(1n, x, Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Two.u_of(tock(t, e1, e2, x, u))))}, look2(x, Two.u_of(tock(t, e1, e2, x, u)))) : {_ <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Two.u_of(tock(t, e1, e2, x, u))))} <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))) : +List<S.Seen>}
  {==}

def owes_of(w: +List<S.Haul>, +t: M.Timing, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +u: Two.U, +e_1: M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{ga, da}, oa)), +e_2: M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{gb, db}, ob))) -> Owes(w, t, e1, e2, ga, da, gb, db, oa, ob, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      +d1 = {(%log1(t, e1, e2, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{ga, da}, oa)); e_1) : M.Yes(Nat.is_le(Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), da) && S.settles(L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa)))}
      +d2 = {(%log2(t, e1, e2, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{gb, db}, ob)); e_2) : M.Yes(Nat.is_le(Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), db) && S.settles(L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob)))}
      (M.left(Nat.is_le(Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), da), S.settles(L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa)), d1), (M.left(Nat.is_le(Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), db), S.settles(L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob)), d2), owes_of(rest, t, e1, e2, q1, q2, ga, da, gb, db, Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), Two.u_of(tock(t, e1, e2, x, u)), M.right(Nat.is_le(Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa), da), S.settles(L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Two.u_of(tock(t, e1, e2, x, u))), ga, da, An.b1_of(x), oa)), d1), M.right(Nat.is_le(Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob), db), S.settles(L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(Two.u_of(tock(t, e1, e2, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Two.u_of(tock(t, e1, e2, x, u))), gb, db, An.b2_of(x), ob)), d2))))

def owes_fair(+w: +List<S.Haul>, +t: M.Timing, +e1: Bool, +e2: Bool, +q1: R.Rate, +q2: R.Rate, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +u: Two.U, fair: L.Fair([R.Rate{ga, da}, R.Rate{gb, db}], w, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u))) -> Owes(w, t, e1, e2, ga, da, gb, db, 0n, 0n, u):
  +e = {An.both_settle(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{ga, da}, 0n), S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{gb, db}, 0n), R.Rate{ga, da}, R.Rate{gb, db}, w, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u), {==}, {==}, fair) : M.Both(M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{gb, db}, 0n)))}
  owes_of(w, t, e1, e2, q1, q2, ga, da, gb, db, 0n, 0n, u, T.first(M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{gb, db}, 0n)), e), T.second(M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), e1, e2, q1, q2), Pair.state(u)), R.Rate{gb, db}, 0n)), e))

# ---- The claim ----

def sixty_two(+p: Nat) -> T.Le(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p)):
  T.lin(T.Claim{T.V{0n}, T.Times{60n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Times{30n, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}}], [Nat.mul(Nat.mul(2n, 1n+p), 30n), p], (Two.same_l(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(30n, Nat.mul(2n, 1n+p)), Two.swap_mul(Nat.mul(2n, 1n+p), 30n)), Unit{}), {==})

# m = 2 (1 + p) and l = a: at a / (1 + p) metaglass a second a tick asks for l / m ticks of a kiln's work.
def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(a, n)), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, Nat.add(s, 0n)), 807n)))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(Nat.mul(2n, 1n+p), 807n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(Nat.mul(2n, 1n+p), 807n)))
  +h2 = {(%A.add_zero(s) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, _), 807n))); h) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 807n)))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(a, n), Nat.mul(Nat.mul(60n, 1n+p), s), Nat.mul(Nat.mul(2n, 1n+p), 807n), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), 807n), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 807n)), Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s))], (h2, (Two.same_l(Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 807n)), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(2n, 1n+p), 807n)), Two.split_mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s), 807n)), (A.le_of_eq(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), A.mul_assoc(Nat.mul(2n, 1n+p), 30n, s))), Unit{}))), {==}) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), 807n), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s)))}, (A.mul_le_mul_r(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p), s, sixty_two(p)), Unit{})), {==})

def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) -> T.Le(a, Nat.mul(2n, Nat.mul(2n, 1n+p))):
  +h = {(%A.mul_one(a) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(a, Nat.mul(4n, 1n+p))}
  T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Times{4n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], (h, Unit{}), {==})

# An inlet brings at most 11 items a second, less than one a tick.
def low_rate(+n: Nat, +d: Nat, +h: R.Le(R.Rate{n, d}, R.Rate{11n, 0n})) -> T.Le(n, An.sixty(d)):
  +h1 = {(%A.mul_one(n) : T.Le(_, Nat.mul(11n, 1n+d)); h) : T.Le(n, Nat.mul(11n, 1n+d))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{59n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Times{11n, T.Plus{T.K{1n}, T.V{1n}}}}], [n, d], (h1, Unit{}), {==})

def sup_two(+a: Nat, +p: Nat, +n: Nat, +d: Nat, +h: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{n, d})) -> T.Le(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n)):
  A.le_trans(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), An.sup_one(a, p, n, d, h),
    A.le_of_eq(Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Equal.sym(Nat, Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), A.mul_assoc(30n, Nat.mul(2n, 1n+p), n))))

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs.at(+w: +List<S.Haul>, +t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n}), +ow: Owes(w, t, Two.turn1(l), Two.turn2(l), en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, Two.u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~G.report, w, plant_of(K.gain_of(t), K.full_of(t), Two.turn1(l), Two.turn2(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), Pair.state(Two.u0())))), Nat.mul(Nat.mul(2n, 1n+p), 807n))):
  %Equal.sym(Nat, L.gained(~G.report, w, plant_of(K.gain_of(t), K.full_of(t), Two.turn1(l), Two.turn2(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), Pair.state(Two.u0())), sells(w, t, Two.turn1(l), Two.turn2(l), Two.u0()), gain_sil(w, t, Two.turn1(l), Two.turn2(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), Two.u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(Nat.mul(2n, 1n+p), 807n)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, sells(w, t, Two.turn1(l), Two.turn2(l), Two.u0()))), Nat.mul(Nat.mul(2n, 1n+p), 807n)), end_K(a, p, S.ticks(w), sells(w, t, Two.turn1(l), Two.turn2(l), Two.u0()),
    beh(w, t, Two.turn1(l), Two.turn2(l), Nat.mul(2n, 1n+p), a, 0n, en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, 0n, Two.u0(), rate_fits(a, p, le), low_rate(en, ed, tc), low_rate(fn, fd, ts), sup_two(a, p, en, ed, hc), sup_two(a, p, fn, fd, hs), ow, good0(t, Nat.mul(2n, 1n+p), a, An.sixty(ed), An.sixty(fd)))))

# The kilns' two numbers are the ones of KilnClock.
def run_same(t: M.Timing, +l: B.Luck, +q1: R.Rate, +q2: R.Rate) -> {Pair.emb(Pair.run0(t, l, q1, q2)) == Pair.emb(Two.Run{Two.Env{K.gain_of(t), K.full_of(t), Two.turn1(l), Two.turn2(l), R.per_tick(q1), R.per_tick(q2)}, Two.u0()}) : G.Live}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def runs(+t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) -> L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), G.init(G.Job{Rs.metaglass(), Pair.two_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), t, l})):
  %Equal.sym(G.Live, G.init(G.Job{Rs.metaglass(), Pair.two_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), t, l}), Pair.emb(Pair.run0(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Pair.init_eq(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), _)
  %Equal.sym(G.Live, Pair.emb(Pair.run0(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Pair.emb(Two.Run{Two.Env{K.gain_of(t), K.full_of(t), Two.turn1(l), Two.turn2(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, Two.u0()}), run_same(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), _)
  (Nat.mul(Nat.mul(2n, 1n+p), 807n), +w => fair => runs.at(w, t, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le,
    owes_fair(w, t, Two.turn1(l), Two.turn2(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, An.sixty(ed), fn, An.sixty(fd), Two.u0(), fair)))

# The 2x6 with two kilns: 12 tiles, cost 257.
def pair() -> U.Print:
  U.Print{12n, 257n, Pair.two_fed(R.Rate{4n, 0n}, R.Rate{4n, 0n})}

def Meets(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(pair())), rs, Rs.metaglass(), r, G.tiles_of(U.base_of(pair())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.metaglass(), r, 1n, L.asked(L.supplied(U.base_of(pair()), gs)), U.begin(Rs.metaglass(), pair(), rs, M.Nominal{}, l), U.begin(Rs.metaglass(), pair(), rs, M.Float{}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), +h: Meets([x, y], r), +g: Meets([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+g1, +g2) = g
      (+hc, +tc) = g1
      (+g3, +g4) = g2
      (+hs, +ts) = g3
      (runs(M.Nominal{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), runs(M.Float{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), +h: Meets(rs, r), +g: Meets(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{}:
      An.no_way(Held(Nil{}, gs, r, l), h)
    case Con{x, Nil{}}:
      (+h1, +h2) = h
      An.no_way(Held([x], gs, r, l), h2)
    case Con{x, Con{y, Con{z, more}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      An.no_way(Held(Con{x, Con{y, Con{z, more}}}, gs, r, l), h4)
    case Con{x, Con{y, Nil{}}}:
      match gs:
        case Nil{}:
          An.no_way(Held([x, y], Nil{}, r, l), g)
        case Con{v, Nil{}}:
          (+g1, +g2) = g
          An.no_way(Held([x, y], [v], r, l), g2)
        case Con{v, Con{w, Con{z, more}}}:
          (+g1, +g2) = g
          (+g3, +g4) = g2
          An.no_way(Held([x, y], Con{v, Con{w, Con{z, more}}}, r, l), g4)
        case Con{v, Con{w, Nil{}}}:
          held2(r, x, y, v, w, l, le, h, g)

# The 2x6 with two kilns keeps up at any rate up to 4 metaglass a second, for every
# arrival pattern of lead and sand that keeps the guarantee and every luck, and it
# delivers under both timings.
law pair_any:
  U.AnyUp(Rs.metaglass(), pair(), R.Rate{4n, 0n})

def pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
