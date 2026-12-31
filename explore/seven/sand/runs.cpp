// Random and hostile runs of the sand model (model.py) of two(); after every single visit the whole invariant (inv.py with FORM, SHIFT 60, and both source tables) is evaluated.
// usage: runs SEED SECONDS
#include <bits/stdc++.h>
using namespace std; typedef int I;
struct S{I n[7],p[7],f[7];I o,ws,ds,bo,P,t,L,bl,Q,k[2],m[2],lag,fu[2],fP,fO,fL,fQ;};
enum{a_,b_,c_,d_,e_,f_,g_};
const int GN=32;vector<array<int,3>> AD;vector<array<int,10>> BE;map<array<int,11>,int> z1,z2,zn;const int INF=1e9;
int WB[10][3]={{1,0,0},{0,1,0},{1,1,0},{2,0,1},{0,2,1},{2,2,1},{0,0,1},{1,0,1},{0,1,1},{1,1,1}};
void load(){AD.assign(6*3*32*27,{INF,INF,INF});BE.assign(576,{});for(auto&x:BE)x.fill(INF);FILE*f=fopen("ad_table.txt","r");int z,a,b,c;while(fscanf(f,"%d%d%d%d",&z,&a,&b,&c)==4)AD[z]={a,b,c};fclose(f);
  f=fopen("be_table.txt","r");while(fscanf(f,"%d",&z)==1)for(int w=0;w<10;w++)if(fscanf(f,"%d",&BE[z][w])!=1)exit(1);fclose(f);
  f=fopen("z_tables.txt","r");char w[4];while(fscanf(f,"%3s",w)==1){array<int,11>k;int v;for(int&x:k)if(fscanf(f,"%d",&x)!=1)exit(1);if(fscanf(f,"%d",&v)!=1)exit(1);(w[0]=='1'?z1:w[0]=='2'?z2:zn)[k]=v;}fclose(f);}
long nfull=0,ntot=0;int minslack[12];
const char* check(const S&s){ntot++;int y[7],U=0,un=0;for(int x=0;x<7;x++){y[x]=20*s.n[x]-s.p[x]-(1-s.f[x]);U+=y[x];un+=1-s.f[x];}int lag=s.lag-un;
  int phO=s.fO?(s.bo?10:0):(s.bo?(s.o>=1?20:0):10);int W=20*(s.o+s.ws)+s.ds,pi=W+20*s.P,kU=s.k[0]-1+s.fu[0],kV=s.k[1]-1+s.fu[1],Us=s.m[0]+s.fu[0],Vs=s.m[1]+s.fu[1];
  int T=U+20*(s.L+s.Q);if(lag>T+pi)return "count";
  if(lag>1630)return "z0";const int F=64043;
  auto ln=[&](int K,int wc,int wf,int wg,int al,int be){long e=40L*lag+al*kU+be*kV-40*y[c_];for(int i=0;i<2;i++){int w=i?wg:wf,x=i?g_:f_,q=i?kV:kU;if(w>=30)e-=w*y[x];else e+=-w*min({y[x],y[c_]+63,148})+(40-w)*max(0,q-y[x]+20);}return e<=K;};
  if(40*lag-40*y[f_]+40*kU>F||40*lag-40*y[g_]+40*kV>F||40*lag-40*y[c_]+40*kU>F)return "F,G,C";
  if(40*lag-40*(y[f_]+y[g_])+40*(kU+kV)>62086)return "FG";if(!ln(58430,40,40,40,72,72))return "S3";if(!ln(59904,40,40,10,72,18))return "UP";if(!ln(59904,40,10,40,18,72))return "VP";
  if(lag-y[a_]+kU>1601||lag-y[d_]+kU>1601||lag-y[b_]+kV>1601||lag-y[e_]+kV>1601)return "source line";
  auto okf=[&](int e,int u){return (y[b_]>=e&&y[e_]>=e)||(Vs>=u&&y[b_]>=e-20&&y[e_]>=e-20&&y[b_]+y[e_]>=2*e-20);};
  if(s.Q==10&&((s.bl==1&&!s.fL)||(s.fQ&&s.bl==s.fL))&&!(s.fQ?okf(160,5):okf(159,4)))return "BF";
  int q_=s.Q==10?(s.n[b_]==10&&s.n[e_]==10?2:1):0,u_=min(2,Us),r_=min(2,20-s.n[a_]-s.n[d_]),l_=min(2,10-s.L);
  if(pi<60||lag<=T+z1[{u_,q_,s.fQ,r_,l_,s.bl,s.fL,s.fP,min(4,s.P),s.bo,s.fO}])return 0;
  nfull++;
  if(lag>T+20*s.P+phO+242+z2[{u_,q_,s.fQ,r_,l_,s.bl,s.fL,s.fP,min(2,10-s.P),s.bo,s.fO}])return "W";
  int far=y[a_]+y[d_]+y[c_]+y[f_]+y[g_];
  if(2*(y[b_]+y[e_]+20*(s.L+s.Q))+far+4*Vs<1650-zn[{s.t,s.n[a_]==10,s.n[d_]==10,l_,s.Q==10,s.bl,s.fL,s.fP,min(3,s.P),s.bo,s.fO}])return "N2";
  {int g=min(20*s.P+phO,60)/10*2+s.fP,na=s.n[a_],nd=s.n[d_],A=y[a_],D=y[d_],pa=20*na-A,pd=20*nd-D,la=max(0,na-8),ld=max(0,nd-8);auto&r=AD[((Us*3+s.t)*GN+g)*27+(la*3+ld)*3+(pa-pd>=30?2:pd-pa>=30?0:1)];if(A<r[0]||D<r[1]||A+D<r[2])return "AD";
   if(Us==0&&(na<7||nd<7||na+nd<15))return "AD promise";}
  {int H=max(0,min(100,far-900));auto&r=BE[((((Vs*3+min(2,s.Q))*4+min(3,s.L))*2+s.fQ)*2+s.bl)*2+s.fL];for(int w=0;w<10;w++)if(WB[w][0]*y[b_]+WB[w][1]*y[e_]+WB[w][2]*H<r[w])return "BE";
   if(Vs==0&&!(max(s.n[b_],s.n[e_])>=8&&min(s.n[b_],s.n[e_])>=5&&(min(s.n[b_],s.n[e_])>=7||far>900)))return "BE promise";}
  return 0;}
