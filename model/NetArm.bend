import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveLift.bend as Li
import ./FivePull.bend as P
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetClock.bend as Cl
import ./NetCrew.bend as W
import ./NetFlow.bend as Fl
import ./NetHaul.bend as H
import ./NetKin.bend as K
import ./NetLand.bend as L
import ./NetLook.bend as Lo
import ./NetPut.bend as Pu
import ./NetRope.bend as R
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The visit of an unloader for ore in any print: what the machine does is one of
# the hauls of NetSeam.bend.

# ---- One of the ore leaves a smelter, one comes into another ----

def draw(o: En.Ore, x: S.Stove) -> S.Stove:
  match o x:
    case En.Coal{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      S.Stove{Nat.sub(coal, 1n), sand, made, prog, turn, left, seen, did, from}
    case En.Sand{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      S.Stove{coal, Nat.sub(sand, 1n), made, prog, turn, left, seen, did, from}

def drawn(+b: N.Beat, o: En.Ore, y: S.Stove) -> {B.less_one(Some{S.cell(b, S.OnStove{y})}, En.item(o)) == Some{S.cell(b, S.OnStove{draw(o, y)})} : Maybe<&2, B.Cell>}:
  match o y:
    case En.Coal{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}
    case En.Sand{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}

def put_is(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +k: Nat, +s: S.Spot) -> {B.stored(Some{S.cell(b, s)}, False{}, Some{k}, S.work(b, zs, done, todo, sold)) == S.work(b, S.set(k, s, zs), done, todo, sold) : B.Work}:
  Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, todo, sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, zs), k, S.cell(b, s)), S.cells(b, S.set(k, s, zs)),
    Equal.sym(+List<B.Cell>, S.cells(b, S.set(k, s, zs)), List.set(&2, B.Cell, S.cells(b, zs), k, S.cell(b, s)), S.set_cell(b, zs, k, s)))

def goes_out(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +k: Nat, +o: En.Ore, +y: S.Stove, +now: U32, +full: U32, +qs: +List<B.Partner>, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}) ->
    {U.gone(k, En.item(o), now, full, qs, S.work(b, zs, done, todo, sold)) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold)} : B.Moved}:
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, S.cells(b, zs), k), Some{S.cell(b, S.OnStove{y})}, S.get_cell(b, zs, k, S.OnStove{y}, g)) :
    {B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, B.stored(B.less_one(_, En.item(o)), False{}, Some{k}, S.work(b, zs, done, todo, sold))} == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold)} : B.Moved}
  %Equal.sym(Maybe<&2, B.Cell>, B.less_one(Some{S.cell(b, S.OnStove{y})}, En.item(o)), Some{S.cell(b, S.OnStove{draw(o, y)})}, drawn(b, o, y)) :
    {B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, B.stored(_, False{}, Some{k}, S.work(b, zs, done, todo, sold))} == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold)} : B.Moved}
  Equal.cong(B.Work, B.Moved, z => B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, z}, B.stored(Some{S.cell(b, S.OnStove{draw(o, y)})}, False{}, Some{k}, S.work(b, zs, done, todo, sold)), S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold), put_is(b, zs, done, todo, sold, k, S.OnStove{draw(o, y)}))

def hand_oven(t: M.Timing, +near: +List<B.Way>, +ps: +List<B.Part>, +tk: B.Tick, +k: Nat, +c: B.Cell, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) ->
    {B.hand(3n, ps, tk, Some{k}, Some{S.oven(t, near)}, Some{c}, dir, f, item, w) == Mo.arrive(Some{S.oven(t, near)}, Some{k}, Some{c}, dir, f, item, tk, w) : B.Work}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def goes_in(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +me: Nat, +o: En.Ore, +k: Nat, +dir: Game.Rot, +y: S.Stove, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, f: S.Fitted(t, S.AStove{}, List.get(&2, B.Part, ps, k)), +l: M.Yes(Nat.is_lt(Pu.ore(o, y), 10n))) ->
    {P.handed(ps, tk, me, En.item(o), S.work(b, zs, done, todo, sold), k, dir) == S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold) : B.Work}:
  (+p, (+gp, ft)) = f
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, S.cells(b, zs), k), Some{S.cell(b, S.OnStove{y})}, S.get_cell(b, zs, k, S.OnStove{y}, g)) :
    {B.hand(3n, ps, tk, Some{k}, List.get(&2, B.Part, ps, k), _, dir, B.plain(me), En.item(o), S.work(b, zs, done, todo, sold)) == S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold) : B.Work}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, ps, k), Some{S.oven(t, S.near_of(p))}, (%ft : {List.get(&2, B.Part, ps, k) == Some{_} : Maybe<&2, B.Part>}
      gp)) :
    {B.hand(3n, ps, tk, Some{k}, _, Some{S.cell(b, S.OnStove{y})}, dir, B.plain(me), En.item(o), S.work(b, zs, done, todo, sold)) == S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold) : B.Work}
  Equal.trans(B.Work, B.hand(3n, ps, tk, Some{k}, Some{S.oven(t, S.near_of(p))}, Some{S.cell(b, S.OnStove{y})}, dir, B.plain(me), En.item(o), S.work(b, zs, done, todo, sold)),
    Mo.arrive(Some{S.oven(t, S.near_of(p))}, Some{k}, Some{S.cell(b, S.OnStove{y})}, dir, B.plain(me), En.item(o), tk, S.work(b, zs, done, todo, sold)), S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold),
    hand_oven(t, S.near_of(p), ps, tk, k, S.cell(b, S.OnStove{y}), dir, B.plain(me), En.item(o), S.work(b, zs, done, todo, sold)), Pu.in_stove(t, S.near_of(p), b, k, dir, B.plain(me), o, tk, zs, done, todo, sold, y, l))

# ---- What the visit gives ----

def claw(x: S.Claw, +time: U32, +last: M.Item, +ps: +List<B.Partner>, +k: Nat, +us: +List<Nat>) -> S.Claw:
  match x:
    case S.Claw{item, time0, last0, ps0, k0, us0, seen}:
      S.Claw{item, time, last, ps, k, us, True{}}

