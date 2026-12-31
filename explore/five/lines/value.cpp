// value.cpp: for many states, how much coal idling a beam of hostile runs can still force (a lower bound on any room), beside the debts of waiting.
// Usage: value COUNT SEED LOWT WIDTH TICKS > file.  A line: value, debts A HRE L, state
#define main learn_main
#include "learn.cpp"
#undef main
struct Bm{St s;int lost;float key;};
static float debts(const St&s,float*d){int y[5];for(int x=0;x<5;x++)y[x]=40*s[cl+x]-s[pl+x]-1+s[fl+x];float v6=R6(s,1)/11.f-1+s[f6],v8=R8(s,1)/11.f-1+s[f8];int z[3]={y[1],y[3],y[4]};sort(z,z+3);
  d[0]=max(0.f,v6-y[2]);d[1]=max(0.f,v8-z[0])+max(0.f,v8+11-z[1])+max(0.f,v8+22-z[2]);d[2]=y[0]<20?20-y[0]:0;return d[0]+d[1]+d[2];}
int value(const St&s0,int W,int LEN,Rng&r,int stop){vector<Bm>P(1,{s0,0,0}),N;vector<Ev>E;int best=0;float d[3];
  for(int t=0;t<LEN;t++){N.clear();int rep=max(1,min(40,2*W/(int)P.size()));for(auto&p:P)for(int k=0;k<rep;k++){Bm z=p;int lam=5;bool ok=true;int mode=r.below(3);
      for(int j=0;j<13;j++){E.clear();succ(z.s,E,lam);if(E.empty())break;bool tk=E[0].kind==0;if(tk&&j)break;int nk=0,kinds[12];for(auto&e:E){bool h=0;for(int i=0;i<nk;i++)h|=kinds[i]==e.kind;if(!h)kinds[nk++]=e.kind;}
        int kd=kinds[r.below(nk)];if(mode==0&&!tk){int bi=0;float bv=-1e9;for(int i=0;i<(int)E.size();i++){float v=debts(E[i].t,d)+(E[i].kind<=5&&E[i].gain==0)+r.below(100)*.02f;if(v>bv){bv=v;bi=i;}}Ev&e=E[bi];if(e.kind>=1&&e.kind<=5&&e.gain==0)z.lost++;z.s=e.t;continue;}
        int c=0,pick=0;for(int i=0;i<(int)E.size();i++)if(E[i].kind==kd&&r.below(++c)==0)pick=i;Ev&e=E[pick];if(kd>=1&&kd<=5&&e.gain==0)z.lost++;int T0=tot(z.s);z.s=e.t;if(tk&&tot(z.s)<T0+lam)ok=false;}
      if(!ok)continue;z.key=z.lost+.8f*debts(z.s,d)+r.below(100)*.05f;best=max(best,z.lost);N.push_back(z);}
    if(N.empty())break;if((int)N.size()>W){nth_element(N.begin(),N.begin()+W,N.end(),[](const Bm&x,const Bm&y){return x.key>y.key;});N.resize(W);}P.swap(N);}
  return best;}
int main(int c,char**a){if(a[1][0]=='-'){int m=atoi(a[2]);vector<St>S_(m);for(auto&s:S_)for(int i=0;i<V;i++)if(scanf("%d",&s.x[i])!=1)return 1;vector<int>o_(m);vector<thread>th;for(int t=0;t<4;t++)th.emplace_back([&,t]{Rng r{(uint64_t)t+1};for(int i=t;i<m;i+=4)for(int k=0;k<3;k++)o_[i]=max(o_[i],value(S_[i],500,140,r,0));});for(auto&x:th)x.join();for(int x:o_)printf("%d ",x);return 0;}
  int M=atoi(a[1]),seed=atoi(a[2]),low=atoi(a[3]),W=atoi(a[4]),LEN=atoi(a[5]);mutex mu;vector<thread>th;
  for(int t=0;t<4;t++)th.emplace_back([&,t]{Rng r{(uint64_t)seed*1000+t};for(int i=0;i<M/4;i++){St s;do{corner(s,r);for(int f=fl;f<V;f++)s[f]=1;}while(!facts(s)||tot(s)<low);int v=value(s,W,LEN,r,0);float d[3];debts(s,d);lock_guard<mutex>g(mu);
    printf("%d %.1f %.1f %.1f %d |",v,d[0],d[1],d[2],tot(s));for(int x=0;x<V;x++)printf(" %d",s[x]);printf("\n");}});for(auto&x:th)x.join();}
