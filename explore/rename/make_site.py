"""Writes model/SwapParts.bend: the same as make.py for the functions that build the machine from the site.

  python3 explore/rename/make_site.py > model/SwapParts.bend

Here the list of what stands where (places) and the rows of the links between nodes change places too.
By hand: explore/rename/hand_site.bend.
"""
import re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
sys.dont_write_bytecode = True
import make
from make import Swap, HERE, ROOT
from same import bare
from bend import show, read_def
from chunks import chunks

make.MORE = {'has_nat': 'b', 'drop_if': 'x', 'without': 'b', 'add_new': 'b', 'with': 'b', 'set_row': 'i', 'unlink_one': 'ab', 'unlink': 'ab', 'link_one': 'ab', 'link': 'ab',
             'toggle_go': 'ab', 'relink': 'a', 'clear': 'a', 'node_links': 'a', 'wire_one': 'k', 'comes': 'i', 'open_sides': 'i', 'any_comes': 'i', 'part_of': 'i', 'tile_at': 'i',
             'track': [], 'set4': 'k', 'row_at': 'i', 'pick4': '', 'row_get': ''}
make.FIELDS = {**make.FIELDS, 'Spot': 'index', 'Row': 'xs'}
make.RES = {'pick4', 'row_get', 'row_at', 'drop_if', 'without', 'add_new', 'with'}
make.LISTS = {('has_nat', 'xs'), ('drop_if', 'rest'), ('without', 'xs'), ('add_new', 'xs'), ('with', 'xs'), ('set_row', 'xs'), ('rlen', 'xs'), ('clear', 'olds')}
ITEMS = '''set4 four pick4 row_get row_at way_or link_hit link_way comes open_sides has_nat drop_if without add_new with set_row unlink_one unlink link_one link rlen toggle_go relink clear node_links wire_one
tile_at track oven lifter_part part_of'''.split()
make.HYP = {'List<B.Row>', 'List<B.Tile>'}
make.CELLS = {'List<B.Row>'}

