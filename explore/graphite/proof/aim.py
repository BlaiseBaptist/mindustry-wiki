"""Writes model/PressAim.bend: FloorSite's count of working machines, but a belt counts only
for the machine it points at. Bodies that don't change are taken from model/FloorSite.bend.

  python3 explore/graphite/proof/aim.py > model/PressAim.bend
"""
import os, re
here = os.path.dirname(os.path.abspath(__file__))
site = open(os.path.join(here, '../../../model/FloorSite.bend')).read()


def body(name):
    i = site.index(f'\ndef {name}(') + 1
    j = site.index('\n\n', i)
    return site[i:j]


OWN = {'ways_ok', 'parts_ok', 'ring_ok', 'stacks_ok', 'trays_ok', 'cells_fine', 'fed_one', 'fed', 'judge', 'count_le',
       'fed_none', 'fed_app', 'clear', 'off_tile', 'part_ok', 'fresh_fine', 'Yes', 'nth_by', 'drop_by', 'cons_by', 'permute_by'}
names = set(re.findall(r'^(?:def|law) (\w+)', site, re.M))


def port(text):
    return re.sub(r'(?<![\w.])(\w+)(?=\()', lambda m: 'S.' + m.group(1) if m.group(1) in names - OWN else m.group(1), text)


def take(name):
    return port(body(name))


ROTS = ['East', 'North', 'West', 'South']
BLOCKS = re.findall(r'case G\.(\w+)\{', body('part_ok'))
BELTS = ['Conveyor', 'Titanium', 'Armored']
O = []
put = O.append
put('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorKind.bend as K
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as S
import ./FloorStill.bend as F
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P

# A machine beside a belt that doesn't point at it gets nothing from that belt. So the
# machines that may work are at most those that a carrying block other than a belt touches
# or a belt points at. FloorSite has it without the direction; this file is written from it
# by explore/graphite/proof/aim.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Ways that lead to k only in other directions than rot ----

def aside_way(w: B.Way, +k: Nat, +rot: Game.Rot) -> Bool:
  match w:
    case B.Way{j, d}:
      Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))

def aside(ws: +List<B.Way>, +k: Nat, +rot: Game.Rot) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{w, r}:
      Bool.and(aside_way(w, k, rot), aside(r, k, rot))

