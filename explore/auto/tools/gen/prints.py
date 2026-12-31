import sys,os; sys.path.insert(0,'/tmp/gen'); sys.path.insert(0,'/home/user/mindustry-wiki/explore/auto')
from cert import *
def load(f): return prints(open(os.path.join(MODEL,f)).read())
def one(name,term,design,doc):
    ks,rest,k=cert(design)
    return f'''# {doc}
def ks_{name}() -> +List<Sp.Spot>:
  [{(","+chr(10)+"    ").join(ks)}]

def ok_{name}() -> M.Yes(Au.ok({term}, ks_{name}(), {rest})):
  {{==}}

law auto_{name}:
  Up.AnyUp({term}, Tb.rate(Nat.mul(30n, {k}n)))

def auto_{name}():
  Au.sound({term}, ks_{name}(), {rest}, ok_{name}())

'''
HEAD='''import Base
import ./AnyUp.bend as Up
import ./Auto.bend as Au
import ./AutoSpot.bend as Sp
import ./Drift.bend as Dr
import ./Machine.bend as M
'''
if __name__=="__main__":
    T_=load('Table.bend'); G_=load('ThreeGood.bend')
    H=HEAD+'''import ./Table.bend as Tb
import ./ThreeGood.bend as Gd

# The prints that were proved by hand, each from its certificate alone.

'''
    H+=one("one","Tb.one()",T_['one'],"4x2, one smelter")+one("two","Tb.two()",T_['two'],"2x6, two smelters")+one("three","Tb.three()",T_['three'],"6x3 of cost 185, three smelters")+one("best3","Gd.three()",G_['three'],"6x3 of cost 192, three smelters")
    open('/home/user/mindustry-wiki/model/AutoPrints.bend','w').write(H.rstrip()+"\n")
