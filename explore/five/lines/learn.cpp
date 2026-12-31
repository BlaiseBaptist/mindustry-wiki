// learn.cpp: fit the room of coal, V(state), by gradient descent against a climbing attacker.
// r = min(V,120). A visit: r' <= r, and r' <= r - 1 where a smelter with 2 sand has no coal; a tick: r' <= r + 5 - lam; or the lag is low: T' + r' <= Tc0 + 120, T all the coal in the print.
// V = max(0, max_j (a_j.x + sum_k w_jk max(0, b_k.x))), w >= 0. Usage: learn OUT SECONDS SEED [IN]   env: Tc0 J K LR MARGIN
#include "core.cpp"
#include <cstdio>
#include <thread>
#include <chrono>
#include <mutex>
static double ev(const char*k,double d){const char*s=getenv(k);return s?atof(s):d;}
static const int MF=40;static int NF,J,K;static double Tc0,MARG,GA=1;
static const char*NM[MF]={"l","h","a","r","e","m1","m2","m3","mxhr","mnhr","belt","wait","late","e1","v6","v8","v","Pb","T","ba","~fl","~fh","~fa","~fr","~fe","~f6","~f8","~fk","sum3","n<1","1"};
static int tot(const St&s){int t=40*(s[n]+s[wc])+s[dc];for(int x=0;x<5;x++)t+=40*s[cl+x]-s[pl+x];return t;}
static int feat(const St&s,float*f){int m=0,y[5];for(int x=0;x<5;x++){y[x]=40*s[cl+x]-s[pl+x]-1+s[fl+x];f[m++]=y[x]*.01f;}
  int z[3]={y[1],y[3],y[4]};sort(z,z+3);for(int i=0;i<3;i++)f[m++]=z[i]*.01f;f[m++]=max(y[1],y[3])*.01f;f[m++]=min(y[1],y[3])*.01f;
  f[m++]=.4f*s[n];f[m++]=(40*s[wc]+s[dc])*.01f;f[m++]=(late(s)-1+s[fk])*.05f;f[m++]=((s[n]?s[e1]:13)-1+s[fk])*.05f;
  f[m++]=(R6(s,1)/11.f-1+s[f6])*.05f;f[m++]=(R8(s,1)/11.f-1+s[f8])*.05f;f[m++]=s[v];f[m++]=Pb(s)*.01f;f[m++]=(tot(s)-1000)*.01f;f[m++]=.4f*max(0,s[n]-(10-s[cl]));
  for(int i=fl;i<=fk;i++)f[m++]=(1-s[i])*.2f;f[m++]=(z[0]+z[1]+z[2])*.005f;f[m++]=s[n]<1;f[m++]=1;return m;}
static const float SC[MF]={.01f,.01f,.01f,.01f,.01f,.01f,.01f,.01f,.01f,.01f,.01f,.01f,.05f,.05f,.05f,.05f,1,.01f,.01f,.01f,.2f,.2f,.2f,.2f,.2f,.2f,.2f,.2f,.005f,1,1};
static bool facts(const St&s){double C[5],sc=0;for(int x=0;x<5;x++){C[x]=40*s[cl+x]-s[pl+x];sc+=C[x]-1+s[fl+x];}double r8=R8(s,1)/11.,n8=1-s[f8],nh=1-s[fh],nr=1-s[fr];
  if(-2*C[4]+C[1]+C[3]-9.6*r8+9.6*n8-7.5*(s[T6]/11.)-7.5*(1-s[f6])-nh-nr+475<0)return 0;
  if(-C[4]+C[3]-3*r8+3*n8-nr+280<0||-C[4]+C[1]-3*r8+3*n8-nh+280<0||C[1]-C[3]-3*r8+3*n8-nh+114<0)return 0;
  double w=40*s[wc]+s[dc];return .16*sc-w-6*late(s)+6*(1-s[fk])+160>=0&&.16*sc-w+118>=0;}
struct Net{vector<float>p;/*a J*NF, b K*NF, u J*K*/ 
  float val(const float*f,int&jb,float*h)const{const float*a=&p[0],*b=&p[J*NF],*u=&p[(J+K)*NF];for(int k=0;k<K;k++){float t=0;for(int i=0;i<NF;i++)t+=b[k*NF+i]*f[i];h[k]=t>0?t:0;}
    float best=0;jb=-1;for(int j=0;j<J;j++){float t=0;for(int i=0;i<NF;i++)t+=a[j*NF+i]*f[i];for(int k=0;k<K;k++)t+=u[j*K+k]*u[j*K+k]*h[k];if(t>best){best=t;jb=j;}}return best;}
  void grad(const float*f,int j,const float*h,float c,float*g)const{if(j<0)return;const float*u=&p[(J+K)*NF];for(int i=0;i<NF;i++)g[j*NF+i]+=c*f[i];
    for(int k=0;k<K;k++)if(h[k]>0){float q=u[j*K+k];g[(J+K)*NF+j*K+k]+=2*c*q*h[k];float z=c*q*q;for(int i=0;i<NF;i++)g[(J+k)*NF+i]+=z*f[i];}}};
