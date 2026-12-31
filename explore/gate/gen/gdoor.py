from stock import L
from lib import bundle
U='+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32'; UA='o, g, gg, qq, pp'
MK='mk: Gb.Marks(o, g, gg, qq, pp)'; m=lambda x: f'Gb.marks_{x}({UA}, mk)'
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Enter.bend as En
import ./GateBelt.bend as Gb
import ./Machine.bend as M
import ./Timing.bend as T

# The entrance of a belt: what an item that comes in, and a belt that lets one in or
# doesn't, say about the deadlines. Written by explore/gate/gen/gdoor.py.

'''
RW='+o: U32, +v: Nat, +c: Nat, +it: M.Item'
def cases(head,concl,good,tail=''):
    """match load d with the bad pairs filled in; good: {(ctor):body}"""
    LC=dict(E='M.Empty{}',O='M.One{+a, +p}',W='M.Two{+a, +p, +b, +q}',H='M.Three{+a, +p, +b, +q, +k, +r}')
    DC=dict(E='D.D0{}',O='D.D1{+e}',W='D.D2{+e, +f}',H='D.D3{+e, +f, +h}')
    s=head
    for x in 'EOWH':
        for y in 'EOWH':
            l,d=LC[x],DC[y]
            if x==y: s+=f'    case {l} {d}{tail}:\n      {good[x]}\n'
            else: s+=f"    case {l} {d}{tail}:\n      Empty.absurd({concl(l.replace('+',''),d.replace('+',''))}, row)\n"
    return s+'\n'
o+='# ---- Rows ----\n\n'
o+=cases(f'''def inside_of(load: M.Load, d: D.Due, {RW}, +row: D.Row(o, v, c, it, d, load)) -> Gb.Inside(load):
  match load d:
''',lambda l,d:f'Gb.Inside({l})',dict(E='Unit{}',O='item_in(o, v, it, a, p, e, row)',
 W='(item_in(o, v, it, a, p, e, D.item1(o, v, c, it, a, p, b, q, e, f, row)), item_in(o, v, it, b, q, f, D.item2(o, v, c, it, a, p, b, q, e, f, row)))',
 H='three_in(o, v, c, it, a, p, b, q, k, r, e, f, h, row)'))
o=o.replace('def inside_of(','''def item_in(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat, h: D.Item(o, v, it, a, p, e)) -> T.Below(p, M.one()):
  (x, y) = h
  (z, w) = y
  z

def three_in(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat, row: D.Row(o, v, c, it, D.D3{e, f, h}, M.Three{a, p, b, q, k, r})) -> Gb.Inside(M.Three{a, p, b, q, k, r}):
  (x, r1) = row
  (y, r2) = r1
  (z, r3) = r2
  (item_in(o, v, it, a, p, e, x), (item_in(o, v, it, b, q, f, y), item_in(o, v, it, k, r, h, z)))

