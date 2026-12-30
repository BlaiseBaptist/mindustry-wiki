S='''
# ---- Any landing, with the flips named ----

def Landed(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> &d:Mo.Door -> (Mo.In(d, es) & ({Mo.takes(F.cells(b, z), item, d) == True{} : Bool} &
    {v == Mo.land(d, item, k, F.work_at(b, F.with_flips(g1, g2, z), todo)) : B.Work}))

def landed_at(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  i: Mo.In(d, es), tk: {Mo.takes(F.cells(b, z), item, d) == True{} : Bool}, +end: {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), ds)) : B.Work}, x: F.Turned(b, z, ds)) ->
    Landed(t, l, b, z, todo, k, item, es, v):
  (+g1, y) = x
  (+g2, +e) = y
  (g1, (g2, (d, (i, (tk,
    (%e : {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), _)) : B.Work}
     end))))))

def landed(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work,
  x: Mo.Landing(F.parts(t, l), k, item, es, F.work_at(b, z, todo), v)) -> Landed(t, l, b, z, todo, k, item, es, v):
  (+ds, x1) = x
  (+d, x2) = x1
  (fl, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  landed_at(t, l, b, z, todo, k, item, es, v, ds, d, i, tk, end, F.turned(t, l, b, z, ds, fl))

# ---- Silicon onto a belt ----

def alike(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case _ _:
      False{}

def exit_ok(e: M.Exit, +side: Bool) -> Bool:
  match e:
    case M.Into{k, s}:
      alike(s, side)
    case o:
      False{}

def lane_no(w: F.Who) -> Nat:
  F.half_at(F.half_of(w))

def silicon_part(p: B.Part, +w: F.Who, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> Bool:
  match p:
    case B.Oven{a, b, c, d}:
      True{}
    case B.Span{a, b, c, d, e}:
      closed(c, f)
    case B.Fixed{}:
      True{}
    case B.Track{a, armored, rot, d, e}:
      B.is_place(to, lane_no(w)) && (Bool.not(armored) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)))
    case o:
      False{}

def silicon_ok(+w: F.Who, e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, dir, f, None{}}:
      False{}
    case Mo.Door{+to, +dir, +f, Some{p}}:
      silicon_part(p, w, to, dir, f)

# A belt with one more item, behind the others.
def fuller(+s: F.Strip, +next: M.Load) -> F.Strip:
  F.Strip{next, F.s_low(s), 0n, Ent.added(F.s_due(s), 5n, 12n)}

def wakes(+s: F.Strip) -> Bool:
  Nat.is_eq(F.s_nap(s), 60n)

def Pushed(+w: F.Who, +s: F.Strip, +next: M.Load) -> Data:
  {M.push(F.s_load(s), M.Silicon{}, M.entry(F.side_of(w))) == Some{next} : Maybe<&2, M.Load>}

def my_lane(+w: F.Who, +z: F.Z) -> F.Strip:
  F.lane(F.half_of(w), z)

def SiliconIn(+w: F.Who, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &next:M.Load -> &g1:B.Sides -> &g2:B.Sides -> (Pushed(w, my_lane(w, z), next) &
    {v == F.work_at(b, F.set_lane(F.half_of(w), fuller(my_lane(w, z), next), F.with_flips(g1, g2, z)), M.wake(wakes(my_lane(w, z)), lane_no(w), todo)) : B.Work})

def Taken(+got: Maybe<&2, B.Cell>, +load: M.Load, +side: Bool, +low: U32) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both({M.push(load, M.Silicon{}, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>

def pushed(got: Maybe<&2, M.Load>, +low: U32, +h: {B.taken(B.belted(got, low)) == True{} : Bool}) ->
    Sigma<&2, &2, M.Load, +next => M.Both({got == Some{next} : Maybe<&2, M.Load>}, {B.belted(got, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>:
  match got:
    case None{}:
      Empty.absurd(Sigma<&2, &2, M.Load, +next => M.Both({None{} == Some{next} : Maybe<&2, M.Load>}, {B.belted(None{}, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>, A.false_true(h))
    case Some{+next}:
      (next, ({==}, {==}))

def belt_got(free: Bool, +load: M.Load, +side: Bool, +low: U32, +h: {B.taken(B.belt_in(free, load, M.Silicon{}, M.entry(side), low)) == True{} : Bool}) ->
    Taken(B.belt_in(free, load, M.Silicon{}, M.entry(side), low), load, side, low):
  match free:
    case False{}:
      Empty.absurd(Taken(None{}, load, side, low), A.false_true(h))
    case True{}:
      pushed(M.push(load, M.Silicon{}, M.entry(side)), low, h)

def track_got(e: M.Exit, armored: Bool, side: Bool, +belt: Bool, +load: M.Load, +low: U32, +ok: M.Yes(Bool.not(armored) && exit_ok(e, side)),
  +h: {B.taken(B.belt_take(e, armored, belt, load, M.Silicon{}, low)) == True{} : Bool}) -> Taken(B.belt_take(e, armored, belt, load, M.Silicon{}, low), load, side, low):
  match e armored side:
    case M.Into{k, True{}} False{} True{}:
      belt_got(M.open(low, True{}) && True{}, load, True{}, low, h)
    case M.Into{k, False{}} False{} False{}:
      belt_got(M.open(low, False{}) && True{}, load, False{}, low, h)
@@TRACKS@@

def place_is(to: Maybe<&2, Nat>, +k: Nat, +h: M.Yes(B.is_place(to, k))) -> {to == Some{k} : Maybe<&2, Nat>}:
  match to:
    case None{}:
      Empty.absurd({None{} == Some{k} : Maybe<&2, Nat>}, A.false_true(h))
    case Some{+x}:
      Equal.cong(Nat, Maybe<&2, Nat>, j => Some{j}, x, k, M.nat_sound(x, k, h))

def track_put(w: F.Who, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides,
  x: Taken(B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(my_lane(w, z)), M.Silicon{}, F.s_low(my_lane(w, z))), F.s_load(my_lane(w, z)), F.side_of(w), F.s_low(my_lane(w, z)))) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{Some{lane_no(w)}, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match w:
@@PUTS@@

def track_in(+w: F.Who, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides,
  +ok: M.Yes(B.is_place(to, lane_no(w)) && (Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  +e = {place_is(to, lane_no(w), M.left(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)), ok)) : {to == Some{lane_no(w)} : Maybe<&2, Nat>}}
  %Equal.sym(Maybe<&2, Nat>, to, Some{lane_no(w)}, e) : SiliconIn(w, b, z, todo, Mo.land(Mo.Door{_, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
  track_put(w, sp, ar, rot, fr, al, dir, f, b, z, todo, k, g1, g2,
    track_there(w, sp, ar, rot, fr, al, dir, f, b, z, M.right(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)), ok),
      (%e : {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{_, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}
        h)))

def silicon_door(+w: F.Who, d: Mo.Door, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +ok: M.Yes(silicon_ok(w, d)),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, d) == True{} : Bool}) -> SiliconIn(w, b, z, todo, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match d:
@@SDOORS@@

def pots_ok(w: F.Who, +t: M.Timing, +l: B.Luck) -> M.Yes(around(~(d => silicon_ok(w, d)), F.parts(t, l), F.who_at(w), M.Silicon{}, F.base_of(w))):
  match w:
    case F.A{}:
      {==}
    case F.C{}:
      {==}
    case F.D{}:
      {==}
    case F.E{}:
      {==}

def silicon_at(+w: F.Who, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, +ok: M.Yes(silicon_ok(w, d)),
  +tk: {Mo.takes(F.cells(b, z), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)) : B.Work}) -> SiliconIn(w, b, z, todo, v):
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : SiliconIn(w, b, z, todo, _)
  silicon_door(w, d, b, z, todo, k, g1, g2, ok, tk)

@@SLAND@@
# Nobody takes the silicon: the belt has no room.
def belt_full(w: F.Who, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +no: Mo.Nobody(F.near(l, F.who_at(w), F.base_of(w)), F.parts(t, l), F.cells(b, z), B.plain(F.who_at(w)), M.Silicon{})) ->
    {B.taken(B.belt_in(M.open(F.s_low(my_lane(w, z)), F.side_of(w)) && True{}, F.s_load(my_lane(w, z)), M.Silicon{}, M.entry(F.side_of(w)), F.s_low(my_lane(w, z)))) == False{} : Bool}:
  match w:
@@BFULL@@

# ---- Ore over a link, and ore into a link from outside ----

def up(+k: F.Tank) -> F.Tank:
  F.Tank{1n+F.k_n(k), F.k_take(k), F.k_turn(k), F.k_seen(k)}

def span_room(o: En.Ore, +n: Nat, +c: B.Cell, +u: Bool) -> Bool:
  match o:
    case En.Coal{}:
      Nat.is_lt(Nat.add(0n, Nat.add(n, 0n)), 10n) && u
    case En.Sand{}:
      Nat.is_lt(Nat.add(n, Nat.add(0n, 0n)), 10n) && u

def room_is(+n: Nat) -> {Nat.is_lt(Nat.add(n, 0n), 10n) && True{} == Nat.is_lt(n, 10n) : Bool}:
  %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {Nat.is_lt(_, 10n) && True{} == Nat.is_lt(n, 10n) : Bool}
  true_and(Nat.is_lt(n, 10n))

def true_and(b: Bool) -> {b && True{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def room_yes(+n: Nat, +c: B.Cell, +h: {B.taken(B.guard(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c)) == True{} : Bool}) -> {Nat.is_lt(Nat.add(n, 0n), 10n) && True{} == True{} : Bool}:
  yes_room(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c, h)

def room_le(+n: Nat, +e: {Nat.is_lt(Nat.add(n, 0n), 10n) && True{} == True{} : Bool}) -> T.Le(1n+n, 10n):
  A.succ_le_of_lt(n, 10n, (%room_is(n) : {_ == True{} : Bool}
    e))

def room_ten(+n: Nat, +c: B.Cell, +h: {B.taken(B.guard(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c)) == False{} : Bool}) -> T.Le(10n, n):
  ten(n, (%room_is(n) : {_ == False{} : Bool}
    no_room(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c, h)))

def link_door(+t: M.Timing, +l: B.Luck, +o: En.Ore) -> +List<Mo.Door>:
  Li.door(F.parts(t, l), F.link_no(o), F.end_at(o), Game.North{}, o)

def TailIn(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> (T.Le(1n+F.k_n(F.tail(o, z)), 10n) & {v == F.work_at(b, F.set_tail(o, up(F.tail(o, z)), F.with_flips(g1, g2, z)), todo) : B.Work})

def link_at(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, i: Mo.In(d, link_door(t, l, o))) ->
    {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool} -> TailIn(o, b, z, todo, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match o i:
@@LINKS@@

def link_put(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, x: Landed(t, l, b, z, todo, k, En.item(o), link_door(t, l, o), v)) -> TailIn(o, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  %Equal.sym(B.Work, v, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : TailIn(o, b, z, todo, _)
  link_at(o, t, l, b, z, todo, k, g1, g2, d, i)(tk)

law link_lands:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +v: B.Work
  for x: Mo.Landing(F.parts(t, l), k, En.item(o), link_door(t, l, o), F.work_at(b, z, todo), v)
  TailIn(o, b, z, todo, v)

def link_lands(o, t, l, b, z, todo, k, v, x):
  link_put(o, t, l, b, z, todo, k, v, landed(t, l, b, z, todo, k, En.item(o), link_door(t, l, o), v, x))

def link_full(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +h: {Mo.any(link_door(t, l, o), F.cells(b, z), En.item(o)) == False{} : Bool}) -> T.Le(10n, F.k_n(F.tail(o, z))):
  match o:
@@LFULL@@

def back_of(o: En.Ore) -> Nat:
  match o:
    case En.Coal{}:
      13n
    case En.Sand{}:
      14n

def in_door(+t: M.Timing, +l: B.Luck, +o: En.Ore) -> +List<Mo.Door>:
  Mo.outs(3n, F.parts(t, l), Some{F.link_no(o)}, B.part_at(F.parts(t, l), Some{F.link_no(o)}), Game.North{}, B.supply(back_of(o)), En.item(o))

def HeadIn(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> (T.Le(1n+F.k_n(F.head(o, z)), 10n) & {v == F.work_at(b, F.set_head(o, up(F.head(o, z)), F.with_flips(g1, g2, z)), todo) : B.Work})

def in_at(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, i: Mo.In(d, in_door(t, l, o))) ->
    {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool} -> HeadIn(o, b, z, todo, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match o i:
@@INS@@

def in_put(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, x: Landed(t, l, b, z, todo, k, En.item(o), in_door(t, l, o), v)) -> HeadIn(o, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  %Equal.sym(B.Work, v, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : HeadIn(o, b, z, todo, _)
  in_at(o, t, l, b, z, todo, k, g1, g2, d, i)(tk)

def in_full(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +h: {Mo.any(in_door(t, l, o), F.cells(b, z), En.item(o)) == False{} : Bool}) -> T.Le(10n, F.k_n(F.head(o, z))):
  match o:
@@IFULL@@

# One item offered to a link from outside.
def Offered(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +got: Maybe<&2, B.Work>) -> Type:
  ({got == None{} : Maybe<&2, B.Work>} & T.Le(10n, F.k_n(F.head(o, z)))) | (&v:B.Work -> ({got == Some{v} : Maybe<&2, B.Work>} & HeadIn(o, b, z, todo, v)))

law offered_is:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  Offered(o, b, z, todo, B.give(F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(back_of(o)), En.item(o), F.work_at(b, z, todo)))

def offered_go(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +got: Maybe<&2, B.Work>,
  g: Mo.Given(F.parts(t, l), k, En.item(o), in_door(t, l, o), F.work_at(b, z, todo), got)) -> Offered(o, b, z, todo, got):
  match g:
    case Inl{x}:
      (e, no) = x
      Inl{(e, in_full(o, t, l, b, z, no))}
    case Inr{x}:
      (+v, y) = x
      (e, m) = y
      Inr{(v, (e, in_put(o, t, l, b, z, todo, k, v, landed(t, l, b, z, todo, k, En.item(o), in_door(t, l, o), v, m))))}

def offered_is(o, t, l, b, z, todo, k):
  offered_go(o, t, l, b, z, todo, k, B.give(F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(back_of(o)), En.item(o), F.work_at(b, z, todo)),
    Mo.give_is(F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(back_of(o)), En.item(o), F.work_at(b, z, todo), F.valves(t, l, b, z)))

# ---- Silicon off a belt, into the sink ----

def rot_of(h: F.Half) -> Game.Rot:
  match h:
    case F.West{}:
      Game.West{}
    case F.East{}:
      Game.East{}

def sink_of(h: F.Half) -> Nat:
  match h:
    case F.West{}:
      15n
    case F.East{}:
      16n

def belt_site(+t: M.Timing, +l: B.Luck, +h: F.Half, +k: B.Tick) -> Dr.Site:
  Dr.Site{F.parts(t, l), k, F.half_at(h), Some{sink_of(h)}, rot_of(h), M.Silicon{}}

def Sold(+b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> {v == F.work_at(b, F.with_sold(1n+F.z_sold(z), F.with_flips(g1, g2, z)), todo) : B.Work}

def sold_at(h: F.Half, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, i: Mo.In(d, Dr.doors(belt_site(t, l, h, k)))) ->
    Sold(b, z, todo, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match h i:
@@SINKS@@

def sold_put(+h: F.Half, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work,
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Dr.doors(belt_site(t, l, h, k)), v)) -> Sold(b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : Sold(b, z, todo, _)
  sold_at(h, t, l, b, z, todo, k, g1, g2, d, i)

law sold_lands:
  for +h: F.Half
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +v: B.Work
  for x: Dr.Passes(belt_site(t, l, h, k), F.work_at(b, z, todo), v)
  Sold(b, z, todo, v)

def sold_lands(h, t, l, b, z, todo, k, v, x):
  sold_put(h, t, l, b, z, todo, k, v, landed(t, l, b, z, todo, k, M.Silicon{}, Dr.doors(belt_site(t, l, h, k)), v, x))

# The sink never refuses.
def never_stuck(h: F.Half, +t: M.Timing, +l: B.Luck, +k: B.Tick, +cells: +List<B.Cell>, +no: {Mo.any(Dr.doors(belt_site(t, l, h, k)), cells, M.Silicon{}) == False{} : Bool}) -> Empty:
  match h:
    case F.West{}:
      A.true_false(no)
    case F.East{}:
      A.true_false(no)
'''
exec(open('/root/w/gen/moves.py').read().split("S='''")[0])
C=[(a,args(b)) for a,b in re.findall(r'^  (\w+)\{(.*)\}',cs.group(1),re.M)]
who=['A','C','D','E']; pf={'A':'a','C':'c','D':'d','E':'e'}
half={'A':'h1','C':'h1','D':'h2','E':'h2'}; hn={'A':8,'C':8,'D':9,'E':9}
import itertools
tr=''
for sd in ('True','False'):
    for ar in ('True','False'):
        for ex in ('M.Into{k, True{}}','M.Into{k, False{}}','M.Wall{}'):
            if ar=='False' and ex==f'M.Into{{k, {sd}{{}}}}': continue
            tr+=f'    case {ex} {ar}{{}} {sd}{{}}:\n      A.X\n'
