"""Writes model/FiveNew.bend: the print with five smelters before its first tick, as a print Z, and that it is at dawn."""
W={'A':('1n','West'),'R':('3n','East'),'H':('5n','North'),'r':('3n','South'),'h':('5n','West'),'e':('9n','East'),'p':('12n','North')}
way=lambda x:'B.Way{%s, Game.%s{}}'%W[x]
lst=lambda xs:'['+', '.join(map(way,xs))+']'
out=[]
def node(pre,rem,goal,name,done):
    """proof for goal(pre ++ permute(cs, rem))"""
    con=lambda t:' <> '.join([way(x) for x in pre]+[t])
    g=lambda t:goal(con(t))
    nm=f"{name}_{''.join(pre)}" if pre else name
    if len(rem)==1:
        out.append(f"def {nm}(cs: +List<Nat>, +us: +List<Nat>) -> {g('B.permute(cs, '+lst(rem)+')')}:\n  match cs:\n    case Nil{{}}:\n      {done(pre+rem)}\n    case Con{{c, r}}:\n      %Equal.sym(+List<B.Way>, B.permute(r, Nil{{}}), Nil{{}}, none(r)) : {g(way(rem[0])+' <> _')}\n      {done(pre+rem)}\n")
        return nm
    kids=[node(pre+[x],[y for y in rem if y!=x],goal,name,done) for x in rem]
    s=f"def {nm}(cs: +List<Nat>, +us: +List<Nat>) -> {g('B.permute(cs, '+lst(rem)+')')}:\n  match cs:\n    case Nil{{}}:\n      {done(pre+rem)}\n    case Con{{c, r}}:\n      match c:\n"
    for i,k in enumerate(kids):
        s+=f"        case {i}n{'+c' if i==len(kids)-1 else ''}:\n          {k}(r, us)\n"
    out.append(s); return nm
sixg=lambda t:f"Six(B.ranks(B.partners({t}, us)))"
eightg=lambda t:f"E8.Ok(B.ranks(B.partners({t}, us)))"
def sixd(o):
    return f"six_at(us, S.{''.join(o)}{{}})"
node([],list('ARH'),sixg,'six_new',sixd)
node([],list('rhep'),eightg,'eight_new',lambda o:'({==}, ({==}, ({==}, {==})))')
sixes=''
import itertools
for o in itertools.permutations('ARH'):
    n=''.join(o)
    u={x:f"B.below(B.partners({lst(o)}, us), {['P.head0(us)','P.head0(P.tail0(us))','P.head0(P.tail0(P.tail0(us)))'][i]})" for i,x in enumerate(o)}
    sixes+=f"def six_{n}(+us: +List<Nat>) -> Six(B.ranks(B.partners({lst(o)}, us))):\n  (S.{n}{{}}, ({u['A']}, ({u['R']}, ({u['H']}, {{==}}))))\n\n"
body='\n'.join(out)
import re
body=re.sub(r"six_at\(us, S\.(\w+)\{\}\)",r"six_\1(us)",body)
s='''import Base
import ./AnySupply.bend as Sup
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBoard.bend as F5
import ./FiveDusk.bend as Du
import ./FiveEight.bend as E8
import ./FiveFacts.bend as Ff
import ./FiveSix.bend as S
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Stock.bend as St
import ./Timing.bend as T

# The print with five smelters before its first tick, for every luck: it is at
# dawn. Written by explore/three/gen/new5.py.

def Six(+ps: +List<B.Partner>) -> Data:
  Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {ps == S.trio(g, ua, ur, uh) : +List<B.Partner>}>>>>

def none(cs: +List<Nat>) -> {B.permute(cs, Nil{}) == Nil{} : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, r}:
      none(r)

# Luck orders the neighbours of 6 and 8 in some way; they are always the same ones.
'''+sixes+body+'''
# ---- The print ----

def pot0() -> F.Pot:
  F.Pot{0n, 0n, 0n, 0, 0n, 39n, False{}, 0n, 0}

def tank0() -> F.Tank:
  F.Tank{0n, M.Sand{}, 0n, False{}}

def belt0() -> F.Strip:
  F.Strip{M.Empty{}, M.one(), 0n, Dr.D0{}}

def arm0(+l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> F.Arm:
  F.Arm{0, M.Silicon{}, B.ranks(B.partners(F5.near(l, k, ws), B.row_at(F5.used_of(l), k)))}

def new_z(+l: B.Luck) -> F.Z:
  F.Z{pot0(), pot0(), pot0(), pot0(), pot0(), tank0(), tank0(), belt0(), belt0(), belt0(), belt0(), arm0(l, 2n, F5.base_six()), arm0(l, 8n, F5.base_eight()), SIDES, SIDES, SIDES, 0n, 0n, Nil{}, 0n}

def all_todo() -> +List<Nat>:
  [0n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n, 20n, 21n]

def state_is(+l: B.Luck) -> {Tk.state(F.Cold{}, 0n, new_z(l), all_todo(), 0n, 0n) == F5.new_state(l) : B.State}:
  {==}

def arms_new(+l: B.Luck) -> Ff.Arms(arm0(l, 2n, F5.base_six()), arm0(l, 8n, F5.base_eight())):
  (six_new(B.row_at(F5.orders_of(l), 2n), B.row_at(F5.used_of(l), 2n)), eight_new(B.row_at(F5.orders_of(l), 8n), B.row_at(F5.used_of(l), 8n)))

def craft0(+t: M.Timing) -> Cr.Craft(t, 39n, 0):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

law dawn_new:
  for +f: Du.Fix
  Du.Dawn(f, F.Cold{}, 0n, new_z(Du.f_l(f)), all_todo())

def dawn_new(f):
  +k = {craft0(Du.f_t(f)) : Cr.Craft(Du.f_t(f), 39n, 0)}
  ({==}, ((ORD, (ONLY, ((k, (k, (k, (k, (k, ({==}, ((0n, ({==}, Inl{{==}})), ((0n, ({==}, Inl{{==}})), ((0n, (({==}, Inl{{==}}), (Unit{}, (Inr{Inl{{==}}}, Inl{{==}})))), (LANE, (LANE, LANE))))))))))), (((Unit{}, {==}), Inl{{==}}), (arms_new(Du.f_l(f)), ({==}, (Inl{{==}}, Unit{}))))))), {==}))
'''
def tup(xs):
    return xs[0] if len(xs)==1 else '('+xs[0]+', '+tup(xs[1:])+')'
s=s.replace('ORD',tup(['{==}']*18+['Unit{}'])).replace('ONLY',tup(['{==}']*18+['Unit{}'])).replace('LANE','(Unit{}, ({==}, (Inl{{==}}, Inl{{==}})))')
s=s.replace('import ./Drift','import ./Craft.bend as Cr\nimport ./Drift').replace('import ./AnySupply.bend as Sup\n','').replace('import ./Arith.bend as A\n','').replace('import ./Stock.bend as St\n','')
s=s.replace('F5.orders_of','B.orders_of').replace('SIDES','B.Sides{False{}, False{}, False{}, False{}}')
open('model/FiveNew.bend','w').write(s)
