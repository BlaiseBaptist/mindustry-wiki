// All 7x5 boxes with six smelters, both ores from phase ends into the smelters beside them or through one sorter or gate, the rest by set unloaders that touch no other block that takes:
// is there one whose groups all get the share they need? Relaxed on silicon: every smelter needs a free cell beside it that is joined to the edge
// by free cells, and one more free cell is left for the node. usage: evenall W H LOOSE (LOOSE: how far a group may be below its share, in sixths)
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <map>
using namespace std; int W,H,N,LOOSE; int own[64],nx[64][4]; long tilings=0,ends=0,ores=0,found=0; const int K=6;
map<pair<int,int>,long> kinds;
int ns(int c){int m=0;for(int d=0;d<4;d++){int z=nx[c][d];if(z>=0&&own[z]>=0)m|=1<<own[z];}return m;}
int pc_(int x){return __builtin_popcount(x);}
// shares: the smelters behind each neighbour of the end
bool even(const vector<int>&sh,const vector<int>&u,const vector<int>&nm){ int g=0; for(int x:sh) g|=x; if(!g) return false; int p[6];for(int i=0;i<6;i++)p[i]=1<<i; for(int c:u){int m=nm[c];if(pc_(m)<2)return false;int a=0;for(int i=0;i<6;i++)if(m>>i&1)a|=p[i];for(int i=0;i<6;i++)if(a>>i&1)p[i]=a;}
  int d=sh.size(); for(int i=0;i<6;i++){ int n=pc_(p[i]); double k=0; for(int x:sh) k+=double(pc_(x&p[i]))/pc_(x); if(k==0) return false; if(n*d-6*k>LOOSE*d+1e-6) return false; }
  // enough steps out of the direct ones: an unloader moves 11 in 60 ticks, a smelter behind one needs 2 in 40 (sand)
  for(int i=0;i<6;i++){ int n=pc_(p[i]),k=pc_(p[i]&g),t=0; for(int c:u) if(nm[c]&p[i]&g) t++; if((n-k)*3>t*11) return false; }
  return true; }
void go(){ tilings++; vector<int> fr; for(int c=0;c<N;c++) if(own[c]<0)fr.push_back(c); vector<int> nm(N,0); for(int c:fr)nm[c]=ns(c); auto edge=[&](int c){for(int d=0;d<4;d++)if(nx[c][d]<0)return true;return false;}; int F=fr.size();
  for(int a:fr) if(edge(a)&&nm[a]) for(int b:fr) if(b!=a&&edge(b)&&nm[b]){ if((a%W==b%W&&abs(a/W-b/W)>1)||(a/W==b/W&&abs(a%W-b%W)>1)) continue; ends++;
    vector<int> r; for(int c:fr) if(c!=a&&c!=b) r.push_back(c); int R=r.size(); vector<int> cs,ss; vector<vector<int>> sv[2]; vector<int> sm[2]; for(int e=0;e<2;e++){ int q=e?b:a; vector<int> ba; vector<int> zz; for(int d=0;d<4;d++){int z=nx[q][d]; if(z<0) continue; if(own[z]>=0) ba.push_back(1<<own[z]); else if(z!=a&&z!=b&&nm[z]) for(int i=0;i<R;i++) if(r[i]==z) zz.push_back(i);} sv[e].push_back(ba); sm[e].push_back(0); for(int i:zz){ int c=sv[e].size(); for(int j=0;j<c;j++) for(int T=nm[r[i]];T;T=(T-1)&nm[r[i]]){ auto w=sv[e][j]; w.push_back(T); sv[e].push_back(w); sm[e].push_back(sm[e][j]|1<<i); } } } for(int m=0;m<1<<R;m++){ if(pc_(m)>4)continue; vector<int> u; for(int i=0;i<R;i++)if(m>>i&1)u.push_back(r[i]); for(int e=0;e<2;e++){ bool y=false; for(auto&sh:sv[e]) if(even(sh,u,nm)){ bool cl=false; for(int i=0;i<(int)sh.size();i++){} y=true; (e?ss:cs).push_back(m|(sm[e][&sh-&sv[e][0]]<<16)); } }} 
    for(int x:cs) for(int y:ss) { int X=x&65535,Y=y&65535,zx=x>>16,zy=y>>16; if((X&Y)||((zx|zy)&(X|Y))||(zx&zy)) continue; ores++; int left=((1<<R)-1)&~X&~Y; if(pc_(left)<2) continue;
      for(int nd=0;nd<R;nd++) if((left&~zx&~zy)>>nd&1){ bool in[64]={},ok[64]={}; for(int i=0;i<R;i++) if((left>>i&1)&&i!=nd) in[r[i]]=1; vector<int> st; for(int c:fr) if(in[c]&&edge(c)){ok[c]=1;st.push_back(c);} while(st.size()){int c=st.back();st.pop_back();for(int d=0;d<4;d++){int z=nx[c][d];if(z>=0&&in[z]&&!ok[z]){ok[z]=1;st.push_back(z);}}} int m=0; for(int c:fr) if(ok[c]) m|=nm[c]; if(m==63){ found++; kinds[{(pc_(nm[a])*10+pc_(zx))*10+pc_(X),(pc_(nm[b])*10+pc_(zy))*10+pc_(Y)}]++; if(kinds[{(pc_(nm[a])*10+pc_(zx))*10+pc_(X),(pc_(nm[b])*10+pc_(zy))*10+pc_(Y)}]<=2){ printf("coal %d direct, %d sorters, %d unloaders; sand %d, %d, %d\n",pc_(nm[a]),pc_(zx),pc_(X),pc_(nm[b]),pc_(zy),pc_(Y)); for(int yy=H-1;yy>=0;yy--){for(int xx=0;xx<W;xx++){int c=yy*W+xx;char ch='.';if(own[c]>=0)ch='A'+own[c];else if(c==a)ch='P';else if(c==b)ch='Q';else for(int i=0;i<R;i++)if(r[i]==c)ch=(X>>i&1)?'c':(Y>>i&1)?'s':(zx>>i&1)?'1':(zy>>i&1)?'2':i==nd?'N':'.';putchar(ch);}putchar('\n');} } break; } } } } }
void place(int c,int k){ if(k==K){go();return;} for(;c<N;c++){int x=c%W,y=c/W;if(x+1<W&&y+1<H&&own[c]<0&&own[c+1]<0&&own[c+W]<0&&own[c+W+1]<0){own[c]=own[c+1]=own[c+W]=own[c+W+1]=k;place(c+1,k+1);own[c]=own[c+1]=own[c+W]=own[c+W+1]=-1;}}}
int main(int n,char**v){W=atoi(v[1]);H=atoi(v[2]);LOOSE=atoi(v[3]);N=W*H;for(int c=0;c<N;c++){own[c]=-1;int x=c%W,y=c/W;nx[c][0]=x+1<W?c+1:-1;nx[c][1]=y+1<H?c+W:-1;nx[c][2]=x?c-1:-1;nx[c][3]=y?c-W:-1;}place(0,0);
 printf("%dx%d loose %d: %ld tilings, %ld pairs of ends, %ld ways to share out the ores evenly, %ld with room for silicon and a node\n",W,H,LOOSE,tilings,ends,ores,found);}
