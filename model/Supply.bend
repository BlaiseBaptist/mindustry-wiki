import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as R
import ./Runs.bend as Runs
import ./Service.bend as Service

# What no blueprint can do: deliver more silicon than its coal and sand allow.
#
# In the machine a craft turns 1 coal and 2 sand into 1 silicon, and items only
# enter through the two feeds. So for every layout, request and horizon:
#   silicon delivered <= coal taken,   2 * silicon delivered <= sand taken.
#
# The invariant is a ledger kept on two gauges at once. The coal gauge weighs
# coal and silicon 1 and sand 0; the sand gauge weighs sand 1, silicon 2 and
# coal 0. A craft keeps either weight (1 coal + 2 sand -> 1 silicon), a belt or
# smelter handing an item on keeps it, a feed adds the item it places, and
# selling a silicon moves its weight from the cells to the delivered count.
# Everything else only loses weight: an item that the exit refuses stays put, a
# wrong item at the exit vanishes (and faults the run), a fault zeroes the
# delivered count, and an item a belt hands to its own index is overwritten.
# So, after every tick, for either gauge:
#   weight(delivered) + weight(in cells) <= weight(taken) + weight(in cells before)
# Nothing here depends on the layout, on Safe, on the timing or on `trial`.

# ---- Gauges ----

type Side is Data:
  OfCoal{}
  OfSand{}

def iw(g: Side, k: M.Item) -> Nat:
  match g k:
    case OfCoal{} M.Coal{}:
      1n
    case OfCoal{} M.Sand{}:
      0n
    case OfCoal{} M.Silicon{}:
      1n
    case OfSand{} M.Coal{}:
      0n
    case OfSand{} M.Sand{}:
      1n
    case OfSand{} M.Silicon{}:
      2n

# Rearmost item first, so that a belt taking an item adds it on the left.
def lw(+g: Side, l: M.Load) -> Nat:
  match l:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      iw(g, a)
    case M.Two{a, p, b, q}:
      Nat.add(iw(g, b), iw(g, a))
    case M.Three{a, p, b, q, c, r}:
      Nat.add(iw(g, c), Nat.add(iw(g, b), iw(g, a)))

# A smelter's stock. Its inputs stay in coal and sand until a craft ends.
def sw(g: Side, coal: Nat, sand: Nat, made: Nat) -> Nat:
  match g:
    case OfCoal{}:
      Nat.add(coal, made)
    case OfSand{}:
      Nat.add(sand, Nat.mul(2n, made))

def cw(+g: Side, c: M.Cell) -> Nat:
  match c:
    case M.Belt{load, low, nap}:
      lw(g, load)
    case M.Smelt{coal, sand, made, progress, turn}:
      sw(g, coal, sand, made)
    case M.Still{}:
      0n

def cwm(+g: Side, c: Maybe<&2, M.Cell>) -> Nat:
  match c:
    case None{}:
      0n
    case Some{x}:
      cw(g, x)

def tot(+g: Side, cells: +List<M.Cell>) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      Nat.add(cw(g, c), tot(g, t))

# Every cell but entry i.
def ex(+g: Side, cells: +List<M.Cell>, i: Nat) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      match i:
        case 0n:
          tot(g, t)
        case 1n+j:
          Nat.add(cw(g, c), ex(g, t, j))

# The cells, or all of them but the one being updated.
def keep(+g: Side, h: Maybe<&2, Nat>, cells: +List<M.Cell>) -> Nat:
  match h:
    case None{}:
      tot(g, cells)
    case Some{i}:
      ex(g, cells, i)

# The weight of n delivered silicon.
def paid(g: Side, n: Nat) -> Nat:
  match g:
    case OfCoal{}:
      n
    case OfSand{}:
      Nat.mul(2n, n)

# A tick in progress: what was sold plus what the cells hold.
def bud(+g: Side, h: Maybe<&2, Nat>, w: M.Work) -> Nat:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(paid(g, sold), keep(g, h, cells))

# ---- Arithmetic ----

def dbl_succ(+m: Nat) -> {Nat.mul(2n, 1n+m) == 2n+Nat.mul(2n, m) : Nat}:
  Equal.cong(Nat, Nat, n => 1n+n, Nat.add(m, 1n+Nat.add(m, 0n)), 1n+Nat.add(m, Nat.add(m, 0n)),
    A.add_succ(m, Nat.add(m, 0n)))

def coal_in(+g: Side, -c: Nat, -s: Nat, -m: Nat) ->
    {Nat.add(iw(g, M.Coal{}), sw(g, c, s, m)) == sw(g, 1n+c, s, m) : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}

def sand_in(+g: Side, -c: Nat, -s: Nat, -m: Nat) ->
    {Nat.add(iw(g, M.Sand{}), sw(g, c, s, m)) == sw(g, c, 1n+s, m) : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}

# A craft: 1 coal and 2 sand weigh what 1 silicon does.
def craft(+g: Side, -c: Nat, -s: Nat, -m: Nat) ->
    {Nat.add(iw(g, M.Silicon{}), sw(g, c, s, m)) == sw(g, 1n+c, 2n+s, m) : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}

# One more silicon in a smelter's buffer.
def bump(+g: Side, +c: Nat, +s: Nat, +m: Nat) ->
    {Nat.add(iw(g, M.Silicon{}), sw(g, c, s, m)) == sw(g, c, s, 1n+m) : Nat}:
  match g:
    case OfCoal{}:
      Equal.sym(Nat, Nat.add(c, 1n+m), 1n+Nat.add(c, m), A.add_succ(c, m))
    case OfSand{}:
      %Equal.sym(Nat, Nat.mul(2n, 1n+m), 2n+Nat.mul(2n, m), dbl_succ(m)) :
        {2n+Nat.add(s, Nat.mul(2n, m)) == Nat.add(s, _) : Nat}
      %A.add_succ(s, Nat.mul(2n, m)) : {1n+_ == Nat.add(s, 2n+Nat.mul(2n, m)) : Nat}
      %A.add_succ(s, 1n+Nat.mul(2n, m)) : {_ == Nat.add(s, 2n+Nat.mul(2n, m)) : Nat}
      {==}

