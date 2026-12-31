import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# What an unloader picks among its neighbours when an empty belt o comes first in
# its order: once any other neighbour gives an item, that item goes to o. This is
# LeakPick.bend of t3/finish-bend-proof (commit 9bb36629), rewritten for the blocks of
# any recipe (GenBlocks): gr says how much each kind of block holds, go is the product.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def or_l(a: Bool, -b: Bool, e: Yes(a)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(b), A.false_true(e))

def or_r(a: Bool, -b: Bool, e: Yes(b)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def not_no(a: Bool, e: Yes(Bool.not(a))) -> No(a):
  match a:
    case True{}:
      Empty.absurd(No(True{}), A.false_true(e))
    case False{}:
      {==}

# ---- Its list ----

# A neighbour other than o: it has no silicon to give, and moved last.
def other(+gr: G.Grain, +go: Nat, p: B.Partner, +o: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>) -> Bool:
  match p:
    case B.Partner{+to, dir, used}:
      Nat.is_eq(used, 0n) && Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go))

def others(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +o: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      other(gr, go, p, o, parts, cells) && others(gr, go, r, o, parts, cells)

def Slot(+gr: G.Grain, +go: Nat, b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, more: Data) -> Data:
  match b:
    case True{}:
      M.Both({p == B.Partner{o, rot, 1n+ud} : B.Partner}, Yes(others(gr, go, r, o, parts, cells)))
    case False{}:
      M.Both(Yes(other(gr, go, p, o, parts, cells)), more)

# o once, unused for longest; every other as above.
def Line(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>) -> Data:
  match ps:
    case Nil{}:
      Empty
    case Con{+p, +r}:
      Sigma<&2, &2, Bool, b => Slot(gr, go, b, p, r, o, rot, ud, parts, cells, Line(gr, go, r, o, rot, ud, parts, cells))>

# ---- The same of their stats ----

def top(+gr: G.Grain, +go: Nat, +o: Nat, +rot: Game.Rot, +u: Nat) -> B.Stat:
  B.Stat{o, rot, u, 0n, False{}, True{}}

def late(+gr: G.Grain, +go: Nat, +u: Nat, s: B.Stat) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      Nat.is_eq(used, u)

def lates(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +u: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      late(gr, go, u, s) && lates(gr, go, r, u)

def Spot(+gr: G.Grain, +go: Nat, b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, more: Data) -> Data:
  match b:
    case True{}:
      M.Both({s == top(gr, go, o, rot, 1n+Nat.add(u, ud)) : B.Stat}, Yes(lates(gr, go, r, u)))
    case False{}:
      M.Both(Yes(late(gr, go, u, s)), more)

def Queue(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat) -> Data:
  match ss:
    case Nil{}:
      Empty
    case Con{+s, +r}:
      Sigma<&2, &2, Bool, b => Spot(gr, go, b, s, r, o, rot, ud, u, Queue(gr, go, r, o, rot, ud, u))>

def others_late(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +o: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +h: Yes(others(gr, go, ps, o, parts, cells))) -> Yes(lates(gr, go, G.stats(ps, parts, cells, me, item, gr), 0n)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +g = {Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go)) : Bool}
      M.joined(Nat.is_eq(used, 0n), lates(gr, go, G.stats(r, parts, cells, me, item, gr), 0n), M.left(Nat.is_eq(used, 0n), g, M.left(Nat.is_eq(used, 0n) && g, others(gr, go, r, o, parts, cells), h)),
        others_late(gr, go, r, o, parts, cells, me, item, M.right(Nat.is_eq(used, 0n) && g, others(gr, go, r, o, parts, cells), h)))

# What o is.
def Mouth(+gr: G.Grain, +go: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>) -> Data:
  M.Both({List.get(&2, G.Part, parts, o) == Some{G.Track{18790482, False{}, rot, Some{v}, False{}}} : Maybe<&2, G.Part>}, {List.get(&2, G.Cell, cells, o) == Some{G.Belt{G.Empty{}, M.one(), nap}} : Maybe<&2, G.Cell>})

def mouth_part(+gr: G.Grain, +go: Nat, +v: Nat, +rot: Game.Rot) -> Maybe<&2, G.Part>:
  Some{G.Track{18790482, False{}, rot, Some{v}, False{}}}

def mouth_cell(+gr: G.Grain, +go: Nat, +nap: Nat) -> Maybe<&2, G.Cell>:
  Some{G.Belt{G.Empty{}, M.one(), nap}}

def mouth_open(+gr: G.Grain, +go: Nat, rot: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +o: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: Nat) -> {G.accepts(3n, parts, cells, Some{o}, mouth_part(gr, go, v, rot), mouth_cell(gr, go, nap), rot, B.plain(me), item) == True{} : Bool}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def no_load(gr: G.Grain, +go: Nat, +nap: Nat, +item: Nat) -> {G.load_of(gr, Some{G.Belt{G.Empty{}, M.one(), nap}}, item) == 0n : Nat}:
  match gr:
    case G.Grain{full, +belt, bridge}:
      A.mul_zero(belt)

def mouth_stat(+gr: G.Grain, +go: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, m: Mouth(gr, go, o, rot, ud, v, nap, parts, cells)) ->
    {B.Stat{o, rot, 1n+ud, G.load_of(gr, List.get(&2, G.Cell, cells, o), item), G.gives_at(List.get(&2, G.Part, parts, o), List.get(&2, G.Cell, cells, o), item),
      G.accepts(3n, parts, cells, Some{o}, List.get(&2, G.Part, parts, o), List.get(&2, G.Cell, cells, o), rot, B.plain(me), item)} == top(gr, go, o, rot, 1n+ud) : B.Stat}:
  (p, c) = m
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, o), mouth_part(gr, go, v, rot), p) :
    {B.Stat{o, rot, 1n+ud, G.load_of(gr, List.get(&2, G.Cell, cells, o), item), G.gives_at(_, List.get(&2, G.Cell, cells, o), item), G.accepts(3n, parts, cells, Some{o}, _, List.get(&2, G.Cell, cells, o), rot, B.plain(me), item)} == top(gr, go, o, rot, 1n+ud) : B.Stat}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, o), mouth_cell(gr, go, nap), c) :
    {B.Stat{o, rot, 1n+ud, G.load_of(gr, _, item), G.gives_at(mouth_part(gr, go, v, rot), _, item), G.accepts(3n, parts, cells, Some{o}, mouth_part(gr, go, v, rot), _, rot, B.plain(me), item)} == top(gr, go, o, rot, 1n+ud) : B.Stat}
  %Equal.sym(Nat, G.load_of(gr, mouth_cell(gr, go, nap), item), 0n, no_load(gr, go, nap, item)) :
    {B.Stat{o, rot, 1n+ud, _, False{}, G.accepts(3n, parts, cells, Some{o}, mouth_part(gr, go, v, rot), mouth_cell(gr, go, nap), rot, B.plain(me), item)} == top(gr, go, o, rot, 1n+ud) : B.Stat}
  %Equal.sym(Bool, G.accepts(3n, parts, cells, Some{o}, mouth_part(gr, go, v, rot), mouth_cell(gr, go, nap), rot, B.plain(me), item), True{}, mouth_open(gr, go, rot, parts, cells, o, v, nap, me, item)) :
    {B.Stat{o, rot, 1n+ud, 0n, False{}, _} == top(gr, go, o, rot, 1n+ud) : B.Stat}
  {==}

