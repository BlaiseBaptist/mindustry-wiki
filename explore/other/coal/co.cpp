// co.cpp: the coal half of FiveBelt.five alone, sand never lacking: how large can the lag get? Usage: co SECONDS SEED BEAM
// Blocks may be visited in any order in a tick; 6 and 8 take coal at any visit that their clocks allow: a turn at least every 17 (6) or 11 (8) visits,
// a move only after 4 visits of rest. The coal belt is that of claude/bend2-five core.cpp. Supply: 5 ticks' work a tick falls due, items may come early.
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>
#include <algorithm>
#include <chrono>
#include <unordered_set>
#include <string>
#include <cstring>
using namespace std;
enum{L,H,A,R,E};
struct St{int8_t c[5],p[5],n,e1,e2,e3,wc,dc,k6,k8,m6,m8;int16_t lag;};
struct Rng{uint64_t x;uint64_t next(){x+=0x9E3779B97F4A7C15ull;uint64_t z=x;z=(z^(z>>30))*0xBF58476D1CE4E5B9ull;z=(z^(z>>27))*0x94D049BB133111EBull;return z^(z>>31);}int below(int k){return next()%k;}};
static int late(const St&s){int m=0;if(s.n>=1)m=max(m,s.e1+5*(s.n-1));if(s.n>=2)m=max(m,s.e2+5*(s.n-2));if(s.n>=3)m=max(m,(int)s.e3);return m;}
int pol[8]; // how a run plays, in percent: early items, enter late, take late, eager 6, eager 8
int top=0,atidle=0;St topS;int who;
static void tick(St&s,Rng&r){
  // supply
  int lam=5,d=s.dc+lam;bool due=d>=40;int w=s.wc,dd;if(due){w++;dd=d-40;}else if(r.below(100)<pol[0]){w++;dd=0;}else dd=d;
  int N=s.n;bool room=N<3&&w>=1;int most=min(w,3-N),k=0;
  if(room){bool must=late(s)<=7;if(must||r.below(100)>=pol[1])k=most;}
  int e[4]={0,s.e1,s.e2,s.e3};w-=k;s.wc=min(5,w);s.dc=w>=5?0:dd;
  if(k)for(int j=1;j<=N;j++)e[j]=min(e[j],8-5*(N-j));
  for(int j=N+1;j<=N+k;j++)e[j]=j==1?13:max(13,e[j-1]+5);
  s.n=N+k;s.e1=e[1];s.e2=e[2];s.e3=e[3];s.lag+=lam;
  int o[8]={0,1,2,3,4,5,6,7};for(int i=7;i>0;i--)swap(o[i],o[r.below(i+1)]);
  for(int i=0;i<8;i++){int b=o[i];
    if(b<5){if(s.c[b]>=1){s.lag--;if(s.p[b]==39){s.p[b]=0;s.c[b]--;}else s.p[b]++;}else{if(s.lag-5>atidle){atidle=s.lag-5;topS=s;who=b;}}}
    else if(b==5){int M=s.n,m1=max(s.e1-1,0),m2=max(s.e2-1,m1+5),m3=max(s.e3-1,m2+5);bool rm=s.c[L]<10||s.c[H]<10;bool took=false;
      if(M>=1&&rm)took=m1==0||r.below(100)>=pol[2];
      if(took){s.n--;if(s.c[L]<10)s.c[L]++;else s.c[H]++;s.e1=M>=2?m2:0;s.e2=M>=3?m3:0;s.e3=0;}
      else{s.e1=M>=1?m1:0;s.e2=M>=2?m2:0;s.e3=M>=3?m3:0;}}
    else{bool six=b==6;int8_t&k_=six?s.k6:s.k8,&m=six?s.m6:s.m8;bool must=k_<=1;bool go=must||r.below(100)<pol[six?3:4];
      if(m>0&&!must){m--;k_--;continue;}
      if(m>0){k_=1;m--;continue;} // can't be: rest ends long before the clock
      if(!go){k_--;if(r.below(3)==0)m=4;continue;} // perhaps another item moves
      int f=-1,t=-1;
      if(six){int a=s.c[A],h=s.c[H],q=s.c[R];
        if(a<10&&(h||q)){t=A;f=h>q?H:q>h?R:r.below(2)?H:R;if((h==0||q==0)&&r.below(4)==0){f=h>q?H:R;t=h>q?R:H;}}
        else if(h!=q){f=h>q?H:R;t=h>q?R:H;}}
      else{int W[3]={H,R,E};for(int i=2;i>0;i--)swap(W[i],W[r.below(i+1)]);f=t=W[0];for(int x:W){if(s.c[x]>s.c[f])f=x;if(s.c[x]<s.c[t])t=x;}if(s.c[f]==s.c[t])f=-1;}
      k_=six?17:11;if(f>=0){s.c[f]--;s.c[t]++;m=4;}else m=r.below(2)?4:0;}
  }
  s.lag=max<int>(s.lag,-200);
}
int main(int c,char**v){double secs=atof(v[1]);Rng r{(uint64_t)atoi(v[2])};int B=atoi(v[3]);auto t0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};
  int all=0;for(int round=0;el()<secs;round++){
    vector<St> beam(B);for(auto&s:beam){memset(&s,0,sizeof s);s.k6=1+r.below(17);s.k8=1+r.below(11);s.lag=0;}
    int stale=0,best=0,old=0;top=atidle=0;
    for(int t=0;stale<400&&el()<secs;t++){vector<pair<double,St>> nx;
      for(auto&s:beam)for(int j=0;j<4;j++){St z=s;static const int P[4]={0,20,50,95};pol[0]=P[r.below(4)]/4;pol[1]=P[r.below(4)];pol[2]=P[r.below(4)];pol[3]=P[r.below(4)];pol[4]=P[r.below(4)]/2;int n=1+r.below(12);for(int i=0;i<n;i++)tick(z,r);
        int q[3]={40*z.c[H]-z.p[H],40*z.c[R]-z.p[R],40*z.c[E]-z.p[E]};sort(q,q+3);nx.push_back({-(z.lag+0.06*(q[2]-q[0]-q[1]*.5)+r.below(100)*.02),z});}
      sort(nx.begin(),nx.end(),[](auto&a,auto&b){return a.first<b.first;});unordered_set<string> seen;size_t k=0;
      for(auto&x:nx){if(k==beam.size())break;string h((char*)&x.second,sizeof(St));if(seen.insert(h).second)beam[k++]=x.second;}
      best=max(best,(int)beam[0].lag);if(atidle>old){old=atidle;stale=0;}else stale++;}
    all=max(all,atidle);printf("seed %s round %d: lag %d, someone still lacks coal at lag %d: %c, coal",v[2],round,best,atidle,"LHARE"[who]);for(int i=0;i<5;i++)printf(" %d",40*topS.c[i]-topS.p[i]);printf(", belt %d waiting %d due %d\n",topS.n,topS.wc,topS.dc);fflush(stdout);}
  printf("seed %s: most %d\n",v[2],all);}
