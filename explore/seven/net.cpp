// lazy static search for prints without unset unloaders. Every belt / phase conveyor carries one item.
#include <bits/stdc++.h>
#include <atomic>
#include <thread>
#include <mutex>
using namespace std; typedef unsigned long long u64; typedef unsigned char u8;
int W,H,K,MAXF; double LIM; int SHOW; double CAPA=6,CAPS=9.1;u64 CAPN=0;int SEED=1;int ML=99,FS=1,FC=3,FARC=9,FARS=9;int MU=0,UNSET=0,LEAST=0;int BELTS=1,LINKS=1,SORT=1,UNL=0;
enum{UN=0,INERT=1,GATE=2,SRT=3/*..8: item*2+inv*/,TI=9/*..12*/,AR=13/*..16*/,PE=17,UL=18,UC=19,US=20,UA=21,LK=24/*+target*/};
struct Geo{int n;int cell[24][4];/* >=100 smelter,-1 outside, else tile*/int px[24],py[24];vector<int> adj[12];int tw[24][24];};
struct Ev{u8 t,d,g,b;};// tile, travelling direction, from gate, from belt
struct St{unsigned short rej[24];u8 nu;u8 dir[2];u8 ty[24];u8 it[24];/*items mask present*/unsigned __int128 seen[3][2];Ev q[64];u8 qn;u8 cov[2];u8 out[3];/*per tile side handled separately*/u8 side[24];/*sides where coal/sand can go out*/};
atomic<u64> nodes{0},found{0},cs{0};mutex mu;chrono::steady_clock::time_point T0;
struct S{Geo&g;vector<int>&sm;int cp[2],cd[2];bool stop=false,capped=false;u64 nn=0;mt19937 rr;int all;bool got=false;
 u64 mine=0;
 bool accept(St&s,int t,int d,bool gsrc,bool bsrc){int ty=s.ty[t];if(ty==UL)return gsrc==0&&!bsrc&&d<4&&g.cell[t][(d+2)&3]>=100;if(ty==INERT||ty==PE||(ty>=UC&&ty<=UA))return false;if(ty==GATE||(ty>=SRT&&ty<TI))return true;if(ty>=TI&&ty<AR)return ((ty-TI)^2)!=d;if(ty>=AR&&ty<PE)return ((ty-AR)^2)!=d&&(bsrc||(ty-AR)==d);if(ty>=LK)return g.tw[t][ty-LK]!=((d+2)&3);return false;}
 bool room(St&s){ // every smelter needs a possible giver for uncovered items, one tile must remain for a node
   int left=0;for(int i=0;i<g.n;i++)if(s.ty[i]<=1)left++;if(!left)return false;
   for(int it=0;it<2;it++)for(int k=0;k<K;k++)if(!(s.cov[it]>>k&1)){bool ok=false;for(int a:g.adj[k]){int t=a/4,e=a%4,ty=s.ty[t];if(ty==UL||ty==(it?UC:US))continue;if(ty>=TI&&ty<PE){if(((ty-TI)&3)!=e)continue;}if(ty>=LK)continue;ok=true;break;}if(!ok)return false;}
   for(int k=0;k<K;k++){bool ok=false;for(int a:g.adj[k]){int t=a/4,ty=s.ty[t];int e=a%4;if(ty==PE||ty>=UC&&ty<=UA)continue;if(ty>=TI&&ty<PE&&(((ty-TI)&3)==e||(s.it[t]&3)))continue;if(ty>=LK&&(s.it[t]&3))continue;ok=true;break;}if(!ok)return false;}
   return true;}
 void push(St&s,int it,int c,int d,bool gs,bool bs){if(c<0)return;if(c>=100){if(it<2)s.cov[it]|=1<<(c-100);return;}int bit=c*4+d;/* gs/bs matters: treat separately*/unsigned __int128&m=s.seen[it][gs?1:0];if(m>>bit&1&&!bs)return;m|=(unsigned __int128)1<<bit;s.q[s.qn++]={(u8)c,(u8)d,(u8)gs,(u8)bs};}
 // expand an item entering tile t with direction d. returns false on impurity
 bool flow(St&s,int it,Ev e){int t=e.t,ty=s.ty[t];if(!accept(s,t,e.d,e.g,e.b))return true;
   if(ty==GATE||(ty>=SRT&&ty<TI)){s.it[t]|=1<<it;bool st=true,sd=true;if(ty!=GATE){int k=(ty-SRT)/2;bool inv=(ty-SRT)&1;bool ahead=(k==it)!=inv;st=ahead;sd=!ahead;}
     for(int r=0;r<3;r++){if(r==0?!st:!sd)continue;int d=r==0?e.d:r==1?(e.d+1)&3:(e.d+3)&3;int c=g.cell[t][d];if(c==-1){if(it<2)s.side[t]|=1<<d;else s.side[t]|=16<<d;continue;}
       if(e.g&&c<100){ // may not go to a third instant block: target must not be gate; mark event g=2
         push2(s,it,c,d);continue;}
       push(s,it,c,d,true,false);}
     return true;}
   if(ty==UL&&it!=2)return true;if(s.it[t]&&s.it[t]!=(1<<it))return false; if(s.it[t]==(1<<it))return true; s.it[t]|=1<<it;
   return leave(s,it,t);}
 void push2(St&s,int it,int c,int d){s.q[s.qn++]={(u8)c,(u8)d,2,0};}
 bool leave(St&s,int it,int t){int ty=s.ty[t];
   if(ty>=TI&&ty<PE){int d=(ty-TI)&3;int c=g.cell[t][d];if(c==-1){s.side[t]|=(it<2?1:16)<<d;}else push(s,it,c,d,false,true);return true;}
   if(ty==UL){for(int d=0;d<4;d++){int c=g.cell[t][d];if(c==-1)s.side[t]|=16<<d;else if(c<100)push(s,it,c,d,false,false);}return true;}
   if(ty==PE){for(int d=0;d<4;d++){bool in=false;for(int j=0;j<g.n;j++)if(s.ty[j]>=LK&&s.ty[j]-LK==t&&g.tw[t][j]==d)in=true;if(in)continue;int c=g.cell[t][d];if(c==-1){s.side[t]|=(it<2?1:16)<<d;}else push(s,it,c,d,false,false);}return true;}
   if(ty>=LK){int u=ty-LK;s.q[s.qn++]={(u8)u,4,0,0};return true;}
   return true;}
 bool fits(St&s,int t,int ty){int m=s.rej[t];if(!m)return true;int old=s.ty[t];s.ty[t]=ty;bool ok=true;for(int b=0;b<12&&ok;b++)if(m>>b&1&&accept(s,t,b/3,b%3==1,b%3==2))ok=false;s.ty[t]=old;return ok;}
 int types(St&s,int*o,Ev e,int it){int n=0;int t=e.t;int c[60],k=0;
   auto links=[&]{int nl=0;for(int j=0;j<g.n;j++)nl+=s.ty[j]>=LK;if(LINKS&&(nl<ML||it==2))for(int j=0;j<g.n;j++)if(j!=t&&g.tw[t][j]>=0&&(s.ty[j]<=INERT||(s.ty[j]==PE||s.ty[j]>=LK))&&s.ty[j]!=LK+t)c[k++]=LK+j;};
   if(e.d==4){c[k++]=PE;links();for(int i=0;i<k;i++)if(fits(s,t,c[i]))o[n++]=c[i];return n;}
   c[k++]=GATE;if(SORT)for(int q=SORT==2?4:0;q<6;q++)c[k++]=SRT+q;if(BELTS||it==2)for(int d=0;d<4;d++){if(it<2&&g.cell[t][d]==-1)continue;bool ar=e.b||d==e.d;c[k++]=(ar?AR:TI)+d;}
   if(UNL&&it==2)c[k++]=UL;links();
   int old=s.ty[t];for(int i=0;i<k;i++){s.ty[t]=c[i];bool a=accept(s,t,e.d,e.g,e.b);s.ty[t]=old;if(a&&fits(s,t,c[i]))o[n++]=c[i];}return n;}
 void run(St s,int it,int ph){ if(stop)return;if((++nn&1023)==0){nodes+=1024;if(CAPN&&nn>CAPN){stop=capped=true;return;}if(chrono::duration<double>(chrono::steady_clock::now()-T0).count()>LIM){stop=true;return;}}
   while(s.qn){Ev e=s.q[--s.qn];int t=e.t;
     if(s.ty[t]<=INERT){int o[60];
        if(e.d!=4){St r=s;r.ty[t]=INERT;r.rej[t]|=1<<(e.d*3+(e.g?1:e.b?2:0));if(room(r))run(r,it,ph);if(stop)return;}
        int n=types(s,o,e,it);if(CAPN)shuffle(o,o+n,rr);for(int i=0;i<n;i++){if(e.g==2&&(o[i]==GATE||(o[i]>=SRT&&o[i]<TI)))continue;St r=s;r.ty[t]=o[i];
        r.q[r.qn++]=e;if(r.qn>60)return;if(!calm(r,t)||it<2&&dirty(r))continue;if(!room(r))continue;run(r,it,ph);if(stop)return;}
        return;}
     if(e.g==2&&(s.ty[t]==GATE||(s.ty[t]>=SRT&&s.ty[t]<TI)))continue;
     if(e.d==4){if(s.ty[t]!=PE&&s.ty[t]<LK)return;if(s.it[t]&&s.it[t]!=(1<<it))return;if(s.it[t])continue;s.it[t]|=1<<it;if(!leave(s,it,t))return;continue;}
     if(!flow(s,it,e))return;
     if(!room(s))return; }
   if(it<2){if(!ph){s.dir[it]=s.cov[it];if(__builtin_popcount(all&~s.cov[it])>(it?FARS:FARC))return;}ph=1;if(s.cov[it]!=all){close(s);if(s.cov[it]!=all){spread(s,it,ph);return;}}if(it==0){inlet(s,1);}else{if(!cap(s))return;cs++;sil(s,0);}}
   else{ // smelter ph done
     bool ok=false;for(int t=0;t<g.n;t++)if((s.side[t]>>4)&~(s.side[t]&15)&15)if(true)ok=true;
     if(!ok)return; sil2(s,ph);} }
 bool dirty(St&r){bool g1[32]={},g2[32]={};int n=g.n;for(int t=0;t<n;t++)if(r.ty[t]==GATE)for(int d=0;d<4;d++)if(g.cell[t][d]>=100)g1[t]=true;
   for(int t=0;t<n;t++)if(r.ty[t]==GATE){g2[t]=g1[t];for(int d=0;d<4;d++){int c=g.cell[t][d];if(c>=0&&c<100&&g1[c])g2[t]=true;}}
   for(int t=0;t<n;t++){int y=r.ty[t];if(!(y>=LK||(y>=TI&&y<PE)))continue;for(int d=0;d<4;d++){int c=g.cell[t][d];if(c>=100){if(accept(r,t,(d+2)&3,false,false))return true;}else if(c>=0&&g2[c]&&accept(r,t,(d+2)&3,true,false))return true;}}return false;}
 bool calm(St&r,int t){for(int d=0;d<4;d++){int c=g.cell[t][d];if(c>=0&&c<100&&r.ty[c]>=UC&&r.ty[c]<=UA&&accept(r,t,(d+2)&3,false,false))return false;}return true;}
 bool cap(St&r){for(int x=0;x<g.n;x++){int yy=r.ty[x];if(!(yy>=UC&&yy<=UA))continue;double load=0;for(int j=0;j<2;j++){int cv=r.dir[j];bool ch=true;while(ch){ch=false;for(int a=0;a<g.n;a++){int y=r.ty[a];if(a==x||!(y==UA||y==(j?US:UC)))continue;int z=0;for(int d=0;d<4;d++)if(g.cell[a][d]>=100)z|=1<<(g.cell[a][d]-100);if((z&cv)&&(z&~cv)){cv|=z;ch=true;}}}int far=__builtin_popcount(all&~cv);if(yy==UA&&far>(j?FS:FC))return false;load+=far*(j?3:1.5);}
   if(load>(yy==UA?CAPA:CAPS))return false;if(load==0)return false;}return true;}
 void close(St&r){bool ch=true;while(ch){ch=false;for(int a=0;a<g.n;a++){int y=r.ty[a];if(!(y==UA||y==UC||y==US))continue;int z=0;for(int d=0;d<4;d++)if(g.cell[a][d]>=100)z|=1<<(g.cell[a][d]-100);for(int j=0;j<2;j++)if((y==UA||y==(j?US:UC))&&(z&r.cov[j])&&(z&~r.cov[j])){r.cov[j]|=z;ch=true;}}}}
 void spread(St&s,int it,int ph){if(s.nu>=MU)return;
   for(int t=0;t<g.n;t++)if(s.ty[t]<=1){int m=0;bool ok=true;for(int d=0;d<4;d++){int c=g.cell[t][d];if(c>=100)m|=1<<(c-100);else if(c>=0){if(accept(s,c,d,false,false))ok=false;}}
     if(!ok||!(m&s.cov[it])||!(m&~s.cov[it]))continue;
     for(int o=0;o<1+UNSET;o++){St r=s;r.nu++;r.ty[t]=o?UA:it?US:UC;
       bool ch=true;while(ch){ch=false;for(int a=0;a<g.n;a++){int y=r.ty[a];if(!(y==UA||y==UC||y==US))continue;int z=0;for(int d=0;d<4;d++)if(g.cell[a][d]>=100)z|=1<<(g.cell[a][d]-100);for(int j=0;j<2;j++)if((y==UA||y==(j?US:UC))&&(z&r.cov[j])&&(z&~r.cov[j])){r.cov[j]|=z;ch=true;}}}
       r.qn=0;if(room(r))run(r,it,ph);if(stop)return;}}}
 // silicon, smelter by smelter: need each smelter alone to reach a clean side. use separate it/side bookkeeping
 void sil(St s,int k){ if(got&&!SHOWALL)return; if(k==K){done(s);return;}
   // silicon from smelter k; track sides reached by this smelter
   St r=s;for(int t=0;t<g.n;t++){r.side[t]&=15; if(r.it[t]&4)r.it[t]&=~4;}r.seen[2][0]=r.seen[2][1]=0;r.qn=0;
   for(int a:g.adj[k]){int t=a/4,e=a%4;push(r,2,t,(e+2)&3,false,false);} run(r,2,k);}
 void sil2(St&s,int k){sil(s,k+1);}
 bool SHOWALL=false;
 void done(St&s){int left=0;for(int i=0;i<g.n;i++)if(s.ty[i]<=1)left++;if(!left)return;for(int i=0;i<g.n;i++)if((s.ty[i]==PE||s.ty[i]>=LK)&&!s.it[i])return; // belts impure by different smelters are fine: silicon only
   got=true;found++;mine++;lock_guard<mutex> l(mu);if((int)found<=SHOW)print(s);}
 void print(St&s){const char*D=">^<v";vector<string> m(H,string(W*3,' '));for(int k=0;k<K;k++)for(int x=0;x<2;x++)for(int y=0;y<2;y++){m[sm[k]/W+y][(sm[k]%W+x)*3]='A'+k;}
   for(int t=0;t<g.n;t++){string z;int ty=s.ty[t];if(ty<=1)z=".";else if(ty==GATE)z="g";else if(ty<TI)z=string(1,"csi"[(ty-SRT)/2])+((ty-SRT)&1?"!":"=");else if(ty<AR)z=string("t")+D[ty-TI];else if(ty<PE)z=string("a")+D[ty-AR];else if(ty==PE)z="P";else if(ty==UL)z="Ui";else if(ty==UC)z="Uc";else if(ty==US)z="Us";else if(ty==UA)z="U*";else z=string("L")+D[g.tw[t][ty-LK]];for(size_t i=0;i<z.size();i++)m[g.py[t]][g.px[t]*3+i]=z[i];}
   printf("coal (%d,%d)%c sand (%d,%d)%c\n",g.px[cp[0]],g.py[cp[0]],D[cd[0]],g.px[cp[1]],g.py[cp[1]],D[cd[1]]);for(int y=H-1;y>=0;y--)printf("  %s\n",m[y].c_str());fflush(stdout);}
 void inlet(St&s0,int it){ int sh=CAPN?rr()%g.n:0;for(int t0=0;t0<g.n;t0++)for(int d=0,t=(t0+sh)%g.n;d<4;d++)if(g.cell[t][(d+2)&3]==-1){ // travels d into t
     if(it==1&&t==cp[0]&&d==cd[0])continue; cp[it]=t;cd[it]=d;
     int o[40],n=0;
     if(s0.ty[t]<=INERT){o[n++]=PE;for(int j=0;j<g.n;j++)if(LINKS&&j!=t&&g.tw[t][j]>=0&&(s0.ty[j]<=INERT||(s0.ty[j]==PE||s0.ty[j]>=LK))&&s0.ty[j]!=LK+t)o[n++]=LK+j; if(it==0||K<=3){o[n++]=GATE;if(SORT)for(int k=SORT==2?4:0;k<6;k++)o[n++]=SRT+k;if(BELTS)for(int e=0;e<4;e++){o[n++]=TI+e;o[n++]=AR+e;}}}
     else o[n++]=s0.ty[t];
     for(int i=0;i<n;i++){if(s0.ty[t]<=INERT&&!fits(s0,t,o[i]))continue;St s=s0;s.ty[t]=o[i];s.qn=0;s.side[t]|=1<<((d+2)&3);bool ph=o[i]==PE||o[i]>=LK;if(it==1&&!ph&&K>3)continue;
       if(ph){if(s.it[t]&&s.it[t]!=(1<<it))continue;s.it[t]|=1<<it;leave(s,it,t);}
       else s.q[s.qn++]={(u8)t,(u8)d,0,1};
       if(!room(s))continue;run(s,it,0);if(stop)return;} } }
};
int main(int c,char**v){W=atoi(v[1]);H=atoi(v[2]);K=atoi(v[3]);LIM=atof(v[4]);SHOW=atoi(v[5]);string op=c>6?v[6]:"bls";BELTS=op.find('b')!=string::npos;LINKS=op.find('l')!=string::npos;SORT=op.find('s')!=string::npos;if(op.find('q')!=string::npos)SORT=2;UNL=op.find('u')!=string::npos;int p=0,P=1;if(getenv("CAPA"))CAPA=atof(getenv("CAPA"));if(op.find('1')!=string::npos)MU=1;if(op.find('2')!=string::npos)MU=2;if(op.find('3')!=string::npos)MU=3;if(op.find('4')!=string::npos)MU=4;if(getenv("FS"))FS=atoi(getenv("FS"));if(getenv("FC"))FC=atoi(getenv("FC"));if(getenv("FAR")){FARC=atoi(getenv("FAR"));FARS=FARC;}if(getenv("CAPN"))CAPN=atoll(getenv("CAPN"));if(getenv("SEED"))SEED=atoi(getenv("SEED"));if(getenv("ML"))ML=atoi(getenv("ML"));if(getenv("FARS"))FARS=atoi(getenv("FARS"));UNSET=op.find('a')!=string::npos;if(c>7)sscanf(v[7],"%d/%d",&p,&P);
 int N=W*H; vector<vector<int>> T; vector<int> s; vector<char> u(N);
 function<void(int)> go=[&](int from){ if((int)s.size()==K){T.push_back(s);return;}
  for(int q=from;q<N;q++){int x=q%W,y=q/W; if(x+1>=W||y+1>=H||u[q]||u[q+1]||u[q+W]||u[q+W+1])continue; u[q]=u[q+1]=u[q+W]=u[q+W+1]=1;s.push_back(q);go(q+1);s.pop_back();u[q]=u[q+1]=u[q+W]=u[q+W+1]=0;}};go(0);
 auto canon=[&](const vector<int>&s){for(int t=1;t<4;t++){vector<int> r;for(int q:s){int x=q%W,y=q/W;if(t&1)x=W-2-x;if(t&2)y=H-2-y;r.push_back(y*W+x);}sort(r.begin(),r.end());if(r<s)return false;}return true;};
 vector<vector<int>> U;for(auto&s:T)if(canon(s))U.push_back(s);mt19937 rg(SEED);shuffle(U.begin(),U.end(),rg);T0=chrono::steady_clock::now();
 atomic<int> capd{0};atomic<size_t> ix{0};atomic<int> fin{0},til{0};vector<thread> th;for(int z=0;z<4;z++)th.emplace_back([&]{for(;;){size_t i=ix++;if(i>=U.size())return;if((int)(i%P)!=p)continue;auto&s=U[i];Geo g;vector<int> own(N,-1),id(N,-1);for(int k=0;k<K;k++)for(int d:{0,1,W,W+1})own[s[k]+d]=k;g.n=0;for(int q=0;q<N;q++)if(own[q]<0){id[q]=g.n;g.px[g.n]=q%W;g.py[g.n]=q/W;g.n++;}
   int dx[]={1,0,-1,0},dy[]={0,1,0,-1};for(int t=0;t<g.n;t++)for(int d=0;d<4;d++){int X=g.px[t]+dx[d],Y=g.py[t]+dy[d];if(X<0||Y<0||X>=W||Y>=H){g.cell[t][d]=-1;continue;}int q=Y*W+X;if(own[q]>=0){g.cell[t][d]=100+own[q];g.adj[own[q]].push_back(t*4+d);}else g.cell[t][d]=id[q];}
   for(int a=0;a<g.n;a++)for(int b=0;b<g.n;b++){g.tw[a][b]=-1;if(a==b)continue;if(g.py[a]==g.py[b]&&abs(g.px[a]-g.px[b])<=12)g.tw[a][b]=g.px[b]>g.px[a]?0:2;if(g.px[a]==g.px[b])g.tw[a][b]=g.py[b]>g.py[a]?1:3;}
   bool bad=false;for(int k=0;k<K;k++)if(g.adj[k].size()<2)bad=true;if(!bad){S x{g,s};x.all=(1<<K)-1;x.rr.seed(SEED*7919+i);St o;memset(&o,0,sizeof o);x.inlet(o,0);nodes+=x.nn&1023;if(x.stop&&!x.capped)return;if(x.capped)capd++;if(x.mine)til++;}
   fin++;}});for(auto&t:th)t.join();
 printf("%dx%d K%d %s: %d of %zu tilings done (%d of them cut short), %llu nodes, %llu coal+sand nets, %llu found in %d tilings, %.0fs\n",W,H,K,op.c_str(),(int)fin,U.size(),(int)capd,(u64)nodes,(u64)cs,(u64)found,(int)til,chrono::duration<double>(chrono::steady_clock::now()-T0).count());}
