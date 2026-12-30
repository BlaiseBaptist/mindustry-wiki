def same_same_item(a: M.Item, b: M.Item) -> {Nat.is_eq(e_Item(a), e_Item(b)) == M.same_item(a, b) : Bool}:
  match a b:
    case M.Sand{} M.Sand{}:
      {==}
    case M.Sand{} M.Coal{}:
      {==}
    case M.Sand{} M.Silicon{}:
      {==}
    case M.Coal{} M.Sand{}:
      {==}
    case M.Coal{} M.Coal{}:
      {==}
    case M.Coal{} M.Silicon{}:
      {==}
    case M.Silicon{} M.Sand{}:
      {==}
    case M.Silicon{} M.Coal{}:
      {==}
    case M.Silicon{} M.Silicon{}:
      {==}

def same_push(load: M.Load, item: M.Item, y: U32) -> {G.push(e_Load(load), e_Item(item), y) == eM_Load(M.push(load, item, y)) : Maybe<&2, G.Load>}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{a, p}:
      {==}
    case M.Two{a, p, b, q}:
      {==}
    case M.Three{a, p, b, q, c, r}:
      {==}

def found_at(x: Maybe<&2, M.Item>, way: B.Way, +k: Nat, +a: Maybe<&2, B.Found>, +c: Maybe<&2, G.Found>, +e: {c == eM_Found(a) : Maybe<&2, G.Found>}) ->
    {G.found(eM_Item(x), way, k, u => c) == eM_Found(B.found(x, way, k, u => a)) : Maybe<&2, G.Found>}:
  match x way:
    case None{} way:
      e
    case Some{i} B.Way{to, dir}:
      {==}

