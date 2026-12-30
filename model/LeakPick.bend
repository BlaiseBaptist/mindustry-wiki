# What an unloader picks among its neighbours when an empty belt o comes first in
# its order: once any other neighbour gives an item, that item goes to o.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- Its list ----

# A neighbour other than o: it has no silicon to give, and moved last.
def other(p: B.Partner, +o: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>) -> Bool:
  match p:
    case B.Partner{+to, dir, used}:
      Nat.is_eq(used, 0n) && Bool.not(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), M.Silicon{}))

def others(ps: +List<B.Partner>, +o: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      other(p, o, parts, cells) && others(r, o, parts, cells)

def Slot(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, more: Data) -> Data:
  match b:
    case True{}:
      M.Both({p == B.Partner{o, rot, 1n+ud} : B.Partner}, Yes(others(r, o, parts, cells)))
    case False{}:
      M.Both(Yes(other(p, o, parts, cells)), more)

# o once, unused for longest; every other as above.
def Line(ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>) -> Data:
  match ps:
    case Nil{}:
      Empty
    case Con{+p, +r}:
      Sigma<&2, &2, Bool, b => Slot(b, p, r, o, rot, ud, parts, cells, Line(r, o, rot, ud, parts, cells))>

# ---- The same of their stats ----

def top(+o: Nat, +rot: Game.Rot, +u: Nat) -> B.Stat:
  B.Stat{o, rot, u, 0n, False{}, True{}}

def late(+u: Nat, s: B.Stat) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      Nat.is_eq(used, u)

def lates(ss: +List<B.Stat>, +u: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      late(u, s) && lates(r, u)

def Spot(b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, more: Data) -> Data:
  match b:
    case True{}:
      M.Both({s == top(o, rot, 1n+Nat.add(u, ud)) : B.Stat}, Yes(lates(r, u)))
    case False{}:
      M.Both(Yes(late(u, s)), more)

def Queue(ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat) -> Data:
  match ss:
    case Nil{}:
      Empty
    case Con{+s, +r}:
      Sigma<&2, &2, Bool, b => Spot(b, s, r, o, rot, ud, u, Queue(r, o, rot, ud, u))>

def others_late(ps: +List<B.Partner>, +o: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +h: Yes(others(ps, o, parts, cells))) -> Yes(lates(B.stats(ps, parts, cells, me, item), 0n)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +g = {Bool.not(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), M.Silicon{})) : Bool}
      M.joined(Nat.is_eq(used, 0n), lates(B.stats(r, parts, cells, me, item), 0n), M.left(Nat.is_eq(used, 0n), g, M.left(Nat.is_eq(used, 0n) && g, others(r, o, parts, cells), h)),
        others_late(r, o, parts, cells, me, item, M.right(Nat.is_eq(used, 0n) && g, others(r, o, parts, cells), h)))

# What o is.
def Mouth(+o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>) -> Data:
  M.Both({List.get(&2, B.Part, parts, o) == Some{B.Track{18790482, False{}, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}, {List.get(&2, B.Cell, cells, o) == Some{B.Belt{M.Empty{}, M.one(), nap}} : Maybe<&2, B.Cell>})

def mouth_part(+v: Nat, +rot: Game.Rot) -> Maybe<&2, B.Part>:
  Some{B.Track{18790482, False{}, rot, Some{v}, False{}}}

def mouth_cell(+nap: Nat) -> Maybe<&2, B.Cell>:
  Some{B.Belt{M.Empty{}, M.one(), nap}}

def mouth_open(rot: Game.Rot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +o: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item) -> {B.accepts(3n, parts, cells, Some{o}, mouth_part(v, rot), mouth_cell(nap), rot, B.plain(me), item) == True{} : Bool}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def mouth_stat(+o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, m: Mouth(o, rot, ud, v, nap, parts, cells)) ->
    {B.Stat{o, rot, 1n+ud, B.load_of(List.get(&2, B.Cell, cells, o), item), B.gives_at(List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), item),
      B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), rot, B.plain(me), item)} == top(o, rot, 1n+ud) : B.Stat}:
  (p, c) = m
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), mouth_part(v, rot), p) :
    {B.Stat{o, rot, 1n+ud, B.load_of(List.get(&2, B.Cell, cells, o), item), B.gives_at(_, List.get(&2, B.Cell, cells, o), item), B.accepts(3n, parts, cells, Some{o}, _, List.get(&2, B.Cell, cells, o), rot, B.plain(me), item)} == top(o, rot, 1n+ud) : B.Stat}
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, o), mouth_cell(nap), c) :
    {B.Stat{o, rot, 1n+ud, B.load_of(_, item), B.gives_at(mouth_part(v, rot), _, item), B.accepts(3n, parts, cells, Some{o}, mouth_part(v, rot), _, rot, B.plain(me), item)} == top(o, rot, 1n+ud) : B.Stat}
  %Equal.sym(Bool, B.accepts(3n, parts, cells, Some{o}, mouth_part(v, rot), mouth_cell(nap), rot, B.plain(me), item), True{}, mouth_open(rot, parts, cells, o, v, nap, me, item)) :
    {B.Stat{o, rot, 1n+ud, 0n, False{}, _} == top(o, rot, 1n+ud) : B.Stat}
  {==}

