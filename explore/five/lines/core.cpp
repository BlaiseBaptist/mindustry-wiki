#include <cstdlib>
// core.cpp: the events of model.py as a program (checked against the generated relations by test.py), the features of the lines, and
// 'attack', which climbs from random states to those where an event breaks the lines most.
#include <vector>
#include <cstring>
#include <cmath>
#include <algorithm>
#include <cstdint>
using namespace std;
enum{cl,ch,ca,cr,ce,sl,sh,sa,sr,se,pl,ph,pa,pr,pe,n,e1,e2,e3,wc,dc,o,q,b,u,ws,ds,T6,i6,T8,i8,v,Lg,fl,fh,fa,fr,fe,f6,f8,fk,fP,fO,V};
struct St{int x[V]; int&operator[](int i){return x[i];} int operator[](int i)const{return x[i];}};
struct Ev{St t;int kind;int gain;}; // gain: how much L changes
static int late(const St&s){int m=0;if(s[n]>=1)m=max(m,s[e1]+5*(s[n]-1));if(s[n]>=2)m=max(m,s[e2]+5*(s[n]-2));if(s[n]>=3)m=max(m,s[e3]);return m;}
static void lift(const St&s,vector<Ev>&out,int T,int I,int F,int kind,int lam){
  St t=s;t[F]=1;int T1=s[T]+11;bool six=T==T6;
  if(T1<=60){St z=t;z[T]=T1;out.push_back({z,kind,0});}
  if(T1<60)return;
  int off[2]={T1-60,max(0,T1-61)};int no=off[0]==off[1]?1:2;
  auto item=[&](int k,vector<St>&w)->int{ // 0 not possible, 1 possible, no move, 2 moves (ways in w)
    if(six){int a=s[k+2],h=s[k+1],r=s[k+3];bool A=a<10;
      if(!((A&&(h>=1||r>=1))||(h>=1&&r<10)||(r>=1&&h<10)))return 0;
      if(!A&&h==r)return 1;
      if(A){if(h>=r){St z=t;z[k+2]++;z[k+1]--;z[v]=0;w.push_back(z);}if(r>=h){St z=t;z[k+2]++;z[k+3]--;z[v]=0;w.push_back(z);}}
      if(!A||(s[v]==0&&h!=r&&(h==0||r==0))){St z=t;int d=h>r?1:-1;z[k+1]-=d;z[k+3]+=d;z[v]=1;w.push_back(z);}
      return 2;}
    int W[3]={k+1,k+3,k+4};bool can=false;for(int x:W)for(int y:W)if(x!=y&&s[x]>=1&&s[y]<10)can=true;if(!can)return 0;
    int hi=max({s[W[0]],s[W[1]],s[W[2]]}),lo=min({s[W[0]],s[W[1]],s[W[2]]});if(hi==lo)return 1;
    for(int x:W)for(int y:W)if(s[x]==hi&&s[y]==lo){St z=t;z[x]--;z[y]++;w.push_back(z);}
    return 2;};
  vector<St> wc_,ws_;int C=item(cl,wc_),S=item(sl,ws_);
  auto turn=[&](int c,vector<St>&w,int num){if(c==1){St z=t;z[I]=num;z[T]=60;out.push_back({z,kind,0});}else for(auto&y:w)for(int i=0;i<no;i++){St z=y;z[I]=num;z[T]=off[i];out.push_back({z,kind,0});}};
  auto sil=[&]{if(six)for(int i=0;i<no;i++){St z=t;z[I]=2;z[T]=off[i];z[v]=0;out.push_back({z,kind,0});}};
  auto none=[&]{St z=t;z[T]=60;out.push_back({z,kind,0});};
  if(s[I]==0){if(C)turn(C,wc_,1);else{sil();if(S)turn(S,ws_,0);else none();}}
  else if(s[I]==1){sil();if(S)turn(S,ws_,0);else if(C)turn(C,wc_,1);else none();}
  else{if(S)turn(S,ws_,0);else if(C)turn(C,wc_,1);else{sil();none();}}
}
static void feed(int w,int d,int W,int lam,int o_[2][2]){bool due=d+lam>=W;o_[0][0]=due?w+1:w;o_[0][1]=due?d+lam-W:d+lam;o_[1][0]=w+1;o_[1][1]=due?d+lam-W:0;}
static bool sandwork=getenv("SANDFREE")!=0;   // a smelter without 2 sand counts as working, whether it has coal or not
void succ0(const St&s,vector<Ev>&out,int lam){
  bool all=true;for(int i=fl;i<V;i++)all&=s[i]==1;
  if(all){int B[2][2];feed(s[ws],s[ds],20,lam,B);
    {int N=s[n],tot=40*s[wc]+s[dc]+lam,w1=tot/40,d1=tot%40,most=min(w1,3-N);bool room=N<3&&w1>=1;   // as Came in FiveSeam: exact, or nothing waits and more came in than was due
      for(int ex=1;ex>=0;ex--)for(int k=ex?0:1;k<=(ex?most:3-N);k++){if(ex&&k==0&&room&&late(s)<=7)continue;if(!ex&&40*k<tot)continue;
        St t=s;for(int f=fl;f<V;f++)t[f]=0;int w2=ex?w1-k:0;t[wc]=min(5,w2);t[dc]=ex&&w2<5?d1:0;int e[4]={0,s[e1],s[e2],s[e3]};
        if(k)for(int j=1;j<=N;j++)e[j]=min(e[j],8-5*(N-j));
        for(int j=N+1;j<=N+k;j++)e[j]=j==1?13:max(13,e[j-1]+5);
        t[n]=N+k;t[e1]=e[1];t[e2]=e[2];t[e3]=e[3];
        for(int j=0;j<2;j++){St z=t;int w=B[j][0],kk=min(w,10-s[o]);z[o]+=kk;w-=kk;z[ws]=min(5,w);z[ds]=w>=5?0:B[j][1];out.push_back({z,0,lam});}}}
    return;}
  for(int x=0;x<5;x++)if(!s[fl+x]){St t=s;t[fl+x]=1;
    if(s[cl+x]>=1&&s[sl+x]>=2){if(s[pl+x]==39){out.push_back({t,1+x,-1});t[pl+x]=0;t[cl+x]--;t[sl+x]-=2;}else t[pl+x]++;out.push_back({t,1+x,-1});}
    else out.push_back({t,1+x,sandwork&&s[sl+x]<2?-1:0});}
  if(!s[f6])lift(s,out,T6,i6,f6,6,lam); if(!s[f8])lift(s,out,T8,i8,f8,7,lam);
  if(!s[fk]){int N=s[n],m[4]={0,max(s[e1]-1,0),0,0};m[2]=max(s[e2]-1,m[1]+5);m[3]=max(s[e3]-1,m[2]+5);int space=20-s[cl]-s[ch];
    for(int g=0;g<=min(N,space);g++){if(g==0&&N>=1&&m[1]==0&&space>0)continue;St t=s;t[fk]=1;t[n]=N-g;int a=min(g,10-s[cl]);t[cl]+=a;t[ch]+=g-a;
      for(int j=1;j<=3;j++)t[e1+j-1]=j<=N-g?(g==0?m[j]:g==1?m[j+1]:m[3]):0;out.push_back({t,8,0});}}
  if(!s[fP]){St t=s;t[fP]=1;bool E=s[se]<10,G=s[sh]<10||s[sl]<10;if(s[q]>=1&&(E||G)){t[q]--;if(E&&(s[u]==1||!G)){t[se]++;t[u]=0;}else{if(s[sh]<10)t[sh]++;else t[sl]++;t[u]=1;}}out.push_back({t,9,0});}
  if(!s[fO]){St t=s;t[fO]=1;t[b]=1-s[b];if(s[b]&&s[o]>=1&&s[q]<10){t[o]--;t[q]++;}out.push_back({t,10,0});}
}
void succ(const St&s,vector<Ev>&out,int lam){size_t i=out.size();succ0(s,out,lam);for(;i<out.size();i++)out[i].t[Lg]+=out[i].gain;}
// ---- features. Names in feats.py, in the same order
static int R6(const St&s,int k){int d=k==1?(s[i6]==0?1:s[i6]==2?2:3):(s[i6]==2?1:s[i6]==1?2:3);return 61*d-1-s[T6];}   // timer units until 6 is sure to have come to the item
static int R8(const St&s,int k){int d=k==1?(s[i8]==1?2:s[i8]==2?2:1):(s[i8]==0?2:1);return 61*d-1-s[T8];}
// Pb: what the belt surely gives against 5 a tick: the least, just before a coming item enters, of 40 for each item before it - 5 for each tick until then
static int PI,PK;
static int Pb(const St&s){int N=s[n],E[4]={0,s[e1],s[e2],s[e3]},m=1<<20,x=1-s[fk];for(int i=1;i<=N;i++)m=min(m,40*(i-1)-5*(max(1,E[i])-x));
  int w=max(late(s)-6-x,N==3?max(1,s[e1])+1-x:1);w=max(w,1);int k=40*N-5*(w+12);if(s[wc]==0)k=min(k,40*N+s[dc]-105);PI=N?m:1000;PK=k;return min(m,k);}
