#!/usr/bin/env python3
"""Writes model/BlastTrioLine.bend: the two supply lines of the 6x3 with three mixers: the feeds, the belts' visits to the gates,
and what the line holds in a tick. line.py of ../two with other numbers, and TwoRuns' laws for a belt at another gate."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write, M
from line3 import holds, feeds
P,CAP,N,W,UP=80,2478,3,6,6
src=open(M('TwoRuns')).read(); blocks={}
for p in re.split(r'\n(?=(?:# |def |type |law ))',src):
    m=re.match(r'def ([\w.]+)',p)
    if m: blocks[m.group(1)]=p.rstrip()
o=[holds('k',P,CAP,'supply',N,W,UP,30)+feeds('k',P,CAP,N,W,UP)]
o.append('''
# ---- The gates ----

def stock(k: Pot) -> Nat:
  match k:
    case Pot{x, y, z, f}:
      Nat.add(Nat.add(x, y), z)

def Fits(k: Pot) -> Data:
  match k:
    case Pot{+x, +y, +z, f}:
      M.Both(T.Le(x, 10n), M.Both(T.Le(y, 10n), T.Le(z, 10n)))

def Full(k: Pot) -> Data:
  match k:
    case Pot{+x, +y, +z, f}:
      M.Both(T.Le(10n, x), M.Both(T.Le(10n, y), T.Le(10n, z)))

def Took(+k: Pot, m: Maybe<&2, Pot>) -> Data:
  match m:
    case None{}:
      Full(k)
    case Some{+j}:
      M.Both(Fits(j), Same(stock(j), 1n+stock(k)))

def one_x(+x: Nat, +y: Nat, +z: Nat) -> Same(Nat.add(Nat.add(1n+x, y), z), 1n+Nat.add(Nat.add(x, y), z)):
  (A.le_refl(1n+Nat.add(Nat.add(x, y), z)), A.le_refl(1n+Nat.add(Nat.add(x, y), z)))

def one_y(+x: Nat, +y: Nat, +z: Nat) -> Same(Nat.add(Nat.add(x, 1n+y), z), 1n+Nat.add(Nat.add(x, y), z)):
  (@lin{(X + (1 + Y)) + Z <= 1 + ((X + Y) + Z) ;; X: x ;; Y: y ;; Z: z}@, @lin{1 + ((X + Y) + Z) <= (X + (1 + Y)) + Z ;; X: x ;; Y: y ;; Z: z}@)

def one_z(+x: Nat, +y: Nat, +z: Nat) -> Same(Nat.add(Nat.add(x, y), 1n+z), 1n+Nat.add(Nat.add(x, y), z)):
  (@lin{(X + Y) + (1 + Z) <= 1 + ((X + Y) + Z) ;; X: x ;; Y: y ;; Z: z}@, @lin{1 + ((X + Y) + Z) <= (X + Y) + (1 + Z) ;; X: x ;; Y: y ;; Z: z}@)
''')
TF=['True{}','False{}']
def res(gate,b,c,d,f):
    """which kiln takes it: x, y, z, or None"""
    if gate=='lead':
        lo='x' if b else 'y' if c else None
        return 'z' if d and (f is False or lo is None) else lo
    if c: return 'y'
    if b and d: return 'x' if f is False else 'z'
    return 'x' if b else 'z' if d else None
for gate in ('lead','sand'):
    s=f'''def took_{gate}.at(b: Bool, c: Bool, d: Bool, +x: Nat, +y: Nat, +z: Nat, f: Bool, +e: {{Nat.is_lt(x, 10n) == b : Bool}}, +g: {{Nat.is_lt(y, 10n) == c : Bool}}, +i: {{Nat.is_lt(z, 10n) == d : Bool}}, +hx: T.Le(x, 10n), +hy: T.Le(y, 10n), +hz: T.Le(z, 10n)) ->
    Took(Pot{{x, y, z, f}}, {gate}_if(b, c, d, Pot{{x, y, z, f}})):
  match b c d f:
'''
    for b in TF:
        for c in TF:
            for d in TF:
                for f in TF:
                    B,C,D,F=[v[0]=='T' for v in (b,c,d,f)]; r=res(gate,B,C,D,F)
                    s+=f'    case {b} {c} {d} {f}:\n      '
                    if r is None: s+='(A.le_of_lt_false(x, 10n, e), (A.le_of_lt_false(y, 10n, g), A.le_of_lt_false(z, 10n, i)))\n'; continue
                    h={'x':'hx','y':'hy','z':'hz'}; h[r]=f"A.succ_le_of_lt({r}, 10n, {dict(x='e',y='g',z='i')[r]})"
                    s+=f"(({h['x']}, ({h['y']}, {h['z']})), one_{r}(x, y, z))\n"
    o.append(s+f'''
def took_{gate}(k: Pot, +h: Fits(k)) -> Took(k, {gate}_in(k)):
  match k:
    case Pot{{+x, +y, +z, f}}:
      (+hx, +h1) = h
      (+hy, +hz) = h1
      took_{gate}.at(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Nat.is_lt(z, 10n), x, y, z, f, {{==}}, {{==}}, {{==}}, hx, hy, hz)''')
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
# h: what was held for the mixers when the feeds were done, in ticks of work, with their credit g.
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

def line_went(o: Out, d: Nat, +m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +b: Pos, +lo: U32, +e: Nat, +r: Nat, +first: T.Le(d, 0n), +hl: T.Le(l, Nat.mul(3n, m)), +top: T.Le(g, Nat.mul(400n, m)),
  +up: T.Le(Nat.mul(80n, j), h), +went: Went(Nat.add(stock(k), size(b)), len_f(e, b), o), +ln: Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Lined(m, l, h, j, g, r, d, o):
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
    case Out{Pot{+x1, +y1, +z1, +f1}, +b1, +lo1} 0n Inr{((+jx, (+jy, +jz)), (+fit, (+sm, (+e1, (+hb, (+en, +le))))))}:
      (f0, +l1) = ln
      (hb0, +l2) = l1
      (he0, +l3) = l2
      (kk, +js) = l3
      +sj = {same_go(Nat.add(stock(k), size(b)), Nat.add(Nat.add(Nat.add(x1, y1), z1), size(b1)), r, j, sm, js) : Same(Nat.add(Nat.add(Nat.add(Nat.add(x1, y1), z1), size(b1)), r), j)}
      (e1, (fit, (hb, (Inr{en}, (K_jam_k(m, l, h, g, len_f(e1, b1), 0n, hl, full_held(x1, y1, z1, size(b1), r, j, h, jx, jy, jz, same_l(Nat.add(Nat.add(Nat.add(Nat.add(x1, y1), z1), size(b1)), r), j, sj), up), le), sj)))))

# The mixers are full of it: they were when the tick began.
def full_held(+x: Nat, +y: Nat, +z: Nat, +n: Nat, +r: Nat, +j: Nat, +h: Nat, +jx: T.Le(10n, x), +jy: T.Le(10n, y), +jz: T.Le(10n, z), +js: T.Le(Nat.add(Nat.add(Nat.add(Nat.add(x, y), z), n), r), j), +up: T.Le(Nat.mul(80n, j), h)) -> T.Le(2400n, h):
  +a = {@lin{30 <= J ;; XX: x ;; Y: y ;; Z: z ;; N: n ;; R: r ;; J: j ;; 10 <= XX := jx ;; 10 <= Y := jy ;; 10 <= Z := jz ;; (((XX + Y) + Z) + N) + R <= J := js}@ : T.Le(30n, j)}
  @lin{2400 <= H ;; H: h ;; J: j ;; 30 <= J := a ;; 80*J <= H := up}@

# The belt is empty.
def line_empty(+m: Nat, +l: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Pot, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +d1: Nat, +one_: T.Le(d1, 1n), +top: T.Le(g, Nat.mul(400n, m)), +ln: Line(m, l, h, j, g, k, P0{}, lo, e, r, d)) ->
    Line(m, l, h, j, g, k, P0{}, M.one(), 0n, r, d1):
  (+fit, +l1) = ln
  (hb0, +l2) = l1
  (he0, +l3) = l2
  (kk, +js) = l3
  (fit, ((Unit{}, (low_one(), Unit{})), (Inr{Unit{}}, (Inl{@lin{GG + x1 <= 400*M1 + 8*LL ;; GG: g ;; M1: m ;; LL: l ;; x1: Nat.mul(l, Nat.add(0n, d1)) ;; x2: Nat.mul(l, 1n) ;; GG <= 400*M1 := top ;;
    x1 <= x2 := mul_up(l, Nat.add(0n, d1), 1n, one_) ;; x2 <= 1*LL := same_l(Nat.mul(l, 1n), Nat.mul(1n, l), swap_mul(l, 1n))}@}, js))))

# A mixer used c of it, for as many crafts.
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
write('BlastTrioLine','''# The supply lines of the 6x3 with three mixers: what the feeds put on the two belts, how a belt
# hands items to the mixers through its gate, and how much is held when it can't. After the
# laws for two mixers. Written by explore/blast/three/lines.py.''',[('Tr','BlastTrio'),('Two','TwoRuns')],'\n\n'.join(o)+'\n')
