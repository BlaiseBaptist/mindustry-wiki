# The turn of the unloader k itself: nothing moves, or coal or sand goes onto the
# empty belt o behind the outlet.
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
import ./LeakPick.bend as K

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# k's timer after v visits without a move.
def tmr(v: Nat) -> U32:
  match v:
    case 0n:
      0
    case 1n:
      11
    case 2n:
      22
    case 3n:
      33
    case 4n:
      44
    case 5n:
      55
    case o:
      60

# Where an item on o is after m updates.
def spot(m: Nat) -> U32:
  match m:
    case 0n:
      0
    case 1n+p:
      M.lead(spot(p), 18790482, M.one())

def raw(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      False{}
    case o:
      True{}

def unslept(s: Bool, h: Maybe<&2, V.Head>) -> Maybe<&2, V.Head>:
  match s:
    case True{}:
      None{}
    case False{}:
      h

def front_row(r: Maybe<&2, V.Row>) -> Maybe<&2, V.Head>:
  match r:
    case None{}:
      None{}
    case Some{V.Row{h, s}}:
      unslept(s, h)

def front(c: Maybe<&2, B.Cell>) -> Maybe<&2, V.Head>:
  front_row(V.row(c))

# Coal or sand is at the front of belt o, and o is awake, m updates on its way.
def Fronted(+m: Nat, +o: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, M.Item, x => M.Both(Yes(raw(x)), {front(V.cell(B.cells_of(w), o)) == Some{V.Head{x, spot(m)}} : Maybe<&2, V.Head>})>

def is_none(m: Maybe<&2, V.Head>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{x}:
      True{}

def none_some(+h: V.Head, e: {None{} == Some{h} : Maybe<&2, V.Head>}) -> Empty:
  M.clash((%e : {Bool.not(is_none(_)) == True{} : Bool}
    {==}))

def ahead_front(x: Maybe<&2, V.Head>, +y: Maybe<&2, V.Head>, +h: V.Head, e: {x == Some{h} : Maybe<&2, V.Head>}, p: V.Ahead(x, y)) -> {y == Some{h} : Maybe<&2, V.Head>}:
  match x:
    case None{}:
      Empty.absurd({y == Some{h} : Maybe<&2, V.Head>}, none_some(h, e))
    case Some{+z}:
      Equal.trans(Maybe<&2, V.Head>, y, Some{z}, Some{h}, p, e)

def wake_front(n: Bool, m: Bool, +x: Maybe<&2, V.Head>, +y: Maybe<&2, V.Head>, +h: V.Head, e: {unslept(n, x) == Some{h} : Maybe<&2, V.Head>}, p: V.Ahead(x, y), q: V.Awake(n, m)) -> {unslept(m, y) == Some{h} : Maybe<&2, V.Head>}:
  match n m:
    case True{} m:
      Empty.absurd({unslept(m, y) == Some{h} : Maybe<&2, V.Head>}, none_some(h, e))
    case False{} True{}:
      Empty.absurd({None{} == Some{h} : Maybe<&2, V.Head>}, A.true_false(q))
    case False{} False{}:
      ahead_front(x, y, h, e, p)

def later_front(a: Maybe<&2, V.Row>, b: Maybe<&2, V.Row>, +h: V.Head, e: {front_row(a) == Some{h} : Maybe<&2, V.Head>}, l: V.Later(a, b)) -> {front_row(b) == Some{h} : Maybe<&2, V.Head>}:
  match a b:
    case None{} b:
      Empty.absurd({front_row(b) == Some{h} : Maybe<&2, V.Head>}, none_some(h, e))
    case Some{V.Row{+x, +n}} None{}:
      Empty.absurd({None{} == Some{h} : Maybe<&2, V.Head>}, l)
    case Some{V.Row{+x, +n}} Some{V.Row{+y, +m}}:
      (p, q) = l
      wake_front(n, m, x, y, h, e, p, q)

def fronted_later(+m: Nat, +o: Nat, +w: B.Work, +v: B.Work, f: Fronted(m, o, w), l: V.Later(V.row(V.cell(B.cells_of(w), o)), V.row(V.cell(B.cells_of(v), o)))) -> Fronted(m, o, v):
  (+x, g) = f
  (r, e) = g
  (x, (r, later_front(V.row(V.cell(B.cells_of(w), o)), V.row(V.cell(B.cells_of(v), o)), V.Head{x, spot(m)}, e, l)))

# ---- The item goes onto o ----

def laid(+item: M.Item) -> B.Cell:
  B.Belt{M.One{item, 0}, M.one(), 0n}

def give_go(rot: Game.Rot, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item, +w: B.Work) ->
    {B.sent(B.accepts(3n, parts, B.cells_of(w), Some{o}, K.mouth_part(v, rot), K.mouth_cell(nap), rot, B.plain(me), item), parts, t, Some{o}, rot, B.plain(me), item, w) ==
      Some{B.hand(3n, parts, t, Some{o}, B.part_at(parts, Some{o}), B.cell_at(B.cells_of(w), Some{o}), rot, B.plain(me), item, w)} : Maybe<&2, B.Work>}:
  %Equal.sym(Bool, B.accepts(3n, parts, B.cells_of(w), Some{o}, K.mouth_part(v, rot), K.mouth_cell(nap), rot, B.plain(me), item), True{}, K.mouth_open(rot, parts, B.cells_of(w), o, v, nap, me, item)) :
    {B.sent(_, parts, t, Some{o}, rot, B.plain(me), item, w) == Some{B.hand(3n, parts, t, Some{o}, B.part_at(parts, Some{o}), B.cell_at(B.cells_of(w), Some{o}), rot, B.plain(me), item, w)} : Maybe<&2, B.Work>}
  {==}

def hand_go(rot: Game.Rot, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item, +w: B.Work) ->
    {B.hand(3n, parts, t, Some{o}, K.mouth_part(v, rot), K.mouth_cell(nap), rot, B.plain(me), item, w) == B.put(o, laid(item), Nat.is_eq(nap, 60n), w) : B.Work}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def given(+parts: +List<B.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item, +w: B.Work, +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w))) ->
    {B.give(parts, t, Some{o}, rot, B.plain(me), item, w) == Some{B.put(o, laid(item), Nat.is_eq(nap, 60n), w)} : Maybe<&2, B.Work>}:
  (+p, +c) = m
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), K.mouth_part(v, rot), p) :
    {B.sent(B.accepts(3n, parts, B.cells_of(w), Some{o}, _, List.get(&2, B.Cell, B.cells_of(w), o), rot, B.plain(me), item), parts, t, Some{o}, rot, B.plain(me), item, w) == Some{B.put(o, laid(item), Nat.is_eq(nap, 60n), w)} : Maybe<&2, B.Work>}
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), o), K.mouth_cell(nap), c) :
    {B.sent(B.accepts(3n, parts, B.cells_of(w), Some{o}, K.mouth_part(v, rot), _, rot, B.plain(me), item), parts, t, Some{o}, rot, B.plain(me), item, w) == Some{B.put(o, laid(item), Nat.is_eq(nap, 60n), w)} : Maybe<&2, B.Work>}
  Equal.trans(Maybe<&2, B.Work>, B.sent(B.accepts(3n, parts, B.cells_of(w), Some{o}, K.mouth_part(v, rot), K.mouth_cell(nap), rot, B.plain(me), item), parts, t, Some{o}, rot, B.plain(me), item, w),
    Some{B.hand(3n, parts, t, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, B.cells_of(w), o), rot, B.plain(me), item, w)}, Some{B.put(o, laid(item), Nat.is_eq(nap, 60n), w)},
    give_go(rot, parts, t, o, v, nap, me, item, w),
    (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), K.mouth_part(v, rot), p) : {Some{B.hand(3n, parts, t, Some{o}, _, List.get(&2, B.Cell, B.cells_of(w), o), rot, B.plain(me), item, w)} == Some{B.put(o, laid(item), Nat.is_eq(nap, 60n), w)} : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), o), K.mouth_cell(nap), c) : {Some{B.hand(3n, parts, t, Some{o}, K.mouth_part(v, rot), _, rot, B.plain(me), item, w)} == Some{B.put(o, laid(item), Nat.is_eq(nap, 60n), w)} : Maybe<&2, B.Work>}
      Equal.cong(B.Work, Maybe<&2, B.Work>, x => Some{x}, B.hand(3n, parts, t, Some{o}, K.mouth_part(v, rot), K.mouth_cell(nap), rot, B.plain(me), item, w), B.put(o, laid(item), Nat.is_eq(nap, 60n), w), hand_go(rot, parts, t, o, v, nap, me, item, w))))