def stat_of(p: B.Partner, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> B.Stat:
  match p:
    case B.Partner{+to, +dir, used}:
      B.Stat{to, dir, used, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item),
        B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)}

def other_late(p: B.Partner, +o: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, h: Yes(other(p, o, parts, cells))) -> Yes(late(0n, stat_of(p, parts, cells, me, item))):
  match p:
    case B.Partner{+to, +dir, +used}:
      M.left(Nat.is_eq(used, 0n), Bool.not(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), M.Silicon{})), h)

def queue_at(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +m: Mouth(o, rot, ud, v, nap, parts, cells),
  h: Slot(b, p, r, o, rot, ud, parts, cells, Line(r, o, rot, ud, parts, cells)), next: Line(r, o, rot, ud, parts, cells) -> Queue(B.stats(r, parts, cells, me, item), o, rot, ud, 0n)) ->
    Spot(b, stat_of(p, parts, cells, me, item), B.stats(r, parts, cells, me, item), o, rot, ud, 0n, Queue(B.stats(r, parts, cells, me, item), o, rot, ud, 0n)):
  match b:
    case True{}:
      (e, g) = h
      ((%Equal.sym(B.Partner, p, B.Partner{o, rot, 1n+ud}, e) : {stat_of(_, parts, cells, me, item) == top(o, rot, 1n+ud) : B.Stat}
        mouth_stat(o, rot, ud, v, nap, parts, cells, me, item, m)), others_late(r, o, parts, cells, me, item, g))
    case False{}:
      (e, g) = h
      (other_late(p, o, parts, cells, me, item, e), next(g))

def queued(ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +m: Mouth(o, rot, ud, v, nap, parts, cells), h: Line(ps, o, rot, ud, parts, cells)) ->
    Queue(B.stats(ps, parts, cells, me, item), o, rot, ud, 0n):
  match ps:
    case Nil{}:
      h
    case Con{B.Partner{+to, +dir, +used}, +r}:
      (+b, g) = h
      (b, queue_at(b, B.Partner{to, dir, used}, r, o, rot, ud, v, nap, parts, cells, me, item, m, g, x => queued(r, o, rot, ud, v, nap, parts, cells, me, item, m, x)))

# ---- Sorted, o comes first ----

