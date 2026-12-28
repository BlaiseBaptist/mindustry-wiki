def tot(k,x): return f'total({k}n, {x})'
Z='Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}'
ZP='Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}'
def z(**kw):
    import re
    r=Z
    for k,v in kw.items(): r=re.sub(r'(?<![\w])%s(?![\w])'%k, v.replace('\\','\\\\'), r)
    return r
FT=dict(a1='Nat',a2='Nat',f='Bool',s1='Nat',s2='Nat',h='Bool',m1='Nat',p1='U32',t1='Nat',m2='Nat',p2='U32',t2='Nat',bo='Pos',lo='U32',no='Nat',bc='Pos',lc='U32',nc='Nat',bs='Pos',ls='U32',ns='Nat',n8='Nat',n9='Nat')
FN=list(FT); FB=', '.join(f'+{k}: {v}' for k,v in FT.items()); FA=', '.join(FN)
PT=dict(tk='B.Tick',t='M.Timing',m='Nat',l='Nat',ps='Nat',p10='U32',p20='U32',zc='Nat',zs='Nat',gc='Nat',gs='Nat',hh='Nat',c0='Nat')
PB=', '.join(f'+{k}: {v}' for k,v in PT.items()); PA=', '.join(PT)
FACT='+hl: T.Le(l, Nat.mul(2n, m)), +hz: T.Le(ps, 4n), +tc: T.Le(gc, Nat.mul(200n, m)), +ts: T.Le(gs, Nat.mul(100n, m))'; FACTA='hl, hz, tc, ts'
GT=dict(c1='Nat',c2='Nat',w1='Nat',w2='Nat',tt='Nat',ec='Nat',es='Nat'); GB=', '.join(f'+{k}: {v}' for k,v in GT.items()); GA=', '.join(GT)
V0,V1,D3,D6,D7=[tot(k,'done') for k in (0,1,3,6,7)]
NC='Nat.add(Nat.add(a1, a2), size(bc))'; NS='Nat.add(Nat.add(s1, s2), size(bs))'
WM='B.warm_of(tk)'; FI='B.fire_of(tk)'
C={ 'ov1':f'Oven(t, p10, p1, c1, w1, {V0})','ov2':f'Oven(t, p20, p2, c2, w2, {V1})',
 'lc':f'Line_c(m, l, zc, gc, Sk{{a1, a2, f}}, bc, lc, ec, Nat.add(c1, c2), Nat.add(w1, w2), {D6})',
 'ls':f'Line_s(m, l, zs, gs, Sk{{s1, s2, h}}, bs, ls, es, Nat.add(c1, c2), Nat.add(w1, w2), {D7})',
 'lk':f'Lack({WM}, Nat.add({V0}, {V1}), Nat.add(w1, w2), {NC}, {NS}, Nat.add(c1, c2))',
 'ot':f'Outlet({FI}, ps, m1, m2, bo, lo, tt, c1, c2, {V0}, {V1}, {D3})',
 'kp':'Keep(t, hh, c0, Nat.add(w1, w2), Nat.add(c1, c2), Nat.add(m1, m2), size(bo), sold)',
 'nl':'{lost == False{} : Bool}'}
CN=list(C); ORD='Ord(U_, bo, no, bc, nc, bs, ns, done, TODO_)'
def nest(xs): return xs[0] if len(xs)==1 else f'M.Both({xs[0]}, {nest(xs[1:])})'
def tup(xs): return xs[0] if len(xs)==1 else f'({xs[0]}, {tup(xs[1:])})'
body=nest(list(C.values())+[ORD.replace('U_','u').replace('TODO_','todo')])
sig=body
for g in reversed(list(GT)): sig=f'Sigma<&2, &2, Nat, +{g} => {sig}>'
o=[]
def P(s): o.append(s)
P(f'''
# ---- The whole print ----
#
# tk: the tick. m, l: the smelters owe l / m of a tick each tick. ps: ticks since the buffers were unloaded.
# p10, p20: the smelters' progress when the tick began. zc, zs: what was held as coal and as sand then.
# gc, gs: the feeds' credit. hh, c0: silicon held and ticks to go then. u: visits that the loop has left.
# Of the state after some updates it holds that there are c1, c2, ... with:
def Loop({PB}, +u: Nat, x: St) -> Data:
  match x:
    case St{{{ZP}, +done, +todo, +sold, +lost}}:
      {sig}
''')
# destructuring
def destr(name='hy', ind='  '):
    r='';cur=name;i=0
    for g in GT:
        i+=1; r+=f'{ind}(+{g}, +q{i}) = {cur}\n'; cur=f'q{i}'
    for c in CN:
        i+=1; nxt='od' if c==CN[-1] else f'q{i}'
        r+=f'{ind}(+k_{c}, +{nxt}) = {cur}\n'; cur=nxt
    return r
LOOP=lambda u,st: f'Loop({PA}, {u}, {st})'
def result(**kw):  # new tuple
    g=[kw.get(x,x) for x in GT]; c=[kw.get('k_'+x,'k_'+x) for x in CN]
    return tup(g+c+[kw['od']])