def laid_front(w: B.Work, +o: Nat, +item: M.Item, +b: Bool, +h: Yes(B.taken(V.cell(B.cells_of(w), o))), +r: Yes(raw(item))) -> Fronted(0n, o, B.put(o, laid(item), b, w)):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      (item, (r, (%Equal.sym(Maybe<&2, B.Cell>, V.cell(List.set(&2, B.Cell, cells, o, laid(item)), o), Some{laid(item)}, V.get_same(cells, o, laid(item), h)) : {front(_) == Some{V.Head{item, 0}} : Maybe<&2, V.Head>}
        {==})))

def dropped_later(+x: Nat, +w: B.Work, +v: B.Work, r: V.RelD(x, w, v)) -> V.Later(V.row(V.cell(B.cells_of(w), x)), V.row(V.cell(B.cells_of(v), x))):
  (a, b) = r
  (c, d) = b
  (e, f) = c
  (g, h) = f
  g

def lift_front(got: Maybe<&2, B.Work>, +o: Nat, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +w: B.Work, +v: B.Work, +e: {got == Some{v} : Maybe<&2, B.Work>}, f: Fronted(0n, o, v)) ->
    Fronted(0n, o, V.moved_of(B.lifted(got, from, o, item, sorted, now, 60, w))):
  %Equal.sym(Maybe<&2, B.Work>, got, Some{v}, e) : Fronted(0n, o, V.moved_of(B.lifted(_, from, o, item, sorted, now, 60, w)))
  +u = {B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v) : B.Work}
  fronted_later(0n, o, v, u, f, dropped_later(o, v, u, V.less_rel(o, from, item, v, v, V.rel_refl(False{}, o, v), V.rel_refl(False{}, from, v))))

