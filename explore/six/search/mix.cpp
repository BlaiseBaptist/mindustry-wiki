// six smelters, no store ever sees two kinds of item. usage: W H K seconds seed [hard=1: silicon unloaders allowed]
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <vector>
#include <set>
#include <string>
#include <random>
#include <chrono>
using namespace std;
int W,H,K,N; int own[64]; int nx[64][4]; vector<vector<int>> tils; vector<int> cur;
enum{EMPTY,GATE,JUNC,CONV,SORT=CONV+4,INV=SORT+3,UNL=INV+3,PH=UNL+1,NODE,BE,BS, UC=40, UD=41};
int t[64]; int pc,pd,qc,qd; // coal cell/side, sand cell/side; coal cell may be any block
unsigned outl; // outlets: bit cell*? use array
bool outs[64][4];
int stores[64][4]; int gotc,gots; int silo; bool leak; int cont;
bool vis[64][4][3][3]; int curS;
mt19937 rng;
struct St{int c,d,k,it;}; St stk[4096]; int sp;
// push item it from a block into direction d out of cell c, k = instant blocks before
void push(int c,int d,int k,int it){ int z=nx[c][d];
  if(z<0){ if(outs[c][d]){ if(it==2) silo|=1<<curS; else leak=true;} return; }
  if(own[z]>=0){ if(it==0) gotc|=1<<own[z]; if(it==1) gots|=1<<own[z]; return; }
  int b=t[z]; if(b==EMPTY||b==NODE||b==PH||b==UNL||b==UC||b==UD||b==BE) return;
  if(b>=BS&&b<UC){ if((b-BS)%4==(d+2)%4) return; if(vis[z][0][0][it]) return; vis[z][0][0][it]=1; stores[z][0]|=1<<it; stk[sp++]={z,0,0,it}; return; }
  if(b==GATE||(b>=SORT&&b<UNL)){ if(k>=2) return; if(vis[z][d][k][it]) return; vis[z][d][k][it]=1; stk[sp++]={z,d,k,it}; return; }
  if(b==JUNC){ if(vis[z][d][0][it]) return; vis[z][d][0][it]=1; stores[z][d]|=1<<it; stk[sp++]={z,d,0,it}; return; }
  int f=b-CONV; if((f+2)%4==d) return; if(vis[z][0][0][it]) return; vis[z][0][0][it]=1; stores[z][0]|=1<<it; stk[sp++]={z,0,0,it};
}
void run(){ while(sp){ St s=stk[--sp]; int b=t[s.c]; int d=s.d,k=s.k,it=s.it;
  if(b>=BS&&b<UC){ int e=(b-BS)%4,z=s.c; for(int i=0;i<=(b-BS)/4&&z>=0;i++) z=nx[z][e]; if(z>=0&&own[z]<0&&t[z]==BE) for(int f=0;f<4;f++) if(f!=(e+2)%4) push(z,f,0,it); }
  else if(b==GATE){ push(s.c,d,k+1,it); push(s.c,(d+1)%4,k+1,it); push(s.c,(d+3)%4,k+1,it); }
  else if(b==JUNC) push(s.c,d,0,it);
  else if(b>=CONV&&b<SORT) push(s.c,b-CONV,0,it);
  else { bool inv=b>=INV; int x=inv?b-INV:b-SORT; if((it==x)!=inv) push(s.c,d,k+1,it); else {push(s.c,(d+1)%4,k+1,it);push(s.c,(d+3)%4,k+1,it);} }
}}
bool hard; int UCOST=2;
int dc,ds; int SW=40,CW=40;
// smallest group of smelters joined by unloaders of kind u; 0 if one group
int comp(int u){ int p[16]; for(int i=0;i<K;i++)p[i]=i; auto f=[&](int i){while(p[i]!=i)i=p[i];return i;};
 for(int c=0;c<N;c++) if(own[c]<0&&t[c]==u){int a=-1;for(int d=0;d<4;d++){int z=nx[c][d]; if(z>=0&&own[z]>=0){ if(a<0)a=own[z]; else p[f(own[z])]=f(a);} } }
 int n[16]={0},m=K; for(int i=0;i<K;i++)n[f(i)]++; int g=0; for(int i=0;i<K;i++) g+=n[i]>0; return g-1; }
