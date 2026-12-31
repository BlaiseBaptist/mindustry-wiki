import sys; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
from tie import GET, MB
from morn import EF,ET,EV,EN,EFOR,HALL,FREE,QC,QS,W0,GT,GN,HK,C,SA
from fed2 import *
F1W=F1; F2W=F2(f"Fe.work_of({F1})")
TICK="B.tick_of(now, warm)"
FEED=lambda en,di,ba,it,ca:f"B.Feed{{{en}, {di}, {ba}, {it}, R.Rate{{M.ones({ca}), 0n}}}}"
FEEDS=f"[{FEED('enc','dic','bac',C,'ca')}, {FEED('ens','dis','bas',SA,'sa')}]"
PLANT=f"B.Plant{{parts, {FEEDS}}}"
STATE="B.State{cells, order, [l1, l2], clock, warm, False{}}"
RUN=lambda w:f"B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, {TICK}, {w})"
SHUT=lambda r1,k1,r2,k2,w:f"B.close(B.Pour{{[Nat.min({r1}, 5n), Nat.min({r2}, 5n)], P.plus({k1}, 0n), P.plus({k2}, 0n), {w}}}, now, False{{}})"
BR=lambda it:f"Nat.mul(m, Pl.brim(Pl.p_k(p), {it}))"
SM=lambda xs,it:f"Ta.sum({xs}, Ta.InLine{{{it}, m}})"
RES=[("nx","B.State"),("work","Nat"),("si","Nat"),("lv1","Nat"),("lv2","Nat")]
RESN=lambda nx,wk,si,a,b:f"Night({EN}, {GN}, top, now, warm, {SUN}, xs, {nx}, {wk}, {si}, {a}, {b})"
STX=f"{EV}, {GT}, +top: Nat, +now: Nat, +warm: Bool, {SUT}, +xs: +List<Sp.Spot>"
NIGHT=[f"{{nx == B.State{{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], now, True{{}}, False{{}}}} : B.State}}",
 f"Mr.Morn({EN}, {GN}, 1n+top, B.later(now), cells2, order2, ys, g1, g2)",
 f"Arr.Covered(g1, {QC}, 1n+p1, Nat.add(Nat.mul(Nat.min(lv1, 5n), 1n+p1), Dt.debt(lv1, n1, p1, ca, d1)))",
 f"Arr.Covered(g2, {QS}, 1n+p2, Nat.add(Nat.mul(Nat.min(lv2, 5n), 1n+p2), Dt.debt(lv2, n2, p2, sa, d2)))",
 f"Kept({SM('xs',C)}, {SM('ys',C)}, owed, Nat.mul(m, work), {BR(C)})",
 f"Kept({SM('xs',SA)}, {SM('ys',SA)}, owed, Nat.mul(m, work), {BR(SA)})",
 f"Cold(warm, owed, Nat.mul(m, work), {SM('ys',C)}, {BR(C)}, {SM('ys',SA)}, {BR(SA)})",
 f"Bk.Honest(ts, Nat.add(work, Ta.sum(xs, Ta.Worth{{}})), Nat.add(Nat.mul(40n, si), Ta.sum(ys, Ta.Worth{{}})))"]
