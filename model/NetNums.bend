import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./Timing.bend as T

# What the two halves see of a state (NetSeam.Nums): the smelters, the ends, what
# sends to them and the unloaders for coal and sand, each in the order of the list.

# ---- One sort of block ----

def cons_if(~X: Data, b: Bool, x: X, r: +List<X>) -> +List<X>:
  match b:
    case True{}:
      x <> r
    case False{}:
      r

# The blocks of the sort g, each as v shows it.
def pick(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>) -> +List<X>:
  match zs:
    case Nil{}:
      Nil{}
    case Con{+s, r}:
      cons_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r))

def up_if(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      1n+n
    case False{}:
      n

# How many of the sort stand before place i.
def rank(~g: S.Role -> Bool, ks: +List<S.Role>, i: Nat) -> Nat:
  match ks i:
    case Con{k, r} 1n+j:
      up_if(g(k), rank(~g, r, j))
    case _ _:
      0n

def put_some(~X: Data, +b: Bool, +y: X, +r: +List<X>, +e: {b == True{} : Bool}) -> {cons_if(~X, b, y, r) == y <> r : +List<X>}:
  %Equal.sym(Bool, b, True{}, e) : {cons_if(~X, _, y, r) == y <> r : +List<X>}
  {==}

def later_set(~X: Data, b: Bool, +x: X, +n: Nat, +y: X, +r: +List<X>, +r2: +List<X>, +h: {r2 == List.set(&2, X, r, n, y) : +List<X>}) -> {cons_if(~X, b, x, r2) == List.set(&2, X, cons_if(~X, b, x, r), up_if(b, n), y) : +List<X>}:
  match b:
    case False{}:
      h
    case True{}:
      Equal.cong(+List<X>, +List<X>, u => x <> u, r2, List.set(&2, X, r, n, y), h)

# A block of the sort changes.
def pick_set(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>, i: Nat, +s0: S.Spot, +s: S.Spot, +h: {S.get(zs, i) == Some{s0} : Maybe<&2, S.Spot>}, +e0: {g(S.kind(s0)) == True{} : Bool}, +e: {g(S.kind(s)) == True{} : Bool}) ->
    {pick(~X, ~g, ~v, S.set(i, s, zs)) == List.set(&2, X, pick(~X, ~g, ~v, zs), rank(~g, S.kinds(zs), i), v(s)) : +List<X>}:
  match zs i:
    case Nil{} 0n:
      Empty.absurd({pick(~X, ~g, ~v, S.set(0n, s, Nil{})) == List.set(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 0n), v(s)) : +List<X>}, S.none_some(~S.Spot, s0, h))
    case Nil{} 1n+j:
      Empty.absurd({pick(~X, ~g, ~v, S.set(1n+j, s, Nil{})) == List.set(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 1n+j), v(s)) : +List<X>}, S.none_some(~S.Spot, s0, h))
    case Con{+z, +r} 0n:
      %Equal.sym(+List<X>, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), v(z) <> pick(~X, ~g, ~v, r), put_some(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r), (%Equal.sym(S.Spot, z, s0, S.spot_eq(z, s0, h)) : {g(S.kind(_)) == True{} : Bool}
          e0))) : {cons_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r)) == List.set(&2, X, _, 0n, v(s)) : +List<X>}
      put_some(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r), e)
    case Con{+z, +r} 1n++j:
      later_set(~X, g(S.kind(z)), v(z), rank(~g, S.kinds(r), j), v(s), pick(~X, ~g, ~v, r), pick(~X, ~g, ~v, S.set(j, s, r)), pick_set(~X, ~g, ~v, r, j, s0, s, h, e0, e))

def later_get(~X: Data, b: Bool, +x: X, +n: Nat, +y: X, +r: +List<X>, +h: {List.get(&2, X, r, n) == Some{y} : Maybe<&2, X>}) -> {List.get(&2, X, cons_if(~X, b, x, r), up_if(b, n)) == Some{y} : Maybe<&2, X>}:
  match b:
    case False{}:
      h
    case True{}:
      h

def pick_get(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: {S.get(zs, i) == Some{s} : Maybe<&2, S.Spot>}, +e: {g(S.kind(s)) == True{} : Bool}) ->
    {List.get(&2, X, pick(~X, ~g, ~v, zs), rank(~g, S.kinds(zs), i)) == Some{v(s)} : Maybe<&2, X>}:
  match zs i:
    case Nil{} 0n:
      Empty.absurd({List.get(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 0n)) == Some{v(s)} : Maybe<&2, X>}, S.none_some(~S.Spot, s, h))
    case Nil{} 1n+j:
      Empty.absurd({List.get(&2, X, pick(~X, ~g, ~v, Nil{}), rank(~g, S.kinds(Nil{}), 1n+j)) == Some{v(s)} : Maybe<&2, X>}, S.none_some(~S.Spot, s, h))
    case Con{+z, +r} 0n:
      %S.spot_eq(z, s, h) : {List.get(&2, X, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), 0n) == Some{v(_)} : Maybe<&2, X>}
      %Equal.sym(+List<X>, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), v(z) <> pick(~X, ~g, ~v, r), put_some(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r), (%Equal.sym(S.Spot, z, s, S.spot_eq(z, s, h)) : {g(S.kind(_)) == True{} : Bool}
          e))) : {List.get(&2, X, _, 0n) == Some{v(z)} : Maybe<&2, X>}
      {==}
    case Con{+z, +r} 1n++j:
      later_get(~X, g(S.kind(z)), v(z), rank(~g, S.kinds(r), j), v(s), pick(~X, ~g, ~v, r), pick_get(~X, ~g, ~v, r, j, s, h, e))

