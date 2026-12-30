from lib import *
out='\n# ---- The state in the proof ----\n\n'
out+=rec('Pot','p_',[('coal','Nat'),('sand','Nat'),('made','Nat'),('prog','U32'),('turn','Nat'),('left','Nat'),('seen','Bool'),('did','Nat')]).replace('type Pot',"# A smelter. left: the full steps before the last of its craft. seen: visited in\n# this tick, did: 1 if it worked then.\ntype Pot",1)
out+=rec('Strip','s_',[('load','M.Load'),('low','U32'),('nap','Nat'),('due','Dr.Due')]).replace('type Strip',"# A belt and the deadlines of its items.\ntype Strip",1)
out+=rec('Z','z_',[('a','Pot'),('b','Pot'),('c','Pot'),('f1','B.Sides'),('f2','B.Sides'),('f7','B.Sides'),('coal','Strip'),('sand','Strip'),('out','Strip'),('side','Strip'),('n11','Nat'),('n12','Nat'),('done','+List<Nat>'),('sold','Nat'),('v6','Bool'),('l6','Nat'),('v10','Bool'),('l10','Nat')]).replace('type Z',"# The print in a tick. a, b, c: smelters 0, 4, 3. out, side: belts 6 and 10. v6: belt 6\n# was visited or got an item, l6: the ticks it lay empty while silicon waited.\ntype Z",1)
out+=rec('Env','e_',[('t','M.Timing'),('l','B.Luck'),('k','B.Tick'),('m','Nat'),('owed','Nat'),('ac','Nat'),('hc','Nat'),('as_','Nat'),('hs','Nat'),('h0','Nat'),('pa','U32'),('pb','U32'),('pc','U32'),('o','U32'),('g','U32'),('v','Nat'),('u','Nat'),('lag','Nat')]).replace('type Env',"# What stays the same in a tick. m, owed: see Stock.bend. ac, hc, as_, hs: its a and h for\n# coal and sand. pa, pb, pc: the progress at the start. o, g: one belt, one gap.\ntype Env",1)
ST=[('z_coal',),('z_sand',)]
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

def board(+a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat) -> +List<B.Cell>:
  [smelt(a), flips(f1), flips(f2), smelt(c), smelt(b), B.Still{{}}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{{}}, B.Still{{}}]

def cells(+z: Z) -> +List<B.Cell>:
  board(z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z))

def work_at(+z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{{cells(z), z_done(z), todo, z_sold(z), False{{}}, False{{}}}}

def plan(+e: Env) -> +List<B.Part>:
  parts(e_t(e), e_l(e))

# ---- The facts ----

def three(+x: Nat, +y: Nat, +w: Nat) -> Nat:
  Nat.add(x, Nat.add(y, w))

def works(+z: Z) -> Nat:
  three(p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)))

def seens(+z: Z) -> Nat:
  three(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), M.ones(p_seen(z_c(z))))

def lefts(+z: Z) -> Nat:
  three(p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)))

def items(+x: Nat, +y: Nat, +w: Nat, +n: Nat) -> Nat:
  Nat.add(x, Nat.add(y, Nat.add(w, n)))

# The work the print holds as coal, and as sand.
def coal_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), lefts(z))

def sand_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))), lefts(z))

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
  St.OneOf(T.Le(seen, did), St.OneOf(T.Le(cx, 1037n), T.Le(sx, 597n)))

# A belt's own facts. v, c, j: Drift.bend's.
'''
out+=bundle('Lane','+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip','o, v, c, j, it, s',[('row','Dr.Row(o, v, c, it, s_due(s), s_load(s))'),('tall','T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c))'),('nap','St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat})')])
out+='''# An inlet's belt: seen by this tick, or still to be seen. a, h, y: Stock.bend's.
def Drawing(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Strip, +ahead: Nat) -> Data:
  St.OneOf(M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s))), {s_low(s) == Dr.lowest(s_load(s)) : U32}),
    M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 8n, Dr.rear(s_due(s))), T.Le(1n, ahead)))

def Phase(v: Bool, +l: Nat, +many: Nat, +ahead: Nat) -> Data:
  match v:
    case True{}:
      {l == 0n : Nat}
    case False{}:
      St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ahead)))