OA='u, bo, no, bc, nc, bs, ns, done, rs'
COMMON=f'{PB}, {FACT}, +u: Nat, {FB}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
COMMONA=f'{PA}, {FACTA}, u, {FA}, done, rs, sold, lost'
def comps(skip=()): return ', '.join([f'+k_{c}: {C[c]}' for c in CN if c not in skip]+['+od: Ord(1n+u, bo, no, bc, nc, bs, ns, done, IDn <> rs)'])
def compsa(skip=()): return ', '.join([f'k_{c}' for c in CN if c not in skip]+['od'])
HY=lambda i: f'+hy: {LOOP("1n+u", f"St{{{Z}, done, {i}n <> rs, sold, lost}}")}'
P('''
def slot_low(+b: Pos, +n: Nat, +x: Nat, +y: Nat, +h: Slot(b, n, x, y)) -> T.Le(y, 1n):
  match h:
    case Inl{(a, +s)}:
      @lin{Y <= 1 ;; X: x ;; Y: y ;; X + Y <= 1 := same_l(Nat.add(x, y), 1n, s)}@
    case Inr{(a, (b, +s))}:
      @lin{Y <= 1 ;; X: x ;; Y: y ;; X + Y <= 0 := s}@

def size_most(b: Pos) -> T.Le(size(b), 3n):
  match b:
    case P0{}:
      {==}
    case P1{p}:
      {==}
    case P2{p, q}:
      {==}
    case P3{p, q, r}:
      {==}

def woken_from(+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>, +w: Woken(bo, no, rs, b1, no1, todo1),
  +h: M.Both(Ord(u, bo, no, bc, nc, bs, ns, done, rs), T.Le(1n+Nat.add(total(12n, rs), Nat.add(total(0n, rs), total(1n, rs))), u))) -> Ord(u, b1, no1, bc, nc, bs, ns, done, todo1):
  (+a, +b) = h
  ord_woken(u, bo, no, bc, nc, bs, ns, done, rs, b1, no1, todo1, a, b, w)

def keep_re(t: M.Timing, +hh: Nat, +c0: Nat, +w: Nat, +w1: Nat, +cc: Nat, +cc1: Nat, +q: Nat, +q1: Nat, +n: Nat, +sold: Nat, +a: T.Le(w1, w), +b: T.Le(cc1, cc), +c: T.Le(q, q1), +h: Keep(t, hh, c0, w, cc, q, n, sold)) -> Keep(t, hh, c0, w1, cc1, q1, n, sold):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      @lin{(W1 + HH) + CC1 <= x1 + C0 ;; W: w ;; W1: w1 ;; HH: hh ;; CC: cc ;; CC1: cc1 ;; C0: c0 ;; x1: Nat.mul(40n, Nat.add(sold, Nat.add(q1, n))) ;; x0: Nat.mul(40n, Nat.add(sold, Nat.add(q, n))) ;; (W + HH) + CC <= x0 + C0 := h ;; W1 <= W := a ;; CC1 <= CC := b ;;
        x0 <= x1 := mul_up(40n, Nat.add(sold, Nat.add(q, n)), Nat.add(sold, Nat.add(q1, n)), @lin{S + (Q + N) <= S + (Q1 + N) ;; S: sold ;; Q: q ;; Q1: q1 ;; N: n ;; Q <= Q1 := c}@)}@
''')
for x in 'cs':
    P(f'''
def line_fits_{x}(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_{x}(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Fits(k):
  (+a, b1) = h
  a

def line_belt_{x}(+m: Nat, +l: Nat, +zz: Nat, +g: Nat, +k: Sk, +b: Pos, +lo: U32, +e: Nat, +cc: Nat, +w: Nat, +d: Nat, +h: Line_{x}(m, l, zz, g, k, b, lo, e, cc, w, d)) -> Belt_f(e, b, lo):
  (a, +b1) = h
  (+b2, b3) = b1
  b2
''')
P('''
def far_of(+fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat, +h: Outlet(fire, z, m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Far_o(tt, b, lo):
  (+a, b1) = h
  a
''')
# accessors into Ord
S='u, bo, no, bc, nc, bs, ns'; SB='+u: Nat, +bo: Pos, +no: Nat, +bc: Pos, +nc: Nat, +bs: Pos, +ns: Nat, +done: +List<Nat>, +rs: +List<Nat>'
names=['h0','h1','h3','h6','h7']
for j,k in enumerate((0,1,3,6,7)):
    d='';cur='od'
    for i in range(j+1): d+=f'  (+{names[i]}, +r{i}) = {cur}\n'; cur=f'r{i}'
    B={3:('bo','no'),6:('bc','nc'),7:('bs','ns')}
    e=f'first_one({tot(k,"rs")}, {tot(k,"done")}, {names[j]})' if k<2 else f'first_turn({B[k][0]}, {B[k][1]}, {tot(k,"rs")}, {tot(k,"done")}, {names[j]})'
    P(f'''
def ord_first{k}({SB}, +od: Ord(u, bo, no, bc, nc, bs, ns, done, {k}n <> rs)) -> T.Le({tot(k,"done")}, 0n):
{d}  {e}
''')
    e=f'@lin{{Y <= 1 ;; X: {tot(k,"rs")} ;; Y: {tot(k,"done")} ;; X + Y <= 1 := same_l(Nat.add({tot(k,"rs")}, {tot(k,"done")}), 1n, {names[j]})}}@' if k<2 else f'slot_low({B[k][0]}, {B[k][1]}, {tot(k,"rs")}, {tot(k,"done")}, {names[j]})'
    P(f'''
def ord_low{k}({SB}, +od: Ord(u, bo, no, bc, nc, bs, ns, done, rs)) -> T.Le({tot(k,"done")}, 1n):
{d}  {e}
''')
# no-ops
for i in (2,4,5,10):
    P(f'''
def loop{i}({COMMON}, {HY(i)}) -> {LOOP('u', f'St{{{Z}, {i}n <> done, rs, sold, lost}}')}:
{destr()}  {result(od=f'ord_turn{i}({OA}, od)')}
''')
for i in (8,9):
    nn=f'nap(n{i})'; z1=z(**{f'n{i}':nn})
    P(f'''
def rs{i}(gone: Bool, {COMMON}, {HY(i)}) -> {LOOP('u', f'rest(gone, {z1}, {i}n, done, rs, sold, lost)')}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      {result(od=f'ord_sleep{i}({OA}, od)')}
    case False{{}}:
{destr(ind='      ')}      {result(od=f'ord_turn{i}({OA}, od)')}
''')
# supply belts
BL={6:dict(x='c',b='bc',lo='lc',n='nc',k='Sk{a1, a2, f}',e='ec',z='zc',g='gc',top='tc',mv='Sk{a1, a2, f}',comp='lc',D=D6,sum=NC),
    7:dict(x='s',b='bs',lo='ls',n='ns',k='Sk{s1, s2, h}',e='es',z='zs',g='gs',top='ts',mv='Sk{s1, s2, h}',comp='ls',D=D7,sum=NS)}
