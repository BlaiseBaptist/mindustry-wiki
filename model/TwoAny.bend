import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./RowRuns.bend as Row
import ./Table.bend as Tb
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The 2x6 of cost 127 (k = 2) keeps up for every pattern of arrivals that keeps
# the guarantee: two_any. TwoRuns.bend proves it for steady supplies, and its
# tick (go_ok) is used here as it stands.
#
# The idea. Say an inlet guarantees n / d of an item a tick, w whole items wait
# and it owes g (AnySupply.owed). Count its backlog as d w + g. In a tick with
# any arrivals this count grows by n or more: by n if the debt goes on, by more
# if an early item wipes it out. So a tick with any arrivals is a tick of a
# steady supply of some rate k / d with k >= n (Pick), a new one for each tick,
# and the old proof asks nothing else of a supply. The one case to rule out is a
# late item that is forgiven since the inlet is full: a full inlet owes nothing.

# ---- A run with its arrivals, as one machine ----

# w: the arrivals still to come. After the last one both inlets bring an item
# in every tick; no count below looks that far.
type Ride is Data:
  Ride{w: +List<S.Haul>, m: B.Plant, s: B.State}

def both_come() -> S.Haul:
  S.Haul{[True{}, True{}]}

def haul(w: +List<S.Haul>) -> S.Haul:
  match w:
    case Nil{}:
      both_come()
    case Con{h, r}:
      h

def later(w: +List<S.Haul>) -> +List<S.Haul>:
  match w:
    case Nil{}:
      Nil{}
    case Con{h, r}:
      r

# The print with what comes in this tick.
def now(x: Ride) -> B.Live:
  match x:
    case Ride{w, m, s}:
      S.fed(m, haul(w), s)

def next(x: Ride) -> Ride:
  match x:
    case Ride{+w, +m, +s}:
      Ride{later(w), m, S.after(m, haul(w), s)}

def made_gained(~out: B.Live -> Nat, w: +List<S.Haul>, +m: B.Plant, +s: B.State) ->
    {C.made(~Ride, ~next, ~(x => out(now(x))), S.ticks(w), Ride{w, m, s}) == S.gained(~out, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(out(S.fed(m, h, s)), z),
        C.made(~Ride, ~next, ~(x => out(now(x))), S.ticks(r), Ride{r, m, S.after(m, h, s)}), S.gained(~out, r, m, S.after(m, h, s)),
        made_gained(~out, r, m, S.after(m, h, s)))

# ---- One inlet: a steady rate that does the same in this tick ----

def is_clash(-X: Type, e: {False{} == True{} : Bool}) -> X:
  Empty.absurd(X, M.clash(e))

# A full inlet owes nothing.
def Full(+w: Nat, +g: Nat) -> Data:
  Either<&2, &2, T.Le(w, 4n), {g == 0n : Nat}>

def Pick(+n: Nat, +p: Nat, +b: Bool, +g: Nat, +full: Bool) -> Data:
  Sigma<&2, &2, Nat, +k => M.Both({Nat.is_le(1n+p, Nat.add(k, g)) == b : Bool}, M.Both(T.Le(k, 1n+p), M.Both(T.Le(n, k),
    {S.owed(full, R.Rate{k, p}, Nat.is_le(1n+p, Nat.add(k, g)), g) == S.owed(full, R.Rate{n, p}, b, g) : Nat})))>

def sub_self(a: Nat) -> {Nat.sub(a, a) == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      sub_self(p)

def early_owes(full: Bool, +n: Nat, +p: Nat, +g: Nat, +k: Nat, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == False{} : Bool}, +e: {Nat.add(k, g) == 1n+p : Nat}) ->
    {S.owed(full, R.Rate{k, p}, True{}, g) == S.owed(full, R.Rate{n, p}, True{}, g) : Nat}:
  match full:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Nat, Nat.sub(Nat.add(n, g), 1n+p), 0n, S.sub_none(Nat.add(n, g), 1n+p, ce)) : {Nat.sub(Nat.add(k, g), 1n+p) == _ : Nat}
      %Equal.sym(Nat, Nat.add(k, g), 1n+p, e) : {Nat.sub(_, 1n+p) == 0n : Nat}
      sub_self(p)

# An item is due and none comes: only where the inlet is full, and then it owes nothing.
def late_never(full: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +fe: {S.is_five(v) == full : Bool}, +hn: T.Le(n, p), +f: Full(w, g), +grow: T.Le(v, w),
  +ok: T.Le(S.owed(full, R.Rate{n, p}, False{}, g), p), +ce: T.Le(1n+p, Nat.add(n, g))) -> Empty:
  match full f:
    case False{} f:
      M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.V{0n}, T.V{1n}}}], [n, g, p], (ok, (ce, Unit{})), {==}))
    case True{} Inl{+low}:
      M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{5n}, T.V{0n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.K{4n}}], [v, w], (fe, (grow, (low, Unit{}))), {==}))
    case True{} Inr{+z}:
      M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.V{0n}, T.V{2n}}], [n, g, p],
        (A.le_of_eq(g, 0n, z), (ce, (hn, Unit{}))), {==}))

def pick.at(c: Bool, b: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}, +hn: T.Le(n, p), +hg: T.Le(g, p), +f: Full(w, g),
  +grow: T.Le(v, Nat.add(M.ones(b), w)), +ok: T.Le(S.owed(S.is_five(v), R.Rate{n, p}, b, g), p)) -> Pick(n, p, b, g, S.is_five(v)):
  match c b:
    case True{} True{}:
      (n, (ce, (A.le_trans(n, p, 1n+p, hn, A.le_succ(p)), (A.le_refl(n),
        (%Equal.sym(Bool, Nat.is_le(1n+p, Nat.add(n, g)), True{}, ce) : {S.owed(S.is_five(v), R.Rate{n, p}, _, g) == S.owed(S.is_five(v), R.Rate{n, p}, True{}, g) : Nat}; {==})))))
    case False{} False{}:
      (n, (ce, (A.le_trans(n, p, 1n+p, hn, A.le_succ(p)), (A.le_refl(n),
        (%Equal.sym(Bool, Nat.is_le(1n+p, Nat.add(n, g)), False{}, ce) : {S.owed(S.is_five(v), R.Rate{n, p}, _, g) == S.owed(S.is_five(v), R.Rate{n, p}, False{}, g) : Nat}; {==})))))
    case True{} False{}:
      Empty.absurd(Pick(n, p, False{}, g, S.is_five(v)), late_never(S.is_five(v), n, p, g, w, v, {==}, hn, f, grow, ok, ce))
    case False{} True{}:
      +k = {Nat.sub(1n+p, g) : Nat}
      +e0 = {A.add_sub_of_le(g, 1n+p, A.le_trans(g, p, 1n+p, hg, A.le_succ(p))) : {Nat.add(g, k) == 1n+p : Nat}}
      +e = {Equal.trans(Nat, Nat.add(k, g), Nat.add(g, k), 1n+p, A.add_comm(k, g), e0) : {Nat.add(k, g) == 1n+p : Nat}}
      +le = {A.le_of_eq(Nat.add(k, g), 1n+p, e) : T.Le(Nat.add(k, g), 1n+p)}
      +ge = {A.le_of_eq(1n+p, Nat.add(k, g), Equal.sym(Nat, Nat.add(k, g), 1n+p, e)) : T.Le(1n+p, Nat.add(k, g))}
      +lt = {A.lt_le(Nat.add(n, g), 1n+p, A.lt_of_le_false(1n+p, Nat.add(n, g), ce)) : T.Le(Nat.add(n, g), 1n+p)}
      (k, (ge, (T.lin(T.Claim{T.V{0n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [k, g, 1n+p], (le, Unit{}), {==}),
        (T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [n, k, g, 1n+p], (lt, (ge, Unit{})), {==}),
          (%Equal.sym(Bool, Nat.is_le(1n+p, Nat.add(k, g)), True{}, ge) : {S.owed(S.is_five(v), R.Rate{k, p}, _, g) == S.owed(S.is_five(v), R.Rate{n, p}, True{}, g) : Nat};
            early_owes(S.is_five(v), n, p, g, k, ce, e))))))

# v: the whole items that wait after the tick; b: whether one came in it.
def pick(+b: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +hn: T.Le(n, p), +hg: T.Le(g, p), +f: Full(w, g),
  +grow: T.Le(v, Nat.add(M.ones(b), w)), +ok: T.Le(S.owed(S.is_five(v), R.Rate{n, p}, b, g), p)) -> Pick(n, p, b, g, S.is_five(v)):
  pick.at(Nat.is_le(1n+p, Nat.add(n, g)), b, n, p, g, w, v, {==}, hn, hg, f, grow, ok)

# Where an item comes in every tick the debt stays small.
def come_owes.at(c: Bool, +n: Nat, +p: Nat, +g: Nat, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}, +hn: T.Le(n, p), +hg: T.Le(g, p)) -> T.Le(Nat.sub(Nat.add(n, g), 1n+p), p):
  match c:
    case True{}:
      +u = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{3n}, T.V{1n}}], [u, p, n, g],
        (A.le_of_eq(Nat.add(1n+p, u), Nat.add(n, g), A.add_sub_of_le(1n+p, Nat.add(n, g), ce)), (hn, (hg, Unit{}))), {==})
    case False{}:
      %Equal.sym(Nat, Nat.sub(Nat.add(n, g), 1n+p), 0n, S.sub_none(Nat.add(n, g), 1n+p, ce)) : T.Le(_, p)
      A.zero_le(p)

