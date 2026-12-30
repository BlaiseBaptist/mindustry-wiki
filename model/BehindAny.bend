import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Repeat.bend as Rep
import ./Table.bend as Tb
import ./Timing.bend as T

# What Behind.bend does for a steady supply, for any arrivals that keep the
# guarantee (AnySupply.Fair): from facts about one tick to AnyUp.AnyUp.
#
# For a print with one coal inlet and then one sand inlet. In a tick each brings
# an item or none (a, b). What it owes is kept beside the state (Owing), and all a
# tick's proof has to know of the guarantee is that no inlet owes a whole item.
#
# lag_by: the counting law. lag_items: the same, for stock counted in whole
# smelter-ticks; the parts of an item an inlet owes are added here. sells_any:
# the silicon. up_by: from both to AnyUp(p, top).

# ---- One tick ----

# What the two inlets owe, in parts of an item: AnySupply.owed.
type Owing is Data:
  Owing{coal: Nat, sand: Nat}

def coal_of(o: Owing) -> Nat:
  match o:
    case Owing{c, s}:
      c

def sand_of(o: Owing) -> Nat:
  match o:
    case Owing{c, s}:
      s

# Five items wait at inlet i.
def full_at(i: Nat, s: B.State) -> Bool:
  Nat.is_le(5n, S.nth_nat(S.levels_of(s), i))

# s: the state after the tick. a, b: whether coal and sand came in it.
def owing(+gc: R.Rate, +gd: R.Rate, +a: Bool, +b: Bool, +o: Owing, +s: B.State) -> Owing:
  Owing{S.owed(full_at(0n, s), gc, a, coal_of(o)), S.owed(full_at(1n, s), gd, b, sand_of(o))}

# No inlet owes a whole item.
def Light(+gc: R.Rate, +gd: R.Rate, +o: Owing) -> Data:
  M.Both(T.Le(coal_of(o), S.part_max(gc)), T.Le(sand_of(o), S.part_max(gd)))

# The print at the start of a tick in which coal comes if a, and sand if b.
def fed(+m: B.Plant, +a: Bool, +b: Bool, +s: B.State) -> B.Live:
  S.fed(m, S.Haul{[a, b]}, s)

# The state after the tick that starts at x.
def then(x: B.Live) -> B.State:
  B.live_state(B.step(x))

# ---- Arrivals ----

# The guarantee as the running count, for both inlets, with o owed at the start.
def Settled(+gc: R.Rate, +gd: R.Rate, +w: +List<S.Haul>, +m: B.Plant, +o: Owing, +s: B.State) -> Data:
  M.Both(M.Yes(S.settles(S.seen(w, 0n, m, s), gc, coal_of(o))), M.Yes(S.settles(S.seen(w, 1n, m, s), gd, sand_of(o))))

def none() -> Owing:
  Owing{0n, 0n}

# A proof of Fair can be used only once, so it is used on the inlet that fails.
def settled_by(+gc: R.Rate, +gd: R.Rate, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, x: Bool, y: Bool,
  +ex: {S.settles(S.seen(w, 0n, m, s), gc, 0n) == x : Bool}, +ey: {S.settles(S.seen(w, 1n, m, s), gd, 0n) == y : Bool},
  h: S.Fair([gc, gd], w, m, s)) -> M.Both(M.Yes(x), M.Yes(y)):
  match x y:
    case True{} True{}:
      ({==}, {==})
    case False{} z:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(z)), M.clash(S.enough_settled(gc, S.seen(w, 0n, m, s), False{}, ex, h(0n))))
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), M.clash(S.enough_settled(gd, S.seen(w, 1n, m, s), False{}, ey, h(1n))))

def fair_settled(+gc: R.Rate, +gd: R.Rate, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, h: S.Fair([gc, gd], w, m, s)) ->
    Settled(gc, gd, w, m, none(), s):
  settled_by(gc, gd, w, m, s, S.settles(S.seen(w, 0n, m, s), gc, 0n), S.settles(S.seen(w, 1n, m, s), gd, 0n), {==}, {==}, h)

# The plant has no third inlet.
def Two(m: B.Plant) -> Data:
  match m:
    case B.Plant{parts, feeds}:
      M.Yes(Nat.is_le(List.length(&2, B.Feed, feeds), 2n))

def came(+i: Nat, h: S.Haul) -> Bool:
  S.nth_bool(S.brings_of(h), i)

def loaded_two(fs: +List<B.Feed>, bs: +List<Bool>, +ok: M.Yes(Nat.is_le(List.length(&2, B.Feed, fs), 2n))) ->
    {S.loaded(fs, [S.nth_bool(bs, 0n), S.nth_bool(bs, 1n)]) == S.loaded(fs, bs) : +List<B.Feed>}:
  match fs bs:
    case Nil{} b:
      {==}
    case Con{B.Feed{e, d, k, i, r}, Nil{}} Nil{}:
      {==}
    case Con{B.Feed{e, d, k, i, r}, Nil{}} Con{x, t}:
      {==}
    case Con{B.Feed{e, d, k, i, r}, Con{B.Feed{e2, d2, k2, i2, r2}, Nil{}}} Nil{}:
      {==}
    case Con{B.Feed{e, d, k, i, r}, Con{B.Feed{e2, d2, k2, i2, r2}, Nil{}}} Con{x, Nil{}}:
      {==}
    case Con{B.Feed{e, d, k, i, r}, Con{B.Feed{e2, d2, k2, i2, r2}, Nil{}}} Con{x, Con{y, t}}:
      {==}
    case Con{+f, Con{+g, Con{+j, +t}}} +b:
      Empty.absurd({S.loaded(f <> (g <> (j <> t)), [S.nth_bool(b, 0n), S.nth_bool(b, 1n)]) == S.loaded(f <> (g <> (j <> t)), b) : +List<B.Feed>}, A.false_true(ok))

# Nothing else of a haul counts.
def fed_two(m: B.Plant, h: S.Haul, +s: B.State, +two: Two(m)) -> {fed(m, came(0n, h), came(1n, h), s) == S.fed(m, h, s) : B.Live}:
  match m h:
    case B.Plant{+parts, +feeds} S.Haul{+bs}:
      Equal.cong(+List<B.Feed>, B.Live, z => B.Live{B.Plant{parts, z}, s}, S.loaded(feeds, [S.nth_bool(bs, 0n), S.nth_bool(bs, 1n)]), S.loaded(feeds, bs),
        loaded_two(feeds, bs, two))

# ---- Behind and Sells, for any arrivals ----

# In t ticks owed / per * t are asked. The work done is never more than most / per
# short of it, whatever came.
def BehindAny(~work: B.Live -> Nat, +owed: Nat, +per: Nat, +most: Nat, +gc: R.Rate, +gd: R.Rate, x: B.Live) -> Type:
  match x:
    case B.Live{+m, +s}:
      @+w:+List<S.Haul> -> @+ok:Settled(gc, gd, w, m, none(), s) ->
        T.Le(Nat.mul(owed, S.ticks(w)), Nat.add(Nat.mul(per, S.gained(~work, w, m, s)), most))

# The silicon of all the work done, but for what stays in the print.
def SellsAny(~work: B.Live -> Nat, ~silicon: B.Live -> Nat, +kept: Nat, +gc: R.Rate, +gd: R.Rate, x: B.Live) -> Type:
  match x:
    case B.Live{+m, +s}:
      @+w:+List<S.Haul> -> @+ok:Settled(gc, gd, w, m, none(), s) ->
        T.Le(S.gained(~work, w, m, s), Nat.add(Nat.mul(40n, S.gained(~silicon, w, m, s)), kept))

# ---- The counting law ----
#
# E holds what stays fixed (the rates, the luck), G what the proof keeps beside
# the state (a ghost; it may be a short copy of the state).

# What a tick has to show; x is the print at its start, with its items.
def Turn(~work: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~coal: E -> G -> Owing -> B.State -> Nat, ~sand: E -> G -> Owing -> B.State -> Nat, ~owed: E -> Nat, ~per: E -> Nat,
  ~coal_full: E -> Nat, ~sand_full: E -> Nat, +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +x: B.Live) -> Type:
  &h:G -> (Inv(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)) &
    (H.Line(coal(e, g, o, s), coal(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)), owed(e), Nat.mul(per(e), work(x)), coal_full(e)) &
      (H.Line(sand(e, g, o, s), sand(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)), owed(e), Nat.mul(per(e), work(x)), sand_full(e)) &
        H.Reason(owed(e), Nat.mul(per(e), work(x)), coal(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)), coal_full(e),
          sand(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)), sand_full(e)))))

law lag_by:
  for ~work: B.Live -> Nat
  for ~E: Data
  for ~G: Data
  for ~plant: E -> B.Plant
  for ~gc: E -> R.Rate
  for ~gd: E -> R.Rate
  for ~Inv: E -> G -> Owing -> B.State -> Data
  for ~coal: E -> G -> Owing -> B.State -> Nat
  for ~sand: E -> G -> Owing -> B.State -> Nat
  for ~owed: E -> Nat
  for ~per: E -> Nat
  for ~coal_full: E -> Nat
  for ~sand_full: E -> Nat
  for ~most: E -> Nat
  for ~two: @+e:E -> Two(plant(e))
  for ~turn: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> @+was:Light(gc(e), gd(e), o) -> @+a:Bool -> @+b:Bool ->
    @+now:Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(fed(plant(e), a, b, s)))) ->
      Turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, fed(plant(e), a, b, s))
  for ~coal_fits: @+e:E -> T.Le(coal_full(e), most(e))
  for ~sand_fits: @+e:E -> T.Le(sand_full(e), most(e))
  for +e: E
  for +g: G
  for +s: B.State
  for +i: Inv(e, g, none(), s)
  BehindAny(~work, owed(e), per(e), most(e), gc(e), gd(e), B.Live{plant(e), s})

