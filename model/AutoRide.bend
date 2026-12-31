import Base
import ./AnySupply.bend as S9
import ./Arith.bend as A
import ./AutoBooks.bend as Bk
import ./AutoCaps.bend as Ca
import ./AutoDay.bend as Dy
import ./AutoFed.bend as Fe
import ./AutoInlet.bend as In
import ./AutoMorn.bend as Mr
import ./AutoNight.bend as Ni
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoTally.bend as Ta
import ./AutoTie.bend as Ti
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Ports.bend as P
import ./Rate.bend as R
import ./ThreeDebt.bend as Dt
import ./ThreeRide.bend as Ri
import ./ThreeTick.bend as Tk
import ./Timing.bend as T

# All ticks of a checked print: what is kept between two ticks, and that each
# tick keeps it, whatever comes in.

# What stays the same. n1 in 1 + p1 ticks: the coal that is guaranteed, n2 in
# 1 + p2: the sand.
type Aim is Data:
  Aim{p: Pl.Plan, parts: +List<B.Part>, ts: M.Timing, o: U32, g: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, jc: Nat, qc: Bool, js: Nat, qs: Bool, enc: Maybe<&2, Nat>, dic: Game.Rot, bac: Nat, ens: Maybe<&2, Nat>, dis: Game.Rot, bas: Nat, z: Pu.Sizes, top: Nat, n1: Nat, p1: Nat, n2: Nat, p2: Nat}

# nc and ns: the work held as coal and as sand, as the count takes it.
type Mind is Data:
  Mind{cells: +List<B.Cell>, order: +List<Nat>, clock: Nat, warm: Bool, l1: Nat, l2: Nat, d1: Nat, d2: Nat, xs: +List<Sp.Spot>, gc: Nat, gs: Nat, nc: Nat, ns: Nat, c: R.Rate, d: R.Rate}

def Facts(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat) -> Data:
  M.Both(Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), M.Both({List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, M.Both({List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, M.Both(M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), M.Both(M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), M.Both(M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), M.Both(M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), M.Both(M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), M.Both(M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), M.Both(M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), M.Both(M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), M.Both(Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), M.Both(T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), M.Both({Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, M.Both(T.Le(1n, m), M.Both(T.Le(owed, Nat.mul(m, Pl.p_k(p))), M.Both(Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), M.Both(T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})))))))))))))))))))))

# Before the first tick nothing counts.
def start(warm: Bool, +s: Nat) -> Nat:
  match warm:
    case True{}:
      s
    case False{}:
      0n

# In the first tick a smelter does nothing yet, so only what is owed counts.
def turned(warm: Bool, +s: Nat, +owed: Nat, +done: Nat) -> Nat:
  match warm:
    case True{}:
      s
    case False{}:
      Nat.sub(owed, done)

def Inv(+t: M.Timing, a: Aim, g: Mind, r: Ri.Ride) -> Data:
  match a g r:
    case Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2} Mind{+cells, +order, +clock, +warm, +l1, +l2, +d1, +d2, +xs, +gc, +gs, +nc, +ns, +c, +d} Ri.Ride{+w, +pl, +s}:
      M.Both({ts == t : M.Timing}, M.Both({B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]} == pl : B.Plant}, M.Both({B.State{cells, order, [l1, l2], clock, warm, False{}} == s : B.State}, M.Both(Facts(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2), M.Both(T.Le(clock, 19n), M.Both(Mr.Morn(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, 1n+top, B.later(clock), cells, order, xs, gc, gs), M.Both(T.Le(nc, start(warm, Ta.sum(xs, Ta.InLine{M.Coal{}, m}))), M.Both(T.Le(ns, start(warm, Ta.sum(xs, Ta.InLine{M.Sand{}, m}))), M.Both(Ri.Side(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), Ri.Side(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})))))))))))

def owes(a: Aim) -> Nat:
  match a:
    case Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2}:
      owed

def part(a: Aim) -> Nat:
  match a:
    case Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2}:
      m

def coal_most(a: Aim) -> Nat:
  match a:
    case Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2}:
      Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})))

def sand_most(a: Aim) -> Nat:
  match a:
    case Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2}:
      Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})))

def size(a: Aim) -> Nat:
  match a:
    case Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2}:
      List.length(&2, Sp.Spot, Pl.p_kinds(p))

