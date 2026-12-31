G=lambda k,s,z="zs":f"{{S.get({z}, {k}) == Some{{{s}}} : Maybe<&2, S.Spot>}}"
RK=lambda g,i,j,ks="ks":f"{{Nu.rank(~Nu.{g}, {ks}, {i}) == {j} : Nat}}"
o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourUp.bend as U
import ./Machine.bend as M
import ./NetArm.bend as Ar
import ./NetCook.bend as Co
import ./NetFlow.bend as Fl
import ./NetHaul.bend as H
import ./NetLand.bend as L
import ./NetLift.bend as Li
import ./NetLink.bend as Lk
import ./NetNums.bend as Nu
import ./NetOven.bend as Ov
import ./NetPan.bend as Pa
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetShut.bend as Sh
import ./NetState.bend as S
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# Each visit of a block as a visit of NetSeam.bend: what the two halves are told of it.

# zs: before, ys: after the visit. d: the work done in it.
def Reads(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ys: +List<S.Spot>, +d: Nat) -> Data:
  Sigma<&2, &2, N.Ev, +ev => M.Both(N.Visit(w, b, ev, Nu.nums(zs)), M.Both({Nu.nums(ys) == N.after(w, ev, Nu.nums(zs)) : N.Nums}, {N.works(ev) == d : Nat}))>

def reads_else(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ys: +List<S.Spot>, +e: {Nu.nums(ys) == Nu.nums(zs) : N.Nums}) -> Reads(w, b, zs, ys, 0n):
  (N.Else{}, (Unit{}, (e, {==})))

# ---- Ropes ----

# Every number of the rope is a smelter, and the halves count it the same.
def fed(+ks: +List<S.Role>, rope: +List<Nat>) -> Bool:
  match rope:
    case Nil{}:
      True{}
    case Con{+k, r}:
      (L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)) && Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k)) && fed(ks, r)

def At(+zs: +List<S.Spot>, +k: Nat) -> Data:
  Sigma<&2, &2, S.Stove, +y => S_GET>

def At_of(+zs: +List<S.Spot>, +k: Nat, +s: S.Spot, +g: G_S, i: Pu.Is_stove(s)) -> At(zs, k):
  (+x, +q) = i
  (x, (%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    g))

def at_in(+zs: +List<S.Spot>, +k: Nat, h: Pu.Seen(zs, k, S.AStove{})) -> At(zs, k):
  (+s, (+g, r)) = h
  At_of(zs, k, s, g, Pu.is_stove(s, r))

def fed_head(+ks: +List<S.Role>, +k: Nat, +r: +List<Nat>, +h: M.Yes(fed(ks, Con{k, r}))) -> M.Both({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, RKK):
  +a = {L.and_l(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)) && Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), fed(ks, r), h) : M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)) && Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k))}
  (L.hits_is(L.Smelters{}, List.get(&2, S.Role, ks, k), L.and_l(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)), Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), a)), A.eq_of_is_eq(Nu.rank(~Nu.stoves, ks, k), k, L.and_r(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)), Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), a)))

def fed_tail(+ks: +List<S.Role>, +k: Nat, +r: +List<Nat>, +h: M.Yes(fed(ks, Con{k, r}))) -> M.Yes(fed(ks, r)):
  L.and_r(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)) && Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), fed(ks, r), h)

# What a smelter shows.
def dish_is(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +k: Nat, +y: S.Stove, +rk: RKK, +g: G_Y) -> {N.dish(Nu.n_stoves(zs), k) == Nu.dish_of(y) : N.Dish}:
  %rk : {N.dish(Nu.n_stoves(zs), _) == Nu.dish_of(y) : N.Dish}
  %ek : {N.dish(Nu.n_stoves(zs), Nu.rank(~Nu.stoves, _, k)) == Nu.dish_of(y) : N.Dish}
  Nu.see_dish(zs, k, y, g)

def ore_dish(o: En.Ore, y: S.Stove) -> {N.ore(o, Nu.dish_of(y)) == Pu.ore(o, y) : Nat}:
  match o y:
    case En.Coal{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}
    case En.Sand{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}

