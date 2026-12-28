"""row20.py N OUTDIR SEED: k=20 starts with the bottom row UQ PQ JP QP QU (or its variants) and random levellers."""
import random,sys
R=random.Random(int(sys.argv[3]))
for n in range(int(sys.argv[1])):
    bot=[R.choice(['UQ','vQ','CQ','AQ']),'PQ','JP',R.choice(['QP','QP','QP','JP']),R.choice(['Qv','vQ','QQ'])]
    if bot[3]=='JP': bot[3]='QP'
    top=[R.choice(['QU','QU','QC','QA','Q^','^Q']) for _ in range(5)]
    up=[R.choice(['UU','UU','UC','CU','AU','UA','CC','AC','CA']) for _ in range(5)]
    dn=[R.choice(['UU','UU','UC','CU','AU','UA','CC','AC','CA']) for _ in range(5)]
    top[4]=R.choice(['QU','QC','QA','Q^'])
    for i in (1,3):
        spot=R.choice(['up','dn','top'])
        if spot=='up': up[i]=R.choice(['NU','UN'])
        if spot=='dn': dn[i]=R.choice(['NU','UN'])
        if spot=='top': top[i]='QN'
    r=[''.join('ss'+t for t in top),'Ssss'*5,''.join(u+'Ss' for u in up),''.join('ss'+d for d in dn),'Ssss'*5,''.join(b+'Ss' for b in bot)]
    outs=[]
    for i,t in enumerate(top):
        for j in(0,1):
            if t[j] in'Q': outs.append((4*i+2+j,5,'north'))
    for i,t in enumerate(bot):
        for j in(0,1):
            if t[j] in'QJ': outs.append((4*i+j,0,'south'))
    open(f'{sys.argv[2]}/{n:04d}.txt','w').write('\n'.join(r)+'\nin coal 9 0 south\nin sand 4 0 south\nin sand 13 0 south\n'+''.join('out %d %d %s\n'%o for o in outs))