def coal_on(g: Mind) -> Nat:
  match g:
    case Mind{+cells, +order, +clock, +warm, +l1, +l2, +d1, +d2, +xs, +gc, +gs, +nc, +ns, +c, +d}:
      nc

def sand_on(g: Mind) -> Nat:
  match g:
    case Mind{+cells, +order, +clock, +warm, +l1, +l2, +d1, +d2, +xs, +gc, +gs, +nc, +ns, +c, +d}:
      ns

def done_on(g: Mind) -> Nat:
  match g:
    case Mind{+cells, +order, +clock, +warm, +l1, +l2, +d1, +d2, +xs, +gc, +gs, +nc, +ns, +c, +d}:
      Ta.sum(xs, Ta.Worth{})

# A tick from r to y with w steps of work, in which si silicon leaves.
def Step(+t: M.Timing, +a: Aim, +g: Mind, +r: Ri.Ride, +y: Ri.Ride, +w: Nat, +si: Nat) -> Data:
  Sigma<&2, &2, Mind, +h => M.Both(Inv(t, a, h, y), M.Both(Tk.Lined(coal_on(g), coal_on(h), owes(a), Nat.mul(part(a), w), coal_most(a)), M.Both(Tk.Lined(sand_on(g), sand_on(h), owes(a), Nat.mul(part(a), w), sand_most(a)), M.Both(Tk.Cause(owes(a), Nat.mul(part(a), w), coal_on(h), coal_most(a), sand_on(h), sand_most(a)), Bk.Honest(t, Nat.add(w, done_on(g)), Nat.add(Nat.mul(40n, si), done_on(h)))))))>

# ---- The first tick ----

def other(+d: Nat, +a: Nat, +e: {Nat.is_le(d, a) == False{} : Bool}, o: {Nat.is_le(d, a) == True{} : Bool} | {Nat.is_lt(a, d) == True{} : Bool}) -> T.Le(a, d):
  match o:
    case Inl{+x}:
      Empty.absurd(T.Le(a, d), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(d, a), False{}, Equal.sym(Bool, Nat.is_le(d, a), True{}, x), e)))
    case Inr{+x}:
      A.lt_le(a, d, x)

def back_at(b: Bool, +a: Nat, +d: Nat, +e: {Nat.is_le(d, a) == b : Bool}) -> M.Both(T.Le(a, Nat.add(Nat.sub(a, d), d)), T.Le(Nat.sub(a, d), a)):
  match b:
    case True{}:
      +u = {Nat.sub(a, d) : Nat}
      +q = {A.add_sub_of_le(d, a, e) : {Nat.add(d, Nat.sub(a, d)) == a : Nat}}
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [a, d, u], (A.le_of_eq(a, Nat.add(d, u), Equal.sym(Nat, Nat.add(d, u), a, q)), Unit{}), {==}),
        T.lin(T.Claim{T.V{2n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}], [a, d, u], (A.le_of_eq(Nat.add(d, u), a, q), Unit{}), {==}))
    case False{}:
      %Equal.sym(Nat, Nat.sub(a, d), 0n, S9.sub_none(a, d, e)) : M.Both(T.Le(a, Nat.add(_, d)), T.Le(_, a))
      (other(d, a, e, A.le_or_gt(d, a)), A.zero_le(a))

def back(+a: Nat, +d: Nat) -> M.Both(T.Le(a, Nat.add(Nat.sub(a, d), d)), T.Le(Nat.sub(a, d), a)):
  back_at(Nat.is_le(d, a), a, d, {==})

def sub_at(q: Bool, +a: Nat, +d: Nat, +b: Nat, +e: {Nat.is_le(d, a) == q : Bool}, +h: T.Le(a, Nat.add(b, d))) -> T.Le(Nat.sub(a, d), b):
  match q:
    case True{}:
      +u = {Nat.sub(a, d) : Nat}
      T.lin(T.Claim{T.V{2n}, T.V{3n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}], [a, d, u, b], (A.le_of_eq(Nat.add(d, u), a, A.add_sub_of_le(d, a, e)), (h, Unit{})), {==})
    case False{}:
      %Equal.sym(Nat, Nat.sub(a, d), 0n, S9.sub_none(a, d, e)) : T.Le(_, b)
      A.zero_le(b)

def sub_low(+a: Nat, +d: Nat, +b: Nat, +h: T.Le(a, Nat.add(b, d))) -> T.Le(Nat.sub(a, d), b):
  sub_at(Nat.is_le(d, a), a, d, b, {==}, h)

