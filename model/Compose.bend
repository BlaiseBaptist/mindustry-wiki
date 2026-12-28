import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Repeat.bend as Rep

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

def lift_feed(n: Nat, f: P.Feed) -> P.Feed:
  match f:
    case P.Feed{port, side, item, rate}:
      P.Feed{lift_cell(n, port), side, item, rate}

def lift_feeds(+n: Nat, fs: +List<P.Feed>) -> +List<P.Feed>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, t}:
      lift_feed(n, f) <> lift_feeds(n, t)

def lift_all(+n: Nat, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{i, t}:
      Nat.add(n, i) <> lift_all(n, t)

def join_parts(+pa: +List<M.Part>, pb: +List<M.Part>) -> +List<M.Part>:
  List.append(&2, M.Part, pa, lift_parts(List.length(&2, M.Part, pa), pb))

# The second plant after the first: its parts and feeds point n cells further.
def join(a: P.Plant, b: P.Plant) -> P.Plant:
  match a b:
    case P.Plant{+pa, qa} P.Plant{pb, qb}:
      P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}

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

# ---- The whole update order, seen by each group ----

# Whole index i in the second group: its index there. None: in the first.
def past(n: Nat, i: Nat) -> Maybe<&2, Nat>:
  match n:
    case 0n:
      Some{i}
    case 1n+p:
      match i:
        case 0n:
          None{}
        case 1n+q:
          past(p, q)

def keep_low(o: Maybe<&2, Nat>, i: Nat, t: +List<Nat>) -> +List<Nat>:
  match o:
    case None{}:
      i <> t
    case Some{j}:
      t

def keep_high(o: Maybe<&2, Nat>, t: +List<Nat>) -> +List<Nat>:
  match o:
    case None{}:
      t
    case Some{j}:
      j <> t

# The entries of the first group, in their order.
def below(+n: Nat, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+i, t}:
      keep_low(past(n, i), i, below(n, t))

# The entries of the second group, in their order, as its own indices.
def above(+n: Nat, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{i, t}:
      keep_high(past(n, i), above(n, t))

def past_low(n: Nat, i: Nat, lt: I.covers(1n+i, n)) -> {past(n, i) == None{} : Maybe<&2, Nat>}:
  match n:
    case 0n:
      Empty.absurd({past(0n, i) == None{} : Maybe<&2, Nat>}, lt)
    case 1n+p:
      match i:
        case 0n:
          {==}
        case 1n+q:
          past_low(p, q, lt)

def past_high(n: Nat, -j: Nat) -> {past(n, Nat.add(n, j)) == Some{j} : Maybe<&2, Nat>}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      past_high(p, j)

def or_zero(o: Maybe<&2, Nat>) -> Nat:
  match o:
    case None{}:
      0n
    case Some{j}:
      j

def is_none(o: Maybe<&2, Nat>) -> Bool:
  match o:
    case None{}:
      True{}
    case Some{j}:
      False{}

def past_some(n: Nat, i: Nat, -j: Nat, e: {past(n, i) == Some{j} : Maybe<&2, Nat>}) -> {Nat.add(n, j) == i : Nat}:
  match n:
    case 0n:
      Equal.sym(Nat, i, j, Equal.cong(Maybe<&2, Nat>, Nat, o => or_zero(o), Some{i}, Some{j}, e))
    case 1n+p:
      match i:
        case 0n:
          Empty.absurd({1n+Nat.add(p, j) == 0n : Nat},
            A.true_false(Equal.cong(Maybe<&2, Nat>, Bool, o => is_none(o), None{}, Some{j}, e)))
        case 1n+q:
          A.succ_cong(Nat.add(p, j), q, past_some(p, q, j, e))

def keep_low_app(o: Maybe<&2, Nat>, -i: Nat, -t: +List<Nat>, -u: +List<Nat>) ->
    {keep_low(o, i, List.append(&2, Nat, t, u)) == List.append(&2, Nat, keep_low(o, i, t), u) : +List<Nat>}:
  match o:
    case None{}:
      {==}
    case Some{j}:
      {==}

def keep_high_app(o: Maybe<&2, Nat>, -t: +List<Nat>, -u: +List<Nat>) ->
    {keep_high(o, List.append(&2, Nat, t, u)) == List.append(&2, Nat, keep_high(o, t), u) : +List<Nat>}:
  match o:
    case None{}:
      {==}
    case Some{j}:
      {==}

def below_snoc(+n: Nat, acc: +List<Nat>, +x: Nat) ->
    {below(n, List.append(&2, Nat, acc, [x])) ==
      List.append(&2, Nat, below(n, acc), keep_low(past(n, x), x, Nil{})) : +List<Nat>}:
  match acc:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(+List<Nat>, below(n, List.append(&2, Nat, t, [x])),
          List.append(&2, Nat, below(n, t), keep_low(past(n, x), x, Nil{})), below_snoc(n, t, x)) :
        {keep_low(past(n, h), h, _) ==
          List.append(&2, Nat, keep_low(past(n, h), h, below(n, t)), keep_low(past(n, x), x, Nil{})) : +List<Nat>}
      keep_low_app(past(n, h), h, below(n, t), keep_low(past(n, x), x, Nil{}))

def above_snoc(+n: Nat, acc: +List<Nat>, +x: Nat) ->
    {above(n, List.append(&2, Nat, acc, [x])) ==
      List.append(&2, Nat, above(n, acc), keep_high(past(n, x), Nil{})) : +List<Nat>}:
  match acc:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(+List<Nat>, above(n, List.append(&2, Nat, t, [x])),
          List.append(&2, Nat, above(n, t), keep_high(past(n, x), Nil{})), above_snoc(n, t, x)) :
        {keep_high(past(n, h), _) ==
          List.append(&2, Nat, keep_high(past(n, h), above(n, t)), keep_high(past(n, x), Nil{})) : +List<Nat>}
      keep_high_app(past(n, h), above(n, t), keep_high(past(n, x), Nil{}))

def below_snoc_low(+n: Nat, +acc: +List<Nat>, +j: Nat, lt: I.covers(1n+j, n)) ->
    {below(n, List.append(&2, Nat, acc, [j])) == List.append(&2, Nat, below(n, acc), [j]) : +List<Nat>}:
  %past_low(n, j, lt) :
    {below(n, List.append(&2, Nat, acc, [j])) == List.append(&2, Nat, below(n, acc), keep_low(_, j, Nil{})) :
      +List<Nat>}
  below_snoc(n, acc, j)

def above_snoc_high(+n: Nat, +acc: +List<Nat>, +j: Nat) ->
    {above(n, List.append(&2, Nat, acc, [Nat.add(n, j)])) == List.append(&2, Nat, above(n, acc), [j]) : +List<Nat>}:
  %past_high(n, j) :
    {above(n, List.append(&2, Nat, acc, [Nat.add(n, j)])) ==
      List.append(&2, Nat, above(n, acc), keep_high(_, Nil{})) : +List<Nat>}
  above_snoc(n, acc, Nat.add(n, j))

def above_snoc_low(+n: Nat, acc: +List<Nat>, +j: Nat, +lt: I.covers(1n+j, n)) ->
    {above(n, List.append(&2, Nat, acc, [j])) == above(n, acc) : +List<Nat>}:
  match acc:
    case Nil{}:
      %Equal.sym(Maybe<&2, Nat>, past(n, j), None{}, past_low(n, j, lt)) : {keep_high(_, Nil{}) == Nil{} : +List<Nat>}
      {==}
    case Con{+h, +t}:
      Equal.cong(+List<Nat>, +List<Nat>, x => keep_high(past(n, h), x), above(n, List.append(&2, Nat, t, [j])),
        above(n, t), above_snoc_low(n, t, j, lt))

def below_snoc_high(+n: Nat, acc: +List<Nat>, +j: Nat) ->
    {below(n, List.append(&2, Nat, acc, [Nat.add(n, j)])) == below(n, acc) : +List<Nat>}:
  match acc:
    case Nil{}:
      %Equal.sym(Maybe<&2, Nat>, past(n, Nat.add(n, j)), Some{j}, past_high(n, j)) :
        {keep_low(_, Nat.add(n, j), Nil{}) == Nil{} : +List<Nat>}
      {==}
    case Con{+h, +t}:
      Equal.cong(+List<Nat>, +List<Nat>, x => keep_low(past(n, h), h, x),
        below(n, List.append(&2, Nat, t, [Nat.add(n, j)])), below(n, t), below_snoc_high(n, t, j))

# Wakes inside the first group pass to its own queue and not to the other's.
def below_glue_low(+n: Nat, t: +List<Nat>, +acc: +List<Nat>, ok: M.Listed(n, t)) ->
    {below(n, glue(0n, t, acc)) == glue(0n, t, below(n, acc)) : +List<Nat>}:
  match t:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      (lt, rest) = ok
      %below_snoc_low(n, acc, j, lt) :
        {below(n, glue(0n, r, List.append(&2, Nat, acc, [j]))) == glue(0n, r, _) : +List<Nat>}
      below_glue_low(n, r, List.append(&2, Nat, acc, [j]), rest)

def above_glue_low(+n: Nat, t: +List<Nat>, +acc: +List<Nat>, ok: M.Listed(n, t)) ->
    {above(n, glue(0n, t, acc)) == above(n, acc) : +List<Nat>}:
  match t:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      (lt, rest) = ok
      %above_snoc_low(n, acc, j, lt) : {above(n, glue(0n, r, List.append(&2, Nat, acc, [j]))) == _ : +List<Nat>}
      above_glue_low(n, r, List.append(&2, Nat, acc, [j]), rest)

def above_glue_high(+n: Nat, t: +List<Nat>, +acc: +List<Nat>) ->
    {above(n, glue(n, t, acc)) == glue(0n, t, above(n, acc)) : +List<Nat>}:
  match t:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      %above_snoc_high(n, acc, j) :
        {above(n, glue(n, r, List.append(&2, Nat, acc, [Nat.add(n, j)]))) == glue(0n, r, _) : +List<Nat>}
      above_glue_high(n, r, List.append(&2, Nat, acc, [Nat.add(n, j)]))

def below_glue_high(+n: Nat, t: +List<Nat>, +acc: +List<Nat>) ->
    {below(n, glue(n, t, acc)) == below(n, acc) : +List<Nat>}:
  match t:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      %below_snoc_high(n, acc, j) :
        {below(n, glue(n, r, List.append(&2, Nat, acc, [Nat.add(n, j)]))) == _ : +List<Nat>}
      below_glue_high(n, r, List.append(&2, Nat, acc, [Nat.add(n, j)]))

# ---- One update of the whole, seen by each group ----

# The whole loop's state as two groups: their cells, the shared lists, and
# each group's own count of silicon and wrong items.
type Yard is Data:
  Yard{a: +List<M.Cell>, b: +List<M.Cell>, done: +List<Nat>, todo: +List<Nat>, sa: Nat, sb: Nat, xa: Bool, xb: Bool}

def whole(y: Yard) -> M.Work:
  match y:
    case Yard{a, b, done, todo, sa, sb, xa, xb}:
      M.Work{List.append(&2, M.Cell, a, b), done, todo, Nat.add(sa, sb), xa || xb, False{}}

# The first group alone: its cells and its part of the lists.
def low(+n: Nat, y: Yard) -> M.Work:
  match y:
    case Yard{a, b, done, todo, sa, sb, xa, xb}:
      M.Work{a, below(n, done), below(n, todo), sa, xa, False{}}

def high(+n: Nat, y: Yard) -> M.Work:
  match y:
    case Yard{a, b, done, todo, sa, sb, xa, xb}:
      M.Work{b, above(n, done), above(n, todo), sb, xb, False{}}

# A group's cells with nothing queued or counted: both the whole and the
# group alone are this work inside a frame.
def probe(cells: +List<M.Cell>) -> M.Work:
  M.Work{cells, Nil{}, Nil{}, 0n, False{}, False{}}

def turn_a(gone: Bool, c: M.Cell, +i: Nat, a: +List<M.Cell>, t: +List<Nat>, s: Nat, x: Bool, b: +List<M.Cell>,
  done: +List<Nat>, rest: +List<Nat>, sa: Nat, sb: Nat, xa: Bool, xb: Bool) -> Yard:
  match gone:
    case True{}:
      Yard{M.put(a, i, c), b, done, M.swap(glue(0n, t, rest)), Nat.add(s, sa), sb, x || xa, xb}
    case False{}:
      Yard{M.put(a, i, c), b, i <> done, glue(0n, t, rest), Nat.add(s, sa), sb, x || xa, xb}

def after_a(+i: Nat, r: M.Moved, b: +List<M.Cell>, done: +List<Nat>, rest: +List<Nat>, sa: Nat, sb: Nat, xa: Bool,
  xb: Bool) -> Yard:
  match r:
    case M.Moved{+c, M.Work{a, d, t, s, x, l}}:
      turn_a(M.asleep(c), c, i, a, t, s, x, b, done, rest, sa, sb, xa, xb)

# The yard after entry i of the first group is updated.
def next_a(cell: Maybe<&2, M.Cell>, part: Maybe<&2, M.Part>, fire: Bool, +i: Nat, +a: +List<M.Cell>,
  b: +List<M.Cell>, done: +List<Nat>, rest: +List<Nat>, sa: Nat, sb: Nat, xa: Bool, xb: Bool) -> Yard:
  match cell:
    case None{}:
      Yard{a, b, done, rest, sa, sb, xa, xb}
    case Some{c}:
      after_a(i, M.update(part, c, fire, probe(a)), b, done, rest, sa, sb, xa, xb)

def turn_b(gone: Bool, c: M.Cell, +n: Nat, +j: Nat, b: +List<M.Cell>, t: +List<Nat>, s: Nat, x: Bool,
  a: +List<M.Cell>, done: +List<Nat>, rest: +List<Nat>, sa: Nat, sb: Nat, xa: Bool, xb: Bool) -> Yard:
  match gone:
    case True{}:
      Yard{a, M.put(b, j, c), done, M.swap(glue(n, t, rest)), sa, Nat.add(s, sb), xa, x || xb}
    case False{}:
      Yard{a, M.put(b, j, c), Nat.add(n, j) <> done, glue(n, t, rest), sa, Nat.add(s, sb), xa, x || xb}

def after_b(+n: Nat, +j: Nat, r: M.Moved, a: +List<M.Cell>, done: +List<Nat>, rest: +List<Nat>, sa: Nat, sb: Nat,
  xa: Bool, xb: Bool) -> Yard:
  match r:
    case M.Moved{+c, M.Work{b, d, t, s, x, l}}:
      turn_b(M.asleep(c), c, n, j, b, t, s, x, a, done, rest, sa, sb, xa, xb)

# The yard after entry n + j, the second group's j, is updated.
def next_b(cell: Maybe<&2, M.Cell>, part: Maybe<&2, M.Part>, fire: Bool, +n: Nat, +j: Nat, a: +List<M.Cell>,
  +b: +List<M.Cell>, done: +List<Nat>, rest: +List<Nat>, sa: Nat, sb: Nat, xa: Bool, xb: Bool) -> Yard:
  match cell:
    case None{}:
      Yard{a, b, done, rest, sa, sb, xa, xb}
    case Some{c}:
      after_b(n, j, M.update(part, c, fire, probe(b)), a, done, rest, sa, sb, xa, xb)

# The yard after the whole updates entry i; o is past(n, i).
def next(o: Maybe<&2, Nat>, pa: +List<M.Part>, pb: +List<M.Part>, fire: Bool, +n: Nat, +i: Nat, +a: +List<M.Cell>,
  +b: +List<M.Cell>, done: +List<Nat>, rest: +List<Nat>, sa: Nat, sb: Nat, xa: Bool, xb: Bool) -> Yard:
  match o:
    case None{}:
      next_a(M.look(a, i), List.get(&2, M.Part, pa, i), fire, i, a, b, done, rest, sa, sb, xa, xb)
    case Some{+j}:
      next_b(M.look(b, j), List.get(&2, M.Part, pb, j), fire, n, j, a, b, done, rest, sa, sb, xa, xb)

# A yard y whose whole and two groups are the given works.
def Trio(+n: Nat, +y: Yard, vw: M.Work, va: M.Work, vb: M.Work) -> Data:
  M.Both({whole(y) == vw : M.Work}, M.Both({low(n, y) == va : M.Work}, {high(n, y) == vb : M.Work}))

# What a belt falling asleep with queue t must leave alone (o: its group).
# The whole then moves the last entry of t to the front. The sleeper's group
# alone moves the last of its own entries, the other group moves nothing.
def Home(gone: Bool, o: Maybe<&2, Nat>, +n: Nat, +t: +List<Nat>) -> Data:
  match gone:
    case False{}:
      Unit
    case True{}:
      match o:
        case None{}:
          M.Both({below(n, M.swap(t)) == M.swap(below(n, t)) : +List<Nat>},
            {above(n, M.swap(t)) == above(n, t) : +List<Nat>})
        case Some{j}:
          M.Both({below(n, M.swap(t)) == below(n, t) : +List<Nat>},
            {above(n, M.swap(t)) == M.swap(above(n, t)) : +List<Nat>})

def queue_of(w: M.Work) -> +List<Nat>:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      todo

def HomeMoved(o: Maybe<&2, Nat>, +n: Nat, r: M.Moved) -> Data:
  match r:
    case M.Moved{c, w}:
      Home(M.asleep(c), o, n, queue_of(w))

def HomeCell(o: Maybe<&2, Nat>, +n: Nat, cell: Maybe<&2, M.Cell>, part: Maybe<&2, M.Part>, fire: Bool, w: M.Work) ->
    Data:
  match cell:
    case None{}:
      Unit
    case Some{c}:
      HomeMoved(o, n, M.update(part, c, fire, w))

def work_eq(-c1: +List<M.Cell>, -c2: +List<M.Cell>, -d1: +List<Nat>, -d2: +List<Nat>, -t1: +List<Nat>,
  -t2: +List<Nat>, -s1: Nat, -s2: Nat, -x1: Bool, -x2: Bool, -l: Bool, ec: {c1 == c2 : +List<M.Cell>},
  ed: {d1 == d2 : +List<Nat>}, et: {t1 == t2 : +List<Nat>}, es: {s1 == s2 : Nat}, ex: {x1 == x2 : Bool}) ->
    {M.Work{c1, d1, t1, s1, x1, l} == M.Work{c2, d2, t2, s2, x2, l} : M.Work}:
  %ec : {M.Work{c1, d1, t1, s1, x1, l} == M.Work{_, d2, t2, s2, x2, l} : M.Work}
  %ed : {M.Work{c1, d1, t1, s1, x1, l} == M.Work{c1, _, t2, s2, x2, l} : M.Work}
  %et : {M.Work{c1, d1, t1, s1, x1, l} == M.Work{c1, d1, _, s2, x2, l} : M.Work}
  %es : {M.Work{c1, d1, t1, s1, x1, l} == M.Work{c1, d1, t1, _, x2, l} : M.Work}
  %ex : {M.Work{c1, d1, t1, s1, x1, l} == M.Work{c1, d1, t1, s1, _, l} : M.Work}
  {==}

def lists_eq(-c: +List<M.Cell>, -d1: +List<Nat>, -d2: +List<Nat>, -t1: +List<Nat>, -t2: +List<Nat>, -s: Nat,
  -x: Bool, -l: Bool, ed: {d1 == d2 : +List<Nat>}, et: {t1 == t2 : +List<Nat>}) ->
    {M.Work{c, d1, t1, s, x, l} == M.Work{c, d2, t2, s, x, l} : M.Work}:
  work_eq(c, c, d1, d2, t1, t2, s, s, x, x, l, {==}, ed, et, {==}, {==})

def or_assoc(x: Bool, -a: Bool, -b: Bool) -> {(x || a) || b == x || (a || b) : Bool}:
  match x:
    case True{}:
      {==}
    case False{}:
      {==}

def or_left_comm(a: Bool, x: Bool, -b: Bool) -> {a || (x || b) == x || (a || b) : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      match x:
        case True{}:
          {==}
        case False{}:
          {==}

def swap_cong(-t: +List<Nat>, -u: +List<Nat>, e: {t == u : +List<Nat>}) -> {M.swap(t) == M.swap(u) : +List<Nat>}:
  Equal.cong(+List<Nat>, +List<Nat>, x => M.swap(x), t, u, e)

def a_gone(gone: Bool, -c: M.Cell, +i: Nat, +a: +List<M.Cell>, +t: +List<Nat>, +s: Nat, +x: Bool,
  -b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, -sb: Nat, +xa: Bool, -xb: Bool, +n: Nat,
  good: M.Good(n, a), lt: I.covers(1n+i, n), +listed: M.Listed(n, t), +eo: {past(n, i) == None{} : Maybe<&2, Nat>},
  home: Home(gone, None{}, n, glue(0n, t, rest))) ->
    Trio(n, turn_a(gone, c, i, a, t, s, x, b, done, rest, sa, sb, xa, xb),
      M.requeue(gone, c, i, M.Work{List.append(&2, M.Cell, a, b), done, glue(0n, t, rest),
        Nat.add(s, Nat.add(sa, sb)), x || (xa || xb), False{}}),
      M.requeue(gone, c, i, M.Work{a, below(n, done), glue(0n, t, below(n, rest)), Nat.add(s, sa), x || xa,
        False{}}),
      M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}):
  match gone:
    case True{}:
      (hl, hh) = home
      (work_eq(List.append(&2, M.Cell, M.put(a, i, c), b), M.put(List.append(&2, M.Cell, a, b), i, c), done, done,
          M.swap(glue(0n, t, rest)), M.swap(glue(0n, t, rest)), Nat.add(Nat.add(s, sa), sb),
          Nat.add(s, Nat.add(sa, sb)), (x || xa) || xb, x || (xa || xb), False{},
          put_before(n, a, b, i, c, good, lt), {==}, {==}, A.add_assoc(s, sa, sb), or_assoc(x, xa, xb)),
        (lists_eq(M.put(a, i, c), below(n, done), below(n, done), below(n, M.swap(glue(0n, t, rest))),
            M.swap(glue(0n, t, below(n, rest))), Nat.add(s, sa), x || xa, False{}, {==},
            Equal.trans(+List<Nat>, below(n, M.swap(glue(0n, t, rest))), M.swap(below(n, glue(0n, t, rest))),
              M.swap(glue(0n, t, below(n, rest))), hl,
              swap_cong(below(n, glue(0n, t, rest)), glue(0n, t, below(n, rest)),
                below_glue_low(n, t, rest, listed)))),
          lists_eq(b, above(n, done), above(n, done), above(n, M.swap(glue(0n, t, rest))), above(n, rest), sb, xb,
            False{}, {==},
            Equal.trans(+List<Nat>, above(n, M.swap(glue(0n, t, rest))), above(n, glue(0n, t, rest)),
              above(n, rest), hh, above_glue_low(n, t, rest, listed)))))
    case False{}:
      (work_eq(List.append(&2, M.Cell, M.put(a, i, c), b), M.put(List.append(&2, M.Cell, a, b), i, c), i <> done,
          i <> done, glue(0n, t, rest), glue(0n, t, rest), Nat.add(Nat.add(s, sa), sb),
          Nat.add(s, Nat.add(sa, sb)), (x || xa) || xb, x || (xa || xb), False{},
          put_before(n, a, b, i, c, good, lt), {==}, {==}, A.add_assoc(s, sa, sb), or_assoc(x, xa, xb)),
        (lists_eq(M.put(a, i, c), below(n, i <> done), i <> below(n, done), below(n, glue(0n, t, rest)),
            glue(0n, t, below(n, rest)), Nat.add(s, sa), x || xa, False{},
            (%Equal.sym(Maybe<&2, Nat>, past(n, i), None{}, eo) :
              {keep_low(_, i, below(n, done)) == i <> below(n, done) : +List<Nat>}; {==}),
            below_glue_low(n, t, rest, listed)),
          lists_eq(b, above(n, i <> done), above(n, done), above(n, glue(0n, t, rest)), above(n, rest), sb, xb,
            False{},
            (%Equal.sym(Maybe<&2, Nat>, past(n, i), None{}, eo) :
              {keep_high(_, above(n, done)) == above(n, done) : +List<Nat>}; {==}),
            above_glue_low(n, t, rest, listed))))

def a_moved(r: M.Moved, +i: Nat, -b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, -sb: Nat,
  +xa: Bool, -xb: Bool, +n: Nat, -m: Nat, upd: M.Updated(n, 0n, m, r), lt: I.covers(1n+i, n),
  +eo: {past(n, i) == None{} : Maybe<&2, Nat>},
  home: HomeMoved(None{}, n, embed_moved(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, r))) ->
    Trio(n, after_a(i, r, b, done, rest, sa, sb, xa, xb),
      M.settle(i, embed_moved(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, r)),
      M.settle(i, embed_moved(Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, r)),
      M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}):
  match r:
    case M.Moved{+c, M.Work{+a, d, +t, +s, +x, l}}:
      (fine, held) = upd
      (good, h1) = held
      (ld, h2) = h1
      (listed, h3) = h2
      a_gone(M.asleep(c), c, i, a, t, s, x, b, done, rest, sa, sb, xa, xb, n, good, lt, listed, eo, home)

