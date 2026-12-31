# ---- In the zone nothing moves ----

def is_stack(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Stack{dock, front, near}}:
      True{}
    case o:
      False{}

# None of the blocks beside the hub is a plastanium conveyor.
def flat(bs: +List<Nat>, +parts: +List<G.Part>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, r}:
      Bool.and(Bool.not(is_stack(List.get(&2, G.Part, parts, b))), flat(r, parts))

# None of them is a machine.
def all_clean(bs: +List<Nat>, +cs: +List<G.Cell>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, r}:
      Bool.and(KD.clean(cs, b), all_clean(r, cs))

def zero_nth(held: +List<Nat>, i: Nat, +y: Yes(zero(held))) -> {G.nth0(held, i) == 0n : Nat}:
  match held i:
    case Nil{} i:
      {==}
    case Con{+h, +r} 0n:
      A.eq_of_is_eq(h, 0n, R.and_l(Nat.is_eq(h, 0n), zero(r), y))
    case Con{+h, +r} 1n+j:
      zero_nth(r, j, R.and_r(Nat.is_eq(h, 0n), zero(r), y))

def dump_same(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +e: {G.needed(G.nth0(held, G.makes_of(m))) == False{} : Bool}) ->
    {G.dump_all(n, parts, t, i, near, G.Moved{G.Craft{m, held, p, turn}, w}) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  match n:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Bool, G.needed(G.nth0(held, G.makes_of(m))), False{}, e) : {G.dump_all(q, parts, t, i, near, G.dump_if(_, m, held, p, turn, parts, t, i, near, w)) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}
      dump_same(q, parts, t, i, near, m, held, p, turn, w, e)