// sand: without unloader c, how many smelters have none? each moves enough for three
int over(){ int bad=0; for(int x=0;x<N;x++) if(own[x]<0&&t[x]==UD){ int g=ds; for(bool ch=true;ch;){ch=false; for(int c=0;c<N;c++) if(c!=x&&own[c]<0&&t[c]==UD){int m=0;for(int d=0;d<4;d++){int z=nx[c][d]; if(z>=0&&own[z]>=0)m|=1<<own[z];} if((m&g)&&(m|g)!=g){g|=m;ch=true;}}} int k=K-__builtin_popcount(g); if(k>3) bad+=k-3; } return bad; }
// how far the margin of an ore is below 25: what it holds when its inlet jams, less ten for each smelter
// that shares no unloader with the one that waits
int thin(int u,int near,bool ph){ int m=K; for(int i=0;i<K;i++){ int g=1<<i; for(int c=0;c<N;c++) if(own[c]<0&&t[c]==u){int q=0;for(int d=0;d<4;d++){int z=nx[c][d]; if(z>=0&&own[z]>=0)q|=1<<own[z];} if(q>>i&1)g|=q;} m=min(m,__builtin_popcount(g)); }
 int x=10*__builtin_popcount(near)+(ph?25:9)-10*(K-m); return x>=25?0:25-x; }
