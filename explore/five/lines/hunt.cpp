// hunt.cpp: the worst lag inside the model. Policies: a random weight for each feature; each event goes to the successor with the best weight.
// Policies come in legs and are changed at random, the better kept. Prints the most lag, and how near a loss of supply comes to counting.
#include "core.cpp"
#include <cstdio>
#include <thread>
#include <mutex>
#include <chrono>
using namespace std;
static const int NF=90;static int GO=-1;
struct Leg{int len;double w[NF];int order[11];};
struct Res{int L=-1;St at;int dry[2][5];int lossC=1<<30,lossS=1<<30,sumC=1<<30,sumS=1<<30,idle[2][5];St sC,sS,tC,tS,tI[2][5];};
static double run(const vector<Leg>&P,Rng r,Res&R,int goal){St s;memset(&s,0,sizeof s);for(int i=fl;i<V;i++)s[i]=1;s[b]=r.below(2);s[u]=r.below(2);s[i6]=r.below(3);s[i8]=r.below(3);int L=0;vector<Ev>ev;double f[128];double best=-1e18;
  for(auto&g:P)for(int t=0;t<g.len;t++){
    for(int e=0;e<11;e++){ // tick, then each block in the leg's order
      ev.clear();if(e==0)succ(s,ev,5);else{int F=g.order[e-1];vector<Ev>all;succ(s,all,5);for(auto&x:all)if(x.t[fl+F]==1)ev.push_back(x);}
      int bi=0;double bw=-1e18;if(ev.size()>1){for(int i=0;i<(int)ev.size();i++){feats(ev[i].t,f);double y=0;for(int k=0;k<NF-1;k++)if(g.w[k]!=0)y+=g.w[k]*f[k];y+=1e-3*r.below(1000);if(y>bw){bw=y;bi=i;}}}
      int k=ev[bi].kind;if(k==0){ // supply lost?
        int Sc=0,Ss=0;for(int x=0;x<5;x++){Sc+=40*s[cl+x]-s[pl+x];Ss+=20*s[sl+x]-s[pl+x];}
        int hc=40*ev[bi].t[n]+40*ev[bi].t[wc]+ev[bi].t[dc],hs=20*(ev[bi].t[o]+ev[bi].t[q]+ev[bi].t[ws])+ev[bi].t[ds];
        if(s[Zc]+5>hc){int m=Sc+hc-L-5;if(m<R.lossC){R.lossC=m;R.sC=s;}if(goal==1)best=max(best,-(double)m);m+=L+5;if(m<R.sumC){R.sumC=m;R.tC=s;}if(goal==3)best=max(best,-(double)m);}
        if(s[Zs]+5>hs){int m=Ss+hs-L-5;if(m<R.lossS){R.lossS=m;R.sS=s;}if(goal==2)best=max(best,-(double)m);m+=L+5;if(m<R.sumS){R.sumS=m;R.tS=s;}if(goal==4)best=max(best,-(double)m);}}
      if(k>=1&&k<=5&&ev[bi].gain==0){int x=k-1;int Sc=s[Zc],Ss=s[Zs];for(int y=0;y<5;y++){Sc+=40*s[cl+y]-s[pl+y];Ss+=20*s[sl+y]-s[pl+y];}int mm=min(Sc,Ss);for(int q_=0;q_<2;q_++)if(q_?s[cl+x]<1:s[sl+x]<2){if(mm>R.idle[q_][x]){R.idle[q_][x]=mm;R.tI[q_][x]=s;}if(goal==5+q_*5+x)best=max(best,(double)mm);}if(s[cl+x]<1)R.dry[1][x]=max(R.dry[1][x],L);if(s[sl+x]<2)R.dry[0][x]=max(R.dry[0][x],L);}
      L+=ev[bi].gain;s=ev[bi].t;if(L>R.L){R.L=L;R.at=s;}}
    if(goal==0)best=max(best,(double)L);}
  return best;}