def fire_same(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +e: {G.needed(G.nth0(held, G.makes_of(m))) == False{} : Bool}) ->
    {G.dump(fire, parts, t, i, near, G.Moved{G.Craft{m, held, p, turn}, w}) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      dump_same(G.count_of(m), parts, t, i, near, m, held, p, turn, w, e)

def and_false(a: Bool, b: Bool, y: Yes(Bool.not(b))) -> {Bool.and(a, b) == False{} : Bool}:
  match a b:
    case True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(y))
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def oven_same(+b: Bool, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +g: Nat, +y: Yes(idle(G.Craft{m, held, p, turn}, g))) ->
    {G.dump(B.fire_of(t), parts, t, i, near, G.cook(Bool.and(b, G.affords(held, G.needs_of(m))), m, held, p, turn, gain, full, parts, t, i, near, w)) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  +n = {Bool.not(G.needed(G.nth0(G.needs_of(m), g))) : Bool}
  +na = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
  +z = {R.and_l(zero(held), Bool.and(Bool.and(n, na), unmoved(m, p)), y) : Yes(zero(held))}
  +a = {R.and_r(n, na, R.and_l(Bool.and(n, na), unmoved(m, p), R.and_r(zero(held), Bool.and(Bool.and(n, na), unmoved(m, p)), y))) : Yes(na)}
  +c = {Bool.and(b, G.affords(held, G.needs_of(m))) : Bool}
  %Equal.sym(Bool, c, False{}, and_false(b, G.affords(held, G.needs_of(m)), a)) : {G.dump(B.fire_of(t), parts, t, i, near, G.cook(_, m, held, p, turn, gain, full, parts, t, i, near, w)) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}
  fire_same(B.fire_of(t), parts, t, i, near, m, held, p, turn, w, Equal.cong(Nat, Bool, x => G.needed(x), G.nth0(held, G.makes_of(m)), 0n, zero_nth(held, G.makes_of(m), z)))

# An empty machine whose inputs are missing stays as it is.
def idle_same(c: G.Cell, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +g: Nat, +y: Yes(idle(c, g))) -> {G.update(part, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}:
  match c:
#for C=G.Belt{+load, +low, +nap}; D=G.Belt{load, low, nap} | C=G.Held{+it, +fr, +gt, +ag, +ts}; D=G.Held{it, fr, gt, ag, ts} | C=G.Lanes{+sn, +e1, +n1, +w1, +s1}; D=G.Lanes{sn, e1, n1, w1, s1} | C=G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}; D=G.Stock{hd, tk, tn, bf, ct, hh} | C=G.Flips{+e1, +n1, +w1, +s1}; D=G.Flips{e1, n1, w1, s1} | C=G.Lift{+tm, +ls, +pp}; D=G.Lift{tm, ls, pp} | C=G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}; D=G.Tray{ls, ct, fl, cl, wm, tn} | C=G.Still{}; D=G.Still{}
    case <C>:
      Empty.absurd({G.update(part, <D>, parts, t, i, w) == G.Moved{<D>, w} : G.Moved}, M.clash(y))
#end
    case G.Craft{+m, +held, +p, +turn}:
      match part:
        case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
          oven_same(Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), gain, full, parts, t, i, near, m, held, p, turn, w, g, y)
        case None{}:
          {==}
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          {==}
        case Some{G.Hub{+nr}}:
          {==}
        case Some{G.Cross{+nr}}:
          {==}
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          {==}
        case Some{G.Gate{+kd, +it, +nr}}:
          {==}
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          {==}
        case Some{G.Stack{+dk, +fr, +nr}}:
          {==}
        case Some{G.Sink{+gl}}:
          {==}
        case Some{G.Fixed{}}:
          {==}

# The hub's update leaves an empty cell and the rest as it was.
def Quiet(r: G.Moved, +w: G.Work, +k: Zone) -> Type:
  match r:
    case G.Moved{c, v}:
      M.Both(Yes(blank(c, k)), {v == w : G.Work})

def no_kept(held: +List<Nat>, +j: Nat, +start: Nat, +late: Bool, +y: Yes(zero(held))) -> {G.next_held(held, j, start, late) == None{} : Maybe<&2, Nat>}:
  match held:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      %Equal.sym(Nat, h, 0n, A.eq_of_is_eq(h, 0n, R.and_l(Nat.is_eq(h, 0n), zero(r), y))) : {G.held_or(Bool.and(G.needed(_), Bool.not(Bool.xor(Nat.is_le(start, j), late))), j, u => G.next_held(r, 1n+j, start, late)) == None{} : Maybe<&2, Nat>}
      no_kept(r, 1n+j, start, late, R.and_r(Nat.is_eq(h, 0n), zero(r), y))

def none_taken(+take: Nat, +held: +List<Nat>, +y: Yes(zero(held))) -> {G.take_next(take, held) == G.Taken{None{}, held, take} : G.Taken}:
  %Equal.sym(Maybe<&2, Nat>, G.next_held(held, 0n, take, True{}), None{}, no_kept(held, 0n, take, True{}, y)) : {G.taken_at(G.or_before(_, held, take), held, take) == G.Taken{None{}, held, take} : G.Taken}
  %Equal.sym(Maybe<&2, Nat>, G.next_held(held, 0n, take, False{}), None{}, no_kept(held, 0n, take, False{}, y)) : {G.taken_at(_, held, take) == G.Taken{None{}, held, take} : G.Taken}
  {==}

def no_items(held: +List<Nat>, +j: Nat, +y: Yes(zero(held))) -> {G.held_items(held, j) == Nil{} : +List<Nat>}:
  match held:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      %Equal.sym(Nat, h, 0n, A.eq_of_is_eq(h, 0n, R.and_l(Nat.is_eq(h, 0n), zero(r), y))) : {G.item_if(B.has(_), j, G.held_items(r, 1n+j)) == Nil{} : +List<Nat>}
      no_items(r, 1n+j, R.and_r(Nat.is_eq(h, 0n), zero(r), y))

def not_wanted(b: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) -> {G.wants_if(b, Nil{}, parts, cells, f, to, dir) == None{} : Maybe<&2, Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def not_due(b: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +open: B.Sides, way: B.Way) -> {G.due(b, parts, cells, f, G.Offer{Nil{}, open, None{}}, way) == None{} : Maybe<&2, Nat>}:
  match b way:
    case True{} B.Way{+to, +dir}:
      not_wanted(Bool.and(B.bit(open, dir), Bool.not(B.skipped(None{}, to))), parts, cells, f, to, dir)
    case False{} way:
      {==}

def none_found(item: Maybe<&2, Nat>, +way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, y: {item == None{} : Maybe<&2, Nat>}, z: {rest(Unit{}) == None{} : Maybe<&2, G.Found>}) -> {G.found(item, way, n, rest) == None{} : Maybe<&2, G.Found>}:
  match item:
    case None{}:
      z
    case Some{+i}:
      Empty.absurd({G.found(Some{i}, way, n, rest) == None{} : Maybe<&2, G.Found>}, M.clash(Equal.cong(Maybe<&2, Nat>, Bool, x => no_item(x), Some{i}, None{}, y)))

def no_seek(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +open: B.Sides) -> {G.seek(ws, n, turn, late, parts, cells, f, G.Offer{Nil{}, open, None{}}) == None{} : Maybe<&2, G.Found>}:
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +o = {G.Offer{Nil{}, open, None{}} : G.Offer}
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, n), late)) : Bool}
      none_found(G.due(b, parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), not_due(b, parts, cells, f, open, way), no_seek(r, 1n+n, turn, late, parts, cells, f, open))

