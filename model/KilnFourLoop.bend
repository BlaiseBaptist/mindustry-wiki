import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./KilnFourOven.bend as Kn
import ./KilnFourLine.bend as Ln
import ./KilnFourOrder.bend as Od
import ./KilnFour.bend as Fr
import ./KilnTrioOven.bend as Ov3
import ./KilnTrioBelt.bend as Bt
import ./KilnPairOven.bend as Ov1
import ./KilnTrio.bend as Tr
import ./TwoRuns.bend as Two
import ./KilnClock.bend as K

# What holds after each update of a tick in the 6x4 with four kilns, in any order of the
# updates (run_ok): the lines hold what the feeds left, the kilns did four ticks of work or
# there is a reason, and the metaglass gets out before the next.
# Written by explore/metaglass/four/loop4.py.


# ---- The ledger of a tick ----

# The kiln was updated v times, and did w ticks of work.
def Oven(+t: M.Timing, +p: U32, +c: Nat, +w: Nat, +v: Nat) -> Data:
  M.Both(K.Clk(t, c, p), T.Le(w, Nat.mul(2n, v)))

def oven_clk(+t: M.Timing, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p, c, w, v)) -> K.Clk(t, c, p):
  (+a, b) = h
  a

def oven_none(+t: M.Timing, +p: U32, +c: Nat, +w: Nat, +v: Nat, +v0: T.Le(v, 0n), +h: Oven(t, p, c, w, v)) -> T.Le(w, 0n):
  (a, +b) = h
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [w, v], (b, (v0, (v0, Unit{}))), {==})

# As much work as updates, or a reason: no power yet, little lead or little sand.
def Lack(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat) -> Data:
  Either<&2, &2, T.Le(v, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(nc, 33n), T.Le(ns, 33n)>>>

def lack_go(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +nc9: Nat, +ns9: Nat, +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +h: Lack(warm, v, w, nc, ns)) -> Lack(warm, v, w, nc9, ns9):
  match h:
    case Inl{z}:
      Inl{z}
    case Inr{Inl{z}}:
      Inr{Inl{z}}
    case Inr{Inr{Inl{+z}}}:
      Inr{Inr{Inl{A.le_trans(nc9, nc, 33n, lc, z)}}}
    case Inr{Inr{Inr{+z}}}:
      Inr{Inr{Inr{A.le_trans(ns9, ns, 33n, ls, z)}}}

# a1, s1: what the kiln has left. wx: the work it did.
def lack_bake(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +v9: Nat, +w9: Nat, +nc9: Nat, +ns9: Nat, +a1: Nat, +s1: Nat, +wx: Nat, +hv: T.Le(v9, 1n+v), +hw: T.Le(Nat.add(wx, w), w9),
  +la: T.Le(nc9, Nat.add(a1, 33n)), +lb: T.Le(ns9, Nat.add(s1, 33n)), +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +y: Ov3.Why(warm, a1, s1, wx), +h: Lack(warm, v, w, nc, ns)) -> Lack(warm, v9, w9, nc9, ns9):
  match y h:
    case Inl{+y} Inl{+z}:
      Inl{T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{2n}}], [v9, w9, wx], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{4n}}], [v9, wx, w9, v, w], (hv, (hw, (z, Unit{}))), {==}) : T.Le(Nat.add(v9, wx), Nat.add(w9, 1n))}, (y, Unit{})), {==})}
    case Inr{Inl{y}} Inl{z}:
      Inr{Inl{y}}
    case Inr{Inr{Inl{+y}}} Inl{z}:
      Inr{Inr{Inl{T.lin(T.Claim{T.V{0n}, T.K{33n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{33n}}}, T.Claim{T.V{1n}, T.K{0n}}], [nc9, a1], (la, (y, Unit{})), {==})}}}
    case Inr{Inr{Inr{+y}}} Inl{z}:
      Inr{Inr{Inr{T.lin(T.Claim{T.V{0n}, T.K{33n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{33n}}}, T.Claim{T.V{1n}, T.K{0n}}], [ns9, s1], (lb, (y, Unit{})), {==})}}}
    case y Inr{Inl{z}}:
      Inr{Inl{z}}
    case y Inr{Inr{Inl{+z}}}:
      Inr{Inr{Inl{A.le_trans(nc9, nc, 33n, lc, z)}}}
    case y Inr{Inr{Inr{+z}}}:
      Inr{Inr{Inr{A.le_trans(ns9, ns, 33n, ls, z)}}}

# No kiln that had its turn keeps metaglass in vain.
def Dues(+fire: Bool, +v: Nat, +mi: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(v, 0n), Ov3.Due(fire, mi, k)>

def due_more(fire: Bool, +mi: Nat, +k: Nat, +k1: Nat, +le: T.Le(k, k1), +h: Ov3.Due(fire, mi, k)) -> Ov3.Due(fire, mi, k1):
  match fire:
    case True{}:
      match h:
        case Inl{+a}:
          Inl{A.le_trans(1n, k, k1, a, le)}
        case Inr{a}:
          Inr{a}
    case False{}:
      Unit{}

def dues_more(+fire: Bool, +v: Nat, +mi: Nat, +k: Nat, +k1: Nat, +le: T.Le(k, k1), +h: Dues(fire, v, mi, k)) -> Dues(fire, v, mi, k1):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{due_more(fire, mi, k, k1, le, a)}

# The outlet belt's visit.
def reach_b_down(tt: Nat, d: Nat, +q: Nat, +k: Nat, +first: T.Le(d, 0n), +h: Ov3.Reach_b(tt, d, q, k)) -> Ov3.Reach_b(A.pred(tt), 1n+d, q, k):
  match tt d h:
    case 0n d h:
      Inl{{==}}
    case 1n+(+tt) d Inl{a}:
      Two.is_clash(Ov3.Reach_b(tt, 1n+d, q, k), a)
    case 1n+(+tt) +d Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{3n}, T.V{2n}}}], [tt, d, Ov1.far_off(q, k)], (a, Unit{}), {==})}

# ---- The whole print in a tick ----
#
# tk: the tick. m, l: the kilns owe l / m of a tick each tick. q: ticks until the kilns push out
# what waits. jc, js, hc, hs, gc, gs: see Line, for lead and sand. s0: metaglass that left the
# print before this tick. h0: all the metaglass, c0: the ticks that the crafts still took, when the tick began.
# u: updates that the loop has left. Of the state after some updates it holds that there are c1, c2, ... with:
def Loop(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +u: Nat, x: Fr.St) -> Data:
  match x:
    case Fr.St{Fr.Z{Fr.Pot{+a1, +a2, +a3, +a4, +fl}, Fr.Pot{+s1, +s2, +s3, +s4, +fs}, Tr.Bl{+b6, +lo6, +n6}, Tr.Bl{+b7, +lo7, +n7}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Kl{+m4, +p4, +t4}, Tr.Bl{+b4, +lo4, +n4}, Tr.Bl{+b5, +lo5, +n5}, +n11, +n12}, +done, +todo, +sold, +lost}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +c3 => Sigma<&2, &2, Nat, +c4 => Sigma<&2, &2, Nat, +w1 => Sigma<&2, &2, Nat, +w2 => Sigma<&2, &2, Nat, +w3 => Sigma<&2, &2, Nat, +w4 => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +ta => Sigma<&2, &2, Nat, +ka => Sigma<&2, &2, Nat, +tb => Sigma<&2, &2, Nat, +kb => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => M.Both(Oven(t, p1, c1, w1, Od.total(0n, done)), M.Both(Oven(t, p2, c2, w2, Od.total(1n, done)), M.Both(Oven(t, p3, c3, w3, Od.total(2n, done)), M.Both(Oven(t, p4, c4, w4, Od.total(3n, done)), M.Both(Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), M.Both(Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), M.Both(Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), M.Both(Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), M.Both(Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), M.Both(Bt.Far_s(ta, b4, lo4), M.Both(Ov3.Reach_b(ta, Od.total(4n, done), q, ka), M.Both(Ov3.Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done))), M.Both(Bt.Far_s(tb, b5, lo5), M.Both(Ov3.Reach_b(tb, Od.total(5n, done), q, kb), M.Both(Ov3.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done))), M.Both(Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), M.Both(Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), M.Both(Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), M.Both(Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), M.Both({lost == False{} : Bool}, Od.Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, todo)))))))))))))))))))))>>>>>>>>>>>>>>>

def loop8(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 8n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, 8n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn8(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))

def loop9(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 9n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, 9n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn9(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))

def loop10(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 10n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, 10n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn10(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))

def loop13(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 13n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, 13n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn13(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))

def loop14(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 14n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, 14n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn14(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))

def rs11(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 11n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.rest(gone, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, Two.nap(n11), n12}, 11n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_sleep11(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn11(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))

def rs12(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 12n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.rest(gone, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, Two.nap(n12)}, 12n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_sleep12(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn12(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od))))))))))))))))))))))))))))))))))))