# The first tick of the count, and the rest.
def light_now(+gc: R.Rate, +gd: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +m: B.Plant, +o: Owing, +s: B.State, +ok: Settled(gc, gd, h <> rest, m, o, s)) ->
    Light(gc, gd, owing(gc, gd, came(0n, h), came(1n, h), o, then(S.fed(m, h, s)))):
  (x, y) = ok
  +z = {then(S.fed(m, h, s)) : B.State}
  +q = {owing(gc, gd, came(0n, h), came(1n, h), o, z) : Owing}
  (M.left(Nat.is_le(coal_of(q), S.part_max(gc)), S.settles(S.seen(rest, 0n, m, z), gc, coal_of(q)), x),
    M.left(Nat.is_le(sand_of(q), S.part_max(gd)), S.settles(S.seen(rest, 1n, m, z), gd, sand_of(q)), y))

def light_later(+gc: R.Rate, +gd: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +m: B.Plant, +o: Owing, +s: B.State, +ok: Settled(gc, gd, h <> rest, m, o, s)) ->
    Settled(gc, gd, rest, m, owing(gc, gd, came(0n, h), came(1n, h), o, then(S.fed(m, h, s))), then(S.fed(m, h, s))):
  (x, y) = ok
  +z = {then(S.fed(m, h, s)) : B.State}
  +q = {owing(gc, gd, came(0n, h), came(1n, h), o, z) : Owing}
  (M.right(Nat.is_le(coal_of(q), S.part_max(gc)), S.settles(S.seen(rest, 0n, m, z), gc, coal_of(q)), x),
    M.right(Nat.is_le(sand_of(q), S.part_max(gd)), S.settles(S.seen(rest, 1n, m, z), gd, sand_of(q)), y))

def light_none(+gc: R.Rate, +gd: R.Rate) -> Light(gc, gd, none()):
  (A.zero_le(S.part_max(gc)), A.zero_le(S.part_max(gd)))

def no_ticks(+owed: Nat, +per: Nat, +most: Nat, +d: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, lag: H.Lag(d, coal, cf, sand, sf, most)) ->
    T.Le(Nat.add(Nat.mul(owed, 0n), d), Nat.add(Nat.mul(per, 0n), most)):
  %Equal.sym(Nat, Nat.mul(owed, 0n), 0n, A.mul_zero(owed)) : T.Le(Nat.add(_, d), Nat.add(Nat.mul(per, 0n), most))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [d, Nat.mul(per, 0n), most],
    (M.fst(T.Le(d, most), M.Both(T.Le(Nat.add(d, cf), Nat.add(coal, most)), T.Le(Nat.add(d, sf), Nat.add(sand, most))), lag), Unit{}), {==})

def carry(-P: B.Live -> Type, -y: B.Live, -x: B.Live, same: {y == x : B.Live}, t: P(y)) -> P(x):
  %same : P(_)
  t

# The same facts about an equal start of the tick.
def light_at(+gc: R.Rate, +gd: R.Rate, +a: Bool, +b: Bool, +o: Owing, +y: B.Live, +x: B.Live, same: {y == x : B.Live}, light: Light(gc, gd, owing(gc, gd, a, b, o, then(x)))) ->
    Light(gc, gd, owing(gc, gd, a, b, o, then(y))):
  %Equal.sym(B.Live, y, x, same) : Light(gc, gd, owing(gc, gd, a, b, o, then(_)))
  light

def turn_at(~work: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~coal: E -> G -> Owing -> B.State -> Nat, ~sand: E -> G -> Owing -> B.State -> Nat, ~owed: E -> Nat, ~per: E -> Nat,
  ~coal_full: E -> Nat, ~sand_full: E -> Nat, +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +y: B.Live, +x: B.Live, same: {y == x : B.Live},
  now: Turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, y)) ->
    Turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, x):
  carry(z => Turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, z), y, x, same, now)

def climb_turn(~work: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~coal: E -> G -> Owing -> B.State -> Nat, ~sand: E -> G -> Owing -> B.State -> Nat, ~owed: E -> Nat, ~per: E -> Nat,
  ~coal_full: E -> Nat, ~sand_full: E -> Nat, ~most: E -> Nat,
  +t: Nat, +r: Nat, +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +x: B.Live, +d: Nat,
  +lag: H.Lag(d, coal(e, g, o, s), coal_full(e), sand(e, g, o, s), sand_full(e), most(e)),
  +fc: T.Le(coal_full(e), most(e)), +fs: T.Le(sand_full(e), most(e)),
  now: Turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, x),
  more: @+h:G -> @+i:Inv(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)) -> @+f:Nat ->
    @+l:H.Lag(f, coal(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)), coal_full(e), sand(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)), sand_full(e), most(e)) ->
      T.Le(Nat.add(Nat.mul(owed(e), t), f), Nat.add(Nat.mul(per(e), r), most(e)))) ->
    T.Le(Nat.add(Nat.mul(owed(e), 1n+t), d), Nat.add(Nat.mul(per(e), Nat.add(work(x), r)), most(e))):
  (+h, r1) = now
  (i, r2) = r1
  (lc, r3) = r2
  (ls, why) = r3
  +o2 = {owing(gc(e), gd(e), a, b, o, then(x)) : Owing}
  H.climb_go(t, owed(e), per(e), work(x), r, most(e), d,
    coal(e, h, o2, then(x)), coal_full(e), sand(e, h, o2, then(x)), sand_full(e),
    H.tick_on(owed(e), Nat.mul(per(e), work(x)), coal(e, g, o, s), coal(e, h, o2, then(x)), coal_full(e),
      sand(e, g, o, s), sand(e, h, o2, then(x)), sand_full(e), most(e), d, lag, fc, fs, lc, ls, why,
      A.le_or_gt(Nat.mul(per(e), work(x)), Nat.add(d, owed(e)))),
    more(h, i))

def climb(~work: B.Live -> Nat, ~E: Data, ~G: Data, ~plant: E -> B.Plant, ~gc: E -> R.Rate, ~gd: E -> R.Rate,
  ~Inv: E -> G -> Owing -> B.State -> Data, ~coal: E -> G -> Owing -> B.State -> Nat, ~sand: E -> G -> Owing -> B.State -> Nat,
  ~owed: E -> Nat, ~per: E -> Nat, ~coal_full: E -> Nat, ~sand_full: E -> Nat, ~most: E -> Nat,
  ~two: @+e:E -> Two(plant(e)),
  ~turn: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> @+was:Light(gc(e), gd(e), o) -> @+a:Bool -> @+b:Bool ->
    @+now:Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(fed(plant(e), a, b, s)))) ->
      Turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, fed(plant(e), a, b, s)),
  ~coal_fits: @+e:E -> T.Le(coal_full(e), most(e)), ~sand_fits: @+e:E -> T.Le(sand_full(e), most(e)),
  w: +List<S.Haul>, +e: E, +g: G, +o: Owing, +s: B.State, +i: Inv(e, g, o, s), +was: Light(gc(e), gd(e), o),
  +ok: Settled(gc(e), gd(e), w, plant(e), o, s), +d: Nat,
  +lag: H.Lag(d, coal(e, g, o, s), coal_full(e), sand(e, g, o, s), sand_full(e), most(e))) ->
    T.Le(Nat.add(Nat.mul(owed(e), S.ticks(w)), d), Nat.add(Nat.mul(per(e), S.gained(~work, w, plant(e), s)), most(e))):
  match w:
    case Nil{}:
      no_ticks(owed(e), per(e), most(e), d, coal(e, g, o, s), coal_full(e), sand(e, g, o, s), sand_full(e), lag)
    case Con{+h, +rest}:
      +m = {plant(e) : B.Plant}
      +a = {came(0n, h) : Bool}
      +b = {came(1n, h) : Bool}
      +x = {S.fed(m, h, s) : B.Live}
      +same = {fed_two(m, h, s, two(e)) : {fed(m, a, b, s) == x : B.Live}}
      +light = {light_now(gc(e), gd(e), h, rest, m, o, s, ok) : Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(x)))}
      climb_turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, ~most,
        S.ticks(rest), S.gained(~work, rest, m, then(x)), e, g, o, s, a, b, x, d, lag, coal_fits(e), sand_fits(e),
        turn_at(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, fed(m, a, b, s), x, same,
          turn(e, g, o, s, i, was, a, b, light_at(gc(e), gd(e), a, b, o, fed(m, a, b, s), x, same, light))),
        +k => +j => +f => +l => climb(~work, ~E, ~G, ~plant, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, ~most, ~two, ~turn, ~coal_fits, ~sand_fits,
          rest, e, k, owing(gc(e), gd(e), a, b, o, then(x)), then(x), j, light, light_later(gc(e), gd(e), h, rest, m, o, s, ok), f, l))

def lag_by(work, E, G, plant, gc, gd, Inv, coal, sand, owed, per, coal_full, sand_full, most, two, turn, coal_fits, sand_fits, e, g, s, i):
  +w => +ok =>
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}],
      [Nat.mul(owed(e), S.ticks(w)), Nat.mul(per(e), S.gained(~work, w, plant(e), s)), most(e)],
      (climb(~work, ~E, ~G, ~plant, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, ~most, ~two, ~turn, ~coal_fits, ~sand_fits,
        w, e, g, none(), s, i, light_none(gc(e), gd(e)), ok, 0n,
        H.even(coal(e, g, none(), s), coal_full(e), sand(e, g, none(), s), sand_full(e), most(e), coal_fits(e), sand_fits(e))), Unit{}),
      {==})

