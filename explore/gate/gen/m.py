from zed import *
W32='B.Work'
P='+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32'
A_='t, p, ready, n, lf, did, fin, a, s, m, q'
out='''
# ---- A visit to a smelter ----

'''
FB=[('ca','T.Le(a, p_coal(p))'),('sa','T.Le(s, p_sand(p))'),('craft','Cr.Craft(t, lf, q)'),
 ('shift','St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p_prog(p)) : U32}), M.Both({did == 0n : Nat}, {q == p_prog(p) : U32}))'),
 ('out','T.Le(Nat.add(m, n), Nat.add(p_made(p), fin))'),('all','T.Le(Nat.add(p_made(p), fin), Nat.add(m, n))'),
 ('grow','T.Le(Nat.add(p_left(p), Nat.mul(40n, fin)), 1n+lf)'),
 ('cx','T.Le(Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)), Nat.add(Nat.mul(40n, a), Nat.add(lf, did)))'),('cy','T.Le(Nat.add(Nat.mul(40n, a), lf), Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)))'),
 ('sx','T.Le(Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)), Nat.add(Nat.mul(20n, s), Nat.add(lf, did)))'),('sy','T.Le(Nat.add(Nat.mul(20n, s), lf), Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)))'),
 ('true','Honest(t, Nat.add(did, lf), Nat.add(p_left(p), Nat.mul(40n, fin)))'),
 ('stall','St.OneOf({did == 1n : Nat}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(p_coal(p), 0n), T.Le(p_sand(p), 1n))))')]
out+=bundle('Books',P,A_,FB,'''# What one update does: a, s, m, q and lf are the smelter's coal, sand, silicon, progress
# and steps left after it. fin: 1 if it ended a craft, did: 1 if it worked, n: silicon given.
''')
PP='Pot{x, y, k, g, u, l, sn, dd}'
VP='+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat'
def fact(d): return tup([d[f] for f,_ in FB])
NO='''def honest_same(t: M.Timing, +l: Nat) -> Honest(t, Nat.add(0n, l), Nat.add(l, Nat.mul(40n, 0n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      '''+L('l <= l+40*(0)',[],{})+'''

def honest_on(t: M.Timing, l: Nat, +ex: Cr.Exact(t, l)) -> Honest(t, Nat.add(1n, A.pred(l)), Nat.add(l, Nat.mul(40n, 0n))):
  match t l:
    case M.Float{} +r:
      Unit{}
    case M.Nominal{} 0n:
      Empty.absurd(T.Le(1n, 0n), A.false_true(ex))
    case M.Nominal{} 1n++r:
      '''+L('1+r <= (1+r)+40*(0)',[],{})+'''

def honest_over(t: M.Timing, +l: Nat, +z: {l == 0n : Nat}) -> Honest(t, 40n, Nat.add(l, Nat.mul(40n, 1n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      %Equal.sym(Nat, l, 0n, z) : T.Le(40n, Nat.add(_, Nat.mul(40n, 1n)))
      {==}

'''
out+=NO
out+=f'''def books_lack({VP}, +t: M.Timing, +ready: Bool, +c: Cr.Craft(t, l, g), l0: Ov.Lacks(ready, x, y)) -> Books(t, {PP}, ready, 0n, l, 0n, 0n, x, y, k, g):
  +why = {{lacking(ready, x, y, l0) : St.OneOf({{ready == False{{}} : Bool}}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n)))}}
  '''+fact(dict(ca='A.le_refl(x)',sa='A.le_refl(y)',craft='c',shift='Inr{({==}, {==})}',out=L('k+0 <= k+0',[],{}),all=L('k+0 <= k+0',[],{}),grow=L('l+40*(0) <= 1+l',[],{}),
   cx=L('40*(x)+l <= 40*(x)+(l+0)',[],{}),cy=L('40*(x)+l <= 40*(x)+l',[],{}),sx=L('20*(y)+l <= 20*(y)+(l+0)',[],{}),sy=L('20*(y)+l <= 20*(y)+l',[],{}),true='honest_same(t, l)',stall='Inr{why}'))+'\n\n'