def no_scan(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +open: B.Sides) -> {G.scan(ws, turn, parts, cells, f, G.Offer{Nil{}, open, None{}}) == None{} : Maybe<&2, G.Found>}:
  +o = {G.Offer{Nil{}, open, None{}} : G.Offer}
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ws, 0n, turn, True{}, parts, cells, f, o), None{}, no_seek(ws, 0n, turn, True{}, parts, cells, f, open)) : {G.or_early(_, ws, turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}
  no_seek(ws, 0n, turn, False{}, parts, cells, f, open)

# An end that holds nothing, with a stock that stays empty.
def Stays(+held: +List<Nat>, +w: G.Work, +k: Zone, r: G.Moved) -> Type:
  Quiet(r, w, k)

def stock_blank(+held: +List<Nat>, +k: Zone, +take: Nat, +turn: Nat, +count: Nat, +had: Bool, +y: Yes(zero(held))) -> Yes(blank(G.Stock{held, take, turn, Nil{}, count, had}, k)):
  R.and_i(zero(held), True{}, y, {==})

def end_quiet(+held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Zone, +y: Yes(zero(held))) -> Quiet(G.hand_out(held, take, turn, Nil{}, count, parts, t, i, open, near, w), w, k):
  %Equal.sym(+List<Nat>, G.held_items(held, 0n), Nil{}, no_items(held, 0n, y)) : Quiet(G.out_go(G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{_, open, None{}}), parts, t, B.plain(i), w), held, take, turn, Nil{}, count, w), w, k)
  %Equal.sym(Maybe<&2, G.Found>, G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{Nil{}, open, None{}}), None{}, no_scan(near, turn, parts, G.cells_of(w), B.plain(i), open)) :
    Quiet(G.out_go(G.emit(_, parts, t, B.plain(i), w), held, take, turn, Nil{}, count, w), w, k)
  (stock_blank(held, k, take, turn, count, False{}, y), {==})

def beat_quiet(beat: Bool, +held: +List<Nat>, +take: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.bridge_done(G.bridge_out(beat, Nil{}, parts, t, i, to, dir, w), held, take, turn), w, k):
  match beat:
    case True{}:
      (stock_blank(held, k, take, turn, 0n, False{}, y), {==})
    case False{}:
      (stock_blank(held, k, take, turn, 0n, False{}, y), {==})

def bridge_quiet(+held: +List<Nat>, +take: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.bridge(G.take_next(take, held), Nil{}, turn, parts, t, i, to, dir, w), w, k):
  %Equal.sym(G.Taken, G.take_next(take, held), G.Taken{None{}, held, take}, none_taken(take, held, y)) : Quiet(G.bridge(_, Nil{}, turn, parts, t, i, to, dir, w), w, k)
  beat_quiet(B.beat_of(t), held, take, turn, parts, t, i, to, dir, w, k, y)

def phase_quiet(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), w, k):
  match now:
    case False{}:
      (stock_blank(held, k, take, turn, count, True{}, y), {==})
    case True{}:
      %Equal.sym(G.Taken, G.take_next(take, held), G.Taken{None{}, held, take}, none_taken(take, held, y)) : Quiet(G.phase_sent(_, Nat.sub(count, 2n), turn, parts, t, i, to, dir, w), w, k)
      (stock_blank(held, k, take, turn, Nat.sub(count, 2n), True{}, y), {==})

def span_quiet(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.span(to, phase, powered, open, near, held, take, turn, Nil{}, count, had, parts, t, i, w), w, k):
  match to phase:
    case None{} phase:
      end_quiet(held, take, turn, count, parts, t, i, open, near, w, k, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_quiet(held, take, turn, parts, t, i, j, d, w, k, y)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_quiet(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, y)

# ---- An unloader in the zone finds nothing ----

def idle_gives(c: Maybe<&2, G.Cell>, +item: Nat, +g: Nat, +y: Yes(idle_at(c, g))) -> {G.gives(c, item) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{G.Craft{+m, +held, +p, +turn}}:
      %Equal.sym(Nat, G.nth0(held, item), 0n, zero_nth(held, item, R.and_l(zero(held), Bool.and(Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(m), g))), Bool.not(G.affords(held, G.needs_of(m)))), unmoved(m, p)), y))) : {Bool.not(Nat.is_eq(_, 0n)) == False{} : Bool}
      {==}
