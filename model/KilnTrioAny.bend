import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T
import ./Rate.bend as R
import ./KilnTrioTick.bend as Tk3
import ./KilnTrioLoop.bend as Lp
import ./KilnTrioOven.bend as Kn
import ./KilnPairFeed.bend as Fe
import ./KilnPairOven.bend as Ov1
import ./KilnPairTick.bend as Tk1
import ./KilnTrio.bend as Tr
import ./TwoRuns.bend as Two
import ../Inventory.bend as I
import ./KilnAny.bend as An
import ./KilnClock.bend as K
import ./AnySupply.bend as S
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./GenRecipes.bend as Rs

# The best print known for three kilns, the 6x3 of 18 tiles with a titanium outlet belt, keeps
# up at every rate up to the kilns' 6 metaglass a second, whatever pattern lead and sand come
# in, for every luck, and delivers under both timings (AnyUp of GenUp for the recipe
# metaglass). It never falls more than 40.7 items behind. Written by explore/metaglass/three/any3.py.


def v1_of(u: Tr.U) -> Nat:
  match u:
    case Tr.U{z, order, v1, v2, clock, warm, fault}:
      v1

def v2_of(u: Tr.U) -> Nat:
  match u:
    case Tr.U{z, order, v1, v2, clock, warm, fault}:
      v2

# A tick of the short machine with these arrivals.
def tock(+t: M.Timing, +e: Tr.Gear, +x: S.Haul, +u: Tr.U) -> Tr.Tk:
  Tr.mtick(e, Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x)), u)

# The metaglass in the ticks of w.
def sells(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +u: Tr.U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+x, rest}:
      Nat.add(Tr.msold(tock(t, e, x, u)), sells(rest, t, e, Tr.u_of(tock(t, e, x, u))))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +u: Tr.U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+x, rest}:
      M.Both(T.Le(Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), da), M.Both(T.Le(Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), db), Owes(rest, t, e, ga, da, gb, db, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), Tr.u_of(tock(t, e, x, u)))))

# ---- What waits at the inlets after a tick ----

def v1_mt3(st: Tr.St, +v1: Nat, +v2: Nat, +now: Nat, +fault: Bool) -> {v1_of(Tr.u_of(Tr.mt3(st, v1, v2, now, fault))) == v1 : Nat}:
  match st:
    case Tr.St{z, done, todo, sold, lost}:
      {==}

def v2_mt3(st: Tr.St, +v1: Nat, +v2: Nat, +now: Nat, +fault: Bool) -> {v2_of(Tr.u_of(Tr.mt3(st, v1, v2, now, fault))) == v2 : Nat}:
  match st:
    case Tr.St{z, done, todo, sold, lost}:
      {==}

def v1_mt2(f2: Two.Fd, +ls: U32, +v1: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Tr.Bl, +k1: Tr.Kl, +k2: Tr.Kl, +k3: Tr.Kl, +o1: Tr.Bl, +o2: Tr.Bl, +n10: Nat, +n11: Nat, +e: Tr.Gear, +t: B.Tick, +now: Nat, +fault: Bool) -> {v1_of(Tr.u_of(Tr.mt2(f2, ls, v1, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault))) == v1 : Nat}:
  match f2:
    case Two.Fd{+v2, +q2, +b9, +n9, +todo}:
      v1_mt3(Tr.mrun(56n, e, t, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, bl, Tr.Bl{b9, ls, n9}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}}), v1, v2, now, fault)

def v2_mt2(f2: Two.Fd, +ls: U32, +v1: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Tr.Bl, +k1: Tr.Kl, +k2: Tr.Kl, +k3: Tr.Kl, +o1: Tr.Bl, +o2: Tr.Bl, +n10: Nat, +n11: Nat, +e: Tr.Gear, +t: B.Tick, +now: Nat, +fault: Bool) -> {v2_of(Tr.u_of(Tr.mt2(f2, ls, v1, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault))) == Fe.lev(f2) : Nat}:
  match f2:
    case Two.Fd{+v2, +q2, +b9, +n9, +todo}:
      v2_mt3(Tr.mrun(56n, e, t, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, bl, Tr.Bl{b9, ls, n9}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}}), v1, v2, now, fault)

def v1_mt1(f1: Two.Fd, +ll: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b9: Two.Pos, +lo9: U32, +n9: Nat, +k1: Tr.Kl, +k2: Tr.Kl, +k3: Tr.Kl, +o1: Tr.Bl, +o2: Tr.Bl, +n10: Nat, +n11: Nat, +e: Tr.Gear, +t: B.Tick, +r2: R.Rate, +v2: Nat, +now: Nat, +fault: Bool) -> {v1_of(Tr.u_of(Tr.mt1(f1, ll, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b9, lo9, n9}, k1, k2, k3, o1, o2, n10, n11, e, t, r2, v2, now, fault))) == Fe.lev(f1) : Nat}:
  match f1:
    case Two.Fd{+v1, +q1, +b8, +n8, +todo}:
      v1_mt2(Two.mfill(9n, U32.is_le(M.gap(), lo9), R.num(r2), R.den(r2), v2, b9, n9, todo), lo9, v1, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, ll, n8}, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault)

