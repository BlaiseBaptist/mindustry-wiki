S='/tmp/claude-0/s/185001171811/scratchpad/'
s=open(S+'FloorGround.base').read()
BL="Factory{mk} Node{} Large{} Conveyor{} Titanium{} Armored{} Plastanium{} Junction{} Bridge{} Phase{} Sorter{} Inverted{} Router{} Distributor{} Overflow{} Underflow{} Unloader{} Driver{} Void{}".split()
s+='''
# ---- A stretch of tiles ----

def on_i(i: Nat, x: Nat, s: Nat, +a: Yes(Nat.is_le(x, i)), +b: Yes(Nat.is_lt(i, Nat.add(x, s)))) -> Yes(R.on(i, x, s)):
  match i x s:
    case 0n 0n 0n:
      b
    case 0n 0n 1n+q:
      {==}
    case 0n 1n+p s:
      a
    case 1n++k 0n 0n:
      b
    case 1n++k 0n 1n+q:
      on_i(k, 0n, q, A.zero_le(k), b)
    case 1n++k 1n+p s:
      on_i(k, p, s, a, b)

def max_lt(a: Nat, b: Nat, m: Nat, +x: Yes(Nat.is_lt(a, m)), +y: Yes(Nat.is_lt(b, m))) -> Yes(Nat.is_lt(Nat.max(a, b), m)):
  match a b m:
    case 0n b m:
      y
    case 1n+p 0n m:
      x
    case 1n++p 1n++q 0n:
      Empty.absurd(Yes(Nat.is_lt(Nat.max(1n+p, 1n+q), 0n)), A.not_lt_zero(1n+p, x))
    case 1n+p 1n+q 1n+n:
      max_lt(p, q, n, x, y)

# Two stretches that share a place share the later start.
def share_on(+a: Nat, sa: Nat, +b: Nat, sb: Nat, +pa: Yes(Nat.is_lt(0n, sa)), +pb: Yes(Nat.is_lt(0n, sb)), +h: Yes(R.share(a, sa, b, sb))) -> M.Both(Yes(R.on(Nat.max(a, b), a, sa)), Yes(R.on(Nat.max(a, b), b, sb))):
  match sa sb:
    case 0n +sb:
      Empty.absurd(M.Both(Yes(R.on(Nat.max(a, b), a, 0n)), Yes(R.on(Nat.max(a, b), b, sb))), M.clash(pa))
    case 1n++p 0n:
      Empty.absurd(M.Both(Yes(R.on(Nat.max(a, b), a, 1n+p)), Yes(R.on(Nat.max(a, b), b, 0n))), M.clash(pb))
    case 1n++p 1n++q:
      +m = {Nat.max(a, b) : Nat}
      +x = {R.and_l(Nat.is_lt(a, Nat.add(b, 1n+q)), Nat.is_lt(b, Nat.add(a, 1n+p)), h) : Yes(Nat.is_lt(a, Nat.add(b, 1n+q)))}
      +y = {R.and_r(Nat.is_lt(a, Nat.add(b, 1n+q)), Nat.is_lt(b, Nat.add(a, 1n+p)), h) : Yes(Nat.is_lt(b, Nat.add(a, 1n+p)))}
      (on_i(m, a, 1n+p, max_a(a, b), max_lt(a, b, Nat.add(a, 1n+p), T.past(a, p), y)), on_i(m, b, 1n+q, max_b(a, b), max_lt(a, b, Nat.add(b, 1n+q), x, T.past(b, q))))

# ---- Touching ----

# GenBlocks.touching, from the corners and the sides.
def way(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat) -> Maybe<&2, Game.Rot>:
  +ox = {Bool.and(Nat.is_lt(x, Nat.add(p, t)), Nat.is_lt(p, Nat.add(x, s))) : Bool}
  +oy = {Bool.and(Nat.is_lt(y, Nat.add(q, t)), Nat.is_lt(q, Nat.add(y, s))) : Bool}
  M.toward(Bool.and(oy, Nat.is_eq(p, Nat.add(x, s))), Bool.and(ox, Nat.is_eq(q, Nat.add(y, s))), Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)), Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)))

def toward_e(e: Bool, n: Bool, w: Bool, s: Bool, y: Yes(B.is_side(M.toward(e, n, w, s)))) -> Yes(Bool.or(e, Bool.or(n, Bool.or(w, s)))):
  match e n w s:
    case True{} n w s:
      {==}
    case False{} True{} w s:
      {==}
    case False{} False{} True{} s:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      y

# ax, ay, sa touches g on some side: a tile of the first lies beside g.
def Meet(+ax: Nat, +ay: Nat, +sa: Nat, +g: T.Cell, +s: Nat) -> Data:
  Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.covers(R.Sq{ax, ay, sa}, c)), Yes(T.beside(g, s, c)))>

def last_on(+a: Nat, sa: Nat, +pa: Yes(Nat.is_lt(0n, sa)), +b: Nat, e: Yes(Nat.is_eq(b, Nat.add(a, sa)))) -> Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, a, sa)), Yes(T.next(i, b)))>:
  match sa:
    case 0n:
      Empty.absurd(Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, a, 0n)), Yes(T.next(i, b)))>, M.clash(pa))
    case 1n++p:
      (Nat.add(a, p), (on_i(Nat.add(a, p), a, 1n+p, A.le_add_r(a, p), A.add_lt_add_l(a, p, 1n+p, A.lt_succ(p))),
        (%A.add_succ(a, p) : Yes(Nat.is_eq(_, b)); %Equal.sym(Nat, b, Nat.add(a, 1n+p), A.eq_of_is_eq(b, Nat.add(a, 1n+p), e)) : Yes(Nat.is_eq(Nat.add(a, 1n+p), _)); A.is_eq_refl(Nat.add(a, 1n+p)))))

def first_on(+a: Nat, sa: Nat, +pa: Yes(Nat.is_lt(0n, sa))) -> Yes(R.on(a, a, sa)):
  match sa:
    case 0n:
      Empty.absurd(Yes(R.on(a, a, 0n)), M.clash(pa))
    case 1n++p:
      on_i(a, a, 1n+p, A.le_refl(a), T.past(a, p))

def eq_flip(+a: Nat, +b: Nat, e: Yes(Nat.is_eq(a, b))) -> Yes(Nat.is_eq(b, a)):
  %Equal.sym(Nat, a, b, A.eq_of_is_eq(a, b, e)) : Yes(Nat.is_eq(b, _))
  A.is_eq_refl(b)

# i lies beside g's columns, m on a row of g.
def by_col(+i: Nat, +m: Nat, +x: Nat, +y: Nat, +s: Nat, a: Yes(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s)))), b: Yes(R.on(m, y, s))) -> Yes(T.beside(T.Cell{x, y}, s, T.Cell{i, m})):
  T.or_l(Bool.and(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s))), R.on(m, y, s)), Bool.and(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s))), R.on(i, x, s)),
    R.and_i(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s))), R.on(m, y, s), a, b))

def by_row(+i: Nat, +m: Nat, +x: Nat, +y: Nat, +s: Nat, a: Yes(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s)))), b: Yes(R.on(i, x, s))) -> Yes(T.beside(T.Cell{x, y}, s, T.Cell{i, m})):
  T.or_r(Bool.and(Bool.or(T.next(i, x), Nat.is_eq(i, Nat.add(x, s))), R.on(m, y, s)), Bool.and(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s))), R.on(i, x, s)),
    R.and_i(Bool.or(T.next(m, y), Nat.is_eq(m, Nat.add(y, s))), R.on(i, x, s), a, b))

def way_meet(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), h: Yes(B.is_side(way(x, y, s, p, q, t)))) -> Meet(x, y, s, T.Cell{p, q}, t):
  +ox = {R.share(x, s, p, t) : Bool}
  +oy = {R.share(y, s, q, t) : Bool}
  +e = {Bool.and(oy, Nat.is_eq(p, Nat.add(x, s))) : Bool}
  +n = {Bool.and(ox, Nat.is_eq(q, Nat.add(y, s))) : Bool}
  +w = {Bool.and(oy, Nat.is_eq(Nat.add(p, t), x)) : Bool}
  +z = {Bool.and(ox, Nat.is_eq(Nat.add(q, t), y)) : Bool}
  T.either(e, Bool.or(n, Bool.or(w, z)), Meet(x, y, s, T.Cell{p, q}, t), toward_e(e, n, w, z, h),
    +a => meet_e(x, y, s, p, q, t, ps, pt, share_on(y, s, q, t, ps, pt, R.and_l(oy, Nat.is_eq(p, Nat.add(x, s)), a)), last_on(x, s, ps, p, R.and_r(oy, Nat.is_eq(p, Nat.add(x, s)), a))),
    b => T.either(n, Bool.or(w, z), Meet(x, y, s, T.Cell{p, q}, t), b,
      +a => meet_n(x, y, s, p, q, t, ps, pt, share_on(x, s, p, t, ps, pt, R.and_l(ox, Nat.is_eq(q, Nat.add(y, s)), a)), last_on(y, s, ps, q, R.and_r(ox, Nat.is_eq(q, Nat.add(y, s)), a))),
      c => T.either(w, z, Meet(x, y, s, T.Cell{p, q}, t), c,
        +a => meet_w(x, y, s, p, q, t, ps, pt, share_on(y, s, q, t, ps, pt, R.and_l(oy, Nat.is_eq(Nat.add(p, t), x), a)), R.and_r(oy, Nat.is_eq(Nat.add(p, t), x), a)),
        +a => meet_s(x, y, s, p, q, t, ps, pt, share_on(x, s, p, t, ps, pt, R.and_l(ox, Nat.is_eq(Nat.add(q, t), y), a)), R.and_r(ox, Nat.is_eq(Nat.add(q, t), y), a)))))

# ---- Moving a touch to the corner ----

def eq_shift2(l: Nat, x: Nat, y: Nat, +s: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(l, y))) -> {Nat.is_eq(Nat.add(y, s), x) == Nat.is_eq(Nat.add(Nat.sub(y, l), s), Nat.sub(x, l)) : Bool}:
  match l x y:
    case 0n +x +y:
      %T.sub_zero(x) : {Nat.is_eq(Nat.add(y, s), x) == Nat.is_eq(Nat.add(Nat.sub(y, 0n), s), _) : Bool}
      %T.sub_zero(y) : {Nat.is_eq(Nat.add(y, s), x) == Nat.is_eq(Nat.add(_, s), x) : Bool}
      {==}
    case 1n++p 0n +y:
      Empty.absurd({Nat.is_eq(Nat.add(y, s), 0n) == Nat.is_eq(Nat.add(Nat.sub(y, 1n+p), s), Nat.sub(0n, 1n+p)) : Bool}, M.clash(a))
    case 1n++p 1n++q 0n:
      Empty.absurd({Nat.is_eq(Nat.add(0n, s), 1n+q) == Nat.is_eq(Nat.add(Nat.sub(0n, 1n+p), s), Nat.sub(1n+q, 1n+p)) : Bool}, M.clash(b))
    case 1n+p 1n+q 1n+r:
      eq_shift2(p, q, r, s, a, b)

def way_shift(+l: Nat, +o: Nat, +x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(o, y)), +c: Yes(Nat.is_le(l, p)), +d: Yes(Nat.is_le(o, q))) ->
    {way(x, y, s, p, q, t) == way(Nat.sub(x, l), Nat.sub(y, o), s, Nat.sub(p, l), Nat.sub(q, o), t) : Maybe<&2, Game.Rot>}:
@WAY@
  {==}

# ---- A block of the print beside a machine ----

def port_pos(b: G.Block, y: Yes(L.is_port(b))) -> Yes(Nat.is_lt(0n, G.size(b))):
  match b:
'''
for b in BL:
    s+=f"    case G.{b}:\n      "+("Empty.absurd(Yes(Nat.is_lt(0n, G.maker_size(mk))), M.clash(y))" if b[0]=='F' else "{==}")+"\n"
