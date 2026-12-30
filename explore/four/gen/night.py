import sys; sys.path.insert(0,'/root/w/gen')
import lia
from sums_defs import *
lia.OUT.clear()
OUT=lia.OUT
for a,b in (('Cold','Rest'),('Rest','Go'),('Go','Rest')): lia.RED[f'F.after(F.{a}{{}})']=f'F.{b}{{}}'
raw('''import Base
import ./Arith.bend as A
import ./FourBoard.bend as F
import ./FourSums.bend as Su
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The sums of the 24-tile print between two ticks: what the feeds leave true and
# what the next tick starts from.
''')
raw(lia.NOTDEF)
for o,A,(go,rest),(t2,t1),calm in (('coal','Coal',('2161n','2165n'),('2169n','1996n'),'1756n'),('sand','Sand',('1181n','1185n'),('1189n','996n'),'776n')):
    data_on(f'{A}Wait','b: F.Beat; g l q x ba: Nat','b',{
      'F.Cold{}':'T.Le(Nat.add(g, Nat.mul(3n, l)), Nat.mul(5n, q))',
      'F.Rest{}':f'St.OneOf(T.Le(x, 9n), St.OneOf(T.Le(Nat.add(g, Nat.mul(2n, l)), Nat.mul(5n, q)), T.Le({rest}, ba)))',
      'F.Go{}':f'St.OneOf(T.Le(x, 9n), St.OneOf(T.Le(Nat.add(g, l), Nat.mul(5n, q)), T.Le({go}, ba)))'},
      doc='g: the credit, l: what a tick uses of it, q: the worth of an item, x: the items outside, ba: the ore in the print.' if o=='coal' else '')
    data_on(f'{A}End','b: F.Beat; s p r: Nat','b',{
      'F.Cold{}':f'T.Le(Su.{o}_all(s, p, 0n, r), {calm})','F.Rest{}':'Unit',
      'F.Go{}':f'St.OneOf(T.Le(p, 9n), T.Le({t1}, Su.{o}_all(s, p, 0n, r)))'})
data('Came','g l q k kq h x: Nat','St.OneOf({h == 0n : Nat}, St.OneOf(T.Le(Nat.add(h, kq), Nat.add(g, l)), M.Both({h == Nat.mul(5n, q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, q), kq), Nat.add(g, l)), T.Le(10n, Nat.add(k, x))))))',doc='The credit h after a tick in which k items came, worth kq.')
data('Some_or','k q kq: Nat','St.OneOf({k == 0n : Nat}, T.Le(q, kq))')
data_on('Spent','b: F.Beat; l: Nat','b',{'F.Cold{}':'Unit','F.Rest{}':'Unit','F.Go{}':'Unit'}) if False else None
raw('''def uses(b: F.Beat, +l: Nat) -> Nat:
  match b:
    case F.Cold{}:
      Nat.mul(2n, l)
    case F.Rest{}:
      l
    case F.Go{}:
      Nat.mul(2n, l)''')
