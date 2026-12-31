import Base
import ./Arith.bend as A
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandBlocks.bend as X
import ./RandCycle.bend as C
import ./RandLaw.bend as L
import ./RandQuiet.bend as Q
import ./Rate.bend as R
import ./Timing.bend as T

# A round of a print is some ticks in which no craft ends, and then the tick of the draw. The
# table says for each of its states and each draw where the round ends and what came out.
# One computation without unknowns checks a line of the table (Line); round_of turns it into
# RandCycle.Round, which holds for every arrival and every draw.

# ---- The days of a round ----

def start_days(n: Nat, v: C.Days(1n+n)) -> C.Days(n):
  match n:
    case 0n:
      Unit{}
    case 1n+k:
      (d, r) = v
      (d, start_days(k, r))

def end_day(n: Nat, v: C.Days(1n+n)) -> L.Day:
  match n:
    case 0n:
      (d, r) = v
      d
    case 1n+k:
      (d, r) = v
      end_day(k, r)

def ending(n: Nat, v: C.Days(1n+n)) -> {C.list(1n+n, v) == C.app(C.list(n, start_days(n, v)), [end_day(n, v)]) : +List<L.Day>}:
  match n:
    case 0n:
      (d, r) = v
      {==}
    case 1n++k:
      (+d, +r) = v
      %ending(k, r) : {d <> C.list(1n+k, r) == d <> _ : +List<L.Day>}
      {==}

def after_app(a: +List<L.Day>, +b: +List<L.Day>, +x: X.Live) -> {C.after(C.app(a, b), x) == C.after(b, C.after(a, x)) : X.Live}:
  match a:
    case Nil{}:
      {==}
    case Con{+d, +r}:
      after_app(r, b, L.next(d, x))

# ---- A line of the table ----

# After one of the draws: the state the round ends in, what was drawn, what came out.
type Step is Data:
  Step{to: Nat, made: +List<Nat>, gave: +List<Nat>}

def result(~st: Nat -> X.Live, s: Step, +work: Nat) -> Q.Out:
  match s:
    case Step{j, made, gave}:
      Q.Out{st(j), L.Tally{work, made, gave, True{}}, True{}}

def results(~st: Nat -> X.Live, ss: +List<Step>, +work: Nat) -> +List<Q.Out>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{s, r}:
      result(~st, s, work) <> results(~st, r, work)

# The round's end for each of the draws that rolls stands for.
def lasts(rolls: +List<+List<Nat>>, +ss: +List<L.Sort>, +o: Q.Out) -> +List<Q.Out>:
  match rolls:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      Q.last(ss, p, o) <> lasts(r, ss, o)

# The items that this step gave and kept are those it had and drew.
def Sound(~pend: Nat -> +List<Nat>, +size: Nat, +b: Nat, +k: Nat, s: Step) -> Data:
  match s:
    case Step{+j, +made, gave}:
      M.Both(M.Yes(Nat.is_lt(j, size)), M.Both({L.plus(made, pend(k)) == L.plus(gave, pend(j)) : +List<Nat>}, M.Yes(C.low(made, b))))

def AllSound(~pend: Nat -> +List<Nat>, +size: Nat, +b: Nat, +k: Nat, ss: +List<Step>) -> Data:
  match ss:
    case Nil{}:
      Unit
    case Con{s, r}:
      M.Both(Sound(~pend, size, b, k, s), AllSound(~pend, size, b, k, r))

# ds: the draws of the print, which each state has too.
def Line(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, +ds: +List<+List<Nat>>, +rolls: +List<+List<Nat>>, +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +k: Nat) -> Data:
  M.Both({lasts(rolls, ss, Q.play(q, ss, Q.Out{st(k), L.zero(), True{}})) == results(~st, steps(k), work) : +List<Q.Out>},
    M.Both(AllSound(~pend, size, b, k, steps(k)), M.Both({X.draws_in(st(k)) == ds : +List<+List<Nat>>}, M.Yes(C.low(pend(k), b)))))

# The lines 0 to m - 1, the last one first.
def Lines(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, +ds: +List<+List<Nat>>, +rolls: +List<+List<Nat>>, +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, m: Nat) -> Data:
  match m:
    case 0n:
      Unit
    case 1n++k:
      M.Both(Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k), Lines(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k))

# ---- Every draw is one of these ----

# The items are those one of the rolls gives.
def Among(+ds: +List<+List<Nat>>, +items: +List<Maybe<&2, Nat>>, rolls: +List<+List<Nat>>) -> Type:
  match rolls:
    case Nil{}:
      Empty
    case Con{+p, r}:
      {items == X.dealt(ds, p) : +List<Maybe<&2, Nat>>} | Among(ds, items, r)

