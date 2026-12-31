"""truelag.py '[(c,k,w8,ka),..]' [v]: lines for the true lag (every idle smelter counts, short of sand or coal): P0: lag <= all coal in the print, on the belt, waiting, due (breaks only when coal
is lost); P1: lag <= c + ka A + (1+k)(R + E) - w8 (ticks to 8's sure coal turn): L, H and the belt can only fill up when R and E are full."""
import json,sys,cert,feats as F,f1
S='/tmp/claude-0/s/884342284361/scratchpad/lines/'
def lines(c,k,w8,ka=1):
    return {'P0':{**{'C'+x:1 for x in 'lhare'},'belt':1,'waitC':1,'debtC':1,'1':0},'P1':{'Ca':ka,'Cr':1+k,'Ce':1+k,'R8c':-w8,'~f8':w8,'~fr':-k,'~fe':-k,'1':c}}
if __name__=='__main__':
    G=json.load(open('with-facts.json'))['facts']; G={k:v for k,v in G.items()}; G.update(f1.G(.16,160)); ev=list(cert.m.events(cert.m.st(''),cert.m.st("'")))
    from multiprocessing import Pool
    for a in eval(sys.argv[1]):
        json.dump({'lines':lines(*a),'facts':G},open(S+'true.json','w'))
        with Pool(3) as p: R=p.map(cert.query,[(S+'true.json',e,n,15,5) for e in ev for n in ('P0','P1')])
        print(a,[(r[0],r[1]) for r in R if r[3]!='unsat'],flush=True)
        if len(sys.argv)>2: [print('  ',r[0],r[1],F.say(r[5])) for r in R if r[5]]