#for C=G.Belt{+load, +low, +nap} | C=G.Held{+it, +fr, +gt, +ag, +ts} | C=G.Lanes{+sn, +e1, +n1, +w1, +s1} | C=G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} | C=G.Flips{+e1, +n1, +w1, +s1} | C=G.Lift{+tm, +ls, +pp} | C=G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} | C=G.Still{}
    case Some{<C>}:
      {==}
#end

def idle_stack(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, c: Maybe<&2, G.Cell>, +item: Nat, +g: Nat, +y: Yes(idle_at(c, g))) -> {G.gives_at(Some{G.Stack{dock, front, near}}, c, item) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd({G.gives_at(Some{G.Stack{dock, front, near}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, item) == False{} : Bool}, M.clash(y))
#for C=G.Belt{+load, +low, +nap} | C=G.Craft{+mk, +hd, +pg, +tn} | C=G.Held{+it, +fr, +gt, +ag, +ts} | C=G.Lanes{+sn, +e1, +n1, +w1, +s1} | C=G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} | C=G.Flips{+e1, +n1, +w1, +s1} | C=G.Lift{+tm, +ls, +pp} | C=G.Still{}
    case Some{<C>}:
      {==}
#end

def bare_gives(c: Maybe<&2, G.Cell>, +item: Nat, y: Yes(KD.bare_at(c))) -> {G.gives(c, item) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{G.Craft{+m, +held, +p, +turn}}:
      Empty.absurd({G.gives(Some{G.Craft{m, held, p, turn}}, item) == False{} : Bool}, M.clash(y))
#for C=G.Belt{+load, +low, +nap} | C=G.Held{+it, +fr, +gt, +ag, +ts} | C=G.Lanes{+sn, +e1, +n1, +w1, +s1} | C=G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} | C=G.Flips{+e1, +n1, +w1, +s1} | C=G.Lift{+tm, +ls, +pp} | C=G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} | C=G.Still{}
    case Some{<C>}:
      {==}
#end

# x: what holds for the cell of a machine of the zone, or of a block beside the hub.
def part_gives(part: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +item: Nat, +g: Nat, x: Yes(idle_at(c, g)) | M.Both(Yes(KD.bare_at(c)), Yes(Bool.not(is_stack(part))))) -> {G.gives_at(part, c, item) == False{} : Bool}:
  match part x:
    case Some{G.Stack{+dk, +fr, +nr}} Inl{y}:
      idle_stack(dk, fr, nr, c, item, g, y)
    case Some{G.Stack{+dk, +fr, +nr}} Inr{b}:
      (z, n) = b
      Empty.absurd({G.gives_at(Some{G.Stack{dk, fr, nr}}, c, item) == False{} : Bool}, M.clash(n))
#for P=None{} | P=Some{G.Track{+sp, +ar, +ro, +fr, +al}} | P=Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} | P=Some{G.Hub{+nr}} | P=Some{G.Cross{+nr}} | P=Some{G.Span{+ph, +pw, +tt, +op, +nr}} | P=Some{G.Gate{+kd, +it, +nr}} | P=Some{G.Lifter{+it, +ks, +gr, +un, +fu}} | P=Some{G.Sink{+gl}} | P=Some{G.Fixed{}}
    case <P> Inl{y}:
      idle_gives(c, item, g, y)
    case <P> Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
#end

def listed_poor(bs: +List<Nat>, +to: Nat, +parts: +List<G.Part>, +cs: +List<G.Cell>, +l: Yes(listed(bs, to)), +cl: Yes(all_clean(bs, cs)), +fl: Yes(flat(bs, parts))) ->
    M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, to))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, to))))):
  match bs:
    case Nil{}:
      Empty.absurd(M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, to))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, to))))), M.clash(l))
    case Con{+b, +r}:
      +nb = {Bool.not(is_stack(List.get(&2, G.Part, parts, b))) : Bool}
      T.either(Nat.is_eq(to, b), listed(r, to), M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, to))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, to))))), l,
        +e => (%Equal.sym(Nat, to, b, A.eq_of_is_eq(to, b, e)) : M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, _))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, _)))));
          (R.and_l(KD.clean(cs, b), all_clean(r, cs), cl), R.and_l(nb, flat(r, parts), fl))),
        +z => listed_poor(r, to, parts, cs, z, R.and_r(KD.clean(cs, b), all_clean(r, cs), cl), R.and_r(nb, flat(r, parts), fl)))

