#!/usr/bin/env python3
"""Writes model/KilnFourGap.bend: how far apart the items of a full-speed supply belt are. As in model/TwoRuns.bend, with
tighter bounds: once an item has passed a gap, the one ahead of it is three visits from the end."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two')); sys.path.insert(0,HERE)
from parts import write, M
from tight import closure
WIDE,OVER,REST,CUT=407994368,214748352,193246000,171744000
src=open(M('TwoRuns')).read()
bl,_,use=closure(set(),src); d=dict(bl)
roots={'wide','wide_over','rest_z'}|{n for n,p in bl if '236000000' in p}
bl,bad,use=closure(roots,src)
need={'Belt_f','Fresh','Maybe_fresh','Newer','Some_f','Sp','fresh_if','had','newer_ok','shut_ok','sp_on','sp_up','wide_follow','wide_lead'}
while True:
    n={x for c in need for x in use[c] if x in bad}-need
    if not n: break
    need|=n
drop={'z_two','z_both'}
o=[]
def sub(p,a,b,n=None):
    assert a in p,(a,p[:80])
    return p.replace(a,b)
for n,p in bl:
    if n not in need or n in drop: continue
    p=p.replace('236000000',str(WIDE))
    if n=='wide_over': p=sub(p,'50000000',str(OVER))
    if n=='rest_z': p=sub(p,'21251632',str(REST))
    if n=='wide_pos': p=sub(p,'7n','3n')
    if n=='low_follow':
        p=re.sub(r'behind_if\(U32.is_lt\(q, a\), a, q, fast\(\).*?ha, hq\)','behind(U32.is_lt(q, a), a, q, fast(), rest_z(), wide_over(), 0, cut(), spare(), z_nt(), over_nt(), zero_nt(), zero_val(), cut_nt(), spare_nt(), fast_nt(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, over_cap(), over_top(), {==}, ha, hq)',p); assert 'behind(' in p
        o.append(BEH:='''def cut() -> U32:
  %d

def spare() -> U32:
  %d

def cut_nt() -> M.No(T.tall32(cut())):
  {==}

def spare_nt() -> M.No(T.tall32(spare())):
  {==}

def fast_nt() -> M.No(T.tall32(fast())):
  {==}

# v: the step. c: up to there a step stays below o. y: what is left of z past c.
def behind_far(b: Bool, +a: U32, +q: U32, +v: U32, +z: U32, +o: U32, +c: U32, +y: U32, +tz: M.No(T.tall32(z)), +tc: M.No(T.tall32(c)), +ty: M.No(T.tall32(y)), +tv: M.No(T.tall32(v)),
  +e: {U32.is_le(q, c) == b : Bool}, +hg: T.Le(T.val(q), T.val(a)), +ha: T.Below(a, z), +zc: T.Below(z, (y + c : U32)),
  +cap1: M.Yes(T.capped((c + v : U32), o)), +top1: T.Under((c + v : U32), 1073741824), +cap2: M.Yes(T.capped((z + y : U32), o)), +top2: T.Under((z + y : U32), 1073741824), +capy: M.Yes(T.capped(y, y)), +topy: T.Under(y, 1073741824)) ->
    T.Below(M.rounded((q + M.lower(M.rounded((a - q : U32)), v) : U32)), o):
  match b:
    case True{}:
      +x = {M.lower(M.rounded((a - q : U32)), v) : U32}
      +s = {add_le_f(q, x, c, v, tc, tv, e, low_r_f(M.rounded((a - q : U32)), v)) : T.Below((q + x : U32), (c + v : U32))}
      T.rounded_under((q + x : U32), (c + v : U32), o, s, T.lt_of((q + x : U32), (c + v : U32), 1073741824, s, top1), cap1)
    case False{}:
      +x = {M.lower(M.rounded((a - q : U32)), v) : U32}
      +qz = {T.below_trans(q, a, z, T.val_le(q, a, hg), ha) : T.Below(q, z)}
      +in = {T.val_le((a - q : U32), y, @lin{X <= S ;; X: T.val((a - q : U32)) ;; S: T.val(y) ;; Q: T.val(q) ;; AA: T.val(a) ;; Z: T.val(z) ;; C: T.val(c) ;; W: T.val((y + c : U32)) ;; X + Q <= AA := T.sub_val(a, q, hg) ;;
          AA <= Z := T.le_val(a, z, ha) ;; 1 + C <= Q := T.nle_val(q, c, e) ;; Z <= W := T.le_val(z, (y + c : U32), zc) ;; W <= S + C := T.add_most(y, c, ty, tc)}@) : T.Below((a - q : U32), y)}
      +xs = {T.below_trans(x, M.rounded((a - q : U32)), y, low_l_f(M.rounded((a - q : U32)), v),
          T.rounded_under((a - q : U32), y, y, in, T.lt_of((a - q : U32), y, 1073741824, in, topy), capy)) : T.Below(x, y)}
      +s = {add_le_f(q, x, z, y, tz, ty, qz, xs) : T.Below((q + x : U32), (z + y : U32))}
      T.rounded_under((q + x : U32), (z + y : U32), o, s, T.lt_of((q + x : U32), (z + y : U32), 1073741824, s, top2), cap2)

# An item follows one that isn't past wide(): it doesn't pass the gap.
def behind(b: Bool, +a: U32, +q: U32, +v: U32, +z: U32, +o: U32, +n: U32, +c: U32, +y: U32, +tz: M.No(T.tall32(z)), +to: M.No(T.tall32(o)), +tn: M.No(T.tall32(n)), +zn: T.Le(T.val(n), 0n),
  +tc: M.No(T.tall32(c)), +ty: M.No(T.tall32(y)), +tv: M.No(T.tall32(v)), +zc: T.Below(z, (y + c : U32)),
  +cap1: M.Yes(T.capped((c + v : U32), o)), +top1: T.Under((c + v : U32), 1073741824), +cap2: M.Yes(T.capped((z + y : U32), o)), +top2: T.Under((z + y : U32), 1073741824), +capy: M.Yes(T.capped(y, y)), +topy: T.Under(y, 1073741824),
  +ocap: M.Yes(T.capped(o, o)), +otop: T.Under(o, 1073741824), +e: {U32.is_lt(q, a) == b : Bool}, +ha: T.Below(a, z), +hq: T.Below(q, o)) ->
    T.Below(M.rounded((q + M.lower(M.pick(b, M.rounded((a - q : U32)), n), v) : U32)), o):
  match b:
    case True{}:
      behind_far(U32.is_le(q, c), a, q, v, z, o, c, y, tz, tc, ty, tv, {==}, @lin{Q <= AA ;; Q: T.val(q) ;; AA: T.val(a) ;; 1 + Q <= AA := T.lt_val(q, a, e)}@, ha, zc, cap1, top1, cap2, top2, capy, topy)
    case False{}:
'''%(CUT,REST-CUT)+re.search(r'    case False\{\}:\n(.*)',d['behind_if'],re.S).group(1))
    if n in('Fresh','fresh1.if'): p=p.replace('12n','8n')
    if n=='fresh2.if': p=p.replace('12n','8n').replace('7n','3n')
    if n=='fresh_ok': p=p.replace('e, 7n','e, 3n').replace('at_past_f(7n','at_past_f(3n').replace('fresh2.if(Nat.is_le(e, 7n)','fresh2.if(Nat.is_le(e, 3n)').replace('at_up_f(8n, 12n, q','at_up_f(8n, 8n, q').replace('at_up_f(8n, 12n, lo','at_up_f(8n, 8n, lo')
    o.append(p)
if __name__=='__main__': write('KilnFourGap','''# The gaps between the items of a full-speed supply belt: once an item has passed a gap, the
# one ahead of it has at most three visits to go, so an open entrance means a last item of
# at most eight. The laws of model/TwoRuns.bend have twelve there, too many for four kilns.
# Written by explore/metaglass/four/gap.py.''',[('Two','TwoRuns')],'\n\n'.join(o)+'\n')
