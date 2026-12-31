// The drawings of No_36 with each free tile known only as one of: power node, unloader (U), bridge or phase end that links to nothing (E),
// one that links to tile j (L), any other block (N, passes any item to all sides). Which choices let all seven smelters get coal and sand
// and be rid of their silicon? MODE=0: U and the rest; 1: with E and L; 3: the same, printing every choice that is left with the tiles where ores can come in.
// g++ -O2 -o classes classes.cpp; python3 classes.py list | ./classes MODE
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <set>
#include <map>
#include <string>
using namespace std; typedef unsigned u;
int W,H,K,n;int sx[9],sy[9],fx[12],fy[12];int DX[]={1,0,-1,0},DY[]={0,1,0,-1};
int side_[12][4];// >=0 free tile, -1-k smelter k, -99 outside
int cls[12];int lk[12];u tch[12];int rim[12];long total,fed;int mode;map<string,long> show;
bool line(int a,int b){return fx[a]==fx[b]||fy[a]==fy[b];}
int toward(int a,int b){return fx[b]>fx[a]?0:fy[b]>fy[a]?1:fx[b]<fx[a]?2:3;}
// tiles that tile a hands an item on to
u nxt[12];u usm[9];
void prep(){for(int a=0;a<n;a++){nxt[a]=0;int c=cls[a];if(c==0)continue;
 if(c==4){nxt[a]=1u<<lk[a];continue;}
 for(int e=0;e<4;e++){int b=side_[a][e];if(b<0)continue;int k=cls[b];
  if(c==1){if(k==2||(k==4&&toward(b,lk[b])!=(e+2)%4))nxt[a]|=1u<<b;continue;}
  if(k==1){if(c==2)nxt[a]|=1u<<b;}// plastanium
  else if(k==2)nxt[a]|=1u<<b;else if(k==4&&toward(b,lk[b])!=(e+2)%4)nxt[a]|=1u<<b;}}
 for(int k=0;k<K;k++){usm[k]=0;for(int a=0;a<n;a++)if(cls[a]==1&&tch[a]>>k&1)usm[k]|=1u<<a;}}
u floodm(u st,bool ore,u&got){u seen=0;got=0;while(st){int a=__builtin_ctz(st);st&=st-1;if(seen>>a&1)continue;seen|=1u<<a;st|=nxt[a]&~seen;
  if(ore&&cls[a]!=4){u g=tch[a]&~got;got|=g;while(g){int k=__builtin_ctz(g);g&=g-1;st|=usm[k]&~seen;}}}return seen;}
void test(){total++;prep();u all=(1u<<K)-1,g;
 for(int k=0;k<K;k++){u st=0;for(int a=0;a<n;a++)if(tch[a]>>k&1){if(cls[a]==1||cls[a]==2)st|=1u<<a;
   if(cls[a]==4)for(int e=0;e<4;e++)if(side_[a][e]==-1-k&&toward(a,lk[a])!=e)st|=1u<<a;}
  u s=floodm(st,false,g);bool ok=false;for(int a=0;a<n;a++)if(s>>a&1&&rim[a]&&cls[a]!=4)ok=true;if(!ok)return;}
 vector<int> ps;for(int p=0;p<n;p++)if(rim[p]&&(cls[p]==2||cls[p]==3||cls[p]==4)){floodm(1u<<p,true,g);if(g==all)ps.push_back(p);}
 for(int p:ps)for(int q:ps)if(p!=q||rim[p]>1){if(mode==3)goto out;fed++;string s;for(int a=0;a<n;a++){char b[40];static const char*N[]={"node","U","N","E","L"};
   if(cls[a]==4)sprintf(b,"(%d,%d)L>%d,%d ",fx[a],fy[a],fx[lk[a]],fy[lk[a]]);else sprintf(b,"(%d,%d)%s ",fx[a],fy[a],N[cls[a]]);s+=b;}show[s]++;return;}
 out:if(ps.empty())return;printf("C %d %d %d",W,H,K);for(int k=0;k<K;k++)printf(" %d %d",sx[k],sy[k]);printf(" |");for(int a=0;a<n;a++)printf(" %d,%d,%d,%d",fx[a],fy[a],cls[a],cls[a]==4?lk[a]:-1);printf(" |");for(int p:ps)printf(" %d",p);puts("");}
void go(int i,bool nd){if(i==n){if(nd){for(int a=0;a<n;a++)if(cls[a]==4&&cls[lk[a]]!=3&&cls[lk[a]]!=4)return;test();}return;}
 if(!nd){cls[i]=0;go(i+1,true);}
 for(int c=1;c<4;c++){if(c==3&&mode==0)continue;cls[i]=c;go(i+1,nd);}
 if(mode)for(int j=0;j<n;j++)if(j!=i&&line(i,j)&&!(j<i&&(cls[j]<3||(cls[j]==4&&lk[j]==i)))){cls[i]=4;lk[i]=j;go(i+1,nd);}}
int main(int c,char**v){mode=c>1?atoi(v[1]):1;while(scanf("%d %d %d",&W,&H,&K)==3){vector<vector<int>> o(W,vector<int>(H,-1));for(int k=0;k<K;k++){scanf("%d %d",sx+k,sy+k);for(int i=0;i<2;i++)for(int j=0;j<2;j++)o[sx[k]+i][sy[k]+j]=-2-k;}
  n=0;for(int y=0;y<H;y++)for(int x=0;x<W;x++)if(o[x][y]==-1){fx[n]=x;fy[n]=y;o[x][y]=n++;}
  for(int a=0;a<n;a++){tch[a]=rim[a]=0;for(int e=0;e<4;e++){int x=fx[a]+DX[e],y=fy[a]+DY[e];if(x<0||y<0||x>=W||y>=H){side_[a][e]=-99;rim[a]++;}else{int q=o[x][y];side_[a][e]=q>=0?q:q+1;if(q<0)tch[a]|=1u<<(-q-2);}}}
  total=fed=0;show.clear();go(0,false);if(mode==3)continue;printf("%dx%d",W,H);for(int k=0;k<K;k++)printf(" (%d,%d)",sx[k],sy[k]);printf(": %ld choices, %ld left\n",total,fed);int m=0;for(auto&p:show)if(m++<2)printf("   %s\n",p.first.c_str());fflush(stdout);}}