def same_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    {G.seek(ways, k, turn, late, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) == eM_Found(B.seek(ways, k, turn, late, parts, cells, f, o)) : Maybe<&2, G.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      +more = {G.seek(rest, 1n+k, turn, late, eL_Part(parts), eL_Cell(cells), f, e_Offer(o)) : Maybe<&2, G.Found>}
      +old = {B.seek(rest, 1n+k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}
      %Equal.sym(Maybe<&2, Nat>, G.due(b, eL_Part(parts), eL_Cell(cells), f, e_Offer(o), way), eM_Item(B.due(b, parts, cells, f, o, way)), same_due(b, parts, cells, f, o, way)) :
        {G.found(_, way, k, u => more) == eM_Found(B.found(B.due(b, parts, cells, f, o, way), way, k, u => old)) : Maybe<&2, G.Found>}
      found_at(B.due(b, parts, cells, f, o, way), way, k, old, more, same_seek(rest, 1n+k, turn, late, parts, cells, f, o))

def chosen3(a: Maybe<&2, B.Chosen>, b: Maybe<&2, B.Chosen>, c: Maybe<&2, B.Chosen>) ->
    {G.or_try(eM_Chosen(a), u => G.or_try(eM_Chosen(b), v => G.or_try(eM_Chosen(c), w => None{}))) == eM_Chosen(B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, G.Chosen>}:
  match a b c:
    case Some{x} b c:
      {==}
    case None{} Some{x} c:
      {==}
    case None{} None{} Some{x}:
      {==}
    case None{} None{} None{}:
      {==}

def try3(+x: M.Item, +y: M.Item, +z: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {G.or_try(G.try(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(x), G.Grain{30n, 10n, 3n}), u =>
      G.or_try(G.try(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(y), G.Grain{30n, 10n, 3n}), v =>
        G.or_try(G.try(ps, eL_Part(parts), eL_Cell(cells), me, e_Item(z), G.Grain{30n, 10n, 3n}), w => None{}))) ==
      eM_Chosen(B.or_try(B.try(ps, parts, cells, me, x), u => B.or_try(B.try(ps, parts, cells, me, y), v => B.try(ps, parts, cells, me, z)))) : Maybe<&2, G.Chosen>}:
  +ts = {eL_Part(parts) : +List<G.Part>}
  +cs = {eL_Cell(cells) : +List<G.Cell>}
  +g = {G.Grain{30n, 10n, 3n} : G.Grain}
  +a = {B.try(ps, parts, cells, me, x) : Maybe<&2, B.Chosen>}
  +b = {B.try(ps, parts, cells, me, y) : Maybe<&2, B.Chosen>}
  +c = {B.try(ps, parts, cells, me, z) : Maybe<&2, B.Chosen>}
  +nb = {G.try(ps, ts, cs, me, e_Item(y), g) : Maybe<&2, G.Chosen>}
  +nc = {G.try(ps, ts, cs, me, e_Item(z), g) : Maybe<&2, G.Chosen>}
  +end = {eM_Chosen(B.or_try(a, u => B.or_try(b, v => c))) : Maybe<&2, G.Chosen>}
  %Equal.sym(Maybe<&2, G.Chosen>, G.try(ps, ts, cs, me, e_Item(x), g), eM_Chosen(a), same_try(ps, parts, cells, me, x)) :
    {G.or_try(_, u => G.or_try(nb, v => G.or_try(nc, w => None{}))) == end : Maybe<&2, G.Chosen>}
  %Equal.sym(Maybe<&2, G.Chosen>, nb, eM_Chosen(b), same_try(ps, parts, cells, me, y)) :
    {G.or_try(eM_Chosen(a), u => G.or_try(_, v => G.or_try(nc, w => None{}))) == end : Maybe<&2, G.Chosen>}
  %Equal.sym(Maybe<&2, G.Chosen>, nc, eM_Chosen(c), same_try(ps, parts, cells, me, z)) :
    {G.or_try(eM_Chosen(a), u => G.or_try(eM_Chosen(b), v => G.or_try(_, w => None{}))) == end : Maybe<&2, G.Chosen>}
  chosen3(a, b, c)

def same_choose(set: Maybe<&2, M.Item>, last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {G.choose(eM_Item(set), e_Item(last), 3n, ps, eL_Part(parts), eL_Cell(cells), me, G.Grain{30n, 10n, 3n}) == eM_Chosen(B.choose(set, last, ps, parts, cells, me)) : Maybe<&2, G.Chosen>}:
  match set last:
    case Some{+i} last:
      same_try(ps, parts, cells, me, i)
    case None{} M.Sand{}:
      try3(M.Coal{}, M.Silicon{}, M.Sand{}, ps, parts, cells, me)
    case None{} M.Coal{}:
      try3(M.Silicon{}, M.Sand{}, M.Coal{}, ps, parts, cells, me)
    case None{} M.Silicon{}:
      try3(M.Sand{}, M.Coal{}, M.Silicon{}, ps, parts, cells, me)

def ins_ext(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, +a: +List<B.Stat>, +b: +List<B.Stat>, +h: {a == b : +List<B.Stat>}) ->
    {B.ins(yes, x, e, rest, u => a) == B.ins(yes, x, e, rest, u => b) : +List<B.Stat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Equal.cong(+List<B.Stat>, +List<B.Stat>, z => e <> z, a, b, h)

def same_insert(+x: B.Stat, sorted: +List<B.Stat>) -> {G.insert(30n, x, sorted) == B.insert(x, sorted) : +List<B.Stat>}:
  match sorted:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      +a = {G.insert(30n, x, rest) : +List<B.Stat>}
      +b = {B.insert(x, rest) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(30n, x, e), B.before(x, e), same_before(x, e)) :
        {B.ins(_, x, e, rest, u => a) == B.ins(B.before(x, e), x, e, rest, u => b) : +List<B.Stat>}
      ins_ext(B.before(x, e), x, e, rest, a, b, same_insert(x, rest))

def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work,
  h: {G.pour_out(p, eM_Item(last), c, k, eL_Part(parts), t, i, near, e_Work(v)) == e_Moved(B.pour_out(p, last, c, k, parts, t, i, near, v)) : G.Moved}) ->
    {G.tray_done(done, k, e_Work(v), n => w => G.pour_out(p, eM_Item(last), c, n, eL_Part(parts), t, i, near, w)) ==
      e_Moved(B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w))) : G.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def poured_at(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), k, eL_Part(parts), t, i, near, e_Work(v)) == e_Moved(B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)) : G.Moved}) ->
    {G.poured(eM_Sent(out), eM_Item(last), count, turn, e_Work(w), n => x => G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) ==
      e_Moved(B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : G.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_done_at(Nat.is_eq(count, 1n), p, last, Nat.sub(count, 1n), parts, t, i, near, k, v, h(k, v))

def same_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {G.pour_out(fuel, eM_Item(last), count, turn, eL_Part(parts), t, i, near, e_Work(w)) == e_Moved(B.pour_out(fuel, last, count, turn, parts, t, i, near, w)) : G.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      +old = {B.unload(parts, t, i, near, turn, B.tray_offer(last), w) : Maybe<&2, B.Sent>}
      +ts = {eL_Part(parts) : +List<G.Part>}
      +end = {e_Moved(B.poured(old, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x))) : G.Moved}
      %Equal.sym(G.Offer, G.tray_offer(eM_Item(last)), e_Offer(B.tray_offer(last)), same_tray_offer(last)) :
        {G.poured(G.unload(ts, t, i, near, turn, _, e_Work(w)), eM_Item(last), count, turn, e_Work(w), n => x => G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), n, ts, t, i, near, x)) == end : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(ts, t, i, near, turn, e_Offer(B.tray_offer(last)), e_Work(w)), eM_Sent(old), same_unload(parts, t, i, near, turn, B.tray_offer(last), w)) :
        {G.poured(_, eM_Item(last), count, turn, e_Work(w), n => x => G.pour_out(p, eM_Item(last), Nat.sub(count, 1n), n, ts, t, i, near, x)) == end : G.Moved}
      poured_at(old, p, last, count, turn, w, parts, t, i, near, +k => +v => same_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

def hit_at(yes: Bool, +k: Nat, +t: B.Tile, +a: Maybe<&2, B.Spot>, +c: Maybe<&2, G.Spot>, +e: {c == eM_Spot(a) : Maybe<&2, G.Spot>}) ->
    {G.hit(yes, k, e_Tile(t), u => c) == eM_Spot(B.hit(yes, k, t, u => a)) : Maybe<&2, G.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def same_find(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {G.find(eL_Tile(ts), k, x, y) == eM_Spot(B.find(ts, k, x, y)) : Maybe<&2, G.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +c = {G.find(eL_Tile(rest), 1n+k, x, y) : Maybe<&2, G.Spot>}
      +a = {B.find(rest, 1n+k, x, y) : Maybe<&2, B.Spot>}
      %Equal.sym(Bool, G.covers(e_Tile(t), x, y), B.covers(t, x, y), same_covers(t, x, y)) :
        {G.hit(_, k, e_Tile(t), u => c) == eM_Spot(B.hit(B.covers(t, x, y), k, t, u => a)) : Maybe<&2, G.Spot>}
      hit_at(B.covers(t, x, y), k, t, a, c, same_find(rest, 1n+k, x, y))

# ---- What a neighbour takes ----

def takes_same(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +i: M.Item) ->
    {G.accepts(3n, eL_Part(parts), eL_Cell(cells), Some{to}, List.get(&2, G.Part, eL_Part(parts), to), List.get(&2, G.Cell, eL_Cell(cells), to), dir, f, e_Item(i)) ==
      B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i) : Bool}:
  +ts = {eL_Part(parts) : +List<G.Part>}
  +cs = {eL_Cell(cells) : +List<G.Cell>}
  +end = {B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i) : Bool}
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, ts, to), eM_Part(List.get(&2, B.Part, parts, to)), get_Part(parts, to)) :
    {G.accepts(3n, ts, cs, Some{to}, _, List.get(&2, G.Cell, cs, to), dir, f, e_Item(i)) == end : Bool}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cs, to), eM_Cell(List.get(&2, B.Cell, cells, to)), get_Cell(cells, to)) :
    {G.accepts(3n, ts, cs, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), _, dir, f, e_Item(i)) == end : Bool}
  same_accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i)

