B=["Smelter","Node","Conveyor","Titanium","Armored","Plastanium","Junction","Bridge","Phase","Sorter","Inverted","Router","Distributor","Overflow","Underflow","Unloader","Driver","Void"]
o='''
# ---- What the tables say of one seat ----

def SeatHas(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>) -> Data:
  M.Both(G.Yes(G.has_no(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p)))), M.Both(G.Yes(G.cover_all(G.js_of(p), G.cells_of(g), G.size_of(p), G.at_of(p))), G.Yes(G.paths(G.js_of(p), G.js_of(p), f))))

def seat_has(ps: +List<G.Seat>, +p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, w: S.SeatIn(ps, p), +h: G.Yes(G.seats_ok(ps, g, f))) -> SeatHas(p, g, f):
  match ps w:
    case Nil{} w:
      Empty.absurd(SeatHas(p, g, f), w)
    case Con{+q, +r} Inl{e}:
      +a = {G.has_no(G.js_of(q), G.number_of(G.cells_of(g), G.at_of(q))) : Bool}
      +b = {G.cover_all(G.js_of(q), G.cells_of(g), G.size_of(q), G.at_of(q)) : Bool}
      +c = {G.paths(G.js_of(q), G.js_of(q), f) : Bool}
      +u = {S.both_l(a && (b && c), G.seats_ok(r, g, f), h) : G.Yes(a && (b && c))}
      (%e : SeatHas(_, g, f)
        (S.both_l(a, b && c, u), (S.both_l(b, c, S.both_r(a, b && c, u)), S.both_r(b, c, S.both_r(a, b && c, u)))))
    case Con{+q, +r} Inr{v}:
      seat_has(r, p, g, f, v, S.both_r(G.has_no(G.js_of(q), G.number_of(G.cells_of(g), G.at_of(q))) && (G.cover_all(G.js_of(q), G.cells_of(g), G.size_of(q), G.at_of(q)) && G.paths(G.js_of(q), G.js_of(q), f)), G.seats_ok(r, g, f), h))

# All of js are the number a.
def all_num(js: +List<Nat>, +a: Nat) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{+j, r}:
      Nat.is_eq(a, j) && all_num(r, a)

def all_num_at(js: +List<Nat>, +a: Nat, +j: Nat, +h: G.Yes(all_num(js, a)), +m: G.Yes(G.has_no(js, j))) -> {a == j : Nat}:
  match js:
    case Nil{}:
      S.false_yes({a == j : Nat}, m)
    case Con{+k, +r}:
      S.either(Nat.is_eq(k, j), G.has_no(r, j), {a == j : Nat}, m, +e => (%S.num_true(k, j, e) : {a == _ : Nat}
        S.num_true(a, k, S.both_l(Nat.is_eq(a, k), all_num(r, a), h))), +e => all_num_at(r, a, j, S.both_r(Nat.is_eq(a, k), all_num(r, a), h), e))

# A seat is one tile, or it is for a block of size 2.
def ones(ps: +List<G.Seat>, +cs: +List<G.Cell>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (all_num(G.js_of(p), G.number_of(cs, G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)) && ones(r, cs)

def ones_at(ps: +List<G.Seat>, +p: G.Seat, +cs: +List<G.Cell>, w: S.SeatIn(ps, p), +h: G.Yes(ones(ps, cs))) -> G.Yes(all_num(G.js_of(p), G.number_of(cs, G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)):
  match ps w:
    case Nil{} w:
      Empty.absurd(G.Yes(all_num(G.js_of(p), G.number_of(cs, G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)), w)
    case Con{+q, +r} Inl{e}:
      (%e : G.Yes(all_num(G.js_of(_), G.number_of(cs, G.at_of(_))) || Nat.is_eq(G.size_of(_), 2n))
        S.both_l(all_num(G.js_of(q), G.number_of(cs, G.at_of(q))) || Nat.is_eq(G.size_of(q), 2n), ones(r, cs), h))
    case Con{+q, +r} Inr{v}:
      ones_at(r, p, cs, v, S.both_r(all_num(G.js_of(q), G.number_of(cs, G.at_of(q))) || Nat.is_eq(G.size_of(q), 2n), ones(r, cs), h))

# ---- Its number ----

def num_of(t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat) -> Nat:
  match t:
    case B.Tile{b, +x, +y, r, i, to, ls}:
      G.cell_no(G.cells_of(g), lx, ly, x, y, 0n)

def num_low(+cs: +List<G.Cell>, +lx: Nat, +ly: Nat, c: G.Cell) -> {G.cell_no(cs, lx, ly, G.sx(lx, c), G.sy(ly, c), 0n) == G.number_of(cs, c) : Nat}:
  match c:
    case G.Cell{+i, +j}:
      S.no_low(cs, lx, ly, i, j, 0n)

def num_sits(t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +c: G.Cell, h: Sits(t, lx, ly, c)) -> {num_of(t, g, lx, ly) == G.number_of(G.cells_of(g), c) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, i, to, ls}:
      (hx, hy) = h
      %Equal.sym(Nat, x, G.sx(lx, c), hx) : {G.cell_no(G.cells_of(g), lx, ly, _, y, 0n) == G.number_of(G.cells_of(g), c) : Nat}
      %Equal.sym(Nat, y, G.sy(ly, c), hy) : {G.cell_no(G.cells_of(g), lx, ly, G.sx(lx, c), _, 0n) == G.number_of(G.cells_of(g), c) : Nat}
      num_low(G.cells_of(g), lx, ly, c)

def spot_num(t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat) -> {W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, True{})) == num_of(t, g, lx, ly) : Nat}:
  match t:
    case B.Tile{b, +x, +y, r, i, None{}, ls}:
      {==}
    case B.Tile{b, +x, +y, r, i, Some{l}, ls}:
      {==}

# The stop on the strip of a stop at an own block that is no smelter.
def at_own(+t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +d: Game.Rot, +n: Nat) -> K.Stop:
  K.At{num_of(t, g, lx, ly), W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}

def stop_own(+ts: +List<B.Tile>, +m: Nat, +i: Nat, +d: Game.Rot, +n: Nat, +t: B.Tile, +g: G.Frame, +lx: Nat, +ly: Nat, +e: C.At(ts, i, t), +lt: M.Yes(Nat.is_lt(i, m)), +no: {W.is_oven(B.block_of(t)) == False{} : Bool}) -> {W.stop(g, lx, ly, ts, m, C.Stop{i, d, n}) == at_own(t, g, lx, ly, d, n) : K.Stop}:
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, i), Some{t}, e) : {W.stop_in(_, Nat.is_lt(i, m), g, lx, ly, d, n) == at_own(t, g, lx, ly, d, n) : K.Stop}
  %Equal.sym(Bool, Nat.is_lt(i, m), True{}, lt) : {W.stop_in(Some{t}, _, g, lx, ly, d, n) == at_own(t, g, lx, ly, d, n) : K.Stop}
  %Equal.sym(Bool, W.is_oven(B.block_of(t)), False{}, no) : {W.stop_if(_, W.no_of(G.ovens_of(g), lx, ly, W.spot_of(Some{t}, True{})), K.At{W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, True{})), W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}) == at_own(t, g, lx, ly, d, n) : K.Stop}
  %Equal.sym(Nat, W.no_of(G.cells_of(g), lx, ly, W.spot_of(Some{t}, True{})), num_of(t, g, lx, ly), spot_num(t, g, lx, ly)) : {K.At{_, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n} == at_own(t, g, lx, ly, d, n) : K.Stop}
  {==}

# ---- Within a block ----

def east_is(d: Game.Rot, n: Nat, h: M.Yes(K.east(d, n))) -> M.Both({Game.East{} == d : Game.Rot}, {0n == n : Nat}):
  match d n:
    case Game.East{} 0n:
      ({==}, {==})
    case Game.East{} 1n+m:
      S.false_yes(M.Both({Game.East{} == Game.East{} : Game.Rot}, {0n == 1n+m : Nat}), h)
    case Game.North{} n:
      S.false_yes(M.Both({Game.East{} == Game.North{} : Game.Rot}, {0n == n : Nat}), h)
    case Game.West{} n:
      S.false_yes(M.Both({Game.East{} == Game.West{} : Game.Rot}, {0n == n : Nat}), h)
    case Game.South{} n:
      S.false_yes(M.Both({Game.East{} == Game.South{} : Game.Rot}, {0n == n : Nat}), h)

# A block of size 2 that is no smelter is a distributor.
def Large(+t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +d: Game.Rot, +n: Nat) -> Data:
  M.Both({W.kind(t, k, g, lx, ly, ts, m) == K.Hub{} : K.K}, M.Both({W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)) == Game.East{} : Game.Rot}, {0n == n : Nat}))

def large(t: B.Tile, +k: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +d: Game.Rot, +n: Nat, +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +z: M.Yes(Nat.is_eq(B.size(B.block_of(t)), 2n)), +p: M.Yes(I.poised(B.block_of(t), d, n))) -> Large(t, k, g, lx, ly, ts, m, d, n):
  match t:
    case B.Tile{b, +x, +y, +r, +i, +to, +ls}:
      match b:
'''
for b in B:
    T=f"B.Tile{{B.{b}{{}}, x, y, r, i, to, ls}}"
    if b=="Distributor": p="({==}, ({==}, S.snd({Game.East{} == d : Game.Rot}, {0n == n : Nat}, east_is(d, n, p))))"
    elif b=="Smelter": p=f"S.false_yes(Large({T}, k, g, lx, ly, ts, m, d, n), Equal.sym(Bool, True{{}}, False{{}}, no))"
    else: p=f"S.false_yes(Large({T}, k, g, lx, ly, ts, m, d, n), z)"
    o+=f"        case B.{b}{{}}:\n          {p}\n"
