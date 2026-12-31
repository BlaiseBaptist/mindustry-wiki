R=['Open{}','Idle{}','Oven{}','Lift{}','End{}','Link{x}','Any{}']
def role(r,v): return 'K.'+r.replace('x',v)
o='''import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesFlood.bend as Fl
import ./SizesKind.bend as K

# What SizesKind.none says is true of every full choice: with all roles chosen as in ts, some smelter gets no coal, no sand, or
# can't be rid of its silicon, if coal and sand have one inlet each. Written by explore/sizes/gen_scan.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- A role that isn't chosen stands for all of them ----

def same_role(a: K.Role, b: K.Role) -> Bool:
  match a b:
'''
for r in R:
    if r[:4]=='Link': o+='    case K.Link{d} K.Link{e}:\n      P.same_rot(d, e)\n'
    else: o+=f'    case K.{r} K.{r}:\n      True{{}}\n'
o+='''    case _ _:
      False{}

def fit(a: K.Role, b: K.Role) -> Bool:
  match a:
    case K.Open{}:
      True{}
    case o:
      same_role(o, b)

'''
def two(name,args,ret,body,A=R,B=R,m='a b'):
    s=f'def {name}({args}) -> {ret}:\n  match {m}:\n'
    for a in A:
        for b in B: s+=f'    case {role(a,"d")} {role(b,"e")}:\n      {body(a,b)}\n'
    return s+'\n'
DD=['East','North','West','South']
o+='def rot_is(a: Game.Rot, b: Game.Rot, h: Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:\n  match a b:\n'
for a in DD:
    for b in DD: o+=f'    case Game.{a}{{}} Game.{b}{{}}:\n      '+('{==}' if a==b else f'Empty.absurd({{Game.{a}{{}} == Game.{b}{{}} : Game.Rot}}, A.false_true(h))')+'\n'
o+='\n'
o+=two('role_is','a: K.Role, b: K.Role, h: Yes(same_role(a, b))','{a == b : K.Role}',
 lambda a,b: ('Equal.cong(Game.Rot, K.Role, z => K.Link{z}, d, e, rot_is(d, e, h))' if a==b=='Link{x}' else '{==}' if a==b else f'Empty.absurd({{{role(a,"d")} == {role(b,"e")} : K.Role}}, A.false_true(h))'))
# from Open
o+='''# What an open cell may do is all that the others may.
def open_from(raw: Bool, a: K.Role, d: Game.Rot, b: K.Role, h: Yes(K.beside(raw, a, d, b))) -> Yes(K.beside(raw, K.Open{}, d, b)):
  match raw a b:
'''
def beside(raw,a,b):
    # returns True, False, or 'L' (depends on the link)
    into=lambda full,b:{'Open{}':True,'Any{}':True,'Link{x}':True if full else 'L','Lift{}':full,'End{}':full,'Idle{}':False,'Oven{}':False}[b]
    feeds=lambda full,b: (raw or full) if b=='Oven{}' else into(full,b)
    if a in('Open{}','Any{}'): return feeds(True,b)
    if a in('Lift{}','End{}'): return feeds(False,b)
    if a=='Oven{}': return True if b in('Lift{}','Open{}') else (False if raw else into(False,b))
    return False
for raw in(True,False):
    for a in R:
        for b in R:
            v=beside(raw,a,b)
            r=f'Yes(K.beside({raw}{{}}, K.Open{{}}, d, {role(b,"e")}))'
            o+=f'    case {raw}{{}} {role(a,"c")} {role(b,"e")}:\n      '+(f'Empty.absurd({r}, A.false_true(h))' if v is False else '{==}')+'\n'
o+='''
def open_into(raw: Bool, a: K.Role, d: Game.Rot, b: K.Role, h: Yes(K.beside(raw, a, d, b))) -> Yes(K.beside(raw, a, d, K.Open{})):
  match raw a b:
'''
for raw in(True,False):
    for a in R:
        for b in R:
            v=beside(raw,a,b);w=beside(raw,a,'Open{}')
            r=f'Yes(K.beside({raw}{{}}, {role(a,"c")}, d, K.Open{{}}))'
            o+=f'    case {raw}{{}} {role(a,"c")} {role(b,"e")}:\n      '+(f'Empty.absurd({r}, A.false_true(h))' if v is False else '{==}')+'\n'
