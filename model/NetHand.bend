import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetLand.bend as L
import ./NetShut.bend as Sh
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# PhaseEnd.hands_is for an end whose link comes in from any side: what the end
# of a phase conveyor does in an update, if no neighbour is on a closed side.

def offer(+open: B.Sides, o: En.Ore) -> B.Offer:
  match o:
    case En.Coal{}:
      B.Offer{False{}, True{}, False{}, open, None{}}
    case En.Sand{}:
      B.Offer{True{}, False{}, False{}, open, None{}}

def nothing(+open: B.Sides) -> B.Offer:
  B.Offer{False{}, False{}, False{}, open, None{}}

# ---- Every neighbour is on an open side, in any order ----

def clear(+open: B.Sides, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      B.bit(open, dir) && clear(open, r)

def clear1(+open: B.Sides, w: Maybe<&2, B.Way>) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{B.Way{to, dir}}:
      B.bit(open, dir)

def both(a: Bool, b: Bool, x: M.Yes(a), y: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      y
    case False{}:
      Empty.absurd(M.Yes(False{}), A.false_true(x))

def clear_nth(+open: B.Sides, ws: +List<B.Way>, n: Nat, +h: M.Yes(clear(open, ws))) -> M.Yes(clear1(open, B.nth(ws, n))):
  match ws n:
    case Nil{} n:
      {==}
    case Con{B.Way{to, +dir}, Nil{}} n:
      L.and_l(B.bit(open, dir), True{}, h)
    case Con{B.Way{to, +dir}, Con{+x, +r}} 0n:
      L.and_l(B.bit(open, dir), clear(open, Con{x, r}), h)
    case Con{B.Way{to, +dir}, Con{+x, +r}} 1n+m:
      clear_nth(open, Con{x, r}, m, L.and_r(B.bit(open, dir), clear(open, Con{x, r}), h))

def clear_drop(+open: B.Sides, ws: +List<B.Way>, n: Nat, +h: M.Yes(clear(open, ws))) -> M.Yes(clear(open, B.drop(ws, n))):
  match ws n:
    case Nil{} n:
      {==}
    case Con{B.Way{to, dir}, Nil{}} n:
      {==}
    case Con{B.Way{to, +dir}, Con{+x, +r}} 0n:
      L.and_r(B.bit(open, dir), clear(open, Con{x, r}), h)
    case Con{B.Way{+to, +dir}, Con{+x, +r}} 1n++m:
      both(B.bit(open, dir), clear(open, B.drop(Con{x, r}, m)), L.and_l(B.bit(open, dir), clear(open, Con{x, r}), h), clear_drop(open, Con{x, r}, m, L.and_r(B.bit(open, dir), clear(open, Con{x, r}), h)))

def clear_cons(+open: B.Sides, w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +a: M.Yes(clear1(open, w)), +b: M.Yes(clear(open, ws))) -> M.Yes(clear(open, B.cons_way(w, ws))):
  match w:
    case None{}:
      b
    case Some{B.Way{to, +dir}}:
      both(B.bit(open, dir), clear(open, ws), a, b)

def clear_perm(+open: B.Sides, cs: +List<Nat>, +ws: +List<B.Way>, +h: M.Yes(clear(open, ws))) -> M.Yes(clear(open, B.permute(cs, ws))):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      clear_cons(open, B.nth(ws, c), B.permute(r, B.drop(ws, c)), clear_nth(open, ws, c, h), clear_perm(open, r, B.drop(ws, c), clear_drop(open, ws, c, h)))

def clear_mixed(+open: B.Sides, +near: +List<B.Way>, +ws: +List<B.Way>, m: Sh.Mixed(near, ws), +h: M.Yes(clear(open, ws))) -> M.Yes(clear(open, near)):
  (+cs, +e) = m
  %Equal.sym(+List<B.Way>, near, B.permute(cs, ws), e) : M.Yes(clear(open, _))
  clear_perm(open, cs, ws, h)

# B.wants, once it is known whether the side is open.
def first(ok: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, sand: Bool, coal: Bool) -> Maybe<&2, M.Item>:
  +k = {ok && True{} : Bool}
  B.first3(k && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})),
    k && (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})),
    k && False{})