def line_same(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Fr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +ln: Ln.Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Two.Same(Nat.add(Nat.add(Ln.stock(k), Two.size(b)), r), j):
  (+a, +l1) = ln
  (+b1, +l2) = l1
  (+c, +l3) = l2
  (+d1, +s) = l3
  s

def line_less6(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Fr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +k1: Fr.Pot, +b1: Two.Pos, +lo1: U32, +e1: Nat, +r: Nat, +d: Nat, +d1: Nat, +ln: Ln.Line(m, l, h, j, g, k, b, lo, e, r, d), +l1: Ln.Line(m, l, h, j, g, k1, b1, lo1, e1, r, d1)) -> T.Le(Nat.add(Ln.stock(k1), Two.size(b1)), Nat.add(Ln.stock(k), Two.size(b))):
  +x = {line_same(m, l, h, j, g, k, b, lo, e, r, d, ln) : Two.Same(Nat.add(Nat.add(Ln.stock(k), Two.size(b)), r), j)}
  +y = {line_same(m, l, h, j, g, k1, b1, lo1, e1, r, d1, l1) : Two.Same(Nat.add(Nat.add(Ln.stock(k1), Two.size(b1)), r), j)}
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}], [Nat.add(Ln.stock(k1), Two.size(b1)), Nat.add(Ln.stock(k), Two.size(b)), j, r], (Two.same_r(Nat.add(Nat.add(Ln.stock(k), Two.size(b)), r), j, x), (Two.same_l(Nat.add(Nat.add(Ln.stock(k1), Two.size(b1)), r), j, y), Unit{})), {==})

def put6(o: Fr.Out, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ln: Ln.Lined(m, l, hc, jc, gc, r, Od.total(6n, done), o), +k_old: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_ov1: Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p3, c3, w3, Od.total(2n, done)), +k_ov4: Oven(t, p4, c4, w4, Od.total(3n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fa: Bt.Far_s(ta, b4, lo4), +k_ra: Ov3.Reach_b(ta, Od.total(4n, done), q, ka), +k_oa: Ov3.Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done))), +k_fb: Bt.Far_s(tb, b5, lo5), +k_rb: Ov3.Reach_b(tb, Od.total(5n, done), q, kb), +k_ob: Ov3.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_d4: Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 6n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_l(o, s1, s2, s3, s4, fs, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, rs, sold, lost)):
  match o:
    case Fr.Out{Fr.Pot{+x1, +x2, +x3, +x4, +fx}, +bx, +lx}:
      (+ex, +l1) = ln
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ex, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (l1, (k_ls, (lack_go(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7)), Nat.add(Nat.add(Nat.add(Nat.add(x1, x2), x3), x4), Two.size(bx)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7)), line_less6(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, Fr.Pot{x1, x2, x3, x4, fx}, bx, lx, ex, r, Od.total(6n, done), 1n+Od.total(6n, done), k_old, l1), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), k_lk), (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn6(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))))

def rs6(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n6), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{Two.P0{}, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 6n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.rest(gone, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n6)}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, 6n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      +fi = {Od.ord_first6(u, b4, n4, b5, n5, Two.P0{}, n6, b7, n7, done, rs, od) : T.Le(Od.total(6n, done), 0n)}
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (0n, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (Ln.line_empty(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, lo6, ec, r, Od.total(6n, done), Od.total(6n, done), A.le_trans(Od.total(6n, done), 0n, 1n, fi, {==}), tc, k_lc), (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_sleep6(u, b4, n4, b5, n5, Two.P0{}, n6, b7, n7, done, rs, Two.nap(n6), is_, od))))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      +fi = {Od.ord_first6(u, b4, n4, b5, n5, Two.P0{}, n6, b7, n7, done, rs, od) : T.Le(Od.total(6n, done), 0n)}
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (0n, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (Ln.line_empty(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, lo6, ec, r, Od.total(6n, done), 1n+Od.total(6n, done), fi, tc, k_lc), (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn6(u, b4, n4, b5, n5, Two.P0{}, n6, b7, n7, done, rs, Two.P0{}, Two.nap(n6), is_, od))))))))))))))))))))))))))))))))))))

def loop6(b6: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 6n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_l(b6, n6, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, rs, sold, lost)):
  match b6:
    case Two.P0{}:
      rs6(Nat.is_eq(Two.nap(n6), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put6(Fr.mv1(True{}, Fr.Pot{a1, a2, a3, a4, fl}, M.lead(p, Tr.fast(), M.one())), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Two.P1{p}, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es,
        Ln.line_went(Fr.mv1(True{}, Fr.Pot{a1, a2, a3, a4, fl}, M.lead(p, Tr.fast(), M.one())), Od.total(6n, done), m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P1{p}, lo6, ec, r, Od.ord_first6(u, b4, n4, b5, n5, Two.P1{p}, n6, b7, n7, done, rs, od), hl, tc, uc,
          Ln.went1(True{}, ec, Fr.Pot{a1, a2, a3, a4, fl}, p, lo6, Ln.line_fits(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P1{p}, lo6, ec, r, Od.total(6n, done), k_lc), Ln.line_belt(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P1{p}, lo6, ec, r, Od.total(6n, done), k_lc)), k_lc), k_lc, k_ov1, k_ov2, k_ov3, k_ov4, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put6(Fr.mv2(True{}, Fr.Pot{a1, a2, a3, a4, fl}, M.lead(p, Tr.fast(), M.one()), qq), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Two.P2{p, qq}, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es,
        Ln.line_went(Fr.mv2(True{}, Fr.Pot{a1, a2, a3, a4, fl}, M.lead(p, Tr.fast(), M.one()), qq), Od.total(6n, done), m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P2{p, qq}, lo6, ec, r, Od.ord_first6(u, b4, n4, b5, n5, Two.P2{p, qq}, n6, b7, n7, done, rs, od), hl, tc, uc,
          Ln.went2(True{}, ec, Fr.Pot{a1, a2, a3, a4, fl}, p, qq, lo6, Ln.line_fits(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P2{p, qq}, lo6, ec, r, Od.total(6n, done), k_lc), Ln.line_belt(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P2{p, qq}, lo6, ec, r, Od.total(6n, done), k_lc)), k_lc), k_lc, k_ov1, k_ov2, k_ov3, k_ov4, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put6(Fr.mv3(True{}, Fr.Pot{a1, a2, a3, a4, fl}, M.lead(p, Tr.fast(), M.one()), qq, rr), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Two.P3{p, qq, rr}, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es,
        Ln.line_went(Fr.mv3(True{}, Fr.Pot{a1, a2, a3, a4, fl}, M.lead(p, Tr.fast(), M.one()), qq, rr), Od.total(6n, done), m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P3{p, qq, rr}, lo6, ec, r, Od.ord_first6(u, b4, n4, b5, n5, Two.P3{p, qq, rr}, n6, b7, n7, done, rs, od), hl, tc, uc,
          Ln.went3(True{}, ec, Fr.Pot{a1, a2, a3, a4, fl}, p, qq, rr, lo6, Ln.line_fits(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P3{p, qq, rr}, lo6, ec, r, Od.total(6n, done), k_lc), Ln.line_belt(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Two.P3{p, qq, rr}, lo6, ec, r, Od.total(6n, done), k_lc)), k_lc), k_lc, k_ov1, k_ov2, k_ov3, k_ov4, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)

def put7(o: Fr.Out, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ln: Ln.Lined(m, l, hs, js, gs, r, Od.total(7n, done), o), +k_old: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_ov1: Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p3, c3, w3, Od.total(2n, done)), +k_ov4: Oven(t, p4, c4, w4, Od.total(3n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fa: Bt.Far_s(ta, b4, lo4), +k_ra: Ov3.Reach_b(ta, Od.total(4n, done), q, ka), +k_oa: Ov3.Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done))), +k_fb: Bt.Far_s(tb, b5, lo5), +k_rb: Ov3.Reach_b(tb, Od.total(5n, done), q, kb), +k_ob: Ov3.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_d4: Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 7n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_s(o, a1, a2, a3, a4, fl, Tr.Bl{b6, lo6, n6}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, rs, sold, lost)):
  match o:
    case Fr.Out{Fr.Pot{+x1, +x2, +x3, +x4, +fx}, +bx, +lx}:
      (+ex, +l1) = ln
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (ex, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (l1, (lack_go(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7)), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(x1, x2), x3), x4), Two.size(bx)), A.le_refl(Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6))), line_less6(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, Fr.Pot{x1, x2, x3, x4, fx}, bx, lx, ex, r, Od.total(7n, done), 1n+Od.total(7n, done), k_old, l1), k_lk), (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn7(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))))

def rs7(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n7), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{Two.P0{}, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 7n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.rest(gone, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n7)}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, 7n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      +fi = {Od.ord_first7(u, b4, n4, b5, n5, b6, n6, Two.P0{}, n7, done, rs, od) : T.Le(Od.total(7n, done), 0n)}
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (0n, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (Ln.line_empty(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, lo7, es, r, Od.total(7n, done), Od.total(7n, done), A.le_trans(Od.total(7n, done), 0n, 1n, fi, {==}), ts, k_ls), (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_sleep7(u, b4, n4, b5, n5, b6, n6, Two.P0{}, n7, done, rs, Two.nap(n7), is_, od))))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      +fi = {Od.ord_first7(u, b4, n4, b5, n5, b6, n6, Two.P0{}, n7, done, rs, od) : T.Le(Od.total(7n, done), 0n)}
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (0n, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (Ln.line_empty(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, lo7, es, r, Od.total(7n, done), 1n+Od.total(7n, done), fi, ts, k_ls), (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn7(u, b4, n4, b5, n5, b6, n6, Two.P0{}, n7, done, rs, Two.P0{}, Two.nap(n7), is_, od))))))))))))))))))))))))))))))))))))

