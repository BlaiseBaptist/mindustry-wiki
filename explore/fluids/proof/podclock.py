"""Prints explore/fluids/proof/podclock.src: the clocks of the coal centrifuge and the
cultivator under both timings. After clock.py; the lemmas are FluidClock's.

  python3 explore/fluids/proof/podclock.py > explore/fluids/proof/podclock.src
"""
import importlib.util, os, io, contextlib
here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('clock', os.path.join(here, 'clock.py'))
C = importlib.util.module_from_spec(spec)
with contextlib.redirect_stdout(io.StringIO()):
    spec.loader.exec_module(C)

SOON = 14
# gain a tick, a whole craft, craftTime, are its ticks counted?
KINDS = {'CoalN': (1, 30, 30, 0), 'CoalF': (17895698, 1 << 29, 30, 0), 'SporeN': (1, 100, 100, 0), 'SporeF': (5368709, 1 << 29, 100, 1)}


def fn(name, ty, f):
    return f'def {name}(z: Pod) -> {ty}:\n  match z:\n' + ''.join(f'    case {k}{{}}:\n      {f(*v)}\n' for k, v in KINDS.items()) + '\n'


for k, (g, w, n, t) in KINDS.items():
    assert C.most(g, w, SOON)[0] < w and (t or C.least(g, n)[0] >= w), k
eq = lambda *v: '{==}'
out = open(os.path.join(here, 'podclock.top')).read()
out += fn('by_tick', 'Bool', lambda g, w, n, t: 'True{}' if t else 'False{}')
out += fn('gain', 'U32', lambda g, w, n, t: g) + fn('full', 'U32', lambda g, w, n, t: w)
out += '# craftTime.\n' + fn('span', 'Nat', lambda g, w, n, t: f'{n}n')
out += fn('marks', '+List<U32>', lambda g, w, n, t: '[0]' if t else C.show(C.least(g, n)))
out += fn('brims', '+List<U32>', lambda g, w, n, t: C.show(C.most(g, w, SOON)))
out += open(os.path.join(here, 'podclock.mid')).read()
for name, ty in [('climbs_ok', 'M.Yes(C.climbs(marks(z), gain(z)))'), ('stays_ok', 'M.Yes(C.stays(brims(z), gain(z), full(z)))'),
                 ('gain_short', 'M.No(T.tall32(gain(z)))'), ('last_short', 'M.No(T.tall32((full(z) - 1 : U32)))'),
                 ('last_top', 'T.Under(((full(z) - 1 : U32) + gain(z) : U32), 2147483648)'), ('brims_fit', 'T.Le(1n+soon(), C.size(brims(z)))'),
                 ('wrap_top', 'M.Yes(Rd.keeps(((full(z) - 1 : U32) + gain(z) : U32), (brim(z, soon()) + full(z) : U32)))'),
                 ('full_short', 'M.No(T.tall32(full(z)))'), ('fresh_short', 'M.No(T.tall32(brim(z, soon())))'),
                 ('fresh_low', 'T.Under(brim(z, soon()), full(z))'), ('full_whole', 'T.Below(full(z), whole())')]:
    out += fn(name, ty, eq)
print(out + open(os.path.join(here, 'podclock.end')).read(), end='')