def some(xs: +List<Q.Out>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      True{}

def head_out(xs: +List<Q.Out>, or: Q.Out) -> Q.Out:
  match xs:
    case Nil{}:
      or
    case Con{x, r}:
      x

def tail_out(xs: +List<Q.Out>) -> +List<Q.Out>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def same_head(+a: Q.Out, +r: +List<Q.Out>, +b: Q.Out, +s: +List<Q.Out>, e: {a <> r == b <> s : +List<Q.Out>}) -> {a == b : Q.Out}:
  %e : {a == head_out(_, a) : Q.Out}
  {==}

def same_tail(+a: Q.Out, +r: +List<Q.Out>, +b: Q.Out, +s: +List<Q.Out>, e: {a <> r == b <> s : +List<Q.Out>}) -> {r == s : +List<Q.Out>}:
  %e : {r == tail_out(_) : +List<Q.Out>}
  {==}

def no_list(-a: Q.Out, -r: +List<Q.Out>, e: {a <> r == Nil{} : +List<Q.Out>}) -> Empty:
  A.true_false((%e : {some(a <> r) == some(_) : Bool}; {==}))

# The line's step for one of the draws.
def Found(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +ds: +List<+List<Nat>>, +items: +List<Maybe<&2, Nat>>, +ss: +List<L.Sort>, +o: Q.Out, +size: Nat, +work: Nat, +b: Nat, +k: Nat) -> Data:
  Sigma<&2, &2, Step, s => Sigma<&2, &2, +List<Nat>, p =>
    M.Both({items == X.dealt(ds, p) : +List<Maybe<&2, Nat>>}, M.Both({Q.last(ss, p, o) == result(~st, s, work) : Q.Out}, Sound(~pend, size, b, k, s)))>>

def find(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +ds: +List<+List<Nat>>, +items: +List<Maybe<&2, Nat>>, +ss: +List<L.Sort>, +o: Q.Out, +size: Nat, +work: Nat, +b: Nat, +k: Nat,
  rolls: +List<+List<Nat>>, steps: +List<Step>, one_of: Among(ds, items, rolls), e: {lasts(rolls, ss, o) == results(~st, steps, work) : +List<Q.Out>}, sound: AllSound(~pend, size, b, k, steps)) ->
    Found(~st, ~pend, ds, items, ss, o, size, work, b, k):
  match rolls steps one_of:
    case Nil{} steps no:
      Empty.absurd(Found(~st, ~pend, ds, items, ss, o, size, work, b, k), no)
    case Con{+p, +r} Nil{} no:
      Empty.absurd(Found(~st, ~pend, ds, items, ss, o, size, work, b, k), no_list(Q.last(ss, p, o), lasts(r, ss, o), e))
    case Con{+p, +r} Con{+s, +t} Inl{same}:
      (x, y) = sound
      (s, (p, (same, (same_head(Q.last(ss, p, o), lasts(r, ss, o), result(~st, s, work), results(~st, t, work), e), x))))
    case Con{+p, +r} Con{+s, +t} Inr{more}:
      (x, y) = sound
      find(~st, ~pend, ds, items, ss, o, size, work, b, k, r, t, more, same_tail(Q.last(ss, p, o), lasts(r, ss, o), result(~st, s, work), results(~st, t, work), e), y)

def zero_out(t: L.Tally) -> {L.add(L.zero(), t) == t : L.Tally}:
  match t:
    case L.Tally{w, m, g, c}:
      {==}

def last_calm(+ss: +List<L.Sort>, +p: +List<Nat>, o: Q.Out) -> {Q.calm_out(Q.last(ss, p, o)) == (Q.calm_out(o) && Q.dry(Q.live_out(o))) : Bool}:
  match o:
    case Q.Out{x, t, c}:
      {==}

def went_at(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +ss: +List<L.Sort>, +k: Nat, +v: C.Days(1n+q), +ds: +List<+List<Nat>>, +has: {X.draws_in(st(k)) == ds : +List<+List<Nat>>},
  s: Step, +p: +List<Nat>, +same: {X.dealt(ds, L.rolls_of(end_day(q, v))) == X.dealt(ds, p) : +List<Maybe<&2, Nat>>},
  +e: {Q.last(ss, p, Q.play(q, ss, Q.Out{st(k), L.zero(), True{}})) == result(~st, s, work) : Q.Out}, sound: Sound(~pend, size, b, k, s)) -> C.Went(st, pend, size, 1n+q, work, b, ss, k, v):
  match s:
    case Step{+j, +made, +gave}:
      (lt, s1) = sound
      (even, low) = s1
      +o = Q.play(q, ss, Q.Out{st(k), L.zero(), True{}})
      +u = start_days(q, v)
      +d = end_day(q, v)
      +mid = C.after(C.list(q, u), st(k))
      +t = L.total(C.list(q, u), st(k), ss)
      +c = {(%last_calm(ss, p, o) : M.Yes(_)
        %Equal.sym(Q.Out, Q.last(ss, p, o), Q.Out{st(j), L.Tally{work, made, gave, True{}}, True{}}, e) : M.Yes(Q.calm_out(_))
        {==}) : M.Yes(Q.calm_out(o) && Q.dry(Q.live_out(o)))}
      +qt = {Q.quiet(q, ss, st(k), L.zero(), True{}, u, M.left(Q.calm_out(o), Q.dry(Q.live_out(o)), c)) : {o == Q.Out{mid, L.add(L.zero(), t), True{}} : Q.Out}}
      +wet = {(%qt : M.Yes(Q.dry(Q.live_out(_))); M.right(Q.calm_out(o), Q.dry(Q.live_out(o)), c)) : M.Yes(Q.dry(mid))}
      +dm = {Equal.trans(+List<+List<Nat>>, X.draws_in(mid), X.draws_in(st(k)), ds, Q.after_draws(C.list(q, u), st(k)), has) : {X.draws_in(mid) == ds : +List<+List<Nat>>}}
      +items = {(%Equal.sym(+List<+List<Nat>>, X.draws_in(mid), ds, dm) : {X.dealt(_, L.rolls_of(d)) == X.dealt(_, p) : +List<Maybe<&2, Nat>>}; same) :
        {X.dealt(X.draws_in(mid), L.rolls_of(d)) == X.dealt(X.draws_in(mid), p) : +List<Maybe<&2, Nat>>}}
      +fin = {(%Q.last_same(ss, p, mid, L.add(L.zero(), t), d, wet, items) : {_ == Q.Out{st(j), L.Tally{work, made, gave, True{}}, True{}} : Q.Out}
        %qt : {Q.last(ss, p, _) == Q.Out{st(j), L.Tally{work, made, gave, True{}}, True{}} : Q.Out}
        e) : {Q.Out{L.next(d, mid), L.add(L.add(L.zero(), t), L.day(d, mid, ss)), True{}} == Q.Out{st(j), L.Tally{work, made, gave, True{}}, True{}} : Q.Out}}
      (j, (made, (gave, (lt,
        ((%Equal.sym(+List<L.Day>, C.list(1n+q, v), C.app(C.list(q, u), [d]), ending(q, v)) : {C.after(_, st(k)) == st(j) : X.Live}
          %Equal.sym(X.Live, C.after(C.app(C.list(q, u), [d]), st(k)), C.after([d], mid), after_app(C.list(q, u), [d], st(k))) : {_ == st(j) : X.Live}
          %fin : {L.next(d, mid) == Q.live_out(_) : X.Live}
          {==}),
        ((%Equal.sym(+List<L.Day>, C.list(1n+q, v), C.app(C.list(q, u), [d]), ending(q, v)) : {L.total(_, st(k), ss) == L.Tally{work, made, gave, True{}} : L.Tally}
          %Equal.sym(L.Tally, L.total(C.app(C.list(q, u), [d]), st(k), ss), L.add(t, L.total([d], mid, ss)), C.total_app(C.list(q, u), [d], st(k), ss)) : {_ == L.Tally{work, made, gave, True{}} : L.Tally}
          %Equal.sym(L.Tally, L.add(L.day(d, mid, ss), L.zero()), L.day(d, mid, ss), Q.add_nothing(L.day(d, mid, ss))) : {L.add(t, _) == L.Tally{work, made, gave, True{}} : L.Tally}
          %fin : {L.add(t, L.day(d, mid, ss)) == Q.tally_out(_) : L.Tally}
          %Equal.sym(L.Tally, L.add(L.zero(), t), t, zero_out(t)) : {L.add(t, L.day(d, mid, ss)) == L.add(_, L.day(d, mid, ss)) : L.Tally}
          {==}),
        (even, low)))))))

def went(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +ss: +List<L.Sort>, +k: Nat, +v: C.Days(1n+q), +ds: +List<+List<Nat>>, +has: {X.draws_in(st(k)) == ds : +List<+List<Nat>>},
  f: Found(~st, ~pend, ds, X.dealt(ds, L.rolls_of(end_day(q, v))), ss, Q.play(q, ss, Q.Out{st(k), L.zero(), True{}}), size, work, b, k)) -> C.Went(st, pend, size, 1n+q, work, b, ss, k, v):
  (+s, f1) = f
  (+p, f2) = f1
  (+same, f3) = f2
  (+e, sound) = f3
  went_at(~st, ~pend, size, q, work, b, ss, k, v, ds, has, s, p, same, e, sound)

def same_way(+k: Nat, +i: Nat, +e: M.Yes(Nat.is_eq(k, i))) -> M.Yes(Nat.is_eq(i, k)):
  A.is_eq_of_eq(i, k, Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, e)))