# ---- Stock counted in whole smelter-ticks ----
#
# A coal is 40 smelter-ticks of work, a sand 20. A print counts the work it holds
# as coal and as sand, whole numbers. What an inlet owes is added here: one part
# of an item that is owed stands for as much work as if it had come.

def worth(+came: Bool, +v: Nat) -> Nat:
  match came:
    case True{}:
      v
    case False{}:
      0n

# h, h2: the work held before and after the tick, v what an item is worth, came
# whether one came, full whether five items wait after the tick. Either nothing
# is lost and five don't wait, or the print is full of the item: it holds cf.
def ItemLine(+h: Nat, +h2: Nat, +v: Nat, +came: Bool, +full: Bool, +done: Nat, +cf: Nat) -> Type:
  M.Both(M.Yes(Bool.not(full)), T.Le(Nat.add(h, worth(came, v)), Nat.add(h2, done))) | T.Le(cf, h2)

# Less work is held than cf, with the o parts of an item owed at the rate r.
def Short(+h: Nat, +v: Nat, +cf: Nat, +r: R.Rate, +o: Nat) -> Data:
  T.Le(1n+Nat.add(Nat.mul(R.den(r), h), Nat.mul(v, o)), Nat.mul(R.den(r), cf))

# The smelters do what is owed, or the print runs short of coal or of sand.
def ItemReason(+owed: Nat, +done: Nat, +hc: Nat, +cf: Nat, +hs: Nat, +sf: Nat, +gc: R.Rate, +gd: R.Rate, +o: Owing) -> Type:
  T.Le(owed, done) | (Short(hc, 40n, cf, gc, coal_of(o)) | Short(hs, 20n, sf, gd, sand_of(o)))

# r / 60 silicon a tick is no more than the guarantee g brings of the item.
def Brings(+owed: Nat, +per: Nat, +v: Nat, +g: R.Rate) -> Data:
  T.Le(Nat.mul(owed, R.den(g)), Nat.mul(per, Nat.mul(v, R.num(g))))

# Less by one item is enough: no inlet owes a whole one.
def short_whole(+h: Nat, +v: Nat, +cf: Nat, r: R.Rate, +o: Nat, +pos: T.Le(1n, v), +low: T.Le(o, S.part_max(r)), +le: T.Le(Nat.add(h, v), cf)) ->
    Short(h, v, cf, r, o):
  match r:
    case R.Rate{+n, +p}:
      +d = {1n+p : Nat}
      +a = {(%A.mul_add(d, h, v) : T.Le(_, Nat.mul(d, cf))
        A.mul_le_mul_l(d, Nat.add(h, v), cf, le)) : T.Le(Nat.add(Nat.mul(d, h), Nat.mul(d, v)), Nat.mul(d, cf))}
      +b = {(%A.mul_comm(v, d) : T.Le(Nat.mul(v, 1n+o), _)
        A.mul_le_mul_l(v, 1n+o, d, low)) : T.Le(Nat.mul(v, 1n+o), Nat.mul(d, v))}
      +c = {(%A.mul_succ(v, o) : T.Le(_, Nat.mul(d, v))
        b) : T.Le(Nat.add(v, Nat.mul(v, o)), Nat.mul(d, v))}
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}},
        [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{3n}}, T.Claim{T.K{1n}, T.V{4n}}],
        [Nat.mul(d, h), Nat.mul(v, o), Nat.mul(d, cf), Nat.mul(d, v), v], (a, (c, (pos, Unit{}))), {==})

# The law's count of a tick in which five items don't wait.
def owes_in(+n: Nat, +p: Nat, came: Bool, +o: Nat) ->
    T.Le(Nat.add(o, n), Nat.add(S.owed(False{}, R.Rate{n, p}, came, o), worth(came, 1n+p))):
  match came:
    case True{}:
      +u = {Nat.sub(Nat.add(n, o), 1n+p) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{3n}, T.V{2n}}}],
        [o, n, u, 1n+p], (A.le_of_covers(Nat.add(n, o), Nat.add(1n+p, u), S.sub_covers(Nat.add(n, o), 1n+p)), Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.K{0n}}}, [], [o, n], Unit{}, {==})

def worth_mul(came: Bool, +d: Nat, +v: Nat) -> {Nat.mul(d, worth(came, v)) == Nat.mul(v, worth(came, d)) : Nat}:
  match came:
    case True{}:
      A.mul_comm(d, v)
    case False{}:
      Equal.trans(Nat, Nat.mul(d, 0n), 0n, Nat.mul(v, 0n), A.mul_zero(d), Equal.sym(Nat, Nat.mul(v, 0n), 0n, A.mul_zero(v)))

# The work held, with what is owed, in parts of 1 / d of a smelter-tick.
def with_owed(+d: Nat, +h: Nat, +v: Nat, +o: Nat) -> Nat:
  Nat.add(Nat.mul(d, h), Nat.mul(v, o))

def stock_in(+n: Nat, +p: Nat, +came: Bool, +h: Nat, +h2: Nat, +v: Nat, +o: Nat, +done: Nat, +in: T.Le(Nat.add(h, worth(came, v)), Nat.add(h2, done))) ->
    T.Le(Nat.add(with_owed(1n+p, h, v, o), Nat.mul(v, n)),
      Nat.add(with_owed(1n+p, h2, v, S.owed(False{}, R.Rate{n, p}, came, o)), Nat.mul(1n+p, done))):
  +d = {1n+p : Nat}
  +o2 = {S.owed(False{}, R.Rate{n, p}, came, o) : Nat}
  +z = {Nat.mul(d, worth(came, v)) : Nat}
  +a = {(%A.mul_add(d, h, worth(came, v)) : T.Le(_, Nat.add(Nat.mul(d, h2), Nat.mul(d, done)))
    (%A.mul_add(d, h2, done) : T.Le(Nat.mul(d, Nat.add(h, worth(came, v))), _)
      A.mul_le_mul_l(d, Nat.add(h, worth(came, v)), Nat.add(h2, done), in))) : T.Le(Nat.add(Nat.mul(d, h), z), Nat.add(Nat.mul(d, h2), Nat.mul(d, done)))}
  +b = {(%A.mul_add(v, o, n) : T.Le(_, Nat.add(Nat.mul(v, o2), z))
    (%Equal.sym(Nat, z, Nat.mul(v, worth(came, d)), worth_mul(came, d, v)) : T.Le(Nat.mul(v, Nat.add(o, n)), Nat.add(Nat.mul(v, o2), _))
    (%A.mul_add(v, o2, worth(came, d)) : T.Le(Nat.mul(v, Nat.add(o, n)), _)
      A.mul_le_mul_l(v, Nat.add(o, n), Nat.add(o2, worth(came, d)), owes_in(n, p, came, o))))) : T.Le(Nat.add(Nat.mul(v, o), Nat.mul(v, n)), Nat.add(Nat.mul(v, o2), z))}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{4n}, T.V{6n}}}],
    [Nat.mul(d, h), Nat.mul(v, o), Nat.mul(v, n), Nat.mul(d, h2), Nat.mul(v, o2), Nat.mul(d, done), z], (a, (b, Unit{})), {==})

# The two lines are put on one scale, (d k) / per: d for this inlet's rate, k for
# the other's.

# (per k) (d x) = ((d k) per) x
def rescale(+per: Nat, +k: Nat, +d: Nat, +x: Nat) -> {Nat.mul(Nat.mul(per, k), Nat.mul(d, x)) == Nat.mul(Nat.mul(Nat.mul(d, k), per), x) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(per, k), Nat.mul(d, x)), Nat.mul(Nat.mul(Nat.mul(per, k), d), x), Nat.mul(Nat.mul(Nat.mul(d, k), per), x),
    Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(per, k), d), x), Nat.mul(Nat.mul(per, k), Nat.mul(d, x)), A.mul_assoc(Nat.mul(per, k), d, x)),
    Equal.cong(Nat, Nat, z => Nat.mul(z, x), Nat.mul(Nat.mul(per, k), d), Nat.mul(Nat.mul(d, k), per),
      Equal.trans(Nat, Nat.mul(Nat.mul(per, k), d), Nat.mul(per, Nat.mul(k, d)), Nat.mul(Nat.mul(d, k), per), A.mul_assoc(per, k, d),
        Equal.trans(Nat, Nat.mul(per, Nat.mul(k, d)), Nat.mul(Nat.mul(k, d), per), Nat.mul(Nat.mul(d, k), per), A.mul_comm(per, Nat.mul(k, d)),
          Equal.cong(Nat, Nat, z => Nat.mul(z, per), Nat.mul(k, d), Nat.mul(d, k), A.mul_comm(k, d))))))

