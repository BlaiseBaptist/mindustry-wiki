// coal half alone: smelters may freeze at will (no sand). what: 0 total waits, 1 last tick group1 lacks giver>=3 at a step/stall, 2 same group2, 3 last wait, 4 number of poor ticks g1, 5 g2
#include <bits/stdc++.h>
using namespace std; enum{A,B,C,D,E,F}; const int L=300; const int UN[2]={3,4}; const int UG[2][4]={{A,D,E},{B,C,D,F}};
struct G{int x[6],r[6],p,lk,turn,t[2],rank[2][4],ord[10],lev,ph; double l; unsigned char arr[L]; unsigned char fr[L];};
int HC,W,GV; bool show=false; int cnt[6];
int run(const G&g0){G g=g0;double debt=0;fill(cnt,cnt+6,0);
 for(int t=0;t<L;t++){int P=40*(g.p+g.lk+g.lev);for(int i=0;i<6;i++)P+=40*g.x[i]+g.r[i]-39; if(P<HC)break;
  double rate=g.l/40;bool must=debt+rate>=1;int b=(must&&g.lev<5)||g.arr[t];debt=max(debt+rate-b,0.0);int tot=g.lev+b,k=min(tot,10-g.lk);g.lk+=k;g.lev=min(tot-k,5);
  int z=0,poor[2]={0,0};
  for(int q=0;q<10;q++){int o=g.ord[q]; if(o<6){ if(g.x[o]>=1){ if(!(g.fr[t]>>o&1)){ if(g.r[o])g.r[o]--; else{g.r[o]=39;g.x[o]--;} } } else z++; }
   else if(o==6){ if(g.p)for(int j=0;j<2;j++){int i=(g.turn+j)%2; if(g.x[i]<10){g.x[i]++;g.p--;g.turn=(i+1)%2;break;}} }
   else if(o==7){ if((t+g.ph)%2&&g.lk&&g.p<10){g.lk--;g.p++;} }
   else{int u=o-8,n=UN[u];g.t[u]+=11; if(g.t[u]>=60){int to=-1,f=-1,mx=0,mn=99;for(int j=0;j<n;j++){int v=g.x[UG[u][j]];mx=max(mx,v);mn=min(mn,v);g.rank[u][j]++; if(v<10&&(to<0||v<g.x[UG[u][to]]||(v==g.x[UG[u][to]]&&g.rank[u][j]>g.rank[u][to])))to=j; if(v>0&&(f<0||v>g.x[UG[u][f]]||(v==g.x[UG[u][f]]&&g.rank[u][j]<g.rank[u][f])))f=j;}
      if(mn<=1&&mx<GV)poor[u]=1;
      if(to>=0&&f>=0&&g.x[UG[u][to]]<g.x[UG[u][f]]){g.x[UG[u][to]]++;g.x[UG[u][f]]--;g.rank[u][to]=g.rank[u][f]=0;g.t[u]-=60;}else g.t[u]=60;}}}
  cnt[0]+=z; if(z)cnt[3]=t+1; for(int u=0;u<2;u++)if(poor[u]){cnt[1+u]=t+1;cnt[4+u]++;}
  if(show&&t<70){printf("t%d z%d poor %d%d | A%d B%d C%d D%d E%d F%d P%d L%d +%d | t %d %d\n",t,z,poor[0],poor[1],g.x[0],g.x[1],g.x[2],g.x[3],g.x[4],g.x[5],g.p,g.lk,g.lev,g.t[0],g.t[1]);}
 } return cnt[W];}
int main(int n,char**v){mt19937 rng(atoi(v[1]));double secs=atof(v[2]);HC=atoi(v[3]);W=atoi(v[4]);GV=atoi(v[5]);auto R=[&](int n){return(int)(rng()%n);};auto t0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};int best=-1;G bg;
 while(el()<secs){G g;for(int i=0;i<6;i++){g.x[i]=R(11);g.r[i]=R(40);}g.p=R(11);g.lk=R(11);g.lev=R(6);g.turn=R(2);g.ph=R(2);for(int u=0;u<2;u++){g.t[u]=R(61);for(int j=0;j<4;j++)g.rank[u][j]=j;}for(int i=0;i<10;i++)g.ord[i]=i;shuffle(g.ord,g.ord+10,rng);g.l=R(2)?6:R(7);for(int i=0;i<L;i++){g.arr[i]=0;g.fr[i]=0;}
  int c=run(g);const int S=40000;for(int s=0;s<S&&el()<secs;s++){double T=6*pow(0.03,(double)s/S);G h=g;int k=1+R(3);while(k--)switch(R(11)){case 0:case 1:case 2:h.x[R(6)]=R(2)?R(3):R(11);break;case 3:h.r[R(6)]=R(40);break;case 4:if(R(2))h.p=R(11);else h.lk=R(11);break;case 5:h.t[R(2)]=R(61);break;case 6:{int u=R(2);swap(h.rank[u][R(UN[u])],h.rank[u][R(UN[u])]);}break;case 7:swap(h.ord[R(10)],h.ord[R(10)]);break;case 8:{int a=R(L),b=R(20),x=R(2);for(int i=a;i<L&&i<a+b;i++)h.arr[i]=x;}break;case 9:{int a=R(R(2)?60:L),b=R(40),i=R(6),x=R(2);for(int j=a;j<L&&j<a+b;j++)h.fr[j]=(h.fr[j]&~(1<<i))|(x<<i);}break;case 10:if(R(2))h.lev=R(6);else{h.turn=R(2);h.ph=R(2);h.l=R(2)?6:R(601)/100.;}break;}
   int d=run(h);if(d>=c||exp((d-c)/T)*4294967296.0>rng()){g=h;c=d;if(c>best){best=c;bg=g;}}}}
 show=n>6;run(bg);printf("HC %d what %d giver %d: %d\n",HC,W,GV,best);}