def mouth_taken(+o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<B.Part>, +w: B.Work, m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w))) -> Yes(B.taken(V.cell(B.cells_of(w), o))):
  (p, c) = m
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), o), K.mouth_cell(nap), c) : Yes(B.taken(_))
  {==}

def moving_front(yes: Bool, +e: Yes(yes), +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +w: B.Work,
  +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +r: Yes(raw(item))) -> Fronted(0n, o, V.moved_of(B.moving(yes, o, rot, from, item, sorted, now, 60, parts, t, me, w))):
  match yes:
    case False{}:
      Empty.absurd(Fronted(0n, o, w), M.clash(e))
    case True{}:
      lift_front(B.give(parts, t, Some{o}, rot, B.plain(me), item, w), o, from, item, sorted, now, w, B.put(o, laid(item), Nat.is_eq(nap, 60n), w), given(parts, t, o, rot, ud, v, nap, me, item, w, m),
        laid_front(w, o, item, Nat.is_eq(nap, 60n), mouth_taken(o, rot, ud, v, nap, parts, w, m), r))

def pays(gives: Bool, load: Nat, +ft: Bool, g: Yes(gives), k: Yes(Bool.not(gives) || Nat.is_lt(0n, load))) -> Yes(Bool.not(Nat.is_eq(load, 0n)) || Bool.not(ft)):
  match gives load:
    case False{} load:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(load, 0n)) || Bool.not(ft)), M.clash(g))
    case True{} 0n:
      Empty.absurd(Yes(False{} || Bool.not(ft)), M.clash(k))
    case True{} 1n+p:
      {==}

