#!/usr/bin/env python3
"""start.py: writes model/FiveStart.bend from the tables in board.py, along explore/four/gen/start.py of claude/bend2-four 9893016.
Run from the top of the repository."""
import re,sys
sys.path.insert(0,'explore/three/gen')
from board import *
allnear=dict(near); allnear.update({1:'0W 2E 5N 15S',6:'3W 4S 9N 20E',10:'5S 7W 11E 16N',11:'5S 10W 12E 13N',13:'11S 16W 17N',15:'1N 19S',16:'10S 13E 21N',17:'13S 14E 21W',18:'14S'})
rows=wrap(['B.Row{[4n]}','B.Row{[]}','B.Row{[]}','B.Row{[]}','B.Row{[0n, 5n, 7n, 9n]}','B.Row{[4n]}','B.Row{[]}','B.Row{[4n]}','B.Row{[]}','B.Row{[4n]}']+['B.Row{[]}']*12)
b=lambda S:wrap(['True{}' if k in S else 'False{}' for k in range(N)])
S='''import Base
import ./Blocks.bend as B
import ./FiveBelt.bend as Five
import ./FiveBoard.bend as F
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb

# The print with five smelters starts as the plant and the state of FiveBoard, for every timing, luck and supply. In stages: the
# site, its power, each block, each cell. Written by explore/three/gen/start.py.

def feeds(+c: R.Rate, +s: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{13n}, Game.South{}, 17n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{14n}, Game.South{}, 18n, M.Sand{}, R.per_tick(s)}]

def outside(+c: R.Rate, +s: R.Rate) -> B.Site:
  B.Site{F.site(), feeds(c, s), [4n], [14n]}

def site_is(+c: R.Rate, +s: R.Rate) -> {B.site(Tb.made(Five.five(), c, s)) == outside(c, s) : B.Site}:
  {==}

# ---- Power ----

def rows() -> +List<B.Row>:
  [ROWS]

def on0() -> +List<Bool>:
  [ON0]

def on() -> +List<Bool>:
  [ON1]

def rows_are() -> {B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())) == rows() : +List<B.Row>}:
  {==}

def first_are() -> {B.lit_first(F.site(), 0n, [4n], [14n], rows()) == on0() : +List<Bool>}:
  {==}

def once() -> {B.round(F.site(), on0(), 0n, F.site(), on0(), rows()) == on() : +List<Bool>}:
  {==}

def again() -> {B.round(F.site(), on(), 0n, F.site(), on(), rows()) == on() : +List<Bool>}:
  {==}

def stays(n: Nat) -> {B.spread(n, F.site(), rows(), on()) == on() : +List<Bool>}:
  match n:
    case 0n:
      {==}
    case 1n+n:
      %Equal.sym(+List<Bool>, B.round(F.site(), on(), 0n, F.site(), on(), rows()), on(), again()) : {B.spread(n, F.site(), rows(), _) == on() : +List<Bool>}
      stays(n)

def spreads(+n: Nat) -> {B.spread(1n+n, F.site(), rows(), on0()) == on() : +List<Bool>}:
  %Equal.sym(+List<Bool>, B.round(F.site(), on0(), 0n, F.site(), on0(), rows()), on(), once()) : {B.spread(n, F.site(), rows(), _) == on() : +List<Bool>}
  stays(n)

def lit(+ws: +List<B.Row>) -> +List<Bool>:
  B.spread(B.members(F.site()), F.site(), ws, B.lit_first(F.site(), 0n, [4n], [14n], ws))

def members_are() -> {B.members(F.site()) == 8n : Nat}:
  {==}

def power_is() -> {B.power(F.site(), [4n], [14n]) == on() : +List<Bool>}:
  %Equal.sym(+List<B.Row>, B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())), rows(), rows_are()) : {lit(_) == on() : +List<Bool>}
  %Equal.sym(+List<Bool>, B.lit_first(F.site(), 0n, [4n], [14n], rows()), on0(), first_are()) : {B.spread(B.members(F.site()), F.site(), rows(), _) == on() : +List<Bool>}
  %Equal.sym(Nat, B.members(F.site()), 8n, members_are()) : {B.spread(_, F.site(), rows(), on0()) == on() : +List<Bool>}
  spreads(7n)

# ---- The parts, one by one ----

def part(+x: B.Tile, +k: Nat, +t: M.Timing, +o: +List<B.Row>, +ws: +List<B.Way>) -> B.Part:
  B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, F.site(), k, B.bool_at(on(), k), B.permute(B.row_at(o, k), ws))

def grown(+x: B.Tile, +xs: +List<B.Tile>, +k: Nat, +t: M.Timing, +o: +List<B.Row>, +ws: +List<B.Way>, +p: B.Part, +ps: +List<B.Part>, +n: {B.near(F.site(), 0n, x) == ws : +List<B.Way>},
  +h: {part(x, k, t, o, ws) == p : B.Part}, +r: {B.parts(xs, 1n+k, F.site(), t, on(), o) == ps : +List<B.Part>}) -> {B.parts(x <> xs, k, F.site(), t, on(), o) == p <> ps : +List<B.Part>}:
  %h : {B.parts(x <> xs, k, F.site(), t, on(), o) == _ <> ps : +List<B.Part>}
  %r : {B.parts(x <> xs, k, F.site(), t, on(), o) == part(x, k, t, o, ws) <> _ : +List<B.Part>}
  %n : {B.parts(x <> xs, k, F.site(), t, on(), o) == part(x, k, t, o, _) <> B.parts(xs, 1n+k, F.site(), t, on(), o) : +List<B.Part>}
  {==}

'''.replace('ROWS',rows).replace('ON0',b((4,14))).replace('ON1',b((0,3,4,5,7,9,14)))
G={0:'F.oven(t, NE)',1:'SORT',2:'F.lifter(t)',4:'B.Fixed{}',6:'F.road(F.slow(), Game.East{}, FO)',11:'B.Gate{B.Under{}, None{}, FO}',12:'F.end(NE)',13:'F.road(F.fast(), Game.South{}, FO)',
 14:'F.link(12n, NE)',15:'F.road(F.slow(), Game.South{}, FO)',16:'F.road(F.slow(), Game.North{}, FO)',18:'F.road(F.slow(), Game.South{}, FO)',19:'B.Sink{}'}