for b,v in (('Cold','Nat.mul(2n, l)'),('Rest','l'),('Go','Nat.mul(2n, l)')): lia.RED[f'uses(F.{b}{{}}, l)']=v
for o,A in (('coal','Coal'),('sand','Sand')):
    al=f'Su.{o}_all'
    base=[('small','T.Le(Nat.mul(5n, l), q)'),('w',f'{A}Wait(b, g, l, q, x, {al}(s, p, x, r))'),('c','Came(g, l, q, k, kq, h, x)'),('u','Some_or(k, q, kq)'),('top','T.Le(g, Nat.mul(5n, q))')]
    lemma(f'{o}_fed',"b: F.Beat; s p x r k kq g l q h: Nat",base+[('e',f'{A}End(b, s, p, r)'),('pp','T.Le(p, 10n)'),('xx','T.Le(Nat.add(k, x), 10n)')],
      f'Su.{A}(b, s, p, Nat.add(k, x), r, 0n, False{{}}, False{{}}, {al}(s, p, Nat.add(k, x), r), Nat.add(h, uses(b, l)), Nat.mul(5n, q))',split=('b',),doc='The facts of the visits hold after the feeds.' if o=='coal' else '')
    lemma(f'{o}_calm',"b: F.Beat; s p x r k: Nat",[('e',f'{A}End(b, s, p, r)'),('xx','T.Le(Nat.add(k, x), 10n)')],
      {'coal':f'Su.Early(b, {al}(s, p, Nat.add(k, x), r))','sand':'Unit'}[o],split=('b',)) if o=='coal' else None
    ends=f'Su.{A}(b, s, p, x, r, d, True{{}}, True{{}}, b0, Nat.add(h, uses(b, l)), Nat.mul(5n, q))'
    lemma(f'{o}_next',"b: F.Beat; s p x r d b0 h l q: Nat",[('c',ends),('few','T.Le(d, 4n)')],f'{A}Wait(F.after(b), h, l, q, x, {al}(s, p, x, r))',split=('b',),doc='At the end of a tick the next one can start.' if o=='coal' else '')
    lemma(f'{o}_last',"b: F.Beat; s p x r d b0 h l q: Nat",[('c',ends),('few','T.Le(d, 4n)')],f'{A}End(F.after(b), s, p, r)',split=('b',))
    full={'coal':'2157n','sand':'1177n'}[o]
    # lost credit: the print was full
    lemma(f'{o}_lost',"b: F.Beat; b0 x k kq g l q h: Nat",[('small','T.Le(Nat.mul(5n, l), q)'),('w',f'{A}Wait(b, g, l, q, x, b0)'),('u','Some_or(k, q, kq)'),('top','T.Le(g, Nat.mul(5n, q))'),('n','T.Le(1n+Nat.add(Nat.mul(5n, q), kq), Nat.add(g, l))'),('f','T.Le(10n, Nat.add(k, x))')],
      {'coal':'T.Le(2161n, b0)','sand':'T.Le(1181n, b0)'}[o],split=('b',))
    lemma(f'{o}_base',"b: F.Beat; s p x r d b0 rr rf: Nat; fp fx: Bool",[('c',f'Su.{A}(b, s, p, x, r, d, fp, fx, b0, rr, rf)')],f'T.Le(b0, Nat.add({al}(s, p, x, r), d))',split=('b',))
    lemma(f'{o}_ten',"b: F.Beat; s p x r d b0 rr rf: Nat; fp fx: Bool",[('c',f'Su.{A}(b, s, p, x, r, d, fp, fx, b0, rr, rf)')],'M.Both(T.Le(p, 10n), T.Le(x, 10n))',split=('b',))
