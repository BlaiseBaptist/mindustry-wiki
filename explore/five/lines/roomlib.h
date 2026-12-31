// roomlib.h: the terms that a room may be made of. V = sum c_i g_i. NAMES in the same order.
#include <string>
static vector<string> GN;static bool named=false;
static int lib(const St&s,double*g){int m=0;
#define P(nm,x) do{if(!named)GN.push_back(nm);g[m++]=(x);}while(0)

  double y[5],yr[5],v6=R6(s,1)/11.-1+s[f6],v8=R8(s,1)/11.-1+s[f8];for(int x=0;x<5;x++){double r=40*s[cl+x]-s[pl+x]-1+s[fl+x];yr[x]=r;y[x]=max(r,(double)s[fl+x]-1);}
  auto pos=[](double x){return x>0?x:0.;};auto N=[&](const char*a,double t){char b_[64];snprintf(b_,64,"%s%g",a,t);return string(named?"":b_);};
  double z[3]={y[1],y[3],y[4]};sort(z,z+3);double zr[3]={yr[1],yr[3],yr[4]};sort(zr,zr+3);double nx=s[wc]?0:max(0,(39-s[dc])/5),e=(s[n]?s[e1]+s[fk]:14+nx)-1;int d=10-s[cl];double eh=d<s[n]?s[e1+d]+s[fk]-1:13+nx+5*(d-s[n]);double la=late(s)+s[fk]-1;
  static const char*ZN[3]={"z1<","z2<","z3<"};static const char*ZC[3]={"z1<8+","z2<8+","z3<8+"};static const char*YN[5]={"l<","h<","a<","r<","e<"};
  for(int i=0;i<3;i++)for(double t:{0.,11.,22.,33.,44.,66.})P(N(ZC[i],t),pos(v8+t-z[i]));
  static const char*ZD[3]={"q1<8+","q2<8+","q3<8+"};static const char*ZS[2]={"q12<8+","q123<8+"};
  for(int i=0;i<3;i++)for(double t:{-29.,-18.,-7.,4.,15.,26.})P(N(ZD[i],t),pos(v8+t-zr[i]));
  for(double t:{-51.,-40.,-29.,-18.,-7.,4.,15.,26.,48.}){P(N(ZS[0],t),pos(v8+t-zr[0]-zr[1]));P(N(ZS[1],t),pos(v8+t-zr[0]-zr[1]-zr[2]));}
  for(double t:{-29.,-18.,-7.,4.,15.}){P(N("R<8+",t),pos(v8+t-yr[3]));P(N("E<8+",t),pos(v8+t-yr[4]));P(N("H<8+",t),pos(v8+t-yr[1]));}
  // the same debts after 6 has taken one more coal from the fuller of h and r (S), two more (D), or one from h to r or back when A is full
  {double mnh=min(yr[1],yr[3]),mxh=max(yr[1],yr[3]);static const char*W1[2]={"S1<8+","D1<8+"};static const char*W2[2]={"S2<8+","D2<8+"};static const char*W3[2]={"S3<8+","D3<8+"};
   for(int k=0;k<2;k++){double a=mnh,b_=mxh-40;if(k){if(b_>=a)b_-=40;else a-=40;}double w[3]={a,b_,yr[4]};sort(w,w+3);
     for(double t:{-29.,-18.,-7.,0.,4.,11.,22.,33.,44.})P(N(W1[k],t),pos(v8+t-w[0]));for(double t:{0.,11.,22.,33.,44.})P(N(W2[k],t),pos(v8+t-w[1]));for(double t:{11.,22.,33.,44.})P(N(W3[k],t),pos(v8+t-w[2]));}}
  // s1 s2 s3: h r e in the order in which 8 may take them at worst: by the coal they will have at its turn, and of equal ones the fullest first
  {int I[3]={1,3,4};double Q[3];int k_[3];for(int i=0;i<3;i++){Q[i]=yr[I[i]]-v8;k_[i]=Q[i]<=0?0:(int)ceil(Q[i]/40-1e-9);}int o_[3]={0,1,2};sort(o_,o_+3,[&](int a,int b){return k_[a]<k_[b]||(k_[a]==k_[b]&&Q[a]>Q[b]);});
   static const char*ZT[3]={"s1<8+","s2<8+","s3<8+"};static const char*ZU[3]={"t1<8+","t2<8+","t3<8+"};
   for(int i=0;i<3;i++){double q=Q[o_[i]],w_=y[I[o_[i]]]-v8;for(double t:{-29.,-18.,-7.,0.,4.,11.,22.,33.,44.})P(N(ZT[i],t),pos(t-q));for(double t:{0.,11.,22.,33.})P(N(ZU[i],t),pos(t-w_));P(string("k")+char('1'+i)+"=0",k_[o_[i]]==0);P(string("k")+char('1'+i)+"=1",k_[o_[i]]==1);P(string("k")+char('1'+i)+"=2",k_[o_[i]]==2);}
   P("k1=k2",k_[o_[0]]==k_[o_[1]]);P("k2=k3",k_[o_[1]]==k_[o_[2]]);}
  for(double t:{-6.,0.,6.,17.,40.})P(N("a<6+",t),pos(v6+t-y[2]));for(double t:{-23.,-12.,-1.,10.})P(N("A<6+",t),pos(v6+t-yr[2]));
  for(double t:{0.,6.,12.,20.,30.})P(N("l<e+",t),pos(e+t-y[0]));
  for(double t:{0.,8.,16.})P(N("h<e+",t),pos(e+t-y[1]));
  for(double t:{0.,8.,16.}){P(N("h<H+",t),pos(eh+t-y[1]));P(N("h<H8+",t),pos(min(eh,v8)+t-y[1]));}
  for(int i=0;i<3;i++)for(double t:{10.,20.,40.,60.,80.,120.,160.,240.})P(N(ZN[i],t),pos(t-z[i]));
  for(int x=0;x<5;x++)for(double t:{20.,40.,60.,80.,120.,200.,280.,360.})P(N(YN[x],t),pos(t-y[x]));
  double X=z[0]+z[1]+z[2],hr=y[1]+y[3],ba=40*max(0,s[n]-(10-s[cl])),be=40*s[n],w=40*s[wc]+s[dc],mn=min(y[1],y[3]),mx=max(y[1],y[3]);
  for(double t:{40.,80.,120.,160.,200.,240.,320.,400.,600.}){P(N("X<",t),pos(t-X));P(N("Xb<",t),pos(t-X-ba));P(N("Xbw<",t),pos(t-X-be-w));P(N("hr<",t),pos(t-hr));P(N("hrb<",t),pos(t-hr-ba));P(N("z12<",t),pos(t-z[0]-z[1]));P(N("hra<",t),pos(t-hr-y[2]));P(N("hrab<",t),pos(t-hr-y[2]-ba));}
  for(double t:{0.,11.,22.,40.,80.}){P(N("z12<8+",t),pos(v8+t-z[0]-z[1]));P(N("X<8+",t),pos(v8+t-X));P(N("hr<8+",t),pos(v8+t-hr));P(N("hr<6+",t),pos(v6+t-hr));P(N("mx<6+",t),pos(v6+t-mx));P(N("mx<8+",t),pos(v8+t-mx));P(N("mn<6+",t),pos(v6+t-mn));}
  for(double t:{40.,80.,120.,160.}){P(N("mx<",t),pos(t-mx));P(N("mn<",t),pos(t-mn));}
  int ch_=s[ch],cr_=s[cr],ce_=s[ce],lo=min({ch_,cr_,ce_}),hi=max({ch_,cr_,ce_});
  P("A10",s[ca]==10);P("A9",s[ca]>=9);P("L10",s[cl]==10);P("H10",s[ch]==10);P("h=r",ch_==cr_);P("h=0",ch_==0);P("r=0",cr_==0);P("e=0",ce_==0);P("mx=1",max(ch_,cr_)==1);P("mx=0",max(ch_,cr_)==0);P("hi=1",hi==1);P("hi=2",hi==2);P("lo=0",lo==0);P("lo=1",lo==1);P("hi=lo",hi==lo);P("hi-lo=1",hi-lo==1);
  P("two0",(ch_==0)+(cr_==0)+(ce_==0)>=2);
  P("6",v6);P("8",v8);for(double t:{6.,12.,17.,28.})P(N("6<",t),pos(t-v6));for(double t:{6.,12.})P(N("8<",t),pos(t-v8));P("v",s[v]);P("i6=0",s[i6]==0);P("i6=1",s[i6]==1);P("i8=1",s[i8]==1);
  P("e1",e);P("late",la);for(double t:{7.,12.,17.})P(N("late>",t),pos(la-t));for(int k=1;k<=3;k++)P(N("n<",k),s[n]<k);P("w=0",s[wc]==0);P("w0",pos(40-w));P("w80",pos(80-w));P("w120",pos(120-w));P("w200",200-w);
  double T=tot(s);for(double t:{1200.,1240.,1280.,1320.,1400.,1500.,1600.})P(N("T<",t),pos(t-T));
  static const char*FN[]={"~l","~h","~a","~r","~e","~6","~8","~k"};for(int i=0;i<8;i++)(void)FN;
  P("L",y[0]);P("H",y[1]);P("A",y[2]);P("R",y[3]);P("E",y[4]);P("1",1);named=true;return m;}
#undef P