def or_item(yes: Bool, i: M.Item, old: Maybe<&2, M.Item>) -> Maybe<&2, M.Item>:
  match yes:
    case True{}:
      Some{i}
    case False{}:
      old

def first3_is(x: Bool, y: Bool, z: Bool) -> {or_item(x, M.Sand{}, or_item(y, M.Coal{}, or_item(z, M.Silicon{}, None{}))) == B.first3(x, y, z) : Maybe<&2, M.Item>}:
  match x y z:
    case True{} y z:
      {==}
    case False{} True{} z:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def first_at(ok: Bool, +i: M.Item, +c: Maybe<&2, Nat>, +old: Maybe<&2, M.Item>, +e: {c == eM_Item(old) : Maybe<&2, Nat>}) ->
    {G.first_taken(ok, e_Item(i), u => c) == eM_Item(or_item(ok, i, old)) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      e

# One item more in front.
def offer_step(a: Bool, +i: M.Item, +rest: +List<Nat>, +old: Maybe<&2, M.Item>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot,
  +e: {G.wanted_one(rest, eL_Part(parts), eL_Cell(cells), f, to, dir) == eM_Item(old) : Maybe<&2, Nat>}) ->
    {G.wanted_one(G.item_if(a, e_Item(i), rest), eL_Part(parts), eL_Cell(cells), f, to, dir) ==
      eM_Item(or_item(a && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i), i, old)) : Maybe<&2, Nat>}:
  match a:
    case False{}:
      e
    case True{}:
      +ts = {eL_Part(parts) : +List<G.Part>}
      +cs = {eL_Cell(cells) : +List<G.Cell>}
      +x = {B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, i) : Bool}
      +c = {G.wanted_one(rest, ts, cs, f, to, dir) : Maybe<&2, Nat>}
      %Equal.sym(Bool, G.accepts(3n, ts, cs, Some{to}, List.get(&2, G.Part, ts, to), List.get(&2, G.Cell, cs, to), dir, f, e_Item(i)), x, takes_same(parts, cells, f, to, dir, i)) :
        {G.first_taken(_, e_Item(i), u => c) == eM_Item(or_item(x, i, old)) : Maybe<&2, Nat>}
      first_at(x, i, c, old, e)