def none_if(~X: Data, +b: Bool, +x: X, +r: +List<X>, +e: {b == False{} : Bool}) -> {cons_if(~X, b, x, r) == r : +List<X>}:
  %Equal.sym(Bool, b, False{}, e) : {cons_if(~X, _, x, r) == r : +List<X>}
  {==}

# A block of another sort.
def pick_past(~X: Data, ~g: S.Role -> Bool, ~v: S.Spot -> X, zs: +List<S.Spot>, i: Nat, +s0: S.Spot, +s: S.Spot, +h: {S.get(zs, i) == Some{s0} : Maybe<&2, S.Spot>}, +e0: {g(S.kind(s0)) == False{} : Bool}, +e: {g(S.kind(s)) == False{} : Bool}) -> {pick(~X, ~g, ~v, S.set(i, s, zs)) == pick(~X, ~g, ~v, zs) : +List<X>}:
  match zs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+z, +r} 0n:
      %Equal.sym(+List<X>, cons_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r)), pick(~X, ~g, ~v, r), none_if(~X, g(S.kind(z)), v(z), pick(~X, ~g, ~v, r), (%Equal.sym(S.Spot, z, s0, S.spot_eq(z, s0, h)) : {g(S.kind(_)) == False{} : Bool}
          e0))) : {cons_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r)) == _ : +List<X>}
      none_if(~X, g(S.kind(s)), v(s), pick(~X, ~g, ~v, r), e)
    case Con{+z, +r} 1n++j:
      Equal.cong(+List<X>, +List<X>, u => cons_if(~X, g(S.kind(z)), v(z), u), pick(~X, ~g, ~v, S.set(j, s, r)), pick(~X, ~g, ~v, r), pick_past(~X, ~g, ~v, r, j, s0, s, h, e0, e))

# ---- The four sorts ----

def dish_of(x: S.Stove) -> N.Dish:
  match x:
    case S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      N.Dish{coal, sand, left, seen}

def tank_of(x: S.Vat) -> N.Tank:
  match x:
    case S.Vat{ore, n, take, turn, seen}:
      N.Tank{n, seen}

def crane_of(x: S.Claw) -> N.Crane:
  match x:
    case S.Claw{item, time, last, ps, k, us, seen}:
      N.Crane{k, us, seen}

def is_ore(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      False{}
    case M.Coal{}:
      True{}
    case M.Sand{}:
      True{}

def stoves(k: S.Role) -> Bool:
  match k:
    case S.AStove{}:
      True{}
    case S.AnEnd{o}:
      False{}
    case S.ALink{o}:
      False{}
    case S.ASlab{}:
      False{}
    case S.AClaw{i}:
      False{}
    case S.AGate{}:
      False{}
    case S.ABare{}:
      False{}
    case S.AStill{}:
      False{}

def v_stove(s: S.Spot) -> N.Dish:
  match s:
    case S.OnStove{x}:
      dish_of(x)
    case o:
      N.Dish{0n, 0n, 0n, False{}}

def n_stoves(+zs: +List<S.Spot>) -> +List<N.Dish>:
  pick(~N.Dish, ~stoves, ~v_stove, zs)

def ends(k: S.Role) -> Bool:
  match k:
    case S.AStove{}:
      False{}
    case S.AnEnd{o}:
      True{}
    case S.ALink{o}:
      False{}
    case S.ASlab{}:
      False{}
    case S.AClaw{i}:
      False{}
    case S.AGate{}:
      False{}
    case S.ABare{}:
      False{}
    case S.AStill{}:
      False{}

def v_end(s: S.Spot) -> N.Tank:
  match s:
    case S.OnEnd{x}:
      tank_of(x)
    case o:
      N.Tank{0n, False{}}

def n_ends(+zs: +List<S.Spot>) -> +List<N.Tank>:
  pick(~N.Tank, ~ends, ~v_end, zs)

def links(k: S.Role) -> Bool:
  match k:
    case S.AStove{}:
      False{}
    case S.AnEnd{o}:
      False{}
    case S.ALink{o}:
      True{}
    case S.ASlab{}:
      False{}
    case S.AClaw{i}:
      False{}
    case S.AGate{}:
      False{}
    case S.ABare{}:
      False{}
    case S.AStill{}:
      False{}

def v_link(s: S.Spot) -> N.Tank:
  match s:
    case S.OnLink{x}:
      tank_of(x)
    case o:
      N.Tank{0n, False{}}

def n_links(+zs: +List<S.Spot>) -> +List<N.Tank>:
  pick(~N.Tank, ~links, ~v_link, zs)

def arms(k: S.Role) -> Bool:
  match k:
    case S.AStove{}:
      False{}
    case S.AnEnd{o}:
      False{}
    case S.ALink{o}:
      False{}
    case S.ASlab{}:
      False{}
    case S.AClaw{i}:
      is_ore(i)
    case S.AGate{}:
      False{}
    case S.ABare{}:
      False{}
    case S.AStill{}:
      False{}

def v_arm(s: S.Spot) -> N.Crane:
  match s:
    case S.OnClaw{x}:
      crane_of(x)
    case o:
      N.Crane{0n, Nil{}, False{}}

def n_arms(+zs: +List<S.Spot>) -> +List<N.Crane>:
  pick(~N.Crane, ~arms, ~v_arm, zs)

def nums(+zs: +List<S.Spot>) -> N.Nums:
  N.Nums{n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs)}

