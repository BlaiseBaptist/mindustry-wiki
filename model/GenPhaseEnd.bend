import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLuck.bend as Lu
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Ports.bend as P
import ./Timing.bend as T

# What the end of a phase conveyor without a link does in an update (GenBlocks.hand_out), for
# any recipe, every plant and every order of its neighbours: the end holds one kind of item, its
# link comes in from the side q, and it has no neighbour there. Written from PhaseEnd.bend by
# explore/genphase/ends.py.

# The item at the place at, in a recipe with more items behind it.
type Ore is Data:
  Ore{at: Nat, more: Nat}

def item(o: Ore) -> Nat:
  match o:
    case Ore{at, more}:
      at

# How many items the recipe has.
def kinds(o: Ore) -> Nat:
  match o:
    case Ore{at, more}:
      Nat.add(at, 1n+more)

# What a block holds that has n of the item at the place i and nothing else.
def row(i: Nat, n: Nat, more: Nat) -> +List<Nat>:
  match i:
    case 0n:
      n <> G.zeros0(more)
    case 1n+j:
      0n <> row(j, n, more)

def held(o: Ore, n: Nat) -> +List<Nat>:
  match o:
    case Ore{at, more}:
      row(at, n, more)

# An end or a link that holds n of the item.
def stock(o: Ore, n: Nat, take: Nat, turn: Nat, count: Nat, had: Bool) -> G.Cell:
  G.Stock{held(o, n), take, turn, Nil{}, count, had}

# All sides but q.
def open_but(q: Game.Rot) -> B.Sides:
  match q:
    case Game.East{}:
      B.Sides{False{}, True{}, True{}, True{}}
    case Game.North{}:
      B.Sides{True{}, False{}, True{}, True{}}
    case Game.West{}:
      B.Sides{True{}, True{}, False{}, True{}}
    case Game.South{}:
      B.Sides{True{}, True{}, True{}, False{}}

def offer(o: Ore, q: Game.Rot) -> G.Offer:
  G.Offer{[item(o)], open_but(q), None{}}

def nothing(q: Game.Rot) -> G.Offer:
  G.Offer{Nil{}, open_but(q), None{}}

# ---- What it holds ----

def sub_one(k: Nat) -> {Nat.sub(1n+k, 1n) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def none_held(m: Nat, +k: Nat) -> {G.held_items(G.zeros0(m), k) == Nil{} : +List<Nat>}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      none_held(p, 1n+k)

def row_none(i: Nat, +more: Nat, +k: Nat) -> {G.held_items(row(i, 0n, more), k) == Nil{} : +List<Nat>}:
  match i:
    case 0n:
      none_held(more, 1n+k)
    case 1n+j:
      row_none(j, more, 1n+k)

def row_some(i: Nat, +n: Nat, +more: Nat, +k: Nat) -> {G.held_items(row(i, 1n+n, more), k) == [Nat.add(k, i)] : +List<Nat>}:
  match i:
    case 0n:
      %Equal.sym(+List<Nat>, G.held_items(G.zeros0(more), 1n+k), Nil{}, none_held(more, 1n+k)) : {Con{k, _} == [Nat.add(k, 0n)] : +List<Nat>}
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : {[k] == [_] : +List<Nat>}
      {==}
    case 1n++j:
      %Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) : {G.held_items(row(j, 1n+n, more), 1n+k) == [_] : +List<Nat>}
      row_some(j, n, more, 1n+k)

def row_less(i: Nat, +n: Nat, +more: Nat) -> {G.less_at(row(i, 1n+n, more), i) == row(i, n, more) : +List<Nat>}:
  match i:
    case 0n:
      %Equal.sym(Nat, Nat.sub(1n+n, 1n), n, sub_one(n)) : {Con{_, G.zeros0(more)} == Con{n, G.zeros0(more)} : +List<Nat>}
      {==}
    case 1n+j:
      Equal.cong(+List<Nat>, +List<Nat>, x => Con{0n, x}, G.less_at(row(j, 1n+n, more), j), row(j, n, more), row_less(j, n, more))

