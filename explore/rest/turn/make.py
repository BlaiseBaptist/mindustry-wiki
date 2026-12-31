"""Writes model/LastTurn.bend: a print without junctions runs the same after a quarter turn.

  python3 explore/rest/turn/make.py > model/LastTurn.bend

e_X turns every direction in a value of type X (east to south, north to east and so on), same_f says that f commutes with it. The proof follows
the cases of f in Blocks.bend; same.py, bend.py and chunks.py in ../blank and rename_hand.bend are from claude/bend2-rename a5f44138,
unchanged. The laws taken from rename_hand.bend lose its numbers here.
"""
import re, sys
from pathlib import Path
HERE = Path(__file__).parent; ROOT = HERE.parent.parent.parent
sys.dont_write_bytecode = True; sys.path.insert(0, str(HERE.parent / 'blank'))
import same; same.ROOT = ROOT
from same import Same, bare
from bend import read_def, show
from chunks import chunks

HYP = ('visit', 'update', 'run', 'ran', 'tick')     # what comes to a junction's own update
HAND = {'seek': 'found_at same_seek', 'choose': 'chosen3 same_choose', 'insert': 'ins_at same_insert', 'first_taker': 'first_at same_first_taker', 'pour_out': 'tray_done_at poured_at same_pour_out'}
SKIP = 'found or_try ins first_if tray_done poured after cross cross_e cross_n cross_w cross_s'.split()
def bare_hand(t):
    """A law of rename_hand.bend without the two block numbers it swaps and without its condition on them."""
    t = re.sub(r'[ ,\n]*\+?\w+: M\.Yes\(fits\w+\(z, \w+\)\)', '', t); t = t.replace(' -> M.Yes(fits_Work(z, v)) -> ', ' -> ')
    t = re.sub(r',\s*,', ',', t)
    t = re.sub(r', keep_unload\(.*?h_w\)', '', t).replace('+k => +v => +g =>', '+k => +v =>').replace('h(k, v, g)', 'h(k, v)')
    t = re.sub(r'(?<=[(,] )?\+z: Nat, ', '', t); t = re.sub(r',\s*\+?z: Nat', '', t); t = re.sub(r'\bz: Nat, ', '', t); t = re.sub(r'Sw\.no\(z, (\w+)\)', r'\1', t)
    t = re.sub(r', h_(parts|cells|w)\b', '', t); t = re.sub(r', g\)', ')', t); t = re.sub(r'\bz, ', '', t); t = re.sub(r', z\b(?=[,)])', '', t)
    return re.sub(r'\be_From\((\w+)\)', r'\1', t)