s+='''
def box_l(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +h: Yes(within(b, x, y, s))) -> Yes(Nat.is_le(left(b), x)):
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      R.and_l(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1), R.and_l(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h))

def box_b(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +h: Yes(within(b, x, y, s))) -> Yes(Nat.is_le(low(b), y)):
  match b:
    case B.Bounds{+x0, +y0, +x1, +y1}:
      R.and_l(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1), R.and_r(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h))

def tile_side(t: G.Tile) -> Nat:
  G.size(G.block_of(t))

# A tile of the squares os lies beside the tile t.
def Near(+os: +List<R.Sq>, +g: T.Cell, +s: Nat) -> Data:
  Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.held(os, c)), Yes(T.beside(g, s, c)))>

def covers_sq(b: B.Bounds, q: G.Tile) -> R.Sq:
  sq(b, q)

def touch_meet(b: B.Bounds, q: G.Tile, t: G.Tile, +iq: Yes(in_box(b, q)), +it: Yes(in_box(b, t)), +pq: Yes(Nat.is_lt(0n, tile_side(q))), +pt: Yes(Nat.is_lt(0n, tile_side(t))), h: Yes(B.is_side(G.touching(moved(q), moved(t))))) ->
    Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.covers(sq(b, q), c)), Yes(T.beside(corner(b, t), tile_side(t), c)))>:
  match b q t:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +x, +y, rot, item, to, links} G.Tile{+k2, +p2, +q2, rot2, item2, to2, links2}:
      +bb = {B.Bounds{x0, y0, x1, y1} : B.Bounds}
      way_meet(Nat.sub(x, x0), Nat.sub(y, y0), G.size(k), Nat.sub(p2, x0), Nat.sub(q2, y0), G.size(k2), pq, pt,
        (%way_shift(x0, y0, x, y, G.size(k), p2, q2, G.size(k2), box_l(bb, x, y, G.size(k), iq), box_b(bb, x, y, G.size(k), iq), box_l(bb, p2, q2, G.size(k2), it), box_b(bb, p2, q2, G.size(k2), it)) : Yes(B.is_side(_));
         h))

def held_cons(+t: R.Sq, +os: +List<R.Sq>, +c: T.Cell, y: Yes(T.covers(t, c))) -> Yes(T.held(t <> os, c)):
  %Equal.sym(Nat, T.times(t <> os, c), Nat.add(R.bit(T.covers(t, c)), T.times(os, c)), T.times_cons(t, os, c)) : Yes(Nat.is_lt(0n, _))
  T.pos_l(R.bit(T.covers(t, c)), T.times(os, c), T.bit_pos(T.covers(t, c), y))

def held_more(yes: Bool, +t: R.Sq, +os: +List<R.Sq>, +c: T.Cell, +y: Yes(T.held(os, c))) -> Yes(T.held(add_if(yes, t, os), c)):
  match yes:
    case True{}:
      %Equal.sym(Nat, T.times(t <> os, c), Nat.add(R.bit(T.covers(t, c)), T.times(os, c)), T.times_cons(t, os, c)) : Yes(Nat.is_lt(0n, _))
      T.pos_r(R.bit(T.covers(t, c)), T.times(os, c), y)
    case False{}:
      y

def near_more(+yes: Bool, +q: R.Sq, +os: +List<R.Sq>, +g: T.Cell, +s: Nat, n: Near(os, g, s)) -> Near(add_if(yes, q, os), g, s):
  (+c, z) = n
  (a, b) = z
  (c, (held_more(yes, q, os, c, a), b))

def near_first(+q: R.Sq, +os: +List<R.Sq>, +g: T.Cell, +s: Nat, n: Sigma<&2, &2, T.Cell, c => M.Both(Yes(T.covers(q, c)), Yes(T.beside(g, s, c)))>) -> Near(q <> os, g, s):
  (+c, z) = n
  (a, b) = z
  (c, (held_cons(q, os, c, a), b))

def not_or(p: Bool, m: Bool, y: Yes(Bool.not(Bool.or(Bool.not(p), Bool.not(m))))) -> M.Both(Yes(p), Yes(m)):
  match p m:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(Yes(True{}), Yes(False{})), M.clash(y))
    case False{} m:
      Empty.absurd(M.Both(Yes(False{}), Yes(m)), M.clash(y))

def not_and_e(a: Bool, b: Bool, y: Yes(Bool.not(Bool.and(a, b)))) -> Yes(Bool.or(Bool.not(a), Bool.not(b))):
  match a b:
    case True{} b:
      y
    case False{} b:
      {==}

# If some carrying tile of the print touches t, one of its tiles lies beside t.
def port_near(b0: Bool, +b: B.Bounds, +q: G.Tile, +os: +List<R.Sq>, +t: G.Tile, e: {L.is_port(G.block_of(q)) == b0 : Bool}, +iq: Yes(in_box(b, q)), +it: Yes(in_box(b, t)), +pt: Yes(Nat.is_lt(0n, tile_side(t))), y: Yes(b0), h: Yes(B.is_side(G.touching(moved(q), moved(t))))) ->
    Near(add_if(b0, sq(b, q), os), corner(b, t), tile_side(t)):
  match b0:
    case True{}:
      near_first(sq(b, q), os, corner(b, t), tile_side(t), touch_meet(b, q, t, iq, it, port_pos(G.block_of(q), e), pt, h))
    case False{}:
      Empty.absurd(Near(os, corner(b, t), tile_side(t)), M.clash(y))

def near_of(qs: +List<G.Tile>, +b: B.Bounds, +ps: +List<G.Tile>, +t: G.Tile, +i: Yes(all_in(qs, b)), +it: Yes(in_box(b, t)), +pt: Yes(Nat.is_lt(0n, tile_side(t))), n: Yes(Bool.not(V.clear(G.shift(qs), moved(t))))) ->
    Near(picked(qs, Ports{}, ps, b), corner(b, t), tile_side(t)):
  match qs:
    case Nil{}:
      Empty.absurd(Near(Nil{}, corner(b, t), tile_side(t)), M.clash(n))
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +q = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      +m = {V.off_tile(moved(q), moved(t)) : Bool}
      T.either(Bool.not(m), Bool.not(V.clear(G.shift(r), moved(t))), Near(picked(q <> r, Ports{}, ps, b), corner(b, t), tile_side(t)), not_and_e(m, V.clear(G.shift(r), moved(t)), n),
        a => port_go(b, q, picked(r, Ports{}, ps, b), t, R.and_l(in_box(b, q), all_in(r, b), i), it, pt, not_or(L.is_port(k), B.is_side(G.touching(moved(q), moved(t))), a)),
        a => near_more(L.is_port(k), sq(b, q), picked(r, Ports{}, ps, b), corner(b, t), tile_side(t), near_of(r, b, ps, t, R.and_r(in_box(b, q), all_in(r, b), i), it, pt, a)))
'''
# way_shift rewriting chain
V=[("lt","x","p","t","l"),("lt","p","x","s","l"),("lt","y","q","t","o"),("lt","q","y","s","o"),("eq","p","x","s","l"),("eq","q","y","s","o"),("eq2","x","p","t","l"),("eq2","y","q","t","o")]
H={"x":"a","y":"b","p":"c","q":"d"}
def atom(v,sh):
    k,u,w,z,l=v; U=f"Nat.sub({u}, {l})" if sh else u; W=f"Nat.sub({w}, {l})" if sh else w
    return {"lt":f"Nat.is_lt({U}, Nat.add({W}, {z}))","eq":f"Nat.is_eq({U}, Nat.add({W}, {z}))","eq2":f"Nat.is_eq(Nat.add({W}, {z}), {U})"}[k]