# The number that counts after a tick, and that the print holds it.
def Turned(+warm: Bool, +n: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Data:
  M.Both(Tk.Lined(n, turned(warm, b, owed, done), owed, done, full), T.Le(turned(warm, b, owed, done), b))

def cold_line(+n: Nat, +owed: Nat, +done: Nat, +h: T.Le(n, 0n)) -> T.Le(Nat.add(n, owed), Nat.add(Nat.sub(owed, done), done)):
  A.le_trans(Nat.add(n, owed), owed, Nat.add(Nat.sub(owed, done), done), A.add_le_add(n, 0n, owed, owed, h, A.le_refl(owed)), M.fst(T.Le(owed, Nat.add(Nat.sub(owed, done), done)), T.Le(Nat.sub(owed, done), owed), back(owed, done)))

def turn_line(warm: Bool, +n: Nat, +a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, +h: T.Le(n, start(warm, a)), +of: T.Le(1n+owed, full), k: Dy.Kept(a, b, owed, done, full)) -> Turned(warm, n, b, owed, done, full):
  match warm k:
    case True{} Inl{+x}:
      (Inl{A.le_trans(Nat.add(n, owed), Nat.add(a, owed), Nat.add(b, done), A.add_le_add(n, a, owed, owed, h, A.le_refl(owed)), x)}, A.le_refl(b))
    case True{} Inr{+x}:
      (Inr{x}, A.le_refl(b))
    case False{} Inl{+x}:
      (Inl{cold_line(n, owed, done, h)}, sub_low(owed, done, b, A.le_trans(owed, Nat.add(a, owed), Nat.add(b, done), A.le_add_l(a, owed), x)))
    case False{} Inr{+x}:
      (Inl{cold_line(n, owed, done, h)}, A.le_trans(Nat.sub(owed, done), owed, b, M.snd(T.Le(owed, Nat.add(Nat.sub(owed, done), done)), T.Le(Nat.sub(owed, done), owed), back(owed, done)), A.le_trans(owed, full, b, A.le_trans(owed, 1n+owed, full, A.le_succ(owed), of), x)))

def turn_cause(warm: Bool, +owed: Nat, +done: Nat, +c: Nat, +cf: Nat, +s: Nat, +sf: Nat, +of: T.Le(1n+owed, cf), k: Dy.Cold(warm, owed, done, c, cf, s, sf)) -> Tk.Cause(owed, done, turned(warm, c, owed, done), cf, turned(warm, s, owed, done), sf):
  match warm k:
    case w Inl{+x}:
      Inl{x}
    case True{} Inr{Inl{+x}}:
      Empty.absurd(Tk.Cause(owed, done, c, cf, s, sf), A.true_false(x))
    case True{} Inr{Inr{Inl{+x}}}:
      Inr{Inl{x}}
    case True{} Inr{Inr{Inr{+x}}}:
      Inr{Inr{x}}
    case False{} Inr{+x}:
      Inr{Inl{A.le_trans(1n+Nat.sub(owed, done), 1n+owed, cf, M.snd(T.Le(owed, Nat.add(Nat.sub(owed, done), done)), T.Le(Nat.sub(owed, done), owed), back(owed, done)), of)}}

def owed_full(+owed: Nat, +m: Nat, +k: Nat, +b: Nat, +one: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, k)), +hb: T.Le(1n+k, b)) -> T.Le(1n+owed, Nat.mul(m, b)):
  A.le_trans(1n+owed, Nat.mul(m, 1n+k), Nat.mul(m, b), (%Equal.sym(Nat, Nat.mul(m, 1n+k), Nat.add(m, Nat.mul(m, k)), A.mul_succ(m, k)) : T.Le(1n+owed, _)
    A.add_le_add(1n, m, owed, Nat.mul(m, k), one, hw)), A.mul_le_mul_l(m, 1n+k, b, hb))

# ---- The machine as the day sees it ----

def fed_is(h: S9.Haul, +p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +warm: Bool, +l1: Nat, +l2: Nat, +d1: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +nc: Nat, +ns: Nat, +c: R.Rate, +d: R.Rate) -> {B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}} == S9.fed(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}}) : B.Live}:
  match h:
    case S9.Haul{Nil{}}:
      {==}
    case S9.Haul{Con{b, Nil{}}}:
      {==}
    case S9.Haul{Con{b, Con{b2, r}}}:
      {==}

