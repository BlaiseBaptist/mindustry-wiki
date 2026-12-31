import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./BlastTrioOven.bend as Kn
import ./BlastTrioLine.bend as Ln
import ./BlastTrioOrder.bend as Od
import ./BlastTrioBelt.bend as Bt
import ./BlastPairOven.bend as Ov1
import ./BlastTrio.bend as Tr
import ./TwoRuns.bend as Two
import ./BlastClock.bend as K

# What holds after each update of a tick in the 6x3 with three mixers, in any order of the
# updates (run_ok): the lines hold what the feeds left, the mixers did three ticks of work or
# there is a reason, and the blast compound gets out before the next.
# Written by explore/blast/three/loop3.py.


# ---- The ledger of a tick ----

# The mixer was updated v times, and did w ticks of work. p0: its progress when the tick began.
def Oven(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat) -> Data:
  M.Both(K.Clk(t, c, p), M.Both(T.Le(w, Nat.mul(2n, v)), M.Both(Either<&2, &2, T.Le(1n, v), {p == p0 : U32}>, Ov1.Did(t, w, p0, p))))

def oven_clk(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> K.Clk(t, c, p):
  (+a, b) = h
  a

def oven_none(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +v0: T.Le(v, 0n), +h: Oven(t, p0, p, c, w, v)) -> T.Le(w, 0n):
  (a, +b1) = h
  (+b, b2) = b1
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [w, v], (b, (v0, (v0, Unit{}))), {==})

def oven_most(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> T.Le(w, Nat.mul(2n, v)):
  (a, +b1) = h
  (+b, b2) = b1
  b

def oven_last(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +h: Oven(t, p0, p, c, w, v)) -> Ov1.Did(t, w, p0, p):
  (a, +b1) = h
  (b, +b2) = b1
  (e, +d) = b2
  d

def oven_did.at(+t: M.Timing, +p0: U32, +p: U32, +v: Nat, +wx: Nat, +px: U32, +v0: T.Le(v, 0n), e: Either<&2, &2, T.Le(1n, v), {p == p0 : U32}>, +d: Ov1.Did(t, wx, p, px)) -> Ov1.Did(t, wx, p0, px):
  match e:
    case Inl{+z}:
      Two.is_clash(Ov1.Did(t, wx, p0, px), A.le_trans(1n, v, 0n, z, v0))
    case Inr{+z}:
      %z : Ov1.Did(t, wx, _, px)
      d

def oven_did(+t: M.Timing, +p0: U32, +p: U32, +c: Nat, +w: Nat, +v: Nat, +wx: Nat, +px: U32, +v0: T.Le(v, 0n), +h: Oven(t, p0, p, c, w, v), +d: Ov1.Did(t, wx, p, px)) -> Ov1.Did(t, wx, p0, px):
  (a, +b1) = h
  (b, +b2) = b1
  (+e, b3) = b2
  oven_did.at(t, p0, p, v, wx, px, v0, e, d)

# As much work as updates, or a reason: no power yet, few spore pods or little pyratite.
def Lack(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat) -> Data:
  Either<&2, &2, T.Le(v, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(nc, 23n), T.Le(ns, 23n)>>>

def lack_go(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +nc9: Nat, +ns9: Nat, +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +h: Lack(warm, v, w, nc, ns)) -> Lack(warm, v, w, nc9, ns9):
  match h:
    case Inl{z}:
      Inl{z}
    case Inr{Inl{z}}:
      Inr{Inl{z}}
    case Inr{Inr{Inl{+z}}}:
      Inr{Inr{Inl{A.le_trans(nc9, nc, 23n, lc, z)}}}
    case Inr{Inr{Inr{+z}}}:
      Inr{Inr{Inr{A.le_trans(ns9, ns, 23n, ls, z)}}}

# a1, s1: what the mixer has left. wx: the work it did.
def lack_bake(+warm: Bool, +v: Nat, +w: Nat, +nc: Nat, +ns: Nat, +v9: Nat, +w9: Nat, +nc9: Nat, +ns9: Nat, +a1: Nat, +s1: Nat, +wx: Nat, +hv: T.Le(v9, 1n+v), +hw: T.Le(Nat.add(wx, w), w9),
  +la: T.Le(nc9, Nat.add(a1, 23n)), +lb: T.Le(ns9, Nat.add(s1, 23n)), +lc: T.Le(nc9, nc), +ls: T.Le(ns9, ns), +y: Kn.Why(warm, a1, s1, wx), +h: Lack(warm, v, w, nc, ns)) -> Lack(warm, v9, w9, nc9, ns9):
  match y h:
    case Inl{+y} Inl{+z}:
      Inl{T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{2n}}], [v9, w9, wx], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{4n}}], [v9, wx, w9, v, w], (hv, (hw, (z, Unit{}))), {==}) : T.Le(Nat.add(v9, wx), Nat.add(w9, 1n))}, (y, Unit{})), {==})}
    case Inr{Inl{y}} Inl{z}:
      Inr{Inl{y}}
    case Inr{Inr{Inl{+y}}} Inl{z}:
      Inr{Inr{Inl{T.lin(T.Claim{T.V{0n}, T.K{23n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{23n}}}, T.Claim{T.V{1n}, T.K{0n}}], [nc9, a1], (la, (y, Unit{})), {==})}}}
    case Inr{Inr{Inr{+y}}} Inl{z}:
      Inr{Inr{Inr{T.lin(T.Claim{T.V{0n}, T.K{23n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{23n}}}, T.Claim{T.V{1n}, T.K{0n}}], [ns9, s1], (lb, (y, Unit{})), {==})}}}
    case y Inr{Inl{z}}:
      Inr{Inl{z}}
    case y Inr{Inr{Inl{+z}}}:
      Inr{Inr{Inl{A.le_trans(nc9, nc, 23n, lc, z)}}}
    case y Inr{Inr{Inr{+z}}}:
      Inr{Inr{Inr{A.le_trans(ns9, ns, 23n, ls, z)}}}

# No mixer that had its turn keeps blast compound in vain.
def Dues(+fire: Bool, +v: Nat, +mi: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(v, 0n), Kn.Due(fire, mi, k)>

def due_more(fire: Bool, +mi: Nat, +k: Nat, +k1: Nat, +le: T.Le(k, k1), +h: Kn.Due(fire, mi, k)) -> Kn.Due(fire, mi, k1):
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
def reach_a_down(tt: Nat, d: Nat, +q: Nat, +k: Nat, +first: T.Le(d, 0n), +h: Kn.Reach_a(tt, d, q, k)) -> Kn.Reach_a(A.pred(tt), 1n+d, q, k):
  match tt d h:
    case 0n d h:
      Inl{{==}}
    case 1n+(+tt) d Inl{a}:
      Two.is_clash(Kn.Reach_a(tt, 1n+d, q, k), a)
    case 1n+(+tt) +d Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{17n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{17n}, T.V{2n}}}], [tt, d, Ov1.far_off(q, k)], (a, Unit{}), {==})}

# The outlet belt's visit.
def reach_b_down(tt: Nat, d: Nat, +q: Nat, +k: Nat, +first: T.Le(d, 0n), +h: Kn.Reach_b(tt, d, q, k)) -> Kn.Reach_b(A.pred(tt), 1n+d, q, k):
  match tt d h:
    case 0n d h:
      Inl{{==}}
    case 1n+(+tt) d Inl{a}:
      Two.is_clash(Kn.Reach_b(tt, 1n+d, q, k), a)
    case 1n+(+tt) +d Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{3n}, T.V{2n}}}], [tt, d, Ov1.far_off(q, k)], (a, Unit{}), {==})}

# ---- The whole print in a tick ----
#
# tk: the tick. m, l: the mixers owe l / m of a tick each tick. q: ticks until the mixers push out
# what waits. jc, js, hc, hs, gc, gs: see Line, for spore pods and pyratite. s0: blast compound that left the
# print before this tick. h0: all the blast compound, c0: the ticks that the crafts still took, when the tick began.
# u: updates that the loop has left. Of the state after some updates it holds that there are c1, c2, ... with:
def Loop(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +u: Nat, x: Tr.St) -> Data:
  match x:
    case Tr.St{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +done, +todo, +sold, +lost}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +c3 => Sigma<&2, &2, Nat, +w1 => Sigma<&2, &2, Nat, +w2 => Sigma<&2, &2, Nat, +w3 => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +ta => Sigma<&2, &2, Nat, +ka => Sigma<&2, &2, Nat, +tb => Sigma<&2, &2, Nat, +kb => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => Sigma<&2, &2, Nat, +ov => M.Both(Oven(t, p01, p1, c1, w1, Od.total(0n, done)), M.Both(Oven(t, p02, p2, c2, w2, Od.total(1n, done)), M.Both(Oven(t, p03, p3, c3, w3, Od.total(2n, done)), M.Both(Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), M.Both(Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), M.Both(Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), M.Both(Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), M.Both(K.Over_ok(t, ov), M.Both(Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), M.Both(Two.Far_o(ta, b3, lo3), M.Both(Kn.Reach_a(ta, Od.total(3n, done), q, ka), M.Both(Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), M.Both(Bt.Far_s(tb, b4, lo4), M.Both(Kn.Reach_b(tb, Od.total(4n, done), q, kb), M.Both(Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), M.Both(Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), M.Both(Dues(B.fire_of(tk), Od.total(1n, done), m2, kb), M.Both(Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), M.Both({lost == False{} : Bool}, Od.Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, todo))))))))))))))))))))>>>>>>>>>>>>>>

