// settle.cpp: from any state with at least MINS of sand and MINC of coal, how low can each quantity still be pushed T ticks later? Hostile beam runs of
// core.cpp (it can miss worse ones). SLOW=1: slow supply. Usage: settle MINS MINC QUANTITY SECONDS SEED ; prints the least value met in ticks 0-19, 20-39, ...
#include "core.cpp"
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <map>
#include <string>
static int sand(const St&s){int a=20*(s[o]+s[q]+s[ws])+s[ds];for(int x=0;x<5;x++)a+=20*s[sl+x]-s[pl+x];return a;}
static int coal(const St&s){int a=40*(s[n]+s[wc])+s[dc];for(int x=0;x<5;x++)a+=40*s[cl+x]-s[pl+x];return a;}
static double Y(const St&s,int k,int x){return (k?40*s[cl+x]:20*s[sl+x])-s[pl+x];}
static double val(const St&s,const string&Q){int k=Q[1]=='c';int b=k?cl:sl;int h=s[b+1],r=s[b+3],e=s[b+4];int x=string("lhare").find(Q[0]);
  if(Q.size()==2)return Y(s,k,x);                                    // hs, ac ...: stock of a smelter less progress
  if(Q=="as-")return Y(s,0,2)-R6(s,0)/11.; if(Q=="ac-")return Y(s,1,2)-R6(s,1)/11.; // less the wait for the unloader
  if(Q=="rs-")return Y(s,0,3)-R8(s,0)/11.; if(Q=="rc-")return Y(s,1,3)-R8(s,1)/11.;
  if(Q=="hrs")return min(h,r); if(Q=="hrc")return min(h,r);
  if(Q=="3s"||Q=="3c")return 0; if(Q=="sums")return Y(s,0,1)+Y(s,0,3)+Y(s,0,4); if(Q=="sumc")return Y(s,1,1)+Y(s,1,3)+Y(s,1,4); return 0;}
static bool SLOW=getenv("SLOW"); // supply only when a stock is near its least
struct B{St s;double key;};
int main(int c,char**a){int MS=atoi(a[1]),MC=atoi(a[2]);string Q=a[3];double secs=atof(a[4]);Rng r{(uint64_t)atoi(a[5])};const int W=1500,LEN=200;double low[10];St at[10];for(auto&x:low)x=1e9;vector<Ev>ev;clock_t t0=clock();int runs=0;
  while((clock()-t0)/(double)CLOCKS_PER_SEC<secs){runs++;vector<B>P;for(int t=0;t<200000&&(int)P.size()<W;t++){B z;rnd(z.s,r);for(int f=fl;f<V;f++)z.s[f]=1;if(sand(z.s)<MS||coal(z.s)<MC)continue;P.push_back(z);}
    int from=20*r.below(10),mode=r.below(4);
    for(int tick=0;tick<LEN;tick++){vector<B>N;for(auto&p:P)for(int k=0;k<4;k++){B z=p;int lam=SLOW?((sand(z.s)>MS+20+20*mode&&coal(z.s)>MC+20+20*mode)?0:5):mode==0?0:mode==1?5:mode==2?r.below(6):(sand(z.s)>MS+60&&coal(z.s)>MC+60?0:5);bool ok=true;ev.clear();succ0(z.s,ev,lam);z.s=ev[r.below(ev.size())].t;
        for(int j=0;j<10;j++){ev.clear();succ0(z.s,ev,lam);int ks[12],nk=0;for(auto&e:ev){bool h=false;for(int i=0;i<nk;i++)h|=ks[i]==e.kind;if(!h)ks[nk++]=e.kind;}int kd=ks[r.below(nk)],m=0;for(auto&e:ev)m+=e.kind==kd;int u=r.below(m);for(auto&e:ev)if(e.kind==kd&&u--==0){z.s=St(e.t);break;}}
        if(sand(z.s)<MS||coal(z.s)<MC)continue;double y=val(z.s,Q);int g=tick/20;if(y<low[g]){low[g]=y;at[g]=z.s;}z.key=(tick>=from?-y:0)+r.below(100)*.05;N.push_back(z);}
      if(N.empty())break;if((int)N.size()>W){nth_element(N.begin(),N.begin()+W,N.end(),[](const B&x,const B&y){return x.key>y.key;});N.resize(W);}P.swap(N);}}
  printf("%-5s %d/%d (%d beams):",Q.c_str(),MS,MC,runs);for(double x:low)printf(" %.0f",x);const St&s=at[9];printf(" | last: sand l%d h%d a%d r%d e%d o%d q%d ws%d coal %d %d %d %d %d belt %d+%d\n",s[sl],s[sh],s[sa],s[sr],s[se],s[o],s[q],s[ws],s[cl],s[ch],s[ca],s[cr],s[ce],s[n],s[wc]);}
