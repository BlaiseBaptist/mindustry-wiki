// Backwards from a visit that lifts the lag over CAP: undo visits one by one, keep only states that satisfy ranges, balance, facts and all
// lines of form 3 (constants from a file). Rules written again here, not taken from model.py. usage: back K-FILE CAP SEED SECONDS LOW [WIDTH]
#include <bits/stdc++.h>
using namespace std; typedef signed char sc;
struct S{sc x[6],p[6],o,ws,ds,bo,q,t,k[2],u[2];short lag;sc f[10];}; // f: a..f S T Q O done this tick
enum{fS=6,fT,fQ,fO}; const int GN[2]={3,2},GR[2][3]={{0,1,3},{2,5,-1}};
struct Line{string n;int mask;bool ful;int K;};vector<Line> L;int KN=6,KA=30,KO=32,CAP=800,LC=550;int turnv[8][3];
struct Extra{int id,v;};vector<function<bool(const S&,int*,int)>> extra;
int lagA(const S&s){int l=s.lag;for(int i=0;i<6;i++)l-=1-s.f[i];return l;}
void ys(const S&s,int*y){for(int i=0;i<6;i++)y[i]=20*s.x[i]-s.p[i]-(1-s.f[i]);}
int vv(const S&s,int&ph){ph=s.f[fO]?(s.bo?10:0):(s.bo?(s.o>=1?20:0):10);return min(20*s.q+ph,s.f[fQ]?20:40);}
bool full(const S&s,const int*y,int v){int j[3];for(int i=0;i<3;i++)j[i]=(s.t==i?1:(s.t+1)%3==i?2:3)-1+s.f[fQ];int sh=20-min(v,20);int US=s.u[0]+s.f[fS],UT=s.u[1]+s.f[fT];
 return y[3]+4*US-5*j[0]-sh>=145&&y[5]+4*UT-5*j[2]-sh>=145&&y[4]-j[1]-sh>=156;}
const char*why;
bool state_ok(const S&s){ for(int i=0;i<6;i++)if(s.x[i]<0||s.x[i]>10||s.p[i]<0||s.p[i]>39)return why="range",0; if(s.o<0||s.o>10||s.ws<0||s.ws>5||s.ds<0||s.ds>19||s.q<0||s.q>10||s.lag<0)return why="range",0;
 for(int g=0;g<2;g++)if(s.k[g]<1||s.k[g]>6||s.u[g]<0||s.u[g]>4||s.k[g]<=s.u[g])return why="clock",0; if(s.x[4]<2&&s.p[4])return why="E",0; if(s.ws==5&&s.ds)return why="ds",0; if(s.ws>=1&&!(s.o==10||(s.o==9&&s.f[fO])))return why="ws",0; return 1;}
bool facts(const S&s){int y[6];ys(s,y);int k0=s.k[0]-1+s.f[fS],k1=s.k[1]-1+s.f[fT];auto B=[&](int a,int b,int k){return y[a]+1-s.f[a]-y[b]+k<=70;};
 if(!(B(2,5,k1)&&B(0,1,k0)&&B(1,0,k0)&&B(0,3,k0)&&B(1,3,k0)))return why="balance",0; auto lo=[&](int i){return s.x[i]==0&&s.p[i]>0;};auto one=[&](int i){return s.x[i]<=1&&s.p[i]>0;};why="facts";
 int nq=1-s.f[fQ]; if(one(2)&&lo(5))return 0;if(lo(2)&&one(5))return 0;if(lo(5)&&s.x[2]>1)return 0;if(lo(0)&&s.x[1]>1)return 0;if(lo(1)&&s.x[0]>1)return 0;if(lo(3)&&(s.x[0]>1||s.x[1]>1))return 0;if(lo(0)&&lo(1)&&lo(3))return 0;
 if(lo(1)&&lo(3)&&s.x[0]<1)return 0;if(lo(0)&&lo(3)&&s.x[1]<1)return 0;if(one(5)&&s.x[2]>2)return 0;if(one(0)&&s.x[1]>2)return 0;if(one(1)&&s.x[0]>2)return 0;if(one(3)&&(s.x[0]>2||s.x[1]>2))return 0;
 if(lo(0)&&s.x[1]==0&&s.x[3]+k0+nq>8)return 0;if(lo(1)&&s.x[0]==0&&s.x[3]+k0+nq>8)return 0;if(lo(2)&&s.x[5]+k1+nq>8)return 0;if(20*(s.x[0]+s.x[1]+s.x[3])-s.p[0]-s.p[1]-s.p[3]<-79)return 0;return 1;}
