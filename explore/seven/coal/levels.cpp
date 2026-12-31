// Largest lag for each state (a,d,f sorted, 0..M; c with its credit 0..CM in steps of 2; U's clock 0..10). Forward from the empty print until nothing grows.
// All others may stall, extra coal may come. V may take from C only while b, e, g hold no more than C (then lag <= S gives a bound). args: LAM
#include <bits/stdc++.h>
using namespace std;const int M=120,CQ=81,CM=160;int LAM=7,LS=1637;static int T3[M+1][M+1][M+1];vector<array<uint8_t,3>> TR;
int main(int ac,char**av){LAM=atoi(av[1]);double lim=atof(av[2]);for(int a=0;a<=M;a++)for(int b=a;b<=M;b++)for(int c=b;c<=M;c++){int i=TR.size();TR.push_back({(uint8_t)a,(uint8_t)b,(uint8_t)c});int p[3]={a,b,c};sort(p,p+3);do{T3[p[0]][p[1]][p[2]]=i;}while(next_permutation(p,p+3));}
  size_t N=TR.size();fprintf(stderr,"%zu triples\n",N);vector<int16_t> L(N*CQ*11,-1);vector<uint8_t> dirty(N,0),nd(N,0);auto n=[](int y){return (y+39)/40;};
  auto up=[&](int t,int c,int k,int v){if(v<0)return;{int sy=TR[t][0]+TR[t][1]+TR[t][2]+(TR[t][0]==M?280:0)+(TR[t][1]==M?280:0)+(TR[t][2]==M?280:0)+(c==CQ-1?440:2*c);v=min({v,LS,sy+1200,LAM>=4?4*sy+197:100000});}int16_t&r=L[((size_t)t*CQ+c)*11+k];if(v>r){r=v;nd[t]=1;}}; // races only lose an update: the source stays dirty? handled by a second pass
  for(int k=0;k<11;k++)up(T3[0][0][0],0,k,0);auto t0=chrono::steady_clock::now();int it=0;
  for(;;it++){swap(dirty,nd);fill(nd.begin(),nd.end(),0);long cnt=0;for(auto x:dirty)cnt+=x;if(!cnt)break;if(it%50==0)fprintf(stderr,"%d:%ld ",it,cnt);if(chrono::duration<double>(chrono::steady_clock::now()-t0).count()>lim){puts("NOT FINISHED");break;}
    for(size_t t=0;t<N;t++)if(dirty[t]){int y[3]={TR[t][0],TR[t][1],TR[t][2]};int lo3=n(y[0]),hi3=n(y[2]);int S3=y[0]+y[1]+y[2];bool capd=y[2]==M;
      for(int c=0;c<CQ;c++)for(int k=0;k<11;k++){int v=L[((size_t)t*CQ+c)*11+k];if(v<0)continue;int yc=2*c;bool big=c==CQ-1;
        // an extra coal, a move of V from C
        up(t,min(CQ-1,c+20),k,v);
        if(yc>=2){int S=(capd?10000:S3)+4*yc+156;int w=min(v,S);up(t,max(0,c-20),k,w);}
        // a tick: work or stall
        if(k>0)for(int st=0;st<8;st++){int z[3],g=LAM;for(int i=0;i<3;i++){z[i]=y[i];if(!(st>>i&1)&&z[i]>0){z[i]--;g--;}}
          int c2=min(CQ-1,c+(LAM-1)/2);up(T3[z[0]][z[1]][z[2]],big?CQ-1:c2,k-1,v+g-1);if(!big)up(T3[z[0]][z[1]][z[2]],min(CQ-1,c+LAM/2),k-1,v+g);else up(T3[z[0]][z[1]][z[2]],c,k-1,v+g);}
        // U
        if(k==0||k<=6){int nl=big?4:max(0,(yc-39+39)/40),nh=big?10:n(yc);for(int nc:{nl,nh}){int l=min(lo3,nc),h=max(hi3,nc);if(l==h&&!(capd&&lo3<3)){up(t,c,10,v);continue;}
            for(int s=0;s<4;s++){int ns=s<3?n(y[s]):nc;bool can=ns==h||(s<3&&y[s]==M)||(s==3&&big);if(!can||ns==0)continue;for(int q=0;q<4;q++)if(q!=s){int nt=q<3?n(y[q]):nc;if(nt!=l)continue;int z[3]={y[0],y[1],y[2]},c2=c;int hk=big?4:nc;for(int j=0;j<3;j++)if(y[j]<M)hk=max(hk,n(y[j]));if(s<3)z[s]=y[s]==M&&hk>=4?M:z[s]-40;else c2=c-20;if(q<3)z[q]=min(M,z[q]+40);else c2=min(CQ-1,c2+20);if(c2<0||(s<3&&z[s]<0))continue;up(T3[z[0]][z[1]][z[2]],c2,10,v);}}
            if(capd&&lo3>=3)up(t,c,10,v);}}
      }}
  }
  puts("largest lag by the lowest of a, d, f (rows) at k 0, 5, 10; then by the sum of the two lowest; then by the sum of three");
  auto pr=[&](int kind){for(int q=0;q<=120*(kind+1);q+=(kind==0?8:kind==1?20:30)){printf("%d:",q);for(int k:{0,5,10}){int b=-1;for(size_t t=0;t<N;t++){int v=kind==0?TR[t][0]:kind==1?TR[t][0]+TR[t][1]:TR[t][0]+TR[t][1]+TR[t][2];if(v>=q&&v<q+(kind==0?1:4))for(int c=0;c<CQ;c++)b=max(b,(int)L[(t*CQ+c)*11+k]);}printf("%d ",b);}printf(" | ");}puts("");};pr(0);pr(1);pr(2);
  puts("by c, with a,d,f any / all below 41");for(int c=0;c<CQ;c+=8){int b=-1,e=-1;for(size_t t=0;t<N;t++){b=max(b,(int)L[(t*CQ+c)*11]);if(TR[t][2]<41)e=max(e,(int)L[(t*CQ+c)*11]);}printf("%d:%d/%d ",2*c,b,e);}puts("");
  int best=0,bt=0,bc=0,bk=0;for(size_t t=0;t<N;t++)if(TR[t][0]==0)for(int c=0;c<CQ;c++)for(int k=0;k<11;k++){int v=L[((size_t)t*CQ+c)*11+k];if(v>best)best=v,bt=t,bc=c,bk=k;}
  printf("lam %d: %d rounds; largest lag with one of a, d, f empty: %d at %d %d %d c %d k %d; all empty: %d\n",LAM,it,best,TR[bt][0],TR[bt][1],TR[bt][2],2*bc,bk,(int)*max_element(L.begin()+(size_t)T3[0][0][0]*CQ*11,L.begin()+((size_t)T3[0][0][0]+1)*CQ*11));
  for(auto q:{array<int,3>{0,0,0},{0,0,80},{0,40,40},{0,80,80},{40,40,40},{1,1,1}}){printf(" %d %d %d:",q[0],q[1],q[2]);for(int c:{0,20,40,60,80})printf(" c%d %d",2*c,(int)L[((size_t)T3[q[0]][q[1]][q[2]]*CQ+c)*11+0]);}puts("");}
