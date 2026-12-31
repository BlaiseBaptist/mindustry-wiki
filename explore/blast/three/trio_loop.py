# ---- the feeds ----
for c,g in GT.items():
    I,bb=g['I'],g['bb']; BK=I+2; ITn='%dn'%g['IT']; OP='U32.is_le(M.gap(), lo)'
    BB=lambda b,n='n': {bb:f'Bl{{{b}, lo, {n}}}'}
    WPu=lambda b: W(Z(**BB(f'Two.pushed({b}, 0)','0n')),todo=f'M.wake(Nat.is_eq(n, 60n), {I}n, todo)')
    SUP=f'B.supply({BK}n)'; Zb=lambda b='b': W(Z(**BB(b)))
    GIVE=f'G.give({PK}, t, Some{{{I}n}}, Game.North{{}}, {SUP}, {ITn}, {Zb()})'
    BP='+lo: U32, +n: Nat'; gv=lambda m,b='b': f'fgiven_{c}({m}, {b}, lo, n, {za(bb)}, {WA})'
    s=f'''
# ---- The feed of belt {I} ----

def fgiven_{c}(ok: Bool, +b: Two.Pos, {BP}, {zp(bb)}, {WP}) -> {MW}:
  match ok:
    case True{{}}:
      Some{{{WPu('b')}}}
    case False{{}}:
      None{{}}

def feed_{c}.at(open: Bool, b: Two.Pos, {BP}, {zp(bb)}, +er: {{{OP} == open : Bool}}, {ENV}, {WP}) ->
    {{{GIVE} == {gv('Two.can(open, b)')} : {MW}}}:
  match open b:
'''
    for o in ('True{}','False{}'):
        for P_ in ('Two.P0{}','Two.P1{+p}','Two.P2{+p, +q}','Two.P3{+p, +q, +r}'):
            pv=P_.replace('+',''); can=o[0]=='T' and 'P3' not in pv; w=Zb(pv); G_=gv(TF[can],pv)
            bi=f'G.belt_in(_ && True{{}}, load({ITn}, {pv}), {ITn}, 0, lo)'
            s+=f'''    case {o} {P_}:
      %Equal.sym(Bool, {OP}, {o}, er) : {{G.sent(G.taken({bi}), {PK}, t, Some{{{I}n}}, Game.North{{}}, {SUP}, {ITn}, {w}) == {G_} : {MW}}}
'''
            if can: s+=f'''      %Equal.sym(Bool, {OP}, {o}, er) : {{Some{{G.stored({bi}, Nat.is_eq(n, 60n), Some{{{I}n}}, {w})}} == {G_} : {MW}}}
'''
            s+='      {==}\n'
    OTHP=zp(bb); OTHA=za(bb); DP='+done: +List<Nat>, +sold: Nat, +lost: Bool'; DA='done, sold, lost'
    FO=lambda f_: f'fill_of_{c}({f_}, lo, {OTHA}, {DA})'
    CAN=f'Two.can({OP}, b)'
    MF=f'Two.mfed(Nat.is_le(unit, level) && {CAN}, {I}n, level, unit, count, b, n, todo)'
    GO=f'{PK}, t, Some{{{I}n}}, Game.North{{}}, {BK}n, unit, {ITn}'
    F0=f'Two.Fd{{Nat.add(R.num(rate), level), 0n, b, n, todo}}'
    RG=f'G.ripe_give(RIPE, {PK}, t, Some{{{I}n}}, Game.North{{}}, {SUP}, {ITn}, {Zb()})'
    s+=f'''
def feed_{c}(+b: Two.Pos, {BP}, {OTHP}, {ENV}, {WP}) -> {{{GIVE} == {gv(CAN)} : {MW}}}:
  feed_{c}.at({OP}, b, lo, n, {OTHA}, {{==}}, {ENVA}, {WA})

def fill_of_{c}(f_: Two.Fd, +lo: U32, {OTHP}, {DP}) -> G.Fill:
  match f_:
    case Two.Fd{{level, count, b, n, todo}}:
      G.Fill{{level, count, {Zb()}}}

def fed_gave_{c}(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, +b: Two.Pos, {BP}, {OTHP}, {WP}) ->
    {{G.fed({gv('ok')}, level, unit, count, {Zb()}) == {FO(f'Two.mfed(ok, {I}n, level, unit, count, b, n, todo)')} : G.Fill}}:
  match ok:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def fed_{c}(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +b: Two.Pos, {BP}, {OTHP}, {ENV}, {WP}) ->
    {{G.fed({RG.replace('RIPE','ripe')}, level, unit, count, {Zb()}) ==
     {FO(f'Two.mfed(ripe && {CAN}, {I}n, level, unit, count, b, n, todo)')} : G.Fill}}:
  match ripe:
    case False{{}}:
      {{==}}
    case True{{}}:
      %Equal.sym({MW}, {GIVE}, {gv(CAN)}, feed_{c}(b, lo, n, {OTHA}, {ENVA}, {WA})) :
        {{G.fed(_, level, unit, count, {Zb()}) == {FO(f'Two.mfed({CAN}, {I}n, level, unit, count, b, n, todo)')} : G.Fill}}
      fed_gave_{c}({CAN}, level, unit, count, b, lo, n, {OTHA}, {WA})

def fillgo_{c}(kn: Nat, f_: Two.Fd, +lo: U32, {OTHP}, {ENV}, +unit: Nat, {DP}) ->
    {{G.fill.go(kn, {GO}, {FO('f_')}) == {FO(f'Two.mfill.go(kn, {I}n, {OP}, unit, f_)')} : G.Fill}}:
  match kn:
    case 0n:
      {{==}}
    case 1n+kk:
      match f_:
        case Two.Fd{{+level, +count, +b, +n, +todo}}:
          %Equal.sym(G.Fill, G.fed({RG.replace('RIPE','Nat.is_le(unit, level)')}, level, unit, count, {Zb()}), {FO(MF)},
            fed_{c}(Nat.is_le(unit, level), level, unit, count, b, lo, n, {OTHA}, {ENVA}, {WA})) :
            {{G.fill.go(kk, {GO}, _) == {FO(f'Two.mfill.go(kk, {I}n, {OP}, unit, {MF})')} : G.Fill}}
          fillgo_{c}(kk, {MF}, lo, {OTHA}, {ENVA}, unit, {DA})

def capped_{c}(f_: Two.Fd, +unit: Nat, +lo: U32, {OTHP}, {DP}) -> {{G.capped(unit, {FO('f_')}) == {FO('Two.mcap(unit, f_)')} : G.Fill}}:
  match f_:
    case Two.Fd{{level, count, b, n, todo}}:
      {{==}}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill_{c}(+rate: R.Rate, +level: Nat, +b: Two.Pos, {BP}, {OTHP}, {ENV}, {WP}) ->
    {{G.fill(G.Feed{{Some{{{I}n}}, Game.North{{}}, {BK}n, {ITn}, rate}}, {PK}, t, level, {Zb()}) ==
     {FO(f'Two.mfill({I}n, {OP}, R.num(rate), R.den(rate), level, b, n, todo)')} : G.Fill}}:
  +unit = {{R.den(rate) : Nat}}
  %Equal.sym(G.Fill, G.fill.go(6n, {GO}, {FO(F0)}), {FO(f'Two.mfill.go(6n, {I}n, {OP}, unit, {F0})')}, fillgo_{c}(6n, {F0}, lo, {OTHA}, {ENVA}, unit, {DA})) :
    {{G.capped(unit, _) == {FO(f'Two.mfill({I}n, {OP}, R.num(rate), unit, level, b, n, todo)')} : G.Fill}}
  capped_{c}(Two.mfill.go(6n, {I}n, {OP}, unit, {F0}), unit, lo, {OTHA}, {DA})
'''
    emit(s)