int feats(const St&s,double*f){int m=0;
  for(int x=0;x<5;x++)f[m++]=40*s[cl+x]-s[pl+x];
  for(int x=0;x<5;x++)f[m++]=20*s[sl+x]-s[pl+x];
  for(int c=1;c<=3;c++)for(int x=0;x<5;x++)f[m++]=min(40*s[cl+x]-s[pl+x],40*c);
  for(int c=1;c<=3;c++)for(int x=0;x<5;x++)f[m++]=min(20*s[sl+x]-s[pl+x],40*c);
  f[m++]=40*s[n];f[m++]=40*s[wc];f[m++]=s[dc];f[m++]=late(s);f[m++]=s[n]>=1?s[e1]:13;
  f[m++]=20*s[o];f[m++]=20*s[q];f[m++]=20*s[ws];f[m++]=s[ds];f[m++]=s[b];f[m++]=s[u];
  f[m++]=R6(s,1)/11.;f[m++]=R6(s,0)/11.;f[m++]=R8(s,1)/11.;f[m++]=R8(s,0)/11.;f[m++]=s[v];f[m++]=Pb(s);
  for(int x=0;x<5;x++)f[m++]=min(40*s[cl+x]-s[pl+x],360);
  for(int x=0;x<5;x++)f[m++]=min(40*s[cl+x]-s[pl+x],200);for(int x=0;x<5;x++)f[m++]=min(20*s[sl+x]-s[pl+x],160);
  for(int x=0;x<5;x++)f[m++]=min(20*s[sl+x]-s[pl+x],20);
  for(int k=0;k<2;k++){int W=k?20:40,c0=k?sl:cl;int y[3]={W*s[c0+1]-s[ph]-1+s[fh],W*s[c0+3]-s[pr]-1+s[fr],W*s[c0+4]-s[pe]-1+s[fe]};int big=y[2]-max(y[0],y[1]);sort(y,y+3); // h r e in order of stock after the work of this tick
    f[m++]=y[0];for(int c=1;c<=3;c++)f[m++]=min(y[0],W*c);f[m++]=y[1];for(int c=1;c<=4;c++)f[m++]=min(y[1],W*c);f[m++]=min(y[1],0);f[m++]=big;}
  f[m++]=s[ca]==10;f[m++]=s[sa]==10;f[m++]=s[T6]/11.;f[m++]=s[T8]/11.;f[m++]=s[n]?min(5,s[e1]):5;for(int x=0;x<5;x++)f[m++]=s[pl+x];f[m++]=min(20*s[q],60);f[m++]=min(20*s[o]+20*s[ws]+s[ds],280);for(int c=240;c<=320;c+=40)for(int x=0;x<5;x++)f[m++]=min(40*s[cl+x]-s[pl+x],c);
  {double e=20*(s[sh]+s[se])-s[ph]-s[pe];f[m++]=min(20*s[q],20);f[m++]=min(20*s[o],20);f[m++]=min(e,400.);f[m++]=min(e,200.);f[m++]=min(e,300.);double q_[3];int X_[3]={1,4,3};for(int i=0;i<3;i++)q_[i]=20*s[sl+X_[i]]-s[pl+X_[i]]-1+s[fl+X_[i]];sort(q_,q_+3);f[m++]=min(q_[0],80.);f[m++]=min(q_[1],120.);f[m++]=min(q_[0],30.);double a_=20*s[sa]-s[pa];f[m++]=min(a_,30.);f[m++]=min(a_,60.);}
  {int y[3]={40*s[ch]-s[ph]-1+s[fh],40*s[cr]-s[pr]-1+s[fr],40*s[ce]-s[pe]-1+s[fe]};sort(y,y+3);for(int c:{20,30,60})f[m++]=min(y[0],c);for(int c:{20,60,70,100})f[m++]=min(y[1],c);}
  Pb(s);f[m++]=PI;f[m++]=PK;
  {int v6=R6(s,1)-11*(1-s[f6]),v8=R8(s,1)-11*(1-s[f8]),y[3]={40*s[ch]-s[ph]-1+s[fh],40*s[cr]-s[pr]-1+s[fr],40*s[ce]-s[pe]-1+s[fe]};sort(y,y+3);
    f[m++]=min(11*(40*s[ca]-s[pa]-1+s[fa])-v6,0)/11.;f[m++]=min(11*y[0]-v8,0)/11.;f[m++]=min(11*y[1]-v8-121,0)/11.;f[m++]=min(11*y[2]-v8-242,0)/11.;
    int t3=y[0]+y[1]+y[2],w=40*s[ca]-s[pa]-1+s[fa];for(int c:{40,80,120,160,200,280,400,600})f[m++]=min(t3,c);for(int c:{200,300,400,500,600,800})f[m++]=min(t3+w,c);
    int xx=t3+40*max(0,s[n]-(10-s[cl]));f[m++]=xx;for(int c:{80,120,160,200,240,300,360,440})f[m++]=min(xx,c);
    int Y[3]={40*s[ch]-s[ph]-1+s[fh],40*s[cr]-s[pr]-1+s[fr],40*s[ce]-s[pe]-1+s[fe]},Cn[3]={s[ch],s[cr],s[ce]},q=0;static const int PM[6][3]={{0,1,2},{0,2,1},{1,0,2},{1,2,0},{2,0,1},{2,1,0}};
    for(auto&p:PM)if(Cn[p[0]]<=Cn[p[1]]&&Cn[p[1]]<=Cn[p[2]])q=min(q,min(11*Y[p[0]]-v8,0)+min(11*Y[p[1]]-v8-121,0)+min(11*Y[p[2]]-v8-242,0));
    int hr=Y[0]+Y[1];f[m++]=q/11.;f[m++]=hr;for(int c:{40,80,120,160,240,320})f[m++]=min(hr,c);for(int c:{200,300,360,400,440,480,560,640})f[m++]=min(hr+w,c);
    int ba=40*max(0,s[n]-(10-s[cl]));for(int c:{120,200,280,360,440,520,640,800})f[m++]=min(hr+w+ba,c);for(int c:{40,80,120,160,240,320,400})f[m++]=min(hr+ba,c);}
  for(int i=fl;i<V;i++)f[m++]=1-s[i];
  f[m++]=1; return m;}