def levels_shut(+m: B.Plant, +now: Nat, +r1: Nat, +k1: Nat, +r2: Nat, +k2: Nat, w: B.Work) -> {S9.levels_of(B.live_state(B.after(m, B.close(B.Pour{[Nat.min(r1, 5n), Nat.min(r2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), w}, now, False{})))) == [Nat.min(r1, 5n), Nat.min(r2, 5n)] : +List<Nat>}:
  match w:
    case B.Work{+a, +b, +e, +f, +g, +h}:
      {==}

def levels_day(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +warm: Bool, +l1: Nat, +l2: Nat, +d1: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +nc: Nat, +ns: Nat, +c: R.Rate, +d: R.Rate, +h: S9.Haul) -> {S9.levels_of(B.live_state(B.step(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}))) == [Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)] : +List<Nat>}:
  Equal.trans(+List<Nat>, S9.levels_of(B.live_state(B.step(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}))), S9.levels_of(B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.close(B.Pour{[Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)], P.plus(Dy.count_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 0n), P.plus(Dy.count_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(B.later(clock), warm), Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))}, B.later(clock), False{})))), [Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)],
    Equal.cong(B.After, +List<Nat>, x => S9.levels_of(B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, x))), B.tick(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), B.close(B.Pour{[Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)], P.plus(Dy.count_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 0n), P.plus(Dy.count_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(B.later(clock), warm), Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))}, B.later(clock), False{}),
      Dy.split_is(p, parts, ts, o, g, vq, vs, m, owed, enc, dic, bac, ens, dis, bas, clock, B.later(clock), {==}, warm, cells, order, Ri.bit(h, 0n), l1, Ri.bit(h, 1n), l2)),
    levels_shut(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.later(clock), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), Dy.count_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), Dy.count_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(B.later(clock), warm), Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))))

def later_low(clock: Nat, +h: T.Le(clock, 19n)) -> T.Le(B.later(clock), 19n):
  match clock:
    case 19n+c:
      {==}
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}

def day_from(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +warm: Bool, +l1: Nat, +l2: Nat, +d1: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +nc: Nat, +ns: Nat, +c: R.Rate, +d: R.Rate, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +bc: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), +bs: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))), +h: S9.Haul, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +s1: Ri.Side(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +s2: Ri.Side(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +low1: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), n1, p1, Ri.bit(h, 0n), d1), p1), +low2: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), n2, p2, Ri.bit(h, 1n), d2), p2), mo: Mr.Morn(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, 1n+top, B.later(clock), cells, order, xs, gc, gs)) -> Dy.Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, B.later(clock), warm, Ri.bit(h, 0n), n1, p1, l1, d1, Ri.bit(h, 1n), n2, p2, l2, d2, xs, B.live_state(B.step(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}})), Tk.labour(ts, B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}), B.silicon(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))}))):
  (st0, m1) = mo
  (ou0, m2) = m1
  (fu0, m3) = m2
  (yy, fr) = m3
  (ye0, di0) = yy
  (f1, f2) = fr
  (+frc, f1b) = f1
  (+duc, f1c) = f1b
  (getc, cac) = f1c
  (+frs, f2b) = f2
  (+dus, f2c) = f2b
  (gets, cas) = f2c
  Dy.day_is(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, B.later(clock), warm, cells, order, xs, gc, gs, Ri.bit(h, 0n), n1, p1, l1, d1, Ri.bit(h, 1n), n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, Ri.side_c(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1), Ri.side_b(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1), Ri.side_d(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1), Ri.side_c(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2), Ri.side_b(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2), Ri.side_d(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2), clock, {==}, later_low(clock, lc19), low1, low2)

# The same for the machine with its arrivals, from the guarantee.
def low_of(+n: Nat, +pp: Nat, +b: Bool, +dd: Nat, +i: Nat, +z: B.State, +u: Nat, +r: Nat, +ls: +List<Nat>, +e: {S9.levels_of(z) == ls : +List<Nat>}, +el: {S9.nth_nat(ls, i) == Nat.min(r, 5n) : Nat}, +log: +List<S9.Seen>, +h: Ri.Settled(n, pp, b, dd, S9.nth_nat(S9.levels_of(z), i), log)) -> T.Le(Dt.debt(r, n, pp, b, dd), pp):
  %el : T.Le(S9.owed(Nat.is_le(5n, _), R.Rate{n, pp}, b, dd), pp)
  %e : T.Le(S9.owed(Nat.is_le(5n, S9.nth_nat(_, i)), R.Rate{n, pp}, b, dd), pp)
  Ri.settled_low(n, pp, b, dd, S9.nth_nat(S9.levels_of(z), i), log, h)

