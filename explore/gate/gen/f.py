from lib import *
from board import bd,VAL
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
def gen(I,Low,k,WAY,doors,front=3):
    """I item, Low 'coal'/'sand'"""
    N=Low.capitalize()
    o=f'''def {Low}_to(+p: Pot, +x: Nat) -> Pot:
  Pot{{{'x' if Low=='coal' else 'p_coal(p)'}, {'x' if Low=='sand' else 'p_sand(p)'}, p_made(p), p_prog(p), p_turn(p), p_left(p), p_seen(p), p_did(p)}}

def {Low}_all(+z: Z) -> Nat:
  items(p_{Low}(z_a(z)), p_{Low}(z_b(z)), Dr.many(s_due(z_{Low}(z))))

def {Low}_board(+h: Here, +x: Nat, +y: Nat, +g: B.Sides) -> +List<B.Cell>:
  board({bd(ZZ,a=f'{Low}_to(z_a({ZZ}), x)',b=f'{Low}_to(z_b({ZZ}), y)',f='g')})

def {Low}_work(+h: Here, +x: Nat, +y: Nat, +g: B.Sides) -> B.Work:
  B.Work{{{Low}_board(h, x, y, g), z_done({ZZ}), h_rest(h), z_sold({ZZ}), False{{}}, False{{}}}}

# n of the belt's items are still on it, the others are in the smelters.
'''
    o+=bundle(f'{N}Sum','+h: Here, +n: Nat, +x: Nat, +y: Nat','h, n, x, y',[('a','T.Le(x, 10n)'),('b','T.Le(y, 10n)'),('up',f'T.Le({Low}_all({ZZ}), items(x, y, n))'),('down',f'T.Le(items(x, y, n), {Low}_all({ZZ}))')])
    vs=[('x','Nat'),('y','Nat'),('g','B.Sides')]
    o+=f'''def {N}Out(+h: Here, +n: Nat, +w: B.Work) -> Data:
  {sigma(vs,'M.Both({w == %s_work(h, x, y, g) : B.Work}, %sSum(h, n, x, y))'%(Low,N))}

def {Low}_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{{plan(h_e(y)), e_k(h_e(y)), {k}n, Some{{{front}n}}, Game.{WAY}{{}}, M.{I}{{}}}}

'''
    PA='+h: Here, +n: Nat, +x: Nat, +y: Nat, +g: B.Sides, +s: %sSum(h, 1n+n, x, y)'%N
    AA='h, n, x, y, g, s'
    S6='h, 1n+n, x, y, s'
    for q,var,idx in (('a','x',0),('b','y',1)):
        P=f'{Low}_to(z_{q}({ZZ}), {var})'
        P1=f'{Low}_to(z_{q}({ZZ}), 1n+{var})'
        nv=', '.join('1n+'+v if v==var else v for v in 'xy')
        cell=f'smelt({P1})'
        lims=[f'{N.lower()}sum_{p}({S6})' if p!=q else f'ten_more({var}, e)' for p in 'ab']
        X=dict(x='x',y='y',X=f'p_{Low}(z_a({ZZ}))',Y=f'p_{Low}(z_b({ZZ}))',N=f'Dr.many(s_due(z_{Low}({ZZ})))')
        new='+'.join(f'(1+{v})' if v==var else v for v in 'xy')+'+n'
        lims+=[L(f'X+Y+N <= {new}',[('X+Y+N <= x+y+(1+n)',f'{N.lower()}sum_up({S6})')],X), L(f'{new} <= X+Y+N',[('x+y+(1+n) <= X+Y+N',f'{N.lower()}sum_down({S6})')],X)]
        o+=f'''def {Low}_in_{q}({PA}, +tk: {{B.taken(B.guard(Nat.is_lt({var}, 10n), {cell})) == True{{}} : Bool}}) ->
    {N}Out(h, n, B.stored(B.guard(Nat.is_lt({var}, 10n), {cell}), False{{}}, Some{{{idx}n}}, {Low}_work(h, x, y, g))):
  +e = {{yes_room(Nat.is_lt({var}, 10n), {cell}, tk) : {{Nat.is_lt({var}, 10n) == True{{}} : Bool}}}}
  %Equal.sym(Bool, Nat.is_lt({var}, 10n), True{{}}, e) : {N}Out(h, n, B.stored(B.guard(_, {cell}), False{{}}, Some{{{idx}n}}, {Low}_work(h, x, y, g)))
  ({', ('.join(nv.split(', ')+['g'])}, ({{==}}, {tup(lims)}){')'*3}

'''
    DO=f'Mo.outs(3n, plan(h_e(h)), Some{{{front}n}}, B.part_at(plan(h_e(h)), Some{{{front}n}}), Game.{WAY}{{}}, B.From{{{k}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}, M.{I}{{}})'
    G=lambda w: f'{N}Out(h, n, Mo.land({w}, M.{I}{{}}, e_k(h_e(h)), {Low}_work(h, x, y, g)))'
    TK=lambda w: f'{{Mo.takes({Low}_board(h, x, y, i1), M.{I}{{}}, {w}) == True{{}} : Bool}}'
    o+=f'''def {Low}_door({PA}, +i1: B.Sides, +d: Mo.Door, i: Mo.In(d, {DO})) ->
    {TK('d')} -> {G('d')}:
  match i:
'''
    pre=''
    for m,dd in enumerate(doors):
        pat='Inl{q}'
        for _ in range(m): pat=f'Inr{{{pat}}}'
        body=f'(tk => {Low}_in_{dd}({AA}, tk))' if dd else f'(tk => Empty.absurd({N}Out(h, n, B.lose({Low}_work(h, x, y, g))), A.false_true(tk)))'
        o+=f'''    case {pat}:
      %q : {TK('_')} -> {G('_')}
      {body}
'''
    pat='q'
    for _ in doors: pat=f'Inr{{{pat}}}'
    o+=f'''    case {pat}:
      Empty.absurd({TK('d')} -> {G('d')}, q)

def {Low}_landed({PA}, +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.{I}{{}}, {DO}, {Low}_work(h, x, y, g), v)) -> {N}Out(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  {Low}_turned({AA}, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), {bd(ZZ,a=f'{Low}_to(z_a({ZZ}), x)',b=f'{Low}_to(z_b({ZZ}), y)',f='g')}, ds, fl), i, tk, end)

'''
    turned=f'''def {Low}_turned({PA}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  f: Turned({bd(ZZ,a=f'{Low}_to(z_a({ZZ}), x)',b=f'{Low}_to(z_b({ZZ}), y)',f='g')}, ds),
  i: Mo.In(d, {DO}), tk: {TK('d').replace('i1','g')}, end: {{v == Mo.land(d, M.{I}{{}}, e_k(h_e(h)), Mo.recell({Low}_work(h, x, y, g), ds)) : B.Work}}) -> {N}Out(h, n, v):
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.{I}{{}}, e_k(h_e(h)), Mo.recell({Low}_work(h, x, y, g), ds)), end) : {N}Out(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, {Low}_board(h, x, y, j1), eq) : {N}Out(h, n, Mo.land(d, M.{I}{{}}, e_k(h_e(h)), Mo.recell({Low}_work(h, x, y, g), _)))
  {Low}_door(h, n, x, y, j1, s, g, d, i, tk)

'''
    o=o.replace(f'def {Low}_landed(',turned+f'def {Low}_landed(')
    un=''; cur='i'
    for m,(v,_) in enumerate(vs):
        nx=f'r{m}'; un+=f'  (+{v}, {nx}) = {cur}\n'; cur=nx
    un+=f'  (eq0, s0) = {cur}\n  +eq = eq0\n  +s = s0\n'
    W=f'{Low}_work(h, x, y, g)'
    o+=f'''def {Low}_valves(+h: Here, +n: Nat, +w: B.Work, +i: {N}Out(h, n, w)) -> Mo.Valves(Dr.parts_of({Low}_site(h)), B.cells_of(w)):
{un}  %Equal.sym(B.Work, w, {W}, eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  {VAL}

def {Low}_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: {N}Out(h, 1n+n, w), l: Dr.Passes({Low}_site(h), w, v)) -> {N}Out(h, n, v):
{un}  {Low}_landed(h, n, x, y, g, s, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.{I}{{}}, {DO}, _, v)
      l))

'''
    return o
out+=gen('Coal','coal',6,'West',['a','b',None])
out+=gen('Sand','sand',2,'North',['b',None,'a'])
if __name__=='__main__': open('f.bend','w').write(out)
