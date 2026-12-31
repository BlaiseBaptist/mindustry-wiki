CTX="+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +x: S.Claw, +o: En.Ore, +rope: +List<Nat>, +ws: +List<B.Way>"
ctx="t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws"
W="S.work(b, zs, done, todo, sold)"
CE="S.cells(b, zs)"
IT="En.item(o)"
NOW="(S.c_time(x) + Cl.unit(t) : U32)"
EV="env(t, ps, b, zs, i, x, o, rope, ws)"
STEP=f"ArmStep({ctx}, RR)"
AFT="+qs: +List<B.Partner>"
o='''import Base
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

def put_is(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +k: Nat, +s: S.Spot) -> {B.stored(Some{S.cell(b, s)}, False{}, Some{k}, WW) == S.work(b, S.set(k, s, zs), done, todo, sold) : B.Work}:
  Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, todo, sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, zs), k, S.cell(b, s)), S.cells(b, S.set(k, s, zs)),
    Equal.sym(+List<B.Cell>, S.cells(b, S.set(k, s, zs)), List.set(&2, B.Cell, S.cells(b, zs), k, S.cell(b, s)), S.set_cell(b, zs, k, s)))

def goes_out(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +k: Nat, +o: En.Ore, +y: S.Stove, +now: U32, +full: U32, +qs: +List<B.Partner>, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}) ->
    {U.gone(k, En.item(o), now, full, qs, WW) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold)} : B.Moved}:
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, S.cells(b, zs), k), Some{S.cell(b, S.OnStove{y})}, S.get_cell(b, zs, k, S.OnStove{y}, g)) :
    {B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, B.stored(B.less_one(_, En.item(o)), False{}, Some{k}, WW)} == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold)} : B.Moved}
  %Equal.sym(Maybe<&2, B.Cell>, B.less_one(Some{S.cell(b, S.OnStove{y})}, En.item(o)), Some{S.cell(b, S.OnStove{draw(o, y)})}, drawn(b, o, y)) :
    {B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, B.stored(_, False{}, Some{k}, WW)} == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold)} : B.Moved}
  Equal.cong(B.Work, B.Moved, z => B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, z}, B.stored(Some{S.cell(b, S.OnStove{draw(o, y)})}, False{}, Some{k}, WW), S.work(b, S.set(k, S.OnStove{draw(o, y)}, zs), done, todo, sold), put_is(b, zs, done, todo, sold, k, S.OnStove{draw(o, y)}))

def hand_oven(t: M.Timing, +near: +List<B.Way>, +ps: +List<B.Part>, +tk: B.Tick, +k: Nat, +c: B.Cell, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) ->
    {B.hand(3n, ps, tk, Some{k}, Some{S.oven(t, near)}, Some{c}, dir, f, item, w) == Mo.arrive(Some{S.oven(t, near)}, Some{k}, Some{c}, dir, f, item, tk, w) : B.Work}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def goes_in(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +me: Nat, +o: En.Ore, +k: Nat, +dir: Game.Rot, +y: S.Stove, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, f: S.Fitted(t, S.AStove{}, List.get(&2, B.Part, ps, k)), +l: M.Yes(Nat.is_lt(Pu.ore(o, y), 10n))) ->
    {P.handed(ps, tk, me, En.item(o), WW, k, dir) == S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold) : B.Work}:
  (+p, (+gp, ft)) = f
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, S.cells(b, zs), k), Some{S.cell(b, S.OnStove{y})}, S.get_cell(b, zs, k, S.OnStove{y}, g)) :
    {B.hand(3n, ps, tk, Some{k}, List.get(&2, B.Part, ps, k), _, dir, B.plain(me), En.item(o), WW) == S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold) : B.Work}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, ps, k), Some{S.oven(t, S.near_of(p))}, (%ft : {List.get(&2, B.Part, ps, k) == Some{_} : Maybe<&2, B.Part>}
      gp)) :
    {B.hand(3n, ps, tk, Some{k}, _, Some{S.cell(b, S.OnStove{y})}, dir, B.plain(me), En.item(o), WW) == S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold) : B.Work}
  Equal.trans(B.Work, B.hand(3n, ps, tk, Some{k}, Some{S.oven(t, S.near_of(p))}, Some{S.cell(b, S.OnStove{y})}, dir, B.plain(me), En.item(o), WW),
    Mo.arrive(Some{S.oven(t, S.near_of(p))}, Some{k}, Some{S.cell(b, S.OnStove{y})}, dir, B.plain(me), En.item(o), tk, WW), S.work(b, S.set(k, S.OnStove{Pu.fill(o, y)}, zs), done, todo, sold),
    hand_oven(t, S.near_of(p), ps, tk, k, S.cell(b, S.OnStove{y}), dir, B.plain(me), En.item(o), WW), Pu.in_stove(t, S.near_of(p), b, k, dir, B.plain(me), o, tk, zs, done, todo, sold, y, l))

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

def ArmStep(CTX, +r: B.Work) -> Data:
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
    {B.settle(i, B.Moved{B.Lift{time, last, qs}, WW}) == S.work(b, S.set(i, S.OnClaw{claw(x, time, last, qs, k, us)}, zs), i <> done, todo, sold) : B.Work}:
  Fl.settled(b, zs, done, todo, sold, i, S.OnClaw{claw(x, time, last, qs, k, us)}, B.Lift{time, last, qs}, claw_cell(b, x, time, last, qs, k, us), claw_up(b, x, time, last, qs, k, us))

# ---- The timer runs ----

def winds(CTX, +g: H.Good(EV), +e: Cl.Wound(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x))) -> ST(B.settle(i, B.Moved{B.Lift{NOW, S.c_last(x), S.c_ps(x)}, WW})):
  (+q, (+k, c)) = e
  (N.Wind{}, (NOW, (S.c_last(x), (S.c_ps(x), (zs, (claw_back(b, zs, done, todo, sold, i, x, NOW, S.c_last(x), S.c_ps(x), Nat.sub(S.c_k(x), 1n), S.c_us(x)),
    ((%Equal.sym(Nat, S.c_k(x), 2n+q, k) : T.Le(2n, _)
      A.zero_le(q)), ({==}, (H.g_crew(EV, g), (%Equal.sym(Nat, S.c_k(x), 2n+q, k) : Cl.Clock(Cl.unit(t), Cl.full(t), NOW, Nat.sub(_, 1n))
        c)))))))))

# ---- Nobody can give ----

def rests(CTX, +g: H.Good(EV), +k: {S.c_k(x) == 1n : Nat}, +no: M.No(R.mine(EV)), +run: M.No(U32.is_lt(NOW, Cl.full(t)))) -> ST(B.settle(i, B.Moved{B.Lift{M.lower(NOW, Cl.full(t)), S.c_last(x), S.c_ps(x)}, WW})):
  (N.Idle{}, (M.lower(NOW, Cl.full(t)), (S.c_last(x), (S.c_ps(x), (zs, (claw_back(b, zs, done, todo, sold, i, x, M.lower(NOW, Cl.full(t)), S.c_last(x), S.c_ps(x), 1n, S.c_us(x)),
    ((k, R.stills(EV, g, no)), ({==}, (H.g_crew(EV, g), Cl.stays(Cl.unit(t), Cl.full(t), S.c_time(x), run))))))))))

# ---- Who takes and who gives ----

# p stands for a smelter of the rope with y inside.
def Host(+e: H.Env, +p: B.Partner) -> Data:
  Sigma<&2, &2, S.Stove, +y => M.Both({S.get(H.e_zs(e), U.partner_to(p)) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, M.Both(M.Yes(L.among(U.partner_to(p), H.e_rope(e))), M.Both({H.sees(e, p) == Lo.stat(H.h_of(e, U.partner_to(p)), p) : B.Stat}, {H.h_of(e, U.partner_to(p)) == Pu.ore(H.e_o(e), y) : Nat})))>

def host_of(+e: H.Env, +p: B.Partner, x: Lo.Smelter(H.e_o(e), H.e_zs(e), H.e_rope(e), p, H.sees(e, p))) -> Host(e, p):
  (+y, (+am, (+g, s))) = x
  +h = {H.held_is(H.e_o(e), H.e_zs(e), U.partner_to(p), y, g) : {H.h_of(e, U.partner_to(p)) == Pu.ore(H.e_o(e), y) : Nat}}
  (y, (g, (am, ((%Equal.sym(Nat, H.h_of(e, U.partner_to(p)), Pu.ore(H.e_o(e), y), h) : {H.sees(e, p) == Lo.stat(_, p) : B.Stat}
    s), h))))

def dull_go(+e: H.Env, +p: B.Partner, +a: Bool, v: Lo.View(H.e_o(e), H.e_zs(e), H.e_rope(e), p, H.sees(e, p)), +k: M.Yes(B.takes_of(H.sees(e, p)))) -> Host(e, p):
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

def evens(CTX, +g: H.Good(EV), +k: {S.c_k(x) == 1n : Nat}, +run: M.No(U32.is_lt(NOW, Cl.full(t))), +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, +lo: H.Low(EV, p), +hi: H.High(EV, q), op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)), +ld: Load(EV, p, q),
  +eq: {H.h_of(EV, U.partner_to(q)) == H.h_of(EV, U.partner_to(p)) : Nat}, +qe: {qs == U.after(S.c_ps(x), ps, CE, i, IT, None{}, None{}) : +List<B.Partner>}) -> ST(B.settle(i, B.Moved{B.Lift{M.lower(NOW, Cl.full(t)), IT, qs}, WW})):
  +lt = {Pu.lt_le(H.h_of(EV, U.partner_to(p)), 10n, M.fst(M.Yes(Nat.is_lt(H.h_of(EV, U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(EV, U.partner_to(q)), 0n))), ld)) : T.Le(1n+H.h_of(EV, U.partner_to(p)), 10n)}
  (N.Even{H.h_of(EV, U.partner_to(p))}, (M.lower(NOW, Cl.full(t)), (IT, (qs, (zs, (claw_back(b, zs, done, todo, sold, i, x, M.lower(NOW, Cl.full(t)), IT, qs, 1n, S.c_us(x)),
    ((k, ((%eq : T.Le(1n, _)
      some_one(H.h_of(EV, U.partner_to(q)), M.snd(M.Yes(Nat.is_lt(H.h_of(EV, U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(EV, U.partner_to(q)), 0n))), ld))), (ten_nine(H.h_of(EV, U.partner_to(p)), lt),
        R.evens(EV, g, p, q, lo, hi, A.le_trans(H.h_of(EV, U.partner_to(p)), 1n+H.h_of(EV, U.partner_to(p)), 10n, A.le_succ(H.h_of(EV, U.partner_to(p))), lt), eq, rope, 0n, H.g_seats(EV, g), op, oq)))), ({==},
      ((%Equal.sym(+List<B.Partner>, qs, U.after(S.c_ps(x), ps, CE, i, IT, None{}, None{}), qe) : K.Crew(rope, ws, S.c_us(x), _)
        W.crew_same(rope, ws, S.c_us(x), S.c_ps(x), ps, CE, i, IT, H.g_crew(EV, g))), Cl.stays(Cl.unit(t), Cl.full(t), S.c_time(x), run))))))))))
'''
rep=[("CTX",CTX),("EV",EV),("NOW",NOW),("WW",W),("IT",IT),("CE",CE)]
import re
def sub(s):
    s=re.sub(r"ST\(","ArmStep("+ctx+", ",s)
    for a,b in rep: s=re.sub(r"\b"+a+r"\b",lambda m:b,s)
    return s
o=sub(o).replace("def dull_go(+e: H.Env, +p: B.Partner, +a: Bool, v:","def dull_take(+e: H.Env, +p: B.Partner, v:")
def bal(s):
    out=[]
    for blk in s.split("\n\n"):
        n=blk.count("(")-blk.count(")")
        if n and blk.lstrip().startswith("def "):
            b=blk.rstrip(")")
            blk=b+")"*(len(blk)-len(b)+n)
        out.append(blk)
    return "\n\n".join(out)
exec(open("/tmp/claude-0/s/432977924524/scratchpad/arm2.py").read()) if __import__("os").path.exists("/tmp/claude-0/s/432977924524/scratchpad/arm2.py") else None
open("/home/user/mindustry-wiki/model/NetArm.bend","w").write(bal(o.rstrip())+chr(10))