# A block of which neither half knows.
def quiet(k: S.Role) -> Bool:
  match k:
    case S.AStove{}:
      False{}
    case S.AnEnd{o}:
      False{}
    case S.ALink{o}:
      False{}
    case S.ASlab{}:
      True{}
    case S.AClaw{i}:
      Bool.not(is_ore(i))
    case S.AGate{}:
      True{}
    case S.ABare{}:
      True{}
    case S.AStill{}:
      True{}

def not_ore(b: Bool, +h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))
    case False{}:
      {==}

def no_stoves(k: S.Role, +h: M.Yes(quiet(k))) -> {stoves(k) == False{} : Bool}:
  match k:
    case S.AStove{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))
    case S.AnEnd{o}:
      {==}
    case S.ALink{o}:
      {==}
    case S.ASlab{}:
      {==}
    case S.AClaw{i}:
      {==}
    case S.AGate{}:
      {==}
    case S.ABare{}:
      {==}
    case S.AStill{}:
      {==}

def no_ends(k: S.Role, +h: M.Yes(quiet(k))) -> {ends(k) == False{} : Bool}:
  match k:
    case S.AStove{}:
      {==}
    case S.AnEnd{o}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))
    case S.ALink{o}:
      {==}
    case S.ASlab{}:
      {==}
    case S.AClaw{i}:
      {==}
    case S.AGate{}:
      {==}
    case S.ABare{}:
      {==}
    case S.AStill{}:
      {==}

def no_links(k: S.Role, +h: M.Yes(quiet(k))) -> {links(k) == False{} : Bool}:
  match k:
    case S.AStove{}:
      {==}
    case S.AnEnd{o}:
      {==}
    case S.ALink{o}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))
    case S.ASlab{}:
      {==}
    case S.AClaw{i}:
      {==}
    case S.AGate{}:
      {==}
    case S.ABare{}:
      {==}
    case S.AStill{}:
      {==}

def no_arms(k: S.Role, +h: M.Yes(quiet(k))) -> {arms(k) == False{} : Bool}:
  match k:
    case S.AStove{}:
      {==}
    case S.AnEnd{o}:
      {==}
    case S.ALink{o}:
      {==}
    case S.ASlab{}:
      {==}
    case S.AClaw{i}:
      not_ore(is_ore(i), h)
    case S.AGate{}:
      {==}
    case S.ABare{}:
      {==}
    case S.AStill{}:
      {==}

# ---- What a change of one block does ----

def four(+a: +List<N.Dish>, +b: +List<N.Tank>, +c: +List<N.Tank>, +d: +List<N.Crane>, +a2: +List<N.Dish>, +b2: +List<N.Tank>, +c2: +List<N.Tank>, +d2: +List<N.Crane>, +e1: {a == a2 : +List<N.Dish>}, +e2: {b == b2 : +List<N.Tank>}, +e3: {c == c2 : +List<N.Tank>}, +e4: {d == d2 : +List<N.Crane>}) ->
    {N.Nums{a, b, c, d} == N.Nums{a2, b2, c2, d2} : N.Nums}:
  %e1 : {N.Nums{a, b, c, d} == N.Nums{_, b2, c2, d2} : N.Nums}
  %e2 : {N.Nums{a, b, c, d} == N.Nums{a, _, c2, d2} : N.Nums}
  %e3 : {N.Nums{a, b, c, d} == N.Nums{a, b, _, d2} : N.Nums}
  %e4 : {N.Nums{a, b, c, d} == N.Nums{a, b, c, _} : N.Nums}
  {==}

