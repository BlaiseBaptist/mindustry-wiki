import Base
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
  Sigma<&2, &2, S.Stove, +y => {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}>

def At_of(+zs: +List<S.Spot>, +k: Nat, +s: S.Spot, +g: {S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, i: Pu.Is_stove(s)) -> At(zs, k):
  (+x, +q) = i
  (x, (%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    g))

def at_in(+zs: +List<S.Spot>, +k: Nat, h: Pu.Seen(zs, k, S.AStove{})) -> At(zs, k):
  (+s, (+g, r)) = h
  At_of(zs, k, s, g, Pu.is_stove(s, r))

def fed_head(+ks: +List<S.Role>, +k: Nat, +r: +List<Nat>, +h: M.Yes(fed(ks, Con{k, r}))) -> M.Both({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, {Nu.rank(~Nu.stoves, ks, k) == k : Nat}):
  +a = {L.and_l(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)) && Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), fed(ks, r), h) : M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)) && Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k))}
  (L.hits_is(L.Smelters{}, List.get(&2, S.Role, ks, k), L.and_l(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)), Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), a)), A.eq_of_is_eq(Nu.rank(~Nu.stoves, ks, k), k, L.and_r(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)), Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), a)))

def fed_tail(+ks: +List<S.Role>, +k: Nat, +r: +List<Nat>, +h: M.Yes(fed(ks, Con{k, r}))) -> M.Yes(fed(ks, r)):
  L.and_r(L.hits(L.Smelters{}, List.get(&2, S.Role, ks, k)) && Nat.is_eq(Nu.rank(~Nu.stoves, ks, k), k), fed(ks, r), h)

# What a smelter shows.
def dish_is(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +k: Nat, +y: S.Stove, +rk: {Nu.rank(~Nu.stoves, ks, k) == k : Nat}, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}) -> {N.dish(Nu.n_stoves(zs), k) == Nu.dish_of(y) : N.Dish}:
  %rk : {N.dish(Nu.n_stoves(zs), _) == Nu.dish_of(y) : N.Dish}
  %ek : {N.dish(Nu.n_stoves(zs), Nu.rank(~Nu.stoves, _, k)) == Nu.dish_of(y) : N.Dish}
  Nu.see_dish(zs, k, y, g)

def ore_dish(o: En.Ore, y: S.Stove) -> {N.ore(o, Nu.dish_of(y)) == Pu.ore(o, y) : Nat}:
  match o y:
    case En.Coal{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}
    case En.Sand{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}

def ore_at(+o: En.Ore, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +k: Nat, +rk: {Nu.rank(~Nu.stoves, ks, k) == k : Nat}, h: At(zs, k)) -> {N.ore(o, N.dish(Nu.n_stoves(zs), k)) == H.held(o, zs, k) : Nat}:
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
      +hd = {fed_head(ks, k, r, h) : M.Both({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, {Nu.rank(~Nu.stoves, ks, k) == k : Nat})}
      cons_same(N.ore(o, N.dish(Nu.n_stoves(zs), k)), H.held(o, zs, k), N.loads(o, r, Nu.n_stoves(zs)), H.helds(o, zs, r),
        ore_at(o, zs, ks, ek, k, M.snd({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, {Nu.rank(~Nu.stoves, ks, k) == k : Nat}, hd), stove_at(zs, ks, ek, k, M.fst({List.get(&2, S.Role, ks, k) == Some{S.AStove{}} : Maybe<&2, S.Role>}, {Nu.rank(~Nu.stoves, ks, k) == k : Nat}, hd))), loads_are(o, zs, ks, ek, r, fed_tail(ks, k, r, h)))

# The place of k in the rope, and what is known of it.
def Found(+ks: +List<S.Role>, +rope: +List<Nat>, +k: Nat) -> Data:
  Sigma<&2, &2, Nat, +t => M.Both(T.Le(1n+t, M.len(rope)), M.Both({N.num(rope, t) == k : Nat}, {Nu.rank(~Nu.stoves, ks, k) == k : Nat}))>

def found_on(+ks: +List<S.Role>, +h: Nat, +r: +List<Nat>, +k: Nat, f: Found(ks, r, k)) -> Found(ks, Con{h, r}, k):
  (+t, p) = f
  (1n+t, p)

def found_go(b: Bool, +ks: +List<S.Role>, +h: Nat, +r: +List<Nat>, +k: Nat, +e: {Nat.is_eq(k, h) == b : Bool}, +a: M.Yes(b || L.among(k, r)), +f: {Nu.rank(~Nu.stoves, ks, h) == h : Nat}, more: @z:M.Yes(L.among(k, r)) -> Found(ks, r, k)) -> Found(ks, Con{h, r}, k):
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
      found_go(Nat.is_eq(k, x), ks, x, r, k, {==}, a, M.snd({List.get(&2, S.Role, ks, x) == Some{S.AStove{}} : Maybe<&2, S.Role>}, {Nu.rank(~Nu.stoves, ks, x) == x : Nat}, fed_head(ks, x, r, h)), z => found(ks, r, k, fed_tail(ks, x, r, h), z))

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

def put_dish(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.stoves, ks, i) == j : Nat}, +x: S.Stove, +y: S.Stove, +h: {S.get(zs, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}) -> {Nu.nums(S.set(i, S.OnStove{y}, zs)) == N.set_dish(j, Nu.dish_of(y), Nu.nums(zs)) : N.Nums}:
  %rk : {Nu.nums(S.set(i, S.OnStove{y}, zs)) == N.set_dish(_, Nu.dish_of(y), Nu.nums(zs)) : N.Nums}
  %ek : {Nu.nums(S.set(i, S.OnStove{y}, zs)) == N.set_dish(Nu.rank(~Nu.stoves, _, i), Nu.dish_of(y), Nu.nums(zs)) : N.Nums}
  Nu.nums_dish(zs, i, x, y, h)

def put_end(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.ends, ks, i) == j : Nat}, +x: S.Vat, +y: S.Vat, +h: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}) -> {Nu.nums(S.set(i, S.OnEnd{y}, zs)) == N.set_end(j, Nu.tank_of(y), Nu.nums(zs)) : N.Nums}:
  %rk : {Nu.nums(S.set(i, S.OnEnd{y}, zs)) == N.set_end(_, Nu.tank_of(y), Nu.nums(zs)) : N.Nums}
  %ek : {Nu.nums(S.set(i, S.OnEnd{y}, zs)) == N.set_end(Nu.rank(~Nu.ends, _, i), Nu.tank_of(y), Nu.nums(zs)) : N.Nums}
  Nu.nums_end(zs, i, x, y, h)

