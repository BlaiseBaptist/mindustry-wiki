// drain6.cpp LH LR BL ALPHA D0 D1: like drain.cpp with H and R working without a break (R's phase is H's plus D, D0 <= D < D1), and with the clock of the
// unloader 6 (11 of 60 a tick). A step takes the next item that can move (of coal and sand the opponent says whether they can), or it idles: then
// the timer stays full, and the opponent pays ALPHA for the tick, and also when
// silicon goes twice in a row, as then neither coal nor sand could move. The items go round: sand, coal, silicon. A finished silicon of H is offered at once and at
// every 5th tick to a belt that L may have filled in the same tick: it is gone at the first such tick at least LH after. R's is gone after LR (w).
// Is 40 * (periods) - 40 * (items A got out) - ALPHA * (idle ticks) bounded?
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;
int LH,LR,BL,AL,D,AL0=0;
struct S{int f,b,x,h,r,t,l;}; // t: timer 0..60, l: the item that went last, 0 sand, 1 coal, 2 silicon
int id(S s){return (((((s.f*13+s.b)*40+s.x)*2+s.h)*2+s.r)*61+s.t)*3+s.l;}
S un(int i){S s;s.l=i%3;i/=3;s.t=i%61;i/=61;s.r=i%2;i/=2;s.h=i%2;i/=2;s.x=i%40;i/=40;s.b=i%13;s.f=i/13;return s;}
static const int perm[6][3]={{0,1,2},{0,2,1},{1,0,2},{1,2,0},{2,0,1},{2,1,0}};
void next(S s,vector<pair<int,int>>&out){map<int,int>m;int y=(s.x+D)%40;
 for(int late=0;late<4;late++){if((late&1)&&s.x!=39)continue;if((late&2)&&y!=39)continue;
  for(int p=0;p<6;p++)for(int put=0;put<5;put++){int l=s.l;int X=s.x,Y=y,H=s.h,R=s.r,B=s.b,g=1,t=s.t+11;bool step=t>=60;if(!step&&put)continue; // put 0: sand, 4: coal, 1, 2: silicon of H, R, 3: idle
   auto fh=[&]{if(++X==40){X=0;H=1;}};auto fr=[&]{if(++Y==40){Y=0;R=1;}};
   if(!(late&1))fh();if(!(late&2))fr();bool ok=true;
   for(int k=0;k<3;k++){int w=perm[p][k];if(w==0){if(s.f==0&&B==0){g-=40;B=BL;}}else if(w==1){if(put==1||put==2){if(B)ok=false;else{int&I=put==1?H:R;if(!I)ok=false;I=0;B=BL;}}
      bool si=!B&&(H||R);if(step){if(put==3&&si)ok=false;if(si&&l==1&&(put==0||put==4||put==3))ok=false;if(si&&l==0&&put==0)ok=false;if(l==0&&put==0&&!si)g-=AL0;if(l==2&&(put==1||put==2))g-=AL;l=put==0?0:put==4?1:put==3?l:2;}}else if(B)B--;} // idle: then no silicon could go
   if(!ok)continue;if(step){if(put==3){t=60;g-=AL;}else t-=60;}
   if(late&1)fh();if(late&2)fr();
   for(int d=0;d<4;d++){if((d&1)&&!H)continue;if((d&2)&&!R)continue;int H2=H&&!(d&1),R2=R&&!(d&2);if((H2&&X>=LH&&s.f==0)||(R2&&Y>LR))continue;
    int j=id({(s.f+1)%5,B,X,H2,R2,t,l});auto it=m.find(j);if(it==m.end())m[j]=g;else it->second=max(it->second,g);}}}
 out.assign(m.begin(),m.end());}
int main(int c,char**v){LH=atoi(v[1]);LR=atoi(v[2]);BL=atoi(v[3]);AL=atoi(v[4]);int N=5*13*40*4*61*3;int worst=0;
 for(D=atoi(v[5]);D<atoi(v[6]);D++){vector<int>no(N,-1),st;vector<vector<pair<int,int>>>E;auto add=[&](int i){if(no[i]<0){no[i]=st.size();st.push_back(i);}return no[i];};
  for(int f=0;f<5;f++)add(id({f,0,0,0,0,0,2}));
  for(size_t k=0;k<st.size();k++){vector<pair<int,int>>o;next(un(st[k]),o);for(auto&e:o)e.first=add(e.first);E.push_back(o);}
  int n=st.size();vector<int>P(n,0);int m=0;bool ch=true;int rounds=0;while(ch&&m<600){ch=false;rounds++;for(int i=n-1;i>=0;i--){int b=P[i];for(auto&e:E[i])b=max(b,e.second+P[e.first]);if(b>P[i]){P[i]=b;ch=true;m=max(m,b);}}}
  if(ch){printf("LH %d LR %d alpha %d: D=%d NOT bounded (%d states)\n",LH,LR,AL,D,n);return 0;}worst=max(worst,m);}
 printf("LH %d LR %d alpha %d D %s..%s: bounded by %d\n",LH,LR,AL,v[5],v[6],worst);}
