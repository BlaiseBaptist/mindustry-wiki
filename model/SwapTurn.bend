import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SwapFeeds.bend as Fe
import ./SwapSure.bend as Su
import ./Timing.bend as T

# SwapFeeds for the official law, where coal and sand arrive unevenly (AnySupply): two
# feeds into two different bridges or phase conveyors may change places. The plant with
# its feeds in the other order runs as the first one does when the two items of every
# tick are exchanged (stay_two).

# ---- One tick with given arrivals ----

def turn_haul(h: S.Haul) -> S.Haul:
  match h:
    case S.Haul{+bs}:
      S.Haul{[S.head_bool(S.tail_bool(bs)), S.head_bool(bs)]}

def turn_all(w: +List<S.Haul>) -> +List<S.Haul>:
  match w:
    case Nil{}:
      Nil{}
    case Con{h, r}:
      turn_haul(h) <> turn_all(r)

# The two feeds with what haul h brings, in the other order's order.
def bring(u: Fe.Two, h: S.Haul) -> Fe.Two:
  match u h:
    case Fe.Two{i, d, b, r, j, e, c, s, k} S.Haul{+bs}:
      Fe.Two{i, d, b, Rate.Rate{M.ones(S.head_bool(S.tail_bool(bs))), 0n}, j, e, c, Rate.Rate{M.ones(S.head_bool(bs)), 0n}, k}

def one_plant(+ps: +List<B.Part>, +u: Fe.Two) -> B.Plant:
  B.Plant{ps, Fe.feeds(u)}

def two_plant(+ps: +List<B.Part>, +u: Fe.Two) -> B.Plant:
  B.Plant{ps, Fe.other(u)}

def fed_one(+ps: +List<B.Part>, u: Fe.Two, h: S.Haul, +s: B.State) -> {S.fed(one_plant(ps, u), turn_haul(h), s) == Fe.one(ps, bring(u, h), s) : B.Live}:
  match u h:
    case Fe.Two{i, d, b, r, j, e, c, s2, k} S.Haul{bs}:
      {==}

def fed_two(+ps: +List<B.Part>, u: Fe.Two, h: S.Haul, +s: B.State) -> {S.fed(two_plant(ps, u), h, Fe.turn_state(s)) == Fe.two(ps, bring(u, h), s) : B.Live}:
  match u h:
    case Fe.Two{i, d, b, r, j, e, c, s2, k} S.Haul{bs}:
      {==}

def apt_bring(+ps: +List<B.Part>, u: Fe.Two, h: S.Haul, a: M.Yes(Fe.apt(ps, u))) -> M.Yes(Fe.apt(ps, bring(u, h))):
  match u h:
    case Fe.Two{i, d, b, r, j, e, c, s2, k} S.Haul{bs}:
      a

def next(+ps: +List<B.Part>, +u: Fe.Two, +h: S.Haul, +s: B.State) -> B.State:
  Fe.later(ps, bring(u, h), s)

def after_one(+ps: +List<B.Part>, +u: Fe.Two, +h: S.Haul, +s: B.State) -> {S.after(one_plant(ps, u), turn_haul(h), s) == next(ps, u, h, s) : B.State}:
  +v = bring(u, h)
  %Equal.sym(B.Live, S.fed(one_plant(ps, u), turn_haul(h), s), Fe.one(ps, v, s), fed_one(ps, u, h, s)) : {B.live_state(B.step(_)) == next(ps, u, h, s) : B.State}
  %Equal.sym(B.Live, B.step(Fe.one(ps, v, s)), Fe.one(ps, v, Fe.later(ps, v, s)), Fe.step_one(ps, v, s)) : {B.live_state(_) == next(ps, u, h, s) : B.State}
  {==}

def after_two(+ps: +List<B.Part>, +u: Fe.Two, +h: S.Haul, +s: B.State, +a: M.Yes(Fe.apt(ps, u))) -> {S.after(two_plant(ps, u), h, Fe.turn_state(s)) == Fe.turn_state(next(ps, u, h, s)) : B.State}:
  +v = bring(u, h)
  %Equal.sym(B.Live, S.fed(two_plant(ps, u), h, Fe.turn_state(s)), Fe.two(ps, v, s), fed_two(ps, u, h, s)) : {B.live_state(B.step(_)) == Fe.turn_state(next(ps, u, h, s)) : B.State}
  %Equal.sym(B.Live, B.step(Fe.two(ps, v, s)), Fe.two(ps, v, Fe.later(ps, v, s)), Fe.step_two(ps, v, s, apt_bring(ps, u, h, a))) : {B.live_state(_) == Fe.turn_state(next(ps, u, h, s)) : B.State}
  {==}

# ---- What the inlets see ----