// smelters that share no unloader of kind u with at least k-1 others
int lone(int u,int k){ int r=0; for(int i=0;i<K;i++){ int g=1<<i; for(int c=0;c<N;c++) if(own[c]<0&&t[c]==u){int q=0;for(int d=0;d<4;d++){int z=nx[c][d]; if(z>=0&&own[z]>=0)q|=1<<own[z];} if(q>>i&1)g|=q;} r+=max(0,k-__builtin_popcount(g)); } return r; }
int evalu(){ for(int c=0;c<N;c++)for(int d=0;d<4;d++){stores[c][d]=0;for(int k=0;k<3;k++)for(int i=0;i<3;i++)vis[c][d][k][i]=0;} gotc=gots=silo=0;leak=false;sp=0;
  auto in=[&](int c,int d,int it){ if(t[c]==PH){ for(int e=0;e<4;e++) if(e!=d) push(c,e,0,it);} else { // from an outside belt, coming in through side d, moving opposite
      int m=(d+2)%4; int b=t[c]; if(b==GATE||(b>=SORT&&b<UNL)){ if(!vis[c][m][0][it]){vis[c][m][0][it]=1;stk[sp++]={c,m,0,it};} } else if(b==JUNC){vis[c][m][0][it]=1;stores[c][m]|=1<<it;stk[sp++]={c,m,0,it};} else if(b>=CONV&&b<SORT&&(b-CONV)!=d){vis[c][0][0][it]=1;stores[c][0]|=1<<it;stk[sp++]={c,0,0,it};} } };
  in(pc,pd,0); run(); in(qc,qd,1); run();
  dc=gotc,ds=gots; for(bool ch=true;ch;){ ch=false; for(int c=0;c<N;c++) if(own[c]<0&&(t[c]==UC||t[c]==UD)&&!vis[c][3][0][2]){ int g=t[c]==UC?gotc:gots; bool h=false; for(int d=0;d<4;d++){int z=nx[c][d]; if(z>=0&&own[z]>=0&&(g>>own[z]&1)) h=true;} if(h){ ch=true; vis[c][3][0][2]=1; for(int e=0;e<4;e++) push(c,e,0,t[c]==UD); run(); } } }
  // silicon, one smelter at a time (the visited marks are kept apart)
  bool all[64]; int ls=0;
  for(int s=0;s<K;s++){ curS=s; for(int c=0;c<N;c++)for(int d=0;d<4;d++)for(int k=0;k<3;k++)vis[c][d][k][2]=0; sp=0;
    for(int c=0;c<N;c++) if(own[c]==s) for(int d=0;d<4;d++){ int z=nx[c][d]; if(z<0||own[z]==s) continue; if(own[z]<0&&t[z]==UNL){ for(int e=0;e<4;e++) push(z,e,0,2);} else push(c,d,0,2);} run(); }
  cont=0; for(int c=0;c<N;c++) for(int d=0;d<4;d++) if(__builtin_popcount(stores[c][d])>1) cont++;
  int full=__builtin_popcount(gotc)+__builtin_popcount(gots)+__builtin_popcount(silo);
  int cost=0; for(int c=0;c<N;c++) if(own[c]<0){ if(t[c]==UNL) cost+=2; if(t[c]==JUNC||(t[c]>=CONV&&t[c]<SORT)) cost+=4; if(t[c]>=BE&&t[c]<UC) cost+=4; if(t[c]==UC||t[c]==UD){ cost+=UCOST; bool dir=false; for(int d=0;d<4;d++){int z=nx[c][d]; if(z<0) continue; if(own[z]>=0){ if((t[c]==UC?dc:ds)>>own[z]&1) dir=true; } else if(t[z]!=EMPTY&&t[z]!=PH&&t[z]!=UNL&&t[z]!=UC&&t[z]!=UD) cost+=30; } if(!dir) cost+=1; } }
  return 100*(3*K-full)+150*cont+(leak?300:0)+cost+(t[pc]==PH&&(pc%W==qc%W||pc/W==qc/W)&&nx[pc][0]!=qc&&nx[pc][1]!=qc&&nx[pc][2]!=qc&&nx[pc][3]!=qc?80:0)+(t[pc]==PH?0:5)+2*(K-__builtin_popcount(ds))+over()*60+60*max(0,3-__builtin_popcount(ds))+60*max(0,2-__builtin_popcount(dc))+25*lone(UD,2)+20*lone(UC,3)+(t[pc]==PH?0:60);
}
void place(int c,int k){ if(k==K){tils.push_back(vector<int>(own,own+N));return;} for(;c<N;c++){int x=c%W,y=c/W; if(x+1<W&&y+1<H&&own[c]<0&&own[c+1]<0&&own[c+W]<0&&own[c+W+1]<0){own[c]=own[c+1]=own[c+W]=own[c+W+1]=k;place(c+1,k+1);own[c]=own[c+1]=own[c+W]=own[c+W+1]=-1;}}}
string show(){ string s; for(int r=H-1;r>=0;r--){ for(int c=0;c<W;c++){int z=r*W+c; char ch; if(own[z]>=0) ch='A'+own[z]; else {int b=t[z]; ch=b==UC?'c':b==UD?'s':b==BE?'o':b>=BS?"RULD"[(b-BS)%4]:b==EMPTY?'.':b==GATE?'g':b==JUNC?'+':b==PH?(z==qc?'Q':'P'):b==UNL?'u':b==NODE?'.':b<SORT?">^<v"[b-CONV]:b<INV?"123"[b-SORT]:"456"[b-INV];} s+=ch;} s+='\n';}
  char q[99]; sprintf(q,"coal %d,%d %c  sand %d,%d %c  out",pc%W,pc/W,"ENWS"[pd],qc%W,qc/W,"ENWS"[qd]); s+=q; for(int c=0;c<N;c++)for(int d=0;d<4;d++) if(outs[c][d]){sprintf(q," %d,%d%c",c%W,c/W,"ENWS"[d]);s+=q;} for(int c=0;c<N;c++)for(int d=0;d<4;d++) if(__builtin_popcount(stores[c][d])>1){sprintf(q," MIX %d,%d %c:%d",c%W,c/W,"ENWS"[d],stores[c][d]);s+=q;} return s+"\n"; }