G[1]=G[10]='B.Gate{B.Invert{}, Some{M.Silicon{}}, FO}'
for a,k in ((0,3),(0,5),(0,7),(0,9),(2,8),(15,17),(19,20),(19,21)): G[k]=G[a]
nr=lambda k: ways(allnear[k]) if k in allnear else f'B.near(F.site(), 0n, tile{k}())'
for k,t in enumerate(tiles): S+=f'def tile{k}() -> B.Tile:\n  {t}\n\n'
for k in sorted(allnear): S+=f'def near{k}() -> {{B.near(F.site(), 0n, tile{k}()) == {nr(k)} : +List<B.Way>}}:\n  {{==}}\n\n'
P={}
for k in range(N):
    P[k]=G[k].replace('NE',f'B.permute(B.row_at(o, {k}n), {nr(k)})').replace('FO',f'B.four({nr(k)})')
    S+=f'def part{k}(t: M.Timing, +o: +List<B.Row>) -> {{part(tile{k}(), {k}n, t, o, {nr(k)}) == {P[k]} : B.Part}}:\n'
    if 'FO' in G[k]: S+=f'  %Lu.sides_same(B.row_at(o, {k}n), {nr(k)}, {{==}}) : {{part(tile{k}(), {k}n, t, o, {nr(k)}) == {G[k].replace("FO","_")} : B.Part}}\n  {{==}}\n\n'
    elif 'oven' in G[k] or 'lifter' in G[k]: S+='  match t:\n    case M.Float{}:\n      {==}\n    case M.Nominal{}:\n      {==}\n\n'
    else: S+='  {==}\n\n'
ps=lambda k:'['+', '.join(P[j] for j in range(k,N))+']'
rs=lambda k:'['+', '.join(f'tile{j}()' for j in range(k,N))+']'
for k in range(N-1,-1,-1):
    S+=f'def parts{k}(+t: M.Timing, +o: +List<B.Row>) -> {{B.parts(tile{k}() <> {rs(k+1)}, {k}n, F.site(), t, on(), o) == {P[k]} <> {ps(k+1)} : +List<B.Part>}}:\n  grown(tile{k}(), {rs(k+1)}, {k}n, t, o, {nr(k)}, {P[k]}, {ps(k+1)}, {f"near{k}()" if k in allnear else "{==}"}, part{k}(t, o), {f"parts{k+1}(t, o)" if k<N-1 else "{==}"})\n\n'
