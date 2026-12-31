// b, e behind Q and L, with H = max(0, a+d+c+f+g - 900): the stock line gives b + e + 20 (L+Q) >= X0 - H/2 whenever L < LCC-1 and Q < 2.
// Bad only if a source has fewer than 7 items while H = 0 (else c and g hold more than 100 each).
#include <cstdio>
#include <algorithm>
using namespace std;
const int NW=NDIR; int WT[12][3]={{1,0,0},{0,1,0},{1,1,0},{2,0,1},{0,2,1},{2,2,1},{0,0,1},{1,0,1},{0,1,1},{1,1,1},{4,0,1},{0,4,1}};
const int QC=3,LC=LCC,Z=6*QC*LC*2*2*2; int b[Z][12],nb[Z][12]; bool in[Z],nin[Z],dirty[Z];
inline int id(int u,int q,int l,int fQ,int bl,int fL){return ((((u*QC+q)*LC+l)*2+fQ)*2+bl)*2+fL;}
inline void put(int z,int a,int d,int h){h=max(0,min(100,h));nin[z]=1;for(int w=0;w<NW;w++){int v=WT[w][0]*a+WT[w][1]*d+WT[w][2]*h;if(v<nb[z][w])nb[z][w]=v;}}
int main(){
  for(int z=0;z<Z;z++)for(int w=0;w<12;w++)b[z][w]=nb[z][w]=1e9;
  for(int u=0;u<6;u++)for(int f=0;f<8;f++){int z=id(u,2,LC-1,f&1,f/2&1,f/4);put(z,159,159,0);if(u>=4){put(z,139,159,0);put(z,159,139,0);}}
  int it=0,m1=999,m2=99,mb=999,ms=999;
  for(;;){
    bool ch=0;for(int z=0;z<Z;z++){dirty[z]=0;if(nin[z]&&!in[z]){in[z]=1;dirty[z]=1;}for(int w=0;w<NW;w++)if(nb[z][w]<b[z][w]){b[z][w]=nb[z][w];dirty[z]=1;}ch|=dirty[z];}
    if(!ch||it++>3000)break;
    for(int z=0;z<Z;z++)if(dirty[z]){
      int fL=z%2,bl=z/2%2,fQ=z/4%2,l=z/8%LC,q=z/8/LC%QC,u=z/8/LC/QC;
      for(int a=b[z][0];a<=200;a++)for(int d=b[z][1];d<=200;d++){
        int h=0;for(int w=2;w<NW;w++){int r=b[z][w]-WT[w][0]*a-WT[w][1]*d;if(r>0){if(!WT[w][2]){h=999;break;}h=max(h,(r+WT[w][2]-1)/WT[w][2]);}}
        if(l<LC-1&&q<2)h=max(h,2*(X0-a-d-20*q-20*l)); if(h>100)continue;
        if(fQ&&fL&&u)put(id(u-1,q,l,0,bl,0),a-1,d-1,h-5);
        put(id(u,q,min(LC-1,l+1),fQ,bl,fL),a,d,h);
        if(!fL){if(bl&&l){for(int k=l-1;k<=(l==LC-1?l:l-1);k++)put(id(u,min(2,q+1),k,fQ,0,1),a,d,h);if(q==2)put(id(u,q,l,fQ,0,1),a,d,h);}else put(id(u,q,l,fQ,1-bl,1),a,d,h);}
        int a0=(a+19)/20,a1=min(10,(a+40)/20),d0=(d+19)/20,d1=min(10,(d+40)/20);
        for(int na=a0;na<=a1;na++)for(int nd=d0;nd<=d1;nd++){
          if(!fQ){if(q==0||(nd==10&&na==10))put(id(u,q,l,1,bl,fL),a,d,h);else for(int k=q-1;k<=(q==2?2:q-1);k++){if(nd<10)put(id(u,k,l,1,bl,fL),a,d+20,h);else put(id(u,k,l,1,bl,fL),a+20,d,h);}}
          if(u==0){ms=min(ms,max(na,nd));if(h==0){m1=min(m1,min(na,nd));mb=min(mb,min(a,d));}m2=min(m2,min(na,nd));
            put(id(1,q,l,fQ,bl,fL),a,d,h);int U=id(5,q,l,fQ,bl,fL);put(U,a,d,h);
            int up=h?h+20:0;
            if(na>=nd)put(U,a-20,d,up);if(nd>=na)put(U,a,d-20,up);if(na>nd)put(U,a-20,d+20,h);if(nd>na)put(U,a+20,d-20,h);
            if(na<=nd&&na<10)put(U,a+20,d,h-20);if(nd<=na&&nd<10)put(U,a,d+20,h-20);}
        }}
      if(b[z][0]<30||b[z][1]<30){printf("X0 %d fails at step %d\n",X0,it);return 0;}
    }}
  if(FILE*o=fopen("be_table.txt","w")){for(int z=0;z<Z;z++)if(in[z]){fprintf(o,"%d",z);for(int w=0;w<NW;w++)fprintf(o," %d",b[z][w]);fputs("\n",o);}fclose(o);}
  int f1=999,f2=999,f3=999;for(int z=0;z<Z;z++)if(in[z]){f1=min(f1,b[z][0]);f2=min(f2,b[z][1]);f3=min(f3,b[z][2]);}printf("floor %d %d %d; ",f1,f2,f3);int cnt=0;for(int z=0;z<Z;z++)cnt+=in[z];
  printf("X0 %d dirs %d: %d steps, %d phases; with H=0: least %d items, %d steps; any H: least %d items, fullest at least %d\n",X0,NW,it,cnt,m1,mb,m2,ms);
}