# ---- the loop ----
WR=W(todo='rest'); WRA='done, rest, sold, lost'
VIS={}   # block -> (pattern of its own field, short result, cell, part, proof, changed fields)
for i,N in enumerate('ABC'):
    own=['a%d'%(i+1),'s%d'%(i+1),'k%d'%(i+1),KI[i]['o']]; oth=za(*own); a_,s_,k_,o_=own
    VIS[i]=({},f'turn_{N}({a_}, {s_}, {k_}, {o_}, {oth}, {ENVA}, {WRA})',f'craft({a_}, {s_}, {k_})',f'oven_at(e, ways_of({i}n, {KI[i]["nest"]}))',f'visit{i}({k_}, {a_}, {s_}, {o_}, {oth}, {ENVA}, {WRA})')
for i,f,it,sp,to in ((3,'o1',1,18790482,12),(4,'o2',1,43003360,13),(8,'bl',0,43003360,6),(9,'bs',2,43003360,5)):
    nm={'o1':'turn_o1','o2':'turn_o2','bl':'turn_l','bs':'turn_s'}[f]
    VIS[i]=({f:'Bl{b, lo, n}'},f'{nm}(b, n, {za(f)}, {WRA})',f'G.Belt{{load({it}n, b), lo, n}}',f'track({sp}, {to}n, False{{}})',f'visit{i}(b, lo, n, {za(f)}, {ENVA}, {WRA})')
