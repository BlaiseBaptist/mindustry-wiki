// The race at unloader U of five-smelters (between A, C and D), when C and D are short of sand: how much sand can
// the adversary keep from them for ever? Coal: A gets every coal that comes (gate O serves it first), one at the
// latest every GAP ticks. C and D finish crafts at any time, but pay MU for each; A at any time in 40 to 41 ticks.
// Ties between equally full smelters go as the adversary likes.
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
  // state: tau 0..59, pA 0..40, e 0..GAP-1 (ticks since the last coal), cA,c1,c2, last (0 coal,1 sand)
  int NA=fixA?40:1; size_t N=(size_t)60*NA*GAP*K*K*K*2; vector<int> V(N,0);
  auto id=[&](int t,int p,int e,int x,int y,int z,int l){return ((((((size_t)t*NA+p)*GAP+e)*K+(x-LOW))*K+(y-LOW))*K+(z-LOW))*2+l;};
  int it; bool ch=true; int lo=0;
  for(it=0;it<4000&&ch;it++){ ch=false; lo=0;
    for(int t=0;t<60;t++)for(int p=0;p<NA;p++)for(int e=0;e<GAP;e++)for(int x=LOW;x<=10;x++)for(int y=LOW;y<=10;y++)for(int z=y;z<=10;z++)for(int l=0;l<2;l++){
      size_t me=id(t,p,e,x,y,z,l); int best=V[me];
      // V(s) = min over adversary moves of weight + V(s'): lower is worse for us
      // order in a tick: U first, then crafts, then coal comes
      struct O{int t,x,y,z,l,w;}; O o[8];int no=0;
      int now=t+11;
      if(now<60) o[no++]={now,x,y,z,l,0};
      else { bool coalp = x<10||y<10||z<10;
        if(l==1&&coalp){ // coal's turn
          int c[3]={x,y,z}; bool full=x==10||y==10||z==10; int mn=min(x,min(y,z)),mx=max(x,max(y,z));
          if(!full&&mn==mx) o[no++]={60-0>=60?59:0,x,y,z,0,0}; // nothing moves: tries again next tick (timer kept at the top)
          else for(int i=0;i<3;i++)if(c[i]==mn)for(int j=0;j<3;j++)if(j!=i&&c[j]==mx){int d[3]={x,y,z};d[i]++;d[j]--;o[no++]={now-60,d[0],min(d[1],d[2]),max(d[1],d[2]),0,0};}
        } else o[no++]={now-60,x,y,z,1,S};
      }
      for(int i=0;i<no;i++){ O q=o[i];
        for(int k=0;k<4;k++){ int y2=q.y-(k&1),z2=q.z-(k>>1&1); int w=q.w-P/20+__builtin_popcount(k)*(P-2*S); if(y2<LOW||z2<LOW)continue; int yy=min(y2,z2),zz=max(y2,z2);
          for(int ca=0;ca<2;ca++){ int xx=q.x,pp=p; if(fixA){ if(p==NA-1){ if(ca==0){ xx--; pp=0; } else continue; } else { if(ca)continue; pp=p+1; } } else if(ca)continue;
            if(xx<LOW)continue;
            for(int in=0;in<2;in++){ int ee=in?0:e+1; if(ee>=GAP)continue; int x3=in?min(10,xx+1):xx;
              int v=w+V[id(q.t,pp,ee,x3,yy,zz,q.l)]; if(v<best)best=v; } } } }
      if(best<V[me]){V[me]=best;ch=true;} lo=min(lo,V[me]);
      if(best!=V[me])abort();
      if(y!=z) V[id(t,p,e,x,z,y,l)]=V[me];
    }
    if(lo<-40000)break;
  }
  printf("P=%d GAP=%d LOW=%d: %s after %d rounds, least %d (in 1/%d sand)\n",P,GAP,LOW,ch?"FALLS BEHIND":"holds",it,lo,S);
}
