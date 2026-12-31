// sand half alone, smelters may freeze at will (no coal). what: 0 total cost, 1 last tick with cost, 2.. per smelter total charge
#include <bits/stdc++.h>
using namespace std; enum{A,B,C,D,E,F}; const int L=400; const int UN[2]={3,2}; const int UG[2][3]={{A,B,D},{C,F}}; const int FE[3]={D,E,F};
struct G{int x[6],r[6],p,lk,turn,t[2],rank[2][3],ord[10],lev,ph; double l; unsigned char arr[L]; unsigned char fr[L];};
int HS,W; bool NF=false,show=false; double cnt[10];
double run(const G&g0){G g=g0;double debt=0;fill(cnt,cnt+10,0);
 for(int t=0;t<L;t++){double P=20*(g.p+g.lk+g.lev+debt);for(int i=0;i<6;i++)P+=20*g.x[i]+g.r[i]-39; if(P<HS)break;
  double rate=g.l/20;bool must=debt+rate>=1;int b=(must&&g.lev<5)||g.arr[t];debt=max(debt+rate-b,0.0);int tot=g.lev+b,k=min(tot,10-g.lk);g.lk+=k;g.lev=min(tot-k,5);
  int z=0;string zz;
  for(int q=0;q<10;q++){int o=g.ord[q]; if(o<6){ if(g.x[o]>=2){ if(NF||!(g.fr[t]>>o&1)){ if(g.r[o])g.r[o]--; else{g.r[o]=39;g.x[o]-=2;} } } else {z++;zz+=char('A'+o);cnt[2+o]++;} }
   else if(o==6){ if(g.p)for(int j=0;j<3;j++){int i=(g.turn+j)%3; if(g.x[FE[i]]<10){g.x[FE[i]]++;g.p--;g.turn=(i+1)%3;break;}} }
   else if(o==7){ if((t+g.ph)%2&&g.lk&&g.p<10){g.lk--;g.p++;} }
   else{int u=o-8,n=UN[u];g.t[u]+=11; if(g.t[u]>=60){int to=-1,f=-1;for(int j=0;j<n;j++){int v=g.x[UG[u][j]];g.rank[u][j]++; if(v<10&&(to<0||v<g.x[UG[u][to]]||(v==g.x[UG[u][to]]&&g.rank[u][j]>g.rank[u][to])))to=j; if(v>0&&(f<0||v>g.x[UG[u][f]]||(v==g.x[UG[u][f]]&&g.rank[u][j]<g.rank[u][f])))f=j;}
      if(to>=0&&f>=0&&g.x[UG[u][to]]<g.x[UG[u][f]]){g.x[UG[u][to]]++;g.x[UG[u][f]]--;g.rank[u][to]=g.rank[u][f]=0;g.t[u]-=60;}else g.t[u]=60;}}}
  double c=max(0.0,z-(6-g.l)); cnt[0]+=c; if(c>0)cnt[1]=t+1;
  if(show&&t<130&&t%2==0){printf("t%d %-4s P%4.0f | A%d B%d C%d D%d E%d F%d Q%d L%d +%d | t %d %d r %d %d %d %d %d %d\n",t,zz.c_str(),P,g.x[0],g.x[1],g.x[2],g.x[3],g.x[4],g.x[5],g.p,g.lk,g.lev,g.t[0],g.t[1],g.r[0],g.r[1],g.r[2],g.r[3],g.r[4],g.r[5]);}
 } return cnt[W];}
int main(int n,char**v){mt19937 rng(atoi(v[1]));double secs=atof(v[2]);HS=atoi(v[3]);W=atoi(v[4]);NF=v[5][0]=='n';auto R=[&](int n){return(int)(rng()%n);};auto t0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};double best=-1;G bg;
 while(el()<secs){G g;for(int i=0;i<6;i++){g.x[i]=R(11);g.r[i]=R(40);}g.p=R(11);g.lk=R(11);g.lev=R(6);g.turn=R(3);g.ph=R(2);for(int u=0;u<2;u++){g.t[u]=R(61);for(int j=0;j<3;j++)g.rank[u][j]=j;}for(int i=0;i<10;i++)g.ord[i]=i;shuffle(g.ord,g.ord+10,rng);g.l=R(2)?6:R(7);for(int i=0;i<L;i++){g.arr[i]=0;g.fr[i]=0;}
  double c=run(g);const int S=40000;for(int s=0;s<S&&el()<secs;s++){double T=8*pow(0.03,(double)s/S);G h=g;int k=1+R(3);while(k--)switch(R(11)){case 0:case 1:case 2:h.x[R(6)]=R(2)?R(4):R(11);break;case 3:h.r[R(6)]=R(40);break;case 4:if(R(2))h.p=R(11);else h.lk=R(11);break;case 5:h.t[R(2)]=R(61);break;case 6:{int u=R(2);swap(h.rank[u][R(UN[u])],h.rank[u][R(UN[u])]);}break;case 7:swap(h.ord[R(10)],h.ord[R(10)]);break;case 8:{int a=R(L),b=R(20),x=R(2);for(int i=a;i<L&&i<a+b;i++)h.arr[i]=x;}break;case 9:{int a=R(R(2)?100:L),b=R(40),i=R(6),x=R(2);for(int j=a;j<L&&j<a+b;j++)h.fr[j]=(h.fr[j]&~(1<<i))|(x<<i);}break;case 10:if(R(2))h.lev=R(6);else{h.turn=R(3);h.ph=R(2);h.l=R(2)?6:R(601)/100.;}break;}
   double d=run(h);if(d>=c||exp((d-c)/T)*4294967296.0>rng()){g=h;c=d;if(c>best){best=c;bg=g;}}}}
 show=n>6;run(bg);printf("HS %d what %d %s: %.1f  l %.2f per smelter %g %g %g %g %g %g last %g\n",HS,W,NF?"nofreeze":"freeze",best,bg.l,cnt[2],cnt[3],cnt[4],cnt[5],cnt[6],cnt[7],cnt[1]);}
