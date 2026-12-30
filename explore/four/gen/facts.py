import sys; sys.path.insert(0,'/root/w/gen')
import lia
from lia import *
def nest(xs): return xs[0] if len(xs)==1 else f'M.Both({xs[0]}, {nest(xs[1:])})'
def tup(xs): return xs[0] if len(xs)==1 else f'({xs[0]}, {tup(xs[1:])})'
def record(name,fields):
    s=f'type {name} is Data:\n  {name}{{{", ".join(f"{n}: {t}" for n,t in fields)}}}\n\n'
    p=', '.join(n for n,_ in fields)
    for n,t in fields: s+=f'def {name[0].lower()}_{n}(x: {name}) -> {t}:\n  match x:\n    case {name}{{{p}}}:\n      {n}\n\n'
    return s
def conj(name,sig,args,parts,pre,doc=''):
    """a conjunction with a getter for each part"""
    s=(f'# {doc}\n' if doc else '')+f'def {name}({sig}) -> Data:\n  {nest([p for _,p in parts])}\n\n'
    pat=f'x{len(parts)-1}'
    for q in range(len(parts)-2,-1,-1): pat=f'(x{q}, {pat})'
    for j,(n,p) in enumerate(parts): s+=f'def {pre}_{n}({sig}, x: {name}({args})) -> {p}:\n  {pat} = x\n  x{j}\n\n'
    return s