def loop7(b7: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 7n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_s(b7, n7, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, rs, sold, lost)):
  match b7:
    case Two.P0{}:
      rs7(Nat.is_eq(Two.nap(n7), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put7(Fr.mv1(False{}, Fr.Pot{s1, s2, s3, s4, fs}, M.lead(p, Tr.fast(), M.one())), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, Two.P1{p}, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es,
        Ln.line_went(Fr.mv1(False{}, Fr.Pot{s1, s2, s3, s4, fs}, M.lead(p, Tr.fast(), M.one())), Od.total(7n, done), m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P1{p}, lo7, es, r, Od.ord_first7(u, b4, n4, b5, n5, b6, n6, Two.P1{p}, n7, done, rs, od), hl, ts, us,
          Ln.went1(False{}, es, Fr.Pot{s1, s2, s3, s4, fs}, p, lo7, Ln.line_fits(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P1{p}, lo7, es, r, Od.total(7n, done), k_ls), Ln.line_belt(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P1{p}, lo7, es, r, Od.total(7n, done), k_ls)), k_ls), k_ls, k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put7(Fr.mv2(False{}, Fr.Pot{s1, s2, s3, s4, fs}, M.lead(p, Tr.fast(), M.one()), qq), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, Two.P2{p, qq}, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es,
        Ln.line_went(Fr.mv2(False{}, Fr.Pot{s1, s2, s3, s4, fs}, M.lead(p, Tr.fast(), M.one()), qq), Od.total(7n, done), m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P2{p, qq}, lo7, es, r, Od.ord_first7(u, b4, n4, b5, n5, b6, n6, Two.P2{p, qq}, n7, done, rs, od), hl, ts, us,
          Ln.went2(False{}, es, Fr.Pot{s1, s2, s3, s4, fs}, p, qq, lo7, Ln.line_fits(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P2{p, qq}, lo7, es, r, Od.total(7n, done), k_ls), Ln.line_belt(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P2{p, qq}, lo7, es, r, Od.total(7n, done), k_ls)), k_ls), k_ls, k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put7(Fr.mv3(False{}, Fr.Pot{s1, s2, s3, s4, fs}, M.lead(p, Tr.fast(), M.one()), qq, rr), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, Two.P3{p, qq, rr}, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es,
        Ln.line_went(Fr.mv3(False{}, Fr.Pot{s1, s2, s3, s4, fs}, M.lead(p, Tr.fast(), M.one()), qq, rr), Od.total(7n, done), m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P3{p, qq, rr}, lo7, es, r, Od.ord_first7(u, b4, n4, b5, n5, b6, n6, Two.P3{p, qq, rr}, n7, done, rs, od), hl, ts, us,
          Ln.went3(False{}, es, Fr.Pot{s1, s2, s3, s4, fs}, p, qq, rr, lo7, Ln.line_fits(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P3{p, qq, rr}, lo7, es, r, Od.total(7n, done), k_ls), Ln.line_belt(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Two.P3{p, qq, rr}, lo7, es, r, Od.total(7n, done), k_ls)), k_ls), k_ls, k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)

def far_s_empty(+tt: Nat) -> Bt.Far_s(tt, Two.P0{}, M.one()):
  (0n, ((Unit{}, Bt.low_one_s()), A.zero_le(tt)))

def put4(o: Tr.Sold, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +sn: Bt.Near_s(Nat.add(sold, Two.size(b4)), ta, o), +k_ov1: Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p3, c3, w3, Od.total(2n, done)), +k_ov4: Oven(t, p4, c4, w4, Od.total(3n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fa: Bt.Far_s(ta, b4, lo4), +k_ra: Ov3.Reach_b(ta, Od.total(4n, done), q, ka), +k_oa: Ov3.Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done))), +k_fb: Bt.Far_s(tb, b5, lo5), +k_rb: Ov3.Reach_b(tb, Od.total(5n, done), q, kb), +k_ob: Ov3.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_d4: Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 4n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_o1(o, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, rs, lost)):
  match o:
    case Tr.Sold{+x, +bx, +lx}:
      (+sm, +fr) = sn
      (+sm1, +sm2) = sm
      (+gl1, +gl2) = k_gl
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (A.pred(ta), (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{7n}, T.V{3n}}, T.Plus{T.Plus{T.V{8n}, T.V{5n}}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.V{8n}}, T.Plus{T.V{2n}, T.V{4n}}}], [h0, r, x, s0, Two.size(bx), Two.size(b5), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4))), sold, Two.size(b4)], (gl1, (sm2, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.Plus{T.V{8n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{7n}, T.V{8n}}}], [x, s0, Two.size(bx), Two.size(b5), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4))), h0, r, sold, Two.size(b4)], (gl2, (sm1, Unit{})), {==})), (fr, (reach_b_down(ta, Od.total(4n, done), q, ka, Od.ord_first4(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), k_ra), (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn4(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))))

def rs4(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n4), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{Two.P0{}, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 4n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.rest(gone, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n4)}, Tr.Bl{b5, lo5, n5}, n11, n12}, 4n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (0n, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (far_s_empty(0n), (Inl{{==}}, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_sleep4(u, Two.P0{}, n4, b5, n5, b6, n6, b7, n7, done, rs, Two.nap(n4), is_, od))))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (0n, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (far_s_empty(0n), (Inl{{==}}, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn4(u, Two.P0{}, n4, b5, n5, b6, n6, b7, n7, done, rs, Two.P0{}, Two.nap(n4), is_, od))))))))))))))))))))))))))))))))))))

def loop4(b4: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 4n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_o1(b4, n4, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, rs, sold, lost)):
  match b4:
    case Two.P0{}:
      rs4(Nat.is_eq(Two.nap(n4), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put4(Tr.sell(43003360, sold, Two.P1{p}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, Two.P1{p}, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, Bt.sell_ok(Two.P1{p}, sold, ta, lo4, k_fa), k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put4(Tr.sell(43003360, sold, Two.P2{p, qq}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, Two.P2{p, qq}, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, Bt.sell_ok(Two.P2{p, qq}, sold, ta, lo4, k_fa), k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put4(Tr.sell(43003360, sold, Two.P3{p, qq, rr}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, Two.P3{p, qq, rr}, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, Bt.sell_ok(Two.P3{p, qq, rr}, sold, ta, lo4, k_fa), k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)

def put5(o: Tr.Sold, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +sn: Bt.Near_s(Nat.add(sold, Two.size(b5)), tb, o), +k_ov1: Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p3, c3, w3, Od.total(2n, done)), +k_ov4: Oven(t, p4, c4, w4, Od.total(3n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fa: Bt.Far_s(ta, b4, lo4), +k_ra: Ov3.Reach_b(ta, Od.total(4n, done), q, ka), +k_oa: Ov3.Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done))), +k_fb: Bt.Far_s(tb, b5, lo5), +k_rb: Ov3.Reach_b(tb, Od.total(5n, done), q, kb), +k_ob: Ov3.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_d4: Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 5n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_o2(o, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, n11, n12, done, rs, lost)):
  match o:
    case Tr.Sold{+x, +bx, +lx}:
      (+sm, +fr) = sn
      (+sm1, +sm2) = sm
      (+gl1, +gl2) = k_gl
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (A.pred(tb), (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{7n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{8n}}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.V{8n}}, T.Plus{T.V{2n}, T.V{5n}}}], [h0, r, x, s0, Two.size(b4), Two.size(bx), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4))), sold, Two.size(b5)], (gl1, (sm2, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{8n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{7n}, T.V{8n}}}], [x, s0, Two.size(b4), Two.size(bx), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4))), h0, r, sold, Two.size(b5)], (gl2, (sm1, Unit{})), {==})), (k_fa, (k_ra, (k_oa, (fr, (reach_b_down(tb, Od.total(5n, done), q, kb, Od.ord_first5(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), k_rb), (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn5(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))))

def rs5(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n5), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{Two.P0{}, lo5, n5}, n11, n12}, done, 5n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.rest(gone, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n5)}, n11, n12}, 5n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (0n, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (far_s_empty(0n), (Inl{{==}}, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_sleep5(u, b4, n4, Two.P0{}, n5, b6, n6, b7, n7, done, rs, Two.nap(n5), is_, od))))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (0n, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (far_s_empty(0n), (Inl{{==}}, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, Od.ord_turn5(u, b4, n4, Two.P0{}, n5, b6, n6, b7, n7, done, rs, Two.P0{}, Two.nap(n5), is_, od))))))))))))))))))))))))))))))))))))