exits=re.search(r'type Exit is Data:\n((?:  .*\n)+)',open('model/Machine.bend').read()).group(1)
EX=[(a,b) for a,b in re.findall(r'^  (\w+)(?:\{(.*)\})?',exits,re.M)]
tr=''
for ex,ag in EX:
    n=args(ag)
    if ex=='Into':
        pats=['M.Into{+k, True{}}','M.Into{+k, False{}}']
    else: pats=[f"M.{ex}{{{', '.join(f'+y{i}' for i in range(n))}}}"]
    for pt in pats:
        for ar in ('True','False'):
            for sd in ('True','False'):
                if ar=='False' and pt==f'M.Into{{+k, {sd}{{}}}}': continue
                e=pt.replace('+','')
                tr+=f'    case {pt} {ar}{{}} {sd}{{}}:\n      Empty.absurd(Taken(B.belt_take({e}, {ar}{{}}, belt, load, M.Silicon{{}}, low), load, {sd}{{}}, low), A.false_true(ok))\n'
S=S.replace('@@TRACKS@@\n',tr)
pu=''
for w in who:
    L=f'F.z_{half[w]}(z)'
    bt=f'B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load({L}), M.Silicon{{}}, F.s_low({L}))'
    pu+=f'''    case F.{w}{{}}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g1, (g2, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, {bt}, Some{{B.Belt{{next, F.s_low({L}), 0n}}}}, es) :
           {{B.stored(_, Nat.is_eq(F.s_nap({L}), 60n), Some{{{hn[w]}n}}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
             F.work_at(b, F.set_lane(F.half_of(F.{w}{{}}), fuller({L}, next), F.with_flips(g1, g2, z)), M.wake(wakes({L}), {hn[w]}n, todo)) : B.Work}}
         {{==}})))))
'''
S=S.replace('@@PUTS@@\n',pu)
th='''def track_there(w: F.Who, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z,
  +ok: M.Yes(Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{Some{lane_no(w)}, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    Taken(B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(my_lane(w, z)), M.Silicon{}, F.s_low(my_lane(w, z))), F.s_load(my_lane(w, z)), F.side_of(w), F.s_low(my_lane(w, z))):
  match w:
'''
for w in who:
    L=f'F.z_{half[w]}(z)'
    th+=f'    case F.{w}{{}}:\n      track_got(M.meet(0n, dir, rot), ar, F.side_of(F.{w}{{}}), B.belt_of(f), F.s_load({L}), F.s_low({L}), ok, h)\n'
