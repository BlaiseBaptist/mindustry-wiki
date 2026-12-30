import re
src=open("explore/cross/seats.py").read()
exec(src.split("\no='''")[0])
i=src.index("def fin(o):"); j=src.index("\nif __name__",i)
exec(src[i:src.index("\no=fin(o)",i)])
hd=src.split("\no='''")[1]; hd=hd[:hd.index("# The blocks beside")]
hd=hd.replace("import ./LeakSetup.bend as Se\n","import ./LeakSeats.bend as Z\nimport ./LeakSetup.bend as Se\n")
o=hd+'''# The lists of LeakSeats are what LeakSetup asks for.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def flip_no(+k: Nat, +p: Nat, +h: Yes(Bool.not(Nat.is_eq(p, k)))) -> No(Nat.is_eq(k, p)):
  Pl.refute(Nat.is_eq(k, p), +y => Pl.not_yes(Nat.is_eq(p, k), h, (%M.nat_sound(k, p, y) : Yes(Nat.is_eq(_, k))
    M.nat_same(k))))

# ---- The other unloaders of a smelter ----

def Two(+j: Nat, +u: Nat, +k: Nat, +P: +List<B.Part>) -> Data:
  M.Both(Sigma<&2, &2, Maybe<&2, M.Item>, set => {List.get(&2, B.Part, P, u) == Some{B.Lifter{set, 11, 60}} : Maybe<&2, B.Part>}>, M.Both(No(Nat.is_eq(j, u)), No(Nat.is_eq(k, u))))

def fit_two(-p: Nat, -r: +List<Nat>, -j: Nat, -k: Nat, -P: +List<B.Part>, t: Two(j, p, k, P), h: J.Fit(r, j, k, P)) -> J.Fit(p <> r, j, k, P):
  (a, b) = t
  (a, (b, h))

def fit_put(b: Bool, +p: Nat, +r: +List<Nat>, +j: Nat, +k: Nat, +P: +List<B.Part>, f: Yes(b) -> Two(j, p, k, P), h: J.Fit(r, j, k, P)) -> J.Fit(Z.put(b, p, r), j, k, P):
  match b:
    case True{}:
      fit_two(p, r, j, k, P, f({==}), h)
    case False{}:
      h

def two_apart(+ts: +List<B.Tile>, +j: Nat, +p: Nat, +q: B.Tile, +u: B.Tile, +eq: C.At(ts, j, q), +eu: C.At(ts, p, u), +s: Yes(PF.sm(q)), +g: Yes(W.is_unl(B.block_of(u)))) -> No(Nat.is_eq(j, p)):
  Pl.refute(Nat.is_eq(j, p), +y => Z.sm_no_unl(B.block_of(u), (%L.same_at(ts, j, p, q, u, M.nat_sound(j, p, y), eq, eu) : Yes(PF.smelts(B.block_of(_)))
    s), g))

def mate_two(+ts: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +k: Nat, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +s: Yes(PF.sm(q)), +p: Nat, +u: B.Tile, +eu: C.At(ts, p, u), +h: Yes(Z.mate(u, p, n, k, q))) -> Two(j, p, k, C.site_parts(ts, on)):
  +a = {W.is_unl(B.block_of(u)) : Bool}
  +c = {W.touched(B.touching(u, q)) : Bool}
  +g = {M.left(a, Nat.is_lt(p, n), M.left(a && Nat.is_lt(p, n), c && Bool.not(Nat.is_eq(p, k)), h)) : Yes(a)}
  ((B.set_of(u), Z.lift_at(ts, on, p, u, eu, g)), (two_apart(ts, j, p, q, u, eq, eu, s, g), flip_no(k, p, M.right(c, Bool.not(Nat.is_eq(p, k)), M.right(a && Nat.is_lt(p, n), c && Bool.not(Nat.is_eq(p, k)), h)))))

def fit_all(qs: +List<B.Tile>, +ts: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +k: Nat, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +s: Yes(PF.sm(q)), +p: Nat, +e: {H.skip(p, ts) == qs : +List<B.Tile>}) -> J.Fit(Z.us_of(qs, p, n, k, q), j, k, C.site_parts(ts, on)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+u, +r}:
      fit_put(Z.mate(u, p, n, k, q), p, Z.us_of(r, 1n+p, n, k, q), j, k, C.site_parts(ts, on), +h => mate_two(ts, on, n, k, j, q, eq, s, p, u, W.head_tile(p, u, r, ts, e), h),
        fit_all(r, ts, on, n, k, j, q, eq, s, 1n+p, W.tail_tiles(p, u, r, ts, e)))

# ---- At most two of them ----

def seen(qs: +List<B.Tile>, +p: Nat, +k: Nat) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{q, r}:
      Nat.add(PF.bit(Nat.is_eq(p, k)), seen(r, 1n+p, k))

def seen_one(qs: +List<B.Tile>, m: Nat, +p: Nat, +k: Nat, +t: B.Tile, +e: C.At(qs, m, t), +h: {Nat.add(m, p) == k : Nat}) -> Yes(Nat.is_le(1n, seen(qs, p, k))):
  match qs m:
    case Nil{} m:
      W.get_nil(m, t, Yes(Nat.is_le(1n, 0n)), e)
    case Con{u, +r} 0n:
      %h : Yes(Nat.is_le(1n, Nat.add(PF.bit(Nat.is_eq(p, _)), seen(r, 1n+p, _))))
      %Equal.sym(Bool, Nat.is_eq(p, p), True{}, M.nat_same(p)) : Yes(Nat.is_le(1n, Nat.add(PF.bit(_), seen(r, 1n+p, p))))
      A.zero_le(seen(r, 1n+p, p))
    case Con{u, +r} 1n++j:
      A.le_trans(1n, seen(r, 1n+p, k), Nat.add(PF.bit(Nat.is_eq(p, k)), seen(r, 1n+p, k)), seen_one(r, j, {1n+p : Nat}, k, t, e, (%Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : {_ == k : Nat}
        h)), A.le_add_l(PF.bit(Nat.is_eq(p, k)), seen(r, 1n+p, k)))

def count_step(b: Bool, c: Bool, v: Bool, +p: Nat, +r: +List<Nat>, +s: Nat, +z: Nat, +h1: Yes(Bool.not(b) || v), +h2: Yes(Bool.not(c) || v), +h3: Yes(Bool.not(b && c)), +h: Yes(Nat.is_le(Nat.add(List.length(&2, Nat, r), s), z))) ->
    Yes(Nat.is_le(Nat.add(List.length(&2, Nat, Z.put(b, p, r)), Nat.add(PF.bit(c), s)), Nat.add(PF.bit(v), z))):
  match b c v:
    case True{} True{} +v:
      Empty.absurd(Yes(Nat.is_le(1n+Nat.add(List.length(&2, Nat, r), 1n+s), Nat.add(PF.bit(v), z))), M.clash(h3))
    case True{} False{} True{}:
      h
    case True{} False{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n+Nat.add(List.length(&2, Nat, r), s), z)), M.clash(h1))
    case False{} True{} True{}:
      %Equal.sym(Nat, Nat.add(List.length(&2, Nat, r), 1n+s), 1n+Nat.add(List.length(&2, Nat, r), s), A.add_succ(List.length(&2, Nat, r), s)) : Yes(Nat.is_le(_, 1n+z))
      h
    case False{} True{} False{}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(List.length(&2, Nat, r), 1n+s), z)), M.clash(h2))
    case False{} False{} True{}:
      A.le_trans(Nat.add(List.length(&2, Nat, r), s), z, 1n+z, h, A.lt_le(z, 1n+z, A.lt_succ(z)))
    case False{} False{} False{}:
      h

def imp(b: Bool, -c: Bool, f: Yes(b) -> Yes(c)) -> Yes(Bool.not(b) || c):
  match b:
    case True{}:
      f({==})
    case False{}:
      {==}

# An unloader of the print beside q counts among q's ways.
def way_in(+u: B.Tile, +p: Nat, +n: Nat, +q: B.Tile, +g: Yes(W.is_unl(B.block_of(u))), +l: Yes(Nat.is_lt(p, n)), +t: Yes(W.touched(B.touching(u, q)))) -> Yes((W.inside(p, n, u) && W.meets(u, q)) && Bool.not(W.plain(u))):
  Pl.and_i(W.inside(p, n, u) && W.meets(u, q), Bool.not(W.plain(u)), Pl.and_i(W.inside(p, n, u), W.meets(u, q), PF.or_l(Nat.is_lt(p, n), C.is_span(B.block_of(u)), l), W.meets_l(u, q, t)),
    N.not_no(W.plain(u), Pl.refute(W.plain(u), +y => Z.plain_unl(B.block_of(u), y, g))))

def mate_in(+u: B.Tile, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile, +h: Yes(Z.mate(u, p, n, k, q))) -> Yes((W.inside(p, n, u) && W.meets(u, q)) && Bool.not(W.plain(u))):
  +a = {W.is_unl(B.block_of(u)) : Bool}
  +c = {W.touched(B.touching(u, q)) : Bool}
  +l = {M.left(a && Nat.is_lt(p, n), c && Bool.not(Nat.is_eq(p, k)), h) : Yes(a && Nat.is_lt(p, n))}
  way_in(u, p, n, q, M.left(a, Nat.is_lt(p, n), l), M.right(a, Nat.is_lt(p, n), l), M.left(c, Bool.not(Nat.is_eq(p, k)), M.right(a && Nat.is_lt(p, n), c && Bool.not(Nat.is_eq(p, k)), h)))

def k_in(+ts: +List<B.Tile>, +u: B.Tile, +p: Nat, +n: Nat, +k: Nat, +tk: B.Tile, +q: B.Tile, +eu: C.At(ts, p, u), +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +kn: Yes(Nat.is_lt(k, n)), +t: Yes(W.touched(B.touching(tk, q))), +y: Yes(Nat.is_eq(p, k))) -> Yes((W.inside(p, n, u) && W.meets(u, q)) && Bool.not(W.plain(u))):
  +e = {M.nat_sound(p, k, y) : {p == k : Nat}}
  %Equal.sym(B.Tile, u, tk, L.same_at(ts, p, k, u, tk, e, eu, ek)) : Yes((W.inside(p, n, _) && W.meets(_, q)) && Bool.not(W.plain(_)))
  %Equal.sym(Nat, p, k, e) : Yes((W.inside(_, n, tk) && W.meets(tk, q)) && Bool.not(W.plain(tk)))
  way_in(tk, k, n, q, uk, kn, t)

def not_both(+a: Bool, +c: Bool, +b: Bool) -> Yes(Bool.not((a && (c && Bool.not(b))) && b)):
  Z3
def count_all(qs: +List<B.Tile>, +ts: +List<B.Tile>, +n: Nat, +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +kn: Yes(Nat.is_lt(k, n)), +q: B.Tile, +t: Yes(W.touched(B.touching(tk, q))), +p: Nat, +e: {H.skip(p, ts) == qs : +List<B.Tile>}) ->
    Yes(Nat.is_le(Nat.add(List.length(&2, Nat, Z.us_of(qs, p, n, k, q)), seen(qs, p, k)), W.ways(qs, p, n, q))):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      count_step(Z.mate(u, p, n, k, q), Nat.is_eq(p, k), (W.inside(p, n, u) && W.meets(u, q)) && Bool.not(W.plain(u)), p, Z.us_of(r, 1n+p, n, k, q), seen(r, 1n+p, k), W.ways(r, 1n+p, n, q),
        imp(Z.mate(u, p, n, k, q), (W.inside(p, n, u) && W.meets(u, q)) && Bool.not(W.plain(u)), +h => mate_in(u, p, n, k, q, h)),
        imp(Nat.is_eq(p, k), (W.inside(p, n, u) && W.meets(u, q)) && Bool.not(W.plain(u)), +y => k_in(ts, u, p, n, k, tk, q, W.head_tile(p, u, r, ts, e), ek, uk, kn, t, y)),
        not_both(W.is_unl(B.block_of(u)) && Nat.is_lt(p, n), W.touched(B.touching(u, q)), Nat.is_eq(p, k)),
        count_all(r, ts, n, k, tk, ek, uk, kn, q, t, 1n+p, W.tail_tiles(p, u, r, ts, e)))

def two_most(+ts: +List<B.Tile>, +n: Nat, +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +kn: Yes(Nat.is_lt(k, n)), +q: B.Tile, +t: Yes(W.touched(B.touching(tk, q))), +w: Yes(Nat.is_le(W.ways(ts, 0n, n, q), 3n))) -> T.Le(List.length(&2, Nat, Z.us_of(ts, 0n, n, k, q)), 2n):
  +x = {List.length(&2, Nat, Z.us_of(ts, 0n, n, k, q)) : Nat}
  +a = {A.le_trans(Nat.add(x, 1n), Nat.add(x, seen(ts, 0n, k)), 3n, A.add_le_add_l(x, 1n, seen(ts, 0n, k), seen_one(ts, k, 0n, k, tk, ek, A.add_zero(k))), A.le_trans(Nat.add(x, seen(ts, 0n, k)), W.ways(ts, 0n, n, q), 3n, count_all(ts, ts, n, k, tk, ek, uk, kn, q, t, 0n, {==}), w)) : Yes(Nat.is_le(Nat.add(x, 1n), 3n))}
  (%A.add_comm(x, 1n) : Yes(Nat.is_le(_, 3n))
    a)

def lean_get(qs: +List<B.Tile>, m: Nat, +us: +List<B.Tile>, +j: Nat, +n: Nat, +i: Nat, +tk: B.Tile, +q: B.Tile, +e: C.At(qs, m, q), +h: Yes(Ti.lean(qs, us, j, n, i, tk))) -> Yes(Nat.is_eq(Nat.add(m, j), i) || (Bool.not(PF.sm(q) && W.meets(tk, q)) || Nat.is_le(W.ways(us, 0n, n, q), 3n))):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, q, Yes(Nat.is_eq(Nat.add(m, j), i) || (Bool.not(PF.sm(q) && W.meets(tk, q)) || Nat.is_le(W.ways(us, 0n, n, q), 3n))), e)
    case Con{+u, +r} 0n:
      %W.tile_same(u, q, e) : Yes(Nat.is_eq(j, i) || (Bool.not(PF.sm(_) && W.meets(tk, _)) || Nat.is_le(W.ways(us, 0n, n, _), 3n)))
      M.left(Nat.is_eq(j, i) || (Bool.not(PF.sm(u) && W.meets(tk, u)) || Nat.is_le(W.ways(us, 0n, n, u), 3n)), Ti.lean(r, us, 1n+j, n, i, tk), h)
    case Con{+u, +r} 1n++m:
      %A.add_succ(m, j) : Yes(Nat.is_eq(_, i) || (Bool.not(PF.sm(q) && W.meets(tk, q)) || Nat.is_le(W.ways(us, 0n, n, q), 3n)))
      lean_get(r, m, us, {1n+j : Nat}, n, i, tk, q, e, M.right(Nat.is_eq(j, i) || (Bool.not(PF.sm(u) && W.meets(tk, u)) || Nat.is_le(W.ways(us, 0n, n, u), 3n)), Ti.lean(r, us, 1n+j, n, i, tk), h))

def lean_at(+c: Bool, +a: Bool, +b: Bool, +h: Yes(c || (Bool.not(a) || b)), +nc: Yes(Bool.not(c)), +y: Yes(a)) -> Yes(b):
  Z4
# ---- The smelters beside k ----

def server_at(+T: +List<B.Tile>, +j: Nat, +i: Nat, +q: B.Tile, +tk: B.Tile, +h: Yes(Z.server(q, j, i, tk))) -> Yes(PF.sm(q)):
  M.left(PF.sm(q), Bool.not(Nat.is_eq(j, i)), M.right(W.touched(B.touching(tk, q)), PF.sm(q) && Bool.not(Nat.is_eq(j, i)), h))

def pinned(D_, +i: Nat, +le: Yes(Ti.lean(B.shift(T), TS_, 0n, N_, i, tk)), +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), +h: Yes(Z.server(q, j, i, tk))) -> G.Pinned(j, Z.us_of(TS_, 0n, N_, k, q), k, PS_):
  +s = {server_at(T, j, i, q, tk, h) : Yes(PF.sm(q))}
  +t = {M.left(W.touched(B.touching(tk, q)), PF.sm(q) && Bool.not(Nat.is_eq(j, i)), h) : Yes(W.touched(B.touching(tk, q)))}
  +ni = {M.right(PF.sm(q), Bool.not(Nat.is_eq(j, i)), M.right(W.touched(B.touching(tk, q)), PF.sm(q) && Bool.not(Nat.is_eq(j, i)), h)) : Yes(Bool.not(Nat.is_eq(j, i)))}
  +ow = {Z.at_in(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, N_)), Z.sm_own(T, j, q, s, Z.seat(g_, j, q, eq))) : C.At(B.shift(T), j, q)}
  +gk = {C.in_site(T, I, Os, k, tk, ek) : C.At(TS_, k, tk)}
  +lw = {lean_at(Nat.is_eq(j, i), PF.sm(q) && W.meets(tk, q), Nat.is_le(W.ways(TS_, 0n, N_, q), 3n), (%A.add_zero(j) : Yes(Nat.is_eq(_, i) || (Bool.not(PF.sm(q) && W.meets(tk, q)) || Nat.is_le(W.ways(TS_, 0n, N_, q), 3n)))
    lean_get(B.shift(T), j, TS_, 0n, N_, i, tk, q, ow, le)), ni, Pl.and_i(PF.sm(q), W.meets(tk, q), s, W.meets_l(tk, q, t))) : Yes(Nat.is_le(W.ways(TS_, 0n, N_, q), 3n))}
  ((fit_all(TS_, TS_, on, N_, k, j, q, eq, s, 0n, {==}), two_most(TS_, N_, k, tk, gk, uk, C.at_short(B.shift(T), k, tk, ek), q, t, lw)),
    (Z.oven_at(TS_, on, j, q, eq, s), Pl.refute(Nat.is_eq(k, j), +y => Z.sm_no_unl(B.block_of(q), s, (%L.same_at(TS_, k, j, tk, q, M.nat_sound(k, j, y), gk, eq) : Yes(W.is_unl(B.block_of(_)))
      uk)))))

def pins_put(b: Bool, +j: Nat, +us: +List<Nat>, +r: +List<G.Mated>, +k: Nat, +P: +List<B.Part>, f: Yes(b) -> G.Pinned(j, us, k, P), h: G.Pins(r, k, P)) -> G.Pins(Z.putm(b, G.Mated{j, us}, r), k, P):
  match b:
    case True{}:
      (f({==}), h)
    case False{}:
      h

def pins(qs: +List<B.Tile>, D_, +i: Nat, +le: Yes(Ti.lean(B.shift(T), TS_, 0n, N_, i, tk)), +j: Nat, +e: {H.skip(j, TS_) == qs : +List<B.Tile>}) -> G.Pins(Z.js_of(qs, j, TS_, N_, i, k, tk), k, PS_):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +r}:
      pins_put(Z.server(q, j, i, tk), j, Z.us_of(TS_, 0n, N_, k, q), Z.js_of(r, 1n+j, TS_, N_, i, k, tk), k, PS_, +h => pinned(d_, i, le, j, q, W.head_tile(j, q, r, TS_, e), h),
        pins(r, d_, i, le, 1n+j, W.tail_tiles(j, q, r, TS_, e)))

# ---- Their first cells ----

def smelt_first(+ts: +List<B.Tile>, +used: +List<B.Row>, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +s: Yes(PF.sm(q))) -> Se.First(j, B.Smelt{0n, 0n, 0n, 0, 0n}, B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n)):
  %Z.smelt_cell(B.block_of(q), B.rot_of(q), B.near(ts, 0n, q), B.row_at(used, j), s) : Se.First(j, _, B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n))
  Wh.first(ts, used, j, q, eq, Z.sm_ups(B.block_of(q), s))

def lift_first(+ts: +List<B.Tile>, +used: +List<B.Row>, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +s: Yes(W.is_unl(B.block_of(q)))) -> Se.First(j, B.Lift{0, M.Silicon{}, B.ranks(B.partners(B.near(ts, 0n, q), B.row_at(used, j)))}, B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n)):
  %Z.lift_cell(B.block_of(q), B.rot_of(q), B.near(ts, 0n, q), B.row_at(used, j), s) : Se.First(j, _, B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n))
  Wh.first(ts, used, j, q, eq, Z.unl_ups(B.block_of(q), s))

def LiftCell(+u: Nat, +cells: +List<B.Cell>, +order: +List<Nat>) -> Data:
  Sigma<&2, &2, M.Item, last => Sigma<&2, &2, +List<B.Partner>, near => Se.First(u, B.Lift{0, last, near}, cells, order)>>

def lifts_put(b: Bool, +p: Nat, +r: +List<Nat>, +cells: +List<B.Cell>, +order: +List<Nat>, f: Yes(b) -> LiftCell(p, cells, order), h: Se.Unloaders(r, cells, order)) -> Se.Unloaders(Z.put(b, p, r), cells, order):
  match b:
    case True{}:
      (f({==}), h)
    case False{}:
      h

def lifts_all(qs: +List<B.Tile>, +ts: +List<B.Tile>, +used: +List<B.Row>, +n: Nat, +k: Nat, +q: B.Tile, +p: Nat, +e: {H.skip(p, ts) == qs : +List<B.Tile>}) -> Se.Unloaders(Z.us_of(qs, p, n, k, q), B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+u, +r}:
      lifts_put(Z.mate(u, p, n, k, q), p, Z.us_of(r, 1n+p, n, k, q), B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n), +h =>
        (M.Silicon{}, (B.ranks(B.partners(B.near(ts, 0n, u), B.row_at(used, p))), lift_first(ts, used, p, u, W.head_tile(p, u, r, ts, e), M.left(W.is_unl(B.block_of(u)), Nat.is_lt(p, n), M.left(W.is_unl(B.block_of(u)) && Nat.is_lt(p, n), W.touched(B.touching(u, q)) && Bool.not(Nat.is_eq(p, k)), h))))),
        lifts_all(r, ts, used, n, k, q, 1n+p, W.tail_tiles(p, u, r, ts, e)))

# ---- Who lists a smelter ----

def shy_listed(+u: B.Tile, +p: Nat, +ts: +List<B.Tile>, +skip: +List<Nat>, +x: Nat, h: Yes(J.member(skip, p))) -> Yes(Wh.shy(u, p, ts, skip, x)):
  PF.or_l(J.member(skip, p), Bool.not(W.is_unl(B.block_of(u))) || V.avoid(B.near(ts, 0n, u), x), h)

def shy_far(m: Maybe<&2, Game.Rot>, +ts: +List<B.Tile>, +u: B.Tile, +p: Nat, +skip: +List<Nat>, +x: Nat, +tx: B.Tile, +ex: C.At(ts, x, tx), +e: {B.touching(u, tx) == m : Maybe<&2, Game.Rot>}, f: Yes(W.touched(B.touching(u, tx))) -> Yes(J.member(skip, p))) -> Yes(Wh.shy(u, p, ts, skip, x)):
  match m:
    case None{}:
      PF.or_r(J.member(skip, p), Bool.not(W.is_unl(B.block_of(u))) || V.avoid(B.near(ts, 0n, u), x), PF.or_r(Bool.not(W.is_unl(B.block_of(u))), V.avoid(B.near(ts, 0n, u), x), N.off_at(ts, x, u, tx, ex, e)))
    case Some{+d}:
      shy_listed(u, p, ts, skip, x, f((%Equal.sym(Maybe<&2, Game.Rot>, B.touching(u, tx), Some{d}, e) : Yes(W.touched(_))
        {==})))

def shy_if(b: Bool, +ts: +List<B.Tile>, +u: B.Tile, +p: Nat, +skip: +List<Nat>, +x: Nat, +e: {W.is_unl(B.block_of(u)) == b : Bool}, f: Yes(W.is_unl(B.block_of(u))) -> Yes(Wh.shy(u, p, ts, skip, x))) -> Yes(Wh.shy(u, p, ts, skip, x)):
  match b:
    case True{}:
      f(e)
    case False{}:
      PF.or_r(J.member(skip, p), Bool.not(W.is_unl(B.block_of(u))) || V.avoid(B.near(ts, 0n, u), x), PF.or_l(Bool.not(W.is_unl(B.block_of(u))), V.avoid(B.near(ts, 0n, u), x), N.not_no(W.is_unl(B.block_of(u)), e)))

def mate_or(+c: Bool, +ts: +List<B.Tile>, +n: Nat, +k: Nat, +q: B.Tile, +p: Nat, +u: B.Tile, +eu: C.At(ts, p, u), +g: Yes(W.is_unl(B.block_of(u))), +l: Yes(Nat.is_lt(p, n)), +t: Yes(W.touched(B.touching(u, q))), +e: {Nat.is_eq(p, k) == c : Bool}) -> Yes(J.member(k <> Z.us_of(ts, 0n, n, k, q), p)):
  match c:
    case True{}:
      PF.or_l(Nat.is_eq(p, k), J.member(Z.us_of(ts, 0n, n, k, q), p), e)
    case False{}:
      PF.or_r(Nat.is_eq(p, k), J.member(Z.us_of(ts, 0n, n, k, q), p), (%A.add_zero(p) : Yes(J.member(Z.us_of(ts, 0n, n, k, q), _))
        Z.us_has(ts, p, 0n, n, k, q, u, eu, (%Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)) : Yes(Z.mate(u, _, n, k, q))
          Pl.and_i(W.is_unl(B.block_of(u)) && Nat.is_lt(p, n), W.touched(B.touching(u, q)) && Bool.not(Nat.is_eq(p, k)), Pl.and_i(W.is_unl(B.block_of(u)), Nat.is_lt(p, n), g, l), Pl.and_i(W.touched(B.touching(u, q)), Bool.not(Nat.is_eq(p, k)), t, N.not_no(Nat.is_eq(p, k), e)))))))

def shy_js(qs: +List<B.Tile>, G_, +k: Nat, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), +p: Nat, +e: {H.skip(p, TS_) == qs : +List<B.Tile>}) -> Yes(Wh.all_shy(qs, p, TS_, k <> Z.us_of(TS_, 0n, N_, k, q), j)):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +eu = {W.head_tile(p, u, r, TS_, e) : C.At(TS_, p, u)}
      Pl.and_i(Wh.shy(u, p, TS_, k <> Z.us_of(TS_, 0n, N_, k, q), j), Wh.all_shy(r, 1n+p, TS_, k <> Z.us_of(TS_, 0n, N_, k, q), j),
        shy_if(W.is_unl(B.block_of(u)), TS_, u, p, k <> Z.us_of(TS_, 0n, N_, k, q), j, {==}, +g => shy_far(B.touching(u, q), TS_, u, p, k <> Z.us_of(TS_, 0n, N_, k, q), j, q, eq, {==}, +t =>
          mate_or(Nat.is_eq(p, k), TS_, N_, k, q, p, u, eu, g, Z.lt_in(C.At(B.shift(T), p, u), Yes(Nat.is_lt(p, N_)), Z.unl_own(T, p, u, g, Z.seat(g_, p, u, eu))), t, {==}))),
        shy_js(r, g_, k, j, q, eq, 1n+p, W.tail_tiles(p, u, r, TS_, e)))

def OvenCells(+j: Nat, +us: +List<Nat>, +k: Nat, +P: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>) -> Data:
  M.Both(M.Both(Se.First(j, B.Smelt{0n, 0n, 0n, 0, 0n}, cells, order), Se.Unloaders(us, cells, order)), Yes(LL.avoids(List.length(&2, B.Part, P), P, cells, k <> us, j)))

def ovens_put(b: Bool, +j: Nat, +us: +List<Nat>, +r: +List<G.Mated>, +k: Nat, +P: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>, f: Yes(b) -> OvenCells(j, us, k, P, cells, order), h: Se.Ovens(r, k, P, cells, order)) -> Se.Ovens(Z.putm(b, G.Mated{j, us}, r), k, P, cells, order):
  match b:
    case True{}:
      (f({==}), h)
    case False{}:
      h

def ovens(qs: +List<B.Tile>, D_, +used: +List<B.Row>, +i: Nat, +j: Nat, +e: {H.skip(j, TS_) == qs : +List<B.Tile>}) -> Se.Ovens(Z.js_of(qs, j, TS_, N_, i, k, tk), k, PS_, B.cells(TS_, 0n, TS_, Nil{}, used), B.order(TS_, 0n)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +r}:
      +eq = {W.head_tile(j, q, r, TS_, e) : C.At(TS_, j, q)}
      ovens_put(Z.server(q, j, i, tk), j, Z.us_of(TS_, 0n, N_, k, q), Z.js_of(r, 1n+j, TS_, N_, i, k, tk), k, PS_, B.cells(TS_, 0n, TS_, Nil{}, used), B.order(TS_, 0n), +h =>
        ((smelt_first(TS_, used, j, q, eq, server_at(T, j, i, q, tk, h)), lifts_all(TS_, TS_, used, N_, k, q, 0n, {==})), Wh.avoids(List.length(&2, B.Part, PS_), TS_, on, used, k <> Z.us_of(TS_, 0n, N_, k, q), j, shy_js(TS_, g_, k, j, q, eq, 0n, {==}))),
        ovens(r, d_, used, i, 1n+j, W.tail_tiles(j, q, r, TS_, e)))

# ---- The rest beside k ----

def hollow_put(b: Bool, +p: Nat, +r: +List<Nat>, +w: B.Work, f: Yes(b) -> Yes(Ho.hollow(V.cell(B.cells_of(w), p))), h: R.Hollows(r, w)) -> R.Hollows(Z.put(b, p, r), w):
  match b:
    case True{}:
      (f({==}), h)
    case False{}:
      h

def hollow_at(+ts: +List<B.Tile>, +used: +List<B.Row>, +j: Nat, +q: B.Tile, +eq: C.At(ts, j, q), +s: Yes(Bool.not(PF.sm(q)))) -> Yes(Ho.hollow(V.cell(B.cells(ts, 0n, ts, Nil{}, used), j))):
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells(ts, 0n, ts, Nil{}, used), j), Some{Wh.cell_of(ts, used, j, q)}, Wh.cell_here(ts, used, j, q, eq)) : Yes(Ho.hollow(_))
  Z.hollow_cell(B.block_of(q), B.rot_of(q), B.near(ts, 0n, q), B.row_at(used, j), s)

def hollows(qs: +List<B.Tile>, +ts: +List<B.Tile>, +used: +List<B.Row>, +o: Nat, +tk: B.Tile, +j: Nat, +e: {H.skip(j, ts) == qs : +List<B.Tile>}) -> R.Hollows(Z.xs_of(qs, j, o, tk), B.Work{B.cells(ts, 0n, ts, Nil{}, used), Nil{}, B.order(ts, 0n), 0n, False{}, False{}}):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +r}:
      hollow_put(Z.other(q, j, o, tk), j, Z.xs_of(r, 1n+j, o, tk), B.Work{B.cells(ts, 0n, ts, Nil{}, used), Nil{}, B.order(ts, 0n), 0n, False{}, False{}}, +h =>
        hollow_at(ts, used, j, q, W.head_tile(j, q, r, ts, e), M.left(Bool.not(PF.sm(q)), Bool.not(Nat.is_eq(j, o)), M.right(W.touched(B.touching(tk, q)), Bool.not(PF.sm(q)) && Bool.not(Nat.is_eq(j, o)), h))),
        hollows(r, ts, used, o, tk, 1n+j, W.tail_tiles(j, q, r, ts, e)))
'''
def table(names,f):
    import itertools
    s="match "+" ".join(names)+":\n"
    for vs in itertools.product((True,False),repeat=len(names)):
        s+="    case "+" ".join("%s{}"%v for v in vs)+":\n      "+f(*vs)+"\n"
    return s
o=o.replace("Z3\n",table("acb",lambda a,c,b:"{==}")+"\n").replace("def not_both(+a: Bool, +c: Bool, +b: Bool)","def not_both(a: Bool, c: Bool, b: Bool)")
o=o.replace("Z4\n",table("cab",lambda c,a,b:"{==}" if b else ("M.clash(nc)" if False else ("nc" if c else ("y" if not a else "h"))))+"\n").replace("def lean_at(+c: Bool, +a: Bool, +b: Bool","def lean_at(c: Bool, a: Bool, b: Bool")
o=fin(o)
open("model/LeakRing.bend","w").write(o)