def one_more(b: Bool, +x: Nat, +p: Nat, ok: I.covers(Nat.add(x, 0n), p)) ->
    I.covers(Nat.add(Nat.add(M.ones(b), x), 0n), 1n+p):
  match b:
    case True{}:
      ok
    case False{}:
      I.grow(Nat.add(x, 0n), p, ok)

def naps_room(n: Nat, cells: +List<M.Cell>, good: M.Good(n, cells)) -> I.covers(Nat.add(M.naps(cells), 0n), n):
  match n cells:
    case 0n Nil{}:
      Unit{}
    case 0n Con{c, t}:
      match good:
    case 1n+p Nil{}:
      match good:
    case 1n++p Con{+c, +t}:
      (fine, rest) = good
      one_more(M.asleep(c), M.naps(t), p, naps_room(p, t, rest))

# A group's cells with nothing queued are a held work.
def probe_held(+n: Nat, +a: +List<M.Cell>, +good: M.Good(n, a)) ->
    M.Held(n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a)):
  (good, (Unit{}, (Unit{}, (naps_room(n, a, good), (Rep.le_refl(M.triple(Nat.add(M.naps(a), 0n))), {==})))))

def lift_exit_zero(e: M.Exit) -> {lift_exit(0n, e) == e : M.Exit}:
  match e:
    case M.Into{i, side}:
      {==}
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def lift_exits_zero(es: +List<M.Exit>) -> {lift_exits(0n, es) == es : +List<M.Exit>}:
  match es:
    case Nil{}:
      {==}
    case Con{+e, +t}:
      %Equal.sym(+List<M.Exit>, lift_exits(0n, t), t, lift_exits_zero(t)) :
        {lift_exit(0n, e) <> _ == e <> t : +List<M.Exit>}
      Equal.cong(M.Exit, +List<M.Exit>, x => x <> t, lift_exit(0n, e), e, lift_exit_zero(e))

def lift_part_zero(p: M.Part) -> {lift_part(0n, p) == p : M.Part}:
  match p:
    case M.Track{+speed, +exit, +aligned}:
      Equal.cong(M.Exit, M.Part, x => M.Track{speed, x, aligned}, lift_exit(0n, exit), exit, lift_exit_zero(exit))
    case M.Oven{+on, +gain, +full, +outs}:
      Equal.cong(+List<M.Exit>, M.Part, x => M.Oven{on, gain, full, x}, lift_exits(0n, outs), outs,
        lift_exits_zero(outs))
    case M.Fixed{}:
      {==}

def lift_zero(part: Maybe<&2, M.Part>) -> {lift_maybe(0n, part) == part : Maybe<&2, M.Part>}:
  match part:
    case None{}:
      {==}
    case Some{+q}:
      Equal.cong(M.Part, Maybe<&2, M.Part>, x => Some{x}, lift_part(0n, q), q, lift_part_zero(q))

# update_in for a frame that does not move the group's indices.
def update_low(+f: Frame, +fit: Fit(side_of(f)), z: {base(f) == 0n : Nat}, +part: Maybe<&2, M.Part>, +c: M.Cell,
  +fire: Bool, +n: Nat, +k: Nat, +m: Nat, +w: M.Work, fine: M.Fine(c), +ok: M.Held(n, k, m, w), +shut: Shut(n, part)) ->
    {embed_moved(f, M.update(part, c, fire, w)) == M.update(part, c, fire, embed(f, w)) : M.Moved}:
  %lift_zero(part) : {embed_moved(f, M.update(part, c, fire, w)) == M.update(_, c, fire, embed(f, w)) : M.Moved}
  %z : {embed_moved(f, M.update(part, c, fire, w)) == M.update(lift_maybe(_, part), c, fire, embed(f, w)) : M.Moved}
  update_in(f, fit, part, c, fire, n, k, m, w, fine, ok, shut)

def closed_get(+n: Nat, parts: +List<M.Part>, i: Nat, closed: Closed(n, parts)) ->
    Shut(n, List.get(&2, M.Part, parts, i)):
  match parts:
    case Nil{}:
      Unit{}
    case Con{p, t}:
      match i:
        case 0n:
          (s, r) = closed
          s
        case 1n+j:
          (s, r) = closed
          closed_get(n, t, j, r)

def get_before(pa: +List<M.Part>, -post: +List<M.Part>, i: Nat, lt: I.covers(1n+i, List.length(&2, M.Part, pa))) ->
    {List.get(&2, M.Part, pa, i) == List.get(&2, M.Part, List.append(&2, M.Part, pa, post), i) : Maybe<&2, M.Part>}:
  match pa:
    case Nil{}:
      match lt:
    case Con{h, t}:
      match i:
        case 0n:
          {==}
        case 1n+j:
          get_before(t, post, j, lt)

def get_after(pa: +List<M.Part>, -ps: +List<M.Part>, -j: Nat) ->
    {List.get(&2, M.Part, ps, j) ==
      List.get(&2, M.Part, List.append(&2, M.Part, pa, ps), Nat.add(List.length(&2, M.Part, pa), j)) :
      Maybe<&2, M.Part>}:
  match pa:
    case Nil{}:
      {==}
    case Con{h, t}:
      get_after(t, ps, j)

def get_lift(+n: Nat, ps: +List<M.Part>, j: Nat) ->
    {lift_maybe(n, List.get(&2, M.Part, ps, j)) == List.get(&2, M.Part, lift_parts(n, ps), j) : Maybe<&2, M.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, t}:
      match j:
        case 0n:
          {==}
        case 1n+q:
          get_lift(n, t, q)

def part_before(+pa: +List<M.Part>, -pb: +List<M.Part>, +i: Nat, +n: Nat,
  len: {List.length(&2, M.Part, pa) == n : Nat}, lt: I.covers(1n+i, n)) ->
    {List.get(&2, M.Part, pa, i) == List.get(&2, M.Part, join_parts(pa, pb), i) : Maybe<&2, M.Part>}:
  get_before(pa, lift_parts(List.length(&2, M.Part, pa), pb), i,
    (%Equal.sym(Nat, List.length(&2, M.Part, pa), n, len) : I.covers(1n+i, _); lt))

def part_after(+pa: +List<M.Part>, +pb: +List<M.Part>, +j: Nat, -n: Nat,
  len: {List.length(&2, M.Part, pa) == n : Nat}) ->
    {lift_maybe(n, List.get(&2, M.Part, pb, j)) == List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)) :
      Maybe<&2, M.Part>}:
  %len : {lift_maybe(_, List.get(&2, M.Part, pb, j)) == List.get(&2, M.Part, join_parts(pa, pb), Nat.add(_, j)) :
    Maybe<&2, M.Part>}
  Equal.trans(Maybe<&2, M.Part>, lift_maybe(List.length(&2, M.Part, pa), List.get(&2, M.Part, pb, j)),
    List.get(&2, M.Part, lift_parts(List.length(&2, M.Part, pa), pb), j),
    List.get(&2, M.Part, join_parts(pa, pb), Nat.add(List.length(&2, M.Part, pa), j)),
    get_lift(List.length(&2, M.Part, pa), pb, j),
    get_after(pa, lift_parts(List.length(&2, M.Part, pa), pb), j))

def a_cell(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +fire: Bool, +i: Nat, +a: +List<M.Cell>,
  +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +n: Nat,
  e: {M.look(a, i) == cell : Maybe<&2, M.Cell>}, +good: M.Good(n, a), +lt: I.covers(1n+i, n), +shut: Shut(n, part),
  +eo: {past(n, i) == None{} : Maybe<&2, Nat>},
  home: HomeCell(None{}, n, cell, part, fire,
    M.Work{List.append(&2, M.Cell, a, b), done, rest, Nat.add(sa, sb), xa || xb, False{}})) ->
    Trio(n, next_a(cell, part, fire, i, a, b, done, rest, sa, sb, xa, xb),
      M.visit(cell, part, i, fire, M.Work{List.append(&2, M.Cell, a, b), done, rest, Nat.add(sa, sb), xa || xb, False{}}),
      M.visit(cell, part, i, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}),
      M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}):
  match cell:
    case None{}:
      Empty.absurd(Trio(n, next_a(None{}, part, fire, i, a, b, done, rest, sa, sb, xa, xb),
          M.visit(None{}, part, i, fire,
            M.Work{List.append(&2, M.Cell, a, b), done, rest, Nat.add(sa, sb), xa || xb, False{}}),
          M.visit(None{}, part, i, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}),
          M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}),
        M.look_some(n, a, i, good, lt, e))
    case Some{+c}:
      +fine = {(%e : M.MaybeFine(_); M.good_look(n, a, i, good)) : M.Fine(c)}
      +held = {probe_held(n, a, good) : M.Held(n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a))}
      +uw = {update_low(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, Unit{}, {==}, part, c, fire,
          n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), fine, held, shut) :
        {embed_moved(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}},
            M.update(part, c, fire, probe(a))) ==
          M.update(part, c, fire, M.Work{List.append(&2, M.Cell, a, b), done, rest, Nat.add(sa, sb), xa || xb, False{}}) :
          M.Moved}}
      %uw : Trio(n, after_a(i, M.update(part, c, fire, probe(a)), b, done, rest, sa, sb, xa, xb), M.settle(i, _),
        M.settle(i, M.update(part, c, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}})),
        M.Work{b, above(n, done), above(n, rest), sb, xb, False{}})
      %update_low(Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, Unit{}, {==}, part, c, fire, n,
          0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), fine, held, shut) :
        Trio(n, after_a(i, M.update(part, c, fire, probe(a)), b, done, rest, sa, sb, xa, xb),
          M.settle(i, embed_moved(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}},
            M.update(part, c, fire, probe(a)))),
          M.settle(i, _), M.Work{b, above(n, done), above(n, rest), sb, xb, False{}})
      a_moved(M.update(part, c, fire, probe(a)), i, b, done, rest, sa, sb, xa, xb, n,
        M.triple(Nat.add(M.naps(a), 0n)),
        M.update_ok(part, c, fire, n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), fine, held), lt, eo,
        (%Equal.sym(M.Moved, embed_moved(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}},
              M.update(part, c, fire, probe(a))),
            M.update(part, c, fire,
              M.Work{List.append(&2, M.Cell, a, b), done, rest, Nat.add(sa, sb), xa || xb, False{}}), uw) :
          HomeMoved(None{}, n, _); home))

# The whole updates entry i of the first group: the first group alone makes
# the same update and the second group is untouched.
def a_step(+pa: +List<M.Part>, -pb: +List<M.Part>, +fire: Bool, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>,
  +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +n: Nat,
  len: {List.length(&2, M.Part, pa) == n : Nat}, closed: Closed(n, pa), +good: M.Good(n, a), +lt: I.covers(1n+i, n),
  +eo: {past(n, i) == None{} : Maybe<&2, Nat>},
  home: HomeCell(None{}, n, M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i),
    fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    Trio(n, next_a(M.look(a, i), List.get(&2, M.Part, pa, i), fire, i, a, b, done, rest, sa, sb, xa, xb),
      M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire,
        whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
      M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})),
      high(n, Yard{a, b, done, rest, sa, sb, xa, xb})):
  +el = {look_before(n, a, b, i, good, lt) :
    {M.look(a, i) == M.look(List.append(&2, M.Cell, a, b), i) : Maybe<&2, M.Cell>}}
  +ep = {part_before(pa, pb, i, n, len, lt) :
    {List.get(&2, M.Part, pa, i) == List.get(&2, M.Part, join_parts(pa, pb), i) : Maybe<&2, M.Part>}}
  %el : Trio(n, next_a(M.look(a, i), List.get(&2, M.Part, pa, i), fire, i, a, b, done, rest, sa, sb, xa, xb),
    M.visit(_, List.get(&2, M.Part, join_parts(pa, pb), i), i, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
    M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})),
    high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))
  %ep : Trio(n, next_a(M.look(a, i), List.get(&2, M.Part, pa, i), fire, i, a, b, done, rest, sa, sb, xa, xb),
    M.visit(M.look(a, i), _, i, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
    M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})),
    high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))
  a_cell(M.look(a, i), List.get(&2, M.Part, pa, i), fire, i, a, b, done, rest, sa, sb, xa, xb, n, {==}, good, lt,
    closed_get(n, pa, i, closed), eo,
    (%Equal.sym(Maybe<&2, M.Cell>, M.look(a, i), M.look(List.append(&2, M.Cell, a, b), i), el) :
        HomeCell(None{}, n, _, List.get(&2, M.Part, pa, i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}));
      %Equal.sym(Maybe<&2, M.Part>, List.get(&2, M.Part, pa, i), List.get(&2, M.Part, join_parts(pa, pb), i), ep) :
        HomeCell(None{}, n, M.look(List.append(&2, M.Cell, a, b), i), _, fire,
          whole(Yard{a, b, done, rest, sa, sb, xa, xb}));
      home))

def b_gone(gone: Bool, -c: M.Cell, +n: Nat, +j: Nat, +b: +List<M.Cell>, +t: +List<Nat>, +s: Nat, +x: Bool,
  +a: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool,
  fit: {List.length(&2, M.Cell, a) == n : Nat}, home: Home(gone, Some{j}, n, glue(n, t, rest))) ->
    Trio(n, turn_b(gone, c, n, j, b, t, s, x, a, done, rest, sa, sb, xa, xb),
      M.requeue(gone, c, Nat.add(n, j), M.Work{List.append(&2, M.Cell, a, b), done, glue(n, t, rest),
        Nat.add(s, Nat.add(sa, sb)), x || (xa || xb), False{}}),
      M.Work{a, below(n, done), below(n, rest), sa, xa, False{}},
      M.requeue(gone, c, j, M.Work{b, above(n, done), glue(0n, t, above(n, rest)), Nat.add(s, sb), x || xb,
        False{}})):
  match gone:
    case True{}:
      (hl, hh) = home
      (work_eq(List.append(&2, M.Cell, a, M.put(b, j, c)), M.put(List.append(&2, M.Cell, a, b), Nat.add(n, j), c),
          done, done, M.swap(glue(n, t, rest)), M.swap(glue(n, t, rest)), Nat.add(sa, Nat.add(s, sb)),
          Nat.add(s, Nat.add(sa, sb)), xa || (x || xb), x || (xa || xb), False{},
          (%fit : {List.append(&2, M.Cell, a, M.put(b, j, c)) ==
              M.put(List.append(&2, M.Cell, a, b), Nat.add(_, j), c) : +List<M.Cell>}; put_after(a, b, j, c)),
          {==}, {==}, A.add_left_comm(sa, s, sb), or_left_comm(xa, x, xb)),
        (lists_eq(a, below(n, done), below(n, done), below(n, M.swap(glue(n, t, rest))), below(n, rest), sa, xa,
            False{}, {==},
            Equal.trans(+List<Nat>, below(n, M.swap(glue(n, t, rest))), below(n, glue(n, t, rest)), below(n, rest),
              hl, below_glue_high(n, t, rest))),
          lists_eq(M.put(b, j, c), above(n, done), above(n, done), above(n, M.swap(glue(n, t, rest))),
            M.swap(glue(0n, t, above(n, rest))), Nat.add(s, sb), x || xb, False{}, {==},
            Equal.trans(+List<Nat>, above(n, M.swap(glue(n, t, rest))), M.swap(above(n, glue(n, t, rest))),
              M.swap(glue(0n, t, above(n, rest))), hh,
              swap_cong(above(n, glue(n, t, rest)), glue(0n, t, above(n, rest)), above_glue_high(n, t, rest))))))
    case False{}:
      (work_eq(List.append(&2, M.Cell, a, M.put(b, j, c)), M.put(List.append(&2, M.Cell, a, b), Nat.add(n, j), c),
          Nat.add(n, j) <> done, Nat.add(n, j) <> done, glue(n, t, rest), glue(n, t, rest),
          Nat.add(sa, Nat.add(s, sb)), Nat.add(s, Nat.add(sa, sb)), xa || (x || xb), x || (xa || xb), False{},
          (%fit : {List.append(&2, M.Cell, a, M.put(b, j, c)) ==
              M.put(List.append(&2, M.Cell, a, b), Nat.add(_, j), c) : +List<M.Cell>}; put_after(a, b, j, c)),
          {==}, {==}, A.add_left_comm(sa, s, sb), or_left_comm(xa, x, xb)),
        (lists_eq(a, below(n, Nat.add(n, j) <> done), below(n, done), below(n, glue(n, t, rest)), below(n, rest), sa,
            xa, False{},
            (%Equal.sym(Maybe<&2, Nat>, past(n, Nat.add(n, j)), Some{j}, past_high(n, j)) :
              {keep_low(_, Nat.add(n, j), below(n, done)) == below(n, done) : +List<Nat>}; {==}),
            below_glue_high(n, t, rest)),
          lists_eq(M.put(b, j, c), above(n, Nat.add(n, j) <> done), j <> above(n, done), above(n, glue(n, t, rest)),
            glue(0n, t, above(n, rest)), Nat.add(s, sb), x || xb, False{},
            (%Equal.sym(Maybe<&2, Nat>, past(n, Nat.add(n, j)), Some{j}, past_high(n, j)) :
              {keep_high(_, above(n, done)) == j <> above(n, done) : +List<Nat>}; {==}),
            above_glue_high(n, t, rest))))

def b_moved(r: M.Moved, +n: Nat, +j: Nat, +a: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat,
  +sb: Nat, +xa: Bool, +xb: Bool, fit: {List.length(&2, M.Cell, a) == n : Nat},
  home: HomeMoved(Some{j}, n, embed_moved(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, r))) ->
    Trio(n, after_b(n, j, r, a, done, rest, sa, sb, xa, xb),
      M.settle(Nat.add(n, j), embed_moved(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, r)),
      M.Work{a, below(n, done), below(n, rest), sa, xa, False{}},
      M.settle(j, embed_moved(Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, r))):
  match r:
    case M.Moved{+c, M.Work{+b, d, +t, +s, +x, l}}:
      b_gone(M.asleep(c), c, n, j, b, t, s, x, a, done, rest, sa, sb, xa, xb, fit, home)

def b_cell(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +fire: Bool, +n: Nat, +j: Nat, +a: +List<M.Cell>,
  +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +nb: Nat,
  e: {M.look(b, j) == cell : Maybe<&2, M.Cell>}, +good: M.Good(nb, b), +lt: I.covers(1n+j, nb),
  +shut: Shut(nb, part), +fit: {List.length(&2, M.Cell, a) == n : Nat},
  home: HomeCell(Some{j}, n, cell, lift_maybe(n, part), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    Trio(n, next_b(cell, part, fire, n, j, a, b, done, rest, sa, sb, xa, xb),
      M.visit(cell, lift_maybe(n, part), Nat.add(n, j), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
      low(n, Yard{a, b, done, rest, sa, sb, xa, xb}),
      M.visit(cell, part, j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))):
  match cell:
    case None{}:
      Empty.absurd(Trio(n, next_b(None{}, part, fire, n, j, a, b, done, rest, sa, sb, xa, xb),
          M.visit(None{}, lift_maybe(n, part), Nat.add(n, j), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
          low(n, Yard{a, b, done, rest, sa, sb, xa, xb}),
          M.visit(None{}, part, j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))),
        M.look_some(nb, b, j, good, lt, e))
    case Some{+c}:
      +fine = {(%e : M.MaybeFine(_); M.good_look(nb, b, j, good)) : M.Fine(c)}
      +held = {probe_held(nb, b, good) : M.Held(nb, 0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b))}
      +uw = {update_in(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, fit, part, c, fire, nb,
          0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b), fine, held, shut) :
        {embed_moved(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}},
            M.update(part, c, fire, probe(b))) ==
          M.update(lift_maybe(n, part), c, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})) : M.Moved}}
      %uw : Trio(n, after_b(n, j, M.update(part, c, fire, probe(b)), a, done, rest, sa, sb, xa, xb),
        M.settle(Nat.add(n, j), _), low(n, Yard{a, b, done, rest, sa, sb, xa, xb}),
        M.settle(j, M.update(part, c, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))))
      %update_low(Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, Unit{}, {==}, part, c, fire, nb,
          0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b), fine, held, shut) :
        Trio(n, after_b(n, j, M.update(part, c, fire, probe(b)), a, done, rest, sa, sb, xa, xb),
          M.settle(Nat.add(n, j), embed_moved(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}},
            M.update(part, c, fire, probe(b)))),
          low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), M.settle(j, _))
      b_moved(M.update(part, c, fire, probe(b)), n, j, a, done, rest, sa, sb, xa, xb, fit,
        (%Equal.sym(M.Moved, embed_moved(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}},
              M.update(part, c, fire, probe(b))),
            M.update(lift_maybe(n, part), c, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), uw) :
          HomeMoved(Some{j}, n, _); home))

