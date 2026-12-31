def take_quiet(+part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool) ->
    {G.take(quietm(part), cell, dir, f, item, tock) == G.take(part, cell, dir, f, item, tock) : Maybe<&2, G.Cell>}:
  match part:
    case None{}:
      {==}
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}}:
      {==}
    case Some{G.Hub{near}}:
      {==}
    case Some{G.Cross{near}}:
      {==}
    case Some{G.Span{phase, powered, to, open, near}}:
      match cell:
        case None{}:
          {==}
        case Some{G.Belt{load, low, nap}}:
          {==}
        case Some{G.Craft{k, held, progress, turn}}:
          {==}
        case Some{G.Held{held, from, gate, age, turns}}:
          {==}
        case Some{G.Lanes{seen, e, n, w, s}}:
          {==}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          {==}
        case Some{G.Flips{e, n, w, s}}:
          {==}
        case Some{G.Lift{timer, last, partners}}:
          {==}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Gate{kind, set, near}}:
      {==}
    case Some{G.Lifter{set, kinds, grain, unit, full}}:
      {==}
    case Some{G.Stack{dock, front, near}}:
      {==}
    case Some{G.Sink{goal}}:
      {==}
    case Some{G.Fixed{}}:
      {==}
# ==
def found_quiet(+item: Maybe<&2, Nat>, +way: B.Way, +k: Nat, -f: Unit -> Maybe<&2, G.Found>, -g: Unit -> Maybe<&2, G.Found>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, G.Found>}) -> {G.found(item, way, k, f) == G.found(item, way, k, g) : Maybe<&2, G.Found>}:
  match item:
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}
    case None{}:
      e

def seek_quiet(+ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer) ->
    {G.seek(ways, k, turn, late, quiets(parts), cells, f, o) == G.seek(ways, k, turn, late, parts, cells, f, o) : Maybe<&2, G.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +now = Bool.not(Bool.xor(Nat.is_le(turn, k), late))
      %due_quiet(now, parts, cells, f, o, way) :
        {G.seek(way <> rest, k, turn, late, quiets(parts), cells, f, o) == G.found(_, way, k, u => G.seek(rest, 1n+k, turn, late, parts, cells, f, o)) : Maybe<&2, G.Found>}
      found_quiet(G.due(now, quiets(parts), cells, f, o, way), way, k, u => G.seek(rest, 1n+k, turn, late, quiets(parts), cells, f, o),
        u => G.seek(rest, 1n+k, turn, late, parts, cells, f, o), seek_quiet(rest, 1n+k, turn, late, parts, cells, f, o))
# ==
def or_try_quiet(+a: Maybe<&2, G.Chosen>, -f: Unit -> Maybe<&2, G.Chosen>, -g: Unit -> Maybe<&2, G.Chosen>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, G.Chosen>}) -> {G.or_try(a, f) == G.or_try(a, g) : Maybe<&2, G.Chosen>}:
  match a:
    case Some{c}:
      {==}
    case None{}:
      e

def seek_item_quiet(+n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: G.Grain) ->
    {G.seek_item(n, i, kinds, ps, quiets(parts), cells, me, g) == G.seek_item(n, i, kinds, ps, parts, cells, me, g) : Maybe<&2, G.Chosen>}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      +j = G.wrapped(i, kinds)
      %try_quiet(ps, parts, cells, me, i, g) : {G.seek_item(1n+m, i, kinds, ps, quiets(parts), cells, me, g) ==
        G.or_try(_, u => G.seek_item(m, j, kinds, ps, parts, cells, me, g)) : Maybe<&2, G.Chosen>}
      or_try_quiet(G.try(ps, quiets(parts), cells, me, i, g), u => G.seek_item(m, j, kinds, ps, quiets(parts), cells, me, g),
        u => G.seek_item(m, j, kinds, ps, parts, cells, me, g), seek_item_quiet(m, j, kinds, ps, parts, cells, me, g))
# ==
def done_quiet(+done: Bool, +k: Nat, +v: G.Work, -f: Nat -> G.Work -> G.Moved, -g: Nat -> G.Work -> G.Moved,
  e: {f(k, v) == g(k, v) : G.Moved}) -> {G.tray_done(done, k, v, f) == G.tray_done(done, k, v, g) : G.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      e

def poured_quiet(+out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, -f: Nat -> G.Work -> G.Moved,
  -g: Nat -> G.Work -> G.Moved, e: @k:Nat -> @v:G.Work -> {f(k, v) == g(k, v) : G.Moved}) ->
    {G.poured(out, last, count, turn, w, f) == G.poured(out, last, count, turn, w, g) : G.Moved}:
  match out:
    case None{}:
      {==}
    case Some{G.Sent{+k, item, +v}}:
      done_quiet(Nat.is_eq(count, 1n), k, v, f, g, e(k, v))

def pour_out_quiet(+fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work) ->
    {G.pour_out(fuel, last, count, turn, quiets(parts), t, i, near, w) == G.pour_out(fuel, last, count, turn, parts, t, i, near, w) : G.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      %unload_quiet(parts, t, i, near, turn, G.tray_offer(last), w) : {G.pour_out(1n+p, last, count, turn, quiets(parts), t, i, near, w) ==
        G.poured(_, last, count, turn, w, k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : G.Moved}
      poured_quiet(G.unload(quiets(parts), t, i, near, turn, G.tray_offer(last), w), last, count, turn, w,
        k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, quiets(parts), t, i, near, v),
        k => v => G.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v),
        +k => +v => pour_out_quiet(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))
# ==
def span_quiet(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>,
  +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work) ->
    {G.span(to, phase, counts(phase, to) && powered, open, near, held, take, turn, buffer, count, had, quiets(parts), t, me, w) ==
      G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, me, w) : G.Moved}:
  match to:
    case None{}:
      hand_out_quiet(held, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          bridge_quiet(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, me, k, d, w)
        case True{}:
          phase_go_quiet(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))),
            Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, held, turn, parts, t, me, k, d, w)
# ==
def first_taken_quiet(+yes: Bool, +i: Nat, -f: Unit -> Maybe<&2, Nat>, -g: Unit -> Maybe<&2, Nat>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, Nat>}) -> {G.first_taken(yes, i, f) == G.first_taken(yes, i, g) : Maybe<&2, Nat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def wanted_one_quiet(+items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) ->
    {G.wanted_one(items, quiets(parts), cells, f, to, dir) == G.wanted_one(items, parts, cells, f, to, dir) : Maybe<&2, Nat>}:
  match items:
    case Nil{}:
      {==}
    case Con{+i, +rest}:
      +c = List.get(&2, G.Cell, cells, to)
      +was = G.wanted_one(i <> rest, quiets(parts), cells, f, to, dir)
      %accepts_quiet(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), c, dir, f, i) :
        {was == G.first_taken(_, i, u => G.wanted_one(rest, parts, cells, f, to, dir)) : Maybe<&2, Nat>}
      %get_quiet(parts, to) : {was == G.first_taken(G.accepts(3n, quiets(parts), cells, Some{to}, _, c, dir, f, i), i,
        u => G.wanted_one(rest, parts, cells, f, to, dir)) : Maybe<&2, Nat>}
      first_taken_quiet(G.accepts(3n, quiets(parts), cells, Some{to}, List.get(&2, G.Part, quiets(parts), to), c, dir, f, i), i,
        u => G.wanted_one(rest, quiets(parts), cells, f, to, dir), u => G.wanted_one(rest, parts, cells, f, to, dir),
        wanted_one_quiet(rest, parts, cells, f, to, dir))