def ore_at(+o: En.Ore, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +k: Nat, +rk: RKK, h: At(zs, k)) -> {N.ore(o, N.dish(Nu.n_stoves(zs), k)) == H.held(o, zs, k) : Nat}:
  (+y, +g) = h
  Equal.trans(Nat, N.ore(o, N.dish(Nu.n_stoves(zs), k)), Pu.ore(o, y), H.held(o, zs, k), Equal.trans(Nat, N.ore(o, N.dish(Nu.n_stoves(zs), k)), N.ore(o, Nu.dish_of(y)), Pu.ore(o, y), Equal.cong(N.Dish, Nat, u => N.ore(o, u), N.dish(Nu.n_stoves(zs), k), Nu.dish_of(y), dish_is(zs, ks, ek, k, y, rk, g)), ore_dish(o, y)),
    Equal.sym(Nat, H.held(o, zs, k), Pu.ore(o, y), H.held_is(o, zs, k, y, g)))

def stove_at(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +k: Nat, +h: {List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}) -> At(zs, k):
  at_in(zs, k, Pu.seen(zs, k, S.AStove{}, (%Equal.sym(+List<S.Role>, S.kinds(zs), ks, ek) : {List.get(&2, S.Role, _, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}
    h)))

def cons_same(+a: Nat, +b: Nat, +r: +List<Nat>, +q: +List<Nat>, +e: {a == b : Nat}, +f: {r == q : +List<Nat>}) -> {a <> r == b <> q : +List<Nat>}:
  %e : {a <> r == _ <> q : +List<Nat>}
  %f : {a <> r == a <> _ : +List<Nat>}
  {==}

def loads_are(+o: En.Ore, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, rope: +List<Nat>, +h: M.Yes(fed(ks, rope))) -> {N.loads(o, rope, Nu.n_stoves(zs)) == H.helds(o, zs, rope) : +List<Nat>}:
  match rope:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      +hd = {fed_head(ks, k, r, h) : M.Both({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, RKK)}
      cons_same(N.ore(o, N.dish(Nu.n_stoves(zs), k)), H.held(o, zs, k), N.loads(o, r, Nu.n_stoves(zs)), H.helds(o, zs, r),
        ore_at(o, zs, ks, ek, k, M.snd({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, RKK, hd), stove_at(zs, ks, ek, k, M.fst({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, RKK, hd))), loads_are(o, zs, ks, ek, r, fed_tail(ks, k, r, h)))

# The place of k in the rope, and what is known of it.
def Found(+ks: +List<S.Role>, +rope: +List<Nat>, +k: Nat) -> Data:
  Sigma<&2, &2, Nat, +t => M.Both(T.Le(1n+t, M.len(rope)), M.Both({N.num(rope, t) == k : Nat}, RKK))>

def found_on(+ks: +List<S.Role>, +h: Nat, +r: +List<Nat>, +k: Nat, f: Found(ks, r, k)) -> Found(ks, Con{h, r}, k):
  (+t, p) = f
  (1n+t, p)

def found_go(b: Bool, +ks: +List<S.Role>, +h: Nat, +r: +List<Nat>, +k: Nat, +e: {Nat.is_eq(k, h) == b : Bool}, +a: M.Yes(b || L.among(k, r)), +f: RKH, more: @z:M.Yes(L.among(k, r)) -> Found(ks, r, k)) -> Found(ks, Con{h, r}, k):
  match b:
    case True{}:
      %Equal.sym(Nat, k, h, A.eq_of_is_eq(k, h, e)) : Found(ks, Con{h, r}, _)
      (0n, (A.zero_le(M.len(r)), ({==}, f)))
    case False{}:
      found_on(ks, h, r, k, more(a))

def found(+ks: +List<S.Role>, rope: +List<Nat>, +k: Nat, +h: M.Yes(fed(ks, rope)), +a: M.Yes(L.among(k, rope))) -> Found(ks, rope, k):
  match rope:
    case Nil{}:
      Empty.absurd(Found(ks, Nil{}, k), A.false_true(a))
    case Con{+x, +r}:
      found_go(Nat.is_eq(k, x), ks, x, r, k, {==}, a, M.snd({List.get(&2, S.Role, ks, x) == Some{S.AStove{}} : Maybe<&2, S.Role>}, RKX, fed_head(ks, x, r, h)), z => found(ks, r, k, fed_tail(ks, x, r, h), z))

def len_loads(+o: En.Ore, rope: +List<Nat>, +ds: +List<N.Dish>) -> {M.len(N.loads(o, rope, ds)) == M.len(rope) : Nat}:
  match rope:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, M.len(N.loads(o, r, ds)), M.len(r), len_loads(o, r, ds))

def num_loads(+o: En.Ore, rope: +List<Nat>, t: Nat, +ds: +List<N.Dish>, +l: T.Le(1n+t, M.len(rope))) -> {N.num(N.loads(o, rope, ds), t) == N.ore(o, N.dish(ds, N.num(rope, t))) : Nat}:
  match rope t:
    case Nil{} +t:
      Empty.absurd({N.num(N.loads(o, Nil{}, ds), t) == N.ore(o, N.dish(ds, N.num(Nil{}, t))) : Nat}, M.clash(A.le_trans(1n, 1n+t, 0n, A.zero_le(t), l)))
    case Con{+k, +r} 0n:
      {==}
    case Con{+k, +r} 1n+j:
      num_loads(o, r, j, ds, l)

# ---- One block changes ----

'''
KI=[("stoves","dish","OnStove","S.Stove","dish_of","set_dish",0),("ends","end","OnEnd","S.Vat","tank_of","set_end",0),("links","link","OnLink","S.Vat","tank_of","set_link",0),("arms","arm","OnClaw","S.Claw","crane_of","set_crane",1)]
for g,nm,con,ty,val,st,ar in KI:
    ex=", +ox: {Nu.is_ore(S.c_item(x)) == True{} : Bool}, +oy: {Nu.is_ore(S.c_item(y)) == True{} : Bool}" if ar else ""
    lab="nums_"+nm
    o+=f"""def put_{nm}(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {{S.kinds(zs) == ks : +List<S.Role>}}, +i: Nat, +j: Nat, +rk: {RK(g,'i','j')}, +x: {ty}, +y: {ty}, +h: {G('i',f'S.{con}{{x}}')}{ex}) -> {{Nu.nums(S.set(i, S.{con}{{y}}, zs)) == N.{st}(j, Nu.{val}(y), Nu.nums(zs)) : N.Nums}}:
  %rk : {{Nu.nums(S.set(i, S.{con}{{y}}, zs)) == N.{st}(_, Nu.{val}(y), Nu.nums(zs)) : N.Nums}}
  %ek : {{Nu.nums(S.set(i, S.{con}{{y}}, zs)) == N.{st}(Nu.rank(~Nu.{g}, _, i), Nu.{val}(y), Nu.nums(zs)) : N.Nums}}
  Nu.{lab}(zs, i, x, y, h{', ox, oy' if ar else ''})

"""
for g,nm,con,ty,val,rd,see in (("ends","end","OnEnd","S.Vat","tank_of","tank","see_end"),("links","link","OnLink","S.Vat","tank_of","tank","see_link"),("arms","arm","OnClaw","S.Claw","crane_of","crane","see_arm")):
    ex=", +ox: {Nu.is_ore(S.c_item(x)) == True{} : Bool}" if nm=="arm" else ""
    X={"tank":"N.Tank","crane":"N.Crane"}[rd]
    o+=f"""def {nm}_is(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {{S.kinds(zs) == ks : +List<S.Role>}}, +i: Nat, +j: Nat, +rk: {RK(g,'i','j')}, +x: {ty}, +h: {G('i',f'S.{con}{{x}}')}{ex}) -> {{N.{rd}(Nu.n_{g}(zs), j) == Nu.{val}(x) : {X}}}:
  %rk : {{N.{rd}(Nu.n_{g}(zs), _) == Nu.{val}(x) : {X}}}
  %ek : {{N.{rd}(Nu.n_{g}(zs), Nu.rank(~Nu.{g}, _, i)) == Nu.{val}(x) : {X}}}
  Nu.{see}(zs, i, x, h{', ox' if nm=='arm' else ''})

"""
o+='''# ---- A smelter ----

def pour_nums(n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, h: Pa.Poured(n, rope, zs, todo, ys, td)) -> {Nu.nums(ys) == Nu.nums(zs) : N.Nums}:
  match n h:
    case 0n h:
      (+flat, et) = h
      Equal.sym(N.Nums, Nu.nums(zs), Nu.nums(ys), Nu.nums_flat(zs, ys, flat))
    case 1n++m h:
      (+ms, (+mt, (+p, l))) = h
      Equal.trans(N.Nums, Nu.nums(ys), Nu.nums(ms), Nu.nums(zs), lay_nums(rope, ms, mt, ys, td, l), pour_nums(m, rope, zs, todo, ms, mt, p))

def warm_and(+a: Bool, +c: Bool, +e: {c == True{} : Bool}, +h: {(True{} && (a && c)) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(Equal.trans(Bool, True{}, c, False{}, Equal.sym(Bool, c, True{}, e), h)))

def cold(b: N.Beat, +h: {Lk.warm_in(b) == False{} : Bool}) -> {b == N.Cold{} : N.Beat}:
  match b:
    case N.Cold{}:
      {==}
    case N.Rest{}:
      Empty.absurd({N.Rest{} == N.Cold{} : N.Beat}, A.true_false(h))
    case N.Go{}:
      Empty.absurd({N.Go{} == N.Cold{} : N.Beat}, A.true_false(h))

def down_is(t: M.Timing, +left: Nat, +l: Nat, h: Co.Down(t, left, l)) -> St.OneOf({left == 1n+l : Nat}, M.Both({left == 0n : Nat}, {l == 0n : Nat})):
  match t:
    case M.Nominal{}:
      Inl{h}
    case M.Float{}:
      h

def rest_why(+w0: Bool, +b: N.Beat, +mk: Bool, +coal: Nat, +sand: Nat, +wm: {w0 == Lk.warm_in(b) : Bool}, +em: {mk == True{} : Bool}, h: Co.No(True{} && (w0 && mk), coal, sand)) -> St.OneOf({b == N.Cold{} : N.Beat}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))):
  match h:
    case Inl{+e}:
      Inl{cold(b, (%wm : {_ == False{} : Bool}
        warm_and(w0, mk, em, e)))}
    case Inr{h}:
      Inr{h}

def cooks(+t: M.Timing, +w0: Bool, +b: N.Beat, +mk: Bool, x: S.Stove, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +wm: {w0 == Lk.warm_in(b) : Bool}, +em: {mk == True{} : Bool}, h: Co.Did(t, True{} && (w0 && mk), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, sum, l, q, d)) -> N.Cooks(b, Nu.dish_of(x), a, s, l, d):
  match x h:
    case S.Stove{+coal, +sand, +made, +prog, turn, +left, seen, did, from} Inl{h}:
      (e1, (e2, (e3, (e4, (e5, (e6, no)))))) = h
      Inl{(e1, (e2, (e3, (e4, rest_why(w0, b, mk, coal, sand, wm, em, no)))))}
    case S.Stove{+coal, +sand, +made, +prog, turn, +left, seen, did, from} Inr{Inl{h}}:
      (e1, (e2, (e3, (e4, (e5, (e6, no)))))) = h
      Inr{Inl{(e1, (e2, (e3, (down_is(t, left, l, e4), no))))}}
    case S.Stove{+coal, +sand, +made, +prog, turn, +left, seen, did, from} Inr{Inr{h}}:
      (e1, (e2, (e3, (e4, e5)))) = h
      Inr{Inr{(e1, (e2, (e3, e4)))}}

def pot_dish(x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +l: Nat, +d: Nat) -> {Nu.dish_of(Ov.pot(x, a, s, m, q, turn, l, d)) == N.Dish{a, s, l, True{}} : N.Dish}:
  match x:
    case S.Stove{coal, sand, made, prog, turn0, left, seen, did, from}:
      {==}

def dish_seen(x: S.Stove) -> {N.d_v(Nu.dish_of(x)) == S.v_seen(x) : Bool}:
  match x:
    case S.Stove{coal, sand, made, prog, turn0, left, seen, did, from}:
      {==}

def read_cook(+w: N.Wire, +b: N.Beat, +t: M.Timing, +k: B.Tick, +i: Nat, +x: S.Stove, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +l: Nat, +d: Nat, +n: Nat, +rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, +ks: +List<S.Role>,
  +ek: {S.kinds(zs) == ks : +List<S.Role>}, +hi: T.Le(1n+i, N.w_k(w)), +rk: RKI, +g: G_X, +gy: G_XY, +sn: {S.v_seen(x) == False{} : Bool}, +wm: {B.warm_of(k) == Lk.warm_in(b) : Bool}, +few: {Nat.is_lt(S.v_made(x), 10n) == True{} : Bool},
  +did: Co.Did(t, Ov.ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, Nat.add(m, n), l, q, d), +po: Pa.Poured(n, rope, zs, todo, ys, td)) -> Reads(w, b, zs, S.set(i, S.OnStove{Ov.pot(x, a, s, m, q, turn, l, d)}, ys), d):
  (N.Cook{i, a, s, l, d}, ((hi, (%Equal.sym(N.Dish, N.dish(Nu.n_stoves(zs), i), Nu.dish_of(x), dish_is(zs, ks, ek, i, x, rk, g)) : M.Both(M.No(N.d_v(_)), N.Cooks(b, _, a, s, l, d))
      ((%Equal.sym(Bool, N.d_v(Nu.dish_of(x)), S.v_seen(x), dish_seen(x)) : M.No(_)
        sn), cooks(t, B.warm_of(k), b, Nat.is_lt(S.v_made(x), 10n), x, a, s, Nat.add(m, n), l, q, d, wm, few, did)))),
    ((%pot_dish(x, a, s, m, q, turn, l, d) : {Nu.nums(S.set(i, S.OnStove{Ov.pot(x, a, s, m, q, turn, l, d)}, ys)) == N.set_dish(i, _, Nu.nums(zs)) : N.Nums}
      %pour_nums(n, rope, zs, todo, ys, td, po) : {Nu.nums(S.set(i, S.OnStove{Ov.pot(x, a, s, m, q, turn, l, d)}, ys)) == N.set_dish(i, Nu.dish_of(Ov.pot(x, a, s, m, q, turn, l, d)), _) : N.Nums}
      put_dish(ys, ks, Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), Pa.poured_kinds(n, rope, zs, todo, ys, td, po)), ek), i, i, rk, x, Ov.pot(x, a, s, m, q, turn, l, d), gy)), {==})))

