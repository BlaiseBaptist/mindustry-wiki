// full.cpp: the loaded print. Region FULL: three lines on the sand of L, H, E. Claim: while the inlet holds >= 40, FULL keeps itself and
// fa + fr + (ticks idle) never grows. No lag in it.
#include "so2.cpp"
#include <chrono>
#include <map>
#include <string>
#include <cstdlib>
#include <thread>
static thread_local double PZ=0.5, D8=3, C6=3, K0=290, K1=300, A6=4, A8=4, Z1=20, G1=0, KE=105, C8=4, PE=0.5, GE=5, KH=92, B6=4, B8=0, PH=0.5, GH=5, T0=254, W=0.2, G6=1.17, G8=1.8, BA=0.9, BR=0.87, TA=20, TR=20.2, XH=0, XE=0;static const int LAMX=5;
static double lines(const St&s,int&who,double&F){auto e=[&](int x){return (double)Y(s,x)-!s[fl+x];};double u6=s[m6]+s[f6],u8=s[m8]+s[f8],ph=s[fO]?10*s[b]:s[b]?(s[o]?20:0):10,pp=20*s[q]+ph;
  double SS=0;for(int i=0;i<5;i++)SS+=e(i);bool A=s[sl]==10&&s[sh]==10&&s[se]==10;double h=e(1),x=e(4),D=s[fP]||A?0:10,z=min(pp,20+D),z1=min(pp,Z1+D),gt=s[u]?-1:1;double v[4]={s[sh]==10?(A?1e6:h+x+C6*u6+D8*u8+PZ*z-G1*gt-K0):h+x+A6*u6+A8*u8+z1-K1,
    s[sh]==10&&A?1e6:h+B6*u6+B8*u8+PH*z+GH*gt+XH*(s[sh]>s[se])-KH,A?1e6:e(0)+W*(SS+z)-T0,A?1e6:x+C8*u8+PE*z-GE*gt+XE*(s[se]>s[sh])-KE};
  double ya=e(2)-G6*(s[k6]-!s[f6]),yr=e(3)-G8*(s[k8]-!s[f8]);F=(ya>TA+1e-4?0:BA*(TA-ya)+1+(1-BA)*!s[::fa])+(yr>TR+1e-4?0:BR*(TR-yr)+1+(1-BR)*!s[::fr]);
  who=0;for(int i=1;i<4;i++)if(v[i]<v[who])who=i;return v[who];}
static void fix(St&s){auto c=[&](int i,int a,int b_){s[i]=min(b_,max(a,s[i]));};for(int i=0;i<5;i++)c(i,0,10),c(pl+i,0,39);c(o,0,10);c(q,0,10);c(b,0,1);c(u,0,1);c(ws,0,5);c(ds,0,19);if(LAMX==5)s[ds]-=s[ds]%5;if(s[ws]==5)s[ds]=0;if(s[ws]&&s[o]<10&&!0){int k=min(s[ws],10-s[o]);if(s[fO]==0){s[o]+=k;s[ws]-=k;}}c(k6,1,17);c(k8,1,11);c(m6,0,4);c(m8,0,4);c(cc,0,9);for(int x:{0,2})if(s[x]<2)s[pl+x]=0;c(L,-50,1400);for(int i=fl;i<V;i++)c(i,0,1);}
static double worst(const St&s,vector<Ev>&ev,Ev&be,int&who){int w;double F,G;if(pipe_(s)<40)return -2000;double v=lines(s,w,F);if(v<0)return -1000+max(-900.,v);ev.clear();succ(s,ev,LAMX);double wo=-1e9;
  for(auto&e:ev){if(pipe_(e.t)<40||e.kind>=6&&e.kind<=10)continue;double d=-lines(e.t,w,G);if(d>wo)wo=d,be=e,who=w;double g=G-F+(e.kind>=11&&e.kind<=15);if(g>wo)wo=g,be=e,who=4;}return wo;}
