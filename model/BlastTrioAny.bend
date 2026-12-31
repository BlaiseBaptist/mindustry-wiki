import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T
import ./Rate.bend as R
import ./BlastTrioTick.bend as Tk3
import ./BlastTrioLoop.bend as Lp
import ./BlastTrioOven.bend as Kn
import ./BlastPairFeed.bend as Fe
import ./BlastPairOven.bend as Ov1
import ./BlastPairTick.bend as Tk1
import ./BlastTrio.bend as Tr
import ./TwoRuns.bend as Two
import ../Inventory.bend as I
import ./BlastPairAny.bend as An
import ./BlastClock.bend as K
import ./AnySupply.bend as S
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./GenRecipes.bend as Rs

# The best print known for three mixers, the 6x3 of 18 tiles with a titanium outlet belt, cost 176, keeps up at every
# rate up to the mixers' 2.25 blast compound a second, whatever pattern spore pods and pyratite come in, for
# every luck: under Nominal timing it delivers, under Float the mixers do the work for it (AnyUp of GenUp for the recipe blast compound).
# It never falls more than 49 items, or 2240 ticks of work, behind. Written by explore/blast/three/any3.py.


def p1_of(u: Tr.U) -> U32:
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      p1

def p2_of(u: Tr.U) -> U32:
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      p2

def p3_of(u: Tr.U) -> U32:
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      p3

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

# The blast compound in the ticks of w.
def sells(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +u: Tr.U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+x, rest}:
      Nat.add(Tr.msold(tock(t, e, x, u)), sells(rest, t, e, Tr.u_of(tock(t, e, x, u))))

# The mixers' ticks of work in the ticks of w, as the law counts them.
def toils(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +u: Tr.U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+x, rest}:
      Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(tock(t, e, x, u))), 10n), toils(rest, t, e, Tr.u_of(tock(t, e, x, u))))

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

# The state with some ledger. W: the work so far, as the law counts it.
def Good(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +u: Tr.U) -> Data:
  Sigma<&2, &2, Nat, +wk => M.Both(An.Pays(t, wk, W), Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +c3 => Sigma<&2, &2, Nat, +ta => Sigma<&2, &2, Nat, +ka => Sigma<&2, &2, Nat, +tb => Sigma<&2, &2, Nat, +kb => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => Sigma<&2, &2, Nat, +ov => Tk3.State(t, m, l, dm, da, db, oa, ob, s0, wk, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, ov, u)>>>>>>>>>>>>)>

def pays_sum(+w1: Nat, +w2: Nat, +w3: Nat, +wk: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +W: Nat, +h1: T.Le(w1, x1), +h2: T.Le(w2, x2), +h3: T.Le(w3, x3), +hw: T.Le(wk, W)) -> T.Le(Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(Nat.add(x1, Nat.add(x2, Nat.add(x3, 0n))), W)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.K{0n}}}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Claim{T.V{3n}, T.V{7n}}], [w1, w2, w3, wk, x1, x2, x3, W], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{2n}, T.V{5n}}], [w1, w2, w3, x1, x2, x3], (h1, (h2, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(w1, w2), w3), Nat.add(Nat.add(x1, x2), x3))}, (hw, Unit{})), {==})

def pays_three(+w1: Nat, +w2: Nat, +w3: Nat, +a1: U32, +a2: U32, +a3: U32, +b1: U32, +b2: U32, +b3: U32, +wk: Nat, +W: Nat, +hw: M.Both(Ov1.Did(M.Float{}, w1, a1, b1), M.Both(Ov1.Did(M.Float{}, w2, a2, b2), Ov1.Did(M.Float{}, w3, a3, b3))), +hp: T.Le(wk, W)) -> T.Le(Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(Nat.add(M.ones(U32.is_eq(b1, L.paced(13421773, 1073741824, a1))), Nat.add(M.ones(U32.is_eq(b2, L.paced(13421773, 1073741824, a2))), Nat.add(M.ones(U32.is_eq(b3, L.paced(13421773, 1073741824, a3))), 0n))), W)):
  (+d1, +d23) = hw
  (+d2, +d3) = d23
  pays_sum(w1, w2, w3, wk, M.ones(U32.is_eq(b1, L.paced(13421773, 1073741824, a1))), M.ones(U32.is_eq(b2, L.paced(13421773, 1073741824, a2))), M.ones(U32.is_eq(b3, L.paced(13421773, 1073741824, a3))), W, An.did_counts(w1, a1, b1, d1), An.did_counts(w2, a2, b2, d2), An.did_counts(w3, a3, b3, d3), hp)

def pays_on(t: M.Timing, u: Tr.U, z: Tr.Z, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +w1: Nat, +w2: Nat, +w3: Nat, +wk: Nat, +W: Nat, +nf: {fault == False{} : Bool}, hw: Tk3.Worked(t, p1_of(u), p2_of(u), p3_of(u), w1, w2, w3, z), hp: An.Pays(t, wk, W)) ->
    An.Pays(t, Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(L.between(Tr.state(u), Tr.state(Tr.U{z, order, v1, v2, clock, warm, fault}), 10n), W)):
  match t:
    case M.Nominal{}:
      Unit{}
    case M.Float{}:
      match u z:
        case Tr.U{Tr.Z{Tr.Pot{+y_a1, +y_a2, +y_a3, +y_fl}, Tr.Pot{+y_s1, +y_s2, +y_s3, +y_fs}, Tr.Bl{+y_b8, +y_lo8, +y_n8}, Tr.Bl{+y_b9, +y_lo9, +y_n9}, Tr.Kl{+y_m1, +y_p1, +y_t1}, Tr.Kl{+y_m2, +y_p2, +y_t2}, Tr.Kl{+y_m3, +y_p3, +y_t3}, Tr.Bl{+y_b3, +y_lo3, +y_n3}, Tr.Bl{+y_b4, +y_lo4, +y_n4}, +y_n10, +y_n11}, +y_order, +y_v1, +y_v2, +y_clock, +y_warm, +y_fault} Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}:
          %Equal.sym(Bool, fault, False{}, nf) : T.Le(Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), Nat.add(M.deliver(_, Nat.add(M.ones(U32.is_eq(p1, L.paced(13421773, 1073741824, y_p1))), Nat.add(M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, y_p2))), Nat.add(M.ones(U32.is_eq(p3, L.paced(13421773, 1073741824, y_p3))), 0n)))), W))
          pays_three(w1, w2, w3, y_p1, y_p2, y_p3, p1, p2, p3, wk, W, hw, hp)

def no_fault(u: Tr.U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +wk: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat, +ov: Nat, +hy: Tk3.State(t, m, l, dm, da, db, oa, ob, s0, wk, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, ov, u)) -> {Tr.fault_of(u) == False{} : Bool}:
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
      (+oo, +i_17) = i_16
      (+tot, +i_18) = i_17
      (+fo, +od) = i_18
      fo

# A tick, with the work before it.
def Moved(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +W: Nat, +p01: U32, +p02: U32, +p03: U32, +r: Tr.Tk) -> Data:
  Sigma<&2, &2, Nat, +wk => M.Both(An.Pays(t, wk, W), Tk3.Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, p01, p02, p03, r))>

def next_of(r: Tr.Tk, +u: Tr.U, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +W: Nat, +hm: Moved(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, W, p1_of(u), p2_of(u), p3_of(u), r)) ->
    Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1_of(Tr.u_of(r)), ga, da, ba, oa), Fe.due_of(v2_of(Tr.u_of(r)), gb, db, bb, ob), Nat.add(Tr.msold(r), s0), Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(r)), 10n), W), Tr.u_of(r)):
  match r:
    case Tr.Tk{Tr.U{+z, +order, +v1, +v2, +clock, +warm, +fault}, +sold}:
      (+wk, +hp0) = hm
      (+hp, +hy) = hp0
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
      (+gs, +g_10) = g_9
      (+ov, +h_1) = g_10
      (+w1, +h_2) = h_1
      (+w2, +h_3) = h_2
      (+w3, +h_4) = h_3
      (+hw, +hz) = h_4
      %An.sold_same(fault, sold, no_fault(Tr.U{z, order, v1, v2, clock, warm, fault}, t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, ov, hz)) :
        Good(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(_, s0), Nat.add(L.between(Tr.state(u), Tr.state(Tr.U{z, order, v1, v2, clock, warm, fault}), 10n), W), Tr.U{z, order, v1, v2, clock, warm, fault})
      (Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), (pays_on(t, u, z, order, v1, v2, clock, warm, fault, w1, w2, w3, wk, W,
        no_fault(Tr.U{z, order, v1, v2, clock, warm, fault}, t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add(Nat.add(w1, Nat.add(w2, w3)), wk), c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, ov, hz), hw, hp), (c1, (c2, (c3, (ta, (ka, (tb, (kb, (ec, (es, (gc, (gs, (ov, hz))))))))))))))

