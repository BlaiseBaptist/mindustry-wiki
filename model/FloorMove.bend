import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./FloorPick.bend as K
import ./FloorStir.bend as ST
import ./FloorQueue.bend as Q

# What a visit of an unset unloader does while the belt o it hands to is empty: its
# timer goes on, or, once it is due and a neighbour gives a raw item, that item lies on
# o. This is LeakTurn.bend of t3/finish-bend-proof (commit 9bb36629), rewritten for the
# blocks of any recipe (GenBlocks).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# Its timer after n visits.
def tmr(n: Nat) -> U32:
  match n:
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

def is_at(a: Nat, p: U32, +go: Nat, +m: Nat) -> Bool:
  Bool.not(Nat.is_eq(a, go)) && U32.is_eq(p, spot(m))

# An item other than go is at the front of the load, m updates on its way.
def leads(l: G.Load, +go: Nat, +m: Nat) -> Bool:
  match l:
    case G.Empty{}:
      False{}
    case G.One{a, p}:
      is_at(a, p, go, m)
    case G.Two{a, p, b, q}:
      is_at(a, p, go, m)
    case G.Three{a, p, b, q, c, r}:
      is_at(a, p, go, m)

# The same of a belt that is awake.
def fronted(c: Maybe<&2, G.Cell>, +go: Nat, +m: Nat) -> Bool:
  match c:
    case Some{G.Belt{load, low, nap}}:
      Nat.is_lt(nap, 60n) && leads(load, go, m)
    case o:
      False{}

def look(+w: G.Work, +o: Nat) -> Maybe<&2, G.Cell>:
  List.get(&2, G.Cell, G.cells_of(w), o)

# Whether belt o (nap: how long it rested before) has a turn left if it was asleep.
def roused(+o: Nat, +nap: Nat, w: G.Work) -> Bool:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      Bool.or(Bool.not(Nat.is_eq(nap, 60n)), B.has(Q.spots(o, todo)))

def Fronted(+go: Nat, +o: Nat, +nap: Nat, +w: G.Work) -> Data:
  M.Both(Yes(fronted(look(w, o), go, 0n)), Yes(roused(o, nap, w)))

def work_of(r: G.Moved) -> G.Work:
  match r:
    case G.Moved{c, w}:
      w

# ---- The item goes onto o ----

def laid(+item: Nat) -> G.Cell:
  G.Belt{G.One{item, 0}, M.one(), 0n}

def get_same(xs: +List<G.Cell>, i: Nat, -c: G.Cell, e: Yes(G.taken(List.get(&2, G.Cell, xs, i)))) ->
    {List.get(&2, G.Cell, List.set(&2, G.Cell, xs, i, c), i) == Some{c} : Maybe<&2, G.Cell>}:
  match xs i:
    case Nil{} i:
      Empty.absurd({None{} == Some{c} : Maybe<&2, G.Cell>}, M.clash(e))
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+j:
      get_same(t, j, c, e)

def get_other(xs: +List<G.Cell>, i: Nat, x: Nat, -c: G.Cell, e: Yes(Bool.not(Nat.is_eq(i, x)))) ->
    {List.get(&2, G.Cell, List.set(&2, G.Cell, xs, i, c), x) == List.get(&2, G.Cell, xs, x) : Maybe<&2, G.Cell>}:
  match xs i x:
    case Nil{} i x:
      {==}
    case Con{h, t} 0n 0n:
      Empty.absurd({Some{c} == Some{h} : Maybe<&2, G.Cell>}, M.clash(e))
    case Con{h, t} 0n 1n+y:
      {==}
    case Con{h, t} 1n+j 0n:
      {==}
    case Con{h, t} 1n+j 1n+y:
      get_other(t, j, y, c, e)