static const float U=.01f; // V in hundreds
struct Viol{float v;Ev e;int way;float V0,V1;int lam;};  // way 0: V' - V, 1: V' - 1.2, 2: T' + r' (gradient of V'), 3 nothing to be done
static Viol worst(const Net&N,const St&s,vector<Ev>&E,int lam){Viol w;w.v=-9;float f[MF],h[32];int j;feat(s,f);float V0=N.val(f,j,h),r0=min(V0,1.2f);E.clear();succ(s,E,lam);w.V0=V0;w.lam=lam;w.way=3;
  for(auto&e:E){feat(e.t,f);float V1=N.val(f,j,h);float g=0;bool id=false;if(e.kind==0)g=-(5-lam)*U;else if(e.kind<=5&&e.gain==0){g=U;id=true;}
    float a;int way;if(id){a=V1-r0+g;way=V0>1.2f?1:0;}else{a=min(V1,1.2f)-r0+g;way=0;}
    float esc=(tot(e.t)-Tc0)*U-1.2f+min(V1,1.2f);if(esc<a){a=esc;way=2;}
    if(a>w.v){w.v=a;w.e=e;w.way=way;w.V1=V1;}}
  return w;}
static void corner(St&s,Rng&r){rnd(s,r);int k=r.below(5);if(k<4){int hi=0;for(int x=0;x<5;x++){int z=r.below(4);s[cl+x]=z==0?r.below(11):z==1?10-r.below(3):z==2?r.below(3):s[cl+x];}
    if(k==1){s[cl]=10-r.below(2);s[ca]=10-r.below(3);}if(k==2){s[cl]=10-r.below(2);s[ch]=10-r.below(2);}for(int x=0;x<5;x++)if(r.below(3))s[sl+x]=2+r.below(9);}
  for(int x=0;x<5;x++)if(s[cl+x]<1||s[sl+x]<2)s[pl+x]=0;fix(s);}
static void mutate(St&s,Rng&r){int k=1+r.below(3);while(k--){int c=r.below(8);static const int VI[]={cl,ch,ca,cr,ce,pl,ph,pa,pr,pe,n,e1,e2,e3,wc,dc,T6,i6,T8,i8,v,fl,fh,fa,fr,fe,f6,f8,fk,sl,sh,sa,sr,se};int i=VI[r.below(34)];
    if(c<5)s[i]+=r.below(2)?1:-1;else if(c==5)s[i]+=(r.below(2)?1:-1)*(1+r.below(i==T6||i==T8?22:9));else if(c==6)s[i]=r.below(i>=pl&&i<=pe?40:i==T6||i==T8?61:i==dc?40:i>=e1&&i<=e3?24:11);else{int a=r.below(5),b_=r.below(5);swap(s[cl+a],s[cl+b_]);swap(s[pl+a],s[pl+b_]);}}
  for(int x=0;x<5;x++)if(s[cl+x]<1||s[sl+x]<2)s[pl+x]=0;int d=s[dc];fix(s);if(s[wc]<5)s[dc]=max(0,min(39,d));}