def nums_dish(+zs: +List<S.Spot>, +i: Nat, +x: S.Stove, +y: S.Stove, +h: {S.get(zs, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}) -> {nums(S.set(i, S.OnStove{y}, zs)) == N.set_dish(rank(~stoves, S.kinds(zs), i), dish_of(y), nums(zs)) : N.Nums}:
  four(n_stoves(S.set(i, S.OnStove{y}, zs)), n_ends(S.set(i, S.OnStove{y}, zs)), n_links(S.set(i, S.OnStove{y}, zs)), n_arms(S.set(i, S.OnStove{y}, zs)), List.set(&2, N.Dish, n_stoves(zs), rank(~stoves, S.kinds(zs), i), dish_of(y)), n_ends(zs), n_links(zs), n_arms(zs),
    pick_set(~N.Dish, ~stoves, ~v_stove, zs, i, S.OnStove{x}, S.OnStove{y}, h, {==}, {==}),
    pick_past(~N.Tank, ~ends, ~v_end, zs, i, S.OnStove{x}, S.OnStove{y}, h, {==}, {==}),
    pick_past(~N.Tank, ~links, ~v_link, zs, i, S.OnStove{x}, S.OnStove{y}, h, {==}, {==}),
    pick_past(~N.Crane, ~arms, ~v_arm, zs, i, S.OnStove{x}, S.OnStove{y}, h, {==}, {==}))

def nums_end(+zs: +List<S.Spot>, +i: Nat, +x: S.Vat, +y: S.Vat, +h: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}) -> {nums(S.set(i, S.OnEnd{y}, zs)) == N.set_end(rank(~ends, S.kinds(zs), i), tank_of(y), nums(zs)) : N.Nums}:
  four(n_stoves(S.set(i, S.OnEnd{y}, zs)), n_ends(S.set(i, S.OnEnd{y}, zs)), n_links(S.set(i, S.OnEnd{y}, zs)), n_arms(S.set(i, S.OnEnd{y}, zs)), n_stoves(zs), List.set(&2, N.Tank, n_ends(zs), rank(~ends, S.kinds(zs), i), tank_of(y)), n_links(zs), n_arms(zs),
    pick_past(~N.Dish, ~stoves, ~v_stove, zs, i, S.OnEnd{x}, S.OnEnd{y}, h, {==}, {==}),
    pick_set(~N.Tank, ~ends, ~v_end, zs, i, S.OnEnd{x}, S.OnEnd{y}, h, {==}, {==}),
    pick_past(~N.Tank, ~links, ~v_link, zs, i, S.OnEnd{x}, S.OnEnd{y}, h, {==}, {==}),
    pick_past(~N.Crane, ~arms, ~v_arm, zs, i, S.OnEnd{x}, S.OnEnd{y}, h, {==}, {==}))

def nums_link(+zs: +List<S.Spot>, +i: Nat, +x: S.Vat, +y: S.Vat, +h: {S.get(zs, i) == Some{S.OnLink{x}} : Maybe<&2, S.Spot>}) -> {nums(S.set(i, S.OnLink{y}, zs)) == N.set_link(rank(~links, S.kinds(zs), i), tank_of(y), nums(zs)) : N.Nums}:
  four(n_stoves(S.set(i, S.OnLink{y}, zs)), n_ends(S.set(i, S.OnLink{y}, zs)), n_links(S.set(i, S.OnLink{y}, zs)), n_arms(S.set(i, S.OnLink{y}, zs)), n_stoves(zs), n_ends(zs), List.set(&2, N.Tank, n_links(zs), rank(~links, S.kinds(zs), i), tank_of(y)), n_arms(zs),
    pick_past(~N.Dish, ~stoves, ~v_stove, zs, i, S.OnLink{x}, S.OnLink{y}, h, {==}, {==}),
    pick_past(~N.Tank, ~ends, ~v_end, zs, i, S.OnLink{x}, S.OnLink{y}, h, {==}, {==}),
    pick_set(~N.Tank, ~links, ~v_link, zs, i, S.OnLink{x}, S.OnLink{y}, h, {==}, {==}),
    pick_past(~N.Crane, ~arms, ~v_arm, zs, i, S.OnLink{x}, S.OnLink{y}, h, {==}, {==}))

def nums_arm(+zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +y: S.Claw, +h: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +ox: {is_ore(S.c_item(x)) == True{} : Bool}, +oy: {is_ore(S.c_item(y)) == True{} : Bool}) -> {nums(S.set(i, S.OnClaw{y}, zs)) == N.set_crane(rank(~arms, S.kinds(zs), i), crane_of(y), nums(zs)) : N.Nums}:
  four(n_stoves(S.set(i, S.OnClaw{y}, zs)), n_ends(S.set(i, S.OnClaw{y}, zs)), n_links(S.set(i, S.OnClaw{y}, zs)), n_arms(S.set(i, S.OnClaw{y}, zs)), n_stoves(zs), n_ends(zs), n_links(zs), List.set(&2, N.Crane, n_arms(zs), rank(~arms, S.kinds(zs), i), crane_of(y)),
    pick_past(~N.Dish, ~stoves, ~v_stove, zs, i, S.OnClaw{x}, S.OnClaw{y}, h, {==}, {==}),
    pick_past(~N.Tank, ~ends, ~v_end, zs, i, S.OnClaw{x}, S.OnClaw{y}, h, {==}, {==}),
    pick_past(~N.Tank, ~links, ~v_link, zs, i, S.OnClaw{x}, S.OnClaw{y}, h, {==}, {==}),
    pick_set(~N.Crane, ~arms, ~v_arm, zs, i, S.OnClaw{x}, S.OnClaw{y}, h, ox, oy))