def put_link(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.links, ks, i) == j : Nat}, +x: S.Vat, +y: S.Vat, +h: {S.get(zs, i) == Some{S.OnLink{x}} : Maybe<&2, S.Spot>}) -> {Nu.nums(S.set(i, S.OnLink{y}, zs)) == N.set_link(j, Nu.tank_of(y), Nu.nums(zs)) : N.Nums}:
  %rk : {Nu.nums(S.set(i, S.OnLink{y}, zs)) == N.set_link(_, Nu.tank_of(y), Nu.nums(zs)) : N.Nums}
  %ek : {Nu.nums(S.set(i, S.OnLink{y}, zs)) == N.set_link(Nu.rank(~Nu.links, _, i), Nu.tank_of(y), Nu.nums(zs)) : N.Nums}
  Nu.nums_link(zs, i, x, y, h)

def put_arm(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.arms, ks, i) == j : Nat}, +x: S.Claw, +y: S.Claw, +h: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +ox: {Nu.is_ore(S.c_item(x)) == True{} : Bool}, +oy: {Nu.is_ore(S.c_item(y)) == True{} : Bool}) -> {Nu.nums(S.set(i, S.OnClaw{y}, zs)) == N.set_crane(j, Nu.crane_of(y), Nu.nums(zs)) : N.Nums}:
  %rk : {Nu.nums(S.set(i, S.OnClaw{y}, zs)) == N.set_crane(_, Nu.crane_of(y), Nu.nums(zs)) : N.Nums}
  %ek : {Nu.nums(S.set(i, S.OnClaw{y}, zs)) == N.set_crane(Nu.rank(~Nu.arms, _, i), Nu.crane_of(y), Nu.nums(zs)) : N.Nums}
  Nu.nums_arm(zs, i, x, y, h, ox, oy)

def end_is(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.ends, ks, i) == j : Nat}, +x: S.Vat, +h: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}) -> {N.tank(Nu.n_ends(zs), j) == Nu.tank_of(x) : N.Tank}:
  %rk : {N.tank(Nu.n_ends(zs), _) == Nu.tank_of(x) : N.Tank}
  %ek : {N.tank(Nu.n_ends(zs), Nu.rank(~Nu.ends, _, i)) == Nu.tank_of(x) : N.Tank}
  Nu.see_end(zs, i, x, h)

def link_is(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.links, ks, i) == j : Nat}, +x: S.Vat, +h: {S.get(zs, i) == Some{S.OnLink{x}} : Maybe<&2, S.Spot>}) -> {N.tank(Nu.n_links(zs), j) == Nu.tank_of(x) : N.Tank}:
  %rk : {N.tank(Nu.n_links(zs), _) == Nu.tank_of(x) : N.Tank}
  %ek : {N.tank(Nu.n_links(zs), Nu.rank(~Nu.links, _, i)) == Nu.tank_of(x) : N.Tank}
  Nu.see_link(zs, i, x, h)

def arm_is(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.arms, ks, i) == j : Nat}, +x: S.Claw, +h: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +ox: {Nu.is_ore(S.c_item(x)) == True{} : Bool}) -> {N.crane(Nu.n_arms(zs), j) == Nu.crane_of(x) : N.Crane}:
  %rk : {N.crane(Nu.n_arms(zs), _) == Nu.crane_of(x) : N.Crane}
  %ek : {N.crane(Nu.n_arms(zs), Nu.rank(~Nu.arms, _, i)) == Nu.crane_of(x) : N.Crane}
  Nu.see_arm(zs, i, x, h, ox)

# ---- A smelter ----

