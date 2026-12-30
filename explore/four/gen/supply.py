import sys; sys.path.insert(0,'/root/w/gen')
import lia, sums_defs
from lia import *
import facts as X
from facts import FACTS, ordargs, tup, hb
D_='/home/user/mindustry-wiki/model/'
IM=[('Arith','A'),('Blocks','B'),('Craft','Cr'),('Drift','Dr'),('FourBelt','Fb'),('FourBoard','F'),('FourCookAt','Ck'),('FourFacts','Ff'),('FourMoves','Fm'),('FourOrder','Fo'),('FourSums','Su'),('Game','Game'),('Law','L'),('Luck','Lu'),('Machine','M'),('Moves','Mo'),('Order','Or'),('PhaseEnd','En'),('PhaseLink','Li'),('Ports','P'),('Stock','St'),('Timing','T')]
def head(more=[]): return "import Base\n"+''.join(f'import ./{a}.bend as {b}\n' for a,b in sorted(IM+more))+'\n'
OUT.clear()
F16='a c d e p q x y f1 f2 h1 h2 n3 n4 done sold'.split()
def Zt(**k): return 'F.Z{'+', '.join(k.get(f,f'F.z_{f}(z)') for f in F16)+'}'
def ff(n,H): return f'Ff.f_{n}(e, z, {H}, facts)'
CA=lambda z_: X.call(z_).replace('coals(','Ff.coals(').replace('lefts(','Ff.lefts(')
SA=lambda z_: X.sall(z_).replace('sands(','Ff.sands(').replace('lefts(','Ff.lefts(')
def fall(H,ov): return tup([ov.get(n,ff(n,H)) for n,_ in FACTS])
N4=['F.s_nap(F.z_h1(z))','F.s_nap(F.z_h2(z))','F.z_n3(z)','F.z_n4(z)']
def fuel_same(): return f'Ck.fuel_same({", ".join(f"Fo.asleep({x})" for x in N4)}, M.len(rest), n, fuel)'
def ordv(i,H): return f'Fo.visit{i}(rest, F.z_done(z), {ordargs("z")}, {ff("ord",H)})'
s4=lambda v: f'Nat.add({v[0]}, Nat.add({v[1]}, Nat.add({v[2]}, {v[3]})))'
def oreargs(o,H=''):
    fld,pp,xx,bb=('coals','p','x','c') if o=='coal' else ('sands','q','y','s')
    return fld,pp,xx,bb
