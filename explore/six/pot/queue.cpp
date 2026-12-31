// One group of N smelters behind a set unloader that always has a giver with 3 or more. Checks, update by update, that
//   V = 3u(u+1) - z(6-k)   (u: unsafe smelters, z: smelters at 0, k: ticks to the next step, at most 6)
// falls by z in every tick and never rises, and that safe smelters stay safe: at 2 or more, or at 1 with k + 6 (others ahead in the queue or unsafe) < r.
// Assumes that a smelter at 0 has r = 39 (it got there by finishing a craft). usage: queue N SAMPLES SEED [SPAN: ticks a step takes, 6]
#include <bits/stdc++.h>
using namespace std; int N,SP=6; struct G{int x[4],r[4],q[4],k;bool f[4];};
bool inv(const G&g){for(int p=0;p<N;p++){int i=g.q[p];if(g.x[i]==0&&(g.f[i]||g.r[i]!=39))return false;if(g.f[i]&&g.x[i]==1){int n=0;for(int m=0;m<N;m++)if(m!=p&&(m<p||!g.f[g.q[m]]))n++;if(g.k+SP*n>=g.r[i])return false;}}return true;}
int V(const G&g){int u=0,z=0;for(int i=0;i<N;i++){u+=!g.f[i];z+=!g.x[i];}return 3*u*(u+1)-z*(6-g.k);}
int main(int c,char**v){N=atoi(v[1]);long S=atol(v[2]);mt19937 R(atoi(v[3]));if(c>4)SP=atoi(v[4]);long ok=0,bad=0,moves=0;int mx=0,mn=99;
 for(long s=0;s<S;s++){G g;for(int i=0;i<N;i++){g.x[i]=R()%4;g.r[i]=g.x[i]?R()%40:39;g.q[i]=i;g.f[i]=g.x[i]>=2?true:g.x[i]==1&&R()%2;}shuffle(g.q,g.q+N,R);g.k=R()%7;if(!inv(g))continue;ok++;int V0=V(g);mx=max(mx,V0);mn=min(mn,V0);
  auto chk=[&](const G&h,int cost,const char*w){moves++;if(!inv(h)||V(h)+cost>V0){if(bad++<3)printf("breaks at %s: V %d -> %d, cost %d, inv %d\n",w,V0,V(h),cost,inv(h));}};
  if(g.k>0){G h=g;h.k--;int z=0;bool can=true;for(int i=0;i<N;i++){if(!g.x[i])z++;else if(!g.r[i])can=false;else h.r[i]--;}if(can)chk(h,z,"tick");}
  for(int i=0;i<N;i++)if(g.x[i]&&!g.r[i]){G h=g;h.x[i]--;h.r[i]=39;chk(h,0,"craft");if(g.x[i]==3)h.x[i]=3,chk(h,0,"craft high");}
  if(g.k==0){int lo=9,a=-1;for(int p=0;p<N;p++)if(g.x[g.q[p]]<lo){lo=g.x[g.q[p]];a=g.q[p];}for(int gi=-1;gi<N;gi++){if(gi>=0&&(gi==a||g.x[gi]!=3))continue;for(int d=0;d<2;d++)for(int k2=5;k2<=6;k2++){G h=g;h.x[a]=min(3,h.x[a]+1);h.f[a]=true;if(gi>=0)h.x[gi]-=d;h.k=k2;int m=0;for(int p=0;p<N;p++)if(g.q[p]!=a&&g.q[p]!=gi)h.q[m++]=g.q[p];h.q[m++]=a;if(gi>=0)h.q[m++]=gi;chk(h,0,"step");}}}
 }printf("N %d span %d: %ld states, %ld moves, %ld broken, V from %d to %d\n",N,SP,ok,moves,bad,mn,mx);}
