# ---- From one run to every request it covers ----

# top: the largest request, in silicon a second.
def Upto(+q: R.Request, +top: R.Rate) -> Data:
  M.Both(M.Yes(Nat.is_lt(0n, R.num(T.wanted_of(q)))), R.Le(T.wanted_of(q), top))

def coal_use(q: R.Request, +top: R.Rate, +w: R.Le(T.wanted_of(q), top)) -> R.Le(L.use(M.split(q, 0n), M.Coal{}), top):
  match q:
    case R.Request{+w0, c, s}:
      E.share_small(w0, top, 0n, w)

def sand_use(q: R.Request, +top: R.Rate, +w: R.Le(T.wanted_of(q), top)) -> R.Le(L.use(M.split(q, 0n), M.Sand{}), R.scale(2n, top)):
  match q:
    case R.Request{+w0, c, s}:
      R.scale_mono(2n, M.share(w0, 0n), top, E.share_small(w0, top, 0n, w))

def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# Both inlets may bring a rate that is enough: a and b say so.
def offered(+a: Bool, +b: Bool, +x: Bool, +y: Bool, ha: M.Yes(a), hb: M.Yes(b)) -> M.Yes((x || a) && ((y || b) && True{})):
  M.joined(x || a, (y || b) && True{}, or_right(x, a, ha), M.joined(y || b, True{}, or_right(y, b, hb), {==}))

def both_ways(+o: Bool, +h: M.Yes(o)) -> M.Yes(o && (o && True{})):
  M.joined(o, o && True{}, h, M.joined(o, True{}, h, {==}))

type Gate is Data:
  Over{}
  Under{}

def gate(g: Gate) -> B.Block:
  match g:
    case Over{}:
      B.Overflow{}
    case Under{}:
      B.Underflow{}

# ---- Above 2 a second: a plain conveyor carries 4 items ----

# A legal design's inlets bring no more than their blocks carry.
def ins_carried(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, q: R.Request,
  +ok: M.Yes(B.legal(B.Design{B.Layout{w, h, ts}, ins, outs, grid}, q))) -> M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))):
  match q:
    case R.Request{wanted, +cb, +sb}:
      +b = B.bounds(ts)
      +rest = B.outlets_ok(outs, ts, b) && (R.is_le(P.total(ins, M.Coal{}), cb) && (R.is_le(P.total(ins, M.Sand{}), sb) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)))))))
      +i = B.inlets_ok(ins, ts, b)
      +o = B.some_outlet(outs)
      +m = Nat.is_lt(0n, B.smelters(ts))
      M.left(i, rest, M.right(o, i && rest, M.right(m, o && (i && rest), M.right(B.box_ok(b), m && (o && (i && rest)),
        M.right(B.placed(B.Design{B.Layout{w, h, ts}, ins, outs, grid}), B.box_ok(b) && (m && (o && (i && rest))), ok)))))

def halved(+x: Nat, +y: Nat, +h: M.Yes(Nat.is_le(Nat.mul(2n, x), Nat.mul(4n, y)))) -> M.Yes(Nat.is_le(x, Nat.mul(2n, y))):
  Obj.cancel_le(x, Nat.mul(2n, y), 2n, {==},
    (%Equal.sym(Nat, Nat.mul(Nat.mul(2n, y), 2n), Nat.mul(2n, Nat.mul(2n, y)), A.mul_comm(Nat.mul(2n, y), 2n)) : M.Yes(Nat.is_le(Nat.mul(x, 2n), _));
     %A.mul_assoc(2n, 2n, y) : M.Yes(Nat.is_le(Nat.mul(x, 2n), _));
     %A.mul_comm(2n, x) : M.Yes(Nat.is_le(_, Nat.mul(4n, y)));
     h))

