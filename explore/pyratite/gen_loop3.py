# Belts with items, the outlet belt and the mixer of gen_loop.py (run by it).
PP = 'Se.parts(tm, late, codes)'
def sel(X): return arg([z for z in ST if z[0] != X])
def seq(i, X, OPEN, NEW, u, u2, vo='vo', oX=False):
    # The order after a visit that leaves block i awake; NEW's nap fact is slid_nap(v).
    awX = f'Or.awake(nap({OPEN}))'
    gs = ', '.join('o2' if n == u else '{==}' for n in ('u0','u1','u3','u5','u6'))
    o_, o2_ = ('Or.slept(nap(O))',) * 2 if not oX else (f'Or.slept(nap({OPEN}))', f'Or.slept(nap({NEW}))')
    last = 'A.le_refl(Or.slept(nap(O)))' if not oX else f'A.le_trans({o2_}, 0n, {o_}, ones_of(Nat.is_eq(nap({NEW}), 60n), False{{}}, NF, 0n, {{==}}), A.zero_le({o_}))'
    s = f"(%awake_as(n, nap({NEW}), False{{}}, o1, NF) : Or.Ord(f, {i}n <> done, todo, {ordargs(**{u: u2})}, {AW(**{X: OPEN}).replace(awX, '_')}, {NAPS(**{X: NEW})}, {o2_}); ord_less(f, {i}n <> done, todo, {ordargs(**{u: u2})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, {NAPS(**{X: NEW})}, {o2_}, Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs(**{u: u2})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, {vo}, {gs}, {{==}}), {linnaps(X, NEW, 0, f'ones_of(Nat.is_eq(nap({NEW}), 60n), False{{}}, NF, 0n, {{==}})')}, {last}))"
    return s
out += f'''def behind({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> T.Le(lag, Nat.add(top, N)):
{split()}  late_most(u0, N, lag, top, vw, seat_most(Tu.Of{{0n}}, done, todo, 1n, u0, 1n, seat_0(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo), {{==}}))

def in_dry(+rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)) -> In.Dry(b, low, n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  dr

'''
for X,i,u,st,cm,rs,m,ok,q,Cc,E,fE,f5,f4,iX,jX,it,sp,fr,ro,of,_,_ in BELTS:
    OPEN = 'On.Bt{b, low, n}'; NEW = 'Se.bt(v)'
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN})
    oth = ', '.join(k for k in 'SOLC' if k != X)
    LN = f'On.lane({i}n, {fr}n, Game.{ro}{{}})'; W0 = work(**{X: OPEN})
    roll = f'G.roll(Li.load({it}n, b), n, {sp}, M.one(), {PP}, t, {LN}, {W0})'
    INT = lambda uu: f'In.In({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, {uu}, b, low, n)'
    m2 = ', '.join('st2' if k == st else k for k in 'asc')
    BLN = '+b: Li.Pos, +low: U32, +n: Nat'
    OF = f'Li.offer({it}n, {PP}, t, {LN}, {W0})'
    ofa = f"{of}(ROOM, a, s, c, p, tn, {', '.join(OPEN if k == X else k for k in 'SOLC')}, x, y, z, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)"
    inargs = f'{rs}, {sp}, {m}, {ok}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, 0n, b, low, n'
    base = f'{CA}, f, {sel(X)}, b, low, n, inv, o1, o2'
    nostay = lambda: f'Li.roll_stay(b, {it}n, n, {sp}, {PP}, t, {LN}, {W0}, so, HH)'
    out += f'''def wet_{i}.end({CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +v: Li.Slid, +st2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({it}n, v), {work(**{X: OPEN, st: 'st2'})}}} : G.Moved}},
  +i2: In.In_s(v, {rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, st2, 0n)) -> {RES(vv)}:
{split()}  (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n', st: 'st2'})}}}, (Se.rolls_{i}({arg(ENV)}, a, s, c, p, tn, {oth}, x, y, z, done, todo, sold, b, low, n, v, {m2}, sold, h),
    {pack(**{'vo': seq(i, X, OPEN, NEW, u, '0n').replace('NF', 'slid_nap(v)'), cm: f'slid_b(v, {rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, st2, 0n, i2)'})}))

def wet_{i}.at(c1: Bool, c2: Bool, {CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +so: M.Yes(Li.some(b)), +ii: {INT('1n')}, +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +e2: {{Nat.is_lt({st}, 10n) == c2 : Bool}}, +tt: T.Le(lag, Nat.add(top, N))) -> {RES(vv)}:
  match c1 c2:
    case False{{}} c2:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay().replace('HH', f'(%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})')},
        In.in_on({inargs}, {fE}, ii, e1))
    case True{{}} False{{}}:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay().replace('HH', f'(%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {ofa.replace("ROOM", "False{}")}) : M.Yes(Bool.not(Li.at_end(b, {sp})) || Bool.not(Li.is_given(_))); or_right(Bool.not(Li.at_end(b, {sp})), True{{}}, {{==}}))')},
        In.in_held({inargs}, ii, so, not_ten({st}, 10n, e2), top, tt, {f5}, {f4}))
    case True{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), 1n+{st}, Li.roll_pass(b, {it}n, n, {sp}, {PP}, t, {LN}, {W0}, {work(**{X: OPEN, st: '1n+' + st})}, so, two_of({rs}, {sp}, {m}, True{{}}, {ok}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, 1n, b, low, n, ii), e1, {ofa.replace('ROOM', 'True{}')}),
        In.in_pass({inargs}, {fE}, ii, so, e1))

def wet_{i}.go({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +so: M.Yes(Li.some(b)), +ii: {INT(u)}) -> {RES(vv)}:
  (+o1, +o2) = own
  wet_{i}.at(Li.at_end(b, {sp}), Nat.is_lt({st}, 10n), {base}, so, (%o2 : {INT('_')}; ii), {{==}}, {{==}}, behind({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv))

def wet_{i}({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_{i}.go({CA}, f, {sel(X)}, b, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv), {{==}}), so, in_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv))

def vis_{i}({CD}, +f: Nat, {SD.replace('+' + X + ': On.Bt', X + ': On.Bt')}, +inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  match {X}:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{i}({CA}, f, {sel(X)}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_{i}({CA}, f, {sel(X)}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
out = out.replace('def behind(', f'''def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      h

def two_of(+rs: {PG}, +speed: U32, +m: Nat, +jam: Bool, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, m, jam)), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)) -> M.No(U32.is_le(M.one(), Li.second(b, speed))):
  (+w, r) = i
  (k, r2) = r
  Ta.k_two(rs, speed, m, jam, ok, b, low, w, k)

def behind(''', 1)
exec(open(f'{HERE}/gen_loop4.py').read()) if os.path.exists(f'{HERE}/gen_loop4.py') else None