def bump_lates(ss: +List<B.Stat>, +u: Nat, +h: Yes(lates(ss, u))) -> Yes(lates(B.bump(ss), 1n+u)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      M.joined(Nat.is_eq(used, u), lates(B.bump(r), 1n+u), M.left(Nat.is_eq(used, u), lates(r, u), h), bump_lates(r, u, M.right(Nat.is_eq(used, u), lates(r, u), h)))

def bump_one(s: B.Stat) -> B.Stat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      B.Stat{to, dir, 1n+used, load, gives, takes}

def bump_late(s: B.Stat, +u: Nat, h: Yes(late(u, s))) -> Yes(late(1n+u, bump_one(s))):
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      h

def bump_spot(b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Spot(b, s, r, o, rot, ud, u, Queue(r, o, rot, ud, u)), next: Queue(r, o, rot, ud, u) -> Queue(B.bump(r), o, rot, ud, 1n+u)) ->
    Spot(b, bump_one(s), B.bump(r), o, rot, ud, 1n+u, Queue(B.bump(r), o, rot, ud, 1n+u)):
  match b:
    case True{}:
      (e, g) = h
      (Equal.cong(B.Stat, B.Stat, x => bump_one(x), s, top(o, rot, 1n+Nat.add(u, ud)), e), bump_lates(r, u, g))
    case False{}:
      (e, g) = h
      (bump_late(s, u, e), next(g))

def bump_queue(ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Queue(ss, o, rot, ud, u)) -> Queue(B.bump(ss), o, rot, ud, 1n+u):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      (+b, g) = h
      (b, bump_spot(b, B.Stat{to, dir, used, load, gives, takes}, r, o, rot, ud, u, g, x => bump_queue(r, o, rot, ud, u, x)))

def before_go(k: Nat, +ud: Nat, +used: Nat, +e: {used == 1n : Nat}) -> {Nat.is_lt(0n, k) || (Nat.is_eq(0n, k) && Nat.is_lt(used, 2n+ud)) == True{} : Bool}:
  match k:
    case 0n:
      %Equal.sym(Nat, used, 1n, e) : {Nat.is_lt(_, 2n+ud) == True{} : Bool}
      {==}
    case 1n+j:
      {==}

def after_go(k: Nat, +ud: Nat, +used: Nat, +e: {used == 1n : Nat}) -> {Nat.is_lt(k, 0n) || (Nat.is_eq(k, 0n) && Nat.is_lt(2n+ud, used)) == False{} : Bool}:
  match k:
    case 0n:
      %Equal.sym(Nat, used, 1n, e) : {Nat.is_lt(2n+ud, _) == False{} : Bool}
      {==}
    case 1n+j:
      {==}

def top_before(s: B.Stat, +o: Nat, +rot: Game.Rot, +ud: Nat, h: Yes(late(1n, s))) -> {B.before(top(o, rot, 2n+ud), s) == True{} : Bool}:
  match s:
    case B.Stat{to, dir, +used, +load, +gives, +takes}:
      before_go(B.key(load, gives, takes), ud, used, M.nat_sound(used, 1n, h))

def top_after(s: B.Stat, +o: Nat, +rot: Game.Rot, +ud: Nat, h: Yes(late(1n, s))) -> {B.before(s, top(o, rot, 2n+ud)) == False{} : Bool}:
  match s:
    case B.Stat{to, dir, +used, +load, +gives, +takes}:
      after_go(B.key(load, gives, takes), ud, used, M.nat_sound(used, 1n, h))

def Topped(ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat) -> Data:
  match ss:
    case Nil{}:
      Empty
    case Con{s, r}:
      {s == top(o, rot, 2n+ud) : B.Stat}

def insert_top(acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +h: Yes(lates(acc, 1n))) -> Topped(B.insert(top(o, rot, 2n+ud), acc), o, rot, ud):
  match acc:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      %Equal.sym(Bool, B.before(top(o, rot, 2n+ud), s), True{}, top_before(s, o, rot, ud, M.left(late(1n, s), lates(r, 1n), h))) : Topped(B.ins(_, top(o, rot, 2n+ud), s, r, u => B.insert(top(o, rot, 2n+ud), r)), o, rot, ud)
      {==}

def insert_past(acc: +List<B.Stat>, +s: B.Stat, +o: Nat, +rot: Game.Rot, +ud: Nat, +h: Yes(late(1n, s)), g: Topped(acc, o, rot, ud)) -> Topped(B.insert(s, acc), o, rot, ud):
  match acc:
    case Nil{}:
      Empty.absurd(Topped([s], o, rot, ud), g)
    case Con{+a, +r}:
      %Equal.sym(B.Stat, a, top(o, rot, 2n+ud), g) : Topped(B.ins(B.before(s, _), s, _, r, u => B.insert(s, r)), o, rot, ud)
      %Equal.sym(Bool, B.before(s, top(o, rot, 2n+ud)), False{}, top_after(s, o, rot, ud, h)) : Topped(B.ins(_, s, top(o, rot, 2n+ud), r, u => B.insert(s, r)), o, rot, ud)
      {==}

def late_ins(yes: Bool, +s: B.Stat, +a: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +hs: Yes(late(1n, s)), +ha: Yes(late(1n, a)), +hr: Yes(lates(rest, 1n)), hm: @u:Unit -> Yes(lates(more(u), 1n))) ->
    Yes(lates(B.ins(yes, s, a, rest, more), 1n)):
  match yes:
    case True{}:
      M.joined(late(1n, s), late(1n, a) && lates(rest, 1n), hs, M.joined(late(1n, a), lates(rest, 1n), ha, hr))
    case False{}:
      M.joined(late(1n, a), lates(more(Unit{}), 1n), ha, hm(Unit{}))

def late_insert(acc: +List<B.Stat>, +s: B.Stat, +hs: Yes(late(1n, s)), +h: Yes(lates(acc, 1n))) -> Yes(lates(B.insert(s, acc), 1n)):
  match acc:
    case Nil{}:
      M.joined(late(1n, s), True{}, hs, {==})
    case Con{+a, +r}:
      late_ins(B.before(s, a), s, a, r, u => B.insert(s, r), hs, M.left(late(1n, a), lates(r, 1n), h), M.right(late(1n, a), lates(r, 1n), h), u => late_insert(r, s, hs, M.right(late(1n, a), lates(r, 1n), h)))

def sort_past(ss: +List<B.Stat>, +acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +h: Yes(lates(ss, 1n)), g: Topped(acc, o, rot, ud)) -> Topped(B.sort(ss, acc), o, rot, ud):
  match ss:
    case Nil{}:
      g
    case Con{+s, +r}:
      sort_past(r, B.insert(s, acc), o, rot, ud, M.right(late(1n, s), lates(r, 1n), h), insert_past(acc, s, o, rot, ud, M.left(late(1n, s), lates(r, 1n), h), g))

def sort_spot(b: Bool, +s: B.Stat, +r: +List<B.Stat>, +acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +g: Yes(lates(acc, 1n)), h: Spot(b, s, r, o, rot, ud, 1n, Queue(r, o, rot, ud, 1n)),
  next: Yes(lates(B.insert(s, acc), 1n)) -> Queue(r, o, rot, ud, 1n) -> Topped(B.sort(r, B.insert(s, acc)), o, rot, ud)) -> Topped(B.sort(r, B.insert(s, acc)), o, rot, ud):
  match b:
    case True{}:
      (e, l) = h
      %Equal.sym(B.Stat, s, top(o, rot, 2n+ud), e) : Topped(B.sort(r, B.insert(_, acc)), o, rot, ud)
      sort_past(r, B.insert(top(o, rot, 2n+ud), acc), o, rot, ud, l, insert_top(acc, o, rot, ud, g))
    case False{}:
      (e, l) = h
      next(late_insert(acc, s, e, g), l)

def sort_queue(ss: +List<B.Stat>, +acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +g: Yes(lates(acc, 1n)), h: Queue(ss, o, rot, ud, 1n)) -> Topped(B.sort(ss, acc), o, rot, ud):
  match ss:
    case Nil{}:
      Empty.absurd(Topped(acc, o, rot, ud), h)
    case Con{+s, +r}:
      (b, x) = h
      sort_spot(b, s, r, acc, o, rot, ud, g, x, g2 => q => sort_queue(r, B.insert(s, acc), o, rot, ud, g2, q))

def topped_first(ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, h: Topped(ss, o, rot, ud)) -> {B.first_taker(ss) == Some{top(o, rot, 2n+ud)} : Maybe<&2, B.Stat>}:
  match ss:
    case Nil{}:
      Empty.absurd({None{} == Some{top(o, rot, 2n+ud)} : Maybe<&2, B.Stat>}, h)
    case Con{+s, +r}:
      %Equal.sym(B.Stat, s, top(o, rot, 2n+ud), h) : {B.first_if(B.takes_of(_), _, u => B.first_taker(r)) == Some{top(o, rot, 2n+ud)} : Maybe<&2, B.Stat>}
      {==}

# ---- A giver stays one ----

def giver(ss: +List<B.Stat>) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{s, r}:
      B.gives_of(s) || giver(r)

def or_mono(a: Bool, b: Bool, c: Bool, h: Yes(b) -> Yes(c), e: Yes(a || b)) -> Yes(a || c):
  match a:
    case True{}:
      {==}
    case False{}:
      h(e)

def bump_giver(ss: +List<B.Stat>, h: Yes(giver(ss))) -> Yes(giver(B.bump(ss))):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{to, dir, used, load, +gives, takes}, +r}:
      or_mono(gives, giver(r), giver(B.bump(r)), x => bump_giver(r, x), h)