def row_more(i: Nat, +n: Nat, +more: Nat) -> {G.more_at(row(i, n, more), i) == row(i, 1n+n, more) : +List<Nat>}:
  match i:
    case 0n:
      {==}
    case 1n+j:
      Equal.cong(+List<Nat>, +List<Nat>, x => Con{0n, x}, G.more_at(row(j, n, more), j), row(j, 1n+n, more), row_more(j, n, more))

def held_less(o: Ore, +n: Nat) -> {G.less_at(held(o, 1n+n), item(o)) == held(o, n) : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_less(at, n, more)

def held_more(o: Ore, +n: Nat) -> {G.more_at(held(o, n), item(o)) == held(o, 1n+n) : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_more(at, n, more)

def held_none(o: Ore) -> {G.held_items(held(o, 0n), 0n) == Nil{} : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_none(at, more, 0n)

def held_some(o: Ore, +n: Nat) -> {G.held_items(held(o, 1n+n), 0n) == [item(o)] : +List<Nat>}:
  match o:
    case Ore{at, +more}:
      row_some(at, n, more, 0n)

def sum_is(+x: Nat, r: +List<Nat>) -> {G.sum(Con{x, r}) == Nat.add(x, G.sum(r)) : Nat}:
  match r:
    case Nil{}:
      Equal.sym(Nat, Nat.add(x, 0n), x, A.add_zero(x))
    case Con{y, t}:
      {==}

def sum_none(m: Nat) -> {G.sum(G.zeros0(m)) == 0n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, G.sum(Con{0n, G.zeros0(p)}), Nat.add(0n, G.sum(G.zeros0(p))), sum_is(0n, G.zeros0(p))) : {_ == 0n : Nat}
      sum_none(p)

def sum_row(i: Nat, +n: Nat, +more: Nat) -> {G.sum(row(i, n, more)) == n : Nat}:
  match i:
    case 0n:
      %Equal.sym(Nat, G.sum(Con{n, G.zeros0(more)}), Nat.add(n, G.sum(G.zeros0(more))), sum_is(n, G.zeros0(more))) : {_ == n : Nat}
      %Equal.sym(Nat, G.sum(G.zeros0(more)), 0n, sum_none(more)) : {Nat.add(n, _) == n : Nat}
      A.add_zero(n)
    case 1n++j:
      %Equal.sym(Nat, G.sum(Con{0n, row(j, n, more)}), Nat.add(0n, G.sum(row(j, n, more))), sum_is(0n, row(j, n, more))) : {_ == n : Nat}
      sum_row(j, n, more)

# How many it holds in all.
def held_sum(o: Ore, +n: Nat) -> {G.sum(held(o, n)) == n : Nat}:
  match o:
    case Ore{at, +more}:
      sum_row(at, n, more)

# ---- No neighbour on a side, in any order ----

def cons_dir(x: Maybe<&2, B.Way>, +ws: +List<B.Way>, +d: Game.Rot, +a: M.Yes(Bool.not(Lu.dir_of(x, d))), +b: M.Yes(Bool.not(Lu.has_dir(ws, d)))) ->
    M.Yes(Bool.not(Lu.has_dir(B.cons_way(x, ws), d))):
  match x:
    case None{}:
      b
    case Some{B.Way{+k, +e}}:
      Lu.not_or(P.same_rot(e, d), Lu.has_dir(ws, d), a, b)

def perm_dir(cs: +List<Nat>, ws: +List<B.Way>, +d: Game.Rot, +h: M.Yes(Bool.not(Lu.has_dir(ws, d)))) -> M.Yes(Bool.not(Lu.has_dir(B.permute(cs, ws), d))):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      match ws:
        case Nil{}:
          perm_dir(r, Nil{}, d, h)
        case Con{B.Way{+k, +e}, +t}:
          cons_dir(B.nth(B.Way{k, e} <> t, c), B.permute(r, B.drop(B.Way{k, e} <> t, c)), d, Lu.nth_dir(t, c, k, e, d, h),
            perm_dir(r, B.drop(B.Way{k, e} <> t, c), d, Lu.drop_dir(t, c, k, e, d, h)))

# ---- The offer is that of a block with one item, open on all sides ----

def wants_same(+o: Ore, +to: Nat, dir: Game.Rot, q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +h: M.Yes(Bool.not(P.same_rot(dir, q)))) ->
    {G.wants(parts, cells, f, offer(o, q), B.Way{to, dir}) == G.wants(parts, cells, f, G.only(item(o), None{}), B.Way{to, dir}) : Maybe<&2, Nat>}:
  match dir q:
    case Game.East{} Game.East{}:
      Empty.absurd({G.wants(parts, cells, f, offer(o, Game.East{}), B.Way{to, Game.East{}}) == G.wants(parts, cells, f, G.only(item(o), None{}), B.Way{to, Game.East{}}) : Maybe<&2, Nat>}, A.false_true(h))
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      Empty.absurd({G.wants(parts, cells, f, offer(o, Game.North{}), B.Way{to, Game.North{}}) == G.wants(parts, cells, f, G.only(item(o), None{}), B.Way{to, Game.North{}}) : Maybe<&2, Nat>}, A.false_true(h))
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      Empty.absurd({G.wants(parts, cells, f, offer(o, Game.West{}), B.Way{to, Game.West{}}) == G.wants(parts, cells, f, G.only(item(o), None{}), B.Way{to, Game.West{}}) : Maybe<&2, Nat>}, A.false_true(h))
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      Empty.absurd({G.wants(parts, cells, f, offer(o, Game.South{}), B.Way{to, Game.South{}}) == G.wants(parts, cells, f, G.only(item(o), None{}), B.Way{to, Game.South{}}) : Maybe<&2, Nat>}, A.false_true(h))

def due_same(now: Bool, +o: Ore, +to: Nat, +dir: Game.Rot, +q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +h: M.Yes(Bool.not(P.same_rot(dir, q)))) ->
    {G.due(now, parts, cells, f, offer(o, q), B.Way{to, dir}) == G.due(now, parts, cells, f, G.only(item(o), None{}), B.Way{to, dir}) : Maybe<&2, Nat>}:
  match now:
    case True{}:
      wants_same(o, to, dir, q, parts, cells, f, h)
    case False{}:
      {==}

def found_same(x: Maybe<&2, Nat>, w: B.Way, +k: Nat, -a: Unit -> Maybe<&2, G.Found>, -b: Unit -> Maybe<&2, G.Found>,
  e: {a(Unit{}) == b(Unit{}) : Maybe<&2, G.Found>}) -> {G.found(x, w, k, a) == G.found(x, w, k, b) : Maybe<&2, G.Found>}:
  match x w:
    case None{} B.Way{to, dir}:
      e
    case Some{i} B.Way{to, dir}:
      {==}

def seek_same(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +o: Ore, +q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From,
  +h: M.Yes(Bool.not(Lu.has_dir(ways, q)))) ->
    {G.seek(ways, k, turn, late, parts, cells, f, offer(o, q)) == G.seek(ways, k, turn, late, parts, cells, f, G.only(item(o), None{})) : Maybe<&2, G.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +now = {Mo.turned(k, turn, late) : Bool}
      %Equal.sym(Maybe<&2, Nat>, G.due(now, parts, cells, f, offer(o, q), B.Way{to, dir}), G.due(now, parts, cells, f, G.only(item(o), None{}), B.Way{to, dir}),
          due_same(now, o, to, dir, q, parts, cells, f, Lu.not_or_l(P.same_rot(dir, q), Lu.has_dir(r, q), h))) :
        {G.found(_, B.Way{to, dir}, k, u => G.seek(r, 1n+k, turn, late, parts, cells, f, offer(o, q))) ==
          G.found(G.due(now, parts, cells, f, G.only(item(o), None{}), B.Way{to, dir}), B.Way{to, dir}, k, u => G.seek(r, 1n+k, turn, late, parts, cells, f, G.only(item(o), None{}))) : Maybe<&2, G.Found>}
      found_same(G.due(now, parts, cells, f, G.only(item(o), None{}), B.Way{to, dir}), B.Way{to, dir}, k,
        u => G.seek(r, 1n+k, turn, late, parts, cells, f, offer(o, q)), u => G.seek(r, 1n+k, turn, late, parts, cells, f, G.only(item(o), None{})),
        seek_same(r, 1n+k, turn, late, o, q, parts, cells, f, Lu.not_or_r(P.same_rot(dir, q), Lu.has_dir(r, q), h)))

def early_same(got: Maybe<&2, G.Found>, +ways: +List<B.Way>, +turn: Nat, +o: Ore, +q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From,
  +h: M.Yes(Bool.not(Lu.has_dir(ways, q)))) ->
    {G.or_early(got, ways, turn, parts, cells, f, offer(o, q)) == G.or_early(got, ways, turn, parts, cells, f, G.only(item(o), None{})) : Maybe<&2, G.Found>}:
  match got:
    case None{}:
      seek_same(ways, 0n, turn, False{}, o, q, parts, cells, f, h)
    case Some{x}:
      {==}

def scan_same(+ways: +List<B.Way>, +turn: Nat, +o: Ore, +q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From,
  +h: M.Yes(Bool.not(Lu.has_dir(ways, q)))) ->
    {G.scan(ways, turn, parts, cells, f, offer(o, q)) == G.scan(ways, turn, parts, cells, f, G.only(item(o), None{})) : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways, 0n, turn, True{}, parts, cells, f, offer(o, q)), G.seek(ways, 0n, turn, True{}, parts, cells, f, G.only(item(o), None{})),
      seek_same(ways, 0n, turn, True{}, o, q, parts, cells, f, h)) :
    {G.or_early(_, ways, turn, parts, cells, f, offer(o, q)) == G.scan(ways, turn, parts, cells, f, G.only(item(o), None{})) : Maybe<&2, G.Found>}
  early_same(G.seek(ways, 0n, turn, True{}, parts, cells, f, G.only(item(o), None{})), ways, turn, o, q, parts, cells, f, h)

# ---- Nothing to offer ----

def wants_none(+to: Nat, dir: Game.Rot, q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From) ->
    {G.wants(parts, cells, f, nothing(q), B.Way{to, dir}) == None{} : Maybe<&2, Nat>}:
  match dir q:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def due_none(now: Bool, +to: Nat, +dir: Game.Rot, +q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From) ->
    {G.due(now, parts, cells, f, nothing(q), B.Way{to, dir}) == None{} : Maybe<&2, Nat>}:
  match now:
    case True{}:
      wants_none(to, dir, q, parts, cells, f)
    case False{}:
      {==}

def seek_none(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From) ->
    {G.seek(ways, k, turn, late, parts, cells, f, nothing(q)) == None{} : Maybe<&2, G.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +now = {Mo.turned(k, turn, late) : Bool}
      %Equal.sym(Maybe<&2, Nat>, G.due(now, parts, cells, f, nothing(q), B.Way{to, dir}), None{}, due_none(now, to, dir, q, parts, cells, f)) :
        {G.found(_, B.Way{to, dir}, k, u => G.seek(r, 1n+k, turn, late, parts, cells, f, nothing(q))) == None{} : Maybe<&2, G.Found>}
      seek_none(r, 1n+k, turn, late, q, parts, cells, f)

def scan_none(+ways: +List<B.Way>, +turn: Nat, +q: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From) ->
    {G.scan(ways, turn, parts, cells, f, nothing(q)) == None{} : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways, 0n, turn, True{}, parts, cells, f, nothing(q)), None{}, seek_none(ways, 0n, turn, True{}, q, parts, cells, f)) :
    {G.or_early(_, ways, turn, parts, cells, f, nothing(q)) == None{} : Maybe<&2, G.Found>}
  seek_none(ways, 0n, turn, False{}, q, parts, cells, f)

# ---- The update ----

# It keeps what it has, since it has nothing or nobody takes it; or one item
# lands beyond a neighbour.
def Handed(+o: Ore, +n: Nat, +take: Nat, +count: Nat, +near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work, r: G.Moved) -> Type:
  match r:
    case G.Moved{+c, +v}:
      (&u:Nat -> ({c == stock(o, n, take, u, count, False{}) : G.Cell} & ({v == w : G.Work} &
          ({n == 0n : Nat} | Mo.Nobody(near, parts, G.cells_of(w), B.plain(me), item(o)))))) |
        (&u:Nat -> &k:Nat -> &y:B.Way -> ({n == 1n+k : Nat} & ({c == stock(o, k, take, u, count, False{}) : G.Cell} & (Mo.Near(y, near) &
          Mo.Landing(parts, t, item(o), Mo.beyond(parts, B.plain(me), item(o), y), w, v)))))

def out(o: Ore, s: Maybe<&2, G.Sent>, n: Nat, take: Nat, turn: Nat, count: Nat, w: G.Work) -> G.Moved:
  G.out_go(s, held(o, n), take, turn, Nil{}, count, w)

def out_none(+o: Ore, +n: Nat, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {out(o, None{}, n, take, turn, count, w) == G.Moved{stock(o, n, take, turn, count, False{}), w} : G.Moved}:
  {==}

def out_some(+o: Ore, +u: Nat, +v: G.Work, +k: Nat, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {out(o, Some{G.Sent{u, item(o), v}}, 1n+k, take, turn, count, w) == G.Moved{stock(o, k, take, u, count, False{}), v} : G.Moved}:
  Equal.cong(+List<Nat>, G.Moved, x => G.Moved{G.Stock{x, take, u, Nil{}, count, False{}}, v}, G.less_at(held(o, 1n+k), item(o)), held(o, k), held_less(o, k))

def out_is(+o: Ore, +k: Nat, +take: Nat, +turn: Nat, +count: Nat, +near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work, +got: Maybe<&2, G.Sent>,
  u: Mo.Unloaded(near, parts, t, B.plain(me), item(o), w, got)) -> Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, got, 1n+k, take, turn, count, w)):
  match u:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, G.Sent>, got, None{}, none) : Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, _, 1n+k, take, turn, count, w))
      %Equal.sym(G.Moved, out(o, None{}, 1n+k, take, turn, count, w), G.Moved{stock(o, 1n+k, take, turn, count, False{}), w}, out_none(o, 1n+k, take, turn, count, w)) :
        Handed(o, 1n+k, take, count, near, parts, t, me, w, _)
      Inl{(turn, ({==}, ({==}, Inr{dry})))}
    case Inr{x}:
      (+j, x1) = x
      (+v, x2) = x1
      (+y, x3) = x2
      (some, x4) = x3
      (n, l) = x4
      %Equal.sym(Maybe<&2, G.Sent>, got, Some{G.Sent{j, item(o), v}}, some) : Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, _, 1n+k, take, turn, count, w))
      %Equal.sym(G.Moved, out(o, Some{G.Sent{j, item(o), v}}, 1n+k, take, turn, count, w), G.Moved{stock(o, k, take, j, count, False{}), v}, out_some(o, j, v, k, take, turn, count, w)) :
        Handed(o, 1n+k, take, count, near, parts, t, me, w, _)
      Inr{(j, (k, (y, ({==}, ({==}, (n, l))))))}

