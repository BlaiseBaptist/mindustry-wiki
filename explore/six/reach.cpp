// Like worst.cpp, but from an empty print:  update order and arrivals of six(): how many smelter ticks can be waited while both stocks stay high?
// Ties of an unloader go to the neighbour unused for longest, as in the game. usage: worst SEED SECONDS HC HS MODE(0 all,1 coal,2 sand)
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <random>
#include <chrono>
#include <vector>
#include <algorithm>
using namespace std;
enum{A,B,C,D,E,F}; const int W[2]={40,20}; const int L=900;
const int UO[4]={0,0,1,1},UN[4]={3,4,3,2}; const int UG[4][4]={{A,D,E},{B,C,D,F},{A,B,D},{C,F}};
const int FN[2]={2,3},FE[2][3]={{A,B},{D,E,F}};
struct G{ int x[6][2],r[6],end[2],lk[2],turn[2],t[4],rank[4][4],ord[14],lev[2],phase; unsigned char arr[L][2]; double l; };
int HC,HS,MODE,KAP=60; double LL=6; bool show=false; int best_t=0; bool n_trace=false; int hi_=-1,TMIN=0; int last[2];
int run(const G&g0){ G g=g0; int total=0,top=-999; last[0]=last[1]=-1;
  hi_=-1; double debt[2]={0,0}; int all=0; int cn=0; 
  for(int t=0;t<L;t++){ bool jam[2]={};
    auto P=[&](int o){int p=0;for(int i=0;i<6;i++)p+=W[o]*g.x[i][o]+g.r[i]-39;return p+W[o]*(g.end[o]+g.lk[o]+g.lev[o]);};
    bool hc=P(0)>=HC,hs=P(1)>=HS; if(MODE!=1&&MODE!=2?!(hc&&hs):MODE==1?!hc:!hs) total=0; else if(total==0) {}
    for(int o=0;o<2;o++){ double rate=double(g.l)/W[o]; bool must=debt[o]+rate>=1; int b=(must&&g.lev[o]<5)||g.arr[t][o]; debt[o]=max(debt[o]+rate-b,0.0); int tot=g.lev[o]+b,k=min(tot,10-g.lk[o]); g.lk[o]+=k; jam[o]=tot-k>5; g.lev[o]=min(tot-k,5); }
    int wc=0,ws=0; int mx=-1; int S0=P(0),S1=P(1);
    for(int q=0;q<14;q++){ int z=g.ord[q];
      if(z<6){ int*x=g.x[z]; if(x[0]>=1&&x[1]>=2){ if(g.r[z])g.r[z]--; else {g.r[z]=39;x[0]--;x[1]-=2;} } else { bool c=x[0]<1,s=x[1]<2&&z!=E; if(MODE==0||MODE>2) wc+=(c||s); else if(MODE==1) wc+=c; else ws+=s; if(c)last[0]=t; if(s)last[1]=t; bool e=x[1]<2; if(t>=TMIN&&((MODE==5&&c)||(MODE==6&&s&&z<=B)||(MODE==7&&s&&z==C)||(MODE==8&&e&&z==E)||(MODE==9&&s&&(z==D||z==F)))){int v=MODE==5?S0:S1; if(v>hi_){hi_=v;best_t=t; if(show)printf("%d t%d smelter %c: coal %d %d %d %d %d %d+%d %d+%d sand %d %d %d %d %d %d+%d %d+%d r %d %d %d %d %d %d timers %d %d %d %d\n",v,t,'A'+z,g.x[0][0],g.x[1][0],g.x[2][0],g.x[3][0],g.x[4][0],g.x[5][0],g.end[0],g.lk[0],g.lev[0],g.x[0][1],g.x[1][1],g.x[2][1],g.x[3][1],g.x[4][1],g.x[5][1],g.end[1],g.lk[1],g.lev[1],g.r[0],g.r[1],g.r[2],g.r[3],g.r[4],g.r[5],g.t[0],g.t[1],g.t[2],g.t[3]);}} } }
      else if(z<8){int o=z-6; if(g.end[o]) for(int j=0;j<FN[o];j++){int i=FE[o][(g.turn[o]+j)%FN[o]]; if(g.x[i][o]<10){g.x[i][o]++;g.end[o]--;g.turn[o]=(g.turn[o]+j+1)%FN[o];break;}} }
      else if(z<10){int o=z-8; if((t+g.phase)%2&&g.lk[o]&&g.end[o]<10){g.lk[o]--;g.end[o]++;} }
      else { int u=z-10,o=UO[u],n=UN[u]; g.t[u]+=11; if(g.t[u]>=60){ int to=-1,fr=-1; for(int j=0;j<n;j++){int v=g.x[UG[u][j]][o]; g.rank[u][j]++;
            if(v<10&&(to<0||v<g.x[UG[u][to]][o]||(v==g.x[UG[u][to]][o]&&g.rank[u][j]>g.rank[u][to]))) to=j;
            if(v>0&&(fr<0||v>g.x[UG[u][fr]][o]||(v==g.x[UG[u][fr]][o]&&g.rank[u][j]<g.rank[u][fr]))) fr=j; }
          if(to>=0&&fr>=0&&g.x[UG[u][to]][o]<g.x[UG[u][fr]][o]){ g.x[UG[u][to]][o]++;g.x[UG[u][fr]][o]--;g.rank[u][to]=g.rank[u][fr]=0;g.t[u]-=60; } else g.t[u]=60; } } }
    {bool hi=MODE!=1&&MODE!=2?(hc&&hs):MODE==1?hc:hs; if(hi) total+=wc+ws; if(total>all){all=total;best_t=t;}} auto S=[&](int i,int o){int v=W[o]*g.x[i][o]+g.r[i]-39;return max(v,0);}; if(MODE==3&&jam[1]) top=max(top,total-min(KAP,S(0,1)+S(1,1)+S(2,1))); if(MODE==4&&jam[0]) top=max(top,total-min(KAP,S(2,0)+S(3,0)+S(4,0)+S(5,0))); if(show&&n_trace&&wc+ws) printf("t%d waits %d  coal %d %d %d %d %d %d+%d %d sand %d %d %d %d %d %d+%d %d\n",t,wc+ws,g.x[0][0],g.x[1][0],g.x[2][0],g.x[3][0],g.x[4][0],g.x[5][0],g.end[0],g.lk[0],g.x[0][1],g.x[1][1],g.x[2][1],g.x[3][1],g.x[4][1],g.x[5][1],g.end[1],g.lk[1]);
  } return MODE>=5?hi_:MODE>=3?top:all; }