def or_turn(a: Bool, b: Bool, c: Bool, h: Yes(a || (b || c))) -> Yes(b || (a || c)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      h

def or_assoc(a: Bool, b: Bool, c: Bool, h: Yes((a || b) || c)) -> Yes(a || (b || c)):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def ins_giver(yes: Bool, +s: B.Stat, +a: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, h: Yes(B.gives_of(s) || (B.gives_of(a) || giver(rest))), hm: @u:Unit -> Yes(B.gives_of(s) || giver(rest)) -> Yes(giver(more(u)))) ->
    Yes(giver(B.ins(yes, s, a, rest, more))):
  match yes:
    case True{}:
      h
    case False{}:
      or_mono(B.gives_of(a), B.gives_of(s) || giver(rest), giver(more(Unit{})), hm(Unit{}), or_turn(B.gives_of(s), B.gives_of(a), giver(rest), h))

def insert_giver(acc: +List<B.Stat>, +s: B.Stat, h: Yes(B.gives_of(s) || giver(acc))) -> Yes(giver(B.insert(s, acc))):
  match acc:
    case Nil{}:
      h
    case Con{+a, +r}:
      ins_giver(B.before(s, a), s, a, r, u => B.insert(s, r), h, u => x => insert_giver(r, s, x))

def sort_giver(ss: +List<B.Stat>, +acc: +List<B.Stat>, h: Yes(giver(ss) || giver(acc))) -> Yes(giver(B.sort(ss, acc))):
  match ss:
    case Nil{}:
      h
    case Con{+s, +r}:
      sort_giver(r, B.insert(s, acc), or_mono(giver(r), B.gives_of(s) || giver(acc), giver(B.insert(s, acc)), x => insert_giver(acc, s, x), or_turn(B.gives_of(s), giver(r), giver(acc), or_assoc(B.gives_of(s), giver(r), giver(acc), h))))

def GivesOne(m: Maybe<&2, B.Stat>) -> Data:
  match m:
    case None{}:
      Empty
    case Some{s}:
      Yes(B.gives_of(s))

def later_gives(m: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, h: GivesOne(m)) -> GivesOne(B.last_if(m, yes, s)):
  match m yes:
    case None{} yes:
      Empty.absurd(GivesOne(B.last_if(None{}, yes, s)), h)
    case Some{x} yes:
      h

# The last giver found gives, if one is found.
def FoundGives(m: Maybe<&2, B.Stat>) -> Data:
  match m:
    case None{}:
      Unit
    case Some{s}:
      Yes(B.gives_of(s))

def found_if(m: Maybe<&2, B.Stat>, q: Bool, +s: B.Stat, +e: {B.gives_of(s) == q : Bool}, h: FoundGives(m)) -> FoundGives(B.last_if(m, q, s)):
  match m q:
    case None{} True{}:
      e
    case None{} False{}:
      Unit{}
    case Some{x} q:
      h

def last_none(ss: +List<B.Stat>) -> FoundGives(B.last_giver(ss)):
  match ss:
    case Nil{}:
      Unit{}
    case Con{+s, +r}:
      found_if(B.last_giver(r), B.gives_of(s), s, {==}, last_none(r))

def last_pick(q: Bool, +g: Bool, m: Maybe<&2, B.Stat>, +s: B.Stat, +e: {B.gives_of(s) == q : Bool}, h: Yes(q || g), k: FoundGives(m), next: Yes(g) -> GivesOne(m)) -> GivesOne(B.last_if(m, q, s)):
  match q m:
    case True{} None{}:
      e
    case True{} Some{x}:
      k
    case False{} None{}:
      next(h)
    case False{} Some{x}:
      k

def last_gives(ss: +List<B.Stat>, h: Yes(giver(ss))) -> GivesOne(B.last_giver(ss)):
  match ss:
    case Nil{}:
      Empty.absurd(Empty, M.clash(h))
    case Con{+s, +r}:
      last_pick(B.gives_of(s), giver(r), B.last_giver(r), s, {==}, h, last_none(r), x => last_gives(r, x))

# ---- An item can move exactly if some neighbour gives it ----

def taker(ss: +List<B.Stat>) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{s, r}:
      B.takes_of(s) || taker(r)

def have_giver_go(takes: Bool, +gives: Bool, k: Bool, +r: +List<B.Stat>, h: Yes(takes || taker(r)), next: @kk:Bool -> Yes(taker(r)) -> Yes(B.distinct(r, True{}, kk))) ->
    Yes(((True{} && takes) || (k && gives)) || B.distinct(r, True{} || gives, k || takes)):
  match takes gives k:
    case True{} gives k:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      next(False{}, h)
    case False{} False{} True{}:
      next(True{}, h)
    case False{} False{} False{}:
      next(False{}, h)

def have_giver(ss: +List<B.Stat>, k: Bool, h: Yes(taker(ss))) -> Yes(B.distinct(ss, True{}, k)):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{to, dir, used, load, +gives, +takes}, +r}:
      have_giver_go(takes, gives, k, r, h, kk => x => have_giver(r, kk, x))