CC='Nat.add(c1, c2)'; WW='Nat.add(w1, w2)'
def sub(s,**kw):
    import re
    for k,v in kw.items(): s=re.sub(r'(?<![\w])%s(?![\w])'%k, lambda _:v, s)
    return s
for i,q in BL.items():
    x=q['x']; lead=lambda p: f'M.lead({p}, fast(), M.one())'
    oth=[y for y in ('a1, a2, f' if x=='s' else 's1, s2, h').split(', ')]
    # put: args of putc: (o, others.., m1..no, other belt.., n8,n9,done,todo,sold,lost)
    if x=='c': puta='s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, rs, sold, lost'; newz=z(bc='bx',lc='lx',nc='0n').replace('Sk{a1, a2, f}','Sk{x1, x2, fx}')
    else: puta='a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, rs, sold, lost'; newz=z(bs='bx',ls='lx',ns='0n').replace('Sk{s1, s2, h}','Sk{x1, x2, fx}')
    kk=[c for c in CN if c!=q['comp']]
    lined=f"Lined_{x}(m, l, {q['z']}, {q['g']}, {q['sum']}, {CC}, {WW}, {q['D']}, o)"
    n1='Nat.add(Nat.add(x1, x2), size(bx))'
    lk=(f"lack_go({WM}, Nat.add({V0}, {V1}), Nat.add({V0}, {V1}), {WW}, {WW}, {NC}, {n1 if x=='c' else NC}, {NS}, {n1 if x=='s' else NS}, {CC}, {CC}, A.le_refl(Nat.add(Nat.add({V0}, {V1}), {WW})), "
        +(f"held_up_c({n1}, {NC}, {CC}, same_l({n1}, {NC}, sm)), A.le_refl(held_s({NS}, {CC}))" if x=='c' else f"A.le_refl(held_c({NC}, {CC})), held_up_s({n1}, {NS}, {CC}, same_l({n1}, {NS}, sm))")+", k_lk)")
    P(f'''
def put{i}(o: Out, {COMMON}, {GB}, +ln: {lined}, {comps((q['comp'],)).replace('IDn',f'{i}n')}) -> {LOOP('u', f'put{x}(o, {puta})')}:
  match o:
    case Out{{Sk{{+x1, +x2, +fx}}, +bx, +lx}}:
      (+ex, +l1) = ln
      (+sm, +l2) = l1
      {result(**{q['e']:'ex','k_'+q['comp']:'l2','k_lk':lk,'od':f"ord_turn{i}({OA}, bx, 0n, {{==}}, od)"})}
''')
    zz=z(**{q['b']:'P0{}',q['lo']:'M.one()',q['n']:f"nap({q['n']})"})
    e0=lambda s: sub(s,**{q['b']:'P0{}'})
    le=lambda d1,p: f"line_empty_{x}(m, l, {q['z']}, {q['g']}, {q['k']}, {q['lo']}, {q['e']}, {CC}, {WW}, {q['D']}, {d1}, {p}, {q['top']}, k_{q['comp']})"
    FBx=', '.join(f'+{k}: {v}' for k,v in FT.items() if k!=q['b']); 
    COM0=f'{PB}, {FACT}, +u: Nat, {FBx}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
    COM0A=f"{PA}, {FACTA}, u, {', '.join(k for k in FN if k!=q['b'])}, done, rs, sold, lost"
    hy0=e0(HY(i)); oa=e0(OA)
    P(f'''
def rs{i}(gone: Bool, {COM0}, +is_: {{Nat.is_eq(nap({q['n']}), 60n) == gone : Bool}}, {hy0}) -> {LOOP('u', f"rest(gone, {zz}, {i}n, done, rs, sold, lost)")}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      +fi = {{ord_first{i}(1n+{oa}, od) : T.Le({q['D']}, 0n)}}
      {result(**{q['e']:'0n','k_'+q['comp']:le(q['D'],f"A.le_trans({q['D']}, 0n, 1n, fi, {{==}})"),'od':f"ord_sleep{i}({oa}, nap({q['n']}), is_, od)"})}
    case False{{}}:
{destr(ind='      ')}      +fi = {{ord_first{i}(1n+{oa}, od) : T.Le({q['D']}, 0n)}}
      {result(**{q['e']:'0n','k_'+q['comp']:le('1n+'+q['D'],'fi'),'od':f"ord_turn{i}({oa}, P0{{}}, nap({q['n']}), is_, od)"})}
''')
    cases=''
    for n,pat,mv,go in ((1,'P1{+p}',f"mv1({q['mv']}, {lead('p')})",'go1_ok({e}, {k}, p, {s}, fit, sm_, hp)'),
                     (2,'P2{+p, +q}',f"mv2({q['mv']}, {lead('p')}, q)",'go2_ok({e}, {k}, p, q, {s}, fit, sm_, hp, hq, sp)'),
                     (3,'P3{+p, +q, +r}',f"mv3({q['mv']}, {lead('p')}, q, r)",'go3_ok({e}, {k}, p, q, r, {s}, fit, sm_, hp, hq, hr, sp, sq)')):
        bb=pat.replace('+',''); st=q['sum'].replace(f"size({q['b']})",f'{n}n')
        s_=lambda t: sub(t,**{q['b']:bb})
        belt=f'line_belt_{x}(m, l, {q["z"]}, {q["g"]}, {q["k"]}, {bb}, {q["lo"]}, {q["e"]}, {CC}, {WW}, {q["D"]}, k_{q["comp"]})'
        cases+=f'''    case {pat}:
{destr(ind='      ')}      put{i}({mv}, {s_(COMMONA)}, {GA},
        line_went_{x}({mv}, {q['D']}, m, l, {q['z']}, {q['g']}, {q['k']}, {bb}, {q['lo']}, {q['e']}, {CC}, {WW}, ord_first{i}(1n+{s_(OA)}, od), hl, {q['top']},
          went{n}({q['e']}, {q['k']}, {', '.join('pqr'[:n])}, {q['lo']}, line_fits_{x}(m, l, {q["z"]}, {q["g"]}, {q["k"]}, {bb}, {q["lo"]}, {q["e"]}, {CC}, {WW}, {q["D"]}, k_{q["comp"]}), {belt}), k_{q['comp']}),
        {compsa((q['comp'],))})
'''
    if i==6:
        P('''
def went1(+e: Nat, +k: Sk, +p: U32, +lo: U32, +fit: Fits(k), +h: Belt_f(e, P1{p}, lo)) -> Went(Nat.add(stock(k), 1n), e, mv1(k, M.lead(p, fast(), M.one()))):
  (+hp, r) = h
  go1_ok(e, k, p, Nat.add(stock(k), 1n), fit, (A.le_refl(Nat.add(stock(k), 1n)), A.le_refl(Nat.add(stock(k), 1n))), hp)

def went2(+e: Nat, +k: Sk, +p: U32, +q: U32, +lo: U32, +fit: Fits(k), +h: Belt_f(e, P2{p, q}, lo)) -> Went(Nat.add(stock(k), 2n), 5n+e, mv2(k, M.lead(p, fast(), M.one()), q)):
  (+hi, +r) = h
  (+hp, +hq) = hi
  (hl, +sp) = r
  go2_ok(e, k, p, q, Nat.add(stock(k), 2n), fit, (A.le_refl(Nat.add(stock(k), 2n)), A.le_refl(Nat.add(stock(k), 2n))), hp, hq, sp)

def went3(+e: Nat, +k: Sk, +p: U32, +q: U32, +r: U32, +lo: U32, +fit: Fits(k), +h: Belt_f(e, P3{p, q, r}, lo)) -> Went(Nat.add(stock(k), 3n), 10n+e, mv3(k, M.lead(p, fast(), M.one()), q, r)):
  (+hi, +r1) = h
  (+hp, +hi2) = hi
  (+hq, +hr) = hi2
  (hl, +ss) = r1
  (+sp, +sq) = ss
  go3_ok(e, k, p, q, r, Nat.add(stock(k), 3n), fit, (A.le_refl(Nat.add(stock(k), 3n)), A.le_refl(Nat.add(stock(k), 3n))), hp, hq, hr, sp, sq)
''')
    q['cases']=cases; q['com0']=COM0; q['com0a']=COM0A
    P(f'''
def loop{i}({q['b']}: Pos, {COM0}, {HY(i)}) -> {LOOP('u', f"vis{i}({Z}, done, rs, sold, lost)")}:
  match {q['b']}:
    case P0{{}}:
      rs{i}(Nat.is_eq(nap({q['n']}), 60n), {COM0A}, {{==}}, hy)
{cases}''')
# outlet belt
i=3
z0=z(bo='P0{}',lo='M.one()',no='nap(no)')
kk=[c for c in CN if c not in('ot','kp')]
P(f'''
def put3(o: Sold, {COMMON}, {GB}, +sn: Sent_far(Nat.add(sold, size(bo)), tt, o), {comps().replace('IDn','3n')}) -> {LOOP('u','puto(o, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, rs, lost)')}:
  match o:
    case Sold{{+x, +bx, +lx}}:
      (+sm, +fr) = sn
      {result(tt='A.pred(tt)',k_ot=f"outlet_down({D3}, {FI}, ps, m1, m2, bo, lo, tt, c1, c2, {V0}, {V1}, bx, lx, ord_first3(1n+{OA}, od), hz, fr, k_ot)",
        k_kp=f"keep_go(t, hh, c0, {WW}, {CC}, Nat.add(m1, m2), size(bo), sold, size(bx), x, sm, k_kp)",od=f"ord_turn3({OA}, bx, 0n, {{==}}, od)")}
''')
b0=lambda s: sub(s,bo='P0{}')
FBx=', '.join(f'+{k}: {v}' for k,v in FT.items() if k!='bo')
COM0=f'{PB}, {FACT}, +u: Nat, {FBx}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +lost: Bool'
COM0A=f"{PA}, {FACTA}, u, {', '.join(k for k in FN if k!='bo')}, done, rs, sold, lost"
P(f'''
def outlet_still(+fire: Bool, +z: Nat, +m1: Nat, +m2: Nat, +b: Pos, +lo: U32, +tt: Nat, +c1: Nat, +c2: Nat, +v1: Nat, +v2: Nat, +d: Nat, +h: Outlet(fire, z, m1, m2, b, lo, tt, c1, c2, v1, v2, d)) -> Outlet(fire, z, m1, m2, P0{{}}, M.one(), tt, c1, c2, v1, v2, d):
  (a, +b1) = h
  (far_empty(tt), b1)

def rest3(gone: Bool, {COM0}, +is_: {{Nat.is_eq(nap(no), 60n) == gone : Bool}}, {b0(HY(3))}) -> {LOOP('u', f"rest(gone, {z0}, 3n, done, rs, sold, lost)")}:
  match gone:
    case True{{}}:
{destr(ind='      ')}      {result(k_ot=f"outlet_still({FI}, ps, m1, m2, P0{{}}, lo, tt, c1, c2, {V0}, {V1}, {D3}, k_ot)",od=f"ord_sleep3({b0(OA)}, nap(no), is_, od)")}
    case False{{}}:
{destr(ind='      ')}      {result(tt='A.pred(tt)',k_ot=f"outlet_down({D3}, {FI}, ps, m1, m2, P0{{}}, lo, tt, c1, c2, {V0}, {V1}, P0{{}}, M.one(), ord_first3(1n+{b0(OA)}, od), hz, far_empty(A.pred(tt)), k_ot)",od=f"ord_turn3({b0(OA)}, P0{{}}, nap(no), is_, od)")}
''')
cases=''
for n,pat,ov in ((1,'P1{+p}','ov1(sold, M.lead(p, slow(), M.one()))'),(2,'P2{+p, +q}','ov2(sold, M.lead(p, slow(), M.one()), q)'),(3,'P3{+p, +q, +r}','ov3(sold, M.lead(p, slow(), M.one()), q, r)')):
    bb=pat.replace('+','')
    cases+=f'''    case {pat}:
{destr(ind='      ')}      put3({ov}, {sub(COMMONA,bo=bb)}, {GA}, sent_ok({bb}, sold, tt, lo, far_of({FI}, ps, m1, m2, {bb}, lo, tt, c1, c2, {V0}, {V1}, {D3}, k_ot)), {compsa()})
'''
P(f'''
def loop3(bo: Pos, {COM0}, {HY(3)}) -> {LOOP('u', f"vis3({Z}, done, rs, sold, lost)")}:
  match bo:
    case P0{{}}:
      rest3(Nat.is_eq(nap(no), 60n), {COM0A}, {{==}}, hy)
{cases}''')
# smelters
VV=f'Nat.add({V0}, {V1})'
for i in (0,1):
    S1=i==0
    a,s_,m_,p_,c_,w_,pz=('a1','s1','m1','p1','c1','w1','p10') if S1 else ('a2','s2','m2','p2','c2','w2','p20')
    oa,os_,om,oc,ow=('a2','s2','m2','c2','w2') if S1 else ('a1','s1','m1','c1','w1')
    puta='a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost' if S1 else 'a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost'
    pr=lambda A_,B_: f'Nat.add({A_}, {B_})' if S1 else f'Nat.add({B_}, {A_})'
    SMT=f'Smelted(t, {WM}, {a}, {s_}, {m_}, {p_}, {c_}, {om}, {oc}, {VV}, {D3}, least_of({FI}), slack_of({FI}, ps), tt, bo, no, rs, lo, o)'
    sk=lambda A_,O_,fl: f'Sk{{{A_}, {O_}, {fl}}}' if S1 else f'Sk{{{O_}, {A_}, {fl}}}'
    cc1=pr('cx',oc); ww1=pr('wx',ow)
    nc1=f'Nat.add({pr("ax",oa)}, size(bc))'; ns1=f'Nat.add({pr("sx",os_)}, size(bs))'
    pl=lambda X,Y: f'({X} + {Y})' if S1 else f'({Y} + {X})'
    def lebake(P_,A_,O_,A1,n,hyp):
        return (f"@lin{{({P_}*({pl('A0','O')} + N) + {pl('C','CO')}) + {pl('W','WO')} <= ({P_}*({pl('A1','O')} + N) + {pl('CX','CO')}) + {pl('WX','WO')} ;; A0: {A_} ;; A1: {A1} ;; O: {O_} ;; N: {n} ;; C: {c_} ;; CO: {oc} ;; CX: cx ;; W: {w_} ;; WO: {ow} ;; WX: wx ;; {P_}*A0 + C <= {P_}*A1 + (CX + WX) := {hyp} ;; W <= 0 := w0}}@")
    def ledown(P_,A_,O_,A1,n,hyp):
        return (f"@lin{{{P_}*({pl('A1','O')} + N) + {pl('CX','CO')} <= {P_}*({pl('A0','O')} + N) + {pl('C','CO')} ;; A0: {A_} ;; A1: {A1} ;; O: {O_} ;; N: {n} ;; C: {c_} ;; CO: {oc} ;; CX: cx ;; {P_}*A1 + CX <= {P_}*A0 + C := {hyp}}}@")
    newov=f'oven_bake(t, {pz}, {p_}, px, cx, wx, {V0 if S1 else V1}, cl, did, pe)'
    lcn=lambda x,A_,O_,A1,fl,n,P_,hyp,zz,g,b,lo,e,D: (f"line_bake_{x}(m, l, {zz}, {g}, {sk(A_,O_,fl)}, {sk(A1,O_,fl)}, {b}, {lo}, {e}, {CC}, {cc1}, {WW}, {ww1}, {D}, fit_{x}, {lebake(P_,A_,O_,A1,n,hyp)}, k_l{x})")
    vnew=f'Nat.add(1n+{V0}, {V1})' if S1 else f'Nat.add({V0}, 1n+{V1})'
    lk=(f"lack_go({WM}, 1n+{VV}, {vnew}, Nat.add(wx, {WW}), {ww1}, {nc1}, {nc1}, {ns1}, {ns1}, {cc1}, {cc1}, "
        f"@lin{{{'(1 + V0) + V1' if S1 else 'V0 + (1 + V1)'} + (WX + (W1 + W2)) <= (1 + (V0 + V1)) + {pl('WX','W2') if S1 else pl('WX','W1')} ;; V0: {V0} ;; V1: {V1} ;; WX: wx ;; W1: w1 ;; W2: w2 ;; {'W1' if S1 else 'W2'} <= 0 := w0}}@, A.le_refl(held_c({nc1}, {cc1})), A.le_refl(held_s({ns1}, {cc1})), "
        f"lack_bake({WM}, {VV}, {WW}, {NC}, {nc1}, {NS}, {ns1}, {CC}, {cc1}, wx, ax, sx, {oa}, {os_}, ofc, ofs, "
        f"@lin{{{pl('A1','O')} + N <= (A1 + O) + 3 ;; A1: ax ;; O: {oa} ;; N: size(bc) ;; N <= 3 := size_most(bc)}}@, @lin{{{pl('A1','O')} + N <= (A1 + O) + 3 ;; A1: sx ;; O: {os_} ;; N: size(bs) ;; N <= 3 := size_most(bs)}}@, "
        f"@lin{{{pl('CX','CO')} <= 78 ;; CX: cx ;; CO: {oc} ;; CX <= 39 := clock_top(t, cx, px, cl) ;; CO <= 39 := oct}}@, {ledown(40,a,oa,'ax','size(bc)','hc2')}, {ledown(20,s_,os_,'sx','size(bs)','hs2')}, why, k_lk))")
    if S1: room='room'; wts=f"(wt, waits_more({V1}, {FI}, ps, m2, tt, tx1, {D3}, more, w_o))"
    else: room=f"room_swap(m1, mx, tx1, {D3}, c1, cx, 1n+{VV}, {vnew}, @lin{{1 + (V0 + V1) <= V0 + (1 + V1) ;; V0: {V0} ;; V1: {V1}}}@, room)"; wts=f"(waits_more({V0}, {FI}, ps, m1, tt, tx1, {D3}, more, w_o), wt)"
    if S1:
        kin='k_kp'
    else:
        kin=f"keep_re(t, hh, c0, {WW}, {WW}, {CC}, Nat.add(c2, c1), Nat.add(m1, m2), Nat.add(m2, m1), size(bo), sold, A.le_refl({WW}), @lin{{X + Y <= Y + X ;; X: c2 ;; Y: c1}}@, @lin{{X + Y <= Y + X ;; X: m1 ;; Y: m2}}@, k_kp)"
    kb=f"keep_bake(t, hh, c0, {WW}, wx, {c_}, cx, {oc}, {m_}, mx, {om}, size(bo), size(bx), sold, nm, {kin})"
    kp=(f"keep_re(t, hh, c0, Nat.add(wx, {WW}), {ww1}, Nat.add(cx, {oc}), {cc1}, Nat.add(mx, {om}), {pr('mx',om)}, size(bx), sold, "
        f"@lin{{{pl('WX','WO')} <= WX + (W1 + W2) ;; WX: wx ;; WO: {ow} ;; W1: w1 ;; W2: w2 ;; WO <= {'W2' if S1 else 'W1'} := A.le_refl({ow})}}@, @lin{{{pl('X','Y')} <= X + Y ;; X: cx ;; Y: {oc}}}@, @lin{{X + Y <= {pl('X','Y')} ;; X: mx ;; Y: {om}}}@, {kb})")
    kp=kp.replace(f"WO: {ow} ;; W1: w1 ;; W2: w2 ;; WO <= {'W2' if S1 else 'W1'} := A.le_refl({ow})","W1: w1 ;; W2: w2").replace(f"@lin{{{pl('WX','WO')}",f"@lin{{{pl('WX','W2') if S1 else pl('WX','W1')}")
    fitpat='(ofc0, +ofc) = of_c\n      (ofs0, +ofs) = of_s' if S1 else '(+ofc, ofc0) = of_c\n      (+ofs, ofs0) = of_s'
    fc='(A.le_trans(ax, a1, 10n, la, ofc0), ofc)' if S1 else '(ofc, A.le_trans(ax, a2, 10n, la, ofc0))'
    fs='(A.le_trans(sx, s1, 10n, lsx, ofs0), ofs)' if S1 else '(ofs, A.le_trans(sx, s2, 10n, lsx, ofs0))'
    fitpat=fitpat.replace('(ofc0','(+ofc0').replace('(ofs0','(+ofs0').replace(', ofc0)',', +ofc0)').replace(', ofs0)',', +ofs0)')
    new=result(**{c_:'cx',w_:'wx','tt':'tx1','k_ov1' if S1 else 'k_ov2':newov,
        'k_lc':lcn('c',a,oa,'ax','f','size(bc)',40,'hc1','zc','gc','bc','lc','ec',D6),'k_ls':lcn('s',s_,os_,'sx','h','size(bs)',20,'hs1','zs','gs','bs','ls','es',D7),
        'k_lk':lk,'k_ot':f'(far, ({room}, {wts}))','k_kp':kp,
        'od':f"woken_from(u, bo, no, bc, nc, bs, ns, {i}n <> done, rs, bx, nx, rx, wok, ord_turn{i}({OA}, od))"})
    P(f'''
def bake{i}(o: Ov, {COMMON}, {GB}, +pe: {{{p_} == {pz} : U32}}, +w0: T.Le({w_}, 0n), +oct: T.Le({oc}, 39n), +of_c: Fits(Sk{{a1, a2, f}}), +of_s: Fits(Sk{{s1, s2, h}}),
  +w_o: Waits({FI}, ps, {om}, {V1 if S1 else V0}, tt, {D3}), +sm: {SMT}, {comps(('ot',)).replace('IDn',f'{i}n')}) -> {LOOP('u', f'puth{i+1}(o, {puta})')}:
  match o:
    case Ov{{+ax, +sx, +mx, +px, +tx, +bx, +nx, +rx}}:
      {fitpat}
      (+cx, +j1) = sm
      (+tx1, +j2) = j1
      (+wx, +j3) = j2
      (+core, +j4) = j3
      (+cl, +g1) = core
      (+did, +g2) = g1
      (+ls_, +g3) = g2
      (+la, +lsx) = ls_
      (+hc_, +g4) = g3
      (+hc1, +hc2) = hc_
      (+hs_, +why) = g4
      (+hs1, +hs2) = hs_
      (+far, +j5) = j4
      (+room, +j6) = j5
      (+wt, +j7) = j6
      (+more, +j8) = j7
      (+wok, +nm) = j8
      +fit_c = {{{fc} : Fits({sk('ax',oa,'f')})}}
      +fit_s = {{{fs} : Fits({sk('sx',os_,'h')})}}
      {new}
''')
    vis=f"vis{i}({Z}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)"
    two,ev,tn=('False{}','e1','t1') if S1 else ('True{}','e2','t2')
    vi,vo=(V0,V1) if S1 else (V1,V0)
    mel=f"msmelt(tk, {a}, {s_}, {m_}, {p_}, {tn}, gain_of(t), full_of(t), {two}, {ev}, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, rs)"
    rin='room' if S1 else f"room_swap(m2, m1, tt, {D3}, c2, c1, {VV}, {VV}, A.le_refl({VV}), room)"
    ov_i,ov_o=('k_ov1','k_ov2') if S1 else ('k_ov2','k_ov1')
    P(f'''
def loop{i}({COMMON}, +e1: Bool, +e2: Bool, {HY(i)}) -> {LOOP('u', vis)}:
{destr()}  bake{i}b({COMMONA}, e1, e2, {GA}, oven_fresh(t, {pz}, {p_}, {c_}, {w_}, {vi}, ord_first{i}(1n+{OA}, od), {ov_i}), {compsa()})
'''.replace(f'bake{i}b',f'enter{i}'))
    last=o.pop()
    P(f'''
def enter{i}({COMMON}, +e1: Bool, +e2: Bool, {GB}, +fresh: M.Both({{{p_} == {pz} : U32}}, {{{w_} == 0n : Nat}}), {comps().replace('IDn',f'{i}n')}) -> {LOOP('u', vis)}:
  (+pe, +we) = fresh
  (+far, +i1) = k_ot
  (+room, +i2) = i1
  (+wa, +wb) = i2
  +d1 = {{ord_low3(1n+u, bo, no, bc, nc, bs, ns, done, {i}n <> rs, od) : T.Le({D3}, 1n)}}
  +fi = {{ord_first{i}(1n+{OA}, od) : T.Le({vi}, 0n)}}
  +lv = {{ord_low{1-i}(1n+u, bo, no, bc, nc, bs, ns, done, {i}n <> rs, od) : T.Le({vo}, 1n)}}
  +oct = {{clock_top(t, {oc}, {'p2' if S1 else 'p1'}, oven_clock(t, {'p20, p2, c2, w2' if S1 else 'p10, p1, c1, w1'}, {vo}, {ov_o})) : T.Le({oc}, 39n)}}
  bake{i}({mel}, {COMMONA}, {GA}, pe, A.le_of_eq({w_}, 0n, we), oct,
    line_fits_c(m, l, zc, gc, Sk{{a1, a2, f}}, bc, lc, ec, {CC}, {WW}, {D6}, k_lc), line_fits_s(m, l, zs, gs, Sk{{s1, s2, h}}, bs, ls, es, {CC}, {WW}, {D7}, k_ls), {'wb' if S1 else 'wa'},
    smelt_ok(tk, {a}, {s_}, t, {m_}, {p_}, {c_}, {om}, {oc}, {VV}, {D3}, ps, tt, bo, no, rs, lo, {tn}, {two}, {ev}, oven_clock(t, {pz}, {p_}, {c_}, {w_}, {vi}, {ov_i}), d1, hz,
      @lin{{V0 + V1 <= 1 ;; V0: {V0} ;; V1: {V1} ;; {'V0' if S1 else 'V1'} <= 0 := fi ;; {'V1' if S1 else 'V0'} <= 1 := lv}}@, oct, far, {rin},
      wait_both({om}, {m_}, tt, {D3}, ps, waits_any({vo}, {FI}, ps, {om}, tt, {D3}, {'wb' if S1 else 'wa'}), waits_any({vi}, {FI}, ps, {m_}, tt, {D3}, {'wa' if S1 else 'wb'})),
      waits_any({vi}, {FI}, ps, {m_}, tt, {D3}, {'wa' if S1 else 'wb'})),
    {compsa(('ot',))})
''')
    P(last)