def stat_of(+gr: G.Grain, +go: Nat, p: B.Partner, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat) -> B.Stat:
  match p:
    case B.Partner{+to, +dir, used}:
      B.Stat{to, dir, used, G.load_of(gr, List.get(&2, G.Cell, cells, to), item), G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), item),
        G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, B.plain(me), item)}

def other_late(+gr: G.Grain, +go: Nat, p: B.Partner, +o: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, h: Yes(other(gr, go, p, o, parts, cells))) -> Yes(late(gr, go, 0n, stat_of(gr, go, p, parts, cells, me, item))):
  match p:
    case B.Partner{+to, +dir, +used}:
      M.left(Nat.is_eq(used, 0n), Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go)), h)

def queue_at(+gr: G.Grain, +go: Nat, b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +m: Mouth(gr, go, o, rot, ud, v, nap, parts, cells),
  h: Slot(gr, go, b, p, r, o, rot, ud, parts, cells, Line(gr, go, r, o, rot, ud, parts, cells)), next: Line(gr, go, r, o, rot, ud, parts, cells) -> Queue(gr, go, G.stats(r, parts, cells, me, item, gr), o, rot, ud, 0n)) ->
    Spot(gr, go, b, stat_of(gr, go, p, parts, cells, me, item), G.stats(r, parts, cells, me, item, gr), o, rot, ud, 0n, Queue(gr, go, G.stats(r, parts, cells, me, item, gr), o, rot, ud, 0n)):
  match b:
    case True{}:
      (e, g) = h
      ((%Equal.sym(B.Partner, p, B.Partner{o, rot, 1n+ud}, e) : {stat_of(gr, go, _, parts, cells, me, item) == top(gr, go, o, rot, 1n+ud) : B.Stat}
        mouth_stat(gr, go, o, rot, ud, v, nap, parts, cells, me, item, m)), others_late(gr, go, r, o, parts, cells, me, item, g))
    case False{}:
      (e, g) = h
      (other_late(gr, go, p, o, parts, cells, me, item, e), next(g))

def queued(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +m: Mouth(gr, go, o, rot, ud, v, nap, parts, cells), h: Line(gr, go, ps, o, rot, ud, parts, cells)) ->
    Queue(gr, go, G.stats(ps, parts, cells, me, item, gr), o, rot, ud, 0n):
  match ps:
    case Nil{}:
      h
    case Con{B.Partner{+to, +dir, +used}, +r}:
      (+b, g) = h
      (b, queue_at(gr, go, b, B.Partner{to, dir, used}, r, o, rot, ud, v, nap, parts, cells, me, item, m, g, x => queued(gr, go, r, o, rot, ud, v, nap, parts, cells, me, item, m, x)))

# ---- Sorted, o comes first ----

