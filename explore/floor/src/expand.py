# FloorStill.src -> FloorStill.bend: "case @cell Belt none: BODY" / "@part X,Y none" etc. expanded
import re,sys
CELL={'Belt':'load low nap','Craft':'mk hd pg tn','Held':'it fr gt ag ts','Lanes':'sn e1 n1 w1 s1','Stock':'hd tk tn bf ct hh','Flips':'e1 n1 w1 s1','Lift':'tm ls pp','Tray':'ls ct fl cl wm tn','Still':''}
PART={'Track':'sp ar ro fr al','Oven':'pw lt gn fu nr','Hub':'nr','Cross':'nr','Span':'ph pw tt op nr','Gate':'kd it nr','Lifter':'it ks gr un fu','Stack':'dk fr nr','Sink':'gl','Fixed':''}
def con(t,n): return "G.%s{%s}"%(n,', '.join('+'+v for v in t[n].split()))
src=open(sys.argv[1]).read().split('\n'); out=[]; i=0
while i<len(src):
    l=src[i]; m=re.match(r'(\s*)case (.*)@(cell|part)(\?)?(?:!(\S+))?(.*):$',l)
    if not m: out.append(l); i+=1; continue
    ind,pre,k,opt,ex,post=m.groups(); t=CELL if k=='cell' else PART
    body=[]; i+=1
    while i<len(src) and (src[i].strip()=='' and False or src[i].startswith(ind+'  ')): body.append(src[i]); i+=1
    pats=[('Some{%s}'%con(t,n) if opt else con(t,n)) for n in t if n not in (ex or '').split(',')]
    vals=list(pats)
    if opt: pats=['None{}']+pats
    for q in pats:
        out.append(f"{ind}case {pre}{q}{post}:")
        val=q.replace('+','')
        out+= [b.replace('@o',val) for b in body]
open(sys.argv[2],'w').write('\n'.join(out))