def come_owes(full: Bool, +n: Nat, +p: Nat, +g: Nat, +hn: T.Le(n, p), +hg: T.Le(g, p)) -> T.Le(S.owed(full, R.Rate{n, p}, True{}, g), p):
  match full:
    case True{}:
      A.zero_le(p)
    case False{}:
      come_owes.at(Nat.is_le(1n+p, Nat.add(n, g)), n, p, g, {==}, hn, hg)

# What an inlet keeps between two ticks. full: five items or more wait.
def Kept(+n: Nat, +p: Nat, +w: Nat, +g: Nat, +log: +List<S.Seen>) -> Data:
  M.Both(T.Le(g, p), M.Both(Full(w, g), M.Yes(S.settles(log, R.Rate{n, p}, g))))

def full_after(c: Bool, +v: Nat, +n: Nat, +p: Nat, +b: Bool, +g: Nat, +e: {S.is_five(v) == c : Bool}) -> Full(v, S.owed(c, R.Rate{n, p}, b, g)):
  match c:
    case True{}:
      Inr{{==}}
    case False{}:
      Inl{T.lin(T.Claim{T.V{0n}, T.K{4n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}], [v], (A.succ_le_of_lt(v, 5n, A.lt_of_le_false(5n, v, e)), Unit{}), {==})}

# y: what is owed after the tick, by the steady rate k / d of Pick.
def kept_after(+n: Nat, +p: Nat, +k: Nat, +b: Bool, +g: Nat, +v: Nat, +y: Nat, +log: +List<S.Seen>,
  +ey: {y == S.owed(S.is_five(v), R.Rate{k, p}, Nat.is_le(1n+p, Nat.add(k, g)), g) : Nat},
  +same: {S.owed(S.is_five(v), R.Rate{k, p}, Nat.is_le(1n+p, Nat.add(k, g)), g) == S.owed(S.is_five(v), R.Rate{n, p}, b, g) : Nat},
  +ok: T.Le(S.owed(S.is_five(v), R.Rate{n, p}, b, g), p), +more: M.Yes(S.settles(log, R.Rate{n, p}, S.owed(S.is_five(v), R.Rate{n, p}, b, g)))) -> Kept(n, p, v, y, log):
  +o = {S.owed(S.is_five(v), R.Rate{n, p}, b, g) : Nat}
  %Equal.sym(Nat, y, o, Equal.trans(Nat, y, S.owed(S.is_five(v), R.Rate{k, p}, Nat.is_le(1n+p, Nat.add(k, g)), g), o, ey, same)) : Kept(n, p, v, _, log)
  (ok, (full_after(S.is_five(v), v, n, p, b, g, {==}), more))

# ---- Two feeds, and what comes in a tick ----

def bit1(h: S.Haul) -> Bool:
  S.nth_bool(S.brings_of(h), 0n)

def bit2(h: S.Haul) -> Bool:
  S.nth_bool(S.brings_of(h), 1n)

# The print's plant, and the plant with one item or none.
def plant(+t: M.Timing, +e1: Bool, +e2: Bool, +c: R.Rate, +s: R.Rate) -> B.Plant:
  B.Plant{Two.parts(Two.gain_of(t), Two.full_of(t), e1, e2), Two.feeds2(c, s)}

def bare_plant(+t: M.Timing, +e1: Bool, +e2: Bool, +b1: Bool, +b2: Bool) -> B.Plant:
  plant(t, e1, e2, R.Rate{M.ones(b1), 0n}, R.Rate{M.ones(b2), 0n})

def fed_is(h: S.Haul, +t: M.Timing, +e1: Bool, +e2: Bool, +c: R.Rate, +d: R.Rate, +s: B.State) ->
    {B.Live{bare_plant(t, e1, e2, bit1(h), bit2(h)), s} == S.fed(plant(t, e1, e2, c, d), h, s) : B.Live}:
  match h:
    case S.Haul{Nil{}}:
      {==}
    case S.Haul{Con{b, Nil{}}}:
      {==}
    case S.Haul{Con{b, Con{b2, r}}}:
      {==}

def nth_first(xs: +List<Nat>) -> {P.head0(xs) == S.nth_nat(xs, 0n) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, r}:
      {==}

def nth_second(xs: +List<Nat>) -> {P.head0(P.tail0(xs)) == S.nth_nat(xs, 1n) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, Nil{}}:
      {==}
    case Con{x, Con{y, r}}:
      {==}

# No backlog grows by more than what came.
def Grown(+b1: Bool, +b2: Bool, +w1: Nat, +w2: Nat, +xs: +List<Nat>) -> Data:
  M.Both(T.Le(S.nth_nat(xs, 0n), Nat.add(M.ones(b1), w1)), T.Le(S.nth_nat(xs, 1n), Nat.add(M.ones(b2), w2)))

def grown_took(+k: B.Plant, r: B.After, +b1: Bool, +b2: Bool, +w1: Nat, +w2: Nat, +h: H.Took(r, R.Rate{M.ones(b1), 0n}, R.Rate{M.ones(b2), 0n}, w1, w2)) ->
    Grown(b1, b2, w1, w2, S.levels_of(B.live_state(B.after(k, r)))):
  match r:
    case B.After{B.State{cells, order, +levels, clock, warm, fault}, M.Report{silicon, +coal, +sand}}:
      (+a, +b) = h
      (%nth_first(levels) : T.Le(_, Nat.add(M.ones(b1), w1));
         T.lin(T.Claim{T.V{1n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [Nat.mul(coal, 1n), P.head0(levels), Nat.add(M.ones(b1), w1)], (a, Unit{}), {==}),
       (%nth_second(levels) : T.Le(_, Nat.add(M.ones(b2), w2));
         T.lin(T.Claim{T.V{1n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [Nat.mul(sand, 1n), P.head0(P.tail0(levels)), Nat.add(M.ones(b2), w2)], (b, Unit{}), {==})))

def level1(s: B.State, +w1: Nat, +w2: Nat, +e: {S.levels_of(s) == [w1, w2] : +List<Nat>}) -> {H.coal_level(s) == w1 : Nat}:
  match s:
    case B.State{cells, order, +levels, clock, warm, fault}:
      Equal.cong(+List<Nat>, Nat, z => P.head0(z), levels, [w1, w2], e)

def level2(s: B.State, +w1: Nat, +w2: Nat, +e: {S.levels_of(s) == [w1, w2] : +List<Nat>}) -> {H.sand_level(s) == w2 : Nat}:
  match s:
    case B.State{cells, order, +levels, clock, warm, fault}:
      Equal.cong(+List<Nat>, Nat, z => P.head0(P.tail0(z)), levels, [w1, w2], e)

def grown(+t: M.Timing, +e1: Bool, +e2: Bool, +b1: Bool, +b2: Bool, +s: B.State, +w1: Nat, +w2: Nat, +e: {S.levels_of(s) == [w1, w2] : +List<Nat>}) ->
    Grown(b1, b2, w1, w2, S.levels_of(B.live_state(B.step(B.Live{bare_plant(t, e1, e2, b1, b2), s})))):
  +ps = Two.parts(Two.gain_of(t), Two.full_of(t), e1, e2)
  +r1 = {R.Rate{M.ones(b1), 0n} : R.Rate}
  +r2 = {R.Rate{M.ones(b2), 0n} : R.Rate}
  +k = bare_plant(t, e1, e2, b1, b2)
  +x = {level1(s, w1, w2, e) : {H.coal_level(s) == w1 : Nat}}
  +y = {level2(s, w1, w2, e) : {H.sand_level(s) == w2 : Nat}}
  grown_took(k, B.tick(k, s), b1, b2, w1, w2,
    (%x : H.Took(B.tick(k, s), r1, r2, _, w2); %y : H.Took(B.tick(k, s), r1, r2, H.coal_level(s), _);
      H.tick_took(ps, Some{6n}, Game.East{}, 8n, r1, Some{7n}, Game.East{}, 9n, r2, s)))

# ---- The tick at the rates k1 / d1 and k2 / d2, against the tick with its arrivals ----

# z: the print with what comes in this tick. j1, j2: the marks after it.
def Met(+m: B.Plant, +k1: Nat, +p1: Nat, +k2: Nat, +p2: Nat, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +s: B.State, +z: B.Live, +v1: Nat, +y1: Nat, +v2: Nat, +y2: Nat) -> Data:
  M.Both({y1 == S.owed(S.is_five(v1), R.Rate{k1, p1}, Nat.is_le(1n+p1, Nat.add(k1, g1)), g1) : Nat},
    M.Both({y2 == S.owed(S.is_five(v2), R.Rate{k2, p2}, Nat.is_le(1n+p2, Nat.add(k2, g2)), g2) : Nat},
      M.Both({B.step(B.Live{m, S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)])}) ==
          B.Live{m, S.leveled(B.live_state(B.step(z)), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)])} : B.Live},
        M.Both({S.levels_of(B.live_state(B.step(z))) == [v1, v2] : +List<Nat>},
          S.Alike(B.Live{m, S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)])}, z)))))

