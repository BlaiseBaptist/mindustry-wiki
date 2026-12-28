import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Ports.bend as P

# Independent parts of a print.
#
# Machine.tick has exactly two feeds. Here the feeds are a list of ports, each
# filling one belt with one item at its own rate per tick, in list order, with
# Machine.fill. Everything else is Machine's own code: the same update loop
# (Machine.run), the same parts and cells.
#
# A group is a mask over the cell indices. It is closed when no part of the
# group can hand an item to, or read, a cell outside it. A group runs alone
# when the update order and the ports keep only its entries; the other cells
# are still there but never updated.
#
# The shared order is the catch. When a belt falls asleep, Machine moves the
# LAST entry of the remaining order into its place, and that entry can belong
# to another group: the other group then updates that entry earlier than it
# would alone. See tests/model/compose.bend for a machine whose counters differ
# for that reason. What is proved here is exact for the order: the parts of
# the whole stay those of the groups run alone as long as every such swap is
# harmless, which `fair` tests on each tick.

# ---- Fills ----

def level_of(f: M.Fill) -> Nat:
  match f:
    case M.Fill{l, c, w}:
      l

def count_of(f: M.Fill) -> Nat:
  match f:
    case M.Fill{l, c, w}:
      c

def work_of(f: M.Fill) -> M.Work:
  match f:
    case M.Fill{l, c, w}:
      w

# ---- Groups ----

# A group is a mask g and a side p: index i is in it when bit i of g is p.
# Missing bits are False. The two sides of one mask split every index.
def bit(o: Maybe<&2, Bool>) -> Bool:
  match o:
    case Some{b}:
      b
    case None{}:
      False{}

def side(+g: +List<Bool>, i: Nat) -> Bool:
  bit(List.get(&2, Bool, g, i))

def has(+g: +List<Bool>, p: Bool, i: Nat) -> Bool:
  M.same_bool(side(g, i), p)

def keep.put(b: Bool, i: Nat, rest: +List<Nat>) -> +List<Nat>:
  match b:
    case True{}:
      i <> rest
    case False{}:
      rest

# The entries of the group, in their order.
def keep(+g: +List<Bool>, +p: Bool, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+i, t}:
      keep.put(has(g, p, i), i, keep(g, p, t))

# ---- Closed groups ----

def closed_exit(+g: +List<Bool>, +p: Bool, e: M.Exit) -> Bool:
  match e:
    case M.Into{i, s}:
      has(g, p, i)
    case o:
      True{}

def closed_outs(+g: +List<Bool>, +p: Bool, es: +List<M.Exit>) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{e, t}:
      closed_exit(g, p, e) && closed_outs(g, p, t)

def closed_part(+g: +List<Bool>, +p: Bool, q: Maybe<&2, M.Part>) -> Bool:
  match q:
    case Some{M.Track{speed, e, aligned}}:
      closed_exit(g, p, e)
    case Some{M.Oven{on, gain, full, outs}}:
      closed_outs(g, p, outs)
    case o:
      True{}

# ---- Cells of one group laid over others ----

def first(+g: +List<Bool>) -> Bool:
  side(g, 0n)

def tail(g: +List<Bool>) -> +List<Bool>:
  match g:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

# Every part of the group hands items and looks only inside it. g0 is the
# mask the exits are checked against; g walks along the parts.
def closed_from(parts: +List<M.Part>, +g0: +List<Bool>, +g: +List<Bool>, +p: Bool) -> Bool:
  match parts:
    case Nil{}:
      True{}
    case Con{+q, t}:
      (Bool.not(has(g, p, 0n)) || closed_part(g0, p, Some{q})) && closed_from(t, g0, tail(g), p)

def closed(+g: +List<Bool>, +p: Bool, +parts: +List<M.Part>) -> Bool:
  closed_from(parts, g, g, p)

def front(b: +List<M.Cell>, x: M.Cell) -> M.Cell:
  match b:
    case Nil{}:
      x
    case Con{y, t}:
      y

def rest(b: +List<M.Cell>) -> +List<M.Cell>:
  match b:
    case Nil{}:
      Nil{}
    case Con{y, t}:
      t

def choose(b: Bool, x: M.Cell, y: M.Cell) -> M.Cell:
  match b:
    case True{}:
      x
    case False{}:
      y

# The cells of a where the group is, the cells of b elsewhere; as long as a.
def over(a: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +b: +List<M.Cell>) -> +List<M.Cell>:
  match a:
    case Nil{}:
      Nil{}
    case Con{+x, t}:
      choose(M.same_bool(first(g), p), x, front(b, x)) <> over(t, tail(g), p, rest(b))

def cells_of(w: M.Work) -> +List<M.Cell>:
  match w:
    case M.Work{c, d, t, s, wr, l}:
      c

def done_of(w: M.Work) -> +List<Nat>:
  match w:
    case M.Work{c, d, t, s, wr, l}:
      d

def todo_of(w: M.Work) -> +List<Nat>:
  match w:
    case M.Work{c, d, t, s, wr, l}:
      t

def sold_of(w: M.Work) -> Nat:
  match w:
    case M.Work{c, d, t, s, wr, l}:
      s

def wrong_of(w: M.Work) -> Bool:
  match w:
    case M.Work{c, d, t, s, wr, l}:
      wr

def lost_of(w: M.Work) -> Bool:
  match w:
    case M.Work{c, d, t, s, wr, l}:
      l

# What the group did to x, applied on top of w: x's cells where the group is,
# x's woken entries of the group after w's, the counts added.
def lift(+g: +List<Bool>, +p: Bool, w: M.Work, x: M.Work) -> M.Work:
  match w x:
    case M.Work{c, d, t, s, wr, l} M.Work{xc, xd, xt, xs, xwr, xl}:
      M.Work{over(xc, g, p, c), d, List.append(&2, Nat, t, keep(g, p, xt)), Nat.add(s, xs), wr || xwr, l || xl}

def liftO(+g: +List<Bool>, +p: Bool, w: M.Work, o: Maybe<&2, M.Work>) -> Maybe<&2, M.Work>:
  match o:
    case None{}:
      None{}
    case Some{x}:
      Some{lift(g, p, w, x)}

def liftV(+g: +List<Bool>, +p: Bool, w: M.Work, r: M.Moved) -> M.Moved:
  match r:
    case M.Moved{c, x}:
      M.Moved{c, lift(g, p, w, x)}

def liftS(+g: +List<Bool>, +p: Bool, w: M.Work, o: Maybe<&2, M.Sent>) -> Maybe<&2, M.Sent>:
  match o:
    case None{}:
      None{}
    case Some{M.Sent{k, x}}:
      Some{M.Sent{k, lift(g, p, w, x)}}

def liftF(+g: +List<Bool>, +p: Bool, w: M.Work, f: M.Fill) -> M.Fill:
  match f:
    case M.Fill{l, c, x}:
      M.Fill{l, c, lift(g, p, w, x)}

# ---- Lemmas on masks and lists ----

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def true_not_false(e: {True{} == False{} : Bool}) -> Empty:
  A.true_false(e)

def has_tail(+g: +List<Bool>, +p: Bool, +q: Nat) -> {has(g, p, 1n+q) == has(tail(g), p, q) : Bool}:
  match g:
    case Nil{}:
      {==}
    case Con{h, t}:
      {==}

def get_over(a: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +b: +List<M.Cell>, +i: Nat, h: Yes(has(g, p, i))) ->
    {List.get(&2, M.Cell, over(a, g, p, b), i) == List.get(&2, M.Cell, a, i) : Maybe<&2, M.Cell>}:
  match a i:
    case Nil{} _:
      {==}
    case Con{+x, t} 0n:
      %Equal.sym(Bool, has(g, p, 0n), True{}, h) :
        {Some{choose(_, x, front(b, x))} == Some{x} : Maybe<&2, M.Cell>}
      {==}
    case Con{+x, t} 1n+q:
      get_over(t, tail(g), p, rest(b), q,
        (%has_tail(g, p, q) : {_ == True{} : Bool}; h))

def set_over(a: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +b: +List<M.Cell>, +i: Nat, +c: M.Cell,
  h: Yes(has(g, p, i))) ->
    {List.set(&2, M.Cell, over(a, g, p, b), i, c) == over(List.set(&2, M.Cell, a, i, c), g, p, b) : +List<M.Cell>}:
  match a i:
    case Nil{} _:
      {==}
    case Con{+x, t} 0n:
      %Equal.sym(Bool, has(g, p, 0n), True{}, h) :
        {c <> over(t, tail(g), p, rest(b)) == choose(_, c, front(b, c)) <> over(t, tail(g), p, rest(b)) : +List<M.Cell>}
      {==}
    case Con{+x, t} 1n+q:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, r => choose(M.same_bool(first(g), p), x, front(b, x)) <> r,
        List.set(&2, M.Cell, over(t, tail(g), p, rest(b)), q, c), over(List.set(&2, M.Cell, t, q, c), tail(g), p, rest(b)),
        set_over(t, tail(g), p, rest(b), q, c, (%has_tail(g, p, q) : {_ == True{} : Bool}; h)))

def choose_same(b: Bool, +x: M.Cell) -> {x == choose(b, x, x) : M.Cell}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def over_self(a: +List<M.Cell>, +g: +List<Bool>, +p: Bool) -> {over(a, g, p, a) == a : +List<M.Cell>}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, +t}:
      %choose_same(M.same_bool(first(g), p), x) : {_ <> over(t, tail(g), p, t) == x <> t : +List<M.Cell>}
      Equal.cong(+List<M.Cell>, +List<M.Cell>, r => x <> r, over(t, tail(g), p, t), t, over_self(t, tail(g), p))

def choose_twice(b: Bool, +x: M.Cell, -y: M.Cell, +z: M.Cell) ->
    {choose(b, x, z) == choose(b, choose(b, x, y), choose(b, x, z)) : M.Cell}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# Laying the same cells over two lists keeps them equal on the group.
def over_twice(y: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +w: +List<M.Cell>, +v: +List<M.Cell>) ->
    {over(over(y, g, p, w), g, p, over(y, g, p, v)) == over(y, g, p, v) : +List<M.Cell>}:
  match y:
    case Nil{}:
      {==}
    case Con{+x, +t}:
      %choose_twice(M.same_bool(first(g), p), x, front(w, x), front(v, x)) :
        {_ <> over(over(t, tail(g), p, rest(w)), tail(g), p, over(t, tail(g), p, rest(v))) ==
          choose(M.same_bool(first(g), p), x, front(v, x)) <> over(t, tail(g), p, rest(v)) : +List<M.Cell>}
      Equal.cong(+List<M.Cell>, +List<M.Cell>, r => choose(M.same_bool(first(g), p), x, front(v, x)) <> r,
        over(over(t, tail(g), p, rest(w)), tail(g), p, over(t, tail(g), p, rest(v))), over(t, tail(g), p, rest(v)),
        over_twice(t, tail(g), p, rest(w), rest(v)))

def choose_other(b: Bool, p: Bool, -y: M.Cell, +w: M.Cell, +v: M.Cell) ->
    {choose(M.same_bool(b, Bool.not(p)), w, v) ==
      choose(M.same_bool(b, Bool.not(p)), choose(M.same_bool(b, p), y, w), v) : M.Cell}:
  match b p:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def len(xs: +List<M.Cell>) -> Nat:
  List.length(&2, M.Cell, xs)

def succ_zero(-n: Nat, e: {1n+n == 0n : Nat}) -> Empty:
  A.succ_zero(n, e)

# What one group lays over a list leaves the other side's view alone, when
# the lists are equally long.
def over_other(y: +List<M.Cell>, +g: +List<Bool>, +p: Bool, w: +List<M.Cell>, v: +List<M.Cell>,
  e1: {len(y) == len(w) : Nat}, e2: {len(w) == len(v) : Nat}) ->
    {over(over(y, g, p, w), g, Bool.not(p), v) == over(w, g, Bool.not(p), v) : +List<M.Cell>}:
  match y w v:
    case Nil{} Nil{} v:
      {==}
    case Con{x, t} Nil{} v:
      Empty.absurd({over(over(x <> t, g, p, Nil{}), g, Bool.not(p), v) == over(Nil{}, g, Bool.not(p), v) : +List<M.Cell>},
        succ_zero(len(t), e1))
    case Nil{} Con{x, t} v:
      Empty.absurd({over(over(Nil{}, g, p, x <> t), g, Bool.not(p), v) == over(x <> t, g, Bool.not(p), v) : +List<M.Cell>},
        succ_zero(len(t), Equal.sym(Nat, 0n, 1n+len(t), e1)))
    case Con{x, t} Con{u, r} Nil{}:
      Empty.absurd({over(over(x <> t, g, p, u <> r), g, Bool.not(p), Nil{}) == over(u <> r, g, Bool.not(p), Nil{}) : +List<M.Cell>},
        succ_zero(len(r), e2))
    case Con{+x, +t} Con{+u, +r} Con{+z, +o}:
      %choose_other(first(g), p, x, u, z) :
        {_ <> over(over(t, tail(g), p, r), tail(g), Bool.not(p), o) ==
          choose(M.same_bool(first(g), Bool.not(p)), u, z) <> over(r, tail(g), Bool.not(p), o) : +List<M.Cell>}
      Equal.cong(+List<M.Cell>, +List<M.Cell>, k => choose(M.same_bool(first(g), Bool.not(p)), u, z) <> k,
        over(over(t, tail(g), p, r), tail(g), Bool.not(p), o), over(r, tail(g), Bool.not(p), o),
        over_other(t, tail(g), p, r, o, A.succ_inj(len(t), len(r), e1), A.succ_inj(len(r), len(o), e2)))

def len_over(a: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +b: +List<M.Cell>) -> {len(over(a, g, p, b)) == len(a) : Nat}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, t}:
      A.succ_cong(len(over(t, tail(g), p, rest(b))), len(t), len_over(t, tail(g), p, rest(b)))

def len_set(a: +List<M.Cell>, +i: Nat, +c: M.Cell) -> {len(List.set(&2, M.Cell, a, i, c)) == len(a) : Nat}:
  match a i:
    case Nil{} _:
      {==}
    case Con{x, t} 0n:
      {==}
    case Con{x, t} 1n+q:
      A.succ_cong(len(List.set(&2, M.Cell, t, q, c)), len(t), len_set(t, q, c))

def app(xs: +List<Nat>, ys: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, xs, ys)