def move_go(lst: Maybe<&2, B.Stat>, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +w: B.Work,
  +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +r: Yes(raw(item)), g: K.GivesOne(lst), k: Yes(V.stock_one(lst, 0n))) ->
    Fronted(0n, o, V.moved_of(B.move(Some{K.top(o, rot, 2n+ud)}, lst, item, sorted, now, 60, parts, t, me, w))):
  match lst:
    case None{}:
      Empty.absurd(Fronted(0n, o, w), g)
    case Some{B.Stat{+fk, fd, fu, +fl, +fg, +ft}}:
      moving_front(Bool.not(Nat.is_eq(fl, 0n)) || Bool.not(ft), pays(fg, fl, ft, g, k), parts, t, o, rot, ud, v, nap, me, fk, item, sorted, now, w, m, r)

def move_front(fst: Maybe<&2, B.Stat>, lst: Maybe<&2, B.Stat>, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +w: B.Work,
  +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +r: Yes(raw(item)), +e: {fst == Some{K.top(o, rot, 2n+ud)} : Maybe<&2, B.Stat>}, g: K.GivesOne(lst), k: Yes(V.stock_one(lst, 0n))) ->
    Fronted(0n, o, V.moved_of(B.move(fst, lst, item, sorted, now, 60, parts, t, me, w))):
  %Equal.sym(Maybe<&2, B.Stat>, fst, Some{K.top(o, rot, 2n+ud)}, e) : Fronted(0n, o, V.moved_of(B.move(_, lst, item, sorted, now, 60, parts, t, me, w)))
  move_go(lst, parts, t, o, rot, ud, v, nap, me, item, sorted, now, w, m, r, g, k)

# Whatever gives an item holds some.
def counted(n: Nat) -> Yes(Bool.not(Bool.not(Nat.is_eq(n, 0n))) || Nat.is_lt(0n, Nat.mul(3n, n))):
  match n:
    case 0n:
      {==}
    case 1n+p:
      {==}

def counted_and(b: Bool, +n: Nat) -> Yes(Bool.not(b && Bool.not(Nat.is_eq(n, 0n))) || Nat.is_lt(0n, Nat.mul(3n, n))):
  match b:
    case True{}:
      counted(n)
    case False{}:
      {==}

def gives_some(c: Maybe<&2, B.Cell>, +item: M.Item) -> Yes(Bool.not(B.gives(c, item)) || Nat.is_lt(0n, B.load_of(c, item))):
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      {==}
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      counted(B.pick3(item, a1, a0, a2))
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      {==}
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      {==}
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      {==}
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def stack_some(c: Maybe<&2, B.Cell>, +d: B.Dock, +f: Maybe<&2, Nat>, +n: +List<B.Way>, +item: M.Item) -> Yes(Bool.not(B.gives_at(Some{B.Stack{d, f, n}}, c, item)) || Nat.is_lt(0n, B.load_of(c, item))):
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      {==}
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      {==}
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      {==}
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      {==}
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      counted_and(Bool.not(B.loads(d)), B.tray_count(a0, a1, item))
    case Some{B.Still{}}:
      {==}

def gives_load(p: Maybe<&2, B.Part>, +c: Maybe<&2, B.Cell>, +item: M.Item) -> Yes(Bool.not(B.gives_at(p, c, item)) || Nat.is_lt(0n, B.load_of(c, item))):
  match p:
    case None{}:
      gives_some(c, item)
    case Some{B.Track{+b0, +b1, +b2, +b3, +b4}}:
      gives_some(c, item)
    case Some{B.Oven{+b0, +b1, +b2, +b3}}:
      gives_some(c, item)
    case Some{B.Hub{+b0}}:
      gives_some(c, item)
    case Some{B.Cross{+b0}}:
      gives_some(c, item)
    case Some{B.Span{+b0, +b1, +b2, +b3, +b4}}:
      gives_some(c, item)
    case Some{B.Gate{+b0, +b1, +b2}}:
      gives_some(c, item)
    case Some{B.Lifter{+b0, +b1, +b2}}:
      gives_some(c, item)
    case Some{B.Stack{+b0, +b1, +b2}}:
      stack_some(c, b0, b1, b2, item)
    case Some{B.Sink{}}:
      gives_some(c, item)
    case Some{B.Fixed{}}:
      gives_some(c, item)