def Meets(+m: B.Plant, +k1: Nat, +p1: Nat, +k2: Nat, +p2: Nat, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +s: B.State, +z: B.Live) -> Data:
  Sigma<&2, &2, Nat, +v1 => Sigma<&2, &2, Nat, +y1 => Sigma<&2, &2, Nat, +v2 => Sigma<&2, &2, Nat, +y2 => Met(m, k1, p1, k2, p2, w1, g1, w2, g2, s, z, v1, y1, v2, y2)>>>>

def met_marks(js: +List<S.Mark>, +t: M.Timing, +e1: Bool, +e2: Bool, +k1: Nat, +p1: Nat, +k2: Nat, +p2: Nat, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +s: B.State,
  +h: S.NextBy(Two.parts(Two.gain_of(t), Two.full_of(t), e1, e2), Two.feeds2(R.Rate{k1, p1}, R.Rate{k2, p2}), [S.Mark{w1, g1}, S.Mark{w2, g2}], s, js)) ->
    Meets(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, B.Live{bare_plant(t, e1, e2, Nat.is_le(1n+p1, Nat.add(k1, g1)), Nat.is_le(1n+p2, Nat.add(k2, g2))), s}):
  match js:
    case Nil{}:
      (a, r) = h
      Empty.absurd(Meets(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, B.Live{bare_plant(t, e1, e2, Nat.is_le(1n+p1, Nat.add(k1, g1)), Nat.is_le(1n+p2, Nat.add(k2, g2))), s}), a)
    case Con{j, Nil{}}:
      (a, r) = h
      (b, c) = a
      Empty.absurd(Meets(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, B.Live{bare_plant(t, e1, e2, Nat.is_le(1n+p1, Nat.add(k1, g1)), Nat.is_le(1n+p2, Nat.add(k2, g2))), s}), c)
    case Con{S.Mark{+v1, +y1}, Con{S.Mark{+v2, +y2}, Nil{}}}:
      (a, r1) = h
      (tu, r2) = r1
      (t1, u1) = tu
      (t2, u2) = u1
      (e, r3) = r2
      (l, al) = r3
      (v1, (y1, (v2, (y2, (t1, (t2, (e, (l, al))))))))
    case Con{j, Con{i, Con{o, r}}}:
      (a, r1) = h
      (b, c) = a
      (d, x) = c
      Empty.absurd(Meets(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, B.Live{bare_plant(t, e1, e2, Nat.is_le(1n+p1, Nat.add(k1, g1)), Nat.is_le(1n+p2, Nat.add(k2, g2))), s}), x)

def meets_by(+t: M.Timing, +e1: Bool, +e2: Bool, +k1: Nat, +p1: Nat, +k2: Nat, +p2: Nat, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +s: B.State,
  h: S.Next(Two.parts(Two.gain_of(t), Two.full_of(t), e1, e2), Two.feeds2(R.Rate{k1, p1}, R.Rate{k2, p2}), [S.Mark{w1, g1}, S.Mark{w2, g2}], s)) ->
    Meets(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, B.Live{bare_plant(t, e1, e2, Nat.is_le(1n+p1, Nat.add(k1, g1)), Nat.is_le(1n+p2, Nat.add(k2, g2))), s}):
  (js, n) = h
  met_marks(js, t, e1, e2, k1, p1, k2, p2, w1, g1, w2, g2, s, n)

def meets(+t: M.Timing, +e1: Bool, +e2: Bool, +k1: Nat, +p1: Nat, +k2: Nat, +p2: Nat, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +s: B.State, +b1: Bool, +b2: Bool, +z: B.Live,
  +top1: T.Le(k1, 1n+p1), +low1: T.Le(g1, p1), +top2: T.Le(k2, 1n+p2), +low2: T.Le(g2, p2), +lv: {S.levels_of(s) == [w1, w2] : +List<Nat>},
  +c1: {Nat.is_le(1n+p1, Nat.add(k1, g1)) == b1 : Bool}, +c2: {Nat.is_le(1n+p2, Nat.add(k2, g2)) == b2 : Bool}, +ez: {B.Live{bare_plant(t, e1, e2, b1, b2), s} == z : B.Live}) ->
    Meets(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, z):
  +m = plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2})
  +ps = Two.parts(Two.gain_of(t), Two.full_of(t), e1, e2)
  +fs = Two.feeds2(R.Rate{k1, p1}, R.Rate{k2, p2})
  +ks = {[S.Mark{w1, g1}, S.Mark{w2, g2}] : +List<S.Mark>}
  %ez : Meets(m, k1, p1, k2, p2, w1, g1, w2, g2, s, _)
  %c1 : Meets(m, k1, p1, k2, p2, w1, g1, w2, g2, s, B.Live{bare_plant(t, e1, e2, _, b2), s})
  %c2 : Meets(m, k1, p1, k2, p2, w1, g1, w2, g2, s, B.Live{bare_plant(t, e1, e2, Nat.is_le(1n+p1, Nat.add(k1, g1)), _), s})
  meets_by(t, e1, e2, k1, p1, k2, p2, w1, g1, w2, g2, s,
    S.next_same(ps, fs, ks, s, lv, S.tick_same(ps, fs, ks,
      ((A.covers_of_le(k1, 1n+p1, top1), A.covers_of_le(g1, p1, low1)), ((A.covers_of_le(k2, 1n+p2, top2), A.covers_of_le(g2, p2, low2)), Unit{})), s)))

# ---- The old invariant asks nothing of a supply but that it is enough ----

def state_rates(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +k1: Nat, +k2: Nat, +c1: Nat, +c2: Nat, +tt: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat, u: Two.U,
  +h: Two.State(t, m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, c1, c2, tt, ec, es, gc, gs, u)) -> Two.State(t, m, l, R.Rate{k1, p1}, R.Rate{k2, p2}, c1, c2, tt, ec, es, gc, gs, u):
  match u:
    case Two.U{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h2}, m1, q1, t1, m2, q2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, order, v1, v2, clock, warm, fault}:
      h

def aimed_rates(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +k1: Nat, +k2: Nat, +e1: Bool, +e2: Bool, far: Two.Far, +u: Two.U, +use1: T.Le(Nat.mul(l, 1n+p1), Nat.mul(Nat.mul(40n, m), k1)), +use2: T.Le(Nat.mul(l, 1n+p2), Nat.mul(Nat.mul(20n, m), k2)),
  +h: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u})) -> Two.aimed(t, Two.Aim{m, l, R.Rate{k1, p1}, R.Rate{k2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u}):
  match far:
    case Two.Far{+c1, +c2, +tt, +ec, +es, +gc, +gs}:
      (a, r1) = h
      (one, r2) = r1
      (hl, r3) = r2
      (x, r4) = r3
      (y, st) = r4
      ({==}, (one, (hl, (use1, (use2, state_rates(t, m, l, n1, p1, n2, p2, k1, k2, c1, c2, tt, ec, es, gc, gs, u, st))))))

def use_coal(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, far: Two.Far, +u: Two.U, +h: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u})) -> T.Le(Nat.mul(l, 1n+p1), Nat.mul(Nat.mul(40n, m), n1)):
  match far:
    case Two.Far{+c1, +c2, +tt, +ec, +es, +gc, +gs}:
      (a, r1) = h
      (one, r2) = r1
      (hl, r3) = r2
      (x, r4) = r3
      x

