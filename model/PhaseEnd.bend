import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Ports.bend as P
import ./Timing.bend as T

# What the end of a phase conveyor without a link does in an update
# (B.hand_out), for every plant and every order of its neighbours: the end holds
# one kind of ore, its link comes in from the south, and it has no neighbour there.

type Ore is Data:
  Coal{}
  Sand{}

def item(o: Ore) -> M.Item:
  match o:
    case Coal{}:
      M.Coal{}
    case Sand{}:
      M.Sand{}

# An end or a link that holds n of the ore.
def stock(o: Ore, n: Nat, take: M.Item, turn: Nat, count: Nat, had: Bool) -> B.Cell:
  match o:
    case Coal{}:
      B.Stock{0n, n, 0n, take, turn, Nil{}, count, had}
    case Sand{}:
      B.Stock{n, 0n, 0n, take, turn, Nil{}, count, had}

def open3() -> B.Sides:
  B.Sides{True{}, True{}, True{}, False{}}

def offer(o: Ore) -> B.Offer:
  match o:
    case Coal{}:
      B.Offer{False{}, True{}, False{}, open3(), None{}}
    case Sand{}:
      B.Offer{True{}, False{}, False{}, open3(), None{}}

def nothing() -> B.Offer:
  B.Offer{False{}, False{}, False{}, open3(), None{}}

# ---- No neighbour in the south, in any order ----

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

def wants_same(o: Ore, +to: Nat, dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +h: M.Yes(Bool.not(P.same_rot(dir, Game.South{})))) ->
    {B.wants(parts, cells, f, offer(o), B.Way{to, dir}) == B.wants(parts, cells, f, B.only(item(o), None{}), B.Way{to, dir}) : Maybe<&2, M.Item>}:
  match o dir:
    case Coal{} Game.East{}:
      {==}
    case Coal{} Game.North{}:
      {==}
    case Coal{} Game.West{}:
      {==}
    case Sand{} Game.East{}:
      {==}
    case Sand{} Game.North{}:
      {==}
    case Sand{} Game.West{}:
      {==}
    case Coal{} Game.South{}:
      Empty.absurd({B.wants(parts, cells, f, offer(Coal{}), B.Way{to, Game.South{}}) == B.wants(parts, cells, f, B.only(item(Coal{}), None{}), B.Way{to, Game.South{}}) : Maybe<&2, M.Item>}, A.false_true(h))
    case Sand{} Game.South{}:
      Empty.absurd({B.wants(parts, cells, f, offer(Sand{}), B.Way{to, Game.South{}}) == B.wants(parts, cells, f, B.only(item(Sand{}), None{}), B.Way{to, Game.South{}}) : Maybe<&2, M.Item>}, A.false_true(h))