def app_nil(xs: +List<Nat>) -> {app(xs, Nil{}) == xs : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.cong(+List<Nat>, +List<Nat>, r => h <> r, app(t, Nil{}), t, app_nil(t))

def app_assoc(xs: +List<Nat>, +ys: +List<Nat>, +zs: +List<Nat>) ->
    {app(app(xs, ys), zs) == app(xs, app(ys, zs)) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.cong(+List<Nat>, +List<Nat>, r => h <> r, app(app(t, ys), zs), app(t, app(ys, zs)), app_assoc(t, ys, zs))

def put_app(b: Bool, +i: Nat, +xs: +List<Nat>, +ys: +List<Nat>) ->
    {keep.put(b, i, app(xs, ys)) == app(keep.put(b, i, xs), ys) : +List<Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def keep_app(xs: +List<Nat>, +g: +List<Bool>, +p: Bool, +ys: +List<Nat>) ->
    {keep(g, p, app(xs, ys)) == app(keep(g, p, xs), keep(g, p, ys)) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +t}:
      %Equal.sym(+List<Nat>, keep(g, p, app(t, ys)), app(keep(g, p, t), keep(g, p, ys)), keep_app(t, g, p, ys)) :
        {keep.put(has(g, p, i), i, _) == app(keep.put(has(g, p, i), i, keep(g, p, t)), keep(g, p, ys)) : +List<Nat>}
      put_app(has(g, p, i), i, keep(g, p, t), keep(g, p, ys))

def kk(b: Bool, +g: +List<Bool>, +p: Bool, +i: Nat, +k: +List<Nat>, e: {has(g, p, i) == b : Bool},
  ih: {keep(g, p, k) == k : +List<Nat>}) -> {keep(g, p, keep.put(b, i, k)) == keep.put(b, i, k) : +List<Nat>}:
  match b:
    case True{}:
      %Equal.sym(Bool, has(g, p, i), True{}, e) : {keep.put(_, i, keep(g, p, k)) == i <> k : +List<Nat>}
      Equal.cong(+List<Nat>, +List<Nat>, r => i <> r, keep(g, p, k), k, ih)
    case False{}:
      ih

def keep_keep(xs: +List<Nat>, +g: +List<Bool>, +p: Bool) -> {keep(g, p, keep(g, p, xs)) == keep(g, p, xs) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +t}:
      kk(has(g, p, i), g, p, i, keep(g, p, t), {==}, keep_keep(t, g, p))

def flip(b: Bool, p: Bool) -> {Bool.not(M.same_bool(b, p)) == M.same_bool(b, Bool.not(p)) : Bool}:
  match b p:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def has_flip(+g: +List<Bool>, +p: Bool, +i: Nat) -> {Bool.not(has(g, p, i)) == has(g, Bool.not(p), i) : Bool}:
  flip(side(g, i), p)

def ko(b: Bool, +g: +List<Bool>, +p: Bool, +i: Nat, +k: +List<Nat>, e: {has(g, p, i) == b : Bool},
  ih: {keep(g, Bool.not(p), k) == Nil{} : +List<Nat>}) ->
    {keep(g, Bool.not(p), keep.put(b, i, k)) == Nil{} : +List<Nat>}:
  match b:
    case True{}:
      %has_flip(g, p, i) : {keep.put(_, i, keep(g, Bool.not(p), k)) == Nil{} : +List<Nat>}
      %Equal.sym(Bool, has(g, p, i), True{}, e) :
        {keep.put(Bool.not(_), i, keep(g, Bool.not(p), k)) == Nil{} : +List<Nat>}
      ih
    case False{}:
      ih

def keep_other(xs: +List<Nat>, +g: +List<Bool>, +p: Bool) -> {keep(g, Bool.not(p), keep(g, p, xs)) == Nil{} : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +t}:
      ko(has(g, p, i), g, p, i, keep(g, p, t), {==}, keep_other(t, g, p))

# An entry of the group is kept; one of the group is dropped by the other side.
def keep_in(+g: +List<Bool>, +p: Bool, +i: Nat, +t: +List<Nat>, h: Yes(has(g, p, i))) ->
    {keep(g, p, i <> t) == i <> keep(g, p, t) : +List<Nat>}:
  %Equal.sym(Bool, has(g, p, i), True{}, h) : {keep.put(_, i, keep(g, p, t)) == i <> keep(g, p, t) : +List<Nat>}
  {==}

def keep_out(+g: +List<Bool>, +p: Bool, +i: Nat, +t: +List<Nat>, h: Yes(has(g, p, i))) ->
    {keep(g, Bool.not(p), i <> t) == keep(g, Bool.not(p), t) : +List<Nat>}:
  %has_flip(g, p, i) : {keep.put(_, i, keep(g, Bool.not(p), t)) == keep(g, Bool.not(p), t) : +List<Nat>}
  %Equal.sym(Bool, has(g, p, i), True{}, h) :
    {keep.put(Bool.not(_), i, keep(g, Bool.not(p), t)) == keep(g, Bool.not(p), t) : +List<Nat>}
  {==}

def wake_keep(woke: Bool, +g: +List<Bool>, +p: Bool, +i: Nat, +t: +List<Nat>, +x: +List<Nat>, h: Yes(has(g, p, i))) ->
    {M.wake(woke, i, app(t, keep(g, p, x))) == app(t, keep(g, p, M.wake(woke, i, x))) : +List<Nat>}:
  match woke:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(+List<Nat>, keep(g, p, app(x, [i])), app(keep(g, p, x), keep(g, p, [i])), keep_app(x, g, p, [i])) :
        {app(app(t, keep(g, p, x)), [i]) == app(t, _) : +List<Nat>}
      %Equal.sym(+List<Nat>, keep(g, p, [i]), [i], keep_in(g, p, i, Nil{}, h)) :
        {app(app(t, keep(g, p, x)), [i]) == app(t, app(keep(g, p, x), _)) : +List<Nat>}
      app_assoc(t, keep(g, p, x), [i])

# ---- Each update is the group's own work, laid over the rest ----
#
# Every lemma below says: running a step on lift(w, x) is lifting what the
# step does to x. The step reads and writes only cells of the group (the
# closure hypotheses), and the rest of the work is passed along.

def or_true(b: Bool) -> {b || True{} == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def ship_lift(item: M.Item, +g: +List<Bool>, +p: Bool, w: M.Work, x: M.Work) ->
    {lift(g, p, w, M.ship(item, x)) == M.ship(item, lift(g, p, w, x)) : M.Work}:
  match item w x:
    case M.Silicon{} M.Work{c, d, t, +s, wr, l} M.Work{xc, xd, xt, +xs, xwr, xl}:
      %A.add_succ(s, xs) :
        {lift(g, p, M.Work{c, d, t, s, wr, l}, M.Work{xc, xd, xt, 1n+xs, xwr, xl}) ==
          M.Work{over(xc, g, p, c), d, app(t, keep(g, p, xt)), _, wr || xwr, l || xl} : M.Work}
      {==}
    case M.Coal{} M.Work{c, d, t, s, +wr, l} M.Work{xc, xd, xt, xs, xwr, xl}:
      %or_true(wr) :
        {lift(g, p, M.Work{c, d, t, s, wr, l}, M.Work{xc, xd, xt, xs, True{}, xl}) ==
          M.Work{over(xc, g, p, c), d, app(t, keep(g, p, xt)), Nat.add(s, xs), _, l || xl} : M.Work}
      {==}
    case M.Sand{} M.Work{c, d, t, s, +wr, l} M.Work{xc, xd, xt, xs, xwr, xl}:
      %or_true(wr) :
        {lift(g, p, M.Work{c, d, t, s, wr, l}, M.Work{xc, xd, xt, xs, True{}, xl}) ==
          M.Work{over(xc, g, p, c), d, app(t, keep(g, p, xt)), Nat.add(s, xs), _, l || xl} : M.Work}
      {==}

def stored_lift(got: Maybe<&2, M.Cell>, +woke: Bool, +i: Nat, +g: +List<Bool>, +p: Bool, w: M.Work, x: M.Work,
  +h: Yes(has(g, p, i))) ->
    {liftO(g, p, w, M.stored(got, woke, i, x)) == M.stored(got, woke, i, lift(g, p, w, x)) : Maybe<&2, M.Work>}:
  match got:
    case None{}:
      {==}
    case Some{+k}:
      match w x:
        case M.Work{+c, d, +t, s, wr, l} M.Work{+xc, xd, +xt, xs, xwr, xl}:
          %set_over(xc, g, p, c, i, k, h) :
            {Some{M.Work{_, d, app(t, keep(g, p, M.wake(woke, i, xt))), Nat.add(s, xs), wr || xwr, l || xl}} ==
              M.stored(Some{k}, woke, i, lift(g, p, M.Work{c, d, t, s, wr, l}, M.Work{xc, xd, xt, xs, xwr, xl})) :
              Maybe<&2, M.Work>}
          %wake_keep(woke, g, p, i, t, xt, h) :
            {Some{M.Work{List.set(&2, M.Cell, over(xc, g, p, c), i, k), d, _, Nat.add(s, xs), wr || xwr, l || xl}} ==
              M.stored(Some{k}, woke, i, lift(g, p, M.Work{c, d, t, s, wr, l}, M.Work{xc, xd, xt, xs, xwr, xl})) :
              Maybe<&2, M.Work>}
          {==}

def hand_lift(target: Maybe<&2, M.Cell>, +i: Nat, +side: Bool, +item: M.Item, +g: +List<Bool>, +p: Bool, w: M.Work,
  x: M.Work, h: Yes(has(g, p, i))) ->
    {liftO(g, p, w, M.hand(target, i, side, item, x)) == M.hand(target, i, side, item, lift(g, p, w, x)) :
      Maybe<&2, M.Work>}:
  match target:
    case None{}:
      {==}
    case Some{+c}:
      stored_lift(M.receive(c, side, item), M.asleep(c), i, g, p, w, x, h)

def offer_lift(exit: M.Exit, +item: M.Item, +g: +List<Bool>, +p: Bool, w: M.Work, x: M.Work,
  +ok: Yes(closed_exit(g, p, exit))) ->
    {liftO(g, p, w, M.offer(exit, item, x)) == M.offer(exit, item, lift(g, p, w, x)) : Maybe<&2, M.Work>}:
  match exit:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      Equal.cong(M.Work, Maybe<&2, M.Work>, v => Some{v}, lift(g, p, w, M.ship(item, x)),
        M.ship(item, lift(g, p, w, x)), ship_lift(item, g, p, w, x))
    case M.Into{+i, +side}:
      match w x:
        case M.Work{+c, +d, +t, +s, +wr, +l} M.Work{+xc, +xd, +xt, +xs, +xwr, +xl}:
          %get_over(xc, g, p, c, i, ok) :
            {liftO(g, p, M.Work{c, d, t, s, wr, l}, M.hand(_, i, side, item, M.Work{xc, xd, xt, xs, xwr, xl})) ==
              M.offer(M.Into{i, side}, item, lift(g, p, M.Work{c, d, t, s, wr, l}, M.Work{xc, xd, xt, xs, xwr, xl})) :
              Maybe<&2, M.Work>}
          hand_lift(List.get(&2, M.Cell, over(xc, g, p, c), i), i, side, item, g, p, M.Work{c, d, t, s, wr, l},
            M.Work{xc, xd, xt, xs, xwr, xl}, ok)

def exits_lift(end: Bool, exit: M.Exit, +item: M.Item, +g: +List<Bool>, +p: Bool, w: M.Work, x: M.Work,
  +ok: Yes(closed_exit(g, p, exit))) ->
    {liftO(g, p, w, M.exits(end, exit, item, x)) == M.exits(end, exit, item, lift(g, p, w, x)) : Maybe<&2, M.Work>}:
  match end:
    case True{}:
      offer_lift(exit, item, g, p, w, x, ok)
    case False{}:
      {==}

def one_go_lift(left: Maybe<&2, M.Work>, +a: M.Item, +pos: U32, +g: +List<Bool>, +p: Bool, +w: M.Work, x: M.Work) ->
    {liftV(g, p, w, M.one.go(left, a, pos, x)) == M.one.go(liftO(g, p, w, left), a, pos, lift(g, p, w, x)) : M.Moved}:
  match left:
    case Some{v}:
      {==}
    case None{}:
      {==}

def move1_lift(+a: M.Item, +pos: U32, +exit: M.Exit, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work,
  +ok: Yes(closed_exit(g, p, exit))) ->
    {liftV(g, p, w, M.move1(a, pos, exit, x)) == M.move1(a, pos, exit, lift(g, p, w, x)) : M.Moved}:
  %exits_lift(U32.is_le(M.one(), pos), exit, a, g, p, w, x, ok) :
    {liftV(g, p, w, M.move1(a, pos, exit, x)) == M.one.go(_, a, pos, lift(g, p, w, x)) : M.Moved}
  one_go_lift(M.leave(pos, exit, a, x), a, pos, g, p, w, x)

def two_go_lift(left: Maybe<&2, M.Work>, +a: M.Item, +pos: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32,
  +exit: M.Exit, +g: +List<Bool>, +p: Bool, +w: M.Work, x: M.Work, +ok: Yes(closed_exit(g, p, exit))) ->
    {liftV(g, p, w, M.two.go(left, a, pos, b, q, speed, limit, exit, x)) ==
      M.two.go(liftO(g, p, w, left), a, pos, b, q, speed, limit, exit, lift(g, p, w, x)) : M.Moved}:
  match left:
    case Some{+v}:
      move1_lift(b, M.lead(q, speed, limit), exit, g, p, w, v, ok)
    case None{}:
      {==}

def move2_lift(+a: M.Item, +pos: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit,
  +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work, +ok: Yes(closed_exit(g, p, exit))) ->
    {liftV(g, p, w, M.move2(a, pos, b, q, speed, limit, exit, x)) ==
      M.move2(a, pos, b, q, speed, limit, exit, lift(g, p, w, x)) : M.Moved}:
  %exits_lift(U32.is_le(M.one(), pos), exit, a, g, p, w, x, ok) :
    {liftV(g, p, w, M.move2(a, pos, b, q, speed, limit, exit, x)) ==
      M.two.go(_, a, pos, b, q, speed, limit, exit, lift(g, p, w, x)) : M.Moved}
  two_go_lift(M.leave(pos, exit, a, x), a, pos, b, q, speed, limit, exit, g, p, w, x, ok)

def three_go_lift(left: Maybe<&2, M.Work>, +a: M.Item, +pos: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32,
  +speed: U32, +limit: U32, +exit: M.Exit, +g: +List<Bool>, +p: Bool, +w: M.Work, x: M.Work,
  +ok: Yes(closed_exit(g, p, exit))) ->
    {liftV(g, p, w, M.three.go(left, a, pos, b, q, c, r, speed, limit, exit, x)) ==
      M.three.go(liftO(g, p, w, left), a, pos, b, q, c, r, speed, limit, exit, lift(g, p, w, x)) : M.Moved}:
  match left:
    case Some{+v}:
      move2_lift(b, M.lead(q, speed, limit), c, r, speed, limit, exit, g, p, w, v, ok)
    case None{}:
      {==}

def move3_lift(+a: M.Item, +pos: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32,
  +exit: M.Exit, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work, +ok: Yes(closed_exit(g, p, exit))) ->
    {liftV(g, p, w, M.move3(a, pos, b, q, c, r, speed, limit, exit, x)) ==
      M.move3(a, pos, b, q, c, r, speed, limit, exit, lift(g, p, w, x)) : M.Moved}:
  %exits_lift(U32.is_le(M.one(), pos), exit, a, g, p, w, x, ok) :
    {liftV(g, p, w, M.move3(a, pos, b, q, c, r, speed, limit, exit, x)) ==
      M.three.go(_, a, pos, b, q, c, r, speed, limit, exit, lift(g, p, w, x)) : M.Moved}
  three_go_lift(M.leave(pos, exit, a, x), a, pos, b, q, c, r, speed, limit, exit, g, p, w, x, ok)

def roll_lift(load: M.Load, +nap: Nat, +speed: U32, +exit: M.Exit, +limit: U32, +g: +List<Bool>, +p: Bool,
  +w: M.Work, +x: M.Work, +ok: Yes(closed_exit(g, p, exit))) ->
    {liftV(g, p, w, M.roll(load, nap, speed, exit, limit, x)) == M.roll(load, nap, speed, exit, limit, lift(g, p, w, x)) :
      M.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +pos}:
      move1_lift(a, M.lead(pos, speed, limit), exit, g, p, w, x, ok)
    case M.Two{+a, +pos, +b, +q}:
      move2_lift(a, M.lead(pos, speed, limit), b, q, speed, limit, exit, g, p, w, x, ok)
    case M.Three{+a, +pos, +b, +q, +c, +r}:
      move3_lift(a, M.lead(pos, speed, limit), b, q, c, r, speed, limit, exit, g, p, w, x, ok)

# ---- Smelters ----

def due_lift(now: Bool, +exit: M.Exit, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work,
  +ok: Yes(closed_exit(g, p, exit))) ->
    {liftO(g, p, w, M.due(now, exit, x)) == M.due(now, exit, lift(g, p, w, x)) : Maybe<&2, M.Work>}:
  match now:
    case True{}:
      offer_lift(exit, M.Silicon{}, g, p, w, x, ok)
    case False{}:
      {==}

def seek_go(found: Maybe<&2, M.Work>, +k: Nat, +outs: +List<M.Exit>, +turn: Nat, +late: Bool, +g: +List<Bool>,
  +p: Bool, +w: M.Work, +x: M.Work,
  ih: {liftS(g, p, w, M.seek(outs, 1n+k, turn, late, x)) == M.seek(outs, 1n+k, turn, late, lift(g, p, w, x)) :
    Maybe<&2, M.Sent>}) ->
    {liftS(g, p, w, M.try(found, k, u => M.seek(outs, 1n+k, turn, late, x))) ==
      M.try(liftO(g, p, w, found), k, u => M.seek(outs, 1n+k, turn, late, lift(g, p, w, x))) : Maybe<&2, M.Sent>}:
  match found:
    case Some{v}:
      {==}
    case None{}:
      ih

def seek_lift(outs: +List<M.Exit>, +k: Nat, +turn: Nat, +late: Bool, +g: +List<Bool>, +p: Bool, +w: M.Work,
  +x: M.Work, +ok: Yes(closed_outs(g, p, outs))) ->
    {liftS(g, p, w, M.seek(outs, k, turn, late, x)) == M.seek(outs, k, turn, late, lift(g, p, w, x)) :
      Maybe<&2, M.Sent>}:
  match outs:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      %due_lift(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), e, g, p, w, x,
          M.left(closed_exit(g, p, e), closed_outs(g, p, rest), ok)) :
        {liftS(g, p, w, M.seek(e <> rest, k, turn, late, x)) ==
          M.try(_, k, u => M.seek(rest, 1n+k, turn, late, lift(g, p, w, x))) : Maybe<&2, M.Sent>}
      seek_go(M.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), e, x), k, rest, turn, late, g, p, w, x,
        seek_lift(rest, 1n+k, turn, late, g, p, w, x, M.right(closed_exit(g, p, e), closed_outs(g, p, rest), ok)))

def or_early_lift(found: Maybe<&2, M.Sent>, +outs: +List<M.Exit>, +turn: Nat, +g: +List<Bool>, +p: Bool,
  +w: M.Work, +x: M.Work, +ok: Yes(closed_outs(g, p, outs))) ->
    {liftS(g, p, w, M.or_early(found, outs, turn, x)) == M.or_early(liftS(g, p, w, found), outs, turn, lift(g, p, w, x)) :
      Maybe<&2, M.Sent>}:
  match found:
    case Some{M.Sent{t, v}}:
      {==}
    case None{}:
      seek_lift(outs, 0n, turn, False{}, g, p, w, x, ok)

def unload_lift(+outs: +List<M.Exit>, +turn: Nat, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work,
  +ok: Yes(closed_outs(g, p, outs))) ->
    {liftS(g, p, w, M.unload(outs, turn, x)) == M.unload(outs, turn, lift(g, p, w, x)) : Maybe<&2, M.Sent>}:
  %seek_lift(outs, 0n, turn, True{}, g, p, w, x, ok) :
    {liftS(g, p, w, M.unload(outs, turn, x)) == M.or_early(_, outs, turn, lift(g, p, w, x)) : Maybe<&2, M.Sent>}
  or_early_lift(M.seek(outs, 0n, turn, True{}, x), outs, turn, g, p, w, x, ok)

def crafted_lift(out: Maybe<&2, M.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat,
  +g: +List<Bool>, +p: Bool, +w: M.Work, x: M.Work) ->
    {liftV(g, p, w, M.crafted(out, coal, sand, made, progress, turn, x)) ==
      M.crafted(liftS(g, p, w, out), coal, sand, made, progress, turn, lift(g, p, w, x)) : M.Moved}:
  match out:
    case Some{M.Sent{t, v}}:
      {==}
    case None{}:
      {==}

def dumped_lift(out: Maybe<&2, M.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat,
  +g: +List<Bool>, +p: Bool, +w: M.Work, x: M.Work) ->
    {liftV(g, p, w, M.dumped(out, coal, sand, made, progress, turn, x)) ==
      M.dumped(liftS(g, p, w, out), coal, sand, made, progress, turn, lift(g, p, w, x)) : M.Moved}:
  match out:
    case Some{M.Sent{t, v}}:
      {==}
    case None{}:
      {==}

def heat_lift(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat,
  +outs: +List<M.Exit>, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work, +ok: Yes(closed_outs(g, p, outs))) ->
    {liftV(g, p, w, M.heat(unfinished, coal, sand, made, progress, full, turn, outs, x)) ==
      M.heat(unfinished, coal, sand, made, progress, full, turn, outs, lift(g, p, w, x)) : M.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %unload_lift(outs, turn, g, p, w, x, ok) :
        {liftV(g, p, w, M.heat(False{}, coal, sand, made, progress, full, turn, outs, x)) ==
          M.crafted(_, coal, sand, made, M.within((progress - full : U32)), turn, lift(g, p, w, x)) : M.Moved}
      crafted_lift(M.unload(outs, turn, x), coal, sand, made, M.within((progress - full : U32)), turn, g, p, w, x)

def cook_lift(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32,
  +outs: +List<M.Exit>, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work, +ok: Yes(closed_outs(g, p, outs))) ->
    {liftV(g, p, w, M.cook(ready, coal, sand, made, progress, turn, gain, full, outs, x)) ==
      M.cook(ready, coal, sand, made, progress, turn, gain, full, outs, lift(g, p, w, x)) : M.Moved}:
  match ready coal sand:
    case True{} 1n++c 2n++s:
      heat_lift(U32.is_lt(M.rounded((progress + gain : U32)), full), c, s, made, M.rounded((progress + gain : U32)),
        full, turn, outs, g, p, w, x, ok)
    case True{} 0n s:
      {==}
    case True{} 1n+c 0n:
      {==}
    case True{} 1n+c 1n:
      {==}
    case False{} c s:
      {==}

def dump_lift(fire: Bool, +outs: +List<M.Exit>, r: M.Moved, +g: +List<Bool>, +p: Bool, +w: M.Work,
  +ok: Yes(closed_outs(g, p, outs))) ->
    {liftV(g, p, w, M.dump(fire, outs, r)) == M.dump(fire, outs, liftV(g, p, w, r)) : M.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      match r:
        case M.Moved{M.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +v}:
          %unload_lift(outs, turn, g, p, w, v, ok) :
            {liftV(g, p, w, M.dumped(M.unload(outs, turn, v), coal, sand, made, progress, turn, v)) ==
              M.dumped(_, coal, sand, made, progress, turn, lift(g, p, w, v)) : M.Moved}
          dumped_lift(M.unload(outs, turn, v), coal, sand, made, progress, turn, g, p, w, v)
        case M.Moved{M.Smelt{coal, sand, 0n, progress, turn}, v}:
          {==}
        case M.Moved{M.Belt{load, low, nap}, v}:
          {==}
        case M.Moved{M.Still{}, v}:
          {==}

# ---- One update ----

def next_low_over(exit: M.Exit, +xc: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +c: +List<M.Cell>,
  +ok: Yes(closed_exit(g, p, exit))) ->
    {M.next_low(exit, xc) == M.next_low(exit, over(xc, g, p, c)) : U32}:
  match exit:
    case M.Into{+i, s}:
      Equal.cong(Maybe<&2, M.Cell>, U32, o => M.low_of(o), List.get(&2, M.Cell, xc, i),
        List.get(&2, M.Cell, over(xc, g, p, c), i),
        Equal.sym(Maybe<&2, M.Cell>, List.get(&2, M.Cell, over(xc, g, p, c), i), List.get(&2, M.Cell, xc, i),
          get_over(xc, g, p, c, i, ok)))
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def limit_over(aligned: Bool, +exit: M.Exit, +xc: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +c: +List<M.Cell>,
  +ok: Yes(closed_exit(g, p, exit))) ->
    {M.limit(aligned, exit, xc) == M.limit(aligned, exit, over(xc, g, p, c)) : U32}:
  match aligned:
    case True{}:
      Equal.cong(U32, U32, v => M.rounded((M.one() - M.above(M.gap(), v) : U32)), M.next_low(exit, xc),
        M.next_low(exit, over(xc, g, p, c)), next_low_over(exit, xc, g, p, c, ok))
    case False{}:
      {==}

def update_lift(part: Maybe<&2, M.Part>, c: M.Cell, +fire: Bool, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work,
  +ok: Yes(closed_part(g, p, part))) ->
    {liftV(g, p, w, M.update(part, c, fire, x)) == M.update(part, c, fire, lift(g, p, w, x)) : M.Moved}:
  match part:
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{+load, low, +nap}:
          match w x:
            case M.Work{+wc, +wd, +wt, +ws, +wwr, +wl} M.Work{+xc, +xd, +xt, +xs, +xwr, +xl}:
              %limit_over(aligned, exit, xc, g, p, wc, ok) :
                {liftV(g, p, M.Work{wc, wd, wt, ws, wwr, wl},
                    M.roll(load, nap, speed, exit, M.limit(aligned, exit, xc), M.Work{xc, xd, xt, xs, xwr, xl})) ==
                  M.roll(load, nap, speed, exit, _,
                    lift(g, p, M.Work{wc, wd, wt, ws, wwr, wl}, M.Work{xc, xd, xt, xs, xwr, xl})) : M.Moved}
              roll_lift(load, nap, speed, exit, M.limit(aligned, exit, xc), g, p, M.Work{wc, wd, wt, ws, wwr, wl},
                M.Work{xc, xd, xt, xs, xwr, xl}, ok)
        case M.Smelt{coal, sand, made, progress, turn}:
          {==}
        case M.Still{}:
          {==}
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      match c:
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          %cook_lift(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, g, p, w, x, ok) :
            {liftV(g, p, w, M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{coal, sand, made, progress, turn}, fire, x)) ==
              M.dump(fire, outs, _) : M.Moved}
          dump_lift(fire, outs, M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, x),
            g, p, w, ok)
        case M.Belt{load, low, nap}:
          {==}
        case M.Still{}:
          {==}
    case Some{M.Fixed{}}:
      {==}
    case None{}:
      {==}

# ---- Feeds ----

def fed_lift(took: Maybe<&2, M.Work>, +level: Nat, +unit: Nat, +count: Nat, +g: +List<Bool>, +p: Bool, +w: M.Work,
  x: M.Work) ->
    {liftF(g, p, w, M.fed(took, level, unit, count, x)) == M.fed(liftO(g, p, w, took), level, unit, count, lift(g, p, w, x)) :
      M.Fill}:
  match took:
    case Some{v}:
      {==}
    case None{}:
      {==}

def fill_go_lift(n: Nat, +port: Nat, +unit: Nat, +item: M.Item, f: M.Fill, +g: +List<Bool>, +p: Bool, +w: M.Work,
  +ok: Yes(has(g, p, port))) ->
    {liftF(g, p, w, M.fill.go(n, port, unit, item, f)) == M.fill.go(n, port, unit, item, liftF(g, p, w, f)) : M.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+r:
      match f:
        case M.Fill{+level, +count, +x}:
          %exits_lift(Nat.is_le(unit, level), M.Into{port, False{}}, item, g, p, w, x, ok) :
            {liftF(g, p, w, M.fill.go(1n+r, port, unit, item, M.Fill{level, count, x})) ==
              M.fill.go(r, port, unit, item, M.fed(_, level, unit, count, lift(g, p, w, x))) : M.Fill}
          %fed_lift(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, x), level, unit, count, g, p, w, x) :
            {liftF(g, p, w, M.fill.go(1n+r, port, unit, item, M.Fill{level, count, x})) ==
              M.fill.go(r, port, unit, item, _) : M.Fill}
          fill_go_lift(r, port, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, x), level, unit, count, x), g, p, w, ok)

def capped_lift(+unit: Nat, f: M.Fill, +g: +List<Bool>, +p: Bool, +w: M.Work) ->
    {liftF(g, p, w, M.capped(unit, f)) == M.capped(unit, liftF(g, p, w, f)) : M.Fill}:
  match f:
    case M.Fill{l, c, x}:
      {==}

def fill_lift(+cell: Nat, +rate: Rate.Rate, +item: M.Item, +level: Nat, +g: +List<Bool>, +p: Bool, +w: M.Work,
  +x: M.Work, +ok: Yes(has(g, p, cell))) ->
    {liftF(g, p, w, M.fill(M.Feed{Some{cell}, rate}, item, level, x)) ==
      M.fill(M.Feed{Some{cell}, rate}, item, level, lift(g, p, w, x)) : M.Fill}:
  %fill_go_lift(3n, cell, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}, g, p, w, ok) :
    {liftF(g, p, w, M.fill(M.Feed{Some{cell}, rate}, item, level, x)) == M.capped(Rate.den(rate), _) : M.Fill}
  capped_lift(Rate.den(rate), M.fill.go(3n, cell, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}),
    g, p, w)

# ---- Updates keep the number of cells ----

def lenw(w: M.Work) -> Nat:
  len(cells_of(w))

def LenO(o: Maybe<&2, M.Work>, n: Nat) -> Data:
  match o:
    case None{}:
      Unit
    case Some{v}:
      {lenw(v) == n : Nat}

def LenV(r: M.Moved, n: Nat) -> Data:
  match r:
    case M.Moved{c, v}:
      {lenw(v) == n : Nat}

def LenS(o: Maybe<&2, M.Sent>, n: Nat) -> Data:
  match o:
    case None{}:
      Unit
    case Some{M.Sent{k, v}}:
      {lenw(v) == n : Nat}

def LenF(f: M.Fill, n: Nat) -> Data:
  match f:
    case M.Fill{l, c, v}:
      {lenw(v) == n : Nat}

def len_ship(item: M.Item, x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}) -> {lenw(M.ship(item, x)) == n : Nat}:
  match item x:
    case M.Silicon{} M.Work{c, d, t, s, wr, l}:
      e
    case M.Coal{} M.Work{c, d, t, s, wr, l}:
      e
    case M.Sand{} M.Work{c, d, t, s, wr, l}:
      e

def len_stored(got: Maybe<&2, M.Cell>, woke: Bool, +i: Nat, x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}) ->
    LenO(M.stored(got, woke, i, x), n):
  match got:
    case None{}:
      Unit{}
    case Some{+k}:
      match x:
        case M.Work{+c, d, t, s, wr, l}:
          Equal.trans(Nat, len(List.set(&2, M.Cell, c, i, k)), len(c), n, len_set(c, i, k), e)

def len_hand(target: Maybe<&2, M.Cell>, +i: Nat, +side: Bool, +item: M.Item, x: M.Work, -n: Nat,
  e: {lenw(x) == n : Nat}) -> LenO(M.hand(target, i, side, item, x), n):
  match target:
    case None{}:
      Unit{}
    case Some{+c}:
      len_stored(M.receive(c, side, item), M.asleep(c), i, x, n, e)

def len_offer(exit: M.Exit, +item: M.Item, x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}) -> LenO(M.offer(exit, item, x), n):
  match exit:
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      len_ship(item, x, n, e)
    case M.Into{+i, +side}:
      match x:
        case M.Work{+c, +d, +t, +s, +wr, +l}:
          len_hand(List.get(&2, M.Cell, c, i), i, side, item, M.Work{c, d, t, s, wr, l}, n, e)

def len_exits(end: Bool, exit: M.Exit, +item: M.Item, x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}) ->
    LenO(M.exits(end, exit, item, x), n):
  match end:
    case True{}:
      len_offer(exit, item, x, n, e)
    case False{}:
      Unit{}

def len_one_go(left: Maybe<&2, M.Work>, -a: M.Item, -pos: U32, -x: M.Work, -n: Nat, e: {lenw(x) == n : Nat},
  h: LenO(left, n)) -> LenV(M.one.go(left, a, pos, x), n):
  match left:
    case Some{v}:
      h
    case None{}:
      e

def len_move1(+a: M.Item, +pos: U32, +exit: M.Exit, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) ->
    LenV(M.move1(a, pos, exit, x), n):
  len_one_go(M.leave(pos, exit, a, x), a, pos, x, n, e, len_exits(U32.is_le(M.one(), pos), exit, a, x, n, e))

