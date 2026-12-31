import re,sys; sys.path.insert(0,'/tmp/gen')
from fed3 import old,patch,D
o=old("AutoRide"); r=patch(o)
r=r.replace("import ./AutoSpot.bend as Sp\n","import ./AutoScene.bend as Sc\nimport ./AutoSpot.bend as Sp\n",1) if "import ./AutoScene" not in r else r
r=r.replace("qc: Bool, js: Nat, qs: Bool","qc: Pl.Lip, js: Nat, qs: Pl.Lip")
# Facts
i=r.index("def Facts("); j=r.index("\n\n",i); f=r[i:j]
def yes(j_,I,en,di,ba): return "M.Both(M.Yes(Pl.some(Pl.Opens{%s, False{}}, Mo.outs(3n, parts, %s, B.part_at(parts, %s), %s, B.supply(%s), M.%s{}))), "%(j_,en,en,di,ba,I)
for a in (yes("jc","Coal","enc","dic","bac"),yes("js","Sand","ens","dis","bas")):
    assert a in f; f=f.replace(a,"")
f=f[:-2]
r=r[:i]+f+r[j:]
# Inv
i=r.index("def Inv("); j=r.index("\n\n",i); f=r[i:j]
assert f.count("T.Le(clock, 19n)")==1
f=f.replace("T.Le(clock, 19n)","M.Both(T.Le(clock, 19n), Sc.Lit(warm, cells))"); r=r[:i]+f+r[j:]
# day_from
r=r.replace("""  (f1, f2) = fr
  (+frc, f1b) = f1
  (+duc, f1c) = f1b
  (getc, cac) = f1c
  (+frs, f2b) = f2
  (+dus, f2c) = f2b
  (gets, cas) = f2c
""","  (frc, frs) = fr\n")
# ride
r=r.replace("""      (wc, fa_10) = fa_9
      (ws, fa_11) = fa_10
""","").replace("(few, fa_12) = fa_11","(few, fa_12) = fa_9").replace("      (lc19, iz_1) = iz\n","      (lcl, iz_1) = iz\n      (lc19, lit) = lcl\n")
# step_new
l=[x for x in r.split("\n") if "(vs2, (wc," in x]; assert len(l)==1
print(l[0][l[0].index("(vs2, (wc,"):][:400])
n=l[0]
a=n.index("(wc, (ws, "); 
# remove two closers of the facts tuple
k=a; n=n.replace("(wc, (ws, ","",1)
k=a; d=1  # inside "(few" onward; find where the enclosing tuple level closes
depth=0
while True:
    c=n[k]
    if c=='(' : depth+=1
    if c==')':
        depth-=1
        if depth==0: break
    k+=1
# after closing (few ...), the next two ")" belong to wc,ws
assert n[k+1:k+3]=="))"; n=n[:k+1]+n[k+3:]
assert n.count("later_low(clock, lc19)")==1
n=n.replace("later_low(clock, lc19)","(later_low(clock, lc19), Inl{{==}})")
r=r.replace(l[0],n)
open(D+'AutoRide.bend','w').write(r)