def due_same(now: Bool, +o: Ore, +to: Nat, +dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +h: M.Yes(Bool.not(P.same_rot(dir, Game.South{})))) ->
    {B.due(now, parts, cells, f, offer(o), B.Way{to, dir}) == B.due(now, parts, cells, f, B.only(item(o), None{}), B.Way{to, dir}) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_same(o, to, dir, parts, cells, f, h)
    case False{}:
      {==}

def found_same(x: Maybe<&2, M.Item>, w: B.Way, +k: Nat, -a: Unit -> Maybe<&2, B.Found>, -b: Unit -> Maybe<&2, B.Found>,
  e: {a(Unit{}) == b(Unit{}) : Maybe<&2, B.Found>}) -> {B.found(x, w, k, a) == B.found(x, w, k, b) : Maybe<&2, B.Found>}:
  match x w:
    case None{} B.Way{to, dir}:
      e
    case Some{i} B.Way{to, dir}:
      {==}

def seek_same(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +o: Ore, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From,
  +h: M.Yes(Bool.not(Lu.has_dir(ways, Game.South{})))) ->
    {B.seek(ways, k, turn, late, parts, cells, f, offer(o)) == B.seek(ways, k, turn, late, parts, cells, f, B.only(item(o), None{})) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +now = {Mo.turned(k, turn, late) : Bool}
      %Equal.sym(Maybe<&2, M.Item>, B.due(now, parts, cells, f, offer(o), B.Way{to, dir}), B.due(now, parts, cells, f, B.only(item(o), None{}), B.Way{to, dir}),
          due_same(now, o, to, dir, parts, cells, f, Lu.not_or_l(P.same_rot(dir, Game.South{}), Lu.has_dir(r, Game.South{}), h))) :
        {B.found(_, B.Way{to, dir}, k, u => B.seek(r, 1n+k, turn, late, parts, cells, f, offer(o))) ==
          B.found(B.due(now, parts, cells, f, B.only(item(o), None{}), B.Way{to, dir}), B.Way{to, dir}, k, u => B.seek(r, 1n+k, turn, late, parts, cells, f, B.only(item(o), None{}))) : Maybe<&2, B.Found>}
      found_same(B.due(now, parts, cells, f, B.only(item(o), None{}), B.Way{to, dir}), B.Way{to, dir}, k,
        u => B.seek(r, 1n+k, turn, late, parts, cells, f, offer(o)), u => B.seek(r, 1n+k, turn, late, parts, cells, f, B.only(item(o), None{})),
        seek_same(r, 1n+k, turn, late, o, parts, cells, f, Lu.not_or_r(P.same_rot(dir, Game.South{}), Lu.has_dir(r, Game.South{}), h)))

def early_same(got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +o: Ore, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From,
  +h: M.Yes(Bool.not(Lu.has_dir(ways, Game.South{})))) ->
    {B.or_early(got, ways, turn, parts, cells, f, offer(o)) == B.or_early(got, ways, turn, parts, cells, f, B.only(item(o), None{})) : Maybe<&2, B.Found>}:
  match got:
    case None{}:
      seek_same(ways, 0n, turn, False{}, o, parts, cells, f, h)
    case Some{x}:
      {==}

def scan_same(+ways: +List<B.Way>, +turn: Nat, +o: Ore, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From,
  +h: M.Yes(Bool.not(Lu.has_dir(ways, Game.South{})))) ->
    {B.scan(ways, turn, parts, cells, f, offer(o)) == B.scan(ways, turn, parts, cells, f, B.only(item(o), None{})) : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, parts, cells, f, offer(o)), B.seek(ways, 0n, turn, True{}, parts, cells, f, B.only(item(o), None{})),
      seek_same(ways, 0n, turn, True{}, o, parts, cells, f, h)) :
    {B.or_early(_, ways, turn, parts, cells, f, offer(o)) == B.scan(ways, turn, parts, cells, f, B.only(item(o), None{})) : Maybe<&2, B.Found>}
  early_same(B.seek(ways, 0n, turn, True{}, parts, cells, f, B.only(item(o), None{})), ways, turn, o, parts, cells, f, h)

# ---- Nothing to offer ----

def wants_none(+to: Nat, dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.wants(parts, cells, f, nothing(), B.Way{to, dir}) == None{} : Maybe<&2, M.Item>}:
  match dir:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def due_none(now: Bool, +to: Nat, +dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.due(now, parts, cells, f, nothing(), B.Way{to, dir}) == None{} : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_none(to, dir, parts, cells, f)
    case False{}:
      {==}

def seek_none(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.seek(ways, k, turn, late, parts, cells, f, nothing()) == None{} : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +now = {Mo.turned(k, turn, late) : Bool}
      %Equal.sym(Maybe<&2, M.Item>, B.due(now, parts, cells, f, nothing(), B.Way{to, dir}), None{}, due_none(now, to, dir, parts, cells, f)) :
        {B.found(_, B.Way{to, dir}, k, u => B.seek(r, 1n+k, turn, late, parts, cells, f, nothing())) == None{} : Maybe<&2, B.Found>}
      seek_none(r, 1n+k, turn, late, parts, cells, f)

def scan_none(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.scan(ways, turn, parts, cells, f, nothing()) == None{} : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, parts, cells, f, nothing()), None{}, seek_none(ways, 0n, turn, True{}, parts, cells, f)) :
    {B.or_early(_, ways, turn, parts, cells, f, nothing()) == None{} : Maybe<&2, B.Found>}
  seek_none(ways, 0n, turn, False{}, parts, cells, f)

# ---- The update ----

# It keeps what it has, since it has nothing or nobody takes it; or one item
# lands beyond a neighbour.
def Handed(+o: Ore, +n: Nat, +take: M.Item, +count: Nat, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, r: B.Moved) -> Type:
  match r:
    case B.Moved{+c, +v}:
      (&u:Nat -> ({c == stock(o, n, take, u, count, False{}) : B.Cell} & ({v == w : B.Work} &
          ({n == 0n : Nat} | Mo.Nobody(near, parts, B.cells_of(w), B.plain(me), item(o)))))) |
        (&u:Nat -> &k:Nat -> &y:B.Way -> ({n == 1n+k : Nat} & ({c == stock(o, k, take, u, count, False{}) : B.Cell} & (Mo.Near(y, near) &
          Mo.Landing(parts, t, item(o), Mo.beyond(parts, B.plain(me), item(o), y), w, v)))))

def out(o: Ore, s: Maybe<&2, B.Sent>, n: Nat, take: M.Item, turn: Nat, count: Nat, w: B.Work) -> B.Moved:
  match o:
    case Coal{}:
      B.out_go(s, 0n, n, 0n, take, turn, Nil{}, count, w)
    case Sand{}:
      B.out_go(s, n, 0n, 0n, take, turn, Nil{}, count, w)

def out_none(o: Ore, +n: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work) ->
    {out(o, None{}, n, take, turn, count, w) == B.Moved{stock(o, n, take, turn, count, False{}), w} : B.Moved}:
  match o:
    case Coal{}:
      {==}
    case Sand{}:
      {==}

def sub_one(k: Nat) -> {Nat.sub(1n+k, 1n) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      {==}

def out_some(o: Ore, +u: Nat, +v: B.Work, +k: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work) ->
    {out(o, Some{B.Sent{u, item(o), v}}, 1n+k, take, turn, count, w) == B.Moved{stock(o, k, take, u, count, False{}), v} : B.Moved}:
  match o:
    case Coal{}:
      Equal.cong(Nat, B.Moved, x => B.Moved{B.Stock{0n, x, 0n, take, u, Nil{}, count, False{}}, v}, Nat.sub(1n+k, 1n), k, sub_one(k))
    case Sand{}:
      Equal.cong(Nat, B.Moved, x => B.Moved{B.Stock{x, 0n, 0n, take, u, Nil{}, count, False{}}, v}, Nat.sub(1n+k, 1n), k, sub_one(k))

def out_is(+o: Ore, +k: Nat, +take: M.Item, +turn: Nat, +count: Nat, +near: +List<B.Way>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +got: Maybe<&2, B.Sent>,
  u: Mo.Unloaded(near, parts, t, B.plain(me), item(o), w, got)) -> Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, got, 1n+k, take, turn, count, w)):
  match u:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, B.Sent>, got, None{}, none) : Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, _, 1n+k, take, turn, count, w))
      %Equal.sym(B.Moved, out(o, None{}, 1n+k, take, turn, count, w), B.Moved{stock(o, 1n+k, take, turn, count, False{}), w}, out_none(o, 1n+k, take, turn, count, w)) :
        Handed(o, 1n+k, take, count, near, parts, t, me, w, _)
      Inl{(turn, ({==}, ({==}, Inr{dry})))}
    case Inr{x}:
      (+j, x1) = x
      (+v, x2) = x1
      (+y, x3) = x2
      (some, x4) = x3
      (n, l) = x4
      %Equal.sym(Maybe<&2, B.Sent>, got, Some{B.Sent{j, item(o), v}}, some) : Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, _, 1n+k, take, turn, count, w))
      %Equal.sym(B.Moved, out(o, Some{B.Sent{j, item(o), v}}, 1n+k, take, turn, count, w), B.Moved{stock(o, k, take, j, count, False{}), v}, out_some(o, j, v, k, take, turn, count, w)) :
        Handed(o, 1n+k, take, count, near, parts, t, me, w, _)
      Inr{(j, (k, (y, ({==}, ({==}, (n, l))))))}

