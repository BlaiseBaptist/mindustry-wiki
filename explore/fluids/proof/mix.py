"""Writes mixtick.src and mixdusk.src, the tick of two cryofluid mixers behind an overflow
gate, from the presses' duotick.src and duodusk.src. A press counts its crafts, a mixer
the ticks it works, so what a turn is worth and what is asked of it differ:

  python3 explore/fluids/proof/mix.py
"""
import os, re
os.chdir(os.path.dirname(os.path.abspath(__file__)))

def swap(s, *pairs):
    for a, b in pairs:
        assert a in s, a
        s = s.replace(a, b)
    return s

s = open('duotick.src').read()
i = s.index('# A whole tick of the two makers'); j = s.index('def less_one(')
s = s[:i] + '''# A whole tick of two mixers behind the gate of FluidDuo. As FluidDuoTick, but the
# ticks of work are counted and not the crafts: with floats a craft now and then takes
# a tick more than its 120, never less.
# Written by explore/fluids/proof/pre.py from mixtick.src, which mix.py writes.

def pred_some(left: Nat, +o: T.Le(1n, left)) -> T.Le(1n+A.pred(left), left):
  match left:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(o))
    case 1n+x:
      A.le_refl(x)

def ends_one(t: Bool, +left: Nat, +e: {t == True{} : Bool}, h: T.Le(left, C.Ends(t, left))) -> T.Le(left, 1n):
  match t:
    case False{}:
      Empty.absurd(T.Le(left, 1n), A.false_true(e))
    case True{}:
      h

def step_on(t: Bool, +z: C.Brew, +p: U32, +nt: {t == True{} : Bool}, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) -> {P.seen_as(t, z, p, C.cut(z, C.stepped(z, p))) == True{} : Bool}:
  match t:
    case False{}:
      Empty.absurd({P.seen_as(False{}, z, p, C.cut(z, C.stepped(z, p))) == True{} : Bool}, A.false_true(nt))
    case True{}:
      Cr.step_on(z, p, e)

# s crafts of c ticks came to an end, and left2 ticks are left in the next.
def Pays(+c: Nat, +left: Nat, +left2: Nat, +s: Nat, +seen: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(s, c), left), Nat.add(left2, seen))

def pays_on(+c: Nat, left: Nat, +b: Bool, +e: {b == True{} : Bool}) -> Pays(c, left, A.pred(left), 0n, M.ones(b)):
  match left:
    case 0n:
      A.zero_le(M.ones(b))
    case 1n++x:
      %Equal.sym(Bool, b, True{}, e) : T.Le(1n+x, Nat.add(x, M.ones(_)))
      @lin{1 + x <= x + 1}

def pays_over(+c: Nat, +left: Nat, +b: Bool, +e: {b == True{} : Bool}, +o: T.Le(left, 1n)) -> Pays(c, left, c, 1n, M.ones(b)):
  %Equal.sym(Bool, b, True{}, e) : T.Le(Nat.add(Nat.mul(1n, c), left), Nat.add(c, M.ones(_)))
  @lin{1c + left <= c + 1 | left <= 1 : o}

''' + s[j:]
hy = '+nt: {C.by_tick(z) == False{} : Bool}'
s = swap(s, (hy, '+nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left)'),
  ('T.Le(s, P.seen(z, p, p2))', 'Pays(C.span(z), left, left2, s, P.seen(z, p, p2))'),
  ('went_less(C.by_tick(z), left, A.pred(left), nt, went)', 'pred_some(left, lo)'),
  ('A.zero_le(P.seen(z, y, C.cut(z, C.stepped(z, y))))', 'pays_on(C.span(z), left, P.seen_as(C.by_tick(z), z, y, C.cut(z, C.stepped(z, y))), step_on(C.by_tick(z), z, y,  nt, ec))'),
  ('over_seen(z, y, low, ec)', 'pays_over(C.span(z), left, P.seen_as(C.by_tick(z), z, y, C.cut(z, (C.stepped(z, y) - C.full(z) : U32))), Cr.seen_over(C.by_tick(z), z, y, low, ec), ends_one(C.by_tick(z), left, nt, all))'),
  ('ends_some(C.by_tick(z), left, nt, some)', 'lo'),
  ('A.zero_le(P.seen(z, y, y))', 'A.le_add_r(left, P.seen(z, y, y))'),
  (' y, nt, ', ' y, nt, lo, '), ('y, ec, nt, ', 'y, ec, nt, lo, '), ('y, {==}, nt, ', 'y, {==}, nt, lo, '))
# goes needs to know that the craft goes on
s = re.sub(r'(def goes\d\(.*?\+y: U32, )', r'\1+ec: {U32.is_lt(C.stepped(z, y), C.full(z)) == True{} : Bool}, ', s)
s = re.sub(r'(      goes\d\(.*?m, left, y, )', r'\1ec, ', s)
open('mixtick.src', 'w').write(s)

