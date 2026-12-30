import re
src=open('/home/user/mindustry-wiki/model/LastFrame.bend').read()
def cut(a,b=None):
    i=src.index(a); return src[i:(src.index(b,i) if b else None)]
mid=cut("def lose_placed(","# A cell that shows nothing can be replaced.").replace("now: Bool","now: Line")
mid+=cut("def lose_seen(","def dull_seen(")
old=open('mid.bend').read(); mid+=old[old.index("def dull_seen("):]
take='''# ---- A block takes an item ----

def Looks(got: Maybe<&2, B.Cell>, +y: Eye) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      M.Both(M.Yes(eye(y, Some{d})), {B.asleep(Some{d}) == False{} : Bool})

def entry_soon(side: Bool, +k: Nat, +speed: U32, +q: M.Yes(quick(k, speed))) -> M.Yes(W.soon(k, speed, M.entry(side))):
  match side:
    case False{}:
      M.left(W.soon(k, speed, M.entry(False{})), W.soon(k, speed, M.entry(True{})), q)
    case True{}:
      M.right(W.soon(k, speed, M.entry(False{})), W.soon(k, speed, M.entry(True{})), q)

def pushed_eye(load: M.Load, +it: M.Item, +side: Bool, +low: U32, +nap: Nat, y: Eye, +h: M.Yes(belt_eye(y, load, low, nap)), +q: M.Yes(swift(y))) -> Looks(B.belted(M.push(load, it, M.entry(side)), low), y):
  match load y:
    case +load Young{+n}:
      H.no_yes(Looks(B.belted(M.push(load, it, M.entry(side)), low), Young{n}), h)
    case M.Empty{} Unused{+k, +speed, +skip}:
      (W.or_right(bare(M.One{it, M.entry(side)}, low), W.soon(k, speed, M.entry(side)), entry_soon(side, k, speed, q)), {==})
    case M.Empty{} Bearing{+k, +speed, +skip}:
      (entry_soon(side, k, speed, q), {==})
    case M.One{+a, +p} Unused{+k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.One{+a, +p} Bearing{+k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.Two{+a, +p, +b, +r} Unused{+k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.Two{+a, +p, +b, +r} Bearing{+k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.Three{+a, +p, +b, +r, +c, +s} Unused{+k, +speed, +skip}:
      Unit{}
    case M.Three{+a, +p, +b, +r, +c, +s} Bearing{+k, +speed, +skip}:
      Unit{}

def belt_in_eye(free: Bool, +load: M.Load, +it: M.Item, +side: Bool, +low: U32, +nap: Nat, +y: Eye, +h: M.Yes(belt_eye(y, load, low, nap)), +q: M.Yes(swift(y))) -> Looks(B.belt_in(free, load, it, M.entry(side), low), y):
  match free:
    case False{}:
      Unit{}
    case True{}:
      pushed_eye(load, it, side, low, nap, y, h, q)

def belt_take_eye(e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +it: M.Item, +low: U32, +nap: Nat, +y: Eye, +h: M.Yes(belt_eye(y, load, low, nap)), +q: M.Yes(swift(y))) ->
    Looks(B.belt_take(e, armored, belt, load, it, low), y):
  match e:
    case M.Into{k, +side}:
      belt_in_eye(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, it, side, low, nap, y, h, q)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def more_loaded(sand: Nat, +coal: Nat, +h: M.Yes(loaded(sand, coal))) -> M.Yes(loaded(sand, 1n+coal)):
  match sand:
    case 0n:
      {==}
    case 1n+n:
      {==}

# An item more.
def stock_more(it: M.Item, y: Eye, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +h: M.Yes(stock_eye(y, sand, coal, turn, count, had))) -> M.Yes(eye(y, Some{B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)})):
  match it y:
    case M.Silicon{} +y:
      h
    case M.Sand{} Unused{+k, +speed, +skip}:
      h
    case M.Coal{} Unused{+k, +speed, +skip}:
      h
    case M.Sand{} Young{+n}:
      h
    case M.Coal{} Young{+n}:
      h
    case M.Sand{} Bearing{+k, +speed, +skip}:
      +t = {Nat.is_eq(turn, 0n) : Bool}
      +c = {Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had)))) : Bool}
      M.joined(t, c, M.left(t, loaded(sand, coal) && c, h), M.right(loaded(sand, coal), c, M.right(t, loaded(sand, coal) && c, h)))
    case M.Coal{} Bearing{+k, +speed, +skip}:
      +t = {Nat.is_eq(turn, 0n) : Bool}
      +c = {Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had)))) : Bool}
      +g = {M.right(t, loaded(sand, coal) && c, h) : M.Yes(loaded(sand, coal) && c)}
      M.joined(t, loaded(sand, 1n+coal) && c, M.left(t, loaded(sand, coal) && c, h),
        M.joined(loaded(sand, 1n+coal), c, more_loaded(sand, coal, M.left(loaded(sand, coal), c, g)), M.right(loaded(sand, coal), c, g)))

def awake_more(it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) ->
    {B.asleep(Some{B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)}) == False{} : Bool}:
  match it:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def guard_eye(ok: Bool, +it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +y: Eye,
  +h: M.Yes(stock_eye(y, sand, coal, turn, count, had))) -> Looks(B.guard(ok, B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)), y):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      (stock_more(it, y, sand, coal, silicon, tk, turn, buffer, count, had, h), awake_more(it, sand, coal, silicon, tk, turn, buffer, count, had))

# A smelter takes an item in; its clock stands.
def oven_eye(it: M.Item, coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +y: Eye, +h: M.Yes(smelt_eye(y, p))) -> Looks(B.oven_take(coal, sand, made, p, turn, it), y):
  match it:
OVEN
# A router takes an item only while it holds none.
def hub_eye(held: Maybe<&2, M.Item>, +f: B.From, +it: M.Item, y: Eye, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat,
  +h: M.Yes(held_eye(y, held, from, gate, age, sand, coal)), +cf: M.Yes(fair(y, f))) -> Looks(B.hub_take(held, f, it, sand, coal, silicon), y):
  match held y:
    case Some{+i} +y:
      Unit{}
    case None{} Unused{+k, +speed, +skip}:
      +z = {Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n) : Bool}
      (M.joined(z, Bool.not(B.over_of(f) && Nat.is_eq(B.index_of(f), skip)), M.left(z, Bool.not(gate && Nat.is_eq(from, skip)), h), flip_eq(B.over_of(f), skip, B.index_of(f), cf)), {==})
    case None{} Bearing{+k, +speed, +skip}:
      H.no_yes(Looks(B.hub_take(None{}, f, it, sand, coal, silicon), Bearing{k, speed, skip}), M.right(unturned(from, gate, sand, coal, skip), False{}, h))
    case None{} Young{+n}:
      H.no_yes(Looks(B.hub_take(None{}, f, it, sand, coal, silicon), Young{n}), h)

def eq_flip(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+b:
      {==}
    case 1n+a 0n:
      {==}
    case 1n+a 1n+b:
      eq_flip(a, b)

def flip_eq(+o: Bool, +a: Nat, +b: Nat, +h: M.Yes(Bool.not(o && Nat.is_eq(a, b)))) -> M.Yes(Bool.not(o && Nat.is_eq(b, a))):
  %eq_flip(a, b) : M.Yes(Bool.not(o && _))
  h

def take_eye(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(eye(y, cell)), +q: M.Yes(swift(y)), +cf: M.Yes(fair(y, f))) ->
    Looks(B.take(part, cell, dir, f, it, tock), y):
  match cell:
    case None{}:
      H.no_yes(Looks(B.take(part, None{}, dir, f, it, tock), y), h)
'''
parts={'Track':5,'Oven':4,'Hub':1,'Cross':1,'Span':5,'Gate':3,'Lifter':3,'Stack':3,'Sink':0,'Fixed':0}
def cells(name,n,own,call):
    o=f"    case Some{{B.{name}{{{', '.join('+z%d'%i for i in range(n))}}}}}:\n      match part:\n        case None{{}}:\n          Unit{{}}\n"
    for p,k in parts.items():
        o+=f"        case Some{{B.{p}{{{', '.join('+q%d'%i for i in range(k))}}}}}:\n          {call if p==own else 'Unit{}'}\n"
    return o
