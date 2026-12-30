from zed import *
import v as V
ZZ='h_z(h)'
out='''
# ---- Visits to the smelters ----

def going_no(b: Bool, +h: {B.going(B.or_front(B.Stay{}, b, Game.North{})) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      h

'''
CTRL=ctrs('Smelt')
out+=f"""# Nothing goes on where nothing waits.
def dry_is(fire: Bool, ready: Bool, x: Nat, +g: U32, +u: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {{B.dump(fire, parts, t, me, near, B.cook(ready, x, 0n, 0n, g, u, gain, full, parts, t, me, near, w)) == B.Moved{{B.Smelt{{x, 0n, 0n, g, u}}, w}} : B.Moved}}:
  match fire ready x:
    case True{{}} True{{}} 0n:
      {{==}}
    case True{{}} True{{}} 1n+k:
      {{==}}
    case True{{}} False{{}} k:
      {{==}}
    case False{{}} True{{}} 0n:
      {{==}}
    case False{{}} True{{}} 1n+k:
      {{==}}
    case False{{}} False{{}} k:
      {{==}}

def none_left(x: Nat, y: Nat, +h: T.Le(Nat.add(x, y), 0n)) -> {{x == 0n : Nat}}:
  match x:
    case 0n:
      {{==}}
    case 1n+k:
      Empty.absurd({{1n+k == 0n : Nat}}, A.false_true(h))

def none_right(+x: Nat, +y: Nat, +h: T.Le(Nat.add(x, y), 0n)) -> {{y == 0n : Nat}}:
  none_left(y, x, {L('y+x <= 0',[('x+y <= 0','h')],{})})

def books_dry(+t: M.Timing, p: Pot, +ready: Bool, +c: Cr.Craft(t, p_left(p), p_prog(p)), +ys: {{p_sand(p) == 0n : Nat}}, +ks: {{p_made(p) == 0n : Nat}}) -> Books(t, p, ready, 0n, p_left(p), 0n, 0n, p_coal(p), 0n, 0n, p_prog(p)):
  match p:
    case Pot{{+x, +y, +k, +g, +u, +l, +sn, +dd}}:
      %ys : Books(t, Pot{{x, y, k, g, u, l, sn, dd}}, ready, 0n, l, 0n, 0n, x, _, 0n, g)
      %ks : Books(t, Pot{{x, y, k, g, u, l, sn, dd}}, ready, 0n, l, 0n, 0n, x, y, _, g)
      books_lack(x, y, k, g, u, l, sn, dd, t, ready, c, Inr{{Inr{{A.le_trans(y, 0n, 1n, A.le_of_eq(y, 0n, ys), {{==}})}}}})

"""
for q in 'ab':
    i=POT[q]; N=Q=q.upper()
    way={'a':'B.Way{4n, Game.North{}}','b':'B.Way{4n, Game.West{}}'}[q]; ix={'a':3,'b':2}[q]
    at='Inl{{==}}'
    for _ in range(ix): at=f'Inr{{{at}}}'
    sd='True{}' if q=='a' else 'False{}'
    EE='h_e(h)'; S0=f'z_out({ZZ})'; OV=f"e_o({EE}), e_u({EE})"
    W=f'{q}_work(h, s, woke, g)'
    BI=lambda low,load: f'B.belt_in(Bool.and(M.open({low}, {sd}), True{{}}), {load}, M.Silicon{{}}, M.entry({sd}), {low})'
    LOWT=f'St.OneOf(M.Both(T.Le(1n, Dr.many(s_due({S0}))), T.Le(9n, s_room({S0}))), {{M.open(s_low({S0}), True{{}}) == True{{}} : Bool}})'
    LA=f"Lane({OV}, 12n, 28n, M.Silicon{{}}, {S0})"
    FIT=f'T.Le(Dr.rear(s_due({S0})), s_room({S0}))'
    OP='x' if q=='a' else f'Gd.end_open(s_low({S0}), x)'
    out+=f"""# A belt that lets nothing in is full, or was not open.
def {q}_refused(+h: Here, +s: Strip, +woke: Bool, +g: B.Sides, +same: {{s == {S0} : Strip}}, +la: {LA}, +fit: {FIT}, +dry: Ov.Stuck({q}_oven(h), {W}), low: {LOWT}) -> T.Le(9n, s_room({S0})):
  match low:
    case Inl{{x}}:
      M.snd(T.Le(1n, Dr.many(s_due({S0}))), T.Le(9n, s_room({S0})), x)
    case Inr{{+x}}:
      +no = {{Lu.not_one({way}, near(e_l({EE}), {i}n, base_{q}()), plan({EE}), B.cells_of({W}), B.plain({i}n), M.Silicon{{}},
        Lu.in_order({way}, B.row_at(B.orders_of(e_l({EE})), {i}n), base_{q}(), {at}), dry) : {{B.taken({BI('s_low(s)','s_load(s)')}) == False{{}} : Bool}}}}
      +no1 = {{(%same : {{B.taken({BI('s_low(_)','s_load(_)')}) == False{{}} : Bool}}
        no) : {{B.taken({BI(f's_low({S0})',f's_load({S0})')}) == False{{}} : Bool}}}}
      A.le_trans(9n, 24n, s_room({S0}), {{==}}, A.le_trans(24n, Dr.rear(s_due({S0})), s_room({S0}),
        Gd.full_far(s_load({S0}), s_due({S0}), {OV}, 12n, M.Silicon{{}}, M.entry({sd}), s_low({S0}), lane_row({OV}, 12n, 28n, M.Silicon{{}}, {S0}, la),
          Gd.refused_low(M.open(s_low({S0}), {sd}), s_load({S0}), M.Silicon{{}}, M.entry({sd}), s_low({S0}), {OP}, no1)), fit))

def {q}_held(+h: Here, n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +gr: {N}Grew({OV}, n, {S0}, s, woke), +la: {LA}, +fit: {FIT}, +low: {LOWT}, dry: St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven(h), {W}))) -> T.Le(9n, s_room(s)):
  match n dry:
    case 0n Inl{{x}}:
      Empty.absurd(T.Le(9n, s_room(s)), A.false_true(x))
    case 0n Inr{{+x}}:
      +es = {{M.fst({{s == {S0} : Strip}}, {{woke == False{{}} : Bool}}, gr) : {{s == {S0} : Strip}}}}
      A.le_trans(9n, s_room({S0}), s_room(s), {q}_refused(h, s, woke, g, es, la, fit, x, low), {q}_more({OV}, 0n, {S0}, s, woke, gr))
    case 1n++m x:
      {q}_gives({OV}, 1n+m, {S0}, s, woke, gr, A.zero_le(m))

def {q}_wait(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +gr: {N}Grew({OV}, n, {S0}, s, woke), +la: {LA}, +fit: {FIT}, +low: {LOWT}, +fire: Bool, +made: Nat, +m: Nat,
  x: St.OneOf(M.Both({{fire == False{{}} : Bool}}, T.Le(m, made)), St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven(h), {W}))))) -> Why(fire, made, m, s_room(s)):
  match x:
    case Inl{{y}}:
      Inl{{y}}
    case Inr{{Inl{{y}}}}:
      Inr{{Inl{{y}}}}
    case Inr{{Inr{{y}}}}:
      Inr{{Inr{{{q}_held(h, n, s, woke, g, gr, la, fit, low, y)}}}}

"""
    T3=f'Con{{{i}n, rest}}'; H=f'set_out(e, z, rest)'; p=f'z_{q}(z)'
    READY=f'Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made({p}), 10n))'
    BK=f'Books(e_t(e), {p}, {READY}, n, lf, did, fin, a, s, m, q)'
    GO=lambda w:f'Holds(e, f, B.settle({i}n, B.Moved{{B.Smelt{{a, s, m, q, turn}}, {w}}}))'
    HD=f'+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})'
    SHUT=f'M.Both(T.Le(1n, Dr.many(s_due(z_sand(z)))), {{M.open(s_low(z_sand(z)), True{{}}) == False{{}} : Bool}})'
    HDS=HD+(f', +shut: {SHUT}' if q=='a' else ''); AH='e, f, z, rest, gear, facts'+(', shut' if q=='a' else '')
    NUM='+a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat'
    OA4=V.OUTARGS(T3)+f', facts_o4(e, 1n+f, z, {T3}, facts)'
    WAIT=lambda w: f'St.OneOf(M.Both({{B.fire_of(e_k(e)) == False{{}} : Bool}}, T.Le(m, p_made({p}))), St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven({H}), {w}))))'
    WW=f'{q}_work({H}, st, woke, g)'
    AT=f'{H}, n, w, st, woke, g, x'
    z2=V.FIN[q]['z2'].replace('ca, sn, ma, qa, tu','a, s, m, q, turn')
    PARA=V.FIN[q]['PARA'].replace('ca, sn, ma, qa, tu','a, s, m, q, turn')
    SL=', Inr{shut}' if q=='a' else ''
    out+=f"""def {q}_closes({HDS}, {NUM}, +w: B.Work, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: {BK}, i: {N}Went({H}, n, w), +wait: {WAIT('w')}) -> {GO('w')}:
  (+st, i1) = i
  (+woke, i2) = i1
  (+g, x0) = i2
  +x = x0
  +ew = {{{N.lower()}at_is({AT}) : {{w == {WW} : B.Work}}}}
  +gr = {{{N.lower()}at_grew({AT}) : {N}Grew(e_o(e), e_u(e), n, z_out(z), st, woke)}}
  +wait1 = {{(%ew : {WAIT('_')}
    wait) : {WAIT(WW)}}}
  %Equal.sym(B.Work, w, {WW}, ew) : {GO('_')}
  ({z2}, (M.wake(woke, 4n, rest), ({{==}}, (gear, {q}_facts({PARA}, gear, facts, b, gr,
    {q}_wait({H}, n, st, woke, g, gr, facts_out(e, 1n+f, z, {T3}, facts), outlet_fit({OA4}), outlet_low({OA4}), B.fire_of(e_k(e)), p_made({p}), m, wait1){SL})))))

def {q}_opens({HDS}, {NUM}, +w: B.Work, x: {Q}Done({H}, {p}, {READY}, B.fire_of(e_k(e)), B.Moved{{B.Smelt{{a, s, m, q, turn}}, w}})) -> {GO('w')}:
  (+n, x1) = x
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, wait) = x5
  {q}_closes({AH}, a, s, m, q, turn, w, n, lf, did, fin, b, i, wait)

def {q}_ends({HDS}, r: B.Moved, x: {Q}Done({H}, {p}, {READY}, B.fire_of(e_k(e)), r)) -> Holds(e, f, B.settle({i}n, r)):
  match r x:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}} y:
      {q}_opens({AH}, a, s, m, q, turn, w, y)
"""+''.join(f"    case B.Moved{{{c}, +w}} y:\n      Empty.absurd(Holds(e, f, B.settle({i}n, B.Moved{{{c.replace('+','')}, w}})), y)\n" for c in CTRL)+'\n'
    OA=f'plan(e), e_k(e), {i}n, near(e_l(e), {i}n, base_{q}())'; G='Cr.gain(e_t(e))'; F='Cr.full(e_t(e))'
    W0=f'B.Work{{cells(z), z_done(z), rest, z_sold(z), False{{}}, False{{}}}}'
    COOKF=lambda s,m: f'B.dump(B.fire_of(e_k(e)), {OA}, B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt({m}, 10n)), p_coal({p}), {s}, {m}, p_prog({p}), p_turn({p}), {G}, {F}, {OA}, {W0}))'
    COOK=COOKF(f'p_sand({p})',f'p_made({p})')
    OAh='Ov.parts_of(%s_oven(h)), Ov.tick_of(%s_oven(h)), Ov.me_of(%s_oven(h)), Ov.near_of(%s_oven(h))'%(q,q,q,q); TT='e_t(h_e(h))'
    MD='M.Both({M.entry(True{}) == e_md(e) : U32}, Dr.Near(e_o(e), e_md(e), Nat.mul(16n, e_u(e))))'
    MA='{M.entry(True{}) == e_md(e) : U32}, Dr.Near(e_o(e), e_md(e), Nat.mul(16n, e_u(e)))'
    if q=='a':
        wide=f'M.snd({MA}, gear_mid(e, gear))'; mid=f'M.fst({MA}, gear_mid(e, gear))'; seal='M.snd(T.Le(1n, Dr.many(s_due(z_sand(z)))), {M.open(s_low(z_sand(z)), True{}) == False{} : Bool}, shut)'
    else: wide='Dr.fst(T.Le(T.val(e_o(e)), Nat.mul(29n, e_u(e))), T.Le(12n, 28n), gear_broad(e, gear))'; mid=seal='Unit{}'
    P0=f'(z_out(z), (False{{}}, (z_f(z), ({{==}}, ({wide}, (facts_out(e, 1n+f, z, {T3}, facts), (outlet_fit({OA4}), ({seal}, ({mid}, ({{==}}, {{==}}))))))))))'
    VIS=f'B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0})'
    CR=f'potok_craft(e_t(e), e_p{q}(e), {p}, facts_{q}(e, 1n+f, z, {T3}, facts))'
    out+=f"""def {q}_fires(+h: Here, +ready: Bool, +fire: Bool, p: Pot, +c: Cr.Craft({TT}, p_left(p), p_prog(p)), +w: B.Work, +i: {N}Went(h, 0n, w)) ->
    {Q}Done(h, p, ready, fire, B.dump(fire, {OAh}, B.cook(ready, p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p), Cr.gain({TT}), Cr.full({TT}), {OAh}, w))):
  match p:
    case Pot{{+x, +y, +k, +g, +u, +l, +sn, +dd}}:
      {q}_burns(h, ready, fire, x, y, k, g, u, l, sn, dd, c, w, i)

def {q}_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {{B.settle({i}n, {COOK}) == {VIS} : B.Work}}:
  {{==}}

def {q}_works_on({HDS}) -> Holds(e, f, B.settle({i}n, {COOK})):
  {q}_ends({AH}, {COOK},
    {q}_fires({H}, {READY}, B.fire_of(e_k(e)), {p}, {CR}, {W0},
      {P0}))

"""
    if q=='b':
        out+=f"""def {q}_visit({HD}) -> Holds(e, f, {VIS}):
  %{q}_seen(e, f, z, rest) : Holds(e, f, _)
  {q}_works_on(e, f, z, rest, gear, facts)

"""
    else:
        nz=V.FIN[q]['z2'].replace('ca, sn, ma, qa, tu',f'p_coal({p}), 0n, 0n, p_prog({p}), p_turn({p})')
        for a_,b_ in (('lf',f'p_left({p})'),('did','0n'),(' g,',' z_f(z),'),(' st,',' z_out(z),')): nz=nz.replace(a_,b_)
        PD=f'e, f, z, rest, 0n, p_left({p}), 0n, 0n, p_coal({p}), 0n, 0n, p_prog({p}), p_turn({p}), z_out(z), False{{}}, z_f(z)'
        out+=f"""# With no sand and no silicon the smelter does nothing.
def a_rests({HD}, +dry: T.Le(Nat.add(p_sand({p}), p_made({p})), 0n)) -> Holds(e, f, B.settle(0n, {COOK})):
  +ys = {{none_left(p_sand({p}), p_made({p}), dry) : {{p_sand({p}) == 0n : Nat}}}}
  +ks = {{none_right(p_sand({p}), p_made({p}), dry) : {{p_made({p}) == 0n : Nat}}}}
  %Equal.sym(Nat, p_sand({p}), 0n, ys) : Holds(e, f, B.settle(0n, {COOKF('_',f'p_made({p})')}))
  %Equal.sym(Nat, p_made({p}), 0n, ks) : Holds(e, f, B.settle(0n, {COOKF('0n','_')}))
  %Equal.sym(B.Moved, {COOKF('0n','0n')}, B.Moved{{B.Smelt{{p_coal({p}), 0n, 0n, p_prog({p}), p_turn({p})}}, {W0}}},
    dry_is(B.fire_of(e_k(e)), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(0n, 10n)), p_coal({p}), p_prog({p}), p_turn({p}), {G}, {F}, {OA}, {W0})) : Holds(e, f, B.settle(0n, _))
  ({nz}, (rest, ({{==}}, (gear, a_facts({PD}, gear, facts,
    books_dry(e_t(e), {p}, {READY}, {CR}, ys, ks), ({{==}}, {{==}}), Inr{{Inl{{{{==}}}}}}, Inl{{{{==}}}})))))

def a_either({HD}, x: Seal({p}, z_sand(z))) -> Holds(e, f, B.settle(0n, {COOK})):
  match x:
    case Inl{{+y}}:
      a_rests(e, f, z, rest, gear, facts, y)
    case Inr{{+y}}:
      a_works_on(e, f, z, rest, gear, facts, y)

def a_visit({HD}) -> Holds(e, f, {VIS}):
  %a_seen(e, f, z, rest) : Holds(e, f, _)
  a_either(e, f, z, rest, gear, facts, facts_seal(e, 1n+f, z, {T3}, facts))

"""
if __name__=='__main__': open('w.bend','w').write(out)