struct Rng{uint64_t x;uint64_t next(){x+=0x9E3779B97F4A7C15ull;uint64_t z=x;z=(z^(z>>30))*0xBF58476D1CE4E5B9ull;z=(z^(z>>27))*0x94D049BB133111EBull;return z^(z>>31);}int below(int k){return next()%k;}};
static void fix(St&s){auto cl_=[&](int i,int a,int c){s[i]=min(c,max(a,s[i]));};
  for(int i=cl;i<=se;i++)cl_(i,0,10);for(int i=pl;i<=pe;i++)cl_(i,0,39);cl_(n,0,3);cl_(wc,0,5);cl_(ws,0,5);cl_(o,0,10);cl_(q,0,10);cl_(dc,0,39);cl_(ds,0,19);
  s[dc]-=s[dc]%5;s[ds]-=s[ds]%5;if(s[wc]==5)s[dc]=0;if(s[ws]==5)s[ds]=0;cl_(T6,0,60);cl_(T8,0,60);cl_(i6,0,2);cl_(i8,0,2);for(int i=fl;i<V;i++)cl_(i,0,1);cl_(b,0,1);cl_(u,0,1);cl_(v,0,1);if(s[cl]<1||s[sl]<2)s[pl]=0;if(s[ca]<1||s[sa]<2)s[pa]=0;
  int e[3]={s[e1],s[e2],s[e3]};for(int j=0;j<3;j++)if(j<s[n]){int lo=5*j;if(j)lo=max(lo,e[j-1]+5);e[j]=min(23-5*(s[n]-1-j),max(lo,e[j]));}else e[j]=0;s[e1]=e[0];s[e2]=e[1];s[e3]=e[2];cl_(Lg,-200,1500);}
