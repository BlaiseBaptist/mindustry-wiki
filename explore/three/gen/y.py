from zed import *
from x import SI,DRW,OUTL
import x as X
import re
src=open('../../../model/Blocks.bend').read()
blk=src[src.index('type Cell is Data:'):].split('\n\n')[0]
ctrs=[]
for l in blk.split('\n')[1:]:
    m=re.match(r'(\w+)\{(.*)\}$',l.strip())
    if m and m[1]!='Belt': ctrs.append(f"B.{m[1]}{{{', '.join('+q%d'%i for i in range(len(m[2].split(':'))-1))}}}")
W0=X.W0; H='set_out(e, z, rest)'
out='''
# ---- From what a belt's update leaves to the next facts ----

def awake_no(+nap: Nat, +nz: {nap == 0n : Nat}) -> {Nat.is_eq(nap, 60n) == False{} : Bool}:
  %Equal.sym(Nat, nap, 0n, nz) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

def belt_set(+i: Nat, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work) -> {B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, i, w) == B.settle(i, B.Moved{B.Belt{load, low, nap}, w}) : B.Work}:
  {==}

def one_more(n: Nat, +some: T.Le(1n, n)) -> Sigma<&2, &2, Nat, +k => {n == 1n+k : Nat}>:
  match n:
    case 0n:
      Empty.absurd(Sigma<&2, &2, Nat, +k => {0n == 1n+k : Nat}>, A.false_true(some))
    case 1n++k:
      (k, {==})

def step_down(r: Nat, +q: Nat, +far: T.Le(q, A.pred(r)), +some: T.Le(1n, r)) -> T.Le(1n+q, r):
  match r:
    case 0n:
      Empty.absurd(T.Le(1n+q, 0n), A.false_true(some))
    case 1n+k:
      far

def rear_some(+many: Nat, -low: U32, +r: Nat, +some: T.Le(1n, many), x: St.OneOf(M.Both(T.Le(1n, many), T.Le(1n, r)), M.Both({many == 0n : Nat}, {low == M.one() : U32}))) -> T.Le(1n, r):
  match x:
    case Inl{y}:
      (a, b) = y
      b
    case Inr{y}:
      (a, b) = y
      not_none(many, T.Le(1n, r), some, a)

'''
for b in SI:
    D=SI[b]; i=D['i']; T3=f'Con{{{i}n, rest}}'; ff=lambda x: f'facts_{x}(e, 1n+f, z, {T3}, facts)'; S=f'z_{b}(z)'; N=b.capitalize(); c,j=D['c'],D['j']
    P=f'{N}Out' if b in DRW else f'{N}Sold'; VALV=f'{b}_valves' if b in DRW else f'{b}_doors'
    OV=f"e_o(e), {D['v']}(e)"; IT=f"M.{D['it']}{{}}"
    HD=f'+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})'
    PB='+load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due'
    ROW=f'Dr.Row({OV}, {c}n, {IT}, d, load)'
    COMMON=f'+row: {ROW}, +lw: {{low == Dr.lowest(load) : U32}}, +nz: {{nap == 0n : Nat}}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), {j}n, {c}n))'
    TPL=f'~Here, ~h => n => w => {P}(h, n, w), ~h => {b}_site(h)'
    TPL2=TPL+f', ~+h => +n => +w => +i => {VALV}(h, n, w, i), ~+h => +n => +w => +v => +i => l => {b}_pass(h, n, w, v, i, l)'
    LAST=f'M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due({S})))), Dr.Alive(d))'
    HELD=lambda w:f'Dr.Held({b}_site({H}), {c}n, {j}n, d, {w})'
    GO=lambda w:f'Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{{load, low, nap}}, {i}n, {w}))'
    GO0=lambda w:f'Holds(e, f, B.requeue(False{{}}, B.Belt{{load, low, nap}}, {i}n, {w}))'
    WAKE=lambda w:f'  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{{}}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{{load, low, nap}}, {i}n, {w}))\n'
    NEW='Strip{load, low, nap, d}'
    some=f'+some: T.Le(1n, Dr.many(s_due({S})))'
    if b in DRW:
        VARS='+x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides'
        WW=f'{b}_work({H}, x, y, u, g1, g2, g7)'
        SUM=f'{N}Sum({H}, Dr.many(d), x, y, u)'
        z2=zw(**{q:f'{b}_to(z_{q}(z), {w})' for q,w in zip('abc','xyu')},f1='g1',f2='g2',f7='g7',**{b:NEW},done=f'Con{{{i}n, z_done(z)}}')
        AR='e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top'
        order={'coal':'yuyx','sand':'yuxy'}[b]; qq=dict(x='a',y='b',u='c')
        cell=lambda v: f'smelt({b}_to(z_{qq[v]}(z), 1n+{v}))'
        gt=lambda v: f'B.taken(B.guard(Nat.is_lt({v}, 10n), {cell(v)}))'
        ch=['False{}']
        for v in reversed(order): ch.insert(0,f'Bool.or({gt(v)}, {ch[0]})')
        nn=['no0']; pre=f'  +no0 = {{no : {{{ch[0]} == False{{}} : Bool}}}}\n'
        for k in range(1,4): pre+=f'  +no{k} = {{or_right({gt(order[k-1])}, {ch[k]}, no{k-1}) : {{{ch[k]} == False{{}} : Bool}}}}\n'
        for v in 'xyu':
            k=order.index(v)
            pre+=f'  +a{v} = {{guard_no({v}, Nat.is_lt({v}, 10n), {cell(v)}, {{==}}, or_left({gt(v)}, {ch[k+1]}, no{k})) : T.Le(10n, {v})}}\n'
        pre=pre.replace('+ay = ','+ay = ')
        out+=f'''def {b}_stuck({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}, k: Sigma<&2, &2, Nat, +k => {{Dr.many(d) == 1n+k : Nat}}>, +no: {{Mo.any(Dr.doors({b}_site({H})), B.cells_of({WW}), {IT}) == False{{}} : Bool}}) -> Facts(e, f, {z2}, rest):
  (+n, mn) = k
{pre}  {b}_jam({AR}, gear, n, mn, ax, ay, au)

def {b}_fin({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}, x0: Either<&1, &1, {LAST}, {HELD(WW)}>) -> {GO0(WW)}:
  match x0:
    case Inl{{h}}:
      (far, al) = h
      ({z2}, (rest, ({{==}}, (gear, {b}_go({AR}, far)))))
    case Inr{{h}}:
      (dj, h1) = h
      (+one, no) = h1
      ({z2}, (rest, ({{==}}, (gear, {b}_stuck(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, one_more(Dr.many(d), one), no)))))

'''
        un='''  (+x, i1) = i
  (+y, i2) = i1
  (+u, i3) = i2
  (+g1, i4) = i3
  (+g2, i5) = i4
  (+g7, i6) = i5
  (eq0, s0) = i6
  +eq = eq0
  +s = s0
'''
        fin=f'{b}_end(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top,'
        m='z_%s(z)'
        cs=f'items(p_{b}(z_a(z)), p_{b}(z_b(z)), p_{b}(z_c(z)), Dr.many(s_due({S})))'
        lim=lambda q:f'potok_{b}(e_t(e), e_p{q}(e), z_{q}(z), {ff(q)})'
        P0=f'(p_{b}(z_a(z)), (p_{b}(z_b(z)), (p_{b}(z_c(z)), (z_f1(z), (z_f2(z), (z_f7(z), ({{==}}, ({lim("a")}, ({lim("b")}, ({lim("c")}, (A.le_refl({cs}), A.le_refl({cs}))))))))))))'
    else:
        num,k,held,spare=OUTL[b]
        VARS='+sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides'
        WW=f'{b}_sale({H}, sd, g1, g2, g7)'
        SUM=f'{{Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due({S}))) : Nat}}'
        z2=zw(f1='g1',f2='g2',f7='g7',**{b:NEW},done=f'Con{{{i}n, z_done(z)}}',sold='sd',**{'v'+num:'True{}'})
        AR='e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top'
        oa=f'e, {k}, {S}, z_v{num}(z), z_l{num}(z), {held}, {spare}, Or.tally({T3}, {num}n), {ff("o"+num)}'
        out+=f'''def {b}_fin({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}, {some}, x0: Either<&1, &1, {LAST}, {HELD(WW)}>) -> {GO0(WW)}:
  match x0:
    case Inl{{h}}:
      (far, al) = h
      ({z2}, (rest, ({{==}}, (gear, {b}_go({AR}, some, step_down(Dr.rear(s_due({S})), Dr.rear(d), far, rear_some(Dr.many(s_due({S})), s_low({S}), Dr.rear(s_due({S})), some, outlet_low({oa}))), al)))))
    case Inr{{h}}:
      (dj, h1) = h
      (one, no) = h1
      Empty.absurd(Holds(e, f, B.requeue(False{{}}, B.Belt{{load, low, nap}}, {i}n, {WW})), A.true_false(no))

'''
        un='''  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq0, s0) = i4
  +eq = eq0
  +s = s0
'''
        fin=f'{b}_end(e, f, z, rest, gear, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, some,'
        P0='(z_sold(z), (z_f1(z), (z_f2(z), (z_f7(z), ({==}, {==})))))'
    ex=', '+some if b in OUTL else ''
    out+=f'''def {b}_end({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}{ex}, x0: Either<&1, &1, {LAST}, {HELD(WW)}>) -> {GO(WW)}:
{WAKE(WW)}  {fin.replace('_end(','_fin(')} x0)

'''
    LEFT=lambda r: f"Dr.Left({TPL}, {H}, {OV}, {c}n, {j}n, A.pred(Dr.rear(s_due({S}))), {r})"
    out+=f'''def {b}_open({HD}, {PB}, +w: B.Work, {COMMON}, {some}, i: {P}({H}, Dr.many(d), w), x0: Either<&1, &1, {LAST}, {HELD('w')}>) -> {GO('w')}:
{un}  %Equal.sym(B.Work, w, {WW}, eq) : {GO('_')}
  {fin}
    (%eq : Either<&1, &1, {LAST}, {HELD('_')}>
      x0))

def {b}_split({HD}, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, {some}, x: {LEFT('B.Moved{B.Belt{load, low, nap}, w}')}) -> Holds(e, f, B.settle({i}n, B.Moved{{B.Belt{{load, low, nap}}, w}})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set({i}n, load, low, nap, w) : Holds(e, f, _)
  {b}_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, some, i, x6)

def {b}_ends({HD}, {some}, r: B.Moved, x: {LEFT('r')}) -> Holds(e, f, B.settle({i}n, r)):
  match r x:
    case B.Moved{{B.Belt{{+load, +low, +nap}}, +w}} y:
      {b}_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y)
'''+''.join(f"    case B.Moved{{{k_}, +w}} y:\n      Empty.absurd(Holds(e, f, B.settle({i}n, B.Moved{{{k_.replace('+','')}, w}})), y)\n" for k_ in ctrs)+'\n'
    front={'coal':1,'sand':2,'out':13,'side':14}[b]
    ROLL=lambda ld:f"B.roll({ld}, s_nap({S}), {D['w']}, M.one(), plan(e), e_k(e), B.Lane{{{i}n, Some{{{front}n}}, Game.North{{}}}}, {W0})"
    LAA=f'{OV}, {c}n, {j}n, {IT}, {S}, {ff(b)}'
    VIS=f'B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0})'
    DZ_=f'M.doze(Nat.is_lt(s_nap({S}), 60n), s_nap({S}))'
    out+=f'''def {b}_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {{B.requeue(Nat.is_eq({DZ_}, 60n), B.Belt{{M.Empty{{}}, M.one(), {DZ_}}}, {i}n, {W0}) == B.settle({i}n, {ROLL('M.Empty{}')}) : B.Work}}:
  {{==}}

def {b}_still({HD}, +no: {{Dr.many(s_due({S})) == 0n : Nat}}) -> Holds(e, f, B.settle({i}n, {ROLL(f's_load({S})')})):
  %Equal.sym(M.Load, s_load({S}), M.Empty{{}}, bare_row({OV}, {c}n, {IT}, s_due({S}), s_load({S}), lane_row({LAA}), no)) : Holds(e, f, B.settle({i}n, {ROLL('_')}))
  %{b}_bare(e, z, rest) : Holds(e, f, _)
  {b}_empty(e, f, z, rest, gear, facts, no, {DZ_}, Nat.is_eq({DZ_}, 60n), {{==}})

def {b}_start({HD}) -> {P}({H}, Dr.many(s_due({S})), {W0}):
  {P0}

def {b}_left({HD}, {some}) -> {LEFT(ROLL(f's_load({S})'))}:
  Dr.roll_is({TPL2}, s_load({S}), s_due({S}), e_o(e), e_g(e), {D['w']}, {D['v']}(e), {c}n, {j}n, gear_{D['sp']}(e, gear), gear_{D['wd']}(e, gear), {H}, s_nap({S}), {W0}, some,
    lane_row({LAA}), lane_tall({LAA}), {b}_start(e, f, z, rest, gear, facts))

def {b}_rolls({HD}, x: St.OneOf({{Dr.many(s_due({S})) == 0n : Nat}}, T.Le(1n, Dr.many(s_due({S}))))) -> Holds(e, f, B.settle({i}n, {ROLL(f's_load({S})')})):
  match x:
    case Inl{{+no}}:
      {b}_still(e, f, z, rest, gear, facts, no)
    case Inr{{+some}}:
      {b}_ends(e, f, z, rest, gear, facts, some, {ROLL(f's_load({S})')}, {b}_left(e, f, z, rest, gear, facts, some))

def {b}_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {{B.settle({i}n, {ROLL(f's_load({S})')}) == {VIS} : B.Work}}:
  {{==}}

def {b}_visit({HD}) -> Holds(e, f, {VIS}):
  %{b}_seen(e, f, z, rest) : Holds(e, f, _)
  {b}_rolls(e, f, z, rest, gear, facts, none_or(s_due({S})))

'''
for i,nn in ((11,'n11'),(12,'n12')):
    T3=f'Con{{{i}n, rest}}'; HD=f'+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})'
    VIS=f'B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0})'
    DZ_=f'M.doze(Nat.is_lt(z_{nn}(z), 60n), z_{nn}(z))'
    out+=f'''def {nn}_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {{B.requeue(Nat.is_eq({DZ_}, 60n), B.Belt{{M.Empty{{}}, M.one(), {DZ_}}}, {i}n, {W0}) == {VIS} : B.Work}}:
  {{==}}

def {nn}_visit({HD}) -> Holds(e, f, {VIS}):
  %{nn}_seen(e, z, rest) : Holds(e, f, _)
  {nn}_empty(e, f, z, rest, gear, facts, {DZ_}, Nat.is_eq({DZ_}, 60n), {{==}})

'''
for i in (13,14):
    T3=f'Con{{{i}n, rest}}'; HD=f'+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})'
    VIS=f'B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0})'
    z2=zw(done=f'Con{{{i}n, z_done(z)}}')
    ff=lambda x: f'facts_{x}(e, 1n+f, z, {T3}, facts)'
    fc={x:ff(x) for x in FN}; fc['ord']=f'idle_{i}(f, z, rest, {ff("ord")})'
    out+=f'''def sink{i}_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {{work_at({z2}, rest) == {VIS} : B.Work}}:
  {{==}}

def sink{i}_visit({HD}) -> Holds(e, f, {VIS}):
  %sink{i}_seen(e, z, rest) : Holds(e, f, _)
  ({z2}, (rest, ({{==}}, (gear, {tup([fc[x] for x in FN])}))))

'''
open('y.bend','w').write(out)