def loop5(b5: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 5n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_o2(b5, n5, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, n11, n12, done, rs, sold, lost)):
  match b5:
    case Two.P0{}:
      rs5(Nat.is_eq(Two.nap(n5), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, lo5, n5, n11, n12, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put5(Tr.sell(43003360, sold, Two.P1{p}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, Two.P1{p}, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, Bt.sell_ok(Two.P1{p}, sold, tb, lo5, k_fb), k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put5(Tr.sell(43003360, sold, Two.P2{p, qq}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, Two.P2{p, qq}, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, Bt.sell_ok(Two.P2{p, qq}, sold, tb, lo5, k_fb), k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      put5(Tr.sell(43003360, sold, Two.P3{p, qq, rr}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, Two.P3{p, qq, rr}, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, Bt.sell_ok(Two.P3{p, qq, rr}, sold, tb, lo5, k_fb), k_ov1, k_ov2, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_d4, k_nl, od)

# The kilns' numbers and lists are as they should be.
def Geared(+t: M.Timing, +e: Fr.Gear) -> Data:
  M.Both({Fr.gain(e) == K.gain_of(t) : U32}, M.Both({Fr.mark(e) == K.full_of(t) : U32}, M.Both(M.Yes(Ov3.has0(Fr.nest_a(e))), M.Both(M.Yes(Ov3.has0(Fr.nest_b(e))), M.Both(M.Yes(Ov3.has0(Fr.nest_c(e))), M.Yes(Ov3.has0(Fr.nest_d(e))))))))

def bake0(o: Tr.Kv, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +wz: T.Le(w1, 0n), +of_c: Ln.Fits(Fr.Pot{a1, a2, a3, a4, fl}), +of_s: Ln.Fits(Fr.Pot{s1, s2, s3, s4, fs}), +bk: Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a1, s1, m1, c1, b4, n4, rs, o), +k_ov2: Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p3, c3, w3, Od.total(2n, done)), +k_ov4: Oven(t, p4, c4, w4, Od.total(3n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fb: Bt.Far_s(tb, b5, lo5), +k_rb: Ov3.Reach_b(tb, Od.total(5n, done), q, kb), +k_ob: Ov3.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done))), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_d4: Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 0n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_A(o, a2, a3, a4, fl, s2, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, sold, lost)):
  match o:
    case Tr.Kv{+ax, +sx, Tr.Kl{+mx, +px, +tn}, Tr.Bl{+bx, +lx, +nx}, +rx}:
      (+cf1, +cf) = of_c
      (+cf2, +cfr) = cf
      (+cf3, +cf4) = cfr
      (+sf1, +sf) = of_s
      (+sf2, +sfr) = sf
      (+sf3, +sf4) = sfr
      (+kx, +j1) = bk
      (+tx, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4) = j3
      (+r1, +j5) = j4
      (+wk, +j6) = j5
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+ra, +i3) = i2
      (+ra1, +ra2) = ra
      (+rs_, +i4) = i3
      (+rs1, +rs2) = rs_
      (+rg, +i5) = i4
      (+rg1, +rg2) = rg
      (+rc, +why) = i5
      (+rc1, +rc2) = rc
      (+fr, +j7) = j6
      (+rx_, +j8) = j7
      (+rm, +j9) = j8
      (+more, +j10) = j9
      (+due, +wok) = j10
      (+kp1, +kp2) = k_kp
      (+gl1, +gl2) = k_gl
      (cx, (c2, (c3, (c4, (wx, (w2, (w3, (w4, (Nat.add(r1, r), (tx, (kx, (tb, (kb, (ec, (es, ((cl, T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{2n}}], [wx, Od.total(0n, done)], (wx2, Unit{}), {==})), (k_ov2, (k_ov3, (k_ov4, (Ln.line_bake(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{ax, a2, a3, a4, fl}, b6, lo6, ec, r, r1, Od.total(6n, done), (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, r1, a1], (ra1, (cf1, Unit{})), {==}), (cf2, (cf3, cf4))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{5n}}], [ax, a2, a3, a4, r1, a1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}], [a1, a2, a3, a4, ax, r1], (ra2, Unit{}), {==})), k_lc), (Ln.line_bake(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Fr.Pot{sx, s2, s3, s4, fs}, b7, lo7, es, r, r1, Od.total(7n, done), (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, r1, s1], (rs1, (sf1, Unit{})), {==}), (sf2, (sf3, sf4))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{5n}}], [sx, s2, s3, s4, r1, s1], (rs1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}], [s1, s2, s3, s4, sx, r1], (rs2, Unit{}), {==})), k_ls), (lack_bake(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7)), Nat.add(1n+Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(wx, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(ax, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(sx, s2), s3), s4), Two.size(b7)), ax, sx, wx, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [], [Od.total(0n, done), Od.total(1n, done), Od.total(2n, done), Od.total(3n, done)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [wx, w1, w2, w3, w4], (wz, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{0n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{3n}, T.K{10n}}], [ax, a2, a3, a4, Two.size(b6)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [a2, a3, Two.size(b6)], (Two.size_most(b6), (cf2, (cf3, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(a2, a3), Two.size(b6)), 23n)}, (cf4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{0n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{3n}, T.K{10n}}], [sx, s2, s3, s4, Two.size(b7)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [s2, s3, Two.size(b7)], (Two.size_most(b7), (sf2, (sf3, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(s2, s3), Two.size(b7)), 23n)}, (sf4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [ax, a2, a3, a4, Two.size(b6), a1, r1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [sx, s2, s3, s4, Two.size(b7), s1, r1], (rs1, Unit{}), {==}), why, k_lk), ((T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, [T.Claim{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{11n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{12n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{12n}}, T.Plus{T.V{3n}, T.V{7n}}}, T.Claim{T.V{11n}, T.K{0n}}], [r1, r, c0, wx, w2, w3, w4, cx, c2, c3, c4, w1, c1], (kp1, (rc1, (wz, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.Times{30n, T.Plus{T.V{8n}, T.V{9n}}}, T.V{10n}}}, [T.Claim{T.Plus{T.Plus{T.V{11n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{12n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.Times{30n, T.V{9n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.Times{30n, T.V{8n}}, T.V{12n}}}], [wx, w2, w3, w4, cx, c2, c3, c4, r1, r, c0, w1, c1], (kp2, (rc2, Unit{})), {==})), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{10n}, T.V{5n}}, T.Plus{T.V{11n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, T.Claim{T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{1n}}, T.Plus{T.V{6n}, T.V{4n}}}], [h0, r1, r, Nat.add(sold, s0), Two.size(bx), Two.size(b5), mx, m2, m3, m4, Two.size(b4), m1], (gl1, (rg1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{10n}, T.V{2n}}, T.Plus{T.V{11n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{8n}}}], [Nat.add(sold, s0), Two.size(bx), Two.size(b5), mx, m2, m3, m4, h0, r1, r, Two.size(b4), m1], (gl2, (rg2, Unit{})), {==})), (fr, (rx_, (Ov3.room_b_to(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m2))), Nat.add(cx, 1n), Nat.add(c2, Od.total(1n, done)), Nat.add(kx, Nat.mul(2n, Nat.add(mx, m2))), Nat.add(cx, 1n+Od.total(0n, done)), Nat.add(c2, Od.total(1n, done)), A.le_refl(Nat.add(kx, Nat.mul(2n, Nat.add(mx, m2)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [cx, Od.total(0n, done)], Unit{}, {==}), A.le_refl(Nat.add(c2, Od.total(1n, done))), rm), (k_fb, (k_rb, (k_ob, (Inr{due}, (dues_more(B.fire_of(tk), Od.total(1n, done), m2, ka, kx, more, k_d2), (k_d3, (k_d4, (k_nl, Od.ord_woken4(u, b4, n4, b5, n5, b6, n6, b7, n7, 0n <> done, rs, bx, nx, rx, wok, Od.ord_turn0(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od)))))))))))))))))))))))))))))))))))))

def loop0(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Fr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 0n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_A(a1, s1, Tr.Kl{m1, p1, t1}, Tr.Bl{b4, lo4, n4}, a2, a3, a4, fl, s2, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b5, lo5, n5}, n11, n12, e, tk, done, rs, sold, lost)):
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +g4) = g3
  (+gc_, +gd_) = g4
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  +kl = {Kn.kiln_b(4n, tk, t, q, ka, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a1, s1, m1, c1, b4, n4, rs, ta, lo4, p1, t1, Fr.nest_a(e), True{}, M.middle(), {==}, ga, oven_clk(t, p1, c1, w1, Od.total(0n, done), k_ov1), q0, Od.ord_low4(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 0n <> rs, od), q4, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{1n}}], [c2, Od.total(1n, done)], (K.clk_le(t, c2, p2, oven_clk(t, p2, c2, w2, Od.total(1n, done), k_ov2)), (Od.ord_low1(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 0n <> rs, od), Unit{})), {==}), k_fa, k_ra, Ov3.room_b_to(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done)), Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), c1, Nat.add(c2, Od.total(1n, done)), A.le_refl(Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{1n}, T.K{0n}}], [c1, Od.total(0n, done)], (Od.ord_first0(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), Unit{}), {==}), A.le_refl(Nat.add(c2, Od.total(1n, done))), k_oa)) :
    Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a1, s1, m1, c1, b4, n4, rs, Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, K.gain_of(t), K.full_of(t), Fr.nest_a(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n))}
  bake0(Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, Fr.gain(e), Fr.mark(e), Fr.nest_a(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, oven_none(t, p1, c1, w1, Od.total(0n, done), Od.ord_first0(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), k_ov1), Ln.line_fits(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done), k_lc), Ln.line_fits(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done), k_ls),
    (%Equal.sym(U32, Fr.gain(e), K.gain_of(t), eg) : Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a1, s1, m1, c1, b4, n4, rs, Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, _, Fr.mark(e), Fr.nest_a(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n)); (%Equal.sym(U32, Fr.mark(e), K.full_of(t), em) : Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a1, s1, m1, c1, b4, n4, rs, Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, K.gain_of(t), _, Fr.nest_a(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n)); kl)), k_ov2, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fb, k_rb, k_ob, k_d2, k_d3, k_d4, k_nl, od)

