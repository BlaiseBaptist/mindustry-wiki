GT={'l':dict(I=8,G=6,IT=0,x=['a1','a2','a3'],f='fl',kk='kl',bb='bl',LD='True{}'),'s':dict(I=9,G=5,IT=2,x=['s1','s2','s3'],f='fs',kk='ks',bb='bs',LD='False{}')}
SO_='B.Sides{False{}, False{}, False{}, fs}'; SS_='B.Sides{False{}, fl, False{}, False{}}'
def setpot(kk,v): 
    xs=GT['l' if kk=='kl' else 's']; return dict(zip(xs['x']+[xs['f']],v))
OVER='B.Over{}'; SORT='B.Sort{}'
for c,g in GT.items():
    I,Gt,IT,x,f,kk,bb=g['I'],g['G'],g['IT'],g['x'],g['f'],g['kk'],g['bb']
    FROM='B.From{%dn, True{}, False{}, False{}, False{}, False{}}'%I
    lt=['Nat.is_lt(%s, 10n)'%v for v in x]
    def full(i,v=None):   # mixer i with one item more
        a,s='a%d'%(i+1),'s%d'%(i+1)
        if c=='l': a='1n+'+a
        else: s='1n+'+s
        return f'craft({a}, {s}, k{i+1})'
    tk=lambda i,hole: f'G.taken(G.guard({hole}, {full(i)}))'
    # the picks, as functions of the room in A, B and C
    def pickO(r,fl):   # at the overflow gate
        if c=='l': return f'B.plan({OVER}, False{{}}, Game.West{{}}, {tk(0,r[0])}, {tk(1,r[1])}, False{{}}, {SO_})'
        return f'B.plan({OVER}, False{{}}, Game.North{{}}, {tk(1,r[1])}, B.going({pickS(r,fl)}), {tk(0,r[0])}, B.Sides{{False{{}}, False{{}}, False{{}}, {fl}}})'
    def pickS(r,fl):   # at the sorter
        if c=='l': return f'B.plan({SORT}, False{{}}, Game.North{{}}, False{{}}, {tk(2,r[2])}, B.going({pickO(r,fl)}), B.Sides{{False{{}}, {fl}, False{{}}, False{{}}}})'
        return f'B.plan({SORT}, True{{}}, Game.East{{}}, {tk(2,r[2])}, False{{}}, False{{}}, {SS_})'
    first,second=(pickS,pickO) if c=='l' else (pickO,pickS)
    gave=lambda m: f'gave_{c}({m}, {za(*x,f)}, {WA})'
    GIVE=f'G.give({PK}, t, Some{{{Gt}n}}, Game.North{{}}, {FROM}, {IT}n, {W()})'
    G1=dict(l=('near_s()',SORT,'Some{2n}',6,'North'),s=('near_o()',OVER,'None{}',5,'North'))[c]
    G2=dict(l=('near_o()',OVER,'None{}',5,'West'),s=('near_s()',SORT,'Some{2n}',6,'East'))[c]
    sides=lambda n,v: (f'B.Sides{{False{{}}, {v}, False{{}}, False{{}}}}' if n==6 else f'B.Sides{{False{{}}, False{{}}, False{{}}, {v}}}')
    ON1=f'B.onward(Some{{{G1[3]}n}}, {G1[1]}, {FROM})'
    emit(f'''
# ---- {'Lead' if c=='l' else 'Sand'} at the gates ----

def gave_{c}(m: Maybe<&2, Pot>, {zp(*x,f)}, {WP}) -> {MW}:
  match m:
    case Some{{Pot{{{', '.join(x)}, {f}}}}}:
      Some{{{W()}}}
    case None{{}}:
      None{{}}

# What the first gate does with an item once it has picked a side, and the second one.
def hand1_{c}(+k: B.Pick, {ENV}, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{{{G1[3]}n}}, k, {sides(G1[3],'f')}, w)
  G.hand(2n, {PK}, t, B.target({G1[0]}, k), G.part_at({PK}, B.target({G1[0]}, k)), G.cell_at(G.cells_of(v), B.target({G1[0]}, k)),
    B.heading(k, Game.{G1[4]}{{}}), {ON1}, {IT}n, v)

def hand2_{c}(+k: B.Pick, {ENV}, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{{{G2[3]}n}}, k, {sides(G2[3],'f')}, w)
  G.hand(1n, {PK}, t, B.target({G2[0]}, k), G.part_at({PK}, B.target({G2[0]}, k)), G.cell_at(G.cells_of(v), B.target({G2[0]}, k)),
    B.heading(k, Game.{G2[4]}{{}}), B.onward(Some{{{G2[3]}n}}, {G2[1]}, {ON1}), {IT}n, v)
''')
    TF={True:'True{}',False:'False{}'}
    ff='fs' if c=='l' else 'fl'   # the other gate's flag, untouched
    def case(r,fv,goal):
        """the lines for one case: r room, fv the flag."""
        R=[TF[v] for v in r]; F=TF[fv]; sub=lambda s: re.sub(r'(?<![\w.])%s(?![\w({:])'%f,F,s)
        o=[]
        def rounds(mk,idx=(0,1,2)):
            for n,i in enumerate(idx):
                h=[None]*3
                for j in range(3):
                    if j in idx[:n]: h[j]=R[j]
                    elif j==i: h[j]='_'
                    else: h[j]=lt[j]
                o.append(f'      %Equal.sym(Bool, {lt[i]}, {R[i]}, e{i+1}) : {{{mk(h)} == {goal} : {MW}}}')
        w0=sub(W())
        rounds(lambda h: f'G.sent(B.going({first(h,F)}), {PK}, t, Some{{{Gt}n}}, Game.North{{}}, {FROM}, {IT}n, {w0})')
        if not any(r): return '\n'.join(o)+'\n      {==}\n'
        rounds(lambda h: f'Some{{hand1_{c}({first(h,F)}, {ENVA}, {w0}, {F})}}')
        # which way
        if c=='l':
            ok=r[0] or r[1]; both=r[2] and ok
            toC = r[2] and (not ok or not fv); nf=(not fv) if both else fv
            dest=2 if toC else (0 if r[0] else 1); second_=not toC
        else:
            if r[1]: dest,nf,second_=1,fv,False
            else:
                both=r[0] and r[2]; toA=r[0] and (not r[2] or not fv); nf=(not fv) if both else fv
                dest=0 if toA else 2; second_=not toA
        w1=W(Z(**{f:TF[nf]})); G_=lambda b: f'{{Some{{{b}}} == {goal} : {MW}}}'
        if second_: rounds(lambda h: f'Some{{hand2_{c}({second(h,F)}, {ENVA}, {w1}, {ff})}}',(0,1) if c=='l' else (2,))
        o.append(f'      %Equal.sym(Bool, {lt[dest]}, True{{}}, e{dest+1}) : {{Some{{G.stored(G.guard(_, {full(dest)}), False{{}}, Some{{{dest}n}}, {w1})}} == {goal} : {MW}}}')
        return '\n'.join(o)+'\n      {==}\n'
    fun='lead' if c=='l' else 'sand'
    for r in itertools.product((True,False),repeat=3):
        nm='gate_%s%s'%(c,''.join('TF'[not v] for v in r)); R=[TF[v] for v in r]
        s=f'''
def {nm}({f}: Bool, {zp(f)}, {', '.join('+e%d: {%s == %s : Bool}'%(i+1,lt[i],R[i]) for i in range(3))}, {ENV}, {WP}) ->
    {{{GIVE} == {gave(f'{fun}_if({", ".join(R)}, Pot{{{", ".join(x)}, {f}}})')} : {MW}}}:
  match {f}:
'''
        for fv in (False,True):
            s+=f'    case {TF[fv]}:\n'+case(r,fv,gave(f'{fun}_if({", ".join(R)}, Pot{{{", ".join(x)}, {TF[fv]}}})'))
        emit(s)
    emit(f'''
def give_{c}.at(r1: Bool, r2: Bool, r3: Bool, {zp()}, {', '.join('+e%d: {%s == r%d : Bool}'%(i+1,lt[i],i+1) for i in range(3))}, {ENV}, {WP}) ->
    {{{GIVE} == {gave(f'{fun}_if(r1, r2, r3, Pot{{{", ".join(x)}, {f}}})')} : {MW}}}:
  match r1 r2 r3:
'''+''.join(f'''    case {' '.join(TF[v] for v in r)}:
      gate_{c}{''.join('TF'[not v] for v in r)}({f}, {za(f)}, e1, e2, e3, {ENVA}, {WA})
''' for r in itertools.product((True,False),repeat=3))+f'''
def give_{c}(m: Maybe<&2, Pot>, {zp()}, +q: {{through({g['LD']}, Pot{{{", ".join(x)}, {f}}}) == m : Maybe<&2, Pot>}}, {ENV}, {WP}) ->
    {{{GIVE} == {gave('m')} : {MW}}}:
  %q : {{{GIVE} == {gave('_')} : {MW}}}
  give_{c}.at({', '.join(lt)}, {za()}, {{==}}, {{==}}, {{==}}, {ENVA}, {WA})
''')
# ---- the belts themselves ----
items={1:'+p: U32',2:'+p: U32, +q: U32',3:'+p: U32, +q: U32, +r: U32'}; itemA={1:'p',2:'p, q',3:'p, q, r'}
SP='43003360'
for c,g in GT.items():
    I,Gt,IT,x,f,kk,bb,LD_=g['I'],g['G'],g['IT'],g['x'],g['f'],g['kk'],g['bb'],g['LD']
    IT=f'{IT}n'
    LANE=f'B.Lane{{{I}n, Some{{{Gt}n}}, Game.North{{}}}}'; FROM='B.From{%dn, True{}, False{}, False{}, False{}, False{}}'%I
    GIVE=f'G.give({PK}, t, Some{{{Gt}n}}, Game.North{{}}, {FROM}, {IT}, {W()})'
    pot=lambda v: f'Pot{{{", ".join(v)}}}'; KV=pot(x+[f]); ga=lambda j: f'gave_{c}({j}, {za(*x,f)}, {WA})'
    keep=x+[f]
    MV=lambda o,**k: f'moved_{c}({o}, {za(*keep,**k)}, {WA})'
    PUT=lambda o,**k: f'put_{c}({o}, {za(*keep,bb,**k)}, {WA})'
    emit(f'''
# ---- Belt {I} ----

# After its update, before it is put back: the work still holds its old cell.
def moved_{c}(o: Out, {zp(*keep)}, {WP}) -> G.Moved:
  match o:
    case Out{{Pot{{{', '.join(keep)}}}, b, low}}:
      G.Moved{{G.Belt{{load({IT}, b), low, 0n}}, {W()}}}

def put_{c}(o: Out, {zp(*keep,bb)}, {WP}) -> St:
  match o:
    case Out{{Pot{{{', '.join(keep)}}}, b, low}}:
      St{{{Z(**{bb:'Bl{b, low, 0n}'})}, {I}n <> done, todo, sold, lost}}

def settled_{c}(o: Out, {zp(*keep)}, {WP}) -> {{G.settle({I}n, {MV('o')}) == wk({PUT('o')}) : G.Work}}:
  match o:
    case Out{{Pot{{{', '.join(keep)}}}, b, low}}:
      {{==}}
''')
    MOVE=lambda i,p,w: {1:f'G.move1({IT}, {p}, {PK}, t, {LANE}, {w})',2:f'G.move2({IT}, {p}, {IT}, q, {SP}, M.one(), {PK}, t, {LANE}, {w})',
        3:f'G.move3({IT}, {p}, {IT}, q, {IT}, r, {SP}, M.one(), {PK}, t, {LANE}, {w})'}[i]
    GO={1:lambda h: f'G.one.go({h}, {IT}, p, {W()})',2:lambda h: f'G.two.go({h}, {IT}, p, {IT}, q, {SP}, M.one(), {PK}, t, {LANE}, {W()})',
        3:lambda h: f'G.three.go({h}, {IT}, p, {IT}, q, {IT}, r, {SP}, M.one(), {PK}, t, {LANE}, {W()})'}
    SMP='Some{%s}'%pot(['x1','x2','x3','j']); SMQ='Some{%s}'%pot(['+x1','+x2','+x3','+j'])
    LDA=lambda i:'' if i==1 else LD_+', '
    for i in (1,2,3):
        nx=za(**dict(zip(keep,['x1','x2','x3','j'])))
        rec={1:'{==}',2:f'move1_{c}({nx}, {ENVA}, M.lead(q, {SP}, M.one()), {WA})',3:f'move2_{c}({nx}, {ENVA}, M.lead(q, {SP}, M.one()), r, {WA})'}[i]
        emit(f'''
def go{i}_{c}(end: Bool, m: Maybe<&2, Pot>, {zp()}, +er: {{through({LD_}, {KV}) == m : Maybe<&2, Pot>}}, {ENV}, {items[i]}, {WP}) ->
    {{{GO[i](f'G.exits(end, {PK}, t, {LANE}, {IT}, {W()})')} == {MV(f'at{i}({LDA(i)}end, m, {KV}, {itemA[i]})')} : G.Moved}}:
  match end m:
    case False{{}} v:
      {{==}}
    case True{{}} {SMQ}:
      %Equal.sym({MW}, {GIVE}, {ga(SMP)}, give_{c}({SMP}, {za()}, er, {ENVA}, {WA})) :
        {{{GO[i]('_')} == {MV(f'at{i}({LDA(i)}True{{}}, {SMP}, {KV}, {itemA[i]})')} : G.Moved}}
      {rec}
    case True{{}} None{{}}:
      %Equal.sym({MW}, {GIVE}, {ga('None{}')}, give_{c}(None{{}}, {za()}, er, {ENVA}, {WA})) :
        {{{GO[i]('_')} == {MV(f'at{i}({LDA(i)}True{{}}, None{{}}, {KV}, {itemA[i]})')} : G.Moved}}
      {{==}}

def move{i}_{c}({zp()}, {ENV}, {items[i]}, {WP}) -> {{{MOVE(i,'p',W())} == {MV(f'mv{i}({LD_}, {KV}, {itemA[i]})')} : G.Moved}}:
  go{i}_{c}(U32.is_le(M.one(), p), through({LD_}, {KV}), {za()}, {{==}}, {ENVA}, {itemA[i]}, {WA})
''')
    LDP=f'M.lead(p, {SP}, M.one())'; plus=lambda i: ', '.join('+'+v for v in itemA[i].split(', '))
    def vc(i):
        P_='Two.P%d{%s}'%(i,itemA[i]); mvd=itemA[i].replace('p',LDP,1); B_={bb:f'Bl{{{P_}, lo, n}}'}; mv=f'mv{i}({LD_}, {KV}, {mvd})'
        return f'''    case Two.P{i}{{{plus(i)}}}:
      %Equal.sym(G.Moved, {MOVE(i,LDP,W(Z(**B_)))}, {MV(mv,**B_)}, move{i}_{c}({za(**B_)}, {ENVA}, {mvd}, {WA})) :
        {{G.settle({I}n, _) == wk({PUT(mv)}) : G.Work}}
      settled_{c}({mv}, {za(*keep,**B_)}, {WA})
'''
    vs=lambda i: f'''    case Two.P{i}{{{plus(i)}}}:
      {PUT(f"mv{i}({LD_}, {KV}, {itemA[i].replace('p',LDP,1)})")}
'''
    BB={bb:'Bl{b, lo, n}'}; EB=lambda n:{bb:f'Bl{{Two.P0{{}}, M.one(), {n}}}'}
    emit(f'''
# The update of belt {I}, in short.
def turn_{c}(b: Two.Pos, +n: Nat, {zp(bb)}, {WP}) -> St:
  match b:
    case Two.P0{{}}:
      rest(Nat.is_eq(Two.nap(n), 60n), {Z(**EB('Two.nap(n)'))}, {I}n, {WA})
{vs(1)}{vs(2)}{vs(3)}
def idle_{c}(gone: Bool, +d: Nat, +lo: U32, +n: Nat, {zp(bb)}, {WP}) ->
    {{G.requeue(gone, bare(d), {I}n, {W(Z(**{bb:'Bl{Two.P0{}, lo, n}'}))}) == wk(rest(gone, {Z(**EB('d'))}, {I}n, {WA})) : G.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit{I}(b: Two.Pos, +lo: U32, +n: Nat, {zp(bb)}, {ENV}, {WP}) ->
    {{G.visit(Some{{G.Belt{{load({IT}, b), lo, n}}}}, Some{{track({SP}, {Gt}n, False{{}})}}, {PK}, t, {I}n, {W(Z(**BB))}) == wk(turn_{c}(b, n, {za(bb)}, {WA})) : G.Work}}:
  match b:
    case Two.P0{{}}:
      idle_{c}(Nat.is_eq(Two.nap(n), 60n), Two.nap(n), lo, n, {za(bb)}, {WA})
{vc(1)}{vc(2)}{vc(3)}''')