def step_night(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +warm: Bool, +l1: Nat, +l2: Nat, +d1: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +nc: Nat, +ns: Nat, +c: R.Rate, +d: R.Rate, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +bc: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), +bs: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))), +h: S9.Haul, +rest: +List<S9.Haul>, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +mo: Mr.Morn(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, 1n+top, B.later(clock), cells, order, xs, gc, gs), +s1: Ri.Side(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +s2: Ri.Side(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +zl: B.Live, +ez: {B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(Ri.bit(h, 0n)), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(Ri.bit(h, 1n)), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}} == zl : B.Live},
  +e1: Ri.Settled(n1, p1, Ri.bit(h, 0n), d1, S9.nth_nat(S9.levels_of(B.live_state(B.step(zl))), 0n), S9.seen(rest, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.live_state(B.step(zl)))), +e2: Ri.Settled(n2, p2, Ri.bit(h, 1n), d2, S9.nth_nat(S9.levels_of(B.live_state(B.step(zl))), 1n), S9.seen(rest, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.live_state(B.step(zl))))) -> Dy.Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, B.later(clock), warm, Ri.bit(h, 0n), n1, p1, l1, d1, Ri.bit(h, 1n), n2, p2, l2, d2, xs, B.live_state(B.step(zl)), Tk.labour(ts, zl), B.silicon(zl), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))}))):
  +ev = {(%ez : {S9.levels_of(B.live_state(B.step(_))) == [Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)] : +List<Nat>}
    levels_day(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d, h)) : {S9.levels_of(B.live_state(B.step(zl))) == [Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)] : +List<Nat>}}
  %ez : Dy.Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, B.later(clock), warm, Ri.bit(h, 0n), n1, p1, l1, d1, Ri.bit(h, 1n), n2, p2, l2, d2, xs, B.live_state(B.step(_)), Tk.labour(ts, _), B.silicon(_), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))
  day_from(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, bc, bs, h, w, lc19, s1, s2,
    low_of(n1, p1, Ri.bit(h, 0n), d1, 0n, B.live_state(B.step(zl)), 0n, In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), [Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)], ev, {==}, S9.seen(rest, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.live_state(B.step(zl))), e1),
    low_of(n2, p2, Ri.bit(h, 1n), d2, 1n, B.live_state(B.step(zl)), 0n, In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), [Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)], ev, {==}, S9.seen(rest, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.live_state(B.step(zl))), e2), mo)

# ---- What is kept after the tick ----

def side_as(+i: Nat, +pl: B.Plant, +w: +List<S9.Haul>, +s: B.State, +z: B.State, +e: {s == z : B.State}, +owed: Nat, +k: Nat, +n: Nat, +pp: Nat, +g: Nat, +l: Nat, +o: Nat, +h: Ri.Side(owed, k, n, pp, g, l, o, S9.seen(w, i, pl, s))) -> Ri.Side(owed, k, n, pp, g, l, o, S9.seen(w, i, pl, z)):
  %e : Ri.Side(owed, k, n, pp, g, l, o, S9.seen(w, i, pl, _))
  h

