import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as Rate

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

# ---- The machine with a list of ports ----

# rate is per tick.
type Port is Data:
  Port{cell: Nat, item: M.Item, rate: Rate.Rate}

# levels: each port's backlog, in units of 1 / den(rate), in port order.
type Gen is Data:
  Gen{cells: +List<M.Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, fault: Bool}

type GAfter is Data:
  GAfter{state: Gen, report: M.Report}

type Tank is Data:
  Tank{levels: +List<Nat>, coal: Nat, sand: Nat, work: M.Work}

def coal_count(item: M.Item, n: Nat) -> Nat:
  match item:
    case M.Coal{}:
      n
    case o:
      0n

def sand_count(item: M.Item, n: Nat) -> Nat:
  match item:
    case M.Sand{}:
      n
    case o:
      0n

def tanked(+item: M.Item, level: Nat, +count: Nat, t: Tank) -> Tank:
  match t:
    case Tank{ls, c, s, w}:
      Tank{level <> ls, Nat.add(coal_count(item, count), c), Nat.add(sand_count(item, count), s), w}

def head_level(ls: +List<Nat>) -> Nat:
  match ls:
    case Nil{}:
      0n
    case Con{l, r}:
      l

def tail_levels(ls: +List<Nat>) -> +List<Nat>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, r}:
      r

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

# Each port in turn, as Machine fills coal, then sand.
def feed(ports: +List<Port>, +levels: +List<Nat>, w: M.Work) -> Tank:
  match ports:
    case Nil{}:
      Tank{Nil{}, 0n, 0n, w}
    case Con{Port{cell, +item, rate}, ps}:
      +f = M.fill(M.Feed{Some{cell}, rate}, item, head_level(levels), w)
      tanked(item, level_of(f), count_of(f), feed(ps, tail_levels(levels), work_of(f)))

def pure_all(ports: +List<Port>, +cells: +List<M.Cell>) -> Bool:
  match ports:
    case Nil{}:
      True{}
    case Con{Port{cell, item, rate}, ps}:
      M.port_pure(M.Feed{Some{cell}, rate}, item, cells) && pure_all(ps, cells)

def gclose(+ports: +List<Port>, fault: Bool, clock: Nat, t: Tank) -> GAfter:
  match t:
    case Tank{levels, coal, sand, M.Work{+cells, done, todo, sold, wrong, lost}}:
      +f = fault || (lost || (wrong || Bool.not(pure_all(ports, cells))))
      GAfter{Gen{cells, List.reverse.go(&2, Nat, done, todo), levels, clock, f},
        M.Report{M.deliver(f, sold), coal, sand}}

def grun(+parts: +List<M.Part>, +clock: Nat, t: Tank) -> Tank:
  match t:
    case Tank{levels, coal, sand, w}:
      Tank{levels, coal, sand, M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts,
        Nat.is_eq(clock, 0n), w)}

# One tick.
def gtick(+parts: +List<M.Part>, +ports: +List<Port>, s: Gen) -> GAfter:
  match s:
    case Gen{cells, order, levels, clock, fault}:
      +c = M.later(clock)
      gclose(ports, fault, c, grun(parts, c, feed(ports, levels, M.Work{cells, Nil{}, order, 0n, False{}, False{}})))

def state_of(r: GAfter) -> Gen:
  match r:
    case GAfter{t, x}:
      t

def report_of(r: GAfter) -> M.Report:
  match r:
    case GAfter{t, x}:
      x

def gstep(+parts: +List<M.Part>, +ports: +List<Port>, s: Gen) -> Gen:
  state_of(gtick(parts, ports, s))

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

def keep_ports.put(b: Bool, q: Port, rest: +List<Port>) -> +List<Port>:
  match b:
    case True{}:
      q <> rest
    case False{}:
      rest

def port_cell(q: Port) -> Nat:
  match q:
    case Port{c, k, r}:
      c

def keep_ports(+g: +List<Bool>, +p: Bool, ps: +List<Port>) -> +List<Port>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+q, t}:
      keep_ports.put(has(g, p, port_cell(q)), q, keep_ports(g, p, t))

def keep_levels(+g: +List<Bool>, +p: Bool, ps: +List<Port>, +ls: +List<Nat>) -> +List<Nat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{q, t}:
      keep.put(has(g, p, port_cell(q)), head_level(ls), keep_levels(g, p, t, tail_levels(ls)))

# The state a group starts from when it runs alone: the same cells, its own
# entries of the order and its own ports.
def alone(+g: +List<Bool>, +p: Bool, +ports: +List<Port>, s: Gen) -> Gen:
  match s:
    case Gen{cells, order, levels, clock, fault}:
      Gen{cells, keep(g, p, order), keep_levels(g, p, ports, levels), clock, fault}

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

# Every part of the group hands items and looks only inside it.
def closed_from(parts: +List<M.Part>, +g: +List<Bool>, +p: Bool, +k: Nat) -> Bool:
  match parts:
    case Nil{}:
      True{}
    case Con{+q, t}:
      (Bool.not(has(g, p, k)) || closed_part(g, p, Some{q})) && closed_from(t, g, p, 1n+k)

def closed(+g: +List<Bool>, +p: Bool, +parts: +List<M.Part>) -> Bool:
  closed_from(parts, g, p, 0n)

# ---- Cells of one group laid over others ----

def first(+g: +List<Bool>) -> Bool:
  side(g, 0n)

def tail(g: +List<Bool>) -> +List<Bool>:
  match g:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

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