def lay_nums(+rope: +List<Nat>, +zs: +List<S.Spot>, +todo: +List<Nat>, +ys: +List<S.Spot>, +td: +List<Nat>, h: Pa.Laying(rope, zs, todo, ys, td)) -> {Nu.nums(ys) == Nu.nums(zs) : N.Nums}:
  (+k, (+x, (+load, (+fs, (am, (+g, (op, (pu, (+flat, (+e, et)))))))))) = h
  %Equal.sym(+List<S.Spot>, ys, S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs), e) : {Nu.nums(_) == Nu.nums(zs) : N.Nums}
  Equal.trans(N.Nums, Nu.nums(S.set(k, S.OnSlab{Pu.loaded(x, load)}, fs)), Nu.nums(fs), Nu.nums(zs), Nu.nums_quiet(fs, k, S.OnSlab{x}, S.OnSlab{Pu.loaded(x, load)}, S.flat_get(zs, fs, k, S.OnSlab{x}, flat, g, {==}), {==}, {==}), Equal.sym(N.Nums, Nu.nums(zs), Nu.nums(fs), Nu.nums_flat(zs, fs, flat)))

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
  +ek: {S.kinds(zs) == ks : +List<S.Role>}, +hi: T.Le(1n+i, N.w_k(w)), +rk: {Nu.rank(~Nu.stoves, ks, i) == i : Nat}, +g: {S.get(zs, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}, +gy: {S.get(ys, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}, +sn: {S.v_seen(x) == False{} : Bool}, +wm: {B.warm_of(k) == Lk.warm_in(b) : Bool}, +few: {Nat.is_lt(S.v_made(x), 10n) == True{} : Bool},
  +did: Co.Did(t, Ov.ready(k, x), S.v_coal(x), S.v_sand(x), S.v_made(x), S.v_left(x), S.v_prog(x), a, s, Nat.add(m, n), l, q, d), +po: Pa.Poured(n, rope, zs, todo, ys, td)) -> Reads(w, b, zs, S.set(i, S.OnStove{Ov.pot(x, a, s, m, q, turn, l, d)}, ys), d):
  (N.Cook{i, a, s, l, d}, ((hi, (%Equal.sym(N.Dish, N.dish(Nu.n_stoves(zs), i), Nu.dish_of(x), dish_is(zs, ks, ek, i, x, rk, g)) : M.Both(M.No(N.d_v(_)), N.Cooks(b, _, a, s, l, d))
      ((%Equal.sym(Bool, N.d_v(Nu.dish_of(x)), S.v_seen(x), dish_seen(x)) : M.No(_)
        sn), cooks(t, B.warm_of(k), b, Nat.is_lt(S.v_made(x), 10n), x, a, s, Nat.add(m, n), l, q, d, wm, few, did)))),
    ((%pot_dish(x, a, s, m, q, turn, l, d) : {Nu.nums(S.set(i, S.OnStove{Ov.pot(x, a, s, m, q, turn, l, d)}, ys)) == N.set_dish(i, _, Nu.nums(zs)) : N.Nums}
      %pour_nums(n, rope, zs, todo, ys, td, po) : {Nu.nums(S.set(i, S.OnStove{Ov.pot(x, a, s, m, q, turn, l, d)}, ys)) == N.set_dish(i, Nu.dish_of(Ov.pot(x, a, s, m, q, turn, l, d)), _) : N.Nums}
      put_dish(ys, ks, Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), Pa.poured_kinds(n, rope, zs, todo, ys, td, po)), ek), i, i, rk, x, Ov.pot(x, a, s, m, q, turn, l, d), gy)), {==})))

# ---- Ten at most ----

def Ten(s: S.Spot) -> Data:
  match s:
    case S.OnStove{+x}:
      M.Both(T.Le(S.v_coal(x), 10n), T.Le(S.v_sand(x), 10n))
    case S.OnEnd{+x}:
      T.Le(S.k_n(x), 10n)
    case S.OnLink{+x}:
      T.Le(S.k_n(x), 10n)
    case o:
      Unit

def Tens(zs: +List<S.Spot>) -> Data:
  match zs:
    case Nil{}:
      Unit
    case Con{s, r}:
      M.Both(Ten(s), Tens(r))

def tens_at(zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: Tens(zs), +g: {S.get(zs, i) == Some{s} : Maybe<&2, S.Spot>}) -> Ten(s):
  match zs i:
    case Nil{} 0n:
      Empty.absurd(Ten(s), S.none_some(~S.Spot, s, g))
    case Nil{} 1n+j:
      Empty.absurd(Ten(s), S.none_some(~S.Spot, s, g))
    case Con{+z, +r} 0n:
      %S.spot_eq(z, s, g) : Ten(_)
      M.fst(Ten(z), Tens(r), h)
    case Con{+z, +r} 1n+j:
      tens_at(r, j, s, M.snd(Ten(z), Tens(r), h), g)

def tens_set(zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: Tens(zs), +a: Ten(s)) -> Tens(S.set(i, s, zs)):
  match zs i:
    case Nil{} 0n:
      Unit{}
    case Nil{} 1n+j:
      Unit{}
    case Con{+z, +r} 0n:
      (a, M.snd(Ten(z), Tens(r), h))
    case Con{+z, +r} 1n+j:
      (M.fst(Ten(z), Tens(r), h), tens_set(r, j, s, M.snd(Ten(z), Tens(r), h), a))

def ore_ten(o: En.Ore, +y: S.Stove, +h: M.Both(T.Le(S.v_coal(y), 10n), T.Le(S.v_sand(y), 10n))) -> T.Le(Pu.ore(o, y), 10n):
  match o:
    case En.Coal{}:
      M.fst(T.Le(S.v_coal(y), 10n), T.Le(S.v_sand(y), 10n), h)
    case En.Sand{}:
      M.snd(T.Le(S.v_coal(y), 10n), T.Le(S.v_sand(y), 10n), h)

def sub_none(p: Nat) -> {Nat.sub(p, 0n) == p : Nat}:
  match p:
    case 0n:
      {==}
    case 1n+q:
      {==}

# ---- An end ----

def full_ten(+o: En.Ore, +zs: +List<S.Spot>, +k: Nat, +tens: Tens(zs), h: Sh.Full(o, zs, k)) -> {H.held(o, zs, k) == 10n : Nat}:
  (+y, (+g, f)) = h
  Equal.trans(Nat, H.held(o, zs, k), Pu.ore(o, y), 10n, H.held_is(o, zs, k, y, g), A.le_antisym(Pu.ore(o, y), 10n, ore_ten(o, y, tens_at(zs, k, S.OnStove{y}, tens, g)), f))

def fulls_are(+o: En.Ore, +zs: +List<S.Spot>, +tens: Tens(zs), rope: +List<Nat>, h: Sh.Fulls(o, zs, rope)) -> N.Fulls(H.helds(o, zs, rope)):
  match rope:
    case Nil{}:
      Unit{}
    case Con{+k, +r}:
      (a, b) = h
      (full_ten(o, zs, k, tens, a), fulls_are(o, zs, tens, r, b))

