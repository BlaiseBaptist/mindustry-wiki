// early.cpp (from sep.cpp): how much early coal a state must have had, Phi. sep.cpp: finds steps in which U = sum of c[i] * hinge i rises, or falls less than the coal stops cost, or states where U is more than the bound.
// Library for hinge.py. The rules are those of rules.py. Only states with T >= THETA count (before and after the step).
#include <cstdint>
#include <cstring>
#include <algorithm>
#include <vector>
#include <cmath>
using namespace std;
enum{L,H,A,R,E};
struct S{int c[5],y[5],v[8],m,R,W,x6,x8,u6,u8,b;}; // v: l h a r e k 6 8
struct Rng{uint64_t x;uint64_t next(){x+=0x9E3779B97F4A7C15ull;uint64_t z=x;z=(z^(z>>30))*0xBF58476D1CE4E5B9ull;z=(z^(z>>27))*0x94D049BB133111EBull;return z^(z>>31);}int below(int k){return next()%k;}};
static int T(const S&s){return s.y[0]+s.y[1]+s.y[2]+s.y[3]+s.y[4]+40*s.m+s.W;}
static int THETA=0,NEG=1,WMAX=200,LIM=1500,RICH=1;
extern "C" void setup(int lim,int rich,int w){LIM=lim;RICH=rich;WMAX=w;}
static bool ok(const S&s){
  for(int i=0;i<5;i++){int z=s.y[i]-s.v[i];if(s.c[i]<0||s.c[i]>10||z>40*s.c[i]||z<40*s.c[i]-39)return false;if((i==L||i==A||!NEG)&&z<0)return false;}
  if(s.m<0||s.m>3||s.W<0||s.W>WMAX)return false;if(s.m==0?s.R!=0:(s.R>8+5*s.m||s.R<5*s.m-5))return false;
  if(s.x6<0||s.x6>17||s.x8<0||s.x8>11||s.u6<0||s.u6>5||s.u8<0||s.u8>5||(s.v[6]&&s.x6<1)||(s.v[7]&&s.x8<1))return false;
  if(s.u8>1&&s.x8<s.u8+6)return false;if(s.u6>1&&s.x6<s.u6+12)return false;
  // the facts of settle.py: due, back, inlet, tot, eHR
  int Rk=s.R+s.v[5],Z7=s.W+7*max(Rk,8),q=s.y[L]+s.y[H]+40*s.m;
  if(!(s.W<40||Rk>=8||s.m==3||s.m==0||(s.v[5]&&s.y[L]>=361&&s.y[H]+40*(s.v[6]+s.v[7])>=361)))return false;
  if(Z7>180){int nx=s.m?Rk-5*(s.m-1):14;if(s.c[L]!=10&&s.y[L]<338+nx+3-s.m)return false;if(q-7*max(Rk,8)<s.y[R]-s.v[3]+200)return false;if(q+s.y[A]+s.y[R]+s.y[E]-7*max(Rk,8)<680)return false;}
  if(s.W+5*Rk>240&&(s.R>10||q+8*s.u6+8*s.u8<620+20*Rk))return false;
  if(2*(s.y[E]-s.v[4])-s.y[H]-s.y[R]+10*s.x8-8*s.u6>600)return false;
  return T(s)>=THETA;}