s = open('duodusk.src').read()
s = swap(s, ('FluidDuoTick', 'FluidMixTick'), ('duodusk.src', 'mixdusk.src'), ('The whole tick of the two makers of FluidDuo', 'The whole tick of two mixers behind the gate of FluidDuo (as FluidDuoDusk, but it\n# counts the ticks of work)'),
  (hy, '+nt: {C.by_tick(z) == True{} : Bool}, +lo: T.Le(1n, left), +lu: T.Le(1n, lefu)'),
  ('some, nt, hg', 'some, nt, lo, lu, hg'), ('nt, wa, sa', 'nt, lo, wa, sa'), ('nt, wb, sb', 'nt, lu, wb, sb'),
  ('+base: Nat, +n: Nat, +p: U32, +q: U32, +now: Nat, +re: G.After', '+base: Nat, +n: Nat, +left: Nat, +lefu: Nat, +p: U32, +q: U32, +now: Nat, +re: G.After'),
  ('n, p, q, now,', 'n, left, lefu, p, q, now,'), ('n, p, q, B.later(clock),', 'n, left, lefu, p, q, B.later(clock),'),
  ('T.Le(crafts(y), Nat.add(seen(z, x, p, q), n))', 'Paid(C.span(z), y, n, left, lefu, seen(z, x, p, q))'))
s = re.sub(r'def crafts\(y: Dd\.Gh\) -> Nat:.*?\n      n\n', '''# What the ticks counted are worth: n crafts were done before, with left and lefu ticks to go.
def Paid(+c: Nat, y: Dd.Gh, +n: Nat, +left: Nat, +lefu: Nat, +seen: Nat) -> Data:
  match y:
    case Dd.Gh{left2, lefu2, n2, row}:
      T.Le(Nat.add(Nat.mul(n2, c), Nat.add(left, lefu)), Nat.add(Nat.add(Nat.mul(n, c), Nat.add(left2, lefu2)), seen))
''', s, flags=re.S)
i = s.index('def sums('); j = s.index('#= Two =')
s = s[:i] + '''#: sc = Nat.mul(s, c)
#: uc = Nat.mul(u, c)
#: nc = Nat.mul(n, c)
#: tc = Nat.mul(Nat.add(s, Nat.add(u, n)), c)
def sums(+c: Nat, +s: Nat, +u: Nat, +n: Nat, +left: Nat, +lefu: Nat, +left2: Nat, +lefu2: Nat, +f: Nat, +h: Nat, +os: Dt.Pays(c, left, left2, s, f), +ou: Dt.Pays(c, lefu, lefu2, u, h)) ->
    T.Le(Nat.add(Nat.mul(Nat.add(s, Nat.add(u, n)), c), Nat.add(left, lefu)), Nat.add(Nat.add(Nat.mul(n, c), Nat.add(left2, lefu2)), Nat.add(f, h))):
  @lin{tc + (left + lefu) <= (nc + (left2 + lefu2)) + (f + h) | sc + left <= left2 + f : os | uc + lefu <= lefu2 + h : ou
    | tc <= sc + (uc + nc) : split(c, s, u, n)}

''' + s[j:]
s = s.replace('#: sc = ', '''def split(+c: Nat, +s: Nat, +u: Nat, +n: Nat) -> T.Le(Nat.mul(Nat.add(s, Nat.add(u, n)), c), Nat.add(Nat.mul(s, c), Nat.add(Nat.mul(u, c), Nat.mul(n, c)))):
  %A.add_mul(u, n, c) : T.Le(Nat.mul(Nat.add(s, Nat.add(u, n)), c), Nat.add(Nat.mul(s, c), _))
  %A.add_mul(s, Nat.add(u, n), c) : T.Le(Nat.mul(Nat.add(s, Nat.add(u, n)), c), _)
  A.le_refl(Nat.mul(Nat.add(s, Nat.add(u, n)), c))

#: sc = ''', 1)
s = swap(s, ('sums(s, u, n, P.seen', 'sums(C.span(z), s, u, n, left, lefu, left2, lefu2, P.seen'))
open('mixdusk.src', 'w').write(s)

