import sys; sys.path.insert(0,'/root/w/gen')
from lia import *
import lia
if __name__!='__main__':
    def lemma(*a,**k): pass
CTORS['F.Beat2']=['F.Cold{}','F.Rest{}']
raw('''import Base
import ./Arith.bend as A
import ./FourBoard.bend as F
import ./FourCook.bend as Co
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The numbers of the 24-tile print during a tick, and what each update keeps.
# s: an ore in the four smelters, p: in the end of its phase conveyor, x: in the
# conveyor outside. r: steps left of the four crafts, d: the steps done in this
# tick. fp, fx: the end and the outside conveyor were visited. A coal is 40
# steps, a sand 20.''')
raw(NOTDEF)
W={'coal':(40,2157,2000),'sand':(20,1177,1000)}
big={}
for o,(w,hard,whole) in W.items():
    O=o.capitalize()
    num(f'{o}_all','s p x r: Nat',f'Nat.add(Nat.mul({w}n, Nat.add(s, Nat.add(p, x))), r)')
    def calm(y): return f'St.OneOf(T.Le(x, 9n), St.OneOf(T.Le(rr, rf), T.Le({hard+4*y+4}n, Nat.add({o}_all(s, p, x, r), d))))'
    data_on(f'{O}2','b: F.Beat; s p x r d: Nat; fx: Bool; rr rf: Nat','b',{'F.Go{}':f'St.OneOf({{fx == False{{}} : Bool}}, {calm(2)})','F.Rest{}':calm(1),'F.Cold{}':calm(2)},'The outside conveyor has room, or the waiting items lose no credit, or there is plenty.')
    data_on(f'{O}1','b: F.Beat; s p r d: Nat; fp fx: Bool','b',{'F.Go{}':f'St.OneOf({{fx == True{{}} : Bool}}, St.OneOf(T.Le(p, 9n), T.Le({whole-4}n, Nat.add({o}_all(s, p, 0n, r), d))))','o':f'St.OneOf({{fp == False{{}} : Bool}}, St.OneOf(T.Le(p, 9n), T.Le({whole}n, Nat.add({o}_all(s, p, 0n, r), d))))'},'The end of the conveyor has room, or there is plenty.')
    data(f'{O}','b: F.Beat; s p x r d: Nat; fp fx: Bool; b0 rr rf: Nat',f'M.Both(M.Both(T.Le(p, 10n), T.Le(x, 10n)), M.Both(T.Le(b0, Nat.add({o}_all(s, p, x, r), d)), M.Both({O}2(b, s, p, x, r, d, fx, rr, rf), {O}1(b, s, p, r, d, fp, fx))))')
    V='b: F.Beat; s p x r d: Nat; fp fx: Bool; b0 rr rf: Nat'
    lemma(f'{o}_cook',V+'; s1 r1 d1: Nat',[('h',f'{O}(b, s, p, x, r, d, fp, fx, b0, rr, rf)'),('e',f'T.Le(Nat.add(Nat.mul({w}n, s), Nat.add(r, d)), Nat.add(Nat.mul({w}n, s1), Nat.add(r1, d1)))')],f'{O}(b, s1, p, x, r1, d1, fp, fx, b0, rr, rf)',split=['b'],doc='A smelter was visited.')
    lemma(f'{o}_hand',V,[('h',f'{O}(b, s, 1n+p, x, r, d, fp, fx, b0, rr, rf)')],f'{O}(b, 1n+s, p, x, r, d, True{{}}, fx, b0, rr, rf)',split=['b'],doc='The end gave one to a smelter.')
    lemma(f'{o}_keep',V,[('h',f'{O}(b, s, p, x, r, d, fp, fx, b0, rr, rf)'),('e','St.OneOf(T.Le(p, 9n), T.Le(50n, Nat.add(s, p)))')],f'{O}(b, s, p, x, r, d, True{{}}, fx, b0, rr, rf)',split=['b'],doc='The end gave none: it is empty, or the smelters are full.')
    V2='s p x r d: Nat; fp fx: Bool; b0 rr rf: Nat'
    lemma(f'{o}_send',V2,[('h',f'{O}(F.Go{{}}, s, p, 1n+x, r, d, fp, fx, b0, rr, rf)'),('e','T.Le(1n+p, 10n)')],f'{O}(F.Go{{}}, s, 1n+p, x, r, d, fp, True{{}}, b0, rr, rf)',doc='The outside conveyor sent one.')
    lemma(f'{o}_stay',V2,[('h',f'{O}(F.Go{{}}, s, p, x, r, d, fp, False{{}}, b0, rr, rf)'),('e','St.OneOf(T.Le(x, 9n), M.Both(T.Le(10n, x), T.Le(10n, p)))')],f'{O}(F.Go{{}}, s, p, x, r, d, fp, True{{}}, b0, rr, rf)',doc='It could not send.')
    for b in ('Rest','Cold'):
        lemma(f'{o}_wait_{b.lower()}',V2,[('h',f'{O}(F.{b}{{}}, s, p, x, r, d, fp, fx, b0, rr, rf)')],f'{O}(F.{b}{{}}, s, p, x, r, d, fp, True{{}}, b0, rr, rf)')