def look_go(first: Bool, bs: +List<Bool>, ls: +List<Nat>) -> {S.Seen{S.nth_bool([S.head_bool(S.tail_bool(bs)), S.head_bool(bs)], M.ones(first)), Nat.is_le(5n, S.nth_nat(ls, M.ones(first)))} ==
    S.Seen{S.nth_bool(bs, M.ones(Bool.not(first))), Nat.is_le(5n, S.nth_nat(Fe.turn(ls), M.ones(Bool.not(first))))} : S.Seen}:
  match first bs ls:
    case True{} Nil{} Nil{}:
      {==}
    case True{} Nil{} Con{l, Nil{}}:
      {==}
    case True{} Nil{} Con{l, Con{k, r}}:
      {==}
    case True{} Con{b, p} Nil{}:
      {==}
    case True{} Con{b, p} Con{l, Nil{}}:
      {==}
    case True{} Con{b, p} Con{l, Con{k, r}}:
      {==}
    case False{} Nil{} Nil{}:
      {==}
    case False{} Nil{} Con{l, r}:
      {==}
    case False{} Con{b, Nil{}} Nil{}:
      {==}
    case False{} Con{b, Nil{}} Con{l, r}:
      {==}
    case False{} Con{b, Con{c, p}} Nil{}:
      {==}
    case False{} Con{b, Con{c, p}} Con{l, r}:
      {==}

def look_turn(+first: Bool, h: S.Haul, s: B.State) -> {S.look(M.ones(first), turn_haul(h), s) == S.look(M.ones(Bool.not(first)), h, Fe.turn_state(s)) : S.Seen}:
  match h s:
    case S.Haul{+bs} B.State{cells, order, +levels, clock, warm, fault}:
      look_go(first, bs, levels)

def seen_turn(w: +List<S.Haul>, +first: Bool, +ps: +List<B.Part>, +u: Fe.Two, +s: B.State, +a: M.Yes(Fe.apt(ps, u))) ->
    {S.seen(turn_all(w), M.ones(first), one_plant(ps, u), s) == S.seen(w, M.ones(Bool.not(first)), two_plant(ps, u), Fe.turn_state(s)) : +List<S.Seen>}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +i = M.ones(first)
      +j = M.ones(Bool.not(first))
      +n = next(ps, u, h, s)
      +m = one_plant(ps, u)
      +k = two_plant(ps, u)
      %Equal.sym(B.State, S.after(m, turn_haul(h), s), n, after_one(ps, u, h, s)) :
        {S.look(i, turn_haul(h), _) <> S.seen(turn_all(r), i, m, _) == S.look(j, h, S.after(k, h, Fe.turn_state(s))) <> S.seen(r, j, k, S.after(k, h, Fe.turn_state(s))) : +List<S.Seen>}
      %Equal.sym(B.State, S.after(k, h, Fe.turn_state(s)), Fe.turn_state(n), after_two(ps, u, h, s, a)) :
        {S.look(i, turn_haul(h), n) <> S.seen(turn_all(r), i, m, n) == S.look(j, h, _) <> S.seen(r, j, k, _) : +List<S.Seen>}
      %look_turn(first, h, n) : {S.look(i, turn_haul(h), n) <> S.seen(turn_all(r), i, m, n) == _ <> S.seen(r, j, k, Fe.turn_state(n)) : +List<S.Seen>}
      Equal.cong(+List<S.Seen>, +List<S.Seen>, t => S.look(i, turn_haul(h), n) <> t, S.seen(turn_all(r), i, m, n), S.seen(r, j, k, Fe.turn_state(n)), seen_turn(r, first, ps, u, n, a))