def below(k: Nat, i: Nat, lt: M.Yes(Nat.is_lt(k, 1n+i)), e: {Nat.is_eq(k, i) == False{} : Bool}) -> M.Yes(Nat.is_lt(k, i)):
  match k i:
    case 0n 0n:
      Empty.absurd(M.Yes(Nat.is_lt(0n, 0n)), A.true_false(e))
    case 0n 1n+j:
      {==}
    case 1n++m 0n:
      Empty.absurd(M.Yes(Nat.is_lt(1n+m, 0n)), A.not_lt_zero(m, lt))
    case 1n+m 1n+j:
      below(m, j, lt, e)

def line_at(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, +ds: +List<+List<Nat>>, +rolls: +List<+List<Nat>>, +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +i: Nat, +k: Nat, lt: M.Yes(Nat.is_lt(k, 1n+i)), x: Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, i), more: M.Yes(Nat.is_lt(k, i)) -> Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k), b2: Bool, +e: {Nat.is_eq(k, i) == b2 : Bool}) -> Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k):
  match b2:
    case True{}:
      %A.eq_of_is_eq(i, k, same_way(k, i, e)) : Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, _)
      x
    case False{}:
      more(below(k, i, lt, e))

def line_pick(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, +ds: +List<+List<Nat>>, +rolls: +List<+List<Nat>>, +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, m: Nat, +k: Nat, lt: M.Yes(Nat.is_lt(k, m)), ls: Lines(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, m)) -> Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k):
  match m:
    case 0n:
      Empty.absurd(Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k), A.not_lt_zero(k, lt))
    case 1n++i:
      (x, more) = ls
      line_at(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, i, k, lt, x, l => line_pick(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, i, k, l, more), Nat.is_eq(k, i), {==})