# ---- stall
data('Stall','v d cb sb: Nat','St.OneOf(T.Le(v, d), St.OneOf(T.Le(cb, 2156n), T.Le(sb, 1176n)))','Every visited smelter worked, or an ore is short. v: visited.')
data_on('Early','b: F.Beat; cb: Nat','b',{'F.Cold{}':'T.Le(cb, 2156n)','o':'Unit'})
lemma('early_less','b: F.Beat; cb cb1: Nat',[('h','Early(b, cb)'),('e','T.Le(cb1, cb)')],'Early(b, cb1)',split=['b'])
lemma('stall_less','v d cb sb cb1 sb1: Nat',[('h','Stall(v, d, cb, sb)'),('e','T.Le(cb1, cb)'),('f','T.Le(sb1, sb)')],'Stall(v, d, cb1, sb1)')
lemma('stall_work','v d cb sb cb1 sb1: Nat',[('h','Stall(v, d, cb, sb)'),('e','T.Le(cb1, cb)'),('f','T.Le(sb1, sb)')],'Stall(1n+v, 1n+d, cb1, sb1)')
lemma('stall_idle','b: F.Beat; v d cs cp cx ss sp sx r c s: Nat',[('h','St.OneOf({F.had_of(b) == False{} : Bool}, St.OneOf(T.Le(c, 0n), T.Le(s, 1n)))'),('w','Early(b, coal_all(cs, cp, cx, r))'),('cc','T.Le(cs, Nat.add(c, 30n))'),('dd','T.Le(ss, Nat.add(s, 30n))'),
   ('p','M.Both(M.Both(T.Le(cp, 10n), T.Le(cx, 10n)), M.Both(T.Le(sp, 10n), T.Le(sx, 10n)))'),('q','T.Le(r, 156n)')],
   'Stall(v, d, coal_all(cs, cp, cx, r), sand_all(ss, sp, sx, r))',split=['b'])
# ---- ledger
MAC['Co.Down']=(['t','left','l'],'t',{'M.Nominal{}':'{left == 1n+l : Nat}','M.Float{}':'St.OneOf({left == 1n+l : Nat}, M.Both({left == 0n : Nat}, {l == 0n : Nat}))'})
data_on('Exactly','t: M.Timing; made left l d sum: Nat','t',{'M.Nominal{}':'T.Le(Nat.add(l, Nat.add(d, Nat.mul(40n, made))), Nat.add(Nat.mul(40n, sum), left))','M.Float{}':'Unit'})
data('Ledger','t: M.Timing; coal sand made left a s sum l d: Nat','''M.Both(T.Le(Nat.add(Nat.mul(40n, coal), left), Nat.add(Nat.mul(40n, a), Nat.add(l, d))), M.Both(T.Le(Nat.add(Nat.mul(40n, a), l), Nat.add(Nat.mul(40n, coal), left)),
    M.Both(T.Le(Nat.add(Nat.mul(20n, sand), left), Nat.add(Nat.mul(20n, s), Nat.add(l, d))), M.Both(T.Le(Nat.add(Nat.mul(20n, s), l), Nat.add(Nat.mul(20n, sand), left)),
    M.Both(T.Le(Nat.add(Nat.mul(40n, sum), left), Nat.add(Nat.mul(40n, made), 1n+l)), M.Both(T.Le(a, coal), M.Both(T.Le(s, sand), Exactly(t, made, left, l, d, sum))))))))'''.replace('\n    ',' '),"A smelter's update as a balance: steps in stock, steps done, silicon made.")
