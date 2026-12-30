from zed import *
out='''
# ---- The update list after a visit ----

def wake_same(b: Bool, +xs: +List<Nat>, +i: Nat, +k: Nat, +ne: {Or.one(i, k) == 0n : Nat}) -> {Or.tally(M.wake(b, i, xs), k) == Or.tally(xs, k) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      Equal.trans(Nat, Or.tally(M.wake(True{}, i, xs), k), Nat.add(Or.tally(xs, k), Or.one(i, k)), Or.tally(xs, k), Or.count_wake(xs, i, k),
        (%Equal.sym(Nat, Or.one(i, k), 0n, ne) : {Nat.add(Or.tally(xs, k), _) == Or.tally(xs, k) : Nat}
          A.add_zero(Or.tally(xs, k))))

def wake_more(b: Bool, +xs: +List<Nat>, +i: Nat, +ne: {Or.one(i, i) == 1n : Nat}) -> {Or.tally(M.wake(b, i, xs), i) == Nat.add(Or.tally(xs, i), M.ones(b)) : Nat}:
  match b:
    case False{}:
      Equal.sym(Nat, Nat.add(Or.tally(xs, i), 0n), Or.tally(xs, i), A.add_zero(Or.tally(xs, i)))
    case True{}:
      %ne : {Or.tally(M.wake(True{}, i, xs), i) == Nat.add(Or.tally(xs, i), _) : Nat}
      Or.count_wake(xs, i, i)

def wake_len(b: Bool, +xs: +List<Nat>, +i: Nat) -> {M.len(M.wake(b, i, xs)) == Nat.add(M.len(xs), M.ones(b)) : Nat}:
  match b:
    case False{}:
      Equal.sym(Nat, Nat.add(M.len(xs), 0n), M.len(xs), A.add_zero(M.len(xs)))
    case True{}:
      Equal.trans(Nat, M.len(M.wake(True{}, i, xs)), 1n+M.len(xs), Nat.add(M.len(xs), 1n), Or.len_wake(xs, i), plus_one(M.len(xs)))

def wake_all(b: Bool, +xs: +List<Nat>, +i: Nat, +a: Or.All(~known, xs), +g: M.Yes(known(i))) -> Or.All(~known, M.wake(b, i, xs)):
  match b:
    case False{}:
      a
    case True{}:
      Or.all_wake(~known, xs, i, a, g)

'''
def nid(k): return k if k in BELT else k
for b,i in list(BELT.items())+[('n7',7),('n8',8)]:
    par='+s: Strip' if b in BELT else '+k: Nat'
    new='s' if b in BELT else 'k'
    nap='nods(s_nap(s))' if b in BELT else 'nods(k)'
    dn=f'Con{{{i}n, z_done(z)}}'
    z1=zw(**{b:new,'done':dn}); z2=zw(**{b:new})
    O='1n+n, z, Con{%dn, rest}'%i
    env=dict(tr='M.len(rest)',td='M.len(z_done(z))',**doz('z',{})); 
    key=DKEY[b]
    env['nn']=nap
    D2=DZ.replace(key,'nn')
    ol=f'ord_len({O}, o)'; of=f'ord_fuel({O}, o)'
    ov={}
    if b in BELT:
        ev=dict(x=f'Or.tally(rest, {i}n)',y=f'Or.tally(z_done(z), {i}n)',w=nap,old=f'nods(s_nap(z_{b}(z)))')
        ov['in_'+b]=L('1 <= x+(1+y)+w',[],ev); ov['up_'+b]=L('x+(1+y)+w <= 1',[('(1+x)+y+old <= 1',f'ord_up_{b}({O}, o)'),('w <= 0','nn')],ev)
    P2=f'M.snd(M.Yes(known({i}n)), Or.All(~known, rest), ord_todo({O}, o))'
    out+=f'''def awake_{i}(+n: Nat, +z: Z, +rest: +List<Nat>, {par}, +o: Ord({O}), +nn: T.Le({nap}, 0n)) -> Ord(n, {z1}, rest):
  '''+ordt('1n+n','z','Con{%dn, rest}'%i,'o',**ov,todo=P2,done=f'({{==}}, ord_done({O}, o))',
      len=L(f'tr+(1+td)+{D2} <= 8',[(f'(1+tr)+td+{DZ} <= 8',ol),('nn <= 0','nn')],{**env}),fuel=L(f'({D2})+2*(tr) <= n',[(f'({DZ})+2*(1+tr) <= 1+n',of),('nn <= 0','nn')],env))+'\n\n'
    ov={}
    env['sl']='M.len(M.swap(rest))'
    sw=lambda k:f'Or.count_swap(rest, {k}n)'
    for q,j in POT.items():
        ov['q'+q]=f'(%Equal.sym(Nat, Or.tally(M.swap(rest), {j}n), Or.tally(rest, {j}n), {sw(j)}) : {{Nat.add(_, M.ones(p_seen(z_{q}(z)))) == 1n : Nat}}\n    ord_q{q}({O}, o))'
    for bb,j in BELT.items():
        if bb==b:
            ev=dict(x=f'Or.tally(M.swap(rest), {j}n)',x0=f'Or.tally(rest, {j}n)',y=f'Or.tally(z_done(z), {j}n)',w=nap,old=f'nods(s_nap(z_{b}(z)))')
            ov['in_'+bb]=L('1 <= x+y+w',[('1 <= w','one')],ev)
            ov['up_'+bb]=L('x+y+w <= 1',[('x <= x0',f'A.le_of_eq(Or.tally(M.swap(rest), {j}n), Or.tally(rest, {j}n), {sw(j)})'),('(1+x0)+y+old <= 1',f'ord_up_{bb}({O}, o)'),('w <= 1','top')],ev)
        else: ov['in_'+bb]=f'(%Equal.sym(Nat, Or.tally(M.swap(rest), {j}n), Or.tally(rest, {j}n), {sw(j)}) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), {j}n), nods(s_nap(z_{bb}(z))))))\n    ord_in_{bb}({O}, o))'; ov['up_'+bb]=f'(%Equal.sym(Nat, Or.tally(M.swap(rest), {j}n), Or.tally(rest, {j}n), {sw(j)}) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), {j}n), nods(s_nap(z_{bb}(z))))), 1n)\n    ord_up_{bb}({O}, o))'
    LS='A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest))'
    out+=f'''def asleep_{i}(+n: Nat, +z: Z, +rest: +List<Nat>, {par}, +o: Ord({O}), +one: T.Le(1n, {nap}), +top: T.Le({nap}, 1n)) -> Ord(n, {z2}, M.swap(rest)):
  '''+ordt('1n+n','z','Con{%dn, rest}'%i,'o',**ov,todo=f'Or.all_swap(~known, rest, {P2})',
      len=L(f'sl+td+{D2} <= 8',[(f'(1+tr)+td+{DZ} <= 8',ol),('nn <= 1','top'),('sl <= tr',LS)],env),fuel=L(f'({D2})+2*(sl) <= n',[(f'({DZ})+2*(1+tr) <= 1+n',of),('nn <= 1','top'),('sl <= tr',LS)],env))+'\n\n'
