// Looks for the worst start, update order and arrivals of six(): how many smelter ticks can be waited while both stocks stay high?
// Ties of an unloader go to the neighbour unused for longest, as in the game. usage: worst SEED SECONDS HC HS MODE(0 all,1 coal,2 sand)
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <random>
#include <chrono>
#include <vector>
#include <algorithm>
using namespace std;
enum{A,B,C,D,E,F}; const int W[2]={40,20}; const int L=200;
const int UO[4]={0,0,1,1},UN[4]={3,4,3,2}; const int UG[4][4]={{A,D,E},{B,C,D,F},{A,B,D},{C,F}};
const int FN[2]={2,3},FE[2][3]={{A,B},{D,E,F}};
struct G{ int x[6][2],r[6],end[2],lk[2],turn[2],t[4],rank[4][4],ord[14],lev[2],phase; unsigned char arr[L][2]; int l; };
int HC,HS,MODE,KAP=60; bool show=false; int last[2];
int run(const G&g0){ G g=g0; int total=0,top=-999; last[0]=last[1]=-1;
  double debt[2]={0,0}; 
  for(int t=0;t<L;t++){ bool jam[2]={};
    auto P=[&](int o){int p=0;for(int i=0;i<6;i++)p+=W[o]*g.x[i][o]+g.r[i]-39;return p+W[o]*(g.end[o]+g.lk[o]+g.lev[o]);};
    bool hc=P(0)>=HC,hs=P(1)>=HS; if(MODE!=1&&MODE!=2&&MODE!=10?!(hc&&hs):MODE==1?!hc:!hs) break;
    for(int o=0;o<2;o++){ double rate=double(g.l)/W[o]; bool must=debt[o]+rate>=1; int b=(must&&g.lev[o]<5)||g.arr[t][o]; debt[o]=max(debt[o]+rate-b,0.0); int tot=g.lev[o]+b,k=min(tot,10-g.lk[o]); g.lk[o]+=k; jam[o]=tot-k>5; g.lev[o]=min(tot-k,5); }
    int wc=0,ws=0;
    for(int q=0;q<14;q++){ int z=g.ord[q];
      if(z<6){ int*x=g.x[z]; if(x[0]>=1&&x[1]>=2){ if(g.r[z])g.r[z]--; else {g.r[z]=39;x[0]--;x[1]-=2;} } else { bool c=x[0]<1,s=x[1]<2&&z!=E; if(MODE==10) ws+=x[1]<2; else if(MODE==0||MODE>2) wc+=(c||s); else if(MODE==1) wc+=c; else ws+=s; if(c)last[0]=t; if(s)last[1]=t; } }
      else if(z<8){int o=z-6; if(g.end[o]) for(int j=0;j<FN[o];j++){int i=FE[o][(g.turn[o]+j)%FN[o]]; if(g.x[i][o]<10){g.x[i][o]++;g.end[o]--;g.turn[o]=(g.turn[o]+j+1)%FN[o];break;}} }
      else if(z<10){int o=z-8; if((t+g.phase)%2&&g.lk[o]&&g.end[o]<10){g.lk[o]--;g.end[o]++;} }
      else { int u=z-10,o=UO[u],n=UN[u]; g.t[u]+=11; if(g.t[u]>=60){ int to=-1,fr=-1; for(int j=0;j<n;j++){int v=g.x[UG[u][j]][o]; g.rank[u][j]++;
            if(v<10&&(to<0||v<g.x[UG[u][to]][o]||(v==g.x[UG[u][to]][o]&&g.rank[u][j]>g.rank[u][to]))) to=j;
            if(v>0&&(fr<0||v>g.x[UG[u][fr]][o]||(v==g.x[UG[u][fr]][o]&&g.rank[u][j]<g.rank[u][fr]))) fr=j; }
          if(to>=0&&fr>=0&&g.x[UG[u][to]][o]<g.x[UG[u][fr]][o]){ g.x[UG[u][to]][o]++;g.x[UG[u][fr]][o]--;g.rank[u][to]=g.rank[u][fr]=0;g.t[u]-=60; } else g.t[u]=60; } } }
    total+=wc+ws; auto S=[&](int i,int o){int v=W[o]*g.x[i][o]+g.r[i]-39;return max(v,0);}; if(MODE==3&&jam[1]) top=max(top,total-min(KAP,S(0,1)+S(1,1)+S(2,1))); if(MODE==10&&jam[1]) top=max(top,ws+total-ws-min(KAP,S(0,1)+S(1,1)+S(2,1))); if(MODE==4&&jam[0]) top=max(top,total-min(KAP,S(2,0)+S(3,0)+S(4,0)+S(5,0))); if(show&&wc+ws) printf("t%d waits %d  coal %d %d %d %d %d %d+%d %d sand %d %d %d %d %d %d+%d %d\n",t,wc+ws,g.x[0][0],g.x[1][0],g.x[2][0],g.x[3][0],g.x[4][0],g.x[5][0],g.end[0],g.lk[0],g.x[0][1],g.x[1][1],g.x[2][1],g.x[3][1],g.x[4][1],g.x[5][1],g.end[1],g.lk[1]);
  } return MODE>=3?top:total; }
