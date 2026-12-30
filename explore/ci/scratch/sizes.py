import re,sys,collections
c={};
for bl in open(sys.argv[1]).read().split('\n\n'):
    k=bl.split(' : ',1)[0]; c[k]=c.get(k,0)+len(bl)
m=collections.Counter()
for k,v in c.items(): m[k.split('_3a_')[0].split('_2f_')[-1]]+=v
print(len(c),sum(c.values())); print([(k,v//1000) for k,v in m.most_common(16)])
for k,v in sorted(c.items(),key=lambda x:-x[1])[:25]: print(v//1000,k)