st=[re.sub(r'\bnew_','F.new_',cell[k]).replace('L,','B.Luck{o, u},').replace('base_','F.base_') for k in range(N)]
cs=lambda k:'['+', '.join(st[k:])+']'
S+='''def cell_on(+c: B.Cell, +d: B.Cell, +xs: +List<B.Cell>, +ys: +List<B.Cell>, +h: {c == d : B.Cell}, +r: {xs == ys : +List<B.Cell>}) -> {c <> xs == d <> ys : +List<B.Cell>}:
  %h : {c <> xs == _ <> ys : +List<B.Cell>}
  %r : {c <> xs == c <> _ : +List<B.Cell>}
  {==}

def cells22(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([], 22n, F.site(), o, u) == [] : +List<B.Cell>}:
  {==}

'''
for k in range(N-1,-1,-1):
    c=f'B.fresh(B.block_of(tile{k}()), B.rot_of(tile{k}()), B.permute(B.row_at(o, {k}n), B.near(F.site(), 0n, tile{k}())), B.row_at(u, {k}n))'
    S+=f'def cells{k}(+o: +List<B.Row>, +u: +List<B.Row>) -> {{B.cells({rs(k)}, {k}n, F.site(), o, u) == {cs(k)} : +List<B.Cell>}}:\n  cell_on({c}, {st[k]}, B.cells({rs(k+1)}, {k+1}n, F.site(), o, u), {cs(k+1)}, {{==}}, cells{k+1}(o, u))\n\n'
src='''# ---- All of it ----

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {B.plant_of(outside(c, s), t, B.Luck{o, u}) == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}:
  %Equal.sym(+List<Bool>, B.power(F.site(), [4n], [14n]), on(), power_is()) :
    {B.Plant{B.trays(B.has_tray(F.site()), B.parts(F.site(), 0n, F.site(), t, _, o), F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  %Equal.sym(+List<B.Part>, B.parts(F.site(), 0n, F.site(), t, on(), o), F.parts(t, B.Luck{o, u}), parts0(t, o)) :
    {B.Plant{B.trays(B.has_tray(F.site()), _, F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  {==}

def order_is() -> {B.order(F.site(), 0n) == ORDER : +List<Nat>}:
  {==}

def begun(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {B.start(outside(c, s), B.Luck{o, u}, False{}) == F.new_state(B.Luck{o, u}) : B.State}:
  %Equal.sym(+List<B.Cell>, B.cells(F.site(), 0n, F.site(), o, u), F.new_cells(B.Luck{o, u}), cells0(o, u)) :
    {B.State{_, B.order(F.site(), 0n), [0n, 0n], 0n, False{}, False{}} == F.new_state(B.Luck{o, u}) : B.State}
  %Equal.sym(+List<Nat>, B.order(F.site(), 0n), ORDER, order_is()) :
    {B.State{F.new_cells(B.Luck{o, u}), _, [0n, 0n], 0n, False{}, False{}} == F.new_state(B.Luck{o, u}) : B.State}
  {==}

def fault(+x: B.Site, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> Bool:
  Bool.not(B.all_modelled(B.tiles_of(Tb.made(Five.five(), c, s))) && B.apart(B.places_of(x))) || B.dock_short(x, B.Luck{o, u})

def no_fault(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {fault(outside(c, s), o, u, c, s) == False{} : Bool}:
  {==}

def live(+x: B.Site, +t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{B.plant_of(x, t, B.Luck{o, u}), B.start(x, B.Luck{o, u}, fault(x, o, u, c, s))}

def goal(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), F.new_state(B.Luck{o, u})}

def live_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {live(outside(c, s), t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}:
  %Equal.sym(B.Plant, B.plant_of(outside(c, s), t, B.Luck{o, u}), F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), compiled(t, o, u, c, s)) :
    {B.Live{_, B.start(outside(c, s), B.Luck{o, u}, fault(outside(c, s), o, u, c, s))} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(Bool, fault(outside(c, s), o, u, c, s), False{}, no_fault(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), B.start(outside(c, s), B.Luck{o, u}, _)} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(B.State, B.start(outside(c, s), B.Luck{o, u}, False{}), F.new_state(B.Luck{o, u}), begun(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), _} == goal(t, o, u, c, s) : B.Live}
  {==}

# The whole print at the start, for every timing, luck and supply.
law init_is:
  for +t: M.Timing
  for l: B.Luck
  for +c: R.Rate
  for +s: R.Rate
  {K.begin(Five.five(), c, s, t, l) == B.Live{F.plant(t, l, R.per_tick(c), R.per_tick(s)), F.new_state(l)} : B.Live}

def init_is(t, l, c, s):
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(B.Site, B.site(Tb.made(Five.five(), c, s)), outside(c, s), site_is(c, s)) : {live(_, t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}
      live_is(t, o, u, c, s)
'''.replace('ORDER',order)
open('model/FiveStart.bend','w').write(S+src)
