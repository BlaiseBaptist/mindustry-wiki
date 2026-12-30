import glob,margin
S={}
for f in glob.glob('*.txt'):
    if f in('picks.txt','pool.txt'): continue
    for b in open(f).read().split('\n\n'):
        b=b.rstrip()
        if b.startswith('score') and 'MIX' not in b and len(b.split('\n'))==7 and len(b.split('\n')[1])==7: S.setdefault('\n'.join(b.split('\n')[1:6]),b)
R=[]
for b in S.values():
    o,node=margin.marg(b); g,_=margin.parse(b)
    q=[(x,y) for y in range(5) for x in range(7) if g[y][x] in 'PQ']
    if not node or (len(q)==2 and (q[0][0]==q[1][0] or q[0][1]==q[1][1])): continue
    # sand: no unloader may have to feed more than three
    if o[1][4]>0 or o[0][4]>0: continue
    if o[1][0]<-5 or o[0][0]<-15: continue
    R.append((-(o[0][0]+o[1][0]),b))
R.sort(); print(len(R)); open('pool.txt','w').write('\n\n'.join(b for _,b in R)+'\n\n')
