// hingefind.cpp: roomfind.cpp for rooms of generated terms (hinge.h, hinge.py). attack(c, seconds, seed, out, max): states where V = c.g breaks: rows of g(before) - g(after), what is needed, state.
#define main learn_main
#include "learn.cpp"
#undef main
#include "hinge.h"
static double TB=ev("TB",1200);static int G;
static vector<float> TA;static vector<int> TI,TP;static vector<double> TT; // the terms: sparse
static double Vd(const double*c,const St&s,double*g){double B[NB];base(s,B);double t=0;for(int i=0;i<G;i++){if(c[i]==0)continue;double x=TT[i];for(int p=TP[i];p<TP[i+1];p++)x+=TA[p]*B[TI[p]];if(x>0)t+=c[i]*x;}return t;}
struct Hit{double v;St s,t;int kind;double g;};
// kinds 0..8: V(s) - V(t) >= g ; 9: V(s) <= 118 at a coal idle; 10: V(t) >= 0 after a coal idle
static Hit wst(const double*c,const St&s,vector<Ev>&E,int kind,int lam){double*g=0;Hit h;h.v=-1e9;h.s=s;double V0=Vd(c,s,g);E.clear();succ(s,E,lam);
  for(auto&e:E){double a,q=0;int T=tot(e.t);if(kind<9){if(e.kind!=kind)continue;q=e.kind==0?lam-5:e.kind<=5&&e.gain==0?1:0;double V1=Vd(c,e.t,g);double r1=min(max(V1,0.),120.);if(V0>=120&&q<1)continue;a=min(max(V1,0.)-max(V0,0.)+q,T+r1-TB);}
    else{if(e.kind<1||e.kind>5||e.gain!=0)continue;if(kind==9)a=T>=TB?V0-118:min(V0-118,T+min(V0,120.)-TB);else a=min(-Vd(c,e.t,g),T+0.-TB+120);}
    if(a>h.v){h.v=a;h.t=e.t;h.kind=kind;h.g=q;}}return h;}
extern "C"{
int nbase(){return NB;}
const char*name(int i){return BN[i];}
void basev(const int*x,int n,double*g){for(int i=0;i<n;i++){St s;memcpy(s.x,x+i*V,sizeof s.x);base(s,g+i*NB);}}
void terms(int n,const double*a,const double*t){G=n;TA.clear();TI.clear();TP.assign(1,0);TT.assign(t,t+n);for(int i=0;i<n;i++){for(int j=0;j<NB;j++)if(a[i*NB+j]!=0){TA.push_back(a[i*NB+j]);TI.push_back(j);}TP.push_back(TA.size());}}
int climb(const double*c,double secs,int seed,double*need,double*viol,int*kind,int*st_,int mx,double eps,double*worst_){mutex mu;int cnt=0;vector<thread>th;for(int k=0;k<11;k++)worst_[k]=-1e9;auto t0=chrono::steady_clock::now();
  for(int t=0;t<4;t++)th.emplace_back([&,t]{Rng r{(uint64_t)seed*100+t};vector<Ev>E;int it=t*3;while(chrono::duration<double>(chrono::steady_clock::now()-t0).count()<secs){int k=it++%11,lam=lamr(r);const int Q=16;Hit P[Q];int lm[Q];
      for(int i=0;i<Q;i++){int tr=0;lm[i]=lam;P[i].v=-1e9;do{St s;do corner(s,r);while(!facts(s)||tot(s)<TB-126);if(k>=1&&k<9)s[fl+k-1]=0;if(k>=9){int x=r.below(5);s[cl+x]=0;s[fl+x]=0;s[sl+x]=2+r.below(9);if(x==0||x==2)s[pl+x]=0;if(!facts(s)||tot(s)<TB-126)continue;}if(k==0)for(int f=fl;f<V;f++)s[f]=1;P[i]=wst(c,s,E,k,lam);}while(P[i].v<-1e8&&tr++<30);}
      for(int j=0;j<2400;j++){int i=r.below(Q);if(P[i].v<-1e8)continue;St s=P[i].s;mutate(s,r);if(!facts(s)||tot(s)<TB-126)continue;Hit z=wst(c,s,E,k,lam);if(z.v>=P[i].v||(j<1500&&j%32==0&&z.v>P[i].v-3))P[i]=z;}
      lock_guard<mutex>g_(mu);for(auto&h:P){if(h.v>worst_[k])worst_[k]=h.v;if(h.v>eps&&cnt<mx){need[cnt]=k<9?h.g:k==9?-118:0;viol[cnt]=h.v;kind[cnt]=k;memcpy(st_+cnt*2*V,h.s.x,sizeof h.s.x);memcpy(st_+(cnt*2+1)*V,h.t.x,sizeof h.t.x);cnt++;}}}});
  for(auto&x:th)x.join();return cnt;}
}