def step_new(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +warm: Bool, +l1: Nat, +l2: Nat, +d1: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +nc: Nat, +ns: Nat, +c: R.Rate, +d: R.Rate, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +bc: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), +bs: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))), +h: S9.Haul, +rest: +List<S9.Haul>, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +hc: T.Le(nc, start(warm, Ta.sum(xs, Ta.InLine{M.Coal{}, m}))), +hs: T.Le(ns, start(warm, Ta.sum(xs, Ta.InLine{M.Sand{}, m}))), +s1: Ri.Side(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +s2: Ri.Side(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +nx: B.State, +work: Nat, +si: Nat, +lv1: Nat, +lv2: Nat,
  +e1: Ri.Settled(n1, p1, Ri.bit(h, 0n), d1, S9.nth_nat(S9.levels_of(nx), 0n), S9.seen(rest, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, nx)), +e2: Ri.Settled(n2, p2, Ri.bit(h, 1n), d2, S9.nth_nat(S9.levels_of(nx), 1n), S9.seen(rest, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, nx)), go: Dy.Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, B.later(clock), warm, Ri.bit(h, 0n), n1, p1, l1, d1, Ri.bit(h, 1n), n2, p2, l2, d2, xs, nx, work, si, lv1, lv2)) -> Step(ts, Aim{p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2}, Mind{cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d}, Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}, Ri.Ride{rest, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, nx}, work, si):
  (+cells2, a1) = go
  (+order2, a2) = a1
  (+ys, a3) = a2
  (+g1, a4) = a3
  (+g2, a5) = a4
  (enx, a6) = a5
  (mo2, a7) = a6
  (cv1, a8) = a7
  (cv2, a9) = a8
  (kc2, b1) = a9
  (ks2, b2) = b1
  (co, ho) = b2
  +en = enx
  +ofc = {owed_full(owed, m, Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), some, hw, bc) : T.Le(1n+owed, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))))}
  +ofs = {owed_full(owed, m, Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), some, hw, bs) : T.Le(1n+owed, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))))}
  +done = {Nat.mul(m, work) : Nat}
  +tc = {turn_line(warm, nc, Ta.sum(xs, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Coal{}, m}), owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), hc, ofc, kc2) : Turned(warm, nc, Ta.sum(ys, Ta.InLine{M.Coal{}, m}), owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))))}
  +tz = {turn_line(warm, ns, Ta.sum(xs, Ta.InLine{M.Sand{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))), hs, ofs, ks2) : Turned(warm, ns, Ta.sum(ys, Ta.InLine{M.Sand{}, m}), owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))))}
  +nc2 = {turned(warm, Ta.sum(ys, Ta.InLine{M.Coal{}, m}), owed, done) : Nat}
  +ns2 = {turned(warm, Ta.sum(ys, Ta.InLine{M.Sand{}, m}), owed, done) : Nat}
  (Mind{cells2, order2, B.later(clock), True{}, Nat.min(lv1, 5n), Nat.min(lv2, 5n), S9.owed(Nat.is_le(5n, Nat.min(lv1, 5n)), R.Rate{n1, p1}, Ri.bit(h, 0n), d1), S9.owed(Nat.is_le(5n, Nat.min(lv2, 5n)), R.Rate{n2, p2}, Ri.bit(h, 1n), d2), ys, g1, g2, turned(warm, Ta.sum(ys, Ta.InLine{M.Coal{}, m}), owed, Nat.mul(m, work)), turned(warm, Ta.sum(ys, Ta.InLine{M.Sand{}, m}), owed, Nat.mul(m, work)), c, d},
    (({==}, ({==}, (Equal.sym(B.State, nx, B.State{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], B.later(clock), True{}, False{}}, en), ((fix, (kc, (ks, (lc, (ls, (oc, (os, (vc, (vs2, (wc, (ws, (few, (big, (mk, (some, (hw, (gears, (bc, bs)))))))))))))))))), (later_low(clock, lc19), (mo2,
      (M.snd(Tk.Lined(nc, nc2, owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})))), T.Le(nc2, Ta.sum(ys, Ta.InLine{M.Coal{}, m})), tc), (M.snd(Tk.Lined(ns, ns2, owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})))), T.Le(ns2, Ta.sum(ys, Ta.InLine{M.Sand{}, m})), tz),
        (side_as(0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, rest, nx, B.State{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], B.later(clock), True{}, False{}}, en, owed, Nat.mul(m, 40n), n1, p1, g1, Nat.min(lv1, 5n), S9.owed(Nat.is_le(5n, Nat.min(lv1, 5n)), R.Rate{n1, p1}, Ri.bit(h, 0n), d1),
          Ri.side_next(owed, Nat.mul(m, 40n), n1, p1, g1, Nat.min(lv1, 5n), Ri.bit(h, 0n), d1, S9.nth_nat(S9.levels_of(nx), 0n), S9.seen(rest, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, nx), Equal.cong(B.State, Nat, y => S9.nth_nat(S9.levels_of(y), 0n), nx, B.State{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], B.later(clock), True{}, False{}}, en), Ri.side_a(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1), Ri.side_b(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1), cv1, e1)),
         side_as(1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, rest, nx, B.State{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], B.later(clock), True{}, False{}}, en, owed, Nat.mul(m, 20n), n2, p2, g2, Nat.min(lv2, 5n), S9.owed(Nat.is_le(5n, Nat.min(lv2, 5n)), R.Rate{n2, p2}, Ri.bit(h, 1n), d2),
          Ri.side_next(owed, Nat.mul(m, 20n), n2, p2, g2, Nat.min(lv2, 5n), Ri.bit(h, 1n), d2, S9.nth_nat(S9.levels_of(nx), 1n), S9.seen(rest, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, nx), Equal.cong(B.State, Nat, y => S9.nth_nat(S9.levels_of(y), 1n), nx, B.State{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], B.later(clock), True{}, False{}}, en), Ri.side_a(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2), Ri.side_b(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2), cv2, e2))))))))))),
      (M.fst(Tk.Lined(nc, nc2, owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})))), T.Le(nc2, Ta.sum(ys, Ta.InLine{M.Coal{}, m})), tc), (M.fst(Tk.Lined(ns, ns2, owed, done, Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})))), T.Le(ns2, Ta.sum(ys, Ta.InLine{M.Sand{}, m})), tz),
        (turn_cause(warm, owed, done, Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))), ofc, co), ho)))))