def inside_of(''')
Q=lambda n:f'Gb.Apart(gg, qq, pp, {n})'
o+=f'''# ---- The gaps after an item came in ----

def apart_more(load: M.Load, +next: M.Load, {U}, +{MK}, +it: M.Item, +x: Gb.Apart(gg, qq, pp, load), +in: {{M.push(load, it, 0) == Some{{next}} : Maybe<&2, M.Load>}}) -> {Q('next')}:
  match load:
    case M.Empty{{}}:
      %En.unsome(M.One{{it, 0}}, next, in) : {Q('_')}
      Unit{{}}
    case M.One{{+a, +p}}:
      %En.unsome(M.Two{{a, p, it, 0}}, next, in) : {Q('_')}
      (T.below_trans(0, gg, qq, {m('zero')}, {m('order')}), Inl{{{m('zero')}}})
    case M.Two{{+a, +p, +b, +q}}:
      %En.unsome(M.Three{{a, p, b, q, it, 0}}, next, in) : {Q('_')}
      (x, {m('zero')})
    case M.Three{{+a, +p, +b, +q, +k, +r}}:
      Empty.absurd({Q('next')}, En.full_no(next, in))

# ---- An open entrance: the items are further than the row says ----

# f visits from the first gap to the end, e from two gaps.
'''
NB=[('last','T.Le(T.val(o), Nat.add(T.val(g), Nat.mul(f, v)))'),('first','T.Le(T.val(o), Nat.add(T.val(pp), Nat.mul(e, v)))'),('apart','T.Le(Nat.add(e, c), f)')]
o+=bundle('Room','+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat','o, g, pp, v, c, e, f',NB)
RA='o, g, pp, v, c, e, f, rm'
OPEN='{U32.is_le(M.gap(), D.lowest(%s)) == True{} : Bool}'
o+=f'''# One item with f to go, or two with e and f.
def Tight({RW}, +e: Nat, +f: Nat, +load: M.Load, +d: D.Due) -> Data:
  Sigma<&2, &2, D.Due, +d2 => M.Both(D.Row(o, v, c, it, d2, load), M.Both({{D.many(d2) == D.many(d) : Nat}}, M.Both(T.Le(D.rear(d2), f), T.Le(D.many(d2), 2n))))>

def over(+x: U32, +y: U32, +z: Nat, +a: T.Below(x, y), +b: T.Le(z, T.val(x))) -> T.Le(z, T.val(y)):
  A.le_trans(z, T.val(x), T.val(y), b, T.le_val(x, y, a))

def from_gap(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, +rm: Room(o, g, pp, v, c, e, f), +p: U32, +h: T.Le(T.val(g), T.val(p))) -> D.Near(o, p, Nat.mul(f, v)):
  {L('o <= p+w',[('g <= p','h'),('o <= g+w',f'room_last({RA})')],dict(o='T.val(o)',g='T.val(g)',p='T.val(p)',w='Nat.mul(f, v)'))}

def from_two(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, +rm: Room(o, g, pp, v, c, e, f), +p: U32, +h: T.Le(T.val(pp), T.val(p))) -> D.Near(o, p, Nat.mul(e, v)):
  {L('o <= p+w',[('t <= p','h'),('o <= t+w',f'room_first({RA})')],dict(o='T.val(o)',t='T.val(pp)',p='T.val(p)',w='Nat.mul(e, v)'))}

def gap_as(+g: U32, +j: {{M.gap() == g : U32}}, +x: U32, +h: {{U32.is_le(M.gap(), x) == True{{}} : Bool}}) -> T.Le(T.val(g), T.val(x)):
  T.le_val(g, x, (%j : T.Below(_, x)
    h))

def not_low(+g: U32, +gg: U32, +q: U32, +z: Nat, +un: T.Le(1n+T.val(gg), T.val(g)), +a: T.Below(q, gg), +b: T.Le(T.val(g), T.val(q)), -R: Data) -> R:
  Empty.absurd(R, A.false_true({L('1 <= 0',[('1+gg <= g','un'),('q <= gg','T.le_val(q, gg, a)'),('g <= q','b')],dict(gg='T.val(gg)',g='T.val(g)',q='T.val(q)'))}))

def tight_two({U}, +{MK}, +v: Nat, +c: Nat, +it: M.Item, +e: Nat, +f: Nat, +rm: Room(o, g, pp, v, c, e, f), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e0: Nat, +f0: Nat,
  +row: D.Row(o, v, c, it, D.D2{{e0, f0}}, M.Two{{a, p, b, q}}), +hq: T.Le(T.val(g), T.val(q)), x: Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>) -> Tight(o, v, c, it, e, f, M.Two{{a, p, b, q}}, D.D2{{e0, f0}}):
  match x:
    case Inl{{+h}}:
      not_low(g, gg, q, 0n, {m('under')}, h, hq, Tight(o, v, c, it, e, f, M.Two{{a, p, b, q}}, D.D2{{e0, f0}}))
    case Inr{{+h}}:
      (D.D2{{e, f}}, ((item_to(o, v, it, a, p, e0, e, D.item1(o, v, c, it, a, p, b, q, e0, f0, row), from_two({RA}, p, h)), (item_to(o, v, it, b, q, f0, f, D.item2(o, v, c, it, a, p, b, q, e0, f0, row), from_gap({RA}, q, hq)), room_apart({RA}))),
        ({{==}}, (A.le_refl(f), {{==}}))))

def item_to(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat, +f: Nat, h: D.Item(o, v, it, a, p, e), +n: D.Near(o, p, Nat.mul(f, v))) -> D.Item(o, v, it, a, p, f):
  (x, y) = h
  (z, w) = y
  (x, (z, n))

'''
i=o.index('def item_to('); j=o.index('def tight_two('); o=o[:j]+o[i:]+o[j:i]
TT=lambda l,d:f'Tight(o, v, c, it, e2, f2, {l}, {d})'
R2='o, g, gg, qq, pp, mk, v, c, it, e2, f2, rm'
RA2='o, g, pp, v, c, e2, f2, rm'
LQ=lambda y,x: f'T.lower_le({y}, {x}, U32.is_lt({x}, {y}), {{==}})'
RQ=lambda y,x: f'D.lower_right({y}, {x}, U32.is_lt({x}, {y}), {{==}})'
o+=cases(f'''def tight(load: M.Load, d: D.Due, {U}, +{MK}, +v: Nat, +c: Nat, +it: M.Item, +e2: Nat, +f2: Nat, +rm: Room(o, g, pp, v, c, e2, f2), +row: D.Row(o, v, c, it, d, load),
  +x: Gb.Apart(gg, qq, pp, load), +up: {OPEN%'load'}) -> Tight(o, v, c, it, e2, f2, load, d):
  match load d:
''',TT,dict(E='(D.D0{}, (Unit{}, ({==}, (A.zero_le(f2), {==}))))',
 O=f'(D.D1{{f2}}, (item_to(o, v, it, a, p, e, f2, row, from_gap({RA2}, p, gap_as(g, {m("gap")}, p, up))), ({{==}}, (A.le_refl(f2), {{==}}))))',
 W=f'tight_two({R2}, a, p, b, q, e, f, row, gap_as(g, {m("gap")}, q, T.below_trans(M.gap(), M.lower(p, q), q, up, {RQ("p","q")})), D.snd(T.Below(q, qq), Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>, x))',
 H=f'not_low(g, gg, r, 0n, {m("under")}, D.snd(Gb.Spaced(gg, qq, pp, p, q), T.Below(r, gg), x), gap_as(g, {m("gap")}, r, T.below_trans(M.gap(), M.lower(M.lower(p, q), r), r, up, {RQ("M.lower(p, q)","r")})), {TT("M.Three{a, p, b, q, k, r}","D.D3{e, f, h}")})'))
# side entry
o+=f'''# ---- An item that comes in at y, 1 + j2 visits from the end ----

def Comes({RW}, +j: Nat, +j2: Nat, +d: D.Due, +load: M.Load) -> Data:
  M.Both(D.Row(o, v, c, it, En.added(d, c, j2), load), M.Both({{D.many(En.added(d, c, j2)) == 1n+D.many(d) : Nat}},
    M.Both(T.Le(D.rear(En.added(d, c, j2)), 1n+D.roof(D.many(En.added(d, c, j2)), j, c)), En.Grown(c, j2, D.rear(d), D.rear(En.added(d, c, j2))))))

def fits_at({RW}, +y: U32, +j2: Nat, +f: Nat, +ty: T.Below(y, M.one()), +n: D.Near(o, y, Nat.mul(1n+j2, v)), +h: T.Le(1n+j2, f)) -> D.Item(o, v, it, it, y, f):
  ({{==}}, (ty, A.le_trans(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j2, v)), Nat.add(T.val(y), Nat.mul(f, v)), n,
    A.add_le_add_l(T.val(y), Nat.mul(1n+j2, v), Nat.mul(f, v), A.mul_le_mul_r(1n+j2, f, v, h)))))

