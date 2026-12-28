import sys,re; sys.path.insert(0,'explore/more/gen')
from lib import *
US=["ua","u3","uc","ue","u2","u11"]; ZS=["z1","z6","z9"]; NS=["n1","n6","n9","n12","n13"]
KU={0:"ua",3:"u3",7:"uc",8:"ue",2:"u2",11:"u11",1:"z1",6:"z6",9:"z9"}; KN={1:"n1",6:"n6",9:"n9",12:"n12",13:"n13"}
OV=US+ZS+NS; keys=list(KU)
decl=lambda vs: ", ".join(f"+{v}: Nat" for v in vs)
def O(n,todo,done,**r): return f"S.Ord({n}, {todo}, {done}, "+", ".join(r.get(v,v) for v in OV)+")"
s='''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Order.bend as Or
import ./SixByFourCoal.bend as Co
import ./SixByFourState.bend as S
import ./Timing.bend as T

# The update list of the 6x4 print: a block is updated, a belt falls asleep or wakes.

# a: how often it is still listed after its visit, b: how often it was updated.
def was_listed(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, h: M.Both({1n+a == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) ->
    M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat}))):
  (x, y0) = h
  was_go(a, b, u, nod, x, y0)

def was_go(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, +x: {1n+a == u : Nat}, y0: {Nat.add(u, Nat.add(b, nod)) == 1n : Nat}) ->
    M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat}))):
  +y = {(%Equal.sym(Nat, 1n+a, u, x) : {Nat.add(_, Nat.add(b, nod)) == 1n : Nat}
    y0) : {1n+Nat.add(a, Nat.add(b, nod)) == 1n : Nat}}
  +z = {A.succ_inj(Nat.add(a, Nat.add(b, nod)), 0n, y) : {Nat.add(a, Nat.add(b, nod)) == 0n : Nat}}
  +a0 = {left_zero(a, Nat.add(b, nod), z) : {a == 0n : Nat}}
  +r = {(%a0 : {Nat.add(_, Nat.add(b, nod)) == 0n : Nat}
    z) : {Nat.add(b, nod) == 0n : Nat}}
  +b0 = {left_zero(b, nod, r) : {b == 0n : Nat}}
  (Equal.trans(Nat, u, 1n+a, 1n, Equal.sym(Nat, 1n+a, u, x), Equal.cong(Nat, Nat, k => 1n+k, a, 0n, a0)), (a0, (b0, (%b0 : {Nat.add(_, nod) == 0n : Nat}
    r))))

def left_zero(a: Nat, b: Nat, h: {Nat.add(a, b) == 0n : Nat}) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+c:
      Empty.absurd({1n+c == 0n : Nat}, A.succ_zero(Nat.add(c, b), h))

# It was updated and isn't asleep.
def now_done(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 0n : Nat}, h: M.Both({1n+a == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) ->
    M.Both({a == 0n : Nat}, {Nat.add(1n+b, nod2) == 1n : Nat}):
  done_go(a, b, u, nod, nod2, z, was_listed(a, b, u, nod, h))

def done_go(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 0n : Nat}, h: M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat})))) ->
    M.Both({a == 0n : Nat}, {Nat.add(1n+b, nod2) == 1n : Nat}):
  (p, h1) = h
  (q, h2) = h1
  (r, t) = h2
  (q, (%Equal.sym(Nat, b, 0n, r) : {Nat.add(1n+_, nod2) == 1n : Nat}
    %Equal.sym(Nat, nod2, 0n, z) : {1n+_ == 1n : Nat}
    {==}))

# It fell asleep, and the last entry of the list took its place.
def now_asleep(+rest: +List<Nat>, +k: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 1n : Nat}, h: M.Both({1n+Or.tally(rest, k) == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) ->
    M.Both({Or.tally(M.swap(rest), k) == 0n : Nat}, {Nat.add(b, nod2) == 1n : Nat}):
  asleep_go(rest, k, b, u, nod, nod2, z, was_listed(Or.tally(rest, k), b, u, nod, h))

def asleep_go(+rest: +List<Nat>, +k: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 1n : Nat}, h: M.Both({u == 1n : Nat}, M.Both({Or.tally(rest, k) == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat})))) ->
    M.Both({Or.tally(M.swap(rest), k) == 0n : Nat}, {Nat.add(b, nod2) == 1n : Nat}):
  (p, h1) = h
  (q, h2) = h1
  (r, t) = h2
  (Equal.trans(Nat, Or.tally(M.swap(rest), k), Or.tally(rest, k), 0n, Or.count_swap(rest, k), q), (%Equal.sym(Nat, b, 0n, r) : {Nat.add(_, nod2) == 1n : Nat}
    z))

def swapped(+rest: +List<Nat>, +done: +List<Nat>, +k: Nat, +u: Nat, +nod: Nat, h: S.Listed(rest, done, k, u, nod)) -> S.Listed(M.swap(rest), done, k, u, nod):
  (p, q) = h
  (Equal.trans(Nat, Or.tally(M.swap(rest), k), Or.tally(rest, k), u, Or.count_swap(rest, k), p), q)

# Block i wakes, k is another.
def others_wake(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +k: Nat, +u: Nat, +nod: Nat, +ne: {Or.one(i, k) == 0n : Nat}, h: S.Listed(todo, done, k, u, nod)) -> S.Listed(M.wake(True{}, i, todo), done, k, u, nod):
  (p, q) = h
  (Equal.trans(Nat, Or.tally(M.wake(True{}, i, todo), k), Nat.add(Or.tally(todo, k), Or.one(i, k)), u, Or.count_wake(todo, i, k),
    (%Equal.sym(Nat, Or.one(i, k), 0n, ne) : {Nat.add(Or.tally(todo, k), _) == u : Nat}
      Equal.trans(Nat, Nat.add(Or.tally(todo, k), 0n), Or.tally(todo, k), u, A.add_zero(Or.tally(todo, k)), p))), q)

def eq_le(+a: Nat, -b: Nat, e: {a == b : Nat}) -> T.Le(a, b):
  %e : T.Le(a, _)
  A.le_refl(a)

def zero(a: Nat, h: T.Le(a, 0n)) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+c:
      Empty.absurd({1n+c == 0n : Nat}, A.false_true(h))

# It slept: then it is not listed and wasn't updated.
def slept(+u: Nat, +b: Nat, +nod: Nat, +z: {nod == 1n : Nat}, +q: {Nat.add(u, Nat.add(b, nod)) == 1n : Nat}) -> M.Both({u == 0n : Nat}, {b == 0n : Nat}):
  +le = {(%z : T.Le(Nat.add(u, Nat.add(b, _)), 1n)
    eq_le(Nat.add(u, Nat.add(b, nod)), 1n, q)) : T.Le(Nat.add(u, Nat.add(b, 1n)), 1n)}
  (zero(u, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.K{1n}}], [u, b], (le, Unit{}), {==})),
    zero(b, T.lin(T.Claim{T.V{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.K{1n}}], [u, b], (le, Unit{}), {==})))

# The belt itself wakes and will be updated.
def woken(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +u: Nat, +nod: Nat, +one: {Or.one(i, i) == 1n : Nat}, +z: {nod == 1n : Nat}, h: S.Listed(todo, done, i, u, nod)) -> S.Listed(M.wake(True{}, i, todo), done, i, 1n, 0n):
  (p, q) = h
  woken_go(todo, done, i, u, one, p, slept(u, Or.tally(done, i), nod, z, q))

def woken_go(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +u: Nat, +one: {Or.one(i, i) == 1n : Nat}, +p: {Or.tally(todo, i) == u : Nat}, s: M.Both({u == 0n : Nat}, {Or.tally(done, i) == 0n : Nat})) -> S.Listed(M.wake(True{}, i, todo), done, i, 1n, 0n):
  (x, y) = s
  (Equal.trans(Nat, Or.tally(M.wake(True{}, i, todo), i), Nat.add(Or.tally(todo, i), Or.one(i, i)), 1n, Or.count_wake(todo, i, i),
    (%Equal.sym(Nat, Or.tally(todo, i), 0n, Equal.trans(Nat, Or.tally(todo, i), u, 0n, p, x)) : {Nat.add(_, Or.one(i, i)) == 1n : Nat}
      one)), (%Equal.sym(Nat, Or.tally(done, i), 0n, y) : {1n+Nat.add(_, 0n) == 1n : Nat}
    {==}))

def was_one(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, h: M.Both({1n+a == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) -> M.Both({u == 1n : Nat}, {nod == 0n : Nat}):
  one_go(a, b, u, nod, was_listed(a, b, u, nod, h))

def one_go(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, h: M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat})))) -> M.Both({u == 1n : Nat}, {nod == 0n : Nat}):
  (p, h1) = h
  (q, h2) = h1
  (r, t) = h2
  (p, t)

'''
def dz(**r): return "S.dozing("+", ".join(r.get(v,v) for v in NS)+")"
def split(k,extra,h,todo,n):  # names of parts
    return tup([f"k{j}" for j in keys]+["kt","kd","kl","kf"])