# (d k) owed <= (per k) x, from owed d <= per x
def scaled_owed(+owed: Nat, +per: Nat, +d: Nat, +k: Nat, +x: Nat, +le: T.Le(Nat.mul(owed, d), Nat.mul(per, x))) ->
    T.Le(Nat.mul(Nat.mul(d, k), owed), Nat.mul(Nat.mul(per, k), x)):
  +l = {Equal.trans(Nat, Nat.mul(k, Nat.mul(owed, d)), Nat.mul(Nat.mul(owed, d), k), Nat.mul(Nat.mul(d, k), owed), A.mul_comm(k, Nat.mul(owed, d)),
    Equal.trans(Nat, Nat.mul(Nat.mul(owed, d), k), Nat.mul(owed, Nat.mul(d, k)), Nat.mul(Nat.mul(d, k), owed), A.mul_assoc(owed, d, k), A.mul_comm(owed, Nat.mul(d, k)))) :
      {Nat.mul(k, Nat.mul(owed, d)) == Nat.mul(Nat.mul(d, k), owed) : Nat}}
  +r = {Equal.trans(Nat, Nat.mul(k, Nat.mul(per, x)), Nat.mul(Nat.mul(k, per), x), Nat.mul(Nat.mul(per, k), x),
    Equal.sym(Nat, Nat.mul(Nat.mul(k, per), x), Nat.mul(k, Nat.mul(per, x)), A.mul_assoc(k, per, x)),
    Equal.cong(Nat, Nat, z => Nat.mul(z, x), Nat.mul(k, per), Nat.mul(per, k), A.mul_comm(k, per))) : {Nat.mul(k, Nat.mul(per, x)) == Nat.mul(Nat.mul(per, k), x) : Nat}}
  %l : T.Le(_, Nat.mul(Nat.mul(per, k), x))
  %r : T.Le(Nat.mul(k, Nat.mul(owed, d)), _)
  A.mul_le_mul_l(k, Nat.mul(owed, d), Nat.mul(per, x), le)

# An inlet's line, on the common scale.
def line_open(+n: Nat, +p: Nat, +came: Bool, full: Bool, +h: Nat, +h2: Nat, +v: Nat, +o: Nat, +done: Nat, +cf: Nat, +owed: Nat, +per: Nat, +k: Nat,
  +open: M.Yes(Bool.not(full)), +in: T.Le(Nat.add(h, worth(came, v)), Nat.add(h2, done)), +sup: Brings(owed, per, v, R.Rate{n, p})) ->
    H.Line(Nat.mul(Nat.mul(per, k), with_owed(1n+p, h, v, o)), Nat.mul(Nat.mul(per, k), with_owed(1n+p, h2, v, S.owed(full, R.Rate{n, p}, came, o))),
      Nat.mul(Nat.mul(1n+p, k), owed), Nat.mul(Nat.mul(Nat.mul(1n+p, k), per), done), Nat.mul(Nat.mul(per, k), Nat.mul(1n+p, cf))):
  match full:
    case True{}:
      Empty.absurd(H.Line(Nat.mul(Nat.mul(per, k), with_owed(1n+p, h, v, o)), Nat.mul(Nat.mul(per, k), with_owed(1n+p, h2, v, S.owed(True{}, R.Rate{n, p}, came, o))),
        Nat.mul(Nat.mul(1n+p, k), owed), Nat.mul(Nat.mul(Nat.mul(1n+p, k), per), done), Nat.mul(Nat.mul(per, k), Nat.mul(1n+p, cf))), M.clash(open))
    case False{}:
      +d = {1n+p : Nat}
      +q = {Nat.mul(per, k) : Nat}
      +x = {with_owed(d, h, v, o) : Nat}
      +y = {with_owed(d, h2, v, S.owed(False{}, R.Rate{n, p}, came, o)) : Nat}
      +a = {(%A.mul_add(q, x, Nat.mul(v, n)) : T.Le(_, Nat.add(Nat.mul(q, y), Nat.mul(q, Nat.mul(d, done))))
        (%A.mul_add(q, y, Nat.mul(d, done)) : T.Le(Nat.mul(q, Nat.add(x, Nat.mul(v, n))), _)
          A.mul_le_mul_l(q, Nat.add(x, Nat.mul(v, n)), Nat.add(y, Nat.mul(d, done)), stock_in(n, p, came, h, h2, v, o, done, in)))) :
          T.Le(Nat.add(Nat.mul(q, x), Nat.mul(q, Nat.mul(v, n))), Nat.add(Nat.mul(q, y), Nat.mul(q, Nat.mul(d, done))))}
      +b = {scaled_owed(owed, per, d, k, Nat.mul(v, n), sup) : T.Le(Nat.mul(Nat.mul(d, k), owed), Nat.mul(q, Nat.mul(v, n)))}
      Inl{(%rescale(per, k, d, done) : T.Le(Nat.add(Nat.mul(q, x), Nat.mul(Nat.mul(d, k), owed)), Nat.add(Nat.mul(q, y), _))
        T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
          [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{1n}, T.V{4n}}],
          [Nat.mul(q, x), Nat.mul(Nat.mul(d, k), owed), Nat.mul(q, y), Nat.mul(q, Nat.mul(d, done)), Nat.mul(q, Nat.mul(v, n))], (a, (b, Unit{})), {==}))}

def line_scaled(r: R.Rate, +came: Bool, +full: Bool, +h: Nat, +h2: Nat, +v: Nat, +o: Nat, +done: Nat, +cf: Nat, +owed: Nat, +per: Nat, +k: Nat,
  +sup: Brings(owed, per, v, r), l: ItemLine(h, h2, v, came, full, done, cf)) ->
    H.Line(Nat.mul(Nat.mul(per, k), with_owed(R.den(r), h, v, o)), Nat.mul(Nat.mul(per, k), with_owed(R.den(r), h2, v, S.owed(full, r, came, o))),
      Nat.mul(Nat.mul(R.den(r), k), owed), Nat.mul(Nat.mul(Nat.mul(R.den(r), k), per), done), Nat.mul(Nat.mul(per, k), Nat.mul(R.den(r), cf))):
  match r l:
    case R.Rate{+n, +p} Inl{x}:
      (open, in) = x
      line_open(n, p, came, full, h, h2, v, o, done, cf, owed, per, k, open, in, sup)
    case R.Rate{+n, +p} Inr{+top}:
      +y = {Nat.mul(v, S.owed(full, R.Rate{n, p}, came, o)) : Nat}
      Inr{A.mul_le_mul_l(Nat.mul(per, k), Nat.mul(1n+p, cf), Nat.add(Nat.mul(1n+p, h2), y),
        A.le_trans(Nat.mul(1n+p, cf), Nat.mul(1n+p, h2), Nat.add(Nat.mul(1n+p, h2), y), A.mul_le_mul_l(1n+p, cf, h2, top), A.le_add_r(Nat.mul(1n+p, h2), y)))}

def short_scaled(+q: Nat, +x: Nat, +y: Nat, +pos: T.Le(1n, q), +le: T.Le(1n+x, y)) -> T.Le(1n+Nat.mul(q, x), Nat.mul(q, y)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.K{1n}, T.V{0n}}],
    [q, Nat.mul(q, x), Nat.mul(q, y)],
    ((%A.mul_succ(q, x) : T.Le(_, Nat.mul(q, y))
      A.mul_le_mul_l(q, 1n+x, y, le)), (pos, Unit{})), {==})

def den_pos(r: R.Rate) -> T.Le(1n, R.den(r)):
  match r:
    case R.Rate{n, p}:
      A.zero_le(p)

def mul_one_le(+a: Nat, +b: Nat, +x: T.Le(1n, a), +y: T.Le(1n, b)) -> T.Le(1n, Nat.mul(a, b)):
  A.succ_le_of_lt(0n, Nat.mul(a, b), A.mul_pos(a, b, A.lt_of_succ_le(0n, a, x), A.lt_of_succ_le(0n, b, y)))

# ---- The counting law for whole smelter-ticks ----

def ItemTurn(~work: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~coal: E -> G -> B.State -> Nat, ~sand: E -> G -> B.State -> Nat, ~owed: E -> Nat, ~per: E -> Nat, ~coal_full: E -> Nat, ~sand_full: E -> Nat,
  +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +x: B.Live) -> Type:
  &h:G -> (Inv(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)) &
    (ItemLine(coal(e, g, s), coal(e, h, then(x)), 40n, a, full_at(0n, then(x)), work(x), coal_full(e)) &
      (ItemLine(sand(e, g, s), sand(e, h, then(x)), 20n, b, full_at(1n, then(x)), work(x), sand_full(e)) &
        ItemReason(owed(e), Nat.mul(per(e), work(x)), coal(e, h, then(x)), coal_full(e), sand(e, h, then(x)), sand_full(e),
          gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(x))))))

law lag_items:
  for ~work: B.Live -> Nat
  for ~E: Data
  for ~G: Data
  for ~plant: E -> B.Plant
  for ~gc: E -> R.Rate
  for ~gd: E -> R.Rate
  for ~Inv: E -> G -> Owing -> B.State -> Data
  for ~coal: E -> G -> B.State -> Nat
  for ~sand: E -> G -> B.State -> Nat
  for ~owed: E -> Nat
  for ~per: E -> Nat
  for ~coal_full: E -> Nat
  for ~sand_full: E -> Nat
  for ~two: @+e:E -> Two(plant(e))
  for ~turn: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> @+was:Light(gc(e), gd(e), o) -> @+a:Bool -> @+b:Bool ->
    @+now:Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(fed(plant(e), a, b, s)))) ->
      ItemTurn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, fed(plant(e), a, b, s))
  for ~per_pos: @+e:E -> T.Le(1n, per(e))
  for ~coal_brings: @+e:E -> Brings(owed(e), per(e), 40n, gc(e))
  for ~sand_brings: @+e:E -> Brings(owed(e), per(e), 20n, gd(e))
  for +e: E
  for +g: G
  for +s: B.State
  for +i: Inv(e, g, none(), s)
  BehindAny(~work, owed(e), per(e), Nat.mul(per(e), Nat.add(coal_full(e), sand_full(e))), gc(e), gd(e), B.Live{plant(e), s})

