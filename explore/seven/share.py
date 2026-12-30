"""Writes model/SevenShare.bend. Needs lia.py of claude/bend2-four 9893016 (explore/four/gen) in GEN. usage: GEN=dir python3 share.py"""
import sys,os; sys.path.insert(0,os.environ['GEN'])
from lia import *
import lia
raw('''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# Sand on a tree of two phase ends with seven smelters: why no smelter runs short
# while the print is nearly full. See explore/seven/INVARIANT.md.
#
# The end P has p sand and hands to three smelters and to the link L; L sends to
# the end Q, which hands to four smelters. l, q: the sand in L and Q. s, t: the
# sand in the three and in the four smelters, r, k: their steps left, d, e: the
# steps they did in this tick. A sand is worth 20 steps. fx, fp, fl, fq: 1 if the
# link before P, P, L and Q were visited in this tick. go: links send in this tick.
#
# near: the three smelters and L together are nearly full, or the rest isn't.
# far: the same for the four smelters.''')
raw(NOTDEF)
num('whole','p l q s t r k: Nat','Nat.add(Nat.mul(20n, Nat.add(p, Nat.add(l, Nat.add(q, Nat.add(s, t))))), Nat.add(r, k))','What the print holds of sand and begun crafts, in steps.')
num('near_in','l s r: Nat','Nat.add(Nat.mul(20n, Nat.add(l, s)), r)')
num('near_out','p q t k: Nat','Nat.add(Nat.mul(20n, Nat.add(p, Nat.add(q, t))), k)')
num('far_in','t k: Nat','Nat.add(Nat.mul(20n, t), k)')
num('far_out','p l q s r: Nat','Nat.add(Nat.mul(20n, Nat.add(p, Nat.add(l, Nat.add(q, s)))), r)')
P='go: Bool; p l q s t r k d e fx fp fl fq: Nat'; N='p, l, q, s, t, r, k, d, e, fx, fp, fl, fq'
o=lambda a,b:f'St.OneOf({a}, {b})'; le=lambda a,b:f'T.Le({a}, {b})'; add=lambda *x: x[0] if len(x)==1 else f'Nat.add({x[0]}, {add(*x[1:])})'; tw=lambda x:f'Nat.mul(20n, {x})'
ni,no,fi,fo='near_in(l, s, r)','near_out(p, q, t, k)','far_in(t, k)','far_out(p, l, q, s, r)'
data_on('Near',P,'go',{'True{}':o(le(add('791n','Nat.mul(6n, fp)'),add(ni,'d',tw('fl'))),le(add(no,tw('fp')),add('1176n',tw('fx'),tw('fl')))),
                      'False{}':o(le(add('774n',tw('fp')),add(ni,'d')),le(add(no,tw('fp')),'1196n'))})
data_on('Far',P,'go',{'True{}':o(le(add('796n','Nat.mul(4n, fq)'),add(fi,'e')),le(fo,add('1117n',tw('fx')))),
                     'False{}':o(le(add('796n','Nat.mul(4n, fq)'),add(fi,'e')),le(add(fo,tw('fq')),'1137n'))})
data('Share',P,f'M.Both(Near(go, {N}), Far(go, {N}))')
data('Room','p l q s t r k: Nat','M.Both(M.Both(T.Le(p, 10n), M.Both(T.Le(l, 10n), T.Le(q, 10n))), M.Both(M.Both(T.Le(s, 30n), T.Le(t, 40n)), M.Both(T.Le(r, 117n), T.Le(k, 156n))))','What there is room for.')
def S(go='go',**kw): return f'Share({go}, '+', '.join(kw.get(n,n) for n in N.split(', '))+')'
def V(*drop,go=True): return ('go: Bool; ' if go else '')+' '.join(n for n in N.split(', ') if n not in drop)+': Nat'
R=('m','Room(p, l, q, s, t, r, k)')
def both(name,vars,hyps,goal,**kw):
    """one lemma for each half, then the two together"""
    h=[(n,t) for n,t in hyps]; g=goal
    for half in ('Near','Far'):
        lemma(f'{name}_{half.lower()}',vars,[(n,t.replace('Share(',half+'(')) for n,t in h],g.replace('Share(',half+'('),**kw)
    vs=[(n,part.split(':')[1].strip()) for part in vars.split(';') for n in part.split(':')[0].split()]; a=', '.join(n for n,_ in vs)
    x,y=(h[0][1].replace('Share(',z) for z in ('Near(','Far('))
    sig=', '.join([f'+{n}: {t}' for n,t in vs]+[f'+{n}: {t}' for n,t in h]); more=''.join(', '+n for n,_ in h[1:])
    doc=DOC.get(name,'')
    OUT.append(f'# {doc}\ndef {name}({sig}) ->\n    {g}:\n  ({name}_near({a}, M.fst({x}, {y}, h){more}), {name}_far({a}, M.snd({x}, {y}, h){more}))\n\n')