def aside_at(w: Maybe<&2, B.Way>, +k: Nat, +rot: Game.Rot) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      aside_way(v, k, rot)
''')
put('''def nth_by(ws: +List<B.Way>, n: Nat, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(aside_at(B.nth(ws, n), k, rot)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      R.and_l(aside_way(B.Way{j, d}, k, rot), True{}, y)
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_l(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y)
        case 1n+p:
          nth_by(B.Way{j2, d2} <> r, p, k, rot, R.and_r(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y))

def drop_by(ws: +List<B.Way>, n: Nat, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(aside(B.drop(ws, n), k, rot)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+j, +d}, Nil{}}:
      {==}
    case Con{B.Way{+j, +d}, Con{B.Way{+j2, +d2}, +r}}:
      match n:
        case 0n:
          R.and_r(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y)
        case 1n++p:
          R.and_i(aside_way(B.Way{j, d}, k, rot), aside(B.drop(B.Way{j2, d2} <> r, p), k, rot), R.and_l(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y),
            drop_by(B.Way{j2, d2} <> r, p, k, rot, R.and_r(aside_way(B.Way{j, d}, k, rot), aside(B.Way{j2, d2} <> r, k, rot), y)))

def cons_by(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +k: Nat, +rot: Game.Rot, a: Yes(aside_at(w, k, rot)), +y: Yes(aside(ws, k, rot))) -> Yes(aside(B.cons_way(w, ws), k, rot)):
  match w:
    case None{}:
      y
    case Some{+v}:
      R.and_i(aside_way(v, k, rot), aside(ws, k, rot), a, y)

def permute_by(cs: +List<Nat>, +ws: +List<B.Way>, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(aside(B.permute(cs, ws), k, rot)):
  match cs:
    case Nil{}:
      y
    case Con{+c, +r}:
      cons_by(B.nth(ws, c), B.permute(r, B.drop(ws, c)), k, rot, nth_by(ws, c, k, rot, y), permute_by(r, B.drop(ws, c), k, rot, drop_by(ws, c, k, rot, y)))

def bare_or(b: Bool, y: Yes(Bool.or(b, False{}))) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      y

# The way that is entered last wins, if it goes the way the belt points.
def pick_set(f: B.Four, d: Game.Rot, rot: Game.Rot, +j: Nat, +k: Nat, a: Yes(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))), y: Yes(F.off(k, B.pick4(f, rot)))) -> Yes(F.off(k, B.pick4(B.set4(f, d, j), rot))):
  match f d rot:''')
for d in ROTS:
    for r in ROTS:
        put(f'    case B.Four{{e, n, w, s}} Game.{d}{{}} Game.{r}{{}}:\n      ' + ('bare_or(F.off(k, Some{j}), a)' if d == r else 'y'))
put('''
def pick_by(ws: +List<B.Way>, +k: Nat, +rot: Game.Rot, +y: Yes(aside(ws, k, rot))) -> Yes(F.off(k, B.pick4(B.four(ws), rot))):
  match ws:
    case Nil{}:
      no_pick(rot, k)
    case Con{B.Way{+j, +d}, +r}:
      pick_set(B.four(r), d, rot, j, k, R.and_l(aside_way(B.Way{j, d}, k, rot), aside(r, k, rot), y), pick_by(r, k, rot, R.and_r(aside_way(B.Way{j, d}, k, rot), aside(r, k, rot), y)))

# ---- Tiles ----

# p touches q on the side p points to.
def aims_side(s: Maybe<&2, Game.Rot>, +rot: Game.Rot) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{d}:
      P.same_rot(d, rot)

def aims(p: G.Tile, q: G.Tile, +rot: Game.Rot) -> Bool:
  aims_side(G.touching(p, q), rot)

def spares(p: G.Tile, q: Maybe<&2, G.Tile>, +rot: Game.Rot) -> Bool:
  match q:
    case None{}:
      True{}
    case Some{t}:
      Bool.not(aims(p, t, rot))

def way_by(side: Maybe<&2, Game.Rot>, +j: Nat, +rest: +List<B.Way>, +k: Nat, +rot: Game.Rot, a: Yes(Bool.or(Bool.not(aims_side(side, rot)), F.off(k, Some{j}))), +y: Yes(aside(rest, k, rot))) -> Yes(aside(B.way_if(side, j, rest), k, rot)):
  match side:
    case None{}:
      y
    case Some{+d}:
      R.and_i(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot))), aside(rest, k, rot),
        T.either(Bool.not(P.same_rot(d, rot)), F.off(k, Some{j}), Yes(Bool.or(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)))), a,
          u => T.or_r(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)), u), v => T.or_l(F.off(k, Some{j}), Bool.not(P.same_rot(d, rot)), v)), y)

