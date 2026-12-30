import re
b=open('/root/w/gen/board.py').read()
if 'def raw(args)' in b:
    a=b.index('# raw\n'); e=b.index('# ---- The state in the proof')
    b=b[:a]+"S+='''"+b[e:]
    b=b.replace("import ./FourSmelters.bend as Four\n","").replace("import ./KeepUp.bend as K\n","")
    open('/root/w/gen/board.py','w').write(b)
F=open('/home/user/mindustry-wiki/model/FourBoard.bend').read()
m=F[F.index('def site() ->'):]; m=m[m.index('[')+1:m.index(']\n\n')]
tiles=re.findall(r'B\.Tile\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\}',m); assert len(tiles)==17
W={'E':'East','N':'North','W':'West','S':'South'}
def ways(s): return '['+', '.join(f'B.Way{{{w[:-1]}n, Game.{W[w[-1]]}{{}}}}' for w in s.split())+']'
near={0:'1N 4E 6E 8N',1:'0S 3E 6S 8W 10W',2:'3N 5W 7W 9N',3:'1W 2S 7S 9E',4:'0W 5E 6N',5:'2E 4W 7N',6:'0W 1N 4S 7E',7:'2E 3N 5S 6W',8:'0S 1E 10N 15W',9:'2S 3W 16E',11:'12E 13S',12:'11W 14S',13:'11N 14E',14:'12N 13W'}
lit='0 1 2 3 10 11 12'.split()
on='['+', '.join('True{}' if str(k) in lit else 'False{}' for k in range(17))+']'
on0='['+', '.join('True{}' if k in(10,11,12) else 'False{}' for k in range(17))+']'
rows='['+', '.join('B.Row{[%s]}'%({0:'10n',2:'10n',3:'10n',10:'0n, 2n, 3n'}.get(k,'')) for k in range(17))+']'
pt={0:'F.oven(t, NE)',1:'F.oven(t, NE)',2:'F.oven(t, NE)',3:'F.oven(t, NE)',4:'F.end(NE)',5:'F.end(NE)',
 6:'B.Gate{B.Under{}, None{}, FO}',7:'B.Gate{B.Under{}, None{}, FO}',8:'F.road(F.fast(), Game.West{}, FO)',9:'F.road(F.fast(), Game.East{}, FO)',10:'B.Fixed{}',
 11:'F.link(4n, NE)',12:'F.link(5n, NE)',13:'F.road(F.slow(), Game.North{}, FO)',14:'F.road(F.slow(), Game.North{}, FO)',15:'B.Sink{}',16:'B.Sink{}'}