static double hp(double x){return x>0?x:0;}
static vector<double> F;
// what may count for the early coal a state must have had
static void feats(const S&s){F.clear();double h=s.y[H],r=s.y[R],e=s.y[E],a=s.y[A],l=s.y[L],w=s.W,b=40*s.m,B=h+b+w;
  for(double x:{1.,l,h,a,r,e,b,w,(double)s.x6,(double)s.x8,(double)s.u6,(double)s.u8,(double)max(s.R+s.v[5],8),(double)s.v[5],(double)s.b})F.push_back(x);for(int i=0;i<8;i++)if(i!=5)F.push_back(s.v[i]);
  if(RICH>0){for(int k:{120,200,280,360})F.push_back(hp(k-a));for(int k:{-60,0,60,120})F.push_back(hp(h-r-k)),F.push_back(hp(h-e-k)),F.push_back(hp(r-e-k)),F.push_back(hp(e-r-k));for(int k:{40,80,120,160})F.push_back(hp(w-k));for(int k:{120,240,320})F.push_back(hp(k-h)),F.push_back(hp(k-r)),F.push_back(hp(k-e));}
  if(RICH>1){for(int k:{200,300,400,500,600})F.push_back(hp(B-k)),F.push_back(hp(k-r-e)),F.push_back(hp(k+100-r-e-a)),F.push_back(hp(B-r-e-k+200)),F.push_back(hp(B-r-e-a-k+300));for(int k:{0,100,200,300})F.push_back(hp(B-a-k)),F.push_back(hp(B-r-k)),F.push_back(hp(B-e-k));
    F.push_back(max(h,r));F.push_back(min(r,e));F.push_back(min(h,min(r,e)));F.push_back(s.c[A]==10);F.push_back(s.c[H]==s.c[R]);F.push_back(s.c[H]>s.c[R]);}}