def bake1(o: Tr.Kv, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +wz: T.Le(w2, 0n), +of_c: Ln.Fits(Fr.Pot{a1, a2, a3, a4, fl}), +of_s: Ln.Fits(Fr.Pot{s1, s2, s3, s4, fs}), +bk: Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m1, Nat.add(c1, Od.total(0n, done)), a2, s2, m2, c2, b4, n4, rs, o), +k_ov1: Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov3: Oven(t, p3, c3, w3, Od.total(2n, done)), +k_ov4: Oven(t, p4, c4, w4, Od.total(3n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fb: Bt.Far_s(tb, b5, lo5), +k_rb: Ov3.Reach_b(tb, Od.total(5n, done), q, kb), +k_ob: Ov3.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_d4: Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 1n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_B(o, a1, a3, a4, fl, s1, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b5, lo5, n5}, n11, n12, done, sold, lost)):
  match o:
    case Tr.Kv{+ax, +sx, Tr.Kl{+mx, +px, +tn}, Tr.Bl{+bx, +lx, +nx}, +rx}:
      (+cf1, +cf) = of_c
      (+cf2, +cfr) = cf
      (+cf3, +cf4) = cfr
      (+sf1, +sf) = of_s
      (+sf2, +sfr) = sf
      (+sf3, +sf4) = sfr
      (+kx, +j1) = bk
      (+tx, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4) = j3
      (+r1, +j5) = j4
      (+wk, +j6) = j5
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+ra, +i3) = i2
      (+ra1, +ra2) = ra
      (+rs_, +i4) = i3
      (+rs1, +rs2) = rs_
      (+rg, +i5) = i4
      (+rg1, +rg2) = rg
      (+rc, +why) = i5
      (+rc1, +rc2) = rc
      (+fr, +j7) = j6
      (+rx_, +j8) = j7
      (+rm, +j9) = j8
      (+more, +j10) = j9
      (+due, +wok) = j10
      (+kp1, +kp2) = k_kp
      (+gl1, +gl2) = k_gl
      (c1, (cx, (c3, (c4, (w1, (wx, (w3, (w4, (Nat.add(r1, r), (tx, (kx, (tb, (kb, (ec, (es, (k_ov1, ((cl, T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{2n}}], [wx, Od.total(1n, done)], (wx2, Unit{}), {==})), (k_ov3, (k_ov4, (Ln.line_bake(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{a1, ax, a3, a4, fl}, b6, lo6, ec, r, r1, Od.total(6n, done), (cf1, (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, r1, a2], (ra1, (cf2, Unit{})), {==}), (cf3, cf4))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}], [a1, ax, a3, a4, r1, a2], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}}], [a1, a2, a3, a4, ax, r1], (ra2, Unit{}), {==})), k_lc), (Ln.line_bake(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Fr.Pot{s1, sx, s3, s4, fs}, b7, lo7, es, r, r1, Od.total(7n, done), (sf1, (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, r1, s2], (rs1, (sf2, Unit{})), {==}), (sf3, sf4))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}], [s1, sx, s3, s4, r1, s2], (rs1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}}], [s1, s2, s3, s4, sx, r1], (rs2, Unit{}), {==})), k_ls), (lack_bake(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7)), Nat.add(Od.total(0n, done), Nat.add(1n+Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(wx, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, ax), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, sx), s3), s4), Two.size(b7)), ax, sx, wx, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [], [Od.total(0n, done), Od.total(1n, done), Od.total(2n, done), Od.total(3n, done)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [wx, w1, w2, w3, w4], (wz, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{1n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{3n}, T.K{10n}}], [a1, ax, a3, a4, Two.size(b6)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [a1, a3, Two.size(b6)], (Two.size_most(b6), (cf1, (cf3, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(a1, a3), Two.size(b6)), 23n)}, (cf4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{1n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{3n}, T.K{10n}}], [s1, sx, s3, s4, Two.size(b7)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [s1, s3, Two.size(b7)], (Two.size_most(b7), (sf1, (sf3, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(s1, s3), Two.size(b7)), 23n)}, (sf4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{5n}}], [a1, ax, a3, a4, Two.size(b6), a2, r1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.V{5n}}], [s1, sx, s3, s4, Two.size(b7), s2, r1], (rs1, Unit{}), {==}), why, k_lk), ((T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, [T.Claim{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{11n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{12n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{12n}}, T.Plus{T.V{4n}, T.V{8n}}}, T.Claim{T.V{11n}, T.K{0n}}], [r1, r, c0, w1, wx, w3, w4, c1, cx, c3, c4, w2, c2], (kp1, (rc1, (wz, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.Times{30n, T.Plus{T.V{8n}, T.V{9n}}}, T.V{10n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{11n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{12n}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.Times{30n, T.V{9n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.Times{30n, T.V{8n}}, T.V{12n}}}], [w1, wx, w3, w4, c1, cx, c3, c4, r1, r, c0, w2, c2], (kp2, (rc2, Unit{})), {==})), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{10n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{11n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, T.Claim{T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{1n}}, T.Plus{T.V{7n}, T.V{4n}}}], [h0, r1, r, Nat.add(sold, s0), Two.size(bx), Two.size(b5), m1, mx, m3, m4, Two.size(b4), m2], (gl1, (rg1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{10n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{11n}, T.Plus{T.V{5n}, T.V{6n}}}}}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{8n}}}], [Nat.add(sold, s0), Two.size(bx), Two.size(b5), m1, mx, m3, m4, h0, r1, r, Two.size(b4), m2], (gl2, (rg2, Unit{})), {==})), (fr, (rx_, (Ov3.room_b_to(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m1))), Nat.add(c1, Od.total(0n, done)), Nat.add(cx, 1n), Nat.add(kx, Nat.mul(2n, Nat.add(m1, mx))), Nat.add(c1, Od.total(0n, done)), Nat.add(cx, 1n+Od.total(1n, done)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{2n}, T.V{1n}}}}}, [], [kx, m1, mx], Unit{}, {==}), A.le_refl(Nat.add(c1, Od.total(0n, done))), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [cx, Od.total(1n, done)], Unit{}, {==}), Ov3.room_b_swap(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m1))), Nat.add(cx, 1n), Nat.add(c1, Od.total(0n, done)), rm)), (k_fb, (k_rb, (k_ob, (dues_more(B.fire_of(tk), Od.total(0n, done), m1, ka, kx, more, k_d1), (Inr{due}, (k_d3, (k_d4, (k_nl, Od.ord_woken4(u, b4, n4, b5, n5, b6, n6, b7, n7, 1n <> done, rs, bx, nx, rx, wok, Od.ord_turn1(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od)))))))))))))))))))))))))))))))))))))

def loop1(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Fr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 1n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_B(a2, s2, Tr.Kl{m2, p2, t2}, Tr.Bl{b4, lo4, n4}, a1, a3, a4, fl, s1, s3, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b5, lo5, n5}, n11, n12, e, tk, done, rs, sold, lost)):
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +g4) = g3
  (+gc_, +gd_) = g4
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  +kl = {Kn.kiln_b(4n, tk, t, q, ka, Od.total(4n, done), m1, Nat.add(c1, Od.total(0n, done)), a2, s2, m2, c2, b4, n4, rs, ta, lo4, p2, t2, Fr.nest_b(e), False{}, 0, {==}, gb, oven_clk(t, p2, c2, w2, Od.total(1n, done), k_ov2), q0, Od.ord_low4(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 1n <> rs, od), q4, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{1n}}], [c1, Od.total(0n, done)], (K.clk_le(t, c1, p1, oven_clk(t, p1, c1, w1, Od.total(0n, done), k_ov1)), (Od.ord_low0(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 1n <> rs, od), Unit{})), {==}), k_fa, k_ra, Ov3.room_b_swap(q, Nat.add(ka, Nat.mul(2n, Nat.add(m2, m1))), Nat.add(c1, Od.total(0n, done)), c2, Ov3.room_b_to(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done)), Nat.add(ka, Nat.mul(2n, Nat.add(m2, m1))), Nat.add(c1, Od.total(0n, done)), c2, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{2n}, T.V{1n}}}}}, [], [ka, m2, m1], Unit{}, {==}), A.le_refl(Nat.add(c1, Od.total(0n, done))), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{1n}, T.K{0n}}], [c2, Od.total(1n, done)], (Od.ord_first1(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), Unit{}), {==}), k_oa))) :
    Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m1, Nat.add(c1, Od.total(0n, done)), a2, s2, m2, c2, b4, n4, rs, Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, K.gain_of(t), K.full_of(t), Fr.nest_b(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n))}
  bake1(Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, Fr.gain(e), Fr.mark(e), Fr.nest_b(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, oven_none(t, p2, c2, w2, Od.total(1n, done), Od.ord_first1(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), k_ov2), Ln.line_fits(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done), k_lc), Ln.line_fits(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done), k_ls),
    (%Equal.sym(U32, Fr.gain(e), K.gain_of(t), eg) : Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m1, Nat.add(c1, Od.total(0n, done)), a2, s2, m2, c2, b4, n4, rs, Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, _, Fr.mark(e), Fr.nest_b(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n)); (%Equal.sym(U32, Fr.mark(e), K.full_of(t), em) : Kn.Baked_b(4n, t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(4n, done), m1, Nat.add(c1, Od.total(0n, done)), a2, s2, m2, c2, b4, n4, rs, Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, K.gain_of(t), _, Fr.nest_b(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n)); kl)), k_ov1, k_ov3, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fb, k_rb, k_ob, k_d1, k_d3, k_d4, k_nl, od)

