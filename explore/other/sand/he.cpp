// he.cpp: H and E of the loaded FiveBelt print, all else left to an adversary. All reachable states, exactly.
// State between events: h, its craft, e, its craft, rests of 6 and 8, P's turn, O's phase, items at P (0, 1, 2 = more).
// 6 may take from H whenever rested; 8 may take from the fuller of H and E (R being lower). Smelters may pause (coal). L takes what it is given or not.
#include <vector>
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <thread>
#include <atomic>
#include <algorithm>
#include <functional>
#include <string>
using namespace std;
struct T{int h,p,e,g,m6,m8,u,b,q;};
static const uint64_t N=11ull*40*11*40*5*5*2*2*3;
static uint64_t enc(const T&t){return ((((((((uint64_t)t.h*40+t.p)*11+t.e)*40+t.g)*5+t.m6)*5+t.m8)*2+t.u)*2+t.b)*3+t.q;}
static T dec(uint64_t x){T t;t.q=x%3;x/=3;t.b=x%2;x/=2;t.u=x%2;x/=2;t.m8=x%5;x/=5;t.m6=x%5;x/=5;t.g=x%40;x/=40;t.e=x%11;x/=11;t.p=x%40;t.h=x/40;return t;}
static vector<atomic<uint64_t>> seen[64];
static bool add(int m,uint64_t x){uint64_t b=1ull<<(x&63);auto&w=seen[m][x>>6];if(w.load(memory_order_relaxed)&b)return false;return !(w.fetch_or(b)&b);}
static int PAUSE=1;
template<class F>static void next(int m,const T&s,F out){ // m: which events of the tick are done: 1 h, 2 e, 4 six, 8 eight, 16 P, 32 O
  if(!(m&1)){T t=s;if(s.h>=2){if(++t.p==40)t.p=0,t.h-=2;out(m|1,t);if(PAUSE)out(m|1,s);}else out(m|1,s);}
  if(!(m&2)){T t=s;if(s.e>=2){if(++t.g==40)t.g=0,t.e-=2;out(m|2,t);if(PAUSE)out(m|2,s);}else out(m|2,s);}
  if(!(m&4)){T t=s;if(s.m6)t.m6--;out(m|4,t);if(!s.m6){t.m6=4;out(m|4,t);if(s.h>=1){t.h--;out(m|4,t);}}}
  if(!(m&8)){T t=s;if(s.m8)t.m8--;out(m|8,t);if(!s.m8){t.m8=4;out(m|8,t);if(s.h>=s.e&&s.h>=1){T z=t;z.h--;out(m|8,z);}if(s.e>=s.h&&s.e>=1){T z=t;z.e--;out(m|8,z);}}}
  if(!(m&16)){if(!s.q)out(m|16,s);else for(int lo=0;lo<2;lo++){T t=s;bool E=s.e<10,G=s.h<10||lo;if(!E&&!G){out(m|16,s);continue;}
      if(E&&(s.u||!G))t.e++,t.u=0;else{if(s.h<10)t.h++;t.u=1;}t.q--;out(m|16,t);if(s.q==2){t.q=2;out(m|16,t);}}}
  if(!(m&32)){T t=s;t.b=1-s.b;if(s.b&&s.q<2)t.q++;out(m|32,t);}}
int main(int c,char**v){if(c>1)PAUSE=atoi(v[1]);for(auto&s:seen){vector<atomic<uint64_t>>w(N/64+1);s.swap(w);}
  vector<pair<int,uint64_t>>fr;for(int p=0;p<40;p++)for(int g=0;g<40;g++)for(int a=0;a<5;a++)for(int b=0;b<5;b++)for(int k=0;k<12;k++){T t{10,p,10,g,a,b,k&1,k>>1&1,k>>2};uint64_t x=enc(t);add(0,x);fr.push_back({0,x});}
  uint64_t tot=fr.size();for(int d=0;fr.size();d++){vector<vector<pair<int,uint64_t>>>nx(4);vector<thread>th;atomic<size_t>at{0};for(int k=0;k<4;k++)th.emplace_back([&,k]{for(;;){size_t i=at.fetch_add(4096);if(i>=fr.size())break;for(size_t j=i;j<min(fr.size(),i+4096);j++)next(fr[j].first,dec(fr[j].second),[&](int m,const T&t){int mm=m==63?0:m;uint64_t x=enc(t);if(add(mm,x))nx[k].push_back({mm,x});});}});
    for(auto&t:th)t.join();fr.clear();for(auto&n:nx){fr.insert(fr.end(),n.begin(),n.end());vector<pair<int,uint64_t>>().swap(n);}tot+=fr.size();if(d%60==0)fprintf(stderr,"step %d new %zu all %.0fM\n",d,fr.size(),tot/1e6);}
  // the least of each number between ticks
  int lh=999,le=999,ls=999;vector<int>eh(221,999);int hm[5],em[5];fill(hm,hm+5,999);fill(em,em+5,999);uint64_t n=0;for(uint64_t w=0;w<seen[0].size();w++){uint64_t b=seen[0][w];while(b){int i=__builtin_ctzll(b);b&=b-1;T t=dec(w*64+i);n++;int H=20*t.h-t.p,E=20*t.e-t.g;lh=min(lh,H);le=min(le,E);ls=min(ls,H+E);eh[H+20]=min(eh[H+20],E);hm[t.m6]=min(hm[t.m6],H);em[t.m8]=min(em[t.m8],E);}}
  printf("states between ticks %llu; least e(H) %d, e(E) %d, sum %d\n",(unsigned long long)n,lh,le,ls);printf("least H by m6:");for(int x:hm)printf(" %d",x);printf("; least E by m8:");for(int x:em)printf(" %d",x);puts("");for(int H=0;H<=200;H+=10)printf("H=%d: E>=%d; ",H,eh[H+20]);puts("");}
