// One item of print 4 on its own. -DCOAL or not. Smelters a b c d e = 0..4. Unloader 1: a b; 2: b c d; 3: c d e.
#include <vector>
#include <cstring>
#include <algorithm>
#include <cstdint>
using namespace std;
#ifdef COAL
const int W=40,USE=1; enum{C=0,P=5,n=10,e1,e2,e3,w,db,k1,k2,k3,m1,m2,m3,F,FK=F+5,FU=FK+1,V=FU+3};
#else
const int W=20,USE=2; enum{C=0,P=5,o=10,q,bb,u,w,db,k1,k2,k3,m1,m2,m3,F,FK=F+5,FO=FK+1,FU=FO+1,V=FU+3};
#endif
const int KK[3]={17,11,11};
struct St{int x[V]; int&operator[](int i){return x[i];} int operator[](int i)const{return x[i];}};
struct Ev{St t;int kind,gain;};   // kind 0 tick, 1..5 smelter works, 6..10 stands still for want of the item, 11..15 for the other item, 16 feed, 17 outside, 18.. unloaders
#ifdef COAL
static int late(const St&s){int m=0;if(s[n]>=1)m=max(m,s[e1]+5*(s[n]-1));if(s[n]>=2)m=max(m,s[e2]+5*(s[n]-2));if(s[n]>=3)m=max(m,s[e3]);return m;}
#endif
static void lift(const St&s,vector<Ev>&out,int i){St t=s;t[FU+i]=1;int k=s[k1+i],m=s[m1+i];
  if(k>1){St z=t;z[k1+i]=k-1;z[m1+i]=max(0,m-1);out.push_back({z,18+i,0});}
  if(m)return;
  static const int WS[3][3]={{0,1,-1},{1,2,3},{2,3,4}};int N=i?3:2;const int*X=WS[i];int hi=-1,lo=99;
  for(int j=0;j<N;j++){hi=max(hi,s[X[j]]);lo=min(lo,s[X[j]]);}
  if(hi==lo){St z=t;z[k1+i]=KK[i];z[m1+i]=0;out.push_back({z,18+i,0});return;}
  for(int a=0;a<N;a++)if(s[X[a]]==hi)for(int b=0;b<N;b++)if(s[X[b]]==lo){St z=t;z[X[a]]--;z[X[b]]++;z[k1+i]=KK[i];z[m1+i]=4;out.push_back({z,18+i,0});}
}
static void succ(const St&s,vector<Ev>&out,int lam){
  bool all=true;for(int i=F;i<V;i++)all&=s[i]==1;
  if(all){bool due=s[db]+lam>=W;int A[2][2]={{due?s[w]+1:s[w],due?s[db]+lam-W:s[db]+lam},{s[w]+1,due?s[db]+lam-W:0}};
    for(int i=0;i<2;i++){int w1=A[i][0];
#ifdef COAL
      int N=s[n];bool room=N<3&&w1>=1;int most=min(w1,3-N);
      for(int go=0;go<2;go++){int k=go?most:0;if(go&&most==0)continue;if(!go&&room&&late(s)<=7)continue;
        St t=s;for(int f=F;f<V;f++)t[f]=0;int w2=w1-k;t[w]=min(5,w2);t[db]=w2>=5?0:A[i][1];int e[4]={0,s[e1],s[e2],s[e3]};
        if(k)for(int j=1;j<=N;j++)e[j]=min(e[j],8-5*(N-j));
        for(int j=N+1;j<=N+k;j++)e[j]=j==1?13:max(13,e[j-1]+5);
        t[n]=N+k;t[e1]=e[1];t[e2]=e[2];t[e3]=e[3];out.push_back({t,0,lam});}
#else
      St t=s;for(int f=F;f<V;f++)t[f]=0;int k=min(w1,10-s[o]);t[o]+=k;w1-=k;t[w]=min(5,w1);t[db]=w1>=5?0:A[i][1];out.push_back({t,0,lam});
#endif
    }return;}
  for(int x=0;x<5;x++)if(!s[F+x]){St t=s;t[F+x]=1;
    if(s[C+x]>=USE){out.push_back({t,11+x,0});if(s[P+x]==39){out.push_back({t,1+x,-1});t[P+x]=0;t[C+x]-=USE;}else t[P+x]++;out.push_back({t,1+x,-1});}
    else out.push_back({t,6+x,0});}
  for(int i=0;i<3;i++)if(!s[FU+i])lift(s,out,i);
  if(!s[FK]){
#ifdef COAL
    int N=s[n],a1=max(s[e1]-1,0),a2=max(s[e2]-1,a1+5),a3=max(s[e3]-1,a2+5);bool room=s[C+3]<10;
    for(int took=0;took<2;took++){if(took&&!(N>=1&&room))continue;if(!took&&N>=1&&a1==0&&room)continue;St t=s;t[FK]=1;
      if(took){t[n]--;t[C+3]++;t[e1]=N>=2?a2:0;t[e2]=N>=3?a3:0;t[e3]=0;}else{t[e1]=N>=1?a1:0;t[e2]=N>=2?a2:0;t[e3]=N>=3?a3:0;}
      out.push_back({t,16,0});}
#else
    St t=s;t[FK]=1;bool B=s[C+1]<10,D=s[C+3]<10;if(s[q]>=1&&(B||D)){t[q]--;if(B&&(s[u]==1||!D)){t[C+1]++;t[u]=0;}else{t[C+3]++;t[u]=1;}}out.push_back({t,16,0});
#endif
  }
#ifndef COAL
  if(!s[FO]){St t=s;t[FO]=1;t[bb]=1-s[bb];if(s[bb]&&s[o]>=1&&s[q]<10){t[o]--;t[q]++;}out.push_back({t,17,0});}
#endif
}
static int Y(const St&s,int x){return W*s[C+x]-s[P+x];}
static int qv(const St&s){
#ifdef COAL
  return W*(s[w]+s[n])+s[db];
#else
  return W*(s[w]+s[o]+s[q])+s[db];
#endif
}
static int lead(const St&s){
#ifdef COAL
  return s[n]?max(1,s[e1]):s[w]?14:14+(39-s[db])/5;
#else
  return s[q]?1:s[o]?3-s[bb]:s[w]?4:4+(19-s[db])/5;
#endif
}
// what the feed surely brings against 5 a tick: the least, just before an item enters d, of 40 for each item before it less 5 for each tick until then
static int pb(const St&s){
#ifdef COAL
  int N=s[n],E[4]={0,s[e1],s[e2],s[e3]},m=1<<20;for(int i=1;i<=N;i++)m=min(m,40*(i-1)-5*max(1,E[i]));
  int z=max(late(s)-6,N==3?max(1,s[e1])+1:1);int k=40*N-5*(z+12);if(s[w]==0)k=min(k,40*N+s[db]-105);return min(m,k);
#else
  return 20*s[q]-10+(s[w]?0:s[o]?20*(s[o]-1):20*(s[o]-1)+s[db]-20);
#endif
}
const int CUT[8]={0,40,80,120,160,200,240,320};
static int feats(const St&s,double*f){int m=0,y[5];
  for(int x=0;x<5;x++)f[m++]=y[x]=Y(s,x);
  for(int c=0;c<8;c++)for(int x=0;x<5;x++)f[m++]=min(y[x],CUT[c]);
  int g[3][3]={{y[0],y[1],9999},{y[1],y[2],y[3]},{y[2],y[3],y[4]}};
  for(int i=0;i<3;i++){sort(g[i],g[i]+3);for(int k=0;k<(i?3:2);k++)for(int c=0;c<5;c++)f[m++]=min(g[i][k],CUT[c]);}
  int a[5];memcpy(a,y,sizeof a);sort(a,a+5);for(int k=0;k<4;k++)for(int c=0;c<5;c++)f[m++]=min(a[k],CUT[c]);
  for(int x=0;x<5;x++)f[m++]=s[P+x];
  int Q=qv(s);f[m++]=Q;f[m++]=min(Q,60);f[m++]=min(Q,120);f[m++]=lead(s);f[m++]=min(lead(s),6);
#ifdef COAL
  f[m++]=late(s);f[m++]=pb(s);f[m++]=0;
#else
  f[m++]=pb(s);f[m++]=s[bb];f[m++]=s[u];
#endif
  for(int i=0;i<3;i++)f[m++]=s[k1+i];for(int i=0;i<3;i++)f[m++]=s[m1+i];
  for(int i=F;i<V;i++)f[m++]=1-s[i];
  f[m++]=1;return m;}