def loop5(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 5n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, 5n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn5(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))

def loop6(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 6n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, 6n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn6(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))

def loop7(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 7n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, 7n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn7(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))

def loop12(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 12n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, 12n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn12(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))

def loop13(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 13n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, 13n <> done, rs, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn13(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))

def rs10(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 10n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.rest(gone, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, Two.nap(n10), n11}, 10n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_sleep10(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn10(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))

def rs11(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 11n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.rest(gone, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, Two.nap(n11)}, 11n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_sleep11(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn11(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od))))))))))))))))))))))))))))))))))

def line_same(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +ln: Ln.Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Two.Same(Nat.add(Nat.add(Ln.stock(k), Two.size(b)), r), j):
  (+a, +l1) = ln
  (+b1, +l2) = l1
  (+c, +l3) = l2
  (+d1, +s) = l3
  s

def line_less8(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +k1: Tr.Pot, +b1: Two.Pos, +lo1: U32, +e1: Nat, +r: Nat, +d: Nat, +d1: Nat, +ln: Ln.Line(m, l, h, j, g, k, b, lo, e, r, d), +l1: Ln.Line(m, l, h, j, g, k1, b1, lo1, e1, r, d1)) -> T.Le(Nat.add(Ln.stock(k1), Two.size(b1)), Nat.add(Ln.stock(k), Two.size(b))):
  +x = {line_same(m, l, h, j, g, k, b, lo, e, r, d, ln) : Two.Same(Nat.add(Nat.add(Ln.stock(k), Two.size(b)), r), j)}
  +y = {line_same(m, l, h, j, g, k1, b1, lo1, e1, r, d1, l1) : Two.Same(Nat.add(Nat.add(Ln.stock(k1), Two.size(b1)), r), j)}
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}], [Nat.add(Ln.stock(k1), Two.size(b1)), Nat.add(Ln.stock(k), Two.size(b)), j, r], (Two.same_r(Nat.add(Nat.add(Ln.stock(k), Two.size(b)), r), j, x), (Two.same_l(Nat.add(Nat.add(Ln.stock(k1), Two.size(b1)), r), j, y), Unit{})), {==})

def put8(o: Tr.Out, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ov: Nat, +ln: Ln.Lined(m, l, hc, jc, gc, r, Od.total(8n, done), o), +k_old: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ov1: Oven(t, p01, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p02, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p03, p3, c3, w3, Od.total(2n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_oo: K.Over_ok(t, ov), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fa: Two.Far_o(ta, b3, lo3), +k_ra: Kn.Reach_a(ta, Od.total(3n, done), q, ka), +k_oa: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_fb: Bt.Far_s(tb, b4, lo4), +k_rb: Kn.Reach_b(tb, Od.total(4n, done), q, kb), +k_ob: Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, kb), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 8n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.put_l(o, s1, s2, s3, fs, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, done, rs, sold, lost)):
  match o:
    case Tr.Out{Tr.Pot{+x1, +x2, +x3, +fx}, +bx, +lx}:
      (+ex, +l1) = ln
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ex, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (l1, (k_ls, (lack_go(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(Nat.add(Nat.add(x1, x2), x3), Two.size(bx)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), line_less8(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, Tr.Pot{x1, x2, x3, fx}, bx, lx, ex, r, Od.total(8n, done), 1n+Od.total(8n, done), k_old, l1), A.le_refl(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), k_lk), (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn8(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))

def rs8(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n8), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{Two.P0{}, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 8n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.rest(gone, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n8)}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, 8n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      +fi = {Od.ord_first8(u, b3, n3, b4, n4, Two.P0{}, n8, b9, n9, done, rs, od) : T.Le(Od.total(8n, done), 0n)}
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (0n, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (Ln.line_empty(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, lo8, ec, r, Od.total(8n, done), Od.total(8n, done), A.le_trans(Od.total(8n, done), 0n, 1n, fi, {==}), tc, k_lc), (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_sleep8(u, b3, n3, b4, n4, Two.P0{}, n8, b9, n9, done, rs, Two.nap(n8), is_, od))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      +fi = {Od.ord_first8(u, b3, n3, b4, n4, Two.P0{}, n8, b9, n9, done, rs, od) : T.Le(Od.total(8n, done), 0n)}
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (0n, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (Ln.line_empty(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, lo8, ec, r, Od.total(8n, done), 1n+Od.total(8n, done), fi, tc, k_lc), (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn8(u, b3, n3, b4, n4, Two.P0{}, n8, b9, n9, done, rs, Two.P0{}, Two.nap(n8), is_, od))))))))))))))))))))))))))))))))))

def loop8(b8: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 8n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.turn_l(b8, n8, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, done, rs, sold, lost)):
  match b8:
    case Two.P0{}:
      rs8(Nat.is_eq(Two.nap(n8), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put8(Tr.mv1(True{}, Tr.Pot{a1, a2, a3, fl}, M.lead(p, Tr.fast(), M.one())), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, Two.P1{p}, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov,
        Ln.line_went(Tr.mv1(True{}, Tr.Pot{a1, a2, a3, fl}, M.lead(p, Tr.fast(), M.one())), Od.total(8n, done), m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P1{p}, lo8, ec, r, Od.ord_first8(u, b3, n3, b4, n4, Two.P1{p}, n8, b9, n9, done, rs, od), hl, tc, uc,
          Ln.went1(True{}, ec, Tr.Pot{a1, a2, a3, fl}, p, lo8, Ln.line_fits(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P1{p}, lo8, ec, r, Od.total(8n, done), k_lc), Ln.line_belt(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P1{p}, lo8, ec, r, Od.total(8n, done), k_lc)), k_lc), k_lc, k_ov1, k_ov2, k_ov3, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put8(Tr.mv2(True{}, Tr.Pot{a1, a2, a3, fl}, M.lead(p, Tr.fast(), M.one()), qq), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, Two.P2{p, qq}, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov,
        Ln.line_went(Tr.mv2(True{}, Tr.Pot{a1, a2, a3, fl}, M.lead(p, Tr.fast(), M.one()), qq), Od.total(8n, done), m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P2{p, qq}, lo8, ec, r, Od.ord_first8(u, b3, n3, b4, n4, Two.P2{p, qq}, n8, b9, n9, done, rs, od), hl, tc, uc,
          Ln.went2(True{}, ec, Tr.Pot{a1, a2, a3, fl}, p, qq, lo8, Ln.line_fits(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P2{p, qq}, lo8, ec, r, Od.total(8n, done), k_lc), Ln.line_belt(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P2{p, qq}, lo8, ec, r, Od.total(8n, done), k_lc)), k_lc), k_lc, k_ov1, k_ov2, k_ov3, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put8(Tr.mv3(True{}, Tr.Pot{a1, a2, a3, fl}, M.lead(p, Tr.fast(), M.one()), qq, rr), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, Two.P3{p, qq, rr}, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov,
        Ln.line_went(Tr.mv3(True{}, Tr.Pot{a1, a2, a3, fl}, M.lead(p, Tr.fast(), M.one()), qq, rr), Od.total(8n, done), m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P3{p, qq, rr}, lo8, ec, r, Od.ord_first8(u, b3, n3, b4, n4, Two.P3{p, qq, rr}, n8, b9, n9, done, rs, od), hl, tc, uc,
          Ln.went3(True{}, ec, Tr.Pot{a1, a2, a3, fl}, p, qq, rr, lo8, Ln.line_fits(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P3{p, qq, rr}, lo8, ec, r, Od.total(8n, done), k_lc), Ln.line_belt(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Two.P3{p, qq, rr}, lo8, ec, r, Od.total(8n, done), k_lc)), k_lc), k_lc, k_ov1, k_ov2, k_ov3, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)

def put9(o: Tr.Out, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ov: Nat, +ln: Ln.Lined(m, l, hs, js, gs, r, Od.total(9n, done), o), +k_old: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_ov1: Oven(t, p01, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p02, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p03, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_oo: K.Over_ok(t, ov), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fa: Two.Far_o(ta, b3, lo3), +k_ra: Kn.Reach_a(ta, Od.total(3n, done), q, ka), +k_oa: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_fb: Bt.Far_s(tb, b4, lo4), +k_rb: Kn.Reach_b(tb, Od.total(4n, done), q, kb), +k_ob: Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, kb), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 9n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.put_s(o, a1, a2, a3, fl, Tr.Bl{b8, lo8, n8}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, done, rs, sold, lost)):
  match o:
    case Tr.Out{Tr.Pot{+x1, +x2, +x3, +fx}, +bx, +lx}:
      (+ex, +l1) = ln
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (ex, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (l1, (lack_go(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(x1, x2), x3), Two.size(bx)), A.le_refl(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8))), line_less8(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, Tr.Pot{x1, x2, x3, fx}, bx, lx, ex, r, Od.total(9n, done), 1n+Od.total(9n, done), k_old, l1), k_lk), (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn9(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))

def rs9(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n9), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{Two.P0{}, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 9n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.rest(gone, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n9)}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, 9n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      +fi = {Od.ord_first9(u, b3, n3, b4, n4, b8, n8, Two.P0{}, n9, done, rs, od) : T.Le(Od.total(9n, done), 0n)}
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (0n, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (Ln.line_empty(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, lo9, es, r, Od.total(9n, done), Od.total(9n, done), A.le_trans(Od.total(9n, done), 0n, 1n, fi, {==}), ts, k_ls), (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_sleep9(u, b3, n3, b4, n4, b8, n8, Two.P0{}, n9, done, rs, Two.nap(n9), is_, od))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      +fi = {Od.ord_first9(u, b3, n3, b4, n4, b8, n8, Two.P0{}, n9, done, rs, od) : T.Le(Od.total(9n, done), 0n)}
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (0n, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (Ln.line_empty(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, lo9, es, r, Od.total(9n, done), 1n+Od.total(9n, done), fi, ts, k_ls), (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn9(u, b3, n3, b4, n4, b8, n8, Two.P0{}, n9, done, rs, Two.P0{}, Two.nap(n9), is_, od))))))))))))))))))))))))))))))))))

