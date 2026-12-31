// inv.cpp: a hand-made invariant for sand, attacked by climbing: from a state where it holds, is there an event after which it doesn't?
#include "so3.cpp"
#include <chrono>
#include <map>
#include <string>
#include <cstdlib>
static double M_=1018,X=30,CM=120,CP=450,KE=160,KH=114,KHE=306,KL=1238,S0=860,S2=775,S1=780,S4=761,S3=680,AM=35,RX=73;static int LAMX=5;
static int todo(const St&s){int n=0;for(int x=0;x<5;x++)n+=!s[fl+x];return n;}
static double SS(const St&s){double y=0;for(int x=0;x<5;x++)y+=Y(s,x);return y;}
// ticks (new-tick events) until P surely gives one, if it isn't blocked and something is on its way
static int wait_(const St&s){if(s[q]>=1)return s[fP];/*0: this tick*/ int t; // q=0: O sends at b=1
  if(s[b]==1)t=s[fO]?0:0;else t=1; /* updates of O still to wait after the coming one */ int w=t+(s[fO]?1:0); /* tick in which O sends */ return w+1;/* P may come before O */ }
// parts: values >= 0 when kept. Returns the least and which.
// all integers, lines about credits times 20
static double inv(const St&s,int&who){long td=todo(s),L_=s[L]-td,SS_=(long)SS(s),S=SS_-td,pi=pipe_(s);double m=1e18;auto put=[&](int i,double x){if(x<m)m=x,who=i;};auto e=[&](int x){return (long)Y(s,x)-!s[fl+x];};
  long U6=s[m6]+s[f6],U8=s[m8]+s[f8],ph=s[fO]?10*s[b]:s[b]?(s[o]?20:0):10,pp=20*s[q]+ph,v=min(pp,s[fP]?20L:40L),W=20*(s[o]+s[ws])+s[ds],u_=s[u],T=S+v;
  long cA=max(0L,(long)(17*(20-Y(s,2))+20*!s[fa]+20*(s[k6]-!s[f6]))),cR=max(0L,(long)(18*(20-Y(s,3))+22*!s[fr]+32*(s[k8]-!s[f8])));   // x20
  put(0,(20*((long)M_-s[cc]-L_)-cA-cR)/20.);                                                     // main
  put(1,S+min(20*s[q]+min(W,290+ph/2),(long)CP+v)-L_);                                           // count
  double m1=(pi<40?S+pi:max(S+v+(long)X,S+40))-L_;
  long lhe=s[il]+s[ih]+s[ie],n=lhe+(T<S3?s[ia]:0)+(T<S1?s[ir]:0),P5=T-n-5,Phi=4*max(0L,(long)S0-P5)+6*max(0L,(long)S2-P5);
  long hr=T>=S1?cR:max(cR,min(20*(long)RX,T>=S4?18*((long)S1-T)+40:9*((long)S4-T)+382)),hA=T<S3?20*(long)AM:cA;
  double fill=pi<40?-1e9:(20*((long)M_-s[cc]-(L_-n))-Phi-hA-hr)/20.;
  if(lhe>=1)put(5,860-(SS_+v));if(lhe>=2)put(5,721-(SS_+v));for(int x:{0,1,4})if(s[il+x])put(5,20+20*(s[fP]+(x?s[f8]:0)+(x==1?s[f6]:0))-Y(s,x));
  double full=pi<40?-1e9:min({e(4)+4*U8+v/2+10*u_-KE,e(1)+4*U6+v/2+10*(1-u_)-KH,e(1)+e(4)+4*(U6+U8)+v-KHE,5*e(0)+S+v-KL});
  if(m1>=fill&&m1>=full)put(2,m1);else if(full>=fill)put(3,full);else put(4,fill);
  return m;}
static double worst(const St&s,vector<Ev>&ev,Ev&be,int&who){int w0,w1;double v=inv(s,w0);if(v<0)return -1000+max(-900.,v);ev.clear();succ(s,ev,LAMX);double wo=-1e9;
  for(auto&e:ev){double d=-inv(e.t,w1);if(d>wo)wo=d,be=e,who=w1;}return wo;}
