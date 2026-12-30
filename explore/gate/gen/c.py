from lib import *
out='\n# ---- The state in the proof ----\n\n'
out+=rec('Pot','p_',[('coal','Nat'),('sand','Nat'),('made','Nat'),('prog','U32'),('turn','Nat'),('left','Nat'),('seen','Bool'),('did','Nat')]).replace('type Pot',"# A smelter. left: the full steps before the last of its craft. seen: visited in\n# this tick, did: 1 if it worked then.\ntype Pot",1)
out+=rec('Strip','s_',[('load','M.Load'),('low','U32'),('nap','Nat'),('due','Dr.Due'),('room','Nat')]).replace('type Strip',"# A belt and the deadlines of its items. room (of the outlet's belt only): what the last\n# deadline is counted as, one less at each visit.\ntype Strip",1)
out+=rec('Z','z_',[('a','Pot'),('b','Pot'),('f','B.Sides'),('coal','Strip'),('sand','Strip'),('out','Strip'),('n7','Nat'),('n8','Nat'),('done','+List<Nat>'),('sold','Nat'),('v','Bool')]).replace('type Z',"# The print in a tick. a, b: smelters 0 and 1. coal, sand, out: belts 6, 2 and 4.\n# v: belt 4 was visited.\ntype Z",1)
out+=rec('Env','e_',[('t','M.Timing'),('l','B.Luck'),('k','B.Tick'),('m','Nat'),('owed','Nat'),('ac','Nat'),('hc','Nat'),('as_','Nat'),('hs','Nat'),('h0','Nat'),('pa','U32'),('pb','U32'),('o','U32'),('g','U32'),('v','Nat'),('u','Nat'),('lag','Nat'),
  ('sg','U32'),('md','U32'),('gg','U32'),('qq','U32'),('pp','U32'),('y0','U32'),('y1','U32')]).replace('type Env',"# What stays the same in a tick. m, owed: see GateStock.bend. ac, hc, as_, hs: its a and h for\n# coal and sand. pa, pb: the progress at the start. o, g, sg, md: one belt, one gap, a side's gap, the\n# middle.# lag: the ticks since the timer last fired. gg, qq, pp: GateBelt.bend's marks. y0, y1: some\n# item of the sand's belt is no further than y0 before its visit, y1 after it.\ntype Env",1)
