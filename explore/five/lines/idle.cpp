// idle.cpp: how many smelter-ticks can still be lost for want of sand from any state, while the print holds at least MIN of sand (ticks of work)?
// A beam over hostile runs of the model (core.cpp): any rate 0..5 in each tick, any order of updates, any luck. With NET=1 it counts how much L rises (rate less work) instead. Usage: idle MIN SECONDS SEED [SMELTER 0..4: count only its loss] [TICKS]
#include "core.cpp"
#include <cstdio>
#include <cstdlib>
#include <ctime>
struct B{St s,s0;int lost;double key;};
static bool NET=getenv("NET");static int ITEM=0; // 0 sand, 1 coal, 2 both (coal then at least MINC)
static int coal(const St&s){int a=40*(s[n]+s[wc])+s[dc];for(int x=0;x<5;x++)a+=40*s[cl+x]-s[pl+x];return a;}
static int stock(const St&s){if(ITEM==1)return coal(s);int a=20*(s[o]+s[q]+s[ws])+s[ds];for(int x=0;x<5;x++)a+=20*s[sl+x]-s[pl+x];return a;}
int main(int c,char**a){int MIN=atoi(a[1]);double secs=atof(a[2]);Rng r{(uint64_t)atoi(a[3])};int only=c>4?atoi(a[4]):-1,LEN=c>5?atoi(a[5]):260;int W=3000;if(getenv("ITEM"))ITEM=atoi(getenv("ITEM"));int MINC=getenv("MINC")?atoi(getenv("MINC")):0;B best;best.lost=-1;clock_t t0=clock();vector<Ev>ev;long runs=0;
  while((clock()-t0)/(double)CLOCKS_PER_SEC<secs){runs++;vector<B>P;int full=ITEM==2?0:r.below(3);
    for(int t=0;t<400000&&(int)P.size()<W;t++){B z;rnd(z.s,r);for(int f=fl;f<V;f++)z.s[f]=1;if(full)for(int x=0;x<5;x++)z.s[(ITEM?sl:cl)+x]=full==1?10:5+r.below(6);z.s[Lg]=0;if(only>=0&&r.below(4)){int I=ITEM==1?cl:sl;z.s[I+only]=r.below(2);if(z.s[I+only]<=(ITEM==1?0:1))z.s[pl+only]=0;if(r.below(2))z.s[T6]=r.below(6);if(r.below(2))z.s[T8]=r.below(6);if(r.below(2)){z.s[I]=10;z.s[I+2]=only==2?z.s[I+2]:10;}if(r.below(3)==0)z.s[o]=z.s[q]=z.s[ws]=z.s[n]=z.s[e1]=z.s[e2]=z.s[e3]=z.s[wc]=0;}if(stock(z.s)<MIN||stock(z.s)>MIN+300||(ITEM==2&&coal(z.s)<MINC))continue;z.s0=z.s;z.lost=0;P.push_back(z);}
    if(P.empty())break;int mode=r.below(3);
    for(int tick=0;tick<LEN;tick++){vector<B>N;for(auto&p:P)for(int k=0;k<5;k++){B z=p;int lam=mode==0?0:mode==1?5:r.below(6);
        ev.clear();succ(z.s,ev,lam);z.s=ev[r.below(ev.size())].t;bool ok=true;
        for(int j=0;j<10&&ok;j++){ev.clear();succ(z.s,ev,lam);if(ev.empty()){ok=false;break;}int kinds[12],nk=0;for(auto&e:ev){bool h=false;for(int i=0;i<nk;i++)h|=kinds[i]==e.kind;if(!h)kinds[nk++]=e.kind;}int kd=kinds[r.below(nk)];vector<int>w;for(int i=0;i<(int)ev.size();i++)if(ev[i].kind==kd)w.push_back(i);
          Ev&e=ev[w[r.below(w.size())]];if(!NET&&kd>=1&&kd<=5&&e.gain==0&&(ITEM==2?!(kd==1&&z.s[sl]<2):ITEM==1?z.s[cl+kd-1]<1:z.s[cl+kd-1]>=1)&&(only<0||only==kd-1))z.lost++;z.s=e.t;}
        if(!ok||stock(z.s)<MIN||(ITEM==2&&coal(z.s)<MINC))continue;int lo=0;for(int x=0;x<5;x++)if(only<0||only==x)lo+=(ITEM==1?0:max(0,60-(20*z.s[sl+x]-z.s[pl+x])))+(ITEM?max(0,60-(40*z.s[cl+x]-z.s[pl+x])):0);if(NET)z.lost=z.s[Lg];z.key=z.lost+lo*.05+r.below(100)*.03;N.push_back(z);if(z.lost>best.lost)best=z;}
      if(N.empty())break;if((int)N.size()>W){nth_element(N.begin(),N.begin()+W,N.end(),[](const B&x,const B&y){return x.key>y.key;});N.resize(W);}P.swap(N);}}
  auto say=[](const St&s){static const char*X="lhare";for(int x=0;x<5;x++)printf("%c%d-%d ",X[x],s[sl+x],s[pl+x]);printf("o%d q%d ws%d ds%d b%d u%d T6=%d/%d T8=%d/%d v%d",s[o],s[q],s[ws],s[ds],s[b],s[u],s[T6],s[i6],s[T8],s[i8],s[v]);};
  printf("%d %c: lost %d in %ld beams | from ",MIN,only<0?42:"lhare"[only],best.lost,runs);say(best.s0);printf(" | to ");say(best.s);printf(" | coal ");for(int x=0;x<5;x++)printf("%d>%d ",best.s0[cl+x],best.s[cl+x]);printf("belt %d+%d>%d+%d\n",best.s0[n],best.s0[wc],best.s[n],best.s[wc]);}
