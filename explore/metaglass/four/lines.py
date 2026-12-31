#!/usr/bin/env python3
"""Writes model/KilnFourLine.bend: the two supply lines of the 6x4 with four kilns, after ../three/lines.py: the feeds, the belts' visits to the gates,
and what the line holds in a tick. line.py of ../two with other numbers, and TwoRuns' laws for a belt at another gate."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write, M
from line import holds, feeds
def tighter(t):
    """An open entrance means at most eight visits, not twelve: model/KilnFourGap.bend."""
    for a,b,n in (("T.Le(n, 12n)","T.Le(n, 8n)",1),("Nat.mul(l, 17n)","Nat.mul(l, 13n)",2),("x2 <= 17*ll","x2 <= 13*ll",1),("Nat.mul(17n, l), swap_mul(l, 17n)","Nat.mul(13n, l), swap_mul(l, 13n)",1),
        ("Nat.add(n1, 0n), 17n","Nat.add(n1, 0n), 13n",1),("N + 0 <= 17","N + 0 <= 13",1),("Q <= 12 := mx_le(n, 8n, 12n","Q <= 8 := mx_le(n, 8n, 8n",1),("N <= 12 := n12","N <= 8 := n12",1)):
        assert t.count(a)==n,(a,t.count(a)); t=t.replace(a,b)
    return t
P,CAP,N,W,UP=30,1264,4,8,8
src=open(M('TwoRuns')).read(); blocks={}
for p in re.split(r'\n(?=(?:# |def |type |law ))',src):
    m=re.match(r'def ([\w.]+)',p)
    if m: blocks[m.group(1)]=p.rstrip()
o=[holds('k',P,CAP,'supply',N,W,UP,40)+tighter(feeds('k',P,CAP,N,W,UP))]
o.append('''
# ---- The gates ----

def stock(k: Pot) -> Nat:
  match k:
    case Pot{x, y, w, v, f}:
      Nat.add(Nat.add(Nat.add(x, y), w), v)

def Fits(k: Pot) -> Data:
  match k:
    case Pot{+x, +y, +w, +v, f}:
      M.Both(T.Le(x, 10n), M.Both(T.Le(y, 10n), M.Both(T.Le(w, 10n), T.Le(v, 10n))))

def Full(k: Pot) -> Data:
  match k:
    case Pot{+x, +y, +w, +v, f}:
      M.Both(T.Le(10n, x), M.Both(T.Le(10n, y), M.Both(T.Le(10n, w), T.Le(10n, v))))

def Took(+k: Pot, m: Maybe<&2, Pot>) -> Data:
  match m:
    case None{}:
      Full(k)
    case Some{+j}:
      M.Both(Fits(j), Same(stock(j), 1n+stock(k)))

''')
import itertools
VS=['x','y','w','v']; LT=dict(x='X',y='Y',w='W',v='V'); bind=', '.join('+%s: Nat'%v for v in VS); loc=' ;; '.join(f'{LT[v]}: {v}' for v in VS)
S0='((X + Y) + W) + V'; add=lambda s: f'Nat.add(Nat.add(Nat.add({s[0]}, {s[1]}), {s[2]}), {s[3]})'
for v in VS:
    s1=S0.replace(LT[v],f'(1 + {LT[v]})'); g=add([('1n+' if u==v else '')+u for u in VS]); g0='1n+'+add(VS)
    o.append(f'''def one_{v}({bind}) -> Same({g}, {g0}):
  (@lin{{{s1} <= 1 + ({S0}) ;; {loc}}}@, @lin{{1 + ({S0}) <= {s1} ;; {loc}}}@)''')
TF=['True{}','False{}']
def res(gate,q,f):
    if gate=='lead': near,far,front=0,(3 if q[3] else 2 if q[2] else None),1
    else: near,far,front=2,(1 if q[1] else 0 if q[0] else None),3
    n=q[near]
    if n and far is not None: return near if (not f)==(gate=='lead') else far
    return near if n else far if far is not None else front if q[front] else None
for gate in ('lead','sand'):
    s=f'''def took_{gate}.at({', '.join(f'b{i}: Bool' for i in range(4))}, {bind}, f: Bool, {', '.join(f'+e{i}: {{Nat.is_lt({v}, 10n) == b{i} : Bool}}' for i,v in enumerate(VS))}, {', '.join(f'+h{i}: T.Le({v}, 10n)' for i,v in enumerate(VS))}) ->
    Took(Pot{{x, y, w, v, f}}, {gate}_if(b0, b1, b2, b3, Pot{{x, y, w, v, f}})):
  match b0 b1 b2 b3 f:
'''
    for q in itertools.product(TF,repeat=4):
        for f in TF:
            z=res(gate,[u[0]=='T' for u in q],f[0]=='T'); s+=f'    case {" ".join(q)} {f}:\n      '
            if z is None: l=[f'A.le_of_lt_false({v}, 10n, e{i})' for i,v in enumerate(VS)]; s+=f'({l[0]}, ({l[1]}, ({l[2]}, {l[3]})))\n'; continue
            h=[f'h{i}' for i in range(4)]; h[z]=f'A.succ_le_of_lt({VS[z]}, 10n, e{z})'
            s+=f"(({h[0]}, ({h[1]}, ({h[2]}, {h[3]}))), one_{VS[z]}(x, y, w, v))\n"
    o.append(s+f'''
def took_{gate}(k: Pot, +h: Fits(k)) -> Took(k, {gate}_in(k)):
  match k:
    case Pot{{+x, +y, +w, +v, f}}:
      (+h0, +r1) = h
      (+h1, +r2) = r1
      (+h2, +h3) = r2
      took_{gate}.at({', '.join(f'Nat.is_lt({v}, 10n)' for v in VS)}, x, y, w, v, f, {{==}}, {{==}}, {{==}}, {{==}}, h0, h1, h2, h3)''')
o.append('''
def took_ok(l: Bool, +k: Pot, +h: Fits(k)) -> Took(k, through(l, k)):
  match l:
    case True{}:
      took_lead(k, h)
    case False{}:
      took_sand(k, h)

# ---- A supply belt's visit ----
''')
for n in 'Done Jam stay1_ok gone1_ok at1_ok mv1_ok stay2_ok at2_ok mv2_ok stay3_ok jam3_ok at3_ok mv3_ok up_done Went top1 top2 top3 go1_ok go2_ok go3_ok went1 went2 went3'.split():
    t=blocks[n].replace('Sk','Pot')
    takes_l=re.search(r'(?<![\w.])(mv1|mv2|mv3|at2|at3|through)\(',t)
    t=re.sub(r'(?<![\w.])(mv1|mv2|mv3|through|took_ok|mv1_ok|mv2_ok|mv3_ok|go[123]_ok)\((?!\+|e: )',r'\1(l, ',t)
    t=re.sub(r'(?<![\w.])(at2|at3)\(',r'\1(l, ',t)
    t=re.sub(r'(?<![\w.])(at2_ok|at3_ok|top2|top3)\((?!end)',r'\1(l, ',t)
    if n in ('mv1_ok','mv2_ok','mv3_ok','at2_ok','at3_ok','top2','top3','go1_ok','go2_ok','go3_ok','went1','went2','went3'):
        t=t.replace(f'def {n}(',f'def {n}(+l: Bool, ',1).replace(f'def {n}(+l: Bool, l, ',f'def {n}(+l: Bool, ')
    o.append(t)
o.append('''
# ---- One supply line in a tick ----
#
# h: what was held for the kilns when the feeds were done, in ticks of work, with their credit g.
# j: items of the line in the print then. r: crafts that ended since.
def Line(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat) -> Data:
  M.Both(Fits(k), M.Both(Belt_f(e, b, lo), M.Both(Ended(d, b, lo), M.Both(K_k(m, l, h, g, len_f(e, b), 0n, d), Same(Nat.add(Nat.add(stock(k), size(b)), r), j)))))

def same_go(+a: Nat, +b: Nat, +c: Nat, +j: Nat, +e: Same(b, a), +h: Same(Nat.add(a, c), j)) -> Same(Nat.add(b, c), j):
  (+e1, +e2) = e
  (+h1, +h2) = h
  (@lin{B + C <= J ;; A: a ;; B: b ;; C: c ;; J: j ;; B <= A := e1 ;; A + C <= J := h1}@, @lin{J <= B + C ;; A: a ;; B: b ;; C: c ;; J: j ;; A <= B := e2 ;; J <= A + C := h2}@)

def Lined(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +r: Nat, +d: Nat, o: Out) -> Data:
  match o:
    case Out{+k1, +b1, +lo1}:
      Sigma<&2, &2, Nat, +e1 => Line(m, l, h, j, g, k1, b1, lo1, e1, r, 1n+d)>

def line_went(o: Out, d: Nat, +m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +r: Nat, +first: T.Le(d, 0n), +hl: T.Le(l, Nat.mul(4n, m)), +top: T.Le(g, Nat.mul(150n, m)),
  +up: T.Le(Nat.mul(30n, j), h), +went: Went(Nat.add(stock(k), size(b)), len_f(e, b), o), +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Lined(m, l, h, j, g, r, d, o):
  match o d went:
    case Out{+k1, +b1, +lo1} 1n+(+d) went:
      is_clash(Lined(m, l, h, j, g, r, 1n+d, Out{k1, b1, lo1}), first)
    case Out{+k1, +b1, +lo1} 0n Inl{(+fit, (+sm, (+e1, (+hb, (+en, +le)))))}:
      (f0, +l1) = ln
      (hb0, +l2) = l1
      (he0, +l3) = l2
      (+kk, +js) = l3
      (e1, (fit, (hb, (Inr{en}, (K_near_k(m, l, h, h, g, len_f(e, b), len_f(e1, b1), 0n, A.le_refl(h), le, top, kk),
        same_go(Nat.add(stock(k), size(b)), Nat.add(stock(k1), size(b1)), r, j, sm, js))))))
    case Out{Pot{+x1, +y1, +z1, +v1, +f1}, +b1, +lo1} 0n Inr{((+jx, (+jy, (+jz, +jv))), (+fit, (+sm, (+e1, (+hb, (+en, +le))))))}:
      (f0, +l1) = ln
      (hb0, +l2) = l1
      (he0, +l3) = l2
      (kk, +js) = l3
      +sj = {same_go(Nat.add(stock(k), size(b)), Nat.add(Nat.add(Nat.add(Nat.add(x1, y1), z1), v1), size(b1)), r, j, sm, js) : Same(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(x1, y1), z1), v1), size(b1)), r), j)}
      (e1, (fit, (hb, (Inr{en}, (K_jam_k(m, l, h, g, len_f(e1, b1), 0n, hl, full_held(x1, y1, z1, v1, size(b1), r, j, h, jx, jy, jz, jv, same_l(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(x1, y1), z1), v1), size(b1)), r), j, sj), up), le), sj)))))

# The kilns are full of it: they were when the tick began.
def full_held(+x: Nat, +y: Nat, +z: Nat, +v: Nat, +n: Nat, +r: Nat, +j: Nat, +h: Nat, +jx: T.Le(10n, x), +jy: T.Le(10n, y), +jz: T.Le(10n, z), +jv: T.Le(10n, v), +js: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(x, y), z), v), n), r), j), +up: T.Le(Nat.mul(30n, j), h)) -> T.Le(1200n, h):
  +a = {@lin{40 <= J ;; XX: x ;; Y: y ;; Z: z ;; VV: v ;; N: n ;; R: r ;; J: j ;; 10 <= XX := jx ;; 10 <= Y := jy ;; 10 <= Z := jz ;; 10 <= VV := jv ;; ((((XX + Y) + Z) + VV) + N) + R <= J := js}@ : T.Le(40n, j)}
  @lin{1200 <= H ;; H: h ;; J: j ;; 40 <= J := a ;; 30*J <= H := up}@

# The belt is empty.
def line_empty(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +d1: Nat, +one_: T.Le(d1, 1n), +top: T.Le(g, Nat.mul(150n, m)), +ln: Line(m, l, h, j, g, k, P0{}, lo, e, r, d)) ->
    Line(m, l, h, j, g, k, P0{}, M.one(), 0n, r, d1):
  (+fit, +l1) = ln
  (hb0, +l2) = l1
  (he0, +l3) = l2
  (kk, +js) = l3
  (fit, ((Unit{}, (low_one(), Unit{})), (Inr{Unit{}}, (Inl{@lin{GG + x1 <= 150*M1 + 8*LL ;; GG: g ;; M1: m ;; LL: l ;; x1: Nat.mul(l, Nat.add(0n, d1)) ;; x2: Nat.mul(l, 1n) ;; GG <= 150*M1 := top ;;
    x1 <= x2 := mul_up(l, Nat.add(0n, d1), 1n, one_) ;; x2 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}@}, js))))

# A kiln used c of it, for as many crafts.
def line_bake(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +k1: Pot, +b: Pos, +lo: U32, +e: Nat, +r: Nat, +c: Nat, +d: Nat, +fit: Fits(k1), +sm: Same(Nat.add(stock(k1), c), stock(k)),
  +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Line(m, l, h, j, g, k1, b, lo, e, Nat.add(c, r), d):
  (+x1, +x2) = sm
  (fit0, +l1) = ln
  (+hb, +l2) = l1
  (+he, +l3) = l2
  (+kk, +js) = l3
  (+j1, +j2) = js
  (fit, (hb, (he, (kk, (@lin{(S1 + N) + (C + R) <= J ;; S0: stock(k) ;; S1: stock(k1) ;; N: size(b) ;; R: r ;; C: c ;; J: j ;; S1 + C <= S0 := x1 ;; (S0 + N) + R <= J := j1}@,
    @lin{J <= (S1 + N) + (C + R) ;; S0: stock(k) ;; S1: stock(k1) ;; N: size(b) ;; R: r ;; C: c ;; J: j ;; S0 <= S1 + C := x2 ;; J <= (S0 + N) + R := j2}@)))))

def line_fits(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Fits(k):
  (+a, b1) = ln
  a

def line_belt(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Belt_f(e, b, lo):
  (a, +b1) = ln
  (+b2, b3) = b1
  b2
''')
write('KilnFourLine','''# The supply lines of the 6x4 with four kilns: what the feeds put on the two belts, how a belt
# hands items to the kilns through its gates, and how much is held when it can't.
# Written by explore/metaglass/four/lines.py.''',[('Gp','KilnFourGap'),('Fr','KilnFour'),('Tr','KilnTrio'),('Two','TwoRuns')],'\n\n'.join(o)+'\n')
