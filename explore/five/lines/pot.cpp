// pot.cpp: tests one credit d(x, item) alone (see PLAN.md): each event must give d(after) >= d(before) + (1 if x stood idle for the item), as long as
// the print holds at least SIGMA of the item before it. Climbs from random states to the worst break. Usage: pot NAME SIGMA SECONDS SEED
#include "core.cpp"
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <map>
#include <string>
static int sand(const St&s){int a=20*(s[o]+s[q]+s[ws])+s[ds];for(int x=0;x<5;x++)a+=20*s[sl+x]-s[pl+x];return a;}
static int coal(const St&s){int a=40*(s[n]+s[wc])+s[dc];for(int x=0;x<5;x++)a+=40*s[cl+x]-s[pl+x];return a;}
static double y_(const St&s,int k,int x){return (k?40*s[cl+x]:20*s[sl+x])-s[pl+x]-1+s[fl+x];} // after the work of this tick
static double r6(const St&s,int k){return R6(s,k)/11.-1+s[f6];} static double r8(const St&s,int k){return R8(s,k)/11.-1+s[f8];}
struct Pot{int x,item;double(*d)(const St&);};
static double risk(const St&s,int k){int b=k?cl:sl;return s[v]==0&&(s[b+1]<1||s[b+3]<1);} // 6 may pass A over once
static double as(const St&s){return min(0.,y_(s,0,2)-20-r6(s,0)-16.7*risk(s,0));}
static double as2(const St&s){int m=min(s[sh],s[sr]);return min(0.,y_(s,0,2)-20-r6(s,0)-(m<1?33.4:m<2?16.7:0));}
static double ac(const St&s){return min(0.,y_(s,1,2)-r6(s,1)-16.7*risk(s,1));}
static double rs(const St&s){return min(0.,y_(s,0,3)-20-r8(s,0));}
static double rc(const St&s){return min(0.,y_(s,1,3)-r8(s,1));}
int main(int c,char**a){map<string,Pot>M={{"as",{2,0,as}},{"as2",{2,0,as2}},{"ac",{2,1,ac}},{"rs",{3,0,rs}},{"rc",{3,1,rc}}};Pot P=M.at(a[1]);double SG=atof(a[2]),secs=atof(a[3]);Rng r{(uint64_t)atoi(a[4])};vector<Ev>ev;
  auto bad=[&](const St&s,Ev&b){double h=(P.item?coal(s):sand(s))-SG;if(h<0)return -1e6+h;double p=P.d(s),w=-1e9;ev.clear();succ0(s,ev,5);for(auto&e:ev){bool idle=e.kind==1+P.x&&e.gain==0&&(P.item?s[cl+P.x]<1:s[sl+P.x]<2);double y=p+idle-P.d(e.t);if(y>w){w=y;b=e;}}return w;};
  map<string,pair<double,St>>K;double low=0;long N=0;static const char*KN[]={"tick","l","h","a","r","e","6","8","k","P","O"};clock_t t0=clock();
  while((clock()-t0)/(double)CLOCKS_PER_SEC<secs){N++;St s;rnd(s,r);Ev b,b2;double w=bad(s,b);for(int i=0;i<400;i++){St z=s;for(int j=1+r.below(3);j--;){int i_=r.below(10);if(i_<6){int k=r.below(fl);int d=r.below(3)?1:1+r.below(10);z[k]+=r.below(2)?d:-d;}else if(i_<8){int k=fl+r.below(V-fl);z[k]=1-z[k];}else{int on=r.below(2);for(int f=fl;f<V;f++)z[f]=on;}}fix(z);double y=bad(z,b2);if(y>=w){w=y;s=z;b=b2;}}
    if(w>-1e5)low=min(low,P.d(s));if(w>1e-6){string k=KN[b.kind];if(!K.count(k)||K[k].first<w)K[k]={w,s};}}
  printf("%s at %g: %ld climbs, lowest value met %.1f, %zu kinds of break\n",a[1],SG,N,low,K.size());
  for(auto&k:K){const St&s=k.second.second;printf("  %-4s %5.1f  sand l%d h%d a%d r%d e%d coal %d %d %d %d %d p %d %d %d %d %d o%d q%d ws%d b%d u%d belt %d wc%d T6=%d/%d T8=%d/%d v%d d=%.1f\n",k.first.c_str(),k.second.first,s[sl],s[sh],s[sa],s[sr],s[se],s[cl],s[ch],s[ca],s[cr],s[ce],s[pl],s[ph],s[pa],s[pr],s[pe],s[o],s[q],s[ws],s[b],s[u],s[n],s[wc],s[T6],s[i6],s[T8],s[i8],s[v],P.d(s));}}
