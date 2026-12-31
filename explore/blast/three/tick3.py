#!/usr/bin/env python3
"""Writes model/BlastTrioTick.bend: from tick to tick in the 6x3 with three mixers, for any arrivals."""
from loop3 import *
import count
o.clear()
QN='until(B.later(clock))'; TK='B.tick_of(B.later(clock), warm)'
ENV=dict(t='M.Timing',m='Nat',l='Nat',dm='Nat',ga='Nat',da='Nat',ba='Bool',oa='Nat',gb='Nat',db='Nat',bb='Bool',ob='Nat',s0='Nat',wk='Nat')
EB=', '.join(f'+{k}: {v}' for k,v in ENV.items()); EA=', '.join(ENV)
GHN='c1 c2 c3 ta ka tb kb ec es gc gs ov'.split(); GHB=', '.join(f'+{k}: Nat' for k in GHN); GHA=', '.join(GHN)
SB='+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +wk: Nat'; SA='t, m, l, dm, da, db, oa, ob, s0, wk'
G0_=f'Nat.add(Nat.add(size(b3), size(b4)), {MM})'; H0=f'Nat.add(s0, {G0_})'
PL='Pot{a1, a2, a3, fl}'; PS='Pot{s1, s2, s3, fs}'; AL='Nat.add(Nat.add(a1, a2), a3)'; AS='Nat.add(Nat.add(s1, s2), s3)'
UP=f'U{{{ZP}, +order, +v1, +v2, +clock, +warm, +fault}}'; UX=f'U{{{Z}, order, v1, v2, clock, warm, fault}}'
CCO='clock'
def ST_(clk): return dict(ck1='K.Clk(t, c1, p1)',ck2='K.Clk(t, c2, p2)',ck3='K.Clk(t, c3, p3)',ca='Calm(da, v1, oa)',cb='Calm(db, v2, ob)',
  sc=f'Store(m, l, da, oa, v1, gc, {PL}, b8, lo8, ec, {CC})',ss=f'Store(m, l, db, ob, v2, gs, {PS}, b9, lo9, es, {CC})',
  la=f'Ledger(m, ov, dm, Nat.add({NC}, {H0}), gc)',lb=f'Ledger(m, ov, dm, Nat.add({NS}, {H0}), gs)',cold=f'Either<&2, &2, M.Yes(warm), T.Le({AL}, 0n)>',
  fa='Far_o(ta, b3, lo3)',ra=f'Reach_a(ta, 0n, {QN}, ka)',rma=f'Room_a({QN}, {KA}, c1)',fb='Far_s(tb, b4, lo4)',rb=f'Reach_b(tb, 0n, {QN}, kb)',rmb=f'Room_b({QN}, {KB}, c2, c3)',
  debt=f'Owe(m, dm, {CC}, Nat.add(Nat.mul(80n, {H0}), Nat.add(2477n, ov)))',oo='K.Over_ok(t, ov)',tot=f'Total(wk, {CC}, {H0}, ov)',fo='{fault == False{} : Bool}',od=f'Ord(1n, 56n, {OA}, Nil{{}}, order)')