def hand_go(rot: Game.Rot, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: Nat, +w: G.Work) ->
    {G.hand(3n, parts, t, Some{o}, K.mouth_part(gr, go, v, rot), K.mouth_cell(gr, go, nap), rot, B.plain(me), item, w) == G.put(o, laid(item), Nat.is_eq(nap, 60n), w) : G.Work}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def given(+gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: Nat, +w: G.Work, +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w))) ->
    {G.give(parts, t, Some{o}, rot, B.plain(me), item, w) == Some{G.put(o, laid(item), Nat.is_eq(nap, 60n), w)} : Maybe<&2, G.Work>}:
  (+p, +c) = m
  +mp = {K.mouth_part(gr, go, v, rot) : Maybe<&2, G.Part>}
  +mc = {K.mouth_cell(gr, go, nap) : Maybe<&2, G.Cell>}
  +end = {Some{G.put(o, laid(item), Nat.is_eq(nap, 60n), w)} : Maybe<&2, G.Work>}
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, o), mp, p) :
    {G.sent(G.accepts(3n, parts, G.cells_of(w), Some{o}, _, List.get(&2, G.Cell, G.cells_of(w), o), rot, B.plain(me), item), parts, t, Some{o}, rot, B.plain(me), item, w) == end : Maybe<&2, G.Work>}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), o), mc, c) :
    {G.sent(G.accepts(3n, parts, G.cells_of(w), Some{o}, mp, _, rot, B.plain(me), item), parts, t, Some{o}, rot, B.plain(me), item, w) == end : Maybe<&2, G.Work>}
  %Equal.sym(Bool, G.accepts(3n, parts, G.cells_of(w), Some{o}, mp, mc, rot, B.plain(me), item), True{}, K.mouth_open(gr, go, rot, parts, G.cells_of(w), o, v, nap, me, item)) :
    {G.sent(_, parts, t, Some{o}, rot, B.plain(me), item, w) == end : Maybe<&2, G.Work>}
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, o), mp, p) :
    {Some{G.hand(3n, parts, t, Some{o}, _, List.get(&2, G.Cell, G.cells_of(w), o), rot, B.plain(me), item, w)} == end : Maybe<&2, G.Work>}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), o), mc, c) :
    {Some{G.hand(3n, parts, t, Some{o}, mp, _, rot, B.plain(me), item, w)} == end : Maybe<&2, G.Work>}
  Equal.cong(G.Work, Maybe<&2, G.Work>, x => Some{x}, G.hand(3n, parts, t, Some{o}, mp, mc, rot, B.plain(me), item, w), G.put(o, laid(item), Nat.is_eq(nap, 60n), w), hand_go(rot, gr, go, parts, t, o, v, nap, me, item, w))

# Put at the end of the turns to come.
def last_has(js: +List<Nat>, +o: Nat) -> Yes(B.has(Q.spots(o, List.append(&2, Nat, js, [o])))):
  match js:
    case Nil{}:
      %Equal.sym(Bool, Nat.is_eq(o, o), True{}, A.is_eq_refl(o)) : Yes(B.has(Nat.add(M.ones(_), 0n)))
      {==}
    case Con{+a, +r}:
      A.lt_le_trans(0n, Q.spots(o, List.append(&2, Nat, r, [o])), Nat.add(M.ones(Nat.is_eq(a, o)), Q.spots(o, List.append(&2, Nat, r, [o]))), last_has(r, o), A.le_add_l(M.ones(Nat.is_eq(a, o)), Q.spots(o, List.append(&2, Nat, r, [o]))))

def wakes(b: Bool, +o: Nat, +todo: +List<Nat>) -> Yes(Bool.or(Bool.not(b), B.has(Q.spots(o, M.wake(b, o, todo))))):
  match b:
    case True{}:
      last_has(todo, o)
    case False{}:
      {==}

def laid_front(w: G.Work, +go: Nat, +o: Nat, +nap: Nat, +item: Nat, +h: Yes(G.taken(look(w, o))), +r: Yes(Bool.not(Nat.is_eq(item, go)))) -> Fronted(go, o, nap, G.put(o, laid(item), Nat.is_eq(nap, 60n), w)):
  match w:
    case G.Work{+cells, done, +todo, sold, wrong, lost}:
      ((%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, o, laid(item)), o), Some{laid(item)}, get_same(cells, o, laid(item), h)) : Yes(fronted(_, go, 0n));
        M.joined(Bool.not(Nat.is_eq(item, go)), U32.is_eq(0, 0), r, {==})), wakes(Nat.is_eq(nap, 60n), o, todo))

def lose_front(w: G.Work, +go: Nat, +o: Nat, +nap: Nat, f: Fronted(go, o, nap, w)) -> Fronted(go, o, nap, G.lose(w)):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      f

# Taking the item from the giver, which is no belt, leaves o alone.
def put_far(+from: Nat, c: G.Cell, w: G.Work, +go: Nat, +o: Nat, +nap: Nat, +e: No(Nat.is_eq(from, o)), f: Fronted(go, o, nap, w)) -> Fronted(go, o, nap, G.put(from, c, False{}, w)):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      (f1, f2) = f
      ((%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, from, c), o), List.get(&2, G.Cell, cells, o), get_other(cells, from, o, c, (%Equal.sym(Bool, Nat.is_eq(from, o), False{}, e) : Yes(Bool.not(_));
        {==}))) : Yes(fronted(_, go, 0n)); f1), f2)