def two_at_most(q: R.Request, +h: R.Le(L.use(M.split(q, 0n), M.Sand{}), R.Rate{4n, 0n})) -> R.Le(T.wanted_of(q), R.Rate{2n, 0n}):
  match q:
    case R.Request{R.Rate{+n, +p}, c, s}:
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : M.Yes(Nat.is_le(_, Nat.mul(2n, 1n+p)))
      halved(n, 1n+p, (%A.add_zero(p) : M.Yes(Nat.is_le(Nat.mul(2n, n), Nat.mul(4n, 1n+_)));
        %A.mul_one(Nat.mul(2n, n)) : M.Yes(Nat.is_le(_, Nat.mul(4n, 1n+Nat.add(p, 0n)))); h))

def sand_on_belt(+g: B.Block, +q: R.Request, +r: R.Rate, +t: R.Rate, +ok: M.Yes(L.legal(print(g, M.Sand{}, M.Coal{}, r, t), M.split(q, 0n))),
  +c: M.Yes(R.is_le(r, R.Rate{4n, 0n}))) -> R.Le(T.wanted_of(q), R.Rate{2n, 0n}):
  +d = print(g, M.Sand{}, M.Coal{}, r, t)
  +u = L.use(M.split(q, 0n), M.Sand{})
  +all = P.total(L.inlets(d), M.Sand{})
  +few = B.minimal(B.inlets_of(L.inlets(d), M.Sand{}), u) && Nat.is_le(L.slack(L.inlets(d), M.Sand{}), 1n)
  +en = L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, 0n), M.Coal{}))
  +e = {M.left(R.is_le(u, all), few, M.right(en, R.is_le(u, all) && few, M.right(B.legal(d, M.split(q, 0n)), en && (R.is_le(u, all) && few), ok))) : M.Yes(R.is_le(u, all))}
  +e2 = {(%E.add_none(r) : R.Le(u, _); e) : R.Le(u, r)}
  two_at_most(q, R.trans(u, r, R.Rate{4n, 0n}, e2, c))

def belt_carries(g: Gate, +q: R.Request, +r: R.Rate, +t: R.Rate, +ok: M.Yes(L.legal(print(gate(g), M.Sand{}, M.Coal{}, r, t), M.split(q, 0n)))) -> M.Yes(R.is_le(r, R.Rate{4n, 0n})):
  match g:
    case Over{}:
      M.left(R.is_le(r, R.Rate{4n, 0n}), R.is_le(t, R.Rate{11n, 0n}) && True{},
        ins_carried(3n, 4n, B.tiles_of(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), L.inlets(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}], M.split(q, 0n),
          M.left(B.legal(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), M.split(q, 0n)),
            (L.enough(L.inlets(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), M.Coal{}, L.use(M.split(q, 0n), M.Coal{})) && L.enough(L.inlets(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), M.Sand{}, L.use(M.split(q, 0n), M.Sand{}))), ok)))
    case Under{}:
      M.left(R.is_le(r, R.Rate{4n, 0n}), R.is_le(t, R.Rate{11n, 0n}) && True{},
        ins_carried(3n, 4n, B.tiles_of(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), L.inlets(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}], M.split(q, 0n),
          M.left(B.legal(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), M.split(q, 0n)),
            (L.enough(L.inlets(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), M.Coal{}, L.use(M.split(q, 0n), M.Coal{})) && L.enough(L.inlets(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), M.Sand{}, L.use(M.split(q, 0n), M.Sand{}))), ok)))

