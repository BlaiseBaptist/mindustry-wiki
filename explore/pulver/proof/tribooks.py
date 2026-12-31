"""Writes triBooks.src, the sums of PulvPool for the three pulverizers of PulvTri one by one: python3 tribooks.py > triBooks.src"""
from itertools import product
B2 = ('True{}', 'False{}')
o = '''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvPool.bend as Po
import ./PulvSums.bend as S
import ./Timing.bend as T

# The sums of PulvPool with the scrap and the crafts of each of the three pulverizers, and
# what each turn in the print of PulvTri does to them. No machine here. Written by
# explore/pulver/proof/tribooks.py and pre.py.
#
# a0 to a2: scrap in the pulverizers. w0 to w2: ticks in which their crafts surely don't end.
# n: scrap on the belt. l: at the inlet. base: work asked for so far, got: ticks of work done.

def sum3(a: Nat, b: Nat, c: Nat) -> Nat:
  Nat.add(a, Nat.add(b, c))

# The first two get their scrap from the sorter, the third from the unloader.
def modes(b0: Bool, b1: Bool, b2: Bool) -> Po.Mode:
  match b0 b1 b2:
    case True{} b1 b2:
      Po.Open{}
    case False{} True{} b2:
      Po.Open{}
    case False{} False{} True{}:
      Po.Shut{}
    case False{} False{} False{}:
      Po.Full{}

def mode(+a0: Nat, +a1: Nat, +a2: Nat) -> Po.Mode:
  modes(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n))

#= As = +a0: Nat, +a1: Nat, +a2: Nat
#= as = a0, a1, a2
#= Ws = +w0: Nat, +w1: Nat, +w2: Nat
#= ws = w0, w1, w2
def rest($As, $Ws) -> Nat:
  Nat.add(Nat.mul(40n, sum3($as)), sum3($ws))

#= Kin = +k: Nat, +g: Nat, +l: Nat, +base: Nat
#= kin = k, g, l, base
#= Var = +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat
#= var = d, n, e, v, f, h
def Books($Kin, $As, $Ws, $Var, +u: Nat, +got: Nat) -> Data:
  M.Both(Po.Pool(k, g, Nat.add(n, l), mode($as), rest($as, $ws), d, e, v, u, f, h), S.Done(k, base, got, d))

# In the very first tick nothing works yet, but then there is only this tick's work to do.
def Cold(warm: Bool, +k: Nat, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      @le{d <= 3k}

def Lim(+a: Nat, +w: Nat) -> Data:
  M.Both(@le{a <= 10}, @le{w <= 39})

def not_lt(+a: Nat, +e: {Nat.is_lt(a, 10n) == False{} : Bool}) -> @le{10 <= a}:
  A.le_of_lt_false(a, 10n, e)

# ---- What a print full of scrap has ----

def forty(+c: Nat, +a: Nat, +h: T.Le(c, a)) -> T.Le(Nat.mul(40n, c), Nat.mul(40n, a)):
  A.mul_le_mul_l(40n, c, a, h)

#: sa = sum3(a0, a1, a2)
#: sw = sum3(w0, w1, w2)
def brim(b0: Bool, b1: Bool, b2: Bool, $As, $Ws, +e0: {Nat.is_lt(a0, 10n) == b0 : Bool}, +e1: {Nat.is_lt(a1, 10n) == b1 : Bool}, +e2: {Nat.is_lt(a2, 10n) == b2 : Bool}) -> Po.Brim(modes(b0, b1, b2), rest($as, $ws)):
  match b0 b1 b2:
    case True{} b1 b2:
      Unit{}
    case False{} True{} b2:
      Unit{}
    case False{} False{} True{}:
      Unit{}
    case False{} False{} False{}:
      @lin{1200 <= 40(a0 + (a1 + a2)) + (w0 + (w1 + w2)) | 400 <= 40a0 : forty(10n, a0, not_lt(a0, e0)) | 400 <= 40a1 : forty(10n, a1, not_lt(a1, e1)) | 400 <= 40a2 : forty(10n, a2, not_lt(a2, e2))}

def brims($As, $Ws) -> Po.Brim(mode($as), rest($as, $ws)):
  brim(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), $as, $ws, {==}, {==}, {==})

# ---- A pulverizer's turn ----

# With less scrap it still has less than ten.
def Keeps(b: Bool, c: Bool) -> Data:
  match b c:
    case True{} False{}:
      M.Yes(False{})
    case b c:
      Unit

def keeps(b: Bool, c: Bool, +a: Nat, +x: Nat, +le: T.Le(x, a), +e: {Nat.is_lt(a, 10n) == b : Bool}, +i: {Nat.is_lt(x, 10n) == c : Bool}) -> Keeps(b, c):
  match b c:
    case True{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(A.le_trans(10n, x, 9n, not_lt(x, i), A.le_trans(x, a, 9n, le, A.succ_le_of_lt(a, 10n, e)))))
    case True{} True{}:
      Unit{}
    case False{} True{}:
      Unit{}
    case False{} False{}:
      Unit{}

# Its first tick of work off what is behind.
#= Rs3 = +u: Nat, +got: Nat
def Turn(+warm: Bool, $Kin, $As, $Ws, $Var, +u: Nat, +got: Nat) -> Type:
  &c:Nat -> M.Both(Books($kin, $as, $ws, c, n, e, v, f, h, u, got), Cold(warm, k, c))

def warm_cold(warm: Bool, +k: Nat, +d: Nat, +on: M.Yes(warm)) -> Cold(warm, k, d):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      Empty.absurd(Cold(False{}, k, d), M.clash(on))

def worked(+warm: Bool, $Kin, $As, $Ws, $Var, +u: Nat, +got: Nat, +on: M.Yes(warm), +dn: S.Done(k, base, got, d), x: Po.Worked(k, g, Nat.add(n, l), mode($as), rest($as, $ws), d, e, v, u, f, h)) -> Turn(warm, $kin, $as, $ws, $var, u, 1n+got):
  (+c, both) = x
  (+le, pool) = both
  (c, ((pool, S.done_work(k, base, got, d, c, le, dn)), warm_cold(warm, k, c, on)))

#= Low = +g40: @le{g <= 40k}, +f1: T.Le(f, 1n)
#= low = g40, f1
def behind(warm: Bool, $Kin, $As, $Ws, $Var, +u: Nat, +got: Nat, $Low, few: @le{40sa + sw <= 917} | M.No(warm), +cold: Cold(warm, k, d), +h0: Books($kin, $as, $ws, $var, u, got)) -> @le{d <= 1000k}:
  match warm few:
    case False{} few:
      @lin{d <= 1000k | d <= 3k : cold}
    case True{} Inl{few}:
      (pool, dn) = h0
      Po.low(k, g, Nat.add(n, l), mode($as), rest($as, $ws), d, e, v, u, f, h, few, g40, f1, brims($as, $ws), pool)
    case True{} Inr{no}:
      Empty.absurd(@le{d <= 1000k}, A.true_false(no))

'''
for m in range(3):
    # eases
    bs = [f'b{i}' for i in range(3)]
    new = bs[:]; new[m] = 'c'
    o += f'def eases{m}(b0: Bool, b1: Bool, b2: Bool, c: Bool, +kp: Keeps(b{m}, c)) -> Po.Eases(modes(b0, b1, b2), modes({", ".join(new)})):\n  match b0 b1 b2 c:\n'
    for b in product(B2, repeat=4):
        o += f'    case {" ".join(b)}:\n'
        if b[m] == B2[0] and b[3] == B2[1]:
            nb = list(b[:3]); nb[m] = b[3]
            o += f'      Empty.absurd(Po.Eases(modes({", ".join(b[:3])}), modes({", ".join(nb)})), M.clash(kp))\n'
        else:
            o += '      Unit{}\n'
    up = ['x', 'y', 'z']
    s = up[:]; s[m] = f'1n+{up[m]}'
    o += f'\ndef up{m}(+x: Nat, +y: Nat, +z: Nat) -> {{1n+sum3(x, y, z) == sum3({", ".join(s)}) : Nat}}:\n'
    t = lambda q: f'{q[0]} + ({q[1]} + {q[2]})'
    q = up[:]; q[m] = f'(1 + {up[m]})'
    o += '  {==}\n\n' if m == 0 else f'  A.le_antisym(1n+sum3(x, y, z), sum3({", ".join(s)}), @lin{{1 + ({t(up)}) <= {t(q)}}}, @lin{{{t(q)} <= 1 + ({t(up)})}})\n\n'
    A_ = ['a0', 'a1', 'a2']; W_ = ['w0', 'w1', 'w2']; U = ['u0', 'u1', 'u2']; H = ['h0', 'h1', 'h2']
    p = lambda xs, v: ', '.join(v if i == m else x for i, x in enumerate(xs))
    oth = [i for i in range(3) if i != m]
    OTH = ', '.join(f'+a{i}: Nat, +w{i}: Nat, +u{i}: Nat, +g{i}: Nat' for i in oth)
    oth_ = ', '.join(f'a{i}, w{i}, u{i}, g{i}' for i in oth)
    G_ = ['g0', 'g1', 'g2']
    BK = lambda a, w, u, y: f'Books($kin, {p(A_, a)}, {p(W_, w)}, $var, sum3({p(U, u)}), sum3({p(G_, y)}))'
    TN = lambda a, w, y: f'Turn(warm, $kin, {p(A_, a)}, {p(W_, w)}, $var, sum3({p(U, "0n")}), sum3({p(G_, y)}))'
    LIMS = ', '.join(f'+lm{i}: Lim(a{i}, w{i})' for i in oth)
    lims = ', '.join(f'lm{i}' for i in oth)
    s3 = lambda q: f'{q[0]} + ({q[1]} + {q[2]})'
    lst = lambda xs, v: [v if i == m else x for i, x in enumerate(xs)]
    i, j = oth
    o += f'''def few{m}(warm: Bool, +a: Nat, +w: Nat, +a{i}: Nat, +w{i}: Nat, +a{j}: Nat, +w{j}: Nat, +w39: @le{{w <= 39}}, +lm{i}: Lim(a{i}, w{i}), +lm{j}: Lim(a{j}, w{j}), +rested: Co.Rested(warm, a)) -> T.Le(rest({p(A_, "a")}, {p(W_, "w")}), 917n) | M.No(warm):
  match warm:
    case True{{}}:
      Inl{{(%Equal.sym(Nat, a, 0n, rested) : T.Le(rest({p(A_, "_")}, {p(W_, "w")}), 917n); few{m}.at(w, a{i}, w{i}, a{j}, w{j}, w39, lm{i}, lm{j}))}}
    case False{{}}:
      Inr{{{{==}}}}

def mill_turn{m}(y: Nat, +mk: Nat, +warm: Bool, $Kin, $Var, {OTH}, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, $Low, +w39: @le{{w <= 39}}, {LIMS}, +us: T.Le(sum3({p(U, "1n")}), 3n), +cold: Cold(warm, k, d), did: Co.Did(y, mk, warm, a, w, b, x), +h0: {BK("a", "w", "1n", "had")}) -> {TN("b", "x", "Nat.add(y, had)")}:
  match y:
    case 0n:
      (+ea, (+ew, rested)) = did
      %Equal.sym(Nat, b, a, ea) : {TN("_", "x", "had")}
      %Equal.sym(Nat, x, w, ew) : {TN("a", "_", "had")}
      waits{m}(warm, $kin, $var, {oth_}, a, w, had, behind(warm, $kin, {p(A_, "a")}, {p(W_, "w")}, $var, sum3({p(U, "1n")}), sum3({p(G_, "had")}), $low, few{m}(warm, a, w, a{i}, w{i}, a{j}, w{j}, w39, {lims}, rested), cold, h0), cold, h0)
    case 1n:
      (+on, (+step, (full, (+le, more)))) = did
      works{m}(warm, $kin, $var, {oth_}, a, w, had, b, x, on, step, le, us, h0)
    case 2n+c:
      Empty.absurd({TN("b", "x", "Nat.add(2n+c, had)")}, M.clash(did))

@@
def works{m}(+warm: Bool, $Kin, $Var, {OTH}, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, +on: M.Yes(warm), +step: @le{{40a + w <= (40b + x) + 1}}, +le: @le{{b <= a}}, +us: T.Le(sum3({p(U, "1n")}), 3n), h0: {BK("a", "w", "1n", "had")}) -> {TN("b", "x", "1n+had")}:
  (pool, +dn) = h0
  %up{m}({p(G_, "had")}) : Turn(warm, $kin, {p(A_, "b")}, {p(W_, "x")}, $var, sum3({p(U, "0n")}), _)
  worked(warm, $kin, {p(A_, "b")}, {p(W_, "x")}, $var, sum3({p(U, "0n")}), sum3({p(G_, "had")}), on, dn,
    Po.works(k, g, Nat.add(n, l), mode({p(A_, "a")}), mode({p(A_, "b")}), rest({p(A_, "a")}, {p(W_, "w")}), rest({p(A_, "b")}, {p(W_, "x")}), d, e, v, sum3({p(U, "0n")}), f, h,
      @lin{{40({s3(lst(A_, "a"))}) + ({s3(lst(W_, "w"))}) <= (40({s3(lst(A_, "b"))}) + ({s3(lst(W_, "x"))})) + 1 | 40a + w <= (40b + x) + 1 : step}},
      eases{m}(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), Nat.is_lt(b, 10n), keeps(Nat.is_lt(a, 10n), Nat.is_lt(b, 10n), a, b, le, {{==}}, {{==}})), brims({p(A_, "a")}, {p(W_, "w")}),
      (%Equal.sym(Nat, 1n+sum3({p(U, "0n")}), sum3({p(U, "1n")}), up{m}({p(U, "0n")})) : T.Le(_, 3n); us), (%Equal.sym(Nat, 1n+sum3({p(U, "0n")}), sum3({p(U, "1n")}), up{m}({p(U, "0n")})) : Po.Pool(k, g, Nat.add(n, l), mode({p(A_, "a")}), rest({p(A_, "a")}, {p(W_, "w")}), d, e, v, _, f, h); pool)))

'''.replace(f'eases{m}(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n)', f'eases{m}(' + ', '.join(f'Nat.is_lt({x}, 10n)' for x in lst(A_, 'a')))
    waits = f'''def waits{m}(+warm: Bool, $Kin, $Var, {OTH}, +a: Nat, +w: Nat, +had: Nat, +less: @le{{d <= 1000k}}, +cold: Cold(warm, k, d), h0: {BK("a", "w", "1n", "had")}) -> {TN("a", "w", "had")}:
  (pool, dn) = h0
  (d, ((Po.waits(k, g, Nat.add(n, l), mode({p(A_, "a")}), rest({p(A_, "a")}, {p(W_, "w")}), d, e, v, sum3({p(U, "0n")}), f, h, less, (%Equal.sym(Nat, 1n+sum3({p(U, "0n")}), sum3({p(U, "1n")}), up{m}({p(U, "0n")})) : Po.Pool(k, g, Nat.add(n, l), mode({p(A_, "a")}), rest({p(A_, "a")}, {p(W_, "w")}), d, e, v, _, f, h); pool)), dn), cold))

'''
    fewat = f'''def few{m}.at(+w: Nat, +a{i}: Nat, +w{i}: Nat, +a{j}: Nat, +w{j}: Nat, +w39: @le{{w <= 39}}, lm{i}: Lim(a{i}, w{i}), lm{j}: Lim(a{j}, w{j})) -> T.Le(rest({p(A_, "0n")}, {p(W_, "w")}), 917n):
  (+x1, +x2) = lm{i}
  (+y1, +y2) = lm{j}
  @lin{{40({s3(lst(A_, "0"))}) + ({s3(lst(W_, "w"))}) <= 917 | w <= 39 : w39 | 40a{i} <= 400 : forty(a{i}, 10n, x1) | w{i} <= 39 : x2 | 40a{j} <= 400 : forty(a{j}, 10n, y1) | w{j} <= 39 : y2}}

'''
    wk = o.index('@@')
    works = o[wk + 3:]
    o = o[:wk]
    k0 = o.rindex(f'def few{m}(')
    o = o[:k0] + fewat + o[k0:]
    k1 = o.rindex(f'def mill_turn{m}(')
    o = o[:k1] + waits + works + o[k1:]