# The common scale.
def both_dens(+a: R.Rate, +b: R.Rate) -> Nat:
  Nat.mul(R.den(a), R.den(b))

def stock(+per: Nat, +mine: R.Rate, +other: R.Rate, +v: Nat, +h: Nat, +o: Nat) -> Nat:
  Nat.mul(Nat.mul(per, R.den(other)), with_owed(R.den(mine), h, v, o))

def stock_full(+per: Nat, +mine: R.Rate, +other: R.Rate, +cf: Nat) -> Nat:
  Nat.mul(Nat.mul(per, R.den(other)), Nat.mul(R.den(mine), cf))

def flip_line(-a: Nat, -b: Nat, +x: R.Rate, +y: R.Rate, +owed: Nat, +per: Nat, +done: Nat, -cf: Nat,
  l: H.Line(a, b, Nat.mul(both_dens(x, y), owed), Nat.mul(Nat.mul(both_dens(x, y), per), done), cf)) ->
    H.Line(a, b, Nat.mul(both_dens(y, x), owed), Nat.mul(Nat.mul(both_dens(y, x), per), done), cf):
  %A.mul_comm(R.den(x), R.den(y)) : H.Line(a, b, Nat.mul(_, owed), Nat.mul(Nat.mul(_, per), done), cf)
  l

def reason_scaled(+owed: Nat, +per: Nat, +done: Nat, +hc: Nat, +cf: Nat, +hs: Nat, +sf: Nat, +gc: R.Rate, +gd: R.Rate, +o: Owing, +pos: T.Le(1n, per),
  why: ItemReason(owed, Nat.mul(per, done), hc, cf, hs, sf, gc, gd, o)) ->
    H.Reason(Nat.mul(both_dens(gc, gd), owed), Nat.mul(Nat.mul(both_dens(gc, gd), per), done), stock(per, gc, gd, 40n, hc, coal_of(o)), stock_full(per, gc, gd, cf),
      stock(per, gd, gc, 20n, hs, sand_of(o)), stock_full(per, gd, gc, sf)):
  match why:
    case Inl{+ok}:
      +k = {both_dens(gc, gd) : Nat}
      Inl{%Equal.sym(Nat, Nat.mul(Nat.mul(k, per), done), Nat.mul(k, Nat.mul(per, done)), A.mul_assoc(k, per, done)) : T.Le(Nat.mul(k, owed), _)
        A.mul_le_mul_l(k, owed, Nat.mul(per, done), ok)}
    case Inr{Inl{+short}}:
      Inr{Inl{short_scaled(Nat.mul(per, R.den(gd)), with_owed(R.den(gc), hc, 40n, coal_of(o)), Nat.mul(R.den(gc), cf), mul_one_le(per, R.den(gd), pos, den_pos(gd)), short)}}
    case Inr{Inr{+short}}:
      Inr{Inr{short_scaled(Nat.mul(per, R.den(gc)), with_owed(R.den(gd), hs, 20n, sand_of(o)), Nat.mul(R.den(gd), sf), mul_one_le(per, R.den(gc), pos, den_pos(gc)), short)}}

# What lag_items counts by, for lag_by.
def coal_stock(~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~per: E -> Nat, ~coal: E -> G -> B.State -> Nat, e: E, g: G, o: Owing, s: B.State) -> Nat:
  +k = e
  stock(per(k), gc(k), gd(k), 40n, coal(k, g, s), coal_of(o))

def sand_stock(~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~per: E -> Nat, ~sand: E -> G -> B.State -> Nat, e: E, g: G, o: Owing, s: B.State) -> Nat:
  +k = e
  stock(per(k), gd(k), gc(k), 20n, sand(k, g, s), sand_of(o))

def on_scale(~E: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~x: E -> Nat, e: E) -> Nat:
  +k = e
  Nat.mul(both_dens(gc(k), gd(k)), x(k))

def coal_mark(~E: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~per: E -> Nat, ~full: E -> Nat, e: E) -> Nat:
  +k = e
  stock_full(per(k), gc(k), gd(k), full(k))

def sand_mark(~E: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~per: E -> Nat, ~full: E -> Nat, e: E) -> Nat:
  +k = e
  stock_full(per(k), gd(k), gc(k), full(k))

def stock_most(~E: Data, ~per: E -> Nat, ~coal_full: E -> Nat, ~sand_full: E -> Nat, e: E) -> Nat:
  +k = e
  Nat.mul(per(k), Nat.add(coal_full(k), sand_full(k)))

def turn_scaled(~work: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~coal: E -> G -> B.State -> Nat, ~sand: E -> G -> B.State -> Nat, ~owed: E -> Nat, ~per: E -> Nat, ~coal_full: E -> Nat, ~sand_full: E -> Nat,
  +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +x: B.Live, +pos: T.Le(1n, per(e)), +cb: Brings(owed(e), per(e), 40n, gc(e)), +sb: Brings(owed(e), per(e), 20n, gd(e)),
  now: ItemTurn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, x)) ->
    Turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal_stock(~E, ~G, ~gc, ~gd, ~per, ~coal),
      ~sand_stock(~E, ~G, ~gc, ~gd, ~per, ~sand),
      ~on_scale(~E, ~gc, ~gd, ~owed), ~on_scale(~E, ~gc, ~gd, ~per),
      ~coal_mark(~E, ~gc, ~gd, ~per, ~coal_full), ~sand_mark(~E, ~gc, ~gd, ~per, ~sand_full), e, g, o, s, a, b, x):
  (+h, r1) = now
  (i, r2) = r1
  (lc, r3) = r2
  (ls, why) = r3
  +o2 = {owing(gc(e), gd(e), a, b, o, then(x)) : Owing}
  (h, (i, (line_scaled(gc(e), a, full_at(0n, then(x)), coal(e, g, s), coal(e, h, then(x)), 40n, coal_of(o), work(x), coal_full(e), owed(e), per(e), R.den(gd(e)), cb, lc),
    (flip_line(stock(per(e), gd(e), gc(e), 20n, sand(e, g, s), sand_of(o)), stock(per(e), gd(e), gc(e), 20n, sand(e, h, then(x)), sand_of(o2)),
        gd(e), gc(e), owed(e), per(e), work(x), stock_full(per(e), gd(e), gc(e), sand_full(e)),
        line_scaled(gd(e), b, full_at(1n, then(x)), sand(e, g, s), sand(e, h, then(x)), 20n, sand_of(o), work(x), sand_full(e), owed(e), per(e), R.den(gc(e)), sb, ls)),
      reason_scaled(owed(e), per(e), work(x), coal(e, h, then(x)), coal_full(e), sand(e, h, then(x)), sand_full(e), gc(e), gd(e), o2, pos, why)))))

# (per k) (d cf) <= (d k) (per (cf + sf))
def fits_coal(+per: Nat, +mine: R.Rate, +other: R.Rate, +cf: Nat, +more: Nat, +le: T.Le(cf, more)) ->
    T.Le(stock_full(per, mine, other, cf), Nat.mul(both_dens(mine, other), Nat.mul(per, more))):
  +k = {both_dens(mine, other) : Nat}
  %Equal.sym(Nat, stock_full(per, mine, other, cf), Nat.mul(Nat.mul(k, per), cf), rescale(per, R.den(other), R.den(mine), cf)) : T.Le(_, Nat.mul(k, Nat.mul(per, more)))
  %A.mul_assoc(k, per, more) : T.Le(Nat.mul(Nat.mul(k, per), cf), _)
  A.mul_le_mul_l(Nat.mul(k, per), cf, more, le)

def fits_sand(+per: Nat, +mine: R.Rate, +other: R.Rate, +sf: Nat, +more: Nat, +le: T.Le(sf, more)) ->
    T.Le(stock_full(per, mine, other, sf), Nat.mul(both_dens(other, mine), Nat.mul(per, more))):
  %A.mul_comm(R.den(mine), R.den(other)) : T.Le(stock_full(per, mine, other, sf), Nat.mul(_, Nat.mul(per, more)))
  fits_coal(per, mine, other, sf, more, le)

def cancel_pos(+k: Nat, +a: Nat, +b: Nat, pos: T.Le(1n, k), +le: T.Le(Nat.mul(k, a), Nat.mul(k, b))) -> T.Le(a, b):
  match k:
    case 0n:
      Empty.absurd(T.Le(a, b), A.false_true(pos))
    case 1n+(+j):
      R.le_mul_cancel(a, b, j, (%A.mul_comm(1n+j, a) : T.Le(_, Nat.mul(b, 1n+j))
        (%A.mul_comm(1n+j, b) : T.Le(Nat.mul(1n+j, a), _)
          le)))

def unscale(+k: Nat, +owed: Nat, +per: Nat, +t: Nat, +w: Nat, +most: Nat, +pos: T.Le(1n, k),
  +h: T.Le(Nat.mul(Nat.mul(k, owed), t), Nat.add(Nat.mul(Nat.mul(k, per), w), Nat.mul(k, most)))) -> T.Le(Nat.mul(owed, t), Nat.add(Nat.mul(per, w), most)):
  cancel_pos(k, Nat.mul(owed, t), Nat.add(Nat.mul(per, w), most), pos,
    %A.mul_assoc(k, owed, t) : T.Le(_, Nat.mul(k, Nat.add(Nat.mul(per, w), most)))
    %Equal.sym(Nat, Nat.mul(k, Nat.add(Nat.mul(per, w), most)), Nat.add(Nat.mul(k, Nat.mul(per, w)), Nat.mul(k, most)), A.mul_add(k, Nat.mul(per, w), most)) :
      T.Le(Nat.mul(Nat.mul(k, owed), t), _)
    %A.mul_assoc(k, per, w) : T.Le(Nat.mul(Nat.mul(k, owed), t), Nat.add(_, Nat.mul(k, most)))
    h)