def all2_of(f1: Two.Fd, +ll: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b9: Two.Pos, +lo9: U32, +n9: Nat, +k1: Tr.Kl, +k2: Tr.Kl, +k3: Tr.Kl, +o1: Tr.Bl, +o2: Tr.Bl, +n10: Nat, +n11: Nat, +e: Tr.Gear, +t: B.Tick, +bb: Bool, +v2: Nat, +now: Nat, +fault: Bool, +gb: Nat, +db: Nat, +ob: Nat, +ok: T.Le(Fe.due_of(v2_of(Tr.u_of(Tr.mt1(f1, ll, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b9, lo9, n9}, k1, k2, k3, o1, o2, n10, n11, e, t, Tk3.rb_(bb), v2, now, fault))), gb, db, bb, ob), db)) -> Tk3.All2(f1, gb, db, bb, ob, v2, b9, lo9, n9):
  match f1:
    case Two.Fd{+v1, +q1, +b8, +n8, +todo}:
      %v2_mt2(Two.mfill(9n, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo), lo9, v1, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, ll, n8}, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault) : T.Le(Fe.due_of(_, gb, db, bb, ob), db)
      ok

# ---- From tick to tick ----

# The state with some ledger.
def Good(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +u: Tr.U) -> Data:
  Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +c3 => Sigma<&2, &2, Nat, +ta => Sigma<&2, &2, Nat, +ka => Sigma<&2, &2, Nat, +tb => Sigma<&2, &2, Nat, +kb => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => Tk3.State(t, m, l, dm, da, db, oa, ob, s0, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, u)>>>>>>>>>>>

def no_fault(u: Tr.U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat, +hy: Tk3.State(t, m, l, dm, da, db, oa, ob, s0, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, u)) -> {Tr.fault_of(u) == False{} : Bool}:
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+ck1, +i_0) = hy
      (+ck2, +i_1) = i_0
      (+ck3, +i_2) = i_1
      (+ca, +i_3) = i_2
      (+cb, +i_4) = i_3
      (+sc, +i_5) = i_4
      (+ss, +i_6) = i_5
      (+la, +i_7) = i_6
      (+lb, +i_8) = i_7
      (+cold, +i_9) = i_8
      (+fa, +i_10) = i_9
      (+ra, +i_11) = i_10
      (+rma, +i_12) = i_11
      (+fb, +i_13) = i_12
      (+rb, +i_14) = i_13
      (+rmb, +i_15) = i_14
      (+debt, +i_16) = i_15
      (+fo, +od) = i_16
      fo

def sold_same(+z: Bool, +sold: Nat, +e: {z == False{} : Bool}) -> {sold == M.deliver(z, sold) : Nat}:
  %Equal.sym(Bool, z, False{}, e) : {sold == M.deliver(_, sold) : Nat}
  {==}

def next_of(r: Tr.Tk, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hy: Tk3.Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, r)) ->
    Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1_of(Tr.u_of(r)), ga, da, ba, oa), Fe.due_of(v2_of(Tr.u_of(r)), gb, db, bb, ob), Nat.add(Tr.msold(r), s0), Tr.u_of(r)):
  match r:
    case Tr.Tk{Tr.U{+z, +order, +v1, +v2, +clock, +warm, +fault}, +sold}:
      (+c1, +g_0) = hy
      (+c2, +g_1) = g_0
      (+c3, +g_2) = g_1
      (+ta, +g_3) = g_2
      (+ka, +g_4) = g_3
      (+tb, +g_5) = g_4
      (+kb, +g_6) = g_5
      (+ec, +g_7) = g_6
      (+es, +g_8) = g_7
      (+gc, +g_9) = g_8
      (+gs, +hz) = g_9
      %sold_same(fault, sold, no_fault(Tr.U{z, order, v1, v2, clock, warm, fault}, t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, hz)) :
        Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(_, s0), Tr.U{z, order, v1, v2, clock, warm, fault})
      hy

def goes(u: Tr.U, +t: M.Timing, +e: Tr.Gear, +hg: Lp.Geared(t, e), +ba: Bool, +bb: Bool, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)),
  +w1: T.Le(Fe.due_of(v1_of(Tr.u_of(Tr.mtick(e, Tk3.rb_(ba), Tk3.rb_(bb), u))), ga, da, ba, oa), da), +w2: T.Le(Fe.due_of(v2_of(Tr.u_of(Tr.mtick(e, Tk3.rb_(ba), Tk3.rb_(bb), u))), gb, db, bb, ob), db), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    Tk3.Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mtick(e, Tk3.rb_(ba), Tk3.rb_(bb), u)):
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+c1, +g_0) = gd
      (+c2, +g_1) = g_0
      (+c3, +g_2) = g_1
      (+ta, +g_3) = g_2
      (+ka, +g_4) = g_3
      (+tb, +g_5) = g_4
      (+kb, +g_6) = g_5
      (+ec, +g_7) = g_6
      (+es, +g_8) = g_7
      (+gc, +g_9) = g_8
      (+gs, +hy) = g_9
      +f1 = {Two.mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order) : Two.Fd}
      +ok1 = {(%v1_mt1(f1, lo8, a1, a2, a3, fl, s1, s2, s3, fs, b9, lo9, n9, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, e, B.tick_of(B.later(clock), warm), Tk3.rb_(bb), v2, B.later(clock), fault) : T.Le(Fe.due_of(_, ga, da, ba, oa), da); w1) : T.Le(Fe.due_of(Fe.lev(f1), ga, da, ba, oa), da)}
      Tk3.tick_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e, hg, hn1, hn2, use1, use2, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, order, v1, v2, clock, warm, fault, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, ok1,
        all2_of(f1, lo8, a1, a2, a3, fl, s1, s2, s3, fs, b9, lo9, n9, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, e, B.tick_of(B.later(clock), warm), bb, v2, B.later(clock), fault, gb, db, ob, w2), hy)

