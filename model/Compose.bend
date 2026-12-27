import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as Rate

# ---- Any number of ports ----

# One inlet: the item it carries and the belt it fills at its own rate.
type Port is Data:
  Port{item: M.Item, feed: M.Feed}

# Machine.Machine with a list of inlets in place of one coal and one sand feed.
type Plant is Data:
  Plant{parts: +List<M.Part>, ports: +List<Port>}

# Machine.State with one backlog per inlet, in the order of the ports.
type Stock is Data:
  Stock{cells: +List<M.Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, fault: Bool}

# The backlogs after this tick's feeding, what the coal and the sand inlets
# placed, and the work so far.
type Fed is Data:
  Fed{levels: +List<Nat>, coal: Nat, sand: Nat, work: M.Work}

type Beat is Data:
  Beat{stock: Stock, report: M.Report}

def level_of(f: M.Fill) -> Nat:
  match f:
    case M.Fill{level, count, w}:
      level

def count_of(f: M.Fill) -> Nat:
  match f:
    case M.Fill{level, count, w}:
      count

def work_of(f: M.Fill) -> M.Work:
  match f:
    case M.Fill{level, count, w}:
      w

def first(levels: +List<Nat>) -> Nat:
  match levels:
    case Nil{}:
      0n
    case Con{l, t}:
      l

def rest(levels: +List<Nat>) -> +List<Nat>:
  match levels:
    case Nil{}:
      Nil{}
    case Con{l, t}:
      t

def note(item: M.Item, level: Nat, count: Nat, f: Fed) -> Fed:
  match item f:
    case M.Coal{} Fed{levels, coal, sand, w}:
      Fed{level <> levels, Nat.add(count, coal), sand, w}
    case M.Sand{} Fed{levels, coal, sand, w}:
      Fed{level <> levels, coal, Nat.add(count, sand), w}
    case M.Silicon{} Fed{levels, coal, sand, w}:
      Fed{level <> levels, coal, sand, w}

# Every inlet feeds its belt, in the order of the ports.
def feed(ports: +List<Port>, +levels: +List<Nat>, +w: M.Work) -> Fed:
  match ports:
    case Nil{}:
      Fed{Nil{}, 0n, 0n, w}
    case Con{Port{+item, f}, more}:
      +g = M.fill(f, item, first(levels), w)
      note(item, level_of(g), count_of(g), feed(more, rest(levels), work_of(g)))

# No inlet belt holds a foreign item.
def clean(ports: +List<Port>, +cells: +List<M.Cell>) -> Bool:
  match ports:
    case Nil{}:
      True{}
    case Con{Port{item, f}, more}:
      M.port_pure(f, item, cells) && clean(more, cells)

def seal(+fault: Bool, cells: +List<M.Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, sold: Nat,
  coal: Nat, sand: Nat) -> Beat:
  Beat{Stock{cells, order, levels, clock, fault}, M.Report{M.deliver(fault, sold), coal, sand}}

def shut(ports: +List<Port>, w: M.Work, levels: +List<Nat>, coal: Nat, sand: Nat, clock: Nat, fault: Bool) -> Beat:
  match w:
    case M.Work{+cells, done, todo, sold, wrong, lost}:
      seal(fault || (lost || (wrong || Bool.not(clean(ports, cells)))), cells,
        List.reverse.go(&2, Nat, done, todo), levels, clock, sold, coal, sand)

# Four updates per part, as in Machine.with_sand.
def fuel(parts: +List<M.Part>) -> Nat:
  Nat.mul(4n, List.length(&2, M.Part, parts))

def wind(+parts: +List<M.Part>, ports: +List<Port>, f: Fed, +clock: Nat, fault: Bool) -> Beat:
  match f:
    case Fed{levels, coal, sand, w}:
      shut(ports, M.run(fuel(parts), parts, Nat.is_eq(clock, 0n), w), levels, coal, sand, clock, fault)

# One tick: Machine.tick with every port fed in turn.
def tick(p: Plant, s: Stock) -> Beat:
  match p s:
    case Plant{parts, +ports} Stock{cells, order, levels, clock, fault}:
      wind(parts, ports, feed(ports, levels, M.Work{cells, Nil{}, order, 0n, False{}, False{}}),
        M.later(clock), fault)

# ---- Two plants side by side ----

# The second plant's cells follow the first's n cells.
def lift_exit(n: Nat, e: M.Exit) -> M.Exit:
  match e:
    case M.Into{i, side}:
      M.Into{Nat.add(n, i), side}
    case o:
      o

def lift_exits(+n: Nat, es: +List<M.Exit>) -> +List<M.Exit>:
  match es:
    case Nil{}:
      Nil{}
    case Con{e, t}:
      lift_exit(n, e) <> lift_exits(n, t)

def lift_part(+n: Nat, p: M.Part) -> M.Part:
  match p:
    case M.Track{speed, exit, aligned}:
      M.Track{speed, lift_exit(n, exit), aligned}
    case M.Oven{on, gain, full, outs}:
      M.Oven{on, gain, full, lift_exits(n, outs)}
    case M.Fixed{}:
      M.Fixed{}

