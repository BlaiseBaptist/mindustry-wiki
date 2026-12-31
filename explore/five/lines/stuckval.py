"""stuckval.py ROWS.npz N: the N worst rows that the LP leaves, with a lower bound on the true room before and after (beam of value.cpp)."""
import sys,numpy as np,roomfind as R,subprocess,os
z=np.load(sys.argv[1]); AS,An=z['AS'],z['An']; AD=R.rows(AS,R.G); x,s=R.lp(AD,An); I=np.argsort(-s)[:int(sys.argv[2])]; V=AD@x
inp='\n'.join(' '.join(map(str,AS[i][a:a+R.NV])) for i in I for a in (0,R.NV)); out=subprocess.run([os.environ['VAL'],'-',str(len(I)*2)],input=inp,capture_output=True,text=True).stdout.split()
for j,i in enumerate(I):
    a,b=R.g_of(AS[i][:R.NV])@x,R.g_of(AS[i][R.NV:-1])@x; T=lambda q:sum(40*q[k]-q[10+k] for k in range(5))+40*q[15]+40*q[19]+q[20]
    print('%.1f'%s[i],R.K[AS[i][-1]],'V %.0f > %.0f, true at least %s > %s, T %d |'%(a,b,out[2*j],out[2*j+1],T(AS[i][R.NV:-1])),R.say(AS[i][:R.NV]))