for i,fr in ((10,8),(11,9)): VIS[i]=({},f'turn{i}({za()}, {WRA})',f'bare(n{i})',f'track(18790482, {fr}n, True{{}})',f'visit{i}({za()}, {ENVA}, {WRA})')
for i,(c,p) in STILL.items(): VIS[i]=({},f'St{{{Z()}, {i}n <> done, rest, sold, lost}}',c,p,f'visit{i}({za()}, {ENVA}, {WRA})')
VIS[14]=({},f'St{{{Z()}, (14n+j) <> done, rest, sold, True{{}}}}',None,None,f'visit14(j, {za()}, {ENVA}, {WRA})')
pt=lambda i: '14n+(+j)' if i==14 else '%dn'%i
ix=lambda i: '(14n+j)' if i==14 else '%dn'%i
sm=lambda x: 'None{}' if x is None else 'Some{%s}'%x
pz=lambda i: zpat(**{f:v.replace('b,','+b,').replace('lo,','+lo,').replace(' n}',' +n}') for f,v in VIS[i][0].items()})
KSV=sorted(VIS)
emit(f'''
# ---- The update loop, in short ----

def mvis(i: Nat, z: Z, {ENV}, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match i z:
'''+'\n'.join(f'    case {pt(i)} {pz(i)}:\n      {VIS[i][1]}' for i in KSV)+f'''

def mrun(fuel: Nat, {ENV}, st: St) -> St:
  match fuel:
    case 0n:
      match st:
        case St{{z, done, Nil{{}}, sold, lost}}:
          St{{z, done, Nil{{}}, sold, lost}}
        case St{{z, done, todo, sold, lost}}:
          St{{z, done, todo, sold, True{{}}}}
    case 1n+k:
      match st:
        case St{{z, done, Nil{{}}, sold, lost}}:
          St{{z, done, Nil{{}}, sold, lost}}
        case St{{z, done, Con{{i, rest}}, sold, lost}}:
          mrun(k, {ENVA}, mvis(i, z, {ENVA}, done, rest, sold, lost))

# The model's update loop on this print is the short loop, for every order and fuel.
def run_eq(fuel: Nat, st: St, {ENV}) -> {{G.run(fuel, {PK}, t, wk(st)) == wk(mrun(fuel, {ENVA}, st)) : G.Work}}:
  match fuel:
    case 0n:
      match st:
        case St{{z, done, Nil{{}}, sold, lost}}:
          {{==}}
        case St{{z, done, Con{{i, rest}}, sold, lost}}:
          {{==}}
    case 1n+(+k):
      match st:
        case St{{z, +done, Nil{{}}, +sold, +lost}}:
          {{==}}
'''+'\n'.join(f'''        case St{{{pz(i)}, +done, Con{{{pt(i)}, +rest}}, +sold, +lost}}:
          %Equal.sym(G.Work, G.visit({sm(VIS[i][2])}, {sm(VIS[i][3])}, {PK}, t, {ix(i)}, {W(Z(**VIS[i][0]),todo='rest')}), wk({VIS[i][1]}), {VIS[i][4]}) :
            {{G.run(k, {PK}, t, _) == wk(mrun(k, {ENVA}, {VIS[i][1]})) : G.Work}}
          run_eq(k, {VIS[i][1]}, {ENVA})''' for i in KSV))
