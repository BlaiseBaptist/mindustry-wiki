import re
S='/tmp/claude-0/s/062774073000/scratchpad/'
s=open(S+'Visit.bend').read()
imp=sorted(set(re.findall(r'^import .*$',s,re.M)))
def sec(a,b=None):
    i=s.index(a); return s[i:(s.index(b,i) if b else None)]
def dfn(n):
    i=s.index('def %s('%n); m=re.search(r'\n\n(?=def |law |# )',s[i:]); return s[i:i+m.start()+2] if m else s[i:]
GO='G.makes_of(Sp.r_mk(S.h_r(e)))'
def fix(t):
    t=re.sub(r'\bSc\.(Firm|ends|firm_\w+|long_is|brim_of|Site)\b',r'Fm.\1',t)
    t=t.replace('Pl.line_ok(S.p_k(S.h_p(e)), item, quick)','C.line_ok(Fm.mk_of(e), Fm.k_of(e), Sp.r_short(S.h_r(e)), item, C.Onto{quick})').replace('Ok.by_link(S.h_p(e), item)','Fm.by_link(S.p_kinds(S.h_p(e)), item)')
    t=t.replace('M.Yes(Co.solid(item))','M.Yes(Ok.used(Fm.mk_of(e), item))').replace('D.Makes{S.p_kinds(S.h_p(e)), item}','D.Makes{S.p_kinds(S.h_p(e)), True{}}').replace('D.Sells{}','D.Sells{%s}'%GO)
    t=t.replace('Nat.mul(40n,','Nat.mul(G.ticks_of(Fm.mk_of(e)),')
    return t
def lv(t,y,item,ones):
    # add item and the other lines
    return t.replace('%s, get, {==}, {==}, {==}, {==},'%y,'%s, %s, get, {==}, %s, {==}, {==},'%(y,item,ones))
hd=lv(fix(dfn('head_dozed')),'C.Head{False{}, item, quick, Dr.D0{}, gg}','item','head_ones(S.h_q(e), item, quick, Dr.D0{}, gg, item, Sp.r_m(S.h_r(e)), Sc.items(e), 0n)')
dd=lv(fix(dfn('drain_dozed')),'C.Drain{False{}, quick, side, Dr.D0{}, s}',GO,'drain_ones(S.h_q(e), quick, side, Dr.D0{}, Dr.D0{}, s, %s, Sp.r_m(S.h_r(e)), Sc.items(e), 0n)'%GO)
idd=lv(fix(dfn('idle_dozed')),'C.Idle{False{}}',GO,'idle_ones(S.h_q(e), %s, Sp.r_m(S.h_r(e)), Sc.items(e), 0n)'%GO)
dr=fix(sec('# ---- An outlet ----','# ---- A belt nobody uses'))
dr=lv(dr,'C.Drain{False{}, quick, side, d, s}',GO,'drain_ones(S.h_q(e), quick, side, due, d, s, %s, Sp.r_m(S.h_r(e)), Sc.items(e), 0n)'%GO)
i=dr.index('def sold_num'); j=dr.index('def drain_done')
dr=dr[:i]+'''def sold_num(+t: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {Nat.add(c, d) == Nat.add(a, b) : Nat}) -> T.Le(Nat.add(Nat.mul(t, b), Nat.mul(t, a)), Nat.add(Nat.mul(t, d), Nat.mul(t, c))):
  %A.mul_add(t, b, a) : T.Le(_, Nat.add(Nat.mul(t, d), Nat.mul(t, c)))
  %A.mul_add(t, d, c) : T.Le(Nat.mul(t, Nat.add(b, a)), _)
  %A.add_comm(a, b) : T.Le(Nat.mul(t, _), Nat.mul(t, Nat.add(d, c)))
  %A.add_comm(c, d) : T.Le(Nat.mul(t, Nat.add(a, b)), Nat.mul(t, _))
  A.mul_le_mul_l(t, Nat.add(a, b), Nat.add(c, d), A.le_of_eq(Nat.add(a, b), Nat.add(c, d), Equal.sym(Nat, Nat.add(c, d), Nat.add(a, b), e)))

'''+dr[j:]
dr=dr.replace('sold_num(Sl.sold_of(w)','sold_num(G.ticks_of(Fm.mk_of(e)), Sl.sold_of(w)')
def ones(name,ps,args,x,y):
    return '''def %s(+q: Ta.Of, %s, +it: Nat, +m: Nat, n: Nat, +i: Nat) -> {Co.ones_of(q, %s, it, m, n, i) == Co.ones_of(q, %s, it, m, n, i) : +List<Nat>}:
  match q n:
    case Ta.Of{+mk, +short} 0n:
      {==}
    case Ta.Of{+mk, +short} 1n++r:
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, it)), Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, %s)), C.when(Bool.not(Nat.is_eq(i, it)), Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, %s)), Co.ones_of(Ta.Of{mk, short}, %s, it, m, r, 1n+i), Co.ones_of(Ta.Of{mk, short}, %s, it, m, r, 1n+i), {==}, %s(Ta.Of{mk, short}, %s, it, m, r, 1n+i))

'''%(name,ps,x,y,x,y,x,y,name,args)
on='# ---- What a spot counts when only its state changes ----\n\n'+ones('head_ones','+item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat','item, quick, due, g','C.Head{True{}, item, quick, due, g}','C.Head{False{}, item, quick, due, g}')+ones('drain_ones','+quick: Bool, +side: Bool, +due: Dr.Due, +d: Dr.Due, +s: Nat','quick, side, due, d, s','C.Drain{True{}, quick, side, due, s}','C.Drain{False{}, quick, side, d, s}')+'''def idle_ones(+q: Ta.Of, +it: Nat, +m: Nat, n: Nat, +i: Nat) -> {Co.ones_of(q, C.Idle{True{}}, it, m, n, i) == Co.ones_of(q, C.Idle{False{}}, it, m, n, i) : +List<Nat>}:
  match q n:
    case Ta.Of{+mk, +short} 0n:
      {==}
    case Ta.Of{+mk, +short} 1n++r:
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, it)), 0n), C.when(Bool.not(Nat.is_eq(i, it)), 0n), Co.ones_of(Ta.Of{mk, short}, C.Idle{True{}}, it, m, r, 1n+i), Co.ones_of(Ta.Of{mk, short}, C.Idle{False{}}, it, m, r, 1n+i), {==}, idle_ones(Ta.Of{mk, short}, it, m, r, 1n+i))

'''
body='# A belt or a sleeping block of the print is updated: the print stands as before, and its numbers are what a tick may do.\n# The heads that carry something, the makers and the phase conveyors are in GenAutoCall.\n\n'+fix(dfn('fuel_more'))+on+'# ---- A belt ----\n\n'+fix(dfn('belt_as'))+dfn('empty_row')+hd+dd+idd+fix(dfn('head_put'))+dr+fix(sec('# ---- A belt nobody uses','# ---- The two ends of a phase'))+fix(dfn('after_more'))
use=[l for l in imp]
use+=['import ./GenAutoFirm.bend as Fm']
keep=[]
for l in sorted(set(use)):
    a=l.split(' as ')
    if len(a)==1: 
        continue
    if re.search(r'(?<![A-Za-z_.])%s\.'%a[1],body): keep.append(l)
open('/home/user/mindustry-wiki/model/GenAutoVisit.bend','w').write('import Base\n'+'\n'.join(keep)+'\n\n'+body.rstrip()+'\n')