S=S.replace('def track_in(',th+'\ndef track_in(')
def absd(pt,e,pr): return f'    case Mo.Door{{+to, +dir, +f, {pt}}}:\n      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{{to, dir, f, {e}}}, M.Silicon{{}}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), {pr})\n'
sd=absd('None{}','None{}','A.false_true(ok)')
for p in P:
    if p[0]=='Track':
        sd+=f'    case Mo.Door{{+to, +dir, +f, Some{{{pat(p)}}}}}:\n      track_in(w, y0, y1, y2, y3, y4, to, dir, f, b, z, todo, k, g1, g2, ok, h)\n'; continue
    pr='A.false_true(ok)'
    if p[0]=='Span': pr='span_door(y2, y0, y1, y3, y4, B.cell_at(F.cells(b, z), to), dir, f, M.Silicon{}, ok, h)'
    if p[0]=='Fixed': pr='A.false_true(h)'
    if p[0]=='Oven': pr='oven_shut(B.cell_at(F.cells(b, z), to), y0, y1, y2, y3, dir, f, h)'
    sd+=absd(f'Some{{{pat(p)}}}',f'Some{{{pat(p,"")}}}',pr)
S=S.replace('@@SDOORS@@\n',sd)
os='def oven_shut(c: Maybe<&2, B.Cell>, +on: Bool, +g: U32, +u: U32, +nr: +List<B.Way>, +dir: Game.Rot, +f: B.From, h: {B.taken(B.take(Some{B.Oven{on, g, u, nr}}, c, dir, f, M.Silicon{}, False{})) == True{} : Bool}) -> Empty:\n  match c:\n    case None{}:\n      A.false_true(h)\n'
for c in C: os+=f"    case Some{{{pat(c,'')}}}:\n      A.false_true(h)\n"
S=S.replace('def silicon_door(',os+'\ndef silicon_door(')
sl='''law silicon_lands:
  for w: F.Who
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +y: B.Way
  for +v: B.Work
  for n: Mo.Near(y, F.near(l, F.who_at(w), F.base_of(w)))
  for x: Mo.Landing(F.parts(t, l), k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(F.who_at(w)), M.Silicon{}, y), F.work_at(b, z, todo), v)
  SiliconIn(w, b, z, todo, v)

'''
# template args can't be variables: one copy per smelter
for w in who:
    sl+=f'''def lands_{w.lower()}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, F.near(l, {who.index(w)}n, F.base_{w.lower()}())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{{}}, Mo.beyond(F.parts(t, l), B.plain({who.index(w)}n), M.Silicon{{}}, y), v)) -> SiliconIn(F.{w}{{}}, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(F.{w}{{}}, b, z, todo, k, v, g1, g2, d,
    every_in(~(e => silicon_ok(F.{w}{{}}, e)), Mo.beyond(F.parts(t, l), B.plain({who.index(w)}n), M.Silicon{{}}, y), d, i,
      around_near(~(e => silicon_ok(F.{w}{{}}, e)), F.parts(t, l), {who.index(w)}n, M.Silicon{{}}, F.base_{w.lower()}(), y, out_ways(l, {who.index(w)}n, F.base_{w.lower()}(), y, n), {{==}})), tk, end)

'''
sl+='def silicon_lands(w, t, l, b, z, todo, k, y, v, n, x):\n  match w:\n'
for i,w in enumerate(who):
    sl+=f'    case F.{w}{{}}:\n      lands_{w.lower()}(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{{}}, Mo.beyond(F.parts(t, l), B.plain({i}n), M.Silicon{{}}, y), v, x))\n'
