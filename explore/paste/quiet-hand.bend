def take_quiet(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) ->
    {B.take(quietm(part), cell, dir, f, item, tock) == B.take(part, cell, dir, f, item, tock) : Maybe<&2, B.Cell>}:
  match part:
    case None{}:
      {==}
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      {==}
    case Some{B.Oven{powered, gain, full, near}}:
      {==}
    case Some{B.Hub{near}}:
      {==}
    case Some{B.Cross{near}}:
      {==}
    case Some{B.Span{phase, powered, to, open, near}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{load, low, nap}}:
          {==}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          {==}
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          {==}
        case Some{B.Lanes{seen, e, n, w, s}}:
          {==}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          {==}
        case Some{B.Flips{e, n, w, s}}:
          {==}
        case Some{B.Lift{timer, last, partners}}:
          {==}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Gate{kind, set, near}}:
      {==}
    case Some{B.Lifter{set, unit, full}}:
      {==}
    case Some{B.Stack{dock, front, near}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}
# ==
def found_quiet(+item: Maybe<&2, M.Item>, +way: B.Way, +k: Nat, -f: Unit -> Maybe<&2, B.Found>, -g: Unit -> Maybe<&2, B.Found>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, B.Found>}) -> {B.found(item, way, k, f) == B.found(item, way, k, g) : Maybe<&2, B.Found>}:
  match item:
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}
    case None{}:
      e

def seek_quiet(+ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    {B.seek(ways, k, turn, late, quiets(parts), cells, f, o) == B.seek(ways, k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +now = Bool.not(Bool.xor(Nat.is_le(turn, k), late))
      %due_quiet(now, parts, cells, f, o, way) :
        {B.seek(way <> rest, k, turn, late, quiets(parts), cells, f, o) == B.found(_, way, k, u => B.seek(rest, 1n+k, turn, late, parts, cells, f, o)) : Maybe<&2, B.Found>}
      found_quiet(B.due(now, quiets(parts), cells, f, o, way), way, k, u => B.seek(rest, 1n+k, turn, late, quiets(parts), cells, f, o),
        u => B.seek(rest, 1n+k, turn, late, parts, cells, f, o), seek_quiet(rest, 1n+k, turn, late, parts, cells, f, o))
# ==
def or_try_quiet(+a: Maybe<&2, B.Chosen>, -f: Unit -> Maybe<&2, B.Chosen>, -g: Unit -> Maybe<&2, B.Chosen>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, B.Chosen>}) -> {B.or_try(a, f) == B.or_try(a, g) : Maybe<&2, B.Chosen>}:
  match a:
    case Some{c}:
      {==}
    case None{}:
      e

def choose_quiet(+set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {B.choose(set, last, ps, quiets(parts), cells, me) == B.choose(set, last, ps, parts, cells, me) : Maybe<&2, B.Chosen>}:
  match set:
    case Some{+item}:
      try_quiet(ps, parts, cells, me, item)
    case None{}:
      +qs = quiets(parts)
      +a = B.after_item(last)
      +b = B.after_item(a)
      %try_quiet(ps, parts, cells, me, a) : {B.choose(None{}, last, ps, qs, cells, me) == B.or_try(_, u =>
        B.or_try(B.try(ps, parts, cells, me, b), v => B.try(ps, parts, cells, me, last))) : Maybe<&2, B.Chosen>}
      or_try_quiet(B.try(ps, qs, cells, me, a), u => B.or_try(B.try(ps, qs, cells, me, b), v => B.try(ps, qs, cells, me, last)),
        u => B.or_try(B.try(ps, parts, cells, me, b), v => B.try(ps, parts, cells, me, last)),
        (%try_quiet(ps, parts, cells, me, b) : {B.or_try(B.try(ps, qs, cells, me, b), v => B.try(ps, qs, cells, me, last)) ==
            B.or_try(_, v => B.try(ps, parts, cells, me, last)) : Maybe<&2, B.Chosen>}
         or_try_quiet(B.try(ps, qs, cells, me, b), v => B.try(ps, qs, cells, me, last), v => B.try(ps, parts, cells, me, last),
           try_quiet(ps, parts, cells, me, last))))
# ==
def done_quiet(+done: Bool, +k: Nat, +v: B.Work, -f: Nat -> B.Work -> B.Moved, -g: Nat -> B.Work -> B.Moved,
  e: {f(k, v) == g(k, v) : B.Moved}) -> {B.tray_done(done, k, v, f) == B.tray_done(done, k, v, g) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      e

def poured_quiet(+out: Maybe<&2, B.Sent>, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, -f: Nat -> B.Work -> B.Moved,
  -g: Nat -> B.Work -> B.Moved, e: @k:Nat -> @v:B.Work -> {f(k, v) == g(k, v) : B.Moved}) ->
    {B.poured(out, last, count, turn, w, f) == B.poured(out, last, count, turn, w, g) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      done_quiet(Nat.is_eq(count, 1n), k, v, f, g, e(k, v))

def pour_out_quiet(+fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.pour_out(fuel, last, count, turn, quiets(parts), t, i, near, w) == B.pour_out(fuel, last, count, turn, parts, t, i, near, w) : B.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      %unload_quiet(parts, t, i, near, turn, B.tray_offer(last), w) : {B.pour_out(1n+p, last, count, turn, quiets(parts), t, i, near, w) ==
        B.poured(_, last, count, turn, w, k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : B.Moved}
      poured_quiet(B.unload(quiets(parts), t, i, near, turn, B.tray_offer(last), w), last, count, turn, w,
        k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, quiets(parts), t, i, near, v),
        k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v),
        +k => +v => pour_out_quiet(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))
# ==
def span_quiet(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat,
  +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) ->
    {B.span(to, phase, Bool.and(leads(to), powered), open, near, sand, coal, silicon, take, turn, buffer, count, had, quiets(parts), t, me, w) ==
      B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w) : B.Moved}:
  match to:
    case None{}:
      hand_out_quiet(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          bridge_quiet(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w)
        case True{}:
          phase_go_quiet(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))),
            Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, sand, coal, silicon, turn, parts, t, me, k, d, w)