#@ over_coal
# Coal at an overflow gate: up to 11/7 silicon a second.
def over_low_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{11n, 6n})) -> Any.Fails(q, print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{22n, 6n}, R.Rate{11n, 6n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{22n, 6n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{11n, 6n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{22n, 6n}) || u0) && ((R.is_le(t, R.Rate{11n, 6n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{22n, 6n}), R.is_le(t, R.Rate{11n, 6n}), sand_use(w, R.Rate{11n, 6n}, y), coal_use(w, R.Rate{11n, 6n}, y))),
              (B.no_luck(), Inl{over_coal_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

#@ under_coal
# Coal at an underflow gate: up to 11/7 silicon a second.
def under_low_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{11n, 6n})) -> Any.Fails(q, print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{22n, 6n}, R.Rate{11n, 6n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{22n, 6n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{11n, 6n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{22n, 6n}) || u0) && ((R.is_le(t, R.Rate{11n, 6n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{22n, 6n}), R.is_le(t, R.Rate{11n, 6n}), sand_use(w, R.Rate{11n, 6n}, y), coal_use(w, R.Rate{11n, 6n}, y))),
              (B.no_luck(), Inl{under_coal_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

#@ over_sand
# Sand at an overflow gate: every request of one or two smelters.
def over_sand_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{3n, 0n})) -> Any.Fails(q, print(B.Overflow{}, M.Coal{}, M.Sand{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Overflow{}, M.Coal{}, M.Sand{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{3n, 0n}, R.Rate{6n, 0n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{3n, 0n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{6n, 0n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{3n, 0n}) || u0) && ((R.is_le(t, R.Rate{6n, 0n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{3n, 0n}), R.is_le(t, R.Rate{6n, 0n}), coal_use(w, R.Rate{3n, 0n}, y), sand_use(w, R.Rate{3n, 0n}, y))),
              (B.no_luck(), Inl{over_sand_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

#@ under_sand
# Sand at an underflow gate: every request of one or two smelters.
def under_sand_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{3n, 0n})) -> Any.Fails(q, print(B.Underflow{}, M.Coal{}, M.Sand{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Underflow{}, M.Coal{}, M.Sand{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{3n, 0n}, R.Rate{6n, 0n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{3n, 0n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{6n, 0n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{3n, 0n}) || u0) && ((R.is_le(t, R.Rate{6n, 0n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{3n, 0n}), R.is_le(t, R.Rate{6n, 0n}), coal_use(w, R.Rate{3n, 0n}, y), sand_use(w, R.Rate{3n, 0n}, y))),
              (B.no_luck(), Inl{under_sand_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

#@ all
# Coal at the gate: no request up to 11/7 silicon a second is met, whatever
# rates r and t the inlets are connected for.
law coal_low:
  for g: Gate
  for +q: R.Request
  for +r: R.Rate
  for +t: R.Rate
  for +h: Upto(q, R.Rate{11n, 6n})
  for w: Rule.works(q, print(gate(g), M.Sand{}, M.Coal{}, r, t), 1n)
  Empty

def coal_low(g, q, r, t, h, w):
  match g:
    case Over{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), 1n, over_low_fails(q, r, t, h), k)
    case Under{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), 1n, under_low_fails(q, r, t, h), k)

# Sand at the gate: no request up to 3 silicon a second is met.
law sand_all:
  for g: Gate
  for +q: R.Request
  for +r: R.Rate
  for +t: R.Rate
  for +h: Upto(q, R.Rate{3n, 0n})
  for w: Rule.works(q, print(gate(g), M.Coal{}, M.Sand{}, r, t), 1n)
  Empty

def sand_all(g, q, r, t, h, w):
  match g:
    case Over{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Overflow{}, M.Coal{}, M.Sand{}, r, t), 1n, over_sand_fails(q, r, t, h), k)
    case Under{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Underflow{}, M.Coal{}, M.Sand{}, r, t), 1n, under_sand_fails(q, r, t, h), k)

# Coal at the gate: a request that is met is at most 2 silicon a second.
law coal_high:
  for +g: Gate
  for +q: R.Request
  for +r: R.Rate
  for +t: R.Rate
  for w: Rule.works(q, print(gate(g), M.Sand{}, M.Coal{}, r, t), 1n)
  R.Le(T.wanted_of(q), R.Rate{2n, 0n})

def coal_high(g, q, r, t, w):
  (+ok, k) = w
  sand_on_belt(gate(g), q, r, t, ok, belt_carries(g, q, r, t, ok))
