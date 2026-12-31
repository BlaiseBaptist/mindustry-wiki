// a, d with merged phases G(u,t,g) where g depends on (fP,p,bo,fO). Table of lower bounds per class (na==10, nd==10), then the backward closure of "a source below 7 at U's turn" inside it.
#include <bits/stdc++.h>
using namespace std;
#define CAPP 3
inline int gg(int fP,int p,int bo,int fO,int dead=0){int ph=fO?(bo?10:0):(bo?(dead?0:20):10);
#if GM==0
  return ((fP*4+p)*2+bo)*2+fO;
#elif GM==1
  return min(20*p+ph,fP?20:40)/10*2+fP;
#elif GM==3
  if(!fP&&p==0&&ph==20)return 14;return min(20*p+ph,fP?20:40)/10*2+fP;
#elif GM==4
  if(!fP&&p==0)return 13+2*(ph/10);return min(20*p+ph,fP?20:40)/10*2+fP;
#elif GM==6
  return min(20*p+ph,fP?30:50)/10*2+fP;
#elif GM==7
  return min(20*p+ph,fP?40:60)/10*2+fP;
#elif GM==8
  return min(20*p+ph,fP?50:60)/10*2+fP;
#elif GM==9
  return min(20*p+ph,60)/10*2+fP;
#elif GM==5
  if(p==0||(p==1&&!fP))return ((fP*2+p)*2+bo)*2+fO;return 10+min(20*p+ph,fP?20:60)/10*2+fP;
#else
  return min(20*p+ph,fP?20:30)/10*2+fP;
#endif
}
const int NG=32,Z=6*3*NG,NW=NDIR;int WT[5][2]={{1,0},{0,1},{1,1},{2,1},{1,2}};
struct M{int fP,p,bo,fO,dead;};vector<M> mem[NG];
int b[Z*4][NW],nb[Z*4][NW];bool used[Z];
inline int id(int u,int t,int fP,int p,int bo,int fO,int dead=0){return (u*3+t)*NG+gg(fP,p,bo,fO,dead);}
template<class F> inline void succ(int u,int t,const M&m,int na,int nd,int a,int d,F Q){int fP=m.fP,p=m.p,bo=m.bo,fO=m.fO,D=m.dead;
  if(fP&&fO&&u){int a2=a-1,d2=d-1,n2=na,m2=nd;if(a2<20*na-40)n2-=2;if(d2<20*nd-40)m2-=2;Q(id(u-1,t,0,p,bo,0),a2,d2,n2,m2);if(D)Q(id(u-1,t,0,p,bo,0,1),a2,d2,n2,m2);}
  if(a==20*na-40)Q(id(u,t,fP,p,bo,fO,D),a,d,na-2,nd);if(d==20*nd-40)Q(id(u,t,fP,p,bo,fO,D),a,d,na,nd-2);
  if(!fO&&D)Q(id(u,t,fP,p,1-bo,1,1),a,d,na,nd);
  else if(!fO){if(p<CAPP){if(bo){Q(id(u,t,fP,p+1,0,1),a,d,na,nd);if(p==1)Q(id(u,t,fP,2,0,1,1),a,d,na,nd);}else Q(id(u,t,fP,p,1,1),a,d,na,nd);}else Q(id(u,t,fP,CAPP,1-bo,1),a,d,na,nd);}
  if(!fP&&p==0)Q(id(u,t,1,0,bo,fO),a,d,na,nd);
  if(!fP&&p)for(int l=0;l<2;l++){bool room[3]={nd<10,na<10,(bool)l};int g=-1;for(int j=0;j<3;j++)if(room[(t+j)%3]){g=(t+j)%3;break;}
    if(g<0)Q(id(u,t,1,p,bo,fO,D),a,d,na,nd);else if(!D)for(int q=p-1;q<=(p==CAPP?CAPP:p-1);q++){Q(id(u,(g+1)%3,1,q,bo,fO),a+20*(g==1),d+20*(g==0),na+(g==1),nd+(g==0));if(q==2)Q(id(u,(g+1)%3,1,2,bo,fO,1),a+20*(g==1),d+20*(g==0),na+(g==1),nd+(g==0));}}
  if(u==0){Q(id(1,t,fP,p,bo,fO,D),a,d,na,nd);int U=id(5,t,fP,p,bo,fO,D);Q(U,a,d,na,nd);
    if(na>=nd)Q(U,a-20,d,na-1,nd);if(nd>=na)Q(U,a,d-20,na,nd-1);if(na>nd)Q(U,a-20,d+20,na-1,nd+1);if(nd>na)Q(U,a+20,d-20,na+1,nd-1);}
}
inline int C(int na,int nd){return (na==10)*2+(nd==10);}
vector<uint8_t> bad;inline size_t ix(int z,int na,int nd,int a,int d){return ((((size_t)z*8+na-3)*8+nd-3)*41+(20*na-a))*41+(20*nd-d);}
int main(){
  for(int i=0;i<32;i++){M m{i/16,i/4%4,i/2%2,i%2,0};int g=gg(m.fP,m.p,m.bo,m.fO);mem[g].push_back(m);if(m.p==2){m.dead=1;mem[gg(m.fP,2,m.bo,m.fO,1)].push_back(m);}}
  for(int z=0;z<Z*4;z++)for(int w=0;w<NW;w++)b[z][w]=nb[z][w]=1e9;
  auto put=[&](int z,int a,int d,int na,int nd){if(na<2||nd<2)return;int r=z*4+C(na,nd);for(int w=0;w<NW;w++){int v=WT[w][0]*a+WT[w][1]*d;if(v<nb[r][w])nb[r][w]=v;}};
  vector<uint8_t> entG(Z,0);
  for(int u=0;u<6;u++)for(int t=0;t<3;t++)for(int g=0;g<NG;g++)for(auto&m:mem[g])if(m.p==3){entG[(u*3+t)*NG+g]=1;for(int A=9;A<=10;A++)for(int D=9;D<=10;D++)if(A+D>=LO)for(int x=0;x<=40;x+=40)for(int y=0;y<=40;y+=40)put((u*3+t)*NG+g,20*A-x,20*D-y,A,D);}
  auto in=[&](int z,int na,int nd,int a,int d){int*r=b[z*4+C(na,nd)];for(int w=0;w<NW;w++)if(WT[w][0]*a+WT[w][1]*d<r[w])return false;return true;};
  vector<uint8_t> dirty(Z);int it=0;
  for(;;it++){bool ch=0;for(int z=0;z<Z;z++){dirty[z]=0;for(int c=0;c<4;c++)for(int w=0;w<NW;w++)if(nb[z*4+c][w]<b[z*4+c][w]){b[z*4+c][w]=nb[z*4+c][w];dirty[z]=1;ch=1;}}
    if(!ch)break;
    for(int z=0;z<Z;z++)if(dirty[z]){int u=z/NG/3,t=z/NG%3;for(int na=2;na<=10;na++)for(int nd=2;nd<=10;nd++)for(int a=max(b[z*4+C(na,nd)][0],20*na-40);a<=20*na;a++)for(int d=max(b[z*4+C(na,nd)][1],20*nd-40);d<=20*nd;d++)if(in(z,na,nd,a,d)){if(a<41||d<41){printf("falls\n");return 0;}for(auto&m:mem[z%NG])succ(u,t,m,na,nd,a,d,put);}}}
  int rows=0;set<array<int,3>> R;int mn=99,ms=999;for(int z=0;z<Z*4;z++)if(b[z][0]<1e8){rows++;R.insert({b[z][0],b[z][1],b[z][2]});}
  for(int z=0;z<3*NG;z++)for(int na=3;na<=10;na++)for(int nd=3;nd<=10;nd++)for(int a=20*na-40;a<=20*na;a++)for(int d=20*nd-40;d<=20*nd;d++)if(in(z,na,nd,a,d)){mn=min({mn,na,nd});ms=min(ms,a+d);}
  int ma=999,md=999,mm=999;for(int z=0;z<Z*4;z++)if(b[z][0]<1e8){ma=min(ma,b[z][0]);md=min(md,b[z][1]);mm=min(mm,b[z][2]);}printf("floor %d %d %d; ",ma,md,mm);printf("GM%d: table %d rounds, %d rows; at U's turn least %d items, sum %d\n",GM,it,rows,mn,ms);
  bad.assign((size_t)Z*64*41*41,0);long tot=0;int round=0;
  for(;;round++){long add=0;
    #pragma omp parallel for reduction(+:add) schedule(dynamic,4)
    for(int z=Z-1;z>=0;z--){if(mem[z%NG].empty())continue;int u=z/NG/3,t=z/NG%3;
      for(int na=3;na<=10;na++)for(int nd=3;nd<=10;nd++)for(int a=20*na-40;a<=20*na;a++)for(int d=20*nd-40;d<=20*nd;d++){if(!in(z,na,nd,a,d))continue;auto&B=bad[ix(z,na,nd,a,d)];if(B)continue;bool r=u==0&&(na<7||nd<7);
        auto Q=[&](int z2,int a2,int d2,int n2,int m2){if(n2<3||m2<3){r=1;return;}if(bad[ix(z2,n2,m2,a2,d2)])r=1;};
        for(auto&m:mem[z%NG])succ(u,t,m,na,nd,a,d,Q);
        if(a<20*na)Q(z,a+1,d,na,nd);if(d<20*nd)Q(z,a,d+1,na,nd);
        if(r){B=1;add++;}}}
    tot+=add;if(!add||tot>5000000)break;}
  long ent=0,box=0;set<int>ph;FILE*f=fopen("bad2.txt","w");
  for(int z=0;z<Z;z++)for(int na=3;na<=10;na++)for(int nd=3;nd<=10;nd++){int lo=999,hi=0,la=999,ha=0;long n=0;for(int a=20*na-40;a<=20*na;a++)for(int d=20*nd-40;d<=20*nd;d++)if(bad[ix(z,na,nd,a,d)]){n++;ph.insert(z);lo=min(lo,d);hi=max(hi,d);la=min(la,a);ha=max(ha,a);if(na+nd>=LO&&entG[z]){ent++;if(ent%40==1)printf("  entry u%d t%d g%d fP%d %d,%d a%d d%d\n",z/NG/3,z/NG%3,z%NG/2,z%2,na,nd,a,d);}}
    if(n){box++;fprintf(f,"u%d t%d v%d fP%d | %d %d | a %d..%d d %d..%d | %ld\n",z/NG/3,z/NG%3,z%NG/2,z%2,na,nd,la,ha,lo,hi,n);}}
  printf("bad %ld after %d rounds, entries %ld, phases %zu, item pairs %ld\n",tot,round,ent,ph.size(),box);
}
