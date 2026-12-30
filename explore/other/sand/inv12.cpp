// inv.cpp: a hand-made invariant for sand, attacked by climbing: from a state where it holds, is there an event after which it doesn't?
#include "so2.cpp"
#include <chrono>
#include <map>
#include <string>
#include <cstdlib>
static double M_=1010,D=0,C=480,LO=40,JIT=15,T0=495,RHO=.4,G6=1.17,G8=1.8,BR=.87,SG=1,GG=5,Y0=60,Y1=100,Y2=125,BP=4.4,U6=4.8,EX=0,CX=80,BH=1,T1=650,CP=300,WV=0,ZC=20,KA=.7,CM=130;static int LAMX=5;
static int todo(const St&s){int n=0;for(int x=0;x<5;x++)n+=!s[fl+x];return n;}
static double SS(const St&s){double y=0;for(int x=0;x<5;x++)y+=Y(s,x);return y;}
// ticks (new-tick events) until P surely gives one, if it isn't blocked and something is on its way
static int wait_(const St&s){if(s[q]>=1)return s[fP];/*0: this tick*/ int t; // q=0: O sends at b=1
  if(s[b]==1)t=s[fO]?0:0;else t=1; /* updates of O still to wait after the coming one */ int w=t+(s[fO]?1:0); /* tick in which O sends */ return w+1;/* P may come before O */ }
// parts: values >= 0 when kept. Returns the least and which.
static double inv(const St&s,int&who){double L_=s[L]-todo(s),m=1e18,S=SS(s)-todo(s),pi=pipe_(s);auto put=[&](int i,double v){if(v<m)m=v,who=i;};
  auto e=[&](int x){return (double)Y(s,x)-!s[fl+x];};
  double ph=s[fO]?10*s[b]:s[b]?(s[o]?20:0):10;                                  // what O brings on average, 10 a tick, as if it had been updated
  double W=20*(s[o]+s[ws])+s[ds];
  put(1,S+min(20*s[q]+W,20*min((double)s[q],9.5)+290+(s[q]==10&&s[fO]?0:ph/2))+D-L_);                                        // the count of all sand
  double Z=min(20*s[q]+ph,s[fP]||(s[sl]==10&&s[sh]==10&&s[se]==10)?ZC:ZC+10);
  double q0=S+(pi<LO?pi:LO+Z/2)+D-L_;                                           // mode 1
  double ya=e(2)-G6*(s[k6]-!s[f6]),yr=e(3)-G8*(s[k8]-!s[f8]),fa=ya>19.0001?0:(19-ya)/G6+1+(1-1/G6)*!s[::fa],fr=yr>19.0001?0:BR*(19-yr)+1+(1-BR)*!s[::fr];
  auto cp=[&](int x){return min(e(x),CP)+WV*max(0.,e(x)-CP);};double c1=cp(0)+cp(1)+cp(4)+RHO*(e(2)+e(3)),u6=s[m6]+s[f6],u8=s[m8]+s[f8];
  double full=c1+(1-RHO)*4*(u6+u8)+Z-T0-(pi>=LO?0:1e9);
  double qq=min(20*s[q]+ph,s[fP]?20.:30.);   // the stock on its way that P can give within a tick or two
  double gH=s[u]?-GG:GG,gE=-gH;             // u=1: E's turn
  double fh=max(0.,BH*(Y0-e(1)-4*u6-qq/2-gH)),fe=max(0.,BH*(Y0-e(4)-qq/2-gE));if(fr>0){fh+=EX*max(0.,CX-min(e(1),CX));fe+=EX*max(0.,CX-min(e(4),CX));}fe=max(fe,Y1-e(4)-qq/2-gE-max(0.,e(3)-21));   // R's lost turn, when E gets it
  fh=max(fh,BP*(Y2-e(1)-e(3)-U6*u6-qq/2-gH));                               // H and R together
  if(pi<LO)fh=fe=0;
  double mn=M_-s[cc]-fa-fr-L_,lo=e(0),f3=max(0.,KA*(T1-full-T0)-SG*(lo-20));
  put(0,mn);if(q0>=min(full,mn-f3-fh-fe))put(2,q0);else if(full<mn-f3-fh-fe)put(3,full);else put(4,mn-f3-fh-fe);
  return m;}
static double worst(const St&s,vector<Ev>&ev,Ev&be,int&who){int w0,w1;double v=inv(s,w0);if(v<0)return -1000+max(-900.,v);ev.clear();succ(s,ev,LAMX);double wo=-1e9;
  for(auto&e:ev){double d=-inv(e.t,w1);if(d>wo)wo=d,be=e,who=w1;}return wo;}
