// hand.cpp: a climbing attacker for a room V written by hand (room.h). For each event: the state where it breaks most.
// r = min(V,120). r' <= r (visit), r' <= r - 1 (idle for coal with 2 sand), r' <= r + 5 - lam (tick), or T' + r' <= TB. Usage: hand SECONDS SEED
#define main learn_main
#include "learn.cpp"
#undef main
static double TB=ev("TB",1200);
#include ROOM
static const char*EN[]={"tick","l","h","a","r","e","6","8","k","P","O"};
static void show(const St&s){printf("T=%d |",tot(s));for(int x=0;x<5;x++)printf(" %c%d-%d%s%s",EN[x+1][0],s[cl+x],s[pl+x],s[fl+x]?"":"~",s[sl+x]<2?"!":"");printf(" n%d %d %d %d w%d+%d 6:%d/%d 8:%d/%d v%d f%d%d%d V=%.1f\n",s[n],s[e1],s[e2],s[e3],s[wc],s[dc],s[T6],s[i6],s[T8],s[i8],s[v],s[f6],s[f8],s[fk],room(s));}
static double wst(const St&s,vector<Ev>&E,int kind,int lam,Ev&w){double r0=min(room(s),120.),b=-1e9;E.clear();succ(s,E,lam);for(auto&e:E)if(e.kind==kind){double r1=min(room(e.t),120.),g=e.kind==0?lam-5:e.kind<=5&&e.gain==0?1:0;double a=min(r1-r0+g,tot(e.t)+r1-TB);if(a>b){b=a;w=e;}}return b;}
int main(int c,char**a){double secs=atof(a[1]);int seed=atoi(a[2]);struct R{double v=-1e9;St s;Ev e;};vector<R>best(9);mutex mu;vector<thread>th;auto t0=chrono::steady_clock::now();
  for(int t=0;t<4;t++)th.emplace_back([&,t]{Rng r{(uint64_t)seed*100+t};vector<Ev>E;int it=t*2;
    while(chrono::duration<double>(chrono::steady_clock::now()-t0).count()<secs){int k=it++%9,lam=lamr(r);vector<R>P(60);for(auto&p:P){int tr=0;do{do corner(p.s,r);while(!facts(p.s)||tot(p.s)<TB-126);if(k)p.s[fl+k-1]=0;else for(int f=fl;f<V;f++)p.s[f]=1;p.v=wst(p.s,E,k,lam,p.e);}while(p.v<-1e8&&tr++<20);}
      for(int j=0;j<40000;j++){R&p=P[r.below(60)];if(p.v<-1e8)continue;R z=p;mutate(z.s,r);if(!facts(z.s)||tot(z.s)<TB-126)continue;z.v=wst(z.s,E,k,lam,z.e);if(z.v>=p.v)p=z;else if(j%64==0&&z.v>p.v-3&&j<30000)p=z;}
      for(auto&p:P)if(p.v>best[k].v+1e-6){lock_guard<mutex>g(mu);if(p.v>best[k].v)best[k]=p;}}});
  for(auto&x:th)x.join();
  double m=0;St s;Rng r{99};for(int i=0;i<3000000;i++){corner(s,r);if(facts(s)&&tot(s)>=TB)for(int x=0;x<5;x++)if(s[cl+x]<1)m=max(m,room(s));}
  printf("most V at a coal idle (random): %.1f\n",m);for(int k=0;k<9;k++){printf("%s %.2f: ",EN[k],best[k].v);if(best[k].v>.001){show(best[k].s);printf("        > ");show(best[k].e.t);}else puts("");}}
