// inv.cpp: a hand-made invariant for sand, attacked by climbing: from a state where it holds, is there an event after which it doesn't?
#include "so2.cpp"
#include <chrono>
#include <map>
#include <string>
#include <cstdlib>
static thread_local double M_=1010,D=0,C=480,LO=40,JIT=15,T0=495,RHO=.4,G6=1.17,G8=1.8,BR=.87,SG=1,GG=5,Y0=60,Y1=100,Y2=125,BP=4.4,U6=4.8,EX=0,CX=80,BH=1,T1=650,X6=0,X8=0,XS=0,CP=300,WV=0,ZC=20,KA=.7,CM=130;static int LAMX=5;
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
  put(1,S+min(20*s[q]+W,20*min((double)s[q],9.5)+290+(s[q]==10?0:ph/2))+D-L_);                                        // the count of all sand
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
  // the item R may still lose in a tie: weighed by how low H (E) is
  double r2=yr-20,fr2=r2>19.0001?0:BR*(19-r2)+1,t6=max(0.,min(1.,(X6-e(1)+XS*(e(3)))/20)),t8=max(0.,min(1.,(X8-e(4)+XS*e(3))/20));
  fr=max(fr,fr2*max(t6,t8));
  double mn=M_-s[cc]-fa-fr-L_,lo=e(0),f3=max(0.,KA*(T1-full-T0)-SG*(lo-20));
  put(0,mn);if(q0>=min(full,mn-f3-fh-fe))put(2,q0);else if(full<mn-f3-fh-fe)put(3,full);else put(4,mn-f3-fh-fe);
  return m;}
static double worst(const St&s,vector<Ev>&ev,Ev&be,int&who){int w0,w1;double v=inv(s,w0);if(v<0)return -1000+max(-900.,v);ev.clear();succ(s,ev,LAMX);double wo=-1e9;
  for(auto&e:ev){double d=-inv(e.t,w1);if(d>wo)wo=d,be=e,who=w1;}return wo;}
static void fix(St&s){auto c=[&](int i,int a,int b_){s[i]=min(b_,max(a,s[i]));};for(int i=0;i<5;i++)c(i,0,10),c(pl+i,0,39);c(o,0,10);c(q,0,10);c(b,0,1);c(u,0,1);c(ws,0,5);c(ds,0,19);if(LAMX==5)s[ds]-=s[ds]%5;if(s[ws]==5)s[ds]=0;if(s[ws]&&s[o]<10&&!0){int k=min(s[ws],10-s[o]);if(s[fO]==0){s[o]+=k;s[ws]-=k;}}c(k6,1,17);c(k8,1,11);c(m6,0,4);c(m8,0,4);c(cc,0,(int)CM);for(int x:{0,2})if(s[x]<2)s[pl+x]=0;c(L,-50,1400);for(int i=fl;i<V;i++)c(i,0,1);}

