"""Writes model/ChainLoad.bend: the part of model/Chain.bend that depends on `takes`, with a stronger `takes`:
a plastanium conveyor takes from a block beside it only if it loads. Everything else is used from Chain itself."""
import re, sys
src = open('model/Chain.bend').read().split('\n')
blocks, cur = [], []
for l in src:
    if re.match(r'(def|type|law) ', l) and cur:
        # comment lines directly above belong to the next block
        k = len(cur)
        while k and cur[k-1].startswith('#'): k -= 1
        blocks.append(cur[:k]); cur = cur[k:]
    cur.append(l)
blocks.append(cur)
head = blocks[0]; blocks = blocks[1:]
def name(b):
    for l in b:
        m = re.match(r'(def|type|law) ([A-Za-z0-9_]+)', l)
        if m: return m.group(1), m.group(2)
    return None, None
defs = {}
ctors = {}
for b in blocks:
    k, n = name(b)
    defs.setdefault(n, []).append(b)
    if k == 'type':
        for l in b[1:]:
            m = re.match(r'  ([A-Z][A-Za-z0-9_]*)\{', l)
            if m: ctors[m.group(1)] = n
names = set(defs)
word = r'(?<![\w.])([A-Za-z_][A-Za-z0-9_]*)'
def code(b): return '\n'.join(re.sub(r'#.*', '', l) for l in b)
def bound(txt):
    # names bound inside the block hide the global ones
    local = set(re.findall(r'(?:^|[\s(,])[+-]?([a-z_][A-Za-z0-9_]*) ?:(?!:)', txt)) | set(re.findall(r'(?m)^\s+\+?([a-z_][A-Za-z0-9_]*) = ', txt)) | set(re.findall(r'\+?([a-z_][A-Za-z0-9_]*) =>', txt))
    for m in re.findall(r'(?m)^\s+case (.*):$', txt): local |= set(re.findall(r'\+?([a-z_][A-Za-z0-9_]*)', m))
    for m in re.findall(r'(?m)^\s+\((.*)\) = ', txt): local |= set(re.findall(r'\+?([a-z_][A-Za-z0-9_]*)', m))
    return local
def used(b):
    out, txt = set(), code(b)
    local = bound(txt)
    for m in re.finditer(word, txt):
        w = m.group(1)
        if w in names and (w not in local or txt[m.end():m.end()+1] == '('): out.add(w)
        if w in ctors: out.add(ctors[w])
    return out
deps = {n: set().union(*[used(b) for b in bs]) - {n} for n, bs in defs.items()}
need = {'takes'}
ch = True
while ch:
    ch = False
    for n, d in deps.items():
        if n not in need and d & need: need.add(n); ch = True
# only what the wanted laws use
want = sys.argv[1:] or ['chains_uncrossed']
keep, todo = set(), list(want)
while todo:
    n = todo.pop()
    if n in keep or n not in need: continue
    keep.add(n); todo += [x for x in deps[n] if x in need]
def fix(b):
    txt = code(b)
    local = bound(txt)
    def sub(m):
        w = m.group(1); after = m.string[m.end():m.end()+1]
        if w in ctors and ctors[w] not in keep: return 'C.' + w
        if w in names and w not in keep and (after == '(' or w not in local): return 'C.' + w
        return w
    return [re.sub(word, sub, l) if not l.startswith('#') else l for l in b]
out = [name(b)[1] for b in blocks if name(b)[1] in keep]
print(len(keep), 'of', len(names), file=sys.stderr)
body = []
for b in blocks:
    k, n = name(b)
    if n in keep:
        body += fix(b)
text = '\n'.join(body)

def swap(old, new):
    global text
    assert text.count(old) == 1, (text.count(old), old)
    text = text.replace(old, new)
