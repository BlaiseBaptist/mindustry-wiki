cells={'Belt':3,'Smelt':5,'Held':7,'Lanes':5,'Stock':8,'Flips':4,'Lift':3,'Tray':6,'Still':0}
parts={'Track':5,'Oven':4,'Hub':1,'Cross':1,'Span':5,'Gate':3,'Lifter':3,'Stack':3,'Sink':0,'Fixed':0}
def pat(c,n,q='z'):
    b=', '.join('+%s%d'%(q,i) for i in range(n)); return "B.%s{%s}"%(c,b),"B.%s{%s}"%(c,b.replace('+',''))
HY='''+ro: M.Yes(S.hands(far, parts, p, i, j)), +h: M.Yes(V.eye(full(parts, p, i, k), Some{c})),'''
s='''
# ---- Any block that leads ----

'''
def head(name,params,pp):
    return f'''def {name}({params}c: B.Cell, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat,
  +h: M.Yes(V.eye(full(parts, {pp}, i, k), Some{{c}})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, PART, Q.rawm(), c)), LL
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, {pp}, i, k, B.warm_of(t), B.update({pp}, c, parts, t, i, w)):
  match c:
'''
def rest(own,pp,why='h'):
    o=''
    for c,n in cells.items():
        if c==own: continue
        a,b=pat(c,n)
        o+=f"    case {a}:\n      H.no_yes(Stepped(parts, last, j, {pp}, i, k, B.warm_of(t), B.update({pp}, {b}, parts, t, i, w)), h)\n"
    return o