static const int NP=28;static const char*PN[NP]={"PZ","D8","C6","K0","K1","A6","A8","Z1","G1","KE","C8","PE","GE","KH","B6","B8","PH","GH","T0","W","G6","G8","BA","BR","TA","TR","XH","XE"};static double ST[NP]={0.05,0.3,0.3,4,4,0.3,0.3,3,2,4,0.3,0.05,1,4,0.3,0.3,0.05,1,4,0.03,0.03,0.03,0.04,0.04,1,1,3,3};
static void setp(const vector<double>&p){double*a[NP]={&PZ,&D8,&C6,&K0,&K1,&A6,&A8,&Z1,&G1,&KE,&C8,&PE,&GE,&KH,&B6,&B8,&PH,&GH,&T0,&W,&G6,&G8,&BA,&BR,&TA,&TR,&XH,&XE};for(int i=0;i<NP;i++)*a[i]=p[i];}
static double get0(int i){double a[NP]={PZ,D8,C6,K0,K1,A6,A8,Z1,G1,KE,C8,PE,GE,KH,B6,B8,PH,GH,T0,W,G6,G8,BA,BR,TA,TR,XH,XE};return a[i];}
static double LOB[NP]={0,0,0,240,250,2,2,0,0,70,0,0,0,60,0,0,0,0,235,0.1,1,1.5,0.8,0.6,15,15,0,0},HIB[NP]={1.5,6,6,330,322,6,6,40,20,161,6,1,20,161,6,6,1,20,258,0.4,1.4,2.2,1.5,1.5,30,30,40,40};
struct Bad{St s;double d;string k;};
static void mut(St&z,Rng&r){int m=1+r.below(3);for(int j=0;j<m;j++){int g=r.below(10);if(g<5){int x=r.below(fl),d=r.below(3)?1:1+r.below(10);z[x]+=r.below(2)?d:-d;}else if(g<7){int x=fl+r.below(V-fl);z[x]=1-z[x];}else if(g==7){z[r.below(5)]++;z[r.below(5)]--;}else if(g==8){int d=1+r.below(20);}else{int d=1+r.below(9);}}fix(z);}
static const char*KN[20]={"tick","+l","+h","+a","+r","+e","~l","~h","~a","~r","~e","-l","-h","-a","-r","-e","6","8","P","O"};static const char*WN[5]={"HE","H","L","E","idle"};
static double cost(const vector<St>&pool,double cap,double*mx){vector<Ev>ev;Ev be;int who;double c=0;*mx=0;for(auto&s:pool){double w=worst(s,ev,be,who);if(w>.001){c+=w<1?.3+w:w;*mx=max(*mx,w);if(c>cap)return c;}}// a print whose L, H and E are full must be in the region, whatever their crafts did
  for(int g=0;g<4;g++){St z{};for(int x:{0,1,4})z[x]=10,z[pl+x]=39;z[k6]=17;z[k8]=11;z[o]=g&1?1:2;z[q]=g&1?1:0;z[u]=g>>1;for(int f=fl;f<V;f++)z[f]=1;double F;double v=lines(z,who,F);if(v<0)c+=100-v;}return c;}