STATE=ST_('clock')
Y8,Y9=[lambda x: x]*2
P(f'''
# ---- The clock ----

def fires_zero(c: Nat) -> Zero(fires(c), until(B.later(c))):
  match c:
'''+''.join(f"    case {i}n:\n      {'{==}' if (i+1)%5==0 else 'Unit{}'}\n" for i in range(19))+f'''    case 19n+(+c):
      {{==}}

# ---- The feeds, for any arrivals ----

# b: whether an item comes. w, o: what waits and what is owed before. As in BlastPairFeed.
def feed_any(+m: Nat, +l: Nat, +n: Nat, +p: Nat, +b: Bool, +o: Nat, +w: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +bb: Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +hn: T.Le(n, p), +calm: Calm(p, w, o), +hl: T.Le(l, Nat.mul(3n, m)),
  +ok: T.Le(due_of(lev(mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo)), n, p, b, o), p), +use: T.Le(Nat.mul(l, 1n+p), Nat.mul(Nat.mul(80n, m), n)), +hc: T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, w), o))),
  +hb: Belt_f(e, bb, lo), +he: Ends(bb, lo), +hg: T.Le(g, Nat.mul(400n, m)), +kk: K_k(m, l, held_k(Nat.add(s, size(bb)), c), g, len_f(e, bb), 6n, 1n), +pk: Pick(n, p, b, o, w)) ->
    Fed_k(m, l, 1n+p, s, c, lo, stock_k(m, Nat.add(s, size(bb)), c, g), scaled(n, p, b, o, mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo))):
  (+num, +p1) = pk
  (+more, +sm) = p1
  +f = {{mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo) : Fd}}
  +hy = {{low_owed(Nat.is_le(5n, lev(f)), b, n, p, o, w, lev(f), {{==}}, hn, calm, lev_fill(k, U32.is_le(M.gap(), lo), M.ones(b), w, bb, i, todo), ok) : T.Le(S.owed(False{{}}, R.Rate{{n, p}}, b, o), p)}}
  %fill_scaled(k, U32.is_le(M.gap(), lo), num, n, p, b, o, w, bb, i, todo, hy, sm) : Fed_k(m, l, 1n+p, s, c, lo, stock_k(m, Nat.add(s, size(bb)), c, g), _)
  feed_k(m, l, num, 1n+p, s, c, lo, k, Nat.add(Nat.mul(1n+p, w), o), bb, i, todo, g, e, 6n, {{==}}, hl,
    A.le_trans(Nat.mul(l, 1n+p), Nat.mul(Nat.mul(80n, m), n), Nat.mul(Nat.mul(80n, m), num), use, mul_up(Nat.mul(80n, m), n, num, more)), hc, hb, he, hg, kk)
''')
for i in (8,9):
    sg=', '.join(f'+b{k}: Pos, +n{k}: Nat' for k in (3,4,8,9) if k!=i); ag=', '.join(f'b{k}, n{k}' for k in (3,4,8,9) if k!=i)
    P(f'''
# The feeds and the update order.
def Fedo{i}({sg}, f: Fd) -> Data:
  match f:
    case Fd{{level, count, +b{i}, +n{i}, +todo}}:
      Ord(1n, 56n, {OA}, Nil{{}}, todo)

def fedo{i}_round(cond: Bool, {sg}, +v: Nat, +unit: Nat, +count: Nat, +b{i}: Pos, +n{i}: Nat, +todo: +List<Nat>, +h: Fedo{i}({ag}, Fd{{v, count, b{i}, n{i}, todo}})) -> Fedo{i}({ag}, mfed(cond, {i}n, v, unit, count, b{i}, n{i}, todo)):
  match cond:
    case True{{}}:
      ord_in{i}(b{i}, n{i}, {ag}, todo, pushed(b{i}, 0), h)
    case False{{}}:
      h

def fedo{i}_go(r: Nat, {sg}, +open: Bool, +unit: Nat, f: Fd, +h: Fedo{i}({ag}, f)) -> Fedo{i}({ag}, mfill.go(r, {i}n, open, unit, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Fd{{+v, +count, +b, +n, +todo}}:
      fedo{i}_go(p, {ag}, open, unit, mfed(Nat.is_le(unit, v) && can(open, b), {i}n, v, unit, count, b, n, todo), fedo{i}_round(Nat.is_le(unit, v) && can(open, b), {ag}, v, unit, count, b, n, todo, h))

def fedo{i}_cap({sg}, +unit: Nat, f: Fd, +h: Fedo{i}({ag}, f)) -> Fedo{i}({ag}, mcap(unit, f)):
  match f:
    case Fd{{+v, +count, +b, +n, +todo}}:
      h

def fedo{i}_ok({sg}, +open: Bool, +num: Nat, +unit: Nat, +v: Nat, +b{i}: Pos, +n{i}: Nat, +todo: +List<Nat>, +h: Ord(1n, 56n, {OA}, Nil{{}}, todo)) -> Fedo{i}({ag}, mfill({i}n, open, num, unit, v, b{i}, n{i}, todo)):
  fedo{i}_cap({ag}, unit, mfill.go(6n, {i}n, open, unit, Fd{{Nat.add(num, v), 0n, b{i}, n{i}, todo}}), fedo{i}_go(6n, {ag}, open, unit, Fd{{Nat.add(num, v), 0n, b{i}, n{i}, todo}}, h))
''')
P(f'''
# ---- Between two ticks ----

# All they owe so far is made, or held as items (x: with all the blast compound), or credit of the feed.
def Ledger(+m: Nat, +ov: Nat, +dm: Nat, +x: Nat, +g: Nat) -> Data:
  T.Le(dm, Nat.add(Nat.mul(m, Nat.add(Nat.mul(80n, x), ov)), g))

# All the work so far, wk: 80 ticks for each blast compound made or begun, and overtime.
def Total(+wk: Nat, +c: Nat, +x: Nat, +ov: Nat) -> Data:
  Same(Nat.add(wk, c), Nat.add(Nat.add(Nat.mul(80n, x), ov), 237n))

# w, r, o1: the work, the crafts and the overtime of a tick. h0, o0: before it.
def total_on(+wk: Nat, +w: Nat, +c: Nat, +c0: Nat, +h0: Nat, +r: Nat, +x: Nat, +o0: Nat, +o1: Nat, +kp: Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), o1), Nat.add(w, c)), +gl: Same(Nat.add(h0, r), x), +h: Total(wk, c0, h0, o0)) -> Total(Nat.add(w, wk), c, x, Nat.add(o1, o0)):
  (+a1, +a2) = kp
  (+g1, +g2) = gl
  (+b1, +b2) = h
  (@lin{{(W + WK) + C <= (80*XX + (OL + G0)) + 237 ;; W: w ;; WK: wk ;; C: c ;; C0: c0 ;; HH: h0 ;; RR: r ;; XX: x ;; G0: o0 ;; OL: o1 ;; W + C <= (80*RR + C0) + OL := a2 ;; WK + C0 <= (80*HH + G0) + 237 := b1 ;; HH + RR <= XX := g1}}@,
    @lin{{(80*XX + (OL + G0)) + 237 <= (W + WK) + C ;; W: w ;; WK: wk ;; C: c ;; C0: c0 ;; HH: h0 ;; RR: r ;; XX: x ;; G0: o0 ;; OL: o1 ;; (80*RR + C0) + OL <= W + C := a1 ;; (80*HH + G0) + 237 <= WK + C0 := b2 ;; XX <= HH + RR := g2}}@)

# The work of a tick, w1 to w3, each a full step of a mixer or none.
def Worked(+t: M.Timing, +p01: U32, +p02: U32, +p03: U32, +w1: Nat, +w2: Nat, +w3: Nat, z: Z) -> Data:
  match z:
    case {ZP}:
      M.Both(Did(t, w1, p01, p1), M.Both(Did(t, w2, p02, p2), Did(t, w3, p03, p3)))

# A supply line. v: items that wait at the inlet; o: what it owes, in 1 / (1 + p) of an item.
def Store(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +c: Nat) -> Data:
  M.Both(Fits(k), M.Both(T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, v), o))), M.Both(T.Le(g, Nat.mul(400n, m)), M.Both(Belt_f(e, b, lo), M.Both(Ends(b, lo),
    K_k(m, l, held_k(Nat.add(stock(k), size(b)), c), g, len_f(e, b), 6n, 1n))))))

# dm / m: the ticks of work owed so far. da, db: an inlet guarantees a multiple of 1 / (1 + da) of an
# item a tick, and it owes oa of these parts. s0: the blast compound delivered so far. c1 to gs: see Loop.
def State({SB}, {GHB}, u: U) -> Data:
  match u:
    case {UP}:
      {nest(list(STATE.values()))}

# After a tick. ga, gb: the guarantees; ba, bb: whether an item came.
def Ticked({EB}, +p01: U32, +p02: U32, +p03: U32, r: Tk) -> Data:
  match r:
    case Tk{{U{{+z, +order, +v1, +v2, +clock, +warm, +fault}}, +sold}}:
      {''.join(f'Sigma<&2, &2, Nat, +{g} => ' for g in GHN+['w1','w2','w3'])}M.Both(Worked(t, p01, p02, p03, w1, w2, w3, z), State(t, m, l, Nat.add(l, dm), da, db, due_of(v1, ga, da, ba, oa), due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), Nat.add({WW}, wk), {GHA}, U{{z, order, v1, v2, clock, warm, fault}})){'>'*(len(GHN)+3)}

# One more tick is owed: l / m, at most 3.
def owe_add(+m: Nat, +l: Nat, +u: Nat, +a: Nat, +b: Nat, +a1: Nat, +b1: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +le: T.Le(Nat.add(3n, Nat.add(a1, b)), Nat.add(b1, a)), +h: Owe(m, u, a, b)) -> Owe(m, Nat.add(l, u), a1, b1):
  @lin{{(LL + UU) + x1 <= y1 ;; LL: l ;; UU: u ;; MM: m ;; x1: Nat.mul(m, a1) ;; y1: Nat.mul(m, b1) ;; x0: Nat.mul(m, a) ;; y0: Nat.mul(m, b) ;; tw: Nat.mul(m, 3n) ;; ab: Nat.mul(m, Nat.add(a1, b)) ;; e0: Nat.mul(m, Nat.add(3n, Nat.add(a1, b))) ;; e1: Nat.mul(m, Nat.add(b1, a)) ;;
    LL <= tw := A.le_trans(l, Nat.mul(3n, m), Nat.mul(m, 3n), hl, same_l(Nat.mul(3n, m), Nat.mul(m, 3n), swap_mul(3n, m))) ;; UU + x0 <= y0 := h ;; tw + ab <= e0 := same_r(Nat.mul(m, Nat.add(3n, Nat.add(a1, b))), Nat.add(Nat.mul(m, 3n), Nat.mul(m, Nat.add(a1, b))), split_mul(m, 3n, Nat.add(a1, b))) ;;
    x1 + y0 <= ab := same_r(Nat.mul(m, Nat.add(a1, b)), Nat.add(Nat.mul(m, a1), Nat.mul(m, b)), split_mul(m, a1, b)) ;; e0 <= e1 := mul_up(m, Nat.add(3n, Nat.add(a1, b)), Nat.add(b1, a), le) ;; e1 <= y1 + x0 := same_l(Nat.mul(m, Nat.add(b1, a)), Nat.add(Nat.mul(m, b1), Nat.mul(m, a)), split_mul(m, b1, a))}}@
''')
# ledger_fed, from the pair's text with other constants
pt=open(os.path.join(HERE,'..','two','tick.py')).read()
i=pt.index('def ledger_fed('); j=pt.index("# ---- The end of a tick",i)
lf_=pt[i:j].replace('{{','{').replace('}}','}')
lf_=lf_.replace('Nat.mul(2n, m)','Nat.mul(3n, m)').replace('1599n','2477n').replace('1603n','2484n').replace('@lin{2 +','@lin{3 +').replace('(1599 +','(2477 +').replace('(1603 +','(2484 +')
P('# The feeds keep the ledger. n, n1: items of the line before and after; hh: all the blast compound.\n'+lf_)
g=lambda a,b: pt[pt.index(a):pt.index(b,pt.index(a))].replace('{{','{').replace('}}','}')
P(g('def ledger_on(','def seen_most('))
P(g('def seen_most(','def line_same('))
P(g('def k_seen(','# h: what the feeds left').replace('Nat.add(h1, 4n)','Nat.add(h1, 6n)').replace('n, 4n, 1n)','n, 6n, 1n)').replace('0n, 4n, 1n,','0n, 6n, 1n,').replace('H1 + 4','H1 + 6'))
P(f'''
# h: what the feeds left, in ticks of work: that of the items, and c0.
def store_ok(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +n: Nat, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +c: Nat, +w: Nat, +c0: Nat, +o1: Nat, +w6: T.Le(w, 6n),
  +cr: T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+p, v), o))), +top: T.Le(g, Nat.mul(400n, m)), +hj: T.Le(h, Nat.add(Nat.mul(80n, j), c0)),
  +kp: Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), o1), Nat.add(w, c)), +sl: Slot(b, n, 0n, d), +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Store(m, l, p, o, v, g, k, b, lo, e, c):
  (+kp1, +kp2) = kp
  match sl:
    case Inl{{(+a, +s)}}:
      (+fit, +l1) = ln
      (+hb, +l2) = l1
      (+he, +l3) = l2
      (+kk, +js) = l3
      (+j1, +j2) = js
      (fit, (cr, (top, (hb, (ends_seen.of(d, b, lo, same_r(Nat.add(0n, d), 1n, s), he), k_seen(d, m, l, h, held_k(Nat.add(stock(k), size(b)), c), g, len_f(e, b),
        @lin{{H <= (80*N + C) + 6 ;; H: h ;; N: Nat.add(stock(k), size(b)) ;; C: c ;; C0: c0 ;; RR: r ;; OL: o1 ;; W: w ;; J: j ;; H <= 80*J + C0 := hj ;; J <= N + RR := j2 ;; (80*RR + C0) + OL <= W + C := kp1 ;; W <= 6 := w6}}@,
        same_r(Nat.add(0n, d), 1n, s), seen_most(d, s), kk))))))
    case Inr{{(+a, (+y, +s))}}:
      (+fit, +l1) = ln
      (+hb, +l2) = l1
      (fit, (cr, (top, (hb, (ends_nap(b, lo, y), Inl{{@lin{{GG + x1 <= 400*M1 + 8*LL ;; GG: g ;; M1: m ;; LL: l ;; x1: Nat.mul(l, Nat.add(len_f(e, b), 1n)) ;; x2: Nat.mul(l, 1n) ;; GG <= 400*M1 := top ;;
        x1 <= x2 := mul_up(l, Nat.add(len_f(e, b), 1n), 1n, @lin{{N + 1 <= 1 ;; N: len_f(e, b) ;; N <= 0 := len_nap(e, b, y)}}@) ;; x2 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}}@}})))))
''')
P('# Few spore pods or little pyratite is left: then nearly all that is owed is made.\n'+g('def debt_low(','def keep_sum(').replace('T.Le(n, 13n)','T.Le(n, 23n)').replace('158n','237n').replace('<= 158','<= 237').replace('1599','2477').replace('N <= 13','N <= 23'))
P(f'''
# hh: all the blast compound when the tick began.
def debt_ok(+warm: Bool, +m: Nat, +l: Nat, +u: Nat, +v0: Nat, +v1: Nat, +v2: Nat, +w: Nat, +nc: Nat, +ns: Nat, +x: Nat, +c: Nat, +hh: Nat, +c0: Nat, +r: Nat, +o1: Nat, +o0_: Nat, +jc: Nat, +js: Nat, +gc: Nat, +gs: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +c87: T.Le(c, 237n),
  +e0: Same(Nat.add(0n, v0), 1n), +e1: Same(Nat.add(0n, v1), 1n), +e2: Same(Nat.add(0n, v2), 1n), +kp: Same(Nat.add(Nat.add(Nat.mul(80n, r), c0), o1), Nat.add(w, c)), +gl: Same(Nat.add(hh, r), x), +old: Owe(m, u, c0, Nat.add(Nat.mul(80n, hh), Nat.add(2477n, o0_))), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, 23n)>,
  +tc: T.Le(gc, Nat.mul(400n, m)), +ts: T.Le(gs, Nat.mul(400n, m)), +sc: Same(Nat.add(nc, r), jc), +ss: Same(Nat.add(ns, r), js), +la: Ledger(m, Nat.add(o1, o0_), Nat.add(l, u), Nat.add(jc, hh), gc), +lb: Ledger(m, Nat.add(o1, o0_), Nat.add(l, u), Nat.add(js, hh), gs),
  +h: Lack(warm, {s3('v0','v1','v2')}, w, nc, ns)) -> Owe(m, Nat.add(l, u), c, Nat.add(Nat.mul(80n, x), Nat.add(2477n, Nat.add(o1, o0_)))):
  match h:
    case Inl{{+z}}:
      owe_add(m, l, u, c0, Nat.add(Nat.mul(80n, hh), Nat.add(2477n, o0_)), c, Nat.add(Nat.mul(80n, x), Nat.add(2477n, Nat.add(o1, o0_))), hl,
        @lin{{3 + (C + (80*HH + (2477 + G0))) <= (80*XX + (2477 + (OL + G0))) + C0 ;; C: c ;; C0: c0 ;; HH: hh ;; XX: x ;; RR: r ;; W: w ;; V0: v0 ;; V1: v1 ;; V2: v2 ;; OL: o1 ;; G0: o0_ ;; W + C <= (80*RR + C0) + OL := same_r(Nat.add(Nat.add(Nat.mul(80n, r), c0), o1), Nat.add(w, c), kp) ;; HH + RR <= XX := same_l(Nat.add(hh, r), x, gl) ;;
          V0 + (V1 + V2) <= W := z ;; 1 <= 0 + V0 := same_r(Nat.add(0n, v0), 1n, e0) ;; 1 <= 0 + V1 := same_r(Nat.add(0n, v1), 1n, e1) ;; 1 <= 0 + V2 := same_r(Nat.add(0n, v2), 1n, e2)}}@, old)
    case Inr{{Inl{{+z}}}}:
      debt_low(m, Nat.add(o1, o0_), Nat.add(l, u), nc, x, Nat.add(jc, hh), gc, c, cold_low(warm, jc, nc, r, z, sc, cold), tc, c87, same_of(nc, r, jc, hh, x, sc, gl), la)
    case Inr{{Inr{{Inl{{+z}}}}}}:
      debt_low(m, Nat.add(o1, o0_), Nat.add(l, u), nc, x, Nat.add(jc, hh), gc, c, z, tc, c87, same_of(nc, r, jc, hh, x, sc, gl), la)
    case Inr{{Inr{{Inr{{+z}}}}}}:
      debt_low(m, Nat.add(o1, o0_), Nat.add(l, u), ns, x, Nat.add(js, hh), gs, c, z, ts, c87, same_of(ns, r, js, hh, x, ss, gl), lb)

def same_of(+n: Nat, +r: Nat, +j: Nat, +hh: Nat, +x: Nat, +a: Same(Nat.add(n, r), j), +b: Same(Nat.add(hh, r), x)) -> Same(Nat.add(n, x), Nat.add(j, hh)):
  (@lin{{N + XX <= J + HH ;; N: n ;; RR: r ;; J: j ;; HH: hh ;; XX: x ;; N + RR <= J := same_l(Nat.add(n, r), j, a) ;; XX <= HH + RR := same_r(Nat.add(hh, r), x, b)}}@,
    @lin{{J + HH <= N + XX ;; N: n ;; RR: r ;; J: j ;; HH: hh ;; XX: x ;; J <= N + RR := same_r(Nat.add(n, r), j, a) ;; HH + RR <= XX := same_l(Nat.add(hh, r), x, b)}}@)

def cold_low(+warm: Bool, +j: Nat, +n: Nat, +r: Nat, +z: M.No(warm), +sc: Same(Nat.add(n, r), j), +h: Either<&2, &2, M.Yes(warm), T.Le(j, 23n)>) -> T.Le(n, 23n):
  match h:
    case Inl{{+y}}:
      is_clash(T.Le(n, 23n), Equal.trans(Bool, False{{}}, warm, True{{}}, Equal.sym(Bool, warm, False{{}}, z), y))
    case Inr{{+y}}:
      @lin{{N <= 23 ;; N: n ;; RR: r ;; J: j ;; N + RR <= J := same_l(Nat.add(n, r), j, sc) ;; J <= 23 := y}}@

def due_seen(+v: Nat, +fire: Bool, +mi: Nat, +k: Nat, +s: Same(Nat.add(0n, v), 1n), +h: Dues(fire, v, mi, k)) -> Due(fire, mi, k):
  match h:
    case Inl{{+z}}:
      is_clash(Due(fire, mi, k), A.le_trans(1n, v, 0n, same_r(Nat.add(0n, v), 1n, s), z))
    case Inr{{z}}:
      z

def due_true(+fire: Bool, +mi: Nat, +k: Nat, +y: M.Yes(fire), +h: Due(fire, mi, k)) -> Due(True{{}}, mi, k):
  %y : Due(_, mi, k)
  h
''')
for x in 'ab':
    OP={'a':17,'b':3}[x]; FAR={'a':'Far_o','b':'Far_s'}[x]
    rest_={'a':'''  (+u, +h1) = h
  (+hb, +le) = h1
  %Equal.sym(Pos, b, P0{}, e) : Far_o(0n, _, lo)
  (0n, ((Unit{}, far_low(u, b, lo, e, hb)), {==}))''','b':'''  (+u, +h1) = h
  (+hb, +le) = h1
  %Equal.sym(Pos, b, P0{}, e) : Far_s(0n, _, lo)
  (0n, ((Unit{}, far_low_s(u, b, lo, e, hb)), {==}))'''}[x]
    xs=['x'] if x=='a' else ['x','yy']; x1s=['x1'] if x=='a' else ['x1','y1']
    XB=', '.join(f'+{v}: Nat' for v in xs+x1s); LX=', '.join(f'+l{v}: T.Le({v}, 1n+{w})' for v,w in zip(xs,x1s))
    fo_=lambda n_,v,w,h_: f"@lin{{R1 + {n_} <= X1 ;; R: far_off(q, kk) ;; R1: far_off(q1, k1) ;; X: {v} ;; X1: {w} ;; 1 + R1 <= R := le ;; X <= 1 + X1 := l{v} ;; R + {n_} <= X := {h_}}}@"
    if x=='a': cs=f"    case Inr{{+a}}:\n      Inr{{{fo_(10,'x','x1','a')}}}"
    else: cs=f"""    case Inr{{Inl{{+a}}}}:
      Inr{{Inl{{{fo_(15,'x','x1','a')}}}}}
    case Inr{{Inr{{Inl{{+a}}}}}}:
      Inr{{Inr{{Inl{{{fo_(15,'yy','y1','a')}}}}}}}
    case Inr{{Inr{{Inr{{(+a, +b)}}}}}}:
      Inr{{Inr{{Inr{{({fo_(5,'x','x1','a')}, {fo_(5,'yy','y1','b')})}}}}}}"""
    XA=', '.join(xs); X1A=', '.join(x1s); LA_=', '.join('l'+v for v in xs)
    ms=['m1'] if x=='a' else ['m2','m3']; MB=', '.join(f'+{v}: Nat' for v in ms); MA=', '.join(ms)
    KK=lambda k: f'Nat.add({k}, Nat.mul(3n, m1))' if x=='a' else f'Nat.add({k}, Nat.mul(2n, Nat.add(m2, m3)))'
    DU=lambda fire,k: ', '.join(f'+d{v[1]}: Due({fire}, {v}, {k})' for v in ms); DA_=', '.join('d'+v[1] for v in ms)
    zero=(f"""      match d1:
        case Inl{{+a}}:
          is_clash(SH, a)
        case Inr{{+a}}:
          (0n, (RE0, room_x_next(q, KK0, q1, KK0, XA, X1A, LE0, A.le_refl(KK0), LA, Inl{{@lin{{0 + 3*M1 <= 0 ;; M1: m1 ;; M1 <= 0 := a}}@}})))""" if x=='a' else
          f"""      match d2:
        case Inl{{+a}}:
          is_clash(SH, a)
        case Inr{{+a}}:
          match d3:
            case Inl{{+b}}:
              is_clash(SH, b)
            case Inr{{+b}}:
              (0n, (RE0, Inl{{@lin{{0 + 2*(M2 + M3) <= 0 ;; M2: m2 ;; M3: m3 ;; M2 <= 0 := a ;; M3 <= 0 := b}}@}}))""")
    if x=='a': zero=re.sub(r"room_x_next\(.*?, Inl\{(@lin.*?@)\}\)",r'Inl{\1}',zero)
    SH=lambda q1: f'Shut_{x}({MA}, {q1}, {X1A}, t1)'
    zero=zero.replace('SH',SH('q1')).replace('RE0',f"reach_{x}_next(t1, q, 0n, q1, 0n, @lin{{Q + 5*0 <= 1 + (Q1 + 5*0) ;; Q: q ;; Q1: q1 ;; Q <= 0 := z}}@, reach)")
    Q0='until(B.later(c))'; Q1='until(B.later(B.later(c)))'
    P(f'''
# ---- An outlet belt at the end of a tick ----

def far_rest_{x}(+tt: Nat, +b: Pos, +lo: U32, +e: {{b == P0{{}} : Pos}}, +h: {FAR}(tt, b, lo)) -> {FAR}(0n, b, lo):
{rest_}

# It had its visit, or it sleeps empty.
def still_{x}(+b: Pos, +n: Nat, +lo: U32, +tt: Nat, +q: Nat, +k: Nat, +d: Nat, +far: {FAR}(tt, b, lo), +sl: Slot(b, n, 0n, d), +reach: Reach_{x}(tt, d, q, k)) -> Sigma<&2, &2, Nat, +t1 => M.Both({FAR}(t1, b, lo), Reach_{x}(t1, 1n, q, k))>:
  match sl:
    case Inl{{(+a, +s)}}:
      match reach:
        case Inl{{z}}:
          (tt, (far, Inl{{z}}))
        case Inr{{+z}}:
          (tt, (far, Inr{{@lin{{TT + 1 <= {OP} + R ;; TT: tt ;; D: d ;; R: far_off(q, k) ;; TT + D <= {OP} + R := z ;; 1 <= 0 + D := same_r(Nat.add(0n, d), 1n, s)}}@}}))
    case Inr{{(+a, (+e, +s))}}:
      (0n, (far_rest_{x}(tt, b, lo, e, far), Inl{{{{==}}}}))

def reach_{x}_next(+t1: Nat, +q: Nat, +k: Nat, +q1: Nat, +k1: Nat, +le: T.Le(far_off(q, k), 1n+far_off(q1, k1)), +h: Reach_{x}(t1, 1n, q, k)) -> Reach_{x}(t1, 0n, q1, k1):
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+a}}:
      Inr{{@lin{{TT + 0 <= {OP} + R1 ;; TT: t1 ;; R: far_off(q, k) ;; R1: far_off(q1, k1) ;; R <= 1 + R1 := le ;; TT + 1 <= {OP} + R := a}}@}}

def room_{x}_next(+q: Nat, +kk: Nat, +q1: Nat, +k1: Nat, {XB}, +le: T.Le(1n+far_off(q1, k1), far_off(q, kk)), +lk: T.Le(k1, kk), {LX}, +h: Room_{x}(q, kk, {XA})) -> Room_{x}(q1, k1, {X1A}):
  match h:
    case Inl{{+a}}:
      Inl{{A.le_trans(k1, kk, 0n, lk, a)}}
{cs}

# For the next tick, with q1 ticks to go: so many ticks may pass in vain then.
def Shut_{x}({MB}, +q1: Nat, {', '.join(f'+{v}: Nat' for v in x1s)}, +t1: Nat) -> Data:
  Sigma<&2, &2, Nat, +k1 => M.Both(Reach_{x}(t1, 0n, q1, k1), Room_{x}(q1, {KK('k1')}, {X1A}))>

# A tick with a push in vain is one of the ticks that may.
def spent_{x}(k: Nat, {MB}, +q: Nat, +q1: Nat, {XB}, +t1: Nat, +z: T.Le(q, 0n), +y: Same(q1, 4n), {LX}, +reach: Reach_{x}(t1, 1n, q, k), +room: Room_{x}(q, {KK('k')}, {XA}), {DU('True{}','k')}) -> {SH('q1')}:
  match k:
    case 1n+(+k):
      (k, (reach_{x}_next(t1, q, 1n+k, q1, k, @lin{{Q + 5*(1 + KK) <= 1 + (Q1 + 5*KK) ;; Q: q ;; Q1: q1 ;; KK: k ;; Q <= 0 := z ;; 4 <= Q1 := same_r(q1, 4n, y)}}@, reach),
        room_{x}_next(q, {KK('1n+k')}, q1, {KK('k')}, {XA}, {X1A}, @lin{{1 + (Q1 + 5*KK) <= Q + 5*(1 + KK) ;; Q: q ;; Q1: q1 ;; KK: {KK('k')} ;; Q1 <= 4 := same_l(q1, 4n, y)}}@, A.le_succ({KK('k')}), {LA_}, room)))
    case 0n:
{zero}

def wait_{x}(+k: Nat, {MB}, +q: Nat, +q1: Nat, {XB}, +t1: Nat, +h: Same(q, 1n+q1), {LX}, +reach: Reach_{x}(t1, 1n, q, k), +room: Room_{x}(q, {KK('k')}, {XA})) -> {SH('q1')}:
  (+e1, +e2) = h
  (k, (reach_{x}_next(t1, q, k, q1, k, @lin{{Q + 5*KK <= 1 + (Q1 + 5*KK) ;; Q: q ;; Q1: q1 ;; KK: k ;; Q <= 1 + Q1 := e1}}@, reach),
    room_{x}_next(q, {KK('k')}, q1, {KK('k')}, {XA}, {X1A}, @lin{{1 + (Q1 + 5*KK) <= Q + 5*KK ;; Q: q ;; Q1: q1 ;; KK: {KK('k')} ;; 1 + Q1 <= Q := e2}}@, A.le_refl({KK('k')}), {LA_}, room)))

def shut_{x}(+c: Nat, +b: Beat(c), +k: Nat, {MB}, {XB}, +t1: Nat, {LX}, +reach: Reach_{x}(t1, 1n, {Q0}, k), +room: Room_{x}({Q0}, {KK('k')}, {XA}), {DU('fires(c)','k')}) -> {SH(Q1)}:
  match b:
    case Inl{{(+y, (+h1, +h2))}}:
      spent_{x}(k, {MA}, {Q0}, {Q1}, {XA}, {X1A}, t1, h1, (h2, four_next(c, y)), {LA_}, reach, room, {', '.join(f'due_true(fires(c), {v}, k, y, d{v[1]})' for v in ms)})
    case Inr{{(+y, +h1)}}:
      wait_{x}(k, {MA}, {Q0}, {Q1}, {XA}, {X1A}, t1, h1, {LA_}, reach, room)
''')
P('''
def far_low_s(+u: Nat, +b: Pos, +lo: U32, +e: {b == P0{} : Pos}, +h: Belt_s(u, b, lo)) -> At_s(0n, lo):
  +h2 = {(%e : Belt_s(u, _, lo); h) : Belt_s(u, P0{}, lo)}
  M.snd(Unit, At_s(0n, lo), h2)
''')
# ---- the end of a tick
PT2={k:v for k,v in PT.items() if k not in('tk','q')}
RE=dict(ov0='Nat',wk='Nat',dm='Nat',ga='Nat',da='Nat',ba='Bool',oa='Nat',gb='Nat',db='Nat',bb='Bool',ob='Nat',v1='Nat',v2='Nat',clock='Nat',warm='Bool',fault='Bool')
SETB=', '.join(f'+{k}: {v}' for k,v in {**PT2,**RE}.items()); SETA=', '.join({**PT2,**RE})
PAx=', '.join({'tk':TK,'q':QN}.get(k,k) for k in PT)
CR=lambda g_,p,v,n,b,ow: f'T.Le(Nat.mul({g_}, 1n+{p}), Nat.mul(Nat.mul(80n, m), Nat.add(Nat.mul(1n+{p}, {v}), due_of({v}, {n}, {p}, {b}, {ow}))))'
DA='due_of(v1, ga, da, ba, oa)'; DB='due_of(v2, gb, db, bb, ob)'
FX=dict(hl=FACTS['hl'],tc=FACTS['tc'],ts=FACTS['ts'],fo='{fault == False{} : Bool}',cr1=CR('gc','da','v1','ga','ba','oa'),cr2=CR('gs','db','v2','gb','bb','ob'),ca=f'Calm(da, v1, {DA})',cb=f'Calm(db, v2, {DB})',
  hj1='T.Le(hc, Nat.add(Nat.mul(80n, jc), c0))',hj2='T.Le(hs, Nat.add(Nat.mul(80n, js), c0))',la='Ledger(m, ov0, Nat.add(l, dm), Nat.add(jc, h0), gc)',lb='Ledger(m, ov0, Nat.add(l, dm), Nat.add(js, h0), gs)',
  old='Owe(m, dm, c0, Nat.add(Nat.mul(80n, h0), Nat.add(2477n, ov0)))',oo='K.Over_ok(t, ov0)',tot='Total(wk, c0, h0, ov0)',cold='Either<&2, &2, M.Yes(warm), T.Le(jc, 23n)>')