# The compiled print and the law, from the presses'.
s = open('duomade.src').read()
i = s.index('def print() ->'); j = s.index('def core() ->')
s = s[:i] + '''def print() -> Gp.Print:
  Gp.Print{Wet.Print{dry(), [W.Laid{W.Near{}, 2n, 0n, Game.East{}, None{}}, W.Laid{W.Near{}, 4n, 0n, Game.East{}, Some{Game.Link{2n, 0n}}}, W.Laid{W.Near{}, 0n, 2n, Game.East{}, Some{Game.Link{4n, 2n}}}, W.Laid{W.Near{}, 4n, 2n, Game.East{}, None{}}, W.Laid{W.Conduit{}, 4n, 1n, Game.East{}, None{}}],
    [W.Source{4n, 0n, Game.East{}, R.Rate{24n, 0n}}]}, Po.Outlet{4n, 1n, Game.East{}}}

def top() -> R.Rate:
  R.Rate{24n, 0n}

def laid() -> Gp.Laid(Rs.cryofluid(), Rs.cryofluid_drinks(), print()):
  r => {==}

''' + s[j:]
s = swap(s, ('C.Oil{}', 'C.Cryo{}'), ('Rs.oil()', 'Rs.cryofluid()'), ('Rs.spore_press()', 'Rs.cryofluid_mixer()'), ('Up.Print{12n, 0n, G.Design{G.Layout{4n, 3n', 'Up.Print{15n, 0n, G.Design{G.Layout{5n, 3n'),
  ('R.Rate{6n, 0n}', 'R.Rate{1n, 0n}'), ('duomade.src', 'mixmade.src'),
  ('The print with two spore presses, 4x3', 'The print with two cryofluid mixers, 5x3'))
i = s.index('# The spores come in'); j = s.index('def dry() ->')
s = s[:i] + '''# The titanium comes in from the north on the overflow gate at (1, 2). South of it stands
# the first mixer, east of it the second. Water comes in from the east at (4, 0) over a
# bridge-conduit whose end (2, 0) touches both. The first mixer's cryofluid goes over a
# bridge-conduit from (0, 2) to (4, 2) and with the second's out at (4, 1), to the east.
# Bridge-conduits need no power.

''' + s[j:]
open('mixmade.src', 'w').write(s)

s = open('duofirst.src').read()
s = swap(s, ('FluidDuoMade.bend as Dm', 'FluidMixMade.bend as Dm\nimport ./FluidMixAny.bend as Ma\nimport ./FluidDuoFirst.bend as Df\nimport ./Drift.bend as D'),
  ('duofirst.src', 'mixfirst.src'), ('4x3 print with two spore presses', '5x3 print with two cryofluid mixers'))
a = s.index('# ---- The sizes ----'); b = s.index('# ---- The start ----'); c = s.index('# FluidUp.bare and told'); e = s.index('def ran('); g = s.index('# ---- From every start ----'); k = s.index('# ---- The law ----')
start, late = s[b:c], s[e:g]
start = swap(start, ('Dd.Gh{20n, 20n, 0n, F.W0{}}', 'Dd.Gh{120n, 120n, 0n, F.W0{}}'), ('13n, 6n', '60n, 53n'), ('S.near_start(k, 20n, Nat.mul(20n, k), {==})', 'S.near_start(k, 120n, Nat.mul(120n, k), {==})'),
  ('T.Le(Nat.mul(20n, cn), Nat', 'T.Le(Nat.mul(1n, cn), Nat'), ('Nat.mul(20n, Nat.mul(cn, 1n+gd))', 'Nat.mul(1n, Nat.mul(cn, 1n+gd))'), ('Nat.mul(20n, 1n+cb)', 'Nat.mul(120n, 1n+cb)'),
  ('Nat.mul(3n, 20n), 420n', 'Nat.mul(3n, 120n), 2520n'), ('Nat.mul(20n, k)', 'Nat.mul(120n, k)'), ('Nat.mul(420n, k)', 'Nat.mul(2520n, k)'),
  ('Nat.mul(Nat.add($Sold, 0n), Nat.mul(120n, k))', 'Nat.mul($Sold, Nat.mul(1n, k))'), ('Nat.add($Sold, 0n), k,', '$Sold, k,'), ('Da.runs', 'Ma.runs'), ('{==}, ((f1', '{==}, {==}, ((f1'),
  ('+ T', '+ T') if '+ T' in start else ('Dawn', 'Dawn'))
late = swap(late, ('13n, 6n', '60n, 53n'), ('Nat.mul(20n, Nat.mul(cn', 'Nat.mul(1n, Nat.mul(cn'), ('Nat.mul($Sum, Nat.mul(20n, $Kz))', 'Nat.mul($Sold, Nat.mul(1n, $Kz))'), ('Nat.mul(3n, Nat.mul(20n, $Kz))', 'Nat.mul(3n, Nat.mul(120n, $Kz))'), ('Nat.mul(420n,', 'Nat.mul(2520n,'),
  ('Nat.mul(20n, 1n+cb)', 'Nat.mul(120n, 1n+cb)'), ('counts_are(20n', 'Df.counts_are(120n'), ('grows(', 'grows('), ('Nat.mul(60n, 1n+cb), $Sum)', 'Nat.mul(60n, 1n+cb), $Sold)'),
  ('paid(19n, 20n, 420n', 'Df.paid(0n, 120n, 2520n'), ('$Sum, 20n, $Kz', '$Sold, 1n, $Kz'), ('Gr.quick()', 'long_belt(Gr.quick())'), ('Gp.crafts(x)', 'GL.work(x)'), ('Fi.poured', 'Fi.worked'))
