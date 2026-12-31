from zed import *
from x import SI,DRW
import x as X
import re
CTRL=ctrs('Belt')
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

def pred_up(r: Nat, q: Nat, +h: T.Le(r, q)) -> T.Le(A.pred(r), A.pred(q)):
  match r q:
    case 0n +k:
      A.zero_le(A.pred(k))
    case 1n+m 0n:
      Empty.absurd(T.Le(m, 0n), A.false_true(h))
    case 1n+m 1n+k:
      h

def low_fit(+r: Nat, +q: Nat, +f: Nat, +far: T.Le(f, A.pred(r)), +fit: T.Le(r, q)) -> T.Le(f, A.pred(q)):
  A.le_trans(f, A.pred(r), A.pred(q), far, pred_up(r, q, fit))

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
    GT={'coal':[('gp','Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load)')],'sand':[('gp','Gb.Apart(e_gg(e), e_qq(e), e_pp(e), load)'),('yg','Gb.Young(e_y1(e), load)')],'out':[]}[b]
    COMMON+=''.join(f', +{n_}: {t_}' for n_,t_ in GT); GA=''.join(f', {n_}' for n_,_ in GT)
    LAST=f'M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due({S})))), Dr.Alive(d))'
    HELD=lambda w:f'Dr.Held({b}_site({H}), {c}n, {j}n, d, {w})'
    GO=lambda w:f'Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{{load, low, nap}}, {i}n, {w}))'
    GO0=lambda w:f'Holds(e, f, B.requeue(False{{}}, B.Belt{{load, low, nap}}, {i}n, {w}))'
    WAKE=lambda w:f'  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{{}}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{{load, low, nap}}, {i}n, {w}))\n'
    NEW=X.NEWF(b)
    some=f'+some: T.Le(1n, Dr.many(s_due({S})))'
    if b in DRW:
        VARS='+x: Nat, +y: Nat, +g: B.Sides'
        WW=f'{b}_work({H}, x, y, g)'
        SUM=f'{N}Sum({H}, Dr.many(d), x, y)'
        z2=zw(**{q:f'{b}_to(z_{q}(z), {w})' for q,w in zip('ab','xy')},f='g',**{b:NEW},done=f'Con{{{i}n, z_done(z)}}')
        AR='e, f, z, rest, gear, facts, x, y, g, load, low, nap, d, s, row, lw, nz, top'+GA
        order={'coal':'xy','sand':'yx'}[b]; qq=dict(x='a',y='b')
        cell=lambda v: f'smelt({b}_to(z_{qq[v]}(z), 1n+{v}))'
        gt=lambda v: f'B.taken(B.guard(Nat.is_lt({v}, 10n), {cell(v)}))'
        ch=['False{}']
        for v in reversed(order): ch.insert(0,f'Bool.or({gt(v)}, {ch[0]})')
        nn=['no0']; pre=f'  +no0 = {{no : {{{ch[0]} == False{{}} : Bool}}}}\n'
        for k in range(1,2): pre+=f'  +no{k} = {{or_right({gt(order[k-1])}, {ch[k]}, no{k-1}) : {{{ch[k]} == False{{}} : Bool}}}}\n'
        for v in 'xy':
            k=order.index(v)
            pre+=f'  +a{v} = {{guard_no({v}, Nat.is_lt({v}, 10n), {cell(v)}, {{==}}, or_left({gt(v)}, {ch[k+1]}, no{k})) : T.Le(10n, {v})}}\n'
        pre=pre.replace('+ay = ','+ay = ')
        out+=f'''def {b}_stuck({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}, k: Sigma<&2, &2, Nat, +k => {{Dr.many(d) == 1n+k : Nat}}>, +no: {{Mo.any(Dr.doors({b}_site({H})), B.cells_of({WW}), {IT}) == False{{}} : Bool}}) -> Facts(e, f, {z2}, rest):
  (+n, mn) = k
{pre}  {b}_jam({AR}, n, mn, ax, ay)

def {b}_fin({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}, x0: Either<&1, &1, {LAST}, {HELD(WW)}>) -> {GO0(WW)}:
  match x0:
    case Inl{{h}}:
      (far, al) = h
      ({z2}, (rest, ({{==}}, (gear, {b}_go({AR}, far)))))
    case Inr{{h}}:
      (dj, h1) = h
      (+one, no) = h1
      ({z2}, (rest, ({{==}}, (gear, {b}_stuck({AR}, one_more(Dr.many(d), one), no)))))

'''
        un='''  (+x, i1) = i
  (+y, i2) = i1
  (+g, i3) = i2
  (eq0, s0) = i3
  +eq = eq0
  +s = s0
'''
        fin=f'{b}_end({AR},'
        m='z_%s(z)'
        cs=f'items(p_{b}(z_a(z)), p_{b}(z_b(z)), Dr.many(s_due({S})))'
        lim=lambda q:f'potok_{b}(e_t(e), e_p{q}(e), z_{q}(z), {ff(q)})'
        P0=f'(p_{b}(z_a(z)), (p_{b}(z_b(z)), (z_f(z), ({{==}}, ({lim("a")}, ({lim("b")}, (A.le_refl({cs}), A.le_refl({cs}))))))))'
    else:
        VARS='+sd: Nat, +g: B.Sides'
        WW=f'{b}_sale({H}, sd, g)'
        SUM=f'{{Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due({S}))) : Nat}}'
        z2=zw(f='g',**{b:NEW},done=f'Con{{{i}n, z_done(z)}}',sold='sd',v='True{}')
        AR='e, f, z, rest, gear, facts, sd, g, load, low, nap, d, s, row, lw, nz, top'
        oa=X.OARGS(T3)+', '+ff('o4')
        out+=f'''def {b}_fin({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}, {some}, x0: Either<&1, &1, {LAST}, {HELD(WW)}>) -> {GO0(WW)}:
  match x0:
    case Inl{{h}}:
      (far, al) = h
      ({z2}, (rest, ({{==}}, (gear, {b}_go({AR}, low_fit(Dr.rear(s_due({S})), s_room({S}), Dr.rear(d), far, outlet_fit({oa})))))))
    case Inr{{h}}:
      (dj, h1) = h
      (one, no) = h1
      Empty.absurd(Holds(e, f, B.requeue(False{{}}, B.Belt{{load, low, nap}}, {i}n, {WW})), A.true_false(no))

'''
        un='''  (+sd, i1) = i
  (+g, i2) = i1
  (eq0, s0) = i2
  +eq = eq0
  +s = s0
'''
        fin=f'{b}_end({AR}, some,'
        P0='(z_sold(z), (z_f(z), ({==}, {==})))'
    ex=', '+some if b=='out' else ''
    out+=f'''def {b}_end({HD}, {VARS}, {PB}, +s: {SUM}, {COMMON}{ex}, x0: Either<&1, &1, {LAST}, {HELD(WW)}>) -> {GO(WW)}:
{WAKE(WW)}  {fin.replace('_end(','_fin(')} x0)

'''
    GP=''.join(f', +{n_}: {t_}' for n_,t_ in GT); GQ=''.join(f' +{n_}' for n_,_ in GT); GV=''.join(f' {n_}' for n_,_ in GT); GN=''.join(f' v{k}' for k in range(len(GT)))
    GR=''.join(f', {n_}: '+{'gp':'Gb.Kept(e_gg(e), e_qq(e), e_pp(e), r)','yg':'Gb.Fresh(e_y1(e), r)'}[n_] for n_,_ in GT)
    LEFT=lambda r: f"Dr.Left({TPL}, {H}, {OV}, {c}n, {j}n, A.pred(Dr.rear(s_due({S}))), {r})"
    out+=f'''def {b}_open({HD}, {PB}, +w: B.Work, {COMMON}, {some}, i: {P}({H}, Dr.many(d), w), x0: Either<&1, &1, {LAST}, {HELD('w')}>) -> {GO('w')}:
{un}  %Equal.sym(B.Work, w, {WW}, eq) : {GO('_')}
  {fin}
    (%eq : Either<&1, &1, {LAST}, {HELD('_')}>
      x0))

def {b}_split({HD}, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, {some}, x: {LEFT('B.Moved{B.Belt{load, low, nap}, w}')}{GP}) -> Holds(e, f, B.settle({i}n, B.Moved{{B.Belt{{load, low, nap}}, w}})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set({i}n, load, low, nap, w) : Holds(e, f, _)
  {b}_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top{GA}, some, i, x6)

def {b}_ends({HD}, {some}, r: B.Moved, x: {LEFT('r')}{GR}) -> Holds(e, f, B.settle({i}n, r)):
  match r x{GV}:
    case B.Moved{{B.Belt{{+load, +low, +nap}}, +w}} y{GQ}:
      {b}_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y{GA})
'''+''.join(f"    case B.Moved{{{k_}, +w}} y{GN}:\n      Empty.absurd(Holds(e, f, B.settle({i}n, B.Moved{{{k_.replace('+','')}, w}})), y)\n" for k_ in CTRL)+'\n'
    front,rot=D['front'],D['rot']
    ROLL=lambda ld:f"B.roll({ld}, s_nap({S}), {D['w']}, M.one(), plan(e), e_k(e), B.Lane{{{i}n, Some{{{front}n}}, Game.{rot}{{}}}}, {W0})"
    LAA=f'{OV}, {c}n, {j}n, {IT}, {S}, {ff(b)}'
    VIS=f'B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0})'
    DZ_=f'M.doze(Nat.is_lt(s_nap({S}), 60n), s_nap({S}))'
    LN=f'B.Lane{{{i}n, Some{{{front}n}}, Game.{rot}{{}}}}'
    keep=f"Gb.roll_keeps(s_load({S}), e_o(e), e_g(e), e_gg(e), e_qq(e), e_pp(e), gear_marks(e, gear), {D['w']}, {D['v']}(e), {c}n, gear_{D['sp']}(e, gear), s_nap({S}), plan(e), e_k(e), {LN}, {W0}, Gd.inside_of(s_load({S}), s_due({S}), {OV}, {c}n, {IT}, lane_row({LAA})), {ff('g'+b[0]) if b!='out' else ''})"
    fresh=f"Gb.roll_fresh(s_load({S}), e_y0(e), {D['w']}, e_y1(e), gear_step(e, gear), s_nap({S}), plan(e), e_k(e), {LN}, {W0}, young_now(e_y0(e), e_y1(e), {S}, Or.tally({T3}, 2n), some, A.zero_le(Or.tally(rest, 2n)), {ff('age')}))"
    KEEPS={'coal':', '+keep,'sand':', '+keep+', '+fresh,'out':''}[b]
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
      {b}_ends(e, f, z, rest, gear, facts, some, {ROLL(f's_load({S})')}, {b}_left(e, f, z, rest, gear, facts, some){KEEPS})

