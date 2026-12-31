#!/usr/bin/env python3
"""behind5.py: writes model/FiveBehind.bend, the numbers that keep the belt c open to R. Uses lia.py (needs scipy)."""
import sys; sys.path.insert(0,'explore/three/gen')
from lia import *
import lia
raw=lambda s: OUT.append(s.strip('\n')+'\n\n')
raw('''import Base
import ./Arith.bend as A
import ./FiveSilicon.bend as Sil
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# R hands on its silicon in the visit that makes it: the belt c is open from
# behind whenever R ends a craft. On numbers only; names as in FiveSilicon.bend.
# rear: in how many of its visits the last item of the belt is at the end.
# Tested by explore/three/behind.py, written by explore/three/gen/behind5.py.''')
raw(NOTDEF)
le=lambda a,b: f'T.Le({a}, {b})'
both=lambda *x: x[0] if len(x)==1 else f'M.Both({x[0]}, {both(*x[1:])})'
K='Nat.add(Nat.add(k, w), tl)'
E='Nat.add(Nat.mul(3n, Nat.add(l, v)), Nat.mul(5n, Nat.add(k, w)))'
MAC['Sil.Edge']=('fire phi u m l k v w shut tl'.split(),both(le('shut','Nat.add(Nat.mul(5n, u), Nat.add(phi, tl))'),
  'St.OneOf('+le('Nat.add(Nat.mul(120n, m), Nat.mul(8n, Nat.add(Nat.mul(5n, u), phi)))','Nat.add(24n, '+E+')')+', '+both('{fire == True{} : Bool}','{shut == 0n : Nat}','{u == 0n : Nat}','{phi == 4n : Nat}',le('Nat.mul(120n, m)','Nat.add(32n, '+E+')'),le('Nat.add(m, Nat.mul(10n, v))','10n'))+')'))
data('Back','rear k w tl: Nat',f'St.OneOf({le("rear","17n")}, {le("1n+rear","Nat.add(17n, "+K+")")})','Its last item is far enough on, or R has long enough to go.')
data('Late','rear m l k v w tl: Nat','St.OneOf('+both(le('1n','tl'),le('1n','v'))+', St.OneOf('+both('{m == 0n : Nat}',le('1n','l'),le('1n','Nat.add(v, tl)'))+', '+'St.OneOf('+both(le('Nat.add(rear, 12n)','Nat.add(16n, '+K+')'),'{m == 0n : Nat}')+', '+both(le('Nat.add(rear, 12n)','Nat.add(16n, '+K+')'),le('m','1n'),le('2n','Nat.add(l, Nat.add(v, tl))'))+')))',
 'While the belt has not noted its last item: E puts nothing on before it does, or at most one item, and that is in time.')