def tank_n(x: S.Vat) -> {N.t_n(Nu.tank_of(x)) == S.k_n(x) : Nat}:
  match x:
    case S.Vat{ore, n, take, turn, seen}:
      {==}

def tank_seen(x: S.Vat) -> {N.t_v(Nu.tank_of(x)) == S.k_seen(x) : Bool}:
  match x:
    case S.Vat{ore, n, take, turn, seen}:
      {==}

def vat_tank(x: S.Vat, +n: Nat, +take: M.Item, +turn: Nat) -> {Nu.tank_of(Fl.vat(x, n, take, turn)) == N.Tank{n, True{}} : N.Tank}:
  match x:
    case S.Vat{ore, n0, tk, tn, seen}:
      {==}

def unseen(+v: Bool, +t: N.Tank, +x: S.Vat, +e: {t == Nu.tank_of(x) : N.Tank}, +sn: {S.k_seen(x) == False{} : Bool}) -> M.No(N.t_v(t)):
  %Equal.sym(N.Tank, t, Nu.tank_of(x), e) : M.No(N.t_v(_))
  %Equal.sym(Bool, N.t_v(Nu.tank_of(x)), S.k_seen(x), tank_seen(x)) : M.No(_)
  sn

def count_is(+t: N.Tank, +x: S.Vat, +e: {t == Nu.tank_of(x) : N.Tank}) -> {N.t_n(t) == S.k_n(x) : Nat}:
  Equal.trans(Nat, N.t_n(t), N.t_n(Nu.tank_of(x)), S.k_n(x), Equal.cong(N.Tank, Nat, u => N.t_n(u), t, Nu.tank_of(x), e), tank_n(x))

def loads_of(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +o: En.Ore, +rope: +List<Nat>, +p: N.Rope, +ep: {p == N.Rope{o, rope} : N.Rope}, +fe: M.Yes(fed(ks, rope))) -> {N.loads(N.r_o(p), N.r_to(p), Nu.n_stoves(zs)) == H.helds(o, zs, rope) : +List<Nat>}:
  %Equal.sym(N.Rope, p, N.Rope{o, rope}, ep) : {N.loads(N.r_o(_), N.r_to(_), Nu.n_stoves(zs)) == H.helds(o, zs, rope) : +List<Nat>}
  loads_are(o, zs, ks, ek, rope, fe)

def why_keeps(+n: Nat, +o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +tens: Tens(zs), h: Either<&2, &2, {n == 0n : Nat}, Sh.Fulls(o, zs, rope)>) -> St.OneOf({n == 0n : Nat}, N.Fulls(H.helds(o, zs, rope))):
  match h:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      Inr{fulls_are(o, zs, tens, rope, h)}

def read_keep(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.ends, ks, i) == j : Nat}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}, +sn: {S.k_seen(x) == False{} : Bool}, +o: En.Ore, +rope: +List<Nat>, +ep: {N.rope(N.w_taps(w), j) == N.Rope{o, rope} : N.Rope}, +fe: M.Yes(fed(ks, rope)), +tens: Tens(zs), +u: Nat,
  +h: Either<&2, &2, {S.k_n(x) == 0n : Nat}, Sh.Fulls(o, zs, rope)>) -> Reads(w, b, zs, S.set(i, S.OnEnd{Fl.vat(x, S.k_n(x), S.k_take(x), u)}, zs), 0n):
  +et = {end_is(zs, ks, ek, i, j, rk, x, g) : {N.tank(Nu.n_ends(zs), j) == Nu.tank_of(x) : N.Tank}}
  (N.Give{j, None{}}, ((lj, (unseen(True{}, N.tank(Nu.n_ends(zs), j), x, et, sn),
      (%Equal.sym(+List<Nat>, N.loads(N.r_o(N.rope(N.w_taps(w), j)), N.r_to(N.rope(N.w_taps(w), j)), Nu.n_stoves(zs)), H.helds(o, zs, rope), loads_of(zs, ks, ek, o, rope, N.rope(N.w_taps(w), j), ep, fe)) : N.Gives(None{}, N.t_n(N.tank(Nu.n_ends(zs), j)), _)
        %Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(x), count_is(N.tank(Nu.n_ends(zs), j), x, et)) : N.Gives(None{}, _, H.helds(o, zs, rope))
        why_keeps(S.k_n(x), o, zs, rope, tens, h)))),
    ((%Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(x), count_is(N.tank(Nu.n_ends(zs), j), x, et)) : {Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, S.k_n(x), S.k_take(x), u)}, zs)) == N.set_end(j, N.Tank{_, True{}}, Nu.nums(zs)) : N.Nums}
      %vat_tank(x, S.k_n(x), S.k_take(x), u) : {Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, S.k_n(x), S.k_take(x), u)}, zs)) == N.set_end(j, _, Nu.nums(zs)) : N.Nums}
      put_end(zs, ks, ek, i, j, rk, x, Fl.vat(x, S.k_n(x), S.k_take(x), u), g)), {==})))

def fill_dish(o: En.Ore, y: S.Stove) -> {Nu.dish_of(Pu.fill(o, y)) == N.fuller(o, Nu.dish_of(y)) : N.Dish}:
  match o y:
    case En.Coal{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}
    case En.Sand{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}