P=split(0,0,0,0,0)
hdr=lambda: "+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, "+decl(OV)
def nodpos(b): return NS.index("n"+str(b))
def rest_nods(b,val):
    xs=[val if v==f"n{b}" else f"S.nods({v})" for v in NS]
    return xs
# arithmetic: with atoms nods 0..4, len rest 5, len done 6, n 7, new nod 8
def V(i): return f"T.V{{{i}n}}"
def Pl(*a):
    r=a[-1]
    for x in reversed(a[:-1]): r=f"T.Plus{{{x}, {r}}}"
    return r
K=lambda i:f"T.K{{{i}n}}"
atoms="["+", ".join([f"S.nods({v})" for v in NS]+["M.len(rest)","M.len(done)","n"])+"]"
D=Pl(*[V(i) for i in range(5)])
def two(x): return f"T.Times{{2n, {x}}}"
# visit of k: k in keys or 12,13,14,15
def visit(k):
    b=k in KN
    r={}
    args=hdr()
    if k in KU: r[KU[k]]="0n"
    if b: args+=", +nap: Nat, +up: {S.nods(nap) == 0n : Nat}"; r[KN[k]]="nap"
    u=f", h: {O('1n+n',f'Con{{{k}n, rest}}','done')}"
    s=f"def visit_{k}({args}{u}) -> {O('n','rest',f'Con{{{k}n, done}}',**r)}:\n  {P} = h\n"
    ks=[]
    for j in keys:
        if j==k: ks.append(f"now_done(Or.tally(rest, {k}n), Or.tally(done, {k}n), {KU[k]}, {'S.nods('+KN[k]+')' if b else '0n'}, {'S.nods(nap)' if b else '0n'}, {'up' if b else '{==}'}, k{j})")
        else: ks.append(f"k{j}")
    i=NS.index(KN[k]) if b else None
    D2=Pl(*[K(0) if b and q==i else V(q) for q in range(5)])
    ln=f"T.lin(T.Claim{{{Pl(V(5),K(1),V(6),D2)}, {K(13)}}}, [T.Claim{{{Pl(K(1),V(5),V(6),D)}, {K(13)}}}], {atoms}, (kl, Unit{{}}), {{==}})"
    fu=f"T.lin(T.Claim{{{Pl(D2,two(V(5)))}, {V(7)}}}, [T.Claim{{{Pl(D,two(Pl(K(1),V(5))))}, {Pl(K(1),V(7))}}}], {atoms}, (kf, Unit{{}}), {{==}})"
    if b:
        nn=[("_" if v==KN[k] else f"S.nods({v})") for v in NS]
        def ad(z):
            r=z[-1]
            for x in reversed(z[:-1]): r=f"Nat.add({x}, {r})"
            return r
        sy=f"%Equal.sym(Nat, S.nods(nap), 0n, up) : "
        ln=f"({sy}T.Le(Nat.add(M.len(rest), Nat.add(1n+M.len(done), {ad(nn)})), 13n)\n      {ln})"
        fu=f"({sy}T.Le(Nat.add({ad(nn)}, Nat.mul(2n, M.len(rest))), n)\n      {fu})"
    s+="  "+tup(ks+["M.snd({S.known("+str(k)+"n) == True{} : Bool}, Or.All(~S.known, rest), kt)","({==}, kd)",ln,fu])+"\n\n"
    if k in KU:
        s+=f"def due_{k}({hdr()}{u}) -> M.Both({{{KU[k]} == 1n : Nat}}, {{{'S.nods('+KN[k]+')' if b else '0n'} == 0n : Nat}}):\n  {P} = h\n  was_one(Or.tally(rest, {k}n), Or.tally(done, {k}n), {KU[k]}, {'S.nods('+KN[k]+')' if b else '0n'}, k{k})\n\n"
    return s
