# Writes the end of tests/model/cheap.bend: the run of `spill` in stages of 8 ticks, each state written out,
# as the kernel runs out of fuel on the whole run. The states come from the model itself, run by Bend.
import subprocess, sys
from concurrent.futures import ThreadPoolExecutor
bend = sys.argv[1] if len(sys.argv) > 1 else 'bend'
f = 'tests/model/cheap.bend'
head = open(f).read().split('# ---- The run of spill in stages ----')[0].rstrip() + '\n\n'
N = 12
def out(ty, term):
    p = 'tests/model/zz_stage_%d.bend' % abs(hash(term))
    open(p, 'w').write(head + f'def main() -> {ty}:\n  {term}\n')
    r = subprocess.run([bend, p], capture_output=True, text=True); subprocess.run(['rm', p])
    if r.returncode or not r.stdout.strip(): sys.exit(r.stdout + r.stderr)
    t = r.stdout.strip().splitlines()[-1]
    for k, v in (('Blocks', 'B'), ('Game', 'Game'), ('Machine', 'M'), ('Rate', 'R'), ('Ports', 'P'), ('Handover', 'H')): t = t.replace('../../model/' + k + '.', v + '.')
    return t
def split(t):
    # The entries of a list or the fields of a constructor, at its top level.
    t = t[t.index(t[0] == '[' and '[' or '{') + 1:-1]; v = ['']; d = 0
    for c in t:
        d += c in '[{'; d -= c in ']}'
        if c == ',' and d == 0: v.append('')
        else: v[-1] += c
    return [x.strip() for x in v if x.strip()]
job = 'B.init(B.Job{Last.filled(spill()), M.Nominal{}, B.no_luck()})'
runs = '[' + ', '.join(f'C.run(~B.Live, ~B.step, {8 * i}n, {job})' for i in range(N + 1)) + ']'
with ThreadPoolExecutor(3) as pool:
    lives, full, site, x, ms, two_site = pool.map(lambda a: out(*a), [('+List<B.Live>', runs), ('B.Design', 'Last.filled(spill())'), ('B.Site', 'B.site(Last.filled(spill()))'),
        ('B.Live', 'B.init(B.job(parted()))'), ('+List<H.Mark>', 'H.marks(B.init(B.job(parted())))'), ('B.Site', 'B.site(parted())')])
v = split(lives)
bad = [split(split(x)[1])[-1] == 'True{}' for x in v]; n = bad.index(True)   # the first stage with a fault
o = [head + '# ---- The run of spill in stages ----', '# Written by explore/cheap/stages.py: the kernel runs out of fuel on the whole run.', '']
o += [f'def full() -> B.Design:\n  {full}\n', f'def site() -> B.Site:\n  {site}\n', f'def plant() -> B.Plant:\n  {split(v[0])[0]}\n']
for i in range(n): o.append(f'def at{8 * i}() -> B.State:\n  {split(v[i])[1]}\n')
o.append('def is_full() -> {Last.filled(spill()) == full() : B.Design}:\n  {==}\n')
o.append('def begun() -> {B.init(B.Job{full(), M.Nominal{}, B.no_luck()}) == B.Live{plant(), at0()} : B.Live}:\n  Last.begun(full(), B.no_luck(), site(), plant(), at0(), {==}, {==}, {==}, {==}, {==})\n')
k = '8n'; o.append(f'def from{8 * n - 8}() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 8n, B.Live{{plant(), at{8 * n - 8}()}}))):\n  {{==}}\n')
for i in range(n - 2, -1, -1):
    o.append(f'def from{8 * i}() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, {k}), B.Live{{plant(), at{8 * i}()}}))):\n  Last.onward(8n, {k}, B.Live{{plant(), at{8 * i}()}}, B.Live{{plant(), at{8 * i + 8}()}}, {{==}}, from{8 * i + 8}())\n'); k = f'Nat.add(8n, {k})'
o.append(f'''def ticks() -> Nat:
  {k}

# Over variables, so that the kernel doesn't run anything here.
def in_stages(+d: B.Design, +l: B.Luck, +f: B.Design, +x: B.Live, +k: Nat, a: {{Last.filled(d) == f : B.Design}}, b: {{B.init(B.Job{{f, M.Nominal{{}}, l}}) == x : B.Live}}, h: M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, x)))) -> M.Yes(Test.spills(d, l, k)):
  %Equal.sym(B.Design, Last.filled(d), f, a) : M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{{_, M.Nominal{{}}, l}}))))
  %Equal.sym(B.Live, B.init(B.Job{{f, M.Nominal{{}}, l}}), x, b) : M.Yes(Last.faulted(C.run(~B.Live, ~B.step, k, _)))
  h

def spill_shown() -> M.Yes(Test.spills(spill(), B.no_luck(), ticks())):
  in_stages(spill(), B.no_luck(), full(), B.Live{{plant(), at0()}}, ticks(), is_full(), begun(), from0())

def spill_fails(+q: R.Request, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +d: B.Design, +same: {{d == spill() : B.Design}}, w: Rule.works(q, d, 1n)) -> Empty:
  Test.shown_fails(Test.Spills{{B.no_luck(), ticks()}}, q, d, three(), two, u, (%Equal.sym(B.Design, d, spill(), same) : M.Yes(Test.spills(_, B.no_luck(), ticks())); spill_shown()), w)
''')
x = split(x)
o.append(f'''# ---- The marks of parted, written out ----

def two_site() -> B.Site:
  {two_site}

def two_plant() -> B.Plant:
  {x[0]}

def two_start() -> B.State:
  {x[1]}

def two_marks() -> +List<H.Mark>:
  {ms}

def two_begun() -> {{B.init(B.job(parted())) == B.Live{{two_plant(), two_start()}} : B.Live}}:
  Last.begun(parted(), B.no_luck(), two_site(), two_plant(), two_start(), {{==}}, {{==}}, {{==}}, {{==}}, {{==}})

def two_fit() -> M.Yes(H.certifies(B.Live{{two_plant(), two_start()}}, two_marks()) && Nat.is_le(H.makers_in(B.Live{{two_plant(), two_start()}}, two_marks()), 1n)):
  {{==}}

def parted_shown() -> M.Yes(Test.unfed(parted(), two_marks())):
  %Equal.sym(B.Live, B.init(B.job(parted())), B.Live{{two_plant(), two_start()}}, two_begun()) : M.Yes(H.certifies(_, two_marks()) && Nat.is_le(H.makers_in(_, two_marks()), 1n))
  two_fit()

def parted_fails(+q: R.Request, +two: Test.Needs_two(q), +u: Test.Upto(q, three()), +d: B.Design, +same: {{d == parted() : B.Design}}, w: Rule.works(q, d, 1n)) -> Empty:
  Test.shown_fails(Test.Unfed{{two_marks()}}, q, d, three(), two, u, (%Equal.sym(B.Design, d, parted(), same) : M.Yes(Test.unfed(_, two_marks())); parted_shown()), w)
''')
open(f, 'w').write('\n'.join(o))