def stats_stock(ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Yes(V.stock(B.stats(ps, parts, cells, me, item), 0n)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      M.joined(Bool.not(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item)) || Nat.is_lt(0n, B.load_of(List.get(&2, B.Cell, cells, to), item)), V.stock(B.stats(r, parts, cells, me, item), 0n),
        gives_load(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item), stats_stock(r, parts, cells, me, item))

# A raw item some neighbour gives goes to o.
def act_front(+parts: +List<B.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item, +ps: +List<B.Partner>, +now: U32, +w: B.Work,
  +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +l: K.Line(ps, o, rot, ud, parts, B.cells_of(w)), +r: Yes(raw(item)), +g: Yes(K.giver(B.stats(ps, parts, B.cells_of(w), me, item)))) ->
    Fronted(0n, o, V.moved_of(B.act(Some{B.Chosen{item, B.stats(ps, parts, B.cells_of(w), me, item)}}, now, 60, M.Silicon{}, ps, parts, t, me, w))):
  +ss = {B.stats(ps, parts, B.cells_of(w), me, item) : +List<B.Stat>}
  +so = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
  move_front(B.first_taker(so), B.last_giver(so), parts, t, o, rot, ud, v, nap, me, item, so, now, w, m, r,
    K.topped_first(so, o, rot, ud, K.sort_queue(B.bump(ss), Nil{}, o, rot, ud, {==}, K.bump_queue(ss, o, rot, ud, 0n, K.queued(ps, o, rot, ud, v, nap, parts, B.cells_of(w), me, item, m, l)))),
    K.last_gives(so, K.sort_giver(B.bump(ss), Nil{}, V.or_l(K.giver(B.bump(ss)), False{}, K.bump_giver(ss, g)))),
    V.stock_last(so, 0n, V.stock_sort(B.bump(ss), Nil{}, 0n, V.stock_bump(ss, 0n, stats_stock(ps, parts, B.cells_of(w), me, item)), {==})))

# ---- All a turn can do ----

# Neither coal nor sand was to be had.
def barren(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) -> Bool:
  Bool.not(K.giver(B.stats(ps, parts, cells, me, M.Sand{}))) && Bool.not(K.giver(B.stats(ps, parts, cells, me, M.Coal{})))

def Turn(b: Bool, +n: Nat, +o: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +me: Nat, +w: B.Work, +r: B.Moved) -> Data:
  match b:
    case True{}:
      Fronted(0n, o, V.moved_of(r))
    case False{}:
      M.Both({r == B.Moved{B.Lift{tmr(1n+n), M.Silicon{}, ps}, w} : B.Moved}, Yes(Nat.is_lt(n, 5n) || barren(ps, parts, B.cells_of(w), me)))

def Turned(+n: Nat, +o: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +me: Nat, +w: B.Work, +r: B.Moved) -> Data:
  Sigma<&2, &2, Bool, b => Turn(b, n, o, ps, parts, me, w, r)>

def quiet_silicon(+n: Nat, +d: Bool, +ed: No(d), +o: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +now: U32, +w: B.Work, +ss: +List<B.Stat>, +en: {M.lower(now, 60) == tmr(1n+n) : U32}, +hb: Yes(barren(ps, parts, B.cells_of(w), me))) ->
    Turned(n, o, ps, parts, me, w, B.act(B.chosen(d, M.Silicon{}, ss), now, 60, M.Silicon{}, ps, parts, t, me, w)):
  %Equal.sym(Bool, d, False{}, ed) : Turned(n, o, ps, parts, me, w, B.act(B.chosen(_, M.Silicon{}, ss), now, 60, M.Silicon{}, ps, parts, t, me, w))
  (False{}, ((%Equal.sym(U32, M.lower(now, 60), tmr(1n+n), en) : {B.Moved{B.Lift{_, M.Silicon{}, ps}, w} == B.Moved{B.Lift{tmr(1n+n), M.Silicon{}, ps}, w} : B.Moved}
    {==}), V.or_r(Nat.is_lt(n, 5n), barren(ps, parts, B.cells_of(w), me), hb)))

# Trying one raw item: it goes, or nobody gives it.
def try_one(d: Bool, g: Bool, +parts: +List<B.Part>, +t: B.Tick, +n: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: M.Item, +ps: +List<B.Partner>, +now: U32, +w: B.Work,
  +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +l: K.Line(ps, o, rot, ud, parts, B.cells_of(w)), +r: Yes(raw(item)), +ed: {B.distinct(B.stats(ps, parts, B.cells_of(w), me, item), False{}, False{}) == d : Bool},
  +eg: {K.giver(B.stats(ps, parts, B.cells_of(w), me, item)) == g : Bool}, rest: Unit -> Maybe<&2, B.Chosen>,
  next: No(K.giver(B.stats(ps, parts, B.cells_of(w), me, item))) -> Turned(n, o, ps, parts, me, w, B.act(rest(Unit{}), now, 60, M.Silicon{}, ps, parts, t, me, w))) ->
    Turned(n, o, ps, parts, me, w, B.act(B.or_try(B.chosen(d, item, B.stats(ps, parts, B.cells_of(w), me, item)), rest), now, 60, M.Silicon{}, ps, parts, t, me, w)):
  match d g:
    case True{} True{}:
      (True{}, act_front(parts, t, o, rot, ud, v, nap, me, item, ps, now, w, m, l, r, eg))
    case True{} False{}:
      Empty.absurd(Turned(n, o, ps, parts, me, w, B.act(Some{B.Chosen{item, B.stats(ps, parts, B.cells_of(w), me, item)}}, now, 60, M.Silicon{}, ps, parts, t, me, w)),
        A.true_false((%ed : {_ == False{} : Bool}
          K.no_giver(B.stats(ps, parts, B.cells_of(w), me, item), False{}, False{}, eg, {==}))))
    case False{} True{}:
      Empty.absurd(Turned(n, o, ps, parts, me, w, B.act(rest(Unit{}), now, 60, M.Silicon{}, ps, parts, t, me, w)),
        A.true_false((%K.moves(B.stats(ps, parts, B.cells_of(w), me, item), o, rot, ud, 0n, K.queued(ps, o, rot, ud, v, nap, parts, B.cells_of(w), me, item, m, l), eg, False{}, False{}) : {_ == False{} : Bool}
          ed)))
    case False{} False{}:
      next(eg)

def not_yes(b: Bool, e: No(b)) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), A.true_false(e))
    case False{}:
      {==}