take+=cells('Belt',3,'Track','belt_take_eye(M.meet(0n, dir, q2), q1, B.belt_of(f), z0, it, z1, z2, y, h, q)')
take+=cells('Smelt',5,'Oven','oven_eye(it, z0, z1, z2, z3, z4, y, h)')
take+=cells('Held',7,'Hub','hub_eye(z0, f, it, y, z1, z2, z3, z4, z5, z6, h, cf)')
take+=cells('Stock',8,'Span','guard_eye(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n) && (B.link_of(f) || B.not_ahead(q2, dir)), it, z0, z1, z2, z3, z4, z5, z6, z7, y, h)')
for name,n in (('Lanes',5),('Flips',4),('Lift',3),('Tray',6),('Still',0)):
    a=', '.join('z%d'%i for i in range(n)); b=', '.join('+z%d'%i for i in range(n))
    take+=f"    case Some{{B.{name}{{{b}}}}}:\n      H.no_yes(Looks(B.take(part, Some{{B.{name}{{{a}}}}}, dir, f, it, tock), y), h)\n"
oven='''    case M.Coal{}:
      guard_smelt(Nat.is_lt(coal, 10n), 1n+coal, sand, made, p, turn, y, h)
    case M.Sand{}:
      guard_smelt(Nat.is_lt(sand, 10n), coal, 1n+sand, made, p, turn, y, h)
    case M.Silicon{}:
      Unit{}

def guard_smelt(ok: Bool, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +y: Eye, +h: M.Yes(smelt_eye(y, p))) -> Looks(B.guard(ok, B.Smelt{coal, sand, made, p, turn}), y):
  match ok:
    case True{}:
      (h, {==})
    case False{}:
      Unit{}

'''
take=take.replace('OVEN\n',oven).replace("oven_eye(it: M.Item, coal: Nat","oven_eye(it: M.Item, +coal: Nat")
place=cut("def got_placed(","def flips_dull(")
rest=cut("def flip_seen(")
# got_placed by hand
g='''
def got_shows(+cell: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, +d: B.Cell, +y: Eye, +e: {cell == c : Maybe<&2, B.Cell>}, g: Looks(Some{d}, y)) -> Shows(y, d, B.asleep(cell), c):
  match g:
    case Pair{a, b}:
      (a, (b, Equal.cong(Maybe<&2, B.Cell>, Bool, z => B.asleep(z), cell, c, e)))

def got_placed(got: Maybe<&2, B.Cell>, +w: B.Work, +i: Nat, +cell: Maybe<&2, B.Cell>, +now: Line, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, g: M.Yes(Nat.is_eq(i, j)) -> Looks(got, y)) ->
    M.Yes(placed(now, y, j, B.stored(got, B.asleep(cell), Some{i}, w))):
  match got:
    case None{}:
      lose_placed(w, now, y, j, h)
    case Some{+d}:
      put_placed(w, now, y, i, d, B.asleep(cell), j, h, +e => got_shows(cell, List.get(&2, B.Cell, B.cells_of(w), j), d, y, at_other(cell, B.cells_of(w), i, j, ec, e), g(e)))

'''.replace("  match g:\n    case Pair{a, b}:\n      (a,","  (a, b) = g\n  (a,").replace("\n      (a, (b","\n  (a, (b")
g=g+place[place.index("def nowhere_placed("):].replace("now: Bool","now: Line")
g=g.replace("+j: Nat, +h: M.Yes(placed(now, y, j, w)), +ec: {cell == B.cell_at","+j: Nat, +sw: M.Yes(swift(y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(placed(now, y, j, w)), +ec: {cell == B.cell_at")
g=g.replace("+j: Nat, +h: M.Yes(seen(now, y, j, w)), +ec: {cell == B.cell_at","+j: Nat, +sw: M.Yes(swift(y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(now, y, j, w)), +ec: {cell == B.cell_at")
g=g.replace("placed_eye(w, now, y, j, h))))","placed_eye(w, now, y, j, h)), sw, cf))").replace("final_placed(me, w, part, cell, dir, f, it, tock, now, y, j, h, ec)","final_placed(me, w, part, cell, dir, f, it, tock, now, y, j, sw, cf, h, ec)")
g=g.replace("(%Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), j),","(%Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), j),")
g+='''def toggle_awake(f: B.Sides, d: Game.Rot) -> {B.asleep(Some{B.toggle(f, d)}) == False{} : Bool}:
  match f d:
    case B.Sides{e, n, w, s} Game.East{}:
      {==}
    case B.Sides{e, n, w, s} Game.North{}:
      {==}
    case B.Sides{e, n, w, s} Game.West{}:
      {==}
    case B.Sides{e, n, w, s} Game.South{}:
      {==}

def flips_awake(f: B.Sides) -> {False{} == B.asleep(Some{H.flips_cell(f)}) : Bool}:
  match f:
    case B.Sides{e, n, w, s}:
      {==}

def flips_blind(f: B.Sides, +d: Game.Rot, +y: Eye, +h: M.Yes(eye(y, Some{H.flips_cell(f)}))) -> M.Yes(eye(y, Some{B.toggle(f, d)})):
  match f:
    case B.Sides{e, n, w, s}:
      H.no_yes(M.Yes(eye(y, Some{B.toggle(B.Sides{e, n, w, s}, d)})), h)

'''
rest=rest.replace("j, h, ec, flips_dull(f, y))","j, h, ec, +e => flips_blind(f, d, y, e), flips_awake(f), toggle_awake(f, d))")
rest=re.sub(r"(dull_seen\(.*?, j, h, ec), \{==\}\)",r"\1, e => e, {==}, {==})",rest)
rest=rest.replace("now: Bool","now: Line")
# thread np (and cf where the giver f is a parameter) through every law that has the parts
defs=re.split(r'(?m)^(?=def |# )',rest); info={}
head=lambda c: c[:re.search(r'(?m):\n  match|:\n  \S|:\n',c).start()] if c.startswith('def ') else ''
for c in defs:
    m=re.match(r'def (\w+_seen)\((.*?)\) ->',c,re.S)
    if m and ('+y: Eye' in m[2]):
        a=m[2]; info[m[1]]=('+parts:' in a, '+f: B.From' in a)
