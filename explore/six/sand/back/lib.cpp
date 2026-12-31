#define LIB
#include "back.cpp"
S mk(const int*a){S s;memset(&s,0,sizeof s);for(int i=0;i<6;i++){s.x[i]=a[i];s.p[i]=a[6+i];}s.o=a[12];s.ws=a[13];s.ds=a[14];s.bo=a[15];s.q=a[16];s.t=a[17];s.k[0]=a[18];s.u[0]=a[19];s.k[1]=a[20];s.u[1]=a[21];s.lag=a[22];for(int i=0;i<10;i++)s.f[i]=a[23+i];return s;}
extern "C"{void init(const char*f){loadK(f);} int good(const int*a){S s=mk(a);return (state_ok(s)&&facts(s)?1:0)|(state_ok(s)?2:0);} int room(const int*a){return worst(mk(a));}
int has(const int*post,const int*pr,char*nm){S a=mk(post),b=mk(pr);vector<pair<S,string>>o;pre(a,o);for(auto&z:o)if(!memcmp(&z.first,&b,sizeof(S))){strcpy(nm,z.second.c_str());return 1;}return 0;}
int npre(const int*post,int i,int*out){S a=mk(post);static vector<pair<S,string>>o;if(i==0){pre(a,o);}if(i>=(int)o.size())return 0;S&s=o[i].first;for(int j=0;j<6;j++){out[j]=s.x[j];out[6+j]=s.p[j];}int r[]={s.o,s.ws,s.ds,s.bo,s.q,s.t,s.k[0],s.u[0],s.k[1],s.u[1],s.lag};for(int j=0;j<11;j++)out[12+j]=r[j];for(int j=0;j<10;j++)out[23+j]=s.f[j];return 1;}}