# belt
pp="belt_part(speed, arm, rot, to)"
s+=head("lead_belt","",pp).replace("(c: B.Cell","(c: B.Cell, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat",1).replace("PART","B.Track{speed, arm, rot, Some{to}, False{}}").replace("LL","+l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j)),")
s+='''    case B.Belt{+load, +low, +nap}:
      belt_step(load, low, nap, parts, last, t, i, j, w, speed, arm, rot, to, k, B.warm_of(t), M.right(Nat.is_eq(nap, 0n), V.nears(load, k, speed), h), cl, l, ga, np, fr)
'''+rest('Belt',pp)
pp="hub_part(to, dir, more)"
s+="\n"+head("lead_hub","",pp).replace("(c: B.Cell","(c: B.Cell, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>",1).replace("PART","B.Hub{B.Way{to, dir} <> more}").replace("LL","+l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),")
s+='''    case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
      hub_all(held, from, gate, age, sand, coal, silicon, parts, last, t, i, j, w, to, dir, more, k, B.warm_of(t), h, cl, l, ga, np, fr)
'''+rest('Held',pp)
ST="store_ok(Q.rawk(), coal, sand, silicon)"
SIL='''no_sil(coal, sand, silicon, M.left(H.store_ok(Q.rawk(), coal, sand, silicon), H.queue_ok(Q.rawk(), buffer), cl))'''
pp="span_part(to, dir, open, near)"
s+='''
def no_sil(+coal: Nat, +sand: Nat, +silicon: Nat, +h: M.Yes(H.store_ok(Q.rawk(), coal, sand, silicon))) -> M.Yes(H.imp(H.some(silicon), False{})):
  +a = H.imp(H.some(coal), True{})
  +b = H.imp(H.some(sand), True{})
  +c = H.imp(H.some(silicon), False{})
  M.right(b, c, M.right(a, b && c, h))

'''
s+=head("lead_span","",pp).replace("(c: B.Cell","(c: B.Cell, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>",1).replace("PART","B.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}").replace("LL","+l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(i), j)),")
s+=f'''    case B.Stock{{+sand, +coal, +silicon, +take, 0n, +buffer, +count, +had}}:
      +a = V.loaded(sand, coal)
      +b = Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had))))
      phase_step(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && had))), B.warm_of(t), had, count, take, sand, coal, silicon, parts, last, t, i, j, w, to, dir, open, near, k, {{==}}, M.left(a, b, h), M.right(a, b, h), {SIL}, l, ga, np, fr)
    case B.Stock{{+sand, +coal, +silicon, +take, 1n++turn, +buffer, +count, +had}}:
      H.no_yes(Stepped(parts, last, j, {pp}, i, k, B.warm_of(t), B.update({pp}, B.Stock{{sand, coal, silicon, take, 1n+turn, buffer, count, had}}, parts, t, i, w)), h)
'''+rest('Stock',pp)
pp="end_part(phase, powered, open, to, dir, more)"
s+="\n"+head("lead_end","",pp).replace("(c: B.Cell","(c: B.Cell, +phase: Bool, +powered: Bool, +to: Nat, +dir: Game.Rot, +open: B.Sides, +more: +List<B.Way>",1).replace("PART","B.Span{phase, powered, None{}, open, B.Way{to, dir} <> more}").replace("LL","+op: M.Yes(B.bit(open, dir)), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),")
s+=f'''    case B.Stock{{+sand, +coal, +silicon, +take, 0n, +buffer, +count, +had}}:
      end_step(phase, powered, sand, coal, silicon, take, buffer, count, parts, last, t, i, j, w, to, dir, open, more, k, B.warm_of(t), M.left(V.loaded(sand, coal), Nat.is_le(2n, Nat.add(7n, Nat.add(count, M.ones(had)))), h), op,
        give_on(parts, last, t, Some{{to}}, dir, B.plain(i), lead_item(B.has(sand)), j, w, l, ga, lead_raw(B.has(sand)), np, {{==}}, fr))
    case B.Stock{{+sand, +coal, +silicon, +take, 1n++turn, +buffer, +count, +had}}:
      H.no_yes(Stepped(parts, last, j, {pp}, i, k, B.warm_of(t), B.update({pp}, B.Stock{{sand, coal, silicon, take, 1n+turn, buffer, count, had}}, parts, t, i, w)), h)
'''+rest('Stock',pp)
# dispatcher
s+='''
def lead_step(p: B.Part, +far: Nat, +c: B.Cell, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +k: Nat, +ro: M.Yes(S.hands(far, parts, Some{p}, i, j)),
  +h: M.Yes(V.eye(full(parts, Some{p}, i, k), Some{c})), +cl: M.Yes(H.hold(parts, Q.raws(parts), i, p, Q.rawm(), c)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, Some{p}, i, k, B.warm_of(t), B.update(Some{p}, c, parts, t, i, w)):
  match p:
    case B.Track{+speed, +arm, +rot, Some{+to}, False{}}:
      lead_belt(c, speed, arm, rot, to, parts, last, t, i, j, w, k, h, cl, M.right(S.quick(S.soonest(far, 0n, speed), speed), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), rot, B.supply(i), j), ro), ga, np, fr)
    case B.Hub{Con{B.Way{+to, +dir}, +more}}:
      lead_hub(c, to, dir, more, parts, last, t, i, j, w, k, h, cl, M.right(Bool.not(S.is_over(List.get(&2, B.Part, parts, to))), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro), ga, np, fr)
    case B.Span{True{}, True{}, Some{B.Way{+to, +dir}}, +open, +near}:
      lead_span(c, to, dir, open, near, parts, last, t, i, j, w, k, h, cl, ro, ga, np, fr)
    case B.Span{+phase, +powered, None{}, +open, Con{B.Way{+to, +dir}, +more}}:
      lead_end(c, phase, powered, to, dir, open, more, parts, last, t, i, j, w, k, h, cl, M.left(B.bit(open, dir), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro),
        M.right(B.bit(open, dir), S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j), ro), ga, np, fr)
'''
no=["B.Track{+speed, +arm, +rot, None{}, +al}","B.Track{+speed, +arm, +rot, Some{+to}, True{}}","B.Hub{Nil{}}","B.Span{True{}, False{}, Some{+way}, +open, +near}","B.Span{False{}, +powered, Some{+way}, +open, +near}","B.Span{+phase, +powered, None{}, +open, Nil{}}"]
for p,n in parts.items():
    if p not in('Track','Hub','Span'): no.append(pat(p,n,'q')[0])
