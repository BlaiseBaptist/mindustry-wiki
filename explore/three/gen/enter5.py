#!/usr/bin/env python3
"""enter5.py: writes model/FiveEnter.bend from model/Enter.bend: an item that enters further up, and a belt that lets nothing in from the side."""
import re
S=open('model/Enter.bend').read()
def one(name,kind='def'):
    i=S.index(f'\n{kind} {name}')+1; m=re.search(r'\n(?=\S)',S[i:]); j=i+m.start()
    # a head may go on over several lines and a law has indented lines; stop at the blank line before the next top-level text
    return S[i:j].rstrip()+'\n\n'
far='T.Le(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v)))'
O='''import Base
import ./Arith.bend as A
import ./Drift.bend as D
import ./Enter.bend as En
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# As Enter.bend, but the new item may enter further up the belt: from y it is
# 1 + j visits to the end. big: what the deadlines on this belt are measured
# with, no less than j. Then what a belt says that lets nothing in from the
# side. Written by explore/three/gen/enter5.py.

def far_enough(+o: U32, +v: Nat, +j: Nat, +it: M.Item, +y: U32, +f: Nat, +sh: '''+far+''', +ty: T.Below(y, M.one()), +h: T.Le(1n+j, f)) -> D.Item(o, v, it, it, y, f):
  ({==}, (ty, A.le_trans(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v)), Nat.add(T.val(y), Nat.mul(f, v)), sh,
    A.add_le_add_l(T.val(y), Nat.mul(1n+j, v), Nat.mul(f, v), A.mul_le_mul_r(1n+j, f, v, h)))))

# What an entry gives, in one piece.
def Entered(+o: U32, +v: Nat, +c: Nat, +j: Nat, +big: Nat, +it: M.Item, +d: D.Due, +load: M.Load) -> Data:
  M.Both(D.Row(o, v, c, it, En.added(d, c, j), load), M.Both({D.many(En.added(d, c, j)) == 1n+D.many(d) : Nat},
    M.Both(T.Le(D.rear(En.added(d, c, j)), 1n+D.roof(D.many(En.added(d, c, j)), big, c)), En.Grown(c, j, D.rear(d), D.rear(En.added(d, c, j))))))

def tall_one(+e: Nat, +c: Nat, +j: Nat, +big: Nat, +le: T.Le(j, big), +t: T.Le(e, 1n+big), g: En.Grown(c, j, e, En.greater(1n+j, Nat.add(e, c)))) -> T.Le(En.greater(1n+j, Nat.add(e, c)), 1n+Nat.add(big, c)):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{1n}, T.V{3n}}], [En.greater(1n+j, Nat.add(e, c)), j, c, big], (h, (le, Unit{})), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{3n}}}], [En.greater(1n+j, Nat.add(e, c)), e, c, big], (h, (t, Unit{})), {==})

def tall_two(+f: Nat, +c: Nat, +j: Nat, +big: Nat, +le: T.Le(j, big), +t: T.Le(f, 1n+Nat.add(big, c)), g: En.Grown(c, j, f, En.greater(1n+j, Nat.add(f, c)))) -> T.Le(En.greater(1n+j, Nat.add(f, c)), 1n+Nat.add(Nat.add(big, c), c)):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{3n}, T.V{2n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{1n}, T.V{3n}}], [En.greater(1n+j, Nat.add(f, c)), j, c, big], (h, (le, Unit{})), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{3n}, T.V{2n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{2n}}}}], [En.greater(1n+j, Nat.add(f, c)), f, c, big], (h, (t, Unit{})), {==})

'''
def tr(t):
    t=t.replace('D.Wide(o, v, c, j)',far).replace('wide','sh').replace('far_enough(o, v, c, j,','far_enough(o, v, j,')
    t=t.replace('Entered(o, v, c, j, it','Entered(o, v, c, j, big, it').replace('+j: Nat, ','+j: Nat, +big: Nat, +le: T.Le(j, big), ').replace('  for +j: Nat\n','  for +j: Nat\n  for +big: Nat\n  for +le: T.Le(j, big)\n')
    t=re.sub(r'\b(enter_none|enter_one|enter_two)\(o, v, c, j,',r'\1(o, v, c, j, big, le,',t).replace('enter_is(load, d, next, o, v, c, j,','enter_is(load, d, next, o, v, c, j, big, le,')
    t=re.sub(r'\b(tall_one|tall_two)\((\w), c, j,',r'\1(\2, c, j, big, le,',t)
    t=t.replace('T.Le(e, 1n+j)','T.Le(e, 1n+big)').replace('T.Le(f, 1n+Nat.add(j, c))','T.Le(f, 1n+Nat.add(big, c))').replace('D.roof(D.many(d), j, c)','D.roof(D.many(d), big, c)')
    t=t.replace('(A.le_refl(1n+j), Inl{A.le_refl(1n+j)})','(le, Inl{A.le_refl(1n+j)})')
    t=re.sub(r'(?<![\w.])(greater_of|greater|grown|Grown|added|over_a|over_b|unsome|full_no|is_load|or_load)\(',r'En.\1(',t)
    return t
cut=lambda a,b: S[S.index(a):S.index(b,S.index(a))]
O+=tr(cut('def enter_none(','def or_load('))
O+=tr(cut('# The item is on the belt.\nlaw enter_is','def unsome('))+tr(cut('def enter_is(load','# ---- A belt with no room behind'))
t=cut('law shut_is:','def full_rear(')+cut('def shut_low(','XXXX') if 'XXXX' in S else None
i=S.index('law shut_is:'); j=S.index('def full_rear('); k=S.index('def shut_low('); e=re.search(r'\n\n(?=(# ----|def|law) )',S[S.index('def shut_is('):]); end=S.index('def shut_is(')+(e.start() if e else len(S))
sh='# ---- A belt with no room at its side ----\n\n# From the side (Machine.open with a side): it is full, or its last item is not past 0.7.\n'+S[i:j]+S[k:end]
sh=sh.replace('shut_is','shut_side').replace('shut_low','side_low').replace('U32.is_le(M.gap(), ','U32.is_lt(M.side_gap(), ')
sh=sh.replace('  for +gap: {M.gap() == g : U32}\n','  for +sg: U32\n  for +gap: M.Both({M.side_gap() == sg : U32}, T.Under(sg, g))\n').replace('+gap: {M.gap() == g : U32}','+sg: U32, +gap: M.Both({M.side_gap() == sg : U32}, T.Under(sg, g))')
sh=sh.replace('side_low(g, ','side_low(g, ').replace('(load, d, o, g, v, c, z, it, gap,','(load, d, o, g, v, c, z, it, sg, gap,').replace('side_low(g, M.lower(p, q), gap','side_low(g, M.lower(p, q), sg, gap').replace('side_low(g, p, gap','side_low(g, p, sg, gap')
a=sh.index('  T.nle_val(g, p,'); b=sh.index('\n\n',a)
sh=sh[:a]+'''  A.le_trans(1n+T.val(p), 1n+T.val(sg), T.val(g), T.nlt_val(sg, p, (%M.fst({M.side_gap() == sg : U32}, T.Under(sg, g), gap) : {U32.is_lt(_, p) == False{} : Bool}
    no)), T.lt_val(sg, g, M.snd({M.side_gap() == sg : U32}, T.Under(sg, g), gap)))'''+sh[b:]
sh=re.sub(r'(?<![\w.])(full_rear|start_two|near_start|lower_one)\(',r'En.\1(',sh)
open('model/FiveEnter.bend','w').write(O+sh.rstrip()+'\n')