struct Rng{uint64_t x;uint64_t next(){x+=0x9E3779B97F4A7C15ull;uint64_t z=x;z=(z^(z>>30))*0xBF58476D1CE4E5B9ull;z=(z^(z>>27))*0x94D049BB133111EBull;return z^(z>>31);}int below(int k){return next()%k;}};
static void fix(St&s){auto c=[&](int i,int a,int b){s[i]=min(b,max(a,s[i]));};
  for(int i=0;i<5;i++){c(C+i,0,10);c(P+i,0,39);}c(w,0,5);c(db,0,W-1);s[db]-=s[db]%5;if(s[w]==5)s[db]=0;for(int i=0;i<3;i++){c(k1+i,1,KK[i]);c(m1+i,0,4);}for(int i=F;i<V;i++)c(i,0,1);
#ifdef COAL
  c(n,0,3);int e[3]={s[e1],s[e2],s[e3]};for(int j=0;j<3;j++)if(j<s[n]){int lo=5*j;if(j)lo=max(lo,e[j-1]+5);e[j]=min(23-5*(s[n]-1-j),max(lo,e[j]));}else e[j]=0;s[e1]=e[0];s[e2]=e[1];s[e3]=e[2];
#else
  c(o,0,10);c(q,0,10);c(bb,0,1);c(u,0,1);
#endif
}
static void rnd(St&s,Rng&r){for(int i=0;i<V;i++)s[i]=r.below(24);for(int i=0;i<5;i++){s[C+i]=r.below(3)?r.below(11):(r.below(2)?10:r.below(3));s[P+i]=r.below(2)?r.below(40):(r.below(2)?0:39);}
  s[db]=r.below(W);s[w]=r.below(6);
#ifdef COAL
  s[n]=r.below(4);
#else
  s[o]=r.below(11);s[q]=r.below(11);s[bb]=r.below(2);s[u]=r.below(2);
#endif
  for(int i=0;i<3;i++){s[k1+i]=1+r.below(KK[i]);s[m1+i]=r.below(2)?0:r.below(5);}int a=r.below(3);for(int i=F;i<V;i++)s[i]=a==0?1:a==1?0:r.below(2);fix(s);}