int worst(const S&s,int*vals=0){ // least room over all lines (quarters of twelfths kept exact): <0 = broken. top is not included
 int y[6];ys(s,y);int la=lagA(s),ph,v=vv(s,ph);bool fl=full(s,y,v);int pi=20*(s.o+s.ws)+s.ds,P=20*s.q+pi,Sm=0;for(int i=0;i<6;i++)Sm+=y[i];int k0=s.k[0]-1+s.f[fS],k1=s.k[1]-1+s.f[fT];int w=1<<29;why="";
 auto T=[&](int r,const char*n){if(r<w){w=r;why=n;}};
 for(size_t i=0;i<L.size();i++){auto&l=L[i];if(l.ful&&!fl)continue;int e=12*la;for(int j=0;j<6;j++)if(l.mask>>j&1)e-=12*y[j];int h=l.mask>>3;int nh=__builtin_popcount(h);if(!l.ful)e+=turnv[h][s.t]-4*nh*P;
  int n1=__builtin_popcount(l.mask&11),n2=__builtin_popcount(l.mask&36);if(n1==1||n1==2)e+=27*k0;if(n2==1)e+=27*k1;T(12*l.K-e,l.n.c_str());}
 int d=la-Sm;T(12*(KN-(d-P)),"N");T(12*KA-(12*d-300*s.q-15*ph+60*(1-s.f[fQ])),"A");if(!fl)T(12*(KO-(d-v)),"O");return w;}
mt19937 R;int rn(int n){return R()%n;}
int hi(const S&s,int g){int m=-1;for(int j=0;j<GN[g];j++)m=max(m,(int)s.x[GR[g][j]]);return m;}int lo_(const S&s,int g){int m=99;for(int j=0;j<GN[g];j++)m=min(m,(int)s.x[GR[g][j]]);return m;}
const int FE[3]={3,4,5};
// all predecessors by one visit; name in nm
void pre(const S&s,vector<pair<S,string>>&o){o.clear();S r;const char*N="abcdef";bool none=1;for(int i=0;i<10;i++)none&=!s.f[i];
 if(none){ // tick
  for(int lam=0;lam<=6;lam++)for(int kk=0;kk<=6&&kk<=s.o;kk++)for(int ws=0;ws<=5;ws++){if(s.lag<lam)continue;S b=s;for(int i=0;i<10;i++)b.f[i]=1;b.lag=s.lag-lam;b.o=s.o-kk;b.ws=ws;
    for(int ds=0;ds<20;ds++){bool due=ds+lam>=20;int w0=ws+(due?1:0),d0=due?ds+lam-20:ds+lam,w1=ws+1,d1=due?ds+lam-20:0;for(int v=0;v<2;v++){int w=v?w1:w0,d=v?d1:d0;int k=min(w,10-b.o);int w2=w-k;if(k!=kk||min(5,w2)!=s.ws||(w2>=5?0:d)!=s.ds)continue;S c=b;c.ds=ds;o.push_back({c,string("tick")+char('0'+v)+"+"+char('0'+lam)});}}}
  return;}
 for(int i=0;i<6;i++)if(s.f[i]){r=s;r.f[i]=0;string n(1,N[i]);if(s.x[i]>=2&&s.p[i]>0){S c=r;c.p[i]--;c.lag++;o.push_back({c,"work_"+n});}if(s.p[i]==0&&s.x[i]<=8){S c=r;c.p[i]=39;c.x[i]+=2;c.lag++;o.push_back({c,"work_"+n});}
   if(s.x[i]>=2&&s.lag<=LC)o.push_back({r,"coal_"+n});if(s.x[i]<2)o.push_back({r,"lack_"+n});}
 for(int g=0;g<2;g++)if(s.f[6+g]){r=s;r.f[6+g]=0;string n=g?"T":"S";if(s.k[g]<6){S c=r;c.k[g]=s.k[g]+1;if(s.u[g]==0){c.u[g]=0;o.push_back({c,n+"rest"});c.u[g]=1;o.push_back({c,n+"rest"});}else if(s.u[g]<4){c.u[g]=s.u[g]+1;o.push_back({c,n+"rest"});}}
   if(s.k[g]==1&&s.u[g]==0&&hi(s,g)==lo_(s,g))for(int K=1;K<=6;K++){S c=r;c.k[g]=K;c.u[g]=0;o.push_back({c,n+"stuck"});}
   if(s.k[g]==6&&s.u[g]==4)for(int a=0;a<GN[g];a++)for(int b=0;b<GN[g];b++)if(a!=b){int X=GR[g][a],Y=GR[g][b];if(s.x[X]>=10||s.x[Y]<=0)continue;S c=r;c.x[X]++;c.x[Y]--;if(!(c.x[X]>c.x[Y]&&c.x[X]==hi(c,g)&&c.x[Y]==lo_(c,g)))continue;for(int K=1;K<=6;K++){c.k[g]=K;c.u[g]=0;o.push_back({c,n+"_"+N[X]+N[Y]});}}}
 if(s.f[fQ]){r=s;r.f[fQ]=0;bool room=s.x[3]<10||s.x[4]<10||s.x[5]<10;if(s.q==0||!room)o.push_back({r,"Qno"});
   int i=(s.t+2)%3;if(s.x[FE[i]]>=1&&s.q<10)for(int t=0;t<3;t++){S c=r;c.q++;c.x[FE[i]]--;c.t=t;bool ok=1;for(int j=t;j!=i;j=(j+1)%3)if(c.x[FE[j]]<10)ok=0;if(ok)o.push_back({c,string("Q_")+N[FE[i]]});}}
 if(s.f[fO]){r=s;r.f[fO]=0;r.bo=1-s.bo;if(!s.bo&&s.o<10&&s.q>=1){S c=r;c.o++;c.q--;o.push_back({c,"Osend"});}if(!(r.bo&&r.o>=1&&r.q<10))o.push_back({r,"Owait"});}}