def belt_less(c: Maybe<&2, G.Cell>, +item: Nat, +go: Nat, f: Yes(fronted(c, go, 0n))) -> {G.less_one(c, item) == None{} : Maybe<&2, G.Cell>}:
  match c:
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case None{}:
      Empty.absurd({G.less_one(None{}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      Empty.absurd({G.less_one(Some{G.Craft{mk, hd, pg, tn}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd({G.less_one(Some{G.Held{it, fr, gt, ag, ts}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd({G.less_one(Some{G.Lanes{sn, e1, n1, w1, s1}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd({G.less_one(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd({G.less_one(Some{G.Flips{e1, n1, w1, s1}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd({G.less_one(Some{G.Lift{tm, ls, pp}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd({G.less_one(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))
    case Some{G.Still{}}:
      Empty.absurd({G.less_one(Some{G.Still{}}, item) == None{} : Maybe<&2, G.Cell>}, M.clash(f))

def store_far(c: Maybe<&2, G.Cell>, +from: Nat, +w: G.Work, +go: Nat, +o: Nat, +nap: Nat, +e: No(Nat.is_eq(from, o)), f: Fronted(go, o, nap, w)) -> Fronted(go, o, nap, G.stored(c, False{}, Some{from}, w)):
  match c:
    case None{}:
      lose_front(w, go, o, nap, f)
    case Some{c2}:
      put_far(from, c2, w, go, o, nap, e, f)

def less_front(b: Bool, +from: Nat, +item: Nat, +w: G.Work, +go: Nat, +o: Nat, +nap: Nat, +e: {Nat.is_eq(from, o) == b : Bool}, +f: Fronted(go, o, nap, w)) ->
    Fronted(go, o, nap, G.stored(G.less_one(G.cell_at(G.cells_of(w), Some{from}), item), False{}, Some{from}, w)):
  match b:
    case False{}:
      store_far(G.less_one(G.cell_at(G.cells_of(w), Some{from}), item), from, w, go, o, nap, e, f)
    case True{}:
      %Equal.sym(Nat, from, o, A.eq_of_is_eq(from, o, e)) : Fronted(go, o, nap, G.stored(G.less_one(List.get(&2, G.Cell, G.cells_of(w), _), item), False{}, Some{from}, w))
      %Equal.sym(Maybe<&2, G.Cell>, G.less_one(look(w, o), item), None{}, belt_less(look(w, o), item, go, ST.fst(Yes(fronted(look(w, o), go, 0n)), Yes(roused(o, nap, w)), f))) : Fronted(go, o, nap, G.stored(_, False{}, Some{from}, w))
      lose_front(w, go, o, nap, f)

def lift_front(got: Maybe<&2, G.Work>, +go: Nat, +o: Nat, +nap: Nat, +from: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +w: G.Work, +v: G.Work, +e: {got == Some{v} : Maybe<&2, G.Work>}, +f: Fronted(go, o, nap, v)) ->
    Fronted(go, o, nap, work_of(G.lifted(got, from, o, item, sorted, now, 60, w))):
  %Equal.sym(Maybe<&2, G.Work>, got, Some{v}, e) : Fronted(go, o, nap, work_of(G.lifted(_, from, o, item, sorted, now, 60, w)))
  less_front(Nat.is_eq(from, o), from, item, v, go, o, nap, {==}, f)

def mouth_taken(+gr: G.Grain, +go: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +parts: +List<G.Part>, +w: G.Work, m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w))) -> Yes(G.taken(look(w, o))):
  (p, c) = m
  %Equal.sym(Maybe<&2, G.Cell>, look(w, o), K.mouth_cell(gr, go, nap), c) : Yes(G.taken(_))
  {==}

def moving_front(yes: Bool, +e: Yes(yes), +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +from: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +r: Yes(Bool.not(Nat.is_eq(item, go)))) -> Fronted(go, o, nap, work_of(G.moving(yes, o, rot, from, item, sorted, now, 60, parts, t, me, w))):
  match yes:
    case False{}:
      Empty.absurd(Fronted(go, o, nap, w), M.clash(e))
    case True{}:
      lift_front(G.give(parts, t, Some{o}, rot, B.plain(me), item, w), go, o, nap, from, item, sorted, now, w, G.put(o, laid(item), Nat.is_eq(nap, 60n), w), given(gr, go, parts, t, o, rot, ud, v, nap, me, item, w, m),
        laid_front(w, go, o, nap, item, mouth_taken(gr, go, o, rot, ud, v, nap, parts, w, m), r))

# ---- Whatever gives an item holds some ----

def stocked(s: B.Stat) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      Bool.not(gives) || Bool.not(Nat.is_eq(load, 0n))

def stock(ss: +List<B.Stat>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      stocked(s) && stock(r)

def stock_bump(ss: +List<B.Stat>, +h: Yes(stock(ss))) -> Yes(stock(B.bump(ss))):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      +s = {B.Stat{to, dir, used, load, gives, takes} : B.Stat}
      M.joined(stocked(s), stock(B.bump(r)), M.left(stocked(s), stock(r), h), stock_bump(r, M.right(stocked(s), stock(r), h)))

def stock_ins(yes: Bool, +s: B.Stat, +a: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +hs: Yes(stocked(s)), +ha: Yes(stocked(a)), +hr: Yes(stock(rest)), hm: @u:Unit -> Yes(stock(more(u)))) ->
    Yes(stock(B.ins(yes, s, a, rest, more))):
  match yes:
    case True{}:
      M.joined(stocked(s), stocked(a) && stock(rest), hs, M.joined(stocked(a), stock(rest), ha, hr))
    case False{}:
      M.joined(stocked(a), stock(more(Unit{})), ha, hm(Unit{}))

def stock_insert(+full: Nat, ss: +List<B.Stat>, +s: B.Stat, +hs: Yes(stocked(s)), +h: Yes(stock(ss))) -> Yes(stock(G.insert(full, s, ss))):
  match ss:
    case Nil{}:
      M.joined(stocked(s), True{}, hs, {==})
    case Con{+a, +r}:
      stock_ins(G.before(full, s, a), s, a, r, u => G.insert(full, s, r), hs, M.left(stocked(a), stock(r), h), M.right(stocked(a), stock(r), h),
        u => stock_insert(full, r, s, hs, M.right(stocked(a), stock(r), h)))

def stock_sort(+full: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +h: Yes(stock(ss)), +g: Yes(stock(acc))) -> Yes(stock(G.sort(full, ss, acc))):
  match ss:
    case Nil{}:
      g
    case Con{+s, +r}:
      stock_sort(full, r, G.insert(full, s, acc), M.right(stocked(s), stock(r), h), stock_insert(full, acc, s, M.left(stocked(s), stock(r), h), g))

def stock_one(m: Maybe<&2, B.Stat>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{s}:
      stocked(s)

def stock_if(m: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, hs: Yes(stocked(s)), hm: Yes(stock_one(m))) -> Yes(stock_one(B.last_if(m, yes, s))):
  match m yes:
    case None{} True{}:
      hs
    case None{} False{}:
      {==}
    case Some{x} yes:
      hm

def stock_last(ss: +List<B.Stat>, +h: Yes(stock(ss))) -> Yes(stock_one(B.last_giver(ss))):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      stock_if(B.last_giver(r), B.gives_of(s), s, M.left(stocked(s), stock(r), h), stock_last(r, M.right(stocked(s), stock(r), h)))

# What a neighbour can give fills it by a positive share: a maker's items count, and so
# do those on a plastanium conveyor.
def bridge_of(g: G.Grain) -> Nat:
  match g:
    case G.Grain{full, belt, bridge}:
      bridge

def solid(+gr: G.Grain, c: Maybe<&2, G.Cell>) -> Bool:
  match c:
    case Some{G.Craft{k, held, progress, turn}}:
      B.has(G.fill_of(k))
    case Some{G.Tray{last, count, full, cool, warm, turn}}:
      B.has(bridge_of(gr))
    case o:
      True{}

def solids(+gr: G.Grain, ps: +List<B.Partner>, +cells: +List<G.Cell>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, dir, used}, r}:
      solid(gr, List.get(&2, G.Cell, cells, to)) && solids(gr, r, cells)

def counted(f: Nat, n: Nat, e: Yes(B.has(f))) -> Yes(Bool.not(Bool.not(Nat.is_eq(n, 0n))) || Bool.not(Nat.is_eq(Nat.mul(f, n), 0n))):
  match f n:
    case f 0n:
      {==}
    case 0n 1n+p:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(Nat.mul(0n, 1n+p), 0n))), M.clash(e))
    case 1n+g 1n+p:
      {==}

def counted_and(b: Bool, +f: Nat, +n: Nat, e: Yes(B.has(f))) -> Yes(Bool.not(b && Bool.not(Nat.is_eq(n, 0n))) || Bool.not(Nat.is_eq(Nat.mul(f, n), 0n))):
  match b:
    case True{}:
      counted(f, n, e)
    case False{}:
      {==}

def craft_some(gr: G.Grain, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +item: Nat, e: Yes(B.has(G.fill_of(k)))) ->
    Yes(Bool.not(Bool.not(Nat.is_eq(G.nth0(held, item), 0n))) || Bool.not(Nat.is_eq(G.load_of(gr, Some{G.Craft{k, held, progress, turn}}, item), 0n))):
  match gr:
    case G.Grain{full, belt, bridge}:
      counted(G.fill_of(k), G.nth0(held, item), e)

def gives_some(gr: G.Grain, c: Maybe<&2, G.Cell>, +item: Nat, e: Yes(solid(gr, c))) -> Yes(Bool.not(G.gives(c, item)) || Bool.not(Nat.is_eq(G.load_of(gr, c, item), 0n))):
  match gr c:
    case gr Some{G.Craft{+k, +held, +progress, +turn}}:
      craft_some(gr, k, held, progress, turn, item, e)
    case gr None{}:
      {==}
    case gr Some{G.Belt{+load, +low, +nap}}:
      {==}
    case gr Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case gr Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case gr Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case gr Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case gr Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case gr Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      {==}
    case gr Some{G.Still{}}:
      {==}

def tray_some(gr: G.Grain, +b: Bool, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +item: Nat, e: Yes(B.has(bridge_of(gr)))) ->
    Yes(Bool.not(b && Bool.not(Nat.is_eq(G.tray_count(last, count, item), 0n))) || Bool.not(Nat.is_eq(G.load_of(gr, Some{G.Tray{last, count, full, cool, warm, turn}}, item), 0n))):
  match gr:
    case G.Grain{full2, belt, +bridge}:
      counted_and(b, bridge, G.tray_count(last, count, item), e)

def stack_some(+gr: G.Grain, c: Maybe<&2, G.Cell>, +d: B.Dock, +f: Maybe<&2, Nat>, +n: +List<B.Way>, +item: Nat, e: Yes(solid(gr, c))) ->
    Yes(Bool.not(G.gives_at(Some{G.Stack{d, f, n}}, c, item)) || Bool.not(Nat.is_eq(G.load_of(gr, c, item), 0n))):
  match c:
    case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
      tray_some(gr, Bool.not(B.loads(d)), last, count, full, cool, warm, turn, item, e)
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      {==}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Still{}}:
      {==}

def gives_load(+gg: G.Grain, p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +item: Nat, e: Yes(solid(gg, c))) -> Yes(Bool.not(G.gives_at(p, c, item)) || Bool.not(Nat.is_eq(G.load_of(gg, c, item), 0n))):
  match p:
    case Some{G.Stack{+dock, +front, +near}}:
      stack_some(gg, c, dock, front, near, item, e)
    case None{}:
      gives_some(gg, c, item, e)
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      gives_some(gg, c, item, e)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      gives_some(gg, c, item, e)
    case Some{G.Hub{+nr}}:
      gives_some(gg, c, item, e)
    case Some{G.Cross{+nr}}:
      gives_some(gg, c, item, e)
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      gives_some(gg, c, item, e)
    case Some{G.Gate{+kd, +it, +nr}}:
      gives_some(gg, c, item, e)
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      gives_some(gg, c, item, e)
    case Some{G.Sink{+gl}}:
      gives_some(gg, c, item, e)
    case Some{G.Fixed{}}:
      gives_some(gg, c, item, e)

def stats_stock(+gr: G.Grain, ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +e: Yes(solids(gr, ps, cells))) -> Yes(stock(G.stats(ps, parts, cells, me, item, gr))):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +a = {solid(gr, List.get(&2, G.Cell, cells, to)) : Bool}
      M.joined(Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), item)) || Bool.not(Nat.is_eq(G.load_of(gr, List.get(&2, G.Cell, cells, to), item), 0n)), stock(G.stats(r, parts, cells, me, item, gr)),
        gives_load(gr, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), item, M.left(a, solids(gr, r, cells), e)), stats_stock(gr, r, parts, cells, me, item, M.right(a, solids(gr, r, cells), e)))

# ---- The move ----

def pays(gives: Bool, load: Nat, +ft: Bool, g: Yes(gives), k: Yes(Bool.not(gives) || Bool.not(Nat.is_eq(load, 0n)))) -> Yes(Bool.not(Nat.is_eq(load, 0n)) || Bool.not(ft)):
  match gives load:
    case False{} load:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(load, 0n)) || Bool.not(ft)), M.clash(g))
    case True{} 0n:
      Empty.absurd(Yes(False{} || Bool.not(ft)), M.clash(k))
    case True{} 1n+p:
      {==}

def move_go(lst: Maybe<&2, B.Stat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +r: Yes(Bool.not(Nat.is_eq(item, go))), g: K.GivesOne(gr, go, lst), k: Yes(stock_one(lst))) ->
    Fronted(go, o, nap, work_of(G.move(Some{K.top(gr, go, o, rot, 2n+ud)}, lst, item, sorted, now, 60, parts, t, me, w))):
  match lst:
    case None{}:
      Empty.absurd(Fronted(go, o, nap, w), g)
    case Some{B.Stat{+fk, fd, fu, +fl, +fg, +ft}}:
      moving_front(Bool.not(Nat.is_eq(fl, 0n)) || Bool.not(ft), pays(fg, fl, ft, g, k), gr, go, parts, t, o, rot, ud, v, nap, me, fk, item, sorted, now, w, m, r)

def move_front(fst: Maybe<&2, B.Stat>, +lst: Maybe<&2, B.Stat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +r: Yes(Bool.not(Nat.is_eq(item, go))), +e: {fst == Some{K.top(gr, go, o, rot, 2n+ud)} : Maybe<&2, B.Stat>}, g: K.GivesOne(gr, go, lst), k: Yes(stock_one(lst))) ->
    Fronted(go, o, nap, work_of(G.move(fst, lst, item, sorted, now, 60, parts, t, me, w))):
  %Equal.sym(Maybe<&2, B.Stat>, fst, Some{K.top(gr, go, o, rot, 2n+ud)}, e) : Fronted(go, o, nap, work_of(G.move(_, lst, item, sorted, now, 60, parts, t, me, w)))
  move_go(lst, gr, go, parts, t, o, rot, ud, v, nap, me, item, sorted, now, w, m, r, g, k)

# A raw item some neighbour gives goes to o.
def act_front(+gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: Nat, +last: Nat, +ps: +List<B.Partner>, +now: U32, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +l: K.Line(gr, go, ps, o, rot, ud, parts, G.cells_of(w)), +s: Yes(solids(gr, ps, G.cells_of(w))), +r: Yes(Bool.not(Nat.is_eq(item, go))),
  +g: Yes(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr)))) ->
    Fronted(go, o, nap, work_of(G.act(Some{G.Chosen{item, G.stats(ps, parts, G.cells_of(w), me, item, gr)}}, gr, now, 60, last, ps, parts, t, me, w))):
  +ss = {G.stats(ps, parts, G.cells_of(w), me, item, gr) : +List<B.Stat>}
  +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
  move_front(B.first_taker(so), B.last_giver(so), gr, go, parts, t, o, rot, ud, v, nap, me, item, so, now, w, m, r,
    K.topped_first(gr, go, so, o, rot, ud, K.sort_queue(gr, go, B.bump(ss), Nil{}, o, rot, ud, {==}, K.bump_queue(gr, go, ss, o, rot, ud, 0n, K.queued(gr, go, ps, o, rot, ud, v, nap, parts, G.cells_of(w), me, item, m, l)))),
    K.last_gives(gr, go, so, K.sort_giver(gr, go, B.bump(ss), Nil{}, K.or_l(K.giver(gr, go, B.bump(ss)), False{}, K.bump_giver(gr, go, ss, g)))),
    stock_last(so, stock_sort(G.full_of(gr), B.bump(ss), Nil{}, stock_bump(ss, stats_stock(gr, ps, parts, G.cells_of(w), me, item, s)), {==})))

# ---- All a visit can do ----

# Of the n items the unloader tries, from the one at i on, no neighbour gives any.
def dry(n: Nat, +i: Nat, +kinds: Nat, +gr: G.Grain, +go: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+m:
      Bool.not(K.giver(gr, go, G.stats(ps, parts, cells, me, i, gr))) && dry(m, G.wrapped(i, kinds), kinds, gr, go, ps, parts, cells, me)

# calm: the visit moved nothing, and h holds. Otherwise a raw item lies on o.
def Turn(calm: Bool, h: Bool, +tm: U32, +last: Nat, +go: Nat, +o: Nat, +nap: Nat, +ps: +List<B.Partner>, +w: G.Work, +r: G.Moved) -> Data:
  match calm:
    case False{}:
      Fronted(go, o, nap, work_of(r))
    case True{}:
      M.Both({r == G.Moved{G.Lift{tm, last, ps}, w} : G.Moved}, Yes(h))

def Turned(+h: Bool, +tm: U32, +last: Nat, +go: Nat, +o: Nat, +nap: Nat, +ps: +List<B.Partner>, +w: G.Work, +r: G.Moved) -> Data:
  Sigma<&2, &2, Bool, b => Turn(b, h, tm, last, go, o, nap, ps, w, r)>

def turn_more(b: Bool, +h: Bool, +k: Bool, +tm: U32, +last: Nat, +go: Nat, +o: Nat, +nap: Nat, +ps: +List<B.Partner>, +w: G.Work, +r: G.Moved, f: Yes(h) -> Yes(k), t: Turn(b, h, tm, last, go, o, nap, ps, w, r)) -> Turned(k, tm, last, go, o, nap, ps, w, r):
  match b:
    case False{}:
      (False{}, t)
    case True{}:
      (x, y) = t
      (True{}, (x, f(y)))

def turned_more(+h: Bool, +k: Bool, +tm: U32, +last: Nat, +go: Nat, +o: Nat, +nap: Nat, +ps: +List<B.Partner>, +w: G.Work, +r: G.Moved, f: Yes(h) -> Yes(k), t: Turned(h, tm, last, go, o, nap, ps, w, r)) -> Turned(k, tm, last, go, o, nap, ps, w, r):
  (b, x) = t
  turn_more(b, h, k, tm, last, go, o, nap, ps, w, r, f, x)

def not_yes(b: Bool, e: No(b)) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), A.true_false(e))
    case False{}:
      {==}

# Trying one item: it goes, or nobody gives it.
def try_one(d: Bool, g: Bool, q: Bool, +h: Bool, +tm: U32, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +item: Nat, +last: Nat, +ps: +List<B.Partner>, +now: U32, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +l: K.Line(gr, go, ps, o, rot, ud, parts, G.cells_of(w)), +s: Yes(solids(gr, ps, G.cells_of(w))), +eq: {Nat.is_eq(item, go) == q : Bool},
  +ed: {B.distinct(G.stats(ps, parts, G.cells_of(w), me, item, gr), False{}, False{}) == d : Bool}, +eg: {K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr)) == g : Bool},
  rest: Unit -> Maybe<&2, G.Chosen>, next: Turned(h, tm, last, go, o, nap, ps, w, G.act(rest(Unit{}), gr, now, 60, last, ps, parts, t, me, w))) ->
    Turned(Bool.not(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr))) && h, tm, last, go, o, nap, ps, w, G.act(G.or_try(G.chosen(d, item, G.stats(ps, parts, G.cells_of(w), me, item, gr)), rest), gr, now, 60, last, ps, parts, t, me, w)):
  match d g q:
    case True{} True{} False{}:
      (False{}, act_front(gr, go, parts, t, o, rot, ud, v, nap, me, item, last, ps, now, w, m, l, s, (%Equal.sym(Bool, Nat.is_eq(item, go), False{}, eq) : Yes(Bool.not(_))
        {==}), eg))
    case d True{} True{}:
      Empty.absurd(Turned(Bool.not(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr))) && h, tm, last, go, o, nap, ps, w, G.act(G.or_try(G.chosen(d, item, G.stats(ps, parts, G.cells_of(w), me, item, gr)), rest), gr, now, 60, last, ps, parts, t, me, w)),
        A.true_false((%eg : {_ == False{} : Bool}
          %Equal.sym(Nat, item, go, A.eq_of_is_eq(item, go, eq)) : No(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, _, gr)))
          K.mute(gr, go, ps, o, rot, ud, v, nap, parts, G.cells_of(w), me, m, l))))
    case True{} False{} q:
      Empty.absurd(Turned(Bool.not(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr))) && h, tm, last, go, o, nap, ps, w, G.act(Some{G.Chosen{item, G.stats(ps, parts, G.cells_of(w), me, item, gr)}}, gr, now, 60, last, ps, parts, t, me, w)),
        A.true_false((%ed : {_ == False{} : Bool}
          K.no_giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr), False{}, False{}, eg, {==}))))
    case False{} True{} False{}:
      Empty.absurd(Turned(Bool.not(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr))) && h, tm, last, go, o, nap, ps, w, G.act(rest(Unit{}), gr, now, 60, last, ps, parts, t, me, w)),
        A.true_false((%K.moves(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr), o, rot, ud, 0n, K.queued(gr, go, ps, o, rot, ud, v, nap, parts, G.cells_of(w), me, item, m, l), eg, False{}, False{}) : {_ == False{} : Bool}
          ed)))
    case False{} False{} q:
      turned_more(h, Bool.not(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr))) && h, tm, last, go, o, nap, ps, w, G.act(rest(Unit{}), gr, now, 60, last, ps, parts, t, me, w), x => M.joined(Bool.not(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr))), h, not_yes(K.giver(gr, go, G.stats(ps, parts, G.cells_of(w), me, item, gr)), eg), x), next)