def nums_quiet(+zs: +List<S.Spot>, +i: Nat, +s0: S.Spot, +s: S.Spot, +h: {S.get(zs, i) == Some{s0} : Maybe<&2, S.Spot>}, +q0: M.Yes(quiet(S.kind(s0))), +q: M.Yes(quiet(S.kind(s)))) -> {nums(S.set(i, s, zs)) == nums(zs) : N.Nums}:
  four(n_stoves(S.set(i, s, zs)), n_ends(S.set(i, s, zs)), n_links(S.set(i, s, zs)), n_arms(S.set(i, s, zs)), n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs),
    pick_past(~N.Dish, ~stoves, ~v_stove, zs, i, s0, s, h, no_stoves(S.kind(s0), q0), no_stoves(S.kind(s), q)),
    pick_past(~N.Tank, ~ends, ~v_end, zs, i, s0, s, h, no_ends(S.kind(s0), q0), no_ends(S.kind(s), q)),
    pick_past(~N.Tank, ~links, ~v_link, zs, i, s0, s, h, no_links(S.kind(s0), q0), no_links(S.kind(s), q)),
    pick_past(~N.Crane, ~arms, ~v_arm, zs, i, s0, s, h, no_arms(S.kind(s0), q0), no_arms(S.kind(s), q)))

# Flips of the gates don't show.
def flip2_stoves(+y: S.Spot, +r: +List<N.Dish>, +h: {S.AGate{} == S.kind(y) : S.Role}) -> {r == cons_if(~N.Dish, stoves(S.kind(y)), v_stove(y), r) : +List<N.Dish>}:
  %h : {r == cons_if(~N.Dish, stoves(_), v_stove(y), r) : +List<N.Dish>}
  {==}

def flip_stoves(x: S.Spot, y: S.Spot, +r: +List<N.Dish>, +h: S.Same(x, y)) -> {cons_if(~N.Dish, stoves(S.kind(x)), v_stove(x), r) == cons_if(~N.Dish, stoves(S.kind(y)), v_stove(y), r) : +List<N.Dish>}:
  match x:
    case S.OnStove{+x}:
      Equal.cong(S.Spot, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(u)), v_stove(u), r), S.OnStove{x}, y, h)
    case S.OnEnd{+x}:
      Equal.cong(S.Spot, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(u)), v_stove(u), r), S.OnEnd{x}, y, h)
    case S.OnLink{+x}:
      Equal.cong(S.Spot, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(u)), v_stove(u), r), S.OnLink{x}, y, h)
    case S.OnSlab{+x}:
      Equal.cong(S.Spot, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(u)), v_stove(u), r), S.OnSlab{x}, y, h)
    case S.OnClaw{+x}:
      Equal.cong(S.Spot, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(u)), v_stove(u), r), S.OnClaw{x}, y, h)
    case S.OnGate{+f}:
      flip2_stoves(y, r, h)
    case S.OnBare{+nap}:
      Equal.cong(S.Spot, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(u)), v_stove(u), r), S.OnBare{nap}, y, h)
    case S.OnStill{}:
      Equal.cong(S.Spot, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(u)), v_stove(u), r), S.OnStill{}, y, h)

def flat2_stoves(+x: S.Spot, +y: S.Spot, +r: +List<S.Spot>, +q: +List<S.Spot>, h: M.Both(S.Same(x, y), S.Flat(r, q)), more: @u:S.Flat(r, q) -> {n_stoves(r) == n_stoves(q) : +List<N.Dish>}) -> {n_stoves(Con{x, r}) == n_stoves(Con{y, q}) : +List<N.Dish>}:
  (a, b) = h
  Equal.trans(+List<N.Dish>, cons_if(~N.Dish, stoves(S.kind(x)), v_stove(x), n_stoves(r)), cons_if(~N.Dish, stoves(S.kind(y)), v_stove(y), n_stoves(r)), cons_if(~N.Dish, stoves(S.kind(y)), v_stove(y), n_stoves(q)), flip_stoves(x, y, n_stoves(r), a),
    Equal.cong(+List<N.Dish>, +List<N.Dish>, u => cons_if(~N.Dish, stoves(S.kind(y)), v_stove(y), u), n_stoves(r), n_stoves(q), more(b)))

def flat_stoves(zs: +List<S.Spot>, ys: +List<S.Spot>, h: S.Flat(zs, ys)) -> {n_stoves(zs) == n_stoves(ys) : +List<N.Dish>}:
  match zs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+y, +q}:
      Empty.absurd({n_stoves(Nil{}) == n_stoves(Con{y, q}) : +List<N.Dish>}, h)
    case Con{+x, +r} Nil{}:
      Empty.absurd({n_stoves(Con{x, r}) == n_stoves(Nil{}) : +List<N.Dish>}, h)
    case Con{+x, +r} Con{+y, +q}:
      flat2_stoves(x, y, r, q, h, u => flat_stoves(r, q, u))

def flip2_ends(+y: S.Spot, +r: +List<N.Tank>, +h: {S.AGate{} == S.kind(y) : S.Role}) -> {r == cons_if(~N.Tank, ends(S.kind(y)), v_end(y), r) : +List<N.Tank>}:
  %h : {r == cons_if(~N.Tank, ends(_), v_end(y), r) : +List<N.Tank>}
  {==}