for a in no:
    b=a.replace('+','')
    s+=f"    case {a}:\n      H.no_yes(Stepped(parts, last, j, Some{{{b}}}, i, k, B.warm_of(t), B.update(Some{{{b}}}, c, parts, t, i, w)), ro)\n"
# idle
s+='''
# ---- A block of the trail that holds nothing ----

# Its own update changes nothing but its own cell, and it stays ready.
def Idle(r: B.Moved, +w: B.Work, +y: V.Eye) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Both(M.Yes(V.eye(y, Some{c})), {v == w : B.Work})

# No linked bridge, whose items take their time.
def plain_part(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Span{False{}, powered, Some{way}, open, near}}:
      False{}
    case o:
      True{}

def none3(ok: Bool, +a: Bool, +b: Bool, +c: Bool) -> {B.first3(ok && (False{} && a), ok && (False{} && b), ok && (False{} && c)) == None{} : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def nothing() -> B.Offer:
  B.Offer{False{}, False{}, False{}, B.all_sides(), None{}}

def none_due(now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides, way: B.Way) -> {B.due(now, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}, way) == None{} : Maybe<&2, M.Item>}:
  match now way:
    case True{} B.Way{+to, +dir}:
      +p = List.get(&2, B.Part, parts, to)
      +c = List.get(&2, B.Cell, cells, to)
      none3(B.bit(open, dir) && True{}, B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Sand{}), B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Coal{}), B.accepts(3n, parts, cells, Some{to}, p, c, dir, f, M.Silicon{}))
    case False{} way:
      {==}

def none_seek(ways: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) ->
    {B.seek(ways, n, turn, late, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), None{}, none_due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, open, way)) :
        {B.found(_, way, n, u => B.seek(r, 1n+n, turn, late, parts, cells, f, o)) == None{} : Maybe<&2, B.Found>}
      none_seek(r, 1n+n, turn, late, parts, cells, f, open)

def none_scan(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +open: B.Sides) -> {B.scan(ways, turn, parts, cells, f, B.Offer{False{}, False{}, False{}, open, None{}}) == None{} : Maybe<&2, B.Found>}:
  +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, parts, cells, f, o), None{}, none_seek(ways, 0n, turn, True{}, parts, cells, f, open)) : {B.or_early(_, ways, turn, parts, cells, f, o) == None{} : Maybe<&2, B.Found>}
  none_seek(ways, 0n, turn, False{}, parts, cells, f, open)

def idle_phase(now: Bool, take: M.Item, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +h: M.Yes(Nat.is_eq(turn, 0n))) ->
    Idle(B.phase_go(now, count, take, 0n, 0n, 0n, turn, parts, t, i, to, dir, w), w, V.Unused{1n, k, speed, skip}):
  match now take:
    case False{} +take:
      (h, {==})
    case True{} M.Sand{}:
      (h, {==})
    case True{} M.Coal{}:
      (h, {==})
    case True{} M.Silicon{}:
      (h, {==})

'''
IDH='''def {name}(c: B.Cell, {par}+parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{{c}})), +h: M.Yes(V.eye(V.Unused{{{kd}, k, speed, skip}}, Some{{c}}))) ->
    Idle(B.update(Some{{{pp}}}, c, parts, t, i, w), w, V.Unused{{{kd}, k, speed, skip}}):
  match c:
'''
pats=[("Belt",["B.Belt{M.One{+a, +x}, +low, +nap}","B.Belt{M.Two{+a, +x, +b, +z}, +low, +nap}","B.Belt{M.Three{+a, +x, +b, +z, +e, +r}, +low, +nap}"]),
("Stock",["B.Stock{1n++a, +b, +e, +take, +turn, +buffer, +count, +had}","B.Stock{0n, 1n++b, +e, +take, +turn, +buffer, +count, +had}","B.Stock{0n, 0n, 1n++e, +take, +turn, +buffer, +count, +had}"]),
("Held",["B.Held{Some{+x}, +from, +gate, +age, +sand, +coal, +silicon}"])]
def idle(name,par,kd,pp,own,first):
    o=IDH.format(name=name,par=par,kd=kd,pp=pp)+first
    G=lambda b:f"H.no_yes(Idle(B.update(Some{{{pp}}}, {b}, parts, t, i, w), w, V.Unused{{{kd}, k, speed, skip}}), %s)"
    for c,l in pats:
        if c==own:
            for a in l: o+=f"    case {a}:\n      "+G(a.replace('1n++','1n+').replace(' +',' ').replace('{+','{'))%'va'+"\n"
    for c,n in cells.items():
        if c!=own:
            a,b=pat(c,n); o+=f"    case {a}:\n      "+G(b)%'h'+"\n"
    return o+"\n"