S='''import Base
import ./Blocks.bend as B
import ./FourBoard.bend as F
import ./FourSmelters.bend as Four
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb

# The 24-tile print with four smelters starts as the plant and the state of
# FourBoard, for every timing, luck and supply. In stages: the site, its power,
# each block, each cell.

def outside(+c: R.Rate, +s: R.Rate) -> B.Site:
  B.Site{F.site(), [B.Feed{Some{11n}, Game.North{}, 13n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{12n}, Game.North{}, 14n, M.Sand{}, R.per_tick(s)}], [10n], [11n, 12n]}

def site_is(+c: R.Rate, +s: R.Rate) -> {B.site(Tb.made(Four.four(), c, s)) == outside(c, s) : B.Site}:
  {==}

# ---- Power ----

def rows() -> +List<B.Row>:
  ROWS

def on0() -> +List<Bool>:
  ON0

def on() -> +List<Bool>:
  ON1

def rows_are() -> {B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())) == rows() : +List<B.Row>}:
  {==}

def first_are() -> {B.lit_first(F.site(), 0n, [10n], [11n, 12n], rows()) == on0() : +List<Bool>}:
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
  B.spread(B.members(F.site()), F.site(), ws, B.lit_first(F.site(), 0n, [10n], [11n, 12n], ws))

def members_are() -> {B.members(F.site()) == 9n : Nat}:
  {==}

def power_is() -> {B.power(F.site(), [10n], [11n, 12n]) == on() : +List<Bool>}:
  %Equal.sym(+List<B.Row>, B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())), rows(), rows_are()) : {lit(_) == on() : +List<Bool>}
  %Equal.sym(+List<Bool>, B.lit_first(F.site(), 0n, [10n], [11n, 12n], rows()), on0(), first_are()) : {B.spread(B.members(F.site()), F.site(), rows(), _) == on() : +List<Bool>}
  %Equal.sym(Nat, B.members(F.site()), 9n, members_are()) : {B.spread(_, F.site(), rows(), on0()) == on() : +List<Bool>}
  spreads(8n)

# ---- The parts, one by one ----

def part(+x: B.Tile, +k: Nat, +t: M.Timing, +o: +List<B.Row>, +ws: +List<B.Way>) -> B.Part:
  B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, F.site(), k, B.bool_at(on(), k), B.permute(B.row_at(o, k), ws))

def grown(+x: B.Tile, +xs: +List<B.Tile>, +k: Nat, +t: M.Timing, +o: +List<B.Row>, +ws: +List<B.Way>, +p: B.Part, +ps: +List<B.Part>, +n: {B.near(F.site(), 0n, x) == ws : +List<B.Way>},
  +h: {part(x, k, t, o, ws) == p : B.Part}, +r: {B.parts(xs, 1n+k, F.site(), t, on(), o) == ps : +List<B.Part>}) -> {B.parts(x <> xs, k, F.site(), t, on(), o) == p <> ps : +List<B.Part>}:
  %h : {B.parts(x <> xs, k, F.site(), t, on(), o) == _ <> ps : +List<B.Part>}
  %r : {B.parts(x <> xs, k, F.site(), t, on(), o) == part(x, k, t, o, ws) <> _ : +List<B.Part>}
  %n : {B.parts(x <> xs, k, F.site(), t, on(), o) == part(x, k, t, o, _) <> B.parts(xs, 1n+k, F.site(), t, on(), o) : +List<B.Part>}
  {==}

def fresh(+x: B.Tile, +k: Nat, +o: +List<B.Row>, +u: +List<B.Row>, +ws: +List<B.Way>) -> B.Cell:
  B.fresh(B.block_of(x), B.rot_of(x), B.permute(B.row_at(o, k), ws), B.row_at(u, k))

'''.replace('ROWS',rows).replace('ON0',on0).replace('ON1',on)
st='''[F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}]'''[1:-1].split(', ')
nr=lambda k: ways(near[k]) if k in near else f'B.near(F.site(), 0n, tile{k}())'
for k,t in enumerate(tiles):
    S+=f'def tile{k}() -> B.Tile:\n  {t}\n\n'
for k in near: S+=f'def near{k}() -> {{B.near(F.site(), 0n, tile{k}()) == {ways(near[k])} : +List<B.Way>}}:\n  {{==}}\n\n'
P={}
for k in range(17):
    ne=f'B.permute(B.row_at(o, {k}n), {nr(k)})'; plain=f'B.four({nr(k)})'
    P[k]=pt[k].replace('NE',ne).replace('FO',plain)
    S+=f'def part{k}(t: M.Timing, +o: +List<B.Row>) -> {{part(tile{k}(), {k}n, t, o, {nr(k)}) == {P[k]} : B.Part}}:\n'
    if 'FO' in pt[k]:
        S+=f'  %Lu.sides_same(B.row_at(o, {k}n), {nr(k)}, {{==}}) : {{part(tile{k}(), {k}n, t, o, {nr(k)}) == {pt[k].replace("FO","_")} : B.Part}}\n  {{==}}\n\n'
    elif 'oven' in pt[k]:
        S+='  match t:\n    case M.Float{}:\n      {==}\n    case M.Nominal{}:\n      {==}\n\n'
    else: S+='  {==}\n\n'
for k in range(16,-1,-1):
    rest='['+', '.join(f'tile{j}()' for j in range(k+1,17))+']'; ps='['+', '.join(P[j] for j in range(k+1,17))+']'
    r=f'parts{k+1}(t, o)' if k<16 else '{==}'
    n=f'near{k}()' if k in near else '{==}'
    S+=f'def parts{k}(+t: M.Timing, +o: +List<B.Row>) -> {{B.parts(tile{k}() <> {rest}, {k}n, F.site(), t, on(), o) == {P[k]} <> {ps} : +List<B.Part>}}:\n  grown(tile{k}(), {rest}, {k}n, t, o, {nr(k)}, {P[k]}, {ps}, {n}, part{k}(t, o), {r})\n\n'
for k in range(17):
    rest='['+', '.join(f'tile{j}()' for j in range(k,17))+']'