# a smelter seen, its belt perhaps woken
for q,ln in (('a','out'),('b','out')):
    i=POT[q]; bi=BELT[ln]
    O='1n+n, z, Con{%dn, rest}'%i
    z1=zw(**{q:'p',ln:'s','done':f'Con{{{i}n, z_done(z)}}'})
    env=dict(tr='M.len(rest)',td='M.len(z_done(z))',tw=f'M.len(M.wake(woke, {bi}n, rest))',w='M.ones(woke)',**doz('z',{}))
    key=DKEY[ln]; env['nn']='nods(s_nap(s))'; D2=DZ.replace(key,'nn')
    ol=f'ord_len({O}, o)'; of=f'ord_fuel({O}, o)'
    TW=f'A.le_of_eq(M.len(M.wake(woke, {bi}n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, {bi}n))'
    ov={}
    ws=lambda j:f'wake_same(woke, rest, {bi}n, {j}n, {{==}})'
    WT=lambda j:f'Or.tally(M.wake(woke, {bi}n, rest), {j}n)'
    for qq,j in POT.items():
        if qq!=q: ov['q'+qq]=f'(%Equal.sym(Nat, {WT(j)}, Or.tally(rest, {j}n), {ws(j)}) : {{Nat.add(_, M.ones(p_seen(z_{qq}(z)))) == 1n : Nat}}\n    ord_q{qq}({O}, o))'
        else:
            ov['q'+qq]=f'(%Equal.sym(Bool, p_seen(p), True{{}}, sp) : {{Nat.add({WT(j)}, M.ones(_)) == 1n : Nat}}\n    %Equal.sym(Nat, {WT(j)}, Or.tally(rest, {j}n), {ws(j)}) : {{Nat.add(_, 1n) == 1n : Nat}}\n    once_more(Or.tally(rest, {j}n), M.ones(p_seen(z_{q}(z))), ord_q{q}({O}, o)))'
            ov['d'+qq]=f'(%Equal.sym(Bool, p_seen(p), True{{}}, sp) : {{1n+Or.tally(z_done(z), {j}n) == M.ones(_) : Nat}}\n    once_seen(Or.tally(rest, {j}n), M.ones(p_seen(z_{q}(z))), Or.tally(z_done(z), {j}n), ord_q{q}({O}, o), ord_d{q}({O}, o)))'
    for bb,j in BELT.items():
        if bb!=ln:
            ov['in_'+bb]=f'(%Equal.sym(Nat, {WT(j)}, Or.tally(rest, {j}n), {ws(j)}) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), {j}n), nods(s_nap(z_{bb}(z))))))\n    ord_in_{bb}({O}, o))'
            ov['up_'+bb]=f'(%Equal.sym(Nat, {WT(j)}, Or.tally(rest, {j}n), {ws(j)}) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), {j}n), nods(s_nap(z_{bb}(z))))), 1n)\n    ord_up_{bb}({O}, o))'
        else: ov['in_'+bb]=f'(%Equal.sym(Nat, {WT(j)}, Nat.add(Or.tally(rest, {j}n), M.ones(woke)), wake_more(woke, rest, {j}n, {{==}})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), {j}n), nods(s_nap(s)))))\n    '+L('1 <= (x+w)+y+nn',[('1 <= x+y+old',f'ord_in_{bb}({O}, o)'),(f'old <= nn+w','back')],dict(x=f'Or.tally(rest, {j}n)',y=f'Or.tally(z_done(z), {j}n)',nn='nods(s_nap(s))',w='M.ones(woke)',old=f'nods(s_nap(z_{bb}(z)))'))+')'
        if bb==ln: ov['up_'+bb]=f'(%Equal.sym(Nat, {WT(j)}, Nat.add(Or.tally(rest, {j}n), M.ones(woke)), wake_more(woke, rest, {j}n, {{==}})) : T.Le(Nat.add(_, Nat.add(Or.tally(z_done(z), {j}n), nods(s_nap(s)))), 1n)\n    '+L('(x+w)+y+nn <= 1',[('x+y+old <= 1',f'ord_up_{bb}({O}, o)'),(f'nn+w <= old','fore')],dict(x=f'Or.tally(rest, {j}n)',y=f'Or.tally(z_done(z), {j}n)',nn='nods(s_nap(s))',w='M.ones(woke)',old=f'nods(s_nap(z_{bb}(z)))'))+')'
    P2=f'M.snd(M.Yes(known({i}n)), Or.All(~known, rest), ord_todo({O}, o))'
    H=[(f'nn+w <= {key}','fore'),(f'{key} <= 1',f'T.bit_le(Nat.is_eq(s_nap(z_{ln}(z)), 60n))'),('tw <= tr+w',TW)]
    out+=f'''# The nap of the smelter's belt went over to the list, if it woke.
def cooked_{q}(+n: Nat, +z: Z, +rest: +List<Nat>, +p: Pot, +s: Strip, +woke: Bool, +o: Ord({O}), +sp: {{p_seen(p) == True{{}} : Bool}},
  +fore: T.Le(Nat.add(nods(s_nap(s)), M.ones(woke)), nods(s_nap(z_{ln}(z)))), +back: T.Le(nods(s_nap(z_{ln}(z))), Nat.add(nods(s_nap(s)), M.ones(woke)))) -> Ord(n, {z1}, M.wake(woke, {bi}n, rest)):
  '''+ordt('1n+n','z','Con{%dn, rest}'%i,'o',**ov,todo=f'wake_all(woke, rest, {bi}n, {P2}, {{==}})',done=f'({{==}}, ord_done({O}, o))',
      len=L(f'tw+(1+td)+{D2} <= 8',[(f'(1+tr)+td+{DZ} <= 8',ol)]+H,env),fuel=L(f'({D2})+2*(tw) <= n',[(f'({DZ})+2*(1+tr) <= 1+n',of)]+H,env))+'\n\n'
