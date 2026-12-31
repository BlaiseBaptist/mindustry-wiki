# The sand invariant in plain numbers, and every event as linear facts (all lines are "a <= b", + and * only).
# l h a r e = 20 sand + steps left + (1 if visited); n = lag + 200, rounded up; c = the coal side's credits.
# x6 x8 = visits to the next sure turn of 6 and 8, u6 u8 = their rest; q = items in P, k = items in O and waiting;
# p = tens that O brings (0 1 2), z = tens that count of P (4, or 2 once it is visited), t = 1 if E is next at P.
NUM='l h a r e n c x6 x8 u6 u8 q k p z t'.split()
S='l + h + a + r + e'
def inv():
    """name -> list of disjuncts, each a list of lines"""
    d={}
    d['main']=[['n + c <= 1225','n + c + x6 <= 1165 + a','n + c + x8 <= 1165 + r','n + c + x6 + x8 <= 1105 + a + r']]
    d['small']=[['x6 <= 17','x8 <= 11','u6 <= 5','u8 <= 5','q <= 10','z <= 4','2 <= z','t <= 1','p <= 2']]
    d['count']=[['n <= %s + 20*q + 20*k + 40'%S]]
    d['arm']=[['10 <= q','2*n + 20 <= 2*(%s) + 1020 + 5*z'%S],['1 + q <= 10','2*n <= 2*(%s) + 40*q + 620 + 10*p'%S]]
    two=lambda a,b:['%s <= %s + 20*q + 10*p'%(a,b),'%s <= %s + 10*z'%(a,b)]
    d['mode']=[two('n','%s + 40'%S),
      two('400','2*e + 8*u8 + 20*t')+two('288 + 20*t','2*h + 8*u6')+two('386','h + e + 4*u6 + 4*u8')+two('1638','5*l + %s'%S)]
    return d
STOCK=sum([['20*s%s <= %s'%(x,x),'%s <= 20*s%s + 40'%(x,x),'s%s <= 10'%x] for x in 'lhare'],[])+['39 <= l','39 <= a']
def eq(a,b): return ['%s <= %s'%(a,b),'%s <= %s'%(b,a)]
# event: (changed numbers, hypotheses: list of disjunctions (lists of lines))
def H(*ls): return [[list(ls)]] if ls else []
def events():
    ev={}
    for x in 'lhare':
        ev['idle_'+x]=([x,'n'],H('s%s <= 1'%x,'%s <= 59'%x,'c <= 120',*eq(x+"'",'1 + '+x),*eq("n'",'1 + n')))
        ch={x:x+"'"}
        post=lambda s:s
        ev['pause_'+x]=([x,'n','c'],H(*eq(x+"'",'1 + '+x),*eq("n'",'1 + n'))+[('main',)])
    ev['tick']=(list('lhare')+['n','x6','x8','u6','u8','k','p','z'],
        H(*sum([eq('1 + %s\''%x,x) for x in list('lhare')+['x6','x8','u6','u8']],[]),"n' <= n","k <= k'",'z <= 2',"p' <= 2","4 <= z'","z' <= 4")
        +[[["1 + p <= p'","p' <= 1 + p"],["k' <= 0","p' <= 0"]],[["15 <= k'"],["n' <= l' + h' + a' + r' + e' + 20*q + 20*k' + 40"]]])
    six=eq("x6'",'17')+eq("u6'",'5')+['u6 <= 0','c <= 120']
    ev['six_no']=(['x6'],[[['sh <= 0','sr <= 0'],['10 <= sa','sh <= sr','sr <= sh']]]+H("x6' <= 17",'c <= 120'))
    mv=lambda f,g:eq("%s'"%g,g+' + 20')+eq("20 + %s'"%f,f)+['1 <= s'+f,'1 + s%s <= 10'%g]
    ev['six_ha']=(['a','h','x6','u6'],H(*mv('h','a'),'sr <= sh',*six))
    ev['six_ra']=(['a','r','x6','u6'],H(*mv('r','a'),'sh <= sr',*six))
    ev['six_hr']=(['r','h','x6','u6'],H(*mv('h','r'),'1 + sr <= sh',*six)+[[['10 <= sa'],['sr <= 0']]])
    ev['six_rh']=(['r','h','x6','u6'],H(*mv('r','h'),'1 + sh <= sr',*six)+[[['10 <= sa'],['sh <= 0']]])
    ei=eq("x8'",'11')+eq("u8'",'5')+['u8 <= 0','c <= 120']
    ev['eight_no']=(['x8'],H('sh <= sr','sr <= sh','sr <= se','se <= sr',"x8' <= 11",'c <= 120'))
    for f in 'hre':
        for g in 'hre':
            if f!=g:
                o=[w for w in 'hre' if w not in(f,g)][0]
                ev['eight_%s%s'%(f,g)]=([f,g,'x8','u8'],H(*mv(f,g),'1 + s%s <= s%s'%(g,f),'s%s <= s%s'%(o,f),'s%s <= s%s'%(g,o),*ei))
    done=['4 <= z']+eq("z'",'2')
    ev['end_no']=(['z'],[[['q <= 0'],['10 <= sh','10 <= sl','10 <= se']]]+H(*done))
    P=eq("1 + q'",'q')+done
    gv=lambda g:eq("%s'"%g,g+' + 20')+['1 + s%s <= 10'%g]
    ev['end_e']=(['e','q','z','t'],[[['1 <= t'],['10 <= sh','10 <= sl']]]+H(*P,*gv('e'),"t' <= 0"))
    ev['end_h']=(['h','q','z','t'],[[['t <= 0'],['10 <= se']]]+H(*P,*gv('h'),*eq("t'",'1')))
    ev['end_l']=(['l','q','z','t'],[[['t <= 0'],['10 <= se']]]+H(*P,*gv('l'),*eq("t'",'1'),'10 <= sh'))
    ev['out_send']=(['q','k','p'],H(*eq("q'",'1 + q'),*eq("1 + k'",'k'),'1 + q <= 10','2 <= p',"p' <= 0"))
    ev['out_wait']=(['p'],[[eq("p'",'p'),['10 <= q',"p' <= 0"]]])
    # nothing worse: a working smelter, a clock that runs, less lag
    ev['calm']=(['n','c','x6','x8','u6','u8'],H("n' <= n","c' <= c","x6' <= x6","x8' <= x8","u6 <= u6'","u8 <= u8'","u6' <= 5","u8' <= 5"))
    # the same where the smelters may also hold more: the last step of a Float craft can take one tick longer
    ev['more']=(list('lhare')+['n','c','x6','x8','u6','u8'],H(*["%s <= %s'"%(x,x) for x in 'lhare'],"n' <= n","c' <= c","x6' <= x6","x8' <= x8","u6 <= u6'","u8 <= u8'","u6' <= 5","u8' <= 5"))
    return ev