static void rnd(St&s,Rng&r){for(int i=cl;i<=se;i++)s[i]=r.below(3)?r.below(11):(r.below(2)?10:r.below(3));for(int i=pl;i<=pe;i++)s[i]=r.below(2)?r.below(40):(r.below(2)?0:39);
  s[n]=r.below(4);s[e1]=r.below(24);s[e2]=r.below(24);s[e3]=r.below(24);s[wc]=r.below(6);s[dc]=r.below(40);s[o]=r.below(11);s[q]=r.below(11);s[b]=r.below(2);s[u]=r.below(2);s[ws]=r.below(6);s[ds]=r.below(20);
  s[T6]=r.below(61);s[T8]=r.below(61);s[i6]=r.below(3);s[i8]=r.below(2);s[v]=r.below(2);s[Lg]=r.below(1200);int a=r.below(3);for(int i=fl;i<V;i++)s[i]=a==0?1:a==1?0:r.below(2);fix(s);}
static double val(const double*A,int nl,int nf,const double*f,int*arg=0){double m=1e18;for(int j=0;j<nl;j++){double y=0;for(int i=0;i<nf;i++)y+=A[j*nf+i]*f[i];if(y<m){m=y;if(arg)*arg=j;}}return m;}
// facts: lines without L that every state keeps (value >= 0): a state that breaks one is skipped
unsigned chk=~0u;double Msand=1e9,Mcoal=1e9; // h a r e can lack sand (any smelter coal) only while L <= Msand (Mcoal)
static double TC=getenv("TC")?atof(getenv("TC")):-1e9;
static double stock(const St&s){double t=40*(s[n]+s[wc])+s[dc];for(int x=0;x<5;x++)t+=40*s[cl+x]-s[pl+x];return t;}
static double worst(const double*A,int nl,int nf,const double*G,int ng,const St&s,vector<Ev>&ev,int lam,Ev&best){double f[320],g[320];double sto=stock(s);if(sto<TC)return -1e9+sto;feats(s,f);if(ng&&val(G,ng,nf,f)<0)return -1e9+val(G,ng,nf,f);double p=val(A,nl,nf,f);ev.clear();succ(s,ev,lam);double w=-1e9;
  for(auto&e:ev){feats(e.t,g);double d=-1e9,p0=p;if(e.kind>=1&&e.kind<=5&&e.gain==0){int x=e.kind-1;double lim=max(s[sl+x]<2?(x?Msand:1e9):-1e9,s[cl+x]<1?Mcoal:-1e9);p0=min(p,lim);}for(int j=0;j<nl;j++)if(chk>>j&1){double y=p0+e.gain-val(A+j*nf,1,nf,g);if(y>d)d=y;}if(ng){double y=-val(G,ng,nf,g);if(y>d)d=y;}if(d>w){w=d;best=e;}}return w;}
