# Writes the second hand-written part: routes that only pass the three ports.
CX, CY = 'P.pos(P.X{}, c)', 'P.pos(P.Y{}, c)'
SX, SY = 'P.pos(P.X{}, s)', 'P.pos(P.Y{}, s)'
OX, OY = 'P.pos(P.X{}, o)', 'P.pos(P.Y{}, o)'
ORD = {'c': (CX, CY, SX, SY, OX, OY), 's': (SX, SY, CX, CY, OX, OY), 'o': (OX, OY, CX, CY, SX, SY)}
CTX_SIG = '''+ps: +List<Game.Tile>, +c: Game.Tile, +s: Game.Tile, +o: Game.Tile,
    +kc: P.Yes(F.is_belt(c)), +ks: P.Yes(F.is_belt(s)), +ko: P.Yes(F.is_belt(o)),
    +apart_ports: P.Yes(P.separate([c, s, o])),
    +ported: P.Yes(F.enough([c, s, o], F.Port{}, ps, 1n, ps)),
    +few: P.Yes(Nat.is_le(F.sum(ps, F.Belts{}, ps), 3n))'''
CTX = 'ps, c, s, o, kc, ks, ko, apart_ports, ported, few'
U, Z = 'at_x(p)', 'at_y(p)'
out = []
out.append('''# Routes over the three ports

# As `path`, but every tile on the way stands on one of p, q, r.
def path3(rest: +List<At>, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat, +mx: Nat,
    +my: Nat, +x: Nat, +y: Nat) -> Bool:
  match rest:
    case Nil{}:
      tm(mx, my, x, y)
    case +p <> more:
      Bool.and(tt(x, y, at_x(p), at_y(p)),
        Bool.and(is3(at_x(p), at_y(p), px, py, qx, qy, rx, ry),
          path3(more, px, py, qx, qy, rx, ry, mx, my, at_x(p), at_y(p))))
''')
for k in 'cso':
    o6 = ', '.join(ORD[k])
    port = 'spot_port(%s, %s, %s,\n            P.and_l(helper(ps, %s, %s), path(more, ps, mx, my, %s, %s),\n              P.and_r(tt(x, y, %s, %s), Bool.and(helper(ps, %s, %s), path(more, ps, mx, my, %s, %s)), w)))' % (
        'ps, c, s, o', U, Z + ', kc, ks, ko, apart_ports, ported, few', U, Z, U, Z, U, Z, U, Z, U, Z)
    if k == 's':
        port = 'turn_b(at(%s, %s, c), at(%s, %s, s), at(%s, %s, o),\n            %s)' % (U, Z, U, Z, U, Z, port)
    if k == 'o':
        port = 'turn_c(at(%s, %s, o), at(%s, %s, c), at(%s, %s, s),\n            %s)' % (U, Z, U, Z, U, Z, port)
    out.append('''def narrow_%s(rest: +List<At>, %s,
    +mx: Nat, +my: Nat, +x: Nat, +y: Nat, +w: P.Yes(path(rest, ps, mx, my, x, y))) ->
    P.Yes(path3(rest, %s, mx, my, x, y)):
  match rest:
    case Nil{}:
      w
    case +p <> +more:
      P.and_i(tt(x, y, %s, %s),
        Bool.and(is3(%s, %s, %s), path3(more, %s, mx, my, %s, %s)),
        P.and_l(tt(x, y, %s, %s), Bool.and(helper(ps, %s, %s), path(more, ps, mx, my, %s, %s)), w),
        P.and_i(is3(%s, %s, %s), path3(more, %s, mx, my, %s, %s),
          %s,
          narrow_%s(more, %s, mx, my, %s, %s,
            P.and_r(helper(ps, %s, %s), path(more, ps, mx, my, %s, %s),
              P.and_r(tt(x, y, %s, %s), Bool.and(helper(ps, %s, %s), path(more, ps, mx, my, %s, %s)), w)))))
''' % (k, CTX_SIG, o6, U, Z, U, Z, o6, o6, U, Z, U, Z, U, Z, U, Z, U, Z, o6, o6, U, Z, port, k, CTX, U, Z,
       U, Z, U, Z, U, Z, U, Z, U, Z))
