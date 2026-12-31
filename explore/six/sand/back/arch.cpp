// Backwards by whole ticks with an archive: one state for each coarse filling and lag; from a random one undo a tick in random order.
// usage: arch K-FILE CAP SEED SECONDS LOW [show]
#define LIB
#include "back.cpp"
struct Nd{S s;int par,dep;};
int main(int n,char**v){loadK(v[1]);CAP=atoi(v[2]);R.seed(atoi(v[3]));double sec=atof(v[4]);int LOW=atoi(v[5]);auto T0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-T0).count();};
 vector<Nd> A;unordered_map<uint64_t,int> ix;vector<vector<int>> by(CAP+20);map<string,long> cutc;long tr=0,okc=0;int lowest=9999,bi=-1,deep=0,di=-1;
 auto key=[&](const S&s,int la){uint64_t c=la/2;for(int i=0;i<6;i++)c=c*8+(s.x[i]<3?s.x[i]:3+(s.x[i]-3)/2);c=c*5+(s.q==0?0:s.q==10?4:1+(s.q-1)/3);c=c*4+(s.o+s.ws)/4;c=c*3+s.t;return c;};
 auto put=[&](const S&s,int par,int dep){int la=lagA(s);auto k=key(s,la);if(ix.count(k))return;ix[k]=A.size();by[la].push_back(A.size());A.push_back({s,par,dep});if(la<lowest){lowest=la;bi=A.size()-1;}if(dep>deep){deep=dep;di=A.size()-1;}};
 vector<pair<S,string>> ps;
 auto undo=[&](S s,bool tick)->pair<bool,S>{ // s: some visits done (tick=false) or none done (undo the tick first)
  if(tick){pre(s,ps);vector<S> o;for(auto&z:ps)if(state_ok(z.first)&&facts(z.first)&&worst(z.first)>=0&&lagA(z.first)<=CAP)o.push_back(z.first);if(o.empty()){cutc["tick"]++;return {false,s};}s=o[rn(o.size())];}
  while(1){int c=0;for(int i=0;i<10;i++)c+=s.f[i];if(!c)return {true,s};pre(s,ps);vector<S> o;string w;for(auto&z:ps){if(state_ok(z.first)&&facts(z.first)&&worst(z.first)>=0&&lagA(z.first)<=CAP)o.push_back(z.first);else w=why;}if(o.empty()){cutc[w]++;return {false,s};}
   // choose the block first, then the way: else the unloader's six clocks get all the weight
   int b[10],m=0;for(int i=0;i<10;i++)if(s.f[i]){for(auto&z:o)if(!z.f[i]){b[m++]=i;break;}}int i=b[rn(m)];vector<S> q;for(auto&z:o)if(!z.f[i])q.push_back(z);s=q[rn(q.size())];}};
 double nxt=5;long ends=0;
 while(el()<sec&&lowest>LOW&&A.size()<20000000){
  if(A.size()<20000||rn(50)==0){S s;memset(&s,0,sizeof s);for(int i=0;i<6;i++){s.x[i]=rn(3)?10-rn(4):rn(11);s.p[i]=s.x[i]<2?0:rn(40);}int x=rn(6);s.x[x]=rn(2);s.p[x]=0;s.o=rn(11);if(s.o==10)s.ws=rn(6);s.ds=s.ws==5?0:rn(20);s.bo=rn(2);s.q=rn(11);s.t=rn(3);for(int g=0;g<2;g++){s.k[g]=1+rn(6);s.u[g]=rn(min(5,(int)s.k[g]));}for(int i=0;i<10;i++)s.f[i]=rn(2);s.f[x]=0;int un=0;for(int i=0;i<6;i++)un+=!s.f[i];s.lag=CAP+un;
   if(!state_ok(s)||!facts(s)||worst(s)<0)continue;auto r=undo(s,false);if(r.first){ends++;put(r.second,-1,0);}continue;}
  int id;if(rn(3)){int l=lowest+(int)(min(rn(1000),rn(1000))/1000.0*(CAP-lowest+1));if(l>CAP||by[l].empty())continue;id=by[l][rn(by[l].size())];}else id=rn(A.size());
  tr++;S s=A[id].s;int d=A[id].dep,par=id;for(int t=0;t<12;t++){auto r=undo(s,true);if(!r.first)break;okc++;s=r.second;d++;size_t z=A.size();put(s,par,d);if(A.size()>z)par=A.size()-1;else break;}
  if(el()>nxt){printf("%3.0fs states %zu ends %ld ticks undone %ld lowest lag %d deepest %d ticks\n",el(),A.size(),ends,okc,lowest,deep);nxt*=1.8;}}
 printf("LOWEST %d (%d ticks back), deepest %d, states %zu, undone %ld of %ld\n",lowest,A[bi].dep,deep,A.size(),okc,tr);for(auto&d:cutc)printf(" %s %ld;",d.first.c_str(),d.second);puts("");
 int c=0;for(int i=bi;i>=0;i=A[i].par)if(c++<(n>6?atoi(v[6]):12))puts(show(A[i].s).c_str());}
