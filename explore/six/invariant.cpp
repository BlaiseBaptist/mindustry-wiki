// Random hostile runs of six() for the one inequality of PLAN.md:
//   y' >= y + l - w (in 1/M of a smelter tick), y = min(Pc - 739, Ps, 983 - Yc(nc) - Ys(ns)): Yc, Ys count what may still be waited after so many high ticks.
// Any update order, ties of the unloaders at will, supply uneven above the guaranteed rate. Silicon is left out.
// usage: invariant SEED SECONDS NC NS LC LS T0
#include <cstdio>
#include <cstdlib>
#include <random>
#include <chrono>
#include <vector>
#include <algorithm>
using namespace std;
enum{A,B,C,D,E,F};
const int M=20, W[2]={40,20};
// waits still allowed after n high ticks: 4 smelters for 6 ticks, then 2, then 1; and 3 for 12, 2 for 6, 1 for 6
int G=1; // ticks of grace
int Yc(int n){ int y=0; for(int i=n;i<18+G;i++) y+= i<6+G?4: i<12+G?2:1; return y; }
int Ys(int n){ int y=0; for(int i=n;i<40+G;i++) y+= i<12+G?3: i<18+G?2:1; return y; }
struct Un{int o; vector<int> g; int t;};
int main(int n_,char**v){
  mt19937_64 rng(atoi(v[1])); double secs=atof(v[2]); int NC=atoi(v[3]),NS=atoi(v[4]),LC=atoi(v[5]),LS=atoi(v[6]),T0=atoi(v[7]);
  auto R=[&](int n){return (int)(rng()%n);};
  auto t0=chrono::steady_clock::now(); long runs=0,ticks=0,bad=0,lostN=0; int lowPc=1e9,lowPs=1e9; long worst=0; long viol[4]={0,0,0,0};
  int waitc=0,waits=0; // latest n at which somebody waited, stock high
  while(chrono::duration<double>(chrono::steady_clock::now()-t0).count()<secs){ runs++;
    int x[6][2]={},r[6],end[2]={},lk[2]={},level[2]={},g[2]={}; double debt[2]={}; for(int i=0;i<6;i++) r[i]=39;
    int l=R(3)?6*M:1+R(6*M); if(R(4)==0) l=5*M+R(M+1);
    double rate[2]; for(int o=0;o<2;o++){ rate[o]=min(1.0,(double)l/(W[o]*M)*(R(3)?1:1+R(30)/100.0)); }
    Un u[4]={{0,{A,D,E},R(60)},{0,{B,C,D,F},R(60)},{1,{A,B,D},R(60)},{1,{C,F},R(60)}};
    vector<int> feed[2]={{A,B},{D,E,F}}; for(auto&f:feed) shuffle(f.begin(),f.end(),rng); int turn[2]={R(2),R(3)};
    // a start anywhere: random stock
    int start=R(3); if(start) for(int i=0;i<6;i++)for(int o=0;o<2;o++){x[i][o]=start==1?R(11):R(3)?10:R(4);r[i]=R(40);} if(start) for(int o=0;o<2;o++){end[o]=R(2)?R(11):0;lk[o]=R(2)?R(11):0;}
    for(int i=0;i<6;i++) if(x[i][0]<1||x[i][1]<2) r[i]=39;
    int nc=0,ns=0; int burst[2]={},mode[2]={}; int phase=R(2); int bias=R(4), blen=1+R(R(2)?100:2000); bool fixedo=R(2); vector<int> ord; for(int i=0;i<14;i++)ord.push_back(i); shuffle(ord.begin(),ord.end(),rng);
    int hold=R(3); // which smelters pause for silicon or not: none here
    long y=-1,lag=0; int len=R(2)?600:4000;
    auto P=[&](int o){int p=0; for(int i=0;i<6;i++)p+=W[o]*x[i][o]+r[i]-39; return M*(p+W[o]*(end[o]+lk[o]))+g[o];};
    auto Y=[&](){ long a=P(0),b=P(1); long k=M*(983L)-M*Yc(nc)-M*Ys(ns); return min({a-M*739L,b,k}); };
    int age=start?T0:0; age=0;
    for(int t=0;t<len;t++,ticks++){
      long y0=Y(); int w=0; bool jam[2]={};
      bool go=(t+phase)%2;
      for(int o=0;o<2;o++){ int q=W[o]*M; if(burst[o]<=0){burst[o]=1+R(blen);mode[o]=R(3);} burst[o]--;
        bool must=debt[o]+rate[o]>=1; bool b=(must&&level[o]<5)||mode[o]==0||(mode[o]==1&&R(10)==0);
        int tot=level[o]+b,k=min({tot,10-lk[o],6}); lk[o]+=k; int rest=tot-k; level[o]=min(rest,5);
        debt[o]=level[o]==5?0:max(debt[o]+rate[o]-b,0.0); int nw=max(g[o]+l-k*q,0); if(nw>5*q){jam[o]=true;lostN++;} g[o]=min(nw,5*q); }
      if(!fixedo) shuffle(ord.begin(),ord.end(),rng);
      bool wc=false,wsd=false,we=false;
      for(int z:ord){
        if(z<6){ if(x[z][0]>=1&&x[z][1]>=2){ w++; if(r[z]) r[z]--; else if(R(40)==0&&hold==1){} else {r[z]=39;x[z][0]--;x[z][1]-=2;} } else { if(x[z][0]<1) wc=true; if(x[z][1]<2){ if(z==E) we=true; else wsd=true; } } }
        else if(z<8){ int o=z-6; if(end[o]){ int n=feed[o].size(); for(int j=0;j<n;j++){int i=feed[o][(turn[o]+j)%n]; if(x[i][o]<10){x[i][o]++;end[o]--;turn[o]=(turn[o]+j+1)%n;break;}} } }
        else if(z<10){ int o=z-8; if(go&&lk[o]&&end[o]<10){lk[o]--;end[o]++;} }
        else { Un&q=u[z-10]; q.t+=11; if(q.t>=60){ int mx=-1,mn=99; for(int i:q.g){mx=max(mx,x[i][q.o]);mn=min(mn,x[i][q.o]);}
            if(mx>0&&mn<10&&(mx>mn)){ vector<int> a,b; for(int i:q.g){if(x[i][q.o]==mx)a.push_back(i);if(x[i][q.o]==mn)b.push_back(i);} x[a[R(a.size())]][q.o]--; x[b[R(b.size())]][q.o]++; q.t-=60; } else q.t=60; } }
      }
      bool hc=P(0)>=LC*M, hs=P(1)>=LS*M; 
      if(hc&&hs){ if(wc) waitc=max(waitc,nc); if(wsd) waits=max(waits,ns); }
      if(jam[0]) lowPc=min(lowPc,P(0)/M); if(jam[1]) lowPs=min(lowPs,P(1)/M);
      nc=hc?min(nc+1,NC):0; ns=hs?min(ns+1,NS):0;
      long y1=Y(); lag=max(0L,lag+l-(long)w*M); worst=max(worst,lag); age++;
      if(y1<y0+l-(long)w*M){ int why=(we?1:0)+((wc||wsd)?2:0); if(!(we&&l>5*M&&age<=T0&&y1>=y0+l-(long)(w+1)*M)){ viol[why]++; if(bad++<6) printf("run %ld t %d l %d w %d y %ld->%ld nc %d ns %d Pc %d Ps %d wait c%d s%d E%d  coal %d %d %d %d %d %d + %d %d sand %d %d %d %d %d %d + %d %d jam %d%d\n",runs,t,l,w,y0,y1,nc,ns,P(0)/M,P(1)/M,wc,wsd,we,x[0][0],x[1][0],x[2][0],x[3][0],x[4][0],x[5][0],end[0],lk[0],x[0][1],x[1][1],x[2][1],x[3][1],x[4][1],x[5][1],end[1],lk[1],jam[0],jam[1]); } }
    } }
  printf("seed %s: %ld runs %ld ticks; failures %ld (none waits %ld, only E %ld, others %ld, both %ld); credit lost %ld times, then Pc >= %d, Ps >= %d; high and waiting: coal up to tick %d, sand up to %d; at most %ld behind\n",v[1],runs,ticks,bad,viol[0],viol[1],viol[2],viol[3],lostN,lowPc,lowPs,waitc,waits,worst/M);
}
