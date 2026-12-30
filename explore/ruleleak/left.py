import sys
src=open(sys.path[0]+'/drawings.py').read().split("for k,top in")[0]; exec(src)
def sym(w,h,ss,v,c0):
    out=[]
    for f in range(8):
        W,H=(w,h) if f<4 else (h,w)
        def c(x,y,s):
            if f>=4:x,y=y,x
            if f&1:x=W+2-s-x
            if f&2:y=H+2-s-y
            return x,y
        out.append((W,H,tuple(sorted(c(x,y,2) for x,y in ss)),c(*v,1),c(*c0,1)))
    return min(out)
def run(k,top,sandin):
  st={};left={}
  def no(r): st[r]=st.get(r,0)+1
  for w in range(2,14):
   for h in range(2,14):
    if not 4*k+3<=w*h<=top: continue
    for ss in draws(w,h,k):
      cov={(i+a,j+b) for i,j in ss for a in(0,1) for b in(0,1)}
      cells=[(i,j) for i in range(1,w+1) for j in range(1,h+1) if (i,j) not in cov]
      sides=lambda c:(c[0]==1)+(c[0]==w)+(c[1]==1)+(c[1]==h)
      for v in cells:
        fr=set(cells)-{v}
        free={i:[c for c in ring(i) if c in fr] for i in ss}
        if any(not f for f in free.values()): continue
        lk=set(); bad=False
        for i in ss:
          if len(free[i])==1:
            c=free[i][0]
            if any(x in fr for x in around(c)): continue
            if sides(c)==0: bad=True;continue
            if sides(c)>=2 and any(c in free[j] for j in ss if j!=i): continue
            lk.add(c)
        if bad or not lk: continue
        no('all')
        # raw reaches a smelter only from a cell that isn't a leak, or by a leak from a reached smelter
        got={i for i in ss if any(c not in lk for c in free[i])}
        while 1:
          new={i for i in ss if i not in got and any(c in free[j] for c in lk if c in free[i] for j in got)}
          if not new: break
          got|=new
        if len(got)<k: no('nothing to draw from'); continue
        rest=[c for c in fr if c not in lk]
        need=1+sandin+(any(not(set(free[i])&lk) for i in ss))
        if sum(map(sides,rest))<need: no('too few sides'); continue
        for c in lk: left.setdefault(sym(w,h,ss,v,c),len(lk))
        no('left')
  print('==',k,st,len(left))
  for (w,h,ss,v,c),n in sorted(left.items()):
    g=[['.']*w for _ in range(h)]
    for n0,(i,j) in enumerate(ss):
        for a in(0,1):
            for b in(0,1): g[j+b-1][i+a-1]='ABCDE'[n0]
    g[v[1]-1][v[0]-1]='n'; g[c[1]-1][c[0]-1]='u'
    print(w,h,'leaks',n); print('\n'.join(''.join(r) for r in g[::-1]))
run(3,17,1); run(5,27,2)