FXB=', '.join(f'+{k}: {v}' for k,v in FX.items()); FXA=', '.join(FX)
cx=lambda s: sub(s,q=QN).replace(WM,'warm').replace(FI,'fires(clock)')
TKD=lambda r,a='p01, p02, p03': f'Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, wk, {a}, {r})'; PN='p1, p2, p3'
MT3=f'mt3(St{{{Z}, done, Nil{{}}, sold, lost}}, v1, v2, B.later(clock), fault)'
THR=lambda x: f'Through({PAx}, {x})'
OS=dict(o0=f'Same(Nat.add(0n, {V[0]}), 1n)',o1=f'Same(Nat.add(0n, {V[1]}), 1n)',o2=f'Same(Nat.add(0n, {V[2]}), 1n)',o3=f'Slot(b3, n3, 0n, {D3})',o4=f'Slot(b4, n4, 0n, {D4})',o8=f'Slot(b8, n8, 0n, {D8})',o9=f'Slot(b9, n9, 0n, {D9})')
def osb(ks): return ', '.join(f'+{k}: {OS[k]}' for k in ks)
ZB=f'{FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool'; ZA=f'{FA}, done, sold, lost'
ECB=lambda ks: ', '.join(f'+k_{c}: '+cx(C[c]) for c in ks); ECA=lambda ks: ', '.join('k_'+c for c in ks)
ODB=f'+od: Ord(0n, 0n, {OA}, done, Nil{{}})'
seen=lambda i: f'seen_most({V[i]}, o{i})'
up=lambda c,i: f"@lin{{C + V <= 1 + C ;; C: {c} ;; V: {V[i]} ;; V <= 1 := {seen(i)}}}@"
K1=['ov1','ov2','ov3','lc','ls','lk','kp','oo','gl','nl']
P(f'''
def settled({SETB}, {ZB}, {FXB}, {GB}, {ECB(CN)}, {ODB}, {osb(OS)}) -> {TKD(MT3)}:
  ended({SETA}, {ZA}, {FXA}, {GA}, {ECA([c for c in CN if c not in('fa','ra','fb','rb')])}, od, {', '.join(OS)},
    still_a(b3, n3, lo3, ta, {QN}, ka, {D3}, k_fa, o3, k_ra), still_b(b4, n4, lo4, tb, {QN}, kb, {D4}, k_fb, o4, k_rb))
''')
CE=[c for c in CN if c not in('fa','ra','fb','rb')]
P(f'''
def ended({SETB}, {ZB}, {FXB}, {GB}, {ECB(CE)}, {ODB}, {osb(OS)},
  +sta: Sigma<&2, &2, Nat, +t_ => M.Both(Far_o(t_, b3, lo3), Reach_a(t_, 1n, {QN}, ka))>, +stb: Sigma<&2, &2, Nat, +t_ => M.Both(Far_s(t_, b4, lo4), Reach_b(t_, 1n, {QN}, kb))>) -> {TKD(MT3)}:
  (+tx, +y1) = sta
  (+fra, +rea) = y1
  (+ty, +y2) = stb
  (+frb, +reb) = y2
  ending({SETA}, {ZA}, {FXA}, {GA}, {ECA(K1)}, od, o0, o1, o2, o8, o9, tx, fra, ty, frb,
    shut_a(clock, beat(clock), ka, m1, Nat.add(c1, {V[0]}), c1, tx, {up('c1',0)}, rea, k_oa, due_seen({V[0]}, fires(clock), m1, ka, o0, k_d1)),
    shut_b(clock, beat(clock), kb, m2, m3, Nat.add(c2, {V[1]}), Nat.add(c3, {V[2]}), c2, c3, ty, {up('c2',1)}, {up('c3',2)}, reb, k_ob, due_seen({V[1]}, fires(clock), m2, kb, o1, k_d2), due_seen({V[2]}, fires(clock), m3, kb, o2, k_d3)))
''')
QN2='until(B.later(B.later(clock)))'
lnA=f"m, l, hc, jc, gc, {PL}, b8, lo8, ec, r, {D8}"; lnB=f"m, l, hs, js, gs, {PS}, b9, lo9, es, r, {D9}"
W6=f"@lin{{W1 + (W2 + W3) <= 6 ;; W1: w1 ;; W2: w2 ;; W3: w3 ;; V0: {V[0]} ;; V1: {V[1]} ;; V2: {V[2]} ;; W1 <= 2*V0 := oven_most(t, p01, p1, c1, w1, {V[0]}, k_ov1) ;; W2 <= 2*V1 := oven_most(t, p02, p2, c2, w2, {V[1]}, k_ov2) ;; W3 <= 2*V2 := oven_most(t, p03, p3, c3, w3, {V[2]}, k_ov3) ;; V0 <= 1 := {seen(0)} ;; V1 <= 1 := {seen(1)} ;; V2 <= 1 := {seen(2)}}}@"
ck=lambda i: f'oven_clk(t, p0{i}, p{i}, c{i}, w{i}, {V[i-1]}, k_ov{i})'
HE=f'Nat.add(Nat.add(sold, s0), {G0_})'
led=lambda N,j_,g_,s_,h_: f"ledger_on(m, ov0, Nat.add(ov, ov0), Nat.add(l, dm), Nat.add({j_}, h0), Nat.add({N}, {HE}), {g_}, same_r(Nat.add({N}, {HE}), Nat.add({j_}, h0), same_of({N}, r, {j_}, h0, {HE}, {s_}, k_gl)), kv, {h_})"
res=dict(ck1=ck(1),ck2=ck(2),ck3=ck(3),ca='ca',cb='cb',
 sc=f"store_ok(m, l, da, {DA}, v1, hc, jc, gc, {PL}, b8, n8, lo8, ec, r, {D8}, {CC}, {WW}, c0, ov, w6, cr1, tc, hj1, k_kp, o8, k_lc)",ss=f"store_ok(m, l, db, {DB}, v2, hs, js, gs, {PS}, b9, n9, lo9, es, r, {D9}, {CC}, {WW}, c0, ov, w6, cr2, ts, hj2, k_kp, o9, k_ls)",
 la=led(NC,'jc','gc','sa','la'),lb=led(NS,'js','gs','sb','lb'),cold='Inl{{==}}',fa='fra',ra='rx1',rma='rm1',fb='frb',rb='rx2',rmb='rm2',
 debt=f"debt_ok(warm, m, l, dm, {', '.join(V)}, {WW}, {NC}, {NS}, {HE}, {CC}, h0, c0, r, ov, ov0, jc, js, gc, gs, hl, c87, o0, o1, o2, k_kp, k_gl, old, cold, tc, ts, sa, sb, la2, lb2, k_lk)",oo='K.over_add(t, ov, ov0, k_oo, oo)',tot=f'total_on(wk, {WW}, {CC}, c0, h0, r, {HE}, ov0, ov, k_kp, k_gl, tot)',fo='or_no(fault, lost, fo, k_nl)',od=f'ord_over(0n, {OA}, done, od)')
