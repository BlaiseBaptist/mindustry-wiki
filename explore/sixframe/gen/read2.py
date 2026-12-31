TP="N.rope(N.w_taps(w), j)"
OA="N.rope(N.w_arms(w), a)"
VT="S.OnEnd{Fl.vat(x, %s, S.k_take(x), u)}"
VK="S.OnLink{Fl.vat(x, %s, u, S.k_turn(x))}"
EK="+ek: {S.kinds(zs) == ks : +List<S.Role>}"
o+=f'''# ---- Ten at most ----

def Ten(s: S.Spot) -> Data:
  match s:
    case S.OnStove{{+x}}:
      M.Both(T.Le(S.v_coal(x), 10n), T.Le(S.v_sand(x), 10n))
    case S.OnEnd{{+x}}:
      T.Le(S.k_n(x), 10n)
    case S.OnLink{{+x}}:
      T.Le(S.k_n(x), 10n)
    case o:
      Unit

def Tens(zs: +List<S.Spot>) -> Data:
  match zs:
    case Nil{{}}:
      Unit
    case Con{{s, r}}:
      M.Both(Ten(s), Tens(r))

def tens_at(zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: Tens(zs), +g: {G('i','s')}) -> Ten(s):
  match zs i:
    case Nil{{}} 0n:
      Empty.absurd(Ten(s), S.none_some(~S.Spot, s, g))
    case Nil{{}} 1n+j:
      Empty.absurd(Ten(s), S.none_some(~S.Spot, s, g))
    case Con{{+z, +r}} 0n:
      %S.spot_eq(z, s, g) : Ten(_)
      M.fst(Ten(z), Tens(r), h)
    case Con{{+z, +r}} 1n+j:
      tens_at(r, j, s, M.snd(Ten(z), Tens(r), h), g)

def tens_set(zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: Tens(zs), +a: Ten(s)) -> Tens(S.set(i, s, zs)):
  match zs i:
    case Nil{{}} 0n:
      Unit{{}}
    case Nil{{}} 1n+j:
      Unit{{}}
    case Con{{+z, +r}} 0n:
      (a, M.snd(Ten(z), Tens(r), h))
    case Con{{+z, +r}} 1n+j:
      (M.fst(Ten(z), Tens(r), h), tens_set(r, j, s, M.snd(Ten(z), Tens(r), h), a))

def ore_ten(o: En.Ore, +y: S.Stove, +h: M.Both(T.Le(S.v_coal(y), 10n), T.Le(S.v_sand(y), 10n))) -> T.Le(Pu.ore(o, y), 10n):
  match o:
    case En.Coal{{}}:
      M.fst(T.Le(S.v_coal(y), 10n), T.Le(S.v_sand(y), 10n), h)
    case En.Sand{{}}:
      M.snd(T.Le(S.v_coal(y), 10n), T.Le(S.v_sand(y), 10n), h)

# ---- An end ----

def full_ten(+o: En.Ore, +zs: +List<S.Spot>, +k: Nat, +tens: Tens(zs), h: Sh.Full(o, zs, k)) -> {{H.held(o, zs, k) == 10n : Nat}}:
  (+y, (+g, f)) = h
  Equal.trans(Nat, H.held(o, zs, k), Pu.ore(o, y), 10n, H.held_is(o, zs, k, y, g), A.le_antisym(Pu.ore(o, y), 10n, ore_ten(o, y, tens_at(zs, k, S.OnStove{{y}}, tens, g)), f))

def fulls_are(+o: En.Ore, +zs: +List<S.Spot>, +tens: Tens(zs), rope: +List<Nat>, h: Sh.Fulls(o, zs, rope)) -> N.Fulls(H.helds(o, zs, rope)):
  match rope:
    case Nil{{}}:
      Unit{{}}
    case Con{{+k, +r}}:
      (a, b) = h
      (full_ten(o, zs, k, tens, a), fulls_are(o, zs, tens, r, b))

def tank_n(x: S.Vat) -> {{N.t_n(Nu.tank_of(x)) == S.k_n(x) : Nat}}:
  match x:
    case S.Vat{{ore, n, take, turn, seen}}:
      {{==}}

def tank_seen(x: S.Vat) -> {{N.t_v(Nu.tank_of(x)) == S.k_seen(x) : Bool}}:
  match x:
    case S.Vat{{ore, n, take, turn, seen}}:
      {{==}}

def vat_tank(x: S.Vat, +n: Nat, +take: M.Item, +turn: Nat) -> {{Nu.tank_of(Fl.vat(x, n, take, turn)) == N.Tank{{n, True{{}}}} : N.Tank}}:
  match x:
    case S.Vat{{ore, n0, tk, tn, seen}}:
      {{==}}

def unseen(+v: Bool, +t: N.Tank, +x: S.Vat, +e: {{t == Nu.tank_of(x) : N.Tank}}, +sn: {{S.k_seen(x) == False{{}} : Bool}}) -> M.No(N.t_v(t)):
  %Equal.sym(N.Tank, t, Nu.tank_of(x), e) : M.No(N.t_v(_))
  %Equal.sym(Bool, N.t_v(Nu.tank_of(x)), S.k_seen(x), tank_seen(x)) : M.No(_)
  sn

def count_is(+t: N.Tank, +x: S.Vat, +e: {{t == Nu.tank_of(x) : N.Tank}}) -> {{N.t_n(t) == S.k_n(x) : Nat}}:
  Equal.trans(Nat, N.t_n(t), N.t_n(Nu.tank_of(x)), S.k_n(x), Equal.cong(N.Tank, Nat, u => N.t_n(u), t, Nu.tank_of(x), e), tank_n(x))

def loads_of(+zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +o: En.Ore, +rope: +List<Nat>, +p: N.Rope, +ep: {{p == N.Rope{{o, rope}} : N.Rope}}, +fe: M.Yes(fed(ks, rope))) -> {{N.loads(N.r_o(p), N.r_to(p), Nu.n_stoves(zs)) == H.helds(o, zs, rope) : +List<Nat>}}:
  %Equal.sym(N.Rope, p, N.Rope{{o, rope}}, ep) : {{N.loads(N.r_o(_), N.r_to(_), Nu.n_stoves(zs)) == H.helds(o, zs, rope) : +List<Nat>}}
  loads_are(o, zs, ks, ek, rope, fe)

def why_keeps(+n: Nat, +o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +tens: Tens(zs), h: Either<&2, &2, {{n == 0n : Nat}}, Sh.Fulls(o, zs, rope)>) -> St.OneOf({{n == 0n : Nat}}, N.Fulls(H.helds(o, zs, rope))):
  match h:
    case Inl{{h}}:
      Inl{{h}}
    case Inr{{h}}:
      Inr{{fulls_are(o, zs, tens, rope, h)}}

def read_keep(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +i: Nat, +j: Nat, +rk: {RK('ends','i','j')}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {G('i','S.OnEnd{x}')}, +sn: {{S.k_seen(x) == False{{}} : Bool}}, +o: En.Ore, +rope: +List<Nat>, +ep: {{{TP} == N.Rope{{o, rope}} : N.Rope}}, +fe: M.Yes(fed(ks, rope)), +tens: Tens(zs), +u: Nat,
  +h: Either<&2, &2, {{S.k_n(x) == 0n : Nat}}, Sh.Fulls(o, zs, rope)>) -> Reads(w, b, zs, S.set(i, {VT%'S.k_n(x)'}, zs), 0n):
  +t = {{N.tank(Nu.n_ends(zs), j) : N.Tank}}
  +et = {{end_is(zs, ks, ek, i, j, rk, x, g) : {{N.tank(Nu.n_ends(zs), j) == Nu.tank_of(x) : N.Tank}}}}
  (N.Give{{j, None{{}}}}, ((lj, (unseen(True{{}}, N.tank(Nu.n_ends(zs), j), x, et, sn),
      (%Equal.sym(+List<Nat>, N.loads(N.r_o({TP}), N.r_to({TP}), Nu.n_stoves(zs)), H.helds(o, zs, rope), loads_of(zs, ks, ek, o, rope, {TP}, ep, fe)) : N.Gives(None{{}}, N.t_n(N.tank(Nu.n_ends(zs), j)), _)
        %Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(x), count_is(N.tank(Nu.n_ends(zs), j), x, et)) : N.Gives(None{{}}, _, H.helds(o, zs, rope))
        why_keeps(S.k_n(x), o, zs, rope, tens, h)))),
    ((%Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(x), count_is(N.tank(Nu.n_ends(zs), j), x, et)) : {{Nu.nums(S.set(i, {VT%'S.k_n(x)'}, zs)) == N.set_end(j, N.Tank{{_, True{{}}}}, Nu.nums(zs)) : N.Nums}}
      %vat_tank(x, S.k_n(x), S.k_take(x), u) : {{Nu.nums(S.set(i, {VT%'S.k_n(x)'}, zs)) == N.set_end(j, _, Nu.nums(zs)) : N.Nums}}
      put_end(zs, ks, ek, i, j, rk, x, Fl.vat(x, S.k_n(x), S.k_take(x), u), g)), {{==}})))

def fill_dish(o: En.Ore, y: S.Stove) -> {{Nu.dish_of(Pu.fill(o, y)) == N.fuller(o, Nu.dish_of(y)) : N.Dish}}:
  match o y:
    case En.Coal{{}} S.Stove{{coal, sand, made, prog, turn, left, seen, did, from}}:
      {{==}}
    case En.Sand{{}} S.Stove{{coal, sand, made, prog, turn, left, seen, did, from}}:
      {{==}}

# A smelter gets one, in zs or in a state that differs in flips.
def nums_fill(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +fl: S.Flat(zs, ys), +o: En.Ore, +k: Nat, +rk: {RK('stoves','k','k')}, +y: S.Stove, +g: {G('k','S.OnStove{y}')}) ->
    {{Nu.nums(S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys)) == N.fill_at(o, k, Nu.nums(zs)) : N.Nums}}:
  %Equal.sym(N.Dish, N.dish(Nu.n_stoves(zs), k), Nu.dish_of(y), dish_is(zs, ks, ek, k, y, rk, g)) : {{Nu.nums(S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys)) == N.set_dish(k, N.fuller(o, _), Nu.nums(zs)) : N.Nums}}
  %fill_dish(o, y) : {{Nu.nums(S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys)) == N.set_dish(k, _, Nu.nums(zs)) : N.Nums}}
  %Equal.sym(N.Nums, Nu.nums(zs), Nu.nums(ys), Nu.nums_flat(zs, ys, fl)) : {{Nu.nums(S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys)) == N.set_dish(k, Nu.dish_of(Pu.fill(o, y)), _) : N.Nums}}
  put_dish(ys, ks, Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), S.flat_kinds(zs, ys, fl)), ek), k, k, rk, y, Pu.fill(o, y), S.flat_get(zs, ys, k, S.OnStove{{y}}, fl, g, {{==}}))

def kinds_fill(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +fl: S.Flat(zs, ys), +k: Nat, +s: S.Spot, +y: S.Spot, +g: {G('k','y')}, +ng: {{S.is_gate(y) == False{{}} : Bool}}, +same: {{S.kind(y) == S.kind(s) : S.Role}}) -> {{S.kinds(S.set(k, s, ys)) == ks : +List<S.Role>}}:
  Equal.trans(+List<S.Role>, S.kinds(S.set(k, s, ys)), S.kinds(ys), ks, S.kind_set(ys, k, s, y, S.flat_get(zs, ys, k, y, fl, g, ng), same), Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), S.flat_kinds(zs, ys, fl)), ek))

def end_past(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +fl: S.Flat(zs, ys), +i: Nat, +k: Nat, +s: S.Spot, +x: S.Spot, +g: {G('i','x')}, +ng: {{S.is_gate(x) == False{{}} : Bool}}, +ne: M.No(Nat.is_eq(k, i))) -> {G('i','x','S.set(k, s, ys)')}:
  Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(k, s, ys), i), S.get(ys, i), Some{{x}}, S.get_past(ys, k, i, s, ne), S.flat_get(zs, ys, i, x, fl, g, ng))

def spot_apart(b: Bool, +zs: +List<S.Spot>, +k: Nat, +i: Nat, +y: S.Spot, +x: S.Spot, +g: {G('k','y')}, +h: {G('i','x')}, no: @+e:{{y == x : S.Spot}} -> Empty, +e: {{Nat.is_eq(k, i) == b : Bool}}) -> M.No(Nat.is_eq(k, i)):
  match b:
    case False{{}}:
      e
    case True{{}}:
      Empty.absurd(M.No(Nat.is_eq(k, i)), no(S.spot_eq(y, x, Equal.trans(Maybe<&2, S.Spot>, Some{{y}}, S.get(zs, k), Some{{x}}, Equal.sym(Maybe<&2, S.Spot>, S.get(zs, k), Some{{y}}, g), (%Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, e)) : {G('_','x')}
        h)))))

def not_end(+y: S.Stove, +x: S.Vat, +e: {{S.OnStove{{y}} == S.OnEnd{{x}} : S.Spot}}) -> Empty:
  A.true_false(Equal.cong(S.Spot, Bool, z => Nu.stoves(S.kind(z)), S.OnStove{{y}}, S.OnEnd{{x}}, e))

def give_num(+zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +o: En.Ore, +rope: +List<Nat>, +t: Nat, +k: Nat, +y: S.Stove, +g: {G('k','S.OnStove{y}')}, +rk: {RK('stoves','k','k')}, +lt: T.Le(1n+t, M.len(rope)), +et: {{N.num(rope, t) == k : Nat}}) -> {{N.num(N.loads(o, rope, Nu.n_stoves(zs)), t) == Pu.ore(o, y) : Nat}}:
  Equal.trans(Nat, N.num(N.loads(o, rope, Nu.n_stoves(zs)), t), N.ore(o, N.dish(Nu.n_stoves(zs), N.num(rope, t))), Pu.ore(o, y), num_loads(o, rope, t, Nu.n_stoves(zs), lt),
    (%Equal.sym(Nat, N.num(rope, t), k, et) : {{N.ore(o, N.dish(Nu.n_stoves(zs), _)) == Pu.ore(o, y) : Nat}}
      Equal.trans(Nat, N.ore(o, N.dish(Nu.n_stoves(zs), k)), N.ore(o, Nu.dish_of(y)), Pu.ore(o, y), Equal.cong(N.Dish, Nat, u => N.ore(o, u), N.dish(Nu.n_stoves(zs), k), Nu.dish_of(y), dish_is(zs, ks, ek, k, y, rk, g)), ore_dish(o, y))))

def give_on(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +i: Nat, +j: Nat, +rk: {RK('ends','i','j')}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {G('i','S.OnEnd{x}')}, +sn: {{S.k_seen(x) == False{{}} : Bool}}, +o: En.Ore, +rope: +List<Nat>, +ep: {{{TP} == N.Rope{{o, rope}} : N.Rope}}, +u: Nat,
  +m: Nat, +k: Nat, +y: S.Stove, +ys: +List<S.Spot>, +en: {{S.k_n(x) == 1n+m : Nat}}, +gy: {G('k','S.OnStove{y}')}, +low: T.Le(1n+Pu.ore(o, y), 10n), +fl: S.Flat(zs, ys), +t: Nat, +lt: T.Le(1n+t, M.len(rope)), +et: {{N.num(rope, t) == k : Nat}}, +rs: {RK('stoves','k','k')}) -> Reads(w, b, zs, S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys)), 0n):
  +tk = {{end_is(zs, ks, ek, i, j, rk, x, g) : {{N.tank(Nu.n_ends(zs), j) == Nu.tank_of(x) : N.Tank}}}}
  +en2 = {{Equal.trans(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(x), 1n+m, count_is(N.tank(Nu.n_ends(zs), j), x, tk), en) : {{N.t_n(N.tank(Nu.n_ends(zs), j)) == 1n+m : Nat}}}}
  (N.Give{{j, Some{{t}}}}, ((lj, (unseen(True{{}}, N.tank(Nu.n_ends(zs), j), x, tk, sn),
      (%Equal.sym(N.Rope, {TP}, N.Rope{{o, rope}}, ep) : N.Gives(Some{{t}}, N.t_n(N.tank(Nu.n_ends(zs), j)), N.loads(N.r_o(_), N.r_to(_), Nu.n_stoves(zs)))
        ((%Equal.sym(Nat, M.len(N.loads(o, rope, Nu.n_stoves(zs))), M.len(rope), len_loads(o, rope, Nu.n_stoves(zs))) : T.Le(1n+t, _)
          lt), ((%Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), 1n+m, en2) : T.Le(1n, _)
            A.zero_le(m)), (%Equal.sym(Nat, N.num(N.loads(o, rope, Nu.n_stoves(zs)), t), Pu.ore(o, y), give_num(zs, ks, ek, o, rope, t, k, y, gy, rs, lt, et)) : T.Le(1n+_, 10n)
              low)))))),
    ((%Equal.sym(N.Rope, {TP}, N.Rope{{o, rope}}, ep) : {{Nu.nums(S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys))) == N.fill_at(N.r_o(_), N.num(N.r_to(_), t), N.set_end(j, N.Tank{{Nat.sub(N.t_n(N.tank(Nu.n_ends(zs), j)), 1n), True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %Equal.sym(Nat, N.num(rope, t), k, et) : {{Nu.nums(S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys))) == N.fill_at(o, _, N.set_end(j, N.Tank{{Nat.sub(N.t_n(N.tank(Nu.n_ends(zs), j)), 1n), True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), 1n+m, en2) : {{Nu.nums(S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys))) == N.fill_at(o, k, N.set_end(j, N.Tank{{Nat.sub(_, 1n), True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_none(m)) : {{Nu.nums(S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys))) == N.fill_at(o, k, N.set_end(j, N.Tank{{_, True{{}}}}, Nu.nums(zs))) : N.Nums}}
      %vat_tank(x, m, S.k_take(x), u) : {{Nu.nums(S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys))) == N.fill_at(o, k, N.set_end(j, _, Nu.nums(zs))) : N.Nums}}
      Equal.trans(N.Nums, Nu.nums(S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys))), N.set_end(j, Nu.tank_of(Fl.vat(x, m, S.k_take(x), u)), Nu.nums(S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys))), N.set_end(j, Nu.tank_of(Fl.vat(x, m, S.k_take(x), u)), N.fill_at(o, k, Nu.nums(zs))),
        put_end(S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys), ks, kinds_fill(zs, ys, ks, ek, fl, k, S.OnStove{{Pu.fill(o, y)}}, S.OnStove{{y}}, gy, {{==}}, {{==}}), i, j, rk, x, Fl.vat(x, m, S.k_take(x), u),
          end_past(zs, ys, fl, i, k, S.OnStove{{Pu.fill(o, y)}}, S.OnEnd{{x}}, g, {{==}}, spot_apart(Nat.is_eq(k, i), zs, k, i, S.OnStove{{y}}, S.OnEnd{{x}}, gy, g, e => not_end(y, x, e), {{==}}))),
        Equal.cong(N.Nums, N.Nums, z => N.set_end(j, Nu.tank_of(Fl.vat(x, m, S.k_take(x), u)), z), Nu.nums(S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys)), N.fill_at(o, k, Nu.nums(zs)), nums_fill(zs, ys, ks, ek, fl, o, k, rs, y, gy)))), {{==}})))

def read_give(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, {EK}, +i: Nat, +j: Nat, +rk: {RK('ends','i','j')}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {G('i','S.OnEnd{x}')}, +sn: {{S.k_seen(x) == False{{}} : Bool}}, +o: En.Ore, +rope: +List<Nat>, +ep: {{{TP} == N.Rope{{o, rope}} : N.Rope}}, +u: Nat,
  +m: Nat, +k: Nat, +y: S.Stove, +ys: +List<S.Spot>, +en: {{S.k_n(x) == 1n+m : Nat}}, +gy: {G('k','S.OnStove{y}')}, +low: T.Le(1n+Pu.ore(o, y), 10n), +fl: S.Flat(zs, ys), f: Found(ks, rope, k)) -> Reads(w, b, zs, S.set(i, {VT%'m'}, S.set(k, S.OnStove{{Pu.fill(o, y)}}, ys)), 0n):
  (+t, (+lt, (+et, rs))) = f
  give_on(w, b, zs, ks, ek, i, j, rk, lj, x, g, sn, o, rope, ep, u, m, k, y, ys, en, gy, low, fl, t, lt, et, rs)

'''
o=o.replace("# ---- An end ----","""def sub_none(p: Nat) -> {Nat.sub(p, 0n) == p : Nat}:
  match p:
    case 0n:
      {==}
    case 1n+q:
      {==}

# ---- An end ----""",1).replace("  +t = {N.tank(Nu.n_ends(zs), j) : N.Tank}\n","")
import os
if os.path.exists('/tmp/claude-0/s/432977924524/scratchpad/read3.py'): exec(open('/tmp/claude-0/s/432977924524/scratchpad/read3.py').read())