# ---- one tick ----
FEED1='G.Feed{Some{8n}, Game.North{}, 10n, 0n, r1}'; FEED2='G.Feed{Some{9n}, Game.North{}, 11n, 2n, r2}'
O1P,O1A=zp('bl'),za('bl'); O2P,O2A=zp('bs'),za('bs'); LB=lambda f: 'Bl{b%s, l%s, n%s}'%((f,)*3)
MF1='Two.mfill(8n, U32.is_le(M.gap(), ll), R.num(r1), R.den(r1), v1, bb, nl, order)'
MF2='Two.mfill(9n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bb2, ns, todo)'
D0='Nil{}, 0n, False{}'
BL1='Bl{bb, ll, nl}'; BS1='Bl{bb2, ls, ns}'
WNz=lambda **k: W(Z(**k),done='Nil{}',sold='0n',lost='False{}')
WOz=lambda **k: W(Z(**k),done='Nil{}',todo='order',sold='0n',lost='False{}')
ST0=lambda **k: f'St{{{Z(**k)}, Nil{{}}, todo, 0n, False{{}}}}'; MR=lambda **k: f'mrun(56n, {ENVA}, {ST0(**k)})'; REV='List.reverse.go(&2, Nat, done, todo)'
PL='G.Plant{parts(e), feeds2(r1, r2), 0n}'; MT='mtick(e, r1, r2, u)'
o2a=lambda **k: za('bs',**k); o1a=lambda **k: za('bl',**k)
emit(f'''
# ---- One tick, in short ----

# The short cells, the update order, the two backlogs, the clock, whether power is on yet, and the fault flag.
type U is Data:
  U{{z: Z, order: +List<Nat>, v1: Nat, v2: Nat, clock: Nat, warm: Bool, fault: Bool}}

def state(u: U) -> G.State:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      G.State{{cells(z), order, [v1, v2], clock, warm, fault}}

# A tick's result: the new state and the blast compound sold.
type Tk is Data:
  Tk{{u: U, sold: Nat}}

def fault_of(u: U) -> Bool:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      fault

def after_of(k: Tk) -> G.After:
  match k:
    case Tk{{+u, sold}}:
      G.After{{state(u), M.deliver(fault_of(u), sold)}}

def mt3(st: St, lv1: Nat, lv2: Nat, now: Nat, fault: Bool) -> Tk:
  match st:
    case St{{z, done, todo, sold, lost}}:
      Tk{{U{{z, {REV}, lv1, lv2, now, True{{}}, fault || lost}}, sold}}

def mt2(f2: Two.Fd, +ls: U32, lv1: Nat, {O2P}, {ENV}, now: Nat, fault: Bool) -> Tk:
  match f2:
    case Two.Fd{{level, count, bb2, ns, todo}}:
      mt3({MR(bs=BS1)}, lv1, level, now, fault)

def mt2of(+lv1: Nat, +bs: Bl, {O2P}, {ENV}, +r2: R.Rate, v2: Nat, todo: +List<Nat>, now: Nat, fault: Bool) -> Tk:
  match bs:
    case Bl{{bb2, +ls, ns}}:
      mt2({MF2}, ls, lv1, {O2A}, {ENVA}, now, fault)

def mt1(f1: Two.Fd, +ll: U32, {O1P}, {ENV}, +r2: R.Rate, v2: Nat, now: Nat, fault: Bool) -> Tk:
  match f1:
    case Two.Fd{{level, count, bb, nl, todo}}:
      mt2of(level, bs, {o2a(bl=BL1)}, {ENVA}, r2, v2, todo, now, fault)

def mtick(+e: Gear, +r1: R.Rate, +r2: R.Rate, u: U) -> Tk:
  match u:
    case U{{{zpat(bl='Bl{bb, +ll, nl}')}, order, v1, v2, +clock, warm, fault}}:
      mt1({MF1}, ll, {O1A}, e, B.tick_of(B.later(clock), warm), r2, v2, B.later(clock), fault)

def tick3(st: St, +lv1: Nat, +lv2: Nat, +now: Nat, +fault: Bool) ->
    {{G.close(G.Pour{{[lv1, lv2], wk(st)}}, now, fault) == after_of(mt3(st, lv1, lv2, now, fault)) : G.After}}:
  match st:
    case St{{+z, +done, +todo, +sold, +lost}}:
      %Equal.sym(Bool, lost || False{{}}, lost, Two.or_false(lost)) :
        {{G.finish(fault || _, cells(z), {REV}, [lv1, lv2], now, sold) ==
         after_of(Tk{{U{{z, {REV}, lv1, lv2, now, True{{}}, fault || lost}}, sold}}) : G.After}}
      {{==}}

def tick2(f2: Two.Fd, +ls: U32, +lv1: Nat, {O2P}, {ENV}, +now: Nat, +fault: Bool, +wold: G.Work) ->
    {{G.close(G.ran({PK}, t, G.absorb(fill_of_s(f2, ls, {O2A}, {D0}), G.Pour{{[lv1], wold}})), now, fault) ==
     after_of(mt2(f2, ls, lv1, {O2A}, {ENVA}, now, fault)) : G.After}}:
  match f2:
    case Two.Fd{{+level, +count, +bb2, +ns, +todo}}:
      %Equal.sym(G.Work, G.run(56n, {PK}, t, wk({ST0(bs=BS1)})), wk({MR(bs=BS1)}), run_eq(56n, {ST0(bs=BS1)}, {ENVA})) :
        {{G.close(G.Pour{{[lv1, level], _}}, now, fault) == after_of(mt3({MR(bs=BS1)}, lv1, level, now, fault)) : G.After}}
      tick3({MR(bs=BS1)}, lv1, level, now, fault)

def tick2of(bs: Bl, +level: Nat, {O2P}, {ENV}, +r2: R.Rate, +v2: Nat, +todo: +List<Nat>, +now: Nat, +fault: Bool) ->
    {{G.close(G.ran({PK}, t, G.absorb(G.fill({FEED2}, {PK}, t, v2, {WNz()}), G.Pour{{[level], {WNz()}}})), now, fault) ==
     after_of(mt2of(level, bs, {O2A}, {ENVA}, r2, v2, todo, now, fault)) : G.After}}:
  match bs:
    case Bl{{+bb2, +ls, +ns}}:
      %Equal.sym(G.Fill, G.fill({FEED2}, {PK}, t, v2, {WNz(bs=BS1)}), fill_of_s({MF2}, ls, {O2A}, {D0}), fill_s(r2, v2, bb2, ls, ns, {O2A}, {ENVA}, Nil{{}}, todo, 0n, False{{}})) :
        {{G.close(G.ran({PK}, t, G.absorb(_, G.Pour{{[level], {WNz(bs=BS1)}}})), now, fault) ==
         after_of(mt2({MF2}, ls, level, {O2A}, {ENVA}, now, fault)) : G.After}}
      tick2({MF2}, ls, level, {O2A}, {ENVA}, now, fault, {WNz(bs=BS1)})

def tick1(f1: Two.Fd, +ll: U32, {O1P}, {ENV}, +r2: R.Rate, +v2: Nat, +now: Nat, +fault: Bool, +wold: G.Work) ->
    {{G.close(G.ran({PK}, t, G.pour([{FEED2}], {PK}, t, [v2],
       G.absorb(fill_of_l(f1, ll, {O1A}, {D0}), G.Pour{{Nil{{}}, wold}}))), now, fault) ==
     after_of(mt1(f1, ll, {O1A}, {ENVA}, r2, v2, now, fault)) : G.After}}:
  match f1:
    case Two.Fd{{+level, +count, +bb, +nl, +todo}}:
      tick2of(bs, level, {o2a(bl=BL1)}, {ENVA}, r2, v2, todo, now, fault)

# One tick of the model on this print is one tick of the short machine.
def tick_eq(u: U, +e: Gear, +r1: R.Rate, +r2: R.Rate) -> {{G.tick({PL}, state(u)) == after_of({MT}) : G.After}}:
  match u:
    case U{{{zpat(bl='Bl{+bb, +ll, +nl}')}, +order, +v1, +v2, +clock, +warm, +fault}}:
      +now = {{B.later(clock) : Nat}}
      +t = {{B.tick_of(now, warm) : B.Tick}}
      %Equal.sym(G.Fill, G.fill({FEED1}, {PK}, t, v1, {WOz(bl=BL1)}), fill_of_l({MF1}, ll, {O1A}, {D0}), fill_l(r1, v1, bb, ll, nl, {O1A}, {ENVA}, Nil{{}}, order, 0n, False{{}})) :
        {{G.close(G.ran({PK}, t, G.pour([{FEED2}], {PK}, t, [v2], G.absorb(_, G.Pour{{Nil{{}}, {WOz(bl=BL1)}}}))), now, fault) ==
         after_of(mt1({MF1}, ll, {O1A}, {ENVA}, r2, v2, now, fault)) : G.After}}
      tick1({MF1}, ll, {O1A}, {ENVA}, r2, v2, now, fault, {WOz(bl=BL1)})

# ---- The short machine and the model, side by side ----

type Env is Data:
  Env{{e: Gear, r1: R.Rate, r2: R.Rate}}

type Run is Data:
  Run{{v: Env, u: U}}

def u_of(k: Tk) -> U:
  match k:
    case Tk{{u, sold}}:
      u

def mreport(x: Run) -> Tk:
  match x:
    case Run{{Env{{+e, +r1, +r2}}, +u}}:
      {MT}

def mstep(x: Run) -> Run:
  match x:
    case Run{{Env{{+e, +r1, +r2}}, +u}}:
      Run{{Env{{e, r1, r2}}, u_of({MT})}}

def msold(k: Tk) -> Nat:
  match k:
    case Tk{{u, sold}}:
      M.deliver(fault_of(u), sold)

# The model's state for a state of the short machine.
def emb(x: Run) -> G.Live:
  match x:
    case Run{{Env{{e, r1, r2}}, u}}:
      G.Live{{{PL}, state(u)}}

def after_tk(k: Tk, +m: G.Plant) -> {{G.after(m, after_of(k)) == G.Live{{m, state(u_of(k))}} : G.Live}}:
  match k:
    case Tk{{u, sold}}:
      {{==}}

# A step of the model is a step of the short machine.
def step_eq(+x: Run) -> {{G.step(emb(x)) == emb(mstep(x)) : G.Live}}:
  match x:
    case Run{{Env{{+e, +r1, +r2}}, +u}}:
      %Equal.sym(G.After, G.tick({PL}, state(u)), after_of({MT}), tick_eq(u, e, r1, r2)) :
        {{G.after({PL}, _) == G.Live{{{PL}, state(u_of({MT}))}} : G.Live}}
      after_tk({MT}, {PL})

def glass_of(k: Tk) -> {{G.report_of(after_of(k)) == msold(k) : Nat}}:
  match k:
    case Tk{{+u, sold}}:
      {{==}}

def glass_eq(x: Run) -> {{G.report(emb(x)) == msold(mreport(x)) : Nat}}:
  match x:
    case Run{{Env{{+e, +r1, +r2}}, +u}}:
      %Equal.sym(G.After, G.tick({PL}, state(u)), after_of({MT}), tick_eq(u, e, r1, r2)) :
        {{G.report_of(_) == msold({MT}) : Nat}}
      glass_of({MT})

def kl0() -> Kl:
  Kl{{0n, 0, 0n}}

def bl0() -> Bl:
  Bl{{Two.P0{{}}, M.one(), 0n}}

def pot0() -> Pot:
  Pot{{0n, 0n, 0n, False{{}}}}

def u0() -> U:
  U{{Z{{pot0(), pot0(), bl0(), bl0(), kl0(), kl0(), kl0(), bl0(), bl0(), 0n, 0n}}, [0n, 1n, 2n, 3n, 4n, 8n, 9n, 10n, 11n, 12n, 13n], 0n, 0n, 0n, False{{}}, False{{}}}}

def run0(+t: M.Timing, +l: B.Luck, c: R.Rate, s: R.Rate) -> Run:
  Run{{Env{{gear(t, l), R.per_tick(c), R.per_tick(s)}}, u0()}}

def started(l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {{G.start(Rs.blast_compound(), G.site(three_fed(c, s)), l, Bool.not(G.placed(three_fed(c, s))) || G.dock_short(G.site(three_fed(c, s)), l)) == state(u0()) : G.State}}:
  match l:
    case B.Luck{{o, u}}:
      {{==}}

# The model's start state for this print, for every timing, luck and supply.
def init_eq(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {{G.init(G.Job{{Rs.blast_compound(), three_fed(c, s), t, l}}) == emb(run0(t, l, c, s)) : G.Live}}:
  %Equal.sym(G.Plant, G.compile(G.Job{{Rs.blast_compound(), three_fed(c, s), t, l}}), G.Plant{{parts(gear(t, l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n}}, compiled(t, l, c, s)) :
    {{G.Live{{_, G.start(Rs.blast_compound(), G.site(three_fed(c, s)), l, Bool.not(G.placed(three_fed(c, s))) || G.dock_short(G.site(three_fed(c, s)), l))}} == emb(run0(t, l, c, s)) : G.Live}}
  %Equal.sym(G.State, G.start(Rs.blast_compound(), G.site(three_fed(c, s)), l, Bool.not(G.placed(three_fed(c, s))) || G.dock_short(G.site(three_fed(c, s)), l)), state(u0()), started(l, c, s)) :
    {{G.Live{{G.Plant{{parts(gear(t, l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n}}, _}} == emb(run0(t, l, c, s)) : G.Live}}
  {{==}}
''')