DOC=dict(cook_near='One of the three smelters had its turn.',cook_far='One of the four smelters had its turn.',arrive='The link before P sent it a sand.',arrive_none='It sent none.',
 give='P gave a sand to a smelter.',pass_on='P gave a sand to L.',keep='P gave none: it is empty, or all it can give to is full.',send='L sent a sand to Q.',send_none='It sent none.',
 far_give='Q gave a sand to a smelter.',far_keep='Q gave none: it is empty, or its smelters are full.',next_rest='After a tick in which links send comes one in which they wait.',next_go='And after that one in which they send.')
w=['go']
both('cook_near',V()+'; s1 r1 d1: Nat',[('h',S()),('e1','T.Le(Nat.add(Nat.mul(20n, s), Nat.add(r, d)), Nat.add(Nat.mul(20n, s1), Nat.add(r1, d1)))'),('e2','T.Le(Nat.add(Nat.mul(20n, s1), r1), Nat.add(Nat.mul(20n, s), r))')],S(s='s1',r='r1',d='d1'),split=w)
both('cook_far',V()+'; t1 k1 e1: Nat',[('h',S()),('e2','T.Le(Nat.add(Nat.mul(20n, t), Nat.add(k, e)), Nat.add(Nat.mul(20n, t1), Nat.add(k1, e1)))'),('e3','T.Le(Nat.add(Nat.mul(20n, t1), k1), Nat.add(Nat.mul(20n, t), k))')],S(t='t1',k='k1',e='e1'),split=w)
g=V('fx',go=False); both('arrive',g,[('h',S('True{}',fx='0n'))],S('True{}',p='1n+p',fx='1n'))
both('arrive_none',V('fx'),[('h',S(fx='0n'))],S(fx='1n'),split=w)
both('give',V('fp'),[('h',S(p='1n+p',fp='0n'))],S(s='1n+s',fp='1n'),split=w)
both('pass_on',V('fp'),[('h',S(p='1n+p',fp='0n'))],S(l='1n+l',fp='1n'),split=w)
both('keep',V('fp'),[('h',S(fp='0n')),R,('e4','St.OneOf({p == 0n : Nat}, M.Both(T.Le(30n, s), T.Le(10n, l)))')],S(fp='1n'),split=w)
both('send',V('fl',go=False),[('h',S('True{}',l='1n+l',fl='0n'))],S('True{}',q='1n+q',fl='1n'))
both('send_none',V('fl'),[('h',S(fl='0n'))],S(fl='1n'),split=w)
both('far_give',V('fq'),[('h',S(q='1n+q',fq='0n'))],S(t='1n+t',fq='1n'),split=w)
both('far_keep',V('fq'),[('h',S(fq='0n')),R,('e5','St.OneOf({q == 0n : Nat}, T.Le(40n, t))')],S(fq='1n'),split=w)
B=[('d3','T.Le(d, 3n)'),('d4','T.Le(e, 4n)')]; one=dict(fx='1n',fp='1n',fl='1n',fq='1n'); zero=dict(d='0n',e='0n',fx='0n',fp='0n',fl='0n',fq='0n')
g='p l q s t r k d e: Nat'
both('next_rest',g,[('h',S('True{}',**one))]+B,S('False{}',**zero)); both('next_go',g,[('h',S('False{}',**one))]+B,S('True{}',**zero))
lemma('empty','go: Bool; r k: Nat',[('m1','T.Le(r, 117n)'),('m2','T.Le(k, 156n)')],S(p='0n',l='0n',q='0n',s='0n',t='0n',**zero),split=w,doc='It holds for the empty print.')
top='T.Le(whole(p, l, q, s, t, r, k), 1953n)'
F=[('x1','T.Le(fx, 1n)'),('x2','T.Le(fl, 1n)')]
near=lambda x:x.replace('Share(','Near('); far=lambda x:x.replace('Share(','Far(')
lemma('short_near',V(),[('h',near(S())),('m',R[1]),('c','T.Le(s, 21n)')]+F+B,top,split=w,doc='One of the three smelters has at most one sand: the print is at least 47 steps short of full.')
lemma('short_far',V(),[('h',far(S())),('m',R[1]),('c','T.Le(t, 31n)')]+F+B,top,split=w,doc='The same for one of the four.')
if __name__=='__main__': open('/home/user/mindustry-wiki/model/SevenShare.bend','w').write(''.join(OUT))