def wants_ok(ok: Bool, +a: Bool, +b: Bool, +c: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) ->
    {G.wants_if(ok, G.item_if(a, 0n, G.item_if(b, 1n, G.item_if(c, 2n, []))), eL_Part(parts), eL_Cell(cells), f, to, dir) == eM_Item(B.first3(
      ok && (a && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})),
      ok && (b && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})),
      ok && (c && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{})))) : Maybe<&2, Nat>}:
  match ok:
    case False{}:
      {==}
    case True{}:
      +x = {a && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{}) : Bool}
      +y = {b && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{}) : Bool}
      +z = {c && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}) : Bool}
      %first3_is(x, y, z) : {G.wanted_one(G.item_if(a, 0n, G.item_if(b, 1n, G.item_if(c, 2n, []))), eL_Part(parts), eL_Cell(cells), f, to, dir) == eM_Item(_) : Maybe<&2, Nat>}
      offer_step(a, M.Sand{}, G.item_if(b, 1n, G.item_if(c, 2n, [])), or_item(y, M.Coal{}, or_item(z, M.Silicon{}, None{})), parts, cells, f, to, dir,
        offer_step(b, M.Coal{}, G.item_if(c, 2n, []), or_item(z, M.Silicon{}, None{}), parts, cells, f, to, dir,
          offer_step(c, M.Silicon{}, [], None{}, parts, cells, f, to, dir, {==})))