def lift_parts(+n: Nat, ps: +List<M.Part>) -> +List<M.Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, t}:
      lift_part(n, p) <> lift_parts(n, t)

def lift_cell(n: Nat, c: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match c:
    case None{}:
      None{}
    case Some{i}:
      Some{Nat.add(n, i)}

def lift_port(n: Nat, p: Port) -> Port:
  match p:
    case Port{item, M.Feed{cell, rate}}:
      Port{item, M.Feed{lift_cell(n, cell), rate}}

def lift_ports(+n: Nat, ps: +List<Port>) -> +List<Port>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, t}:
      lift_port(n, p) <> lift_ports(n, t)

def lift_all(+n: Nat, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{i, t}:
      Nat.add(n, i) <> lift_all(n, t)

def size(p: Plant) -> Nat:
  match p:
    case Plant{parts, ports}:
      List.length(&2, M.Part, parts)

def join(a: Plant, b: Plant) -> Plant:
  match a b:
    case Plant{+pa, qa} Plant{pb, qb}:
      Plant{List.append(&2, M.Part, pa, lift_parts(List.length(&2, M.Part, pa), pb)),
        List.append(&2, Port, qa, lift_ports(List.length(&2, M.Part, pa), qb))}

# ---- A group inside a larger machine ----

# Where a group's cells lie in the whole: alone, first, or after other cells.
type Side is Data:
  Alone{}
  Before{post: +List<M.Cell>}
  After{k: Nat, pre: +List<M.Cell>}

# How far the group's indices move.
def shift(s: Side) -> Nat:
  match s:
    case Alone{}:
      0n
    case Before{post}:
      0n
    case After{k, pre}:
      k

def wrap(s: Side, cells: +List<M.Cell>) -> +List<M.Cell>:
  match s:
    case Alone{}:
      cells
    case Before{post}:
      List.append(&2, M.Cell, cells, post)
    case After{k, pre}:
      List.append(&2, M.Cell, pre, cells)

# The offset of a group that follows other cells is their number.
def Fit(s: Side) -> Data:
  match s:
    case Alone{}:
      Unit
    case Before{post}:
      Unit
    case After{k, pre}:
      {List.length(&2, M.Cell, pre) == k : Nat}

def look_before(n: Nat, cells: +List<M.Cell>, -post: +List<M.Cell>, i: Nat, good: M.Good(n, cells),
  lt: I.covers(1n+i, n)) ->
    {M.look(cells, i) == M.look(List.append(&2, M.Cell, cells, post), i) : Maybe<&2, M.Cell>}:
  match n cells i:
    case 0n Nil{} i:
      Empty.absurd({M.look(Nil{}, i) == M.look(List.append(&2, M.Cell, Nil{}, post), i) : Maybe<&2, M.Cell>}, lt)
    case 0n Con{c, t} i:
      Empty.absurd({M.look(c <> t, i) == M.look(List.append(&2, M.Cell, c <> t, post), i) : Maybe<&2, M.Cell>}, good)
    case 1n+p Nil{} i:
      Empty.absurd({M.look(Nil{}, i) == M.look(List.append(&2, M.Cell, Nil{}, post), i) : Maybe<&2, M.Cell>}, good)
    case 1n+p Con{c, t} 0n:
      {==}
    case 1n+p Con{c, t} 1n+j:
      (fine, rest) = good
      look_before(p, t, post, j, rest, lt)

def look_after(pre: +List<M.Cell>, -cells: +List<M.Cell>, -i: Nat) ->
    {M.look(cells, i) == M.look(List.append(&2, M.Cell, pre, cells), Nat.add(List.length(&2, M.Cell, pre), i)) :
      Maybe<&2, M.Cell>}:
  match pre:
    case Nil{}:
      {==}
    case Con{c, t}:
      look_after(t, cells, i)

def look_in(s: Side, fit: Fit(s), n: Nat, cells: +List<M.Cell>, i: Nat, good: M.Good(n, cells),
  lt: I.covers(1n+i, n)) ->
    {M.look(cells, i) == M.look(wrap(s, cells), Nat.add(shift(s), i)) : Maybe<&2, M.Cell>}:
  match s:
    case Alone{}:
      {==}
    case Before{post}:
      look_before(n, cells, post, i, good, lt)
    case After{k, pre}:
      %fit : {M.look(cells, i) == M.look(List.append(&2, M.Cell, pre, cells), Nat.add(_, i)) : Maybe<&2, M.Cell>}
      look_after(pre, cells, i)

def put_before(n: Nat, cells: +List<M.Cell>, -post: +List<M.Cell>, i: Nat, -c: M.Cell, good: M.Good(n, cells),
  lt: I.covers(1n+i, n)) ->
    {List.append(&2, M.Cell, M.put(cells, i, c), post) == M.put(List.append(&2, M.Cell, cells, post), i, c) :
      +List<M.Cell>}:
  match n cells i:
    case 0n Nil{} i:
      Empty.absurd({List.append(&2, M.Cell, M.put(Nil{}, i, c), post) ==
        M.put(List.append(&2, M.Cell, Nil{}, post), i, c) : +List<M.Cell>}, lt)
    case 0n Con{h, t} i:
      Empty.absurd({List.append(&2, M.Cell, M.put(h <> t, i, c), post) ==
        M.put(List.append(&2, M.Cell, h <> t, post), i, c) : +List<M.Cell>}, good)
    case 1n+p Nil{} i:
      Empty.absurd({List.append(&2, M.Cell, M.put(Nil{}, i, c), post) ==
        M.put(List.append(&2, M.Cell, Nil{}, post), i, c) : +List<M.Cell>}, good)
    case 1n+p Con{h, t} 0n:
      {==}
    case 1n+p Con{h, t} 1n+j:
      (fine, rest) = good
      Equal.cong(+List<M.Cell>, +List<M.Cell>, x => h <> x, List.append(&2, M.Cell, M.put(t, j, c), post),
        M.put(List.append(&2, M.Cell, t, post), j, c), put_before(p, t, post, j, c, rest, lt))

def put_after(pre: +List<M.Cell>, -cells: +List<M.Cell>, -i: Nat, -c: M.Cell) ->
    {List.append(&2, M.Cell, pre, M.put(cells, i, c)) ==
      M.put(List.append(&2, M.Cell, pre, cells), Nat.add(List.length(&2, M.Cell, pre), i), c) : +List<M.Cell>}:
  match pre:
    case Nil{}:
      {==}
    case Con{h, t}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, x => h <> x, List.append(&2, M.Cell, t, M.put(cells, i, c)),
        M.put(List.append(&2, M.Cell, t, cells), Nat.add(List.length(&2, M.Cell, t), i), c),
        put_after(t, cells, i, c))