def tall_to(+n: Nat, +c: Nat, +j: Nat, +j2: Nat, +e: Nat, +f: Nat, +jj: T.Le(j2, j), +t: T.Le(e, 1n+n), +jn: T.Le(j, n), g: En.Grown(c, j2, e, f)) -> T.Le(f, 1n+Nat.add(n, c)):
  match g:
    case Inl{{h}}:
      {L('f <= 1+n+c',[('f <= 1+j2','h'),('j2 <= j','jj'),('j <= n','jn')],{})}
    case Inr{{h}}:
      {L('f <= 1+n+c',[('f <= e+c','h'),('e <= 1+n','t')],{})}

'''
def added_(e,n): 
    gr=f'En.greater(1n+j2, Nat.add({e}, c))'
    g=f'En.greater_of(Nat.is_le(1n+j2, Nat.add({e}, c)), 1n+j2, Nat.add({e}, c), {{==}})'
    G=f'M.Both(M.Both(T.Le(1n+j2, {gr}), T.Le(Nat.add({e}, c), {gr})), Either<&2, &2, {{{gr} == 1n+j2 : Nat}}, {{{gr} == Nat.add({e}, c) : Nat}}>)'
    return gr,f'  +gm = {{{g} : {G}}}\n  +gw = {{En.grown(c, j2, {e}, {gr}, gm) : En.Grown(c, j2, {e}, {gr})}}\n'
HY='+ty: T.Below(y, M.one()), +n: D.Near(o, y, Nat.mul(1n+j2, v)), +jj: T.Le(j2, j)'
CP='+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +y: U32'
g1,p1=added_('e',1); g2,p2=added_('f',2)
o+=f'''def comes_one({CP}, +a: M.Item, +p: U32, +e: Nat, {HY}, +row: D.Item(o, v, it, a, p, e), +t: T.Le(e, 1n+j)) -> Comes(o, v, c, it, j, j2, D.D1{{e}}, M.Two{{a, p, it, y}}):
{p1}  ((row, (fits_at(o, v, c, it, y, j2, {g1}, ty, n, En.over_a(1n+j2, Nat.add(e, c), gm)), En.over_b(1n+j2, Nat.add(e, c), gm))), ({{==}}, (tall_to(j, c, j, j2, e, {g1}, jj, t, A.le_refl(j), gw), gw)))