def bake2(o: Tr.Kv, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +wz: T.Le(w3, 0n), +of_c: Ln.Fits(Fr.Pot{a1, a2, a3, a4, fl}), +of_s: Ln.Fits(Fr.Pot{s1, s2, s3, s4, fs}), +bk: Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m4, Nat.add(c4, Od.total(3n, done)), a3, s3, m3, c3, b5, n5, rs, o), +k_ov1: Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov4: Oven(t, p4, c4, w4, Od.total(3n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fa: Bt.Far_s(ta, b4, lo4), +k_ra: Ov3.Reach_b(ta, Od.total(4n, done), q, ka), +k_oa: Ov3.Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), +k_d4: Dues(B.fire_of(tk), Od.total(3n, done), m4, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 2n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_C(o, a1, a2, a4, fl, s1, s2, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, n11, n12, done, sold, lost)):
  match o:
    case Tr.Kv{+ax, +sx, Tr.Kl{+mx, +px, +tn}, Tr.Bl{+bx, +lx, +nx}, +rx}:
      (+cf1, +cf) = of_c
      (+cf2, +cfr) = cf
      (+cf3, +cf4) = cfr
      (+sf1, +sf) = of_s
      (+sf2, +sfr) = sf
      (+sf3, +sf4) = sfr
      (+kx, +j1) = bk
      (+tx, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4) = j3
      (+r1, +j5) = j4
      (+wk, +j6) = j5
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+ra, +i3) = i2
      (+ra1, +ra2) = ra
      (+rs_, +i4) = i3
      (+rs1, +rs2) = rs_
      (+rg, +i5) = i4
      (+rg1, +rg2) = rg
      (+rc, +why) = i5
      (+rc1, +rc2) = rc
      (+fr, +j7) = j6
      (+rx_, +j8) = j7
      (+rm, +j9) = j8
      (+more, +j10) = j9
      (+due, +wok) = j10
      (+kp1, +kp2) = k_kp
      (+gl1, +gl2) = k_gl
      (c1, (c2, (cx, (c4, (w1, (w2, (wx, (w4, (Nat.add(r1, r), (ta, (ka, (tx, (kx, (ec, (es, (k_ov1, (k_ov2, ((cl, T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{2n}}], [wx, Od.total(2n, done)], (wx2, Unit{}), {==})), (k_ov4, (Ln.line_bake(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{a1, a2, ax, a4, fl}, b6, lo6, ec, r, r1, Od.total(6n, done), (cf1, (cf2, (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, r1, a3], (ra1, (cf3, Unit{})), {==}), cf4))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}], [a1, a2, ax, a4, r1, a3], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{2n}, T.Plus{T.V{4n}, T.V{5n}}}], [a1, a2, a3, a4, ax, r1], (ra2, Unit{}), {==})), k_lc), (Ln.line_bake(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Fr.Pot{s1, s2, sx, s4, fs}, b7, lo7, es, r, r1, Od.total(7n, done), (sf1, (sf2, (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, r1, s3], (rs1, (sf3, Unit{})), {==}), sf4))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}], [s1, s2, sx, s4, r1, s3], (rs1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{2n}, T.Plus{T.V{4n}, T.V{5n}}}], [s1, s2, s3, s4, sx, r1], (rs2, Unit{}), {==})), k_ls), (lack_bake(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7)), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(1n+Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(wx, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), ax), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), sx), s4), Two.size(b7)), ax, sx, wx, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [], [Od.total(0n, done), Od.total(1n, done), Od.total(2n, done), Od.total(3n, done)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{4n}}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [wx, w1, w2, w3, w4], (wz, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{2n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{3n}, T.K{10n}}], [a1, a2, ax, a4, Two.size(b6)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [a1, a2, Two.size(b6)], (Two.size_most(b6), (cf1, (cf2, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(a1, a2), Two.size(b6)), 23n)}, (cf4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{2n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{3n}, T.K{10n}}], [s1, s2, sx, s4, Two.size(b7)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [s1, s2, Two.size(b7)], (Two.size_most(b7), (sf1, (sf2, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(s1, s2), Two.size(b7)), 23n)}, (sf4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.V{5n}}], [a1, a2, ax, a4, Two.size(b6), a3, r1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.V{5n}}], [s1, s2, sx, s4, Two.size(b7), s3, r1], (rs1, Unit{}), {==}), why, k_lk), ((T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, [T.Claim{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{11n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{12n}, T.V{10n}}}}}}, T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{12n}}, T.Plus{T.V{5n}, T.V{9n}}}, T.Claim{T.V{11n}, T.K{0n}}], [r1, r, c0, w1, w2, wx, w4, c1, c2, cx, c4, w3, c3], (kp1, (rc1, (wz, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.Times{30n, T.Plus{T.V{8n}, T.V{9n}}}, T.V{10n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{11n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{12n}, T.V{7n}}}}}, T.Plus{T.Times{30n, T.V{9n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.Plus{T.Times{30n, T.V{8n}}, T.V{12n}}}], [w1, w2, wx, w4, c1, c2, cx, c4, r1, r, c0, w3, c3], (kp2, (rc2, Unit{})), {==})), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{10n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{11n}, T.V{9n}}}}}}}, T.Claim{T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{1n}}, T.Plus{T.V{8n}, T.V{5n}}}], [h0, r1, r, Nat.add(sold, s0), Two.size(b4), Two.size(bx), m1, m2, mx, m4, Two.size(b5), m3], (gl1, (rg1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{10n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{11n}, T.V{6n}}}}}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{8n}}}], [Nat.add(sold, s0), Two.size(b4), Two.size(bx), m1, m2, mx, m4, h0, r1, r, Two.size(b5), m3], (gl2, (rg2, Unit{})), {==})), (k_fa, (k_ra, (k_oa, (fr, (rx_, (Ov3.room_b_to(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m4))), Nat.add(cx, 1n), Nat.add(c4, Od.total(3n, done)), Nat.add(kx, Nat.mul(2n, Nat.add(mx, m4))), Nat.add(cx, 1n+Od.total(2n, done)), Nat.add(c4, Od.total(3n, done)), A.le_refl(Nat.add(kx, Nat.mul(2n, Nat.add(mx, m4)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [cx, Od.total(2n, done)], Unit{}, {==}), A.le_refl(Nat.add(c4, Od.total(3n, done))), rm), (k_d1, (k_d2, (Inr{due}, (dues_more(B.fire_of(tk), Od.total(3n, done), m4, kb, kx, more, k_d4), (k_nl, Od.ord_woken5(u, b4, n4, b5, n5, b6, n6, b7, n7, 2n <> done, rs, bx, nx, rx, wok, Od.ord_turn2(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od)))))))))))))))))))))))))))))))))))))

def loop2(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Fr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 2n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_C(a3, s3, Tr.Kl{m3, p3, t3}, Tr.Bl{b5, lo5, n5}, a1, a2, a4, fl, s1, s2, s4, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, n11, n12, e, tk, done, rs, sold, lost)):
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +g4) = g3
  (+gc_, +gd_) = g4
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  +kl = {Kn.kiln_b(5n, tk, t, q, kb, Od.total(5n, done), m4, Nat.add(c4, Od.total(3n, done)), a3, s3, m3, c3, b5, n5, rs, tb, lo5, p3, t3, Fr.nest_c(e), True{}, M.middle(), {==}, gc_, oven_clk(t, p3, c3, w3, Od.total(2n, done), k_ov3), q0, Od.ord_low5(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 2n <> rs, od), q4, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{1n}}], [c4, Od.total(3n, done)], (K.clk_le(t, c4, p4, oven_clk(t, p4, c4, w4, Od.total(3n, done), k_ov4)), (Od.ord_low3(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 2n <> rs, od), Unit{})), {==}), k_fb, k_rb, Ov3.room_b_to(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done)), Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), c3, Nat.add(c4, Od.total(3n, done)), A.le_refl(Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{1n}, T.K{0n}}], [c3, Od.total(2n, done)], (Od.ord_first2(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), Unit{}), {==}), A.le_refl(Nat.add(c4, Od.total(3n, done))), k_ob)) :
    Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m4, Nat.add(c4, Od.total(3n, done)), a3, s3, m3, c3, b5, n5, rs, Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, K.gain_of(t), K.full_of(t), Fr.nest_c(e), True{}, Tr.Bl{b5, lo5, n5}, rs, M.middle(), 5n))}
  bake2(Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, Fr.gain(e), Fr.mark(e), Fr.nest_c(e), True{}, Tr.Bl{b5, lo5, n5}, rs, M.middle(), 5n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, oven_none(t, p3, c3, w3, Od.total(2n, done), Od.ord_first2(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), k_ov3), Ln.line_fits(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done), k_lc), Ln.line_fits(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done), k_ls),
    (%Equal.sym(U32, Fr.gain(e), K.gain_of(t), eg) : Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m4, Nat.add(c4, Od.total(3n, done)), a3, s3, m3, c3, b5, n5, rs, Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, _, Fr.mark(e), Fr.nest_c(e), True{}, Tr.Bl{b5, lo5, n5}, rs, M.middle(), 5n)); (%Equal.sym(U32, Fr.mark(e), K.full_of(t), em) : Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m4, Nat.add(c4, Od.total(3n, done)), a3, s3, m3, c3, b5, n5, rs, Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, K.gain_of(t), _, Fr.nest_c(e), True{}, Tr.Bl{b5, lo5, n5}, rs, M.middle(), 5n)); kl)), k_ov1, k_ov2, k_ov4, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_d1, k_d2, k_d4, k_nl, od)