def ad(z):
    r=z[-1]
    for x in reversed(z[:-1]): r=f"Nat.add({x}, {r})"
    return r
def sleep(k):
    r={KN[k]:"nap"}
    if k in KU: r[KU[k]]="0n"
    s=f"def sleep_{k}({hdr()}, +nap: Nat, +dn: {{S.nods(nap) == 1n : Nat}}, h: {O('1n+n',f'Con{{{k}n, rest}}','done')}) -> {O('n','M.swap(rest)','done',**r)}:\n  {P} = h\n"
    ks=[]
    for j in keys:
        nod=f"S.nods({KN[j]})" if j in KN else "0n"
        if j==k: ks.append(f"now_asleep(rest, {k}n, Or.tally(done, {k}n), {KU[k]}, {nod}, S.nods(nap), dn, k{j})")
        else: ks.append(f"swapped(rest, done, {j}n, {KU[j]}, {nod}, k{j})")
    i=NS.index(KN[k]); D2=Pl(*[K(1) if q==i else V(q) for q in range(5)])
    nn=[("_" if v==KN[k] else f"S.nods({v})") for v in NS]; n1=[x.replace("_","1n") if x=="_" else x for x in nn]; n2=[x if x!="_" else "S.nods(nap)" for x in nn]
    ln=f"T.lin(T.Claim{{{Pl(V(5),V(6),D2)}, {K(13)}}}, [T.Claim{{{Pl(K(1),V(5),V(6),D)}, {K(13)}}}], {atoms}, (kl, Unit{{}}), {{==}})"
    fu=f"T.lin(T.Claim{{{Pl(D2,two(V(5)))}, {V(7)}}}, [T.Claim{{{Pl(D,two(Pl(K(1),V(5))))}, {Pl(K(1),V(7))}}}], {atoms}, (kf, Unit{{}}), {{==}})"
    sy="%Equal.sym(Nat, S.nods(nap), 1n, dn) : "; sl="%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : "
    ln=f"({sl}T.Le(Nat.add(_, Nat.add(M.len(done), {ad(n2)})), 13n)\n      {sy}T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), {ad(nn)})), 13n)\n      {ln})"
    fu=f"({sl}T.Le(Nat.add({ad(n2)}, Nat.mul(2n, _)), n)\n      {sy}T.Le(Nat.add({ad(nn)}, Nat.mul(2n, M.len(rest))), n)\n      {fu})"
    s+="  "+tup(ks+[f"Or.all_swap(~S.known, rest, M.snd({{S.known({k}n) == True{{}} : Bool}}, Or.All(~S.known, rest), kt))","kd",ln,fu])+"\n\n"
    return s