o += '''# ---- The belt's turn ----

#= All = $Kin, $As, $Ws, $Var, +u: Nat, +got: Nat
#= Pol = k, g, Nat.add(n, l), mode($as), rest($as, $ws), d
# Its first scrap comes closer.
def slides($Kin, $As, $Ws, +d: Nat, +n: Nat, +i: Nat, +v: Nat, +h: Nat, +u: Nat, +got: Nat, +some: T.Le(1n, i), h0: Books($kin, $as, $ws, d, n, 1n+i, v, 1n, h, u, got)) -> Books($kin, $as, $ws, d, n, i, v, 0n, h, u, got):
  (pool, dn) = h0
  (Po.slide($Pol, i, v, u, h, some, pool), dn)

# The belt is empty, and so is the inlet then.
def dries($Kin, $As, $Ws, $Var, +u: Nat, +got: Nat, +n0: {n == 0n : Nat}, +l0: {l == 0n : Nat}, h0: Books($kin, $as, $ws, $var, u, got)) -> Books($kin, $as, $ws, d, n, e, v, 0n, h, u, got):
  (pool, dn) = h0
  +z = {(%Equal.sym(Nat, n, 0n, n0) : {Nat.add(_, l) == 0n : Nat}; l0) : {Nat.add(n, l) == 0n : Nat}}
  ((%Equal.sym(Nat, Nat.add(n, l), 0n, z) : Po.Pool(k, g, _, mode($as), rest($as, $ws), d, e, v, u, 0n, h);
    Po.dry(k, g, mode($as), rest($as, $ws), d, e, v, u, f, h, (%z : Po.Pool(k, g, _, mode($as), rest($as, $ws), d, e, v, u, f, h); pool))), dn)

def closed_at(b2: Bool) -> Po.Closed(modes(False{}, False{}, b2)):
  match b2:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def closed($As, +e0: M.No(Nat.is_lt(a0, 10n)), +e1: M.No(Nat.is_lt(a1, 10n))) -> Po.Closed(mode($as)):
  %Equal.sym(Bool, Nat.is_lt(a0, 10n), False{}, e0) : Po.Closed(modes(_, Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n)))
  %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : Po.Closed(modes(False{}, _, Nat.is_lt(a2, 10n)))
  closed_at(Nat.is_lt(a2, 10n))

# The first two are full, so it stays.
def refused($Kin, $As, $Ws, $Var, +u: Nat, +got: Nat, +e0: M.No(Nat.is_lt(a0, 10n)), +e1: M.No(Nat.is_lt(a1, 10n)), +h1: T.Le(h, 1n), h0: Books($kin, $as, $ws, $var, u, got)) -> Books($kin, $as, $ws, d, n, 1n, v, 0n, h, u, got):
  (pool, dn) = h0
  (Po.stuck($Pol, e, v, u, f, h, closed($as, e0, e1), h1, pool), dn)

# One of the first two gets it.
def open0($As, +e0: M.Yes(Nat.is_lt(a0, 10n))) -> {mode($as) == Po.Open{} : Po.Mode}:
  %Equal.sym(Bool, Nat.is_lt(a0, 10n), True{}, e0) : {modes(_, Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n)) == Po.Open{} : Po.Mode}
  {==}

def open1.at(b0: Bool, +b2: Bool) -> {modes(b0, True{}, b2) == Po.Open{} : Po.Mode}:
  match b0:
    case True{}:
      {==}
    case False{}:
      {==}

def open1($As, +e1: M.Yes(Nat.is_lt(a1, 10n))) -> {mode($as) == Po.Open{} : Po.Mode}:
  %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {modes(Nat.is_lt(a0, 10n), _, Nat.is_lt(a2, 10n)) == Po.Open{} : Po.Mode}
  open1.at(Nat.is_lt(a0, 10n), Nat.is_lt(a2, 10n))

#for M=0; NEW=1n+a0, a1, a2; SUM=(1 + a0) + (a1 + a2) | M=1; NEW=a0, 1n+a1, a2; SUM=a0 + ((1 + a1) + a2)
def more<M>($As, $Ws) -> {Nat.add(40n, rest($as, $ws)) == rest(<NEW>, $ws) : Nat}:
  A.le_antisym(Nat.add(40n, rest($as, $ws)), rest(<NEW>, $ws), @lin{40 + (40(a0 + (a1 + a2)) + (w0 + (w1 + w2))) <= 40(<SUM>) + (w0 + (w1 + w2))}, @lin{40(<SUM>) + (w0 + (w1 + w2)) <= 40 + (40(a0 + (a1 + a2)) + (w0 + (w1 + w2)))})

def handed<M>($Kin, $As, $Ws, $Var, +u: Nat, +got: Nat, +room: M.Yes(Nat.is_lt(a<M>, 10n)), +f1: T.Le(f, 1n), h0: Books($kin, $as, $ws, d, 1n+n, e, v, f, h, u, got)) -> Books($kin, <NEW>, $ws, d, n, 13n, 6n, 0n, h, u, got):
  (pool, dn) = h0
  ((%more<M>($as, $ws) : Po.Pool(k, g, Nat.add(n, l), mode(<NEW>), _, d, 13n, 6n, u, 0n, h);
    Po.give(k, g, Nat.add(n, l), mode(<NEW>), rest($as, $ws), d, e, v, u, f, h, f1, (%open<M>($as, room) : Po.Pool(k, g, 1n+Nat.add(n, l), _, rest($as, $ws), d, e, v, u, f, h); pool))), dn)

#end
# ---- The unloader's turn ----

def comes_near($Kin, $As, $Ws, +d: Nat, +n: Nat, +e: Nat, +j: Nat, +f: Nat, +u: Nat, +got: Nat, +some: T.Le(1n, j), h0: Books($kin, $as, $ws, d, n, e, 1n+j, f, 1n, u, got)) -> Books($kin, $as, $ws, d, n, e, j, f, 0n, u, got):
  (pool, dn) = h0
  (Po.nears($Pol, e, j, u, f, some, pool), dn)

def Even(+b1: Nat, +b2: Nat) -> Data:
  M.Yes(Nat.is_lt(b1, 10n) || Nat.is_le(9n, b2))

def nine(+b1: Nat, +b2: Nat, +no: {Nat.is_lt(b1, 10n) == False{} : Bool}, +ev: Even(b1, b2)) -> @le{9 <= b2}:
  (%no : M.Yes(_ || Nat.is_le(9n, b2)); ev)

# b1, b2: what the second and the third have after it.
'''
BR = 'Po.Brim(modes(c0, c1, c2), rest($as, $ws))'
o += f'''def big($As, $Ws, +b1: Nat, +b2: Nat, +sum: {{Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}}, +ev: Even(b1, b2), +n0: {{Nat.is_lt(a0, 10n) == False{{}} : Bool}}, +n1: {{Nat.is_lt(b1, 10n) == False{{}} : Bool}}) -> T.Le(1159n, rest($as, $ws)):
  %sum : T.Le(1159n, Nat.add(Nat.mul(40n, Nat.add(a0, _)), sum3($ws)))
  @lin{{1159 <= 40(a0 + (b1 + b2)) + (w0 + (w1 + w2)) | 400 <= 40a0 : forty(10n, a0, not_lt(a0, n0)) | 400 <= 40b1 : forty(10n, b1, not_lt(b1, n1)) | 360 <= 40b2 : forty(9n, b2, nine(b1, b2, n1, ev))}}

def drawn(c0: Bool, c1: Bool, c2: Bool, x1: Bool, x2: Bool, $As, $Ws, +b1: Nat, +b2: Nat, +sum: {{Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}}, +ev: Even(b1, b2), +full: {BR}, +n0: {{Nat.is_lt(a0, 10n) == c0 : Bool}}, +n1: {{Nat.is_lt(b1, 10n) == x1 : Bool}}) -> Po.Draws(modes(c0, c1, c2), modes(c0, x1, x2), rest($as, $ws)):
  match c0 c1 c2 x1 x2:
'''
def md(a, b, c):
    return 'Open' if 'True{}' in (a, b) else 'Shut' if c == 'True{}' else 'Full'