o+='''
def within_big(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +d: Game.Rot, +n: Nat, +q: K.K, +a: R.Are(js, vs, q), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k)),
    +hub: {q == K.Hub{} : K.K}, +e: {d == Game.East{} : Game.Rot}, +z: {0n == n : Nat}) -> R.Carry(i, f, vs, K.At{j, d, n}, K.At{k, d, n}):
  %z : R.Carry(i, f, vs, K.At{j, d, _}, K.At{k, d, _})
  %Equal.sym(Game.Rot, d, Game.East{}, e) : R.Carry(i, f, vs, K.At{j, _, 0n}, K.At{k, _, 0n})
  R.hubs(i, f, vs, js, j, k, (%hub : R.Are(js, vs, _)
    a), h, mj, mk)

# An item that is in the block at one of its tiles is there at each.
def within(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +p: G.Seat, +j: Nat, +k: Nat, +t: B.Tile, +at: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +m: Nat, +d: Game.Rot, +n: Nat,
    +one: G.Yes(all_num(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p))) || Nat.is_eq(G.size_of(p), 2n)), +has: SeatHas(p, g, f), +a: R.Are(G.js_of(p), vs, W.kind(t, at, g, lx, ly, ts, m)), +no: {W.is_oven(B.block_of(t)) == False{} : Bool}, +z: {B.size(B.block_of(t)) == G.size_of(p) : Nat},
    +po: M.Yes(I.poised(B.block_of(t), d, n)), +mj: G.Yes(G.has_no(G.js_of(p), j)), +mk: G.Yes(G.has_no(G.js_of(p), k))) ->
    R.Carry(i, f, vs, K.At{j, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}, K.At{k, W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)), n}):
  +dd = {W.dir_if(W.steers(B.block_of(t)), G.tn(G.turn_of(g), d)) : Game.Rot}
  +c = {G.number_of(G.cells_of(g), G.at_of(p)) : Nat}
  +y1 = {G.Yes(G.cover_all(G.js_of(p), G.cells_of(g), G.size_of(p), G.at_of(p))) : Data}
  S.either(all_num(G.js_of(p), c), Nat.is_eq(G.size_of(p), 2n), R.Carry(i, f, vs, K.At{j, dd, n}, K.At{k, dd, n}), one,
    +e => (%all_num_at(G.js_of(p), c, j, e, mj) : R.Carry(i, f, vs, K.At{_, dd, n}, K.At{k, dd, n})
      (%all_num_at(G.js_of(p), c, k, e, mk) : R.Carry(i, f, vs, K.At{c, dd, n}, K.At{_, dd, n})
        R.stay(i, f, vs, K.At{c, dd, n}))),
    +e => within_large(i, f, vs, G.js_of(p), j, k, dd, n, W.kind(t, at, g, lx, ly, ts, m), a, paths_of(p, g, f, has), mj, mk, large(t, at, g, lx, ly, ts, m, d, n, no, (%Equal.sym(Nat, B.size(B.block_of(t)), G.size_of(p), z) : M.Yes(Nat.is_eq(_, 2n))
      e), po)))
'''
o=o.replace("  +y1 = {G.Yes(G.cover_all(G.js_of(p), G.cells_of(g), G.size_of(p), G.at_of(p))) : Data}\n","")
o=o.replace("# An item that is in the block at one of its tiles is there at each.",'''def within_large(+i: K.Item, +f: +List<K.Sides>, +vs: +List<V.View>, +js: +List<Nat>, +j: Nat, +k: Nat, +d: Game.Rot, +n: Nat, +q: K.K, +a: R.Are(js, vs, q), +h: G.Yes(G.paths(js, js, f)), +mj: G.Yes(G.has_no(js, j)), +mk: G.Yes(G.has_no(js, k)),
    l: M.Both({q == K.Hub{} : K.K}, M.Both({d == Game.East{} : Game.Rot}, {0n == n : Nat}))) -> R.Carry(i, f, vs, K.At{j, d, n}, K.At{k, d, n}):
  (hub, r) = l
  (e, z) = r
  within_big(i, f, vs, js, j, k, d, n, q, a, h, mj, mk, hub, e, z)

def paths_of(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, h: SeatHas(p, g, f)) -> G.Yes(G.paths(G.js_of(p), G.js_of(p), f)):
  (a, r) = h
  (b, c) = r
  c

def covers_of(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, h: SeatHas(p, g, f)) -> G.Yes(G.cover_all(G.js_of(p), G.cells_of(g), G.size_of(p), G.at_of(p))):
  (a, r) = h
  (b, c) = r
  b

def number_in(+p: G.Seat, +g: G.Frame, +f: +List<K.Sides>, h: SeatHas(p, g, f)) -> G.Yes(G.has_no(G.js_of(p), G.number_of(G.cells_of(g), G.at_of(p)))):
  (a, r) = h
  a

# An item that is in the block at one of its tiles is there at each.''')
f='model/LastStand.bend'; s=open(f).read()
i=s.find("\n# ---- What the tables say of one seat")
if i>=0: s=s[:i]
if "LastGive" not in s: s=s.replace("import ./LastPlace.bend as G\n","import ./LastGive.bend as I\nimport ./LastPlace.bend as G\n",1)
open(f,'w').write(s+o)