'''
o=o.replace("def pour_nums(",'''def lay_nums(+rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, h: Pa.Laying(rope, zs, todo, ys, td)) -> {Nu.nums(ys) == Nu.nums(zs) : N.Nums}:
  (+k, (+x, (+load, (+fs, (am, (+g, (op, (pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs), e) : {Nu.nums(_) == Nu.nums(zs) : N.Nums}
  Equal.trans(N.Nums, Nu.nums(S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs)), Nu.nums(fs), Nu.nums(zs), Nu.nums_quiet(fs, k, S.OnSlab{x}, S.OnSlab{Pu.loaded(x, load)}, S.flat_get(zs, fs, k, S.OnSlab{x}, flat, g, {==}), {==}, {==}), Equal.sym(N.Nums, Nu.nums(zs), Nu.nums(fs), Nu.nums_flat(zs, fs, flat)))

def pour_nums(''',1)
for a,b_ in (("S_GET",G('k','S.OnStove{y}')),("G_S",G('k','s')),("G_Y",G('k','S.OnStove{y}')),("G_XY",G('i','S.OnStove{x}','ys')),("G_X",G('i','S.OnStove{x}')),("RKK",RK('stoves','k','k')),("RKH",RK('stoves','h','h')),("RKX",RK('stoves','x','x')),("RKI",RK('stoves','i','i'))): o=o.replace(a,b_)
exec(open('/tmp/claude-0/s/432977924524/scratchpad/read2.py').read()) if __import__('os').path.exists('/tmp/claude-0/s/432977924524/scratchpad/read2.py') else None
open('/home/user/mindustry-wiki/model/NetRead.bend','w').write(o.rstrip()+"\n")