def hands(o: Ore, n: Nat, take: Nat, +turn: Nat, count: Nat, +q: Game.Rot, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, +w: G.Work) -> G.Moved:
  G.hand_out(held(o, n), take, turn, Nil{}, count, parts, t, me, open_but(q), near, w)

def hands_some(+o: Ore, +k: Nat, +take: Nat, +turn: Nat, +count: Nat, +q: Game.Rot, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), offer(o, q)), parts, t, B.plain(me), w), 1n+k, take, turn, count, w) ==
      hands(o, 1n+k, take, turn, count, q, parts, t, me, near, w) : G.Moved}:
  %held_some(o, k) : {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), G.Offer{_, open_but(q), None{}}), parts, t, B.plain(me), w), 1n+k, take, turn, count, w) ==
      hands(o, 1n+k, take, turn, count, q, parts, t, me, near, w) : G.Moved}
  {==}

def hands_zero(+o: Ore, +take: Nat, +turn: Nat, +count: Nat, +q: Game.Rot, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), nothing(q)), parts, t, B.plain(me), w), 0n, take, turn, count, w) ==
      hands(o, 0n, take, turn, count, q, parts, t, me, near, w) : G.Moved}:
  %held_none(o) : {out(o, G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), G.Offer{_, open_but(q), None{}}), parts, t, B.plain(me), w), 0n, take, turn, count, w) ==
      hands(o, 0n, take, turn, count, q, parts, t, me, near, w) : G.Moved}
  {==}