def k_next(h: N.Haul, +k: Nat) -> Nat:
  match h:
    case N.Wind{}:
      Nat.sub(k, 1n)
    case N.Idle{}:
      1n
    case N.Even{n}:
      1n
    case N.Pass{g, t, j}:
      j

def us_next(h: N.Haul, +us: +List<Nat>) -> +List<Nat>:
  match h:
    case N.Wind{}:
      us
    case N.Idle{}:
      us
    case N.Even{n}:
      us
    case N.Pass{+g, +t, j}:
      N.moved(us, g, t)

# One of the ore goes from smelter f to smelter c.
def Swapped(+o: En.Ore, +zs: +List<S.Spot>, +c: Nat, +f: Nat, +ys: +List<S.Spot>) -> Data:
  Sigma<&2, &2, S.Stove, +y1 => Sigma<&2, &2, S.Stove, +y2 => M.Both({S.get(zs, c) == Some{S.OnStove{y1}} : Maybe<&2, S.Spot>}, M.Both({S.get(zs, f) == Some{S.OnStove{y2}} : Maybe<&2, S.Spot>},
    M.Both(M.No(Nat.is_eq(c, f)), {ys == S.set(f, S.OnStove{draw(o, y2)}, S.set(c, S.OnStove{Pu.fill(o, y1)}, zs)) : +List<S.Spot>})))>>

# The smelters after the haul.
def Shift(+o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, h: N.Haul, +ys: +List<S.Spot>) -> Data:
  match h:
    case N.Wind{}:
      {ys == zs : +List<S.Spot>}
    case N.Idle{}:
      {ys == zs : +List<S.Spot>}
    case N.Even{n}:
      {ys == zs : +List<S.Spot>}
    case N.Pass{+g, +t, j}:
      Swapped(o, zs, N.num(rope, t), N.num(rope, g), ys)

def ArmStep(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +r: B.Work) -> Data:
  Sigma<&2, &2, N.Haul, +h => Sigma<&2, &2, U32, +time => Sigma<&2, &2, M.Item, +last => Sigma<&2, &2, +List<B.Partner>, +qs => Sigma<&2, &2, +List<S.Spot>, +ys =>
    M.Both({r == S.work(b, S.set(i, S.OnClaw{claw(x, time, last, qs, k_next(h, S.c_k(x)), us_next(h, S.c_us(x)))}, ys), i <> done, todo, sold) : B.Work},
      M.Both(N.Hauls(h, S.c_k(x), S.c_us(x), H.helds(o, zs, rope)), M.Both(Shift(o, zs, rope, h, ys),
        M.Both(K.Crew(rope, ws, us_next(h, S.c_us(x)), qs), Cl.Clock(Cl.unit(t), Cl.full(t), time, k_next(h, S.c_k(x)))))))>>>>>

def env(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>) -> H.Env:
  H.Env{t, ps, b, zs, i, o, rope, ws, S.c_us(x), S.c_ps(x)}

def claw_cell(+b: N.Beat, x: S.Claw, +time: U32, +last: M.Item, +qs: +List<B.Partner>, +k: Nat, +us: +List<Nat>) -> {B.Lift{time, last, qs} == S.cell(b, S.OnClaw{claw(x, time, last, qs, k, us)}) : B.Cell}:
  match x:
    case S.Claw{item, time0, last0, ps0, k0, us0, seen}:
      {==}

def claw_up(+b: N.Beat, x: S.Claw, +time: U32, +last: M.Item, +qs: +List<B.Partner>, +k: Nat, +us: +List<Nat>) -> M.No(B.cell_asleep(S.cell(b, S.OnClaw{claw(x, time, last, qs, k, us)}))):
  match x:
    case S.Claw{item, time0, last0, ps0, k0, us0, seen}:
      {==}

def claw_back(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +time: U32, +last: M.Item, +qs: +List<B.Partner>, +k: Nat, +us: +List<Nat>) ->
    {B.settle(i, B.Moved{B.Lift{time, last, qs}, S.work(b, zs, done, todo, sold)}) == S.work(b, S.set(i, S.OnClaw{claw(x, time, last, qs, k, us)}, zs), i <> done, todo, sold) : B.Work}:
  Fl.settled(b, zs, done, todo, sold, i, S.OnClaw{claw(x, time, last, qs, k, us)}, B.Lift{time, last, qs}, claw_cell(b, x, time, last, qs, k, us), claw_up(b, x, time, last, qs, k, us))

# ---- The timer runs ----

def winds(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +e: Cl.Wound(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x))) -> ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.Moved{B.Lift{(S.c_time(x) + Cl.unit(t) : U32), S.c_last(x), S.c_ps(x)}, S.work(b, zs, done, todo, sold)})):
  (+q, (+k, c)) = e
  (N.Wind{}, ((S.c_time(x) + Cl.unit(t) : U32), (S.c_last(x), (S.c_ps(x), (zs, (claw_back(b, zs, done, todo, sold, i, x, (S.c_time(x) + Cl.unit(t) : U32), S.c_last(x), S.c_ps(x), Nat.sub(S.c_k(x), 1n), S.c_us(x)),
    ((%Equal.sym(Nat, S.c_k(x), 2n+q, k) : T.Le(2n, _)
      A.zero_le(q)), ({==}, (H.g_crew(env(t, ps, b, zs, i, x, o, rope, ws), g), (%Equal.sym(Nat, S.c_k(x), 2n+q, k) : Cl.Clock(Cl.unit(t), Cl.full(t), (S.c_time(x) + Cl.unit(t) : U32), Nat.sub(_, 1n))
        c))))))))))

# ---- Nobody can give ----