extern "C"{
void only(unsigned m){chk=m;} void assume(double a,double b){Msand=a;Mcoal=b;}  // attack looks only at breaks of these lines
int nfeat(){St s;memset(&s,0,sizeof s);double f[320];return feats(s,f);}
void feat(const int*x,double*f){St s;memcpy(s.x,x,sizeof s.x);feats(s,f);}
int succs(const int*x,int lam,int*out,int cap){St s;memcpy(s.x,x,sizeof s.x);vector<Ev>e;succ(s,e,lam);int k=0;for(auto&y:e)if(k<cap){memcpy(out+k*(V+2),y.t.x,sizeof s.x);out[k*(V+2)+V]=y.kind;out[k*(V+2)+V+1]=y.gain;k++;}return k;}
void random_state(uint64_t seed,int*x){Rng r{seed};St s;rnd(s,r);memcpy(x,s.x,sizeof s.x);}
// tries climbs of steps each; keeps up to cap states whose worst event breaks the lines by more than eps. seeds: ns known states to start from. out: s, t, kind, gain
int attack(const double*A,int nl,int nf,const double*G,int ng,uint64_t seed,int tries,int steps,double eps,const int*seeds,int ns,int lam,int*out,double*amount,int cap){Rng r{seed};int k=0;vector<Ev>ev;Ev be,b2;
  for(int c=0;c<tries&&k<cap;c++){St s;if(ns&&r.below(4))memcpy(s.x,seeds+(size_t)r.below(ns)*V,sizeof s.x);else rnd(s,r);double w=worst(A,nl,nf,G,ng,s,ev,lam,be);
    for(int i=0;i<steps;i++){St z=s;int m=1+r.below(3);for(int j=0;j<m;j++){int w_=r.below(10);if(w_<5){int a=r.below(fl);int d=r.below(3)?1:1+r.below(10);z[a]+=r.below(2)?d:-d;}
        else if(w_<7){int a=fl+r.below(V-fl);z[a]=1-z[a];}else if(w_==7){int a=r.below(5),c2=r.below(5),k_=r.below(2)*5;z[k_+a]++;z[k_+c2]--;}else if(w_==8){int on=r.below(2);for(int f=fl;f<V;f++)z[f]=on;}else{int a=r.below(15);z[a]=a<10?(r.below(2)?10:r.below(2)):(r.below(2)?39:0);}}
      fix(z);double y=worst(A,nl,nf,G,ng,z,ev,lam,b2);if(y>=w){w=y;s=z;be=b2;}}
    if(w>eps){memcpy(out+(size_t)k*(2*V+2),s.x,sizeof s.x);memcpy(out+(size_t)k*(2*V+2)+V,be.t.x,sizeof s.x);out[(size_t)k*(2*V+2)+2*V]=be.kind;out[(size_t)k*(2*V+2)+2*V+1]=be.gain;amount[k++]=w;}}
  return k;}
}