law hands_is:
  for +o: Ore
  for n: Nat
  for +take: Nat
  for +turn: Nat
  for +count: Nat
  for +q: Game.Rot
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +me: Nat
  for +near: +List<B.Way>
  for +w: G.Work
  for +v: Mo.Valves(parts, G.cells_of(w))
  for +h: M.Yes(Bool.not(Lu.has_dir(near, q)))
  Handed(o, n, take, count, near, parts, t, me, w, hands(o, n, take, turn, count, q, parts, t, me, near, w))

def hands_is(o, n, take, turn, count, q, parts, t, me, near, w, v, h):
  match n:
    case 0n:
      %hands_zero(o, take, turn, count, q, parts, t, me, near, w) : Handed(o, 0n, take, count, near, parts, t, me, w, _)
      %Equal.sym(Maybe<&2, G.Found>, G.scan(near, turn, parts, G.cells_of(w), B.plain(me), nothing(q)), None{}, scan_none(near, turn, q, parts, G.cells_of(w), B.plain(me))) :
        Handed(o, 0n, take, count, near, parts, t, me, w, out(o, G.emit(_, parts, t, B.plain(me), w), 0n, take, turn, count, w))
      %Equal.sym(G.Moved, out(o, None{}, 0n, take, turn, count, w), G.Moved{stock(o, 0n, take, turn, count, False{}), w}, out_none(o, 0n, take, turn, count, w)) :
        Handed(o, 0n, take, count, near, parts, t, me, w, _)
      Inl{(turn, ({==}, ({==}, Inl{{==}})))}
    case 1n++k:
      %hands_some(o, k, take, turn, count, q, parts, t, me, near, w) : Handed(o, 1n+k, take, count, near, parts, t, me, w, _)
      %Equal.sym(Maybe<&2, G.Found>, G.scan(near, turn, parts, G.cells_of(w), B.plain(me), offer(o, q)), G.scan(near, turn, parts, G.cells_of(w), B.plain(me), G.only(item(o), None{})),
          scan_same(near, turn, o, q, parts, G.cells_of(w), B.plain(me), h)) :
        Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, G.emit(_, parts, t, B.plain(me), w), 1n+k, take, turn, count, w))
      out_is(o, k, take, turn, count, near, parts, t, me, w, G.unload(parts, t, me, near, turn, G.only(item(o), None{}), w), Mo.unload_is(parts, t, me, near, turn, item(o), w, v))
