// How low can the two smelters fed by one phase end fall, while the end keeps getting an item every second tick, L takes every third gift,
// and the unloader takes one from the fuller of them at every step (5 visits)? All states, any order within a tick.
// From: both with 10 items (any progress), 10 items in P. g++ -O2 -o /opt/w/src src.cpp
#include <bits/stdc++.h>
using namespace std; typedef uint32_t u32;
struct S{int a,pa,d,pd,P,t,m,b;};
static u32 enc(const S&s){return ((((((((u32)s.a*40+s.pa)*11+s.d)*40+s.pd)*11+s.P)*3+s.t)*5+s.m)*2+s.b);} 
static S dec(u32 e){S s;s.b=e%2;e/=2;s.m=e%5;e/=5;s.t=e%3;e/=3;s.P=e%11;e/=11;s.pd=e%40;e/=40;s.d=e%11;e/=11;s.pa=e%40;e/=40;s.a=e;return s;}
int main(int ac,char**av){int Lalways=ac>1?atoi(av[1]):1;vector<bool> seen((size_t)11*40*11*40*11*3*5*2);vector<u32> q;auto add=[&](const S&s){u32 e=enc(s);if(!seen[e]){seen[e]=1;q.push_back(e);}};
 for(int x=0;x<40;x++)for(int y=0;y<40;y++)for(int t=0;t<3;t++)for(int b=0;b<2;b++)for(int m=0;m<5;m++)add({10,x,10,y,10,t,m,b});
 int low=1000,lows=1000,lowsum=1000,lown=10;map<pair<int,int>,int> at;
 auto work=[](int&n,int&p){if(n<2)return;if(p==39){p=0;n-=2;}else p++;};
 auto P=[&](S&s,vector<S>&o){if(!s.P){o.push_back(s);return;}for(int l=0;l<2;l++){if(l==0&&Lalways)continue;S z=s;int g=-1;for(int j=0;j<3;j++){int i=(s.t+j)%3;if(i==0&&s.d<10||i==1&&s.a<10||i==2&&l){g=i;break;}}if(g<0){o.push_back(z);continue;}z.P--;z.t=(g+1)%3;if(g==0)z.d++;if(g==1)z.a++;o.push_back(z);}};
 auto U=[&](S s,vector<S>&o){if(s.m){s.m--;o.push_back(s);return;}int hi=max(s.a,s.d),lo=min(s.a,s.d);int ylo=1000;if(s.a==lo)ylo=min(ylo,20*s.a-s.pa);if(s.d==lo)ylo=min(ylo,20*s.d-s.pd);auto&r=at.insert({{lo,hi},1000}).first->second;r=min(r,ylo);
   o.push_back(s);if(s.a==hi){S z=s;z.a--;z.m=4;o.push_back(z);}if(s.d==hi){S z=s;z.d--;z.m=4;o.push_back(z);}};
 for(size_t i=0;i<q.size();i++){S s=dec(q[i]);low=min({low,20*s.a-s.pa,20*s.d-s.pd});lowsum=min(lowsum,20*(s.a+s.d)-s.pa-s.pd);lown=min({lown,s.a,s.d});
  // orders of: U, P, O and the smelters (both early or both late with respect to U and P)
  int ord[4]={0,1,2,3};do{vector<S> c{s};for(int k:ord){vector<S> n;for(auto z:c){if(k==0)U(z,n);else if(k==1)P(z,n);else if(k==2){if(z.b&&z.P<10)z.P++;z.b^=1;n.push_back(z);}else{work(z.a,z.pa);work(z.d,z.pd);n.push_back(z);}}c=n;}for(auto&z:c)add(z);}while(next_permutation(ord,ord+4));}
 printf("states %zu, lowest smelter %d (%d items), lowest sum %d\n",q.size(),low,lown,lowsum);puts("at the unloader's step: items of the lower and the fuller one, least level of the lower one");for(auto&x:at)printf(" %d %d: %d\n",x.first.first,x.first.second,x.second);}
