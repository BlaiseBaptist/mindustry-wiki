"""lift.py : writes model/LastCrossSite.bend and model/LastCrossLone.bend.
The laws on the site of a strip (LastPlaced, LastFits, LastBoarded, LastHeld, LastLone, LastBright, LastStrip) ask for Chain.All,
that is Chain.World and "every bridge outside has a link that holds". A print with a crossed inlet has only the first. This script
copies the laws that pass that premise on and puts `Lay` (World, and each block at a place of the strip) in its place."""
import glob, re, sys
defs, imp, order = {}, {}, {}
for f in glob.glob('model/*.bend'):
    n = f[6:-5]; s = open(f).read()
    imp[n] = {a: m for m, a in re.findall(r'^import \./(\w+)\.bend as (\w+)', s, re.M)}; order[n] = []
    for m in re.finditer(r'^(?:def|type) (\w+)[\s\S]*?(?=^(?:def|type|law|#) |\Z)', s, re.M): defs[(n, m.group(1))] = m.group(0).rstrip() + '\n'; order[n].append(m.group(1))
ALIAS = dict(Arith='A', Blocks='B', Chain='C', ChainLoad='CL', Game='Game', Handover='H', LastBoard='K', LastCarry='R', LastCheck='V', LastEnds='N', LastFire='F', LastGive='I', LastHop='J', LastPlace='G',
    LastPlaced='Z', LastPorts='Q', LastRim='D', LastSeat='S', LastStand='T', LastStep='E', LastStride='Y', LastTake='U', LastView='W', LastWalk='X', Machine='M', PortFacts='PF', Ports='P', LastFits='Fi',
    LastBoarded='BO', LastHeld='HE', LastLone='LO', LastBright='BR', LastStrip='ST', LastShape='SH', LastCrossSite='CS', LastCrossLone='CO', SharedSize='SS', LastWorks='WO', Reach='Re', Flow='Fl', Rate='Rate', RoomPlace='RP', Served='Se', Yield='Yi', OneInlet='OI', Crossed='Cr')
def alias(n): return ALIAS.get(n, n)
def args(s, i):
    d = 0
    for j in range(i, len(s)):
        if s[j] in '([{': d += 1
        if s[j] in ')]}':
            d -= 1
            if d == 0: return j
class Out:
    def __init__(o, name, known=()): o.name, o.have, o.text, o.used, o.known = name, {}, [], set(), dict(known)
    def take(o, mod, *names, **sub):
        for x in names:
            o.have[(mod, x)] = x
        for x in sorted(names, key=order[mod].index): o.text.append(o.lift(mod, x, sub))
    def lift(o, mod, x, sub):
        t = defs[(mod, x)]
        for a, b in sub.get('sub', []):
            assert a in t or not sub.get('must'), (x, a); t = t.replace(a, b)
        def far(m):
            a, y = m.group(1), m.group(2)
            if a not in imp[mod] or imp[mod][a] not in order: return m.group(0)
            n = imp[mod][a]
            if (n, y) not in defs: return alias(n) + '.' + y if n != a else m.group(0)
            return o.ref(n, y)
        t = re.sub(r'(?<![\w.])([A-Z]\w*)\.(\w+)', far, t)
        cons = set(re.findall(r'^  (\w+)\{', '\n'.join(defs[(mod, y)] for y in order[mod] if defs[(mod, y)].startswith('type')), re.M))
        head = set(re.findall(r'[(,\s+\-~@&]([a-z]\w*)\s*:', t))
        def near(m):
            y = m.group(1)
            if (mod, y) in defs and y not in head or (mod, y) in defs and m.group(2) == '(': return o.ref(mod, y) + m.group(2)
            if y in cons and m.group(2) == '{': return alias(mod) + '.' + y + '{'
            return m.group(0)
        h, b = t.split('\n', 1) if '\n' in t else (t, '')
        t = re.sub(r'(?<![\w.])([A-Za-z_]\w*)(\(|\{|(?![\w.]))', near, t)
        t = t.replace('def ' + alias(mod) + '.', 'def ')
        # the premise
        t = re.sub(r'(?<![\w.])(?:(?:Z|CS)\.)?Laid\(', o.ref('LastPlaced', 'Laid') + '(', t)
        for k in ('C.world(',):
            i = 0
            while True:
                i = t.find(k, i)
                if i < 0: break
                j = args(t, i + len(k) - 1); s = t[i:j + 1]
                m = re.search(r'laid_all\((.*)\)\)$', s)
                if m: t = t[:i] + o.ref('LastPlaced', 'laid_all') + '(' + m.group(1) + ')' + t[j + 1:]
                i += 1
        return t
    def ref(o, n, y):
        if (n, y) in o.have: return y
        if (n, y) in o.known: o.used.add(o.known[(n, y)]); return ALIAS[o.known[(n, y)]] + '.' + y
        o.used.add(n); return alias(n) + '.' + y
    def raw(o, t): o.text.append(t.strip('\n') + '\n')
    def write(o, head, more=()):
        o.text = [t.replace('LastPlaced.', 'Z.') for t in o.text]
        body = '\n'.join(o.text); al = {alias(n): n for n in list(order) + list(ALIAS)}
        us = {al[a] for a in re.findall(r'(?<![\w.])([A-Z]\w*)\.', re.sub(r'#.*', '', body)) if a in al} | set(more)
        s = 'import Base\n' + ''.join(f'import ./{n}.bend as {alias(n)}\n' for n in sorted(us)) + '\n' + head.strip('\n') + '\n\n' + body
        open(f'model/{o.name}.bend', 'w').write(s)