# A smelter gets one, in zs or in a state that differs in flips.
def nums_fill(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +fl: S.Flat(zs, ys), +o: En.Ore, +k: Nat, +rk: {Nu.rank(~Nu.stoves, ks, k) == k : Nat}, +y: S.Stove, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}) ->
    {Nu.nums(S.set(k, S.OnStove{Pu.fill(o, y)}, ys)) == N.fill_at(o, k, Nu.nums(zs)) : N.Nums}:
  %Equal.sym(N.Dish, N.dish(Nu.n_stoves(zs), k), Nu.dish_of(y), dish_is(zs, ks, ek, k, y, rk, g)) : {Nu.nums(S.set(k, S.OnStove{Pu.fill(o, y)}, ys)) == N.set_dish(k, N.fuller(o, _), Nu.nums(zs)) : N.Nums}
  %fill_dish(o, y) : {Nu.nums(S.set(k, S.OnStove{Pu.fill(o, y)}, ys)) == N.set_dish(k, _, Nu.nums(zs)) : N.Nums}
  %Equal.sym(N.Nums, Nu.nums(zs), Nu.nums(ys), Nu.nums_flat(zs, ys, fl)) : {Nu.nums(S.set(k, S.OnStove{Pu.fill(o, y)}, ys)) == N.set_dish(k, Nu.dish_of(Pu.fill(o, y)), _) : N.Nums}
  put_dish(ys, ks, Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), S.flat_kinds(zs, ys, fl)), ek), k, k, rk, y, Pu.fill(o, y), S.flat_get(zs, ys, k, S.OnStove{y}, fl, g, {==}))

def kinds_fill(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +fl: S.Flat(zs, ys), +k: Nat, +s: S.Spot, +y: S.Spot, +g: {S.get(zs, k) == Some{y} : Maybe<&2, S.Spot>}, +ng: {S.is_gate(y) == False{} : Bool}, +same: {S.kind(y) == S.kind(s) : S.Role}) -> {S.kinds(S.set(k, s, ys)) == ks : +List<S.Role>}:
  Equal.trans(+List<S.Role>, S.kinds(S.set(k, s, ys)), S.kinds(ys), ks, S.kind_set(ys, k, s, y, S.flat_get(zs, ys, k, y, fl, g, ng), same), Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), S.flat_kinds(zs, ys, fl)), ek))

def end_past(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +fl: S.Flat(zs, ys), +i: Nat, +k: Nat, +s: S.Spot, +x: S.Spot, +g: {S.get(zs, i) == Some{x} : Maybe<&2, S.Spot>}, +ng: {S.is_gate(x) == False{} : Bool}, +ne: M.No(Nat.is_eq(k, i))) -> {S.get(S.set(k, s, ys), i) == Some{x} : Maybe<&2, S.Spot>}:
  Equal.trans(Maybe<&2, S.Spot>, S.get(S.set(k, s, ys), i), S.get(ys, i), Some{x}, S.get_past(ys, k, i, s, ne), S.flat_get(zs, ys, i, x, fl, g, ng))

def spot_apart(b: Bool, +zs: +List<S.Spot>, +k: Nat, +i: Nat, +y: S.Spot, +x: S.Spot, +g: {S.get(zs, k) == Some{y} : Maybe<&2, S.Spot>}, +h: {S.get(zs, i) == Some{x} : Maybe<&2, S.Spot>}, no: @+e:{y == x : S.Spot} -> Empty, +e: {Nat.is_eq(k, i) == b : Bool}) -> M.No(Nat.is_eq(k, i)):
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd(M.No(Nat.is_eq(k, i)), no(S.spot_eq(y, x, Equal.trans(Maybe<&2, S.Spot>, Some{y}, S.get(zs, k), Some{x}, Equal.sym(Maybe<&2, S.Spot>, S.get(zs, k), Some{y}, g), (%Equal.sym(Nat, k, i, A.eq_of_is_eq(k, i, e)) : {S.get(zs, _) == Some{x} : Maybe<&2, S.Spot>}
        h)))))

def not_end(+y: S.Stove, +x: S.Vat, +e: {S.OnStove{y} == S.OnEnd{x} : S.Spot}) -> Empty:
  A.true_false(Equal.cong(S.Spot, Bool, z => Nu.stoves(S.kind(z)), S.OnStove{y}, S.OnEnd{x}, e))

def give_num(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +o: En.Ore, +rope: +List<Nat>, +t: Nat, +k: Nat, +y: S.Stove, +g: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, +rk: {Nu.rank(~Nu.stoves, ks, k) == k : Nat}, +lt: T.Le(1n+t, M.len(rope)), +et: {N.num(rope, t) == k : Nat}) -> {N.num(N.loads(o, rope, Nu.n_stoves(zs)), t) == Pu.ore(o, y) : Nat}:
  Equal.trans(Nat, N.num(N.loads(o, rope, Nu.n_stoves(zs)), t), N.ore(o, N.dish(Nu.n_stoves(zs), N.num(rope, t))), Pu.ore(o, y), num_loads(o, rope, t, Nu.n_stoves(zs), lt),
    (%Equal.sym(Nat, N.num(rope, t), k, et) : {N.ore(o, N.dish(Nu.n_stoves(zs), _)) == Pu.ore(o, y) : Nat}
      Equal.trans(Nat, N.ore(o, N.dish(Nu.n_stoves(zs), k)), N.ore(o, Nu.dish_of(y)), Pu.ore(o, y), Equal.cong(N.Dish, Nat, u => N.ore(o, u), N.dish(Nu.n_stoves(zs), k), Nu.dish_of(y), dish_is(zs, ks, ek, k, y, rk, g)), ore_dish(o, y))))