def near_owe(+m: Nat, +dm: Nat, +a: Nat, +b: Nat, +b1: Nat, +le: T.Le(b, b1), +h: Ov1.Owe(m, dm, a, b)) -> T.Le(dm, Nat.mul(m, b1)):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [dm, Nat.mul(m, b1), Nat.mul(m, a), Nat.mul(m, b)], (h, (Two.mul_up(m, b, b1, le), Unit{})), {==})

# ---- For ever ----

# Little metaglass waits in the kilns.
def wait_few_a(+q: Nat, +k: Nat, +mi: Nat, +c: Nat, +le: T.Le(c, 29n), +h: Kn.Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c)) -> T.Le(Nat.mul(30n, mi), 38n):
  match h:
    case Inl{+z}:
      T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.K{38n}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, mi), Nat.mul(3n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, mi), Nat.mul(5n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, mi), Nat.mul(7n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, mi), Nat.mul(9n, k)), 0n)}, (z, Unit{})), {==})
    case Inr{+z}:
      T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.K{38n}}, [T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Times{10n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{9n}}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Times{10n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{9n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, c], (z, (z, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(2n, q)), Nat.mul(10n, k)), Nat.add(c, 9n))}, (le, Unit{})), {==})

def wait_few_b(+q: Nat, +k: Nat, +mi: Nat, +c: Nat, +d: Nat, +lc: T.Le(c, 29n), +ld: T.Le(d, 29n), +h: Kn.Room_b(q, Nat.add(k, Nat.mul(2n, mi)), c, d)) -> T.Le(Nat.mul(30n, mi), 75n):
  match h:
    case Inl{+z}:
      T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Plus{T.Times{26n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{26n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{22n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{22n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{18n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{18n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{14n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{14n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{6n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{6n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(6n, mi), Nat.mul(3n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, mi), Nat.mul(5n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(14n, mi), Nat.mul(7n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(18n, mi), Nat.mul(9n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(22n, mi), Nat.mul(11n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(26n, mi), Nat.mul(13n, k)), 0n)}, (z, (z, Unit{}))), {==})
    case Inr{Inl{+z}}:
      T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{13n}}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{13n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, T.Claim{T.V{3n}, T.K{29n}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, c], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), 45n), Nat.mul(3n, c))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), Nat.add(c, 13n))}, (lc, Unit{})), {==})
    case Inr{Inr{Inl{+z}}}:
      T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{13n}}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{13n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, T.Claim{T.V{3n}, T.K{29n}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, d], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), 45n), Nat.mul(3n, d))}, (ld, (ld, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), Nat.add(d, 13n))}, (ld, Unit{})), {==})
    case Inr{Inr{Inr{(+z, +y)}}}:
      T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{43n}}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{43n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{15n}}, T.Times{3n, T.V{3n}}}, T.Claim{T.V{3n}, T.K{29n}}, T.Claim{T.V{3n}, T.K{29n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{15n}}, T.Times{3n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}], [mi, q, k, c], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), 15n), Nat.mul(3n, c))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), Nat.add(c, 43n))}, (lc, Unit{})), {==})