rs=lambda k:'['+', '.join(f'tile{j}()' for j in range(k,17))+']'
cs=lambda k:'['+', '.join(st[k:])+']'
S+='''def cell_on(+c: B.Cell, +d: B.Cell, +xs: +List<B.Cell>, +ys: +List<B.Cell>, +h: {c == d : B.Cell}, +r: {xs == ys : +List<B.Cell>}) -> {c <> xs == d <> ys : +List<B.Cell>}:
  %h : {c <> xs == _ <> ys : +List<B.Cell>}
  %r : {c <> xs == c <> _ : +List<B.Cell>}
  {==}

'''
S+='def cells17(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([], 17n, F.site(), o, u) == [] : +List<B.Cell>}:\n  {==}\n\n'
for k in range(16,-1,-1):
    c=f'B.fresh(B.block_of(tile{k}()), B.rot_of(tile{k}()), B.permute(B.row_at(o, {k}n), B.near(F.site(), 0n, tile{k}())), B.row_at(u, {k}n))'
    S+=f'def cells{k}(+o: +List<B.Row>, +u: +List<B.Row>) -> {{B.cells({rs(k)}, {k}n, F.site(), o, u) == {cs(k)} : +List<B.Cell>}}:\n  cell_on({c}, {st[k]}, B.cells({rs(k+1)}, {k+1}n, F.site(), o, u), {cs(k+1)}, {{==}}, cells{k+1}(o, u))\n\n'
S+='''# ---- All of it ----

def feeds(+c: R.Rate, +s: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{11n}, Game.North{}, 13n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{12n}, Game.North{}, 14n, M.Sand{}, R.per_tick(s)}]

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {B.plant_of(outside(c, s), t, B.Luck{o, u}) == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}:
  %Equal.sym(+List<Bool>, B.power(F.site(), [10n], [11n, 12n]), on(), power_is()) :
    {B.Plant{B.trays(B.has_tray(F.site()), B.parts(F.site(), 0n, F.site(), t, _, o), F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  %Equal.sym(+List<B.Part>, B.parts(F.site(), 0n, F.site(), t, on(), o), F.parts(t, B.Luck{o, u}), parts0(t, o)) :
    {B.Plant{B.trays(B.has_tray(F.site()), _, F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  {==}

def order_is() -> {B.order(F.site(), 0n) == [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n] : +List<Nat>}:
  {==}

def begun(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {B.start(outside(c, s), B.Luck{o, u}, False{}) == F.new_state() : B.State}:
  %Equal.sym(+List<B.Cell>, B.cells(F.site(), 0n, F.site(), o, u), CELLS, cells0(o, u)) :
    {B.State{_, B.order(F.site(), 0n), [0n, 0n], 0n, False{}, False{}} == F.new_state() : B.State}
  %Equal.sym(+List<Nat>, B.order(F.site(), 0n), [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n], order_is()) :
    {B.State{CELLS, _, [0n, 0n], 0n, False{}, False{}} == F.new_state() : B.State}
  {==}

def no_fault(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}) == False{} : Bool}:
  {==}

def live(+x: B.Site, +t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{B.plant_of(x, t, B.Luck{o, u}), B.start(x, B.Luck{o, u}, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(x))) || B.dock_short(x, B.Luck{o, u}))}

def goal(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), F.new_state()}

def live_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {live(outside(c, s), t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}:
  %Equal.sym(B.Plant, B.plant_of(outside(c, s), t, B.Luck{o, u}), F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), compiled(t, o, u, c, s)) :
    {B.Live{_, B.start(outside(c, s), B.Luck{o, u}, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}))} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(Bool, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}), False{}, no_fault(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), B.start(outside(c, s), B.Luck{o, u}, _)} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(B.State, B.start(outside(c, s), B.Luck{o, u}, False{}), F.new_state(), begun(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), _} == goal(t, o, u, c, s) : B.Live}
  {==}

# The whole print at the start, for every timing, luck and supply.
law init_is:
  for +t: M.Timing
  for l: B.Luck
  for +c: R.Rate
  for +s: R.Rate
  {K.begin(Four.four(), c, s, t, l) == B.Live{F.plant(t, l, R.per_tick(c), R.per_tick(s)), F.new_state()} : B.Live}

def init_is(t, l, c, s):
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(B.Site, B.site(Tb.made(Four.four(), c, s)), outside(c, s), site_is(c, s)) : {live(_, t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}
      live_is(t, o, u, c, s)
'''.replace('CELLS',cs(0))
open('/home/user/mindustry-wiki/model/FourStart.bend','w').write(S)
