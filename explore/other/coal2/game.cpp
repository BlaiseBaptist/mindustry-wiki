// game.cpp: coal exactly, sand only as the sand half allows it to lack: free while lag + f <= 895 + DD, else from the credit f. room: what coal may still
// stand idle, 130 at most, new when lag + f + room <= 1025 + DD. From the empty print. Hostile search for lag > T (mode 1) or a stop with no room (mode 2).
// Usage: game DD SECONDS SEED BEAM MODE. Blocks in any order in a tick.
// mode 4: least coal in the print when some is thrown away; mode 5: most coal at a coal stop
// 6 and 8: a sure turn for coal every 17 / 11 visits, at least 4 visits of rest after a move. v: the last move of 6 was between H and R.
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>
#include <algorithm>
#include <chrono>
#include <unordered_set>
#include <string>
#include <cstring>
using namespace std;
enum{L,H,A,R,E};
struct St{int8_t c[5],p[5],n,e1,e2,e3,wc,dc,k6,k8,m6,m8,v,lost;int16_t lag,f,room;};
struct Rng{uint64_t x;uint64_t next(){x+=0x9E3779B97F4A7C15ull;uint64_t z=x;z=(z^(z>>30))*0xBF58476D1CE4E5B9ull;z=(z^(z>>27))*0x94D049BB133111EBull;return z^(z>>31);}int below(int k){return next()%k;}};
static int late(const St&s){int m=0;if(s.n>=1)m=max(m,s.e1+5*(s.n-1));if(s.n>=2)m=max(m,s.e2+5*(s.n-2));if(s.n>=3)m=max(m,(int)s.e3);return m;}
int DD,lossT=9999,stopT=-1;St loS,stT;int brk=99999;St bkS;int stopL[5]={-999,-999,-999,-999,-999};St stS[5];int LOW=1<<30;int ext[12];St exS[12];int worst=999,topE=-999;St wS,eS;int pol[8];
static int tot(const St&s){int t=40*s.n+40*s.wc+s.dc;for(int i=0;i<5;i++)t+=40*s.c[i]-s.p[i];return t;}
static void tick(St&s,Rng&r){
  s.lost=0;int lam=pol[0];s.lag+=lam;int d=s.dc+lam;int w=s.wc;if(d>=40){w++;d-=40;}else if(r.below(100)<pol[5]){w++;d=0;}
  int N=s.n,most=min(w,3-N),k=0;
  if(N<3&&w>=1){bool must=late(s)<=7;if(must||r.below(100)>=pol[1])k=most;}
  int e[4]={0,s.e1,s.e2,s.e3};w-=k;if(w>=5){if(w>5||d>0){s.lost=1;if(tot(s)<lossT){lossT=tot(s);loS=s;}}d=0;}s.wc=min(5,w);s.dc=d;
  if(k)for(int j=1;j<=N;j++)e[j]=min(e[j],8-5*(N-j));
  for(int j=N+1;j<=N+k;j++)e[j]=j==1?13:max(13,e[j-1]+5);
  s.n=N+k;s.e1=e[1];s.e2=e[2];s.e3=e[3];
  int o[8]={0,1,2,3,4,5,6,7};for(int i=7;i>0;i--)swap(o[i],o[r.below(i+1)]);
  for(int i=0;i<8;i++){int b=o[i];
    if(b<5){int left=0;for(int q=i;q<8;q++)left+=o[q]<5;int L1=s.lag-left+1;bool sand=s.c[b]>=1&&r.below(100)<pol[6]&&(s.f>0||L1+s.f<=895+DD);if(sand){if(L1+s.f>895+DD)s.f--;}
    else if(s.c[b]>=1){s.lag--;if(s.p[b]==39){s.p[b]=0;s.c[b]--;}else s.p[b]++;}else{if(tot(s)>stopT){stopT=tot(s);stT=s;}if(s.lag-left>stopL[b]){stopL[b]=s.lag-left;stS[b]=s;}s.room--;if(s.room<worst){worst=s.room;wS=s;}}}
    else if(b==5){int M=s.n,m1=max(s.e1-1,0),m2=max(s.e2-1,m1+5),m3=max(s.e3-1,m2+5);bool rm=s.c[L]<10||s.c[H]<10,took=false;
      if(M>=1&&rm)took=m1==0||r.below(100)>=pol[2];
      if(took){s.n--;if(s.c[L]<10)s.c[L]++;else s.c[H]++;s.e1=M>=2?m2:0;s.e2=M>=3?m3:0;s.e3=0;}
      else{s.e1=M>=1?m1:0;s.e2=M>=2?m2:0;s.e3=M>=3?m3:0;}}
    else{bool six=b==6;int8_t&k_=six?s.k6:s.k8,&m=six?s.m6:s.m8;bool must=k_<=1;
      if(m>0&&!must){m--;k_--;continue;}
      bool go=must||r.below(100)<pol[six?3:4];
      if(!go){k_--;if(r.below(4)==0){m=4;if(six)s.v=0;}continue;} // sand or silicon moves
      int f=-1,t=-1,nv=0;
      if(six){int a=s.c[A],h=s.c[H],q=s.c[R];
        if(a<10&&(h||q)&&!s.v){t=A;f=h>q?H:q>h?R:r.below(2)?H:R;}
        if((a==10||(s.v||r.below(4)==0))&&h!=q&&(a==10||h==0||q==0)){f=h>q?H:R;t=h>q?R:H;nv=1;}
        if(f<0&&a<10&&(h||q)){t=A;f=h>q?H:q>h?R:r.below(2)?H:R;}
        s.v=nv;}
      else{int W[3]={H,R,E};for(int i=2;i>0;i--)swap(W[i],W[r.below(i+1)]);f=t=W[0];for(int x:W){if(s.c[x]>s.c[f])f=x;if(s.c[x]<s.c[t])t=x;}if(s.c[f]==s.c[t])f=-1;}
      k_=six?17:11;if(f>=0){s.c[f]--;s.c[t]++;m=4;}else m=r.below(2)?4:0;}
  }
  s.f=max<int>(s.f,min(109,895+DD-s.lag));s.room=max<int>(s.room,min(130,1025+DD-s.lag-s.f));
  if(s.lag-tot(s)>0&&s.lag>8&&s.lag<brk){brk=s.lag;bkS=s;}
  if(s.lag-tot(s)>topE){topE=s.lag-tot(s);eS=s;}s.lag=max<int>(s.lag,0);
  if(s.lag>=LOW){int y[5];for(int i=0;i<5;i++)y[i]=40*s.c[i]-s.p[i];int bw=40*s.n+40*s.wc+s.dc;int q[12]={-y[0],-y[1],-y[2],-y[3],-y[4],y[4]-max(y[1],y[3]),y[1]-min(y[3],y[4]),max(y[3],y[4])-y[1],-(y[1]+y[3]+y[4]),bw,-(y[3]+y[4]),abs(y[3]-y[4])};for(int i=0;i<12;i++)if(q[i]>ext[i]){ext[i]=q[i];exS[i]=s;}}
}

