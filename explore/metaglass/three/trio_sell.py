emit('''
# ---- The outlet belts, in short ----

# Items sold so far this tick, the belt's items and its lowest position. v: the belt's speed.
type Sold is Data:
  Sold{x: Nat, b: Two.Pos, lo: U32}

def sl1(end: Bool, x: Nat, +p: U32) -> Sold:
  match end:
    case False{}:
      Sold{x, Two.P1{p}, p}
    case True{}:
      Sold{1n+x, Two.P0{}, M.one()}

def sv1(x: Nat, +p: U32) -> Sold:
  sl1(U32.is_le(M.one(), p), x, p)

def sstay2(x: Nat, +p: U32, +q: U32) -> Sold:
  Sold{x, Two.P2{p, q}, M.lower(p, q)}

def sl2(end: Bool, +v: U32, x: Nat, +p: U32, +q: U32) -> Sold:
  match end:
    case False{}:
      sstay2(x, p, M.follow(q, p, v, M.one()))
    case True{}:
      sv1(1n+x, M.lead(q, v, M.one()))

def sv2(+v: U32, x: Nat, +p: U32, +q: U32) -> Sold:
  sl2(U32.is_le(M.one(), p), v, x, p, q)

def sstay3(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  Sold{x, Two.P3{p, q, r}, M.lower(M.lower(p, q), r)}

def sstay3q(+v: U32, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  sstay3(x, p, q, M.follow(r, q, v, M.one()))

def sl3(end: Bool, +v: U32, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  match end:
    case False{}:
      sstay3q(v, x, p, M.follow(q, p, v, M.one()), r)
    case True{}:
      sv2(v, 1n+x, M.lead(q, v, M.one()), r)

def sv3(+v: U32, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  sl3(U32.is_le(M.one(), p), v, x, p, q, r)

# One update of an outlet belt that is awake or not empty.
def sell(+v: U32, x: Nat, b: Two.Pos) -> Sold:
  match b:
    case Two.P0{}:
      Sold{x, Two.P0{}, M.one()}
    case Two.P1{+p}:
      sv1(x, M.lead(p, v, M.one()))
    case Two.P2{+p, q}:
      sv2(v, x, M.lead(p, v, M.one()), q)
    case Two.P3{+p, q, r}:
      sv3(v, x, M.lead(p, v, M.one()), q, r)
''')
W3='done, todo, lost'; W3P='+done: +List<Nat>, +todo: +List<Nat>, +lost: Bool'
for I,o,sp,to in ((3,'o1','18790482',12),(4,'o2','43003360',13)):
    LANE=f'B.Lane{{{I}n, Some{{{to}n}}, Game.North{{}}}}'
    MV=lambda v,**k: f'moved_{o}({v}, {za(**k)}, {W3})'; PUT=lambda v: f'put_{o}({v}, {za(o)}, {W3})'
    emit(f'''
# ---- Belt {I} ----

def moved_{o}(v: Sold, {zp()}, {W3P}) -> G.Moved:
  match v:
    case Sold{{x, b, low}}:
      G.Moved{{G.Belt{{load(1n, b), low, 0n}}, {W(sold='x')}}}

def put_{o}(v: Sold, {zp(o)}, {W3P}) -> St:
  match v:
    case Sold{{x, b, low}}:
      St{{{Z(**{o:'Bl{b, low, 0n}'})}, {I}n <> done, todo, x, lost}}

def settled_{o}(v: Sold, {zp()}, {W3P}) -> {{G.settle({I}n, {MV('v')}) == wk({PUT('v')}) : G.Work}}:
  match v:
    case Sold{{x, b, low}}:
      {{==}}
''')
    MVS=lambda i,p,w: {1:f'G.move1(1n, {p}, {PK}, t, {LANE}, {w})',2:f'G.move2(1n, {p}, 1n, q, {sp}, M.one(), {PK}, t, {LANE}, {w})',
       3:f'G.move3(1n, {p}, 1n, q, 1n, r, {sp}, M.one(), {PK}, t, {LANE}, {w})'}[i]
    S=lambda f,i,h,x,a: f'{f}{i}({h}{"" if i==1 else sp+", "}{x}, {a})'
    for i in (1,2,3):
        ex=f'G.exits(end, {PK}, t, {LANE}, 1n, {W()})'
        GO={1:f'G.one.go({ex}, 1n, p, {W()})',2:f'G.two.go({ex}, 1n, p, 1n, q, {sp}, M.one(), {PK}, t, {LANE}, {W()})',
            3:f'G.three.go({ex}, 1n, p, 1n, q, 1n, r, {sp}, M.one(), {PK}, t, {LANE}, {W()})'}[i]
        recur={1:'{==}',2:f'move1_{o}({za()}, {ENVA}, M.lead(q, {sp}, M.one()), done, todo, 1n+sold, lost)',
               3:f'move2_{o}({za()}, {ENVA}, M.lead(q, {sp}, M.one()), r, done, todo, 1n+sold, lost)'}[i]
        emit(f'''
def go{i}_{o}(end: Bool, {zp()}, {ENV}, {items[i]}, {WP}) -> {{{GO} == {MV(S('sl',i,'end, ','sold',itemA[i]))} : G.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      {recur}

def move{i}_{o}({zp()}, {ENV}, {items[i]}, {WP}) -> {{{MVS(i,'p',W())} == {MV(S('sv',i,'','sold',itemA[i]))} : G.Moved}}:
  go{i}_{o}(U32.is_le(M.one(), p), {za()}, {ENVA}, {itemA[i]}, {WA})
''')
    LDP=f'M.lead(p, {sp}, M.one())'
    def vc(i):
        P_='Two.P%d{%s}'%(i,itemA[i]); mvd=itemA[i].replace('p',LDP,1); B_={o:f'Bl{{{P_}, lo, n}}'}; mv=S('sv',i,'','sold',mvd)
        return f'''    case Two.P{i}{{{plus(i)}}}:
      %Equal.sym(G.Moved, {MVS(i,LDP,W(Z(**B_)))}, {MV(mv,**B_)}, move{i}_{o}({za(**B_)}, {ENVA}, {mvd}, {WA})) :
        {{G.settle({I}n, _) == wk({PUT(mv)}) : G.Work}}
      settled_{o}({mv}, {za(**B_)}, {W3})
'''
    vs=lambda i: f'''    case Two.P{i}{{{plus(i)}}}:
      {PUT(S('sv',i,'','sold',itemA[i].replace('p',LDP,1)))}
'''
    EB=lambda n,l='M.one()':{o:f'Bl{{Two.P0{{}}, {l}, {n}}}'}
    emit(f'''
def turn_{o}(b: Two.Pos, +n: Nat, {zp(o)}, {WP}) -> St:
  match b:
    case Two.P0{{}}:
      rest(Nat.is_eq(Two.nap(n), 60n), {Z(**EB('Two.nap(n)'))}, {I}n, {WA})
{vs(1)}{vs(2)}{vs(3)}
def idle_{o}(gone: Bool, +d: Nat, +lo: U32, +n: Nat, {zp(o)}, {WP}) ->
    {{G.requeue(gone, bare(d), {I}n, {W(Z(**EB('n','lo')))}) == wk(rest(gone, {Z(**EB('d'))}, {I}n, {WA})) : G.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit{I}(b: Two.Pos, +lo: U32, +n: Nat, {zp(o)}, {ENV}, {WP}) ->
    {{G.visit(Some{{G.Belt{{load(1n, b), lo, n}}}}, Some{{track({sp}, {to}n, False{{}})}}, {PK}, t, {I}n, {W(Z(**{o:'Bl{b, lo, n}'}))}) == wk(turn_{o}(b, n, {za(o)}, {WA})) : G.Work}}:
  match b:
    case Two.P0{{}}:
      idle_{o}(Nat.is_eq(Two.nap(n), 60n), Two.nap(n), lo, n, {za(o)}, {WA})
{vc(1)}{vc(2)}{vc(3)}''')
emit('# ---- The two empty belts, the gates, the node and the sinks ----')
for i,fr in ((10,8),(11,9)):
    emit(f'''
def turn{i}({zp()}, {WP}) -> St:
  rest(Nat.is_eq(Two.nap(n{i}), 60n), {Z(**{'n%d'%i:'Two.nap(n%d)'%i})}, {i}n, {WA})

def idle{i}(gone: Bool, +d: Nat, {zp()}, {WP}) ->
    {{G.requeue(gone, bare(d), {i}n, {W()}) == wk(rest(gone, {Z(**{'n%d'%i:'d'})}, {i}n, {WA})) : G.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit{i}({zp()}, {ENV}, {WP}) ->
    {{G.visit(Some{{bare(n{i})}}, Some{{track(18790482, {fr}n, True{{}})}}, {PK}, t, {i}n, {W()}) == wk(turn{i}({za()}, {WA})) : G.Work}}:
  idle{i}(Nat.is_eq(Two.nap(n{i}), 60n), Two.nap(n{i}), {za()}, {WA})
''')
STILL={5:('flip_o(fs)','G.Gate{B.Over{}, None{}, near_o()}'),6:('flip_s(fl)','G.Gate{B.Sort{}, Some{2n}, near_s()}'),7:('G.Still{}','G.Fixed{}'),12:('G.Still{}','G.Sink{1n}'),13:('G.Still{}','G.Sink{1n}')}
for i,(c,p) in STILL.items():
    emit(f'''
def visit{i}({zp()}, {ENV}, {WP}) ->
    {{G.visit(Some{{{c}}}, Some{{{p}}}, {PK}, t, {i}n, {W()}) == wk(St{{{Z()}, {i}n <> done, todo, sold, lost}}) : G.Work}}:
  {{==}}
''')
emit(f'''
# An index past the last block: the update loop is lost.
def visit14(+i: Nat, {zp()}, {ENV}, {WP}) ->
    {{G.visit(None{{}}, None{{}}, {PK}, t, (14n+i), {W()}) == wk(St{{{Z()}, (14n+i) <> done, todo, sold, True{{}}}}) : G.Work}}:
  {{==}}
''')