def wake(k):
    r={KN[k]:"0n",KU[k]:"1n"}
    s=f"def wake_{k}({hdr()}, +dn: {{S.nods({KN[k]}) == 1n : Nat}}, h: {O('n','rest','done')}) -> {O('1n+n',f'M.wake(True{{}}, {k}n, rest)','done',**r)}:\n  {P} = h\n"
    ks=[]
    for j in keys:
        nod=f"S.nods({KN[j]})" if j in KN else "0n"
        if j==k: ks.append(f"woken(rest, done, {k}n, {KU[k]}, {nod}, {{==}}, dn, k{j})")
        else: ks.append(f"others_wake(rest, done, {k}n, {j}n, {KU[j]}, {nod}, {{==}}, k{j})")
    i=NS.index(KN[k]); D2=Pl(*[K(0) if q==i else V(q) for q in range(5)]); D1=Pl(*[K(1) if q==i else V(q) for q in range(5)])
    nn=[("_" if v==KN[k] else f"S.nods({v})") for v in NS]; n2=[x if x!="_" else "S.nods(0n)" for x in nn]
    sl=f"%Equal.sym(Nat, M.len(M.wake(True{{}}, {k}n, rest)), 1n+M.len(rest), Or.len_wake(rest, {k}n)) : "
    hl=f"(%dn : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), {ad(nn)})), 13n)\n        kl)"
    hf=f"(%dn : T.Le(Nat.add({ad(nn)}, Nat.mul(2n, M.len(rest))), n)\n        kf)"
    ln=f"({sl}T.Le(Nat.add(_, Nat.add(M.len(done), {ad(n2)})), 13n)\n      T.lin(T.Claim{{{Pl(K(1),V(5),V(6),D2)}, {K(13)}}}, [T.Claim{{{Pl(V(5),V(6),D1)}, {K(13)}}}], {atoms}, ({hl}, Unit{{}}), {{==}}))"
    fu=f"({sl}T.Le(Nat.add({ad(n2)}, Nat.mul(2n, _)), 1n+n)\n      T.lin(T.Claim{{{Pl(D2,two(Pl(K(1),V(5))))}, {Pl(K(1),V(7))}}}, [T.Claim{{{Pl(D1,two(V(5)))}, {V(7)}}}], {atoms}, ({hf}, Unit{{}}), {{==}}))"
    s+="  "+tup(ks+[f"Or.all_wake(~S.known, rest, {k}n, kt, {{==}})","kd",ln,fu])+"\n\n"
    return s
for k in [0,3,7,8,2,11,1,6,9,12,13,14,15]: s+=visit(k)
for k in [1,6,9,12,13]: s+=sleep(k)
for k in [1,6,9]: s+=wake(k)
open('model/SixByFourOrder.bend','w').write(topo(s))