def comes_two({CP}, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat, {HY}, +row: D.Row(o, v, c, it, D.D2{{e, f}}, M.Two{{a, p, b, q}}), +t: T.Le(f, 1n+Nat.add(j, c))) ->
    Comes(o, v, c, it, j, j2, D.D2{{e, f}}, M.Three{{a, p, b, q, it, y}}):
{p2}  ((D.item1(o, v, c, it, a, p, b, q, e, f, row), (D.item2(o, v, c, it, a, p, b, q, e, f, row), (fits_at(o, v, c, it, y, j2, {g2}, ty, n, En.over_a(1n+j2, Nat.add(f, c), gm)),
      (D.gap2(o, v, c, it, a, p, b, q, e, f, row), En.over_b(1n+j2, Nat.add(f, c), gm))))), ({{==}}, (tall_to(Nat.add(j, c), c, j, j2, f, {g2}, jj, t, A.le_add_r(j, c), gw), gw)))

def comes_none({CP}, {HY}) -> Comes(o, v, c, it, j, j2, D.D0{{}}, M.One{{it, y}}):
  (fits_at(o, v, c, it, y, j2, 1n+j2, ty, n, A.le_refl(1n+j2)), ({{==}}, (jj, Inl{{A.le_refl(1n+j2)}})))

'''
CC=lambda l,d: f'Comes(o, v, c, it, j, j2, {d}, next)'
INN=lambda l: f'%En.unsome({l}, next, in) : '
o+=cases(f'''def comes_is(load: M.Load, d: D.Due, +next: M.Load, {CP}, {HY}, +row: D.Row(o, v, c, it, d, load), +t: T.Le(D.rear(d), 1n+D.roof(D.many(d), j, c)), +in: {{M.push(load, it, y) == Some{{next}} : Maybe<&2, M.Load>}}) ->
    Comes(o, v, c, it, j, j2, d, next):
  match load d:
''',CC,dict(E=INN('M.One{it, y}')+'Comes(o, v, c, it, j, j2, D.D0{}, _)\n      comes_none(o, v, c, j, j2, it, y, ty, n, jj)',
 O=INN('M.Two{a, p, it, y}')+'Comes(o, v, c, it, j, j2, D.D1{e}, _)\n      comes_one(o, v, c, j, j2, it, y, a, p, e, ty, n, jj, row, t)',
 W=INN('M.Three{a, p, b, q, it, y}')+'Comes(o, v, c, it, j, j2, D.D2{e, f}, _)\n      comes_two(o, v, c, j, j2, it, y, a, p, b, q, e, f, ty, n, jj, row, t)',
 H='Empty.absurd(Comes(o, v, c, it, j, j2, D.D3{e, f, h}, next), En.full_no(next, in))'))
# refused
o+=f'''# ---- What a belt that is seldom full lets in ----

# With z visits left at most, the side is open. sg: the side's gap.
def item_past(+o: U32, +sg: U32, +v: Nat, +z: Nat, +p: U32, +e: Nat, +js: {{M.side_gap() == sg : U32}}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(z, v)), T.val(o)), +le: T.Le(e, z), +n: D.Near(o, p, Nat.mul(e, v))) -> T.Under(M.side_gap(), p):
  %Equal.sym(U32, M.side_gap(), sg, js) : T.Under(_, p)
  T.val_lt(sg, p, {L('1+s <= p',[('(1+s)+zv <= o','far'),('o <= p+ev','n'),('ev <= zv','A.mul_le_mul_r(e, z, v, le)')],dict(s='T.val(sg)',p='T.val(p)',o='T.val(o)',zv='Nat.mul(z, v)',ev='Nat.mul(e, v)'))})

def under_pick(b: Bool, +s: U32, +x: U32, +y: U32, a: T.Under(s, x), c: T.Under(s, y)) -> T.Under(s, M.pick(b, y, x)):
  match b:
    case True{{}}:
      c
    case False{{}}:
      a

