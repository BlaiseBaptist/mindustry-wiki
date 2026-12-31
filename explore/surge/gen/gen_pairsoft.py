# Writes model/SurgePairSoft.bend: SurgeClimb.bend's law for the quick (titanium) belts of PyraBelt.bend.
from pairlib import HERE, MODEL
P, ps = 10, [f'p{k}' for k in range(10)]
t = '''import Base
import ./Machine.bend as M
import ./PyraBelt.bend as Bt
import ./PyraTable.bend as Ta
import ./SurgeSoft.bend as Sf

# On the titanium conveyor's list of PyraBelt.bend an item that comes makes the belt
# wait at most 5 visits longer, checked page by page.
# Written by explore/surge/gen/gen_pairsoft.py.

'''
for k in range(P): t += f'def ins_{k}() -> M.Yes(Sf.page_soft(Bt.ins_{k}(), Bt.ins(), 5n)):\n  {{==}}\n\n'
e = '{==}'
for k in reversed(range(P)): e = f"Ta.both(Sf.page_soft(p{k}, rs, step), Sf.pages_soft([{', '.join(ps[k + 1:])}], rs, step), h{k}, {e})"
t += f"def ins_all({', '.join(f'+{p}: Ta.Page' for p in ps)}, +rs: +List<Ta.Page>, +step: Nat, +e: {{[{', '.join(ps)}] == rs : +List<Ta.Page>}}, {', '.join(f'+h{k}: M.Yes(Sf.page_soft(p{k}, rs, step))' for k in range(P))}) -> M.Yes(Sf.pages_soft(rs, rs, step)):\n  %e : M.Yes(Sf.pages_soft(_, rs, step))\n  {e}\n\n"
t += f"def ins_soft() -> M.Yes(Sf.pages_soft(Bt.ins(), Bt.ins(), 5n)):\n  ins_all({', '.join(f'Bt.ins_{k}()' for k in range(P))}, Bt.ins(), 5n, {{==}}, {', '.join(f'ins_{k}()' for k in range(P))})\n"
open(f'{MODEL}/SurgePairSoft.bend', 'w').write(t)