int LIM=99;
int main(int a,char**v){ W=atoi(v[1]);H=atoi(v[2]);K=atoi(v[3]);double sec=atof(v[4]);rng.seed(atoi(v[5]));hard=a>6&&atoi(v[6]);if(a>7)LIM=atoi(v[7]);N=W*H;
 for(int c=0;c<N;c++){own[c]=-1;int x=c%W,y=c/W;nx[c][0]=x+1<W?c+1:-1;nx[c][1]=y+1<H?c+W:-1;nx[c][2]=x?c-1:-1;nx[c][3]=y?c-W:-1;}
 place(0,0); fprintf(stderr,"%zu tilings\n",tils.size()); auto t0=chrono::steady_clock::now(); set<string> seen; int best=1e9; long it=0;
 auto R=[&](int n){return (int)(rng()%n);};
 while(chrono::duration<double>(chrono::steady_clock::now()-t0).count()<sec){
  auto&T=tils[R(tils.size())]; for(int c=0;c<N;c++)own[c]=T[c]; vector<int> fr; vector<pair<int,int>> ed; for(int c=0;c<N;c++) if(own[c]<0){fr.push_back(c);for(int d=0;d<4;d++) if(nx[c][d]<0) ed.push_back({c,d});} if(ed.size()<3) continue;
  for(int c=0;c<N;c++){t[c]=EMPTY;for(int d=0;d<4;d++)outs[c][d]=0;}
  auto rb=[&](){ if(hard&&R(9)==0) return R(2)?(int)UC:(int)UD; int r=R(hard?18:17); if(r>=14&&r<17) return r==14?(int)BE:BS+R(12); if(r<3) return (int)GATE; if(r<5) return (int)JUNC; if(r<9) return CONV+R(4); if(r<11) return SORT+R(3); if(r<13) return INV+R(3); if(r<14) return (int)EMPTY; return (int)UNL; };
  for(int c:fr) t[c]=rb();
  auto e=ed[R(ed.size())]; qc=e.first;qd=e.second;t[qc]=PH; do{e=ed[R(ed.size())];}while(e.first==qc); pc=e.first;pd=e.second; if(R(2)) t[pc]=PH;
  int E=evalu(); double T0=90; int steps=20000;
  for(int s=0;s<steps;s++,it++){ double Tm=T0*pow(0.04,(double)s/steps);
    int st[64]; bool so[64][4]; for(int c:fr){st[c]=t[c];for(int d=0;d<4;d++)so[c][d]=outs[c][d];} int a1=pc,a2=pd,a3=qc,a4=qd;
    int m=R(10);
    if(m<6&&R(6)==0){ int c=fr[R(fr.size())],w=R(12),z=c; for(int i=0;i<=w/4&&z>=0;i++) z=nx[z][w%4]; if(c==qc||c==pc||z<0||z==qc||z==pc||own[z]>=0) continue; t[c]=BS+w;t[z]=BE; }
    else if(m<6){ int c=fr[R(fr.size())]; if(c==qc) continue; if(c==pc&&R(3)==0) t[c]=PH; else t[c]=rb(); }
    else if(m<8){ auto x=ed[R(ed.size())]; if((x.first==pc&&x.second==pd)||(x.first==qc&&x.second==qd)) continue; outs[x.first][x.second]^=1; }
    else if(m<9){ auto x=ed[R(ed.size())]; if(x.first==qc||outs[x.first][x.second]) continue; bool ph=t[pc]==PH; t[pc]=rb(); pc=x.first;pd=x.second; if(ph) t[pc]=PH; else if(t[pc]==UNL||t[pc]==EMPTY||t[pc]>=BE) t[pc]=GATE; }
    else { auto x=ed[R(ed.size())]; if(x.first==pc||outs[x.first][x.second]) continue; t[qc]=rb(); qc=x.first;qd=x.second;t[qc]=PH; }
    int E2=evalu(); // a cell for the node
    int fe=0; for(int c:fr) fe+=t[c]==EMPTY; if(!fe) E2+=300;
    if(E2<=E||exp((E-E2)/Tm)*4294967296.0>rng()) E=E2; else { for(int c:fr){t[c]=st[c];for(int d=0;d<4;d++)outs[c][d]=so[c][d];} pc=a1;pd=a2;qc=a3;qd=a4; }
    if(E<best){best=E;fprintf(stderr,"best %d after %ld\n",best,it);} if(E<=LIM){ for(bool ch=true;ch;){ch=false; for(int c:fr) if(t[c]!=EMPTY&&c!=qc&&c!=pc){int o=t[c];t[c]=EMPTY; int e2=evalu(); if(e2<=E){E=e2;ch=true;} else {if(o!=GATE){t[c]=GATE;} if(o!=GATE&&(e2=evalu())<=E&&o>=SORT){E=e2;ch=true;} else t[c]=o;}} for(int c=0;c<N;c++)for(int d=0;d<4;d++) if(outs[c][d]){outs[c][d]=0; int e2=evalu(); if(e2<=E){E=e2;ch=true;} else outs[c][d]=1;}} evalu(); string k=show(); if(seen.insert(k).second){ printf("score %d\n%s\n",E,k.c_str()); fflush(stdout);} break; }
  } }
 fprintf(stderr,"best %d, %ld steps, %zu kept\n",best,it,seen.size()); }