'''
IP=lambda p,e,le,it: f'item_past(o, sg, v, z, {p}, {e}, js, far, {le}, D.item_near(o, v, it, {it}))'
G2='D.gap2(o, v, c, it, a, p, b, q, e, f, row)'
le1=L('e <= z',[('e+c <= f',G2),('f <= z','le')],{})
I1='D.item1(o, v, c, it, a, p, b, q, e, f, row)'; I2='D.item2(o, v, c, it, a, p, b, q, e, f, row)'
G3='D.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row)'; G3b='D.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row)'
PK=lambda y,x,a,c: f'under_pick(U32.is_lt({x}, {y}), M.side_gap(), {y}, {x}, {a}, {c})'
OW=f"M.Three{{a, p, b, q, k, r}}"
o+=cases(f'''def side_open(load: M.Load, d: D.Due, {RW}, +sg: U32, +z: Nat, +js: {{M.side_gap() == sg : U32}}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(z, v)), T.val(o)), +row: D.Row(o, v, c, it, d, load), +le: T.Le(D.rear(d), z)) ->
    {{M.open(D.lowest(load), True{{}}) == True{{}} : Bool}}:
  match load d:
''',lambda l,d:f'{{M.open(D.lowest({l}), True{{}}) == True{{}} : Bool}}',dict(E='{==}',O=IP('p','e','le','a, p, e, row'),
 W=PK('p','q',IP('p','e',le1,f'a, p, e, {I1}'),IP('q','f','le',f'b, q, f, {I2}')),
 H='three_past(o, v, c, it, sg, z, js, far, a, p, b, q, k, r, e, f, h, row, le)'))
le31=L('e <= z',[('e+c <= f',G3),('f+c <= h',G3b),('h <= z','le')],{}); le32=L('f <= z',[('f+c <= h',G3b),('h <= z','le')],{})
tp='''def three_past(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +sg: U32, +z: Nat, +js: {M.side_gap() == sg : U32}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(z, v)), T.val(o)), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  +row: D.Row(o, v, c, it, D.D3{e, f, h}, M.Three{a, p, b, q, k, r}), +le: T.Le(h, z)) -> {M.open(D.lowest(M.Three{a, p, b, q, k, r}), True{}) == True{} : Bool}:
  +i1 = {D.fst(D.Item(o, v, it, a, p, e), M.Both(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))), row) : D.Item(o, v, it, a, p, e)}
  +t1 = {D.snd(D.Item(o, v, it, a, p, e), M.Both(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))), row) : M.Both(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h))))}
  +i2 = {D.fst(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h))), t1) : D.Item(o, v, it, b, q, f)}
  +t2 = {D.snd(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h))), t1) : M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))}
  +i3 = {D.fst(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)), t2) : D.Item(o, v, it, k, r, h)}
  '''+PK('M.lower(p, q)','r',PK('p','q',IP('p','e',le31,'a, p, e, i1'),IP('q','f',le32,'b, q, f, i2')),IP('r','h','le','k, r, h, i3'))+'\n\n'
o=o.replace('def side_open(',tp+'def side_open(')
# full
o+='''# An open side is an open end.
def end_open(+low: U32, +h: {M.open(low, True{}) == True{} : Bool}) -> {M.open(low, False{}) == True{} : Bool}:
  T.below_trans(M.gap(), M.side_gap(), low, gaps(), T.lt_le(M.side_gap(), low, h))

def refused_low(b: Bool, +load: M.Load, +it: M.Item, +y: U32, +low: U32, +h: {b == True{} : Bool}, +no: {B.taken(B.belt_in(Bool.and(b, True{}), load, it, y, low)) == False{} : Bool}) -> {B.taken(B.belted(M.push(load, it, y), low)) == False{} : Bool}:
  match b:
    case True{}:
      no
    case False{}:
      Empty.absurd({B.taken(B.belted(M.push(load, it, y), low)) == False{} : Bool}, A.false_true(h))

'''
o=o.replace('def end_open(','def gaps() -> T.Below(M.gap(), M.side_gap()):\n  {==}\n\ndef end_open(')
o+=cases('''# No room for a fourth: the last has 2c or more to go.
def full_far(load: M.Load, d: D.Due, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +y: U32, +low: U32, +row: D.Row(o, v, c, it, d, load), +no: {B.taken(B.belted(M.push(load, it, y), low)) == False{} : Bool}) -> T.Le(Nat.add(c, c), D.rear(d)):
  match load d:
''',lambda l,d:f'T.Le(Nat.add(c, c), D.rear({d}))',dict(E='Empty.absurd(T.Le(Nat.add(c, c), 0n), A.true_false(no))',O='Empty.absurd(T.Le(Nat.add(c, c), e), A.true_false(no))',W='Empty.absurd(T.Le(Nat.add(c, c), f), A.true_false(no))',
  H=L('c+c <= h',[('e+c <= f',G3),('f+c <= h',G3b)],{})))
open('gdoor.bend','w').write(o)