def give_on(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.ends, ks, i) == j : Nat}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}, +sn: {S.k_seen(x) == False{} : Bool}, +o: En.Ore, +rope: +List<Nat>, +ep: {N.rope(N.w_taps(w), j) == N.Rope{o, rope} : N.Rope}, +u: Nat,
  +m: Nat, +k: Nat, +y: S.Stove, +ys: +List<S.Spot>, +en: {S.k_n(x) == 1n+m : Nat}, +gy: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, +low: T.Le(1n+Pu.ore(o, y), 10n), +fl: S.Flat(zs, ys), +t: Nat, +lt: T.Le(1n+t, M.len(rope)), +et: {N.num(rope, t) == k : Nat}, +rs: {Nu.rank(~Nu.stoves, ks, k) == k : Nat}) -> Reads(w, b, zs, S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys)), 0n):
  +tk = {end_is(zs, ks, ek, i, j, rk, x, g) : {N.tank(Nu.n_ends(zs), j) == Nu.tank_of(x) : N.Tank}}
  +en2 = {Equal.trans(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(x), 1n+m, count_is(N.tank(Nu.n_ends(zs), j), x, tk), en) : {N.t_n(N.tank(Nu.n_ends(zs), j)) == 1n+m : Nat}}
  (N.Give{j, Some{t}}, ((lj, (unseen(True{}, N.tank(Nu.n_ends(zs), j), x, tk, sn),
      (%Equal.sym(N.Rope, N.rope(N.w_taps(w), j), N.Rope{o, rope}, ep) : N.Gives(Some{t}, N.t_n(N.tank(Nu.n_ends(zs), j)), N.loads(N.r_o(_), N.r_to(_), Nu.n_stoves(zs)))
        ((%Equal.sym(Nat, M.len(N.loads(o, rope, Nu.n_stoves(zs))), M.len(rope), len_loads(o, rope, Nu.n_stoves(zs))) : T.Le(1n+t, _)
          lt), ((%Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), 1n+m, en2) : T.Le(1n, _)
            A.zero_le(m)), (%Equal.sym(Nat, N.num(N.loads(o, rope, Nu.n_stoves(zs)), t), Pu.ore(o, y), give_num(zs, ks, ek, o, rope, t, k, y, gy, rs, lt, et)) : T.Le(1n+_, 10n)
              low)))))),
    ((%Equal.sym(N.Rope, N.rope(N.w_taps(w), j), N.Rope{o, rope}, ep) : {Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys))) == N.fill_at(N.r_o(_), N.num(N.r_to(_), t), N.set_end(j, N.Tank{Nat.sub(N.t_n(N.tank(Nu.n_ends(zs), j)), 1n), True{}}, Nu.nums(zs))) : N.Nums}
      %Equal.sym(Nat, N.num(rope, t), k, et) : {Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys))) == N.fill_at(o, _, N.set_end(j, N.Tank{Nat.sub(N.t_n(N.tank(Nu.n_ends(zs), j)), 1n), True{}}, Nu.nums(zs))) : N.Nums}
      %Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), 1n+m, en2) : {Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys))) == N.fill_at(o, k, N.set_end(j, N.Tank{Nat.sub(_, 1n), True{}}, Nu.nums(zs))) : N.Nums}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_none(m)) : {Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys))) == N.fill_at(o, k, N.set_end(j, N.Tank{_, True{}}, Nu.nums(zs))) : N.Nums}
      %vat_tank(x, m, S.k_take(x), u) : {Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys))) == N.fill_at(o, k, N.set_end(j, _, Nu.nums(zs))) : N.Nums}
      Equal.trans(N.Nums, Nu.nums(S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys))), N.set_end(j, Nu.tank_of(Fl.vat(x, m, S.k_take(x), u)), Nu.nums(S.set(k, S.OnStove{Pu.fill(o, y)}, ys))), N.set_end(j, Nu.tank_of(Fl.vat(x, m, S.k_take(x), u)), N.fill_at(o, k, Nu.nums(zs))),
        put_end(S.set(k, S.OnStove{Pu.fill(o, y)}, ys), ks, kinds_fill(zs, ys, ks, ek, fl, k, S.OnStove{Pu.fill(o, y)}, S.OnStove{y}, gy, {==}, {==}), i, j, rk, x, Fl.vat(x, m, S.k_take(x), u),
          end_past(zs, ys, fl, i, k, S.OnStove{Pu.fill(o, y)}, S.OnEnd{x}, g, {==}, spot_apart(Nat.is_eq(k, i), zs, k, i, S.OnStove{y}, S.OnEnd{x}, gy, g, e => not_end(y, x, e), {==}))),
        Equal.cong(N.Nums, N.Nums, z => N.set_end(j, Nu.tank_of(Fl.vat(x, m, S.k_take(x), u)), z), Nu.nums(S.set(k, S.OnStove{Pu.fill(o, y)}, ys)), N.fill_at(o, k, Nu.nums(zs)), nums_fill(zs, ys, ks, ek, fl, o, k, rs, y, gy)))), {==})))

def read_give(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.ends, ks, i) == j : Nat}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}, +sn: {S.k_seen(x) == False{} : Bool}, +o: En.Ore, +rope: +List<Nat>, +ep: {N.rope(N.w_taps(w), j) == N.Rope{o, rope} : N.Rope}, +u: Nat,
  +m: Nat, +k: Nat, +y: S.Stove, +ys: +List<S.Spot>, +en: {S.k_n(x) == 1n+m : Nat}, +gy: {S.get(zs, k) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, +low: T.Le(1n+Pu.ore(o, y), 10n), +fl: S.Flat(zs, ys), f: Found(ks, rope, k)) -> Reads(w, b, zs, S.set(i, S.OnEnd{Fl.vat(x, m, S.k_take(x), u)}, S.set(k, S.OnStove{Pu.fill(o, y)}, ys)), 0n):
  (+t, (+lt, (+et, rs))) = f
  give_on(w, b, zs, ks, ek, i, j, rk, lj, x, g, sn, o, rope, ep, u, m, k, y, ys, en, gy, low, fl, t, lt, et, rs)