late = late.replace('as_one(', 'one_copy(').replace('h: T.Le(a, Nat.add(Nat.mul(b, Nat.add(c, 0n)), l))', 'h: T.Le(a, Nat.add(Nat.mul(b, c), l))').replace('Nat.add(Nat.mul(b, Nat.mul(1n, c)), l)):\n  h', 'Nat.add(Nat.mul(b, Nat.mul(1n, c)), l)):\n  %Equal.sym(Nat, Nat.mul(1n, c), c, A.one_mul(c)) : T.Le(a, Nat.add(Nat.mul(b, _), l))\n  h')
sizes = '''# ---- The sizes ----
# cn / m ticks of work are asked for a tick of 60, 5 for a unit of cryofluid (m is 1 + cb),
# gn / q items a second are guaranteed (q is 1 + gd). A craft takes 120 ticks and one item.
#= K = Nat.mul(60n, Nat.mul(m, q))

#: a120 = Nat.mul(120n, Nat.mul(m, q))
#: cq = Nat.mul(cn, q)
#: ask1 = Nat.mul(Nat.mul(1n, cn), q)
#: all1 = Nat.mul(Nat.mul(120n, m), q)
#: mq = Nat.mul(m, q)
def fits_two(+cn: Nat, +m: Nat, +q: Nat, +top: T.Le(Nat.mul(1n, cn), Nat.mul(120n, m))) -> T.Le(Nat.mul(1n, Nat.mul(cn, q)), Nat.mul(2n, $K)):
  @lin{1cq <= 2(60mq) | 1cq <= ask1 : A.le_of_eq(Nat.mul(1n, Nat.mul(cn, q)), Nat.mul(Nat.mul(1n, cn), q), Equal.sym(Nat, Nat.mul(Nat.mul(1n, cn), q), Nat.mul(1n, Nat.mul(cn, q)), A.mul_assoc(1n, cn, q)))
    | ask1 <= all1 : A.mul_le_mul_r(Nat.mul(1n, cn), Nat.mul(120n, m), q, top) | all1 <= 120mq : A.le_of_eq(Nat.mul(Nat.mul(120n, m), q), Nat.mul(120n, Nat.mul(m, q)), A.mul_assoc(120n, m, q))}

# Items come so seldom that the belt may take its time: 60 turns for all of it, 53
# between two items. It needs 13 and 6.
def sizes_of(+k: Nat) -> S.Sizes(k, Nat.mul(120n, k), 60n, 53n):
  ((@lin{20k <= 120k}, @lin{53(2k) <= 120k}), ((@lin{60(2k) <= 2(120k)}, @lin{120k <= 60(2k)}), {==}))

def long_gear(+s: U32, +o1: U32, +gp: U32, +v: Nat, g: P.Gear(s, o1, gp, v, 13n, 6n)) -> P.Gear(s, o1, gp, v, 60n, 53n):
  ((two, (caps, (st, sl))), (wide, (lead, more))) = g
  ((two, (caps, (st, A.le_trans(Nat.add(T.val(gp), 96n), Nat.mul(6n, v), Nat.mul(53n, v), sl, A.mul_le_mul_r(6n, 53n, v, {==}))))),
    (A.le_trans(T.val(o1), Nat.mul(13n, v), Nat.mul(60n, v), wide, A.mul_le_mul_r(13n, 60n, v, {==})), (lead, ({==}, {==}))))

def long_belt(g: Gr.Geared(43003360, 13n, 6n)) -> Gr.Geared(43003360, 60n, 53n):
  (+o1, g1) = g
  (+gp, g2) = g1
  (+v, gear) = g2
  (o1, (gp, (v, long_gear(43003360, o1, gp, v, gear))))

# The debt at the end, as FluidUp counts it.
#: sk = Nat.mul(so, Nat.mul(1n, k))
#: s1 = Nat.mul(so, k)
def as_up(+t: Nat, +so: Nat, +k: Nat, +h: T.Le(Nat.add(0n, Nat.add(t, Nat.add(Nat.mul(120n, k), Nat.mul(120n, k)))), Nat.add(Nat.mul(so, k), Nat.add(Nat.mul(0n, Nat.mul(120n, k)), Nat.mul(24n, Nat.mul(120n, k)))))) -> T.Le(t, Nat.add(Nat.mul(so, Nat.mul(1n, k)), Nat.add(Nat.mul(3n, Nat.mul(120n, k)), Nat.mul(2520n, k)))):
  @lin{t <= sk + (3(120k) + 2520k) | 0 + (t + (120k + 120k)) <= s1 + (0(120k) + 24(120k)) : h | s1 <= sk : A.mul_le_mul_l(so, k, Nat.mul(1n, k), @lin{k <= 1k})}

def grows(+k: Nat) -> T.Le(k, Nat.mul(120n, k)):
  @lin{k <= 120k}

'''
froms = '''# ---- From every start ----

def turns_from(+l: B.Luck, $Asks, $Known, p: Dm.Starts(n, d, l)) -> GL.sure_from(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, $Gs, Dm.aimed(n, d, l)):
  (+ws, p1) = p
  (+vs, i) = p1
  %i : GL.sure_from(~(x => GL.work(x)), R.per_tick(R.Rate{cn, cb}), 1n, $Gs, _)
  pours(ws, vs, $asks, top, en)

#= One = A.le_of_eq(rn, Nat.mul(rn, 1n), Equal.sym(Nat, Nat.mul(rn, 1n), rn, A.mul_one(rn)))
def cryo_top(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(24n, 1n+rp))) -> @le{1(5rn) <= 120(1 + (0(1 + rp) + rp))}:
  +x = {A.le_trans(rn, Nat.mul(rn, 1n), Nat.mul(24n, 1n+rp), $One, le) : @le{rn <= 24(1 + rp)}}
  +y = {A.mul_le_mul_l(5n, rn, Nat.mul(24n, 1n+rp), x) : @le{5rn <= 5(24(1 + rp))}}
  @lin{1(5rn) <= 120(1 + (0(1 + rp) + rp)) | 5rn <= 5(24(1 + rp)) : y}

'''
law = swap(s[k:], ('R.Rate{6n, 0n}', 'R.Rate{1n, 0n}'),
  ('pours_from(l, n, d, Nat.mul(1n, rn), Nat.add(Nat.mul(5n, 1n+rp), rp), gn, gd, oil_top(rn, rp, le), Fi.crafts_fit(20n, Nat.mul(1n, rn), 1n+Nat.add(Nat.mul(5n, 1n+rp), rp), 1n+gd, gn, en), Dm.begins_ready(l, n, d))',
   '(turns_from(l, n, d, Nat.mul(5n, rn), Nat.add(Nat.mul(0n, 1n+rp), rp), gn, gd, cryo_top(rn, rp, le), Fi.cryo_fit(rn, rp, 1n+gd, gn, en), Dm.begins_ready(l, n, d)), Unit{})'),
  ('two presses can make (36 oil a second)', 'two mixers can make (24 cryofluid a second)'), ('two_presses', 'two_mixers'))
