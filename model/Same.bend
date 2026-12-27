import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Bytes.bend as Y
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Msch.bend as Msch
import ./Place.bend as P
import ./Rate.bend as R
import ./Runs.bend as Runs
import ./Service.bend as V

# Layouts that serve alike. `keep_runs` is the invariance Lift.generate asks
# for: norm keeps service. `simple_runs` says which link lists a search needs:
# only one per set of tiles, up to the choice of the smelters it powers.
#
# Both work the same way. If the trial accepts a layout and its node is on the
# grid, the changed layout starts as the same machine in the same state.
# Otherwise it never delivers, and `frugal` settles the rest.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def both(-X: Data, -Y: Data, x: X, y: Y) -> M.Both(X, Y):
  (x, y)

def left(-X: Data, -Y: Data, p: M.Both(X, Y)) -> X:
  (x, y) = p
  x

def right(-X: Data, -Y: Data, p: M.Both(X, Y)) -> Y:
  (x, y) = p
  y

# The supply is never overdrawn
# -----------------------------

# Taken items and the feed's stock, in units of 1 / unit, against what came in.
def Paid(+unit: Nat, +income: Nat, f: M.Fill) -> Data:
  match f:
    case M.Fill{level, count, w}:
      I.covers(Nat.add(Nat.mul(count, unit), level), income)

# Moving one unit from the stock to the count changes nothing.
def move_unit(+unit: Nat, +level: Nat, +x: Nat, e: Yes(Nat.is_le(unit, level))) ->
    {Nat.add(Nat.add(unit, x), Nat.sub(level, unit)) == Nat.add(x, level) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.add(unit, x), Nat.sub(level, unit)), Nat.add(Nat.add(unit, Nat.sub(level, unit)), x),
    Nat.add(x, level), C.nat_right(unit, x, Nat.sub(level, unit)),
    %Equal.sym(Nat, Nat.add(unit, Nat.sub(level, unit)), level, A.add_sub_of_le(unit, level, e)) :
      {Nat.add(_, x) == Nat.add(x, level) : Nat}
    A.add_comm(level, x))

def took_paid(took: Maybe<&2, M.Work>, +level: Nat, +unit: Nat, +count: Nat, -w: M.Work, -income: Nat,
  e: Yes(Nat.is_le(unit, level)), ok: I.covers(Nat.add(Nat.mul(count, unit), level), income)) ->
    Paid(unit, income, M.fed(took, level, unit, count, w)):
  match took:
    case None{}:
      ok
    case Some{v}:
      %Equal.sym(Nat, Nat.add(Nat.add(unit, Nat.mul(count, unit)), Nat.sub(level, unit)),
        Nat.add(Nat.mul(count, unit), level), move_unit(unit, level, Nat.mul(count, unit), e)) : I.covers(_, income)
      ok

def fed_paid(end: Bool, exit: M.Exit, item: M.Item, +level: Nat, +unit: Nat, +count: Nat, +w: M.Work, -income: Nat,
  e: {Nat.is_le(unit, level) == end : Bool}, ok: I.covers(Nat.add(Nat.mul(count, unit), level), income)) ->
    Paid(unit, income, M.fed(M.exits(end, exit, item, w), level, unit, count, w)):
  match end:
    case True{}:
      took_paid(M.offer(exit, item, w), level, unit, count, w, income, e, ok)
    case False{}:
      ok

def fill_go_paid(n: Nat, +port: Nat, +unit: Nat, +item: M.Item, f: M.Fill, -income: Nat, ok: Paid(unit, income, f)) ->
    Paid(unit, income, M.fill.go(n, port, unit, item, f)):
  match n:
    case 0n:
      ok
    case 1n+p:
      match f:
        case M.Fill{+level, +count, +w}:
          fill_go_paid(p, port, unit, item, M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w),
              level, unit, count, w), income,
            fed_paid(Nat.is_le(unit, level), M.Into{port, False{}}, item, level, unit, count, w, income, {==}, ok))

def capped_paid(+unit: Nat, f: M.Fill, +income: Nat, ok: Paid(unit, income, f)) -> Paid(unit, income, M.capped(unit, f)):
  match f:
    case M.Fill{+level, +count, w}:
      C.le_trans(Nat.add(Nat.mul(count, unit), Nat.min(level, Nat.mul(5n, unit))), Nat.add(Nat.mul(count, unit), level),
        income,
        I.combine(Nat.mul(count, unit), Nat.mul(count, unit), Nat.min(level, Nat.mul(5n, unit)), level,
          C.le_refl(Nat.mul(count, unit)),
          A.covers_of_le(Nat.min(level, Nat.mul(5n, unit)), level, P.min_le_l(level, Nat.mul(5n, unit)))), ok)

def rate_of(f: M.Feed) -> R.Rate:
  match f:
    case M.Feed{port, rate}:
      rate

def fill_paid(f: M.Feed, +item: M.Item, +level: Nat, +w: M.Work) ->
    Paid(R.den(rate_of(f)), Nat.add(R.num(rate_of(f)), level), M.fill(f, item, level, w)):
  match f:
    case M.Feed{None{}, +rate}:
      capped_paid(R.den(rate), M.Fill{Nat.add(R.num(rate), level), 0n, w}, Nat.add(R.num(rate), level),
        C.le_refl(Nat.add(R.num(rate), level)))
    case M.Feed{Some{+i}, +rate}:
      capped_paid(R.den(rate), M.fill.go(3n, i, R.den(rate), item, M.Fill{Nat.add(R.num(rate), level), 0n, w}),
        Nat.add(R.num(rate), level),
        fill_go_paid(3n, i, R.den(rate), item, M.Fill{Nat.add(R.num(rate), level), 0n, w},
          Nat.add(R.num(rate), level), C.le_refl(Nat.add(R.num(rate), level))))

# Both feeds of one tick.
def Spent(+u: Nat, +a: Nat, +v: Nat, +b: Nat, r: M.After) -> Data:
  match r:
    case M.After{M.State{cells, order, coal, sand, clock, fault}, M.Report{s, x, y}}:
      M.Both(I.covers(Nat.add(Nat.mul(x, u), coal), a), I.covers(Nat.add(Nat.mul(y, v), sand), b))

def close_spent(m: M.Machine, w: M.Work, -coal: Nat, -x: Nat, -sand: Nat, -y: Nat, -clock: Nat, -fault: Bool,
  -u: Nat, -a: Nat, -v: Nat, -b: Nat, one: I.covers(Nat.add(Nat.mul(x, u), coal), a),
  two: I.covers(Nat.add(Nat.mul(y, v), sand), b)) -> Spent(u, a, v, b, M.close(m, w, coal, x, sand, y, clock, fault)):
  match m w:
    case M.Machine{parts, cf, sf} M.Work{cells, done, todo, sold, wrong, lost}:
      (one, two)

def sand_spent(+m: M.Machine, f: M.Fill, -coal: Nat, -x: Nat, +clock: Nat, -fault: Bool, -u: Nat, -a: Nat, -v: Nat,
  -b: Nat, one: I.covers(Nat.add(Nat.mul(x, u), coal), a), two: Paid(v, b, f)) ->
    Spent(u, a, v, b, M.with_sand(m, f, coal, x, clock, fault)):
  match m f:
    case M.Machine{+parts, +cf, +sf} M.Fill{sand, y, w}:
      close_spent(M.Machine{parts, cf, sf},
        M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w), coal, x, sand, y, clock,
        fault, u, a, v, b, one, two)

def coal_feed(m: M.Machine) -> M.Feed:
  match m:
    case M.Machine{parts, coal, sand}:
      coal

def sand_feed(m: M.Machine) -> M.Feed:
  match m:
    case M.Machine{parts, coal, sand}:
      sand

def coal_spent(+m: M.Machine, f: M.Fill, +sand: Nat, +clock: Nat, -fault: Bool, -u: Nat, -a: Nat, one: Paid(u, a, f)) ->
    Spent(u, a, R.den(rate_of(sand_feed(m))), Nat.add(R.num(rate_of(sand_feed(m))), sand),
      M.with_coal(m, f, sand, clock, fault)):
  match m f:
    case M.Machine{+parts, +cf, +sf} M.Fill{coal, x, +w}:
      sand_spent(M.Machine{parts, cf, sf}, M.fill(sf, M.Sand{}, sand, w), coal, x, clock, fault, u, a,
        R.den(rate_of(sf)), Nat.add(R.num(rate_of(sf)), sand), one, fill_paid(sf, M.Sand{}, sand, w))

def coal_rate(x: M.Live) -> R.Rate:
  match x:
    case M.Live{m, s}:
      rate_of(coal_feed(m))

def sand_rate(x: M.Live) -> R.Rate:
  match x:
    case M.Live{m, s}:
      rate_of(sand_feed(m))

def coal_stock(x: M.Live) -> Nat:
  match x:
    case M.Live{m, M.State{cells, order, coal, sand, clock, fault}}:
      coal

def sand_stock(x: M.Live) -> Nat:
  match x:
    case M.Live{m, M.State{cells, order, coal, sand, clock, fault}}:
      sand

def tick_spent(+m: M.Machine, s: M.State) ->
    Spent(R.den(rate_of(coal_feed(m))), Nat.add(R.num(rate_of(coal_feed(m))), coal_stock(M.Live{m, s})),
      R.den(rate_of(sand_feed(m))), Nat.add(R.num(rate_of(sand_feed(m))), sand_stock(M.Live{m, s})), M.tick(m, s)):
  match m s:
    case M.Machine{+parts, +cf, +sf} M.State{+cells, +order, +coal, +sand, +clock, +fault}:
      coal_spent(M.Machine{parts, cf, sf},
        M.fill(cf, M.Coal{}, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}}), sand, M.later(clock), fault,
        R.den(rate_of(cf)), Nat.add(R.num(rate_of(cf)), coal),
        fill_paid(cf, M.Coal{}, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}}))

def coal_part(-m: M.Machine, -u: Nat, -a: Nat, -v: Nat, -b: Nat, r: M.After, ok: Spent(u, a, v, b, r)) ->
    I.covers(Nat.add(Nat.mul(M.coal_in(M.report_of(r)), u), coal_stock(M.after(m, r))), a):
  match r:
    case M.After{M.State{cells, order, coal, sand, clock, fault}, M.Report{s, x, y}}:
      (one, two) = ok
      one

def sand_part(-m: M.Machine, -u: Nat, -a: Nat, -v: Nat, -b: Nat, r: M.After, ok: Spent(u, a, v, b, r)) ->
    I.covers(Nat.add(Nat.mul(M.sand_in(M.report_of(r)), v), sand_stock(M.after(m, r))), b):
  match r:
    case M.After{M.State{cells, order, coal, sand, clock, fault}, M.Report{s, x, y}}:
      (one, two) = ok
      two

def coal_pays(x: M.Live) ->
    I.covers(Nat.add(Nat.mul(M.coal(x), R.den(coal_rate(x))), coal_stock(M.step(x))), Nat.add(R.num(coal_rate(x)), coal_stock(x))):
  match x:
    case M.Live{+m, +s}:
      coal_part(m, R.den(rate_of(coal_feed(m))), Nat.add(R.num(rate_of(coal_feed(m))), coal_stock(M.Live{m, s})),
        R.den(rate_of(sand_feed(m))), Nat.add(R.num(rate_of(sand_feed(m))), sand_stock(M.Live{m, s})), M.tick(m, s),
        tick_spent(m, s))

def sand_pays(x: M.Live) ->
    I.covers(Nat.add(Nat.mul(M.sand(x), R.den(sand_rate(x))), sand_stock(M.step(x))), Nat.add(R.num(sand_rate(x)), sand_stock(x))):
  match x:
    case M.Live{+m, +s}:
      sand_part(m, R.den(rate_of(coal_feed(m))), Nat.add(R.num(rate_of(coal_feed(m))), coal_stock(M.Live{m, s})),
        R.den(rate_of(sand_feed(m))), Nat.add(R.num(rate_of(sand_feed(m))), sand_stock(M.Live{m, s})), M.tick(m, s),
        tick_spent(m, s))

def after_rates(-m: M.Machine, r: M.After) ->
    M.Both({coal_rate(M.after(m, r)) == rate_of(coal_feed(m)) : R.Rate},
      {sand_rate(M.after(m, r)) == rate_of(sand_feed(m)) : R.Rate}):
  match r:
    case M.After{s, report}:
      ({==}, {==})

def coal_keeps(x: M.Live) -> {coal_rate(M.step(x)) == coal_rate(x) : R.Rate}:
  match x:
    case M.Live{+m, +s}:
      left({coal_rate(M.after(m, M.tick(m, s))) == rate_of(coal_feed(m)) : R.Rate},
        {sand_rate(M.after(m, M.tick(m, s))) == rate_of(sand_feed(m)) : R.Rate}, after_rates(m, M.tick(m, s)))

def sand_keeps(x: M.Live) -> {sand_rate(M.step(x)) == sand_rate(x) : R.Rate}:
  match x:
    case M.Live{+m, +s}:
      right({coal_rate(M.after(m, M.tick(m, s))) == rate_of(coal_feed(m)) : R.Rate},
        {sand_rate(M.after(m, M.tick(m, s))) == rate_of(sand_feed(m)) : R.Rate}, after_rates(m, M.tick(m, s)))

# One tick more: x taken now, rest later.
def budget_step(+u: Nat, +x: Nat, +later: Nat, +num: Nat, +n: Nat, +now: Nat, +next: Nat,
  one: I.covers(Nat.add(Nat.mul(x, u), next), Nat.add(num, now)),
  more: I.covers(Nat.mul(later, u), Nat.add(Nat.mul(n, num), next))) ->
    I.covers(Nat.mul(Nat.add(x, later), u), Nat.add(Nat.add(num, Nat.mul(n, num)), now)):
  %Equal.sym(Nat, Nat.mul(Nat.add(x, later), u), Nat.add(Nat.mul(x, u), Nat.mul(later, u)), A.add_mul(x, later, u)) :
    I.covers(_, Nat.add(Nat.add(num, Nat.mul(n, num)), now))
  C.le_trans(Nat.add(Nat.mul(x, u), Nat.mul(later, u)), Nat.add(Nat.mul(x, u), Nat.add(next, Nat.mul(n, num))),
    Nat.add(Nat.add(num, Nat.mul(n, num)), now),
    I.combine(Nat.mul(x, u), Nat.mul(x, u), Nat.mul(later, u), Nat.add(next, Nat.mul(n, num)), C.le_refl(Nat.mul(x, u)),
      %A.add_comm(Nat.mul(n, num), next) : I.covers(Nat.mul(later, u), _)
      more),
    %A.add_assoc(Nat.mul(x, u), next, Nat.mul(n, num)) : I.covers(_, Nat.add(Nat.add(num, Nat.mul(n, num)), now))
    %C.nat_right(num, now, Nat.mul(n, num)) : I.covers(Nat.add(Nat.add(Nat.mul(x, u), next), Nat.mul(n, num)), _)
    I.combine(Nat.add(Nat.mul(x, u), next), Nat.add(num, now), Nat.mul(n, num), Nat.mul(n, num), one,
      C.le_refl(Nat.mul(n, num))))

# Over any horizon.
def within_supply(~out: M.Live -> Nat, ~rate: M.Live -> R.Rate, ~stock: M.Live -> Nat,
  ~keeps: @x:M.Live -> {rate(M.step(x)) == rate(x) : R.Rate},
  ~pays: @x:M.Live -> I.covers(Nat.add(Nat.mul(out(x), R.den(rate(x))), stock(M.step(x))), Nat.add(R.num(rate(x)), stock(x))),
  n: Nat, +x: M.Live) ->
    I.covers(Nat.mul(C.made(~M.Live, ~M.step, ~out, n, x), R.den(rate(x))), Nat.add(Nat.mul(n, R.num(rate(x))), stock(x))):
  match n:
    case 0n:
      Unit{}
    case 1n++p:
      budget_step(R.den(rate(x)), out(x), C.made(~M.Live, ~M.step, ~out, p, M.step(x)), R.num(rate(x)), p, stock(x),
        stock(M.step(x)), pays(x),
        %keeps(x) : I.covers(Nat.mul(C.made(~M.Live, ~M.step, ~out, p, M.step(x)), R.den(_)),
          Nat.add(Nat.mul(p, R.num(_)), stock(M.step(x))))
        within_supply(~out, ~rate, ~stock, ~keeps, ~pays, p, M.step(x)))

# n copies, each fed 1 / n of the supply.
def shared_num(r: R.Rate, -k: Nat) -> {R.num(R.per_tick(M.share(r, k))) == R.num(R.per_tick(r)) : Nat}:
  match r:
    case R.Rate{n, p}:
      {==}

def shared_den(r: R.Rate, +k: Nat) ->
    {R.den(R.per_tick(M.share(r, k))) == Nat.mul(1n+k, R.den(R.per_tick(r))) : Nat}:
  match r:
    case R.Rate{n, +p}:
      Equal.trans(Nat, Nat.mul(60n, Nat.mul(1n+k, 1n+p)), Nat.mul(Nat.mul(60n, 1n+k), 1n+p),
        Nat.mul(1n+k, Nat.mul(60n, 1n+p)),
        Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+k), 1n+p), Nat.mul(60n, Nat.mul(1n+k, 1n+p)), A.mul_assoc(60n, 1n+k, 1n+p)),
        %A.mul_comm(1n+k, 60n) : {Nat.mul(_, 1n+p) == Nat.mul(1n+k, Nat.mul(60n, 1n+p)) : Nat}
        A.mul_assoc(1n+k, 60n, 1n+p))

def all_copies(+d: Nat, +n: Nat, +made: Nat, +num: Nat, +t: Nat,
  one: I.covers(Nat.mul(made, Nat.mul(n, d)), Nat.add(Nat.mul(t, num), 0n))) ->
    I.covers(Nat.mul(d, Nat.mul(n, made)), Nat.add(Nat.mul(num, t), 0n)):
  %A.mul_comm(t, num) : I.covers(Nat.mul(d, Nat.mul(n, made)), Nat.add(_, 0n))
  %Equal.trans(Nat, Nat.mul(made, Nat.mul(n, d)), Nat.mul(Nat.mul(n, d), made), Nat.mul(d, Nat.mul(n, made)),
      A.mul_comm(made, Nat.mul(n, d)),
      %A.mul_comm(d, n) : {Nat.mul(_, made) == Nat.mul(d, Nat.mul(n, made)) : Nat}
      A.mul_assoc(d, n, made)) : I.covers(_, Nat.add(Nat.mul(t, num), 0n))
  one

# x is a print's start, fed the share r / (1 + k).
def draws_ok(~out: M.Live -> Nat, ~rate: M.Live -> R.Rate, ~stock: M.Live -> Nat,
  ~keeps: @x:M.Live -> {rate(M.step(x)) == rate(x) : R.Rate},
  ~pays: @x:M.Live -> I.covers(Nat.add(Nat.mul(out(x), R.den(rate(x))), stock(M.step(x))), Nat.add(R.num(rate(x)), stock(x))),
  +r: R.Rate, +k: Nat, +x: M.Live, +fed: {rate(x) == R.per_tick(M.share(r, k)) : R.Rate}, +none: {stock(x) == 0n : Nat},
  +t: Nat) ->
    I.covers(Nat.mul(R.den(R.per_tick(r)), V.fleet_made(~M.Live, ~M.step, ~out, t, V.copies(M.Live, 1n+k, x))),
      Nat.add(Nat.mul(R.num(R.per_tick(r)), t), 0n)):
  +made = C.made(~M.Live, ~M.step, ~out, t, x)
  %Equal.sym(Nat, V.fleet_made(~M.Live, ~M.step, ~out, t, V.copies(M.Live, 1n+k, x)), Nat.mul(1n+k, made),
    V.copies_made(~M.Live, ~M.step, ~out, t, 1n+k, x)) :
      I.covers(Nat.mul(R.den(R.per_tick(r)), _), Nat.add(Nat.mul(R.num(R.per_tick(r)), t), 0n))
  all_copies(R.den(R.per_tick(r)), 1n+k, made, R.num(R.per_tick(r)), t,
    %shared_den(r, k) : I.covers(Nat.mul(made, _), Nat.add(Nat.mul(t, R.num(R.per_tick(r))), 0n))
    %shared_num(r, k) : I.covers(Nat.mul(made, R.den(R.per_tick(M.share(r, k)))), Nat.add(Nat.mul(t, _), 0n))
    %fed : I.covers(Nat.mul(made, R.den(_)), Nat.add(Nat.mul(t, R.num(_)), 0n))
    %none : I.covers(Nat.mul(made, R.den(rate(x))), Nat.add(Nat.mul(t, R.num(rate(x))), _))
    within_supply(~out, ~rate, ~stock, ~keeps, ~pays, t, x))

# So only silicon needs checking
# ------------------------------

def Delivers(+q: R.Request, +l: Game.Layout, +n: Nat) -> Type:
  match q:
    case R.Request{wanted, coal, sand}:
      V.delivers(~M.Live, ~M.step, ~M.silicon, R.per_tick(wanted), M.init(Runs.job(R.Request{wanted, coal, sand}, l, n)), n)

def asm_coal(+ts: +List<Game.Tile>, b: M.Box, w: R.Rate, c: R.Rate, s: R.Rate, +k: Nat) ->
    {rate_of(coal_feed(M.assemble(ts, b, M.Nominal{}, M.split(R.Request{w, c, s}, k)))) == R.per_tick(M.share(c, k)) : R.Rate}:
  match b:
    case M.Box{x, y, z}:
      {==}

def asm_sand(+ts: +List<Game.Tile>, b: M.Box, w: R.Rate, c: R.Rate, s: R.Rate, +k: Nat) ->
    {rate_of(sand_feed(M.assemble(ts, b, M.Nominal{}, M.split(R.Request{w, c, s}, k)))) == R.per_tick(M.share(s, k)) : R.Rate}:
  match b:
    case M.Box{x, y, z}:
      {==}

# No copies draw nothing.
def none_made(~out: M.Live -> Nat, t: Nat) ->
    {V.fleet_made(~M.Live, ~M.step, ~out, t, Nil{}) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      none_made(~out, p)

def none_drawn(~out: M.Live -> Nat, +r: R.Rate, +t: Nat) ->
    I.covers(Nat.mul(R.den(r), V.fleet_made(~M.Live, ~M.step, ~out, t, Nil{})), Nat.add(Nat.mul(R.num(r), t), 0n)):
  %Equal.sym(Nat, V.fleet_made(~M.Live, ~M.step, ~out, t, Nil{}), 0n, none_made(~out, t)) :
    I.covers(Nat.mul(R.den(r), _), Nat.add(Nat.mul(R.num(r), t), 0n))
  %Equal.sym(Nat, Nat.mul(R.den(r), 0n), 0n, A.mul_zero(R.den(r))) : I.covers(_, Nat.add(Nat.mul(R.num(r), t), 0n))
  Unit{}

def init_coal(+l: Game.Layout, +w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) ->
    {coal_rate(M.init(M.Job{l, M.split(R.Request{w, c, s}, k), M.Nominal{}})) == R.per_tick(M.share(c, k)) : R.Rate}:
  match l:
    case Game.Layout{a, b, +ts}:
      asm_coal(ts, M.box_of(ts), w, c, s, k)

def init_sand(+l: Game.Layout, +w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) ->
    {sand_rate(M.init(M.Job{l, M.split(R.Request{w, c, s}, k), M.Nominal{}})) == R.per_tick(M.share(s, k)) : R.Rate}:
  match l:
    case Game.Layout{a, b, +ts}:
      asm_sand(ts, M.box_of(ts), w, c, s, k)

def coal_given(+l: Game.Layout, +w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) ->
    {coal_rate(M.init(Runs.job(R.Request{w, c, s}, l, 1n+k))) == R.per_tick(M.share(c, k)) : R.Rate}:
  %P.sub_zero(k) : {coal_rate(M.init(Runs.job(R.Request{w, c, s}, l, 1n+k))) == R.per_tick(M.share(c, _)) : R.Rate}
  init_coal(l, w, c, s, Nat.sub(k, 0n))

def sand_given(+l: Game.Layout, +w: R.Rate, +c: R.Rate, +s: R.Rate, +k: Nat) ->
    {sand_rate(M.init(Runs.job(R.Request{w, c, s}, l, 1n+k))) == R.per_tick(M.share(s, k)) : R.Rate}:
  %P.sub_zero(k) : {sand_rate(M.init(Runs.job(R.Request{w, c, s}, l, 1n+k))) == R.per_tick(M.share(s, _)) : R.Rate}
  init_sand(l, w, c, s, Nat.sub(k, 0n))

# The first law: the feeds never give more than their share.
law frugal:
  for q: R.Request
  for +l: Game.Layout
  for n: Nat
  for ok: Delivers(q, l, n)
  Runs.runs(q, l, n)

def frugal(q, l, n, ok):
  match q n:
    case R.Request{w, c, s} 0n:
      (ok, ((0n, t => none_drawn(~M.coal, R.per_tick(c), t)), (0n, t => none_drawn(~M.sand, R.per_tick(s), t))))
    case R.Request{+w, +c, +s} 1n++k:
      (ok, ((0n, t => draws_ok(~M.coal, ~coal_rate, ~coal_stock, ~coal_keeps, ~coal_pays, c, k,
              M.init(Runs.job(R.Request{w, c, s}, l, 1n+k)), coal_given(l, w, c, s, k), {==}, t)),
            (0n, t => draws_ok(~M.sand, ~sand_rate, ~sand_stock, ~sand_keeps, ~sand_pays, s, k,
              M.init(Runs.job(R.Request{w, c, s}, l, 1n+k)), sand_given(l, w, c, s, k), {==}, t))))

# Prints that deliver nothing
# ---------------------------

def Barren(+q: R.Request, +l: Game.Layout, +n: Nat) -> Type:
  @t:Nat -> {C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(Runs.job(q, l, n))) == 0n : Nat}

# If such a print meets a request, anything does: the request is for nothing.
def nothing_wanted(+num: Nat, +den: Nat, +n: Nat, +t: Nat, +c: Nat, +x: M.Live,
  none: {C.made(~M.Live, ~M.step, ~M.silicon, t, x) == 0n : Nat},
  ok: I.covers(Nat.mul(num, t), Nat.add(Nat.mul(den, V.fleet_made(~M.Live, ~M.step, ~M.silicon, t, V.copies(M.Live, n, x))), c))) ->
    I.covers(Nat.mul(num, t), c):
  %Equal.trans(Nat, Nat.mul(den, V.fleet_made(~M.Live, ~M.step, ~M.silicon, t, V.copies(M.Live, n, x))), Nat.mul(den, 0n), 0n,
      Equal.cong(Nat, Nat, y => Nat.mul(den, y), V.fleet_made(~M.Live, ~M.step, ~M.silicon, t, V.copies(M.Live, n, x)), 0n,
        Equal.trans(Nat, V.fleet_made(~M.Live, ~M.step, ~M.silicon, t, V.copies(M.Live, n, x)),
          Nat.mul(n, C.made(~M.Live, ~M.step, ~M.silicon, t, x)), 0n, V.copies_made(~M.Live, ~M.step, ~M.silicon, t, n, x),
          %Equal.sym(Nat, C.made(~M.Live, ~M.step, ~M.silicon, t, x), 0n, none) : {Nat.mul(n, _) == 0n : Nat}
          A.mul_zero(n))),
      A.mul_zero(den)) : I.covers(Nat.mul(num, t), Nat.add(_, c))
  ok

def barren_delivers(q: R.Request, +l: Game.Layout, +k: Game.Layout, +n: Nat, none: Barren(q, l, n), ok: Delivers(q, l, n)) ->
    Delivers(q, k, n):
  match q:
    case R.Request{+w, +c, +s}:
      (+slack, holds) = ok
      (slack, +t => I.prepend(Nat.mul(R.num(R.per_tick(w)), t),
        Nat.mul(R.den(R.per_tick(w)), V.fleet_made(~M.Live, ~M.step, ~M.silicon, t,
          V.copies(M.Live, n, M.init(Runs.job(R.Request{w, c, s}, k, n))))), slack,
        nothing_wanted(R.num(R.per_tick(w)), R.den(R.per_tick(w)), n, t, slack,
          M.init(Runs.job(R.Request{w, c, s}, l, n)), none(t), holds(t))))

def silicon_part(q: R.Request, -l: Game.Layout, -n: Nat, ok: Runs.runs(q, l, n)) -> Delivers(q, l, n):
  match q:
    case R.Request{w, c, s}:
      (a, b) = ok
      a

def barren_runs(+q: R.Request, +l: Game.Layout, +k: Game.Layout, +n: Nat, none: Barren(q, l, n), ok: Runs.runs(q, l, n)) ->
    Runs.runs(q, k, n):
  frugal(q, k, n, barren_delivers(q, l, k, n, none, silicon_part(q, l, n, ok)))

# The same start runs the same.
def same_start(q: R.Request, -l: Game.Layout, -k: Game.Layout, -n: Nat,
  e: {M.init(Runs.job(q, l, n)) == M.init(Runs.job(q, k, n)) : M.Live}, ok: Runs.runs(q, l, n)) -> Runs.runs(q, k, n):
  %e : V.serves(~M.Live, ~M.step, ~M.silicon, ~M.coal, ~M.sand, q, _, n)
  ok

def flag(b: Bool, e: {b == False{} : Bool}) -> Yes(Bool.not(b)):
  %Equal.sym(Bool, b, False{}, e) : Yes(Bool.not(_))
  {==}

def rejected(+q: R.Request, +l: Game.Layout, +n: Nat, +e: {M.trial(l) == False{} : Bool}) -> Barren(q, l, n):
  t => M.faulted_makes_none(t, M.init(Runs.job(q, l, n)), flag(M.trial(l), e))

# Without power nothing is smelted
# --------------------------------

def Zero(n: Nat) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+p:
      Empty

def Ore(i: M.Item) -> Data:
  match i:
    case M.Silicon{}:
      Empty
    case o:
      Unit

def Raw(l: M.Load) -> Data:
  match l:
    case M.Empty{}:
      Unit
    case M.One{a, p}:
      Ore(a)
    case M.Two{a, p, b, q}:
      M.Both(Ore(a), Ore(b))
    case M.Three{a, p, b, q, c, r}:
      M.Both(Ore(a), M.Both(Ore(b), Ore(c)))

def Cold(c: M.Cell) -> Data:
  match c:
    case M.Belt{load, low, nap}:
      Raw(load)
    case M.Smelt{coal, sand, made, progress, turn}:
      Zero(made)
    case M.Still{}:
      Unit

