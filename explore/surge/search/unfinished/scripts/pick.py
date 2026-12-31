import sys,re,json
t=open(sys.argv[1]).read()
c=[(int(m.group(1)),json.loads(m.group(2))) for m in re.finditer(r'FOUND.*cost (\d+)\n(\{.*?\n\})',t,re.S)]
c.sort(key=lambda p:p[0]); d=c[0][1]; open(sys.argv[2],'w').write(re.search(r'cost %d\n(\{.*?\n\})'%c[0][0],t[t.index('FOUND'):],re.S).group(1)+'\n'); print(c[0][0])