# A line of the table is a round for every arrival and every draw.
def round_of(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, +ds: +List<+List<Nat>>, +rolls: +List<+List<Nat>>, +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +k: Nat, +v: C.Days(1n+q), line: Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k), one_of: Among(ds, X.dealt(ds, L.rolls_of(end_day(q, v))), rolls)) ->
    C.Went(st, pend, size, 1n+q, work, b, ss, k, v):
  (e, l1) = line
  (sound, l2) = l1
  (+has, low) = l2
  went(~st, ~pend, size, q, work, b, ss, k, v, ds, has,
    find(~st, ~pend, ds, X.dealt(ds, L.rolls_of(end_day(q, v))), ss, Q.play(q, ss, Q.Out{st(k), L.zero(), True{}}), size, work, b, k, rolls, steps(k), one_of, e, sound))

def calm_of(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, +ds: +List<+List<Nat>>, +rolls: +List<+List<Nat>>, +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +k: Nat, line: Line(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k)) -> M.Yes(C.low(pend(k), b)):
  (e, l1) = line
  (sound, l2) = l1
  (has, low) = l2
  low

# The first days, from one computation.
def dawn_of(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +h: Nat, +b: Nat, +ss: +List<L.Sort>, +x: X.Live, +v: C.Days(h), +j: Nat, +work: Nat, +gave: +List<Nat>, +zs: +List<Nat>,
  +e: {Q.play(h, ss, Q.Out{x, L.zero(), True{}}) == Q.Out{st(j), L.Tally{work, Nil{}, gave, True{}}, True{}} : Q.Out}, lt: M.Yes(Nat.is_lt(j, size)), nz: M.Yes(L.none(zs)),
  even: {L.plus(Nil{}, zs) == L.plus(gave, pend(j)) : +List<Nat>}) -> C.Dawn(st, pend, size, h, b, ss, x, v):
  +t = L.total(C.list(h, v), x, ss)
  +calm = {(%Equal.sym(Q.Out, Q.play(h, ss, Q.Out{x, L.zero(), True{}}), Q.Out{st(j), L.Tally{work, Nil{}, gave, True{}}, True{}}, e) : M.Yes(Q.calm_out(_)); {==}) : M.Yes(Q.calm_out(Q.play(h, ss, Q.Out{x, L.zero(), True{}})))}
  +f = {(%Q.quiet(h, ss, x, L.zero(), True{}, v, calm) : {_ == Q.Out{st(j), L.Tally{work, Nil{}, gave, True{}}, True{}} : Q.Out}; e) :
    {Q.Out{C.after(C.list(h, v), x), L.add(L.zero(), t), True{}} == Q.Out{st(j), L.Tally{work, Nil{}, gave, True{}}, True{}} : Q.Out}}
  (j, (work, (Nil{}, (gave, (zs, (lt, ((%f : {C.after(C.list(h, v), x) == Q.live_out(_) : X.Live}; {==}),
    ((%zero_out(t) : {_ == L.Tally{work, Nil{}, gave, True{}} : L.Tally}
      %f : {L.add(L.zero(), t) == Q.tally_out(_) : L.Tally}
      {==}), ((nz, even), {==})))))))))