extern "C" int nfeat(){S s;memset(&s,0,sizeof s);feats(s);return F.size();}
static const int NV=26;
static void get(const int*a,S&s){int k=0;for(int i=0;i<5;i++)s.c[i]=a[k++];for(int i=0;i<5;i++)s.y[i]=a[k++];for(int i=0;i<8;i++)s.v[i]=a[k++];s.m=a[k++];s.R=a[k++];s.W=a[k++];s.x6=a[k++];s.x8=a[k++];s.u6=a[k++];s.u8=a[k++];s.b=a[k++];}
static void put(int*a,const S&s){int k=0;for(int i=0;i<5;i++)a[k++]=s.c[i];for(int i=0;i<5;i++)a[k++]=s.y[i];for(int i=0;i<8;i++)a[k++]=s.v[i];a[k++]=s.m;a[k++]=s.R;a[k++]=s.W;a[k++]=s.x6;a[k++]=s.x8;a[k++]=s.u6;a[k++]=s.u8;a[k++]=s.b;}
extern "C" void feat(const int*a,double*f){S s;get(a,s);feats(s);memcpy(f,F.data(),8*F.size());}
struct X{S t;double cost;int ev;double loss;};
static vector<X> N;
static void add(const S&t,double c,int ev,double loss=0){if(ok(t))N.push_back({t,c,ev,loss});}
static bool mv(S&t,int f,int g){if(t.c[f]<1||t.c[g]>9)return false;t.c[f]--;t.y[f]-=40;t.c[g]++;t.y[g]+=40;return true;}
static void succ(const S&s){N.clear();bool all=true;for(int i=0;i<8;i++)all&=s.v[i];
  if(all){for(int lam=0;lam<=5;lam++)for(int k=0;k<=3-s.m;k++)for(int how=0;how<2;how++){if(how&&!k)continue;S t=s;int W1=s.W+lam,left=W1-40*k,Q=s.R;for(int j=0;j<k;j++)Q=max(13,Q+5);
      if(how?left>=0:left<0)continue;t.m+=k;t.R=Q;t.W=how?0:min(left,200);if(!k&&t.W>=40&&!(s.R>=8||s.m==3))continue;
      for(int i=0;i<8;i++)t.v[i]=0;for(int i=0;i<5;i++)t.y[i]--;t.x6=max(0,s.x6-1);t.x8=max(0,s.x8-1);t.u6=max(0,s.u6-1);t.u8=max(0,s.u8-1);if(!k&&left>200&&T(s)>LIM+400)continue;add(t,how?40*k-W1:0,left>200&&!how?21:0,how?0:max(0,left-200));}return;}
  for(int i=0;i<5;i++)if(!s.v[i]){S t=s;t.v[i]=1;{S q=t;q.y[i]++;add(q,0,6+i);}if(s.c[i]>=1){add(t,0,1+i);if(s.y[i]==40*s.c[i]-39){t.c[i]--;add(t,0,1+i);}}}
  if(!s.v[5])for(int g=0;g<=s.m;g++){S t=s;t.v[5]=1;int a=min(g,10-s.c[L]);t.m-=g;t.c[L]+=a;t.y[L]+=40*a;t.c[H]+=g-a;t.y[H]+=40*(g-a);if(t.c[H]>10)continue;if(t.m==0){t.R=0;add(t,0,11);continue;}
      S w=t;w.R=s.R-1;if(w.R>=max(1,5*(t.m-1)))add(w,0,11);if(t.c[L]==10&&t.c[H]==10){w.R=5*(t.m-1);add(w,0,11);}}
  if(!s.v[6]){if(s.x6>=1){S t=s;t.v[6]=1;add(t,0,12);if(s.u6==0&&s.b){t.b=0;add(t,0,12);}}
    if(s.u6==0){int a=s.c[A],h=s.c[H],r=s.c[R];S t=s;t.v[6]=1;t.x6=17;if((h==0&&r==0)||(a==10&&h==r))add(t,0,13);
      if(a<=9){S w=t;w.b=0;w.u6=5;if(r<=h&&mv(w,H,A))add(w,0,14);w=t;w.b=0;w.u6=5;if(h<=r&&mv(w,R,A))add(w,0,15);}
      S w=t;w.b=1;w.u6=5;if((a==10||(!s.b&&r==0))&&r<h&&mv(w,H,R))add(w,0,16);w=t;w.b=1;w.u6=5;if((a==10||(!s.b&&h==0))&&h<r&&mv(w,R,H))add(w,0,17);}}
  if(!s.v[7]){if(s.x8>=1){S t=s;t.v[7]=1;add(t,0,18);}
    if(s.u8==0){S t=s;t.v[7]=1;t.x8=11;int Q[3]={H,R,E};if(s.c[H]==s.c[R]&&s.c[R]==s.c[E])add(t,0,19);
      for(int f:Q)for(int g:Q)if(f!=g){int o=H+R+E-f-g;if(s.c[g]<s.c[f]&&s.c[o]<=s.c[f]&&s.c[g]<=s.c[o]){S w=t;w.u8=5;if(mv(w,f,g))add(w,0,20);}}}}
}
static double val(const double*c){double u=0;for(size_t i=0;i<F.size();i++)u+=c[i]*F[i];return u;}
static bool rnd(S&s,Rng&r){memset(&s,0,sizeof s);bool all=r.below(4)==0;for(int i=0;i<8;i++)s.v[i]=all||r.below(2);
  for(int i=0;i<5;i++){int z=r.below(5);s.c[i]=z==0?0:z==1?10:z<4?r.below(4):r.below(11);if((i==L||i==A)&&r.below(3))s.c[i]=10-r.below(2);int p=s.c[i]?(r.below(2)?39-r.below(4):r.below(40)):0;if(NEG&&i!=L&&i!=A&&!s.c[i]&&r.below(4)==0)p=r.below(40);s.y[i]=40*s.c[i]-p+s.v[i];}
  s.m=r.below(4);s.R=s.m?5*s.m-5+r.below(14):0;s.W=r.below(3)?r.below(80):r.below(WMAX+1);s.x6=1-s.v[6]+0+r.below(17);s.x8=r.below(12);s.x6=max(s.x6,1-s.v[6]);s.x8=max(s.x8,1-s.v[7]);s.u6=s.x6>12?r.below(s.x6-12+1):r.below(2);s.u8=s.x8>6?r.below(s.x8-6+1):r.below(2);s.b=r.below(4)==0;return ok(s);}