for b in product(B2, repeat=5):
    s, t = md(*b[:3]), md(b[0], *b[3:])
    o += f'    case {" ".join(b)}:\n'
    if (s, t) in (('Open', 'Shut'), ('Shut', 'Shut')) or s == 'Full':
        if t == 'Open':
            o += '      A.le_trans(1159n, 1200n, rest($as, $ws), {==}, full)\n'
        else:
            o += '      big($as, $ws, b1, b2, sum, ev, n0, n1)\n'
    else:
        o += '      Unit{}\n'
o += '''
def moves($Kin, $As, $Ws, $Var, +u: Nat, +got: Nat, +b1: Nat, +b2: Nat, +u3: T.Le(u, 3n), +sum: {Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}, +ev: Even(b1, b2), h0: Books($kin, $as, $ws, $var, u, got)) -> Books($kin, a0, b1, b2, $ws, d, n, e, 6n, f, 0n, u, got):
  (pool, dn) = h0
  ((%Equal.sym(Nat, Nat.add(b1, b2), Nat.add(a1, a2), sum) : Po.Pool(k, g, Nat.add(n, l), mode(a0, b1, b2), Nat.add(Nat.mul(40n, Nat.add(a0, _)), sum3($ws)), d, e, 6n, u, f, 0n);
    Po.draws($Pol, e, v, mode(a0, b1, b2), u, f, h, u3, drawn(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), Nat.is_lt(b1, 10n), Nat.is_lt(b2, 10n), $as, $ws, b1, b2, sum, ev, brims($as, $ws), {==}, {==}), pool)), dn)
'''
print(o, end='')
