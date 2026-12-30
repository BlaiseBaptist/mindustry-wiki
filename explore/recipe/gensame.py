cons='Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
out=[]
def w(s): out.append(s.strip('\n')+'\n')
def blocks(f,default='{==}',ind='    '):
    return ''.join(f'{ind}case B.{c}{{}}:\n{ind}  {f(c) if callable(f) else f}\n' for c in cons)
def tiles(sig,nil,step):   # a law on a list of tiles, by the first block
    s=sig+'\n  match ts:\n    case Nil{}:\n      '+nil+'\n    case Con{B.Tile{b, x, y, rot, item, to, links}, rest}:\n      match b:\n'
    s+=''.join(f'        case B.{c}{{}}:\n          {step(c)}\n' for c in cons)
    w(s)
def rew(T,new,old,law,P): return f'%Equal.sym({T}, {new}, {old}, {law}) : {P}'
w('''
import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenSameBlocks.bend as E
import ./Law.bend as Old
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./Timing.bend as T

# The general law with the recipe of silicon is the official silicon law: a
# silicon print meets GenLaw.works if it meets Rule.works (to_general), and only
# then (from_general). So nothing proved about Rule.works is lost.
#
# This is about the designs that Blocks can say. GenBlocks has one block more,
# the large power node; a print with one has no counterpart in Rule.works.

def request(q: Rate.Request) -> L.Request:
  match q:
    case Rate.Request{wanted, coal, sand}:
      L.Request{Rs.silicon(), wanted, [sand, coal]}

def same_split(q: Rate.Request, +k: Nat) -> {L.split(request(q), k) == request(M.split(q, k)) : L.Request}:
  match q:
    case Rate.Request{w, c, s}:
      {==}

# ---- What the smelters use ----

def add_none(n: Nat) -> {Nat.add(n, 0n) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(m, 0n), m, add_none(m))

def use_sand(w: Rate.Rate, +c: Rate.Rate, +s: Rate.Rate) -> {L.use(request(Rate.Request{w, c, s}), 0n) == Old.use(Rate.Request{w, c, s}, M.Sand{}) : Rate.Rate}:
  match w:
    case Rate.Rate{+n, +p}:
      {==}

def use_coal(w: Rate.Rate, +c: Rate.Rate, +s: Rate.Rate) -> {L.use(request(Rate.Request{w, c, s}), 1n) == Old.use(Rate.Request{w, c, s}, M.Coal{}) : Rate.Rate}:
  match w:
    case Rate.Rate{+n, +p}:
      Equal.cong(Nat, Rate.Rate, x => Rate.Rate{x, p}, Nat.add(n, 0n), n, add_none(n))

def use_le(+w: Rate.Rate, +c: Rate.Rate, +s: Rate.Rate, item: M.Item, +t: Rate.Rate) ->
    {Rate.is_le(L.use(request(Rate.Request{w, c, s}), E.e_Item(item)), t) == Rate.is_le(Old.use(Rate.Request{w, c, s}, item), t) : Bool}:
  match w item:
    case Rate.Rate{+n, +p} M.Sand{}:
      {==}
    case Rate.Rate{+n, +p} M.Coal{}:
      Equal.cong(Nat, Bool, x => Rate.is_le(Rate.Rate{x, p}, t), Nat.add(n, 0n), n, add_none(n))
    case Rate.Rate{+n, +p} M.Silicon{}:
      %E.le_any(Nat.mul(Rate.num(t), 1n+p)) : {_ == Nat.is_le(0n, Nat.mul(Rate.num(t), 1n)) : Bool}
      %E.le_any(Nat.mul(Rate.num(t), 1n)) : {True{} == _ : Bool}
      {==}

def same_labour(w: Rate.Rate) -> {Rate.per_tick(L.times(Rate.Rate{40n, 0n}, w)) == Rate.per_tick(T.labour(w)) : Rate.Rate}:
  match w:
    case Rate.Rate{+n, +p}:
      {==}

# ---- Tiles ----
''')
w('def same_port(b: B.Block) -> {L.is_port(E.e_Block(b)) == B.is_port(b) : Bool}:\n  match b:\n'+blocks('{==}'))
w('def same_carries(b: B.Block) -> {L.carries(E.e_Block(b)) == B.carries(b) : Rate.Rate}:\n  match b:\n'+blocks('{==}'))
w('def block_known(b: B.Block) -> {L.known(E.e_Block(b), Rs.silicon()) == True{} : Bool}:\n  match b:\n'+blocks('{==}'))
w('''
def set_known(set: Maybe<&2, M.Item>) -> {L.set_ok(E.eM_Item(set), Rs.silicon()) == True{} : Bool}:
  match set:
    case None{}:
      {==}
    case Some{M.Sand{}}:
      {==}
    case Some{M.Coal{}}:
      {==}
    case Some{M.Silicon{}}:
      {==}

def all_known(ts: +List<B.Tile>) -> {L.all_known(E.eL_Tile(ts), Rs.silicon()) == True{} : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, +set, to, links}, +rest}:
      %Equal.sym(Bool, L.known(E.e_Block(b), Rs.silicon()), True{}, block_known(b)) :
        {(_ && L.set_ok(E.eM_Item(set), Rs.silicon())) && L.all_known(E.eL_Tile(rest), Rs.silicon()) == True{} : Bool}
      %Equal.sym(Bool, L.set_ok(E.eM_Item(set), Rs.silicon()), True{}, set_known(set)) :
        {_ && L.all_known(E.eL_Tile(rest), Rs.silicon()) == True{} : Bool}
      all_known(rest)
''')
tiles('def same_makers(ts: +List<B.Tile>) -> {L.makers(E.eL_Tile(ts)) == B.smelters(ts) : Nat}:','{==}',
  lambda c:'Equal.cong(Nat, Nat, x => 1n+x, L.makers(E.eL_Tile(rest)), B.smelters(rest), same_makers(rest))' if c=='Smelter' else 'same_makers(rest)')
w('# A print with a smelter needs power.')
tiles('def powered(ts: +List<B.Tile>, +h: M.Yes(Nat.is_lt(0n, B.smelters(ts)))) -> M.Yes(L.needs_power(E.eL_Tile(ts))):','h',
  lambda c:'{==}' if c in('Smelter','Phase','Driver') else 'powered(rest, h)')
