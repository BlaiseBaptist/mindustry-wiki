GT={'l':dict(I=6,G=8,IT=0,x=A4,f='fl',kk='kl',bb='bl',LD='True{}'),'s':dict(I=7,G=9,IT=2,x=S4,f='fs',kk='ks',bb='bs',LD='False{}')}
UND='B.Under{}'; SD=lambda v: f'B.Sides{{False{{}}, False{{}}, False{{}}, {v}}}'
for c,g in GT.items():
    I,Gt,IT,x,f,bb=g['I'],g['G'],g['IT'],g['x'],g['f'],g['bb']; H=9 if Gt==8 else 8   # H: the second gate
    ff='fs' if c=='l' else 'fl'
    FROM='B.From{%dn, True{}, False{}, False{}, False{}, False{}}'%I
    lt=['Nat.is_lt(%s, 10n)'%v for v in x]
    def full(i):
        a,s='a%d'%(i+1),'s%d'%(i+1)
        if c=='l': a='1n+'+a
        else: s='1n+'+s
        return f'craft({a}, {s}, k{i+1})'
    tk=lambda i,hole: f'G.taken(G.guard({hole}, {full(i)}))'
    if c=='l':
        second=lambda r,fl: f'B.plan({UND}, False{{}}, Game.East{{}}, {tk(2,r[2])}, False{{}}, {tk(3,r[3])}, {SD(ff)})'
        first=lambda r,fl: f'B.plan({UND}, False{{}}, Game.North{{}}, {tk(1,r[1])}, B.going({second(r,fl)}), {tk(0,r[0])}, {SD(fl)})'
        far=(3,2); front=1; near_=0; HD='East'
    else:
        second=lambda r,fl: f'B.plan({UND}, False{{}}, Game.West{{}}, {tk(0,r[0])}, {tk(1,r[1])}, False{{}}, {SD(ff)})'
        first=lambda r,fl: f'B.plan({UND}, False{{}}, Game.North{{}}, {tk(3,r[3])}, {tk(2,r[2])}, B.going({second(r,fl)}), {SD(fl)})'
        far=(1,0); front=3; near_=2; HD='West'
    gave=lambda m: f'gave_{c}({m}, {za(*x,f)}, {WA})'
    GIVE=f'G.give({PK}, t, Some{{{Gt}n}}, Game.North{{}}, {FROM}, {IT}n, {W()})'
    NG,NH=('near_1()','near_2()') if Gt==8 else ('near_2()','near_1()')
    ON1=f'B.onward(Some{{{Gt}n}}, {UND}, {FROM})'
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
  +v = G.flip(Some{{{Gt}n}}, k, {SD('f')}, w)
  G.hand(2n, {PK}, t, B.target({NG}, k), G.part_at({PK}, B.target({NG}, k)), G.cell_at(G.cells_of(v), B.target({NG}, k)),
    B.heading(k, Game.North{{}}), {ON1}, {IT}n, v)

def hand2_{c}(+k: B.Pick, {ENV}, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{{{H}n}}, k, {SD('f')}, w)
  G.hand(1n, {PK}, t, B.target({NH}, k), G.part_at({PK}, B.target({NH}, k)), G.cell_at(G.cells_of(v), B.target({NH}, k)),
    B.heading(k, Game.{HD}{{}}), B.onward(Some{{{H}n}}, {UND}, {ON1}), {IT}n, v)
