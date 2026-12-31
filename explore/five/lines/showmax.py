import sys,numpy as np,roomfind as R,maxlp as M,collections
AS,An,GS,GT,k=M.data(sys.argv[1]); c=np.load(sys.argv[2])['c']; v=M.viol(c,GS,GT,An,k); VS,VT=GS@c.T,GT@c.T; i=VS.argmax(1); j=VT.argmax(1)
for q in range(len(c)): print(q,R.show(c[q])[:420])
C=collections.defaultdict(float)
for r in np.nonzero(v>.01)[0]: C[(R.K[k[r]],i[r],j[r])]+=v[r]
print(sorted(C.items(),key=lambda z:-z[1])[:14])
for r in np.argsort(-v)[:int(sys.argv[3])]: print('%.1f'%v[r],R.K[k[r]],'piece %d>%d V %.0f>%.0f'%(i[r],j[r],VS[r].max(),VT[r].max()),R.say(AS[r][:R.NV]))