int main(int n,char**v){ mt19937 rng(atoi(v[1])); double secs=atof(v[2]); HC=atoi(v[3]);HS=atoi(v[4]);MODE=atoi(v[5]); if(n>6)KAP=atoi(v[6]); auto R=[&](int n){return (int)(rng()%n);};
  auto t0=chrono::steady_clock::now(); auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();}; int best=-1; G bg;
  while(el()<secs){ G g; auto init=[&]{ for(int i=0;i<6;i++){for(int o=0;o<2;o++)g.x[i][o]=R(11);g.r[i]=R(40);} for(int o=0;o<2;o++){g.end[o]=R(11);g.lk[o]=R(11);g.lev[o]=R(6);g.turn[o]=R(FN[o]);} for(int u=0;u<4;u++){g.t[u]=R(61);for(int j=0;j<4;j++)g.rank[u][j]=j;shuffle(g.rank[u],g.rank[u]+UN[u],rng);} for(int i=0;i<14;i++)g.ord[i]=i; shuffle(g.ord,g.ord+14,rng); g.phase=R(2); g.l=6; for(auto&a:g.arr)a[0]=a[1]=R(2); };
    init(); int c=run(g); double T0=8; int S=60000;
    for(int s=0;s<S&&el()<secs;s++){ double T=T0*pow(0.03,(double)s/S); G h=g; int k=1+R(3); while(k--) switch(R(10)){ case 0:case 1:case 2: h.x[R(6)][R(2)]=R(2)?R(3):R(11);break; case 3:h.r[R(6)]=R(40);break; case 4:{int o=R(2);if(R(2))h.end[o]=R(11);else h.lk[o]=R(11);}break; case 5:h.t[R(4)]=R(61);break; case 6:{int u=R(4);swap(h.rank[u][R(UN[u])],h.rank[u][R(UN[u])]);}break; case 7:swap(h.ord[R(14)],h.ord[R(14)]);break; case 8:{int a=R(L),b=R(20),o=R(2),x=R(2);for(int i=a;i<L&&i<a+b;i++)h.arr[i][o]=x;}break; case 9:{int o=R(2);if(R(2))h.lev[o]=R(6);else{h.turn[o]=R(FN[o]);h.phase=R(2);}}break;}
      int d=run(h); if(d>=c||exp((d-c)/T)*4294967296.0>rng()){g=h;c=d; if(c>best){best=c;bg=g;}} } }
  show=n>7; int tot=run(bg); printf("HC %d HS %d mode %d seed %s: worst %d, last coal wait %d, sand %d | start coal %d %d %d %d %d %d + %d %d +%d sand %d %d %d %d %d %d + %d %d +%d r %d %d %d %d %d %d\n",HC,HS,MODE,v[1],tot,last[0],last[1],bg.x[0][0],bg.x[1][0],bg.x[2][0],bg.x[3][0],bg.x[4][0],bg.x[5][0],bg.end[0],bg.lk[0],bg.lev[0],bg.x[0][1],bg.x[1][1],bg.x[2][1],bg.x[3][1],bg.x[4][1],bg.x[5][1],bg.end[1],bg.lk[1],bg.lev[1],bg.r[0],bg.r[1],bg.r[2],bg.r[3],bg.r[4],bg.r[5]); }