def AllCold(cs: +List<M.Cell>) -> Data:
  match cs:
    case Nil{}:
      Unit
    case Con{c, t}:
      M.Both(Cold(c), AllCold(t))

def Dull(w: M.Work) -> Data:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      M.Both(AllCold(cells), Zero(sold))

def Dark(p: M.Part) -> Data:
  match p:
    case M.Oven{on, gain, full, outs}:
      {on == False{} : Bool}
    case o:
      Unit

def AllDark(ps: +List<M.Part>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{p, t}:
      M.Both(Dark(p), AllDark(t))

def MaybeCold(o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{c}:
      Cold(c)

def MaybeRaw(o: Maybe<&2, M.Load>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{c}:
      Raw(c)

def MaybeDull(o: Maybe<&2, M.Work>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{w}:
      Dull(w)

def MaybeDark(o: Maybe<&2, M.Part>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{p}:
      Dark(p)

def Still(r: M.Moved) -> Data:
  match r:
    case M.Moved{c, w}:
      M.Both(Cold(c), Dull(w))

def cold_get(cs: +List<M.Cell>, i: Nat, ok: AllCold(cs)) -> MaybeCold(List.get(&2, M.Cell, cs, i)):
  match cs i:
    case Nil{} i:
      Unit{}
    case Con{c, t} 0n:
      (a, b) = ok
      a
    case Con{c, t} 1n+j:
      (a, b) = ok
      cold_get(t, j, b)

def dark_get(ps: +List<M.Part>, i: Nat, ok: AllDark(ps)) -> MaybeDark(List.get(&2, M.Part, ps, i)):
  match ps i:
    case Nil{} i:
      Unit{}
    case Con{c, t} 0n:
      (a, b) = ok
      a
    case Con{c, t} 1n+j:
      (a, b) = ok
      dark_get(t, j, b)

def cold_set(cs: +List<M.Cell>, i: Nat, -x: M.Cell, ok: AllCold(cs), new: Cold(x)) -> AllCold(List.set(&2, M.Cell, cs, i, x)):
  match cs i:
    case Nil{} i:
      Unit{}
    case Con{c, t} 0n:
      (a, b) = ok
      (new, b)
    case Con{c, t} 1n+j:
      (a, b) = ok
      (a, cold_set(t, j, x, b, new))

def push_raw(l: M.Load, item: M.Item, -y: U32, ok: Raw(l), new: Ore(item)) -> MaybeRaw(M.push(l, item, y)):
  match l:
    case M.Empty{}:
      new
    case M.One{a, p}:
      (ok, new)
    case M.Two{a, p, b, q}:
      (x, z) = ok
      (x, (z, new))
    case M.Three{a, p, b, q, c, r}:
      Unit{}

def woken_cold(-low: U32, l: Maybe<&2, M.Load>, ok: MaybeRaw(l)) -> MaybeCold(M.woken(low, l)):
  match l:
    case None{}:
      Unit{}
    case Some{x}:
      ok

def enter_cold(free: Bool, +l: M.Load, +item: M.Item, y: U32, -low: U32, ok: Raw(l), new: Ore(item)) ->
    MaybeCold(M.enter(free, l, item, y, low)):
  match free:
    case True{}:
      woken_cold(low, M.push(l, item, y), push_raw(l, item, y, ok, new))
    case False{}:
      Unit{}

def coal_cold(room: Bool, -coal: Nat, -sand: Nat, -made: Nat, -p: U32, -t: Nat, ok: Zero(made)) ->
    MaybeCold(M.add_coal(room, coal, sand, made, p, t)):
  match room:
    case True{}:
      ok
    case False{}:
      Unit{}

def sand_cold(room: Bool, -coal: Nat, -sand: Nat, -made: Nat, -p: U32, -t: Nat, ok: Zero(made)) ->
    MaybeCold(M.add_sand(room, coal, sand, made, p, t)):
  match room:
    case True{}:
      ok
    case False{}:
      Unit{}

def receive_cold(c: M.Cell, +side: Bool, item: M.Item, ok: Cold(c), new: Ore(item)) -> MaybeCold(M.receive(c, side, item)):
  match c:
    case M.Belt{load, +low, nap}:
      enter_cold(M.open(low, side), load, item, M.entry(side), low, ok, new)
    case M.Smelt{+coal, +sand, made, p, t}:
      match item:
        case M.Coal{}:
          coal_cold(Nat.is_lt(coal, 10n), coal, sand, made, p, t, ok)
        case M.Sand{}:
          sand_cold(Nat.is_lt(sand, 10n), coal, sand, made, p, t, ok)
        case M.Silicon{}:
          Unit{}
    case M.Still{}:
      Unit{}

def stored_dull(got: Maybe<&2, M.Cell>, -woke: Bool, i: Nat, w: M.Work, new: MaybeCold(got), ok: Dull(w)) ->
    MaybeDull(M.stored(got, woke, i, w)):
  match got:
    case None{}:
      Unit{}
    case Some{c}:
      match w:
        case M.Work{cells, done, todo, sold, wrong, lost}:
          (a, b) = ok
          (cold_set(cells, i, c, a, new), b)

def hand_dull(target: Maybe<&2, M.Cell>, i: Nat, +side: Bool, +item: M.Item, w: M.Work, at: MaybeCold(target), new: Ore(item),
  ok: Dull(w)) -> MaybeDull(M.hand(target, i, side, item, w)):
  match target:
    case None{}:
      Unit{}
    case Some{+c}:
      stored_dull(M.receive(c, side, item), M.asleep(c), i, w, receive_cold(c, side, item, at, new), ok)

def ship_dull(item: M.Item, w: M.Work, new: Ore(item), ok: Dull(w)) -> Dull(M.ship(item, w)):
  match item w:
    case M.Silicon{} w:
      match new:
    case M.Coal{} M.Work{cells, done, todo, sold, wrong, lost}:
      ok
    case M.Sand{} M.Work{cells, done, todo, sold, wrong, lost}:
      ok

def offer_dull(exit: M.Exit, item: M.Item, w: M.Work, new: Ore(item), ok: Dull(w)) -> MaybeDull(M.offer(exit, item, w)):
  match exit:
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      ship_dull(item, w, new, ok)
    case M.Into{+i, side}:
      match w:
        case M.Work{+cells, done, todo, sold, wrong, lost}:
          (+a, b) = ok
          hand_dull(List.get(&2, M.Cell, cells, i), i, side, item, M.Work{cells, done, todo, sold, wrong, lost},
            cold_get(cells, i, a), new, (a, b))

def exits_dull(end: Bool, exit: M.Exit, item: M.Item, w: M.Work, new: Ore(item), ok: Dull(w)) ->
    MaybeDull(M.exits(end, exit, item, w)):
  match end:
    case True{}:
      offer_dull(exit, item, w, new, ok)
    case False{}:
      Unit{}

def one_still(took: Maybe<&2, M.Work>, -a: M.Item, -p: U32, -w: M.Work, got: MaybeDull(took), x: Ore(a), ok: Dull(w)) ->
    Still(M.one.go(took, a, p, w)):
  match took:
    case Some{v}:
      (Unit{}, got)
    case None{}:
      (x, ok)

def move1_still(+a: M.Item, +p: U32, +exit: M.Exit, +w: M.Work, +x: Ore(a), +ok: Dull(w)) -> Still(M.move1(a, p, exit, w)):
  one_still(M.leave(p, exit, a, w), a, p, w, exits_dull(U32.is_le(M.one(), p), exit, a, w, x, ok), x, ok)

def two_still(took: Maybe<&2, M.Work>, -a: M.Item, -p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit,
  -w: M.Work, got: MaybeDull(took), x: Ore(a), +y: Ore(b), ok: Dull(w)) ->
    Still(M.two.go(took, a, p, b, q, speed, limit, exit, w)):
  match took:
    case Some{+v}:
      move1_still(b, M.lead(q, speed, limit), exit, v, y, got)
    case None{}:
      ((x, y), ok)

def move2_still(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +x: Ore(a),
  +y: Ore(b), +ok: Dull(w)) -> Still(M.move2(a, p, b, q, speed, limit, exit, w)):
  two_still(M.leave(p, exit, a, w), a, p, b, q, speed, limit, exit, w, exits_dull(U32.is_le(M.one(), p), exit, a, w, x, ok),
    x, y, ok)

def three_still(took: Maybe<&2, M.Work>, -a: M.Item, -p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32,
  +limit: U32, +exit: M.Exit, -w: M.Work, got: MaybeDull(took), x: Ore(a), +y: Ore(b), +z: Ore(c), ok: Dull(w)) ->
    Still(M.three.go(took, a, p, b, q, c, r, speed, limit, exit, w)):
  match took:
    case Some{+v}:
      move2_still(b, M.lead(q, speed, limit), c, r, speed, limit, exit, v, y, z, got)
    case None{}:
      ((x, (y, z)), ok)

def roll_still(load: M.Load, -nap: Nat, +speed: U32, +exit: M.Exit, +limit: U32, +w: M.Work, +new: Raw(load), +ok: Dull(w)) ->
    Still(M.roll(load, nap, speed, exit, limit, w)):
  match load:
    case M.Empty{}:
      (Unit{}, ok)
    case M.One{+a, +p}:
      move1_still(a, M.lead(p, speed, limit), exit, w, new, ok)
    case M.Two{+a, +p, +b, +q}:
      (x, y) = new
      move2_still(a, M.lead(p, speed, limit), b, q, speed, limit, exit, w, x, y, ok)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +x = {left(Ore(a), M.Both(Ore(b), Ore(c)), new) : Ore(a)}
      +m = {right(Ore(a), M.Both(Ore(b), Ore(c)), new) : M.Both(Ore(b), Ore(c))}
      +p1 = M.lead(p, speed, limit)
      three_still(M.leave(p1, exit, a, w), a, p1, b, q, c, r, speed, limit, exit, w,
        exits_dull(U32.is_le(M.one(), p1), exit, a, w, x, ok), x, left(Ore(b), Ore(c), m), right(Ore(b), Ore(c), m), ok)

def dump_still(fire: Bool, -outs: +List<M.Exit>, -coal: Nat, -sand: Nat, made: Nat, -p: U32, -t: Nat, -w: M.Work, new: Zero(made),
  ok: Dull(w)) -> Still(M.dump(fire, outs, M.Moved{M.Smelt{coal, sand, made, p, t}, w})):
  match fire made:
    case False{} made:
      (new, ok)
    case True{} 0n:
      (new, ok)
    case True{} 1n+k:
      match new:

def update_still(part: Maybe<&2, M.Part>, c: M.Cell, +fire: Bool, +w: M.Work, dark: MaybeDark(part), new: Cold(c), +ok: Dull(w)) ->
    Still(M.update(part, c, fire, w)):
  match part:
    case None{}:
      (new, ok)
    case Some{M.Fixed{}}:
      (new, ok)
    case Some{M.Track{+speed, +exit, +aligned}}:
      match c:
        case M.Belt{load, low, nap}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              roll_still(load, nap, speed, exit, M.limit(aligned, exit, cells), M.Work{cells, done, todo, sold, wrong, lost}, new, ok)
        case M.Smelt{coal, sand, made, p, t}:
          (new, ok)
        case M.Still{}:
          (new, ok)
    case Some{M.Oven{on, gain, full, outs}}:
      match c:
        case M.Smelt{coal, sand, made, p, t}:
          %Equal.sym(Bool, on, False{}, dark) :
            Still(M.dump(fire, outs, M.cook(_ && Nat.is_lt(made, 10n), coal, sand, made, p, t, gain, full, outs, w)))
          dump_still(fire, outs, coal, sand, made, p, t, w, new, ok)
        case M.Belt{load, low, nap}:
          (new, ok)
        case M.Still{}:
          (new, ok)

def requeue_dull(gone: Bool, c: M.Cell, i: Nat, w: M.Work, new: Cold(c), ok: Dull(w)) -> Dull(M.requeue(gone, c, i, w)):
  match gone w:
    case True{} M.Work{cells, done, todo, sold, wrong, lost}:
      (a, b) = ok
      (cold_set(cells, i, c, a, new), b)
    case False{} M.Work{cells, done, todo, sold, wrong, lost}:
      (a, b) = ok
      (cold_set(cells, i, c, a, new), b)

def settle_dull(i: Nat, r: M.Moved, ok: Still(r)) -> Dull(M.settle(i, r)):
  match r:
    case M.Moved{+c, w}:
      (a, b) = ok
      requeue_dull(M.asleep(c), c, i, w, a, b)

def visit_dull(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, i: Nat, +fire: Bool, +w: M.Work, new: MaybeCold(cell),
  dark: MaybeDark(part), +ok: Dull(w)) -> Dull(M.visit(cell, part, i, fire, w)):
  match cell:
    case None{}:
      match w:
        case M.Work{cells, done, todo, sold, wrong, lost}:
          ok
    case Some{+c}:
      settle_dull(i, M.update(part, c, fire, w), update_still(part, c, fire, w, dark, new, ok))

def run_dull(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, w: M.Work, +dark: AllDark(parts), ok: Dull(w)) ->
    Dull(M.run(fuel, parts, fire, w)):
  match fuel:
    case 0n:
      match w:
        case M.Work{cells, done, Nil{}, sold, wrong, lost}:
          ok
        case M.Work{cells, done, Con{i, t}, sold, wrong, lost}:
          ok
    case 1n+f:
      match w:
        case M.Work{cells, done, Nil{}, sold, wrong, lost}:
          ok
        case M.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          (+a, +b) = ok
          run_dull(f, parts, fire, M.visit(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost}), dark,
            visit_dull(List.get(&2, M.Cell, cells, i), List.get(&2, M.Part, parts, i), i, fire,
              M.Work{cells, done, rest, sold, wrong, lost}, cold_get(cells, i, a), dark_get(parts, i, dark), (a, b)))

def Filled(f: M.Fill) -> Data:
  match f:
    case M.Fill{level, count, w}:
      Dull(w)

def fed_dull(took: Maybe<&2, M.Work>, -level: Nat, -unit: Nat, -count: Nat, -w: M.Work, got: MaybeDull(took), ok: Dull(w)) ->
    Filled(M.fed(took, level, unit, count, w)):
  match took:
    case None{}:
      ok
    case Some{v}:
      got

def fill_go_dull(n: Nat, +port: Nat, +unit: Nat, +item: M.Item, f: M.Fill, +new: Ore(item), ok: Filled(f)) ->
    Filled(M.fill.go(n, port, unit, item, f)):
  match n:
    case 0n:
      ok
    case 1n+p:
      match f:
        case M.Fill{+level, +count, +w}:
          +k = ok
          fill_go_dull(p, port, unit, item, M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w), level, unit, count, w),
            new, fed_dull(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w), level, unit, count, w,
              exits_dull(Nat.is_le(unit, level), M.Into{port, False{}}, item, w, new, k), k))

def capped_dull(-unit: Nat, f: M.Fill, ok: Filled(f)) -> Filled(M.capped(unit, f)):
  match f:
    case M.Fill{level, count, w}:
      ok

def fill_dull(f: M.Feed, +item: M.Item, +level: Nat, +w: M.Work, new: Ore(item), ok: Dull(w)) -> Filled(M.fill(f, item, level, w)):
  match f:
    case M.Feed{None{}, rate}:
      ok
    case M.Feed{Some{+i}, +rate}:
      capped_dull(R.den(rate), M.fill.go(3n, i, R.den(rate), item, M.Fill{Nat.add(R.num(rate), level), 0n, w}),
        fill_go_dull(3n, i, R.den(rate), item, M.Fill{Nat.add(R.num(rate), level), 0n, w}, new, ok))

def parts_of(m: M.Machine) -> +List<M.Part>:
  match m:
    case M.Machine{ps, a, b}:
      ps

def Quiet(x: M.Live) -> Data:
  match x:
    case M.Live{m, M.State{cells, order, coal, sand, clock, fault}}:
      M.Both(AllDark(parts_of(m)), AllCold(cells))

def Idle(-m: M.Machine, r: M.After) -> Data:
  match r:
    case M.After{M.State{cells, order, coal, sand, clock, fault}, M.Report{a, b, c}}:
      M.Both(AllCold(cells), Zero(a))

def deliver_none(fault: Bool, -sold: Nat, ok: Zero(sold)) -> Zero(M.deliver(fault, sold)):
  match fault:
    case True{}:
      Unit{}
    case False{}:
      ok

def finish_idle(-m: M.Machine, fault: Bool, -cells: +List<M.Cell>, -order: +List<Nat>, -coal: Nat, -sand: Nat, -clock: Nat,
  -sold: Nat, -a: Nat, -b: Nat, x: AllCold(cells), y: Zero(sold)) ->
    Idle(m, M.finish(fault, cells, order, coal, sand, clock, sold, a, b)):
  (x, deliver_none(fault, sold, y))

def close_idle(m: M.Machine, w: M.Work, -coal: Nat, -x: Nat, -sand: Nat, -y: Nat, -clock: Nat, +fault: Bool, ok: Dull(w)) ->
    Idle(m, M.close(m, w, coal, x, sand, y, clock, fault)):
  match m w:
    case M.Machine{parts, +cf, +sf} M.Work{+cells, done, todo, sold, +wrong, +lost}:
      (a, b) = ok
      finish_idle(M.Machine{parts, cf, sf}, fault || (lost || (wrong || Bool.not(M.port_pure(cf, M.Coal{}, cells) &&
          M.port_pure(sf, M.Sand{}, cells)))), cells, List.reverse.go(&2, Nat, done, todo), coal, sand, clock, sold, x, y, a, b)

def sand_idle(+m: M.Machine, f: M.Fill, -coal: Nat, -x: Nat, +clock: Nat, +fault: Bool, dark: AllDark(parts_of(m)), ok: Filled(f)) ->
    Idle(m, M.with_sand(m, f, coal, x, clock, fault)):
  match m f:
    case M.Machine{+parts, +cf, +sf} M.Fill{sand, y, +w}:
      close_idle(M.Machine{parts, cf, sf}, M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w),
        coal, x, sand, y, clock, fault,
        run_dull(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w, dark, ok))

def coal_idle(+m: M.Machine, f: M.Fill, +sand: Nat, +clock: Nat, +fault: Bool, dark: AllDark(parts_of(m)), ok: Filled(f)) ->
    Idle(m, M.with_coal(m, f, sand, clock, fault)):
  match m f:
    case M.Machine{+parts, +cf, +sf} M.Fill{coal, x, +w}:
      sand_idle(M.Machine{parts, cf, sf}, M.fill(sf, M.Sand{}, sand, w), coal, x, clock, fault, dark,
        fill_dull(sf, M.Sand{}, sand, w, Unit{}, ok))

def tick_idle(m: M.Machine, s: M.State, ok: Quiet(M.Live{m, s})) -> Idle(m, M.tick(m, s)):
  match m s:
    case M.Machine{+parts, +cf, +sf} M.State{+cells, +order, +coal, +sand, +clock, +fault}:
      (dark, a) = ok
      coal_idle(M.Machine{parts, cf, sf}, M.fill(cf, M.Coal{}, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}}), sand,
        M.later(clock), fault, dark,
        fill_dull(cf, M.Coal{}, coal, M.Work{cells, Nil{}, order, 0n, False{}, False{}}, Unit{}, (a, Unit{})))

def zero(n: Nat, ok: Zero(n)) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match ok:

def idle_out(-m: M.Machine, r: M.After, ok: Idle(m, r)) -> {M.silicon_in(M.report_of(r)) == 0n : Nat}:
  match r:
    case M.After{M.State{cells, order, coal, sand, clock, fault}, M.Report{a, b, c}}:
      (x, y) = ok
      zero(a, y)

def idle_next(-m: M.Machine, r: M.After, dark: AllDark(parts_of(m)), ok: Idle(m, r)) -> Quiet(M.after(m, r)):
  match r:
    case M.After{M.State{cells, order, coal, sand, clock, fault}, M.Report{a, b, c}}:
      (x, y) = ok
      (dark, x)

def quiet_dark(-m: M.Machine, s: M.State, ok: Quiet(M.Live{m, s})) -> AllDark(parts_of(m)):
  match s:
    case M.State{cells, order, coal, sand, clock, fault}:
      (x, y) = ok
      x

def quiet_out(x: M.Live, ok: Quiet(x)) -> {M.silicon(x) == 0n : Nat}:
  match x:
    case M.Live{+m, +s}:
      idle_out(m, M.tick(m, s), tick_idle(m, s, ok))

def quiet_next(x: M.Live, +ok: Quiet(x)) -> Quiet(M.step(x)):
  match x:
    case M.Live{+m, +s}:
      idle_next(m, M.tick(m, s), quiet_dark(m, s, ok), tick_idle(m, s, ok))

def quiet_makes_none(n: Nat, +x: M.Live, +ok: Quiet(x)) -> {C.made(~M.Live, ~M.step, ~M.silicon, n, x) == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, M.silicon(x), 0n, quiet_out(x, ok)) :
        {Nat.add(_, C.made(~M.Live, ~M.step, ~M.silicon, p, M.step(x))) == 0n : Nat}
      quiet_makes_none(p, M.step(x), quiet_next(x, ok))

def fresh_cold(ps: +List<M.Part>) -> AllCold(M.fresh_all(ps)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{M.Track{a, b, c}, t}:
      (Unit{}, fresh_cold(t))
    case Con{M.Oven{a, b, c, d}, t}:
      (Unit{}, fresh_cold(t))
    case Con{M.Fixed{}, t}:
      (Unit{}, fresh_cold(t))

def track_dark(-speed: U32, -rot: Game.Rot, target: Maybe<&2, M.Spot>) -> Dark(M.track(speed, rot, target)):
  match target:
    case None{}:
      Unit{}
    case Some{M.Spot{k, Game.Smelter{}, x, y, f}}:
      Unit{}
    case Some{M.Spot{k, Game.Conveyor{}, x, y, f}}:
      Unit{}
    case Some{M.Spot{k, Game.Titanium{}, x, y, f}}:
      Unit{}
    case Some{M.Spot{k, Game.Node{}, x, y, f}}:
      Unit{}

def port_dark(port: Bool, -speed: U32, +rot: Game.Rot, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    Dark(M.port_track(port, speed, rot, ts, x, y)):
  match port:
    case True{}:
      Unit{}
    case False{}:
      track_dark(speed, rot, M.find_at(ts, M.front(rot, x, y)))

def off_dark(rest: +List<Game.Tile>, +ts: +List<Game.Tile>, +b: M.Box) ->
    AllDark(M.parts(rest, ts, M.Nominal{}, b, M.Off{})):
  match rest:
    case Nil{}:
      (Unit{}, (Unit{}, (Unit{}, Unit{})))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, t}:
      ({==}, off_dark(t, ts, b))
    case Con{Game.Tile{Game.Conveyor{}, +x, +y, +r, ls}, t}:
      (port_dark(M.is_sink(b, x, y, r), 18790482, r, ts, x, y), off_dark(t, ts, b))
    case Con{Game.Tile{Game.Titanium{}, +x, +y, +r, ls}, t}:
      (port_dark(M.is_sink(b, x, y, r), 43003360, r, ts, x, y), off_dark(t, ts, b))
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, t}:
      (Unit{}, off_dark(t, ts, b))

# A start in pieces
# -----------------

# The machine for a given box and node, so that both can be compared apart
# from the tiles.
def built(+ts: +List<Game.Tile>, b: M.Box, p: M.Power, q: R.Request) -> M.Machine:
  match b q:
    case M.Box{+left, +bottom, right} R.Request{w, c, s}:
      M.Machine{M.parts(ts, ts, M.Nominal{}, M.Box{left, bottom, right}, p),
        M.Feed{M.port_of(M.find(ts, 0n, 1n+left, 1n+bottom)), R.per_tick(c)},
        M.Feed{M.port_of(M.find(ts, 0n, 1n+left, 2n+bottom)), R.per_tick(s)}}

def start_of(+m: M.Machine, order: +List<Nat>, ok: Bool) -> M.Live:
  M.Live{m, M.State{M.start(m), order, 0n, 0n, 0n, Bool.not(ok)}}

def accepted(+ts: +List<Game.Tile>) -> Bool:
  P.placeable(Game.Layout{0n, 0n, ts}) && M.trial.tiles(ts)

# The start of a job, from its tiles and the node they make.
def start(+ts: +List<Game.Tile>, p: M.Power, q: R.Request) -> M.Live:
  start_of(built(ts, M.box_of(ts), p, q), M.order(ts, 0n), accepted(ts))

def assembled(-ts: +List<Game.Tile>, b: M.Box, q: R.Request) ->
    {M.assemble(ts, b, M.Nominal{}, q) == built(ts, b, M.grid(ts, ts), q) : M.Machine}:
  match b q:
    case M.Box{l, b, r} R.Request{w, c, s}:
      {==}

def init_start(+q: R.Request, l: Game.Layout, +n: Nat) ->
    {M.init(Runs.job(q, l, n)) == start(P.tiles(l), M.grid(P.tiles(l), P.tiles(l)), M.split(q, Nat.sub(n, 1n))) : M.Live}:
  match l:
    case Game.Layout{w, h, +ts}:
      Equal.cong(M.Machine, M.Live, m => start_of(m, M.order(ts, 0n), accepted(ts)),
        M.assemble(ts, M.box_of(ts), M.Nominal{}, M.split(q, Nat.sub(n, 1n))),
        built(ts, M.box_of(ts), M.grid(ts, ts), M.split(q, Nat.sub(n, 1n))),
        assembled(ts, M.box_of(ts), M.split(q, Nat.sub(n, 1n))))

def start_eq(-m: M.Machine, +m2: M.Machine, -o: +List<Nat>, +o2: +List<Nat>, -k: Bool, +k2: Bool, a: {m == m2 : M.Machine},
  b: {o == o2 : +List<Nat>}, c: {k == k2 : Bool}) -> {start_of(m, o, k) == start_of(m2, o2, k2) : M.Live}:
  %Equal.sym(M.Machine, m, m2, a) : {start_of(_, o, k) == start_of(m2, o2, k2) : M.Live}
  %Equal.sym(+List<Nat>, o, o2, b) : {start_of(m2, _, k) == start_of(m2, o2, k2) : M.Live}
  %Equal.sym(Bool, k, k2, c) : {start_of(m2, o2, _) == start_of(m2, o2, k2) : M.Live}
  {==}

# Two layouts whose starts agree serve alike.
def carry(+q: R.Request, +l: Game.Layout, +k: Game.Layout, +n: Nat,
  e: {start(P.tiles(l), M.grid(P.tiles(l), P.tiles(l)), M.split(q, Nat.sub(n, 1n))) ==
    start(P.tiles(k), M.grid(P.tiles(k), P.tiles(k)), M.split(q, Nat.sub(n, 1n))) : M.Live},
  ok: Runs.runs(q, l, n)) -> Runs.runs(q, k, n):
  same_start(q, l, k, n, Equal.trans(M.Live, M.init(Runs.job(q, l, n)),
      start(P.tiles(l), M.grid(P.tiles(l), P.tiles(l)), M.split(q, Nat.sub(n, 1n))), M.init(Runs.job(q, k, n)), init_start(q, l, n),
      Equal.trans(M.Live, start(P.tiles(l), M.grid(P.tiles(l), P.tiles(l)), M.split(q, Nat.sub(n, 1n))),
        start(P.tiles(k), M.grid(P.tiles(k), P.tiles(k)), M.split(q, Nat.sub(n, 1n))), M.init(Runs.job(q, k, n)), e,
        Equal.sym(M.Live, M.init(Runs.job(q, k, n)),
          start(P.tiles(k), M.grid(P.tiles(k), P.tiles(k)), M.split(q, Nat.sub(n, 1n))), init_start(q, k, n)))), ok)

# Links only matter through the node
# ----------------------------------

def strip(ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{b, x, y, r, ls}, t}:
      Msch.bare(b, x, y, r) <> strip(t)

def later_same(hit: Bool, -s: M.Spot, -f: Unit -> Maybe<&2, M.Spot>, -g: Unit -> Maybe<&2, M.Spot>,
  e: {f(Unit{}) == g(Unit{}) : Maybe<&2, M.Spot>}) -> {M.find.if(hit, s, f) == M.find.if(hit, s, g) : Maybe<&2, M.Spot>}:
  match hit:
    case True{}:
      {==}
    case False{}:
      e

def find_strip(ts: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat) ->
    {M.find(strip(ts), k, x, y) == M.find(ts, k, x, y) : Maybe<&2, M.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +tx, +ty, +r, ls}, +t}:
      later_same(M.inside(x, 1n+tx, Game.size(b)) && M.inside(y, 1n+ty, Game.size(b)), M.Spot{k, b, 1n+tx, 1n+ty, r},
        u => M.find(strip(t), 1n+k, x, y), u => M.find(t, 1n+k, x, y), find_strip(t, 1n+k, x, y))

def outs_strip(ts: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {M.outs(strip(ts), k, x, y) == M.outs(ts, k, x, y) : +List<M.Exit>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +bx, +by, +r, ls}, +t}:
      match b:
        case Game.Smelter{}:
          outs_strip(t, 1n+k, x, y)
        case Game.Node{}:
          outs_strip(t, 1n+k, x, y)
        case Game.Conveyor{}:
          Equal.cong(+List<M.Exit>, +List<M.Exit>, z => M.out_of(M.touch(x, y, bx, by), k, r, z), M.outs(strip(t), 1n+k, x, y),
            M.outs(t, 1n+k, x, y), outs_strip(t, 1n+k, x, y))
        case Game.Titanium{}:
          Equal.cong(+List<M.Exit>, +List<M.Exit>, z => M.out_of(M.touch(x, y, bx, by), k, r, z), M.outs(strip(t), 1n+k, x, y),
            M.outs(t, 1n+k, x, y), outs_strip(t, 1n+k, x, y))

def find_at_strip(+ts: +List<Game.Tile>, at: Nat & Nat) -> {M.find_at(strip(ts), at) == M.find_at(ts, at) : Maybe<&2, M.Spot>}:
  match at:
    case (+x, +y):
      find_strip(ts, 0n, x, y)

