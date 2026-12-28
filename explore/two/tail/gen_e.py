import os
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'gen_y.py')).read().split("P('''\ndef slot_low")[0])
o=[]
def P(s): o.append(s)
UP=f'U{{{ZP}, +order, +v1, +v2, +clock, +warm, +fault}}'; UX=f'U{{{Z}, order, v1, v2, clock, warm, fault}}'
GH=dict(c1='Nat',c2='Nat',tt='Nat',ec='Nat',es='Nat',gc='Nat',gs='Nat'); GHN=list(GH)
STATE=['Clock(t, c1, p1)','Clock(t, c2, p2)',f'Store_c(m, l, r1, v1, gc, Sk{{a1, a2, f}}, bc, lc, ec, {CC if False else "Nat.add(c1, c2)"})','Store_s(m, l, r2, v2, gs, Sk{s1, s2, h}, bs, ls, es, Nat.add(c1, c2))',
 'Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>','Outlet0(B.rem5(clock), m1, m2, bo, lo, tt, c1, c2)','{fault == False{} : Bool}','Ord(44n, bo, no, bc, nc, bs, ns, Nil{}, order)']
import re
_d=destr
destr=lambda **k: re.sub(r'\bq(\d+)\b',r'qq\1',_d(**k))
CC='Nat.add(c1, c2)'; WW='Nat.add(w1, w2)'
HC=f'held_c({NC}, {CC})'; HS=f'held_s({NS}, {CC})'
QB='+t: M.Timing, +m: Nat, +l: Nat, +r1: R.Rate, +r2: R.Rate'; QA='t, m, l, r1, r2'
GHB=', '.join(f'+{k}: {v}' for k,v in GH.items()); GHA=', '.join(GHN)
P(f'''
# ---- A whole tick ----

# The state between two ticks. ec, es, tt: how far the last items are; gc, gs: the feeds' credit.
def State({QB}, {GHB}, u: U) -> Data:
  match u:
    case {UP}:
      {nest(STATE)}

# A tick's result k. p10 to c0: see Loop.
def Ticked({QB}, +p10: U32, +p20: U32, +zc: Nat, +zs: Nat, +hh: Nat, +c0: Nat, k: Tk) -> Data:
  match k:
    case Tk{{{UP}, +sold, coal, sand}}:
      {''.join(f'Sigma<&2, &2, Nat, +{g} => ' for g in GHN+['w1','w2'])}{nest([f'State({QA}, {GHA}, {UX})','Did(t, p10, p1, w1)','Did(t, p20, p2, w2)',f'Kept_c(m, l, zc, {HC}, gc, {WW})',f'Kept_s(m, l, zs, {HS}, gs, {WW})',
        f'Either<&2, &2, T.Le(2n, {WW}), Either<&2, &2, T.Le({HC}, 598n), T.Le({HS}, 358n)>>',f'Keep(t, hh, c0, {WW}, {CC}, Nat.add(m1, m2), size(bo), sold)'])}{'>'*9}

def did_most(+t: M.Timing, +p: U32, +q: U32, +w: Nat, h: Did(t, p, q, w)) -> T.Le(w, 1n):
  match h:
    case Inl{{(a, +e)}}:
      A.le_of_eq(w, 1n, e)
    case Inr{{(a, +e)}}:
      A.le_trans(w, 0n, 1n, A.le_of_eq(w, 0n, e), {{==}})

def or_no(a: Bool, b: Bool, +x: {{a == False{{}} : Bool}}, +y: {{b == False{{}} : Bool}}) -> {{(a || b) == False{{}} : Bool}}:
  match a b:
    case False{{}} False{{}}:
      {{==}}
    case True{{}} b:
      is_clash({{(True{{}} || b) == False{{}} : Bool}}, Equal.sym(Bool, True{{}}, False{{}}, x))
    case False{{}} True{{}}:
      is_clash({{(False{{}} || True{{}}) == False{{}} : Bool}}, Equal.sym(Bool, True{{}}, False{{}}, y))

def why_left(+v1: Nat, +v2: Nat, +w: Nat, +hc: Nat, +hs: Nat, +o1: Same(Nat.add(0n, v1), 1n), +o2: Same(Nat.add(0n, v2), 1n), h: Either<&2, &2, T.Le(Nat.add(v1, v2), w), Either<&2, &2, T.Le(hc, 598n), T.Le(hs, 358n)>>) ->
    Either<&2, &2, T.Le(2n, w), Either<&2, &2, T.Le(hc, 598n), T.Le(hs, 358n)>>:
  match h:
    case Inl{{+a}}:
      Inl{{@lin{{2 <= W ;; V1: v1 ;; V2: v2 ;; W: w ;; V1 + V2 <= W := a ;; 1 <= 0 + V1 := same_r(Nat.add(0n, v1), 1n, o1) ;; 1 <= 0 + V2 := same_r(Nat.add(0n, v2), 1n, o2)}}@}}
    case Inr{{a}}:
      Inr{{a}}
''')
# settle
TK='B.tick_of(B.later(clock), warm)'
PAx=PA.replace('tk',TK,1).replace(' ps,',' B.rem5(clock),')
PB2=', '.join(f'+{k}: {v}' for k,v in PT.items() if k not in('tk','ps'))
THR=lambda x: f'Through({PAx}, {x})'
CRED='+cr1: T.Le(Nat.mul(gc, R.den(r1)), Nat.mul(Nat.mul(40n, m), v1)), +cr2: T.Le(Nat.mul(gs, R.den(r2)), Nat.mul(Nat.mul(20n, m), v2)), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m))'
CREDA='cr1, cr2, tc, ts'
ENVB='+r1: R.Rate, +r2: R.Rate, +v1: Nat, +v2: Nat, +q1: Nat, +q2: Nat, +clock: Nat, +warm: Bool, +fault: Bool'
ENVA='r1, r2, v1, v2, q1, q2, clock, warm, fault'
PA2=', '.join(k for k in PT if k not in('tk','ps'))
od='''      (+h0, +r_1) = od
      (+h1, +r_2) = r_1
      (+h3, +r_3) = r_2
      (+h6, +r_4) = r_3
      (+h7, r_5) = r_4
'''
nx=f"outlet_next(clock, m1, m2, bo, no, lo, tt, c1, c2, {V0}, {V1}, {D3}, h0, h1, h3, k_ot)"
P(f'''
def settled({PB2}, {ENVB}, {FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool, +fo: {{fault == False{{}} : Bool}}, {CRED}, {GB}, {comps_('') if False else ', '.join(f'+k_{c}: '+C[c].replace(WM,'warm').replace(FI,'Nat.is_eq(B.rem5(B.later(clock)), 0n)').replace(' ps,',' B.rem5(clock),') for c in CN)}, +od: Ord(0n, bo, no, bc, nc, bs, ns, done, Nil{{}}),
  +nx: Sigma<&2, &2, Nat, +u => Outlet0(B.rem5(B.later(clock)), m1, m2, bo, lo, u, c1, c2)>, +h0: Same(Nat.add(0n, {V0}), 1n), +h1: Same(Nat.add(0n, {V1}), 1n), +h6: Slot(bc, nc, 0n, {D6}), +h7: Slot(bs, ns, 0n, {D7})) ->
    Ticked({QA}, p10, p20, zc, zs, hh, c0, mt3(St{{{Z}, done, Nil{{}}, sold, lost}}, v1, v2, q1, q2, B.later(clock), fault)):
  (+cl1, +oa) = k_ov1
  (+di1, ob) = oa
  (+cl2, +oc) = k_ov2
  (+di2, oe) = oc
  (+la, lb) = k_lk
  (+un, +ot) = nx
  +w2 = {{@lin{{X + Y <= 2 ;; X: w1 ;; Y: w2 ;; X <= 1 := did_most(t, p10, p1, w1, di1) ;; Y <= 1 := did_most(t, p20, p2, w2, di2)}}@ : T.Le({WW}, 2n)}}
  XX
'''.replace('+w2 = {{','+ww = {{').replace('+w2 = {','+ww = {').replace('XX',tup(['c1','c2','un','ec','es','gc','gs','w1','w2',
   tup(['cl1','cl2',f'store_c(m, l, zc, r1, v1, gc, Sk{{a1, a2, f}}, bc, nc, lc, ec, {CC}, {WW}, {D6}, ww, cr1, tc, h6, k_lc)',f'store_s(m, l, zs, r2, v2, gs, Sk{{s1, s2, h}}, bs, ns, ls, es, {CC}, {WW}, {D7}, ww, cr2, ts, h7, k_ls)',
    'Inl{{==}}','ot','or_no(fault, lost, fo, k_nl)','ord_over(bo, no, bc, nc, bs, ns, done, od)']),'di1','di2',
   f'line_kept_c(m, l, zc, gc, Sk{{a1, a2, f}}, bc, lc, ec, {CC}, {WW}, {D6}, k_lc)',f'line_kept_s(m, l, zs, gs, Sk{{s1, s2, h}}, bs, ls, es, {CC}, {WW}, {D7}, k_ls)',
   f'why_left({V0}, {V1}, {WW}, {HC}, {HS}, h0, h1, la)','k_kp'])))
