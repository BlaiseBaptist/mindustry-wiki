from zed import *
from p import LN
import re
SI={'coal':dict(i=8,it='Coal',v='e_v',c=5,j=12,w='43003360',sp='fast',wd='wide',key='n8'),'sand':dict(i=9,it='Sand',v='e_v',c=5,j=12,w='43003360',sp='fast',wd='wide',key='n9'),
    'out':dict(i=6,it='Silicon',v='e_v',c=5,j=12,w='43003360',sp='fast',wd='wide',key='n6'),'side':dict(i=10,it='Silicon',v='e_u',c=12,j=28,w='18790482',sp='slow',wd='broad',key='n10')}
out='''
# ---- Visits to the belts ----

# The print before a visit.
def set_out(+e: Env, +z: Z, +rest: +List<Nat>) -> Here:
  Here{e, z, rest}

def none_or(d: Dr.Due) -> St.OneOf({Dr.many(d) == 0n : Nat}, T.Le(1n, Dr.many(d))):
  match d:
    case Dr.D0{}:
      Inl{{==}}
    case Dr.D1{e}:
      Inr{{==}}
    case Dr.D2{e, f}:
      Inr{{==}}
    case Dr.D3{e, f, h}:
      Inr{{==}}

def none_rear(d: Dr.Due, +no: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      Empty.absurd({e == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, no)))
    case Dr.D2{e, f}:
      Empty.absurd({f == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, no)))
    case Dr.D3{e, f, h}:
      Empty.absurd({h == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, no)))

def up_one(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(a, 1n+b):
  A.le_trans(a, b, 1n+b, h, A.le_succ(b))

def not_none(+n: Nat, -R: Data, +some: T.Le(1n, n), +no: {n == 0n : Nat}) -> R:
  Empty.absurd(R, A.false_true((%no : T.Le(1n, _)
    some)))

def alive_far(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, +row: Dr.Row(o, v, c, it, d, load), +cc: T.Le(1n, c), +al: Dr.Alive(d), +some: T.Le(1n, Dr.many(d))) -> T.Le(1n, Dr.rear(d)):
  match d load:
    case Dr.D0{} l:
      Empty.absurd(T.Le(1n, 0n), A.false_true(some))
    case Dr.D1{+e} l:
      al
    case Dr.D2{+e, +f} M.Two{+a, +p, +b, +q}:
      +g = {Dr.gap2(o, v, c, it, a, p, b, q, e, f, row) : T.Le(Nat.add(e, c), f)}
      '''+L('1 <= f',[('e+c <= f','g'),('1 <= c','cc')],{})+'''
    case Dr.D3{+e, +f, +h} M.Three{+a, +p, +b, +q, +k, +r}:
      +g = {Dr.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row) : T.Le(Nat.add(f, c), h)}
      '''+L('1 <= h',[('f+c <= h','g'),('1 <= c','cc')],{})+'''
    case Dr.D2{+e, +f} M.Empty{}:
      Empty.absurd(T.Le(1n, f), row)
    case Dr.D2{+e, +f} M.One{a, p}:
      Empty.absurd(T.Le(1n, f), row)
    case Dr.D2{+e, +f} M.Three{a, p, b, q, k, r}:
      Empty.absurd(T.Le(1n, f), row)
    case Dr.D3{+e, +f, +h} M.Empty{}:
      Empty.absurd(T.Le(1n, h), row)
    case Dr.D3{+e, +f, +h} M.One{a, p}:
      Empty.absurd(T.Le(1n, h), row)
    case Dr.D3{+e, +f, +h} M.Two{a, p, b, q}:
      Empty.absurd(T.Le(1n, h), row)

def roof_is(n: Nat, +j: Nat, +c: Nat) -> {Dr.roof(1n+n, j, c) == Nat.add(Nat.mul(n, c), j) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.trans(Nat, Nat.add(Dr.roof(1n+m, j, c), c), Nat.add(Nat.add(Nat.mul(m, c), j), c), Nat.add(Nat.add(c, Nat.mul(m, c)), j),
        Equal.cong(Nat, Nat, w => Nat.add(w, c), Dr.roof(1n+m, j, c), Nat.add(Nat.mul(m, c), j), roof_is(m, j, c)),
        turn_sum(Nat.mul(m, c), j, c))

def turn_sum(+x: Nat, +j: Nat, +c: Nat) -> {Nat.add(Nat.add(x, j), c) == Nat.add(Nat.add(c, x), j) : Nat}:
  A.le_antisym(Nat.add(Nat.add(x, j), c), Nat.add(Nat.add(c, x), j), '''+L('(x+j)+c <= (c+x)+j',[],{})+', '+L('(c+x)+j <= (x+j)+c',[],{})+''')

def roof_five(+n: Nat, +f: Nat, +le: T.Le(f, Dr.roof(1n+n, 12n, 5n))) -> T.Le(f, Nat.add(12n, Nat.mul(5n, n))):
  A.le_trans(f, Nat.add(Nat.mul(n, 5n), 12n), Nat.add(12n, Nat.mul(5n, n)), (%roof_is(n, 12n, 5n) : T.Le(f, _)
      le), (%A.mul_comm(5n, n) : T.Le(Nat.add(_, 12n), Nat.add(12n, Nat.mul(5n, n)))
      '''+L('x+12 <= 12+x',[],dict(x='Nat.mul(5n, n)'))+'''))

def or_left(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

def or_right(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(h))

def guard_no(+x: Nat, b: Bool, -c: B.Cell, +e: {Nat.is_lt(x, 10n) == b : Bool}, +h: {B.taken(B.guard(b, c)) == False{} : Bool}) -> T.Le(10n, x):
  match b:
    case False{}:
      A.le_of_lt_false(x, 10n, e)
    case True{}:
      Empty.absurd(T.Le(10n, x), A.true_false(h))

def kept_same(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +si2: Nat, +le: T.Le(si, si2), +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did, left, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_trans(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 117n), Nat.add(Nat.mul(40n, si2), 117n), x,
        A.add_le_add_r(Nat.mul(40n, si), Nat.mul(40n, si2), 117n, A.mul_le_mul_l(40n, si, si2, le)))

def timer_yes(fire: Bool, seen: Bool, +made: Nat, -r: Nat) -> Timer(fire, seen, made, True{}, r):
  match fire seen:
    case True{} True{}:
      Inr{Inl{{==}}}
    case True{} False{}:
      Unit{}
    case False{} True{}:
      Unit{}
    case False{} False{}:
      Unit{}

def stall_on(+s: Nat, +w: Nat, +cx: Nat, +sx: Nat, +cx2: Nat, +sx2: Nat, +c: T.Le(cx2, cx), +d: T.Le(sx2, sx), x: Stall(s, w, cx, sx)) -> Stall(s, w, cx2, sx2):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{A.le_trans(cx2, cx, 1037n, c, y)}}
    case Inr{Inr{y}}:
      Inr{Inr{A.le_trans(sx2, sx, 597n, d, y)}}

def phase_no(v: Bool, +l: Nat, +many: Nat, +ah: Nat, +some: T.Le(1n, many), x: Phase(v, l, many, ah)) -> {l == 0n : Nat}:
  match v:
    case True{}:
      x
    case False{}:
      phase_no2(l, many, ah, some, x)

def phase_none(v: Bool, +l: Nat, +many: Nat, +ah: Nat, -ah2: Nat, +no: {many == 0n : Nat}, x: Phase(v, l, many, ah)) -> Phase(v, l, many, ah2):
  match v:
    case True{}:
      x
    case False{}:
      Inl{no}

'''
# order helper defs
def move(out,a,b):
    i=out.index(f'def {a}('); j=out.index('\n\ndef ',i)+2
    d=out[i:j]; out=out[:i]+out[j:]
    k=out.index(f'def {b}('); return out[:k]+d+out[k:]