def loop9(b9: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 9n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.turn_s(b9, n9, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, done, rs, sold, lost)):
  match b9:
    case Two.P0{}:
      rs9(Nat.is_eq(Two.nap(n9), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put9(Tr.mv1(False{}, Tr.Pot{s1, s2, s3, fs}, M.lead(p, Tr.fast(), M.one())), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, Two.P1{p}, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov,
        Ln.line_went(Tr.mv1(False{}, Tr.Pot{s1, s2, s3, fs}, M.lead(p, Tr.fast(), M.one())), Od.total(9n, done), m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P1{p}, lo9, es, r, Od.ord_first9(u, b3, n3, b4, n4, b8, n8, Two.P1{p}, n9, done, rs, od), hl, ts, us,
          Ln.went1(False{}, es, Tr.Pot{s1, s2, s3, fs}, p, lo9, Ln.line_fits(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P1{p}, lo9, es, r, Od.total(9n, done), k_ls), Ln.line_belt(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P1{p}, lo9, es, r, Od.total(9n, done), k_ls)), k_ls), k_ls, k_ov1, k_ov2, k_ov3, k_lc, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put9(Tr.mv2(False{}, Tr.Pot{s1, s2, s3, fs}, M.lead(p, Tr.fast(), M.one()), qq), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, Two.P2{p, qq}, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov,
        Ln.line_went(Tr.mv2(False{}, Tr.Pot{s1, s2, s3, fs}, M.lead(p, Tr.fast(), M.one()), qq), Od.total(9n, done), m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P2{p, qq}, lo9, es, r, Od.ord_first9(u, b3, n3, b4, n4, b8, n8, Two.P2{p, qq}, n9, done, rs, od), hl, ts, us,
          Ln.went2(False{}, es, Tr.Pot{s1, s2, s3, fs}, p, qq, lo9, Ln.line_fits(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P2{p, qq}, lo9, es, r, Od.total(9n, done), k_ls), Ln.line_belt(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P2{p, qq}, lo9, es, r, Od.total(9n, done), k_ls)), k_ls), k_ls, k_ov1, k_ov2, k_ov3, k_lc, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put9(Tr.mv3(False{}, Tr.Pot{s1, s2, s3, fs}, M.lead(p, Tr.fast(), M.one()), qq, rr), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, Two.P3{p, qq, rr}, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov,
        Ln.line_went(Tr.mv3(False{}, Tr.Pot{s1, s2, s3, fs}, M.lead(p, Tr.fast(), M.one()), qq, rr), Od.total(9n, done), m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P3{p, qq, rr}, lo9, es, r, Od.ord_first9(u, b3, n3, b4, n4, b8, n8, Two.P3{p, qq, rr}, n9, done, rs, od), hl, ts, us,
          Ln.went3(False{}, es, Tr.Pot{s1, s2, s3, fs}, p, qq, rr, lo9, Ln.line_fits(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P3{p, qq, rr}, lo9, es, r, Od.total(9n, done), k_ls), Ln.line_belt(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Two.P3{p, qq, rr}, lo9, es, r, Od.total(9n, done), k_ls)), k_ls), k_ls, k_ov1, k_ov2, k_ov3, k_lc, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)

def Near_o(+s: Nat, +tt: Nat, o: Tr.Sold) -> Data:
  match o:
    case Tr.Sold{+x, +b, +lo}:
      M.Both(Two.Same(Nat.add(x, Two.size(b)), s), Two.Far_o(A.pred(tt), b, lo))

# The slow belt is the one of TwoRuns.
def ours(o: Two.Sold) -> Tr.Sold:
  match o:
    case Two.Sold{x, b, lo}:
      Tr.Sold{x, b, lo}

def ours1(end: Bool, +x: Nat, +p: U32) -> {Tr.sl1(end, x, p) == ours(Two.o1(end, x, p)) : Tr.Sold}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def ours2(end: Bool, +x: Nat, +p: U32, +q: U32) -> {Tr.sl2(end, 18790482, x, p, q) == ours(Two.o2(end, x, p, q)) : Tr.Sold}:
  match end:
    case False{}:
      {==}
    case True{}:
      ours1(U32.is_le(M.one(), M.lead(q, Tr.slow(), M.one())), 1n+x, M.lead(q, Tr.slow(), M.one()))

def ours3(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32) -> {Tr.sl3(end, 18790482, x, p, q, r) == ours(Two.o3(end, x, p, q, r)) : Tr.Sold}:
  match end:
    case False{}:
      {==}
    case True{}:
      ours2(U32.is_le(M.one(), M.lead(q, Tr.slow(), M.one())), 1n+x, M.lead(q, Tr.slow(), M.one()), r)

def near_ours(o: Two.Sold, +s: Nat, +tt: Nat, +h: Two.Sent_far(s, tt, o)) -> Near_o(s, tt, ours(o)):
  match o:
    case Two.Sold{+x, +b, +lo}:
      h

def near_sell(+o: Tr.Sold, +o1: Two.Sold, +s: Nat, +tt: Nat, +e: {o == ours(o1) : Tr.Sold}, +h: Two.Sent_far(s, tt, o1)) -> Near_o(s, tt, o):
  %Equal.sym(Tr.Sold, o, ours(o1), e) : Near_o(s, tt, _)
  near_ours(o1, s, tt, h)

def sell_o_ok(b: Two.Pos, +x: Nat, +tt: Nat, +lo: U32, +h: Two.Far_o(tt, b, lo)) -> Near_o(Nat.add(x, Two.size(b)), tt, Tr.sell(18790482, x, b)):
  match b:
    case Two.P0{}:
      ((A.le_refl(Nat.add(x, 0n)), A.le_refl(Nat.add(x, 0n))), Two.far_empty(A.pred(tt)))
    case Two.P1{+p}:
      near_sell(Tr.sv1(x, M.lead(p, Tr.slow(), M.one())), Two.ov1(x, M.lead(p, Tr.slow(), M.one())), Nat.add(x, 1n), tt, ours1(U32.is_le(M.one(), M.lead(p, Tr.slow(), M.one())), x, M.lead(p, Tr.slow(), M.one())), Two.sent_ok(Two.P1{p}, x, tt, lo, h))
    case Two.P2{+p, +q}:
      near_sell(Tr.sv2(18790482, x, M.lead(p, Tr.slow(), M.one()), q), Two.ov2(x, M.lead(p, Tr.slow(), M.one()), q), Nat.add(x, 2n), tt, ours2(U32.is_le(M.one(), M.lead(p, Tr.slow(), M.one())), x, M.lead(p, Tr.slow(), M.one()), q), Two.sent_ok(Two.P2{p, q}, x, tt, lo, h))
    case Two.P3{+p, +q, +r}:
      near_sell(Tr.sv3(18790482, x, M.lead(p, Tr.slow(), M.one()), q, r), Two.ov3(x, M.lead(p, Tr.slow(), M.one()), q, r), Nat.add(x, 3n), tt, ours3(U32.is_le(M.one(), M.lead(p, Tr.slow(), M.one())), x, M.lead(p, Tr.slow(), M.one()), q, r), Two.sent_ok(Two.P3{p, q, r}, x, tt, lo, h))

def far_s_empty(+tt: Nat) -> Bt.Far_s(tt, Two.P0{}, M.one()):
  (0n, ((Unit{}, Bt.low_one_s()), A.zero_le(tt)))

def put3(o: Tr.Sold, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ov: Nat, +sn: Near_o(Nat.add(sold, Two.size(b3)), ta, o), +k_ov1: Oven(t, p01, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p02, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p03, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_oo: K.Over_ok(t, ov), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fa: Two.Far_o(ta, b3, lo3), +k_ra: Kn.Reach_a(ta, Od.total(3n, done), q, ka), +k_oa: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_fb: Bt.Far_s(tb, b4, lo4), +k_rb: Kn.Reach_b(tb, Od.total(4n, done), q, kb), +k_ob: Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, kb), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 3n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.put_o1(o, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b4, lo4, n4}, n10, n11, done, rs, lost)):
  match o:
    case Tr.Sold{+x, +bx, +lx}:
      (+sm, +fr) = sn
      (+sm1, +sm2) = sm
      (+gl1, +gl2) = k_gl
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (A.pred(ta), (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{7n}, T.V{3n}}, T.Plus{T.Plus{T.V{8n}, T.V{5n}}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.V{8n}}, T.Plus{T.V{2n}, T.V{4n}}}], [h0, r, x, s0, Two.size(bx), Two.size(b4), Nat.add(m1, Nat.add(m2, m3)), sold, Two.size(b3)], (gl1, (sm2, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.Plus{T.V{8n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{7n}, T.V{8n}}}], [x, s0, Two.size(bx), Two.size(b4), Nat.add(m1, Nat.add(m2, m3)), h0, r, sold, Two.size(b3)], (gl2, (sm1, Unit{})), {==})), (fr, (reach_a_down(ta, Od.total(3n, done), q, ka, Od.ord_first3(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_ra), (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn3(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))

def rs3(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n3), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{Two.P0{}, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 3n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.rest(gone, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n3)}, Tr.Bl{b4, lo4, n4}, n10, n11}, 3n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (0n, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (Two.far_empty(0n), (Inl{{==}}, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_sleep3(u, Two.P0{}, n3, b4, n4, b8, n8, b9, n9, done, rs, Two.nap(n3), is_, od))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (0n, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (Two.far_empty(0n), (Inl{{==}}, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn3(u, Two.P0{}, n3, b4, n4, b8, n8, b9, n9, done, rs, Two.P0{}, Two.nap(n3), is_, od))))))))))))))))))))))))))))))))))

