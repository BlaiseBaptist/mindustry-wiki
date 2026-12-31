blocks="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
o=[]
p=o.append
p('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cramped.bend as Cr
import ./Every.bend as E
import ./Final.bend as F
import ./Game.bend as Game
import ./Handover.bend as H
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as SS
import ./Slope.bend as Sl

# What a print of 12 tiles for two smelters can hold if its blocks cost at most 126: two smelters,
# at least one node, and at most three other blocks, all of one tile, whose cost with the nodes is at
# most 16. Written by explore/cheap/parts.py.

# ---- Counting the cost ----

# The cost of a block that is neither smelter nor node.
def other(b: B.Block) -> Nat:
  match b:
    case B.Smelter{}:
      0n
    case B.Node{}:
      0n
    case o:
      B.cost(o)

def others(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(other(B.block_of(t)), others(r))

# The same sum in Every and in Final.
def items_cost(ts: +List<B.Tile>) -> {E.items(ts) == F.cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, item, to, links}, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(B.cost(b), z), E.items(r), F.cost_sum(r), items_cost(r))

# c + (s + (n + r)) = s + (n + (c + r)).
def inward(+c: Nat, +s: Nat, +n: Nat, +r: Nat) -> {Nat.add(c, Nat.add(s, Nat.add(n, r))) == Nat.add(s, Nat.add(n, Nat.add(c, r))) : Nat}:
  %A.add_left_comm(s, c, Nat.add(n, r)) : {_ == Nat.add(s, Nat.add(n, Nat.add(c, r))) : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(s, z), Nat.add(c, Nat.add(n, r)), Nat.add(n, Nat.add(c, r)), A.add_left_comm(c, n, r))

def split_one(b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +s: Nat, +n: Nat, +r: Nat) ->
    {Nat.add(B.cost(b), Nat.add(Nat.mul(s, 55n), Nat.add(Nat.mul(n, 8n), r))) ==
     Nat.add(Nat.mul(Nat.add(PF.bit(PF.sm(B.Tile{b, x, y, rot, i, o, ls})), s), 55n), Nat.add(Nat.mul(Nat.add(PF.bit(PF.nd(B.Tile{b, x, y, rot, i, o, ls})), n), 8n), Nat.add(other(b), r))) : Nat}:
  match b:''')
cost=dict(Smelter=55,Node=8,Conveyor=1,Titanium=3,Armored=3,Plastanium=3,Junction=3,Bridge=12,Phase=32,Sorter=4,Inverted=4,Router=3,Distributor=8,Overflow=6,Underflow=6,Unloader=55,Driver=375,Void=0)
for b in blocks:
    p(f'    case B.{b}{{}}:')
    if b in('Smelter','Void'): p('      {==}')
    elif b=='Node': p('      A.add_left_comm(8n, Nat.mul(s, 55n), Nat.add(Nat.mul(n, 8n), r))')
    else: p(f'      inward({cost[b]}n, Nat.mul(s, 55n), Nat.mul(n, 8n), r)')
p('''
# The cost of a print: 55 for each smelter, 8 for each node, and the others.
law items_split:
  for ts: +List<B.Tile>
  {E.items(ts) == Nat.add(Nat.mul(PF.smelter_count(ts), 55n), Nat.add(Nat.mul(PF.nodes(ts), 8n), others(ts))) : Nat}

def items_split(ts):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +i, +o, +ls}, +r}:
      +s = PF.smelter_count(r)
      +n = PF.nodes(r)
      %split_one(b, x, y, rot, i, o, ls, s, n, others(r)) : {Nat.add(B.cost(b), E.items(r)) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(B.cost(b), z), E.items(r), Nat.add(Nat.mul(s, 55n), Nat.add(Nat.mul(n, 8n), others(r))), items_split(r))

# ---- The numbers ----

def Shares(+s: Nat, +e: Nat) -> Data:
  M.Both({s == 2n : Nat}, M.Yes(Nat.is_le(e, 16n)))

def shares_of(s: Nat, +e: Nat, +two: M.Yes(Nat.is_le(2n, s)), +h: M.Yes(Nat.is_le(Nat.add(Nat.mul(s, 55n), e), 126n))) -> Shares(s, e):
  match s:
    case 0n:
      Empty.absurd(Shares(0n, e), M.clash(two))
    case 1n:
      Empty.absurd(Shares(1n, e), M.clash(two))
    case 2n:
      ({==}, h)
    case 3n+k:
      Empty.absurd(Shares(3n+k, e), M.clash(h))

def some_nodes(ts: +List<B.Tile>, +h: M.Yes(Cr.any_node(ts))) -> M.Yes(Nat.is_le(1n, PF.nodes(ts))):
  match ts:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{B.Tile{+b, +x, +y, +rot, +i, +o, +ls}, +r}:
      match b:''')
for b in blocks:
    p(f'        case B.{b}{{}}:')
    p('          A.zero_le(PF.nodes(r))' if b=='Node' else '          some_nodes(r, h)')
p('''
# ---- The rooms ----