static int lamr(Rng&r){return r.below(4)?5:r.below(6);}
int main(int c,char**a){Tc0=ev("TC",1050);J=ev("J",6);K=ev("K",8);double lr=ev("LR",.002);GA=ev("GA",1);MARG=ev("MARGIN",1.5)*U;double secs=atof(a[2]);uint64_t seed=atoi(a[3]);float tmp[MF];St z0;Rng r0{seed};rnd(z0,r0);NF=feat(z0,tmp);
  Net N;int P=(J+K)*NF+J*K;N.p.assign(P,0);for(auto&x:N.p)x=(r0.below(2001)-1000)/1000.f*.15f;for(int j=0;j<J*K;j++)N.p[(J+K)*NF+j]=.5f+(r0.below(100))/200.f;
  if(!getenv("RAW")){auto id=[&](const char*n){for(int i=0;i<NF;i++)if(!strcmp(NM[i],n))return i;return -1;};struct D{const char*y,*t;float c;};D d[]={{"a","v6",0},{"m1","v8",0},{"m2","v8",.11f},{"m3","v8",.22f},{"l","e1",0},{"h","e1",.05f}};
    for(int k=0;k<6&&k<K;k++){float*b=&N.p[(J+k)*NF];for(int i=0;i<NF;i++)b[i]*=.1f;b[id(d[k].y)]=-1;b[id(d[k].t)]=.2f;b[NF-1]=d[k].c;}for(int i=0;i<J*NF;i++)N.p[i]*=.2f;for(int j=0;j<J*K;j++)N.p[(J+K)*NF+j]=j%K<6?1:.4f;}
  if(c>4){FILE*f=fopen(a[4],"r");int j,k,nf;if(fscanf(f,"%d %d %d",&j,&k,&nf)==3&&j==J&&k==K&&nf==NF)for(auto&x:N.p)if(fscanf(f,"%f",&x)!=1)break;fclose(f);}
  const int TH=4,PER=12000,B=1500;struct W{vector<St>p;vector<float>v;vector<int>age,lam;vector<float>g;Rng r{0};double sum=0,mx=-9;long cnt=0;vector<St>hof;};vector<W>w(TH);
  for(int t=0;t<TH;t++){w[t].r.x=seed*977+t*7919;w[t].p.resize(PER);w[t].v.assign(PER,-99);w[t].age.assign(PER,1<<20);w[t].lam.assign(PER,5);w[t].g.assign(P,0);}
  vector<double>m1(P,0),m2(P,0);auto t0=chrono::steady_clock::now();double el=0,avg=0;long it=0;double smx=0;double last=0;Net best=N;double bestm=9;
  auto work=[&](int t,double frac){W&q=w[t];fill(q.g.begin(),q.g.end(),0);q.sum=0;q.mx=-9;q.cnt=0;vector<Ev>E;float f[MF],h[32];int j;
    for(int b_=0;b_<B;b_++){int i=q.r.below(PER);if(q.age[i]>60&&(q.v[i]<=0||q.r.below(20)==0)){do corner(q.p[i],q.r);while(!facts(q.p[i])||tot(q.p[i])<Tc0-6);q.age[i]=0;q.lam[i]=lamr(q.r);}
      Viol w0=worst(N,q.p[i],E,q.lam[i]);
      for(int k=0;k<2;k++){St s=q.p[i];mutate(s,q.r);if(!facts(s)||tot(s)<Tc0-6)continue;Viol w1=worst(N,s,E,q.lam[i]);if(w1.v>=w0.v){if(w1.v>w0.v+1e-4)q.age[i]=0;w0=w1;q.p[i]=s;}}
      q.age[i]++;q.v[i]=w0.v;q.mx=max(q.mx,(double)w0.v);float L=w0.v+MARG;if(L<=0||w0.way==3)continue;q.cnt++;q.sum+=max(0.f,w0.v);float gr=min(L*(float)GA,.5f)+.1f;
      feat(w0.e.t,f);float V1=N.val(f,j,h);if(j>=0)N.grad(f,j,h,gr,&q.g[0]);
      if(w0.way==0){feat(q.p[i],f);N.val(f,j,h);if(j>=0)N.grad(f,j,h,-gr,&q.g[0]);else{ /* V is 0 before: lift the best piece */ float bs=-1e9;int bj=0;for(int jj=0;jj<J;jj++){float s_=0;for(int k=0;k<NF;k++)s_+=N.p[jj*NF+k]*f[k];if(s_>bs){bs=s_;bj=jj;}}N.grad(f,bj,h,-gr,&q.g[0]);}}}};
  while(el<secs){it++;el=chrono::duration<double>(chrono::steady_clock::now()-t0).count();double fr=el/secs;vector<thread>th;for(int t=0;t<TH;t++)th.emplace_back(work,t,fr);for(auto&x:th)x.join();
    double L=lr*pow(ev("END",.01),fr);long cn=0;double su=0,mx=-9;for(auto&q:w){cn+=q.cnt;su+=q.sum;mx=max(mx,q.mx);}
    for(int i=0;i<P;i++){double g=0;for(auto&q:w)g+=q.g[i];g/=max(50L,cn);m1[i]=.9*m1[i]+.1*g;m2[i]=.999*m2[i]+.001*g*g;N.p[i]-=L*m1[i]/(1-pow(.9,it))/(sqrt(m2[i]/(1-pow(.999,it)))+1e-6)+L*1e-4*N.p[i];}
    smx=max(smx,mx);avg=.98*avg+.02*su/(TH*B);
    if(el-last>secs/12){last=el;printf("%5.0fs it %ld: worst break %.1f, mean %.3f, active %ld\n",el,it,smx*100,avg*100,cn);smx=0;fflush(stdout);
      FILE*f=fopen(a[1],"w");fprintf(f,"%d %d %d\n",J,K,NF);for(auto x:N.p)fprintf(f,"%.6g ",x);fprintf(f,"\n");fclose(f);}}
  // how it stands: the worst states now in the pool by event
  vector<Ev>E;double bk[12];St bs[12];fill(bk,bk+12,-9);for(auto&q:w)for(int i=0;i<PER;i++){Viol z=worst(N,q.p[i],E,q.lam[i]);if(z.way!=3&&z.v>bk[z.e.kind]){bk[z.e.kind]=z.v;bs[z.e.kind]=q.p[i];}}
  static const char*EN[]={"tick","l","h","a","r","e","6","8","k","P","O"};for(int k=0;k<9;k++)if(bk[k]>0){St&s=bs[k];Viol z=worst(N,s,E,5);printf("%s %.1f way%d V=%.0f>%.0f T=%d |",EN[k],bk[k]*100,z.way,z.V0*100,z.V1*100,tot(s));for(int x=0;x<5;x++)printf(" %c%d-%d%s",EN[x+1][0],s[cl+x],s[pl+x],s[fl+x]?"":"~");printf(" n%d %d %d %d w%d+%d 6:%d/%d 8:%d/%d v%d f%d%d%d\n",s[n],s[e1],s[e2],s[e3],s[wc],s[dc],s[T6],s[i6],s[T8],s[i8],s[v],s[f6],s[f8],s[fk]);}
}