def goes(u: Tr.U, +t: M.Timing, +e: Tr.Gear, +hg: Lp.Geared(t, e), +ba: Bool, +bb: Bool, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)),
  +w1: T.Le(Fe.due_of(v1_of(Tr.u_of(Tr.mtick(e, Tk3.rb_(ba), Tk3.rb_(bb), u))), ga, da, ba, oa), da), +w2: T.Le(Fe.due_of(v2_of(Tr.u_of(Tr.mtick(e, Tk3.rb_(ba), Tk3.rb_(bb), u))), gb, db, bb, ob), db), +gd: Good(t, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    Moved(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, W, p1_of(u), p2_of(u), p3_of(u), Tr.mtick(e, Tk3.rb_(ba), Tk3.rb_(bb), u)):
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+wk, +g_a) = gd
      (+hp, +g_b) = g_a
      (+c1, +g_0) = g_b
      (+c2, +g_1) = g_0
      (+c3, +g_2) = g_1
      (+ta, +g_3) = g_2
      (+ka, +g_4) = g_3
      (+tb, +g_5) = g_4
      (+kb, +g_6) = g_5
      (+ec, +g_7) = g_6
      (+es, +g_8) = g_7
      (+gc, +g_9) = g_8
      (+gs, +g_10) = g_9
      (+ov, +hy) = g_10
      +f1 = {Two.mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order) : Two.Fd}
      +ok1 = {(%v1_mt1(f1, lo8, a1, a2, a3, fl, s1, s2, s3, fs, b9, lo9, n9, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, e, B.tick_of(B.later(clock), warm), Tk3.rb_(bb), v2, B.later(clock), fault) : T.Le(Fe.due_of(_, ga, da, ba, oa), da); w1) : T.Le(Fe.due_of(Fe.lev(f1), ga, da, ba, oa), da)}
      (wk, (hp, Tk3.tick_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, hl, e, hg, hn1, hn2, use1, use2, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, order, v1, v2, clock, warm, fault, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, ov, ok1,
        all2_of(f1, lo8, a1, a2, a3, fl, s1, s2, s3, fs, b9, lo9, n9, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, e, B.tick_of(B.later(clock), warm), bb, v2, B.later(clock), fault, gb, db, ob, w2), hy)))

def near_owe(+m: Nat, +dm: Nat, +a: Nat, +b: Nat, +b1: Nat, +le: T.Le(b, b1), +h: Ov1.Owe(m, dm, a, b)) -> T.Le(dm, Nat.mul(m, b1)):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [dm, Nat.mul(m, b1), Nat.mul(m, a), Nat.mul(m, b)], (h, (Two.mul_up(m, b, b1, le), Unit{})), {==})

# ---- For ever ----

