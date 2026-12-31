LK=lambda j="j":f"N.tank(Nu.n_links(zs), {j})"
EN_=lambda j="j":f"N.tank(Nu.n_ends(zs), {j})"
o+=f'''# ---- The phase conveyor outside ----

def go_is(b: N.Beat, +h: M.Yes(N.is_go(b))) -> {{b == N.Go{{}} : N.Beat}}:
  match b:
    case N.Go{{}}:
      {{==}}
    case N.Cold{{}}:
      Empty.absurd({{N.Cold{{}} == N.Go{{}} : N.Beat}}, A.false_true(h))
    case N.Rest{{}}:
      Empty.absurd({{N.Rest{{}} == N.Go{{}} : N.Beat}}, A.false_true(h))

def end_full(+zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +k: Nat, +j: Nat, +rk: {RK('ends','k','j')}, h: M.Both(Sh.EndFull(zs, k), Unit)) -> T.Le(10n, N.t_n({EN_()})):
  ((+y, (+g, f)), u) = h
  %Equal.sym(Nat, N.t_n({EN_()}), S.k_n(y), count_is({EN_()}, y, end_is(zs, ks, ek, k, j, rk, y, g))) : T.Le(10n, _)
  f

def why_rests(+b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +k: Nat, +j: Nat, +rk: {RK('ends','k','j')}, +n: Nat, h: Either<&2, &2, M.No(N.is_go(b)), Either<&2, &2, {{n == 0n : Nat}}, Lk.EndsFull(zs, [k])>>) -> N.Sends(False{{}}, b, n, N.t_n({EN_()})):
  match h:
    case Inl{{h}}:
      Inl{{h}}
    case Inr{{Inl{{h}}}}:
      Inr{{Inl{{h}}}}
    case Inr{{Inr{{h}}}}:
      Inr{{Inr{{end_full(zs, ks, ek, k, j, rk, h)}}}}

def read_rest(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +i: Nat, +j: Nat, +rk: {RK('links','i','j')}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {G('i','S.OnLink{x}')}, +sn: {{S.k_seen(x) == False{{}} : Bool}}, +k: Nat, +re: {RK('ends','k','j')}, +u: M.Item,
  +h: Either<&2, &2, M.No(N.is_go(b)), Either<&2, &2, {{S.k_n(x) == 0n : Nat}}, Lk.EndsFull(zs, [k])>>) -> Reads(w, b, zs, S.set(i, {VK%'S.k_n(x)'}, zs), 0n):
  +et = {{link_is(zs, ks, ek, i, j, rk, x, g) : {{{LK()} == Nu.tank_of(x) : N.Tank}}}}
  (N.Send{{j, False{{}}}}, ((lj, (unseen(True{{}}, {LK()}, x, et, sn), (%Equal.sym(Nat, N.t_n({LK()}), S.k_n(x), count_is({LK()}, x, et)) : N.Sends(False{{}}, b, _, N.t_n({EN_()}))
        why_rests(b, zs, ks, ek, k, j, re, S.k_n(x), h)))),
    ((%Equal.sym(Nat, N.t_n({LK()}), S.k_n(x), count_is({LK()}, x, et)) : {{Nu.nums(S.set(i, {VK%'S.k_n(x)'}, zs)) == N.set_link(j, N.Tank{{_, True{{}}}}, Nu.nums(zs)) : N.Nums}}
      %vat_tank(x, S.k_n(x), u, S.k_turn(x)) : {{Nu.nums(S.set(i, {VK%'S.k_n(x)'}, zs)) == N.set_link(j, _, Nu.nums(zs)) : N.Nums}}
      put_link(zs, ks, ek, i, j, rk, x, Fl.vat(x, S.k_n(x), u, S.k_turn(x)), g)), {{==}})))

def deep_tank(y: S.Vat) -> {{Nu.tank_of(Lk.deep(y)) == N.Tank{{1n+N.t_n(Nu.tank_of(y)), N.t_v(Nu.tank_of(y))}} : N.Tank}}:
  match y:
    case S.Vat{{ore, n, take, turn, seen}}:
      {{==}}

def deep_kind(y: S.Vat) -> {{S.kind(S.OnEnd{{y}}) == S.kind(S.OnEnd{{Lk.deep(y)}}) : S.Role}}:
  match y:
    case S.Vat{{ore, n, take, turn, seen}}:
      {{==}}

def not_link(+y: S.Vat, +x: S.Vat, +e: {{S.OnEnd{{y}} == S.OnLink{{x}} : S.Spot}}) -> Empty:
  A.true_false(Equal.cong(S.Spot, Bool, z => Nu.ends(S.kind(z)), S.OnEnd{{y}}, S.OnLink{{x}}, e))

def read_send(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +i: Nat, +j: Nat, +rk: {RK('links','i','j')}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {G('i','S.OnLink{x}')}, +sn: {{S.k_seen(x) == False{{}} : Bool}}, +k: Nat, +re: {RK('ends','k','j')}, +u: M.Item,
  +go: M.Yes(N.is_go(b)), +m: Nat, +y: S.Vat, +ys: +List<S.Spot>, +en: {{S.k_n(x) == 1n+m : Nat}}, +gy: {G('k','S.OnEnd{y}')}, +low: T.Le(1n+S.k_n(y), 10n), +fl: S.Flat(zs, ys)) -> Reads(w, b, zs, S.set(i, {VK%'m'}, S.set(k, S.OnEnd{{Lk.deep(y)}}, ys)), 0n):
  +et = {{link_is(zs, ks, ek, i, j, rk, x, g) : {{{LK()} == Nu.tank_of(x) : N.Tank}}}}
  +ey = {{end_is(zs, ks, ek, k, j, re, y, gy) : {{{EN_()} == Nu.tank_of(y) : N.Tank}}}}
  +en2 = {{Equal.trans(Nat, N.t_n({LK()}), S.k_n(x), 1n+m, count_is({LK()}, x, et), en) : {{N.t_n({LK()}) == 1n+m : Nat}}}}
  (N.Send{{j, True{{}}}}, ((lj, (unseen(True{{}}, {LK()}, x, et, sn), (go_is(b, go), ((%Equal.sym(Nat, N.t_n({LK()}), 1n+m, en2) : T.Le(1n, _)
          A.zero_le(m)), (%Equal.sym(Nat, N.t_n({EN_()}), S.k_n(y), count_is({EN_()}, y, ey)) : T.Le(1n+_, 10n)
            low))))),
    ((%Equal.sym(N.Tank, {EN_()}, Nu.tank_of(y), ey) : {{Nu.nums(S.set(i, {VK%'m'}, S.set(k, S.OnEnd{{Lk.deep(y)}}, ys))) == N.set_end(j, N.Tank{{1n+N.t_n(_), N.t_v(_)}}, N.set_link(j, N.Tank{{Nat.sub(N.t_n({LK()}), 1n), True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %deep_tank(y) : {{Nu.nums(S.set(i, {VK%'m'}, S.set(k, S.OnEnd{{Lk.deep(y)}}, ys))) == N.set_end(j, _, N.set_link(j, N.Tank{{Nat.sub(N.t_n({LK()}), 1n), True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %Equal.sym(Nat, N.t_n({LK()}), 1n+m, en2) : {{Nu.nums(S.set(i, {VK%'m'}, S.set(k, S.OnEnd{{Lk.deep(y)}}, ys))) == N.set_end(j, Nu.tank_of(Lk.deep(y)), N.set_link(j, N.Tank{{Nat.sub(_, 1n), True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_none(m)) : {{Nu.nums(S.set(i, {VK%'m'}, S.set(k, S.OnEnd{{Lk.deep(y)}}, ys))) == N.set_end(j, Nu.tank_of(Lk.deep(y)), N.set_link(j, N.Tank{{_, True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %vat_tank(x, m, u, S.k_turn(x)) : {{Nu.nums(S.set(i, {VK%'m'}, S.set(k, S.OnEnd{{Lk.deep(y)}}, ys))) == N.set_end(j, Nu.tank_of(Lk.deep(y)), N.set_link(j, _, Nu.nums(zs))) : N.Nums}}
      Equal.trans(N.Nums, Nu.nums(S.set(i, {VK%'m'}, S.set(k, S.OnEnd{{Lk.deep(y)}}, ys))), N.set_link(j, Nu.tank_of(Fl.vat(x, m, u, S.k_turn(x))), Nu.nums(S.set(k, S.OnEnd{{Lk.deep(y)}}, ys))), N.set_link(j, Nu.tank_of(Fl.vat(x, m, u, S.k_turn(x))), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(zs))),
        put_link(S.set(k, S.OnEnd{{Lk.deep(y)}}, ys), ks, kinds_fill(zs, ys, ks, ek, fl, k, S.OnEnd{{Lk.deep(y)}}, S.OnEnd{{y}}, gy, {{==}}, deep_kind(y)), i, j, rk, x, Fl.vat(x, m, u, S.k_turn(x)),
          end_past(zs, ys, fl, i, k, S.OnEnd{{Lk.deep(y)}}, S.OnLink{{x}}, g, {{==}}, spot_apart(Nat.is_eq(k, i), zs, k, i, S.OnEnd{{y}}, S.OnLink{{x}}, gy, g, e => not_link(y, x, e), {{==}}))),
        Equal.cong(N.Nums, N.Nums, z => N.set_link(j, Nu.tank_of(Fl.vat(x, m, u, S.k_turn(x))), z), Nu.nums(S.set(k, S.OnEnd{{Lk.deep(y)}}, ys)), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(zs)),
          Equal.trans(N.Nums, Nu.nums(S.set(k, S.OnEnd{{Lk.deep(y)}}, ys)), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(ys)), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(zs)), put_end(ys, ks, Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), S.flat_kinds(zs, ys, fl)), ek), k, j, re, y, Lk.deep(y), S.flat_get(zs, ys, k, S.OnEnd{{y}}, fl, gy, {{==}})),
            Equal.cong(N.Nums, N.Nums, z => N.set_end(j, Nu.tank_of(Lk.deep(y)), z), Nu.nums(ys), Nu.nums(zs), Equal.sym(N.Nums, Nu.nums(zs), Nu.nums(ys), Nu.nums_flat(zs, ys, fl))))))), {{==}})))

'''
if os.path.exists('/tmp/claude-0/s/432977924524/scratchpad/read4.py'): exec(open('/tmp/claude-0/s/432977924524/scratchpad/read4.py').read())