# ---- The phase conveyor outside ----

def go_is(b: N.Beat, +h: M.Yes(N.is_go(b))) -> {b == N.Go{} : N.Beat}:
  match b:
    case N.Go{}:
      {==}
    case N.Cold{}:
      Empty.absurd({N.Cold{} == N.Go{} : N.Beat}, A.false_true(h))
    case N.Rest{}:
      Empty.absurd({N.Rest{} == N.Go{} : N.Beat}, A.false_true(h))

def end_full(+zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +k: Nat, +j: Nat, +rk: {Nu.rank(~Nu.ends, ks, k) == j : Nat}, h: M.Both(Sh.EndFull(zs, k), Unit)) -> T.Le(10n, N.t_n(N.tank(Nu.n_ends(zs), j))):
  ((+y, (+g, f)), u) = h
  %Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(y), count_is(N.tank(Nu.n_ends(zs), j), y, end_is(zs, ks, ek, k, j, rk, y, g))) : T.Le(10n, _)
  f

def why_rests(+b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +k: Nat, +j: Nat, +rk: {Nu.rank(~Nu.ends, ks, k) == j : Nat}, +n: Nat, h: Either<&2, &2, M.No(N.is_go(b)), Either<&2, &2, {n == 0n : Nat}, Lk.EndsFull(zs, [k])>>) -> N.Sends(False{}, b, n, N.t_n(N.tank(Nu.n_ends(zs), j))):
  match h:
    case Inl{h}:
      Inl{h}
    case Inr{Inl{h}}:
      Inr{Inl{h}}
    case Inr{Inr{h}}:
      Inr{Inr{end_full(zs, ks, ek, k, j, rk, h)}}

def read_rest(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.links, ks, i) == j : Nat}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {S.get(zs, i) == Some{S.OnLink{x}} : Maybe<&2, S.Spot>}, +sn: {S.k_seen(x) == False{} : Bool}, +k: Nat, +re: {Nu.rank(~Nu.ends, ks, k) == j : Nat}, +u: M.Item,
  +h: Either<&2, &2, M.No(N.is_go(b)), Either<&2, &2, {S.k_n(x) == 0n : Nat}, Lk.EndsFull(zs, [k])>>) -> Reads(w, b, zs, S.set(i, S.OnLink{Fl.vat(x, S.k_n(x), u, S.k_turn(x))}, zs), 0n):
  +et = {link_is(zs, ks, ek, i, j, rk, x, g) : {N.tank(Nu.n_links(zs), j) == Nu.tank_of(x) : N.Tank}}
  (N.Send{j, False{}}, ((lj, (unseen(True{}, N.tank(Nu.n_links(zs), j), x, et, sn), (%Equal.sym(Nat, N.t_n(N.tank(Nu.n_links(zs), j)), S.k_n(x), count_is(N.tank(Nu.n_links(zs), j), x, et)) : N.Sends(False{}, b, _, N.t_n(N.tank(Nu.n_ends(zs), j)))
        why_rests(b, zs, ks, ek, k, j, re, S.k_n(x), h)))),
    ((%Equal.sym(Nat, N.t_n(N.tank(Nu.n_links(zs), j)), S.k_n(x), count_is(N.tank(Nu.n_links(zs), j), x, et)) : {Nu.nums(S.set(i, S.OnLink{Fl.vat(x, S.k_n(x), u, S.k_turn(x))}, zs)) == N.set_link(j, N.Tank{_, True{}}, Nu.nums(zs)) : N.Nums}
      %vat_tank(x, S.k_n(x), u, S.k_turn(x)) : {Nu.nums(S.set(i, S.OnLink{Fl.vat(x, S.k_n(x), u, S.k_turn(x))}, zs)) == N.set_link(j, _, Nu.nums(zs)) : N.Nums}
      put_link(zs, ks, ek, i, j, rk, x, Fl.vat(x, S.k_n(x), u, S.k_turn(x)), g)), {==})))

def deep_tank(y: S.Vat) -> {Nu.tank_of(Lk.deep(y)) == N.Tank{1n+N.t_n(Nu.tank_of(y)), N.t_v(Nu.tank_of(y))} : N.Tank}:
  match y:
    case S.Vat{ore, n, take, turn, seen}:
      {==}

def deep_kind(y: S.Vat) -> {S.kind(S.OnEnd{y}) == S.kind(S.OnEnd{Lk.deep(y)}) : S.Role}:
  match y:
    case S.Vat{ore, n, take, turn, seen}:
      {==}

def not_link(+y: S.Vat, +x: S.Vat, +e: {S.OnEnd{y} == S.OnLink{x} : S.Spot}) -> Empty:
  A.true_false(Equal.cong(S.Spot, Bool, z => Nu.ends(S.kind(z)), S.OnEnd{y}, S.OnLink{x}, e))