def rests(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +no: M.No(R.mine(env(t, ps, b, zs, i, x, o, rope, ws))), +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)))) -> ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.Moved{B.Lift{M.lower((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), S.c_last(x), S.c_ps(x)}, S.work(b, zs, done, todo, sold)})):
  (N.Idle{}, (M.lower((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), (S.c_last(x), (S.c_ps(x), (zs, (claw_back(b, zs, done, todo, sold, i, x, M.lower((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), S.c_last(x), S.c_ps(x), 1n, S.c_us(x)),
    ((k, R.stills(env(t, ps, b, zs, i, x, o, rope, ws), g, no)), ({==}, (H.g_crew(env(t, ps, b, zs, i, x, o, rope, ws), g), Cl.stays(Cl.unit(t), Cl.full(t), S.c_time(x), run))))))))))

# ---- Who takes and who gives ----

# p stands for a smelter of the rope with y inside.
def Host(+e: H.Env, +p: B.Partner) -> Data:
  Sigma<&2, &2, S.Stove, +y => M.Both({S.get(H.e_zs(e), U.partner_to(p)) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, M.Both(M.Yes(L.among(U.partner_to(p), H.e_rope(e))), M.Both({H.sees(e, p) == Lo.stat(H.h_of(e, U.partner_to(p)), p) : B.Stat}, {H.h_of(e, U.partner_to(p)) == Pu.ore(H.e_o(e), y) : Nat})))>

def host_of(+e: H.Env, +p: B.Partner, x: Lo.Smelter(H.e_o(e), H.e_zs(e), H.e_rope(e), p, H.sees(e, p))) -> Host(e, p):
  (+y, (+am, (+g, s))) = x
  +h = {H.held_is(H.e_o(e), H.e_zs(e), U.partner_to(p), y, g) : {H.h_of(e, U.partner_to(p)) == Pu.ore(H.e_o(e), y) : Nat}}
  (y, (g, (am, ((%Equal.sym(Nat, H.h_of(e, U.partner_to(p)), Pu.ore(H.e_o(e), y), h) : {H.sees(e, p) == Lo.stat(_, p) : B.Stat}
    s), h))))

def dull_take(+e: H.Env, +p: B.Partner, v: Lo.View(H.e_o(e), H.e_zs(e), H.e_rope(e), p, H.sees(e, p)), +k: M.Yes(B.takes_of(H.sees(e, p)))) -> Host(e, p):
  match v:
    case Inl{y}:
      host_of(e, p, y)
    case Inr{y}:
      (c, d) = y
      Empty.absurd(Host(e, p), U.yes_no(B.takes_of(H.sees(e, p)), k, d))

def dull_give(+e: H.Env, +p: B.Partner, v: Lo.View(H.e_o(e), H.e_zs(e), H.e_rope(e), p, H.sees(e, p)), +k: M.Yes(B.gives_of(H.sees(e, p)))) -> Host(e, p):
  match v:
    case Inl{y}:
      host_of(e, p, y)
    case Inr{y}:
      (c, d) = y
      Empty.absurd(Host(e, p), U.yes_no(B.gives_of(H.sees(e, p)), k, c))

def view(+e: H.Env, +g: H.Good(e), +p: B.Partner, op: U.Of(p, H.e_qs(e))) -> Lo.View(H.e_o(e), H.e_zs(e), H.e_rope(e), p, H.sees(e, p)):
  Lo.views(H.e_t(e), H.e_ps(e), H.e_b(e), H.e_zs(e), H.e_me(e), H.e_o(e), H.e_rope(e), H.e_ws(e), H.e_qs(e), p, H.g_fits(e, g), H.g_crewed(e, g), H.g_ways(e, g), op)

# ---- All hold the same ----

def third(+n: Nat, +m: Nat, +h: M.Yes(Nat.is_eq(Nat.mul(3n, n), Nat.mul(3n, m)))) -> {n == m : Nat}:
  +e = {A.eq_of_is_eq(Nat.mul(3n, n), Nat.mul(3n, m), h) : {Nat.mul(3n, n) == Nat.mul(3n, m) : Nat}}
  A.le_antisym(n, m, Li.third(n, m, (%e : T.Le(Nat.mul(3n, n), _)
    A.le_refl(Nat.mul(3n, n)))), Li.third(m, n, (%e : T.Le(_, Nat.mul(3n, n))
    A.le_refl(Nat.mul(3n, n)))))

def some_one(n: Nat, +h: M.Yes(Bool.not(Nat.is_eq(n, 0n)))) -> T.Le(1n, n):
  match n:
    case 0n:
      h
    case 1n++m:
      A.zero_le(m)

def ten_nine(n: Nat, +h: T.Le(1n+n, 10n)) -> T.Le(n, 9n):
  h

# n1: what p holds, n2: what q holds.
def Load(+e: H.Env, +p: B.Partner, +q: B.Partner) -> Data:
  M.Both(M.Yes(Nat.is_lt(H.h_of(e, U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(e, U.partner_to(q)), 0n))))

def loads(+e: H.Env, +p: B.Partner, +q: B.Partner, +sp: {H.sees(e, p) == Lo.stat(H.h_of(e, U.partner_to(p)), p) : B.Stat}, +sq: {H.sees(e, q) == Lo.stat(H.h_of(e, U.partner_to(q)), q) : B.Stat}, +tp: M.Yes(B.takes_of(H.sees(e, p))), +gq: M.Yes(B.gives_of(H.sees(e, q)))) -> Load(e, p, q):
  ((%sp : M.Yes(B.takes_of(_))
    tp), (%sq : M.Yes(B.gives_of(_))
    gq))

def evens(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t))), +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, +lo: H.Low(env(t, ps, b, zs, i, x, o, rope, ws), p), +hi: H.High(env(t, ps, b, zs, i, x, o, rope, ws), q), op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)), +ld: Load(env(t, ps, b, zs, i, x, o, rope, ws), p, q),
  +eq: {H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)) == H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)) : Nat}, +qe: {qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), None{}, None{}) : +List<B.Partner>}) -> ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.Moved{B.Lift{M.lower((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), En.item(o), qs}, S.work(b, zs, done, todo, sold)})):
  +lt = {Pu.lt_le(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n, M.fst(M.Yes(Nat.is_lt(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), 0n))), ld)) : T.Le(1n+H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n)}
  (N.Even{H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p))}, (M.lower((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), (En.item(o), (qs, (zs, (claw_back(b, zs, done, todo, sold, i, x, M.lower((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), En.item(o), qs, 1n, S.c_us(x)),
    ((k, ((%eq : T.Le(1n, _)
      some_one(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), M.snd(M.Yes(Nat.is_lt(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), 0n))), ld))), (ten_nine(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), lt),
        R.evens(env(t, ps, b, zs, i, x, o, rope, ws), g, p, q, lo, hi, A.le_trans(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 1n+H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n, A.le_succ(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p))), lt), eq, rope, 0n, H.g_seats(env(t, ps, b, zs, i, x, o, rope, ws), g), op, oq)))), ({==},
      ((%Equal.sym(+List<B.Partner>, qs, U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), None{}, None{}), qe) : K.Crew(rope, ws, S.c_us(x), _)
        W.crew_same(rope, ws, S.c_us(x), S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), H.g_crew(env(t, ps, b, zs, i, x, o, rope, ws), g))), Cl.stays(Cl.unit(t), Cl.full(t), S.c_time(x), run))))))))))