# Little blast compound waits in the mixers.
def wait_few_a(+q: Nat, +k: Nat, +mi: Nat, +c: Nat, +le: T.Le(c, 79n), +h: Kn.Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c)) -> T.Le(Nat.mul(80n, mi), 414n):
  match h:
    case Inl{+z}:
      T.lin(T.Claim{T.Times{80n, T.V{0n}}, T.K{414n}}, [T.Claim{T.Plus{T.Times{75n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{75n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{69n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{69n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{63n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{63n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{57n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{57n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{51n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{51n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{45n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{45n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{39n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{39n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{33n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{27n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{21n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{15n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{9n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(9n, mi), Nat.mul(3n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(15n, mi), Nat.mul(5n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(21n, mi), Nat.mul(7n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(27n, mi), Nat.mul(9n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(33n, mi), Nat.mul(11n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(39n, mi), Nat.mul(13n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(45n, mi), Nat.mul(15n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(51n, mi), Nat.mul(17n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(57n, mi), Nat.mul(19n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(63n, mi), Nat.mul(21n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(69n, mi), Nat.mul(23n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(75n, mi), Nat.mul(25n, k)), 0n)}, (z, (z, Unit{}))), {==})
    case Inr{+z}:
      T.lin(T.Claim{T.Times{80n, T.V{0n}}, T.K{414n}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{335n}}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{335n}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{177n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{177n}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{19n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{19n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{75n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{50n}}, T.Times{5n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{75n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{50n}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{45n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{30n}}, T.Times{3n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{45n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{30n}}, T.Times{3n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{3n}}], [mi, q, k, c], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(45n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), 30n), Nat.mul(3n, c))}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(75n, mi), Nat.mul(5n, q)), Nat.mul(25n, k)), 50n), Nat.mul(5n, c))}, (z, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(90n, mi), Nat.mul(6n, q)), Nat.mul(30n, k)), Nat.add(Nat.mul(5n, c), 19n))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(90n, mi), Nat.mul(6n, q)), Nat.mul(30n, k)), Nat.add(Nat.mul(3n, c), 177n))}, (le, (le, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(90n, mi), Nat.mul(6n, q)), Nat.mul(30n, k)), Nat.add(c, 335n))}, (le, Unit{})), {==})

def wait_few_b(+q: Nat, +k: Nat, +mi: Nat, +c: Nat, +d: Nat, +lc: T.Le(c, 79n), +ld: T.Le(d, 79n), +h: Kn.Room_b(q, Nat.add(k, Nat.mul(2n, mi)), c, d)) -> T.Le(Nat.mul(80n, mi), 592n):
  match h:
    case Inl{+z}:
      T.lin(T.Claim{T.Times{80n, T.V{0n}}, T.K{592n}}, [T.Claim{T.Plus{T.Times{78n, T.V{0n}}, T.Times{39n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{78n, T.V{0n}}, T.Times{39n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{74n, T.V{0n}}, T.Times{37n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{74n, T.V{0n}}, T.Times{37n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{70n, T.V{0n}}, T.Times{35n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{70n, T.V{0n}}, T.Times{35n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{66n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{66n, T.V{0n}}, T.Times{33n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{62n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{62n, T.V{0n}}, T.Times{31n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{58n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{58n, T.V{0n}}, T.Times{29n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{54n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{54n, T.V{0n}}, T.Times{27n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{50n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{50n, T.V{0n}}, T.Times{25n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{46n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{46n, T.V{0n}}, T.Times{23n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{42n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{42n, T.V{0n}}, T.Times{21n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{38n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{38n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{34n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{34n, T.V{0n}}, T.Times{17n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{15n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{26n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{26n, T.V{0n}}, T.Times{13n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{22n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{22n, T.V{0n}}, T.Times{11n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{18n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{18n, T.V{0n}}, T.Times{9n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{14n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{14n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{6n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], ({T.lin(T.Claim{T.Plus{T.Times{6n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.K{0n}}, [T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.V{0n}}}, T.K{0n}}], [mi, k], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(6n, mi), Nat.mul(3n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, mi), Nat.mul(5n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(14n, mi), Nat.mul(7n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(18n, mi), Nat.mul(9n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(22n, mi), Nat.mul(11n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(26n, mi), Nat.mul(13n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, mi), Nat.mul(15n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(34n, mi), Nat.mul(17n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(38n, mi), Nat.mul(19n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(42n, mi), Nat.mul(21n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(46n, mi), Nat.mul(23n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(50n, mi), Nat.mul(25n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(54n, mi), Nat.mul(27n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(58n, mi), Nat.mul(29n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(62n, mi), Nat.mul(31n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(66n, mi), Nat.mul(33n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(70n, mi), Nat.mul(35n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(74n, mi), Nat.mul(37n, k)), 0n)}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(78n, mi), Nat.mul(39n, k)), 0n)}, (z, Unit{})), {==})
    case Inr{Inl{+z}}:
      T.lin(T.Claim{T.Times{80n, T.V{0n}}, T.K{592n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{433n}}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{433n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{275n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{275n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{117n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{117n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.K{41n}}, T.Times{7n, T.V{3n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.K{41n}}, T.Times{7n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{35n, T.V{2n}}}, T.K{105n}}, T.Times{7n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{35n, T.V{2n}}}, T.K{105n}}, T.Times{7n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{75n}}, T.Times{5n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{75n}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, c], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), 45n), Nat.mul(3n, c))}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(50n, mi), Nat.mul(5n, q)), Nat.mul(25n, k)), 75n), Nat.mul(5n, c))}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(70n, mi), Nat.mul(7n, q)), Nat.mul(35n, k)), 105n), Nat.mul(7n, c))}, (z, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), 41n), Nat.mul(7n, c))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(Nat.mul(5n, c), 117n))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(Nat.mul(3n, c), 275n))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(c, 433n))}, (lc, Unit{})), {==})
    case Inr{Inr{Inl{+z}}}:
      T.lin(T.Claim{T.Times{80n, T.V{0n}}, T.K{592n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{433n}}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{433n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{275n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{275n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{117n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{117n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.K{41n}}, T.Times{7n, T.V{3n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.K{41n}}, T.Times{7n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{35n, T.V{2n}}}, T.K{105n}}, T.Times{7n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{35n, T.V{2n}}}, T.K{105n}}, T.Times{7n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{75n}}, T.Times{5n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{75n}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, d], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{45n}}, T.Times{3n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{15n}}, T.V{3n}}], [mi, q, k, d], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), 45n), Nat.mul(3n, d))}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(50n, mi), Nat.mul(5n, q)), Nat.mul(25n, k)), 75n), Nat.mul(5n, d))}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(70n, mi), Nat.mul(7n, q)), Nat.mul(35n, k)), 105n), Nat.mul(7n, d))}, (z, (ld, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), 41n), Nat.mul(7n, d))}, (ld, (ld, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(Nat.mul(5n, d), 117n))}, (ld, (ld, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(Nat.mul(3n, d), 275n))}, (ld, (ld, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(d, 433n))}, (ld, Unit{})), {==})
    case Inr{Inr{Inr{(+z, +y)}}}:
      T.lin(T.Claim{T.Times{80n, T.V{0n}}, T.K{592n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{513n}}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{513n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{355n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{3n, T.V{3n}}, T.K{355n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{197n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{5n, T.V{3n}}, T.K{197n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{7n, T.V{3n}}, T.K{39n}}}, T.Claim{T.V{3n}, T.K{79n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{7n, T.V{3n}}, T.K{39n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{35n, T.V{2n}}}, T.K{35n}}, T.Times{7n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{79n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{70n, T.V{0n}}, T.Times{7n, T.V{1n}}}, T.Times{35n, T.V{2n}}}, T.K{35n}}, T.Times{7n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{25n}}, T.Times{5n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{50n, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.Times{25n, T.V{2n}}}, T.K{25n}}, T.Times{5n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{15n}}, T.Times{3n, T.V{3n}}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}], [mi, q, k, c], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.K{15n}}, T.Times{3n, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.V{2n}, T.Times{2n, T.V{0n}}}}}, T.K{5n}}, T.V{3n}}], [mi, q, k, c], (z, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(30n, mi), Nat.mul(3n, q)), Nat.mul(15n, k)), 15n), Nat.mul(3n, c))}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(50n, mi), Nat.mul(5n, q)), Nat.mul(25n, k)), 25n), Nat.mul(5n, c))}, (z, (z, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.mul(70n, mi), Nat.mul(7n, q)), Nat.mul(35n, k)), 35n), Nat.mul(7n, c))}, (z, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(Nat.mul(7n, c), 39n))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(Nat.mul(5n, c), 197n))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(Nat.mul(3n, c), 355n))}, (lc, (lc, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, mi), Nat.mul(8n, q)), Nat.mul(40n, k)), Nat.add(c, 513n))}, (lc, Unit{})), {==})

def near_all(+ov: Nat, +m: Nat, +dm: Nat, +q: Nat, +ka: Nat, +kb: Nat, +m1: Nat, +m2: Nat, +m3: Nat, +n3: Nat, +n4: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +h3: T.Le(n3, 3n), +h4: T.Le(n4, 3n), +l1: T.Le(c1, 79n), +l2: T.Le(c2, 79n), +l3: T.Le(c3, 79n),
  +rma: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), c1), +rmb: Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3), +debt: Ov1.Owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(80n, Nat.add(s0, Nat.add(Nat.add(n3, n4), Nat.add(m1, Nat.add(m2, m3))))), Nat.add(2477n, ov))), +oo: T.Le(ov, 0n)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(80n, s0), 3963n))):
  near_owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(80n, Nat.add(s0, Nat.add(Nat.add(n3, n4), Nat.add(m1, Nat.add(m2, m3))))), Nat.add(2477n, ov)), Nat.add(Nat.mul(80n, s0), 3963n),
    T.lin(T.Claim{T.Plus{T.Times{80n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{2477n}, T.V{5n}}}, T.Plus{T.Times{80n, T.V{0n}}, T.K{3963n}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{1n}}, T.Times{80n, T.V{2n}}}, T.V{5n}}, T.K{480n}}, T.Claim{T.Times{80n, T.V{3n}}, T.K{414n}}, T.Claim{T.Times{80n, T.V{4n}}, T.K{592n}}], [s0, n3, n4, m1, Nat.add(m2, m3), ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{80n, T.V{1n}}}, T.V{2n}}, T.K{480n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.V{2n}}, T.K{474n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.V{2n}}, T.K{474n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{76n, T.V{1n}}}, T.V{2n}}, T.K{468n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{76n, T.V{1n}}}, T.V{2n}}, T.K{468n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{74n, T.V{1n}}}, T.V{2n}}, T.K{462n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{74n, T.V{1n}}}, T.V{2n}}, T.K{462n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{72n, T.V{1n}}}, T.V{2n}}, T.K{456n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{72n, T.V{1n}}}, T.V{2n}}, T.K{456n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{70n, T.V{1n}}}, T.V{2n}}, T.K{450n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{70n, T.V{1n}}}, T.V{2n}}, T.K{450n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{68n, T.V{1n}}}, T.V{2n}}, T.K{444n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{68n, T.V{1n}}}, T.V{2n}}, T.K{444n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{66n, T.V{1n}}}, T.V{2n}}, T.K{438n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{66n, T.V{1n}}}, T.V{2n}}, T.K{438n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{64n, T.V{1n}}}, T.V{2n}}, T.K{432n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{64n, T.V{1n}}}, T.V{2n}}, T.K{432n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{62n, T.V{1n}}}, T.V{2n}}, T.K{426n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{62n, T.V{1n}}}, T.V{2n}}, T.K{426n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{60n, T.V{1n}}}, T.V{2n}}, T.K{420n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{60n, T.V{1n}}}, T.V{2n}}, T.K{420n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{58n, T.V{1n}}}, T.V{2n}}, T.K{414n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{58n, T.V{1n}}}, T.V{2n}}, T.K{414n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{56n, T.V{1n}}}, T.V{2n}}, T.K{408n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{56n, T.V{1n}}}, T.V{2n}}, T.K{408n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{54n, T.V{1n}}}, T.V{2n}}, T.K{402n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{54n, T.V{1n}}}, T.V{2n}}, T.K{402n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{52n, T.V{1n}}}, T.V{2n}}, T.K{396n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{52n, T.V{1n}}}, T.V{2n}}, T.K{396n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{50n, T.V{1n}}}, T.V{2n}}, T.K{390n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{50n, T.V{1n}}}, T.V{2n}}, T.K{390n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{48n, T.V{1n}}}, T.V{2n}}, T.K{384n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{48n, T.V{1n}}}, T.V{2n}}, T.K{384n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{46n, T.V{1n}}}, T.V{2n}}, T.K{378n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{46n, T.V{1n}}}, T.V{2n}}, T.K{378n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{44n, T.V{1n}}}, T.V{2n}}, T.K{372n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{44n, T.V{1n}}}, T.V{2n}}, T.K{372n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{42n, T.V{1n}}}, T.V{2n}}, T.K{366n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{42n, T.V{1n}}}, T.V{2n}}, T.K{366n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{40n, T.V{1n}}}, T.V{2n}}, T.K{360n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{40n, T.V{1n}}}, T.V{2n}}, T.K{360n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{38n, T.V{1n}}}, T.V{2n}}, T.K{354n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{38n, T.V{1n}}}, T.V{2n}}, T.K{354n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{36n, T.V{1n}}}, T.V{2n}}, T.K{348n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{36n, T.V{1n}}}, T.V{2n}}, T.K{348n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.K{342n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{34n, T.V{1n}}}, T.V{2n}}, T.K{342n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{32n, T.V{1n}}}, T.V{2n}}, T.K{336n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{32n, T.V{1n}}}, T.V{2n}}, T.K{336n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{30n, T.V{1n}}}, T.V{2n}}, T.K{330n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{30n, T.V{1n}}}, T.V{2n}}, T.K{330n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{28n, T.V{1n}}}, T.V{2n}}, T.K{324n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{28n, T.V{1n}}}, T.V{2n}}, T.K{324n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{26n, T.V{1n}}}, T.V{2n}}, T.K{318n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{26n, T.V{1n}}}, T.V{2n}}, T.K{318n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{24n, T.V{1n}}}, T.V{2n}}, T.K{312n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{24n, T.V{1n}}}, T.V{2n}}, T.K{312n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{22n, T.V{1n}}}, T.V{2n}}, T.K{306n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{22n, T.V{1n}}}, T.V{2n}}, T.K{306n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{20n, T.V{1n}}}, T.V{2n}}, T.K{300n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{20n, T.V{1n}}}, T.V{2n}}, T.K{300n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{18n, T.V{1n}}}, T.V{2n}}, T.K{294n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{18n, T.V{1n}}}, T.V{2n}}, T.K{294n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{16n, T.V{1n}}}, T.V{2n}}, T.K{288n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{16n, T.V{1n}}}, T.V{2n}}, T.K{288n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{14n, T.V{1n}}}, T.V{2n}}, T.K{282n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{14n, T.V{1n}}}, T.V{2n}}, T.K{282n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{12n, T.V{1n}}}, T.V{2n}}, T.K{276n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{12n, T.V{1n}}}, T.V{2n}}, T.K{276n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{10n, T.V{1n}}}, T.V{2n}}, T.K{270n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{10n, T.V{1n}}}, T.V{2n}}, T.K{270n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.V{2n}}, T.K{264n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{8n, T.V{1n}}}, T.V{2n}}, T.K{264n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.V{2n}}, T.K{258n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{6n, T.V{1n}}}, T.V{2n}}, T.K{258n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{4n, T.V{1n}}}, T.V{2n}}, T.K{252n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{4n, T.V{1n}}}, T.V{2n}}, T.K{252n}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.V{2n}}, T.K{246n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.V{2n}}, T.K{246n}}, [T.Claim{T.Plus{T.Times{80n, T.V{0n}}, T.V{2n}}, T.K{240n}}, T.Claim{T.V{1n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n3, n4, ov], ({T.lin(T.Claim{T.Plus{T.Times{80n, T.V{0n}}, T.V{1n}}, T.K{240n}}, [T.Claim{T.Plus{T.Times{78n, T.V{0n}}, T.V{1n}}, T.K{234n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{78n, T.V{0n}}, T.V{1n}}, T.K{234n}}, [T.Claim{T.Plus{T.Times{76n, T.V{0n}}, T.V{1n}}, T.K{228n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{76n, T.V{0n}}, T.V{1n}}, T.K{228n}}, [T.Claim{T.Plus{T.Times{74n, T.V{0n}}, T.V{1n}}, T.K{222n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{74n, T.V{0n}}, T.V{1n}}, T.K{222n}}, [T.Claim{T.Plus{T.Times{72n, T.V{0n}}, T.V{1n}}, T.K{216n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{72n, T.V{0n}}, T.V{1n}}, T.K{216n}}, [T.Claim{T.Plus{T.Times{70n, T.V{0n}}, T.V{1n}}, T.K{210n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{70n, T.V{0n}}, T.V{1n}}, T.K{210n}}, [T.Claim{T.Plus{T.Times{68n, T.V{0n}}, T.V{1n}}, T.K{204n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{68n, T.V{0n}}, T.V{1n}}, T.K{204n}}, [T.Claim{T.Plus{T.Times{66n, T.V{0n}}, T.V{1n}}, T.K{198n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{66n, T.V{0n}}, T.V{1n}}, T.K{198n}}, [T.Claim{T.Plus{T.Times{64n, T.V{0n}}, T.V{1n}}, T.K{192n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{64n, T.V{0n}}, T.V{1n}}, T.K{192n}}, [T.Claim{T.Plus{T.Times{62n, T.V{0n}}, T.V{1n}}, T.K{186n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{62n, T.V{0n}}, T.V{1n}}, T.K{186n}}, [T.Claim{T.Plus{T.Times{60n, T.V{0n}}, T.V{1n}}, T.K{180n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{60n, T.V{0n}}, T.V{1n}}, T.K{180n}}, [T.Claim{T.Plus{T.Times{58n, T.V{0n}}, T.V{1n}}, T.K{174n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{58n, T.V{0n}}, T.V{1n}}, T.K{174n}}, [T.Claim{T.Plus{T.Times{56n, T.V{0n}}, T.V{1n}}, T.K{168n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{56n, T.V{0n}}, T.V{1n}}, T.K{168n}}, [T.Claim{T.Plus{T.Times{54n, T.V{0n}}, T.V{1n}}, T.K{162n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{54n, T.V{0n}}, T.V{1n}}, T.K{162n}}, [T.Claim{T.Plus{T.Times{52n, T.V{0n}}, T.V{1n}}, T.K{156n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{52n, T.V{0n}}, T.V{1n}}, T.K{156n}}, [T.Claim{T.Plus{T.Times{50n, T.V{0n}}, T.V{1n}}, T.K{150n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{50n, T.V{0n}}, T.V{1n}}, T.K{150n}}, [T.Claim{T.Plus{T.Times{48n, T.V{0n}}, T.V{1n}}, T.K{144n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{48n, T.V{0n}}, T.V{1n}}, T.K{144n}}, [T.Claim{T.Plus{T.Times{46n, T.V{0n}}, T.V{1n}}, T.K{138n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{46n, T.V{0n}}, T.V{1n}}, T.K{138n}}, [T.Claim{T.Plus{T.Times{44n, T.V{0n}}, T.V{1n}}, T.K{132n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{44n, T.V{0n}}, T.V{1n}}, T.K{132n}}, [T.Claim{T.Plus{T.Times{42n, T.V{0n}}, T.V{1n}}, T.K{126n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{42n, T.V{0n}}, T.V{1n}}, T.K{126n}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.K{120n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.K{120n}}, [T.Claim{T.Plus{T.Times{38n, T.V{0n}}, T.V{1n}}, T.K{114n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{38n, T.V{0n}}, T.V{1n}}, T.K{114n}}, [T.Claim{T.Plus{T.Times{36n, T.V{0n}}, T.V{1n}}, T.K{108n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{36n, T.V{0n}}, T.V{1n}}, T.K{108n}}, [T.Claim{T.Plus{T.Times{34n, T.V{0n}}, T.V{1n}}, T.K{102n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{34n, T.V{0n}}, T.V{1n}}, T.K{102n}}, [T.Claim{T.Plus{T.Times{32n, T.V{0n}}, T.V{1n}}, T.K{96n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{32n, T.V{0n}}, T.V{1n}}, T.K{96n}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.K{90n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.K{90n}}, [T.Claim{T.Plus{T.Times{28n, T.V{0n}}, T.V{1n}}, T.K{84n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{28n, T.V{0n}}, T.V{1n}}, T.K{84n}}, [T.Claim{T.Plus{T.Times{26n, T.V{0n}}, T.V{1n}}, T.K{78n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{26n, T.V{0n}}, T.V{1n}}, T.K{78n}}, [T.Claim{T.Plus{T.Times{24n, T.V{0n}}, T.V{1n}}, T.K{72n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{24n, T.V{0n}}, T.V{1n}}, T.K{72n}}, [T.Claim{T.Plus{T.Times{22n, T.V{0n}}, T.V{1n}}, T.K{66n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{22n, T.V{0n}}, T.V{1n}}, T.K{66n}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.K{60n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.K{60n}}, [T.Claim{T.Plus{T.Times{18n, T.V{0n}}, T.V{1n}}, T.K{54n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{18n, T.V{0n}}, T.V{1n}}, T.K{54n}}, [T.Claim{T.Plus{T.Times{16n, T.V{0n}}, T.V{1n}}, T.K{48n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{16n, T.V{0n}}, T.V{1n}}, T.K{48n}}, [T.Claim{T.Plus{T.Times{14n, T.V{0n}}, T.V{1n}}, T.K{42n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{14n, T.V{0n}}, T.V{1n}}, T.K{42n}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.K{36n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.K{36n}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.K{30n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.K{30n}}, [T.Claim{T.Plus{T.Times{8n, T.V{0n}}, T.V{1n}}, T.K{24n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{8n, T.V{0n}}, T.V{1n}}, T.K{24n}}, [T.Claim{T.Plus{T.Times{6n, T.V{0n}}, T.V{1n}}, T.K{18n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{6n, T.V{0n}}, T.V{1n}}, T.K{18n}}, [T.Claim{T.Plus{T.Times{4n, T.V{0n}}, T.V{1n}}, T.K{12n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{4n, T.V{0n}}, T.V{1n}}, T.K{12n}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.K{6n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], ({T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.K{6n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{3n}}], [n3, ov], (oo, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(2n, n3), ov), 6n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(4n, n3), ov), 12n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(6n, n3), ov), 18n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(8n, n3), ov), 24n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(10n, n3), ov), 30n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n3), ov), 36n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(14n, n3), ov), 42n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(16n, n3), ov), 48n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(18n, n3), ov), 54n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(20n, n3), ov), 60n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(22n, n3), ov), 66n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(24n, n3), ov), 72n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(26n, n3), ov), 78n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(28n, n3), ov), 84n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(30n, n3), ov), 90n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(32n, n3), ov), 96n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(34n, n3), ov), 102n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(36n, n3), ov), 108n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(38n, n3), ov), 114n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(40n, n3), ov), 120n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(42n, n3), ov), 126n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(44n, n3), ov), 132n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(46n, n3), ov), 138n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(48n, n3), ov), 144n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(50n, n3), ov), 150n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(52n, n3), ov), 156n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(54n, n3), ov), 162n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(56n, n3), ov), 168n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(58n, n3), ov), 174n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(60n, n3), ov), 180n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(62n, n3), ov), 186n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(64n, n3), ov), 192n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(66n, n3), ov), 198n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(68n, n3), ov), 204n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(70n, n3), ov), 210n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(72n, n3), ov), 216n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(74n, n3), ov), 222n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(76n, n3), ov), 228n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(78n, n3), ov), 234n)}, (h3, (h3, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(80n, n3), ov), 240n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(2n, n4)), ov), 246n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(4n, n4)), ov), 252n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(6n, n4)), ov), 258n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(8n, n4)), ov), 264n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(10n, n4)), ov), 270n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(12n, n4)), ov), 276n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(14n, n4)), ov), 282n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(16n, n4)), ov), 288n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(18n, n4)), ov), 294n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(20n, n4)), ov), 300n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(22n, n4)), ov), 306n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(24n, n4)), ov), 312n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(26n, n4)), ov), 318n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(28n, n4)), ov), 324n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(30n, n4)), ov), 330n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(32n, n4)), ov), 336n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(34n, n4)), ov), 342n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(36n, n4)), ov), 348n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(38n, n4)), ov), 354n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(40n, n4)), ov), 360n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(42n, n4)), ov), 366n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(44n, n4)), ov), 372n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(46n, n4)), ov), 378n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(48n, n4)), ov), 384n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(50n, n4)), ov), 390n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(52n, n4)), ov), 396n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(54n, n4)), ov), 402n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(56n, n4)), ov), 408n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(58n, n4)), ov), 414n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(60n, n4)), ov), 420n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(62n, n4)), ov), 426n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(64n, n4)), ov), 432n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(66n, n4)), ov), 438n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(68n, n4)), ov), 444n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(70n, n4)), ov), 450n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(72n, n4)), ov), 456n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(74n, n4)), ov), 462n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(76n, n4)), ov), 468n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(78n, n4)), ov), 474n)}, (h4, (h4, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(80n, n3), Nat.mul(80n, n4)), ov), 480n)}, (wait_few_a(q, ka, m1, c1, l1, rma), (wait_few_b(q, kb, Nat.add(m2, m3), c2, c3, l2, l3, rmb), Unit{}))), {==}), debt)