def near_past(qs: +List<G.Tile>, +j: Nat, +p: G.Tile, +k: Nat, +rot: Game.Rot, +l: Yes(Nat.is_lt(k, j))) -> Yes(aside(G.near(qs, j, p), k, rot)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      way_by(G.touching(p, q), j, G.near(r, 1n+j, p), k, rot, T.or_r(Bool.not(aims(p, q, rot)), F.off(k, Some{j}), S.later(j, k, l)),
        near_past(r, 1n+j, p, k, rot, A.lt_trans(k, j, 1n+j, l, A.lt_succ(j))))

def near_by(qs: +List<G.Tile>, +j: Nat, k2: Nat, +p: G.Tile, +rot: Game.Rot, +u: Yes(spares(p, List.get(&2, G.Tile, qs, k2), rot))) -> Yes(aside(G.near(qs, j, p), Nat.add(k2, j), rot)):
  match qs k2:
    case Nil{} k2:
      {==}
    case Con{+q, +r} 0n:
      way_by(G.touching(p, q), j, G.near(r, 1n+j, p), j, rot, T.or_l(Bool.not(aims(p, q, rot)), F.off(j, Some{j}), u), near_past(r, 1n+j, p, j, rot, A.lt_succ(j)))
    case Con{+q, +r} 1n++i:
      way_by(G.touching(p, q), j, G.near(r, 1n+j, p), 1n+Nat.add(i, j), rot, T.or_r(Bool.not(aims(p, q, rot)), F.off(1n+Nat.add(i, j), Some{j}), S.sooner(i, j)),
        (%A.add_succ(i, j) : Yes(aside(G.near(r, 1n+j, p), _, rot)); near_by(r, 1n+j, i, p, rot, u)))

# q hands nothing to t: it carries nothing, or doesn't touch t, or is a belt that points elsewhere.
def passes_by(+q: G.Tile, +t: G.Tile) -> Bool:
  Bool.and(G.is_belt(G.block_of(q)), Bool.not(aims(q, t, G.rot_of(q))))

def off_tile(+q: G.Tile, +t: G.Tile) -> Bool:
  Bool.or(Bool.not(L.is_port(G.block_of(q))), Bool.or(S.misses(q, t), passes_by(q, t)))
''')
put(take('clear'))
put('''
# ---- The parts and cells ----

# What the ways of a block come to.
def tame(+b: G.Block, +rot: Game.Rot, +ws: +List<B.Way>, +k: Nat) -> Bool:
  Bool.or(Bool.not(L.is_port(b)), Bool.or(F.off_ways(ws, k), Bool.and(G.is_belt(b), F.off(k, B.pick4(B.four(ws), rot)))))

def ways_ok(+t: G.Tile, +q: G.Tile, +cs: +List<Nat>, +ps: +List<G.Tile>, +k: Nat, +e: {List.get(&2, G.Tile, ps, k) == Some{q} : Maybe<&2, G.Tile>}, +o: Yes(off_tile(t, q))) ->
    Yes(tame(G.block_of(t), G.rot_of(t), B.permute(cs, G.near(ps, 0n, t)), k)):
  +n = {Bool.not(L.is_port(G.block_of(t))) : Bool}
  +rot = {G.rot_of(t) : Game.Rot}
  +ws = {B.permute(cs, G.near(ps, 0n, t)) : +List<B.Way>}
  +g = {F.off_ways(ws, k) : Bool}
  +h = {Bool.and(G.is_belt(G.block_of(t)), F.off(k, B.pick4(B.four(ws), rot))) : Bool}
  T.either(n, Bool.or(S.misses(t, q), passes_by(t, q)), Yes(Bool.or(n, Bool.or(g, h))), o,
    a => T.or_l(n, Bool.or(g, h), a),
    b => T.or_r(n, Bool.or(g, h), T.either(S.misses(t, q), passes_by(t, q), Yes(Bool.or(g, h)), b,
      +c => T.or_l(g, h, S.permute_off(cs, G.near(ps, 0n, t), k,
        (%A.add_zero(k) : Yes(F.off_ways(G.near(ps, 0n, t), _)); S.near_off(ps, 0n, k, t, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(S.misses_at(t, _)); c))))),
      +c => T.or_r(g, h, R.and_i(G.is_belt(G.block_of(t)), F.off(k, B.pick4(B.four(ws), rot)), R.and_l(G.is_belt(G.block_of(t)), Bool.not(aims(t, q, rot)), c),
        pick_by(ws, k, rot, permute_by(cs, G.near(ps, 0n, t), k, rot,
          (%A.add_zero(k) : Yes(aside(G.near(ps, 0n, t), _, rot)); near_by(ps, 0n, k, t, rot, (%Equal.sym(Maybe<&2, G.Tile>, List.get(&2, G.Tile, ps, k), Some{q}, e) : Yes(spares(t, _, rot));
            R.and_r(G.is_belt(G.block_of(t)), Bool.not(aims(t, q, rot)), c)))))))))))

def belt_ok(+rot: Game.Rot, +ws: +List<B.Way>, +k: Nat, +y: Yes(Bool.or(F.off_ways(ws, k), F.off(k, B.pick4(B.four(ws), rot))))) -> Yes(F.off(k, B.pick4(B.four(ws), rot))):
  T.either(F.off_ways(ws, k), F.off(k, B.pick4(B.four(ws), rot)), Yes(F.off(k, B.pick4(B.four(ws), rot))), y,
    +a => F.off_pick(B.four(ws), rot, k, S.four_off(ws, k, a)), b => b)

def whole(a: Bool, +g: Bool, y: Yes(Bool.or(a, Bool.or(g, False{})))) -> Yes(Bool.or(a, g)):
  match a:
    case True{}:
      {==}
    case False{}:
      bare_or(g, y)
