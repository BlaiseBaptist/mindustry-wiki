// inv.cpp: a hand-made invariant for sand, attacked by climbing: from a state where it holds, is there an event after which it doesn't?
#include "so.cpp"
#include <chrono>
#include <map>
#include <string>
#include <cstdlib>
static double K=1198,X_=100,C=480,LO=40,JIT=15,T0=455,RHO=.2,CA=810,AA=4.28,CR=840,AR=2.78,SHORT=1030; static int LAMX=5;static double G6=1.17,G8=1.8,EA=1e6,ER=1e6;
static int todo(const St&s){int n=0;for(int x=0;x<5;x++)n+=!s[fl+x];return n;}
static double SS(const St&s){double y=0;for(int x=0;x<5;x++)y+=Y(s,x);return y;}
// ticks (new-tick events) until P surely gives one, if it isn't blocked and something is on its way
static int wait_(const St&s){if(s[q]>=1)return s[fP];/*0: this tick*/ int t; // q=0: O sends at b=1
  if(s[b]==1)t=s[fO]?0:0;else t=1; /* updates of O still to wait after the coming one */ int w=t+(s[fO]?1:0); /* tick in which O sends */ return w+1;/* P may come before O */ }
// parts: values >= 0 when kept. Returns the least and which.
static double inv(const St&s,int&who){double L_=s[L],m=1e18,S=SS(s),pi=pipe_(s);auto put=[&](int i,double v){if(v<m)m=v,who=i;};
  put(0,K+todo(s)-L_);
  put(1,S+min(pi,C)+X_-5.0*(pi>C?0:0)-L_);
  double q0=S+min(pi,LO)+X_+(pi>=LO?JIT-5*wait_(s):0)-L_;                       // mode 1
  auto c1=[&](int x){return min(160.,(double)Y(s,x)-!s[fl+x]);};double M=c1(0)+c1(1)+c1(4)+RHO*(Y(s,2)+Y(s,3)-!s[fa]-!s[fr]),cr=M+(1-RHO)*5*(max(0,s[m6]-!s[f6])+max(0,s[m8]-!s[f8]))-10*wait_(s)-T0-(pi>=LO?0:1e9); // mode 2
  put(2,max(q0,cr));
  // one smelter x whose unloader comes every N visits: y after this tick's work, less what the wait for the next turn can cost
  auto band=[&](int x,double g,int k,int f,double c,double a,double e){double y=Y(s,x)-!s[fl+x],y1=y-g*(s[k]-!s[f]);double w=(s[pl+x]?s[pl+x]:40)*(4-a*(g-1));
    double B=c+a*19+40*(4-a*(g-1)); return y1<=19.0001?c+a*y1+w+todo(s)-L_:e*(y1-19)+B+todo(s)-L_;};
  put(3,band(2,G6,k6,f6,CA,AA,EA));
  put(4,band(3,G8,k8,f8,CR,AR,ER));
  return m;}
static double worst(const St&s,vector<Ev>&ev,Ev&be,int&who){int w0,w1;double v=inv(s,w0);if(v<0)return -1000+max(-900.,v);ev.clear();succ(s,ev,LAMX);double wo=-1e9;
  for(auto&e:ev){double d=-inv(e.t,w1);if(e.kind>=11&&e.kind<=15&&s[L]-SHORT>d){d=s[L]-SHORT;w1=9;}if(d>wo)wo=d,be=e,who=w1;}return wo;}