def have_taker_go(gives: Bool, +takes: Bool, g: Bool, +r: +List<B.Stat>, h: Yes(gives || giver(r)), next: @gg:Bool -> Yes(giver(r)) -> Yes(B.distinct(r, gg, True{}))) ->
    Yes(((g && takes) || (True{} && gives)) || B.distinct(r, g || gives, True{} || takes)):
  match gives takes g:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} False{} True{}:
      next(True{}, h)
    case False{} True{} False{}:
      next(False{}, h)
    case False{} False{} False{}:
      next(False{}, h)

def have_taker(ss: +List<B.Stat>, g: Bool, h: Yes(giver(ss))) -> Yes(B.distinct(ss, g, True{})):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{to, dir, used, load, +gives, +takes}, +r}:
      have_taker_go(gives, takes, g, r, h, gg => x => have_taker(r, gg, x))

def queue_taker_go(b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Spot(b, s, r, o, rot, ud, u, Queue(r, o, rot, ud, u)), next: Queue(r, o, rot, ud, u) -> Yes(taker(r))) -> Yes(B.takes_of(s) || taker(r)):
  match b:
    case True{}:
      (e, g) = h
      %Equal.sym(B.Stat, s, top(o, rot, 1n+Nat.add(u, ud)), e) : Yes(B.takes_of(_) || taker(r))
      {==}
    case False{}:
      (e, g) = h
      V.or_r(B.takes_of(s), taker(r), next(g))