def near_all(+m: Nat, +dm: Nat, +q: Nat, +ka: Nat, +kb: Nat, +m1: Nat, +m2: Nat, +m3: Nat, +n3: Nat, +n4: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +h3: T.Le(n3, 3n), +h4: T.Le(n4, 3n), +l1: T.Le(c1, 29n), +l2: T.Le(c2, 29n), +l3: T.Le(c3, 29n),
  +rma: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), c1), +rmb: Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3), +debt: Ov1.Owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(n3, n4), Nat.add(m1, Nat.add(m2, m3))))), 927n))) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 1220n))):
  near_owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(n3, n4), Nat.add(m1, Nat.add(m2, m3))))), 927n), Nat.add(Nat.mul(30n, s0), 1220n),
    T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.K{927n}}, T.Plus{T.Times{30n, T.V{0n}}, T.K{1220n}}}, [T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{218n}}, T.Claim{T.Times{30n, T.V{4n}}, T.K{75n}}], [s0, n3, n4, m1, Nat.add(m2, m3)], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{30n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.K{218n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{177n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.Times{30n, T.V{2n}}, T.K{38n}}], [n3, n4, m1], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{177n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{171n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{171n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{165n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{165n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{159n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{159n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{153n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{153n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{147n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{147n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{141n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{141n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{135n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{135n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{129n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{129n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{123n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{123n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{117n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{117n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{111n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{111n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{105n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{105n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{99n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{99n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.K{93n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.K{93n}}, [T.Claim{T.Times{29n, T.V{0n}}, T.K{87n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.K{87n}}, [T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.K{81n}}, [T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.K{75n}}, [T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.K{69n}}, [T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.K{63n}}, [T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.K{57n}}, [T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.K{51n}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.K{45n}}, [T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.K{39n}}, [T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.K{33n}}, [T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.K{27n}}, [T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.K{21n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{15n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{9n}}, [T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3], (h3, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(3n, n3), 9n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(5n, n3), 15n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(7n, n3), 21n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(9n, n3), 27n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(11n, n3), 33n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(13n, n3), 39n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(15n, n3), 45n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(17n, n3), 51n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(19n, n3), 57n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(21n, n3), 63n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(23n, n3), 69n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(25n, n3), 75n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(27n, n3), 81n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.mul(29n, n3), 87n)}, (h3, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), n4), 93n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(3n, n4)), 99n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(5n, n4)), 105n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(7n, n4)), 111n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(9n, n4)), 117n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(11n, n4)), 123n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(13n, n4)), 129n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(15n, n4)), 135n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(17n, n4)), 141n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(19n, n4)), 147n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(21n, n4)), 153n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(23n, n4)), 159n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(25n, n4)), 165n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(27n, n4)), 171n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), Nat.mul(29n, n4)), 177n)}, (h4, (wait_few_a(q, ka, m1, c1, l1, rma), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(30n, n3), Nat.mul(30n, n4)), Nat.mul(30n, m1)), 218n)}, (wait_few_b(q, kb, Nat.add(m2, m3), c2, c3, l2, l3, rmb), Unit{})), {==}), debt)

# So far no more is owed than is delivered, and 1220 ticks of work: 40 metaglass and a part.
def near_done(u: Tr.U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(30n, s0), 1220n))):
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+c1, +g_0) = gd
      (+c2, +g_1) = g_0
      (+c3, +g_2) = g_1
      (+ta, +g_3) = g_2
      (+ka, +g_4) = g_3
      (+tb, +g_5) = g_4
      (+kb, +g_6) = g_5
      (+ec, +g_7) = g_6
      (+es, +g_8) = g_7
      (+gc, +g_9) = g_8
      (+gs, +hy) = g_9
      (+ck1, +i_0) = hy
      (+ck2, +i_1) = i_0
      (+ck3, +i_2) = i_1
      (+ca, +i_3) = i_2
      (+cb, +i_4) = i_3
      (+sc, +i_5) = i_4
      (+ss, +i_6) = i_5
      (+la, +i_7) = i_6
      (+lb, +i_8) = i_7
      (+cold, +i_9) = i_8
      (+fa, +i_10) = i_9
      (+ra, +i_11) = i_10
      (+rma, +i_12) = i_11
      (+fb, +i_13) = i_12
      (+rb, +i_14) = i_13
      (+rmb, +i_15) = i_14
      (+debt, +i_16) = i_15
      (+fo, +od) = i_16
      near_all(m, dm, Tk1.until(B.later(clock)), ka, kb, m1, m2, m3, Two.size(b3), Two.size(b4), s0, c1, c2, c3, Two.size_most(b3), Two.size_most(b4), K.clk_le(t, c1, p1, ck1), K.clk_le(t, c2, p2, ck2), K.clk_le(t, c3, p3, ck3), rma, rmb, debt)

def step_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 1220n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 1220n))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [dm, Nat.mul(l, 1n+n), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 1220n)), l, Nat.mul(l, n), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 1220n))], (A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)), (h, (Two.mul_up(m, Nat.add(Nat.mul(30n, Nat.add(b, Nat.add(a, s0))), 1220n), Nat.add(Nat.mul(30n, Nat.add(Nat.add(a, b), s0)), 1220n), T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.K{1220n}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, T.K{1220n}}}, [], [b, a, s0], Unit{}, {==})), Unit{}))), {==})

# After w what is delivered is behind by no more than 1220 ticks of a kiln's work, whatever comes.
def beh(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +hg: Lp.Geared(t, e), +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +u: Tr.U, +hl: T.Le(l, Nat.mul(3n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)), +ow: Owes(w, t, e, ga, da, gb, db, oa, ob, u), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(w, t, e, u), s0)), 1220n))):
  match w:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.V{2n}}], [dm, Nat.mul(l, 0n), Nat.mul(m, Nat.add(Nat.mul(30n, s0), 1220n))], (A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)), (near_done(u, t, m, l, dm, da, db, oa, ob, s0, gd), Unit{})), {==})
    case Con{+x, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {next_of(tock(t, e, x, u), t, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, goes(u, t, e, hg, An.b1_of(x), An.b2_of(x), m, l, dm, ga, da, gb, db, oa, ob, s0, hl, hn1, hn2, use1, use2, w1, w2, gd)) :
        Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Tr.msold(tock(t, e, x, u)), s0), Tr.u_of(tock(t, e, x, u)))}
      +r = {beh(rest, t, e, hg, m, l, Nat.add(l, dm), ga, da, gb, db, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Tr.msold(tock(t, e, x, u)), s0), Tr.u_of(tock(t, e, x, u)), hl, hn1, hn2, use1, use2, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(sells(rest, t, e, Tr.u_of(tock(t, e, x, u))), Nat.add(Tr.msold(tock(t, e, x, u)), s0))), 1220n)))}
      step_sum(m, l, dm, S.ticks(rest), Tr.msold(tock(t, e, x, u)), sells(rest, t, e, Tr.u_of(tock(t, e, x, u))), s0, r)