def paid_one(+g: Side, +n: Nat) -> {Nat.add(iw(g, M.Silicon{}), paid(g, n)) == paid(g, 1n+n) : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      Equal.sym(Nat, Nat.mul(2n, 1n+n), 2n+Nat.mul(2n, n), dbl_succ(n))

def paid_add(+g: Side, +a: Nat, +b: Nat) -> {Nat.add(paid(g, a), paid(g, b)) == paid(g, Nat.add(a, b)) : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      Equal.sym(Nat, Nat.mul(2n, Nat.add(a, b)), Nat.add(Nat.mul(2n, a), Nat.mul(2n, b)), A.mul_add(2n, a, b))

def paid_low(+g: Side, +n: Nat) -> R.NatLe(paid(g, 0n), paid(g, n)):
  match g:
    case OfCoal{}:
      A.zero_le(n)
    case OfSand{}:
      A.zero_le(Nat.mul(2n, n))

def paid_nil(+g: Side, -x: Nat) -> {Nat.add(paid(g, 0n), x) == x : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}

def sw_zero(+g: Side) -> {sw(g, 0n, 0n, 0n) == 0n : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}

# From x <= p + (q + b) to x <= (p + q) + b.
def reassoc(-x: Nat, +p: Nat, +q: Nat, +b: Nat, e: R.NatLe(x, Nat.add(p, Nat.add(q, b)))) ->
    R.NatLe(x, Nat.add(Nat.add(p, q), b)):
  %Equal.sym(Nat, Nat.add(Nat.add(p, q), b), Nat.add(p, Nat.add(q, b)), A.add_assoc(p, q, b)) : R.NatLe(x, _)
  e

# ---- One cell changed ----

def tot_set(+g: Side, xs: +List<M.Cell>, +j: Nat, +r: M.Cell, +k: Nat,
  hyp: R.NatLe(cw(g, r), Nat.add(k, cwm(g, List.get(&2, M.Cell, xs, j))))) ->
    R.NatLe(tot(g, List.set(&2, M.Cell, xs, j, r)), Nat.add(k, tot(g, xs))):
  match xs j:
    case Nil{} _:
      A.zero_le(Nat.add(k, 0n))
    case Con{+x, +t} 0n:
      %A.add_assoc(k, cw(g, x), tot(g, t)) : R.NatLe(Nat.add(cw(g, r), tot(g, t)), _)
      A.add_le_add_r(cw(g, r), Nat.add(k, cw(g, x)), tot(g, t), hyp)
    case Con{+x, +t} 1n+p:
      %A.add_left_comm(cw(g, x), k, tot(g, t)) :
        R.NatLe(Nat.add(cw(g, x), tot(g, List.set(&2, M.Cell, t, p, r))), _)
      A.add_le_add_l(cw(g, x), tot(g, List.set(&2, M.Cell, t, p, r)), Nat.add(k, tot(g, t)),
        tot_set(g, t, p, r, k, hyp))

def ex_set(+g: Side, xs: +List<M.Cell>, +i: Nat, +j: Nat, +r: M.Cell, +k: Nat,
  hyp: R.NatLe(cw(g, r), Nat.add(k, cwm(g, List.get(&2, M.Cell, xs, j))))) ->
    R.NatLe(ex(g, List.set(&2, M.Cell, xs, j, r), i), Nat.add(k, ex(g, xs, i))):
  match xs i j:
    case Nil{} _ _:
      A.zero_le(Nat.add(k, 0n))
    case Con{+x, +t} 0n 0n:
      A.le_add_l(k, tot(g, t))
    case Con{+x, +t} 0n 1n+q:
      tot_set(g, t, q, r, k, hyp)
    case Con{+x, +t} 1n+p 0n:
      %A.add_assoc(k, cw(g, x), ex(g, t, p)) : R.NatLe(Nat.add(cw(g, r), ex(g, t, p)), _)
      A.add_le_add_r(cw(g, r), Nat.add(k, cw(g, x)), ex(g, t, p), hyp)
    case Con{+x, +t} 1n+p 1n+q:
      %A.add_left_comm(cw(g, x), k, ex(g, t, p)) :
        R.NatLe(Nat.add(cw(g, x), ex(g, List.set(&2, M.Cell, t, q, r), p)), _)
      A.add_le_add_l(cw(g, x), ex(g, List.set(&2, M.Cell, t, q, r), p), Nat.add(k, ex(g, t, p)),
        ex_set(g, t, p, q, r, k, hyp))

def keep_set(+g: Side, h: Maybe<&2, Nat>, +xs: +List<M.Cell>, +j: Nat, +r: M.Cell, +k: Nat,
  hyp: R.NatLe(cw(g, r), Nat.add(k, cwm(g, List.get(&2, M.Cell, xs, j))))) ->
    R.NatLe(keep(g, h, List.set(&2, M.Cell, xs, j, r)), Nat.add(k, keep(g, h, xs))):
  match h:
    case None{}:
      tot_set(g, xs, j, r, k, hyp)
    case Some{+i}:
      ex_set(g, xs, i, j, r, k, hyp)

# Entry i plus the rest is the whole.
def split(+g: Side, xs: +List<M.Cell>, +i: Nat) ->
    {Nat.add(cwm(g, List.get(&2, M.Cell, xs, i)), ex(g, xs, i)) == tot(g, xs) : Nat}:
  match xs i:
    case Nil{} _:
      {==}
    case Con{+x, +t} 0n:
      {==}
    case Con{+x, +t} 1n+p:
      %A.add_left_comm(cw(g, x), cwm(g, List.get(&2, M.Cell, t, p)), ex(g, t, p)) :
        {_ == Nat.add(cw(g, x), tot(g, t)) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(cw(g, x), n), Nat.add(cwm(g, List.get(&2, M.Cell, t, p)), ex(g, t, p)),
        tot(g, t), split(g, t, p))

# Storing c at entry i weighs at most c plus the rest.
def refill(+g: Side, xs: +List<M.Cell>, +i: Nat, +c: M.Cell) ->
    R.NatLe(tot(g, List.set(&2, M.Cell, xs, i, c)), Nat.add(cw(g, c), ex(g, xs, i))):
  match xs i:
    case Nil{} _:
      A.zero_le(Nat.add(cw(g, c), 0n))
    case Con{+x, +t} 0n:
      A.le_refl(Nat.add(cw(g, c), tot(g, t)))
    case Con{+x, +t} 1n+p:
      %A.add_left_comm(cw(g, x), cw(g, c), ex(g, t, p)) :
        R.NatLe(Nat.add(cw(g, x), tot(g, List.set(&2, M.Cell, t, p, c))), _)
      A.add_le_add_l(cw(g, x), tot(g, List.set(&2, M.Cell, t, p, c)), Nat.add(cw(g, c), ex(g, t, p)),
        refill(g, t, p, c))

# ---- Receiving an item ----

def Recv(+g: Side, got: Maybe<&2, M.Cell>, k: Nat, old: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{r}:
      R.NatLe(cw(g, r), Nat.add(k, old))

def push_ok(+g: Side, l: M.Load, +item: M.Item, -y: U32, -low: U32) ->
    Recv(g, M.woken(low, M.push(l, item, y)), iw(g, item), lw(g, l)):
  match l:
    case M.Empty{}:
      A.le_add_r(iw(g, item), 0n)
    case M.One{+a, p}:
      A.le_refl(Nat.add(iw(g, item), iw(g, a)))
    case M.Two{+a, p, +b, q}:
      A.le_refl(Nat.add(iw(g, item), Nat.add(iw(g, b), iw(g, a))))
    case M.Three{a, p, b, q, c, r}:
      Unit{}

def enter_ok(+g: Side, free: Bool, l: M.Load, +item: M.Item, -y: U32, -low: U32) ->
    Recv(g, M.enter(free, l, item, y, low), iw(g, item), lw(g, l)):
  match free:
    case True{}:
      push_ok(g, l, item, y, low)
    case False{}:
      Unit{}

def add_coal_ok(+g: Side, room: Bool, +coal: Nat, +sand: Nat, +made: Nat, -progress: U32, -turn: Nat) ->
    Recv(g, M.add_coal(room, coal, sand, made, progress, turn), iw(g, M.Coal{}), sw(g, coal, sand, made)):
  match room:
    case True{}:
      A.le_of_eq(sw(g, 1n+coal, sand, made), Nat.add(iw(g, M.Coal{}), sw(g, coal, sand, made)),
        Equal.sym(Nat, Nat.add(iw(g, M.Coal{}), sw(g, coal, sand, made)), sw(g, 1n+coal, sand, made),
          coal_in(g, coal, sand, made)))
    case False{}:
      Unit{}

def add_sand_ok(+g: Side, room: Bool, +coal: Nat, +sand: Nat, +made: Nat, -progress: U32, -turn: Nat) ->
    Recv(g, M.add_sand(room, coal, sand, made, progress, turn), iw(g, M.Sand{}), sw(g, coal, sand, made)):
  match room:
    case True{}:
      A.le_of_eq(sw(g, coal, 1n+sand, made), Nat.add(iw(g, M.Sand{}), sw(g, coal, sand, made)),
        Equal.sym(Nat, Nat.add(iw(g, M.Sand{}), sw(g, coal, sand, made)), sw(g, coal, 1n+sand, made),
          sand_in(g, coal, sand, made)))
    case False{}:
      Unit{}

def receive_ok(+g: Side, c: M.Cell, +side: Bool, +item: M.Item) ->
    Recv(g, M.receive(c, side, item), iw(g, item), cw(g, c)):
  match c:
    case M.Belt{load, +low, nap}:
      enter_ok(g, M.open(low, side), load, item, M.entry(side), low)
    case M.Smelt{+coal, +sand, +made, progress, turn}:
      match item:
        case M.Coal{}:
          add_coal_ok(g, Nat.is_lt(coal, 10n), coal, sand, made, progress, turn)
        case M.Sand{}:
          add_sand_ok(g, Nat.is_lt(sand, 10n), coal, sand, made, progress, turn)
        case M.Silicon{}:
          Unit{}
    case M.Still{}:
      Unit{}

# ---- Offering an item ----

def Off(+g: Side, h: Maybe<&2, Nat>, mw: Maybe<&2, M.Work>, k: Nat, base: Nat) -> Data:
  match mw:
    case None{}:
      Unit
    case Some{v}:
      R.NatLe(bud(g, h, v), Nat.add(k, base))

def ship_ok(+g: Side, +h: Maybe<&2, Nat>, item: M.Item, w: M.Work) ->
    R.NatLe(bud(g, h, M.ship(item, w)), Nat.add(iw(g, item), bud(g, h, w))):
  match item w:
    case M.Silicon{} M.Work{+cells, done, todo, +sold, wrong, lost}:
      %paid_one(g, sold) :
        R.NatLe(Nat.add(_, keep(g, h, cells)),
          Nat.add(iw(g, M.Silicon{}), Nat.add(paid(g, sold), keep(g, h, cells))))
      A.le_of_eq(Nat.add(Nat.add(iw(g, M.Silicon{}), paid(g, sold)), keep(g, h, cells)),
        Nat.add(iw(g, M.Silicon{}), Nat.add(paid(g, sold), keep(g, h, cells))),
        A.add_assoc(iw(g, M.Silicon{}), paid(g, sold), keep(g, h, cells)))
    case M.Coal{} M.Work{+cells, done, todo, +sold, wrong, lost}:
      A.le_add_l(iw(g, M.Coal{}), Nat.add(paid(g, sold), keep(g, h, cells)))
    case M.Sand{} M.Work{+cells, done, todo, +sold, wrong, lost}:
      A.le_add_l(iw(g, M.Sand{}), Nat.add(paid(g, sold), keep(g, h, cells)))

def stored_ok(+g: Side, +h: Maybe<&2, Nat>, got: Maybe<&2, M.Cell>, woke: Bool, +i: Nat, +k: Nat, -c: M.Cell,
  w: M.Work, rec: Recv(g, got, k, cw(g, c)),
  at: {List.get(&2, M.Cell, M.cells_of(w), i) == Some{c} : Maybe<&2, M.Cell>}) ->
    Off(g, h, M.stored(got, woke, i, w), k, bud(g, h, w)):
  match got:
    case None{}:
      Unit{}
    case Some{+r}:
      match w:
        case M.Work{+cells, done, todo, +sold, wrong, lost}:
          %A.add_left_comm(paid(g, sold), k, keep(g, h, cells)) :
            R.NatLe(Nat.add(paid(g, sold), keep(g, h, List.set(&2, M.Cell, cells, i, r))), _)
          A.add_le_add_l(paid(g, sold), keep(g, h, List.set(&2, M.Cell, cells, i, r)),
            Nat.add(k, keep(g, h, cells)),
            keep_set(g, h, cells, i, r, k,
              (%Equal.sym(Maybe<&2, M.Cell>, List.get(&2, M.Cell, cells, i), Some{c}, at) :
                R.NatLe(cw(g, r), Nat.add(k, cwm(g, _))); rec)))

def hand_ok(+g: Side, +h: Maybe<&2, Nat>, target: Maybe<&2, M.Cell>, +i: Nat, +side: Bool, +item: M.Item,
  w: M.Work, at: {List.get(&2, M.Cell, M.cells_of(w), i) == target : Maybe<&2, M.Cell>}) ->
    Off(g, h, M.hand(target, i, side, item, w), iw(g, item), bud(g, h, w)):
  match target:
    case None{}:
      Unit{}
    case Some{+c}:
      stored_ok(g, h, M.receive(c, side, item), M.asleep(c), i, iw(g, item), c, w,
        receive_ok(g, c, side, item), at)

def offer_ok(+g: Side, +h: Maybe<&2, Nat>, exit: M.Exit, +item: M.Item, w: M.Work) ->
    Off(g, h, M.offer(exit, item, w), iw(g, item), bud(g, h, w)):
  match exit:
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      ship_ok(g, h, item, w)
    case M.Into{+i, +side}:
      match w:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          hand_ok(g, h, List.get(&2, M.Cell, cells, i), i, side, item,
            M.Work{cells, done, todo, sold, wrong, lost}, {==})

def exits_ok(+g: Side, +h: Maybe<&2, Nat>, end: Bool, exit: M.Exit, +item: M.Item, w: M.Work) ->
    Off(g, h, M.exits(end, exit, item, w), iw(g, item), bud(g, h, w)):
  match end:
    case True{}:
      offer_ok(g, h, exit, item, w)
    case False{}:
      Unit{}

# ---- Updating one cell ----

# A cell's update: what the cell and the rest weigh afterwards, at most b.
def Moves(+g: Side, h: Maybe<&2, Nat>, r: M.Moved, b: Nat) -> Data:
  match r:
    case M.Moved{c, w}:
      R.NatLe(Nat.add(cw(g, c), bud(g, h, w)), b)

def moves_le(+g: Side, +h: Maybe<&2, Nat>, r: M.Moved, +b1: Nat, +b2: Nat, ok: Moves(g, h, r, b1),
  le: R.NatLe(b1, b2)) -> Moves(g, h, r, b2):
  match r:
    case M.Moved{+c, +w}:
      A.le_trans(Nat.add(cw(g, c), bud(g, h, w)), b1, b2, ok, le)

def stay(+g: Side, +h: Maybe<&2, Nat>, +c: M.Cell, +w: M.Work) ->
    Moves(g, h, M.Moved{c, w}, Nat.add(cw(g, c), bud(g, h, w))):
  A.le_refl(Nat.add(cw(g, c), bud(g, h, w)))

def one_go_ok(+g: Side, +h: Maybe<&2, Nat>, left: Maybe<&2, M.Work>, +a: M.Item, -p: U32, +w: M.Work,
  sent: Off(g, h, left, iw(g, a), bud(g, h, w))) ->
    Moves(g, h, M.one.go(left, a, p, w), Nat.add(iw(g, a), bud(g, h, w))):
  match left:
    case Some{v}:
      sent
    case None{}:
      A.le_refl(Nat.add(iw(g, a), bud(g, h, w)))

def move1_ok(+g: Side, +h: Maybe<&2, Nat>, +a: M.Item, +p: U32, +exit: M.Exit, +w: M.Work) ->
    Moves(g, h, M.move1(a, p, exit, w), Nat.add(iw(g, a), bud(g, h, w))):
  one_go_ok(g, h, M.leave(p, exit, a, w), a, p, w, exits_ok(g, h, U32.is_le(M.one(), p), exit, a, w))

def two_go_ok(+g: Side, +h: Maybe<&2, Nat>, left: Maybe<&2, M.Work>, +a: M.Item, +p: U32, +b: M.Item,
  +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, sent: Off(g, h, left, iw(g, a), bud(g, h, w))) ->
    Moves(g, h, M.two.go(left, a, p, b, q, speed, limit, exit, w), Nat.add(Nat.add(iw(g, b), iw(g, a)), bud(g, h, w))):
  match left:
    case Some{+v}:
      moves_le(g, h, M.move1(b, M.lead(q, speed, limit), exit, v), Nat.add(iw(g, b), bud(g, h, v)),
        Nat.add(Nat.add(iw(g, b), iw(g, a)), bud(g, h, w)),
        move1_ok(g, h, b, M.lead(q, speed, limit), exit, v),
        reassoc(Nat.add(iw(g, b), bud(g, h, v)), iw(g, b), iw(g, a), bud(g, h, w),
          A.add_le_add_l(iw(g, b), bud(g, h, v), Nat.add(iw(g, a), bud(g, h, w)), sent)))
    case None{}:
      A.le_refl(Nat.add(Nat.add(iw(g, b), iw(g, a)), bud(g, h, w)))

def move2_ok(+g: Side, +h: Maybe<&2, Nat>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32,
  +limit: U32, +exit: M.Exit, +w: M.Work) ->
    Moves(g, h, M.move2(a, p, b, q, speed, limit, exit, w), Nat.add(Nat.add(iw(g, b), iw(g, a)), bud(g, h, w))):
  two_go_ok(g, h, M.leave(p, exit, a, w), a, p, b, q, speed, limit, exit, w,
    exits_ok(g, h, U32.is_le(M.one(), p), exit, a, w))

def three_go_ok(+g: Side, +h: Maybe<&2, Nat>, left: Maybe<&2, M.Work>, +a: M.Item, +p: U32, +b: M.Item,
  +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work,
  sent: Off(g, h, left, iw(g, a), bud(g, h, w))) ->
    Moves(g, h, M.three.go(left, a, p, b, q, c, r, speed, limit, exit, w),
      Nat.add(Nat.add(iw(g, c), Nat.add(iw(g, b), iw(g, a))), bud(g, h, w))):
  match left:
    case Some{+v}:
      moves_le(g, h, M.move2(b, M.lead(q, speed, limit), c, r, speed, limit, exit, v),
        Nat.add(Nat.add(iw(g, c), iw(g, b)), bud(g, h, v)),
        Nat.add(Nat.add(iw(g, c), Nat.add(iw(g, b), iw(g, a))), bud(g, h, w)),
        move2_ok(g, h, b, M.lead(q, speed, limit), c, r, speed, limit, exit, v),
        (%A.add_assoc(iw(g, c), iw(g, b), iw(g, a)) :
          R.NatLe(Nat.add(Nat.add(iw(g, c), iw(g, b)), bud(g, h, v)), Nat.add(_, bud(g, h, w)))
         reassoc(Nat.add(Nat.add(iw(g, c), iw(g, b)), bud(g, h, v)), Nat.add(iw(g, c), iw(g, b)), iw(g, a),
           bud(g, h, w),
           A.add_le_add_l(Nat.add(iw(g, c), iw(g, b)), bud(g, h, v), Nat.add(iw(g, a), bud(g, h, w)), sent))))
    case None{}:
      A.le_refl(Nat.add(Nat.add(iw(g, c), Nat.add(iw(g, b), iw(g, a))), bud(g, h, w)))

def move3_ok(+g: Side, +h: Maybe<&2, Nat>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32,
  +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work) ->
    Moves(g, h, M.move3(a, p, b, q, c, r, speed, limit, exit, w),
      Nat.add(Nat.add(iw(g, c), Nat.add(iw(g, b), iw(g, a))), bud(g, h, w))):
  three_go_ok(g, h, M.leave(p, exit, a, w), a, p, b, q, c, r, speed, limit, exit, w,
    exits_ok(g, h, U32.is_le(M.one(), p), exit, a, w))

def roll_ok(+g: Side, +h: Maybe<&2, Nat>, load: M.Load, +nap: Nat, +speed: U32, +exit: M.Exit, +limit: U32,
  +w: M.Work) -> Moves(g, h, M.roll(load, nap, speed, exit, limit, w), Nat.add(lw(g, load), bud(g, h, w))):
  match load:
    case M.Empty{}:
      A.le_refl(bud(g, h, w))
    case M.One{+a, +p}:
      move1_ok(g, h, a, M.lead(p, speed, limit), exit, w)
    case M.Two{+a, +p, +b, +q}:
      move2_ok(g, h, a, M.lead(p, speed, limit), b, q, speed, limit, exit, w)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(g, h, a, M.lead(p, speed, limit), b, q, c, r, speed, limit, exit, w)

# Smelters: a silicon handed on, or none.
def SentOk(+g: Side, h: Maybe<&2, Nat>, o: Maybe<&2, M.Sent>, k: Nat, base: Nat) -> Data:
  match o:
    case None{}:
      Unit
    case Some{M.Sent{t, v}}:
      R.NatLe(bud(g, h, v), Nat.add(k, base))

def try_ok(+g: Side, +h: Maybe<&2, Nat>, sent: Maybe<&2, M.Work>, +j: Nat, rest: Unit -> Maybe<&2, M.Sent>,
  -k: Nat, -base: Nat, ok: Off(g, h, sent, k, base), next: @u:Unit -> SentOk(g, h, rest(u), k, base)) ->
    SentOk(g, h, M.try(sent, j, rest), k, base):
  match sent:
    case Some{v}:
      ok
    case None{}:
      next(Unit{})

def due_ok(+g: Side, +h: Maybe<&2, Nat>, now: Bool, exit: M.Exit, +w: M.Work) ->
    Off(g, h, M.due(now, exit, w), iw(g, M.Silicon{}), bud(g, h, w)):
  match now:
    case True{}:
      offer_ok(g, h, exit, M.Silicon{}, w)
    case False{}:
      Unit{}

def seek_ok(+g: Side, +h: Maybe<&2, Nat>, outs: +List<M.Exit>, +j: Nat, +turn: Nat, +late: Bool, +w: M.Work) ->
    SentOk(g, h, M.seek(outs, j, turn, late, w), iw(g, M.Silicon{}), bud(g, h, w)):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+e, +rest}:
      try_ok(g, h, M.due(Bool.not(Bool.xor(Nat.is_le(turn, j), late)), e, w), j,
        u => M.seek(rest, 1n+j, turn, late, w), iw(g, M.Silicon{}), bud(g, h, w),
        due_ok(g, h, Bool.not(Bool.xor(Nat.is_le(turn, j), late)), e, w),
        u => seek_ok(g, h, rest, 1n+j, turn, late, w))

def or_early_ok(+g: Side, +h: Maybe<&2, Nat>, found: Maybe<&2, M.Sent>, +outs: +List<M.Exit>, +turn: Nat,
  +w: M.Work, sent: SentOk(g, h, found, iw(g, M.Silicon{}), bud(g, h, w))) ->
    SentOk(g, h, M.or_early(found, outs, turn, w), iw(g, M.Silicon{}), bud(g, h, w)):
  match found:
    case Some{f}:
      sent
    case None{}:
      seek_ok(g, h, outs, 0n, turn, False{}, w)

def unload_ok(+g: Side, +h: Maybe<&2, Nat>, +outs: +List<M.Exit>, +turn: Nat, +w: M.Work) ->
    SentOk(g, h, M.unload(outs, turn, w), iw(g, M.Silicon{}), bud(g, h, w)):
  or_early_ok(g, h, M.seek(outs, 0n, turn, True{}, w), outs, turn, w, seek_ok(g, h, outs, 0n, turn, True{}, w))

# A silicon leaves a stock of c, s, 1 + m: the rest weighs what it did.
def handed(+g: Side, +h: Maybe<&2, Nat>, +c: Nat, +s: Nat, +m: Nat, +v: M.Work, +w: M.Work,
  sent: R.NatLe(bud(g, h, v), Nat.add(iw(g, M.Silicon{}), bud(g, h, w)))) ->
    R.NatLe(Nat.add(sw(g, c, s, m), bud(g, h, v)), Nat.add(Nat.add(iw(g, M.Silicon{}), sw(g, c, s, m)), bud(g, h, w))):
  reassoc(Nat.add(sw(g, c, s, m), bud(g, h, v)), iw(g, M.Silicon{}), sw(g, c, s, m), bud(g, h, w),
    (%A.add_left_comm(sw(g, c, s, m), iw(g, M.Silicon{}), bud(g, h, w)) :
      R.NatLe(Nat.add(sw(g, c, s, m), bud(g, h, v)), _)
     A.add_le_add_l(sw(g, c, s, m), bud(g, h, v), Nat.add(iw(g, M.Silicon{}), bud(g, h, w)), sent)))

def crafted_ok(+g: Side, +h: Maybe<&2, Nat>, out: Maybe<&2, M.Sent>, +c: Nat, +s: Nat, +m: Nat, -progress: U32,
  -turn: Nat, +w: M.Work, sent: SentOk(g, h, out, iw(g, M.Silicon{}), bud(g, h, w))) ->
    Moves(g, h, M.crafted(out, c, s, m, progress, turn, w), Nat.add(sw(g, 1n+c, 2n+s, m), bud(g, h, w))):
  match out:
    case Some{M.Sent{t, +v}}:
      %craft(g, c, s, m) : R.NatLe(Nat.add(sw(g, c, s, m), bud(g, h, v)), Nat.add(_, bud(g, h, w)))
      handed(g, h, c, s, m, v, w, sent)
    case None{}:
      %bump(g, c, s, m) : R.NatLe(Nat.add(_, bud(g, h, w)), Nat.add(sw(g, 1n+c, 2n+s, m), bud(g, h, w)))
      %craft(g, c, s, m) :
        R.NatLe(Nat.add(Nat.add(iw(g, M.Silicon{}), sw(g, c, s, m)), bud(g, h, w)), Nat.add(_, bud(g, h, w)))
      A.le_refl(Nat.add(Nat.add(iw(g, M.Silicon{}), sw(g, c, s, m)), bud(g, h, w)))

def heat_ok(+g: Side, +h: Maybe<&2, Nat>, unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +progress: U32,
  +full: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work) ->
    Moves(g, h, M.heat(unfinished, c, s, m, progress, full, turn, outs, w), Nat.add(sw(g, 1n+c, 2n+s, m), bud(g, h, w))):
  match unfinished:
    case True{}:
      A.le_refl(Nat.add(sw(g, 1n+c, 2n+s, m), bud(g, h, w)))
    case False{}:
      crafted_ok(g, h, M.unload(outs, turn, w), c, s, m, M.within((progress - full : U32)), turn, w,
        unload_ok(g, h, outs, turn, w))

def cook_ok(+g: Side, +h: Maybe<&2, Nat>, ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32,
  +turn: Nat, +gain: U32, +full: U32, +outs: +List<M.Exit>, +w: M.Work) ->
    Moves(g, h, M.cook(ready, coal, sand, made, progress, turn, gain, full, outs, w),
      Nat.add(sw(g, coal, sand, made), bud(g, h, w))):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      heat_ok(g, h, U32.is_lt(M.rounded((progress + gain : U32)), full), c, s, made,
        M.rounded((progress + gain : U32)), full, turn, outs, w)
    case True{} 0n +s:
      A.le_refl(Nat.add(sw(g, 0n, s, made), bud(g, h, w)))
    case True{} 1n++c 0n:
      A.le_refl(Nat.add(sw(g, 1n+c, 0n, made), bud(g, h, w)))
    case True{} 1n++c 1n:
      A.le_refl(Nat.add(sw(g, 1n+c, 1n, made), bud(g, h, w)))
    case False{} +c +s:
      A.le_refl(Nat.add(sw(g, c, s, made), bud(g, h, w)))

def dumped_ok(+g: Side, +h: Maybe<&2, Nat>, out: Maybe<&2, M.Sent>, +c: Nat, +s: Nat, +m: Nat, -progress: U32,
  -turn: Nat, +w: M.Work, sent: SentOk(g, h, out, iw(g, M.Silicon{}), bud(g, h, w))) ->
    Moves(g, h, M.dumped(out, c, s, m, progress, turn, w), Nat.add(sw(g, c, s, 1n+m), bud(g, h, w))):
  match out:
    case Some{M.Sent{t, +v}}:
      %bump(g, c, s, m) : R.NatLe(Nat.add(sw(g, c, s, m), bud(g, h, v)), Nat.add(_, bud(g, h, w)))
      handed(g, h, c, s, m, v, w, sent)
    case None{}:
      A.le_refl(Nat.add(sw(g, c, s, 1n+m), bud(g, h, w)))

def dump_ok(+g: Side, +h: Maybe<&2, Nat>, fire: Bool, +outs: +List<M.Exit>, r: M.Moved, +b: Nat,
  ok: Moves(g, h, r, b)) -> Moves(g, h, M.dump(fire, outs, r), b):
  match fire:
    case False{}:
      ok
    case True{}:
      match r:
        case M.Moved{M.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
          moves_le(g, h, M.dumped(M.unload(outs, turn, w), coal, sand, made, progress, turn, w),
            Nat.add(sw(g, coal, sand, 1n+made), bud(g, h, w)), b,
            dumped_ok(g, h, M.unload(outs, turn, w), coal, sand, made, progress, turn, w,
              unload_ok(g, h, outs, turn, w)), ok)
        case M.Moved{M.Smelt{coal, sand, 0n, progress, turn}, w}:
          ok
        case M.Moved{M.Belt{load, low, nap}, w}:
          ok
        case M.Moved{M.Still{}, w}:
          ok

def update_ok(+g: Side, +h: Maybe<&2, Nat>, part: Maybe<&2, M.Part>, c: M.Cell, +fire: Bool, +w: M.Work) ->
    Moves(g, h, M.update(part, c, fire, w), Nat.add(cw(g, c), bud(g, h, w))):
  match part:
    case None{}:
      stay(g, h, c, w)
    case Some{M.Fixed{}}:
      stay(g, h, c, w)
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{load, +low, +nap}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              roll_ok(g, h, load, nap, speed, exit, M.limit(aligned, exit, cells),
                M.Work{cells, done, todo, sold, wrong, lost})
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          stay(g, h, M.Smelt{coal, sand, made, progress, turn}, w)
        case M.Still{}:
          stay(g, h, M.Still{}, w)
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      match c:
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          dump_ok(g, h, fire, outs,
            M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, w),
            Nat.add(sw(g, coal, sand, made), bud(g, h, w)),
            cook_ok(g, h, on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, w))
        case M.Belt{+load, +low, +nap}:
          stay(g, h, M.Belt{load, low, nap}, w)
        case M.Still{}:
          stay(g, h, M.Still{}, w)

# ---- The update loop ----

# Writing the updated cell back. Whatever was handed to entry i meanwhile is
# overwritten, which only loses weight.
def settled(+g: Side, +cells: +List<M.Cell>, +i: Nat, +c: M.Cell, +sold: Nat, +b: Nat,
  ok: R.NatLe(Nat.add(cw(g, c), Nat.add(paid(g, sold), ex(g, cells, i))), b)) ->
    R.NatLe(Nat.add(paid(g, sold), tot(g, List.set(&2, M.Cell, cells, i, c))), b):
  A.le_trans(Nat.add(paid(g, sold), tot(g, List.set(&2, M.Cell, cells, i, c))),
    Nat.add(cw(g, c), Nat.add(paid(g, sold), ex(g, cells, i))), b,
    (%A.add_left_comm(paid(g, sold), cw(g, c), ex(g, cells, i)) :
      R.NatLe(Nat.add(paid(g, sold), tot(g, List.set(&2, M.Cell, cells, i, c))), _)
     A.add_le_add_l(paid(g, sold), tot(g, List.set(&2, M.Cell, cells, i, c)), Nat.add(cw(g, c), ex(g, cells, i)),
       refill(g, cells, i, c))), ok)

def requeue_ok(+g: Side, gone: Bool, +c: M.Cell, +i: Nat, w: M.Work, +b: Nat,
  ok: R.NatLe(Nat.add(cw(g, c), bud(g, Some{i}, w)), b)) -> R.NatLe(bud(g, None{}, M.requeue(gone, c, i, w)), b):
  match gone:
    case True{}:
      match w:
        case M.Work{+cells, done, todo, +sold, wrong, lost}:
          settled(g, cells, i, c, sold, b, ok)
    case False{}:
      match w:
        case M.Work{+cells, done, todo, +sold, wrong, lost}:
          settled(g, cells, i, c, sold, b, ok)

def settle_ok(+g: Side, +i: Nat, r: M.Moved, +b: Nat, ok: Moves(g, Some{i}, r, b)) ->
    R.NatLe(bud(g, None{}, M.settle(i, r)), b):
  match r:
    case M.Moved{+c, w}:
      requeue_ok(g, M.asleep(c), c, i, w, b, ok)

def entered(+g: Side, +c: M.Cell, +i: Nat, w: M.Work,
  at: {List.get(&2, M.Cell, M.cells_of(w), i) == Some{c} : Maybe<&2, M.Cell>}) ->
    R.NatLe(Nat.add(cw(g, c), bud(g, Some{i}, w)), bud(g, None{}, w)):
  match w:
    case M.Work{+cells, done, todo, +sold, wrong, lost}:
      %A.add_left_comm(paid(g, sold), cw(g, c), ex(g, cells, i)) : R.NatLe(_, Nat.add(paid(g, sold), tot(g, cells)))
      A.add_le_add_l(paid(g, sold), Nat.add(cw(g, c), ex(g, cells, i)), tot(g, cells),
        A.le_of_eq(Nat.add(cw(g, c), ex(g, cells, i)), tot(g, cells),
          (%at : {Nat.add(cwm(g, _), ex(g, cells, i)) == tot(g, cells) : Nat}
           split(g, cells, i))))

def visit_ok(+g: Side, cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +i: Nat, +fire: Bool, +w: M.Work,
  at: {List.get(&2, M.Cell, M.cells_of(w), i) == cell : Maybe<&2, M.Cell>}) ->
    R.NatLe(bud(g, None{}, M.visit(cell, part, i, fire, w)), bud(g, None{}, w)):
  match cell:
    case None{}:
      match w:
        case M.Work{+cells, done, todo, +sold, wrong, lost}:
          A.le_refl(Nat.add(paid(g, sold), tot(g, cells)))
    case Some{+c}:
      A.le_trans(bud(g, None{}, M.settle(i, M.update(part, c, fire, w))),
        Nat.add(cw(g, c), bud(g, Some{i}, w)), bud(g, None{}, w),
        settle_ok(g, i, M.update(part, c, fire, w), Nat.add(cw(g, c), bud(g, Some{i}, w)),
          update_ok(g, Some{i}, part, c, fire, w)),
        entered(g, c, i, w, at))

def run_ok(+g: Side, fuel: Nat, +parts: +List<M.Part>, +fire: Bool, w: M.Work) ->
    R.NatLe(bud(g, None{}, M.run(fuel, parts, fire, w)), bud(g, None{}, w)):
  match fuel:
    case 0n:
      match w:
        case M.Work{+cells, done, Nil{}, +sold, wrong, lost}:
          A.le_refl(Nat.add(paid(g, sold), tot(g, cells)))
        case M.Work{+cells, done, Con{i, rest}, +sold, wrong, lost}:
          A.le_refl(Nat.add(paid(g, sold), tot(g, cells)))
    case 1n++f:
      match w:
        case M.Work{+cells, done, Nil{}, +sold, wrong, lost}:
          A.le_refl(Nat.add(paid(g, sold), tot(g, cells)))
        case M.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          A.le_trans(
            bud(g, None{}, M.run(f, parts, fire, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i),
              i, fire, M.Work{cells, done, rest, sold, wrong, lost}))),
            bud(g, None{}, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost})),
            Nat.add(paid(g, sold), tot(g, cells)),
            run_ok(g, f, parts, fire, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost})),
            visit_ok(g, List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost}, {==}))

