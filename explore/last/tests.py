#!/usr/bin/env python3
"""Writes tests/model/last.bend and last_run.bend: designs in shuffled tile orders, mirrored and turned, each refuted
for all inlet rates. The compiled designs, marks and states in them are printed by Bend.

usage: BEND=.../bend tests.py leak.txt   (run from the top of the repository)
"""
import os, re, subprocess, sys
import cases
# Smelter columns, blocks, placement, and: the leaking end with the number of its first neighbour; None: too few
# smelters; or the number of ticks to the first fault when bridge ends serve the outside first.
PICK = [('5', 'Span(true, 99), Unl(3), Span(true, 0), Unl(3), Span(true, 2)', 5, (8, 3)), ('5', 'Span(true, 2), Span(true, 0), Span(true, 99), Unl(3), Unl(3)', 0, (5, 3)),
        ('5', 'Span(true, 1), Span(true, 4), Unl(3), Unl(3), Span(true, 99)', 3, (2, 3)), ('7', 'Span(true, 99), Span(true, 0), Belt(Titanium, 1), Router, Gate(true)', 4, None),
        ('7', 'Span(true, 99), Span(true, 0), Gate(true), Gate(false), Belt(Plastanium, 3)', 2, None)]
RUN = [('5', 'Span(true, 99), Span(true, 0), Gate(false), Unl(3), Unl(3)', 6, 'run')]
STEP = 8
MODS = {'Blocks': 'B', 'Cycle': 'C', 'Game': 'Game', 'Handover': 'H', 'Last': 'Last', 'Law': 'L', 'Machine': 'M', 'Ports': 'P', 'Rate': 'Rate', 'SharedSize': 'S', 'Yield': 'Y'}
HEAD = 'import Base\n' + ''.join(f'import ../../model/{m}.bend as {a}\n' for m,a in MODS.items()) + '\n'

def show(text):
    """Runs main and gives what it prints, with the short module names."""
    f = 'tests/model/tests_tmp.bend'
    open(f,'w').write(HEAD + text); r = subprocess.run([os.environ['BEND'], f], capture_output=True, text=True); os.remove(f)
    s = r.stdout.strip().split('\n')[0]
    for m,a in MODS.items(): s = re.sub(r'(?:\.\./)*model/%s\.' % m, a + '.', s)
    if not s.startswith('['): sys.exit(r.stdout[-1500:] + r.stderr[-1500:])
    return s

def split(s):
    out = []; d = b = 0
    for i,c in enumerate(s):
        if c in '{[(': d += 1
        elif c in '}])': d -= 1
        elif c == ',' and d == 0: out.append(s[b:i].strip()); b = i+1
    return out + [s[b:].strip()]

def inside(s): return split(s[s.index('{')+1:-1])

def made(ls, picks, base):
    ds = []
    for i,(n,ks,how,end) in enumerate(picks, base):
        l = next(l for l in ls if l.startswith(f'({n},') and f'[{ks}]' in l); d = cases.moved(cases.design(l, [(3*k + i) % 10 for k in range(10)]), how)
        a = iter('ab'); d = re.sub(r'Rate\.Rate\{0n, 0n\}', lambda m: next(a), d)
        d = d.replace('B.Tile{', '\n    B.Tile{').replace(']}, [P.Inlet', ']},\n    [P.Inlet')
        luck = 'B.Luck{Nil{}, Nil{}}' if end is None else f'Last.out_first(d{i}(r(), r()))' if end == 'run' else 'Last.luck_at(%dn, %dn)' % end
        ds.append((i, f'# {l.split(" | ")[0]}, placement {how}', f'def d{i}(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:\n  {d}\n', luck, end))
    t = 'type Box is Data:\n  Box{d: B.Design, s: B.Site, l: B.Luck, xs: +List<B.Live>, ms: +List<H.Mark>, k: Nat}\n\ndef r() -> Rate.Rate:\n  Rate.Rate{0n, 0n}\n\n'
    t += '''def list(n: Nat, +x: B.Live) -> +List<B.Live>:
  match n:
    case 0n:
      [x]
    case 1n+p:
      x <> list(p, C.run(~B.Live, ~B.step, %dn, x))

def stop(b: Bool, k: Nat, m: Nat) -> Nat:
  match b:
    case True{}:
      k
    case False{}:
      m

def first(n: Nat, +k: Nat, +x: B.Live) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+m:
      stop(Last.faulted(x), k, first(m, 1n+k, B.step(x)))

def marks(x: B.Live, +e: Nat) -> +List<H.Mark>:
  match x:
    case B.Live{B.Plant{parts, feeds}, s}:
      H.marks_of(Last.mute(parts, e), feeds, H.cells_in(s))

''' % STEP + '\n'.join(d[2] for d in ds) + '\ndef main() -> +List<Box>:\n  [' + ',\n    '.join(
        'Box{F, B.site(F), LUCK, list(%dn, X), MS, %s}'.replace('MS', '[]' if e == 'run' else 'H.marks(X)' if e is None else 'marks(X, %dn)' % e[0]).replace('X', 'B.init(B.Job{F, M.Nominal{}, LUCK})').replace('F', f'Last.filled(d{i}(r(), r()))').replace('LUCK', lk)
        % ((12, 'first(100n, 0n, B.init(B.Job{Last.filled(d%d(r(), r())), M.Nominal{}, %s}))' % (i, lk)) if e == 'run' else (0, '0n')) for i,_,_,lk,e in ds) + ']\n'
    return ds, [inside(b) for b in split(show(t)[1:-1])]

