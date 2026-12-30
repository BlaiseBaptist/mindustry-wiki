#!/usr/bin/env python3
"""check.py: writes check.c, the relations of model.py as C. The program reads records from trace.rs (kind, then the real numbers of the state),
keeps the ghosts itself, and says for each event whether the model allows it. Kinds: -1 a new run, else a place in NAMES."""
import model as m, sys
from z3 import *
NAMES=['tick']+[x for x in m.X]+['6','8','k','P','O']
def c(e):
    d=e.decl().kind(); a=[c(x) for x in e.children()] if d!=Z3_OP_UNINTERPRETED else []
    if is_int_value(e): return str(e.as_long())
    if is_true(e): return '1'
    if is_false(e): return '0'
    if d==Z3_OP_UNINTERPRETED: n=e.decl().name(); return ('t[%d]'%m.VARS.index(n[:-1])) if n.endswith("'") else 's[%d]'%m.VARS.index(n)
    ops={Z3_OP_AND:'&&',Z3_OP_OR:'||',Z3_OP_ADD:'+',Z3_OP_SUB:'-',Z3_OP_MUL:'*',Z3_OP_LE:'<=',Z3_OP_GE:'>=',Z3_OP_LT:'<',Z3_OP_GT:'>',Z3_OP_EQ:'=='}
    if d in ops: return '('+ops[d].join(a)+')'
    if d==Z3_OP_DISTINCT: return '(%s!=%s)'%tuple(a)
    if d==Z3_OP_NOT: return '!'+a[0]
    if d==Z3_OP_IMPLIES: return '(!%s||%s)'%tuple(a)
    if d==Z3_OP_ITE: return '(%s?%s:%s)'%tuple(a)
    if d==Z3_OP_UMINUS: return '(-%s)'%a[0]
    raise Exception(e.decl())
s,t=m.st(''),m.st("'"); ev=m.events(s,t); N=len(m.STATE); o=[]
o.append('#define LL %d\n#define ZZ {int z=%d;t[z]=t[z+1]=t[z+2]=t[z+3]=t[z+4]=0;}\n#define NN %d\n#define VV %d\n#define I6 %d\n#include <stdio.h>\n#include <string.h>\n#define N %d\n#define V %d\ntypedef int I;'%(m.VARS.index('L'),m.VARS.index('Zc'),m.VARS.index('n'),m.VARS.index('v'),m.VARS.index('i6'),N,len(m.VARS)))
rel={k:c(e) for k,e in ev.items()}
for x in m.X: rel[x]='(%s||%s)'%(rel.pop(x+'+'),rel.pop(x+'-'))
o+=['static int r%d(I*s,I*t){return %s;}'%(j,rel[n]) for j,n in enumerate(NAMES)]
o.append('static int rng(I*s){return %s;}'%c(m.rng(s)))
g=['static void gh(int j,I*s,I*t){']
for n,G in m.GH.items():
    g.append('if(j==%d){'%NAMES.index(n)+''.join('I g%d=%s;'%(i,c(x)) for i,x in enumerate(G))+''.join('t[%d]=g%d;'%(m.VARS.index(m.GHOST[i]),i) for i in range(len(m.GHOST)))+'}')
o+=g+['else '*0+'}']
FL={n:m.VARS.index('f'+n) for n in NAMES[1:]}; gi=[m.VARS.index(x) for x in m.GHOST]
o.append('''static const char*nm[]={%s};static const char*vn[]={%s};
int main(){static short buf[1<<16];I s[V],t[V];long cnt[16]={0},bad[16]={0},runs=0,seen=0;int fl[]={0,%s};size_t m;int k=0;static short rec[N+1];memset(s,0,sizeof s);
int fresh=1; while(fread(rec,2,N+1,stdin)==N+1){int j=rec[0];
 for(int i=0;i<N;i++)t[i]=rec[i+1]; for(int i=N;i<V;i++)t[i]=s[i];
 if(j<0){runs++;ZZ t[VV]=0;for(int i=N;i<V;i++)t[i]=1; {int z=NN;for(int q=1;q<=3;q++)t[z+q]=t[z]>=q?23-5*(t[z]-q):0;} memcpy(s,t,sizeof s);continue;}
 %s
 if(j==0)for(int i=N;i<V;i++)t[i]=0; else t[fl[j]]=1;
 t[VV]=s[VV]; t[LL]=s[LL]+(j==0?5:j>=1&&j<=5&&s[j-1]>=1&&s[j+4]>=2?-1:0); if(j==6){int q=0;for(int i=0;i<10;i++)q|=t[i]!=s[i]; if(q)t[VV]=(t[2]==s[2]&&t[7]==s[7]); else if(t[I6]==2&&t[I6-1]<60)t[VV]=0;}
 gh(j,s,t); int ok;
 switch(j){%s default:ok=0;}
 cnt[j]++; if(!ok||!rng(t)){ if(bad[j]++<3){printf("NOT ALLOWED %%s\\n  before",nm[j]);for(int i=0;i<V;i++)printf(" %%s=%%d",vn[i],s[i]);printf("\\n  after ");for(int i=0;i<V;i++)if(t[i]!=s[i])printf(" %%s=%%d",vn[i],t[i]);puts("");}}
 memcpy(s,t,sizeof s);}
 printf("%%ld runs;",runs);for(int j=0;j<%d;j++)printf(" %%s %%ld (%%ld not allowed)",nm[j],cnt[j],bad[j]);puts("");return 0;}'''%(
 ','.join('"%s"'%n for n in NAMES),','.join('"%s"'%n for n in m.VARS),','.join(str(FL[n]) for n in NAMES[1:]),
 ''.join('t[%d]=s[%d];'%(i,i) for i in gi),''.join('case %d:ok=r%d(s,t);break;'%(j,j) for j in range(len(NAMES))),len(NAMES)))
open(sys.argv[1],'w').write('\n'.join(o))