def len_two_go(left: Maybe<&2, M.Work>, +a: M.Item, +pos: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32,
  +exit: M.Exit, -x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}, h: LenO(left, n)) ->
    LenV(M.two.go(left, a, pos, b, q, speed, limit, exit, x), n):
  match left:
    case Some{+v}:
      len_move1(b, M.lead(q, speed, limit), exit, v, n, h)
    case None{}:
      e

def len_move2(+a: M.Item, +pos: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, +x: M.Work,
  -n: Nat, +e: {lenw(x) == n : Nat}) -> LenV(M.move2(a, pos, b, q, speed, limit, exit, x), n):
  len_two_go(M.leave(pos, exit, a, x), a, pos, b, q, speed, limit, exit, x, n, e,
    len_exits(U32.is_le(M.one(), pos), exit, a, x, n, e))

def len_three_go(left: Maybe<&2, M.Work>, +a: M.Item, +pos: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32,
  +speed: U32, +limit: U32, +exit: M.Exit, -x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}, h: LenO(left, n)) ->
    LenV(M.three.go(left, a, pos, b, q, c, r, speed, limit, exit, x), n):
  match left:
    case Some{+v}:
      len_move2(b, M.lead(q, speed, limit), c, r, speed, limit, exit, v, n, h)
    case None{}:
      e

def len_move3(+a: M.Item, +pos: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32,
  +exit: M.Exit, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) ->
    LenV(M.move3(a, pos, b, q, c, r, speed, limit, exit, x), n):
  len_three_go(M.leave(pos, exit, a, x), a, pos, b, q, c, r, speed, limit, exit, x, n, e,
    len_exits(U32.is_le(M.one(), pos), exit, a, x, n, e))

def len_roll(load: M.Load, +nap: Nat, +speed: U32, +exit: M.Exit, +limit: U32, +x: M.Work, -n: Nat,
  +e: {lenw(x) == n : Nat}) -> LenV(M.roll(load, nap, speed, exit, limit, x), n):
  match load:
    case M.Empty{}:
      e
    case M.One{+a, +pos}:
      len_move1(a, M.lead(pos, speed, limit), exit, x, n, e)
    case M.Two{+a, +pos, +b, +q}:
      len_move2(a, M.lead(pos, speed, limit), b, q, speed, limit, exit, x, n, e)
    case M.Three{+a, +pos, +b, +q, +c, +r}:
      len_move3(a, M.lead(pos, speed, limit), b, q, c, r, speed, limit, exit, x, n, e)

def len_due(now: Bool, +exit: M.Exit, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) -> LenO(M.due(now, exit, x), n):
  match now:
    case True{}:
      len_offer(exit, M.Silicon{}, x, n, e)
    case False{}:
      Unit{}

def len_seek_go(found: Maybe<&2, M.Work>, +k: Nat, -outs: +List<M.Exit>, -turn: Nat, -late: Bool, -x: M.Work, -n: Nat,
  h: LenO(found, n), ih: LenS(M.seek(outs, 1n+k, turn, late, x), n)) ->
    LenS(M.try(found, k, u => M.seek(outs, 1n+k, turn, late, x)), n):
  match found:
    case Some{v}:
      h
    case None{}:
      ih

def len_seek(outs: +List<M.Exit>, +k: Nat, +turn: Nat, +late: Bool, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) ->
    LenS(M.seek(outs, k, turn, late, x), n):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+o, +rest}:
      len_seek_go(M.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), o, x), k, rest, turn, late, x, n,
        len_due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), o, x, n, e),
        len_seek(rest, 1n+k, turn, late, x, n, e))

def len_or_early(found: Maybe<&2, M.Sent>, +outs: +List<M.Exit>, +turn: Nat, +x: M.Work, -n: Nat,
  +e: {lenw(x) == n : Nat}, h: LenS(found, n)) -> LenS(M.or_early(found, outs, turn, x), n):
  match found:
    case Some{M.Sent{t, v}}:
      h
    case None{}:
      len_seek(outs, 0n, turn, False{}, x, n, e)

def len_unload(+outs: +List<M.Exit>, +turn: Nat, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) ->
    LenS(M.unload(outs, turn, x), n):
  len_or_early(M.seek(outs, 0n, turn, True{}, x), outs, turn, x, n, e, len_seek(outs, 0n, turn, True{}, x, n, e))

def len_crafted(out: Maybe<&2, M.Sent>, -coal: Nat, -sand: Nat, -made: Nat, -progress: U32, -turn: Nat, -x: M.Work,
  -n: Nat, e: {lenw(x) == n : Nat}, h: LenS(out, n)) -> LenV(M.crafted(out, coal, sand, made, progress, turn, x), n):
  match out:
    case Some{M.Sent{t, v}}:
      h
    case None{}:
      e

def len_dumped(out: Maybe<&2, M.Sent>, -coal: Nat, -sand: Nat, -made: Nat, -progress: U32, -turn: Nat, -x: M.Work,
  -n: Nat, e: {lenw(x) == n : Nat}, h: LenS(out, n)) -> LenV(M.dumped(out, coal, sand, made, progress, turn, x), n):
  match out:
    case Some{M.Sent{t, v}}:
      h
    case None{}:
      e

def len_heat(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat,
  +outs: +List<M.Exit>, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) ->
    LenV(M.heat(unfinished, coal, sand, made, progress, full, turn, outs, x), n):
  match unfinished:
    case True{}:
      e
    case False{}:
      len_crafted(M.unload(outs, turn, x), coal, sand, made, M.within((progress - full : U32)), turn, x, n, e,
        len_unload(outs, turn, x, n, e))

def len_cook(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32,
  +outs: +List<M.Exit>, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) ->
    LenV(M.cook(ready, coal, sand, made, progress, turn, gain, full, outs, x), n):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      len_heat(U32.is_lt(M.rounded((progress + gain : U32)), full), c, s, made, M.rounded((progress + gain : U32)),
        full, turn, outs, x, n, e)
    case True{} 0n s:
      e
    case True{} 1n+c 0n:
      e
    case True{} 1n+c 1n:
      e
    case False{} c s:
      e

def len_dump(fire: Bool, +outs: +List<M.Exit>, r: M.Moved, -n: Nat, +h: LenV(r, n)) -> LenV(M.dump(fire, outs, r), n):
  match fire:
    case False{}:
      h
    case True{}:
      match r:
        case M.Moved{M.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +v}:
          len_dumped(M.unload(outs, turn, v), coal, sand, made, progress, turn, v, n, h, len_unload(outs, turn, v, n, h))
        case M.Moved{M.Smelt{coal, sand, 0n, progress, turn}, v}:
          h
        case M.Moved{M.Belt{load, low, nap}, v}:
          h
        case M.Moved{M.Still{}, v}:
          h

def len_update(part: Maybe<&2, M.Part>, c: M.Cell, +fire: Bool, +x: M.Work, -n: Nat, +e: {lenw(x) == n : Nat}) ->
    LenV(M.update(part, c, fire, x), n):
  match part:
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{+load, low, +nap}:
          match x:
            case M.Work{+xc, +xd, +xt, +xs, +xwr, +xl}:
              len_roll(load, nap, speed, exit, M.limit(aligned, exit, xc), M.Work{xc, xd, xt, xs, xwr, xl}, n, e)
        case M.Smelt{coal, sand, made, progress, turn}:
          e
        case M.Still{}:
          e
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      match c:
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          len_dump(fire, outs, M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, x),
            n, len_cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, x, n, e))
        case M.Belt{load, low, nap}:
          e
        case M.Still{}:
          e
    case Some{M.Fixed{}}:
      e
    case None{}:
      e

def len_fed(took: Maybe<&2, M.Work>, -level: Nat, -unit: Nat, -count: Nat, -x: M.Work, -n: Nat,
  e: {lenw(x) == n : Nat}, h: LenO(took, n)) -> LenF(M.fed(took, level, unit, count, x), n):
  match took:
    case Some{v}:
      h
    case None{}:
      e

def len_fill_go(r: Nat, +port: Nat, +unit: Nat, +item: M.Item, f: M.Fill, -n: Nat, +h: LenF(f, n)) ->
    LenF(M.fill.go(r, port, unit, item, f), n):
  match r:
    case 0n:
      h
    case 1n+q:
      match f:
        case M.Fill{+level, +count, +x}:
          len_fill_go(q, port, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, x), level, unit, count, x), n,
            len_fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, x), level, unit, count, x, n, h,
              len_exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, x, n, h)))

def len_capped(unit: Nat, f: M.Fill, -n: Nat, h: LenF(f, n)) -> LenF(M.capped(unit, f), n):
  match f:
    case M.Fill{l, c, x}:
      h

def len_fill(+cell: Nat, +rate: Rate.Rate, +item: M.Item, +level: Nat, +x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}) ->
    LenF(M.fill(M.Feed{Some{cell}, rate}, item, level, x), n):
  len_capped(Rate.den(rate), M.fill.go(3n, cell, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}), n,
    len_fill_go(3n, cell, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}, n, e))

# ---- The whole and its two groups ----

# Sold, wrong and lost.
type Cnt is Data:
  Cnt{s: Nat, w: Bool, l: Bool}

def cnt(w: M.Work) -> Cnt:
  match w:
    case M.Work{c, d, t, s, wr, l}:
      Cnt{s, wr, l}

def SumsC(w: Cnt, a: Cnt, b: Cnt) -> Data:
  match w a b:
    case Cnt{ws, ww, wl} Cnt{as, aw, al} Cnt{bs, bw, bl}:
      M.Both({ws == Nat.add(as, bs) : Nat}, M.Both({ww == aw || bw : Bool}, {wl == al || bl : Bool}))

# The counts with v on side p and u on the other.
def SumsPC(p: Bool, w: Cnt, v: Cnt, u: Cnt) -> Data:
  match p:
    case True{}:
      SumsC(w, v, u)
    case False{}:
      SumsC(w, u, v)

def SumsP(p: Bool, w: M.Work, v: M.Work, u: M.Work) -> Data:
  SumsPC(p, cnt(w), cnt(v), cnt(u))

# v is the group (g, p) of w and u the other side: each has w's cells where
# it is, and w's entries of it, in order, as its own; the counts add up.
def StepRel(+g: +List<Bool>, +p: Bool, +w: M.Work, +v: M.Work, +u: M.Work) -> Data:
  M.Both({over(cells_of(w), g, p, cells_of(v)) == cells_of(v) : +List<M.Cell>},
  M.Both({keep(g, p, todo_of(w)) == todo_of(v) : +List<Nat>},
  M.Both({keep(g, p, done_of(w)) == done_of(v) : +List<Nat>},
  M.Both({over(cells_of(w), g, Bool.not(p), cells_of(u)) == cells_of(u) : +List<M.Cell>},
  M.Both({keep(g, Bool.not(p), todo_of(w)) == todo_of(u) : +List<Nat>},
  M.Both({keep(g, Bool.not(p), done_of(w)) == done_of(u) : +List<Nat>},
    SumsP(p, w, v, u)))))))

# a is the side True of g, b the side False.
def Rel(+g: +List<Bool>, +w: M.Work, +a: M.Work, +b: M.Work) -> Data:
  StepRel(g, True{}, w, a, b)

def turn(+g: +List<Bool>, -w: M.Work, -a: M.Work, -b: M.Work, r: Rel(g, w, a, b)) -> StepRel(g, False{}, w, b, a):
  (ac, r1) = r
  (at, r2) = r1
  (ad, r3) = r2
  (bc, r4) = r3
  (bt, r5) = r4
  (bd, sums) = r5
  (bc, (bt, (bd, (ac, (at, (ad, sums))))))

def unturn(+g: +List<Bool>, -w: M.Work, -a: M.Work, -b: M.Work, r: StepRel(g, False{}, w, b, a)) -> Rel(g, w, a, b):
  (bc, r1) = r
  (bt, r2) = r1
  (bd, r3) = r2
  (ac, r4) = r3
  (at, r5) = r4
  (ad, sums) = r5
  (ac, (at, (ad, (bc, (bt, (bd, sums))))))

def len_agree(+wc: +List<M.Cell>, +g: +List<Bool>, +q: Bool, +uc: +List<M.Cell>, h: {over(wc, g, q, uc) == uc : +List<M.Cell>}) ->
    {len(wc) == len(uc) : Nat}:
  %h : {len(wc) == len(_) : Nat}
  Equal.sym(Nat, len(over(wc, g, q, uc)), len(wc), len_over(wc, g, q, uc))

def add_swap(+a: Nat, +b: Nat, +y: Nat) -> {Nat.add(Nat.add(a, b), y) == Nat.add(Nat.add(a, y), b) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.add(a, b), y), Nat.add(a, Nat.add(b, y)), Nat.add(Nat.add(a, y), b),
    A.add_assoc(a, b, y),
    Equal.trans(Nat, Nat.add(a, Nat.add(b, y)), Nat.add(a, Nat.add(y, b)), Nat.add(Nat.add(a, y), b),
      Equal.cong(Nat, Nat, k => Nat.add(a, k), Nat.add(b, y), Nat.add(y, b), A.add_comm(b, y)),
      Equal.sym(Nat, Nat.add(Nat.add(a, y), b), Nat.add(a, Nat.add(y, b)), A.add_assoc(a, y, b))))

def or_swap(a: Bool, b: Bool, y: Bool) -> {(a || b) || y == (a || y) || b : Bool}:
  match a b y:
    case True{} b y:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def or_assoc(a: Bool, b: Bool, y: Bool) -> {(a || b) || y == a || (b || y) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def sums_step(p: Bool, +ws: Nat, +vs: Nat, +us: Nat, +ys: Nat, +ww: Bool, +vw: Bool, +uw: Bool, +yw: Bool,
  +wl: Bool, +vl: Bool, +ul: Bool, +yl: Bool, h: SumsPC(p, Cnt{ws, ww, wl}, Cnt{vs, vw, vl}, Cnt{us, uw, ul})) ->
    SumsPC(p, Cnt{Nat.add(ws, ys), ww || yw, wl || yl}, Cnt{Nat.add(vs, ys), vw || yw, vl || yl}, Cnt{us, uw, ul}):
  match p:
    case True{}:
      (es, r) = h
      (ew, el) = r
      (Equal.trans(Nat, Nat.add(ws, ys), Nat.add(Nat.add(vs, us), ys), Nat.add(Nat.add(vs, ys), us),
         Equal.cong(Nat, Nat, k => Nat.add(k, ys), ws, Nat.add(vs, us), es), add_swap(vs, us, ys)),
       (Equal.trans(Bool, ww || yw, (vw || uw) || yw, (vw || yw) || uw,
          Equal.cong(Bool, Bool, k => k || yw, ww, vw || uw, ew), or_swap(vw, uw, yw)),
        Equal.trans(Bool, wl || yl, (vl || ul) || yl, (vl || yl) || ul,
          Equal.cong(Bool, Bool, k => k || yl, wl, vl || ul, el), or_swap(vl, ul, yl))))
    case False{}:
      (es, r) = h
      (ew, el) = r
      (Equal.trans(Nat, Nat.add(ws, ys), Nat.add(Nat.add(us, vs), ys), Nat.add(us, Nat.add(vs, ys)),
         Equal.cong(Nat, Nat, k => Nat.add(k, ys), ws, Nat.add(us, vs), es), A.add_assoc(us, vs, ys)),
       (Equal.trans(Bool, ww || yw, (uw || vw) || yw, uw || (vw || yw),
          Equal.cong(Bool, Bool, k => k || yw, ww, uw || vw, ew), or_assoc(uw, vw, yw)),
        Equal.trans(Bool, wl || yl, (ul || vl) || yl, ul || (vl || yl),
          Equal.cong(Bool, Bool, k => k || yl, wl, ul || vl, el), or_assoc(ul, vl, yl))))

# A step of the group, done to the whole and to the group alone, keeps them
# related, and the other side keeps its view of the whole.
def step_rel(+g: +List<Bool>, +p: Bool, w: M.Work, v: M.Work, u: M.Work, y: M.Work, ok: StepRel(g, p, w, v, u),
  ly: {lenw(y) == lenw(w) : Nat}) -> StepRel(g, p, lift(g, p, w, y), lift(g, p, v, y), u):
  match w v u y:
    case M.Work{+wc, +wd, +wt, +ws, +ww, +wl} M.Work{+vc, +vd, +vt, +vs, +vw, +vl} M.Work{+uc, +ud, +ut, +us, +uw, +ul}
      M.Work{+yc, +yd, +yt, +ys, +yw, +yl}:
      (hvc, r1) = ok
      (hvt, r2) = r1
      (hvd, r3) = r2
      (+huc, r4) = r3
      (hut, r5) = r4
      (hud, hs) = r5
      (over_twice(yc, g, p, wc, vc),
        (Equal.trans(+List<Nat>, keep(g, p, app(wt, keep(g, p, yt))), app(keep(g, p, wt), keep(g, p, keep(g, p, yt))),
           app(vt, keep(g, p, yt)), keep_app(wt, g, p, keep(g, p, yt)),
           Equal.trans(+List<Nat>, app(keep(g, p, wt), keep(g, p, keep(g, p, yt))), app(keep(g, p, wt), keep(g, p, yt)),
             app(vt, keep(g, p, yt)),
             Equal.cong(+List<Nat>, +List<Nat>, r => app(keep(g, p, wt), r), keep(g, p, keep(g, p, yt)), keep(g, p, yt),
               keep_keep(yt, g, p)),
             Equal.cong(+List<Nat>, +List<Nat>, r => app(r, keep(g, p, yt)), keep(g, p, wt), vt, hvt))),
         (hvd,
       (Equal.trans(+List<M.Cell>, over(over(yc, g, p, wc), g, Bool.not(p), uc), over(wc, g, Bool.not(p), uc), uc,
           over_other(yc, g, p, wc, uc, ly, len_agree(wc, g, Bool.not(p), uc, huc)), huc),
         (Equal.trans(+List<Nat>, keep(g, Bool.not(p), app(wt, keep(g, p, yt))),
            app(keep(g, Bool.not(p), wt), keep(g, Bool.not(p), keep(g, p, yt))), ut,
            keep_app(wt, g, Bool.not(p), keep(g, p, yt)),
            Equal.trans(+List<Nat>, app(keep(g, Bool.not(p), wt), keep(g, Bool.not(p), keep(g, p, yt))),
              app(keep(g, Bool.not(p), wt), Nil{}), ut,
              Equal.cong(+List<Nat>, +List<Nat>, r => app(keep(g, Bool.not(p), wt), r),
                keep(g, Bool.not(p), keep(g, p, yt)), Nil{}, keep_other(yt, g, p)),
              Equal.trans(+List<Nat>, app(keep(g, Bool.not(p), wt), Nil{}), keep(g, Bool.not(p), wt), ut,
                app_nil(keep(g, Bool.not(p), wt)), hut))),
          (hud,
        sums_step(p, ws, vs, us, ys, ww, vw, uw, yw, wl, vl, ul, yl, hs)))))))

# ---- The update loop ----

def le(a: Nat, b: Nat) -> Bool:
  match a b:
    case 0n b:
      True{}
    case 1n+x 0n:
      False{}
    case 1n+x 1n+y:
      le(x, y)

def le_refl(a: Nat) -> Yes(le(a, a)):
  match a:
    case 0n:
      {==}
    case 1n+x:
      le_refl(x)

def le_down(a: Nat, b: Nat, h: Yes(le(1n+a, b))) -> Yes(le(a, b)):
  match a b:
    case 0n b:
      {==}
    case 1n+x 0n:
      h
    case 1n+x 1n+y:
      le_down(x, y, h)

def or_false(b: Bool) -> {b || False{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def or_left_true(a: Bool, -b: Bool, ha: Yes(a), e: Yes(Bool.not(a) || b)) -> Yes(b):
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd(Yes(b), true_not_false(Equal.sym(Bool, False{}, True{}, ha)))

def no_other(+g: +List<Bool>, +p: Bool, +i: Nat, h: Yes(has(g, p, i))) -> No(has(g, Bool.not(p), i)):
  %has_flip(g, p, i) : {_ == False{} : Bool}
  %Equal.sym(Bool, has(g, p, i), True{}, h) : {Bool.not(_) == False{} : Bool}
  {==}

# The part at an index of a closed group is closed.
def closed_get(parts: +List<M.Part>, +g0: +List<Bool>, +g: +List<Bool>, +p: Bool, +i: Nat,
  h: Yes(closed_from(parts, g0, g, p)), hi: Yes(has(g, p, i))) ->
    Yes(closed_part(g0, p, List.get(&2, M.Part, parts, i))):
  match parts i:
    case Nil{} _:
      {==}
    case Con{+q, +t} 0n:
      or_left_true(has(g, p, 0n), closed_part(g0, p, Some{q}), hi,
        M.left(Bool.not(has(g, p, 0n)) || closed_part(g0, p, Some{q}), closed_from(t, g0, tail(g), p), h))
    case Con{+q, +t} 1n+j:
      closed_get(t, g0, tail(g), p, j,
        M.right(Bool.not(has(g, p, 0n)) || closed_part(g0, p, Some{q}), closed_from(t, g0, tail(g), p), h),
        (%has_tail(g, p, j) : {_ == True{} : Bool}; hi))

# Setting a cell in both lists sets it in the overlay.
def set_both(a: +List<M.Cell>, +g: +List<Bool>, +p: Bool, +b: +List<M.Cell>, +i: Nat, +c: M.Cell) ->
    {over(List.set(&2, M.Cell, a, i, c), g, p, List.set(&2, M.Cell, b, i, c)) ==
      List.set(&2, M.Cell, over(a, g, p, b), i, c) : +List<M.Cell>}:
  match a b i:
    case Nil{} _ _:
      {==}
    case Con{+x, +t} Nil{} 0n:
      %choose_same(M.same_bool(first(g), p), c) :
        {_ <> over(t, tail(g), p, Nil{}) == c <> over(t, tail(g), p, Nil{}) : +List<M.Cell>}
      {==}
    case Con{+x, +t} Con{y, +u} 0n:
      %choose_same(M.same_bool(first(g), p), c) :
        {_ <> over(t, tail(g), p, u) == c <> over(t, tail(g), p, u) : +List<M.Cell>}
      {==}
    case Con{+x, +t} Nil{} 1n+j:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, r => choose(M.same_bool(first(g), p), x, x) <> r,
        over(List.set(&2, M.Cell, t, j, c), tail(g), p, Nil{}), List.set(&2, M.Cell, over(t, tail(g), p, Nil{}), j, c),
        set_both(t, tail(g), p, Nil{}, j, c))
    case Con{+x, +t} Con{+y, +u} 1n+j:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, r => choose(M.same_bool(first(g), p), x, y) <> r,
        over(List.set(&2, M.Cell, t, j, c), tail(g), p, List.set(&2, M.Cell, u, j, c)),
        List.set(&2, M.Cell, over(t, tail(g), p, u), j, c),
        set_both(t, tail(g), p, u, j, c))

# Setting a cell outside the group does not show.
def set_out(a: +List<M.Cell>, +g: +List<Bool>, +q: Bool, b: +List<M.Cell>, +i: Nat, +c: M.Cell,
  h: No(has(g, q, i)), e: {len(a) == len(b) : Nat}) ->
    {over(List.set(&2, M.Cell, a, i, c), g, q, b) == over(a, g, q, b) : +List<M.Cell>}:
  match a b i:
    case Nil{} _ _:
      {==}
    case Con{+x, +t} Nil{} 0n:
      Empty.absurd({over(c <> t, g, q, Nil{}) == over(x <> t, g, q, Nil{}) : +List<M.Cell>},
        A.succ_zero(len(t), e))
    case Con{+x, +t} Con{+y, +u} 0n:
      %Equal.sym(Bool, has(g, q, 0n), False{}, h) :
        {choose(_, c, y) <> over(t, tail(g), q, u) == choose(_, x, y) <> over(t, tail(g), q, u) : +List<M.Cell>}
      {==}
    case Con{+x, +t} Nil{} 1n+j:
      Empty.absurd({over(x <> List.set(&2, M.Cell, t, j, c), g, q, Nil{}) == over(x <> t, g, q, Nil{}) : +List<M.Cell>},
        A.succ_zero(len(t), e))
    case Con{+x, +t} Con{+y, +u} 1n+j:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, r => choose(M.same_bool(first(g), q), x, y) <> r,
        over(List.set(&2, M.Cell, t, j, c), tail(g), q, u), over(t, tail(g), q, u),
        set_out(t, tail(g), q, u, j, c, (%has_tail(g, q, j) : {_ == False{} : Bool}; h), A.succ_inj(len(t), len(u), e)))