def put_in(s: Side, fit: Fit(s), n: Nat, cells: +List<M.Cell>, i: Nat, -c: M.Cell, good: M.Good(n, cells),
  lt: I.covers(1n+i, n)) ->
    {wrap(s, M.put(cells, i, c)) == M.put(wrap(s, cells), Nat.add(shift(s), i), c) : +List<M.Cell>}:
  match s:
    case Alone{}:
      {==}
    case Before{post}:
      put_before(n, cells, post, i, c, good, lt)
    case After{k, pre}:
      %fit : {List.append(&2, M.Cell, pre, M.put(cells, i, c)) ==
        M.put(List.append(&2, M.Cell, pre, cells), Nat.add(_, i), c) : +List<M.Cell>}
      put_after(pre, cells, i, c)

# The group's queue t behind the whole's: every entry moved by k, one at a time.
def glue(+k: Nat, t: +List<Nat>, acc: +List<Nat>) -> +List<Nat>:
  match t:
    case Nil{}:
      acc
    case Con{j, r}:
      glue(k, r, List.append(&2, Nat, acc, [Nat.add(k, j)]))

def glue_snoc(+k: Nat, t: +List<Nat>, -j: Nat, +acc: +List<Nat>) ->
    {glue(k, List.append(&2, Nat, t, [j]), acc) == List.append(&2, Nat, glue(k, t, acc), [Nat.add(k, j)]) :
      +List<Nat>}:
  match t:
    case Nil{}:
      {==}
    case Con{h, r}:
      glue_snoc(k, r, j, List.append(&2, Nat, acc, [Nat.add(k, h)]))

def wake_in(+k: Nat, woke: Bool, -i: Nat, +t: +List<Nat>, +acc: +List<Nat>) ->
    {glue(k, M.wake(woke, i, t), acc) == M.wake(woke, Nat.add(k, i), glue(k, t, acc)) : +List<Nat>}:
  match woke:
    case True{}:
      glue_snoc(k, t, i, acc)
    case False{}:
      {==}

# What surrounds a group's work: the other cells, the whole's own lists and counts.
type Frame is Data:
  Frame{side: Side, done: +List<Nat>, todo: +List<Nat>, sold: Nat, wrong: Bool, lost: Bool}

def side_of(f: Frame) -> Side:
  match f:
    case Frame{side, done, todo, sold, wrong, lost}:
      side

def done_of(f: Frame) -> +List<Nat>:
  match f:
    case Frame{side, done, todo, sold, wrong, lost}:
      done

def todo_of(f: Frame) -> +List<Nat>:
  match f:
    case Frame{side, done, todo, sold, wrong, lost}:
      todo

def sold_of(f: Frame) -> Nat:
  match f:
    case Frame{side, done, todo, sold, wrong, lost}:
      sold

def wrong_of(f: Frame) -> Bool:
  match f:
    case Frame{side, done, todo, sold, wrong, lost}:
      wrong

def lost_of(f: Frame) -> Bool:
  match f:
    case Frame{side, done, todo, sold, wrong, lost}:
      lost

def base(f: Frame) -> Nat:
  shift(side_of(f))

