// turns P [G] [K]: the race of race.cpp counted in moves of unloader U, not ticks. Weights in 1/22 sand:
//   +22 for a sand move, +(P - 44) for a craft of C or D, +Q for a craft of A, -(6 P + 3 Q) / 22 for each move's time
// (60/11 ticks, 3/22 of a craft). A hole at A lasts at most G moves. K holes at C or D stand for K or more;
// each hole beyond K has its refill (one move) paid when it is made.
// No negative cycle: whatever happens, C and D fall behind by a bounded amount of sand; prints the size of the potential.
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
using namespace std;
int main(int n,char**v){
  int P=atoi(v[1]),G=n>2?atoi(v[2]):2,K=n>3?atoi(v[3]):3,S=22,Q=n>4?atoi(v[4]):22,q=(6*P+3*Q)/22; if((6*P+3*Q)%22){puts("not whole");return 1;}
  int perm[6][3]={{0,1,2},{0,2,1},{1,0,2},{1,2,0},{2,0,1},{2,1,0}}; int B=K+1;
  auto pid=[&](int*r){for(int i=0;i<6;i++)if(perm[i][0]==r[0]&&perm[i][1]==r[1])return i;abort();};
  int N=B*B*B*2*18*(G+1); vector<int> W(N,0);
  auto id=[&](int*h,int l,int o,int e){return ((((h[0]*B+h[1])*B+h[2])*2+l)*18+o)*(G+1)+e;};
  bool ch=true; int it,lo=0;
  for(it=0;it<5000&&ch&&lo>-20000;it++){ ch=false;
    for(int a=0;a<B;a++)for(int c=0;c<B;c++)for(int d=0;d<B;d++)for(int l=0;l<2;l++)for(int o=0;o<18;o++)for(int e=0;e<=G;e++){
      int h[3]={a,c,d}; int&me=W[id(h,l,o,e)]; int best=me;
      auto to=[&](int*g,int l2,int o2,int e2,int w){best=min(best,w+W[id(g,l2,o2,e2)]);};
      // between moves: crafts, coal for A
      for(int i=0;i<3;i++){int g[3]={a,c,d}; if(!i&&g[0]==K)continue; int deep=g[i]==K; g[i]=min(K,g[i]+1); to(g,l,o,e,(i?P-2*S:Q)-deep*q);}
      if(a>0){int g[3]={a-1,c,d}; to(g,l,o,0,0);}
      // a move
      if(a>0&&e>=G) goto done; {
      int e2=a>0?e+1:0; bool did=false;
      if(l==1&&(a||c||d)){
        int r[3]; for(int i=0;i<3;i++)r[i]=perm[o/3][i]; int old=o%3;
        auto key=[&](int i){return (h[i]==0?100:20-h[i])*4-(i==old?1:0);};
        stable_sort(r,r+3,[&](int x,int y){return key(x)<key(y);});
        if(h[r[2]]!=h[r[0]]||h[r[2]]==K){ int K0=h[r[2]]==K&&h[r[0]]==K; int f=r[2],t=r[0]; // from f to t: r is sorted by load, least first, so t has the most holes
          int g[3]={a,c,d}; int o2=pid(r)*3+(3-f-t); int e3;
          // keys: a full block (0 holes) has the greatest load
          g[t]--; g[f]=min(K,g[f]+1); e3=g[0]>0?(a>0?e2:1):0;
          if(!K0) to(g,0,o2,e3,-q);
          if(h[t]==K&&t>0){ int u[3]={g[0],g[1],g[2]}; u[t]=K; if(f==0||h[f]<K){ u[f]=min(K,h[f]+1); to(u,0,o2,u[0]>0?(a>0?e2:1):0,0);} }
          if(K0) to(h,0,o2,e2,0);
          did=true; }
        else { to(h,0,pid(r)*3+old,e2,0); did=true; } // nothing to move: sand's turn comes a tick later
      }
      if(!did) for(int k=1;k<3;k++){int r[3]={k,3-k,0}; to(h,1,pid(r)*3+(3-k),e2,S-q);} }
      done:
      if(best<me){me=best;ch=true;lo=min(lo,best);}
    } }
  printf("P=%d G=%d K=%d Q=%d: %s after %d rounds, least %d (22 a sand)\n",P,G,K,Q,ch?"FALLS BEHIND":"holds",it,lo);
}