string show(const S&s){string z;char b[200];for(int i=0;i<6;i++){sprintf(b,"%c%d/%d ","abcdef"[i],s.x[i],s.p[i]);z+=b;}sprintf(b,"o%d+%d ds%d bo%d q%d t%d S%d,%d T%d,%d lag %d done ",s.o,s.ws,s.ds,s.bo,s.q,s.t,s.k[0],s.u[0],s.k[1],s.u[1],lagA(s));z+=b;for(int i=0;i<10;i++)if(s.f[i])z+="abcdefSTQO"[i];return z;}
void loadK(const char*f){ifstream i(f);string w;while(i>>w){auto c=w.rfind(':');string n=w.substr(0,c);int v=stoi(w.substr(c+1));if(n=="-"||n=="!")continue;if(n=="N"||n=="A"||n=="O")continue;bool fl=n[0]=='!';string m=fl?n.substr(1):n;auto add=[&](string m){int k=0;for(char c:m)k|=1<<(c-'a');L.push_back({(fl?"!":"")+m,k,fl,v});};add(m);if(m.find('a')!=string::npos&&m.find('b')==string::npos){replace(m.begin(),m.end(),'a','b');add(m);}}
 for(int h=0;h<8;h++){int n=__builtin_popcount(h);for(int t=0;t<3;t++){int best=0,c=0;if(n&&n<3)for(int i=0;i<3;i++){c+=80*n-((h>>((t+i)%3)&1)?240:0);best=min(best,c);}turnv[h][t]=best;}}}