# ---- One goes over ----

# Now k visits to go.
def Then(+t: M.Timing, +rope: +List<Nat>, +ws: +List<B.Way>, +us: +List<Nat>, +qs: +List<B.Partner>, +y: U32) -> Data:
  M.Both(K.Crew(rope, ws, us, qs), Cl.Again(Cl.unit(t), Cl.full(t), y))

def len_held(+o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +c: Nat, +a: M.Yes(L.among(c, rope))) -> T.Le(1n+K.place(rope, c), M.len(H.helds(o, zs, rope))):
  %Equal.sym(Nat, M.len(H.helds(o, zs, rope)), M.len(rope), H.len_helds(o, zs, rope)) : T.Le(1n+K.place(rope, c), _)
  W.place_in(rope, c, a)

# The haul in the words of the seam.
def says(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +p: B.Partner, +q: B.Partner, +lo: H.Low(env(t, ps, b, zs, i, x, o, rope, ws), p), +hi: H.High(env(t, ps, b, zs, i, x, o, rope, ws), q), op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)), +ld: Load(env(t, ps, b, zs, i, x, o, rope, ws), p, q), +ap: M.Yes(L.among(U.partner_to(p), rope)), +aq: M.Yes(L.among(U.partner_to(q), rope)),
  +ne: M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))), +j: Nat, +jj: M.Both(T.Le(5n, j), T.Le(j, 6n))) -> N.Hauls(N.Pass{K.place(rope, U.partner_to(q)), K.place(rope, U.partner_to(p)), j}, S.c_k(x), S.c_us(x), H.helds(o, zs, rope)):
  (k, (jj, ((len_held(o, zs, rope, U.partner_to(q), aq), len_held(o, zs, rope, U.partner_to(p), ap)),
    (((%Equal.sym(Nat, N.num(H.helds(o, zs, rope), K.place(rope, U.partner_to(q))), H.held(o, zs, U.partner_to(q)), H.num_held(o, zs, rope, U.partner_to(q), aq)) : T.Le(1n, _)
        some_one(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), M.snd(M.Yes(Nat.is_lt(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), 0n))), ld))),
      (%Equal.sym(Nat, N.num(H.helds(o, zs, rope), K.place(rope, U.partner_to(p))), H.held(o, zs, U.partner_to(p)), H.num_held(o, zs, rope, U.partner_to(p), ap)) : T.Le(1n+_, 10n)
        Pu.lt_le(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n, M.fst(M.Yes(Nat.is_lt(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), 0n))), ld)))),
      (W.apart(rope, U.partner_to(q), U.partner_to(p), ap, ne),
        ((%Equal.sym(Nat, N.num(H.helds(o, zs, rope), K.place(rope, U.partner_to(p))), H.held(o, zs, U.partner_to(p)), H.num_held(o, zs, rope, U.partner_to(p), ap)) : N.Emptiest(_, N.num(S.c_us(x), K.place(rope, U.partner_to(p))), H.helds(o, zs, rope), S.c_us(x))
          R.emptiest(env(t, ps, b, zs, i, x, o, rope, ws), g, p, lo, op)),
        (%Equal.sym(Nat, N.num(H.helds(o, zs, rope), K.place(rope, U.partner_to(q))), H.held(o, zs, U.partner_to(q)), H.num_held(o, zs, rope, U.partner_to(q), aq)) : N.Fullest(_, N.num(S.c_us(x), K.place(rope, U.partner_to(q))), H.helds(o, zs, rope), S.c_us(x))
          R.fullest(env(t, ps, b, zs, i, x, o, rope, ws), g, q, hi, oq))))))))

def flip_no(b: Bool, +n: Nat, +m: Nat, +ne: M.No(Nat.is_eq(n, m)), +q: {Nat.is_eq(m, n) == b : Bool}) -> M.No(Nat.is_eq(m, n)):
  match b:
    case False{}:
      q
    case True{}:
      Empty.absurd(M.No(Nat.is_eq(m, n)), U.yes_no(Nat.is_eq(n, m), (%A.eq_of_is_eq(m, n, q) : M.Yes(Nat.is_eq(_, m))
        A.is_eq_refl(m)), ne))

# The two smelters under their numbers in the rope.
def shifts(+o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +c: Nat, +d: Nat, +j: Nat, +y1: S.Stove, +y2: S.Stove, +ac: M.Yes(L.among(c, rope)), +ad: M.Yes(L.among(d, rope)), +g1: {S.get(zs, c) == Some{S.OnStove{y1}} : Maybe<&2, S.Spot>}, +g2: {S.get(zs, d) == Some{S.OnStove{y2}} : Maybe<&2, S.Spot>}, +ne: M.No(Nat.is_eq(c, d))) ->
    Shift(o, zs, rope, N.Pass{K.place(rope, d), K.place(rope, c), j}, S.set(d, S.OnStove{draw(o, y2)}, S.set(c, S.OnStove{Pu.fill(o, y1)}, zs))):
  %Equal.sym(Nat, N.num(rope, K.place(rope, d)), d, H.name_at(rope, d, ad)) : Swapped(o, zs, N.num(rope, K.place(rope, c)), _, S.set(d, S.OnStove{draw(o, y2)}, S.set(c, S.OnStove{Pu.fill(o, y1)}, zs)))
  %Equal.sym(Nat, N.num(rope, K.place(rope, c)), c, H.name_at(rope, c, ac)) : Swapped(o, zs, _, d, S.set(d, S.OnStove{draw(o, y2)}, S.set(c, S.OnStove{Pu.fill(o, y1)}, zs)))
  (y1, (y2, (g1, (g2, (ne, {==})))))