def read_send(+w: N.Wire, +b: N.Beat, +zs: +List<S.Spot>, +ks: +List<S.Role>, +ek: {S.kinds(zs) == ks : +List<S.Role>}, +i: Nat, +j: Nat, +rk: {Nu.rank(~Nu.links, ks, i) == j : Nat}, +lj: T.Le(1n+j, 2n), +x: S.Vat, +g: {S.get(zs, i) == Some{S.OnLink{x}} : Maybe<&2, S.Spot>}, +sn: {S.k_seen(x) == False{} : Bool}, +k: Nat, +re: {Nu.rank(~Nu.ends, ks, k) == j : Nat}, +u: M.Item,
  +go: M.Yes(N.is_go(b)), +m: Nat, +y: S.Vat, +ys: +List<S.Spot>, +en: {S.k_n(x) == 1n+m : Nat}, +gy: {S.get(zs, k) == Some{S.OnEnd{y}} : Maybe<&2, S.Spot>}, +low: T.Le(1n+S.k_n(y), 10n), +fl: S.Flat(zs, ys)) -> Reads(w, b, zs, S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{Lk.deep(y)}, ys)), 0n):
  +et = {link_is(zs, ks, ek, i, j, rk, x, g) : {N.tank(Nu.n_links(zs), j) == Nu.tank_of(x) : N.Tank}}
  +ey = {end_is(zs, ks, ek, k, j, re, y, gy) : {N.tank(Nu.n_ends(zs), j) == Nu.tank_of(y) : N.Tank}}
  +en2 = {Equal.trans(Nat, N.t_n(N.tank(Nu.n_links(zs), j)), S.k_n(x), 1n+m, count_is(N.tank(Nu.n_links(zs), j), x, et), en) : {N.t_n(N.tank(Nu.n_links(zs), j)) == 1n+m : Nat}}
  (N.Send{j, True{}}, ((lj, (unseen(True{}, N.tank(Nu.n_links(zs), j), x, et, sn), (go_is(b, go), ((%Equal.sym(Nat, N.t_n(N.tank(Nu.n_links(zs), j)), 1n+m, en2) : T.Le(1n, _)
          A.zero_le(m)), (%Equal.sym(Nat, N.t_n(N.tank(Nu.n_ends(zs), j)), S.k_n(y), count_is(N.tank(Nu.n_ends(zs), j), y, ey)) : T.Le(1n+_, 10n)
            low))))),
    ((%Equal.sym(N.Tank, N.tank(Nu.n_ends(zs), j), Nu.tank_of(y), ey) : {Nu.nums(S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{Lk.deep(y)}, ys))) == N.set_end(j, N.Tank{1n+N.t_n(_), N.t_v(_)}, N.set_link(j, N.Tank{Nat.sub(N.t_n(N.tank(Nu.n_links(zs), j)), 1n), True{}}, Nu.nums(zs))) : N.Nums}
      %deep_tank(y) : {Nu.nums(S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{Lk.deep(y)}, ys))) == N.set_end(j, _, N.set_link(j, N.Tank{Nat.sub(N.t_n(N.tank(Nu.n_links(zs), j)), 1n), True{}}, Nu.nums(zs))) : N.Nums}
      %Equal.sym(Nat, N.t_n(N.tank(Nu.n_links(zs), j)), 1n+m, en2) : {Nu.nums(S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{Lk.deep(y)}, ys))) == N.set_end(j, Nu.tank_of(Lk.deep(y)), N.set_link(j, N.Tank{Nat.sub(_, 1n), True{}}, Nu.nums(zs))) : N.Nums}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_none(m)) : {Nu.nums(S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{Lk.deep(y)}, ys))) == N.set_end(j, Nu.tank_of(Lk.deep(y)), N.set_link(j, N.Tank{_, True{}}, Nu.nums(zs))) : N.Nums}
      %vat_tank(x, m, u, S.k_turn(x)) : {Nu.nums(S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{Lk.deep(y)}, ys))) == N.set_end(j, Nu.tank_of(Lk.deep(y)), N.set_link(j, _, Nu.nums(zs))) : N.Nums}
      Equal.trans(N.Nums, Nu.nums(S.set(i, S.OnLink{Fl.vat(x, m, u, S.k_turn(x))}, S.set(k, S.OnEnd{Lk.deep(y)}, ys))), N.set_link(j, Nu.tank_of(Fl.vat(x, m, u, S.k_turn(x))), Nu.nums(S.set(k, S.OnEnd{Lk.deep(y)}, ys))), N.set_link(j, Nu.tank_of(Fl.vat(x, m, u, S.k_turn(x))), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(zs))),
        put_link(S.set(k, S.OnEnd{Lk.deep(y)}, ys), ks, kinds_fill(zs, ys, ks, ek, fl, k, S.OnEnd{Lk.deep(y)}, S.OnEnd{y}, gy, {==}, deep_kind(y)), i, j, rk, x, Fl.vat(x, m, u, S.k_turn(x)),
          end_past(zs, ys, fl, i, k, S.OnEnd{Lk.deep(y)}, S.OnLink{x}, g, {==}, spot_apart(Nat.is_eq(k, i), zs, k, i, S.OnEnd{y}, S.OnLink{x}, gy, g, e => not_link(y, x, e), {==}))),
        Equal.cong(N.Nums, N.Nums, z => N.set_link(j, Nu.tank_of(Fl.vat(x, m, u, S.k_turn(x))), z), Nu.nums(S.set(k, S.OnEnd{Lk.deep(y)}, ys)), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(zs)),
          Equal.trans(N.Nums, Nu.nums(S.set(k, S.OnEnd{Lk.deep(y)}, ys)), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(ys)), N.set_end(j, Nu.tank_of(Lk.deep(y)), Nu.nums(zs)), put_end(ys, ks, Equal.trans(+List<S.Role>, S.kinds(ys), S.kinds(zs), ks, Equal.sym(+List<S.Role>, S.kinds(zs), S.kinds(ys), S.flat_kinds(zs, ys, fl)), ek), k, j, re, y, Lk.deep(y), S.flat_get(zs, ys, k, S.OnEnd{y}, fl, gy, {==})),
            Equal.cong(N.Nums, N.Nums, z => N.set_end(j, Nu.tank_of(Lk.deep(y)), z), Nu.nums(ys), Nu.nums(zs), Equal.sym(N.Nums, Nu.nums(zs), Nu.nums(ys), Nu.nums_flat(zs, ys, fl))))))), {==})))