out=out.replace("# The nap of the smelter's",'''# It was listed, so it was not seen yet, and is not listed again.
def once_more(x: Nat, y: Nat, +h: {Nat.add(1n+x, y) == 1n : Nat}) -> {Nat.add(x, 1n) == 1n : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+r:
      Empty.absurd({Nat.add(1n+r, 1n) == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), Nat.add(2n+r, y), 1n, h)))

def once_seen(x: Nat, y: Nat, +d: Nat, +h: {Nat.add(1n+x, y) == 1n : Nat}, +k: {d == y : Nat}) -> {1n+d == 1n : Nat}:
  match x y:
    case 0n 0n:
      %Equal.sym(Nat, d, 0n, k) : {1n+_ == 1n : Nat}
      {==}
    case 0n 1n+r:
      Empty.absurd({1n+d == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), 2n+r, 1n, h)))
    case 1n+r +y2:
      Empty.absurd({1n+d == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), Nat.add(2n+r, y2), 1n, h)))

# The nap of the smelter's''',1)
for i in SINKS:
    O='1n+n, z, Con{%dn, rest}'%i
    env=dict(tr='M.len(rest)',td='M.len(z_done(z))',**doz('z',{}))
    out+=f'''def idle_{i}(+n: Nat, +z: Z, +rest: +List<Nat>, +o: Ord({O})) -> Ord(n, {zw(done=f'Con{{{i}n, z_done(z)}}')}, rest):
  '''+ordt('1n+n','z','Con{%dn, rest}'%i,'o',todo=f'M.snd(M.Yes(known({i}n)), Or.All(~known, rest), ord_todo({O}, o))',done=f'({{==}}, ord_done({O}, o))',
      len=L(f'tr+(1+td)+{DZ} <= 8',[(f'(1+tr)+td+{DZ} <= 8',f'ord_len({O}, o)')],env),fuel=L(f'({DZ})+2*(tr) <= n',[(f'({DZ})+2*(1+tr) <= 1+n',f'ord_fuel({O}, o)')],env))+'\n\n'
open('k.bend','w').write(out)