class Site(Swap):
    def __init__(self):
        Swap.__init__(self)
        self.bad |= {'B.Row', 'B.Spot'}
        self.done = {c.name for c in chunks((ROOT / 'model/SwapStep.bend').read_text())}
        for n in self.done: self.embs.setdefault(n, '')
    def tainted(self, t):
        return self.has(t, self.bad) or 'List<B.Tile>' in t
    def need(self, t):
        t = bare(t)
        if t == 'List<B.Tile>' or t == 'Maybe<&2, B.Tile>': return
        n = self.emb_name(t)
        if n in self.embs or t == 'Ix': return
        if t == 'List<B.Row>':
            self.need('B.Row'); self.embs[n] = t
            self.out.append('def each_Row(+z: Nat, rs: +List<B.Row>) -> +List<B.Row>:\n  match rs:\n    case Nil{}:\n      Nil{}\n    case Con{r, more}:\n      e_Row(z, r) <> each_Row(z, more)')
            self.out.append('def eL_Row(+z: Nat, rs: +List<B.Row>) -> +List<B.Row>:\n  Sw.at(z, B.Row, each_Row(z, rs))')
            return
        Swap.need(self, t)
    def basic(self, t): pass
    def translate(self, e, types):
        if e[0] == 'call':
            f = e[1]
            if f == 'B.find':
                ts = e[2][0]
                return ('tc', show(e), e, ('call', f, [self.translate(a, types) for a in e[2]]), 'Maybe<&2, B.Spot>', f'same_find(z, {show(ts)}, {show(e[2][2])}, {show(e[2][3])}, {self.prove(ts, types)})')
            if f == 'List.append' and e[2][1] == ('type', 'Nat'):
                a = e[2][2:]
                return ('tc', show(e), e, ('call', f, e[2][:2] + [self.translate(x, types) for x in a]), '+List<Ix>', f'app_Nat(z, {", ".join(map(show, a))})')
            if f == 'List.length' and e[2][1] == ('type', 'Nat'):
                return ('tc', show(e), e, ('call', f, e[2][:2] + [self.translate(e[2][2], types)]), 'Nat', f'len_Nat(z, {show(e[2][2])})')
            if f == 'List.get' and e[2][1] == ('type', 'B.Tile'):
                xs, i = e[2][2:]
                return ('tc', show(e), e, ('call', f, [self.translate(x, types) for x in e[2]]), 'Maybe<&2, B.Tile>', f'get_Tile(z, {show(xs)}, {show(i)}, {self.prove(xs, types)})')
            if f in ('List.get', 'List.set') and e[2][1] == ('type', 'B.Row'):
                real = e[2][2:]
                res = {'List.get': 'Maybe<&2, B.Row>', 'List.set': '+List<B.Row>'}[f]
                self.need(res)
                return ('tc', show(e), e, ('call', f, [self.translate(x, types) for x in e[2]]), res, f'{f[5:]}_Row(z, {", ".join(map(show, real))}, {self.prove(real[0], types)})')
        return Swap.translate(self, e, types)
    def prove(self, e, types):
        if e[0] == 'call' and e[1] == 'List.set':
            xs, i, v = e[2][2:]
            return f'Sw.set_fits(z, B.Row, {show(xs)}, {show(i)}, {show(v)}, {self.prove(xs, types)})'
        return Swap.prove(self, e, types)
    def run(self):
        hand = {c.name: c for c in chunks((HERE / 'hand_site.bend').read_text())}
        used, failed, before = set(), [], {}
        for n, c in hand.items():
            m = re.search(r'# before (\w+)', c.notes)
            if m: before.setdefault(m[1], []).append(n)
        def put(n):
            used.add(n); c = hand[n]
            for x in re.findall(r'# needs (.*)', c.notes):
                for t in x.split(';'): self.need(t.strip())
            notes = '\n'.join(l for l in c.notes.split('\n') if not re.match(r'# (first|before|needs)', l)).strip()
            self.out.append((notes + '\n' if notes else '') + c.text)
        for c in self.items:
            name, ps, res, b = read_def(c.text); q = 'B.' + name
            self.defs[q] = ([(p, self.fix_type(t)) for p, t in ps], self.fix_type(res)); self.bodies[q] = b
        by = {c.name: c for c in self.items}
        for n in ITEMS + ['any_comes']:
            self.changed.add('B.' + n)
        for n, c in hand.items():
            if '# first' in c.notes: put(n)
        for t in ['B.Spot', 'Maybe<&2, B.Spot>', 'B.Row', 'Maybe<&2, B.Row>', 'List<B.Row>']: self.need(t)
        for n in ITEMS:
            for h in before.get(n, ()): put(h)
            if 'same_' + n in self.done: continue
            q = 'B.' + n; ps, res = self.defs[q]
            for _, t in ps: self.tainted(t) and self.need(t)
            self.tainted(res) and self.need(res)
            if 'same_' + n in hand:
                put('same_' + n)
                if 'keep_' + n in hand: put('keep_' + n)
                continue
            self.bodies[q] = self.qualify_body(self.bodies[q])
            try: self.law(q)
            except (NotImplementedError, KeyError) as e: failed.append(f'{n} ({e!r})')
        for n in hand:
            if '# end' in hand[n].notes: put(n)
        sys.stderr.write(f'by hand: {", ".join(failed)}\nunused: {", ".join(n for n in hand if n not in used)}\n')
        text = '\n\n'.join(self.out) + '\n'
        own = set(re.findall(r'^def ([\w.]+)', text, re.M))
        for n in sorted(self.done - own, key=len, reverse=True):
            text = re.sub(r'(?<![\w.])' + re.escape(n) + r'\(', 'St.' + n + '(', text)
        return (HERE / 'head_site.txt').read_text().strip('\n') + '\n\n' + re.sub(r'\bIx\b', 'Nat', text)

if __name__ == '__main__':
    sys.setrecursionlimit(20000)
    sys.stdout.write(Site().run())