def port_strip(port: Bool, +speed: U32, +r: Game.Rot, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {M.port_track(port, speed, r, strip(ts), x, y) == M.port_track(port, speed, r, ts, x, y) : M.Part}:
  match port:
    case True{}:
      {==}
    case False{}:
      Equal.cong(Maybe<&2, M.Spot>, M.Part, z => M.track(speed, r, z), M.find_at(strip(ts), M.front(r, x, y)),
        M.find_at(ts, M.front(r, x, y)), find_at_strip(ts, M.front(r, x, y)))

def cons_eq(-a: M.Part, +b: M.Part, -s: +List<M.Part>, +t: +List<M.Part>, e: {a == b : M.Part}, f: {s == t : +List<M.Part>}) ->
    {a <> s == b <> t : +List<M.Part>}:
  %Equal.sym(M.Part, a, b, e) : {_ <> s == b <> t : +List<M.Part>}
  %Equal.sym(+List<M.Part>, s, t, f) : {b <> _ == b <> t : +List<M.Part>}
  {==}

def parts_strip(rest: +List<Game.Tile>, +ts: +List<Game.Tile>, +b: M.Box, +p: M.Power) ->
    {M.parts(strip(rest), strip(ts), M.Nominal{}, b, p) == M.parts(rest, ts, M.Nominal{}, b, p) : +List<M.Part>}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, +r, ls}, +t}:
      match k:
        case Game.Smelter{}:
          cons_eq(M.oven(M.Nominal{}, M.powered(p, x, y), M.outs(strip(ts), 0n, x, y)),
            M.oven(M.Nominal{}, M.powered(p, x, y), M.outs(ts, 0n, x, y)),
            M.parts(strip(t), strip(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p),
            Equal.cong(+List<M.Exit>, M.Part, z => M.oven(M.Nominal{}, M.powered(p, x, y), z), M.outs(strip(ts), 0n, x, y),
              M.outs(ts, 0n, x, y), outs_strip(ts, 0n, x, y)), parts_strip(t, ts, b, p))
        case Game.Conveyor{}:
          cons_eq(M.port_track(M.is_sink(b, x, y, r), 18790482, r, strip(ts), x, y),
            M.port_track(M.is_sink(b, x, y, r), 18790482, r, ts, x, y),
            M.parts(strip(t), strip(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p),
            port_strip(M.is_sink(b, x, y, r), 18790482, r, ts, x, y), parts_strip(t, ts, b, p))
        case Game.Titanium{}:
          cons_eq(M.port_track(M.is_sink(b, x, y, r), 43003360, r, strip(ts), x, y),
            M.port_track(M.is_sink(b, x, y, r), 43003360, r, ts, x, y),
            M.parts(strip(t), strip(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p),
            port_strip(M.is_sink(b, x, y, r), 43003360, r, ts, x, y), parts_strip(t, ts, b, p))
        case Game.Node{}:
          cons_eq(M.Fixed{}, M.Fixed{}, M.parts(strip(t), strip(ts), M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, p), {==}, parts_strip(t, ts, b, p))

def boxed_strip(ts: +List<Game.Tile>, b: M.Box) -> {M.box(strip(ts), b) == M.box(ts, b) : M.Box}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, r, ls}, t}:
      match b:
        case M.Box{+l, +o, +i}:
          boxed_strip(t, M.Box{Nat.min(l, x), Nat.min(o, y), Nat.max(i, Nat.sub(Nat.add(x, Game.size(k)), 1n))})

def box_of_strip(ts: +List<Game.Tile>) -> {M.box_of(strip(ts)) == M.box_of(ts) : M.Box}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, r, ls}, t}:
      boxed_strip(t, M.Box{x, y, Nat.sub(Nat.add(x, Game.size(k)), 1n)})

def order_strip(ts: +List<Game.Tile>, +k: Nat) -> {M.order(strip(ts), k) == M.order(ts, k) : +List<Nat>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          order_strip(t, 1n+k)
        case Game.Smelter{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(strip(t), 1n+k), M.order(t, 1n+k), order_strip(t, 1n+k))
        case Game.Conveyor{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(strip(t), 1n+k), M.order(t, 1n+k), order_strip(t, 1n+k))
        case Game.Titanium{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(strip(t), 1n+k), M.order(t, 1n+k), order_strip(t, 1n+k))

def nodes_strip(ts: +List<Game.Tile>) -> {M.count_nodes(strip(ts)) == M.count_nodes(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          A.succ_cong(M.count_nodes(strip(t)), M.count_nodes(t), nodes_strip(t))
        case Game.Smelter{}:
          nodes_strip(t)
        case Game.Conveyor{}:
          nodes_strip(t)
        case Game.Titanium{}:
          nodes_strip(t)

def smelters_strip(ts: +List<Game.Tile>) -> {M.count_smelters(strip(ts)) == M.count_smelters(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          smelters_strip(t)
        case Game.Smelter{}:
          A.succ_cong(M.count_smelters(strip(t)), M.count_smelters(t), smelters_strip(t))
        case Game.Conveyor{}:
          smelters_strip(t)
        case Game.Titanium{}:
          smelters_strip(t)

def lowest_strip(ts: +List<Game.Tile>, +a: P.Axis, +b: Nat) -> {P.lowest(strip(ts), a, b) == P.lowest(ts, a, b) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, x, y, r, ls}, +t}:
      Equal.cong(Nat, Nat, z => Nat.min(P.pick(a, x, y), z), P.lowest(strip(t), a, b), P.lowest(t, a, b), lowest_strip(t, a, b))

def low_strip(ts: +List<Game.Tile>, +a: P.Axis) -> {P.low(strip(ts), a) == P.low(ts, a) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, r, ls}, +t}:
      lowest_strip(t, a, P.pick(a, x, y))

def high_strip(ts: +List<Game.Tile>, +a: P.Axis) -> {P.high(strip(ts), a) == P.high(ts, a) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, x, y, r, ls}, +t}:
      Equal.cong(Nat, Nat, z => Nat.max(Nat.add(P.pick(a, x, y), Game.size(k)), z), P.high(strip(t), a), P.high(t, a), high_strip(t, a))

def cost_strip(ts: +List<Game.Tile>) -> {P.cost_sum(strip(ts)) == P.cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, x, y, r, ls}, +t}:
      Equal.cong(Nat, Nat, z => Nat.add(Game.cost(k), z), P.cost_sum(strip(t)), P.cost_sum(t), cost_strip(t))

def filled_strip(ts: +List<Game.Tile>) -> {P.filled(strip(ts)) == P.filled(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, x, y, r, ls}, t}:
      {==}

def roof_strip(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat) -> {P.roof(strip(ts), a, d) == P.roof(ts, a, d) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+k, +x, +y, +r, ls}, +t}:
      Equal.cong(Bool, Bool, z => Bool.and(Nat.is_le(P.edge(a, Msch.bare(k, x, y, r)), d), z), P.roof(strip(t), a, d), P.roof(t, a, d),
        roof_strip(t, a, d))

def span_strip(+ts: +List<Game.Tile>, +a: P.Axis) -> {P.span(strip(ts), a) == P.span(ts, a) : Nat}:
  %Equal.sym(Nat, P.high(strip(ts), a), P.high(ts, a), high_strip(ts, a)) : {Nat.sub(_, P.low(strip(ts), a)) == P.span(ts, a) : Nat}
  %Equal.sym(Nat, P.low(strip(ts), a), P.low(ts, a), low_strip(ts, a)) : {Nat.sub(P.high(ts, a), _) == P.span(ts, a) : Nat}
  {==}

def apart_strip(us: +List<Game.Tile>, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>) ->
    {P.apart(strip(us), Msch.bare(b, x, y, r)) == P.apart(us, Game.Tile{b, x, y, r, ls}) : Bool}:
  match us:
    case Nil{}:
      {==}
    case Con{Game.Tile{+k, +i, +j, +o, ms}, +more}:
      Equal.cong(Bool, Bool, z => Bool.and(Bool.not(P.overlap(Msch.bare(b, x, y, r), Msch.bare(k, i, j, o))), z),
        P.apart(strip(more), Msch.bare(b, x, y, r)), P.apart(more, Game.Tile{b, x, y, r, ls}), apart_strip(more, b, x, y, r, ls))

def separate_strip(ts: +List<Game.Tile>) -> {P.separate(strip(ts)) == P.separate(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +t}:
      %Equal.sym(Bool, P.apart(strip(t), Msch.bare(b, x, y, r)), P.apart(t, Game.Tile{b, x, y, r, ls}),
        apart_strip(t, b, x, y, r, ls)) :
          {Bool.and(_, P.separate(strip(t))) == P.separate(Game.Tile{b, x, y, r, ls} <> t) : Bool}
      Equal.cong(Bool, Bool, z => Bool.and(P.apart(t, Game.Tile{b, x, y, r, ls}), z), P.separate(strip(t)), P.separate(t), separate_strip(t))

def and_eq(-a: Bool, +b: Bool, -c: Bool, +d: Bool, x: {a == b : Bool}, y: {c == d : Bool}) -> {Bool.and(a, c) == Bool.and(b, d) : Bool}:
  %Equal.sym(Bool, a, b, x) : {Bool.and(_, c) == Bool.and(b, d) : Bool}
  %Equal.sym(Bool, c, d, y) : {Bool.and(b, _) == Bool.and(b, d) : Bool}
  {==}

def le_strip(+ts: +List<Game.Tile>, +a: P.Axis) -> {Nat.is_le(P.span(strip(ts), a), 128n) == Nat.is_le(P.span(ts, a), 128n) : Bool}:
  Equal.cong(Nat, Bool, z => Nat.is_le(z, 128n), P.span(strip(ts), a), P.span(ts, a), span_strip(ts, a))

def placeable_strip(+ts: +List<Game.Tile>) ->
    {P.placeable(Game.Layout{0n, 0n, strip(ts)}) == P.placeable(Game.Layout{0n, 0n, ts}) : Bool}:
  +us = strip(ts)
  +wide = Nat.is_le(P.span(ts, P.X{}), 128n)
  +tall = Nat.is_le(P.span(ts, P.Y{}), 128n)
  and_eq(P.filled(us), P.filled(ts), Bool.and(Nat.is_le(P.span(us, P.X{}), 128n), Bool.and(Nat.is_le(P.span(us, P.Y{}), 128n), P.separate(us))),
    Bool.and(wide, Bool.and(tall, P.separate(ts))), filled_strip(ts),
    and_eq(Nat.is_le(P.span(us, P.X{}), 128n), wide, Bool.and(Nat.is_le(P.span(us, P.Y{}), 128n), P.separate(us)),
      Bool.and(tall, P.separate(ts)), le_strip(ts, P.X{}),
      and_eq(Nat.is_le(P.span(us, P.Y{}), 128n), tall, P.separate(us), P.separate(ts), le_strip(ts, P.Y{}), separate_strip(ts))))

def is_port_strip(+ts: +List<Game.Tile>, +x: Nat, +y: Nat) -> {M.is_port(strip(ts), x, y) == M.is_port(ts, x, y) : Bool}:
  Equal.cong(Maybe<&2, M.Spot>, Bool, z => Maybe.is_some(&2, Nat, M.port_of(z)), M.find(strip(ts), 0n, 1n+x, 1n+y),
    M.find(ts, 0n, 1n+x, 1n+y), find_strip(ts, 0n, 1n+x, 1n+y))

def ports_strip(+ts: +List<Game.Tile>, b: M.Box) -> {M.ports(strip(ts), b) == M.ports(ts, b) : Bool}:
  match b:
    case M.Box{+l, +o, +i}:
      +us = strip(ts)
      and_eq(Nat.is_lt(l, i), Nat.is_lt(l, i), Bool.and(M.is_port(us, l, o), Bool.and(M.is_port(us, l, 1n+o), M.is_port(us, i, o))),
        Bool.and(M.is_port(ts, l, o), Bool.and(M.is_port(ts, l, 1n+o), M.is_port(ts, i, o))), {==},
        and_eq(M.is_port(us, l, o), M.is_port(ts, l, o), Bool.and(M.is_port(us, l, 1n+o), M.is_port(us, i, o)),
          Bool.and(M.is_port(ts, l, 1n+o), M.is_port(ts, i, o)), is_port_strip(ts, l, o),
          and_eq(M.is_port(us, l, 1n+o), M.is_port(ts, l, 1n+o), M.is_port(us, i, o), M.is_port(ts, i, o), is_port_strip(ts, l, 1n+o),
            is_port_strip(ts, i, o))))

def ports_of_strip(+ts: +List<Game.Tile>) -> {M.ports(strip(ts), M.box_of(strip(ts))) == M.ports(ts, M.box_of(ts)) : Bool}:
  %Equal.sym(M.Box, M.box_of(strip(ts)), M.box_of(ts), box_of_strip(ts)) : {M.ports(strip(ts), _) == M.ports(ts, M.box_of(ts)) : Bool}
  ports_strip(ts, M.box_of(ts))

def trial_strip(+ts: +List<Game.Tile>) -> {M.trial.tiles(strip(ts)) == M.trial.tiles(ts) : Bool}:
  +us = strip(ts)
  and_eq(Nat.is_eq(M.count_nodes(us), 1n), Nat.is_eq(M.count_nodes(ts), 1n),
    Bool.and(Nat.is_lt(0n, M.count_smelters(us)), M.ports(us, M.box_of(us))),
    Bool.and(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts))),
    Equal.cong(Nat, Bool, z => Nat.is_eq(z, 1n), M.count_nodes(us), M.count_nodes(ts), nodes_strip(ts)),
    and_eq(Nat.is_lt(0n, M.count_smelters(us)), Nat.is_lt(0n, M.count_smelters(ts)), M.ports(us, M.box_of(us)), M.ports(ts, M.box_of(ts)),
      Equal.cong(Nat, Bool, z => Nat.is_lt(0n, z), M.count_smelters(us), M.count_smelters(ts), smelters_strip(ts)), ports_of_strip(ts)))

def accepted_strip(+ts: +List<Game.Tile>) -> {accepted(strip(ts)) == accepted(ts) : Bool}:
  and_eq(P.placeable(Game.Layout{0n, 0n, strip(ts)}), P.placeable(Game.Layout{0n, 0n, ts}), M.trial.tiles(strip(ts)), M.trial.tiles(ts),
    placeable_strip(ts), trial_strip(ts))

def machine_eq(-a: +List<M.Part>, +b: +List<M.Part>, -c: Maybe<&2, M.Spot>, +d: Maybe<&2, M.Spot>, -e: Maybe<&2, M.Spot>,
  +f: Maybe<&2, M.Spot>, +r: R.Rate, +s: R.Rate, x: {a == b : +List<M.Part>}, y: {c == d : Maybe<&2, M.Spot>},
  z: {e == f : Maybe<&2, M.Spot>}) ->
    {M.Machine{a, M.Feed{M.port_of(c), r}, M.Feed{M.port_of(e), s}} == M.Machine{b, M.Feed{M.port_of(d), r}, M.Feed{M.port_of(f), s}} : M.Machine}:
  %Equal.sym(+List<M.Part>, a, b, x) :
    {M.Machine{_, M.Feed{M.port_of(c), r}, M.Feed{M.port_of(e), s}} == M.Machine{b, M.Feed{M.port_of(d), r}, M.Feed{M.port_of(f), s}} : M.Machine}
  %Equal.sym(Maybe<&2, M.Spot>, c, d, y) :
    {M.Machine{b, M.Feed{M.port_of(_), r}, M.Feed{M.port_of(e), s}} == M.Machine{b, M.Feed{M.port_of(d), r}, M.Feed{M.port_of(f), s}} : M.Machine}
  %Equal.sym(Maybe<&2, M.Spot>, e, f, z) :
    {M.Machine{b, M.Feed{M.port_of(d), r}, M.Feed{M.port_of(_), s}} == M.Machine{b, M.Feed{M.port_of(d), r}, M.Feed{M.port_of(f), s}} : M.Machine}
  {==}

def built_strip(+ts: +List<Game.Tile>, b: M.Box, +p: M.Power, q: R.Request) -> {built(strip(ts), b, p, q) == built(ts, b, p, q) : M.Machine}:
  match b q:
    case M.Box{+l, +o, +i} R.Request{w, +c, +s}:
      machine_eq(M.parts(strip(ts), strip(ts), M.Nominal{}, M.Box{l, o, i}, p), M.parts(ts, ts, M.Nominal{}, M.Box{l, o, i}, p),
        M.find(strip(ts), 0n, 1n+l, 1n+o), M.find(ts, 0n, 1n+l, 1n+o), M.find(strip(ts), 0n, 1n+l, 2n+o), M.find(ts, 0n, 1n+l, 2n+o),
        R.per_tick(c), R.per_tick(s), parts_strip(ts, ts, M.Box{l, o, i}, p), find_strip(ts, 0n, 1n+l, 1n+o), find_strip(ts, 0n, 1n+l, 2n+o))

def start_strip(+ts: +List<Game.Tile>, +p: M.Power, +q: R.Request) -> {start(strip(ts), p, q) == start(ts, p, q) : M.Live}:
  start_eq(built(strip(ts), M.box_of(strip(ts)), p, q), built(ts, M.box_of(ts), p, q), M.order(strip(ts), 0n), M.order(ts, 0n),
    accepted(strip(ts)), accepted(ts),
    (%Equal.sym(M.Box, M.box_of(strip(ts)), M.box_of(ts), box_of_strip(ts)) :
        {built(strip(ts), _, p, q) == built(ts, M.box_of(ts), p, q) : M.Machine};
      built_strip(ts, M.box_of(ts), p, q)), order_strip(ts, 0n), accepted_strip(ts))

# Both nodes power the same smelters.
def Agree(ts: +List<Game.Tile>, +p: M.Power, +q: M.Power) -> Data:
  match ts:
    case Nil{}:
      Unit
    case Con{Game.Tile{Game.Smelter{}, +x, +y, r, ls}, t}:
      M.Both({M.powered(p, x, y) == M.powered(q, x, y) : Bool}, Agree(t, p, q))
    case Con{u, t}:
      Agree(t, p, q)

def parts_agree(rest: +List<Game.Tile>, +ts: +List<Game.Tile>, +b: M.Box, +p: M.Power, +q: M.Power, ok: Agree(rest, p, q)) ->
    {M.parts(rest, ts, M.Nominal{}, b, p) == M.parts(rest, ts, M.Nominal{}, b, q) : +List<M.Part>}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, +r, ls}, +t}:
      match k:
        case Game.Smelter{}:
          (one, more) = ok
          cons_eq(M.oven(M.Nominal{}, M.powered(p, x, y), M.outs(ts, 0n, x, y)), M.oven(M.Nominal{}, M.powered(q, x, y), M.outs(ts, 0n, x, y)),
            M.parts(t, ts, M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, q),
            Equal.cong(Bool, M.Part, z => M.oven(M.Nominal{}, z, M.outs(ts, 0n, x, y)), M.powered(p, x, y), M.powered(q, x, y), one),
            parts_agree(t, ts, b, p, q, more))
        case Game.Conveyor{}:
          Equal.cong(+List<M.Part>, +List<M.Part>, z => M.port_track(M.is_sink(b, x, y, r), 18790482, r, ts, x, y) <> z,
            M.parts(t, ts, M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, q), parts_agree(t, ts, b, p, q, ok))
        case Game.Titanium{}:
          Equal.cong(+List<M.Part>, +List<M.Part>, z => M.port_track(M.is_sink(b, x, y, r), 43003360, r, ts, x, y) <> z,
            M.parts(t, ts, M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, q), parts_agree(t, ts, b, p, q, ok))
        case Game.Node{}:
          Equal.cong(+List<M.Part>, +List<M.Part>, z => M.Fixed{} <> z,
            M.parts(t, ts, M.Nominal{}, b, p), M.parts(t, ts, M.Nominal{}, b, q), parts_agree(t, ts, b, p, q, ok))

def built_agree(+ts: +List<Game.Tile>, b: M.Box, +p: M.Power, +p2: M.Power, q: R.Request, ok: Agree(ts, p, p2)) ->
    {built(ts, b, p, q) == built(ts, b, p2, q) : M.Machine}:
  match b q:
    case M.Box{+l, +o, +i} R.Request{w, +c, +s}:
      Equal.cong(+List<M.Part>, M.Machine, z => M.Machine{z, M.Feed{M.port_of(M.find(ts, 0n, 1n+l, 1n+o)), R.per_tick(c)},
          M.Feed{M.port_of(M.find(ts, 0n, 1n+l, 2n+o)), R.per_tick(s)}},
        M.parts(ts, ts, M.Nominal{}, M.Box{l, o, i}, p), M.parts(ts, ts, M.Nominal{}, M.Box{l, o, i}, p2),
        parts_agree(ts, ts, M.Box{l, o, i}, p, p2, ok))

def start_agree(+ts: +List<Game.Tile>, +p: M.Power, +p2: M.Power, +q: R.Request, ok: Agree(ts, p, p2)) ->
    {start(ts, p, q) == start(ts, p2, q) : M.Live}:
  Equal.cong(M.Machine, M.Live, m => start_of(m, M.order(ts, 0n), accepted(ts)), built(ts, M.box_of(ts), p, q), built(ts, M.box_of(ts), p2, q),
    built_agree(ts, M.box_of(ts), p, p2, q, ok))

# The same tiles with other links, whose nodes power the same smelters.
def relinked(+q: R.Request, +l: Game.Layout, +k: Game.Layout, +n: Nat, e: {strip(P.tiles(k)) == strip(P.tiles(l)) : +List<Game.Tile>},
  ok: Agree(P.tiles(l), M.grid(P.tiles(l), P.tiles(l)), M.grid(P.tiles(k), P.tiles(k))), runs: Runs.runs(q, l, n)) -> Runs.runs(q, k, n):
  +ts = P.tiles(l)
  +us = P.tiles(k)
  +g = M.grid(us, us)
  +r = M.split(q, Nat.sub(n, 1n))
  carry(q, l, k, n, Equal.trans(M.Live, start(ts, M.grid(ts, ts), r), start(ts, g, r), start(us, g, r), start_agree(ts, M.grid(ts, ts), g, r, ok),
    Equal.trans(M.Live, start(ts, g, r), start(strip(ts), g, r), start(us, g, r),
      Equal.sym(M.Live, start(strip(ts), g, r), start(ts, g, r), start_strip(ts, g, r)),
      (%e : {start(_, g, r) == start(us, g, r) : M.Live};
        start_strip(us, g, r)))), runs)

# Links that hit nothing
# ----------------------

def or_none_l(a: Bool, -b: Bool, e: {Bool.or(a, b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      {==}

def or_none_r(a: Bool, +b: Bool, e: {Bool.or(a, b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(e))
    case False{}:
      e

def or_none(-a: Bool, -b: Bool, x: {a == False{} : Bool}, y: {b == False{} : Bool}) -> {Bool.or(a, b) == False{} : Bool}:
  %Equal.sym(Bool, a, False{}, x) : {Bool.or(_, b) == False{} : Bool}
  y

# Place's cells and Machine's are the same.
def side_in(p: Nat, i: Nat, +s: Nat) -> {M.inside(1n+i, 1n+p, s) == P.within(p, i, s) : Bool}:
  match p i:
    case 0n 0n:
      {==}
    case 0n 1n+j:
      {==}
    case 1n+q 0n:
      {==}
    case 1n+q 1n+j:
      side_in(q, j, s)

def cell_in(+b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Nat, +j: Nat) ->
    {Bool.and(M.inside(1n+i, 1n+x, Game.size(b)), M.inside(1n+j, 1n+y, Game.size(b))) == P.cell(Msch.bare(b, x, y, r), i, j) : Bool}:
  and_eq(M.inside(1n+i, 1n+x, Game.size(b)), P.within(x, i, Game.size(b)), M.inside(1n+j, 1n+y, Game.size(b)),
    P.within(y, j, Game.size(b)), side_in(x, i, Game.size(b)), side_in(y, j, Game.size(b)))

def miss_at(b: Game.Block, c: Bool, -k: Nat, -x: Nat, -y: Nat, -r: Game.Rot, -f: Unit -> Maybe<&2, M.Spot>, -nx: Nat, -ny: Nat,
  -hs: +List<M.Hub>, one: {Bool.and(Msch.draws(b), c) == False{} : Bool},
  later: {M.join(f(Unit{}), nx, ny, hs) == hs : +List<M.Hub>}) ->
    {M.join(M.find.if(c, M.Spot{k, b, x, y, r}, f), nx, ny, hs) == hs : +List<M.Hub>}:
  match b c:
    case _ False{}:
      later
    case Game.Smelter{} True{}:
      Empty.absurd({M.join(Some{M.Spot{k, Game.Smelter{}, x, y, r}}, nx, ny, hs) == hs : +List<M.Hub>}, A.true_false(one))
    case Game.Node{} True{}:
      {==}
    case Game.Conveyor{} True{}:
      {==}
    case Game.Titanium{} True{}:
      {==}

def join_miss(ts: +List<Game.Tile>, +k: Nat, +i: Nat, +j: Nat, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>,
  +no: {Msch.hit(ts, Game.Link{i, j}) == False{} : Bool}) -> {M.join(M.find(ts, k, 1n+i, 1n+j), nx, ny, hs) == hs : +List<M.Hub>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, ls}, +t}:
      +here = P.cell(Msch.bare(b, x, y, r), i, j)
      %Equal.sym(Bool, Bool.and(M.inside(1n+i, 1n+x, Game.size(b)), M.inside(1n+j, 1n+y, Game.size(b))), here, cell_in(b, x, y, r, i, j)) :
        {M.join(M.find.if(_, M.Spot{k, b, 1n+x, 1n+y, r}, u => M.find(t, 1n+k, 1n+i, 1n+j)), nx, ny, hs) == hs : +List<M.Hub>}
      miss_at(b, here, k, 1n+x, 1n+y, r, u => M.find(t, 1n+k, 1n+i, 1n+j), nx, ny, hs,
        or_none_l(Bool.and(Msch.draws(b), here), Msch.hit(t, Game.Link{i, j}), no),
        join_miss(t, 1n+k, i, j, nx, ny, hs, or_none_r(Bool.and(Msch.draws(b), here), Msch.hit(t, Game.Link{i, j}), no)))

# Every linked smelter is hit by a link to its corner.
def Rooted(+ts: +List<Game.Tile>, hs: +List<M.Hub>) -> Data:
  match hs:
    case Nil{}:
      Unit
    case Con{M.Hub{i, x, y}, t}:
      M.Both(Yes(Msch.hit(ts, Game.Link{x, y})), Rooted(ts, t))

def at_miss(+ts: +List<Game.Tile>, +x: Nat, +y: Nat, +i: Nat, +j: Nat, +yes: Yes(Msch.hit(ts, Game.Link{x, y})),
  +no: {Msch.hit(ts, Game.Link{i, j}) == False{} : Bool}) -> {Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)) == False{} : Bool}:
  P.refute(Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)), +e => A.true_false(
    Equal.trans(Bool, True{}, Msch.hit(ts, Game.Link{x, y}), False{}, Equal.sym(Bool, Msch.hit(ts, Game.Link{x, y}), True{}, yes),
      (%Equal.sym(Nat, x, i, A.eq_of_is_eq(x, i, P.and_l(Nat.is_eq(x, i), Nat.is_eq(y, j), e))) :
          {Msch.hit(ts, Game.Link{_, y}) == False{} : Bool};
        %Equal.sym(Nat, y, j, A.eq_of_is_eq(y, j, P.and_r(Nat.is_eq(x, i), Nat.is_eq(y, j), e))) :
          {Msch.hit(ts, Game.Link{i, _}) == False{} : Bool}
        no))))

def linked_miss(hs: +List<M.Hub>, +ts: +List<Game.Tile>, +i: Nat, +j: Nat, ok: Rooted(ts, hs),
  +no: {Msch.hit(ts, Game.Link{i, j}) == False{} : Bool}) -> {M.linked_at(hs, i, j) == False{} : Bool}:
  match hs:
    case Nil{}:
      {==}
    case Con{M.Hub{k, +x, +y}, +t}:
      (yes, more) = ok
      or_none(Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)), M.linked_at(t, i, j), at_miss(ts, x, y, i, j, yes, no), linked_miss(t, ts, i, j, more, no))

def linked(+hs: +List<M.Hub>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +i: Nat, +j: Nat) -> +List<M.Hub>:
  M.link.if(M.linked_at(hs, i, j), ts, nx, ny, i, j, hs)

def link_miss(+hs: +List<M.Hub>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +i: Nat, +j: Nat, ok: Rooted(ts, hs),
  +no: {Msch.hit(ts, Game.Link{i, j}) == False{} : Bool}) -> {linked(hs, ts, nx, ny, i, j) == hs : +List<M.Hub>}:
  %Equal.sym(Bool, M.linked_at(hs, i, j), False{}, linked_miss(hs, ts, i, j, ok, no)) :
    {M.link.if(_, ts, nx, ny, i, j, hs) == hs : +List<M.Hub>}
  join_miss(ts, 0n, i, j, nx, ny, hs, no)

# A found smelter is hit at its corner.
def Anchor(+ts: +List<Game.Tile>, o: Maybe<&2, M.Spot>) -> Data:
  match o:
    case Some{M.Spot{k, Game.Smelter{}, 1n+x, 1n+y, r}}:
      Yes(Msch.hit(ts, Game.Link{x, y}))
    case p:
      Unit

def anchor_more(o: Maybe<&2, M.Spot>, +t: Game.Tile, +ts: +List<Game.Tile>, ok: Anchor(ts, o)) -> Anchor(t <> ts, o):
  match o:
    case None{}:
      Unit{}
    case Some{M.Spot{k, b, x, y, r}}:
      match b x y:
        case Game.Smelter{} 1n++i 1n++j:
          Msch.or_r(Msch.takes(t, Game.Link{i, j}), Msch.hit(ts, Game.Link{i, j}), ok)
        case Game.Smelter{} 0n _:
          Unit{}
        case Game.Smelter{} 1n+i 0n:
          Unit{}
        case Game.Node{} _ _:
          Unit{}
        case Game.Conveyor{} _ _:
          Unit{}
        case Game.Titanium{} _ _:
          Unit{}

def within_own(x: Nat, +s: Nat, e: Yes(Nat.is_lt(0n, s))) -> Yes(P.within(x, x, s)):
  match x:
    case 0n:
      e
    case 1n+p:
      within_own(p, s, e)

def cell_own(+b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>) -> Yes(P.cell(Game.Tile{b, x, y, r, ls}, x, y)):
  P.and_i(P.within(x, x, Game.size(b)), P.within(y, y, Game.size(b)), within_own(x, Game.size(b), P.size_pos(b)),
    within_own(y, Game.size(b), P.size_pos(b)))

def anchor_here(b: Game.Block, -k: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>, +t: +List<Game.Tile>) ->
    Anchor(Game.Tile{b, x, y, r, ls} <> t, Some{M.Spot{k, b, 1n+x, 1n+y, r}}):
  match b:
    case Game.Smelter{}:
      Msch.or_l(P.cell(Msch.bare(Game.Smelter{}, x, y, r), x, y), Msch.hit(t, Game.Link{x, y}), cell_own(Game.Smelter{}, x, y, r, Nil{}))
    case Game.Node{}:
      Unit{}
    case Game.Conveyor{}:
      Unit{}
    case Game.Titanium{}:
      Unit{}