def loop3(b3: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 3n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.turn_o1(b3, n3, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b4, lo4, n4}, n10, n11, done, rs, sold, lost)):
  match b3:
    case Two.P0{}:
      rs3(Nat.is_eq(Two.nap(n3), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put3(Tr.sell(18790482, sold, Two.P1{p}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, Two.P1{p}, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, sell_o_ok(Two.P1{p}, sold, ta, lo3, k_fa), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put3(Tr.sell(18790482, sold, Two.P2{p, qq}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, Two.P2{p, qq}, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, sell_o_ok(Two.P2{p, qq}, sold, ta, lo3, k_fa), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put3(Tr.sell(18790482, sold, Two.P3{p, qq, rr}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, Two.P3{p, qq, rr}, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, sell_o_ok(Two.P3{p, qq, rr}, sold, ta, lo3, k_fa), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)

def put4(o: Tr.Sold, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ov: Nat, +sn: Bt.Near_s(Nat.add(sold, Two.size(b4)), tb, o), +k_ov1: Oven(t, p01, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p02, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p03, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_oo: K.Over_ok(t, ov), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fa: Two.Far_o(ta, b3, lo3), +k_ra: Kn.Reach_a(ta, Od.total(3n, done), q, ka), +k_oa: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_fb: Bt.Far_s(tb, b4, lo4), +k_rb: Kn.Reach_b(tb, Od.total(4n, done), q, kb), +k_ob: Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, kb), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 4n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.put_o2(o, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, n10, n11, done, rs, lost)):
  match o:
    case Tr.Sold{+x, +bx, +lx}:
      (+sm, +fr) = sn
      (+sm1, +sm2) = sm
      (+gl1, +gl2) = k_gl
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (A.pred(tb), (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{7n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{8n}}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.V{8n}}, T.Plus{T.V{2n}, T.V{5n}}}], [h0, r, x, s0, Two.size(b3), Two.size(bx), Nat.add(m1, Nat.add(m2, m3)), sold, Two.size(b4)], (gl1, (sm2, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{7n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{8n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{7n}, T.V{8n}}}], [x, s0, Two.size(b3), Two.size(bx), Nat.add(m1, Nat.add(m2, m3)), h0, r, sold, Two.size(b4)], (gl2, (sm1, Unit{})), {==})), (k_fa, (k_ra, (k_oa, (fr, (reach_b_down(tb, Od.total(4n, done), q, kb, Od.ord_first4(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_rb), (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn4(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, bx, 0n, {==}, od))))))))))))))))))))))))))))))))))

def rs4(gone: Bool, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +is_: {Nat.is_eq(Two.nap(n4), 60n) == gone : Bool}, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{Two.P0{}, lo4, n4}, n10, n11}, done, 4n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.rest(gone, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{Two.P0{}, M.one(), Two.nap(n4)}, n10, n11}, 4n, done, rs, sold, lost)):
  match gone:
    case True{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (0n, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (far_s_empty(0n), (Inl{{==}}, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_sleep4(u, b3, n3, Two.P0{}, n4, b8, n8, b9, n9, done, rs, Two.nap(n4), is_, od))))))))))))))))))))))))))))))))))
    case False{}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (0n, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (far_s_empty(0n), (Inl{{==}}, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, Od.ord_turn4(u, b3, n3, Two.P0{}, n4, b8, n8, b9, n9, done, rs, Two.P0{}, Two.nap(n4), is_, od))))))))))))))))))))))))))))))))))