# A legal print's blocks stand side by side in its box.
def rooms(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: M.Yes(B.apart(PF.ground(tiles, ins, os))), +t: M.Yes(PF.tiled(tiles))) ->
    M.Yes(Nat.is_le(Nat.add(PF.ovens4(tiles), Nat.add(Sl.movers(tiles), PF.nodes(tiles))), PF.area_of(B.bounds(tiles)))):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  A.le_trans(Nat.add(PF.ovens4(tiles), Nat.add(Sl.movers(tiles), PF.nodes(tiles))), Pl.area_sum(PF.shapes(tiles)), PF.area_of(B.bounds(tiles)),
    Sl.split_all(tiles), PF.packed_box(tiles, t, PF.apart_pre(ts, PF.outer(ins, os, ts), a)))

# ---- The law ----

# In numbers: two smelters; movers and nodes take at most four tiles; one node or more; and cost at most 16.
def Holds_few(+ts: +List<B.Tile>) -> Data:
  M.Both({PF.smelter_count(ts) == 2n : Nat}, M.Both(M.Yes(Nat.is_le(1n, PF.nodes(ts))), M.Both(M.Yes(Nat.is_le(Nat.add(Sl.movers(ts), PF.nodes(ts)), 4n)),
    M.Yes(Nat.is_le(Nat.add(Nat.mul(PF.nodes(ts), 8n), others(ts)), 16n)))))

def few_go(+ts: +List<B.Tile>, +n: M.Yes(Nat.is_le(1n, PF.nodes(ts))), +room: M.Yes(Nat.is_le(Nat.add(PF.ovens4(ts), Nat.add(Sl.movers(ts), PF.nodes(ts))), 12n)), h: Shares(PF.smelter_count(ts), Nat.add(Nat.mul(PF.nodes(ts), 8n), others(ts)))) -> Holds_few(ts):
  (+two, +e) = h
  +free = Nat.add(Sl.movers(ts), PF.nodes(ts))
  +r2 = {(%SS.ovens_count(ts) : M.Yes(Nat.is_le(Nat.add(_, free), 12n)); room) : M.Yes(Nat.is_le(Nat.add(Nat.mul(4n, PF.smelter_count(ts)), free), 12n))}
  +r3 = {(%two : M.Yes(Nat.is_le(Nat.add(Nat.mul(4n, _), free), 12n)); r2) : M.Yes(Nat.is_le(free, 4n))}
  (two, (n, (r3, e)))

def few_bare(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, b: Cr.Bare(tiles, os, grid), +ap: M.Yes(B.apart(PF.ground(tiles, ins, os))),
    +area: {PF.area_of(B.bounds(tiles)) == 12n : Nat}, +cheap: M.Yes(Nat.is_le(E.items(tiles), 126n)), +two: M.Yes(Nat.is_le(2n, PF.smelter_count(tiles)))) -> Holds_few(tiles):
  (+sm, b1) = b
  (+so, b2) = b1
  (gl, gn) = b2
  few_go(tiles, some_nodes(tiles, Cr.grid_node(grid, tiles, gl, gn)),
    (%area : M.Yes(Nat.is_le(Nat.add(PF.ovens4(tiles), Nat.add(Sl.movers(tiles), PF.nodes(tiles))), _)); rooms(tiles, ins, os, ap, PF.smelt_some(tiles, sm))),
    shares_of(PF.smelter_count(tiles), Nat.add(Nat.mul(PF.nodes(tiles), 8n), others(tiles)), two,
      (%items_split(tiles) : M.Yes(Nat.is_le(_, 126n)); cheap)))

def few_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +y: M.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)),
    +area: {PF.area_of(B.bounds(tiles)) == 12n : Nat}, +cheap: M.Yes(Nat.is_le(E.items(tiles), 126n)), +two: M.Yes(Nat.is_le(2n, PF.smelter_count(tiles)))) -> Holds_few(tiles):
  +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
  +ap = {M.right(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), M.left(B.placed(e), B.ports_ok(e, q), y)) : M.Yes(B.apart(PF.ground(tiles, ins, os)))}
  few_bare(tiles, ins, os, grid, Cr.bare_of(w, h, tiles, ins, os, grid, q, y), ap, area, cheap, two)

# Every legal design of 12 tiles with two smelters or more whose blocks cost at most 126.
law few_parts:
  for +d: B.Design
  for +q: Rate.Request
  for +y: M.Yes(B.legal(d, q))
  for +area: {F.area(d) == 12n : Nat}
  for +cheap: M.Yes(Nat.is_le(F.cost(d), 126n))
  for +two: M.Yes(Nat.is_le(2n, SS.smelters_of(d)))
  Holds_few(B.tiles_of(d))