def expr(a): return f"M.toward(Bool.and(Bool.and({a[2]}, {a[3]}), {a[4]}), Bool.and(Bool.and({a[0]}, {a[1]}), {a[5]}), Bool.and(Bool.and({a[2]}, {a[3]}), {a[6]}), Bool.and(Bool.and({a[0]}, {a[1]}), {a[7]}))"
out=[]; cur=[atom(v,True) for v in V]
for i,v in enumerate(V):
    k,u,w,z,l=v; hole=list(cur); hole[i]="_"
    out.append(f"  %{ {'lt':'lt_shift','eq':'eq_shift','eq2':'eq_shift2'}[k]}({l}, {u}, {w}, {z}, {H[u]}, {H[w]}) : {{way(x, y, s, p, q, t) == {expr(hole)} : Maybe<&2, Game.Rot>}}")
    cur[i]=atom(v,False)
s=s.replace("@WAY@","\n".join(out))
meet='''
def meet_e(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(y, q), y, s)), Yes(R.on(Nat.max(y, q), q, t))), iz: Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, x, s)), Yes(T.next(i, p)))>) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  (+i, z) = iz
  (c, d) = z
  +m = {Nat.max(y, q) : Nat}
  (T.Cell{i, m}, (R.and_i(R.on(i, x, s), R.on(m, y, s), c, a), by_col(i, m, p, q, t, T.or_l(T.next(i, p), Nat.is_eq(i, Nat.add(p, t)), d), b)))

def meet_w(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(y, q), y, s)), Yes(R.on(Nat.max(y, q), q, t))), e: Yes(Nat.is_eq(Nat.add(p, t), x))) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  +m = {Nat.max(y, q) : Nat}
  (T.Cell{x, m}, (R.and_i(R.on(x, x, s), R.on(m, y, s), first_on(x, s, ps), a), by_col(x, m, p, q, t, T.or_r(T.next(x, p), Nat.is_eq(x, Nat.add(p, t)), eq_flip(Nat.add(p, t), x, e)), b)))

def meet_n(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(x, p), x, s)), Yes(R.on(Nat.max(x, p), p, t))), iz: Sigma<&2, &2, Nat, i => M.Both(Yes(R.on(i, y, s)), Yes(T.next(i, q)))>) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  (+i, z) = iz
  (c, d) = z
  +m = {Nat.max(x, p) : Nat}
  (T.Cell{m, i}, (R.and_i(R.on(m, x, s), R.on(i, y, s), a, c), by_row(m, i, p, q, t, T.or_l(T.next(i, q), Nat.is_eq(i, Nat.add(q, t)), d), b)))

def meet_s(+x: Nat, +y: Nat, +s: Nat, +p: Nat, +q: Nat, +t: Nat, +ps: Yes(Nat.is_lt(0n, s)), +pt: Yes(Nat.is_lt(0n, t)), ab: M.Both(Yes(R.on(Nat.max(x, p), x, s)), Yes(R.on(Nat.max(x, p), p, t))), e: Yes(Nat.is_eq(Nat.add(q, t), y))) -> Meet(x, y, s, T.Cell{p, q}, t):
  (a, b) = ab
  +m = {Nat.max(x, p) : Nat}
  (T.Cell{m, y}, (R.and_i(R.on(m, x, s), R.on(y, y, s), a, first_on(y, s, ps)), by_row(m, y, p, q, t, T.or_r(T.next(y, q), Nat.is_eq(y, Nat.add(q, t)), eq_flip(Nat.add(q, t), y, e)), b)))

def way_meet('''
s=s.replace("\ndef way_meet(",meet,1)
s=s.replace("def near_of(","""def port_go(+b: B.Bounds, +q: G.Tile, +os: +List<R.Sq>, +t: G.Tile, +iq: Yes(in_box(b, q)), +it: Yes(in_box(b, t)), +pt: Yes(Nat.is_lt(0n, tile_side(t))), z: M.Both(Yes(L.is_port(G.block_of(q))), Yes(B.is_side(G.touching(moved(q), moved(t)))))) ->
    Near(add_if(L.is_port(G.block_of(q)), sq(b, q), os), corner(b, t), tile_side(t)):
  (y, h) = z
  port_near(L.is_port(G.block_of(q)), b, q, os, t, {==}, iq, it, pt, y, h)

def near_of(""",1)
open('/home/user/mindustry-wiki/explore/floor/src/FloorGround.src','w').write(s)
