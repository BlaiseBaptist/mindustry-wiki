#!/usr/bin/env python3
"""Writes model/BlastTrioBelt.bend: the outlet belt of mixers B and C, a titanium conveyor that one kiln fills from behind and
the other from the side. After the laws of model/TwoRuns.bend for a plain one; how far an item is, is counted to 12 visits
of 43003328 from the start, so that an item 3 from there is past the side entrance."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write, M
src=open(M('TwoRuns')).read()
blocks={}
for p in re.split(r'\n(?=(?:# |def |type |law ))',src):
    m=re.match(r'def ([\w.]+)',p)
    if m: blocks[m.group(1)]=p.rstrip()
W=43003328; OFF=536870912-12*W
new='''dels_f dels12_f del_f falls_f falls_ok_f del_nt_f del_up_f del_step_f del_ge_f del_mono_at_f del_tall_f del_mono_f del_next_f far_f far_ok_f far_at_f del_far_f
pos_f pos_new_f pos_mono_f lead_far_f free_of_f follow_far_f pos_low_f At_f at_in_f at_pos_f at_up_f at_any_f at_lead_f at_follow_f.if at_follow_f at_low_f'''.split()
out=['''# ---- How far an item is from the end: del_s(d) is what d visits cover, and the last visit's rest ----
''']
def ren(t):
    for n in sorted(new,key=len,reverse=True):
        b=n.replace('.if','')
        t=re.sub(r'(?<![\w.])%s(?=[\w.]*)(?!\w)'%re.escape(b),re.sub(r'_f$','_s',b),t)
    return t
dl=[OFF+W*i for i in range(1,31)]
for n in new:
    t=blocks[n]
    if n=='dels_f': t='def dels_f() -> +List<U32>:\n  [%s]'%', '.join(map(str,dl))
    if n=='dels12_f': t='def dels12_f() -> +List<U32>:\n  [%s]'%', '.join(str(OFF+W*i) for i in range(6,31))
    if n=='del_f': t=t.replace('T.lim_at(d, 0, ','T.lim_at(d, %d, '%OFF)
    if n in('falls_ok_f',): t=t.replace('dels_f(), 0)','dels_f(), %d)'%OFF)
    if n in('del_tall_f','del_mono_f','del_next_f'): t=t.replace(', 0, dels_f()',', %d, dels_f()'%OFF).replace('k4_f()','k_off()')
    if n in('far_ok_f','del_far_f'): t=t.replace('dels12_f(), 0, 215016640)','dels12_f(), %d, %d)'%(OFF,OFF+5*W)).replace('far_at_f(d, 0, dels_f(), 215016640,','far_at_f(d, %d, dels_f(), %d,'%(OFF,OFF+5*W))
    if n in('pos_new_f','at_any_f','at_follow_f.if'): t=t.replace('13n','12n')
    out.append(ren(t))
    if n=='del_f': out.append('def k_off() -> M.No(T.tall32(%d)):\n  {==}'%OFF)
fits=lambda s: s
# at the end: the next visit takes it over the end
out.append('''
def at_lead0_s(+p: U32, +h: At_s(0n, p)) -> At_s(0n, M.lead(p, fast(), M.one())):
  at_lead_s(p, 0n, at_up_s(0n, 1n, p, {==}, h))

def k_last() -> T.Below(del_s(0n), (0 + 43003328 : U32)):
  {==}

def leaves(+p: U32, +h: At_s(0n, p)) -> T.Below(M.one(), M.lead(p, fast(), M.one())):
  +r = {M.lead(p, fast(), M.one()) : U32}
  +tr = {in_belt_f(r, M.lead_ok(p, fast(), M.one())) : T.Below(r, M.one())}
  add_zero_f(M.one(), r, 0, T.small(r, M.one(), tr, k1_f()), k4_f(), k13_f(),
    lead_gen_f(p, speed_f(), 43003328, del_s(0n), 0, at_in_s(0n, p, h), k14_f(), k15_f(), k5_f(), del_tall_s(0n), k4_f(), k16_f(), at_pos_s(0n, p, h), k_last()))

# Within 3 the item is past both entrances.
def past_side.if(c: Bool, +lo: U32, +d: Nat, +le: T.Le(d, 3n), +h: At_s(d, lo), +e: {U32.is_lt(M.side_gap(), lo) == c : Bool}) -> M.Yes(c):
  match c:
    case True{}:
      {==}
    case False{}:
      T.below_trans(M.one(), (lo + del_s(3n) : U32), (M.side_gap() + del_s(3n) : U32), pos_mono_s(d, 3n, lo, at_in_s(d, lo, h), le, at_pos_s(d, lo, h)),
        T.shift_le(lo, M.side_gap(), del_s(3n), k_side(), del_tall_s(3n), nlt_below_f(M.side_gap(), lo, e)))

def k_side() -> M.No(T.tall32(M.side_gap())):
  {==}

def past_side(+lo: U32, +d: Nat, +le: T.Le(d, 3n), +h: At_s(d, lo)) -> M.Yes(U32.is_lt(M.side_gap(), lo)):
  past_side.if(U32.is_lt(M.side_gap(), lo), lo, d, le, h, {==})

def past_back(+lo: U32, +d: Nat, +le: T.Le(d, 3n), +h: At_s(d, lo)) -> M.Yes(U32.is_le(M.gap(), lo)):
  T.below_trans(M.gap(), M.side_gap(), lo, {==}, T.lt_le(M.side_gap(), lo, past_side(lo, d, le, h)))
''')
# ---- the belt ----
o2s='Items_o len_o Belt_o Some_o low_one_o Newer_o newer_o Far_o Newest_o top_side.if newest_in newest_o'.split()
def conv(t):
    t=re.sub(r'(?<![\w])(\w+)_o(?=[\w.]*\()(?!\w)',lambda m: m.group(1)+('_o' if m.group(1) in ('le_mx_l','le_mx_r','mx','pk') else '_f' if m.group(1)=='below_refl' else '_s'),t)
    t=re.sub(r'\b(29|24|17|12|5)n',lambda m: {'29':'12','24':'10','17':'7','12':'5','5':'2'}[m.group(1)]+'n',t)
    return re.sub(r'T\.K\{(29|24|17|12)n\}',lambda m: m.group(0),t)
for n in o2s:
    t=conv(blocks[n])
    if n=='top_side.if': t=t.replace('top_side.if','top_side_s.if')
    if n=='newest_in': t=t.replace('newest_in','newest_in_s').replace('top_side.if','top_side_s.if')
    if n=='newest_o': t=t.replace('newest_in(','newest_in_s(')
    if n=='low_one_o': t='def low_one_s() -> At_s(0n, M.one()):\n  (below_refl_f(M.one()), {==})'
    out.append(t)
out.append('''
# s: metaglass on the belt and sold so far in this tick.
def Sent(+s: Nat, +u: Nat, o: Sold) -> Data:
  match o:
    case Sold{+x, +b, +lo}:
      M.Both(Same(Nat.add(x, size(b)), s), Some_s(u, b, lo))

def sl1_ok(end: Bool, +x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_s(d, p)) -> Sent(s, d, sl1(end, x, p)):
  match end:
    case False{}:
      (hs, (d, ((hp, hp), A.le_refl(d))))
    case True{}:
      (step_one(x, 0n, s, hs), (0n, ((Unit{}, low_one_s()), A.zero_le(d))))

def sv1_ok(+x: Nat, +p: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_s(d, p)) -> Sent(s, d, sv1(x, p)):
  sl1_ok(U32.is_le(M.one(), p), x, p, d, s, hs, hp)

def sl2_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q)) -> Sent(s, 5n+d, sl2(end, 43003360, x, p, q)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, fast(), M.one()) : U32}
      +h1 = {at_follow_s(q, p, d, hq, hp) : At_s(5n+d, q1)}
      (hs, (d, (((hp, h1), at_low_s(5n+d, p, q1, at_up_s(d, 5n+d, p, A.le_add_l(5n, d), hp), h1)), A.le_refl(5n+d))))
    case True{}:
      sv1_ok(1n+x, M.lead(q, fast(), M.one()), 5n+d, s, step_one(x, 1n, s, hs), at_lead_s(q, 5n+d, hq))

def sv2_ok(+x: Nat, +p: U32, +q: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q)) -> Sent(s, 5n+d, sv2(43003360, x, p, q)):
  sl2_ok(U32.is_le(M.one(), p), x, p, q, d, s, hs, hp, hq)

def sl3_ok(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q), +hr: At_s(11n+d, r)) -> Sent(s, 10n+d, sl3(end, 43003360, x, p, q, r)):
  match end:
    case False{}:
      +q1 = {M.follow(q, p, fast(), M.one()) : U32}
      +h1 = {at_follow_s(q, p, d, hq, hp) : At_s(5n+d, q1)}
      +r1 = {M.follow(r, q1, fast(), M.one()) : U32}
      +h2 = {at_follow_s(r, q1, 5n+d, hr, h1) : At_s(10n+d, r1)}
      (hs, (d, (((hp, (h1, h2)), at_low_s(10n+d, M.lower(p, q1), r1, at_low_s(10n+d, p, q1, at_up_s(d, 10n+d, p, A.le_add_l(10n, d), hp), at_up_s(5n+d, 10n+d, q1, A.le_add_l(5n, 5n+d), h1)), h2)), A.le_refl(10n+d))))
    case True{}:
      sv2_ok(1n+x, M.lead(q, fast(), M.one()), r, 5n+d, s, step_one(x, 2n, s, hs), at_lead_s(q, 5n+d, hq), hr)

def sv3_ok(+x: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_s(d, p), +hq: At_s(6n+d, q), +hr: At_s(11n+d, r)) -> Sent(s, 10n+d, sv3(43003360, x, p, q, r)):
  sl3_ok(U32.is_le(M.one(), p), x, p, q, r, d, s, hs, hp, hq, hr)

# With the front item 0 from the end it leaves.
def off1(end: Bool, +x: Nat, +p: U32, +s: Nat, +y: M.Yes(end), +hs: Same(Nat.add(x, 1n), s)) -> Sent(s, 0n, sl1(end, x, p)):
  match end:
    case False{}:
      is_clash(Sent(s, 0n, sl1(False{}, x, p)), y)
    case True{}:
      (step_one(x, 0n, s, hs), (0n, ((Unit{}, low_one_s()), {==})))

def off2(end: Bool, +x: Nat, +p: U32, +q: U32, +s: Nat, +y: M.Yes(end), +hs: Same(Nat.add(x, 2n), s), +hq: At_s(5n, q)) -> Sent(s, 4n, sl2(end, 43003360, x, p, q)):
  match end:
    case False{}:
      is_clash(Sent(s, 4n, sl2(False{}, 43003360, x, p, q)), y)
    case True{}:
      sv1_ok(1n+x, M.lead(q, fast(), M.one()), 4n, s, step_one(x, 1n, s, hs), at_lead_s(q, 4n, hq))

def off3(end: Bool, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +y: M.Yes(end), +hs: Same(Nat.add(x, 3n), s), +hq: At_s(5n, q), +hr: At_s(10n, r)) -> Sent(s, 9n, sl3(end, 43003360, x, p, q, r)):
  match end:
    case False{}:
      is_clash(Sent(s, 9n, sl3(False{}, 43003360, x, p, q, r)), y)
    case True{}:
      sv2_ok(1n+x, M.lead(q, fast(), M.one()), r, 4n, s, step_one(x, 2n, s, hs), at_lead_s(q, 4n, hq), hr)

def go1(e: Nat, +x: Nat, +p: U32, +s: Nat, +hs: Same(Nat.add(x, 1n), s), +hp: At_s(e, p)) -> Sent(s, A.pred(e), sv1(x, M.lead(p, fast(), M.one()))):
  match e:
    case 0n:
      off1(U32.is_le(M.one(), M.lead(p, fast(), M.one())), x, M.lead(p, fast(), M.one()), s, leaves(p, hp), hs)
    case 1n+(+d):
      sv1_ok(x, M.lead(p, fast(), M.one()), d, s, hs, at_lead_s(p, d, hp))

def go2(e: Nat, +x: Nat, +p: U32, +q: U32, +s: Nat, +hs: Same(Nat.add(x, 2n), s), +hp: At_s(e, p), +hq: At_s(5n+e, q)) -> Sent(s, 4n+e, sv2(43003360, x, M.lead(p, fast(), M.one()), q)):
  match e:
    case 0n:
      off2(U32.is_le(M.one(), M.lead(p, fast(), M.one())), x, M.lead(p, fast(), M.one()), q, s, leaves(p, hp), hs, hq)
    case 1n+(+d):
      sv2_ok(x, M.lead(p, fast(), M.one()), q, d, s, hs, at_lead_s(p, d, hp), hq)

def go3(e: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, +s: Nat, +hs: Same(Nat.add(x, 3n), s), +hp: At_s(e, p), +hq: At_s(5n+e, q), +hr: At_s(10n+e, r)) -> Sent(s, 9n+e, sv3(43003360, x, M.lead(p, fast(), M.one()), q, r)):
  match e:
    case 0n:
      off3(U32.is_le(M.one(), M.lead(p, fast(), M.one())), x, M.lead(p, fast(), M.one()), q, r, s, leaves(p, hp), hs, hq, hr)
    case 1n+(+d):
      sv3_ok(x, M.lead(p, fast(), M.one()), q, r, d, s, hs, at_lead_s(p, d, hp), hq, hr)

# After a visit the last item is one nearer.
def Near_s(+s: Nat, +tt: Nat, o: Sold) -> Data:
  match o:
    case Sold{+x, +b, +lo}:
      M.Both(Same(Nat.add(x, size(b)), s), Far_s(A.pred(tt), b, lo))

def pred_up(a: Nat, b: Nat, +h: T.Le(a, b)) -> T.Le(A.pred(a), A.pred(b)):
  match a b:
    case 0n q:
      A.zero_le(A.pred(q))
    case 1n+p 0n:
      is_clash(T.Le(p, 0n), h)
    case 1n+p 1n+q:
      h

def near_in(+s: Nat, +u: Nat, +tt: Nat, o: Sold, +le: T.Le(u, A.pred(tt)), h: Sent(s, u, o)) -> Near_s(s, tt, o):
  match o:
    case Sold{+x, +b, +lo}:
      (+hs, h1) = h
      (+e, h2) = h1
      (+hb, +l1) = h2
      (hs, (e, (hb, A.le_trans(len_s(e, b), u, A.pred(tt), l1, le))))

def same_refl(+a: Nat) -> Same(a, a):
  (A.le_refl(a), A.le_refl(a))

def sell_ok(b: Pos, +x: Nat, +tt: Nat, +lo: U32, +h: Far_s(tt, b, lo)) -> Near_s(Nat.add(x, size(b)), tt, sell(43003360, x, b)):
  match b h:
    case P0{} h:
      (same_refl(Nat.add(x, 0n)), (0n, ((Unit{}, low_one_s()), A.zero_le(A.pred(tt)))))
    case P1{+p} h:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+hp, +hl) = hb
      near_in(Nat.add(x, 1n), A.pred(e), tt, sv1(x, M.lead(p, fast(), M.one())), pred_up(e, tt, le), go1(e, x, p, Nat.add(x, 1n), same_refl(Nat.add(x, 1n)), hp))
    case P2{+p, +q} h:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+h2, +hl) = hb
      (+hp, +hq) = h2
      near_in(Nat.add(x, 2n), 4n+e, tt, sv2(43003360, x, M.lead(p, fast(), M.one()), q), pred_up(5n+e, tt, le), go2(e, x, p, q, Nat.add(x, 2n), same_refl(Nat.add(x, 2n)), hp, hq))
    case P3{+p, +q, +r} h:
      (+e, +h1) = h
      (+hb, +le) = h1
      (+h2, +hl) = hb
      (+hp, +h3) = h2
      (+hq, +hr) = h3
      near_in(Nat.add(x, 3n), 9n+e, tt, sv3(43003360, x, M.lead(p, fast(), M.one()), q, r), pred_up(10n+e, tt, le), go3(e, x, p, q, r, Nat.add(x, 3n), same_refl(Nat.add(x, 3n)), hp, hq, hr))

# Within 3 the belt takes another item from either side.
def Free(+side: Bool, +b: Pos, +lo: U32) -> Data:
  M.Yes(can(open_at(side, lo), b))

def free_in(side: Bool, b: Pos, +d: Nat, +lo: U32, +one_: T.Le(size(b), 2n), +le: T.Le(d, 3n), +h: At_s(d, lo)) -> Free(side, b, lo):
  match side b:
    case True{} P3{p, q, r}:
      is_clash(Free(True{}, P3{p, q, r}, lo), one_)
    case False{} P3{p, q, r}:
      is_clash(Free(False{}, P3{p, q, r}, lo), one_)
    case True{} P0{}:
      can_yes(U32.is_lt(M.side_gap(), lo), P0{}, past_side(lo, d, le, h), {==})
    case True{} P1{p}:
      can_yes(U32.is_lt(M.side_gap(), lo), P1{p}, past_side(lo, d, le, h), {==})
    case True{} P2{p, q}:
      can_yes(U32.is_lt(M.side_gap(), lo), P2{p, q}, past_side(lo, d, le, h), {==})
    case False{} P0{}:
      can_yes(U32.is_le(M.gap(), lo), P0{}, past_back(lo, d, le, h), {==})
    case False{} P1{p}:
      can_yes(U32.is_le(M.gap(), lo), P1{p}, past_back(lo, d, le, h), {==})
    case False{} P2{p, q}:
      can_yes(U32.is_le(M.gap(), lo), P2{p, q}, past_back(lo, d, le, h), {==})

def can_yes(o: Bool, +b: Pos, y: M.Yes(o), +c: M.Yes(can(True{}, b))) -> M.Yes(can(o, b)):
  match o:
    case True{}:
      c
    case False{}:
      is_clash(M.Yes(can(False{}, b)), y)

def few(b: Pos, +e: Nat, +le: T.Le(len_s(e, b), 3n)) -> T.Le(size(b), 2n):
  match b:
    case P0{}:
      {==}
    case P1{p}:
      {==}
    case P2{p, q}:
      {==}
    case P3{p, q, r}:
      is_clash(T.Le(3n, 2n), le)

def free_ok(+side: Bool, +b: Pos, +tt: Nat, +lo: U32, +le: T.Le(tt, 3n), +h: Far_s(tt, b, lo)) -> Free(side, b, lo):
  (+e, +h1) = h
  (+hb, +l1) = h1
  (+h2, +hl) = hb
  +l3 = {A.le_trans(len_s(e, b), tt, 3n, l1, le) : T.Le(len_s(e, b), 3n)}
  free_in(side, b, len_s(e, b), lo, few(b, e, l3), l3, hl)
''')
write('BlastTrioBelt','''# The outlet belt of mixers B and C in the 6x3 with three mixers, a titanium conveyor: one kiln
# fills it from behind, the other from the side. How far the last item is from the end, what a
# visit and a push do to that, and when both entrances are open. After TwoRuns' laws for a plain
# conveyor. Written by explore/blast/three/belt.py.''',[('Tr','BlastTrio'),('Two','TwoRuns')],'\n\n'.join(out)+'\n')
