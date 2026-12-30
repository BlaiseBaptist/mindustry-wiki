import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Finite.bend as Fin
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Repeat.bend as Rep

# A print that keeps its rate is never late by more than a fixed amount in any
# stretch of its life, not only counted from the start.
#
# AnySupply.sure says: from the start on, what is made is behind the rate by at
# most one constant. That leaves room for a print that runs ahead for a long time
# and then stops for a long time. A print has finitely many states, so this can't
# happen: from any state it can reach, the same constant bounds what is missing.
# This is what the next print in a chain sees of its supply.

# ---- Any machine with finitely many states ----

def safe_over(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  +q: Q, u: +List<A>, +x: S, +ok: Safe(q, x), +o: M.Yes(S.valid(~Q, ~S, ~A, ~step, ~okay, q, u, x))) -> Safe(q, S.over(~Q, ~S, ~A, ~step, q, u, x)):
  match u:
    case Nil{}:
      ok
    case Con{+a, +r}:
      +y = step(q, a, x)
      +b = okay(q, a, y)
      +more = S.valid(~Q, ~S, ~A, ~step, ~okay, q, r, y)
      safe_over(~Q, ~S, ~A, ~step, ~okay, ~Safe, ~keep, q, r, y, keep(q, a, x, ok, M.left(b, more, o)), M.right(b, more, o))

# A loop that u leads to, seen from where u starts.
def loop_before(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat,
  +q: Q, +x: S, +num: Nat, +d: Nat, +u: +List<A>, +o: M.Yes(S.valid(~Q, ~S, ~A, ~step, ~okay, q, u, x)),
  loop: S.Loop(~Q, ~S, ~A, ~step, ~okay, ~gain, q, S.over(~Q, ~S, ~A, ~step, q, u, x), num, d)) -> S.Loop(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d):
  (+v, +w, by) = loop
  (a, more) = by
  +y = S.over(~Q, ~S, ~A, ~step, q, u, x)
  (S.join(~A, u, v), w,
    ((%Equal.sym(+List<A>, S.join(~A, S.join(~A, u, v), w), S.join(~A, u, S.join(~A, v, w)), S.join_group(~A, u, v, w)) :
        M.Yes(S.valid(~Q, ~S, ~A, ~step, ~okay, q, _, x));
      S.valid_join(~Q, ~S, ~A, ~step, ~okay, q, u, S.join(~A, v, w), x, o, a)),
     (%Equal.sym(S, S.over(~Q, ~S, ~A, ~step, q, S.join(~A, u, v), x), S.over(~Q, ~S, ~A, ~step, q, v, y), S.over_join(~Q, ~S, ~A, ~step, q, u, v, x)) :
        M.Both({S.over(~Q, ~S, ~A, ~step, q, w, _) == _ : S},
          M.Yes(Nat.is_lt(Nat.mul(d, S.yields(~Q, ~S, ~A, ~step, ~gain, q, w, _)), Nat.mul(num, S.size(~A, w)))));
      more)))

# From every state that a permitted word u leads to, the words v that may follow
# keep the rate up to num * bound, whatever u was.
def even_at(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~exact: @+x:S -> @+y:S -> M.Yes(same(x, y)) -> {x == y : S},
  ~refl: @+x:S -> M.Yes(same(x, x)), ~letters: Q -> +List<A>, ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  ~code: Q -> S -> Nat, ~bound: Q -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~coded: @+q:Q -> @+x:S -> Safe(q, x) -> I.covers(1n+code(q, x), bound(q)),
  ~inj: @+q:Q -> @+x:S -> @+y:S -> Safe(q, x) -> Safe(q, y) -> {code(q, x) == code(q, y) : Nat} -> {x == y : S},
  +q: Q, +x: S, +num: Nat, +d: Nat, +ok: Safe(q, x), +u: +List<A>, +v: +List<A>,
  +a: M.Yes(S.valid(~Q, ~S, ~A, ~step, ~okay, q, u, x)), +o: M.Yes(S.valid(~Q, ~S, ~A, ~step, ~okay, q, v, S.over(~Q, ~S, ~A, ~step, q, u, x))), b: Bool,
  +eb: {S.none_of(~S.Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => S.bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)),
    S.Ask{q, S.over(~Q, ~S, ~A, ~step, q, u, x), num, d}, S.pairs_of(~A, bound(q), letters(q))) == b : Bool},
  h: S.Keeps(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d)) ->
    S.Fits(~Q, ~S, ~A, ~step, ~gain, q, S.over(~Q, ~S, ~A, ~step, q, u, x), num, d, Nat.mul(num, bound(q)), v):
  match b:
    case True{}:
      +y = S.over(~Q, ~S, ~A, ~step, q, u, x)
      S.all_fit(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~refl, ~letters, ~listed, ~code, ~bound, ~Safe, ~keep, ~coded, ~inj, S.size(~A, v), q, y, num, d, eb,
        safe_over(~Q, ~S, ~A, ~step, ~okay, ~Safe, ~keep, q, u, x, ok, a), v, o, Rep.le_refl(S.size(~A, v)))
    case False{}:
      +y = S.over(~Q, ~S, ~A, ~step, q, u, x)
      Empty.absurd(S.Fits(~Q, ~S, ~A, ~step, ~gain, q, y, num, d, Nat.mul(num, bound(q)), v),
        S.loop_fails(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d,
          loop_before(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d, u, a,
            S.loop_of(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~exact, q, y, num, d,
              S.some_of(~S.Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => S.bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), S.Ask{q, y, num, d},
                S.pairs_of(~A, bound(q), letters(q)), eb))), h))