def use_sand(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, far: Two.Far, +u: Two.U, +h: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u})) -> T.Le(Nat.mul(l, 1n+p2), Nat.mul(Nat.mul(20n, m), n2)):
  match far:
    case Two.Far{+c1, +c2, +tt, +ec, +es, +gc, +gs}:
      (a, r1) = h
      (one, r2) = r1
      (hl, r3) = r2
      (x, r4) = r3
      (y, st) = r4
      y

def more_use(+a: Nat, +c: Nat, +n: Nat, +k: Nat, +le: T.Le(n, k), +h: T.Le(a, Nat.mul(c, n))) -> T.Le(a, Nat.mul(c, k)):
  A.le_trans(a, Nat.mul(c, n), Nat.mul(c, k), h, Two.mul_up(c, n, k, le))

# What a tick shows, said of the guaranteed rates. h, v: far and u after it.
def Shown(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +u: Two.U, +h: Two.Far, +v: Two.U, +w: Nat, +si: Nat) -> Data:
  M.Both(Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, h, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, v}), M.Both(Two.Lined(Two.coal_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}), Two.coal_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, h, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, v}), l, Nat.mul(m, w), Nat.mul(m, 799n)),
    M.Both(Two.Lined(Two.sand_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}), Two.sand_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, h, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, v}), l, Nat.mul(m, w), Nat.mul(m, 459n)),
      M.Both(Two.Cause(l, Nat.mul(m, w), Two.coal_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, h, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, v}), Nat.mul(m, 799n), Two.sand_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, h, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, v}), Nat.mul(m, 459n)),
        Two.Nom(t, T.Le(Nat.add(w, Two.done_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u})), Nat.add(Nat.mul(40n, si), Two.done_at(Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, h, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, v}))))))))

def shown(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +k1: Nat, +k2: Nat, +e1: Bool, +e2: Bool, far: Two.Far, +u: Two.U, h: Two.Far, +v: Two.U, +w: Nat, +si: Nat, +use1: T.Le(Nat.mul(l, 1n+p1), Nat.mul(Nat.mul(40n, m), n1)), +use2: T.Le(Nat.mul(l, 1n+p2), Nat.mul(Nat.mul(20n, m), n2)),
  +g: Shown(t, m, l, k1, p1, k2, p2, e1, e2, far, u, h, v, w, si)) -> Shown(t, m, l, n1, p1, n2, p2, e1, e2, far, u, h, v, w, si):
  match far h:
    case Two.Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Two.Far{+d1, +d2, +du, +dc, +ds, +hc, +hs}:
      (a, r) = g
      (aimed_rates(t, m, l, k1, p1, k2, p2, n1, n2, e1, e2, Two.Far{d1, d2, du, dc, ds, hc, hs}, v, use1, use2, a), r)

# ---- What holds between two ticks of a run with arrivals ----

# w1, g1: the coal inlet's whole items and its debt; w2, g2: the sand inlet's.
# u: the state with the backlogs d w + g. c, d: the rates the print is built for.
type Mind is Data:
  Mind{far: Two.Far, w1: Nat, g1: Nat, w2: Nat, g2: Nat, u: Two.U, c: R.Rate, d: R.Rate}

def Inv(+t: M.Timing, e: Two.Aim, g: Mind, x: Ride) -> Data:
  match e g x:
    case Two.Aim{+m, +l, R.Rate{+n1, +p1}, R.Rate{+n2, +p2}, +e1, +e2} Mind{+far, +w1, +g1, +w2, +g2, +u, +c, +d} Ride{+w, +q, +s}:
      M.Both({plant(t, e1, e2, c, d) == q : B.Plant}, M.Both(M.Both(T.Le(n1, p1), T.Le(n2, p2)),
        M.Both(Kept(n1, p1, w1, g1, S.seen(w, 0n, plant(t, e1, e2, c, d), s)), M.Both(Kept(n2, p2, w2, g2, S.seen(w, 1n, plant(t, e1, e2, c, d), s)),
          M.Both({S.levels_of(s) == [w1, w2] : +List<Nat>}, M.Both({S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)]) == Two.state(u) : B.State},
            Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u})))))))

def no_env() -> Two.Env:
  Two.Env{0, 0, False{}, False{}, R.Rate{0n, 0n}, R.Rate{0n, 0n}}

def coal_on(e: Two.Aim, g: Mind, x: Ride) -> Nat:
  match g:
    case Mind{far, w1, g1, w2, g2, u, c, d}:
      Two.coal_at(e, far, Two.Run{no_env(), u})

def sand_on(e: Two.Aim, g: Mind, x: Ride) -> Nat:
  match g:
    case Mind{far, w1, g1, w2, g2, u, c, d}:
      Two.sand_at(e, far, Two.Run{no_env(), u})

def done_on(e: Two.Aim, g: Mind, x: Ride) -> Nat:
  match g:
    case Mind{far, w1, g1, w2, g2, u, c, d}:
      Two.done_at(e, far, Two.Run{no_env(), u})

def labour(+t: M.Timing, +z: B.Live) -> Nat:
  T.between(t, L.dial(z), L.dial(B.step(z)))

# A tick from x to y in which the smelters do w ticks of work and si silicon is sold.
def Step(+t: M.Timing, +e: Two.Aim, +g: Mind, +x: Ride, +y: Ride, +w: Nat, +si: Nat) -> Data:
  Sigma<&2, &2, Mind, +h => M.Both(Inv(t, e, h, y),
    M.Both(Two.Lined(coal_on(e, g, x), coal_on(e, h, y), Two.owes(e), Nat.mul(Two.part(e), w), Two.coal_most(e)),
      M.Both(Two.Lined(sand_on(e, g, x), sand_on(e, h, y), Two.owes(e), Nat.mul(Two.part(e), w), Two.sand_most(e)),
        M.Both(Two.Cause(Two.owes(e), Nat.mul(Two.part(e), w), coal_on(e, h, y), Two.coal_most(e), sand_on(e, h, y), Two.sand_most(e)),
          Two.Nom(t, T.Le(Nat.add(w, done_on(e, g, x)), Nat.add(Nat.mul(40n, si), done_on(e, h, y))))))))>

# ---- One tick with any arrivals ----

def labour_same(+t: M.Timing, +x: B.Live, +y: B.Live, h: S.Alike(x, y)) -> {labour(t, x) == labour(t, y) : Nat}:
  (a, b) = h
  (r, c) = b
  %S.dial_same(x, y, a) : {labour(t, x) == T.between(t, _, L.dial(B.step(y))) : Nat}
  %S.dial_same(B.step(x), B.step(y), c) : {labour(t, x) == T.between(t, L.dial(x), _) : Nat}
  {==}

def state_next(+m: B.Plant, +a: B.State, +b: B.State, e: {B.Live{m, a} == B.Live{m, b} : B.Live}) -> {a == b : B.State}:
  Equal.cong(B.Live, B.State, z => B.live_state(z), B.Live{m, a}, B.Live{m, b}, e)

# x is what the inlet has after the tick, by the arrivals; v the same, by the steady rate.
def kept_line(+n: Nat, +p: Nat, +k: Nat, +b: Bool, +g: Nat, +x: Nat, +v: Nat, +y: Nat, +log: +List<S.Seen>, +ex: {x == v : Nat},
  +ey: {y == S.owed(S.is_five(v), R.Rate{k, p}, Nat.is_le(1n+p, Nat.add(k, g)), g) : Nat},
  +same: {S.owed(S.is_five(x), R.Rate{k, p}, Nat.is_le(1n+p, Nat.add(k, g)), g) == S.owed(S.is_five(x), R.Rate{n, p}, b, g) : Nat},
  +set: M.Yes(Nat.is_le(S.owed(S.is_five(x), R.Rate{n, p}, b, g), p) && S.settles(log, R.Rate{n, p}, S.owed(S.is_five(x), R.Rate{n, p}, b, g)))) -> Kept(n, p, v, y, log):
  +set2 = {(%ex : M.Yes(Nat.is_le(S.owed(S.is_five(_), R.Rate{n, p}, b, g), p) && S.settles(log, R.Rate{n, p}, S.owed(S.is_five(_), R.Rate{n, p}, b, g))); set) :
    M.Yes(Nat.is_le(S.owed(S.is_five(v), R.Rate{n, p}, b, g), p) && S.settles(log, R.Rate{n, p}, S.owed(S.is_five(v), R.Rate{n, p}, b, g)))}
  kept_after(n, p, k, b, g, v, y, log, ey,
    (%ex : {S.owed(S.is_five(_), R.Rate{k, p}, Nat.is_le(1n+p, Nat.add(k, g)), g) == S.owed(S.is_five(_), R.Rate{n, p}, b, g) : Nat}; same),
    M.left(Nat.is_le(S.owed(S.is_five(v), R.Rate{n, p}, b, g), p), S.settles(log, R.Rate{n, p}, S.owed(S.is_five(v), R.Rate{n, p}, b, g)), set2),
    M.right(Nat.is_le(S.owed(S.is_five(v), R.Rate{n, p}, b, g), p), S.settles(log, R.Rate{n, p}, S.owed(S.is_five(v), R.Rate{n, p}, b, g)), set2))