# The whole updates entry n + j: the second group alone updates its j.
def b_step(+pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +j: Nat, +a: +List<M.Cell>,
  +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +nb: Nat,
  len: {List.length(&2, M.Part, pa) == n : Nat}, closed: Closed(nb, pb), +good: M.Good(nb, b),
  +lt: I.covers(1n+j, nb), +fit: {List.length(&2, M.Cell, a) == n : Nat},
  home: HomeCell(Some{j}, n, M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)),
    List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    Trio(n, next_b(M.look(b, j), List.get(&2, M.Part, pb, j), fire, n, j, a, b, done, rest, sa, sb, xa, xb),
      M.visit(M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)),
        List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), Nat.add(n, j), fire,
        whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
      low(n, Yard{a, b, done, rest, sa, sb, xa, xb}),
      M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))):
  +el = {(%fit : {M.look(b, j) == M.look(List.append(&2, M.Cell, a, b), Nat.add(_, j)) : Maybe<&2, M.Cell>};
      look_after(a, b, j)) :
    {M.look(b, j) == M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)) : Maybe<&2, M.Cell>}}
  +ep = {part_after(pa, pb, j, n, len) :
    {lift_maybe(n, List.get(&2, M.Part, pb, j)) == List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)) :
      Maybe<&2, M.Part>}}
  %el : Trio(n, next_b(M.look(b, j), List.get(&2, M.Part, pb, j), fire, n, j, a, b, done, rest, sa, sb, xa, xb),
    M.visit(_, List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), Nat.add(n, j), fire,
      whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
    low(n, Yard{a, b, done, rest, sa, sb, xa, xb}),
    M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb})))
  %ep : Trio(n, next_b(M.look(b, j), List.get(&2, M.Part, pb, j), fire, n, j, a, b, done, rest, sa, sb, xa, xb),
    M.visit(M.look(b, j), _, Nat.add(n, j), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
    low(n, Yard{a, b, done, rest, sa, sb, xa, xb}),
    M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb})))
  b_cell(M.look(b, j), List.get(&2, M.Part, pb, j), fire, n, j, a, b, done, rest, sa, sb, xa, xb, nb, {==}, good, lt,
    closed_get(nb, pb, j, closed), fit,
    (%Equal.sym(Maybe<&2, M.Cell>, M.look(b, j), M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), el) :
        HomeCell(Some{j}, n, _, lift_maybe(n, List.get(&2, M.Part, pb, j)), fire,
          whole(Yard{a, b, done, rest, sa, sb, xa, xb}));
      %Equal.sym(Maybe<&2, M.Part>, lift_maybe(n, List.get(&2, M.Part, pb, j)),
          List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), ep) :
        HomeCell(Some{j}, n, M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), _, fire,
          whole(Yard{a, b, done, rest, sa, sb, xa, xb}));
      home))

# ---- The whole loop ----

def spend_a(o: Maybe<&2, Nat>, fa: Nat) -> Nat:
  match o:
    case None{}:
      A.pred(fa)
    case Some{j}:
      fa

def spend_b(o: Maybe<&2, Nat>, fb: Nat) -> Nat:
  match o:
    case None{}:
      fb
    case Some{j}:
      A.pred(fb)

# One update of the whole (entry i, with o = past(n, i)) is one update of the
# group that owns the entry and none of the other, with each group's fuel.
def Stepped(+o: Maybe<&2, Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, +fb: Nat) -> Data:
  M.Both({whole(next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)) ==
      M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire,
        whole(Yard{a, b, done, rest, sa, sb, xa, xb})) : M.Work},
    M.Both({M.run(spend_a(o, fa), pa, fire, low(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))) ==
        M.run(fa, pa, fire, M.Work{a, below(n, done), keep_low(o, i, below(n, rest)), sa, xa, False{}}) : M.Work},
      M.Both({M.run(spend_b(o, fb), pb, fire,
            high(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))) ==
          M.run(fb, pb, fire, M.Work{b, above(n, done), keep_high(o, above(n, rest)), sb, xb, False{}}) : M.Work},
        M.Both(M.Held(n, 0n, spend_a(o, fa), low(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))),
          M.Held(nb, 0n, spend_b(o, fb), high(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)))))))

def run_cong(-f: Nat, -parts: +List<M.Part>, -fire: Bool, -v: M.Work, -w: M.Work, e: {v == w : M.Work}) ->
    {M.run(f, parts, fire, v) == M.run(f, parts, fire, w) : M.Work}:
  %e : {M.run(f, parts, fire, v) == M.run(f, parts, fire, _) : M.Work}
  {==}

def fin_a(+f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fb: Nat,
  trio: Trio(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb),
    M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire,
      whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
    M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})),
    high(n, Yard{a, b, done, rest, sa, sb, xa, xb})),
  ha: M.Held(n, 0n, 1n+f, M.Work{a, below(n, done), i <> below(n, rest), sa, xa, False{}}),
  hb: M.Held(nb, 0n, fb, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}})) ->
    Stepped(None{}, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, 1n+f, fb):
  (ew, r) = trio
  (+ea, eb0) = r
  +eb = {eb0 : {high(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)) ==
    high(n, Yard{a, b, done, rest, sa, sb, xa, xb}) : M.Work}}
  (ew, (run_cong(f, pa, fire, low(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)),
        M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})),
        ea),
      (run_cong(fb, pb, fire, high(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)),
          high(n, Yard{a, b, done, rest, sa, sb, xa, xb}), eb),
        ((%Equal.sym(M.Work, low(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)),
              M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire,
                low(n, Yard{a, b, done, rest, sa, sb, xa, xb})), ea) : M.Held(n, 0n, f, _);
            M.visited(pa, fire, n, f, a, below(n, done), i, below(n, rest), sa, xa, False{}, ha)),
          (%Equal.sym(M.Work, high(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)),
              high(n, Yard{a, b, done, rest, sa, sb, xa, xb}), eb) : M.Held(nb, 0n, fb, _);
            hb)))))

def stepped_a(fa: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fb: Nat, +eo: {past(n, i) == None{} : Maybe<&2, Nat>}, len: {List.length(&2, M.Part, pa) == n : Nat},
  ca: Closed(n, pa), +ha: M.Held(n, 0n, fa, M.Work{a, below(n, done), i <> below(n, rest), sa, xa, False{}}),
  hb: M.Held(nb, 0n, fb, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}),
  home: HomeCell(None{}, n, M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i),
    fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    Stepped(None{}, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb):
  match fa:
    case 0n:
      (good, r1) = ha
      (ld, r2) = r1
      (lt, r3) = r2
      (room, r4) = r3
      (fuel, kept) = r4
      match fuel:
    case 1n++f:
      (+good, r1) = ha
      (ld, r2) = r1
      (l2, r3) = r2
      (+lt, lr) = l2
      fin_a(f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fb,
        a_step(pa, pb, fire, i, a, b, done, rest, sa, sb, xa, xb, n, len, ca, good, lt, eo, home), ha, hb)

def good_len(n: Nat, cells: +List<M.Cell>, good: M.Good(n, cells)) -> {List.length(&2, M.Cell, cells) == n : Nat}:
  match n cells:
    case 0n Nil{}:
      {==}
    case 0n Con{c, t}:
      match good:
    case 1n+p Nil{}:
      match good:
    case 1n+p Con{c, t}:
      (fine, rest) = good
      A.succ_cong(List.length(&2, M.Cell, t), p, good_len(p, t, rest))

def fin_b(+f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +j: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat,
  trio: Trio(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb),
    M.visit(M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)),
      List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), Nat.add(n, j), fire,
      whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
    low(n, Yard{a, b, done, rest, sa, sb, xa, xb}),
    M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))),
  ha: M.Held(n, 0n, fa, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}),
  hb: M.Held(nb, 0n, 1n+f, M.Work{b, above(n, done), j <> above(n, rest), sb, xb, False{}})) ->
    Stepped(Some{j}, pa, pb, fire, n, nb, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb, fa, 1n+f):
  (ew, r) = trio
  (+ea, eb0) = r
  +eb = {eb0 : {high(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb)) ==
    M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb})) :
    M.Work}}
  (ew, (run_cong(fa, pa, fire, low(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb)),
        low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), ea),
      (run_cong(f, pb, fire, high(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb)),
          M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire,
            high(n, Yard{a, b, done, rest, sa, sb, xa, xb})), eb),
        ((%Equal.sym(M.Work, low(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb)),
              low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), ea) : M.Held(n, 0n, fa, _);
            ha),
          (%Equal.sym(M.Work, high(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb)),
              M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire,
                high(n, Yard{a, b, done, rest, sa, sb, xa, xb})), eb) : M.Held(nb, 0n, f, _);
            M.visited(pb, fire, nb, f, b, above(n, done), j, above(n, rest), sb, xb, False{}, hb))))))

def stepped_b(fb: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +j: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, len: {List.length(&2, M.Part, pa) == n : Nat}, cb: Closed(nb, pb),
  +ha: M.Held(n, 0n, fa, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}),
  +hb: M.Held(nb, 0n, fb, M.Work{b, above(n, done), j <> above(n, rest), sb, xb, False{}}),
  home: HomeCell(Some{j}, n, M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)),
    List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    Stepped(Some{j}, pa, pb, fire, n, nb, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb, fa, fb):
  match fb:
    case 0n:
      (good, r1) = hb
      (ld, r2) = r1
      (lt, r3) = r2
      (room, r4) = r3
      (fuel, kept) = r4
      match fuel:
    case 1n++f:
      (ga, ra) = ha
      (+good, r1) = hb
      (ld, r2) = r1
      (l2, r3) = r2
      (+lt, lr) = l2
      fin_b(f, pa, pb, fire, n, nb, j, a, b, done, rest, sa, sb, xa, xb, fa,
        b_step(pa, pb, fire, n, j, a, b, done, rest, sa, sb, xa, xb, nb, len, cb, good, lt, good_len(n, a, ga), home),
        ha, hb)

def stepped(o: Maybe<&2, Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, +fb: Nat, eo: {past(n, i) == o : Maybe<&2, Nat>},
  len: {List.length(&2, M.Part, pa) == n : Nat}, ca: Closed(n, pa), cb: Closed(nb, pb),
  ha: M.Held(n, 0n, fa, M.Work{a, below(n, done), keep_low(o, i, below(n, rest)), sa, xa, False{}}),
  hb: M.Held(nb, 0n, fb, M.Work{b, above(n, done), keep_high(o, above(n, rest)), sb, xb, False{}}),
  home: HomeCell(o, n, M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire,
    whole(Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb):
  match o:
    case None{}:
      stepped_a(fa, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fb, eo, len, ca, ha, hb, home)
    case Some{+j}:
      +ei = {past_some(n, i, j, eo) : {Nat.add(n, j) == i : Nat}}
      %ei : Stepped(Some{j}, pa, pb, fire, n, nb, _, a, b, done, rest, sa, sb, xa, xb, fa, fb)
      stepped_b(fb, pa, pb, fire, n, nb, j, a, b, done, rest, sa, sb, xa, xb, fa, len, cb, ha, hb,
        (%Equal.sym(Nat, Nat.add(n, j), i, ei) :
          HomeCell(Some{j}, n, M.look(List.append(&2, M.Cell, a, b), _), List.get(&2, M.Part, join_parts(pa, pb), _),
            fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}));
          home))

def st1(+o: Maybe<&2, Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, +fb: Nat, st: Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) ->
    {whole(next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)) ==
      M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire,
        whole(Yard{a, b, done, rest, sa, sb, xa, xb})) : M.Work}:
  (x, r) = st
  x

def st2(+o: Maybe<&2, Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, +fb: Nat, st: Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) ->
    {M.run(spend_a(o, fa), pa, fire, low(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))) ==
      M.run(fa, pa, fire, M.Work{a, below(n, done), keep_low(o, i, below(n, rest)), sa, xa, False{}}) : M.Work}:
  (x, r) = st
  (y, r2) = r
  y

def st3(+o: Maybe<&2, Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, +fb: Nat, st: Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) ->
    {M.run(spend_b(o, fb), pb, fire, high(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))) ==
      M.run(fb, pb, fire, M.Work{b, above(n, done), keep_high(o, above(n, rest)), sb, xb, False{}}) : M.Work}:
  (x, r) = st
  (y, r2) = r
  (z, r3) = r2
  z

def st4(+o: Maybe<&2, Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, +fb: Nat, st: Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) ->
    M.Held(n, 0n, spend_a(o, fa), low(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))):
  (x, r) = st
  (y, r2) = r
  (z, r3) = r2
  (u, v) = r3
  u

def st5(+o: Maybe<&2, Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat,
  +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool,
  +xb: Bool, +fa: Nat, +fb: Nat, st: Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) ->
    M.Held(nb, 0n, spend_b(o, fb), high(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))):
  (x, r) = st
  (y, r2) = r
  (z, r3) = r2
  (u, v) = r3
  v

# The loop's next state: one update, if any is queued.
def one(+parts: +List<M.Part>, +fire: Bool, w: M.Work) -> M.Work:
  match w:
    case M.Work{cells, done, Nil{}, sold, wrong, lost}:
      M.Work{cells, done, Nil{}, sold, wrong, lost}
    case M.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
      M.visit(M.look(cells, i), List.get(&2, M.Part, parts, i), i, fire, M.Work{cells, done, rest, sold, wrong, lost})

# If the next update puts a belt to sleep, the queue at that moment is Home.
def HomeNow(+n: Nat, parts: +List<M.Part>, fire: Bool, w: M.Work) -> Data:
  match w:
    case M.Work{cells, done, Nil{}, sold, wrong, lost}:
      Unit
    case M.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
      HomeCell(past(n, i), n, M.look(cells, i), List.get(&2, M.Part, parts, i), fire,
        M.Work{cells, done, rest, sold, wrong, lost})

# The condition: every belt that falls asleep in the next fuel updates of the
# whole machine does so with a queue that is Home.
def Calm(fuel: Nat, +n: Nat, +parts: +List<M.Part>, +fire: Bool, +w: M.Work) -> Data:
  match fuel:
    case 0n:
      Unit
    case 1n+f:
      M.Both(HomeNow(n, parts, fire, w), Calm(f, n, parts, fire, one(parts, fire, w)))

# w is the two finished works side by side: cells, done lists, counts.
def Split(+n: Nat, w: M.Work, wa: M.Work, wb: M.Work) -> Data:
  match w wa wb:
    case M.Work{c, d, t, s, x, l} M.Work{ca, da, ta, sa, xa, la} M.Work{cb, db, tb, sb, xb, lb}:
      M.Both({c == List.append(&2, M.Cell, ca, cb) : +List<M.Cell>}, M.Both({below(n, d) == da : +List<Nat>},
        M.Both({above(n, d) == db : +List<Nat>}, M.Both({t == Nil{} : +List<Nat>}, M.Both({ta == Nil{} : +List<Nat>},
          M.Both({tb == Nil{} : +List<Nat>}, M.Both({s == Nat.add(sa, sb) : Nat}, M.Both({x == xa || xb : Bool},
            M.Both(M.No(l), M.Both(M.No(la), M.No(lb)))))))))))

def run_nil(fuel: Nat, -parts: +List<M.Part>, -fire: Bool, -cells: +List<M.Cell>, -done: +List<Nat>, -sold: Nat,
  -wrong: Bool, -lost: Bool) ->
    {M.Work{cells, done, Nil{}, sold, wrong, lost} ==
      M.run(fuel, parts, fire, M.Work{cells, done, Nil{}, sold, wrong, lost}) : M.Work}:
  match fuel:
    case 0n:
      {==}
    case 1n+f:
      {==}

def sim_end(+fa: Nat, +fb: Nat, -pa: +List<M.Part>, -pb: +List<M.Part>, -fire: Bool, +n: Nat, -a: +List<M.Cell>,
  -b: +List<M.Cell>, -done: +List<Nat>, -sa: Nat, -sb: Nat, -xa: Bool, -xb: Bool) ->
    Split(n, M.Work{List.append(&2, M.Cell, a, b), done, Nil{}, Nat.add(sa, sb), xa || xb, False{}},
      M.run(fa, pa, fire, M.Work{a, below(n, done), Nil{}, sa, xa, False{}}),
      M.run(fb, pb, fire, M.Work{b, above(n, done), Nil{}, sb, xb, False{}})):
  %run_nil(fa, pa, fire, a, below(n, done), sa, xa, False{}) :
    Split(n, M.Work{List.append(&2, M.Cell, a, b), done, Nil{}, Nat.add(sa, sb), xa || xb, False{}}, _,
      M.run(fb, pb, fire, M.Work{b, above(n, done), Nil{}, sb, xb, False{}}))
  %run_nil(fb, pb, fire, b, above(n, done), sb, xb, False{}) :
    Split(n, M.Work{List.append(&2, M.Cell, a, b), done, Nil{}, Nat.add(sa, sb), xa || xb, False{}},
      M.Work{a, below(n, done), Nil{}, sa, xa, False{}}, _)
  ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==}))))))))))

# The whole loop is the two groups' loops: given the three works held with
# enough fuel, no part passing an item out of its group, and Calm.
def sim(fuel: Nat, y: Yard, +fa: Nat, +fb: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat,
  +nb: Nat, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa), +cb: Closed(nb, pb),
  hw: M.Held(Nat.add(n, nb), 0n, fuel, whole(y)), ha: M.Held(n, 0n, fa, low(n, y)),
  hb: M.Held(nb, 0n, fb, high(n, y)), calm: Calm(fuel, n, join_parts(pa, pb), fire, whole(y))) ->
    Split(n, M.run(fuel, join_parts(pa, pb), fire, whole(y)), M.run(fa, pa, fire, low(n, y)),
      M.run(fb, pb, fire, high(n, y))):
  match fuel:
    case 0n:
      match y:
        case Yard{a, b, done, Nil{}, sa, sb, xa, xb}:
          sim_end(fa, fb, pa, pb, fire, n, a, b, done, sa, sb, xa, xb)
        case Yard{a, b, done, Con{i, rest}, sa, sb, xa, xb}:
          (good, r1) = hw
          (ld, r2) = r1
          (lt, r3) = r2
          (room, r4) = r3
          (out, kept) = r4
          match out:
    case 1n++f:
      match y:
        case Yard{a, b, done, Nil{}, sa, sb, xa, xb}:
          sim_end(fa, fb, pa, pb, fire, n, a, b, done, sa, sb, xa, xb)
        case Yard{+a, +b, +done, Con{+i, +rest}, +sa, +sb, +xa, +xb}:
          (home, more) = calm
          +st = {stepped(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, {==}, len, ca,
              cb, ha, hb, home) :
            Stepped(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)}
          +ew = {st1(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st) :
            {whole(next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)) ==
              M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire,
                whole(Yard{a, b, done, rest, sa, sb, xa, xb})) : M.Work}}
          %ew : Split(n, M.run(f, join_parts(pa, pb), fire, _),
            M.run(fa, pa, fire, low(n, Yard{a, b, done, i <> rest, sa, sb, xa, xb})),
            M.run(fb, pb, fire, high(n, Yard{a, b, done, i <> rest, sa, sb, xa, xb})))
          %st2(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st) :
            Split(n, M.run(f, join_parts(pa, pb), fire,
                whole(next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))), _,
              M.run(fb, pb, fire, high(n, Yard{a, b, done, i <> rest, sa, sb, xa, xb})))
          %st3(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st) :
            Split(n, M.run(f, join_parts(pa, pb), fire,
                whole(next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))),
              M.run(spend_a(past(n, i), fa), pa, fire,
                low(n, next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))), _)
          sim(f, next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb), spend_a(past(n, i), fa),
            spend_b(past(n, i), fb), pa, pb, fire, n, nb, len, ca, cb,
            (%Equal.sym(M.Work, whole(next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)),
                M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i,
                  fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), ew) :
              M.Held(Nat.add(n, nb), 0n, f, _);
              M.visited(join_parts(pa, pb), fire, Nat.add(n, nb), f, List.append(&2, M.Cell, a, b), done, i, rest,
                Nat.add(sa, sb), xa || xb, False{}, hw)),
            st4(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st),
            st5(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st),
            (%Equal.sym(M.Work, whole(next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)),
                M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i,
                  fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), ew) :
              Calm(f, n, join_parts(pa, pb), fire, _);
              more))

# ---- Feeding inside a frame ----

def embed_fill(+f: Frame, x: M.Fill) -> M.Fill:
  match x:
    case M.Fill{level, count, w}:
      M.Fill{level, count, embed(f, w)}

def fed_in(+f: Frame, took: Maybe<&2, M.Work>, -level: Nat, -unit: Nat, -count: Nat, -w: M.Work) ->
    {embed_fill(f, M.fed(took, level, unit, count, w)) ==
      M.fed(embed_some(f, took), level, unit, count, embed(f, w)) : M.Fill}:
  match took:
    case Some{v}:
      {==}
    case None{}:
      {==}

def go_in(r: Nat, +f: Frame, +fit: Fit(side_of(f)), +port: Nat, +side: Bool, +unit: Nat, +item: M.Item, x: M.Fill,
  +n: Nat, +lt: I.covers(1n+port, n), +ok: M.Filled(n, x)) ->
    {embed_fill(f, P.fill.go(r, port, side, unit, item, x)) ==
      P.fill.go(r, Nat.add(base(f), port), side, unit, item, embed_fill(f, x)) : M.Fill}:
  match r:
    case 0n:
      {==}
    case 1n++p:
      match x:
        case M.Fill{+level, +count, +w}:
          %exits_in(f, fit, Nat.is_le(unit, level), M.Into{port, side}, item, n, 0n, M.tank(n), w, ok, lt) :
            {embed_fill(f, P.fill.go(p, port, side, unit, item,
                M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w))) ==
              P.fill.go(p, Nat.add(base(f), port), side, unit, item, M.fed(_, level, unit, count, embed(f, w))) :
              M.Fill}
          %fed_in(f, M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w) :
            {embed_fill(f, P.fill.go(p, port, side, unit, item,
                M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w))) ==
              P.fill.go(p, Nat.add(base(f), port), side, unit, item, _) : M.Fill}
          go_in(p, f, fit, port, side, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w), n, lt,
            P.filled(port, side, unit, item, level, count, w, n, ok))

def capped_in(+f: Frame, -unit: Nat, x: M.Fill) ->
    {embed_fill(f, M.capped(unit, x)) == M.capped(unit, embed_fill(f, x)) : M.Fill}:
  match x:
    case M.Fill{level, count, w}:
      {==}

# The feed's belt is one of the group's n cells.
def PortIn(+n: Nat, g: P.Feed) -> Data:
  match g:
    case P.Feed{None{}, side, item, rate}:
      Unit
    case P.Feed{Some{i}, side, item, rate}:
      I.covers(1n+i, n)

def Ported(+n: Nat, feeds: +List<P.Feed>) -> Data:
  match feeds:
    case Nil{}:
      Unit
    case Con{g, t}:
      M.Both(PortIn(n, g), Ported(n, t))

def fill_in(+f: Frame, +fit: Fit(side_of(f)), g: P.Feed, +level: Nat, +w: M.Work, +n: Nat, near: PortIn(n, g),
  ok: M.Held(n, 0n, M.tank(n), w)) ->
    {embed_fill(f, P.fill(g, level, w)) == P.fill(lift_feed(base(f), g), level, embed(f, w)) : M.Fill}:
  match g:
    case P.Feed{None{}, side, item, +rate}:
      {==}
    case P.Feed{Some{+i}, +side, +item, +rate}:
      %go_in(3n, f, fit, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, n, near, ok) :
        {embed_fill(f, M.capped(Rate.den(rate),
            P.fill.go(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}))) ==
          M.capped(Rate.den(rate), _) : M.Fill}
      capped_in(f, Rate.den(rate),
        P.fill.go(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}))

# A pour inside a frame, after backlogs lv and c0 coal and s0 sand of others.
def embed_pour(+f: Frame, lv: +List<Nat>, c0: Nat, s0: Nat, p: P.Pour) -> P.Pour:
  match p:
    case P.Pour{levels, coal, sand, w}:
      P.Pour{List.append(&2, Nat, lv, levels), Nat.add(coal, c0), Nat.add(sand, s0), embed(f, w)}