def anchor_if(c: Bool, -s: M.Spot, -f: Unit -> Maybe<&2, M.Spot>, -ts: +List<Game.Tile>, x: Anchor(ts, Some{s}), y: Anchor(ts, f(Unit{}))) ->
    Anchor(ts, M.find.if(c, s, f)):
  match c:
    case True{}:
      x
    case False{}:
      y

def anchored(ts: +List<Game.Tile>, +k: Nat, +i: Nat, +j: Nat) -> Anchor(ts, M.find(ts, k, i, j)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +t}:
      anchor_if(Bool.and(M.inside(i, 1n+x, Game.size(b)), M.inside(j, 1n+y, Game.size(b))), M.Spot{k, b, 1n+x, 1n+y, r},
        u => M.find(t, 1n+k, i, j), Game.Tile{b, x, y, r, ls} <> t, anchor_here(b, k, x, y, r, ls, t),
        anchor_more(M.find(t, 1n+k, i, j), Game.Tile{b, x, y, r, ls}, t, anchored(t, 1n+k, i, j)))

def rooted_drop(c: Bool, -k: Nat, -x: Nat, -y: Nat, -t: +List<M.Hub>, -u: +List<M.Hub>, -ts: +List<Game.Tile>,
  one: Yes(Msch.hit(ts, Game.Link{x, y})), more: Rooted(ts, t), rest: Rooted(ts, u)) -> Rooted(ts, M.unlink.if(c, M.Hub{k, x, y}, t, u)):
  match c:
    case True{}:
      more
    case False{}:
      (one, rest)

def rooted_unlink(hs: +List<M.Hub>, +ts: +List<Game.Tile>, +i: Nat, +j: Nat, ok: Rooted(ts, hs)) -> Rooted(ts, M.unlink(hs, i, j)):
  match hs:
    case Nil{}:
      Unit{}
    case Con{M.Hub{k, +x, +y}, +t}:
      (one, +more) = ok
      rooted_drop(Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)), k, x, y, t, M.unlink(t, i, j), ts, one, more, rooted_unlink(t, ts, i, j, more))

def rooted_put(c: Bool, -k: Nat, -x: Nat, -y: Nat, -hs: +List<M.Hub>, -ts: +List<Game.Tile>, one: Yes(Msch.hit(ts, Game.Link{x, y})),
  ok: Rooted(ts, hs)) -> Rooted(ts, M.join.if(c, M.Hub{k, x, y}, hs)):
  match c:
    case True{}:
      (one, ok)
    case False{}:
      ok

def rooted_join(o: Maybe<&2, M.Spot>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, one: Anchor(ts, o), ok: Rooted(ts, hs)) ->
    Rooted(ts, M.join(o, nx, ny, hs)):
  match o:
    case None{}:
      ok
    case Some{M.Spot{k, b, x, y, r}}:
      match b x y:
        case Game.Smelter{} 1n++i 1n++j:
          rooted_put(M.in_range(nx, ny, i, j) && (Nat.is_lt(List.length(&2, M.Hub, hs), 10n) && Bool.not(M.linked_at(hs, i, j))),
            k, i, j, hs, ts, one, ok)
        case Game.Smelter{} 0n _:
          ok
        case Game.Smelter{} 1n+i 0n:
          ok
        case Game.Node{} _ _:
          ok
        case Game.Conveyor{} _ _:
          ok
        case Game.Titanium{} _ _:
          ok

def rooted_link(c: Bool, +hs: +List<M.Hub>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +i: Nat, +j: Nat, ok: Rooted(ts, hs)) ->
    Rooted(ts, M.link.if(c, ts, nx, ny, i, j, hs)):
  match c:
    case True{}:
      rooted_unlink(hs, ts, i, j, ok)
    case False{}:
      rooted_join(M.find(ts, 0n, 1n+i, 1n+j), ts, nx, ny, hs, anchored(ts, 0n, 1n+i, 1n+j), ok)

def pick_step(h: Bool, +t: Game.Tile, +i: Nat, +j: Nat, -kept: +List<Game.Link>, -rest: +List<Game.Link>, +ts: +List<Game.Tile>, nx: Nat,
  ny: Nat, +hs: +List<M.Hub>, e: {Msch.hit(t <> ts, Game.Link{i, j}) == h : Bool}, ok: Rooted(ts, hs),
  same: {M.link_all(kept, ts, nx, ny, linked(hs, ts, nx, ny, i, j)) == M.link_all(rest, ts, nx, ny, linked(hs, ts, nx, ny, i, j)) : +List<M.Hub>}) ->
    {M.link_all(P.keep_link(h, Game.Link{i, j}, kept), ts, nx, ny, hs) ==
      M.link_all(rest, ts, nx, ny, linked(hs, ts, nx, ny, i, j)) : +List<M.Hub>}:
  match h:
    case True{}:
      same
    case False{}:
      %link_miss(hs, ts, nx, ny, i, j, ok, or_none_r(Msch.takes(t, Game.Link{i, j}), Msch.hit(ts, Game.Link{i, j}), e)) :
        {M.link_all(kept, ts, nx, ny, _) == M.link_all(rest, ts, nx, ny, linked(hs, ts, nx, ny, i, j)) : +List<M.Hub>}
      same

# Dropping the dead links changes no step.
def picks(ks: +List<Game.Link>, +t: Game.Tile, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +ok: Rooted(ts, hs)) ->
    {M.link_all(Msch.picked(t <> ts, ks), ts, nx, ny, hs) == M.link_all(ks, ts, nx, ny, hs) : +List<M.Hub>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+i, +j}, +rest}:
      pick_step(Msch.hit(t <> ts, Game.Link{i, j}), t, i, j, Msch.picked(t <> ts, rest), rest, ts, nx, ny, hs, {==}, ok,
        picks(rest, t, ts, nx, ny, linked(hs, ts, nx, ny, i, j), rooted_link(M.linked_at(hs, i, j), hs, ts, nx, ny, i, j, ok)))

# In separate tiles, looking at a tile's corner finds that tile.
def Finds(+ts: +List<Game.Tile>, +k: Nat, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot) -> Data:
  Sigma<&2, &2, Nat, i => {M.find(ts, k, 1n+x, 1n+y) == Some{M.Spot{i, b, 1n+x, 1n+y, r}} : Maybe<&2, M.Spot>}>

def found_if(c: Bool, -s: M.Spot, -f: Unit -> Maybe<&2, M.Spot>, -w: Maybe<&2, M.Spot>, no: {c == False{} : Bool}, e: {f(Unit{}) == w : Maybe<&2, M.Spot>}) ->
    {M.find.if(c, s, f) == w : Maybe<&2, M.Spot>}:
  match c:
    case True{}:
      Empty.absurd({Some{s} == w : Maybe<&2, M.Spot>}, A.true_false(no))
    case False{}:
      e

def found_here(c: Bool, +s: M.Spot, -f: Unit -> Maybe<&2, M.Spot>, yes: Yes(c)) -> {M.find.if(c, s, f) == Some{s} : Maybe<&2, M.Spot>}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({f(Unit{}) == Some{s} : Maybe<&2, M.Spot>}, A.false_true(yes))

def finds_head(+b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>, +t: +List<Game.Tile>, +k: Nat) ->
    Finds(Game.Tile{b, x, y, r, ls} <> t, k, b, x, y, r):
  (k, found_here(Bool.and(M.inside(1n+x, 1n+x, Game.size(b)), M.inside(1n+y, 1n+y, Game.size(b))), M.Spot{k, b, 1n+x, 1n+y, r},
    u => M.find(t, 1n+k, 1n+x, 1n+y),
    Equal.trans(Bool, Bool.and(M.inside(1n+x, 1n+x, Game.size(b)), M.inside(1n+y, 1n+y, Game.size(b))), P.cell(Msch.bare(b, x, y, r), x, y), True{},
      cell_in(b, x, y, r, x, y), cell_own(b, x, y, r, Nil{}))))

def finds_more(+u: Game.Tile, +t: +List<Game.Tile>, +k: Nat, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot,
  no: {P.cell(u, x, y) == False{} : Bool}, ok: Finds(t, 1n+k, b, x, y, r)) -> Finds(u <> t, k, b, x, y, r):
  match u:
    case Game.Tile{+c, +i, +j, +o, ls}:
      (at, e) = ok
      (at, found_if(Bool.and(M.inside(1n+x, 1n+i, Game.size(c)), M.inside(1n+y, 1n+j, Game.size(c))), M.Spot{k, c, 1n+i, 1n+j, o},
        z => M.find(t, 1n+k, 1n+x, 1n+y), Some{M.Spot{at, b, 1n+x, 1n+y, r}},
        Equal.trans(Bool, Bool.and(M.inside(1n+x, 1n+i, Game.size(c)), M.inside(1n+y, 1n+j, Game.size(c))), P.cell(Msch.bare(c, i, j, o), x, y), False{},
          cell_in(c, i, j, o, x, y), no), e))

def covered(+u: Game.Tile, +t: +List<Game.Tile>, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>, +e: Yes(P.apart(t, u)),
  m: P.Has(Game.Tile{b, x, y, r, ls}, t), c: Yes(P.cell(u, x, y))) -> Empty:
  P.not_yes(P.overlap(u, Game.Tile{b, x, y, r, ls}), P.apart_at(t, u, Game.Tile{b, x, y, r, ls}, e, m),
    P.shared_overlap(u, Game.Tile{b, x, y, r, ls}, x, y, c, cell_own(b, x, y, r, ls)))

def finds_split(c: Bool, +u: Game.Tile, +t: +List<Game.Tile>, +k: Nat, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>,
  at: {P.cell(u, x, y) == c : Bool}, e: Yes(P.apart(t, u)), m: P.Has(Game.Tile{b, x, y, r, ls}, t),
  next: P.Has(Game.Tile{b, x, y, r, ls}, t) -> Finds(t, 1n+k, b, x, y, r)) -> Finds(u <> t, k, b, x, y, r):
  match c:
    case True{}:
      Empty.absurd(Finds(u <> t, k, b, x, y, r), covered(u, t, b, x, y, r, ls, e, m, at))
    case False{}:
      finds_more(u, t, k, b, x, y, r, at, next(m))

def find_own(ts: +List<Game.Tile>, +k: Nat, +b: Game.Block, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>, +e: Yes(P.separate(ts)),
  m: P.Has(Game.Tile{b, x, y, r, ls}, ts)) -> Finds(ts, k, b, x, y, r):
  match ts:
    case Nil{}:
      match m:
    case Con{+u, +t}:
      match m:
        case Inl{same}:
          %same : Finds(_ <> t, k, b, x, y, r)
          finds_head(b, x, y, r, ls, t, k)
        case Inr{there}:
          finds_split(P.cell(u, x, y), u, t, k, b, x, y, r, ls, {==}, P.and_l(P.apart(t, u), P.separate(t), e), there,
            h => find_own(t, 1n+k, b, x, y, r, ls, P.and_r(P.apart(t, u), P.separate(t), e), h))

# A node's link to itself does nothing.
def join_self(+ts: +List<Game.Tile>, -b: Game.Block, +x: Nat, +y: Nat, -r: Game.Rot, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>,
  not: {b == Game.Node{} : Game.Block}, ok: Finds(ts, 0n, b, x, y, r)) -> {M.join(M.find(ts, 0n, 1n+x, 1n+y), nx, ny, hs) == hs : +List<M.Hub>}:
  (i, e) = ok
  %Equal.sym(Maybe<&2, M.Spot>, M.find(ts, 0n, 1n+x, 1n+y), Some{M.Spot{i, b, 1n+x, 1n+y, r}}, e) : {M.join(_, nx, ny, hs) == hs : +List<M.Hub>}
  %Equal.sym(Game.Block, b, Game.Node{}, not) : {M.join(Some{M.Spot{i, _, 1n+x, 1n+y, r}}, nx, ny, hs) == hs : +List<M.Hub>}
  {==}

def wired_same(ls: +List<Game.Link>, kept: +List<Game.Link>, +ts: +List<Game.Tile>, +x: Nat, +y: Nat,
  self: {M.join(M.find(ts, 0n, 1n+x, 1n+y), x, y, Nil{}) == Nil{} : +List<M.Hub>},
  same: {M.link_all(kept, ts, x, y, Nil{}) == M.link_all(ls, ts, x, y, Nil{}) : +List<M.Hub>}) ->
    {M.link_all(Msch.wire(ls, kept, Game.Link{x, y}), ts, x, y, Nil{}) == M.link_all(ls, ts, x, y, Nil{}) : +List<M.Hub>}:
  match ls kept:
    case Nil{} _:
      {==}
    case Con{+k, +rest} Nil{}:
      Equal.trans(+List<M.Hub>, M.join(M.find(ts, 0n, 1n+x, 1n+y), x, y, Nil{}), Nil{}, M.link_all(k <> rest, ts, x, y, Nil{}), self, same)
    case Con{k, rest} Con{i, more}:
      same

def strip_trim(us: +List<Game.Tile>, +ts: +List<Game.Tile>) -> {strip(Msch.trim_all(ts, us)) == strip(us) : +List<Game.Tile>}:
  match us:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, ls}, +t}:
      Equal.cong(+List<Game.Tile>, +List<Game.Tile>, z => Msch.bare(b, x, y, r) <> z, strip(Msch.trim_all(ts, t)), strip(t), strip_trim(t, ts))

def find_blind(+us: +List<Game.Tile>, +ts: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat, e: {strip(us) == strip(ts) : +List<Game.Tile>}) ->
    {M.find(us, k, x, y) == M.find(ts, k, x, y) : Maybe<&2, M.Spot>}:
  Equal.trans(Maybe<&2, M.Spot>, M.find(us, k, x, y), M.find(strip(us), k, x, y), M.find(ts, k, x, y),
    Equal.sym(Maybe<&2, M.Spot>, M.find(strip(us), k, x, y), M.find(us, k, x, y), find_strip(us, k, x, y)),
    (%Equal.sym(+List<Game.Tile>, strip(us), strip(ts), e) : {M.find(_, k, x, y) == M.find(ts, k, x, y) : Maybe<&2, M.Spot>};
      find_strip(ts, k, x, y)))

def step_blind(c: Bool, +us: +List<Game.Tile>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +i: Nat, +j: Nat, +hs: +List<M.Hub>,
  e: {strip(us) == strip(ts) : +List<Game.Tile>}) -> {M.link.if(c, us, nx, ny, i, j, hs) == M.link.if(c, ts, nx, ny, i, j, hs) : +List<M.Hub>}:
  match c:
    case True{}:
      {==}
    case False{}:
      Equal.cong(Maybe<&2, M.Spot>, +List<M.Hub>, o => M.join(o, nx, ny, hs), M.find(us, 0n, 1n+i, 1n+j), M.find(ts, 0n, 1n+i, 1n+j),
        find_blind(us, ts, 0n, 1n+i, 1n+j, e))

def link_blind(ks: +List<Game.Link>, +us: +List<Game.Tile>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>,
  +e: {strip(us) == strip(ts) : +List<Game.Tile>}) -> {M.link_all(ks, us, nx, ny, hs) == M.link_all(ks, ts, nx, ny, hs) : +List<M.Hub>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+i, +j}, +t}:
      %step_blind(M.linked_at(hs, i, j), us, ts, nx, ny, i, j, hs, e) :
        {M.link_all(t, us, nx, ny, linked(hs, us, nx, ny, i, j)) == M.link_all(t, ts, nx, ny, _) : +List<M.Hub>}
      link_blind(t, us, ts, nx, ny, linked(hs, us, nx, ny, i, j), e)

def grid_trim(rest: +List<Game.Tile>, +ts: +List<Game.Tile>, +sep: Yes(P.separate(ts)), sub: @t:Game.Tile -> P.Has(t, rest) -> P.Has(t, ts)) ->
    {M.grid(Msch.trim_all(ts, rest), Msch.trim_all(ts, ts)) == M.grid(rest, ts) : M.Power}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +x, +y, +r, +ls}, +more}:
      match b:
        case Game.Node{}:
          +us = Msch.trim_all(ts, ts)
          +c = Msch.around(Game.Node{}, x, y, r, ts)
          +ks = Msch.wire(ls, Msch.picked(c, ls), Game.Link{x, y})
          Equal.cong(+List<M.Hub>, M.Power, z => M.grid.at(z, x, y), M.link_all(ks, us, x, y, Nil{}), M.link_all(ls, ts, x, y, Nil{}),
            Equal.trans(+List<M.Hub>, M.link_all(ks, us, x, y, Nil{}), M.link_all(ks, ts, x, y, Nil{}), M.link_all(ls, ts, x, y, Nil{}),
              link_blind(ks, us, ts, x, y, Nil{}, strip_trim(ts, ts)),
              wired_same(ls, Msch.picked(c, ls), ts, x, y,
                join_self(ts, Game.Node{}, x, y, r, x, y, Nil{}, {==},
                  find_own(ts, 0n, Game.Node{}, x, y, r, ls, sep, sub(Game.Tile{Game.Node{}, x, y, r, ls}, Inl{{==}}))),
                picks(ls, Msch.bare(Game.Node{}, x, y, r), ts, x, y, Nil{}, Unit{}))))
        case Game.Smelter{}:
          grid_trim(more, ts, sep, t => m => sub(t, Inr{m}))
        case Game.Conveyor{}:
          grid_trim(more, ts, sep, t => m => sub(t, Inr{m}))
        case Game.Titanium{}:
          grid_trim(more, ts, sep, t => m => sub(t, Inr{m}))

def agree_same(ts: +List<Game.Tile>, +p: M.Power, +q: M.Power, +e: {p == q : M.Power}) -> Agree(ts, p, q):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{b, +x, +y, r, ls}, t}:
      match b:
        case Game.Smelter{}:
          (Equal.cong(M.Power, Bool, z => M.powered(z, x, y), p, q, e), agree_same(t, p, q, e))
        case Game.Node{}:
          agree_same(t, p, q, e)
        case Game.Conveyor{}:
          agree_same(t, p, q, e)
        case Game.Titanium{}:
          agree_same(t, p, q, e)

def trial_apart(+l: Game.Layout, e: Yes(M.trial(l))) -> Yes(P.separate(P.tiles(l))):
  +sep = P.separate(P.tiles(l))
  +a = Nat.is_le(P.w(l), 128n)
  +b = Nat.is_le(P.h(l), 128n)
  P.and_r(b, sep, P.and_r(a, Bool.and(b, sep), P.and_r(P.filled(P.tiles(l)), Bool.and(a, Bool.and(b, sep)),
    P.and_l(P.placeable(l), M.trial.tiles(P.tiles(l)), e))))

def dead_if(ok: Bool, +q: R.Request, l: Game.Layout, +n: Nat, +e: {M.trial(l) == ok : Bool}, runs: Runs.runs(q, l, n)) -> Runs.runs(q, Msch.cull(l), n):
  match ok l:
    case False{} +l:
      barren_runs(q, l, Msch.cull(l), n, rejected(q, l, n, e), runs)
    case True{} Game.Layout{+w, +h, +ts}:
      +us = Msch.trim_all(ts, ts)
      relinked(q, Game.Layout{w, h, ts}, Game.Layout{w, h, us}, n, strip_trim(ts, ts),
        agree_same(ts, M.grid(ts, ts), M.grid(us, us), Equal.sym(M.Power, M.grid(us, us), M.grid(ts, ts),
          grid_trim(ts, ts, trial_apart(Game.Layout{w, h, ts}, e), t => m => m))), runs)

# Links that hit nothing can go.
law dead:
  for +q: R.Request
  for +l: Game.Layout
  for +n: Nat
  for runs: Runs.runs(q, l, n)
  Runs.runs(q, Msch.cull(l), n)

def dead(q, l, n, runs):
  dead_if(M.trial(l), q, l, n, {==}, runs)

# Moving a print
# --------------

# One tile further along an axis.
def ux(a: P.Axis, n: Nat) -> Nat:
  match a:
    case P.X{}:
      1n+n
    case P.Y{}:
      n

def uy(a: P.Axis, n: Nat) -> Nat:
  match a:
    case P.X{}:
      n
    case P.Y{}:
      1n+n

def up_links(+a: P.Axis, ks: +List<Game.Link>) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{Game.Link{x, y}, t}:
      Game.Link{ux(a, x), uy(a, y)} <> up_links(a, t)

def ups(+a: P.Axis, ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{b, x, y, r, ls}, t}:
      Game.Tile{b, ux(a, x), uy(a, y), r, up_links(a, ls)} <> ups(a, t)

def up_spot(+a: P.Axis, o: Maybe<&2, M.Spot>) -> Maybe<&2, M.Spot>:
  match o:
    case None{}:
      None{}
    case Some{M.Spot{k, b, x, y, r}}:
      Some{M.Spot{k, b, ux(a, x), uy(a, y), r}}

def up_box(+a: P.Axis, b: M.Box) -> M.Box:
  match b:
    case M.Box{l, o, i}:
      M.Box{ux(a, l), uy(a, o), ux(a, i)}

def up_hubs(+a: P.Axis, hs: +List<M.Hub>) -> +List<M.Hub>:
  match hs:
    case Nil{}:
      Nil{}
    case Con{M.Hub{k, x, y}, t}:
      M.Hub{k, ux(a, x), uy(a, y)} <> up_hubs(a, t)

def up_power(+a: P.Axis, p: M.Power) -> M.Power:
  match p:
    case M.Off{}:
      M.Off{}
    case M.On{x, y, hs}:
      M.On{ux(a, x), uy(a, y), up_hubs(a, hs)}

def up_at(+a: P.Axis, at: Nat & Nat) -> Nat & Nat:
  match at:
    case (x, y):
      (ux(a, x), uy(a, y))

def inside_up(a: P.Axis, -x: Nat, -y: Nat, -i: Nat, -j: Nat, -s: Nat) ->
    {Bool.and(M.inside(ux(a, x), 1n+ux(a, i), s), M.inside(uy(a, y), 1n+uy(a, j), s)) == Bool.and(M.inside(x, 1n+i, s), M.inside(y, 1n+j, s)) : Bool}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def spot_up(a: P.Axis, -k: Nat, -b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot) ->
    {M.Spot{k, b, 1n+ux(a, x), 1n+uy(a, y), r} == M.Spot{k, b, ux(a, 1n+x), uy(a, 1n+y), r} : M.Spot}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def find_if_up(c: Bool, +a: P.Axis, -k: Nat, -b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot, -f: Unit -> Maybe<&2, M.Spot>,
  -g: Unit -> Maybe<&2, M.Spot>, e: {f(Unit{}) == up_spot(a, g(Unit{})) : Maybe<&2, M.Spot>}) ->
    {M.find.if(c, M.Spot{k, b, 1n+ux(a, x), 1n+uy(a, y), r}, f) == up_spot(a, M.find.if(c, M.Spot{k, b, 1n+x, 1n+y, r}, g)) : Maybe<&2, M.Spot>}:
  match c:
    case True{}:
      Equal.cong(M.Spot, Maybe<&2, M.Spot>, z => Some{z}, M.Spot{k, b, 1n+ux(a, x), 1n+uy(a, y), r}, M.Spot{k, b, ux(a, 1n+x), uy(a, 1n+y), r},
        spot_up(a, k, b, x, y, r))
    case False{}:
      e

def find_up(ts: +List<Game.Tile>, +a: P.Axis, +k: Nat, +x: Nat, +y: Nat) ->
    {M.find(ups(a, ts), k, ux(a, x), uy(a, y)) == up_spot(a, M.find(ts, k, x, y)) : Maybe<&2, M.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +i, +j, +r, +ls}, +t}:
      %Equal.sym(Bool, Bool.and(M.inside(ux(a, x), 1n+ux(a, i), Game.size(b)), M.inside(uy(a, y), 1n+uy(a, j), Game.size(b))),
        Bool.and(M.inside(x, 1n+i, Game.size(b)), M.inside(y, 1n+j, Game.size(b))), inside_up(a, x, y, i, j, Game.size(b))) :
          {M.find.if(_, M.Spot{k, b, 1n+ux(a, i), 1n+uy(a, j), r}, u => M.find(ups(a, t), 1n+k, ux(a, x), uy(a, y))) ==
            up_spot(a, M.find(Game.Tile{b, i, j, r, ls} <> t, k, x, y)) : Maybe<&2, M.Spot>}
      find_if_up(Bool.and(M.inside(x, 1n+i, Game.size(b)), M.inside(y, 1n+j, Game.size(b))), a, k, b, i, j, r,
        u => M.find(ups(a, t), 1n+k, ux(a, x), uy(a, y)), u => M.find(t, 1n+k, x, y), find_up(t, a, 1n+k, x, y))

def touch_up(a: P.Axis, -x: Nat, -y: Nat, -i: Nat, -j: Nat) ->
    {M.touch(ux(a, x), uy(a, y), ux(a, i), uy(a, j)) == M.touch(x, y, i, j) : Maybe<&2, Game.Rot>}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def out_up(+a: P.Axis, +k: Nat, +x: Nat, +y: Nat, +i: Nat, +j: Nat, +r: Game.Rot, -s: +List<M.Exit>, +t: +List<M.Exit>, e: {s == t : +List<M.Exit>}) ->
    {M.out_of(M.touch(ux(a, x), uy(a, y), ux(a, i), uy(a, j)), k, r, s) == M.out_of(M.touch(x, y, i, j), k, r, t) : +List<M.Exit>}:
  %Equal.sym(Maybe<&2, Game.Rot>, M.touch(ux(a, x), uy(a, y), ux(a, i), uy(a, j)), M.touch(x, y, i, j), touch_up(a, x, y, i, j)) :
    {M.out_of(_, k, r, s) == M.out_of(M.touch(x, y, i, j), k, r, t) : +List<M.Exit>}
  Equal.cong(+List<M.Exit>, +List<M.Exit>, z => M.out_of(M.touch(x, y, i, j), k, r, z), s, t, e)

def outs_up(ts: +List<Game.Tile>, +a: P.Axis, +k: Nat, +x: Nat, +y: Nat) ->
    {M.outs(ups(a, ts), k, ux(a, x), uy(a, y)) == M.outs(ts, k, x, y) : +List<M.Exit>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +i, +j, +r, ls}, +t}:
      match b:
        case Game.Smelter{}:
          outs_up(t, a, 1n+k, x, y)
        case Game.Node{}:
          outs_up(t, a, 1n+k, x, y)
        case Game.Conveyor{}:
          out_up(a, k, x, y, i, j, r, M.outs(ups(a, t), 1n+k, ux(a, x), uy(a, y)), M.outs(t, 1n+k, x, y), outs_up(t, a, 1n+k, x, y))
        case Game.Titanium{}:
          out_up(a, k, x, y, i, j, r, M.outs(ups(a, t), 1n+k, ux(a, x), uy(a, y)), M.outs(t, 1n+k, x, y), outs_up(t, a, 1n+k, x, y))

def front_up(r: Game.Rot, a: P.Axis, -x: Nat, -y: Nat) -> {M.front(r, ux(a, x), uy(a, y)) == up_at(a, M.front(r, x, y)) : Nat & Nat}:
  match r a:
    case Game.East{} P.X{}:
      {==}
    case Game.East{} P.Y{}:
      {==}
    case Game.North{} P.X{}:
      {==}
    case Game.North{} P.Y{}:
      {==}
    case Game.West{} P.X{}:
      {==}
    case Game.West{} P.Y{}:
      {==}
    case Game.South{} P.X{}:
      {==}
    case Game.South{} P.Y{}:
      {==}

def find_at_up(at: Nat & Nat, +a: P.Axis, +ts: +List<Game.Tile>) ->
    {M.find_at(ups(a, ts), up_at(a, at)) == up_spot(a, M.find_at(ts, at)) : Maybe<&2, M.Spot>}:
  match at:
    case (+x, +y):
      find_up(ts, a, 0n, x, y)

# A belt only asks what stands ahead, not where.
def track_up(o: Maybe<&2, M.Spot>, -a: P.Axis, -speed: U32, -r: Game.Rot) -> {M.track(speed, r, up_spot(a, o)) == M.track(speed, r, o) : M.Part}:
  match o:
    case None{}:
      {==}
    case Some{M.Spot{k, b, x, y, f}}:
      match b:
        case Game.Smelter{}:
          {==}
        case Game.Node{}:
          {==}
        case Game.Conveyor{}:
          {==}
        case Game.Titanium{}:
          {==}

def ahead_up(+a: P.Axis, +ts: +List<Game.Tile>, +r: Game.Rot, +x: Nat, +y: Nat) ->
    {M.find_at(ups(a, ts), M.front(r, ux(a, x), uy(a, y))) == up_spot(a, M.find_at(ts, M.front(r, x, y))) : Maybe<&2, M.Spot>}:
  %Equal.sym(Nat & Nat, M.front(r, ux(a, x), uy(a, y)), up_at(a, M.front(r, x, y)), front_up(r, a, x, y)) :
    {M.find_at(ups(a, ts), _) == up_spot(a, M.find_at(ts, M.front(r, x, y))) : Maybe<&2, M.Spot>}
  find_at_up(M.front(r, x, y), a, ts)

def port_up(port: Bool, +a: P.Axis, +speed: U32, +r: Game.Rot, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {M.port_track(port, speed, r, ups(a, ts), ux(a, x), uy(a, y)) == M.port_track(port, speed, r, ts, x, y) : M.Part}:
  match port:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, M.Spot>, M.find_at(ups(a, ts), M.front(r, ux(a, x), uy(a, y))), up_spot(a, M.find_at(ts, M.front(r, x, y))),
        ahead_up(a, ts, r, x, y)) : {M.track(speed, r, _) == M.track(speed, r, M.find_at(ts, M.front(r, x, y))) : M.Part}
      track_up(M.find_at(ts, M.front(r, x, y)), a, speed, r)

def sink_up(b: M.Box, a: P.Axis, -x: Nat, -y: Nat, -r: Game.Rot) -> {M.is_sink(up_box(a, b), ux(a, x), uy(a, y), r) == M.is_sink(b, x, y, r) : Bool}:
  match b a:
    case M.Box{l, o, i} P.X{}:
      {==}
    case M.Box{l, o, i} P.Y{}:
      {==}