def bake3(o: Tr.Kv, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +w4: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +wz: T.Le(w4, 0n), +of_c: Ln.Fits(Fr.Pot{a1, a2, a3, a4, fl}), +of_s: Ln.Fits(Fr.Pot{s1, s2, s3, s4, fs}), +bk: Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m3, Nat.add(c3, Od.total(2n, done)), a4, s4, m4, c4, b5, n5, rs, o), +k_ov1: Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(c1, Nat.add(c2, Nat.add(c3, c4))))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b4), Two.size(b5)), Nat.add(m1, Nat.add(m2, Nat.add(m3, m4)))))), +k_fa: Bt.Far_s(ta, b4, lo4), +k_ra: Ov3.Reach_b(ta, Od.total(4n, done), q, ka), +k_oa: Ov3.Room_b(q, Nat.add(ka, Nat.mul(2n, Nat.add(m1, m2))), Nat.add(c1, Od.total(0n, done)), Nat.add(c2, Od.total(1n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 3n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.put_D(o, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b4, lo4, n4}, n11, n12, done, sold, lost)):
  match o:
    case Tr.Kv{+ax, +sx, Tr.Kl{+mx, +px, +tn}, Tr.Bl{+bx, +lx, +nx}, +rx}:
      (+cf1, +cf) = of_c
      (+cf2, +cfr) = cf
      (+cf3, +cf4) = cfr
      (+sf1, +sf) = of_s
      (+sf2, +sfr) = sf
      (+sf3, +sf4) = sfr
      (+kx, +j1) = bk
      (+tx, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4) = j3
      (+r1, +j5) = j4
      (+wk, +j6) = j5
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+ra, +i3) = i2
      (+ra1, +ra2) = ra
      (+rs_, +i4) = i3
      (+rs1, +rs2) = rs_
      (+rg, +i5) = i4
      (+rg1, +rg2) = rg
      (+rc, +why) = i5
      (+rc1, +rc2) = rc
      (+fr, +j7) = j6
      (+rx_, +j8) = j7
      (+rm, +j9) = j8
      (+more, +j10) = j9
      (+due, +wok) = j10
      (+kp1, +kp2) = k_kp
      (+gl1, +gl2) = k_gl
      (c1, (c2, (c3, (cx, (w1, (w2, (w3, (wx, (Nat.add(r1, r), (ta, (ka, (tx, (kx, (ec, (es, (k_ov1, (k_ov2, (k_ov3, ((cl, T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{2n}}], [wx, Od.total(3n, done)], (wx2, Unit{}), {==})), (Ln.line_bake(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{a1, a2, a3, ax, fl}, b6, lo6, ec, r, r1, Od.total(6n, done), (cf1, (cf2, (cf3, T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, r1, a4], (ra1, (cf4, Unit{})), {==})))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}], [a1, a2, a3, ax, r1, a4], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}], [a1, a2, a3, a4, ax, r1], (ra2, Unit{}), {==})), k_lc), (Ln.line_bake(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, Fr.Pot{s1, s2, s3, sx, fs}, b7, lo7, es, r, r1, Od.total(7n, done), (sf1, (sf2, (sf3, T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, r1, s4], (rs1, (sf4, Unit{})), {==})))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}], [s1, s2, s3, sx, r1, s4], (rs1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}], [s1, s2, s3, s4, sx, r1], (rs2, Unit{}), {==})), k_ls), (lack_bake(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, w4))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), a4), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), s4), Two.size(b7)), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Nat.add(Od.total(2n, done), 1n+Od.total(3n, done)))), Nat.add(w1, Nat.add(w2, Nat.add(w3, wx))), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), ax), Two.size(b6)), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), sx), Two.size(b7)), ax, sx, wx, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [], [Od.total(0n, done), Od.total(1n, done), Od.total(2n, done), Od.total(3n, done)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [wx, w1, w2, w3, w4], (wz, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{3n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{2n}, T.K{10n}}], [a1, a2, a3, ax, Two.size(b6)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [a1, a2, Two.size(b6)], (Two.size_most(b6), (cf1, (cf2, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(a1, a2), Two.size(b6)), 23n)}, (cf3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{3n}, T.K{33n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.K{23n}}, T.Claim{T.V{2n}, T.K{10n}}], [s1, s2, s3, sx, Two.size(b7)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [s1, s2, Two.size(b7)], (Two.size_most(b7), (sf1, (sf2, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(s1, s2), Two.size(b7)), 23n)}, (sf3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{5n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{3n}, T.V{6n}}, T.V{5n}}], [a1, a2, a3, ax, Two.size(b6), a4, r1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{5n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{3n}, T.V{6n}}, T.V{5n}}], [s1, s2, s3, sx, Two.size(b7), s4, r1], (rs1, Unit{}), {==}), why, k_lk), ((T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}}, [T.Claim{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{11n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{12n}}}}}}, T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{12n}}, T.Plus{T.V{6n}, T.V{10n}}}, T.Claim{T.V{11n}, T.K{0n}}], [r1, r, c0, w1, w2, w3, wx, c1, c2, c3, cx, w4, c4], (kp1, (rc1, (wz, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, T.Plus{T.Times{30n, T.Plus{T.V{8n}, T.V{9n}}}, T.V{10n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{11n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{12n}}}}}, T.Plus{T.Times{30n, T.V{9n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{3n}, T.V{7n}}, T.Plus{T.Times{30n, T.V{8n}}, T.V{12n}}}], [w1, w2, w3, wx, c1, c2, c3, cx, r1, r, c0, w4, c4], (kp2, (rc2, Unit{})), {==})), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{10n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{11n}}}}}}}, T.Claim{T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{1n}}, T.Plus{T.V{9n}, T.V{5n}}}], [h0, r1, r, Nat.add(sold, s0), Two.size(b4), Two.size(bx), m1, m2, m3, mx, Two.size(b5), m4], (gl1, (rg1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{10n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{11n}}}}}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.Plus{T.V{11n}, T.V{10n}}, T.V{8n}}}], [Nat.add(sold, s0), Two.size(b4), Two.size(bx), m1, m2, m3, mx, h0, r1, r, Two.size(b5), m4], (gl2, (rg2, Unit{})), {==})), (k_fa, (k_ra, (k_oa, (fr, (rx_, (Ov3.room_b_to(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m3))), Nat.add(c3, Od.total(2n, done)), Nat.add(cx, 1n), Nat.add(kx, Nat.mul(2n, Nat.add(m3, mx))), Nat.add(c3, Od.total(2n, done)), Nat.add(cx, 1n+Od.total(3n, done)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{2n}, T.V{1n}}}}}, [], [kx, m3, mx], Unit{}, {==}), A.le_refl(Nat.add(c3, Od.total(2n, done))), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [cx, Od.total(3n, done)], Unit{}, {==}), Ov3.room_b_swap(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m3))), Nat.add(cx, 1n), Nat.add(c3, Od.total(2n, done)), rm)), (k_d1, (k_d2, (dues_more(B.fire_of(tk), Od.total(2n, done), m3, kb, kx, more, k_d3), (Inr{due}, (k_nl, Od.ord_woken5(u, b4, n4, b5, n5, b6, n6, b7, n7, 3n <> done, rs, bx, nx, rx, wok, Od.ord_turn3(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od)))))))))))))))))))))))))))))))))))))

def loop3(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Fr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, 3n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.turn_D(a4, s4, Tr.Kl{m4, p4, t4}, Tr.Bl{b5, lo5, n5}, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b4, lo4, n4}, n11, n12, e, tk, done, rs, sold, lost)):
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +g4) = g3
  (+gc_, +gd_) = g4
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  +kl = {Kn.kiln_b(5n, tk, t, q, kb, Od.total(5n, done), m3, Nat.add(c3, Od.total(2n, done)), a4, s4, m4, c4, b5, n5, rs, tb, lo5, p4, t4, Fr.nest_d(e), False{}, 0, {==}, gd_, oven_clk(t, p4, c4, w4, Od.total(3n, done), k_ov4), q0, Od.ord_low5(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 3n <> rs, od), q4, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{30n}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{1n}}], [c3, Od.total(2n, done)], (K.clk_le(t, c3, p3, oven_clk(t, p3, c3, w3, Od.total(2n, done), k_ov3)), (Od.ord_low2(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 3n <> rs, od), Unit{})), {==}), k_fb, k_rb, Ov3.room_b_swap(q, Nat.add(kb, Nat.mul(2n, Nat.add(m4, m3))), Nat.add(c3, Od.total(2n, done)), c4, Ov3.room_b_to(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m4))), Nat.add(c3, Od.total(2n, done)), Nat.add(c4, Od.total(3n, done)), Nat.add(kb, Nat.mul(2n, Nat.add(m4, m3))), Nat.add(c3, Od.total(2n, done)), c4, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{2n}, T.V{1n}}}}}, [], [kb, m4, m3], Unit{}, {==}), A.le_refl(Nat.add(c3, Od.total(2n, done))), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{1n}, T.K{0n}}], [c4, Od.total(3n, done)], (Od.ord_first3(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), Unit{}), {==}), k_ob))) :
    Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m3, Nat.add(c3, Od.total(2n, done)), a4, s4, m4, c4, b5, n5, rs, Tr.mkiln(tk, a4, s4, Tr.Kl{m4, p4, t4}, K.gain_of(t), K.full_of(t), Fr.nest_d(e), False{}, Tr.Bl{b5, lo5, n5}, rs, 0, 5n))}
  bake3(Tr.mkiln(tk, a4, s4, Tr.Kl{m4, p4, t4}, Fr.gain(e), Fr.mark(e), Fr.nest_d(e), False{}, Tr.Bl{b5, lo5, n5}, rs, 0, 5n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, c1, c2, c3, c4, w1, w2, w3, w4, r, ta, ka, tb, kb, ec, es, oven_none(t, p4, c4, w4, Od.total(3n, done), Od.ord_first3(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, od), k_ov4), Ln.line_fits(m, l, hc, jc, gc, Fr.Pot{a1, a2, a3, a4, fl}, b6, lo6, ec, r, Od.total(6n, done), k_lc), Ln.line_fits(m, l, hs, js, gs, Fr.Pot{s1, s2, s3, s4, fs}, b7, lo7, es, r, Od.total(7n, done), k_ls),
    (%Equal.sym(U32, Fr.gain(e), K.gain_of(t), eg) : Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m3, Nat.add(c3, Od.total(2n, done)), a4, s4, m4, c4, b5, n5, rs, Tr.mkiln(tk, a4, s4, Tr.Kl{m4, p4, t4}, _, Fr.mark(e), Fr.nest_d(e), False{}, Tr.Bl{b5, lo5, n5}, rs, 0, 5n)); (%Equal.sym(U32, Fr.mark(e), K.full_of(t), em) : Kn.Baked_b(5n, t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(5n, done), m3, Nat.add(c3, Od.total(2n, done)), a4, s4, m4, c4, b5, n5, rs, Tr.mkiln(tk, a4, s4, Tr.Kl{m4, p4, t4}, K.gain_of(t), _, Fr.nest_d(e), False{}, Tr.Bl{b5, lo5, n5}, rs, 0, 5n)); kl)), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_d1, k_d2, k_d3, k_nl, od)