bd='B.Bounds'
w('''
def same_bounds(ts: +List<B.Tile>) -> {L.bounds(E.eL_Tile(ts)) == B.bounds(ts) : B.Bounds}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, rot, item, to, links}, Nil{}}:
      Equal.cong(Nat, B.Bounds, s => B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}, G.size(E.e_Block(b)), B.size(b), E.same_size(b))
    case Con{B.Tile{+b, +x, +y, rot, item, to, links}, Con{+t, +r}}:
      %Equal.sym(Nat, G.size(E.e_Block(b)), B.size(b), E.same_size(b)) :
        {B.widen(L.bounds(E.eL_Tile(t <> r)), x, y, _) == B.widen(B.bounds(t <> r), x, y, B.size(b)) : B.Bounds}
      Equal.cong(B.Bounds, B.Bounds, a => B.widen(a, x, y, B.size(b)), L.bounds(E.eL_Tile(t <> r)), B.bounds(t <> r), same_bounds(t <> r))

# ---- Ports ----

def same_input(item: M.Item) -> {L.is_input(Rs.silicon(), E.e_Item(item)) == B.is_input(item) : Bool}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def same_inlet_at(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate) ->
    {L.inlet_at(E.eM_Spot(s), Rs.silicon(), b, x, y, from, E.e_Item(item), rate) == B.inlet_at(s, b, x, y, from, item, rate) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      %Equal.sym(Bool, L.is_port(E.e_Block(blk)), B.is_port(blk), same_port(blk)) :
        {_ && (B.looks_out(b, x, y, from) && (L.is_input(Rs.silicon(), E.e_Item(item)) && Rate.is_le(rate, L.carries(E.e_Block(blk))))) ==
          B.is_port(blk) && (B.looks_out(b, x, y, from) && (B.is_input(item) && Rate.is_le(rate, B.carries(blk)))) : Bool}
      %Equal.sym(Bool, L.is_input(Rs.silicon(), E.e_Item(item)), B.is_input(item), same_input(item)) :
        {B.is_port(blk) && (B.looks_out(b, x, y, from) && (_ && Rate.is_le(rate, L.carries(E.e_Block(blk))))) ==
          B.is_port(blk) && (B.looks_out(b, x, y, from) && (B.is_input(item) && Rate.is_le(rate, B.carries(blk)))) : Bool}
      %Equal.sym(Rate.Rate, L.carries(E.e_Block(blk)), B.carries(blk), same_carries(blk)) :
        {B.is_port(blk) && (B.looks_out(b, x, y, from) && (B.is_input(item) && Rate.is_le(rate, _))) ==
          B.is_port(blk) && (B.looks_out(b, x, y, from) && (B.is_input(item) && Rate.is_le(rate, B.carries(blk)))) : Bool}
      {==}

def same_inlets_ok(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds) ->
    {L.inlets_ok(E.eL_Inlet(ins), Rs.silicon(), E.eL_Tile(ts), b) == B.inlets_ok(ins, ts, b) : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      %Equal.sym(Maybe<&2, G.Spot>, G.find(E.eL_Tile(ts), 0n, x, y), E.eM_Spot(B.find(ts, 0n, x, y)), E.same_find(ts, 0n, x, y)) :
        {L.inlet_at(_, Rs.silicon(), b, x, y, from, E.e_Item(item), rate) && L.inlets_ok(E.eL_Inlet(rest), Rs.silicon(), E.eL_Tile(ts), b) ==
          B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate) && B.inlets_ok(rest, ts, b) : Bool}
      %Equal.sym(Bool, L.inlet_at(E.eM_Spot(B.find(ts, 0n, x, y)), Rs.silicon(), b, x, y, from, E.e_Item(item), rate), B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate), same_inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate)) :
        {_ && L.inlets_ok(E.eL_Inlet(rest), Rs.silicon(), E.eL_Tile(ts), b) ==
          B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate) && B.inlets_ok(rest, ts, b) : Bool}
      Equal.cong(Bool, Bool, a => B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate) && a,
        L.inlets_ok(E.eL_Inlet(rest), Rs.silicon(), E.eL_Tile(ts), b), B.inlets_ok(rest, ts, b), same_inlets_ok(rest, ts, b))

def same_outlet_at(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot) ->
    {L.outlet_at(E.eM_Spot(s), b, x, y, dir) == B.outlet_at(s, b, x, y, dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, +rot, set, to, links}}}:
      %Equal.sym(Bool, L.is_port(E.e_Block(blk)), B.is_port(blk), same_port(blk)) :
        {_ && (B.looks_out(b, x, y, dir) && (Bool.not(G.is_belt(E.e_Block(blk))) || P.same_rot(rot, dir))) ==
          B.is_port(blk) && (B.looks_out(b, x, y, dir) && (Bool.not(B.is_belt(blk)) || P.same_rot(rot, dir))) : Bool}
      Equal.cong(Bool, Bool, a => B.is_port(blk) && (B.looks_out(b, x, y, dir) && (Bool.not(a) || P.same_rot(rot, dir))),
        G.is_belt(E.e_Block(blk)), B.is_belt(blk), E.same_is_belt(blk))

def same_outlets_ok(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +b: B.Bounds) ->
    {L.outlets_ok(outs, E.eL_Tile(ts), b) == B.outlets_ok(outs, ts, b) : Bool}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      %Equal.sym(Maybe<&2, G.Spot>, G.find(E.eL_Tile(ts), 0n, x, y), E.eM_Spot(B.find(ts, 0n, x, y)), E.same_find(ts, 0n, x, y)) :
        {L.outlet_at(_, b, x, y, dir) && L.outlets_ok(rest, E.eL_Tile(ts), b) ==
          B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir) && B.outlets_ok(rest, ts, b) : Bool}
      %Equal.sym(Bool, L.outlet_at(E.eM_Spot(B.find(ts, 0n, x, y)), b, x, y, dir), B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir), same_outlet_at(B.find(ts, 0n, x, y), b, x, y, dir)) :
        {_ && L.outlets_ok(rest, E.eL_Tile(ts), b) == B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir) && B.outlets_ok(rest, ts, b) : Bool}
      Equal.cong(Bool, Bool, a => B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir) && a,
        L.outlets_ok(rest, E.eL_Tile(ts), b), B.outlets_ok(rest, ts, b), same_outlets_ok(rest, ts, b))

def same_all_nodes(gs: +List<Game.Link>, +ts: +List<B.Tile>) -> {L.all_nodes(gs, E.eL_Tile(ts)) == B.all_nodes(gs, ts) : Bool}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +rest}:
      %Equal.sym(Maybe<&2, G.Spot>, G.find(E.eL_Tile(ts), 0n, x, y), E.eM_Spot(B.find(ts, 0n, x, y)), E.same_find(ts, 0n, x, y)) :
        {B.is_some(G.is_node_spot(_)) && L.all_nodes(rest, E.eL_Tile(ts)) == B.is_some(B.is_node_spot(B.find(ts, 0n, x, y))) && B.all_nodes(rest, ts) : Bool}
      %Equal.sym(Maybe<&2, Nat>, G.is_node_spot(E.eM_Spot(B.find(ts, 0n, x, y))), B.is_node_spot(B.find(ts, 0n, x, y)), E.same_is_node_spot(B.find(ts, 0n, x, y))) :
        {B.is_some(_) && L.all_nodes(rest, E.eL_Tile(ts)) == B.is_some(B.is_node_spot(B.find(ts, 0n, x, y))) && B.all_nodes(rest, ts) : Bool}
      Equal.cong(Bool, Bool, a => B.is_some(B.is_node_spot(B.find(ts, 0n, x, y))) && a, L.all_nodes(rest, E.eL_Tile(ts)), B.all_nodes(rest, ts), same_all_nodes(rest, ts))

# ---- Inlets ----

def same_total(ins: +List<P.Inlet>, +item: M.Item) -> {L.total(E.eL_Inlet(ins), E.e_Item(item)) == P.total(ins, item) : Rate.Rate}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +i, +rate}, +rest}:
      %Equal.sym(Bool, Nat.is_eq(E.e_Item(i), E.e_Item(item)), M.same_item(i, item), E.same_same_item(i, item)) :
        {P.counted(_, rate, L.total(E.eL_Inlet(rest), E.e_Item(item))) == P.counted(M.same_item(i, item), rate, P.total(rest, item)) : Rate.Rate}
      Equal.cong(Rate.Rate, Rate.Rate, a => P.counted(M.same_item(i, item), rate, a), L.total(E.eL_Inlet(rest), E.e_Item(item)), P.total(rest, item), same_total(rest, item))

def same_inlets_of(ins: +List<P.Inlet>, +item: M.Item) -> {L.inlets_of(E.eL_Inlet(ins), E.e_Item(item)) == B.inlets_of(ins, item) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +i, rate}, +rest}:
      %Equal.sym(Bool, Nat.is_eq(E.e_Item(i), E.e_Item(item)), M.same_item(i, item), E.same_same_item(i, item)) :
        {Nat.add(M.ones(_), L.inlets_of(E.eL_Inlet(rest), E.e_Item(item))) == Nat.add(M.ones(M.same_item(i, item)), B.inlets_of(rest, item)) : Nat}
      Equal.cong(Nat, Nat, a => Nat.add(M.ones(M.same_item(i, item)), a), L.inlets_of(E.eL_Inlet(rest), E.e_Item(item)), B.inlets_of(rest, item), same_inlets_of(rest, item))

def same_slack(ins: +List<P.Inlet>, +item: M.Item) -> {L.slack(E.eL_Inlet(ins), E.e_Item(item)) == Old.slack(ins, item) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +i, +rate}, +rest}:
      %Equal.sym(Bool, Nat.is_eq(E.e_Item(i), E.e_Item(item)), M.same_item(i, item), E.same_same_item(i, item)) :
        {Nat.add(M.ones(_ && Bool.not(Old.full(rate))), L.slack(E.eL_Inlet(rest), E.e_Item(item))) == Nat.add(M.ones(M.same_item(i, item) && Bool.not(Old.full(rate))), Old.slack(rest, item)) : Nat}
      Equal.cong(Nat, Nat, a => Nat.add(M.ones(M.same_item(i, item) && Bool.not(Old.full(rate))), a), L.slack(E.eL_Inlet(rest), E.e_Item(item)), Old.slack(rest, item), same_slack(rest, item))

def same_enough(+ins: +List<P.Inlet>, +item: M.Item, +u: Rate.Rate) -> {L.enough(E.eL_Inlet(ins), E.e_Item(item), u) == Old.enough(ins, item, u) : Bool}:
  %Equal.sym(Rate.Rate, L.total(E.eL_Inlet(ins), E.e_Item(item)), P.total(ins, item), same_total(ins, item)) :
    {Rate.is_le(u, _) && (B.minimal(L.inlets_of(E.eL_Inlet(ins), E.e_Item(item)), u) && Nat.is_le(L.slack(E.eL_Inlet(ins), E.e_Item(item)), 1n)) == Old.enough(ins, item, u) : Bool}
  %Equal.sym(Nat, L.inlets_of(E.eL_Inlet(ins), E.e_Item(item)), B.inlets_of(ins, item), same_inlets_of(ins, item)) :
    {Rate.is_le(u, P.total(ins, item)) && (B.minimal(_, u) && Nat.is_le(L.slack(E.eL_Inlet(ins), E.e_Item(item)), 1n)) == Old.enough(ins, item, u) : Bool}
  %Equal.sym(Nat, L.slack(E.eL_Inlet(ins), E.e_Item(item)), Old.slack(ins, item), same_slack(ins, item)) :
    {Rate.is_le(u, P.total(ins, item)) && (B.minimal(B.inlets_of(ins, item), u) && Nat.is_le(_, 1n)) == Old.enough(ins, item, u) : Bool}
  {==}

# ---- Legality ----
# The two laws ask for the same things in another order. k: what the general law
# asks besides, that every maker and item is one of the recipe's. n: whether the
# print needs power; the general law asks for a link (l) only then.
''')
V='p b m o i u tc ts nc ns l d a ec es'.split()
sig=', '.join(f'+{v}: Bool' for v in V)
oldf='(p && (b && (m && (o && (i && (u && (tc && (ts && (nc && (ns && (l && (d && a)))))))))))) && (ec && es)'
newf='(k && p) && ((b && (m && (o && (i && (u && ((l || Bool.not(n)) && (d && a))))))) && (((ts && ns) && es) && (((tc && nc) && ec) && True{})))'
def fun(name,f,extra=''):
    w(f'def {name}({extra}{sig}) -> Bool:\n  {f}')