# ---- All runs from the states of the table ----

def runs_short(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +ss: +List<L.Sort>,
  +g: Nat, +w: +List<L.Day>, +le: T.Le(L.days(w), 1n+g), +k: Nat, +lt: M.Yes(Nat.is_lt(k, size)), +a: Nat, +d: Nat, +n: Nat, +rate: T.Le(Nat.mul(a, 1n+q), Nat.mul(d, Nat.mul(n, work))),
  more: @+z:+List<L.Day> -> @+lz:T.Le(L.days(z), g) -> @+j:Nat -> @+lj:M.Yes(Nat.is_lt(j, size)) -> C.Fine(a, d, n, 1n+q, b, pend(j), L.days(z), L.total(z, st(j), ss)),
  +calm: M.Yes(C.low(pend(k), b)), +v: C.Days(1n+q), +z: +List<L.Day>, +short: T.Le(L.days(w), 1n+q), +e: {C.list(1n+q, v) == C.app(w, z) : +List<L.Day>}, r: C.Went(st, pend, size, 1n+q, work, b, ss, k, v)) ->
    C.Fine(a, d, n, 1n+q, b, pend(k), L.days(w), L.total(w, st(k), ss)):
  (j, r1) = r
  (+made, r2) = r1
  (+gave, r3) = r2
  (lj, r4) = r3
  (end, r5) = r4
  (+tot, r6) = r5
  (even, lm) = r6
  C.fine_short(a, d, n, 1n+q, b, pend(k), L.days(w), short, calm, L.total(w, st(k), ss), L.total(z, C.after(w, st(k)), ss), work, made, gave, lm,
    (%C.total_app(w, z, st(k), ss) : {_ == L.Tally{work, made, gave, True{}} : L.Tally}
      %e : {L.total(_, st(k), ss) == L.Tally{work, made, gave, True{}} : L.Tally}
      tot))

def runs_long(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +ss: +List<L.Sort>,
  +g: Nat, +w: +List<L.Day>, +le: T.Le(L.days(w), 1n+g), +k: Nat, +lt: M.Yes(Nat.is_lt(k, size)), +a: Nat, +d: Nat, +n: Nat, +rate: T.Le(Nat.mul(a, 1n+q), Nat.mul(d, Nat.mul(n, work))),
  more: @+z:+List<L.Day> -> @+lz:T.Le(L.days(z), g) -> @+j:Nat -> @+lj:M.Yes(Nat.is_lt(j, size)) -> C.Fine(a, d, n, 1n+q, b, pend(j), L.days(z), L.total(z, st(j), ss)),
  +v: C.Days(1n+q), +z: +List<L.Day>, +e: {w == C.app(C.list(1n+q, v), z) : +List<L.Day>}, r: C.Went(st, pend, size, 1n+q, work, b, ss, k, v)) ->
    C.Fine(a, d, n, 1n+q, b, pend(k), L.days(w), L.total(w, st(k), ss)):
  (+j, r1) = r
  (+made, r2) = r1
  (+gave, r3) = r2
  (+lj, r4) = r3
  (+end, r5) = r4
  (+tot, r6) = r5
  (+even, lm) = r6
  +lw = {(%C.days_list(1n+q, v) : {L.days(C.app(C.list(1n+q, v), z)) == Nat.add(_, L.days(z)) : Nat}
    C.days_app(C.list(1n+q, v), z)) : {L.days(C.app(C.list(1n+q, v), z)) == Nat.add(1n+q, L.days(z)) : Nat}}
  +shrink = {C.shorter(q, L.days(z), g, (%lw : T.Le(_, 1n+g); %e : T.Le(L.days(_), 1n+g); le)) : T.Le(L.days(z), g)}
  %Equal.sym(+List<L.Day>, w, C.app(C.list(1n+q, v), z), e) : C.Fine(a, d, n, 1n+q, b, pend(k), L.days(_), L.total(_, st(k), ss))
  %Equal.sym(Nat, L.days(C.app(C.list(1n+q, v), z)), Nat.add(1n+q, L.days(z)), lw) : C.Fine(a, d, n, 1n+q, b, pend(k), _, L.total(C.app(C.list(1n+q, v), z), st(k), ss))
  %Equal.sym(L.Tally, L.total(C.app(C.list(1n+q, v), z), st(k), ss), L.add(L.total(C.list(1n+q, v), st(k), ss), L.total(z, C.after(C.list(1n+q, v), st(k)), ss)), C.total_app(C.list(1n+q, v), z, st(k), ss)) :
    C.Fine(a, d, n, 1n+q, b, pend(k), Nat.add(1n+q, L.days(z)), _)
  %Equal.sym(L.Tally, L.total(C.list(1n+q, v), st(k), ss), L.Tally{work, made, gave, True{}}, tot) :
    C.Fine(a, d, n, 1n+q, b, pend(k), Nat.add(1n+q, L.days(z)), L.add(_, L.total(z, C.after(C.list(1n+q, v), st(k)), ss)))
  %Equal.sym(X.Live, C.after(C.list(1n+q, v), st(k)), st(j), end) :
    C.Fine(a, d, n, 1n+q, b, pend(k), Nat.add(1n+q, L.days(z)), L.add(L.Tally{work, made, gave, True{}}, L.total(z, _, ss)))
  C.fine_long(a, d, n, 1n+q, b, pend(k), pend(j), L.days(z), work, made, gave, L.total(z, st(j), ss), rate, even, more(z, shrink, j, lj))