out=[]
def args(s,i):
    d=0; st=i; r=[]
    while True:
        ch=s[i]
        if ch in '([{<': d+=1
        elif ch in ')]}' : 
            if d==0: r.append(s[st:i]); return r,i
            d-=1
        elif ch=='>' and s[i-1] not in '=-': d-=1
        elif ch==',' and d==0: r.append(s[st:i]); st=i+1
        i+=1
def fix(c):
    m=re.match(r'def (\w+)\(',c); me=m[1] if m else None
    res=''; i=0
    for mm in re.finditer(r'(?<![\w.])(\w+_seen)\(',c):
        pass
    # rewrite calls from the innermost outwards by repeated scanning
    pos=0; txt=c
    calls=[x.start() for x in re.finditer(r'(?<![\w.])(\w+_seen)\(',txt)]
    for st in reversed(calls):
        n=re.match(r'\w+',txt[st:])[0]
        if n not in info or not info[n][0]: continue
        a,e=args(txt,st+len(n)+1)
        isdef=(st==4 and me==n)
        # the place right after the parameter j
        if isdef:
            k=[q for q,x in enumerate(a) if x.strip().startswith('+y: Eye')][0]+1
            ins=' +np: M.Yes(clear(parts, y))'+(', +cf: M.Yes(fair(y, f))' if info[n][1] else '')
        else:
            k=[q for q,x in enumerate(a) if x.strip()=='y'][0]+1
            own=[x.strip() for x in a]
            ins=' np'
            if info[n][1]: ins+=', cf' if 'f' in own else ', {==}'
        a.insert(k+1,ins); txt=txt[:st+len(n)+1]+','.join(a)+txt[e:]
    return txt
rest=''.join(fix(c) for c in defs)
info2=info
import json; json.dump(info,open('info.json','w'))
allt=mid+take+g+rest
allt=re.sub(r'(?<![\w.])(put_broken|lose_broken|ship_broken|stored_broken|or_right|or_left|or_else|requeue_broken|not_or)\(',r'W.\1(',allt)
allt=re.sub(r'def W\.',r'def ',allt)
allt=re.sub(r'\bBroken\b','Fault',allt); allt=re.sub(r'\bPlace\b','Sits',allt)
open('rest.bend','w').write(allt)
