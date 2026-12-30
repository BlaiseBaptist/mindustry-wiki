# The belts and the mixer of gen_loop.py (run by it).
ORDT = 'Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)'
ORDD = '+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: ' + ORDT
out += '# ---- What the order says ----\n\n'
prev = 'h'
for j, (i, u, v) in enumerate(((0,'u0','1n'),(1,'u1','v1'),(3,'u3','v3'),(5,'u5','v5'),(6,'u6','v6'))):
    body, pv = '', 'h'
    for k in range(j + 1): body += f'  (h{k}, r{k}) = {pv}\n'; pv = f'r{k}'
    out += f'def seat_{i}({ORDD}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {v}, {u}):\n{body}  h{j}\n\n'
out += f'''def seat_most(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, +n: Nat, h: Or.Seat(k, done, todo, v, u), +g: T.Le(v, n)) -> T.Le(u, n):
  (+h1, +h2) = h
  %h2 : T.Le(_, n)
  +e = {{A.le_of_eq(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v, h1) : T.Le(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v)}}
  @lin{{{{ b <= n ||| a + b <= v :: e ||| v <= n :: g ||| a := Tu.tally(done, k) ||| b := Tu.tally(todo, k) }}}}

def below(n: Nat, m: Nat, +h: T.Le(n, m), +e: {{Nat.is_eq(n, m) == False{{}} : Bool}}) -> T.Le(1n+n, m):
  match n m:
    case 0n 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(e))
    case 0n 1n+k:
      A.zero_le(k)
    case 1n+j 0n:
      h
    case 1n+j 1n+k:
      below(j, k, h, e)

def awake_as(+n: Nat, +m: Nat, +c: Bool, +h: {{Nat.is_eq(n, 60n) == c : Bool}}, +g: {{Nat.is_eq(m, 60n) == c : Bool}}) -> {{Or.awake(n) == Or.awake(m) : Nat}}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), c, h) : {{M.ones(Bool.not(_)) == Or.awake(m) : Nat}}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), c, g) : {{M.ones(Bool.not(c)) == M.ones(Bool.not(_)) : Nat}}
  {{==}}

def awake_off(+n: Nat, +m: Nat, +h: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +g: {{Nat.is_eq(m, 60n) == True{{}} : Bool}}) -> {{Or.awake(n) == 1n+Or.awake(m) : Nat}}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), False{{}}, h) : {{M.ones(Bool.not(_)) == 1n+Or.awake(m) : Nat}}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), True{{}}, g) : {{1n == 1n+M.ones(Bool.not(_)) : Nat}}
  {{==}}

def dry_le(+rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, Li.P0{{}}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  (lo, le) = dr
  le

def dry_zero(b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +d: In.Dry(b, low, n)) -> {{n == 0n : Nat}}:
  match b:
    case Li.P0{{}}:
      Empty.absurd({{n == 0n : Nat}}, M.clash(so))
    case Li.P1{{p}}:
      d
    case Li.P2{{p, q}}:
      d
    case Li.P3{{p, q, r}}:
      d

def slid_b(v: Li.Slid, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, R, lag, a, u)) -> In_b(Se.bt(v), rs, N, q, C, E, R, lag, a, u):
  match v:
    case Li.Slid{{b, low, g}}:
      i

def slid_nap(v: Li.Slid) -> {{Nat.is_eq(nap(Se.bt(v)), 60n) == False{{}} : Bool}}:
  match v:
    case Li.Slid{{b, low, g}}:
      {{==}}

def late_most(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +w: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), +h: T.Le(u0, 1n)) -> T.Le(lag, Nat.add(top, N)):
  +m = {{A.mul_le_mul_r(u0, 1n, N, h) : T.Le(Nat.mul(u0, N), Nat.mul(1n, N))}}
  @lin{{{{ lag <= top + N ||| lag <= top + x :: w ||| x <= N + 0 :: m ||| x := Nat.mul(u0, N) }}}}

def not_ten(a: Nat, m: Nat, h: M.No(Nat.is_lt(a, m))) -> T.Le(m, a):
  match a m:
    case +a 0n:
      A.zero_le(a)
    case 0n 1n+k:
      Empty.absurd(T.Le(1n+k, 0n), A.true_false(h))
    case 1n+b 1n+k:
      not_ten(b, k, h)

def coal_all(+room: Bool, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {{Nat.is_lt(c, 10n) == room : Bool}}) ->
    {{Li.offer(2n, On.parts(late, gain, full, near), t, On.lane(6n, 2n, Game.South{{}}), On.work(On.Mx{{a, s, c, p, tn}}, S, O, L, C, x, y, z, done, todo, sold)) == On.gave(room, On.work(On.Mx{{a, s, 1n+c, p, tn}}, S, O, L, C, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}}:
  match L:
    case On.Bt{{+lb, +ll, +ln}}:
      On.offer_coal.at(room, a, s, c, p, tn, S, O, lb, ll, ln, C, x, y, z, late, gain, full, near, t, done, todo, sold, e)

'''
FA = arg(FACT); CD = f'{CTX}, {dec(FACT)}'; CA = f'{CTXA}, {FA}'
SLP = lambda **k: f"Or.slept(nap({k.get('O','O')}))"
def linnaps(X, new, le, fact):   # le: 1 for sleep, 0 else
    names = 'SOLCxyz'
    at = ' ||| '.join(f"o{n} := Or.slept({'nap(%s)' % OPEN if n == X else 'nap(%s)' % n if n in 'SOLC' else n})" for n in names)
    su = lambda k: 'o%s + (o%s + (o%s + (o%s + (o%s + (o%s + o%s)))))' % tuple('Z' if n == X and k else n for n in names)
    return '@lin{{ ' + su(1) + ' <= ' + ('1 + (' + su(0) + ')' if le else su(0)) + f' ||| oZ <= {le} :: {fact} ||| {at} ||| oZ := Or.slept(nap({new})) }}}}'