fun('asked_old',oldf); fun('asked_new',newf,'+k: Bool, +n: Bool, ')
import re
def inst(name,vals,pre=()): return f'{name}({", ".join(list(pre)+[vals[v] for v in V])})'
def ladder(order,goalname,goalpre,hyp,extra_done,special):
    vals={v:v for v in V}; s=''; ind='  '
    for v in order:
        if v=='n?': 
            s+=special(ind); 
            continue
        s+=f'{ind}match {v}:\n{ind}  case False{{}}:\n'
        g=dict(vals); g[v]='False{}'
        s+=f'{ind}    Empty.absurd(M.Yes({inst(goalname,g,goalpre)}), M.clash(e))\n{ind}  case True{{}}:\n'
        vals[v]='True{}'; ind+='    '
    return s+ind+'{==}'
w(f'def order_to({sig.replace("+","")}, n: Bool, e: M.Yes({inst("asked_old",{v:v for v in V})})) -> M.Yes({inst("asked_new",{v:v for v in V},["True{}","n"])}):\n'
  +ladder('p b m o i u tc ts nc ns l d a ec es'.split(),'asked_new',['True{}','n'],None,None,None))
# back
vals={v:v for v in V}; s=''; ind='  '
for v in 'p b m o i u'.split():
    g=dict(vals); g[v]='False{}'
    s+=f'{ind}match {v}:\n{ind}  case False{{}}:\n{ind}    Empty.absurd(M.Yes({inst("asked_old",g)}), M.clash(e))\n{ind}  case True{{}}:\n'
    vals[v]='True{}'; ind+='    '
g=dict(vals); g['l']='False{}'
s+=f'{ind}match n:\n{ind}  case False{{}}:\n{ind}    Empty.absurd(M.Yes({inst("asked_old",vals)}), M.clash(h({{==}})))\n{ind}  case True{{}}:\n'; ind+='    '
for v in 'l d a ts ns es tc nc ec'.split():
    g=dict(vals); g[v]='False{}'
    s+=f'{ind}match {v}:\n{ind}  case False{{}}:\n{ind}    Empty.absurd(M.Yes({inst("asked_old",g)}), M.clash(e))\n{ind}  case True{{}}:\n'
    vals[v]='True{}'; ind+='    '
BK='p b m o i u n l d a ts ns es tc nc ec'.split()
w(f'def order_back({", ".join(v+": Bool" for v in BK)}, h: M.Yes(m) -> M.Yes(n), e: M.Yes({inst("asked_new",{v:v for v in V},["True{}","n"])})) -> M.Yes({inst("asked_old",{v:v for v in V})}):\n'+s+ind+'{==}')
# atoms
D='B.Design{B.Layout{w, h, ts}, ins, outs, grid}'; Q='Rate.Request{want, coal, sand}'
ed=f'E.e_Design({D})'; eq=f'request({Q})'; et='E.eL_Tile(ts)'; ei='E.eL_Inlet(ins)'
new=dict(k=f'L.all_known({et}, Rs.silicon())',n=f'L.needs_power({et})',p=f'G.placed({ed})',b=f'B.box_ok(L.bounds({et}))',m=f'Nat.is_lt(0n, L.makers({et}))',o='B.some_outlet(outs)',
 i=f'L.inlets_ok({ei}, Rs.silicon(), {et}, L.bounds({et}))',u=f'L.outlets_ok(outs, {et}, L.bounds({et}))',
 tc=f'Rate.is_le(L.total({ei}, 1n), coal)',ts=f'Rate.is_le(L.total({ei}, 0n), sand)',nc=f'B.minimal(L.inlets_of({ei}, 1n), coal)',ns=f'B.minimal(L.inlets_of({ei}, 0n), sand)',
 l='B.some_link(grid)',d='P.distinct(grid)',a=f'L.all_nodes(grid, {et})',ec=f'L.enough({ei}, 1n, L.use({eq}, 1n))',es=f'L.enough({ei}, 0n, L.use({eq}, 0n))')
old=dict(k='True{}',p=f'B.placed({D})',b='B.box_ok(B.bounds(ts))',m='Nat.is_lt(0n, B.smelters(ts))',
 i='B.inlets_ok(ins, ts, B.bounds(ts))',u='B.outlets_ok(outs, ts, B.bounds(ts))',tc='Rate.is_le(P.total(ins, M.Coal{}), coal)',ts='Rate.is_le(P.total(ins, M.Sand{}), sand)',
 nc='B.minimal(B.inlets_of(ins, M.Coal{}), coal)',ns='B.minimal(B.inlets_of(ins, M.Sand{}), sand)',a='B.all_nodes(grid, ts)',
 ec=f'Old.enough(ins, M.Coal{{}}, Old.use({Q}, M.Coal{{}}))',es=f'Old.enough(ins, M.Sand{{}}, Old.use({Q}, M.Sand{{}}))')
