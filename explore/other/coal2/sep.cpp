// sep.cpp: finds steps in which U = sum of c[i] * hinge i rises, or falls less than the coal stops cost, or states where U is more than the bound.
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
static int THETA=1000,NEG=0,WMAX=200;
extern "C" void setup(int th,int neg,int w){THETA=th;NEG=neg;WMAX=w;}
static bool ok(const S&s){
  for(int i=0;i<5;i++){int z=s.y[i]-s.v[i];if(s.c[i]<0||s.c[i]>10||z>40*s.c[i]||z<40*s.c[i]-39)return false;if((i==L||i==A||!NEG)&&z<0)return false;}
  if(s.m<0||s.m>3||s.W<0||s.W>WMAX)return false;if(s.m==0?s.R!=0:(s.R>8+5*s.m||s.R<5*s.m-5))return false;
  if(s.x6<0||s.x6>17||s.x8<0||s.x8>11||s.u6<0||s.u6>5||s.u8<0||s.u8>5||s.x6+s.v[6]<1||s.x8+s.v[7]<1)return false;
  if(s.u8>1&&s.x8<s.u8+6)return false;if(s.u6>1&&s.x6<s.u6+12)return false;
  int Z=s.W+5*s.R+5*s.v[5];if(Z>140){if(s.y[L]<320||T(s)-s.W<680+5*(s.R+s.v[5]))return false;}
  return T(s)>=THETA;}