def flip_ends(x: S.Spot, y: S.Spot, +r: +List<N.Tank>, +h: S.Same(x, y)) -> {cons_if(~N.Tank, ends(S.kind(x)), v_end(x), r) == cons_if(~N.Tank, ends(S.kind(y)), v_end(y), r) : +List<N.Tank>}:
  match x:
    case S.OnStove{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(u)), v_end(u), r), S.OnStove{x}, y, h)
    case S.OnEnd{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(u)), v_end(u), r), S.OnEnd{x}, y, h)
    case S.OnLink{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(u)), v_end(u), r), S.OnLink{x}, y, h)
    case S.OnSlab{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(u)), v_end(u), r), S.OnSlab{x}, y, h)
    case S.OnClaw{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(u)), v_end(u), r), S.OnClaw{x}, y, h)
    case S.OnGate{+f}:
      flip2_ends(y, r, h)
    case S.OnBare{+nap}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(u)), v_end(u), r), S.OnBare{nap}, y, h)
    case S.OnStill{}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(u)), v_end(u), r), S.OnStill{}, y, h)

def flat2_ends(+x: S.Spot, +y: S.Spot, +r: +List<S.Spot>, +q: +List<S.Spot>, h: M.Both(S.Same(x, y), S.Flat(r, q)), more: @u:S.Flat(r, q) -> {n_ends(r) == n_ends(q) : +List<N.Tank>}) -> {n_ends(Con{x, r}) == n_ends(Con{y, q}) : +List<N.Tank>}:
  (a, b) = h
  Equal.trans(+List<N.Tank>, cons_if(~N.Tank, ends(S.kind(x)), v_end(x), n_ends(r)), cons_if(~N.Tank, ends(S.kind(y)), v_end(y), n_ends(r)), cons_if(~N.Tank, ends(S.kind(y)), v_end(y), n_ends(q)), flip_ends(x, y, n_ends(r), a),
    Equal.cong(+List<N.Tank>, +List<N.Tank>, u => cons_if(~N.Tank, ends(S.kind(y)), v_end(y), u), n_ends(r), n_ends(q), more(b)))

def flat_ends(zs: +List<S.Spot>, ys: +List<S.Spot>, h: S.Flat(zs, ys)) -> {n_ends(zs) == n_ends(ys) : +List<N.Tank>}:
  match zs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+y, +q}:
      Empty.absurd({n_ends(Nil{}) == n_ends(Con{y, q}) : +List<N.Tank>}, h)
    case Con{+x, +r} Nil{}:
      Empty.absurd({n_ends(Con{x, r}) == n_ends(Nil{}) : +List<N.Tank>}, h)
    case Con{+x, +r} Con{+y, +q}:
      flat2_ends(x, y, r, q, h, u => flat_ends(r, q, u))

def flip2_links(+y: S.Spot, +r: +List<N.Tank>, +h: {S.AGate{} == S.kind(y) : S.Role}) -> {r == cons_if(~N.Tank, links(S.kind(y)), v_link(y), r) : +List<N.Tank>}:
  %h : {r == cons_if(~N.Tank, links(_), v_link(y), r) : +List<N.Tank>}
  {==}

def flip_links(x: S.Spot, y: S.Spot, +r: +List<N.Tank>, +h: S.Same(x, y)) -> {cons_if(~N.Tank, links(S.kind(x)), v_link(x), r) == cons_if(~N.Tank, links(S.kind(y)), v_link(y), r) : +List<N.Tank>}:
  match x:
    case S.OnStove{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(u)), v_link(u), r), S.OnStove{x}, y, h)
    case S.OnEnd{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(u)), v_link(u), r), S.OnEnd{x}, y, h)
    case S.OnLink{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(u)), v_link(u), r), S.OnLink{x}, y, h)
    case S.OnSlab{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(u)), v_link(u), r), S.OnSlab{x}, y, h)
    case S.OnClaw{+x}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(u)), v_link(u), r), S.OnClaw{x}, y, h)
    case S.OnGate{+f}:
      flip2_links(y, r, h)
    case S.OnBare{+nap}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(u)), v_link(u), r), S.OnBare{nap}, y, h)
    case S.OnStill{}:
      Equal.cong(S.Spot, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(u)), v_link(u), r), S.OnStill{}, y, h)

def flat2_links(+x: S.Spot, +y: S.Spot, +r: +List<S.Spot>, +q: +List<S.Spot>, h: M.Both(S.Same(x, y), S.Flat(r, q)), more: @u:S.Flat(r, q) -> {n_links(r) == n_links(q) : +List<N.Tank>}) -> {n_links(Con{x, r}) == n_links(Con{y, q}) : +List<N.Tank>}:
  (a, b) = h
  Equal.trans(+List<N.Tank>, cons_if(~N.Tank, links(S.kind(x)), v_link(x), n_links(r)), cons_if(~N.Tank, links(S.kind(y)), v_link(y), n_links(r)), cons_if(~N.Tank, links(S.kind(y)), v_link(y), n_links(q)), flip_links(x, y, n_links(r), a),
    Equal.cong(+List<N.Tank>, +List<N.Tank>, u => cons_if(~N.Tank, links(S.kind(y)), v_link(y), u), n_links(r), n_links(q), more(b)))