def belt(s): return f"B.Belt{{s_load({s}), s_low({s}), s_nap({s})}}"
def face(f): return f"B.Flips{{B.bit({f}, Game.East{{}}), B.bit({f}, Game.North{{}}), B.bit({f}, Game.West{{}}), B.bit({f}, Game.South{{}})}}"
def smelt(p): return f"B.Smelt{{p_coal({p}), p_sand({p}), p_made({p}), p_prog({p}), p_turn({p})}}"
out+=f'''def smelt(+p: Pot) -> B.Cell:
  {smelt('p')}

def flips(+f: B.Sides) -> B.Cell:
  {face('f')}

def belt_of(+s: Strip) -> B.Cell:
  {belt('s')}

def bare(+n: Nat) -> B.Cell:
  B.Belt{{M.Empty{{}}, M.one(), n}}

def board(+a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat) -> +List<B.Cell>:
  [smelt(a), smelt(b), belt_of(c), flips(f), belt_of(o), B.Still{{}}, belt_of(k), bare(n7), bare(n8), B.Still{{}}]

def cells(+z: Z) -> +List<B.Cell>:
  board(z_a(z), z_b(z), z_f(z), z_coal(z), z_sand(z), z_out(z), z_n7(z), z_n8(z))

def work_at(+z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{{cells(z), z_done(z), todo, z_sold(z), False{{}}, False{{}}}}

def plan(+e: Env) -> +List<B.Part>:
  parts(e_t(e), e_l(e))

# ---- The facts ----

def works(+z: Z) -> Nat:
  Nat.add(p_did(z_a(z)), p_did(z_b(z)))

def seens(+z: Z) -> Nat:
  Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))

def lefts(+z: Z) -> Nat:
  Nat.add(p_left(z_a(z)), p_left(z_b(z)))

def items(+x: Nat, +y: Nat, +n: Nat) -> Nat:
  Nat.add(x, Nat.add(y, n))

# The work the print holds as coal, and as sand.
def coal_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), Dr.many(s_due(z_coal(z))))), lefts(z))

def sand_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), Dr.many(s_due(z_sand(z))))), lefts(z))

# A smelter not yet seen stands as at the start; one seen made a full step or none.
def Shift(+t: M.Timing, seen: Bool, +did: Nat, +p0: U32, +p: U32) -> Data:
  match seen:
    case False{{}}:
      M.Both({{did == 0n : Nat}}, {{p == p0 : U32}})
    case True{{}}:
      St.OneOf(M.Both({{did == 1n : Nat}}, {{p == T.pace(t, p0) : U32}}), M.Both({{did == 0n : Nat}}, {{p == p0 : U32}}))

'''
out+=bundle('PotOk','+t: M.Timing, +p0: U32, +p: Pot','t, p0, p',[('coal','T.Le(p_coal(p), 10n)'),('sand','T.Le(p_sand(p), 10n)'),('craft','Cr.Craft(t, p_left(p), p_prog(p))'),('shift','Shift(t, p_seen(p), p_did(p), p0, p_prog(p))')])
out+='''# Every smelter seen so far worked, or the print is short of coal or of sand.
def Stall(+seen: Nat, +did: Nat, +cx: Nat, +sx: Nat) -> Data:
  St.OneOf(T.Le(seen, did), St.OneOf(T.Le(cx, 598n), T.Le(sx, 358n)))

# A belt's own facts. v, c, j: Drift.bend's.
'''
out+=bundle('Lane','+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip','o, v, c, j, it, s',[('row','Dr.Row(o, v, c, it, s_due(s), s_load(s))'),('tall','T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c))'),('nap','St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat})')])
out+='''# An inlet's belt: seen by this tick, or still to be seen. a, h, y, d: GateStock.bend's.
def Drawing(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +s: Strip, +ahead: Nat) -> Data:
  St.OneOf(M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s))), {s_low(s) == Dr.lowest(s_load(s)) : U32}),
    M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(s_due(s))), T.Le(1n, ahead)))

# The sand's belt is empty, or some item is near its start.
def Age(+y0: U32, +y1: U32, +s: Strip, +ahead: Nat) -> Data:
  St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, St.OneOf(M.Both(Gb.Young(y1, s_load(s)), {ahead == 0n : Nat}), M.Both(Gb.Young(y0, s_load(s)), T.Le(1n, ahead))))

# Smelter 0 has nothing to bring silicon onto the sand's belt with, or that belt is shut to it.
def Seal(+p: Pot, +s: Strip) -> Data:
  St.OneOf(T.Le(Nat.add(p_sand(p), p_made(p)), 0n), M.Both(T.Le(1n, Dr.many(s_due(s))), {M.open(s_low(s), True{}) == False{} : Bool}))

# The outlet's belt. held: what the silicon waiting for it weighs, spare: what the crafts leave.
'''
out+=bundle('Outlet','+s: Strip, +v: Bool, +held: Nat, +spare: Nat, +ahead: Nat, +past: Nat','s, v, held, spare, ahead, past',[
 ('fit','T.Le(Dr.rear(s_due(s)), s_room(s))'),
 ('low','St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(s))), T.Le(9n, s_room(s))), {M.open(s_low(s), True{}) == True{} : Bool})'),
 ('pot','T.Le(Nat.add(Nat.mul(3n, s_room(s)), Nat.add(held, Nat.mul(3n, M.ones(v)))), Nat.add(spare, 24n))'),
 ('past','T.Le(past, M.ones(v))'),
 ('once','St.OneOf({v == False{} : Bool}, St.OneOf({ahead == 0n : Nat}, T.Le(10n, s_room(s))))')])
out+='''# Silicon waits in a smelter only while the outlet's belt has a while to go. On a tick of
# the timer this starts anew.
def Wait(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +lag: Nat, +room: Nat) -> Data:
  match fire seen:
    case True{} True{}:
      St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, M.ones(v))))
    case _ _:
      St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag))))

def silicon(+z: Z) -> Nat:
  Nat.add(Nat.add(p_made(z_a(z)), p_made(z_b(z))), Nat.add(Dr.many(s_due(z_out(z))), z_sold(z)))

# Under Nominal: no work is lost.
def Kept(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 78n))

def known(k: Nat) -> Bool:
  match k:
'''
for i in range(10): out+=f"    case {i}n:\n      {'False' if i in (3,5) else 'True'}{{}}\n"
out+='''    case o:
      False{}

def nods(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

def dozing(+z: Z) -> Nat:
  Nat.add(nods(s_nap(z_coal(z))), Nat.add(nods(s_nap(z_sand(z))), Nat.add(nods(s_nap(z_out(z))), Nat.add(nods(z_n7(z)), nods(z_n8(z))))))

'''
f=[]
for q,i in (('a',0),('b',1)):
    f+=[('d'+q,f'{{Or.tally(z_done(z), {i}n) == M.ones(p_seen(z_{q}(z))) : Nat}}'),('q'+q,f'{{Nat.add(Or.tally(todo, {i}n), M.ones(p_seen(z_{q}(z)))) == 1n : Nat}}')]