# h: what comes, rest: what comes after it.
def step_any(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +warm: Bool, +l1: Nat, +l2: Nat, +d1: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +nc: Nat, +ns: Nat, +c: R.Rate, +d: R.Rate, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +bc: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), +bs: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))), +h: S9.Haul, +rest: +List<S9.Haul>, +w: +List<S9.Haul>, +lc19: T.Le(clock, 19n), +mo: Mr.Morn(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, 1n+top, B.later(clock), cells, order, xs, gc, gs), +hc: T.Le(nc, start(warm, Ta.sum(xs, Ta.InLine{M.Coal{}, m}))), +hs: T.Le(ns, start(warm, Ta.sum(xs, Ta.InLine{M.Sand{}, m}))), +s1: Ri.Side(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +s2: Ri.Side(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})),
  +e1: Ri.Settled(n1, p1, Ri.bit(h, 0n), d1, S9.nth_nat(S9.levels_of(S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}})), 0n), S9.seen(rest, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}}))), +e2: Ri.Settled(n2, p2, Ri.bit(h, 1n), d2, S9.nth_nat(S9.levels_of(S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}})), 1n), S9.seen(rest, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}})))) -> Step(ts, Aim{p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2}, Mind{cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d}, Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}, Ri.Ride{rest, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}})}, Tk.labour(ts, S9.fed(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}})), B.silicon(S9.fed(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}}))):
  step_new(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, bc, bs, h, rest, w, lc19, hc, hs, s1, s2, S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}}), Tk.labour(ts, S9.fed(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}})), B.silicon(S9.fed(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 1n)), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(Ri.bit(h, 0n)), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), e1, e2,
    step_night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, bc, bs, h, rest, w, lc19, mo, s1, s2, S9.fed(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, h, B.State{cells, order, [l1, l2], clock, warm, False{}}), fed_is(h, p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d), e1, e2))