# A group's work seen inside the frame. The group's done list is not used.
def embed(+f: Frame, w: M.Work) -> M.Work:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      M.Work{wrap(side_of(f), cells), done_of(f), glue(base(f), todo, todo_of(f)), Nat.add(sold, sold_of(f)),
        wrong || wrong_of(f), lost_of(f)}

def embed_some(f: Frame, o: Maybe<&2, M.Work>) -> Maybe<&2, M.Work>:
  match o:
    case None{}:
      None{}
    case Some{w}:
      Some{embed(f, w)}

def embed_moved(f: Frame, r: M.Moved) -> M.Moved:
  match r:
    case M.Moved{c, w}:
      M.Moved{c, embed(f, w)}

def embed_sent(f: Frame, o: Maybe<&2, M.Sent>) -> Maybe<&2, M.Sent>:
  match o:
    case None{}:
      None{}
    case Some{M.Sent{t, w}}:
      Some{M.Sent{t, embed(f, w)}}

# Every exit stays inside the group's n cells.
def Near(n: Nat, e: M.Exit) -> Data:
  match e:
    case M.Wall{}:
      Unit
    case M.Sink{}:
      Unit
    case M.Into{i, side}:
      I.covers(1n+i, n)

def NearAll(+n: Nat, es: +List<M.Exit>) -> Data:
  match es:
    case Nil{}:
      Unit
    case Con{e, t}:
      M.Both(Near(n, e), NearAll(n, t))

def Shut(+n: Nat, p: Maybe<&2, M.Part>) -> Data:
  match p:
    case None{}:
      Unit
    case Some{M.Track{speed, exit, aligned}}:
      Near(n, exit)
    case Some{M.Oven{on, gain, full, outs}}:
      NearAll(n, outs)
    case Some{M.Fixed{}}:
      Unit

# No part passes an item out of the group.
def Closed(+n: Nat, parts: +List<M.Part>) -> Data:
  match parts:
    case Nil{}:
      Unit
    case Con{p, t}:
      M.Both(Shut(n, Some{p}), Closed(n, t))

def held_good(-n: Nat, -k: Nat, -m: Nat, w: M.Work, ok: M.Held(n, k, m, w)) -> M.Good(n, M.cells_of(w)):
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      (good, rest) = ok
      good

def same_work(-a: +List<M.Cell>, -b: +List<M.Cell>, -d: +List<Nat>, -t: +List<Nat>, -u: +List<Nat>, -s: Nat,
  -x: Bool, -l: Bool, cells: {a == b : +List<M.Cell>}, todo: {t == u : +List<Nat>}) ->
    {Some{M.Work{a, d, t, s, x, l}} == Some{M.Work{b, d, u, s, x, l}} : Maybe<&2, M.Work>}:
  %cells : {Some{M.Work{a, d, t, s, x, l}} == Some{M.Work{_, d, u, s, x, l}} : Maybe<&2, M.Work>}
  %todo : {Some{M.Work{a, d, t, s, x, l}} == Some{M.Work{a, d, _, s, x, l}} : Maybe<&2, M.Work>}
  {==}

def stored_in(+f: Frame, +fit: Fit(side_of(f)), got: Maybe<&2, M.Cell>, +woke: Bool, +i: Nat, +n: Nat, w: M.Work,
  good: M.Good(n, M.cells_of(w)), lt: I.covers(1n+i, n)) ->
    {embed_some(f, M.stored(got, woke, i, w)) == M.stored(got, woke, Nat.add(base(f), i), embed(f, w)) :
      Maybe<&2, M.Work>}:
  match got:
    case None{}:
      {==}
    case Some{c}:
      match w:
        case M.Work{+cells, done, +todo, sold, wrong, lost}:
          same_work(wrap(side_of(f), M.put(cells, i, c)), M.put(wrap(side_of(f), cells), Nat.add(base(f), i), c),
            done_of(f), glue(base(f), M.wake(woke, i, todo), todo_of(f)),
            M.wake(woke, Nat.add(base(f), i), glue(base(f), todo, todo_of(f))), Nat.add(sold, sold_of(f)),
            wrong || wrong_of(f), lost_of(f), put_in(side_of(f), fit, n, cells, i, c, good, lt),
            wake_in(base(f), woke, i, todo, todo_of(f)))

def hand_in(+f: Frame, +fit: Fit(side_of(f)), target: Maybe<&2, M.Cell>, +i: Nat, +side: Bool, +item: M.Item, +n: Nat, w: M.Work,
  good: M.Good(n, M.cells_of(w)), lt: I.covers(1n+i, n)) ->
    {embed_some(f, M.hand(target, i, side, item, w)) ==
      M.hand(target, Nat.add(base(f), i), side, item, embed(f, w)) : Maybe<&2, M.Work>}:
  match target:
    case None{}:
      {==}
    case Some{+c}:
      stored_in(f, fit, M.receive(c, side, item), M.asleep(c), i, n, w, good, lt)