# ---- A print of Blocks under the arrivals of AnySupply ----

# The state after the arrivals u.
def afters(u: +List<S.Haul>, +m: B.Plant, +s: B.State) -> B.State:
  match u:
    case Nil{}:
      s
    case Con{h, r}:
      afters(r, m, S.after(m, h, s))

# What the inlets owe after them.
def dues(u: +List<S.Haul>, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, +ds: +List<Nat>) -> +List<Nat>:
  match u:
    case Nil{}:
      ds
    case Con{+h, r}:
      +n = S.after(m, h, s)
      dues(r, gs, m, n, S.owing(gs, S.brings_of(h), S.levels_of(n), ds))

def over_is(u: +List<S.Haul>, +m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +s: B.State, +ds: +List<Nat>, +ok: S.Wide(m, gs, k)) ->
    {S.over(~S.Run, ~S.Track, ~S.Haul, ~S.moved, S.Run{m, gs, k, l}, S.fitted_word(k, u), S.Track{s, ds}) == S.Track{afters(u, m, s), dues(u, gs, m, s, ds)} : S.Track}:
  match u:
    case Nil{}:
      {==}
    case Con{S.Haul{+bs}, +r}:
      +q = {S.Run{m, gs, k, l} : S.Run}
      +h = {S.Haul{bs} : S.Haul}
      +n = S.after(m, h, s)
      +es = S.owing(gs, bs, S.levels_of(n), ds)
      %Equal.sym(S.Track, S.moved(q, S.Haul{S.fitted(k, bs)}, S.Track{s, ds}), S.Track{n, es}, S.moved_fitted(m, gs, k, l, bs, s, ds, ok)) :
        {S.over(~S.Run, ~S.Track, ~S.Haul, ~S.moved, q, S.fitted_word(k, r), _) == S.Track{afters(r, m, n), dues(r, gs, m, n, es)} : S.Track}
      over_is(r, m, gs, k, l, n, es, ok)

def fitted_join(+k: Nat, u: +List<S.Haul>, +v: +List<S.Haul>) ->
    {S.fitted_word(k, S.join(~S.Haul, u, v)) == S.join(~S.Haul, S.fitted_word(k, u), S.fitted_word(k, v)) : +List<S.Haul>}:
  match u:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      S.cons_same(~S.Haul, S.fitted_haul(k, h), S.fitted_word(k, S.join(~S.Haul, r, v)), S.join(~S.Haul, S.fitted_word(k, r), S.fitted_word(k, v)), fitted_join(k, r, v))

# In every stretch v of a run, whatever came before, the print is behind r / n by
# at most c.
def EvenBy(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, +c: Nat) -> Type:
  @+u:+List<S.Haul> -> @+v:+List<S.Haul> -> S.Fair(gs, S.join(~S.Haul, u, v), m, s) ->
    I.covers(Nat.mul(Rate.num(r), S.ticks(v)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, S.gained(~out, v, m, afters(u, m, s)))), c))