def none_first(ok: Bool) -> {B.first3((ok && True{}) && False{}, (ok && True{}) && False{}, (ok && True{}) && False{}) == None{} : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

# ---- The offer is that of a block with one item, open on all sides ----

def wants_same(+open: B.Sides, o: En.Ore, +to: Nat, dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +h: M.Yes(B.bit(open, dir))) ->
    {B.wants(parts, cells, f, offer(open, o), B.Way{to, dir}) == B.wants(parts, cells, f, B.only(En.item(o), None{}), B.Way{to, dir}) : Maybe<&2, M.Item>}:
  match o dir:
    case En.Coal{} Game.East{}:
      %Equal.sym(Bool, B.bit(open, Game.East{}), True{}, h) : {first(_, parts, cells, f, to, Game.East{}, False{}, True{}) == B.wants(parts, cells, f, B.only(En.item(En.Coal{}), None{}), B.Way{to, Game.East{}}) : Maybe<&2, M.Item>}
      {==}
    case En.Coal{} Game.North{}:
      %Equal.sym(Bool, B.bit(open, Game.North{}), True{}, h) : {first(_, parts, cells, f, to, Game.North{}, False{}, True{}) == B.wants(parts, cells, f, B.only(En.item(En.Coal{}), None{}), B.Way{to, Game.North{}}) : Maybe<&2, M.Item>}
      {==}
    case En.Coal{} Game.West{}:
      %Equal.sym(Bool, B.bit(open, Game.West{}), True{}, h) : {first(_, parts, cells, f, to, Game.West{}, False{}, True{}) == B.wants(parts, cells, f, B.only(En.item(En.Coal{}), None{}), B.Way{to, Game.West{}}) : Maybe<&2, M.Item>}
      {==}
    case En.Coal{} Game.South{}:
      %Equal.sym(Bool, B.bit(open, Game.South{}), True{}, h) : {first(_, parts, cells, f, to, Game.South{}, False{}, True{}) == B.wants(parts, cells, f, B.only(En.item(En.Coal{}), None{}), B.Way{to, Game.South{}}) : Maybe<&2, M.Item>}
      {==}
    case En.Sand{} Game.East{}:
      %Equal.sym(Bool, B.bit(open, Game.East{}), True{}, h) : {first(_, parts, cells, f, to, Game.East{}, True{}, False{}) == B.wants(parts, cells, f, B.only(En.item(En.Sand{}), None{}), B.Way{to, Game.East{}}) : Maybe<&2, M.Item>}
      {==}
    case En.Sand{} Game.North{}:
      %Equal.sym(Bool, B.bit(open, Game.North{}), True{}, h) : {first(_, parts, cells, f, to, Game.North{}, True{}, False{}) == B.wants(parts, cells, f, B.only(En.item(En.Sand{}), None{}), B.Way{to, Game.North{}}) : Maybe<&2, M.Item>}
      {==}
    case En.Sand{} Game.West{}:
      %Equal.sym(Bool, B.bit(open, Game.West{}), True{}, h) : {first(_, parts, cells, f, to, Game.West{}, True{}, False{}) == B.wants(parts, cells, f, B.only(En.item(En.Sand{}), None{}), B.Way{to, Game.West{}}) : Maybe<&2, M.Item>}
      {==}
    case En.Sand{} Game.South{}:
      %Equal.sym(Bool, B.bit(open, Game.South{}), True{}, h) : {first(_, parts, cells, f, to, Game.South{}, True{}, False{}) == B.wants(parts, cells, f, B.only(En.item(En.Sand{}), None{}), B.Way{to, Game.South{}}) : Maybe<&2, M.Item>}
      {==}

def due_same(+open: B.Sides, now: Bool, +o: En.Ore, +to: Nat, +dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +h: M.Yes(B.bit(open, dir))) ->
    {B.due(now, parts, cells, f, offer(open, o), B.Way{to, dir}) == B.due(now, parts, cells, f, B.only(En.item(o), None{}), B.Way{to, dir}) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_same(open, o, to, dir, parts, cells, f, h)
    case False{}:
      {==}

def seek_same(+open: B.Sides, ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +o: En.Ore, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From,
  +h: M.Yes(clear(open, ways))) ->
    {B.seek(ways, k, turn, late, parts, cells, f, offer(open, o)) == B.seek(ways, k, turn, late, parts, cells, f, B.only(En.item(o), None{})) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +now = {Mo.turned(k, turn, late) : Bool}
      %Equal.sym(Maybe<&2, M.Item>, B.due(now, parts, cells, f, offer(open, o), B.Way{to, dir}), B.due(now, parts, cells, f, B.only(En.item(o), None{}), B.Way{to, dir}),
          due_same(open, now, o, to, dir, parts, cells, f, L.and_l(B.bit(open, dir), clear(open, r), h))) :
        {B.found(_, B.Way{to, dir}, k, u => B.seek(r, 1n+k, turn, late, parts, cells, f, offer(open, o))) ==
          B.found(B.due(now, parts, cells, f, B.only(En.item(o), None{}), B.Way{to, dir}), B.Way{to, dir}, k, u => B.seek(r, 1n+k, turn, late, parts, cells, f, B.only(En.item(o), None{}))) : Maybe<&2, B.Found>}
      En.found_same(B.due(now, parts, cells, f, B.only(En.item(o), None{}), B.Way{to, dir}), B.Way{to, dir}, k,
        u => B.seek(r, 1n+k, turn, late, parts, cells, f, offer(open, o)), u => B.seek(r, 1n+k, turn, late, parts, cells, f, B.only(En.item(o), None{})),
        seek_same(open, r, 1n+k, turn, late, o, parts, cells, f, L.and_r(B.bit(open, dir), clear(open, r), h)))

def early_same(+open: B.Sides, got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +o: En.Ore, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From,
  +h: M.Yes(clear(open, ways))) ->
    {B.or_early(got, ways, turn, parts, cells, f, offer(open, o)) == B.or_early(got, ways, turn, parts, cells, f, B.only(En.item(o), None{})) : Maybe<&2, B.Found>}:
  match got:
    case None{}:
      seek_same(open, ways, 0n, turn, False{}, o, parts, cells, f, h)
    case Some{x}:
      {==}

def scan_same(+open: B.Sides, +ways: +List<B.Way>, +turn: Nat, +o: En.Ore, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From,
  +h: M.Yes(clear(open, ways))) ->
    {B.scan(ways, turn, parts, cells, f, offer(open, o)) == B.scan(ways, turn, parts, cells, f, B.only(En.item(o), None{})) : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, parts, cells, f, offer(open, o)), B.seek(ways, 0n, turn, True{}, parts, cells, f, B.only(En.item(o), None{})),
      seek_same(open, ways, 0n, turn, True{}, o, parts, cells, f, h)) :
    {B.or_early(_, ways, turn, parts, cells, f, offer(open, o)) == B.scan(ways, turn, parts, cells, f, B.only(En.item(o), None{})) : Maybe<&2, B.Found>}
  early_same(open, B.seek(ways, 0n, turn, True{}, parts, cells, f, B.only(En.item(o), None{})), ways, turn, o, parts, cells, f, h)

# ---- Nothing to offer ----

def wants_none(+open: B.Sides, +to: Nat, dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.wants(parts, cells, f, nothing(open), B.Way{to, dir}) == None{} : Maybe<&2, M.Item>}:
  none_first(B.bit(open, dir))

def due_none(+open: B.Sides, now: Bool, +to: Nat, +dir: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.due(now, parts, cells, f, nothing(open), B.Way{to, dir}) == None{} : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_none(open, to, dir, parts, cells, f)
    case False{}:
      {==}

def seek_none(+open: B.Sides, ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.seek(ways, k, turn, late, parts, cells, f, nothing(open)) == None{} : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +now = {Mo.turned(k, turn, late) : Bool}
      %Equal.sym(Maybe<&2, M.Item>, B.due(now, parts, cells, f, nothing(open), B.Way{to, dir}), None{}, due_none(open, now, to, dir, parts, cells, f)) :
        {B.found(_, B.Way{to, dir}, k, u => B.seek(r, 1n+k, turn, late, parts, cells, f, nothing(open))) == None{} : Maybe<&2, B.Found>}
      seek_none(open, r, 1n+k, turn, late, parts, cells, f)

def scan_none(+open: B.Sides, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From) ->
    {B.scan(ways, turn, parts, cells, f, nothing(open)) == None{} : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, parts, cells, f, nothing(open)), None{}, seek_none(open, ways, 0n, turn, True{}, parts, cells, f)) :
    {B.or_early(_, ways, turn, parts, cells, f, nothing(open)) == None{} : Maybe<&2, B.Found>}
  seek_none(open, ways, 0n, turn, False{}, parts, cells, f)

# ---- The update ----

def hands(+open: B.Sides, o: En.Ore, n: Nat, take: M.Item, +turn: Nat, count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, +w: B.Work) -> B.Moved:
  match o:
    case En.Coal{}:
      B.hand_out(0n, n, 0n, take, turn, Nil{}, count, parts, t, me, open, near, w)
    case En.Sand{}:
      B.hand_out(n, 0n, 0n, take, turn, Nil{}, count, parts, t, me, open, near, w)

def hands_some(+open: B.Sides, o: En.Ore, +k: Nat, +take: M.Item, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {En.out(o, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), offer(open, o)), parts, t, B.plain(me), w), 1n+k, take, turn, count, w) ==
      hands(open, o, 1n+k, take, turn, count, parts, t, me, near, w) : B.Moved}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def hands_zero(+open: B.Sides, o: En.Ore, +take: M.Item, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {En.out(o, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), nothing(open)), parts, t, B.plain(me), w), 0n, take, turn, count, w) ==
      hands(open, o, 0n, take, turn, count, parts, t, me, near, w) : B.Moved}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

