# FloorStill.src -> FloorStill.bend: "case @cell Belt none: BODY" / "@part X,Y none" etc. expanded
import re,sys
CELL={'Belt':'load low nap','Craft':'mk hd pg tn','Held':'it fr gt ag ts','Lanes':'sn e1 n1 w1 s1','Stock':'hd tk tn bf ct hh','Flips':'e1 n1 w1 s1','Lift':'tm ls pp','Tray':'ls ct fl cl wm tn','Still':''}
PART={'Track':'sp ar ro fr al','Oven':'pw lt gn fu nr','Hub':'nr','Cross':'nr','Span':'ph pw tt op nr','Gate':'kd it nr','Lifter':'it ks gr un fu','Stack':'dk fr nr','Sink':'gl','Fixed':''}
BLOCK={'Factory':'mkr',**{n:'' for n in 'Node Large Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()}}
def con(t,n,q=''): return "G.%s{%s}"%(n,', '.join('+'+q+v for v in t[n].split()))
def expand(src):
    out=[]; i=0
    # a body with @p in it: @p stands for the value, @o for that of the macro inside
    while i<len(src):
        l=src[i]; m=re.match(r'(\s*)case (.*)@(cell|part|block)(\?)?(?:!(\S+))?(.*):$',l)
        if not m: out.append(l); i+=1; continue
        ind,pre,k,opt,ex,post=m.groups(); t={'cell':CELL,'part':PART,'block':BLOCK}[k]
        body=[]; i+=1
        while i<len(src) and (src[i].strip()=='' and False or src[i].startswith(ind+'  ')): body.append(src[i]); i+=1
        pats=[('Some{%s}'%con(t,n,'q' if any('@p' in c.replace('@part','') for c in body) else '') if opt else con(t,n,'q' if any('@p' in c.replace('@part','') for c in body) else '')) for n in t if n not in (ex or '').split(',')]
        vals=list(pats)
        if opt: pats=['None{}']+pats
        for q in pats:
            out.append(f"{ind}case {pre}{q}{post}:")
            val=q.replace('+','')
            new=[b.replace('@p' if any('@p' in c.replace('@part','') for c in body) else '@o',val) for b in body]
            if any(re.search(r'case .*@(cell|part|block)',b) for b in new): out+=expand(new)
            else: out+=new
    return out
text=open(sys.argv[1]).read()
# "#define NAME words": $NAME stands for the words
defs=re.findall(r'^#define (\S+) (.*)\n',text,re.M); text=re.sub(r'^#define .*\n','',text,flags=re.M)
for a,b in reversed(defs): text=re.sub(r'\$'+a+r'\b',lambda m:b,text)
def pushed(src):
    # Bend wants a def's match first: statements before it go into each of its cases
    out=[]; i=0
    while i<len(src):
        out.append(src[i])
        if not (re.match(r'  \S',src[i]) and i>0 and re.match(r'(def |  .*\) ->$|    \S.*:$|  \S.*:$)',src[i-1])) or not re.match(r'  \+\w+ = ',src[i]): i+=1; continue
        j=i
        while re.match(r'  \+\w+ = ',src[j]): j+=1
        if not src[j].startswith('  match '): i+=1; continue
        lets=src[i:j]; out.pop(); out.append(src[j]); i=j+1
        while i<len(src) and src[i].startswith('    '):
            out.append(src[i])
            if re.match(r'    case .*:$',src[i]): out+=['    '+l for l in lets]
            i+=1
    return out
open(sys.argv[2],'w').write('\n'.join(pushed(expand(text.split('\n')))))