def text(d, box):
    i,note,body,luck,end = d; full,site,lk,xs,ms,k = box; xs = [inside(x) for x in split(xs[1:-1])]; k = int(k.rstrip('n')); p = f'd{i}'
    parts,feeds = inside(xs[0][0]); live = f'B.Live{{B.Plant{{{p}_parts(), {p}_feeds()}}, {p}_state()}}'
    o = f'''{note}
{body}
def {p}_luck() -> B.Luck:
  {lk}

def {p}_full() -> B.Design:
  {full}

def {p}_site() -> B.Site:
  {site}

def {p}_parts() -> +List<B.Part>:
  {parts}

def {p}_feeds() -> +List<B.Feed>:
  {feeds}

def {p}_state() -> B.State:
  {xs[0][1]}

def {p}_filled(+a: Rate.Rate, +b: Rate.Rate) -> {{Last.filled({p}(a, b)) == {p}_full() : B.Design}}:
  {{==}}

def {p}_begun() -> {{B.init(B.Job{{{p}_full(), M.Nominal{{}}, {p}_luck()}}) == {live} : B.Live}}:
  Last.begun({p}_full(), {p}_luck(), {p}_site(), B.Plant{{{p}_parts(), {p}_feeds()}}, {p}_state(), {{==}}, {{==}}, {{==}}, {{==}}, {{==}})
'''
    sig = f'''
def {p}_fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, {p}(a, b), n), w: L.works(q, {p}(a, b), n)) -> Empty:
  '''
    four = f'q, {p}(a, b), n, Last.needs_four(q, {p}(a, b), n, Last.same_want(q, want), pos, all, {{==}}), {p}_luck(), {p}_full(), '
    eqs = f'{p}_filled(a, b), {p}_begun(), '
    if end != 'run': o += f'\ndef {p}_marks() -> +List<H.Mark>:\n  {ms}\n'
    if end is None:
        o += f'\ndef {p}_closed() -> M.Yes(H.certifies({live}, {p}_marks())):\n  {{==}}\n\ndef {p}_few() -> M.Yes(Nat.is_le(H.makers_in({live}, {p}_marks()), 3n)):\n  {{==}}\n'
        return o + sig + f'Last.cut_off({four}{live}, {p}_marks(), {eqs}{p}_closed(), {p}_few(), w)\n'
    if end != 'run':
        o += f'\ndef {p}_ends() -> M.Yes(Last.loose_end(List.get(&2, B.Part, {p}_parts(), {end[0]}n), {p}_parts(), {p}_feeds(), {p}_state(), {p}_marks(), {end[0]}n, 60n)):\n  {{==}}\n'
        return o + sig + f'Last.end_off({four}{p}_parts(), {p}_feeds(), {p}_state(), {p}_marks(), {end[0]}n, 60n, {eqs}{p}_ends(), w)\n'
    if not k: sys.exit(p + ' has no fault')
    at = lambda j: live if j == 0 else f'B.Live{{B.Plant{{{p}_parts(), {p}_feeds()}}, {p}_at{j*STEP}()}}'
    m = (k-1)//STEP; left = lambda j: f'{k - m*STEP}n' if j == m else f'Nat.add({STEP}n, {left(j+1)})'
    for j in range(1, m+1): o += f'\ndef {p}_at{j*STEP}() -> B.State:\n  {xs[j][1]}\n'
    for j in range(m, -1, -1):
        o += f'\ndef {p}_from{j*STEP}() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, {left(j)}, {at(j)}))):\n  '
        o += '{==}\n' if j == m else f'Last.onward({STEP}n, {left(j+1)}, {at(j)}, {at(j+1)}, {{==}}, {p}_from{(j+1)*STEP}())\n'
    return o + sig + f'Last.run_off({four}{live}, {left(0)}, {eqs}{p}_from0(), w)\n'

ls = cases.unique(sys.argv[1]); base = 0
for name,picks,more in (('last', PICK, '''# Last follows for every design once it holds for those that pass the test.
def last(rest: Last.Rest()) -> Last.Last():
  Last.last_from(rest)

'''), ('last_run', RUN, '')):
    ds,boxes = made(ls, picks, base); base += len(picks)
    open(f'tests/model/{name}.bend','w').write('# Law tests for model/Last.bend: four needed smelters in 11 x 2. Written by explore/last/tests.py.\n' + HEAD + more + '\n'.join(text(d, b) for d,b in zip(ds, boxes)))