sp=lambda b:b in('Open{}','End{}','Link{x}')
o+='\n'+two('fly_from','a: K.Role, +c: Game.Rot, b: K.Role, h: Yes(K.flies(a, c, b))','Yes(K.flies(K.Open{}, c, b))',lambda a,b: '{==}' if sp(b) and a in('Open{}','Link{x}') else 'h' if a=='Open{}' else
  (f'Pl.and_r(P.same_rot(d, c), False{{}}, h)' if a=='Link{x}' else f'Empty.absurd(Yes(K.flies(K.Open{{}}, c, {role(b,"e")})), A.false_true(h))'))
o+=two('fly_into','a: K.Role, +c: Game.Rot, b: K.Role, h: Yes(K.flies(a, c, b))','Yes(K.flies(a, c, K.Open{}))',lambda a,b: ('{==}' if a=='Open{}' and sp(b) else f'h' if a=='Link{x}' and sp(b) else
  f'Empty.absurd(Yes(K.flies({role(a,"d")}, c, K.Open{{}})), A.false_true({"Pl.and_r(P.same_rot(d, c), False{}, h)" if a=="Link{x}" else "h"}))'))
o+='''def fits(+a: K.Role, -b: K.Role, -r: Type, h: Yes(fit(a, b)), f: {K.Open{} == a : K.Role} -> r, g: {b == a : K.Role} -> r) -> r:
  fits_go(a, b, r, h, f, g)

'''.replace('fits_go(a, b, r, h, f, g)','FITS')
def fitsdef():
    s='def fits(a: K.Role, +b: K.Role, -r: Type, h: Yes(fit(a, b)), f: {K.Open{} == a : K.Role} -> r, g: {b == a : K.Role} -> r) -> r:\n  match a:\n'
    for a in R:
        t=role(a,'d')
        if a=='Link{x}': s+='    case K.Link{+d}:\n'
        else: s+=f'    case {t}:\n'
        s+='      '+('f({==})' if a=='Open{}' else f'g(Equal.sym(K.Role, {t}, b, role_is({t}, b, h)))')+'\n'
    return s+'\n'
