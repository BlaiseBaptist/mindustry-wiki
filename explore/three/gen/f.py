from lib import *
ZZ='h_z(h)'
out='''
# ---- A visit to an inlet's belt ----

'''+rec('Here','h_',[('e','Env'),('z','Z'),('rest','+List<Nat>')]).replace('type Here',"# A visit: the print before it, and what is left to visit then.\ntype Here",1)+'''def yes_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == True{} : Bool}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(h))

def ten_more(+x: Nat, +h: {Nat.is_lt(x, 10n) == True{} : Bool}) -> T.Le(1n+x, 10n):
  A.succ_le_of_lt(x, 10n, h)

'''
VAL='('+', ('.join(['Unit{}']*15)+', Unit{}'+')'*15
def gen(I,Low,k,front,strip,doors,setp):
    """I item, Low 'coal'/'sand'"""
    N=Low.capitalize()
    o=f'''def {Low}_to(+p: Pot, +x: Nat) -> Pot:
  Pot{{{'x' if Low=='coal' else 'p_coal(p)'}, {'x' if Low=='sand' else 'p_sand(p)'}, p_made(p), p_prog(p), p_turn(p), p_left(p), p_seen(p), p_did(p)}}

def {Low}_all(+z: Z) -> Nat:
  items(p_{Low}(z_a(z)), p_{Low}(z_b(z)), p_{Low}(z_c(z)), Dr.many(s_due(z_{Low}(z))))

def {Low}_board(+h: Here, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> +List<B.Cell>:
  board({Low}_to(z_a({ZZ}), x), {Low}_to(z_b({ZZ}), y), {Low}_to(z_c({ZZ}), u), g1, g2, g7, z_coal({ZZ}), z_sand({ZZ}), z_out({ZZ}), z_side({ZZ}), z_n11({ZZ}), z_n12({ZZ}))

def {Low}_work(+h: Here, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{{{Low}_board(h, x, y, u, g1, g2, g7), z_done({ZZ}), h_rest(h), z_sold({ZZ}), False{{}}, False{{}}}}

# n of the belt's items are still on it, the others are in the smelters.
'''
    o+=bundle(f'{N}Sum','+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat','h, n, x, y, u',[('a','T.Le(x, 10n)'),('b','T.Le(y, 10n)'),('c','T.Le(u, 10n)'),('up',f'T.Le({Low}_all({ZZ}), items(x, y, u, n))'),('down',f'T.Le(items(x, y, u, n), {Low}_all({ZZ}))')])
    vs=[('x','Nat'),('y','Nat'),('u','Nat'),('g1','B.Sides'),('g2','B.Sides'),('g7','B.Sides')]
    o+=f'''def {N}Out(+h: Here, +n: Nat, +w: B.Work) -> Data:
  {sigma(vs,'M.Both({w == %s_work(h, x, y, u, g1, g2, g7) : B.Work}, %sSum(h, n, x, y, u))'%(Low,N))}

def {Low}_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{{plan(h_e(y)), e_k(h_e(y)), {k}n, Some{{{front}n}}, Game.North{{}}, M.{I}{{}}}}

'''
    PA='+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: %sSum(h, 1n+n, x, y, u)'%N
    AA='h, n, x, y, u, g1, g2, g7, s'
    S6='h, 1n+n, x, y, u, s'
    for q,var,idx in (('a','x',0),('b','y',4),('c','u',3)):
        P=f'{Low}_to(z_{q}({ZZ}), {var})'
        P1=f'{Low}_to(z_{q}({ZZ}), 1n+{var})'
        nv=', '.join('1n+'+v if v==var else v for v in 'xyu')
        cell=f'smelt({P1})'
        lims=[f'{N.lower()}sum_{p}({S6})' if p!=q else f'ten_more({var}, e)' for p in 'abc']
        X=dict(x='x',y='y',u='u',X=f'p_{Low}(z_a({ZZ}))',Y=f'p_{Low}(z_b({ZZ}))',U=f'p_{Low}(z_c({ZZ}))',N=f'Dr.many(s_due(z_{Low}({ZZ})))')
        new='+'.join(f'(1+{v})' if v==var else v for v in 'xyu')+'+n'
        lims+=[L(f'X+Y+U+N <= {new}',[('X+Y+U+N <= x+y+u+(1+n)',f'{N.lower()}sum_up({S6})')],X), L(f'{new} <= X+Y+U+N',[('x+y+u+(1+n) <= X+Y+U+N',f'{N.lower()}sum_down({S6})')],X)]
        o+=f'''def {Low}_in_{q}({PA}, +tk: {{B.taken(B.guard(Nat.is_lt({var}, 10n), {cell})) == True{{}} : Bool}}) ->
    {N}Out(h, n, B.stored(B.guard(Nat.is_lt({var}, 10n), {cell}), False{{}}, Some{{{idx}n}}, {Low}_work(h, x, y, u, g1, g2, g7))):
  +e = {{yes_room(Nat.is_lt({var}, 10n), {cell}, tk) : {{Nat.is_lt({var}, 10n) == True{{}} : Bool}}}}
  %Equal.sym(Bool, Nat.is_lt({var}, 10n), True{{}}, e) : {N}Out(h, n, B.stored(B.guard(_, {cell}), False{{}}, Some{{{idx}n}}, {Low}_work(h, x, y, u, g1, g2, g7)))
  ({', ('.join(nv.split(', ')+['g1','g2','g7'])}, ({{==}}, {tup(lims)}){')'*6}

'''
    DO=f'Mo.outs(3n, plan(h_e(h)), Some{{{front}n}}, B.part_at(plan(h_e(h)), Some{{{front}n}}), Game.North{{}}, B.From{{{k}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}, M.{I}{{}})'
    G=lambda w: f'{N}Out(h, n, Mo.land({w}, M.{I}{{}}, e_k(h_e(h)), {Low}_work(h, x, y, u, g1, g2, g7)))'
    TK=lambda w: f'{{Mo.takes({Low}_board(h, x, y, u, i1, i2, i7), M.{I}{{}}, {w}) == True{{}} : Bool}}'
    o+=f'''def {Low}_door({PA}, +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, {DO})) ->
    {TK('d')} -> {G('d')}:
  match i:
'''
    pre=''
    for m,dd in enumerate(doors):
        pat='Inl{q}'
        for _ in range(m): pat=f'Inr{{{pat}}}'
        body=f'(tk => {Low}_in_{dd}({AA}, tk))' if dd else f'(tk => Empty.absurd({N}Out(h, n, B.lose({Low}_work(h, x, y, u, g1, g2, g7))), A.false_true(tk)))'
        o+=f'''    case {pat}:
      %q : {TK('_')} -> {G('_')}
      {body}
'''
    pat='q'
    for _ in doors: pat=f'Inr{{{pat}}}'
    o+=f'''    case {pat}:
      Empty.absurd({TK('d')} -> {G('d')}, q)

def {Low}_landed({PA}, +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.{I}{{}}, {DO}, {Low}_work(h, x, y, u, g1, g2, g7), v)) -> {N}Out(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  {Low}_turned({AA}, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), {Low}_to(z_a({ZZ}), x), {Low}_to(z_b({ZZ}), y), {Low}_to(z_c({ZZ}), u), g1, g2, g7, z_coal({ZZ}), z_sand({ZZ}), z_out({ZZ}), z_side({ZZ}), z_n11({ZZ}), z_n12({ZZ}), ds, fl), i, tk, end)

'''
    turned=f'''def {Low}_turned({PA}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  f: Turned({Low}_to(z_a({ZZ}), x), {Low}_to(z_b({ZZ}), y), {Low}_to(z_c({ZZ}), u), g1, g2, g7, z_coal({ZZ}), z_sand({ZZ}), z_out({ZZ}), z_side({ZZ}), z_n11({ZZ}), z_n12({ZZ}), ds),
  i: Mo.In(d, {DO}), tk: {TK('d').replace('i1, i2, i7','g1, g2, g7')}, end: {{v == Mo.land(d, M.{I}{{}}, e_k(h_e(h)), Mo.recell({Low}_work(h, x, y, u, g1, g2, g7), ds)) : B.Work}}) -> {N}Out(h, n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.{I}{{}}, e_k(h_e(h)), Mo.recell({Low}_work(h, x, y, u, g1, g2, g7), ds)), end) : {N}Out(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, {Low}_board(h, x, y, u, j1, j2, j7), eq) : {N}Out(h, n, Mo.land(d, M.{I}{{}}, e_k(h_e(h)), Mo.recell({Low}_work(h, x, y, u, g1, g2, g7), _)))
  {Low}_door(h, n, x, y, u, j1, j2, j7, s, g1, g2, g7, d, i, tk)

'''
    o=o.replace(f'def {Low}_landed(',turned+f'def {Low}_landed(')
    un=''; cur='i'
    for m,(v,_) in enumerate(vs):
        nx=f'r{m}'; un+=f'  (+{v}, {nx}) = {cur}\n'; cur=nx
    un+=f'  (eq0, s0) = {cur}\n  +eq = eq0\n  +s = s0\n'
    W=f'{Low}_work(h, x, y, u, g1, g2, g7)'
    o+=f'''def {Low}_valves(+h: Here, +n: Nat, +w: B.Work, +i: {N}Out(h, n, w)) -> Mo.Valves(Dr.parts_of({Low}_site(h)), B.cells_of(w)):
{un}  %Equal.sym(B.Work, w, {W}, eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  {VAL}

def {Low}_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: {N}Out(h, 1n+n, w), l: Dr.Passes({Low}_site(h), w, v)) -> {N}Out(h, n, v):
{un}  {Low}_landed(h, n, x, y, u, g1, g2, g7, s, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.{I}{{}}, {DO}, _, v)
      l))

'''
    return o
out+=gen('Coal','coal',8,1,'z_coal',['b','c',None,'b','a'],0)
out+=gen('Sand','sand',9,2,'z_sand',['b','c','a','b',None],0)
open('f.bend','w').write(out)
