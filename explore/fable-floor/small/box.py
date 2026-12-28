# Writes the third hand-written part: where the listed tiles lie in the box.
LX, HX, LY, HY = 'P.low(ps, P.X{})', 'P.high(ps, P.X{})', 'P.low(ps, P.Y{})', 'P.high(ps, P.Y{})'
def PX(t): return 'P.pos(P.X{}, %s)' % t
def PY(t): return 'P.pos(P.Y{}, %s)' % t
def EX(t): return 'P.extent(%s)' % t
def parts(t):
    return ['Nat.is_le(%s, %s)' % (LX, PX(t)), 'Nat.is_le(Nat.add(%s, %s), %s)' % (PX(t), EX(t), HX),
            'Nat.is_le(%s, %s)' % (LY, PY(t)), 'Nat.is_le(Nat.add(%s, %s), %s)' % (PY(t), EX(t), HY)]
def conj(bs):
    return bs[0] if len(bs) == 1 else 'Bool.and(%s, %s)' % (bs[0], conj(bs[1:]))
def proj(bs, i, e):
    for k in range(i):
        e = 'P.and_r(%s, %s, %s)' % (bs[k], conj(bs[k + 1:]), e)
    return e if i == len(bs) - 1 else 'P.and_l(%s, %s, %s)' % (bs[i], conj(bs[i + 1:]), e)