# The new invariant from the old one, for the state v2 the old tick leads to.
def tick_new(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +v1: Nat, +y1: Nat, +v2: Nat, +y2: Nat, fn: Two.Far, +un: Two.U, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)),
  +kp1: Kept(n1, p1, v1, y1, S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s))), +kp2: Kept(n2, p2, v2, y2, S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s))),
  +lv: {S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)) == [v1, v2] : +List<Nat>}, +en: {S.leveled(S.after(plant(t, e1, e2, c, d), h, s), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)]) == Two.state(un) : B.State},
  +g: Shown(t, m, l, n1, p1, n2, p2, e1, e2, far, u, fn, un, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s)))) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, Ride{rest, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)}, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s))):
  match far fn:
    case Two.Far{+c1, +c2, +tt, +ec, +es, +gc, +gs} Two.Far{+d1, +d2, +du, +dc, +ds, +hc, +hs}:
      (a, r) = g
      (Mind{Two.Far{d1, d2, du, dc, ds, hc, hs}, v1, y1, v2, y2, un, c, d}, (({==}, (hn, (kp1, (kp2, (lv, (en, a)))))), r))

def tick_went(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +k1: Nat, +k2: Nat, +v1: Nat, +y1: Nat, +v2: Nat, +y2: Nat, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)),
  +kp1: Kept(n1, p1, v1, y1, S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s))), +kp2: Kept(n2, p2, v2, y2, S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s))),
  +lv: {S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)) == [v1, v2] : +List<Nat>}, +en: {S.leveled(S.after(plant(t, e1, e2, c, d), h, s), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)]) == Two.state(Two.u_of(Two.mreport(Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u}))) : B.State},
  +ew: {Two.worked(t, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u}) == labour(t, S.fed(plant(t, e1, e2, c, d), h, s)) : Nat}, +es: {Two.msold(Two.mreport(Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u})) == B.silicon(S.fed(plant(t, e1, e2, c, d), h, s)) : Nat}, +ai: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}),
  go: Two.Go(t, Two.Aim{m, l, R.Rate{k1, p1}, R.Rate{k2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u})) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, Ride{rest, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)}, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s))):
  (+fn, +g) = go
  tick_new(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, rest, w, s, v1, y1, v2, y2, fn, Two.u_of(Two.mreport(Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u})), hn, kp1, kp2, lv, en,
    shown(t, m, l, n1, p1, n2, p2, k1, k2, e1, e2, far, u, fn, Two.u_of(Two.mreport(Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u})), labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s)),
      use_coal(t, m, l, n1, p1, n2, p2, e1, e2, far, u, ai), use_sand(t, m, l, n1, p1, n2, p2, e1, e2, far, u, ai),
      (%ew : Shown(t, m, l, k1, p1, k2, p2, e1, e2, far, u, fn, Two.u_of(Two.mreport(Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u})), _, B.silicon(S.fed(plant(t, e1, e2, c, d), h, s)));
       %es : Shown(t, m, l, k1, p1, k2, p2, e1, e2, far, u, fn, Two.u_of(Two.mreport(Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u})), Two.worked(t, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u}), _);
       g)))

def tick_met.at(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +k1: Nat, +k2: Nat, +v1: Nat, +y1: Nat, +v2: Nat, +y2: Nat, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)), +le1: T.Le(n1, k1), +le2: T.Le(n2, k2),
  +sm1: {S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{k1, p1}, Nat.is_le(1n+p1, Nat.add(k1, g1)), g1) == S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1) : Nat}, +sm2: {S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{k2, p2}, Nat.is_le(1n+p2, Nat.add(k2, g2)), g2) == S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2) : Nat},
  +set1: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1), p1) && S.settles(S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n1, p1}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1))), +set2: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2), p2) && S.settles(S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n2, p2}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2))), +eu: {S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)]) == Two.state(u) : B.State}, +ai: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}),
  +met: Met(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, S.fed(plant(t, e1, e2, c, d), h, s), v1, y1, v2, y2)) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, Ride{rest, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)}, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s))):
  (ey1, r1) = met
  (ey2, r2) = r1
  (+est, r3) = r2
  (+lv, +al) = r3
  +x = {Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}}, u} : Two.Run}
  +est2 = {(%eu : {B.step(B.Live{plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), _}) == B.Live{plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), S.leveled(S.after(plant(t, e1, e2, c, d), h, s), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)])} : B.Live}; est) :
    {B.step(Two.emb(x)) == B.Live{plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), S.leveled(S.after(plant(t, e1, e2, c, d), h, s), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)])} : B.Live}}
  +al2 = {(%eu : S.Alike(B.Live{plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), _}, S.fed(plant(t, e1, e2, c, d), h, s)); al) : S.Alike(Two.emb(x), S.fed(plant(t, e1, e2, c, d), h, s))}
  tick_went(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, rest, w, s, k1, k2, v1, y1, v2, y2, hn,
    kept_line(n1, p1, k1, bit1(h), g1, S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n), v1, y1, S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), Equal.cong(+List<Nat>, Nat, r => S.nth_nat(r, 0n), S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), [v1, v2], lv), ey1, sm1, set1),
    kept_line(n2, p2, k2, bit2(h), g2, S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n), v2, y2, S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), Equal.cong(+List<Nat>, Nat, r => S.nth_nat(r, 1n), S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), [v1, v2], lv), ey2, sm2, set2),
    lv,
    state_next(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), S.leveled(S.after(plant(t, e1, e2, c, d), h, s), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)]), Two.state(Two.u_of(Two.mreport(x))),
      Equal.trans(B.Live, B.Live{plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), S.leveled(S.after(plant(t, e1, e2, c, d), h, s), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)])}, B.step(Two.emb(x)), Two.emb(Two.mstep(x)), Equal.sym(B.Live, B.step(Two.emb(x)), B.Live{plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), S.leveled(S.after(plant(t, e1, e2, c, d), h, s), [Nat.add(Nat.mul(v1, 1n+p1), y1), Nat.add(Nat.mul(v2, 1n+p2), y2)])}, est2), Two.step_eq(x))),
    Equal.trans(Nat, Two.worked(t, x), labour(t, Two.emb(x)), labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), Equal.sym(Nat, labour(t, Two.emb(x)), Two.worked(t, x), Two.labour_eq(t, x)), labour_same(t, Two.emb(x), S.fed(plant(t, e1, e2, c, d), h, s), al2)),
    Equal.trans(Nat, Two.msold(Two.mreport(x)), B.silicon(Two.emb(x)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s)), Equal.sym(Nat, B.silicon(Two.emb(x)), Two.msold(Two.mreport(x)), Two.silicon_eq(x)), S.silicon_same(Two.emb(x), S.fed(plant(t, e1, e2, c, d), h, s), al2)),
    ai,
    Two.go_ok(t, Two.Aim{m, l, R.Rate{k1, p1}, R.Rate{k2, p2}, e1, e2}, far, x,
      aimed_rates(t, m, l, n1, p1, n2, p2, k1, k2, e1, e2, far, u,
        more_use(Nat.mul(l, 1n+p1), Nat.mul(40n, m), n1, k1, le1, use_coal(t, m, l, n1, p1, n2, p2, e1, e2, far, u, ai)),
        more_use(Nat.mul(l, 1n+p2), Nat.mul(20n, m), n2, k2, le2, use_sand(t, m, l, n1, p1, n2, p2, e1, e2, far, u, ai)), ai)))