def ship_in(+f: Frame, item: M.Item, w: M.Work) ->
    {Some{embed(f, M.ship(item, w))} == Some{M.ship(item, embed(f, w))} : Maybe<&2, M.Work>}:
  match item w:
    case M.Silicon{} M.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case M.Coal{} M.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case M.Sand{} M.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def offer_in(+f: Frame, +fit: Fit(side_of(f)), exit: M.Exit, +item: M.Item, +n: Nat, w: M.Work, +good: M.Good(n, M.cells_of(w)),
  +near: Near(n, exit)) ->
    {embed_some(f, M.offer(exit, item, w)) == M.offer(lift_exit(base(f), exit), item, embed(f, w)) :
      Maybe<&2, M.Work>}:
  match exit:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      ship_in(f, item, w)
    case M.Into{+i, +side}:
      match w:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          %look_in(side_of(f), fit, n, cells, i, good, near) :
            {embed_some(f, M.hand(M.look(cells, i), i, side, item, M.Work{cells, done, todo, sold, wrong, lost})) ==
              M.hand(_, Nat.add(base(f), i), side, item, embed(f, M.Work{cells, done, todo, sold, wrong, lost})) :
              Maybe<&2, M.Work>}
          hand_in(f, fit, M.look(cells, i), i, side, item, n, M.Work{cells, done, todo, sold, wrong, lost}, good, near)

def exits_in(+f: Frame, +fit: Fit(side_of(f)), end: Bool, +exit: M.Exit, +item: M.Item, +n: Nat, +k: Nat, +m: Nat, +w: M.Work,
  ok: M.Held(n, k, m, w), near: Near(n, exit)) ->
    {embed_some(f, M.exits(end, exit, item, w)) == M.exits(end, lift_exit(base(f), exit), item, embed(f, w)) :
      Maybe<&2, M.Work>}:
  match end:
    case True{}:
      offer_in(f, fit, exit, item, n, w, held_good(n, k, m, w, ok), near)
    case False{}:
      {==}

# ---- Belts ----

def one_in(+f: Frame, left: Maybe<&2, M.Work>, a: M.Item, +p: U32, w: M.Work) ->
    {embed_moved(f, M.one.go(left, a, p, w)) == M.one.go(embed_some(f, left), a, p, embed(f, w)) : M.Moved}:
  match left:
    case Some{v}:
      {==}
    case None{}:
      {==}

def move1_in(+f: Frame, +fit: Fit(side_of(f)), +a: M.Item, +p: U32, +exit: M.Exit, +n: Nat, +k: Nat, +m: Nat, +w: M.Work,
  ok: M.Held(n, k, m, w), near: Near(n, exit)) ->
    {embed_moved(f, M.move1(a, p, exit, w)) == M.move1(a, p, lift_exit(base(f), exit), embed(f, w)) : M.Moved}:
  %exits_in(f, fit, U32.is_le(M.one(), p), exit, a, n, k, m, w, ok, near) :
    {embed_moved(f, M.move1(a, p, exit, w)) == M.one.go(_, a, p, embed(f, w)) : M.Moved}
  one_in(f, M.leave(p, exit, a, w), a, p, w)

def two_in(+f: Frame, +fit: Fit(side_of(f)), left: Maybe<&2, M.Work>, a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32,
  +limit: U32, +exit: M.Exit, +n: Nat, +k: Nat, +m: Nat, +w: M.Work, sent: M.MaybeHeld(n, k, 1n+m, left),
  near: Near(n, exit)) ->
    {embed_moved(f, M.two.go(left, a, p, b, q, speed, limit, exit, w)) ==
      M.two.go(embed_some(f, left), a, p, b, q, speed, limit, lift_exit(base(f), exit), embed(f, w)) : M.Moved}:
  match left:
    case Some{+v}:
      move1_in(f, fit, b, M.lead(q, speed, limit), exit, n, k, 1n+m, v, sent, near)
    case None{}:
      {==}

def move2_in(+f: Frame, +fit: Fit(side_of(f)), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit,
  +n: Nat, +k: Nat, +m: Nat, +w: M.Work, +ok: M.Held(n, k, m, w), +near: Near(n, exit)) ->
    {embed_moved(f, M.move2(a, p, b, q, speed, limit, exit, w)) ==
      M.move2(a, p, b, q, speed, limit, lift_exit(base(f), exit), embed(f, w)) : M.Moved}:
  %exits_in(f, fit, U32.is_le(M.one(), p), exit, a, n, k, m, w, ok, near) :
    {embed_moved(f, M.move2(a, p, b, q, speed, limit, exit, w)) ==
      M.two.go(_, a, p, b, q, speed, limit, lift_exit(base(f), exit), embed(f, w)) : M.Moved}
  two_in(f, fit, M.leave(p, exit, a, w), a, p, b, q, speed, limit, exit, n, k, m, w,
    M.exits_ok(U32.is_le(M.one(), p), exit, a, n, k, m, w, ok), near)

