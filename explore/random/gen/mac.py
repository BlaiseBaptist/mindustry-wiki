"""Expands @CELLS{indent|wrap|skip|body}: one case for each constructor of G.Cell not in skip. wrap has % for the pattern."""
import re,sys
C=[('Belt','load, low, nap'),('Craft','k0, held0, progress0, turn0'),('Held','held0, from0, gate0, age0, turns0'),('Lanes','seen0, e0, n0, w0, s0'),('Stock','held0, take0, turn0, buffer0, count0, had0'),('Flips','e0, n0, w0, s0'),('Lift','timer0, last0, ps0'),('Tray','last0, count0, full0, cool0, warm0, turn0'),('Still','')]
P=[('Track','speed0, armored0, rot0, front0, aligned0'),('Oven','powered0, late0, gain0, full0, near0'),('Hub','near0'),('Cross','near0'),('Span','phase0, powered0, to0, open0, near0'),('Gate','kind0, set0, near0'),('Lifter','set0, kinds0, grain0, unit0, full0'),('Stack','dock0, front0, near0'),('Sink','goal0'),('Fixed','')]
def plus(a): return ', '.join('+'+x for x in a.split(', ')) if a else ''
def ex(m):
    kind,ind,wrap,skip,body=m[1],m[2],m[3],m[4].split(),m[5]
    out=[]
    for n,a in (C if kind=='CELLS' else P):
        if n in skip: continue
        out.append(f"{ind}case {wrap.replace('%','G.'+n+'{'+plus(a)+'}')}:\n{ind}  {body}")
    return '\n'.join(out)
s=open(sys.argv[1]).read()
for m in re.findall(r'(?m)^@DEF\{(\w+)\} = (.*)\n',s): s=s.replace('@DEF{%s} = %s\n'%m,'').replace('@'+m[0],m[1])
s=s.replace('@CTX','+c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +t: B.Tick').replace('@WG','+w: G.Work, +g: H.Good(c, w)')
for _ in range(3): s=re.sub(r'@(CELLS|PARTS)\{( *)\|([^|]*)\|([^|]*)\|(.*?)\}@',ex,s)
open(sys.argv[2],'w').write(s)