def climb_items(~work: B.Live -> Nat, ~E: Data, ~G: Data, ~plant: E -> B.Plant, ~gc: E -> R.Rate, ~gd: E -> R.Rate,
  ~Inv: E -> G -> Owing -> B.State -> Data, ~coal: E -> G -> B.State -> Nat, ~sand: E -> G -> B.State -> Nat,
  ~owed: E -> Nat, ~per: E -> Nat, ~coal_full: E -> Nat, ~sand_full: E -> Nat,
  ~two: @+e:E -> Two(plant(e)),
  ~turn: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> @+was:Light(gc(e), gd(e), o) -> @+a:Bool -> @+b:Bool ->
    @+now:Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(fed(plant(e), a, b, s)))) ->
      ItemTurn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, fed(plant(e), a, b, s)),
  ~per_pos: @+e:E -> T.Le(1n, per(e)), ~coal_brings: @+e:E -> Brings(owed(e), per(e), 40n, gc(e)), ~sand_brings: @+e:E -> Brings(owed(e), per(e), 20n, gd(e)),
  w: +List<S.Haul>, +e: E, +g: G, +o: Owing, +s: B.State, +i: Inv(e, g, o, s), +was: Light(gc(e), gd(e), o),
  +ok: Settled(gc(e), gd(e), w, plant(e), o, s), +d: Nat,
  +lag: H.Lag(d, stock(per(e), gc(e), gd(e), 40n, coal(e, g, s), coal_of(o)), stock_full(per(e), gc(e), gd(e), coal_full(e)), stock(per(e), gd(e), gc(e), 20n, sand(e, g, s), sand_of(o)), stock_full(per(e), gd(e), gc(e), sand_full(e)), Nat.mul(both_dens(gc(e), gd(e)), Nat.mul(per(e), Nat.add(coal_full(e), sand_full(e)))))) ->
    T.Le(Nat.add(Nat.mul(Nat.mul(both_dens(gc(e), gd(e)), owed(e)), S.ticks(w)), d), Nat.add(Nat.mul(Nat.mul(both_dens(gc(e), gd(e)), per(e)), S.gained(~work, w, plant(e), s)), Nat.mul(both_dens(gc(e), gd(e)), Nat.mul(per(e), Nat.add(coal_full(e), sand_full(e)))))):
  match w:
    case Nil{}:
      no_ticks(Nat.mul(both_dens(gc(e), gd(e)), owed(e)), Nat.mul(both_dens(gc(e), gd(e)), per(e)), Nat.mul(both_dens(gc(e), gd(e)), Nat.mul(per(e), Nat.add(coal_full(e), sand_full(e)))), d, stock(per(e), gc(e), gd(e), 40n, coal(e, g, s), coal_of(o)), stock_full(per(e), gc(e), gd(e), coal_full(e)), stock(per(e), gd(e), gc(e), 20n, sand(e, g, s), sand_of(o)), stock_full(per(e), gd(e), gc(e), sand_full(e)), lag)
    case Con{+h, +rest}:
      +m = {plant(e) : B.Plant}
      +a = {came(0n, h) : Bool}
      +b = {came(1n, h) : Bool}
      +x = {S.fed(m, h, s) : B.Live}
      +same = {fed_two(m, h, s, two(e)) : {fed(m, a, b, s) == x : B.Live}}
      +light = {light_now(gc(e), gd(e), h, rest, m, o, s, ok) : Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(x)))}
      climb_turn(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal_stock(~E, ~G, ~gc, ~gd, ~per, ~coal), ~sand_stock(~E, ~G, ~gc, ~gd, ~per, ~sand), ~on_scale(~E, ~gc, ~gd, ~owed), ~on_scale(~E, ~gc, ~gd, ~per), ~coal_mark(~E, ~gc, ~gd, ~per, ~coal_full), ~sand_mark(~E, ~gc, ~gd, ~per, ~sand_full), ~on_scale(~E, ~gc, ~gd, ~stock_most(~E, ~per, ~coal_full, ~sand_full)),
        S.ticks(rest), S.gained(~work, rest, m, then(x)), e, g, o, s, a, b, x, d, lag,
        fits_coal(per(e), gc(e), gd(e), coal_full(e), Nat.add(coal_full(e), sand_full(e)), A.le_add_r(coal_full(e), sand_full(e))),
        fits_sand(per(e), gd(e), gc(e), sand_full(e), Nat.add(coal_full(e), sand_full(e)), A.le_add_l(coal_full(e), sand_full(e))),
        turn_at(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal_stock(~E, ~G, ~gc, ~gd, ~per, ~coal), ~sand_stock(~E, ~G, ~gc, ~gd, ~per, ~sand), ~on_scale(~E, ~gc, ~gd, ~owed), ~on_scale(~E, ~gc, ~gd, ~per), ~coal_mark(~E, ~gc, ~gd, ~per, ~coal_full), ~sand_mark(~E, ~gc, ~gd, ~per, ~sand_full), e, g, o, s, a, b, fed(m, a, b, s), x, same,
          turn_scaled(~work, ~E, ~G, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, e, g, o, s, a, b, fed(m, a, b, s),
            per_pos(e), coal_brings(e), sand_brings(e),
            turn(e, g, o, s, i, was, a, b, light_at(gc(e), gd(e), a, b, o, fed(m, a, b, s), x, same, light)))),
        +k => +j => +f => +l => climb_items(~work, ~E, ~G, ~plant, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, ~two, ~turn, ~per_pos, ~coal_brings, ~sand_brings,
          rest, e, k, owing(gc(e), gd(e), a, b, o, then(x)), then(x), j, light, light_later(gc(e), gd(e), h, rest, m, o, s, ok), f, l))

def start_even(+per: Nat, +gc: R.Rate, +gd: R.Rate, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat) ->
    H.Lag(0n, coal, stock_full(per, gc, gd, cf), sand, stock_full(per, gd, gc, sf), Nat.mul(both_dens(gc, gd), Nat.mul(per, Nat.add(cf, sf)))):
  H.even(coal, stock_full(per, gc, gd, cf), sand, stock_full(per, gd, gc, sf), Nat.mul(both_dens(gc, gd), Nat.mul(per, Nat.add(cf, sf))),
    fits_coal(per, gc, gd, cf, Nat.add(cf, sf), A.le_add_r(cf, sf)), fits_sand(per, gd, gc, sf, Nat.add(cf, sf), A.le_add_l(cf, sf)))

def not_behind(+x: Nat, +y: Nat, +h: T.Le(Nat.add(x, 0n), y)) -> T.Le(x, y):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}], [x, y], (h, Unit{}), {==})

def lag_items(work, E, G, plant, gc, gd, Inv, coal, sand, owed, per, coal_full, sand_full, two, turn, per_pos, coal_brings, sand_brings, e, g, s, i):
  +w => +ok =>
    unscale(both_dens(gc(e), gd(e)), owed(e), per(e), S.ticks(w), S.gained(~work, w, plant(e), s), Nat.mul(per(e), Nat.add(coal_full(e), sand_full(e))),
      mul_one_le(R.den(gc(e)), R.den(gd(e)), den_pos(gc(e)), den_pos(gd(e))),
      not_behind(Nat.mul(Nat.mul(both_dens(gc(e), gd(e)), owed(e)), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(both_dens(gc(e), gd(e)), per(e)), S.gained(~work, w, plant(e), s)), Nat.mul(both_dens(gc(e), gd(e)), Nat.mul(per(e), Nat.add(coal_full(e), sand_full(e))))),
        climb_items(~work, ~E, ~G, ~plant, ~gc, ~gd, ~Inv, ~coal, ~sand, ~owed, ~per, ~coal_full, ~sand_full, ~two, ~turn, ~per_pos, ~coal_brings, ~sand_brings,
          w, e, g, none(), s, i, light_none(gc(e), gd(e)), ok, 0n,
          start_even(per(e), gc(e), gd(e), stock(per(e), gc(e), gd(e), 40n, coal(e, g, s), 0n), coal_full(e), stock(per(e), gd(e), gc(e), 20n, sand(e, g, s), 0n), sand_full(e)))))

# ---- Silicon ----

# A tick turns work into silicon or into something held: made, on a belt, begun.
def Stage(~work: B.Live -> Nat, ~silicon: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~held: E -> G -> B.State -> Nat, +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +x: B.Live) -> Type:
  &h:G -> (Inv(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)) &
    T.Le(Nat.add(work(x), held(e, g, s)), Nat.add(Nat.mul(40n, silicon(x)), held(e, h, then(x)))))

law sells_any:
  for ~work: B.Live -> Nat
  for ~silicon: B.Live -> Nat
  for ~E: Data
  for ~G: Data
  for ~plant: E -> B.Plant
  for ~gc: E -> R.Rate
  for ~gd: E -> R.Rate
  for ~Inv: E -> G -> Owing -> B.State -> Data
  for ~held: E -> G -> B.State -> Nat
  for ~kept: E -> Nat
  for ~two: @+e:E -> Two(plant(e))
  for ~turn: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> @+was:Light(gc(e), gd(e), o) -> @+a:Bool -> @+b:Bool ->
    @+now:Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(fed(plant(e), a, b, s)))) ->
      Stage(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, e, g, o, s, a, b, fed(plant(e), a, b, s))
  for ~cap: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> T.Le(held(e, g, s), kept(e))
  for +e: E
  for +g: G
  for +s: B.State
  for +i: Inv(e, g, none(), s)
  SellsAny(~work, ~silicon, kept(e), gc(e), gd(e), B.Live{plant(e), s})