out+=f'''def books_on({VP}, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.On(t, l, g, q)) -> Books(t, {PP}, ready, 0n, A.pred(l), 1n, 0n, x, y, k, q):
  +o2 = {{M.snd(Cr.Craft(t, A.pred(l), q), M.Both({{q == T.pace(t, g) : U32}}, Cr.Exact(t, l)), o) : M.Both({{q == T.pace(t, g) : U32}}, Cr.Exact(t, l))}}
  +up = {{St.pred_least(l) : T.Le(l, 1n+A.pred(l))}}
  +dn = {{Cr.pred_le(l) : T.Le(A.pred(l), l)}}
  '''+fact(dict(ca='A.le_refl(x)',sa='A.le_refl(y)',craft='M.fst(Cr.Craft(t, A.pred(l), q), M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l)), o)',
   shift='Inl{({==}, M.fst({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2))}',out=L('k+0 <= k+0',[],{}),all=L('k+0 <= k+0',[],{}),
   grow=L('l+40*(0) <= 1+pl',[('l <= 1+pl','up')],dict(pl='A.pred(l)')),cx=L('40*(x)+l <= 40*(x)+(pl+1)',[('l <= 1+pl','up')],dict(pl='A.pred(l)')),cy=L('40*(x)+pl <= 40*(x)+l',[('pl <= l','dn')],dict(pl='A.pred(l)')),
   sx=L('20*(y)+l <= 20*(y)+(pl+1)',[('l <= 1+pl','up')],dict(pl='A.pred(l)')),sy=L('20*(y)+pl <= 20*(y)+l',[('pl <= l','dn')],dict(pl='A.pred(l)')),true='honest_on(t, l, M.snd({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2))',stall='Inl{{==}}'))+'\n\n'
for nm,n,m in (('gave','1n','k'),('kept','0n','1n+k')):
    nn=n[0]
    ms='k' if m=='k' else '(1+k)'
    PV=PP.replace('x, y','1n+x, 2n+y')
    out+=f'''def books_{nm}({VP}, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.Ended(t, l, g, q)) -> Books(t, {PV}, ready, {n}, 39n, 1n, 1n, x, y, {m}, q):
  +z = {{M.fst({{l == 0n : Nat}}, M.Both(Cr.Craft(t, 39n, q), {{q == T.pace(t, g) : U32}}), o) : {{l == 0n : Nat}}}}
  +o2 = {{M.snd({{l == 0n : Nat}}, M.Both(Cr.Craft(t, 39n, q), {{q == T.pace(t, g) : U32}}), o) : M.Both(Cr.Craft(t, 39n, q), {{q == T.pace(t, g) : U32}})}}
  +lz = {{A.le_of_eq(l, 0n, z) : T.Le(l, 0n)}}
  '''+fact(dict(ca='A.le_succ(x)',sa=L('y <= 2+y',[],{}),craft='M.fst(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2)',shift='Inl{({==}, M.snd(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2))}',
    out=L(f'{ms}+{nn} <= k+1',[],{}),all=L(f'k+1 <= {ms}+{nn}',[],{}),grow=L('l+40*(1) <= 1+39',[('l <= 0','lz')],{}),
    cx=L('40*(1+x)+l <= 40*(x)+(39+1)',[('l <= 0','lz')],{}),cy=L('40*(x)+39 <= 40*(1+x)+l',[],{}),sx=L('20*(2+y)+l <= 20*(y)+(39+1)',[('l <= 0','lz')],{}),sy=L('20*(y)+39 <= 20*(2+y)+l',[],{}),
    true='honest_over(t, l, z)',stall='Inl{{==}}'))+'\n\n'
out=out.replace('def books_lack(','''def lacking(+ready: Bool, +x: Nat, +y: Nat, l: Ov.Lacks(ready, x, y)) -> St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n))):
  match l:
    case Inl{e}:
      Inl{e}
    case Inr{Inl{e}}:
      Inr{Inl{e}}
    case Inr{Inr{e}}:
      Inr{Inr{e}}

''' +'def books_lack(',1)
# the timer gives one more
O2=dict((f,f'books_{f}({A_}, b)') for f,_ in FB)
A2=A_.replace('p, ready, n,','p, ready, 1n+n,').replace(', m, q',', k, q')
o3=dict(O2); en=dict(pm='p_made(p)')
o3['out']=L('k+(1+n) <= pm+fin',[('(1+k)+n <= pm+fin','books_out(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b)')],en)
o3['all']=L('pm+fin <= k+(1+n)',[('pm+fin <= (1+k)+n','books_all(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b)')],en)
out+=f'''def books_more({P.replace('+m: Nat','+k: Nat')}, +b: Books({A_.replace(', m, q',', 1n+k, q')})) -> Books({A2}):
  '''+fact({f:v.replace(', m, q',', 1n+k, q') for f,v in o3.items()})+'\n\n'