# ---- Feeds ----

# A feed so far: the work weighs at most base plus what it placed.
def FillOk(+g: Side, item: M.Item, f: M.Fill, base: Nat) -> Data:
  match f:
    case M.Fill{level, count, w}:
      R.NatLe(bud(g, None{}, w), Nat.add(Nat.mul(count, iw(g, item)), base))

def fed_ok(+g: Side, took: Maybe<&2, M.Work>, -level: Nat, -unit: Nat, +count: Nat, +w: M.Work, +item: M.Item,
  +base: Nat, sent: Off(g, None{}, took, iw(g, item), bud(g, None{}, w)),
  ok: R.NatLe(bud(g, None{}, w), Nat.add(Nat.mul(count, iw(g, item)), base))) ->
    FillOk(g, item, M.fed(took, level, unit, count, w), base):
  match took:
    case Some{+v}:
      reassoc(bud(g, None{}, v), iw(g, item), Nat.mul(count, iw(g, item)), base,
        A.le_trans(bud(g, None{}, v), Nat.add(iw(g, item), bud(g, None{}, w)),
          Nat.add(iw(g, item), Nat.add(Nat.mul(count, iw(g, item)), base)), sent,
          A.add_le_add_l(iw(g, item), bud(g, None{}, w), Nat.add(Nat.mul(count, iw(g, item)), base), ok)))
    case None{}:
      ok