def stage_at(~work: B.Live -> Nat, ~silicon: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~held: E -> G -> B.State -> Nat, +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +y: B.Live, +x: B.Live, same: {y == x : B.Live},
  now: Stage(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, e, g, o, s, a, b, y)) -> Stage(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, e, g, o, s, a, b, x):
  carry(z => Stage(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, e, g, o, s, a, b, z), y, x, same, now)

def stage_turn(~work: B.Live -> Nat, ~silicon: B.Live -> Nat, ~E: Data, ~G: Data, ~gc: E -> R.Rate, ~gd: E -> R.Rate, ~Inv: E -> G -> Owing -> B.State -> Data,
  ~held: E -> G -> B.State -> Nat, ~kept: E -> Nat, +e: E, +g: G, +o: Owing, +s: B.State, +a: Bool, +b: Bool, +x: B.Live, +r: Nat, +q: Nat,
  now: Stage(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, e, g, o, s, a, b, x),
  more: @+h:G -> @+i:Inv(e, h, owing(gc(e), gd(e), a, b, o, then(x)), then(x)) -> T.Le(Nat.add(r, held(e, h, then(x))), Nat.add(Nat.mul(40n, q), kept(e)))) ->
    T.Le(Nat.add(Nat.add(work(x), r), held(e, g, s)), Nat.add(Nat.mul(40n, Nat.add(silicon(x), q)), kept(e))):
  (+h, rest) = now
  (i, le) = rest
  H.stage_on(work(x), r, silicon(x), q, held(e, g, s), held(e, h, then(x)), kept(e), le, more(h, i))

def stages(~work: B.Live -> Nat, ~silicon: B.Live -> Nat, ~E: Data, ~G: Data, ~plant: E -> B.Plant, ~gc: E -> R.Rate, ~gd: E -> R.Rate,
  ~Inv: E -> G -> Owing -> B.State -> Data, ~held: E -> G -> B.State -> Nat, ~kept: E -> Nat, ~two: @+e:E -> Two(plant(e)),
  ~turn: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> @+was:Light(gc(e), gd(e), o) -> @+a:Bool -> @+b:Bool ->
    @+now:Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(fed(plant(e), a, b, s)))) ->
      Stage(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, e, g, o, s, a, b, fed(plant(e), a, b, s)),
  ~cap: @+e:E -> @+g:G -> @+o:Owing -> @+s:B.State -> @+i:Inv(e, g, o, s) -> T.Le(held(e, g, s), kept(e)),
  w: +List<S.Haul>, +e: E, +g: G, +o: Owing, +s: B.State, +i: Inv(e, g, o, s), +was: Light(gc(e), gd(e), o), +ok: Settled(gc(e), gd(e), w, plant(e), o, s)) ->
    T.Le(Nat.add(S.gained(~work, w, plant(e), s), held(e, g, s)), Nat.add(Nat.mul(40n, S.gained(~silicon, w, plant(e), s)), kept(e))):
  match w:
    case Nil{}:
      cap(e, g, o, s, i)
    case Con{+h, +rest}:
      +m = {plant(e) : B.Plant}
      +a = {came(0n, h) : Bool}
      +b = {came(1n, h) : Bool}
      +x = {S.fed(m, h, s) : B.Live}
      +same = {fed_two(m, h, s, two(e)) : {fed(m, a, b, s) == x : B.Live}}
      +light = {light_now(gc(e), gd(e), h, rest, m, o, s, ok) : Light(gc(e), gd(e), owing(gc(e), gd(e), a, b, o, then(x)))}
      stage_turn(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, ~kept, e, g, o, s, a, b, x, S.gained(~work, rest, m, then(x)), S.gained(~silicon, rest, m, then(x)),
        stage_at(~work, ~silicon, ~E, ~G, ~gc, ~gd, ~Inv, ~held, e, g, o, s, a, b, fed(m, a, b, s), x, same,
          turn(e, g, o, s, i, was, a, b, light_at(gc(e), gd(e), a, b, o, fed(m, a, b, s), x, same, light))),
        +k => +j => stages(~work, ~silicon, ~E, ~G, ~plant, ~gc, ~gd, ~Inv, ~held, ~kept, ~two, ~turn, ~cap,
          rest, e, k, owing(gc(e), gd(e), a, b, o, then(x)), then(x), j, light, light_later(gc(e), gd(e), h, rest, m, o, s, ok)))

def sells_any(work, silicon, E, G, plant, gc, gd, Inv, held, kept, two, turn, cap, e, g, s, i):
  +w => +ok =>
    A.le_trans(S.gained(~work, w, plant(e), s), Nat.add(S.gained(~work, w, plant(e), s), held(e, g, s)), Nat.add(Nat.mul(40n, S.gained(~silicon, w, plant(e), s)), kept(e)),
      A.le_add_r(S.gained(~work, w, plant(e), s), held(e, g, s)),
      stages(~work, ~silicon, ~E, ~G, ~plant, ~gc, ~gd, ~Inv, ~held, ~kept, ~two, ~turn, ~cap, w, e, g, none(), s, i, light_none(gc(e), gd(e)), ok))

# ---- To AnyUp ----

# What a print has to show for one copy's share r of the silicon, as
# Behind.Steady: x is its start under Nominal timing, y under Float. gc, gd: the
# items a tick that are guaranteed.
def StandAny(+x: B.Live, +y: B.Live, +r: R.Rate, +gc: R.Rate, +gd: R.Rate) -> Type:
  (&most:Nat -> BehindAny(~(z => H.labour_in(~M.Nominal{}, z)), H.owed_of(r), H.per_of(r), most, gc, gd, x)) &
    ((&kept:Nat -> SellsAny(~(z => H.labour_in(~M.Nominal{}, z)), ~B.silicon, kept, gc, gd, x)) &
      (&most:Nat -> BehindAny(~(z => H.labour_in(~M.Float{}, z)), H.owed_of(r), H.per_of(r), most, gc, gd, y)))

# One copy: 3 (1 b) for 3 b.
def one_copy(+owed: Nat, +b: Nat, +w: Nat, +most: Nat, h: T.Le(owed, Nat.add(Nat.mul(Nat.mul(3n, b), w), most))) ->
    T.Le(owed, Nat.add(Nat.mul(Nat.mul(3n, Nat.mul(1n, b)), w), most)):
  %Equal.sym(Nat, Nat.mul(1n, b), b, A.one_mul(b)) : T.Le(owed, Nat.add(Nat.mul(Nat.mul(3n, _), w), most))
  h

def sure_silicon(r: R.Rate, +gc: R.Rate, +gd: R.Rate, x: B.Live,
  lag: (&most:Nat -> BehindAny(~(z => H.labour_in(~M.Nominal{}, z)), H.owed_of(r), H.per_of(r), most, gc, gd, x)),
  sells: (&kept:Nat -> SellsAny(~(z => H.labour_in(~M.Nominal{}, z)), ~B.silicon, kept, gc, gd, x))) ->
    S.sure_from(~B.silicon, R.per_tick(r), 1n, [gc, gd], x):
  match r x:
    case R.Rate{+a, +p} B.Live{+m, +s}:
      (+most, late) = lag
      (+kept, sold) = sells
      (Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, 1n+p), kept)), most), +w => fair =>
        +ok = {fair_settled(gc, gd, w, m, s, fair) : Settled(gc, gd, w, m, none(), s)}
        A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~B.silicon, w, m, s))), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, 1n+p), kept)), most)),
          H.sold_from(a, 1n+p, 1n, S.ticks(w), S.gained(~(z => H.labour_in(~M.Nominal{}, z)), w, m, s), S.gained(~B.silicon, w, m, s), kept, most,
            one_copy(Nat.mul(Nat.mul(2n, a), S.ticks(w)), 1n+p, S.gained(~(z => H.labour_in(~M.Nominal{}, z)), w, m, s), most, late(w, ok)), sold(w, ok))))

def sure_work(r: R.Rate, +gc: R.Rate, +gd: R.Rate, y: B.Live,
  lag: (&most:Nat -> BehindAny(~(z => H.labour_in(~M.Float{}, z)), H.owed_of(r), H.per_of(r), most, gc, gd, y))) ->
    S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(r)), 1n, [gc, gd], y):
  match r y:
    case R.Rate{+a, +p} B.Live{+m, +s}:
      (+most, late) = lag
      (Nat.mul(20n, most), +w => fair =>
        +ok = {fair_settled(gc, gd, w, m, s, fair) : Settled(gc, gd, w, m, none(), s)}
        A.covers_of_le(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s))), Nat.mul(20n, most)),
          H.twenty(a, 1n+p, 1n, S.ticks(w), S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s), most,
            one_copy(Nat.mul(Nat.mul(2n, a), S.ticks(w)), 1n+p, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s), most, late(w, ok)))))

law steady_any:
  for +x: B.Live
  for +y: B.Live
  for +r: R.Rate
  for +gc: R.Rate
  for +gd: R.Rate
  for h: StandAny(x, y, r, gc, gd)
  Up.SteadyAny(x, y, r, [gc, gd])