V='t: M.Timing; ready: Bool; coal sand made left: Nat; p: U32; a s sum l: Nat; q: U32; d: Nat'
A='coal, sand, made, left, p, a, s, sum, l, q, d'
L='Ledger(t, coal, sand, made, left, a, s, sum, l, d)'
E=lambda *xs: xs
nn=lambda x,y:f'{{{x} == {y} : Nat}}'
lemma('ledger_stays',V,[('h1',nn('d','0n')),('h2',nn('a','coal')),('h3',nn('s','sand')),('h4',nn('l','left')),('h5',nn('sum','made'))],L,split=['t'])
lemma('ledger_steps',V,[('h1',nn('d','1n')),('h2',nn('a','coal')),('h3',nn('s','sand')),('h4','Co.Down(t, left, l)'),('h5',nn('sum','made'))],L,split=['t'])
lemma('ledger_ends',V,[('h1',nn('d','1n')),('h2',nn('coal','1n+a')),('h3',nn('sand','2n+s')),('h4',nn('left','0n')),('h6',nn('l','39n')),('h5',nn('sum','1n+made'))],L,split=['t'])
raw(f'''def ledger(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, x: Co.Did(t, ready, {A})) -> {L}:
  match x:
    case Inl{{y}}:
      (+h1, (+h2, (+h3, (+h4, (+h5, (h6, no)))))) = y
      ledger_stays(t, ready, {A}, h1, h2, h3, h4, h5)
    case Inr{{Inl{{y}}}}:
      (+h1, (+h2, (+h3, (+h4, (+h5, h6))))) = y
      ledger_steps(t, ready, {A}, h1, h2, h3, h4, h5)
    case Inr{{Inr{{y}}}}:
      (+h1, (+h2, (+h3, ((+h7, h8), (+h5, h6))))) = y
      ledger_ends(t, ready, {A}, h1, h2, h3, h7, h8, h5)

def why(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, x: Co.Did(t, ready, {A})) ->
    St.OneOf({{d == 1n : Nat}}, M.Both({{d == 0n : Nat}}, Co.No(ready, coal, sand))):
  match x:
    case Inl{{y}}:
      (h1, (h2, (h3, (h4, (h5, (h6, no)))))) = y
      Inr{{(h1, no)}}
    case Inr{{Inl{{y}}}}:
      (h1, r) = y
      Inl{{h1}}
    case Inr{{Inr{{y}}}}:
      (h1, r) = y
      Inl{{h1}}''')
# ---- a belt and its two smelters
data('Half','fire: Bool; phi u m n l k v w rear tl: Nat','M.Both(T.Le(rear, Nat.add(Nat.mul(5n, u), Nat.add(phi, tl))), St.OneOf(T.Le(Nat.add(Nat.mul(40n, Nat.add(m, n)), Nat.mul(2n, Nat.add(Nat.mul(5n, u), phi))), Nat.add(6n, Nat.add(Nat.add(l, k), Nat.add(v, w)))), M.Both({fire == True{} : Bool}, M.Both({rear == 0n : Nat}, M.Both({u == 0n : Nat}, M.Both({phi == 4n : Nat}, M.Both(T.Le(Nat.mul(40n, Nat.add(m, n)), Nat.add(8n, Nat.add(Nat.add(l, k), Nat.add(v, w)))), M.Both(T.Le(Nat.add(m, Nat.mul(10n, v)), 10n), T.Le(Nat.add(n, Nat.mul(10n, w)), 10n)))))))))',
 "Two smelters and their belt. m, n: silicon waiting, l, k: steps left, v, w: 1 if visited. phi: ticks until they offer again,\n# u: how often 5 ticks more the belt needs. tl: 1 if the belt is still to visit. On an offering tick with an empty belt all goes out.")