def tick_met(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +k1: Nat, +k2: Nat, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)), +le1: T.Le(n1, k1), +le2: T.Le(n2, k2),
  +sm1: {S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{k1, p1}, Nat.is_le(1n+p1, Nat.add(k1, g1)), g1) == S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1) : Nat}, +sm2: {S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{k2, p2}, Nat.is_le(1n+p2, Nat.add(k2, g2)), g2) == S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2) : Nat},
  +set1: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1), p1) && S.settles(S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n1, p1}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1))), +set2: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2), p2) && S.settles(S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n2, p2}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2))), +eu: {S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)]) == Two.state(u) : B.State}, +ai: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}),
  +met: Meets(plant(t, e1, e2, R.Rate{k1, p1}, R.Rate{k2, p2}), k1, p1, k2, p2, w1, g1, w2, g2, s, S.fed(plant(t, e1, e2, c, d), h, s))) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, Ride{rest, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)}, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s))):
  (+v1, r1) = met
  (+y1, r2) = r1
  (+v2, r3) = r2
  (+y2, +r4) = r3
  tick_met.at(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, rest, w, s, k1, k2, v1, y1, v2, y2, hn, le1, le2, sm1, sm2, set1, set2, eu, ai, r4)

def tick_picked(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)), +low1: T.Le(g1, p1), +low2: T.Le(g2, p2), +lv: {S.levels_of(s) == [w1, w2] : +List<Nat>},
  +set1: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1), p1) && S.settles(S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n1, p1}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1))), +set2: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2), p2) && S.settles(S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n2, p2}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2))), +eu: {S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)]) == Two.state(u) : B.State}, +ai: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}),
  +pk1: Pick(n1, p1, bit1(h), g1, S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n))), +pk2: Pick(n2, p2, bit2(h), g2, S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)))) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, Ride{rest, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)}, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s))):
  (+k1, a1) = pk1
  (+c1, a2) = a1
  (+top1, a3) = a2
  (+le1, +sm1) = a3
  (+k2, b1) = pk2
  (+c2, b2) = b1
  (+top2, b3) = b2
  (+le2, +sm2) = b3
  tick_met(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, rest, w, s, k1, k2, hn, le1, le2, sm1, sm2, set1, set2, eu, ai,
    meets(t, e1, e2, k1, p1, k2, p2, w1, g1, w2, g2, s, bit1(h), bit2(h), S.fed(plant(t, e1, e2, c, d), h, s), top1, low1, top2, low2, lv, c1, c2, fed_is(h, t, e1, e2, c, d, s)))

def grown_now(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +lv: {S.levels_of(s) == [w1, w2] : +List<Nat>}) -> Grown(bit1(h), bit2(h), w1, w2, S.levels_of(S.after(plant(t, e1, e2, c, d), h, s))):
  %fed_is(h, t, e1, e2, c, d, s) : Grown(bit1(h), bit2(h), w1, w2, S.levels_of(B.live_state(B.step(_))))
  grown(t, e1, e2, bit1(h), bit2(h), s, w1, w2, lv)

def tick_grown(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)), +low1: T.Le(g1, p1), +low2: T.Le(g2, p2), +fl1: Full(w1, g1), +fl2: Full(w2, g2), +lv: {S.levels_of(s) == [w1, w2] : +List<Nat>},
  +set1: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1), p1) && S.settles(S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n1, p1}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1))), +set2: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2), p2) && S.settles(S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n2, p2}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2))), +eu: {S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)]) == Two.state(u) : B.State}, +ai: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}), +gr: Grown(bit1(h), bit2(h), w1, w2, S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)))) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, Ride{rest, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)}, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s))):
  (+a, +b) = hn
  (+x, +y) = gr
  +o1 = {S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1) : Nat}
  +o2 = {S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2) : Nat}
  tick_picked(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, rest, w, s, (a, b), low1, low2, lv, set1, set2, eu, ai,
    pick(bit1(h), n1, p1, g1, w1, S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n), a, low1, fl1, x, M.left(Nat.is_le(o1, p1), S.settles(S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n1, p1}, o1), set1)),
    pick(bit2(h), n2, p2, g2, w2, S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n), b, low2, fl2, y, M.left(Nat.is_le(o2, p2), S.settles(S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n2, p2}, o2), set2)))

# The step. h: what comes; rest: what comes after it.
def tick_any(+t: M.Timing, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +w: +List<S.Haul>, +s: B.State, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)), +low1: T.Le(g1, p1), +low2: T.Le(g2, p2), +fl1: Full(w1, g1), +fl2: Full(w2, g2), +lv: {S.levels_of(s) == [w1, w2] : +List<Nat>},
  +set1: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1), p1) && S.settles(S.seen(rest, 0n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n1, p1}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 0n)), R.Rate{n1, p1}, bit1(h), g1))), +set2: M.Yes(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2), p2) && S.settles(S.seen(rest, 1n, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)), R.Rate{n2, p2}, S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), h, s)), 1n)), R.Rate{n2, p2}, bit2(h), g2))), +eu: {S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)]) == Two.state(u) : B.State}, +ai: Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u})) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, Ride{rest, plant(t, e1, e2, c, d), S.after(plant(t, e1, e2, c, d), h, s)}, labour(t, S.fed(plant(t, e1, e2, c, d), h, s)), B.silicon(S.fed(plant(t, e1, e2, c, d), h, s))):
  tick_grown(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, rest, w, s, hn, low1, low2, fl1, fl2, lv, set1, set2, eu, ai, grown_now(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, rest, w, s, lv))

def ride_on(+t: M.Timing, w: +List<S.Haul>, +m: Nat, +l: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +e1: Bool, +e2: Bool, +far: Two.Far, +w1: Nat, +g1: Nat, +w2: Nat, +g2: Nat, +u: Two.U, +c: R.Rate, +d: R.Rate, +s: B.State, +hn: M.Both(T.Le(n1, p1), T.Le(n2, p2)),
  +kp1: Kept(n1, p1, w1, g1, S.seen(w, 0n, plant(t, e1, e2, c, d), s)), +kp2: Kept(n2, p2, w2, g2, S.seen(w, 1n, plant(t, e1, e2, c, d), s)), +more: M.Both({S.levels_of(s) == [w1, w2] : +List<Nat>}, M.Both({S.leveled(s, [Nat.add(Nat.mul(w1, 1n+p1), g1), Nat.add(Nat.mul(w2, 1n+p2), g2)]) == Two.state(u) : B.State}, Two.aimed(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, far, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u})))) -> Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, plant(t, e1, e2, c, d), s}, next(Ride{w, plant(t, e1, e2, c, d), s}), labour(t, now(Ride{w, plant(t, e1, e2, c, d), s})), B.silicon(now(Ride{w, plant(t, e1, e2, c, d), s}))):
  match w:
    case Nil{}:
      (+a, +b) = hn
      (+lo1, x1) = kp1
      (+fl1, y1) = x1
      (+lo2, x2) = kp2
      (+fl2, y2) = x2
      (+lv, z) = more
      (+eu, +ai) = z
      tick_any(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, both_come(), Nil{}, Nil{}, s, (a, b), lo1, lo2, fl1, fl2, lv,
        M.joined(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), both_come(), s)), 0n)), R.Rate{n1, p1}, True{}, g1), p1), True{}, come_owes(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), both_come(), s)), 0n)), n1, p1, g1, a, lo1), {==}),
        M.joined(Nat.is_le(S.owed(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), both_come(), s)), 1n)), R.Rate{n2, p2}, True{}, g2), p2), True{}, come_owes(S.is_five(S.nth_nat(S.levels_of(S.after(plant(t, e1, e2, c, d), both_come(), s)), 1n)), n2, p2, g2, b, lo2), {==}), eu, ai)
    case Con{+h, +r}:
      (+lo1, x1) = kp1
      (+fl1, +y1) = x1
      (+lo2, x2) = kp2
      (+fl2, +y2) = x2
      (+lv, z) = more
      (+eu, +ai) = z
      tick_any(t, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, h, r, h <> r, s, hn, lo1, lo2, fl1, fl2, lv, y1, y2, eu, ai)

def ride(+t: M.Timing, e: Two.Aim, g: Mind, x: Ride, +i: Inv(t, e, g, x)) -> Step(t, e, g, x, next(x), labour(t, now(x)), B.silicon(now(x))):
  match e g x:
    case Two.Aim{+m, +l, R.Rate{+n1, +p1}, R.Rate{+n2, +p2}, +e1, +e2} Mind{+far, +w1, +g1, +w2, +g2, +u, +c, +d} Ride{+w, +q, +s}:
      (eq, r1) = i
      (+hn, r2) = r1
      (+kp1, r3) = r2
      (+kp2, +r4) = r3
      %eq : Step(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Mind{far, w1, g1, w2, g2, u, c, d}, Ride{w, _, s}, next(Ride{w, _, s}), labour(t, now(Ride{w, _, s})), B.silicon(now(Ride{w, _, s})))
      ride_on(t, w, m, l, n1, p1, n2, p2, e1, e2, far, w1, g1, w2, g2, u, c, d, s, hn, kp1, kp2, r4)