def bump_lates(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +u: Nat, +h: Yes(lates(gr, go, ss, u))) -> Yes(lates(gr, go, B.bump(ss), 1n+u)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      M.joined(Nat.is_eq(used, u), lates(gr, go, B.bump(r), 1n+u), M.left(Nat.is_eq(used, u), lates(gr, go, r, u), h), bump_lates(gr, go, r, u, M.right(Nat.is_eq(used, u), lates(gr, go, r, u), h)))

def bump_one(+gr: G.Grain, +go: Nat, s: B.Stat) -> B.Stat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      B.Stat{to, dir, 1n+used, load, gives, takes}

def bump_late(+gr: G.Grain, +go: Nat, s: B.Stat, +u: Nat, h: Yes(late(gr, go, u, s))) -> Yes(late(gr, go, 1n+u, bump_one(gr, go, s))):
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      h

def bump_spot(+gr: G.Grain, +go: Nat, b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Spot(gr, go, b, s, r, o, rot, ud, u, Queue(gr, go, r, o, rot, ud, u)), next: Queue(gr, go, r, o, rot, ud, u) -> Queue(gr, go, B.bump(r), o, rot, ud, 1n+u)) ->
    Spot(gr, go, b, bump_one(gr, go, s), B.bump(r), o, rot, ud, 1n+u, Queue(gr, go, B.bump(r), o, rot, ud, 1n+u)):
  match b:
    case True{}:
      (e, g) = h
      (Equal.cong(B.Stat, B.Stat, x => bump_one(gr, go, x), s, top(gr, go, o, rot, 1n+Nat.add(u, ud)), e), bump_lates(gr, go, r, u, g))
    case False{}:
      (e, g) = h
      (bump_late(gr, go, s, u, e), next(g))

def bump_queue(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Queue(gr, go, ss, o, rot, ud, u)) -> Queue(gr, go, B.bump(ss), o, rot, ud, 1n+u):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      (+b, g) = h
      (b, bump_spot(gr, go, b, B.Stat{to, dir, used, load, gives, takes}, r, o, rot, ud, u, g, x => bump_queue(gr, go, r, o, rot, ud, u, x)))

def before_go(+gr: G.Grain, +go: Nat, k: Nat, +ud: Nat, +used: Nat, +e: {used == 1n : Nat}) -> {Nat.is_lt(0n, k) || (Nat.is_eq(0n, k) && Nat.is_lt(used, 2n+ud)) == True{} : Bool}:
  match k:
    case 0n:
      %Equal.sym(Nat, used, 1n, e) : {Nat.is_lt(_, 2n+ud) == True{} : Bool}
      {==}
    case 1n+j:
      {==}

def after_go(+gr: G.Grain, +go: Nat, k: Nat, +ud: Nat, +used: Nat, +e: {used == 1n : Nat}) -> {Nat.is_lt(k, 0n) || (Nat.is_eq(k, 0n) && Nat.is_lt(2n+ud, used)) == False{} : Bool}:
  match k:
    case 0n:
      %Equal.sym(Nat, used, 1n, e) : {Nat.is_lt(2n+ud, _) == False{} : Bool}
      {==}
    case 1n+j:
      {==}

def key_top(+gr: G.Grain) -> {G.key(G.full_of(gr), 0n, False{}, True{}) == 0n : Nat}:
  +f = {G.full_of(gr) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+f), 0n), 0n, A.mul_zero(Nat.mul(2n, 1n+f))) : {Nat.add(_, Nat.add(Nat.mul(1n+f, 0n), 0n)) == 0n : Nat}
  %Equal.sym(Nat, Nat.mul(1n+f, 0n), 0n, A.mul_zero(1n+f)) : {Nat.add(_, 0n) == 0n : Nat}
  {==}

def top_before(+gr: G.Grain, +go: Nat, s: B.Stat, +o: Nat, +rot: Game.Rot, +ud: Nat, h: Yes(late(gr, go, 1n, s))) -> {G.before(G.full_of(gr), top(gr, go, o, rot, 2n+ud), s) == True{} : Bool}:
  match s:
    case B.Stat{to, dir, +used, +load, +gives, +takes}:
      %Equal.sym(Nat, G.key(G.full_of(gr), 0n, False{}, True{}), 0n, key_top(gr)) : {Nat.is_lt(_, G.key(G.full_of(gr), load, gives, takes)) || (Nat.is_eq(_, G.key(G.full_of(gr), load, gives, takes)) && Nat.is_lt(used, 2n+ud)) == True{} : Bool}
      before_go(gr, go, G.key(G.full_of(gr), load, gives, takes), ud, used, M.nat_sound(used, 1n, h))

def top_after(+gr: G.Grain, +go: Nat, s: B.Stat, +o: Nat, +rot: Game.Rot, +ud: Nat, h: Yes(late(gr, go, 1n, s))) -> {G.before(G.full_of(gr), s, top(gr, go, o, rot, 2n+ud)) == False{} : Bool}:
  match s:
    case B.Stat{to, dir, +used, +load, +gives, +takes}:
      %Equal.sym(Nat, G.key(G.full_of(gr), 0n, False{}, True{}), 0n, key_top(gr)) : {Nat.is_lt(G.key(G.full_of(gr), load, gives, takes), _) || (Nat.is_eq(G.key(G.full_of(gr), load, gives, takes), _) && Nat.is_lt(2n+ud, used)) == False{} : Bool}
      after_go(gr, go, G.key(G.full_of(gr), load, gives, takes), ud, used, M.nat_sound(used, 1n, h))

