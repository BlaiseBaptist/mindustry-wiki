// probe.cpp: the most that an expression reaches in the model (by the policies of hunt.cpp). Compile with -DOBJ='...' over s (state before an
// event), L, k (the event's kind), idle (a smelter stands still now), yc(x) ys(x) (x: 0 l 1 h 2 a 3 r 4 e), Sc Ss (all coal, all sand); -1e9 to leave a state out.
#include "core.cpp"
#include <cstdio>
#include <thread>
#include <mutex>
#include <chrono>
static const int NF=112; struct Leg{int len;double w[NF];int order[10];};
struct Best{double y=-1e18;St s;int L,k;};
static double run(const vector<Leg>&P,Rng r,Best&B){St s;memset(&s,0,sizeof s);for(int i=fl;i<V;i++)s[i]=1;s[b]=r.below(2);s[u]=r.below(2);s[i6]=r.below(3);s[i8]=r.below(3);int L=0;vector<Ev>ev,all;double f[128];double best=-1e18;
  for(auto&g:P)for(int t=0;t<g.len;t++)for(int e=0;e<11;e++){ev.clear();if(e==0)succ(s,ev,5);else{int F=g.order[e-1];all.clear();succ(s,all,5);for(auto&x:all)if(x.t[fl+F]==1)ev.push_back(x);}
      int bi=0;double bw=-1e18;if(ev.size()>1)for(int i=0;i<(int)ev.size();i++){feats(ev[i].t,f);double y=0;for(int k=0;k<NF-1;k++)if(g.w[k]!=0)y+=g.w[k]*f[k];y+=1e-3*r.below(1000);if(y>bw){bw=y;bi=i;}}
      int k=ev[bi].kind;bool idle=k>=1&&k<=5&&ev[bi].gain==0;auto yc=[&](int x){return 40*s[cl+x]-s[pl+x];};auto ys=[&](int x){return 20*s[sl+x]-s[pl+x];};
      int Sc=40*s[n]+40*s[wc]+s[dc],Ss=20*(s[o]+s[q]+s[ws])+s[ds];for(int x=0;x<5;x++){Sc+=yc(x);Ss+=ys(x);}
      double y=(OBJ);if(y>best)best=y;if(y>B.y){B.y=y;B.s=s;B.L=L;B.k=k;}L+=ev[bi].gain;s=ev[bi].t;}
  return best;}
static void leg(Leg&g,Rng&r){int m[4]={12,60,200,600};g.len=1+r.below(m[r.below(4)]);for(int i=0;i<NF;i++)g.w[i]=r.below(3)?0:(r.below(9)-4);for(int i=0;i<10;i++)g.order[i]=i;for(int i=9;i>0;i--)swap(g.order[i],g.order[r.below(i+1)]);}
int main(int c,char**v){double secs=atof(v[1]);uint64_t seed=c>2?atoi(v[2]):1;int nt=c>3?atoi(v[3]):1;mutex mu;Best all;auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};
  vector<thread>th;for(int h=0;h<nt;h++)th.emplace_back([&,h]{Rng r{seed*100+h};Best B;
    while(T()<secs){vector<Leg>P(2+r.below(5));for(auto&g:P)leg(g,r);Rng q{r.next()};double y=run(P,q,B);int since=0;
      for(int i=0;since<150&&T()<secs;i++){auto Q=P;for(int z=1+r.below(2);z--;){int m=r.below(6);if(m==0)leg(Q[r.below(Q.size())],r);else if(m==1){Leg g;leg(g,r);if(Q.size()<9)Q.insert(Q.begin()+r.below(Q.size()+1),g);}else if(m==2){auto&g=Q[r.below(Q.size())];g.len=max(1,g.len+r.below(21)-10);}else if(m==3&&Q.size()>1)Q.erase(Q.begin()+r.below(Q.size()));else if(m==4){auto&g=Q[r.below(Q.size())];swap(g.order[r.below(10)],g.order[r.below(10)]);}else for(int j=0;j<4;j++)Q[r.below(Q.size())].w[r.below(NF)]=r.below(9)-4;}
        double z=run(Q,q,B);since++;if(z>=y){if(z>y)since=0;y=z;P=Q;}}}
    lock_guard<mutex>g(mu);if(B.y>all.y)all=B;});
  for(auto&t:th)t.join();const St&s=all.s;printf("%.0f | L=%d kind %d coal lhare %d %d %d %d %d sand %d %d %d %d %d p %d %d %d %d %d n=%d late=%d wc=%d dc=%d o=%d q=%d b=%d ws=%d T6=%d/%d T8=%d/%d\n",all.y,all.L,all.k,s[cl],s[ch],s[ca],s[cr],s[ce],s[sl],s[sh],s[sa],s[sr],s[se],s[pl],s[ph],s[pa],s[pr],s[pe],s[n],late(s),s[wc],s[dc],s[o],s[q],s[b],s[ws],s[T6],s[i6],s[T8],s[i8]);}