def seek_turn(n: Nat, +i: Nat, +kinds: Nat, +tm: U32, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +last: Nat, +ps: +List<B.Partner>, +now: U32, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +l: K.Line(gr, go, ps, o, rot, ud, parts, G.cells_of(w)), +s: Yes(solids(gr, ps, G.cells_of(w))), +en: {M.lower(now, 60) == tm : U32}) ->
    Turned(dry(n, i, kinds, gr, go, ps, parts, G.cells_of(w), me), tm, last, go, o, nap, ps, w, G.act(G.seek_item(n, i, kinds, ps, parts, G.cells_of(w), me, gr), gr, now, 60, last, ps, parts, t, me, w)):
  match n:
    case 0n:
      (True{}, ((%Equal.sym(U32, M.lower(now, 60), tm, en) : {G.Moved{G.Lift{_, last, ps}, w} == G.Moved{G.Lift{tm, last, ps}, w} : G.Moved}
        {==}), {==}))
    case 1n++k:
      +ss = {G.stats(ps, parts, G.cells_of(w), me, i, gr) : +List<B.Stat>}
      try_one(B.distinct(ss, False{}, False{}), K.giver(gr, go, ss), Nat.is_eq(i, go), dry(k, G.wrapped(i, kinds), kinds, gr, go, ps, parts, G.cells_of(w), me), tm, gr, go, parts, t, o, rot, ud, v, nap, me, i, last, ps, now, w, m, l, s, {==}, {==}, {==},
        u => G.seek_item(k, G.wrapped(i, kinds), kinds, ps, parts, G.cells_of(w), me, gr), seek_turn(k, G.wrapped(i, kinds), kinds, tm, gr, go, parts, t, o, rot, ud, v, nap, me, last, ps, now, w, m, l, s, en))