def same_wants(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, o: B.Offer, way: B.Way) ->
    {G.wants(eL_Part(parts), eL_Cell(cells), f, e_Offer(o), way) == eM_Item(B.wants(parts, cells, f, o, way)) : Maybe<&2, Nat>}:
  match o way:
    case B.Offer{+a, +b, +c, +open, +skip} B.Way{+to, +dir}:
      wants_ok(B.bit(open, dir) && Bool.not(B.skipped(skip, to)), a, b, c, parts, cells, f, to, dir)

# ---- The smelter ----

def sub_none(n: Nat) -> {n == Nat.sub(n, 0n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

def le_any(n: Nat) -> {True{} == Nat.is_le(0n, n) : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

def same_heat(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {G.heat(unfinished, Rs.silicon_smelter(), [2n+sand, 1n+coal, made], progress, full, turn, eL_Part(parts), t, me, near, e_Work(w)) ==
      e_Moved(B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w)) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      +u = {G.unload(eL_Part(parts), t, me, near, turn, G.only(2n, None{}), e_Work(w)) : Maybe<&2, G.Sent>}
      +old = {B.unload(parts, t, me, near, turn, B.silicon_only(), w) : Maybe<&2, B.Sent>}
      +p = {M.within((progress - full : U32)) : U32}
      +end = {e_Moved(B.crafted(old, coal, sand, made, p, turn, w)) : G.Moved}
      %sub_none(sand) : {G.crafted(u, Rs.silicon_smelter(), [_, Nat.sub(coal, 0n), Nat.sub(made, 0n)], p, turn, e_Work(w)) == end : G.Moved}
      %sub_none(coal) : {G.crafted(u, Rs.silicon_smelter(), [sand, _, Nat.sub(made, 0n)], p, turn, e_Work(w)) == end : G.Moved}
      %sub_none(made) : {G.crafted(u, Rs.silicon_smelter(), [sand, coal, _], p, turn, e_Work(w)) == end : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, u, eM_Sent(old), same_unload(parts, t, me, near, turn, B.silicon_only(), w)) :
        {G.crafted(_, Rs.silicon_smelter(), [sand, coal, made], p, turn, e_Work(w)) == end : G.Moved}
      same_crafted(old, coal, sand, made, p, turn, w)

def same_cook(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {G.cook(ready && G.affords([sand, coal, made], [2n, 1n, 0n]), Rs.silicon_smelter(), [sand, coal, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) ==
      e_Moved(B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w)) : G.Moved}:
  match ready coal sand:
    case False{} coal sand:
      {==}
    case True{} coal 0n:
      {==}
    case True{} coal 1n:
      {==}
    case True{} 0n 2n++s:
      %le_any(s) : {G.cook(_ && False{}, Rs.silicon_smelter(), [2n+s, 0n, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) ==
        e_Moved(B.cook(True{}, 0n, 2n+s, made, progress, turn, gain, full, parts, t, me, near, w)) : G.Moved}
      {==}
    case True{} 1n++c 2n++s:
      +end = {e_Moved(B.cook(True{}, 1n+c, 2n+s, made, progress, turn, gain, full, parts, t, me, near, w)) : G.Moved}
      %le_any(s) : {G.cook(_ && (Nat.is_le(0n, c) && (Nat.is_le(0n, made) && True{})), Rs.silicon_smelter(), [2n+s, 1n+c, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) == end : G.Moved}
      %le_any(c) : {G.cook(_ && (Nat.is_le(0n, made) && True{}), Rs.silicon_smelter(), [2n+s, 1n+c, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) == end : G.Moved}
      %le_any(made) : {G.cook(_ && True{}, Rs.silicon_smelter(), [2n+s, 1n+c, made], progress, turn, gain, full, eL_Part(parts), t, me, near, e_Work(w)) == end : G.Moved}
      same_heat(U32.is_lt(M.rounded((progress + gain : U32)), full), c, s, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w)

def same_dumped(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work) ->
    {G.dumped(eM_Sent(out), Rs.silicon_smelter(), [sand, coal, 1n+made], progress, turn, e_Work(w)) == e_Moved(B.dumped(out, coal, sand, made, progress, turn, w)) : G.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      %sub_none(made) : {G.Moved{G.Craft{Rs.silicon_smelter(), [sand, coal, _], progress, k}, e_Work(v)} == G.Moved{G.Craft{Rs.silicon_smelter(), [sand, coal, made], progress, k}, e_Work(v)} : G.Moved}
      {==}

def same_dump(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved) ->
    {G.dump(fire, eL_Part(parts), t, me, near, e_Moved(r)) == e_Moved(B.dump(fire, parts, t, me, near, r)) : G.Moved}:
  match fire r:
    case False{} r:
      {==}
    case True{} B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w}:
      {==}
    case True{} B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
      +old = {B.unload(parts, t, me, near, turn, B.silicon_only(), w) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(eL_Part(parts), t, me, near, turn, G.only(2n, None{}), e_Work(w)), eM_Sent(old), same_unload(parts, t, me, near, turn, B.silicon_only(), w)) :
        {G.dumped(_, Rs.silicon_smelter(), [sand, coal, 1n+made], progress, turn, e_Work(w)) == e_Moved(B.dumped(old, coal, sand, made, progress, turn, w)) : G.Moved}
      same_dumped(old, coal, sand, made, progress, turn, w)
    case True{} B.Moved{B.Belt{a, b, c}, w}:
      {==}
    case True{} B.Moved{B.Held{a, b, c, d, e, f, g}, w}:
      {==}
    case True{} B.Moved{B.Lanes{a, b, c, d, e}, w}:
      {==}
    case True{} B.Moved{B.Stock{a, b, c, d, e, f, g, h}, w}:
      {==}
    case True{} B.Moved{B.Flips{a, b, c, d}, w}:
      {==}
    case True{} B.Moved{B.Lift{a, b, c}, w}:
      {==}
    case True{} B.Moved{B.Tray{a, b, c, d, e, f}, w}:
      {==}
    case True{} B.Moved{B.Still{}, w}:
      {==}

# ---- Taking the next item ----

def same_take_sand(sand: Nat, coal: Nat, silicon: Nat) -> {G.take_next(0n, [sand, coal, silicon]) == e_Taken(B.take_sand(sand, coal, silicon)) : G.Taken}:
  match sand coal silicon:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++si:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 0n, _], 0n} == G.Taken{Some{2n}, [0n, 0n, si], 0n} : G.Taken}
      {==}
    case 0n 1n++co 0n:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 0n], 2n} == G.Taken{Some{1n}, [0n, co, 0n], 2n} : G.Taken}
      {==}
    case 0n 1n++co 1n++si:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 1n+si], 2n} == G.Taken{Some{1n}, [0n, co, 1n+si], 2n} : G.Taken}
      {==}
    case 1n++sa 0n 0n:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 0n], 1n} == G.Taken{Some{0n}, [sa, 0n, 0n], 1n} : G.Taken}
      {==}
    case 1n++sa 0n 1n++si:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 1n+si], 1n} == G.Taken{Some{0n}, [sa, 0n, 1n+si], 1n} : G.Taken}
      {==}
    case 1n++sa 1n++co 0n:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 1n+co, 0n], 1n} == G.Taken{Some{0n}, [sa, 1n+co, 0n], 1n} : G.Taken}
      {==}
    case 1n++sa 1n++co 1n++si:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 1n+co, 1n+si], 1n} == G.Taken{Some{0n}, [sa, 1n+co, 1n+si], 1n} : G.Taken}
      {==}