def gained_turn(~out: B.Live -> Nat, ~same: @+parts:+List<B.Part> -> @+u:Fe.Two -> @+s:B.State -> @+h:M.Yes(Fe.apt(parts, u)) -> {out(Fe.two(parts, u, s)) == out(Fe.one(parts, u, s)) : Nat}, w: +List<S.Haul>, +ps: +List<B.Part>, +u: Fe.Two, +s: B.State, +a: M.Yes(Fe.apt(ps, u))) ->
    {S.gained(~out, turn_all(w), one_plant(ps, u), s) == S.gained(~out, w, two_plant(ps, u), Fe.turn_state(s)) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +n = next(ps, u, h, s)
      +m = one_plant(ps, u)
      +k = two_plant(ps, u)
      +v = bring(u, h)
      %Equal.sym(B.State, S.after(m, turn_haul(h), s), n, after_one(ps, u, h, s)) :
        {Nat.add(out(S.fed(m, turn_haul(h), s)), S.gained(~out, turn_all(r), m, _)) == Nat.add(out(S.fed(k, h, Fe.turn_state(s))), S.gained(~out, r, k, S.after(k, h, Fe.turn_state(s)))) : Nat}
      %Equal.sym(B.State, S.after(k, h, Fe.turn_state(s)), Fe.turn_state(n), after_two(ps, u, h, s, a)) :
        {Nat.add(out(S.fed(m, turn_haul(h), s)), S.gained(~out, turn_all(r), m, n)) == Nat.add(out(S.fed(k, h, Fe.turn_state(s))), S.gained(~out, r, k, _)) : Nat}
      %Equal.sym(B.Live, S.fed(m, turn_haul(h), s), Fe.one(ps, v, s), fed_one(ps, u, h, s)) :
        {Nat.add(out(_), S.gained(~out, turn_all(r), m, n)) == Nat.add(out(S.fed(k, h, Fe.turn_state(s))), S.gained(~out, r, k, Fe.turn_state(n))) : Nat}
      %Equal.sym(B.Live, S.fed(k, h, Fe.turn_state(s)), Fe.two(ps, v, s), fed_two(ps, u, h, s)) :
        {Nat.add(out(Fe.one(ps, v, s)), S.gained(~out, turn_all(r), m, n)) == Nat.add(out(_), S.gained(~out, r, k, Fe.turn_state(n))) : Nat}
      %Equal.sym(Nat, out(Fe.two(ps, v, s)), out(Fe.one(ps, v, s)), same(ps, v, s, apt_bring(ps, u, h, a))) :
        {Nat.add(out(Fe.one(ps, v, s)), S.gained(~out, turn_all(r), m, n)) == Nat.add(_, S.gained(~out, r, k, Fe.turn_state(n))) : Nat}
      Equal.cong(Nat, Nat, q => Nat.add(out(Fe.one(ps, v, s)), q), S.gained(~out, turn_all(r), m, n), S.gained(~out, r, k, Fe.turn_state(n)), gained_turn(~out, ~same, r, ps, u, n, a))

def ticks_turn(w: +List<S.Haul>) -> {S.ticks(turn_all(w)) == S.ticks(w) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{h, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, S.ticks(turn_all(r)), S.ticks(r), ticks_turn(r))

# An inlet of rate 0 always brings enough.
def none_enough(+log: +List<S.Seen>) -> S.Enough(Rate.Rate{0n, 0n}, log):
  +a => +v => +b => e => o => Unit{}

def fair_turn(i: Nat, +x: Rate.Rate, +y: Rate.Rate, +w: +List<S.Haul>, +ps: +List<B.Part>, +u: Fe.Two, +s: B.State, +a: M.Yes(Fe.apt(ps, u)), f: S.Fair([y, x], w, two_plant(ps, u), Fe.turn_state(s))) ->
    S.Enough(S.nth_rate([x, y], i), S.seen(turn_all(w), i, one_plant(ps, u), s)):
  match i:
    case 0n:
      %Equal.sym(+List<S.Seen>, S.seen(turn_all(w), 0n, one_plant(ps, u), s), S.seen(w, 1n, two_plant(ps, u), Fe.turn_state(s)), seen_turn(w, False{}, ps, u, s, a)) : S.Enough(x, _)
      f(1n)
    case 1n+k:
      match k:
        case 0n:
          %Equal.sym(+List<S.Seen>, S.seen(turn_all(w), 1n, one_plant(ps, u), s), S.seen(w, 0n, two_plant(ps, u), Fe.turn_state(s)), seen_turn(w, True{}, ps, u, s, a)) : S.Enough(y, _)
          f(0n)
        case 1n++j:
          none_enough(S.seen(turn_all(w), 2n+j, one_plant(ps, u), s))

def sure_turn(~out: B.Live -> Nat, ~same: @+parts:+List<B.Part> -> @+u:Fe.Two -> @+s:B.State -> @+h:M.Yes(Fe.apt(parts, u)) -> {out(Fe.two(parts, u, s)) == out(Fe.one(parts, u, s)) : Nat}, +r: Rate.Rate, +n: Nat, +x: Rate.Rate, +y: Rate.Rate, +ps: +List<B.Part>, +u: Fe.Two, +s: B.State, +a: M.Yes(Fe.apt(ps, u)),
  h: S.sure(~out, r, n, [x, y], one_plant(ps, u), s)) -> S.sure(~out, r, n, [y, x], two_plant(ps, u), Fe.turn_state(s)):
  (+c, all) = h
  (c, +w => fair => (%gained_turn(~out, ~same, w, ps, u, s, a) : I.covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c))
    (%ticks_turn(w) : I.covers(Nat.mul(Rate.num(r), _), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, S.gained(~out, turn_all(w), one_plant(ps, u), s))), c))
     all(turn_all(w), +i => fair_turn(i, x, y, w, ps, u, s, a, fair)))))

# Both halves of the law for the plant with its feeds in the other order.
def stay_two(+q: Rate.Request, +n: Nat, +x: Rate.Rate, +y: Rate.Rate, +u: Fe.Two, +ps: +List<B.Part>, +s: B.State, +qs: +List<B.Part>, +t: B.State, +a: M.Yes(Fe.apt(ps, u)), +b: M.Yes(Fe.apt(qs, u)), w: Su.Sure(q, n, [x, y], Fe.one(ps, u, s), Fe.one(qs, u, t))) ->
    Su.Sure(q, n, [y, x], Fe.two(ps, u, s), Fe.two(qs, u, t)):
  (v, z) = w
  (sure_turn(~B.silicon, ~Fe.silicon_same, Rate.per_tick(T.wanted_of(q)), n, x, y, ps, u, s, a, v),
    sure_turn(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), ~Fe.work_same, Rate.per_tick(T.labour(T.wanted_of(q))), n, x, y, qs, u, t, b, z))