def runs_cut(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, ~ds: +List<+List<Nat>>, ~rolls: +List<+List<Nat>>,
  ~among: @+rs:+List<Nat> -> Among(ds, X.dealt(ds, rs), rolls), +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +ls: Lines(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, size),
  +g: Nat, +w: +List<L.Day>, +le: T.Le(L.days(w), 1n+g), +k: Nat, +lt: M.Yes(Nat.is_lt(k, size)), +a: Nat, +d: Nat, +n: Nat, +rate: T.Le(Nat.mul(a, 1n+q), Nat.mul(d, Nat.mul(n, work))),
  more: @+z:+List<L.Day> -> @+lz:T.Le(L.days(z), g) -> @+j:Nat -> @+lj:M.Yes(Nat.is_lt(j, size)) -> C.Fine(a, d, n, 1n+q, b, pend(j), L.days(z), L.total(z, st(j), ss)),
  c: C.Cut(1n+q, w)) -> C.Fine(a, d, n, 1n+q, b, pend(k), L.days(w), L.total(w, st(k), ss)):
  match c:
    case Inl{x}:
      (+v, y) = x
      (+z, u) = y
      (+short, +e) = u
      +line = line_pick(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, size, k, lt, ls)
      runs_short(~st, ~pend, size, q, work, b, ss, g, w, le, k, lt, a, d, n, rate, more, calm_of(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k, line), v, z, short, e, round_of(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k, v, line, among(L.rolls_of(end_day(q, v)))))
    case Inr{x}:
      (+v, y) = x
      (+z, +e) = y
      runs_long(~st, ~pend, size, q, work, b, ss, g, w, le, k, lt, a, d, n, rate, more, v, z, e, round_of(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k, v, line_pick(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, size, k, lt, ls), among(L.rolls_of(end_day(q, v)))))

def runs(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, ~ds: +List<+List<Nat>>, ~rolls: +List<+List<Nat>>,
  ~among: @+rs:+List<Nat> -> Among(ds, X.dealt(ds, rs), rolls), +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +ls: Lines(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, size),
  f: Nat, +w: +List<L.Day>, +le: T.Le(L.days(w), f), +k: Nat, +lt: M.Yes(Nat.is_lt(k, size)), +a: Nat, +d: Nat, +n: Nat, +rate: T.Le(Nat.mul(a, 1n+q), Nat.mul(d, Nat.mul(n, work)))) -> C.Fine(a, d, n, 1n+q, b, pend(k), L.days(w), L.total(w, st(k), ss)):
  match f:
    case 0n:
      match w:
        case Nil{}:
          C.fine_nil(a, d, n, 1n+q, b, pend(k), calm_of(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, k, line_pick(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, size, k, lt, ls)))
        case Con{x, r}:
          Empty.absurd(C.Fine(a, d, n, 1n+q, b, pend(k), L.days(x <> r), L.total(x <> r, st(k), ss)), A.false_true(le))
    case 1n++g:
      runs_cut(~st, ~pend, ~steps, ~ds, ~rolls, ~among, ss, size, q, work, b, ls, g, w, le, k, lt, a, d, n, rate, +z => +lz => +j => +lj => runs(~st, ~pend, ~steps, ~ds, ~rolls, ~among, ss, size, q, work, b, ls, g, z, lz, j, lj, a, d, n, rate), C.cut(1n+q, w))

