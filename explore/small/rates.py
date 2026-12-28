"""Lowest silicon/s of prints over nine supplies and random orders, Nominal (till the state repeats) and Float.
   rates.py 'DIR/*.json' ORDERS FLOAT_SECONDS RATE,RATE...   (SIM2: the simulator's program)
   -1: coal or sand gets out, -2: no repeat found in time."""
import json,glob,subprocess,sys,re,os,collections
from concurrent.futures import ThreadPoolExecutor
S=''; sim=os.environ.get('SIM2', os.path.join(os.path.dirname(os.path.abspath(__file__)), '../sim2/target/release/sim2'))
CAP={'phase-conveyor':30,'conveyor':4}
src,count,secs=sys.argv[1],sys.argv[2],sys.argv[3]; R=list(map(float,sys.argv[4].split(',')))
out=S+'rv/'; os.makedirs(out,exist_ok=True)
def cap(d,i):
    t=next(t for t in d['tiles'] if t['x']==i['x'] and t['y']==i['y'] and t['block']!='silicon-smelter'); return CAP.get(t['block'],11)
def one(f):
    d=json.load(open(f)); n=d['name']; res={}
    cc=cap(d,next(i for i in d['inlets'] if i['item']=='coal')); cs=cap(d,next(i for i in d['inlets'] if i['item']=='sand'))
    for r in R:
        lows={}
        for a in (0,.5,1):
            for b in (0,.25,1):
                c=r+a*(cc-r); s=2*r+b*(cs-2*r)
                e=json.loads(json.dumps(d)); e['want']=r
                for i in e['inlets']: i['rate']=round(c if i['item']=='coal' else s,4)
                p=f'{out}{n}-{r}-{a}-{b}.json'; json.dump(e,open(p,'w'))
                for tim,lim in (('nominal',['--ticks','1000000']),('float',['--seconds',secs])):
                    o=subprocess.run([sim,'orders','--timing',tim,*lim,'--count',count,p],capture_output=True,text=True).stdout
                    m=re.search(r'lowest rate ([\d.]+)',o); bad=re.search(r'leak|fault|coal out|sand out',o)
                    v=-1 if bad else -2 if 'no repeat' in o else float(m.group(1)) if m else r
                    lows[(tim[0],a,b)]=v
                os.remove(p)
        w=min(lows,key=lows.get); res[r]=(lows[w],w)
    return n,res
fs=sorted(glob.glob(S+src),key=lambda f:int(re.findall(r'(\d+)\.json',f)[0]))
with ThreadPoolExecutor(3) as ex:
    for n,r in ex.map(one,fs): print(n,{k:v for k,v in r.items()})