# So far no more is owed than is delivered, and 3963 ticks of work: 49 blast compound and a part.
def near_done(u: Tr.U, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +gd: Good(M.Nominal{}, m, l, dm, da, db, oa, ob, s0, W, u)) -> T.Le(dm, Nat.mul(m, Nat.add(Nat.mul(80n, s0), 3963n))):
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+wk, +g_a) = gd
      (hp, +g_b) = g_a
      (+c1, +g_0) = g_b
      (+c2, +g_1) = g_0
      (+c3, +g_2) = g_1
      (+ta, +g_3) = g_2
      (+ka, +g_4) = g_3
      (+tb, +g_5) = g_4
      (+kb, +g_6) = g_5
      (+ec, +g_7) = g_6
      (+es, +g_8) = g_7
      (+gc, +g_9) = g_8
      (+gs, +g_10) = g_9
      (+ov, +hy) = g_10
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
      (+oo, +i_17) = i_16
      (+tot, +i_18) = i_17
      (+fo, +od) = i_18
      near_all(ov, m, dm, Tk1.until(B.later(clock)), ka, kb, m1, m2, m3, Two.size(b3), Two.size(b4), s0, c1, c2, c3, Two.size_most(b3), Two.size_most(b4), K.clk_le(M.Nominal{}, c1, p1, ck1), K.clk_le(M.Nominal{}, c2, p2, ck2), K.clk_le(M.Nominal{}, c3, p3, ck3), rma, rmb, debt, oo)

