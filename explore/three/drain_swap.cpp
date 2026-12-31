// drain_swap.cpp: the same print with the unloader 6 and the sorter j in each other's place: 6 touches A and H, and R through j. When A holds 2 or more
// it is the fullest, so what 6 takes is A's. Only R's own silicon (one in 40 ticks of work, offered every 5th tick) can block the belt before it.
// All reachable states; R may stand still (not if an argument is given), 6's coal and sand moves are the opponent's choice. Is 1 * (ticks) - 40 * (items A got out) bounded?
#include <cstdio>
#include <vector>
#include <map>
#include <algorithm>
using namespace std;
struct S{int f,b,y,r,t,l;}; // f: tick of 5, b: visits until the belt takes one, y: R's progress, r: R's finished, t: 6's timer, l: its last item
int id(S s){return ((((s.f*13+s.b)*40+s.y)*3+s.r)*61+s.t)*3+s.l;}
S un(int i){S s;s.l=i%3;i/=3;s.t=i%61;i/=61;s.r=i%3;i/=3;s.y=i%40;i/=40;s.b=i%13;s.f=i/13;return s;}
static const int perm[6][3]={{0,1,2},{0,2,1},{1,0,2},{1,2,0},{2,0,1},{2,1,0}};
int main(int c,char**){const int RIG=c>1; const int BL=12;int N=5*13*40*3*61*3;vector<int>no(N,-1),st;vector<vector<pair<int,int>>>E;auto add=[&](int i){if(no[i]<0){no[i]=st.size();st.push_back(i);}return no[i];};
 for(int f=0;f<5;f++)for(int y=0;y<40;y++)add(id({f,0,y,0,0,2}));
 for(size_t k=0;k<st.size();k++){S s=un(st[k]);map<int,int>m;
  for(int wr=RIG;wr<2;wr++)for(int late=0;late<2;late++)for(int p=0;p<6;p++)for(int mv=0;mv<4;mv++){int Y=s.y,R=s.r,B=s.b,t=s.t+11,l=s.l,g=1;bool step=t>=60;if(!step&&mv)continue; // mv: bit 0 sand can move, bit 1 coal
   auto fr=[&]{if(wr&&++Y==40){Y=0;R=min(R+1,2);}};if(!late)fr();
   for(int q=0;q<3;q++){int w=perm[p][q];if(w==0){if(s.f==0&&B==0&&R>0){R--;B=BL;}}else if(w==1){if(step){bool can[3]={bool(mv&1),bool(mv&2),B==0};int c=-1;for(int i=1;i<=3&&c<0;i++)if(can[(l+i)%3])c=(l+i)%3;if(c<0)t=60;else{t-=60;l=c;if(c==2){g-=40;B=BL;}}}}else if(B)B--;}
   if(late)fr();int j=id({(s.f+1)%5,B,Y,R,t,l});auto it=m.find(j);if(it==m.end())m[j]=g;else it->second=max(it->second,g);}
  vector<pair<int,int>>o;for(auto&e:m)o.push_back({add(e.first),e.second});E.push_back(o);}
 int n=st.size(),m=0,rounds=0;vector<int>P(n,0);bool ch=true;while(ch&&m<1500){ch=false;rounds++;for(int i=n-1;i>=0;i--){int b=P[i];for(auto&e:E[i])b=max(b,e.second+P[e.first]);if(b>P[i]){P[i]=b;ch=true;m=max(m,b);}}}
 printf("%d states, %s %d (%d rounds)\n",n,ch?"NOT bounded, over":"bounded by",m,rounds);}