def run():
    
    o = Out('LastCrossSite')
    o.have.update({('LastPlaced', x): x for x in ('Laid', 'laid_all', 'laid_here', 'own_found', 'dock', 'dock_in')})
    o.raw('''# ---- The premise ----

def Laid(+v: E.Env) -> Data:
  M.Both(C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)), M.Yes(Z.all_here(B.shift(E.tiles_of(v)), E.frame(v), E.left(v), E.low(v))))

def laid_all(+v: E.Env, h: Laid(v)) -> C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)):
  (a, b) = h
  a

def laid_here(+v: E.Env, h: Laid(v)) -> M.Yes(Z.all_here(B.shift(E.tiles_of(v)), E.frame(v), E.left(v), E.low(v))):
  (a, b) = h
  b

# ---- Own blocks and inlets (LastPlaced) ----
''')
    o.take('LastPlaced', 'own_found', 'dock', 'dock_in')
    o.raw('''# ---- A bridge outside (LastWalk.Outer without its link: the block at the inlet is a bridge) ----''')
    ou = [x for x in order['LastWalk'] if re.match(r'o_(at|lt|sp|is|eye|home|seat|over)$', x)]
    o.have.update({('LastWalk', x): x for x in ('Outer', 'o_span', 'o_goal')})
    o.take('LastWalk', 'Outer', sub=[('M.Yes(Bool.not(C.no_way(B.link_way(E.site(v), t))))', 'M.Yes(C.is_span(B.block_of(u)))')], must=True)
    o.have.pop(('LastWalk', 'o_span')); o.have.pop(('LastWalk', 'o_goal'))
    o.take('LastWalk', *ou)
    w = defs[('LastWalk', 'o_way')]; w = w.replace('def o_way', 'def o_span').replace('M.Yes(Bool.not(C.no_way(B.link_way(E.site(v), t))))', 'M.Yes(C.is_span(B.block_of(u)))'); defs[('LastWalk', 'o_span')] = w
    o.take('LastWalk', 'o_span'); o.take('LastWalk', 'o_goal')
    o.raw('''# ---- What stands at the inlet of a bridge outside is a bridge ----

def beam_belt(a: Bool, +c: B.Block, +nc: {C.is_span(c) == False{} : Bool}, +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +h: {C.ext(B.belt_entry(a, c), x, y, s) == Some{t} : Maybe<&2, B.Tile>}) -> Empty:
  match a:
    case True{}:
      C.no_some(t, h)
    case False{}:
      Z.no_span(t, c, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(c, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), nc, sp)

def beam_host(u: B.Tile, -k: Nat, +rate: Rate.Rate, +x: Nat, +y: Nat, +s: Game.Rot, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +h: {C.ext(B.entry_kind(Some{B.Spot{k, u}}, s, rate), x, y, s) == Some{t} : Maybe<&2, B.Tile>}) -> M.Yes(C.is_span(B.block_of(u))):
  match u:
    case B.Tile{b, qx, qy, +rot, set, to, ls}:
      match b:
BEAM
def tile_in(m: Maybe<&2, B.Spot>, d: B.Tile) -> B.Tile:
  match m:
    case None{}:
      d
    case Some{B.Spot{k, t}}:
      t

def host_go(p: P.Inlet, +us: +List<B.Tile>, +k: Nat, +u: B.Tile, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +f: {C.find_at(us, C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{k, u}} : Maybe<&2, B.Spot>}, +h: {C.ext_in(us, p) == Some{t} : Maybe<&2, B.Tile>}) -> M.Yes(C.is_span(B.block_of(u))):
  match p:
    case P.Inlet{+x, +y, +s, i, +rate}:
      beam_host(u, k, rate, x, y, s, t, sp, (%f : {C.ext(B.entry_kind(_, s, rate), x, y, s) == Some{t} : Maybe<&2, B.Tile>}
        h))

# The same with the block that the site has there.
def host_at(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +p: P.Inlet, +l: Nat, +u: B.Tile, +t: B.Tile, +sp: M.Yes(C.is_span(B.block_of(t))), +h: {C.ext_in(B.shift(tiles), p) == Some{t} : Maybe<&2, B.Tile>}, +f: {C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>},
    st: C.Stand(tiles, ins, outs, C.in_x(p), C.in_y(p), C.in_side(p))) -> M.Yes(C.is_span(B.block_of(u))):
  (+i, h1) = st
  (+w, h2) = h1
  (eu, h3) = h2
  (eg, h4) = h3
  (o, h5) = h4
  (lt, h6) = h5
  (lo, h7) = h6
  (fu, fg) = h7
  %Equal.cong(Maybe<&2, B.Spot>, B.Tile, m => tile_in(m, w), Some{B.Spot{i, w}}, Some{B.Spot{l, u}}, Equal.trans(Maybe<&2, B.Spot>, Some{B.Spot{i, w}}, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{l, u}}, Equal.sym(Maybe<&2, B.Spot>, C.find_at(C.ground(tiles, ins, outs), C.port_cell(C.in_x(p), C.in_y(p)), 0n), Some{B.Spot{i, w}}, fg), f)) : M.Yes(C.is_span(B.block_of(_)))
  host_go(p, B.shift(tiles), i, w, t, sp, fu, h)

# ---- Where a block is found (LastPlaced.place) ----'''.replace('BEAM', beam()))
    o.have.update({('LastWalk', 'Good'): 'Good', ('LastPlaced', 'Found'): 'Found'})
    o.take('LastWalk', 'Good'); o.take('LastPlaced', 'Found')
    o.raw('''def loose(+v: E.Env, +k: Nat, +t: B.Tile, z: X.Spot, +g: X.Good(v, k, t, z)) -> Found(v, k, t):
  match z:
    case X.Sit{+s, +p}:
      (X.Sit{s, p}, g)
    case X.Oven{+q, +c}:
      (X.Oven{q, c}, g)
    case X.Out{+b, +x, +y, +s, +l, +u, +y1, +q}:
      (X.Out{b, x, y, s, l, u, y1, q}, (X.o_at(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_lt(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_sp(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_is(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_eye(v, k, t, b, x, y, s, l, u, y1, q, g),
        (X.o_home(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_seat(v, k, t, b, x, y, s, l, u, y1, q, g), (X.o_over(v, k, t, b, x, y, s, l, u, y1, q, g), X.o_span(v, k, t, b, x, y, s, l, u, y1, q, g))))))))))

def loosen(+v: E.Env, +k: Nat, +t: B.Tile, f: Z.Found(v, k, t)) -> Found(v, k, t):
  (+z, g) = f
  loose(v, k, t, z, g)

def as_out(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}, +wo: C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)),
    +b: B.Block, +sb: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, +l: Nat, +u: B.Tile, +z: Nat, +q: G.Seat, +g: E.Seated(v, l, u, z, q), +o: M.Yes(C.over_link(u, C.port_cell(C.in_x(p), C.in_y(p)))), +lo: M.Yes(B.looks_out(B.bounds(E.tiles_of(v)), C.in_x(p), C.in_y(p), C.in_side(p))),
    +fi: {C.find_at(E.site(v), C.port_cell(C.in_x(p), C.in_y(p)), 0n) == Some{B.Spot{l, u}} : Maybe<&2, B.Spot>}) -> Found(v, k, t):
  (X.Out{b, C.in_x(p), C.in_y(p), C.in_side(p), l, u, z, q}, (e, (lt, (sb, (eq, (lo, (fi, (g, (o,
    host_at(E.tiles_of(v), E.ins_of(v), E.outs_of(v), p, l, u, t, sp, ex, fi, C.stand_in(E.tiles_of(v), E.ins_of(v), E.outs_of(v), wo, n, p, ep)))))))))))

def as_dock(+v: E.Env, +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}, +wo: C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)),
    +b: B.Block, +sb: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}, h: Z.Docked(v, C.in_x(p), C.in_y(p), C.in_side(p))) -> Found(v, k, t):
  (+l, a) = h
  (+u, c) = a
  (+z, d) = c
  (+q, f) = d
  (g, j) = f
  (o, m) = j
  (lo, fi) = m
  as_out(v, k, t, e, lt, sp, n, p, ep, ex, wo, b, sb, eq, l, u, z, q, g, o, lo, fi)

def as_ext(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>},
    +b: B.Block, +sb: M.Yes(C.is_span(b)), +eq: {C.far_tile(b, C.in_x(p), C.in_y(p), C.in_side(p)) == t : B.Tile}) -> Found(v, k, t):
  as_dock(v, k, t, e, lt, sp, n, p, ep, ex, laid_all(v, la), b, sb, eq, dock_in(v, la, n, p, ep))

def by_ext(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}, x: C.Ext(C.in_x(p), C.in_y(p), C.in_side(p), t)) -> Found(v, k, t):
  match x:
    case Inl{z}:
      (+b, z1) = z
      (kb, eq) = z1
      Empty.absurd(Found(v, k, t), Z.no_span(t, b, C.spot_out(C.in_x(p), C.in_y(p), C.in_side(p), C.G1{}), B.back(C.in_side(p)), None{}, eq, C.belt_no_span(b, kb), sp))
    case Inr{z}:
      (+b, z1) = z
      (kb, eq) = z1
      as_ext(v, la, k, t, e, lt, sp, n, p, ep, ex, b, kb, eq)

def by_led(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), +n: Nat, +p: P.Inlet, +ep: C.InAt(E.ins_of(v), n, p), +ex: {C.ext_in(B.shift(E.tiles_of(v)), p) == Some{t} : Maybe<&2, B.Tile>}) -> Found(v, k, t):
  by_ext(v, la, k, t, e, lt, sp, n, p, ep, ex, C.ext_ways(p, B.shift(E.tiles_of(v)), t, ex))

def by_sort(+v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == False{} : Bool}, +sp: M.Yes(C.is_span(B.block_of(t))), h: Cr.Sort(E.tiles_of(v), E.ins_of(v), E.outs_of(v), k, t)) -> Found(v, k, t):
  match h:
    case Inl{+a}:
      loosen(v, k, t, Z.own_not(v, k, t, lt, (a, C.at_short(B.shift(E.tiles_of(v)), k, t, a))))
    case Inr{(ge, Inl{(lo, (+n, (+p, (+ep, ex))))})}:
      by_led(v, la, k, t, e, lt, sp, n, p, ep, ex)
    case Inr{(ge, Inr{Inl{Inl{a}}})}:
      loosen(v, k, t, Z.from_drain(v, k, t, sp, a))
    case Inr{(ge, Inr{Inl{Inr{a}}})}:
      loosen(v, k, t, Z.from_void(v, k, t, sp, a))
    case Inr{(ge, Inr{Inr{(hi, a)}})}:
      loosen(v, k, t, Z.from_supply(v, k, t, sp, a))

def pick(b: Bool, +v: E.Env, +la: Laid(v), +k: Nat, +t: B.Tile, +e: C.At(E.site(v), k, t), +lt: {Nat.is_lt(k, E.own(v)) == b : Bool}, +sp: M.Yes(b || C.is_span(B.block_of(t))), +nv: {C.is_void(B.block_of(t)) == False{} : Bool}) -> Found(v, k, t):
  match b:
    case True{}:
      loosen(v, k, t, own_found(v, la, k, t, e, lt, nv))
    case False{}:
      by_sort(v, la, k, t, e, lt, sp, Cr.kind(E.tiles_of(v), E.ins_of(v), E.outs_of(v), laid_all(v, la), k, t, e))
''')
    o.have.update({('LastPlaced', 'pick'): 'pick'})
    o.take('LastPlaced', 'place')
    o.raw('# ---- The view of the print fits the board that the trees start from (LastFits, LastBoarded) ----')
    o.take('LastFits', 'aim_out', 'aim_found', 'aim_open', 'aim_of', 'hit_kind', 'bridge_kind')
    o.take('LastBoarded', 'kind_has', 'cell_kind', 'view_fits')
    o.write('# The laws on the site of a strip for a print that may have a crossed inlet. Written by explore/columns/lift.py from LastPlaced,\n# LastWalk, LastFits and LastBoarded: they asked for Chain.All (World, and each bridge outside has a link that holds); here\n# World is enough.', more=('Rate', 'Ports', 'Crossed'))
    return o