# Whether it is due at the visit after n.
def ready(n: Nat) -> Bool:
  Nat.is_le(5n, n)

def dries(+kinds: Nat, +last: Nat, +gr: G.Grain, +go: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat) -> Bool:
  dry(kinds, G.wrapped(last, kinds), kinds, gr, go, ps, parts, cells, me)

def wait_turn(n: Nat, few: Bool, +ef: No(few), +kinds: Nat, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +last: Nat, +ps: +List<B.Partner>, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +l: K.Line(gr, go, ps, o, rot, ud, parts, G.cells_of(w)), +s: Yes(solids(gr, ps, G.cells_of(w)))) ->
    Turned(Bool.not(ready(n)) || dries(kinds, last, gr, go, ps, parts, G.cells_of(w), me), tmr(1n+n), last, go, o, nap, ps, w, G.lifting(few, U32.is_lt((tmr(n) + 11 : U32), 60), None{}, kinds, gr, tmr(n), (tmr(n) + 11 : U32), 60, last, ps, parts, t, me, w)):
  match n few:
    case n True{}:
      Empty.absurd(Turned(Bool.not(ready(n)) || dries(kinds, last, gr, go, ps, parts, G.cells_of(w), me), tmr(1n+n), last, go, o, nap, ps, w, G.lifting(True{}, U32.is_lt((tmr(n) + 11 : U32), 60), None{}, kinds, gr, tmr(n), (tmr(n) + 11 : U32), 60, last, ps, parts, t, me, w)), A.true_false(ef))
    case 0n False{}:
      (True{}, ({==}, {==}))
    case 1n False{}:
      (True{}, ({==}, {==}))
    case 2n False{}:
      (True{}, ({==}, {==}))
    case 3n False{}:
      (True{}, ({==}, {==}))
    case 4n False{}:
      (True{}, ({==}, {==}))
    case 5n False{}:
      seek_turn(kinds, G.wrapped(last, kinds), kinds, 60, gr, go, parts, t, o, rot, ud, v, nap, me, last, ps, 66, w, m, l, s, {==})
    case 6n++p False{}:
      seek_turn(kinds, G.wrapped(last, kinds), kinds, 60, gr, go, parts, t, o, rot, ud, v, nap, me, last, ps, 71, w, m, l, s, {==})

# Its whole visit, up to the timer and the order.
def k_turn(+n: Nat, +kinds: Nat, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +t: B.Tick, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +nap: Nat, +me: Nat, +last: Nat, +ps: +List<B.Partner>, +w: G.Work,
  +m: K.Mouth(gr, go, o, rot, ud, v, nap, parts, G.cells_of(w)), +l: K.Line(gr, go, ps, o, rot, ud, parts, G.cells_of(w)), +s: Yes(solids(gr, ps, G.cells_of(w))), +ef: No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))) ->
    Turned(Bool.not(ready(n)) || dries(kinds, last, gr, go, ps, parts, G.cells_of(w), me), tmr(1n+n), last, go, o, nap, ps, w, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{tmr(n), last, ps}, parts, t, me, w)):
  wait_turn(n, Nat.is_lt(List.length(&2, B.Partner, ps), 2n), ef, kinds, gr, go, parts, t, o, rot, ud, v, nap, me, last, ps, w, m, l, s)