def Topped(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat) -> Data:
  match ss:
    case Nil{}:
      Empty
    case Con{s, r}:
      {s == top(gr, go, o, rot, 2n+ud) : B.Stat}

def insert_top(+gr: G.Grain, +go: Nat, acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +h: Yes(lates(gr, go, acc, 1n))) -> Topped(gr, go, G.insert(G.full_of(gr), top(gr, go, o, rot, 2n+ud), acc), o, rot, ud):
  match acc:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      %Equal.sym(Bool, G.before(G.full_of(gr), top(gr, go, o, rot, 2n+ud), s), True{}, top_before(gr, go, s, o, rot, ud, M.left(late(gr, go, 1n, s), lates(gr, go, r, 1n), h))) : Topped(gr, go, B.ins(_, top(gr, go, o, rot, 2n+ud), s, r, u => G.insert(G.full_of(gr), top(gr, go, o, rot, 2n+ud), r)), o, rot, ud)
      {==}

def insert_past(+gr: G.Grain, +go: Nat, acc: +List<B.Stat>, +s: B.Stat, +o: Nat, +rot: Game.Rot, +ud: Nat, +h: Yes(late(gr, go, 1n, s)), g: Topped(gr, go, acc, o, rot, ud)) -> Topped(gr, go, G.insert(G.full_of(gr), s, acc), o, rot, ud):
  match acc:
    case Nil{}:
      Empty.absurd(Topped(gr, go, [s], o, rot, ud), g)
    case Con{+a, +r}:
      %Equal.sym(B.Stat, a, top(gr, go, o, rot, 2n+ud), g) : Topped(gr, go, B.ins(G.before(G.full_of(gr), s, _), s, _, r, u => G.insert(G.full_of(gr), s, r)), o, rot, ud)
      %Equal.sym(Bool, G.before(G.full_of(gr), s, top(gr, go, o, rot, 2n+ud)), False{}, top_after(gr, go, s, o, rot, ud, h)) : Topped(gr, go, B.ins(_, s, top(gr, go, o, rot, 2n+ud), r, u => G.insert(G.full_of(gr), s, r)), o, rot, ud)
      {==}

def late_ins(+gr: G.Grain, +go: Nat, yes: Bool, +s: B.Stat, +a: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +hs: Yes(late(gr, go, 1n, s)), +ha: Yes(late(gr, go, 1n, a)), +hr: Yes(lates(gr, go, rest, 1n)), hm: @u:Unit -> Yes(lates(gr, go, more(u), 1n))) ->
    Yes(lates(gr, go, B.ins(yes, s, a, rest, more), 1n)):
  match yes:
    case True{}:
      M.joined(late(gr, go, 1n, s), late(gr, go, 1n, a) && lates(gr, go, rest, 1n), hs, M.joined(late(gr, go, 1n, a), lates(gr, go, rest, 1n), ha, hr))
    case False{}:
      M.joined(late(gr, go, 1n, a), lates(gr, go, more(Unit{}), 1n), ha, hm(Unit{}))

def late_insert(+gr: G.Grain, +go: Nat, acc: +List<B.Stat>, +s: B.Stat, +hs: Yes(late(gr, go, 1n, s)), +h: Yes(lates(gr, go, acc, 1n))) -> Yes(lates(gr, go, G.insert(G.full_of(gr), s, acc), 1n)):
  match acc:
    case Nil{}:
      M.joined(late(gr, go, 1n, s), True{}, hs, {==})
    case Con{+a, +r}:
      late_ins(gr, go, G.before(G.full_of(gr), s, a), s, a, r, u => G.insert(G.full_of(gr), s, r), hs, M.left(late(gr, go, 1n, a), lates(gr, go, r, 1n), h), M.right(late(gr, go, 1n, a), lates(gr, go, r, 1n), h), u => late_insert(gr, go, r, s, hs, M.right(late(gr, go, 1n, a), lates(gr, go, r, 1n), h)))

def sort_past(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +h: Yes(lates(gr, go, ss, 1n)), g: Topped(gr, go, acc, o, rot, ud)) -> Topped(gr, go, G.sort(G.full_of(gr), ss, acc), o, rot, ud):
  match ss:
    case Nil{}:
      g
    case Con{+s, +r}:
      sort_past(gr, go, r, G.insert(G.full_of(gr), s, acc), o, rot, ud, M.right(late(gr, go, 1n, s), lates(gr, go, r, 1n), h), insert_past(gr, go, acc, s, o, rot, ud, M.left(late(gr, go, 1n, s), lates(gr, go, r, 1n), h), g))

def sort_spot(+gr: G.Grain, +go: Nat, b: Bool, +s: B.Stat, +r: +List<B.Stat>, +acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +g: Yes(lates(gr, go, acc, 1n)), h: Spot(gr, go, b, s, r, o, rot, ud, 1n, Queue(gr, go, r, o, rot, ud, 1n)),
  next: Yes(lates(gr, go, G.insert(G.full_of(gr), s, acc), 1n)) -> Queue(gr, go, r, o, rot, ud, 1n) -> Topped(gr, go, G.sort(G.full_of(gr), r, G.insert(G.full_of(gr), s, acc)), o, rot, ud)) -> Topped(gr, go, G.sort(G.full_of(gr), r, G.insert(G.full_of(gr), s, acc)), o, rot, ud):
  match b:
    case True{}:
      (e, l) = h
      %Equal.sym(B.Stat, s, top(gr, go, o, rot, 2n+ud), e) : Topped(gr, go, G.sort(G.full_of(gr), r, G.insert(G.full_of(gr), _, acc)), o, rot, ud)
      sort_past(gr, go, r, G.insert(G.full_of(gr), top(gr, go, o, rot, 2n+ud), acc), o, rot, ud, l, insert_top(gr, go, acc, o, rot, ud, g))
    case False{}:
      (e, l) = h
      next(late_insert(gr, go, acc, s, e, g), l)