def act_turn(+parts: +List<B.Part>, +t: B.Tick, +n: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +ps: +List<B.Partner>, +now: U32, +w: B.Work,
  +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +l: K.Line(ps, o, rot, ud, parts, B.cells_of(w)), +en: {M.lower(now, 60) == tmr(1n+n) : U32}) ->
    Turned(n, o, ps, parts, me, w, B.act(B.choose(None{}, M.Silicon{}, ps, parts, B.cells_of(w), me), now, 60, M.Silicon{}, ps, parts, t, me, w)):
  +sa = {B.stats(ps, parts, B.cells_of(w), me, M.Sand{}) : +List<B.Stat>}
  +co = {B.stats(ps, parts, B.cells_of(w), me, M.Coal{}) : +List<B.Stat>}
  +si = {B.stats(ps, parts, B.cells_of(w), me, M.Silicon{}) : +List<B.Stat>}
  try_one(B.distinct(sa, False{}, False{}), K.giver(sa), parts, t, n, o, rot, ud, v, nap, me, M.Sand{}, ps, now, w, m, l, {==}, {==}, {==},
    u => B.or_try(B.try(ps, parts, B.cells_of(w), me, M.Coal{}), u2 => B.try(ps, parts, B.cells_of(w), me, M.Silicon{})), +ea =>
      try_one(B.distinct(co, False{}, False{}), K.giver(co), parts, t, n, o, rot, ud, v, nap, me, M.Coal{}, ps, now, w, m, l, {==}, {==}, {==}, u2 => B.try(ps, parts, B.cells_of(w), me, M.Silicon{}), +ec =>
        quiet_silicon(n, B.distinct(si, False{}, False{}), K.no_giver(si, False{}, False{}, K.mute(ps, o, rot, ud, v, nap, parts, B.cells_of(w), me, m, l), {==}), o, ps, parts, t, me, now, w, si, en,
          M.joined(Bool.not(K.giver(sa)), Bool.not(K.giver(co)), not_yes(K.giver(sa), ea), not_yes(K.giver(co), ec)))))