# The condition at a swap: the entries of each side keep the order they have
# alone. Moving the last entry to the front is harmless for the group of the
# sleeping belt when that entry is its own (or it has at most one entry left)
# and for the other side when that entry is not its own (or it has at most one).
def fair1(+g: +List<Bool>, +p: Bool, +t: +List<Nat>) -> Bool:
  M.same_nats(keep(g, p, M.swap(t)), M.swap(keep(g, p, t))) &&
    M.same_nats(keep(g, Bool.not(p), M.swap(t)), keep(g, Bool.not(p), t))

def fair_sides(+g: +List<Bool>, +i: Nat, +t: +List<Nat>) -> Bool:
  (Bool.not(has(g, True{}, i)) || fair1(g, True{}, t)) && (Bool.not(has(g, False{}, i)) || fair1(g, False{}, t))

def fair_moved(+g: +List<Bool>, +i: Nat, r: M.Moved) -> Bool:
  match r:
    case M.Moved{c, x}:
      Bool.not(M.asleep(c)) || fair_sides(g, i, todo_of(x))

def fair_visit(cell: Maybe<&2, M.Cell>, part: Maybe<&2, M.Part>, +i: Nat, +fire: Bool, +g: +List<Bool>, w: M.Work) -> Bool:
  match cell:
    case None{}:
      True{}
    case Some{c}:
      fair_moved(g, i, M.update(part, c, fire, w))

# Every swap of the loop is harmless, and the loop ends before its fuel does.
# Computed on the whole machine alone.
def fair_run(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, +g: +List<Bool>, w: M.Work) -> Bool:
  match fuel:
    case 0n:
      match w:
        case M.Work{c, d, Nil{}, s, wr, l}:
          True{}
        case M.Work{c, d, t, s, wr, l}:
          False{}
    case 1n+f:
      match w:
        case M.Work{c, d, Nil{}, s, wr, l}:
          True{}
        case M.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          fair_visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i), i, fire, g,
              M.Work{cells, done, rest, sold, wrong, lost}) &&
            fair_run(f, parts, fire, g, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost}))

def pick(gone: Bool, +g: +List<Bool>, +p: Bool, +i: Nat, +t: +List<Nat>, hi: Yes(has(g, p, i)),
  f: Yes(Bool.not(gone) || fair_sides(g, i, t))) -> Yes(Bool.not(gone) || fair1(g, p, t)):
  match gone:
    case False{}:
      {==}
    case True{}:
      match p:
        case True{}:
          or_left_true(has(g, True{}, i), fair1(g, True{}, t), hi,
            M.left(Bool.not(has(g, True{}, i)) || fair1(g, True{}, t), Bool.not(has(g, False{}, i)) || fair1(g, False{}, t), f))
        case False{}:
          or_left_true(has(g, False{}, i), fair1(g, False{}, t), hi,
            M.right(Bool.not(has(g, True{}, i)) || fair1(g, True{}, t), Bool.not(has(g, False{}, i)) || fair1(g, False{}, t), f))

# A belt or smelter of the group settles in the whole as in the group alone.
def requeue_rel(gone: Bool, +c: M.Cell, +i: Nat, +g: +List<Bool>, +p: Bool, x: M.Work, v: M.Work, u: M.Work,
  ok: StepRel(g, p, x, v, u), +hi: Yes(has(g, p, i)), +fair: Yes(Bool.not(gone) || fair1(g, p, todo_of(x)))) ->
    StepRel(g, p, M.requeue(gone, c, i, x), M.requeue(gone, c, i, v), u):
  match gone x v u:
    case True{} M.Work{+xc, +xd, +xt, +xs, +xw, +xl} M.Work{+vc, +vd, +vt, +vs, +vw, +vl} M.Work{+uc, +ud, +ut, +us, +uw, +ul}:
      (hvc, r1) = ok
      (hvt, r2) = r1
      (hvd, r3) = r2
      (+huc, r4) = r3
      (hut, r5) = r4
      (hud, hs) = r5
      +f1 = M.nats_sound(keep(g, p, M.swap(xt)), M.swap(keep(g, p, xt)),
        M.left(M.same_nats(keep(g, p, M.swap(xt)), M.swap(keep(g, p, xt))),
          M.same_nats(keep(g, Bool.not(p), M.swap(xt)), keep(g, Bool.not(p), xt)), fair))
      +f2 = M.nats_sound(keep(g, Bool.not(p), M.swap(xt)), keep(g, Bool.not(p), xt),
        M.right(M.same_nats(keep(g, p, M.swap(xt)), M.swap(keep(g, p, xt))),
          M.same_nats(keep(g, Bool.not(p), M.swap(xt)), keep(g, Bool.not(p), xt)), fair))
      (Equal.trans(+List<M.Cell>, over(List.set(&2, M.Cell, xc, i, c), g, p, List.set(&2, M.Cell, vc, i, c)),
         List.set(&2, M.Cell, over(xc, g, p, vc), i, c), List.set(&2, M.Cell, vc, i, c),
         set_both(xc, g, p, vc, i, c),
         Equal.cong(+List<M.Cell>, +List<M.Cell>, r => List.set(&2, M.Cell, r, i, c), over(xc, g, p, vc), vc, hvc)),
       (Equal.trans(+List<Nat>, keep(g, p, M.swap(xt)), M.swap(keep(g, p, xt)), M.swap(vt), f1,
          Equal.cong(+List<Nat>, +List<Nat>, r => M.swap(r), keep(g, p, xt), vt, hvt)),
        (hvd,
       (Equal.trans(+List<M.Cell>, over(List.set(&2, M.Cell, xc, i, c), g, Bool.not(p), uc), over(xc, g, Bool.not(p), uc), uc,
          set_out(xc, g, Bool.not(p), uc, i, c, no_other(g, p, i, hi), len_agree(xc, g, Bool.not(p), uc, huc)), huc),
        (Equal.trans(+List<Nat>, keep(g, Bool.not(p), M.swap(xt)), keep(g, Bool.not(p), xt), ut, f2, hut),
         (hud, hs))))))
    case False{} M.Work{+xc, +xd, +xt, +xs, +xw, +xl} M.Work{+vc, +vd, +vt, +vs, +vw, +vl} M.Work{+uc, +ud, +ut, +us, +uw, +ul}:
      (hvc, r1) = ok
      (hvt, r2) = r1
      (hvd, r3) = r2
      (+huc, r4) = r3
      (hut, r5) = r4
      (hud, hs) = r5
      (Equal.trans(+List<M.Cell>, over(List.set(&2, M.Cell, xc, i, c), g, p, List.set(&2, M.Cell, vc, i, c)),
         List.set(&2, M.Cell, over(xc, g, p, vc), i, c), List.set(&2, M.Cell, vc, i, c),
         set_both(xc, g, p, vc, i, c),
         Equal.cong(+List<M.Cell>, +List<M.Cell>, r => List.set(&2, M.Cell, r, i, c), over(xc, g, p, vc), vc, hvc)),
       (hvt,
        (Equal.trans(+List<Nat>, keep(g, p, i <> xd), i <> keep(g, p, xd), i <> vd, keep_in(g, p, i, xd, hi),
           Equal.cong(+List<Nat>, +List<Nat>, r => i <> r, keep(g, p, xd), vd, hvd)),
       (Equal.trans(+List<M.Cell>, over(List.set(&2, M.Cell, xc, i, c), g, Bool.not(p), uc), over(xc, g, Bool.not(p), uc), uc,
          set_out(xc, g, Bool.not(p), uc, i, c, no_other(g, p, i, hi), len_agree(xc, g, Bool.not(p), uc, huc)), huc),
        (hut,
         (Equal.trans(+List<Nat>, keep(g, Bool.not(p), i <> xd), keep(g, Bool.not(p), xd), ud, keep_out(g, p, i, xd, hi), hud),
          hs))))))

# A work with no entries and nothing counted, laid on w, is w.
def blank(c: +List<M.Cell>) -> M.Work:
  M.Work{c, Nil{}, Nil{}, 0n, False{}, False{}}

def lift_base(+g: +List<Bool>, +p: Bool, w: M.Work, +xc: +List<M.Cell>, h: {over(xc, g, p, cells_of(w)) == cells_of(w) : +List<M.Cell>}) ->
    {lift(g, p, w, blank(xc)) == w : M.Work}:
  match w:
    case M.Work{+c, +d, +t, +s, +wr, +l}:
      %Equal.sym(+List<M.Cell>, over(xc, g, p, c), c, h) :
        {M.Work{_, d, app(t, Nil{}), Nat.add(s, 0n), wr || False{}, l || False{}} == M.Work{c, d, t, s, wr, l} : M.Work}
      %Equal.sym(+List<Nat>, app(t, Nil{}), t, app_nil(t)) :
        {M.Work{c, d, _, Nat.add(s, 0n), wr || False{}, l || False{}} == M.Work{c, d, t, s, wr, l} : M.Work}
      %Equal.sym(Nat, Nat.add(s, 0n), s, A.add_zero(s)) :
        {M.Work{c, d, t, _, wr || False{}, l || False{}} == M.Work{c, d, t, s, wr, l} : M.Work}
      %Equal.sym(Bool, wr || False{}, wr, or_false(wr)) :
        {M.Work{c, d, t, s, _, l || False{}} == M.Work{c, d, t, s, wr, l} : M.Work}
      %Equal.sym(Bool, l || False{}, l, or_false(l)) :
        {M.Work{c, d, t, s, wr, _} == M.Work{c, d, t, s, wr, l} : M.Work}
      {==}

def settle_rel(+i: Nat, r: M.Moved, +g: +List<Bool>, +p: Bool, +w: M.Work, +v: M.Work, +u: M.Work,
  ok: StepRel(g, p, w, v, u), +hi: Yes(has(g, p, i)), lr: LenV(r, lenw(w)),
  fair: Yes(fair_moved(g, i, liftV(g, p, w, r)))) ->
    StepRel(g, p, M.settle(i, liftV(g, p, w, r)), M.settle(i, liftV(g, p, v, r)), u):
  match r:
    case M.Moved{+c, +y}:
      requeue_rel(M.asleep(c), c, i, g, p, lift(g, p, w, y), lift(g, p, v, y), u,
        step_rel(g, p, w, v, u, y, ok, lr), hi,
        pick(M.asleep(c), g, p, i, todo_of(lift(g, p, w, y)), hi, fair))

def sums_lost(p: Bool, -ws: Nat, -vs: Nat, -us: Nat, -ww: Bool, -vw: Bool, -uw: Bool, -wl: Bool, -vl: Bool, +ul: Bool,
  h: SumsPC(p, Cnt{ws, ww, wl}, Cnt{vs, vw, vl}, Cnt{us, uw, ul})) ->
    SumsPC(p, Cnt{ws, ww, True{}}, Cnt{vs, vw, True{}}, Cnt{us, uw, ul}):
  match p:
    case True{}:
      (es, r) = h
      (ew, el) = r
      (es, (ew, {==}))
    case False{}:
      (es, r) = h
      (ew, el) = r
      (es, (ew, Equal.sym(Bool, ul || True{}, True{}, or_true(ul))))

# One visit of an entry of the group, to the whole and to the group alone.
def visit_rel(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +i: Nat, +fire: Bool, +g: +List<Bool>, +p: Bool,
  w: M.Work, v: M.Work, u: M.Work, +ok: StepRel(g, p, w, v, u), +hi: Yes(has(g, p, i)),
  +cl: Yes(closed_part(g, p, part)), fair: Yes(fair_visit(cell, part, i, fire, g, w))) ->
    StepRel(g, p, M.visit(cell, part, i, fire, w), M.visit(cell, part, i, fire, v), u):
  match cell w v u:
    case None{} M.Work{+wc, +wd, +wt, +ws, +ww, +wl} M.Work{+vc, +vd, +vt, +vs, +vw, +vl} M.Work{+uc, +ud, +ut, +us, +uw, +ul}:
      (hvc, r1) = ok
      (hvt, r2) = r1
      (hvd, r3) = r2
      (huc, r4) = r3
      (hut, r5) = r4
      (hud, hs) = r5
      (hvc, (hvt,
        (Equal.trans(+List<Nat>, keep(g, p, i <> wd), i <> keep(g, p, wd), i <> vd, keep_in(g, p, i, wd, hi),
           Equal.cong(+List<Nat>, +List<Nat>, r => i <> r, keep(g, p, wd), vd, hvd)),
        (huc, (hut,
          (Equal.trans(+List<Nat>, keep(g, Bool.not(p), i <> wd), keep(g, Bool.not(p), wd), ud,
             keep_out(g, p, i, wd, hi), hud),
           sums_lost(p, ws, vs, us, ww, vw, uw, wl, vl, ul, hs)))))))
    case Some{+c} +w +v +u:
      (+hvc, rest0) = ok
      +ew = lift_base(g, p, w, cells_of(w), over_self(cells_of(w), g, p))
      +ev = lift_base(g, p, v, cells_of(w), hvc)
      %ew : StepRel(g, p, M.settle(i, M.update(part, c, fire, _)), M.settle(i, M.update(part, c, fire, v)), u)
      %ev : StepRel(g, p, M.settle(i, M.update(part, c, fire, lift(g, p, w, blank(cells_of(w))))), M.settle(i, M.update(part, c, fire, _)), u)
      %update_lift(part, c, fire, g, p, w, blank(cells_of(w)), cl) :
        StepRel(g, p, M.settle(i, _), M.settle(i, M.update(part, c, fire, lift(g, p, v, blank(cells_of(w))))), u)
      %update_lift(part, c, fire, g, p, v, blank(cells_of(w)), cl) :
        StepRel(g, p, M.settle(i, liftV(g, p, w, M.update(part, c, fire, blank(cells_of(w))))), M.settle(i, _), u)
      settle_rel(i, M.update(part, c, fire, blank(cells_of(w))), g, p, w, v, u, ok, hi,
        len_update(part, c, fire, blank(cells_of(w)), len(cells_of(w)), {==}),
        (%Equal.sym(M.Moved, liftV(g, p, w, M.update(part, c, fire, blank(cells_of(w)))),
            M.update(part, c, fire, lift(g, p, w, blank(cells_of(w)))),
            update_lift(part, c, fire, g, p, w, blank(cells_of(w)), cl)) : Yes(fair_moved(g, i, _));
         %Equal.sym(M.Work, lift(g, p, w, blank(cells_of(w))), w, ew) : Yes(fair_moved(g, i, M.update(part, c, fire, _)));
         fair))

# One pass of the loop: the first entry visited.
def step1(+parts: +List<M.Part>, +fire: Bool, w: M.Work) -> M.Work:
  match w:
    case M.Work{c, d, Nil{}, s, wr, l}:
      M.Work{c, d, Nil{}, s, wr, l}
    case M.Work{+c, d, Con{+i, r}, s, wr, l}:
      M.visit(List.get(&2, M.Cell, c, i), List.get(&2, M.Part, parts, i), i, fire, M.Work{c, d, r, s, wr, l})

def run_nil0(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, +c: +List<M.Cell>, +d: +List<Nat>, +s: Nat, +wr: Bool, +l: Bool) ->
    {M.run(fuel, parts, fire, M.Work{c, d, Nil{}, s, wr, l}) == M.Work{c, d, Nil{}, s, wr, l} : M.Work}:
  match fuel:
    case 0n:
      {==}
    case 1n+f:
      {==}

def run_nil(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, w: M.Work, e: {todo_of(w) == Nil{} : +List<Nat>}) ->
    {M.run(fuel, parts, fire, w) == w : M.Work}:
  match w:
    case M.Work{+c, +d, +t, +s, +wr, +l}:
      %Equal.sym(+List<Nat>, t, Nil{}, e) : {M.run(fuel, parts, fire, M.Work{c, d, _, s, wr, l}) == M.Work{c, d, _, s, wr, l} : M.Work}
      run_nil0(fuel, parts, fire, c, d, s, wr, l)

def run_one(fv: Nat, +f: Nat, +parts: +List<M.Part>, +fire: Bool, w: M.Work, +i: Nat, +r: +List<Nat>,
  e: {todo_of(w) == i <> r : +List<Nat>}, lv: Yes(le(1n+f, fv))) ->
    M.Both(Yes(le(f, A.pred(fv))), {M.run(A.pred(fv), parts, fire, step1(parts, fire, w)) == M.run(fv, parts, fire, w) : M.Work}):
  match fv w:
    case 0n w:
      Empty.absurd(M.Both(Yes(le(f, 0n)), {M.run(0n, parts, fire, step1(parts, fire, w)) == M.run(0n, parts, fire, w) : M.Work}),
        true_not_false(Equal.sym(Bool, False{}, True{}, lv)))
    case 1n+k M.Work{+c, +d, +t, +s, +wr, +l}:
      %Equal.sym(+List<Nat>, t, i <> r, e) :
        M.Both(Yes(le(f, k)), {M.run(k, parts, fire, step1(parts, fire, M.Work{c, d, _, s, wr, l})) ==
          M.run(1n+k, parts, fire, M.Work{c, d, _, s, wr, l}) : M.Work})
      (lv, {==})

# The group's side of one pass on an entry of the group.
def pop_side(+p: Bool, +f: Nat, +fv: Nat, +parts: +List<M.Part>, +fire: Bool, +g: +List<Bool>, +i: Nat, +rest: +List<Nat>,
  +wc: +List<M.Cell>, +wd: +List<Nat>, +ws: Nat, +ww: Bool, +wl: Bool, v: M.Work, u: M.Work,
  ok: StepRel(g, p, M.Work{wc, wd, i <> rest, ws, ww, wl}, v, u), +hi: Yes(has(g, p, i)), lv: Yes(le(1n+f, fv)),
  cl: Yes(closed(g, p, parts)),
  fair: Yes(fair_visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, g, M.Work{wc, wd, rest, ws, ww, wl}))) ->
    M.Both(StepRel(g, p, M.visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, M.Work{wc, wd, rest, ws, ww, wl}),
        step1(parts, fire, v), u),
      M.Both(Yes(le(f, A.pred(fv))), {M.run(A.pred(fv), parts, fire, step1(parts, fire, v)) == M.run(fv, parts, fire, v) : M.Work})):
  match v:
    case M.Work{+vc, +vd, +vt, +vs, +vw, +vl}:
      (+hvc, r1) = ok
      (+hvt, r2) = r1
      (hvd, r3) = r2
      (huc, r4) = r3
      (hut, r5) = r4
      (hud, hs) = r5
      +et = Equal.trans(+List<Nat>, i <> keep(g, p, rest), keep(g, p, i <> rest), vt,
        Equal.sym(+List<Nat>, keep(g, p, i <> rest), i <> keep(g, p, rest), keep_in(g, p, i, rest, hi)), hvt)
      +eg = Equal.trans(Maybe<&2, M.Cell>, List.get(&2, M.Cell, wc, i), List.get(&2, M.Cell, over(wc, g, p, vc), i),
        List.get(&2, M.Cell, vc, i),
        Equal.sym(Maybe<&2, M.Cell>, List.get(&2, M.Cell, over(wc, g, p, vc), i), List.get(&2, M.Cell, wc, i),
          get_over(wc, g, p, vc, i, hi)),
        Equal.cong(+List<M.Cell>, Maybe<&2, M.Cell>, r => List.get(&2, M.Cell, r, i), over(wc, g, p, vc), vc, hvc))
      %et : M.Both(StepRel(g, p, M.visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire,
          M.Work{wc, wd, rest, ws, ww, wl}), step1(parts, fire, M.Work{vc, vd, _, vs, vw, vl}), u),
        M.Both(Yes(le(f, A.pred(fv))), {M.run(A.pred(fv), parts, fire, step1(parts, fire, M.Work{vc, vd, _, vs, vw, vl})) ==
          M.run(fv, parts, fire, M.Work{vc, vd, _, vs, vw, vl}) : M.Work}))
      %eg : M.Both(StepRel(g, p, M.visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire,
          M.Work{wc, wd, rest, ws, ww, wl}), M.visit(_, List.get(&2, M.Part, parts, i), i, fire,
          M.Work{vc, vd, keep(g, p, rest), vs, vw, vl}), u),
        M.Both(Yes(le(f, A.pred(fv))), {M.run(A.pred(fv), parts, fire, step1(parts, fire, M.Work{vc, vd, i <> keep(g, p, rest), vs, vw, vl})) ==
          M.run(fv, parts, fire, M.Work{vc, vd, i <> keep(g, p, rest), vs, vw, vl}) : M.Work}))
      (visit_rel(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, g, p,
         M.Work{wc, wd, rest, ws, ww, wl}, M.Work{vc, vd, keep(g, p, rest), vs, vw, vl}, u,
         (hvc, ({==}, (hvd, (huc,
           (Equal.trans(+List<Nat>, keep(g, Bool.not(p), rest), keep(g, Bool.not(p), i <> rest), todo_of(u),
              Equal.sym(+List<Nat>, keep(g, Bool.not(p), i <> rest), keep(g, Bool.not(p), rest), keep_out(g, p, i, rest, hi)), hut),
            (hud, hs)))))),
         hi, closed_get(parts, g, g, p, i, cl, hi), fair),
       run_one(fv, f, parts, fire, M.Work{vc, vd, i <> keep(g, p, rest), vs, vw, vl}, i, keep(g, p, rest), {==}, lv))

def nfuel(hb: Bool, n: Nat) -> Nat:
  match hb:
    case True{}:
      A.pred(n)
    case False{}:
      n

def nwork(hb: Bool, +parts: +List<M.Part>, +fire: Bool, w: M.Work) -> M.Work:
  match hb:
    case True{}:
      step1(parts, fire, w)
    case False{}:
      w

def RunRel(+g: +List<Bool>, +parts: +List<M.Part>, +fire: Bool, +hb: Bool, +f: Nat, +fa: Nat, +fb: Nat,
  +w: M.Work, +a: M.Work, +b: M.Work) -> Data:
  M.Both(Rel(g, w, nwork(hb, parts, fire, a), nwork(Bool.not(hb), parts, fire, b)),
  M.Both(Yes(le(f, nfuel(hb, fa))),
  M.Both(Yes(le(f, nfuel(Bool.not(hb), fb))),
  M.Both({M.run(nfuel(hb, fa), parts, fire, nwork(hb, parts, fire, a)) == M.run(fa, parts, fire, a) : M.Work},
    {M.run(nfuel(Bool.not(hb), fb), parts, fire, nwork(Bool.not(hb), parts, fire, b)) == M.run(fb, parts, fire, b) : M.Work}))))

def pack_t(-S: Data, -L: Data, -E: Data, -X: Data, -Y: Data, x: X, y: Y, sr: M.Both(S, M.Both(L, E))) ->
    M.Both(S, M.Both(L, M.Both(X, M.Both(E, Y)))):
  (s1, s2) = sr
  (l, e) = s2
  (s1, (l, (x, (e, y))))

def pack_f(-S: Data, -S2: Data, -L: Data, -E: Data, -X: Data, -Y: Data, k: S -> S2, x: X, y: Y, sr: M.Both(S, M.Both(L, E))) ->
    M.Both(S2, M.Both(X, M.Both(L, M.Both(Y, E)))):
  (s1, s2) = sr
  (l, e) = s2
  (k(s1), (x, (l, (y, e))))