for q,i in (('coal',6),('sand',2),('out',4)):
    s=f'Nat.add(Or.tally(todo, {i}n), Nat.add(Or.tally(z_done(z), {i}n), nods(s_nap(z_{q}(z)))))'
    f+=[('in_'+q,f'T.Le(1n, {s})'),('up_'+q,f'T.Le({s}, 1n)')]
f+=[('todo','Or.All(~known, todo)'),('done','Or.All(~known, z_done(z))'),('len','T.Le(Nat.add(M.len(todo), Nat.add(M.len(z_done(z)), dozing(z))), 8n)'),('fuel','T.Le(Nat.add(dozing(z), Nat.mul(2n, M.len(todo))), n)')]
ORD=f
out+=bundle('Ord','+n: Nat, +z: Z, +todo: +List<Nat>','n, z, todo',f,"# The update list: every smelter once, every belt listed or asleep, n visits enough.\n")
MADE='Nat.add(Nat.mul(40n, p_made(z_a(z))), Nat.mul(80n, p_made(z_b(z))))'
SPARE='Nat.add(Nat.add(p_left(z_a(z)), M.ones(p_seen(z_a(z)))), Nat.mul(2n, Nat.add(p_left(z_b(z)), M.ones(p_seen(z_b(z))))))'
OUTA=f'z_out(z), z_v(z), {MADE}, {SPARE}, Or.tally(todo, 4n), Or.tally(z_done(z), 4n)'
g=[(q,f'PotOk(e_t(e), e_p{q}(e), z_{q}(z))') for q in 'ab']
g+=[('stall','Stall(seens(z), works(z), coal_x(z), sand_x(z))'),('warm','St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(z), 598n))'),
 ('coal','Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z))'),('sand','Lane(e_o(e), e_u(e), 12n, 28n, M.Sand{}, z_sand(z))'),
 ('out','Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_out(z))'),
 ('ci','Drawing(e, 40n, 798n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), 7n, z_coal(z), Or.tally(todo, 6n))'),
 ('si','Drawing(e, 20n, 458n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), 17n, z_sand(z), Or.tally(todo, 2n))'),
 ('gc','Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_coal(z)))'),('gs','Gb.Apart(e_gg(e), e_qq(e), e_pp(e), s_load(z_sand(z)))'),
 ('age','Age(e_y0(e), e_y1(e), z_sand(z), Or.tally(todo, 2n))'),('seal','Seal(z_a(z), z_sand(z))'),
 ('o4',f'Outlet({OUTA})')]
g+=[('t'+q,f'Wait(B.fire_of(e_k(e)), p_seen(z_{q}(z)), p_made(z_{q}(z)), z_v(z), e_lag(e), s_room(z_out(z)))') for q in 'ab']
g+=[('kept','Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z))'),('ord','Ord(n, z, todo)')]
FACTS=g
out+=bundle('Facts','+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>','e, n, z, todo',g,"# All that holds before every visit of a tick, with n visits enough for the rest.\n")
out+='''# The two speeds of belt, the timer's wait, the gaps, and the steps of the sand.
'''
out+=bundle('Gear','+e: Env','e',[('fast','Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n)'),('wide','Dr.Wide(e_o(e), e_v(e), 5n, 12n)'),('slow','Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n)'),('broad','Dr.Wide(e_o(e), e_u(e), 12n, 28n)'),('lag','T.Le(e_lag(e), 5n)'),
 ('marks','Gb.Marks(e_o(e), e_g(e), e_gg(e), e_qq(e), e_pp(e))'),('side','{M.side_gap() == e_sg(e) : U32}'),('far','T.Le(Nat.add(1n+T.val(e_sg(e)), Nat.mul(8n, e_u(e))), T.val(e_o(e)))'),
 ('mid','M.Both({M.entry(True{}) == e_md(e) : U32}, Dr.Near(e_o(e), e_md(e), Nat.mul(16n, e_u(e))))'),('step','Gb.Step(e_y0(e), 18790482, e_y1(e))'),('shy','T.Below(e_y1(e), M.side_gap())')])
out+='''def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  '''+sigma([('z','Z'),('todo','+List<Nat>')],'M.Both({w == work_at(z, todo) : B.Work}, M.Both(Gear(e), Facts(e, n, z, todo)))')+'''

'''
if __name__=='__main__': open('./c.bend','w').write(out)