s = s[:a] + sizes + start + late + froms + law
s = swap(s, ('C.Oil{}', 'C.Cryo{}'), ('Rs.oil()', 'Rs.cryofluid()'))
open('mixfirst.src', 'w').write(s)

# A single print that makes more than 12 cryofluid a second has 12 tiles or more, and
# what is best is at most the 5x3: from the presses' size law. Work is counted in ticks,
# so one mixer makes 12 a second exactly and no float comes in.
s = open('duosize.src').read()
a = s.index('# A single print that makes'); b = s.index('def Yes('); c = s.index('# ---- What one press makes'); d = s.index('# ---- The design'); e = s.index('# ---- Two presses ----'); f = s.index('def slow_ins('); g = s.index('#= Luck ='); h = s.index('def two_or('); i = s.index('# A SINGLE PRINT')
head = s[:a].replace('import ./FluidLone.bend as Lo\n', 'import ./FluidLone.bend as Lo\nimport ./FluidDuoSize.bend as Ds\nimport ./FluidPace.bend as Pc\nimport ./FloorKind.bend as K\nimport ./FloorFlood.bend as Fl\nimport ./AnySupply.bend as S\n')
work = """# A single print that makes more than 12 cryofluid a second has 12 tiles or more. The
# law counts the ticks a mixer works, and one mixer works at most one tick a tick.
# Written by explore/fluids/proof/mix.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What one mixer works ----

def none_worked(ys: +List<L.Turn>, +g: Nat) -> T.Le(L.worked(Nil{}, ys, g), 0n):
  match ys:
    case Nil{}:
      {==}
    case Con{y, r}:
      {==}

def one_bit(b: Bool) -> T.Le(Nat.add(M.ones(b), 0n), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def len(xs: +List<L.Turn>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{t, r}:
      1n+len(r)

def one_worked(xs: +List<L.Turn>, ys: +List<L.Turn>, +g: Nat, h: T.Le(len(xs), 1n)) -> T.Le(L.worked(xs, ys, g), 1n):
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, r}:
      {==}
    case Con{L.Turn{+k, +p}, Nil{}} Nil{}:
      {==}
    case Con{L.Turn{+k, +p}, Nil{}} Con{L.Turn{+k2, +p2}, +r}:
      A.le_trans(L.worked([L.Turn{k, p}], L.Turn{k2, p2} <> r, g), Nat.add(M.ones(Nat.is_eq(G.name_of(k), g) && U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))), 0n), 1n,
        A.add_le_add_l(M.ones(Nat.is_eq(G.name_of(k), g) && U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))), L.worked(Nil{}, r, g), 0n, none_worked(r, g)),
        one_bit(Nat.is_eq(G.name_of(k), g) && U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))))
    case Con{+t, Con{u, r}} +ys:
      Empty.absurd(T.Le(L.worked(t <> (u <> r), ys, g), 1n), M.clash(h))

# At a place stands at most one machine.
def one_there(c: Maybe<&2, G.Cell>) -> T.Le(len(Pc.turn_at(c)), 1n):
  match c:
    case None{}:
      {==}
    case Some{G.Belt{load, low, nap}}:
      {==}
    case Some{G.Craft{m, held, p, turn}}:
      {==}
    case Some{G.Held{it, fr, gt, ag, ts}}:
      {==}
    case Some{G.Lanes{sn, e1, n1, w1, s1}}:
      {==}
    case Some{G.Stock{hd, tk, tn, bf, ct, hh}}:
      {==}
    case Some{G.Flips{e1, n1, w1, s1}}:
      {==}
    case Some{G.Lift{tm, ls, pp}}:
      {==}
    case Some{G.Tray{ls, ct, fl, cl, wm, tn}}:
      {==}
    case Some{G.Still{}}:
      {==}

def told(f: Bool, +n: Nat) -> T.Le(M.deliver(f, n), n):
  match f:
    case True{}:
      A.zero_le(n)
    case False{}:
      A.le_refl(n)

def between_le(a: G.State, b: G.State, +g: Nat) -> T.Le(L.between(a, b, g), L.worked(L.turns(K.state_cells(a)), L.turns(K.state_cells(b)), g)):
  match a b:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      told(f2, L.worked(L.turns(xs), L.turns(ys), g))

def work_le(m: G.Plant, h: S.Haul, +s: G.State) -> T.Le(L.work(L.fed(m, h, s)), L.worked(L.turns(K.state_cells(s)), L.turns(K.state_cells(L.after(m, h, s))), Pc.gauge_in(m))):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      between_le(s, L.live_state(G.step(G.Live{G.Plant{parts, L.loaded(feeds, bs), gauge}, s})), gauge)

def tick_worked(+m: G.Plant, +h: S.Haul, +s: G.State, +j: Nat, +so: Yes(Pc.solo(K.state_cells(s), j, 0n))) -> T.Le(L.work(L.fed(m, h, s)), 1n):
  +xs = {K.state_cells(s) : +List<G.Cell>}
  +ys = {K.state_cells(L.after(m, h, s)) : +List<G.Cell>}
  +g = {Pc.gauge_in(m) : Nat}
  A.le_trans(L.work(L.fed(m, h, s)), L.worked(L.turns(xs), L.turns(ys), g), 1n, work_le(m, h, s),
    (%Equal.sym(+List<L.Turn>, L.turns(xs), Pc.turn_at(List.get(&2, G.Cell, xs, j)), Pc.one_turn(xs, j, j, 0n, A.add_zero(j), so)) : T.Le(L.worked(_, L.turns(ys), g), 1n)
      (%Equal.sym(+List<L.Turn>, L.turns(ys), Pc.turn_at(List.get(&2, G.Cell, ys, j)), Pc.one_turn(ys, j, j, 0n, A.add_zero(j), Pc.solo_step(m, h, s, j, so))) : T.Le(L.worked(Pc.turn_at(List.get(&2, G.Cell, xs, j)), _, g), 1n)
        one_worked(Pc.turn_at(List.get(&2, G.Cell, xs, j)), Pc.turn_at(List.get(&2, G.Cell, ys, j)), g, one_there(List.get(&2, G.Cell, xs, j))))))

def all_worked(w: +List<S.Haul>, +m: G.Plant, +s: G.State, +j: Nat, +so: Yes(Pc.solo(K.state_cells(s), j, 0n))) -> T.Le(L.gained(~(z => L.work(z)), w, m, s), S.ticks(w)):
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      A.add_le_add(L.work(L.fed(m, h, s)), 1n, L.gained(~(z => L.work(z)), rest, m, L.after(m, h, s)), S.ticks(rest), tick_worked(m, h, s, j, so), all_worked(rest, m, L.after(m, h, s), j, Pc.solo_step(m, h, s, j, so)))

def ones(+got: Nat, +t: Nat, +h: T.Le(got, t)) -> T.Le(Nat.mul(1n, got), Nat.add(0n, Nat.mul(t, 1n))):
  %Equal.sym(Nat, Nat.mul(1n, got), got, A.one_mul(got)) : T.Le(_, Nat.mul(t, 1n))
  %Equal.sym(Nat, Nat.mul(t, 1n), t, A.mul_one(t)) : T.Le(got, _)
  h

# In the long run at most one tick of work a tick.
def sums(+rt: Rate.Rate, +gs: +List<Rate.Rate>, x: G.Live, +j: Nat, +k: Lo.Gear, +sl: Yes(N.all_slow(gs)), al: Lo.Alone(x, j, k), h: L.sure_from(~(z => L.work(z)), rt, 1n, gs, x)) -> T.Le(Nat.mul(Rate.num(rt), 1n), Nat.mul(Rate.den(rt), Nat.mul(1n, 1n))):
  match x:
    case G.Live{+m, +s}:
      (cm, al2) = al
      (hd, so) = al2
      (+c, f) = h
      +de = {Rate.den(rt) : Nat}
      +e = {Nat.add(Nat.mul(de, Nat.mul(1n, 0n)), Nat.mul(1n, c)) : Nat}
      +w = {N.flood(1n+e, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+e, N.ones(gs)) : {S.ticks(w) == 1n+e : Nat}}
      +got = {L.gained(~(z => L.work(z)), w, m, s) : Nat}
      +y = {A.le_of_covers(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(1n, got)), c), f(w, N.fair(1n+e, gs, m, s, sl))) : T.Le(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(1n, got)), c))}
      N.steady_le(Nat.mul(Rate.num(rt), 1n), Nat.mul(de, Nat.mul(1n, 1n)), e,
        (%t : T.Le(Nat.mul(Nat.mul(Rate.num(rt), 1n), _), Nat.add(Nat.mul(Nat.mul(de, Nat.mul(1n, 1n)), _), e)); Fl.long_run(Rate.num(rt), de, 1n, got, c, 1n, 0n, S.ticks(w), 1n, y, ones(got, S.ticks(w), all_worked(w, m, s, j, so)))))

# What one mixer makes: 12 a second.
def most() -> Rate.Rate:
  Rate.Rate{12n, 0n}

def twelve(+n: Nat, +p: Nat, +h: T.Le(Nat.mul(Nat.mul(5n, n), 1n), Nat.mul(1n+Nat.add(Nat.add(Nat.mul(0n, 1n+p), p), Nat.mul(59n, 1n+Nat.add(Nat.mul(0n, 1n+p), p))), 1n))) -> T.Le(Nat.mul(n, 1n), Nat.mul(12n, 1n+p)):
  %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : T.Le(_, Nat.mul(12n, 1n+p))
  +a = {Nat.mul(5n, n) : Nat}
  +b = {1n+Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
  +h2 = {(%A.mul_one(a) : T.Le(_, b); (%A.mul_one(b) : T.Le(Nat.mul(a, 1n), _); h)) : T.Le(a, b)}
  Rate.le_mul_cancel(n, Nat.mul(12n, 1n+p), 4n,
    (%A.mul_comm(5n, n) : T.Le(_, Nat.mul(Nat.mul(12n, 1n+p), 5n))
      (%A.mul_comm(5n, Nat.mul(12n, 1n+p)) : T.Le(Nat.mul(5n, n), _)
        T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Times{59n, T.Plus{T.K{1n}, T.V{1n}}}}}}], [n, p], (h2, Unit{}), {==}))))

def in_rate(w: Rate.Rate, h: T.Le(Nat.mul(Rate.num(Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w))), 1n), Nat.mul(Rate.den(Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w))), Nat.mul(1n, 1n)))) -> Yes(Rate.is_le(w, most())):
  match w:
    case Rate.Rate{+n, +p}:
      twelve(n, p, h)

"""
des = s[d:e].replace('den_is', 'den_is')
two = swap(s[f:], ('Lo.sums(Rate.per_tick(L.times(Gp.crafts_for(Rs.oil()), w)), 1n, L.asked($Dry), G.aim($Name,', 'M.fst2(sums(Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w)), L.asked($Dry), G.aim(8n,'),
  ('$Gear', 'Lo.Gear{8947849, 1073741824}'), ('{==}, {==}, Lo.start_alone(', 'Lo.start_alone('), ('$Name, kn', '8n, kn'), ('MORE THAN 200/11 OIL', 'MORE THAN 12 CRYOFLUID'), ('two_presses_size', 'two_mixers_size'), ('# ---- Two presses', '# ---- Two mixers') if '# ---- Two presses' in s[f:] else ('one_most', 'one_most'))