# A place that is not off the two machines is one of them.
def two_idle(a: Bool, b: Bool, +to: Nat, +p: Nat, +q: Nat, +cs: +List<G.Cell>, +g: Nat, +ea: {Nat.is_eq(to, p) == a : Bool}, +eb: {Nat.is_eq(to, q) == b : Bool}, y: Yes(Bool.not(Bool.and(Bool.not(a), Bool.not(b)))),
  x1: Yes(idle_at(List.get(&2, G.Cell, cs, p), g)), x2: Yes(idle_at(List.get(&2, G.Cell, cs, q), g))) -> Yes(idle_at(List.get(&2, G.Cell, cs, to), g)):
  match a b:
    case True{} b:
      %off_eq(to, p, ea) : Yes(idle_at(List.get(&2, G.Cell, cs, _), g))
      x1
    case False{} True{}:
      %off_eq(to, q, eb) : Yes(idle_at(List.get(&2, G.Cell, cs, _), g))
      x2
    case False{} False{}:
      Empty.absurd(Yes(idle_at(List.get(&2, G.Cell, cs, to), g)), M.clash(y))

def poor_gives(+to: Nat, +item: Nat, +parts: +List<G.Part>, +cs: +List<G.Cell>, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor(k, to))) ->
    {G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cs, to), item) == False{} : Bool}:
  +g1 = $G1
  +g2 = $G2
  +g3 = $G3
  +g4 = $G4
  +y3 = {R.and_r(g2, Bool.and(g3, g4), R.and_r(g1, Bool.and(g2, Bool.and(g3, g4)), y)) : Yes(Bool.and(g3, g4))}
  +part = {List.get(&2, G.Part, parts, to) : Maybe<&2, G.Part>}
  +c = {List.get(&2, G.Cell, cs, to) : Maybe<&2, G.Cell>}
  T.either(Bool.not(off_two(k, Some{to})), listed(beside_of(k), to), {G.gives_at(part, c, item) == False{} : Bool}, z,
    n => part_gives(part, c, item, g, Inl{two_idle(Nat.is_eq(to, left_of(k)), Nat.is_eq(to, right_of(k)), to, left_of(k), right_of(k), cs, g, {==}, {==}, n, R.and_l(g3, g4, y3), R.and_r(g3, g4, y3))}),
    l => part_gives(part, c, item, g, Inr{listed_poor(beside_of(k), to, parts, cs, l, cl, fl)}))

def one_giver(gv: Bool, +tk: Bool, +tk2: Bool, rest: Bool, e: {gv == False{} : Bool}, h: {rest == False{} : Bool}) -> {Bool.or(Bool.or(Bool.and(False{}, tk2), Bool.and(tk, gv)), rest) == False{} : Bool}:
  match gv tk rest:
    case False{} True{} False{}:
      {==}
    case False{} False{} False{}:
      {==}
    case False{} tk True{}:
      Empty.absurd({Bool.or(Bool.or(Bool.and(False{}, tk2), Bool.and(tk, False{})), True{}) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case True{} tk rest:
      Empty.absurd({Bool.or(Bool.or(Bool.and(False{}, tk2), Bool.and(tk, True{})), rest) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, e)))

def no_pair(ps: +List<B.Partner>, +tk: Bool, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +item: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {B.distinct(G.stats(ps, parts, cs, i, item, gr), False{}, tk) == False{} : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +gv = {G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cs, to), item) : Bool}
      +ac = {G.accepts(3n, parts, cs, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cs, to), dir, B.plain(i), item) : Bool}
      +ss = {G.stats(r, parts, cs, i, item, gr) : +List<B.Stat>}
      +e = {poor_gives(to, item, parts, cs, k, g, y, cl, fl, R.and_l(poor(k, to), poor_partners(r, k), z)) : {gv == False{} : Bool}}
      %Equal.sym(Bool, gv, False{}, e) : {Bool.or(Bool.or(Bool.and(False{}, ac), Bool.and(tk, _)), B.distinct(ss, Bool.or(False{}, _), Bool.or(tk, ac))) == False{} : Bool}
      one_giver(False{}, tk, ac, B.distinct(ss, False{}, Bool.or(tk, ac)), {==}, no_pair(r, Bool.or(tk, ac), parts, cs, i, item, gr, k, g, y, cl, fl, R.and_r(poor(k, to), poor_partners(r, k), z)))