#ifndef LIB
uint64_t hs(const S&s){uint64_t h=1469598103934665603ull;auto*p=(const unsigned char*)&s;for(size_t i=0;i<sizeof s;i++)h=(h^p[i])*1099511628211ull;return h;}
int main(int n,char**v){loadK(v[1]);CAP=atoi(v[2]);R.seed(atoi(v[3]));double sec=atof(v[4]);int LOW=atoi(v[5]);size_t W=n>6?atoi(v[6]):20000;int MODE=n>7?atoi(v[7]):2;auto T0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-T0).count();};
 struct Nd{S s;int par;char ev[8];int tk;};vector<Nd> A;vector<int> cur;
 // ends: some x lacks with lagA==CAP before it; random states, all lines kept, tried until enough
 long tries=0;double t1=sec*0.25;while(cur.size()<W&&el()<t1){tries++;S s;memset(&s,0,sizeof s);for(int i=0;i<6;i++){s.x[i]=rn(3)?10-rn(4):rn(11);s.p[i]=s.x[i]<2?0:rn(40);}int x=rn(6);s.x[x]=rn(2);s.p[x]=0;s.o=rn(11);if(s.o==10)s.ws=rn(6);s.ds=s.ws==5?0:rn(20);s.bo=rn(2);s.q=rn(11);s.t=rn(3);for(int g=0;g<2;g++){s.k[g]=1+rn(6);s.u[g]=rn(min(5,(int)s.k[g]));}for(int i=0;i<10;i++)s.f[i]=rn(2);s.f[x]=0;int un=0;for(int i=0;i<6;i++)un+=!s.f[i];s.lag=CAP+un;
  if(!state_ok(s)||!facts(s)||worst(s)<0)continue;Nd d;d.s=s;d.par=-1;strcpy(d.ev,"END");d.ev[3]="abcdef"[x];d.ev[4]=0;d.tk=0;A.push_back(d);cur.push_back(A.size()-1);}
 printf("ends %zu of %ld tries\n",cur.size(),tries);vector<pair<S,string>> ps;int gen=0,lowest=9999,bi=-1;map<string,long> dead;
 while(el()<sec&&cur.size()&&A.size()<40000000){gen++;unordered_set<uint64_t> seen;vector<int> nx;for(int id:cur){pre(A[id].s,ps);int c=0;shuffle(ps.begin(),ps.end(),R);int kept=0;for(auto&z:ps){S&s=z.first;if(!state_ok(s)||!facts(s)||worst(s)<0||lagA(s)>CAP){if(cur.size()<W/2)dead[why]++;continue;}auto h=hs(s);if(!seen.insert(h).second)continue;Nd d;d.s=s;d.par=id;strncpy(d.ev,z.second.c_str(),7);d.ev[7]=0;d.tk=A[id].tk+(z.second[0]=='t');A.push_back(d);nx.push_back(A.size()-1);if(++kept>=6)break;}}
  // keep W: in each coarse cell the lowest lag, else random
  if(nx.size()>W){unordered_map<uint64_t,int> cell;shuffle(nx.begin(),nx.end(),R);if(MODE)stable_sort(nx.begin(),nx.end(),[&](int a,int b){return lagA(A[a].s)<lagA(A[b].s);});vector<int> k,rest;for(int id:nx){auto&s=A[id].s;uint64_t c=0;for(int i=0;i<6;i++)c=c*6+s.x[i]/2;c=c*4+s.q/3;c=c*4+(s.o+s.ws)/4;c=c*2+s.bo;if(cell[c]++<3)k.push_back(id);else rest.push_back(id);}
   if(k.size()>W){size_t w1=MODE==2?W/2:MODE==1?W/8:0;vector<int> z(k.begin(),k.begin()+w1);vector<int> y(k.begin()+w1,k.end());shuffle(y.begin(),y.end(),R);y.resize(W-w1);z.insert(z.end(),y.begin(),y.end());k=z;}else for(size_t i=0;k.size()<W&&i<rest.size();i++)k.push_back(rest[i]);nx=k;}
  cur=nx;int m=9999;for(int id:cur){int l=lagA(A[id].s);if(l<m)m=l;if(l<lowest){lowest=l;bi=id;}}
  if(cur.size()<W&&gen%4==0){int tk=0;for(int id:cur){bool z=1;for(int j=0;j<10;j++)z&=!A[id].s.f[j];tk+=z;}printf("   gen %d: %zu states, %d at a tick, lowest %d\n",gen,cur.size(),tk,m);}
  if(gen<=5||gen==10||gen==20||gen%(gen<200?55:gen<2000?330:3300)==0)printf("%d visits back (%d ticks): %zu states, lowest lag %d\n",gen,cur.size()?A[cur[0]].tk:-1,cur.size(),m);
  if(lowest<=LOW)break;}
 printf("lowest lag %d after %d visits, %.0fs, nodes %zu\n",lowest,gen,el(),A.size());for(auto&d:dead)printf(" cut by %s %ld;",d.first.c_str(),d.second);puts("");
 if(bi>=0){vector<int> c;for(int i=bi;i>=0;i=A[i].par)c.push_back(i);printf("CHAIN %zu visits %d ticks\n",c.size()-1,A[bi].tk);for(size_t i=0;i<c.size();i++){bool all0=1;for(int j=0;j<10;j++)all0&=!A[c[i]].s.f[j];if(all0||i<2||i+2>c.size())printf("%s | then %s\n",show(A[c[i]].s).c_str(),A[c[i]].ev);}}}
#endif
