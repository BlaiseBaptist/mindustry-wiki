import itertools
def mism(names, goal, extra="", hyp="good", types=None):
    """Clauses for lists of different lengths. goal: function of list texts."""
    out=""
    for combo in itertools.product([0,1],repeat=len(names)):
        if len(set(combo))==1: continue
        pats=[];txt=[]
        for n,c in zip(names,combo):
            if c: pats.append("Con{+%s0, +%s1}"%(n,n)); txt.append("(%s0 <> %s1)"%(n,n))
            else: pats.append("Nil{}"); txt.append("Nil{}")
        out+="    case %s%s:\n      Empty.absurd(%s, %s)\n"%(" ".join(pats),extra,goal(*txt),hyp)
    return out