def steady_any(x, y, r, gc, gd, h):
  (lag, rest) = h
  (sells, late) = rest
  (sure_silicon(r, gc, gd, x, lag, sells), sure_work(r, gc, gd, y, late))

# The rates lag_items asks about, from the rates a second.
def per_of_pos(r: R.Rate) -> T.Le(1n, H.per_of(r)):
  match r:
    case R.Rate{a, +p}:
      A.zero_le(Nat.add(p, Nat.mul(2n, 1n+p)))

# (3 p) (v b) is (3 v) (b p).
def supply_side(+p: Nat, +v: Nat, +b: Nat) -> {Nat.mul(Nat.mul(3n, p), Nat.mul(v, b)) == Nat.mul(Nat.mul(3n, v), Nat.mul(b, p)) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(3n, p), Nat.mul(v, b)), Nat.mul(Nat.mul(3n, v), Nat.mul(p, b)), Nat.mul(Nat.mul(3n, v), Nat.mul(b, p)),
    R.mul_mid(3n, p, v, b), Equal.cong(Nat, Nat, z => Nat.mul(Nat.mul(3n, v), z), Nat.mul(p, b), Nat.mul(b, p), A.mul_comm(p, b)))

def coal_brings_of(r: R.Rate, g: R.Rate, +le: R.Le(r, g)) -> Brings(H.owed_of(r), H.per_of(r), 40n, R.per_tick(g)):
  match r g:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      %Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(120n, Nat.mul(a, 1n+q)), R.mul_mid(2n, a, 60n, 1n+q)) :
        T.Le(_, Nat.mul(Nat.mul(3n, 1n+p), Nat.mul(40n, b)))
      %Equal.sym(Nat, Nat.mul(Nat.mul(3n, 1n+p), Nat.mul(40n, b)), Nat.mul(120n, Nat.mul(b, 1n+p)), supply_side(1n+p, 40n, b)) :
        T.Le(Nat.mul(120n, Nat.mul(a, 1n+q)), _)
      A.mul_le_mul_l(120n, Nat.mul(a, 1n+q), Nat.mul(b, 1n+p), le)

def sand_brings_of(r: R.Rate, g: R.Rate, +le: R.Le(R.scale(2n, r), g)) -> Brings(H.owed_of(r), H.per_of(r), 20n, R.per_tick(g)):
  match r g:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      %Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), Nat.mul(60n, 1n+q)), Nat.mul(60n, Nat.mul(Nat.mul(2n, a), 1n+q)), R.mul_left(Nat.mul(2n, a), 60n, 1n+q)) :
        T.Le(_, Nat.mul(Nat.mul(3n, 1n+p), Nat.mul(20n, b)))
      %Equal.sym(Nat, Nat.mul(Nat.mul(3n, 1n+p), Nat.mul(20n, b)), Nat.mul(60n, Nat.mul(b, 1n+p)), supply_side(1n+p, 20n, b)) :
        T.Le(Nat.mul(60n, Nat.mul(Nat.mul(2n, a), 1n+q)), _)
      A.mul_le_mul_l(60n, Nat.mul(Nat.mul(2n, a), 1n+q), Nat.mul(b, 1n+p), le)

# What the inlets of a print with two ports guarantee a tick.
def rates_of_two(s: B.Site, +fs: +List<B.Feed>, +c: R.Rate, +d: R.Rate, +e: {K.feeds_in(s) == K.two_fed(fs, c, d) : +List<B.Feed>}) ->
    {S.feed_rates(S.site_feeds(s)) == [R.per_tick(c), R.per_tick(d)] : +List<R.Rate>}:
  match s:
    case B.Site{places, +feeds, nodes, own}:
      Equal.cong(+List<B.Feed>, +List<R.Rate>, z => S.feed_rates(z), feeds, K.two_fed(fs, c, d), e)

# The claim for one print, with StandAny in SteadyAny's place.
def StandUp(+p: Tb.Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Tb.positive(r) -> @+le:R.Le(r, top) ->
    @+c:R.Rate -> @+s:R.Rate -> @+h:K.Enough(Tb.base_of(p), r, c, s) ->
    @+gc:R.Rate -> @+gd:R.Rate -> @+g:K.Enough(Tb.base_of(p), r, gc, gd) ->
    @+fit:M.Yes(S.suits(L.inlets(Tb.made(p, c, s)), L.inlets(Tb.made(p, gc, gd)))) -> @+l:B.Luck ->
      StandAny(K.begin(p, c, s, M.Nominal{}, l), K.begin(p, c, s, M.Float{}, l), r, R.per_tick(gc), R.per_tick(gd))

law up_by:
  for +p: Tb.Print
  for +top: R.Rate
  for two: K.TwoPorts(p)
  for h: StandUp(p, top)
  Up.AnyUp(p, top)

def up_by(p, top, two, h):
  (ins, feeds) = two
  +r => +some => +le => +c => +s => +en => +gc => +gd => +g => +fit => +l =>
    +e = {rates_of_two(B.site(Tb.made(p, gc, gd)), K.feeds_in(B.site(Tb.base_of(p))), gc, gd, feeds(gc, gd)) :
      {S.asked(Tb.made(p, gc, gd)) == [R.per_tick(gc), R.per_tick(gd)] : +List<R.Rate>}}
    +x = {K.begin(p, c, s, M.Nominal{}, l) : B.Live}
    +y = {K.begin(p, c, s, M.Float{}, l) : B.Live}
    %Equal.sym(+List<R.Rate>, S.asked(Tb.made(p, gc, gd)), [R.per_tick(gc), R.per_tick(gd)], e) : Up.SteadyAny(x, y, r, _)
    steady_any(x, y, r, R.per_tick(gc), R.per_tick(gd), h(r, some, le, c, s, en, gc, gd, g, fit, l))

# ---- One use of each law ----
#
# The kernel checks a law with ~ arguments where it is used. Here no state counts,
# so there is nothing to show; tests/model/behindany.bend has a plant that ticks.

type Mute is Data:
  Mute{}

def no_plant(e: Mute) -> B.Plant:
  B.Plant{[], []}

def no_rate(e: Mute) -> R.Rate:
  R.Rate{0n, 0n}

def no_state(e: Mute, g: Mute, o: Owing, s: B.State) -> Data:
  {False{} == True{} : Bool}

def no_stock(e: Mute, g: Mute, s: B.State) -> Nat:
  0n

def zero(e: Mute) -> Nat:
  0n

def unity(e: Mute) -> Nat:
  1n

def no_work(x: B.Live) -> Nat:
  0n

def no_turn(+e: Mute, +g: Mute, +o: Owing, +s: B.State, +i: no_state(e, g, o, s), +was: Light(no_rate(e), no_rate(e), o), +a: Bool, +b: Bool,
  +now: Light(no_rate(e), no_rate(e), owing(no_rate(e), no_rate(e), a, b, o, then(fed(no_plant(e), a, b, s))))) ->
    ItemTurn(~no_work, ~Mute, ~Mute, ~no_rate, ~no_rate, ~no_state, ~no_stock, ~no_stock, ~zero, ~unity, ~zero, ~zero, e, g, o, s, a, b, fed(no_plant(e), a, b, s)):
  Empty.absurd(ItemTurn(~no_work, ~Mute, ~Mute, ~no_rate, ~no_rate, ~no_state, ~no_stock, ~no_stock, ~zero, ~unity, ~zero, ~zero, e, g, o, s, a, b, fed(no_plant(e), a, b, s)), A.false_true(i))

def no_stage(+e: Mute, +g: Mute, +o: Owing, +s: B.State, +i: no_state(e, g, o, s), +was: Light(no_rate(e), no_rate(e), o), +a: Bool, +b: Bool,
  +now: Light(no_rate(e), no_rate(e), owing(no_rate(e), no_rate(e), a, b, o, then(fed(no_plant(e), a, b, s))))) ->
    Stage(~no_work, ~no_work, ~Mute, ~Mute, ~no_rate, ~no_rate, ~no_state, ~no_stock, e, g, o, s, a, b, fed(no_plant(e), a, b, s)):
  Empty.absurd(Stage(~no_work, ~no_work, ~Mute, ~Mute, ~no_rate, ~no_rate, ~no_state, ~no_stock, e, g, o, s, a, b, fed(no_plant(e), a, b, s)), A.false_true(i))

def used_lag(+s: B.State, +i: no_state(Mute{}, Mute{}, none(), s)) -> BehindAny(~no_work, 0n, 1n, 0n, R.Rate{0n, 0n}, R.Rate{0n, 0n}, B.Live{B.Plant{[], []}, s}):
  lag_items(~no_work, ~Mute, ~Mute, ~no_plant, ~no_rate, ~no_rate, ~no_state, ~no_stock, ~no_stock, ~zero, ~unity, ~zero, ~zero,
    ~(+e => {==}), ~no_turn, ~(+e => {==}), ~(+e => {==}), ~(+e => {==}), Mute{}, Mute{}, s, i)

def used_sells(+s: B.State, +i: no_state(Mute{}, Mute{}, none(), s)) -> SellsAny(~no_work, ~no_work, 0n, R.Rate{0n, 0n}, R.Rate{0n, 0n}, B.Live{B.Plant{[], []}, s}):
  sells_any(~no_work, ~no_work, ~Mute, ~Mute, ~no_plant, ~no_rate, ~no_rate, ~no_state, ~no_stock, ~zero,
    ~(+e => {==}), ~no_stage, ~(+e => +g => +o => +s => +i => {==}), Mute{}, Mute{}, s, i)