def went(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +o: En.Ore, +p: B.Partner, +q: B.Partner, +y1: S.Stove, +y2: S.Stove, +qs: +List<B.Partner>, +now: U32, +full: U32, +fits: S.Fits(t, S.kinds(zs), ps),
  +g1: {S.get(zs, U.partner_to(p)) == Some{S.OnStove{y1}} : Maybe<&2, S.Spot>}, +g2: {S.get(zs, U.partner_to(q)) == Some{S.OnStove{y2}} : Maybe<&2, S.Spot>}, +l: M.Yes(Nat.is_lt(Pu.ore(o, y1), 10n)), +ne: M.No(Nat.is_eq(U.partner_to(p), U.partner_to(q)))) ->
    {U.gone(U.partner_to(q), En.item(o), now, full, qs, P.handed(ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), U.partner_to(p), U.partner_dir(p))) ==
      B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(U.partner_to(q), S.OnStove{draw(o, y2)}, S.set(U.partner_to(p), S.OnStove{Pu.fill(o, y1)}, zs)), done, todo, sold)} : B.Moved}:
  %Equal.sym(B.Work, P.handed(ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), U.partner_to(p), U.partner_dir(p)), S.work(b, S.set(U.partner_to(p), S.OnStove{Pu.fill(o, y1)}, zs), done, todo, sold),
      goes_in(t, ps, tk, b, zs, done, todo, sold, i, o, U.partner_to(p), U.partner_dir(p), y1, g1, S.fit_get(t, S.kinds(zs), ps, U.partner_to(p), S.AStove{}, fits, S.get_kind(zs, U.partner_to(p), S.OnStove{y1}, g1)), l)) :
    {U.gone(U.partner_to(q), En.item(o), now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(U.partner_to(q), S.OnStove{draw(o, y2)}, S.set(U.partner_to(p), S.OnStove{Pu.fill(o, y1)}, zs)), done, todo, sold)} : B.Moved}
  goes_out(b, S.set(U.partner_to(p), S.OnStove{Pu.fill(o, y1)}, zs), done, todo, sold, U.partner_to(q), o, y2, now, full, qs,
    Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(U.partner_to(p), S.OnStove{Pu.fill(o, y1)}, zs), U.partner_to(q)), S.get(zs, U.partner_to(q)), Some{S.OnStove{y2}}, S.get_past(zs, U.partner_to(p), U.partner_to(q), S.OnStove{Pu.fill(o, y1)}, ne), g2))

def passes(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, +lo: H.Low(env(t, ps, b, zs, i, x, o, rope, ws), p), +hi: H.High(env(t, ps, b, zs, i, x, o, rope, ws), q), op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)), +ld: Load(env(t, ps, b, zs, i, x, o, rope, ws), p, q), +ap: M.Yes(L.among(U.partner_to(p), rope)), +aq: M.Yes(L.among(U.partner_to(q), rope)),
  +y1: S.Stove, +y2: S.Stove, +g1: {S.get(zs, U.partner_to(p)) == Some{S.OnStove{y1}} : Maybe<&2, S.Spot>}, +g2: {S.get(zs, U.partner_to(q)) == Some{S.OnStove{y2}} : Maybe<&2, S.Spot>}, +l: M.Yes(Nat.is_lt(Pu.ore(o, y1), 10n)),
  +ne: M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))), +qe: {qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>}, ag: Cl.Again(Cl.unit(t), Cl.full(t), ((S.c_time(x) + Cl.unit(t) : U32) - Cl.full(t) : U32))) ->
    ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, U.gone(U.partner_to(q), En.item(o), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, P.handed(ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), U.partner_to(p), U.partner_dir(p))))):
  (+j, (+jj, clock)) = ag
  +ne2 = {flip_no(Nat.is_eq(U.partner_to(p), U.partner_to(q)), U.partner_to(q), U.partner_to(p), ne, {==}) : M.No(Nat.is_eq(U.partner_to(p), U.partner_to(q)))}
  +ys = {S.set(U.partner_to(q), S.OnStove{draw(o, y2)}, S.set(U.partner_to(p), S.OnStove{Pu.fill(o, y1)}, zs)) : +List<S.Spot>}
  %Equal.sym(B.Moved, U.gone(U.partner_to(q), En.item(o), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, P.handed(ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), U.partner_to(p), U.partner_dir(p))), B.Moved{B.Lift{((S.c_time(x) + Cl.unit(t) : U32) - Cl.full(t) : U32), En.item(o), qs}, S.work(b, ys, done, todo, sold)},
    went(t, ps, tk, b, zs, done, todo, sold, i, o, p, q, y1, y2, qs, (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), H.g_fits(env(t, ps, b, zs, i, x, o, rope, ws), g), g1, g2, l, ne2)) : ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, _))
  (N.Pass{K.place(rope, U.partner_to(q)), K.place(rope, U.partner_to(p)), j}, (((S.c_time(x) + Cl.unit(t) : U32) - Cl.full(t) : U32), (En.item(o), (qs, (ys, (claw_back(b, ys, done, todo, sold, i, x, ((S.c_time(x) + Cl.unit(t) : U32) - Cl.full(t) : U32), En.item(o), qs, j, N.moved(S.c_us(x), K.place(rope, U.partner_to(q)), K.place(rope, U.partner_to(p)))),
    (says(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, p, q, lo, hi, op, oq, ld, ap, aq, ne, j, jj), (shifts(o, zs, rope, U.partner_to(p), U.partner_to(q), j, y1, y2, ap, aq, g1, g2, ne2),
      ((%Equal.sym(+List<B.Partner>, qs, U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), Some{U.partner_to(q)}, Some{U.partner_to(p)}), qe) : K.Crew(rope, ws, N.moved(S.c_us(x), K.place(rope, U.partner_to(q)), K.place(rope, U.partner_to(p))), _)
        W.crew_moved(rope, ws, S.c_us(x), S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), U.partner_to(q), U.partner_to(p), H.g_crew(env(t, ps, b, zs, i, x, o, rope, ws), g))), clock)))))))))