static void fix(St&s){auto c=[&](int i,int a,int b_){s[i]=min(b_,max(a,s[i]));};for(int i=0;i<5;i++)c(i,0,10),c(pl+i,0,39);c(o,0,10);c(q,0,10);c(b,0,1);c(u,0,1);c(ws,0,5);c(ds,0,19);if(LAMX==5)s[ds]-=s[ds]%5;if(s[ws]==5)s[ds]=0;if(s[ws]&&s[o]<10&&!0){int k=min(s[ws],10-s[o]);if(s[fO]==0){s[o]+=k;s[ws]-=k;}}c(k6,1,17);c(k8,1,11);c(m6,0,4);c(m8,0,4);c(cc,0,(int)CM);for(int x:{0,2})if(s[x]<2)s[pl+x]=0;c(L,-50,1400);for(int i=fl;i<V;i++)c(i,0,1);}
int main(int c,char**v){double secs=atof(v[1]);uint64_t seed=atoi(v[2]);map<string,double*>P={{"M",&M_},{"D",&D},{"C",&C},{"LO",&LO},{"JIT",&JIT},{"T0",&T0},{"RHO",&RHO},{"G6",&G6},{"G8",&G8},{"BR",&BR},{"T1",&T1},{"SG",&SG},{"Y0",&Y0},{"Y1",&Y1},{"Y2",&Y2},{"BP",&BP},{"U6",&U6},{"GG",&GG},{"EX",&EX},{"CX",&CX},{"BH",&BH},{"CP",&CP},{"WV",&WV},{"ZC",&ZC},{"KA",&KA},{"CM",&CM}};
  int show=6;for(int i=3;i<c;i++){string z=v[i];size_t e=z.find('=');string n=z.substr(0,e);double y=atof(z.c_str()+e+1);if(n=="LAM")LAMX=y;else if(n=="show")show=y;else *P.at(n)=y;}
  const char*KN[20]={"tick","+l","+h","+a","+r","+e","~l","~h","~a","~r","~e","-l","-h","-a","-r","-e","6","8","P","O"};const char*WN[10]={"main","count","mode1","full","main2","","","","",""};
  Rng r{seed};auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};struct B{double d;St s,t;int n;};map<pair<string,string>,B>best;vector<Ev>ev;Ev be,b2;int who,w2;long n=0;
  while(T()<secs){St s;for(int i=0;i<5;i++)s[i]=r.below(3)?r.below(11):(r.below(2)?10:r.below(3)),s[pl+i]=r.below(3)?r.below(40):(r.below(2)?0:39);s[o]=r.below(11);s[q]=r.below(11);s[b]=r.below(2);s[u]=r.below(2);s[ws]=r.below(6);s[ds]=r.below(20);s[k6]=1+r.below(17);s[k8]=1+r.below(11);s[m6]=r.below(5);s[m8]=r.below(5);s[cc]=r.below((int)CM+1);s[L]=r.below(1112);int a=r.below(3);for(int i=fl;i<V;i++)s[i]=a==0?1:a==1?0:r.below(2);fix(s);
    double w=worst(s,ev,be,who);n++;
    for(int i=0;i<700;i++){St z=s;int m=1+r.below(3);for(int j=0;j<m;j++){int g=r.below(10);if(g<5){int x=r.below(fl);int d=r.below(3)?1:1+r.below(10);z[x]+=r.below(2)?d:-d;}else if(g<7){int x=fl+r.below(V-fl);z[x]=1-z[x];}else if(g==7){z[r.below(5)]++;z[r.below(5)]--;}else if(g==8)z[L]+=r.below(41)-20;else z[pl+r.below(5)]=r.below(2)?0:39;}
      fix(z);double y=worst(z,ev,b2,w2);if(y>=w)w=y,s=z,be=b2,who=w2;}
    if(w>.001){pair<string,string>k={KN[be.kind],WN[who]};auto it=best.find(k);if(it==best.end())best[k]={w,s,be.t,1};else{it->second.n++;if(w>it->second.d)it->second.d=w,it->second.s=s,it->second.t=be.t;}}}
  printf("%ld climbs, %zu kinds of breaks\n",n,best.size());vector<pair<double,pair<string,string>>>o_;for(auto&z:best)o_.push_back({-z.second.d,z.first});sort(o_.begin(),o_.end());
  for(auto&z:o_){B&x=best[z.second];if(show-->0){printf("%7.1f x%d %s breaks %s | ",x.d,x.n,z.second.first.c_str(),z.second.second.c_str());for(int i=0;i<5;i++)printf("%c%d/%d ","lhare"[i],x.s[i],x.s[pl+i]);printf("o%d q%d b%d u%d ws%d ds%d k6=%d k8=%d m%d,%d c=%d L=%d todo ",x.s[o],x.s[q],x.s[b],x.s[u],x.s[ws],x.s[ds],x.s[k6],x.s[k8],x.s[m6],x.s[m8],x.s[cc],x.s[L]);for(int i=fl;i<V;i++)if(!x.s[i])putchar("lhare68PO"[i-fl]);printf(" -> ");for(int i=0;i<L+1;i++)printf("%s%d",i==5||i==10||i==16?"|":" ",x.t[i]);puts("");}else printf("%s/%s:%.0f ",z.second.first.c_str(),z.second.second.c_str(),x.d);}puts("");}