def work_owe(+m: Nat, +dm: Nat, +ov: Nat, +x: Nat, +c: Nat, +wk: Nat, +W: Nat, +hp: T.Le(wk, W), +debt: Ov1.Owe(m, dm, c, Nat.add(Nat.mul(80n, x), Nat.add(2477n, ov))), +tot: Tk3.Total(wk, c, x, ov)) -> T.Le(dm, Nat.mul(m, Nat.add(W, 2240n))):
  (t1, +t2) = tot
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}], [dm, Nat.mul(m, Nat.add(W, 2240n)), Nat.mul(m, c), Nat.mul(m, Nat.add(Nat.mul(80n, x), Nat.add(2477n, ov))), Nat.mul(m, Nat.add(Nat.add(W, 2240n), c))], (debt, (Two.mul_up(m, Nat.add(Nat.mul(80n, x), Nat.add(2477n, ov)), Nat.add(Nat.add(W, 2240n), c), T.lin(T.Claim{T.Plus{T.Times{80n, T.V{0n}}, T.Plus{T.K{2477n}, T.V{1n}}}, T.Plus{T.Plus{T.V{2n}, T.K{2240n}}, T.V{3n}}}, [T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.V{1n}}, T.K{237n}}, T.Plus{T.V{4n}, T.V{3n}}}], [x, ov, W, c, wk], (hp, (t2, Unit{})), {==})), (Two.same_l(Nat.mul(m, Nat.add(Nat.add(W, 2240n), c)), Nat.add(Nat.mul(m, Nat.add(W, 2240n)), Nat.mul(m, c)), Two.split_mul(m, Nat.add(W, 2240n), c)), Unit{}))), {==})

# Under Float timing: than is worked, and 2240 ticks.
def near_work(u: Tr.U, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +gd: Good(M.Float{}, m, l, dm, da, db, oa, ob, s0, W, u)) -> T.Le(dm, Nat.mul(m, Nat.add(W, 2240n))):
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      (+wk, +g_a) = gd
      (+hp, +g_b) = g_a
      (+c1, +g_0) = g_b
      (+c2, +g_1) = g_0
      (+c3, +g_2) = g_1
      (+ta, +g_3) = g_2
      (+ka, +g_4) = g_3
      (+tb, +g_5) = g_4
      (+kb, +g_6) = g_5
      (+ec, +g_7) = g_6
      (+es, +g_8) = g_7
      (+gc, +g_9) = g_8
      (+gs, +g_10) = g_9
      (+ov, +hy) = g_10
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
      (+oo, +i_17) = i_16
      (+tot, +i_18) = i_17
      (+fo, +od) = i_18
      work_owe(m, dm, ov, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), Nat.add(c1, Nat.add(c2, c3)), wk, W, hp, debt, tot)

def step_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 3963n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 3963n))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [dm, Nat.mul(l, 1n+n), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 3963n)), l, Nat.mul(l, n), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 3963n))], (A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)), (h, (Two.mul_up(m, Nat.add(Nat.mul(80n, Nat.add(b, Nat.add(a, s0))), 3963n), Nat.add(Nat.mul(80n, Nat.add(Nat.add(a, b), s0)), 3963n), T.lin(T.Claim{T.Plus{T.Times{80n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.K{3963n}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, T.K{3963n}}}, [], [b, a, s0], Unit{}, {==})), Unit{}))), {==})

# After w what is delivered is behind by no more than 3963 ticks of a mixer's work, whatever comes.
def beh(w: +List<S.Haul>, +e: Tr.Gear, +hg: Lp.Geared(M.Nominal{}, e), +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +u: Tr.U, +hl: T.Le(l, Nat.mul(3n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)), +ow: Owes(w, M.Nominal{}, e, ga, da, gb, db, oa, ob, u), +gd: Good(M.Nominal{}, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(sells(w, M.Nominal{}, e, u), s0)), 3963n))):
  match w:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.V{2n}}], [dm, Nat.mul(l, 0n), Nat.mul(m, Nat.add(Nat.mul(80n, s0), 3963n))], (A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)), (near_done(u, m, l, dm, da, db, oa, ob, s0, W, gd), Unit{})), {==})
    case Con{+x, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {next_of(tock(M.Nominal{}, e, x, u), u, M.Nominal{}, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, W, goes(u, M.Nominal{}, e, hg, An.b1_of(x), An.b2_of(x), m, l, dm, ga, da, gb, db, oa, ob, s0, W, hl, hn1, hn2, use1, use2, w1, w2, gd)) :
        Good(M.Nominal{}, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1_of(Tr.u_of(tock(M.Nominal{}, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(M.Nominal{}, e, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Tr.msold(tock(M.Nominal{}, e, x, u)), s0), Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(tock(M.Nominal{}, e, x, u))), 10n), W), Tr.u_of(tock(M.Nominal{}, e, x, u)))}
      +r = {beh(rest, e, hg, m, l, Nat.add(l, dm), ga, da, gb, db, Fe.due_of(v1_of(Tr.u_of(tock(M.Nominal{}, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(M.Nominal{}, e, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Tr.msold(tock(M.Nominal{}, e, x, u)), s0), Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(tock(M.Nominal{}, e, x, u))), 10n), W), Tr.u_of(tock(M.Nominal{}, e, x, u)), hl, hn1, hn2, use1, use2, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.mul(80n, Nat.add(sells(rest, M.Nominal{}, e, Tr.u_of(tock(M.Nominal{}, e, x, u))), Nat.add(Tr.msold(tock(M.Nominal{}, e, x, u)), s0))), 3963n)))}
      step_sum(m, l, dm, S.ticks(rest), Tr.msold(tock(M.Nominal{}, e, x, u)), sells(rest, M.Nominal{}, e, Tr.u_of(tock(M.Nominal{}, e, x, u))), s0, r)