for x in 'cs':
    P(f'''
def line_kept_{x}(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_{x}(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Kept_{x}(m, l, zz, held_{x}(Nat.add(stock(k), size(b)), cc), g, w):
  (a, +h1) = h
  (b1, +h2) = h1
  (c, +h3) = h2
  (d1, +kp) = h3
  kp
''')
P(f'''
def settle_ok(st: St, {PB2}, {ENVB}, +fo: {{fault == False{{}} : Bool}}, {CRED}, +hy: {THR('st')}) -> Ticked({QA}, p10, p20, zc, zs, hh, c0, mt3(st, v1, v2, q1, q2, B.later(clock), fault)):
  match st:
    case St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
{destr(ind='      ')}{od}      settled({PA2}, {ENVA}, {FA}, done, sold, lost, fo, {CREDA}, {GA}, {', '.join('k_'+c for c in CN)}, od, {nx}, h0, h1, h6, h7)
    case St{{z, done, Con{{i, r}}, sold, lost}}:
      is_clash(Ticked({QA}, p10, p20, zc, zs, hh, c0, mt3(St{{z, done, Con{{i, r}}, sold, lost}}, v1, v2, q1, q2, B.later(clock), fault)), hy)
''')
# start of the loop
P(f'''
def cold_ok(+warm: Bool, +a: Nat, +n: Nat, +cc: Nat, +hn: T.Le(n, 3n), +hc: T.Le(cc, 78n), h: Either<&2, &2, M.Yes(warm), T.Le(a, 0n)>) -> Either<&2, &2, M.Yes(warm), T.Le(held_c(Nat.add(a, n), cc), 598n)>:
  match h:
    case Inl{{a}}:
      Inl{{a}}
    case Inr{{+z}}:
      Inr{{@lin{{40*(AA + N) + C <= 598 ;; AA: a ;; N: n ;; C: cc ;; AA <= 0 := z ;; N <= 3 := hn ;; C <= 78 := hc}}@}}

def keep_start(t: M.Timing, +q: Nat, +n: Nat, +cc: Nat) -> Keep(t, Nat.mul(40n, Nat.add(q, n)), cc, 0n, cc, q, n, 0n):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      A.le_refl(Nat.add(Nat.mul(40n, Nat.add(q, n)), cc))
''')
RB=f'{QB}, +e1: Bool, +e2: Bool, +hl: T.Le(l, Nat.mul(2n, m))'
RA=f'{QA}, e1, e2, hl'
HH='Nat.mul(40n, Nat.add(Nat.add(m1, m2), size(bo)))'
KP=lambda x,z_,k_,b,e,g,w,d,n: f'Kept_{x}(m, l, {z_}, held_{x}({n}, {CC}), {g}, {w})'
ck1='Clock(t, c1, p1)'; ck2='Clock(t, c2, p2)'
FedC=f'Fed_c(m, l, R.den(r1), Nat.add(a1, a2), {CC}, lc, zc, F1)'; FedS=f'Fed_s(m, l, R.den(r2), Nat.add(s1, s2), {CC}, ls, zs, F2)'
FBn=lambda *sk: ', '.join(f'+{k}: {v}' for k,v in FT.items() if k not in sk); FAn=lambda *sk: ', '.join(k for k in FN if k not in sk)
MT2A=lambda f2: f'mt2({f2}, v1, q1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, gain_of(t), full_of(t), e1, e2, {TK}, B.later(clock), fault)'
TICKED=lambda k: f'Ticked({QA}, p1, p2, zc, zs, {HH}, {CC}, {k})'
CDEF=f'+cr1: T.Le(Nat.mul(gc, R.den(r1)), Nat.mul(Nat.mul(40n, m), v1)), +hbc: Belt_f(ec, bc, lc), +tc: T.Le(gc, Nat.mul(200n, m)), +kc_: K_c(m, l, held_c({NC}, {CC}), gc, len_f(ec, bc), 0n, 0n), +kpc: Kept_c(m, l, zc, held_c({NC}, {CC}), gc, 0n)'
CLK='+clock: Nat, +warm: Bool, +fault: Bool, +fo: {fault == False{} : Bool}'
OTH=f'+c1: Nat, +c2: Nat, +tt: Nat, +ck1: {ck1}, +ck2: {ck2}, +fic: Fits(Sk{{a1, a2, f}}), +fis: Fits(Sk{{s1, s2, h}}), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a1, a2), 0n)>, +ot: Outlet0(B.rem5(clock), m1, m2, bo, lo, tt, c1, c2)'
OTHA='c1, c2, tt, ck1, ck2, fic, fis, cold, ot'
start=tup(['c1','c2','0n','0n','tt','ec','es','(ck1, (Inr{({==}, {==})}, Inr{({==}, {==})}))','(ck2, (Inr{({==}, {==})}, Inr{({==}, {==})}))',
  '(fic, (hbc, (Inl{{==}}, (kc_, kpc))))','(fis, (hbs, (Inl{{==}}, (ks_, kps))))',
  f'(Inl{{{{==}}}}, cold_ok(warm, Nat.add(a1, a2), size(bc), {CC}, size_most(bc), @lin{{X + Y <= 78 ;; X: c1 ;; Y: c2 ;; X <= 39 := clock_top(t, c1, p1, ck1) ;; Y <= 39 := clock_top(t, c2, p2, ck2)}}@, cold))',
  'ot',f'keep_start(t, Nat.add(m1, m2), size(bo), {CC})','{==}','od'])