EVE=lambda ys,w:f"Sc.Eve{{{SM(ys,C)}, {SM(ys,SA)}, Nat.add(Ta.sum({ys}, Ta.Worth{{}}), Nat.mul(40n, Sl.sold_of({w})))}}"
ETI=ET_("h1","h2")
SCENE=lambda ys,w:f"Tu.Scene{{{ETI}, {TICK}, z, {EVE(ys,w)}, top}}"
TALL=lambda ys,w0,zs,sold:f"Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), {SM(ys,C)}, {SM(ys,SA)}, {w0}, {SM(zs,C)}, {SM(zs,SA)}, Ta.sum({zs}, Ta.Yet{{}}), Ta.sum({zs}, Ta.Did{{}}), Nat.add(Ta.sum({zs}, Ta.Worth{{}}), Nat.mul(40n, {sold})))"
H=f'''# One tick of a checked print, whatever comes in: the law day_is.

# a: the line before the tick, b: after it.
def Kept(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Data:
  St.OneOf(T.Le(Nat.add(a, owed), Nat.add(b, done)), T.Le(full, b))

# Why less was done than is owed: a line was short, or it is the first tick.
def Cold(+warm: Bool, +owed: Nat, +done: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat) -> Data:
  St.OneOf(T.Le(owed, done), St.OneOf({{warm == False{{}} : Bool}}, St.OneOf(T.Le(1n+coal, cf), T.Le(1n+sand, sf))))

# nx: the machine after the tick. work, si: the work done and the silicon that
# left. lv1, lv2: the items that are left at the inlets.
def Night({STX}, +nx: B.State, +work: Nat, +si: Nat, +lv1: Nat, +lv2: Nat) -> Data:
  Sigma<&2, &2, +List<B.Cell>, +cells2 => Sigma<&2, &2, +List<Nat>, +order2 => Sigma<&2, &2, +List<Sp.Spot>, +ys => Sigma<&2, &2, Nat, +g1 => Sigma<&2, &2, Nat, +g2 => {both(NIGHT)}>>>>>

# ---- The machine's tick in parts ----

def count_of(f: B.Fill) -> Nat:
  match f:
    case B.Fill{{rest, k, w}}:
      k

def split_two({EV}, {GA}, +now: Nat, +warm: Bool, +r1: Nat, +k1: Nat, +w1: B.Work, f: B.Fill) ->
    {{B.close(B.ran(parts, {TICK}, B.absorb(B.capped(1n, f), B.Pour{{[Nat.min(r1, 5n)], P.plus(k1, 0n), 0n, w1}}, {SA})), now, False{{}}) == {SHUT("r1","k1","In.rest_of(f)","count_of(f)",RUN("Fe.work_of(f)"))} : B.After}}:
  match f:
    case B.Fill{{+r, +k, +w}}:
      {{==}}

def split_one({EV}, {GA}, +now: Nat, +warm: Bool, +sa: Bool, +l2: Nat, +w0: B.Work, f: B.Fill) ->
    {{B.close(B.ran(parts, {TICK}, B.pour([{FEED('ens','dis','bas',SA,'sa')}], parts, {TICK}, [l2], B.absorb(B.capped(1n, f), B.Pour{{Nil{{}}, 0n, 0n, w0}}, {C}))), now, False{{}}) ==
      {SHUT("In.rest_of(f)","count_of(f)",f"In.rest_of({F2('Fe.work_of(f)')})",f"count_of({F2('Fe.work_of(f)')})",RUN(f"Fe.work_of({F2('Fe.work_of(f)')})"))} : B.After}}:
  match f:
    case B.Fill{{+r, +k, +w}}:
      split_two({EN}, {GAN}, now, warm, r, k, w, {F2("w")})

def split_is({EV}, {GA}, +clock: Nat, +now: Nat, +en: {{B.later(clock) == now : Nat}}, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +ca: Bool, +l1: Nat, +sa: Bool, +l2: Nat) ->
    {{B.tick({PLANT}, {STATE}) == {SHUT(f"In.rest_of({F1W})",f"count_of({F1W})",f"In.rest_of({F2W})",f"count_of({F2W})",RUN(f"Fe.work_of({F2W})"))} : B.After}}:
  %en : {{B.tick({PLANT}, {STATE}) == {SHUT(f"In.rest_of({F1W})",f"count_of({F1W})",f"In.rest_of({F2W})",f"count_of({F2W})",RUN(f"Fe.work_of({F2W})")).replace("now","_")} : B.After}}
  split_one({EN}, {GAN}, B.later(clock), warm, sa, l2, {W}, {F1W.replace("now","B.later(clock)")})

# ---- The books of the run ----

def kept_end(+m: Nat, +b: Nat, +full: Nat, +a: Nat, +s0: Nat, +s: Nat, +s2: Nat, +owed: Nat, +did: Nat, +work: Nat, +ef: {{full == Nat.mul(m, b) : Nat}}, +e2: {{s2 == s : Nat}}, +in: T.Le(Nat.add(a, owed), s0), +dw: T.Le(did, work), h: Tl.Shown(m, b, s0, s, 0n, did)) -> Kept(a, s2, owed, Nat.mul(m, work), full):
  %Equal.sym(Nat, s2, s, e2) : Kept(a, _, owed, Nat.mul(m, work), full)
  %Equal.sym(Nat, full, Nat.mul(m, b), ef) : Kept(a, s, owed, Nat.mul(m, work), _)
  kept_go(m, b, a, s0, s, owed, did, work, in, dw, h)

def cold_go(+m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +owed: Nat, +did: Nat, +work: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +dw: T.Le(did, work), h: Tl.Why(m, k, warm, bc, bs, c, s, 0n, did)) -> Cold(warm, owed, Nat.mul(m, work), c, Nat.mul(m, bc), s, Nat.mul(m, bs)):
  match h:
    case Inl{{+e}}:
      Inl{{A.le_trans(owed, Nat.mul(m, k), Nat.mul(m, work), hw, A.mul_le_mul_l(m, k, work, (%Equal.trans(Nat, did, Nat.add(did, 0n), k, Equal.sym(Nat, Nat.add(did, 0n), did, A.add_zero(did)), e) : T.Le(_, work)
        dw)))}}
    case Inr{{Inl{{+x}}}}:
      Inr{{Inl{{x}}}}
    case Inr{{Inr{{Inl{{+x}}}}}}:
      Inr{{Inr{{Inl{{x}}}}}}
    case Inr{{Inr{{Inr{{+x}}}}}}:
      Inr{{Inr{{Inr{{x}}}}}}

# wx: what the print held before the tick, w: what was sold in the feeds.
def honest_end(t: M.Timing, +wx: Nat, +wy: Nat, +w: Nat, +did: Nat, +work: Nat, +wz: Nat, +wn: Nat, +sold: Nat, +e: {{wy == wx : Nat}}, +en: {{wn == wz : Nat}}, +le: Bk.Honest(t, work, did), +h: Bk.Honest(t, Nat.add(Nat.add(wy, w), did), Nat.add(wz, Nat.mul(40n, sold)))) -> Bk.Honest(t, Nat.add(work, wx), Nat.add(Nat.mul(40n, sold), wn)):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      %e : T.Le(Nat.add(work, _), Nat.add(Nat.mul(40n, sold), wn))
      %Equal.sym(Nat, wn, wz, en) : T.Le(Nat.add(work, wy), Nat.add(Nat.mul(40n, sold), _))
      T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Plus{{T.V{{5n}}, T.V{{4n}}}}}}, [T.Claim{{T.V{{0n}}, T.V{{3n}}}}, T.Claim{{T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.V{{3n}}}}, T.Plus{{T.V{{4n}}, T.V{{5n}}}}}}], [work, wy, w, did, wz, Nat.mul(40n, sold)], (le, (h, Unit{{}})), {{==}})

# ---- The evening ----

def deliver_good(+wrong: Bool, +lost: Bool, +a: M.No(wrong), +b: M.No(lost)) -> {{False{{}} || (lost || wrong) == False{{}} : Bool}}:
  %Equal.sym(Bool, wrong, False{{}}, a) : {{False{{}} || (lost || _) == False{{}} : Bool}}
  %Equal.sym(Bool, lost, False{{}}, b) : {{False{{}} || (_ || False{{}}) == False{{}} : Bool}}
  {{==}}

def work_eq(+t: M.Timing, +fault: Bool, +cells: +List<B.Cell>, +cells2: +List<B.Cell>, +did: Nat, +ef: {{fault == False{{}} : Bool}}, +h: Wk.Paces(t, did, cells, cells2)) -> Wk.Counts(t, did, M.deliver(fault, T.paced(t, Lw.clocks(cells), Lw.clocks(cells2)))):
  %Equal.sym(Bool, fault, False{{}}, ef) : Wk.Counts(t, did, M.deliver(_, T.paced(t, Lw.clocks(cells), Lw.clocks(cells2))))
  h

def oks({EV}, +cells: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +c2: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Pu.Stand({HALL("cells","now","cap")}, None{{}}, zs, B.Work{{c2, done, Nil{{}}, sold, wrong, lost}})) -> M.Both(M.No(wrong), M.No(lost)):
  (bl, ok) = h
  ok

'''
AFT=lambda w:SHUT("lv1","k1","lv2","k2",w)
LIVE=lambda w:f"B.after({PLANT}, {AFT(w)})"
SIL=lambda w:f"M.silicon_in(B.report_of({AFT(w)}))"
LAB=lambda w:f"T.between(ts, T.Dial{{False{{}}, Lw.clocks(cells)}}, Lw.dial({LIVE(w)}))"
NEV=[("lv1","Nat"),("k1","Nat"),("lv2","Nat"),("k2","Nat"),("h1","Nat"),("h2","Nat"),("ys","+List<Sp.Spot>"),("w","B.Work")]
NET=", ".join(f"+{a}: {b}" for a,b in NEV); NEN=", ".join(a for a,b in NEV)
IN=[("wo",FACT[5][1]),("s1",FACT[6][1]),("s2",FACT[7][1]),("c1",FACT[8][1].replace("r1","lv1")),("c2",FACT[9][1].replace("r2","lv2"))]
INT=", ".join(f"+{a}: {b}" for a,b in IN); INN=", ".join(a for a,b in IN)
BASE=f"{ST}, {DT}, {SUT}, {CKT}"; BASEN=f"{SN}, {DN}, {SUN}, {CKN}"
OUTW="B.Work{c2x, done, Nil{}, sold, wrong, lost}"
H+=f'''def kept_go(+m: Nat, +b: Nat, +a: Nat, +s0: Nat, +s: Nat, +owed: Nat, +did: Nat, +work: Nat, +in: T.Le(Nat.add(a, owed), s0), +dw: T.Le(did, work), h: Tl.Shown(m, b, s0, s, 0n, did)) -> Kept(a, s, owed, Nat.mul(m, work), Nat.mul(m, b)):
  match h:
    case Inl{{x}}:
      Inl{{A.le_trans(Nat.add(a, owed), s0, Nat.add(s, Nat.mul(m, work)), in, A.le_trans(s0, Nat.add(s, Nat.mul(m, did)), Nat.add(s, Nat.mul(m, work)), x, A.add_le_add_l(s, Nat.mul(m, did), Nat.mul(m, work), A.mul_le_mul_l(m, did, work, dw))))}}
    case Inr{{x}}:
      Inr{{A.le_trans(Nat.mul(m, b), Nat.add(Nat.mul(m, b), Nat.mul(m, 0n)), s, A.le_add_r(Nat.mul(m, b), Nat.mul(m, 0n)), x)}}

def tall_now({EV}, +warm: Bool, +c0: Nat, +s0: Nat, +w0: Nat, +c: Nat, +s: Nat, +y: Nat, +d: Nat, +w: Nat, +e: {{y == 0n : Nat}}, +h: Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), c0, s0, w0, c, s, y, d, w)) -> Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), c0, s0, w0, c, s, 0n, d, w):
  %e : Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), c0, s0, w0, c, s, _, d, w)
  h
'''
H=H.replace(H[H.index("def kept_end("):H.index("def cold_go(")],"")
ke=f'''
def kept_end(+m: Nat, +b: Nat, +a: Nat, +s0: Nat, +s: Nat, +s2: Nat, +owed: Nat, +did: Nat, +work: Nat, +e2: {{s2 == s : Nat}}, +in: T.Le(Nat.add(a, owed), s0), +dw: T.Le(did, work), h: Tl.Shown(m, b, s0, s, 0n, did)) -> Kept(a, s2, owed, Nat.mul(m, work), Nat.mul(m, b)):
  %Equal.sym(Nat, s2, s, e2) : Kept(a, _, owed, Nat.mul(m, work), Nat.mul(m, b))
  kept_go(m, b, a, s0, s, owed, did, work, in, dw, h)

def cold_as(+m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +c2: Nat, +s2: Nat, +owed: Nat, +did: Nat, +work: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +dw: T.Le(did, work), +ec: {{c2 == c : Nat}}, +es: {{s2 == s : Nat}}, h: Tl.Why(m, k, warm, bc, bs, c, s, 0n, did)) -> Cold(warm, owed, Nat.mul(m, work), c2, Nat.mul(m, bc), s2, Nat.mul(m, bs)):
  %Equal.sym(Nat, c2, c, ec) : Cold(warm, owed, Nat.mul(m, work), _, Nat.mul(m, bc), s2, Nat.mul(m, bs))
  %Equal.sym(Nat, s2, s, es) : Cold(warm, owed, Nat.mul(m, work), c, Nat.mul(m, bc), _, Nat.mul(m, bs))
  cold_go(m, k, warm, bc, bs, c, s, owed, did, work, hw, dw, h)

# No block is due any more.
def none_yet(xs: +List<Sp.Spot>, parts: +List<B.Part>, cells: +List<B.Cell>, olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, h: Sp.Good(parts, xs, cells, olds, r, Nil{{}}, done, k)) -> {{Ta.sum(xs, Ta.Yet{{}}) == 0n : Nat}}:
  match xs parts cells olds:
@@NONE@@
'''
H+=ke
NW=RESN("NX","WK","SI","lv1","lv2")
def night(w): return RESN(f"B.live_state({LIVE(w)})",LAB(w),SIL(w),"lv1","lv2")
ZW=lambda s:f"Ta.sum(Wa.wake_all(zs, c2x), {s})"
# covered is monotone in the credit
H+=f'''def covered_low(+g: Nat, +h: Nat, +q: Nat, +u: Nat, +lv: Nat, +le: T.Le(g, h), +c: Arr.Covered(h, q, u, lv)) -> Arr.Covered(g, q, u, lv):
  A.le_trans(Nat.mul(g, u), Nat.mul(h, u), Nat.mul(q, lv), A.mul_le_mul_r(g, h, u, le), c)

def books({BASE}, {NET}, {INT}, +zs: +List<Sp.Spot>, +c2x: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ok: {{False{{}} || (lost || wrong) == False{{}} : Bool}},
  +wk: Wk.Counts(ts, Ta.sum(zs, Ta.Did{{}}), {LAB(OUTW)}), +ta: {TALL("ys",f"Nat.add(Ta.sum(ys, Ta.Worth{{}}), Nat.mul(40n, Sl.sold_of(w)))","zs","sold").replace("Ta.sum(zs, Ta.Yet{})","0n")},
  nx: Mr.Next({EN}, {GN}, 1n+top, B.later(now), c2x, Wa.rev(done), Wa.wake_all(zs, c2x), h1, h2)) -> {night(OUTW)}:
  (dw, hon) = wk
  (t1, t2) = ta
  (tc, ts2) = t1
  (wy, ho) = t2
  (+gc2, m1) = nx
  (+gs2, m2) = m1
  (lows, mo) = m2
  (lc2, ls2) = lows
  +ys2 = {{Wa.wake_all(zs, c2x) : +List<Sp.Spot>}}
  +work = {{{LAB(OUTW)} : Nat}}
  +did = {{Ta.sum(zs, Ta.Did{{}}) : Nat}}
  (c2x, (Wa.rev(done), (ys2, (gc2, (gs2, ((%Equal.sym(Bool, False{{}} || (lost || wrong), False{{}}, ok) : {{B.State{{c2x, Wa.rev(done), [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], now, True{{}}, _}} == B.State{{c2x, Wa.rev(done), [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], now, True{{}}, False{{}}}} : B.State}}
      {{==}}), (mo, (covered_low(gc2, h1, {QC}, 1n+p1, Nat.add(Nat.mul(Nat.min(lv1, 5n), 1n+p1), Dt.debt(lv1, n1, p1, ca, d1)), lc2, c1), (covered_low(gs2, h2, {QS}, 1n+p2, Nat.add(Nat.mul(Nat.min(lv2, 5n), 1n+p2), Dt.debt(lv2, n2, p2, sa, d2)), ls2, c2),
    (kept_end(m, Pl.brim(Pl.p_k(p), {C}), {SM("xs",C)}, {SM("ys",C)}, {SM("zs",C)}, {SM("ys2",C)}, owed, did, work, Ni.line_wake(zs, c2x, {C}, m), s1, dw, tc),
    (kept_end(m, Pl.brim(Pl.p_k(p), {SA}), {SM("xs",SA)}, {SM("ys",SA)}, {SM("zs",SA)}, {SM("ys2",SA)}, owed, did, work, Ni.line_wake(zs, c2x, {SA}, m), s2, dw, ts2),
    (cold_as(m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), {SM("zs",C)}, {SM("zs",SA)}, {SM("ys2",C)}, {SM("ys2",SA)}, owed, did, work, hw, dw, Ni.line_wake(zs, c2x, {C}, m), Ni.line_wake(zs, c2x, {SA}, m), wy),
      (%Equal.sym(Bool, False{{}} || (lost || wrong), False{{}}, ok) : Bk.Honest(ts, Nat.add(work, Ta.sum(xs, Ta.Worth{{}})), Nat.add(Nat.mul(40n, M.deliver(_, sold)), Ta.sum(ys2, Ta.Worth{{}})))
        honest_end(ts, Ta.sum(xs, Ta.Worth{{}}), Ta.sum(ys, Ta.Worth{{}}), Nat.mul(40n, Sl.sold_of(w)), did, work, Ta.sum(zs, Ta.Worth{{}}), Ta.sum(ys2, Ta.Worth{{}}), sold, wo, Ni.worth_wake(zs, c2x), hon, ho))))))))))))))

# out: the work at the end of the run.
def evening({BASE}, {NET}, {INT}, +le: T.Le(now, 19n), +zs: +List<Sp.Spot>, +n: Nat, out: B.Work, +nil: {{Se.todo_of(out) == Nil{{}} : +List<Nat>}}, +st: Pu.Stand({ETI}, None{{}}, zs, out), +ou: Ta.Outlets(Pl.p_outs(p), zs, 0n, 0n), +fu: Pu.Fuel(n, 1n+top, out), +lev: Sc.Level({ETI}, warm, {EVE("ys","w")}, zs, out)) -> {night("out")}:
  match out:
    case B.Work{{+c2x, +done, Nil{{}}, +sold, +wrong, +lost}}:
      +oo = {{oks({EN}, cells, now, Sp.Tied{{h1, h2}}, zs, c2x, done, sold, wrong, lost, st) : M.Both(M.No(wrong), M.No(lost))}}
      +ok = {{deliver_good(wrong, lost, M.fst(M.No(wrong), M.No(lost), oo), M.snd(M.No(wrong), M.No(lost), oo)) : {{False{{}} || (lost || wrong) == False{{}} : Bool}}}}
      +go = {{Mr.good_in({EN}, cells, now, Sp.Tied{{h1, h2}}, zs, c2x, done, sold, wrong, lost, st) : Sp.Good(parts, zs, c2x, cells, Sp.Rule{{ts, o, g, vq, vs, m, owed, now, Sp.Tied{{h1, h2}}}}, Nil{{}}, done, 0n)}}
      books({BASEN}, {NEN}, {INN}, zs, c2x, done, sold, wrong, lost, ok, work_eq(ts, False{{}} || (lost || wrong), cells, c2x, Ta.sum(zs, Ta.Did{{}}), ok, Wk.work_is(parts, zs, c2x, cells, Sp.Rule{{ts, o, g, vq, vs, m, owed, now, Sp.Tied{{h1, h2}}}}, Nil{{}}, done, 0n, go)),
        tall_now({EN}, warm, {SM("ys",C)}, {SM("ys",SA)}, Nat.add(Ta.sum(ys, Ta.Worth{{}}), Nat.mul(40n, Sl.sold_of(w))), {SM("zs",C)}, {SM("zs",SA)}, Ta.sum(zs, Ta.Yet{{}}), Ta.sum(zs, Ta.Did{{}}), Nat.add(Ta.sum(zs, Ta.Worth{{}}), Nat.mul(40n, sold)), none_yet(zs, parts, c2x, cells, Sp.Rule{{ts, o, g, vq, vs, m, owed, now, Sp.Tied{{h1, h2}}}}, done, 0n, go), lev),
        Mr.morn_next({EN}, {GN}, n, 1n+top, cells, now, h1, h2, zs, c2x, done, sold, wrong, lost, le, kc, ks, mk, few, st, ou, fu))
    case B.Work{{+c2x, +done, Con{{+i, +rr}}, +sold, +wrong, +lost}}:
      Empty.absurd({night("B.Work{c2x, done, i <> rr, sold, wrong, lost}")}, M.clash(Equal.cong(+List<Nat>, Bool, y => is_nil(y), i <> rr, Nil{{}}, nil)))

def over_open({BASE}, {NET}, {INT}, +le: T.Le(now, 19n), +out: B.Work, h: Tu.Over({SCENE("ys","w")}, out)) -> {night("out")}:
  (nil, h1x) = h
  (+n, h2x) = h1x
  (+zs, h3x) = h2x
  (st, h4x) = h3x
  (ou, h5x) = h4x
  (fu, lev) = h5x
  evening({BASEN}, {NEN}, {INN}, le, zs, n, out, nil, st, ou, fu, lev)

# ---- The run ----

def fuel_run(+a: Nat, +b: Nat, +top: Nat, w: B.Work, +le: T.Le(a, b), h: Pu.Fuel(a, top, w)) -> Pu.Fuel(b, top, w):
  match w:
    case B.Work{{+cells, +done, +todo, sold, wrong, lost}}:
      (x, y) = h
      (A.le_trans(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, S.naps(cells))), a, b, x, le), y)

def tall_start({EV}, +warm: Bool, +c0: Nat, +s0: Nat, +w0: Nat, +y: Nat, +d: Nat, +ey: {{y == Pl.p_k(p) : Nat}}, +ed: {{d == 0n : Nat}}) -> Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), c0, s0, w0, c0, s0, y, d, w0):
  %Equal.sym(Nat, y, Pl.p_k(p), ey) : Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), c0, s0, w0, c0, s0, _, d, w0)
  %Equal.sym(Nat, d, 0n, ed) : Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), c0, s0, w0, c0, s0, Pl.p_k(p), _, w0)
  Tl.tall_new(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), {C}), Pl.brim(Pl.p_k(p), {SA}), c0, s0, w0)

def day_run({BASE}, +le: T.Le(now, 19n), +lv1: Nat, +k1: Nat, +lv2: Nat, +k2: Nat, +w: B.Work, h: Fe.{FEDT}lv1, lv2, w)) -> {night(RUN("w"))}:
  (+h1, y1) = h
  (+h2, y2) = y1
  (+ys, y3) = y2
  (st, y4) = y3
  (ou, y5) = y4
  (fu, y6) = y5
  (ye, y7) = y6
  (di, y8) = y7
  (wo, y9) = y8
  (s1, y10) = y9
  (s2, y11) = y10
  (c1, c2) = y11
  over_open({BASEN}, {NEN}, {INN}, le, {RUN("w")}, Tu.runs_is(Nat.mul(4n, List.length(&2, B.Part, parts)), {SCENE("ys","w")}, w,
    (Mr.firm_now({EN}, z, cells, now, Sp.Tied{{h1, h2}}, warm, fix), (ys, (st, (ou, (fuel_run(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts)), 1n+top, w, big, fu),
      tall_start({EN}, warm, {SM("ys",C)}, {SM("ys",SA)}, Nat.add(Ta.sum(ys, Ta.Worth{{}}), Nat.mul(40n, Sl.sold_of(w))), Ta.sum(ys, Ta.Yet{{}}), Ta.sum(ys, Ta.Did{{}}), ye, di))))))))

# ---- The tick ----

def day_as({EV}, {GT}, {GA}, +top: Nat, +now: Nat, +warm: Bool, {SUT}, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +lv1: Nat, +lv2: Nat, +a: B.After, +b: B.After, +e: {{a == b : B.After}},
  +h: {RESN(f"B.live_state(B.after({PLANT}, b))",f"T.between(ts, T.Dial{{False{{}}, Lw.clocks(cells)}}, Lw.dial(B.after({PLANT}, b)))","M.silicon_in(B.report_of(b))","lv1","lv2")}) -> {RESN(f"B.live_state(B.after({PLANT}, a))",f"T.between(ts, T.Dial{{False{{}}, Lw.clocks(cells)}}, Lw.dial(B.after({PLANT}, a)))","M.silicon_in(B.report_of(a))","lv1","lv2")}:
  %Equal.sym(B.After, a, b, e) : {RESN(f"B.live_state(B.after({PLANT}, _))",f"T.between(ts, T.Dial{{False{{}}, Lw.clocks(cells)}}, Lw.dial(B.after({PLANT}, _)))","M.silicon_in(B.report_of(_))","lv1","lv2")}
  h
'''
import itertools
NO=""
for t in itertools.product([0,1],repeat=4):
    hd=["x","p","c","c0"]; tl=["xr","ps","cs","os"]
    pat=" ".join("Nil{}" if not b else "Con{+%s, +%s}"%(hd[i],tl[i]) for i,b in enumerate(t))
    v="x <> xr" if t[0] else "Nil{}"
    if sum(t)==0: NO+=f"    case {pat}:\n      {{==}}\n"
    elif sum(t)==4: NO+=f'''    case {pat}:
      (hd, tl) = h
      (fit, q) = hd
      (q1, q2) = q
      Ni.two(Ta.val(Ta.Yet{{}}, x), 0n, Ta.sum(xr, Ta.Yet{{}}), 0n, yet_one(x, Mr.none_due(Sp.fresh_of(x), q1)), none_yet(xr, ps, cs, os, r, done, 1n+k, tl))
'''
    else: NO+=f"    case {pat}:\n      Empty.absurd({{Ta.sum({v}, Ta.Yet{{}}) == 0n : Nat}}, h)\n"