# ---- For as long as the arrivals go on ----

def ride_turn(~t: M.Timing, +e: Two.Aim, +g: Mind, +x: Ride, go: Step(t, e, g, x, next(x), labour(t, now(x)), B.silicon(now(x)))) ->
    H.Turn(~Ride, ~next, ~(z => labour(t, now(z))), ~Two.Aim, ~Mind, ~(a => b => z => Inv(t, a, b, z)), ~coal_on, ~sand_on, ~Two.owes, ~Two.part, ~Two.coal_most, ~Two.sand_most, e, g, x):
  (+h, r1) = go
  (i, r2) = r1
  (a, r3) = r2
  (b, r4) = r3
  (c, d) = r4
  +w = {Nat.mul(Two.part(e), labour(t, now(x))) : Nat}
  (h, (i, (Two.lined_is(coal_on(e, g, x), coal_on(e, h, next(x)), Two.owes(e), w, Two.coal_most(e), a),
    (Two.lined_is(sand_on(e, g, x), sand_on(e, h, next(x)), Two.owes(e), w, Two.sand_most(e), b),
      Two.cause_is(Two.owes(e), w, coal_on(e, h, next(x)), Two.coal_most(e), sand_on(e, h, next(x)), Two.sand_most(e), c)))))

def ride_stage(+e: Two.Aim, +g: Mind, +x: Ride, go: Step(M.Nominal{}, e, g, x, next(x), labour(M.Nominal{}, now(x)), B.silicon(now(x)))) ->
    H.Stage(~Ride, ~next, ~(z => labour(M.Nominal{}, now(z))), ~(z => B.silicon(now(z))), ~Two.Aim, ~Mind, ~(a => b => z => Inv(M.Nominal{}, a, b, z)), ~done_on, e, g, x):
  (+h, r1) = go
  (i, r2) = r1
  (a, r3) = r2
  (b, r4) = r3
  (c, d) = r4
  (h, (i, d))

def ride_done(+t: M.Timing, e: Two.Aim, g: Mind, x: Ride, +i: Inv(t, e, g, x)) -> T.Le(done_on(e, g, x), 400n):
  match e g x:
    case Two.Aim{+m, +l, R.Rate{+n1, +p1}, R.Rate{+n2, +p2}, +e1, +e2} Mind{Two.Far{+c1, +c2, +tt, +ec, +es, +gc, +gs}, +w1, +g1, +w2, +g2, +u, +c, +d} Ride{+w, +q, +s}:
      (eq, r1) = i
      (hn, r2) = r1
      (kp1, r3) = r2
      (kp2, r4) = r3
      (lv, r5) = r4
      (eu, +ai) = r5
      Two.done_most(t, Two.Aim{m, l, R.Rate{n1, p1}, R.Rate{n2, p2}, e1, e2}, Two.Far{c1, c2, tt, ec, es, gc, gs}, Two.Run{Two.Env{Two.gain_of(t), Two.full_of(t), e1, e2, R.Rate{n1, p1}, R.Rate{n2, p2}}, u}, ai)

def ride_behind(~t: M.Timing, +e: Two.Aim, +g: Mind, +x: Ride, +i: Inv(t, e, g, x)) ->
    H.Behind(~Ride, ~next, ~(z => labour(t, now(z))), Two.owes(e), Two.part(e), Two.coal_most(e), x):
  H.counted_by(~Ride, ~next, ~(z => labour(t, now(z))), ~Two.Aim, ~Mind, ~(a => b => z => Inv(t, a, b, z)), ~coal_on, ~sand_on, ~Two.owes, ~Two.part, ~Two.coal_most, ~Two.sand_most, ~Two.coal_most,
    ~(+a => +b => +z => +h => ride_turn(~t, a, b, z, ride(t, a, b, z, h))), ~Two.coal_ok, ~Two.sand_ok, e, g, x, i)

def ride_sells(+e: Two.Aim, +g: Mind, +x: Ride, +i: Inv(M.Nominal{}, e, g, x)) ->
    H.Sells(~Ride, ~next, ~(z => labour(M.Nominal{}, now(z))), ~(z => B.silicon(now(z))), 400n, x):
  H.sells_by(~Ride, ~next, ~(z => labour(M.Nominal{}, now(z))), ~(z => B.silicon(now(z))), ~Two.Aim, ~Mind, ~(a => b => z => Inv(M.Nominal{}, a, b, z)), ~done_on, ~(a => 400n),
    ~(+a => +b => +z => +h => ride_stage(a, b, z, ride(M.Nominal{}, a, b, z, h))), ~(+a => +b => +z => +h => ride_done(M.Nominal{}, a, b, z, h)), e, g, x, i)

# ---- The start ----

def live0(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())}

def mind0(+c: R.Rate, +s: R.Rate) -> Mind:
  Mind{Two.new_far(), 0n, 0n, 0n, 0n, Two.u0(), R.per_tick(c), R.per_tick(s)}

# The guarantee, for both inlets. A proof of it can be used only once.
def both_settled(a: Bool, b: Bool, +g1: R.Rate, +g2: R.Rate, +w: +List<S.Haul>, +m: B.Plant, +s: B.State,
  +ea: {S.settles(S.seen(w, 0n, m, s), g1, 0n) == a : Bool}, +eb: {S.settles(S.seen(w, 1n, m, s), g2, 0n) == b : Bool}, h: S.Fair([g1, g2], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case False{} b:
      is_clash(M.Both(M.Yes(False{}), M.Yes(b)), S.enough_settled(g1, S.seen(w, 0n, m, s), False{}, ea, h(0n)))
    case True{} False{}:
      is_clash(M.Both(M.Yes(True{}), M.Yes(False{})), S.enough_settled(g2, S.seen(w, 1n, m, s), False{}, eb, h(1n)))

# An inlet block carries less than an item a tick.
def under_one(+a: Nat, +p: Nat, +h: R.Le(R.Rate{a, p}, R.Rate{30n, 0n})) -> T.Le(a, Nat.add(p, Nat.mul(59n, 1n+p))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{59n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{2n}, T.Times{30n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.V{0n}, T.V{2n}}], [a, p, Nat.mul(a, 1n)],
    (h, (A.le_of_eq(a, Nat.mul(a, 1n), Equal.sym(Nat, Nat.mul(a, 1n), a, A.mul_one(a))), Unit{})), {==})

def starts(+t: M.Timing, +l: B.Luck, +r: R.Rate, gc: R.Rate, gd: R.Rate, +c: R.Rate, +s: R.Rate, +w: +List<S.Haul>, +top: R.Le(r, R.Rate{3n, 0n}), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd),
  +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n}),
  +set: M.Both(M.Yes(S.settles(S.seen(w, 0n, plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())), R.per_tick(gc), 0n)),
    M.Yes(S.settles(S.seen(w, 1n, plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())), R.per_tick(gd), 0n)))) ->
    Inv(t, Two.aim_of(r, gc, gd, l), mind0(c, s), Ride{w, plant(t, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())}):
  match gc gd:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      (x, y) = set
      ({==}, ((under_one(a, p, oc), under_one(b, q, od)), ((A.zero_le(Nat.add(p, Nat.mul(59n, 1n+p))), (Inl{{==}}, x)), ((A.zero_le(Nat.add(q, Nat.mul(59n, 1n+q))), (Inl{{==}}, y)),
        ({==}, ({==}, Two.aimed_new(t, l, r, R.Rate{a, p}, R.Rate{b, q}, top, hc, hd)))))))

# ---- From work to silicon a second ----

def one_times(+a: Nat) -> {Nat.mul(1n, a) == a : Nat}:
  A.add_zero(a)

def silicon_least(r: R.Rate, +t: Nat, +w: Nat, +si: Nat, +got: Nat, +most: Nat, +lag: T.Le(Nat.mul(H.owed_of(r), t), Nat.add(Nat.mul(H.per_of(r), w), most)),
  +sells: T.Le(w, Nat.add(Nat.mul(40n, si), 400n)), +e: {si == got : Nat}) ->
    I.covers(Nat.mul(R.num(R.per_tick(r)), t), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, got)), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 400n)), most))):
  match r:
    case R.Rate{+a, +p}:
      %e : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, 1n+p), 400n)), most)))
      A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, si)), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, 1n+p), 400n)), most)),
        H.sold_from(a, 1n+p, 1n, t, w, si, 400n, most,
          (%Equal.sym(Nat, Nat.mul(1n, 1n+p), 1n+p, one_times(1n+p)) : T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(Nat.mul(Nat.mul(3n, _), w), most)); lag), sells))