for v in 'nold': old.setdefault(v,new[v])
def cong(T,ctx,a,b,law): return f'Equal.cong({T}, Bool, x => {ctx}, {a}, {b}, {law})'
B_=('L.bounds(E.eL_Tile(ts))','B.bounds(ts)','same_bounds(ts)')
w('''
def sides_in(+ins: +List<P.Inlet>, +ts: +List<B.Tile>) -> {'''+new['i']+' == '+old['i']+''' : Bool}:
  %Equal.sym(B.Bounds, L.bounds(E.eL_Tile(ts)), B.bounds(ts), same_bounds(ts)) : {L.inlets_ok(E.eL_Inlet(ins), Rs.silicon(), E.eL_Tile(ts), _) == '''+old['i']+''' : Bool}
  same_inlets_ok(ins, ts, B.bounds(ts))

def sides_out(+outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> {'''+new['u']+' == '+old['u']+''' : Bool}:
  %Equal.sym(B.Bounds, L.bounds(E.eL_Tile(ts)), B.bounds(ts), same_bounds(ts)) : {L.outlets_ok(outs, E.eL_Tile(ts), _) == '''+old['u']+''' : Bool}
  same_outlets_ok(outs, ts, B.bounds(ts))
''')
R='+want: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate'
for v,n,it,us in (('es','sand','0n','Sand'),('ec','coal','1n','Coal')):
    w(f'def enough_{n}(+ins: +List<P.Inlet>, {R}) -> {{{new[v]} == {old[v]} : Bool}}:\n  %Equal.sym(Rate.Rate, L.use({eq}, {it}), Old.use({Q}, M.{us}{{}}), use_{n}(want, coal, sand)) : {{L.enough({ei}, {it}, _) == {old[v]} : Bool}}\n  same_enough(ins, M.{us}{{}}, Old.use({Q}, M.{us}{{}}))')
laws=dict(k='all_known(ts)',p=f'E.same_placed({D})',
 b=cong('B.Bounds','B.box_ok(x)',*B_),m=cong('Nat','Nat.is_lt(0n, x)',f'L.makers({et})','B.smelters(ts)','same_makers(ts)'),
 i='sides_in(ins, ts)',u='sides_out(outs, ts)',a='same_all_nodes(grid, ts)',ec='enough_coal(ins, want, coal, sand)',es='enough_sand(ins, want, coal, sand)')
for v,n,it,us in (('s','sand','0n','Sand'),('c','coal','1n','Coal')):
    laws['t'+v]=cong('Rate.Rate',f'Rate.is_le(x, {n})',f'L.total({ei}, {it})',f'P.total(ins, M.{us}{{}})',f'same_total(ins, M.{us}{{}})')
    laws['n'+v]=cong('Nat',f'B.minimal(x, {n})',f'L.inlets_of({ei}, {it})',f'B.inlets_of(ins, M.{us}{{}})',f'same_inlets_of(ins, M.{us}{{}})')
cur=dict(new); allv=['k','n']+V
def full(c): return f'asked_new({", ".join(c[v] for v in allv)})'
params='+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, '+R
s=f'def legal_parts({params}) ->\n    {{L.legal({ed}, {eq}) == {full(old)} : Bool}}:\n'
for v in allv:
    if v in laws:
        c=dict(cur); c[v]='_'
        s+=f'  %Equal.sym(Bool, {new[v]}, {old[v]}, {laws[v]}) :\n    {{{full(c)} == {full(old)} : Bool}}\n'
        cur[v]=old[v]
