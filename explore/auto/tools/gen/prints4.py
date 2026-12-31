# usage: prints4.py FILE PRINT SUFFIX EXPR COMMENT  : adds a print with its certificate to AutoPrints.bend
import sys; sys.path.insert(0,'/home/user/mindustry-wiki/explore/auto')
from cert import *
f,n,x,e,c=sys.argv[1:6]
ks,rest,k=cert(prints(open(os.path.join(MODEL,f)).read())[n])
o=f"\n# {c}\ndef ks_{x}() -> +List<Sp.Spot>:\n  ["+",\n    ".join(ks)+f"]\n\ndef ok_{x}() -> M.Yes(Au.ok({e}, ks_{x}(), {rest})):\n  {{==}}\n\nlaw auto_{x}:\n  Up.AnyUp({e}, Tb.rate(Nat.mul(30n, {k}n)))\n\ndef auto_{x}():\n  Au.sound({e}, ks_{x}(), {rest}, ok_{x}())\n"
open(os.path.join(MODEL,'AutoPrints.bend'),'a').write(o)