# ---- The step ----

def both_not(a: Bool, b: Bool, +h: M.Yes(Bool.not(a) || Bool.not(b)), +ea: M.Yes(a), +eb: M.Yes(b)) -> Empty:
  match a b:
    case True{} True{}:
      A.false_true(h)
    case True{} False{}:
      A.false_true(eb)
    case False{} b:
      A.false_true(ea)

# Not from a smelter to itself.
def other(b: Bool, +e: H.Env, +p: B.Partner, +q: B.Partner, +sp: {H.sees(e, p) == Lo.stat(H.h_of(e, U.partner_to(p)), p) : B.Stat}, +sq: {H.sees(e, q) == Lo.stat(H.h_of(e, U.partner_to(q)), q) : B.Stat}, +l: M.Yes(Nat.is_lt(H.h_of(e, U.partner_to(p)), 10n)),
  +mo: P.Moving(p, q, H.e_ps(e), S.cells(H.e_b(e), H.e_zs(e)), H.e_me(e), En.item(H.e_o(e))), +qb: {Nat.is_eq(U.partner_to(q), U.partner_to(p)) == b : Bool}) -> M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))):
  match b:
    case False{}:
      qb
    case True{}:
      +n = {H.h_of(e, U.partner_to(p)) : Nat}
      +mo1 = {(%sp : M.Yes(Bool.not(Nat.is_eq(U.load_at(H.sees(e, q)), U.load_at(_))) || Bool.not(B.takes_of(H.sees(e, q))))
        mo) : M.Yes(Bool.not(Nat.is_eq(U.load_at(H.sees(e, q)), Nat.mul(3n, n))) || Bool.not(B.takes_of(H.sees(e, q))))}
      +mo2 = {(%sq : M.Yes(Bool.not(Nat.is_eq(U.load_at(_), Nat.mul(3n, n))) || Bool.not(B.takes_of(_)))
        mo1) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, n))) || Bool.not(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n)))}
      +mo3 = {(%Equal.sym(Nat, U.partner_to(q), U.partner_to(p), A.eq_of_is_eq(U.partner_to(q), U.partner_to(p), qb)) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, H.h_of(e, _)))) || Bool.not(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n)))
        mo2) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, H.h_of(e, U.partner_to(q))))) || Bool.not(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n)))}
      +l2 = {(%Equal.sym(Nat, U.partner_to(q), U.partner_to(p), A.eq_of_is_eq(U.partner_to(q), U.partner_to(p), qb)) : M.Yes(Nat.is_lt(H.h_of(e, _), 10n))
        l) : M.Yes(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n))}
      Empty.absurd(M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))), both_not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, H.h_of(e, U.partner_to(q)))), Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n), mo3, A.is_eq_refl(Nat.mul(3n, H.h_of(e, U.partner_to(q)))), l2))

def pull_in(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t))), +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)),
  +tp: M.Yes(B.takes_of(H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p))), +gq: M.Yes(B.gives_of(H.sees(env(t, ps, b, zs, i, x, o, rope, ws), q))), +f1: {B.first_taker(U.sorted(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))) == Some{H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p)} : Maybe<&2, B.Stat>}, +f2: {B.last_giver(U.sorted(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))) == Some{H.sees(env(t, ps, b, zs, i, x, o, rope, ws), q)} : Maybe<&2, B.Stat>},
  +y1: S.Stove, +y2: S.Stove, +g1: {S.get(zs, U.partner_to(p)) == Some{S.OnStove{y1}} : Maybe<&2, S.Spot>}, +g2: {S.get(zs, U.partner_to(q)) == Some{S.OnStove{y2}} : Maybe<&2, S.Spot>}, +ap: M.Yes(L.among(U.partner_to(p), rope)), +aq: M.Yes(L.among(U.partner_to(q), rope)), +sp: {H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p) == Lo.stat(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), p) : B.Stat}, +sq: {H.sees(env(t, ps, b, zs, i, x, o, rope, ws), q) == Lo.stat(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), q) : B.Stat}, +h1: {H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)) == Pu.ore(o, y1) : Nat},
  +ld: Load(env(t, ps, b, zs, i, x, o, rope, ws), p, q), +lp: M.Yes(Nat.is_lt(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n)), how: ({qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, ps, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, out)) |
    ({qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (P.Moving(p, q, ps, S.cells(b, zs), i, En.item(o)) & P.Went(p, q, ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, out)))) -> ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, out)):
  match how:
    case Inl{a}:
      (+qe, kept) = a
      (+same, r) = kept
      (tq, oe) = r
      %Equal.sym(B.Moved, out, B.Moved{B.Lift{M.lower((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), En.item(o), qs}, S.work(b, zs, done, todo, sold)}, oe) : ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, _))
      evens(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, run, p, q, qs, (f1, (ap, sp)), (f2, (aq, sq)), op, oq, ld,
        third(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), (%sp : M.Yes(Nat.is_eq(Nat.mul(3n, H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q))), U.load_at(_)))
          %sq : M.Yes(Nat.is_eq(U.load_at(_), U.load_at(H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p))))
          same)), qe)
    case Inr{a}:
      (+qe, r) = a
      (+mo, oe) = r
      %Equal.sym(B.Moved, out, U.gone(U.partner_to(q), En.item(o), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, P.handed(ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), U.partner_to(p), U.partner_dir(p))), oe) : ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, _))
      passes(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, p, q, qs, (f1, (ap, sp)), (f2, (aq, sq)), op, oq, ld, ap, aq, y1, y2, g1, g2, (%h1 : M.Yes(Nat.is_lt(_, 10n))
          lp), other(Nat.is_eq(U.partner_to(q), U.partner_to(p)), env(t, ps, b, zs, i, x, o, rope, ws), p, q, sp, sq, lp, mo, {==}), qe, Cl.again(Cl.unit(t), Cl.full(t), S.c_time(x), Cl.pace(t), tf, run))