HEAD = '''import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print runs the same after a quarter turn (east to south, north to east, west to north, south to west), so one run counts for both.
# e_X turns every direction in a value of type X, same_f says that f commutes with it; turn_run at the end is about a run. A block sees only
# straight on, back, left and right. The one exception is a junction, which serves its four sides in a fixed order: flat says there is none.
# Written by explore/rest/turn/make.py.
'''
PARTS = {'Track': 5, 'Oven': 4, 'Hub': 1, 'Span': 5, 'Gate': 3, 'Lifter': 3, 'Stack': 3, 'Sink': 0, 'Fixed': 0}
FIRST = '''def no_cross(x: B.Part) -> Bool:
  match x:
    case B.Cross{near}:
      False{}
''' + ''.join(f'    case B.{c}{{{", ".join(f"a{i}" for i in range(n))}}}:\n      True{{}}\n' for c, n in PARTS.items()) + '''
def got_ok(m: Maybe<&2, B.Part>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{x}:
      no_cross(x)

# There is no junction.
def flat(xs: +List<B.Part>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      no_cross(x) && flat(r)

def flat_plant(m: B.Plant) -> Bool:
  match m:
    case B.Plant{parts, feeds}:
      flat(parts)

def flat_live(x: B.Live) -> Bool:
  match x:
    case B.Live{m, s}:
      flat_plant(m)

def ok_get(xs: +List<B.Part>, k: Nat, h: M.Yes(flat(xs))) -> M.Yes(got_ok(List.get(&2, B.Part, xs, k))):
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+p:
      {==}
    case Con{+x, +r} 0n:
      M.left(no_cross(x), flat(r), h)
    case Con{+x, +r} 1n+p:
      ok_get(r, p, M.right(no_cross(x), flat(r), h))

def ok_at(+parts: +List<B.Part>, me: Maybe<&2, Nat>, h: M.Yes(flat(parts))) -> M.Yes(got_ok(B.part_at(parts, me))):
  match me:
    case None{}:
      {==}
    case Some{k}:
      ok_get(parts, k, h)
'''
ROT = ('East', 'North', 'West', 'South')
two = lambda law: ''.join(f'    case Game.{a}{{}} Game.{b}{{}}:\n      {law}\n' for a in ROT for b in ROT)
MEET = '''def same_same_rot(a: Game.Rot, b: Game.Rot) -> {P.same_rot(e_Rot(a), e_Rot(b)) == P.same_rot(a, b) : Bool}:
  match a b:
''' + two('{==}') + '''
def same_meet(+k: Nat, moving: Game.Rot, facing: Game.Rot) -> {M.meet(k, e_Rot(moving), e_Rot(facing)) == M.meet(k, moving, facing) : M.Exit}:
  match moving facing:
''' + two('{==}')
STEP = '''def after_same(+m: B.Plant, r: B.After) -> {B.after(e_Plant(m), e_After(r)) == e_Live(B.after(m, r)) : B.Live}:
  match r:
    case B.After{s, report}:
      {==}

# A tick after the turn is the turned tick.
law same_step:
  for x: B.Live
  for +h: M.Yes(flat_live(x))
  {B.step(e_Live(x)) == e_Live(B.step(x)) : B.Live}

def same_step(x, h):
  match x:
    case B.Live{+m, +s}:
      %Equal.sym(B.After, B.tick(e_Plant(m), e_State(s)), e_After(B.tick(m, s)), same_tick(m, s, h)) : {B.after(e_Plant(m), _) == e_Live(B.after(m, B.tick(m, s))) : B.Live}
      after_same(m, B.tick(m, s))

def after_flat(+m: B.Plant, r: B.After, h: M.Yes(flat_plant(m))) -> M.Yes(flat_live(B.after(m, r))):
  match r:
    case B.After{s, report}:
      h

def step_flat(x: B.Live, h: M.Yes(flat_live(x))) -> M.Yes(flat_live(B.step(x))):
  match x:
    case B.Live{+m, +s}:
      after_flat(m, B.tick(m, s), h)

law turn_run:
  for k: Nat
  for +x: B.Live
  for +h: M.Yes(flat_live(x))
  {C.run(~B.Live, ~B.step, k, e_Live(x)) == e_Live(C.run(~B.Live, ~B.step, k, x)) : B.Live}

def turn_run(k, x, h):
  match k:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(B.Live, B.step(e_Live(x)), e_Live(B.step(x)), same_step(x, h)) : {C.run(~B.Live, ~B.step, p, _) == e_Live(C.run(~B.Live, ~B.step, p, B.step(x))) : B.Live}
      turn_run(p, B.step(x), step_flat(x, h))
'''