def toil_sum(+m: Nat, +l: Nat, +dm: Nat, +n: Nat, +a: Nat, +b: Nat, +s0: Nat, +h: T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, n)), Nat.mul(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 2240n)))) ->
    T.Le(Nat.add(dm, Nat.mul(l, 1n+n)), Nat.mul(m, Nat.add(Nat.add(Nat.add(a, b), s0), 2240n))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [dm, Nat.mul(l, 1n+n), Nat.mul(m, Nat.add(Nat.add(Nat.add(a, b), s0), 2240n)), l, Nat.mul(l, n), Nat.mul(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 2240n))], (A.le_of_eq(Nat.mul(l, 1n+n), Nat.add(l, Nat.mul(l, n)), A.mul_succ(l, n)), (h, (Two.mul_up(m, Nat.add(Nat.add(b, Nat.add(a, s0)), 2240n), Nat.add(Nat.add(Nat.add(a, b), s0), 2240n), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{2240n}}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}, T.K{2240n}}}, [], [b, a, s0], Unit{}, {==})), Unit{}))), {==})

# After w the mixers' work is behind by no more than 2240 ticks of a mixer's work, whatever comes.
def toil(w: +List<S.Haul>, +e: Tr.Gear, +hg: Lp.Geared(M.Float{}, e), +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +W: Nat, +u: Tr.U, +hl: T.Le(l, Nat.mul(3n, m)), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)), +ow: Owes(w, M.Float{}, e, ga, da, gb, db, oa, ob, u), +gd: Good(M.Float{}, m, l, dm, da, db, oa, ob, s0, W, u)) ->
    T.Le(Nat.add(dm, Nat.mul(l, S.ticks(w))), Nat.mul(m, Nat.add(Nat.add(toils(w, M.Float{}, e, u), W), 2240n))):
  match w:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.V{2n}}], [dm, Nat.mul(l, 0n), Nat.mul(m, Nat.add(W, 2240n))], (A.le_of_eq(Nat.mul(l, 0n), 0n, A.mul_zero(l)), (near_work(u, m, l, dm, da, db, oa, ob, s0, W, gd), Unit{})), {==})
    case Con{+x, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      +g2 = {next_of(tock(M.Float{}, e, x, u), u, M.Float{}, m, l, dm, ga, da, An.b1_of(x), oa, gb, db, An.b2_of(x), ob, s0, W, goes(u, M.Float{}, e, hg, An.b1_of(x), An.b2_of(x), m, l, dm, ga, da, gb, db, oa, ob, s0, W, hl, hn1, hn2, use1, use2, w1, w2, gd)) :
        Good(M.Float{}, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1_of(Tr.u_of(tock(M.Float{}, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(M.Float{}, e, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Tr.msold(tock(M.Float{}, e, x, u)), s0), Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(tock(M.Float{}, e, x, u))), 10n), W), Tr.u_of(tock(M.Float{}, e, x, u)))}
      +r = {toil(rest, e, hg, m, l, Nat.add(l, dm), ga, da, gb, db, Fe.due_of(v1_of(Tr.u_of(tock(M.Float{}, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(M.Float{}, e, x, u))), gb, db, An.b2_of(x), ob), Nat.add(Tr.msold(tock(M.Float{}, e, x, u)), s0), Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(tock(M.Float{}, e, x, u))), 10n), W), Tr.u_of(tock(M.Float{}, e, x, u)), hl, hn1, hn2, use1, use2, ow2, g2) :
        T.Le(Nat.add(Nat.add(l, dm), Nat.mul(l, S.ticks(rest))), Nat.mul(m, Nat.add(Nat.add(toils(rest, M.Float{}, e, Tr.u_of(tock(M.Float{}, e, x, u))), Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(tock(M.Float{}, e, x, u))), 10n), W)), 2240n)))}
      toil_sum(m, l, dm, S.ticks(rest), L.between(Tr.state(u), Tr.state(Tr.u_of(tock(M.Float{}, e, x, u))), 10n), toils(rest, M.Float{}, e, Tr.u_of(tock(M.Float{}, e, x, u))), W, r)

# The start.
def store0(+m: Nat, +l: Nat, +p: Nat) -> Tk3.Store(m, l, p, 0n, 0n, 0n, Tr.Pot{0n, 0n, 0n, False{}}, Two.P0{}, M.one(), 0n, 237n):
  (({==}, ({==}, {==})), (A.zero_le(Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, 0n), 0n))), (A.zero_le(Nat.mul(400n, m)), ((Unit{}, (Two.low_one(), Unit{})), (Unit{},
    Inl{T.lin(T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.Times{400n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{1n, T.V{2n}}}], [Nat.mul(l, 1n), m, l], (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}), {==})})))))

def good0(+t: M.Timing, +m: Nat, +l: Nat, +da: Nat, +db: Nat) -> Good(t, m, l, 0n, da, db, 0n, 0n, 0n, 0n, Tr.u0()):
  (0n, (An.pays0(t), (79n, (79n, (79n, (0n, (0n, (0n, (0n, (0n, (0n, (0n, (0n, (0n, (K.clk0(t), (K.clk0(t), (K.clk0(t), ((A.zero_le(da), Inr{{==}}), ((A.zero_le(db), Inr{{==}}), (store0(m, l, da), (store0(m, l, db), (A.zero_le(Nat.add(Nat.mul(m, 0n), 0n)), (A.zero_le(Nat.add(Nat.mul(m, 0n), 0n)), (Inr{{==}}, (Two.far_empty(0n), (Inl{{==}}, (Inl{{==}}, (Lp.far_s_empty(0n), (Inl{{==}}, (Inl{{==}}, (Two.mul_up(m, 237n, 2477n, {==}), (K.over_none(t), (({==}, {==}), ({==}, (({==}, {==}), (({==}, {==}), (({==}, {==}), (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, (Inl{({==}, ({==}, {==}))}, ({==}, ({==}, {==})))))))))))))))))))))))))))))))))))))))))))

# The mixers' lists hold their own outlet belt, whatever the luck.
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

# nm: the maker whose work is counted.
def plant_of(+e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat) -> G.Plant:
  G.Plant{Tr.parts(e), Tr.feeds2(q1, q2), nm}

def run_of(+t: M.Timing, +e: Tr.Gear, +x: S.Haul, +u: Tr.U) -> Tr.Run:
  Tr.Run{Tr.Env{e, Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))}, u}

def after0_eq(+t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +x: S.Haul, +u: Tr.U) -> {L.after(plant_of(e, q1, q2, 0n), x, Tr.state(u)) == Tr.state(Tr.u_of(tock(t, e, x, u))) : G.State}:
  %Equal.sym(G.Live, G.step(Tr.emb(run_of(t, e, x, u))), Tr.emb(Tr.mstep(run_of(t, e, x, u))), Tr.step_eq(run_of(t, e, x, u))) : {L.live_state(_) == Tr.state(Tr.u_of(tock(t, e, x, u))) : G.State}
  {==}

# The gauge changes nothing in a tick.
def past(r: G.After, +a: G.Plant, +b: G.Plant) -> {L.live_state(G.after(a, r)) == L.live_state(G.after(b, r)) : G.State}:
  match r:
    case G.After{s, sold}:
      {==}

def tick_free(u: Tr.U, +ps: +List<G.Part>, +fs: +List<G.Feed>, +nm: Nat) -> {G.tick(G.Plant{ps, fs, nm}, Tr.state(u)) == G.tick(G.Plant{ps, fs, 0n}, Tr.state(u)) : G.After}:
  match u:
    case Tr.U{z, order, v1, v2, clock, warm, fault}:
      {==}

def gauge_free(+u: Tr.U, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul) -> {L.after(plant_of(e, q1, q2, nm), x, Tr.state(u)) == L.after(plant_of(e, q1, q2, 0n), x, Tr.state(u)) : G.State}:
  %Equal.sym(G.After, G.tick(G.Plant{Tr.parts(e), Tr.feeds2(Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))), nm}, Tr.state(u)), G.tick(G.Plant{Tr.parts(e), Tr.feeds2(Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))), 0n}, Tr.state(u)), tick_free(u, Tr.parts(e), Tr.feeds2(Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))), nm)) :
    {L.live_state(G.after(G.Plant{Tr.parts(e), Tr.feeds2(Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))), nm}, _)) == L.after(plant_of(e, q1, q2, 0n), x, Tr.state(u)) : G.State}
  past(G.tick(G.Plant{Tr.parts(e), Tr.feeds2(Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))), 0n}, Tr.state(u)), G.Plant{Tr.parts(e), Tr.feeds2(Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))), nm}, G.Plant{Tr.parts(e), Tr.feeds2(Tk3.rb_(An.b1_of(x)), Tk3.rb_(An.b2_of(x))), 0n})

