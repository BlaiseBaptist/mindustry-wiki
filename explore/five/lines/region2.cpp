// region2.cpp, as region.cpp with other conditions for h r e: looks for a region of sand levels that every event keeps while the print holds at least SIGMA of sand (before and after the event).
// Conditions: Yx - t6*wait6 - t8*wait8 >= c for x = h r e and for each pair, and A: Ya - 20 - wait6 >= ca. Parameters are changed at random; a change
// is taken if the total break over the states seen goes down; new breaking states come from climbs. Usage: region2 SIGMA SECONDS SEED
#include "core.cpp"
#include <array>
#include <cstdio>
#include <cstdlib>
#include <ctime>
static int sand(const St&s){int a=20*(s[o]+s[q]+s[ws])+s[ds];for(int x=0;x<5;x++)a+=20*s[sl+x]-s[pl+x];return a;}
const int NC=7,NP=6;typedef array<array<double,NP>,NC> Par; // conditions h r e hr he re a ; parameters c, t6, t8, out (min(out,60)/60), take6, take8
struct F{double rk[3],pw;double y[7],w6,w8,g6,g8,o_;};
static F feat_(const St&s){F f;double h=20*s[sh]-s[ph]-1+s[fh],r=20*s[sr]-s[pr]-1+s[fr],e=20*s[se]-s[pe]-1+s[fe];double y[7]={h,r,e,h+r,h+e,r+e,20.*s[sa]-s[pa]-1+s[fa]-20};for(int i=0;i<7;i++)f.y[i]=y[i];
  f.w6=(R6(s,0))/11.-1+s[f6];f.w8=R8(s,0)/11.-1+s[f8];f.g6=max(0.,(60-s[T6])/11.-1+s[f6]);f.g8=max(0.,(60-s[T8])/11.-1+s[f8]);int v[3]={s[sh],s[sr],s[se]};for(int i=0;i<3;i++){f.rk[i]=0;for(int j=0;j<3;j++)f.rk[i]+=j!=i&&v[j]<=v[i];}f.pw=s[q]>=1?1:s[o]>=1?3:20;f.o_=min(60,20*(s[o]+s[q]))/60.;return f;}
// h r e: Y >= P0 (high), or Y - P1*wait8 - P2*(others that 8 may serve first) - P3*min(out,60)/60 - P5*(ticks until P gives, h and e) >= P4 ; pairs as before
static double cond(const Par&P,const F&f,int*who=0){double m=1e9;for(int i=0;i<NC;i++){double v;if(i<3)v=max(f.y[i]-P[i][0],f.y[i]-P[i][1]*f.w8-P[i][2]*f.rk[i]-P[i][3]*f.o_-(i==1?0:P[i][5]*f.pw)-P[i][4]);
  else v=f.y[i]-P[i][0]-P[i][1]*f.w6-P[i][2]*f.w8-P[i][3]*f.o_+P[i][4]*f.g6+P[i][5]*f.g8;if(v<m){m=v;if(who)*who=i;}}return m;}
