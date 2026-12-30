// the most L at which smelter X lacks sand (X 0..4), by climbing over policies of a few legs
#include "so.cpp"
#include <chrono>
const int NW=17;struct Leg{int len;int w[NW];int ord[9];};
static double sc(const Leg&g,const St&s){double y=0;for(int x=0;x<5;x++)y+=g.w[x]*Y(s,x);for(int i=0;i<4;i++)y+=g.w[5+i]*s[k6+i]*2;y+=g.w[9]*20*s[o]+g.w[10]*20*s[q]+g.w[11]*20*s[ws]+g.w[12]*s[ds];return y;}
int LAM=5;int X;static double run(const vector<Leg>&P,Rng r,St&bs){St s;memset(&s,0,sizeof s);for(int i=fl;i<V;i++)s[i]=1;s[k6]=17;s[k8]=11;double best=-1;vector<Ev>ev,e2;
  for(auto&g:P)for(int t=0;t<g.len;t++)for(int e=0;e<10;e++){ev.clear();e2.clear();succ(s,ev,LAM);if(e){int F=fl+g.ord[e-1];for(auto&z:ev)if(z.t[F])e2.push_back(z);swap(ev,e2);}
    int bi=0;double bw=-1e18;for(size_t i=0;i<ev.size();i++){double y=sc(g,ev[i].t)+1e-3*r.below(900);int k=ev[i].kind;if(k>=6&&k<=10)y+=60*g.w[12+k-6];if(y>bw){bw=y;bi=i;}}
    int k=ev[bi].kind;if(k>=11&&k<=15&&(X==5||k-11==X)&&s[L]>best){best=s[L];bs=s;}s=ev[bi].t;}
  return best;}
int main(int c,char**v){X=atoi(v[1]);double secs=atof(v[2]);CAP=atoi(v[3]);if(c>5)LAM=atoi(v[5]);Rng r{(uint64_t)X*77+atoi(v[4])};auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};double B=-1;St Bs,bs;
  auto leg=[&](Leg&g){int m[4]={12,60,200,500};g.len=1+r.below(m[r.below(4)]);for(int&w:g.w)w=r.below(2)?0:r.below(9)-4;for(int i=0;i<9;i++)g.ord[i]=i;for(int i=8;i>0;i--)swap(g.ord[i],g.ord[r.below(i+1)]);};
  while(T()<secs){vector<Leg>P(1+r.below(5));for(auto&g:P)leg(g);Rng q_{r.next()};double y=run(P,q_,bs);if(y>B)B=y,Bs=bs;
    for(int n=0;n<250&&T()<secs;n++){auto Q=P;for(int z=1+r.below(2);z--;){int m=r.below(6);if(m==0)leg(Q[r.below(Q.size())]);else if(m==1&&Q.size()<8){Leg g;leg(g);Q.insert(Q.begin()+r.below(Q.size()+1),g);}else if(m==2){auto&g=Q[r.below(Q.size())];g.len=max(1,g.len+r.below(21)-10);}else if(m==3&&Q.size()>1)Q.erase(Q.begin()+r.below(Q.size()));else if(m==4){auto&g=Q[r.below(Q.size())];swap(g.ord[r.below(9)],g.ord[r.below(9)]);}else for(int j=0;j<3;j++)Q[r.below(Q.size())].w[r.below(NW)]=r.below(9)-4;}
      double z=run(Q,q_,bs);if(z>=y){if(z>y)n=0;y=z;P=Q;if(y>B)B=y,Bs=bs;}}}
  printf("%c lacks sand, cap %d, rate %d: L up to %.0f | sand",X<5?"lhare"[X]:63,CAP,LAM,B);for(int i=0;i<L;i++)printf("%s%d",i==5||i==10||i==16?" | ":" ",Bs[i]);puts("");}