def after_eq(+t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul, +u: Tr.U) -> {L.after(plant_of(e, q1, q2, nm), x, Tr.state(u)) == Tr.state(Tr.u_of(tock(t, e, x, u))) : G.State}:
  Equal.trans(G.State, L.after(plant_of(e, q1, q2, nm), x, Tr.state(u)), L.after(plant_of(e, q1, q2, 0n), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), gauge_free(u, t, e, q1, q2, nm, x), after0_eq(t, e, q1, q2, x, u))

def gain_sil(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +u: Tr.U) -> {L.gained(~G.report, w, plant_of(e, q1, q2, 0n), Tr.state(u)) == sells(w, t, e, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      %Equal.sym(G.State, L.after(plant_of(e, q1, q2, 0n), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), after_eq(t, e, q1, q2, 0n, x, u)) :
        {Nat.add(G.report(Tr.emb(run_of(t, e, x, u))), L.gained(~G.report, rest, plant_of(e, q1, q2, 0n), _)) == sells(Con{x, rest}, t, e, u) : Nat}
      %Equal.sym(Nat, L.gained(~G.report, rest, plant_of(e, q1, q2, 0n), Tr.state(Tr.u_of(tock(t, e, x, u)))), sells(rest, t, e, Tr.u_of(tock(t, e, x, u))), gain_sil(rest, t, e, q1, q2, Tr.u_of(tock(t, e, x, u)))) :
        {Nat.add(G.report(Tr.emb(run_of(t, e, x, u))), _) == sells(Con{x, rest}, t, e, u) : Nat}
      %Equal.sym(Nat, G.report(Tr.emb(run_of(t, e, x, u))), Tr.msold(tock(t, e, x, u)), Tr.glass_eq(run_of(t, e, x, u))) :
        {Nat.add(_, sells(rest, t, e, Tr.u_of(tock(t, e, x, u)))) == sells(Con{x, rest}, t, e, u) : Nat}
      {==}

def gain_work(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +u: Tr.U) -> {L.gained(~(y => L.work(y)), w, plant_of(e, q1, q2, 10n), Tr.state(u)) == toils(w, t, e, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+x, +rest}:
      %Equal.sym(G.State, L.after(plant_of(e, q1, q2, 10n), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), after_eq(t, e, q1, q2, 10n, x, u)) :
        {Nat.add(L.between(Tr.state(u), _, 10n), L.gained(~(y => L.work(y)), rest, plant_of(e, q1, q2, 10n), _)) == toils(Con{x, rest}, t, e, u) : Nat}
      %Equal.sym(Nat, L.gained(~(y => L.work(y)), rest, plant_of(e, q1, q2, 10n), Tr.state(Tr.u_of(tock(t, e, x, u)))), toils(rest, t, e, Tr.u_of(tock(t, e, x, u))), gain_work(rest, t, e, q1, q2, Tr.u_of(tock(t, e, x, u)))) :
        {Nat.add(L.between(Tr.state(u), Tr.state(Tr.u_of(tock(t, e, x, u))), 10n), _) == toils(Con{x, rest}, t, e, u) : Nat}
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

def log1(+t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul, +rest: +List<S.Haul>, +u: Tr.U) -> {L.seen(Con{x, rest}, 0n, plant_of(e, q1, q2, nm), Tr.state(u)) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 0n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(e, q1, q2, nm), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), after_eq(t, e, q1, q2, nm, x, u)) : {L.look(0n, x, _) <> L.seen(rest, 0n, plant_of(e, q1, q2, nm), _) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 0n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(0n, x, Tr.state(Tr.u_of(tock(t, e, x, u)))), S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))}, look1(x, Tr.u_of(tock(t, e, x, u)))) : {_ <> L.seen(rest, 0n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) == S.Seen{An.b1_of(x), Nat.is_le(5n, v1_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 0n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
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

def log2(+t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +x: S.Haul, +rest: +List<S.Haul>, +u: Tr.U) -> {L.seen(Con{x, rest}, 1n, plant_of(e, q1, q2, nm), Tr.state(u)) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 1n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(e, q1, q2, nm), x, Tr.state(u)), Tr.state(Tr.u_of(tock(t, e, x, u))), after_eq(t, e, q1, q2, nm, x, u)) : {L.look(1n, x, _) <> L.seen(rest, 1n, plant_of(e, q1, q2, nm), _) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 1n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(1n, x, Tr.state(Tr.u_of(tock(t, e, x, u)))), S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))}, look2(x, Tr.u_of(tock(t, e, x, u)))) : {_ <> L.seen(rest, 1n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) == S.Seen{An.b2_of(x), Nat.is_le(5n, v2_of(Tr.u_of(tock(t, e, x, u))))} <> L.seen(rest, 1n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))) : +List<S.Seen>}
  {==}

def owes_of(w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +oa: Nat, +ob: Nat, +u: Tr.U, +e_1: M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{ga, da}, oa)), +e_2: M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{gb, db}, ob))) -> Owes(w, t, e, ga, da, gb, db, oa, ob, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      +d1 = {(%log1(t, e, q1, q2, nm, x, rest, u) : M.Yes(S.settles(_, R.Rate{ga, da}, oa)); e_1) : M.Yes(Nat.is_le(Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), da) && S.settles(L.seen(rest, 0n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa)))}
      +d2 = {(%log2(t, e, q1, q2, nm, x, rest, u) : M.Yes(S.settles(_, R.Rate{gb, db}, ob)); e_2) : M.Yes(Nat.is_le(Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), db) && S.settles(L.seen(rest, 1n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob)))}
      (M.left(Nat.is_le(Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), da), S.settles(L.seen(rest, 0n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa)), d1), (M.left(Nat.is_le(Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), db), S.settles(L.seen(rest, 1n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob)), d2), owes_of(rest, t, e, q1, q2, nm, ga, da, gb, db, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), Tr.u_of(tock(t, e, x, u)), M.right(Nat.is_le(Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa), da), S.settles(L.seen(rest, 0n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{ga, da}, Fe.due_of(v1_of(Tr.u_of(tock(t, e, x, u))), ga, da, An.b1_of(x), oa)), d1), M.right(Nat.is_le(Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob), db), S.settles(L.seen(rest, 1n, plant_of(e, q1, q2, nm), Tr.state(Tr.u_of(tock(t, e, x, u)))), R.Rate{gb, db}, Fe.due_of(v2_of(Tr.u_of(tock(t, e, x, u))), gb, db, An.b2_of(x), ob)), d2))))

def owes_fair(+w: +List<S.Haul>, +t: M.Timing, +e: Tr.Gear, +q1: R.Rate, +q2: R.Rate, +nm: Nat, +ga: Nat, +da: Nat, +gb: Nat, +db: Nat, +u: Tr.U, fair: L.Fair([R.Rate{ga, da}, R.Rate{gb, db}], w, plant_of(e, q1, q2, nm), Tr.state(u))) -> Owes(w, t, e, ga, da, gb, db, 0n, 0n, u):
  +ev = {An.both_settle(S.settles(L.seen(w, 0n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{ga, da}, 0n), S.settles(L.seen(w, 1n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{gb, db}, 0n), R.Rate{ga, da}, R.Rate{gb, db}, w, plant_of(e, q1, q2, nm), Tr.state(u), {==}, {==}, fair) : M.Both(M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{gb, db}, 0n)))}
  owes_of(w, t, e, q1, q2, nm, ga, da, gb, db, 0n, 0n, u, T.first(M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{gb, db}, 0n)), ev), T.second(M.Yes(S.settles(L.seen(w, 0n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{ga, da}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(e, q1, q2, nm), Tr.state(u)), R.Rate{gb, db}, 0n)), ev))

# ---- The claim ----

def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(Nat.mul(4n, a), n)), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, Nat.add(s, 0n)), 3963n)))) -> T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(1n+p, 3963n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(1n+p, 3963n)))
  +h2 = {(%A.add_zero(s) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, _), 3963n))); h) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, s), 3963n)))}
  An.end_four(a, 1n+p, n, s, Nat.mul(1n+p, 3963n), Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 3963n)), A.le_trans(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.mul(80n, s), 3963n)), Nat.mul(3n, Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 3963n))), h2, An.assoc_l(3n, 1n+p, Nat.add(Nat.mul(80n, s), 3963n))),
    Two.same_l(Nat.mul(1n+p, Nat.add(Nat.mul(80n, s), 3963n)), Nat.add(Nat.mul(1n+p, Nat.mul(80n, s)), Nat.mul(1n+p, 3963n)), Two.split_mul(1n+p, Nat.mul(80n, s), 3963n)))