def three_in(+f: Frame, +fit: Fit(side_of(f)), left: Maybe<&2, M.Work>, a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32,
  +speed: U32, +limit: U32, +exit: M.Exit, +n: Nat, +k: Nat, +m: Nat, +w: M.Work,
  sent: M.MaybeHeld(n, k, 1n+m, left), near: Near(n, exit)) ->
    {embed_moved(f, M.three.go(left, a, p, b, q, c, r, speed, limit, exit, w)) ==
      M.three.go(embed_some(f, left), a, p, b, q, c, r, speed, limit, lift_exit(base(f), exit), embed(f, w)) :
      M.Moved}:
  match left:
    case Some{+v}:
      move2_in(f, fit, b, M.lead(q, speed, limit), c, r, speed, limit, exit, n, k, 1n+m, v, sent, near)
    case None{}:
      {==}

def move3_in(+f: Frame, +fit: Fit(side_of(f)), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32,
  +limit: U32, +exit: M.Exit, +n: Nat, +k: Nat, +m: Nat, +w: M.Work, +ok: M.Held(n, k, m, w),
  +near: Near(n, exit)) ->
    {embed_moved(f, M.move3(a, p, b, q, c, r, speed, limit, exit, w)) ==
      M.move3(a, p, b, q, c, r, speed, limit, lift_exit(base(f), exit), embed(f, w)) : M.Moved}:
  %exits_in(f, fit, U32.is_le(M.one(), p), exit, a, n, k, m, w, ok, near) :
    {embed_moved(f, M.move3(a, p, b, q, c, r, speed, limit, exit, w)) ==
      M.three.go(_, a, p, b, q, c, r, speed, limit, lift_exit(base(f), exit), embed(f, w)) : M.Moved}
  three_in(f, fit, M.leave(p, exit, a, w), a, p, b, q, c, r, speed, limit, exit, n, k, m, w,
    M.exits_ok(U32.is_le(M.one(), p), exit, a, n, k, m, w, ok), near)

def roll_in(+f: Frame, +fit: Fit(side_of(f)), load: M.Load, +nap: Nat, +speed: U32, +exit: M.Exit, +limit: U32, +n: Nat, +k: Nat,
  +m: Nat, +w: M.Work, ok: M.Held(n, k, m, w), near: Near(n, exit)) ->
    {embed_moved(f, M.roll(load, nap, speed, exit, limit, w)) ==
      M.roll(load, nap, speed, lift_exit(base(f), exit), limit, embed(f, w)) : M.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{a, p}:
      move1_in(f, fit, a, M.lead(p, speed, limit), exit, n, k, m, w, ok, near)
    case M.Two{a, p, b, q}:
      move2_in(f, fit, a, M.lead(p, speed, limit), b, q, speed, limit, exit, n, k, m, w, ok, near)
    case M.Three{a, p, b, q, c, r}:
      move3_in(f, fit, a, M.lead(p, speed, limit), b, q, c, r, speed, limit, exit, n, k, m, w, ok, near)

def low_in(s: Side, fit: Fit(s), exit: M.Exit, n: Nat, cells: +List<M.Cell>, good: M.Good(n, cells), near: Near(n, exit)) ->
    {M.next_low(exit, cells) == M.next_low(lift_exit(shift(s), exit), wrap(s, cells)) : U32}:
  match exit:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}
    case M.Into{i, side}:
      Equal.cong(Maybe<&2, M.Cell>, U32, x => M.low_of(x), M.look(cells, i),
        M.look(wrap(s, cells), Nat.add(shift(s), i)), look_in(s, fit, n, cells, i, good, near))

def limit_in(s: Side, fit: Fit(s), aligned: Bool, exit: M.Exit, n: Nat, cells: +List<M.Cell>, good: M.Good(n, cells),
  near: Near(n, exit)) ->
    {M.limit(aligned, exit, cells) == M.limit(aligned, lift_exit(shift(s), exit), wrap(s, cells)) : U32}:
  match aligned:
    case True{}:
      Equal.cong(U32, U32, x => M.rounded((M.one() - M.above(M.gap(), x) : U32)), M.next_low(exit, cells),
        M.next_low(lift_exit(shift(s), exit), wrap(s, cells)), low_in(s, fit, exit, n, cells, good, near))
    case False{}:
      {==}

# ---- Smelters ----

def due_in(+f: Frame, +fit: Fit(side_of(f)), now: Bool, +exit: M.Exit, +n: Nat, +k: Nat, +m: Nat, +w: M.Work, ok: M.Held(n, k, m, w),
  near: Near(n, exit)) ->
    {embed_some(f, M.due(now, exit, w)) == M.due(now, lift_exit(base(f), exit), embed(f, w)) : Maybe<&2, M.Work>}:
  match now:
    case True{}:
      offer_in(f, fit, exit, M.Silicon{}, n, w, held_good(n, k, m, w, ok), near)
    case False{}:
      {==}