static void leg(Leg&g,Rng&r){int m[4]={12,60,200,500};g.len=1+r.below(m[r.below(4)]);for(int i=0;i<NF;i++)g.w[i]=r.below(3)?0:(r.below(9)-4);for(int i=0;i<10;i++)g.order[i]=i;for(int i=9;i>0;i--)swap(g.order[i],g.order[r.below(i+1)]);}
int main(int c,char**v){double secs=atof(v[1]);uint64_t seed=atoi(v[2]);if(c>3)GO=atoi(v[3]);mutex mu;Res all;memset(all.dry,-1,sizeof all.dry);memset(all.idle,-1,sizeof all.idle);auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};
  vector<thread>th;for(int h=0;h<4;h++)th.emplace_back([&,h]{Rng r{seed*100+h};Res R;memset(R.dry,-1,sizeof R.dry);memset(R.idle,-1,sizeof R.idle);
    while(T()<secs){int goal=GO<0?r.below(5):GO==5?5+r.below(10):GO;vector<Leg>P(2+r.below(5));for(auto&g:P)leg(g,r);Rng q{r.next()};double y=run(P,q,R,goal);
      for(int i=0;i<250&&T()<secs;i++){auto Q=P;int m=r.below(5);if(m==0)leg(Q[r.below(Q.size())],r);else if(m==1){Leg g;leg(g,r);if(Q.size()<9)Q.insert(Q.begin()+r.below(Q.size()+1),g);}else if(m==2)Q[r.below(Q.size())].len=max(1,Q[r.below(Q.size())].len+r.below(21)-10);else if(m==3&&Q.size()>1)Q.erase(Q.begin()+r.below(Q.size()));else for(int j=0;j<4;j++)Q[r.below(Q.size())].w[r.below(NF)]=r.below(9)-4;
        double z=run(Q,q,R,goal);if(z>=y){y=z;P=Q;}}}
    lock_guard<mutex>g(mu);if(R.L>all.L){all.L=R.L;all.at=R.at;}if(R.lossC<all.lossC){all.lossC=R.lossC;all.sC=R.sC;}if(R.sumC<all.sumC){all.sumC=R.sumC;all.tC=R.tC;}if(R.sumS<all.sumS){all.sumS=R.sumS;all.tS=R.tS;}if(R.lossS<all.lossS){all.lossS=R.lossS;all.sS=R.sS;}for(int k=0;k<2;k++)for(int x=0;x<5;x++){all.dry[k][x]=max(all.dry[k][x],R.dry[k][x]);if(R.idle[k][x]>all.idle[k][x]){all.idle[k][x]=R.idle[k][x];all.tI[k][x]=R.tI[k][x];}}});
  for(auto&t:th)t.join();auto pr=[&](const char*a,const St&s){printf("%s: coal l h a r e %d %d %d %d %d, sand %d %d %d %d %d, n=%d wc=%d o=%d q=%d ws=%d Zc=%d Zs=%d\n",a,s[cl],s[ch],s[ca],s[cr],s[ce],s[sl],s[sh],s[sa],s[sr],s[se],s[n],s[wc],s[o],s[q],s[ws],s[Zc],s[Zs]);};
  printf("most lag %d; least room when supply is lost: coal %d, sand %d (0 or more: the loss doesn't count)\nmost lag when l h a r e lacks sand %d %d %d %d %d, coal %d %d %d %d %d\n",all.L,all.lossC,all.lossS,all.dry[0][0],all.dry[0][1],all.dry[0][2],all.dry[0][3],all.dry[0][4],all.dry[1][0],all.dry[1][1],all.dry[1][2],all.dry[1][3],all.dry[1][4]);pr("most lag",all.at);pr("coal lost",all.sC);pr("sand lost",all.sS);printf("least worth of all that is held when supply is lost: coal %d, sand %d\n",all.sumC,all.sumS);pr("least coal",all.tC);pr("least sand",all.tS);for(int k=0;k<2;k++)for(int x=0;x<5;x++){printf("%c lacks %s: least of the two totals at most %d; ","lhare"[x],k?"coal":"sand",all.idle[k][x]);pr("",all.tI[k][x]);}}
