p='/home/user/mindustry-wiki/explore/floor/src/FloorGround.src'
s=open(p).read()
i=s.index("# A tile as a square, from the corner of b."); s=s[:i]
BL="Factory{mk} Node{} Large{} Conveyor{} Titanium{} Armored{} Plastanium{} Junction{} Bridge{} Phase{} Sorter{} Inverted{} Router{} Distributor{} Overflow{} Underflow{} Unloader{} Driver{} Void{}".split()
s+='''# A tile as a square, from the corner of b.
def sq(b: B.Bounds, t: G.Tile) -> R.Sq:
  match b t:
    case B.Bounds{x0, y0, x1, y1} G.Tile{k, x, y, rot, item, to, links}:
      R.Sq{Nat.sub(x, x0), Nat.sub(y, y0), G.size(k)}

def corner(b: B.Bounds, t: G.Tile) -> T.Cell:
  match b t:
    case B.Bounds{x0, y0, x1, y1} G.Tile{k, x, y, rot, item, to, links}:
      T.Cell{Nat.sub(x, x0), Nat.sub(y, y0)}

def moved(t: G.Tile) -> G.Tile:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}

type Sort is Data:
  Fed{}
  Nodes{}
  Ports{}

# ps: everything placed, moved as in GenBlocks.site.
def takes(k: Sort, +t: G.Tile, +ps: +List<G.Tile>) -> Bool:
  match k:
    case Fed{}:
      V.fed_one(moved(t), ps)
    case Nodes{}:
      G.is_node(G.block_of(t))
    case Ports{}:
      L.is_port(G.block_of(t))

def add_if(yes: Bool, t: R.Sq, r: +List<R.Sq>) -> +List<R.Sq>:
  match yes:
    case True{}:
      t <> r
    case False{}:
      r

# The squares of the tiles of one kind.
def picked(ts: +List<G.Tile>, +k: Sort, +ps: +List<G.Tile>, +b: B.Bounds) -> +List<R.Sq>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      add_if(takes(k, t, ps), sq(b, t), picked(r, k, ps, b))

# ---- They lie in the box ----

def sq_lies(b: B.Bounds, t: G.Tile, +h: Yes(in_box(b, t))) -> Yes(R.lies(sq(b, t), wide(b), high(b))):
  match b t:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +x, +y, rot, item, to, links}:
      +s = {G.size(k) : Nat}
      +a1 = {Nat.is_le(x0, x) : Bool}
      +a2 = {Nat.is_le(Nat.add(x, s), x1) : Bool}
      +a3 = {Nat.is_le(y0, y) : Bool}
      +a4 = {Nat.is_le(Nat.add(y, s), y1) : Bool}
      +u = {R.and_l(Bool.and(a1, a2), Bool.and(a3, a4), h) : Yes(Bool.and(a1, a2))}
      +v = {R.and_r(Bool.and(a1, a2), Bool.and(a3, a4), h) : Yes(Bool.and(a3, a4))}
      R.and_i(Nat.is_le(Nat.add(Nat.sub(x, x0), s), Nat.sub(x1, x0)), Nat.is_le(Nat.add(Nat.sub(y, y0), s), Nat.sub(y1, y0)),
        le_shift(x0, x, x1, s, R.and_l(a1, a2, u), R.and_r(a1, a2, u)), le_shift(y0, y, y1, s, R.and_l(a3, a4, v), R.and_r(a3, a4, v)))

def add_lies(yes: Bool, +t: R.Sq, +r: +List<R.Sq>, +w: Nat, +h: Nat, a: Yes(R.lies(t, w, h)), +y: Yes(R.inside(r, w, h))) -> Yes(R.inside(add_if(yes, t, r), w, h)):
  match yes:
    case True{}:
      R.and_i(R.lies(t, w, h), R.inside(r, w, h), a, y)
    case False{}:
      y

def picked_lies(ts: +List<G.Tile>, +k: Sort, +ps: +List<G.Tile>, +b: B.Bounds, +h: Yes(all_in(ts, b))) -> Yes(R.inside(picked(ts, k, ps, b), wide(b), high(b))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      add_lies(takes(k, t, ps), sq(b, t), picked(r, k, ps, b), wide(b), high(b), sq_lies(b, t, R.and_l(in_box(b, t), all_in(r, b), h)), picked_lies(r, k, ps, b, R.and_r(in_box(b, t), all_in(r, b), h)))

def join_lies(ms: +List<R.Sq>, +os: +List<R.Sq>, +w: Nat, +h: Nat, +x: Yes(R.inside(ms, w, h)), +y: Yes(R.inside(os, w, h))) -> Yes(R.inside(R.join(ms, os), w, h)):
  match ms:
    case Nil{}:
      y
    case Con{+t, +r}:
      R.and_i(R.lies(t, w, h), R.inside(R.join(r, os), w, h), R.and_l(R.lies(t, w, h), R.inside(r, w, h), x), join_lies(r, os, w, h, R.and_r(R.lies(t, w, h), R.inside(r, w, h), x), y))

# ---- They don't overlap ----

def meets_same(b: B.Bounds, p: G.Tile, q: G.Tile, +h: Yes(in_box(b, p)), +i: Yes(in_box(b, q))) -> {G.overlap(moved(p), moved(q)) == R.meets(sq(b, p), sq(b, q)) : Bool}:
  match b p q:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +x, +y, rot, item, to, links} G.Tile{+k2, +p2, +q2, rot2, item2, to2, links2}:
      +s = {G.size(k) : Nat}
      +t = {G.size(k2) : Nat}
      +a = {R.and_l(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1), R.and_l(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h)) : Yes(Nat.is_le(x0, x))}
      +c = {R.and_l(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1), R.and_r(Bool.and(Nat.is_le(x0, x), Nat.is_le(Nat.add(x, s), x1)), Bool.and(Nat.is_le(y0, y), Nat.is_le(Nat.add(y, s), y1)), h)) : Yes(Nat.is_le(y0, y))}
      +d = {R.and_l(Nat.is_le(x0, p2), Nat.is_le(Nat.add(p2, t), x1), R.and_l(Bool.and(Nat.is_le(x0, p2), Nat.is_le(Nat.add(p2, t), x1)), Bool.and(Nat.is_le(y0, q2), Nat.is_le(Nat.add(q2, t), y1)), i)) : Yes(Nat.is_le(x0, p2))}
      +e = {R.and_l(Nat.is_le(y0, q2), Nat.is_le(Nat.add(q2, t), y1), R.and_r(Bool.and(Nat.is_le(x0, p2), Nat.is_le(Nat.add(p2, t), x1)), Bool.and(Nat.is_le(y0, q2), Nat.is_le(Nat.add(q2, t), y1)), i)) : Yes(Nat.is_le(y0, q2))}
      %lt_shift(x0, x, p2, t, a, d) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(_, Nat.is_lt(Nat.sub(p2, x0), Nat.add(Nat.sub(x, x0), s))), Bool.and(Nat.is_lt(Nat.sub(y, y0), Nat.add(Nat.sub(q2, y0), t)), Nat.is_lt(Nat.sub(q2, y0), Nat.add(Nat.sub(y, y0), s)))) : Bool}
      %lt_shift(x0, p2, x, s, d, a) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), _), Bool.and(Nat.is_lt(Nat.sub(y, y0), Nat.add(Nat.sub(q2, y0), t)), Nat.is_lt(Nat.sub(q2, y0), Nat.add(Nat.sub(y, y0), s)))) : Bool}
      %lt_shift(y0, y, q2, t, c, e) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(_, Nat.is_lt(Nat.sub(q2, y0), Nat.add(Nat.sub(y, y0), s)))) : Bool}
      %lt_shift(y0, q2, y, s, e, c) : {Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), Nat.is_lt(q2, Nat.add(y, s)))) ==
        Bool.and(Bool.and(Nat.is_lt(x, Nat.add(p2, t)), Nat.is_lt(p2, Nat.add(x, s))), Bool.and(Nat.is_lt(y, Nat.add(q2, t)), _)) : Bool}
      {==}

def clear_ins(ms: +List<R.Sq>, +t: R.Sq, +os: +List<R.Sq>, +a: R.Sq, +h: Yes(R.clear(R.join(ms, os), a)), +n: Yes(Bool.not(R.meets(a, t)))) -> Yes(R.clear(R.join(ms, t <> os), a)):
  match ms:
    case Nil{}:
      R.and_i(Bool.not(R.meets(a, t)), R.clear(os, a), n, h)
    case Con{+m, +r}:
      R.and_i(Bool.not(R.meets(a, m)), R.clear(R.join(r, t <> os), a), R.and_l(Bool.not(R.meets(a, m)), R.clear(R.join(r, os), a), h), clear_ins(r, t, os, a, R.and_r(Bool.not(R.meets(a, m)), R.clear(R.join(r, os), a), h), n))

def not_flip(+a: R.Sq, +b: R.Sq, +n: Yes(Bool.not(R.meets(a, b)))) -> Yes(Bool.not(R.meets(b, a))):
  T.not_i(R.meets(b, a), y => R.not_both(R.meets(a, b), T.meets_flip(b, a, y), n))

def apart_ins(ms: +List<R.Sq>, +t: R.Sq, +os: +List<R.Sq>, +h: Yes(R.apart(R.join(ms, os))), +c: Yes(R.clear(R.join(ms, os), t))) -> Yes(R.apart(R.join(ms, t <> os))):
  match ms:
    case Nil{}:
      R.and_i(R.clear(os, t), R.apart(os), c, h)
    case Con{+m, +r}:
      +x = {Bool.not(R.meets(t, m)) : Bool}
      R.and_i(R.clear(R.join(r, t <> os), m), R.apart(R.join(r, t <> os)),
        clear_ins(r, t, os, m, R.and_l(R.clear(R.join(r, os), m), R.apart(R.join(r, os)), h), not_flip(t, m, R.and_l(x, R.clear(R.join(r, os), t), c))),
        apart_ins(r, t, os, R.and_r(R.clear(R.join(r, os), m), R.apart(R.join(r, os)), h), R.and_r(x, R.clear(R.join(r, os), t), c)))

def join_two(a: +List<R.Sq>, -b: +List<R.Sq>, -c: +List<R.Sq>) -> {R.join(R.join(a, b), c) == R.join(a, R.join(b, c)) : +List<R.Sq>}:
  match a:
    case Nil{}:
      {==}
    case Con{t, r}:
      Equal.cong(+List<R.Sq>, +List<R.Sq>, z => t <> z, R.join(R.join(r, b), c), R.join(r, R.join(b, c)), join_two(r, b, c))

def not_two(f: Bool, n: Bool, o: Bool) -> Bool:
  match f n o:
    case True{} True{} o:
      False{}
    case True{} False{} o:
      Bool.not(o)
    case False{} True{} o:
      Bool.not(o)
    case False{} False{} o:
      True{}

# One more tile that is clear of the three lists, put into at most one of them.
def three_apart(f: Bool, n: Bool, o: Bool, +t: R.Sq, +a: +List<R.Sq>, +b: +List<R.Sq>, +c: +List<R.Sq>, e: Yes(not_two(f, n, o)), +h: Yes(R.apart(R.join(a, R.join(b, c)))), +y: Yes(R.clear(R.join(a, R.join(b, c)), t))) ->
    Yes(R.apart(R.join(add_if(f, t, a), R.join(add_if(n, t, b), add_if(o, t, c))))):
  match f n o:
    case True{} True{} o:
      Empty.absurd(Yes(R.apart(R.join(t <> a, R.join(t <> b, add_if(o, t, c))))), M.clash(e))
    case True{} False{} True{}:
      Empty.absurd(Yes(R.apart(R.join(t <> a, R.join(b, t <> c)))), M.clash(e))
    case True{} False{} False{}:
      R.and_i(R.clear(R.join(a, R.join(b, c)), t), R.apart(R.join(a, R.join(b, c))), y, h)
    case False{} True{} True{}:
      Empty.absurd(Yes(R.apart(R.join(a, R.join(t <> b, t <> c)))), M.clash(e))
    case False{} True{} False{}:
      apart_ins(a, t, R.join(b, c), h, y)
    case False{} False{} True{}:
      %join_two(a, b, t <> c) : Yes(R.apart(_))
      apart_ins(R.join(a, b), t, c, (%Equal.sym(+List<R.Sq>, R.join(R.join(a, b), c), R.join(a, R.join(b, c)), join_two(a, b, c)) : Yes(R.apart(_)); h),
        (%Equal.sym(+List<R.Sq>, R.join(R.join(a, b), c), R.join(a, R.join(b, c)), join_two(a, b, c)) : Yes(R.clear(_, t)); y))
    case False{} False{} False{}:
      h

def three_clear(f: Bool, +n: Bool, +o: Bool, +t: R.Sq, +a: +List<R.Sq>, +b: +List<R.Sq>, +c: +List<R.Sq>, +q: R.Sq, +m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, R.join(b, c)), q))) ->
    Yes(R.clear(R.join(add_if(f, t, a), R.join(add_if(n, t, b), add_if(o, t, c))), q)):
  clear_add(f, t, a, R.join(add_if(n, t, b), add_if(o, t, c)), q, m,
    (%join_two(a, add_if(n, t, b), add_if(o, t, c)) : Yes(R.clear(_, q));
     clear_mid(o, R.join(a, add_if(n, t, b)), t, c, q, m,
      (%Equal.sym(+List<R.Sq>, R.join(R.join(a, add_if(n, t, b)), c), R.join(a, R.join(add_if(n, t, b), c)), join_two(a, add_if(n, t, b), c)) : Yes(R.clear(_, q));
       clear_in(n, a, t, b, c, q, m, y)))))

def one_kind(b: G.Block, +fd: Bool) -> Yes(not_two(Bool.and(V.is_fac(b), fd), G.is_node(b), L.is_port(b))):
  match b:
'''
for b in BL:
    s+=f"    case G.{b}:\n      "+("fac_kind(fd)" if b[0]=='F' else "{==}")+"\n"