def hands(o: Ore, n: Nat, take: M.Item, +turn: Nat, count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, +w: B.Work) -> B.Moved:
  match o:
    case Coal{}:
      B.hand_out(0n, n, 0n, take, turn, Nil{}, count, parts, t, me, open3(), near, w)
    case Sand{}:
      B.hand_out(n, 0n, 0n, take, turn, Nil{}, count, parts, t, me, open3(), near, w)

def hands_some(o: Ore, +k: Nat, +take: M.Item, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {out(o, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), offer(o)), parts, t, B.plain(me), w), 1n+k, take, turn, count, w) ==
      hands(o, 1n+k, take, turn, count, parts, t, me, near, w) : B.Moved}:
  match o:
    case Coal{}:
      {==}
    case Sand{}:
      {==}

def hands_zero(o: Ore, +take: M.Item, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {out(o, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), nothing()), parts, t, B.plain(me), w), 0n, take, turn, count, w) ==
      hands(o, 0n, take, turn, count, parts, t, me, near, w) : B.Moved}:
  match o:
    case Coal{}:
      {==}
    case Sand{}:
      {==}

law hands_is:
  for +o: Ore
  for n: Nat
  for +take: M.Item
  for +turn: Nat
  for +count: Nat
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +me: Nat
  for +near: +List<B.Way>
  for +w: B.Work
  for +v: Mo.Valves(parts, B.cells_of(w))
  for +h: M.Yes(Bool.not(Lu.has_dir(near, Game.South{})))
  Handed(o, n, take, count, near, parts, t, me, w, hands(o, n, take, turn, count, parts, t, me, near, w))

