# Writes src_bend/WeaverPairOutlet.bend (the visit of the outlet belt) and src_bend/WeaverPairLoop.bend (the whole update loop).
from gen_pairbelts import *
from gen_pairbelts import INVI, RESI, NAPS, VIS
def lin(goal, *hy, **at): return '@lin{{ ' + ' ||| '.join([goal] + [f'{h} :: {p}' for h, p in hy] + [f'{k} := {v}' for k, v in at.items()]) + ' }}'
X, i, u = 'O', 8, 'uo'
sp = 'On.slow()'
OPEN, NEW = 'On.Bt{Li.P0{}, low, n}', 'On.Bt{Li.P0{}, M.one(), 1n+n}'
D_ = lambda O, **k: INVI('1n+f', **{'O': O, 'todo': '8n <> todo', **k})
INV, vv = D_(OPEN), VIS(8, O=OPEN)
o0 = lambda O: SL(O)
G_ = lambda what, O: f"Iv.{what}({CTXA}, 1n+f, {SL(O)}, {S_(O=O, todo='8n <> todo')}, inv)"
vuN = f'(({{==}}, le), Ex.way_empty(rsO, m, e, 0n, iO, jO))'
HEAD = IMP2 + '''import ./WeaverPairInv.bend as Iv
%s
# %s
# Written by explore/phase/gen_pairend.py and fill.py.

'''
out = HEAD % ('', 'The visit of the outlet belt of the 4x3 with two weavers keeps the invariant of WeaverPairInv.bend.')
out += f'''def dry_8.at(cc: Bool, {CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{uo == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RESI(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (Iv.St{{{S_(O=NEW, todo='M.swap(todo)', uo='0n')}}}, (St.sleep_8({arg(ENV)}, {WS(X)}, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(vo=napo(8, X, OPEN, NEW, u), vu=vuN)}))
    case False{{}}:
{split('      ')}      (Iv.St{{{S_(O=NEW, done='8n <> done', uo='0n')}}}, (St.idle_8({arg(ENV)}, {WS(X)}, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(vo=seqo(8, X, OPEN, NEW, u, 'g'), vu=vuN)}))

def short(+low: U32, +n: Nat, d: In.Dry(Li.P0{{}}, low, n)) -> T.Le(n, 60n):
  (x, y) = d
  y

def dry_8.go({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{uo == 1n : Nat}}), ou: Ex.Out({OPEN}, rsO, m, e, uo)) -> {RESI(vv)}:
  (+o1, +o2) = own
  (d, w) = ou
  dry_8.at(Nat.is_eq(1n+n, 60n), {CA}, f, {sel(X)}, low, n, inv, {{==}}, o1, o2, Lo.below(n, 60n, short(low, n, d), o1))

def dry_8({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, +inv: {INV}) -> {RESI(vv)}:
  dry_8.go({CA}, f, {sel(X)}, low, n, inv, Or.seat_own(8n, done, todo, n, uo, {G_('seat_8', OPEN)}, {{==}}), {G_('get_vu', OPEN)})

def sell_off(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: T.Le(r, 238n), +s: Iv.Sell(tm, lagS, r, D, lag, 1n+n, V)) -> Iv.Sell(tm, Nat.sub(lagS, V), r, D, lag, n, V):
  match tm:
    case M.Nominal{{}}:
      +m = {{A.mul_le_mul_r(r, 238n, D, h) : T.Le(Nat.mul(r, D), Nat.mul(238n, D))}}
      Su.down2(lagS, V, Nat.mul(r, D), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(238n, D))),
        {lin('lagS + R <= V + (lag + (X + 238*D))', ('lagS + R <= lag + ((V + X) + 238*D)','s'), R='Nat.mul(r, D)', X='Nat.mul(n, V)')},
        {lin('R <= lag + (X + 238*D)', ('R <= 238*D','m'), R='Nat.mul(r, D)', X='Nat.mul(n, V)')})
    case M.Float{{}}:
      Unit{{}}

'''
OPEN, NEW = 'On.Bt{b, low, n}', 'Se.bt(v)'
INV, vv = D_(OPEN), VIS(8, O=OPEN); BLN = '+b: Li.Pos, +low: U32, +n: Nat'
LN, W0 = 'On.lane(8n, 11n, Game.South{})', work(O=OPEN)
roll = f'G.roll(Li.load(2n, b), n, {sp}, M.one(), {P}, t, {LN}, {W0})'
KK = 'Nat.add(k0, k1)'; SELL = lambda lagS, n: f'Iv.Sell(tm, {lagS}, Nat.add(r0, r1), D, lag, {n}, V)'
base = f'{CA}, f, {sel(X)}, b, low, n, inv, o1, o2'
OF = f'Li.offer(2n, {P}, t, {LN}, {W0})'
out += f'''def wet_8.end({CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{uo == 1n : Nat}}, +v: Li.Slid, +sold2: Nat, +lagS2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of(2n, v), {work(O=OPEN, sold='sold2')}}} : G.Moved}},
  +ou: Ex.Out(Se.bt(v), rsO, m, e, 0n), +se: {SELL('lagS2', f'Nat.add(Lo.held(Se.bt(v)), {KK})')}, +ac: T.Le(sum0, Nat.add(lagS2, Nat.mul(sold2, V)))) -> {RESI(vv)}:
{split()}  (Iv.St{{{S_(O=NEW, done='8n <> done', uo='0n', sold='sold2', lagS='lagS2')}}}, (St.rolls_8({arg(ENV)}, {WS(X)}, b, low, n, v, {mx('0')}, {mx('1')}, sold2, h),
    {pack(vo=seqo(8, X, OPEN, NEW, u, 'Lo.slid_nap(v)'), vu='ou', ve='se', vm='ac')}))

def wet_8.at(c: Bool, {CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{uo == 1n : Nat}}, +so: M.Yes(Li.some(b)), +e1: {{Li.at_end(b, {sp}) == c : Bool}}, +v: Nat, +k: Ta.K(rsO, b, low, v), +g: T.Le(v, Ex.due(m, e, 1n)), +hr: T.Le(Nat.add(r0, r1), 238n)) -> {RESI(vv)}:
  match c:
    case False{{}}:
      wet_8.end({base}, Li.stay(b, {sp}), sold, lagS, Li.roll_stay(b, 2n, n, {sp}, {P}, t, {LN}, {W0}, so, (%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})),
        Ex.out_slid(Li.stay(b, {sp}), rsO, m, e, v, Ta.k_on(rsO, {sp}, mO, True{{}}, okO, b, low, v, k, e1), In.clear_stay(b, {sp}), g),
        (%Lo.held_left(Li.stay(b, {sp})) : {SELL('lagS', f'Nat.add(_, {KK})')}; %In.stay_left(b, {sp}) : {SELL('lagS', f'Nat.add(_, {KK})')}; {G_('get_ve', OPEN)}), {G_('get_vm', OPEN)})
    case True{{}}:
      wet_8.end({base}, Li.pass(b, {sp}), 1n+sold, Nat.sub(lagS, V), Li.roll_pass(b, 2n, n, {sp}, {P}, t, {LN}, {W0}, {work(O=OPEN, sold='1n+sold')}, so, Ta.k_two(rsO, {sp}, mO, True{{}}, okO, b, low, v, k), e1, {{==}}),
        Ex.out_slid(Li.pass(b, {sp}), rsO, m, e, v, Ta.k_pass(rsO, {sp}, mO, True{{}}, okO, b, low, v, k, e1), In.clear_pass(b, {sp}), g),
        (%Lo.held_left(Li.pass(b, {sp})) : {SELL('Nat.sub(lagS, V)', f'Nat.add(_, {KK})')}; %In.pass_left(b, {sp}) : {SELL('Nat.sub(lagS, V)', f'Nat.add(_, {KK})')};
          sell_off(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(A.pred(Li.count(b)), {KK}), V, hr, (%In.full_count(b, so) : {SELL('lagS', f'Nat.add(_, {KK})')}; {G_('get_ve', OPEN)}))),
        Lo.sold_up(sum0, lagS, sold, V, {G_('get_vm', OPEN)}))

def wet_8.go({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{uo == 1n : Nat}}), +so: M.Yes(Li.some(b)), ou: Ex.Out({OPEN}, rsO, m, e, uo), kk: M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1))) -> {RESI(vv)}:
  (+o1, +o2) = own
  (dr, wy) = ou
  (+v, kg) = wy
  (+k, +g) = kg
  (+l0, +l1) = kk
  +h0 = {{Be.left_most(tm, r0, p0, l0) : T.Le(r0, 119n)}}
  +h1 = {{Be.left_most(tm, r1, p1, l1) : T.Le(r1, 119n)}}
  wet_8.at(Li.at_end(b, {sp}), {base}, so, {{==}}, v, k, (%o2 : T.Le(v, Ex.due(m, e, _)); g), {lin('r0 + r1 <= 238', ('r0 <= 119','h0'), ('r1 <= 119','h1'))})

def wet_8({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RESI(vv)}:
  wet_8.go({CA}, f, {sel(X)}, b, low, n, inv, Or.seat_own(8n, done, todo, n, uo, {G_('seat_8', OPEN)}, {{==}}), so, {G_('get_vu', OPEN)}, {G_('get_vk', OPEN)})

def vis_8({CD}, +f: Nat, {SD.replace('+O: On.Bt', 'O: On.Bt')}, +inv: {INVI('1n+f', todo='8n <> todo')}) -> {RESI(VIS(8))}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_8({CA}, f, {sel(X)}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_8({CA}, f, {sel(X)}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3))

MOD = {0:'Ca',1:'Cb',2:'Sl',3:'Sl',4:'Sl',5:'Sl',6:'Sa',7:'Th',8:'Ot',9:'Sl',10:'Sl',11:'Sl'}
lp = HEAD % ('''import ./WeaverPairCookA.bend as Ca
import ./WeaverPairCookB.bend as Cb
import ./WeaverPairOutlet.bend as Ot
import ./WeaverPairSand.bend as Sa
import ./WeaverPairStill.bend as Sl
import ./WeaverPairThorium.bend as Th
''', 'Every visit keeps the invariant of WeaverPairInv.bend, and so does the whole update loop of a tick.')
VI = f'St.visit({arg(ENV)}, i, {work()})'
VIi = lambda k: f'St.visit({arg(ENV)}, {k}, {work()})'
lp += f'''def any_visit(i: Nat, {CD}, +f: Nat, {SD}, +inv: {INVI('1n+f', todo='Con{i, todo}')}) -> {RESI(VI)}:
  match i:
''' + ''.join(f'''    case {k}n:
      {MOD[k]}.vis_{k}({CTXA if k in (2,3,4,5,9,10,11) else CA}, f, {SA}, inv)
''' for k in range(12)) + f'''    case 12n++j:
      Empty.absurd({RESI(VIi('12n+j'))}, Or.in_range(12n+j, 12n, done, todo, Iv.past_of({CTXA}, 1n+f, {SL()}, {S_(todo='Con{12n+j, todo}')}, inv), A.zero_le(j)))

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{{}}:
      True{{}}
    case Con{{x, r}}:
      False{{}}

def todo_of(x: Iv.St) -> +List<Nat>:
  match x:
    case Iv.St{{{SA}}}:
      todo

def End({CTX}, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, Iv.St, x => M.Both({{w == Iv.work_st(x) : G.Work}}, M.Both(M.Yes(empty(todo_of(x))), Iv.Inv_st({CTXA}, f, x)))>>

def onward({CTX}, +f: Nat, +w: G.Work, rs2: {RESI('w')}, k: @+x: Iv.St -> @+h: Iv.Inv_st({CTXA}, f, x) -> End({CTXA}, G.run(f, {P}, t, Iv.work_st(x)))) -> End({CTXA}, G.run(f, {P}, t, w)):
  (+x, eh) = rs2
  (+e_, +h) = eh
  %Equal.sym(G.Work, w, Iv.work_st(x), e_) : End({CTXA}, G.run(f, {P}, t, _))
  k(x, h)

# THE UPDATE LOOP COMES TO ITS END WITH THE INVARIANT.
def loop(ff: Nat, {CD}, xx: Iv.St, +inv: Iv.Inv_st({CTXA}, ff, xx)) -> End({CTXA}, G.run(ff, {P}, t, Iv.work_st(xx))):
  match ff xx:
'''
def stp(todo): return 'Iv.St{' + ', '.join(todo if n == 'todo' else '+' + n for n, _ in ST) + '}'
for z, zz in (('0n', '0n'), ('1n++g', '1n+g')):
    lp += f'''    case {z} {stp('Nil{}')}:
      ({zz}, (Iv.St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
'''
    if z == '0n':
        lp += f'''    case 0n {stp('Con{+i, +rest}')}:
      Empty.absurd(End({CTXA}, G.run(0n, {P}, t, {work(todo='Con{i, rest}')})), M.clash(Iv.fuel_of({CTXA}, 0n, {SL()}, {S_(todo='Con{i, rest}')}, inv)))
'''
lp += f'''    case 1n++g {stp('Con{+i, +rest}')}:
      onward({CTXA}, g, St.visit({arg(ENV)}, i, {work(todo='rest')}), any_visit(i, {CA}, g, {S_(todo='rest')}, inv), x2 => h => loop(g, {CA}, x2, h))
'''
if __name__ == '__main__':
    open('explore/phase/src_bend/WeaverPairOutlet.bend', 'w').write(out)
    open('explore/phase/src_bend/WeaverPairLoop.bend', 'w').write(lp)