def loop4(b4: Two.Pos, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 4n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.turn_o2(b4, n4, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, n10, n11, done, rs, sold, lost)):
  match b4:
    case Two.P0{}:
      rs4(Nat.is_eq(Two.nap(n4), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, lo4, n4, n10, n11, done, rs, sold, lost, {==}, hy)
    case Two.P1{+p}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put4(Tr.sell(43003360, sold, Two.P1{p}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, Two.P1{p}, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, Bt.sell_ok(Two.P1{p}, sold, tb, lo4, k_fb), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P2{+p, +qq}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put4(Tr.sell(43003360, sold, Two.P2{p, qq}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, Two.P2{p, qq}, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, Bt.sell_ok(Two.P2{p, qq}, sold, tb, lo4, k_fb), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)
    case Two.P3{+p, +qq, +rr}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      put4(Tr.sell(43003360, sold, Two.P3{p, qq, rr}), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, Two.P3{p, qq, rr}, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, Bt.sell_ok(Two.P3{p, qq, rr}, sold, tb, lo4, k_fb), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od)

# The mixers' numbers and lists are as they should be.
def Geared(+t: M.Timing, +e: Tr.Gear) -> Data:
  M.Both({Tr.gain(e) == K.gain_of(t) : U32}, M.Both({Tr.mark(e) == K.full_of(t) : U32}, M.Both(M.Yes(Kn.has0(Tr.nest_a(e))), M.Both(M.Yes(Kn.has0(Tr.nest_b(e))), M.Yes(Kn.has0(Tr.nest_c(e)))))))

def bake0(o: Tr.Kv, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ov: Nat, +wz: T.Le(w1, 0n), +of_c: Ln.Fits(Tr.Pot{a1, a2, a3, fl}), +of_s: Ln.Fits(Tr.Pot{s1, s2, s3, fs}), +bk: Kn.Baked_a(t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(3n, done), a1, s1, m1, c1, p1, b3, n3, rs, o), +k_ov1: Oven(t, p01, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p02, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p03, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_oo: K.Over_ok(t, ov), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fb: Bt.Far_s(tb, b4, lo4), +k_rb: Kn.Reach_b(tb, Od.total(4n, done), q, kb), +k_ob: Kn.Room_b(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, kb), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 0n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.put_A(o, a2, a3, fl, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b4, lo4, n4}, n10, n11, done, sold, lost)):
  match o:
    case Tr.Kv{+ax, +sx, Tr.Kl{+mx, +px, +tn}, Tr.Bl{+bx, +lx, +nx}, +rx}:
      (+cf1, +cf) = of_c
      (+cf2, +cf3) = cf
      (+sf1, +sf) = of_s
      (+sf2, +sf3) = sf
      (+kx, +j1) = bk
      (+tx, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4) = j3
      (+r1, +j5a) = j4
      (+oo_, +j5) = j5a
      (+wk, +j6) = j5
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+ra, +i3) = i2
      (+ra1, +ra2) = ra
      (+rs_, +i4) = i3
      (+rs1, +rs2) = rs_
      (+rg, +i5) = i4
      (+rg1, +rg2) = rg
      (+rc, +i6) = i5
      (+rc1, +rc2) = rc
      (+ot, +i7) = i6
      (+dd, +why) = i7
      (+fr, +j7) = j6
      (+rx_, +j8) = j7
      (+rm, +j9) = j8
      (+more, +j10) = j9
      (+due, +wok) = j10
      (+kp1, +kp2) = k_kp
      (+gl1, +gl2) = k_gl
      (cx, (c2, (c3, (wx, (w2, (w3, (Nat.add(r1, r), (tx, (kx, (tb, (kb, (ec, (es, (Nat.add(oo_, ov), ((cl, (T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{2n}}], [wx, Od.total(0n, done)], (wx2, Unit{}), {==}), (Inl{A.zero_le(Od.total(0n, done))}, oven_did(t, p01, p1, c1, w1, Od.total(0n, done), wx, px, Od.ord_first0(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_ov1, dd)))), (k_ov2, (k_ov3, (Ln.line_bake(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Tr.Pot{ax, a2, a3, fl}, b8, lo8, ec, r, r1, Od.total(8n, done), (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, r1, a1], (ra1, (cf1, Unit{})), {==}), (cf2, cf3)), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}], [ax, a2, a3, r1, a1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}], [a1, a2, a3, ax, r1], (ra2, Unit{}), {==})), k_lc), (Ln.line_bake(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Tr.Pot{sx, s2, s3, fs}, b9, lo9, es, r, r1, Od.total(9n, done), (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, r1, s1], (rs1, (sf1, Unit{})), {==}), (sf2, sf3)), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}], [sx, s2, s3, r1, s1], (rs1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}], [s1, s2, s3, sx, r1], (rs2, Unit{}), {==})), k_ls), (lack_bake(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(1n+Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(wx, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(ax, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(sx, s2), s3), Two.size(b9)), ax, sx, wx, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Od.total(0n, done), Od.total(1n, done), Od.total(2n, done)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [wx, w1, w2, w3], (wz, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{0n}, T.K{23n}}}, [T.Claim{T.V{3n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, a2, a3, Two.size(b8)], (Two.size_most(b8), (cf2, (cf3, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{0n}, T.K{23n}}}, [T.Claim{T.V{3n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, s2, s3, Two.size(b9)], (Two.size_most(b9), (sf2, (sf3, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{4n}}], [ax, a2, a3, Two.size(b8), a1, r1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.V{4n}}], [sx, s2, s3, Two.size(b9), s1, r1], (rs1, Unit{}), {==}), why, k_lk), ((T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.Plus{T.Plus{T.V{11n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Plus{T.V{12n}, T.Plus{T.V{9n}, T.V{10n}}}}}, T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.V{12n}}, T.V{3n}}, T.Plus{T.V{5n}, T.V{8n}}}, T.Claim{T.V{11n}, T.K{0n}}], [r1, r, c0, oo_, ov, wx, w2, w3, cx, c2, c3, w1, c1], (kp1, (rc1, (wz, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{80n, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}, T.Plus{T.V{9n}, T.V{10n}}}}, [T.Claim{T.Plus{T.Plus{T.V{11n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{12n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{80n, T.V{7n}}, T.V{8n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.Times{80n, T.V{6n}}, T.V{12n}}, T.V{9n}}}], [wx, w2, w3, cx, c2, c3, r1, r, c0, oo_, ov, w1, c1], (kp2, (rc2, Unit{})), {==})), (K.over_add(t, oo_, ov, ot, k_oo), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{9n}, T.V{5n}}, T.Plus{T.V{10n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Claim{T.Plus{T.Plus{T.V{10n}, T.V{9n}}, T.V{1n}}, T.Plus{T.V{6n}, T.V{4n}}}], [h0, r1, r, Nat.add(sold, s0), Two.size(bx), Two.size(b4), mx, m2, m3, Two.size(b3), m1], (gl1, (rg1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{9n}, T.V{2n}}, T.Plus{T.V{10n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.V{8n}}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.Plus{T.V{10n}, T.V{9n}}, T.V{7n}}}], [Nat.add(sold, s0), Two.size(bx), Two.size(b4), mx, m2, m3, h0, r1, r, Two.size(b3), m1], (gl2, (rg2, Unit{})), {==})), (fr, (rx_, (Kn.room_a_to(q, Nat.add(kx, Nat.mul(3n, mx)), Nat.add(cx, 1n), Nat.add(kx, Nat.mul(3n, mx)), Nat.add(cx, 1n+Od.total(0n, done)), A.le_refl(Nat.add(kx, Nat.mul(3n, mx))), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [cx, Od.total(0n, done)], Unit{}, {==}), rm), (k_fb, (k_rb, (k_ob, (Inr{due}, (k_d2, (k_d3, (k_nl, Od.ord_woken3(u, b3, n3, b4, n4, b8, n8, b9, n9, 0n <> done, rs, bx, nx, rx, wok, Od.ord_turn0(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od)))))))))))))))))))))))))))))))))))

def loop0(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Tr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 0n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.turn_A(a1, s1, Tr.Kl{m1, p1, t1}, Tr.Bl{b3, lo3, n3}, a2, a3, fl, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b4, lo4, n4}, n10, n11, e, tk, done, rs, sold, lost)):
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +gc_) = g3
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  +kl = {Kn.kiln_a(tk, t, q, ka, Od.total(3n, done), a1, s1, m1, c1, p1, b3, n3, rs, ta, lo3, t1, Tr.nest_a(e), 0, {==}, ga, oven_clk(t, p01, p1, c1, w1, Od.total(0n, done), k_ov1), q0, Od.ord_low3(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 0n <> rs, od), q4, k_fa, k_ra, Kn.room_a_to(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done)), Nat.add(ka, Nat.mul(3n, m1)), c1, A.le_refl(Nat.add(ka, Nat.mul(3n, m1))), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{1n}, T.K{0n}}], [c1, Od.total(0n, done)], (Od.ord_first0(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), Unit{}), {==}), k_oa)) :
    Kn.Baked_a(t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(3n, done), a1, s1, m1, c1, p1, b3, n3, rs, Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, K.gain_of(t), K.full_of(t), Tr.nest_a(e), False{}, Tr.Bl{b3, lo3, n3}, rs, 0, 3n))}
  bake0(Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, Tr.gain(e), Tr.mark(e), Tr.nest_a(e), False{}, Tr.Bl{b3, lo3, n3}, rs, 0, 3n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, oven_none(t, p01, p1, c1, w1, Od.total(0n, done), Od.ord_first0(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_ov1), Ln.line_fits(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done), k_lc), Ln.line_fits(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done), k_ls),
    (%Equal.sym(U32, Tr.gain(e), K.gain_of(t), eg) : Kn.Baked_a(t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(3n, done), a1, s1, m1, c1, p1, b3, n3, rs, Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, _, Tr.mark(e), Tr.nest_a(e), False{}, Tr.Bl{b3, lo3, n3}, rs, 0, 3n)); (%Equal.sym(U32, Tr.mark(e), K.full_of(t), em) : Kn.Baked_a(t, B.warm_of(tk), B.fire_of(tk), q, ka, Od.total(3n, done), a1, s1, m1, c1, p1, b3, n3, rs, Tr.mkiln(tk, a1, s1, Tr.Kl{m1, p1, t1}, K.gain_of(t), _, Tr.nest_a(e), False{}, Tr.Bl{b3, lo3, n3}, rs, 0, 3n)); kl)), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fb, k_rb, k_ob, k_d2, k_d3, k_nl, od)