def filled(+g: Side, +port: Nat, +unit: Nat, +item: M.Item, +level: Nat, +count: Nat, +w: M.Work, +base: Nat,
  ok: R.NatLe(bud(g, None{}, w), Nat.add(Nat.mul(count, iw(g, item)), base))) ->
    FillOk(g, item, M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w), level, unit, count, w),
      base):
  fed_ok(g, M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w), level, unit, count, w, item, base,
    exits_ok(g, None{}, Nat.is_le(unit, level), M.Into{port, False{}}, item, w), ok)

def fill_go_ok(+g: Side, r: Nat, +port: Nat, +unit: Nat, +item: M.Item, f: M.Fill, +base: Nat,
  ok: FillOk(g, item, f, base)) -> FillOk(g, item, M.fill.go(r, port, unit, item, f), base):
  match r:
    case 0n:
      ok
    case 1n++p:
      match f:
        case M.Fill{+level, +count, +w}:
          fill_go_ok(g, p, port, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w), level, unit, count, w), base,
            filled(g, port, unit, item, level, count, w, base, ok))

def capped_ok(+g: Side, unit: Nat, f: M.Fill, -item: M.Item, -base: Nat, ok: FillOk(g, item, f, base)) ->
    FillOk(g, item, M.capped(unit, f), base):
  match f:
    case M.Fill{level, count, w}:
      ok