# halves
data('Step','fire: Bool; f0 f1: Nat','St.OneOf(M.Both({f0 == 1n+f1 : Nat}, {fire == False{} : Bool}), M.Both({f0 == 0n : Nat}, M.Both({f1 == 4n : Nat}, {fire == True{} : Bool})))',doc='The ticks to the next offer, in two ticks after each other.')
V='fire0 fire: Bool; f0 f1 m n l k rear tl: Nat'
H=lambda u:[('h',f'Su.Half(fire0, f0, {u}, m, n, l, k, 1n, 1n, rear, 0n)'),('ll','T.Le(l, 39n)'),('kk','T.Le(k, 39n)'),('t','St.OneOf({tl == 1n : Nat}, {rear == 0n : Nat})')]
G=lambda u:f'Su.Half(fire, f1, {u}, m, n, l, k, 0n, 0n, rear, tl)'
lemma('half_tick',V+'; u: Nat',H('u')+[('s','{f0 == 1n+f1 : Nat}')],G('u'))
lemma('half_fire',V+'; u: Nat',H('1n+u')+[('s','M.Both({f0 == 0n : Nat}, M.Both({f1 == 4n : Nat}, {fire == True{} : Bool}))')],G('u'))
lemma('half_idle',V,H('0n')+[('s','M.Both({f0 == 0n : Nat}, M.Both({f1 == 4n : Nat}, {fire == True{} : Bool}))')],G('0n'))
raw(f'''def Halves(+fire: Bool, +f1: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +v: Nat, +w: Nat, +rear: Nat, +tl: Nat) -> Data:
  Sigma<&2, &2, Nat, +u => Su.Half(fire, f1, u, m, n, l, k, v, w, rear, tl)>

def half_at(+fire0: Bool, +fire: Bool, +f0: Nat, +f1: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +rear: Nat, +tl: Nat, u: Nat, +h: Su.Half(fire0, f0, u, m, n, l, k, 1n, 1n, rear, 0n), +ll: T.Le(l, 39n), +kk: T.Le(k, 39n), +t: St.OneOf({{tl == 1n : Nat}}, {{rear == 0n : Nat}}), s: Step(fire, f0, f1)) -> Halves(fire, f1, m, n, l, k, 0n, 0n, rear, tl):
  match u s:
    case +u Inl{{x}}:
      (+a, b) = x
      (u, half_tick(fire0, fire, f0, f1, m, n, l, k, rear, tl, u, h, ll, kk, t, a))
    case 0n Inr{{+x}}:
      (0n, half_idle(fire0, fire, f0, f1, m, n, l, k, rear, tl, h, ll, kk, t, x))
    case 1n++u Inr{{+x}}:
      (u, half_fire(fire0, fire, f0, f1, m, n, l, k, rear, tl, u, h, ll, kk, t, x))

# A belt and its two smelters from the end of a tick to the start of the next.
def half_next(+fire0: Bool, +fire: Bool, +f0: Nat, +f1: Nat, +m: Nat, +n: Nat, +l: Nat, +k: Nat, +rear: Nat, +tl: Nat, h: Halves(fire0, f0, m, n, l, k, 1n, 1n, rear, 0n), +ll: T.Le(l, 39n), +kk: T.Le(k, 39n), +t: St.OneOf({{tl == 1n : Nat}}, {{rear == 0n : Nat}}), +s: Step(fire, f0, f1)) -> Halves(fire, f1, m, n, l, k, 0n, 0n, rear, tl):
  (+u, x) = h
  half_at(fire0, fire, f0, f1, m, n, l, k, rear, tl, u, x, ll, kk, t, s)
''')
lemma('half_few','fire: Bool; f1 m n l k rear tl u: Nat',[('h','Su.Half(fire, f1, u, m, n, l, k, 0n, 0n, rear, tl)'),('ll','T.Le(l, 39n)'),('kk','T.Le(k, 39n)')],'T.Le(Nat.add(m, n), 2n)',doc='A half holds at most two finished pieces.')
lemma('books_next','t: M.Timing; k0 d r sold m1 m2 n1 n2 h: Nat',[('b','Su.Books(t, k0, d, r, sold, m1, m2, n1, n2)'),('s','St.OneOf({Nat.add(Nat.mul(40n, sold), h) == Nat.add(k0, d) : Nat}, {h == 0n : Nat})'),('rr','T.Le(r, 156n)')],'Su.Books(t, h, 0n, r, 0n, m1, m2, n1, n2)',split=('t',))
lemma('books_most','k0 r m1 m2 n1 n2: Nat',[('b','Su.Books(M.Nominal{}, k0, 0n, r, 0n, m1, m2, n1, n2)'),('a','T.Le(m1, 2n)'),('c','T.Le(m2, 2n)'),('e','T.Le(n1, 3n)'),('f','T.Le(n2, 3n)')],'T.Le(k0, 556n)')
open('/home/user/mindustry-wiki/model/FourNight.bend','w').write(''.join(OUT))