def track_part_up(+a: P.Axis, +b: M.Box, +speed: U32, +r: Game.Rot, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {M.port_track(M.is_sink(up_box(a, b), ux(a, x), uy(a, y), r), speed, r, ups(a, ts), ux(a, x), uy(a, y)) ==
      M.port_track(M.is_sink(b, x, y, r), speed, r, ts, x, y) : M.Part}:
  %Equal.sym(Bool, M.is_sink(up_box(a, b), ux(a, x), uy(a, y), r), M.is_sink(b, x, y, r), sink_up(b, a, x, y, r)) :
    {M.port_track(_, speed, r, ups(a, ts), ux(a, x), uy(a, y)) == M.port_track(M.is_sink(b, x, y, r), speed, r, ts, x, y) : M.Part}
  port_up(M.is_sink(b, x, y, r), a, speed, r, ts, x, y)

def is_at_up(a: P.Axis, -x: Nat, -y: Nat, -i: Nat, -j: Nat) ->
    {Bool.and(Nat.is_eq(ux(a, x), ux(a, i)), Nat.is_eq(uy(a, y), uy(a, j))) == Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)) : Bool}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def or_eq(-a: Bool, +b: Bool, -c: Bool, +d: Bool, x: {a == b : Bool}, y: {c == d : Bool}) -> {Bool.or(a, c) == Bool.or(b, d) : Bool}:
  %Equal.sym(Bool, a, b, x) : {Bool.or(_, c) == Bool.or(b, d) : Bool}
  %Equal.sym(Bool, c, d, y) : {Bool.or(b, _) == Bool.or(b, d) : Bool}
  {==}

def linked_up(hs: +List<M.Hub>, +a: P.Axis, +x: Nat, +y: Nat) -> {M.linked_at(up_hubs(a, hs), ux(a, x), uy(a, y)) == M.linked_at(hs, x, y) : Bool}:
  match hs:
    case Nil{}:
      {==}
    case Con{M.Hub{k, +i, +j}, +t}:
      or_eq(Bool.and(Nat.is_eq(ux(a, i), ux(a, x)), Nat.is_eq(uy(a, j), uy(a, y))), Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y)),
        M.linked_at(up_hubs(a, t), ux(a, x), uy(a, y)), M.linked_at(t, x, y), is_at_up(a, i, j, x, y), linked_up(t, a, x, y))

def length_up(hs: +List<M.Hub>, -a: P.Axis) -> {List.length(&2, M.Hub, up_hubs(a, hs)) == List.length(&2, M.Hub, hs) : Nat}:
  match hs:
    case Nil{}:
      {==}
    case Con{M.Hub{k, i, j}, +t}:
      A.succ_cong(List.length(&2, M.Hub, up_hubs(a, t)), List.length(&2, M.Hub, t), length_up(t, a))

def range_up(a: P.Axis, -nx: Nat, -ny: Nat, -x: Nat, -y: Nat) -> {M.in_range(ux(a, nx), uy(a, ny), ux(a, x), uy(a, y)) == M.in_range(nx, ny, x, y) : Bool}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def powered_up(p: M.Power, +a: P.Axis, +x: Nat, +y: Nat) -> {M.powered(up_power(a, p), ux(a, x), uy(a, y)) == M.powered(p, x, y) : Bool}:
  match p:
    case M.Off{}:
      {==}
    case M.On{+nx, +ny, +hs}:
      or_eq(Maybe.is_some(&2, Game.Rot, M.touch(ux(a, x), uy(a, y), ux(a, nx), uy(a, ny))), Maybe.is_some(&2, Game.Rot, M.touch(x, y, nx, ny)),
        M.linked_at(up_hubs(a, hs), ux(a, x), uy(a, y)), M.linked_at(hs, x, y),
        Equal.cong(Maybe<&2, Game.Rot>, Bool, z => Maybe.is_some(&2, Game.Rot, z), M.touch(ux(a, x), uy(a, y), ux(a, nx), uy(a, ny)),
          M.touch(x, y, nx, ny), touch_up(a, x, y, nx, ny)), linked_up(hs, a, x, y))

def oven_eq(-on: Bool, +on2: Bool, -s: +List<M.Exit>, +t: +List<M.Exit>, x: {on == on2 : Bool}, y: {s == t : +List<M.Exit>}) ->
    {M.oven(M.Nominal{}, on, s) == M.oven(M.Nominal{}, on2, t) : M.Part}:
  %Equal.sym(Bool, on, on2, x) : {M.oven(M.Nominal{}, _, s) == M.oven(M.Nominal{}, on2, t) : M.Part}
  %Equal.sym(+List<M.Exit>, s, t, y) : {M.oven(M.Nominal{}, on2, _) == M.oven(M.Nominal{}, on2, t) : M.Part}
  {==}

def parts_up(rest: +List<Game.Tile>, +a: P.Axis, +ts: +List<Game.Tile>, +b: M.Box, +p: M.Power) ->
    {M.parts(ups(a, rest), ups(a, ts), M.Nominal{}, up_box(a, b), up_power(a, p)) == M.parts(rest, ts, M.Nominal{}, b, p) : +List<M.Part>}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{k, +x, +y, +r, ls}, +t}:
      match k:
        case Game.Smelter{}:
          cons_eq(M.oven(M.Nominal{}, M.powered(up_power(a, p), ux(a, x), uy(a, y)), M.outs(ups(a, ts), 0n, ux(a, x), uy(a, y))),
            M.oven(M.Nominal{}, M.powered(p, x, y), M.outs(ts, 0n, x, y)),
            M.parts(ups(a, t), ups(a, ts), M.Nominal{}, up_box(a, b), up_power(a, p)), M.parts(t, ts, M.Nominal{}, b, p),
            oven_eq(M.powered(up_power(a, p), ux(a, x), uy(a, y)), M.powered(p, x, y), M.outs(ups(a, ts), 0n, ux(a, x), uy(a, y)),
              M.outs(ts, 0n, x, y), powered_up(p, a, x, y), outs_up(ts, a, 0n, x, y)), parts_up(t, a, ts, b, p))
        case Game.Conveyor{}:
          cons_eq(M.port_track(M.is_sink(up_box(a, b), ux(a, x), uy(a, y), r), 18790482, r, ups(a, ts), ux(a, x), uy(a, y)),
            M.port_track(M.is_sink(b, x, y, r), 18790482, r, ts, x, y),
            M.parts(ups(a, t), ups(a, ts), M.Nominal{}, up_box(a, b), up_power(a, p)), M.parts(t, ts, M.Nominal{}, b, p),
            track_part_up(a, b, 18790482, r, ts, x, y), parts_up(t, a, ts, b, p))
        case Game.Titanium{}:
          cons_eq(M.port_track(M.is_sink(up_box(a, b), ux(a, x), uy(a, y), r), 43003360, r, ups(a, ts), ux(a, x), uy(a, y)),
            M.port_track(M.is_sink(b, x, y, r), 43003360, r, ts, x, y),
            M.parts(ups(a, t), ups(a, ts), M.Nominal{}, up_box(a, b), up_power(a, p)), M.parts(t, ts, M.Nominal{}, b, p),
            track_part_up(a, b, 43003360, r, ts, x, y), parts_up(t, a, ts, b, p))
        case Game.Node{}:
          cons_eq(M.Fixed{}, M.Fixed{}, M.parts(ups(a, t), ups(a, ts), M.Nominal{}, up_box(a, b), up_power(a, p)),
            M.parts(t, ts, M.Nominal{}, b, p), {==}, parts_up(t, a, ts, b, p))

# The box moves along.
def last_up(+x: Nat, s: Nat, pos: Yes(Nat.is_lt(0n, s))) -> {Nat.sub(1n+Nat.add(x, s), 1n) == 1n+Nat.sub(Nat.add(x, s), 1n) : Nat}:
  match s:
    case 0n:
      Empty.absurd({Nat.sub(1n+Nat.add(x, 0n), 1n) == 1n+Nat.sub(Nat.add(x, 0n), 1n) : Nat}, A.false_true(pos))
    case 1n++p:
      %Equal.sym(Nat, Nat.add(x, 1n+p), 1n+Nat.add(x, p), A.add_succ(x, p)) : {Nat.sub(1n+_, 1n) == 1n+Nat.sub(_, 1n) : Nat}
      A.succ_cong(Nat.add(x, p), Nat.sub(Nat.add(x, p), 0n), Equal.sym(Nat, Nat.sub(Nat.add(x, p), 0n), Nat.add(x, p), P.sub_zero(Nat.add(x, p))))

def right_up(a: P.Axis, +b: Game.Block, +x: Nat) ->
    {Nat.sub(Nat.add(ux(a, x), Game.size(b)), 1n) == ux(a, Nat.sub(Nat.add(x, Game.size(b)), 1n)) : Nat}:
  match a:
    case P.X{}:
      last_up(x, Game.size(b), P.size_pos(b))
    case P.Y{}:
      {==}

def box_step(a: P.Axis, -l: Nat, -o: Nat, -i: Nat, -x: Nat, -y: Nat, -e: Nat) ->
    {M.Box{Nat.min(ux(a, l), ux(a, x)), Nat.min(uy(a, o), uy(a, y)), Nat.max(ux(a, i), ux(a, e))} ==
      up_box(a, M.Box{Nat.min(l, x), Nat.min(o, y), Nat.max(i, e)}) : M.Box}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def boxed_up(ts: +List<Game.Tile>, b: M.Box, +a: P.Axis) -> {M.box(ups(a, ts), up_box(a, b)) == up_box(a, M.box(ts, b)) : M.Box}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+k, +x, +y, r, ls}, +t}:
      match b:
        case M.Box{+l, +o, +i}:
          +e = Nat.sub(Nat.add(x, Game.size(k)), 1n)
          %Equal.sym(Nat, Nat.sub(Nat.add(ux(a, x), Game.size(k)), 1n), ux(a, e), right_up(a, k, x)) :
            {M.box(ups(a, t), M.Box{Nat.min(ux(a, l), ux(a, x)), Nat.min(uy(a, o), uy(a, y)), Nat.max(ux(a, i), _)}) ==
              up_box(a, M.box(t, M.Box{Nat.min(l, x), Nat.min(o, y), Nat.max(i, e)})) : M.Box}
          %Equal.sym(M.Box, M.Box{Nat.min(ux(a, l), ux(a, x)), Nat.min(uy(a, o), uy(a, y)), Nat.max(ux(a, i), ux(a, e))},
            up_box(a, M.Box{Nat.min(l, x), Nat.min(o, y), Nat.max(i, e)}), box_step(a, l, o, i, x, y, e)) :
            {M.box(ups(a, t), _) == up_box(a, M.box(t, M.Box{Nat.min(l, x), Nat.min(o, y), Nat.max(i, e)})) : M.Box}
          boxed_up(t, M.Box{Nat.min(l, x), Nat.min(o, y), Nat.max(i, e)}, a)

def box_of_up(+a: P.Axis, t: Game.Tile, +ts: +List<Game.Tile>) -> {M.box_of(ups(a, t <> ts)) == up_box(a, M.box_of(t <> ts)) : M.Box}:
  match t:
    case Game.Tile{+k, +x, +y, r, ls}:
      %Equal.sym(Nat, Nat.sub(Nat.add(ux(a, x), Game.size(k)), 1n), ux(a, Nat.sub(Nat.add(x, Game.size(k)), 1n)), right_up(a, k, x)) :
        {M.box(ups(a, ts), M.Box{ux(a, x), uy(a, y), _}) == up_box(a, M.box(ts, M.Box{x, y, Nat.sub(Nat.add(x, Game.size(k)), 1n)})) : M.Box}
      boxed_up(ts, M.Box{x, y, Nat.sub(Nat.add(x, Game.size(k)), 1n)}, a)