def fill_ok(+g: Side, f: M.Feed, +item: M.Item, +level: Nat, +w: M.Work) ->
    FillOk(g, item, M.fill(f, item, level, w), bud(g, None{}, w)):
  match f:
    case M.Feed{None{}, +rate}:
      capped_ok(g, R.den(rate), M.Fill{Nat.add(R.num(rate), level), 0n, w}, item, bud(g, None{}, w),
        A.le_refl(bud(g, None{}, w)))
    case M.Feed{Some{+i}, +rate}:
      capped_ok(g, R.den(rate), M.fill.go(3n, i, R.den(rate), item, M.Fill{Nat.add(R.num(rate), level), 0n, w}),
        item, bud(g, None{}, w),
        fill_go_ok(g, 3n, i, R.den(rate), item, M.Fill{Nat.add(R.num(rate), level), 0n, w}, bud(g, None{}, w),
          A.le_refl(bud(g, None{}, w))))

def fill_more(+g: Side, +item: M.Item, f: M.Fill, +b1: Nat, +b2: Nat, ok: FillOk(g, item, f, b1),
  le: R.NatLe(b1, b2)) -> FillOk(g, item, f, b2):
  match f:
    case M.Fill{level, +count, +w}:
      A.le_trans(bud(g, None{}, w), Nat.add(Nat.mul(count, iw(g, item)), b1),
        Nat.add(Nat.mul(count, iw(g, item)), b2), ok,
        A.add_le_add_l(Nat.mul(count, iw(g, item)), b1, b2, le))

# ---- A whole tick ----

# What a tick reports and leaves, against x plus what the feeds placed.
def AfterOk(+g: Side, r: M.After, x: Nat) -> Data:
  match r:
    case M.After{M.State{cells, order, coal, sand, clock, fault}, M.Report{a, b, c}}:
      R.NatLe(Nat.add(paid(g, a), tot(g, cells)),
        Nat.add(Nat.mul(c, iw(g, M.Sand{})), Nat.add(Nat.mul(b, iw(g, M.Coal{})), x)))

# A fault delivers nothing, which is never more.
def deliver_le(+g: Side, f: Bool, +sold: Nat) -> R.NatLe(paid(g, M.deliver(f, sold)), paid(g, sold)):
  match f:
    case True{}:
      paid_low(g, sold)
    case False{}:
      A.le_refl(paid(g, sold))

def close_ok(+g: Side, m: M.Machine, w: M.Work, -coal: Nat, +coal_in: Nat, -sand: Nat, +sand_in: Nat, -clock: Nat,
  +fault: Bool, +x: Nat,
  ok: R.NatLe(bud(g, None{}, w),
    Nat.add(Nat.mul(sand_in, iw(g, M.Sand{})), Nat.add(Nat.mul(coal_in, iw(g, M.Coal{})), x)))) ->
    AfterOk(g, M.close(m, w, coal, coal_in, sand, sand_in, clock, fault), x):
  match m:
    case M.Machine{parts, +coal_feed, +sand_feed}:
      match w:
        case M.Work{+cells, done, todo, +sold, +wrong, +lost}:
          +f = {fault || (lost || (wrong || Bool.not(M.port_pure(coal_feed, M.Coal{}, cells) &&
              M.port_pure(sand_feed, M.Sand{}, cells)))) : Bool}
          A.le_trans(Nat.add(paid(g, M.deliver(f, sold)), tot(g, cells)), Nat.add(paid(g, sold), tot(g, cells)),
            Nat.add(Nat.mul(sand_in, iw(g, M.Sand{})), Nat.add(Nat.mul(coal_in, iw(g, M.Coal{})), x)),
            A.add_le_add_r(paid(g, M.deliver(f, sold)), paid(g, sold), tot(g, cells), deliver_le(g, f, sold)), ok)

def with_sand_ok(+g: Side, +parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, f: M.Fill, +coal: Nat, +coal_in: Nat,
  +clock: Nat, +fault: Bool, +x: Nat, ok: FillOk(g, M.Sand{}, f, Nat.add(Nat.mul(coal_in, iw(g, M.Coal{})), x))) ->
    AfterOk(g, M.with_sand(M.Machine{parts, cf, sf}, f, coal, coal_in, clock, fault), x):
  match f:
    case M.Fill{+sand, +sand_in, +w}:
      close_ok(g, M.Machine{parts, cf, sf},
        M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w),
        coal, coal_in, sand, sand_in, clock, fault, x,
        A.le_trans(bud(g, None{}, M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w)),
          bud(g, None{}, w),
          Nat.add(Nat.mul(sand_in, iw(g, M.Sand{})), Nat.add(Nat.mul(coal_in, iw(g, M.Coal{})), x)),
          run_ok(g, Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w), ok))