def labour_least(r: R.Rate, +t: Nat, +w: Nat, +got: Nat, +most: Nat, +lag: T.Le(Nat.mul(H.owed_of(r), t), Nat.add(Nat.mul(H.per_of(r), w), most)), +e: {w == got : Nat}) ->
    I.covers(Nat.mul(R.num(R.per_tick(T.labour(r))), t), Nat.add(Nat.mul(R.den(R.per_tick(T.labour(r))), Nat.mul(1n, got)), Nat.mul(20n, most))):
  match r:
    case R.Rate{+a, +p}:
      %e : I.covers(Nat.mul(Nat.mul(40n, a), t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(20n, most)))
      A.covers_of_le(Nat.mul(Nat.mul(40n, a), t), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, w)), Nat.mul(20n, most)),
        H.twenty(a, 1n+p, 1n, t, w, most,
          (%Equal.sym(Nat, Nat.mul(1n, 1n+p), 1n+p, one_times(1n+p)) : T.Le(Nat.mul(Nat.mul(2n, a), t), Nat.add(Nat.mul(Nat.mul(3n, _), w), most)); lag)))

def silicon_from(+r: R.Rate, +e: Two.Aim, +g: Mind, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, +eo: {Two.owes(e) == H.owed_of(r) : Nat}, +ep: {Two.part(e) == H.per_of(r) : Nat}, +i: Inv(M.Nominal{}, e, g, Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(r)), S.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(r)), Nat.mul(1n, S.gained(~B.silicon, w, m, s))), Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 400n)), Two.coal_most(e)))):
  +x = {Ride{w, m, s} : Ride}
  +t = S.ticks(w)
  +v = {C.made(~Ride, ~next, ~(z => labour(M.Nominal{}, now(z))), t, x) : Nat}
  silicon_least(r, t, v, C.made(~Ride, ~next, ~(z => B.silicon(now(z))), t, x), S.gained(~B.silicon, w, m, s), Two.coal_most(e),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), Two.coal_most(e)));
     %ep : T.Le(Nat.mul(Two.owes(e), t), Nat.add(Nat.mul(_, v), Two.coal_most(e)));
     ride_behind(~M.Nominal{}, e, g, x, i)(t)),
    ride_sells(e, g, x, i)(t), made_gained(~B.silicon, w, m, s))

def labour_from(+r: R.Rate, +e: Two.Aim, +g: Mind, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, +eo: {Two.owes(e) == H.owed_of(r) : Nat}, +ep: {Two.part(e) == H.per_of(r) : Nat}, +i: Inv(M.Float{}, e, g, Ride{w, m, s})) ->
    I.covers(Nat.mul(R.num(R.per_tick(T.labour(r))), S.ticks(w)), Nat.add(Nat.mul(R.den(R.per_tick(T.labour(r))), Nat.mul(1n, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s))), Nat.mul(20n, Two.coal_most(e)))):
  +x = {Ride{w, m, s} : Ride}
  +t = S.ticks(w)
  +v = {C.made(~Ride, ~next, ~(z => labour(M.Float{}, now(z))), t, x) : Nat}
  labour_least(r, t, v, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s), Two.coal_most(e),
    (%eo : T.Le(Nat.mul(_, t), Nat.add(Nat.mul(H.per_of(r), v), Two.coal_most(e)));
     %ep : T.Le(Nat.mul(Two.owes(e), t), Nat.add(Nat.mul(_, v), Two.coal_most(e)));
     ride_behind(~M.Float{}, e, g, x, i)(t)),
    made_gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, m, s))

# At any r up to 3 silicon a second, for any two guarantees that hold what r uses.
def steady_any(+l: B.Luck, +r: R.Rate, +gc: R.Rate, +gd: R.Rate, +c: R.Rate, +s: R.Rate, +top: R.Le(r, R.Rate{3n, 0n}), +hc: R.Le(r, gc), +hd: R.Le(R.scale(2n, r), gd), +oc: R.Le(gc, R.Rate{30n, 0n}), +od: R.Le(gd, R.Rate{30n, 0n})) -> Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  +e = {Two.aim_of(r, gc, gd, l) : Two.Aim}
  ((Nat.add(Nat.mul(3n, Nat.mul(Nat.mul(1n, R.den(r)), 400n)), Two.coal_most(e)), +w => fair =>
      silicon_from(r, e, mind0(c, s), w, plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0()), {==}, {==}, starts(M.Nominal{}, l, r, gc, gd, c, s, w, top, hc, hd, oc, od,
        both_settled(S.settles(S.seen(w, 0n, plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, plant(M.Nominal{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0()), {==}, {==}, fair)))),
    (Nat.mul(20n, Two.coal_most(e)), +w => fair =>
      labour_from(r, e, mind0(c, s), w, plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0()), {==}, {==}, starts(M.Float{}, l, r, gc, gd, c, s, w, top, hc, hd, oc, od,
        both_settled(S.settles(S.seen(w, 0n, plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())), R.per_tick(gc), 0n), S.settles(S.seen(w, 1n, plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0())), R.per_tick(gd), 0n), R.per_tick(gc), R.per_tick(gd), w, plant(M.Float{}, Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)), Two.state(Two.u0()), {==}, {==}, fair)))))

# ---- The print of the table ----

def start_is(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {live0(t, l, c, s) == K.begin(Tb.chosen(2n), c, s, t, l) : B.Live}:
  Equal.trans(B.Live, live0(t, l, c, s), Two.start_at(c, s, t, l), K.begin(Tb.chosen(2n), c, s, t, l),
    Equal.sym(B.Live, Two.start_at(c, s, t, l), live0(t, l, c, s), Two.init_eq(t, l, c, s)), Row.same_two(c, s, t, l))

def asks(+c: R.Rate, +s: R.Rate) -> {[R.per_tick(c), R.per_tick(s)] == S.asked(Tb.made(Tb.chosen(2n), c, s)) : +List<R.Rate>}:
  {==}

def any_as(-x: B.Live, -y: B.Live, -u: B.Live, -v: B.Live, -r: R.Rate, -gs: +List<R.Rate>, -hs: +List<R.Rate>, e: {x == u : B.Live}, f: {y == v : B.Live}, i: {gs == hs : +List<R.Rate>}, h: Up.SteadyAny(x, y, r, gs)) -> Up.SteadyAny(u, v, r, hs):
  %e : Up.SteadyAny(_, v, r, hs)
  %f : Up.SteadyAny(x, _, r, hs)
  %i : Up.SteadyAny(x, y, r, _)
  h

def two_by(+r: R.Rate, +le: R.Le(r, R.Rate{3n, 0n}), +c: R.Rate, +s: R.Rate, +gc: R.Rate, +gd: R.Rate, g: K.Enough(Tb.base_of(Tb.chosen(2n)), r, gc, gd), +l: B.Luck) ->
    Up.SteadyAny(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), r, [R.per_tick(gc), R.per_tick(gd)]):
  (x, y) = g
  (a, b) = x
  (o, q) = y
  steady_any(l, r, gc, gd, c, s, le, a, b, R.trans(gc, Tb.first_cap(Tb.base_of(Tb.chosen(2n))), R.Rate{30n, 0n}, o, {==}), R.trans(gd, Tb.second_cap(Tb.base_of(Tb.chosen(2n))), R.Rate{30n, 0n}, q, {==}))

# The 2x6 of cost 127 keeps up at every rate up to 3 a second, however unevenly
# coal and sand come. Nothing is left open.
law two_any:
  Up.AnyUp(Tb.chosen(2n), Tb.rate(Tb.units_at(2n)))

def two_any():
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    any_as(live0(M.Nominal{}, l, c, s), live0(M.Float{}, l, c, s), K.begin(Tb.chosen(2n), c, s, M.Nominal{}, l), K.begin(Tb.chosen(2n), c, s, M.Float{}, l), r,
      [R.per_tick(gc), R.per_tick(gd)], S.asked(Tb.made(Tb.chosen(2n), gc, gd)), start_is(M.Nominal{}, l, c, s), start_is(M.Float{}, l, c, s), asks(gc, gd),
      two_by(r, R.trans(r, Tb.rate(Tb.units_at(2n)), R.Rate{3n, 0n}, le, {==}), c, s, gc, gd, g, l))
