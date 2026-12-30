src=open("explore/cross/ring.py").read()
exec(src.split("\no=hd+")[0])
hd=hd.replace("import ./LeakSetup.bend as Se\n","import ./LeakRing.bend as Ri\nimport ./LeakSetup.bend as Se\n").replace("import ./Timing.bend as T\n","import ./Slope.bend as Sl\nimport ./Timing.bend as T\n")
OT="C.out_tile(P.Outlet{X, Y, S})"
OO="+X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S)), +o: Nat, +eo: C.At(TS_, o, OT_), +no: Yes(Nat.is_le(N_, o)), +v: Nat, +ev: C.At(TS_, v, C.void_tile(P.Outlet{X, Y, S}, C.G2{}))"
oo="X, Y, S, ck, lo, o, eo, no, v, ev"
JS="Z.js_of(TS_, 0n, TS_, N_, i, k, tk)"
XS="Z.xs_of(TS_, 0n, o, tk)"
AL="raws(TS_, 0n, o, tk)"
E="+i: Nat, +hu: Yes(W.hush(TS_, 0n, N_, tk)), +o: Nat"
e="i, hu, o"
KN="known(%s, i, JS_, XS_, PS_)"
hd=hd.replace("import ./LeakPick.bend as K\n","import ./LeakParts.bend as Pa\nimport ./LeakPick.bend as K\n")
o=hd+'''# The order in which the unloader k looks at its neighbours, with a luck that puts the belt outside
# the outlet last.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The luck: one at the belt o, nothing at the others ----

def mark_if(m: Maybe<&2, Game.Rot>, b: Bool, r: +List<Nat>) -> +List<Nat>:
  match m:
    case None{}:
      r
    case Some{d}:
      M.ones(b) <> r

def marks(qs: +List<B.Tile>, +j: Nat, +o: Nat, +tk: B.Tile) -> +List<Nat>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+q, r}:
      mark_if(B.touching(tk, q), Nat.is_eq(j, o), marks(r, 1n+j, o, tk))

def rows(k: Nat, xs: +List<Nat>) -> +List<B.Row>:
  match k:
    case 0n:
      [B.Row{xs}]
    case 1n+j:
      B.Row{Nil{}} <> rows(j, xs)

def rows_at(k: Nat, -xs: +List<Nat>) -> {B.row_at(rows(k, xs), k) == xs : +List<Nat>}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      rows_at(j, xs)

def raws(+qs: +List<B.Tile>, +j: Nat, +o: Nat, +tk: B.Tile) -> +List<B.Partner>:
  B.partners(B.near(qs, j, tk), marks(qs, j, o, tk))

# ---- How many come before ----

def lt_zero(u: Nat) -> No(Nat.is_lt(u, 0n)):
  match u:
    case 0n:
      {==}
    case 1n+v:
      {==}

def none_below(ps: +List<B.Partner>) -> {B.below(ps, 0n) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, +used}, +r}:
      %Equal.sym(Bool, Nat.is_lt(used, 0n), False{}, lt_zero(used)) : {Nat.add(M.ones(_), B.below(r, 0n)) == 0n : Nat}
      none_below(r)

def low_here(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +t: Yes(W.touched(m)), +n: No(b)) -> Yes(Nat.is_lt(0n, B.below(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), 1n))):
  match m b:
    case None{} b:
      Empty.absurd(Yes(Nat.is_lt(0n, B.below(B.partners(ws, us), 1n))), M.clash(t))
    case Some{d} True{}:
      Empty.absurd(Yes(Nat.is_lt(0n, B.below(B.partners(ws, us), 1n))), A.true_false(n))
    case Some{d} False{}:
      {==}

def low_past(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +h: Yes(Nat.is_lt(0n, B.below(B.partners(ws, us), 1n)))) -> Yes(Nat.is_lt(0n, B.below(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), 1n))):
  match m b:
    case None{} b:
      h
    case Some{d} True{}:
      h
    case Some{d} False{}:
      {==}

def one_low(qs: +List<B.Tile>, m: Nat, +j: Nat, +o: Nat, +tk: B.Tile, +q: B.Tile, +e: C.At(qs, m, q), +n: No(Nat.is_eq(Nat.add(m, j), o)), +t: Yes(W.touched(B.touching(tk, q)))) -> Yes(Nat.is_lt(0n, B.below(raws(qs, j, o, tk), 1n))):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, q, Yes(Nat.is_lt(0n, 0n)), e)
    case Con{+u, +r} 0n:
      low_here(B.touching(tk, u), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), (%Equal.sym(B.Tile, u, q, W.tile_same(u, q, e)) : Yes(W.touched(B.touching(tk, _)))
        t), n)
    case Con{+u, +r} 1n++m:
      low_past(B.touching(tk, u), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), one_low(r, m, {1n+j : Nat}, o, tk, q, e, (%Equal.sym(Nat, Nat.add(m, 1n+j), 1n+Nat.add(m, j), A.add_succ(m, j)) : No(Nat.is_eq(_, o))
        n), t))

def plen(ps: +List<B.Partner>) -> Nat:
  List.length(&2, B.Partner, ps)

def bit_step(b: Bool, +x: Nat, +y: Nat, +h: Yes(Nat.is_le(x, y))) -> Yes(Nat.is_le(Nat.add(M.ones(b), x), 1n+y)):
  match b:
    case True{}:
      h
    case False{}:
      A.le_trans(x, y, 1n+y, h, A.le_succ(y))

def low_len(ps: +List<B.Partner>, +all: +List<B.Partner>) -> Yes(Nat.is_le(B.below(ps, 1n), plen(B.ranks.go(ps, all)))):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, +used}, +r}:
      bit_step(Nat.is_lt(used, 1n), B.below(r, 1n), plen(B.ranks.go(r, all)), low_len(r, all))

def long_here(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +all: +List<B.Partner>, +t: Yes(W.touched(m)), +n: Yes(b)) -> Yes(Nat.is_le(1n+B.below(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), 1n), plen(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), all)))):
  match m b:
    case None{} b:
      Empty.absurd(Yes(Nat.is_le(1n+B.below(B.partners(ws, us), 1n), plen(B.ranks.go(B.partners(ws, us), all)))), M.clash(t))
    case Some{d} False{}:
      Empty.absurd(Yes(Nat.is_le(1n+B.below(B.partners(ws, us), 1n), plen(B.ranks.go(B.partners(ws, us), all)))), M.clash(n))
    case Some{d} True{}:
      low_len(B.partners(ws, us), all)

def long_past(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +all: +List<B.Partner>, +h: Yes(Nat.is_le(1n+B.below(B.partners(ws, us), 1n), plen(B.ranks.go(B.partners(ws, us), all))))) -> Yes(Nat.is_le(1n+B.below(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), 1n), plen(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), all)))):
  match m b:
    case None{} b:
      h
    case Some{d} True{}:
      A.le_trans(1n+B.below(B.partners(ws, us), 1n), plen(B.ranks.go(B.partners(ws, us), all)), 1n+plen(B.ranks.go(B.partners(ws, us), all)), h, A.le_succ(plen(B.ranks.go(B.partners(ws, us), all))))
    case Some{d} False{}:
      h

def long(qs: +List<B.Tile>, m: Nat, +j: Nat, +o: Nat, +tk: B.Tile, +q: B.Tile, +all: +List<B.Partner>, +e: C.At(qs, m, q), +n: Yes(Nat.is_eq(Nat.add(m, j), o)), +t: Yes(W.touched(B.touching(tk, q)))) -> Yes(Nat.is_le(1n+B.below(raws(qs, j, o, tk), 1n), plen(B.ranks.go(raws(qs, j, o, tk), all)))):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, q, Yes(Nat.is_le(1n, 0n)), e)
    case Con{+u, +r} 0n:
      long_here(B.touching(tk, u), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), all, (%Equal.sym(B.Tile, u, q, W.tile_same(u, q, e)) : Yes(W.touched(B.touching(tk, _)))
        t), n)
    case Con{+u, +r} 1n++m:
      long_past(B.touching(tk, u), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), all, long(r, m, {1n+j : Nat}, o, tk, q, all, e, (%Equal.sym(Nat, Nat.add(m, 1n+j), 1n+Nat.add(m, j), A.add_succ(m, j)) : Yes(Nat.is_eq(_, o))
        n), t))

def two_up(+a: Nat, +b: Nat, +x: Yes(Nat.is_lt(0n, a)), +y: Yes(Nat.is_le(1n+a, b))) -> No(Nat.is_lt(b, 2n)):
  Pl.refute(Nat.is_lt(b, 2n), +h => M.clash((%A.lt_irrefl(b) : Yes(_)
    A.lt_le_trans(b, 2n, b, h, A.le_trans(2n, 1n+a, b, A.succ_le_of_lt(0n, a, x), y)))))

# ---- Each smelter of js is looked at ----

def list_here(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +all: +List<B.Partner>, +t: Yes(W.touched(m))) -> Yes(K.listed(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), all), j)):
  match m:
    case None{}:
      Empty.absurd(Yes(K.listed(B.ranks.go(B.partners(ws, us), all), j)), M.clash(t))
    case Some{d}:
      PF.or_l(Nat.is_eq(j, j), K.listed(B.ranks.go(B.partners(ws, us), all), j), M.nat_same(j))

def list_past(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +all: +List<B.Partner>, +x: Nat, +h: Yes(K.listed(B.ranks.go(B.partners(ws, us), all), x))) -> Yes(K.listed(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), all), x)):
  match m:
    case None{}:
      h
    case Some{d}:
      PF.or_r(Nat.is_eq(j, x), K.listed(B.ranks.go(B.partners(ws, us), all), x), h)

def list_at(qs: +List<B.Tile>, m: Nat, +j: Nat, +o: Nat, +tk: B.Tile, +q: B.Tile, +all: +List<B.Partner>, +e: C.At(qs, m, q), +t: Yes(W.touched(B.touching(tk, q)))) -> Yes(K.listed(B.ranks.go(raws(qs, j, o, tk), all), Nat.add(m, j))):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, q, Yes(K.listed(Nil{}, Nat.add(m, j))), e)
    case Con{+u, +r} 0n:
      list_here(B.touching(tk, u), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), all, (%Equal.sym(B.Tile, u, q, W.tile_same(u, q, e)) : Yes(W.touched(B.touching(tk, _)))
        t))
    case Con{+u, +r} 1n++m:
      list_past(B.touching(tk, u), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), all, 1n+Nat.add(m, j), (%A.add_succ(m, j) : Yes(K.listed(B.ranks.go(raws(r, 1n+j, o, tk), all), _))
        list_at(r, m, {1n+j : Nat}, o, tk, q, all, e, t)))

def all_put(b: Bool, +j: Nat, +us: +List<Nat>, +r: +List<G.Mated>, +ps: +List<B.Partner>, f: Yes(b) -> Yes(K.listed(ps, j)), h: Yes(R.allin(r, ps))) -> Yes(R.allin(Z.putm(b, G.Mated{j, us}, r), ps)):
  match b:
    case True{}:
      Pl.and_i(K.listed(ps, j), R.allin(r, ps), f({==}), h)
    case False{}:
      h

def all_in(qs: +List<B.Tile>, +ts: +List<B.Tile>, +n: Nat, +i: Nat, +k: Nat, +tk: B.Tile, +o: Nat, +j: Nat, +e: {H.skip(j, ts) == qs : +List<B.Tile>}) -> Yes(R.allin(Z.js_of(qs, j, ts, n, i, k, tk), B.ranks(raws(ts, 0n, o, tk)))):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      all_put(Z.server(q, j, i, tk), j, Z.us_of(ts, 0n, n, k, q), Z.js_of(r, 1n+j, ts, n, i, k, tk), B.ranks(raws(ts, 0n, o, tk)), +h =>
        (%A.add_zero(j) : Yes(K.listed(B.ranks(raws(ts, 0n, o, tk)), _))
          list_at(ts, j, 0n, o, tk, q, raws(ts, 0n, o, tk), W.head_tile(j, q, r, ts, e), M.left(W.touched(B.touching(tk, q)), PF.sm(q) && Bool.not(Nat.is_eq(j, i)), h))),
        all_in(r, ts, n, i, k, tk, o, 1n+j, W.tail_tiles(j, q, r, ts, e)))

# ---- Each neighbour has its place ----

def soft(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), +tk: B.Tile, +hu: Yes(W.hush(TS_, 0n, N_, tk)), +t: Yes(W.touched(B.touching(tk, q))), s: Z.Seat(T, j, q)) -> No(B.stack_block(B.block_of(q))):
  match s:
    case Inl{z}:
      Z.plain_stack(B.block_of(q), W.hush_at(TS_, j, N_, tk, q, eq, hu, PF.or_l(Nat.is_lt(j, N_), C.is_span(B.block_of(q)), Z.lt_in(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, N_)), z)), PF.or_r(W.touched(B.touching(q, tk)), W.touched(B.touching(tk, q)), t)))
    case Inr{h}:
      Z.dull_stack(B.block_of(q), h)

def known_sm(b: Bool, D_, E_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), +nj: No(Nat.is_eq(j, o)), +ni: No(Nat.is_eq(j, i)), +t: Yes(W.touched(B.touching(tk, q))), +e: {PF.sm(q) == b : Bool}) -> Yes(R.mated(JS_, j) || (J.member(XS_, j) && R.unstacked(List.get(&2, B.Part, PS_, j)))):
  match b:
    case True{}:
      PF.or_l(R.mated(JS_, j), J.member(XS_, j) && R.unstacked(List.get(&2, B.Part, PS_, j)), (%A.add_zero(j) : Yes(R.mated(JS_, _))
        Z.js_has(TS_, j, 0n, TS_, N_, i, k, tk, q, eq, (%Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : Yes(Z.server(q, _, i, tk))
          Pl.and_i(W.touched(B.touching(tk, q)), PF.sm(q) && Bool.not(Nat.is_eq(j, i)), t, Pl.and_i(PF.sm(q), Bool.not(Nat.is_eq(j, i)), e, N.not_no(Nat.is_eq(j, i), ni)))))))
    case False{}:
      PF.or_r(R.mated(JS_, j), J.member(XS_, j) && R.unstacked(List.get(&2, B.Part, PS_, j)), Pl.and_i(J.member(XS_, j), R.unstacked(List.get(&2, B.Part, PS_, j)), (%A.add_zero(j) : Yes(J.member(XS_, _))
        Z.xs_has(TS_, j, 0n, o, tk, q, eq, (%Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : Yes(Z.other(q, _, o, tk))
          Pl.and_i(W.touched(B.touching(tk, q)), Bool.not(PF.sm(q)) && Bool.not(Nat.is_eq(j, o)), t, Pl.and_i(Bool.not(PF.sm(q)), Bool.not(Nat.is_eq(j, o)), N.not_no(PF.sm(q), e), N.not_no(Nat.is_eq(j, o), nj)))))),
        Z.loose_at(TS_, on, j, q, eq, soft(T, I, Os, j, q, eq, tk, hu, t, Z.seat(g_, j, q, eq)))))

def known_i(b: Bool, D_, E_, +j: Nat, +q: B.Tile, +eq: C.At(TS_, j, q), +nj: No(Nat.is_eq(j, o)), +t: Yes(W.touched(B.touching(tk, q))), +e: {Nat.is_eq(j, i) == b : Bool}) -> Yes(R.known(j, i, JS_, XS_, PS_)):
  match b:
    case True{}:
      PF.or_l(Nat.is_eq(j, i), R.mated(JS_, j) || (J.member(XS_, j) && R.unstacked(List.get(&2, B.Part, PS_, j))), e)
    case False{}:
      PF.or_r(Nat.is_eq(j, i), R.mated(JS_, j) || (J.member(XS_, j) && R.unstacked(List.get(&2, B.Part, PS_, j))), known_sm(PF.sm(q), d_, e_, j, q, eq, nj, e, t, {==}))

def role_of(+all: +List<B.Partner>, +j: Nat, -d: Game.Rot, +i: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +h: Yes(R.known(j, i, js, xs, parts))) -> Yes(R.role(B.Partner{j, d, B.below(all, 0n)}, i, js, xs, parts)):
  %Equal.sym(Nat, B.below(all, 0n), 0n, none_below(all)) : Yes(R.role(B.Partner{j, d, _}, i, js, xs, parts))
  h

def roles_put(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +all: +List<B.Partner>, +i: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +nb: No(b), f: Yes(W.touched(m)) -> Yes(R.known(j, i, js, xs, parts)), h: Yes(R.roles(B.ranks.go(B.partners(ws, us), all), i, js, xs, parts))) ->
    Yes(R.roles(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), all), i, js, xs, parts)):
  match m b:
    case None{} b:
      h
    case Some{d} True{}:
      Empty.absurd(Yes(R.roles(B.Partner{j, d, B.below(all, 1n)} <> B.ranks.go(B.partners(ws, us), all), i, js, xs, parts)), A.true_false(nb))
    case Some{+d} False{}:
      Pl.and_i(R.role(B.Partner{j, d, B.below(all, 0n)}, i, js, xs, parts), R.roles(B.ranks.go(B.partners(ws, us), all), i, js, xs, parts), role_of(all, j, d, i, js, xs, parts, f({==})), h)

def places_put(m: Maybe<&2, Game.Rot>, b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +all: +List<B.Partner>, +i: Nat, +o: Nat, +S: Game.Rot, +ud: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +nb: No(b), f: Yes(W.touched(m)) -> Yes(R.known(j, i, js, xs, parts)), h: R.Places(B.ranks.go(B.partners(ws, us), all), i, o, S, ud, js, xs, parts)) ->
    R.Places(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), all), i, o, S, ud, js, xs, parts):
  match m b:
    case None{} b:
      h
    case Some{d} True{}:
      Empty.absurd(R.Places(B.Partner{j, d, B.below(all, 1n)} <> B.ranks.go(B.partners(ws, us), all), i, o, S, ud, js, xs, parts), A.true_false(nb))
    case Some{+d} False{}:
      (False{}, (role_of(all, j, d, i, js, xs, parts, f({==})), h))

def places_o(+m: Maybe<&2, Game.Rot>, +b: Bool, +j: Nat, +ws: +List<B.Way>, +us: +List<Nat>, +all: +List<B.Partner>, +i: Nat, +o: Nat, +S: Game.Rot, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +yb: Yes(b), +ej: {j == o : Nat}, +em: {m == Some{S} : Maybe<&2, Game.Rot>}, +pa: Yes(Nat.is_lt(0n, B.below(all, 1n))), h: Yes(R.roles(B.ranks.go(B.partners(ws, us), all), i, js, xs, parts))) ->
    R.Places(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, b, us)), all), i, o, S, A.pred(B.below(all, 1n)), js, xs, parts):
  %Equal.sym(Bool, b, True{}, yb) : R.Places(B.ranks.go(B.partners(B.way_if(m, j, ws), mark_if(m, _, us)), all), i, o, S, A.pred(B.below(all, 1n)), js, xs, parts)
  %Equal.sym(Maybe<&2, Game.Rot>, m, Some{S}, em) : R.Places(B.ranks.go(B.partners(B.way_if(_, j, ws), mark_if(_, True{}, us)), all), i, o, S, A.pred(B.below(all, 1n)), js, xs, parts)
  (True{}, ((%ej : {B.Partner{j, S, B.below(all, 1n)} == B.Partner{_, S, 1n+A.pred(B.below(all, 1n))} : B.Partner}
    %Equal.sym(Nat, 1n+A.pred(B.below(all, 1n)), B.below(all, 1n), Fe.pred_up(B.below(all, 1n), pa)) : {B.Partner{j, S, B.below(all, 1n)} == B.Partner{j, S, _} : B.Partner}
    {==}), h))

def roles_all(qs: +List<B.Tile>, D_, E_, +j: Nat, +lt: Yes(Nat.is_lt(o, j)), +e: {H.skip(j, TS_) == qs : +List<B.Tile>}) -> Yes(R.roles(B.ranks.go(raws(qs, j, o, tk), AL_), i, JS_, XS_, PS_)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +nj = {N.lt_no(o, j, lt, Nat.is_eq(j, o), {==}) : No(Nat.is_eq(j, o))}
      roles_put(B.touching(tk, q), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), AL_, i, JS_, XS_, PS_, nj, +t => known_i(Nat.is_eq(j, i), d_, e_, j, q, W.head_tile(j, q, r, TS_, e), nj, t, {==}),
        roles_all(r, d_, e_, 1n+j, A.lt_le_trans(o, j, 1n+j, lt, A.le_succ(j)), W.tail_tiles(j, q, r, TS_, e)))

def places_all(qs: +List<B.Tile>, m: Nat, D_, E_, +ot: B.Tile, +S: Game.Rot, +tt: {B.touching(tk, ot) == Some{S} : Maybe<&2, Game.Rot>}, +pa: Yes(Nat.is_lt(0n, B.below(AL_, 1n))), +j: Nat, +e: {H.skip(j, TS_) == qs : +List<B.Tile>}, +em: C.At(qs, m, ot), +ej: {Nat.add(m, j) == o : Nat}) ->
    R.Places(B.ranks.go(raws(qs, j, o, tk), AL_), i, o, S, A.pred(B.below(AL_, 1n)), JS_, XS_, PS_):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, ot, Empty, em)
    case Con{+q, +r} 0n:
      places_o(B.touching(tk, q), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), AL_, i, o, S, JS_, XS_, PS_, (%ej : Yes(Nat.is_eq(j, _))
        M.nat_same(j)), ej, (%Equal.sym(B.Tile, q, ot, W.tile_same(q, ot, em)) : {B.touching(tk, _) == Some{S} : Maybe<&2, Game.Rot>}
        tt), pa, roles_all(r, d_, e_, 1n+j, (%ej : Yes(Nat.is_lt(_, 1n+j))
        A.lt_succ(j)), W.tail_tiles(j, q, r, TS_, e)))
    case Con{+q, +r} 1n++m:
      +nj = {N.lt_no2(j, o, (%ej : Yes(Nat.is_lt(j, _))
        A.lt_le_trans(j, 1n+j, 1n+Nat.add(m, j), A.lt_succ(j), A.le_add_l(m, j))), Nat.is_eq(j, o), {==}) : No(Nat.is_eq(j, o))}
      places_put(B.touching(tk, q), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), marks(r, 1n+j, o, tk), AL_, i, o, S, A.pred(B.below(AL_, 1n)), JS_, XS_, PS_, nj, +t => known_i(Nat.is_eq(j, i), d_, e_, j, q, W.head_tile(j, q, r, TS_, e), nj, t, {==}),
        places_all(r, m, d_, e_, ot, S, tt, pa, 1n+j, W.tail_tiles(j, q, r, TS_, e), em, (%Equal.sym(Nat, Nat.add(m, 1n+j), 1n+Nat.add(m, j), A.add_succ(m, j)) : {_ == o : Nat}
          ej)))

# ---- Nobody else lists i or o ----

def mine(+k: Nat, +p: Nat, +h: Yes(Nat.is_eq(p, k))) -> Yes(J.member([k], p)):
  PF.or_l(Nat.is_eq(p, k), False{}, h)

def or_2(b: Bool, -c: Bool, +h: Yes(b || c), f: Yes(b) -> Empty) -> Yes(c):
  match b:
    case True{}:
      Empty.absurd(Yes(c), f({==}))
    case False{}:
      h

def shy_i(qs: +List<B.Tile>, G_, +k: Nat, +i: Nat, +ti: B.Tile, +ei: C.At(TS_, i, ti), +al: Yes(W.alone(TS_, 0n, N_, ti, k)), +p: Nat, +e: {H.skip(p, TS_) == qs : +List<B.Tile>}) -> Yes(Wh.all_shy(qs, p, TS_, [k], i)):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +eu = {W.head_tile(p, u, r, TS_, e) : C.At(TS_, p, u)}
      Pl.and_i(Wh.shy(u, p, TS_, [k], i), Wh.all_shy(r, 1n+p, TS_, [k], i),
        Ri.shy_if(W.is_unl(B.block_of(u)), TS_, u, p, [k], i, {==}, +g => Ri.shy_far(B.touching(u, ti), TS_, u, p, [k], i, ti, ei, {==}, +t =>
          mine(k, p, or_2(W.plain(u), Nat.is_eq(p, k), W.alone_at(TS_, p, N_, ti, k, u, eu, al, PF.or_l(Nat.is_lt(p, N_), C.is_span(B.block_of(u)), Z.lt_in(C.At(B.shift(T), p, u), Yes(Nat.is_lt(p, N_)), Z.unl_own(T, p, u, g, Z.seat(g_, p, u, eu)))), W.meets_l(u, ti, t)), +y => Z.plain_unl(B.block_of(u), y, g))))),
        shy_i(r, g_, k, i, ti, ei, al, 1n+p, W.tail_tiles(p, u, r, TS_, e)))

def port_k(m: Maybe<&2, Game.Rot>, G_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), OO_, +p: Nat, +u: B.Tile, +eu: C.At(B.shift(T), p, u), +em: {B.touching(u, OT_) == m : Maybe<&2, Game.Rot>}, +t: Yes(W.touched(m))) -> Yes(Nat.is_eq(p, k)):
  match m:
    case None{}:
      Empty.absurd(Yes(Nat.is_eq(p, k)), M.clash(t))
    case Some{+d}:
      %C.one_block(TS_, p, k, u, tk, C.port_cell(X, Y), C.in_site(T, I, Os, p, u, eu), C.in_site(T, I, Os, k, tk, ek), L.edge_port(u, X, Y, S, d, C.edge(T, p, u, eu, X, Y, S, C.G1{}, d, B.Conveyor{}, S, {==}, lo, L.on_some(B.touching(u, OT_), d, em))), ck, C.world_apart(T, I, Os, w)) : Yes(Nat.is_eq(p, _))
      M.nat_same(p)

def shy_o(qs: +List<B.Tile>, G_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), OO_, +p: Nat, +e: {H.skip(p, TS_) == qs : +List<B.Tile>}) -> Yes(Wh.all_shy(qs, p, TS_, [k], o)):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      +eu = {W.head_tile(p, u, r, TS_, e) : C.At(TS_, p, u)}
      Pl.and_i(Wh.shy(u, p, TS_, [k], o), Wh.all_shy(r, 1n+p, TS_, [k], o),
        Ri.shy_if(W.is_unl(B.block_of(u)), TS_, u, p, [k], o, {==}, +g => Ri.shy_far(B.touching(u, OT_), TS_, u, p, [k], o, OT_, eo, {==}, +t =>
          mine(k, p, port_k(B.touching(u, OT_), g_, k, tk, ek, oo_, p, u, Z.at_in(C.At(B.shift(T), p, u), Yes(Nat.is_lt(p, N_)), Z.unl_own(T, p, u, g, Z.seat(g_, p, u, eu))), {==}, t)))),
        shy_o(r, g_, k, tk, ek, oo_, 1n+p, W.tail_tiles(p, u, r, TS_, e)))

# ---- Nobody else hands them anything ----

def safes_i(qs: +List<B.Tile>, D_, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(TS_, 0n, N_, ti, k)), +R0: +List<B.Part>, +sp: Yes(V.spurns(List.get(&2, B.Part, R0, i), M.Silicon{})), +j: Nat, +e: {H.skip(j, TS_) == qs : +List<B.Tile>}) -> Yes(Wh.all_safe(qs, TS_, R0, i)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      Pl.and_i(Pa.safe(TS_, R0, i, q), Wh.all_safe(r, TS_, R0, i), L.safe_i(g_, R0, i, ti, ei, si, k, tk, ek, uk, al, sp, j, q, W.head_tile(j, q, r, TS_, e)),
        safes_i(r, d_, i, ti, ei, si, al, R0, sp, 1n+j, W.tail_tiles(j, q, r, TS_, e)))

def safes_o(qs: +List<B.Tile>, D_, OO_, +R0: +List<B.Part>, +j: Nat, +e: {H.skip(j, TS_) == qs : +List<B.Tile>}) -> Yes(Wh.all_safe(qs, TS_, R0, o)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      Pl.and_i(Pa.safe(TS_, R0, o, q), Wh.all_safe(r, TS_, R0, o), L.safe_o(g_, R0, k, tk, ek, uk, oo_, j, q, W.head_tile(j, q, r, TS_, e)),
        safes_o(r, d_, oo_, R0, 1n+j, W.tail_tiles(j, q, r, TS_, e)))
'''
o=o.replace("import ./LeakGroup.bend as G\n","import ./LeakFeeds.bend as Fe\nimport ./LeakGroup.bend as G\n")
_fin=fin
def fin(o):
    for a,b in (("E_",E),("e_",e),("OO_",OO),("oo_",oo),("OT_",OT),("JS_",JS),("XS_",XS),("AL_",AL)): o=re.sub(r"(?<![A-Za-z0-9_])"+a+r"(?![A-Za-z0-9_])",lambda m:b,o)
    return _fin(o)
if __name__=="__main__": open("model/LeakSpots.bend","w").write(fin(o))