static void fix(St&s){auto c=[&](int i,int a,int b_){s[i]=min(b_,max(a,s[i]));};for(int i=0;i<5;i++)c(i,0,10),c(pl+i,0,39);c(o,0,10);c(q,0,10);c(b,0,1);c(u,0,1);c(ws,0,5);c(ds,0,19);if(LAMX==5)s[ds]-=s[ds]%5;if(s[ws]==5)s[ds]=0;if(s[ws]&&s[o]<10&&!0){int k=min(s[ws],10-s[o]);if(s[fO]==0){s[o]+=k;s[ws]-=k;}}c(k6,1,17);c(k8,1,11);c(m6,0,4);c(m8,0,4);c(L,-50,1400);for(int i=fl;i<V;i++)c(i,0,1);}
int main(int c,char**v){double secs=atof(v[1]);uint64_t seed=atoi(v[2]);map<string,double*>P={{"K",&K},{"X",&X_},{"C",&C},{"LO",&LO},{"JIT",&JIT},{"T0",&T0},{"RHO",&RHO},{"CA",&CA},{"AA",&AA},{"CR",&CR},{"AR",&AR},{"G6",&G6},{"G8",&G8},{"EA",&EA},{"ER",&ER},{"SHORT",&SHORT}};
  int show=6;for(int i=3;i<c;i++){string z=v[i];size_t e=z.find('=');string n=z.substr(0,e);double y=atof(z.c_str()+e+1);if(n=="LAM")LAMX=y;else if(n=="show")show=y;else *P.at(n)=y;}CAP=(int)K;
  const char*KN[20]={"tick","+l","+h","+a","+r","+e","~l","~h","~a","~r","~e","-l","-h","-a","-r","-e","6","8","P","O"};const char*WN[10]={"K","S2","mode","JA","JR","","","","","SHORT"};
  Rng r{seed};auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};struct B{double d;St s,t;int n;};map<pair<string,string>,B>best;vector<Ev>ev;Ev be,b2;int who,w2;long n=0;
  while(T()<secs){St s;for(int i=0;i<5;i++)s[i]=r.below(3)?r.below(11):(r.below(2)?10:r.below(3)),s[pl+i]=r.below(3)?r.below(40):(r.below(2)?0:39);s[o]=r.below(11);s[q]=r.below(11);s[b]=r.below(2);s[u]=r.below(2);s[ws]=r.below(6);s[ds]=r.below(20);s[k6]=1+r.below(17);s[k8]=1+r.below(11);s[m6]=r.below(5);s[m8]=r.below(5);s[L]=r.below((int)K);int a=r.below(3);for(int i=fl;i<V;i++)s[i]=a==0?1:a==1?0:r.below(2);fix(s);
    double w=worst(s,ev,be,who);n++;
    for(int i=0;i<700;i++){St z=s;int m=1+r.below(3);for(int j=0;j<m;j++){int g=r.below(10);if(g<5){int x=r.below(fl);int d=r.below(3)?1:1+r.below(10);z[x]+=r.below(2)?d:-d;}else if(g<7){int x=fl+r.below(V-fl);z[x]=1-z[x];}else if(g==7){z[r.below(5)]++;z[r.below(5)]--;}else if(g==8)z[L]+=r.below(41)-20;else z[pl+r.below(5)]=r.below(2)?0:39;}
      fix(z);double y=worst(z,ev,b2,w2);if(y>=w)w=y,s=z,be=b2,who=w2;}
    if(w>.001){pair<string,string>k={KN[be.kind],WN[who]};auto it=best.find(k);if(it==best.end())best[k]={w,s,be.t,1};else{it->second.n++;if(w>it->second.d)it->second.d=w,it->second.s=s,it->second.t=be.t;}}}
  printf("%ld climbs, %zu kinds of breaks\n",n,best.size());vector<pair<double,pair<string,string>>>o_;for(auto&z:best)o_.push_back({-z.second.d,z.first});sort(o_.begin(),o_.end());
  for(auto&z:o_){B&x=best[z.second];if(show-->0){printf("%7.1f x%d %s breaks %s | ",x.d,x.n,z.second.first.c_str(),z.second.second.c_str());for(int i=0;i<5;i++)printf("%c%d/%d ","lhare"[i],x.s[i],x.s[pl+i]);printf("o%d q%d b%d u%d ws%d ds%d k6=%d k8=%d m%d,%d L=%d todo ",x.s[o],x.s[q],x.s[b],x.s[u],x.s[ws],x.s[ds],x.s[k6],x.s[k8],x.s[m6],x.s[m8],x.s[L]);for(int i=fl;i<V;i++)if(!x.s[i])putchar("lhare68PO"[i-fl]);puts("");}else printf("%s/%s:%.0f ",z.second.first.c_str(),z.second.second.c_str(),x.d);}puts("");}
