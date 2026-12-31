// hinge.h: the quantities from which the terms of a room are made: a term is max(0, a.B + t), a with few small whole numbers. BN: names, in the order of base().
#include <string>
static const char*BN[]={"l","h","a","r","e","L","H","A","R","E","z1","z2","z3","q1","q2","q3","s1","s2","s3","S1","S2","S3","D1","D2","D3","mn","mx","v6","v8","ee","eh","belt","w","late","ba","T","40cl","40ch","40ca","40cr","40ce","A10","L10","H10","i6=0","i6=1","i8=1","v","w=0","k1=k2","k2=k3","k1=0","k2=0","k3=0","cx=cn","h>r","r>h"};
static const int NB=57;
static void base(const St&s,double*g){int m=0;double y[5],yr[5],v6=R6(s,1)/11.-1+s[f6],v8=R8(s,1)/11.-1+s[f8];for(int x=0;x<5;x++){double r=40*s[cl+x]-s[pl+x]-1+s[fl+x];yr[x]=r;y[x]=max(r,(double)s[fl+x]-1);}
  for(int x=0;x<5;x++)g[m++]=y[x];for(int x=0;x<5;x++)g[m++]=yr[x];double z[3]={y[1],y[3],y[4]};sort(z,z+3);for(double t:z)g[m++]=t;z[0]=yr[1];z[1]=yr[3];z[2]=yr[4];sort(z,z+3);for(double t:z)g[m++]=t;
  int I[3]={1,3,4};double Q[3];int k_[3];for(int i=0;i<3;i++){Q[i]=yr[I[i]]-v8;k_[i]=Q[i]<=0?0:(int)ceil(Q[i]/40-1e-9);}int o_[3]={0,1,2};sort(o_,o_+3,[&](int a,int b){return k_[a]<k_[b]||(k_[a]==k_[b]&&Q[a]>Q[b]);});for(int i=0;i<3;i++)g[m++]=yr[I[o_[i]]];
  double mnh=min(yr[1],yr[3]),mxh=max(yr[1],yr[3]);for(int k=0;k<2;k++){double a=mnh,b_=mxh-40;if(k){if(b_>=a)b_-=40;else a-=40;}double w[3]={a,b_,yr[4]};sort(w,w+3);for(double t:w)g[m++]=t;}
  g[m++]=mnh;g[m++]=mxh;g[m++]=v6;g[m++]=v8;double nx=s[wc]?0:max(0,(39-s[dc])/5),e=(s[n]?s[e1]+s[fk]:14+nx)-1;int d=10-s[cl];g[m++]=e;g[m++]=d<s[n]?s[e1+d]+s[fk]-1:13+nx+5*(d-s[n]);
  g[m++]=40*s[n];g[m++]=40*s[wc]+s[dc];g[m++]=late(s)+s[fk]-1;g[m++]=40*max(0,s[n]-d);g[m++]=tot(s)-1200;for(int x=0;x<5;x++)g[m++]=40*s[cl+x];
  g[m++]=s[ca]==10;g[m++]=s[cl]==10;g[m++]=s[ch]==10;g[m++]=s[i6]==0;g[m++]=s[i6]==1;g[m++]=s[i8]==1;g[m++]=s[v];g[m++]=s[wc]==0;g[m++]=k_[o_[0]]==k_[o_[1]];g[m++]=k_[o_[1]]==k_[o_[2]];for(int i=0;i<3;i++)g[m++]=k_[o_[i]]==0;
  int cx=max({s[ch],s[cr],s[ce]}),cn=min({s[ch],s[cr],s[ce]});g[m++]=cx==cn;g[m++]=s[ch]>s[cr];g[m++]=s[cr]>s[ch];}
