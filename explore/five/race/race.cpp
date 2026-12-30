// The race at unloader U of five-smelters (between A, C and D), when C and D are short of sand: how much sand can
// the adversary keep from them for ever? Coal: A gets every coal that comes (gate O serves it first), one at the
// latest every GAP ticks. C and D finish crafts at any time, but pay MU for each; A at any time in 40 to 41 ticks.
// Ties between equally full smelters go by the unloader's counters and its last order, as in the game; who of C and D
// gets the sand is up to the adversary.
// Weight: each craft of C or D asks for 2 sand; each sand turn brings 1. We look for a potential V with
//   V(next) <= V(now) + SAND * (sand moved) - 2 * SAND * (crafts) + MU * crafts' price - ...
// i.e. for a cycle in which sand falls behind: a negative cycle of the weights
//   +SAND per sand turn, +(P - 2 SAND) per craft, -2 P / 40 per tick   (P: price of a craft, keeps crafts at 2 in 40 ticks)
// Prints whether there is one, and the range of V otherwise.
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
using namespace std;
int GAP=8, LOW=6, MARGIN=0;
int main(int n,char**a){
  int P=atoi(a[1]); if(n>2)GAP=atoi(a[2]); if(n>3)LOW=atoi(a[3]); int S=20*(n>4?atoi(a[4]):1); // weights in 1/20 so 2P/40 = P/20 whole
  int fixA = n>5?atoi(a[5]):1; // 1: A crafts every 40 ticks exactly or 41; 0: A's crafts ignored
  int K=11-LOW; // coal levels LOW..10
  // state: tau 0..59, pA 0..40, e 0..GAP-1 (ticks since the last coal), coal of A, C, D, last (0 coal,1 sand),
  // o: order of the three (6) and which one was not in the last move (3)
  int NA=fixA?40:1; size_t N=(size_t)60*NA*GAP*K*K*K*2*18; vector<int> V(N,0);
  int perm[6][3]={{0,1,2},{0,2,1},{1,0,2},{1,2,0},{2,0,1},{2,1,0}};
  auto pid=[&](int*q){for(int i=0;i<6;i++)if(perm[i][0]==q[0]&&perm[i][1]==q[1]&&perm[i][2]==q[2])return i;abort();};
  auto id=[&](int t,int p,int e,int*c,int l,int o){return (((((((size_t)t*NA+p)*GAP+e)*K+(c[0]-LOW))*K+(c[1]-LOW))*K+(c[2]-LOW))*2+l)*18+o;};
  int it; bool ch=true; int lo=0;
  for(it=0;it<3000&&ch;it++){ ch=false; lo=0;
    for(int t=0;t<60;t++)for(int p=0;p<NA;p++)for(int e=0;e<GAP;e++){int c[3];for(c[0]=LOW;c[0]<=10;c[0]++)for(c[1]=LOW;c[1]<=10;c[1]++)for(c[2]=LOW;c[2]<=10;c[2]++)for(int l=0;l<2;l++)for(int o=0;o<18;o++){
      size_t me=id(t,p,e,c,l,o); int best=V[me];
      struct O{int t,c[3],l,o,w;}; O q[3];int no=0; int now=t+11;
      auto add=[&](int tt,int*d,int ll,int oo,int w){O&z=q[no++];z.t=tt;for(int i=0;i<3;i++)z.c[i]=d[i];z.l=ll;z.o=oo;z.w=w;};
      if(now<60) add(now,c,l,o,0);
      else { bool coalp=c[0]<10||c[1]<10||c[2]<10;
        if(l==1&&coalp){
          int r[3]; for(int i=0;i<3;i++) r[i]=perm[o/3][i];
          int old=o%3; auto key=[&](int i){return (c[i]==10?100:c[i])*4-(i==old?1:0);};
          stable_sort(r,r+3,[&](int x,int y){return key(x)<key(y);});
          int to=r[0],from=r[2];
          if(c[to]==c[from]) add(59,c,0,pid(r)*3+old,0);
          else { int d[3]={c[0],c[1],c[2]}; d[to]++; d[from]--; add(now-60,d,0,pid(r)*3+(3-to-from),0); }
        } else for(int k=1;k<3;k++){ int r[3]={k,3-k,0}; add(now-60,c,1,pid(r)*3+(3-k),S); }
      }
      for(int i=0;i<no;i++){ O&z=q[i];
        for(int k=0;k<4;k++){ int d[3]={z.c[0],z.c[1]-(k&1),z.c[2]-(k>>1&1)}; int w=z.w-P/20+__builtin_popcount(k)*(P-2*S); if(d[1]<LOW||d[2]<LOW)continue;
          int pp=p; if(fixA){ if(p==NA-1){d[0]--;pp=0;} else pp=p+1; } if(d[0]<LOW)continue;
          for(int in=0;in<2;in++){ int ee=in?0:e+1; if(ee>=GAP)continue; int f[3]={in?min(10,d[0]+1):d[0],d[1],d[2]};
            int v=w+V[id(z.t,pp,ee,f,z.l,z.o)]; if(v<best)best=v; } } }
      if(best<V[me]){V[me]=best;ch=true;} lo=min(lo,V[me]);
    }}
    if(lo<-6000)break;
  }
  printf("P=%d GAP=%d LOW=%d: %s after %d rounds, least %d (in 1/%d sand)\n",P,GAP,LOW,ch?"FALLS BEHIND":"holds",it,lo,S);
}
