emit('''
# ---- A mixer looks for its outlet belt ----

def pick1(h: Bool, k: Nat, later: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match h:
    case True{}:
      Some{k}
    case False{}:
      later

# The outlet belt's place in the list, if it takes an item (ok). late: from turn on, else before it.
def wseek(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool) -> Maybe<&2, Nat>:
  match cs:
    case Nil{}:
      None{}
    case Con{0n, r}:
      pick1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, wseek(r, 1n+k, turn, late, ok))
    case Con{1n+c, r}:
      wseek(r, 1n+k, turn, late, ok)

def either(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match x:
    case Some{k}:
      Some{k}
    case None{}:
      y

def wscan(+cs: +List<Nat>, +turn: Nat, +ok: Bool) -> Maybe<&2, Nat>:
  either(wseek(cs, 0n, turn, True{}, ok), wseek(cs, 0n, turn, False{}, ok))

def none_picked(b: Bool, +k: Nat, x: Maybe<&2, Nat>, +e: {x == None{} : Maybe<&2, Nat>}) -> {pick1(b && False{}, k, x) == None{} : Maybe<&2, Nat>}:
  match b:
    case True{}:
      e
    case False{}:
      e

def wseek_no(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool) -> {wseek(cs, k, turn, late, False{}) == None{} : Maybe<&2, Nat>}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      none_picked(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), k, wseek(r, 1n+k, turn, late, False{}), wseek_no(r, 1n+k, turn, late))
    case Con{1n+c, +r}:
      wseek_no(r, 1n+k, turn, late)

def wscan_no(+cs: +List<Nat>, +turn: Nat) -> {wscan(cs, turn, False{}) == None{} : Maybe<&2, Nat>}:
  %Equal.sym(Maybe<&2, Nat>, wseek(cs, 0n, turn, True{}, False{}), None{}, wseek_no(cs, 0n, turn, True{})) :
    {either(_, wseek(cs, 0n, turn, False{}, False{})) == None{} : Maybe<&2, Nat>}
  wseek_no(cs, 0n, turn, False{})

def glass() -> G.Offer:
  G.only(1n, None{})

def first_w(ok: Bool) -> {G.first_taken(ok, 1n, u => None{}) == Two.pick1(~Nat, ok, 1n, None{}) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def sought(+to: Nat, +d: Game.Rot, x: Maybe<&2, Nat>) -> Maybe<&2, G.Found>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{G.Found{k, to, d, 1n}}

def found_w(h: Bool, +to: Nat, +d: Game.Rot, +k: Nat, rest: Unit -> Maybe<&2, G.Found>, later: Maybe<&2, Nat>,
  e: {rest(Unit{}) == sought(to, d, later) : Maybe<&2, G.Found>}) ->
    {G.found(Two.pick1(~Nat, h, 1n, None{}), B.Way{to, d}, k, rest) == sought(to, d, pick1(h, k, later)) : Maybe<&2, G.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      e

def sentz(x: Maybe<&2, Nat>, w: G.Work) -> Maybe<&2, G.Sent>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{G.Sent{1n+k, 1n, w}}

# side: the mixer stands beside the belt, not behind it.
def open_at(side: Bool, +lo: U32) -> Bool:
  match side:
    case True{}:
      U32.is_lt(M.side_gap(), lo)
    case False{}:
      U32.is_le(M.gap(), lo)

def put_on(+o: Bl, +y: U32) -> Bl:
  Bl{Two.pushed(bl_b(o), y), bl_lo(o), 0n}

def wakes(+o: Bl, +to: Nat, todo: +List<Nat>) -> +List<Nat>:
  M.wake(Nat.is_eq(bl_n(o), 60n), to, todo)

def offer(+cs: +List<Nat>, +t: Nat, +side: Bool, +o: Bl) -> Maybe<&2, Nat>:
  wscan(cs, t, Two.can(open_at(side, bl_lo(o)), bl_b(o)))

# ---- A mixer's update, in short ----

# What it changes: its lead and sand, itself, its outlet belt and the update order.
type Kv is Data:
  Kv{a: Nat, s: Nat, k: Kl, o: Bl, todo: +List<Nat>}

def mcraft(x: Maybe<&2, Nat>, a: Nat, s: Nat, m: Nat, p: U32, t: Nat, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  match x:
    case Some{k}:
      Kv{a, s, Kl{m, p, 1n+k}, put_on(o, y), wakes(o, to, todo)}
    case None{}:
      Kv{a, s, Kl{1n+m, p, t}, o, todo}

def mheat(unfinished: Bool, c: Nat, s: Nat, m: Nat, +p: U32, fu: U32, +t: Nat, +cs: +List<Nat>, +side: Bool, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  match unfinished:
    case True{}:
      Kv{1n+c, 1n+s, Kl{m, M.lower(p, 1073741824), t}, o, todo}
    case False{}:
      mcraft(offer(cs, t, side, o), c, s, m, M.lower((p - fu : U32), 1073741824), t, o, todo, y, to)

def mcook(ready: Bool, a: Nat, s: Nat, k: Kl, +g: U32, +fu: U32, +cs: +List<Nat>, +side: Bool, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  match ready a s k:
    case True{} 1n+c 1n+d Kl{m, +p, +t}:
      mheat(U32.is_lt(M.rounded((p + g : U32)), fu), c, d, m, M.rounded((p + g : U32)), fu, t, cs, side, o, todo, y, to)
    case _ c d v:
      Kv{c, d, v, o, todo}

def mdump(fire: Bool, v: Kv, +cs: +List<Nat>, +side: Bool, +y: U32, +to: Nat) -> Kv:
  match fire v:
    case True{} Kv{a, s, Kl{1n+m, p, +t}, +o, todo}:
      mcraft(offer(cs, t, side, o), a, s, m, p, t, o, todo, y, to)
    case _ v:
      v

def ready(+t: B.Tick, m: Nat) -> Bool:
  B.warm_of(t) && Nat.is_lt(m, 10n)

def mkiln(+t: B.Tick, a: Nat, s: Nat, +k: Kl, +g: U32, +fu: U32, +cs: +List<Nat>, +side: Bool, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  mdump(B.fire_of(t), mcook(ready(t, kl_m(k)), a, s, k, g, fu, cs, side, o, todo, y, to), cs, side, y, to)
''')
MFO='Maybe<&2, G.Found>'; MSE='Maybe<&2, G.Sent>'; MNA='Maybe<&2, Nat>'
KI={0:dict(o='o1',to=3,d='N',y='0',side='False{}',nest='nest_a(e)'),1:dict(o='o2',to=4,d='E',y='M.middle()',side='True{}',nest='nest_b(e)'),2:dict(o='o2',to=4,d='N',y='0',side='False{}',nest='nest_c(e)')}
for i,q in KI.items():
    o,to,d,y,side,nest=q['o'],q['to'],D[q['d']],q['y'],q['side'],q['nest']; N='ABC'[i]
    a_,s_,k_='a%d'%(i+1),'s%d'%(i+1),'k%d'%(i+1)
    WS=lambda cs: f'ways_of({i}n, {cs})'; PL=f'B.plain({i}n)'; CE=f'cells({Z()})'
    n=len(NEAR[i])
    DUE=lambda now,w: f'G.due({now}, {PK}, {CE}, {PL}, glass(), way_at({i}n, {w}))'
    cas=''.join(f'''    case True{{}} {('%dn'%j) if j<n-2 else ('%dn+v'%j)}:
      {{==}}
''' for j in range(n-1))
    ACC=lambda b,lo,nn: f'G.accepts(3n, {PK}, cells({Z(**{o:f"Bl{{{b}, {lo}, {nn}}}"})}), Some{{{to}n}}, G.part_at({PK}, Some{{{to}n}}), Some{{G.Belt{{load(1n, {b}), {lo}, {nn}}}}}, {d}, {PL}, 1n)'
    ACO=f'G.accepts(3n, {PK}, {CE}, Some{{{to}n}}, G.part_at({PK}, Some{{{to}n}}), Some{{strip(1n, {o})}}, {d}, {PL}, 1n)'
    EOK=f'+ea: {{{ACO} == ok : Bool}}'
    NOW='Bool.not(Bool.xor(Nat.is_le(turn, k), late))'
    SEEK=lambda cs,k,late: f'G.seek({WS(cs)}, {k}, turn, {late}, {PK}, {CE}, {PL}, glass())'
    emit(f'''
# ---- Kiln {N}: where its blast compound goes ----

def other_{N}(now: Bool, c: Nat, {zp()}, +e: Gear) -> {{{DUE('now','1n+c')} == None{{}} : {MNA}}}:
  match now c:
    case False{{}} _:
      {{==}}
{cas}
def own_{N}(now: Bool, +ok: Bool, {zp()}, +e: Gear, {EOK}) -> {{{DUE('now','0n')} == Two.pick1(~Nat, now && ok, 1n, None{{}}) : {MNA}}}:
  match now:
    case False{{}}:
      {{==}}
    case True{{}}:
      %Equal.sym(Bool, {ACO}, ok, ea) : {{G.first_taken(_, 1n, u => None{{}}) == Two.pick1(~Nat, ok, 1n, None{{}}) : {MNA}}}
      first_w(ok)

def seek_{N}(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool, {zp()}, +e: Gear, {EOK}) ->
    {{{SEEK('cs','k','late')} == sought({to}n, {d}, wseek(cs, k, turn, late, ok)) : {MFO}}}:
  match cs:
    case Nil{{}}:
      {{==}}
    case Con{{0n, +r}}:
      %Equal.sym({MNA}, {DUE(NOW,'0n')}, Two.pick1(~Nat, {NOW} && ok, 1n, None{{}}), own_{N}({NOW}, ok, {za()}, e, ea)) :
        {{G.found(_, way_at({i}n, 0n), k, u => {SEEK('r','1n+k','late')}) == sought({to}n, {d}, pick1({NOW} && ok, k, wseek(r, 1n+k, turn, late, ok))) : {MFO}}}
      found_w({NOW} && ok, {to}n, {d}, k, u => {SEEK('r','1n+k','late')}, wseek(r, 1n+k, turn, late, ok), seek_{N}(r, 1n+k, turn, late, ok, {za()}, e, ea))
    case Con{{1n+(+c), +r}}:
      %Equal.sym({MNA}, {DUE(NOW,'1n+c')}, None{{}}, other_{N}({NOW}, c, {za()}, e)) :
        {{G.found(_, way_at({i}n, 1n+c), k, u => {SEEK('r','1n+k','late')}) == sought({to}n, {d}, wseek(r, 1n+k, turn, late, ok)) : {MFO}}}
      seek_{N}(r, 1n+k, turn, late, ok, {za()}, e, ea)

def early_{N}(x: {MNA}, +cs: +List<Nat>, +turn: Nat, +ok: Bool, {zp()}, +e: Gear, {EOK}) ->
    {{G.or_early(sought({to}n, {d}, x), {WS('cs')}, turn, {PK}, {CE}, {PL}, glass()) == sought({to}n, {d}, either(x, wseek(cs, 0n, turn, False{{}}, ok))) : {MFO}}}:
  match x:
    case Some{{k}}:
      {{==}}
    case None{{}}:
      seek_{N}(cs, 0n, turn, False{{}}, ok, {za()}, e, ea)

def scan_{N}(+cs: +List<Nat>, +turn: Nat, +ok: Bool, {zp()}, +e: Gear, {EOK}) ->
    {{G.scan({WS('cs')}, turn, {PK}, {CE}, {PL}, glass()) == sought({to}n, {d}, wscan(cs, turn, ok)) : {MFO}}}:
  %Equal.sym({MFO}, {SEEK('cs','0n','True{}')}, sought({to}n, {d}, wseek(cs, 0n, turn, True{{}}, ok)), seek_{N}(cs, 0n, turn, True{{}}, ok, {za()}, e, ea)) :
    {{G.or_early(_, {WS('cs')}, turn, {PK}, {CE}, {PL}, glass()) == sought({to}n, {d}, wscan(cs, turn, ok)) : {MFO}}}
  early_{N}(wseek(cs, 0n, turn, True{{}}, ok), cs, turn, ok, {za()}, e, ea)

def emit_{N}(x: {MNA}, {zp()}, {ENV}, +w: G.Work, {WP},
  +h: {{G.hand(3n, {PK}, t, Some{{{to}n}}, G.part_at({PK}, Some{{{to}n}}), Some{{strip(1n, {o})}}, {d}, {PL}, 1n, {W()}) == w : G.Work}}) ->
    {{G.emit(sought({to}n, {d}, x), {PK}, t, {PL}, {W()}) == sentz(x, w) : {MSE}}}:
  match x:
    case None{{}}:
      {{==}}
    case Some{{k}}:
      %Equal.sym(G.Work, G.hand(3n, {PK}, t, Some{{{to}n}}, G.part_at({PK}, Some{{{to}n}}), Some{{strip(1n, {o})}}, {d}, {PL}, 1n, {W()}), w, h) :
        {{Some{{G.Sent{{1n+k, 1n, _}}}} == Some{{G.Sent{{1n+k, 1n, w}}}} : {MSE}}}
      {{==}}
''')
    WPU=lambda ob: W(Z(**{o:f'put_on({ob}, {y})'}),todo=f'wakes({ob}, {to}n, todo)')
    OPN=f'open_at({side}, lo)'
    UN=lambda tn,ob: f'G.unload({PK}, t, {i}n, {WS("cs")}, {tn}, glass(), {W(Z(**{o:ob}))})'
    s=f'''
def unload_{N}.at(open: Bool, b: Two.Pos, +lo: U32, +n: Nat, {zp(o)}, +cs: +List<Nat>, +turn: Nat, +er: {{{OPN} == open : Bool}}, {ENV}, {WP}) ->
    {{{UN('turn','Bl{b, lo, n}')} == sentz(wscan(cs, turn, Two.can(open, b)), {WPU('Bl{b, lo, n}')}) : {MSE}}}:
  match open b:
'''
    for op in ('True{}','False{}'):
        for P_ in ('Two.P0{}','Two.P1{+p}','Two.P2{+p, +q}','Two.P3{+p, +q, +r}'):
            pv=P_.replace('+',''); can=op=='True{}' and 'P3' not in P_; lit=TF[can]; ob=f'Bl{{{pv}, lo, n}}'; zb=Z(**{o:ob})
            bi=lambda h: f'G.belt_in({h} && True{{}}, load(1n, {pv}), 1n, {y}, lo)'
            acc=f'(%Equal.sym(Bool, {OPN}, {op}, er) : {{G.taken({bi("_")}) == {lit} : Bool}} {{==}})'
            s+=f'''    case {op} {P_}:
      %Equal.sym({MFO}, G.scan({WS('cs')}, turn, {PK}, cells({zb}), {PL}, glass()), sought({to}n, {d}, wscan(cs, turn, {lit})), scan_{N}(cs, turn, {lit}, {za(**{o:ob})}, e, {acc})) :
        {{G.emit(_, {PK}, t, {PL}, {W(zb)}) == sentz(wscan(cs, turn, {lit}), {WPU(ob)}) : {MSE}}}
'''
            if can:
                s+=f'''      emit_{N}(wscan(cs, turn, True{{}}), {za(**{o:ob})}, {ENVA}, {WPU(ob)}, {WA},
        (%Equal.sym(Bool, {OPN}, True{{}}, er) : {{G.stored({bi("_")}, Nat.is_eq(n, 60n), Some{{{to}n}}, {W(zb)}) == {WPU(ob)} : G.Work}} {{==}}))
'''
            else:
                s+=f'''      %Equal.sym({MNA}, wscan(cs, turn, False{{}}), None{{}}, wscan_no(cs, turn)) :
        {{G.emit(sought({to}n, {d}, _), {PK}, t, {PL}, {W(zb)}) == sentz(_, {WPU(ob)}) : {MSE}}}
      {{==}}
'''
    s+=f'''
def unload_{N}({o}: Bl, {zp(o)}, +cs: +List<Nat>, +turn: Nat, {ENV}, {WP}) ->
    {{{UN('turn',o)} == sentz(offer(cs, turn, {side}, {o}), {WPU(o)}) : {MSE}}}:
  match {o}:
    case Bl{{+b, +lo, +n}}:
      unload_{N}.at({OPN}, b, lo, n, {za(o)}, cs, turn, {{==}}, {ENVA}, {WA})
'''
    emit(s)
    # the update
    own=(a_,s_,k_,o); oth=[f for f in FL if f not in own]
    OP_=', '.join(f'+{f}: {TY[f]}' for f in oth); OA=', '.join(oth)
    OLDP='+x1: Nat, +x2: Nat, +x3: Kl'; OLDA='x1, x2, x3'; old={a_:'x1',s_:'x2',k_:'x3'}; new={a_:'a',s_:'s',k_:'k'}
    DP='+done: +List<Nat>, +sold: Nat, +lost: Bool'; DA='done, sold, lost'
    Wo=lambda ob='o',todo='todo': W(Z(**old,**{o:ob}),todo=todo)
    MO=lambda v: f'moved_{N}({v}, {OLDA}, {OA}, {DA})'
    MC=lambda x,a='a',s='s',m='m',p='p': f'mcraft({x}, {a}, {s}, {m}, {p}, tn, o, todo, {y}, {to}n)'
    WPo=W(Z(**old,**{o:f'put_on(o, {y})'}),todo=f'wakes(o, {to}n, todo)')
    SENT=lambda x: f'sentz({x}, {WPo})'
    NEARK=WS(nest); UNL=f'G.unload({PK}, t, {i}n, {NEARK}, tn, glass(), {Wo()})'; OFF=f'offer({nest}, tn, {side}, o)'
    ao=lambda ob='o': za(o,**old)
    UNP=f'unload_{N}(o, {za(o,**old)}, {nest}, tn, {ENVA}, {WA})'
    SIX='+a: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat'
    KM=f'{side}, o, todo, {y}, {to}n'
    COOK=lambda r,a,s: f'mcook({r}, {a}, {s}, Kl{{m, p, tn}}, gain(e), mark(e), {nest}, {KM})'
    MOc=lambda v,a,s: f'moved_{N}({v}, {a}, {s}, Kl{{m, p, tn}}, {OA}, {DA})'
    Wc=lambda a,s: W(Z(**{a_:a,s_:s,k_:'Kl{m, p, tn}',o:'o'}))
    GC=lambda r,a,s: f'G.cook({r}, {K}, [{a}, m, {s}], p, tn, gain(e), mark(e), {PK}, t, {i}n, {NEARK}, {Wc(a,s)})'
    RP='M.rounded((p + gain(e) : U32))'
    emit(f'''
# ---- Kiln {N}'s update ----

# Before it is put back: the work still holds its old cell.
def moved_{N}(v: Kv, {OLDP}, {OP_}, {DP}) -> G.Moved:
  match v:
    case Kv{{a, s, k, o, todo}}:
      G.Moved{{craft(a, s, k), {Wo()}}}

def put_{N}(v: Kv, {OP_}, {DP}) -> St:
  match v:
    case Kv{{a, s, k, o, todo}}:
      St{{{Z(**new,**{o:'o'})}, {i}n <> done, todo, sold, lost}}

def settled_{N}(v: Kv, {OLDP}, {OP_}, {DP}) -> {{G.settle({i}n, {MO('v')}) == wk(put_{N}(v, {OA}, {DA})) : G.Work}}:
  match v:
    case Kv{{a, s, k, o, todo}}:
      {{==}}

def crafted_{N}(x: {MNA}, {SIX}, {OLDP}, {OP_}, +o: Bl, {WP}) ->
    {{G.crafted({SENT('x')}, {K}, [a, m, s], p, tn, {Wo()}) == {MO(MC('x'))} : G.Moved}}:
  match x:
    case Some{{k}}:
      {{==}}
    case None{{}}:
      {{==}}

def dumped_{N}(x: {MNA}, {SIX}, {OLDP}, {OP_}, +o: Bl, {WP}) ->
    {{G.dumped({SENT('x')}, {K}, [a, 1n+m, s], p, tn, {Wo()}) == {MO(MC('x'))} : G.Moved}}:
  match x:
    case Some{{+k}}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, Q.sub_zero(m)) :
        {{G.Moved{{G.Craft{{{K}, [a, _, s], p, 1n+k}}, {WPo}}} == {MO(MC('Some{k}'))} : G.Moved}}
      {{==}}
    case None{{}}:
      {{==}}

def heat_{N}(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, {OLDP}, {OP_}, +o: Bl, {ENV}, {WP}) ->
    {{G.heat(unfinished, {K}, [1n+c, m, 1n+s], p, mark(e), tn, {PK}, t, {i}n, {NEARK}, {Wo()}) == {MO(f'mheat(unfinished, c, s, m, p, mark(e), tn, {nest}, {KM})')} : G.Moved}}:
  match unfinished:
    case True{{}}:
      {{==}}
    case False{{}}:
      %Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s], [1n, 0n, 1n]), [c, m, s], Q.paid_eq(c, m, s)) :
        {{G.crafted({UNL}, {K}, _, M.lower((p - mark(e) : U32), 1073741824), tn, {Wo()}) == {MO(f'mheat(False{{}}, c, s, m, p, mark(e), tn, {nest}, {KM})')} : G.Moved}}
      %Equal.sym({MSE}, {UNL}, {SENT(OFF)}, {UNP}) :
        {{G.crafted(_, {K}, [c, m, s], M.lower((p - mark(e) : U32), 1073741824), tn, {Wo()}) == {MO(f'mheat(False{{}}, c, s, m, p, mark(e), tn, {nest}, {KM})')} : G.Moved}}
      crafted_{N}({OFF}, c, s, m, M.lower((p - mark(e) : U32), 1073741824), tn, {OLDA}, {OA}, o, {WA})

def cook_{N}(ready: Bool, a: Nat, s: Nat, +m: Nat, +p: U32, +tn: Nat, {OP_}, +o: Bl, {ENV}, {WP}) ->
    {{{GC('ready && G.affords([a, m, s], [1n, 0n, 1n])','a','s')} == {MOc(COOK('ready','a','s'),'a','s')} : G.Moved}}:
  match ready a s:
    case False{{}} _ _:
      {{==}}
    case True{{}} 0n _:
      {{==}}
    case True{{}} 1n+(+c) 0n:
      %Equal.sym(Bool, G.affords([1n+c, m, 0n], [1n, 0n, 1n]), False{{}}, Q.affords_no(c, m)) :
        {{{GC('_','1n+c','0n')} == {MOc(COOK('True{}','1n+c','0n'),'1n+c','0n')} : G.Moved}}
      {{==}}
    case True{{}} 1n+(+c) 1n+(+d):
      %Equal.sym(Bool, G.affords([1n+c, m, 1n+d], [1n, 0n, 1n]), True{{}}, Q.affords_yes(c, m, d)) :
        {{{GC('_','1n+c','1n+d')} == {MOc(COOK('True{}','1n+c','1n+d'),'1n+c','1n+d')} : G.Moved}}
      heat_{N}(U32.is_lt({RP}, mark(e)), c, d, m, {RP}, tn, 1n+c, 1n+d, Kl{{m, p, tn}}, {OA}, o, {ENVA}, {WA})

def dump_{N}(fire: Bool, v: Kv, {OLDP}, {OP_}, {ENV}, {DP}) ->
    {{G.dump(fire, {PK}, t, {i}n, {NEARK}, {MO('v')}) == {MO(f'mdump(fire, v, {nest}, {side}, {y}, {to}n)')} : G.Moved}}:
  match fire v:
    case False{{}} Kv{{a, s, k, o, todo}}:
      {{==}}
    case True{{}} Kv{{a, s, Kl{{0n, p, tn}}, o, todo}}:
      {{==}}
    case True{{}} Kv{{+a, +s, Kl{{1n+(+m), +p, +tn}}, +o, +todo}}:
      %Equal.sym({MSE}, {UNL}, {SENT(OFF)}, {UNP}) :
        {{G.dumped(_, {K}, [a, 1n+m, s], p, tn, {Wo()}) == {MO(MC(OFF))} : G.Moved}}
      dumped_{N}({OFF}, a, s, m, p, tn, {OLDA}, {OA}, o, {WA})

def turn_{N}({a_}: Nat, {s_}: Nat, +{k_}: Kl, +{o}: Bl, {OP_}, {ENV}, {WP}) -> St:
  put_{N}(mkiln(t, {a_}, {s_}, {k_}, gain(e), mark(e), {nest}, {side}, {o}, todo, {y}, {to}n), {OA}, {DA})

def visit{i}({k_}: Kl, +{a_}: Nat, +{s_}: Nat, +{o}: Bl, {OP_}, {ENV}, {WP}) ->
    {{G.visit(Some{{craft({a_}, {s_}, {k_})}}, Some{{oven_at(e, {NEARK})}}, {PK}, t, {i}n, {W()}) == wk(turn_{N}({a_}, {s_}, {k_}, {o}, {OA}, {ENVA}, {WA})) : G.Work}}:
  match {k_}:
    case Kl{{+m, +p, +tn}}:
''')
    XK='Kl{m, p, tn}'; W1=W(Z(**{k_:XK}))
    CK=f'G.cook(ready(t, m) && G.affords([{a_}, m, {s_}], [1n, 0n, 1n]), {K}, [{a_}, m, {s_}], p, tn, gain(e), mark(e), {PK}, t, {i}n, {NEARK}, {W1})'
    KMo=f'{side}, {o}, todo, {y}, {to}n'
    CKm=f'mcook(ready(t, m), {a_}, {s_}, {XK}, gain(e), mark(e), {nest}, {KMo})'
    MOx=lambda v: f'moved_{N}({v}, {a_}, {s_}, {XK}, {OA}, {DA})'
    MS=f'mkiln(t, {a_}, {s_}, {XK}, gain(e), mark(e), {nest}, {KMo})'
    RH=f'wk(turn_{N}({a_}, {s_}, {XK}, {o}, {OA}, {ENVA}, {WA}))'
    out[-1]=out[-1].rstrip('\n')+f'''
      %Equal.sym(G.Moved, {CK}, {MOx(CKm)}, cook_{N}(ready(t, m), {a_}, {s_}, m, p, tn, {OA}, {o}, {ENVA}, {WA})) :
        {{G.settle({i}n, G.dump(B.fire_of(t), {PK}, t, {i}n, {NEARK}, _)) == {RH} : G.Work}}
      %Equal.sym(G.Moved, G.dump(B.fire_of(t), {PK}, t, {i}n, {NEARK}, {MOx(CKm)}), {MOx(MS)}, dump_{N}(B.fire_of(t), {CKm}, {a_}, {s_}, {XK}, {OA}, {ENVA}, {DA})) :
        {{G.settle({i}n, _) == {RH} : G.Work}}
      settled_{N}({MS}, {a_}, {s_}, {XK}, {OA}, {DA})
'''
