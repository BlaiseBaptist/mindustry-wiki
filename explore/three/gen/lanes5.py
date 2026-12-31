#!/usr/bin/env python3
"""lanes5.py: fills in the cases that model/FiveLanes.bend writes as @@NAME@@ (only needed when that file is written anew)."""
p='model/FiveLanes.bend'; s=open(p).read()
W='ARHLEX'; B=[w for w in W if w not in 'RE']
c=lambda ws,b: ''.join(f'    case Fm.{w}{{}}:\n      {b(w)}\n' for w in ws).rstrip('\n')
D=[('D0',''),('D1','+e'),('D2','+e, +f'),('D3','+e, +f, +g')]; L=[('Empty',''),('One','+a, +p'),('Two','+a, +p, +b, +q'),('Three','+a, +p, +b, +q, +c, +r')]
m=''
for i,(d,x) in enumerate(D):
    for j,(l,y) in enumerate(L):
        bare=lambda t: t.replace('+','')
        g=f'T.Le(3n, Dr.many(Dr.{d}{{{bare(x)}}}))'
        m+=f'    case Dr.{d}{{{x}}} M.{l}{{{y}}}:\n      '+('{==}' if i==j==3 else f'Empty.absurd({g}, '+('row' if i!=j else 'A.false_true(h)')+')')+'\n'
two=lambda a,b: ''.join(f'    case Fm.{w}{{}} Inl{{h}}:\n      Inl{{h}}\n    case Fm.{w}{{}} Inr{{+h}}:\n      Inr{{{b}}}\n' for w in W).rstrip('\n')
sw='T.lin(T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [r, %s], (h, Unit{}), {==})'
R=dict(MANY=m.rstrip('\n'),BEHIND=c(B,lambda w:'rear_behind(q, f, F.s_due(s), F.s_load(s), F.s_low(s), row, e, why(False{}, s, h))'),REARONE=two(0,sw%'r0'),REARSTEP=two(0,sw%'e'),SHUT=c(W,lambda w:'{==}'),REFL=c(W,lambda w:'{==}'),NEAR=c([w for w in W if w!='E'],lambda w:'near_far(q, f)'))
for k,v in R.items(): s=s.replace(f'@@{k}@@',v)
s=s.replace('F.is_three(','is_three(').replace('# Then its last item is too near','''def is_three(load: M.Load) -> Bool:
  match load:
    case M.Three{a, p, b, q, c, r}:
      True{}
    case o:
      False{}

# Then its last item is too near''')
open(p,'w').write(s)
