# Longer search for the constants of src_lines.py: rounds of 40 s, each from the best points so far. src_climb.py SECONDS FILE
import sys,random,time,json
import src_lines as L
from multiprocessing import Pool
def go(a):
  sd,b,T=a;R=random.Random(sd);t0=time.time();b=tuple(b);temp=0
  while time.time()-t0<T and b[0]>0:
    q=dict(b[1])
    for k in R.sample(list(q),R.choice([1,1,2,2,3,4])):
      q[k]+=R.choice([-1,1])*(R.choice([1,2,5]) if k in('x','z','cap','cap2','wv','wv1','wv2','cs') else 0 if k=='cv' else R.choice([1,2,5,10]) if k[:2]=='wu' else R.choice([5,10,20,50,100]))
    if min(q.values())<0:continue
    hot=[(n,k) for n,k,_,_ in b[2]];L.JOBS=hot+[j for j in ALL if j not in hot]
    s,o=L.score(q,b[0])
    if s<=b[0]:b=(s,q,o)
  return b
ALL=list(L.JOBS)
if __name__=='__main__':
  T=int(sys.argv[1]);f=sys.argv[2];t0=time.time();r=0
  st=[{'cv': 30, 'cs': 206, 'wv': 19, 'wu': 125, 't0': 530, 't1': 350, 'C': 9630, 'x': 6, 'cap': 187, 'cap2': 198, 'wv1': 13, 'wu1': 122, 'r0': 390, 'r1': 70, 'C1': 9590, 'z': 6, 'wv2': 11, 'wu2': 137, 's0': 250, 's1': 420, 'C2': 9630},{'cv': 30, 'cs': 202, 'wv': 13, 'wu': 122, 't0': 310, 't1': 10, 'C': 9980, 'x': 3, 'cap': 173, 'cap2': 196, 'wv1': 11, 'wu1': 115, 'r0': 340, 'r1': 80, 'C1': 9280, 'z': 6, 'wv2': 16, 'wu2': 137, 's0': 390, 's1': 400, 'C2': 9360},{'cv': 30, 'cs': 198, 'wv': 15, 'wu': 117, 't0': 200, 't1': 80, 'C': 9930, 'x': 1, 'cap': 191, 'cap2': 199, 'wv1': 11, 'wu1': 120, 'r0': 410, 'r1': 190, 'C1': 9480, 'z': 8, 'wv2': 13, 'wu2': 133, 's0': 330, 's1': 360, 'C2': 9480}]
  with Pool(3) as p:
    P=p.map(L.score,st);B=[(P[i][0],st[i],P[i][1]) for i in range(3)]
    while time.time()-t0<T and min(b[0] for b in B)>0:
      r+=1;N=p.map(go,[(r*10+i,B[i%len(B)],40) for i in range(3)]);B=sorted(N,key=lambda b:b[0])
      if r%5==0:B[2]=B[0]
      open(f,'a').write(json.dumps([round(B[0][0],1),B[0][1],[(n,k,round(v,1)) for n,k,v,_ in B[0][2]]])+'\n')