def try_in(+f: Frame, sent: Maybe<&2, M.Work>, +j: Nat, rest: Unit -> Maybe<&2, M.Sent>,
  whole: Unit -> Maybe<&2, M.Sent>, next: @u:Unit -> {embed_sent(f, rest(u)) == whole(u) : Maybe<&2, M.Sent>}) ->
    {embed_sent(f, M.try(sent, j, rest)) == M.try(embed_some(f, sent), j, whole) : Maybe<&2, M.Sent>}:
  match sent:
    case Some{v}:
      {==}
    case None{}:
      next(Unit{})

def seek_in(+f: Frame, +fit: Fit(side_of(f)), outs: +List<M.Exit>, +j: Nat, +turn: Nat, +late: Bool, +n: Nat, +k: Nat, +m: Nat,
  +w: M.Work, +ok: M.Held(n, k, m, w), nears: NearAll(n, outs)) ->
    {embed_sent(f, M.seek(outs, j, turn, late, w)) ==
      M.seek(lift_exits(base(f), outs), j, turn, late, embed(f, w)) : Maybe<&2, M.Sent>}:
  match outs:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      (near, more) = nears
      %due_in(f, fit, Bool.not(Bool.xor(Nat.is_le(turn, j), late)), e, n, k, m, w, ok, near) :
        {embed_sent(f, M.seek(e <> rest, j, turn, late, w)) ==
          M.try(_, j, u => M.seek(lift_exits(base(f), rest), 1n+j, turn, late, embed(f, w))) : Maybe<&2, M.Sent>}
      try_in(f, M.due(Bool.not(Bool.xor(Nat.is_le(turn, j), late)), e, w), j,
        u => M.seek(rest, 1n+j, turn, late, w),
        u => M.seek(lift_exits(base(f), rest), 1n+j, turn, late, embed(f, w)),
        u => seek_in(f, fit, rest, 1n+j, turn, late, n, k, m, w, ok, more))

def or_early_in(+f: Frame, +fit: Fit(side_of(f)), found: Maybe<&2, M.Sent>, +outs: +List<M.Exit>, +turn: Nat, +n: Nat, +k: Nat, +m: Nat,
  +w: M.Work, ok: M.Held(n, k, m, w), nears: NearAll(n, outs)) ->
    {embed_sent(f, M.or_early(found, outs, turn, w)) ==
      M.or_early(embed_sent(f, found), lift_exits(base(f), outs), turn, embed(f, w)) : Maybe<&2, M.Sent>}:
  match found:
    case Some{M.Sent{t, v}}:
      {==}
    case None{}:
      seek_in(f, fit, outs, 0n, turn, False{}, n, k, m, w, ok, nears)

def unload_in(+f: Frame, +fit: Fit(side_of(f)), +outs: +List<M.Exit>, +turn: Nat, +n: Nat, +k: Nat, +m: Nat, +w: M.Work,
  +ok: M.Held(n, k, m, w), +nears: NearAll(n, outs)) ->
    {embed_sent(f, M.unload(outs, turn, w)) == M.unload(lift_exits(base(f), outs), turn, embed(f, w)) :
      Maybe<&2, M.Sent>}:
  %seek_in(f, fit, outs, 0n, turn, True{}, n, k, m, w, ok, nears) :
    {embed_sent(f, M.unload(outs, turn, w)) ==
      M.or_early(_, lift_exits(base(f), outs), turn, embed(f, w)) : Maybe<&2, M.Sent>}
  or_early_in(f, fit, M.seek(outs, 0n, turn, True{}, w), outs, turn, n, k, m, w, ok, nears)

def crafted_in(+f: Frame, out: Maybe<&2, M.Sent>, coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat,
  w: M.Work) ->
    {embed_moved(f, M.crafted(out, coal, sand, made, progress, turn, w)) ==
      M.crafted(embed_sent(f, out), coal, sand, made, progress, turn, embed(f, w)) : M.Moved}:
  match out:
    case Some{M.Sent{t, v}}:
      {==}
    case None{}:
      {==}