static void say(const St&s){for(int i=0;i<5;i++)printf(" %d",40*s.c[i]-s.p[i]);printf(" belt %d(%d,%d,%d) w%d d%d k6 %d k8 %d v%d lag %d f %d room %d",s.n,s.e1,s.e2,s.e3,s.wc,s.dc,s.k6,s.k8,s.v,s.lag,s.f,s.room);}
int main(int c,char**v){DD=atoi(v[1]);LOW=895+DD-(c>6?atoi(v[6]):0);for(int&e:ext)e=-9999;double secs=atof(v[2]);Rng r{(uint64_t)atoi(v[3])};int B=atoi(v[4]),mode=atoi(v[5]);auto t0=chrono::steady_clock::now();auto el=[&]{return chrono::duration<double>(chrono::steady_clock::now()-t0).count();};
  while(el()<secs){vector<St> beam(B);for(auto&s:beam){memset(&s,0,sizeof s);s.k6=1+r.below(17);s.k8=1+r.below(11);s.f=109;s.room=120;}
    int tgt=r.below(12);double wE=1+r.below(3),wA=r.below(100)/60.,wL=r.below(4)?1:0.3;int T=400+r.below(900);
    for(int t=0;t<T&&el()<secs;t++){vector<pair<double,St>> nx;
      for(auto&s:beam)for(int j=0;j<4;j++){St z=s;static const int P[4]={0,20,50,95};pol[0]=r.below(3)?5:r.below(6);pol[1]=P[r.below(4)];pol[2]=P[r.below(4)];pol[3]=P[r.below(4)];pol[4]=P[r.below(4)]/2;pol[5]=r.below(4)?0:r.below(30);pol[6]=r.below(2)?0:P[r.below(4)];int n=1+r.below(12);for(int i=0;i<n;i++)tick(z,r);
        int Y=0;double e=z.lag-tot(z);double val;
        if(mode==6){double bl=40*z.c[L]+40*z.c[H]+40*z.n+40*z.wc+z.dc;val=max(e,-60.)*wE+wA*(0.4*min(bl,1120.)-0.4*(tot(z)-bl))+0.1*wL*z.lag;}
        else if(mode==4){double jam=40*z.c[L]+40*z.c[H]+40*z.n+40*z.wc+z.dc;val=min(jam,1120.)*(1+wE*0.5)-wA*(tot(z)-jam)*0.6+0.02*z.lag;}
        else if(mode==5){int q[3]={40*z.c[H]-z.p[H],40*z.c[R]-z.p[R],40*z.c[E]-z.p[E]};sort(q,q+3);val=tot(z)*(0.5+wA)-wE*(q[0]+0.6*q[1]+0.2*q[2]);}
        else if(mode==3){int y[5];for(int i=0;i<5;i++)y[i]=40*z.c[i]-z.p[i];int bw=40*z.n+40*z.wc+z.dc;int q[12]={-y[0],-y[1],-y[2],-y[3],-y[4],y[4]-max(y[1],y[3]),y[1]-min(y[3],y[4]),max(y[3],y[4])-y[1],-(y[1]+y[3]+y[4]),bw,-(y[3]+y[4]),abs(y[3]-y[4])};val=3*min<double>(z.lag,LOW)+q[tgt]*(1+wA)+0.2*z.lag;}
        else if(mode==1){double jam=40*z.c[L]+40*z.c[H]+40*z.n+40*z.wc,are=0;for(int i=2;i<5;i++)are+=40*z.c[i]-z.p[i];val=wE*max(e,-80.)*1.0+wA*(min(jam,1040.)*0.5-are*0.5)+wL*min<double>(z.lag,895+DD)*0.5;}
        else{int q[3]={40*z.c[H]-z.p[H],40*z.c[R]-z.p[R],40*z.c[E]-z.p[E]};sort(q,q+3);val=-z.room+wE*0.3*e+wL*min<double>(z.lag,895+DD)*0.3-0.10*wA*(min(q[0],200)+min(q[1],200)+min(q[2],200));}
        nx.push_back({-(val+r.below(100)*.05),z});}
      sort(nx.begin(),nx.end(),[](auto&a,auto&b){return a.first<b.first;});unordered_set<string> seen;size_t k=0;
      for(auto&x:nx){if(k==beam.size())break;string h((char*)&x.second,sizeof(St));if(seen.insert(h).second)beam[k++]=x.second;}}}
  printf("dd %d mode %d seed %s: most lag - T %d :",DD,mode,v[3],topE);say(eS);printf("\n   least room at a coal stop %d :",worst);say(wS);puts("");printf("   least coal when some is thrown away %d:",lossT);say(loS);printf("\n   least lag above all coal %d:",brk);say(bkS);printf("\n   most coal at a coal stop %d:",stopT);say(stT);puts("");static const char*N[]={"-l","-h","-a","-r","-e","e-max(h,r)","h-min(r,e)","max(r,e)-h","-(h+r+e)","belt+wait","-(r+e)","|r-e|"};for(int i=0;i<5;i++){printf("   last stop of %c at lag %d:",i["LHARE"],stopL[i]);say(stS[i]);puts("");}if(mode==3)for(int i=0;i<12;i++){printf("   lag>=%d most %s = %d:",LOW,N[i],ext[i]);say(exS[i]);puts("");}}