# ---- From the start ----

def dawn_short(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +b: Nat, +ss: +List<L.Sort>, +p: Nat, +h: Nat, +x: X.Live, +w: +List<L.Day>, +a: Nat, +d: Nat, +n: Nat,
  +v: C.Days(h), +z: +List<L.Day>, +short: T.Le(L.days(w), h), +e: {C.list(h, v) == C.app(w, z) : +List<L.Day>}, r: C.Dawn(st, pend, size, h, b, ss, x, v)) ->
    C.Late(a, d, n, C.lag(a, p, h, b), L.days(w), L.total(w, x, ss)):
  (j, r0) = r
  (+work, r1) = r0
  (+made, r2) = r1
  (+gave, r2z) = r2
  (zs, r3) = r2z
  (lj, r4) = r3
  (end, r5) = r4
  (+tot, r6) = r5
  (even, lm) = r6
  C.late_short(a, d, n, p, h, b, L.days(w), L.total(w, x, ss),
    C.fine_short(a, d, n, h, b, Nil{}, L.days(w), short, {==}, L.total(w, x, ss), L.total(z, C.after(w, x), ss), work, made, gave, lm,
      (%C.total_app(w, z, x, ss) : {_ == L.Tally{work, made, gave, True{}} : L.Tally}
        %e : {L.total(_, x, ss) == L.Tally{work, made, gave, True{}} : L.Tally}
        tot)))

def dawn_long(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +b: Nat, +ss: +List<L.Sort>, +p: Nat, +h: Nat, +x: X.Live, +w: +List<L.Day>, +a: Nat, +d: Nat, +n: Nat,
  more: @+z:+List<L.Day> -> @+j:Nat -> @+lj:M.Yes(Nat.is_lt(j, size)) -> C.Fine(a, d, n, p, b, pend(j), L.days(z), L.total(z, st(j), ss)),
  +v: C.Days(h), +z: +List<L.Day>, +e: {w == C.app(C.list(h, v), z) : +List<L.Day>}, r: C.Dawn(st, pend, size, h, b, ss, x, v)) ->
    C.Late(a, d, n, C.lag(a, p, h, b), L.days(w), L.total(w, x, ss)):
  (+j, r0) = r
  (+work, r1) = r0
  (+made, r2) = r1
  (+gave, r2z) = r2
  (+zs, r3) = r2z
  (+lj, r4) = r3
  (+end, r5) = r4
  (+tot, r6) = r5
  (nzeven, lm) = r6
  (nz, even) = nzeven
  %Equal.sym(+List<L.Day>, w, C.app(C.list(h, v), z), e) : C.Late(a, d, n, C.lag(a, p, h, b), L.days(_), L.total(_, x, ss))
  %Equal.sym(Nat, L.days(C.app(C.list(h, v), z)), Nat.add(h, L.days(z)), (%C.days_list(h, v) : {L.days(C.app(C.list(h, v), z)) == Nat.add(_, L.days(z)) : Nat}; C.days_app(C.list(h, v), z))) :
    C.Late(a, d, n, C.lag(a, p, h, b), _, L.total(C.app(C.list(h, v), z), x, ss))
  %Equal.sym(L.Tally, L.total(C.app(C.list(h, v), z), x, ss), L.add(L.total(C.list(h, v), x, ss), L.total(z, C.after(C.list(h, v), x), ss)), C.total_app(C.list(h, v), z, x, ss)) :
    C.Late(a, d, n, C.lag(a, p, h, b), Nat.add(h, L.days(z)), _)
  %Equal.sym(L.Tally, L.total(C.list(h, v), x, ss), L.Tally{work, made, gave, True{}}, tot) :
    C.Late(a, d, n, C.lag(a, p, h, b), Nat.add(h, L.days(z)), L.add(_, L.total(z, C.after(C.list(h, v), x), ss)))
  %Equal.sym(X.Live, C.after(C.list(h, v), x), st(j), end) :
    C.Late(a, d, n, C.lag(a, p, h, b), Nat.add(h, L.days(z)), L.add(L.Tally{work, made, gave, True{}}, L.total(z, _, ss)))
  C.late_long(a, d, n, p, h, b, pend(j), L.days(z), work, made, gave, L.total(z, st(j), ss), zs, nz, even, more(z, j, lj))