P6 = 'px, py, qx, qy, rx, ry'
S6 = '+px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +rx: Nat, +ry: Nat'
out.append('''# Which of the three ports a tile of a route stands on.
type Stop is Data:
  First{}
  Second{}
  Third{}

def sel(v: Stop, a: Nat, b: Nat, c: Nat) -> Nat:
  match v:
    case First{}:
      a
    case Second{}:
      b
    case Third{}:
      c

# The port v is reached from p in at most two steps.
def near(v: Stop, %(S6)s) -> Bool:
  match v:
    case First{}:
      True{}
    case Second{}:
      jn(px, py, qx, qy, rx, ry)
    case Third{}:
      jn(px, py, rx, ry, qx, qy)

def step_q(v: Stop, %(S6)s, i: P.Yes(near(v, %(P6)s)),
    t: P.Yes(tt(sel(v, px, qx, rx), sel(v, py, qy, ry), qx, qy))) -> P.Yes(jn(px, py, qx, qy, rx, ry)):
  match v:
    case First{}:
      or_l(tt(px, py, qx, qy), Bool.and(tt(px, py, rx, ry), tt(rx, ry, qx, qy)), t)
    case Second{}:
      i
    case Third{}:
      swap(tt(px, py, qx, qy), tt(px, py, rx, ry), tt(qx, qy, rx, ry), tt(rx, ry, qx, qy), i, t)

def step_r(v: Stop, %(S6)s, i: P.Yes(near(v, %(P6)s)),
    t: P.Yes(tt(sel(v, px, qx, rx), sel(v, py, qy, ry), rx, ry))) -> P.Yes(jn(px, py, rx, ry, qx, qy)):
  match v:
    case First{}:
      or_l(tt(px, py, rx, ry), Bool.and(tt(px, py, qx, qy), tt(qx, qy, rx, ry)), t)
    case Second{}:
      swap(tt(px, py, rx, ry), tt(px, py, qx, qy), tt(rx, ry, qx, qy), tt(qx, qy, rx, ry), i, t)
    case Third{}:
      i

# A port reached from p that touches the smelter feeds it.
def last(v: Stop, +mx: Nat, +my: Nat, %(S6)s, i: P.Yes(near(v, %(P6)s)),
    t: P.Yes(tm(mx, my, sel(v, px, qx, rx), sel(v, py, qy, ry)))) ->
    P.Yes(fed(mx, my, %(P6)s)):
  match v:
    case First{}:
      or_l(tm(mx, my, px, py),
        Bool.or(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy))), t)
    case Second{}:
      or_r(tm(mx, my, px, py),
        Bool.or(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy))),
        or_l(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy)),
          P.and_i(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry), t, i)))
    case Third{}:
      or_r(tm(mx, my, px, py),
        Bool.or(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy))),
        or_r(Bool.and(tm(mx, my, qx, qy), jn(px, py, qx, qy, rx, ry)),
          Bool.and(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy)),
          P.and_i(tm(mx, my, rx, ry), jn(px, py, rx, ry, qx, qy), t, i)))

# The next tile (u, z) of a route stands on p, q or r; in each case the step
# from (a, b) to it is a step to that port.
def which(-g: Bool, +a: Nat, +b: Nat, +u: Nat, +z: Nat, %(S6)s,
    d: P.Yes(eq2(u, z, px, py)) | (P.Yes(eq2(u, z, qx, qy)) | P.Yes(eq2(u, z, rx, ry))),
    +t: P.Yes(tt(a, b, u, z)),
    kp: {u == px : Nat} -> {z == py : Nat} -> P.Yes(g),
    kq: {u == qx : Nat} -> {z == qy : Nat} -> P.Yes(tt(a, b, qx, qy)) -> P.Yes(g),
    kr: {u == rx : Nat} -> {z == ry : Nat} -> P.Yes(tt(a, b, rx, ry)) -> P.Yes(g)) -> P.Yes(g):
  match d:
    case Inl{+e}:
      kp(A.eq_of_is_eq(u, px, P.and_l(Nat.is_eq(u, px), Nat.is_eq(z, py), e)),
        A.eq_of_is_eq(z, py, P.and_r(Nat.is_eq(u, px), Nat.is_eq(z, py), e)))
    case Inr{f}:
      match f:
        case Inl{+e}:
          kq(A.eq_of_is_eq(u, qx, P.and_l(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)),
            A.eq_of_is_eq(z, qy, P.and_r(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)),
            (%%A.eq_of_is_eq(z, qy, P.and_r(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)) : P.Yes(tt(a, b, qx, _))
             %%A.eq_of_is_eq(u, qx, P.and_l(Nat.is_eq(u, qx), Nat.is_eq(z, qy), e)) : P.Yes(tt(a, b, _, z))
             t))
        case Inr{+e}:
          kr(A.eq_of_is_eq(u, rx, P.and_l(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)),
            A.eq_of_is_eq(z, ry, P.and_r(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)),
            (%%A.eq_of_is_eq(z, ry, P.and_r(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)) : P.Yes(tt(a, b, rx, _))
             %%A.eq_of_is_eq(u, rx, P.and_l(Nat.is_eq(u, rx), Nat.is_eq(z, ry), e)) : P.Yes(tt(a, b, _, z))
             t))

def or3_e(a: Bool, b: Bool, -c: Bool, e: P.Yes(Bool.or(a, Bool.or(b, c)))) ->
    P.Yes(a) | (P.Yes(b) | P.Yes(c)):
  match a:
    case False{}:
      Inr{or_e(b, c, e)}
    case True{}:
      Inl{{==}}

# A route over the ports that starts on a port reached from p ends on one,
# so the smelter is fed from p.
def walk(rest: +List<At>, +mx: Nat, +my: Nat, %(S6)s, +v: Stop, +x: Nat, +y: Nat,
    +ex: {x == sel(v, px, qx, rx) : Nat}, +ey: {y == sel(v, py, qy, ry) : Nat},
    +i: P.Yes(near(v, %(P6)s)),
    +w: P.Yes(path3(rest, %(P6)s, mx, my, x, y))) -> P.Yes(fed(mx, my, %(P6)s)):
  match rest:
    case Nil{}:
      last(v, mx, my, %(P6)s, i,
        (%%ey : P.Yes(tm(mx, my, sel(v, px, qx, rx), _))
         %%ex : P.Yes(tm(mx, my, _, y))
         w))
    case +p <> +more:
      which(fed(mx, my, %(P6)s), sel(v, px, qx, rx), sel(v, py, qy, ry), %(U)s, %(Z)s, %(P6)s,
        or3_e(eq2(%(U)s, %(Z)s, px, py), eq2(%(U)s, %(Z)s, qx, qy), eq2(%(U)s, %(Z)s, rx, ry),
          P.and_l(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s),
            P.and_r(tt(x, y, %(U)s, %(Z)s),
              Bool.and(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s)), w))),
        (%%ey : P.Yes(tt(sel(v, px, qx, rx), _, %(U)s, %(Z)s))
         %%ex : P.Yes(tt(_, y, %(U)s, %(Z)s))
         P.and_l(tt(x, y, %(U)s, %(Z)s),
           Bool.and(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s)), w)),
        e1 => e2 => walk(more, mx, my, %(P6)s, First{}, %(U)s, %(Z)s, e1, e2, {==},
          P.and_r(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s),
            P.and_r(tt(x, y, %(U)s, %(Z)s),
              Bool.and(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s)), w))),
        e1 => e2 => t => walk(more, mx, my, %(P6)s, Second{}, %(U)s, %(Z)s, e1, e2,
          step_q(v, %(P6)s, i, t),
          P.and_r(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s),
            P.and_r(tt(x, y, %(U)s, %(Z)s),
              Bool.and(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s)), w))),
        e1 => e2 => t => walk(more, mx, my, %(P6)s, Third{}, %(U)s, %(Z)s, e1, e2,
          step_r(v, %(P6)s, i, t),
          P.and_r(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s),
            P.and_r(tt(x, y, %(U)s, %(Z)s),
              Bool.and(is3(%(U)s, %(Z)s, %(P6)s), path3(more, %(P6)s, mx, my, %(U)s, %(Z)s)), w))))
''' % dict(S6=S6, P6=P6, U=U, Z=Z))
for k in 'cso':
    o6 = ', '.join(ORD[k])
    px, py = ORD[k][0], ORD[k][1]
    out.append('''def found_%(k)s(rs: +List<+List<At>>, %(CTX_SIG)s,
    +mx: Nat, +my: Nat, e: P.Yes(finds(rs, ps, mx, my, %(px)s, %(py)s))) ->
    P.Yes(fed(mx, my, %(o6)s)):
  match rs:
    case Nil{}:
      Empty.absurd(P.Yes(fed(mx, my, %(o6)s)), A.false_true(e))
    case +r <> +more:
      either(fed(mx, my, %(o6)s), path(r, ps, mx, my, %(px)s, %(py)s), finds(more, ps, mx, my, %(px)s, %(py)s),
        or_e(path(r, ps, mx, my, %(px)s, %(py)s), finds(more, ps, mx, my, %(px)s, %(py)s), e),
        w => walk(r, mx, my, %(o6)s, First{}, %(px)s, %(py)s, {==}, {==}, {==},
          narrow_%(k)s(r, %(CTX)s, mx, my, %(px)s, %(py)s, w)),
        f => found_%(k)s(more, %(CTX)s, mx, my, f))
''' % dict(k=k, CTX_SIG=CTX_SIG, CTX=CTX, o6=o6, px=px, py=py))
MX, MY = 'P.pos(P.X{}, m)', 'P.pos(P.Y{}, m)'
def fnd(k): return 'finds(rs, ps, %s, %s, %s, %s)' % (MX, MY, ORD[k][0], ORD[k][1])
def fd(k): return 'fed(%s, %s, %s)' % (MX, MY, ', '.join(ORD[k]))
out.append('''# With at most three tiles that move items, a smelter joined to each port by
# a route touches a port joined to that port.
def feds_of(+rs: +List<+List<At>>, %s,
    +m: Game.Tile, +e: P.Yes(served1(rs, ps, m, c, s, o))) ->
    P.Yes(feds(%s, %s, %s)):
  P.and_i(%s, Bool.and(%s, %s),
    found_c(rs, %s, %s, %s, P.and_l(%s, Bool.and(%s, %s), e)),
    P.and_i(%s, %s,
      found_s(rs, %s, %s, %s, P.and_l(%s, %s, P.and_r(%s, Bool.and(%s, %s), e))),
      found_o(rs, %s, %s, %s, P.and_r(%s, %s, P.and_r(%s, Bool.and(%s, %s), e)))))
''' % (CTX_SIG, MX, MY, ', '.join(ORD['c']), fd('c'), fd('s'), fd('o'),
       CTX, MX, MY, fnd('c'), fnd('s'), fnd('o'), fd('s'), fd('o'),
       CTX, MX, MY, fnd('s'), fnd('o'), fnd('c'), fnd('s'), fnd('o'),
       CTX, MX, MY, fnd('s'), fnd('o'), fnd('c'), fnd('s'), fnd('o')))
open('routes.bend', 'w').write('\n'.join(out))
