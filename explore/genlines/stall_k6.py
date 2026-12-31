"""The stall of graphite k6-5x6, tick by tick: run in this folder (needs dur.py). Unfinished working script."""
from dur import *
ps=[(0,757,17),(0,1728,21),(0,465,273),(0,1128,12)]
p=Print(D['graphite/k6-5x6']); p.flow(); rng=random.Random(3); sim=Free(p,True,rng); off={}
for i,a,l in ps:
    for t in range(a,a+l): off.setdefault(t,set()).add(i)
print('order',[p.B[k].b+str((p.B[k].x,p.B[k].y)) for k in sim.todo if k<len(p.B)]); print('near R7',[(p.B[j].b,d) for j,d in sim.near[7]])
ev=[]
sim.watch=lambda s,w,k,*a: ev.append((s.time,w,k,a)) if w=='got' else None
short=lambda l:''.join(i[0] for i,_ in l)
for t in range(4110):
    sim.begin()
    if 0 not in off.get(t,()): sim.feed(0,6)
    ev.clear(); sim.run()
    if t>=2300 and t%90==0 or 4000<=t<4040: 
        j=sim.cells[8]['lanes']; print(t,'step',[sim.cells[k]['step']%5 if t<4000 else sim.cells[k]['step'] for k in p.makers],'made',[sim.cells[k]['made'] for k in p.makers],'coal',[sim.cells[k]['coal'] for k in p.makers],'R7',(sim.cells[7]['item'] or '-')[0],'lanes ENWS',*[short(l) or '-' for l in j],'clock%5',sim.clock%5, [(p.B[k].b[:6],k,a[1][0],a[0]) for _,_,k,a in ev if k in (7,8)] if t>=4000 else '')