H=H.replace("@@NONE@@\n",NO)
from tie import SP5, sp
H=H.replace("# No block is due any more.\n","def yet_one(x: Sp.Spot, +h: {Sp.fresh_of(x) == False{} : Bool}) -> {Ta.val(Ta.Yet{}, x) == 0n : Nat}:\n  match x:\n"+"".join(f"    case {sp(k,f)}:\n      "+("Equal.cong(Bool, Nat, y => M.ones(y), fresh, False{}, h)" if k=="Melt" else "{==}")+"\n" for k,f in SP5)+"\ndef is_nil(xs: +List<Nat>) -> Bool:\n  match xs:\n    case Nil{}:\n      True{}\n    case Con{x, r}:\n      False{}\n\n# No block is due any more.\n")
LVX=f"B.Live{{{PLANT}, {STATE}}}"
H+=f'''
law day_is:
  @@FORS@@
  for +clock: Nat
  for +en: {{B.later(clock) == now : Nat}}
  for +le: T.Le(now, 19n)
  for +low1: {LO1}
  for +low2: {LO2(F1).replace("work_of","Fe.work_of")}
  {RESN(f"B.live_state(B.step({LVX}))",f"T.between(ts, Lw.dial({LVX}), Lw.dial(B.step({LVX})))",f"B.silicon({LVX})",f"In.rest_of({F1W})",f"In.rest_of({F2W})")}

def day_is({CTXN}, {SIN}, clock, en, le, low1, low2):
  day_as({EN}, {GN}, {GAN}, top, now, warm, {SUN}, xs, cells, In.rest_of({F1W}), In.rest_of({F2W}), B.tick({PLANT}, {STATE}), {SHUT(f"In.rest_of({F1W})",f"count_of({F1W})",f"In.rest_of({F2W})",f"count_of({F2W})",RUN(f"Fe.work_of({F2W})"))},
    split_is({EN}, {GAN}, clock, now, en, warm, cells, order, ca, l1, sa, l2),
    day_run({BASEN}, le, In.rest_of({F1W}), count_of({F1W}), In.rest_of({F2W}), count_of({F2W}), Fe.work_of({F2W}), Fe.pour_is({CTXN}, {SIN}, low1, low2)))
'''
H=H.replace("@@FORS@@",fors(CTX+", "+SIT))
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoTally","Ta"),("AutoGoes","Go"),("AutoTie","Ti"),("AutoNight","Ni"),("AutoMorn","Mr"),("AutoInlet","In"),("AutoFed","Fe"),("AutoCaps","Ca"),("AutoScene","Sc"),("AutoState","S"),("ThreeDebt","Dt"),("AutoTurn","Tu"),("AutoTall","Tl"),("AutoBooks","Bk"),("AutoWork","Wk"),("AutoWake","Wa"),("Law","Lw"),("AutoSell","Sl"),("Rate","R"),("Ports","P")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoDay.bend','w').write(imports(H,EX3)+H)
