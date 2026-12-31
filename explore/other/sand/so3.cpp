// so.cpp: sand alone in FiveBelt.five(). A smelter may pause for coal at any time, at the cost of 1 of the budget cc. 6 and 8 by their clocks (FiveTurns):
// a turn for sand at least every 17 (6) or 11 (8) visits, after a move 4 visits without a step.
#include <vector>
#include <cstring>
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cmath>
using namespace std;
enum{sl,sh,sa,sr,se,pl,ph,pa,pr,pe,o,q,b,u,ws,ds,k6,k8,m6,m8,cc,L,il,ih,ia,ir,ie,fl,fh,fa,fr,fe,f6,f8,fP,fO,V};
struct St{int x[V];int&operator[](int i){return x[i];}int operator[](int i)const{return x[i];}};
struct Ev{St t;int kind;int gain;}; // 0 tick; 1..5 works; 6..10 pauses (coal); 11..15 lacks sand; 16 six 17 eight 18 P 19 O
static int CAP=1344; static int IDLE=1;
static void moves6(const St&s,vector<St>&w,int&can){int a=s[sa],h=s[sh],r=s[sr];bool A=a<10;can=(A&&(h>=1||r>=1))||(h>=1&&r<10)||(r>=1&&h<10);if(!can||(!A&&h==r))return;
  if(A){if(h>=r){St z=s;z[sa]++;z[sh]--;w.push_back(z);}if(r>=h){St z=s;z[sa]++;z[sr]--;w.push_back(z);}}
  if(!A||(h!=r&&(h==0||r==0))){St z=s;int d=h>r?1:-1;z[sh]-=d;z[sr]+=d;w.push_back(z);}}
static void moves8(const St&s,vector<St>&w,int&can){int W[3]={sh,sr,se};can=0;for(int x:W)for(int y:W)if(x!=y&&s[x]>=1&&s[y]<10)can=1;int hi=max({s[sh],s[sr],s[se]}),lo=min({s[sh],s[sr],s[se]});if(!can||hi==lo)return;
  for(int x:W)for(int y:W)if(s[x]==hi&&s[y]==lo){St z=s;z[x]--;z[y]++;w.push_back(z);}}
static void unl(const St&s,vector<Ev>&out,bool six){int k=six?k6:k8,m=six?m6:m8,F=six?f6:f8,NN=six?17:11,kind=six?16:17;St t=s;t[F]=1;vector<St>w;int can=0;if(six)moves6(t,w,can);else moves8(t,w,can);
  if(s[k]>1){St z=t;z[k]--;z[m]=max(0,s[m]-1);out.push_back({z,kind,0});if(s[m]==0){St y=t;y[k]--;y[m]=4;out.push_back({y,kind,0});}}
  if(s[m]==0){if(w.empty()){St z=t;z[k]=NN;z[m]=0;out.push_back({z,kind,0});St y=t;y[k]=NN;y[m]=4;out.push_back({y,kind,0});}else for(auto&y:w){St z=y;z[k]=NN;z[m]=4;out.push_back({z,kind,0});}}
  else if(!can){St z=t;z[k]=NN;z[m]=s[m]-1;out.push_back({z,kind,0});}}
static void succ(const St&s,vector<Ev>&out,int lam){size_t i0=out.size();bool all=true;for(int i=fl;i<V;i++)all&=s[i]==1;
  if(all){bool due=s[ds]+lam>=20;int A[2][2]={{due?s[ws]+1:s[ws],due?s[ds]+lam-20:s[ds]+lam},{s[ws]+1,due?s[ds]+lam-20:0}};
    for(auto&a:A){St t=s;for(int x=0;x<5;x++)t[il+x]=0;for(int f=fl;f<V;f++)t[f]=0;int w=a[0],kk=min(w,10-s[o]);t[o]+=kk;w-=kk;t[ws]=min(5,w);t[ds]=w>=5?0:a[1];out.push_back({t,0,lam});}}
  else{
  for(int x=0;x<5;x++)if(!s[fl+x]){St t=s;t[fl+x]=1;
    if(s[sl+x]>=2){if(s[cc]>0){St z=t;z[cc]--;out.push_back({z,6+x,0});}if(s[pl+x]==39){out.push_back({t,1+x,-1});t[pl+x]=0;t[sl+x]-=2;}else t[pl+x]++;out.push_back({t,1+x,-1});}
    else{t[il+x]=1;out.push_back({t,11+x,0});}}
  if(!s[f6])unl(s,out,true);if(!s[f8])unl(s,out,false);
  if(!s[fP]){St t=s;t[fP]=1;bool E=s[se]<10,G=s[sh]<10||s[sl]<10;if(s[q]>=1&&(E||G)){t[q]--;if(E&&(s[u]==1||!G)){t[se]++;t[u]=0;}else{if(s[sh]<10)t[sh]++;else t[sl]++;t[u]=1;}}out.push_back({t,18,0});}
  if(!s[fO]){St t=s;t[fO]=1;t[b]=1-s[b];if(s[b]&&s[o]>=1&&s[q]<10){t[o]--;t[q]++;}out.push_back({t,19,0});}}
  for(size_t i=i0;i<out.size();i++)out[i].t[L]+=out[i].gain;}
static int Y(const St&s,int x){return 20*s[sl+x]-s[pl+x];}
static int pipe_(const St&s){return 20*(s[o]+s[q]+s[ws])+s[ds];}
struct Rng{uint64_t x;uint64_t next(){x+=0x9E3779B97F4A7C15ull;uint64_t z=x;z=(z^(z>>30))*0xBF58476D1CE4E5B9ull;z=(z^(z>>27))*0x94D049BB133111EBull;return z^(z>>31);}int below(int k){return next()%k;}};