i=o.index('def fits(+a');o=o[:i]+fitsdef()
o+='''def beside_up(+raw: Bool, +a: K.Role, +b: K.Role, +d: Game.Rot, +x: K.Role, +y: K.Role, +p: Yes(fit(x, a)), +q: Yes(fit(y, b)), +h: Yes(K.beside(raw, a, d, b))) -> Yes(K.beside(raw, x, d, y)):
  +g = {fits(x, a, Yes(K.beside(raw, x, d, b)), p, e => (%e : Yes(K.beside(raw, _, d, b)) open_from(raw, a, d, b, h)), e => (%e : Yes(K.beside(raw, _, d, b)) h)) : Yes(K.beside(raw, x, d, b))}
  fits(y, b, Yes(K.beside(raw, x, d, y)), q, e => (%e : Yes(K.beside(raw, x, d, _)) open_into(raw, x, d, b, g)), e => (%e : Yes(K.beside(raw, x, d, _)) g))

def flies_up(+a: K.Role, +b: K.Role, +d: Game.Rot, +x: K.Role, +y: K.Role, +p: Yes(fit(x, a)), +q: Yes(fit(y, b)), +h: Yes(K.flies(a, d, b))) -> Yes(K.flies(x, d, y)):
  +g = {fits(x, a, Yes(K.flies(x, d, b)), p, e => (%e : Yes(K.flies(_, d, b)) fly_from(a, d, b, h)), e => (%e : Yes(K.flies(_, d, b)) h)) : Yes(K.flies(x, d, b))}
  fits(y, b, Yes(K.flies(x, d, y)), q, e => (%e : Yes(K.flies(x, d, _)) fly_into(x, d, b, g)), e => (%e : Yes(K.flies(x, d, _)) g))

def out_up(+a: K.Role, +x: K.Role, +p: Yes(fit(x, a)), +h: Yes(K.lets_out(a))) -> Yes(K.lets_out(x)):
  fits(x, a, Yes(K.lets_out(x)), p, e => (%e : Yes(K.lets_out(_)) {==}), e => (%e : Yes(K.lets_out(_)) h))

def in_up(+a: K.Role, +x: K.Role, +p: Yes(fit(x, a)), +h: Yes(K.lets_in(a))) -> Yes(K.lets_in(x)):
  fits(x, a, Yes(K.lets_in(x)), p, e => (%e : Yes(K.lets_in(_)) {==}), e => (%e : Yes(K.lets_in(_)) h))

# ---- What is chosen agrees with ts ----

def within(ms: +List<K.Pick>, +ts: +List<K.Pick>) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{K.Pick{+c, k}, r}:
      same_role(k, K.role_in(ts, c)) && within(r, ts)

def fit_same(a: K.Role, +b: K.Role, h: Yes(same_role(a, b))) -> Yes(fit(a, b)):
  match a:
'''
for a in R: o+=f'    case {role(a,"d")}:\n      '+('{==}' if a=='Open{}' else 'h')+'\n'
o+='''
def fit_pick(b: Bool, +k: K.Role, +ts: +List<K.Pick>, +c: S.Cell, +d: S.Cell, +r: +List<K.Pick>, +e: {S.same(c, d) == b : Bool}, +h: Yes(same_role(k, K.role_in(ts, c))), i: Yes(fit(K.role_in(r, d), K.role_in(ts, d)))) ->
    Yes(fit(K.pick(b, k, u => K.role_in(r, d)), K.role_in(ts, d))):
  match b:
    case True{}:
      %S.same_eq(c, d, e) : Yes(fit(k, K.role_in(ts, _)))
      fit_same(k, K.role_in(ts, c), h)
    case False{}:
      i

def fit_in(ms: +List<K.Pick>, +ts: +List<K.Pick>, +d: S.Cell, +h: Yes(within(ms, ts))) -> Yes(fit(K.role_in(ms, d), K.role_in(ts, d))):
  match ms:
    case Nil{}:
      {==}
    case Con{K.Pick{+c, +k}, +r}:
      fit_pick(S.same(c, d), k, ts, c, d, r, {==}, Pl.and_l(same_role(k, K.role_in(ts, c)), within(r, ts), h), fit_in(r, ts, d, Pl.and_r(same_role(k, K.role_in(ts, c)), within(r, ts), h)))

def fit_coat(old: K.Role, -a: K.Role, -b: K.Role, h: Yes(fit(a, b))) -> Yes(fit(K.coat(old, a), K.coat(old, b))):
  match old:
'''
for a in R: o+=f'    case {role(a,"d")}:\n      '+('{==}' if a=='Oven{}' else 'h')+'\n'
o+='''
def fit_at_pick(b: Bool, +k: K.Role, +c: S.Cell, +d: S.Cell, +r: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +h: Yes(within(ms, ts)), i: Yes(fit(K.kind_at(K.paint(r, ms), d), K.kind_at(K.paint(r, ts), d)))) ->
    Yes(fit(K.pick(b, K.coat(k, K.role_in(ms, c)), u => K.kind_at(K.paint(r, ms), d)), K.pick(b, K.coat(k, K.role_in(ts, c)), u => K.kind_at(K.paint(r, ts), d)))):
  match b:
    case True{}:
      fit_coat(k, K.role_in(ms, c), K.role_in(ts, c), fit_in(ms, ts, c, h))
    case False{}:
      i

def fit_at(bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +d: S.Cell, +h: Yes(within(ms, ts))) -> Yes(fit(K.kind_at(K.paint(bs, ms), d), K.kind_at(K.paint(bs, ts), d))):
  match bs:
    case Nil{}:
      {==}
    case Con{K.Row{+c, +k, n, f, o}, +r}:
      fit_at_pick(S.same(c, d), k, c, d, r, ms, ts, h, fit_at(r, ms, ts, d, h))
'''
open('/home/user/mindustry-wiki/model/SizesScan.bend','w').write(o)