def same_take_coal(coal: Nat, silicon: Nat, sand: Nat) -> {G.take_next(1n, [sand, coal, silicon]) == e_Taken(B.take_coal(coal, silicon, sand)) : G.Taken}:
  match coal silicon sand:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++sa:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 0n], 1n} == G.Taken{Some{0n}, [sa, 0n, 0n], 1n} : G.Taken}
      {==}
    case 0n 1n++si 0n:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 0n, _], 0n} == G.Taken{Some{2n}, [0n, 0n, si], 0n} : G.Taken}
      {==}
    case 0n 1n++si 1n++sa:
      %sub_none(si) : {G.Taken{Some{2n}, [1n+sa, 0n, _], 0n} == G.Taken{Some{2n}, [1n+sa, 0n, si], 0n} : G.Taken}
      {==}
    case 1n++co 0n 0n:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 0n], 2n} == G.Taken{Some{1n}, [0n, co, 0n], 2n} : G.Taken}
      {==}
    case 1n++co 0n 1n++sa:
      %sub_none(co) : {G.Taken{Some{1n}, [1n+sa, _, 0n], 2n} == G.Taken{Some{1n}, [1n+sa, co, 0n], 2n} : G.Taken}
      {==}
    case 1n++co 1n++si 0n:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 1n+si], 2n} == G.Taken{Some{1n}, [0n, co, 1n+si], 2n} : G.Taken}
      {==}
    case 1n++co 1n++si 1n++sa:
      %sub_none(co) : {G.Taken{Some{1n}, [1n+sa, _, 1n+si], 2n} == G.Taken{Some{1n}, [1n+sa, co, 1n+si], 2n} : G.Taken}
      {==}