out=move(out,'turn_sum','roof_is')
out=out.replace('def phase_no(','''def phase_no2(+l: Nat, +many: Nat, +ah: Nat, +some: T.Le(1n, many), x: St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ah)))) -> {l == 0n : Nat}:
  match x:
    case Inl{y}:
      not_none(many, {l == 0n : Nat}, some, y)
    case Inr{y}:
      (z, w) = y
      z

def phase_no(''',1)
out+='''# Seen by the tick: the deadline of the last item is one less, or was for this one.
def draw_seen(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +far: T.Le(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s)))), +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32},
  x: Drawing(e, p, full, a, h, y, s, ah)) -> Drawing(e, p, full, a, h, y2, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s2)), y2, le,
        St.line_less(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), A.le_trans(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s))), Dr.rear(s_due(s)), far, Cr.pred_le(Dr.rear(s_due(s)))), g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s2)), y2, le,
        St.line_seen(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), far, g)), low)}

# A stuck belt with 1 + n items, and 30 in the smelters.
def draw_jams(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +n: Nat, +fits: St.Fits(e_m(e), e_owed(e), p, full), +top: T.Le(Dr.rear(s_due(s2)), Nat.add(12n, Nat.mul(5n, n))), +much: T.Le(Nat.mul(p, Nat.add(31n, n)), y2),
  +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32}, x: Drawing(e, p, full, a, h, y, s, ah)) -> Drawing(e, p, full, a, h, y2, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, 7n, Dr.rear(s_due(s)), n, Dr.rear(s_due(s2)), fits, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s)), y2, le, g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, 8n, Dr.rear(s_due(s)), n, Dr.rear(s_due(s2)), fits, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 8n, Dr.rear(s_due(s)), y2, le, g)), low)}

'''
OUTL={'out':('6','2n',"Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z))))","Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z)))))"),'side':('10','1n','Nat.mul(34n, p_made(z_c(z)))','Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z))))')}
DRW={'coal':('ci',40,1237,'e_ac','e_hc','coal_x','gear_fits_c'),'sand':('si',20,697,'e_as_','e_hs','sand_x','gear_fits_s')}
W0='B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}'
def sub(t,z2,T2,n): return re.sub(r'\b(z|todo|n)\b',lambda m:{'z':z2,'todo':T2,'n':n}[m[1]],t)
FD=dict(C.FACTS)
def emit(name,head,z2,T2,fc,ff,pre=''):
    """split into one lemma per changed fact"""
    o=''
    args=', '.join(re.findall(r'[+-]?(\w+):',re.sub(r'\{[^{}]*\}|\([^()]*\)','',re.sub(r'\{[^{}]*\}|\([^()]*\)','',re.sub(r'\([^()]*\)','',head[1:-1])))))
    for x in FN:
        if fc[x]==ff(x): continue
        o+=f'def {name}_{x}{head} -> {sub(FD[x],z2,T2,"f")}:\n{pre}  {fc[x]}\n\n'
        fc[x]=f'{name}_{x}({args})'
    o+=f'def {name}{head} -> Facts(e, f, {z2}, {T2}):\n  '+tup([fc[x] for x in FN])+'\n\n'
    return o,args