def with_coal_ok(+g: Side, +parts: +List<M.Part>, +cf: M.Feed, +sf: M.Feed, f: M.Fill, +sand: Nat, +clock: Nat,
  +fault: Bool, +x: Nat, ok: FillOk(g, M.Coal{}, f, x)) ->
    AfterOk(g, M.with_coal(M.Machine{parts, cf, sf}, f, sand, clock, fault), x):
  match f:
    case M.Fill{+coal, +coal_in, +w}:
      with_sand_ok(g, parts, cf, sf, M.fill(sf, M.Sand{}, sand, w), coal, coal_in, clock, fault, x,
        fill_more(g, M.Sand{}, M.fill(sf, M.Sand{}, sand, w), bud(g, None{}, w),
          Nat.add(Nat.mul(coal_in, iw(g, M.Coal{})), x), fill_ok(g, sf, M.Sand{}, sand, w), ok))

def totS(+g: Side, s: M.State) -> Nat:
  match s:
    case M.State{cells, order, coal, sand, clock, fault}:
      tot(g, cells)

def tick_ok(+g: Side, m: M.Machine, s: M.State) -> AfterOk(g, M.tick(m, s), totS(g, s)):
  match m:
    case M.Machine{+parts, +cf, +sf}:
      match s:
        case M.State{+cells, +order, +coal, +sand, +clock, +fault}:
          +w0 = {M.Work{cells, Nil{}, order, 0n, False{}, False{}} : M.Work}
          with_coal_ok(g, parts, cf, sf, M.fill(cf, M.Coal{}, coal, w0), sand, M.later(clock), fault, tot(g, cells),
            fill_more(g, M.Coal{}, M.fill(cf, M.Coal{}, coal, w0), bud(g, None{}, w0), tot(g, cells),
              fill_ok(g, cf, M.Coal{}, coal, w0),
              A.le_of_eq(bud(g, None{}, w0), tot(g, cells), paid_nil(g, tot(g, cells)))))

# ---- The ledger ----

# What a state holds, weighed on gauge g.
def held(+g: Side, x: M.Live) -> Nat:
  match x:
    case M.Live{m, s}:
      totS(g, s)

# What a tick takes from the gauge's own feed.
def take(g: Side, coal: Nat, sand: Nat) -> Nat:
  match g:
    case OfCoal{}:
      coal
    case OfSand{}:
      sand

def take_eq(+g: Side, +b: Nat, +c: Nat, -x: Nat) ->
    {Nat.add(Nat.mul(c, iw(g, M.Sand{})), Nat.add(Nat.mul(b, iw(g, M.Coal{})), x)) == Nat.add(take(g, b, c), x) : Nat}:
  match g:
    case OfCoal{}:
      %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) :
        {Nat.add(_, Nat.add(Nat.mul(b, 1n), x)) == Nat.add(b, x) : Nat}
      %Equal.sym(Nat, Nat.mul(b, 1n), b, A.mul_one(b)) : {Nat.add(_, x) == Nat.add(b, x) : Nat}
      {==}
    case OfSand{}:
      %Equal.sym(Nat, Nat.mul(b, 0n), 0n, A.mul_zero(b)) :
        {Nat.add(Nat.mul(c, 1n), Nat.add(_, x)) == Nat.add(c, x) : Nat}
      %Equal.sym(Nat, Nat.mul(c, 1n), c, A.mul_one(c)) : {Nat.add(_, x) == Nat.add(c, x) : Nat}
      {==}

def report_ok(+g: Side, -m: M.Machine, r: M.After, +x: Nat, ok: AfterOk(g, r, x)) ->
    R.NatLe(Nat.add(paid(g, M.silicon_in(M.report_of(r))), held(g, M.after(m, r))),
      Nat.add(take(g, M.coal_in(M.report_of(r)), M.sand_in(M.report_of(r))), x)):
  match r:
    case M.After{M.State{+cells, order, coal, sand, clock, fault}, M.Report{+a, +b, +c}}:
      %take_eq(g, b, c, x) : R.NatLe(Nat.add(paid(g, a), tot(g, cells)), _)
      ok

# One tick, from any state of any machine.
law step_ledger:
  for +g: Side
  for x: M.Live
  R.NatLe(Nat.add(paid(g, M.silicon(x)), held(g, M.step(x))), Nat.add(take(g, M.coal(x), M.sand(x)), held(g, x)))

def step_ledger(g, x):
  match x:
    case M.Live{+m, +s}:
      report_ok(g, m, M.tick(m, s), totS(g, s), tick_ok(g, m, s))

# What the first t ticks take from the gauge's feed.
def taken(g: Side, t: Nat, +x: M.Live) -> Nat:
  match g:
    case OfCoal{}:
      C.made(~M.Live, ~M.step, ~M.coal, t, x)
    case OfSand{}:
      C.made(~M.Live, ~M.step, ~M.sand, t, x)

def taken_succ(+g: Side, -p: Nat, -x: M.Live) ->
    {Nat.add(take(g, M.coal(x), M.sand(x)), taken(g, p, M.step(x))) == taken(g, 1n+p, x) : Nat}:
  match g:
    case OfCoal{}:
      {==}
    case OfSand{}:
      {==}

def taken_zero(+g: Side, -x: M.Live, +y: Nat) -> R.NatLe(Nat.add(paid(g, 0n), y), Nat.add(taken(g, 0n, x), y)):
  match g:
    case OfCoal{}:
      A.le_refl(y)
    case OfSand{}:
      A.le_refl(y)

# (p1 + p2) + r <= (t1 + t2) + l from p2 + r <= t2 + s and p1 + s <= t1 + l.
def chain(+p1: Nat, +p2: Nat, +r: Nat, +t1: Nat, +t2: Nat, +s: Nat, +l: Nat,
  ih: R.NatLe(Nat.add(p2, r), Nat.add(t2, s)), st: R.NatLe(Nat.add(p1, s), Nat.add(t1, l))) ->
    R.NatLe(Nat.add(Nat.add(p1, p2), r), Nat.add(Nat.add(t1, t2), l)):
  %Equal.sym(Nat, Nat.add(Nat.add(p1, p2), r), Nat.add(p1, Nat.add(p2, r)), A.add_assoc(p1, p2, r)) :
    R.NatLe(_, Nat.add(Nat.add(t1, t2), l))
  reassoc(Nat.add(p1, Nat.add(p2, r)), t1, t2, l,
    A.le_trans(Nat.add(p1, Nat.add(p2, r)), Nat.add(p1, Nat.add(t2, s)), Nat.add(t1, Nat.add(t2, l)),
      A.add_le_add_l(p1, Nat.add(p2, r), Nat.add(t2, s), ih),
      (%A.add_left_comm(t2, p1, s) : R.NatLe(_, Nat.add(t1, Nat.add(t2, l)))
       %A.add_left_comm(t2, t1, l) :
         R.NatLe(Nat.add(t2, Nat.add(p1, s)), _)
       A.add_le_add_l(t2, Nat.add(p1, s), Nat.add(t1, l), st))))

# The invariant over t ticks, from any state: weight delivered plus weight
# held at the end is at most weight taken plus weight held at the start.
law ledger:
  for t: Nat
  for +g: Side
  for +x: M.Live
  R.NatLe(Nat.add(paid(g, C.made(~M.Live, ~M.step, ~M.silicon, t, x)), held(g, C.run(~M.Live, ~M.step, t, x))),
    Nat.add(taken(g, t, x), held(g, x)))

def ledger(t, g, x):
  match t:
    case 0n:
      taken_zero(g, x, held(g, x))
    case 1n++p:
      +sx = {M.step(x) : M.Live}
      +si = {M.silicon(x) : Nat}
      +rest = {C.made(~M.Live, ~M.step, ~M.silicon, p, sx) : Nat}
      %taken_succ(g, p, x) :
        R.NatLe(Nat.add(paid(g, Nat.add(si, rest)), held(g, C.run(~M.Live, ~M.step, p, sx))), Nat.add(_, held(g, x)))
      %paid_add(g, si, rest) :
        R.NatLe(Nat.add(_, held(g, C.run(~M.Live, ~M.step, p, sx))),
          Nat.add(Nat.add(take(g, M.coal(x), M.sand(x)), taken(g, p, sx)), held(g, x)))
      chain(paid(g, si), paid(g, rest), held(g, C.run(~M.Live, ~M.step, p, sx)), take(g, M.coal(x), M.sand(x)),
        taken(g, p, sx), held(g, sx), held(g, x), ledger(p, g, sx), step_ledger(g, x))

# A machine starts empty.
def fresh_zero(+g: Side, p: M.Part) -> {cw(g, M.fresh(p)) == 0n : Nat}:
  match p:
    case M.Track{speed, exit, aligned}:
      {==}
    case M.Oven{on, gain, full, outs}:
      sw_zero(g)
    case M.Fixed{}:
      {==}

def fresh_empty(+g: Side, ps: +List<M.Part>) -> {tot(g, M.fresh_all(ps)) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +rest}:
      %Equal.sym(Nat, cw(g, M.fresh(p)), 0n, fresh_zero(g, p)) :
        {Nat.add(_, tot(g, M.fresh_all(rest))) == 0n : Nat}
      fresh_empty(g, rest)

def start_empty(+g: Side, m: M.Machine) -> {tot(g, M.start(m)) == 0n : Nat}:
  match m:
    case M.Machine{parts, coal, sand}:
      fresh_empty(g, parts)

law init_empty:
  for +g: Side
  for +j: M.Job
  {held(g, M.init(j)) == 0n : Nat}

def init_empty(g, j):
  start_empty(g, M.compile(j))

