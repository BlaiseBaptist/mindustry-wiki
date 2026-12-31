"""Writes model/LastBlank.bend: what a gate or sorter keeps but never uses can be forgotten before or after a tick.

  python3 explore/rest/blank/make.py > model/LastBlank.bend
  python3 explore/rest/blank/make.py north > model/LastBlankN.bend      # the same for the other turn bit

same.py, bend.py and chunks.py are explore/recipe's on claude/bend2-rename a5f44138, unchanged; the way to use them is from its
explore/rename/make.py. same_f follows the cases of f in Blocks.bend; hand.py has the laws that need more.
"""
import re, sys
from pathlib import Path
HERE = Path(__file__).parent; ROOT = HERE.parent.parent.parent
sys.dont_write_bytecode = True; sys.path.insert(0, str(HERE))
import same; same.ROOT = ROOT
from same import Same, bare
from bend import read_def, show
import hand as H

GIVEN = {'accepts': H.ACC, 'hand': H.HAND, 'seek': H.SEEK, 'choose': H.CHOOSE, 'pour_out': H.POUR, 'step': H.STEP0 + H.STEP}
SKIP = 'toggle flip tray_done poured after found or_try ins first_if insert first_taker'.split()
HEAD = '''import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A run with less to choose. An overflow or underflow gate may store an item that it never uses, and a gate or sorter turns between north
# and south by a bit that never matters when one of the two can't take. e_X forgets both in a value of type X; same_f says that f
# commutes with it; forget_run at the end is about a run. Condition: even, north or south of each gate and sorter stands a dull block.
# Written by explore/rest/blank/make.py.
'''

TURN = lambda t: t.replace('turns between north\n# and south', 'turns between east\n# and west').replace('north or south of', 'east or west of').replace('make.py.', 'make.py north.') if H.NORTH else t

class Blank(Same):
    def __init__(self):
        plan = dict(alias_old='B', alias_new='B', imports_types={'Game': 'model/Game.bend', 'M': 'model/Machine.bend', 'P': 'model/Ports.bend', 'Rate': 'model/Rate.bend', 'B': 'model/Blocks.bend'},
                    old='model/Blocks.bend', new='model/Blocks.bend', last='step', types={}, adapt={}, cons={}, also_changed={}, external=('e_Part', 'e_Cell'))
        Same.__init__(self, plan); bad = {'B.Cell', 'B.Part'}
        while True:
            more = {t for t, cs in self.types.items() if t not in bad and any(self.has(ft, bad) for _, fs in cs for _, ft in fs)}
            if not more: break
            bad |= more
        self.bad = bad; self.hyp = {}
    def has(self, t, bad): return any(x in bad for x in re.findall(r'[A-Za-z][\w.]*', t))
    def tainted(self, t): return self.has(t, self.bad)
    def new_type(self, t): return t
    def hyped(self, t): return bare(t) in ('List<B.Part>', 'B.Plant')
    def prove(self, e):
        if e[0] == 'var': return self.hyp[e[1]]
        if e[0] == 'con' and e[1] == 'B.Plant': return self.prove(e[2][0])
        raise NotImplementedError('even ' + show(e))
    def translate(self, e, types):
        t = Same.translate(self, e, types)
        if t[0] == 'tc' and e[0] == 'call' and e[1] in self.changed:
            ps, _ = self.defs[e[1]]; args = {p: a for (p, _), a in zip(ps, e[2])}; n = e[1].split('.', 1)[1]
            extra = [self.prove(a) for (p, pt), a in zip(ps, e[2]) if self.hyped(pt)]
            if n in ('accepts', 'hand'):
                a = args['part']
                if a[0] != 'call' or a[1] not in ('B.part_at', 'List.get'): raise NotImplementedError('part ' + show(a))
                real = [x for x in a[2] if x[0] != 'type']
                extra.append(f'{"ok_at" if a[1] == "B.part_at" else "ok_get"}({show(real[-2])}, {show(real[-1])}, {self.prove(real[-2])})')
            if n in ('part_at', 'left_part') or not extra: extra = extra if n not in ('part_at',) else []
            t = t[:5] + (f'same_{n}({", ".join([show(x) for x in e[2]] + extra)})',)
        return t
    def split_ways(self, t, rows, at, v):
        self.parent = v
        return Same.split_ways(self, t, rows, at, v)
    def fresh(self, base):
        n = Same.fresh(self, base)
        if self.parent in self.hyp: self.hyp[n] = self.hyp[self.parent]
        return n
    def head(self, f):
        ps, res = self.defs[f]; h = Same.head(self, f); hs = [] if f == 'B.part_at' else [(p, t) for p, t in ps if self.hyped(t)]
        self.hyp = {p: 'h_' + p for p, _ in hs}
        more = ''.join(f', +h_{p}: M.Yes({"even_plant" if bare(t) == "B.Plant" else "even"}({p}))' for p, t in hs)
        i = h.index(') -> {'); return h[:i] + more + h[i:]
    def run(self):
        items, on, cut = [], False, False
        for c in self.items:
            if c.name == 'plain': on = True
            if c.name == 'is_belt': cut = True
            if c.name == 'after': cut = False
            if on and not cut: items.append(c)
        for c in self.items:
            name, ps, res, b = read_def(c.text); q = 'B.' + name
            self.defs[q] = ([(p, self.fix_type(t)) for p, t in ps], self.fix_type(res)); self.bodies[q] = b
        for c in items:
            q = 'B.' + c.name; ps, res = self.defs[q]
            if any(self.tainted(t) for _, t in ps) or self.tainted(res): self.changed.add(q)
        self.out.append(H.FIRST.rstrip('\n')); failed = []
        for t in ['Maybe<&2, B.Part>', 'Maybe<&2, B.Cell>', 'List<B.Cell>', 'List<B.Part>', 'B.Work', 'Maybe<&2, B.Work>']: self.need(t)
        for c in items:
            q = 'B.' + c.name
            if q not in self.changed or c.name in SKIP: continue
            ps, res = self.defs[q]
            for _, t in ps: '->' not in t and self.tainted(t) and self.need(t)
            self.tainted(res) and self.need(res)
            if c.name in GIVEN: self.out.append(GIVEN[c.name].rstrip('\n')); continue
            if '=>' in c.text or any('->' in t for _, t in ps): failed.append(c.name + ' (function)'); continue
            self.bodies[q] = self.qualify_body(self.bodies[q])
            try: self.law(q)
            except (NotImplementedError, KeyError) as e: failed.append(f'{c.name} ({e!r})')
        sys.stderr.write('by hand: ' + ', '.join(failed) + '\n')
        return HEAD + '\n' + '\n\n'.join(self.out) + '\n'

if __name__ == '__main__':
    sys.setrecursionlimit(20000); sys.stdout.write(Blank().run().replace(HEAD, TURN(HEAD)))