s+=idle("idle_belt","+q0: U32, +q1: Bool, +q2: Game.Rot, +q3: Maybe<&2, Nat>, +q4: Bool, ","0n","B.Track{q0, q1, q2, q3, q4}","Belt","    case B.Belt{M.Empty{}, +low, +nap}:\n      ({==}, {==})\n")
s+=idle("idle_hub","+near: +List<B.Way>, ","2n","B.Hub{near}","Held","    case B.Held{None{}, +from, +gate, +age, +sand, +coal, +silicon}:\n      (h, {==})\n")
s+=idle("idle_span","+powered: Bool, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, ","1n","B.Span{True{}, powered, Some{B.Way{to, dir}}, open, near}","Stock",'''    case B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}:
      +n = Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))
      idle_phase(Nat.is_le(2n, n), take, n, turn, parts, t, i, to, dir, w, k, speed, skip, h)
''')
s+=idle("idle_end","+phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, ","1n","B.Span{phase, powered, None{}, open, near}","Stock",'''    case B.Stock{0n, 0n, 0n, +take, +turn, +buffer, +count, +had}:
      +o = {B.Offer{False{}, False{}, False{}, open, None{}} : B.Offer}
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(w), B.plain(i), o), None{}, none_scan(near, turn, parts, B.cells_of(w), B.plain(i), open)) :
        Idle(B.out_go(B.emit(_, parts, t, B.plain(i), w), 0n, 0n, 0n, take, turn, buffer, count, w), w, V.Unused{1n, k, speed, skip})
      (h, {==})
''')
s+='''def idle_step(p: B.Part, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +k: Nat, +speed: U32, +skip: Nat, +pl: M.Yes(plain_part(Some{p})), +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{kind_part(Some{p}), k, speed, skip}, Some{c}))) ->
    Idle(B.update(Some{p}, c, parts, t, i, w), w, V.Unused{kind_part(Some{p}), k, speed, skip}):
  match p:
    case B.Track{+q0, +q1, +q2, +q3, +q4}:
      idle_belt(c, q0, q1, q2, q3, q4, parts, t, i, w, k, speed, skip, va, h)
    case B.Hub{+near}:
      idle_hub(c, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{True{}, +powered, Some{B.Way{+to, +dir}}, +open, +near}:
      idle_span(c, powered, to, dir, open, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{+phase, +powered, None{}, +open, +near}:
      idle_end(c, phase, powered, open, near, parts, t, i, w, k, speed, skip, va, h)
    case B.Span{False{}, +powered, Some{+way}, +open, +near}:
      H.no_yes(Idle(B.update(Some{B.Span{False{}, powered, Some{way}, open, near}}, c, parts, t, i, w), w, V.Unused{1n, k, speed, skip}), pl)
'''
for p,n in parts.items():
    if p in('Track','Hub','Span'): continue
    a,b=pat(p,n,'q')
    s+=f"    case {a}:\n      Empty.absurd(Idle(B.update(Some{{{b}}}, c, parts, t, i, w), w, V.Unused{{3n, k, speed, skip}}), odd_kind(c, k, speed, skip, va, h))\n"
s+='''
def odd_kind(c: B.Cell, +k: Nat, +speed: U32, +skip: Nat, +va: M.Yes(vacant(Some{c})), +h: M.Yes(V.eye(V.Unused{3n, k, speed, skip}, Some{c}))) -> Empty:
  match c:
'''
for c,n in cells.items():
    s+=f"    case {pat(c,n)[0]}:\n      M.clash({'h' if c in('Belt','Held','Stock') else 'va'})\n"
open('/opt/w/lead/trail7.bend','w').write(s)