def two_up(n: Nat) -> M.No(Nat.is_lt(2n+n, 2n)):
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

def pulls(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t))), +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)),
  +tp: M.Yes(B.takes_of(H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p))), +gq: M.Yes(B.gives_of(H.sees(env(t, ps, b, zs, i, x, o, rope, ws), q))), +f1: {B.first_taker(U.sorted(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))) == Some{H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p)} : Maybe<&2, B.Stat>}, +f2: {B.last_giver(U.sorted(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))) == Some{H.sees(env(t, ps, b, zs, i, x, o, rope, ws), q)} : Maybe<&2, B.Stat>},
  hp: Host(env(t, ps, b, zs, i, x, o, rope, ws), p), hq: Host(env(t, ps, b, zs, i, x, o, rope, ws), q), how: ({qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, ps, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, out)) |
    ({qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (P.Moving(p, q, ps, S.cells(b, zs), i, En.item(o)) & P.Went(p, q, ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, out)))) -> ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, out)):
  (+y1, (+g1, (+ap, (+sp, h1)))) = hp
  (+y2, (+g2, (+aq, (+sq, h2)))) = hq
  +ld = {loads(env(t, ps, b, zs, i, x, o, rope, ws), p, q, sp, sq, tp, gq) : Load(env(t, ps, b, zs, i, x, o, rope, ws), p, q)}
  pull_in(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, tf, run, out, p, q, qs, op, oq, tp, gq, f1, f2, y1, y2, g1, g2, ap, aq, sp, sq, h1, ld, M.fst(M.Yes(Nat.is_lt(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(env(t, ps, b, zs, i, x, o, rope, ws), U.partner_to(q)), 0n))), ld), how)

def pulled_go(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t))), +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, 
  +tp: M.Yes(B.takes_of(H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p))), +gq: M.Yes(B.gives_of(H.sees(env(t, ps, b, zs, i, x, o, rope, ws), q))), +f1: {B.first_taker(U.sorted(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))) == Some{H.sees(env(t, ps, b, zs, i, x, o, rope, ws), p)} : Maybe<&2, B.Stat>}, +f2: {B.last_giver(U.sorted(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))) == Some{H.sees(env(t, ps, b, zs, i, x, o, rope, ws), q)} : Maybe<&2, B.Stat>},
  how: ({qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, ps, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, out)) |
    ({qs == U.after(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o), Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (P.Moving(p, q, ps, S.cells(b, zs), i, En.item(o)) & P.Went(p, q, ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), qs, out))), ops: U.Of(p, S.c_ps(x)) & U.Of(p, S.c_ps(x)), oqs: U.Of(q, S.c_ps(x)) & U.Of(q, S.c_ps(x))) -> ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, out)):
  (a, c) = ops
  (d, e) = oqs
  pulls(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, tf, run, out, p, q, qs, a, d, tp, gq, f1, f2, dull_take(env(t, ps, b, zs, i, x, o, rope, ws), p, view(env(t, ps, b, zs, i, x, o, rope, ws), g, p, c), tp), dull_give(env(t, ps, b, zs, i, x, o, rope, ws), q, view(env(t, ps, b, zs, i, x, o, rope, ws), g, q, e), gq), how)

def pulled(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t))), +out: B.Moved, h: P.Pulled(S.c_ps(x), ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), out)) -> ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, out)):
  (+p, h1) = h
  (+q, h2) = h1
  (+qs, h3) = h2
  (ofs, h4) = h3
  (op, oq) = ofs
  (tg, h5) = h4
  (+tp, gq) = tg
  (fo, how) = h5
  (+f1, f2) = fo
  pulled_go(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, tf, run, out, p, q, qs, tp, gq, f1, f2, how, K.of_twice(p, S.c_ps(x), op), K.of_twice(q, S.c_ps(x), oq))

def acts(b1: Bool, +t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +k: {S.c_k(x) == 1n : Nat}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t))), +can: {R.mine(env(t, ps, b, zs, i, x, o, rope, ws)) == b1 : Bool}) ->
    ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.act(B.chosen(b1, En.item(o), B.stats(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, S.work(b, zs, done, todo, sold)))):
  match b1:
    case False{}:
      rests(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, can, run)
    case True{}:
      pulled(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, tf, run, B.sorted_move(En.item(o), B.sort(B.bump(B.stats(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))), Nil{}), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), ps, tk, i, S.work(b, zs, done, todo, sold)),
        P.pull_is(S.c_ps(x), ps, tk, i, En.item(o), S.work(b, zs, done, todo, sold), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.valves_at(t, b, zs, ps, H.g_fits(env(t, ps, b, zs, i, x, o, rope, ws), g)), can))

def full_go(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +run: M.No(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t))), h: M.Both({S.c_k(x) == 1n : Nat}, T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))))) ->
    ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.act(B.chosen(R.mine(env(t, ps, b, zs, i, x, o, rope, ws)), En.item(o), B.stats(S.c_ps(x), ps, S.cells(b, zs), i, En.item(o))), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, S.work(b, zs, done, todo, sold)))):
  (+k, tf) = h
  acts(R.mine(env(t, ps, b, zs, i, x, o, rope, ws)), t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, k, tf, run, {==})