''')
    def case(r,fv,goal):
        R=[TF[v] for v in r]; F=TF[fv]; sub=lambda s: re.sub(r'(?<![\w.])%s(?![\w({:])'%f,F,s)
        o=[]
        def rounds(mk,idx=N4):
            idx=list(idx)
            for n,i in enumerate(idx):
                h=[None]*4
                for j in N4: h[j]=R[j] if j in idx[:n] else '_' if j==i else lt[j]
                o.append(f'      %Equal.sym(Bool, {lt[i]}, {R[i]}, e{i+1}) : {{{mk(h)} == {goal} : {MW}}}')
        w0=sub(W())
        rounds(lambda h: f'G.sent(B.going({first(h,F)}), {PK}, t, Some{{{Gt}n}}, Game.North{{}}, {FROM}, {IT}n, {w0})')
        if not any(r): return '\n'.join(o)+'\n      {==}\n'
        rounds(lambda h: f'Some{{hand1_{c}({first(h,F)}, {ENVA}, {w0}, {F})}}')
        dest,turn,two=side(c,r,fv); w1=W(Z(**{f:TF[fv!=turn]}))
        if two: rounds(lambda h: f'Some{{hand2_{c}({second(h,F)}, {ENVA}, {w1}, {ff})}}',sorted(far))
        o.append(f'      %Equal.sym(Bool, {lt[dest]}, True{{}}, e{dest+1}) : {{Some{{G.stored(G.guard(_, {full(dest)}), False{{}}, Some{{{dest}n}}, {w1})}} == {goal} : {MW}}}')
        return '\n'.join(o)+'\n      {==}\n'
    fun='lead' if c=='l' else 'sand'; nmr=lambda r: ''.join('TF'[not v] for v in r)
    EQ=lambda R: ', '.join('+e%d: {%s == %s : Bool}'%(i+1,lt[i],R[i]) for i in N4)
    for r in rooms:
        R=[TF[v] for v in r]
        s=f'''
def gate_{c}{nmr(r)}({f}: Bool, {zp(f)}, {EQ(R)}, {ENV}, {WP}) ->
    {{{GIVE} == {gave(f'{fun}_if({", ".join(R)}, Pot{{{", ".join(x)}, {f}}})')} : {MW}}}:
  match {f}:
'''
        for fv in (False,True):
            s+=f'    case {TF[fv]}:\n'+case(r,fv,gave(f'{fun}_if({", ".join(R)}, Pot{{{", ".join(x)}, {TF[fv]}}})'))
        emit(s)
    emit(f'''
def give_{c}.at(r1: Bool, r2: Bool, r3: Bool, r4: Bool, {zp()}, {EQ(['r1','r2','r3','r4'])}, {ENV}, {WP}) ->
    {{{GIVE} == {gave(f'{fun}_if(r1, r2, r3, r4, Pot{{{", ".join(x)}, {f}}})')} : {MW}}}:
  match r1 r2 r3 r4:
'''+''.join(f'''    case {' '.join(TF[v] for v in r)}:
      gate_{c}{nmr(r)}({f}, {za(f)}, e1, e2, e3, e4, {ENVA}, {WA})
''' for r in rooms)+f'''
def give_{c}(m: Maybe<&2, Pot>, {zp()}, +q: {{through({g['LD']}, Pot{{{", ".join(x)}, {f}}}) == m : Maybe<&2, Pot>}}, {ENV}, {WP}) ->
    {{{GIVE} == {gave('m')} : {MW}}}:
  %q : {{{GIVE} == {gave('_')} : {MW}}}
  give_{c}.at({', '.join(lt)}, {za()}, {{==}}, {{==}}, {{==}}, {{==}}, {ENVA}, {WA})
''')
s3=open(os.path.join(HERE,'..','three','trio_supply.py')).read()
i=s3.index('# ---- the belts themselves ----'); s3=s3[i:]
s3=s3.replace("B.From{%dn, True{}, False{}, False{}, False{}, False{}}","B.From{%dn, True{}, False{}, False{}, False{}, False{}}").replace("['x1','x2','x3','j']","['x1','x2','x3','x4','j']").replace("['+x1','+x2','+x3','+j']","['+x1','+x2','+x3','+x4','+j']")
s3=s3.replace("track({SP}, {Gt}n, False{{}})","track({SP}, True{{}}, Game.North{{}}, {Gt}n, False{{}})")
exec(s3)
