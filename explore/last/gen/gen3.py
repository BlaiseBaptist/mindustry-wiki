exec(open('gen2.py').read().split("S='''")[0])
CELLS={'Belt':3,'Smelt':5,'Held':7,'Lanes':5,'Stock':8,'Flips':4,'Lift':3,'Tray':6,'Still':0}
def pat(n,v='z',plus=True): return 'B.%s{%s}'%(n,', '.join(('+' if plus else '')+'%s%d'%(v,i) for i in range(CELLS[n])))
def others(skip,goal,h):
    r='    case None{}:\n      H.no_yes(%s, %s)\n'%(goal.replace('CELL','None{}'),h)
    for n in CELLS:
        if n!=skip: r+='    case Some{%s}:\n      H.no_yes(%s, %s)\n'%(pat(n),goal.replace('CELL','Some{%s}'%pat(n,'z',False)),h)
    return r
# pack for the belt only
D2='''+parts: +List<B.Part>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot,
  +eo: {List.get(&2, B.Part, parts, o) == Some{TRK} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}'''
U2='parts, o, v, speed, armored, rot, eo, ev'
LEAD='W.Lead{k, speed}'
S='''
# ---- Bad stays bad through a pass ----

def next_ne(i: Nat) -> {Nat.is_eq(i, 1n+i) == False{} : Bool}:
  match i:
    case 0n:
      {==}
    case 1n+p:
      next_ne(p)

def visit_broken(+cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: M.Yes(W.broken(w))) -> M.Yes(W.broken(B.visit(cell, part, parts, t, i, w))):
  W.visit_seen(cell, part, parts, t, i, w, W.Broken{}, W.Room{}, 1n+i, next_ne(i), h)

def run_broken(fuel: Nat, w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +h: M.Yes(W.broken(w))) -> M.Yes(W.broken(B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 0n B.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      {==}
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      run_broken(f, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1), parts, t,
        visit_broken(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, h))

# Another block's turn is over: j is still in the order.
def popped(now: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +y: W.Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(W.placed(now, y, j, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}))) -> M.Yes(W.placed(now, y, j, B.Work{cells, done, rest, sold, wrong, lost})):
  (%ne : M.Yes(W.eye(y, List.get(&2, B.Cell, cells, j)) && ((_ || B.has_nat(rest, j)) || (Bool.not(now) && (B.asleep(List.get(&2, B.Cell, cells, j)) || B.has_nat(done, j)))))
    h)

# The lead item at the belt's own turn.
def own_turn(+k: Nat, D2, +t: B.Tick, +w: B.Work, +h: M.Yes(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, B.cells_of(w), o)))) ->
    M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), o), List.get(&2, B.Part, parts, o), parts, t, o, w))):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{TRK}, eo) :
    M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), o), _, parts, t, o, w)))
  lead_visit(List.get(&2, B.Cell, B.cells_of(w), o), k, speed, parts, t, o, v, armored, rot, w, {==}, ev, h)

def turn_at(+i: Nat, +k: Nat, D2, +t: B.Tick, +w: B.Work, +same: M.Yes(Nat.is_eq(i, o)), +h: M.Yes(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, B.cells_of(w), o)))) ->
    M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w))):
  %Equal.sym(Nat, i, o, M.nat_sound(i, o, same)) : M.Yes(next(k, speed, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), _), List.get(&2, B.Part, parts, _), parts, t, _, w)))
  own_turn(k, U2, t, w, h)

def bad_visit(same: Bool, +k: Nat, D2, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +e: {Nat.is_eq(i, o) == same : Bool},
  +h: M.Yes(W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}))) ->
    M.Yes(bad(k, speed, o, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match same:
    case True{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      next_bad(k, speed, o, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1),
        turn_at(i, k, U2, t, w1, e, W.placed_eye(B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, False{}, W.Lead{k, speed}, o, h)))
    case False{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +u = B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1)
      W.or_right(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u),
        W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, W.Place{False{}}, W.Lead{k, speed}, o, e, popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Lead{k, speed}, o, e, h)))

def run_bad(fuel: Nat, w: B.Work, +k: Nat, D2, +t: B.Tick, +h: M.Yes(bad(k, speed, o, w))) -> M.Yes(bad(k, speed, o, B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 0n B.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      {==}
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w0 = {B.Work{cells, done, Con{i, rest}, sold, wrong, lost} : B.Work}
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +u = B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1)
      run_bad(f, u, k, U2, t, W.or_else(W.broken(w0), W.placed(False{}, W.Lead{k, speed}, o, w0), M.Yes(bad(k, speed, o, u)), h,
        a => W.or_left(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u), visit_broken(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, a)),
        +b => bad_visit(Nat.is_eq(i, o), k, U2, t, cells, done, i, rest, sold, wrong, lost, {==}, b)))

def run_next(k: Nat, +fuel: Nat, +w: B.Work, D2, +t: B.Tick, +h: M.Yes(next(k, speed, o, w))) -> M.Yes(next(k, speed, o, B.run(fuel, parts, t, w))):
  match k:
    case 0n:
      run_broken(fuel, w, parts, t, h)
    case 1n++j:
      run_bad(fuel, w, j, U2, t, h)

# The belt is still to be updated in this tick: at the end of it the item is one update further.
def run_hit(fuel: Nat, w: B.Work, +k: Nat, D2, +t: B.Tick, +h: M.Yes(W.placed(True{}, W.Lead{k, speed}, o, w))) -> M.Yes(next(k, speed, o, B.run(fuel, parts, t, w))):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      H.no_yes(M.Yes(next(k, speed, o, B.Work{cells, done, Nil{}, sold, wrong, lost})), M.right(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, cells, o)), False{}, h))
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      next_broken(k, speed, o, B.Work{cells, done, Con{i, rest}, sold, wrong, True{}}, {==})
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      H.no_yes(M.Yes(next(k, speed, o, B.Work{cells, done, Nil{}, sold, wrong, lost})), M.right(W.eye(W.Lead{k, speed}, List.get(&2, B.Cell, cells, o)), False{}, h))
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      hit_step(Nat.is_eq(i, o), f, k, U2, t, cells, done, i, rest, sold, wrong, lost, {==}, h,
        u => +g => run_hit(f, u, k, U2, t, g))

def hit_step(same: Bool, +f: Nat, +k: Nat, D2, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +e: {Nat.is_eq(i, o) == same : Bool},
  +h: M.Yes(W.placed(True{}, W.Lead{k, speed}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost})),
  more: @u:B.Work -> M.Yes(W.placed(True{}, W.Lead{k, speed}, o, u)) -> M.Yes(next(k, speed, o, B.run(f, parts, t, u)))) ->
    M.Yes(next(k, speed, o, B.run(f, parts, t, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})))):
  match same:
    case True{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      run_next(k, f, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1), U2, t,
        turn_at(i, k, U2, t, w1, e, W.placed_eye(B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, True{}, W.Lead{k, speed}, o, h)))
    case False{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      more(B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1),
        W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, W.Place{True{}}, W.Lead{k, speed}, o, e, popped(True{}, cells, done, i, rest, sold, wrong, lost, W.Lead{k, speed}, o, e, h)))

# ---- Feeding ----

def Filled_seen(f: B.Fill, +now: W.Mode, +y: W.Eye, +j: Nat) -> Data:
  match f:
    case B.Fill{level, count, +w}:
      M.Yes(W.seen(now, y, j, w))

def fed_seen(got: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +now: W.Mode, +y: W.Eye, +j: Nat, +h: M.Yes(W.seen(now, y, j, w)), g: W.Maybe_seen(got, now, y, j)) -> Filled_seen(B.fed(got, level, unit, count, w), now, y, j):
  match got:
    case None{}:
      h
    case Some{+v}:
      g

def fill_seen(n: Nat, f: B.Fill, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +now: W.Mode, +y: W.Eye, +j: Nat, +h: Filled_seen(f, now, y, j)) ->
    Filled_seen(B.fill.go(n, parts, t, entry, dir, back, unit, item, f), now, y, j):
  match n:
    case 0n:
      h
    case 1n++p:
      match f:
        case B.Fill{+level, +count, +w}:
          +got = B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w)
          fill_seen(p, B.fed(got, level, unit, count, w), parts, t, entry, dir, back, unit, item, now, y, j,
            fed_seen(got, level, unit, count, w, now, y, j, h, W.ripe_seen(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, now, y, j, h)))

def capped_seen(f: B.Fill, +unit: Nat, +now: W.Mode, +y: W.Eye, +j: Nat, h: Filled_seen(f, now, y, j)) -> Filled_seen(B.capped(unit, f), now, y, j):
  match f:
    case B.Fill{level, count, w}:
      h

def absorb_seen(f: B.Fill, acc: B.Pour, item: M.Item, +now: W.Mode, +y: W.Eye, +j: Nat, h: Filled_seen(f, now, y, j)) -> M.Yes(W.seen(now, y, j, B.work_of(B.absorb(f, acc, item)))):
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_seen(fs: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +now: W.Mode, +y: W.Eye, +j: Nat, +h: M.Yes(W.seen(now, y, j, B.work_of(acc)))) ->
    M.Yes(W.seen(now, y, j, B.work_of(B.pour(fs, parts, t, levels, acc)))):
  match fs:
    case Nil{}:
      h
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +rest}:
      +f = {B.Feed{entry, dir, back, item, rate} : B.Feed}
      +w = B.work_of(acc)
      +begin = {B.Fill{Nat.add(Rate.num(rate), P.head0(levels)), 0n, w} : B.Fill}
      pour_seen(rest, parts, t, P.tail0(levels), B.absorb(B.fill(f, parts, t, P.head0(levels), w), acc, item), now, y, j,
        absorb_seen(B.fill(f, parts, t, P.head0(levels), w), acc, item, now, y, j,
          capped_seen(B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, begin), Rate.den(rate), now, y, j,
            fill_seen(6n, begin, parts, t, entry, dir, back, Rate.den(rate), item, now, y, j, h))))

# ---- A bad machine faults ----

FAULTS
def badly(+k: Nat, +speed: U32, +o: Nat, x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault || W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}})

def nextly(k: Nat, +speed: U32, +o: Nat, +x: B.Live) -> Bool:
  match k:
    case 0n:
      faulted(x)
    case 1n++j:
      badly(j, speed, o, x)

def fault_badly(+k: Nat, +speed: U32, +o: Nat, x: B.Live, +h: M.Yes(faulted(x))) -> M.Yes(badly(k, speed, o, x)):
  match x:
    case B.Live{m, B.State{+cells, +order, levels, clock, warm, +fault}}:
      W.or_left(fault, W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}}), h)

def fault_nextly(k: Nat, +speed: U32, +o: Nat, +x: B.Live, +h: M.Yes(faulted(x))) -> M.Yes(nextly(k, speed, o, x)):
  match k:
    case 0n:
      h
    case 1n++j:
      fault_badly(j, speed, o, x, h)

def nextly_badly(k: Nat, +speed: U32, +o: Nat, x: B.Live, +h: M.Yes(nextly(k, speed, o, x))) -> M.Yes(badly(k, speed, o, x)):
  match k x:
    case 0n +x:
      fault_badly(0n, speed, o, x, h)
    case 1n++j B.Live{m, B.State{+cells, +order, levels, clock, warm, +fault}}:
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      W.or_else(fault, W.placed(False{}, W.Lead{j, speed}, o, w), M.Yes(fault || W.placed(False{}, W.Lead{1n+j, speed}, o, w)), h,
        a => W.or_left(fault, W.placed(False{}, W.Lead{1n+j, speed}, o, w), a),
        b => W.or_right(fault, W.placed(False{}, W.Lead{1n+j, speed}, o, w), later_seen(w, False{}, j, speed, o, b)))

# At the end of a tick the order is what was done with and what is left.
def reorder(+cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +y: W.Eye, +j: Nat, +h: M.Yes(W.placed(False{}, y, j, B.Work{cells, done, todo, sold, wrong, lost}))) ->
    M.Yes(W.placed(False{}, y, j, B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, todo), 0n, False{}, False{}})):
  +c = List.get(&2, B.Cell, cells, j)
  +new = B.has_nat(List.reverse.go(&2, Nat, done, todo), j)
  M.joined(W.eye(y, c), new || (B.asleep(c) || False{}), M.left(W.eye(y, c), W.lined(False{}, j, c, done, todo), h),
    W.or_else(B.has_nat(todo, j), B.asleep(c) || B.has_nat(done, j), M.Yes(new || (B.asleep(c) || False{})), M.right(W.eye(y, c), W.lined(False{}, j, c, done, todo), h),
      a => W.or_left(new, B.asleep(c) || False{}, W.has_rev(done, todo, j, W.or_right(B.has_nat(done, j), B.has_nat(todo, j), a))),
      b => W.or_else(B.asleep(c), B.has_nat(done, j), M.Yes(new || (B.asleep(c) || False{})), b,
        s => W.or_right(new, B.asleep(c) || False{}, W.or_left(B.asleep(c), False{}, s)),
        d => W.or_left(new, B.asleep(c) || False{}, W.has_rev(done, todo, j, W.or_left(B.has_nat(done, j), B.has_nat(todo, j), d))))))

def close_bad(p: B.Pour, +k: Nat, +speed: U32, +o: Nat, +clock: Nat, +fault: Bool, +m: B.Plant, +h: M.Yes(bad(k, speed, o, B.work_of(p)))) -> M.Yes(badly(k, speed, o, B.after(m, B.close(p, clock, fault)))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      +f2 = {fault || (lost || wrong) : Bool}
      +w2 = {B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, todo), 0n, False{}, False{}} : B.Work}
      W.or_else(lost || wrong, W.placed(False{}, W.Lead{k, speed}, o, B.Work{cells, done, todo, sold, wrong, lost}), M.Yes(f2 || W.placed(False{}, W.Lead{k, speed}, o, w2)), h,
        a => W.or_left(f2, W.placed(False{}, W.Lead{k, speed}, o, w2), W.or_right(fault, lost || wrong, a)),
        +b => W.or_right(f2, W.placed(False{}, W.Lead{k, speed}, o, w2), reorder(cells, done, todo, sold, wrong, lost, W.Lead{k, speed}, o, b)))

def close_broken(p: B.Pour, +clock: Nat, +fault: Bool, +m: B.Plant, +h: M.Yes(W.broken(B.work_of(p)))) -> M.Yes(faulted(B.after(m, B.close(p, clock, fault)))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      W.or_right(fault, lost || wrong, h)

def close_next(k: Nat, +p: B.Pour, +speed: U32, +o: Nat, +clock: Nat, +fault: Bool, +m: B.Plant, +h: M.Yes(next(k, speed, o, B.work_of(p)))) -> M.Yes(nextly(k, speed, o, B.after(m, B.close(p, clock, fault)))):
  match k:
    case 0n:
      close_broken(p, clock, fault, m, h)
    case 1n++j:
      close_bad(p, j, speed, o, clock, fault, m, h)

def ran_hit(p: B.Pour, +k: Nat, D2, +t: B.Tick, +h: M.Yes(W.placed(True{}, W.Lead{k, speed}, o, B.work_of(p)))) -> M.Yes(next(k, speed, o, B.work_of(B.ran(parts, t, p)))):
  match p:
    case B.Pour{levels, coal, sand, +w}:
      run_hit(Nat.mul(4n, List.length(&2, B.Part, parts)), w, k, U2, t, h)

# A belt with an item at its head is awake.
def awake(c: Maybe<&2, B.Cell>, +k: Nat, +speed: U32, +in: Bool, +h: M.Yes(W.eye(W.Lead{k, speed}, c)), +l: M.Yes(in || (B.asleep(c) || False{}))) -> M.Yes(in || False{}):
  match c:
    case Some{B.Belt{+load, +low, +nap}}:
      W.or_else(in, B.asleep(Some{B.Belt{load, low, nap}}) || False{}, M.Yes(in || False{}), l,
        a => W.or_left(in, False{}, a),
        +b => Empty.absurd(M.Yes(in || False{}), zero_awake(nap, load, low, M.left(Nat.is_eq(nap, 0n), W.heads(load, k, speed), h), b)))
AWAKE
def zero_awake(nap: Nat, +load: M.Load, +low: U32, +z: M.Yes(Nat.is_eq(nap, 0n)), +b: M.Yes(B.asleep(Some{B.Belt{load, low, nap}}) || False{})) -> Empty:
  match nap:
    case 0n:
      M.clash(b)
    case 1n+p:
      M.clash(z)

def lead_step(+k: Nat, D2, +feeds: +List<B.Feed>, s: B.State, +h: M.Yes(badly(k, speed, o, B.Live{B.Plant{parts, feeds}, s}))) -> M.Yes(nextly(k, speed, o, B.step(B.Live{B.Plant{parts, feeds}, s}))):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +x = {B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}} : B.Live}
      +w0 = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p0 = {B.Pour{Nil{}, 0n, 0n, w0} : B.Pour}
      +p1 = B.pour(feeds, parts, t, levels, p0)
      +c = List.get(&2, B.Cell, cells, o)
      W.or_else(fault, W.placed(False{}, W.Lead{k, speed}, o, w0), M.Yes(nextly(k, speed, o, B.step(x))), h,
        +a => fault_nextly(k, speed, o, B.step(x), still_faulted(x, a)),
        +b => close_next(k, B.ran(parts, t, p1), speed, o, now, fault, B.Plant{parts, feeds}, ran_hit(p1, k, U2, t,
          pour_seen(feeds, parts, t, levels, p0, W.Place{True{}}, W.Lead{k, speed}, o,
            M.joined(W.eye(W.Lead{k, speed}, c), B.has_nat(order, o) || False{}, M.left(W.eye(W.Lead{k, speed}, c), W.lined(False{}, o, c, Nil{}, order), b),
              awake(c, k, speed, B.has_nat(order, o), M.left(W.eye(W.Lead{k, speed}, c), W.lined(False{}, o, c, Nil{}, order), b), M.right(W.eye(W.Lead{k, speed}, c), W.lined(False{}, o, c, Nil{}, order), b)))))))

# From a bad machine on, a fault comes in 1 + k ticks at the latest, and stays.
def after_with(r: B.After, +m: B.Plant, +n: Nat, +k: Nat, +speed: U32, +o: Nat, +h: M.Yes(badly(k, speed, o, B.after(m, r))), ih: @s:B.State -> M.Yes(badly(k, speed, o, B.Live{m, s})) -> M.Yes(faulted(C.run(~B.Live, ~B.step, n, B.Live{m, s})))) ->
    M.Yes(faulted(C.run(~B.Live, ~B.step, n, B.after(m, r)))):
  match r:
    case B.After{+s, rep}:
      ih(s, h)

def soon_faults(k: Nat, D2, +feeds: +List<B.Feed>) -> @s:B.State -> M.Yes(badly(k, speed, o, B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(faulted(C.run(~B.Live, ~B.step, 1n+k, B.Live{B.Plant{parts, feeds}, s}))):
  match k:
    case 0n:
      s => +h => lead_step(0n, U2, feeds, s, h)
    case 1n++j:
      +s => +h => after_with(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, 1n+j, j, speed, o, lead_step(1n+j, U2, feeds, s, h), soon_faults(j, U2, feeds))

def bad_faults(n: Nat, +k: Nat, D2, +feeds: +List<B.Feed>) -> @s:B.State -> M.Yes(badly(k, speed, o, B.Live{B.Plant{parts, feeds}, s})) -> M.Yes(faulted(C.run(~B.Live, ~B.step, Nat.add(n, 1n+k), B.Live{B.Plant{parts, feeds}, s}))):
  match n:
    case 0n:
      soon_faults(k, U2, feeds)
    case 1n++p:
      +s => +h => after_with(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, Nat.add(p, 1n+k), k, speed, o,
        nextly_badly(k, speed, o, B.step(B.Live{B.Plant{parts, feeds}, s}), lead_step(k, U2, feeds, s, h)), bad_faults(p, k, U2, feeds))
'''
S=S.replace('AWAKE\n',others('Belt','M.Yes(in || False{})','h')+'\n')
old=open('/opt/old/strips/model/Strips.bend').read()
a=old.index('def faulted('); b=old.index('def none_sold(')
S=S.replace('FAULTS\n',old[a:b])
# own_turn etc need D2 in the middle of a line
S=S.replace('D2',D2).replace('U2',U2).replace('TRK',TRK)
open('last3.bend','w').write(S)