P(f'''
# Any block's update.
def visit_ok(i: Nat, {COMMON}, +e1: Bool, +e2: Bool, +hy: {LOOP('1n+u', f'St{{{Z}, done, i <> rs, sold, lost}}')}) -> {LOOP('u', f'mvis(i, {Z}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)')}:
  match i:
'''+''.join(f"    case {i}n:\n      "+(f'loop{i}({COMMONA}, e1, e2, hy)' if i<2 else f"loop{i}({ {3:'bo',6:'bc',7:'bs'}[i]}, "+f"{PA}, {FACTA}, u, {', '.join(k for k in FN if k!={3:'bo',6:'bc',7:'bs'}[i])}, done, rs, sold, lost, hy)" if i in (3,6,7) else f'rs{i}(Nat.is_eq(nap(n{i}), 60n), {COMMONA}, hy)' if i in (8,9) else f'loop{i}({COMMONA}, hy)')+'\n' for i in range(11))+f'''    case 11n+(+j):
{destr(ind='      ')}      (h0, +r0) = od
      (h1, +r1) = r0
      (h3, +r2) = r1
      (h6, +r3) = r2
      (h7, +r4) = r3
      (+hb, r5) = r4
      is_clash({LOOP('u', f'mvis(11n+j, {Z}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost)')}, hb)

# When the loop is through: nobody is left.
def Through({PB}, x: St) -> Data:
  match x:
    case St{{+z, +done, Nil{{}}, +sold, +lost}}:
      {LOOP('0n','St{z, done, Nil{}, sold, lost}')}
    case St{{z, done, Con{{i, r}}, sold, lost}}:
      {{False{{}} == True{{}} : Bool}}

def through_ok({PB}, +u: Nat, {FB}, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hy: {LOOP('u', f'St{{{Z}, done, Nil{{}}, sold, lost}}')}) -> {LOOP('0n', f'St{{{Z}, done, Nil{{}}, sold, lost}}')}:
{destr()}  (+h0, +r0) = od
  (+h1, +r1) = r0
  (+h3, +r2) = r1
  (+h6, +r3) = r2
  (+h7, +r4) = r3
  (+hb, +r5) = r4
  (+hn, hu) = r5
  {result(od='(h0, (h1, (h3, (h6, (h7, (hb, (hn, {==})))))))')}

def run_ok(fuel: Nat, {PB}, {FACT}, +e1: Bool, +e2: Bool, x: St, +hy: {LOOP('fuel','x')}) -> Through({PA}, mrun(fuel, gain_of(t), full_of(t), e1, e2, tk, x)):
  match fuel x:
    case 0n St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
      hy
    case 0n St{{{ZP}, +done, Con{{+i, +rs}}, +sold, +lost}}:
{destr(ind='      ')}      (h0, +r0) = od
      (h1, +r1) = r0
      (h3, +r2) = r1
      (h6, +r3) = r2
      (h7, +r4) = r3
      (hb, +r5) = r4
      (hn, +hu) = r5
      is_clash(Through({PA}, St{{{Z}, done, i <> rs, sold, True{{}}}}), hu)
    case 1n+(+k) St{{{ZP}, +done, Nil{{}}, +sold, +lost}}:
      through_ok({PA}, 1n+k, {FA}, done, sold, lost, hy)
    case 1n+(+k) St{{{ZP}, +done, Con{{+i, +rs}}, +sold, +lost}}:
      run_ok(k, {PA}, {FACTA}, e1, e2, mvis(i, {Z}, gain_of(t), full_of(t), e1, e2, tk, done, rs, sold, lost), visit_ok(i, {PA}, {FACTA}, k, {FA}, done, rs, sold, lost, e1, e2, hy))
''')
open('y.b','w').write('\n'.join(o))