P(f'''
def ending({SETB}, {ZB}, {FXB}, {GB}, {ECB(K1)}, {ODB}, {osb(['o0','o1','o2','o8','o9'])}, +tx: Nat, +fra: Far_o(tx, b3, lo3), +ty: Nat, +frb: Far_s(ty, b4, lo4), +sha: Shut_a(m1, {QN2}, c1, tx), +shb: Shut_b(m2, m3, {QN2}, c2, c3, ty)) -> {TKD(MT3)}:
  (+kx, +y1) = sha
  (+rx1, +rm1) = y1
  (+ky, +y2) = shb
  (+rx2, +rm2) = y2
  +w6 = {{{W6} : T.Le({WW}, 6n)}}
  +c87 = {{@lin{{X + (Y + YY) <= 237 ;; X: c1 ;; Y: c2 ;; YY: c3 ;; X <= 79 := K.clk_le(t, c1, p1, {ck(1)}) ;; Y <= 79 := K.clk_le(t, c2, p2, {ck(2)}) ;; YY <= 79 := K.clk_le(t, c3, p3, {ck(3)})}}@ : T.Le({CC}, 237n)}}
  +sa = {{line_same({lnA}, k_lc) : Same(Nat.add({NC}, r), jc)}}
  +sb = {{line_same({lnB}, k_ls) : Same(Nat.add({NS}, r), js)}}
  +kv = {{A.le_add_l(ov, ov0) : T.Le(ov0, Nat.add(ov, ov0))}}
  +la2 = {{ledger_on(m, ov0, Nat.add(ov, ov0), Nat.add(l, dm), Nat.add(jc, h0), Nat.add(jc, h0), gc, A.le_refl(Nat.add(jc, h0)), kv, la) : Ledger(m, Nat.add(ov, ov0), Nat.add(l, dm), Nat.add(jc, h0), gc)}}
  +lb2 = {{ledger_on(m, ov0, Nat.add(ov, ov0), Nat.add(l, dm), Nat.add(js, h0), Nat.add(js, h0), gs, A.le_refl(Nat.add(js, h0)), kv, lb) : Ledger(m, Nat.add(ov, ov0), Nat.add(l, dm), Nat.add(js, h0), gs)}}
  {tup(['c1','c2','c3','tx','kx','ty','ky','ec','es','gc','gs','Nat.add(ov, ov0)','w1','w2','w3','('+', '.join(f'oven_last(t, p0{i}, p{i}, c{i}, w{i}, {V[i-1]}, k_ov{i})' for i in (1,2))+f', oven_last(t, p03, p3, c3, w3, {V[2]}, k_ov3))']+[tup([res[k] for k in STATE])])}

def settle_ok(st: St, {SETB}, {FXB}, +hy: {THR('st')}) -> {TKD('mt3(st, v1, v2, B.later(clock), fault)')}:
  match st:
    case St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
{destr(ind='      ')}      (+o0, +r_1) = od
      (+o1, +r_2) = r_1
      (+o2, +r_3) = r_2
      (+o3, +r_4) = r_3
      (+o4, +r_5) = r_4
      (+o8, +r_6) = r_5
      (+o9, +r_7) = r_6
      settled({SETA}, {ZA}, {FXA}, {GA}, {ECA(CN)}, od, {', '.join(OS)})
    case St{{z, done, Con{{i, r}}, sold, lost}}:
      is_clash({TKD('mt3(St{z, done, Con{i, r}, sold, lost}, v1, v2, B.later(clock), fault)')}, hy)
''')
# ---- the start of a tick
HC_=f'held_k({NC}, {CC})'; HS_=f'held_k({NS}, {CC})'
OK=['ck1','ck2','ck3','cold','fa','ra','rma','fb','rb','rmb','debt','oo','tot','fo']
OTHD={**{k:STATE[k] for k in OK},'fic':f'Fits({PL})','fis':f'Fits({PS})'}
OTHB=', '.join(f'+{k}: {v}' for k,v in OTHD.items()); OTHA=', '.join(OTHD)
CLK='+clock: Nat, +warm: Bool, +fault: Bool'; HLB='+hl: T.Le(l, Nat.mul(3n, m)), +e: Gear, +hg: Geared(t, e)'
FD1=dict(ec='Nat',gc='Nat',cr1=CR('gc','da','v1','ga','ba','oa'),hbc='Belt_f(ec, b8, lo8)',tc=FACTS['tc'],kc_=f'K_k(m, l, {HC_}, gc, len_f(ec, b8), 0n, 0n)',la=f'Ledger(m, ov, Nat.add(l, dm), Nat.add({NC}, {H0}), gc)',ca=f'Calm(da, v1, {DA})')
FD1B=', '.join(f'+{k}: {v}' for k,v in FD1.items()); FD1A=', '.join(FD1)
GN='c1 c2 c3 ta ka tb kb ov'.split(); GNB=', '.join(f'+{k}: Nat' for k in GN); GNA=', '.join(GN)
rf=lambda s: f'(A.le_refl({s}), A.le_refl({s}))'
c0room=lambda c: f'A.le_add_r({c}, 0n)'
st0=dict(ov1='(ck1, ({==}, (Inr{{==}}, Inl{({==}, {==})})))',ov2='(ck2, ({==}, (Inr{{==}}, Inl{({==}, {==})})))',ov3='(ck3, ({==}, (Inr{{==}}, Inl{({==}, {==})})))',lk='Inl{{==}}',kp=f'(@lin{{(0 + C) + 0 <= 0 + C ;; C: {CC}}}@, @lin{{0 + C <= (0 + C) + 0 ;; C: {CC}}}@)',oo='K.over_none(t)',d1='Inl{{==}}',d2='Inl{{==}}',d3='Inl{{==}}',nl='{==}',fa='fa',ra='ra',fb='fb',rb='rb',
 lc=f"(fic, (hbc, (Inl{{{{==}}}}, (kc_, none_same({NC})))))",ls=f"(fis, (hbs, (Inl{{{{==}}}}, (ks_, none_same({NS})))))",
 gl=f'none_same({H0})',oa=f'room_a_to({QN}, {KA}, c1, {KA}, Nat.add(c1, 0n), A.le_refl({KA}), {c0room("c1")}, rma)',ob=f'room_b_to({QN}, {KB}, c2, c3, {KB}, Nat.add(c2, 0n), Nat.add(c3, 0n), A.le_refl({KB}), {c0room("c2")}, {c0room("c3")}, rmb)')