def bake1(o: Tr.Kv, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ov: Nat, +wz: T.Le(w2, 0n), +of_c: Ln.Fits(Tr.Pot{a1, a2, a3, fl}), +of_s: Ln.Fits(Tr.Pot{s1, s2, s3, fs}), +bk: Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m3, Nat.add(c3, Od.total(2n, done)), a2, s2, m2, c2, p2, b4, n4, rs, o), +k_ov1: Oven(t, p01, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p02, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p03, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_oo: K.Over_ok(t, ov), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fa: Two.Far_o(ta, b3, lo3), +k_ra: Kn.Reach_a(ta, Od.total(3n, done), q, ka), +k_oa: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d3: Dues(B.fire_of(tk), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 1n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.put_B(o, a1, a3, fl, s1, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, n10, n11, done, sold, lost)):
  match o:
    case Tr.Kv{+ax, +sx, Tr.Kl{+mx, +px, +tn}, Tr.Bl{+bx, +lx, +nx}, +rx}:
      (+cf1, +cf) = of_c
      (+cf2, +cf3) = cf
      (+sf1, +sf) = of_s
      (+sf2, +sf3) = sf
      (+kx, +j1) = bk
      (+tx, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4) = j3
      (+r1, +j5a) = j4
      (+oo_, +j5) = j5a
      (+wk, +j6) = j5
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+ra, +i3) = i2
      (+ra1, +ra2) = ra
      (+rs_, +i4) = i3
      (+rs1, +rs2) = rs_
      (+rg, +i5) = i4
      (+rg1, +rg2) = rg
      (+rc, +i6) = i5
      (+rc1, +rc2) = rc
      (+ot, +i7) = i6
      (+dd, +why) = i7
      (+fr, +j7) = j6
      (+rx_, +j8) = j7
      (+rm, +j9) = j8
      (+more, +j10) = j9
      (+due, +wok) = j10
      (+kp1, +kp2) = k_kp
      (+gl1, +gl2) = k_gl
      (c1, (cx, (c3, (w1, (wx, (w3, (Nat.add(r1, r), (ta, (ka, (tx, (kx, (ec, (es, (Nat.add(oo_, ov), (k_ov1, ((cl, (T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{2n}}], [wx, Od.total(1n, done)], (wx2, Unit{}), {==}), (Inl{A.zero_le(Od.total(1n, done))}, oven_did(t, p02, p2, c2, w2, Od.total(1n, done), wx, px, Od.ord_first1(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_ov2, dd)))), (k_ov3, (Ln.line_bake(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Tr.Pot{a1, ax, a3, fl}, b8, lo8, ec, r, r1, Od.total(8n, done), (cf1, (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, r1, a2], (ra1, (cf2, Unit{})), {==}), cf3)), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}], [a1, ax, a3, r1, a2], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}], [a1, a2, a3, ax, r1], (ra2, Unit{}), {==})), k_lc), (Ln.line_bake(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Tr.Pot{s1, sx, s3, fs}, b9, lo9, es, r, r1, Od.total(9n, done), (sf1, (T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, r1, s2], (rs1, (sf2, Unit{})), {==}), sf3)), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}], [s1, sx, s3, r1, s2], (rs1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}], [s1, s2, s3, sx, r1], (rs2, Unit{}), {==})), k_ls), (lack_bake(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(Od.total(0n, done), Nat.add(1n+Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(wx, w3)), Nat.add(Nat.add(Nat.add(a1, ax), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, sx), s3), Two.size(b9)), ax, sx, wx, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Od.total(0n, done), Od.total(1n, done), Od.total(2n, done)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{3n}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [wx, w1, w2, w3], (wz, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{1n}, T.K{23n}}}, [T.Claim{T.V{3n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}], [a1, ax, a3, Two.size(b8)], (Two.size_most(b8), (cf1, (cf3, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{1n}, T.K{23n}}}, [T.Claim{T.V{3n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}], [s1, sx, s3, Two.size(b9)], (Two.size_most(b9), (sf1, (sf3, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{4n}}], [a1, ax, a3, Two.size(b8), a2, r1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{4n}}], [s1, sx, s3, Two.size(b9), s2, r1], (rs1, Unit{}), {==}), why, k_lk), ((T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{11n}, T.V{7n}}}, T.Plus{T.V{8n}, T.Plus{T.V{12n}, T.V{10n}}}}}, T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.V{12n}}, T.V{3n}}, T.Plus{T.V{6n}, T.V{9n}}}, T.Claim{T.V{11n}, T.K{0n}}], [r1, r, c0, oo_, ov, w1, wx, w3, c1, cx, c3, w2, c2], (kp1, (rc1, (wz, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{80n, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}, T.Plus{T.V{9n}, T.V{10n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{11n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{12n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{80n, T.V{7n}}, T.V{8n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.Plus{T.Times{80n, T.V{6n}}, T.V{12n}}, T.V{9n}}}], [w1, wx, w3, c1, cx, c3, r1, r, c0, oo_, ov, w2, c2], (kp2, (rc2, Unit{})), {==})), (K.over_add(t, oo_, ov, ot, k_oo), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{9n}}, T.Plus{T.V{6n}, T.Plus{T.V{10n}, T.V{8n}}}}}}, T.Claim{T.Plus{T.Plus{T.V{10n}, T.V{9n}}, T.V{1n}}, T.Plus{T.V{7n}, T.V{5n}}}], [h0, r1, r, Nat.add(sold, s0), Two.size(b3), Two.size(bx), m1, mx, m3, Two.size(b4), m2], (gl1, (rg1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{9n}}, T.Plus{T.V{3n}, T.Plus{T.V{10n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.V{8n}}}, T.Claim{T.Plus{T.V{4n}, T.V{2n}}, T.Plus{T.Plus{T.V{10n}, T.V{9n}}, T.V{7n}}}], [Nat.add(sold, s0), Two.size(b3), Two.size(bx), m1, mx, m3, h0, r1, r, Two.size(b4), m2], (gl2, (rg2, Unit{})), {==})), (k_fa, (k_ra, (k_oa, (fr, (rx_, (Kn.room_b_to(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m3))), Nat.add(cx, 1n), Nat.add(c3, Od.total(2n, done)), Nat.add(kx, Nat.mul(2n, Nat.add(mx, m3))), Nat.add(cx, 1n+Od.total(1n, done)), Nat.add(c3, Od.total(2n, done)), A.le_refl(Nat.add(kx, Nat.mul(2n, Nat.add(mx, m3)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [cx, Od.total(1n, done)], Unit{}, {==}), A.le_refl(Nat.add(c3, Od.total(2n, done))), rm), (k_d1, (Inr{due}, (dues_more(B.fire_of(tk), Od.total(2n, done), m3, kb, kx, more, k_d3), (k_nl, Od.ord_woken4(u, b3, n3, b4, n4, b8, n8, b9, n9, 1n <> done, rs, bx, nx, rx, wok, Od.ord_turn1(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od)))))))))))))))))))))))))))))))))))

def loop1(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Tr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 1n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.turn_B(a2, s2, Tr.Kl{m2, p2, t2}, Tr.Bl{b4, lo4, n4}, a1, a3, fl, s1, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, n10, n11, e, tk, done, rs, sold, lost)):
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +gc_) = g3
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  +kl = {Kn.kiln_b(tk, t, q, kb, Od.total(4n, done), m3, Nat.add(c3, Od.total(2n, done)), a2, s2, m2, c2, p2, b4, n4, rs, tb, lo4, t2, Tr.nest_b(e), True{}, M.middle(), {==}, gb, oven_clk(t, p02, p2, c2, w2, Od.total(1n, done), k_ov2), q0, Od.ord_low4(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 1n <> rs, od), q4, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{80n}}, [T.Claim{T.V{0n}, T.K{79n}}, T.Claim{T.V{1n}, T.K{1n}}], [c3, Od.total(2n, done)], (K.clk_le(t, c3, p3, oven_clk(t, p03, p3, c3, w3, Od.total(2n, done), k_ov3)), (Od.ord_low2(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 1n <> rs, od), Unit{})), {==}), k_fb, k_rb, Kn.room_b_to(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, Nat.add(c3, Od.total(2n, done)), A.le_refl(Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3)))), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{1n}, T.K{0n}}], [c2, Od.total(1n, done)], (Od.ord_first1(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), Unit{}), {==}), A.le_refl(Nat.add(c3, Od.total(2n, done))), k_ob)) :
    Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m3, Nat.add(c3, Od.total(2n, done)), a2, s2, m2, c2, p2, b4, n4, rs, Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, K.gain_of(t), K.full_of(t), Tr.nest_b(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n))}
  bake1(Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, Tr.gain(e), Tr.mark(e), Tr.nest_b(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, oven_none(t, p02, p2, c2, w2, Od.total(1n, done), Od.ord_first1(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_ov2), Ln.line_fits(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done), k_lc), Ln.line_fits(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done), k_ls),
    (%Equal.sym(U32, Tr.gain(e), K.gain_of(t), eg) : Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m3, Nat.add(c3, Od.total(2n, done)), a2, s2, m2, c2, p2, b4, n4, rs, Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, _, Tr.mark(e), Tr.nest_b(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n)); (%Equal.sym(U32, Tr.mark(e), K.full_of(t), em) : Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m3, Nat.add(c3, Od.total(2n, done)), a2, s2, m2, c2, p2, b4, n4, rs, Tr.mkiln(tk, a2, s2, Tr.Kl{m2, p2, t2}, K.gain_of(t), _, Tr.nest_b(e), True{}, Tr.Bl{b4, lo4, n4}, rs, M.middle(), 4n)); kl)), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_d1, k_d3, k_nl, od)

