"""Writes tries.src: when the unloader finds a coal or a graphite to move.

  python3 explore/graphite/proof/tries.py > explore/graphite/proof/tries.src
"""
from itertools import product
ORDERS = ['XYZ', 'XZY', 'YXZ', 'YZX', 'ZXY', 'ZYX']
B2 = ['True', 'False']
O = []
put = O.append
put('''#include trio.inc
import ./PressPick.bend as Pi

# Whether the unloader of the three-press print finds a coal or a graphite it can move, and
# how it sees its neighbours then. Written by explore/graphite/proof/tries.py and pre.py.

#= Used = +us: Nat, +ux: Nat, +uy: Nat
#= used = us, ux, uy
#= Gr = G.Grain{30n, 10n, 3n}

# The sorter, press B and press C as the unloader keeps them, in any order.
def partners(+o: Ra.Order3, $Used) -> +List<B.Partner>:
  Ra.three(o, B.Partner, B.Partner{5n, Game.South{}, us}, B.Partner{1n, Game.West{}, ux}, B.Partner{2n, Game.East{}, uy})

#= Sv = +to: Nat, +dir: Game.Rot, +used: Nat, +load: Nat
#= S1 = B.Stat{s1, d1, k1, l1, False{}, tb || tc}
#= S2 = B.Stat{s2, d2, k2, l2, gb, tb}
#= S3 = B.Stat{s3, d3, k3, l3, gc, tc}
#= Three = +s1: Nat, +d1: Game.Rot, +k1: Nat, +l1: Nat, +s2: Nat, +d2: Game.Rot, +k2: Nat, +l2: Nat, +s3: Nat, +d3: Game.Rot, +k3: Nat, +l3: Nat
#= three = s1, d1, k1, l1, s2, d2, k2, l2, s3, d3, k3, l3
''')
put('def coal_table(o: Ra.Order3, gb: Bool, gc: Bool, tb: Bool, tc: Bool, $Three) -> {B.distinct(Ra.three(o, B.Stat, $S1, $S2, $S3), False{}, False{}) == (tb || tc) && (gb || gc) : Bool}:\n  match o gb gc tb tc:')
for o, *v in product(ORDERS, B2, B2, B2, B2):
    put(f'    case Ra.{o}{{}} ' + ' '.join(x + '{}' for x in v) + ':\n      {==}')
put('''
#= M1 = B.Stat{s1, d1, k1, l1, False{}, ts}
#= M2 = B.Stat{s2, d2, k2, l2, gb, False{}}
#= M3 = B.Stat{s3, d3, k3, l3, gc, False{}}''')
put('def made_table(o: Ra.Order3, gb: Bool, gc: Bool, ts: Bool, $Three) -> {B.distinct(Ra.three(o, B.Stat, $M1, $M2, $M3), False{}, False{}) == ts && (gb || gc) : Bool}:\n  match o gb gc ts:')
for o, *v in product(ORDERS, B2, B2, B2):
    put(f'    case Ra.{o}{{}} ' + ' '.join(x + '{}' for x in v) + ':\n      {==}')