def app_assoc(lv: +List<Nat>, -levels: +List<Nat>, -level: Nat) ->
    {List.append(&2, Nat, lv, List.append(&2, Nat, levels, [level])) ==
      List.append(&2, Nat, List.append(&2, Nat, lv, levels), [level]) : +List<Nat>}:
  match lv:
    case Nil{}:
      {==}
    case Con{h, t}:
      Equal.cong(+List<Nat>, +List<Nat>, x => h <> x, List.append(&2, Nat, t, List.append(&2, Nat, levels, [level])),
        List.append(&2, Nat, List.append(&2, Nat, t, levels), [level]), app_assoc(t, levels, level))

def add_plus(+a: Nat, b: Nat) -> {Nat.add(a, b) == P.plus(a, b) : Nat}:
  match b:
    case 0n:
      A.add_zero(a)
    case 1n++q:
      Equal.trans(Nat, Nat.add(a, 1n+q), 1n+Nat.add(a, q), 1n+P.plus(a, q), A.add_succ(a, q),
        A.succ_cong(Nat.add(a, q), P.plus(a, q), add_plus(a, q)))

def plus_shift(+count: Nat, coal: Nat, +c0: Nat) ->
    {Nat.add(P.plus(count, coal), c0) == P.plus(count, Nat.add(coal, c0)) : Nat}:
  match coal:
    case 0n:
      add_plus(count, c0)
    case 1n++q:
      A.succ_cong(Nat.add(P.plus(count, q), c0), P.plus(count, Nat.add(q, c0)), plus_shift(count, q, c0))

def pour_eq(-l1: +List<Nat>, -l2: +List<Nat>, -c1: Nat, -c2: Nat, -s1: Nat, -s2: Nat, -w: M.Work,
  el: {l1 == l2 : +List<Nat>}, ec: {c1 == c2 : Nat}, es: {s1 == s2 : Nat}) ->
    {P.Pour{l1, c1, s1, w} == P.Pour{l2, c2, s2, w} : P.Pour}:
  %el : {P.Pour{l1, c1, s1, w} == P.Pour{_, c2, s2, w} : P.Pour}
  %ec : {P.Pour{l1, c1, s1, w} == P.Pour{l1, _, s2, w} : P.Pour}
  %es : {P.Pour{l1, c1, s1, w} == P.Pour{l1, c1, _, w} : P.Pour}
  {==}

def absorb_in(+f: Frame, +lv: +List<Nat>, +c0: Nat, +s0: Nat, x: M.Fill, acc: P.Pour, item: M.Item) ->
    {embed_pour(f, lv, c0, s0, P.absorb(x, acc, item)) ==
      P.absorb(embed_fill(f, x), embed_pour(f, lv, c0, s0, acc), item) : P.Pour}:
  match x:
    case M.Fill{+level, +count, +w}:
      match acc:
        case P.Pour{+levels, +coal, +sand, old}:
          match item:
            case M.Coal{}:
              pour_eq(List.append(&2, Nat, lv, List.append(&2, Nat, levels, [level])),
                List.append(&2, Nat, List.append(&2, Nat, lv, levels), [level]), Nat.add(P.plus(count, coal), c0),
                P.plus(count, Nat.add(coal, c0)), Nat.add(sand, s0), Nat.add(sand, s0), embed(f, w),
                app_assoc(lv, levels, level), plus_shift(count, coal, c0), {==})
            case M.Sand{}:
              pour_eq(List.append(&2, Nat, lv, List.append(&2, Nat, levels, [level])),
                List.append(&2, Nat, List.append(&2, Nat, lv, levels), [level]), Nat.add(coal, c0),
                Nat.add(coal, c0), Nat.add(P.plus(count, sand), s0), P.plus(count, Nat.add(sand, s0)), embed(f, w),
                app_assoc(lv, levels, level), {==}, plus_shift(count, sand, s0))
            case M.Silicon{}:
              pour_eq(List.append(&2, Nat, lv, List.append(&2, Nat, levels, [level])),
                List.append(&2, Nat, List.append(&2, Nat, lv, levels), [level]), Nat.add(coal, c0),
                Nat.add(coal, c0), Nat.add(sand, s0), Nat.add(sand, s0), embed(f, w),
                app_assoc(lv, levels, level), {==}, {==})

def item_lift(-k: Nat, g: P.Feed) -> {P.item_of(g) == P.item_of(lift_feed(k, g)) : M.Item}:
  match g:
    case P.Feed{port, side, item, rate}:
      {==}

def work_embed(+f: Frame, -lv: +List<Nat>, -c0: Nat, -s0: Nat, acc: P.Pour) ->
    {embed(f, P.work_of(acc)) == P.work_of(embed_pour(f, lv, c0, s0, acc)) : M.Work}:
  match acc:
    case P.Pour{levels, coal, sand, w}:
      {==}

def poured_one(+f: Frame, +fit: Fit(side_of(f)), +g: P.Feed, +level: Nat, +acc: P.Pour, +lv: +List<Nat>, +c0: Nat,
  +s0: Nat, +n: Nat, near: PortIn(n, g), ok: M.Held(n, 0n, M.tank(n), P.work_of(acc))) ->
    {embed_pour(f, lv, c0, s0, P.absorb(P.fill(g, level, P.work_of(acc)), acc, P.item_of(g))) ==
      P.absorb(P.fill(lift_feed(base(f), g), level, P.work_of(embed_pour(f, lv, c0, s0, acc))),
        embed_pour(f, lv, c0, s0, acc), P.item_of(lift_feed(base(f), g))) : P.Pour}:
  %item_lift(base(f), g) :
    {embed_pour(f, lv, c0, s0, P.absorb(P.fill(g, level, P.work_of(acc)), acc, P.item_of(g))) ==
      P.absorb(P.fill(lift_feed(base(f), g), level, P.work_of(embed_pour(f, lv, c0, s0, acc))),
        embed_pour(f, lv, c0, s0, acc), _) : P.Pour}
  %work_embed(f, lv, c0, s0, acc) :
    {embed_pour(f, lv, c0, s0, P.absorb(P.fill(g, level, P.work_of(acc)), acc, P.item_of(g))) ==
      P.absorb(P.fill(lift_feed(base(f), g), level, _), embed_pour(f, lv, c0, s0, acc), P.item_of(g)) : P.Pour}
  %fill_in(f, fit, g, level, P.work_of(acc), n, near, ok) :
    {embed_pour(f, lv, c0, s0, P.absorb(P.fill(g, level, P.work_of(acc)), acc, P.item_of(g))) ==
      P.absorb(_, embed_pour(f, lv, c0, s0, acc), P.item_of(g)) : P.Pour}
  absorb_in(f, lv, c0, s0, P.fill(g, level, P.work_of(acc)), acc, P.item_of(g))

def absorb_held(x: M.Fill, acc: P.Pour, item: M.Item, +n: Nat, -top: Nat, c: M.Capped(n, top, x)) ->
    M.Held(n, 0n, M.tank(n), P.work_of(P.absorb(x, acc, item))):
  match x:
    case M.Fill{level, count, w}:
      match acc:
        case P.Pour{levels, coal, sand, old}:
          match item:
            case M.Coal{}:
              (lv, held) = c
              held
            case M.Sand{}:
              (lv, held) = c
              held
            case M.Silicon{}:
              (lv, held) = c
              held

# Feeding a group inside the frame is feeding it alone.
def pour_in(feeds: +List<P.Feed>, +f: Frame, +fit: Fit(side_of(f)), +levels: +List<Nat>, +acc: P.Pour,
  +lv: +List<Nat>, +c0: Nat, +s0: Nat, +n: Nat, ported: Ported(n, feeds),
  +ok: M.Held(n, 0n, M.tank(n), P.work_of(acc))) ->
    {embed_pour(f, lv, c0, s0, P.pour(feeds, levels, acc)) ==
      P.pour(lift_feeds(base(f), feeds), levels, embed_pour(f, lv, c0, s0, acc)) : P.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+g, +rest}:
      (near, more) = ported
      %poured_one(f, fit, g, P.head0(levels), acc, lv, c0, s0, n, near, ok) :
        {embed_pour(f, lv, c0, s0, P.pour(rest, P.tail0(levels),
            P.absorb(P.fill(g, P.head0(levels), P.work_of(acc)), acc, P.item_of(g)))) ==
          P.pour(lift_feeds(base(f), rest), P.tail0(levels), _) : P.Pour}
      pour_in(rest, f, fit, P.tail0(levels), P.absorb(P.fill(g, P.head0(levels), P.work_of(acc)), acc, P.item_of(g)),
        lv, c0, s0, n, more,
        absorb_held(P.fill(g, P.head0(levels), P.work_of(acc)), acc, P.item_of(g), n, P.most(g),
          P.fill_ok(g, P.head0(levels), P.work_of(acc), n, ok)))

# One backlog per feed.
def Paired(feeds: +List<P.Feed>, levels: +List<Nat>) -> Data:
  match feeds levels:
    case Nil{} Nil{}:
      Unit
    case Con{g, r} Con{l, t}:
      Paired(r, t)
    case _ _:
      Empty

def pour_app(qa: +List<P.Feed>, -qb: +List<P.Feed>, la: +List<Nat>, -lb: +List<Nat>, -acc: P.Pour,
  paired: Paired(qa, la)) ->
    {P.pour(qb, lb, P.pour(qa, la, acc)) ==
      P.pour(List.append(&2, P.Feed, qa, qb), List.append(&2, Nat, la, lb), acc) : P.Pour}:
  match qa la:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{l, t}:
      match paired:
    case Con{g, r} Nil{}:
      match paired:
    case Con{g, r} Con{l, t}:
      pour_app(r, qb, t, lb, P.absorb(P.fill(g, l, P.work_of(acc)), acc, P.item_of(g)), paired)

def lift_feed_zero(g: P.Feed) -> {lift_feed(0n, g) == g : P.Feed}:
  match g:
    case P.Feed{None{}, side, item, rate}:
      {==}
    case P.Feed{Some{i}, side, item, rate}:
      {==}

def lift_feeds_zero(fs: +List<P.Feed>) -> {lift_feeds(0n, fs) == fs : +List<P.Feed>}:
  match fs:
    case Nil{}:
      {==}
    case Con{+g, +t}:
      %Equal.sym(+List<P.Feed>, lift_feeds(0n, t), t, lift_feeds_zero(t)) :
        {lift_feed(0n, g) <> _ == g <> t : +List<P.Feed>}
      Equal.cong(P.Feed, +List<P.Feed>, x => x <> t, lift_feed(0n, g), g, lift_feed_zero(g))

# ---- The end of a tick ----

def rev_keep_low(o: Maybe<&2, Nat>, -h: Nat, -bt: +List<Nat>, -ba: +List<Nat>) ->
    {List.reverse.go(&2, Nat, bt, keep_low(o, h, ba)) == List.reverse.go(&2, Nat, keep_low(o, h, bt), ba) :
      +List<Nat>}:
  match o:
    case None{}:
      {==}
    case Some{j}:
      {==}

def rev_keep_high(o: Maybe<&2, Nat>, -bt: +List<Nat>, -ba: +List<Nat>) ->
    {List.reverse.go(&2, Nat, bt, keep_high(o, ba)) == List.reverse.go(&2, Nat, keep_high(o, bt), ba) : +List<Nat>}:
  match o:
    case None{}:
      {==}
    case Some{j}:
      {==}

def below_rev(+n: Nat, d: +List<Nat>, +acc: +List<Nat>) ->
    {below(n, List.reverse.go(&2, Nat, d, acc)) == List.reverse.go(&2, Nat, below(n, d), below(n, acc)) :
      +List<Nat>}:
  match d:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(+List<Nat>, below(n, List.reverse.go(&2, Nat, t, h <> acc)),
        List.reverse.go(&2, Nat, below(n, t), keep_low(past(n, h), h, below(n, acc))),
        List.reverse.go(&2, Nat, keep_low(past(n, h), h, below(n, t)), below(n, acc)), below_rev(n, t, h <> acc),
        rev_keep_low(past(n, h), h, below(n, t), below(n, acc)))

def above_rev(+n: Nat, d: +List<Nat>, +acc: +List<Nat>) ->
    {above(n, List.reverse.go(&2, Nat, d, acc)) == List.reverse.go(&2, Nat, above(n, d), above(n, acc)) :
      +List<Nat>}:
  match d:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(+List<Nat>, above(n, List.reverse.go(&2, Nat, t, h <> acc)),
        List.reverse.go(&2, Nat, above(n, t), keep_high(past(n, h), above(n, acc))),
        List.reverse.go(&2, Nat, keep_high(past(n, h), above(n, t)), above(n, acc)), above_rev(n, t, h <> acc),
        rev_keep_high(past(n, h), above(n, t), above(n, acc)))

# The next tick's order of a group is the whole's next order restricted to it.
def rev_low(+n: Nat, +d: +List<Nat>, -t: +List<Nat>, -d1: +List<Nat>, -t1: +List<Nat>,
  ed: {below(n, d) == d1 : +List<Nat>}, et: {t == Nil{} : +List<Nat>}, e1: {t1 == Nil{} : +List<Nat>}) ->
    {below(n, List.reverse.go(&2, Nat, d, t)) == List.reverse.go(&2, Nat, d1, t1) : +List<Nat>}:
  %Equal.sym(+List<Nat>, t, Nil{}, et) :
    {below(n, List.reverse.go(&2, Nat, d, _)) == List.reverse.go(&2, Nat, d1, t1) : +List<Nat>}
  %Equal.sym(+List<Nat>, t1, Nil{}, e1) :
    {below(n, List.reverse.go(&2, Nat, d, Nil{})) == List.reverse.go(&2, Nat, d1, _) : +List<Nat>}
  %ed : {below(n, List.reverse.go(&2, Nat, d, Nil{})) == List.reverse.go(&2, Nat, _, Nil{}) : +List<Nat>}
  below_rev(n, d, Nil{})

def rev_high(+n: Nat, +d: +List<Nat>, -t: +List<Nat>, -d2: +List<Nat>, -t2: +List<Nat>,
  ed: {above(n, d) == d2 : +List<Nat>}, et: {t == Nil{} : +List<Nat>}, e2: {t2 == Nil{} : +List<Nat>}) ->
    {above(n, List.reverse.go(&2, Nat, d, t)) == List.reverse.go(&2, Nat, d2, t2) : +List<Nat>}:
  %Equal.sym(+List<Nat>, t, Nil{}, et) :
    {above(n, List.reverse.go(&2, Nat, d, _)) == List.reverse.go(&2, Nat, d2, t2) : +List<Nat>}
  %Equal.sym(+List<Nat>, t2, Nil{}, e2) :
    {above(n, List.reverse.go(&2, Nat, d, Nil{})) == List.reverse.go(&2, Nat, d2, _) : +List<Nat>}
  %ed : {above(n, List.reverse.go(&2, Nat, d, Nil{})) == List.reverse.go(&2, Nat, _, Nil{}) : +List<Nat>}
  above_rev(n, d, Nil{})

def bool6(fa: Bool, fb: Bool, x1: Bool, x2: Bool, p1: Bool, p2: Bool) ->
    {(fa || fb) || (False{} || ((x1 || x2) || Bool.not(p1 && p2))) ==
      (fa || (False{} || (x1 || Bool.not(p1)))) || (fb || (False{} || (x2 || Bool.not(p2)))) : Bool}:
  match fa:
    case True{}:
      {==}
    case False{}:
      match fb:
        case True{}:
          match x1:
            case True{}:
              {==}
            case False{}:
              match p1:
                case True{}:
                  {==}
                case False{}:
                  {==}
        case False{}:
          match x1:
            case True{}:
              {==}
            case False{}:
              match x2:
                case True{}:
                  match p1:
                    case True{}:
                      {==}
                    case False{}:
                      {==}
                case False{}:
                  match p1:
                    case True{}:
                      {==}
                    case False{}:
                      {==}

# The whole faults exactly when a group does.
def fault_join(fa: Bool, fb: Bool, -l: Bool, -l1: Bool, -l2: Bool, -x: Bool, x1: Bool, x2: Bool, -pw: Bool, p1: Bool,
  p2: Bool, nl: M.No(l), nl1: M.No(l1), nl2: M.No(l2), ex: {x == x1 || x2 : Bool}, ep: {pw == p1 && p2 : Bool}) ->
    {(fa || fb) || (l || (x || Bool.not(pw))) ==
      (fa || (l1 || (x1 || Bool.not(p1)))) || (fb || (l2 || (x2 || Bool.not(p2)))) : Bool}:
  %Equal.sym(Bool, l, False{}, nl) :
    {(fa || fb) || (_ || (x || Bool.not(pw))) ==
      (fa || (l1 || (x1 || Bool.not(p1)))) || (fb || (l2 || (x2 || Bool.not(p2)))) : Bool}
  %Equal.sym(Bool, l1, False{}, nl1) :
    {(fa || fb) || (False{} || (x || Bool.not(pw))) ==
      (fa || (_ || (x1 || Bool.not(p1)))) || (fb || (l2 || (x2 || Bool.not(p2)))) : Bool}
  %Equal.sym(Bool, l2, False{}, nl2) :
    {(fa || fb) || (False{} || (x || Bool.not(pw))) ==
      (fa || (False{} || (x1 || Bool.not(p1)))) || (fb || (_ || (x2 || Bool.not(p2)))) : Bool}
  %Equal.sym(Bool, x, x1 || x2, ex) :
    {(fa || fb) || (False{} || (_ || Bool.not(pw))) ==
      (fa || (False{} || (x1 || Bool.not(p1)))) || (fb || (False{} || (x2 || Bool.not(p2)))) : Bool}
  %Equal.sym(Bool, pw, p1 && p2, ep) :
    {(fa || fb) || (False{} || ((x1 || x2) || Bool.not(_))) ==
      (fa || (False{} || (x1 || Bool.not(p1)))) || (fb || (False{} || (x2 || Bool.not(p2)))) : Bool}
  bool6(fa, fb, x1, x2, p1, p2)

def sil_cases(f1: Bool, f2: Bool, -s1: Nat, -s2: Nat) ->
    {M.deliver(f1 || f2, Nat.add(s1, s2)) == M.deliver(f1 || f2, Nat.add(M.deliver(f1, s1), M.deliver(f2, s2))) : Nat}:
  match f1:
    case True{}:
      {==}
    case False{}:
      match f2:
        case True{}:
          {==}
        case False{}:
          {==}

# Unless it faults, the whole delivers what the groups deliver.
def sil_join(-fw: Bool, f1: Bool, f2: Bool, -s: Nat, -s1: Nat, -s2: Nat, ef: {fw == f1 || f2 : Bool},
  es: {s == Nat.add(s1, s2) : Nat}) ->
    {M.deliver(fw, s) == M.deliver(fw, Nat.add(M.deliver(f1, s1), M.deliver(f2, s2))) : Nat}:
  %Equal.sym(Bool, fw, f1 || f2, ef) :
    {M.deliver(_, s) == M.deliver(_, Nat.add(M.deliver(f1, s1), M.deliver(f2, s2))) : Nat}
  %Equal.sym(Nat, s, Nat.add(s1, s2), es) :
    {M.deliver(f1 || f2, _) == M.deliver(f1 || f2, Nat.add(M.deliver(f1, s1), M.deliver(f2, s2))) : Nat}
  sil_cases(f1, f2, s1, s2)

def swap_add(+b: Nat, +a: Nat) -> {Nat.add(b, a) == Nat.add(a, Nat.add(b, 0n)) : Nat}:
  %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) : {Nat.add(b, a) == Nat.add(a, _) : Nat}
  A.add_comm(b, a)

def swap_or(b: Bool, a: Bool) -> {b || a == a || (b || False{}) : Bool}:
  match b:
    case True{}:
      match a:
        case True{}:
          {==}
        case False{}:
          {==}
    case False{}:
      match a:
        case True{}:
          {==}
        case False{}:
          {==}

# ---- Inlet belts stay pure in each group ----

def pure1(g: P.Feed, cells: +List<M.Cell>) -> Bool:
  match g:
    case P.Feed{port, side, item, rate}:
      M.port_pure(M.Feed{port, rate}, item, cells)

def pure(feeds: +List<P.Feed>, +cells: +List<M.Cell>) -> Bool:
  match feeds:
    case Nil{}:
      True{}
    case Con{g, t}:
      pure1(g, cells) && pure(t, cells)

def and_true(b: Bool) -> {b == b && True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def pure_cons(g: P.Feed, rest: +List<P.Feed>, +cells: +List<M.Cell>) ->
    {P.pure_all(g <> rest, cells) == pure1(g, cells) && P.pure_all(rest, cells) : Bool}:
  match g:
    case P.Feed{port, side, item, rate}:
      match rest:
        case Nil{}:
          and_true(M.port_pure(M.Feed{port, rate}, item, cells))
        case Con{h, r}:
          {==}

def pure_same(feeds: +List<P.Feed>, +cells: +List<M.Cell>) -> {P.pure_all(feeds, cells) == pure(feeds, cells) : Bool}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+g, +t}:
      Equal.trans(Bool, P.pure_all(g <> t, cells), pure1(g, cells) && P.pure_all(t, cells),
        pure1(g, cells) && pure(t, cells), pure_cons(g, t, cells),
        Equal.cong(Bool, Bool, x => pure1(g, cells) && x, P.pure_all(t, cells), pure(t, cells), pure_same(t, cells)))

def pure_item(-o: Maybe<&2, M.Cell>, -q: Maybe<&2, M.Cell>, +item: M.Item, e: {o == q : Maybe<&2, M.Cell>}) ->
    {M.pure(o, item) == M.pure(q, item) : Bool}:
  %e : {M.pure(o, item) == M.pure(_, item) : Bool}
  {==}

def pure1_low(g: P.Feed, +c1: +List<M.Cell>, -c2: +List<M.Cell>, +n: Nat, near: PortIn(n, g), good: M.Good(n, c1)) ->
    {pure1(g, c1) == pure1(g, List.append(&2, M.Cell, c1, c2)) : Bool}:
  match g:
    case P.Feed{None{}, side, item, rate}:
      {==}
    case P.Feed{Some{+i}, side, +item, rate}:
      pure_item(M.look(c1, i), M.look(List.append(&2, M.Cell, c1, c2), i), item, look_before(n, c1, c2, i, good, near))

def pure1_high(g: P.Feed, +c1: +List<M.Cell>, +c2: +List<M.Cell>) ->
    {pure1(g, c2) == pure1(lift_feed(List.length(&2, M.Cell, c1), g), List.append(&2, M.Cell, c1, c2)) : Bool}:
  match g:
    case P.Feed{None{}, side, item, rate}:
      {==}
    case P.Feed{Some{+i}, side, +item, rate}:
      pure_item(M.look(c2, i), M.look(List.append(&2, M.Cell, c1, c2), Nat.add(List.length(&2, M.Cell, c1), i)), item,
        look_after(c1, c2, i))

def and_cong(-a: Bool, -b: Bool, -c: Bool, -d: Bool, e1: {a == b : Bool}, e2: {c == d : Bool}) ->
    {a && c == b && d : Bool}:
  %e1 : {a && c == _ && d : Bool}
  %e2 : {a && c == a && _ : Bool}
  {==}