# The start.
def store0(+m: Nat, +l: Nat, +p: Nat) -> Tk3.Store(m, l, p, 0n, 0n, 0n, Tr.Pot{0n, 0n, 0n, False{}}, Two.P0{}, M.one(), 0n, 87n):
  (({==}, ({==}, {==})), (A.zero_le(Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, 0n), 0n))), (A.zero_le(Nat.mul(150n, m)), ((Unit{}, (Two.low_one(), Unit{})), (Unit{},
    Inl{T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{150n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{2n}}}], [Nat.mul(l, 1n), m, l], (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}), {==})})))))

def good0(+t: M.Timing, +m: Nat, +l: Nat, +da: Nat, +db: Nat) -> Good(t, m, l, 0n, da, db, 0n, 0n, 0n, Tr.u0()):
  (29n, (29n, (29n, (0n, (0n, (0n, (0n, (0n, (0n, (0n, (0n, (K.clk0(t), (K.clk0(t), (K.clk0(t), ((A.zero_le(da), Inr{{==}}), ((A.zero_le(db), Inr{{==}}), (store0(m, l, da), (store0(m, l, db), (A.zero_le(Nat.add(Nat.mul(m, 0n), 0n)), (A.zero_le(Nat.add(Nat.mul(m, 0n), 0n)), (Inr{{==}}, (Two.far_empty(0n), (Inl{{==}}, (Inl{{==}}, (Lp.far_s_empty(0n), (Inl{{==}}, (Inl{{==}}, (Two.mul_up(m, 87n, 927n, {==}), ({==}, (({==}, {==}), (({==}, {==}), (({==}, {==}), (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, ({==}, ({==}, {==}))))))))))))))))))))))))))))))))))))))

# The kilns' lists hold their own outlet belt, whatever the luck.
def nth_drop(cs: +List<Nat>, n: Nat, +x: +List<Nat>, +h: M.Yes(Kn.has0(cs))) -> Either<&2, &2, M.Yes(Kn.has0(Tr.cons_n(Tr.nth_n(cs, n), x))), M.Yes(Kn.has0(Tr.drop_n(cs, n)))>:
  match cs n:
    case Nil{} +n:
      Two.is_clash(Either<&2, &2, M.Yes(Kn.has0(Tr.cons_n(None{}, x))), M.Yes(Kn.has0(Nil{}))>, h)
    case Con{0n, Nil{}} n:
      Inl{{==}}
    case Con{1n+a, Nil{}} n:
      Two.is_clash(Either<&2, &2, M.Yes(Kn.has0(Tr.cons_n(Some{1n+a}, x))), M.Yes(Kn.has0(Nil{}))>, h)
    case Con{0n, Con{b, r}} 0n:
      Inl{{==}}
    case Con{1n+a, Con{b, r}} 0n:
      Inr{h}
    case Con{0n, Con{b, r}} 1n+n:
      Inr{{==}}
    case Con{1n+a, Con{+b, +r}} 1n+(+n):
      nth_drop(Con{b, r}, n, x, h)

def skip0(w: Maybe<&2, Nat>, +x: +List<Nat>, +h: M.Yes(Kn.has0(x))) -> M.Yes(Kn.has0(Tr.cons_n(w, x))):
  match w:
    case None{}:
      h
    case Some{0n}:
      {==}
    case Some{1n+a}:
      h

def perm0.at(+w: Maybe<&2, Nat>, +x: +List<Nat>, +d: Bool, +h: Either<&2, &2, M.Yes(Kn.has0(Tr.cons_n(w, x))), M.Yes(d)>, +i: Either<&2, &2, M.No(d), M.Yes(Kn.has0(x))>) -> M.Yes(Kn.has0(Tr.cons_n(w, x))):
  match h i:
    case Inl{a} i:
      a
    case Inr{+a} Inl{+b}:
      Two.is_clash(M.Yes(Kn.has0(Tr.cons_n(w, x))), Equal.trans(Bool, False{}, d, True{}, Equal.sym(Bool, d, False{}, b), a))
    case Inr{+a} Inr{+b}:
      skip0(w, x, b)

def held0(b: Bool, +cs: +List<Nat>, +e: {Kn.has0(cs) == b : Bool}) -> Either<&2, &2, M.No(Kn.has0(cs)), M.Yes(Kn.has0(cs))>:
  match b:
    case True{}:
      Inr{e}
    case False{}:
      Inl{e}

def perm_or.at(+cs: +List<Nat>, +h: Either<&2, &2, M.No(Kn.has0(cs)), M.Yes(Kn.has0(cs))>, +c: Nat, +r: +List<Nat>, +i: Either<&2, &2, M.No(Kn.has0(Tr.drop_n(cs, c))), M.Yes(Kn.has0(Tr.perm(r, Tr.drop_n(cs, c))))>) ->
    Either<&2, &2, M.No(Kn.has0(cs)), M.Yes(Kn.has0(Tr.cons_n(Tr.nth_n(cs, c), Tr.perm(r, Tr.drop_n(cs, c)))))>:
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{perm0.at(Tr.nth_n(cs, c), Tr.perm(r, Tr.drop_n(cs, c)), Kn.has0(Tr.drop_n(cs, c)), nth_drop(cs, c, Tr.perm(r, Tr.drop_n(cs, c)), a), i)}

