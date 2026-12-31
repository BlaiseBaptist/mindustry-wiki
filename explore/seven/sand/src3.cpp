// As src.cpp, but one visit at a time in any order, and a smelter may stand still for coal at any visit (STALL=1).
// Prints the least of 3*(a^+d^) (^: cut at 159, unvisited smelters one less) by turn t, who is full, tens of sand that count in P, rest of U.
// g++ -O2 -o /opt/w/src3 src3.cpp; src3 SMALLEST-STALL(0/1)
#include <bits/stdc++.h>
using namespace std; typedef uint64_t u64;
struct S{int a,pa,d,pd,P,t,m,b,f;}; // f: visited bits a1 d2 P4 U8 O16
static u64 enc(const S&s){return ((((((((((u64)s.a-3)*40+s.pa)*8+s.d-3)*40+s.pd)*11+s.P)*3+s.t)*5+s.m)*2+s.b)*32+s.f);}
static S dec(u64 e){S s;s.f=e%32;e/=32;s.b=e%2;e/=2;s.m=e%5;e/=5;s.t=e%3;e/=3;s.P=e%11;e/=11;s.pd=e%40;e/=40;s.d=e%8+3;e/=8;s.pa=e%40;e/=40;s.a=e+3;return s;}
int main(int ac,char**av){int ST=atoi(av[1]);size_t NN=(size_t)8*40*8*40*11*3*5*2*32;vector<bool> seen(NN);vector<S> q;vector<u64> Q;
 auto add=[&](const S&s){if(s.a<3||s.d<3){printf("too low: a %d d %d\n",s.a,s.d);exit(1);}u64 e=enc(s);if(!seen[e]){seen[e]=1;Q.push_back(e);}};
 for(int x=0;x<40;x++)for(int y=0;y<40;y++)for(int t=0;t<3;t++)for(int b=0;b<2;b++)for(int m=0;m<5;m++)add({10,x,10,y,10,t,m,b,0});
 int low=999,sum=999,lt=999,st=999,nsum=99,nlow=99;map<array<int,5>,int> M;
 while(!Q.empty()){S s=dec(Q.back());Q.pop_back();
  int ya=20*s.a-s.pa,yd=20*s.d-s.pd;low=min({low,ya,yd});sum=min(sum,ya+yd);
  {int A=min(159,ya-!(s.f&1)),D=min(159,yd-!(s.f&2));int ph=s.f&16?(s.b?10:0):(s.b?20:10);int v=min(20*s.P+ph,s.f&4?20:40);int U=s.m+!!(s.f&8);array<int,5>k={s.t,s.a==10,s.d==10,v/10,U};auto&r=M.insert({k,9999}).first->second;r=min(r,3*(A+D));}
  if(s.f==31){S z=s;z.f=0;add(z);continue;}
  if(!(s.f&1)){S z=s;z.f|=1;if(ST)add(z);if(z.pa==39)z.pa=0,z.a-=2;else z.pa++;add(z);}
  if(!(s.f&2)){S z=s;z.f|=2;if(ST)add(z);if(z.pd==39)z.pd=0,z.d-=2;else z.pd++;add(z);}
  if(!(s.f&4))for(int l=0;l<2;l++){S z=s;z.f|=4;if(!z.P){add(z);break;}int g=-1;for(int j=0;j<3;j++){int i=(s.t+j)%3;if(i==0&&s.d<10||i==1&&s.a<10||i==2&&l){g=i;break;}}if(g>=0){z.P--;z.t=(g+1)%3;if(g==0)z.d++;if(g==1)z.a++;}add(z);}
  if(!(s.f&8)){S z=s;z.f|=8;if(z.m){z.m--;add(z);}else{lt=min({lt,ya,yd});st=min(st,ya+yd);nsum=min(nsum,s.a+s.d);nlow=min({nlow,s.a,s.d});add(z);if(s.a>=s.d){S w=z;w.a--;w.m=4;add(w);}if(s.d>=s.a){S w=z;w.d--;w.m=4;add(w);}}}
  if(!(s.f&16)){S z=s;z.f|=16;if(z.b&&z.P<10)z.P++;z.b^=1;add(z);}
 }
 printf("stalls %d: lowest smelter %d, lowest sum %d; at the unloader's turn: smelter %d (%d items), sum %d (%d items)\n",ST,low,sum,lt,nlow,st,nsum);
 FILE*f=fopen(ST?"/opt/w/M1.txt":"/opt/w/M0.txt","w");for(auto&x:M){for(int v:x.first)fprintf(f,"%d ",v);fprintf(f,"%d\n",x.second);}}