def pure_low(qa: +List<P.Feed>, +c1: +List<M.Cell>, -c2: +List<M.Cell>, +n: Nat, ported: Ported(n, qa),
  +good: M.Good(n, c1)) -> {pure(qa, c1) == pure(qa, List.append(&2, M.Cell, c1, c2)) : Bool}:
  match qa:
    case Nil{}:
      {==}
    case Con{+g, +t}:
      (near, more) = ported
      and_cong(pure1(g, c1), pure1(g, List.append(&2, M.Cell, c1, c2)), pure(t, c1),
        pure(t, List.append(&2, M.Cell, c1, c2)), pure1_low(g, c1, c2, n, near, good),
        pure_low(t, c1, c2, n, more, good))

def pure_high(qb: +List<P.Feed>, +c1: +List<M.Cell>, +c2: +List<M.Cell>) ->
    {pure(qb, c2) == pure(lift_feeds(List.length(&2, M.Cell, c1), qb), List.append(&2, M.Cell, c1, c2)) : Bool}:
  match qb:
    case Nil{}:
      {==}
    case Con{+g, +t}:
      and_cong(pure1(g, c2), pure1(lift_feed(List.length(&2, M.Cell, c1), g), List.append(&2, M.Cell, c1, c2)),
        pure(t, c2), pure(lift_feeds(List.length(&2, M.Cell, c1), t), List.append(&2, M.Cell, c1, c2)),
        pure1_high(g, c1, c2), pure_high(t, c1, c2))

def and_assoc(a: Bool, -b: Bool, -c: Bool) -> {a && (b && c) == (a && b) && c : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def pure_app(xs: +List<P.Feed>, -ys: +List<P.Feed>, +cells: +List<M.Cell>) ->
    {pure(List.append(&2, P.Feed, xs, ys), cells) == pure(xs, cells) && pure(ys, cells) : Bool}:
  match xs:
    case Nil{}:
      {==}
    case Con{+g, +t}:
      Equal.trans(Bool, pure1(g, cells) && pure(List.append(&2, P.Feed, t, ys), cells),
        pure1(g, cells) && (pure(t, cells) && pure(ys, cells)), (pure1(g, cells) && pure(t, cells)) && pure(ys, cells),
        Equal.cong(Bool, Bool, x => pure1(g, cells) && x, pure(List.append(&2, P.Feed, t, ys), cells),
          pure(t, cells) && pure(ys, cells), pure_app(t, ys, cells)),
        and_assoc(pure1(g, cells), pure(t, cells), pure(ys, cells)))

def pure_join(+qa: +List<P.Feed>, +qb: +List<P.Feed>, +c1: +List<M.Cell>, +c2: +List<M.Cell>, +n: Nat,
  ported: Ported(n, qa), +good: M.Good(n, c1)) ->
    {P.pure_all(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2)) ==
      P.pure_all(qa, c1) && P.pure_all(qb, c2) : Bool}:
  %Equal.sym(Bool, P.pure_all(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2)),
      pure(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2)),
      pure_same(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2))) :
    {_ == P.pure_all(qa, c1) && P.pure_all(qb, c2) : Bool}
  %Equal.sym(Bool, P.pure_all(qa, c1), pure(qa, c1), pure_same(qa, c1)) :
    {pure(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2)) ==
      _ && P.pure_all(qb, c2) : Bool}
  %Equal.sym(Bool, P.pure_all(qb, c2), pure(qb, c2), pure_same(qb, c2)) :
    {pure(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2)) ==
      pure(qa, c1) && _ : Bool}
  %Equal.sym(Bool, pure(qa, c1), pure(qa, List.append(&2, M.Cell, c1, c2)), pure_low(qa, c1, c2, n, ported, good)) :
    {pure(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2)) ==
      _ && pure(qb, c2) : Bool}
  %Equal.sym(Bool, pure(qb, c2), pure(lift_feeds(n, qb), List.append(&2, M.Cell, c1, c2)),
      (%good_len(n, c1, good) :
        {pure(qb, c2) == pure(lift_feeds(_, qb), List.append(&2, M.Cell, c1, c2)) : Bool};
        pure_high(qb, c1, c2))) :
    {pure(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, M.Cell, c1, c2)) ==
      pure(qa, List.append(&2, M.Cell, c1, c2)) && _ : Bool}
  pure_app(qa, lift_feeds(n, qb), List.append(&2, M.Cell, c1, c2))

def fault_of(s: P.State) -> Bool:
  match s:
    case P.State{cells, order, levels, clock, fault}:
      fault

# s is sa and sb side by side: cells and backlogs appended, each group's
# order the whole's restricted to it, one clock, a fault if either faults.
def Joined(+n: Nat, s: P.State, sa: P.State, sb: P.State) -> Data:
  match s sa sb:
    case P.State{c, o, l, k, f} P.State{ca, oa, la, ka, fa} P.State{cb, ob, lb, kb, fb}:
      M.Both({c == List.append(&2, M.Cell, ca, cb) : +List<M.Cell>}, M.Both({below(n, o) == oa : +List<Nat>},
        M.Both({above(n, o) == ob : +List<Nat>}, M.Both({l == List.append(&2, Nat, la, lb) : +List<Nat>},
          M.Both({k == ka : Nat}, M.Both({k == kb : Nat}, {f == fa || fb : Bool}))))))

# A tick of the whole against the ticks of the groups: the next states are
# Joined, coal and sand add, and silicon adds unless the whole has faulted.
def Tocked(+n: Nat, rw: P.After, ra: P.After, rb: P.After) -> Data:
  match rw ra rb:
    case P.After{+sw, M.Report{iw, cw, dw}} P.After{sa, M.Report{ia, ca, da}} P.After{sb, M.Report{ib, cb, db}}:
      M.Both(Joined(n, sw, sa, sb), M.Both({cw == Nat.add(ca, cb) : Nat}, M.Both({dw == Nat.add(da, db) : Nat},
        {iw == M.deliver(fault_of(sw), Nat.add(ia, ib)) : Nat})))

def closed(rw: M.Work, ra: M.Work, rb: M.Work, +n: Nat, +qa: +List<P.Feed>, +qb: +List<P.Feed>, -lva: +List<Nat>,
  -lvb: +List<Nat>, +coa: Nat, +cob: Nat, +saa: Nat, +sab: Nat, -now: Nat, +fa: Bool, +fb: Bool,
  split: Split(n, rw, ra, rb), ported: Ported(n, qa), good: M.Good(n, M.cells_of(ra))) ->
    Tocked(n, P.close(List.append(&2, P.Feed, qa, lift_feeds(n, qb)),
        P.Pour{List.append(&2, Nat, lva, lvb), Nat.add(cob, coa), Nat.add(sab, saa), rw}, now, fa || fb),
      P.close(qa, P.Pour{lva, coa, saa, ra}, now, fa),
      P.close(qb, P.Pour{lvb, Nat.add(cob, 0n), Nat.add(sab, 0n), rb}, now, fb)):
  match rw ra rb:
    case M.Work{+c, +d, t, s, x, l} M.Work{+c1, d1, t1, s1, +x1, l1} M.Work{+c2, d2, t2, s2, +x2, l2}:
      (+ec, r1) = split
      (eda, r2) = r1
      (edb, r3) = r2
      (+et, r4) = r3
      (eta, r5) = r4
      (etb, r6) = r5
      (es, r7) = r6
      (ex, r8) = r7
      (nl, r9) = r8
      (nla, nlb) = r9
      +ef = {fault_join(fa, fb, l, l1, l2, x, x1, x2,
          P.pure_all(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), c), P.pure_all(qa, c1), P.pure_all(qb, c2), nl,
          nla, nlb, ex,
          (%Equal.sym(+List<M.Cell>, c, List.append(&2, M.Cell, c1, c2), ec) :
            {P.pure_all(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), _) ==
              P.pure_all(qa, c1) && P.pure_all(qb, c2) : Bool};
            pure_join(qa, qb, c1, c2, n, ported, good))) :
        {(fa || fb) || (l || (x || Bool.not(P.pure_all(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), c)))) ==
          (fa || (l1 || (x1 || Bool.not(P.pure_all(qa, c1))))) || (fb || (l2 || (x2 || Bool.not(P.pure_all(qb, c2))))) :
          Bool}}
      ((ec, (rev_low(n, d, t, d1, t1, eda, et, eta), (rev_high(n, d, t, d2, t2, edb, et, etb),
          ({==}, ({==}, ({==}, ef)))))),
        (swap_add(cob, coa), (swap_add(sab, saa),
          sil_join((fa || fb) || (l || (x || Bool.not(P.pure_all(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), c)))),
            fa || (l1 || (x1 || Bool.not(P.pure_all(qa, c1)))), fb || (l2 || (x2 || Bool.not(P.pure_all(qb, c2)))),
            s, s1, s2, ef, es))))

# ---- A whole tick ----

# The work a tick starts from.
def start(cells: +List<M.Cell>, order: +List<Nat>) -> M.Work:
  M.Work{cells, Nil{}, order, 0n, False{}, False{}}

def pour0(w: M.Work) -> P.Pour:
  P.Pour{Nil{}, 0n, 0n, w}

# A group alone with queue t; the first group before cells cb in the whole.
def fal(t: +List<Nat>) -> Frame:
  Frame{Alone{}, Nil{}, t, 0n, False{}, False{}}

def fwa(cb: +List<M.Cell>, o: +List<Nat>) -> Frame:
  Frame{Before{cb}, Nil{}, o, 0n, False{}, False{}}

def levels_of(p: P.Pour) -> +List<Nat>:
  match p:
    case P.Pour{levels, coal, sand, w}:
      levels

def coal_of(p: P.Pour) -> Nat:
  match p:
    case P.Pour{levels, coal, sand, w}:
      coal

def sand_of(p: P.Pour) -> Nat:
  match p:
    case P.Pour{levels, coal, sand, w}:
      sand

# The second group in the whole, after the first was fed (pA: fed alone on a probe).
def fwb(+n: Nat, o: +List<Nat>, pA: P.Pour) -> Frame:
  match pA:
    case P.Pour{lva, coa, saa, M.Work{ca, da, ta, sa, xa, la}}:
      Frame{After{n, ca}, Nil{}, glue(0n, ta, o), Nat.add(sa, 0n), xa || False{}, False{}}

# The whole after feeding, from the two groups fed alone on probes.
def wpour(+n: Nat, o: +List<Nat>, +pA: P.Pour, pB: P.Pour) -> P.Pour:
  embed_pour(fwb(n, o, pA), levels_of(pA), Nat.add(coal_of(pA), 0n), Nat.add(sand_of(pA), 0n), pB)

def yard1(+n: Nat, o: +List<Nat>, pA: P.Pour, pB: P.Pour) -> Yard:
  match pA pB:
    case P.Pour{lva, coa, saa, M.Work{ca, da, ta, sa, xa, la}} P.Pour{lvb, cob, sab, M.Work{cb, db, tb, sb, xb, lb}}:
      Yard{ca, cb, Nil{}, glue(n, tb, glue(0n, ta, o)), Nat.add(sa, 0n), Nat.add(sb, 0n), xa || False{}, xb || False{}}

def pour_low(+feeds: +List<P.Feed>, +f: Frame, +fit: Fit(side_of(f)), z: {base(f) == 0n : Nat},
  +levels: +List<Nat>, +acc: P.Pour, +lv: +List<Nat>, +c0: Nat, +s0: Nat, +n: Nat, ported: Ported(n, feeds),
  +ok: M.Held(n, 0n, M.tank(n), P.work_of(acc))) ->
    {embed_pour(f, lv, c0, s0, P.pour(feeds, levels, acc)) ==
      P.pour(feeds, levels, embed_pour(f, lv, c0, s0, acc)) : P.Pour}:
  %lift_feeds_zero(feeds) :
    {embed_pour(f, lv, c0, s0, P.pour(feeds, levels, acc)) ==
      P.pour(_, levels, embed_pour(f, lv, c0, s0, acc)) : P.Pour}
  %z : {embed_pour(f, lv, c0, s0, P.pour(feeds, levels, acc)) ==
    P.pour(lift_feeds(_, feeds), levels, embed_pour(f, lv, c0, s0, acc)) : P.Pour}
  pour_in(feeds, f, fit, levels, acc, lv, c0, s0, n, ported, ok)

def pour_held(feeds: +List<P.Feed>, +levels: +List<Nat>, +acc: P.Pour, +n: Nat,
  +ok: M.Held(n, 0n, M.tank(n), P.work_of(acc))) -> M.Held(n, 0n, M.tank(n), P.work_of(P.pour(feeds, levels, acc))):
  match feeds:
    case Nil{}:
      ok
    case Con{+g, rest}:
      pour_held(rest, P.tail0(levels), P.absorb(P.fill(g, P.head0(levels), P.work_of(acc)), acc, P.item_of(g)), n,
        absorb_held(P.fill(g, P.head0(levels), P.work_of(acc)), acc, P.item_of(g), n, P.most(g),
          P.fill_ok(g, P.head0(levels), P.work_of(acc), n, ok)))

def probe_tank(+n: Nat, +a: +List<M.Cell>, +good: M.Good(n, a)) -> M.Held(n, 0n, M.tank(n), probe(a)):
  M.refuel(n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), probe_held(n, a, good))

def held_queue(-n: Nat, -k: Nat, -m: Nat, w: M.Work, ok: M.Held(n, k, m, w)) -> M.Listed(n, queue_of(w)):
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      (good, r1) = ok
      (ld, r2) = r1
      (lt, r3) = r2
      lt

def app_nil(xs: +List<Nat>) -> {List.append(&2, Nat, xs, Nil{}) == xs : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{h, t}:
      Equal.cong(+List<Nat>, +List<Nat>, x => h <> x, List.append(&2, Nat, t, Nil{}), t, app_nil(t))

def whole_b(pA: P.Pour, +n: Nat, +nb: Nat, +o: +List<Nat>, +cb: +List<M.Cell>, +qb: +List<P.Feed>, +lb: +List<Nat>,
  ported: Ported(nb, qb), good: M.Good(nb, cb),
  fit: {List.length(&2, M.Cell, M.cells_of(P.work_of(pA))) == n : Nat}) ->
    {wpour(n, o, pA, P.pour(qb, lb, pour0(probe(cb)))) ==
      P.pour(lift_feeds(n, qb), lb, embed_pour(fwa(cb, o), Nil{}, 0n, 0n, pA)) : P.Pour}:
  match pA:
    case P.Pour{+lva, +coa, +saa, M.Work{+ca, da, +ta, +sa, +xa, la}}:
      %app_nil(lva) :
        {wpour(n, o, P.Pour{lva, coa, saa, M.Work{ca, da, ta, sa, xa, la}}, P.pour(qb, lb, pour0(probe(cb)))) ==
          P.pour(lift_feeds(n, qb), lb, P.Pour{_, Nat.add(coa, 0n), Nat.add(saa, 0n),
            M.Work{List.append(&2, M.Cell, ca, cb), Nil{}, glue(0n, ta, o), Nat.add(sa, 0n), xa || False{}, False{}}}) :
          P.Pour}
      %pour_in(qb, fwb(n, o, P.Pour{lva, coa, saa, M.Work{ca, da, ta, sa, xa, la}}), fit, lb, pour0(probe(cb)), lva, Nat.add(coa, 0n), Nat.add(saa, 0n), nb, ported,
          probe_tank(nb, cb, good)) :
        {wpour(n, o, P.Pour{lva, coa, saa, M.Work{ca, da, ta, sa, xa, la}}, P.pour(qb, lb, pour0(probe(cb)))) == _ : P.Pour}
      {==}

def yard_w(pA: P.Pour, pB: P.Pour, +n: Nat, +o: +List<Nat>) ->
    {whole(yard1(n, o, pA, pB)) == P.work_of(wpour(n, o, pA, pB)) : M.Work}:
  match pA pB:
    case P.Pour{+lva, +coa, +saa, M.Work{+ca, da, +ta, +sa, +xa, la}} P.Pour{+lvb, +cob, +sab, M.Work{+cb, db, +tb, +sb, +xb, lb}}:
      work_eq(List.append(&2, M.Cell, ca, cb), List.append(&2, M.Cell, ca, cb), Nil{}, Nil{}, glue(n, tb, glue(0n, ta, o)), glue(n, tb, glue(0n, ta, o)),
        Nat.add(Nat.add(sa, 0n), Nat.add(sb, 0n)), Nat.add(sb, Nat.add(sa, 0n)),
        (xa || False{}) || (xb || False{}), xb || (xa || False{}), False{}, {==}, {==}, {==},
        Equal.sym(Nat, Nat.add(sb, Nat.add(sa, 0n)), Nat.add(Nat.add(sa, 0n), Nat.add(sb, 0n)),
          swap_add(sb, Nat.add(sa, 0n))),
        Equal.sym(Bool, xb || (xa || False{}), (xa || False{}) || (xb || False{}), swap_or(xb, xa || False{})))

def yard_a(pA: P.Pour, pB: P.Pour, +n: Nat, +o: +List<Nat>, listed: M.Listed(n, queue_of(P.work_of(pA)))) ->
    {low(n, yard1(n, o, pA, pB)) == P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)) : M.Work}:
  match pA pB:
    case P.Pour{+lva, +coa, +saa, M.Work{+ca, da, +ta, +sa, +xa, la}} P.Pour{+lvb, +cob, +sab, M.Work{+cb, db, +tb, +sb, +xb, lb}}:
      lists_eq(ca, Nil{}, Nil{}, below(n, glue(n, tb, glue(0n, ta, o))), glue(0n, ta, below(n, o)), Nat.add(sa, 0n), xa || False{}, False{},
        {==},
        Equal.trans(+List<Nat>, below(n, glue(n, tb, glue(0n, ta, o))), below(n, glue(0n, ta, o)), glue(0n, ta, below(n, o)), below_glue_high(n, tb, glue(0n, ta, o)),
          below_glue_low(n, ta, o, listed)))

def yard_b(pA: P.Pour, pB: P.Pour, +n: Nat, +o: +List<Nat>, listed: M.Listed(n, queue_of(P.work_of(pA)))) ->
    {high(n, yard1(n, o, pA, pB)) == P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB)) : M.Work}:
  match pA pB:
    case P.Pour{+lva, +coa, +saa, M.Work{+ca, da, +ta, +sa, +xa, la}} P.Pour{+lvb, +cob, +sab, M.Work{+cb, db, +tb, +sb, +xb, lb}}:
      lists_eq(cb, Nil{}, Nil{}, above(n, glue(n, tb, glue(0n, ta, o))), glue(0n, tb, above(n, o)), Nat.add(sb, 0n), xb || False{}, False{},
        {==},
        Equal.trans(+List<Nat>, above(n, glue(n, tb, glue(0n, ta, o))), glue(0n, tb, above(n, glue(0n, ta, o))), glue(0n, tb, above(n, o)),
          above_glue_high(n, tb, glue(0n, ta, o)),
          Equal.cong(+List<Nat>, +List<Nat>, x => glue(0n, tb, x), above(n, glue(0n, ta, o)), above(n, o),
            above_glue_low(n, ta, o, listed))))

# The bounds a tick starts within: Ports.Steady's first three.
def Fresh(+n: Nat, +cells: +List<M.Cell>, +order: +List<Nat>) -> Data:
  M.Both(M.Good(n, cells), M.Both(M.Listed(n, order), I.covers(Nat.add(M.naps(cells), M.len(order)), n)))

def fresh_good(-n: Nat, -cells: +List<M.Cell>, -order: +List<Nat>, ok: Fresh(n, cells, order)) -> M.Good(n, cells):
  (good, rest) = ok
  good

def start_held(+n: Nat, +cells: +List<M.Cell>, +order: +List<Nat>, ok: Fresh(n, cells, order)) ->
    M.Held(n, 0n, M.tank(n), start(cells, order)):
  (good, r1) = ok
  (l, room) = r1
  M.refuel(n, 0n, Nat.add(M.len(order), M.triple(M.pending(cells, order))), start(cells, order),
    (good, (Unit{}, (l, (room, (Rep.le_refl(Nat.add(M.len(order), M.triple(M.pending(cells, order)))), {==}))))))

def fed_a(+q: +List<P.Feed>, +l: +List<Nat>, +c: +List<M.Cell>, +o: +List<Nat>, +n: Nat, ported: Ported(n, q),
  +good: M.Good(n, c)) ->
    {embed_pour(fal(o), Nil{}, 0n, 0n, P.pour(q, l, pour0(probe(c)))) == P.pour(q, l, pour0(start(c, o))) : P.Pour}:
  pour_low(q, fal(o), Unit{}, {==}, l, pour0(probe(c)), Nil{}, 0n, 0n, n, ported, probe_tank(n, c, good))

def fed_len(+q: +List<P.Feed>, +l: +List<Nat>, +c: +List<M.Cell>, +n: Nat, +good: M.Good(n, c)) ->
    {List.length(&2, M.Cell, M.cells_of(P.work_of(P.pour(q, l, pour0(probe(c)))))) == n : Nat}:
  good_len(n, M.cells_of(P.work_of(P.pour(q, l, pour0(probe(c))))),
    held_good(n, 0n, M.tank(n), P.work_of(P.pour(q, l, pour0(probe(c)))),
      pour_held(q, l, pour0(probe(c)), n, probe_tank(n, c, good))))

def fed_listed(+q: +List<P.Feed>, +l: +List<Nat>, +c: +List<M.Cell>, +n: Nat, +good: M.Good(n, c)) ->
    M.Listed(n, queue_of(P.work_of(P.pour(q, l, pour0(probe(c)))))):
  held_queue(n, 0n, M.tank(n), P.work_of(P.pour(q, l, pour0(probe(c)))),
    pour_held(q, l, pour0(probe(c)), n, probe_tank(n, c, good)))

# Feeding the whole is feeding the first group, then the second after it.
def fed_w(+qa: +List<P.Feed>, +qb: +List<P.Feed>, +la: +List<Nat>, +lb: +List<Nat>, +ca: +List<M.Cell>,
  +cb: +List<M.Cell>, +o: +List<Nat>, +n: Nat, +nb: Nat, paired: Paired(qa, la), pta: Ported(n, qa),
  ptb: Ported(nb, qb), +ga: M.Good(n, ca), +gb: M.Good(nb, cb)) ->
    {wpour(n, o, P.pour(qa, la, pour0(probe(ca))), P.pour(qb, lb, pour0(probe(cb)))) ==
      P.pour(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), List.append(&2, Nat, la, lb), pour0(start(List.append(&2, M.Cell, ca, cb), o))) : P.Pour}:
  %pour_app(qa, lift_feeds(n, qb), la, lb, pour0(start(List.append(&2, M.Cell, ca, cb), o)), paired) :
    {wpour(n, o, P.pour(qa, la, pour0(probe(ca))), P.pour(qb, lb, pour0(probe(cb)))) == _ : P.Pour}
  %pour_low(qa, fwa(cb, o), Unit{}, {==}, la, pour0(probe(ca)), Nil{}, 0n, 0n, n, pta, probe_tank(n, ca, ga)) :
    {wpour(n, o, P.pour(qa, la, pour0(probe(ca))), P.pour(qb, lb, pour0(probe(cb)))) ==
      P.pour(lift_feeds(n, qb), lb, _) : P.Pour}
  whole_b(P.pour(qa, la, pour0(probe(ca))), n, nb, o, cb, qb, lb, ptb, gb, fed_len(qa, la, ca, n, ga))

