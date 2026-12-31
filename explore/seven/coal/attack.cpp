// Hostile search on the coal model of coal.py: the largest lag at which a smelter lacks coal. Sand may stop any smelter at any time while lag <= 1630.
// A run is a list of segments; each fixes: arrivals (rate, extra items), which smelters sand stops, how late the unloaders move, ties. Hill climbing on segments.
#include <bits/stdc++.h>
using namespace std;typedef mt19937_64 Rn;
struct Seg{int len,lam,extra,stop,du,dv,tie,ord;};
static int WU[2][4]={{0,2,3,5},{1,2,4,6}};
int LS=1630;
struct Out{int best;int at;int n[7],p[7];};
Out run(const vector<Seg>&g,int start,int fl){int n[7],p[7];for(int x=0;x<7;x++){n[x]=start;p[x]=0;}int w=0,ds=0,r=0,lag=0,k[2]={1,1},m[2]={0,0};Out o;o.best=-1;o.at=-1;
  int t=0;for(auto&s:g)for(int i=0;i<s.len;i++,t++){
    // tick
    bool due=ds+s.lam>=40;int full=w==5;if(s.extra==2||(s.extra==1&&i%8==0)){w=min(5,w+1);ds=w>=5?0:(due?ds+s.lam-40:0);}else if(full)ds=0;else{if(due){w++;ds=w>=5?0:ds+s.lam-40;}else ds+=s.lam;}
    lag+=s.lam;
    while(w){if(n[2]<10)n[2]++;else if(n[0]<10&&(n[1]==10||r)){if(n[1]<10)r=0;n[0]++;}else if(n[1]<10){if(n[0]<10)r=1;n[1]++;}else break;w--;}
    auto un=[&](int u){int*W=WU[u];int late=u?s.dv:s.du;if(k[u]>1&&(m[u]>0||k[u]>12-late)){k[u]--;if(m[u])m[u]--;return;}
      int hi=0,lo=99;for(int j=0;j<4;j++){hi=max(hi,n[W[j]]);lo=min(lo,n[W[j]]);}if(hi==lo){k[u]=11;m[u]=0;return;}
      int bx=-1,by=-1,sx=0,sy=0;for(int j=0;j<4;j++){int x=W[j],pr=((s.tie>>(u*8+j*2))&3)*50;int a=pr+((s.tie>>16)&1?p[x]:-p[x]),b=pr+((s.tie>>17)&1?p[x]:-p[x]);if(n[x]==hi&&(bx<0||a>sx)){bx=x;sx=a;}if(n[x]==lo&&(by<0||b>sy)){by=x;sy=b;}}
      n[bx]--;n[by]++;if(n[bx]==0)p[bx]=0;k[u]=11;m[u]=4;};
    auto wk=[&](){for(int x=0;x<7;x++){if(n[x]<1){if(lag>o.best){o.best=lag;o.at=t;memcpy(o.n,n,sizeof n);memcpy(o.p,p,sizeof p);}continue;}if((s.stop>>x&1)&&lag<=LS)continue;lag--;if(p[x]==39){p[x]=0;n[x]--;}else p[x]++;}};
    if(s.ord&1){wk();un(0);un(1);}else{un(0);un(1);wk();}
  }return o;}
int LAM=-1;int main(int ac,char**av){if(ac>3)LAM=atoi(av[3]);Rn R(atoi(av[1]));double T=atof(av[2]);auto rnd=[&](int n){return (int)(R()%n);};auto t0=chrono::steady_clock::now();int B=0;
  auto rs=[&](){Seg s;s.len=1+rnd(rnd(3)?40:300);s.lam=LAM>=0?LAM:rnd(3)?7:rnd(8);s.extra=rnd(4)?0:1+rnd(2);s.stop=rnd(4)?rnd(128):rnd(2)?127:0;s.du=rnd(3)?1:1+rnd(7);s.dv=rnd(3)?1:1+rnd(7);s.tie=rnd(1<<18);s.ord=rnd(2);return s;};
  auto el=[&](){return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};
  while(el()<T){vector<Seg> g;int start=rnd(2)?0:rnd(11);int N=4+rnd(20);for(int i=0;i<N;i++)g.push_back(rs());Out o=run(g,start,0);double temp=60;
    for(int it=0;it<150000&&el()<T;it++){auto h=g;int i=rnd(h.size());switch(rnd(7)){case 0:h[i]=rs();break;case 1:h.insert(h.begin()+i,rs());break;case 2:if(h.size()>1)h.erase(h.begin()+i);break;case 3:h[i].len=max(1,h[i].len+rnd(21)-10);break;case 4:h[i].stop^=1<<rnd(7);break;case 5:h[i].tie^=1<<rnd(18);break;case 6:{Seg s=rs();if(rnd(2))h[i].du=s.du;else if(rnd(2))h[i].dv=s.dv;else if(rnd(2))h[i].lam=s.lam;else h[i].extra=s.extra;}}
      if(h.size()>60)continue;Out q=run(h,start,0);temp=max(.5,temp*.99995);if(q.best>=o.best||exp((q.best-o.best)/temp)*1e6>rnd(1000000)){g=h;o=q;}
      if(o.best>B){B=o.best;printf("%.0fs lag %d at tick %d (start %d, %zu segments):",el(),B,o.at,start,g.size());for(int x=0;x<7;x++)printf(" %c%d/%d",'a'+x,o.n[x],o.p[x]);puts("");fflush(stdout);}}}
}