def order_up(ts: +List<Game.Tile>, +a: P.Axis, +k: Nat) -> {M.order(ups(a, ts), k) == M.order(ts, k) : +List<Nat>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          order_up(t, a, 1n+k)
        case Game.Smelter{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(ups(a, t), 1n+k), M.order(t, 1n+k), order_up(t, a, 1n+k))
        case Game.Conveyor{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(ups(a, t), 1n+k), M.order(t, 1n+k), order_up(t, a, 1n+k))
        case Game.Titanium{}:
          Equal.cong(+List<Nat>, +List<Nat>, z => k <> z, M.order(ups(a, t), 1n+k), M.order(t, 1n+k), order_up(t, a, 1n+k))

def nodes_up(ts: +List<Game.Tile>, +a: P.Axis) -> {M.count_nodes(ups(a, ts)) == M.count_nodes(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          A.succ_cong(M.count_nodes(ups(a, t)), M.count_nodes(t), nodes_up(t, a))
        case Game.Smelter{}:
          nodes_up(t, a)
        case Game.Conveyor{}:
          nodes_up(t, a)
        case Game.Titanium{}:
          nodes_up(t, a)

def smelters_up(ts: +List<Game.Tile>, +a: P.Axis) -> {M.count_smelters(ups(a, ts)) == M.count_smelters(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          smelters_up(t, a)
        case Game.Smelter{}:
          A.succ_cong(M.count_smelters(ups(a, t)), M.count_smelters(t), smelters_up(t, a))
        case Game.Conveyor{}:
          smelters_up(t, a)
        case Game.Titanium{}:
          smelters_up(t, a)

def port_of_up(o: Maybe<&2, M.Spot>, -a: P.Axis) -> {M.port_of(up_spot(a, o)) == M.port_of(o) : Maybe<&2, Nat>}:
  match o:
    case None{}:
      {==}
    case Some{M.Spot{k, b, x, y, r}}:
      match b r:
        case Game.Conveyor{} Game.East{}:
          {==}
        case Game.Conveyor{} Game.North{}:
          {==}
        case Game.Conveyor{} Game.West{}:
          {==}
        case Game.Conveyor{} Game.South{}:
          {==}
        case Game.Titanium{} Game.East{}:
          {==}
        case Game.Titanium{} Game.North{}:
          {==}
        case Game.Titanium{} Game.West{}:
          {==}
        case Game.Titanium{} Game.South{}:
          {==}
        case Game.Smelter{} _:
          {==}
        case Game.Node{} _:
          {==}

def port_find_up(+a: P.Axis, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {M.port_of(M.find(ups(a, ts), 0n, ux(a, x), uy(a, y))) == M.port_of(M.find(ts, 0n, x, y)) : Maybe<&2, Nat>}:
  %Equal.sym(Maybe<&2, M.Spot>, M.find(ups(a, ts), 0n, ux(a, x), uy(a, y)), up_spot(a, M.find(ts, 0n, x, y)), find_up(ts, a, 0n, x, y)) :
    {M.port_of(_) == M.port_of(M.find(ts, 0n, x, y)) : Maybe<&2, Nat>}
  port_of_up(M.find(ts, 0n, x, y), a)

def bump(a: P.Axis, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {M.port_of(M.find(ups(a, ts), 0n, 1n+ux(a, x), 1n+uy(a, y))) == M.port_of(M.find(ts, 0n, 1n+x, 1n+y)) : Maybe<&2, Nat>}:
  match a:
    case P.X{}:
      port_find_up(P.X{}, ts, 1n+x, 1n+y)
    case P.Y{}:
      port_find_up(P.Y{}, ts, 1n+x, 1n+y)

def bump2(a: P.Axis, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) ->
    {M.port_of(M.find(ups(a, ts), 0n, 1n+ux(a, x), 2n+uy(a, y))) == M.port_of(M.find(ts, 0n, 1n+x, 2n+y)) : Maybe<&2, Nat>}:
  match a:
    case P.X{}:
      port_find_up(P.X{}, ts, 1n+x, 2n+y)
    case P.Y{}:
      port_find_up(P.Y{}, ts, 1n+x, 2n+y)

def is_port_up(+a: P.Axis, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) -> {M.is_port(ups(a, ts), ux(a, x), uy(a, y)) == M.is_port(ts, x, y) : Bool}:
  Equal.cong(Maybe<&2, Nat>, Bool, z => Maybe.is_some(&2, Nat, z), M.port_of(M.find(ups(a, ts), 0n, 1n+ux(a, x), 1n+uy(a, y))),
    M.port_of(M.find(ts, 0n, 1n+x, 1n+y)), bump(a, ts, x, y))

def is_port_up2(+a: P.Axis, +ts: +List<Game.Tile>, +x: Nat, +y: Nat) -> {M.is_port(ups(a, ts), ux(a, x), 1n+uy(a, y)) == M.is_port(ts, x, 1n+y) : Bool}:
  Equal.cong(Maybe<&2, Nat>, Bool, z => Maybe.is_some(&2, Nat, z), M.port_of(M.find(ups(a, ts), 0n, 1n+ux(a, x), 2n+uy(a, y))),
    M.port_of(M.find(ts, 0n, 1n+x, 2n+y)), bump2(a, ts, x, y))

def lt_up(a: P.Axis, -x: Nat, -y: Nat) -> {Nat.is_lt(ux(a, x), ux(a, y)) == Nat.is_lt(x, y) : Bool}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      {==}

def ports_up(b: M.Box, +a: P.Axis, +ts: +List<Game.Tile>) -> {M.ports(ups(a, ts), up_box(a, b)) == M.ports(ts, b) : Bool}:
  match b:
    case M.Box{+l, +o, +i}:
      +us = ups(a, ts)
      and_eq(Nat.is_lt(ux(a, l), ux(a, i)), Nat.is_lt(l, i),
        Bool.and(M.is_port(us, ux(a, l), uy(a, o)), Bool.and(M.is_port(us, ux(a, l), 1n+uy(a, o)), M.is_port(us, ux(a, i), uy(a, o)))),
        Bool.and(M.is_port(ts, l, o), Bool.and(M.is_port(ts, l, 1n+o), M.is_port(ts, i, o))), lt_up(a, l, i),
        and_eq(M.is_port(us, ux(a, l), uy(a, o)), M.is_port(ts, l, o), Bool.and(M.is_port(us, ux(a, l), 1n+uy(a, o)), M.is_port(us, ux(a, i), uy(a, o))),
          Bool.and(M.is_port(ts, l, 1n+o), M.is_port(ts, i, o)), is_port_up(a, ts, l, o),
          and_eq(M.is_port(us, ux(a, l), 1n+uy(a, o)), M.is_port(ts, l, 1n+o), M.is_port(us, ux(a, i), uy(a, o)), M.is_port(ts, i, o),
            is_port_up2(a, ts, l, o), is_port_up(a, ts, i, o))))

def feeds_eq(-a: +List<M.Part>, +b: +List<M.Part>, -c: Maybe<&2, Nat>, +d: Maybe<&2, Nat>, -e: Maybe<&2, Nat>, +f: Maybe<&2, Nat>, +r: R.Rate,
  +s: R.Rate, x: {a == b : +List<M.Part>}, y: {c == d : Maybe<&2, Nat>}, z: {e == f : Maybe<&2, Nat>}) ->
    {M.Machine{a, M.Feed{c, r}, M.Feed{e, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}:
  %Equal.sym(+List<M.Part>, a, b, x) : {M.Machine{_, M.Feed{c, r}, M.Feed{e, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}
  %Equal.sym(Maybe<&2, Nat>, c, d, y) : {M.Machine{b, M.Feed{_, r}, M.Feed{e, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}
  %Equal.sym(Maybe<&2, Nat>, e, f, z) : {M.Machine{b, M.Feed{d, r}, M.Feed{_, s}} == M.Machine{b, M.Feed{d, r}, M.Feed{f, s}} : M.Machine}
  {==}

def built_up(b: M.Box, q: R.Request, +a: P.Axis, +ts: +List<Game.Tile>, +p: M.Power) ->
    {built(ups(a, ts), up_box(a, b), up_power(a, p), q) == built(ts, b, p, q) : M.Machine}:
  match b q:
    case M.Box{+l, +o, +i} R.Request{w, +c, +s}:
      feeds_eq(M.parts(ups(a, ts), ups(a, ts), M.Nominal{}, up_box(a, M.Box{l, o, i}), up_power(a, p)), M.parts(ts, ts, M.Nominal{}, M.Box{l, o, i}, p),
        M.port_of(M.find(ups(a, ts), 0n, 1n+ux(a, l), 1n+uy(a, o))), M.port_of(M.find(ts, 0n, 1n+l, 1n+o)),
        M.port_of(M.find(ups(a, ts), 0n, 1n+ux(a, l), 2n+uy(a, o))), M.port_of(M.find(ts, 0n, 1n+l, 2n+o)), R.per_tick(c), R.per_tick(s),
        parts_up(ts, a, ts, M.Box{l, o, i}, p), bump(a, ts, l, o), bump2(a, ts, l, o))

# Found blocks are never at 0, where nothing could be linked.
def Seated(o: Maybe<&2, M.Spot>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{M.Spot{k, b, 1n+x, 1n+y, r}}:
      Unit
    case Some{M.Spot{k, b, x, y, r}}:
      Empty

def seated_if(c: Bool, -k: Nat, -b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot, -f: Unit -> Maybe<&2, M.Spot>, ok: Seated(f(Unit{}))) ->
    Seated(M.find.if(c, M.Spot{k, b, 1n+x, 1n+y, r}, f)):
  match c:
    case True{}:
      Unit{}
    case False{}:
      ok

def seated(ts: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat) -> Seated(M.find(ts, k, x, y)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{+b, +i, +j, +r, ls}, +t}:
      seated_if(Bool.and(M.inside(x, 1n+i, Game.size(b)), M.inside(y, 1n+j, Game.size(b))), k, b, i, j, r, u => M.find(t, 1n+k, x, y),
        seated(t, 1n+k, x, y))

def join_if_up(c: Bool, -a: P.Axis, -k: Nat, -x: Nat, -y: Nat, -hs: +List<M.Hub>) ->
    {M.join.if(c, M.Hub{k, ux(a, x), uy(a, y)}, up_hubs(a, hs)) == up_hubs(a, M.join.if(c, M.Hub{k, x, y}, hs)) : +List<M.Hub>}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def takes_up(+a: P.Axis, +nx: Nat, +ny: Nat, +x: Nat, +y: Nat, +hs: +List<M.Hub>) ->
    {Bool.and(M.in_range(ux(a, nx), uy(a, ny), ux(a, x), uy(a, y)), Bool.and(Nat.is_lt(List.length(&2, M.Hub, up_hubs(a, hs)), 10n),
        Bool.not(M.linked_at(up_hubs(a, hs), ux(a, x), uy(a, y))))) ==
      Bool.and(M.in_range(nx, ny, x, y), Bool.and(Nat.is_lt(List.length(&2, M.Hub, hs), 10n), Bool.not(M.linked_at(hs, x, y)))) : Bool}:
  +vs = up_hubs(a, hs)
  +far = M.linked_at(vs, ux(a, x), uy(a, y))
  and_eq(M.in_range(ux(a, nx), uy(a, ny), ux(a, x), uy(a, y)), M.in_range(nx, ny, x, y),
    Bool.and(Nat.is_lt(List.length(&2, M.Hub, vs), 10n), Bool.not(far)),
    Bool.and(Nat.is_lt(List.length(&2, M.Hub, hs), 10n), Bool.not(M.linked_at(hs, x, y))), range_up(a, nx, ny, x, y),
    and_eq(Nat.is_lt(List.length(&2, M.Hub, vs), 10n), Nat.is_lt(List.length(&2, M.Hub, hs), 10n), Bool.not(far), Bool.not(M.linked_at(hs, x, y)),
      Equal.cong(Nat, Bool, z => Nat.is_lt(z, 10n), List.length(&2, M.Hub, vs), List.length(&2, M.Hub, hs), length_up(hs, a)),
      Equal.cong(Bool, Bool, z => Bool.not(z), far, M.linked_at(hs, x, y), linked_up(hs, a, x, y))))

def join_smelter_up(+a: P.Axis, +k: Nat, +i: Nat, +j: Nat, +r: Game.Rot, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>) ->
    {M.join(up_spot(a, Some{M.Spot{k, Game.Smelter{}, 1n+i, 1n+j, r}}), ux(a, nx), uy(a, ny), up_hubs(a, hs)) ==
      up_hubs(a, M.join(Some{M.Spot{k, Game.Smelter{}, 1n+i, 1n+j, r}}, nx, ny, hs)) : +List<M.Hub>}:
  +out = up_hubs(a, M.join(Some{M.Spot{k, Game.Smelter{}, 1n+i, 1n+j, r}}, nx, ny, hs))
  +vs = up_hubs(a, hs)
  +c = Bool.and(M.in_range(nx, ny, i, j), Bool.and(Nat.is_lt(List.length(&2, M.Hub, hs), 10n), Bool.not(M.linked_at(hs, i, j))))
  %spot_up(a, k, Game.Smelter{}, i, j, r) : {M.join(Some{_}, ux(a, nx), uy(a, ny), vs) == out : +List<M.Hub>}
  %Equal.sym(Bool, Bool.and(M.in_range(ux(a, nx), uy(a, ny), ux(a, i), uy(a, j)), Bool.and(Nat.is_lt(List.length(&2, M.Hub, vs), 10n),
      Bool.not(M.linked_at(vs, ux(a, i), uy(a, j))))), c, takes_up(a, nx, ny, i, j, hs)) :
    {M.join.if(_, M.Hub{k, ux(a, i), uy(a, j)}, vs) == out : +List<M.Hub>}
  join_if_up(c, a, k, i, j, hs)

def join_up(o: Maybe<&2, M.Spot>, +a: P.Axis, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, ok: Seated(o)) ->
    {M.join(up_spot(a, o), ux(a, nx), uy(a, ny), up_hubs(a, hs)) == up_hubs(a, M.join(o, nx, ny, hs)) : +List<M.Hub>}:
  match o:
    case None{}:
      {==}
    case Some{M.Spot{k, b, x, y, r}}:
      match b x y:
        case Game.Smelter{} 1n++i 1n++j:
          join_smelter_up(a, k, i, j, r, nx, ny, hs)
        case Game.Smelter{} 0n _:
          match ok:
        case Game.Smelter{} 1n+i 0n:
          match ok:
        case Game.Node{} _ _:
          {==}
        case Game.Conveyor{} _ _:
          {==}
        case Game.Titanium{} _ _:
          {==}

def unlink_if_up(c: Bool, -a: P.Axis, -k: Nat, -x: Nat, -y: Nat, -t: +List<M.Hub>, -s: +List<M.Hub>, +u: +List<M.Hub>,
  e: {s == up_hubs(a, u) : +List<M.Hub>}) ->
    {M.unlink.if(c, M.Hub{k, ux(a, x), uy(a, y)}, up_hubs(a, t), s) == up_hubs(a, M.unlink.if(c, M.Hub{k, x, y}, t, u)) : +List<M.Hub>}:
  match c:
    case True{}:
      {==}
    case False{}:
      Equal.cong(+List<M.Hub>, +List<M.Hub>, z => M.Hub{k, ux(a, x), uy(a, y)} <> z, s, up_hubs(a, u), e)

def unlink_up(hs: +List<M.Hub>, +a: P.Axis, +i: Nat, +j: Nat) ->
    {M.unlink(up_hubs(a, hs), ux(a, i), uy(a, j)) == up_hubs(a, M.unlink(hs, i, j)) : +List<M.Hub>}:
  match hs:
    case Nil{}:
      {==}
    case Con{M.Hub{+k, +x, +y}, +t}:
      %Equal.sym(Bool, Bool.and(Nat.is_eq(ux(a, x), ux(a, i)), Nat.is_eq(uy(a, y), uy(a, j))), Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)),
        is_at_up(a, x, y, i, j)) : {M.unlink.if(_, M.Hub{k, ux(a, x), uy(a, y)}, up_hubs(a, t), M.unlink(up_hubs(a, t), ux(a, i), uy(a, j))) ==
          up_hubs(a, M.unlink(M.Hub{k, x, y} <> t, i, j)) : +List<M.Hub>}
      unlink_if_up(Bool.and(Nat.is_eq(x, i), Nat.is_eq(y, j)), a, k, x, y, t, M.unlink(up_hubs(a, t), ux(a, i), uy(a, j)), M.unlink(t, i, j),
        unlink_up(t, a, i, j))

def find_link_up(a: P.Axis, +ts: +List<Game.Tile>, +i: Nat, +j: Nat) ->
    {M.find(ups(a, ts), 0n, 1n+ux(a, i), 1n+uy(a, j)) == up_spot(a, M.find(ts, 0n, 1n+i, 1n+j)) : Maybe<&2, M.Spot>}:
  match a:
    case P.X{}:
      find_up(ts, P.X{}, 0n, 1n+i, 1n+j)
    case P.Y{}:
      find_up(ts, P.Y{}, 0n, 1n+i, 1n+j)

def link_if_up(c: Bool, +a: P.Axis, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +i: Nat, +j: Nat, +hs: +List<M.Hub>) ->
    {M.link.if(c, ups(a, ts), ux(a, nx), uy(a, ny), ux(a, i), uy(a, j), up_hubs(a, hs)) == up_hubs(a, M.link.if(c, ts, nx, ny, i, j, hs)) : +List<M.Hub>}:
  match c:
    case True{}:
      unlink_up(hs, a, i, j)
    case False{}:
      %Equal.sym(Maybe<&2, M.Spot>, M.find(ups(a, ts), 0n, 1n+ux(a, i), 1n+uy(a, j)), up_spot(a, M.find(ts, 0n, 1n+i, 1n+j)), find_link_up(a, ts, i, j)) :
        {M.join(_, ux(a, nx), uy(a, ny), up_hubs(a, hs)) == up_hubs(a, M.join(M.find(ts, 0n, 1n+i, 1n+j), nx, ny, hs)) : +List<M.Hub>}
      join_up(M.find(ts, 0n, 1n+i, 1n+j), a, nx, ny, hs, seated(ts, 0n, 1n+i, 1n+j))

def link_up(+a: P.Axis, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +i: Nat, +j: Nat, +hs: +List<M.Hub>) ->
    {linked(up_hubs(a, hs), ups(a, ts), ux(a, nx), uy(a, ny), ux(a, i), uy(a, j)) == up_hubs(a, linked(hs, ts, nx, ny, i, j)) : +List<M.Hub>}:
  %Equal.sym(Bool, M.linked_at(up_hubs(a, hs), ux(a, i), uy(a, j)), M.linked_at(hs, i, j), linked_up(hs, a, i, j)) :
    {M.link.if(_, ups(a, ts), ux(a, nx), uy(a, ny), ux(a, i), uy(a, j), up_hubs(a, hs)) == up_hubs(a, linked(hs, ts, nx, ny, i, j)) : +List<M.Hub>}
  link_if_up(M.linked_at(hs, i, j), a, ts, nx, ny, i, j, hs)

def links_up(ks: +List<Game.Link>, +a: P.Axis, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>) ->
    {M.link_all(up_links(a, ks), ups(a, ts), ux(a, nx), uy(a, ny), up_hubs(a, hs)) == up_hubs(a, M.link_all(ks, ts, nx, ny, hs)) : +List<M.Hub>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+i, +j}, +t}:
      %Equal.sym(+List<M.Hub>, linked(up_hubs(a, hs), ups(a, ts), ux(a, nx), uy(a, ny), ux(a, i), uy(a, j)), up_hubs(a, linked(hs, ts, nx, ny, i, j)),
        link_up(a, ts, nx, ny, i, j, hs)) :
          {M.link_all(up_links(a, t), ups(a, ts), ux(a, nx), uy(a, ny), _) == up_hubs(a, M.link_all(t, ts, nx, ny, linked(hs, ts, nx, ny, i, j))) : +List<M.Hub>}
      links_up(t, a, ts, nx, ny, linked(hs, ts, nx, ny, i, j))

def energise_up(c: Bool, -a: P.Axis, -hs: +List<M.Hub>, -x: Nat, -y: Nat) ->
    {M.energise(up_hubs(a, hs), c, ux(a, x), uy(a, y)) == up_power(a, M.energise(hs, c, x, y)) : M.Power}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def node_up(+a: P.Axis, +hs: +List<M.Hub>, +x: Nat, +y: Nat) ->
    {M.grid.at(up_hubs(a, hs), ux(a, x), uy(a, y)) == up_power(a, M.grid.at(hs, x, y)) : M.Power}:
  %Equal.sym(Nat, List.length(&2, M.Hub, up_hubs(a, hs)), List.length(&2, M.Hub, hs), length_up(hs, a)) :
    {M.energise(up_hubs(a, hs), Nat.is_lt(_, 10n), ux(a, x), uy(a, y)) == up_power(a, M.grid.at(hs, x, y)) : M.Power}
  energise_up(Nat.is_lt(List.length(&2, M.Hub, hs), 10n), a, hs, x, y)

def grid_up(rest: +List<Game.Tile>, +a: P.Axis, +ts: +List<Game.Tile>) -> {M.grid(ups(a, rest), ups(a, ts)) == up_power(a, M.grid(rest, ts)) : M.Power}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +x, +y, r, +ls}, +t}:
      match b:
        case Game.Node{}:
          %Equal.sym(+List<M.Hub>, M.link_all(up_links(a, ls), ups(a, ts), ux(a, x), uy(a, y), Nil{}), up_hubs(a, M.link_all(ls, ts, x, y, Nil{})),
            links_up(ls, a, ts, x, y, Nil{})) :
              {M.grid.at(_, ux(a, x), uy(a, y)) == up_power(a, M.grid.at(M.link_all(ls, ts, x, y, Nil{}), x, y)) : M.Power}
          node_up(a, M.link_all(ls, ts, x, y, Nil{}), x, y)
        case Game.Smelter{}:
          grid_up(t, a, ts)
        case Game.Conveyor{}:
          grid_up(t, a, ts)
        case Game.Titanium{}:
          grid_up(t, a, ts)

# The start, with only the trial's own checks. Whether the tiles fit is
# settled at the end.
def core(+ts: +List<Game.Tile>, +q: R.Request) -> M.Live:
  start_of(built(ts, M.box_of(ts), M.grid(ts, ts), q), M.order(ts, 0n), M.trial.tiles(ts))

def trial_up(+a: P.Axis, +t: Game.Tile, +more: +List<Game.Tile>) -> {M.trial.tiles(ups(a, t <> more)) == M.trial.tiles(t <> more) : Bool}:
  +ts = {t <> more : +List<Game.Tile>}
  +us = ups(a, ts)
  and_eq(Nat.is_eq(M.count_nodes(us), 1n), Nat.is_eq(M.count_nodes(ts), 1n),
    Bool.and(Nat.is_lt(0n, M.count_smelters(us)), M.ports(us, M.box_of(us))),
    Bool.and(Nat.is_lt(0n, M.count_smelters(ts)), M.ports(ts, M.box_of(ts))),
    Equal.cong(Nat, Bool, z => Nat.is_eq(z, 1n), M.count_nodes(us), M.count_nodes(ts), nodes_up(ts, a)),
    and_eq(Nat.is_lt(0n, M.count_smelters(us)), Nat.is_lt(0n, M.count_smelters(ts)), M.ports(us, M.box_of(us)), M.ports(ts, M.box_of(ts)),
      Equal.cong(Nat, Bool, z => Nat.is_lt(0n, z), M.count_smelters(us), M.count_smelters(ts), smelters_up(ts, a)),
      (%Equal.sym(M.Box, M.box_of(us), up_box(a, M.box_of(ts)), box_of_up(a, t, more)) : {M.ports(us, _) == M.ports(ts, M.box_of(ts)) : Bool};
        ports_up(M.box_of(ts), a, ts))))

def core_up(+a: P.Axis, ts: +List<Game.Tile>, +q: R.Request) -> {core(ups(a, ts), q) == core(ts, q) : M.Live}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +more}:
      +vs = {t <> more : +List<Game.Tile>}
      +us = ups(a, vs)
      start_eq(built(us, M.box_of(us), M.grid(us, us), q), built(vs, M.box_of(vs), M.grid(vs, vs), q), M.order(us, 0n), M.order(vs, 0n),
        M.trial.tiles(us), M.trial.tiles(vs),
        (%Equal.sym(M.Box, M.box_of(us), up_box(a, M.box_of(vs)), box_of_up(a, t, more)) :
            {built(us, _, M.grid(us, us), q) == built(vs, M.box_of(vs), M.grid(vs, vs), q) : M.Machine};
          %Equal.sym(M.Power, M.grid(us, us), up_power(a, M.grid(vs, vs)), grid_up(vs, a, vs)) :
            {built(us, up_box(a, M.box_of(vs)), _, q) == built(vs, M.box_of(vs), M.grid(vs, vs), q) : M.Machine}
          built_up(M.box_of(vs), q, a, vs, M.grid(vs, vs))), order_up(vs, a, 0n), trial_up(a, t, more))

# Every tile and link lies at d, e or further.
def FirmLinks(ks: +List<Game.Link>, +d: Nat, +e: Nat) -> Data:
  match ks:
    case Nil{}:
      Unit
    case Con{k, t}:
      M.Both(Yes(P.link_kept(d, e, k)), FirmLinks(t, d, e))

def Firm(ts: +List<Game.Tile>, +d: Nat, +e: Nat) -> Data:
  match ts:
    case Nil{}:
      Unit
    case Con{Game.Tile{b, x, y, r, ls}, t}:
      M.Both(M.Both(Yes(Nat.is_le(d, x)), Yes(Nat.is_le(e, y))), M.Both(FirmLinks(ls, d, e), Firm(t, d, e)))

def le_ux(a: P.Axis, +d: Nat, +x: Nat, e: Yes(Nat.is_le(ux(a, d), x))) -> Yes(Nat.is_le(d, x)):
  match a:
    case P.X{}:
      A.le_trans(d, 1n+d, x, A.le_succ(d), e)
    case P.Y{}:
      e

def le_uy(a: P.Axis, +d: Nat, +x: Nat, e: Yes(Nat.is_le(uy(a, d), x))) -> Yes(Nat.is_le(d, x)):
  match a:
    case P.X{}:
      e
    case P.Y{}:
      A.le_trans(d, 1n+d, x, A.le_succ(d), e)

def kept_less(+a: P.Axis, +d: Nat, +e: Nat, +x: Nat, +y: Nat, +ok: Yes(P.link_kept(ux(a, d), uy(a, e), Game.Link{x, y}))) ->
    Yes(P.link_kept(d, e, Game.Link{x, y})):
  P.and_i(Nat.is_le(d, x), Nat.is_le(e, y), le_ux(a, d, x, P.and_l(Nat.is_le(ux(a, d), x), Nat.is_le(uy(a, e), y), ok)),
    le_uy(a, e, y, P.and_r(Nat.is_le(ux(a, d), x), Nat.is_le(uy(a, e), y), ok)))

def links_less(ks: +List<Game.Link>, +a: P.Axis, +d: Nat, +e: Nat, ok: FirmLinks(ks, ux(a, d), uy(a, e))) -> FirmLinks(ks, d, e):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{+x, +y}, t}:
      (one, more) = ok
      (kept_less(a, d, e, x, y, one), links_less(t, a, d, e, more))

def firm_less(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, +e: Nat, ok: Firm(ts, ux(a, d), uy(a, e))) -> Firm(ts, d, e):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{b, +x, +y, r, ls}, t}:
      (at, m) = ok
      (px, py) = at
      (links, more) = m
      ((le_ux(a, d, x, px), le_uy(a, e, y, py)), (links_less(ls, a, d, e, links), firm_less(t, a, d, e, more)))

def one_back(x: Nat, d: Nat, e: Yes(Nat.is_le(1n+d, x))) -> {1n+Nat.sub(x, 1n+d) == Nat.sub(x, d) : Nat}:
  match x d:
    case 0n d:
      Empty.absurd({1n+Nat.sub(0n, 1n+d) == Nat.sub(0n, d) : Nat}, A.false_true(e))
    case 1n++p 0n:
      A.succ_cong(Nat.sub(p, 0n), p, P.sub_zero(p))
    case 1n+p 1n+q:
      one_back(p, q, e)

def back_x(a: P.Axis, +x: Nat, +d: Nat, e: Yes(Nat.is_le(ux(a, d), x))) -> {ux(a, Nat.sub(x, ux(a, d))) == Nat.sub(x, d) : Nat}:
  match a:
    case P.X{}:
      one_back(x, d, e)
    case P.Y{}:
      {==}

def back_y(a: P.Axis, +x: Nat, +d: Nat, e: Yes(Nat.is_le(uy(a, d), x))) -> {uy(a, Nat.sub(x, uy(a, d))) == Nat.sub(x, d) : Nat}:
  match a:
    case P.X{}:
      {==}
    case P.Y{}:
      one_back(x, d, e)

def link_eq(-x: Nat, +x2: Nat, -y: Nat, +y2: Nat, -s: +List<Game.Link>, +t: +List<Game.Link>, a: {x == x2 : Nat}, b: {y == y2 : Nat},
  c: {s == t : +List<Game.Link>}) -> {Game.Link{x, y} <> s == Game.Link{x2, y2} <> t : +List<Game.Link>}:
  %Equal.sym(Nat, x, x2, a) : {Game.Link{_, y} <> s == Game.Link{x2, y2} <> t : +List<Game.Link>}
  %Equal.sym(Nat, y, y2, b) : {Game.Link{x2, _} <> s == Game.Link{x2, y2} <> t : +List<Game.Link>}
  %Equal.sym(+List<Game.Link>, s, t, c) : {Game.Link{x2, y2} <> _ == Game.Link{x2, y2} <> t : +List<Game.Link>}
  {==}

def tile_eq(+b: Game.Block, +r: Game.Rot, -x: Nat, +x2: Nat, -y: Nat, +y2: Nat, -k: +List<Game.Link>, +k2: +List<Game.Link>, -s: +List<Game.Tile>,
  +t: +List<Game.Tile>, a: {x == x2 : Nat}, c: {y == y2 : Nat}, d: {k == k2 : +List<Game.Link>}, e: {s == t : +List<Game.Tile>}) ->
    {Game.Tile{b, x, y, r, k} <> s == Game.Tile{b, x2, y2, r, k2} <> t : +List<Game.Tile>}:
  %Equal.sym(Nat, x, x2, a) : {Game.Tile{b, _, y, r, k} <> s == Game.Tile{b, x2, y2, r, k2} <> t : +List<Game.Tile>}
  %Equal.sym(Nat, y, y2, c) : {Game.Tile{b, x2, _, r, k} <> s == Game.Tile{b, x2, y2, r, k2} <> t : +List<Game.Tile>}
  %Equal.sym(+List<Game.Link>, k, k2, d) : {Game.Tile{b, x2, y2, r, _} <> s == Game.Tile{b, x2, y2, r, k2} <> t : +List<Game.Tile>}
  %Equal.sym(+List<Game.Tile>, s, t, e) : {Game.Tile{b, x2, y2, r, k2} <> _ == Game.Tile{b, x2, y2, r, k2} <> t : +List<Game.Tile>}
  {==}

def links_back(ks: +List<Game.Link>, +a: P.Axis, +d: Nat, +e: Nat, ok: FirmLinks(ks, ux(a, d), uy(a, e))) ->
    {up_links(a, P.shift_links(ks, ux(a, d), uy(a, e))) == P.shift_links(ks, d, e) : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +t}:
      (+one, more) = ok
      %Equal.sym(Bool, P.link_kept(ux(a, d), uy(a, e), Game.Link{x, y}), True{}, one) :
        {up_links(a, P.keep_link(_, Game.Link{Nat.sub(x, ux(a, d)), Nat.sub(y, uy(a, e))}, P.shift_links(t, ux(a, d), uy(a, e)))) ==
          P.shift_links(Game.Link{x, y} <> t, d, e) : +List<Game.Link>}
      %Equal.sym(Bool, P.link_kept(d, e, Game.Link{x, y}), True{}, kept_less(a, d, e, x, y, one)) :
        {Game.Link{ux(a, Nat.sub(x, ux(a, d))), uy(a, Nat.sub(y, uy(a, e)))} <> up_links(a, P.shift_links(t, ux(a, d), uy(a, e))) ==
          P.keep_link(_, Game.Link{Nat.sub(x, d), Nat.sub(y, e)}, P.shift_links(t, d, e)) : +List<Game.Link>}
      link_eq(ux(a, Nat.sub(x, ux(a, d))), Nat.sub(x, d), uy(a, Nat.sub(y, uy(a, e))), Nat.sub(y, e), up_links(a, P.shift_links(t, ux(a, d), uy(a, e))),
        P.shift_links(t, d, e), back_x(a, x, d, P.and_l(Nat.is_le(ux(a, d), x), Nat.is_le(uy(a, e), y), one)),
        back_y(a, y, e, P.and_r(Nat.is_le(ux(a, d), x), Nat.is_le(uy(a, e), y), one)), links_back(t, a, d, e, more))

# Moving back by one more tile and up again.
def tiles_back(ts: +List<Game.Tile>, +a: P.Axis, +d: Nat, +e: Nat, ok: Firm(ts, ux(a, d), uy(a, e))) ->
    {ups(a, P.shift_all(ts, ux(a, d), uy(a, e))) == P.shift_all(ts, d, e) : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +t}:
      (at, m) = ok
      (px, py) = at
      (links, more) = m
      tile_eq(b, r, ux(a, Nat.sub(x, ux(a, d))), Nat.sub(x, d), uy(a, Nat.sub(y, uy(a, e))), Nat.sub(y, e),
        up_links(a, P.shift_links(ls, ux(a, d), uy(a, e))), P.shift_links(ls, d, e), ups(a, P.shift_all(t, ux(a, d), uy(a, e))), P.shift_all(t, d, e),
        back_x(a, x, d, px), back_y(a, y, e, py), links_back(ls, a, d, e, links), tiles_back(t, a, d, e, more))

def core_back(+a: P.Axis, +ts: +List<Game.Tile>, +d: Nat, +e: Nat, +q: R.Request, ok: Firm(ts, ux(a, d), uy(a, e))) ->
    {core(P.shift_all(ts, ux(a, d), uy(a, e)), q) == core(P.shift_all(ts, d, e), q) : M.Live}:
  +us = P.shift_all(ts, ux(a, d), uy(a, e))
  %tiles_back(ts, a, d, e, ok) : {core(us, q) == core(_, q) : M.Live}
  Equal.sym(M.Live, core(ups(a, us), q), core(us, q), core_up(a, us, q))

def fall_x(d: Nat, +ts: +List<Game.Tile>, +e: Nat, +q: R.Request, +ok: Firm(ts, d, e)) ->
    {core(P.shift_all(ts, d, e), q) == core(P.shift_all(ts, 0n, e), q) : M.Live}:
  match d:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(M.Live, core(P.shift_all(ts, 1n+p, e), q), core(P.shift_all(ts, p, e), q), core(P.shift_all(ts, 0n, e), q),
        core_back(P.X{}, ts, p, e, q, ok), fall_x(p, ts, e, q, firm_less(ts, P.X{}, p, e, ok)))

def fall_y(e: Nat, +ts: +List<Game.Tile>, +q: R.Request, +ok: Firm(ts, 0n, e)) ->
    {core(P.shift_all(ts, 0n, e), q) == core(P.shift_all(ts, 0n, 0n), q) : M.Live}:
  match e:
    case 0n:
      {==}
    case 1n++p:
      Equal.trans(M.Live, core(P.shift_all(ts, 0n, 1n+p), q), core(P.shift_all(ts, 0n, p), q), core(P.shift_all(ts, 0n, 0n), q),
        core_back(P.Y{}, ts, 0n, p, q, ok), fall_y(p, ts, q, firm_less(ts, P.Y{}, 0n, p, ok)))

def firm_x(d: Nat, +ts: +List<Game.Tile>, +e: Nat, +ok: Firm(ts, d, e)) -> Firm(ts, 0n, e):
  match d:
    case 0n:
      ok
    case 1n++p:
      firm_x(p, ts, e, firm_less(ts, P.X{}, p, e, ok))

def links_still(ks: +List<Game.Link>) -> {P.shift_links(ks, 0n, 0n) == ks : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +t}:
      %Equal.sym(Bool, P.link_kept(0n, 0n, Game.Link{x, y}), True{}, P.and_i(Nat.is_le(0n, x), Nat.is_le(0n, y), A.zero_le(x), A.zero_le(y))) :
        {P.keep_link(_, Game.Link{Nat.sub(x, 0n), Nat.sub(y, 0n)}, P.shift_links(t, 0n, 0n)) == Game.Link{x, y} <> t : +List<Game.Link>}
      link_eq(Nat.sub(x, 0n), x, Nat.sub(y, 0n), y, P.shift_links(t, 0n, 0n), t, P.sub_zero(x), P.sub_zero(y), links_still(t))

def tiles_still(ts: +List<Game.Tile>) -> {P.shift_all(ts, 0n, 0n) == ts : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +t}:
      tile_eq(b, r, Nat.sub(x, 0n), x, Nat.sub(y, 0n), y, P.shift_links(ls, 0n, 0n), ls, P.shift_all(t, 0n, 0n), t, P.sub_zero(x), P.sub_zero(y),
        links_still(ls), tiles_still(t))

def core_moved(+ts: +List<Game.Tile>, +d: Nat, +e: Nat, +q: R.Request, +ok: Firm(ts, d, e)) -> {core(P.shift_all(ts, d, e), q) == core(ts, q) : M.Live}:
  Equal.trans(M.Live, core(P.shift_all(ts, d, e), q), core(P.shift_all(ts, 0n, e), q), core(ts, q), fall_x(d, ts, e, q, ok),
    (%tiles_still(ts) : {core(P.shift_all(ts, 0n, e), q) == core(_, q) : M.Live};
      fall_y(e, ts, q, firm_x(d, ts, e, ok))))

# Links that hit something lie in the box, as the tiles do.
def first(-X: Type, -Y: Type, p: X & Y) -> X:
  (x, y) = p
  x

def firm_links(ks: +List<Game.Link>, +ts: +List<Game.Tile>, +dx: Nat, +dy: Nat, +fx: Yes(P.floor(ts, P.X{}, dx)), +fy: Yes(P.floor(ts, P.Y{}, dy)),
  +e: Yes(Msch.aimed(ts, ks))) -> FirmLinks(ks, dx, dy):
  match ks:
    case Nil{}:
      Unit{}
    case Con{+k, +t}:
      (first(Yes(P.link_kept(dx, dy, k)), Yes(Msch.hit(P.shift_all(ts, dx, dy), P.shift_link(k, dx, dy))),
          Msch.hit_shift(ts, k, dx, dy, fx, fy, P.and_l(Msch.hit(ts, k), Msch.aimed(ts, t), e))),
        firm_links(t, ts, dx, dy, fx, fy, P.and_r(Msch.hit(ts, k), Msch.aimed(ts, t), e)))

def firm_tiles(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +dx: Nat, +dy: Nat, +fx: Yes(P.floor(ts, P.X{}, dx)), +fy: Yes(P.floor(ts, P.Y{}, dy)),
  +gx: Yes(P.floor(us, P.X{}, dx)), +gy: Yes(P.floor(us, P.Y{}, dy)), +e: Yes(Msch.neat(ts, us))) -> Firm(us, dx, dy):
  match us:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{+b, +x, +y, +r, +ls}, +more}:
      +c = Msch.around(b, x, y, r, ts)
      +px = P.and_l(Nat.is_le(dx, x), P.floor(more, P.X{}, dx), gx)
      +py = P.and_l(Nat.is_le(dy, y), P.floor(more, P.Y{}, dy), gy)
      ((px, py), (firm_links(ls, c, dx, dy, P.and_i(Nat.is_le(dx, x), P.floor(ts, P.X{}, dx), px, fx), P.and_i(Nat.is_le(dy, y), P.floor(ts, P.Y{}, dy), py, fy),
          P.and_l(Msch.aimed(c, ls), Msch.neat(ts, more), e)),
        firm_tiles(more, ts, dx, dy, fx, fy, P.and_r(Nat.is_le(dx, x), P.floor(more, P.X{}, dx), gx), P.and_r(Nat.is_le(dy, y), P.floor(more, P.Y{}, dy), gy),
          P.and_r(Msch.aimed(c, ls), Msch.neat(ts, more), e))))

def firm_box(+ts: +List<Game.Tile>, +e: Yes(Msch.neat(ts, ts))) -> Firm(ts, P.low(ts, P.X{}), P.low(ts, P.Y{})):
  firm_tiles(ts, ts, P.low(ts, P.X{}), P.low(ts, P.Y{}), P.low_floor(ts, P.X{}), P.low_floor(ts, P.Y{}), P.low_floor(ts, P.X{}), P.low_floor(ts, P.Y{}), e)

# Replacing the verdict on where the tiles lie.
def judged(ok: Bool, x: M.Live) -> M.Live:
  match x:
    case M.Live{m, M.State{cells, order, coal, sand, clock, fault}}:
      M.Live{m, M.State{cells, order, coal, sand, clock, Bool.not(ok)}}

def faulted(x: M.Live) -> Bool:
  match x:
    case M.Live{m, M.State{cells, order, coal, sand, clock, fault}}:
      fault

def unflag(b: Bool, e: {Bool.not(b) == False{} : Bool}) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), A.true_false(e))

def moved_trial(+ts: +List<Game.Tile>, +us: +List<Game.Tile>, +q: R.Request, e: {core(us, q) == core(ts, q) : M.Live}, ok: Yes(M.trial.tiles(ts))) ->
    Yes(M.trial.tiles(us)):
  unflag(M.trial.tiles(us), Equal.trans(Bool, Bool.not(M.trial.tiles(us)), Bool.not(M.trial.tiles(ts)), False{},
    Equal.cong(M.Live, Bool, z => faulted(z), core(us, q), core(ts, q), e),
    (%Equal.sym(Bool, M.trial.tiles(ts), True{}, ok) : {Bool.not(_) == False{} : Bool};
      {==})))

def core_start(+ts: +List<Game.Tile>, +us: +List<Game.Tile>, +q: R.Request, e: {core(ts, q) == core(us, q) : M.Live}, a: Yes(accepted(ts)),
  b: Yes(accepted(us))) -> {start(ts, M.grid(ts, ts), q) == start(us, M.grid(us, us), q) : M.Live}:
  %Equal.sym(Bool, accepted(ts), True{}, a) : {start_of(built(ts, M.box_of(ts), M.grid(ts, ts), q), M.order(ts, 0n), _) == start(us, M.grid(us, us), q) : M.Live}
  %Equal.sym(Bool, accepted(us), True{}, b) : {start_of(built(ts, M.box_of(ts), M.grid(ts, ts), q), M.order(ts, 0n), True{}) ==
    start_of(built(us, M.box_of(us), M.grid(us, us), q), M.order(us, 0n), _) : M.Live}
  Equal.cong(M.Live, M.Live, z => judged(True{}, z), core(ts, q), core(us, q), e)

def moved_runs(+q: R.Request, +w: Nat, +h: Nat, +ts: +List<Game.Tile>, +n: Nat, +near: Yes(Msch.neat(ts, ts)), +e: Yes(M.trial(Game.Layout{w, h, ts})),
  runs: Runs.runs(q, Game.Layout{w, h, ts}, n)) -> Runs.runs(q, P.normal(Game.Layout{w, h, ts}), n):
  +l = {Game.Layout{w, h, ts} : Game.Layout}
  +us = P.shift_all(ts, P.low(ts, P.X{}), P.low(ts, P.Y{}))
  +r = M.split(q, Nat.sub(n, 1n))
  +same = core_moved(ts, P.low(ts, P.X{}), P.low(ts, P.Y{}), r, firm_box(ts, near))
  carry(q, l, P.normal(l), n, core_start(ts, us, r, Equal.sym(M.Live, core(us, r), core(ts, r), same), e,
    P.and_i(P.placeable(Game.Layout{0n, 0n, us}), M.trial.tiles(us),
      P.valid_placeable(P.normal(l), P.placeable_normal(l, P.and_l(P.placeable(l), M.trial.tiles(ts), e))),
      moved_trial(ts, us, r, same, P.and_r(P.placeable(l), M.trial.tiles(ts), e)))), runs)

def moved_if(ok: Bool, +q: R.Request, l: Game.Layout, +n: Nat, +near: Yes(Msch.neat(P.tiles(l), P.tiles(l))), +e: {M.trial(l) == ok : Bool},
  runs: Runs.runs(q, l, n)) -> Runs.runs(q, P.normal(l), n):
  match ok l:
    case False{} +l:
      barren_runs(q, l, P.normal(l), n, rejected(q, l, n, e), runs)
    case True{} Game.Layout{+w, +h, +ts}:
      moved_runs(q, w, h, ts, n, near, e, runs)

# A print whose links all hit something can move to the origin.
law moved:
  for +q: R.Request
  for +l: Game.Layout
  for +n: Nat
  for +near: Yes(Msch.neat(P.tiles(l), P.tiles(l)))
  for runs: Runs.runs(q, l, n)
  Runs.runs(q, P.normal(l), n)

def moved(q, l, n, near, runs):
  moved_if(M.trial(l), q, l, n, near, {==}, runs)

# Msch.generate and Lift.generate take this as `keep`.
law keep_runs:
  for q: R.Request
  for l: Game.Layout
  for n: Nat
  for ok: Yes(Msch.valid(l))
  for runs: Runs.runs(q, l, n)
  Runs.runs(q, Msch.norm(l), n)

def keep_runs(q, l, n, ok, runs):
  match q l:
    case R.Request{+a, +b, +c} Game.Layout{+w, +h, +ts}:
      Msch.keep_runs(R.Request, r => k => m => Runs.runs(r, k, m), +r => +k => +m => e => x => dead(r, k, m, x),
        +r => +k => +m => e => +near => x => moved(r, k, m, near, x), R.Request{a, b, c}, Game.Layout{w, h, ts}, n, ok, runs)

# No node on the grid
# -------------------

def quiet_start(+ts: +List<Game.Tile>, b: M.Box, q: R.Request) -> Quiet(start_of(built(ts, b, M.Off{}, q), M.order(ts, 0n), accepted(ts))):
  match b q:
    case M.Box{+l, +o, +i} R.Request{w, c, s}:
      (off_dark(ts, ts, M.Box{l, o, i}), fresh_cold(M.parts(ts, ts, M.Nominal{}, M.Box{l, o, i}, M.Off{})))

def unlit(+q: R.Request, +l: Game.Layout, +n: Nat, +e: {M.grid(P.tiles(l), P.tiles(l)) == M.Off{} : M.Power}) -> Barren(q, l, n):
  +ts = P.tiles(l)
  +r = M.split(q, Nat.sub(n, 1n))
  +t => (%Equal.sym(M.Live, M.init(Runs.job(q, l, n)), start(ts, M.grid(ts, ts), r), init_start(q, l, n)) :
      {C.made(~M.Live, ~M.step, ~M.silicon, t, _) == 0n : Nat};
    %Equal.sym(M.Power, M.grid(ts, ts), M.Off{}, e) : {C.made(~M.Live, ~M.step, ~M.silicon, t, start(ts, _, r)) == 0n : Nat}
    quiet_makes_none(t, start(ts, M.Off{}, r), quiet_start(ts, M.box_of(ts), r)))

# One link list per choice of smelters
# ------------------------------------

# Whether the node needs a link to power the smelter at x, y. It powers the
# ones it touches anyway.
def want(p: M.Power, +x: Nat, +y: Nat) -> Bool:
  match p:
    case M.Off{}:
      False{}
    case M.On{nx, ny, hs}:
      Bool.and(Bool.not(Maybe.is_some(&2, Game.Rot, M.touch(x, y, nx, ny))), M.linked_at(hs, x, y))

# Their lower left corners, in tile order.
def chosen(ts: +List<Game.Tile>, +p: M.Power) -> +List<Game.Link>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{Game.Smelter{}, +x, +y, r, ls}, t}:
      P.keep_link(want(p, x, y), Game.Link{x, y}, chosen(t, p))
    case Con{u, t}:
      chosen(t, p)

def plug(b: Game.Block, ks: +List<Game.Link>) -> +List<Game.Link>:
  match b:
    case Game.Node{}:
      ks
    case o:
      Nil{}

# The same tiles, with ks as the links of every node.
def rewire(ts: +List<Game.Tile>, +ks: +List<Game.Link>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{+b, x, y, r, ls}, t}:
      Game.Tile{b, x, y, r, plug(b, ks)} <> rewire(t, ks)

# The links that `simple` leaves.
def needed(+l: Game.Layout) -> +List<Game.Link>:
  chosen(P.tiles(l), M.grid(P.tiles(l), P.tiles(l)))

def simple(+l: Game.Layout) -> Game.Layout:
  Game.Layout{P.header(P.X{}, l), P.header(P.Y{}, l), rewire(P.tiles(l), needed(l))}

def strip_rewire(ts: +List<Game.Tile>, +ks: +List<Game.Link>) -> {strip(rewire(ts, ks)) == strip(ts) : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, ls}, +t}:
      Equal.cong(+List<Game.Tile>, +List<Game.Tile>, z => Msch.bare(b, x, y, r) <> z, strip(rewire(t, ks)), strip(t), strip_rewire(t, ks))

def named(ks: +List<Game.Link>, +x: Nat, +y: Nat) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{Game.Link{i, j}, t}:
      Bool.or(Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y)), named(t, x, y))