def runs(r: Bool, +t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>, +g: H.Good(env(t, ps, b, zs, i, x, o, rope, ws)), +cl: Cl.Clock(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x)), +run: {U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)) == r : Bool}) ->
    ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.lifting(False{}, r, Some{En.item(o)}, S.c_time(x), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, S.work(b, zs, done, todo, sold)))):
  match r:
    case True{}:
      winds(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, Cl.wound(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x), Cl.pace(t), cl, run))
    case False{}:
      full_go(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, g, run, Cl.at_one(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x), Cl.pace(t), cl, run))

# ---- It has two neighbours ----

def few_go(+a: Nat, +c: Nat, +y: B.Partner, b1: Bool, +h: M.Yes(b1 || K.has(c, Nil{})), +qa: M.Yes(Nat.is_eq(U.partner_to(y), a) || K.has(a, Nil{})), +ne: M.No(Nat.is_eq(a, c)), +q: {Nat.is_eq(U.partner_to(y), c) == b1 : Bool}, b2: Bool, +q2: {Nat.is_eq(U.partner_to(y), a) == b2 : Bool}) -> Empty:
  match b1 b2:
    case False{} b2:
      A.false_true(h)
    case True{} False{}:
      A.false_true((%q2 : M.Yes(_ || K.has(a, Nil{}))
        qa))
    case True{} True{}:
      U.yes_no(Nat.is_eq(a, c), (%A.eq_of_is_eq(U.partner_to(y), c, q) : M.Yes(Nat.is_eq(a, _))
        %A.eq_of_is_eq(U.partner_to(y), a, q2) : M.Yes(Nat.is_eq(_, U.partner_to(y)))
        A.is_eq_refl(U.partner_to(y))), ne)

def not_no(b: Bool, +h: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), A.false_true(h))
    case False{}:
      {==}

def many(rope: +List<Nat>, qs: +List<B.Partner>, +p: M.Yes(H.pair(rope)), +h: M.Yes(K.all_has(rope, qs))) -> M.No(Nat.is_lt(List.length(&2, B.Partner, qs), 2n)):
  match rope qs:
    case Nil{} qs:
      Empty.absurd(M.No(Nat.is_lt(List.length(&2, B.Partner, qs), 2n)), A.false_true(p))
    case Con{+a, Nil{}} qs:
      Empty.absurd(M.No(Nat.is_lt(List.length(&2, B.Partner, qs), 2n)), A.false_true(p))
    case Con{+a, Con{+c, +r}} Nil{}:
      Empty.absurd(M.No(Nat.is_lt(0n, 2n)), A.false_true(h))
    case Con{+a, Con{+c, +r}} Con{+y, Nil{}}:
      Empty.absurd(M.No(Nat.is_lt(1n, 2n)), few_go(a, c, y, Nat.is_eq(U.partner_to(y), c), L.and_l(K.has(c, Con{y, Nil{}}), K.all_has(r, Con{y, Nil{}}), L.and_r(K.has(a, Con{y, Nil{}}), K.all_has(Con{c, r}, Con{y, Nil{}}), h)),
        L.and_l(K.has(a, Con{y, Nil{}}), K.all_has(Con{c, r}, Con{y, Nil{}}), h), not_no(Nat.is_eq(a, c), p), {==}, Nat.is_eq(U.partner_to(y), a), {==}))
    case Con{+a, Con{+c, +r}} Con{+y, Con{+z, +q}}:
      two_up(List.length(&2, B.Partner, q))

def update_is(t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +i: Nat, +j: M.Item, x: S.Claw, +w: B.Work) ->
    {B.update(Some{B.lifter_part(t, Some{j})}, S.cell(b, S.OnClaw{x}), ps, tk, i, w) == B.lifting(Nat.is_lt(List.length(&2, B.Partner, S.c_ps(x)), 2n), U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), Some{j}, S.c_time(x), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, w) : B.Moved}:
  match t x:
    case M.Float{} S.Claw{item, +time, +last, +qs, k, us, seen}:
      {==}
    case M.Nominal{} S.Claw{item, +time, +last, +qs, k, us, seen}:
      {==}

law arm_goes:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +tk: B.Tick
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +i: Nat
  for +x: S.Claw
  for +o: En.Ore
  for +rope: +List<Nat>
  for +ws: +List<B.Way>
  for +p: B.Part
  for +g: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}
  for +q: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}
  for +ft: S.Fit(t, S.AClaw{En.item(o)}, p)
  for +good: H.Good(env(t, ps, b, zs, i, x, o, rope, ws))
  for +cl: Cl.Clock(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x))
  ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)))

def arm_goes(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, p, g, q, ft, good, cl):
  %Equal.sym(B.Work, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)), B.settle(i, B.update(Some{p}, S.cell(b, S.OnClaw{x}), ps, tk, i, S.work(b, zs, done, todo, sold))), Fl.next_is(ps, tk, b, zs, done, i, todo, sold, S.OnClaw{x}, p, g, q)) : ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, _)
  %Equal.sym(B.Part, p, B.lifter_part(t, Some{En.item(o)}), ft) : ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.update(Some{_}, S.cell(b, S.OnClaw{x}), ps, tk, i, S.work(b, zs, done, todo, sold))))
  %Equal.sym(B.Moved, B.update(Some{B.lifter_part(t, Some{En.item(o)})}, S.cell(b, S.OnClaw{x}), ps, tk, i, S.work(b, zs, done, todo, sold)), B.lifting(Nat.is_lt(List.length(&2, B.Partner, S.c_ps(x)), 2n), U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), Some{En.item(o)}, S.c_time(x), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, S.work(b, zs, done, todo, sold)), update_is(t, ps, tk, b, i, En.item(o), x, S.work(b, zs, done, todo, sold))) : ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, _))
  %Equal.sym(Bool, Nat.is_lt(List.length(&2, B.Partner, S.c_ps(x)), 2n), False{}, many(rope, S.c_ps(x), H.g_pair(env(t, ps, b, zs, i, x, o, rope, ws), good), H.g_has(env(t, ps, b, zs, i, x, o, rope, ws), good))) : ArmStep(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, B.settle(i, B.lifting(_, U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), Some{En.item(o)}, S.c_time(x), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, S.work(b, zs, done, todo, sold))))
  runs(U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, good, cl, {==})