# Any block's update.
def visit_ok(i: Nat, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Fr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, i <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.mvis(i, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, e, tk, done, rs, sold, lost)):
  match i:
    case 0n:
      loop0(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, e, hg, hy)
    case 1n:
      loop1(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, e, hg, hy)
    case 2n:
      loop2(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, e, hg, hy)
    case 3n:
      loop3(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, e, hg, hy)
    case 4n:
      loop4(b4, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 5n:
      loop5(b5, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 6n:
      loop6(b6, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 7n:
      loop7(b7, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 8n:
      loop8(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 9n:
      loop9(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 10n:
      loop10(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 11n:
      rs11(Nat.is_eq(Two.nap(n11), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 12n:
      rs12(Nat.is_eq(Two.nap(n12), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 13n:
      loop13(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 14n:
      loop14(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, hy)
    case 15n+(+j):
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      Empty.absurd(Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.mvis(15n+j, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, e, tk, done, rs, sold, lost)), Od.ord_none(1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, j, od))

# When the loop is through: nobody is left.
def Through(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, x: Fr.St) -> Data:
  match x:
    case Fr.St{+z, +done, Nil{}, +sold, +lost}:
      Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 0n, Fr.St{z, done, Nil{}, sold, lost})
    case Fr.St{z, done, Con{i, r}, sold, lost}:
      {False{} == True{} : Bool}

def ord_done(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +h: Od.Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{})) -> Od.Ord(0n, 0n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (hlen, {==}))))))))))

def through_ok(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +s4: Nat, +fs: Bool, +b6: Two.Pos, +lo6: U32, +n6: Nat, +b7: Two.Pos, +lo7: U32, +n7: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +m4: Nat, +p4: U32, +t4: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +b5: Two.Pos, +lo5: U32, +n5: Nat, +n11: Nat, +n12: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, u, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, Nil{}, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 0n, Fr.St{Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, done, Nil{}, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+c4, +q_4) = q_3
  (+w1, +q_5) = q_4
  (+w2, +q_6) = q_5
  (+w3, +q_7) = q_6
  (+w4, +q_8) = q_7
  (+r, +q_9) = q_8
  (+ta, +q_10) = q_9
  (+ka, +q_11) = q_10
  (+tb, +q_12) = q_11
  (+kb, +q_13) = q_12
  (+ec, +q_14) = q_13
  (+es, +q_15) = q_14
  (+k_ov1, +q_16) = q_15
  (+k_ov2, +q_17) = q_16
  (+k_ov3, +q_18) = q_17
  (+k_ov4, +q_19) = q_18
  (+k_lc, +q_20) = q_19
  (+k_ls, +q_21) = q_20
  (+k_lk, +q_22) = q_21
  (+k_kp, +q_23) = q_22
  (+k_gl, +q_24) = q_23
  (+k_fa, +q_25) = q_24
  (+k_ra, +q_26) = q_25
  (+k_oa, +q_27) = q_26
  (+k_fb, +q_28) = q_27
  (+k_rb, +q_29) = q_28
  (+k_ob, +q_30) = q_29
  (+k_d1, +q_31) = q_30
  (+k_d2, +q_32) = q_31
  (+k_d3, +q_33) = q_32
  (+k_d4, +q_34) = q_33
  (+k_nl, +od) = q_34
  (c1, (c2, (c3, (c4, (w1, (w2, (w3, (w4, (r, (ta, (ka, (tb, (kb, (ec, (es, (k_ov1, (k_ov2, (k_ov3, (k_ov4, (k_lc, (k_ls, (k_lk, (k_kp, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_d4, (k_nl, ord_done(u, b4, n4, b5, n5, b6, n6, b7, n7, done, od))))))))))))))))))))))))))))))))))))

def ord_out(+b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +i: Nat, +rs: +List<Nat>, +h: Od.Ord(0n, 0n, b4, n4, b5, n5, b6, n6, b7, n7, done, i <> rs)) -> {False{} == True{} : Bool}:
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  hleft

def run_ok(fuel: Nat, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +hl: T.Le(l, Nat.mul(4n, m)), +q4: T.Le(q, 4n), +q0: Ov3.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +uc: T.Le(Nat.mul(30n, jc), hc), +us: T.Le(Nat.mul(30n, js), hs), +e: Fr.Gear, +hg: Geared(t, e), x: Fr.St, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, fuel, x)) -> Through(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, Fr.mrun(fuel, e, tk, x)):
  match fuel x:
    case 0n Fr.St{Fr.Z{Fr.Pot{+a1, +a2, +a3, +a4, +fl}, Fr.Pot{+s1, +s2, +s3, +s4, +fs}, Tr.Bl{+b6, +lo6, +n6}, Tr.Bl{+b7, +lo7, +n7}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Kl{+m4, +p4, +t4}, Tr.Bl{+b4, +lo4, +n4}, Tr.Bl{+b5, +lo5, +n5}, +n11, +n12}, +done, Nil{}, +sold, +lost}:
      hy
    case 0n Fr.St{Fr.Z{Fr.Pot{+a1, +a2, +a3, +a4, +fl}, Fr.Pot{+s1, +s2, +s3, +s4, +fs}, Tr.Bl{+b6, +lo6, +n6}, Tr.Bl{+b7, +lo7, +n7}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Kl{+m4, +p4, +t4}, Tr.Bl{+b4, +lo4, +n4}, Tr.Bl{+b5, +lo5, +n5}, +n11, +n12}, +done, Con{+i, +rs}, +sold, +lost}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+c4, +q_4) = q_3
      (+w1, +q_5) = q_4
      (+w2, +q_6) = q_5
      (+w3, +q_7) = q_6
      (+w4, +q_8) = q_7
      (+r, +q_9) = q_8
      (+ta, +q_10) = q_9
      (+ka, +q_11) = q_10
      (+tb, +q_12) = q_11
      (+kb, +q_13) = q_12
      (+ec, +q_14) = q_13
      (+es, +q_15) = q_14
      (+k_ov1, +q_16) = q_15
      (+k_ov2, +q_17) = q_16
      (+k_ov3, +q_18) = q_17
      (+k_ov4, +q_19) = q_18
      (+k_lc, +q_20) = q_19
      (+k_ls, +q_21) = q_20
      (+k_lk, +q_22) = q_21
      (+k_kp, +q_23) = q_22
      (+k_gl, +q_24) = q_23
      (+k_fa, +q_25) = q_24
      (+k_ra, +q_26) = q_25
      (+k_oa, +q_27) = q_26
      (+k_fb, +q_28) = q_27
      (+k_rb, +q_29) = q_28
      (+k_ob, +q_30) = q_29
      (+k_d1, +q_31) = q_30
      (+k_d2, +q_32) = q_31
      (+k_d3, +q_33) = q_32
      (+k_d4, +q_34) = q_33
      (+k_nl, +od) = q_34
      ord_out(b4, n4, b5, n5, b6, n6, b7, n7, done, i, rs, od)
    case 1n+(+k) Fr.St{Fr.Z{Fr.Pot{+a1, +a2, +a3, +a4, +fl}, Fr.Pot{+s1, +s2, +s3, +s4, +fs}, Tr.Bl{+b6, +lo6, +n6}, Tr.Bl{+b7, +lo7, +n7}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Kl{+m4, +p4, +t4}, Tr.Bl{+b4, +lo4, +n4}, Tr.Bl{+b5, +lo5, +n5}, +n11, +n12}, +done, Nil{}, +sold, +lost}:
      through_ok(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, 1n+k, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, sold, lost, hy)
    case 1n+(+k) Fr.St{Fr.Z{Fr.Pot{+a1, +a2, +a3, +a4, +fl}, Fr.Pot{+s1, +s2, +s3, +s4, +fs}, Tr.Bl{+b6, +lo6, +n6}, Tr.Bl{+b7, +lo7, +n7}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Kl{+m4, +p4, +t4}, Tr.Bl{+b4, +lo4, +n4}, Tr.Bl{+b5, +lo5, +n5}, +n11, +n12}, +done, Con{+i, +rs}, +sold, +lost}:
      run_ok(k, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, e, hg, Fr.mvis(i, Fr.Z{Fr.Pot{a1, a2, a3, a4, fl}, Fr.Pot{s1, s2, s3, s4, fs}, Tr.Bl{b6, lo6, n6}, Tr.Bl{b7, lo7, n7}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Kl{m4, p4, t4}, Tr.Bl{b4, lo4, n4}, Tr.Bl{b5, lo5, n5}, n11, n12}, e, tk, done, rs, sold, lost), visit_ok(i, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, hl, q4, q0, tc, ts, uc, us, k, a1, a2, a3, a4, fl, s1, s2, s3, s4, fs, b6, lo6, n6, b7, lo7, n7, m1, p1, t1, m2, p2, t2, m3, p3, t3, m4, p4, t4, b4, lo4, n4, b5, lo5, n5, n11, n12, done, rs, sold, lost, e, hg, hy))