def many(ks: +List<Game.Link>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, t}:
      1n+many(t)

def size(hs: +List<M.Hub>) -> Nat:
  List.length(&2, M.Hub, hs)

def Distinct(ks: +List<Game.Link>) -> Data:
  match ks:
    case Nil{}:
      Unit
    case Con{Game.Link{+x, +y}, +t}:
      M.Both({named(t, x, y) == False{} : Bool}, Distinct(t))

# All of ks are linked in hs.
def Held(ks: +List<Game.Link>, +hs: +List<M.Hub>) -> Data:
  match ks:
    case Nil{}:
      Unit
    case Con{Game.Link{x, y}, t}:
      M.Both(Yes(M.linked_at(hs, x, y)), Held(t, hs))

# None of ks is.
def Free(ks: +List<Game.Link>, +hs: +List<M.Hub>) -> Data:
  match ks:
    case Nil{}:
      Unit
    case Con{Game.Link{x, y}, t}:
      M.Both({M.linked_at(hs, x, y) == False{} : Bool}, Free(t, hs))

# A node at nx, ny can link each of ks, by its corner.
def Plan(ks: +List<Game.Link>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat) -> Data:
  match ks:
    case Nil{}:
      Unit
    case Con{Game.Link{+x, +y}, t}:
      M.Both(M.Both(Yes(M.in_range(nx, ny, x, y)), Sigma<&2, &2, Game.Rot, r => Finds(ts, 0n, Game.Smelter{}, x, y, r)>), Plan(t, ts, nx, ny))

def Near(hs: +List<M.Hub>, +nx: Nat, +ny: Nat) -> Data:
  match hs:
    case Nil{}:
      Unit
    case Con{M.Hub{k, x, y}, t}:
      M.Both(Yes(M.in_range(nx, ny, x, y)), Near(t, nx, ny))

def eq_sym(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      eq_sym(p, q)

def pair_sym(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Bool.and(Nat.is_eq(a, c), Nat.is_eq(b, d)) == Bool.and(Nat.is_eq(c, a), Nat.is_eq(d, b)) : Bool}:
  and_eq(Nat.is_eq(a, c), Nat.is_eq(c, a), Nat.is_eq(b, d), Nat.is_eq(d, b), eq_sym(a, c), eq_sym(b, d))

# Linking distinct free corners links exactly those.

def free_more(ks: +List<Game.Link>, +i: Nat, +x: Nat, +y: Nat, +hs: +List<M.Hub>, +no: {named(ks, x, y) == False{} : Bool}, ok: Free(ks, hs)) ->
    Free(ks, M.Hub{i, x, y} <> hs):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{+a, +b}, +t}:
      (one, more) = ok
      +here = Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y))
      (or_none(Bool.and(Nat.is_eq(x, a), Nat.is_eq(y, b)), M.linked_at(hs, a, b),
          Equal.trans(Bool, Bool.and(Nat.is_eq(x, a), Nat.is_eq(y, b)), here, False{}, pair_sym(x, y, a, b), or_none_l(here, named(t, x, y), no)), one),
        free_more(t, i, x, y, hs, or_none_r(here, named(t, x, y), no), more))

def joins(+i: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, a: Yes(M.in_range(nx, ny, x, y)), b: Yes(Nat.is_lt(size(hs), 10n)),
  c: {M.linked_at(hs, x, y) == False{} : Bool}) ->
    {M.join(Some{M.Spot{i, Game.Smelter{}, 1n+x, 1n+y, r}}, nx, ny, hs) == M.Hub{i, x, y} <> hs : +List<M.Hub>}:
  %Equal.sym(Bool, Bool.and(M.in_range(nx, ny, x, y), Bool.and(Nat.is_lt(size(hs), 10n), Bool.not(M.linked_at(hs, x, y)))), True{},
    P.and_i(M.in_range(nx, ny, x, y), Bool.and(Nat.is_lt(size(hs), 10n), Bool.not(M.linked_at(hs, x, y))), a,
      P.and_i(Nat.is_lt(size(hs), 10n), Bool.not(M.linked_at(hs, x, y)), b, flag(M.linked_at(hs, x, y), c)))) :
    {M.join.if(_, M.Hub{i, x, y}, hs) == M.Hub{i, x, y} <> hs : +List<M.Hub>}
  {==}

def new_link(+ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +x: Nat, +y: Nat, +hs: +List<M.Hub>, +i: Nat, +r: Game.Rot,
  a: Yes(M.in_range(nx, ny, x, y)), at: {M.find(ts, 0n, 1n+x, 1n+y) == Some{M.Spot{i, Game.Smelter{}, 1n+x, 1n+y, r}} : Maybe<&2, M.Spot>},
  b: Yes(Nat.is_lt(size(hs), 10n)), +c: {M.linked_at(hs, x, y) == False{} : Bool}) ->
    {linked(hs, ts, nx, ny, x, y) == M.Hub{i, x, y} <> hs : +List<M.Hub>}:
  %Equal.sym(Bool, M.linked_at(hs, x, y), False{}, c) : {M.link.if(_, ts, nx, ny, x, y, hs) == M.Hub{i, x, y} <> hs : +List<M.Hub>}
  %Equal.sym(Maybe<&2, M.Spot>, M.find(ts, 0n, 1n+x, 1n+y), Some{M.Spot{i, Game.Smelter{}, 1n+x, 1n+y, r}}, at) :
    {M.join(_, nx, ny, hs) == M.Hub{i, x, y} <> hs : +List<M.Hub>}
  joins(i, x, y, r, nx, ny, hs, a, b, c)

def turn_or(a: Bool, b: Bool, -c: Bool) -> {Bool.or(Bool.or(a, b), c) == Bool.or(b, Bool.or(a, c)) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def Linked(+out: +List<M.Hub>, +hs: +List<M.Hub>, +ks: +List<Game.Link>, +x: Nat, +y: Nat) -> Data:
  M.Both({M.linked_at(out, x, y) == Bool.or(M.linked_at(hs, x, y), named(ks, x, y)) : Bool}, {size(out) == Nat.add(many(ks), size(hs)) : Nat})

def or_false(a: Bool) -> {a == Bool.or(a, False{}) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def linked_step(+out: +List<M.Hub>, +hs: +List<M.Hub>, +t: +List<Game.Link>, +i: Nat, +a: Nat, +b: Nat, +x: Nat, +y: Nat,
  ok: Linked(out, M.Hub{i, a, b} <> hs, t, x, y)) -> Linked(out, hs, Game.Link{a, b} <> t, x, y):
  (one, two) = ok
  (Equal.trans(Bool, M.linked_at(out, x, y), Bool.or(Bool.or(Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)), M.linked_at(hs, x, y)), named(t, x, y)),
      Bool.or(M.linked_at(hs, x, y), Bool.or(Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)), named(t, x, y))), one,
      turn_or(Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)), M.linked_at(hs, x, y), named(t, x, y))),
    Equal.trans(Nat, size(out), Nat.add(many(t), 1n+size(hs)), 1n+Nat.add(many(t), size(hs)), two, A.add_succ(many(t), size(hs))))

def room_now(+n: Nat, +m: Nat, e: Yes(Nat.is_lt(1n+Nat.add(n, m), 10n))) -> Yes(Nat.is_lt(m, 10n)):
  A.le_lt_trans(m, 1n+Nat.add(n, m), 10n, A.le_trans(m, Nat.add(n, m), 1n+Nat.add(n, m), A.le_add_l(n, m), A.le_succ(Nat.add(n, m))), e)

def link_fresh(ks: +List<Game.Link>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +x: Nat, +y: Nat, +plan: Plan(ks, ts, nx, ny),
  +apart: Distinct(ks), +free: Free(ks, hs), +room: Yes(Nat.is_lt(Nat.add(many(ks), size(hs)), 10n))) ->
    Linked(M.link_all(ks, ts, nx, ny, hs), hs, ks, x, y):
  match ks:
    case Nil{}:
      (or_false(M.linked_at(hs, x, y)), {==})
    case Con{Game.Link{+a, +b}, +t}:
      (one, +plans) = plan
      (near, corner) = one
      (+r, found) = corner
      (+i, at) = found
      (+new, +aparts) = apart
      (+free1, +frees) = free
      +vs = {M.Hub{i, a, b} <> hs : +List<M.Hub>}
      linked_step(M.link_all(t, ts, nx, ny, linked(hs, ts, nx, ny, a, b)), hs, t, i, a, b, x, y,
        (%Equal.sym(+List<M.Hub>, linked(hs, ts, nx, ny, a, b), vs, new_link(ts, nx, ny, a, b, hs, i, r, near, at, room_now(many(t), size(hs), room), free1)) :
            Linked(M.link_all(t, ts, nx, ny, _), vs, t, x, y);
          link_fresh(t, ts, nx, ny, vs, x, y, plans, aparts, free_more(t, i, a, b, hs, new, frees),
            (%Equal.sym(Nat, Nat.add(many(t), 1n+size(hs)), 1n+Nat.add(many(t), size(hs)), A.add_succ(many(t), size(hs))) : Yes(Nat.is_lt(_, 10n));
              room))))

# There are at most as many as the node has already.

def drop_if(c: Bool, -h: M.Hub, +t: +List<M.Hub>, +u: +List<M.Hub>, -more: Bool, e: Yes(Bool.or(c, more)), next: Yes(more) -> {1n+size(u) == size(t) : Nat}) ->
    {1n+size(M.unlink.if(c, h, t, u)) == 1n+size(t) : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      A.succ_cong(1n+size(u), size(t), next(e))

def drop_size(hs: +List<M.Hub>, +x: Nat, +y: Nat, e: Yes(M.linked_at(hs, x, y))) -> {1n+size(M.unlink(hs, x, y)) == size(hs) : Nat}:
  match hs:
    case Nil{}:
      Empty.absurd({1n+size(Nil{}) == 0n : Nat}, A.false_true(e))
    case Con{M.Hub{+k, +i, +j}, +t}:
      drop_if(Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y)), M.Hub{k, i, j}, t, M.unlink(t, x, y), M.linked_at(t, x, y), e, f => drop_size(t, x, y, f))

def other_if(c: Bool, +k: Nat, +i: Nat, +j: Nat, +t: +List<M.Hub>, +u: +List<M.Hub>, +a: Nat, +b: Nat, +x: Nat, +y: Nat,
  +at: {Bool.and(Nat.is_eq(i, a), Nat.is_eq(j, b)) == c : Bool}, +no: {Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)) == False{} : Bool},
  e: {M.linked_at(u, x, y) == M.linked_at(t, x, y) : Bool}) ->
    {M.linked_at(M.unlink.if(c, M.Hub{k, i, j}, t, u), x, y) == M.linked_at(M.Hub{k, i, j} <> t, x, y) : Bool}:
  match c:
    case True{}:
      Equal.sym(Bool, Bool.or(Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y)), M.linked_at(t, x, y)), M.linked_at(t, x, y),
        (%Equal.sym(Nat, i, a, A.eq_of_is_eq(i, a, P.and_l(Nat.is_eq(i, a), Nat.is_eq(j, b), at))) :
            {Bool.or(Bool.and(Nat.is_eq(_, x), Nat.is_eq(j, y)), M.linked_at(t, x, y)) == M.linked_at(t, x, y) : Bool};
          %Equal.sym(Nat, j, b, A.eq_of_is_eq(j, b, P.and_r(Nat.is_eq(i, a), Nat.is_eq(j, b), at))) :
            {Bool.or(Bool.and(Nat.is_eq(a, x), Nat.is_eq(_, y)), M.linked_at(t, x, y)) == M.linked_at(t, x, y) : Bool}
          %Equal.sym(Bool, Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)), False{}, no) :
            {Bool.or(_, M.linked_at(t, x, y)) == M.linked_at(t, x, y) : Bool}
          {==}))
    case False{}:
      Equal.cong(Bool, Bool, z => Bool.or(Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y)), z), M.linked_at(u, x, y), M.linked_at(t, x, y), e)

def linked_other(hs: +List<M.Hub>, +a: Nat, +b: Nat, +x: Nat, +y: Nat, +no: {Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)) == False{} : Bool}) ->
    {M.linked_at(M.unlink(hs, a, b), x, y) == M.linked_at(hs, x, y) : Bool}:
  match hs:
    case Nil{}:
      {==}
    case Con{M.Hub{+k, +i, +j}, +t}:
      other_if(Bool.and(Nat.is_eq(i, a), Nat.is_eq(j, b)), k, i, j, t, M.unlink(t, a, b), a, b, x, y, {==}, no, linked_other(t, a, b, x, y, no))

def held_less(ks: +List<Game.Link>, +hs: +List<M.Hub>, +a: Nat, +b: Nat, +no: {named(ks, a, b) == False{} : Bool}, ok: Held(ks, hs)) ->
    Held(ks, M.unlink(hs, a, b)):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{+x, +y}, +t}:
      (one, more) = ok
      +here = Bool.and(Nat.is_eq(x, a), Nat.is_eq(y, b))
      (Equal.trans(Bool, M.linked_at(M.unlink(hs, a, b), x, y), M.linked_at(hs, x, y), True{}, linked_other(hs, a, b, x, y,
          Equal.trans(Bool, Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)), here, False{}, pair_sym(a, b, x, y), or_none_l(here, named(t, a, b), no))), one),
        held_less(t, hs, a, b, or_none_r(here, named(t, a, b), no), more))

def no_more(ks: +List<Game.Link>, +hs: +List<M.Hub>, +apart: Distinct(ks), +ok: Held(ks, hs)) -> Yes(Nat.is_le(many(ks), size(hs))):
  match ks:
    case Nil{}:
      A.zero_le(size(hs))
    case Con{Game.Link{+a, +b}, +t}:
      (+new, +aparts) = apart
      (+one, +more) = ok
      %drop_size(hs, a, b, one) : Yes(Nat.is_le(1n+many(t), _))
      no_more(t, M.unlink(hs, a, b), aparts, held_less(t, hs, a, b, new, more))

# What `chosen` picks
# -------------------

def same_bool(a: Bool, b: Bool, f: Yes(a) -> Yes(b), g: Yes(b) -> Yes(a)) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(f({==})))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(g({==})))
    case False{} False{}:
      {==}

def or_true_r(a: Bool, -b: Bool, e: Yes(b)) -> Yes(Bool.or(a, b)):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def either(a: Bool, -b: Bool, -Q: Type, e: Yes(Bool.or(a, b)), f: Yes(a) -> Q, g: Yes(b) -> Q) -> Q:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(e)

def same_spot(+a: Nat, +b: Nat) -> Yes(Bool.and(Nat.is_eq(a, a), Nat.is_eq(b, b))):
  P.and_i(Nat.is_eq(a, a), Nat.is_eq(b, b), A.is_eq_refl(a), A.is_eq_refl(b))

# A corner named in the choice is wanted.
def named_keep(c: Bool, +p: M.Power, +a: Nat, +b: Nat, +rest: +List<Game.Link>, +x: Nat, +y: Nat, w: {want(p, a, b) == c : Bool},
  e: Yes(named(P.keep_link(c, Game.Link{a, b}, rest), x, y)), next: Yes(named(rest, x, y)) -> Yes(want(p, x, y))) -> Yes(want(p, x, y)):
  match c:
    case False{}:
      next(e)
    case True{}:
      either(Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)), named(rest, x, y), Yes(want(p, x, y)), e,
        +h => (%A.eq_of_is_eq(a, x, P.and_l(Nat.is_eq(a, x), Nat.is_eq(b, y), h)) : Yes(want(p, _, y));
          %A.eq_of_is_eq(b, y, P.and_r(Nat.is_eq(a, x), Nat.is_eq(b, y), h)) : Yes(want(p, a, _));
          w), next)

def named_wanted(ts: +List<Game.Tile>, +p: M.Power, +x: Nat, +y: Nat, e: Yes(named(chosen(ts, p), x, y))) -> Yes(want(p, x, y)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(want(p, x, y)), A.false_true(e))
    case Con{Game.Tile{b, +i, +j, r, ls}, +t}:
      match b:
        case Game.Smelter{}:
          named_keep(want(p, i, j), p, i, j, chosen(t, p), x, y, {==}, e, h => named_wanted(t, p, x, y, h))
        case Game.Node{}:
          named_wanted(t, p, x, y, e)
        case Game.Conveyor{}:
          named_wanted(t, p, x, y, e)
        case Game.Titanium{}:
          named_wanted(t, p, x, y, e)

# Every smelter wanted is named.
def named_more(c: Bool, k: Game.Link, -rest: +List<Game.Link>, x: Nat, y: Nat, e: Yes(named(rest, x, y))) ->
    Yes(named(P.keep_link(c, k, rest), x, y)):
  match c k:
    case False{} k:
      e
    case True{} Game.Link{a, b}:
      or_true_r(Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)), named(rest, x, y), e)

def named_head(+c: Bool, +x: Nat, +y: Nat, +rest: +List<Game.Link>, w: Yes(c)) -> Yes(named(P.keep_link(c, Game.Link{x, y}, rest), x, y)):
  %Equal.sym(Bool, c, True{}, w) : Yes(named(P.keep_link(_, Game.Link{x, y}, rest), x, y))
  Msch.or_l(Bool.and(Nat.is_eq(x, x), Nat.is_eq(y, y)), named(rest, x, y), same_spot(x, y))

def named_tail(u: Game.Tile, +t: +List<Game.Tile>, +p: M.Power, +x: Nat, +y: Nat, e: Yes(named(chosen(t, p), x, y))) ->
    Yes(named(chosen(u <> t, p), x, y)):
  match u:
    case Game.Tile{b, +i, +j, r, ls}:
      match b:
        case Game.Smelter{}:
          named_more(want(p, i, j), Game.Link{i, j}, chosen(t, p), x, y, e)
        case Game.Node{}:
          e
        case Game.Conveyor{}:
          e
        case Game.Titanium{}:
          e

def wanted_named(ts: +List<Game.Tile>, +p: M.Power, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>,
  m: P.Has(Game.Tile{Game.Smelter{}, x, y, r, ls}, ts), +w: Yes(want(p, x, y))) -> Yes(named(chosen(ts, p), x, y)):
  match ts:
    case Nil{}:
      match m:
    case Con{+u, +t}:
      match m:
        case Inl{same}:
          %same : Yes(named(chosen(_ <> t, p), x, y))
          named_head(want(p, x, y), x, y, chosen(t, p), w)
        case Inr{there}:
          named_tail(u, t, p, x, y, wanted_named(t, p, x, y, r, ls, there, w))

# No two are the same.
def clash(+a: Nat, +b: Nat, +r: Game.Rot, +ls: +List<Game.Link>, +i: Nat, +j: Nat, +o: Game.Rot, +ks: +List<Game.Link>,
  e: Yes(Bool.not(P.overlap(Game.Tile{Game.Smelter{}, a, b, r, ls}, Game.Tile{Game.Smelter{}, i, j, o, ks}))),
  +h: Yes(Bool.and(Nat.is_eq(i, a), Nat.is_eq(j, b)))) -> Empty:
  P.not_yes(P.overlap(Game.Tile{Game.Smelter{}, a, b, r, ls}, Game.Tile{Game.Smelter{}, i, j, o, ks}), e,
    P.shared_overlap(Game.Tile{Game.Smelter{}, a, b, r, ls}, Game.Tile{Game.Smelter{}, i, j, o, ks}, i, j,
      (%Equal.sym(Nat, i, a, A.eq_of_is_eq(i, a, P.and_l(Nat.is_eq(i, a), Nat.is_eq(j, b), h))) :
          Yes(P.cell(Game.Tile{Game.Smelter{}, a, b, r, ls}, _, j));
        %Equal.sym(Nat, j, b, A.eq_of_is_eq(j, b, P.and_r(Nat.is_eq(i, a), Nat.is_eq(j, b), h))) :
          Yes(P.cell(Game.Tile{Game.Smelter{}, a, b, r, ls}, a, _))
        cell_own(Game.Smelter{}, a, b, r, ls)),
      cell_own(Game.Smelter{}, i, j, o, ks)))

def apart_keep(c: Bool, +i: Nat, +j: Nat, +rest: +List<Game.Link>, +x: Nat, +y: Nat, e: Yes(named(P.keep_link(c, Game.Link{i, j}, rest), x, y)),
  here: Yes(Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y))) -> Empty, next: Yes(named(rest, x, y)) -> Empty) -> Empty:
  match c:
    case False{}:
      next(e)
    case True{}:
      either(Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y)), named(rest, x, y), Empty, e, here, next)

def apart_block(b: Game.Block, +i: Nat, +j: Nat, +o: Game.Rot, +ks: +List<Game.Link>, +t: +List<Game.Tile>, +p: M.Power, +x: Nat, +y: Nat,
  +r: Game.Rot, +ls: +List<Game.Link>, off: Yes(Bool.not(P.overlap(Game.Tile{Game.Smelter{}, x, y, r, ls}, Game.Tile{b, i, j, o, ks}))),
  e: Yes(named(chosen(Game.Tile{b, i, j, o, ks} <> t, p), x, y)), next: Yes(named(chosen(t, p), x, y)) -> Empty) -> Empty:
  match b:
    case Game.Smelter{}:
      apart_keep(want(p, i, j), i, j, chosen(t, p), x, y, e, h => clash(x, y, r, ls, i, j, o, ks, off, h), next)
    case Game.Node{}:
      next(e)
    case Game.Conveyor{}:
      next(e)
    case Game.Titanium{}:
      next(e)

def apart_named(ts: +List<Game.Tile>, +p: M.Power, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>,
  +ok: Yes(P.apart(ts, Game.Tile{Game.Smelter{}, x, y, r, ls})), e: Yes(named(chosen(ts, p), x, y))) -> Empty:
  match ts:
    case Nil{}:
      A.false_true(e)
    case Con{Game.Tile{+b, +i, +j, +o, +ks}, +t}:
      +s = {Game.Tile{Game.Smelter{}, x, y, r, ls} : Game.Tile}
      +more = P.and_r(Bool.not(P.overlap(s, Game.Tile{b, i, j, o, ks})), P.apart(t, s), ok)
      apart_block(b, i, j, o, ks, t, p, x, y, r, ls, P.and_l(Bool.not(P.overlap(s, Game.Tile{b, i, j, o, ks})), P.apart(t, s), ok), e,
        h => apart_named(t, p, x, y, r, ls, more, h))

def distinct_keep(c: Bool, +x: Nat, +y: Nat, +rest: +List<Game.Link>, new: {named(rest, x, y) == False{} : Bool}, ok: Distinct(rest)) ->
    Distinct(P.keep_link(c, Game.Link{x, y}, rest)):
  match c:
    case False{}:
      ok
    case True{}:
      (new, ok)

def chosen_distinct(ts: +List<Game.Tile>, +p: M.Power, +sep: Yes(P.separate(ts))) -> Distinct(chosen(ts, p)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{b, +x, +y, +r, +ls}, +t}:
      match b:
        case Game.Smelter{}:
          +u = {Game.Tile{Game.Smelter{}, x, y, r, ls} : Game.Tile}
          distinct_keep(want(p, x, y), x, y, chosen(t, p), P.refute(named(chosen(t, p), x, y),
              e => apart_named(t, p, x, y, r, ls, P.and_l(P.apart(t, u), P.separate(t), sep), e)),
            chosen_distinct(t, p, P.and_r(P.apart(t, u), P.separate(t), sep)))
        case Game.Node{}:
          chosen_distinct(t, p, P.and_r(P.apart(t, Game.Tile{Game.Node{}, x, y, r, ls}), P.separate(t), sep))
        case Game.Conveyor{}:
          chosen_distinct(t, p, P.and_r(P.apart(t, Game.Tile{Game.Conveyor{}, x, y, r, ls}), P.separate(t), sep))
        case Game.Titanium{}:
          chosen_distinct(t, p, P.and_r(P.apart(t, Game.Tile{Game.Titanium{}, x, y, r, ls}), P.separate(t), sep))

# All are linked already, so they are in range.
def wanted_linked(+nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +x: Nat, +y: Nat, e: Yes(want(M.On{nx, ny, hs}, x, y))) -> Yes(M.linked_at(hs, x, y)):
  P.and_r(Bool.not(Maybe.is_some(&2, Game.Rot, M.touch(x, y, nx, ny))), M.linked_at(hs, x, y), e)

def held_keep(c: Bool, +x: Nat, +y: Nat, +rest: +List<Game.Link>, +hs: +List<M.Hub>, one: Yes(c) -> Yes(M.linked_at(hs, x, y)), ok: Held(rest, hs)) ->
    Held(P.keep_link(c, Game.Link{x, y}, rest), hs):
  match c:
    case False{}:
      ok
    case True{}:
      (one({==}), ok)

def chosen_held(ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>) -> Held(chosen(ts, M.On{nx, ny, hs}), hs):
  match ts:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{b, +x, +y, r, ls}, +t}:
      match b:
        case Game.Smelter{}:
          held_keep(want(M.On{nx, ny, hs}, x, y), x, y, chosen(t, M.On{nx, ny, hs}), hs, e => wanted_linked(nx, ny, hs, x, y, e), chosen_held(t, nx, ny, hs))
        case Game.Node{}:
          chosen_held(t, nx, ny, hs)
        case Game.Conveyor{}:
          chosen_held(t, nx, ny, hs)
        case Game.Titanium{}:
          chosen_held(t, nx, ny, hs)

def near_at(hs: +List<M.Hub>, +nx: Nat, +ny: Nat, +x: Nat, +y: Nat, ok: Near(hs, nx, ny), e: Yes(M.linked_at(hs, x, y))) -> Yes(M.in_range(nx, ny, x, y)):
  match hs:
    case Nil{}:
      Empty.absurd(Yes(M.in_range(nx, ny, x, y)), A.false_true(e))
    case Con{M.Hub{k, +i, +j}, +t}:
      (+one, more) = ok
      either(Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y)), M.linked_at(t, x, y), Yes(M.in_range(nx, ny, x, y)), e,
        +h => (%A.eq_of_is_eq(i, x, P.and_l(Nat.is_eq(i, x), Nat.is_eq(j, y), h)) : Yes(M.in_range(nx, ny, _, y));
          %A.eq_of_is_eq(j, y, P.and_r(Nat.is_eq(i, x), Nat.is_eq(j, y), h)) : Yes(M.in_range(nx, ny, i, _));
          one), f => near_at(t, nx, ny, x, y, more, f))

def plan_keep(c: Bool, +x: Nat, +y: Nat, +rest: +List<Game.Link>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +r: Game.Rot,
  one: Yes(c) -> Yes(M.in_range(nx, ny, x, y)), at: Finds(ts, 0n, Game.Smelter{}, x, y, r), ok: Plan(rest, ts, nx, ny)) ->
    Plan(P.keep_link(c, Game.Link{x, y}, rest), ts, nx, ny):
  match c:
    case False{}:
      ok
    case True{}:
      ((one({==}), (r, at)), ok)

def some_tile(ts: +List<Game.Tile>) -> Data:
  match ts:
    case Nil{}:
      Empty
    case Con{t, more}:
      Unit

def no_tile(-u: Game.Tile, -rest: +List<Game.Tile>, e: {Nil{} == u <> rest : +List<Game.Tile>}) -> Empty:
  %Equal.sym(+List<Game.Tile>, Nil{}, u <> rest, e) : some_tile(_)
  Unit{}

# What follows the first n tiles.
def drop(n: Nat, ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match n ts:
    case 0n ts:
      ts
    case 1n+m Nil{}:
      Nil{}
    case 1n+m Con{t, more}:
      drop(m, more)

def drop_has(n: Nat, ts: +List<Game.Tile>, +u: Game.Tile, +rest: +List<Game.Tile>, e: {drop(n, ts) == u <> rest : +List<Game.Tile>}) -> P.Has(u, ts):
  match n ts:
    case 0n ts:
      %Equal.sym(+List<Game.Tile>, ts, u <> rest, e) : P.Has(u, _)
      Inl{{==}}
    case 1n+m Nil{}:
      Empty.absurd(P.Has(u, Nil{}), no_tile(u, rest, e))
    case 1n+m Con{t, more}:
      Inr{drop_has(m, more, u, rest, e)}

def drop_next(n: Nat, ts: +List<Game.Tile>, +u: Game.Tile, +rest: +List<Game.Tile>, e: {drop(n, ts) == u <> rest : +List<Game.Tile>}) ->
    {drop(1n+n, ts) == rest : +List<Game.Tile>}:
  match n ts:
    case 0n ts:
      %Equal.sym(+List<Game.Tile>, ts, u <> rest, e) : {drop(1n, _) == rest : +List<Game.Tile>}
      {==}
    case 1n+m Nil{}:
      Empty.absurd({Nil{} == rest : +List<Game.Tile>}, no_tile(u, rest, e))
    case 1n+m Con{t, more}:
      drop_next(m, more, u, rest, e)

def chosen_plan(us: +List<Game.Tile>, +n: Nat, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +sep: Yes(P.separate(ts)),
  +near: Near(hs, nx, ny), +at: {drop(n, ts) == us : +List<Game.Tile>}) -> Plan(chosen(us, M.On{nx, ny, hs}), ts, nx, ny):
  match us:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{b, +x, +y, +r, +ls}, +t}:
      match b:
        case Game.Smelter{}:
          +u = {Game.Tile{Game.Smelter{}, x, y, r, ls} : Game.Tile}
          plan_keep(want(M.On{nx, ny, hs}, x, y), x, y, chosen(t, M.On{nx, ny, hs}), ts, nx, ny, r,
            e => near_at(hs, nx, ny, x, y, near, wanted_linked(nx, ny, hs, x, y, e)),
            find_own(ts, 0n, Game.Smelter{}, x, y, r, ls, sep, drop_has(n, ts, u, t, at)),
            chosen_plan(t, 1n+n, ts, nx, ny, hs, sep, near, drop_next(n, ts, u, t, at)))
        case Game.Node{}:
          chosen_plan(t, 1n+n, ts, nx, ny, hs, sep, near, drop_next(n, ts, Game.Tile{Game.Node{}, x, y, r, ls}, t, at))
        case Game.Conveyor{}:
          chosen_plan(t, 1n+n, ts, nx, ny, hs, sep, near, drop_next(n, ts, Game.Tile{Game.Conveyor{}, x, y, r, ls}, t, at))
        case Game.Titanium{}:
          chosen_plan(t, 1n+n, ts, nx, ny, hs, sep, near, drop_next(n, ts, Game.Tile{Game.Titanium{}, x, y, r, ls}, t, at))

def free_none(ks: +List<Game.Link>) -> Free(ks, Nil{}):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{x, y}, t}:
      ({==}, free_none(t))