def few_parts(d, q, y, area, cheap, two):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      few_at(w, h, tiles, ins, os, grid, q, y, (%Equal.sym(Nat, PF.area(e), F.area(e), F.area_same(e)) : {_ == 12n : Nat}; area),
        (%Equal.sym(Nat, E.items(tiles), F.cost_sum(tiles), items_cost(tiles)) : M.Yes(Nat.is_le(_, 126n)); cheap),
        (%PF.smelters_are(tiles) : M.Yes(Nat.is_le(2n, _)); two))''')
s='\n'.join(o)+'\n'
s=s.replace('import ./Every.bend as E\n','import ./Every.bend as E\n')
open('model/CheapParts.bend','w').write(s)
o=[];p=o.append
p('''
# ---- The kinds ----

# Smelters, nodes and the ten kinds of block of one tile that cost at most 8.
def small(b: B.Block) -> Bool:
  match b:''')
bad=("Bridge","Phase","Distributor","Unloader","Driver","Void")
for b in blocks: p(f'    case B.{b}{{}}:\n      {"False" if b in bad else "True"}{{}}')
p('''
def all_small(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      small(B.block_of(t)) && all_small(r)

def small_go(ts: +List<B.Tile>, +k: M.Yes(B.all_modelled(ts)), +m: M.Yes(Nat.is_le(Sl.movers(ts), 3n)), +c: M.Yes(Nat.is_le(others(ts), 8n))) -> M.Yes(all_small(ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +i, +o, +ls}, +r}:
      match b:''')
for b in blocks:
    p(f'        case B.{b}{{}}:')
    if b in bad:
        w={'Distributor':'m','Void':'k'}.get(b,'c')
        p(f'          Empty.absurd(M.Yes(False{{}}), M.clash({w}))')
    else:
        km='k'
        if b in('Smelter','Node'): p(f'          small_go(r, k, m, c)')
        else: p(f'          small_go(r, k, A.le_trans(Sl.movers(r), 1n+Sl.movers(r), 3n, A.le_succ(Sl.movers(r)), m), A.le_trans(others(r), Nat.add({cost[b]}n, others(r)), 8n, A.le_add_l({cost[b]}n, others(r)), c))')
p('''
def fewer(n: Nat, +m: Nat, +one: M.Yes(Nat.is_le(1n, n)), +h: M.Yes(Nat.is_le(Nat.add(m, n), 4n))) -> M.Yes(Nat.is_le(m, 3n)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Nat.is_le(m, 3n)), M.clash(one))
    case 1n++k:
      +g = {(%A.add_succ(m, k) : M.Yes(Nat.is_le(_, 4n)); h) : M.Yes(Nat.is_le(1n+Nat.add(m, k), 4n))}
      A.le_trans(m, Nat.add(m, k), 3n, A.le_add_r(m, k), g)

def less(n: Nat, +c: Nat, +one: M.Yes(Nat.is_le(1n, n)), +h: M.Yes(Nat.is_le(Nat.add(Nat.mul(n, 8n), c), 16n))) -> M.Yes(Nat.is_le(c, 8n)):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Nat.is_le(c, 8n)), M.clash(one))
    case 1n++k:
      A.le_trans(c, Nat.add(Nat.mul(k, 8n), c), 8n, A.le_add_l(Nat.mul(k, 8n), c), h)

# The other blocks: at most three tiles of them, at most 8 in cost, and all of the ten kinds.
law few_small:
  for +ts: +List<B.Tile>
  for +k: M.Yes(B.all_modelled(ts))
  for h: Holds_few(ts)
  M.Both(M.Yes(Nat.is_le(Sl.movers(ts), 3n)), M.Both(M.Yes(Nat.is_le(others(ts), 8n)), M.Yes(all_small(ts))))

def few_small(ts, k, h):
  (two, h1) = h
  (+one, h2) = h1
  (room, e) = h2
  +m = {fewer(PF.nodes(ts), Sl.movers(ts), one, room) : M.Yes(Nat.is_le(Sl.movers(ts), 3n))}
  +c = {less(PF.nodes(ts), others(ts), one, e) : M.Yes(Nat.is_le(others(ts), 8n))}
  (m, (c, small_go(ts, k, m, c)))

def kinds_go(+ts: +List<B.Tile>, h: M.Both(M.Yes(Nat.is_le(Sl.movers(ts), 3n)), M.Both(M.Yes(Nat.is_le(others(ts), 8n)), M.Yes(all_small(ts))))) -> M.Yes(all_small(ts)):
  (a, r) = h
  (b, c) = r
  c

def kinds_of(+ts: +List<B.Tile>, +k: M.Yes(B.all_modelled(ts)), h: Holds_few(ts)) -> M.Yes(all_small(ts)):
  kinds_go(ts, few_small(ts, k, h))''')
open('model/CheapParts.bend','a').write('\n'.join(o)+'\n')
