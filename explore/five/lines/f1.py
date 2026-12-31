"""f1.py '[(s,c),..]' [v]: the wait fact WA, by hand: waiting + due + 5 late <= c + s (all coal of the smelters). late: visits until the belt's entrance is free, at most."""
import facts,sys,os
Z=float(os.environ.get('Z','-1'))
def G(s,c,x=42,y=0,w=6):
    b={**{'C'+k:s for k in 'lhare'},'waitC':-1,'debtC':-1,**{'~f'+k:Z*s for k in 'lhare'}}
    return {'WA':{**b,'late':-w,'~fk':w,'1':c},'WB':{**b,'~fk':y,'1':c-x}}
if __name__=='__main__':
    for a in eval(sys.argv[1]):
        r=facts.check(G(*a),0); print(a,[(x[0],x[3]) for x in r],flush=True)
        if len(sys.argv)>2: [print(x[0],x[1],x[4],'\n    ',x[5]) for x in r]