def ride_on(w: +List<S9.Haul>, +p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +warm: Bool, +l1: Nat, +l2: Nat, +d1: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +nc: Nat, +ns: Nat, +c: R.Rate, +d: R.Rate, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +bc: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), +bs: T.Le(1n+Pl.p_k(p), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{}))), +lc19: T.Le(clock, 19n), +mo: Mr.Morn(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, 1n+top, B.later(clock), cells, order, xs, gc, gs), +hc: T.Le(nc, start(warm, Ta.sum(xs, Ta.InLine{M.Coal{}, m}))), +hs: T.Le(ns, start(warm, Ta.sum(xs, Ta.InLine{M.Sand{}, m}))), +s1: Ri.Side(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(w, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}})), +s2: Ri.Side(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(w, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}))) -> Step(ts, Aim{p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2}, Mind{cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d}, Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}, Ri.next(Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}), Tk.labour(ts, Ri.now(Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}})), B.silicon(Ri.now(Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}))):
  match w:
    case Nil{}:
      step_any(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, bc, bs, Ri.both_come(), Nil{}, Nil{}, lc19, mo, hc, hs, s1, s2, M.joined(Nat.is_le(S9.owed(Nat.is_le(5n, S9.nth_nat(S9.levels_of(S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, Ri.both_come(), B.State{cells, order, [l1, l2], clock, warm, False{}})), 0n)), R.Rate{n1, p1}, True{}, d1), p1), True{}, Ri.come_owes(Nat.is_le(5n, S9.nth_nat(S9.levels_of(S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, Ri.both_come(), B.State{cells, order, [l1, l2], clock, warm, False{}})), 0n)), n1, p1, d1, Ri.side_a(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(Nil{}, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1), Ri.side_d(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(Nil{}, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1)), {==}), M.joined(Nat.is_le(S9.owed(Nat.is_le(5n, S9.nth_nat(S9.levels_of(S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, Ri.both_come(), B.State{cells, order, [l1, l2], clock, warm, False{}})), 1n)), R.Rate{n2, p2}, True{}, d2), p2), True{}, Ri.come_owes(Nat.is_le(5n, S9.nth_nat(S9.levels_of(S9.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, Ri.both_come(), B.State{cells, order, [l1, l2], clock, warm, False{}})), 1n)), n2, p2, d2, Ri.side_a(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(Nil{}, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2), Ri.side_d(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(Nil{}, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2)), {==}))
    case Con{+h, +r}:
      step_any(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, bc, bs, h, r, h <> r, lc19, mo, hc, hs, s1, s2, Ri.side_e(owed, Nat.mul(m, 40n), n1, p1, gc, l1, d1, S9.seen(h <> r, 0n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s1), Ri.side_e(owed, Nat.mul(m, 20n), n2, p2, gs, l2, d2, S9.seen(h <> r, 1n, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), s2))

law ride:
  for +t: M.Timing
  for a: Aim
  for g: Mind
  for r: Ri.Ride
  for +i: Inv(t, a, g, r)
  Step(t, a, g, r, Ri.next(r), Tk.labour(t, Ri.now(r)), B.silicon(Ri.now(r)))

def ride(t, a, g, r, i):
  match a g r:
    case Aim{+p, +parts, +ts, +o, +g, +vq, +vs, +m, +owed, +jc, +qc, +js, +qs, +enc, +dic, +bac, +ens, +dis, +bas, +z, +top, +n1, +p1, +n2, +p2} Mind{+cells, +order, +clock, +warm, +l1, +l2, +d1, +d2, +xs, +gc, +gs, +nc, +ns, +c, +d} Ri.Ride{+w, +pl, +s}:
      (et, i_1) = i
      (ep, i_2) = i_1
      (es, i_3) = i_2
      (fa, iz) = i_3
      (fix, fa_1) = fa
      (kc, fa_2) = fa_1
      (ks, fa_3) = fa_2
      (lc, fa_4) = fa_3
      (ls, fa_5) = fa_4
      (oc, fa_6) = fa_5
      (os, fa_7) = fa_6
      (vc, fa_8) = fa_7
      (vs2, fa_9) = fa_8
      (wc, fa_10) = fa_9
      (ws, fa_11) = fa_10
      (few, fa_12) = fa_11
      (big, fa_13) = fa_12
      (mk, fa_14) = fa_13
      (some, fa_15) = fa_14
      (hw, fa_16) = fa_15
      (gears, fa_17) = fa_16
      (bc, bs) = fa_17
      (lc19, iz_1) = iz
      (mo, iz_2) = iz_1
      (hc, iz_3) = iz_2
      (hs, iz_4) = iz_3
      (s1, s2) = iz_4
      %et : Step(_, Aim{p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2}, Mind{cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d}, Ri.Ride{w, pl, s}, Ri.next(Ri.Ride{w, pl, s}), Tk.labour(_, Ri.now(Ri.Ride{w, pl, s})), B.silicon(Ri.now(Ri.Ride{w, pl, s})))
      %ep : Step(ts, Aim{p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2}, Mind{cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d}, Ri.Ride{w, _, s}, Ri.next(Ri.Ride{w, _, s}), Tk.labour(ts, Ri.now(Ri.Ride{w, _, s})), B.silicon(Ri.now(Ri.Ride{w, _, s})))
      %es : Step(ts, Aim{p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2}, Mind{cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d}, Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, _}, Ri.next(Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, _}), Tk.labour(ts, Ri.now(Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, _})), B.silicon(Ri.now(Ri.Ride{w, B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, c}, B.Feed{ens, dis, bas, M.Sand{}, d}]}, _})))
      ride_on(w, p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, n1, p1, n2, p2, cells, order, clock, warm, l1, l2, d1, d2, xs, gc, gs, nc, ns, c, d, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, bc, bs, lc19, mo, hc, hs, s1, s2)