# ---- empty belts ----
for b in list(SI)+['n11','n12']:
    real=b in SI
    i=SI[b]['i'] if real else int(b[1:]); T3=f'Con{{{i}n, rest}}'; ff=lambda x: f'facts_{x}(e, 1n+f, z, {T3}, facts)'
    nap=f's_nap(z_{b}(z))' if real else f'z_{b}(z)'
    NP=f'M.doze(Nat.is_lt({nap}, 60n), {nap})'
    if real:
        S=f'z_{b}(z)'; D=SI[b]; OV=f"e_o(e), {D['v']}(e), {D['c']}n"
        NO=f', +no: {{Dr.many(s_due({S})) == 0n : Nat}}'; NEW=f'Strip{{M.Empty{{}}, M.one(), dz, s_due({S})}}'
    else: NO='';NEW='dz'
    for how,done,T2 in (('up',f'Con{{{i}n, z_done(z)}}','rest'),('nap','z_done(z)','M.swap(rest)')):
        z2=zw(**{b:NEW,'done':done})
        od=f'ord_in_%s'
        fc={x:ff(x) for x in FN}
        TL=lambda j: f'Or.tally({T2}, {j}n)'
        AT=lambda j: '{==}' if False else (f'A.le_refl(Or.tally(rest, {j}n))' if how=='up' else f'is_same({TL(j)}, Or.tally(rest, {j}n), Or.count_swap(rest, {j}n))')
        for nm,j,bb in (('ci',8,'coal'),('si',9,'sand')):
            _,p_,full,aa,hh,xx,fits=DRW[bb]
            Y_=f'Nat.add({xx}(z), works(z))'
            if bb==b: fc[nm]=(f'draw_seen(e, {p_}n, {full}n, {aa}(e), {hh}(e), {Y_}, {Y_}, z_{bb}(z), {NEW}, Or.tally({T3}, {j}n), {TL(j)}, A.le_refl({Y_}), '
                f'(%Equal.sym(Nat, Dr.rear(s_due({S})), 0n, none_rear(s_due({S}), no)) : T.Le(_, A.pred(_))\n    {{==}}), {{==}}, {ff(nm)})')
            elif how=='nap': fc[nm]=f'draw_on(e, {p_}n, {full}n, {aa}(e), {hh}(e), {Y_}, {Y_}, z_{bb}(z), Or.tally({T3}, {j}n), {TL(j)}, A.le_refl({Y_}), {AT(j)}, {ff(nm)})'
        for Dn in ('out','side'):
            num,k,held,spare=OUTL[Dn]; o_='o'+num
            oa=f'e, {k}, z_{Dn}(z), z_v{num}(z), z_l{num}(z), {held}, {spare}, Or.tally({T3}, {num}n), {ff(o_)}'
            if Dn==b: fc[o_]=f'(Inr{{(no, {{==}})}}, (outlet_pot({oa}), (phase_none(z_v{num}(z), z_l{num}(z), Dr.many(s_due({S})), Or.tally({T3}, {num}n), {TL(int(num))}, no, outlet_phase({oa})), outlet_lag({oa}))))'
            elif how=='nap': fc[o_]=f'(outlet_low({oa}), (outlet_pot({oa}), (phase_on(z_v{num}(z), z_l{num}(z), Dr.many(s_due(z_{Dn}(z))), Or.tally({T3}, {num}n), {TL(int(num))}, {AT(int(num))}, outlet_phase({oa})), outlet_lag({oa}))))'
        if real:
            la=f"{OV}, {D['j']}n, M.{D['it']}{{}}, {S}, {ff(b)}"
            fc[b]=(f"((%bare_row({OV}, M.{D['it']}{{}}, s_due({S}), s_load({S}), lane_row({la}), no) : Dr.Row({OV}, M.{D['it']}{{}}, s_due({S}), _)\n    lane_row({la})), (lane_tall({la}), Inl{{no}}))")
        O_=f'f, z, rest, {NEW}, {ff("ord")}'
        if how=='up': fc['ord']=f'awake_{i}({O_}, (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{{}}, zz) : T.Le(M.ones(_), 0n)\n    {{==}}))'
        else: fc['ord']=f'asleep_{i}({O_}, (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{{}}, zz) : T.Le(1n, M.ones(_))\n    {{==}}), ones_le(Nat.is_eq(dz, 60n)))'
        BB='False{}' if how=='up' else 'True{}'
        head=f'(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, {T3}){NO}, +dz: Nat, +zz: {{Nat.is_eq(dz, 60n) == {BB} : Bool}})'
        o,_=emit(f'{b}_{how}',head,z2,T2,fc,ff); out+=o
    FA='e, f, z, rest, facts, '+('no, ' if real else '')+'dz, zz'
    CELL='B.Belt{M.Empty{}, M.one(), dz}'
    G=lambda a:f'Holds(e, f, B.requeue({a}, {CELL}, {i}n, {W0}))'
    out+=f'''def {b}_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3}){NO}, +dz: Nat, b: Bool, +zz: {{Nat.is_eq(dz, 60n) == b : Bool}}) -> {G('b')}:
  match b:
    case False{{}}:
      ({zw(**{b:NEW,'done':f'Con{{{i}n, z_done(z)}}'})}, (rest, ({{==}}, (gear, {b}_up({FA})))))
    case True{{}}:
      ({zw(**{b:NEW})}, (M.swap(rest), ({{==}}, (gear, {b}_nap({FA})))))

'''
# ---- belts with items ----
for b in SI:
    D=SI[b]; i=D['i']; T3=f'Con{{{i}n, rest}}'; ff=lambda x: f'facts_{x}(e, 1n+f, z, {T3}, facts)'; S=f'z_{b}(z)'; N=b.capitalize()
    OVC=f"e_o(e), {D['v']}(e), {D['c']}n"; IT=f"M.{D['it']}{{}}"; H='set_out(e, z, rest)'
    NEW='Strip{load, low, nap, d}'
    PB='+load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due'
    ROW=f'Dr.Row({OVC}, {IT}, d, load)'
    COMMON=f'+row: {ROW}, +lw: {{low == Dr.lowest(load) : U32}}, +nz: {{nap == 0n : Nat}}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), {D["j"]}n, {D["c"]}n))'
    laneN=f'(row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), {D["j"]}n, {D["c"]}n), top), Inr{{nz}}))'
    ordN=f'awake_{i}(f, z, rest, {NEW}, {ff("ord")}, (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)\n    {{==}}))'
    if b in DRW:
        nm,p_,full,aa,hh,xx,fits=DRW[b]
        SUM=f'{N}Sum({H}, Dr.many(d), x, y, u)'; sg=lambda k: f'{b}sum_{k}({H}, Dr.many(d), x, y, u, s)'
        npots={q:f'{b}_to(z_{q}(z), {w})' for q,w in zip('abc','xyu')}
        z2=zw(**npots,f1='g1',f2='g2',f7='g7',**{b:NEW},done=f'Con{{{i}n, z_done(z)}}')
        for how in ('go','jam'):
            fc={x:ff(x) for x in FN}
            for q,k in zip('abc','abc'):
                PK=f'e_t(e), e_p{q}(e), z_{q}(z), {ff(q)}'
                fc[q]='('+(f'{sg(k)}, (potok_sand({PK})' if b=='coal' else f'potok_coal({PK}), ({sg(k)}')+f', (potok_craft({PK}), potok_shift({PK}))))'
            X1='coal_x(z)';X2=f'coal_x({z2})';Y1='sand_x(z)';Y2=f'sand_x({z2})'
            old=f'items(p_{b}(z_a(z)), p_{b}(z_b(z)), p_{b}(z_c(z)), Dr.many(s_due({S})))'; new='items(x, y, u, Dr.many(d))'
            down=f'A.add_le_add_r(Nat.mul({p_}n, {new}), Nat.mul({p_}n, {old}), lefts(z), A.mul_le_mul_l({p_}n, {new}, {old}, {sg("down")}))'
            up=f'A.add_le_add_r(Nat.mul({p_}n, {old}), Nat.mul({p_}n, {new}), lefts(z), A.mul_le_mul_l({p_}n, {old}, {new}, {sg("up")}))'
            c_,s_=(down,f'A.le_refl({Y1})') if b=='coal' else (f'A.le_refl({X1})',down)
            fc['stall']=f'stall_on(seens(z), works(z), {X1}, {Y1}, {X2}, {Y2}, {c_}, {s_}, {ff("stall")})'
            if b=='coal': fc['warm']=f'warm_on({{B.warm_of(e_k(e)) == True{{}} : Bool}}, {X2}, {X1}, {down}, {ff("warm")})'
            fc[b]=laneN
            YO=f'Nat.add({xx}(z), works(z))'; YN=f'Nat.add({xx}({z2}), works(z))'
            YL=f'A.add_le_add_r({xx}(z), {xx}({z2}), works(z), {up})'
            CM=f'e, {p_}n, {full}n, {aa}(e), {hh}(e), {YO}, {YN}, {S}, {NEW}, Or.tally({T3}, {i}n), Or.tally(rest, {i}n), {YL}'
            if how=='go': fc[nm]=f'draw_seen({CM}, far, lw, {ff(nm)})'; EX=f', +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due({S}))))'
            else:
                EX=f', +gear: Gear(e), +n: Nat, +mn: {{Dr.many(d) == 1n+n : Nat}}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)'
                sm=L('31+n <= x+y+u+w',[('1+n <= w','is_same(Dr.many(d), 1n+n, mn)'),('10 <= x','ax'),('10 <= y','ay'),('10 <= u','au')],dict(w='Dr.many(d)'))
                fc[nm]=(f'draw_jams({CM}, n, {fits}(e, gear), roof_five(n, Dr.rear(d), (%mn : T.Le(Dr.rear(d), Dr.roof(_, 12n, 5n))\n    top)), '
                  f'A.le_trans(Nat.mul({p_}n, Nat.add(31n, n)), Nat.mul({p_}n, {new}), {YN}, A.mul_le_mul_l({p_}n, Nat.add(31n, n), {new}, {sm}), more_yet(Nat.mul({p_}n, {new}), lefts(z), works(z))), lw, {ff(nm)})')
            fc['ord']=ordN
            head=f'(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, {T3}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, {PB}, +s: {SUM}, {COMMON}{EX})'
            o,_=emit(f'{b}_{how}',head,z2,'rest',fc,ff); out+=o
    else:
        num,k,held,spare=OUTL[b]; o_='o'+num
        out+=f'''# What the outlet's belt handed to the outside is sold.
def {N}Sold(+h: Here, +n: Nat, +w: B.Work) -> Data:
  {sigma([('sd','Nat'),('g1','B.Sides'),('g2','B.Sides'),('g7','B.Sides')],'M.Both({w == %s_sale(h, sd, g1, g2, g7) : B.Work}, {Nat.add(sd, n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_%s(h_z(h))))) : Nat})'%(b,b))}

'''
        ZZ='h_z(h)'
        BOd=', '.join(f'z_{x}({ZZ})' for x in 'abc')+', G1, G2, G7, '+', '.join(f'z_{x}({ZZ})' for x in ('coal','sand','out','side','n11','n12'))
        BO=lambda g: BOd.replace('G1, G2, G7',g)
        front=13 if b=='out' else 14
        sale=f'''def {b}_sale(+h: Here, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{{board({BO('g1, g2, g7')}), z_done({ZZ}), h_rest(h), sd, False{{}}, False{{}}}}

def {b}_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{{plan(h_e(y)), e_k(h_e(y)), {i}n, Some{{{front}n}}, Game.North{{}}, M.Silicon{{}}}}

'''
        out=out.replace(f"# What the outlet's belt handed to the outside is sold.\ndef {N}Sold",sale+f"# What the outlet's belt handed to the outside is sold.\ndef {N}Sold")
        PL='plan(h_e(h))'; KK='e_k(h_e(h))'; WS=lambda g: f'{b}_sale(h, sd, {g})'
        DOOR=f'Mo.outs(3n, {PL}, Some{{{front}n}}, B.part_at({PL}, Some{{{front}n}}), Game.North{{}}, B.From{{{i}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}, M.Silicon{{}})'
        GG=lambda w: f'{N}Sold(h, n, {w})'
        VAL='('+', ('.join(['Unit{}']*15)+', Unit{}'+')'*15
        TOT=f'Nat.add(z_sold({ZZ}), Dr.many(s_due(z_{b}({ZZ}))))'
        PA=f'+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +q: {{Nat.add(sd, 1n+n) == {TOT} : Nat}}'
        out+=f'''def {b}_gone({PA}, +d: Mo.Door, i: Mo.In(d, {DOOR})) -> {GG(f'Mo.land(d, M.Silicon{{}}, {KK}, {WS("g1, g2, g7")})')}:
  match i:
    case Inl{{e}}:
      %e : {GG(f'Mo.land(_, M.Silicon{{}}, {KK}, {WS("g1, g2, g7")})')}
      (1n+sd, (g1, (g2, (g7, ({{==}}, (%A.add_succ(sd, n) : {{_ == {TOT} : Nat}}
        q))))))
    case Inr{{e}}:
      Empty.absurd({GG(f'Mo.land(d, M.Silicon{{}}, {KK}, {WS("g1, g2, g7")})')}, e)

def {b}_flip({PA}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, f: Turned({BO('g1, g2, g7')}, ds), i: Mo.In(d, {DOOR}), end: {{v == Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({WS('g1, g2, g7')}, ds)) : B.Work}}) -> {GG('v')}:
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({WS('g1, g2, g7')}, ds)), end) : {GG('_')}
  %Equal.sym(+List<B.Cell>, ds, board({BO('j1, j2, j7')}), eq) : {GG(f"Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({WS('g1, g2, g7')}, _))")}
  {b}_gone(h, n, sd, j1, j2, j7, q, d, i)

def {b}_landed({PA}, +v: B.Work, l: Mo.Landing({PL}, {KK}, M.Silicon{{}}, {DOOR}, {WS('g1, g2, g7')}, v)) -> {GG('v')}:
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  {b}_flip(h, n, sd, g1, g2, g7, q, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), {BO('g1, g2, g7')}, ds, fl), i, end)

def {b}_doors(+h: Here, +n: Nat, +w: B.Work, i: {N}Sold(h, n, w)) -> Mo.Valves(Dr.parts_of({b}_site(h)), B.cells_of(w)):
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq, u) = i4
  %Equal.sym(B.Work, w, {WS('g1, g2, g7')}, eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  {VAL}

def {b}_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: {N}Sold(h, 1n+n, w), l: Dr.Passes({b}_site(h), w, v)) -> {GG('v')}:
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq, q) = i4
  {b}_landed(h, n, sd, g1, g2, g7, q, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{{}}, {DOOR}, _, v)
      l))

'''
        fc={x:ff(x) for x in FN}
        z2=zw(f1='g1',f2='g2',f7='g7',**{b:NEW},done=f'Con{{{i}n, z_done(z)}}',sold='sd',**{'v'+num:'True{}'})
        fc[b]=laneN; fc['ord']=ordN
        oa=f'e, {k}, {S}, z_v{num}(z), z_l{num}(z), {held}, {spare}, Or.tally({T3}, {num}n), {ff(o_)}'
        kk=k[0]
        pot=L(f'{kk}*(r2)+(hd+{kk}*(1)) <= sp+{kk}*(l)',[(f'{kk}*(r)+(hd+{kk}*(ov)) <= sp+{kk}*(l)',f'outlet_pot({oa})'),('1+r2 <= r','step')],dict(r2='Dr.rear(d)',r=f'Dr.rear(s_due({S}))',hd=held,sp=spare,l=f'z_l{num}(z)',ov=f'M.ones(z_v{num}(z))'))
        fc[o_]=f'({b}_low(e, load, low, d, row, lw, al, none_or(d)), ({pot}, (phase_no(z_v{num}(z), z_l{num}(z), Dr.many(s_due({S})), Or.tally({T3}, {num}n), some, outlet_phase({oa})), outlet_lag({oa}))))'
        for q in ('ab' if b=='out' else 'c'): fc['t'+q]=f'timer_yes(B.fire_of(e_k(e)), p_seen(z_{q}(z)), p_made(z_{q}(z)), Dr.rear(d))'
        env=dict(m='three(p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z)))',sd='z_sold(z)',s2='sd',w2='Dr.many(d)',w6='Dr.many(s_due(z_out(z)))',w10='Dr.many(s_due(z_side(z)))')
        wn='w6' if b=='out' else 'w10'
        new='(w2+w10+s2)' if b=='out' else '(w6+w2+s2)'
        fc['kept']=f'kept_same(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), silicon({z2}), '+L(f'm+(w6+w10+sd) <= m+{new}',[(f'sd+{wn} <= s2+w2',f'is_same(Nat.add(sd, Dr.many(d)), Nat.add(z_sold(z), Dr.many(s_due({S}))), q)')],env)+f', {ff("kept")})'
        head=f'(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, {T3}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, {PB}, +q: {{Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due({S}))) : Nat}}, {COMMON}, +some: T.Le(1n, Dr.many(s_due({S}))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due({S}))), +al: Dr.Alive(d))'
        out+=f'''def {b}_low(+e: Env, +load: M.Load, +low: U32, +d: Dr.Due, +row: {ROW}, +lw: {{low == Dr.lowest(load) : U32}}, +al: Dr.Alive(d), x: St.OneOf({{Dr.many(d) == 0n : Nat}}, T.Le(1n, Dr.many(d)))) ->
    St.OneOf(M.Both(T.Le(1n, Dr.many(d)), T.Le(1n, Dr.rear(d))), M.Both({{Dr.many(d) == 0n : Nat}}, {{low == M.one() : U32}})):
  match x:
    case Inl{{+y}}:
      Inr{{(y, (%Equal.sym(U32, low, Dr.lowest(load), lw) : {{_ == M.one() : U32}}
        %Equal.sym(M.Load, load, M.Empty{{}}, bare_row({OVC}, {IT}, d, load, row, y)) : {{Dr.lowest(_) == M.one() : U32}}
        {{==}}))}}
    case Inr{{+y}}:
      Inl{{(y, alive_far({OVC}, {IT}, d, load, row, {{==}}, al, y))}}

'''
        o,_=emit(f'{b}_go',head,z2,'rest',fc,ff); out+=o
out=out.replace('def coal_go_a(','''def more_yet(+x: Nat, +l: Nat, +w: Nat) -> T.Le(x, Nat.add(Nat.add(x, l), w)):
  '''+L('x <= (x+l)+w',[],{})+'\n\ndef coal_go_a(',1)
open('x.bend','w').write(out)