start=tup(['c1','c2','c3']+['0n']*4+['ta','ka','tb','kb','ec','es','0n']+[st0[c] for c in CN]+[f'ord_calm(56n, {OA}, Nil{{}}, todo, od)'])
sv=dict(jc=NC,js=NS,hc=HC_,hs=HS_,h0=H0,c0=CC,ov0='ov',p01='p1',p02='p2',p03='p3')
PAs=', '.join({**sv,'tk':TK,'q':QN}.get(k,k) for k in PT); SETAs=', '.join(sv.get(k,k) for k in {**PT2,**RE})
fxs=dict(cold=f'cold_start(warm, {AL}, size(b8), size_most(b8), cold)',hj1=f'A.le_refl({HC_})',hj2=f'A.le_refl({HS_})',old='debt'); FXAs=', '.join(fxs.get(k,k) for k in FX)
KS='Kl{m1, p1, t1}, Kl{m2, p2, t2}, Kl{m3, p3, t3}, Bl{b3, lo3, n3}, Bl{b4, lo4, n4}, n10, n11'
APS='a1, a2, a3, fl, s1, s2, s3, fs'
MT2A=lambda f2: f'mt2({f2}, lo9, v1, {APS}, Bl{{b8, lo8, n8}}, {KS}, e, {TK}, B.later(clock), fault)'
MT1A=lambda f1: f'mt1({f1}, lo8, {APS}, Bl{{b9, lo9, n9}}, {KS}, e, {TK}, rb_(bb), v2, B.later(clock), fault)'
FED=lambda a,lo,n0,g0,n,p,bit,ow,f_: f'Fed_k(m, l, 1n+{p}, {a}, {CC}, {lo}, stock_k(m, {n0}, {CC}, {g0}), scaled({n}, {p}, {bit}, {ow}, {f_}))'
F9='mfill(9n, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo)'; F8='mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order)'
if __name__=='__main__':
    P(f'''
# ---- The start of a tick ----

def cold_start(+warm: Bool, +a: Nat, +n: Nat, +n3: T.Le(n, 3n), +h: Either<&2, &2, M.Yes(warm), T.Le(a, 0n)>) -> Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a, n), 23n)>:
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+z}}:
      Inr{{@lin{{AA + N <= 23 ;; AA: a ;; N: n ;; AA <= 0 := z ;; N <= 3 := n3}}@}}

# One item or none in a tick.
def rb_(b: Bool) -> R.Rate:
  R.Rate{{M.ones(b), 0n}}

# ns0, gs0: items of the pyratite line and its credit before the feed.
def tick2_ok(f2: Fd, {EB}, {HLB}, {FBn('b9','n9')}, +v1: Nat, {CLK}, {GNB}, {OTHB}, {FD1B}, +ns0: Nat, +gs0: Nat, +lb0: Ledger(m, ov, dm, Nat.add(ns0, {H0}), gs0), +ok: T.Le(due_of(lev(f2), gb, db, bb, ob), db),
  +hs_: {FED(AS,'lo9','ns0','gs0','gb','db','bb','ob','f2')}, +os: Fedo9(b3, n3, b4, n4, b8, n8, f2)) -> {TKD(MT2A('f2'),PN)}:
  match f2:
    case Fd{{+v2, +q2, +b9, +n9, +todo}}:
      (+gs, +x1) = hs_
      (+es, +x2) = x1
      (+cr2, +x3) = x2
      (+hbs, +x4) = x3
      (+ts, +x5) = x4
      (+ks_, +kps) = x5
      +od = {{os : Ord(1n, 56n, {OA}, Nil{{}}, todo)}}
      +lb = {{ledger_fed(m, ov, l, dm, ns0, {NS}, {H0}, {CC}, gs0, gs, hl, lb0, debt, kps) : Ledger(m, ov, Nat.add(l, dm), Nat.add({NS}, {H0}), gs)}}
      +cb = {{calm_on(Nat.is_le(5n, v2), gb, db, bb, ob, v2, {{==}}, ok) : Calm(db, v2, {DB})}}
      settle_ok(mrun(56n, e, {TK}, St{{{Z}, Nil{{}}, todo, 0n, False{{}}}}), {SETAs}, {FXAs},
        run_ok(56n, {PAs}, hl, until_low(B.later(clock)), fires_zero(clock), tc, ts, A.le_add_r(Nat.mul(80n, {NC}), {CC}), A.le_add_r(Nat.mul(80n, {NS}), {CC}), e, hg, St{{{Z}, Nil{{}}, todo, 0n, False{{}}}}, {start}))

def tick1_ok(f1: Fd, {EB}, {HLB}, {FBn('b8','n8')}, +v2: Nat, {CLK}, {GNB}, {OTHB}, +nc0: Nat, +gc0: Nat, +la0: Ledger(m, ov, dm, Nat.add(nc0, {H0}), gc0), +ok1: T.Le(due_of(lev(f1), ga, da, ba, oa), da),
  +hc_: {FED(AL,'lo8','nc0','gc0','ga','da','ba','oa','f1')}, +oc: Fedo8(b3, n3, b4, n4, b9, n9, f1),
  +gs: Nat, +es: Nat, +cb0: {STATE['cb']}, +ss: {STATE['ss']}, +lb0: {STATE['lb']}, +hn: T.Le(gb, db), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)),
  +ok2: All2(f1, gb, db, bb, ob, v2, b9, lo9, n9)) -> {TKD(MT1A('f1'),PN)}:
  match f1:
    case Fd{{+v1, +q1, +b8, +n8, +todo}}:
      (+gc, +x1) = hc_
      (+ec, +x2) = x1
      (+cr1, +x3) = x2
      (+hbc, +x4) = x3
      (+tc, +x5) = x4
      (+kc_, +kpc) = x5
      (+sf, +y1) = ss
      (+cr, +y2) = y1
      (+top, +y3) = y2
      (+hbs, +y4) = y3
      (+he, +ks_) = y4
      +od = {{oc : Ord(1n, 56n, {OA}, Nil{{}}, todo)}}
      +la = {{ledger_fed(m, ov, l, dm, nc0, {NC}, {H0}, {CC}, gc0, gc, hl, la0, debt, kpc) : Ledger(m, ov, Nat.add(l, dm), Nat.add({NC}, {H0}), gc)}}
      +ca = {{calm_on(Nat.is_le(5n, v1), ga, da, ba, oa, v1, {{==}}, ok1) : Calm(da, v1, {DA})}}
      +ok3 = {{ok2 : T.Le(due_of(lev({F9}), gb, db, bb, ob), db)}}
      tick2_ok({F9}, {EA}, hl, e, hg, {FAn('b9','n9')}, v1, clock, warm, fault, {GNA}, {OTHA}, {FD1A}, {NS}, gs, lb0, ok3,
        feed_any(m, l, gb, db, bb, ob, v2, {AS}, {CC}, lo9, 9n, b9, n9, todo, gs, es, hn, cb0, hl, ok3, use2, cr, hbs, he, top, ks_, pick(bb, gb, db, ob, v2)),
        fedo9_ok(b3, n3, b4, n4, b8, n8, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo, od))

# What the pyratite inlet owes after its feed, less than an item. The feed comes after the spore pods'.
def All2(f1: Fd, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v2: Nat, +b9: Pos, +lo9: U32, +n9: Nat) -> Data:
  match f1:
    case Fd{{v1, q1, b8, n8, +todo}}:
      T.Le(due_of(lev({F9}), gb, db, bb, ob), db)
''')
    TB=f"""{EB}, {HLB}, +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(80n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(80n, m), gb)), {FB}, +order: +List<Nat>, +v1: Nat, +v2: Nat, {CLK}, {GHB},
  +ok1: T.Le(due_of(lev({F8}), ga, da, ba, oa), da), +ok2: All2({F8}, gb, db, bb, ob, v2, b9, lo9, n9)"""
    RT=TKD(f'mtick(e, rb_(ba), rb_(bb), {UX})',PN)
    d='';cur='hy';ks=list(STATE)
    for i,kk in enumerate(ks[:-1]):
        nxt=ks[-1] if i==len(ks)-2 else f'i{i}'; d+=f'  (+{kk}, +{nxt}) = {cur}\n'; cur=nxt
    P(f'''
# A tick keeps the state, whatever comes, in any order of the mixers' neighbours and both timings.
def tick_ok({TB},
  +hy: State({SA}, {GHA}, {UX})) -> {RT}:
{d}  tick0_ok({EA}, hl, e, hg, hn1, hn2, use1, use2, {FA}, order, v1, v2, clock, warm, fault, {GHA}, ok1, ok2, {', '.join(ks)})

def tick0_ok({TB},
  {', '.join(f'+{k}: {v}' for k,v in STATE.items())}) -> {RT}:
  (+fic, +y1) = sc
  (+cr, +y2) = y1
  (+top, +y3) = y2
  (+hbc, +y4) = y3
  (+he, +kc_) = y4
  tick1_ok({F8}, {EA}, hl, e, hg, {FAn('b8','n8')}, v2, clock, warm, fault, {GNA}, {OTHA.replace('fis',f'store_fits(m, l, db, ob, v2, gs, {PS}, b9, lo9, es, {CC}, ss)')}, {NC}, gc, la, ok1,
    feed_any(m, l, ga, da, ba, oa, v1, {AL}, {CC}, lo8, 8n, b8, n8, order, gc, ec, hn1, ca, hl, ok1, use1, cr, hbc, he, top, kc_, pick(ba, ga, da, oa, v1)),
    fedo8_ok(b3, n3, b4, n4, b9, n9, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order, od), gs, es, cb, ss, lb, hn2, use2, ok2)

def store_fits(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +c: Nat, +h: Store(m, l, p, o, v, g, k, b, lo, e, c)) -> Fits(k):
  (+a, +b1) = h
  a
''')
    write('BlastTrioTick','''# From tick to tick in the 6x3 with three mixers, for any arrivals of spore pods and pyratite that keep
# the guarantee: tick_ok. What the mixers owe is made, or held as items, but for a constant.
# Written by explore/blast/three/tick3.py.''',[('Lp','BlastTrioLoop'),('Kn','BlastTrioOven'),('Ln','BlastTrioLine'),('Od','BlastTrioOrder'),('Bt','BlastTrioBelt'),('Fe','BlastPairFeed'),('Ov1','BlastPairOven'),('Tk1','BlastPairTick'),('Tr','BlastTrio'),('Two','TwoRuns')],'\n\n'.join(o),[('K','BlastClock'),('S','AnySupply')])