def sort_queue(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +g: Yes(lates(gr, go, acc, 1n)), h: Queue(gr, go, ss, o, rot, ud, 1n)) -> Topped(gr, go, G.sort(G.full_of(gr), ss, acc), o, rot, ud):
  match ss:
    case Nil{}:
      Empty.absurd(Topped(gr, go, acc, o, rot, ud), h)
    case Con{+s, +r}:
      (b, x) = h
      sort_spot(gr, go, b, s, r, acc, o, rot, ud, g, x, g2 => q => sort_queue(gr, go, r, G.insert(G.full_of(gr), s, acc), o, rot, ud, g2, q))

def topped_first(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, h: Topped(gr, go, ss, o, rot, ud)) -> {B.first_taker(ss) == Some{top(gr, go, o, rot, 2n+ud)} : Maybe<&2, B.Stat>}:
  match ss:
    case Nil{}:
      Empty.absurd({None{} == Some{top(gr, go, o, rot, 2n+ud)} : Maybe<&2, B.Stat>}, h)
    case Con{+s, +r}:
      %Equal.sym(B.Stat, s, top(gr, go, o, rot, 2n+ud), h) : {B.first_if(B.takes_of(_), _, u => B.first_taker(r)) == Some{top(gr, go, o, rot, 2n+ud)} : Maybe<&2, B.Stat>}
      {==}

# ---- A giver stays one ----

def giver(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{s, r}:
      B.gives_of(s) || giver(gr, go, r)

def or_mono(+gr: G.Grain, +go: Nat, a: Bool, b: Bool, c: Bool, h: Yes(b) -> Yes(c), e: Yes(a || b)) -> Yes(a || c):
  match a:
    case True{}:
      {==}
    case False{}:
      h(e)

def bump_giver(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, h: Yes(giver(gr, go, ss))) -> Yes(giver(gr, go, B.bump(ss))):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{to, dir, used, load, +gives, takes}, +r}:
      or_mono(gr, go, gives, giver(gr, go, r), giver(gr, go, B.bump(r)), x => bump_giver(gr, go, r, x), h)