def no_try(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +item: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {G.try(ps, parts, cs, i, item, gr) == None{} : Maybe<&2, G.Chosen>}:
  +ss = {G.stats(ps, parts, cs, i, item, gr) : +List<B.Stat>}
  %Equal.sym(Bool, B.distinct(ss, False{}, False{}), False{}, no_pair(ps, False{}, parts, cs, i, item, gr, k, g, y, cl, fl, z)) : {G.chosen(_, item, ss) == None{} : Maybe<&2, G.Chosen>}
  {==}

def no_item_to(n: Nat, +it: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {G.seek_item(n, it, kinds, ps, parts, cs, i, gr) == None{} : Maybe<&2, G.Chosen>}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      %Equal.sym(Maybe<&2, G.Chosen>, G.try(ps, parts, cs, i, it, gr), None{}, no_try(ps, parts, cs, i, it, gr, k, g, y, cl, fl, z)) : {G.or_try(_, u => G.seek_item(m, G.wrapped(it, kinds), kinds, ps, parts, cs, i, gr)) == None{} : Maybe<&2, G.Chosen>}
      no_item_to(m, G.wrapped(it, kinds), kinds, ps, parts, cs, i, gr, k, g, y, cl, fl, z)

def no_choice(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {G.choose(set, last, kinds, ps, parts, cs, i, gr) == None{} : Maybe<&2, G.Chosen>}:
  match set:
    case Some{+item}:
      no_try(ps, parts, cs, i, item, gr, k, g, y, cl, fl, z)
    case None{}:
      no_item_to(kinds, G.wrapped(last, kinds), kinds, ps, parts, cs, i, gr, k, g, y, cl, fl, z)

def lift_quiet(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat,
    +y: Yes(good(G.cells_of(w), k, g)), +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) -> Quiet(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), w, k):
  match few wait:
    case True{} wait:
      (z, {==})
    case False{} True{}:
      (z, {==})
    case False{} False{}:
      %Equal.sym(Maybe<&2, G.Chosen>, G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), None{}, no_choice(set, last, kinds, ps, parts, G.cells_of(w), i, gr, k, g, y, cl, fl, z)) :
        Quiet(G.act(_, gr, now, full, last, ps, parts, t, i, w), w, k)
      (z, {==})

# ---- The hub's update ----

#= Same = (z, {==})
def hub_quiet(c: G.Cell, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +y: Fit(w, k, g), +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(blank(c, k))) ->
    Quiet(G.update(part, c, parts, t, i, w), w, k):
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Quiet(G.update(part, G.Craft{m, held, p, turn}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.One{+a, +p}, +low, +nap}:
      Empty.absurd(Quiet(G.update(part, G.Belt{G.One{a, p}, low, nap}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.Two{+a, +p, +b, +q}, +low, +nap}:
      Empty.absurd(Quiet(G.update(part, G.Belt{G.Two{a, p, b, q}, low, nap}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.Three{+a, +p, +b, +q, +c3, +r3}, +low, +nap}:
      Empty.absurd(Quiet(G.update(part, G.Belt{G.Three{a, p, b, q, c3, r3}, low, nap}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.Empty{}, +low, +nap}:
      match part:
$ALL
    case G.Held{Some{+it}, +fr, +gt, +ag, +ts}:
      Empty.absurd(Quiet(G.update(part, G.Held{Some{it}, fr, gt, ag, ts}, parts, t, i, w), w, k), M.clash(z))
    case G.Held{None{}, +fr, +gt, +ag, +ts}:
      match part:
$ALL
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      match part:
        case Some{G.Cross{+nr}}:
          cross_quiet(sn, e1, n1, w1, s1, nr, parts, t, i, w, k, z)
$BUT Cross
    case G.Stock{+hd, +tk, +tn, Con{+x, +r}, +ct, +hh}:
      Empty.absurd(Quiet(G.update(part, G.Stock{hd, tk, tn, x <> r, ct, hh}, parts, t, i, w), w, k), M.clash(R.and_r(zero(hd), False{}, z)))
    case G.Stock{+hd, +tk, +tn, Nil{}, +ct, +hh}:
      match part:
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          span_quiet(tt, ph, pw, op, nr, hd, tk, tn, ct, hh, parts, t, i, w, k, R.and_l(zero(hd), True{}, z))
$BUT Span
    case G.Flips{+e1, +n1, +w1, +s1}:
      match part:
$ALL
    case G.Lift{+tm, +ls, +pp}:
      match part:
        case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
          +now = {(tm + unit : U32) : U32}
          lift_quiet(Nat.is_lt(List.length(&2, B.Partner, pp), 2n), U32.is_lt(now, full), set, kinds, grain, tm, now, full, ls, pp, parts, t, i, w, k, g, y, cl, fl, z)
$BUT Lifter
    case G.Tray{+ls, +ct, True{}, +cl2, +wm, +tn}:
      Empty.absurd(Quiet(G.update(part, G.Tray{ls, ct, True{}, cl2, wm, tn}, parts, t, i, w), w, k), M.clash(R.and_r(Nat.is_eq(ct, 0n), False{}, z)))
    case G.Tray{+ls, +ct, False{}, +cl2, +wm, +tn}:
      match part:
$ALL
    case G.Still{}:
      match part:
$ALL

# ---- What stays in the zone ----

def blank_fine(c: G.Cell, +i: Maybe<&2, Nat>, +k: Zone, +g: Nat, h: Yes(Bool.not(off_hub(k, i))), z: Yes(blank(c, k))) -> Yes(fine(i, c, k, g)):
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(fine(i, G.Craft{m, held, p, turn}, k, g)), M.clash(z))
    case G.Lift{+tm, +ls, +pp}:
      T.or_l(Bool.not(off_hub(k, i)), off_partners(pp, k), h)
#for C=G.Belt{+load, +low, +nap} | C=G.Held{+it, +fr, +gt, +ag, +ts} | C=G.Lanes{+sn, +e1, +n1, +w1, +s1} | C=G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} | C=G.Flips{+e1, +n1, +w1, +s1} | C=G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} | C=G.Still{}
    case <C>:
      {==}
#end

def not_idle(c: G.Cell, +k: Zone, +g: Nat, z: Yes(blank(c, k))) -> {idle(c, g) == False{} : Bool}:
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd({idle(G.Craft{m, held, p, turn}, g) == False{} : Bool}, M.clash(z))
#for C=G.Belt{+load, +low, +nap} | C=G.Held{+it, +fr, +gt, +ag, +ts} | C=G.Lanes{+sn, +e1, +n1, +w1, +s1} | C=G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} | C=G.Flips{+e1, +n1, +w1, +s1} | C=G.Lift{+tm, +ls, +pp} | C=G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} | C=G.Still{}
    case <C>:
      {==}
#end

def not_not(b: Bool, y: Yes(b)) -> Yes(Bool.not(Bool.not(b))):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), M.clash(y))

# The hub is neither of the two machines, so a new empty cell fits there too.
def hub_fits(+i: Nat, +c: G.Cell, +c2: G.Cell, +k: Zone, +g: Nat, +a: Yes(Nat.is_eq(i, hub_of(k))), +h: Yes(fits(Some{i}, c, k, g)), +z: Yes(blank(c, k)), +z2: Yes(blank(c2, k))) -> Yes(fits(Some{i}, c2, k, g)):
  +nh = {Bool.not(B.is_place(Some{i}, hub_of(k))) : Bool}
  +nl = {Bool.not(B.is_place(Some{i}, left_of(k))) : Bool}
  +nr = {Bool.not(B.is_place(Some{i}, right_of(k))) : Bool}
  +o1 = {Bool.or(nh, blank(c, k)) : Bool}
  +t = {R.and_r(o1, Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))), R.and_r(fine(Some{i}, c, k, g), Bool.and(o1, Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)))), h)) : Yes(Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))))}
  +e = {not_idle(c, k, g, z) : {idle(c, g) == False{} : Bool}}
  +l = {only_off(nl, (%e : Yes(Bool.or(nl, _)); R.and_l(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), t))) : Yes(nl)}
  +r = {only_off(nr, (%e : Yes(Bool.or(nr, _)); R.and_r(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), t))) : Yes(nr)}
  R.and_i(fine(Some{i}, c2, k, g), own(Some{i}, c2, k, g), blank_fine(c2, Some{i}, k, g, not_not(Nat.is_eq(i, hub_of(k)), a), z2),
    R.and_i(Bool.or(nh, blank(c2, k)), Bool.and(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g))), T.or_r(nh, blank(c2, k), z2),
      R.and_i(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g)), T.or_l(nl, idle(c2, g), l), T.or_l(nr, idle(c2, g), r))))