def perm_or(codes: +List<Nat>, +cs: +List<Nat>) -> Either<&2, &2, M.No(Kn.has0(cs)), M.Yes(Kn.has0(Tr.perm(codes, cs)))>:
  match codes:
    case Nil{}:
      held0(Kn.has0(cs), cs, {==})
    case Con{+c, +r}:
      perm_or.at(cs, held0(Kn.has0(cs), cs, {==}), c, r, perm_or(r, Tr.drop_n(cs, c)))

def perm0.end(+cs: +List<Nat>, +x: +List<Nat>, +h: M.Yes(Kn.has0(cs)), +i: Either<&2, &2, M.No(Kn.has0(cs)), M.Yes(Kn.has0(x))>) -> M.Yes(Kn.has0(x)):
  match i:
    case Inl{+b}:
      Two.is_clash(M.Yes(Kn.has0(x)), Equal.trans(Bool, False{}, Kn.has0(cs), True{}, Equal.sym(Bool, Kn.has0(cs), False{}, b), h))
    case Inr{b}:
      b

def perm0(+codes: +List<Nat>, +cs: +List<Nat>, +h: M.Yes(Kn.has0(cs))) -> M.Yes(Kn.has0(Tr.perm(codes, cs))):
  perm0.end(cs, Tr.perm(codes, cs), h, perm_or(codes, cs))

def geared(t: M.Timing, l: B.Luck) -> Lp.Geared(t, Tr.gear(t, l)):
  match t l:
    case M.Float{} B.Luck{+o, u}:
      ({==}, ({==}, (perm0(B.row_at(o, 0n), [1n, 0n, 2n, 3n], {==}), (perm0(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n], {==}), perm0(B.row_at(o, 2n), [1n, 0n, 2n], {==})))))
    case M.Nominal{} B.Luck{+o, u}:
      ({==}, ({==}, (perm0(B.row_at(o, 0n), [1n, 0n, 2n, 3n], {==}), (perm0(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n], {==}), perm0(B.row_at(o, 2n), [1n, 0n, 2n], {==})))))

# ---- The model and the short machine, with arrivals ----

def plant_of(+e: Tr.Gear, +q1: R.Rate, +q2: R.Rate) -> G.Plant:
  G.Plant{Tr.parts(e), Tr.feeds2(q1, q2), 0n}

def run_of(+t: M.Timing, +e: Tr.Gear, +x: S.Haul, +u: Tr.U) -> Tr.Run:
  Tr.Run{Tr.Env{e, Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))}, u}

def after_eq(+t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +u: Tr.U) -> {L.after(plant_of(e, q1, q2), x, Tr.state(u)) == Tr.state(Tr.u_of(tock(t, e, x, u))) : G.State}:
  %Equal.sym(G.Live, G.step(Tr.emb(run_of(t, e, x, u))), Tr.emb(Tr.mstep(run_of(t, e, x, u))), Tr.step_eq(run_of(t, e, x, u))) : {L.live_state(_) == Tr.state(Tr.u_of(tock(t, e, x, u))) : G.State}
  {==}

def gain_sil(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +u: Tr.U) -> {L.gained(~G.report, w, plant_of(e, q1, q2), Tr.state(u)) == sells(w, t, e, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      %Equal.sym(G.State, L.after(plant_of(e, q1, q2), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), after_eq(t, e, q1, q2, x, u)) :
        {Nat.add(G.report(Tr.emb(run_of(t, e, x, u))), L.gained(~G.report, rest, plant_of(e, q1, q2), _)) == sells(Con{x, rest}, t, e, u) : Nat}
      %Equal.sym(Nat, L.gained(~G.report, rest, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))), sells(rest, t, e, Tr.u_of(tock(t, e, x, u))), gain_sil(rest, t, e, q1, q2, Tr.u_of(tock(t, e, x, u)))) :
        {Nat.add(G.report(Tr.emb(run_of(t, e, x, u))), _) == sells(Con{x, rest}, t, e, u) : Nat}
      %Equal.sym(Nat, G.report(Tr.emb(run_of(t, e, x, u))), Tr.msold(tock(t, e, x, u)), Tr.glass_eq(run_of(t, e, x, u))) :
        {Nat.add(_, sells(rest, t, e, Tr.u_of(tock(t, e, x, u)))) == sells(Con{x, rest}, t, e, u) : Nat}
      {==}

# ---- The guarantee on the short machine ----

def look1(x: S.Haul, u: Tr.U) -> {L.look(0n, x, Tr.state(u)) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(u))} : S.Seen}:
  match x:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match u:
            case Tr.U{z, order, v1, v2, clock, warm, fault}:
              {==}
        case Con{b, r}:
          match u:
            case Tr.U{z, order, v1, v2, clock, warm, fault}:
              {==}

