static double room(const St&s){double y[5],v6=R6(s,1)/11.-1+s[f6],v8=R8(s,1)/11.-1+s[f8];for(int x=0;x<5;x++)y[x]=40*s[cl+x]-s[pl+x]-1+s[fl+x];
  auto deb=[](double v,double y){return max(0.,v+max(-max(y,0.),-29-y));};
  double z[3]={y[1],y[3],y[4]};sort(z,z+3);double L=max(0.,(s[n]?s[e1]:13)+s[fk]-1+6-y[0]);
  return deb(v6,y[2])+deb(v8,z[0])+deb(v8+11,z[1])+deb(v8+22,z[2])+L;}