def quiet_good(r: G.Moved, +i: Nat, +c: G.Cell, +w: G.Work, +k: Zone, +g: Nat, q: Quiet(r, w, k), +a: Yes(Nat.is_eq(i, hub_of(k))), +h: Yes(fits(Some{i}, c, k, g)), +z: Yes(blank(c, k)), +y: Fit(w, k, g)) -> Yes(ok(r, i, k, g)):
  match r:
    case G.Moved{+c2, +v}:
      (+z2, +e) = q
      moved(c2, v, i, k, g, (%Equal.sym(G.Work, v, w, e) : Fit(_, k, g); y), hub_fits(i, c, c2, k, g, a, h, z, z2))

def two_of(a: Bool, b: Bool, h: Bool, +x: Bool, eh: {h == False{} : Bool}, n: Yes(Bool.not(Bool.and(Bool.and(Bool.not(a), Bool.not(b)), Bool.not(h)))), y: Yes(Bool.and(Bool.or(Bool.not(a), x), Bool.or(Bool.not(b), x)))) -> Yes(x):
  match a b h:
    case True{} True{} h:
      R.and_l(x, x, y)
    case True{} False{} h:
      R.and_l(x, True{}, y)
    case False{} True{} h:
      y
    case False{} False{} False{}:
      Empty.absurd(Yes(x), M.clash(n))
    case False{} False{} True{}:
      Empty.absurd(Yes(x), M.clash(Equal.sym(Bool, True{}, False{}, eh)))