# An outlet's belt. held: what the silicon waiting for it weighs, spare: what the crafts leave.
'''
out+=bundle('Outlet','+e: Env, +k: Nat, +s: Strip, +v: Bool, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat','e, k, s, v, l, held, spare, ahead',[
 ('low','St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(s))), T.Le(1n, Dr.rear(s_due(s)))), M.Both({Dr.many(s_due(s)) == 0n : Nat}, {s_low(s) == M.one() : U32}))'),
 ('pot','T.Le(Nat.add(Nat.mul(k, Dr.rear(s_due(s))), Nat.add(held, Nat.mul(k, M.ones(v)))), Nat.add(spare, Nat.mul(k, l)))'),
 ('phase','Phase(v, l, Dr.many(s_due(s)), ahead)'),('lag','T.Le(l, e_lag(e))')])
out+='''# On a tick of the timer a smelter seen has no silicon left, or its belt has some.
def Timer(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +rear: Nat) -> Data:
  match fire seen:
    case True{} True{}:
      St.OneOf({made == 0n : Nat}, St.OneOf({v == True{} : Bool}, T.Le(1n, rear)))
    case _ _:
      Unit

def silicon(+z: Z) -> Nat:
  Nat.add(three(p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z))), three(Dr.many(s_due(z_out(z))), Dr.many(s_due(z_side(z))), z_sold(z)))

# Under Nominal: no work is lost.
def Kept(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 117n))

def known(k: Nat) -> Bool:
  match k:
'''
for i in range(15): out+=f"    case {i}n:\n      {'True' if i in (0,3,4,6,8,9,10,11,12,13,14) else 'False'}{{}}\n"
out+='''    case o:
      False{}

def nods(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

def dozing(+z: Z) -> Nat:
  Nat.add(nods(s_nap(z_coal(z))), Nat.add(nods(s_nap(z_sand(z))), Nat.add(nods(s_nap(z_out(z))), Nat.add(nods(s_nap(z_side(z))), Nat.add(nods(z_n11(z)), nods(z_n12(z)))))))

'''
f=[]
for q,i in (('a',0),('b',4),('c',3)):
    f+=[('d'+q,f'{{Or.tally(z_done(z), {i}n) == M.ones(p_seen(z_{q}(z))) : Nat}}'),('q'+q,f'{{Nat.add(Or.tally(todo, {i}n), M.ones(p_seen(z_{q}(z)))) == 1n : Nat}}')]
for q,i in (('coal',8),('sand',9),('out',6),('side',10)):
    f+=[('in_'+q,f'T.Le(1n, Nat.add(Or.tally(todo, {i}n), Nat.add(Or.tally(z_done(z), {i}n), nods(s_nap(z_{q}(z))))))')]
f+=[('todo','Or.All(~known, todo)'),('done','Or.All(~known, z_done(z))'),('len','T.Le(Nat.add(M.len(todo), Nat.add(M.len(z_done(z)), dozing(z))), 11n)'),('fuel','T.Le(Nat.add(dozing(z), Nat.mul(2n, M.len(todo))), n)')]
ORD=f
out+=bundle('Ord','+n: Nat, +z: Z, +todo: +List<Nat>','n, z, todo',f,"# The update list: every smelter once, every belt listed or asleep, n visits enough.\n")
g=[(q,f'PotOk(e_t(e), e_p{q}(e), z_{q}(z))') for q in 'abc']
g+=[('stall','Stall(seens(z), works(z), coal_x(z), sand_x(z))'),('warm','St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(z), 1037n))'),
 ('coal','Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z))'),('sand','Lane(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z))'),
 ('out','Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z))'),('side','Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z))'),
 ('ci','Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(todo, 8n))'),
 ('si','Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(todo, 9n))'),
 ('o6','Outlet(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(todo, 6n))'),
 ('o10','Outlet(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(todo, 10n))'),
 ('ta','Timer(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v6(z), Dr.rear(s_due(z_out(z))))'),
 ('tb','Timer(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v6(z), Dr.rear(s_due(z_out(z))))'),
 ('tc','Timer(B.fire_of(e_k(e)), p_seen(z_c(z)), p_made(z_c(z)), z_v10(z), Dr.rear(s_due(z_side(z))))'),
 ('kept','Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z))'),('ord','Ord(n, z, todo)')]
FACTS=g
out+=bundle('Facts','+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>','e, n, z, todo',g,"# All that holds before every visit of a tick, with n visits enough for the rest.\n")
out+='''# The two speeds of belt, and the timer's wait.
'''
out+=bundle('Gear','+e: Env','e',[('fast','Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n)'),('wide','Dr.Wide(e_o(e), e_v(e), 5n, 12n)'),('slow','Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n)'),('broad','Dr.Wide(e_o(e), e_u(e), 12n, 28n)'),('lag','T.Le(e_lag(e), 4n)'),('fits_c','St.Fits(e_m(e), e_owed(e), 40n, 1237n)'),('fits_s','St.Fits(e_m(e), e_owed(e), 20n, 697n)')])
out+='''def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  '''+sigma([('z','Z'),('todo','+List<Nat>')],'M.Both({w == work_at(z, todo) : B.Work}, M.Both(Gear(e), Facts(e, n, z, todo)))')+'''

'''
if __name__=='__main__': open('./c.bend','w').write(out)