ACC = lambda i: f'G.accepts(3n, $Pt, $Cs, Some{{5n}}, G.part_at($Pt, Some{{5n}}), G.cell_at($Cs, Some{{5n}}), Game.South{{}}, B.plain(6n), {i}n)'
some = lambda a: f'Bool.not(Nat.is_eq({a}, 0n))'
G1 = 'G.taken(G.guard(room(a1), oven(1n+a1, m1, p1, t1)))'
G2 = 'G.taken(G.guard(room(a2), oven(1n+a2, m2, p2, t2)))'
st = lambda s, x, y: f'Ra.three(o, B.Stat, B.Stat{{5n, Game.South{{}}, us, 0n, False{{}}, {s}}}, {x}, {y})'
raw = st(ACC(1), f'B.Stat{{1n, Game.West{{}}, ux, Nat.mul(3n, a1), {some("a1")}, {G1}}}', f'B.Stat{{2n, Game.East{{}}, uy, Nat.mul(3n, a2), {some("a2")}, {G2}}}')
HX, HY = 'Pi.holds(1n, Game.West{}, ux, a1)', 'Pi.holds(2n, Game.East{}, uy, a2)'
fine = st('room(a1) || room(a2)', HX, HY)
MX, MY = 'Pi.made(1n, Game.West{}, ux, m1)', 'Pi.made(2n, Game.East{}, uy, m2)'
STATS = lambda i: f'G.stats(partners(o, $used), $Pt, $Cs, 6n, {i}n, $Gr)'
hd = lambda o: ''.join(f'    case Ra.{x}{{}}:\n      {{==}}\n' for x in ORDERS)
put(f'''
def taken_guard(b: Bool, +c: G.Cell) -> {{G.taken(G.guard(b, c)) == b : Bool}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def coal_seen(o: Ra.Order3, $Used, $PlantT, $All3) -> {{{STATS(1)} == {raw} : +List<B.Stat>}}:
  match o:
{hd(0)}
def coal_stats(+o: Ra.Order3, $Used, $PlantT, $All3) -> {{{STATS(1)} == {fine} : +List<B.Stat>}}:
  %Tr.takes_coal($plantT, $all3) : {{{STATS(1)} == {st('_', HX, HY)} : +List<B.Stat>}}
  %taken_guard(room(a1), oven(1n+a1, m1, p1, t1)) : {{{STATS(1)} == {st(ACC(1), f'B.Stat{{1n, Game.West{{}}, ux, Nat.mul(3n, a1), {some("a1")}, _}}', HY)} : +List<B.Stat>}}
  %taken_guard(room(a2), oven(1n+a2, m2, p2, t2)) : {{{STATS(1)} == {st(ACC(1), f'B.Stat{{1n, Game.West{{}}, ux, Nat.mul(3n, a1), {some("a1")}, {G1}}}', f'B.Stat{{2n, Game.East{{}}, uy, Nat.mul(3n, a2), {some("a2")}, _}}')} : +List<B.Stat>}}
  coal_seen(o, $used, $plantT, $all3)

def made_seen(o: Ra.Order3, $Used, $PlantT, $All3) -> {{{STATS(0)} == {st(ACC(0), MX, MY)} : +List<B.Stat>}}:
  match o:
{hd(0)}
def made_stats(+o: Ra.Order3, $Used, $PlantT, $All3) -> {{{STATS(0)} == {st('roomy(v, low8)', MX, MY)} : +List<B.Stat>}}:
  %Tr.takes_made($plantT, $all3) : {{{STATS(0)} == {st('_', MX, MY)} : +List<B.Stat>}}
  made_seen(o, $used, $plantT, $all3)

# ---- What a try comes to ----

def can_coal(+a1: Nat, +a2: Nat) -> Bool:
  (room(a1) || room(a2)) && ({some('a1')} || {some('a2')})

def can_made(+v: P.Ride, +low8: U32, +m1: Nat, +m2: Nat) -> Bool:
  roomy(v, low8) && ({some('m1')} || {some('m2')})

#= Fine = {fine}
#= FineM = {st('roomy(v, low8)', MX, MY)}
def coal_try(+o: Ra.Order3, $Used, $PlantT, $All3) -> {{G.try(partners(o, $used), $Pt, $Cs, 6n, 1n, $Gr) == G.chosen(can_coal(a1, a2), 1n, $Fine) : Maybe<&2, G.Chosen>}}:
  %Equal.sym(+List<B.Stat>, {STATS(1)}, $Fine, coal_stats(o, $used, $plantT, $all3)) : {{G.chosen(B.distinct(_, False{{}}, False{{}}), 1n, _) == G.chosen(can_coal(a1, a2), 1n, $Fine) : Maybe<&2, G.Chosen>}}
  %Equal.sym(Bool, B.distinct($Fine, False{{}}, False{{}}), can_coal(a1, a2), coal_table(o, {some('a1')}, {some('a2')}, room(a1), room(a2), 5n, Game.South{{}}, us, 0n, 1n, Game.West{{}}, ux, Nat.mul(3n, a1), 2n, Game.East{{}}, uy, Nat.mul(3n, a2))) :
    {{G.chosen(_, 1n, $Fine) == G.chosen(can_coal(a1, a2), 1n, $Fine) : Maybe<&2, G.Chosen>}}
  {{==}}

def made_try(+o: Ra.Order3, $Used, $PlantT, $All3) -> {{G.try(partners(o, $used), $Pt, $Cs, 6n, 0n, $Gr) == G.chosen(can_made(v, low8, m1, m2), 0n, $FineM) : Maybe<&2, G.Chosen>}}:
  %Equal.sym(+List<B.Stat>, {STATS(0)}, $FineM, made_stats(o, $used, $plantT, $all3)) : {{G.chosen(B.distinct(_, False{{}}, False{{}}), 0n, _) == G.chosen(can_made(v, low8, m1, m2), 0n, $FineM) : Maybe<&2, G.Chosen>}}
  %Equal.sym(Bool, B.distinct($FineM, False{{}}, False{{}}), can_made(v, low8, m1, m2), made_table(o, {some('m1')}, {some('m2')}, roomy(v, low8), 5n, Game.South{{}}, us, 0n, 1n, Game.West{{}}, ux, Nat.mul(3n, m1), 2n, Game.East{{}}, uy, Nat.mul(3n, m2))) :
    {{G.chosen(_, 0n, $FineM) == G.chosen(can_made(v, low8, m1, m2), 0n, $FineM) : Maybe<&2, G.Chosen>}}
  {{==}}
''')
print('\n'.join(O))