def bake2(o: Tr.Kv, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +ov: Nat, +wz: T.Le(w3, 0n), +of_c: Ln.Fits(Tr.Pot{a1, a2, a3, fl}), +of_s: Ln.Fits(Tr.Pot{s1, s2, s3, fs}), +bk: Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a3, s3, m3, c3, p3, b4, n4, rs, o), +k_ov1: Oven(t, p01, p1, c1, w1, Od.total(0n, done)), +k_ov2: Oven(t, p02, p2, c2, w2, Od.total(1n, done)), +k_ov3: Oven(t, p03, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lack(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), ov), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_oo: K.Over_ok(t, ov), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fa: Two.Far_o(ta, b3, lo3), +k_ra: Kn.Reach_a(ta, Od.total(3n, done), q, ka), +k_oa: Kn.Room_a(q, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_d1: Dues(B.fire_of(tk), Od.total(0n, done), m1, ka), +k_d2: Dues(B.fire_of(tk), Od.total(1n, done), m2, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 2n <> rs)) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.put_C(o, a1, a2, fl, s1, s2, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Bl{b3, lo3, n3}, n10, n11, done, sold, lost)):
  match o:
    case Tr.Kv{+ax, +sx, Tr.Kl{+mx, +px, +tn}, Tr.Bl{+bx, +lx, +nx}, +rx}:
      (+cf1, +cf) = of_c
      (+cf2, +cf3) = cf
      (+sf1, +sf) = of_s
      (+sf2, +sf3) = sf
      (+kx, +j1) = bk
      (+tx, +j2) = j1
      (+cx, +j3) = j2
      (+wx, +j4) = j3
      (+r1, +j5a) = j4
      (+oo_, +j5) = j5a
      (+wk, +j6) = j5
      (+cl, +i1) = wk
      (+wx2, +i2) = i1
      (+ra, +i3) = i2
      (+ra1, +ra2) = ra
      (+rs_, +i4) = i3
      (+rs1, +rs2) = rs_
      (+rg, +i5) = i4
      (+rg1, +rg2) = rg
      (+rc, +i6) = i5
      (+rc1, +rc2) = rc
      (+ot, +i7) = i6
      (+dd, +why) = i7
      (+fr, +j7) = j6
      (+rx_, +j8) = j7
      (+rm, +j9) = j8
      (+more, +j10) = j9
      (+due, +wok) = j10
      (+kp1, +kp2) = k_kp
      (+gl1, +gl2) = k_gl
      (c1, (c2, (cx, (w1, (w2, (wx, (Nat.add(r1, r), (ta, (ka, (tx, (kx, (ec, (es, (Nat.add(oo_, ov), (k_ov1, (k_ov2, ((cl, (T.lin(T.Claim{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.K{2n}}], [wx, Od.total(2n, done)], (wx2, Unit{}), {==}), (Inl{A.zero_le(Od.total(2n, done))}, oven_did(t, p03, p3, c3, w3, Od.total(2n, done), wx, px, Od.ord_first2(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_ov3, dd)))), (Ln.line_bake(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, Tr.Pot{a1, a2, ax, fl}, b8, lo8, ec, r, r1, Od.total(8n, done), (cf1, (cf2, T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [ax, r1, a3], (ra1, (cf3, Unit{})), {==}))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}], [a1, a2, ax, r1, a3], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}], [a1, a2, a3, ax, r1], (ra2, Unit{}), {==})), k_lc), (Ln.line_bake(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, Tr.Pot{s1, s2, sx, fs}, b9, lo9, es, r, r1, Od.total(9n, done), (sf1, (sf2, T.lin(T.Claim{T.V{0n}, T.K{10n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{10n}}], [sx, r1, s3], (rs1, (sf3, Unit{})), {==}))), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}], [s1, s2, sx, r1, s3], (rs1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}], [s1, s2, s3, sx, r1], (rs2, Unit{}), {==})), k_ls), (lack_bake(B.warm_of(tk), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), 1n+Od.total(2n, done))), Nat.add(w1, Nat.add(w2, wx)), Nat.add(Nat.add(Nat.add(a1, a2), ax), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), sx), Two.size(b9)), ax, sx, wx, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Od.total(0n, done), Od.total(1n, done), Od.total(2n, done)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{0n}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [wx, w1, w2, w3], (wz, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{2n}, T.K{23n}}}, [T.Claim{T.V{3n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [a1, a2, ax, Two.size(b8)], (Two.size_most(b8), (cf1, (cf2, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{2n}, T.K{23n}}}, [T.Claim{T.V{3n}, T.K{3n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}], [s1, s2, sx, Two.size(b9)], (Two.size_most(b9), (sf1, (sf2, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{5n}}, T.V{4n}}], [a1, a2, ax, Two.size(b8), a3, r1], (ra1, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{5n}}, T.V{4n}}], [s1, s2, sx, Two.size(b9), s3, r1], (rs1, Unit{}), {==}), why, k_lk), ((T.lin(T.Claim{T.Plus{T.Plus{T.Times{80n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{10n}}}}}, [T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{11n}}}, T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{12n}}}}}, T.Claim{T.Plus{T.Plus{T.Times{80n, T.V{0n}}, T.V{12n}}, T.V{3n}}, T.Plus{T.V{7n}, T.V{10n}}}, T.Claim{T.V{11n}, T.K{0n}}], [r1, r, c0, oo_, ov, w1, w2, wx, c1, c2, cx, w3, c3], (kp1, (rc1, (wz, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{80n, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}, T.Plus{T.V{9n}, T.V{10n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{11n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{12n}}}}, T.Plus{T.Plus{T.Times{80n, T.V{7n}}, T.V{8n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{2n}, T.V{5n}}, T.Plus{T.Plus{T.Times{80n, T.V{6n}}, T.V{12n}}, T.V{9n}}}], [w1, w2, wx, c1, c2, cx, r1, r, c0, oo_, ov, w3, c3], (kp2, (rc2, Unit{})), {==})), (K.over_add(t, oo_, ov, ot, k_oo), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{9n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{10n}}}}}}, T.Claim{T.Plus{T.Plus{T.V{10n}, T.V{9n}}, T.V{1n}}, T.Plus{T.V{8n}, T.V{5n}}}], [h0, r1, r, Nat.add(sold, s0), Two.size(b3), Two.size(bx), m1, m2, mx, Two.size(b4), m3], (gl1, (rg1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{9n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{10n}}}}}, T.Plus{T.V{6n}, T.V{8n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.Plus{T.Plus{T.V{10n}, T.V{9n}}, T.V{7n}}}], [Nat.add(sold, s0), Two.size(b3), Two.size(bx), m1, m2, mx, h0, r1, r, Two.size(b4), m3], (gl2, (rg2, Unit{})), {==})), (k_fa, (k_ra, (k_oa, (fr, (rx_, (Kn.room_b_to(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m2))), Nat.add(c2, Od.total(1n, done)), Nat.add(cx, 1n), Nat.add(kx, Nat.mul(2n, Nat.add(m2, mx))), Nat.add(c2, Od.total(1n, done)), Nat.add(cx, 1n+Od.total(2n, done)), T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{2n}, T.V{1n}}}}}, [], [kx, m2, mx], Unit{}, {==}), A.le_refl(Nat.add(c2, Od.total(1n, done))), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [cx, Od.total(2n, done)], Unit{}, {==}), Kn.room_b_swap(q, Nat.add(kx, Nat.mul(2n, Nat.add(mx, m2))), Nat.add(cx, 1n), Nat.add(c2, Od.total(1n, done)), rm)), (k_d1, (dues_more(B.fire_of(tk), Od.total(1n, done), m2, kb, kx, more, k_d2), (Inr{due}, (k_nl, Od.ord_woken4(u, b3, n3, b4, n4, b8, n8, b9, n9, 2n <> done, rs, bx, nx, rx, wok, Od.ord_turn2(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od)))))))))))))))))))))))))))))))))))