S=S.replace('@@SLAND@@',sl)
a=S.index('def pots_ok('); e=S.index('def silicon_at('); S=S[:a]+S[e:]
bf=''
bw={'A':'North','C':'West','D':'North','E':'East'}
for i,w in enumerate(who):
    L=f'F.z_{half[w]}(z)'
    way=f'B.Way{{{hn[w]}n, Game.{bw[w]}{{}}}}'; base=f'F.base_{w.lower()}()'
    bf+=f'''    case F.{w}{{}}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low({L}), F.side_of(F.{w}{{}})) && True{{}}, F.s_load({L}), M.Silicon{{}}, M.entry(F.side_of(F.{w}{{}})), F.s_low({L}))), False{{}},
        not_way(t, l, b, z, {i}n, M.Silicon{{}}, {hn[w]}n, Game.{bw[w]}{{}},
          Lu.not_one({way}, F.near(l, {i}n, {base}), F.parts(t, l), F.cells(b, z), B.plain({i}n), M.Silicon{{}}, in_ways(l, {i}n, {base}, {way}, Inr{{Inr{{Inr{{Inl{{{{==}}}}}}}}}}), no)))
'''
S=S.replace('@@BFULL@@\n',bf)
def tank(kind,get,setr,door,res,num):
    out=''
    for o,fl in (('Coal','p' if kind=='tail' else 'x'),('Sand','q' if kind=='tail' else 'y')):
        n=f'F.k_n(F.z_{fl}(z))'
        cell=(f'F.end_cell(En.{o}{{}}, up(F.z_{fl}(z)))' if kind=='tail' else f'F.link_cell(En.{o}{{}}, b, up(F.z_{fl}(z)))')
        room=f'Nat.is_lt(Nat.add({n}, 0n), 10n) && True{{}}'
        out+=f'''    case En.{o}{{}} Inl{{q}}:
      %q : {{Mo.takes(F.cells(b, z), M.{o}{{}}, _) == True{{}} : Bool}} -> {res}(En.{o}{{}}, b, z, todo, Mo.land(_, M.{o}{{}}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (+tk => {{(g1, (g2, (room_le({n}, room_yes({n}, {cell}, tk)),
        (%Equal.sym(Bool, {room}, True{{}}, room_yes({n}, {cell}, tk)) : {{B.stored(B.guard(_, {cell}), False{{}}, Some{{{num[o]}n}}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.{setr}(En.{o}{{}}, up(F.z_{fl}(z)), F.with_flips(g1, g2, z)), todo) : B.Work}}
         {{==}})))) : {res}(En.{o}{{}}, b, z, todo, B.stored(B.guard({room}, {cell}), False{{}}, Some{{{num[o]}n}}, F.work_at(b, F.with_flips(g1, g2, z), todo)))}})
    case En.{o}{{}} Inr{{q}}:
      Empty.absurd({{Mo.takes(F.cells(b, z), M.{o}{{}}, d) == True{{}} : Bool}} -> {res}(En.{o}{{}}, b, z, todo, Mo.land(d, M.{o}{{}}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)
'''
    fl_=''
    for o,fl in (('Coal','p' if kind=='tail' else 'x'),('Sand','q' if kind=='tail' else 'y')):
        n=f'F.k_n(F.z_{fl}(z))'
        cell=(f'F.end_cell(En.{o}{{}}, up(F.z_{fl}(z)))' if kind=='tail' else f'F.link_cell(En.{o}{{}}, b, up(F.z_{fl}(z)))')
        room=f'Nat.is_lt(Nat.add({n}, 0n), 10n) && True{{}}'
        fl_+=f'    case En.{o}{{}}:\n      room_ten({n}, {cell}, or_no_l(B.taken(B.guard({room}, {cell})), False{{}}, h))\n'
    return out,fl_
a,b_=tank('tail','','set_tail','','TailIn',{'Coal':4,'Sand':5}); S=S.replace('@@LINKS@@\n',a).replace('@@LFULL@@\n',b_)
a,b_=tank('head','','set_head','','HeadIn',{'Coal':11,'Sand':12}); S=S.replace('@@INS@@\n',a).replace('@@IFULL@@\n',b_)
si=''
for h in ('West','East'):
    si+=f'''    case F.{h}{{}} Inl{{q}}:
      %q : Sold(b, z, todo, Mo.land(_, M.Silicon{{}}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (g1, (g2, {{==}}))
    case F.{h}{{}} Inr{{q}}:
      Empty.absurd(Sold(b, z, todo, Mo.land(d, M.Silicon{{}}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)
'''
S=S.replace('@@SINKS@@\n',si)
# drop unused, reorder
a=S.index('def span_room('); e=S.index('def room_is('); S=S[:a]+S[e:]
a=S.index('def room_is('); c=S.index('def true_and('); e=S.index('def room_yes('); S=S[:a]+S[c:e]+S[a:c]+S[e:]
open('model/FourMoves.bend','a').write(S)