#include <thread>
static const int NP=18;static const char*PN[NP]={"M","T0","RHO","BR","SG","GG","Y0","Y1","Y2","BP","U6","BH","T1","ZC","KA","X6","X8","XS"};static double ST[NP]={8,6,0.05,0.02,0.15,2,8,8,8,0.6,1,0.15,20,3,0.1,10,10,0.2};
static void setp(const vector<double>&p){double*a[NP]={&M_,&T0,&RHO,&BR,&SG,&GG,&Y0,&Y1,&Y2,&BP,&U6,&BH,&T1,&ZC,&KA,&X6,&X8,&XS};for(int i=0;i<NP;i++)*a[i]=p[i];}
static double get0(int i){double a[NP]={M_,T0,RHO,BR,SG,GG,Y0,Y1,Y2,BP,U6,BH,T1,ZC,KA,X6,X8,XS};return a[i];}
static double LOB[NP]={960,470,0,0.6,0,0,0,0,0,0,0,0,500,10,0,-100,-100,0},HIB[NP]={1060,525,1,1.5,5,20,200,200,300,10,12,8,900,40,3,200,200,2};
struct Bad{St s;double d;string k;};
static void mut(St&z,Rng&r){int m=1+r.below(3);for(int j=0;j<m;j++){int g=r.below(10);if(g<5){int x=r.below(fl),d=r.below(3)?1:1+r.below(10);z[x]+=r.below(2)?d:-d;}else if(g<7){int x=fl+r.below(V-fl);z[x]=1-z[x];}else if(g==7){z[r.below(5)]++;z[r.below(5)]--;}else if(g==8){int d=1+r.below(20);z[L]+=r.below(2)?d:-d;}else{int d=1+r.below(9);z[L]+=d;z[cc]-=d;}}fix(z);}
static const char*KN[20]={"tick","+l","+h","+a","+r","+e","~l","~h","~a","~r","~e","-l","-h","-a","-r","-e","6","8","P","O"};static const char*WN[5]={"main","count","mode1","full","main2"};
static double cost(const vector<St>&pool,double cap,double*mx){vector<Ev>ev;Ev be;int who;double c=0;*mx=0;for(auto&s:pool){double w=worst(s,ev,be,who);if(w>.001){c+=w<1?.3+w:w;*mx=max(*mx,w);if(c>cap)return c;}}St z{};z[k6]=17;z[k8]=11;z[cc]=(int)CM;if(inv(z,who)<0)return 1e9;return c;}
int main(int c,char**v){double secs=atof(v[1]);uint64_t seed=atoi(v[2]);double cm=c>3?atof(v[3]):120;vector<double>p(NP);for(int i=0;i<NP;i++)p[i]=get0(i);if(c>4){FILE*f=fopen(v[4],"r");char n[20];double y;while(f&&fscanf(f,"%19s %lf",n,&y)==2)for(int i=0;i<NP;i++)if(string(PN[i])==n)p[i]=y;}
  auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};vector<St>pool;const int TH=4;
  for(int round=0;T()<secs;round++){vector<vector<Bad>>out(TH);vector<thread>th;double at=round<3?1.5:2.5;
    for(int k=0;k<TH;k++)th.emplace_back([&,k]{CM=cm;setp(p);Rng r{seed*1000003+round*977+k};double e0=T();vector<Ev>ev;Ev be,b2;int who,w2;while(T()-e0<at){St s;if(pool.size()&&r.below(2))s=pool[r.below(pool.size())];else{for(int i=0;i<5;i++)s[i]=r.below(3)?r.below(11):(r.below(2)?10:r.below(3)),s[pl+i]=r.below(3)?r.below(40):(r.below(2)?0:39);s[o]=r.below(11);s[q]=r.below(11);s[b]=r.below(2);s[u]=r.below(2);s[ws]=r.below(6);s[ds]=r.below(20);s[k6]=1+r.below(17);s[k8]=1+r.below(11);s[m6]=r.below(5);s[m8]=r.below(5);s[cc]=r.below((int)cm+1);s[L]=700+r.below(350);for(int f=fl;f<V;f++)s[f]=r.below(2);}fix(s);
      double w=worst(s,ev,be,who);for(int i=0;i<500;i++){St z=s;mut(z,r);double y=worst(z,ev,b2,w2);if(y>=w)w=y,s=z,be=b2,who=w2;}if(w>.001)out[k].push_back({s,w,string(KN[be.kind])+"/"+WN[who]});}});
    for(auto&x:th)x.join();th.clear();map<string,pair<double,int>>K;size_t nb=0;double mx=0;map<string,int>kc;for(auto&o_:out)for(auto&x:o_){if(kc[x.k]++<250)pool.push_back(x.s);auto&z=K[x.k];z.first=max(z.first,x.d);z.second++;nb++;mx=max(mx,x.d);}
    if(pool.size()>24000){Rng r{seed+round};for(size_t i=0;i<pool.size();i++)swap(pool[i],pool[i+r.below(pool.size()-i)]);pool.resize(20000);}
    printf("%3.0fs round %d bad %zu max %.1f |",T(),round,nb,mx);for(auto&z:K)printf(" %s:%.1fx%d",z.first.c_str(),z.second.first,z.second.second);puts("");
    {char nm[40];sprintf(nm,"par%d.txt",(int)seed);static double bestmx=1e9;double tot=mx+.002*nb;if(round>5&&tot<bestmx){bestmx=tot;FILE*f=fopen(nm,"w");for(int i=0;i<NP;i++)fprintf(f,"%s %.9g\n",PN[i],p[i]);fclose(f);printf("     saved\n");}}if(!nb&&round>2)break;
    vector<vector<double>>bp(TH,p);vector<double>bc(TH);for(int k=0;k<TH;k++)th.emplace_back([&,k]{CM=cm;Rng r{seed*77+round*131+k+5};setp(p);double m;double cur=cost(pool,1e18,&m);double e0=T();auto P=p;double tb=min(12.,2.5+round*.2);while(T()-e0<tb&&(cur>0||T()-e0<.3)){auto Q=P;int n=1+r.below(3);for(int j=0;j<n;j++){int i=r.below(NP);double g=(r.below(2001)-1000)/1000.*ST[i];if(!r.below(6))g*=4;Q[i]=min(HIB[i],max(LOB[i],Q[i]+g));}setp(Q);double y=cost(pool,cur,&m);if(y<=cur)cur=y,P=Q;}bp[k]=P;bc[k]=cur;});
    for(auto&x:th)x.join();int k=min_element(bc.begin(),bc.end())-bc.begin();p=bp[k];printf("     pool %zu cost %.1f |",pool.size(),bc[k]);for(int i=0;i<NP;i++)printf(" %s=%.3g",PN[i],p[i]);puts("");fflush(stdout);}
  FILE*f=fopen("best.par","w");for(int i=0;i<NP;i++)fprintf(f,"%s %.9g\n",PN[i],p[i]);fclose(f);}