# The three loops of a tick, from the works left by feeding.
def split3(+pA: P.Pour, +pB: P.Pour, +n: Nat, +nb: Nat, +o: +List<Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +fw: Nat, +fa: Nat,
  +fb: Nat, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa), +cb: Closed(nb, pb),
  hw: M.Held(Nat.add(n, nb), 0n, fw, P.work_of(wpour(n, o, pA, pB))), ha: M.Held(n, 0n, fa, P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA))),
  hb: M.Held(nb, 0n, fb, P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB))), calm: Calm(fw, n, join_parts(pa, pb), fire, P.work_of(wpour(n, o, pA, pB))),
  +listed: M.Listed(n, queue_of(P.work_of(pA)))) ->
    Split(n, M.run(fw, join_parts(pa, pb), fire, P.work_of(wpour(n, o, pA, pB))), M.run(fa, pa, fire, P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA))),
      M.run(fb, pb, fire, P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB)))):
  %yard_w(pA, pB, n, o) :
    Split(n, M.run(fw, join_parts(pa, pb), fire, _), M.run(fa, pa, fire, P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA))), M.run(fb, pb, fire, P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB))))
  %yard_a(pA, pB, n, o, listed) :
    Split(n, M.run(fw, join_parts(pa, pb), fire, whole(yard1(n, o, pA, pB))), M.run(fa, pa, fire, _), M.run(fb, pb, fire, P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB))))
  %yard_b(pA, pB, n, o, listed) :
    Split(n, M.run(fw, join_parts(pa, pb), fire, whole(yard1(n, o, pA, pB))), M.run(fa, pa, fire, low(n, yard1(n, o, pA, pB))), M.run(fb, pb, fire, _))
  sim(fw, yard1(n, o, pA, pB), fa, fb, pa, pb, fire, n, nb, len, ca, cb,
    (%Equal.sym(M.Work, whole(yard1(n, o, pA, pB)), P.work_of(wpour(n, o, pA, pB)), yard_w(pA, pB, n, o)) : M.Held(Nat.add(n, nb), 0n, fw, _); hw),
    (%Equal.sym(M.Work, low(n, yard1(n, o, pA, pB)), P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)), yard_a(pA, pB, n, o, listed)) : M.Held(n, 0n, fa, _); ha),
    (%Equal.sym(M.Work, high(n, yard1(n, o, pA, pB)), P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB)), yard_b(pA, pB, n, o, listed)) : M.Held(nb, 0n, fb, _); hb),
    (%Equal.sym(M.Work, whole(yard1(n, o, pA, pB)), P.work_of(wpour(n, o, pA, pB)), yard_w(pA, pB, n, o)) : Calm(fw, n, join_parts(pa, pb), fire, _); calm))

def tock(pA: P.Pour, pB: P.Pour, +n: Nat, +o: +List<Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +qa: +List<P.Feed>, +qb: +List<P.Feed>, +now: Nat,
  +fa: Bool, +fb: Bool,
  split: Split(n, M.run(M.tank(List.length(&2, M.Part, join_parts(pa, pb))), join_parts(pa, pb), Nat.is_eq(now, 0n), P.work_of(wpour(n, o, pA, pB))), M.run(M.tank(List.length(&2, M.Part, pa)), pa, Nat.is_eq(now, 0n), P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA))),
    M.run(M.tank(List.length(&2, M.Part, pb)), pb, Nat.is_eq(now, 0n), P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB)))),
  ported: Ported(n, qa), good: M.Good(n, M.cells_of(M.run(M.tank(List.length(&2, M.Part, pa)), pa, Nat.is_eq(now, 0n), P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)))))) ->
    Tocked(n, P.close(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), P.ran(join_parts(pa, pb), now, wpour(n, o, pA, pB)), now, fa || fb), P.close(qa, P.ran(pa, now, embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)), now, fa),
      P.close(qb, P.ran(pb, now, embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB)), now, fb)):
  match pA pB:
    case P.Pour{+lva, +coa, +saa, +wA} P.Pour{+lvb, +cob, +sab, +wB}:
      closed(M.run(M.tank(List.length(&2, M.Part, join_parts(pa, pb))), join_parts(pa, pb), Nat.is_eq(now, 0n), embed(fwb(n, o, P.Pour{lva, coa, saa, wA}), wB)),
        M.run(M.tank(List.length(&2, M.Part, pa)), pa, Nat.is_eq(now, 0n), embed(fal(below(n, o)), wA)), M.run(M.tank(List.length(&2, M.Part, pb)), pb, Nat.is_eq(now, 0n), embed(fal(above(n, o)), wB)), n, qa, qb,
        lva, lvb, Nat.add(coa, 0n), cob, Nat.add(saa, 0n), sab, now, fa, fb, split, ported, good)

# A tick from any three pours equal to the normal forms.
def tick_by(+pA: P.Pour, +pB: P.Pour, +pw: P.Pour, +p1: P.Pour, +p2: P.Pour, +n: Nat, +nb: Nat, +o: +List<Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>,
  +qa: +List<P.Feed>, +qb: +List<P.Feed>, +now: Nat, +fa: Bool, +fb: Bool, +ew: {wpour(n, o, pA, pB) == pw : P.Pour},
  +ea: {embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA) == p1 : P.Pour}, +eb: {embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB) == p2 : P.Pour}, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa),
  +cb: Closed(nb, pb), ported: Ported(n, qa), hw: M.Held(Nat.add(n, nb), 0n, M.tank(List.length(&2, M.Part, join_parts(pa, pb))), P.work_of(pw)),
  +ha: M.Held(n, 0n, M.tank(List.length(&2, M.Part, pa)), P.work_of(p1)), hb: M.Held(nb, 0n, M.tank(List.length(&2, M.Part, pb)), P.work_of(p2)),
  calm: Calm(M.tank(List.length(&2, M.Part, join_parts(pa, pb))), n, join_parts(pa, pb), Nat.is_eq(now, 0n), P.work_of(pw)), +listed: M.Listed(n, queue_of(P.work_of(pA)))) ->
    Tocked(n, P.close(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), P.ran(join_parts(pa, pb), now, pw), now, fa || fb), P.close(qa, P.ran(pa, now, p1), now, fa),
      P.close(qb, P.ran(pb, now, p2), now, fb)):
  %ew : Tocked(n, P.close(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), P.ran(join_parts(pa, pb), now, _), now, fa || fb), P.close(qa, P.ran(pa, now, p1), now, fa),
    P.close(qb, P.ran(pb, now, p2), now, fb))
  %ea : Tocked(n, P.close(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), P.ran(join_parts(pa, pb), now, wpour(n, o, pA, pB)), now, fa || fb), P.close(qa, P.ran(pa, now, _), now, fa),
    P.close(qb, P.ran(pb, now, p2), now, fb))
  %eb : Tocked(n, P.close(List.append(&2, P.Feed, qa, lift_feeds(n, qb)), P.ran(join_parts(pa, pb), now, wpour(n, o, pA, pB)), now, fa || fb), P.close(qa, P.ran(pa, now, embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)), now, fa),
    P.close(qb, P.ran(pb, now, _), now, fb))
  +ha1 = {(%Equal.sym(P.Pour, embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA), p1, ea) : M.Held(n, 0n, M.tank(List.length(&2, M.Part, pa)), P.work_of(_)); ha) : M.Held(n, 0n, M.tank(List.length(&2, M.Part, pa)), P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)))}
  tock(pA, pB, n, o, pa, pb, qa, qb, now, fa, fb,
    split3(pA, pB, n, nb, o, pa, pb, Nat.is_eq(now, 0n), M.tank(List.length(&2, M.Part, join_parts(pa, pb))), M.tank(List.length(&2, M.Part, pa)), M.tank(List.length(&2, M.Part, pb)), len, ca, cb,
      (%Equal.sym(P.Pour, wpour(n, o, pA, pB), pw, ew) : M.Held(Nat.add(n, nb), 0n, M.tank(List.length(&2, M.Part, join_parts(pa, pb))), P.work_of(_)); hw), ha1,
      (%Equal.sym(P.Pour, embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB), p2, eb) : M.Held(nb, 0n, M.tank(List.length(&2, M.Part, pb)), P.work_of(_)); hb),
      (%Equal.sym(P.Pour, wpour(n, o, pA, pB), pw, ew) : Calm(M.tank(List.length(&2, M.Part, join_parts(pa, pb))), n, join_parts(pa, pb), Nat.is_eq(now, 0n), P.work_of(_)); calm), listed),
    ported,
    held_good(n, 0n, M.tank(n), M.run(M.tank(List.length(&2, M.Part, pa)), pa, Nat.is_eq(now, 0n), P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA))), M.run_ok(M.tank(List.length(&2, M.Part, pa)), pa, Nat.is_eq(now, 0n), n, P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)), ha1)))

def len_append(xs: +List<M.Part>, -ys: +List<M.Part>) ->
    {List.length(&2, M.Part, List.append(&2, M.Part, xs, ys)) ==
      Nat.add(List.length(&2, M.Part, xs), List.length(&2, M.Part, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{h, t}:
      A.succ_cong(List.length(&2, M.Part, List.append(&2, M.Part, t, ys)),
        Nat.add(List.length(&2, M.Part, t), List.length(&2, M.Part, ys)), len_append(t, ys))

def len_lift(-k: Nat, ps: +List<M.Part>) ->
    {List.length(&2, M.Part, lift_parts(k, ps)) == List.length(&2, M.Part, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{h, t}:
      A.succ_cong(List.length(&2, M.Part, lift_parts(k, t)), List.length(&2, M.Part, t), len_lift(k, t))

def join_len(+pa: +List<M.Part>, +pb: +List<M.Part>) -> {List.length(&2, M.Part, join_parts(pa, pb)) == Nat.add(List.length(&2, M.Part, pa), List.length(&2, M.Part, pb)) : Nat}:
  %len_lift(List.length(&2, M.Part, pa), pb) : {List.length(&2, M.Part, join_parts(pa, pb)) == Nat.add(List.length(&2, M.Part, pa), _) : Nat}
  len_append(pa, lift_parts(List.length(&2, M.Part, pa), pb))

# One tick of two groups laid side by side, in components.
def tick_core(+pa: +List<M.Part>, +pb: +List<M.Part>, +qa: +List<P.Feed>, +qb: +List<P.Feed>, +ca: +List<M.Cell>, +cb: +List<M.Cell>,
  +o: +List<Nat>, +la: +List<Nat>, +lb: +List<Nat>, +k: Nat, +fa: Bool, +fb: Bool, +sa: Closed(List.length(&2, M.Part, pa), pa),
  +sb: Closed(List.length(&2, M.Part, pb), pb), +pta: Ported(List.length(&2, M.Part, pa), qa), +ptb: Ported(List.length(&2, M.Part, pb), qb), paired: Paired(qa, la),
  rw: Fresh(List.length(&2, M.Part, join_parts(pa, pb)), List.append(&2, M.Cell, ca, cb), o), +ra: Fresh(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o)),
  +rb: Fresh(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o)),
  calm: Calm(M.tank(List.length(&2, M.Part, join_parts(pa, pb))), List.length(&2, M.Part, pa), join_parts(pa, pb), Nat.is_eq(M.later(k), 0n), P.work_of(P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), List.append(&2, Nat, la, lb), pour0(start(List.append(&2, M.Cell, ca, cb), o)))))) ->
    Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{List.append(&2, M.Cell, ca, cb), o, List.append(&2, Nat, la, lb), k, fa || fb}),
      P.tick(P.Plant{pa, qa}, P.State{ca, below(List.length(&2, M.Part, pa), o), la, k, fa}),
      P.tick(P.Plant{pb, qb}, P.State{cb, above(List.length(&2, M.Part, pa), o), lb, k, fb})):
  tick_by(P.pour(qa, la, pour0(probe(ca))), P.pour(qb, lb, pour0(probe(cb))), P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), List.append(&2, Nat, la, lb), pour0(start(List.append(&2, M.Cell, ca, cb), o))),
    P.pour(qa, la, pour0(start(ca, below(List.length(&2, M.Part, pa), o)))), P.pour(qb, lb, pour0(start(cb, above(List.length(&2, M.Part, pa), o)))), List.length(&2, M.Part, pa), List.length(&2, M.Part, pb), o, pa, pb,
    qa, qb, M.later(k), fa, fb,
    fed_w(qa, qb, la, lb, ca, cb, o, List.length(&2, M.Part, pa), List.length(&2, M.Part, pb), paired, pta, ptb, fresh_good(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra),
      fresh_good(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o), rb)),
    fed_a(qa, la, ca, below(List.length(&2, M.Part, pa), o), List.length(&2, M.Part, pa), pta, fresh_good(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra)),
    fed_a(qb, lb, cb, above(List.length(&2, M.Part, pa), o), List.length(&2, M.Part, pb), ptb, fresh_good(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o), rb)), {==}, sa, sb, pta,
    (%join_len(pa, pb) : M.Held(_, 0n, M.tank(List.length(&2, M.Part, join_parts(pa, pb))), P.work_of(P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), List.append(&2, Nat, la, lb), pour0(start(List.append(&2, M.Cell, ca, cb), o)))));
      pour_held(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), List.append(&2, Nat, la, lb), pour0(start(List.append(&2, M.Cell, ca, cb), o)), List.length(&2, M.Part, join_parts(pa, pb)),
        start_held(List.length(&2, M.Part, join_parts(pa, pb)), List.append(&2, M.Cell, ca, cb), o, rw))),
    pour_held(qa, la, pour0(start(ca, below(List.length(&2, M.Part, pa), o))), List.length(&2, M.Part, pa), start_held(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra)),
    pour_held(qb, lb, pour0(start(cb, above(List.length(&2, M.Part, pa), o))), List.length(&2, M.Part, pb), start_held(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o), rb)), calm,
    fed_listed(qa, la, ca, List.length(&2, M.Part, pa), fresh_good(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra)))

# ---- The theorem on Ports plants and states ----

# Every exit and every inlet of the plant points at one of its own parts.
def Sealed(m: P.Plant) -> Data:
  match m:
    case P.Plant{+parts, +feeds}:
      M.Both(Closed(List.length(&2, M.Part, parts), parts), Ported(List.length(&2, M.Part, parts), feeds))

# The state holds one backlog per inlet.
def levels_state(s: P.State) -> +List<Nat>:
  match s:
    case P.State{cells, order, levels, clock, fault}:
      levels

def Fed(m: P.Plant, s: P.State) -> Data:
  match m:
    case P.Plant{parts, +feeds}:
      Paired(feeds, levels_state(s))

# In this tick of m from s, every belt that falls asleep is Home (see Home):
# the groups split at cell n keep their own update orders.
def CalmTick(+n: Nat, m: P.Plant, s: P.State) -> Data:
  match m s:
    case P.Plant{+parts, +feeds} P.State{+cells, +order, +levels, +clock, fault}:
      Calm(M.tank(List.length(&2, M.Part, parts)), n, parts, Nat.is_eq(M.later(clock), 0n),
        P.work_of(P.pour(feeds, levels, pour0(start(cells, order)))))

# One tick of join(a, b) is one tick of a and one of b, when the tick is calm.
def tick_join(a: P.Plant, b: P.Plant, s: P.State, sa: P.State, sb: P.State, seal_a: Sealed(a), seal_b: Sealed(b),
  joined: Joined(P.size(a), s, sa, sb),
  ok: P.Steady(P.size(join(a, b)), P.fcount(join(a, b)), P.ftop(join(a, b)), s),
  oka: P.Steady(P.size(a), P.fcount(a), P.ftop(a), sa), okb: P.Steady(P.size(b), P.fcount(b), P.ftop(b), sb),
  fed: Fed(a, sa), calm: CalmTick(P.size(a), join(a, b), s)) ->
    Tocked(P.size(a), P.tick(join(a, b), s), P.tick(a, sa), P.tick(b, sb)):
  match a b:
    case P.Plant{+pa, +qa} P.Plant{+pb, +qb}:
      match s sa sb:
        case P.State{+c, +o, +l, +k, +f} P.State{+ca, +oa, +la, +ka, +fa} P.State{+cb, +ob, +lb, +kb, +fb}:
          (+sla, pta0) = seal_a
          (+slb, ptb0) = seal_b
          (+ec, j1) = joined
          (+eda, j2) = j1
          (+edb, j3) = j2
          (+el, j4) = j3
          (eka, j5) = j4
          (ekb, ef) = j5
          (g, r1) = ok
          (lo, r2) = r1
          (room, r3) = r2
          (ga, q1) = oka
          (loa, q2) = q1
          (rooma, q3) = q2
          (gb, p1) = okb
          (lob, p2) = p1
          (roomb, p3) = p2
          +pta = {pta0 : Ported(List.length(&2, M.Part, pa), qa)}
          +ptb = {ptb0 : Ported(List.length(&2, M.Part, pb), qb)}
          +ra = {(ga, ((%Equal.sym(+List<Nat>, below(List.length(&2, M.Part, pa), o), oa, eda) : M.Listed(List.length(&2, M.Part, pa), _); loa),
              (%Equal.sym(+List<Nat>, below(List.length(&2, M.Part, pa), o), oa, eda) : I.covers(Nat.add(M.naps(ca), M.len(_)), List.length(&2, M.Part, pa)); rooma))) :
            Fresh(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o))}
          +rb = {(gb, ((%Equal.sym(+List<Nat>, above(List.length(&2, M.Part, pa), o), ob, edb) : M.Listed(List.length(&2, M.Part, pb), _); lob),
              (%Equal.sym(+List<Nat>, above(List.length(&2, M.Part, pa), o), ob, edb) : I.covers(Nat.add(M.naps(cb), M.len(_)), List.length(&2, M.Part, pb)); roomb))) :
            Fresh(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o))}
          %Equal.sym(Bool, f, fa || fb, ef) : Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{c, o, l, k, _}), P.tick(P.Plant{pa, qa}, P.State{ca, oa, la, ka, fa}), P.tick(P.Plant{pb, qb}, P.State{cb, ob, lb, kb, fb}))
          %Equal.sym(+List<M.Cell>, c, List.append(&2, M.Cell, ca, cb), ec) : Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{_, o, l, k, fa || fb}), P.tick(P.Plant{pa, qa}, P.State{ca, oa, la, ka, fa}), P.tick(P.Plant{pb, qb}, P.State{cb, ob, lb, kb, fb}))
          %Equal.sym(+List<Nat>, l, List.append(&2, Nat, la, lb), el) : Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{List.append(&2, M.Cell, ca, cb), o, _, k, fa || fb}), P.tick(P.Plant{pa, qa}, P.State{ca, oa, la, ka, fa}), P.tick(P.Plant{pb, qb}, P.State{cb, ob, lb, kb, fb}))
          %eda : Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{List.append(&2, M.Cell, ca, cb), o, List.append(&2, Nat, la, lb), k, fa || fb}),
            P.tick(P.Plant{pa, qa}, P.State{ca, _, la, ka, fa}), P.tick(P.Plant{pb, qb}, P.State{cb, ob, lb, kb, fb}))
          %edb : Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{List.append(&2, M.Cell, ca, cb), o, List.append(&2, Nat, la, lb), k, fa || fb}),
            P.tick(P.Plant{pa, qa}, P.State{ca, below(List.length(&2, M.Part, pa), o), la, ka, fa}),
            P.tick(P.Plant{pb, qb}, P.State{cb, _, lb, kb, fb}))
          %eka : Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{List.append(&2, M.Cell, ca, cb), o, List.append(&2, Nat, la, lb), k, fa || fb}),
            P.tick(P.Plant{pa, qa}, P.State{ca, below(List.length(&2, M.Part, pa), o), la, _, fa}),
            P.tick(P.Plant{pb, qb}, P.State{cb, above(List.length(&2, M.Part, pa), o), lb, kb, fb}))
          %ekb : Tocked(List.length(&2, M.Part, pa), P.tick(P.Plant{join_parts(pa, pb), List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb))}, P.State{List.append(&2, M.Cell, ca, cb), o, List.append(&2, Nat, la, lb), k, fa || fb}),
            P.tick(P.Plant{pa, qa}, P.State{ca, below(List.length(&2, M.Part, pa), o), la, k, fa}),
            P.tick(P.Plant{pb, qb}, P.State{cb, above(List.length(&2, M.Part, pa), o), lb, _, fb}))
          tick_core(pa, pb, qa, qb, ca, cb, o, la, lb, k, fa, fb, sla, slb, pta, ptb, fed,
            ((%ec : M.Good(List.length(&2, M.Part, join_parts(pa, pb)), _); g), (lo,
              (%ec : I.covers(Nat.add(M.naps(_), M.len(o)), List.length(&2, M.Part, join_parts(pa, pb))); room))),
            ra, rb,
            (%el : Calm(M.tank(List.length(&2, M.Part, join_parts(pa, pb))), List.length(&2, M.Part, pa), join_parts(pa, pb), Nat.is_eq(M.later(k), 0n), P.work_of(P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), _, pour0(start(List.append(&2, M.Cell, ca, cb), o)))));
              (%ec : Calm(M.tank(List.length(&2, M.Part, join_parts(pa, pb))), List.length(&2, M.Part, pa), join_parts(pa, pb), Nat.is_eq(M.later(k), 0n), P.work_of(P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), l, pour0(start(_, o)))));
                calm)))

# ---- Any number of ticks ----

def paired_snoc(pre: +List<P.Feed>, lv: +List<Nat>, -g: P.Feed, -level: Nat, ok: Paired(pre, lv)) ->
    Paired(List.append(&2, P.Feed, pre, [g]), List.append(&2, Nat, lv, [level])):
  match pre lv:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{l, t}:
      match ok:
    case Con{h, r} Nil{}:
      match ok:
    case Con{h, r} Con{l, t}:
      paired_snoc(r, t, g, level, ok)

def absorb_paired(x: M.Fill, acc: P.Pour, item: M.Item, +pre: +List<P.Feed>, -g: P.Feed,
  ok: Paired(pre, levels_of(acc))) -> Paired(List.append(&2, P.Feed, pre, [g]), levels_of(P.absorb(x, acc, item))):
  match x:
    case M.Fill{level, count, w}:
      match acc:
        case P.Pour{+levels, coal, sand, old}:
          match item:
            case M.Coal{}:
              paired_snoc(pre, levels, g, level, ok)
            case M.Sand{}:
              paired_snoc(pre, levels, g, level, ok)
            case M.Silicon{}:
              paired_snoc(pre, levels, g, level, ok)

def feeds_nil(pre: +List<P.Feed>) -> {pre == List.append(&2, P.Feed, pre, Nil{}) : +List<P.Feed>}:
  match pre:
    case Nil{}:
      {==}
    case Con{h, t}:
      Equal.cong(+List<P.Feed>, +List<P.Feed>, x => h <> x, t, List.append(&2, P.Feed, t, Nil{}), feeds_nil(t))

def feeds_assoc(pre: +List<P.Feed>, -g: P.Feed, -rest: +List<P.Feed>) ->
    {List.append(&2, P.Feed, List.append(&2, P.Feed, pre, [g]), rest) == List.append(&2, P.Feed, pre, g <> rest) :
      +List<P.Feed>}:
  match pre:
    case Nil{}:
      {==}
    case Con{h, t}:
      Equal.cong(+List<P.Feed>, +List<P.Feed>, x => h <> x,
        List.append(&2, P.Feed, List.append(&2, P.Feed, t, [g]), rest), List.append(&2, P.Feed, t, g <> rest),
        feeds_assoc(t, g, rest))

