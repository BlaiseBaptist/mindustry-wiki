// Coal half of six() from the empty print. Archive search: for each coarse filling keep the state with the most lag, go on from there.
// lag: +6 a tick, -1 for each smelter that works. Coal may stop anyone while lag <= LC. usage: lag SEED SECONDS LC [show]
#include <bits/stdc++.h>
using namespace std; enum{A,B,C,D,E,F}; const int UN[2]={3,4},UG[2][4]={{A,D,E},{B,C,D,F}},FE[2]={A,B};
struct G{signed char x[6],p[6],q,k,ws;short ds;signed char turn,t[2],rk[2][4],ph;short lag;unsigned char ord[10];int from;};
int LC; mt19937 R; int rn(int n){return R()%n;}
struct Pol{int fr,extra,ordch;};
int dead; int srcmin[2][4]; // least y of the source by lag band
int tick(G&g,const Pol&P,bool rec){ int lost=0;
 g.ds+=6;int b=0;if(g.ds>=40){b=1;g.ds-=40;}else if(rn(100)<P.extra){b=1;g.ds=max(0,g.ds-20)*0;} int tot=g.ws+b,k=min(tot,10-g.k);g.k+=k;tot-=k;if(tot>=5){tot=5;g.ds=0;}g.ws=tot; g.lag+=6;
 if(rn(100)<P.ordch)swap(g.ord[rn(10)],g.ord[rn(10)]); int lack=0;
 for(int s=0;s<10;s++){int o=g.ord[s];if(o<6){if(g.x[o]<1){lack|=1<<o;continue;}if((P.fr>>o&1)&&g.lag<=LC+0)continue;g.lag--;if(g.p[o]==39){g.p[o]=0;g.x[o]-=1;}else g.p[o]++;}
  else if(o==6){if(g.q)for(int j=0;j<2;j++){int i=(g.turn+j)%2;if(g.x[FE[i]]<10){g.x[FE[i]]++;g.q--;g.turn=(i+1)%2;break;}}}
  else if(o==7){if(g.ph&&g.k&&g.q<10){g.k--;g.q++;}g.ph^=1;}
  else{int u=o-8,n=UN[u];g.t[u]=min(g.t[u]+11,71);if(g.t[u]>=60){int to=-1,f=-1;for(int j=0;j<n;j++){int v=g.x[UG[u][j]];if(g.rk[u][j]<100)g.rk[u][j]++;if(v<10&&(to<0||v<g.x[UG[u][to]]||(v==g.x[UG[u][to]]&&g.rk[u][j]>g.rk[u][to])))to=j;if(v>0&&(f<0||v>g.x[UG[u][f]]||(v==g.x[UG[u][f]]&&g.rk[u][j]<g.rk[u][f])))f=j;}
   if(to>=0&&f>=0&&g.x[UG[u][to]]<g.x[UG[u][f]]){int a=UG[u][to],c=UG[u][f];g.x[a]++;g.x[c]--;g.rk[u][to]=g.rk[u][f]=0;g.t[u]-=60;}else g.t[u]=60;}}}
 return lack;}
int main(int n,char**v){R.seed(atoi(v[1]));double S=atof(v[2]);LC=atoi(v[3]);auto T0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-T0).count();};
 G z;memset(&z,0,sizeof z);z.lag=0;for(int i=0;i<10;i++)z.ord[i]=i; for(int u=0;u<2;u++)for(int j=0;j<4;j++)z.rk[u][j]=j; unordered_map<unsigned long long,int> ix;vector<G> ar;
 auto key=[&](const G&g){unsigned long long h=0;for(int i=0;i<6;i++)h=h*6+(g.x[i]<3?g.x[i]:3+(g.x[i]-3)/4);h=h*4+min(3,g.q/3);h=h*4+min(3,(g.k+g.ws)/4);return h;};
 auto put=[&](const G&g){auto h=key(g);auto it=ix.find(h);if(it==ix.end()){ix[h]=ar.size();ar.push_back(g);}else if(g.lag>ar[it->second].lag)ar[it->second]=g;}; put(z);
 int best=0,bl[6]={},bp[2]={};G bg=z;long steps=0; int loF[12],loD[12];fill(loF,loF+12,999);fill(loD,loD+12,999);
 while(el()<S){ int c=rn(ar.size());for(int j=0;j<(int)rn(12);j++){int d=rn(ar.size());if(ar[d].lag>ar[c].lag)c=d;} G g=ar[c]; Pol P;P.fr=rn(3)?0:rn(64);P.extra=rn(3)?0:rn(60);P.ordch=rn(3)?10:60; if(rn(3)==0){shuffle(g.ord,g.ord+10,R);for(int i=0;i<2;i++)shuffle(g.rk[i],g.rk[i]+UN[i],R);}
  int len=5+rn(80);for(int t=0;t<len;t++){if(rn(15)==0)P.fr=rn(3)?0:rn(64);G h=g;int la=tick(g,P,true);steps++;if(la)for(int i=0;i<6;i++)if(la>>i&1)bl[i]=max(bl[i],(int)g.lag);if(g.lag>best){best=g.lag;bg=g;}
   int bd=g.lag/100;if(bd<12&&bd>=0){ if(g.x[A]<3||g.x[E]<3)loD[bd]=min(loD[bd],40*g.x[D]-g.p[D]);if(g.x[C]<3)loF[bd]=min(loF[bd],40*g.x[F]-g.p[F]);}
   put(g);}}
 printf("LC %d seed %s: most lag %d (%.0fM ticks, %zu cells); most lag at a wait A..F %d %d %d %d %d %d | at best: %d %d %d %d %d %d Q%d K%d+%d\n",LC,v[1],best,steps/1e6,ar.size(),bl[0],bl[1],bl[2],bl[3],bl[4],bl[5],bg.x[0],bg.x[1],bg.x[2],bg.x[3],bg.x[4],bg.x[5],bg.q,bg.k,bg.ws);
 printf("  least D when A or B < 4, by lag/100:");for(int i=3;i<12;i++)printf(" %d",loD[i]);printf("\n  least F when C < 4:");for(int i=3;i<12;i++)printf(" %d",loF[i]);puts("");}