PRE='+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, {H}), +fuel: Ff.Fuel(1n+n, z, {H})'
PA='e, n, z, rest, gear, facts, fuel'
if __name__=='__main__':
    raw(head()+'''# A visit of a conveyor end keeps the facts of FourFacts.bend: it gives an ore to a
# smelter, or it is empty, or the smelters are full.

def order_dir(cs: +List<Nat>, ws: +List<B.Way>, +d: Game.Rot, +h: M.Yes(Bool.not(Lu.has_dir(ws, d)))) -> M.Yes(Bool.not(Lu.has_dir(B.permute(cs, ws), d))):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      match ws:
        case Nil{}:
          order_dir(r, Nil{}, d, h)
        case Con{B.Way{+k, +e}, +t}:
          put_dir(B.nth(B.Way{k, e} <> t, c), B.permute(r, B.drop(B.Way{k, e} <> t, c)), d, Lu.nth_dir(t, c, k, e, d, h), order_dir(r, B.drop(B.Way{k, e} <> t, c), d, Lu.drop_dir(t, c, k, e, d, h)))
''')
    x=OUT.pop(); i=x.index('def order_dir'); OUT.append(x[:i]+'''def put_dir(x: Maybe<&2, B.Way>, +ws: +List<B.Way>, +d: Game.Rot, +a: M.Yes(Bool.not(Lu.dir_of(x, d))), +b: M.Yes(Bool.not(Lu.has_dir(ws, d)))) -> M.Yes(Bool.not(Lu.has_dir(B.cons_way(x, ws), d))):
  match x:
    case None{}:
      b
    case Some{B.Way{+j, +e}}:
      Lu.not_or(P.same_rot(e, d), Lu.has_dir(ws, d), a, b)

'''+x[i:])
    lemma('cut9_a','n: Nat',[('h','T.Le(1n+n, 10n)')],'T.Le(n, 9n)')
    raw('''def cut9_go(+n: Nat, b: Bool, +e: {Nat.is_lt(n, 10n) == b : Bool}) -> St.OneOf(T.Le(n, 9n), T.Le(10n, n)):
  match b:
    case True{}:
      Inl{cut9_a(n, A.succ_le_of_lt(n, 10n, e))}
    case False{}:
      Inr{A.le_of_lt_false(n, 10n, e)}

def cut9(+n: Nat) -> St.OneOf(T.Le(n, 9n), T.Le(10n, n)):
  cut9_go(n, Nat.is_lt(n, 10n), {==})''')
    for o in ('coal','sand'):
        O=o.capitalize()
        V='b: F.Beat; s p x r d: Nat; fp fx: Bool; b0 rr rf n s1: Nat'
        lemma(f'{o}_give',V,[('h',f'Su.{O}(b, s, n, x, r, d, fp, fx, b0, rr, rf)'),('u','{n == 1n+p : Nat}'),('v','{s1 == 1n+s : Nat}')],f'Su.{O}(b, s1, p, x, r, d, True{{}}, fx, b0, rr, rf)',split=['b'])
        lemma(f'{o}_less','s p x r n s1: Nat',[('u','{n == 1n+p : Nat}'),('v','{s1 == 1n+s : Nat}')],f'T.Le(Su.{o}_all(s1, p, x, r), Su.{o}_all(s, n, x, r))')
    lemma('full_or','c0 c1 c2 c3 p: Nat',[('c','St.OneOf(T.Le(p, 9n), T.Le(10n, p))')]+[(f'h{i}',f'T.Le(10n, c{i})') for i in range(4)],f'St.OneOf(T.Le(p, 9n), T.Le(50n, Nat.add({s4(["c0","c1","c2","c3"])}, p)))')
    lemma('none_or','s p: Nat',[('h','{p == 0n : Nat}')],'St.OneOf(T.Le(p, 9n), T.Le(50n, Nat.add(s, p)))')
    for j,w in enumerate('acde'):
        c=[f'c{i}' for i in range(4)]; c1=list(c); c1[j]=f'1n+c{j}'
        lemma(f'plus_{w}','c0 c1 c2 c3: Nat',[],f'{{{s4(c1)} == 1n+{s4(c)} : Nat}}')
    for o,Oc,i,t in (('coal','En.Coal{}',4,'p'),('sand','En.Sand{}',5,'q')):
        O=o.capitalize(); fld,pp,xx,bb=oreargs(o); H=f'Con{{{i}n, rest}}'; K=f'F.z_{t}(z)'
        pre=PRE.replace('{H}',H); nr=lambda l:f'F.near({l}, {i}n, F.base_{t}())'
        S=lambda f:', '.join(f.replace('@',f'F.z_{v}(z)') for v in 'acde')
        orev=lambda s,p_: f'Su.{O}(Ff.e_b(e), {s}, {p_}, F.k_n(F.z_{xx}(z)), Ff.lefts(z), Ff.dids(z), True{{}}, F.k_seen(F.z_{xx}(z)), Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e))'
        Z0=Zt(**{t:f'F.Tank{{F.k_n({K}), F.k_take({K}), u, True{{}}}}','done':f'Con{{{i}n, F.z_done(z)}}'})
        keep=f'Su.{o}_keep(Ff.e_b(e), Ff.{fld}(z), F.k_n({K}), F.k_n(F.z_{xx}(z)), Ff.lefts(z), Ff.dids(z), F.k_seen({K}), F.k_seen(F.z_{xx}(z)), Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e), {ff(o,H)}, why)'
        raw(f'''# ---- The {o} end ----

def seen_{t}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {{Or.next(F.parts(t, l), k, F.work_at(b, z, {H})) == B.settle({i}n, En.hands({Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), 0n, F.parts(t, l), k, {i}n, {nr("l")}, F.work_at(b, z, rest))) : B.Work}}:
  {{==}}

def kept_{t}({pre}, +u: Nat, +why: St.OneOf(T.Le(F.k_n({K}), 9n), T.Le(50n, Nat.add(Ff.{fld}(z), F.k_n({K}))))) -> Ff.Facts(e, {Z0}, rest):
  {fall(H,{o:keep,"ord":ordv(i,H)})}

def full_{t}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, x: ({{F.k_n({K}) == 0n : Nat}} | Mo.Nobody({nr("l")}, F.parts(t, l), F.cells(b, z), B.plain({i}n), En.item({Oc})))) ->
    St.OneOf(T.Le(F.k_n({K}), 9n), T.Le(50n, Nat.add(Ff.{fld}(z), F.k_n({K})))):
  match x:
    case Inl{{+h}}:
      none_or(Ff.{fld}(z), F.k_n({K}), h)
    case Inr{{+no}}:
      full_or({S(f"F.p_{o}(@)")}, F.k_n({K}), cut9(F.k_n({K})), {", ".join(f"Fm.ore_full({Oc}, F.{w}{{}}, t, l, b, z, no)" for w in "ACDE")})''')
        cases=''
        for w in 'acde':
            P=f'F.z_{w}(z)'
            NP=f'F.Pot{{{"1n+" if o=="coal" else ""}F.p_coal({P}), {"1n+" if o=="sand" else ""}F.p_sand({P}), F.p_made({P}), F.p_prog({P}), F.p_turn({P}), F.p_left({P}), F.p_seen({P}), F.p_did({P}), F.p_from({P})}}'
            Z1=Zt(**{w:NP,t:f'F.Tank{{j, F.k_take({K}), u, True{{}}}}','f1':'g1','f2':'g2','done':f'Con{{{i}n, F.z_done(z)}}'})
            pl=f'plus_{w}({S(f"F.p_{o}(@)")})'
            pv=lambda y: f'Ff.pot_{y}(Ff.e_t(e), {P}, {ff("p"+w,H)})'
            s1=f'Ff.{fld}(z)'
            NS=s4([(f'1n+' if v==w else '')+f'F.p_{o}(F.z_{v}(z))' for v in 'acde'])
            give=f'{o}_give(Ff.e_b(e), {s1}, j, F.k_n(F.z_{xx}(z)), Ff.lefts(z), Ff.dids(z), F.k_seen({K}), F.k_seen(F.z_{xx}(z)), Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e), F.k_n({K}), {NS}, {ff(o,H)}, ne, {pl})'
            less=f'{o}_less({s1}, j, F.k_n(F.z_{xx}(z)), Ff.lefts(z), F.k_n({K}), {NS}, ne, {pl})'
            nall=f'Su.{o}_all({NS}, j, F.k_n(F.z_{xx}(z)), Ff.lefts(z))'
            c0,c1=(CA('z'),SA('z')); 
            st=f'Su.stall_less(Ff.seens(z), Ff.dids(z), {c0}, {c1}, {nall if o=="coal" else c0}, {nall if o=="sand" else c1}, {ff("stall",H)}, {less if o=="coal" else f"A.le_refl({c0})"}, {less if o=="sand" else f"A.le_refl({c1})"})'
            ov={o:give,'stall':st,'ord':ordv(i,H),'p'+w:(f'(le, ({pv("sand")}, ({pv("craft")}, {pv("track")})))' if o=='coal' else f'({pv("coal")}, (le, ({pv("craft")}, {pv("track")})))')}
            if o=='coal': ov['early']=f'Su.early_less(Ff.e_b(e), {c0}, {nall}, {ff("early",H)}, {less})'
            raw(f'''def gave_{t}{w}({pre}, +u: Nat, +j: Nat, +ne: {{F.k_n({K}) == 1n+j : Nat}}, +g1: B.Sides, +g2: B.Sides, +le: T.Le(1n+F.p_{o}({P}), 10n)) -> Ff.Facts(e, {Z1}, rest):
  {fall(H,ov)}''')
            cases+=f'    case F.{w.upper()}{{}}:\n      ({Z1}, (rest, ({{==}}, (gear, (gave_{t}{w}({PA}, u, j, ne, g1, g2, le), {fuel_same()})))))\n'
        VW=f'F.work_at(Ff.e_b(e), F.set_pot(w, Fm.more({Oc}, F.pot(w, z)), F.with_flips(g1, g2, z)), rest)'
        CK=f'En.stock({Oc}, j, F.k_take({K}), u, 0n, False{{}})'
        C0=f'En.stock({Oc}, F.k_n({K}), F.k_take({K}), u, 0n, False{{}})'
        W0='F.work_at(Ff.e_b(e), z, rest)'
        raw(f'''def give_{t}({pre}, +u: Nat, +j: Nat, +ne: {{F.k_n({K}) == 1n+j : Nat}}, w: F.Who, +g1: B.Sides, +g2: B.Sides, +le: T.Le(1n+Fm.ore({Oc}, F.pot(w, z)), 10n)) -> Ff.Holds(e, n, B.settle({i}n, B.Moved{{{CK}, {VW}}})):
  match w:
{cases}
def give_at_{t}({pre}, +u: Nat, +j: Nat, +ne: {{F.k_n({K}) == 1n+j : Nat}}, +v: B.Work, x: Fm.OreIn({Oc}, Ff.e_b(e), z, rest, v)) -> Ff.Holds(e, n, B.settle({i}n, B.Moved{{{CK}, v}})):
  (+w, (+g1, (+g2, (+le, ev)))) = x
  %Equal.sym(B.Work, v, {VW}, ev) : Ff.Holds(e, n, B.settle({i}n, B.Moved{{{CK}, _}}))
  give_{t}({PA}, u, j, ne, w, g1, g2, le)

def handed_{t}({pre}, r: B.Moved, x: En.Handed({Oc}, F.k_n({K}), F.k_take({K}), 0n, {nr("Ff.e_l(e)")}, Ff.plan(e), Ff.e_k(e), {i}n, {W0}, r)) -> Ff.Holds(e, n, B.settle({i}n, r)):
  match r x:
    case B.Moved{{+c, +v}} Inl{{y}}:
      (+u, (+a, (+b, no))) = y
      %Equal.sym(B.Cell, c, {C0}, a) : Ff.Holds(e, n, B.settle({i}n, B.Moved{{_, v}}))
      %Equal.sym(B.Work, v, {W0}, b) : Ff.Holds(e, n, B.settle({i}n, B.Moved{{{C0}, _}}))
      ({Z0}, (rest, ({{==}}, (gear, (kept_{t}({PA}, u, full_{t}(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), z, no)), {fuel_same()})))))
    case B.Moved{{+c, +v}} Inr{{y}}:
      (+u, (+j, (+w, (+ne, (+a, (nr, land)))))) = y
      %Equal.sym(B.Cell, c, {CK}, a) : Ff.Holds(e, n, B.settle({i}n, B.Moved{{_, v}}))
      give_at_{t}({PA}, u, j, ne, v, Fm.ore_lands({Oc}, Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), z, rest, Ff.e_k(e), w, v, nr, land))

def turn_{t}({pre}) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H})), B.settle({i}n, En.hands({Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), 0n, Ff.plan(e), Ff.e_k(e), {i}n, {nr("Ff.e_l(e)")}, {W0})), seen_{t}(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  handed_{t}({PA}, En.hands({Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), 0n, Ff.plan(e), Ff.e_k(e), {i}n, {nr("Ff.e_l(e)")}, {W0}),
    En.hands_is({Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), 0n, Ff.plan(e), Ff.e_k(e), {i}n, {nr("Ff.e_l(e)")}, {W0}, F.valves(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), z), order_dir(B.row_at(B.orders_of(Ff.e_l(e)), {i}n), F.base_{t}(), Game.South{{}}, {{==}})))''')
    s=''.join(OUT)

    open(D_+'FourEnds.bend','w').write(s)