# Feeding leaves one backlog per inlet.
def pour_paired(fs: +List<P.Feed>, +lv: +List<Nat>, +acc: P.Pour, +pre: +List<P.Feed>,
  ok: Paired(pre, levels_of(acc))) -> Paired(List.append(&2, P.Feed, pre, fs), levels_of(P.pour(fs, lv, acc))):
  match fs:
    case Nil{}:
      %feeds_nil(pre) : Paired(_, levels_of(acc))
      ok
    case Con{+g, +rest}:
      %feeds_assoc(pre, g, rest) : Paired(_, levels_of(P.pour(rest, P.tail0(lv), P.absorb(P.fill(g, P.head0(lv), P.work_of(acc)), acc, P.item_of(g)))))
      pour_paired(rest, P.tail0(lv), P.absorb(P.fill(g, P.head0(lv), P.work_of(acc)), acc, P.item_of(g)), List.append(&2, P.Feed, pre, [g]),
        absorb_paired(P.fill(g, P.head0(lv), P.work_of(acc)), acc, P.item_of(g), pre, g, ok))

def ran_levels(+parts: +List<M.Part>, +now: Nat, p: P.Pour) ->
    {levels_of(p) == levels_of(P.ran(parts, now, p)) : +List<Nat>}:
  match p:
    case P.Pour{levels, coal, sand, w}:
      {==}

def close_fed(-qs: +List<P.Feed>, +feeds: +List<P.Feed>, p: P.Pour, +now: Nat, +fault: Bool,
  ok: Paired(qs, levels_of(p))) -> Paired(qs, levels_state(P.state_after(P.close(feeds, p, now, fault)))):
  match p:
    case P.Pour{levels, coal, sand, M.Work{cells, done, todo, sold, wrong, lost}}:
      ok

def fed_next(a: P.Plant, sa: P.State) -> Fed(a, P.state_after(P.tick(a, sa))):
  match a sa:
    case P.Plant{+parts, +feeds} P.State{+cells, +order, +levels, +clock, +fault}:
      close_fed(feeds, feeds, P.ran(parts, M.later(clock), P.pour(feeds, levels, pour0(start(cells, order)))), M.later(clock), fault,
        (%ran_levels(parts, M.later(clock), P.pour(feeds, levels, pour0(start(cells, order)))) : Paired(feeds, _);
          pour_paired(feeds, levels, pour0(start(cells, order)), Nil{}, Unit{})))

def joined_next(+n: Nat, rw: P.After, ra: P.After, rb: P.After, t: Tocked(n, rw, ra, rb)) ->
    Joined(n, P.state_after(rw), P.state_after(ra), P.state_after(rb)):
  match rw ra rb:
    case P.After{sw, M.Report{iw, cw, dw}} P.After{sa, M.Report{ia, ca, da}} P.After{sb, M.Report{ib, cb, db}}:
      (j, rest) = t
      j

# What every tick keeps: s is sa and sb side by side, all within Ports' bounds.
def Inv(+a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State) -> Data:
  M.Both(Joined(P.size(a), s, sa, sb),
    M.Both(P.Steady(P.size(join(a, b)), P.fcount(join(a, b)), P.ftop(join(a, b)), s),
      M.Both(P.Steady(P.size(a), P.fcount(a), P.ftop(a), sa),
        M.Both(P.Steady(P.size(b), P.fcount(b), P.ftop(b), sb), Fed(a, sa)))))

def tick_sum(+a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State, +seal_a: Sealed(a), +seal_b: Sealed(b), inv: Inv(a, b, s, sa, sb), calm: CalmTick(P.size(a), join(a, b), s)) ->
    Tocked(P.size(a), P.tick(join(a, b), s), P.tick(a, sa), P.tick(b, sb)):
  (j, r1) = inv
  (ok, r2) = r1
  (oka, r3) = r2
  (okb, fed) = r3
  tick_join(a, b, s, sa, sb, seal_a, seal_b, j, ok, oka, okb, fed, calm)

def tick_inv(+a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State, +seal_a: Sealed(a), +seal_b: Sealed(b), inv: Inv(a, b, s, sa, sb), calm: CalmTick(P.size(a), join(a, b), s)) -> Inv(a, b, P.state_after(P.tick(join(a, b), s)), P.state_after(P.tick(a, sa)), P.state_after(P.tick(b, sb))):
  (j, r1) = inv
  (+ok, r2) = r1
  (+oka, r3) = r2
  (+okb, fed) = r3
  (joined_next(P.size(a), P.tick(join(a, b), s), P.tick(a, sa), P.tick(b, sb),
      tick_join(a, b, s, sa, sb, seal_a, seal_b, j, ok, oka, okb, fed, calm)),
    (P.tick_ok(join(a, b), s, ok), (P.tick_ok(a, sa, oka), (P.tick_ok(b, sb, okb), fed_next(a, sa)))))

# The state after t ticks.
def ticks(t: Nat, +m: P.Plant, s: P.State) -> P.State:
  match t:
    case 0n:
      s
    case 1n+p:
      ticks(p, m, P.state_after(P.tick(m, s)))

# Each of the first t ticks of m from s is calm.
def CalmRun(t: Nat, +n: Nat, +m: P.Plant, +s: P.State) -> Data:
  match t:
    case 0n:
      Unit
    case 1n+p:
      M.Both(CalmTick(n, m, s), CalmRun(p, n, m, P.state_after(P.tick(m, s))))

# After t calm ticks the whole is still the two groups side by side.
def run_join(t: Nat, +a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State, +seal_a: Sealed(a), +seal_b: Sealed(b), inv: Inv(a, b, s, sa, sb), calm: CalmRun(t, P.size(a), join(a, b), s)) ->
    Inv(a, b, ticks(t, join(a, b), s), ticks(t, a, sa), ticks(t, b, sb)):
  match t:
    case 0n:
      inv
    case 1n+p:
      (c0, rest) = calm
      run_join(p, a, b, P.state_after(P.tick(join(a, b), s)), P.state_after(P.tick(a, sa)), P.state_after(P.tick(b, sb)), seal_a, seal_b, tick_inv(a, b, s, sa, sb, seal_a, seal_b, inv, c0), rest)

# At every tick of a calm run the whole's counters are the sums of the groups'.
def sum_join(t: Nat, +a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State, +seal_a: Sealed(a), +seal_b: Sealed(b), inv: Inv(a, b, s, sa, sb), calm: CalmRun(1n+t, P.size(a), join(a, b), s)) ->
    Tocked(P.size(a), P.tick(join(a, b), ticks(t, join(a, b), s)), P.tick(a, ticks(t, a, sa)),
      P.tick(b, ticks(t, b, sb))):
  match t:
    case 0n:
      (c0, u) = calm
      tick_sum(a, b, s, sa, sb, seal_a, seal_b, inv, c0)
    case 1n+p:
      (c0, rest) = calm
      sum_join(p, a, b, P.state_after(P.tick(join(a, b), s)), P.state_after(P.tick(a, sa)), P.state_after(P.tick(b, sb)), seal_a, seal_b, tick_inv(a, b, s, sa, sb, seal_a, seal_b, inv, c0), rest)

# ---- A condition on the groups alone: no belt falls asleep ----

def QuietMoved(r: M.Moved) -> Data:
  match r:
    case M.Moved{c, w}:
      M.No(M.asleep(c))

def QuietCell(cell: Maybe<&2, M.Cell>, part: Maybe<&2, M.Part>, fire: Bool, w: M.Work) -> Data:
  match cell:
    case None{}:
      Unit
    case Some{c}:
      QuietMoved(M.update(part, c, fire, w))

# The next update does not put its cell to sleep.
def QuietNow(parts: +List<M.Part>, fire: Bool, w: M.Work) -> Data:
  match w:
    case M.Work{cells, done, Nil{}, sold, wrong, lost}:
      Unit
    case M.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
      QuietCell(M.look(cells, i), List.get(&2, M.Part, parts, i), fire, M.Work{cells, done, rest, sold, wrong, lost})

# None of the next fuel updates puts a cell to sleep.
def Quiet(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, +w: M.Work) -> Data:
  match fuel:
    case 0n:
      Unit
    case 1n+f:
      M.Both(QuietNow(parts, fire, w), Quiet(f, parts, fire, one(parts, fire, w)))

def quiet_less(f: Nat, +parts: +List<M.Part>, +fire: Bool, +w: M.Work, q: Quiet(1n+f, parts, fire, w)) ->
    Quiet(f, parts, fire, w):
  match f:
    case 0n:
      Unit{}
    case 1n+g:
      (now, more) = q
      (now, quiet_less(g, parts, fire, one(parts, fire, w), more))

# Calm and quiet together.
def Still(fuel: Nat, +n: Nat, +parts: +List<M.Part>, +fire: Bool, +w: M.Work) -> Data:
  match fuel:
    case 0n:
      Unit
    case 1n+f:
      M.Both(HomeNow(n, parts, fire, w), M.Both(QuietNow(parts, fire, w), Still(f, n, parts, fire, one(parts, fire, w))))

def still_calm(fuel: Nat, +n: Nat, +parts: +List<M.Part>, +fire: Bool, +w: M.Work, st: Still(fuel, n, parts, fire, w)) ->
    Calm(fuel, n, parts, fire, w):
  match fuel:
    case 0n:
      Unit{}
    case 1n+f:
      (home, r) = st
      (now, more) = r
      (home, still_calm(f, n, parts, fire, one(parts, fire, w), more))

def still_quiet(fuel: Nat, +n: Nat, +parts: +List<M.Part>, +fire: Bool, +w: M.Work,
  st: Still(fuel, n, parts, fire, w)) -> Quiet(fuel, parts, fire, w):
  match fuel:
    case 0n:
      Unit{}
    case 1n+f:
      (home, r) = st
      (now, more) = r
      (now, still_quiet(f, n, parts, fire, one(parts, fire, w), more))

def home_quiet(o: Maybe<&2, Nat>, +n: Nat, +f1: Frame, f2: Frame, r: M.Moved, q: QuietMoved(embed_moved(f2, r))) ->
    HomeMoved(o, n, embed_moved(f1, r)):
  match r:
    case M.Moved{+c, w}:
      %Equal.sym(Bool, M.asleep(c), False{}, q) : Home(_, o, n, queue_of(embed(f1, w)))
      Unit{}

def quiet_moved(-f1: Frame, -f2: Frame, r: M.Moved, q: QuietMoved(embed_moved(f2, r))) ->
    QuietMoved(embed_moved(f1, r)):
  match r:
    case M.Moved{c, w}:
      q

def a_home_cell(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +fire: Bool, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +n: Nat,
  e: {M.look(a, i) == cell : Maybe<&2, M.Cell>}, +good: M.Good(n, a), +shut: Shut(n, part),
  quiet: QuietCell(cell, part, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}})) -> HomeCell(None{}, n, cell, part, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  match cell:
    case None{}:
      Unit{}
    case Some{+c}:
      +fine = {(%e : M.MaybeFine(_); M.good_look(n, a, i, good)) : M.Fine(c)}
      +held = {probe_held(n, a, good) : M.Held(n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a))}
      %update_low(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, Unit{}, {==}, part, c, fire, n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), fine, held, shut) : HomeMoved(None{}, n, _)
      home_quiet(None{}, n, Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, M.update(part, c, fire, probe(a)),
        (%Equal.sym(M.Moved, embed_moved(Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, M.update(part, c, fire, probe(a))), M.update(part, c, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}),
            update_low(Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, Unit{}, {==}, part, c, fire, n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), fine, held, shut)) : QuietMoved(_);
          quiet))

def a_still_cell(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +fire: Bool, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +n: Nat,
  e: {M.look(a, i) == cell : Maybe<&2, M.Cell>}, +good: M.Good(n, a), +shut: Shut(n, part),
  quiet: QuietCell(cell, part, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}})) -> QuietCell(cell, part, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  match cell:
    case None{}:
      Unit{}
    case Some{+c}:
      +fine = {(%e : M.MaybeFine(_); M.good_look(n, a, i, good)) : M.Fine(c)}
      +held = {probe_held(n, a, good) : M.Held(n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a))}
      %update_low(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, Unit{}, {==}, part, c, fire, n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), fine, held, shut) : QuietMoved(_)
      quiet_moved(Frame{Before{b}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, M.update(part, c, fire, probe(a)),
        (%Equal.sym(M.Moved, embed_moved(Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, M.update(part, c, fire, probe(a))), M.update(part, c, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}),
            update_low(Frame{Alone{}, below(n, done), below(n, rest), sa, xa, False{}}, Unit{}, {==}, part, c, fire, n, 0n, M.triple(Nat.add(M.naps(a), 0n)), probe(a), fine, held, shut)) : QuietMoved(_);
          quiet))

# A quiet update of the first group alone is a calm, quiet update of the whole.
def a_home(+pa: +List<M.Part>, -pb: +List<M.Part>, +fire: Bool, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +n: Nat,
  len: {List.length(&2, M.Part, pa) == n : Nat}, closed: Closed(n, pa), +good: M.Good(n, a), +lt: I.covers(1n+i, n),
  quiet: QuietCell(M.look(a, i), List.get(&2, M.Part, pa, i), fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    HomeCell(None{}, n, M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  %look_before(n, a, b, i, good, lt) : HomeCell(None{}, n, _, List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  %part_before(pa, pb, i, n, len, lt) : HomeCell(None{}, n, M.look(a, i), _, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  a_home_cell(M.look(a, i), List.get(&2, M.Part, pa, i), fire, i, a, b, done, rest, sa, sb, xa, xb, n, {==}, good, closed_get(n, pa, i, closed),
    quiet)

def a_still(+pa: +List<M.Part>, -pb: +List<M.Part>, +fire: Bool, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +n: Nat,
  len: {List.length(&2, M.Part, pa) == n : Nat}, closed: Closed(n, pa), +good: M.Good(n, a), +lt: I.covers(1n+i, n),
  quiet: QuietCell(M.look(a, i), List.get(&2, M.Part, pa, i), fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    QuietCell(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  %look_before(n, a, b, i, good, lt) : QuietCell(_, List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  %part_before(pa, pb, i, n, len, lt) : QuietCell(M.look(a, i), _, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  a_still_cell(M.look(a, i), List.get(&2, M.Part, pa, i), fire, i, a, b, done, rest, sa, sb, xa, xb, n, {==}, good, closed_get(n, pa, i, closed),
    quiet)

def b_home_cell(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +fire: Bool, +n: Nat, +j: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +nb: Nat,
  e: {M.look(b, j) == cell : Maybe<&2, M.Cell>}, +good: M.Good(nb, b), +shut: Shut(nb, part),
  +fit: {List.length(&2, M.Cell, a) == n : Nat}, quiet: QuietCell(cell, part, fire, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}})) ->
    HomeCell(Some{j}, n, cell, lift_maybe(n, part), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  match cell:
    case None{}:
      Unit{}
    case Some{+c}:
      +fine = {(%e : M.MaybeFine(_); M.good_look(nb, b, j, good)) : M.Fine(c)}
      +held = {probe_held(nb, b, good) : M.Held(nb, 0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b))}
      %update_in(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, fit, part, c, fire, nb, 0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b), fine, held, shut) : HomeMoved(Some{j}, n, _)
      home_quiet(Some{j}, n, Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, M.update(part, c, fire, probe(b)),
        (%Equal.sym(M.Moved, embed_moved(Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, M.update(part, c, fire, probe(b))), M.update(part, c, fire, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}),
            update_low(Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, Unit{}, {==}, part, c, fire, nb, 0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b), fine, held, shut)) : QuietMoved(_);
          quiet))

def b_still_cell(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +fire: Bool, +n: Nat, +j: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +nb: Nat,
  e: {M.look(b, j) == cell : Maybe<&2, M.Cell>}, +good: M.Good(nb, b), +shut: Shut(nb, part),
  +fit: {List.length(&2, M.Cell, a) == n : Nat}, quiet: QuietCell(cell, part, fire, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}})) ->
    QuietCell(cell, lift_maybe(n, part), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  match cell:
    case None{}:
      Unit{}
    case Some{+c}:
      +fine = {(%e : M.MaybeFine(_); M.good_look(nb, b, j, good)) : M.Fine(c)}
      +held = {probe_held(nb, b, good) : M.Held(nb, 0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b))}
      %update_in(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, fit, part, c, fire, nb, 0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b), fine, held, shut) : QuietMoved(_)
      quiet_moved(Frame{After{n, a}, done, rest, Nat.add(sa, sb), xa || xb, False{}}, Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, M.update(part, c, fire, probe(b)),
        (%Equal.sym(M.Moved, embed_moved(Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, M.update(part, c, fire, probe(b))), M.update(part, c, fire, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}),
            update_low(Frame{Alone{}, above(n, done), above(n, rest), sb, xb, False{}}, Unit{}, {==}, part, c, fire, nb, 0n, M.triple(Nat.add(M.naps(b), 0n)), probe(b), fine, held, shut)) : QuietMoved(_);
          quiet))

def b_home(+pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +j: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +nb: Nat, len: {List.length(&2, M.Part, pa) == n : Nat},
  closed: Closed(nb, pb), +good: M.Good(nb, b), +lt: I.covers(1n+j, nb),
  +fit: {List.length(&2, M.Cell, a) == n : Nat},
  quiet: QuietCell(M.look(b, j), List.get(&2, M.Part, pb, j), fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    HomeCell(Some{j}, n, M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  +el = {(%fit : {M.look(b, j) == M.look(List.append(&2, M.Cell, a, b), Nat.add(_, j)) : Maybe<&2, M.Cell>}; look_after(a, b, j)) :
    {M.look(b, j) == M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)) : Maybe<&2, M.Cell>}}
  %el : HomeCell(Some{j}, n, _, List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  %part_after(pa, pb, j, n, len) : HomeCell(Some{j}, n, M.look(b, j), _, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  b_home_cell(M.look(b, j), List.get(&2, M.Part, pb, j), fire, n, j, a, b, done, rest, sa, sb, xa, xb, nb, {==}, good,
    closed_get(nb, pb, j, closed), fit, quiet)

def b_still(+pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +j: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +nb: Nat, len: {List.length(&2, M.Part, pa) == n : Nat},
  closed: Closed(nb, pb), +good: M.Good(nb, b), +lt: I.covers(1n+j, nb),
  +fit: {List.length(&2, M.Cell, a) == n : Nat},
  quiet: QuietCell(M.look(b, j), List.get(&2, M.Part, pb, j), fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))) ->
    QuietCell(M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  +el = {(%fit : {M.look(b, j) == M.look(List.append(&2, M.Cell, a, b), Nat.add(_, j)) : Maybe<&2, M.Cell>}; look_after(a, b, j)) :
    {M.look(b, j) == M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)) : Maybe<&2, M.Cell>}}
  %el : QuietCell(_, List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  %part_after(pa, pb, j, n, len) : QuietCell(M.look(b, j), _, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))
  b_still_cell(M.look(b, j), List.get(&2, M.Part, pb, j), fire, n, j, a, b, done, rest, sa, sb, xa, xb, nb, {==}, good,
    closed_get(nb, pb, j, closed), fit, quiet)

def trio2(+n: Nat, +y: Yard, -vw: M.Work, -va: M.Work, -vb: M.Work, t: Trio(n, y, vw, va, vb)) ->
    {low(n, y) == va : M.Work}:
  (ew, r) = t
  (ea, eb) = r
  ea

def trio3(+n: Nat, +y: Yard, -vw: M.Work, -va: M.Work, -vb: M.Work, t: Trio(n, y, vw, va, vb)) ->
    {high(n, y) == vb : M.Work}:
  (ew, r) = t
  (ea, eb) = r
  eb

# One quiet update: calm and quiet in the whole, stepped, and both groups
# quiet for f more updates.
def QStep(+o: Maybe<&2, Nat>, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat, +fb: Nat) -> Data:
  M.Both(HomeCell(o, n, M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
    M.Both(QuietCell(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})),
      M.Both(Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb),
        M.Both(Quiet(f, pa, fire, low(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))),
          Quiet(f, pb, fire, high(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)))))))

def qstep_a(fa: Nat, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fb: Nat,
  +eo: {past(n, i) == None{} : Maybe<&2, Nat>}, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa),
  +ha: M.Held(n, 0n, fa, M.Work{a, below(n, done), i <> below(n, rest), sa, xa, False{}}), hb: M.Held(nb, 0n, fb, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}}), qa: Quiet(1n+f, pa, fire, M.Work{a, below(n, done), i <> below(n, rest), sa, xa, False{}}),
  qb: Quiet(1n+f, pb, fire, M.Work{b, above(n, done), above(n, rest), sb, xb, False{}})) -> QStep(None{}, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb):
  match fa:
    case 0n:
      (good, r1) = ha
      (ld, r2) = r1
      (lt, r3) = r2
      (room, r4) = r3
      (fuel, kept) = r4
      match fuel:
    case 1n++g:
      (+good, r1) = ha
      (ld, r2) = r1
      (l2, r3) = r2
      (+lt, lr) = l2
      (+qnow, qtail) = qa
      +home = {a_home(pa, pb, fire, i, a, b, done, rest, sa, sb, xa, xb, n, len, ca, good, lt, qnow) :
        HomeCell(None{}, n, M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))}
      +trio = {a_step(pa, pb, fire, i, a, b, done, rest, sa, sb, xa, xb, n, len, ca, good, lt, eo, home) : Trio(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb), M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})), high(n, Yard{a, b, done, rest, sa, sb, xa, xb}))}
      (home, (a_still(pa, pb, fire, i, a, b, done, rest, sa, sb, xa, xb, n, len, ca, good, lt, qnow),
        (stepped_a(1n+g, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fb, eo, len, ca, ha, hb, home),
          ((%Equal.sym(M.Work, low(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)), M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})), trio2(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb), M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})), high(n, Yard{a, b, done, rest, sa, sb, xa, xb}), trio)) :
              Quiet(f, pa, fire, _); qtail),
            (%Equal.sym(M.Work, high(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb)), high(n, Yard{a, b, done, rest, sa, sb, xa, xb}), trio3(n, next(None{}, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb), M.visit(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), i, fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), M.visit(M.look(a, i), List.get(&2, M.Part, pa, i), i, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb})), high(n, Yard{a, b, done, rest, sa, sb, xa, xb}), trio)) :
              Quiet(f, pb, fire, _); quiet_less(f, pb, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb}), qb))))))

