#!/usr/bin/env python3
"""Writes model/KilnFourOrder.bend: the update order of the 6x4 with four kilns, counted. Every kiln has one turn in a
tick, a belt has one or is asleep and empty, and the loop's fuel lasts. After ../three/count.py."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write, M
src=open(M('TwoRuns')).read(); blocks={}
for p in re.split(r'\n(?=(?:# |def |type |law ))',src):
    m=re.match(r'def ([\w.]+)',p)
    if m: blocks[m.group(1)]=p.rstrip()
KI=(0,1,2,3); BE=(4,5,6,7); BAD,ONE=15,16; ALL=KI+BE+(BAD,ONE); FUEL='60n'
AB=', '.join(f'+b{k}: Pos, +n{k}: Nat' for k in BE); AA=', '.join(f'b{k}, n{k}' for k in BE)
def args(**kw): return ', '.join(f"{kw.get('b%d'%k,'b%d'%k)}, {kw.get('n%d'%k,'n%d'%k)}" for k in BE)
LEN=lambda x,y: f'T.Le(Nat.add({x(ONE)}, {y(ONE)}), Nat.add(10n, Nat.add(Nat.add({x(4)}, {y(4)}), Nat.add(Nat.add({x(5)}, {y(5)}), Nat.add(Nat.add({x(6)}, {y(6)}), Nat.add({x(7)}, {y(7)}))))))'
LEFT=lambda r,u,x: f'T.Le(Nat.add({r}, Nat.add({x(ONE)}, Nat.add({x(0)}, Nat.add({x(1)}, Nat.add({x(2)}, {x(3)}))))), {u})'
def comp(c,r,u,x,y,ba=None):
    b=ba or {}
    if c in KI: return f'Same(Nat.add({x(c)}, {y(c)}), 1n)'
    if c in BE: return f"Slot({b.get('b%d'%c,'b%d'%c)}, {b.get('n%d'%c,'n%d'%c)}, {x(c)}, {y(c)})"
    if c==BAD: return f'T.Le(Nat.add({x(BAD)}, {y(BAD)}), 0n)'
    if c=='len': return LEN(x,y)
    return LEFT(r,u,x)
CS=list(KI+BE)+[BAD,'len','left']
def nest(xs): return xs[0] if len(xs)==1 else f'M.Both({xs[0]}, {nest(xs[1:])})'
def tup(xs): return xs[0] if len(xs)==1 else f'({xs[0]}, {tup(xs[1:])})'
def split(ind='  ',h='h'):
    r='';cur=h
    for i,c in enumerate(CS[:-2]): r+=f'{ind}(+h{c}, +r{i}) = {cur}\n'; cur=f'r{i}'
    return r+f'{ind}(+hlen, +hleft) = {cur}\n'
tt=lambda l: (lambda k: f'total({k}n, {l})')
o=[]; P=o.append
P('''
# ---- The update order, counted ----

# What an entry i counts: k below 15, that it is k; 15, that it is none of the print's; 16, one.
def wt(k: Nat, +i: Nat) -> Nat:
  match k:
    case 15n:
      M.ones(Nat.is_lt(14n, i))
    case 16n:
      1n
    case +k:
      M.ones(Nat.is_eq(i, k))
''')
for n in ('total','total_rev','total_go','total_swap','total_end'): P(blocks[n])
P(f'''
# Every kiln has its turn once in a tick, and a belt too unless it sleeps. r spare visits, u left.
def Ord(+r: Nat, +u: Nat, {AB}, +done: +List<Nat>, +todo: +List<Nat>) -> Data:
  {nest([comp(c,'r','u',tt('todo'),tt('done')) for c in CS])}
''')
HD=lambda n,i,extra='',r='0n',res=None,b=None: (f"def {n}(+u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>{extra}, +h: Ord(0n, 1n+u, {AA}, done, {i}n <> rs)) -> {res}:\n"+split())
# one entry's turn: it goes from todo to done
def lin(goal,hyps,x,y,used):
    """goal and hyps in letters Xk, Yk"""
    v=[]
    for k in ALL:
        for p,f in (('X',x),('Y',y)):
            if re.search(rf'\b{p}{k}\b',goal+' '.join(hyps)): v.append(f'{p}{k}: {f(k)}')
    if re.search(r'\bU\b',goal+' '.join(hyps)): v.append('U: u')
    return '@lin{'+' ;; '.join([goal]+v+[f'{a} := {b}' for a,b in zip(hyps,used)])+'}@'
def LX(dx={},dy={}):
    p=lambda k: f"({dx.get(k,f'X{k}')} + {dy.get(k,f'Y{k}')})"
    return f"{p(16)} <= 10 + ({p(4)} + ({p(5)} + ({p(6)} + {p(7)})))"
def LF(r,u,dx={}): g=lambda k: dx.get(k,f'X{k}'); return f"{r} + ({g(16)} + ({g(0)} + ({g(1)} + ({g(2)} + {g(3)})))) <= {u}"
for i in list(range(15)):
    X,Y=tt('rs'),tt('done'); one=lambda k: {16:f'(1 + {k}16)',**({i:f'(1 + {k}{i})'} if i in KI+BE else {})}
    ll=lin(LX({},one('Y')),[LX(one('X'),{})],X,Y,['hlen'])
    lf=lin(LF('1' if i in KI else '0','U'),[LF('0','(1 + U)',one('X'))],X,Y,['hleft'])
    c={c:f'h{c}' for c in CS}; c['len']=ll; c['left']=lf; r='0n'; b={}; ex=''
    if i in KI: c[i]=f'turn_one({X(i)}, {Y(i)}, h{i})'; r='1n'
    if i in BE: c[i]=f'slot_turn(b{i}, n{i}, {X(i)}, {Y(i)}, bx, nx, ok, h{i})'; b={f'b{i}':'bx',f'n{i}':'nx'}; ex=', +bx: Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n))'
    P(HD(f'ord_turn{i}',i,ex,res=f'Ord({r}, u, {args(**b)}, {i}n <> done, rs)')+'  '+tup([c[x] for x in CS]))
# falls asleep: leaves the order, and the last entry of the rest comes next
P(f'''
def ord_swap(+r: Nat, +u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, {AA}, done, rs)) -> Ord(r, u, {AA}, done, M.swap(rs)):
{split()}  {tup([f'swap_{c}(r, u, {AA}, done, rs, h{c})' for c in CS])}
''')
def moved(name,bef,aft,eq,used,y=tt('done'),ba=lambda c:'h'):
    """per part of Ord: rewrite each total({k}, bef) it holds to total({k}, aft)"""
    for c in CS:
        ks=[c] if c in KI+BE+(BAD,) else ([16,4,5,6,7] if c=='len' else [16,0,1,2,3])
        t=f"\ndef {name}_{c}(+r: Nat, +u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>, +h: {comp(c,'r','u',bef,y)}) -> {comp(c,'r','u',aft,y)}:\n"
        for j,k in enumerate(ks):
            x=lambda q,j=j,k=k: '_' if q==k else (bef(q) if q in ks[:j] else aft(q))
            t+=f"  {eq(k)} : {comp(c,'r','u',x,y)}\n"
        P(t+'  h')
moved('swap',tt('rs'),tt('M.swap(rs)'),lambda k: f'%total_swap({k}n, rs)',None)
for i in BE+(11,12):
    X,Y=tt('rs'),tt('done'); one=lambda k: {16:f'(1 + {k}16)',**({i:f'(1 + {k}{i})'} if i in BE else {})}
    c={c:f'h{c}' for c in CS}; b={}; ex=''
    c['len']=lin(LX(),[LX(one('X'),{})],X,Y,['hlen']) if i not in BE else None
    c['left']=lin(LF('0','U'),[LF('0','(1 + U)',one('X'))],X,Y,['hleft'])
    if i in BE:
        c[i]=f'slot_sleep(b{i}, n{i}, {X(i)}, {Y(i)}, nx, ok, h{i})'; b={f'b{i}':'P0{}',f'n{i}':'nx'}; ex=', +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n))'
        c['len']=lin(LX(),[LX(one('X'),{})],X,Y,['hlen'])
    P(HD(f'ord_sleep{i}',i,ex,res=f'Ord(0n, u, {args(**b)}, done, M.swap(rs))')+f'  ord_swap(0n, u, {args(**b)}, done, rs, {tup([c[x] for x in CS])})')
# an entry that has its turn had none before
for i in KI+BE:
    f=(f'first_one({tt("rs")(i)}, {tt("done")(i)}, h{i})' if i in KI else f'first_turn(b{i}, n{i}, {tt("rs")(i)}, {tt("done")(i)}, h{i})')
    P(HD(f'ord_first{i}',i,res=f'T.Le(total({i}n, done), 0n)')+f'  {f}')
    P(f"def ord_low{i}(+r: Nat, +u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, {AA}, done, rs)) -> T.Le(total({i}n, done), 1n):\n"+split()+
      (f'  @lin{{Y <= 1 ;; X: total({i}n, rs) ;; Y: total({i}n, done) ;; X + Y <= 1 := same_l(Nat.add(total({i}n, rs), total({i}n, done)), 1n, h{i})}}@' if i in KI else f'  slot_low(b{i}, n{i}, total({i}n, rs), total({i}n, done), h{i})'))
P(f"def ord_none(+u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>, +j: Nat, +h: Ord(0n, u, {AA}, done, (15n+j) <> rs)) -> Empty:\n"+split()+'  M.clash(h15)')
# A belt gets an item: it wakes if it slept.
for i in BE:
    X,Y=tt('rs'),tt('done'); W=f'{i}n'
    moved(f'end{i}',lambda k,i=i: f'Nat.add(wt({k}n, {i}n), total({k}n, rs))',lambda k,i=i: f'total({k}n, List.append(&2, Nat, rs, [{i}n]))',lambda k,i=i: f'%total_end({k}n, rs, {i}n)',None)
    b={f'b{i}':'bx',f'n{i}':'0n'}; one={16:'(1 + X16)',i:f'(1 + X{i})'}
    c={c:f'h{c}' for c in CS}; c[i]=f'slot_wake(True{{}}, b{i}, n{i}, {X(i)}, {Y(i)}, bx, e, h{i})'
    c['len']=lin(LX(one,{}),[LX()],X,Y,['hlen']); c['left']=lin(LF('0','U',one),[LF('1','U')],X,Y,['hleft'])
    c0=dict(c); c0.update(len='hlen',left=lin(LF('0','U'),[LF('1','U')],X,Y,['hleft'])); c0[i]=f'slot_wake(False{{}}, b{i}, n{i}, {X(i)}, {Y(i)}, bx, e, h{i})'
    P(f"\ndef ord_wake{i}(b: Bool, +u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>, +bx: Pos, +e: {{Nat.is_eq(n{i}, 60n) == b : Bool}}, +h: Ord(1n, u, {AA}, done, rs)) -> Ord(0n, u, {args(**b)}, done, M.wake(b, {i}n, rs)):\n  match b:\n    case True{{}}:\n"
      +split('      ')+'      '+tup([f'end{i}_{x}(0n, u, {args(**b)}, done, rs, {c[x]})' for x in CS])+'\n    case False{}:\n'+split('      ')+'      '+tup([c0[x] for x in CS]))
P(f'''
def ord_calm(+u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(1n, u, {AA}, done, rs)) -> Ord(0n, u, {AA}, done, rs):
{split()}  {tup([f'h{c}' for c in CS[:-1]]+[lin(LF('0','U'),[LF('1','U')],tt('rs'),tt('done'),['hleft'])])}

# What a kiln's update did to its outlet belt k in the order: nothing, or an item came and a sleeping belt woke.
def Woken(+k: Nat, +b: Pos, +no: Nat, +todo: +List<Nat>, +b1: Pos, +no1: Nat, +todo1: +List<Nat>) -> Data:
  Either<&2, &2, M.Both({{b1 == b : Pos}}, M.Both({{no1 == no : Nat}}, {{todo1 == todo : +List<Nat>}})), M.Both({{no1 == 0n : Nat}}, {{todo1 == M.wake(Nat.is_eq(no, 60n), k, todo) : +List<Nat>}})>
''')
for i in (4,5):
    P(f'''
def ord_woken{i}(+u: Nat, {AB}, +done: +List<Nat>, +rs: +List<Nat>, +bx: Pos, +nx: Nat, +rx: +List<Nat>, +w: Woken({i}n, b{i}, n{i}, rs, bx, nx, rx), +h: Ord(1n, u, {AA}, done, rs)) -> Ord(0n, u, {args(**{f'b{i}':'bx',f'n{i}':'nx'})}, done, rx):
  match w:
    case Inl{{(+e1, (+e2, +e3))}}:
      %Equal.sym(Pos, bx, b{i}, e1) : Ord(0n, u, {args(**{f'b{i}':'_',f'n{i}':'nx'})}, done, rx)
      %Equal.sym(Nat, nx, n{i}, e2) : Ord(0n, u, {args(**{f'n{i}':'_'})}, done, rx)
      %Equal.sym(+List<Nat>, rx, rs, e3) : Ord(0n, u, {AA}, done, _)
      ord_calm(u, {AA}, done, rs, h)
    case Inr{{(+e1, +e2)}}:
      %Equal.sym(Nat, nx, 0n, e1) : Ord(0n, u, {args(**{f'b{i}':'bx',f'n{i}':'_'})}, done, rx)
      %Equal.sym(+List<Nat>, rx, M.wake(Nat.is_eq(n{i}, 60n), {i}n, rs), e2) : Ord(0n, u, {args(**{f'b{i}':'bx',f'n{i}':'0n'})}, done, _)
      ord_wake{i}(Nat.is_eq(n{i}, 60n), u, {AA}, done, rs, bx, {{==}}, h)
''')
# ---- between ticks ----
Y0=lambda k:'0n'
for q in ('rev',):
    moved(q,lambda k: f'Nat.add(total({k}n, done), 0n)',lambda k: f'total({k}n, List.reverse.go(&2, Nat, done, Nil{{}}))',lambda k: f'%Equal.sym(Nat, total({k}n, List.reverse.go(&2, Nat, done, Nil{{}})), Nat.add(total({k}n, done), 0n), total_rev({k}n, done, Nil{{}}))',None,y=Y0)
Y=tt('done')
ov={k:f'turn_over({Y(k)}, h{k})' for k in KI}; ov.update({k:f'slot_over(b{k}, n{k}, {Y(k)}, h{k})' for k in BE})
ov[BAD]=f'@lin{{(Y + 0) + 0 <= 0 ;; Y: {Y(BAD)} ;; 0 + Y <= 0 := h{BAD}}}@'
z=lambda k: f'((Y{k} + 0) + 0)'
V=' ;; '.join(f'Y{k}: {Y(k)}' for k in (16,4,5,6,7)); V2=' ;; '.join(f'Y{k}: {Y(k)}' for k in (0,1,2,3))
most=lambda k: f'slot_most(b{k}, n{k}, 0n, {Y(k)}, h{k})'
ov['len']=f'@lin{{{z(16)} <= 10 + ({z(4)} + ({z(5)} + ({z(6)} + {z(7)}))) ;; {V} ;; 0 + Y16 <= 10 + ((0 + Y4) + ((0 + Y5) + ((0 + Y6) + (0 + Y7)))) := hlen}}@'
ov['left']=(f"@lin{{1 + ((Y16 + 0) + ((Y0 + 0) + ((Y1 + 0) + ((Y2 + 0) + (Y3 + 0))))) <= 60 ;; Y16: {Y(16)} ;; {V2} ;; Y16 <= 14 := fourteen ;; "+' ;; '.join(f'0 + Y{k} <= 1 := same_l(Nat.add(0n, {Y(k)}), 1n, h{k})' for k in KI)+'}@')
P(f'''
# The next tick starts from the order that the last one left.
def ord_over(+u: Nat, {AB}, +done: +List<Nat>, +h: Ord(0n, u, {AA}, done, Nil{{}})) -> Ord(1n, 60n, {AA}, Nil{{}}, List.reverse.go(&2, Nat, done, Nil{{}})):
{split()}  +five = {{@lin{{Y16 <= 14 ;; {V} ;; 0 + Y16 <= 10 + ((0 + Y4) + ((0 + Y5) + ((0 + Y6) + (0 + Y7)))) := hlen ;; {' ;; '.join(f'0 + Y{k} <= 1 := {most(k)}' for k in BE)}}}@ : T.Le({Y(16)}, 14n)}}
  {tup([f'rev_{c}(1n, 60n, {AA}, done, Nil{{}}, {ov[c]})' for c in CS])}
'''.replace('+five','+fourteen'))
# the feeds wake belts 6 and 7
X=tt('rs'); mostx=lambda k: f'slot_most(b{k}, n{k}, {X(k)}, 0n, h{k})'; VX=' ;; '.join(f'X{k}: {X(k)}' for k in (16,4,5,6,7)); VX2=' ;; '.join(f'X{k}: {X(k)}' for k in (0,1,2,3))
P(f'''
# At a tick's start nobody had a turn: at most fourteen entries wait, and the fuel is ample.
def ord_full(+r: Nat, +u: Nat, {AB}, +rs: +List<Nat>, +h: Ord(r, u, {AA}, Nil{{}}, rs)) -> Ord(1n, 60n, {AA}, Nil{{}}, rs):
{split()}  +fourteen = {{@lin{{X16 <= 14 ;; {VX} ;; X16 + 0 <= 10 + ((X4 + 0) + ((X5 + 0) + ((X6 + 0) + (X7 + 0)))) := hlen ;; {' ;; '.join(f'X{k} + 0 <= 1 := {mostx(k)}' for k in BE)}}}@ : T.Le({X(16)}, 14n)}}
  {tup([f'h{c}' for c in CS[:-1]]+[f"@lin{{1 + (X16 + (X0 + (X1 + (X2 + X3)))) <= 60 ;; X16: {X(16)} ;; {VX2} ;; X16 <= 14 := fourteen ;; "+' ;; '.join(f'X{k} + 0 <= 1 := same_l(Nat.add({X(k)}, 0n), 1n, h{k})' for k in KI)+"}@"])}

# A feed puts an item on belt 6 or 7.
'''+''.join(f'''
def ord_in{k}(+{'b%d'%k}: Pos, +n{k}: Nat, {', '.join(f'+b{q}: Pos, +n{q}: Nat' for q in BE if q!=k)}, +rs: +List<Nat>, +bx: Pos, +h: Ord(1n, 60n, {AA}, Nil{{}}, rs)) -> Ord(1n, 60n, {args(**{f'b{k}':'bx',f'n{k}':'0n'})}, Nil{{}}, M.wake(Nat.is_eq(n{k}, 60n), {k}n, rs)):
  ord_full(0n, 60n, {args(**{f'b{k}':'bx',f'n{k}':'0n'})}, M.wake(Nat.is_eq(n{k}, 60n), {k}n, rs), ord_wake{k}(Nat.is_eq(n{k}, 60n), 60n, {AA}, Nil{{}}, rs, bx, {{==}}, h))
''' for k in (6,7)))
if __name__=='__main__': write('KilnFourOrder','''# The update order of the 6x4 with four kilns, counted: in a tick each kiln has one turn, a
# belt has one or is asleep and empty, no foreign entry comes up, and the fuel lasts.
# Written by explore/metaglass/four/count.py.''',[('Fr','KilnFour'),('Two','TwoRuns')],'\n\n'.join(o)+'\n')