def heat_in(+f: Frame, +fit: Fit(side_of(f)), unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32,
  +turn: Nat, +outs: +List<M.Exit>, +n: Nat, +k: Nat, +m: Nat, +w: M.Work, ok: M.Held(n, k, m, w),
  nears: NearAll(n, outs)) ->
    {embed_moved(f, M.heat(unfinished, coal, sand, made, progress, full, turn, outs, w)) ==
      M.heat(unfinished, coal, sand, made, progress, full, turn, lift_exits(base(f), outs), embed(f, w)) : M.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %unload_in(f, fit, outs, turn, n, k, m, w, ok, nears) :
        {embed_moved(f, M.crafted(M.unload(outs, turn, w), coal, sand, made, M.within((progress - full : U32)),
            turn, w)) ==
          M.crafted(_, coal, sand, made, M.within((progress - full : U32)), turn, embed(f, w)) : M.Moved}
      crafted_in(f, M.unload(outs, turn, w), coal, sand, made, M.within((progress - full : U32)), turn, w)

def cook_in(+f: Frame, +fit: Fit(side_of(f)), ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32,
  +full: U32, +outs: +List<M.Exit>, +n: Nat, +k: Nat, +m: Nat, +w: M.Work, ok: M.Held(n, k, m, w),
  nears: NearAll(n, outs)) ->
    {embed_moved(f, M.cook(ready, coal, sand, made, progress, turn, gain, full, outs, w)) ==
      M.cook(ready, coal, sand, made, progress, turn, gain, full, lift_exits(base(f), outs), embed(f, w)) :
      M.Moved}:
  match ready coal sand:
    case True{} 1n++c 2n++s:
      heat_in(f, fit, U32.is_lt(M.rounded((progress + gain : U32)), full), c, s, made,
        M.rounded((progress + gain : U32)), full, turn, outs, n, k, m, w, ok, nears)
    case True{} 0n s:
      {==}
    case True{} 1n+c 0n:
      {==}
    case True{} 1n+c 1n:
      {==}
    case False{} c s:
      {==}

def dumped_in(+f: Frame, out: Maybe<&2, M.Sent>, coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat,
  w: M.Work) ->
    {embed_moved(f, M.dumped(out, coal, sand, made, progress, turn, w)) ==
      M.dumped(embed_sent(f, out), coal, sand, made, progress, turn, embed(f, w)) : M.Moved}:
  match out:
    case Some{M.Sent{t, v}}:
      {==}
    case None{}:
      {==}

def dump_in(+f: Frame, +fit: Fit(side_of(f)), fire: Bool, +outs: +List<M.Exit>, +n: Nat, +k: Nat, +m: Nat, r: M.Moved,
  ok: M.Went(n, k, m, r), nears: NearAll(n, outs)) ->
    {embed_moved(f, M.dump(fire, outs, r)) == M.dump(fire, lift_exits(base(f), outs), embed_moved(f, r)) :
      M.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      match r:
        case M.Moved{M.Smelt{coal, sand, 1n++made, progress, +turn}, +w}:
          (fine, rest) = ok
          (awake, held) = rest
          %unload_in(f, fit, outs, turn, n, k, m, w, held, nears) :
            {embed_moved(f, M.dumped(M.unload(outs, turn, w), coal, sand, made, progress, turn, w)) ==
              M.dumped(_, coal, sand, made, progress, turn, embed(f, w)) : M.Moved}
          dumped_in(f, M.unload(outs, turn, w), coal, sand, made, progress, turn, w)
        case M.Moved{M.Smelt{coal, sand, 0n, progress, turn}, w}:
          {==}
        case M.Moved{M.Belt{load, low, nap}, w}:
          {==}
        case M.Moved{M.Still{}, w}:
          {==}

# ---- One update ----

def lift_maybe(+n: Nat, p: Maybe<&2, M.Part>) -> Maybe<&2, M.Part>:
  match p:
    case None{}:
      None{}
    case Some{q}:
      Some{lift_part(n, q)}

# An update inside the frame is the group's own update, moved.
def update_in(+f: Frame, +fit: Fit(side_of(f)), part: Maybe<&2, M.Part>, c: M.Cell, +fire: Bool, +n: Nat, +k: Nat, +m: Nat, +w: M.Work,
  fine: M.Fine(c), +ok: M.Held(n, k, m, w), +shut: Shut(n, part)) ->
    {embed_moved(f, M.update(part, c, fire, w)) == M.update(lift_maybe(base(f), part), c, fire, embed(f, w)) :
      M.Moved}:
  match part:
    case None{}:
      {==}
    case Some{M.Fixed{}}:
      {==}
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{load, +low, +nap}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              (+good, more) = ok
              %limit_in(side_of(f), fit, aligned, exit, n, cells, good, shut) :
                {embed_moved(f, M.roll(load, nap, speed, exit, M.limit(aligned, exit, cells),
                    M.Work{cells, done, todo, sold, wrong, lost})) ==
                  M.roll(load, nap, speed, lift_exit(base(f), exit), _,
                    embed(f, M.Work{cells, done, todo, sold, wrong, lost})) : M.Moved}
              roll_in(f, fit, load, nap, speed, exit, M.limit(aligned, exit, cells), n, k, m,
                M.Work{cells, done, todo, sold, wrong, lost}, (good, more), shut)
        case M.Smelt{coal, sand, made, progress, turn}:
          {==}
        case M.Still{}:
          {==}
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      match c:
        case M.Smelt{+coal, +sand, +made, +progress, +turn}:
          %cook_in(f, fit, on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, n, k, m, w,
              ok, shut) :
            {embed_moved(f, M.dump(fire, outs, M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress,
                turn, gain, full, outs, w))) == M.dump(fire, lift_exits(base(f), outs), _) : M.Moved}
          dump_in(f, fit, fire, outs, n, k, 1n+m, M.cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn,
              gain, full, outs, w),
            M.cook_ok(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, n, k, m, w,
              e => M.has_room(made, on, e), fine, ok), shut)
        case M.Belt{load, low, nap}:
          {==}
        case M.Still{}:
          {==}