static double hp(double x){return x>0?x:0;}
static const int KA[]={0,4,8,12,17,22,28,34,40},KT[]={1000,1020,1040,1060,1080,1100,1130,1160,1200,1250,1300};
static const int K1[]={-20,-10,-5,0,1,3,6,11,17,22,28,33,39,45,55},K2[]={0,5,11,17,22,28,33,39,45,55,66,80},K3[]={0,11,22,33,44,55,66,80,100,120},KS[]={80,100,120,140,160,180,200,220,240,260,280,320,360,400};
static vector<double> F;
static void feats(const S&s){F.clear();
  F.push_back(1);int t=T(s);for(int k:KT)F.push_back(hp(k-t));
  int h=s.y[H],r=s.y[R],e=s.y[E];int z[3]={max(h,0),max(r,0),max(e,0)};sort(z,z+3);int q=h+r+e;
  for(int k:K1)F.push_back(hp(s.x8+k-z[0]));
  for(int k:K2)F.push_back(hp(s.x8+k-z[1]));
  for(int k:K3)F.push_back(hp(s.x8+k-z[2]));
  for(int k:K2)F.push_back(hp(2*s.x8+k-z[0]-z[1]));
  for(int k:K3)F.push_back(hp(3*s.x8+k-z[0]-z[1]-z[2]));
  for(int k:KA)F.push_back(hp(s.x6+17*(1-s.b)+k-17-s.y[A]));
  for(int k:KA)F.push_back(hp(s.x6+k-s.y[A]));
  for(int k:KA)F.push_back(hp(s.x6+k-max(h,r)));
  for(int k:K1)F.push_back(hp(s.x6+k-min(h,r)));
  for(int k:KS)F.push_back(hp(k-q));
  for(int k:KS)F.push_back(hp(k-q-40*s.m));
  for(int k:KS)F.push_back(hp(k-q-40*s.m-s.W));
  for(int k:KS)F.push_back(hp(k-q-s.y[A]-40*s.m-s.W+100));
  {double ar=s.m?s.R-5*(s.m-1):13+hp(40-s.W)/5.;for(int k:{-6,-3,0,1,2,4,8,13})F.push_back(hp(ar+k-s.y[L]));for(int k:{0,20,40,80,120,200,300})F.push_back(hp(k-s.y[L]));}
  for(int k:{-40,0,40,80,120,160,200,260,320})F.push_back(hp(e-max(h,r)-k)),F.push_back(hp(max(r,e)-h-k)),F.push_back(hp(h-z[0]-k));
}
extern "C" int nfeat(){S s;memset(&s,0,sizeof s);feats(s);return F.size();}
static const int NV=26;
static void get(const int*a,S&s){int k=0;for(int i=0;i<5;i++)s.c[i]=a[k++];for(int i=0;i<5;i++)s.y[i]=a[k++];for(int i=0;i<8;i++)s.v[i]=a[k++];s.m=a[k++];s.R=a[k++];s.W=a[k++];s.x6=a[k++];s.x8=a[k++];s.u6=a[k++];s.u8=a[k++];s.b=a[k++];}
static void put(int*a,const S&s){int k=0;for(int i=0;i<5;i++)a[k++]=s.c[i];for(int i=0;i<5;i++)a[k++]=s.y[i];for(int i=0;i<8;i++)a[k++]=s.v[i];a[k++]=s.m;a[k++]=s.R;a[k++]=s.W;a[k++]=s.x6;a[k++]=s.x8;a[k++]=s.u6;a[k++]=s.u8;a[k++]=s.b;}
extern "C" void feat(const int*a,double*f){S s;get(a,s);feats(s);memcpy(f,F.data(),8*F.size());}
struct X{S t;double cost;int ev;};
static vector<X> N;
static void add(const S&t,double c,int ev){if(ok(t))N.push_back({t,c,ev});}
static bool mv(S&t,int f,int g){if(t.c[f]<1||t.c[g]>9)return false;t.c[f]--;t.y[f]-=40;t.c[g]++;t.y[g]+=40;return true;}
static void succ(const S&s){N.clear();bool all=true;for(int i=0;i<8;i++)all&=s.v[i];
  if(all){for(int lam=0;lam<=5;lam++)for(int k=0;k<=3-s.m;k++)for(int how=0;how<2;how++){if(how&&!k)continue;S t=s;int W1=s.W+lam,left=W1-40*k,Q=s.R;for(int j=0;j<k;j++)Q=max(13,Q+5);
      if(how?left>=0:left<0)continue;t.m+=k;t.R=Q;t.W=how?0:min(left,200);if(!k&&t.W>=40&&!(s.R>=8||s.m==3))continue;
      for(int i=0;i<8;i++)t.v[i]=0;for(int i=0;i<5;i++)t.y[i]--;t.x6=max(0,s.x6-1);t.x8=max(0,s.x8-1);t.u6=max(0,s.u6-1);t.u8=max(0,s.u8-1);add(t,-(5-lam),0);}return;}
  for(int i=0;i<5;i++)if(!s.v[i]){S t=s;t.v[i]=1;if(s.c[i]>=1){add(t,0,1+i);if(s.y[i]==40*s.c[i]-39){t.c[i]--;add(t,0,1+i);}}else{t.y[i]++;add(t,1,6+i);}}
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
extern "C" int attack(const double*c,double bound,uint64_t seed,int tries,int steps,double eps,double*rows,double*rhs,int*info,int*sts,int cap){Rng r{seed};int n=0;int nf=nfeat();vector<double> f0;
  for(int q=0;q<tries&&n<cap;q++){S s;int g=0;while(!rnd(s,r)&&++g<20000);if(g>=20000)continue;int mode=r.below(8);double best=-1e9;S bt=s,bs=s;double bc=0;int be=-1;int want=r.below(21);
    for(int k=0;k<steps;k++){S z=bs;if(k){mut(z,r);if(!ok(z))continue;}feats(z);double u=val(c);double v=-1e9;S t=z;double co=0;int ev=-1;
      if(mode==0){v=u-bound;ev=99;if(q&1){v=-u;ev=98;}}else{succ(z);for(auto&x:N){if(mode>=4&&x.ev!=want)continue;feats(x.t);double w=val(c)+x.cost-u;if(w>v){v=w;t=x.t;co=x.cost;ev=x.ev;}}}
      if(v>=best&&ev>=0){best=v;bs=z;bt=t;bc=co;be=ev;}}
    if(best>eps&&be>=0){double*o=rows+(size_t)n*nf;feats(bs);memcpy(o,F.data(),8*nf);if(be>=98)rhs[n]=0;else{feats(bt);for(int i=0;i<nf;i++)o[i]-=F[i];rhs[n]=bc;}info[n]=be;put(sts+n*2*NV,bs);put(sts+n*2*NV+NV,bt);n++;}}
  return n;}