''')
head = body('part_ok')
head = head[:head.index('  match b:')].replace('Yes(Bool.or(Bool.not(L.is_port(b)), F.off_ways(ws, k)))', 'Yes(tame(b, rot, ws, k))').replace('b: G.Block', '+b: G.Block').replace('++b', '+b')
put(port(head) + '  match b:')
for b in BLOCKS:
    if b == 'Factory':
        put('    case G.Factory{+mk}:\n      S.oven_ok(tm, mk, on, ws, k)')
    elif b in BELTS:
        put(f'    case G.{b}{{}}:\n      belt_ok(rot, ws, k, y)')
    else:
        put(f'    case G.{b}{{}}:\n      S.part_ok(G.{b}{{}}, rot, it, t, r, tm, ps, i, on, ws, k, u, whole(Bool.not(L.is_port(G.{b}{{}})), F.off_ways(ws, k), y))')
put('')
head = body('fresh_fine')
head = head[:head.index('  match b:')].replace('Yes(Bool.or(Bool.not(L.is_port(b)), F.off_ways(ws, k)))', 'Yes(tame(b, rot, ws, k))')
put(port(head) + '  match b:')
for b in BLOCKS:
    if b == 'Factory':
        put('    case G.Factory{+mk}:\n      S.fresh_fine(G.Factory{mk}, rot, r, ws, used, k, g, n, h, {==})')
    elif b in BELTS:
        put(f'    case G.{b}{{}}:\n      {{==}}')
    else:
        put(f'    case G.{b}{{}}:\n      S.fresh_fine(G.{b}{{}}, rot, r, ws, used, k, g, n, h, whole(Bool.not(L.is_port(G.{b}{{}})), F.off_ways(ws, k), y))')
put('')
put('''# A tray (plastanium) is no belt that hands on in one direction only.
def tray_strict(b: G.Block, +rot: Game.Rot, +ws: +List<B.Way>, +k: Nat, t: Yes(G.stack_block(b)), y: Yes(tame(b, rot, ws, k))) -> Yes(F.off_ways(ws, k)):
  match b:''')
for b in BLOCKS:
    pat = 'G.Factory{mk}' if b == 'Factory' else f'G.{b}{{}}'
    put(f'    case {pat}:\n      ' + ('bare_or(F.off_ways(ws, k), y)' if b == 'Plastanium' else 'Empty.absurd(Yes(F.off_ways(ws, k)), M.clash(t))'))
put('''
def tray_at(t: G.Tile, +rot: Game.Rot, +ws: +List<B.Way>, +k: Nat, y: Yes(G.tray_tile(Some{t})), h: Yes(tame(G.block_of(t), rot, ws, k))) -> Yes(F.off_ways(ws, k)):
  match t:
    case G.Tile{b, x, y1, r1, item, to, links}:
      tray_strict(b, rot, ws, k, y, h)
''')
put(take('parts_ok')); put('')
ring = take('ring_ok')
a = ring.index('      T.or_no('); b = ring.index('    case Con{+t, +r} 1n+p')
ring = ring[:a] + '''      tray_at(t, G.rot_of(t), B.permute(B.row_at(os, i), G.near(ps, 0n, t)), k, y, ways_ok(t, q, B.row_at(os, i), ps, k, e, R.and_l(off_tile(t, q), clear(r, q), c)))
''' + ring[b:]
put(ring); put('')
for n in ['stacks_ok', 'trays_ok', 'cells_fine']:
    put(take(n)); put('')
put('# ---- The count ----\n')
put('# The machines among qs that some block of ps hands to.')
for n in ['fed_one', 'fed', 'judge', 'count_le', 'fed_none', 'fed_app']:
    put(take(n)); put('')
i = site.index('# The machines of a design that a carrying block touches')
tail = port(site[i:]).replace('touches, in the print or outside', 'hands to, in the print or outside')
tail = tail.replace('S.touched(', 'handed(').replace('def touched(', 'def handed(').replace('touched(d)', 'handed(d)').replace('S.busy_touched', 'busy_handed').replace('busy_touched', 'busy_handed')
tail = tail.replace('THE MACHINES THAT MAY WORK STAND BESIDE A CARRYING BLOCK', 'THE MACHINES THAT MAY WORK ARE HANDED TO')
put(tail.rstrip())
text = '\n'.join(O).replace('\n\n\n', '\n\n') + '\n'
nopick = '''def no_pick(rot: Game.Rot, +k: Nat) -> Yes(F.off(k, B.pick4(B.four(Nil{}), rot))):
  match rot:
''' + ''.join(f'    case Game.{r}{{}}:\n      {{==}}\n' for r in ROTS) + '\n'
text = text.replace('def pick_by(', nopick + 'def pick_by(', 1)
print(text, end='')
