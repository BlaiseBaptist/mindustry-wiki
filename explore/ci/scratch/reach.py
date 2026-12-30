import re,sys,collections
f=sys.argv[1]; roots=sys.argv[2:]
defs={}
for bl in open(f).read().split('\n\n'):
    if ' : ' not in bl: continue
    k,rest=bl.split(' : ',1); defs[k.strip()]=rest
tok=re.compile(r"[A-Za-z_][\w.]*")
def mod(k): return k.split('_3a_')[0].split('_2f_')[-1] if '_3a_' in k else '(top)'
refs={k:{t for t in tok.findall(v) if t in defs} for k,v in defs.items()}
start=[k for k in defs if any(re.search(r,k) for r in roots)] if roots else [k for k in defs]
print('roots',len(start), start[:6])
seen=set(start);todo=list(start)
while todo:
    for r in refs[todo.pop()]:
        if r not in seen: seen.add(r);todo.append(r)
tot=collections.Counter();us=collections.Counter()
for k in defs:
    tot[mod(k)]+=len(defs[k])
    if k in seen: us[mod(k)]+=len(defs[k])
print('all',sum(tot.values())//1000,'used',sum(us.values())//1000)
print('UNUSED',[(m,tot[m]//1000) for m in tot if us[m]==0 and tot[m]>200])
print('LITTLE',[(m,us[m]//1000,tot[m]//1000) for m in tot if 0<us[m]<tot[m]*.1 and tot[m]>20000])
