# cuts.py piece stop : writes u_<i>.bend, the piece up to its i-th def (up to text `stop`)
import re,sys,glob,os
P='./'
for f in glob.glob(P+'u_*.bend'): os.remove(f)
s=open(P+sys.argv[1]+'.bend').read()
if len(sys.argv)>2: s=s[:s.index(sys.argv[2])]
ds=re.split(r'(?=\ndef )',s)
for i in range(1,len(ds)): open(P+f'u_{i}.bend','w').write(''.join(ds[:i+1])); print(i,re.match(r'\ndef (\w+)',ds[i])[1])
