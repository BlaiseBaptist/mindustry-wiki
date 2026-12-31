// Random runs of the 40-tile print two() with everything left open that luck, order and timing decide: update order anew
// each tick, any neighbour with room in the round of P, ties of the unloaders at random, uneven supply per inlet.
// Measures, for each ore, the stock (in steps, begun crafts counted) at a loss of guaranteed items and at a stall.
// g++ -O2 -o two two.cpp; ./two SEED SECONDS [warm-up ticks]
#include <bits/stdc++.h>
using namespace std; enum{A,B,C,D,E,F,G}; typedef long long ll;
int main(int ac,char**av){ mt19937_64 R(atoi(av[1])); double sec=atof(av[2]); int warm=ac>3?atoi(av[3]):2000; auto t0=chrono::steady_clock::now();
 auto rnd=[&](int n){return int(R()%n);}; auto coin=[&](double p){return (R()%1000000)<p*1000000;};
 int U[2][4]={{A,C,D,F},{B,C,E,G}}; const char*N="ABCDEFG"; ll ticks=0; int worst=0; int lowT[2]={1<<30,1<<30},hiT[2][7]; int lowX[2]={1<<30,1<<30}; for(auto&x:hiT)for(int&y:x)y=-(1<<30); int most_after=0,most_loss=0; vector<int> ref_state,ls[2];
 while(chrono::duration<double>(chrono::steady_clock::now()-t0).count()<sec){
  int n[2][7]={},r[7]; for(int&x:r)x=39; int p=0,l=0,q=0,x=0; int full=coin(.5)?10:0; for(auto&v:n)for(int&y:v)y=full; if(full)p=l=q=x=10;
  if(getenv("START")){int m=rnd(4); for(auto&v:n)for(int&y:v)y=rnd(11); p=rnd(11),l=rnd(11),q=rnd(11),x=rnd(11); int al=rnd(40);for(int&y:r)y=coin(.5)?rnd(40):al; if(m){bool one=coin(.7);if(one)for(int&y:r)y=al; int hi=rnd(3);
     for(int o=0;o<2;o++)for(int i=0;i<7;i++){bool src=o?(i==A||i==B||i==D||i==E):(i<3);n[o][i]=src?10-rnd(2):rnd(4)+(m-1)*3;} p=l=q=x=10;}}
  bool lostone=false; int after=0;
  double own[2]={0,0}; int mode[2]={0,0},left[2]={0,0}; double k[2]={0,5}; int last[2]={0,0}; int beat=0; int lag=0,lagw=0; int vic=rnd(7); double spite=(rnd(4))/3.0; bool jum=coin(.5); vector<int> ord(14); iota(ord.begin(),ord.end(),0); shuffle(ord.begin(),ord.end(),R); int T=getenv("START")?800:coin(.5)?3000:20000;
  for(int t=0;t<T;t++){ ticks++; if(coin(.002))vic=rnd(7); beat^=1; if(jum)shuffle(ord.begin(),ord.end(),R); int did=0; int tot[2];
   auto TT=[&](){int s=0,c=0,rr=0;for(int i=0;i<7;i++){c+=n[0][i];s+=n[1][i];rr+=r[i];}tot[0]=40*c+rr;tot[1]=20*(s+p+l+q+x)+rr;};
   auto gate=[&](int o,vector<int> pri,vector<int> alt){for(int i:pri)if(n[o][i]<10){n[o][i]++;return true;}vector<int> c;for(int i:alt)if(n[o][i]<10)c.push_back(i);if(c.empty())return false;if(c.size()>1&&coin(spite))c.erase(remove(c.begin(),c.end(),vic),c.end());n[o][c[rnd(c.size())]]++;return true;};
   for(int o=0;o<2;o++){ if(left[o]--<=0){left[o]=1+rnd(coin(.3)?600:80);mode[o]=rnd(4);} own[o]+=o?7/20.:7/40.; bool want=own[o]>=1-1e-9||mode[o]==1||(mode[o]==2&&coin(.4)); int lim=o?1:1;
     static int gap=0; if(o==0){ if(gap>0)gap--; if(want&&gap==0){ if(gate(0,{C},{A,B})){own[0]=max(0.,own[0]-1);gap=4;} } }
     else for(int z=0;z<lim+(own[1]>2);z++)if(want){ if(x<10){x++;own[1]=max(0.,own[1]-1);} }
     if(own[o]>5){own[o]=5; lostone=true; if(t>=warm){TT(); if(tot[o]<lowT[o]){lowT[o]=tot[o];ls[o].assign(n[o],n[o]+7);for(int z:{p,l,q,x})ls[o].push_back(z);}}} }
   for(int w:ord){
    if(w<7){int i=w; if(n[0][i]>=1&&n[1][i]>=2){did++; if(r[i])r[i]--;else{r[i]=39;n[0][i]--;n[1][i]-=2;}} else if(t>warm){TT(); if(n[0][i]<1)hiT[0][i]=max(hiT[0][i],tot[0]); if(n[1][i]<2)hiT[1][i]=max(hiT[1][i],tot[1]);}}
    else if(w==7){if(beat&&x&&p<10)x--,p++;}
    else if(w==8){ if(p){vector<int>c;if(n[1][A]<10)c.push_back(A);if(n[1][D]<10)c.push_back(D);if(l<10)c.push_back(-1);if(c.size()>1&&coin(spite)){auto e=remove(c.begin(),c.end(),(vic==B||vic==E||vic==G)?-1:vic);c.erase(e,c.end());}if(c.size()){int i=c[rnd(c.size())];p--;if(i<0)l++;else n[1][i]++;}}}
    else if(w==9){if(beat&&l&&q<10)l--,q++;}
    else if(w==10){if(q&&gate(1,{E},{B}))q--;}
    else if(w<13){int u=w-11; k[u]+=11/60.; if(k[u]>=1){ bool moved=false; for(int z=0;z<2&&!moved;z++){int o=(last[u]+1+z)&1; int hi=-1,lo=-1; int hk=-1,lk=1000; bool can=false; int idx[4]={0,1,2,3};shuffle(idx,idx+4,R); int gv=0,tk=0,both=0; for(int j:idx){int v=n[o][U[u][j]]; bool gi=v>0,ta=v<10; gv+=gi;tk+=ta;both+=gi&&ta;} can=gv&&tk&&!(gv==1&&tk==1&&both==1); if(!can)continue;
         for(int j:idx){int v=n[o][U[u][j]]; bool gi=v>0,ta=v<10; int key=(gi&&!ta?62:0)+((gi||!ta)?31:0)+3*v; if(ta&&key<lk)lk=key,lo=U[u][j]; if(gi&&key>=hk)hk=key,hi=U[u][j];}
         last[u]=o; moved=true; if(hi!=lo&&n[o][hi]!=n[o][lo]){n[o][hi]--;n[o][lo]++;k[u]-=1;}else k[u]=min(k[u],1.0); }
       if(!moved)k[u]=min(k[u],1.0);} } }
   lag+=7-did; if(lostone)after+=7-did; if(t==warm)lagw=lag; }
  worst=max(worst,lag); static int wa=0; wa=max(wa,after); most_loss=wa; if(T>warm)most_after=max(most_after,lag-lagw); }
 printf("%lld ticks, most lost %d, after warm-up %d, after a first lost item %d\n",ticks,worst,most_after,most_loss); for(int o=0;o<2;o++){printf(" %s: guaranteed items lost only at stock >= %d (",o?"sand":"coal",lowT[o]);for(int v:ls[o])printf("%d ",v);printf("); stalls at most at");for(int i=0;i<7;i++)printf(" %c %d",N[i],hiT[o][i]<0?-1:hiT[o][i]);puts("");}}