static void fix(St&s){auto c=[&](int i,int a,int b_){s[i]=min(b_,max(a,s[i]));};for(int x=0;x<5;x++)c(il+x,0,s[::fl+x]);for(int i=0;i<5;i++)c(i,0,10),c(pl+i,0,39);c(o,0,10);c(q,0,10);c(b,0,1);c(u,0,1);c(ws,0,5);c(ds,0,19);if(LAMX==5)s[ds]-=s[ds]%5;if(s[ws]==5)s[ds]=0;if(s[ws]&&s[o]<10&&!0){int k=min(s[ws],10-s[o]);if(s[fO]==0){s[o]+=k;s[ws]-=k;}}c(k6,1,17);c(k8,1,11);c(m6,0,4);c(m8,0,4);c(cc,0,(int)CM);for(int x:{0,2})if(s[x]<2)s[pl+x]=0;c(L,-50,1400);for(int i=fl;i<V;i++)c(i,0,1);}
int main(int c,char**v){double secs=atof(v[1]);uint64_t seed=atoi(v[2]);map<string,double*>P={{"M",&M_},{"X",&X},{"CM",&CM},{"CP",&CP},{"KE",&KE},{"KH",&KH},{"KHE",&KHE},{"KL",&KL},{"S0",&S0},{"S2",&S2},{"S1",&S1},{"S4",&S4},{"S3",&S3},{"AM",&AM},{"RX",&RX}};
  int show=6;for(int i=3;i<c;i++){string z=v[i];size_t e=z.find('=');string n=z.substr(0,e);double y=atof(z.c_str()+e+1);if(n=="LAM")LAMX=y;else if(n=="show")show=y;else *P.at(n)=y;}
  const char*KN[20]={"tick","+l","+h","+a","+r","+e","~l","~h","~a","~r","~e","-l","-h","-a","-r","-e","6","8","P","O"};const char*WN[10]={"main","count","mode1","full","fill","idles","","","",""};
  Rng r{seed};auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};struct B{double d;St s,t;int n;};map<pair<string,string>,B>best;vector<Ev>ev;Ev be,b2;int who,w2;long n=0;
  while(T()<secs){St s;for(int i=0;i<5;i++)s[i]=r.below(3)?r.below(11):(r.below(2)?10:r.below(3)),s[pl+i]=r.below(3)?r.below(40):(r.below(2)?0:39);s[o]=r.below(11);s[q]=r.below(11);s[b]=r.below(2);s[u]=r.below(2);s[ws]=r.below(6);s[ds]=r.below(20);s[k6]=1+r.below(17);s[k8]=1+r.below(11);s[m6]=r.below(5);s[m8]=r.below(5);s[cc]=r.below((int)CM+1);s[L]=r.below(1112);int a=r.below(3);for(int i=fl;i<V;i++)s[i]=a==0?1:a==1?0:r.below(2);fix(s);
    double w=worst(s,ev,be,who);n++;
    for(int i=0;i<700;i++){St z=s;int m=1+r.below(3);for(int j=0;j<m;j++){int g=r.below(10);if(g<5){int x=r.below(fl);int d=r.below(3)?1:1+r.below(10);z[x]+=r.below(2)?d:-d;}else if(g<7){int x=fl+r.below(V-fl);z[x]=1-z[x];}else if(g==7){z[r.below(5)]++;z[r.below(5)]--;}else if(g==8)z[L]+=r.below(41)-20;else z[pl+r.below(5)]=r.below(2)?0:39;}
      fix(z);double y=worst(z,ev,b2,w2);if(y>=w)w=y,s=z,be=b2,who=w2;}
    if(w>.001){pair<string,string>k={KN[be.kind],WN[who]};auto it=best.find(k);if(it==best.end())best[k]={w,s,be.t,1};else{it->second.n++;if(w>it->second.d)it->second.d=w,it->second.s=s,it->second.t=be.t;}}}
  printf("%ld climbs, %zu kinds of breaks\n",n,best.size());vector<pair<double,pair<string,string>>>o_;for(auto&z:best)o_.push_back({-z.second.d,z.first});sort(o_.begin(),o_.end());
  for(auto&z:o_){B&x=best[z.second];if(show-->0){printf("%7.1f x%d %s breaks %s | ",x.d,x.n,z.second.first.c_str(),z.second.second.c_str());for(int i=0;i<5;i++)printf("%c%d/%d ","lhare"[i],x.s[i],x.s[pl+i]);printf("o%d q%d b%d u%d ws%d ds%d k6=%d k8=%d m%d,%d c=%d L=%d todo ",x.s[o],x.s[q],x.s[b],x.s[u],x.s[ws],x.s[ds],x.s[k6],x.s[k8],x.s[m6],x.s[m8],x.s[cc],x.s[L]);for(int i=fl;i<V;i++)if(!x.s[i])putchar("lhare68PO"[i-fl]);printf(" -> ");for(int i=0;i<L+1;i++)printf("%s%d",i==5||i==10||i==16?"|":" ",x.t[i]);puts("");}else printf("%s/%s:%.0f ",z.second.first.c_str(),z.second.second.c_str(),x.d);}puts("");}