def {b}_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {{B.settle({i}n, {ROLL(f's_load({S})')}) == {VIS} : B.Work}}:
  {{==}}

def {b}_visit({HD}) -> Holds(e, f, {VIS}):
  %{b}_seen(e, f, z, rest) : Holds(e, f, _)
  {b}_rolls(e, f, z, rest, gear, facts, none_or(s_due({S})))

'''
for i,nn in ((7,'n7'),(8,'n8')):
    T3=f'Con{{{i}n, rest}}'; HD=f'+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})'
    VIS=f'B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0})'
    DZ_=f'M.doze(Nat.is_lt(z_{nn}(z), 60n), z_{nn}(z))'
    out+=f'''def {nn}_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {{B.requeue(Nat.is_eq({DZ_}, 60n), B.Belt{{M.Empty{{}}, M.one(), {DZ_}}}, {i}n, {W0}) == {VIS} : B.Work}}:
  {{==}}

def {nn}_visit({HD}) -> Holds(e, f, {VIS}):
  %{nn}_seen(e, z, rest) : Holds(e, f, _)
  {nn}_empty(e, f, z, rest, gear, facts, {DZ_}, Nat.is_eq({DZ_}, 60n), {{==}})

'''
for i in SINKS:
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
if __name__=='__main__': open('y.bend','w').write(out)