def hands_is(o, n, take, turn, count, parts, t, me, near, w, v, h):
  match n:
    case 0n:
      %hands_zero(o, take, turn, count, parts, t, me, near, w) : Handed(o, 0n, take, count, near, parts, t, me, w, _)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), nothing()), None{}, scan_none(near, turn, parts, B.cells_of(w), B.plain(me))) :
        Handed(o, 0n, take, count, near, parts, t, me, w, out(o, B.emit(_, parts, t, B.plain(me), w), 0n, take, turn, count, w))
      %Equal.sym(B.Moved, out(o, None{}, 0n, take, turn, count, w), B.Moved{stock(o, 0n, take, turn, count, False{}), w}, out_none(o, 0n, take, turn, count, w)) :
        Handed(o, 0n, take, count, near, parts, t, me, w, _)
      Inl{(turn, ({==}, ({==}, Inl{{==}})))}
    case 1n++k:
      %hands_some(o, k, take, turn, count, parts, t, me, near, w) : Handed(o, 1n+k, take, count, near, parts, t, me, w, _)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), offer(o)), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.only(item(o), None{})),
          scan_same(near, turn, o, parts, B.cells_of(w), B.plain(me), h)) :
        Handed(o, 1n+k, take, count, near, parts, t, me, w, out(o, B.emit(_, parts, t, B.plain(me), w), 1n+k, take, turn, count, w))
      out_is(o, k, take, turn, count, near, parts, t, me, w, B.unload(parts, t, me, near, turn, B.only(item(o), None{}), w), Mo.unload_is(parts, t, me, near, turn, item(o), w, v))