def or_turn(+gr: G.Grain, +go: Nat, a: Bool, b: Bool, c: Bool, h: Yes(a || (b || c))) -> Yes(b || (a || c)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      h

def or_assoc(+gr: G.Grain, +go: Nat, a: Bool, b: Bool, c: Bool, h: Yes((a || b) || c)) -> Yes(a || (b || c)):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def ins_giver(+gr: G.Grain, +go: Nat, yes: Bool, +s: B.Stat, +a: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, h: Yes(B.gives_of(s) || (B.gives_of(a) || giver(gr, go, rest))), hm: @u:Unit -> Yes(B.gives_of(s) || giver(gr, go, rest)) -> Yes(giver(gr, go, more(u)))) ->
    Yes(giver(gr, go, B.ins(yes, s, a, rest, more))):
  match yes:
    case True{}:
      h
    case False{}:
      or_mono(gr, go, B.gives_of(a), B.gives_of(s) || giver(gr, go, rest), giver(gr, go, more(Unit{})), hm(Unit{}), or_turn(gr, go, B.gives_of(s), B.gives_of(a), giver(gr, go, rest), h))

def insert_giver(+gr: G.Grain, +go: Nat, acc: +List<B.Stat>, +s: B.Stat, h: Yes(B.gives_of(s) || giver(gr, go, acc))) -> Yes(giver(gr, go, G.insert(G.full_of(gr), s, acc))):
  match acc:
    case Nil{}:
      h
    case Con{+a, +r}:
      ins_giver(gr, go, G.before(G.full_of(gr), s, a), s, a, r, u => G.insert(G.full_of(gr), s, r), h, u => x => insert_giver(gr, go, r, s, x))

def sort_giver(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, h: Yes(giver(gr, go, ss) || giver(gr, go, acc))) -> Yes(giver(gr, go, G.sort(G.full_of(gr), ss, acc))):
  match ss:
    case Nil{}:
      h
    case Con{+s, +r}:
      sort_giver(gr, go, r, G.insert(G.full_of(gr), s, acc), or_mono(gr, go, giver(gr, go, r), B.gives_of(s) || giver(gr, go, acc), giver(gr, go, G.insert(G.full_of(gr), s, acc)), x => insert_giver(gr, go, acc, s, x), or_turn(gr, go, B.gives_of(s), giver(gr, go, r), giver(gr, go, acc), or_assoc(gr, go, B.gives_of(s), giver(gr, go, r), giver(gr, go, acc), h))))

def GivesOne(+gr: G.Grain, +go: Nat, m: Maybe<&2, B.Stat>) -> Data:
  match m:
    case None{}:
      Empty
    case Some{s}:
      Yes(B.gives_of(s))

def later_gives(+gr: G.Grain, +go: Nat, m: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, h: GivesOne(gr, go, m)) -> GivesOne(gr, go, B.last_if(m, yes, s)):
  match m yes:
    case None{} yes:
      Empty.absurd(GivesOne(gr, go, B.last_if(None{}, yes, s)), h)
    case Some{x} yes:
      h

# The last giver found gives, if one is found.
def FoundGives(+gr: G.Grain, +go: Nat, m: Maybe<&2, B.Stat>) -> Data:
  match m:
    case None{}:
      Unit
    case Some{s}:
      Yes(B.gives_of(s))

def found_if(+gr: G.Grain, +go: Nat, m: Maybe<&2, B.Stat>, q: Bool, +s: B.Stat, +e: {B.gives_of(s) == q : Bool}, h: FoundGives(gr, go, m)) -> FoundGives(gr, go, B.last_if(m, q, s)):
  match m q:
    case None{} True{}:
      e
    case None{} False{}:
      Unit{}
    case Some{x} q:
      h

def last_none(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>) -> FoundGives(gr, go, B.last_giver(ss)):
  match ss:
    case Nil{}:
      Unit{}
    case Con{+s, +r}:
      found_if(gr, go, B.last_giver(r), B.gives_of(s), s, {==}, last_none(gr, go, r))

def last_pick(+gr: G.Grain, +go: Nat, q: Bool, +g: Bool, m: Maybe<&2, B.Stat>, +s: B.Stat, +e: {B.gives_of(s) == q : Bool}, h: Yes(q || g), k: FoundGives(gr, go, m), next: Yes(g) -> GivesOne(gr, go, m)) -> GivesOne(gr, go, B.last_if(m, q, s)):
  match q m:
    case True{} None{}:
      e
    case True{} Some{x}:
      k
    case False{} None{}:
      next(h)
    case False{} Some{x}:
      k

def last_gives(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, h: Yes(giver(gr, go, ss))) -> GivesOne(gr, go, B.last_giver(ss)):
  match ss:
    case Nil{}:
      Empty.absurd(Empty, M.clash(h))
    case Con{+s, +r}:
      last_pick(gr, go, B.gives_of(s), giver(gr, go, r), B.last_giver(r), s, {==}, h, last_none(gr, go, r), x => last_gives(gr, go, r, x))

# ---- An item can move exactly if some neighbour gives it ----

def taker(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{s, r}:
      B.takes_of(s) || taker(gr, go, r)

def have_giver_go(+gr: G.Grain, +go: Nat, takes: Bool, +gives: Bool, k: Bool, +r: +List<B.Stat>, h: Yes(takes || taker(gr, go, r)), next: @kk:Bool -> Yes(taker(gr, go, r)) -> Yes(B.distinct(r, True{}, kk))) ->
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

def have_giver(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, k: Bool, h: Yes(taker(gr, go, ss))) -> Yes(B.distinct(ss, True{}, k)):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{to, dir, used, load, +gives, +takes}, +r}:
      have_giver_go(gr, go, takes, gives, k, r, h, kk => x => have_giver(gr, go, r, kk, x))

def have_taker_go(+gr: G.Grain, +go: Nat, gives: Bool, +takes: Bool, g: Bool, +r: +List<B.Stat>, h: Yes(gives || giver(gr, go, r)), next: @gg:Bool -> Yes(giver(gr, go, r)) -> Yes(B.distinct(r, gg, True{}))) ->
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

def have_taker(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, g: Bool, h: Yes(giver(gr, go, ss))) -> Yes(B.distinct(ss, g, True{})):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{to, dir, used, load, +gives, +takes}, +r}:
      have_taker_go(gr, go, gives, takes, g, r, h, gg => x => have_taker(gr, go, r, gg, x))

def queue_taker_go(+gr: G.Grain, +go: Nat, b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Spot(gr, go, b, s, r, o, rot, ud, u, Queue(gr, go, r, o, rot, ud, u)), next: Queue(gr, go, r, o, rot, ud, u) -> Yes(taker(gr, go, r))) -> Yes(B.takes_of(s) || taker(gr, go, r)):
  match b:
    case True{}:
      (e, g) = h
      %Equal.sym(B.Stat, s, top(gr, go, o, rot, 1n+Nat.add(u, ud)), e) : Yes(B.takes_of(_) || taker(gr, go, r))
      {==}
    case False{}:
      (e, g) = h
      or_r(B.takes_of(s), taker(gr, go, r), next(g))

def queue_taker(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Queue(gr, go, ss, o, rot, ud, u)) -> Yes(taker(gr, go, ss)):
  match ss:
    case Nil{}:
      Empty.absurd(Yes(False{}), h)
    case Con{+s, +r}:
      (b, x) = h
      queue_taker_go(gr, go, b, s, r, o, rot, ud, u, x, y => queue_taker(gr, go, r, o, rot, ud, u, y))

def dist(+gr: G.Grain, +go: Nat, s: B.Stat, +r: +List<B.Stat>, +g: Bool, +k: Bool) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      ((g && takes) || (k && gives)) || B.distinct(r, g || gives, k || takes)