def other_side(+g: +List<Bool>, +i: Nat, e: {has(g, True{}, i) == False{} : Bool}) -> Yes(has(g, False{}, i)):
  %has_flip(g, True{}, i) : {_ == True{} : Bool}
  %Equal.sym(Bool, has(g, True{}, i), False{}, e) : {Bool.not(_) == True{} : Bool}
  {==}

# One pass of the whole, on whichever side its entry is.
def pop_rel(+g: +List<Bool>, +i: Nat, hb: Bool, +e: {has(g, True{}, i) == hb : Bool}, +f: Nat, +fa: Nat, +fb: Nat,
  +parts: +List<M.Part>, +fire: Bool, +rest: +List<Nat>, +wc: +List<M.Cell>, +wd: +List<Nat>, +ws: Nat, +ww: Bool, +wl: Bool,
  +a: M.Work, +b: M.Work, rel: Rel(g, M.Work{wc, wd, i <> rest, ws, ww, wl}, a, b),
  fair: Yes(fair_visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, g, M.Work{wc, wd, rest, ws, ww, wl})),
  la: Yes(le(1n+f, fa)), lb: Yes(le(1n+f, fb)), ct: Yes(closed(g, True{}, parts)), cf: Yes(closed(g, False{}, parts))) ->
    RunRel(g, parts, fire, hb, f, fa, fb,
      M.visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, M.Work{wc, wd, rest, ws, ww, wl}), a, b):
  match hb:
    case True{}:
      pack_t(
        StepRel(g, True{}, M.visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, M.Work{wc, wd, rest, ws, ww, wl}),
          step1(parts, fire, a), b),
        Yes(le(f, A.pred(fa))),
        {M.run(A.pred(fa), parts, fire, step1(parts, fire, a)) == M.run(fa, parts, fire, a) : M.Work},
        Yes(le(f, fb)), {M.run(fb, parts, fire, b) == M.run(fb, parts, fire, b) : M.Work},
        le_down(f, fb, lb), {==},
        pop_side(True{}, f, fa, parts, fire, g, i, rest, wc, wd, ws, ww, wl, a, b, rel, e, la, ct, fair))
    case False{}:
      +hi = other_side(g, i, e)
      +V = M.visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, M.Work{wc, wd, rest, ws, ww, wl})
      pack_f(
        StepRel(g, False{}, V, step1(parts, fire, b), a),
        Rel(g, V, a, step1(parts, fire, b)),
        Yes(le(f, A.pred(fb))),
        {M.run(A.pred(fb), parts, fire, step1(parts, fire, b)) == M.run(fb, parts, fire, b) : M.Work},
        Yes(le(f, fa)), {M.run(fa, parts, fire, a) == M.run(fa, parts, fire, a) : M.Work},
        r => unturn(g, V, a, step1(parts, fire, b), r),
        le_down(f, fa, la), {==},
        pop_side(False{}, f, fb, parts, fire, g, i, rest, wc, wd, ws, ww, wl, b, a,
          turn(g, M.Work{wc, wd, i <> rest, ws, ww, wl}, a, b, rel), hi, lb, cf, fair))

def idle(+fa: Nat, +fb: Nat, +parts: +List<M.Part>, +fire: Bool, +g: +List<Bool>, +c: +List<M.Cell>, +d: +List<Nat>, +s: Nat,
  +wr: Bool, +l: Bool, +a: M.Work, +b: M.Work, +rel: Rel(g, M.Work{c, d, Nil{}, s, wr, l}, a, b)) ->
    Rel(g, M.Work{c, d, Nil{}, s, wr, l}, M.run(fa, parts, fire, a), M.run(fb, parts, fire, b)):
  (r1, r2) = rel
  (hat, r3) = r2
  (r4, r5) = r3
  (r6, r7) = r5
  (hbt, r8) = r7
  %Equal.sym(M.Work, M.run(fa, parts, fire, a), a, run_nil(fa, parts, fire, a, Equal.sym(+List<Nat>, Nil{}, todo_of(a), hat))) :
    Rel(g, M.Work{c, d, Nil{}, s, wr, l}, _, M.run(fb, parts, fire, b))
  %Equal.sym(M.Work, M.run(fb, parts, fire, b), b, run_nil(fb, parts, fire, b, Equal.sym(+List<Nat>, Nil{}, todo_of(b), hbt))) :
    Rel(g, M.Work{c, d, Nil{}, s, wr, l}, a, _)
  rel

def finish_step(+g: +List<Bool>, +parts: +List<M.Part>, +fire: Bool, +hb: Bool, +f: Nat, +fa: Nat, +fb: Nat,
  +v: M.Work, +a: M.Work, +b: M.Work, pr: RunRel(g, parts, fire, hb, f, fa, fb, v, a, b),
  k: Rel(g, v, nwork(hb, parts, fire, a), nwork(Bool.not(hb), parts, fire, b)) -> Yes(le(f, nfuel(hb, fa))) ->
    Yes(le(f, nfuel(Bool.not(hb), fb))) ->
    Rel(g, M.run(f, parts, fire, v), M.run(nfuel(hb, fa), parts, fire, nwork(hb, parts, fire, a)),
      M.run(nfuel(Bool.not(hb), fb), parts, fire, nwork(Bool.not(hb), parts, fire, b)))) ->
    Rel(g, M.run(f, parts, fire, v), M.run(fa, parts, fire, a), M.run(fb, parts, fire, b)):
  (r, p1) = pr
  (x, p2) = p1
  (y, p3) = p2
  (eqa, eqb) = p3
  %eqa : Rel(g, M.run(f, parts, fire, v), _, M.run(fb, parts, fire, b))
  %eqb : Rel(g, M.run(f, parts, fire, v), M.run(nfuel(hb, fa), parts, fire, nwork(hb, parts, fire, a)), _)
  k(r, x, y)

# The loop of the whole, if fair, is the loops of its groups alone.
def run_rel(fuel: Nat, +fa: Nat, +fb: Nat, +parts: +List<M.Part>, +fire: Bool, +g: +List<Bool>, w: M.Work, +a: M.Work, +b: M.Work,
  +rel: Rel(g, w, a, b), +fair: Yes(fair_run(fuel, parts, fire, g, w)), la: Yes(le(fuel, fa)), lb: Yes(le(fuel, fb)),
  +ct: Yes(closed(g, True{}, parts)), +cf: Yes(closed(g, False{}, parts))) ->
    Rel(g, M.run(fuel, parts, fire, w), M.run(fa, parts, fire, a), M.run(fb, parts, fire, b)):
  match fuel w:
    case 0n M.Work{+c, +d, Nil{}, +s, +wr, +l}:
      idle(fa, fb, parts, fire, g, c, d, s, wr, l, a, b, rel)
    case 0n M.Work{c, d, Con{i, t}, s, wr, l}:
      Empty.absurd(Rel(g, M.run(0n, parts, fire, M.Work{c, d, Con{i, t}, s, wr, l}), M.run(fa, parts, fire, a), M.run(fb, parts, fire, b)),
        true_not_false(Equal.sym(Bool, False{}, True{}, fair)))
    case 1n+f M.Work{+c, +d, Nil{}, +s, +wr, +l}:
      idle(fa, fb, parts, fire, g, c, d, s, wr, l, a, b, rel)
    case 1n++f M.Work{+wc, +wd, Con{+i, +rest}, +ws, +ww, +wl}:
      +V = M.visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, M.Work{wc, wd, rest, ws, ww, wl})
      +hb = has(g, True{}, i)
      finish_step(g, parts, fire, hb, f, fa, fb, V, a, b,
        pop_rel(g, i, hb, {==}, f, fa, fb, parts, fire, rest, wc, wd, ws, ww, wl, a, b, rel,
          M.left(fair_visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, g, M.Work{wc, wd, rest, ws, ww, wl}),
            fair_run(f, parts, fire, g, V), fair), la, lb, ct, cf),
        r => x => y => run_rel(f, nfuel(hb, fa), nfuel(Bool.not(hb), fb), parts, fire, g, V,
          nwork(hb, parts, fire, a), nwork(Bool.not(hb), parts, fire, b), r,
          M.right(fair_visit(List.get(&2, M.Cell, wc, i), List.get(&2, M.Part, parts, i), i, fire, g, M.Work{wc, wd, rest, ws, ww, wl}),
            fair_run(f, parts, fire, g, V), fair), x, y, ct, cf))

# ---- Ports.tick: feeds ----

# A feed belongs to the side of the belt it fills. A feed with no belt places
# nothing; it goes with side False, as cells beyond the mask do.
def feed_has(+g: +List<Bool>, +p: Bool, f: P.Feed) -> Bool:
  match f:
    case P.Feed{Some{k}, s, it, r}:
      has(g, p, k)
    case P.Feed{None{}, s, it, r}:
      M.same_bool(False{}, p)

def kfeeds.put(b: Bool, f: P.Feed, rest: +List<P.Feed>) -> +List<P.Feed>:
  match b:
    case True{}:
      f <> rest
    case False{}:
      rest

def kfeeds(+g: +List<Bool>, +p: Bool, fs: +List<P.Feed>) -> +List<P.Feed>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{+f, t}:
      kfeeds.put(feed_has(g, p, f), f, kfeeds(g, p, t))

# The backlogs of the side's feeds, in their order.
def klevels(+g: +List<Bool>, +p: Bool, fs: +List<P.Feed>, +ls: +List<Nat>) -> +List<Nat>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{+f, t}:
      keep.put(feed_has(g, p, f), P.head0(ls), klevels(g, p, t, P.tail0(ls)))

def same_flip(b: Bool, p: Bool) -> {Bool.not(M.same_bool(b, p)) == M.same_bool(b, Bool.not(p)) : Bool}:
  flip(b, p)

def feed_flip(+g: +List<Bool>, +p: Bool, f: P.Feed) -> {Bool.not(feed_has(g, p, f)) == feed_has(g, Bool.not(p), f) : Bool}:
  match f:
    case P.Feed{Some{k}, s, it, r}:
      has_flip(g, p, k)
    case P.Feed{None{}, s, it, r}:
      flip(False{}, p)

def feed_other(+g: +List<Bool>, +p: Bool, +f: P.Feed, h: Yes(feed_has(g, p, f))) -> No(feed_has(g, Bool.not(p), f)):
  %feed_flip(g, p, f) : {_ == False{} : Bool}
  %Equal.sym(Bool, feed_has(g, p, f), True{}, h) : {Bool.not(_) == False{} : Bool}
  {==}

def feed_side(+g: +List<Bool>, +f: P.Feed, e: {feed_has(g, True{}, f) == False{} : Bool}) -> Yes(feed_has(g, False{}, f)):
  %feed_flip(g, True{}, f) : {_ == True{} : Bool}
  %Equal.sym(Bool, feed_has(g, True{}, f), False{}, e) : {Bool.not(_) == True{} : Bool}
  {==}

def pfill_go_lift(n: Nat, +port: Nat, +side: Bool, +unit: Nat, +item: M.Item, f: M.Fill, +g: +List<Bool>, +p: Bool, +w: M.Work,
  +ok: Yes(has(g, p, port))) ->
    {liftF(g, p, w, P.fill.go(n, port, side, unit, item, f)) == P.fill.go(n, port, side, unit, item, liftF(g, p, w, f)) : M.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+r:
      match f:
        case M.Fill{+level, +count, +x}:
          %exits_lift(Nat.is_le(unit, level), M.Into{port, side}, item, g, p, w, x, ok) :
            {liftF(g, p, w, P.fill.go(1n+r, port, side, unit, item, M.Fill{level, count, x})) ==
              P.fill.go(r, port, side, unit, item, M.fed(_, level, unit, count, lift(g, p, w, x))) : M.Fill}
          %fed_lift(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, x), level, unit, count, g, p, w, x) :
            {liftF(g, p, w, P.fill.go(1n+r, port, side, unit, item, M.Fill{level, count, x})) ==
              P.fill.go(r, port, side, unit, item, _) : M.Fill}
          pfill_go_lift(r, port, side, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, x), level, unit, count, x), g, p, w, ok)

def pfill_lift(f: P.Feed, +level: Nat, +g: +List<Bool>, +p: Bool, +w: M.Work, +x: M.Work, +ok: Yes(feed_has(g, p, f))) ->
    {liftF(g, p, w, P.fill(f, level, x)) == P.fill(f, level, lift(g, p, w, x)) : M.Fill}:
  match f:
    case P.Feed{Some{+i}, +side, +item, +rate}:
      %pfill_go_lift(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}, g, p, w, ok) :
        {liftF(g, p, w, P.fill(P.Feed{Some{i}, side, item, rate}, level, x)) == M.capped(Rate.den(rate), _) : M.Fill}
      capped_lift(Rate.den(rate), P.fill.go(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}),
        g, p, w)
    case P.Feed{None{}, side, item, +rate}:
      capped_lift(Rate.den(rate), M.Fill{Nat.add(Rate.num(rate), level), 0n, x}, g, p, w)

def len_pfill_go(r: Nat, +port: Nat, +side: Bool, +unit: Nat, +item: M.Item, f: M.Fill, -n: Nat, +h: LenF(f, n)) ->
    LenF(P.fill.go(r, port, side, unit, item, f), n):
  match r:
    case 0n:
      h
    case 1n+q:
      match f:
        case M.Fill{+level, +count, +x}:
          len_pfill_go(q, port, side, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, x), level, unit, count, x), n,
            len_fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, x), level, unit, count, x, n, h,
              len_exits(Nat.is_le(unit, level), M.Into{port, side}, item, x, n, h)))

def len_pfill(f: P.Feed, +level: Nat, +x: M.Work, -n: Nat, e: {lenw(x) == n : Nat}) -> LenF(P.fill(f, level, x), n):
  match f:
    case P.Feed{Some{+i}, +side, +item, +rate}:
      len_capped(Rate.den(rate), P.fill.go(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}), n,
        len_pfill_go(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, x}, n, e))
    case P.Feed{None{}, side, item, +rate}:
      e

def FillRel(+g: +List<Bool>, +p: Bool, +fw: M.Fill, +fv: M.Fill, +u: M.Work) -> Data:
  M.Both(StepRel(g, p, work_of(fw), work_of(fv), u),
    M.Both({level_of(fw) == level_of(fv) : Nat}, {count_of(fw) == count_of(fv) : Nat}))

def fill_r(r: M.Fill, +g: +List<Bool>, +p: Bool, +w: M.Work, +v: M.Work, +u: M.Work, ok: StepRel(g, p, w, v, u),
  lr: LenF(r, lenw(w))) -> FillRel(g, p, liftF(g, p, w, r), liftF(g, p, v, r), u):
  match r:
    case M.Fill{l, c, +y}:
      (step_rel(g, p, w, v, u, y, ok, lr), ({==}, {==}))

# A feed of the side, in the whole and in the side alone.
def fill_step(+f: P.Feed, +lvl: Nat, +g: +List<Bool>, +p: Bool, +w: M.Work, +v: M.Work, +u: M.Work,
  +ok: StepRel(g, p, w, v, u), +fh: Yes(feed_has(g, p, f))) -> FillRel(g, p, P.fill(f, lvl, w), P.fill(f, lvl, v), u):
  (+hvc, rest0) = ok
  +ew = lift_base(g, p, w, cells_of(w), over_self(cells_of(w), g, p))
  +ev = lift_base(g, p, v, cells_of(w), hvc)
  %ew : FillRel(g, p, P.fill(f, lvl, _), P.fill(f, lvl, v), u)
  %ev : FillRel(g, p, P.fill(f, lvl, lift(g, p, w, blank(cells_of(w)))), P.fill(f, lvl, _), u)
  %pfill_lift(f, lvl, g, p, w, blank(cells_of(w)), fh) : FillRel(g, p, _, P.fill(f, lvl, lift(g, p, v, blank(cells_of(w)))), u)
  %pfill_lift(f, lvl, g, p, v, blank(cells_of(w)), fh) : FillRel(g, p, liftF(g, p, w, P.fill(f, lvl, blank(cells_of(w)))), _, u)
  fill_r(P.fill(f, lvl, blank(cells_of(w))), g, p, w, v, u, ok, len_pfill(f, lvl, blank(cells_of(w)), len(cells_of(w)), {==}))

# ---- Ports.tick: the feeds in turn ----

def plevels(p: P.Pour) -> +List<Nat>:
  match p:
    case P.Pour{l, c, s, w}:
      l

def pcoal(p: P.Pour) -> Nat:
  match p:
    case P.Pour{l, c, s, w}:
      c

def psand(p: P.Pour) -> Nat:
  match p:
    case P.Pour{l, c, s, w}:
      s

def is_coal(i: M.Item) -> Bool:
  match i:
    case M.Coal{}:
      True{}
    case o:
      False{}

def is_sand(i: M.Item) -> Bool:
  match i:
    case M.Sand{}:
      True{}
    case o:
      False{}

def addk(sel: Bool, k: Nat, c: Nat) -> Nat:
  match sel:
    case True{}:
      P.plus(k, c)
    case False{}:
      c

def absorb_eq(f: M.Fill, acc: P.Pour, item: M.Item) ->
    {P.absorb(f, acc, item) == P.Pour{app(plevels(acc), [level_of(f)]), addk(is_coal(item), count_of(f), pcoal(acc)),
      addk(is_sand(item), count_of(f), psand(acc)), work_of(f)} : P.Pour}:
  match f acc item:
    case M.Fill{l, c, w} P.Pour{ls, co, sa, old} M.Coal{}:
      {==}
    case M.Fill{l, c, w} P.Pour{ls, co, sa, old} M.Sand{}:
      {==}
    case M.Fill{l, c, w} P.Pour{ls, co, sa, old} M.Silicon{}:
      {==}

def plus_assoc(+a: Nat, +b: Nat, c: Nat) -> {P.plus(a, P.plus(b, c)) == P.plus(P.plus(a, b), c) : Nat}:
  match c:
    case 0n:
      {==}
    case 1n++x:
      A.succ_cong(P.plus(a, P.plus(b, x)), P.plus(P.plus(a, b), x), plus_assoc(a, b, x))