BOX = '%s, %s, %s, %s' % (LX, HX, LY, HY)
out = ['''# Where the listed tiles lie in the box

def inside4(+lx: Nat, +hx: Nat, +ly: Nat, +hy: Nat, +x: Nat, +y: Nat, +e: Nat) -> Bool:
  Bool.and(Nat.is_le(lx, x), Bool.and(Nat.is_le(Nat.add(x, e), hx),
    Bool.and(Nat.is_le(ly, y), Nat.is_le(Nat.add(y, e), hy))))

# The tile t lies in the box of ps.
def inside(+ps: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  inside4(%(BOX)s, %(px)s, %(py)s, %(ex)s)

def insides(ts: +List<Game.Tile>, +ps: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case +t <> us:
      Bool.and(inside(ps, t), insides(us, ps))

def member_four(+ps: +List<Game.Tile>, +t: Game.Tile, a: P.Has(t, ps) & P.Has(t, ps),
    b: P.Has(t, ps) & P.Has(t, ps)) -> P.Yes(inside(ps, t)):
  (h1, h2) = a
  (h3, h4) = b
  P.and_i(%(b0)s, %(c1)s,
    P.floor_at(ps, P.X{}, %(LX)s, t, P.low_floor(ps, P.X{}), h1),
    P.and_i(%(b1)s, %(c2)s,
      P.roof_at(ps, P.X{}, %(HX)s, t, P.high_roof(ps, P.X{}), h2),
      P.and_i(%(b2)s, %(b3)s,
        P.floor_at(ps, P.Y{}, %(LY)s, t, P.low_floor(ps, P.Y{}), h3),
        P.roof_at(ps, P.Y{}, %(HY)s, t, P.high_roof(ps, P.Y{}), h4))))

def member_two(+ps: +List<Game.Tile>, +t: Game.Tile, a: P.Has(t, ps) & P.Has(t, ps)) ->
    P.Yes(inside(ps, t)):
  (h1, h2) = a
  member_four(ps, t, F.dup(ps, t, h1), F.dup(ps, t, h2))

# A tile of the print lies in its box.
def member_inside(+ps: +List<Game.Tile>, +t: Game.Tile, h: P.Has(t, ps)) -> P.Yes(inside(ps, t)):
  member_two(ps, t, F.dup(ps, t, h))

# A tile with the corner and size of one in the box is in the box.
def moved(-lx: Nat, -hx: Nat, -ly: Nat, -hy: Nat, -x: Nat, -y: Nat, -e: Nat, -x2: Nat, -y2: Nat,
    -e2: Nat, ex: {x2 == x : Nat}, ey: {y2 == y : Nat}, ee: {e2 == e : Nat},
    i: P.Yes(inside4(lx, hx, ly, hy, x2, y2, e2))) -> P.Yes(inside4(lx, hx, ly, hy, x, y, e)):
  %%ex : P.Yes(inside4(lx, hx, ly, hy, _, y, e))
  %%ey : P.Yes(inside4(lx, hx, ly, hy, x2, _, e))
  %%ee : P.Yes(inside4(lx, hx, ly, hy, x2, y2, _))
  i

def run_three(+ps: +List<Game.Tile>, +a: Game.Tile, +m: Game.Tile, hm: P.Has(m, ps),
    sm: P.Yes(F.is_smelter(m)),
    g: P.Yes(F.same(a, m)) & P.Yes(Nat.is_le(1n, F.hits([F.spot(m)], a)))) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  (+sa, rest) = g
  P.and_i(F.is_smelter(a), inside(ps, a),
    P.and_l(F.is_smelter(a),
      Bool.and(Nat.is_eq(%(pxa)s, %(pxm)s), Nat.is_eq(%(pya)s, %(pym)s)), sa),
    moved(%(BOX)s, %(pxa)s, %(pya)s, P.extent(a), %(pxm)s, %(pym)s, P.extent(m),
      Equal.sym(Nat, %(pxa)s, %(pxm)s, F.same_x(a, m, sa)),
      Equal.sym(Nat, %(pya)s, %(pym)s, F.same_y(a, m, sa)),
      Equal.sym(Nat, P.extent(a), P.extent(m), F.same_extent(a, m, sa, sm)),
      member_inside(ps, m, hm)))

def run_two(+ps: +List<Game.Tile>, +a: Game.Tile, +m: Game.Tile, hm: P.Has(m, ps),
    g: P.Yes(F.is_smelter(m)) & P.Yes(Nat.is_le(1n, F.share(F.Here{}, ps, a, m)))) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  (sm, gs) = g
  run_three(ps, a, m, hm, sm, F.gate_pos(F.same(a, m), F.hits([F.spot(m)], a), gs))

def run_one(+ps: +List<Game.Tile>, +a: Game.Tile, w: F.Witness(ps, F.Here{}, ps, a)) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  (+m, r) = w
  (hm, gm) = r
  run_two(ps, a, m, hm, F.gate_pos(F.is_smelter(m), F.share(F.Here{}, ps, a, m), gm))

# A running smelter that stands in the print is a smelter in its box.
def run_inside(+ps: +List<Game.Tile>, +a: Game.Tile,
    e: P.Yes(Nat.is_le(1n, F.across(ps, F.Here{}, ps, a)))) ->
    P.Yes(Bool.and(F.is_smelter(a), inside(ps, a))):
  run_one(ps, a, F.witness(ps, F.Here{}, ps, a, e))

def port_same(-c: Game.Tile, -t: Game.Tile,
    p: {1n+%(pxc)s == 1n+%(pxt)s : Nat} & {1n+%(pyc)s == 1n+%(pyt)s : Nat}) ->
    {%(pxt)s == %(pxc)s : Nat} & {%(pyt)s == %(pyc)s : Nat}:
  (e1, e2) = p
  (Equal.sym(Nat, %(pxc)s, %(pxt)s, A.succ_inj(%(pxc)s, %(pxt)s, e1)),
   Equal.sym(Nat, %(pyc)s, %(pyt)s, A.succ_inj(%(pyc)s, %(pyt)s, e2)))

def port_three(+ps: +List<Game.Tile>, +c: Game.Tile, +t: Game.Tile, ht: P.Has(t, ps),
    kc: P.Yes(F.is_belt(c)), kt: P.Yes(F.is_belt(t)),
    p: {%(pxt)s == %(pxc)s : Nat} & {%(pyt)s == %(pyc)s : Nat}) -> P.Yes(inside(ps, c)):
  (e1, e2) = p
  moved(%(BOX)s, %(pxc)s, %(pyc)s, P.extent(c), %(pxt)s, %(pyt)s, P.extent(t), e1, e2,
    Equal.trans(Nat, P.extent(t), 1n, P.extent(c), F.belt_extent(t, kt),
      Equal.sym(Nat, P.extent(c), 1n, F.belt_extent(c, kc))),
    member_inside(ps, t, ht))

def port_two(+ps: +List<Game.Tile>, +c: Game.Tile, +t: Game.Tile, ht: P.Has(t, ps),
    +kc: P.Yes(F.is_belt(c)),
    g: P.Yes(F.is_belt(t)) & P.Yes(Nat.is_le(1n, F.share(F.Port{}, ps, c, t)))) ->
    P.Yes(inside(ps, c)):
  (kt, gs) = g
  port_three(ps, c, t, ht, kc, kt,
    port_same(c, t, F.stands(c, 1n+%(pxt)s, 1n+%(pyt)s, kc, spot_on(c, t, gs))))

def port_one(+ps: +List<Game.Tile>, +c: Game.Tile, +kc: P.Yes(F.is_belt(c)),
    w: F.Witness(ps, F.Port{}, ps, c)) -> P.Yes(inside(ps, c)):
  (+t, r) = w
  (ht, gt) = r
  port_two(ps, c, t, ht, kc, F.gate_pos(F.is_belt(t), F.share(F.Port{}, ps, c, t), gt))

# A port tile that stands in the print is in its box.
def port_inside(+ps: +List<Game.Tile>, +c: Game.Tile, +kc: P.Yes(F.is_belt(c)),
    e: P.Yes(Nat.is_le(1n, F.across(ps, F.Port{}, ps, c)))) -> P.Yes(inside(ps, c)):
  port_one(ps, c, kc, F.witness(ps, F.Port{}, ps, c, e))
''' % dict(BOX=BOX, LX=LX, HX=HX, LY=LY, HY=HY, px=PX('t'), py=PY('t'), ex=EX('t'),
           b0=parts('t')[0], b1=parts('t')[1], b2=parts('t')[2], b3=parts('t')[3],
           c1=conj(parts('t')[1:]), c2=conj(parts('t')[2:]),
           pxa=PX('a'), pya=PY('a'), pxm=PX('m'), pym=PY('m'),
           pxc=PX('c'), pyc=PY('c'), pxt=PX('t'), pyt=PY('t'))]