two = two.replace('M.fst2(sums(', 'sums(').replace('kept($Ask, $Dry, 1n, $Luck, keeps)', 'first(L.sure_from(~(z => L.work(z)), Rate.per_tick(L.times(Rate.Rate{5n, 0n}, w)), 1n, L.asked($Dry), G.aim(8n, L.start(G.Job{Rs.oil(), $Dry, M.Float{}, $Luck}))), Unit, kept($Ask, $Dry, 1n, $Luck, keeps))')
two = '\n'.join(l for l in two.split('\n') if not l.startswith('#= Name'))
first = """def first(-A: Type, -B: Type, h: A & B) -> A:
  (a, b) = h
  a

"""
s = head + work + des + '# ---- Two mixers ----\n\n' + first + two
s = swap(s, ('C.Oil{}', 'C.Cryo{}'), ('Rs.oil()', 'Rs.cryofluid()'), ('Rs.oil_drinks()', 'Rs.cryofluid_drinks()'))
open('mixsize.src', 'w').write(s)

s = open('duobest.src').read()
a = s.index('# The best print for two'); b = s.index('def Yes('); c = s.index('def rival('); d = s.index('def its_size'); e = s.index('law best_two_presses')
s = s[:a] + """# The best print for two cryofluid mixers, but for one open argument. It keeps up
# (FluidMixFirst), two or more copies of anything score higher (FluidSize), and a single
# print has 12 tiles or more (FluidMixSize). That one of 12 to 14 tiles doesn't do is
# not proved: whoever uses the law must bring it, as the argument small.
# Written by explore/fluids/proof/mix.py.

""" + s[b:c] + """# The tiles a copy needs for the work of m makers.
def tiles(m: Nat) -> Nat:
  match m:
    case 0n:
      8n
    case 1n:
      8n
    case 2n++i:
      15n

def tiles_least(m: Nat) -> Yes(Nat.is_le(8n, tiles(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n+i:
      {==}

def tiles_one(m: Nat, +h: Yes(Nat.is_le(m, 1n))) -> {tiles(m) == 8n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n++i:
      Empty.absurd({15n == 8n : Nat}, M.clash(h))

# One copy of 15 tiles beats two or more copies of 8.
def copies_lose(+k: Nat) -> F.Beats(F.Plan{15n, 1n}, F.Plan{8n, 2n+k}):
  %tiles_one(F.ceil(2n, 1n+k), F.ceil_least(2n, 1n+k, 1n, A.zero_le(Nat.mul(1n, k)))) : F.Beats(F.Plan{15n, 1n}, F.Plan{_, 2n+k})
  F.lowest_holds(~(m => tiles(m)), ~(m => tiles_least(m)), 2n, 1n+k, {==})

#= Small = @e:Gp.Well -> @h:Gp.works($Order, e, 1n) -> Yes(Nat.is_le(15n, Gp.area(e)))
""" + s[c:s.index('# THE BEST ANSWER')] + """# THE BEST ANSWER FOR TWO CRYOFLUID MIXERS, if small holds. w: any rate of cryofluid up
# to 24 a second, what two mixers make. bs: the titanium there is a second, enough for
# w. small: no single print under 15 tiles keeps the request; at 12 a second or less
# that is false (one mixer does it), at 24 a search found none, and in between it was
# not looked at. Then one copy of the 5x3 keeps it for every arrival pattern, luck
# and Float timing (GenPour.works), and nothing that does scores lower, or the same with
# fewer copies.
""" + s[e:d] + """def its_size() -> {Gp.print_area(Dm.print()) == 15n : Nat}:
  {==}

# The search's print costs 390 and passes the tests, but is not proved here.
def its_cost() -> {Gp.cost(Gp.made(Rs.oil(), Rs.oil_drinks(), Dm.print(), Dm.top())) == 393n : Nat}:
  {==}
"""
s = swap(s, ('#= Low = F.Plan{12n, 1n}', '#= Low = F.Plan{15n, 1n}'), ('F.bigger(12n,', 'F.bigger(15n,'), ('Ds.two_presses_size(w, bs, there, want, more, e, h)', 'small(e, h)'),
  ('+more: {R.is_le(w, Ds.most()) == False{} : Bool}, +e: Gp.Well', 'small: $Small, +e: Gp.Well'), ('+more: {R.is_le(w, Ds.most()) == False{} : Bool})', 'small: $Small)'), ('for +more: {R.is_le(w, Ds.most()) == False{} : Bool}', 'for small: $Small'),
  ('want, more, e, c', 'want, small, e, c'), ('want, more)', 'want, small)'), ('le, more)', 'le, small)'), ('import ./FluidDuoSize.bend as Ds\n', ''), ('Tb.copies_lose(k)', 'copies_lose(k)'), ('import Base\n', 'import Base\nimport ./Arith.bend as A\n'),
  ('DuoFirst', 'MixFirst'), ('DuoMade', 'MixMade'), ('C.Oil{}', 'C.Cryo{}'), ('Rs.oil()', 'Rs.cryofluid()'), ('Rs.oil_drinks()', 'Rs.cryofluid_drinks()'), ('two_presses', 'two_mixers'))
open('mixbest.src', 'w').write(s)
