import sys,re,collections
S='/tmp/claude-0/s/087581583121/scratchpad'
sys.path.insert(0,S+'/wt/explore/left')
from cases import *
c=collections.OrderedDict()
N={'Inert':'.','Hub':'R','End':'E','Gate':'G','Cross':'X','Tray':'T'}
for x in 'BC':
  for l in open(f'{S}/col/explore/columns/p{x}.txt'):
    if l[0]!='V': continue
    w,k,ks,ps=parse(x+l[1:]); k=l.split('|')[0].split()[2]
    if ks[2][0]!='Inert': continue
    f=[N.get(a, ('L' if a=='Link' else a[0])+(b.split(', ')[-1] if b else '')) for a,b in ks]
    left=' '.join(f[:2]); right=' '.join(re.sub('[RG]|F[56]','*',a) for a in f[3:])
    out=''.join(str(j) for j,d,v in ps if v==4 and j<2)
    c.setdefault((w,k,left+' | '+right,'out@'+out),[]).append(l)
for k,v in sorted(c.items()): print(*k,len(v))
