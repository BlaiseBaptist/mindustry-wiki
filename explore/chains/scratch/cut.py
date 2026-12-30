import sys
s=open('/home/user/mindustry-wiki/model/LinkNot.bend').read()
marks={'a':'# ---- 1. On time in','b':'def not_on_time','c':'# ---- 2. Too late','d':'def join(','e':'def round()','f':'def four()','g':'def again_one','h':'# What is made doesn'}
for k,m in marks.items(): open(f'/home/user/mindustry-wiki/model/Zz{k}.bend','w').write(s[:s.index(m)])
