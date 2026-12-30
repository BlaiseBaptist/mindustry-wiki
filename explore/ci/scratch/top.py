import sys,collections
S='/tmp/claude-0/s/093269218101/scratchpad/'
def nm(k): 
    k=k.replace('_3a_',':').split('_2f_')[-1].split('/')[-1]
    return k.replace('__','_')
for f in sys.argv[1:]:
    fe=collections.Counter();em=collections.Counter();ke=collections.Counter();tot={}
    for p,isk in ((S+'fe2.'+f,0),(S+'out.prof.'+f,1)):
        try: L=open(p)
        except: continue
        for l in L:
            q=l.rstrip('\n').split('\t')
            if len(q)!=2 or not q[0].isdigit(): continue
            t=int(q[0])/1e6;k=q[1]
            if k[0]=='(': tot[k]=tot.get(k,0)+t; continue
            if isk: ke[nm(k)]+=t
            elif k.startswith('EMIT '): em[nm(k[5:]).split('.q')[0]]+=t
            else: fe[nm(k)]+=t
    print('==',f,{k:round(v) for k,v in tot.items()},'check',round(sum(fe.values())),'emit',round(sum(em.values())),'kernel',round(sum(ke.values())))
    a=collections.Counter()
    for c in (fe,em,ke): a.update(c)
    for k,v in a.most_common(22): print('  %6.1f  check %5.1f  emit %5.1f  kernel %5.1f  %s'%(v,fe[k],em[k],ke[k],k))
