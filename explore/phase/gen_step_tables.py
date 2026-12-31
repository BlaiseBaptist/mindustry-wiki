# Writes model/WeaverQuick.bend and WeaverSlow.bend: the check of WeaverStep.bend for the two lists of belt states.
import os, re
HERE = os.path.dirname(os.path.abspath(__file__)); MODEL = f'{HERE}/../../model'
def body(name, n, g):
    s = ''.join(f"def {name}_step_{k}() -> M.Yes(St.page_step(Tb.{name}_{k}(), Tb.{name}(), {g}n)):\n  {{==}}\n\n" for k in range(n))
    ps = [f'p{k}' for k in range(n)]; e = '{==}'
    for k in reversed(range(n)): e = f"Ta.both(St.page_step(p{k}, rs, g), St.pages_step([{', '.join(ps[k+1:])}], rs, g), h{k}, {e})"
    s += f"def {name}_step_all({', '.join(f'+{p}: Ta.Page' for p in ps)}, +rs: +List<Ta.Page>, +g: Nat, +e: {{[{', '.join(ps)}] == rs : +List<Ta.Page>}}, {', '.join(f'+h{k}: M.Yes(St.page_step(p{k}, rs, g))' for k in range(n))}) -> M.Yes(St.pages_step(rs, rs, g)):\n  %e : M.Yes(St.pages_step(_, rs, g))\n  {e}\n\n"
    return s + f"# An item on it makes the wait at most {g} visits longer.\ndef {name}_step() -> M.Yes(St.pages_step(Tb.{name}(), Tb.{name}(), {g}n)):\n  {name}_step_all({', '.join(f'Tb.{name}_{k}()' for k in range(n))}, Tb.{name}(), {g}n, {{==}}, {', '.join(f'{name}_step_{k}()' for k in range(n))})\n"
for m, name, g, w, out in (('PyraBelt', 'ins', 5, 'titanium conveyor', 'WeaverQuick'), ('PyraSlow', 'slow', 12, 'conveyor', 'WeaverSlow')):
    n = len(re.findall(rf'^def {name}_\d+\(\) ', open(f'{MODEL}/{m}.bend').read(), re.M))
    open(f'{MODEL}/{out}.bend', 'w').write(f"import Base\nimport ./Machine.bend as M\nimport ./{m}.bend as Tb\nimport ./PyraTable.bend as Ta\nimport ./WeaverStep.bend as St\n\n# The check of WeaverStep.bend for the states of a {w} in front of a print.\n# Written by explore/phase/gen_step_tables.py.\n\n" + body(name, n, g))
