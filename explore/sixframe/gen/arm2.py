KP="K.place(rope, U.partner_to(p))"; KQ="K.place(rope, U.partner_to(q))"
EPS="S.c_ps(x)"
o2=f'''
# ---- One goes over ----

# Now k visits to go.
def Then(+t: M.Timing, +rope: +List<Nat>, +ws: +List<B.Way>, +us: +List<Nat>, +qs: +List<B.Partner>, +y: U32) -> Data:
  M.Both(K.Crew(rope, ws, us, qs), Cl.Again(Cl.unit(t), Cl.full(t), y))

def len_held(+o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +c: Nat, +a: M.Yes(L.among(c, rope))) -> T.Le(1n+K.place(rope, c), M.len(H.helds(o, zs, rope))):
  %Equal.sym(Nat, M.len(H.helds(o, zs, rope)), M.len(rope), H.len_helds(o, zs, rope)) : T.Le(1n+K.place(rope, c), _)
  W.place_in(rope, c, a)

# The haul in the words of the seam.
def says(CTX, +g: H.Good(EV), +k: {{S.c_k(x) == 1n : Nat}}, +p: B.Partner, +q: B.Partner, +lo: H.Low(EV, p), +hi: H.High(EV, q), op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)), +ld: Load(EV, p, q), +ap: M.Yes(L.among(U.partner_to(p), rope)), +aq: M.Yes(L.among(U.partner_to(q), rope)),
  +ne: M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))), +j: Nat, +jj: M.Both(T.Le(5n, j), T.Le(j, 6n))) -> N.Hauls(N.Pass{{{KQ}, {KP}, j}}, S.c_k(x), S.c_us(x), H.helds(o, zs, rope)):
  (k, (jj, ((len_held(o, zs, rope, U.partner_to(q), aq), len_held(o, zs, rope, U.partner_to(p), ap)),
    (((%Equal.sym(Nat, N.num(H.helds(o, zs, rope), {KQ}), H.held(o, zs, U.partner_to(q)), H.num_held(o, zs, rope, U.partner_to(q), aq)) : T.Le(1n, _)
        some_one(H.h_of(EV, U.partner_to(q)), M.snd(M.Yes(Nat.is_lt(H.h_of(EV, U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(EV, U.partner_to(q)), 0n))), ld))),
      (%Equal.sym(Nat, N.num(H.helds(o, zs, rope), {KP}), H.held(o, zs, U.partner_to(p)), H.num_held(o, zs, rope, U.partner_to(p), ap)) : T.Le(1n+_, 10n)
        Pu.lt_le(H.h_of(EV, U.partner_to(p)), 10n, M.fst(M.Yes(Nat.is_lt(H.h_of(EV, U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(EV, U.partner_to(q)), 0n))), ld)))),
      (W.apart(rope, U.partner_to(q), U.partner_to(p), ap, ne),
        ((%Equal.sym(Nat, N.num(H.helds(o, zs, rope), {KP}), H.held(o, zs, U.partner_to(p)), H.num_held(o, zs, rope, U.partner_to(p), ap)) : N.Emptiest(_, N.num(S.c_us(x), {KP}), H.helds(o, zs, rope), S.c_us(x))
          R.emptiest(EV, g, p, lo, op)),
        (%Equal.sym(Nat, N.num(H.helds(o, zs, rope), {KQ}), H.held(o, zs, U.partner_to(q)), H.num_held(o, zs, rope, U.partner_to(q), aq)) : N.Fullest(_, N.num(S.c_us(x), {KQ}), H.helds(o, zs, rope), S.c_us(x))
          R.fullest(EV, g, q, hi, oq))))))))

def flip_no(b: Bool, +n: Nat, +m: Nat, +ne: M.No(Nat.is_eq(n, m)), +q: {{Nat.is_eq(m, n) == b : Bool}}) -> M.No(Nat.is_eq(m, n)):
  match b:
    case False{{}}:
      q
    case True{{}}:
      Empty.absurd(M.No(Nat.is_eq(m, n)), U.yes_no(Nat.is_eq(n, m), (%A.eq_of_is_eq(m, n, q) : M.Yes(Nat.is_eq(_, m))
        A.is_eq_refl(m)), ne))

# The two smelters under their numbers in the rope.
def shifts(+o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +c: Nat, +d: Nat, +j: Nat, +y1: S.Stove, +y2: S.Stove, +ac: M.Yes(L.among(c, rope)), +ad: M.Yes(L.among(d, rope)), +g1: {{S.get(zs, c) == Some{{S.OnStove{{y1}}}} : Maybe<&2, S.Spot>}}, +g2: {{S.get(zs, d) == Some{{S.OnStove{{y2}}}} : Maybe<&2, S.Spot>}}, +ne: M.No(Nat.is_eq(c, d))) ->
    Shift(o, zs, rope, N.Pass{{K.place(rope, d), K.place(rope, c), j}}, S.set(d, S.OnStove{{draw(o, y2)}}, S.set(c, S.OnStove{{Pu.fill(o, y1)}}, zs))):
  %Equal.sym(Nat, N.num(rope, K.place(rope, d)), d, H.name_at(rope, d, ad)) : Swapped(o, zs, N.num(rope, K.place(rope, c)), _, S.set(d, S.OnStove{{draw(o, y2)}}, S.set(c, S.OnStove{{Pu.fill(o, y1)}}, zs)))
  %Equal.sym(Nat, N.num(rope, K.place(rope, c)), c, H.name_at(rope, c, ac)) : Swapped(o, zs, _, d, S.set(d, S.OnStove{{draw(o, y2)}}, S.set(c, S.OnStove{{Pu.fill(o, y1)}}, zs)))
  (y1, (y2, (g1, (g2, (ne, {{==}})))))

OUTT= "B.Moved{{B.Lift{{(NOW - Cl.full(t) : U32), IT, qs}}, S.work(b, S.set(U.partner_to(q), S.OnStove{{draw(o, y2)}}, S.set(U.partner_to(p), S.OnStove{{Pu.fill(o, y1)}}, zs)), done, todo, sold)}}"

def went(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +i: Nat, +o: En.Ore, +p: B.Partner, +q: B.Partner, +y1: S.Stove, +y2: S.Stove, +qs: +List<B.Partner>, +now: U32, +full: U32, +fits: S.Fits(t, S.kinds(zs), ps),
  +g1: {{S.get(zs, U.partner_to(p)) == Some{{S.OnStove{{y1}}}} : Maybe<&2, S.Spot>}}, +g2: {{S.get(zs, U.partner_to(q)) == Some{{S.OnStove{{y2}}}} : Maybe<&2, S.Spot>}}, +l: M.Yes(Nat.is_lt(Pu.ore(o, y1), 10n)), +ne: M.No(Nat.is_eq(U.partner_to(p), U.partner_to(q)))) ->
    {{U.gone(U.partner_to(q), IT, now, full, qs, P.handed(ps, tk, i, IT, WW, U.partner_to(p), U.partner_dir(p))) ==
      B.Moved{{B.Lift{{(now - full : U32), IT, qs}}, S.work(b, S.set(U.partner_to(q), S.OnStove{{draw(o, y2)}}, S.set(U.partner_to(p), S.OnStove{{Pu.fill(o, y1)}}, zs)), done, todo, sold)}} : B.Moved}}:
  %Equal.sym(B.Work, P.handed(ps, tk, i, IT, WW, U.partner_to(p), U.partner_dir(p)), S.work(b, S.set(U.partner_to(p), S.OnStove{{Pu.fill(o, y1)}}, zs), done, todo, sold),
      goes_in(t, ps, tk, b, zs, done, todo, sold, i, o, U.partner_to(p), U.partner_dir(p), y1, g1, S.fit_get(t, S.kinds(zs), ps, U.partner_to(p), S.AStove{{}}, fits, S.get_kind(zs, U.partner_to(p), S.OnStove{{y1}}, g1)), l)) :
    {{U.gone(U.partner_to(q), IT, now, full, qs, _) == B.Moved{{B.Lift{{(now - full : U32), IT, qs}}, S.work(b, S.set(U.partner_to(q), S.OnStove{{draw(o, y2)}}, S.set(U.partner_to(p), S.OnStove{{Pu.fill(o, y1)}}, zs)), done, todo, sold)}} : B.Moved}}
  goes_out(b, S.set(U.partner_to(p), S.OnStove{{Pu.fill(o, y1)}}, zs), done, todo, sold, U.partner_to(q), o, y2, now, full, qs,
    Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(U.partner_to(p), S.OnStove{{Pu.fill(o, y1)}}, zs), U.partner_to(q)), S.get(zs, U.partner_to(q)), Some{{S.OnStove{{y2}}}}, S.get_past(zs, U.partner_to(p), U.partner_to(q), S.OnStove{{Pu.fill(o, y1)}}, ne), g2))

def passes(CTX, +g: H.Good(EV), +k: {{S.c_k(x) == 1n : Nat}}, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, +lo: H.Low(EV, p), +hi: H.High(EV, q), op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)), +ld: Load(EV, p, q), +ap: M.Yes(L.among(U.partner_to(p), rope)), +aq: M.Yes(L.among(U.partner_to(q), rope)),
  +y1: S.Stove, +y2: S.Stove, +g1: {{S.get(zs, U.partner_to(p)) == Some{{S.OnStove{{y1}}}} : Maybe<&2, S.Spot>}}, +g2: {{S.get(zs, U.partner_to(q)) == Some{{S.OnStove{{y2}}}} : Maybe<&2, S.Spot>}}, +l: M.Yes(Nat.is_lt(Pu.ore(o, y1), 10n)),
  +ne: M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))), +qe: {{qs == U.after(S.c_ps(x), ps, CE, i, IT, Some{{U.partner_to(q)}}, Some{{U.partner_to(p)}}) : +List<B.Partner>}}, ag: Cl.Again(Cl.unit(t), Cl.full(t), (NOW - Cl.full(t) : U32))) ->
    ST(B.settle(i, U.gone(U.partner_to(q), IT, NOW, Cl.full(t), qs, P.handed(ps, tk, i, IT, WW, U.partner_to(p), U.partner_dir(p))))):
  (+j, (+jj, clock)) = ag
  +ne2 = {{flip_no(Nat.is_eq(U.partner_to(p), U.partner_to(q)), U.partner_to(q), U.partner_to(p), ne, {{==}}) : M.No(Nat.is_eq(U.partner_to(p), U.partner_to(q)))}}
  +ys = {{S.set(U.partner_to(q), S.OnStove{{draw(o, y2)}}, S.set(U.partner_to(p), S.OnStove{{Pu.fill(o, y1)}}, zs)) : +List<S.Spot>}}
  %Equal.sym(B.Moved, U.gone(U.partner_to(q), IT, NOW, Cl.full(t), qs, P.handed(ps, tk, i, IT, WW, U.partner_to(p), U.partner_dir(p))), B.Moved{{B.Lift{{(NOW - Cl.full(t) : U32), IT, qs}}, S.work(b, ys, done, todo, sold)}},
    went(t, ps, tk, b, zs, done, todo, sold, i, o, p, q, y1, y2, qs, NOW, Cl.full(t), H.g_fits(EV, g), g1, g2, l, ne2)) : ST(B.settle(i, _))
  (N.Pass{{{KQ}, {KP}, j}}, ((NOW - Cl.full(t) : U32), (IT, (qs, (ys, (claw_back(b, ys, done, todo, sold, i, x, (NOW - Cl.full(t) : U32), IT, qs, j, N.moved(S.c_us(x), {KQ}, {KP})),
    (says({ctx}, g, k, p, q, lo, hi, op, oq, ld, ap, aq, ne, j, jj), (shifts(o, zs, rope, U.partner_to(p), U.partner_to(q), j, y1, y2, ap, aq, g1, g2, ne2),
      ((%Equal.sym(+List<B.Partner>, qs, U.after(S.c_ps(x), ps, CE, i, IT, Some{{U.partner_to(q)}}, Some{{U.partner_to(p)}}), qe) : K.Crew(rope, ws, N.moved(S.c_us(x), {KQ}, {KP}), _)
        W.crew_moved(rope, ws, S.c_us(x), S.c_ps(x), ps, CE, i, IT, U.partner_to(q), U.partner_to(p), H.g_crew(EV, g))), clock)))))))))

# ---- The step ----

# Not from a smelter to itself.
def other(b: Bool, +e: H.Env, +p: B.Partner, +q: B.Partner, +sp: {{H.sees(e, p) == Lo.stat(H.h_of(e, U.partner_to(p)), p) : B.Stat}}, +sq: {{H.sees(e, q) == Lo.stat(H.h_of(e, U.partner_to(q)), q) : B.Stat}}, +l: M.Yes(Nat.is_lt(H.h_of(e, U.partner_to(p)), 10n)),
  +mo: P.Moving(p, q, H.e_ps(e), S.cells(H.e_b(e), H.e_zs(e)), H.e_me(e), En.item(H.e_o(e))), +qb: {{Nat.is_eq(U.partner_to(q), U.partner_to(p)) == b : Bool}}) -> M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))):
  match b:
    case False{{}}:
      qb
    case True{{}}:
      +n = {{H.h_of(e, U.partner_to(p)) : Nat}}
      +mo1 = {{(%sp : M.Yes(Bool.not(Nat.is_eq(U.load_at(H.sees(e, q)), U.load_at(_))) || Bool.not(B.takes_of(H.sees(e, q))))
        mo) : M.Yes(Bool.not(Nat.is_eq(U.load_at(H.sees(e, q)), Nat.mul(3n, n))) || Bool.not(B.takes_of(H.sees(e, q))))}}
      +mo2 = {{(%sq : M.Yes(Bool.not(Nat.is_eq(U.load_at(_), Nat.mul(3n, n))) || Bool.not(B.takes_of(_)))
        mo1) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, n))) || Bool.not(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n)))}}
      +mo3 = {{(%Equal.sym(Nat, U.partner_to(q), U.partner_to(p), A.eq_of_is_eq(U.partner_to(q), U.partner_to(p), qb)) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, H.h_of(e, _)))) || Bool.not(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n)))
        mo2) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, H.h_of(e, U.partner_to(q))))) || Bool.not(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n)))}}
      +l2 = {{(%Equal.sym(Nat, U.partner_to(q), U.partner_to(p), A.eq_of_is_eq(U.partner_to(q), U.partner_to(p), qb)) : M.Yes(Nat.is_lt(H.h_of(e, _), 10n))
        l) : M.Yes(Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n))}}
      Empty.absurd(M.No(Nat.is_eq(U.partner_to(q), U.partner_to(p))), both_not(Nat.is_eq(Nat.mul(3n, H.h_of(e, U.partner_to(q))), Nat.mul(3n, H.h_of(e, U.partner_to(q)))), Nat.is_lt(H.h_of(e, U.partner_to(q)), 10n), mo3, A.is_eq_refl(Nat.mul(3n, H.h_of(e, U.partner_to(q)))), l2))

def pull_in(CTX, +g: H.Good(EV), +k: {{S.c_k(x) == 1n : Nat}}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt(NOW, Cl.full(t))), +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)),
  +tp: M.Yes(B.takes_of(H.sees(EV, p))), +gq: M.Yes(B.gives_of(H.sees(EV, q))), +f1: {{B.first_taker(U.sorted(S.c_ps(x), ps, CE, i, IT)) == Some{{H.sees(EV, p)}} : Maybe<&2, B.Stat>}}, +f2: {{B.last_giver(U.sorted(S.c_ps(x), ps, CE, i, IT)) == Some{{H.sees(EV, q)}} : Maybe<&2, B.Stat>}},
  +y1: S.Stove, +y2: S.Stove, +g1: {{S.get(zs, U.partner_to(p)) == Some{{S.OnStove{{y1}}}} : Maybe<&2, S.Spot>}}, +g2: {{S.get(zs, U.partner_to(q)) == Some{{S.OnStove{{y2}}}} : Maybe<&2, S.Spot>}}, +ap: M.Yes(L.among(U.partner_to(p), rope)), +aq: M.Yes(L.among(U.partner_to(q), rope)), +sp: {{H.sees(EV, p) == Lo.stat(H.h_of(EV, U.partner_to(p)), p) : B.Stat}}, +sq: {{H.sees(EV, q) == Lo.stat(H.h_of(EV, U.partner_to(q)), q) : B.Stat}}, +h1: {{H.h_of(EV, U.partner_to(p)) == Pu.ore(o, y1) : Nat}},
  +ld: Load(EV, p, q), +lp: M.Yes(Nat.is_lt(H.h_of(EV, U.partner_to(p)), 10n)), how: ({{qs == U.after(S.c_ps(x), ps, CE, i, IT, None{{}}, None{{}}) : +List<B.Partner>}} & U.Kept(p, q, ps, i, IT, WW, NOW, Cl.full(t), qs, out)) |
    ({{qs == U.after(S.c_ps(x), ps, CE, i, IT, Some{{U.partner_to(q)}}, Some{{U.partner_to(p)}}) : +List<B.Partner>}} & (P.Moving(p, q, ps, CE, i, IT) & P.Went(p, q, ps, tk, i, IT, WW, NOW, Cl.full(t), qs, out)))) -> ST(B.settle(i, out)):
  match how:
    case Inl{{a}}:
      (+qe, kept) = a
      (+same, r) = kept
      (tq, oe) = r
      %Equal.sym(B.Moved, out, B.Moved{{B.Lift{{M.lower(NOW, Cl.full(t)), IT, qs}}, WW}}, oe) : ST(B.settle(i, _))
      evens({ctx}, g, k, run, p, q, qs, (f1, (ap, sp)), (f2, (aq, sq)), op, oq, ld,
        third(H.h_of(EV, U.partner_to(q)), H.h_of(EV, U.partner_to(p)), (%sp : M.Yes(Nat.is_eq(Nat.mul(3n, H.h_of(EV, U.partner_to(q))), U.load_at(_)))
          %sq : M.Yes(Nat.is_eq(U.load_at(_), U.load_at(H.sees(EV, p))))
          same)), qe)
    case Inr{{a}}:
      (+qe, r) = a
      (+mo, oe) = r
      %Equal.sym(B.Moved, out, U.gone(U.partner_to(q), IT, NOW, Cl.full(t), qs, P.handed(ps, tk, i, IT, WW, U.partner_to(p), U.partner_dir(p))), oe) : ST(B.settle(i, _))
      passes({ctx}, g, k, p, q, qs, (f1, (ap, sp)), (f2, (aq, sq)), op, oq, ld, ap, aq, y1, y2, g1, g2, (%h1 : M.Yes(Nat.is_lt(_, 10n))
          lp), other(Nat.is_eq(U.partner_to(q), U.partner_to(p)), EV, p, q, sp, sq, lp, mo, {{==}}), qe, Cl.again(Cl.unit(t), Cl.full(t), S.c_time(x), Cl.pace(t), tf, run))

def two_up(n: Nat) -> M.No(Nat.is_lt(2n+n, 2n)):
  match n:
    case 0n:
      {{==}}
    case 1n+m:
      {{==}}

def pulls(CTX, +g: H.Good(EV), +k: {{S.c_k(x) == 1n : Nat}}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt(NOW, Cl.full(t))), +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, op: U.Of(p, S.c_ps(x)), oq: U.Of(q, S.c_ps(x)),
  +tp: M.Yes(B.takes_of(H.sees(EV, p))), +gq: M.Yes(B.gives_of(H.sees(EV, q))), +f1: {{B.first_taker(U.sorted(S.c_ps(x), ps, CE, i, IT)) == Some{{H.sees(EV, p)}} : Maybe<&2, B.Stat>}}, +f2: {{B.last_giver(U.sorted(S.c_ps(x), ps, CE, i, IT)) == Some{{H.sees(EV, q)}} : Maybe<&2, B.Stat>}},
  hp: Host(EV, p), hq: Host(EV, q), how: ({{qs == U.after(S.c_ps(x), ps, CE, i, IT, None{{}}, None{{}}) : +List<B.Partner>}} & U.Kept(p, q, ps, i, IT, WW, NOW, Cl.full(t), qs, out)) |
    ({{qs == U.after(S.c_ps(x), ps, CE, i, IT, Some{{U.partner_to(q)}}, Some{{U.partner_to(p)}}) : +List<B.Partner>}} & (P.Moving(p, q, ps, CE, i, IT) & P.Went(p, q, ps, tk, i, IT, WW, NOW, Cl.full(t), qs, out)))) -> ST(B.settle(i, out)):
  (+y1, (+g1, (+ap, (+sp, h1)))) = hp
  (+y2, (+g2, (+aq, (+sq, h2)))) = hq
  +ld = {{loads(EV, p, q, sp, sq, tp, gq) : Load(EV, p, q)}}
  pull_in({ctx}, g, k, tf, run, out, p, q, qs, op, oq, tp, gq, f1, f2, y1, y2, g1, g2, ap, aq, sp, sq, h1, ld, M.fst(M.Yes(Nat.is_lt(H.h_of(EV, U.partner_to(p)), 10n)), M.Yes(Bool.not(Nat.is_eq(H.h_of(EV, U.partner_to(q)), 0n))), ld), how)

def pulled_go(CTX, +g: H.Good(EV), +k: {{S.c_k(x) == 1n : Nat}}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt(NOW, Cl.full(t))), +out: B.Moved, +p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, 
  +tp: M.Yes(B.takes_of(H.sees(EV, p))), +gq: M.Yes(B.gives_of(H.sees(EV, q))), +f1: {{B.first_taker(U.sorted(S.c_ps(x), ps, CE, i, IT)) == Some{{H.sees(EV, p)}} : Maybe<&2, B.Stat>}}, +f2: {{B.last_giver(U.sorted(S.c_ps(x), ps, CE, i, IT)) == Some{{H.sees(EV, q)}} : Maybe<&2, B.Stat>}},
  how: ({{qs == U.after(S.c_ps(x), ps, CE, i, IT, None{{}}, None{{}}) : +List<B.Partner>}} & U.Kept(p, q, ps, i, IT, WW, NOW, Cl.full(t), qs, out)) |
    ({{qs == U.after(S.c_ps(x), ps, CE, i, IT, Some{{U.partner_to(q)}}, Some{{U.partner_to(p)}}) : +List<B.Partner>}} & (P.Moving(p, q, ps, CE, i, IT) & P.Went(p, q, ps, tk, i, IT, WW, NOW, Cl.full(t), qs, out))), ops: U.Of(p, S.c_ps(x)) & U.Of(p, S.c_ps(x)), oqs: U.Of(q, S.c_ps(x)) & U.Of(q, S.c_ps(x))) -> ST(B.settle(i, out)):
  (a, c) = ops
  (d, e) = oqs
  pulls({ctx}, g, k, tf, run, out, p, q, qs, a, d, tp, gq, f1, f2, dull_take(EV, p, view(EV, g, p, c), tp), dull_give(EV, q, view(EV, g, q, e), gq), how)

def pulled(CTX, +g: H.Good(EV), +k: {{S.c_k(x) == 1n : Nat}}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt(NOW, Cl.full(t))), +out: B.Moved, h: P.Pulled(S.c_ps(x), ps, tk, i, IT, WW, NOW, Cl.full(t), out)) -> ST(B.settle(i, out)):
  (+p, h1) = h
  (+q, h2) = h1
  (+qs, h3) = h2
  (ofs, h4) = h3
  (op, oq) = ofs
  (tg, h5) = h4
  (+tp, gq) = tg
  (fo, how) = h5
  (+f1, f2) = fo
  pulled_go({ctx}, g, k, tf, run, out, p, q, qs, tp, gq, f1, f2, how, K.of_twice(p, S.c_ps(x), op), K.of_twice(q, S.c_ps(x), oq))

def acts(b1: Bool, CTX, +g: H.Good(EV), +k: {{S.c_k(x) == 1n : Nat}}, +tf: T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))), +run: M.No(U32.is_lt(NOW, Cl.full(t))), +can: {{R.mine(EV) == b1 : Bool}}) ->
    ST(B.settle(i, B.act(B.chosen(b1, IT, B.stats(S.c_ps(x), ps, CE, i, IT)), NOW, Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, WW))):
  match b1:
    case False{{}}:
      rests({ctx}, g, k, can, run)
    case True{{}}:
      pulled({ctx}, g, k, tf, run, B.sorted_move(IT, B.sort(B.bump(B.stats(S.c_ps(x), ps, CE, i, IT)), Nil{{}}), NOW, Cl.full(t), ps, tk, i, WW),
        P.pull_is(S.c_ps(x), ps, tk, i, IT, WW, NOW, Cl.full(t), S.valves_at(t, b, zs, ps, H.g_fits(EV, g)), can))

def full_go(CTX, +g: H.Good(EV), +run: M.No(U32.is_lt(NOW, Cl.full(t))), h: M.Both({{S.c_k(x) == 1n : Nat}}, T.Le(T.val(S.c_time(x)), T.val(Cl.full(t))))) ->
    ST(B.settle(i, B.act(B.chosen(R.mine(EV), IT, B.stats(S.c_ps(x), ps, CE, i, IT)), NOW, Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, WW))):
  (+k, tf) = h
  acts(R.mine(EV), {ctx}, g, k, tf, run, {{==}})

def runs(r: Bool, CTX, +g: H.Good(EV), +cl: Cl.Clock(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x)), +run: {{U32.is_lt(NOW, Cl.full(t)) == r : Bool}}) ->
    ST(B.settle(i, B.lifting(False{{}}, r, Some{{IT}}, S.c_time(x), NOW, Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, WW))):
  match r:
    case True{{}}:
      winds({ctx}, g, Cl.wound(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x), Cl.pace(t), cl, run))
    case False{{}}:
      full_go({ctx}, g, run, Cl.at_one(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x), Cl.pace(t), cl, run))

# ---- It has two neighbours ----

def few_go(+a: Nat, +c: Nat, +y: B.Partner, b1: Bool, +h: M.Yes(b1 || K.has(c, Nil{{}})), +qa: M.Yes(Nat.is_eq(U.partner_to(y), a) || K.has(a, Nil{{}})), +ne: M.No(Nat.is_eq(a, c)), +q: {{Nat.is_eq(U.partner_to(y), c) == b1 : Bool}}, b2: Bool, +q2: {{Nat.is_eq(U.partner_to(y), a) == b2 : Bool}}) -> Empty:
  match b1 b2:
    case False{{}} b2:
      A.false_true(h)
    case True{{}} False{{}}:
      A.false_true((%q2 : M.Yes(_ || K.has(a, Nil{{}}))
        qa))
    case True{{}} True{{}}:
      U.yes_no(Nat.is_eq(a, c), (%A.eq_of_is_eq(U.partner_to(y), c, q) : M.Yes(Nat.is_eq(a, _))
        %A.eq_of_is_eq(U.partner_to(y), a, q2) : M.Yes(Nat.is_eq(_, U.partner_to(y)))
        A.is_eq_refl(U.partner_to(y))), ne)

def not_no(b: Bool, +h: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{{}}:
      Empty.absurd(M.No(True{{}}), A.false_true(h))
    case False{{}}:
      {{==}}

def many(rope: +List<Nat>, qs: +List<B.Partner>, +p: M.Yes(H.pair(rope)), +h: M.Yes(K.all_has(rope, qs))) -> M.No(Nat.is_lt(List.length(&2, B.Partner, qs), 2n)):
  match rope qs:
    case Nil{{}} qs:
      Empty.absurd(M.No(Nat.is_lt(List.length(&2, B.Partner, qs), 2n)), A.false_true(p))
    case Con{{+a, Nil{{}}}} qs:
      Empty.absurd(M.No(Nat.is_lt(List.length(&2, B.Partner, qs), 2n)), A.false_true(p))
    case Con{{+a, Con{{+c, +r}}}} Nil{{}}:
      Empty.absurd(M.No(Nat.is_lt(0n, 2n)), A.false_true(h))
    case Con{{+a, Con{{+c, +r}}}} Con{{+y, Nil{{}}}}:
      Empty.absurd(M.No(Nat.is_lt(1n, 2n)), few_go(a, c, y, Nat.is_eq(U.partner_to(y), c), L.and_l(K.has(c, Con{{y, Nil{{}}}}), K.all_has(r, Con{{y, Nil{{}}}}), L.and_r(K.has(a, Con{{y, Nil{{}}}}), K.all_has(Con{{c, r}}, Con{{y, Nil{{}}}}), h)),
        L.and_l(K.has(a, Con{{y, Nil{{}}}}), K.all_has(Con{{c, r}}, Con{{y, Nil{{}}}}), h), not_no(Nat.is_eq(a, c), p), {{==}}, Nat.is_eq(U.partner_to(y), a), {{==}}))
    case Con{{+a, Con{{+c, +r}}}} Con{{+y, Con{{+z, +q}}}}:
      two_up(List.length(&2, B.Partner, q))

def update_is(t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +i: Nat, +j: M.Item, x: S.Claw, +w: B.Work) ->
    {{B.update(Some{{B.lifter_part(t, Some{{j}})}}, S.cell(b, S.OnClaw{{x}}), ps, tk, i, w) == B.lifting(Nat.is_lt(List.length(&2, B.Partner, S.c_ps(x)), 2n), U32.is_lt((S.c_time(x) + Cl.unit(t) : U32), Cl.full(t)), Some{{j}}, S.c_time(x), (S.c_time(x) + Cl.unit(t) : U32), Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, w) : B.Moved}}:
  match t x:
    case M.Float{{}} S.Claw{{item, +time, +last, +qs, k, us, seen}}:
      {{==}}
    case M.Nominal{{}} S.Claw{{item, +time, +last, +qs, k, us, seen}}:
      {{==}}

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
  for +g: {{S.get(zs, i) == Some{{S.OnClaw{{x}}}} : Maybe<&2, S.Spot>}}
  for +q: {{List.get(&2, B.Part, ps, i) == Some{{p}} : Maybe<&2, B.Part>}}
  for +ft: S.Fit(t, S.AClaw{{IT}}, p)
  for +good: H.Good(EV)
  for +cl: Cl.Clock(Cl.unit(t), Cl.full(t), S.c_time(x), S.c_k(x))
  ST(Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)))

def arm_goes(t, ps, tk, b, zs, done, todo, sold, i, x, o, rope, ws, p, g, q, ft, good, cl):
  %Equal.sym(B.Work, Or.next(ps, tk, S.work(b, zs, done, i <> todo, sold)), B.settle(i, B.update(Some{{p}}, S.cell(b, S.OnClaw{{x}}), ps, tk, i, WW)), Fl.next_is(ps, tk, b, zs, done, i, todo, sold, S.OnClaw{{x}}, p, g, q)) : ST(_)
  %Equal.sym(B.Part, p, B.lifter_part(t, Some{{IT}}), ft) : ST(B.settle(i, B.update(Some{{_}}, S.cell(b, S.OnClaw{{x}}), ps, tk, i, WW)))
  %Equal.sym(B.Moved, B.update(Some{{B.lifter_part(t, Some{{IT}})}}, S.cell(b, S.OnClaw{{x}}), ps, tk, i, WW), B.lifting(Nat.is_lt(List.length(&2, B.Partner, S.c_ps(x)), 2n), U32.is_lt(NOW, Cl.full(t)), Some{{IT}}, S.c_time(x), NOW, Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, WW), update_is(t, ps, tk, b, i, IT, x, WW)) : ST(B.settle(i, _))
  %Equal.sym(Bool, Nat.is_lt(List.length(&2, B.Partner, S.c_ps(x)), 2n), False{{}}, many(rope, S.c_ps(x), H.g_pair(EV, good), H.g_has(EV, good))) : ST(B.settle(i, B.lifting(_, U32.is_lt(NOW, Cl.full(t)), Some{{IT}}, S.c_time(x), NOW, Cl.full(t), S.c_last(x), S.c_ps(x), ps, tk, i, WW)))
  runs(U32.is_lt(NOW, Cl.full(t)), {ctx}, good, cl, {{==}})
'''
o2="\n".join(l for l in o2.split("\n") if not l.startswith("OUTT"))
o2=o2.replace("# Not from a smelter to itself.",'''def both_not(a: Bool, b: Bool, +h: M.Yes(Bool.not(a) || Bool.not(b)), +ea: M.Yes(a), +eb: M.Yes(b)) -> Empty:
  match a b:
    case True{} True{}:
      A.false_true(h)
    case True{} False{}:
      A.false_true(eb)
    case False{} b:
      A.false_true(ea)

# Not from a smelter to itself.''')
o+=sub(o2)
