"""wide_print.py's 11 x 5 print as JSON for explore/sim2. usage: wide_json.py GATE COAL SAND > print.json"""
import json, sys
gate, coal, sand = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]); rot = {'East':0,'North':1,'West':2,'South':3}
sm=[0,3,6,9]; ts=[]
def t(b,x,y,r='East',**k): ts.append(dict(block=b,x=x,y=y,rot=rot[r],**k))
for x in sm: t('silicon-smelter',x,0)
t('power-node',5,0,links=[[x,0] for x in sm])
T='titanium-conveyor'
for x,b in {0:T,1:gate,2:'junction',3:gate,4:T,5:T,6:gate,7:T,8:'junction',10:T}.items(): t(b,x,2)
t('inverted-sorter',9,2,item='sand')
for x in (0,1,3,4,5,6,7): t(T,x,4)
t('router',2,4); t(T,8,4,'South'); t(T,2,3,'South'); t(T,8,3,'South')
for x in (2,8): t('inverted-sorter',x,1,item='coal')
print(json.dumps(dict(name=f'wide 11x5 {gate} {coal}/{sand}',tiles=ts,inlets=[dict(item='sand',x=0,y=2,rate=sand,**{'from':'west'}),dict(item='coal',x=0,y=4,rate=coal,**{'from':'west'})],outlets=[dict(x=10,y=2,side='east')],nodes=[[5,0]],want=4.55)))
