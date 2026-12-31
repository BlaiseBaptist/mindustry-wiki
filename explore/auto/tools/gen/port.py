# the books of a smelter's update, taken over from ThreeRuns.bend and freed of its print
import re
L=open('/home/user/mindustry-wiki/model/ThreeRuns.bend').read().split('\n')
def block(names):
    out=[]
    for n in names:
        i=next(k for k,l in enumerate(L) if re.match(r'(def|type|law) '+re.escape(n)+r'\b',l))
        j=i+1
        while j<len(L) and not re.match(r'(def|type|law|#) ?',L[j]): j+=1
        out.append('\n'.join(L[i:j]).rstrip())
    return '\n\n'.join(out)
bn=[re.match(r'def (books_\w+)',l).group(1) for l in L if re.match(r'def books_\w+',l)]
pn=[re.match(r'def (p_\w+)\(x: Pot',l).group(1) for l in L if re.match(r'def p_\w+\(x: Pot',l)]
an=[re.match(r'def (a_\w+)',l).group(1) for k,l in enumerate(L[2758:2945]) if re.match(r'def a_\w+',l)]
print(bn,pn,an)
s1=block(['Pot']+pn+['Honest','Books']+bn[:13]+['honest_same','honest_on','honest_over','lacking']+bn[13:])
s2=block(['ACooked','ADone']+an)
open('/tmp/claude-0/s/748341760980/scratchpad/b1','w').write(s1); open('/tmp/claude-0/s/748341760980/scratchpad/b2','w').write(s2)