void show(const S&s){for(int x=0;x<7;x++)printf("%c%d/%d%s ",'a'+x,s.n[x],s.p[x],s.f[x]?"":"*");printf("o%d ws%d ds%d bo%d P%d t%d L%d bl%d Q%d kU%d mU%d kV%d mV%d lag%d f%d%d%d%d%d%d\n",s.o,s.ws,s.ds,s.bo,s.P,s.t,s.L,s.bl,s.Q,s.k[0],s.m[0],s.k[1],s.m[1],s.lag,s.fu[0],s.fu[1],s.fP,s.fO,s.fL,s.fQ);}
int main(int ac,char**av){load();mt19937_64 R(atoi(av[1]));double T=atof(av[2]);auto rnd=[&](int n){return (int)(R()%n);};auto t0=chrono::steady_clock::now();long runs=0,starts=0;int maxlag=0;nfull=0;
  while(chrono::duration<double>(chrono::steady_clock::now()-t0).count()<T){runs++;int len0=0;S s;memset(&s,0,sizeof s);s.k[0]=1+rnd(11);s.k[1]=1+rnd(11);s.bo=rnd(2);s.bl=rnd(2);s.t=rnd(3);for(int x=0;x<7;x++)s.f[x]=1;s.fu[0]=s.fu[1]=s.fP=s.fO=s.fL=s.fQ=1;
    if(ac>3){long nf;int tries=0;do{for(int x=0;x<7;x++){int top=x<2||x==3||x==4?6:0;s.n[x]=top+rnd(11-top);if(rnd(3)==0&&top)s.n[x]=10;s.p[x]=s.n[x]>=2?rnd(40):0;}s.L=rnd(2)?10-rnd(4):rnd(11);s.Q=rnd(2)?10-rnd(3):rnd(11);s.P=rnd(11);s.o=rnd(4)?10:rnd(11);s.ws=s.o==10?rnd(6):0;s.ds=s.ws==5?0:rnd(20);
        s.k[0]=1+rnd(11);s.k[1]=1+rnd(11);s.m[0]=min(s.k[0]-1,rnd(5));s.m[1]=min(s.k[1]-1,rnd(5));int T=20*(s.L+s.Q);for(int x=0;x<7;x++)T+=20*s.n[x]-s.p[x];s.lag=T+rnd(330)-10;if(s.lag<900||s.lag>1640)continue;nf=nfull;if(!check(s)&&nfull>nf){starts++;break;}}while(1);len0=5+rnd(120);}
    int pol=rnd(6),stall=rnd(3)?0:1+rnd(60),slow=rnd(4)?0:rnd(8),other=rnd(100),late=rnd(4)?1:0,ord=rnd(4),burst=rnd(3);int len=ac>3?len0:2000+rnd(30000);int per=1+rnd(400),off=rnd(400);
    for(int tk=0;tk<len;tk++){ if(rnd(500)==0){other=rnd(100);late=rnd(2);ord=rnd(4);pol=rnd(6);}
      int lam=burst==0?7:burst==1?max(0,7-slow):((tk+off)/per%2?7:rnd(8));if(lam<0)lam=0;
      {bool due=s.ds+lam>=20;int w,d;if(rnd(3)||1&&rnd(2)){w=due?s.ws+1:s.ws;d=due?s.ds+lam-20:s.ds+lam;}else{w=s.ws+1;d=due?s.ds+lam-20:0;}
        int kk=min(w,10-s.o);w-=kk;s.o+=kk;s.ws=min(5,w);s.ds=w>=5?0:d;s.lag+=lam;for(int x=0;x<7;x++)s.f[x]=0;s.fu[0]=s.fu[1]=s.fP=s.fO=s.fL=s.fQ=0;}
      if(auto r=check(s)){printf("FAILS %s after a tick: ",r);show(s);return 1;}
      int od[13];for(int i=0;i<13;i++)od[i]=i;if(ord<2)shuffle(od,od+13,R);else if(ord==2)reverse(od,od+13);
      S before=s;
      for(int i=0;i<13;i++){int v=od[i];S b=s;
        if(v<7){s.f[v]=1;if(s.n[v]>=2&&!(s.lag<=1280&&stall&&rnd(100)<stall)){s.lag--;if(s.p[v]==39){s.p[v]=0;s.n[v]-=2;}else s.p[v]++;}}
        else if(v<9){int u=v-7;int*W;static int wu[2][4]={{a_,c_,d_,f_},{b_,c_,e_,g_}};W=wu[u];s.fu[u]=1;int&K=s.k[u],&M=s.m[u];int hi=0,lo=99;for(int j=0;j<4;j++){hi=max(hi,s.n[W[j]]);lo=min(lo,s.n[W[j]]);}
          bool any=hi>=1&&lo<10; // two different ends, one with sand and one with room
          {any=false;for(int i1=0;i1<4;i1++)for(int j=0;j<4;j++)if(i1!=j&&s.n[W[i1]]>=1&&s.n[W[j]]<10)any=true;}
          bool none=!any||hi==lo;
          if(K>1&&(M>0||(late?1:rnd(100)<70))){if(M==0&&K>=6&&rnd(100)<other){K--;M=4;}else{K--;M=max(0,M-1);}}
          else if(M==0&&none){K=11;M=rnd(2)?4:0;}else if(M>0&&!any){K=11;M--;}
          else if(M==0){int bx=-1,by=-1,sx=0,sy=0;for(int j=0;j<4;j++){int x=W[j],yy=20*s.n[x]-s.p[x];int r=pol<4?yy*8+rnd(8):rnd(1000);if(s.n[x]==hi&&(bx<0||r<sx)){bx=x;sx=r;}if(s.n[x]==lo&&(by<0||(pol%2?r>sy:r<sy))){by=x;sy=r;}}
            s.n[bx]--;s.n[by]++;K=11;M=4;}
          else {/* K==1 with rest left: the model has no such event */ printf("no event: ");show(s);return 1;}
        }else if(v==9){s.fP=1;bool room[3]={s.n[d_]<10,s.n[a_]<10,s.L<10};if(s.P>=1)for(int j=0;j<3;j++){int i1=(s.t+j)%3;if(room[i1]){s.P--;if(i1==0)s.n[d_]++;else if(i1==1)s.n[a_]++;else s.L++;s.t=(i1+1)%3;break;}}}
        else if(v==10){s.fO=1;if(s.bo&&s.o>=1&&s.P<10){s.o--;s.P++;}s.bo^=1;}
        else if(v==11){s.fL=1;if(s.bl&&s.L>=1&&s.Q<10){s.L--;s.Q++;}s.bl^=1;}
        else{s.fQ=1;if(s.Q>=1){if(s.n[e_]<10){s.n[e_]++;s.Q--;}else if(s.n[b_]<10){s.n[b_]++;s.Q--;}}}
        if(auto r=check(s)){printf("FAILS %s, visit %d\n",r,v);show(b);show(s);return 1;}
      }
      maxlag=max(maxlag,s.lag);
    }}
  printf("seed %s: %ld runs, %.2e states, %.1f%% of them in the full mode, largest lag %d, no failure\n",av[1],runs,(double)ntot,100.*nfull/ntot,maxlag);}