# Every hub is in range
# ---------------------

def near_drop(c: Bool, +h: M.Hub, +t: +List<M.Hub>, +u: +List<M.Hub>, +nx: Nat, +ny: Nat, ok: Near(h <> t, nx, ny), next: Near(t, nx, ny) -> Near(u, nx, ny)) ->
    Near(M.unlink.if(c, h, t, u), nx, ny):
  match c h:
    case True{} M.Hub{k, x, y}:
      (one, more) = ok
      more
    case False{} M.Hub{k, x, y}:
      (one, more) = ok
      (one, next(more))

def near_unlink(hs: +List<M.Hub>, +nx: Nat, +ny: Nat, +x: Nat, +y: Nat, ok: Near(hs, nx, ny)) -> Near(M.unlink(hs, x, y), nx, ny):
  match hs:
    case Nil{}:
      Unit{}
    case Con{+h, +t}:
      near_drop(M.is_at(h, x, y), h, t, M.unlink(t, x, y), nx, ny, ok, m => near_unlink(t, nx, ny, x, y, m))

def near_add(c: Bool, -k: Nat, -x: Nat, -y: Nat, -hs: +List<M.Hub>, -nx: Nat, -ny: Nat, one: Yes(c) -> Yes(M.in_range(nx, ny, x, y)), ok: Near(hs, nx, ny)) ->
    Near(M.join.if(c, M.Hub{k, x, y}, hs), nx, ny):
  match c:
    case True{}:
      (one({==}), ok)
    case False{}:
      ok

def near_join(o: Maybe<&2, M.Spot>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, ok: Near(hs, nx, ny)) -> Near(M.join(o, nx, ny, hs), nx, ny):
  match o:
    case None{}:
      ok
    case Some{M.Spot{k, b, x, y, r}}:
      match b:
        case Game.Smelter{}:
          match x y:
            case 0n 0n:
              ok
            case 0n 1n+j:
              ok
            case 1n+i 0n:
              ok
            case 1n++i 1n++j:
              +more = Bool.and(Nat.is_lt(size(hs), 10n), Bool.not(M.linked_at(hs, i, j)))
              near_add(Bool.and(M.in_range(nx, ny, i, j), more), k, i, j, hs, nx, ny, e => P.and_l(M.in_range(nx, ny, i, j), more, e), ok)
        case Game.Node{}:
          ok
        case Game.Conveyor{}:
          ok
        case Game.Titanium{}:
          ok

def near_link(c: Bool, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +i: Nat, +j: Nat, +hs: +List<M.Hub>, ok: Near(hs, nx, ny)) ->
    Near(M.link.if(c, ts, nx, ny, i, j, hs), nx, ny):
  match c:
    case True{}:
      near_unlink(hs, nx, ny, i, j, ok)
    case False{}:
      near_join(M.find(ts, 0n, 1n+i, 1n+j), nx, ny, hs, ok)

def near_all(ks: +List<Game.Link>, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, ok: Near(hs, nx, ny)) ->
    Near(M.link_all(ks, ts, nx, ny, hs), nx, ny):
  match ks:
    case Nil{}:
      ok
    case Con{Game.Link{+i, +j}, t}:
      near_all(t, ts, nx, ny, linked(hs, ts, nx, ny, i, j), near_link(M.linked_at(hs, i, j), ts, nx, ny, i, j, hs, ok))

# The chosen links power the same smelters
# ----------------------------------------

def many_len(ks: +List<Game.Link>) -> {List.length(&2, Game.Link, ks) == many(ks) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{k, +t}:
      A.succ_cong(List.length(&2, Game.Link, t), many(t), many_len(t))

def few(+ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +sep: Yes(P.separate(ts)), room: Yes(Nat.is_lt(size(hs), 10n))) ->
    Yes(Nat.is_lt(many(chosen(ts, M.On{nx, ny, hs})), 10n)):
  +ks = chosen(ts, M.On{nx, ny, hs})
  A.le_lt_trans(many(ks), size(hs), 10n, no_more(ks, hs, chosen_distinct(ts, M.On{nx, ny, hs}, sep), chosen_held(ts, nx, ny, hs)), room)

def touch_or(a: Bool, b: Bool) -> {Bool.or(a, b) == Bool.or(a, Bool.and(Bool.not(a), b)) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# The hubs that the chosen links make, when hs is what the old ones made.
def relinks(+ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>) -> +List<M.Hub>:
  M.link_all(chosen(ts, M.On{nx, ny, hs}), ts, nx, ny, Nil{})

def fresh(+ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +sep: Yes(P.separate(ts)), +near: Near(hs, nx, ny),
  room: Yes(Nat.is_lt(size(hs), 10n)), +x: Nat, +y: Nat) -> Linked(relinks(ts, nx, ny, hs), Nil{}, chosen(ts, M.On{nx, ny, hs}), x, y):
  +p = {M.On{nx, ny, hs} : M.Power}
  +ks = chosen(ts, p)
  link_fresh(ks, ts, nx, ny, Nil{}, x, y, chosen_plan(ts, 0n, ts, nx, ny, hs, sep, near, {==}), chosen_distinct(ts, p, sep), free_none(ks),
    (%Equal.sym(Nat, Nat.add(many(ks), 0n), many(ks), A.add_zero(many(ks))) : Yes(Nat.is_lt(_, 10n));
      few(ts, nx, ny, hs, sep, room)))

def fresh_at(+ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +sep: Yes(P.separate(ts)), +near: Near(hs, nx, ny),
  room: Yes(Nat.is_lt(size(hs), 10n)), +x: Nat, +y: Nat) ->
    {M.linked_at(relinks(ts, nx, ny, hs), x, y) == named(chosen(ts, M.On{nx, ny, hs}), x, y) : Bool}:
  +gs = relinks(ts, nx, ny, hs)
  +ks = chosen(ts, M.On{nx, ny, hs})
  left({M.linked_at(gs, x, y) == named(ks, x, y) : Bool}, {size(gs) == Nat.add(many(ks), 0n) : Nat}, fresh(ts, nx, ny, hs, sep, near, room, x, y))

def fresh_size(+ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +sep: Yes(P.separate(ts)), +near: Near(hs, nx, ny),
  room: Yes(Nat.is_lt(size(hs), 10n))) -> {size(relinks(ts, nx, ny, hs)) == many(chosen(ts, M.On{nx, ny, hs})) : Nat}:
  +gs = relinks(ts, nx, ny, hs)
  +ks = chosen(ts, M.On{nx, ny, hs})
  Equal.trans(Nat, size(gs), Nat.add(many(ks), 0n), many(ks),
    right({M.linked_at(gs, 0n, 0n) == named(ks, 0n, 0n) : Bool}, {size(gs) == Nat.add(many(ks), 0n) : Nat}, fresh(ts, nx, ny, hs, sep, near, room, 0n, 0n)),
    A.add_zero(many(ks)))

def same_power(us: +List<Game.Tile>, +n: Nat, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>,
  +at: {drop(n, ts) == us : +List<Game.Tile>}, +sep: Yes(P.separate(ts)), +near: Near(hs, nx, ny), +room: Yes(Nat.is_lt(size(hs), 10n))) ->
    Agree(us, M.On{nx, ny, hs}, M.On{nx, ny, relinks(ts, nx, ny, hs)}):
  match us:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{b, +x, +y, +r, +ls}, +t}:
      match b:
        case Game.Smelter{}:
          +u = {Game.Tile{Game.Smelter{}, x, y, r, ls} : Game.Tile}
          +p = {M.On{nx, ny, hs} : M.Power}
          +gs = relinks(ts, nx, ny, hs)
          +close = Maybe.is_some(&2, Game.Rot, M.touch(x, y, nx, ny))
          (%Equal.sym(Bool, M.linked_at(gs, x, y), want(p, x, y), Equal.trans(Bool, M.linked_at(gs, x, y), named(chosen(ts, p), x, y), want(p, x, y),
              fresh_at(ts, nx, ny, hs, sep, near, room, x, y), same_bool(named(chosen(ts, p), x, y), want(p, x, y), e => named_wanted(ts, p, x, y, e),
                e => wanted_named(ts, p, x, y, r, ls, drop_has(n, ts, u, t, at), e)))) :
              {Bool.or(close, M.linked_at(hs, x, y)) == Bool.or(close, _) : Bool};
            touch_or(close, M.linked_at(hs, x, y)),
          same_power(t, 1n+n, ts, nx, ny, hs, drop_next(n, ts, u, t, at), sep, near, room))
        case Game.Node{}:
          same_power(t, 1n+n, ts, nx, ny, hs, drop_next(n, ts, Game.Tile{Game.Node{}, x, y, r, ls}, t, at), sep, near, room)
        case Game.Conveyor{}:
          same_power(t, 1n+n, ts, nx, ny, hs, drop_next(n, ts, Game.Tile{Game.Conveyor{}, x, y, r, ls}, t, at), sep, near, room)
        case Game.Titanium{}:
          same_power(t, 1n+n, ts, nx, ny, hs, drop_next(n, ts, Game.Tile{Game.Titanium{}, x, y, r, ls}, t, at), sep, near, room)

def relit(+ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +sep: Yes(P.separate(ts)), +near: Near(hs, nx, ny),
  +room: Yes(Nat.is_lt(size(hs), 10n))) ->
    Agree(ts, M.On{nx, ny, hs},
      M.grid.at(M.link_all(chosen(ts, M.On{nx, ny, hs}), rewire(ts, chosen(ts, M.On{nx, ny, hs})), nx, ny, Nil{}), nx, ny)):
  +p = {M.On{nx, ny, hs} : M.Power}
  +ks = chosen(ts, p)
  +us = rewire(ts, ks)
  +gs = relinks(ts, nx, ny, hs)
  %Equal.sym(+List<M.Hub>, M.link_all(ks, us, nx, ny, Nil{}), gs, link_blind(ks, us, ts, nx, ny, Nil{}, strip_rewire(ts, ks))) :
    Agree(ts, p, M.grid.at(_, nx, ny))
  %Equal.sym(Bool, Nat.is_lt(size(gs), 10n), True{},
    (%Equal.sym(Nat, size(gs), many(ks), fresh_size(ts, nx, ny, hs, sep, near, room)) : Yes(Nat.is_lt(_, 10n));
      few(ts, nx, ny, hs, sep, room))) : Agree(ts, p, M.energise(gs, _, nx, ny))
  same_power(ts, 0n, ts, nx, ny, hs, {==}, sep, near, room)

def Lit(p: M.Power) -> Data:
  match p:
    case M.Off{}:
      Empty
    case M.On{x, y, hs}:
      Unit

def Rewired(rest: +List<Game.Tile>, +ts: +List<Game.Tile>, +p: M.Power) -> Data:
  Agree(ts, p, M.grid(rewire(rest, chosen(ts, p)), rewire(ts, chosen(ts, p))))

def relit_if(c: Bool, +ts: +List<Game.Tile>, +nx: Nat, +ny: Nat, +hs: +List<M.Hub>, +p: M.Power, +sep: Yes(P.separate(ts)), +near: Near(hs, nx, ny),
  +room: {Nat.is_lt(size(hs), 10n) == c : Bool}, at: {M.energise(hs, c, nx, ny) == p : M.Power}, lit: Lit(p)) ->
    Agree(ts, p, M.grid.at(M.link_all(chosen(ts, p), rewire(ts, chosen(ts, p)), nx, ny, Nil{}), nx, ny)):
  match c:
    case True{}:
      %at : Agree(ts, _, M.grid.at(M.link_all(chosen(ts, _), rewire(ts, chosen(ts, _)), nx, ny, Nil{}), nx, ny))
      relit(ts, nx, ny, hs, sep, near, room)
    case False{}:
      Empty.absurd(Agree(ts, p, M.grid.at(M.link_all(chosen(ts, p), rewire(ts, chosen(ts, p)), nx, ny, Nil{}), nx, ny)),
        (%Equal.sym(M.Power, M.Off{}, p, at) : Lit(_);
          lit))

def rewired(rest: +List<Game.Tile>, +ts: +List<Game.Tile>, +p: M.Power, +sep: Yes(P.separate(ts)), at: {M.grid(rest, ts) == p : M.Power}, lit: Lit(p)) ->
    Rewired(rest, ts, p):
  match rest:
    case Nil{}:
      Empty.absurd(Rewired(Nil{}, ts, p), (%Equal.sym(M.Power, M.Off{}, p, at) : Lit(_);
        lit))
    case Con{Game.Tile{b, +x, +y, r, +ls}, t}:
      match b:
        case Game.Node{}:
          +hs = M.link_all(ls, ts, x, y, Nil{})
          relit_if(Nat.is_lt(size(hs), 10n), ts, x, y, hs, p, sep, near_all(ls, ts, x, y, Nil{}, Unit{}), {==}, at, lit)
        case Game.Smelter{}:
          rewired(t, ts, p, sep, at, lit)
        case Game.Conveyor{}:
          rewired(t, ts, p, sep, at, lit)
        case Game.Titanium{}:
          rewired(t, ts, p, sep, at, lit)

def simple_lit(p: M.Power, +q: R.Request, +w: Nat, +h: Nat, +ts: +List<Game.Tile>, +n: Nat, +sep: Yes(P.separate(ts)),
  +at: {M.grid(ts, ts) == p : M.Power}, runs: Runs.runs(q, Game.Layout{w, h, ts}, n)) -> Runs.runs(q, simple(Game.Layout{w, h, ts}), n):
  match p:
    case M.Off{}:
      barren_runs(q, Game.Layout{w, h, ts}, simple(Game.Layout{w, h, ts}), n, unlit(q, Game.Layout{w, h, ts}, n, at), runs)
    case M.On{+x, +y, +hs}:
      relinked(q, Game.Layout{w, h, ts}, simple(Game.Layout{w, h, ts}), n, strip_rewire(ts, chosen(ts, M.grid(ts, ts))),
        rewired(ts, ts, M.grid(ts, ts), sep, {==}, (%Equal.sym(M.Power, M.grid(ts, ts), M.On{x, y, hs}, at) : Lit(_);
          Unit{})), runs)

def simple_if(ok: Bool, +q: R.Request, l: Game.Layout, +n: Nat, +e: {M.trial(l) == ok : Bool}, runs: Runs.runs(q, l, n)) -> Runs.runs(q, simple(l), n):
  match ok l:
    case False{} +l:
      barren_runs(q, l, simple(l), n, rejected(q, l, n, e), runs)
    case True{} Game.Layout{+w, +h, +ts}:
      simple_lit(M.grid(ts, ts), q, w, h, ts, n, trial_apart(Game.Layout{w, h, ts}, e), {==}, runs)

# A search needs only the layouts that `simple` leaves.
law simple_runs:
  for +q: R.Request
  for +l: Game.Layout
  for +n: Nat
  for runs: Runs.runs(q, l, n)
  Runs.runs(q, simple(l), n)

def simple_runs(q, l, n, runs):
  simple_if(M.trial(l), q, l, n, {==}, runs)

# What `simple` leaves alone
# --------------------------

def by_strip(-T: Data, -f: +List<Game.Tile> -> T, -us: +List<Game.Tile>, -ts: +List<Game.Tile>, e: {strip(us) == strip(ts) : +List<Game.Tile>},
  a: {f(strip(us)) == f(us) : T}, b: {f(strip(ts)) == f(ts) : T}) -> {f(us) == f(ts) : T}:
  Equal.trans(T, f(us), f(strip(us)), f(ts), Equal.sym(T, f(strip(us)), f(us), a),
    Equal.trans(T, f(strip(us)), f(strip(ts)), f(ts), Equal.cong(+List<Game.Tile>, T, f, strip(us), strip(ts), e), b))

def simple_strip(+l: Game.Layout) -> {strip(P.tiles(simple(l))) == strip(P.tiles(l)) : +List<Game.Tile>}:
  strip_rewire(P.tiles(l), needed(l))

def simple_span(+l: Game.Layout, +a: P.Axis) -> {P.span(P.tiles(simple(l)), a) == P.span(P.tiles(l), a) : Nat}:
  by_strip(Nat, z => P.span(z, a), P.tiles(simple(l)), P.tiles(l), simple_strip(l), span_strip(P.tiles(simple(l)), a), span_strip(P.tiles(l), a))

law simple_w:
  for +l: Game.Layout
  {P.w(simple(l)) == P.w(l) : Nat}

def simple_w(l):
  simple_span(l, P.X{})

law simple_h:
  for +l: Game.Layout
  {P.h(simple(l)) == P.h(l) : Nat}

def simple_h(l):
  simple_span(l, P.Y{})

law simple_items:
  for +l: Game.Layout
  {P.items(simple(l)) == P.items(l) : Nat}

def simple_items(l):
  by_strip(Nat, z => P.cost_sum(z), P.tiles(simple(l)), P.tiles(l), simple_strip(l), cost_strip(P.tiles(simple(l))), cost_strip(P.tiles(l)))

def valid_same(+w: Nat, +h: Nat, +us: +List<Game.Tile>, +ts: +List<Game.Tile>, +e: {strip(us) == strip(ts) : +List<Game.Tile>}) ->
    {P.valid(Game.Layout{w, h, us}) == P.valid(Game.Layout{w, h, ts}) : Bool}:
  +a = Bool.and(P.roof(us, P.X{}, w), Bool.and(P.roof(us, P.Y{}, h), P.separate(us)))
  +b = Bool.and(P.roof(ts, P.X{}, w), Bool.and(P.roof(ts, P.Y{}, h), P.separate(ts)))
  Equal.cong(Bool, Bool, z => Bool.and(Nat.is_le(1n, w), Bool.and(Nat.is_le(w, 128n), Bool.and(Nat.is_le(1n, h), Bool.and(Nat.is_le(h, 128n), z)))),
    Bool.and(P.filled(us), a), Bool.and(P.filled(ts), b),
    and_eq(P.filled(us), P.filled(ts), a, b, by_strip(Bool, z => P.filled(z), us, ts, e, filled_strip(us), filled_strip(ts)),
      and_eq(P.roof(us, P.X{}, w), P.roof(ts, P.X{}, w), Bool.and(P.roof(us, P.Y{}, h), P.separate(us)), Bool.and(P.roof(ts, P.Y{}, h), P.separate(ts)),
        by_strip(Bool, z => P.roof(z, P.X{}, w), us, ts, e, roof_strip(us, P.X{}, w), roof_strip(ts, P.X{}, w)),
        and_eq(P.roof(us, P.Y{}, h), P.roof(ts, P.Y{}, h), P.separate(us), P.separate(ts),
          by_strip(Bool, z => P.roof(z, P.Y{}, h), us, ts, e, roof_strip(us, P.Y{}, h), roof_strip(ts, P.Y{}, h)),
          by_strip(Bool, z => P.separate(z), us, ts, e, separate_strip(us), separate_strip(ts))))))

def tight_same(+w: Nat, +h: Nat, +us: +List<Game.Tile>, +ts: +List<Game.Tile>, +e: {strip(us) == strip(ts) : +List<Game.Tile>}) ->
    {Msch.tight(Game.Layout{w, h, us}) == Msch.tight(Game.Layout{w, h, ts}) : Bool}:
  +a = Bool.and(Nat.is_eq(P.low(us, P.X{}), 0n), Nat.is_eq(P.low(us, P.Y{}), 0n))
  +b = Bool.and(Nat.is_eq(P.low(ts, P.X{}), 0n), Nat.is_eq(P.low(ts, P.Y{}), 0n))
  and_eq(Nat.is_eq(w, P.span(us, P.X{})), Nat.is_eq(w, P.span(ts, P.X{})), Bool.and(Nat.is_eq(h, P.span(us, P.Y{})), a),
    Bool.and(Nat.is_eq(h, P.span(ts, P.Y{})), b),
    Equal.cong(Nat, Bool, z => Nat.is_eq(w, z), P.span(us, P.X{}), P.span(ts, P.X{}),
      by_strip(Nat, z => P.span(z, P.X{}), us, ts, e, span_strip(us, P.X{}), span_strip(ts, P.X{}))),
    and_eq(Nat.is_eq(h, P.span(us, P.Y{})), Nat.is_eq(h, P.span(ts, P.Y{})), a, b,
      Equal.cong(Nat, Bool, z => Nat.is_eq(h, z), P.span(us, P.Y{}), P.span(ts, P.Y{}),
        by_strip(Nat, z => P.span(z, P.Y{}), us, ts, e, span_strip(us, P.Y{}), span_strip(ts, P.Y{}))),
      and_eq(Nat.is_eq(P.low(us, P.X{}), 0n), Nat.is_eq(P.low(ts, P.X{}), 0n), Nat.is_eq(P.low(us, P.Y{}), 0n), Nat.is_eq(P.low(ts, P.Y{}), 0n),
        Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), P.low(us, P.X{}), P.low(ts, P.X{}),
          by_strip(Nat, z => P.low(z, P.X{}), us, ts, e, low_strip(us, P.X{}), low_strip(ts, P.X{}))),
        Equal.cong(Nat, Bool, z => Nat.is_eq(z, 0n), P.low(us, P.Y{}), P.low(ts, P.Y{}),
          by_strip(Nat, z => P.low(z, P.Y{}), us, ts, e, low_strip(us, P.Y{}), low_strip(ts, P.Y{}))))))

# Every chosen link names a smelter's own corner.
def hit_rewire(ts: +List<Game.Tile>, +ks: +List<Game.Link>, +i: Nat, +j: Nat) ->
    {Msch.hit(rewire(ts, ks), Game.Link{i, j}) == Msch.hit(ts, Game.Link{i, j}) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{+b, +x, +y, +r, ls}, +t}:
      Equal.cong(Bool, Bool, z => Bool.or(Bool.and(Msch.draws(b), P.cell(Msch.bare(b, x, y, r), i, j)), z), Msch.hit(rewire(t, ks), Game.Link{i, j}),
        Msch.hit(t, Game.Link{i, j}), hit_rewire(t, ks, i, j))

def hit_own(ts: +List<Game.Tile>, +x: Nat, +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>, m: P.Has(Game.Tile{Game.Smelter{}, x, y, r, ls}, ts)) ->
    Yes(Msch.hit(ts, Game.Link{x, y})):
  match ts:
    case Nil{}:
      match m:
    case Con{+u, +t}:
      match m:
        case Inl{same}:
          %same : Yes(Msch.hit(_ <> t, Game.Link{x, y}))
          Msch.or_l(P.cell(Msch.bare(Game.Smelter{}, x, y, r), x, y), Msch.hit(t, Game.Link{x, y}), cell_own(Game.Smelter{}, x, y, r, Nil{}))
        case Inr{there}:
          or_true_r(Msch.takes(u, Game.Link{x, y}), Msch.hit(t, Game.Link{x, y}), hit_own(t, x, y, r, ls, there))

def aimed_keep(c: Bool, +k: Game.Link, +rest: +List<Game.Link>, +vs: +List<Game.Tile>, a: Yes(Msch.hit(vs, k)), b: Yes(Msch.aimed(vs, rest))) ->
    Yes(Msch.aimed(vs, P.keep_link(c, k, rest))):
  match c:
    case False{}:
      b
    case True{}:
      P.and_i(Msch.hit(vs, k), Msch.aimed(vs, rest), a, b)

def chosen_aimed(us: +List<Game.Tile>, +n: Nat, +ts: +List<Game.Tile>, +p: M.Power, +v: Game.Tile, +ks: +List<Game.Link>,
  +at: {drop(n, ts) == us : +List<Game.Tile>}) -> Yes(Msch.aimed(v <> rewire(ts, ks), chosen(us, p))):
  match us:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +x, +y, +r, +ls}, +t}:
      match b:
        case Game.Smelter{}:
          +u = {Game.Tile{Game.Smelter{}, x, y, r, ls} : Game.Tile}
          aimed_keep(want(p, x, y), Game.Link{x, y}, chosen(t, p), v <> rewire(ts, ks),
            or_true_r(Msch.takes(v, Game.Link{x, y}), Msch.hit(rewire(ts, ks), Game.Link{x, y}),
              Equal.trans(Bool, Msch.hit(rewire(ts, ks), Game.Link{x, y}), Msch.hit(ts, Game.Link{x, y}), True{}, hit_rewire(ts, ks, x, y),
                hit_own(ts, x, y, r, ls, drop_has(n, ts, u, t, at)))),
            chosen_aimed(t, 1n+n, ts, p, v, ks, drop_next(n, ts, u, t, at)))
        case Game.Node{}:
          chosen_aimed(t, 1n+n, ts, p, v, ks, drop_next(n, ts, Game.Tile{Game.Node{}, x, y, r, ls}, t, at))
        case Game.Conveyor{}:
          chosen_aimed(t, 1n+n, ts, p, v, ks, drop_next(n, ts, Game.Tile{Game.Conveyor{}, x, y, r, ls}, t, at))
        case Game.Titanium{}:
          chosen_aimed(t, 1n+n, ts, p, v, ks, drop_next(n, ts, Game.Tile{Game.Titanium{}, x, y, r, ls}, t, at))

def rewire_neat(us: +List<Game.Tile>, +ts: +List<Game.Tile>, +p: M.Power) ->
    Yes(Msch.neat(rewire(ts, chosen(ts, p)), rewire(us, chosen(ts, p)))):
  match us:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, +x, +y, +r, ls}, +t}:
      match b:
        case Game.Node{}:
          +ks = chosen(ts, p)
          P.and_i(Msch.aimed(Msch.bare(Game.Node{}, x, y, r) <> rewire(ts, ks), ks), Msch.neat(rewire(ts, ks), rewire(t, ks)),
            chosen_aimed(ts, 0n, ts, p, Msch.bare(Game.Node{}, x, y, r), ks, {==}), rewire_neat(t, ts, p))
        case Game.Smelter{}:
          rewire_neat(t, ts, p)
        case Game.Conveyor{}:
          rewire_neat(t, ts, p)
        case Game.Titanium{}:
          rewire_neat(t, ts, p)

def rewire_wired(ts: +List<Game.Tile>, +ks: +List<Game.Link>, +few: Yes(Nat.is_le(many(ks), 9n))) -> Yes(Msch.all_wired(rewire(ts, ks))):
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, +t}:
      match b:
        case Game.Node{}:
          P.and_i(Y.fit(8n, List.length(&2, Game.Link, ks)), Msch.all_wired(rewire(t, ks)),
            (%Equal.sym(Nat, List.length(&2, Game.Link, ks), many(ks), many_len(ks)) : Yes(Y.fit(8n, _));
              Y.fits_le(8n, many(ks), 9n, few, {==})), rewire_wired(t, ks, few))
        case Game.Smelter{}:
          rewire_wired(t, ks, few)
        case Game.Conveyor{}:
          rewire_wired(t, ks, few)
        case Game.Titanium{}:
          rewire_wired(t, ks, few)

def Roomy(p: M.Power) -> Data:
  match p:
    case M.Off{}:
      Unit
    case M.On{x, y, hs}:
      Yes(Nat.is_lt(size(hs), 10n))

def roomy_if(c: Bool, +hs: +List<M.Hub>, +x: Nat, +y: Nat, e: {Nat.is_lt(size(hs), 10n) == c : Bool}) -> Roomy(M.energise(hs, c, x, y)):
  match c:
    case True{}:
      e
    case False{}:
      Unit{}

def grid_roomy(rest: +List<Game.Tile>, +ts: +List<Game.Tile>) -> Roomy(M.grid(rest, ts)):
  match rest:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{b, +x, +y, r, ls}, t}:
      match b:
        case Game.Node{}:
          +hs = M.link_all(ls, ts, x, y, Nil{})
          roomy_if(Nat.is_lt(size(hs), 10n), hs, x, y, {==})
        case Game.Smelter{}:
          grid_roomy(t, ts)
        case Game.Conveyor{}:
          grid_roomy(t, ts)
        case Game.Titanium{}:
          grid_roomy(t, ts)

def chosen_off(ts: +List<Game.Tile>) -> {many(chosen(ts, M.Off{})) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, r, ls}, t}:
      match b:
        case Game.Smelter{}:
          chosen_off(t)
        case Game.Node{}:
          chosen_off(t)
        case Game.Conveyor{}:
          chosen_off(t)
        case Game.Titanium{}:
          chosen_off(t)

def below_ten(n: Nat, e: Yes(Nat.is_lt(n, 10n))) -> Yes(Nat.is_le(n, 9n)):
  A.succ_le_of_lt(n, 10n, e)

def chosen_few(p: M.Power, +ts: +List<Game.Tile>, +sep: Yes(P.separate(ts)), ok: Roomy(p)) -> Yes(Nat.is_le(many(chosen(ts, p)), 9n)):
  match p:
    case M.Off{}:
      %Equal.sym(Nat, many(chosen(ts, M.Off{})), 0n, chosen_off(ts)) : Yes(Nat.is_le(_, 9n))
      {==}
    case M.On{+x, +y, +hs}:
      below_ten(many(chosen(ts, M.On{x, y, hs})), few(ts, x, y, hs, sep, ok))

# At most nine smelters need a link.
law needed_few:
  for +l: Game.Layout
  for +sep: Yes(P.separate(P.tiles(l)))
  Yes(Nat.is_le(many(needed(l)), 9n))

def needed_few(l, sep):
  chosen_few(M.grid(P.tiles(l), P.tiles(l)), P.tiles(l), sep, grid_roomy(P.tiles(l), P.tiles(l)))

law simple_normal:
  for l: Game.Layout
  for +ok: Yes(Msch.normal(l))
  Yes(Msch.normal(simple(l)))

def simple_normal(l, ok):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +l = {Game.Layout{w, h, ts} : Game.Layout}
      +p = M.grid(ts, ts)
      +us = rewire(ts, chosen(ts, p))
      +n = Bool.and(Msch.neat(ts, ts), Msch.all_wired(ts))
      Msch.normal_of(Game.Layout{w, h, us},
        Equal.trans(Bool, P.valid(Game.Layout{w, h, us}), P.valid(l), True{}, valid_same(w, h, us, ts, strip_rewire(ts, chosen(ts, p))),
          P.and_l(P.valid(l), Bool.and(Msch.tight(l), n), ok)),
        Equal.trans(Bool, Msch.tight(Game.Layout{w, h, us}), Msch.tight(l), True{}, tight_same(w, h, us, ts, strip_rewire(ts, chosen(ts, p))),
          P.and_l(Msch.tight(l), n, P.and_r(P.valid(l), Bool.and(Msch.tight(l), n), ok))),
        rewire_neat(ts, ts, p), rewire_wired(ts, chosen(ts, p), needed_few(l, Msch.normal_separate(l, ok))))