def log1(+t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +rest: +List<S.Haul>, +u: Tr.U) -> {L.seen(Con{x, rest}, 0n, plant_of(e, q1, q2), Tr.state(u)) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 0n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(e, q1, q2), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), after_eq(t, e, q1, q2, x, u)) : {L.look(0n, x, _) <> L.seen(rest, 0n, plant_of(e, q1, q2), _) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 0n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(0n, x, Tr.state(Tr.u_of(tock(t, e, x, u)))), S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))}, look1(x, Tr.u_of(tock(t, e, x, u)))) : {_ <> L.seen(rest, 0n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 0n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
  {==}

def look2(x: S.Haul, u: Tr.U) -> {L.look(1n, x, Tr.state(u)) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(u))} : S.Seen}:
  match x:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match u:
            case Tr.U{z, order, v1, v2, clock, warm, fault}:
              {==}
        case Con{b, Nil{}}:
          match u:
            case Tr.U{z, order, v1, v2, clock, warm, fault}:
              {==}
        case Con{b, Con{b2, r}}:
          match u:
            case Tr.U{z, order, v1, v2, clock, warm, fault}:
              {==}

def log2(+t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +rest: +List<S.Haul>, +u: Tr.U) -> {L.seen(Con{x, rest}, 1n, plant_of(e, q1, q2), Tr.state(u)) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 1n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(e, q1, q2), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), after_eq(t, e, q1, q2, x, u)) : {L.look(1n, x, _) <> L.seen(rest, 1n, plant_of(e, q1, q2), _) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 1n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(1n, x, Tr.state(Tr.u_of(tock(t, e, x, u)))), S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))}, look2(x, Tr.u_of(tock(t, e, x, u)))) : {_ <> L.seen(rest, 1n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 1n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
  {==}

def owes_of(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +u: Tr.U, +e_1: M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{ga, da}, oa)), +e_2: M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{gb, db}, ob))) -> Owes(w, t, e, ga, da, gb, db, oa, ob, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      +d1 = {(%log1(t, e, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{ga, da}, oa)); e_1) : M.Yes(Nat.is_le(Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), da) && S.settles(L.seen(rest, 0n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa)))}
      +d2 = {(%log2(t, e, q1, q2, x, rest, u) : M.Yes(S.settles(_, R.Rate{gb, db}, ob)); e_2) : M.Yes(Nat.is_le(Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), db) && S.settles(L.seen(rest, 1n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob)))}
      (M.left(Nat.is_le(Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), da), S.settles(L.seen(rest, 0n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa)), d1), (M.left(Nat.is_le(Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), db), S.settles(L.seen(rest, 1n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob)), d2), owes_of(rest, t, e, q1, q2, ga, da, gb, db, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), Tr.u_of(tock(t, e, x, u)), M.right(Nat.is_le(Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), da), S.settles(L.seen(rest, 0n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa)), d1), M.right(Nat.is_le(Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), db), S.settles(L.seen(rest, 1n, plant_of(e, q1, q2), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob)), d2))))

def owes_fair(+w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +u: Tr.U, fair: L.Fair([R.Rate{ga, da}, R.Rate{gb, db}], w, plant_of(e, q1, q2), Tr.state(u))) -> Owes(w, t, e, ga, da, gb, db, 0n, 0n, u):
  +ev = {An.both_settle(S.settles(L.seen(w, 0n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{ga, da}, 0n), S.settles(L.seen(w, 1n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{gb, db}, 0n), R.Rate{ga, da}, R.Rate{gb, db}, w, plant_of(e, q1, q2), Tr.state(u), {==}, {==}, fair) : M.Both(M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{gb, db}, 0n)))}
  owes_of(w, t, e, q1, q2, ga, da, gb, db, 0n, 0n, u, T.first(M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{gb, db}, 0n)), ev), T.second(M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2), Tr.state(u)), R.Rate{gb, db}, 0n)), ev))

# ---- The claim ----

def sixty_two(+p: Nat) -> T.Le(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p)):
  T.lin(T.Claim{T.V{0n}, T.Times{60n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Times{30n, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}}], [Nat.mul(Nat.mul(2n, 1n+p), 30n), p], (Two.same_l(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(30n, Nat.mul(2n, 1n+p)), Two.swap_mul(Nat.mul(2n, 1n+p), 30n)), Unit{}), {==})

# m = 2 (1 + p) and l = a: at a / (1 + p) metaglass a second a tick asks for l / m ticks of a kiln's work.
def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(a, n)), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, Nat.add(s, 0n)), 1220n)))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(Nat.mul(2n, 1n+p), 1220n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(Nat.mul(2n, 1n+p), 1220n)))
  +h2 = {(%A.add_zero(s) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, _), 1220n))); h) : T.Le(Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 1220n)))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Nat.mul(a, n), Nat.mul(Nat.mul(60n, 1n+p), s), Nat.mul(Nat.mul(2n, 1n+p), 1220n), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(a, n), Nat.mul(Nat.mul(2n, 1n+p), 1220n), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 1220n)), Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s))], (h2, (Two.same_l(Nat.mul(Nat.mul(2n, 1n+p), Nat.add(Nat.mul(30n, s), 1220n)), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(2n, 1n+p), 1220n)), Two.split_mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s), 1220n)), (A.le_of_eq(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s), Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), A.mul_assoc(Nat.mul(2n, 1n+p), 30n, s))), Unit{}))), {==}) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), 1220n), Nat.mul(Nat.mul(Nat.mul(2n, 1n+p), 30n), s)))}, (A.mul_le_mul_r(Nat.mul(Nat.mul(2n, 1n+p), 30n), Nat.mul(60n, 1n+p), s, sixty_two(p)), Unit{})), {==})