PAs=f'{TK}, t, m, l, B.rem5(clock), p1, p2, zc, zs, gc, gs, {HH}, {CC}'
PAs2=f't, m, l, p1, p2, zc, zs, gc, gs, {HH}, {CC}'
P(f'''
def tick2_ok(f2: Fd, {RB}, {FBn('bs','ns')}, +zc: Nat, +zs: Nat, +v1: Nat, +q1: Nat, {CLK}, {OTH}, +gc: Nat, +ec: Nat, {CDEF}, +hs: {FedS.replace('F2','f2')}, +os: Fedo7(bo, no, bc, nc, f2)) -> {TICKED(MT2A('f2'))}:
  match f2:
    case Fd{{+v2, +q2, +bs, +ns, +todo}}:
      (+gs, +x1) = hs
      (+es, +x2) = x1
      (+cr2, +x3) = x2
      (+hbs, +x4) = x3
      (+ts, +x5) = x4
      (+ks_, +kps) = x5
      +od = {{os : Ord(44n, bo, no, bc, nc, bs, ns, Nil{{}}, todo)}}
      settle_ok(mrun(44n, gain_of(t), full_of(t), e1, e2, {TK}, St{{{Z}, Nil{{}}, todo, 0n, False{{}}}}), {PAs2}, r1, r2, v1, v2, q1, q2, clock, warm, fault, fo, cr1, cr2, tc, ts,
        run_ok(44n, {PAs}, hl, rem5_low(clock), tc, ts, e1, e2, St{{{Z}, Nil{{}}, todo, 0n, False{{}}}}, {start}))
''')
SDEF=f'+hs: Store_s(m, l, r2, v2, gs, Sk{{s1, s2, h}}, bs, ls, es, {CC})'
MT1A=lambda f1: f'mt1({f1}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, gain_of(t), full_of(t), e1, e2, r2, v2, {TK}, B.later(clock), fault)'
ZS=f'stock_s(m, {NS}, {CC}, gs)'; ZC=f'stock_c(m, {NC}, {CC}, gc)'
def T1(s): return s.replace('zs',ZS) if False else s
import re
tz=lambda s,**k: re.sub(r'(?<!\w)(zc|zs)(?!\w)',lambda m_: k.get(m_.group(1),m_.group(1)),s)
P(f'''
def tick1_ok(f1: Fd, {RB}, {FBn('bc','nc')}, +zc: Nat, +v2: Nat, {CLK}, {OTH}, +gs: Nat, +es: Nat, +use: T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))), +hc: {FedC.replace('F1','f1')}, {SDEF}, +oc: Fedo6(bo, no, bs, ns, f1)) -> {tz(TICKED(MT1A('f1')),zs=ZS)}:
  match f1:
    case Fd{{+v1, +q1, +bc, +nc, +todo}}:
      (+gc, +x1) = hc
      (+ec, +x2) = x1
      (+cr1, +x3) = x2
      (+hbc, +x4) = x3
      (+tc, +x5) = x4
      (+kc_, +kpc) = x5
      (sf, +y1) = hs
      (+cr, +y2) = y1
      (+top, +y3) = y2
      (+hbs, +y4) = y3
      (+he, +ks_) = y4
      +od = {{oc : Ord(44n, bo, no, bc, nc, bs, ns, Nil{{}}, todo)}}
      tick2_ok(mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), {RA}, {FAn('bs','ns')}, zc, {ZS}, v1, q1, clock, warm, fault, fo, {OTHA}, gc, ec, cr1, hbc, tc, kc_, kpc,
        feed_s(m, l, R.num(r2), R.den(r2), Nat.add(s1, s2), {CC}, ls, 7n, v2, bs, ns, todo, gs, es, 2n, {{==}}, hl, use, cr, hbs, he, top, ks_),
        fedo7_ok(bo, no, bc, nc, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo, od))
''')
MT=f'mtick(gain_of(t), full_of(t), e1, e2, r1, r2, {UX})'
P(f'''
# A tick keeps the state, and says how much was worked, held and sold.
def tick_ok({RB}, +use1: T.Le(Nat.mul(l, R.den(r1)), Nat.mul(Nat.mul(40n, m), R.num(r1))), +use2: T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))), {FB}, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, {GHB},
  +hy: State({QA}, {GHA}, {UX})) -> {tz(TICKED(MT),zc=ZC,zs=ZS)}:
  (+ck1, +i1) = hy
  (+ck2, +i2) = i1
  (+sc, +i3) = i2
  (+ss, +i4) = i3
  (+cold, +i5) = i4
  (+ot, +i6) = i5
  (+fo, +od) = i6
  tick1_of({RA}, use1, use2, {FA}, order, v1, v2, clock, warm, fault, {GHA}, ck1, ck2, cold, ot, fo, od, sc, ss)

def tick1_of({RB}, +use1: T.Le(Nat.mul(l, R.den(r1)), Nat.mul(Nat.mul(40n, m), R.num(r1))), +use2: T.Le(Nat.mul(l, R.den(r2)), Nat.mul(Nat.mul(20n, m), R.num(r2))), {FB}, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, {GHB},
  +ck1: {ck1}, +ck2: {ck2}, +cold: {STATE[4]}, +ot: {STATE[5]}, +fo: {STATE[6]}, +od: {STATE[7]}, +sc: {STATE[2]}, +ss: {STATE[3]}) -> {tz(TICKED(MT),zc=ZC,zs=ZS)}:
  (+fic, +y1) = sc
  (+cr, +y2) = y1
  (+top, +y3) = y2
  (+hbc, +y4) = y3
  (+he, +kc_) = y4
  (+fis, sz) = ss
  tick1_ok(mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), {RA}, {FAn('bc','nc')}, {ZC}, v2, clock, warm, fault, fo, {OTHA}, gs, es, use2,
    feed_c(m, l, R.num(r1), R.den(r1), Nat.add(a1, a2), {CC}, lc, 6n, v1, bc, nc, order, gc, ec, 2n, {{==}}, hl, use1, cr, hbc, he, top, kc_),
    ss, fedo6_ok(bo, no, bs, ns, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order, od))
''')
open('e.b','w').write('\n'.join(o))