int main(int c,char**v){double secs=atof(v[1]);uint64_t seed=atoi(v[2]);vector<double>p(NP);for(int i=0;i<NP;i++)p[i]=get0(i);if(c==4){FILE*f=fopen(v[3],"r");char n[20];double y;while(f&&fscanf(f,"%19s %lf",n,&y)==2)for(int i=0;i<NP;i++)if(string(PN[i])==n)p[i]=y;}
  bool fx=c>3&&string(v[3])=="fix";if(fx)for(int i=4;i<c;i++){string z=v[i];size_t e=z.find('=');for(int j=0;j<NP;j++)if(z.substr(0,e)==PN[j])p[j]=atof(z.c_str()+e+1);}map<string,Bad>top;
  auto t0=chrono::steady_clock::now();auto T=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};vector<St>pool;const int TH=4;
  for(int round=0;T()<secs;round++){vector<vector<Bad>>out(TH);vector<thread>th;double at=round<3?1.5:2.5;
    for(int k=0;k<TH;k++)th.emplace_back([&,k]{setp(p);Rng r{seed*1000003+round*977+k};double e0=T();vector<Ev>ev;Ev be,b2;int who,w2;while(T()-e0<at){St s;if(pool.size()&&r.below(2))s=pool[r.below(pool.size())];else{for(int i=0;i<5;i++)s[i]=r.below(3)?r.below(11):(r.below(2)?10:r.below(3)),s[pl+i]=r.below(3)?r.below(40):(r.below(2)?0:39);s[o]=r.below(11);s[q]=r.below(11);s[b]=r.below(2);s[u]=r.below(2);s[ws]=r.below(6);s[ds]=r.below(20);s[k6]=1+r.below(17);s[k8]=1+r.below(11);s[m6]=r.below(5);s[m8]=r.below(5);s[cc]=r.below((int)9+1);s[L]=900;s[cc]=5;for(int f=fl;f<V;f++)s[f]=r.below(2);}fix(s);
      double w=worst(s,ev,be,who);for(int i=0;i<500;i++){St z=s;mut(z,r);double y=worst(z,ev,b2,w2);if(y>=w)w=y,s=z,be=b2,who=w2;}if(w>.001)out[k].push_back({s,w,string(KN[be.kind])+"/"+WN[who]});}});
    for(auto&x:th)x.join();th.clear();map<string,pair<double,int>>K;size_t nb=0;double mx=0;map<string,int>kc;for(auto&o_:out)for(auto&x:o_){if(kc[x.k]++<250)pool.push_back(x.s);auto&z=K[x.k];z.first=max(z.first,x.d);z.second++;nb++;mx=max(mx,x.d);auto&tp=top[x.k];if(x.d>tp.d)tp=x;}
    if(fx){pool.resize(min<size_t>(pool.size(),3000));continue;}
    if(pool.size()>24000){Rng r{seed+round};for(size_t i=0;i<pool.size();i++)swap(pool[i],pool[i+r.below(pool.size()-i)]);pool.resize(20000);}
    printf("%3.0fs round %d bad %zu max %.1f |",T(),round,nb,mx);for(auto&z:K)printf(" %s:%.1fx%d",z.first.c_str(),z.second.first,z.second.second);puts("");
    {char nm[40];sprintf(nm,"full%d.txt",(int)seed);static double bestmx=1e9;double tot=mx+.002*nb;if(round>5&&tot<bestmx){bestmx=tot;FILE*f=fopen(nm,"w");for(int i=0;i<NP;i++)fprintf(f,"%s %.9g\n",PN[i],p[i]);fclose(f);printf("     saved\n");}}if(!nb&&round>2)break;
    vector<vector<double>>bp(TH,p);vector<double>bc(TH);for(int k=0;k<TH;k++)th.emplace_back([&,k]{Rng r{seed*77+round*131+k+5};setp(p);double m;double cur=cost(pool,1e18,&m);double e0=T();auto P=p;double tb=min(12.,2.5+round*.2);while(T()-e0<tb&&(cur>0||T()-e0<.3)){auto Q=P;int n=1+r.below(3);for(int j=0;j<n;j++){int i=r.below(NP);double g=(r.below(2001)-1000)/1000.*ST[i];if(!r.below(6))g*=4;Q[i]=min(HIB[i],max(LOB[i],Q[i]+g));}setp(Q);double y=cost(pool,cur,&m);if(y<=cur)cur=y,P=Q;}bp[k]=P;bc[k]=cur;});
    for(auto&x:th)x.join();int k=min_element(bc.begin(),bc.end())-bc.begin();p=bp[k];printf("     pool %zu cost %.1f |",pool.size(),bc[k]);for(int i=0;i<NP;i++)printf(" %s=%.3g",PN[i],p[i]);puts("");fflush(stdout);}
  if(fx){setp(p);for(auto&z:top){Bad&x=z.second;St&s=x.s;printf("%7.1f %-9s ",x.d,z.first.c_str());auto pr=[&](const St&s){for(int i=0;i<5;i++)printf("%c%d/%d ","lhare"[i],s[i],s[pl+i]);printf("o%d q%d b%d u%d ws%d ds%d k%d,%d m%d,%d todo ",s[o],s[q],s[b],s[u],s[ws],s[ds],s[k6],s[k8],s[m6],s[m8]);for(int f=fl;f<V;f++)if(!s[f])putchar("lhare68PO"[f-fl]);int w;double F;double v=lines(s,w,F);printf(" v%.1f F%.1f",v,F);};pr(s);vector<Ev>ev;Ev be;int who;worst(s,ev,be,who);printf("\n                   -> ");pr(be.t);puts("");}return 0;}
  FILE*f=fopen("full.par","w");for(int i=0;i<NP;i++)fprintf(f,"%s %.9g\n",PN[i],p[i]);fclose(f);}