CTRL=ctrs('Smelt')
vs4=[('n','Nat'),('lf','Nat'),('did','Nat'),('fin','Nat')]
for q in POT:
    N=Q=q.upper(); idx=POT[q]
    TT='e_t(h_e(h))'
    PO=f'z_{q}(h_z(h))'
    OW=f'~Here, ~e => n => w => {N}Went(e, n, w), ~e => {q}_oven(e)'
    OV2=OW+f', ~+e => +n => +w => +h => {q}_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => {q}_pass(e, n, w, v, h, l)'
    PRE='+h: Here, +p: Pot, +ready: Bool'
    BK=lambda a='a',s='s',m='m',qq='q',n='n': f'Books({TT}, p, ready, {n}, lf, did, fin, {a}, {s}, {m}, {qq})'
    bad=lambda extra: ''.join(f"    case B.Moved{{{c}, +w}}{extra}:\n      Empty.absurd(ZZZ, x)\n" for c in CTRL)
    EV=lambda m='m',n='n',w='w',pp='p': f'St.OneOf(T.Le({m}, p_made({pp})), St.OneOf(T.Le(1n, {n}), Ov.Stuck({q}_oven(h), {w})))'
    out+=f'''def {Q}Cooked({PRE}, r: B.Moved) -> Data:
  match r:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}}:
      {sigma(vs4,f'M.Both({BK()}, M.Both({N}Went(h, n, w), {EV()}))')}
    case o:
      Empty

def {Q}Done({PRE}, +fire: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}}:
      {sigma(vs4,f'M.Both({BK()}, M.Both({N}Went(h, n, w), St.OneOf(M.Both({{fire == False{{}} : Bool}}, T.Le(m, p_made(p))), St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven(h), w))))))')}
    case o:
      Empty

'''
    G='Cr.gain(%s)'%TT; F='Cr.full(%s)'%TT
    PVAR='Pot{x, y, k, g, u, l, sn, dd}'
    # lacks
    nx=lambda a,s,m,qq: f'B.Moved{{B.Smelt{{{a}, {s}, {m}, {qq}, turn}}, w}}'
    def rew(steps,goal,ind='  '):
        # steps: list of (type, lhs, rhs, proof); goal function of dict
        o='';cur={}
        return o
    WK=lambda xs,ys: f'Ov.Works({OW}, h, {xs}, {ys}, k, g, {G}, {F}, a, s, m, q, w)'
    CK=lambda xs,ys,r: f'Ov.Cooked({OW}, h, ready, {xs}, {ys}, k, g, {G}, {F}, {r})'
    GO=lambda xs,ys,a,s,m,qq: f'{Q}Cooked(h, Pot{{{xs}, {ys}, k, g, u, l, sn, dd}}, ready, {nx(a,s,m,qq)})'
    VQ=f'+h: Here, +ready: Bool, {VP}, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft({TT}, l, g)'
    AQ='h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c'
    out+=f'''def {q}_lacked({VQ}, x0: Ov.Lacks(ready, x, y) & ({{a == x : Nat}} & ({{s == y : Nat}} & ({{m == k : Nat}} & ({{q == g : U32}} & {N}Went(h, 0n, w)))))) -> {GO('x','y','a','s','m','q')}:
  (why, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, x, ea) : {GO('x','y','_','s','m','q')}
  %Equal.sym(Nat, s, y, es) : {GO('x','y','x','_','m','q')}
  %Equal.sym(Nat, m, k, em) : {GO('x','y','x','y','_','q')}
  %Equal.sym(U32, q, g, eq) : {GO('x','y','x','y','k','_')}
  (0n, (l, (0n, (0n, (books_lack(x, y, k, g, u, l, sn, dd, {TT}, ready, c, why), (i, Inl{{A.le_refl(k)}}))))))

'''
    STP=f'M.rounded((g + {G} : U32))'
    ONQ=f'M.within({STP})'; OVQ=f'M.within(({STP} - {F} : U32))'
    out+=f'''def {q}_worked({VQ}, x0: {{U32.is_lt({STP}, {F}) == True{{}} : Bool}} & ({{a == 1n+x : Nat}} & ({{s == 2n+y : Nat}} & ({{m == k : Nat}} & ({{q == {ONQ} : U32}} & {N}Went(h, 0n, w)))))) -> {GO('1n+x','2n+y','a','s','m','q')}:
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, 1n+x, ea) : {GO('1n+x','2n+y','_','s','m','q')}
  %Equal.sym(Nat, s, 2n+y, es) : {GO('1n+x','2n+y','1n+x','_','m','q')}
  %Equal.sym(Nat, m, k, em) : {GO('1n+x','2n+y','1n+x','2n+y','_','q')}
  %Equal.sym(U32, q, {ONQ}, eq) : {GO('1n+x','2n+y','1n+x','2n+y','k','_')}
  (0n, (A.pred(l), (1n, (0n, (books_on(1n+x, 2n+y, k, g, u, l, sn, dd, {TT}, ready, {ONQ}, Cr.craft_on({TT}, l, g, c, lt)), (i, Inl{{A.le_refl(k)}}))))))

def {q}_sent_on({VQ}, +o: Cr.Ended({TT}, l, g, q), +em: {{m == k : Nat}}, i: {N}Went(h, 1n, w)) -> {GO('1n+x','2n+y','x','y','m','q')}:
  %Equal.sym(Nat, m, k, em) : {GO('1n+x','2n+y','x','y','_','q')}
  (1n, (39n, (1n, (1n, (books_gave(x, y, k, g, u, l, sn, dd, {TT}, ready, q, o), (i, Inl{{A.le_refl(k)}}))))))

def {q}_sent_no({VQ}, +o: Cr.Ended({TT}, l, g, q), +em: {{m == 1n+k : Nat}}, i: {N}Went(h, 0n, w), dry: Ov.Stuck({q}_oven(h), w)) -> {GO('1n+x','2n+y','x','y','m','q')}:
  %Equal.sym(Nat, m, 1n+k, em) : {GO('1n+x','2n+y','x','y','_','q')}
  (0n, (39n, (1n, (1n, (books_kept(x, y, k, g, u, l, sn, dd, {TT}, ready, q, o), (i, Inr{{Inr{{dry}}}}))))))

def {q}_sent_l({VQ}, +o: Cr.Ended({TT}, l, g, q), z: {{m == k : Nat}} & {N}Went(h, 1n, w)) -> {GO('1n+x','2n+y','x','y','m','q')}:
  (em, i) = z
  {q}_sent_on({AQ}, o, em, i)

def {q}_sent_r({VQ}, +o: Cr.Ended({TT}, l, g, q), z: {{m == 1n+k : Nat}} & ({N}Went(h, 0n, w) & Ov.Stuck({q}_oven(h), w))) -> {GO('1n+x','2n+y','x','y','m','q')}:
  (em, z1) = z
  (i, dry) = z1
  {q}_sent_no({AQ}, o, em, i, dry)

def {q}_sent({VQ}, +o: Cr.Ended({TT}, l, g, q), r: Ov.Kept({OW}, h, k, 0n, m, w)) -> {GO('1n+x','2n+y','x','y','m','q')}:
  match r:
    case Inl{{z}}:
      {q}_sent_l({AQ}, o, z)
    case Inr{{z}}:
      {q}_sent_r({AQ}, o, z)

def {q}_ended({VQ}, x0: {{U32.is_lt({STP}, {F}) == False{{}} : Bool}} & ({{a == x : Nat}} & ({{s == y : Nat}} & ({{q == {OVQ} : U32}} & Ov.Kept({OW}, h, k, 0n, m, w))))) -> {GO('1n+x','2n+y','a','s','m','q')}:
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (eq, i) = x3
  %Equal.sym(Nat, a, x, ea) : {GO('1n+x','2n+y','_','s','m','q')}
  %Equal.sym(Nat, s, y, es) : {GO('1n+x','2n+y','x','_','m','q')}
  %Equal.sym(U32, q, {OVQ}, eq) : {GO('1n+x','2n+y','x','y','m','_')}
  {q}_sent(h, ready, x, y, k, g, u, l, sn, dd, turn, w, x, y, m, {OVQ}, c, Cr.craft_over({TT}, l, g, c, lt), i)

'''
    AN='h, ready, X, Y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c'
    out+=f'''def {q}_works(+h: Here, +ready: Bool, x: Nat, y: Nat, {VP.replace('+x: Nat, +y: Nat, ','')}, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft({TT}, l, g), r: {WK('x','y')}) -> {GO('x','y','a','s','m','q')}:
  match x y r:
    case 1n++x1 2n++y1 Inl{{z}}:
      {q}_worked({AN.replace('X','x1').replace('Y','y1')}, z)
    case 1n++x1 2n++y1 Inr{{z}}:
      {q}_ended({AN.replace('X','x1').replace('Y','y1')}, z)
    case 0n +y1 z:
      Empty.absurd({GO('0n','y1','a','s','m','q')}, z)
    case 1n++x1 0n z:
      Empty.absurd({GO('1n+x1','0n','a','s','m','q')}, z)
    case 1n++x1 1n z:
      Empty.absurd({GO('1n+x1','1n','a','s','m','q')}, z)

def {q}_cooked(+h: Here, +ready: Bool, {VP}, +c: Cr.Craft({TT}, l, g), r: B.Moved, x0: {CK('x','y','r')}) -> {Q}Cooked(h, {PVAR}, ready, r):
  match r x0:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}} Inl{{z}}:
      {q}_lacked({AQ}, z)
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}} Inr{{z}}:
      {q}_works({AQ}, z)
'''+''.join(f"    case B.Moved{{{c}, +w}} z:\n      Empty.absurd({Q}Cooked(h, {PVAR}, ready, B.Moved{{{c.replace('+','')}, w}}), z)\n" for c in CTRL)+'\n'
    # the timer
    DN=lambda a,s,m,qq,f='fire': f'{Q}Done(h, p, ready, {f}, {nx(a,s,m,qq)})'
    VD=f'+h: Here, +p: Pot, +ready: Bool, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat'
    AD='h, p, ready, turn, w, a, s, m, q, n, lf, did, fin'
    out+=f'''def {q}_offers({VD}, m0: Nat, +b: {BK(m='m0')}, x: Ov.Offers({OW}, h, True{{}}, m0, n, m, w)) -> {DN('a','s','m','q','True{}')}:
  match m0 x:
    case 1n++k Inl{{z}}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : {DN('a','s','_','q','True{}')}
      (1n+n, (lf, (did, (fin, (books_more({TT}, p, ready, n, lf, did, fin, a, s, k, q, b), (i, Inr{{Inr{{Inl{{A.zero_le(n)}}}}}}))))))
    case 1n++k Inr{{z}}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : {DN('a','s','_','q','True{}')}
      (n, (lf, (did, (fin, (b, (i, Inr{{Inr{{Inr{{dry}}}}}}))))))
    case 0n z:
      (em, i) = z
      %Equal.sym(Nat, m, 0n, em) : {DN('a','s','_','q','True{}')}
      (n, (lf, (did, (fin, (b, (i, Inr{{Inl{{{{==}}}}}}))))))

def {q}_timed(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m0: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: {BK(m='m0')}, r: B.Moved, x0: Ov.Timed({OW}, h, True{{}}, a, s, m0, q, n, r)) -> {Q}Done(h, p, ready, True{{}}, r):
  match r x0:
    case B.Moved{{B.Smelt{{+a1, +s1, +m, +q1, +turn}}, +w}} z:
      (ea, z1) = z
      (es, z2) = z1
      (eq, i) = z2
      %Equal.sym(Nat, a1, a, ea) : {DN('_','s1','m','q1','True{}')}
      %Equal.sym(Nat, s1, s, es) : {DN('a','_','m','q1','True{}')}
      %Equal.sym(U32, q1, q, eq) : {DN('a','s','m','_','True{}')}
      {q}_offers({AD}, m0, b, i)
'''+''.join(f"    case B.Moved{{{c}, +w}} z:\n      Empty.absurd({Q}Done(h, p, ready, True{{}}, B.Moved{{{c.replace('+','')}, w}}), z)\n" for c in CTRL)+'\n'
    OA=f'Ov.parts_of({q}_oven(h)), Ov.tick_of({q}_oven(h)), Ov.me_of({q}_oven(h)), Ov.near_of({q}_oven(h))'
    CK1=f'{Q}Cooked(h, p, ready, B.Moved{{B.Smelt{{a, s, m, q, turn}}, w}})'
    out+=f'''def {q}_tock(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: {CK1}) -> {Q}Done(h, p, ready, True{{}}, B.dump(True{{}}, {OA}, B.Moved{{B.Smelt{{a, s, m, q, turn}}, w}})):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, ev) = x5
  {q}_timed(h, p, ready, a, s, m, q, n, lf, did, fin, b, B.dump(True{{}}, {OA}, B.Moved{{B.Smelt{{a, s, m, q, turn}}, w}}),
    Ov.dump_is({OV2}, h, True{{}}, a, s, m, q, turn, n, w, i))

def {q}_why(+h: Here, +p: Pot, +n: Nat, +m: Nat, +w: B.Work, ev: {EV()}) -> St.OneOf(M.Both({{False{{}} == False{{}} : Bool}}, T.Le(m, p_made(p))), St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven(h), w)))):
  match ev:
    case Inl{{x}}:
      Inl{{({{==}}, x)}}
    case Inr{{x}}:
      Inr{{Inr{{x}}}}

def {q}_calm(+h: Here, +p: Pot, +ready: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: {CK1}) -> {DN('a','s','m','q','False{}')}:
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, ev) = x5
  (n, (lf, (did, (fin, (b, (i, {q}_why(h, p, n, m, w, ev)))))))

def {q}_idle(+h: Here, +p: Pot, +ready: Bool, r: B.Moved, x0: {Q}Cooked(h, p, ready, r)) -> {Q}Done(h, p, ready, False{{}}, r):
  match r x0:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}} z:
      {q}_calm(h, p, ready, a, s, m, q, turn, w, z)
'''+''.join(f"    case B.Moved{{{c}, +w}} z:\n      Empty.absurd({Q}Done(h, p, ready, False{{}}, B.Moved{{{c.replace('+','')}, w}}), z)\n" for c in CTRL)+f'''
def {q}_ring(+h: Here, +p: Pot, +ready: Bool, r: B.Moved, x0: {Q}Cooked(h, p, ready, r)) -> {Q}Done(h, p, ready, True{{}}, B.dump(True{{}}, {OA}, r)):
  match r x0:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}} z:
      {q}_tock(h, p, ready, a, s, m, q, turn, w, z)
'''+''.join(f"    case B.Moved{{{c}, +w}} z:\n      Empty.absurd({Q}Done(h, p, ready, True{{}}, B.dump(True{{}}, {OA}, B.Moved{{{c.replace('+','')}, w}})), z)\n" for c in CTRL)+f'''
def {q}_tick(+h: Here, +p: Pot, +ready: Bool, fire: Bool, r: B.Moved, x0: {Q}Cooked(h, p, ready, r)) -> {Q}Done(h, p, ready, fire, B.dump(fire, {OA}, r)):
  match fire:
    case False{{}}:
      {q}_idle(h, p, ready, r, x0)
    case True{{}}:
      {q}_ring(h, p, ready, r, x0)

'''
    out+=f'''def {q}_burns(+h: Here, +ready: Bool, +fire: Bool, {VP}, +c: Cr.Craft({TT}, l, g), +w: B.Work, +i: {N}Went(h, 0n, w)) ->
    {Q}Done(h, {PVAR}, ready, fire, B.dump(fire, {OA}, B.cook(ready, x, y, k, g, u, {G}, {F}, {OA}, w))):
  {q}_tick(h, {PVAR}, ready, fire, B.cook(ready, x, y, k, g, u, {G}, {F}, {OA}, w),
    {q}_cooked(h, ready, x, y, k, g, u, l, sn, dd, c, B.cook(ready, x, y, k, g, u, {G}, {F}, {OA}, w),
      Ov.cook_is({OV2}, h, ready, x, y, k, g, {G}, {F}, u, w, i)))

'''
open('m.bend','w').write(out)