def wait_turn(n: Nat, few: Bool, +ef: No(few), +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +ps: +List<B.Partner>, +w: B.Work,
  +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +l: K.Line(ps, o, rot, ud, parts, B.cells_of(w))) ->
    Turned(n, o, ps, parts, me, w, B.lifting(few, U32.is_lt((tmr(n) + 11 : U32), 60), None{}, tmr(n), (tmr(n) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)):
  match n few:
    case 0n True{}:
      Empty.absurd(Turned(0n, o, ps, parts, me, w, B.lifting(True{}, U32.is_lt((tmr(0n) + 11 : U32), 60), None{}, tmr(0n), (tmr(0n) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)), A.true_false(ef))
    case 0n False{}:
      (False{}, ({==}, {==}))
    case 1n True{}:
      Empty.absurd(Turned(1n, o, ps, parts, me, w, B.lifting(True{}, U32.is_lt((tmr(1n) + 11 : U32), 60), None{}, tmr(1n), (tmr(1n) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)), A.true_false(ef))
    case 1n False{}:
      (False{}, ({==}, {==}))
    case 2n True{}:
      Empty.absurd(Turned(2n, o, ps, parts, me, w, B.lifting(True{}, U32.is_lt((tmr(2n) + 11 : U32), 60), None{}, tmr(2n), (tmr(2n) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)), A.true_false(ef))
    case 2n False{}:
      (False{}, ({==}, {==}))
    case 3n True{}:
      Empty.absurd(Turned(3n, o, ps, parts, me, w, B.lifting(True{}, U32.is_lt((tmr(3n) + 11 : U32), 60), None{}, tmr(3n), (tmr(3n) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)), A.true_false(ef))
    case 3n False{}:
      (False{}, ({==}, {==}))
    case 4n True{}:
      Empty.absurd(Turned(4n, o, ps, parts, me, w, B.lifting(True{}, U32.is_lt((tmr(4n) + 11 : U32), 60), None{}, tmr(4n), (tmr(4n) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)), A.true_false(ef))
    case 4n False{}:
      (False{}, ({==}, {==}))
    case 5n True{}:
      Empty.absurd(Turned(5n, o, ps, parts, me, w, B.lifting(True{}, U32.is_lt((tmr(5n) + 11 : U32), 60), None{}, tmr(5n), (tmr(5n) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)), A.true_false(ef))
    case 5n False{}:
      act_turn(parts, t, 5n, o, rot, ud, v, nap, me, ps, (tmr(5n) + 11 : U32), w, m, l, {==})
    case 6n++p True{}:
      Empty.absurd(Turned(6n+p, o, ps, parts, me, w, B.lifting(True{}, U32.is_lt((tmr(6n+p) + 11 : U32), 60), None{}, tmr(6n+p), (tmr(6n+p) + 11 : U32), 60, M.Silicon{}, ps, parts, t, me, w)), A.true_false(ef))
    case 6n++p False{}:
      act_turn(parts, t, 6n+p, o, rot, ud, v, nap, me, ps, (tmr(6n+p) + 11 : U32), w, m, l, {==})

# Its whole visit, up to the timer and the order.
def k_turn(+n: Nat, +parts: +List<B.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +ps: +List<B.Partner>, +w: B.Work, +m: K.Mouth(o, rot, ud, v, nap, parts, B.cells_of(w)), +l: K.Line(ps, o, rot, ud, parts, B.cells_of(w)),
  +ef: No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))) -> Turned(n, o, ps, parts, me, w, B.update(Some{B.Lifter{None{}, 11, 60}}, B.Lift{tmr(n), M.Silicon{}, ps}, parts, t, me, w)):
  wait_turn(n, Nat.is_lt(List.length(&2, B.Partner, ps), 2n), ef, parts, t, o, rot, ud, v, nap, me, ps, w, m, l)
