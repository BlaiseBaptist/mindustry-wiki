# Writes the part of model/SixSeam.bend that names every entry of its lists (dishes_open to every).
p='model/SixSeam.bend'; s=open(p).read()
i=s.index("def Dishes6("); j=s.index("def shape(+w")
L=[]
def opener(fn,Ty,names,ty,shape0,oneTy,one,none):
    n=len(names); lst="["+", ".join(names)+"]"
    sig="".join(f"Sigma<&2, &2, {ty}, +{x} => " for x in names)
    L.append(f"def {Ty}(+z: +List<{ty}>) -> Data:\n  {sig}{{{lst} == z : +List<{ty}>}}{'>'*n}\n")
    P=lambda k:"".join(f"{y} <> " for y in names[:k])
    V=lambda k:"".join(f"+{y}: {ty}, " for y in names[:k])
    L.append(f"def {fn}{n}(+z: +List<{ty}>, {V(n)}+r: +List<{ty}>, +eq: {{{P(n)}r == z : +List<{ty}>}}, +n: {{Nil{{}} == r : +List<{ty}>}}) -> {Ty}(z):")
    L.append("  ("+", (".join(names)+f", (%Equal.sym(+List<{ty}>, Nil{{}}, r, n) : {{{P(n)}_ == z : +List<{ty}>}}\n    eq)"+")"*n+"\n")
    for k in range(n-1,-1,-1):
        x=names[k]; nm="".join(f"{y}, " for y in names[:k])
        L.append(f"def {fn}{k}(+z: +List<{ty}>, {V(k)}+r0: +List<{ty}>, +e0: {{{P(k)}r0 == z : +List<{ty}>}}, w: {oneTy(k,'r0')}) -> {Ty}(z):")
        L.append(f"  (+{x}, w1) = w\n  (+r, w2) = w1\n  (+eq, +hh) = w2")
        nxt=one(k+1,'r','hh') if k+1<n else f"{none}(r, hh)"
        L.append(f"  {fn}{k+1}(z, {nm}{x}, r, (%Equal.sym(+List<{ty}>, {x} <> r, r0, eq) : {{{P(k)}_ == z : +List<{ty}>}}\n    e0), {nxt})\n")
    L.append(f"def {fn}(+z: +List<{ty}>, +h: {shape0}) -> {Ty}(z):\n  {fn}0(z, z, {{==}}, {one(0,'z','h')})\n")
T=["N.Rope{En.Coal{}, [0n, 1n]}","N.Rope{En.Sand{}, [3n, 5n, 4n]}"]
A=[("En.Sand{}","[0n, 1n, 3n]"),("En.Sand{}","[2n, 5n]"),("En.Coal{}","[0n, 3n, 4n]"),("En.Coal{}","[1n, 2n, 3n, 5n]")]
tr=lambda i:"["+", ".join(T[i:])+"]" if T[i:] else "Nil{}"
ar=lambda i:"["+", ".join("N.Rope{%s, %s}"%q for q in A[i:])+"]" if A[i:] else "Nil{}"
opener("dishes_open","Dishes6",list("abcdef"),"N.Dish","N.Dishes(6n, z)",lambda i,r:f"OneDish({5-i}n, {r})",lambda i,r,h:f"one_dish({5-i}n, {r}, {h})","no_dish")
opener("tanks_open","Tanks2",["p","q"],"N.Tank","N.Tanks(N.w_taps(wire()), z)",lambda i,r:f"OneTank({tr(i+1)}, {r})",lambda i,r,h:f"one_tank({T[i]}, {tr(i+1)}, {r}, {h})","no_tank")
opener("cranes_open","Cranes4",["u","v","x","y"],"N.Crane","N.Cranes(N.w_arms(wire()), z)",lambda i,r:f"OneCrane({ar(i+1)}, {r})",lambda i,r,h:f"one_crane({A[i][0]}, {A[i][1]}, {ar(i+1)}, {r}, {h})","no_crane")
s=s[:i]+"\n".join(L)+'''
# So a fact about every named state is one about every state.
def every_go(~G: N.Nums -> Type, g: Every(~G), +ds: +List<N.Dish>, +es: +List<N.Tank>, +ls: +List<N.Tank>, +cs: +List<N.Crane>, wd: Dishes6(ds), we: Tanks2(es), wl: Tanks2(ls), wc: Cranes4(cs)) -> G(N.Nums{ds, es, ls, cs}):
  (+a, (+b, (+c, (+d, (+e, (+f, +ed)))))) = wd
  (+p, (+q, +ee)) = we
  (+pl, (+ql, +el)) = wl
  (+u, (+v, (+x, (+y, +ec)))) = wc
  %ed : G(N.Nums{_, es, ls, cs})
  %ee : G(N.Nums{[a, b, c, d, e, f], _, ls, cs})
  %el : G(N.Nums{[a, b, c, d, e, f], [p, q], _, cs})
  %ec : G(N.Nums{[a, b, c, d, e, f], [p, q], [pl, ql], _})
  g(a, b, c, d, e, f, p, q, pl, ql, u, v, x, y)

def every(~G: N.Nums -> Type, g: Every(~G), x: N.Nums, +h: N.Shape(wire(), x)) -> G(x):
  match x:
    case N.Nums{+ds, +es, +ls, +cs}:
      (+hd, h1) = h
      (+he, h2) = h1
      (+hl, +hc) = h2
      every_go(~G, g, ds, es, ls, cs, dishes_open(ds, hd), tanks_open(es, he), tanks_open(ls, hl), cranes_open(cs, hc))

'''+s[j:]
open(p,'w').write(s)