def queue_taker(ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Queue(ss, o, rot, ud, u)) -> Yes(taker(ss)):
  match ss:
    case Nil{}:
      Empty.absurd(Yes(False{}), h)
    case Con{+s, +r}:
      (b, x) = h
      queue_taker_go(b, s, r, o, rot, ud, u, x, y => queue_taker(r, o, rot, ud, u, y))

def dist(s: B.Stat, +r: +List<B.Stat>, +g: Bool, +k: Bool) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      ((g && takes) || (k && gives)) || B.distinct(r, g || gives, k || takes)

def dist_top(g: Bool, k: Bool, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +u: Nat, i: Yes(giver(r))) -> Yes(dist(top(o, rot, u), r, g, k)):
  match g k:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      have_taker(r, False{}, i)
    case False{} False{}:
      have_taker(r, False{}, i)

def dist_other(gives: Bool, takes: Bool, g: Bool, k: Bool, +r: +List<B.Stat>, +q: Yes(taker(r)), i: Yes(gives || giver(r)), next: Yes(giver(r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) ->
    Yes(((g && takes) || (k && gives)) || B.distinct(r, g || gives, k || takes)):
  match gives takes g k:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      have_giver(r, True{}, q)
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      have_giver(r, False{}, q)
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      have_giver(r, False{}, q)
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      next(i, False{}, True{})
    case False{} True{} False{} False{}:
      next(i, False{}, True{})
    case False{} False{} True{} True{}:
      have_giver(r, True{}, q)
    case False{} False{} True{} False{}:
      have_giver(r, False{}, q)
    case False{} False{} False{} True{}:
      next(i, False{}, True{})
    case False{} False{} False{} False{}:
      next(i, False{}, False{})

def dist_split(s: B.Stat, +r: +List<B.Stat>, +g: Bool, +k: Bool, +q: Yes(taker(r)), i: Yes(B.gives_of(s) || giver(r)), next: Yes(giver(r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) -> Yes(dist(s, r, g, k)):
  match s:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      dist_other(gives, takes, g, k, r, q, i, next)

def moves_other(+s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, +l: Queue(r, o, rot, ud, u), i: Yes(B.gives_of(s) || giver(r)), +g: Bool, +k: Bool,
  next: Queue(r, o, rot, ud, u) -> Yes(giver(r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) -> Yes(dist(s, r, g, k)):
  dist_split(s, r, g, k, queue_taker(r, o, rot, ud, u, l), i, j => next(l, j))

def moves_go(b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Spot(b, s, r, o, rot, ud, u, Queue(r, o, rot, ud, u)), i: Yes(B.gives_of(s) || giver(r)), +g: Bool, +k: Bool,
  next: Queue(r, o, rot, ud, u) -> Yes(giver(r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) -> Yes(dist(s, r, g, k)):
  match b:
    case True{}:
      (+e, l) = h
      %Equal.sym(B.Stat, s, top(o, rot, 1n+Nat.add(u, ud)), e) : Yes(dist(_, r, g, k))
      dist_top(g, k, r, o, rot, 1n+Nat.add(u, ud), (%e : Yes(B.gives_of(_) || giver(r))
        i))
    case False{}:
      (e, l) = h
      moves_other(s, r, o, rot, ud, u, l, i, g, k, next)

# With o in the list, one that gives is enough.
def moves(ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, +h: Queue(ss, o, rot, ud, u), i: Yes(giver(ss)), g: Bool, k: Bool) -> Yes(B.distinct(ss, g, k)):
  match ss:
    case Nil{}:
      Empty.absurd(Yes(False{}), h)
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      (b, x) = h
      moves_go(b, B.Stat{to, dir, used, load, gives, takes}, r, o, rot, ud, u, x, i, g, k, q => j => gg => kk => moves(r, o, rot, ud, u, q, j, gg, kk))

def nor(a: Bool, b: Bool, +e: No(a), +f: No(b)) -> No(a || b):
  match a:
    case True{}:
      e
    case False{}:
      f

def no_giver_go(gives: Bool, takes: Bool, k: Bool, +r: +List<B.Stat>, h: No(gives || giver(r)), next: @kk:Bool -> No(giver(r)) -> No(B.distinct(r, False{}, kk))) ->
    No(((False{} && takes) || (k && gives)) || B.distinct(r, False{} || gives, k || takes)):
  match gives takes k:
    case True{} takes k:
      Empty.absurd(No(((False{} && takes) || (k && True{})) || B.distinct(r, True{}, k || takes)), A.true_false(h))
    case False{} True{} True{}:
      next(True{}, h)
    case False{} True{} False{}:
      next(True{}, h)
    case False{} False{} True{}:
      next(True{}, h)
    case False{} False{} False{}:
      next(False{}, h)

def no_giver(ss: +List<B.Stat>, g: Bool, k: Bool, h: No(giver(ss)), e: No(g)) -> No(B.distinct(ss, g, k)):
  match ss g:
    case Nil{} g:
      {==}
    case Con{s, r} True{}:
      Empty.absurd(No(B.distinct(s <> r, True{}, k)), A.true_false(e))
    case Con{B.Stat{to, dir, used, load, +gives, +takes}, +r} False{}:
      no_giver_go(gives, takes, k, r, h, kk => x => no_giver(r, False{}, kk, x, {==}))

# Nobody gives silicon.
def others_mute(ps: +List<B.Partner>, +o: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +h: Yes(others(ps, o, parts, cells))) -> No(giver(B.stats(ps, parts, cells, me, M.Silicon{}))):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +g = {B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), M.Silicon{}) : Bool}
      nor(g, giver(B.stats(r, parts, cells, me, M.Silicon{})), V.not_no(g, M.right(Nat.is_eq(used, 0n), Bool.not(g), M.left(Nat.is_eq(used, 0n) && Bool.not(g), others(r, o, parts, cells), h))),
        others_mute(r, o, parts, cells, me, M.right(Nat.is_eq(used, 0n) && Bool.not(g), others(r, o, parts, cells), h)))

def other_mute(p: B.Partner, +o: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +h: Yes(other(p, o, parts, cells))) -> No(B.gives_of(stat_of(p, parts, cells, me, M.Silicon{}))):
  match p:
    case B.Partner{+to, +dir, +used}:
      +g = {B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), M.Silicon{}) : Bool}
      V.not_no(g, M.right(Nat.is_eq(used, 0n), Bool.not(g), h))

def mute_at(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +m: Mouth(o, rot, ud, v, nap, parts, cells),
  h: Slot(b, p, r, o, rot, ud, parts, cells, Line(r, o, rot, ud, parts, cells)), next: Line(r, o, rot, ud, parts, cells) -> No(giver(B.stats(r, parts, cells, me, M.Silicon{})))) ->
    No(B.gives_of(stat_of(p, parts, cells, me, M.Silicon{})) || giver(B.stats(r, parts, cells, me, M.Silicon{}))):
  match b:
    case True{}:
      (e, g) = h
      nor(B.gives_of(stat_of(p, parts, cells, me, M.Silicon{})), giver(B.stats(r, parts, cells, me, M.Silicon{})),
        (%Equal.sym(B.Partner, p, B.Partner{o, rot, 1n+ud}, e) : No(B.gives_of(stat_of(_, parts, cells, me, M.Silicon{})))
          %Equal.sym(B.Stat, stat_of(B.Partner{o, rot, 1n+ud}, parts, cells, me, M.Silicon{}), top(o, rot, 1n+ud), mouth_stat(o, rot, ud, v, nap, parts, cells, me, M.Silicon{}, m)) : No(B.gives_of(_))
          {==}), others_mute(r, o, parts, cells, me, g))
    case False{}:
      (e, g) = h
      nor(B.gives_of(stat_of(p, parts, cells, me, M.Silicon{})), giver(B.stats(r, parts, cells, me, M.Silicon{})), other_mute(p, o, parts, cells, me, e), next(g))

def mute(ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +m: Mouth(o, rot, ud, v, nap, parts, cells), h: Line(ps, o, rot, ud, parts, cells)) ->
    No(giver(B.stats(ps, parts, cells, me, M.Silicon{}))):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      (b, g) = h
      mute_at(b, B.Partner{to, dir, used}, r, o, rot, ud, v, nap, parts, cells, me, m, g, x => mute(r, o, rot, ud, v, nap, parts, cells, me, m, x))

# ---- A smelter in the list that holds an item gives it ----

def listed(ps: +List<B.Partner>, +j: Nat) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{B.Partner{to, dir, used}, r}:
      Nat.is_eq(to, j) || listed(r, j)

def listed_pick(q: Bool, +to: Nat, +j: Nat, +g: Bool, +l: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +e: {Nat.is_eq(to, j) == q : Bool}, +h: Yes(B.gives_at(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, cells, j), item)),
  i: Yes(q || l), next: Yes(l) -> Yes(g)) -> Yes(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item) || g):
  match q:
    case True{}:
      %Equal.sym(Nat, to, j, M.nat_sound(to, j, e)) : Yes(B.gives_at(List.get(&2, B.Part, parts, _), List.get(&2, B.Cell, cells, _), item) || g)
      V.or_l(B.gives_at(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, cells, j), item), g, h)
    case False{}:
      V.or_r(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), g, next(i))

def listed_gives(ps: +List<B.Partner>, +j: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, l: Yes(listed(ps, j)), +h: Yes(B.gives_at(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, cells, j), item))) ->
    Yes(giver(B.stats(ps, parts, cells, me, item))):
  match ps:
    case Nil{}:
      l
    case Con{B.Partner{+to, +dir, +used}, +r}:
      listed_pick(Nat.is_eq(to, j), to, j, giver(B.stats(r, parts, cells, me, item)), listed(r, j), parts, cells, item, {==}, h, l, x => listed_gives(r, j, parts, cells, me, item, x, h))