def from_init(+g: Side, +t: Nat, +j: M.Job) ->
    R.NatLe(paid(g, C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(j))), taken(g, t, M.init(j))):
  +a = {paid(g, C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(j))) : Nat}
  +e = {held(g, C.run(~M.Live, ~M.step, t, M.init(j))) : Nat}
  A.le_trans(a, Nat.add(a, e), taken(g, t, M.init(j)), A.le_add_r(a, e),
    A.le_trans(Nat.add(a, e), Nat.add(taken(g, t, M.init(j)), held(g, M.init(j))), taken(g, t, M.init(j)),
      ledger(t, g, M.init(j)),
      (%Equal.sym(Nat, held(g, M.init(j)), 0n, init_empty(g, j)) : R.NatLe(Nat.add(taken(g, t, M.init(j)), _), taken(g, t, M.init(j)))
       A.le_of_eq(Nat.add(taken(g, t, M.init(j)), 0n), taken(g, t, M.init(j)), A.add_zero(taken(g, t, M.init(j)))))))

# ---- Conservation ----

# For any job and horizon: silicon delivered <= coal taken.
law silicon_le_coal:
  for +j: M.Job
  for +t: Nat
  {Nat.is_le(C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(j)), C.made(~M.Live, ~M.step, ~M.coal, t, M.init(j))) ==
    True{} : Bool}

def silicon_le_coal(j, t):
  from_init(OfCoal{}, t, j)

# For any job and horizon: 2 * silicon delivered <= sand taken.
law silicon_le_sand:
  for +j: M.Job
  for +t: Nat
  {Nat.is_le(Nat.mul(2n, C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(j))),
    C.made(~M.Live, ~M.step, ~M.sand, t, M.init(j))) == True{} : Bool}

def silicon_le_sand(j, t):
  from_init(OfSand{}, t, j)

# ---- From counts to rates ----

def turn(+d: Nat, +a: Nat, +t: Nat) -> {Nat.mul(d, Nat.mul(a, t)) == Nat.mul(Nat.mul(a, d), t) : Nat}:
  Equal.trans(Nat, Nat.mul(d, Nat.mul(a, t)), Nat.mul(a, Nat.mul(d, t)), Nat.mul(Nat.mul(a, d), t),
    R.mul_left(d, a, t), Equal.sym(Nat, Nat.mul(Nat.mul(a, d), t), Nat.mul(a, Nat.mul(d, t)), A.mul_assoc(a, d, t)))

def swap(+d2: Nat, +d1: Nat, +n: Nat, +y: Nat) ->
    {Nat.mul(d2, Nat.mul(Nat.mul(d1, n), y)) == Nat.mul(d1, Nat.mul(Nat.mul(d2, n), y)) : Nat}:
  Equal.trans(Nat, Nat.mul(d2, Nat.mul(Nat.mul(d1, n), y)), Nat.mul(d2, Nat.mul(d1, Nat.mul(n, y))),
    Nat.mul(d1, Nat.mul(Nat.mul(d2, n), y)),
    Equal.cong(Nat, Nat, k => Nat.mul(d2, k), Nat.mul(Nat.mul(d1, n), y), Nat.mul(d1, Nat.mul(n, y)),
      A.mul_assoc(d1, n, y)),
    Equal.trans(Nat, Nat.mul(d2, Nat.mul(d1, Nat.mul(n, y))), Nat.mul(d1, Nat.mul(d2, Nat.mul(n, y))),
      Nat.mul(d1, Nat.mul(Nat.mul(d2, n), y)),
      R.mul_left(d2, d1, Nat.mul(n, y)),
      Equal.cong(Nat, Nat, k => Nat.mul(d1, k), Nat.mul(d2, Nat.mul(n, y)), Nat.mul(Nat.mul(d2, n), y),
        Equal.sym(Nat, Nat.mul(Nat.mul(d2, n), y), Nat.mul(d2, Nat.mul(n, y)), A.mul_assoc(d2, n, y)))))

def shuffle(+x: Nat, +y: Nat, +z: Nat) -> {Nat.add(Nat.add(x, y), z) == Nat.add(x, Nat.add(z, y)) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.add(x, y), z), Nat.add(x, Nat.add(y, z)), Nat.add(x, Nat.add(z, y)),
    A.add_assoc(x, y, z), Equal.cong(Nat, Nat, k => Nat.add(x, k), Nat.add(y, z), Nat.add(z, y), A.add_comm(y, z)))

# At one horizon t: wanted a/d1 per tick met by n copies (h1), supply b/d2
# per tick for n copies respected (h2), and what is made at most what is
# used (h3). Then a d2 t <= b d1 t + (d2 c1 + d1 c2).
def outpaces(+a: Nat, +d1: Nat, +b: Nat, +d2: Nat, +n: Nat, +x: Nat, +y: Nat, +c1: Nat, +c2: Nat, +t: Nat,
  h1: R.NatLe(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(d1, n), x), c1)),
  h2: R.NatLe(Nat.mul(Nat.mul(d2, n), y), Nat.add(Nat.mul(b, t), c2)),
  +h3: R.NatLe(x, y)) ->
    R.NatLe(Nat.mul(Nat.mul(a, d2), t), Nat.add(Nat.mul(Nat.mul(b, d1), t), Nat.add(Nat.mul(d2, c1), Nat.mul(d1, c2)))):
  +p = {Nat.mul(Nat.mul(d1, n), x) : Nat}
  +q = {Nat.mul(Nat.mul(d2, n), y) : Nat}
  +s1 = {R.le_cast(Nat.mul(d2, Nat.mul(a, t)), Nat.mul(d2, Nat.mul(a, t)), Nat.mul(d2, Nat.add(p, c1)),
      Nat.add(Nat.mul(d2, p), Nat.mul(d2, c1)), {==}, A.mul_add(d2, p, c1),
      A.mul_le_mul_l(d2, Nat.mul(a, t), Nat.add(p, c1), h1)) :
    R.NatLe(Nat.mul(d2, Nat.mul(a, t)), Nat.add(Nat.mul(d2, p), Nat.mul(d2, c1)))}
  +s2 = {R.le_cast(Nat.mul(d2, p), Nat.mul(d2, p), Nat.mul(d2, Nat.mul(Nat.mul(d1, n), y)), Nat.mul(d1, q),
      {==}, swap(d2, d1, n, y),
      A.mul_le_mul_l(d2, p, Nat.mul(Nat.mul(d1, n), y), A.mul_le_mul_l(Nat.mul(d1, n), x, y, h3))) :
    R.NatLe(Nat.mul(d2, p), Nat.mul(d1, q))}
  +s3 = {R.le_cast(Nat.mul(d1, q), Nat.mul(d1, q), Nat.mul(d1, Nat.add(Nat.mul(b, t), c2)),
      Nat.add(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2)), {==}, A.mul_add(d1, Nat.mul(b, t), c2),
      A.mul_le_mul_l(d1, q, Nat.add(Nat.mul(b, t), c2), h2)) :
    R.NatLe(Nat.mul(d1, q), Nat.add(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2)))}
  R.le_cast(Nat.mul(d2, Nat.mul(a, t)), Nat.mul(Nat.mul(a, d2), t),
    Nat.add(Nat.add(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2)), Nat.mul(d2, c1)),
    Nat.add(Nat.mul(Nat.mul(b, d1), t), Nat.add(Nat.mul(d2, c1), Nat.mul(d1, c2))),
    turn(d2, a, t),
    (%turn(d1, b, t) :
      {Nat.add(Nat.add(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2)), Nat.mul(d2, c1)) ==
        Nat.add(_, Nat.add(Nat.mul(d2, c1), Nat.mul(d1, c2))) : Nat}
     shuffle(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2), Nat.mul(d2, c1))),
    A.le_trans(Nat.mul(d2, Nat.mul(a, t)), Nat.add(Nat.mul(d2, p), Nat.mul(d2, c1)),
      Nat.add(Nat.add(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2)), Nat.mul(d2, c1)), s1,
      A.add_le_add_r(Nat.mul(d2, p), Nat.add(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2)), Nat.mul(d2, c1),
        A.le_trans(Nat.mul(d2, p), Nat.mul(d1, q), Nat.add(Nat.mul(d1, Nat.mul(b, t)), Nat.mul(d1, c2)), s2, s3))))

# u t <= v t + k with t > k forces u <= v.
def overshoot(+u: Nat, +v: Nat, +k: Nat, +t: Nat, y: {Nat.is_lt(v, u) == True{} : Bool},
  big: R.NatLe(1n+k, t), h: R.NatLe(Nat.mul(u, t), Nat.add(Nat.mul(v, t), k))) -> Empty:
  +vt = {Nat.mul(v, t) : Nat}
  +m2 = {A.le_trans(Nat.add(t, vt), Nat.mul(u, t), Nat.add(vt, k),
      A.mul_le_mul_r(1n+v, u, t, A.succ_le_of_lt(v, u, y)), h) : R.NatLe(Nat.add(t, vt), Nat.add(vt, k))}
  +m4 = {R.le_add_cancel(vt, t, k,
      R.le_cast(Nat.add(t, vt), Nat.add(vt, t), Nat.add(vt, k), Nat.add(vt, k), A.add_comm(t, vt), {==}, m2)) :
    R.NatLe(t, k)}
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(k, k), True{},
    Equal.sym(Bool, Nat.is_lt(k, k), False{}, A.lt_irrefl(k)),
    A.lt_of_succ_le(k, k, A.le_trans(1n+k, t, k, big, m4))))

def slope_go(+u: Nat, +v: Nat, +k: Nat, +t: Nat,
  o: R.NatLe(u, v) | {Nat.is_lt(v, u) == True{} : Bool}, big: R.NatLe(1n+k, t),
  h: R.NatLe(Nat.mul(u, t), Nat.add(Nat.mul(v, t), k))) -> R.NatLe(u, v):
  match o:
    case Inl{x}:
      x
    case Inr{y}:
      Empty.absurd(R.NatLe(u, v), overshoot(u, v, k, t, y, big, h))