def dist_top(+gr: G.Grain, +go: Nat, g: Bool, k: Bool, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +u: Nat, i: Yes(giver(gr, go, r))) -> Yes(dist(gr, go, top(gr, go, o, rot, u), r, g, k)):
  match g k:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      have_taker(gr, go, r, False{}, i)
    case False{} False{}:
      have_taker(gr, go, r, False{}, i)

def dist_other(+gr: G.Grain, +go: Nat, gives: Bool, takes: Bool, g: Bool, k: Bool, +r: +List<B.Stat>, +q: Yes(taker(gr, go, r)), i: Yes(gives || giver(gr, go, r)), next: Yes(giver(gr, go, r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) ->
    Yes(((g && takes) || (k && gives)) || B.distinct(r, g || gives, k || takes)):
  match gives takes g k:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      have_giver(gr, go, r, True{}, q)
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      have_giver(gr, go, r, False{}, q)
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      have_giver(gr, go, r, False{}, q)
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      next(i, False{}, True{})
    case False{} True{} False{} False{}:
      next(i, False{}, True{})
    case False{} False{} True{} True{}:
      have_giver(gr, go, r, True{}, q)
    case False{} False{} True{} False{}:
      have_giver(gr, go, r, False{}, q)
    case False{} False{} False{} True{}:
      next(i, False{}, True{})
    case False{} False{} False{} False{}:
      next(i, False{}, False{})

def dist_split(+gr: G.Grain, +go: Nat, s: B.Stat, +r: +List<B.Stat>, +g: Bool, +k: Bool, +q: Yes(taker(gr, go, r)), i: Yes(B.gives_of(s) || giver(gr, go, r)), next: Yes(giver(gr, go, r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) -> Yes(dist(gr, go, s, r, g, k)):
  match s:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      dist_other(gr, go, gives, takes, g, k, r, q, i, next)

def moves_other(+gr: G.Grain, +go: Nat, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, +l: Queue(gr, go, r, o, rot, ud, u), i: Yes(B.gives_of(s) || giver(gr, go, r)), +g: Bool, +k: Bool,
  next: Queue(gr, go, r, o, rot, ud, u) -> Yes(giver(gr, go, r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) -> Yes(dist(gr, go, s, r, g, k)):
  dist_split(gr, go, s, r, g, k, queue_taker(gr, go, r, o, rot, ud, u, l), i, j => next(l, j))

def moves_go(+gr: G.Grain, +go: Nat, b: Bool, +s: B.Stat, +r: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, h: Spot(gr, go, b, s, r, o, rot, ud, u, Queue(gr, go, r, o, rot, ud, u)), i: Yes(B.gives_of(s) || giver(gr, go, r)), +g: Bool, +k: Bool,
  next: Queue(gr, go, r, o, rot, ud, u) -> Yes(giver(gr, go, r)) -> @gg:Bool -> @kk:Bool -> Yes(B.distinct(r, gg, kk))) -> Yes(dist(gr, go, s, r, g, k)):
  match b:
    case True{}:
      (+e, l) = h
      %Equal.sym(B.Stat, s, top(gr, go, o, rot, 1n+Nat.add(u, ud)), e) : Yes(dist(gr, go, _, r, g, k))
      dist_top(gr, go, g, k, r, o, rot, 1n+Nat.add(u, ud), (%e : Yes(B.gives_of(_) || giver(gr, go, r))
        i))
    case False{}:
      (e, l) = h
      moves_other(gr, go, s, r, o, rot, ud, u, l, i, g, k, next)

# With o in the list, one that gives is enough.
def moves(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, +o: Nat, +rot: Game.Rot, +ud: Nat, +u: Nat, +h: Queue(gr, go, ss, o, rot, ud, u), i: Yes(giver(gr, go, ss)), g: Bool, k: Bool) -> Yes(B.distinct(ss, g, k)):
  match ss:
    case Nil{}:
      Empty.absurd(Yes(False{}), h)
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      (b, x) = h
      moves_go(gr, go, b, B.Stat{to, dir, used, load, gives, takes}, r, o, rot, ud, u, x, i, g, k, q => j => gg => kk => moves(gr, go, r, o, rot, ud, u, q, j, gg, kk))

def nor(+gr: G.Grain, +go: Nat, a: Bool, b: Bool, +e: No(a), +f: No(b)) -> No(a || b):
  match a:
    case True{}:
      e
    case False{}:
      f

def no_giver_go(+gr: G.Grain, +go: Nat, gives: Bool, takes: Bool, k: Bool, +r: +List<B.Stat>, h: No(gives || giver(gr, go, r)), next: @kk:Bool -> No(giver(gr, go, r)) -> No(B.distinct(r, False{}, kk))) ->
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

def no_giver(+gr: G.Grain, +go: Nat, ss: +List<B.Stat>, g: Bool, k: Bool, h: No(giver(gr, go, ss)), e: No(g)) -> No(B.distinct(ss, g, k)):
  match ss g:
    case Nil{} g:
      {==}
    case Con{s, r} True{}:
      Empty.absurd(No(B.distinct(s <> r, True{}, k)), A.true_false(e))
    case Con{B.Stat{to, dir, used, load, +gives, +takes}, +r} False{}:
      no_giver_go(gr, go, gives, takes, k, r, h, kk => x => no_giver(gr, go, r, False{}, kk, x, {==}))

# Nobody gives silicon.
def others_mute(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +o: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +h: Yes(others(gr, go, ps, o, parts, cells))) -> No(giver(gr, go, G.stats(ps, parts, cells, me, go, gr))):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +g = {G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go) : Bool}
      nor(gr, go, g, giver(gr, go, G.stats(r, parts, cells, me, go, gr)), not_no(g, M.right(Nat.is_eq(used, 0n), Bool.not(g), M.left(Nat.is_eq(used, 0n) && Bool.not(g), others(gr, go, r, o, parts, cells), h))),
        others_mute(gr, go, r, o, parts, cells, me, M.right(Nat.is_eq(used, 0n) && Bool.not(g), others(gr, go, r, o, parts, cells), h)))

def other_mute(+gr: G.Grain, +go: Nat, p: B.Partner, +o: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +h: Yes(other(gr, go, p, o, parts, cells))) -> No(B.gives_of(stat_of(gr, go, p, parts, cells, me, go))):
  match p:
    case B.Partner{+to, +dir, +used}:
      +g = {G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go) : Bool}
      not_no(g, M.right(Nat.is_eq(used, 0n), Bool.not(g), h))

def mute_at(+gr: G.Grain, +go: Nat, b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +m: Mouth(gr, go, o, rot, ud, v, nap, parts, cells),
  h: Slot(gr, go, b, p, r, o, rot, ud, parts, cells, Line(gr, go, r, o, rot, ud, parts, cells)), next: Line(gr, go, r, o, rot, ud, parts, cells) -> No(giver(gr, go, G.stats(r, parts, cells, me, go, gr)))) ->
    No(B.gives_of(stat_of(gr, go, p, parts, cells, me, go)) || giver(gr, go, G.stats(r, parts, cells, me, go, gr))):
  match b:
    case True{}:
      (e, g) = h
      nor(gr, go, B.gives_of(stat_of(gr, go, p, parts, cells, me, go)), giver(gr, go, G.stats(r, parts, cells, me, go, gr)),
        (%Equal.sym(B.Partner, p, B.Partner{o, rot, 1n+ud}, e) : No(B.gives_of(stat_of(gr, go, _, parts, cells, me, go)))
          %Equal.sym(B.Stat, stat_of(gr, go, B.Partner{o, rot, 1n+ud}, parts, cells, me, go), top(gr, go, o, rot, 1n+ud), mouth_stat(gr, go, o, rot, ud, v, nap, parts, cells, me, go, m)) : No(B.gives_of(_))
          {==}), others_mute(gr, go, r, o, parts, cells, me, g))
    case False{}:
      (e, g) = h
      nor(gr, go, B.gives_of(stat_of(gr, go, p, parts, cells, me, go)), giver(gr, go, G.stats(r, parts, cells, me, go, gr)), other_mute(gr, go, p, o, parts, cells, me, e), next(g))

def mute(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +m: Mouth(gr, go, o, rot, ud, v, nap, parts, cells), h: Line(gr, go, ps, o, rot, ud, parts, cells)) ->
    No(giver(gr, go, G.stats(ps, parts, cells, me, go, gr))):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      (b, g) = h
      mute_at(gr, go, b, B.Partner{to, dir, used}, r, o, rot, ud, v, nap, parts, cells, me, m, g, x => mute(gr, go, r, o, rot, ud, v, nap, parts, cells, me, m, x))

# ---- A smelter in the list that holds an item gives it ----

def listed(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +j: Nat) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{B.Partner{to, dir, used}, r}:
      Nat.is_eq(to, j) || listed(gr, go, r, j)

def listed_pick(+gr: G.Grain, +go: Nat, q: Bool, +to: Nat, +j: Nat, +g: Bool, +l: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +item: Nat, +e: {Nat.is_eq(to, j) == q : Bool}, +h: Yes(G.gives_at(List.get(&2, G.Part, parts, j), List.get(&2, G.Cell, cells, j), item)),
  i: Yes(q || l), next: Yes(l) -> Yes(g)) -> Yes(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), item) || g):
  match q:
    case True{}:
      %Equal.sym(Nat, to, j, M.nat_sound(to, j, e)) : Yes(G.gives_at(List.get(&2, G.Part, parts, _), List.get(&2, G.Cell, cells, _), item) || g)
      or_l(G.gives_at(List.get(&2, G.Part, parts, j), List.get(&2, G.Cell, cells, j), item), g, h)
    case False{}:
      or_r(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), item), g, next(i))

def listed_gives(+gr: G.Grain, +go: Nat, ps: +List<B.Partner>, +j: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, l: Yes(listed(gr, go, ps, j)), +h: Yes(G.gives_at(List.get(&2, G.Part, parts, j), List.get(&2, G.Cell, cells, j), item))) ->
    Yes(giver(gr, go, G.stats(ps, parts, cells, me, item, gr))):
  match ps:
    case Nil{}:
      l
    case Con{B.Partner{+to, +dir, +used}, +r}:
      listed_pick(gr, go, Nat.is_eq(to, j), to, j, giver(gr, go, G.stats(r, parts, cells, me, item, gr)), listed(gr, go, r, j), parts, cells, item, {==}, h, l, x => listed_gives(gr, go, r, j, parts, cells, me, item, x, h))