def qstep_b(fb: Nat, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +j: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat,
  +len: {List.length(&2, M.Part, pa) == n : Nat}, +cb: Closed(nb, pb), +ha: M.Held(n, 0n, fa, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}),
  +hb: M.Held(nb, 0n, fb, M.Work{b, above(n, done), j <> above(n, rest), sb, xb, False{}}), qa: Quiet(1n+f, pa, fire, M.Work{a, below(n, done), below(n, rest), sa, xa, False{}}), qb: Quiet(1n+f, pb, fire, M.Work{b, above(n, done), j <> above(n, rest), sb, xb, False{}})) ->
    QStep(Some{j}, f, pa, pb, fire, n, nb, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb, fa, fb):
  match fb:
    case 0n:
      (good, r1) = hb
      (ld, r2) = r1
      (lt, r3) = r2
      (room, r4) = r3
      (fuel, kept) = r4
      match fuel:
    case 1n++g:
      (+ga, ra) = ha
      (+good, r1) = hb
      (ld, r2) = r1
      (l2, r3) = r2
      (+lt, lr) = l2
      (+qnow, qtail) = qb
      +home = {b_home(pa, pb, fire, n, j, a, b, done, rest, sa, sb, xa, xb, nb, len, cb, good, lt, good_len(n, a, ga), qnow) :
        HomeCell(Some{j}, n, M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb}))}
      +trio = {b_step(pa, pb, fire, n, j, a, b, done, rest, sa, sb, xa, xb, nb, len, cb, good, lt, good_len(n, a, ga), home) :
        Trio(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb), M.visit(M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), Nat.add(n, j), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb})))}
      (home, (b_still(pa, pb, fire, n, j, a, b, done, rest, sa, sb, xa, xb, nb, len, cb, good, lt, good_len(n, a, ga), qnow),
        (stepped_b(1n+g, pa, pb, fire, n, nb, j, a, b, done, rest, sa, sb, xa, xb, fa, len, cb, ha, hb, home),
          ((%Equal.sym(M.Work, low(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb)), low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), trio2(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb), M.visit(M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), Nat.add(n, j), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb})), trio)) :
              Quiet(f, pa, fire, _); quiet_less(f, pa, fire, low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), qa)),
            (%Equal.sym(M.Work, high(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb)), M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb})), trio3(n, next(Some{j}, pa, pb, fire, n, Nat.add(n, j), a, b, done, rest, sa, sb, xa, xb), M.visit(M.look(List.append(&2, M.Cell, a, b), Nat.add(n, j)), List.get(&2, M.Part, join_parts(pa, pb), Nat.add(n, j)), Nat.add(n, j), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})), low(n, Yard{a, b, done, rest, sa, sb, xa, xb}), M.visit(M.look(b, j), List.get(&2, M.Part, pb, j), j, fire, high(n, Yard{a, b, done, rest, sa, sb, xa, xb})), trio)) :
              Quiet(f, pb, fire, _); qtail)))))

def qstep(o: Maybe<&2, Nat>, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat, +fb: Nat,
  eo: {past(n, i) == o : Maybe<&2, Nat>}, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa),
  +cb: Closed(nb, pb), +ha: M.Held(n, 0n, fa, M.Work{a, below(n, done), keep_low(o, i, below(n, rest)), sa, xa, False{}}),
  +hb: M.Held(nb, 0n, fb, M.Work{b, above(n, done), keep_high(o, above(n, rest)), sb, xb, False{}}),
  qa: Quiet(1n+f, pa, fire, M.Work{a, below(n, done), keep_low(o, i, below(n, rest)), sa, xa, False{}}),
  qb: Quiet(1n+f, pb, fire, M.Work{b, above(n, done), keep_high(o, above(n, rest)), sb, xb, False{}})) ->
    QStep(o, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb):
  match o:
    case None{}:
      qstep_a(fa, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fb, eo, len, ca, ha, hb, qa, qb)
    case Some{+j}:
      +ei = {past_some(n, i, j, eo) : {Nat.add(n, j) == i : Nat}}
      %ei : QStep(Some{j}, f, pa, pb, fire, n, nb, _, a, b, done, rest, sa, sb, xa, xb, fa, fb)
      qstep_b(fb, f, pa, pb, fire, n, nb, j, a, b, done, rest, sa, sb, xa, xb, fa, len, cb, ha, hb, qa, qb)

def q1(+o: Maybe<&2, Nat>, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat, +fb: Nat, qs: QStep(o, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) ->
    HomeCell(o, n, M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  (h, r) = qs
  h

def q2(+o: Maybe<&2, Nat>, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat, +fb: Nat, qs: QStep(o, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) -> QuietCell(M.look(List.append(&2, M.Cell, a, b), i), List.get(&2, M.Part, join_parts(pa, pb), i), fire, whole(Yard{a, b, done, rest, sa, sb, xa, xb})):
  (h, r1) = qs
  (q, r2) = r1
  q

def q3(+o: Maybe<&2, Nat>, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat, +fb: Nat, qs: QStep(o, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) -> Stepped(o, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb):
  (h, r1) = qs
  (q, r2) = r1
  (st, r3) = r2
  st

def q4(+o: Maybe<&2, Nat>, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat, +fb: Nat, qs: QStep(o, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) -> Quiet(f, pa, fire, low(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))):
  (h, r1) = qs
  (q, r2) = r1
  (st, r3) = r2
  (ua, ub) = r3
  ua

def q5(+o: Maybe<&2, Nat>, +f: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat, +i: Nat, +a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sa: Nat, +sb: Nat, +xa: Bool, +xb: Bool, +fa: Nat, +fb: Nat, qs: QStep(o, f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)) -> Quiet(f, pb, fire, high(n, next(o, pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb))):
  (h, r1) = qs
  (q, r2) = r1
  (st, r3) = r2
  (ua, ub) = r3
  ub

# If neither group alone puts a cell to sleep, the whole is calm and quiet.
def calm_quiet(fuel: Nat, y: Yard, +fa: Nat, +fb: Nat, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +n: Nat, +nb: Nat,
  +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa), +cb: Closed(nb, pb),
  ha: M.Held(n, 0n, fa, low(n, y)), hb: M.Held(nb, 0n, fb, high(n, y)), qa: Quiet(fuel, pa, fire, low(n, y)),
  qb: Quiet(fuel, pb, fire, high(n, y))) -> Still(fuel, n, join_parts(pa, pb), fire, whole(y)):
  match fuel:
    case 0n:
      Unit{}
    case 1n++f:
      match y:
        case Yard{+a, +b, +done, Nil{}, +sa, +sb, +xa, +xb}:
          (Unit{}, (Unit{}, calm_quiet(f, Yard{a, b, done, Nil{}, sa, sb, xa, xb}, fa, fb, pa, pb, fire, n, nb, len, ca, cb, ha, hb,
            quiet_less(f, pa, fire, low(n, Yard{a, b, done, Nil{}, sa, sb, xa, xb}), qa), quiet_less(f, pb, fire, high(n, Yard{a, b, done, Nil{}, sa, sb, xa, xb}), qb))))
        case Yard{+a, +b, +done, Con{+i, +rest}, +sa, +sb, +xa, +xb}:
          +qs = {qstep(past(n, i), f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, {==}, len, ca, cb, ha, hb, qa, qb) : QStep(past(n, i), f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)}
          +st = {q3(past(n, i), f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, qs) : Stepped(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb)}
          (q1(past(n, i), f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, qs), (q2(past(n, i), f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, qs),
            (%st1(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st) : Still(f, n, join_parts(pa, pb), fire, _);
              calm_quiet(f, next(past(n, i), pa, pb, fire, n, i, a, b, done, rest, sa, sb, xa, xb), spend_a(past(n, i), fa), spend_b(past(n, i), fb), pa, pb, fire, n, nb, len, ca, cb,
                st4(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st), st5(past(n, i), pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, st), q4(past(n, i), f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, qs), q5(past(n, i), f, pa, pb, fire, n, nb, i, a, b, done, rest, sa, sb, xa, xb, fa, fb, qs)))))

def still3(+pA: P.Pour, +pB: P.Pour, +n: Nat, +nb: Nat, +o: +List<Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>, +fire: Bool, +fw: Nat, +fa: Nat,
  +fb: Nat, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa), +cb: Closed(nb, pb),
  ha: M.Held(n, 0n, fa, P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA))), hb: M.Held(nb, 0n, fb, P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB))),
  ua: Quiet(fw, pa, fire, P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA))), ub: Quiet(fw, pb, fire, P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB))),
  +listed: M.Listed(n, queue_of(P.work_of(pA)))) -> Still(fw, n, join_parts(pa, pb), fire, P.work_of(wpour(n, o, pA, pB))):
  %yard_w(pA, pB, n, o) : Still(fw, n, join_parts(pa, pb), fire, _)
  calm_quiet(fw, yard1(n, o, pA, pB), fa, fb, pa, pb, fire, n, nb, len, ca, cb,
    (%Equal.sym(M.Work, low(n, yard1(n, o, pA, pB)), P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)), yard_a(pA, pB, n, o, listed)) : M.Held(n, 0n, fa, _); ha),
    (%Equal.sym(M.Work, high(n, yard1(n, o, pA, pB)), P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB)), yard_b(pA, pB, n, o, listed)) : M.Held(nb, 0n, fb, _); hb),
    (%Equal.sym(M.Work, low(n, yard1(n, o, pA, pB)), P.work_of(embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA)), yard_a(pA, pB, n, o, listed)) : Quiet(fw, pa, fire, _); ua),
    (%Equal.sym(M.Work, high(n, yard1(n, o, pA, pB)), P.work_of(embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB)), yard_b(pA, pB, n, o, listed)) : Quiet(fw, pb, fire, _); ub))

def still_by(+pA: P.Pour, +pB: P.Pour, +pw: P.Pour, +p1: P.Pour, +p2: P.Pour, +n: Nat, +nb: Nat, +o: +List<Nat>, +pa: +List<M.Part>, +pb: +List<M.Part>,
  +fire: Bool, +fw: Nat, +fa: Nat, +fb: Nat, ew: {wpour(n, o, pA, pB) == pw : P.Pour}, +ea: {embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA) == p1 : P.Pour},
  +eb: {embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB) == p2 : P.Pour}, +len: {List.length(&2, M.Part, pa) == n : Nat}, +ca: Closed(n, pa), +cb: Closed(nb, pb),
  ha: M.Held(n, 0n, fa, P.work_of(p1)), hb: M.Held(nb, 0n, fb, P.work_of(p2)),
  ua: Quiet(fw, pa, fire, P.work_of(p1)), ub: Quiet(fw, pb, fire, P.work_of(p2)),
  +listed: M.Listed(n, queue_of(P.work_of(pA)))) -> Still(fw, n, join_parts(pa, pb), fire, P.work_of(pw)):
  %ew : Still(fw, n, join_parts(pa, pb), fire, P.work_of(_))
  still3(pA, pB, n, nb, o, pa, pb, fire, fw, fa, fb, len, ca, cb,
    (%Equal.sym(P.Pour, embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA), p1, ea) : M.Held(n, 0n, fa, P.work_of(_)); ha),
    (%Equal.sym(P.Pour, embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB), p2, eb) : M.Held(nb, 0n, fb, P.work_of(_)); hb),
    (%Equal.sym(P.Pour, embed_pour(fal(below(n, o)), Nil{}, 0n, 0n, pA), p1, ea) : Quiet(fw, pa, fire, P.work_of(_)); ua),
    (%Equal.sym(P.Pour, embed_pour(fal(above(n, o)), Nil{}, 0n, 0n, pB), p2, eb) : Quiet(fw, pb, fire, P.work_of(_)); ub), listed)

def still_core(+pa: +List<M.Part>, +pb: +List<M.Part>, +qa: +List<P.Feed>, +qb: +List<P.Feed>, +ca: +List<M.Cell>, +cb: +List<M.Cell>,
  +o: +List<Nat>, +la: +List<Nat>, +lb: +List<Nat>, +fire: Bool, +fw: Nat, +sa: Closed(List.length(&2, M.Part, pa), pa), +sb: Closed(List.length(&2, M.Part, pb), pb),
  +pta: Ported(List.length(&2, M.Part, pa), qa), +ptb: Ported(List.length(&2, M.Part, pb), qb), paired: Paired(qa, la), +ra: Fresh(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o)),
  +rb: Fresh(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o)),
  ua: Quiet(fw, pa, fire, P.work_of(P.pour(qa, la, pour0(start(ca, below(List.length(&2, M.Part, pa), o)))))),
  ub: Quiet(fw, pb, fire, P.work_of(P.pour(qb, lb, pour0(start(cb, above(List.length(&2, M.Part, pa), o))))))) ->
    Still(fw, List.length(&2, M.Part, pa), join_parts(pa, pb), fire, P.work_of(P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), List.append(&2, Nat, la, lb), pour0(start(List.append(&2, M.Cell, ca, cb), o))))):
  still_by(P.pour(qa, la, pour0(probe(ca))), P.pour(qb, lb, pour0(probe(cb))), P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), List.append(&2, Nat, la, lb), pour0(start(List.append(&2, M.Cell, ca, cb), o))),
    P.pour(qa, la, pour0(start(ca, below(List.length(&2, M.Part, pa), o)))), P.pour(qb, lb, pour0(start(cb, above(List.length(&2, M.Part, pa), o)))), List.length(&2, M.Part, pa), List.length(&2, M.Part, pb), o, pa, pb,
    fire, fw, M.tank(List.length(&2, M.Part, pa)), M.tank(List.length(&2, M.Part, pb)),
    fed_w(qa, qb, la, lb, ca, cb, o, List.length(&2, M.Part, pa), List.length(&2, M.Part, pb), paired, pta, ptb, fresh_good(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra),
      fresh_good(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o), rb)),
    fed_a(qa, la, ca, below(List.length(&2, M.Part, pa), o), List.length(&2, M.Part, pa), pta, fresh_good(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra)),
    fed_a(qb, lb, cb, above(List.length(&2, M.Part, pa), o), List.length(&2, M.Part, pb), ptb, fresh_good(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o), rb)), {==}, sa, sb,
    pour_held(qa, la, pour0(start(ca, below(List.length(&2, M.Part, pa), o))), List.length(&2, M.Part, pa), start_held(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra)),
    pour_held(qb, lb, pour0(start(cb, above(List.length(&2, M.Part, pa), o))), List.length(&2, M.Part, pb), start_held(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o), rb)), ua, ub,
    fed_listed(qa, la, ca, List.length(&2, M.Part, pa), fresh_good(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o), ra)))

# ---- The quiet condition on Ports plants and states ----

# In this tick of m from s, none of the first fuel updates puts a cell to sleep.
def QuietTick(+fuel: Nat, m: P.Plant, s: P.State) -> Data:
  match m s:
    case P.Plant{+parts, +feeds} P.State{+cells, +order, +levels, +clock, fault}:
      Quiet(fuel, parts, Nat.is_eq(M.later(clock), 0n), P.work_of(P.pour(feeds, levels, pour0(start(cells, order)))))

def StillTick(+fuel: Nat, +n: Nat, m: P.Plant, s: P.State) -> Data:
  match m s:
    case P.Plant{+parts, +feeds} P.State{+cells, +order, +levels, +clock, fault}:
      Still(fuel, n, parts, Nat.is_eq(M.later(clock), 0n),
        P.work_of(P.pour(feeds, levels, pour0(start(cells, order)))))

def still_calm_tick(+n: Nat, m: P.Plant, s: P.State, st: StillTick(M.tank(P.size(m)), n, m, s)) -> CalmTick(n, m, s):
  match m s:
    case P.Plant{+parts, +feeds} P.State{+cells, +order, +levels, +clock, fault}:
      still_calm(M.tank(List.length(&2, M.Part, parts)), n, parts, Nat.is_eq(M.later(clock), 0n),
        P.work_of(P.pour(feeds, levels, pour0(start(cells, order)))), st)

def still_quiet_tick(+fuel: Nat, +n: Nat, m: P.Plant, s: P.State, st: StillTick(fuel, n, m, s)) ->
    QuietTick(fuel, m, s):
  match m s:
    case P.Plant{+parts, +feeds} P.State{+cells, +order, +levels, +clock, fault}:
      still_quiet(fuel, n, parts, Nat.is_eq(M.later(clock), 0n),
        P.work_of(P.pour(feeds, levels, pour0(start(cells, order)))), st)

# If a and b alone put no cell to sleep in this tick, neither does join(a, b),
# and its tick is calm: whatever the interleaving of the update order.
def still_tick(a: P.Plant, b: P.Plant, s: P.State, sa: P.State, sb: P.State, +fuel: Nat, seal_a: Sealed(a),
  seal_b: Sealed(b), joined: Joined(P.size(a), s, sa, sb), oka: P.Steady(P.size(a), P.fcount(a), P.ftop(a), sa),
  okb: P.Steady(P.size(b), P.fcount(b), P.ftop(b), sb), fed: Fed(a, sa), ua: QuietTick(fuel, a, sa),
  ub: QuietTick(fuel, b, sb)) -> StillTick(fuel, P.size(a), join(a, b), s):
  match a b:
    case P.Plant{+pa, +qa} P.Plant{+pb, +qb}:
      match s sa sb:
        case P.State{+c, +o, +l, +k, +f} P.State{+ca, +oa, +la, +ka, +fa} P.State{+cb, +ob, +lb, +kb, +fb}:
          (+sla, pta0) = seal_a
          (+slb, ptb0) = seal_b
          (ec, j1) = joined
          (+eda, j2) = j1
          (+edb, j3) = j2
          (el, j4) = j3
          (eka, j5) = j4
          (ekb, ef) = j5
          (ga, q1) = oka
          (loa, q2) = q1
          (rooma, q3) = q2
          (gb, p1) = okb
          (lob, p2) = p1
          (roomb, p3) = p2
          +pta = {pta0 : Ported(List.length(&2, M.Part, pa), qa)}
          +ptb = {ptb0 : Ported(List.length(&2, M.Part, pb), qb)}
          +ra = {(ga, ((%Equal.sym(+List<Nat>, below(List.length(&2, M.Part, pa), o), oa, eda) : M.Listed(List.length(&2, M.Part, pa), _); loa),
              (%Equal.sym(+List<Nat>, below(List.length(&2, M.Part, pa), o), oa, eda) : I.covers(Nat.add(M.naps(ca), M.len(_)), List.length(&2, M.Part, pa)); rooma))) :
            Fresh(List.length(&2, M.Part, pa), ca, below(List.length(&2, M.Part, pa), o))}
          +rb = {(gb, ((%Equal.sym(+List<Nat>, above(List.length(&2, M.Part, pa), o), ob, edb) : M.Listed(List.length(&2, M.Part, pb), _); lob),
              (%Equal.sym(+List<Nat>, above(List.length(&2, M.Part, pa), o), ob, edb) : I.covers(Nat.add(M.naps(cb), M.len(_)), List.length(&2, M.Part, pb)); roomb))) :
            Fresh(List.length(&2, M.Part, pb), cb, above(List.length(&2, M.Part, pa), o))}
          %Equal.sym(+List<M.Cell>, c, List.append(&2, M.Cell, ca, cb), ec) :
            Still(fuel, List.length(&2, M.Part, pa), join_parts(pa, pb), Nat.is_eq(M.later(k), 0n), P.work_of(P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), l, pour0(start(_, o)))))
          %Equal.sym(+List<Nat>, l, List.append(&2, Nat, la, lb), el) :
            Still(fuel, List.length(&2, M.Part, pa), join_parts(pa, pb), Nat.is_eq(M.later(k), 0n), P.work_of(P.pour(List.append(&2, P.Feed, qa, lift_feeds(List.length(&2, M.Part, pa), qb)), _, pour0(start(List.append(&2, M.Cell, ca, cb), o)))))
          still_core(pa, pb, qa, qb, ca, cb, o, la, lb, Nat.is_eq(M.later(k), 0n), fuel, sla, slb, pta, ptb, fed, ra, rb,
            (%Equal.sym(Nat, k, ka, eka) :
              Quiet(fuel, pa, Nat.is_eq(M.later(_), 0n), P.work_of(P.pour(qa, la, pour0(start(ca, below(List.length(&2, M.Part, pa), o))))));
              (%Equal.sym(+List<Nat>, below(List.length(&2, M.Part, pa), o), oa, eda) :
                Quiet(fuel, pa, Nat.is_eq(M.later(ka), 0n), P.work_of(P.pour(qa, la, pour0(start(ca, _)))));
                ua)),
            (%Equal.sym(Nat, k, kb, ekb) :
              Quiet(fuel, pb, Nat.is_eq(M.later(_), 0n), P.work_of(P.pour(qb, lb, pour0(start(cb, above(List.length(&2, M.Part, pa), o))))));
              (%Equal.sym(+List<Nat>, above(List.length(&2, M.Part, pa), o), ob, edb) :
                Quiet(fuel, pb, Nat.is_eq(M.later(kb), 0n), P.work_of(P.pour(qb, lb, pour0(start(cb, _)))));
                ub)))

def calm_inv(+a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State, +seal_a: Sealed(a), +seal_b: Sealed(b), inv: Inv(a, b, s, sa, sb), ua: QuietTick(M.tank(P.size(join(a, b))), a, sa), ub: QuietTick(M.tank(P.size(join(a, b))), b, sb)) ->
    CalmTick(P.size(a), join(a, b), s):
  (j, r1) = inv
  (ok, r2) = r1
  (oka, r3) = r2
  (okb, fed) = r3
  still_calm_tick(P.size(a), join(a, b), s,
    still_tick(a, b, s, sa, sb, M.tank(P.size(join(a, b))), seal_a, seal_b, j, oka, okb, fed, ua, ub))

# Each of the first t ticks of m from s is quiet for fuel updates.
def QuietRun(t: Nat, +fuel: Nat, +m: P.Plant, +s: P.State) -> Data:
  match t:
    case 0n:
      Unit
    case 1n+p:
      M.Both(QuietTick(fuel, m, s), QuietRun(p, fuel, m, P.state_after(P.tick(m, s))))

# If the groups run alone never put a cell to sleep, the whole stays the two
# groups side by side, and at every tick its counters are the sums of theirs.
def quiet_run(t: Nat, +a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State, +seal_a: Sealed(a), +seal_b: Sealed(b), +inv: Inv(a, b, s, sa, sb), ua: QuietRun(t, M.tank(P.size(join(a, b))), a, sa), ub: QuietRun(t, M.tank(P.size(join(a, b))), b, sb)) ->
    Inv(a, b, ticks(t, join(a, b), s), ticks(t, a, sa), ticks(t, b, sb)):
  match t:
    case 0n:
      inv
    case 1n+p:
      (u0, ur) = ua
      (v0, vr) = ub
      quiet_run(p, a, b, P.state_after(P.tick(join(a, b), s)), P.state_after(P.tick(a, sa)), P.state_after(P.tick(b, sb)), seal_a, seal_b,
        tick_inv(a, b, s, sa, sb, seal_a, seal_b, inv, calm_inv(a, b, s, sa, sb, seal_a, seal_b, inv, u0, v0)), ur, vr)

def quiet_join(t: Nat, +a: P.Plant, +b: P.Plant, +s: P.State, +sa: P.State, +sb: P.State, +seal_a: Sealed(a), +seal_b: Sealed(b), +inv: Inv(a, b, s, sa, sb), ua: QuietRun(1n+t, M.tank(P.size(join(a, b))), a, sa),
  ub: QuietRun(1n+t, M.tank(P.size(join(a, b))), b, sb)) ->
    Tocked(P.size(a), P.tick(join(a, b), ticks(t, join(a, b), s)), P.tick(a, ticks(t, a, sa)),
      P.tick(b, ticks(t, b, sb))):
  match t:
    case 0n:
      (u0, ur) = ua
      (v0, vr) = ub
      tick_sum(a, b, s, sa, sb, seal_a, seal_b, inv, calm_inv(a, b, s, sa, sb, seal_a, seal_b, inv, u0, v0))
    case 1n+p:
      (u0, ur) = ua
      (v0, vr) = ub
      quiet_join(p, a, b, P.state_after(P.tick(join(a, b), s)), P.state_after(P.tick(a, sa)), P.state_after(P.tick(b, sb)), seal_a, seal_b,
        tick_inv(a, b, s, sa, sb, seal_a, seal_b, inv, calm_inv(a, b, s, sa, sb, seal_a, seal_b, inv, u0, v0)), ur, vr)