def slope(+u: Nat, +v: Nat, +k: Nat, +t: Nat, big: R.NatLe(1n+k, t),
  h: R.NatLe(Nat.mul(u, t), Nat.add(Nat.mul(v, t), k))) -> R.NatLe(u, v):
  slope_go(u, v, k, t, A.le_or_gt(u, v), big, h)

# 60 x / 60 y compares as x / y.
def sixty(+a: Nat, +q: Nat) -> {Nat.mul(a, Nat.mul(60n, q)) == Nat.mul(Nat.mul(a, q), 60n) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(60n, q)), Nat.mul(60n, Nat.mul(a, q)), Nat.mul(Nat.mul(a, q), 60n),
    R.mul_left(a, 60n, q), A.mul_comm(60n, Nat.mul(a, q)))

def per_tick_back(w: R.Rate, c: R.Rate, le: R.Le(R.per_tick(w), R.per_tick(c))) -> R.Le(w, c):
  match w c:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      R.le_mul_cancel(Nat.mul(a, 1n+q), Nat.mul(b, 1n+p), 59n,
        R.le_cast(Nat.mul(a, Nat.mul(60n, 1n+q)), Nat.mul(Nat.mul(a, 1n+q), 60n),
          Nat.mul(b, Nat.mul(60n, 1n+p)), Nat.mul(Nat.mul(b, 1n+p), 60n), sixty(a, 1n+q), sixty(b, 1n+p), le))

# ---- What no blueprint can do ----

# Both inequalities, in Rate's exact order: wanted <= coal, 2 wanted <= sand.
def Fits(q: R.Request) -> Type:
  match q:
    case R.Request{+w, c, s}:
      R.Le(w, c) & R.Le(R.scale(2n, w), s)

def doubled(+a: Nat, +d: Nat, +x: Nat, +c1: Nat, +t: Nat, h: R.NatLe(Nat.mul(a, t), Nat.add(Nat.mul(d, x), c1))) ->
    R.NatLe(Nat.mul(Nat.mul(2n, a), t), Nat.add(Nat.mul(d, Nat.mul(2n, x)), Nat.mul(2n, c1))):
  R.le_cast(Nat.mul(2n, Nat.mul(a, t)), Nat.mul(Nat.mul(2n, a), t),
    Nat.mul(2n, Nat.add(Nat.mul(d, x), c1)), Nat.add(Nat.mul(d, Nat.mul(2n, x)), Nat.mul(2n, c1)),
    Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), t), Nat.mul(2n, Nat.mul(a, t)), A.mul_assoc(2n, a, t)),
    Equal.trans(Nat, Nat.mul(2n, Nat.add(Nat.mul(d, x), c1)), Nat.add(Nat.mul(2n, Nat.mul(d, x)), Nat.mul(2n, c1)),
      Nat.add(Nat.mul(d, Nat.mul(2n, x)), Nat.mul(2n, c1)),
      A.mul_add(2n, Nat.mul(d, x), c1),
      Equal.cong(Nat, Nat, z => Nat.add(z, Nat.mul(2n, c1)), Nat.mul(2n, Nat.mul(d, x)), Nat.mul(d, Nat.mul(2n, x)),
        R.mul_left(2n, d, x))),
    A.mul_le_mul_l(2n, Nat.mul(a, t), Nat.add(Nat.mul(d, x), c1), h))

def rates_at(+a: Nat, +p: Nat, +b: Nat, +q: Nat, +d: Nat, +r: Nat, +n: Nat, +j: M.Job,
  del: C.sustained(~M.Live, ~M.step, ~M.silicon, a, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), n), M.init(j)),
  dc: C.bounded(~M.Live, ~M.step, ~M.coal, b, Nat.mul(1n+Nat.add(q, Nat.mul(59n, 1n+q)), n), M.init(j)),
  ds: C.bounded(~M.Live, ~M.step, ~M.sand, d, Nat.mul(1n+Nat.add(r, Nat.mul(59n, 1n+r)), n), M.init(j))) ->
    Fits(R.Request{R.Rate{a, p}, R.Rate{b, q}, R.Rate{d, r}}):
  (+c1, all1) = del
  (+c2, all2) = dc
  (+c3, all3) = ds
  +e1 = {Nat.add(p, Nat.mul(59n, 1n+p)) : Nat}
  +e2 = {Nat.add(q, Nat.mul(59n, 1n+q)) : Nat}
  +e3 = {Nat.add(r, Nat.mul(59n, 1n+r)) : Nat}
  +kc = {Nat.add(Nat.mul(1n+e2, c1), Nat.mul(1n+e1, c2)) : Nat}
  +ks = {Nat.add(Nat.mul(1n+e3, Nat.mul(2n, c1)), Nat.mul(1n+e1, c3)) : Nat}
  +t = {1n+Nat.add(kc, ks) : Nat}
  +si = {C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(j)) : Nat}
  +co = {C.made(~M.Live, ~M.step, ~M.coal, t, M.init(j)) : Nat}
  +sa = {C.made(~M.Live, ~M.step, ~M.sand, t, M.init(j)) : Nat}
  +h1 = {A.le_of_covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(1n+e1, n), si), c1), all1(t)) :
    R.NatLe(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(1n+e1, n), si), c1))}
  (per_tick_back(R.Rate{a, p}, R.Rate{b, q},
     slope(Nat.mul(a, 1n+e2), Nat.mul(b, 1n+e1), kc, t, A.le_add_r(kc, ks),
       outpaces(a, 1n+e1, b, 1n+e2, n, si, co, c1, c2, t, h1,
         A.le_of_covers(Nat.mul(Nat.mul(1n+e2, n), co), Nat.add(Nat.mul(b, t), c2), all2(t)),
         silicon_le_coal(j, t)))),
   per_tick_back(R.Rate{Nat.mul(2n, a), p}, R.Rate{d, r},
     slope(Nat.mul(Nat.mul(2n, a), 1n+e3), Nat.mul(d, 1n+e1), ks, t, A.le_add_l(kc, ks),
       outpaces(Nat.mul(2n, a), 1n+e1, d, 1n+e3, n, Nat.mul(2n, si), sa, Nat.mul(2n, c1), c3, t,
         doubled(a, Nat.mul(1n+e1, n), si, c1, t, h1),
         A.le_of_covers(Nat.mul(Nat.mul(1n+e3, n), sa), Nat.add(Nat.mul(d, t), c3), all3(t)),
         silicon_le_sand(j, t)))))

def rates(w: R.Rate, c: R.Rate, s: R.Rate, +l: Game.Layout, +n: Nat, ok: Runs.runs(R.Request{w, c, s}, l, n)) ->
    Fits(R.Request{w, c, s}):
  match w c s:
    case R.Rate{+a, +p} R.Rate{+b, +q} R.Rate{+d, +r}:
      (del, rest) = ok
      (dc, ds) = rest
      +j = {Runs.job(R.Request{R.Rate{a, p}, R.Rate{b, q}, R.Rate{d, r}}, l, n) : M.Job}
      rates_at(a, p, b, q, d, r, n, j,
        Service.one_delivers(~M.Live, ~M.step, ~M.silicon, R.per_tick(R.Rate{a, p}), M.init(j), n, del),
        Service.one_draws(~M.Live, ~M.step, ~M.coal, R.per_tick(R.Rate{b, q}), M.init(j), n, dc),
        Service.one_draws(~M.Live, ~M.step, ~M.sand, R.per_tick(R.Rate{d, r}), M.init(j), n, ds))

# Whatever the layout and the number of copies: if n copies serve q, the
# wanted rate is at most the coal rate and twice it at most the sand rate.
# (n = 0 is allowed: then serving forces a wanted rate of 0.)
law within_supply:
  for +q: R.Request
  for +l: Game.Layout
  for +n: Nat
  for ok: Runs.runs(q, l, n)
  Fits(q)

def within_supply(q, l, n, ok):
  match q:
    case R.Request{w, c, s}:
      rates(w, c, s, l, n, ok)

# coal < wanted, or sand < 2 wanted, in Rate's order.
def Short(q: R.Request) -> Type:
  match q:
    case R.Request{+w, c, s}:
      {R.is_le(w, c) == False{} : Bool} | {R.is_le(R.scale(2n, w), s) == False{} : Bool}

# No layout, with any number of copies, serves q.
def Refuted(+q: R.Request) -> Type:
  @l:Game.Layout -> @n:Nat -> Runs.runs(q, l, n) -> Empty

def clash(q: R.Request, short: Short(q), fits: Fits(q)) -> Empty:
  match q:
    case R.Request{+w, +c, +s}:
      match short:
        case Inl{e}:
          (lec, les) = fits
          A.false_true(Equal.trans(Bool, False{}, R.is_le(w, c), True{},
            Equal.sym(Bool, R.is_le(w, c), False{}, e), lec))
        case Inr{e}:
          (lec, les) = fits
          A.false_true(Equal.trans(Bool, False{}, R.is_le(R.scale(2n, w), s), True{},
            Equal.sym(Bool, R.is_le(R.scale(2n, w), s), False{}, e), les))

law starved:
  for +q: R.Request
  for short: Short(q)
  Refuted(q)

def starved(q, short):
  +l => +n => ok => clash(q, short, within_supply(q, l, n, ok))

def pick(b1: Bool, b2: Bool, +w: R.Rate, +c: R.Rate, +s: R.Rate, e1: {R.is_le(w, c) == b1 : Bool},
  e2: {R.is_le(R.scale(2n, w), s) == b2 : Bool}) -> Fits(R.Request{w, c, s}) | Refuted(R.Request{w, c, s}):
  match b1 b2:
    case True{} True{}:
      Inl{(e1, e2)}
    case False{} _:
      Inr{starved(R.Request{w, c, s}, Inl{e1})}
    case True{} False{}:
      Inr{starved(R.Request{w, c, s}, Inr{e2})}

# The runtime decision: evidence of both inequalities, or a refutation for
# every layout and every number of copies.
def possible(+q: R.Request) -> Fits(q) | Refuted(q):
  match q:
    case R.Request{+w, +c, +s}:
      pick(R.is_le(w, c), R.is_le(R.scale(2n, w), s), w, c, s, {==}, {==})