V='fire: Bool; phi u m l k w shut tl m1 g l1 rear rear1: Nat'
edge=('h','Sil.Edge(fire, phi, u, m, l, k, 0n, w, shut, tl)')
craft=('e',le('Nat.add(Nat.mul(40n, Nat.add(m1, g)), l)','Nat.add(Nat.mul(40n, m), 1n+l1)'))
lim=('b',both(le('l','39n'),le('k','39n'),le('l1','39n'),le('w','1n'),le('tl','1n')))
one=('t','St.OneOf({tl == 0n : Nat}, {tl == 1n : Nat})')
grown=lambda n:('r',f'St.OneOf({le("rear1",str(3+12*n)+"n")}, {le("rear1","Nat.add(%dn, rear)"%(12*n))})')
sh=('s',le('rear','8n+shut'))
sub=lambda t,n:[(a,subst(b,{'g':f'{n}n'})) for a,b in t]
W=V.replace(' g ',' ')
lz=('lz','St.OneOf({l1 == 0n : Nat}, T.Le(1n, l1))')
mz=('mz','St.OneOf({m1 == 0n : Nat}, St.OneOf({m1 == 1n : Nat}, T.Le(2n, m1)))')
lemma('one_fresh',W,sub([edge,craft,lim,one,grown(1),sh,mz,lz],1),'Late(rear1, m1, l1, k, 1n, w, tl)',doc='E puts one on a belt that has noted its last item.')
lemma('two_fresh',W,sub([edge,craft,lim,one,grown(2),sh,mz,lz],2),'M.Both(Back(rear1, k, w, tl), Late(rear1, m1, l1, k, 1n, w, tl))',doc='E puts two on.')
lz=('lz','St.OneOf({l1 == 0n : Nat}, T.Le(1n, l1))')
late=('a','Late(rear, m, l, k, 0n, w, tl)')
lemma('one_stale',W,sub([late,craft,lim,one,grown(1),mz,lz],1),'M.Both(Back(rear1, k, w, tl), Late(rear1, m1, l1, k, 1n, w, tl))',doc='E puts one more on.')
lemma('two_stale',W,sub([late,craft,lim],2),'T.Le(1n, 0n)',doc='Never two more.')
lemma('none_stale',W.replace(' rear1',''),sub([late,craft,lim,one,mz,lz],0),'Late(rear, m1, l1, k, 1n, w, tl)',doc='E is visited and puts nothing on.')
lemma('not_three',V.replace(' rear rear1',''),[edge,craft,lim,('g3','T.Le(3n, g)')],'T.Le(1n, 0n)',doc='E never puts three on.')
raw('''def zero_or(n: Nat) -> St.OneOf({n == 0n : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+k:
      Inr{A.zero_le(k)}

def zero_one_or(n: Nat) -> St.OneOf({n == 0n : Nat}, St.OneOf({n == 1n : Nat}, T.Le(2n, n))):
  match n:
    case 0n:
      Inl{{==}}
    case 1n:
      Inr{Inl{{==}}}
    case 2n+k:
      Inr{Inr{A.zero_le(k)}}

def bit(n: Nat, +h: T.Le(n, 1n)) -> St.OneOf({n == 0n : Nat}, {n == 1n : Nat}):
  match n:
    case 0n:
      Inl{{==}}
    case 1n:
      Inr{{==}}
    case 2n++k:
      Empty.absurd(St.OneOf({2n+k == 0n : Nat}, {2n+k == 1n : Nat}), A.false_true(A.le_trans(2n, 2n+k, 1n, A.zero_le(k), h)))''')
VR='fire: Bool; phi u m l k v shut tl k1 rear rear1: Nat'
lemma('behind_one',VR,[('h','Sil.Edge(fire, phi, u, m, l, k, v, 0n, shut, tl)'),('e',le('Nat.add(40n, k)','1n+k1')),('b',both(le('l','39n'),le('k1','39n'),le('v','1n'),le('tl','1n'))),('r',f'St.OneOf({le("rear1","29n")}, {le("rear1","Nat.add(12n, rear)")})'),sh,('mz','St.OneOf({m == 0n : Nat}, St.OneOf({m == 1n : Nat}, T.Le(2n, m)))')],
  'M.Both(Back(rear1, k1, 1n, tl), Late(rear1, m, l, k1, v, 1n, tl))',doc='R puts its item on.')
lemma('behind_none','m l k v tl k1 rear: Nat',[('a','M.Both(Back(rear, k, 0n, tl), Late(rear, m, l, k, v, 0n, tl))'),('e',le('k','1n+k1'))],'M.Both(Back(rear, k1, 1n, tl), Late(rear, m, l, k1, v, 1n, tl))',doc='R is visited in the middle of a craft.')
lemma('behind_back','k w tl k1 rear: Nat',[('a','Back(rear, k, 0n, tl)'),('e',le('k','1n+k1'))],'Back(rear, k1, 1n, tl)')
lemma('behind_late','m l k v tl k1 rear: Nat',[('a','Late(rear, m, l, k, v, 0n, tl)'),('e',le('k','1n+k1'))],'Late(rear, m, l, k1, v, 1n, tl)')
lemma('belt_back','k w tl rear rear1: Nat',[('a','Back(rear, k, w, tl)'),('b',le('tl','1n')),('r',f'St.OneOf({le("1n+rear1","rear")}, {{rear1 == 0n : Nat}})')],'Back(rear1, k, w, 0n)',doc='The belt is visited.')
lemma('night_back','k rear: Nat',[('a','Back(rear, k, 1n, 0n)')],'Back(rear, k, 0n, 1n)',doc='The next tick.')
lemma('night_late','m l k rear: Nat',[('a','Late(rear, m, l, k, 1n, 1n, 0n)')],'Late(rear, m, l, k, 0n, 0n, 1n)')
lemma('open_now','rear tl: Nat',[('a','Back(rear, 0n, 0n, tl)'),('b',le('tl','1n'))],'T.Le(rear, 17n)',doc='When R ends a craft.')
open('model/FiveBehind.bend','w').write(''.join(OUT))
