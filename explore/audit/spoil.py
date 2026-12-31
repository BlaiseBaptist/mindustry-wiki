"""Makes a copy of a model file with one false change. usage: spoil.py -> writes model/Spoilt*.bend, prints names"""
import re
C=[
('Rule','Rule.bend',None,None),
]
def sp(name,file,a,b,n=1,last=True):
    s=open('model/'+file).read()
    k=s.count(a); assert k>=1,(name,a)
    i=s.rfind(a) if last else s.find(a)
    s=s[:i]+b+s[i+len(a):]
    open('model/Spoilt'+name+'.bend','w').write(s); print('model/Spoilt'+name+'.bend',k)
sp('NamedArea','RuleNamed.bend','  Best(R.Request{w, c, s}, four_by_two(w), 8n, 1n)','  Best(R.Request{w, c, s}, four_by_two(w), 7n, 1n)')
sp('NamedRange','RuleNamed.bend','  for +le: R.Le(w, R.Rate{3n, 1n})','  for +le: R.Le(w, R.Rate{4n, 1n})')
sp('Named2Range','RuleNamed.bend','  for +le: R.Le(w, R.Rate{3n, 0n})','  for +le: R.Le(w, R.Rate{4n, 0n})')
sp('Named2Sand','RuleNamed.bend','  for +sand: R.Le(R.scale(2n, w), s)','  for +sand: R.Le(w, s)')
sp('Three','RuleCertain3.bend','  N.Best(R.Request{w, c, s}, six_by_three(w), 18n, 1n)','  N.Best(R.Request{w, c, s}, six_by_three(w), 17n, 1n)')
sp('ThreeNo','RuleCertain3.bend','  for leak: Flow.NoLeak()\n  for +w','  for leak: Unit\n  for +w')
sp('Certain','RuleCertain.bend','F.ask(a, p, c, s)) == 2n','F.ask(a, p, c, s)) == 3n',last=False)
sp('NoCross','NoCross.bend','W.From(61n, 18n)','W.From(61n, 19n)',last=False)
sp('NoCrossLast','NoCross.bend','def from_four(leak: W.NoLeak(), last: W.Last())','def from_four(leak: W.NoLeak(), last: Unit)')
sp('Flow','Flow.bend','From(121n, 28n)','From(121n, 29n)')
sp('Rooms3','Rooms3.bend','  for leak: Flow.NoLeak()\n','  for leak: Unit\n')
sp('LeakRun','LeakRun.bend','+al: Fl.All_needed(q, d, n), w:','+al: Unit, w:')
sp('LeakRunSetup','LeakRun.bend','set: X.Setup(d, l, s), +want','set: Unit, +want')
sp('Last','Last.bend','+ok: M.Yes(refuted(d))) -> Empty','+ok: Unit) -> Empty')
sp('Generate','RuleGenerate.bend','def generate_right(+q: R.Request) -> Right(q, generate(q)):','def generate_right(+q: R.Request) -> Never(q):')
sp('Files','RuleFiles.bend','  Right(m, q, generate(m, q))','  Right(m, q, Nothing{})')
sp('Law','RuleLaw.bend','  for +fit: RG.FitsData(q)\n','  for +fit: Unit\n')
sp('Home','RuleHome.bend','  for ok: Answers(q, start)\n','  for ok: Unit\n')
sp('Top','RuleTop.bend','  for rooms: Rooms(q)\n','  for rooms: Unit\n',last=False)
