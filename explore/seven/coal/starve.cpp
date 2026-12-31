// a, d, f get coal from U alone (c always has some): the most lag that can be gained until the last lack of coal. All others stall. y in 0..M, k = U's clock.
// -1: no lack can follow. Longest path by sweeps over sorted (y0<=y1<=y2).
#include <bits/stdc++.h>
using namespace std;int M=120;int main(int ac,char**av){int NM=ac>1?atoi(av[1]):3;int lam=ac>2?atoi(av[2]):7;int early=ac>3?atoi(av[3]):1;M=NM==1?160:120;int D=M+1;vector<int16_t> V((size_t)D*D*D*11,-1);auto id=[&](int a,int b,int c,int k){return (((size_t)a*D+b)*D+c)*11+k;};
  auto get=[&](int a,int b,int c,int k)->int{if(NM<3)c=M;if(NM<2)b=M;if(a>b)swap(a,b);if(b>c)swap(b,c);if(a>b)swap(a,b);return V[id(a,b,c,k)];};auto n=[](int y){return (y+39)/40;};
  int base=lam; // per tick: lam - number of members that work; others stall
  for(int it=0;it<3000;it++){long ch=0;
    #pragma omp parallel for schedule(dynamic,1) reduction(+:ch)
    for(int a=0;a<=M;a++)for(int b=(NM<2?M:a);b<=M;b++)for(int c=(NM<3?M:b);c<=M;c++)for(int k=0;k<11;k++){int best=V[id(a,b,c,k)];int o=best;int y[3]={a,b,c};
      // U: at k==0 it must move, else it may move early (rest ignored) ; then the tick
      vector<array<int,4>> s;if(k>0)s.push_back({a,b,c,k-1});if(k==0||(early&&k<=6)){int lo=n(a);for(int i=0;i<NM;i++)if(n(y[i])==lo&&y[i]+40<=M+39){int z[3]={a,b,c};z[i]=min(M,z[i]+40);s.push_back({z[0],z[1],z[2],10});}if(lo>=3)s.push_back({a,b,c,10});}
      for(auto&q:s)for(int st=0;st<(1<<NM);st++){int z[3]={q[0],q[1],q[2]},g=base;bool lack=false;for(int i=0;i<NM;i++){if(z[i]==0){lack=true;continue;}if(st>>i&1)continue;z[i]--;g--;}
        int v=get(z[0],z[1],z[2],q[3]);if(v>=0)best=max(best,g+v);if(lack)best=max(best,g);}
      best=min(best,3000);if(best>o){V[id(a,b,c,k)]=best;ch++;}}
    if(it%40==0||!ch){fprintf(stderr,"%d:%ld ",it,ch);}if(!ch)break;}

  // entries: U's turn at k = 0 with c among the lowest (served), or c = lowest = highest, or a source that isn't c. base line: lag <= K4 + W4 (a+d+f+c+ds), lag <= LS, lag <= S
  double W4=atof(getenv("W4")),K4=atof(getenv("K4")),LS=atof(getenv("LS"));double worst=0;int ws[5]={0};
  for(int a=0;a<=M+40;a++)for(int b=a;b<=M+40;b++)for(int c=b;c<=M+40;c++){int y[3]={a,b,c};int lo=n(a),hi=n(c);
    for(int nc=0;nc<=10;nc++){int cy=40*nc;if(nc==0)cy=0;double lag=min({LS,K4+W4*(a+b+c+cy+39)});int l=min(lo,nc),h=max(hi,nc);
      auto tr=[&](int*z){int p=min(z[0],M),q=min(z[1],M),r=min(z[2],M);int v=get(p,q,r,10);if(v>=0&&lag+v>worst){worst=lag+v;ws[0]=a;ws[1]=b;ws[2]=c;ws[3]=cy;ws[4]=v;}};
      if(l==h){tr(y);continue;}
      for(int s=0;s<4;s++){int ns=s<3?n(y[s]):nc;if(ns!=h)continue;for(int t=0;t<4;t++){int nt=t<3?n(y[t]):nc;if(nt!=l)continue;if(s==3&&t<3)continue;int z[3]={a,b,c};if(s<3)z[s]=max(0,z[s]-40);if(t<3)z[t]+=40;tr(z);}}}}
  printf("lam %d: V(1,1,1)=%d; worst entry %.0f at y %d %d %d c %d, V %d\n",lam,get(1,1,1,10),worst,ws[0],ws[1],ws[2],ws[3],ws[4]);}