def plus_zl(a: Nat) -> {P.plus(0n, a) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++x:
      A.succ_cong(P.plus(0n, x), x, plus_zl(x))

def plus_sl(+a: Nat, b: Nat) -> {P.plus(1n+a, b) == 1n+P.plus(a, b) : Nat}:
  match b:
    case 0n:
      {==}
    case 1n++x:
      A.succ_cong(P.plus(1n+a, x), 1n+P.plus(a, x), plus_sl(a, x))

def plus_comm(+a: Nat, b: Nat) -> {P.plus(a, b) == P.plus(b, a) : Nat}:
  match b:
    case 0n:
      Equal.sym(Nat, P.plus(0n, a), a, plus_zl(a))
    case 1n++x:
      Equal.trans(Nat, 1n+P.plus(a, x), 1n+P.plus(x, a), P.plus(1n+x, a),
        A.succ_cong(P.plus(a, x), P.plus(x, a), plus_comm(a, x)),
        Equal.sym(Nat, P.plus(1n+x, a), 1n+P.plus(x, a), plus_sl(x, a)))

def plus_swap(+k: Nat, +a: Nat, +b: Nat) -> {P.plus(k, P.plus(a, b)) == P.plus(a, P.plus(k, b)) : Nat}:
  Equal.trans(Nat, P.plus(k, P.plus(a, b)), P.plus(P.plus(k, a), b), P.plus(a, P.plus(k, b)),
    plus_assoc(k, a, b),
    Equal.trans(Nat, P.plus(P.plus(k, a), b), P.plus(P.plus(a, k), b), P.plus(a, P.plus(k, b)),
      Equal.cong(Nat, Nat, x => P.plus(x, b), P.plus(k, a), P.plus(a, k), plus_comm(k, a)),
      Equal.sym(Nat, P.plus(a, P.plus(k, b)), P.plus(P.plus(a, k), b), plus_assoc(a, k, b))))

def addk_t(sel: Bool, +k: Nat, +cw: Nat, +ca: Nat, +cb: Nat, e: {cw == P.plus(ca, cb) : Nat}) ->
    {addk(sel, k, cw) == P.plus(addk(sel, k, ca), cb) : Nat}:
  match sel:
    case True{}:
      Equal.trans(Nat, P.plus(k, cw), P.plus(k, P.plus(ca, cb)), P.plus(P.plus(k, ca), cb),
        Equal.cong(Nat, Nat, x => P.plus(k, x), cw, P.plus(ca, cb), e), plus_assoc(k, ca, cb))
    case False{}:
      e

def addk_f(sel: Bool, +k: Nat, +cw: Nat, +ca: Nat, +cb: Nat, e: {cw == P.plus(ca, cb) : Nat}) ->
    {addk(sel, k, cw) == P.plus(ca, addk(sel, k, cb)) : Nat}:
  match sel:
    case True{}:
      Equal.trans(Nat, P.plus(k, cw), P.plus(k, P.plus(ca, cb)), P.plus(ca, P.plus(k, cb)),
        Equal.cong(Nat, Nat, x => P.plus(k, x), cw, P.plus(ca, cb), e), plus_swap(k, ca, cb))
    case False{}:
      e

def lenN(xs: +List<Nat>) -> Nat:
  List.length(&2, Nat, xs)

def lenP(fs: +List<P.Feed>) -> Nat:
  List.length(&2, P.Feed, fs)

def appP(fs: +List<P.Feed>, gs: +List<P.Feed>) -> +List<P.Feed>:
  List.append(&2, P.Feed, fs, gs)

def len_snoc_n(xs: +List<Nat>, +y: Nat) -> {lenN(app(xs, [y])) == 1n+lenN(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +t}:
      A.succ_cong(lenN(app(t, [y])), 1n+lenN(t), len_snoc_n(t, y))

def len_snoc_f(fs: +List<P.Feed>, +y: P.Feed) -> {lenP(appP(fs, [y])) == 1n+lenP(fs) : Nat}:
  match fs:
    case Nil{}:
      {==}
    case Con{x, +t}:
      A.succ_cong(lenP(appP(t, [y])), 1n+lenP(t), len_snoc_f(t, y))

def appP_nil(fs: +List<P.Feed>) -> {appP(fs, Nil{}) == fs : +List<P.Feed>}:
  match fs:
    case Nil{}:
      {==}
    case Con{+x, +t}:
      Equal.cong(+List<P.Feed>, +List<P.Feed>, r => x <> r, appP(t, Nil{}), t, appP_nil(t))

def appP_snoc(d: +List<P.Feed>, +f: P.Feed, +r: +List<P.Feed>) -> {appP(appP(d, [f]), r) == appP(d, f <> r) : +List<P.Feed>}:
  match d:
    case Nil{}:
      {==}
    case Con{+x, +t}:
      Equal.cong(+List<P.Feed>, +List<P.Feed>, z => x <> z, appP(appP(t, [f]), r), appP(t, f <> r), appP_snoc(t, f, r))

def kl_snoc(+g: +List<Bool>, +p: Bool, done: +List<P.Feed>, +f: P.Feed, lw: +List<Nat>, +l: Nat,
  e: {lenN(lw) == lenP(done) : Nat}) ->
    {klevels(g, p, appP(done, [f]), app(lw, [l])) == app(klevels(g, p, done, lw), keep.put(feed_has(g, p, f), l, Nil{})) : +List<Nat>}:
  match done lw:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{x, t}:
      Empty.absurd({klevels(g, p, appP(Nil{}, [f]), app(x <> t, [l])) ==
        app(klevels(g, p, Nil{}, x <> t), keep.put(feed_has(g, p, f), l, Nil{})) : +List<Nat>}, A.succ_zero(lenN(t), e))
    case Con{d, ds} Nil{}:
      Empty.absurd({klevels(g, p, appP(d <> ds, [f]), app(Nil{}, [l])) ==
        app(klevels(g, p, d <> ds, Nil{}), keep.put(feed_has(g, p, f), l, Nil{})) : +List<Nat>}, A.zero_succ(lenP(ds), e))
    case Con{+d, +ds} Con{+x, +xs}:
      Equal.trans(+List<Nat>, keep.put(feed_has(g, p, d), x, klevels(g, p, appP(ds, [f]), app(xs, [l]))),
        keep.put(feed_has(g, p, d), x, app(klevels(g, p, ds, xs), keep.put(feed_has(g, p, f), l, Nil{}))),
        app(keep.put(feed_has(g, p, d), x, klevels(g, p, ds, xs)), keep.put(feed_has(g, p, f), l, Nil{})),
        Equal.cong(+List<Nat>, +List<Nat>, r => keep.put(feed_has(g, p, d), x, r),
          klevels(g, p, appP(ds, [f]), app(xs, [l])), app(klevels(g, p, ds, xs), keep.put(feed_has(g, p, f), l, Nil{})),
          kl_snoc(g, p, ds, f, xs, l, A.succ_inj(lenN(xs), lenP(ds), e))),
        put_app(feed_has(g, p, d), x, klevels(g, p, ds, xs), keep.put(feed_has(g, p, f), l, Nil{})))

# The feeds done so far: the work related, each side's backlogs those of its
# feeds, coal and sand placed adding up.
def AccRel(+g: +List<Bool>, +done: +List<P.Feed>, +pw: P.Pour, +pa: P.Pour, +pb: P.Pour) -> Data:
  M.Both(Rel(g, P.work_of(pw), P.work_of(pa), P.work_of(pb)),
  M.Both({plevels(pa) == klevels(g, True{}, done, plevels(pw)) : +List<Nat>},
  M.Both({plevels(pb) == klevels(g, False{}, done, plevels(pw)) : +List<Nat>},
  M.Both({lenN(plevels(pw)) == lenP(done) : Nat},
  M.Both({pcoal(pw) == P.plus(pcoal(pa), pcoal(pb)) : Nat},
    {psand(pw) == P.plus(psand(pa), psand(pb)) : Nat})))))

def lev_in(+g: +List<Bool>, +p: Bool, +done: +List<P.Feed>, +f: P.Feed, +lw: +List<Nat>, +la: +List<Nat>, +lfw: Nat, +lfa: Nat,
  hl: {la == klevels(g, p, done, lw) : +List<Nat>}, el: {lfw == lfa : Nat}, hlen: {lenN(lw) == lenP(done) : Nat},
  fh: Yes(feed_has(g, p, f))) ->
    {app(la, [lfa]) == klevels(g, p, appP(done, [f]), app(lw, [lfw])) : +List<Nat>}:
  %Equal.sym(+List<Nat>, klevels(g, p, appP(done, [f]), app(lw, [lfw])),
      app(klevels(g, p, done, lw), keep.put(feed_has(g, p, f), lfw, Nil{})), kl_snoc(g, p, done, f, lw, lfw, hlen)) :
    {app(la, [lfa]) == _ : +List<Nat>}
  %Equal.sym(Bool, feed_has(g, p, f), True{}, fh) : {app(la, [lfa]) == app(klevels(g, p, done, lw), keep.put(_, lfw, Nil{})) : +List<Nat>}
  %Equal.sym(+List<Nat>, la, klevels(g, p, done, lw), hl) : {app(_, [lfa]) == app(klevels(g, p, done, lw), [lfw]) : +List<Nat>}
  %el : {app(klevels(g, p, done, lw), [_]) == app(klevels(g, p, done, lw), [lfw]) : +List<Nat>}
  {==}

def lev_out(+g: +List<Bool>, +p: Bool, +done: +List<P.Feed>, +f: P.Feed, +lw: +List<Nat>, +lb: +List<Nat>, +lfw: Nat,
  hl: {lb == klevels(g, p, done, lw) : +List<Nat>}, hlen: {lenN(lw) == lenP(done) : Nat}, fh: No(feed_has(g, p, f))) ->
    {lb == klevels(g, p, appP(done, [f]), app(lw, [lfw])) : +List<Nat>}:
  %Equal.sym(+List<Nat>, klevels(g, p, appP(done, [f]), app(lw, [lfw])),
      app(klevels(g, p, done, lw), keep.put(feed_has(g, p, f), lfw, Nil{})), kl_snoc(g, p, done, f, lw, lfw, hlen)) :
    {lb == _ : +List<Nat>}
  %Equal.sym(Bool, feed_has(g, p, f), False{}, fh) : {lb == app(klevels(g, p, done, lw), keep.put(_, lfw, Nil{})) : +List<Nat>}
  %Equal.sym(+List<Nat>, app(klevels(g, p, done, lw), Nil{}), klevels(g, p, done, lw), app_nil(klevels(g, p, done, lw))) :
    {lb == _ : +List<Nat>}
  hl

def len_step(+done: +List<P.Feed>, +f: P.Feed, +lw: +List<Nat>, +l: Nat, hlen: {lenN(lw) == lenP(done) : Nat}) ->
    {lenN(app(lw, [l])) == lenP(appP(done, [f])) : Nat}:
  Equal.trans(Nat, lenN(app(lw, [l])), 1n+lenN(lw), lenP(appP(done, [f])), len_snoc_n(lw, l),
    Equal.trans(Nat, 1n+lenN(lw), 1n+lenP(done), lenP(appP(done, [f])), A.succ_cong(lenN(lw), lenP(done), hlen),
      Equal.sym(Nat, lenP(appP(done, [f])), 1n+lenP(done), len_snoc_f(done, f))))

# A feed of side True.
def acc_t(+g: +List<Bool>, +done: +List<P.Feed>, +f: P.Feed, +pw: P.Pour, +pa: P.Pour, +pb: P.Pour, H: AccRel(g, done, pw, pa, pb),
  +fw: M.Fill, +fa: M.Fill, fr: FillRel(g, True{}, fw, fa, P.work_of(pb)), +fh: Yes(feed_has(g, True{}, f))) ->
    AccRel(g, appP(done, [f]), P.absorb(fw, pw, P.item_of(f)), P.absorb(fa, pa, P.item_of(f)), pb):
  (hr, h1) = H
  (hla, h2) = h1
  (hlb, h3) = h2
  (+hlen, h4) = h3
  (hco, hsa) = h4
  (sr, f1) = fr
  (el, ec) = f1
  %Equal.sym(P.Pour, P.absorb(fw, pw, P.item_of(f)), P.Pour{app(plevels(pw), [level_of(fw)]),
      addk(is_coal(P.item_of(f)), count_of(fw), pcoal(pw)), addk(is_sand(P.item_of(f)), count_of(fw), psand(pw)), work_of(fw)},
      absorb_eq(fw, pw, P.item_of(f))) :
    AccRel(g, appP(done, [f]), _, P.absorb(fa, pa, P.item_of(f)), pb)
  %Equal.sym(P.Pour, P.absorb(fa, pa, P.item_of(f)), P.Pour{app(plevels(pa), [level_of(fa)]),
      addk(is_coal(P.item_of(f)), count_of(fa), pcoal(pa)), addk(is_sand(P.item_of(f)), count_of(fa), psand(pa)), work_of(fa)},
      absorb_eq(fa, pa, P.item_of(f))) :
    AccRel(g, appP(done, [f]), P.Pour{app(plevels(pw), [level_of(fw)]),
      addk(is_coal(P.item_of(f)), count_of(fw), pcoal(pw)), addk(is_sand(P.item_of(f)), count_of(fw), psand(pw)), work_of(fw)}, _, pb)
  %ec : AccRel(g, appP(done, [f]), P.Pour{app(plevels(pw), [level_of(fw)]),
      addk(is_coal(P.item_of(f)), count_of(fw), pcoal(pw)), addk(is_sand(P.item_of(f)), count_of(fw), psand(pw)), work_of(fw)},
    P.Pour{app(plevels(pa), [level_of(fa)]),
      addk(is_coal(P.item_of(f)), _, pcoal(pa)), addk(is_sand(P.item_of(f)), _, psand(pa)), work_of(fa)}, pb)
  (sr,
   (lev_in(g, True{}, done, f, plevels(pw), plevels(pa), level_of(fw), level_of(fa), hla, el, hlen, fh),
    (lev_out(g, False{}, done, f, plevels(pw), plevels(pb), level_of(fw), hlb, hlen, feed_other(g, True{}, f, fh)),
     (len_step(done, f, plevels(pw), level_of(fw), hlen),
      (addk_t(is_coal(P.item_of(f)), count_of(fw), pcoal(pw), pcoal(pa), pcoal(pb), hco),
       addk_t(is_sand(P.item_of(f)), count_of(fw), psand(pw), psand(pa), psand(pb), hsa))))))

# A feed of side False.
def acc_f(+g: +List<Bool>, +done: +List<P.Feed>, +f: P.Feed, +pw: P.Pour, +pa: P.Pour, +pb: P.Pour, H: AccRel(g, done, pw, pa, pb),
  +fw: M.Fill, +fb: M.Fill, fr: FillRel(g, False{}, fw, fb, P.work_of(pa)), +fh: Yes(feed_has(g, False{}, f))) ->
    AccRel(g, appP(done, [f]), P.absorb(fw, pw, P.item_of(f)), pa, P.absorb(fb, pb, P.item_of(f))):
  (hr, h1) = H
  (hla, h2) = h1
  (hlb, h3) = h2
  (+hlen, h4) = h3
  (hco, hsa) = h4
  (sr, f1) = fr
  (el, ec) = f1
  %Equal.sym(P.Pour, P.absorb(fw, pw, P.item_of(f)), P.Pour{app(plevels(pw), [level_of(fw)]),
      addk(is_coal(P.item_of(f)), count_of(fw), pcoal(pw)), addk(is_sand(P.item_of(f)), count_of(fw), psand(pw)), work_of(fw)},
      absorb_eq(fw, pw, P.item_of(f))) :
    AccRel(g, appP(done, [f]), _, pa, P.absorb(fb, pb, P.item_of(f)))
  %Equal.sym(P.Pour, P.absorb(fb, pb, P.item_of(f)), P.Pour{app(plevels(pb), [level_of(fb)]),
      addk(is_coal(P.item_of(f)), count_of(fb), pcoal(pb)), addk(is_sand(P.item_of(f)), count_of(fb), psand(pb)), work_of(fb)},
      absorb_eq(fb, pb, P.item_of(f))) :
    AccRel(g, appP(done, [f]), P.Pour{app(plevels(pw), [level_of(fw)]),
      addk(is_coal(P.item_of(f)), count_of(fw), pcoal(pw)), addk(is_sand(P.item_of(f)), count_of(fw), psand(pw)), work_of(fw)}, pa, _)
  %ec : AccRel(g, appP(done, [f]), P.Pour{app(plevels(pw), [level_of(fw)]),
      addk(is_coal(P.item_of(f)), count_of(fw), pcoal(pw)), addk(is_sand(P.item_of(f)), count_of(fw), psand(pw)), work_of(fw)}, pa,
    P.Pour{app(plevels(pb), [level_of(fb)]),
      addk(is_coal(P.item_of(f)), _, pcoal(pb)), addk(is_sand(P.item_of(f)), _, psand(pb)), work_of(fb)})
  (unturn(g, work_of(fw), P.work_of(pa), work_of(fb), sr),
   (lev_out(g, True{}, done, f, plevels(pw), plevels(pa), level_of(fw), hla, hlen, feed_other(g, False{}, f, fh)),
    (lev_in(g, False{}, done, f, plevels(pw), plevels(pb), level_of(fw), level_of(fb), hlb, el, hlen, fh),
     (len_step(done, f, plevels(pw), level_of(fw), hlen),
      (addk_f(is_coal(P.item_of(f)), count_of(fw), pcoal(pw), pcoal(pa), pcoal(pb), hco),
       addk_f(is_sand(P.item_of(f)), count_of(fw), psand(pw), psand(pa), psand(pb), hsa))))))

def nacc(hb: Bool, +f: P.Feed, +lvl: Nat, +acc: P.Pour) -> P.Pour:
  match hb:
    case True{}:
      P.absorb(P.fill(f, lvl, P.work_of(acc)), acc, P.item_of(f))
    case False{}:
      acc

def pour_pre(+g: +List<Bool>, +f: P.Feed, hb: Bool, +e: {feed_has(g, True{}, f) == hb : Bool}, +done: +List<P.Feed>, +lvl: Nat,
  +pw: P.Pour, +pa: P.Pour, +pb: P.Pour, +H: AccRel(g, done, pw, pa, pb)) ->
    AccRel(g, appP(done, [f]), P.absorb(P.fill(f, lvl, P.work_of(pw)), pw, P.item_of(f)), nacc(hb, f, lvl, pa),
      nacc(Bool.not(hb), f, lvl, pb)):
  match hb:
    case True{}:
      (hr, rest0) = H
      acc_t(g, done, f, pw, pa, pb, H, P.fill(f, lvl, P.work_of(pw)), P.fill(f, lvl, P.work_of(pa)),
        fill_step(f, lvl, g, True{}, P.work_of(pw), P.work_of(pa), P.work_of(pb), hr, e), e)
    case False{}:
      (hr, rest0) = H
      acc_f(g, done, f, pw, pa, pb, H, P.fill(f, lvl, P.work_of(pw)), P.fill(f, lvl, P.work_of(pb)),
        fill_step(f, lvl, g, False{}, P.work_of(pw), P.work_of(pb), P.work_of(pa),
          turn(g, P.work_of(pw), P.work_of(pa), P.work_of(pb), hr), feed_side(g, f, e)),
        feed_side(g, f, e))

def eq_side(+g: +List<Bool>, +p: Bool, +f: P.Feed, hb: Bool, +e: {feed_has(g, p, f) == hb : Bool}, +rest: +List<P.Feed>,
  +ls: +List<Nat>, +pa: P.Pour) ->
    {P.pour(kfeeds(g, p, rest), klevels(g, p, rest, P.tail0(ls)), nacc(hb, f, P.head0(ls), pa)) ==
      P.pour(kfeeds(g, p, f <> rest), klevels(g, p, f <> rest, ls), pa) : P.Pour}:
  match hb:
    case True{}:
      %Equal.sym(Bool, feed_has(g, p, f), True{}, e) :
        {P.pour(kfeeds(g, p, rest), klevels(g, p, rest, P.tail0(ls)), nacc(True{}, f, P.head0(ls), pa)) ==
          P.pour(kfeeds.put(_, f, kfeeds(g, p, rest)), keep.put(_, P.head0(ls), klevels(g, p, rest, P.tail0(ls))), pa) : P.Pour}
      {==}
    case False{}:
      %Equal.sym(Bool, feed_has(g, p, f), False{}, e) :
        {P.pour(kfeeds(g, p, rest), klevels(g, p, rest, P.tail0(ls)), nacc(False{}, f, P.head0(ls), pa)) ==
          P.pour(kfeeds.put(_, f, kfeeds(g, p, rest)), keep.put(_, P.head0(ls), klevels(g, p, rest, P.tail0(ls))), pa) : P.Pour}
      {==}

def not_cong(+a: Bool, +b: Bool, e: {a == b : Bool}) -> {Bool.not(a) == Bool.not(b) : Bool}:
  Equal.cong(Bool, Bool, x => Bool.not(x), a, b, e)

# All feeds: each side alone pours its own feeds, and they add up.
def pour_rel(fs: +List<P.Feed>, +g: +List<Bool>, +done: +List<P.Feed>, +ls: +List<Nat>, +pw: P.Pour, +pa: P.Pour, +pb: P.Pour,
  H: AccRel(g, done, pw, pa, pb)) ->
    AccRel(g, appP(done, fs), P.pour(fs, ls, pw), P.pour(kfeeds(g, True{}, fs), klevels(g, True{}, fs, ls), pa),
      P.pour(kfeeds(g, False{}, fs), klevels(g, False{}, fs, ls), pb)):
  match fs:
    case Nil{}:
      %Equal.sym(+List<P.Feed>, appP(done, Nil{}), done, appP_nil(done)) : AccRel(g, _, pw, pa, pb)
      H
    case Con{+f, +rest}:
      +hb = feed_has(g, True{}, f)
      +lvl = P.head0(ls)
      %appP_snoc(done, f, rest) : AccRel(g, _, P.pour(f <> rest, ls, pw),
        P.pour(kfeeds(g, True{}, f <> rest), klevels(g, True{}, f <> rest, ls), pa),
        P.pour(kfeeds(g, False{}, f <> rest), klevels(g, False{}, f <> rest, ls), pb))
      %eq_side(g, True{}, f, hb, {==}, rest, ls, pa) : AccRel(g, appP(appP(done, [f]), rest), P.pour(f <> rest, ls, pw), _,
        P.pour(kfeeds(g, False{}, f <> rest), klevels(g, False{}, f <> rest, ls), pb))
      %eq_side(g, False{}, f, Bool.not(hb),
          Equal.trans(Bool, feed_has(g, False{}, f), Bool.not(feed_has(g, True{}, f)), Bool.not(hb),
            Equal.sym(Bool, Bool.not(feed_has(g, True{}, f)), feed_has(g, False{}, f), feed_flip(g, True{}, f)), {==}),
          rest, ls, pb) :
        AccRel(g, appP(appP(done, [f]), rest), P.pour(f <> rest, ls, pw),
          P.pour(kfeeds(g, True{}, rest), klevels(g, True{}, rest, P.tail0(ls)), nacc(hb, f, lvl, pa)), _)
      pour_rel(rest, g, appP(done, [f]), P.tail0(ls), P.absorb(P.fill(f, lvl, P.work_of(pw)), pw, P.item_of(f)),
        nacc(hb, f, lvl, pa), nacc(Bool.not(hb), f, lvl, pb), pour_pre(g, f, hb, {==}, done, lvl, pw, pa, pb, H))

# The whole's new fault is the or of the sides' (every case).
def fault_split(fa: Bool, fb: Bool, la: Bool, lb: Bool, wa: Bool, wb: Bool, pa: Bool, pb: Bool) ->
    {(fa || fb) || ((la || lb) || ((wa || wb) || Bool.not(pa && pb))) ==
      (fa || (la || (wa || Bool.not(pa)))) || (fb || (lb || (wb || Bool.not(pb)))) : Bool}:
  match fa fb la lb wa wb pa pb:
    case True{} True{} True{} True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{} True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{} True{} True{} False{} True{}:
      {==}
    case True{} True{} True{} True{} True{} True{} False{} False{}:
      {==}
    case True{} True{} True{} True{} True{} False{} True{} True{}:
      {==}
    case True{} True{} True{} True{} True{} False{} True{} False{}:
      {==}
    case True{} True{} True{} True{} True{} False{} False{} True{}:
      {==}
    case True{} True{} True{} True{} True{} False{} False{} False{}:
      {==}
    case True{} True{} True{} True{} False{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{} False{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{} False{} True{} False{} True{}:
      {==}
    case True{} True{} True{} True{} False{} True{} False{} False{}:
      {==}
    case True{} True{} True{} True{} False{} False{} True{} True{}:
      {==}
    case True{} True{} True{} True{} False{} False{} True{} False{}:
      {==}
    case True{} True{} True{} True{} False{} False{} False{} True{}:
      {==}
    case True{} True{} True{} True{} False{} False{} False{} False{}:
      {==}
    case True{} True{} True{} False{} True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{} True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} False{} True{} True{} False{} True{}:
      {==}
    case True{} True{} True{} False{} True{} True{} False{} False{}:
      {==}
    case True{} True{} True{} False{} True{} False{} True{} True{}:
      {==}
    case True{} True{} True{} False{} True{} False{} True{} False{}:
      {==}
    case True{} True{} True{} False{} True{} False{} False{} True{}:
      {==}
    case True{} True{} True{} False{} True{} False{} False{} False{}:
      {==}
    case True{} True{} True{} False{} False{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{} False{} True{} True{} False{}:
      {==}
    case True{} True{} True{} False{} False{} True{} False{} True{}:
      {==}
    case True{} True{} True{} False{} False{} True{} False{} False{}:
      {==}
    case True{} True{} True{} False{} False{} False{} True{} True{}:
      {==}
    case True{} True{} True{} False{} False{} False{} True{} False{}:
      {==}
    case True{} True{} True{} False{} False{} False{} False{} True{}:
      {==}
    case True{} True{} True{} False{} False{} False{} False{} False{}:
      {==}
    case True{} True{} False{} True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} False{} True{} True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{} True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} True{} True{} True{} False{} False{}:
      {==}
    case True{} True{} False{} True{} True{} False{} True{} True{}:
      {==}
    case True{} True{} False{} True{} True{} False{} True{} False{}:
      {==}
    case True{} True{} False{} True{} True{} False{} False{} True{}:
      {==}
    case True{} True{} False{} True{} True{} False{} False{} False{}:
      {==}
    case True{} True{} False{} True{} False{} True{} True{} True{}:
      {==}
    case True{} True{} False{} True{} False{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{} False{} True{} False{} True{}:
      {==}
    case True{} True{} False{} True{} False{} True{} False{} False{}:
      {==}
    case True{} True{} False{} True{} False{} False{} True{} True{}:
      {==}
    case True{} True{} False{} True{} False{} False{} True{} False{}:
      {==}
    case True{} True{} False{} True{} False{} False{} False{} True{}:
      {==}
    case True{} True{} False{} True{} False{} False{} False{} False{}:
      {==}
    case True{} True{} False{} False{} True{} True{} True{} True{}:
      {==}
    case True{} True{} False{} False{} True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} False{} True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{} True{} True{} False{} False{}:
      {==}
    case True{} True{} False{} False{} True{} False{} True{} True{}:
      {==}
    case True{} True{} False{} False{} True{} False{} True{} False{}:
      {==}
    case True{} True{} False{} False{} True{} False{} False{} True{}:
      {==}
    case True{} True{} False{} False{} True{} False{} False{} False{}:
      {==}
    case True{} True{} False{} False{} False{} True{} True{} True{}:
      {==}
    case True{} True{} False{} False{} False{} True{} True{} False{}:
      {==}
    case True{} True{} False{} False{} False{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{} False{} True{} False{} False{}:
      {==}
    case True{} True{} False{} False{} False{} False{} True{} True{}:
      {==}
    case True{} True{} False{} False{} False{} False{} True{} False{}:
      {==}
    case True{} True{} False{} False{} False{} False{} False{} True{}:
      {==}
    case True{} True{} False{} False{} False{} False{} False{} False{}:
      {==}
    case True{} False{} True{} True{} True{} True{} True{} True{}:
      {==}
    case True{} False{} True{} True{} True{} True{} True{} False{}:
      {==}
    case True{} False{} True{} True{} True{} True{} False{} True{}:
      {==}
    case True{} False{} True{} True{} True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{} True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} True{} True{} False{} True{} False{}:
      {==}
    case True{} False{} True{} True{} True{} False{} False{} True{}:
      {==}
    case True{} False{} True{} True{} True{} False{} False{} False{}:
      {==}
    case True{} False{} True{} True{} False{} True{} True{} True{}:
      {==}
    case True{} False{} True{} True{} False{} True{} True{} False{}:
      {==}
    case True{} False{} True{} True{} False{} True{} False{} True{}:
      {==}
    case True{} False{} True{} True{} False{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{} False{} False{} True{} True{}:
      {==}
    case True{} False{} True{} True{} False{} False{} True{} False{}:
      {==}
    case True{} False{} True{} True{} False{} False{} False{} True{}:
      {==}
    case True{} False{} True{} True{} False{} False{} False{} False{}:
      {==}
    case True{} False{} True{} False{} True{} True{} True{} True{}:
      {==}
    case True{} False{} True{} False{} True{} True{} True{} False{}:
      {==}
    case True{} False{} True{} False{} True{} True{} False{} True{}:
      {==}
    case True{} False{} True{} False{} True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} False{} True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{} True{} False{} True{} False{}:
      {==}
    case True{} False{} True{} False{} True{} False{} False{} True{}:
      {==}
    case True{} False{} True{} False{} True{} False{} False{} False{}:
      {==}
    case True{} False{} True{} False{} False{} True{} True{} True{}:
      {==}
    case True{} False{} True{} False{} False{} True{} True{} False{}:
      {==}
    case True{} False{} True{} False{} False{} True{} False{} True{}:
      {==}
    case True{} False{} True{} False{} False{} True{} False{} False{}:
      {==}
    case True{} False{} True{} False{} False{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{} False{} False{} True{} False{}:
      {==}
    case True{} False{} True{} False{} False{} False{} False{} True{}:
      {==}
    case True{} False{} True{} False{} False{} False{} False{} False{}:
      {==}
    case True{} False{} False{} True{} True{} True{} True{} True{}:
      {==}
    case True{} False{} False{} True{} True{} True{} True{} False{}:
      {==}
    case True{} False{} False{} True{} True{} True{} False{} True{}:
      {==}
    case True{} False{} False{} True{} True{} True{} False{} False{}:
      {==}
    case True{} False{} False{} True{} True{} False{} True{} True{}:
      {==}
    case True{} False{} False{} True{} True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{} True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} True{} True{} False{} False{} False{}:
      {==}
    case True{} False{} False{} True{} False{} True{} True{} True{}:
      {==}
    case True{} False{} False{} True{} False{} True{} True{} False{}:
      {==}
    case True{} False{} False{} True{} False{} True{} False{} True{}:
      {==}
    case True{} False{} False{} True{} False{} True{} False{} False{}:
      {==}
    case True{} False{} False{} True{} False{} False{} True{} True{}:
      {==}
    case True{} False{} False{} True{} False{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{} False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} True{} False{} False{} False{} False{}:
      {==}
    case True{} False{} False{} False{} True{} True{} True{} True{}:
      {==}
    case True{} False{} False{} False{} True{} True{} True{} False{}:
      {==}
    case True{} False{} False{} False{} True{} True{} False{} True{}:
      {==}
    case True{} False{} False{} False{} True{} True{} False{} False{}:
      {==}
    case True{} False{} False{} False{} True{} False{} True{} True{}:
      {==}
    case True{} False{} False{} False{} True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} False{} True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{} True{} False{} False{} False{}:
      {==}
    case True{} False{} False{} False{} False{} True{} True{} True{}:
      {==}
    case True{} False{} False{} False{} False{} True{} True{} False{}:
      {==}
    case True{} False{} False{} False{} False{} True{} False{} True{}:
      {==}
    case True{} False{} False{} False{} False{} True{} False{} False{}:
      {==}
    case True{} False{} False{} False{} False{} False{} True{} True{}:
      {==}
    case True{} False{} False{} False{} False{} False{} True{} False{}:
      {==}
    case True{} False{} False{} False{} False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{} False{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{} True{} True{} True{} True{}:
      {==}
    case False{} True{} True{} True{} True{} True{} True{} False{}:
      {==}
    case False{} True{} True{} True{} True{} True{} False{} True{}:
      {==}
    case False{} True{} True{} True{} True{} True{} False{} False{}:
      {==}
    case False{} True{} True{} True{} True{} False{} True{} True{}:
      {==}
    case False{} True{} True{} True{} True{} False{} True{} False{}:
      {==}
    case False{} True{} True{} True{} True{} False{} False{} True{}:
      {==}
    case False{} True{} True{} True{} True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{} False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} True{} False{} True{} True{} False{}:
      {==}
    case False{} True{} True{} True{} False{} True{} False{} True{}:
      {==}
    case False{} True{} True{} True{} False{} True{} False{} False{}:
      {==}
    case False{} True{} True{} True{} False{} False{} True{} True{}:
      {==}
    case False{} True{} True{} True{} False{} False{} True{} False{}:
      {==}
    case False{} True{} True{} True{} False{} False{} False{} True{}:
      {==}
    case False{} True{} True{} True{} False{} False{} False{} False{}:
      {==}
    case False{} True{} True{} False{} True{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{} True{} True{} True{} False{}:
      {==}
    case False{} True{} True{} False{} True{} True{} False{} True{}:
      {==}
    case False{} True{} True{} False{} True{} True{} False{} False{}:
      {==}
    case False{} True{} True{} False{} True{} False{} True{} True{}:
      {==}
    case False{} True{} True{} False{} True{} False{} True{} False{}:
      {==}
    case False{} True{} True{} False{} True{} False{} False{} True{}:
      {==}
    case False{} True{} True{} False{} True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} False{} False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{} False{} True{} True{} False{}:
      {==}
    case False{} True{} True{} False{} False{} True{} False{} True{}:
      {==}
    case False{} True{} True{} False{} False{} True{} False{} False{}:
      {==}
    case False{} True{} True{} False{} False{} False{} True{} True{}:
      {==}
    case False{} True{} True{} False{} False{} False{} True{} False{}:
      {==}
    case False{} True{} True{} False{} False{} False{} False{} True{}:
      {==}
    case False{} True{} True{} False{} False{} False{} False{} False{}:
      {==}
    case False{} True{} False{} True{} True{} True{} True{} True{}:
      {==}
    case False{} True{} False{} True{} True{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{} True{} True{} False{} True{}:
      {==}
    case False{} True{} False{} True{} True{} True{} False{} False{}:
      {==}
    case False{} True{} False{} True{} True{} False{} True{} True{}:
      {==}
    case False{} True{} False{} True{} True{} False{} True{} False{}:
      {==}
    case False{} True{} False{} True{} True{} False{} False{} True{}:
      {==}
    case False{} True{} False{} True{} True{} False{} False{} False{}:
      {==}
    case False{} True{} False{} True{} False{} True{} True{} True{}:
      {==}
    case False{} True{} False{} True{} False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{} False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} True{} False{} True{} False{} False{}:
      {==}
    case False{} True{} False{} True{} False{} False{} True{} True{}:
      {==}
    case False{} True{} False{} True{} False{} False{} True{} False{}:
      {==}
    case False{} True{} False{} True{} False{} False{} False{} True{}:
      {==}
    case False{} True{} False{} True{} False{} False{} False{} False{}:
      {==}
    case False{} True{} False{} False{} True{} True{} True{} True{}:
      {==}
    case False{} True{} False{} False{} True{} True{} True{} False{}:
      {==}
    case False{} True{} False{} False{} True{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{} True{} True{} False{} False{}:
      {==}
    case False{} True{} False{} False{} True{} False{} True{} True{}:
      {==}
    case False{} True{} False{} False{} True{} False{} True{} False{}:
      {==}
    case False{} True{} False{} False{} True{} False{} False{} True{}:
      {==}
    case False{} True{} False{} False{} True{} False{} False{} False{}:
      {==}
    case False{} True{} False{} False{} False{} True{} True{} True{}:
      {==}
    case False{} True{} False{} False{} False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} False{} False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{} False{} True{} False{} False{}:
      {==}
    case False{} True{} False{} False{} False{} False{} True{} True{}:
      {==}
    case False{} True{} False{} False{} False{} False{} True{} False{}:
      {==}
    case False{} True{} False{} False{} False{} False{} False{} True{}:
      {==}
    case False{} True{} False{} False{} False{} False{} False{} False{}:
      {==}
    case False{} False{} True{} True{} True{} True{} True{} True{}:
      {==}
    case False{} False{} True{} True{} True{} True{} True{} False{}:
      {==}
    case False{} False{} True{} True{} True{} True{} False{} True{}:
      {==}
    case False{} False{} True{} True{} True{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{} True{} False{} True{} True{}:
      {==}
    case False{} False{} True{} True{} True{} False{} True{} False{}:
      {==}
    case False{} False{} True{} True{} True{} False{} False{} True{}:
      {==}
    case False{} False{} True{} True{} True{} False{} False{} False{}:
      {==}
    case False{} False{} True{} True{} False{} True{} True{} True{}:
      {==}
    case False{} False{} True{} True{} False{} True{} True{} False{}:
      {==}
    case False{} False{} True{} True{} False{} True{} False{} True{}:
      {==}
    case False{} False{} True{} True{} False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{} False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} True{} False{} False{} True{} False{}:
      {==}
    case False{} False{} True{} True{} False{} False{} False{} True{}:
      {==}
    case False{} False{} True{} True{} False{} False{} False{} False{}:
      {==}
    case False{} False{} True{} False{} True{} True{} True{} True{}:
      {==}
    case False{} False{} True{} False{} True{} True{} True{} False{}:
      {==}
    case False{} False{} True{} False{} True{} True{} False{} True{}:
      {==}
    case False{} False{} True{} False{} True{} True{} False{} False{}:
      {==}
    case False{} False{} True{} False{} True{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{} True{} False{} True{} False{}:
      {==}
    case False{} False{} True{} False{} True{} False{} False{} True{}:
      {==}
    case False{} False{} True{} False{} True{} False{} False{} False{}:
      {==}
    case False{} False{} True{} False{} False{} True{} True{} True{}:
      {==}
    case False{} False{} True{} False{} False{} True{} True{} False{}:
      {==}
    case False{} False{} True{} False{} False{} True{} False{} True{}:
      {==}
    case False{} False{} True{} False{} False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} False{} False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{} False{} False{} True{} False{}:
      {==}
    case False{} False{} True{} False{} False{} False{} False{} True{}:
      {==}
    case False{} False{} True{} False{} False{} False{} False{} False{}:
      {==}
    case False{} False{} False{} True{} True{} True{} True{} True{}:
      {==}
    case False{} False{} False{} True{} True{} True{} True{} False{}:
      {==}
    case False{} False{} False{} True{} True{} True{} False{} True{}:
      {==}
    case False{} False{} False{} True{} True{} True{} False{} False{}:
      {==}
    case False{} False{} False{} True{} True{} False{} True{} True{}:
      {==}
    case False{} False{} False{} True{} True{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{} True{} False{} False{} True{}:
      {==}
    case False{} False{} False{} True{} True{} False{} False{} False{}:
      {==}
    case False{} False{} False{} True{} False{} True{} True{} True{}:
      {==}
    case False{} False{} False{} True{} False{} True{} True{} False{}:
      {==}
    case False{} False{} False{} True{} False{} True{} False{} True{}:
      {==}
    case False{} False{} False{} True{} False{} True{} False{} False{}:
      {==}
    case False{} False{} False{} True{} False{} False{} True{} True{}:
      {==}
    case False{} False{} False{} True{} False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{} False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} True{} False{} False{} False{} False{}:
      {==}
    case False{} False{} False{} False{} True{} True{} True{} True{}:
      {==}
    case False{} False{} False{} False{} True{} True{} True{} False{}:
      {==}
    case False{} False{} False{} False{} True{} True{} False{} True{}:
      {==}
    case False{} False{} False{} False{} True{} True{} False{} False{}:
      {==}
    case False{} False{} False{} False{} True{} False{} True{} True{}:
      {==}
    case False{} False{} False{} False{} True{} False{} True{} False{}:
      {==}
    case False{} False{} False{} False{} True{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{} True{} False{} False{} False{}:
      {==}
    case False{} False{} False{} False{} False{} True{} True{} True{}:
      {==}
    case False{} False{} False{} False{} False{} True{} True{} False{}:
      {==}
    case False{} False{} False{} False{} False{} True{} False{} True{}:
      {==}
    case False{} False{} False{} False{} False{} True{} False{} False{}:
      {==}
    case False{} False{} False{} False{} False{} False{} True{} True{}:
      {==}
    case False{} False{} False{} False{} False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} False{} False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{} False{} False{} False{} False{}:
      {==}

def deliver_sum(fa: Bool, fb: Bool, +sa: Nat, +sb: Nat) ->
    {M.deliver(fa || fb, Nat.add(sa, sb)) == M.deliver(fa || fb, Nat.add(M.deliver(fa, sa), M.deliver(fb, sb))) : Nat}:
  match fa fb:
    case True{} fb:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def and_true(b: Bool) -> {b && True{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def and_assoc(x: Bool, +a: Bool, +b: Bool) -> {x && (a && b) == (x && a) && b : Bool}:
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def and_swap(x: Bool, a: Bool, +b: Bool) -> {x && (a && b) == a && (x && b) : Bool}:
  match x a:
    case True{} a:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# ---- Ports.tick: closing ----

# Each inlet belt carries only its own item, every feed checked alike.
def fpure(f: P.Feed, +c: +List<M.Cell>) -> Bool:
  match f:
    case P.Feed{port, side, item, rate}:
      M.port_pure(M.Feed{port, rate}, item, c)

def pall(fs: +List<P.Feed>, +c: +List<M.Cell>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{f, t}:
      fpure(f, c) && pall(t, c)

def pure_eq(rest: +List<P.Feed>, f: P.Feed, +c: +List<M.Cell>) -> {P.pure_all(f <> rest, c) == fpure(f, c) && pall(rest, c) : Bool}:
  match rest f:
    case Nil{} P.Feed{+port, side, +item, +rate}:
      Equal.sym(Bool, M.port_pure(M.Feed{port, rate}, item, c) && True{}, M.port_pure(M.Feed{port, rate}, item, c),
        and_true(M.port_pure(M.Feed{port, rate}, item, c)))
    case Con{+f2, +r2} P.Feed{+port, side, +item, +rate}:
      Equal.cong(Bool, Bool, x => M.port_pure(M.Feed{port, rate}, item, c) && x,
        P.pure_all(f2 <> r2, c), fpure(f2, c) && pall(r2, c), pure_eq(r2, f2, c))

def pure_all_eq(fs: +List<P.Feed>, +c: +List<M.Cell>) -> {P.pure_all(fs, c) == pall(fs, c) : Bool}:
  match fs:
    case Nil{}:
      {==}
    case Con{f, t}:
      pure_eq(t, f, c)

def fpure_side(f: P.Feed, +g: +List<Bool>, +p: Bool, +cw: +List<M.Cell>, +cv: +List<M.Cell>,
  h: {over(cw, g, p, cv) == cv : +List<M.Cell>}, fh: Yes(feed_has(g, p, f))) -> {fpure(f, cw) == fpure(f, cv) : Bool}:
  match f:
    case P.Feed{Some{+k}, side, +item, rate}:
      Equal.cong(Maybe<&2, M.Cell>, Bool, x => M.pure(x, item), List.get(&2, M.Cell, cw, k), List.get(&2, M.Cell, cv, k),
        Equal.trans(Maybe<&2, M.Cell>, List.get(&2, M.Cell, cw, k), List.get(&2, M.Cell, over(cw, g, p, cv), k),
          List.get(&2, M.Cell, cv, k),
          Equal.sym(Maybe<&2, M.Cell>, List.get(&2, M.Cell, over(cw, g, p, cv), k), List.get(&2, M.Cell, cw, k),
            get_over(cw, g, p, cv, k, fh)),
          Equal.cong(+List<M.Cell>, Maybe<&2, M.Cell>, r => List.get(&2, M.Cell, r, k), over(cw, g, p, cv), cv, h)))
    case P.Feed{None{}, side, item, rate}:
      {==}

def pall_step(+g: +List<Bool>, +f: P.Feed, hb: Bool, +e: {feed_has(g, True{}, f) == hb : Bool}, +t: +List<P.Feed>,
  +cw: +List<M.Cell>, +ca: +List<M.Cell>, +cb: +List<M.Cell>,
  ha: {over(cw, g, True{}, ca) == ca : +List<M.Cell>}, hb2: {over(cw, g, False{}, cb) == cb : +List<M.Cell>},
  ih: {pall(t, cw) == pall(kfeeds(g, True{}, t), ca) && pall(kfeeds(g, False{}, t), cb) : Bool}) ->
    {fpure(f, cw) && pall(t, cw) == pall(kfeeds(g, True{}, f <> t), ca) && pall(kfeeds(g, False{}, f <> t), cb) : Bool}:
  match hb:
    case True{}:
      %Equal.sym(Bool, feed_has(g, True{}, f), True{}, e) :
        {fpure(f, cw) && pall(t, cw) == pall(kfeeds.put(_, f, kfeeds(g, True{}, t)), ca) &&
          pall(kfeeds.put(feed_has(g, False{}, f), f, kfeeds(g, False{}, t)), cb) : Bool}
      %Equal.sym(Bool, feed_has(g, False{}, f), False{}, feed_other(g, True{}, f, e)) :
        {fpure(f, cw) && pall(t, cw) == (fpure(f, ca) && pall(kfeeds(g, True{}, t), ca)) &&
          pall(kfeeds.put(_, f, kfeeds(g, False{}, t)), cb) : Bool}
      %Equal.sym(Bool, fpure(f, cw), fpure(f, ca), fpure_side(f, g, True{}, cw, ca, ha, e)) :
        {_ && pall(t, cw) == (fpure(f, ca) && pall(kfeeds(g, True{}, t), ca)) && pall(kfeeds(g, False{}, t), cb) : Bool}
      %Equal.sym(Bool, pall(t, cw), pall(kfeeds(g, True{}, t), ca) && pall(kfeeds(g, False{}, t), cb), ih) :
        {fpure(f, ca) && _ == (fpure(f, ca) && pall(kfeeds(g, True{}, t), ca)) && pall(kfeeds(g, False{}, t), cb) : Bool}
      and_assoc(fpure(f, ca), pall(kfeeds(g, True{}, t), ca), pall(kfeeds(g, False{}, t), cb))
    case False{}:
      +fh = feed_side(g, f, e)
      %Equal.sym(Bool, feed_has(g, True{}, f), False{}, e) :
        {fpure(f, cw) && pall(t, cw) == pall(kfeeds.put(_, f, kfeeds(g, True{}, t)), ca) &&
          pall(kfeeds.put(feed_has(g, False{}, f), f, kfeeds(g, False{}, t)), cb) : Bool}
      %Equal.sym(Bool, feed_has(g, False{}, f), True{}, fh) :
        {fpure(f, cw) && pall(t, cw) == pall(kfeeds(g, True{}, t), ca) &&
          pall(kfeeds.put(_, f, kfeeds(g, False{}, t)), cb) : Bool}
      %Equal.sym(Bool, fpure(f, cw), fpure(f, cb), fpure_side(f, g, False{}, cw, cb, hb2, fh)) :
        {_ && pall(t, cw) == pall(kfeeds(g, True{}, t), ca) && (fpure(f, cb) && pall(kfeeds(g, False{}, t), cb)) : Bool}
      %Equal.sym(Bool, pall(t, cw), pall(kfeeds(g, True{}, t), ca) && pall(kfeeds(g, False{}, t), cb), ih) :
        {fpure(f, cb) && _ == pall(kfeeds(g, True{}, t), ca) && (fpure(f, cb) && pall(kfeeds(g, False{}, t), cb)) : Bool}
      and_swap(fpure(f, cb), pall(kfeeds(g, True{}, t), ca), pall(kfeeds(g, False{}, t), cb))

def pall_split(fs: +List<P.Feed>, +g: +List<Bool>, +cw: +List<M.Cell>, +ca: +List<M.Cell>, +cb: +List<M.Cell>,
  +ha: {over(cw, g, True{}, ca) == ca : +List<M.Cell>}, +hb: {over(cw, g, False{}, cb) == cb : +List<M.Cell>}) ->
    {pall(fs, cw) == pall(kfeeds(g, True{}, fs), ca) && pall(kfeeds(g, False{}, fs), cb) : Bool}:
  match fs:
    case Nil{}:
      {==}
    case Con{+f, +t}:
      pall_step(g, f, feed_has(g, True{}, f), {==}, t, cw, ca, cb, ha, hb, pall_split(t, g, cw, ca, cb, ha, hb))

def pure_split(+fs: +List<P.Feed>, +g: +List<Bool>, +cw: +List<M.Cell>, +ca: +List<M.Cell>, +cb: +List<M.Cell>,
  ha: {over(cw, g, True{}, ca) == ca : +List<M.Cell>}, hb: {over(cw, g, False{}, cb) == cb : +List<M.Cell>}) ->
    {P.pure_all(fs, cw) == P.pure_all(kfeeds(g, True{}, fs), ca) && P.pure_all(kfeeds(g, False{}, fs), cb) : Bool}:
  %Equal.sym(Bool, P.pure_all(fs, cw), pall(fs, cw), pure_all_eq(fs, cw)) : {_ == P.pure_all(kfeeds(g, True{}, fs), ca) && P.pure_all(kfeeds(g, False{}, fs), cb) : Bool}
  %Equal.sym(Bool, P.pure_all(kfeeds(g, True{}, fs), ca), pall(kfeeds(g, True{}, fs), ca), pure_all_eq(kfeeds(g, True{}, fs), ca)) : {pall(fs, cw) == _ && P.pure_all(kfeeds(g, False{}, fs), cb) : Bool}
  %Equal.sym(Bool, P.pure_all(kfeeds(g, False{}, fs), cb), pall(kfeeds(g, False{}, fs), cb), pure_all_eq(kfeeds(g, False{}, fs), cb)) : {pall(fs, cw) == pall(kfeeds(g, True{}, fs), ca) && _ : Bool}
  pall_split(fs, g, cw, ca, cb, ha, hb)

def rg(a: +List<Nat>, b: +List<Nat>) -> +List<Nat>:
  List.reverse.go(&2, Nat, a, b)

def rg_put(b: Bool, +x: Nat, +a: +List<Nat>, +k: +List<Nat>) -> {rg(a, keep.put(b, x, k)) == rg(keep.put(b, x, a), k) : +List<Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def keep_rev(d: +List<Nat>, +g: +List<Bool>, +p: Bool, +t: +List<Nat>) -> {keep(g, p, rg(d, t)) == rg(keep(g, p, d), keep(g, p, t)) : +List<Nat>}:
  match d:
    case Nil{}:
      {==}
    case Con{+x, +ds}:
      Equal.trans(+List<Nat>, keep(g, p, rg(ds, x <> t)), rg(keep(g, p, ds), keep.put(has(g, p, x), x, keep(g, p, t))),
        rg(keep.put(has(g, p, x), x, keep(g, p, ds)), keep(g, p, t)),
        keep_rev(ds, g, p, x <> t), rg_put(has(g, p, x), x, keep(g, p, ds), keep(g, p, t)))

def ord_eq(+g: +List<Bool>, +p: Bool, +dw: +List<Nat>, +tw: +List<Nat>, +da: +List<Nat>, +ta: +List<Nat>,
  hd: {keep(g, p, dw) == da : +List<Nat>}, ht: {keep(g, p, tw) == ta : +List<Nat>}) -> {keep(g, p, rg(dw, tw)) == rg(da, ta) : +List<Nat>}:
  %hd : {keep(g, p, rg(dw, tw)) == rg(_, ta) : +List<Nat>}
  %ht : {keep(g, p, rg(dw, tw)) == rg(keep(g, p, dw), _) : +List<Nat>}
  keep_rev(dw, g, p, tw)

def sold_out(w: M.Work, a: M.Work, b: M.Work, h: SumsC(cnt(w), cnt(a), cnt(b))) ->
    {sold_of(w) == Nat.add(sold_of(a), sold_of(b)) : Nat}:
  match w a b:
    case M.Work{c, d, t, s, wr, l} M.Work{c2, d2, t2, s2, wr2, l2} M.Work{c3, d3, t3, s3, wr3, l3}:
      (x, y) = h
      x

def wrong_out(w: M.Work, a: M.Work, b: M.Work, h: SumsC(cnt(w), cnt(a), cnt(b))) ->
    {wrong_of(w) == wrong_of(a) || wrong_of(b) : Bool}:
  match w a b:
    case M.Work{c, d, t, s, wr, l} M.Work{c2, d2, t2, s2, wr2, l2} M.Work{c3, d3, t3, s3, wr3, l3}:
      (x, y) = h
      (u, v) = y
      u

def lost_out(w: M.Work, a: M.Work, b: M.Work, h: SumsC(cnt(w), cnt(a), cnt(b))) ->
    {lost_of(w) == lost_of(a) || lost_of(b) : Bool}:
  match w a b:
    case M.Work{c, d, t, s, wr, l} M.Work{c2, d2, t2, s2, wr2, l2} M.Work{c3, d3, t3, s3, wr3, l3}:
      (x, y) = h
      (u, v) = y
      v

def fault_eq(+fw: Bool, +fa: Bool, +fb: Bool, +lw: Bool, +la: Bool, +lb: Bool, +ww: Bool, +wa: Bool, +wb: Bool,
  +pw: Bool, +pa: Bool, +pb: Bool, hf: {fw == fa || fb : Bool}, hl: {lw == la || lb : Bool}, hw: {ww == wa || wb : Bool},
  hp: {pw == pa && pb : Bool}) ->
    {fw || (lw || (ww || Bool.not(pw))) == (fa || (la || (wa || Bool.not(pa)))) || (fb || (lb || (wb || Bool.not(pb)))) : Bool}:
  %Equal.sym(Bool, fw, fa || fb, hf) : {_ || (lw || (ww || Bool.not(pw))) ==
    (fa || (la || (wa || Bool.not(pa)))) || (fb || (lb || (wb || Bool.not(pb)))) : Bool}
  %Equal.sym(Bool, lw, la || lb, hl) : {(fa || fb) || (_ || (ww || Bool.not(pw))) ==
    (fa || (la || (wa || Bool.not(pa)))) || (fb || (lb || (wb || Bool.not(pb)))) : Bool}
  %Equal.sym(Bool, ww, wa || wb, hw) : {(fa || fb) || ((la || lb) || (_ || Bool.not(pw))) ==
    (fa || (la || (wa || Bool.not(pa)))) || (fb || (lb || (wb || Bool.not(pb)))) : Bool}
  %Equal.sym(Bool, pw, pa && pb, hp) : {(fa || fb) || ((la || lb) || ((wa || wb) || Bool.not(_))) ==
    (fa || (la || (wa || Bool.not(pa)))) || (fb || (lb || (wb || Bool.not(pb)))) : Bool}
  fault_split(fa, fb, la, lb, wa, wb, pa, pb)

def sil_eq(+fw: Bool, +fa: Bool, +fb: Bool, +sw: Nat, +sa: Nat, +sb: Nat, hf: {fw == fa || fb : Bool}, hs: {sw == Nat.add(sa, sb) : Nat}) ->
    {M.deliver(fw, sw) == M.deliver(fw, Nat.add(M.deliver(fa, sa), M.deliver(fb, sb))) : Nat}:
  %Equal.sym(Nat, sw, Nat.add(sa, sb), hs) : {M.deliver(fw, _) == M.deliver(fw, Nat.add(M.deliver(fa, sa), M.deliver(fb, sb))) : Nat}
  %Equal.sym(Bool, fw, fa || fb, hf) : {M.deliver(_, Nat.add(sa, sb)) == M.deliver(_, Nat.add(M.deliver(fa, sa), M.deliver(fb, sb))) : Nat}
  deliver_sum(fa, fb, sa, sb)

# ---- Ports.tick: one tick ----

def sc(s: P.State) -> +List<M.Cell>:
  match s:
    case P.State{c, o, l, k, f}:
      c

def so(s: P.State) -> +List<Nat>:
  match s:
    case P.State{c, o, l, k, f}:
      o

def sl(s: P.State) -> +List<Nat>:
  match s:
    case P.State{c, o, l, k, f}:
      l

def sk(s: P.State) -> Nat:
  match s:
    case P.State{c, o, l, k, f}:
      k

def sf(s: P.State) -> Bool:
  match s:
    case P.State{c, o, l, k, f}:
      f

def ast(x: P.After) -> P.State:
  match x:
    case P.After{s, r}:
      s

def arep(x: P.After) -> M.Report:
  match x:
    case P.After{s, r}:
      r

def rsil(r: M.Report) -> Nat:
  match r:
    case M.Report{s, c, d}:
      s

def rcoal(r: M.Report) -> Nat:
  match r:
    case M.Report{s, c, d}:
      c

def rsand(r: M.Report) -> Nat:
  match r:
    case M.Report{s, c, d}:
      d

def nn(parts: +List<M.Part>) -> Nat:
  Nat.mul(4n, List.length(&2, M.Part, parts))

def fl(fault: Bool, +fs: +List<P.Feed>, +r: M.Work) -> Bool:
  fault || (lost_of(r) || (wrong_of(r) || Bool.not(P.pure_all(fs, cells_of(r)))))

def resw(+fs: +List<P.Feed>, +now: Nat, +fault: Bool, +pr: P.Pour, +r: M.Work) -> P.After:
  P.After{P.State{cells_of(r), rg(done_of(r), todo_of(r)), plevels(pr), now, fl(fault, fs, r)},
    M.Report{M.deliver(fl(fault, fs, r), sold_of(r)), pcoal(pr), psand(pr)}}

def res(+parts: +List<M.Part>, +fs: +List<P.Feed>, +now: Nat, +fault: Bool, +pr: P.Pour) -> P.After:
  resw(fs, now, fault, pr, M.run(nn(parts), parts, Nat.is_eq(now, 0n), P.work_of(pr)))

def close_eq(+fs: +List<P.Feed>, +l: +List<Nat>, +c: Nat, +s: Nat, r: M.Work, +now: Nat, +fault: Bool) ->
    {P.close(fs, P.Pour{l, c, s, r}, now, fault) == P.After{P.State{cells_of(r), rg(done_of(r), todo_of(r)), l, now, fl(fault, fs, r)},
      M.Report{M.deliver(fl(fault, fs, r), sold_of(r)), c, s}} : P.After}:
  match r:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def cr_eq(+parts: +List<M.Part>, +fs: +List<P.Feed>, +now: Nat, +fault: Bool, pr: P.Pour) ->
    {P.close(fs, P.ran(parts, now, pr), now, fault) == res(parts, fs, now, fault, pr) : P.After}:
  match pr:
    case P.Pour{+l, +c, +s, +w}:
      close_eq(fs, l, c, s, M.run(nn(parts), parts, Nat.is_eq(now, 0n), w), now, fault)

def start(+c: +List<M.Cell>, +o: +List<Nat>) -> P.Pour:
  P.Pour{Nil{}, 0n, 0n, M.Work{c, Nil{}, o, 0n, False{}, False{}}}

def tick_eq(+parts: +List<M.Part>, +fs: +List<P.Feed>, s: P.State, +lv: +List<Nat>, +k: Nat,
  e1: {sl(s) == lv : +List<Nat>}, e2: {sk(s) == k : Nat}) ->
    {P.tick(P.Plant{parts, fs}, s) == res(parts, fs, M.later(k), sf(s), P.pour(fs, lv, start(sc(s), so(s)))) : P.After}:
  match s:
    case P.State{+c, +o, +l, +kk, +f}:
      %e1 : {P.tick(P.Plant{parts, fs}, P.State{c, o, l, kk, f}) == res(parts, fs, M.later(k), f, P.pour(fs, _, start(c, o))) : P.After}
      %e2 : {P.tick(P.Plant{parts, fs}, P.State{c, o, l, kk, f}) == res(parts, fs, M.later(_), f, P.pour(fs, l, start(c, o))) : P.After}
      cr_eq(parts, fs, M.later(kk), f, P.pour(fs, l, start(c, o)))

# The whole's state and its two sides' states: the cells, the order, the
# backlogs and the clock of each side are the whole's, restricted to it; the
# whole has a fault when a side has.
def GRel(+g: +List<Bool>, +fs: +List<P.Feed>, +s: P.State, +a: P.State, +b: P.State) -> Data:
  M.Both({over(sc(s), g, True{}, sc(a)) == sc(a) : +List<M.Cell>},
  M.Both({keep(g, True{}, so(s)) == so(a) : +List<Nat>},
  M.Both({sl(a) == klevels(g, True{}, fs, sl(s)) : +List<Nat>},
  M.Both({sk(a) == sk(s) : Nat},
  M.Both({over(sc(s), g, False{}, sc(b)) == sc(b) : +List<M.Cell>},
  M.Both({keep(g, False{}, so(s)) == so(b) : +List<Nat>},
  M.Both({sl(b) == klevels(g, False{}, fs, sl(s)) : +List<Nat>},
  M.Both({sk(b) == sk(s) : Nat},
    {sf(s) == sf(a) || sf(b) : Bool}))))))))

# After a tick: the states related again; coal and sand placed add up; the
# whole delivers the sides' silicon unless it has a fault.
def TickRel(+g: +List<Bool>, +fs: +List<P.Feed>, +x: P.After, +xa: P.After, +xb: P.After) -> Data:
  M.Both(GRel(g, fs, ast(x), ast(xa), ast(xb)),
  M.Both({rcoal(arep(x)) == P.plus(rcoal(arep(xa)), rcoal(arep(xb))) : Nat},
  M.Both({rsand(arep(x)) == P.plus(rsand(arep(xa)), rsand(arep(xb))) : Nat},
    {rsil(arep(x)) == M.deliver(sf(ast(x)), Nat.add(rsil(arep(xa)), rsil(arep(xb)))) : Nat})))

def finish_tick2(+fs: +List<P.Feed>, +g: +List<Bool>, +now: Nat, +fw: Bool, +fa: Bool, +fb: Bool,
  +pw: P.Pour, +pa: P.Pour, +pb: P.Pour, +rw: M.Work, +ra: M.Work, +rb: M.Work,
  +hca: {over(cells_of(rw), g, True{}, cells_of(ra)) == cells_of(ra) : +List<M.Cell>},
  hta: {keep(g, True{}, todo_of(rw)) == todo_of(ra) : +List<Nat>}, hda: {keep(g, True{}, done_of(rw)) == done_of(ra) : +List<Nat>},
  +hcb: {over(cells_of(rw), g, False{}, cells_of(rb)) == cells_of(rb) : +List<M.Cell>},
  htb: {keep(g, False{}, todo_of(rw)) == todo_of(rb) : +List<Nat>}, hdb: {keep(g, False{}, done_of(rw)) == done_of(rb) : +List<Nat>},
  +hs: SumsC(cnt(rw), cnt(ra), cnt(rb)),
  hla: {plevels(pa) == klevels(g, True{}, fs, plevels(pw)) : +List<Nat>},
  hlb: {plevels(pb) == klevels(g, False{}, fs, plevels(pw)) : +List<Nat>},
  hco: {pcoal(pw) == P.plus(pcoal(pa), pcoal(pb)) : Nat}, hsa: {psand(pw) == P.plus(psand(pa), psand(pb)) : Nat},
  +hf: {fw == fa || fb : Bool}) ->
    TickRel(g, fs, resw(fs, now, fw, pw, rw), resw(kfeeds(g, True{}, fs), now, fa, pa, ra), resw(kfeeds(g, False{}, fs), now, fb, pb, rb)):
  +ef = fault_eq(fw, fa, fb, lost_of(rw), lost_of(ra), lost_of(rb), wrong_of(rw), wrong_of(ra), wrong_of(rb),
    P.pure_all(fs, cells_of(rw)), P.pure_all(kfeeds(g, True{}, fs), cells_of(ra)), P.pure_all(kfeeds(g, False{}, fs), cells_of(rb)),
    hf, lost_out(rw, ra, rb, hs), wrong_out(rw, ra, rb, hs), pure_split(fs, g, cells_of(rw), cells_of(ra), cells_of(rb), hca, hcb))
  ((hca, (ord_eq(g, True{}, done_of(rw), todo_of(rw), done_of(ra), todo_of(ra), hda, hta), (hla, ({==},
    (hcb, (ord_eq(g, False{}, done_of(rw), todo_of(rw), done_of(rb), todo_of(rb), hdb, htb), (hlb, ({==}, ef)))))))),
   (hco, (hsa,
     sil_eq(fl(fw, fs, rw), fl(fa, kfeeds(g, True{}, fs), ra), fl(fb, kfeeds(g, False{}, fs), rb), sold_of(rw), sold_of(ra), sold_of(rb),
       ef, sold_out(rw, ra, rb, hs)))))

def finish_tick(+fs: +List<P.Feed>, +g: +List<Bool>, +now: Nat, +fw: Bool, +fa: Bool, +fb: Bool,
  +pw: P.Pour, +pa: P.Pour, +pb: P.Pour, +rw: M.Work, +ra: M.Work, +rb: M.Work, rr: Rel(g, rw, ra, rb),
  hla: {plevels(pa) == klevels(g, True{}, fs, plevels(pw)) : +List<Nat>},
  hlb: {plevels(pb) == klevels(g, False{}, fs, plevels(pw)) : +List<Nat>},
  hco: {pcoal(pw) == P.plus(pcoal(pa), pcoal(pb)) : Nat}, hsa: {psand(pw) == P.plus(psand(pa), psand(pb)) : Nat},
  +hf: {fw == fa || fb : Bool}) ->
    TickRel(g, fs, resw(fs, now, fw, pw, rw), resw(kfeeds(g, True{}, fs), now, fa, pa, ra), resw(kfeeds(g, False{}, fs), now, fb, pb, rb)):
  (hca, r1) = rr
  (hta, r2) = r1
  (hda, r3) = r2
  (hcb, r4) = r3
  (htb, r5) = r4
  (hdb, hs) = r5
  finish_tick2(fs, g, now, fw, fa, fb, pw, pa, pb, rw, ra, rb, hca, hta, hda, hcb, htb, hdb, hs, hla, hlb, hco, hsa, hf)

def tick_core(+parts: +List<M.Part>, +fs: +List<P.Feed>, +g: +List<Bool>, +now: Nat, +fw: Bool, +fa: Bool, +fb: Bool,
  +pw: P.Pour, +pa: P.Pour, +pb: P.Pour, acc: AccRel(g, fs, pw, pa, pb), +hf: {fw == fa || fb : Bool},
  fair: Yes(fair_run(nn(parts), parts, Nat.is_eq(now, 0n), g, P.work_of(pw))),
  ct: Yes(closed(g, True{}, parts)), cf: Yes(closed(g, False{}, parts))) ->
    TickRel(g, fs, res(parts, fs, now, fw, pw), res(parts, kfeeds(g, True{}, fs), now, fa, pa),
      res(parts, kfeeds(g, False{}, fs), now, fb, pb)):
  (hr, a1) = acc
  (hla, a2) = a1
  (hlb, a3) = a2
  (hlen, a4) = a3
  (hco, hsa) = a4
  +RW = M.run(nn(parts), parts, Nat.is_eq(now, 0n), P.work_of(pw))
  +RA = M.run(nn(parts), parts, Nat.is_eq(now, 0n), P.work_of(pa))
  +RB = M.run(nn(parts), parts, Nat.is_eq(now, 0n), P.work_of(pb))
  +rr = run_rel(nn(parts), nn(parts), nn(parts), parts, Nat.is_eq(now, 0n), g, P.work_of(pw), P.work_of(pa), P.work_of(pb),
    hr, fair, le_refl(nn(parts)), le_refl(nn(parts)), ct, cf)
  finish_tick(fs, g, now, fw, fa, fb, pw, pa, pb, RW, RA, RB, rr, hla, hlb, hco, hsa, hf)

# The order of the coming tick is fair (computed on the whole alone).
def fair_tick(+parts: +List<M.Part>, +fs: +List<P.Feed>, +g: +List<Bool>, s: P.State) -> Bool:
  match s:
    case P.State{c, o, l, k, f}:
      fair_run(nn(parts), parts, Nat.is_eq(M.later(k), 0n), g, P.work_of(P.pour(fs, l, start(c, o))))

def acc0(+g: +List<Bool>, +s: P.State, +a: P.State, +b: P.State,
  hca: {over(sc(s), g, True{}, sc(a)) == sc(a) : +List<M.Cell>}, hoa: {keep(g, True{}, so(s)) == so(a) : +List<Nat>},
  hcb: {over(sc(s), g, False{}, sc(b)) == sc(b) : +List<M.Cell>}, hob: {keep(g, False{}, so(s)) == so(b) : +List<Nat>}) ->
    AccRel(g, Nil{}, start(sc(s), so(s)), start(sc(a), so(a)), start(sc(b), so(b))):
  ((hca, (hoa, ({==}, (hcb, (hob, ({==}, ({==}, ({==}, {==})))))))), ({==}, ({==}, ({==}, ({==}, {==})))))

# THE TICK THEOREM. A print (Ports.tick) and its two sides of the mask g, each
# run alone with its own feeds: if both sides are closed and the coming tick's
# order is fair, the states stay related and the counters add up.
def tick_rel(+parts: +List<M.Part>, +fs: +List<P.Feed>, +g: +List<Bool>, s: P.State, +a: P.State, +b: P.State,
  H: GRel(g, fs, s, a, b), fair: Yes(fair_tick(parts, fs, g, s)),
  +ct: Yes(closed(g, True{}, parts)), +cf: Yes(closed(g, False{}, parts))) ->
    TickRel(g, fs, P.tick(P.Plant{parts, fs}, s), P.tick(P.Plant{parts, kfeeds(g, True{}, fs)}, a),
      P.tick(P.Plant{parts, kfeeds(g, False{}, fs)}, b)):
  match s:
    case P.State{+c, +o, +l, +k, +f}:
      (hca, h1) = H
      (hoa, h2) = h1
      (hla, h3) = h2
      (hka, h4) = h3
      (hcb, h5) = h4
      (hob, h6) = h5
      (hlb, h7) = h6
      (hkb, hf) = h7
      %Equal.sym(P.After, P.tick(P.Plant{parts, fs}, P.State{c, o, l, k, f}), res(parts, fs, M.later(k), f, P.pour(fs, l, start(c, o))),
          tick_eq(parts, fs, P.State{c, o, l, k, f}, l, k, {==}, {==})) :
        TickRel(g, fs, _, P.tick(P.Plant{parts, kfeeds(g, True{}, fs)}, a), P.tick(P.Plant{parts, kfeeds(g, False{}, fs)}, b))
      %Equal.sym(P.After, P.tick(P.Plant{parts, kfeeds(g, True{}, fs)}, a),
          res(parts, kfeeds(g, True{}, fs), M.later(k), sf(a), P.pour(kfeeds(g, True{}, fs), klevels(g, True{}, fs, l), start(sc(a), so(a)))),
          tick_eq(parts, kfeeds(g, True{}, fs), a, klevels(g, True{}, fs, l), k, hla, hka)) :
        TickRel(g, fs, res(parts, fs, M.later(k), f, P.pour(fs, l, start(c, o))), _, P.tick(P.Plant{parts, kfeeds(g, False{}, fs)}, b))
      %Equal.sym(P.After, P.tick(P.Plant{parts, kfeeds(g, False{}, fs)}, b),
          res(parts, kfeeds(g, False{}, fs), M.later(k), sf(b), P.pour(kfeeds(g, False{}, fs), klevels(g, False{}, fs, l), start(sc(b), so(b)))),
          tick_eq(parts, kfeeds(g, False{}, fs), b, klevels(g, False{}, fs, l), k, hlb, hkb)) :
        TickRel(g, fs, res(parts, fs, M.later(k), f, P.pour(fs, l, start(c, o))),
          res(parts, kfeeds(g, True{}, fs), M.later(k), sf(a), P.pour(kfeeds(g, True{}, fs), klevels(g, True{}, fs, l), start(sc(a), so(a)))), _)
      tick_core(parts, fs, g, M.later(k), f, sf(a), sf(b), P.pour(fs, l, start(c, o)),
        P.pour(kfeeds(g, True{}, fs), klevels(g, True{}, fs, l), start(sc(a), so(a))),
        P.pour(kfeeds(g, False{}, fs), klevels(g, False{}, fs, l), start(sc(b), so(b))),
        pour_rel(fs, g, Nil{}, l, start(c, o), start(sc(a), so(a)), start(sc(b), so(b)),
          acc0(g, P.State{c, o, l, k, f}, a, b, hca, hoa, hcb, hob)),
        hf, fair, ct, cf)

# ---- Many ticks ----

def tick_n(n: Nat, +m: P.Plant, s: P.State) -> P.State:
  match n:
    case 0n:
      s
    case 1n+r:
      tick_n(r, m, ast(P.tick(m, s)))

# Every one of the next n ticks is fair.
def fair_n(n: Nat, +parts: +List<M.Part>, +fs: +List<P.Feed>, +g: +List<Bool>, +s: P.State) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+r:
      fair_tick(parts, fs, g, s) && fair_n(r, parts, fs, g, ast(P.tick(P.Plant{parts, fs}, s)))

def grel_of(+g: +List<Bool>, +fs: +List<P.Feed>, -x: P.After, -xa: P.After, -xb: P.After, t: TickRel(g, fs, x, xa, xb)) ->
    GRel(g, fs, ast(x), ast(xa), ast(xb)):
  (r, rest0) = t
  r

# The tick theorem at tick n (counted from 0): every counter, every tick.
def tick_at(n: Nat, +parts: +List<M.Part>, +fs: +List<P.Feed>, +g: +List<Bool>, +s: P.State, +a: P.State, +b: P.State,
  H: GRel(g, fs, s, a, b), +fair: Yes(fair_n(1n+n, parts, fs, g, s)),
  +ct: Yes(closed(g, True{}, parts)), +cf: Yes(closed(g, False{}, parts))) ->
    TickRel(g, fs, P.tick(P.Plant{parts, fs}, tick_n(n, P.Plant{parts, fs}, s)),
      P.tick(P.Plant{parts, kfeeds(g, True{}, fs)}, tick_n(n, P.Plant{parts, kfeeds(g, True{}, fs)}, a)),
      P.tick(P.Plant{parts, kfeeds(g, False{}, fs)}, tick_n(n, P.Plant{parts, kfeeds(g, False{}, fs)}, b))):
  match n:
    case 0n:
      tick_rel(parts, fs, g, s, a, b, H, M.left(fair_tick(parts, fs, g, s), True{}, fair), ct, cf)
    case 1n+r:
      tick_at(r, parts, fs, g, ast(P.tick(P.Plant{parts, fs}, s)), ast(P.tick(P.Plant{parts, kfeeds(g, True{}, fs)}, a)),
        ast(P.tick(P.Plant{parts, kfeeds(g, False{}, fs)}, b)),
        grel_of(g, fs, P.tick(P.Plant{parts, fs}, s), P.tick(P.Plant{parts, kfeeds(g, True{}, fs)}, a),
          P.tick(P.Plant{parts, kfeeds(g, False{}, fs)}, b),
          tick_rel(parts, fs, g, s, a, b, H,
            M.left(fair_tick(parts, fs, g, s), fair_n(1n+r, parts, fs, g, ast(P.tick(P.Plant{parts, fs}, s))), fair), ct, cf)),
        M.right(fair_tick(parts, fs, g, s), fair_n(1n+r, parts, fs, g, ast(P.tick(P.Plant{parts, fs}, s))), fair), ct, cf)

# ---- Starting alone ----

# A side alone: the same cells, its entries of the order, its feeds' backlogs.
def alone(+g: +List<Bool>, +p: Bool, +fs: +List<P.Feed>, s: P.State) -> P.State:
  match s:
    case P.State{c, o, l, k, f}:
      P.State{c, keep(g, p, o), klevels(g, p, fs, l), k, f}

def or_self(b: Bool) -> {b == b || b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def alone_rel(+g: +List<Bool>, +fs: +List<P.Feed>, s: P.State) -> GRel(g, fs, s, alone(g, True{}, fs, s), alone(g, False{}, fs, s)):
  match s:
    case P.State{+c, +o, +l, +k, +f}:
      (over_self(c, g, True{}), ({==}, ({==}, ({==}, (over_self(c, g, False{}), ({==}, ({==}, ({==}, or_self(f)))))))))