law hands_is:
  for +open: B.Sides
  for +o: En.Ore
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
  for +h: M.Yes(clear(open, near))
  En.Handed(o, n, take, count, near, parts, t, me, w, hands(open, o, n, take, turn, count, parts, t, me, near, w))

def hands_is(open, o, n, take, turn, count, parts, t, me, near, w, v, h):
  match n:
    case 0n:
      %hands_zero(open, o, take, turn, count, parts, t, me, near, w) : En.Handed(o, 0n, take, count, near, parts, t, me, w, _)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), nothing(open)), None{}, scan_none(open, near, turn, parts, B.cells_of(w), B.plain(me))) :
        En.Handed(o, 0n, take, count, near, parts, t, me, w, En.out(o, B.emit(_, parts, t, B.plain(me), w), 0n, take, turn, count, w))
      %Equal.sym(B.Moved, En.out(o, None{}, 0n, take, turn, count, w), B.Moved{En.stock(o, 0n, take, turn, count, False{}), w}, En.out_none(o, 0n, take, turn, count, w)) :
        En.Handed(o, 0n, take, count, near, parts, t, me, w, _)
      Inl{(turn, ({==}, ({==}, Inl{{==}})))}
    case 1n++k:
      %hands_some(open, o, k, take, turn, count, parts, t, me, near, w) : En.Handed(o, 1n+k, take, count, near, parts, t, me, w, _)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), offer(open, o)), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.only(En.item(o), None{})),
          scan_same(open, near, turn, o, parts, B.cells_of(w), B.plain(me), h)) :
        En.Handed(o, 1n+k, take, count, near, parts, t, me, w, En.out(o, B.emit(_, parts, t, B.plain(me), w), 1n+k, take, turn, count, w))
      En.out_is(o, k, take, turn, count, near, parts, t, me, w, B.unload(parts, t, me, near, turn, B.only(En.item(o), None{}), w), Mo.unload_is(parts, t, me, near, turn, En.item(o), w, v))