static void mut(S&s,Rng&r){int k=1+r.below(3);while(k--){switch(r.below(12)){case 0:case 1:{int i=r.below(5),d=r.below(9)-4;int z=s.y[i]-s.v[i]+d;s.y[i]+=d;s.c[i]=z<=0?0:(z+39)/40;break;}
  case 2:{int i=r.below(5),d=r.below(2)?40:-40;s.y[i]+=d;s.c[i]+=d/40;break;}case 3:{int i=r.below(5);int j=r.below(5);int d=r.below(20);s.y[i]+=d;s.y[j]-=d;for(int q:{i,j}){int z=s.y[q]-s.v[q];s.c[q]=z<=0?0:(z+39)/40;}break;}
  case 4:{int i=r.below(5);s.y[i]+=s.v[i]?-1:1;s.v[i]^=1;break;}case 5:s.v[5+r.below(3)]^=1;break;case 6:s.x6+=r.below(7)-3;break;case 7:s.x8+=r.below(7)-3;break;case 8:s.W+=r.below(21)-10;break;case 9:s.R+=r.below(5)-2;break;
  case 10:{int d=r.below(2)?1:-1;s.m+=d;s.R=s.m?max(5*s.m-5,min(s.R+5*d,8+5*s.m)):0;break;}case 11:if(r.below(2))s.b^=1;else if(r.below(2))s.u6=r.below(6);else s.u8=r.below(6);}}
  if(r.below(6)==0)for(int i=0;i<8;i++)if(!s.v[i]){s.v[i]=1;if(i<5)s.y[i]++;}}
// tries climbs; writes for each broken row: features before - after (or features of the state for the bound), the cost, the event, both states
// rows: form 0: Phi(t) - Phi(s) <= gain; 1: Phi(t) <= gain; loss under LIM: 2: Phi(s) >= loss, 3: Phi(s) - Phi(t) >= loss; loss at T' >= LIM: 1 with gain T' - LIM. Each as a.c <= rhs
extern "C" int attack(const double*c,uint64_t seed,int tries,int steps,double eps,double*rows,double*rhs,int*info,int*sts,int cap){Rng r{seed};int n=0,nf=nfeat();
  for(int q=0;q<tries&&n<cap;q++){S s;int g=0;while(!rnd(s,r)&&++g<20000);if(g>=20000)continue;double best=-1e9;S bs=s,bt=s;int bf=-1,be=-1;double bg=0;int want=r.below(3)?r.below(21):-1;bool hunt=r.below(3)==0;if(hunt){want=0;for(int i=0;i<8;i++)if(!s.v[i]){s.v[i]=1;if(i<5)s.y[i]++;}if(!s.x6)s.x6=1;if(!s.x8)s.x8=1;S z=s;z.W=200;if(ok(z))s=z;if(!ok(s))continue;bs=s;}
    for(int k=0;k<steps;k++){S z=bs;if(k){mut(z,r);if(!ok(z))continue;}feats(z);double p=val(c);succ(z);
      for(auto&x:N){if(want>=0&&x.ev!=want&&!(want==0&&x.ev==21))continue;feats(x.t);double w=val(c),v,gg=0;int f;
        if(x.loss>0){if(T(x.t)>=LIM){gg=T(x.t)-LIM;v=w-gg;f=1;if(w+x.loss-p<v){v=w+x.loss-p;f=3;gg=x.loss;}}else if(w>0){v=w+x.loss-p;f=3;gg=x.loss;}else{v=x.loss-p;f=2;gg=x.loss;}}
        else{gg=x.cost;if(p>=0){v=w-p-gg;f=0;}else{v=w-gg;f=1;}v=min(v,w);if(z.v[0]+z.v[1]+z.v[2]+z.v[3]+z.v[4]+z.v[5]+z.v[6]+z.v[7]==8&&hunt){double q=(z.W-200)*.05-hp(T(z)-LIM)*.02-(x.t.m!=z.m)-p*.01-1;v=max(v,min(q,-1e-3));}}
        if(v>=best){best=v;bs=z;bt=x.t;bf=f;bg=gg;be=x.ev;}}}
    if(best>eps&&bf>=0){double*o=rows+(size_t)n*nf;feats(bs);vector<double>f0=F;feats(bt);for(int i=0;i<nf;i++)o[i]=bf==0||bf==3?F[i]-f0[i]:bf==1?F[i]:-f0[i];rhs[n]=bf<=1?bg:-bg;info[n]=be;put(sts+n*2*NV,bs);put(sts+n*2*NV+NV,bt);n++;}}
  return n;}