s+='''
# What GenBlocks.apart says, tile by tile.
def tile_clear(+b: B.Bounds, +t: G.Tile, ts: +List<G.Tile>, +ps: +List<G.Tile>, +h: Yes(in_box(b, t)), +i: Yes(all_in(ts, b)), +c: Yes(G.clear_of(G.shift(ts), moved(t)))) ->
    Yes(R.clear(R.join(picked(ts, Fed{}, ps, b), R.join(picked(ts, Nodes{}, ps, b), picked(ts, Ports{}, ps, b))), sq(b, t))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +q = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      +n = {Bool.not(G.overlap(moved(t), moved(q))) : Bool}
      three_clear(takes(Fed{}, q, ps), takes(Nodes{}, q, ps), takes(Ports{}, q, ps), sq(b, q), picked(r, Fed{}, ps, b), picked(r, Nodes{}, ps, b), picked(r, Ports{}, ps, b), sq(b, t),
        (%meets_same(b, t, q, h, R.and_l(in_box(b, q), all_in(r, b), i)) : Yes(Bool.not(_)); R.and_l(n, G.clear_of(G.shift(r), moved(t)), c)),
        tile_clear(b, t, r, ps, h, R.and_r(in_box(b, q), all_in(r, b), i), R.and_r(n, G.clear_of(G.shift(r), moved(t)), c)))

def print_apart(+b: B.Bounds, ts: +List<G.Tile>, +ps: +List<G.Tile>, +i: Yes(all_in(ts, b)), +c: Yes(G.apart(G.shift(ts)))) ->
    Yes(R.apart(R.join(picked(ts, Fed{}, ps, b), R.join(picked(ts, Nodes{}, ps, b), picked(ts, Ports{}, ps, b))))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+k, +x, +y, +rot, +item, +to, +links}, +r}:
      +q = {G.Tile{k, x, y, rot, item, to, links} : G.Tile}
      three_apart(takes(Fed{}, q, ps), takes(Nodes{}, q, ps), takes(Ports{}, q, ps), sq(b, q), picked(r, Fed{}, ps, b), picked(r, Nodes{}, ps, b), picked(r, Ports{}, ps, b),
        one_kind(k, Bool.not(V.clear(ps, moved(q)))),
        print_apart(b, r, ps, R.and_r(in_box(b, q), all_in(r, b), i), R.and_r(G.clear_of(G.shift(r), moved(q)), G.apart(G.shift(r)), c)),
        tile_clear(b, q, r, ps, R.and_l(in_box(b, q), all_in(r, b), i), R.and_r(in_box(b, q), all_in(r, b), i), R.and_l(G.clear_of(G.shift(r), moved(q)), G.apart(G.shift(r)), c)))
'''
s=s.replace("def three_clear(","""def clear_add(f: Bool, +t: R.Sq, +a: +List<R.Sq>, +os: +List<R.Sq>, +q: R.Sq, m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, os), q))) -> Yes(R.clear(R.join(add_if(f, t, a), os), q)):
  match f:
    case True{}:
      R.and_i(Bool.not(R.meets(q, t)), R.clear(R.join(a, os), q), m, y)
    case False{}:
      y

def clear_mid(o: Bool, +a: +List<R.Sq>, +t: R.Sq, +c: +List<R.Sq>, +q: R.Sq, +m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, c), q))) -> Yes(R.clear(R.join(a, add_if(o, t, c)), q)):
  match o:
    case True{}:
      clear_ins(a, t, c, q, y, m)
    case False{}:
      y

def clear_in(n: Bool, +a: +List<R.Sq>, +t: R.Sq, +b: +List<R.Sq>, +c: +List<R.Sq>, +q: R.Sq, +m: Yes(Bool.not(R.meets(q, t))), +y: Yes(R.clear(R.join(a, R.join(b, c)), q))) -> Yes(R.clear(R.join(a, R.join(add_if(n, t, b), c)), q)):
  match n:
    case True{}:
      clear_ins(a, t, R.join(b, c), q, y, m)
    case False{}:
      y

def three_clear(""",1).replace("def one_kind(","""def fac_kind(fd: Bool) -> Yes(not_two(fd, False{}, False{})):
  match fd:
    case True{}:
      {==}
    case False{}:
      {==}

def one_kind(""",1)
open(p,'w').write(s)