def flat_links(zs: +List<S.Spot>, ys: +List<S.Spot>, h: S.Flat(zs, ys)) -> {n_links(zs) == n_links(ys) : +List<N.Tank>}:
  match zs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+y, +q}:
      Empty.absurd({n_links(Nil{}) == n_links(Con{y, q}) : +List<N.Tank>}, h)
    case Con{+x, +r} Nil{}:
      Empty.absurd({n_links(Con{x, r}) == n_links(Nil{}) : +List<N.Tank>}, h)
    case Con{+x, +r} Con{+y, +q}:
      flat2_links(x, y, r, q, h, u => flat_links(r, q, u))

def flip2_arms(+y: S.Spot, +r: +List<N.Crane>, +h: {S.AGate{} == S.kind(y) : S.Role}) -> {r == cons_if(~N.Crane, arms(S.kind(y)), v_arm(y), r) : +List<N.Crane>}:
  %h : {r == cons_if(~N.Crane, arms(_), v_arm(y), r) : +List<N.Crane>}
  {==}

def flip_arms(x: S.Spot, y: S.Spot, +r: +List<N.Crane>, +h: S.Same(x, y)) -> {cons_if(~N.Crane, arms(S.kind(x)), v_arm(x), r) == cons_if(~N.Crane, arms(S.kind(y)), v_arm(y), r) : +List<N.Crane>}:
  match x:
    case S.OnStove{+x}:
      Equal.cong(S.Spot, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(u)), v_arm(u), r), S.OnStove{x}, y, h)
    case S.OnEnd{+x}:
      Equal.cong(S.Spot, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(u)), v_arm(u), r), S.OnEnd{x}, y, h)
    case S.OnLink{+x}:
      Equal.cong(S.Spot, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(u)), v_arm(u), r), S.OnLink{x}, y, h)
    case S.OnSlab{+x}:
      Equal.cong(S.Spot, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(u)), v_arm(u), r), S.OnSlab{x}, y, h)
    case S.OnClaw{+x}:
      Equal.cong(S.Spot, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(u)), v_arm(u), r), S.OnClaw{x}, y, h)
    case S.OnGate{+f}:
      flip2_arms(y, r, h)
    case S.OnBare{+nap}:
      Equal.cong(S.Spot, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(u)), v_arm(u), r), S.OnBare{nap}, y, h)
    case S.OnStill{}:
      Equal.cong(S.Spot, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(u)), v_arm(u), r), S.OnStill{}, y, h)

def flat2_arms(+x: S.Spot, +y: S.Spot, +r: +List<S.Spot>, +q: +List<S.Spot>, h: M.Both(S.Same(x, y), S.Flat(r, q)), more: @u:S.Flat(r, q) -> {n_arms(r) == n_arms(q) : +List<N.Crane>}) -> {n_arms(Con{x, r}) == n_arms(Con{y, q}) : +List<N.Crane>}:
  (a, b) = h
  Equal.trans(+List<N.Crane>, cons_if(~N.Crane, arms(S.kind(x)), v_arm(x), n_arms(r)), cons_if(~N.Crane, arms(S.kind(y)), v_arm(y), n_arms(r)), cons_if(~N.Crane, arms(S.kind(y)), v_arm(y), n_arms(q)), flip_arms(x, y, n_arms(r), a),
    Equal.cong(+List<N.Crane>, +List<N.Crane>, u => cons_if(~N.Crane, arms(S.kind(y)), v_arm(y), u), n_arms(r), n_arms(q), more(b)))

def flat_arms(zs: +List<S.Spot>, ys: +List<S.Spot>, h: S.Flat(zs, ys)) -> {n_arms(zs) == n_arms(ys) : +List<N.Crane>}:
  match zs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+y, +q}:
      Empty.absurd({n_arms(Nil{}) == n_arms(Con{y, q}) : +List<N.Crane>}, h)
    case Con{+x, +r} Nil{}:
      Empty.absurd({n_arms(Con{x, r}) == n_arms(Nil{}) : +List<N.Crane>}, h)
    case Con{+x, +r} Con{+y, +q}:
      flat2_arms(x, y, r, q, h, u => flat_arms(r, q, u))

def nums_flat(+zs: +List<S.Spot>, +ys: +List<S.Spot>, +h: S.Flat(zs, ys)) -> {nums(zs) == nums(ys) : N.Nums}:
  four(n_stoves(zs), n_ends(zs), n_links(zs), n_arms(zs), n_stoves(ys), n_ends(ys), n_links(ys), n_arms(ys), flat_stoves(zs, ys, h), flat_ends(zs, ys, h), flat_links(zs, ys, h), flat_arms(zs, ys, h))

# ---- Read off ----

def or_dish(m: Maybe<&2, N.Dish>) -> N.Dish:
  match m:
    case Some{x}:
      x
    case None{}:
      N.Dish{0n, 0n, 0n, False{}}