swap("        case B.Plastanium{}:\n          True{}\n        case B.Bridge{}:\n          B.not_ahead(", "        case B.Plastanium{}:\n          loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y)\n        case B.Bridge{}:\n          B.not_ahead(")
swap("    case B.Tile{b, x, y, +rot, set, to, links}:\n      match b:\n        case B.Smelter{}:\n          H.raw(item)", "    case B.Tile{b, +x, +y, +rot, set, to, links}:\n      match b:\n        case B.Smelter{}:\n          H.raw(item)")
swap("arr(C.and_true(C.can(B.Plastanium{}, t, ts, k, item), C.or_l(B.is_tray(ts, C.ahead_of(ts, t)), C.pushed(ts, ts, k), C.loads_face(ts, k, t, e, M.left(B.loads(d), w, h)))))",
     "arr(M.joined(loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y), C.can(B.Plastanium{}, t, ts, k, item) && True{}, loads_at(ts, k, B.Plastanium{}, x, y, rot, set, to, ls, e, M.left(B.loads(d), w, h)),\n          C.and_true(C.can(B.Plastanium{}, t, ts, k, item), C.or_l(B.is_tray(ts, C.ahead_of(ts, t)), C.pushed(ts, ts, k), C.loads_face(ts, k, t, e, M.left(B.loads(d), w, h))))))")
swap("Game.East{}, item, c), h => landed(ts, fs, k, t, e, Game.East{}, C.body(k)", "Game.East{}, item, c), +h => landed(ts, fs, k, t, e, Game.East{}, C.body(k)")
HEAD = """# Chain once more, with one thing sharper: a plastanium conveyor takes from a block beside it, or from an inlet, only if
# it loads. Chain lets it take whenever it faces one or is faced by one. explore/rest/gen/gen_load.py writes this file: it
# holds only what depends on `takes`, the rest is used from Chain. The laws at the end are the same as there.

def is_xy(t: B.Tile, +x: Nat, +y: Nat) -> Bool:
  match t:
    case B.Tile{b, u, v, rot, set, to, links}:
      Nat.is_eq(u, x) && Nat.is_eq(v, y)

def xy_of(m: Maybe<&2, B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      is_xy(t, x, y)

# Some block at x, y loads.
def loads_xy(ds: +List<B.Dock>, qs: +List<B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ds qs:
    case Con{d, r} Con{t, s}:
      (B.loads(d) && is_xy(t, x, y)) || loads_xy(r, s, x, y)
    case _ _:
      False{}

def loads_in(ds: +List<B.Dock>, qs: +List<B.Tile>, i: Nat, +t: B.Tile, +x: Nat, +y: Nat, +e: C.At(qs, i, t), +s: M.Yes(is_xy(t, x, y)), +h: M.Yes(B.loads(B.dock_get(List.get(&2, B.Dock, ds, i))))) -> M.Yes(loads_xy(ds, qs, x, y)):
  match ds qs i:
    case Nil{} qs 0n:
      Empty.absurd(M.Yes(loads_xy(Nil{}, qs, x, y)), M.clash(h))
    case Nil{} qs 1n+j:
      Empty.absurd(M.Yes(loads_xy(Nil{}, qs, x, y)), M.clash(h))
    case Con{d, r} Nil{} 0n:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Con{d, r} Nil{} 1n+j:
      Empty.absurd(M.Yes(False{}), C.no_some(t, e))
    case Con{+d, +r} Con{+u, +q} 0n:
      C.or_l(B.loads(d) && is_xy(u, x, y), loads_xy(r, q, x, y), M.joined(B.loads(d), is_xy(u, x, y), h, (%Equal.sym(Maybe<&2, B.Tile>, Some{u}, Some{t}, e) : M.Yes(xy_of(_, x, y)) s)))
    case Con{+d, +r} Con{+u, +q} 1n+j:
      C.or_r(B.loads(d) && is_xy(u, x, y), loads_xy(r, q, x, y), loads_in(r, q, j, t, x, y, e, s, h))

def loads_at(+ts: +List<B.Tile>, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: C.At(ts, k, B.Tile{b, x, y, rot, set, to, ls}),
    +h: M.Yes(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})))) -> M.Yes(loads_xy(B.docks_of(B.docks(ts, Nil{})), ts, x, y)):
  loads_in(B.docks_of(B.docks(ts, Nil{})), ts, k, B.Tile{b, x, y, rot, set, to, ls}, x, y, e, M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y)), h)"""
print('\n'.join([l for l in head if l.startswith('import')] + ['import ./Chain.bend as C', '', HEAD, '', text.rstrip()]))
