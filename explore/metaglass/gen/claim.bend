# ---- The claim ----

# From kiln ticks to items: 240 (1 + p) covers what is lost.
def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h1: Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(120n, Nat.mul(2n, 1n+p))))) ->
    Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(240n, 1n+p))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(240n, 1n+p)))
  @lin{{an <= sq + 240*e ||| an <= dw + 120*(2*e) :: h1
    ||| dw <= 2*ew :: A.le_of_eq(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(2n, Nat.mul(1n+p, Nat.mul(30n, s))), A.mul_assoc(2n, 1n+p, Nat.mul(30n, s)))
    ||| ew <= 30*es :: A.le_of_eq(Nat.mul(1n+p, Nat.mul(30n, s)), Nat.mul(30n, Nat.mul(1n+p, s)), R.mul_left(1n+p, 30n, s))
    ||| 60*es <= sq :: A.le_of_eq(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(Nat.mul(60n, 1n+p), s), Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+p), s), Nat.mul(60n, Nat.mul(1n+p, s)), A.mul_assoc(60n, 1n+p, s)))
    ||| an := Nat.mul(a, n) ||| e := 1n+p ||| es := Nat.mul(1n+p, s) ||| ew := Nat.mul(1n+p, Nat.mul(30n, s)) ||| dw := Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)) ||| sq := Nat.mul(Nat.mul(60n, 1n+p), s)}}

# The guarantee of an inlet, its last field: per_tick(R.Rate{n, d}) is R.Rate{n, sixty(d)}.
def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def guard(+cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) -> +List<R.Rate>:
  [R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})]

# Lead and sand are each used once for a metaglass, so one sum serves both.
def sup_one(+a: Nat, +p: Nat, +en: Nat, +ed: Nat, +h: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed})) -> Le(Nat.mul(a, 1n+sixty(ed)), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), en))):
  +h2 = {(%A.one_mul(a) : Le(Nat.mul(_, 1n+ed), Nat.mul(en, 1n+p)); h) : Le(Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p))}
  @lin{{as <= 30*mn ||| as <= 60*ad :: A.le_of_eq(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(60n, Nat.mul(a, 1n+ed)), R.mul_left(a, 60n, 1n+ed)) ||| ad <= np :: h2
    ||| np <= pn :: A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)) ||| 2*pn <= mn :: A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en)))
    ||| as := Nat.mul(a, Nat.mul(60n, 1n+ed)) ||| ad := Nat.mul(a, 1n+ed) ||| np := Nat.mul(en, 1n+p) ||| pn := Nat.mul(1n+p, en) ||| mn := Nat.mul(Nat.mul(2n, 1n+p), en)}}

def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{2n, 0n})) -> Le(a, Nat.mul(2n, 1n+p)):
  %A.mul_one(a) : Le(_, Nat.mul(2n, 1n+p))
  le

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs.at(+w: +List<S.Haul>, +t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 0n}),
  +ow: Owes(w, t, order_of(l), en, sixty(ed), fn, sixty(fd), 0n, 0n, u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~G.report, w, plant_of(gain_of(t), full_of(t), order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), state(u0())))), Nat.mul(240n, 1n+p))):
  %Equal.sym(Nat, L.gained(~G.report, w, plant_of(gain_of(t), full_of(t), order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), state(u0())), sells(w, t, order_of(l), u0()), gain_sil(w, t, order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(240n, 1n+p)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, sells(w, t, order_of(l), u0()))), Nat.mul(240n, 1n+p)), end_K(a, p, S.ticks(w), sells(w, t, order_of(l), u0()),
    beh0(w, t, a, Nat.mul(2n, 1n+p), order_of(l), en, sixty(ed), fn, sixty(fd), order_has3(l), sup_one(a, p, en, ed, hc), sup_one(a, p, fn, fd, hs), @lin{{1 <= 2*(1 + p)}}, rate_fits(a, p, le), ow)))

def runs(+t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 0n})) ->
    L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), G.init(G.Job{Rs.metaglass(), p4x2(cn, cd, sn, sd), t, l})):
  %Equal.sym(G.Live, G.init(G.Job{Rs.metaglass(), p4x2(cn, cd, sn, sd), t, l}), emb(run0(t, l, cn, cd, sn, sd)), init_eq(t, l, cn, cd, sn, sd)) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), _)
  (Nat.mul(240n, 1n+p), +w => fair => runs.at(w, t, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    owes_fair(w, t, order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, sixty(ed), fn, sixty(fd), u0(), fair)))

# The 4x2 with one kiln: 8 tiles, cost 131.
def chosen() -> U.Print:
  U.Print{8n, 131n, p4x2(2n, 0n, 2n, 0n)}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.metaglass(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.metaglass(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.metaglass(), chosen(), rs, M.Nominal{}, l), U.begin(Rs.metaglass(), chosen(), rs, M.Float{}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 0n}), +h: Fits([x, y], r), +g: Fits([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+g1, +g2) = g
      (+hc, +c1) = g1
      (+g3, +g4) = g2
      (+hs, +c2) = g3
      (runs(M.Nominal{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le), runs(M.Float{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le))

def no_way(-X: Type, e: {True{} == False{} : Bool}) -> X:
  Empty.absurd(X, A.true_false(e))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 0n}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{}:
      no_way(Held(Nil{}, gs, r, l), h)
    case Con{x, Nil{}}:
      (+h1, +h2) = h
      no_way(Held([x], gs, r, l), h2)
    case Con{x, Con{y, Con{z, more}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held(Con{x, Con{y, Con{z, more}}}, gs, r, l), h4)
    case Con{x, Con{y, Nil{}}}:
      match gs:
        case Nil{}:
          no_way(Held([x, y], Nil{}, r, l), g)
        case Con{v, Nil{}}:
          (+g1, +g2) = g
          no_way(Held([x, y], [v], r, l), g2)
        case Con{v, Con{w, Con{z, more}}}:
          (+g1, +g2) = g
          (+g3, +g4) = g2
          no_way(Held([x, y], Con{v, Con{w, Con{z, more}}}, r, l), g4)
        case Con{v, Con{w, Nil{}}}:
          held2(r, x, y, v, w, l, le, h, g)

# The 4x2 with one kiln, at any rate up to 2 metaglass a second, keeps up for
# every arrival pattern of lead and sand that keeps the guarantee, for every
# luck, and delivers under both timings.
law kiln_any:
  U.AnyUp(Rs.metaglass(), chosen(), R.Rate{2n, 0n})

def kiln_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