class Turn(Same):
    def __init__(self):
        cons = {'Game.East': 'Game.South{}', 'Game.North': 'Game.East{}', 'Game.West': 'Game.North{}', 'Game.South': 'Game.West{}', 'B.Lanes': 'B.Lanes{seen, n, w, s, e}', **{'B.' + c: 'B.' + c + '{n, w, s, e}' for c in ('Four', 'Sides', 'Flips')}}
        also = {'P.same_rot': 'def same_rot(a: Game.Rot, b: Game.Rot) -> Bool:', 'M.meet': 'def meet(k: Nat, moving: Game.Rot, facing: Game.Rot) -> M.Exit:'}
        plan = dict(alias_old='B', alias_new='B', imports_types={'Game': 'model/Game.bend', 'M': 'model/Machine.bend', 'P': 'model/Ports.bend', 'Rate': 'model/Rate.bend', 'B': 'model/Blocks.bend'},
                    old='model/Blocks.bend', new='model/Blocks.bend', last='step', types={}, adapt={'B.cross_take': 'B.cross_take(near, seen, n, w, s, e, dir, item, tock)', 'P.same_rot': 'P.same_rot(a, b)', 'M.meet': 'M.meet(k, moving, facing)'}, cons=cons, also_changed=also)
        Same.__init__(self, plan); bad = {'Game.Rot', 'B.Four', 'B.Sides'}
        while True:
            more = {t for t, cs in self.types.items() if t.startswith('B.') and t not in bad and any(self.has(ft, bad) for _, fs in cs for _, ft in fs)}
            if not more: break
            bad |= more
        self.bad = bad; self.hyp = {}; self.at = None
    def has(self, t, bad): return any(x in bad for x in re.findall(r'[A-Za-z][\w.]*', t))
    def tainted(self, t): return self.has(t, self.bad)
    def new_type(self, t): return t
    def hyped(self, f, p, t): return f.split('.', 1)[1] in HYP and (bare(t) in ('List<B.Part>', 'B.Plant') or p == 'part')
    def prove(self, e):
        if e[0] == 'var': return self.hyp[e[1]]
        if e[0] == 'con' and e[1] == 'B.Plant': return self.prove(e[2][0])
        if e[0] == 'con' and e[1] == 'Some': return self.hyp['part']
        if e[0] == 'call' and e[1] in ('B.part_at', 'List.get'):
            real = [x for x in e[2] if x[0] != 'type']; return f'{"ok_at" if e[1] == "B.part_at" else "ok_get"}({show(real[-2])}, {show(real[-1])}, {self.prove(real[-2])})'
        raise NotImplementedError('flat ' + show(e))
    def translate(self, e, types):
        t = Same.translate(self, e, types)
        if t[0] == 'tc' and e[0] == 'call' and e[1] in self.changed:
            ps, _ = self.defs[e[1]]; n = e[1].split('.', 1)[1]
            extra = [self.prove(a) for (p, pt), a in zip(ps, e[2]) if self.hyped(e[1], p, pt)]
            t = t[:5] + (f'same_{n}({", ".join([show(x) for x in e[2]] + extra)})',)
        return t
    def leaf(self, e, types, goal, res, pad):
        if e[0] == 'call' and e[1] == 'B.cross':
            ps, _ = self.defs[self.f]; new = show(('call', self.f, [self.emb(t, self.now[p]) for p, t in ps]))
            return f'{pad}Empty.absurd({{{new} == {goal} : {res}}}, M.clash({self.hyp["part"]}))'
        return Same.leaf(self, e, types, goal, res, pad)
    def split_ways(self, t, rows, at, v):
        self.parent = v
        return Same.split_ways(self, t, rows, at, v)
    def fresh(self, base):
        n = Same.fresh(self, base)
        if self.parent in self.hyp and self.parent != 'part': self.hyp[n] = self.hyp[self.parent]
        return n
    def head(self, f):
        ps, res = self.defs[f]; h = Same.head(self, f); hs = [(p, t) for p, t in ps if self.hyped(f, p, t)]; self.f = f; self.hyp = {p: 'h_' + p for p, _ in hs}
        more = ''.join(f', +h_{p}: M.Yes({"got_ok" if p == "part" else "flat_plant" if bare(t) == "B.Plant" else "flat"}({p}))' for p, t in hs)
        i = h.index(') -> {'); return h[:i] + more + h[i:]
    def run(self):
        hand = {c.name: c for c in chunks((HERE / 'rename_hand.bend').read_text())}; items, on, cut = [], False, False
        for c in self.items:
            if c.name == 'plain': on = True
            if c.name == 'is_belt': cut = True
            if c.name == 'after': cut = False
            if (on and not cut) or c.name in ('left', 'right', 'back'): items.append(c)
        for c in self.items:
            name, ps, res, b = read_def(c.text); q = 'B.' + name
            self.defs[q] = ([(p, self.fix_type(t)) for p, t in ps], self.fix_type(res)); self.bodies[q] = b
        for c in items:
            q = 'B.' + c.name; ps, res = self.defs[q]
            if any(self.tainted(t) for _, t in ps) or self.tainted(res): self.changed.add(q)
        self.out.append(FIRST.rstrip('\n')); self.need('Game.Rot'); self.out.append(MEET.rstrip('\n')); failed = []
        for c in items:
            q = 'B.' + c.name
            if q not in self.changed or c.name in SKIP: continue
            ps, res = self.defs[q]
            for _, t in ps: '->' not in t and self.tainted(t) and self.need(t)
            self.tainted(res) and self.need(res)
            if c.name == 'step': self.out.append(STEP.rstrip('\n')); continue
            if c.name in HAND:
                for n in HAND[c.name].split(): self.out.append(bare_hand(hand[n].text).rstrip('\n'))
                continue
            if '=>' in c.text or any('->' in t for _, t in ps): failed.append(c.name + ' (function)'); continue
            self.bodies[q] = self.qualify_body(self.bodies[q])
            try: self.law(q)
            except (NotImplementedError, KeyError, StopIteration) as e: failed.append(f'{c.name} ({e!r})')
        sys.stderr.write('by hand: ' + ', '.join(failed) + '\n')
        return HEAD + '\n' + '\n\n'.join(self.out) + '\n'

if __name__ == '__main__':
    sys.setrecursionlimit(20000); sys.stdout.write(Turn().run())