def even_said(~out: B.Live -> Nat, b: Bool, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, +k: Nat, +l: Nat, +wide: S.Wide(m, gs, k),
  +ok: S.Tracked(S.Run{m, gs, k, l}, S.Track{s, S.nothing(gs)}), +u: +List<S.Haul>, +v: +List<S.Haul>,
  +e: {S.valid(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, S.Run{m, gs, k, l}, S.fitted_word(k, S.join(~S.Haul, u, v)), S.Track{s, S.nothing(gs)}) == b : Bool},
  h: S.TrackKeeps(~out, S.Run{m, gs, k, l}, S.Track{s, S.nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n)), f: S.Fair(gs, S.join(~S.Haul, u, v), m, s)) ->
    I.covers(Nat.mul(Rate.num(r), S.ticks(v)),
      Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, S.gained(~out, v, m, afters(u, m, s)))), Nat.mul(Rate.num(r), S.track_bound(S.Run{m, gs, k, l})))):
  match b:
    case False{}:
      Empty.absurd(I.covers(Nat.mul(Rate.num(r), S.ticks(v)),
          Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, S.gained(~out, v, m, afters(u, m, s)))), Nat.mul(Rate.num(r), S.track_bound(S.Run{m, gs, k, l})))),
        S.fair_broke(gs, S.join(~S.Haul, u, v), m, s, S.not_valid(S.join(~S.Haul, u, v), m, gs, k, l, s, S.nothing(gs), wide, e), f))
    case True{}:
      +q = {S.Run{m, gs, k, l} : S.Run}
      +ds = S.nothing(gs)
      +x = {S.Track{s, ds} : S.Track}
      +a = S.fitted_word(k, u)
      +w = S.fitted_word(k, v)
      +t = afters(u, m, s)
      +es = dues(u, gs, m, s, ds)
      +num = Rate.num(r)
      +d = Nat.mul(Rate.den(r), n)
      +c = Nat.mul(num, S.track_bound(q))
      +o = {(%fitted_join(k, u, v) : M.Yes(S.valid(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, q, _, x)); e) :
        M.Yes(S.valid(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, q, S.join(~S.Haul, a, w), x))}
      %A.mul_assoc(Rate.den(r), n, S.gained(~out, v, m, t)) : I.covers(Nat.mul(num, S.ticks(v)), Nat.add(_, c))
      %S.fitted_size(k, v) : I.covers(Nat.mul(num, _), Nat.add(Nat.mul(d, S.gained(~out, v, m, t)), c))
      %S.yields_fitted(~out, v, m, gs, k, l, t, es, wide) : I.covers(Nat.mul(num, S.size(~S.Haul, w)), Nat.add(Nat.mul(d, _), c))
      %over_is(u, m, gs, k, l, s, ds, wide) :
        I.covers(Nat.mul(num, S.size(~S.Haul, w)), Nat.add(Nat.mul(d, S.yields(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~(k => h => y => S.makes(~out, k, h, y)), q, w, _)), c))
      even_at(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, ~(k => h => y => S.makes(~out, k, h, y)), ~S.same_track, ~(+a => +b => +e => S.track_exact(a, b, e)),
        ~(+a => S.track_same(a)), ~S.hauls, ~(+k => +a => +y => e => S.hauls_listed(k, a, y, e)), ~S.track_code, ~S.track_bound, ~S.Tracked,
        ~(+k => +a => +y => o => e => S.track_keep(k, a, y, o, e)), ~(+k => +y => o => S.track_coded(k, y, o)), ~(+k => +a => +b => o => p => e => S.track_inj(k, a, b, o, p, e)),
        q, x, num, d, ok, a, w, S.valid_first(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, q, a, w, x, o),
        S.valid_last(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, q, a, w, x, o),
        S.none_of(~S.Ask<S.Run, S.Track>, ~(Fin.Both(+List<S.Haul>, +List<S.Haul>)),
          ~(k => p => S.bad_pair(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, ~(k => h => y => S.makes(~out, k, h, y)), ~S.same_track, k, p)),
          S.Ask{q, S.over(~S.Run, ~S.Track, ~S.Haul, ~S.moved, q, a, x), num, d}, S.pairs_of(~S.Haul, S.track_bound(q), S.hauls(q))), {==}, h)

def even_from(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +l: Nat,
  +ready: S.Ready(l, B.Live{B.Plant{parts, fs}, s}), h: S.sure(~out, r, n, gs, B.Plant{parts, fs}, s)) -> &c:Nat -> EvenBy(~out, r, n, gs, B.Plant{parts, fs}, s, c):
  +m = {B.Plant{parts, fs} : B.Plant}
  +k = Nat.add(S.feed_count(fs), S.rate_count(gs))
  (Nat.mul(Rate.num(r), S.track_bound(S.Run{m, gs, k, l})), +u => +v => f =>
    even_said(~out, S.valid(~S.Run, ~S.Track, ~S.Haul, ~S.moved, ~S.on_time, S.Run{m, gs, k, l}, S.fitted_word(k, S.join(~S.Haul, u, v)), S.Track{s, S.nothing(gs)}),
      r, n, gs, m, s, k, l, S.wide_run(parts, fs, gs), (ready, S.nothing_small(gs)), u, v, {==}, S.sure_track(~out, r, n, gs, m, s, k, l, h), f))

def Even(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live) -> Type:
  match x:
    case B.Live{+m, +s}:
      &c:Nat -> EvenBy(~out, r, n, gs, m, s, c)

def even_live(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +l: Nat, x: B.Live, +ready: S.Ready(l, x), h: S.sure_from(~out, r, n, gs, x)) -> Even(~out, r, n, gs, x):
  match x:
    case B.Live{B.Plant{+parts, +fs}, +s}:
      even_from(~out, r, n, gs, parts, fs, s, l, ready, h)

# The case of silicon. The kernel checks a template only where it is used.
def even_silicon(+r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +l: Nat, x: B.Live, +ready: S.Ready(l, x), h: S.sure_from(~B.silicon, r, n, gs, x)) -> Even(~B.silicon, r, n, gs, x):
  even_live(~B.silicon, r, n, gs, l, x, ready, h)