def end_W(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.mul(Nat.mul(4n, a), n)), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(Nat.add(s, 0n), 2240n)))) -> T.Le(Nat.mul(Nat.mul(80n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(Nat.mul(60n, 1n+p), 2240n))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : T.Le(Nat.mul(Nat.mul(80n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(Nat.mul(60n, 1n+p), 2240n)))
  +h2 = {(%A.add_zero(s) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(_, 2240n))); h) : T.Le(Nat.mul(Nat.mul(4n, a), n), Nat.mul(Nat.mul(3n, 1n+p), Nat.add(s, 2240n)))}
  An.end_wk(a, 1n+p, n, s, 2240n, h2)

# Three mixers owe at most three ticks of work a tick, at 9 / 4 blast compound a second.
def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{9n, 3n})) -> T.Le(Nat.mul(4n, a), Nat.mul(3n, Nat.mul(3n, 1n+p))):
  T.lin(T.Claim{T.Times{4n, T.V{0n}}, T.Times{3n, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{9n, T.Plus{T.K{1n}, T.V{1n}}}}], [a, p, Nat.mul(a, 4n)], (A.le_of_eq(Nat.mul(4n, a), Nat.mul(a, 4n), A.mul_comm(4n, a)), (le, Unit{})), {==})

# The mixers' two numbers are the ones of BlastClock.
def run_same(t: M.Timing, +l: B.Luck, +q1: R.Rate, +q2: R.Rate) -> {Tr.emb(Tr.run0(t, l, q1, q2)) == Tr.emb(Tr.Run{Tr.Env{Tr.gear(t, l), R.per_tick(q1), R.per_tick(q2)}, Tr.u0()}) : G.Live}:
  match t:
    case M.Nominal{}:
      {==}
    case M.Float{}:
      {==}

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.

def out_sold.at(+w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{9n, 3n}), +ow: Owes(w, M.Nominal{}, Tr.gear(M.Nominal{}, l), en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, Tr.u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~G.report, w, plant_of(Tr.gear(M.Nominal{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), 0n), Tr.state(Tr.u0())))), Nat.mul(1n+p, 3963n))):
  %Equal.sym(Nat, L.gained(~G.report, w, plant_of(Tr.gear(M.Nominal{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), 0n), Tr.state(Tr.u0())), sells(w, M.Nominal{}, Tr.gear(M.Nominal{}, l), Tr.u0()), gain_sil(w, M.Nominal{}, Tr.gear(M.Nominal{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), Tr.u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(1n+p, 3963n)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, sells(w, M.Nominal{}, Tr.gear(M.Nominal{}, l), Tr.u0()))), Nat.mul(1n+p, 3963n)), end_K(a, p, S.ticks(w), sells(w, M.Nominal{}, Tr.gear(M.Nominal{}, l), Tr.u0()),
    beh(w, Tr.gear(M.Nominal{}, l), geared(M.Nominal{}, l), Nat.mul(3n, 1n+p), Nat.mul(4n, a), 0n, en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, 0n, 0n, Tr.u0(), rate_fits(a, p, le), An.low_rate(en, ed, tc), An.low_rate(fn, fd, ts), An.sup_two(a, p, en, ed, hc), An.sup_two(a, p, fn, fd, hs), ow, good0(M.Nominal{}, Nat.mul(3n, 1n+p), Nat.mul(4n, a), An.sixty(ed), An.sixty(fd)))))

def out_sold(+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{9n, 3n})) -> L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), G.init(G.Job{Rs.blast_compound(), Tr.three_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), M.Nominal{}, l})):
  %Equal.sym(G.Live, G.init(G.Job{Rs.blast_compound(), Tr.three_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), M.Nominal{}, l}), Tr.emb(Tr.run0(M.Nominal{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Tr.init_eq(M.Nominal{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), _)
  %Equal.sym(G.Live, Tr.emb(Tr.run0(M.Nominal{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Tr.emb(Tr.Run{Tr.Env{Tr.gear(M.Nominal{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, Tr.u0()}), run_same(M.Nominal{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, An.guard(en, ed, fn, fd), _)
  (Nat.mul(1n+p, 3963n), +w => fair => out_sold.at(w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le,
    owes_fair(w, M.Nominal{}, Tr.gear(M.Nominal{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), 0n, en, An.sixty(ed), fn, An.sixty(fd), Tr.u0(), fair)))

def out_work.at(+w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{9n, 3n}), +ow: Owes(w, M.Float{}, Tr.gear(M.Float{}, l), en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, Tr.u0())) ->
    I.covers(Nat.mul(Nat.mul(80n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~(y => L.work(y)), w, plant_of(Tr.gear(M.Float{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), 10n), Tr.state(Tr.u0())))), Nat.mul(Nat.mul(60n, 1n+p), 2240n))):
  %Equal.sym(Nat, L.gained(~(y => L.work(y)), w, plant_of(Tr.gear(M.Float{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), 10n), Tr.state(Tr.u0())), toils(w, M.Float{}, Tr.gear(M.Float{}, l), Tr.u0()), gain_work(w, M.Float{}, Tr.gear(M.Float{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), Tr.u0())) :
    I.covers(Nat.mul(Nat.mul(80n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(Nat.mul(60n, 1n+p), 2240n)))
  A.covers_of_le(Nat.mul(Nat.mul(80n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, toils(w, M.Float{}, Tr.gear(M.Float{}, l), Tr.u0()))), Nat.mul(Nat.mul(60n, 1n+p), 2240n)), end_W(a, p, S.ticks(w), toils(w, M.Float{}, Tr.gear(M.Float{}, l), Tr.u0()),
    toil(w, Tr.gear(M.Float{}, l), geared(M.Float{}, l), Nat.mul(3n, 1n+p), Nat.mul(4n, a), 0n, en, An.sixty(ed), fn, An.sixty(fd), 0n, 0n, 0n, 0n, Tr.u0(), rate_fits(a, p, le), An.low_rate(en, ed, tc), An.low_rate(fn, fd, ts), An.sup_two(a, p, en, ed, hc), An.sup_two(a, p, fn, fd, hs), ow, good0(M.Float{}, Nat.mul(3n, 1n+p), Nat.mul(4n, a), An.sixty(ed), An.sixty(fd)))))

def out_work(+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +tc: R.Le(R.Rate{en, ed}, R.Rate{11n, 0n}), +ts: R.Le(R.Rate{fn, fd}, R.Rate{11n, 0n}), +le: R.Le(R.Rate{a, p}, R.Rate{9n, 3n})) -> L.sure_from(~(y => L.work(y)), R.per_tick(L.times(R.Rate{80n, 0n}, R.Rate{a, p})), 1n, An.guard(en, ed, fn, fd), G.aim(10n, G.init(G.Job{Rs.blast_compound(), Tr.three_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), M.Float{}, l}))):
  %Equal.sym(G.Live, G.init(G.Job{Rs.blast_compound(), Tr.three_fed(R.Rate{cn, cd}, R.Rate{sn, sd}), M.Float{}, l}), Tr.emb(Tr.run0(M.Float{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Tr.init_eq(M.Float{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~(y => L.work(y)), R.per_tick(L.times(R.Rate{80n, 0n}, R.Rate{a, p})), 1n, An.guard(en, ed, fn, fd), G.aim(10n, _))
  %Equal.sym(G.Live, Tr.emb(Tr.run0(M.Float{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})), Tr.emb(Tr.Run{Tr.Env{Tr.gear(M.Float{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, Tr.u0()}), run_same(M.Float{}, l, R.Rate{cn, cd}, R.Rate{sn, sd})) : L.sure_from(~(y => L.work(y)), R.per_tick(L.times(R.Rate{80n, 0n}, R.Rate{a, p})), 1n, An.guard(en, ed, fn, fd), G.aim(10n, _))
  (Nat.mul(Nat.mul(60n, 1n+p), 2240n), +w => fair => out_work.at(w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le,
    owes_fair(w, M.Float{}, Tr.gear(M.Float{}, l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), 10n, en, An.sixty(ed), fn, An.sixty(fd), Tr.u0(), fair)))

# The 6x3 with three mixers: 18 tiles, cost 176.
def trio() -> U.Print:
  U.Print{18n, 176n, Tr.three_fed(R.Rate{9n, 3n}, R.Rate{9n, 3n})}

def Meets(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(trio())), rs, Rs.blast_compound(), r, G.tiles_of(U.base_of(trio())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.blast_compound(), r, 1n, L.asked(L.supplied(U.base_of(trio()), gs)), U.begin(Rs.blast_compound(), trio(), rs, M.Nominal{}, l), U.begin(Rs.blast_compound(), trio(), rs, M.Float{}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{9n, 3n}), +h: Meets([x, y], r), +g: Meets([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+g1, +g2) = g
      (+hc, +tc) = g1
      (+g3, +g4) = g2
      (+hs, +ts) = g3
      (out_sold(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), (out_work(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, tc, ts, le), Unit{}))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{9n, 3n}), +h: Meets(rs, r), +g: Meets(gs, r)) -> Held(rs, gs, r, l):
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

# The 6x3 with three mixers keeps up at any rate up to 2.25 blast compound a second, for every
# arrival pattern of spore pods and pyratite that keeps the guarantee and every luck: under
# Nominal timing it delivers, under Float the mixers do the work for it.
law trio_any:
  U.AnyUp(Rs.blast_compound(), trio(), R.Rate{9n, 3n})

def trio_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