MAC['Co.Fired']=(['fire','m','n','rear'],'St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, rear))))')
V='fire: Bool; phi u m n l k w rear tl: Nat; m1 g l1 rear1 tl1: Nat'
hy=[('e','T.Le(Nat.add(Nat.mul(40n, Nat.add(m1, g)), l), Nat.add(Nat.mul(40n, m), 1n+l1))'),('r','T.Le(rear1, Nat.add(Nat.mul(15n, g), rear))'),('c','T.Le(tl, tl1)'),('f','Co.Fired(fire, m1, g, rear)'),('z','St.OneOf({g == 0n : Nat}, T.Le(1n, g))')]
lemma('half_first',V,[('h','Half(fire, phi, u, m, n, l, k, 0n, w, rear, tl)')]+hy,'Half(fire, phi, Nat.add(Nat.mul(3n, g), u), m1, n, l1, k, 1n, w, rear1, tl1)')
lemma('half_second',V,[('h','Half(fire, phi, u, n, m, k, l, w, 0n, rear, tl)')]+hy,'Half(fire, phi, Nat.add(Nat.mul(3n, g), u), n, m1, k, l1, w, 1n, rear1, tl1)')
lemma('half_belt','fire: Bool; phi u m n l k v w rear tl rear1 tl1: Nat',[('h','Half(fire, phi, u, m, n, l, k, v, w, rear, tl)'),('r','St.OneOf(T.Le(1n+rear1, rear), {rear1 == 0n : Nat})'),('c','T.Le(tl, 1n+tl1)')],'Half(fire, phi, u, m, n, l, k, v, w, rear1, tl1)')
lemma('half_most','fire: Bool; phi u m n l k v w rear tl: Nat',[('h','Half(fire, phi, u, m, n, l, k, v, w, rear, tl)'),('a','M.Both(T.Le(l, 39n), T.Le(k, 39n))'),('b','M.Both(T.Le(v, 1n), T.Le(w, 1n))')],'M.Both(T.Le(m, 9n), T.Le(n, 9n))')
# ---- books
data_on('Books','t: M.Timing; k0 d r sold m1 m2 n1 n2: Nat','t',{'M.Nominal{}':'T.Le(Nat.add(k0, Nat.add(d, r)), Nat.add(Nat.mul(40n, Nat.add(sold, Nat.add(Nat.add(m1, m2), Nat.add(n1, n2)))), 156n))','M.Float{}':'Unit'},'What was worked is silicon somewhere or steps of a craft. m1, m2: silicon in the smelters, n1, n2: on the belts.')
lemma('books_cook','t: M.Timing; k0 d r sold m1 m2 n1 n2 m3 m4 n3 n4 made left l e sum r1: Nat; d1: Nat',[('h','Books(t, k0, d, r, sold, m1, m2, n1, n2)'),('x','Exactly(t, made, left, l, e, sum)'),('y','{Nat.add(r1, left) == Nat.add(r, l) : Nat}'),('w','{d1 == Nat.add(d, e) : Nat}'),
   ('z','T.Le(Nat.add(sum, Nat.add(Nat.add(m1, m2), Nat.add(n1, n2))), Nat.add(made, Nat.add(Nat.add(m3, m4), Nat.add(n3, n4))))')],'Books(t, k0, d1, r1, sold, m3, m4, n3, n4)',split=['t'])
lemma('books_sell','t: M.Timing; k0 d r sold m1 m2 n1 n2 sold1 n3 n4: Nat',[('h','Books(t, k0, d, r, sold, m1, m2, n1, n2)'),('z','T.Le(Nat.add(sold, Nat.add(n1, n2)), Nat.add(sold1, Nat.add(n3, n4)))')],'Books(t, k0, d, r, sold1, m1, m2, n3, n4)',split=['t'])
if __name__=='__main__':
    OUT[:]=[re.sub(r', \+(\w+)(\)+) = y',r', \1\2 = y',x) for x in OUT]
    open('/home/user/mindustry-wiki/model/FourSums.bend','w').write(''.join(OUT))