BELTS = [('S',1,'u1','s','vs','rsS','mS','okS','q','C1','E1','fE1','f5S','f4S','iS','jS',1,'On.slow()',0,'East','On.offer_sand.at','S','In.'),
         ('L',5,'u5','a','vl','rsI','mI','okI','q','C1','E0','fE0','f5I','f4I','iI','jI',0,'On.quick()',2,'East','On.offer_lead.at','L','In.'),
         ('C',6,'u6','c','vc','rsI','mI','okI','qc','C2','E2','fE2','f5C','f4C','iI','jI',2,'On.quick()',2,'South','coal_all','C','In.')]
def noX(X): return dec(ST, (X,))
for X,i,u,st,cm,rs,m,ok,q,Cc,E,fE,f5,f4,iX,jX,it,sp,fr,ro,of,_,_ in BELTS:
    # -- empty
    OPEN = 'On.Bt{Li.P0{}, low, n}'; NEW = 'On.Bt{Li.P0{}, M.one(), 1n+n}'
    oth = ', '.join(k for k in 'SOLC' if k != X)
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'})
    vv = vis(i, **{X: OPEN})
    inn = f'In.in_nap({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, 0n, low, n, 1n+n, {fE}, (%o2 : In.In({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, _, Li.P0{{}}, low, n); {cm}), {iX}, {jX}, le)'
    gs = ', '.join('o2' if n == u else '{==}' for n in ('u0','u1','u3','u5','u6'))
    vj = {'S': 1, 'O': 3, 'L': 5, 'C': 6}
    es = ', '.join('awake_off(n, 1n+n, o1, g)' if vj[n] == i else '{==}' for n in 'SOLC')
    awX = f'Or.awake(nap({OPEN}))'
    out += f'''# ---- Block {i} ----

def dry_{i}.at(cc: Bool, {CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'todo': 'M.swap(todo)', u: '0n'})}}}, (Se.sleep_{i}({arg(ENV)}, a, s, c, p, tn, {oth}, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': f"Or.ord_nap({i}n, f, done, todo, {ordargs()}, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN})}, {AW(**{X: NEW})}, {NAPS(**{X: OPEN})}, Or.slept(nap(O)), {NAPS(**{X: NEW})}, Or.slept(nap(O)), vo, {gs}, {{==}}, {{==}}, {es}, {linnaps(X, NEW, 1, 'slept_most(Nat.is_eq(1n+n, 60n))')}, A.le_succ(Or.slept(nap(O))))", cm: inn})}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n'})}}}, (Se.idle_{i}({arg(ENV)}, a, s, c, p, tn, {oth}, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': f"(%awake_as(n, 1n+n, False{{}}, o1, g) : Or.Ord(f, {i}n <> done, todo, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN}).replace(awX, '_')}, {NAPS(**{X: NEW})}, Or.slept(nap(O))); ord_less(f, {i}n <> done, todo, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, Or.slept(nap(O)), {NAPS(**{X: NEW})}, Or.slept(nap(O)), Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, Or.slept(nap(O)), vo, {gs}, {{==}}), {linnaps(X, NEW, 0, 'ones_of(Nat.is_eq(1n+n, 60n), False{}, g, 0n, {==})')}, A.le_refl(Or.slept(nap(O)))))", cm: inn})}))

def dry_{i}.go({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +le: T.Le(n, 60n)) -> {RES(vv)}:
  (+o1, +o2) = own
  dry_{i}.at(Nat.is_eq(1n+n, 60n), {CA}, f, {arg([z for z in ST if z[0] != X])}, low, n, inv, {{==}}, o1, o2, below(n, 60n, le, o1))

def seat_of_{i}({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, Or.awake(nap({X})), {u}):
{split()}  seat_{i}(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def in_of_{i}({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> In_b({X}, {rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, {u}):
{split()}  {cm}

def dry_{i}({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_{i}.go({CA}, f, {arg([z for z in ST if z[0] != X])}, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv), {{==}}),
    dry_le({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, {u}, low, n, in_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv)))

'''
exec(open(f'{HERE}/gen_loop3.py').read()) if os.path.exists(f'{HERE}/gen_loop3.py') else None
