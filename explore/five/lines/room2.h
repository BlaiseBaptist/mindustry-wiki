// debts by looking ahead: 8's next M turns (each to the smelter with least coal, ties at worst, from the one with most), nothing new coming in; A until 6; L until the belt.
static const int M8=5;
static double turns8(double*q,int m,double x0){ // q: stock at the moment of the next turn if all work (may be below 0: idle already)
  // idle so far is counted when q<0: the smelter stood still -q (stock back to 0)
  double idle=0;double y[3];int cn[3];for(int i=0;i<3;i++){double lost=q[i]<0?-q[i]:0;idle+=lost;y[i]=max(q[i],0.);cn[i]=(int)ceil(y[i]/40-1e-9);}
  if(m==0)return idle;int lo=min({cn[0],cn[1],cn[2]}),hi=max({cn[0],cn[1],cn[2]});double best=0;
  if(hi==lo){double z[3];for(int i=0;i<3;i++)z[i]=y[i]-11;return hi==0?idle:idle+turns8(z,m-1,x0);}
  for(int i=0;i<3;i++)if(cn[i]==lo)for(int j=0;j<3;j++)if(j!=i&&cn[j]==hi){double z[3];for(int k=0;k<3;k++)z[k]=y[k]-11;z[i]+=40;z[j]-=40;best=max(best,turns8(z,m-1,x0));}
  return idle+best;}
static double room(const St&s){double y[5],v6=R6(s,1)/11.-1+s[f6],v8=R8(s,1)/11.-1+s[f8];for(int x=0;x<5;x++)y[x]=40*s[cl+x]-s[pl+x]-1+s[fl+x];
  double q[3]={y[1]-v8,y[3]-v8,y[4]-v8};double nx=s[wc]?0:max(0,(39-s[dc])/5),e=(s[n]?s[e1]+s[fk]:14+nx)-1;
  return turns8(q,M8,0)+max(0.,v6+17*(1-s[v])-max(y[2],s[fa]-1.))+max(0.,e-max(y[0],s[fl]-1.));}