# An update in the zone.
def inside(ih: Bool, +part: Maybe<&2, G.Part>, +c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +e: {Nat.is_eq(i, hub_of(k)) == ih : Bool}, +n: Yes(Bool.not(off(k, Some{i}))), +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g),
    +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts))) -> Yes(ok(G.update(part, c, parts, t, i, w), i, k, g)):
  match ih:
    case True{}:
      +o1 = {Bool.or(Bool.not(B.is_place(Some{i}, hub_of(k))), blank(c, k)) : Bool}
      +o2 = {Bool.or(Bool.not(B.is_place(Some{i}, left_of(k))), idle(c, g)) : Bool}
      +o3 = {Bool.or(Bool.not(B.is_place(Some{i}, right_of(k))), idle(c, g)) : Bool}
      +ow = {R.and_r(fine(Some{i}, c, k, g), Bool.and(o1, Bool.and(o2, o3)), h) : Yes(Bool.and(o1, Bool.and(o2, o3)))}
      +z = {(%e : Yes(Bool.or(Bool.not(_), blank(c, k))); R.and_l(o1, Bool.and(o2, o3), ow)) : Yes(blank(c, k))}
      quiet_good(G.update(part, c, parts, t, i, w), i, c, w, k, g, hub_quiet(c, part, parts, t, i, w, k, g, y, cl, fl, z), e, h, z, y)
    case False{}:
      +o1 = {Bool.or(Bool.not(B.is_place(Some{i}, hub_of(k))), blank(c, k)) : Bool}
      +o2 = {Bool.or(Bool.not(B.is_place(Some{i}, left_of(k))), idle(c, g)) : Bool}
      +o3 = {Bool.or(Bool.not(B.is_place(Some{i}, right_of(k))), idle(c, g)) : Bool}
      +ow = {R.and_r(fine(Some{i}, c, k, g), Bool.and(o1, Bool.and(o2, o3)), h) : Yes(Bool.and(o1, Bool.and(o2, o3)))}
      +d = {two_of(Nat.is_eq(i, left_of(k)), Nat.is_eq(i, right_of(k)), Nat.is_eq(i, hub_of(k)), idle(c, g), e, n, R.and_r(o1, Bool.and(o2, o3), ow)) : Yes(idle(c, g))}
      %Equal.sym(G.Moved, G.update(part, c, parts, t, i, w), G.Moved{c, w}, idle_same(c, part, parts, t, i, w, g, d)) : Yes(ok(_, i, k, g))
      moved(c, w, i, k, g, y, h)

# Any update, in the zone or not.
def any_update(b: Bool, +part: Maybe<&2, G.Part>, +c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +e: {off(k, Some{i}) == b : Bool}, +lo: Yes(lone(parts, k)), +a: Yes(at(Some{i}, part, k)), +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g),
    +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts))) -> Yes(ok(G.update(part, c, parts, t, i, w), i, k, g)):
  match b:
    case True{}:
      update_good(part, c, parts, t, i, w, k, g, lo, e, (%e : Yes(Bool.or(Bool.not(_), avoids_at(part, k))); a), h, y)
    case False{}:
      inside(Nat.is_eq(i, hub_of(k)), part, c, parts, t, i, w, k, g, {==}, (%Equal.sym(Bool, off(k, Some{i}), False{}, e) : Yes(Bool.not(_)); {==}), h, y, cl, fl)