w(s+'  {==}')
args=', '.join(old[v] for v in V); bargs=', '.join(old[v] for v in BK)
w(f'''
def legal_to(d: B.Design, q: Rate.Request, +e: M.Yes(Old.legal(d, q))) -> M.Yes(L.legal(E.e_Design(d), request(q))):
  match d:
    case B.Design{{B.Layout{{+w, +h, +ts}}, +ins, +outs, +grid}}:
      match q:
        case Rate.Request{{+want, +coal, +sand}}:
          %Equal.sym(Bool, L.legal({ed}, {eq}), {full(old)}, legal_parts(w, h, ts, ins, outs, grid, want, coal, sand)) : M.Yes(_)
          order_to({args}, {new["n"]}, e)

def legal_back(d: B.Design, q: Rate.Request, +e: M.Yes(L.legal(E.e_Design(d), request(q)))) -> M.Yes(Old.legal(d, q)):
  match d:
    case B.Design{{B.Layout{{+w, +h, +ts}}, +ins, +outs, +grid}}:
      match q:
        case Rate.Request{{+want, +coal, +sand}}:
          order_back({bargs}, x => powered(ts, x),
            Equal.trans(Bool, {full(old)}, L.legal({ed}, {eq}), True{{}},
              Equal.sym(Bool, L.legal({ed}, {eq}), {full(old)}, legal_parts(w, h, ts, ins, outs, grid, want, coal, sand)), e))
''')
w('''
# ---- What the outside may offer ----

def same_takes(s: Maybe<&2, B.Spot>, +r: Rate.Rate) -> {L.takes(E.eM_Spot(s), r) == Old.takes(s, r) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+b, x, y, rot, item, to, links}}}:
      Equal.cong(Rate.Rate, Bool, c => Rate.is_le(r, c), L.carries(E.e_Block(b)), B.carries(b), same_carries(b))

def app_Inlet(xs: +List<P.Inlet>, +ys: +List<P.Inlet>) ->
    {List.append(&2, G.Inlet, E.eL_Inlet(xs), E.eL_Inlet(ys)) == E.eL_Inlet(List.append(&2, P.Inlet, xs, ys)) : +List<G.Inlet>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(+List<G.Inlet>, +List<G.Inlet>, a => E.e_Inlet(x) <> a, List.append(&2, G.Inlet, E.eL_Inlet(r), E.eL_Inlet(ys)), E.eL_Inlet(List.append(&2, P.Inlet, r, ys)), app_Inlet(r, ys))

# The inlets of the item with r in place of one inlet's rate bring what is used.
def beyond(+q: L.Request, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +r: Rate.Rate, +others: +List<G.Inlet>) -> Bool:
  Rate.is_le(L.use(q, item), L.total(G.Inlet{x, y, from, item, r} <> others, item))

def same_beyond(+want: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +before: +List<P.Inlet>, +rest: +List<P.Inlet>) ->
    {beyond(request(Rate.Request{want, coal, sand}), x, y, from, E.e_Item(item), r, List.append(&2, G.Inlet, E.eL_Inlet(before), E.eL_Inlet(rest))) ==
      Rate.is_le(Old.use(Rate.Request{want, coal, sand}, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item)) : Bool}:
  %Equal.sym(+List<G.Inlet>, List.append(&2, G.Inlet, E.eL_Inlet(before), E.eL_Inlet(rest)), E.eL_Inlet(List.append(&2, P.Inlet, before, rest)), app_Inlet(before, rest)) :
    {beyond(request(Rate.Request{want, coal, sand}), x, y, from, E.e_Item(item), r, _) ==
      Rate.is_le(Old.use(Rate.Request{want, coal, sand}, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item)) : Bool}
  %Equal.sym(Rate.Rate, L.total(E.eL_Inlet(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest)), E.e_Item(item)), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item), same_total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item)) :
    {Rate.is_le(L.use(request(Rate.Request{want, coal, sand}), E.e_Item(item)), _) ==
      Rate.is_le(Old.use(Rate.Request{want, coal, sand}, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item)) : Bool}
  use_le(want, coal, sand, item, P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item))

def same_offer(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +ts: +List<B.Tile>, +want: Rate.Rate, +coal: Rate.Rate, +sand: Rate.Rate) ->
    {L.offer(E.eL_Inlet(ins), rs, E.eL_Inlet(before), E.eL_Tile(ts), request(Rate.Request{want, coal, sand})) == Old.offer(ins, rs, before, ts, Rate.Request{want, coal, sand}) : Bool}:
  match ins rs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{r, more}:
      {==}
    case Con{P.Inlet{x, y, from, item, old}, rest} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
''')
OL='''OLDGOAL'''
q='Rate.Request{want, coal, sand}'
bey_n=f'beyond(request({q}), x, y, from, E.e_Item(item), r, List.append(&2, G.Inlet, E.eL_Inlet(before), E.eL_Inlet(rest)))'
bey_o=f'Rate.is_le(Old.use({q}, item), P.total(P.Inlet{{x, y, from, item, r}} <> List.append(&2, P.Inlet, before, rest), item))'
rec_n=f'L.offer(E.eL_Inlet(rest), more, E.eL_Inlet(P.Inlet{{x, y, from, item, old}} <> before), E.eL_Tile(ts), request({q}))'
rec_o=f'Old.offer(rest, more, P.Inlet{{x, y, from, item, old}} <> before, ts, {q})'
def sh(t,b,r): return f'{t} && ((Rate.is_le(old, r) || {b}) && {r})'
tn='L.takes(G.find(E.eL_Tile(ts), 0n, x, y), r)'; tm='L.takes(E.eM_Spot(B.find(ts, 0n, x, y)), r)'; to='Old.takes(B.find(ts, 0n, x, y), r)'
O=sh(to,bey_o,rec_o)
out[-1]=out[-1]+f'''      %Equal.sym(Maybe<&2, G.Spot>, G.find(E.eL_Tile(ts), 0n, x, y), E.eM_Spot(B.find(ts, 0n, x, y)), E.same_find(ts, 0n, x, y)) :
        {{{sh('L.takes(_, r)',bey_n,rec_n)} == {O} : Bool}}
      %Equal.sym(Bool, {tm}, {to}, same_takes(B.find(ts, 0n, x, y), r)) :
        {{{sh('_',bey_n,rec_n)} == {O} : Bool}}
      %Equal.sym(Bool, {bey_n}, {bey_o}, same_beyond(want, coal, sand, x, y, from, item, r, before, rest)) :
        {{{sh(to,'_',rec_n)} == {O} : Bool}}
      %Equal.sym(Bool, {rec_n}, {rec_o}, same_offer(rest, more, P.Inlet{{x, y, from, item, old}} <> before, ts, want, coal, sand)) :
        {{{sh(to,bey_o,'_')} == {O} : Bool}}
      {{==}}
'''
w('''
def same_offers(d: B.Design, +rs: +List<Rate.Rate>, q: Rate.Request) -> {L.offers(E.e_Design(d), rs, request(q)) == Old.offers(d, rs, q) : Bool}:
  match d:
    case B.Design{B.Layout{w, h, +ts}, +ins, outs, grid}:
      match q:
        case Rate.Request{+want, +coal, +sand}:
          same_offer(ins, rs, Nil{}, ts, want, coal, sand)

def same_refit(ins: +List<P.Inlet>, rs: +List<Rate.Rate>) -> {L.refit(E.eL_Inlet(ins), rs) == E.eL_Inlet(Old.refit(ins, rs)) : +List<G.Inlet>}:
  match ins rs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{r, more}:
      {==}
    case Con{P.Inlet{x, y, from, item, old}, rest} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, old}, +rest} Con{+r, +more}:
      Equal.cong(+List<G.Inlet>, +List<G.Inlet>, a => G.Inlet{x, y, from, E.e_Item(item), r} <> a, L.refit(E.eL_Inlet(rest), more), E.eL_Inlet(Old.refit(rest, more)), same_refit(rest, more))

def same_supplied(d: B.Design, +rs: +List<Rate.Rate>) -> {L.supplied(E.e_Design(d), rs) == E.e_Design(Old.supplied(d, rs)) : G.Design}:
  match d:
    case B.Design{+layout, +ins, +outs, +grid}:
      Equal.cong(+List<G.Inlet>, G.Design, a => G.Design{E.e_Layout(layout), a, outs, grid}, L.refit(E.eL_Inlet(ins), rs), E.eL_Inlet(Old.refit(ins, rs)), same_refit(ins, rs))

def same_inlets(d: B.Design) -> {L.inlets(E.e_Design(d)) == E.eL_Inlet(Old.inlets(d)) : +List<G.Inlet>}:
  match d:
    case B.Design{layout, ins, outs, grid}:
      {==}

def same_suits(xs: +List<P.Inlet>, ys: +List<P.Inlet>) -> {L.suits(E.eL_Inlet(xs), E.eL_Inlet(ys)) == S.suits(xs, ys) : Bool}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, s}:
      {==}
    case Con{P.Inlet{x, y, from, item, r}, rest} Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, item, +r}, +rest} Con{P.Inlet{x2, y2, from2, item2, +g}, +more}:
      Equal.cong(Bool, Bool, a => (Bool.not(B.fast(r)) || Rate.is_le(S.eleven(), g)) && a, L.suits(E.eL_Inlet(rest), E.eL_Inlet(more)), S.suits(rest, more), same_suits(rest, more))

def same_suited(+d: B.Design, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>) ->
    {L.suits(L.inlets(L.supplied(E.e_Design(d), rs)), L.inlets(L.supplied(E.e_Design(d), gs))) == S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs))) : Bool}:
  %Equal.sym(G.Design, L.supplied(E.e_Design(d), rs), E.e_Design(Old.supplied(d, rs)), same_supplied(d, rs)) :
    {L.suits(L.inlets(_), L.inlets(L.supplied(E.e_Design(d), gs))) == S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs))) : Bool}
  %Equal.sym(G.Design, L.supplied(E.e_Design(d), gs), E.e_Design(Old.supplied(d, gs)), same_supplied(d, gs)) :
    {L.suits(L.inlets(E.e_Design(Old.supplied(d, rs))), L.inlets(_)) == S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs))) : Bool}
  %Equal.sym(+List<G.Inlet>, L.inlets(E.e_Design(Old.supplied(d, rs))), E.eL_Inlet(Old.inlets(Old.supplied(d, rs))), same_inlets(Old.supplied(d, rs))) :
    {L.suits(_, L.inlets(E.e_Design(Old.supplied(d, gs)))) == S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs))) : Bool}
  %Equal.sym(+List<G.Inlet>, L.inlets(E.e_Design(Old.supplied(d, gs))), E.eL_Inlet(Old.inlets(Old.supplied(d, gs))), same_inlets(Old.supplied(d, gs))) :
    {L.suits(E.eL_Inlet(Old.inlets(Old.supplied(d, rs))), _) == S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs))) : Bool}
  same_suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs)))

def same_rates(fs: +List<B.Feed>) -> {L.feed_rates(E.eL_Feed(fs)) == S.feed_rates(fs) : +List<Rate.Rate>}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{entry, dir, back, item, +rate}, +rest}:
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, a => rate <> a, L.feed_rates(E.eL_Feed(rest)), S.feed_rates(rest), same_rates(rest))

def same_site_feeds(s: B.Site) -> {L.feed_rates(L.site_feeds(E.e_Site(s))) == S.feed_rates(S.site_feeds(s)) : +List<Rate.Rate>}:
  match s:
    case B.Site{places, +feeds, nodes, own}:
      same_rates(feeds)

def same_asked(+d: B.Design) -> {L.asked(E.e_Design(d)) == S.asked(d) : +List<Rate.Rate>}:
  %Equal.sym(G.Site, G.site(E.e_Design(d)), E.e_Site(B.site(d)), E.same_site(d)) : {L.feed_rates(L.site_feeds(_)) == S.asked(d) : +List<Rate.Rate>}
  same_site_feeds(B.site(d))

# ---- A tick with arrivals ----
# The old plant with the gauge g, which no tick reads.

def plant(g: Nat, m: B.Plant) -> G.Plant:
  match m:
    case B.Plant{parts, feeds}:
      G.Plant{E.eL_Part(parts), E.eL_Feed(feeds), g}

def same_loaded(fs: +List<B.Feed>, +bs: +List<Bool>) -> {L.loaded(E.eL_Feed(fs), bs) == E.eL_Feed(S.loaded(fs, bs)) : +List<G.Feed>}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{+entry, +dir, +back, +item, rate}, +rest}:
      Equal.cong(+List<G.Feed>, +List<G.Feed>, a => G.Feed{entry, dir, back, E.e_Item(item), Rate.Rate{M.ones(S.head_bool(bs)), 0n}} <> a,
        L.loaded(E.eL_Feed(rest), S.tail_bool(bs)), E.eL_Feed(S.loaded(rest, S.tail_bool(bs))), same_loaded(rest, S.tail_bool(bs)))

def tick_any(+g: Nat, m: B.Plant, s: B.State) -> {G.tick(plant(g, m), E.e_State(s)) == E.e_After(B.tick(m, s)) : G.After}:
  match m:
    case B.Plant{+parts, +feeds}:
      match s:
        case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
          E.same_tick(B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault})

def state_after(+g: G.Plant, +m: B.Plant, t: B.After) -> {L.live_state(G.after(g, E.e_After(t))) == E.e_State(B.live_state(B.after(m, t))) : G.State}:
  match t:
    case B.After{s, r}:
      {==}

def sold_after(t: B.After) -> {G.report_of(E.e_After(t)) == M.silicon_in(B.report_of(t)) : Nat}:
  match t:
    case B.After{s, r}:
      {==}

def same_after(+g: Nat, m: B.Plant, +h: S.Haul, +s: B.State) -> {L.after(plant(g, m), h, E.e_State(s)) == E.e_State(S.after(m, h, s)) : G.State}:
  match m:
    case B.Plant{+parts, +feeds}:
      %Equal.sym(+List<G.Feed>, L.loaded(E.eL_Feed(feeds), S.brings_of(h)), E.eL_Feed(S.loaded(feeds, S.brings_of(h))), same_loaded(feeds, S.brings_of(h))) :
        {L.live_state(G.step(G.Live{G.Plant{E.eL_Part(parts), _, g}, E.e_State(s)})) == E.e_State(S.after(B.Plant{parts, feeds}, h, s)) : G.State}
      %Equal.sym(G.After, G.tick(plant(g, B.Plant{parts, S.loaded(feeds, S.brings_of(h))}), E.e_State(s)), E.e_After(B.tick(B.Plant{parts, S.loaded(feeds, S.brings_of(h))}, s)), tick_any(g, B.Plant{parts, S.loaded(feeds, S.brings_of(h))}, s)) :
        {L.live_state(G.after(plant(g, B.Plant{parts, S.loaded(feeds, S.brings_of(h))}), _)) == E.e_State(S.after(B.Plant{parts, feeds}, h, s)) : G.State}
      state_after(plant(g, B.Plant{parts, S.loaded(feeds, S.brings_of(h))}), B.Plant{parts, S.loaded(feeds, S.brings_of(h))}, B.tick(B.Plant{parts, S.loaded(feeds, S.brings_of(h))}, s))

def same_report(+g: Nat, m: B.Plant, +h: S.Haul, +s: B.State) -> {G.report(L.fed(plant(g, m), h, E.e_State(s))) == B.silicon(S.fed(m, h, s)) : Nat}:
  match m:
    case B.Plant{+parts, +feeds}:
      %Equal.sym(+List<G.Feed>, L.loaded(E.eL_Feed(feeds), S.brings_of(h)), E.eL_Feed(S.loaded(feeds, S.brings_of(h))), same_loaded(feeds, S.brings_of(h))) :
        {G.report(G.Live{G.Plant{E.eL_Part(parts), _, g}, E.e_State(s)}) == B.silicon(S.fed(B.Plant{parts, feeds}, h, s)) : Nat}
      %Equal.sym(G.After, G.tick(plant(g, B.Plant{parts, S.loaded(feeds, S.brings_of(h))}), E.e_State(s)), E.e_After(B.tick(B.Plant{parts, S.loaded(feeds, S.brings_of(h))}, s)), tick_any(g, B.Plant{parts, S.loaded(feeds, S.brings_of(h))}, s)) :
        {G.report_of(_) == B.silicon(S.fed(B.Plant{parts, feeds}, h, s)) : Nat}
      sold_after(B.tick(B.Plant{parts, S.loaded(feeds, S.brings_of(h))}, s))

# ---- The smelters' work ----

def tagged(ps: +List<U32>) -> +List<L.Turn>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      L.Turn{Rs.silicon_smelter(), p} <> tagged(r)

def same_turns(cs: +List<B.Cell>) -> {L.turns(E.eL_Cell(cs)) == tagged(Old.clocks(cs)) : +List<L.Turn>}:
  match cs:
    case Nil{}:
      {==}
    case Con{B.Belt{load, low, nap}, +r}:
      same_turns(r)
    case Con{B.Smelt{coal, sand, made, +p, turn}, +r}:
      Equal.cong(+List<L.Turn>, +List<L.Turn>, a => L.Turn{Rs.silicon_smelter(), p} <> a, L.turns(E.eL_Cell(r)), tagged(Old.clocks(r)), same_turns(r))
CELLS

def same_worked(xs: +List<U32>, ys: +List<U32>) -> {L.worked(tagged(xs), tagged(ys), 2n) == T.paced(M.Float{}, xs, ys) : Nat}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, s}:
      {==}
    case Con{x, r} Nil{}:
      {==}
    case Con{+x, +r} Con{+y, +s}:
      Equal.cong(Nat, Nat, a => Nat.add(M.ones(U32.is_eq(y, T.pace(M.Float{}, x))), a), L.worked(tagged(r), tagged(s), 2n), T.paced(M.Float{}, r, s), same_worked(r, s))

def dial_of(s: B.State) -> T.Dial:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      T.Dial{fault, Old.clocks(cells)}

def same_dial(x: B.Live) -> {dial_of(B.live_state(x)) == Old.dial(x) : T.Dial}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def same_between(a: B.State, b: B.State) -> {L.between(E.e_State(a), E.e_State(b), 2n) == T.between(M.Float{}, dial_of(a), dial_of(b)) : Nat}:
  match a b:
    case B.State{+xs, o1, l1, c1, w1, f1} B.State{+ys, o2, l2, c2, w2, +f2}:
      %Equal.sym(+List<L.Turn>, L.turns(E.eL_Cell(xs)), tagged(Old.clocks(xs)), same_turns(xs)) :
        {M.deliver(f2, L.worked(_, L.turns(E.eL_Cell(ys)), 2n)) == M.deliver(f2, T.paced(M.Float{}, Old.clocks(xs), Old.clocks(ys))) : Nat}
      %Equal.sym(+List<L.Turn>, L.turns(E.eL_Cell(ys)), tagged(Old.clocks(ys)), same_turns(ys)) :
        {M.deliver(f2, L.worked(tagged(Old.clocks(xs)), _, 2n)) == M.deliver(f2, T.paced(M.Float{}, Old.clocks(xs), Old.clocks(ys))) : Nat}
      Equal.cong(Nat, Nat, a => M.deliver(f2, a), L.worked(tagged(Old.clocks(xs)), tagged(Old.clocks(ys)), 2n), T.paced(M.Float{}, Old.clocks(xs), Old.clocks(ys)), same_worked(Old.clocks(xs), Old.clocks(ys)))

def same_work(m: B.Plant, +h: S.Haul, +s: B.State) -> {L.work(L.fed(plant(2n, m), h, E.e_State(s))) == S.work(S.fed(m, h, s)) : Nat}:
  match m:
    case B.Plant{+parts, +feeds}:
      %Equal.sym(G.State, L.after(plant(2n, B.Plant{parts, feeds}), h, E.e_State(s)), E.e_State(S.after(B.Plant{parts, feeds}, h, s)), same_after(2n, B.Plant{parts, feeds}, h, s)) :
        {L.between(E.e_State(s), _, 2n) == S.work(S.fed(B.Plant{parts, feeds}, h, s)) : Nat}
      %same_dial(S.fed(B.Plant{parts, feeds}, h, s)) : {L.between(E.e_State(s), E.e_State(S.after(B.Plant{parts, feeds}, h, s)), 2n) == T.between(M.Float{}, _, Old.dial(B.step(S.fed(B.Plant{parts, feeds}, h, s)))) : Nat}
      %same_dial(B.step(S.fed(B.Plant{parts, feeds}, h, s))) : {L.between(E.e_State(s), E.e_State(S.after(B.Plant{parts, feeds}, h, s)), 2n) == T.between(M.Float{}, dial_of(s), _) : Nat}
      same_between(s, S.after(B.Plant{parts, feeds}, h, s))

# ---- Never behind by more than a constant ----

def same_gained(~g: Nat, ~new: G.Live -> Nat, ~old: B.Live -> Nat,
  ~each: @m:B.Plant -> @+h:S.Haul -> @+s:B.State -> {new(L.fed(plant(g, m), h, E.e_State(s))) == old(S.fed(m, h, s)) : Nat},
  w: +List<S.Haul>, +m: B.Plant, +s: B.State) ->
    {L.gained(~new, w, plant(g, m), E.e_State(s)) == S.gained(~old, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(Nat, new(L.fed(plant(g, m), h, E.e_State(s))), old(S.fed(m, h, s)), each(m, h, s)) :
        {Nat.add(_, L.gained(~new, rest, plant(g, m), L.after(plant(g, m), h, E.e_State(s)))) == Nat.add(old(S.fed(m, h, s)), S.gained(~old, rest, m, S.after(m, h, s))) : Nat}
      %Equal.sym(G.State, L.after(plant(g, m), h, E.e_State(s)), E.e_State(S.after(m, h, s)), same_after(g, m, h, s)) :
        {Nat.add(old(S.fed(m, h, s)), L.gained(~new, rest, plant(g, m), _)) == Nat.add(old(S.fed(m, h, s)), S.gained(~old, rest, m, S.after(m, h, s))) : Nat}
      Equal.cong(Nat, Nat, a => Nat.add(old(S.fed(m, h, s)), a), L.gained(~new, rest, plant(g, m), E.e_State(S.after(m, h, s))), S.gained(~old, rest, m, S.after(m, h, s)),
        same_gained(~g, ~new, ~old, ~each, rest, m, S.after(m, h, s)))

def same_look(+i: Nat, +h: S.Haul, s: B.State) -> {L.look(i, h, E.e_State(s)) == S.look(i, h, s) : S.Seen}:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      {==}

def same_seen(w: +List<S.Haul>, +i: Nat, +g: Nat, +m: B.Plant, +s: B.State) -> {L.seen(w, i, plant(g, m), E.e_State(s)) == S.seen(w, i, m, s) : +List<S.Seen>}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(G.State, L.after(plant(g, m), h, E.e_State(s)), E.e_State(S.after(m, h, s)), same_after(g, m, h, s)) :
        {L.look(i, h, _) <> L.seen(rest, i, plant(g, m), _) == S.look(i, h, S.after(m, h, s)) <> S.seen(rest, i, m, S.after(m, h, s)) : +List<S.Seen>}
      %Equal.sym(S.Seen, L.look(i, h, E.e_State(S.after(m, h, s))), S.look(i, h, S.after(m, h, s)), same_look(i, h, S.after(m, h, s))) :
        {_ <> L.seen(rest, i, plant(g, m), E.e_State(S.after(m, h, s))) == S.look(i, h, S.after(m, h, s)) <> S.seen(rest, i, m, S.after(m, h, s)) : +List<S.Seen>}
      Equal.cong(+List<S.Seen>, +List<S.Seen>, a => S.look(i, h, S.after(m, h, s)) <> a, L.seen(rest, i, plant(g, m), E.e_State(S.after(m, h, s))), S.seen(rest, i, m, S.after(m, h, s)),
        same_seen(rest, i, g, m, S.after(m, h, s)))

def fair_to(+gs: +List<Rate.Rate>, +w: +List<S.Haul>, +g: Nat, +m: B.Plant, +s: B.State, f: S.Fair(gs, w, m, s)) -> L.Fair(gs, w, plant(g, m), E.e_State(s)):
  i => %Equal.sym(+List<S.Seen>, L.seen(w, i, plant(g, m), E.e_State(s)), S.seen(w, i, m, s), same_seen(w, i, g, m, s)) : S.Enough(S.nth_rate(gs, i), _)
    f(i)

def fair_back(+gs: +List<Rate.Rate>, +w: +List<S.Haul>, +g: Nat, +m: B.Plant, +s: B.State, f: L.Fair(gs, w, plant(g, m), E.e_State(s))) -> S.Fair(gs, w, m, s):
  i => %same_seen(w, i, g, m, s) : S.Enough(S.nth_rate(gs, i), _)
    f(i)

def sure_to(~g: Nat, ~new: G.Live -> Nat, ~old: B.Live -> Nat,
  ~each: @m:B.Plant -> @+h:S.Haul -> @+s:B.State -> {new(L.fed(plant(g, m), h, E.e_State(s))) == old(S.fed(m, h, s)) : Nat},
  +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, x: S.sure(~old, r, n, gs, m, s)) -> L.sure(~new, r, n, gs, plant(g, m), E.e_State(s)):
  (+c, f) = x
  (c, w => fair => %Equal.sym(Nat, L.gained(~new, w, plant(g, m), E.e_State(s)), S.gained(~old, w, m, s), same_gained(~g, ~new, ~old, ~each, w, m, s)) :
      I.covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c))
    f(w, fair_back(gs, w, g, m, s, fair)))

def sure_back(~g: Nat, ~new: G.Live -> Nat, ~old: B.Live -> Nat,
  ~each: @m:B.Plant -> @+h:S.Haul -> @+s:B.State -> {new(L.fed(plant(g, m), h, E.e_State(s))) == old(S.fed(m, h, s)) : Nat},
  +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, x: L.sure(~new, r, n, gs, plant(g, m), E.e_State(s))) -> S.sure(~old, r, n, gs, m, s):
  (+c, f) = x
  (c, w => fair => %same_gained(~g, ~new, ~old, ~each, w, m, s) :
      I.covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c))
    f(w, fair_to(gs, w, g, m, s, fair)))

# ---- The two halves: silicon delivered, and work done ----

def silicon_to(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live, h: S.sure_from(~B.silicon, r, n, gs, x)) -> L.sure_from(~G.report, r, n, gs, E.e_Live(x)):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      sure_to(~0n, ~G.report, ~B.silicon, ~(m => h => s => same_report(0n, m, h, s)), r, n, gs, B.Plant{parts, feeds}, s, h)

def silicon_back(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live, h: L.sure_from(~G.report, r, n, gs, E.e_Live(x))) -> S.sure_from(~B.silicon, r, n, gs, x):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      sure_back(~0n, ~G.report, ~B.silicon, ~(m => h => s => same_report(0n, m, h, s)), r, n, gs, B.Plant{parts, feeds}, s, h)

def OldWork(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live) -> Type:
  S.sure_from(~(y => T.work_on(~B.Live, ~B.step, ~Old.dial, y)), r, n, gs, x)

def NewWork(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: G.Live) -> Type:
  L.sure_from(~(y => L.work(y)), r, n, gs, G.aim(2n, x))

def work_to(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live, h: OldWork(r, n, gs, x)) -> NewWork(r, n, gs, E.e_Live(x)):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      sure_to(~2n, ~(y => L.work(y)), ~(y => T.work_on(~B.Live, ~B.step, ~Old.dial, y)), ~(m => h => s => same_work(m, h, s)), r, n, gs, B.Plant{parts, feeds}, s, h)

def work_back(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live, h: NewWork(r, n, gs, E.e_Live(x))) -> OldWork(r, n, gs, x):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      sure_back(~2n, ~(y => L.work(y)), ~(y => T.work_on(~B.Live, ~B.step, ~Old.dial, y)), ~(m => h => s => same_work(m, h, s)), r, n, gs, B.Plant{parts, feeds}, s, h)

# ---- The law ----

# w: the silicon that is wanted a second.
def Before(+w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: B.Live, +y: B.Live) -> Type:
  S.sure_from(~B.silicon, Rate.per_tick(w), n, gs, x) & OldWork(Rate.per_tick(T.labour(w)), n, gs, y)

def steady_to(+w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: B.Live, +y: B.Live, h: Before(w, n, gs, x, y)) ->
    L.Steady(Rs.silicon(), w, n, gs, E.e_Live(x), E.e_Live(y)):
  (a, b) = h
  (silicon_to(Rate.per_tick(w), n, gs, x, a),
    (%Equal.sym(Rate.Rate, Rate.per_tick(L.times(Rate.Rate{40n, 0n}, w)), Rate.per_tick(T.labour(w)), same_labour(w)) : NewWork(_, n, gs, E.e_Live(y))
      work_to(Rate.per_tick(T.labour(w)), n, gs, y, b), Unit{}))

def steady_back(+w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: B.Live, +y: B.Live, h: L.Steady(Rs.silicon(), w, n, gs, E.e_Live(x), E.e_Live(y))) ->
    Before(w, n, gs, x, y):
  (a, more) = h
  (b, none) = more
  (silicon_back(Rate.per_tick(w), n, gs, x, a), work_back(Rate.per_tick(T.labour(w)), n, gs, y,
    %same_labour(w) : NewWork(_, n, gs, E.e_Live(y))
      b))

# The new law's two runs, with the design and the guarantee written in either way.
def Runs(+w: Rate.Rate, +n: Nat, +d: G.Design, +gs: +List<Rate.Rate>, +l: B.Luck) -> Type:
  L.Steady(Rs.silicon(), w, n, gs, G.init(G.Job{Rs.silicon(), d, M.Nominal{}, l}), G.init(G.Job{Rs.silicon(), d, M.Float{}, l}))

def runs_to(q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck, h: S.holds(Old.Filed{}, q, n, d, gs, l)) ->
    L.holds(request(q), n, E.e_Design(d), gs, l):
  match q:
    case Rate.Request{+w, c, s}:
      %Equal.sym(G.Live, G.init(E.e_Job(B.Job{d, M.Nominal{}, l})), E.e_Live(B.init(B.Job{d, M.Nominal{}, l})), E.same_init(B.Job{d, M.Nominal{}, l})) :
        L.Steady(Rs.silicon(), w, n, gs, _, G.init(E.e_Job(B.Job{d, M.Float{}, l})))
      %Equal.sym(G.Live, G.init(E.e_Job(B.Job{d, M.Float{}, l})), E.e_Live(B.init(B.Job{d, M.Float{}, l})), E.same_init(B.Job{d, M.Float{}, l})) :
        L.Steady(Rs.silicon(), w, n, gs, E.e_Live(B.init(B.Job{d, M.Nominal{}, l})), _)
      steady_to(w, n, gs, B.init(B.Job{d, M.Nominal{}, l}), B.init(B.Job{d, M.Float{}, l}), h)

def runs_back(q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck, h: L.holds(request(q), n, E.e_Design(d), gs, l)) ->
    S.holds(Old.Filed{}, q, n, d, gs, l):
  match q:
    case Rate.Request{+w, c, s}:
      steady_back(w, n, gs, B.init(B.Job{d, M.Nominal{}, l}), B.init(B.Job{d, M.Float{}, l}),
        %E.same_init(B.Job{d, M.Nominal{}, l}) : L.Steady(Rs.silicon(), w, n, gs, _, E.e_Live(B.init(B.Job{d, M.Float{}, l})))
        %E.same_init(B.Job{d, M.Float{}, l}) : L.Steady(Rs.silicon(), w, n, gs, G.init(E.e_Job(B.Job{d, M.Nominal{}, l})), _)
          h)

def offers_to(+d: B.Design, +rs: +List<Rate.Rate>, +q: Rate.Request, +k: Nat, +e: M.Yes(Old.offers(d, rs, M.split(q, k)))) -> M.Yes(L.offers(E.e_Design(d), rs, L.split(request(q), k))):
  %Equal.sym(L.Request, L.split(request(q), k), request(M.split(q, k)), same_split(q, k)) : M.Yes(L.offers(E.e_Design(d), rs, _))
  %Equal.sym(Bool, L.offers(E.e_Design(d), rs, request(M.split(q, k))), Old.offers(d, rs, M.split(q, k)), same_offers(d, rs, M.split(q, k))) : M.Yes(_)
  e

def offers_back(+d: B.Design, +rs: +List<Rate.Rate>, +q: Rate.Request, +k: Nat, +e: M.Yes(L.offers(E.e_Design(d), rs, L.split(request(q), k)))) -> M.Yes(Old.offers(d, rs, M.split(q, k))):
  %same_offers(d, rs, M.split(q, k)) : M.Yes(_)
  %same_split(q, k) : M.Yes(L.offers(E.e_Design(d), rs, _))
  e

def suits_to(+d: B.Design, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +e: M.Yes(S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs))))) ->
    M.Yes(L.suits(L.inlets(L.supplied(E.e_Design(d), rs)), L.inlets(L.supplied(E.e_Design(d), gs)))):
  Equal.trans(Bool, L.suits(L.inlets(L.supplied(E.e_Design(d), rs)), L.inlets(L.supplied(E.e_Design(d), gs))), S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs))), True{}, same_suited(d, rs, gs), e)

def suits_back(+d: B.Design, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +e: M.Yes(L.suits(L.inlets(L.supplied(E.e_Design(d), rs)), L.inlets(L.supplied(E.e_Design(d), gs))))) ->
    M.Yes(S.suits(Old.inlets(Old.supplied(d, rs)), Old.inlets(Old.supplied(d, gs)))):
  %same_suited(d, rs, gs) : M.Yes(_)
  e

def asked_same(+d: B.Design, +gs: +List<Rate.Rate>) -> {L.asked(L.supplied(E.e_Design(d), gs)) == S.asked(Old.supplied(d, gs)) : +List<Rate.Rate>}:
  %Equal.sym(G.Design, L.supplied(E.e_Design(d), gs), E.e_Design(Old.supplied(d, gs)), same_supplied(d, gs)) : {L.asked(_) == S.asked(Old.supplied(d, gs)) : +List<Rate.Rate>}
  same_asked(Old.supplied(d, gs))

def keeps_to(+q: Rate.Request, +d: B.Design, +n: Nat, k: S.keeps_any(Old.Filed{}, q, d, n)) -> L.keeps_any(request(q), E.e_Design(d), n):
  rs => gs => +a => +b => +c => l =>
    +r2 = rs
    +g2 = gs
    +l2 = l
    %Equal.sym(G.Design, L.supplied(E.e_Design(d), r2), E.e_Design(Old.supplied(d, r2)), same_supplied(d, r2)) : L.holds(request(q), n, _, L.asked(L.supplied(E.e_Design(d), g2)), l2)
    %Equal.sym(+List<Rate.Rate>, L.asked(L.supplied(E.e_Design(d), g2)), S.asked(Old.supplied(d, g2)), asked_same(d, g2)) : L.holds(request(q), n, E.e_Design(Old.supplied(d, r2)), _, l2)
    runs_to(q, n, Old.supplied(d, r2), S.asked(Old.supplied(d, g2)), l2,
      k(r2, g2, offers_back(d, r2, q, Nat.sub(n, 1n), a), offers_back(d, g2, q, Nat.sub(n, 1n), b), suits_back(d, r2, g2, c), l2))

def keeps_back(+q: Rate.Request, +d: B.Design, +n: Nat, k: L.keeps_any(request(q), E.e_Design(d), n)) -> S.keeps_any(Old.Filed{}, q, d, n):
  rs => gs => +a => +b => +c => l =>
    +r2 = rs
    +g2 = gs
    +l2 = l
    runs_back(q, n, Old.supplied(d, r2), S.asked(Old.supplied(d, g2)), l2,
      %same_supplied(d, r2) : L.holds(request(q), n, _, S.asked(Old.supplied(d, g2)), l2)
      %asked_same(d, g2) : L.holds(request(q), n, L.supplied(E.e_Design(d), r2), _, l2)
      k(r2, g2, offers_to(d, r2, q, Nat.sub(n, 1n), a), offers_to(d, g2, q, Nat.sub(n, 1n), b), suits_to(d, r2, g2, c), l2))

law to_general:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for w: Rule.works(q, d, n)
  L.works(request(q), E.e_Design(d), n)

def to_general(q, d, n, w):
  (+ok, k) = w
  (%Equal.sym(L.Request, L.split(request(q), Nat.sub(n, 1n)), request(M.split(q, Nat.sub(n, 1n))), same_split(q, Nat.sub(n, 1n))) : M.Yes(L.legal(E.e_Design(d), _))
    legal_to(d, M.split(q, Nat.sub(n, 1n)), ok), keeps_to(q, d, n, k))

law from_general:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for w: L.works(request(q), E.e_Design(d), n)
  Rule.works(q, d, n)

def from_general(q, d, n, w):
  (+ok, k) = w
  (legal_back(d, M.split(q, Nat.sub(n, 1n)),
    %same_split(q, Nat.sub(n, 1n)) : M.Yes(L.legal(E.e_Design(d), _))
    ok), keeps_back(q, d, n, k))
''')
txt='\n'.join(out)
src=open('/home/user/mindustry-wiki/model/Blocks.bend').read()
c=src[src.index('type Cell is'):]; c=c[:c.index('\n\n')]
cells=re.findall(r'^  (\w+)\{(.*)\}',c,re.M)
rows=''
for n,a in cells:
    if n in('Belt','Smelt'): continue
    fs=', '.join(x.split(':')[0].strip().lstrip('+') for x in re.findall(r'\+?\w+: ',a))
    rows+=f'    case Con{{B.{n}{{{fs}}}, +r}}:\n      same_turns(r)\n'
txt=txt.replace('CELLS\n',rows)
open('/home/user/mindustry-wiki/model/GenSame.bend','w').write(re.sub(r'\n{3,}','\n\n',txt))