def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{6n, 0n})) -> T.Le(a, Nat.mul(3n, Nat.mul(2n, 1n+p))):
  +h = {(%A.mul_one(a) : T.Le(_, Nat.mul(6n, 1n+p)); le) : T.Le(a, Nat.mul(6n, 1n+p))}
  T.lin(T.Claim{T.V{0n}, T.Times{3n, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Times{6n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p], (h, Unit{}), {==})

# An inlet brings at most 11 items a second, less than one a tick.
def low_rate(+n: Nat, +d: Nat, +h: R.Le(R.Rate{n, d}, R.Rate{11n, 0n})) -> T.Le(n, An.sixty(d)):
  +h1 = {(%A.mul_one(n) : T.Le(_, Nat.mul(11n, 1n+d)); h) : T.Le(n, Nat.mul(11n, 1n+d))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{59n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Times{11n, T.Plus{T.K{1n}, T.V{1n}}}}], [n, d], (h1, Unit{}), {==})

def sup_two(+a: Nat, +p: Nat, +n: Nat, +d: Nat, +h: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{n, d})) -> T.Le(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n)):
  A.le_trans(Nat.mul(a, 1n+An.sixty(d)), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), An.sup_one(a, p, n, d, h),
    A.le_of_eq(Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Equal.sym(Nat, Nat.mul(Nat.mul(30n, Nat.mul(2n, 1n+p)), n), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), n)), A.mul_assoc(30n, Nat.mul(2n, 1n+p), n))))

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs.at(+w: +List<S.Haul>, +t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{6n, 0n}), +ow: Owes(w, t, Tr.gear(t, l), en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, Tr.u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~G.report, w, plant_of(Tr.gear(t, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), Tr.state(Tr.u0())))), Nat.mul(Nat.mul(2n, 1n+p), 1220n))):
  %Equal.sym(Nat, L.gained(~G.report, w, plant_of(Tr.gear(t, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), Tr.state(Tr.u0())), sells(w, t, Tr.gear(t, l), Tr.u0()), gain_sil(w, t, Tr.gear(t, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), Tr.u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(Nat.mul(2n, 1n+p), 1220n)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, sells(w, t, Tr.gear(t, l), Tr.u0()))), Nat.mul(Nat.mul(2n, 1n+p), 1220n)), end_K(a, p, S.ticks(w), sells(w, t, Tr.gear(t, l), Tr.u0()),
    beh(w, t, Tr.gear(t, l), geared(t, l), Nat.mul(2n, 1n+p), a, 0n, en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, 0n, Tr.u0(), rate_fits(a, p, le), low_rate(en, ed, tc), low_rate(fn, fd, ts), sup_two(a, p, en, ed, hc), sup_two(a, p, fn, fd, hs), ow, good0(t, Nat.mul(2n, 1n+p), a, An.sixty(ed), An.sixty(fd)))))

# The kilns' two numbers are the ones of KilnClock.
def run_same(t: M.Timing, +l: B.Luck, +q1: R.Rate, +q2: R.Rate) -> {Tr.emb(Tr.run0(t, l, q1, q2)) == Tr.emb(Tr.Run{Tr.Env{Tr.gear(t, l), R.per_tick(q1), R.per_tick(q2)}, Tr.u0()}) : G.Live}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

def runs(+t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{6n, 0n})) -> L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), G.init(G.Job{Rs.metaglass(), Tr.three_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), t, l})):
  %Equal.sym(G.Live, G.init(G.Job{Rs.metaglass(), Tr.three_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), t, l}), Tr.emb(Tr.run0(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Tr.init_eq(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), _)
  %Equal.sym(G.Live, Tr.emb(Tr.run0(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Tr.emb(Tr.Run{Tr.Env{Tr.gear(t, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, Tr.u0()}), run_same(t, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), _)
  (Nat.mul(Nat.mul(2n, 1n+p), 1220n), +w => fair => runs.at(w, t, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le,
    owes_fair(w, t, Tr.gear(t, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, An.sixty(ed), fn, An.sixty(fd), Tr.u0(), fair)))

# The 6x3 with three kilns: 18 tiles, cost 382.
def trio() -> U.Print:
  U.Print{18n, 382n, Tr.three_fed(R.Rate{6n, 0n}, R.Rate{6n, 0n})}

def Meets(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(trio())), rs, Rs.metaglass(), r, G.tiles_of(U.base_of(trio())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.metaglass(), r, 1n, L.asked(L.supplied(U.base_of(trio()), gs)), U.begin(Rs.metaglass(), trio(), rs, M.Nominal{}, l), U.begin(Rs.metaglass(), trio(), rs, M.Float{}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{6n, 0n}), +h: Meets([x, y], r), +g: Meets([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+g1, +g2) = g
      (+hc, +tc) = g1
      (+g3, +g4) = g2
      (+hs, +ts) = g3
      (runs(M.Nominal{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), runs(M.Float{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{6n, 0n}), +h: Meets(rs, r), +g: Meets(gs, r)) -> Held(rs, gs, r, l):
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

# The 6x3 with three kilns keeps up at any rate up to 6 metaglass a second, for every
# arrival pattern of lead and sand that keeps the guarantee and every luck, and it
# delivers under both timings.
law trio_any:
  U.AnyUp(Rs.metaglass(), trio(), R.Rate{6n, 0n})

def trio_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