def lone(known):
    o = Out('LastCrossLone', known)
    o.raw('# ---- The strip and its rim (LastCarry.Ground, LastStrip) ----')
    st = 'g_facts g_ovens g_laid g_edges g_world in_at in_seat in_dock in_good raw_step'.split()
    o.have.update({('LastCarry', 'Ground'): 'Ground', ('LastStrip', 'Ground'): 'Ground'})
    o.raw("""def Ground(+v: E.Env, +w: Nat, +h: Nat) -> Data:
  M.Both(E.Facts(v), M.Both(X.Ovens(v), M.Both(CS.Laid(v), N.Edges(v, w, h))))""")
    defs[('LastStrip', 'g_world')] = """def g_world(+v: E.Env, +w: Nat, +h: Nat, +g: Ground(v, w, h)) -> C.World(E.tiles_of(v), E.ins_of(v), E.outs_of(v)):
  CS.laid_all(v, g_laid(v, w, h, g))
"""
    o.known = {k: x for k, x in o.known.items() if k not in (('LastPlaced', 'Found'), ('LastWalk', 'Good'))}
    o.take('LastStrip', *st)
    o.known = dict(known)
    o.raw('# ---- No plastanium conveyor that takes stands alone (LastHeld, LastLone) ----')
    o.take('LastHeld', 'dev_own', 'dev_seat', 'held_at', 'held')
    o.take('LastLone', 'lone_got', 'lone_led', 'lone_fin', 'lone_held', 'lone_go', 'lone_no')
    o.raw('# ---- Each smelter that a node lights has one on the board (LastBright) ----')
    o.take('LastBright', 'lit_go', 'lit_at')
    o.write("""# More laws on the site of a strip for a print that may have a crossed inlet. Written by explore/columns/lift.py from LastStrip,
# LastHeld, LastLone and LastBright: they asked for Chain.All, here World is enough.""", more=('LastCrossSite',))
def known(o): return {k: o.name for k in o.have}
def beam():
    r = ''
    for b in 'Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split():
        r += f'        case B.{b}' + '{}:\n          '
        if b in ('Bridge', 'Phase'): r += '{==}\n'
        elif b in ('Conveyor', 'Titanium', 'Armored'): r += f'Empty.absurd(M.Yes(False{{}}), beam_belt(P.same_rot(rot, B.back(s)), B.{b}{{}}, {{==}}, x, y, s, t, sp, h))\n'
        else: r += 'Empty.absurd(M.Yes(False{}), Z.no_span(t, B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}, C.some_eq(B.outside(B.Titanium{}, C.spot_out(x, y, s, C.G1{}), B.back(s), None{}), t, h), {==}, sp))\n'
    return r
if __name__ == '__main__':
    a = run(); lone(known(a))