def same_take_silicon(silicon: Nat, sand: Nat, coal: Nat) -> {G.take_next(2n, [sand, coal, silicon]) == e_Taken(B.take_silicon(silicon, sand, coal)) : G.Taken}:
  match silicon sand coal:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++co:
      %sub_none(co) : {G.Taken{Some{1n}, [0n, _, 0n], 2n} == G.Taken{Some{1n}, [0n, co, 0n], 2n} : G.Taken}
      {==}
    case 0n 1n++sa 0n:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 0n, 0n], 1n} == G.Taken{Some{0n}, [sa, 0n, 0n], 1n} : G.Taken}
      {==}
    case 0n 1n++sa 1n++co:
      %sub_none(sa) : {G.Taken{Some{0n}, [_, 1n+co, 0n], 1n} == G.Taken{Some{0n}, [sa, 1n+co, 0n], 1n} : G.Taken}
      {==}
    case 1n++si 0n 0n:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 0n, _], 0n} == G.Taken{Some{2n}, [0n, 0n, si], 0n} : G.Taken}
      {==}
    case 1n++si 0n 1n++co:
      %sub_none(si) : {G.Taken{Some{2n}, [0n, 1n+co, _], 0n} == G.Taken{Some{2n}, [0n, 1n+co, si], 0n} : G.Taken}
      {==}
    case 1n++si 1n++sa 0n:
      %sub_none(si) : {G.Taken{Some{2n}, [1n+sa, 0n, _], 0n} == G.Taken{Some{2n}, [1n+sa, 0n, si], 0n} : G.Taken}
      {==}
    case 1n++si 1n++sa 1n++co:
      %sub_none(si) : {G.Taken{Some{2n}, [1n+sa, 1n+co, _], 0n} == G.Taken{Some{2n}, [1n+sa, 1n+co, si], 0n} : G.Taken}
      {==}

# ---- Nodes ----

def range_is(b: B.Block) -> {G.range2(e_Block(b)) == 144n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def slots_is(b: B.Block) -> {G.slots(e_Block(b)) == 10n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