static double val(const double*A,int nl,int nf,const double*f){double m=1e18;for(int j=0;j<nl;j++){double y=0;const double*a=A+j*nf;for(int i=0;i<nf;i++)y+=a[i]*f[i];m=min(m,y);}return m;}
static double LAM=5;
// a sparse form of the lines, for speed
struct Sp{vector<vector<pair<int,double>>>l;Sp(const double*A,int nl,int nf){l.resize(nl);for(int j=0;j<nl;j++)for(int i=0;i<nf;i++)if(A[j*nf+i])l[j].push_back({i,A[j*nf+i]});}double at(int j,const double*f)const{double y=0;for(auto&z:l[j])y+=z.second*f[z.first];return y;}double mn(const double*f)const{double m=1e18;for(size_t j=0;j<l.size();j++)m=min(m,at(j,f));return m;}};
static double worst(const Sp&A,const Sp&G,const St&s,vector<Ev>&ev,int lam,Ev&best){double f[256],g[256];feats(s,f);if(G.l.size()){double v=G.mn(f);if(v<0)return -1e6+v;}double p=A.mn(f);ev.clear();succ(s,ev,lam);double wo=-1e9;
  for(auto&e:ev){feats(e.t,g);double pp=p;if(e.kind>=11&&e.kind<=15)pp=min(p,A.at(0,g));double d=pp+e.gain-A.mn(g);if(G.l.size())d=max(d,-G.mn(g));if(d>wo){wo=d;best=e;}}return wo;}
extern "C"{
int nvar(){return V;} int nfeat(){St s;memset(&s,0,sizeof s);double f[256];return feats(s,f);}
void feat(const int*x,double*f){St s;memcpy(s.x,x,sizeof s.x);feats(s,f);}
int succs(const int*x,int lam,int*out,int cap){St s;memcpy(s.x,x,sizeof s.x);vector<Ev>e;succ(s,e,lam);int k=0;for(auto&y:e)if(k<cap){memcpy(out+k*(V+2),y.t.x,sizeof s.x);out[k*(V+2)+V]=y.kind;out[k*(V+2)+V+1]=y.gain;k++;}return k;}
int attack(const double*A_,int nl,int nf,const double*G_,int ng,uint64_t seed,int tries,int steps,double eps,const int*seeds,int ns,int lam,int*out,double*amount,int cap){Rng r{seed};int k=0;vector<Ev>ev;Ev be,b2;Sp A(A_,nl,nf),G(G_,ng,nf);
  for(int c=0;c<tries&&k<cap;c++){St s;if(ns&&r.below(4))memcpy(s.x,seeds+(size_t)r.below(ns)*V,sizeof s.x);else rnd(s,r);double wv=worst(A,G,s,ev,lam,be);
    for(int i=0;i<steps;i++){St z=s;int m=1+r.below(3);for(int j=0;j<m;j++){int g=r.below(10);if(g<5){int a=r.below(F);int d=r.below(3)?1:1+r.below(10);z[a]+=r.below(2)?d:-d;}
        else if(g<7){int a=F+r.below(V-F);z[a]=1-z[a];}else if(g==7){int a=r.below(5),b=r.below(5);z[C+a]++;z[C+b]--;}else if(g==8){int on=r.below(2);for(int f=F;f<V;f++)z[f]=on;}else{int a=r.below(10);z[a]=a<5?(r.below(2)?10:r.below(2)):(r.below(2)?39:0);}}
      fix(z);double y=worst(A,G,z,ev,lam,b2);if(y>=wv){wv=y;s=z;be=b2;}}
    if(wv>eps){memcpy(out+(size_t)k*(2*V+2),s.x,sizeof s.x);memcpy(out+(size_t)k*(2*V+2)+V,be.t.x,sizeof s.x);out[(size_t)k*(2*V+2)+2*V]=be.kind;out[(size_t)k*(2*V+2)+2*V+1]=be.gain;amount[k++]=wv;}}
  return k;}
}
