# How far `lag - stock - v` may run up while P can't give but Q still takes from L: a potential for each phase of L and P.
import itertools
def nxt(s):
  room,L,bl,fL,fP=s;out=[]           # L: places free in L (0,1,2+)
  if fL and fP: out.append(((room,L,bl,0,0),7-20)) # tick with P>=2: v from 20 back to 40
  if not fL:
    out.append(((room,min(2,L+1) if bl else L,1-bl,1,fP),0))
  if not fP:
    if not room and L==0: out.append(((room,L,bl,fL,1),20))
    else:
      if room: out+= [((0,L,bl,fL,1),0),((1,L,bl,fL,1),0)]
      if L: out.append(((room,L-1,bl,fL,1),0))
      if L==2: out.append(((room,2,bl,fL,1),0))
  if not room: out.append(((1,L,bl,fL,fP),0))
  return out
S=list(itertools.product((0,1),(0,1,2),(0,1),(0,1),(0,1)));z={s:0 for s in S}
for it in range(200):
  ch=False
  for s in S:
    for t,d in nxt(s):
      if z[t]<z[s]+d: z[t]=z[s]+d;ch=True
  if not ch:break

if __name__=='__main__':
  for s in S: print(s,z[s])