raw('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourCook.bend as Co
import ./FourMoves.bend as Fm
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# What the 24-tile print keeps during a tick.

# What stays the same in a tick. b: the beat of the outside conveyors, k: the
# machine's tick, fire: smelters offer, o, g, v: Drift.bend's end, gap and step,
# phi: ticks to the next offer, k0: the books at the start, b0: the steps an ore is
# good for after the feeds, rr <= rf: its waiting items lose no credit,
# from: the smelters' progress at the start.''')
ENV=[('t','M.Timing'),('l','B.Luck'),('b','F.Beat'),('k','B.Tick'),('fire','Bool'),('o','U32'),('g','U32'),('v','Nat'),('phi','Nat'),('k0','Nat'),('cb','Nat'),('cr','Nat'),('cf','Nat'),('sb','Nat'),('sr','Nat'),('sf','Nat'),('from','+List<U32>')]
raw(record('Env',ENV))
raw('''def plan(+e: Env) -> +List<B.Part>:
  F.parts(e_t(e), e_l(e))''')
raw(conj('Gear','+e: Env','e',[('fast','Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n)'),('wide','Dr.Wide(e_o(e), e_v(e), 5n, 12n)'),('fire','{B.fire_of(e_k(e)) == e_fire(e) : Bool}'),('warm','{B.warm_of(e_k(e)) == F.had_of(e_b(e)) : Bool}')],'gear'))
def four(f): return f'Nat.add({f("a")}, Nat.add({f("c")}, Nat.add({f("d")}, {f("e")})))'
for n,g in (('coals','F.p_coal(F.z_@(z))'),('sands','F.p_sand(F.z_@(z))'),('lefts','F.p_left(F.z_@(z))'),('dids','F.p_did(F.z_@(z))'),('seens','M.ones(F.p_seen(F.z_@(z)))')):
    raw(f'def {n}(+z: F.Z) -> Nat:\n  {four(lambda w:g.replace("@",w))}')
raw('''# prog follows from: it worked in this tick, or it is as it was.
def Track(+t: M.Timing, +p: F.Pot) -> Data:
  St.OneOf(M.Both({F.p_did(p) == 0n : Nat}, {F.p_prog(p) == F.p_from(p) : U32}), M.Both({F.p_did(p) == 1n : Nat}, M.Both({F.p_prog(p) == T.pace(t, F.p_from(p)) : U32}, {F.p_seen(p) == True{} : Bool})))''')
raw(conj('PotOk','+t: M.Timing, +p: F.Pot','t, p',[('coal','T.Le(F.p_coal(p), 10n)'),('sand','T.Le(F.p_sand(p), 10n)'),('craft','Cr.Craft(t, F.p_left(p), F.p_prog(p))'),('track','Track(t, p)')],'pot'))
hb={'A':8,'C':8,'D':9,'E':9}; hf={'A':'h1','C':'h1','D':'h2','E':'h2'}; idx={'A':0,'C':1,'D':2,'E':3}; low=lambda w:w.lower()
def halfp(p,q,h,i,todo): return f'Sigma<&2, &2, Nat, +u => Su.Half(e_fire(e), e_phi(e), u, F.p_made(F.z_{p}(z)), F.p_made(F.z_{q}(z)), F.p_left(F.z_{p}(z)), F.p_left(F.z_{q}(z)), M.ones(F.p_seen(F.z_{p}(z))), M.ones(F.p_seen(F.z_{q}(z))), Dr.rear(F.s_due(F.z_{h}(z))), L.count({todo}, {i}n))>'
raw(f'def West(+e: Env, +z: F.Z, +todo: +List<Nat>) -> Data:\n  {halfp("a","c","h1",8,"todo")}')
raw(f'def East(+e: Env, +z: F.Z, +todo: +List<Nat>) -> Data:\n  {halfp("d","e","h2",9,"todo")}')
ordargs=lambda z:', '.join([f'M.ones(F.p_seen(F.z_{w}({z})))' for w in 'acde']+[f'M.ones(F.k_seen(F.z_{w}({z})))' for w in 'pqxy']+[f'F.s_nap(F.z_h1({z}))',f'F.s_nap(F.z_h2({z}))',f'F.z_n3({z})',f'F.z_n4({z})'])
ore=lambda O,s,p,x,b:f'Su.{O}(e_b(e), {s}(z), F.k_n(F.z_{p}(z)), F.k_n(F.z_{x}(z)), lefts(z), dids(z), F.k_seen(F.z_{p}(z)), F.k_seen(F.z_{x}(z)), e_{b}b(e), e_{b}r(e), e_{b}f(e))'
call=lambda z:f'Su.coal_all(coals({z}), F.k_n(F.z_p({z})), F.k_n(F.z_x({z})), lefts({z}))'
sall=lambda z:f'Su.sand_all(sands({z}), F.k_n(F.z_q({z})), F.k_n(F.z_y({z})), lefts({z}))'
FACTS=[(f'p{w}',f'PotOk(e_t(e), F.z_{w}(z))') for w in 'acde']+[('coal',ore('Coal','coals','p','x','c')),('sand',ore('Sand','sands','q','y','s')),
 ('stall',f'Su.Stall(seens(z), dids(z), {call("z")}, {sall("z")})'),('early',f'Su.Early(e_b(e), {call("z")})'),('west','West(e, z, todo)'),('east','East(e, z, todo)'),
 ('lw','Fb.Lane(e_o(e), e_v(e), F.z_h1(z))'),('le','Fb.Lane(e_o(e), e_v(e), F.z_h2(z))'),
 ('books','Su.Books(e_t(e), e_k0(e), dids(z), lefts(z), F.z_sold(z), Nat.add(F.p_made(F.z_a(z)), F.p_made(F.z_c(z))), Nat.add(F.p_made(F.z_d(z)), F.p_made(F.z_e(z))), Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))))'),
 ('ord',f'Fo.Ord(todo, F.z_done(z), {ordargs("z")})'),
 ('from','{[F.p_from(F.z_a(z)), F.p_from(F.z_c(z)), F.p_from(F.z_d(z)), F.p_from(F.z_e(z))] == e_from(e) : +List<U32>}')]
raw(conj('Facts','+e: Env, +z: F.Z, +todo: +List<Nat>','e, z, todo',FACTS,'f'))
raw('''def napping(+z: F.Z) -> Nat:
  Nat.add(Fo.asleep(F.s_nap(F.z_h1(z))), Nat.add(Fo.asleep(F.s_nap(F.z_h2(z))), Nat.add(Fo.asleep(F.z_n3(z)), Fo.asleep(F.z_n4(z)))))

# n visits are enough.
def Fuel(+n: Nat, +z: F.Z, +todo: +List<Nat>) -> Data:
  T.Le(Nat.add(napping(z), Nat.mul(2n, M.len(todo))), n)

def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, F.Z, +z => Sigma<&2, &2, +List<Nat>, +todo => M.Both({w == F.work_at(e_b(e), z, todo) : B.Work}, M.Both(Gear(e), M.Both(Facts(e, z, todo), Fuel(n, z, todo))))>>''')
if __name__=='__main__':
    open('/home/user/mindustry-wiki/model/FourFacts.bend','w').write(''.join(OUT))