def loop2(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Tr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, 2n <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.turn_C(a3, s3, Tr.Kl{m3, p3, t3}, Tr.Bl{b4, lo4, n4}, a1, a2, fl, s1, s2, fs, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Bl{b3, lo3, n3}, n10, n11, e, tk, done, rs, sold, lost)):
  (+eg, +g1) = hg
  (+em, +g2) = g1
  (+ga, +g3) = g2
  (+gb, +gc_) = g3
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  +kl = {Kn.kiln_b(tk, t, q, kb, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a3, s3, m3, c3, p3, b4, n4, rs, tb, lo4, t3, Tr.nest_c(e), False{}, 0, {==}, gc_, oven_clk(t, p03, p3, c3, w3, Od.total(2n, done), k_ov3), q0, Od.ord_low4(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 2n <> rs, od), q4, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{80n}}, [T.Claim{T.V{0n}, T.K{79n}}, T.Claim{T.V{1n}, T.K{1n}}], [c2, Od.total(1n, done)], (K.clk_le(t, c2, p2, oven_clk(t, p02, p2, c2, w2, Od.total(1n, done), k_ov2)), (Od.ord_low1(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 2n <> rs, od), Unit{})), {==}), k_fb, k_rb, Kn.room_b_swap(q, Nat.add(kb, Nat.mul(2n, Nat.add(m3, m2))), Nat.add(c2, Od.total(1n, done)), c3, Kn.room_b_to(q, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done)), Nat.add(kb, Nat.mul(2n, Nat.add(m3, m2))), Nat.add(c2, Od.total(1n, done)), c3, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{2n}, T.V{1n}}}}}, [], [kb, m3, m2], Unit{}, {==}), A.le_refl(Nat.add(c2, Od.total(1n, done))), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{1n}, T.K{0n}}], [c3, Od.total(2n, done)], (Od.ord_first2(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), Unit{}), {==}), k_ob))) :
    Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a3, s3, m3, c3, p3, b4, n4, rs, Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, K.gain_of(t), K.full_of(t), Tr.nest_c(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n))}
  bake2(Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, Tr.gain(e), Tr.mark(e), Tr.nest_c(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, ov, oven_none(t, p03, p3, c3, w3, Od.total(2n, done), Od.ord_first2(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, od), k_ov3), Ln.line_fits(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done), k_lc), Ln.line_fits(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done), k_ls),
    (%Equal.sym(U32, Tr.gain(e), K.gain_of(t), eg) : Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a3, s3, m3, c3, p3, b4, n4, rs, Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, _, Tr.mark(e), Tr.nest_c(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n)); (%Equal.sym(U32, Tr.mark(e), K.full_of(t), em) : Kn.Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, kb, Od.total(4n, done), m2, Nat.add(c2, Od.total(1n, done)), a3, s3, m3, c3, p3, b4, n4, rs, Tr.mkiln(tk, a3, s3, Tr.Kl{m3, p3, t3}, K.gain_of(t), _, Tr.nest_c(e), False{}, Tr.Bl{b4, lo4, n4}, rs, 0, 4n)); kl)), k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_oo, k_gl, k_fa, k_ra, k_oa, k_d1, k_d2, k_nl, od)

# Any block's update.
def visit_ok(i: Nat, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool, +e: Tr.Gear, +hg: Geared(t, e), +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, i <> rs, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.mvis(i, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, e, tk, done, rs, sold, lost)):
  match i:
    case 0n:
      loop0(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, e, hg, hy)
    case 1n:
      loop1(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, e, hg, hy)
    case 2n:
      loop2(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, e, hg, hy)
    case 3n:
      loop3(b3, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 4n:
      loop4(b4, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 5n:
      loop5(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 6n:
      loop6(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 7n:
      loop7(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 8n:
      loop8(b8, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 9n:
      loop9(b9, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 10n:
      rs10(Nat.is_eq(Two.nap(n10), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 11n:
      rs11(Nat.is_eq(Two.nap(n11), 60n), tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 12n:
      loop12(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 13n:
      loop13(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, u, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, hy)
    case 14n+(+j):
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      Empty.absurd(Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.mvis(14n+j, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, e, tk, done, rs, sold, lost)), Od.ord_none(1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, j, od))

# When the loop is through: nobody is left.
def Through(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, x: Tr.St) -> Data:
  match x:
    case Tr.St{+z, +done, Nil{}, +sold, +lost}:
      Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 0n, Tr.St{z, done, Nil{}, sold, lost})
    case Tr.St{z, done, Con{i, r}, sold, lost}:
      {False{} == True{} : Bool}

def ord_done(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +h: Od.Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{})) -> Od.Ord(0n, 0n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (hlen, {==})))))))))

def through_ok(+tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +u: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, u, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, Nil{}, sold, lost})) -> Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 0n, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, Nil{}, sold, lost}):
  (+c1, +q_1) = hy
  (+c2, +q_2) = q_1
  (+c3, +q_3) = q_2
  (+w1, +q_4) = q_3
  (+w2, +q_5) = q_4
  (+w3, +q_6) = q_5
  (+r, +q_7) = q_6
  (+ta, +q_8) = q_7
  (+ka, +q_9) = q_8
  (+tb, +q_10) = q_9
  (+kb, +q_11) = q_10
  (+ec, +q_12) = q_11
  (+es, +q_13) = q_12
  (+ov, +q_14) = q_13
  (+k_ov1, +q_15) = q_14
  (+k_ov2, +q_16) = q_15
  (+k_ov3, +q_17) = q_16
  (+k_lc, +q_18) = q_17
  (+k_ls, +q_19) = q_18
  (+k_lk, +q_20) = q_19
  (+k_kp, +q_21) = q_20
  (+k_oo, +q_22) = q_21
  (+k_gl, +q_23) = q_22
  (+k_fa, +q_24) = q_23
  (+k_ra, +q_25) = q_24
  (+k_oa, +q_26) = q_25
  (+k_fb, +q_27) = q_26
  (+k_rb, +q_28) = q_27
  (+k_ob, +q_29) = q_28
  (+k_d1, +q_30) = q_29
  (+k_d2, +q_31) = q_30
  (+k_d3, +q_32) = q_31
  (+k_nl, +od) = q_32
  (c1, (c2, (c3, (w1, (w2, (w3, (r, (ta, (ka, (tb, (kb, (ec, (es, (ov, (k_ov1, (k_ov2, (k_ov3, (k_lc, (k_ls, (k_lk, (k_kp, (k_oo, (k_gl, (k_fa, (k_ra, (k_oa, (k_fb, (k_rb, (k_ob, (k_d1, (k_d2, (k_d3, (k_nl, ord_done(u, b3, n3, b4, n4, b8, n8, b9, n9, done, od))))))))))))))))))))))))))))))))))

def ord_out(+b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +i: Nat, +rs: +List<Nat>, +h: Od.Ord(0n, 0n, b3, n3, b4, n4, b8, n8, b9, n9, done, i <> rs)) -> {False{} == True{} : Bool}:
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  hleft

def run_ok(fuel: Nat, +tk: B.Tick, +t: M.Timing, +m: Nat, +l: Nat, +q: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +p01: U32, +p02: U32, +p03: U32, +hl: T.Le(l, Nat.mul(3n, m)), +q4: T.Le(q, 4n), +q0: Kn.Zero(B.fire_of(tk), q), +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +uc: T.Le(Nat.mul(80n, jc), hc), +us: T.Le(Nat.mul(80n, js), hs), +e: Tr.Gear, +hg: Geared(t, e), x: Tr.St, +hy: Loop(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, fuel, x)) -> Through(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, Tr.mrun(fuel, e, tk, x)):
  match fuel x:
    case 0n Tr.St{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +done, Nil{}, +sold, +lost}:
      hy
    case 0n Tr.St{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +done, Con{+i, +rs}, +sold, +lost}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+ov, +q_14) = q_13
      (+k_ov1, +q_15) = q_14
      (+k_ov2, +q_16) = q_15
      (+k_ov3, +q_17) = q_16
      (+k_lc, +q_18) = q_17
      (+k_ls, +q_19) = q_18
      (+k_lk, +q_20) = q_19
      (+k_kp, +q_21) = q_20
      (+k_oo, +q_22) = q_21
      (+k_gl, +q_23) = q_22
      (+k_fa, +q_24) = q_23
      (+k_ra, +q_25) = q_24
      (+k_oa, +q_26) = q_25
      (+k_fb, +q_27) = q_26
      (+k_rb, +q_28) = q_27
      (+k_ob, +q_29) = q_28
      (+k_d1, +q_30) = q_29
      (+k_d2, +q_31) = q_30
      (+k_d3, +q_32) = q_31
      (+k_nl, +od) = q_32
      ord_out(b3, n3, b4, n4, b8, n8, b9, n9, done, i, rs, od)
    case 1n+(+k) Tr.St{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +done, Nil{}, +sold, +lost}:
      through_ok(tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, 1n+k, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, sold, lost, hy)
    case 1n+(+k) Tr.St{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +done, Con{+i, +rs}, +sold, +lost}:
      run_ok(k, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, e, hg, Tr.mvis(i, Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, e, tk, done, rs, sold, lost), visit_ok(i, tk, t, m, l, q, jc, js, hc, hs, gc, gs, s0, h0, c0, p01, p02, p03, hl, q4, q0, tc, ts, uc, us, k, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, rs, sold, lost, e, hg, hy))