def nth_dish(xs: +List<N.Dish>, i: Nat, +y: N.Dish, +h: {List.get(&2, N.Dish, xs, i) == Some{y} : Maybe<&2, N.Dish>}) -> {N.dish(xs, i) == y : N.Dish}:
  match xs i:
    case Nil{} 0n:
      Empty.absurd({N.dish(Nil{}, 0n) == y : N.Dish}, S.none_some(~N.Dish, y, h))
    case Nil{} 1n+j:
      Empty.absurd({N.dish(Nil{}, 1n+j) == y : N.Dish}, S.none_some(~N.Dish, y, h))
    case Con{+x, +r} 0n:
      Equal.cong(Maybe<&2, N.Dish>, N.Dish, m => or_dish(m), Some{x}, Some{y}, h)
    case Con{+x, +r} 1n+j:
      nth_dish(r, j, y, h)

def or_tank(m: Maybe<&2, N.Tank>) -> N.Tank:
  match m:
    case Some{x}:
      x
    case None{}:
      N.Tank{0n, False{}}

def nth_tank(xs: +List<N.Tank>, i: Nat, +y: N.Tank, +h: {List.get(&2, N.Tank, xs, i) == Some{y} : Maybe<&2, N.Tank>}) -> {N.tank(xs, i) == y : N.Tank}:
  match xs i:
    case Nil{} 0n:
      Empty.absurd({N.tank(Nil{}, 0n) == y : N.Tank}, S.none_some(~N.Tank, y, h))
    case Nil{} 1n+j:
      Empty.absurd({N.tank(Nil{}, 1n+j) == y : N.Tank}, S.none_some(~N.Tank, y, h))
    case Con{+x, +r} 0n:
      Equal.cong(Maybe<&2, N.Tank>, N.Tank, m => or_tank(m), Some{x}, Some{y}, h)
    case Con{+x, +r} 1n+j:
      nth_tank(r, j, y, h)

def or_crane(m: Maybe<&2, N.Crane>) -> N.Crane:
  match m:
    case Some{x}:
      x
    case None{}:
      N.Crane{0n, Nil{}, False{}}

def nth_crane(xs: +List<N.Crane>, i: Nat, +y: N.Crane, +h: {List.get(&2, N.Crane, xs, i) == Some{y} : Maybe<&2, N.Crane>}) -> {N.crane(xs, i) == y : N.Crane}:
  match xs i:
    case Nil{} 0n:
      Empty.absurd({N.crane(Nil{}, 0n) == y : N.Crane}, S.none_some(~N.Crane, y, h))
    case Nil{} 1n+j:
      Empty.absurd({N.crane(Nil{}, 1n+j) == y : N.Crane}, S.none_some(~N.Crane, y, h))
    case Con{+x, +r} 0n:
      Equal.cong(Maybe<&2, N.Crane>, N.Crane, m => or_crane(m), Some{x}, Some{y}, h)
    case Con{+x, +r} 1n+j:
      nth_crane(r, j, y, h)

def see_dish(+zs: +List<S.Spot>, +i: Nat, +x: S.Stove, +h: {S.get(zs, i) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}) -> {N.dish(n_stoves(zs), rank(~stoves, S.kinds(zs), i)) == dish_of(x) : N.Dish}:
  nth_dish(n_stoves(zs), rank(~stoves, S.kinds(zs), i), dish_of(x), pick_get(~N.Dish, ~stoves, ~v_stove, zs, i, S.OnStove{x}, h, {==}))

def see_end(+zs: +List<S.Spot>, +i: Nat, +x: S.Vat, +h: {S.get(zs, i) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}) -> {N.tank(n_ends(zs), rank(~ends, S.kinds(zs), i)) == tank_of(x) : N.Tank}:
  nth_tank(n_ends(zs), rank(~ends, S.kinds(zs), i), tank_of(x), pick_get(~N.Tank, ~ends, ~v_end, zs, i, S.OnEnd{x}, h, {==}))

def see_link(+zs: +List<S.Spot>, +i: Nat, +x: S.Vat, +h: {S.get(zs, i) == Some{S.OnLink{x}} : Maybe<&2, S.Spot>}) -> {N.tank(n_links(zs), rank(~links, S.kinds(zs), i)) == tank_of(x) : N.Tank}:
  nth_tank(n_links(zs), rank(~links, S.kinds(zs), i), tank_of(x), pick_get(~N.Tank, ~links, ~v_link, zs, i, S.OnLink{x}, h, {==}))

def see_arm(+zs: +List<S.Spot>, +i: Nat, +x: S.Claw, +h: {S.get(zs, i) == Some{S.OnClaw{x}} : Maybe<&2, S.Spot>}, +ox: {is_ore(S.c_item(x)) == True{} : Bool}) -> {N.crane(n_arms(zs), rank(~arms, S.kinds(zs), i)) == crane_of(x) : N.Crane}:
  nth_crane(n_arms(zs), rank(~arms, S.kinds(zs), i), crane_of(x), pick_get(~N.Crane, ~arms, ~v_arm, zs, i, S.OnClaw{x}, h, ox))