struct Pair{F a,b;St s;int kind;};
int main(int c,char**a){double SG=atof(a[1]),secs=atof(a[2]);Rng r{(uint64_t)atoi(a[3])};Par P={};for(auto&p:P)p={0,0,0,0,0,0};P[0]=P[1]=P[2]={90,1,11,0,25,0};P[3]={90,0,0,0,0,0};P[4]={90,0,0,0,0,0};P[5]={90,0,0,0,0,0};P[6]={0,1,0,0,0,0};
  vector<Pair>D;vector<Ev>ev;clock_t t0=clock();auto el=[&]{return(clock()-t0)/(double)CLOCKS_PER_SEC;};auto rf=[&]{return r.below(2001)/1000.-1;};
  auto viol=[&](const Par&P,const Pair&d){double x=cond(P,d.a);if(x<0)return 0.;double y=cond(P,d.b);return y<0?min(-y,60.)+1:0.;};
  // the region must hold the settled states and exclude every state in which a smelter lacks sand: c >= 21 for the single ones is kept
  auto climb=[&](const Par&P,Pair&out){St s;rnd(s,r);auto bad=[&](const St&s,Pair&o_){double h=sand(s)-SG;if(h<0)return-1e6+h;F f=feat_(s);double x=cond(P,f);if(x<0)return-1e3+x;double w=-1e9;ev.clear();succ0(s,ev,r.below(2)?5:0);for(auto&e:ev){if(sand(e.t)<SG)continue;F g=feat_(e.t);double y=-cond(P,g);if(y>w){w=y;o_={f,g,s,e.kind};}}return w;};
    Pair b2;double w=bad(s,out);for(int i=0;i<250;i++){St z=s;for(int j=1+r.below(3);j--;){int i_=r.below(10);if(i_<6){int k=sl+r.below(fl-sl);int d=r.below(3)?1:1+r.below(10);z[k]+=r.below(2)?d:-d;}else if(i_<8){int k=fl+r.below(V-fl);z[k]=1-z[k];}else{int on=r.below(2);for(int f=fl;f<V;f++)z[f]=on;}}fix(z);double y=bad(z,b2);if(y>=w){w=y;s=z;out=b2;}}return w;};
  // states that the region must hold: hostile runs after 100 to 200 ticks, the lowest of h r e a preferred
  vector<F>E;{struct Z{St s;double k;};while(el()<12){vector<Z>P0;for(int t=0;t<100000&&P0.size()<300;t++){Z z;rnd(z.s,r);for(int f=fl;f<V;f++)z.s[f]=1;if(sand(z.s)>=SG)P0.push_back(z);}int x=r.below(4),md=r.below(3);
    for(int t=0;t<200;t++){vector<Z>N;for(auto&p:P0)for(int k=0;k<3;k++){Z z=p;int lam=md==0?5:md==1?(sand(z.s)>SG+40?0:5):r.below(6);ev.clear();succ0(z.s,ev,lam);z.s=St(ev[r.below(ev.size())].t);for(int j=0;j<10;j++){ev.clear();succ0(z.s,ev,lam);int kd=ev[r.below(ev.size())].kind,m=0;for(auto&e:ev)m+=e.kind==kd;int u=r.below(m);for(auto&e:ev)if(e.kind==kd&&u--==0){St q_=e.t;z.s=q_;break;}}
        if(sand(z.s)<SG)continue;int q_[4]={1,3,4,2};z.k=20*z.s[sl+q_[x]]-z.s[pl+q_[x]]+r.below(100)*.1;N.push_back(z);}if(N.empty())break;if(N.size()>300){nth_element(N.begin(),N.begin()+300,N.end(),[](const Z&a,const Z&b){return a.k<b.k;});N.resize(300);}P0.swap(N);if(t>=100&&t%10==0)for(int i=0;i<15;i++)E.push_back(feat_(P0[r.below(P0.size())].s));}}}
  auto lost=[&](const Par&P){double t=0;for(auto&f:E){double x=cond(P,f);if(x<0)t+=min(-x,60.)+1;}return t;};
  int round=0,clean=0;double last=0;int nb=0;
  while(el()<secs){round++;nb=0;last=0;for(int i=0;i<300;i++){Pair p;double w=climb(P,p);if(w>1e-6){D.push_back(p);nb++;last=max(last,w);}}if(!nb&&lost(P)==0){if(++clean==5)break;continue;}clean=0;
    auto tot=[&](const Par&P){double t=0;for(auto&d:D)t+=viol(P,d);double v=0;t+=.3*lost(P);return t;};double best=tot(P);
    for(int i=0;i<4000&&el()<secs;i++){Par Q=P;for(int j=1+r.below(3);j--;){int k=r.below(NC),m=r.below(NP);double st=m==0||m==3||(k<3&&(m==4||m==2))?(r.below(3)?6:30):(r.below(3)?.3:1.5);Q[k][m]+=st*rf();if(k<3){if(m==1)Q[k][m]=max(0.,min(3.,Q[k][m]));if(m==2)Q[k][m]=max(0.,min(40.,Q[k][m]));if(m==5)Q[k][m]=max(0.,min(8.,Q[k][m]));}else if(m&&m!=3)Q[k][m]=max(0.,min(8.,Q[k][m]));}bool ok=true;for(int i=0;i<3;i++)ok&=Q[i][0]>=21&&Q[i][4]+min(0.,Q[i][3])>=21;for(int i=3;i<6;i++)ok&=Q[i][0]<=200;ok&=Q[6][0]>=0&&Q[6][1]>=1;if(!ok)continue;double t=tot(Q);if(t<best){best=t;P=Q;}}}
  int kinds[12]={};double mx[12]={};for(int i=0;i<600;i++){Pair p;double w=climb(P,p);if(w>1e-6){kinds[p.kind]++;mx[p.kind]=max(mx[p.kind],w);}}
  printf("sigma %g seed %s: %d rounds, %zu states, last round %d of 300 climbs break, most %.1f | now by event:",SG,a[3],round,D.size(),nb,last);static const char*KN[]={"tick","l","h","a","r","e","6","8","k","P","O"};for(int i=0;i<11;i++)if(kinds[i])printf(" %s %d (%.1f)",KN[i],kinds[i],mx[i]);int out_=0;for(auto&f:E)out_+=cond(P,f)<0;printf(" | %d of %zu settled states outside\n",out_,E.size());
  const char*N[]={"h","r","e","h+r","h+e","r+e","a"};for(int i=0;i<NC;i++){printf("   %-3s",N[i]);for(double x:P[i])printf(" %7.2f",x);puts("");}}