def dawn_cut(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, +size: Nat, +b: Nat, +ss: +List<L.Sort>, +p: Nat, +h: Nat, +x: X.Live, +w: +List<L.Day>, +a: Nat, +d: Nat, +n: Nat,
  more: @+z:+List<L.Day> -> @+j:Nat -> @+lj:M.Yes(Nat.is_lt(j, size)) -> C.Fine(a, d, n, p, b, pend(j), L.days(z), L.total(z, st(j), ss)),
  first: @+v:C.Days(h) -> C.Dawn(st, pend, size, h, b, ss, x, v), c: C.Cut(h, w)) -> C.Late(a, d, n, C.lag(a, p, h, b), L.days(w), L.total(w, x, ss)):
  match c:
    case Inl{y}:
      (+v, u) = y
      (+z, s) = u
      (+short, +e) = s
      dawn_short(~st, ~pend, size, b, ss, p, h, x, w, a, d, n, v, z, short, e, first(v))
    case Inr{y}:
      (+v, u) = y
      (+z, +e) = u
      dawn_long(~st, ~pend, size, b, ss, p, h, x, w, a, d, n, more, v, z, e, first(v))

# What the table is good for. st: the states, size of them. A round is 1n+q days with work
# ticks of work. pend: what is on its way. first: the way from the start x into the table.
def steady(~st: Nat -> X.Live, ~pend: Nat -> +List<Nat>, ~steps: Nat -> +List<Step>, ~ds: +List<+List<Nat>>, ~rolls: +List<+List<Nat>>,
  ~among: @+rs:+List<Nat> -> Among(ds, X.dealt(ds, rs), rolls), +ss: +List<L.Sort>, +size: Nat, +q: Nat, +work: Nat, +b: Nat, +ls: Lines(~st, ~pend, ~steps, ds, rolls, ss, size, q, work, b, size),
  +h: Nat, +x: X.Live, first: @+v:C.Days(h) -> C.Dawn(st, pend, size, h, b, ss, x, v), +r: R.Rate, +n: Nat, +rate: T.Le(Nat.mul(R.num(r), 1n+q), Nat.mul(R.den(r), Nat.mul(n, work))), +w: +List<L.Day>) ->
    L.Behind(r, n, C.lag(R.num(r), 1n+q, h, b), w, L.total(w, x, ss)):
  C.behind(r, n, C.lag(R.num(r), 1n+q, h, b), w, L.total(w, x, ss),
    dawn_cut(~st, ~pend, size, b, ss, 1n+q, h, x, w, R.num(r), R.den(r), n,
      +z => +j => +lj => runs(~st, ~pend, ~steps, ~ds, ~rolls, ~among, ss, size, q, work, b, ls, L.days(z), z, A.le_refl(L.days(z)), j, lj, R.num(r), R.den(r), n, rate),
      first, C.cut(h, w)))

# ---- The smallest use ----

# One use of the templates above, on the print of nothing.
def bare_steps(k: Nat) -> +List<Step>:
  [Step{0n, Nil{}, Nil{}}]

def no_draws() -> +List<+List<Nat>>:
  Nil{}

def one_roll() -> +List<+List<Nat>>:
  [Nil{}]

def bare_among(+rs: +List<Nat>) -> Among(no_draws(), X.dealt(no_draws(), rs), one_roll()):
  Inl{{==}}

def bare_lines() -> Lines(~C.bare_at, ~C.nothing, ~bare_steps, no_draws(), one_roll(), C.no_sorts(), 1n, 19n, 0n, 0n, 1n):
  (({==}, ((({==}, ({==}, {==})), Unit{}), ({==}, {==}))), Unit{})

def bare_dawn(+v: C.Days(20n)) -> C.Dawn(C.bare_at, C.nothing, 1n, 20n, 0n, C.no_sorts(), C.bare(), v):
  dawn_of(~C.bare_at, ~C.nothing, 1n, 20n, 0n, C.no_sorts(), C.bare(), v, 0n, 0n, Nil{}, Nil{}, {==}, {==}, {==}, {==})

law bare_steady:
  for +w: +List<L.Day>
  L.Behind(R.Rate{0n, 0n}, 1n, 0n, w, L.total(w, C.bare(), C.no_sorts()))

def bare_steady(w):
  steady(~C.bare_at, ~C.nothing, ~bare_steps, ~no_draws(), ~one_roll(), ~bare_among, C.no_sorts(), 1n, 19n, 0n, 0n, bare_lines(), 20n, C.bare(), +v => bare_dawn(v), R.Rate{0n, 0n}, 1n, {==}, w)