int main(int n,char**v){ mt19937 rng(atoi(v[1])); double secs=atof(v[2]); HC=atoi(v[3]);HS=atoi(v[4]);MODE=atoi(v[5]); if(n>6)KAP=atoi(v[6]); if(n>7)LL=atof(v[7]); if(n>8)TMIN=atoi(v[8]); auto R=[&](int n){return (int)(rng()%n);};
  auto t0=chrono::steady_clock::now(); auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();}; int best=-1; G bg;
  while(el()<secs){ G g; auto init=[&]{ for(int i=0;i<6;i++){for(int o=0;o<2;o++)g.x[i][o]=0;g.r[i]=39;} for(int o=0;o<2;o++){g.end[o]=0;g.lk[o]=0;g.lev[o]=0;g.turn[o]=R(FN[o]);} for(int u=0;u<4;u++){g.t[u]=R(61);for(int j=0;j<4;j++)g.rank[u][j]=j;shuffle(g.rank[u],g.rank[u]+UN[u],rng);} for(int i=0;i<14;i++)g.ord[i]=i; shuffle(g.ord,g.ord+14,rng); g.phase=R(2); g.l=LL; for(auto&a:g.arr)a[0]=a[1]=0; };
    init(); int c=run(g); double T0=MODE>=5?40:8; int S=20000;
    for(int s=0;s<S&&el()<secs;s++){ double T=T0*pow(0.03,(double)s/S); G h=g; int k=1+R(3); while(k--) switch(R(10)){ case 0:h.t[R(4)]=R(61);break; case 1:{int u=R(4);swap(h.rank[u][R(UN[u])],h.rank[u][R(UN[u])]);}break; case 2:swap(h.ord[R(14)],h.ord[R(14)]);break; case 3:{int o=R(2);h.turn[o]=R(FN[o]);h.phase=R(2);}break; case 4:case 5:{int a=R(L),o=R(2);h.arr[a][o]^=1;}break; default:{int a=R(L),b=R(R(2)?200:30),o=R(2),x=R(3),m=2+R(8);for(int i=a;i<L&&i<a+b;i++)h.arr[i][o]=x==2?(i%m==0):x;}break;}
      int d=run(h); if(d>=c||exp((d-c)/T)*4294967296.0>rng()){g=h;c=d; if(c>best){best=c;bg=g;}} } }
  show=n>9; int tot=run(bg); printf("at %d ",best_t); printf("HC %d HS %d mode %d seed %s: worst %d, last coal wait %d, sand %d | start coal %d %d %d %d %d %d + %d %d +%d sand %d %d %d %d %d %d + %d %d +%d r %d %d %d %d %d %d\n",HC,HS,MODE,v[1],tot,last[0],last[1],bg.x[0][0],bg.x[1][0],bg.x[2][0],bg.x[3][0],bg.x[4][0],bg.x[5][0],bg.end[0],bg.lk[0],bg.lev[0],bg.x[0][1],bg.x[1][1],bg.x[2][1],bg.x[3][1],bg.x[4][1],bg.x[5][1],bg.end[1],bg.lk[1],bg.lev[1],bg.r[0],bg.r[1],bg.r[2],bg.r[3],bg.r[4],bg.r[5]); }
