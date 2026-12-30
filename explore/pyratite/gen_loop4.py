# The outlet belt and the mixer of gen_loop.py (run by it).
def sall(**k): return S_(**k)
OUTV = '+rs: ' + PG + ', +r: Nat, +u0: Nat, +u3: Nat'
CASES = ''.join(f'''    case Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}:
      BODY
''' for k in (1, 2, 3))
SIG = 'Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>'
out += f'''# ---- The outlet belt ----

def out_open(b: Li.Pos, +low: U32, +n: Nat, {OUTV}, +so: M.Yes(Li.some(b)), o: Out(On.Bt{{b, low, n}}, rs, r, u0, u3)) -> M.Both({{n == 0n : Nat}}, {SIG}):
  match b:
    case Li.P0{{}}:
      Empty.absurd(M.Both({{n == 0n : Nat}}, {SIG.replace('rs, b,', 'rs, Li.P0{}, ')}), M.clash(so))
{CASES.replace('BODY', 'o')}
# An empty one has its rearmost item at the end.
def Clear(v: Li.Slid) -> Data:
  match v:
    case Li.Slid{{Li.P0{{}}, low, g}}:
      {{low == M.one() : U32}}
    case Li.Slid{{b, low, g}}:
      Unit

def clear_stay(b: Li.Pos, +speed: U32) -> Clear(Li.stay(b, speed)):
  match b:
    case Li.P0{{}}:
      {{==}}
{CASES.replace('BODY', 'Unit{}')}
def clear_pass(b: Li.Pos, +speed: U32) -> Clear(Li.pass(b, speed)):
  match b:
    case Li.P0{{}}:
      {{==}}
    case Li.P1{{p}}:
      {{==}}
    case Li.P2{{p, q}}:
      Unit{{}}
    case Li.P3{{p, q, r}}:
      Unit{{}}

def out_slid(v: Li.Slid, {OUTV}, +w: Nat, +k: Ta.Slid_k(v, rs, w), +c: Clear(v), +g: T.Le(Nat.add(w, u0), Nat.add(r, u3))) -> Out(Se.bt(v), rs, r, u0, u3):
  match v:
    case Li.Slid{{Li.P0{{}}, low, h}}:
      (c, {{==}})
''' + ''.join(f'''    case Li.Slid{{Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, h}}:
      ({{==}}, (w, (k, g)))
''' for k in (1, 2, 3)) + f'''
def and_no(a: Bool) -> {{(a && False{{}}) == False{{}} : Bool}}:
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# A belt with an item needs at least one more visit.
def waits(b: Li.Pos, +low: U32, +so: M.Yes(Li.some(b))) -> M.No(Li.takes(b, low) && Ta.comes(b, False{{}})):
  match b:
    case Li.P0{{}}:
      Empty.absurd(M.No(Li.takes(Li.P0{{}}, low) && True{{}}), M.clash(so))
''' + ''.join(f'''    case Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}:
      and_no(Li.takes(Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low))
''' for k in (1, 2, 3)) + f'''
def one_less(+v: Nat, +u0: Nat, +r: Nat, +h: T.Le(1n, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> T.Le(Nat.add(Nat.sub(v, 1n), u0), Nat.add(r, 0n)):
  +e = {{A.le_of_eq(Nat.add(1n, Nat.sub(v, 1n)), v, A.add_sub_of_le(1n, v, h)) : T.Le(1n+Nat.sub(v, 1n), v)}}
  @lin{{{{ w + u0 <= r + 0 ||| 1 + w <= v :: e ||| v + u0 <= r + 1 :: g ||| w := Nat.sub(v, 1n) }}}}

def sell_off(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: T.Le(r, 79n), +s: Sell(tm, lagS, r, D, lag, 1n+n, V)) -> Sell(tm, Nat.sub(lagS, V), r, D, lag, n, V):
  match tm:
    case M.Nominal{{}}:
      +m = {{A.mul_le_mul_r(r, 79n, D, h) : T.Le(Nat.mul(r, D), Nat.mul(79n, D))}}
      Su.down2(lagS, V, Nat.mul(r, D), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(79n, D))),
        @lin{{{{ lagS + rD <= V + (lag + (nV + 79*D)) ||| lagS + rD <= lag + (V + nV + 79*D) :: s ||| rD := Nat.mul(r, D) ||| nV := Nat.mul(n, V) }}}},
        @lin{{{{ rD <= lag + (nV + 79*D) ||| rD <= 79*D :: m ||| rD := Nat.mul(r, D) ||| nV := Nat.mul(n, V) }}}})
    case M.Float{{}}:
      Unit{{}}

def sold_up(+sum0: Nat, +lagS: Nat, +sold: Nat, +V: Nat, +h: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))) -> T.Le(sum0, Nat.add(Nat.sub(lagS, V), Nat.mul(1n+sold, V))):
  +e = {{Su.up(lagS, V) : T.Le(lagS, Nat.add(Nat.sub(lagS, V), V))}}
  @lin{{{{ sum0 <= w + (V + x) ||| sum0 <= lagS + x :: h ||| lagS <= w + V :: e ||| w := Nat.sub(lagS, V) ||| x := Nat.mul(sold, V) }}}}

def held_left(v: Li.Slid) -> {{In.left(v) == held(Se.bt(v)) : Nat}}:
  match v:
    case Li.Slid{{b, low, g}}:
      {{==}}

'''
X, i, u, cm = 'O', 3, 'u3', 'vu'
OPEN = 'On.Bt{Li.P0{}, low, n}'; NEW = 'On.Bt{Li.P0{}, M.one(), 1n+n}'; oth = 'S, L, C'
INV = inv('1n+f', O=OPEN, todo='3n <> todo'); vv = vis(3, O=OPEN)
gs = '{==}, {==}, o2, {==}, {==}'
NF = '({==} : {Nat.is_eq(1n+n, 60n) == False{} : Bool})'
out += f'''def dry_3.at(cc: Bool, {CD}, +f: Nat, {noX('O')}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(O=NEW, todo='M.swap(todo)', u3='0n')}}}, (Se.sleep_3({arg(ENV)}, a, s, c, p, tn, {oth}, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(vo=f"Or.ord_nap(3n, f, done, todo, {ordargs()}, {ordargs(u3='0n')}, {AW(O=OPEN)}, {AW(O=NEW)}, {NAPS(O=OPEN)}, Or.slept(n), {NAPS(O=NEW)}, Or.slept(1n+n), vo, {gs}, {{==}}, {{==}}, {{==}}, awake_off(n, 1n+n, o1, g), {{==}}, {{==}}, {linnaps('O', NEW, 1, 'slept_most(Nat.is_eq(1n+n, 60n))')}, A.le_trans(Or.slept(1n+n), 1n, 1n+Or.slept(n), slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Or.slept(n))))", vu='({==}, le)')}))
    case False{{}}:
{split('      ')}      (St{{{S_(O=NEW, done='3n <> done', u3='0n')}}}, (Se.idle_3({arg(ENV)}, a, s, c, p, tn, {oth}, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(vo=seq(3, 'O', OPEN, NEW, 'u3', '0n', oX=True).replace('NF', 'g'), vu='({==}, le)')}))

def dry_3.go({CD}, +f: Nat, {noX('O')}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{u3 == 1n : Nat}}), +le: M.Both({{low == M.one() : U32}}, T.Le(n, 60n))) -> {RES(vv)}:
  (+o1, +o2) = own
  (l1, +l2) = le
  dry_3.at(Nat.is_eq(1n+n, 60n), {CA}, f, {sel('O')}, low, n, inv, {{==}}, o1, o2, below(n, 60n, l2, o1))

def seat_of_3({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Seat(Tu.Of{{3n}}, done, todo, Or.awake(nap(O)), u3):
{split()}  seat_3(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def out_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Out(O, rsO, r, u0, u3):
{split()}  vu

def left_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Be.Left(tm, r, p):
{split()}  vk

def dry_3({CD}, +f: Nat, {noX('O')}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_3.go({CA}, f, {sel('O')}, low, n, inv,
    Or.seat_own(3n, done, todo, n, u3, seat_of_3({CTXA}, 1n+f, {S_(O=OPEN, todo='3n <> todo')}, inv), {{==}}),
    out_of({CTXA}, 1n+f, {S_(O=OPEN, todo='3n <> todo')}, inv))

'''
OPEN = 'On.Bt{b, low, n}'; NEW = 'Se.bt(v)'
INV = inv('1n+f', O=OPEN, todo='3n <> todo'); vv = vis(3, O=OPEN)
LN = 'On.lane(3n, 10n, Game.East{})'; W0 = work(O=OPEN); sp = 'On.slow()'
roll = f'G.roll(Li.load(3n, b), n, {sp}, M.one(), {PP}, t, {LN}, {W0})'
OF = f'Li.offer(3n, {PP}, t, {LN}, {W0})'
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
base = f'{CA}, f, {sel("O")}, b, low, n, inv, o1, o2'
SA3 = S_(O=OPEN, todo='3n <> todo')
out += f'''def wet_3.end({CD}, +f: Nat, {noX('O')}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +v: Li.Slid, +sold2: Nat, +lagS2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of(3n, v), {work(O=OPEN, sold='sold2')}}} : G.Moved}},
  +ou: Out(Se.bt(v), rsO, r, u0, 0n), +se: Sell(tm, lagS2, r, D, lag, held(Se.bt(v)), V), +ac: T.Le(sum0, Nat.add(lagS2, Nat.mul(sold2, V)))) -> {RES(vv)}:
{split()}  (St{{{S_(O=NEW, done='3n <> done', u3='0n', sold='sold2', lagS='lagS2')}}}, (Se.rolls_3({arg(ENV)}, a, s, c, p, tn, {oth}, x, y, z, done, todo, sold, b, low, n, v, a, s, c, sold2, h),
    {pack(vo=seq(3, 'O', OPEN, NEW, 'u3', '0n', oX=True).replace('NF', 'slid_nap(v)'), vu='ou', ve='se', vm='ac')}))

def sell_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Sell(tm, lagS, r, D, lag, held(O), V):
{split()}  ve

def acc_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))):
{split()}  vm

def wet_3.at(c1: Bool, {CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +so: M.Yes(Li.some(b)), +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +v: Nat, +k: Ta.K(rsO, b, low, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> {RES(vv)}:
  match c1:
    case False{{}}:
      wet_3.end({base}, Li.stay(b, {sp}), sold, lagS, Li.roll_stay(b, 3n, n, {sp}, {PP}, t, {LN}, {W0}, so, (%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})),
        out_slid(Li.stay(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_on(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, e1), clear_stay(b, {sp}), one_less(v, u0, r, Ta.k_shut(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, waits(b, low, so)), g)),
        (%held_left(Li.stay(b, {sp})) : Sell(tm, lagS, r, D, lag, _, V); %In.stay_left(b, {sp}) : Sell(tm, lagS, r, D, lag, _, V); sell_of({CTXA}, 1n+f, {SA3}, inv)), acc_of({CTXA}, 1n+f, {SA3}, inv))
    case True{{}}:
      wet_3.end({base}, Li.pass(b, {sp}), 1n+sold, Nat.sub(lagS, V), Li.roll_pass(b, 3n, n, {sp}, {PP}, t, {LN}, {W0}, {work(O=OPEN, sold='1n+sold')}, so, Ta.k_two(rsO, {sp}, mO, False{{}}, okO, b, low, v, k), e1, {{==}}),
        out_slid(Li.pass(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_pass(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, e1), clear_pass(b, {sp}), one_less(v, u0, r, Ta.k_shut(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, waits(b, low, so)), g)),
        (%held_left(Li.pass(b, {sp})) : Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V); %In.pass_left(b, {sp}) : Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V);
          sell_off(tm, lagS, r, D, lag, A.pred(Li.count(b)), V, Be.left_most(tm, r, p, left_of({CTXA}, 1n+f, {SA3}, inv)), (%In.full_count(b, so) : Sell(tm, lagS, r, D, lag, _, V); sell_of({CTXA}, 1n+f, {SA3}, inv)))),
        sold_up(sum0, lagS, sold, V, acc_of({CTXA}, 1n+f, {SA3}, inv)))

def wet_3.go2({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +so: M.Yes(Li.some(b)), sg: {SIG.replace('rs,', 'rsO,')}) -> {RES(vv)}:
  (+v, kg) = sg
  (+k, +g) = kg
  wet_3.at(Li.at_end(b, {sp}), {base}, so, {{==}}, v, k, (%o2 : T.Le(Nat.add(v, u0), Nat.add(r, _)); g))

def wet_3.go({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{u3 == 1n : Nat}}), +so: M.Yes(Li.some(b)), op: M.Both({{n == 0n : Nat}}, {SIG.replace('rs,', 'rsO,')})) -> {RES(vv)}:
  (+o1, +o2) = own
  (z0, sg) = op
  wet_3.go2({base}, so, sg)

def wet_3({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_3.go({CA}, f, {sel('O')}, b, low, n, inv, Or.seat_own(3n, done, todo, n, u3, seat_of_3({CTXA}, 1n+f, {SA3}, inv), {{==}}), so,
    out_open(b, low, n, rsO, r, u0, u3, so, out_of({CTXA}, 1n+f, {SA3}, inv)))

def vis_3({CD}, +f: Nat, {SD.replace('+O: On.Bt', 'O: On.Bt')}, +inv: {inv('1n+f', todo='3n <> todo')}) -> {RES(vis(3))}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_3({CA}, f, {sel('O')}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_3({CA}, f, {sel('O')}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
exec(open(f'{HERE}/gen_loop5.py').read()) if os.path.exists(f'{HERE}/gen_loop5.py') else None