for name, kind, ax, i, hd in (('floors_x', 'floor', 'P.X{}', 0, LX), ('roofs_x', 'roof', 'P.X{}', 1, HX),
                              ('floors_y', 'floor', 'P.Y{}', 2, LY), ('roofs_y', 'roof', 'P.Y{}', 3, HY)):
    b = parts('t')
    out.append('''def %(name)s(ts: +List<Game.Tile>, +ps: +List<Game.Tile>, +e: P.Yes(insides(ts, ps))) ->
    P.Yes(P.%(kind)s(ts, %(ax)s, %(hd)s)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      P.and_i(%(bi)s, P.%(kind)s(us, %(ax)s, %(hd)s),
        %(pr)s,
        %(name)s(us, ps, P.and_r(inside(ps, t), insides(us, ps), e)))
''' % dict(name=name, kind=kind, ax=ax, hd=hd, bi=b[i],
           pr=proj(b, i, 'P.and_l(inside(ps, t), insides(us, ps), e)')))
out.append('''# Counting: a box of 4 k + 4 tiles at most leaves room for three tiles that
# move items (k smelters stand in it and it has a node).
def few(+ps: +List<Game.Tile>, +k: Nat, +apart: P.Yes(P.separate(ps)),
    hs: P.Yes(Nat.is_le(k, F.caps(ps, F.Here{}, ps))),
    hn: P.Yes(Nat.is_le(1n, F.sum(ps, F.Nodes{}, ps))),
    le: P.Yes(Nat.is_le(F.area(ps), Nat.add(Nat.mul(4n, k), 4n)))) ->
    P.Yes(Nat.is_le(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)),
      Nat.add(Nat.mul(4n, k), 4n))):
  A.le_trans(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)), F.area(ps),
    Nat.add(Nat.mul(4n, k), 4n),
    A.le_trans(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)), P.area_sum(ps),
      F.area(ps),
      A.le_trans(Nat.add(Nat.mul(4n, k), Nat.add(F.sum(ps, F.Belts{}, ps), 1n)),
        Nat.add(Nat.mul(4n, F.caps(ps, F.Here{}, ps)),
          Nat.add(F.sum(ps, F.Belts{}, ps), F.sum(ps, F.Nodes{}, ps))),
        P.area_sum(ps),
        A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, F.caps(ps, F.Here{}, ps)),
          Nat.add(F.sum(ps, F.Belts{}, ps), 1n),
          Nat.add(F.sum(ps, F.Belts{}, ps), F.sum(ps, F.Nodes{}, ps)),
          A.mul_le_mul_l(4n, k, F.caps(ps, F.Here{}, ps), hs),
          A.add_le_add(F.sum(ps, F.Belts{}, ps), F.sum(ps, F.Belts{}, ps), 1n,
            F.sum(ps, F.Nodes{}, ps), A.le_refl(F.sum(ps, F.Belts{}, ps)), hn)),
        (%F.plain_sum(ps, ps) : {Nat.is_le(_, P.area_sum(ps)) == True{} : Bool}
         F.plain_census(ps, ps))),
      P.packed(ps, apart)),
    le)
''')
open('box.bend', 'w').write('\n'.join(out))
