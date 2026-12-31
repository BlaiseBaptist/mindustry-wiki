// drain.cpp LH LR BL [show]: A shares its belt with what the unloader 6 takes from H and R. All reachable states of a coarse model: A always has
// silicon and offers it every 5th tick; an item blocks the belt for BL of its visits; H and R each finish one in 40 ticks of work and may stand still;
// a finished one can go to 6 for LH (LR) ticks, then it has left another way. Any order of visits in a tick.
// With RIGID=1 H and R never stand still. Is (work of H) - 40 * (items A got out) bounded? Prints the bound.
// LR below 0: R never has any (model/FiveBelt.bend), and every tick counts, not only those in which H works.
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;
int LH,LR,BL,RIGID=0;
struct S{int f,b,x,h,y,r;};
int id(S s){return ((((s.f*14+s.b)*40+s.x)*2+s.h)*40+s.y)*2+s.r;}
S un(int i){S s;s.r=i%2;i/=2;s.y=i%40;i/=40;s.h=i%2;i/=2;s.x=i%40;i/=40;s.b=i%14;s.f=i/14;return s;}
static const int perm[6][3]={{0,1,2},{0,2,1},{1,0,2},{1,2,0},{2,0,1},{2,1,0}};
void next(S s,vector<pair<int,int>>&out){map<int,int>m;
 for(int wh=RIGID;wh<2;wh++)for(int wr=RIGID;wr<2;wr++)for(int late=0;late<4;late++){ if((late&1)&&!(wh&&s.x==39))continue; if((late&2)&&!(wr&&s.y==39))continue;
  for(int p=0;p<6;p++)for(int put=0;put<3;put++){int X=s.x,Y=s.y,H=s.h,R=s.r,B=s.b,g=LR<0?1:wh;
   auto fh=[&]{if(wh&&++X==40){X=0;H=1;}};auto fr=[&]{if(wr&&++Y==40){Y=0;R=LR<0?0:1;}};
   if(!(late&1))fh(); if(!(late&2))fr(); bool ok=true;
   for(int k=0;k<3;k++){int w=perm[p][k]; if(w==0){if(s.f==0&&B==0){g-=40;B=BL;}} else if(w==1){if(put){if(B)ok=false;else{int&I=put==1?H:R;if(!I)ok=false;I=0;B=BL;}}} else if(B)B--;}
   if(!ok)continue; if(late&1)fh(); if(late&2)fr();
   for(int d=0;d<4;d++){if((d&1)&&!H)continue;if((d&2)&&!R)continue;int H2=H&&!(d&1),R2=R&&!(d&2);if((H2&&X>LH)||(R2&&Y>LR))continue;
    int j=id({(s.f+1)%5,B,X,H2,Y,R2});auto it=m.find(j);if(it==m.end())m[j]=g;else it->second=max(it->second,g);}}}
 out.assign(m.begin(),m.end());}
int main(int c,char**v){LH=atoi(v[1]);LR=atoi(v[2]);BL=atoi(v[3]);RIGID=getenv("RIGID")?1:0;int N=5*14*40*2*40*2;vector<int>no(N,-1),st;vector<vector<pair<int,int>>>E;
 auto add=[&](int i){if(no[i]<0){no[i]=st.size();st.push_back(i);}return no[i];};
 for(int f=0;f<5;f++)for(int x=0;x<40;x++)for(int y=0;y<40;y++)add(id({f,0,x,0,y,0}));
 for(size_t k=0;k<st.size();k++){vector<pair<int,int>>o;next(un(st[k]),o);for(auto&e:o)e.first=add(e.first);E.push_back(o);}
 int n=st.size();vector<int>P(n,0);int rounds=0,m=0;bool ch=true;
 while(ch&&rounds<3000&&m<1500){ch=false;rounds++;for(int i=n-1;i>=0;i--){int b=P[i];for(auto&e:E[i])b=max(b,e.second+P[e.first]);if(b>P[i]){P[i]=b;ch=true;m=max(m,b);}}}
 printf("LH %d LR %d BL %d: %d states, %s %d (%d rounds)\n",LH,LR,BL,n,ch?"NOT bounded, over":"bounded by",m,rounds);
 if(c>4)for(int f=0;f<5;f++)for(int b=0;b<=BL;b++){printf("f%d b%d:",f,b);vector<int>q(40,0);for(int i=0;i<n;i++){S s=un(st[i]);if(s.f==f&&s.b==b)q[s.x]=max(q[s.x],P[i]);}for(int x=0;x<40;x++)printf(" %d",q[x]);printf("\n");}}
