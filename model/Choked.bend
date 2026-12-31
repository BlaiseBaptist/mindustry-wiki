import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Loads.bend as D
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# ---- What a list's check says of one of its loads ----

def yes_or(a: Bool, -b: Bool, h: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def imp_yes(a: Bool, b: Bool, h: M.Yes(D.imp(a, b)), +e: {a == True{} : Bool}) -> M.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(e))

def Fed_fine(+k: D.Kit, +l: M.Load, +w: U32) -> Data:
  M.Yes(D.steps(D.flow(k), l) && D.fits(D.flow(k), l, w))

def fed_same(+k: D.Kit, +l: M.Load, +w: U32, +m: M.Load, -rest: +List<M.Load>, o: M.Yes(M.same_load(l, m)) | M.Yes(D.holds(rest, l)),
  +a: Fed_fine(k, m, w), ih: M.Yes(D.holds(rest, l)) -> Fed_fine(k, l, w)) -> Fed_fine(k, l, w):
  match o:
    case Inl{+e}:
      %Equal.sym(M.Load, l, m, M.load_sound(l, m, e)) : Fed_fine(k, _, w)
      a
    case Inr{h}:
      ih(h)

def fed_here(ls: +List<M.Load>, +k: D.Kit, +l: M.Load, +w: U32, +h: M.Yes(D.holds(ls, l)), +a: M.Yes(D.fed_shelf(ls, w, D.flow(k)))) -> Fed_fine(k, l, w):
  match ls:
    case Nil{}:
      Empty.absurd(Fed_fine(k, l, w), M.clash(h))
    case Con{+m, +rest}:
      fed_same(k, l, w, m, rest, yes_or(M.same_load(l, m), D.holds(rest, l), h), M.left(D.steps(D.flow(k), m) && D.fits(D.flow(k), m, w), D.fed_shelf(rest, w, D.flow(k)), a),
        g => fed_here(rest, k, l, w, g, M.right(D.steps(D.flow(k), m) && D.fits(D.flow(k), m, w), D.fed_shelf(rest, w, D.flow(k)), a)))

def fed_pick(b: Bool, +ls: +List<M.Load>, +k: D.Kit, +l: M.Load, +w: U32, +v: U32, -rest: List<D.Shelf>, +eb: {D.quick(w, v) == b : Bool}, h: M.Yes(D.pick(b, ls, l, y => D.has(rest, y, w))), +a: M.Yes(D.fed_shelf(ls, v, D.flow(k))),
  ih: M.Yes(D.has(rest, l, w)) -> Fed_fine(k, l, w)) -> Fed_fine(k, l, w):
  match b:
    case True{}:
      fed_here(ls, k, l, w, h, (%Equal.sym(U32, w, v, D.quick_sound(w, v, eb)) : M.Yes(D.fed_shelf(ls, _, D.flow(k))); a))
    case False{}:
      ih(h)

def fed_get(xs: List<D.Shelf>, +k: D.Kit, +l: M.Load, +w: U32, +h: M.Yes(D.has(xs, l, w)), +a: M.Yes(D.fed_fine(xs, D.flow(k)))) -> Fed_fine(k, l, w):
  match xs:
    case Nil{}:
      Empty.absurd(Fed_fine(k, l, w), M.clash(h))
    case Con{D.Shelf{+v, +ls}, rest}:
      fed_pick(D.quick(w, v), ls, k, l, w, v, rest, {==}, h, M.left(D.fed_shelf(ls, v, D.flow(k)), D.fed_fine(rest, D.flow(k)), a),
        g => fed_get(rest, k, l, w, g, M.right(D.fed_shelf(ls, v, D.flow(k)), D.fed_fine(rest, D.flow(k)), a)))

def Rest_fine(+k: D.Kit, +l: M.Load, +w: U32) -> Data:
  M.Yes(D.feeds(D.flow(k), M.open(w, False{}), l, w))

def rest_same(+k: D.Kit, +l: M.Load, +w: U32, +m: M.Load, -rest: +List<M.Load>, o: M.Yes(M.same_load(l, m)) | M.Yes(D.holds(rest, l)),
  +a: Rest_fine(k, m, w), ih: M.Yes(D.holds(rest, l)) -> Rest_fine(k, l, w)) -> Rest_fine(k, l, w):
  match o:
    case Inl{+e}:
      %Equal.sym(M.Load, l, m, M.load_sound(l, m, e)) : Rest_fine(k, _, w)
      a
    case Inr{h}:
      ih(h)

def rest_here(ls: +List<M.Load>, +k: D.Kit, +l: M.Load, +w: U32, +h: M.Yes(D.holds(ls, l)), +a: M.Yes(D.rest_shelf(ls, w, D.flow(k)))) -> Rest_fine(k, l, w):
  match ls:
    case Nil{}:
      Empty.absurd(Rest_fine(k, l, w), M.clash(h))
    case Con{+m, +rest}:
      rest_same(k, l, w, m, rest, yes_or(M.same_load(l, m), D.holds(rest, l), h), M.left(D.feeds(D.flow(k), M.open(w, False{}), m, w), D.rest_shelf(rest, w, D.flow(k)), a),
        g => rest_here(rest, k, l, w, g, M.right(D.feeds(D.flow(k), M.open(w, False{}), m, w), D.rest_shelf(rest, w, D.flow(k)), a)))

def rest_pick(b: Bool, +ls: +List<M.Load>, +k: D.Kit, +l: M.Load, +w: U32, +v: U32, -rest: List<D.Shelf>, +eb: {D.quick(w, v) == b : Bool}, h: M.Yes(D.pick(b, ls, l, y => D.has(rest, y, w))), +a: M.Yes(D.rest_shelf(ls, v, D.flow(k))),
  ih: M.Yes(D.has(rest, l, w)) -> Rest_fine(k, l, w)) -> Rest_fine(k, l, w):
  match b:
    case True{}:
      rest_here(ls, k, l, w, h, (%Equal.sym(U32, w, v, D.quick_sound(w, v, eb)) : M.Yes(D.rest_shelf(ls, _, D.flow(k))); a))
    case False{}:
      ih(h)

def rest_get(xs: List<D.Shelf>, +k: D.Kit, +l: M.Load, +w: U32, +h: M.Yes(D.has(xs, l, w)), +a: M.Yes(D.rest_fine(xs, D.flow(k)))) -> Rest_fine(k, l, w):
  match xs:
    case Nil{}:
      Empty.absurd(Rest_fine(k, l, w), M.clash(h))
    case Con{D.Shelf{+v, +ls}, rest}:
      rest_pick(D.quick(w, v), ls, k, l, w, v, rest, {==}, h, M.left(D.rest_shelf(ls, v, D.flow(k)), D.rest_fine(rest, D.flow(k)), a),
        g => rest_get(rest, k, l, w, g, M.right(D.rest_shelf(ls, v, D.flow(k)), D.rest_fine(rest, D.flow(k)), a)))

def Moved_fine(+k: D.Kit, +l: M.Load, +w: U32) -> Data:
  M.Yes(D.early_of(D.flow(k)) || D.shut(w))

def moved_same(+k: D.Kit, +l: M.Load, +w: U32, +m: M.Load, -rest: +List<M.Load>, o: M.Yes(M.same_load(l, m)) | M.Yes(D.holds(rest, l)),
  +a: Moved_fine(k, m, w), ih: M.Yes(D.holds(rest, l)) -> Moved_fine(k, l, w)) -> Moved_fine(k, l, w):
  match o:
    case Inl{+e}:
      %Equal.sym(M.Load, l, m, M.load_sound(l, m, e)) : Moved_fine(k, _, w)
      a
    case Inr{h}:
      ih(h)

def moved_here(ls: +List<M.Load>, +k: D.Kit, +l: M.Load, +w: U32, +h: M.Yes(D.holds(ls, l)), +a: M.Yes(D.moved_shelf(ls, w, D.flow(k)))) -> Moved_fine(k, l, w):
  match ls:
    case Nil{}:
      Empty.absurd(Moved_fine(k, l, w), M.clash(h))
    case Con{+m, +rest}:
      moved_same(k, l, w, m, rest, yes_or(M.same_load(l, m), D.holds(rest, l), h), M.left(D.early_of(D.flow(k)) || D.shut(w), D.moved_shelf(rest, w, D.flow(k)), a),
        g => moved_here(rest, k, l, w, g, M.right(D.early_of(D.flow(k)) || D.shut(w), D.moved_shelf(rest, w, D.flow(k)), a)))

def moved_pick(b: Bool, +ls: +List<M.Load>, +k: D.Kit, +l: M.Load, +w: U32, +v: U32, -rest: List<D.Shelf>, +eb: {D.quick(w, v) == b : Bool}, h: M.Yes(D.pick(b, ls, l, y => D.has(rest, y, w))), +a: M.Yes(D.moved_shelf(ls, v, D.flow(k))),
  ih: M.Yes(D.has(rest, l, w)) -> Moved_fine(k, l, w)) -> Moved_fine(k, l, w):
  match b:
    case True{}:
      moved_here(ls, k, l, w, h, (%Equal.sym(U32, w, v, D.quick_sound(w, v, eb)) : M.Yes(D.moved_shelf(ls, _, D.flow(k))); a))
    case False{}:
      ih(h)

def moved_get(xs: List<D.Shelf>, +k: D.Kit, +l: M.Load, +w: U32, +h: M.Yes(D.has(xs, l, w)), +a: M.Yes(D.moved_fine(xs, D.flow(k)))) -> Moved_fine(k, l, w):
  match xs:
    case Nil{}:
      Empty.absurd(Moved_fine(k, l, w), M.clash(h))
    case Con{D.Shelf{+v, +ls}, rest}:
      moved_pick(D.quick(w, v), ls, k, l, w, v, rest, {==}, h, M.left(D.moved_shelf(ls, v, D.flow(k)), D.moved_fine(rest, D.flow(k)), a),
        g => moved_get(rest, k, l, w, g, M.right(D.moved_shelf(ls, v, D.flow(k)), D.moved_fine(rest, D.flow(k)), a)))


# ---- What each block of the site does ----

# Carries: the belt that feeds the smelter. Side: a belt that points into its
# side. Starved: the smelter. Idle: a belt that stays empty, or a block that
# does nothing.
type Role is Data:
  Carries{}
  Side{}
  Starved{}
  Idle{}

# The belt's place in a tick: before the inlets, after them, after its update.
type Phase is Data:
  Before{}
  Loaded{}
  Gone{}

def list_at(+k: D.Kit, p: Phase) -> List<D.Shelf>:
  match p:
    case Before{}:
      D.rests_of(D.flow(k))
    case Loaded{}:
      D.fed_of(D.flow(k))
    case Gone{}:
      D.moved_of(D.flow(k))

def belt_ok(+k: D.Kit, +p: Phase, c: B.Cell) -> Bool:
  match c:
    case B.Belt{load, low, nap}:
      Nat.is_eq(nap, 0n) && D.has(list_at(k, p), load, low)
    case o:
      False{}

# The item that never comes hasn't come, and there is no silicon.
def missing(item: M.Item, coal: Nat, sand: Nat) -> Bool:
  match item:
    case M.Coal{}:
      Nat.is_eq(sand, 0n)
    case M.Sand{}:
      Nat.is_eq(coal, 0n)
    case M.Silicon{}:
      False{}

def oven_ok(+k: D.Kit, c: B.Cell) -> Bool:
  match c:
    case B.Smelt{coal, sand, made, progress, turn}:
      Nat.is_eq(made, 0n) && missing(D.item_of(D.flow(k)), coal, sand)
    case o:
      False{}

def no_load(l: M.Load) -> Bool:
  match l:
    case M.Empty{}:
      True{}
    case o:
      False{}

def idle_ok(c: B.Cell) -> Bool:
  match c:
    case B.Belt{load, low, nap}:
      no_load(load)
    case B.Smelt{coal, sand, made, progress, turn}:
      False{}
    case o:
      True{}

def spot(+k: D.Kit, +p: Phase, r: Role, c: B.Cell) -> Bool:
  match r:
    case Carries{}:
      belt_ok(k, p, c)
    case Side{}:
      True{}
    case Starved{}:
      oven_ok(k, c)
    case Idle{}:
      idle_ok(c)

def spots(ro: +List<Role>, cs: +List<B.Cell>, +k: D.Kit, +p: Phase) -> Bool:
  match ro cs:
    case Nil{} Nil{}:
      True{}
    case Con{r, rs} Con{c, ds}:
      spot(k, p, r, c) && spots(rs, ds, k, p)
    case _ _:
      False{}

def role(ro: +List<Role>, i: Nat) -> Maybe<&2, Role>:
  List.get(&2, Role, ro, i)

def is_belt(r: Maybe<&2, Role>) -> Bool:
  match r:
    case Some{Carries{}}:
      True{}
    case o:
      False{}

def belts(+ro: +List<Role>, ks: +List<Nat>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{i, rest}:
      Nat.add(M.ones(is_belt(role(ro, i))), belts(ro, rest))

# How many of the blocks carry.
def carriers(ro: +List<Role>) -> Nat:
  match ro:
    case Nil{}:
      0n
    case Con{r, rest}:
      Nat.add(M.ones(is_belt(Some{r})), carriers(rest))

# ---- Getting and setting ----

# A cell and its role.
def At(+k: D.Kit, +p: Phase, r: Maybe<&2, Role>, c: Maybe<&2, B.Cell>) -> Data:
  match r c:
    case Some{r} Some{c}:
      M.Yes(spot(k, p, r, c))
    case None{} None{}:
      Unit
    case _ _:
      Empty

def at_get(ro: +List<Role>, cs: +List<B.Cell>, i: Nat, +k: D.Kit, +p: Phase, +h: M.Yes(spots(ro, cs, k, p))) ->
    At(k, p, role(ro, i), List.get(&2, B.Cell, cs, i)):
  match ro cs i:
    case Nil{} Nil{} i:
      Unit{}
    case Nil{} Con{c, ds} i:
      Empty.absurd(At(k, p, role(Nil{}, i), List.get(&2, B.Cell, c <> ds, i)), M.clash(h))
    case Con{r, rs} Nil{} i:
      Empty.absurd(At(k, p, role(r <> rs, i), List.get(&2, B.Cell, Nil{}, i)), M.clash(h))
    case Con{+r, +rs} Con{+c, +ds} 0n:
      M.left(spot(k, p, r, c), spots(rs, ds, k, p), h)
    case Con{+r, +rs} Con{+c, +ds} 1n+j:
      at_get(rs, ds, j, k, p, M.right(spot(k, p, r, c), spots(rs, ds, k, p), h))

def at_set(ro: +List<Role>, cs: +List<B.Cell>, i: Nat, +c: B.Cell, +k: D.Kit, +p: Phase, +h: M.Yes(spots(ro, cs, k, p)),
  +n: At(k, p, role(ro, i), Some{c})) -> M.Yes(spots(ro, List.set(&2, B.Cell, cs, i, c), k, p)):
  match ro cs i:
    case Nil{} Nil{} i:
      {==}
    case Nil{} Con{d, ds} i:
      Empty.absurd(M.Yes(spots(Nil{}, List.set(&2, B.Cell, d <> ds, i, c), k, p)), M.clash(h))
    case Con{r, rs} Nil{} i:
      Empty.absurd(M.Yes(spots(r <> rs, List.set(&2, B.Cell, Nil{}, i, c), k, p)), M.clash(h))
    case Con{+r, +rs} Con{+d, +ds} 0n:
      M.joined(spot(k, p, r, c), spots(rs, ds, k, p), n, M.right(spot(k, p, r, d), spots(rs, ds, k, p), h))
    case Con{+r, +rs} Con{+d, +ds} 1n+j:
      M.joined(spot(k, p, r, d), spots(rs, List.set(&2, B.Cell, ds, j, c), k, p), M.left(spot(k, p, r, d), spots(rs, ds, k, p), h),
        at_set(rs, ds, j, c, k, p, M.right(spot(k, p, r, d), spots(rs, ds, k, p), h), n))

# With no carrying belt, the phase doesn't matter.
def spot_any(r: Role, +c: B.Cell, +k: D.Kit, +p: Phase, +q: Phase, +no: M.No(is_belt(Some{r})), +h: M.Yes(spot(k, p, r, c))) -> M.Yes(spot(k, q, r, c)):
  match r:
    case Carries{}:
      Empty.absurd(M.Yes(spot(k, q, Carries{}, c)), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case Side{}:
      h
    case Starved{}:
      h
    case Idle{}:
      h

def none_head(b: Bool, +n: Nat, h: {Nat.add(M.ones(b), n) == 0n : Nat}) -> M.Both(M.No(b), {n == 0n : Nat}):
  match b:
    case True{}:
      Empty.absurd(M.Both(M.No(True{}), {n == 0n : Nat}), A.succ_zero(n, h))
    case False{}:
      ({==}, h)

def spots_any(ro: +List<Role>, cs: +List<B.Cell>, +k: D.Kit, +p: Phase, +q: Phase, +no: {carriers(ro) == 0n : Nat}, +h: M.Yes(spots(ro, cs, k, p))) ->
    M.Yes(spots(ro, cs, k, q)):
  match ro cs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{c, ds}:
      Empty.absurd(M.Yes(spots(Nil{}, c <> ds, k, q)), M.clash(h))
    case Con{r, rs} Nil{}:
      Empty.absurd(M.Yes(spots(r <> rs, Nil{}, k, q)), M.clash(h))
    case Con{+r, +rs} Con{+c, +ds}:
      +u = {none_head(is_belt(Some{r}), carriers(rs), no) : M.Both(M.No(is_belt(Some{r})), {carriers(rs) == 0n : Nat})}
      +a = {M.fst(M.No(is_belt(Some{r})), {carriers(rs) == 0n : Nat}, u) : M.No(is_belt(Some{r}))}
      +b = {M.snd(M.No(is_belt(Some{r})), {carriers(rs) == 0n : Nat}, u) : {carriers(rs) == 0n : Nat}}
      M.joined(spot(k, q, r, c), spots(rs, ds, k, q), spot_any(r, c, k, p, q, a, M.left(spot(k, p, r, c), spots(rs, ds, k, p), h)),
        spots_any(rs, ds, k, p, q, b, M.right(spot(k, p, r, c), spots(rs, ds, k, p), h)))

# A list has one carrying belt at most.
def le_none(n: Nat, h: M.Yes(Nat.is_le(1n+n, 1n))) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      Empty.absurd({1n+m == 0n : Nat}, M.clash(h))

def tail_le(b: Bool, +n: Nat, h: M.Yes(Nat.is_le(Nat.add(M.ones(b), n), 1n))) -> M.Yes(Nat.is_le(n, 1n)):
  match b:
    case True{}:
      %Equal.sym(Nat, n, 0n, le_none(n, h)) : M.Yes(Nat.is_le(_, 1n))
      {==}
    case False{}:
      h

def carries_some(rs: +List<Role>, i: Nat, +e: M.Yes(is_belt(role(rs, i))), no: {carriers(rs) == 0n : Nat}) -> Empty:
  match rs i:
    case Nil{} i:
      M.clash(e)
    case Con{Carries{}, rest} 0n:
      A.succ_zero(carriers(rest), no)
    case Con{Side{}, rest} 0n:
      M.clash(e)
    case Con{Starved{}, rest} 0n:
      M.clash(e)
    case Con{Idle{}, rest} 0n:
      M.clash(e)
    case Con{+r, +rest} 1n+j:
      carries_some(rest, j, e, M.snd(M.No(is_belt(Some{r})), {carriers(rest) == 0n : Nat}, none_head(is_belt(Some{r}), carriers(rest), no)))

# Before the place of the belt there is no other.
def head_plain(r: Role, +rs: +List<Role>, +j: Nat, +e: M.Yes(is_belt(role(rs, j))), +one: M.Yes(Nat.is_le(carriers(r <> rs), 1n))) -> M.No(is_belt(Some{r})):
  match r:
    case Carries{}:
      Empty.absurd(M.No(True{}), carries_some(rs, j, e, le_none(carriers(rs), one)))
    case Side{}:
      {==}
    case Starved{}:
      {==}
    case Idle{}:
      {==}

def belt_role(r: Role, +c: B.Cell, +k: D.Kit, +p: Phase, +e: M.Yes(is_belt(Some{r})), +h: M.Yes(belt_ok(k, p, c))) -> M.Yes(spot(k, p, r, c)):
  match r:
    case Carries{}:
      h
    case Side{}:
      {==}
    case Starved{}:
      Empty.absurd(M.Yes(spot(k, p, Starved{}, c)), M.clash(e))
    case Idle{}:
      Empty.absurd(M.Yes(spot(k, p, Idle{}, c)), M.clash(e))

def head_none(r: Role, +rs: +List<Role>, +e: M.Yes(is_belt(Some{r})), one: M.Yes(Nat.is_le(carriers(r <> rs), 1n))) -> {carriers(rs) == 0n : Nat}:
  match r:
    case Carries{}:
      le_none(carriers(rs), one)
    case Side{}:
      Empty.absurd({carriers(rs) == 0n : Nat}, M.clash(e))
    case Starved{}:
      Empty.absurd({carriers(rs) == 0n : Nat}, M.clash(e))
    case Idle{}:
      Empty.absurd({carriers(rs) == 0n : Nat}, M.clash(e))

# The belt goes from one phase to the next.
def turn_set(ro: +List<Role>, cs: +List<B.Cell>, i: Nat, +c: B.Cell, +k: D.Kit, +p: Phase, +q: Phase, +one: M.Yes(Nat.is_le(carriers(ro), 1n)),
  +e: M.Yes(is_belt(role(ro, i))), +h: M.Yes(spots(ro, cs, k, p)), +n: M.Yes(belt_ok(k, q, c))) -> M.Yes(spots(ro, List.set(&2, B.Cell, cs, i, c), k, q)):
  match ro cs i:
    case Nil{} cs i:
      Empty.absurd(M.Yes(spots(Nil{}, List.set(&2, B.Cell, cs, i, c), k, q)), M.clash(e))
    case Con{r, rs} Nil{} i:
      Empty.absurd(M.Yes(spots(r <> rs, List.set(&2, B.Cell, Nil{}, i, c), k, q)), M.clash(h))
    case Con{+r, +rs} Con{+d, +ds} 0n:
      M.joined(spot(k, q, r, c), spots(rs, ds, k, q), belt_role(r, c, k, q, e, n),
        spots_any(rs, ds, k, p, q, head_none(r, rs, e, one), M.right(spot(k, p, r, d), spots(rs, ds, k, p), h)))
    case Con{+r, +rs} Con{+d, +ds} 1n++j:
      M.joined(spot(k, q, r, d), spots(rs, List.set(&2, B.Cell, ds, j, c), k, q),
        spot_any(r, d, k, p, q, head_plain(r, rs, j, e, one), M.left(spot(k, p, r, d), spots(rs, ds, k, p), h)),
        turn_set(rs, ds, j, c, k, p, q, tail_le(is_belt(Some{r}), carriers(rs), one), e, M.right(spot(k, p, r, d), spots(rs, ds, k, p), h), n))

# ---- The work of a tick ----

# m, n: how often the carrying belt stands in what is to do and in what is done.
def Fine(+ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, w: B.Work) -> Data:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      M.Both(M.Yes(spots(ro, cells, k, p)), M.Both({belts(ro, todo) == m : Nat}, M.Both({belts(ro, done) == n : Nat}, {sold == 0n : Nat})))

def Maybe_fine(+ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, r: Maybe<&2, B.Work>) -> Data:
  match r:
    case None{}:
      Unit
    case Some{w}:
      Fine(ro, k, p, m, n, w)

def cells_fine(w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, h: Fine(ro, k, p, m, n, w)) -> M.Yes(spots(ro, B.cells_of(w), k, p)):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      (a, b) = h
      a

def belts_last(+ro: +List<Role>, ks: +List<Nat>, +i: Nat, +no: M.No(is_belt(role(ro, i)))) -> {belts(ro, List.append(&2, Nat, ks, [i])) == belts(ro, ks) : Nat}:
  match ks:
    case Nil{}:
      %Equal.sym(Bool, is_belt(role(ro, i)), False{}, no) : {Nat.add(M.ones(_), 0n) == 0n : Nat}
      {==}
    case Con{+j, +rest}:
      %Equal.sym(Nat, belts(ro, List.append(&2, Nat, rest, [i])), belts(ro, rest), belts_last(ro, rest, i, no)) :
        {Nat.add(M.ones(is_belt(role(ro, j))), _) == Nat.add(M.ones(is_belt(role(ro, j))), belts(ro, rest)) : Nat}
      {==}

def belts_wake(+ro: +List<Role>, woke: Bool, +ks: +List<Nat>, +i: Nat, +no: M.No(is_belt(role(ro, i)))) -> {belts(ro, M.wake(woke, i, ks)) == belts(ro, ks) : Nat}:
  match woke:
    case True{}:
      belts_last(ro, ks, i, no)
    case False{}:
      {==}

# Block i, not the carrying belt, gets a cell that suits it.
def put_fine(w: B.Work, +i: Nat, +c: B.Cell, +woke: Bool, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +no: M.No(is_belt(role(ro, i))),
  +a: At(k, p, role(ro, i), Some{c}), h: Fine(ro, k, p, m, n, w)) -> Fine(ro, k, p, m, n, B.put(i, c, woke, w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      (x, y) = h
      (z, u) = y
      (at_set(ro, cells, i, c, k, p, x, a), (Equal.trans(Nat, belts(ro, M.wake(woke, i, todo)), belts(ro, todo), m, belts_wake(ro, woke, todo, i, no), z), u))

# ---- One item handed over ----

def when_ok(ok: Bool, w: B.Work) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

# Blocks.give with the block and its cell looked up.
def given(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> Maybe<&2, B.Work>:
  when_ok(B.accepts(3n, parts, B.cells_of(w), to, part, cell, dir, f, item), B.hand(3n, parts, t, to, part, cell, dir, f, item, w))

def sent_is(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) ->
    {when_ok(ok, B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)) == B.sent(ok, parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def give_is(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) ->
    {given(B.part_at(parts, to), B.cell_at(B.cells_of(w), to), parts, t, to, dir, f, item, w) == B.give(parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  sent_is(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w)

# What is stored if the block has a new cell for the item.
def after_take(got: Maybe<&2, B.Cell>, woke: Bool, +i: Nat, w: B.Work) -> Maybe<&2, B.Work>:
  match got:
    case None{}:
      None{}
    case Some{c}:
      Some{B.put(i, c, woke, w)}

def take_is(got: Maybe<&2, B.Cell>, +woke: Bool, +i: Nat, +w: B.Work) ->
    {after_take(got, woke, i, w) == when_ok(B.taken(got), B.stored(got, woke, Some{i}, w)) : Maybe<&2, B.Work>}:
  match got:
    case None{}:
      {==}
    case Some{c}:
      {==}

def Maybe_at(+k: D.Kit, +p: Phase, +r: Maybe<&2, Role>, got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{c}:
      At(k, p, r, Some{c})

def after_fine(got: Maybe<&2, B.Cell>, +woke: Bool, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +no: M.No(is_belt(role(ro, i))),
  a: Maybe_at(k, p, role(ro, i), got), h: Fine(ro, k, p, m, n, w)) -> Maybe_fine(ro, k, p, m, n, after_take(got, woke, i, w)):
  match got:
    case None{}:
      Unit{}
    case Some{+c}:
      put_fine(w, i, c, woke, ro, k, p, m, n, no, a, h)


# ---- What each block has to be ----

def role_of(+ro: +List<Role>, i: Maybe<&2, Nat>) -> Maybe<&2, Role>:
  match i:
    case None{}:
      None{}
    case Some{j}:
      role(ro, j)

def is_oven(r: Maybe<&2, Role>) -> Bool:
  match r:
    case Some{Starved{}}:
      True{}
    case o:
      False{}

def is_side(r: Maybe<&2, Role>) -> Bool:
  match r:
    case Some{Side{}}:
      True{}
    case o:
      False{}

# An item that moves this way comes to a belt from its side or head-on.
def sideways(e: M.Exit) -> Bool:
  match e:
    case M.Into{k, side}:
      side
    case o:
      True{}

def carrier_part(+ro: +List<Role>, +k: D.Kit, p: B.Part) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      U32.is_eq(speed, D.speed_of(D.flow(k))) && (B.same_rot(rot, D.rot_of(k)) && (Bool.not(aligned) && is_oven(role_of(ro, front))))
    case o:
      False{}

def side_part(+ro: +List<Role>, +k: D.Kit, p: B.Part) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      is_belt(role_of(ro, front)) && (Bool.not(D.early_of(D.flow(k))) && sideways(M.meet(0n, rot, D.rot_of(k))))
    case o:
      False{}

def oven_part(p: B.Part) -> Bool:
  match p:
    case B.Oven{powered, gain, full, near}:
      True{}
    case o:
      False{}

def idle_part(p: B.Part) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      True{}
    case B.Sink{}:
      True{}
    case B.Fixed{}:
      True{}
    case o:
      False{}

def part_ok(+ro: +List<Role>, +k: D.Kit, r: Role, p: B.Part) -> Bool:
  match r:
    case Carries{}:
      carrier_part(ro, k, p)
    case Side{}:
      side_part(ro, k, p)
    case Starved{}:
      oven_part(p)
    case Idle{}:
      idle_part(p)

def parts_ok(rs: +List<Role>, ps: +List<B.Part>, +ro: +List<Role>, +k: D.Kit) -> Bool:
  match rs ps:
    case Nil{} Nil{}:
      True{}
    case Con{r, rest} Con{p, more}:
      part_ok(ro, k, r, p) && parts_ok(rest, more, ro, k)
    case _ _:
      False{}

def Suits(+ro: +List<Role>, +k: D.Kit, r: Maybe<&2, Role>, p: Maybe<&2, B.Part>) -> Data:
  match r p:
    case Some{r} Some{p}:
      M.Yes(part_ok(ro, k, r, p))
    case None{} None{}:
      Unit
    case _ _:
      Empty

def part_get(rs: +List<Role>, ps: +List<B.Part>, i: Nat, +ro: +List<Role>, +k: D.Kit, +h: M.Yes(parts_ok(rs, ps, ro, k))) ->
    Suits(ro, k, role(rs, i), List.get(&2, B.Part, ps, i)):
  match rs ps i:
    case Nil{} Nil{} i:
      Unit{}
    case Nil{} Con{c, ds} i:
      Empty.absurd(Suits(ro, k, role(Nil{}, i), List.get(&2, B.Part, c <> ds, i)), M.clash(h))
    case Con{r, rest} Nil{} i:
      Empty.absurd(Suits(ro, k, role(r <> rest, i), List.get(&2, B.Part, Nil{}, i)), M.clash(h))
    case Con{+r, +rest} Con{+p, +more} 0n:
      M.left(part_ok(ro, k, r, p), parts_ok(rest, more, ro, k), h)
    case Con{+r, +rest} Con{+p, +more} 1n+j:
      part_get(rest, more, j, ro, k, M.right(part_ok(ro, k, r, p), parts_ok(rest, more, ro, k), h))

# ---- To the smelter ----

def oven_got(b: Bool, +c: B.Cell, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +no: M.No(is_belt(role(ro, i))),
  +a: At(k, p, role(ro, i), Some{c}), h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, when_ok(B.taken(B.guard(b, c)), B.stored(B.guard(b, c), False{}, Some{i}, w))):
  match b:
    case True{}:
      put_fine(w, i, c, False{}, ro, k, p, m, n, no, a, h)
    case False{}:
      Unit{}

def oven_no(r: Maybe<&2, Role>, +e: M.Yes(is_oven(r))) -> M.No(is_belt(r)):
  match r:
    case None{}:
      {==}
    case Some{Carries{}}:
      Empty.absurd(M.No(True{}), M.clash(e))
    case Some{Side{}}:
      {==}
    case Some{Starved{}}:
      {==}
    case Some{Idle{}}:
      {==}

def oven_at(r: Maybe<&2, Role>, +c: B.Cell, +k: D.Kit, +p: Phase, +e: M.Yes(is_oven(r)), +h: M.Yes(oven_ok(k, c))) -> At(k, p, r, Some{c}):
  match r:
    case None{}:
      Empty.absurd(At(k, p, None{}, Some{c}), M.clash(e))
    case Some{Carries{}}:
      Empty.absurd(At(k, p, Some{Carries{}}, Some{c}), M.clash(e))
    case Some{Side{}}:
      {==}
    case Some{Starved{}}:
      h
    case Some{Idle{}}:
      Empty.absurd(At(k, p, Some{Idle{}}, Some{c}), M.clash(e))

def at_oven(r: Maybe<&2, Role>, c: B.Cell, +k: D.Kit, +p: Phase, +e: M.Yes(is_oven(r)), +h: At(k, p, r, Some{c})) -> M.Yes(oven_ok(k, c)):
  match r:
    case None{}:
      Empty.absurd(M.Yes(oven_ok(k, c)), M.clash(e))
    case Some{Carries{}}:
      Empty.absurd(M.Yes(oven_ok(k, c)), M.clash(e))
    case Some{Side{}}:
      Empty.absurd(M.Yes(oven_ok(k, c)), M.clash(e))
    case Some{Starved{}}:
      h
    case Some{Idle{}}:
      Empty.absurd(M.Yes(oven_ok(k, c)), M.clash(e))

def more_coal(+item: M.Item, it: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +e: M.Yes(M.same_item(M.Coal{}, it)), +h: M.Yes(Nat.is_eq(made, 0n) && missing(it, coal, sand))) ->
    M.Yes(Nat.is_eq(made, 0n) && missing(it, 1n+coal, sand)):
  match it:
    case M.Coal{}:
      h
    case M.Sand{}:
      Empty.absurd(M.Yes(Nat.is_eq(made, 0n) && missing(M.Sand{}, 1n+coal, sand)), M.clash(e))
    case M.Silicon{}:
      Empty.absurd(M.Yes(Nat.is_eq(made, 0n) && missing(M.Silicon{}, 1n+coal, sand)), M.clash(e))

def more_sand(+item: M.Item, it: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +e: M.Yes(M.same_item(M.Sand{}, it)), +h: M.Yes(Nat.is_eq(made, 0n) && missing(it, coal, sand))) ->
    M.Yes(Nat.is_eq(made, 0n) && missing(it, coal, 1n+sand)):
  match it:
    case M.Sand{}:
      h
    case M.Coal{}:
      Empty.absurd(M.Yes(Nat.is_eq(made, 0n) && missing(M.Coal{}, coal, 1n+sand)), M.clash(e))
    case M.Silicon{}:
      Empty.absurd(M.Yes(Nat.is_eq(made, 0n) && missing(M.Silicon{}, coal, 1n+sand)), M.clash(e))

def oven_cell(cell: Maybe<&2, B.Cell>, item: M.Item, +po: Bool, +ga: U32, +fu: U32, +ne: +List<B.Way>, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +w: B.Work,
  +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +e: M.Yes(is_oven(role(ro, i))), +s: M.Yes(M.same_item(item, D.item_of(D.flow(k)))), +a: At(k, p, role(ro, i), cell), h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, given(Some{B.Oven{po, ga, fu, ne}}, cell, parts, t, Some{i}, dir, f, item, w)):
  match cell item:
    case None{} item:
      Unit{}
    case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}} M.Coal{}:
      +c = {B.Smelt{1n+coal, sand, made, progress, turn} : B.Cell}
      oven_got(Nat.is_lt(coal, 10n), c, i, w, ro, k, p, m, n, oven_no(role(ro, i), e),
        oven_at(role(ro, i), c, k, p, e, more_coal(M.Coal{}, D.item_of(D.flow(k)), coal, sand, made, s, at_oven(role(ro, i), B.Smelt{coal, sand, made, progress, turn}, k, p, e, a))), h)
    case Some{B.Smelt{+coal, +sand, +made, +progress, +turn}} M.Sand{}:
      +c = {B.Smelt{coal, 1n+sand, made, progress, turn} : B.Cell}
      oven_got(Nat.is_lt(sand, 10n), c, i, w, ro, k, p, m, n, oven_no(role(ro, i), e),
        oven_at(role(ro, i), c, k, p, e, more_sand(M.Coal{}, D.item_of(D.flow(k)), coal, sand, made, s, at_oven(role(ro, i), B.Smelt{coal, sand, made, progress, turn}, k, p, e, a))), h)
    case Some{B.Smelt{coal, sand, made, progress, turn}} M.Silicon{}:
      Unit{}
    case Some{B.Belt{+z0, +z1, +z2}} item:
      Unit{}
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} item:
      Unit{}
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} item:
      Unit{}
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} item:
      Unit{}
    case Some{B.Flips{+z0, +z1, +z2, +z3}} item:
      Unit{}
    case Some{B.Lift{+z0, +z1, +z2}} item:
      Unit{}
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} item:
      Unit{}
    case Some{B.Still{}} item:
      Unit{}

def oven_given(+cell: Maybe<&2, B.Cell>, +item: M.Item, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +w: B.Work,
  +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, r: Maybe<&2, Role>, part: Maybe<&2, B.Part>, +er: {r == role(ro, i) : Maybe<&2, Role>}, +e: M.Yes(is_oven(r)), +s: M.Yes(M.same_item(item, D.item_of(D.flow(k)))),
  +su: Suits(ro, k, r, part), +a: At(k, p, role(ro, i), cell), h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, given(part, cell, parts, t, Some{i}, dir, f, item, w)):
  match r part:
    case Some{Starved{}} Some{B.Oven{+po, +ga, +fu, +ne}}:
      oven_cell(cell, item, po, ga, fu, ne, i, parts, t, dir, f, w, ro, k, p, m, n, (%er : M.Yes(is_oven(_)); {==}), s, a, h)
    case Some{Starved{}} Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Track{z0, z1, z2, z3, z4}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Hub{+z0}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Hub{z0}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Cross{+z0}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Cross{z0}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Span{z0, z1, z2, z3, z4}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Gate{+z0, +z1, +z2}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Gate{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Lifter{+z0, +z1, +z2}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Lifter{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Stack{+z0, +z1, +z2}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Stack{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Sink{}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Sink{}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} Some{B.Fixed{}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Fixed{}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Starved{}} None{}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(None{}, cell, parts, t, Some{i}, dir, f, item, w)), su)
    case None{} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))
    case Some{Carries{}} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))
    case Some{Side{}} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))
    case Some{Idle{}} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))

# The belt hands its item to the smelter, which takes it or doesn't.
def to_oven(to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, to))), +s: M.Yes(M.same_item(item, D.item_of(D.flow(k)))), +h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, B.give(parts, t, to, dir, f, item, w)):
  match to:
    case None{}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, B.give(parts, t, None{}, dir, f, item, w)), M.clash(e))
    case Some{+i}:
      %give_is(parts, t, Some{i}, dir, f, item, w) : Maybe_fine(ro, k, p, m, n, _)
      oven_given(List.get(&2, B.Cell, B.cells_of(w), i), item, i, parts, t, dir, f, w, ro, k, p, m, n, role(ro, i), List.get(&2, B.Part, parts, i), {==}, e, s,
        part_get(ro, parts, i, ro, k, ok), at_get(ro, B.cells_of(w), i, k, p, cells_fine(w, ro, k, p, m, n, h)), h)

# ---- To the side belt ----

def side_no(r: Maybe<&2, Role>, +e: M.Yes(is_side(r))) -> M.No(is_belt(r)):
  match r:
    case None{}:
      {==}
    case Some{Carries{}}:
      Empty.absurd(M.No(True{}), M.clash(e))
    case Some{Side{}}:
      {==}
    case Some{Starved{}}:
      {==}
    case Some{Idle{}}:
      {==}

def side_any(r: Maybe<&2, Role>, +c: B.Cell, +k: D.Kit, +p: Phase, +e: M.Yes(is_side(r))) -> At(k, p, r, Some{c}):
  match r:
    case None{}:
      Empty.absurd(At(k, p, None{}, Some{c}), M.clash(e))
    case Some{Carries{}}:
      Empty.absurd(At(k, p, Some{Carries{}}, Some{c}), M.clash(e))
    case Some{Side{}}:
      {==}
    case Some{Starved{}}:
      Empty.absurd(At(k, p, Some{Starved{}}, Some{c}), M.clash(e))
    case Some{Idle{}}:
      Empty.absurd(At(k, p, Some{Idle{}}, Some{c}), M.clash(e))

def side_maybe(got: Maybe<&2, B.Cell>, +r: Maybe<&2, Role>, +k: D.Kit, +p: Phase, +e: M.Yes(is_side(r))) -> Maybe_at(k, p, r, got):
  match got:
    case None{}:
      Unit{}
    case Some{+c}:
      side_any(r, c, k, p, e)

def side_cell(cell: Maybe<&2, B.Cell>, +item: M.Item, +sp: U32, +ar: Bool, +rt: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +w: B.Work,
  +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +e: M.Yes(is_side(role(ro, i))), h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, given(Some{B.Track{sp, ar, rt, fr, al}}, cell, parts, t, Some{i}, dir, f, item, w)):
  match cell:
    case None{}:
      Unit{}
    case Some{B.Belt{+load, +low, +nap}}:
      +got = B.belt_take(M.meet(0n, dir, rt), ar, B.belt_of(f), load, item, low)
      %take_is(got, Nat.is_eq(nap, 60n), i, w) : Maybe_fine(ro, k, p, m, n, _)
      after_fine(got, Nat.is_eq(nap, 60n), i, w, ro, k, p, m, n, side_no(role(ro, i), e), side_maybe(got, role(ro, i), k, p, e), h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      Unit{}
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      Unit{}
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      Unit{}
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      Unit{}
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      Unit{}
    case Some{B.Lift{+z0, +z1, +z2}}:
      Unit{}
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      Unit{}
    case Some{B.Still{}}:
      Unit{}

def side_given(+cell: Maybe<&2, B.Cell>, +item: M.Item, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +w: B.Work,
  +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, r: Maybe<&2, Role>, part: Maybe<&2, B.Part>, +er: {r == role(ro, i) : Maybe<&2, Role>}, +e: M.Yes(is_side(r)),
  +su: Suits(ro, k, r, part), h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, given(part, cell, parts, t, Some{i}, dir, f, item, w)):
  match r part:
    case Some{Side{}} Some{B.Track{+sp, +ar, +rt, +fr, +al}}:
      side_cell(cell, item, sp, ar, rt, fr, al, i, parts, t, dir, f, w, ro, k, p, m, n, (%er : M.Yes(is_side(_)); {==}), h)
    case Some{Side{}} Some{B.Oven{+z0, +z1, +z2, +z3}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Oven{z0, z1, z2, z3}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Hub{+z0}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Hub{z0}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Cross{+z0}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Cross{z0}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Span{z0, z1, z2, z3, z4}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Gate{+z0, +z1, +z2}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Gate{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Lifter{+z0, +z1, +z2}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Lifter{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Stack{+z0, +z1, +z2}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Stack{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Sink{}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Sink{}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} Some{B.Fixed{}}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(Some{B.Fixed{}}, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(su))
    case Some{Side{}} None{}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(None{}, cell, parts, t, Some{i}, dir, f, item, w)), su)
    case None{} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))
    case Some{Carries{}} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))
    case Some{Starved{}} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))
    case Some{Idle{}} +q:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, given(q, cell, parts, t, Some{i}, dir, f, item, w)), M.clash(e))

def to_side(to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_side(role_of(ro, to))), +h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, B.give(parts, t, to, dir, f, item, w)):
  match to:
    case None{}:
      Empty.absurd(Maybe_fine(ro, k, p, m, n, B.give(parts, t, None{}, dir, f, item, w)), M.clash(e))
    case Some{+i}:
      %give_is(parts, t, Some{i}, dir, f, item, w) : Maybe_fine(ro, k, p, m, n, _)
      side_given(List.get(&2, B.Cell, B.cells_of(w), i), item, i, parts, t, dir, f, w, ro, k, p, m, n, role(ro, i), List.get(&2, B.Part, parts, i), {==}, e,
        part_get(ro, parts, i, ro, k, ok), h)

# ---- From the side belt to the carrying belt: never ----

def Shut(+k: D.Kit, r: Maybe<&2, B.Cell>) -> Data:
  match r:
    case None{}:
      Unit
    case Some{c}:
      match c:
        case B.Belt{load, low, nap}:
          M.Yes(D.early_of(D.flow(k)) || D.shut(low))
        case o:
          Unit

def shut_in(b: Bool, +x: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32, h: M.Yes(Bool.not(b))) -> {None{} == B.belt_in(b && x, load, item, y, low) : Maybe<&2, B.Cell>}:
  match b:
    case True{}:
      Empty.absurd({None{} == B.belt_in(x, load, item, y, low) : Maybe<&2, B.Cell>}, M.clash(h))
    case False{}:
      {==}

def no_side(e: M.Exit, +ar: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32, +s: M.Yes(sideways(e)), +h: M.Yes(D.shut(low))) ->
    {None{} == B.belt_take(e, ar, belt, load, item, low) : Maybe<&2, B.Cell>}:
  match e:
    case M.Into{k, True{}}:
      shut_in(M.open(low, True{}), Bool.not(ar) || (belt || False{}), load, item, M.entry(True{}), low, h)
    case M.Into{k, False{}}:
      Empty.absurd({None{} == B.belt_take(M.Into{k, False{}}, ar, belt, load, item, low) : Maybe<&2, B.Cell>}, M.clash(s))
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def late(b: Bool, c: Bool, +e: M.Yes(Bool.not(b)), h: M.Yes(b || c)) -> M.Yes(c):
  match b:
    case True{}:
      Empty.absurd(M.Yes(c), M.clash(e))
    case False{}:
      h

def turned(a: Game.Rot, b: Game.Rot, +dir: Game.Rot, +e: M.Yes(B.same_rot(a, b)), +h: M.Yes(sideways(M.meet(0n, dir, b)))) -> M.Yes(sideways(M.meet(0n, dir, a))):
  %Equal.sym(Game.Rot, a, b, B.rot_sound(a, b, e)) : M.Yes(sideways(M.meet(0n, dir, _)))
  h

def belt_no(cell: Maybe<&2, B.Cell>, +item: M.Item, +sp: U32, +ar: Bool, +rt: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +w: B.Work, +k: D.Kit,
  +ea: M.Yes(Bool.not(D.early_of(D.flow(k)))), +s: M.Yes(sideways(M.meet(0n, dir, rt))), +h: Shut(k, cell)) ->
    {None{} == given(Some{B.Track{sp, ar, rt, fr, al}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}:
  match cell:
    case None{}:
      {==}
    case Some{B.Belt{+load, +low, +nap}}:
      %no_side(M.meet(0n, dir, rt), ar, B.belt_of(f), load, item, low, s, late(D.early_of(D.flow(k)), D.shut(low), ea, h)) :
        {None{} == when_ok(B.taken(_), B.hand(3n, parts, t, Some{i}, Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Belt{load, low, nap}}, dir, f, item, w)) : Maybe<&2, B.Work>}
      {==}
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      {==}
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      {==}
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      {==}
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      {==}
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      {==}
    case Some{B.Lift{+z0, +z1, +z2}}:
      {==}
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def no_given(+cell: Maybe<&2, B.Cell>, +item: M.Item, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +w: B.Work, +ro: +List<Role>, +k: D.Kit, r: Maybe<&2, Role>, part: Maybe<&2, B.Part>,
  +e: M.Yes(is_belt(r)), +su: Suits(ro, k, r, part), +ea: M.Yes(Bool.not(D.early_of(D.flow(k)))), +s: M.Yes(sideways(M.meet(0n, dir, D.rot_of(k)))), +h: Shut(k, cell)) ->
    {None{} == given(part, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}:
  match r part:
    case Some{Carries{}} Some{B.Track{+sp, +ar, +rt, +fr, +al}}:
      +a = U32.is_eq(sp, D.speed_of(D.flow(k)))
      +b = B.same_rot(rt, D.rot_of(k))
      +c = Bool.not(al) && is_oven(role_of(ro, fr))
      belt_no(cell, item, sp, ar, rt, fr, al, i, parts, t, dir, f, w, k, ea, turned(rt, D.rot_of(k), dir, M.left(b, c, M.right(a, b && c, su)), s), h)
    case Some{Carries{}} Some{B.Oven{+z0, +z1, +z2, +z3}}:
      Empty.absurd({None{} == given(Some{B.Oven{z0, z1, z2, z3}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Hub{+z0}}:
      Empty.absurd({None{} == given(Some{B.Hub{z0}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Cross{+z0}}:
      Empty.absurd({None{} == given(Some{B.Cross{z0}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd({None{} == given(Some{B.Span{z0, z1, z2, z3, z4}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Gate{+z0, +z1, +z2}}:
      Empty.absurd({None{} == given(Some{B.Gate{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Lifter{+z0, +z1, +z2}}:
      Empty.absurd({None{} == given(Some{B.Lifter{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Stack{+z0, +z1, +z2}}:
      Empty.absurd({None{} == given(Some{B.Stack{z0, z1, z2}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Sink{}}:
      Empty.absurd({None{} == given(Some{B.Sink{}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} Some{B.Fixed{}}:
      Empty.absurd({None{} == given(Some{B.Fixed{}}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(su))
    case Some{Carries{}} None{}:
      Empty.absurd({None{} == given(None{}, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, su)
    case None{} +q:
      Empty.absurd({None{} == given(q, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(e))
    case Some{Side{}} +q:
      Empty.absurd({None{} == given(q, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(e))
    case Some{Starved{}} +q:
      Empty.absurd({None{} == given(q, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(e))
    case Some{Idle{}} +q:
      Empty.absurd({None{} == given(q, cell, parts, t, Some{i}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(e))

# In a tick the side stays shut, before the belt's update and after it.
def open_tick(p: Phase) -> Bool:
  match p:
    case Before{}:
      False{}
    case o:
      True{}

def shut_of(p: Phase, +k: D.Kit, +l: M.Load, +w: U32, +cl: M.Yes(D.closed(D.flow(k))), +o: M.Yes(open_tick(p)), +h: M.Yes(D.has(list_at(k, p), l, w))) -> M.Yes(D.early_of(D.flow(k)) || D.shut(w)):
  match p:
    case Before{}:
      Empty.absurd(M.Yes(D.early_of(D.flow(k)) || D.shut(w)), M.clash(o))
    case Loaded{}:
      +a = D.rest_fine(D.rests_of(D.flow(k)), D.flow(k))
      +b = D.fed_fine(D.fed_of(D.flow(k)), D.flow(k))
      +c = D.moved_fine(D.moved_of(D.flow(k)), D.flow(k))
      M.left(D.early_of(D.flow(k)) || D.shut(w), D.feeds(D.flow(k), M.open(w, False{}), l, w), M.right(D.steps(D.flow(k), l), D.fits(D.flow(k), l, w),
        fed_get(D.fed_of(D.flow(k)), k, l, w, h, M.left(b, c, M.right(a, b && c, cl)))))
    case Gone{}:
      +a = D.rest_fine(D.rests_of(D.flow(k)), D.flow(k))
      +b = D.fed_fine(D.fed_of(D.flow(k)), D.flow(k))
      +c = D.moved_fine(D.moved_of(D.flow(k)), D.flow(k))
      moved_get(D.moved_of(D.flow(k)), k, l, w, h, M.right(b, c, M.right(a, b && c, cl)))

def at_belt(r: Maybe<&2, Role>, c: B.Cell, +k: D.Kit, +p: Phase, +e: M.Yes(is_belt(r)), +h: At(k, p, r, Some{c})) -> M.Yes(belt_ok(k, p, c)):
  match r:
    case None{}:
      Empty.absurd(M.Yes(belt_ok(k, p, c)), M.clash(e))
    case Some{Carries{}}:
      h
    case Some{Side{}}:
      Empty.absurd(M.Yes(belt_ok(k, p, c)), M.clash(e))
    case Some{Starved{}}:
      Empty.absurd(M.Yes(belt_ok(k, p, c)), M.clash(e))
    case Some{Idle{}}:
      Empty.absurd(M.Yes(belt_ok(k, p, c)), M.clash(e))

def shut_cell(cell: Maybe<&2, B.Cell>, +r: Maybe<&2, Role>, +k: D.Kit, +p: Phase, +cl: M.Yes(D.closed(D.flow(k))), +o: M.Yes(open_tick(p)), +e: M.Yes(is_belt(r)), +h: At(k, p, r, cell)) -> Shut(k, cell):
  match cell:
    case None{}:
      Unit{}
    case Some{B.Belt{+load, +low, +nap}}:
      shut_of(p, k, load, low, cl, o, M.right(Nat.is_eq(nap, 0n), D.has(list_at(k, p), load, low), at_belt(r, B.Belt{load, low, nap}, k, p, e, h)))
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      Unit{}
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      Unit{}
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      Unit{}
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      Unit{}
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      Unit{}
    case Some{B.Lift{+z0, +z1, +z2}}:
      Unit{}
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      Unit{}
    case Some{B.Still{}}:
      Unit{}

def no_give(to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(open_tick(p)), +e: M.Yes(is_belt(role_of(ro, to))), +ea: M.Yes(Bool.not(D.early_of(D.flow(k)))), +s: M.Yes(sideways(M.meet(0n, dir, D.rot_of(k)))),
  +h: Fine(ro, k, p, m, n, w)) -> {None{} == B.give(parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  match to:
    case None{}:
      Empty.absurd({None{} == B.give(parts, t, None{}, dir, f, item, w) : Maybe<&2, B.Work>}, M.clash(e))
    case Some{+i}:
      %give_is(parts, t, Some{i}, dir, f, item, w) : {None{} == _ : Maybe<&2, B.Work>}
      +c = List.get(&2, B.Cell, B.cells_of(w), i)
      no_given(c, item, i, parts, t, dir, f, w, ro, k, role(ro, i), List.get(&2, B.Part, parts, i), e, part_get(ro, parts, i, ro, k, ok), ea, s,
        shut_cell(c, role(ro, i), k, p, cl, o, e, at_get(ro, B.cells_of(w), i, k, p, cells_fine(w, ro, k, p, m, n, h))))

# ---- From the inlet to the belt ----

def turn_same(ro: +List<Role>, cs: +List<B.Cell>, i: Nat, +k: D.Kit, +p: Phase, +q: Phase, +one: M.Yes(Nat.is_le(carriers(ro), 1n)),
  +e: M.Yes(is_belt(role(ro, i))), +h: M.Yes(spots(ro, cs, k, p)), +n: At(k, q, role(ro, i), List.get(&2, B.Cell, cs, i))) -> M.Yes(spots(ro, cs, k, q)):
  match ro cs i:
    case Nil{} cs i:
      Empty.absurd(M.Yes(spots(Nil{}, cs, k, q)), M.clash(e))
    case Con{r, rs} Nil{} i:
      Empty.absurd(M.Yes(spots(r <> rs, Nil{}, k, q)), M.clash(h))
    case Con{+r, +rs} Con{+d, +ds} 0n:
      M.joined(spot(k, q, r, d), spots(rs, ds, k, q), n,
        spots_any(rs, ds, k, p, q, head_none(r, rs, e, one), M.right(spot(k, p, r, d), spots(rs, ds, k, p), h)))
    case Con{+r, +rs} Con{+d, +ds} 1n++j:
      M.joined(spot(k, q, r, d), spots(rs, ds, k, q),
        spot_any(r, d, k, p, q, head_plain(r, rs, j, e, one), M.left(spot(k, p, r, d), spots(rs, ds, k, p), h)),
        turn_same(rs, ds, j, k, p, q, tail_le(is_belt(Some{r}), carriers(rs), one), e, M.right(spot(k, p, r, d), spots(rs, ds, k, p), h), n))

# The work after the inlet's turn, taken or not.
def Pushed(+ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +w: B.Work, r: Maybe<&2, B.Work>) -> Data:
  match r:
    case None{}:
      Fine(ro, k, Loaded{}, m, n, w)
    case Some{v}:
      Fine(ro, k, Loaded{}, m, n, v)

def stay_fine(w: B.Work, +i: Nat, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role(ro, i))),
  +a: At(k, Loaded{}, role(ro, i), List.get(&2, B.Cell, B.cells_of(w), i)), h: Fine(ro, k, p, m, n, w)) -> Fine(ro, k, Loaded{}, m, n, w):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      (x, y) = h
      (turn_same(ro, cells, i, k, p, Loaded{}, one, e, x, a), y)

def turn_fine(w: B.Work, +i: Nat, +c: B.Cell, +ro: +List<Role>, +k: D.Kit, +p: Phase, +q: Phase, +m: Nat, +n: Nat, +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role(ro, i))),
  +a: M.Yes(belt_ok(k, q, c)), h: Fine(ro, k, p, m, n, w)) -> Fine(ro, k, q, m, n, B.put(i, c, False{}, w)):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      (x, y) = h
      (turn_set(ro, cells, i, c, k, p, q, one, e, x, a), y)

def belt_at(r: Maybe<&2, Role>, +c: B.Cell, +k: D.Kit, +p: Phase, +e: M.Yes(is_belt(r)), +h: M.Yes(belt_ok(k, p, c))) -> At(k, p, r, Some{c}):
  match r:
    case None{}:
      Empty.absurd(At(k, p, None{}, Some{c}), M.clash(e))
    case Some{Carries{}}:
      h
    case Some{Side{}}:
      {==}
    case Some{Starved{}}:
      Empty.absurd(At(k, p, Some{Starved{}}, Some{c}), M.clash(e))
    case Some{Idle{}}:
      Empty.absurd(At(k, p, Some{Idle{}}, Some{c}), M.clash(e))

def push_in(got: Maybe<&2, M.Load>, +load: M.Load, +low: U32, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role(ro, i))),
  +c: {Some{B.Belt{load, low, 0n}} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, +a: M.Yes(D.in_fed(D.flow(k), got, load, low)), h: Fine(ro, k, p, m, n, w)) ->
    Pushed(ro, k, m, n, w, after_take(B.belted(got, low), False{}, i, w)):
  match got:
    case None{}:
      stay_fine(w, i, ro, k, p, m, n, one, e, (%c : At(k, Loaded{}, role(ro, i), _); belt_at(role(ro, i), B.Belt{load, low, 0n}, k, Loaded{}, e, a)), h)
    case Some{+v}:
      turn_fine(w, i, B.Belt{v, low, 0n}, ro, k, p, Loaded{}, m, n, one, e, a, h)

def open_in(open: Bool, +load: M.Load, +low: U32, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role(ro, i))),
  +c: {Some{B.Belt{load, low, 0n}} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, +a: M.Yes(D.feeds(D.flow(k), open, load, low)), h: Fine(ro, k, p, m, n, w)) ->
    Pushed(ro, k, m, n, w, after_take(B.belt_in(open && True{}, load, D.item_of(D.flow(k)), 0, low), False{}, i, w)):
  match open:
    case True{}:
      push_in(M.push(load, D.item_of(D.flow(k)), 0), load, low, i, w, ro, k, p, m, n, one, e, c, a, h)
    case False{}:
      stay_fine(w, i, ro, k, p, m, n, one, e, (%c : At(k, Loaded{}, role(ro, i), _); belt_at(role(ro, i), B.Belt{load, low, 0n}, k, Loaded{}, e, a)), h)

def behind(r: Game.Rot) -> {M.Into{0n, False{}} == M.meet(0n, r, r) : M.Exit}:
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def not_gone(p: Phase) -> Bool:
  match p:
    case Gone{}:
      False{}
    case o:
      True{}

def rest_or_fed(p: Phase, +k: D.Kit, +l: M.Load, +w: U32, +cl: M.Yes(D.closed(D.flow(k))), +o: M.Yes(not_gone(p)), +h: M.Yes(D.has(list_at(k, p), l, w))) -> M.Yes(D.feeds(D.flow(k), M.open(w, False{}), l, w)):
  match p:
    case Before{}:
      +a = D.rest_fine(D.rests_of(D.flow(k)), D.flow(k))
      +b = D.fed_fine(D.fed_of(D.flow(k)), D.flow(k))
      +c = D.moved_fine(D.moved_of(D.flow(k)), D.flow(k))
      rest_get(D.rests_of(D.flow(k)), k, l, w, h, M.left(a, b && c, cl))
    case Loaded{}:
      +a = D.rest_fine(D.rests_of(D.flow(k)), D.flow(k))
      +b = D.fed_fine(D.fed_of(D.flow(k)), D.flow(k))
      +c = D.moved_fine(D.moved_of(D.flow(k)), D.flow(k))
      M.right(D.early_of(D.flow(k)) || D.shut(w), D.feeds(D.flow(k), M.open(w, False{}), l, w), M.right(D.steps(D.flow(k), l), D.fits(D.flow(k), l, w),
        fed_get(D.fed_of(D.flow(k)), k, l, w, h, M.left(b, c, M.right(a, b && c, cl)))))
    case Gone{}:
      Empty.absurd(M.Yes(D.feeds(D.flow(k), M.open(w, False{}), l, w)), M.clash(o))

def at_none(r: Maybe<&2, Role>, +k: D.Kit, +p: Phase, +e: M.Yes(is_belt(r)), h: At(k, p, r, None{})) -> Empty:
  match r:
    case None{}:
      M.clash(e)
    case Some{r}:
      h

def belt_got(cell: Maybe<&2, B.Cell>, +sp: U32, ar: Bool, +rt: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +back: Nat, +w: B.Work,
  +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +cl: M.Yes(D.closed(D.flow(k))), +o: M.Yes(not_gone(p)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role(ro, i))),
  +er: {D.rot_of(k) == rt : Game.Rot}, +c: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, +a: At(k, p, role(ro, i), cell), h: Fine(ro, k, p, m, n, w)) ->
    Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)):
  match cell ar:
    case None{} ar:
      Empty.absurd(Fine(ro, k, Loaded{}, m, n, w), at_none(role(ro, i), k, p, e, a))
    case Some{B.Belt{+load, +low, 1n++nap}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Belt{load, low, 1n+nap}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Belt{load, low, 1n+nap}, k, p, e, a)))
    case Some{B.Belt{+load, +low, 0n}} True{}:
      +got = B.belt_take(M.meet(0n, D.rot_of(k), rt), True{}, True{}, load, D.item_of(D.flow(k)), low)
      %take_is(got, False{}, i, w) : Pushed(ro, k, m, n, w, _)
      %er : Pushed(ro, k, m, n, w, after_take(B.belt_take(M.meet(0n, D.rot_of(k), _), True{}, True{}, load, D.item_of(D.flow(k)), low), False{}, i, w))
      %behind(D.rot_of(k)) : Pushed(ro, k, m, n, w, after_take(B.belt_take(_, True{}, True{}, load, D.item_of(D.flow(k)), low), False{}, i, w))
      open_in(M.open(low, False{}), load, low, i, w, ro, k, p, m, n, one, e, c, rest_or_fed(p, k, load, low, cl, o, at_belt(role(ro, i), B.Belt{load, low, 0n}, k, p, e, a)), h)
    case Some{B.Belt{+load, +low, 0n}} False{}:
      +got = B.belt_take(M.meet(0n, D.rot_of(k), rt), False{}, True{}, load, D.item_of(D.flow(k)), low)
      %take_is(got, False{}, i, w) : Pushed(ro, k, m, n, w, _)
      %er : Pushed(ro, k, m, n, w, after_take(B.belt_take(M.meet(0n, D.rot_of(k), _), False{}, True{}, load, D.item_of(D.flow(k)), low), False{}, i, w))
      %behind(D.rot_of(k)) : Pushed(ro, k, m, n, w, after_take(B.belt_take(_, False{}, True{}, load, D.item_of(D.flow(k)), low), False{}, i, w))
      open_in(M.open(low, False{}), load, low, i, w, ro, k, p, m, n, one, e, c, rest_or_fed(p, k, load, low, cl, o, at_belt(role(ro, i), B.Belt{load, low, 0n}, k, p, e, a)), h)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Smelt{z0, z1, z2, z3, z4}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Smelt{z0, z1, z2, z3, z4}, k, p, e, a)))
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Held{z0, z1, z2, z3, z4, z5, z6}, k, p, e, a)))
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Lanes{z0, z1, z2, z3, z4}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Lanes{z0, z1, z2, z3, z4}, k, p, e, a)))
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, k, p, e, a)))
    case Some{B.Flips{+z0, +z1, +z2, +z3}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Flips{z0, z1, z2, z3}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Flips{z0, z1, z2, z3}, k, p, e, a)))
    case Some{B.Lift{+z0, +z1, +z2}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Lift{z0, z1, z2}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Lift{z0, z1, z2}, k, p, e, a)))
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Tray{z0, z1, z2, z3, z4, z5}, k, p, e, a)))
    case Some{B.Still{}} ar:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Track{sp, ar, rt, fr, al}}, Some{B.Still{}}, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)),
        M.clash(at_belt(role(ro, i), B.Still{}, k, p, e, a)))

def belt_given(+cell: Maybe<&2, B.Cell>, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +back: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +o: M.Yes(not_gone(p)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), r: Maybe<&2, Role>, part: Maybe<&2, B.Part>, +er: {r == role(ro, i) : Maybe<&2, Role>}, +e: M.Yes(is_belt(r)),
  +su: Suits(ro, k, r, part), +c: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, +a: At(k, p, role(ro, i), cell), h: Fine(ro, k, p, m, n, w)) ->
    Pushed(ro, k, m, n, w, given(part, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)):
  match r part:
    case Some{Carries{}} Some{B.Track{+sp, +ar, +rt, +fr, +al}}:
      +x = U32.is_eq(sp, D.speed_of(D.flow(k)))
      +y = B.same_rot(rt, D.rot_of(k))
      +z = Bool.not(al) && is_oven(role_of(ro, fr))
      belt_got(cell, sp, ar, rt, fr, al, i, parts, t, back, w, ro, k, p, m, n, cl, o, one, (%er : M.Yes(is_belt(_)); {==}),
        Equal.sym(Game.Rot, rt, D.rot_of(k), B.rot_sound(rt, D.rot_of(k), M.left(y, z, M.right(x, y && z, su)))), c, a, h)
    case Some{Carries{}} Some{B.Oven{+z0, +z1, +z2, +z3}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Oven{z0, z1, z2, z3}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Hub{+z0}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Hub{z0}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Cross{+z0}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Cross{z0}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Span{z0, z1, z2, z3, z4}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Gate{+z0, +z1, +z2}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Gate{z0, z1, z2}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Lifter{+z0, +z1, +z2}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Lifter{z0, z1, z2}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Stack{+z0, +z1, +z2}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Stack{z0, z1, z2}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Sink{}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Sink{}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} Some{B.Fixed{}}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(Some{B.Fixed{}}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(su))
    case Some{Carries{}} None{}:
      Empty.absurd(Pushed(ro, k, m, n, w, given(None{}, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), su)
    case None{} +q:
      Empty.absurd(Pushed(ro, k, m, n, w, given(q, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(e))
    case Some{Side{}} +q:
      Empty.absurd(Pushed(ro, k, m, n, w, given(q, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(e))
    case Some{Starved{}} +q:
      Empty.absurd(Pushed(ro, k, m, n, w, given(q, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(e))
    case Some{Idle{}} +q:
      Empty.absurd(Pushed(ro, k, m, n, w, given(q, cell, parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(e))

def to_belt(to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +back: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(not_gone(p)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role_of(ro, to))), +h: Fine(ro, k, p, m, n, w)) ->
    Pushed(ro, k, m, n, w, B.give(parts, t, to, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)):
  match to:
    case None{}:
      Empty.absurd(Pushed(ro, k, m, n, w, B.give(parts, t, None{}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)), M.clash(e))
    case Some{+i}:
      %give_is(parts, t, Some{i}, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w) : Pushed(ro, k, m, n, w, _)
      belt_given(List.get(&2, B.Cell, B.cells_of(w), i), i, parts, t, back, w, ro, k, p, m, n, cl, o, one, role(ro, i), List.get(&2, B.Part, parts, i), {==}, e,
        part_get(ro, parts, i, ro, k, ok), {==}, at_get(ro, B.cells_of(w), i, k, p, cells_fine(w, ro, k, p, m, n, h)), h)

# ---- What the inlets do in a tick ----

def back_feed(+ro: +List<Role>, +k: D.Kit, f: B.Feed) -> Bool:
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      is_belt(role_of(ro, entry)) && (B.same_rot(dir, D.rot_of(k)) && M.same_item(item, D.item_of(D.flow(k))))

def side_feed(+ro: +List<Role>, f: B.Feed) -> Bool:
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      is_side(role_of(ro, entry))

# An inlet that brings an item to the belt from behind, one at a side belt, or one that brings none.
def turn_ok(+ro: +List<Role>, +k: D.Kit, +f: B.Feed, +b: Bool, +level: Nat) -> Bool:
  (back_feed(ro, k, f) && b) || (side_feed(ro, f) || (Bool.not(b) && Nat.is_eq(level, 0n)))

def turns_ok(fs: +List<B.Feed>, +bs: +List<Bool>, +levels: +List<Nat>, +ro: +List<Role>, +k: D.Kit) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{f, rest}:
      turn_ok(ro, k, f, S.head_bool(bs), P.head0(levels)) && turns_ok(rest, S.tail_bool(bs), P.tail0(levels), ro, k)

def some_back(fs: +List<B.Feed>, +bs: +List<Bool>, +ro: +List<Role>, +k: D.Kit) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{f, rest}:
      (back_feed(ro, k, f) && S.head_bool(bs)) || some_back(rest, S.tail_bool(bs), ro, k)

def fill_work(f: B.Fill) -> B.Work:
  match f:
    case B.Fill{level, count, w}:
      w

def fed_work(r: Maybe<&2, B.Work>, w: B.Work) -> B.Work:
  match r:
    case None{}:
      w
    case Some{v}:
      v

def pushed_fine(r: Maybe<&2, B.Work>, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +level: Nat, +count: Nat, +w: B.Work, h: Pushed(ro, k, m, n, w, r)) ->
    Fine(ro, k, Loaded{}, m, n, fill_work(B.fed(r, level, 1n, count, w))):
  match r:
    case None{}:
      h
    case Some{v}:
      h

def ripe_belt(ripe: Bool, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +back: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role_of(ro, to))), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Pushed(ro, k, m, n, w, B.ripe_give(ripe, parts, t, to, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)):
  match ripe:
    case True{}:
      to_belt(to, parts, t, back, w, ro, k, Loaded{}, m, n, cl, ok, {==}, one, e, h)
    case False{}:
      h

def fill_belt(j: Nat, f: B.Fill, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +back: Nat, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role_of(ro, to))), +h: Fine(ro, k, Loaded{}, m, n, fill_work(f))) ->
    Fine(ro, k, Loaded{}, m, n, fill_work(B.fill.go(j, parts, t, to, D.rot_of(k), back, 1n, D.item_of(D.flow(k)), f))):
  match j f:
    case 0n f:
      h
    case 1n+i B.Fill{+level, +count, +w}:
      +r = B.ripe_give(Nat.is_le(1n, level), parts, t, to, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)
      fill_belt(i, B.fed(r, level, 1n, count, w), to, parts, t, back, ro, k, m, n, cl, ok, one, e,
        pushed_fine(r, ro, k, m, n, level, count, w, ripe_belt(Nat.is_le(1n, level), to, parts, t, back, w, ro, k, m, n, cl, ok, one, e, h)))

def capped_work(f: B.Fill) -> {fill_work(f) == fill_work(B.capped(1n, f)) : B.Work}:
  match f:
    case B.Fill{level, count, w}:
      {==}

def some_wait(level: Nat) -> {True{} == Nat.is_le(1n, 1n+level) : Bool}:
  match level:
    case 0n:
      {==}
    case 1n+i:
      {==}

# With an item waiting, the belt has had its turn.
def fill_first(+level: Nat, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +back: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(not_gone(p)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role_of(ro, to))), +h: Fine(ro, k, p, m, n, w)) ->
    Fine(ro, k, Loaded{}, m, n, fill_work(B.fill(B.Feed{to, D.rot_of(k), back, D.item_of(D.flow(k)), Rate.Rate{1n, 0n}}, parts, t, level, w))):
  +r = B.give(parts, t, to, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w)
  +g = B.fed(r, 1n+level, 1n, 0n, w)
  %some_wait(level) : Fine(ro, k, Loaded{}, m, n, fill_work(B.capped(1n, B.fill.go(5n, parts, t, to, D.rot_of(k), back, 1n, D.item_of(D.flow(k)),
    B.fed(B.ripe_give(_, parts, t, to, D.rot_of(k), B.supply(back), D.item_of(D.flow(k)), w), 1n+level, 1n, 0n, w)))))
  %capped_work(B.fill.go(5n, parts, t, to, D.rot_of(k), back, 1n, D.item_of(D.flow(k)), g)) : Fine(ro, k, Loaded{}, m, n, _)
  fill_belt(5n, g, to, parts, t, back, ro, k, m, n, cl, ok, one, e,
    pushed_fine(r, ro, k, m, n, 1n+level, 0n, w, to_belt(to, parts, t, back, w, ro, k, p, m, n, cl, ok, o, one, e, h)))

def kept_fine(r: Maybe<&2, B.Work>, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +level: Nat, +count: Nat, +w: B.Work, +h: Fine(ro, k, p, m, n, w), g: Maybe_fine(ro, k, p, m, n, r)) ->
    Fine(ro, k, p, m, n, fill_work(B.fed(r, level, 1n, count, w))):
  match r:
    case None{}:
      h
    case Some{v}:
      g

def ripe_side(ripe: Bool, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_side(role_of(ro, to))), +h: Fine(ro, k, p, m, n, w)) ->
    Maybe_fine(ro, k, p, m, n, B.ripe_give(ripe, parts, t, to, dir, f, item, w)):
  match ripe:
    case True{}:
      to_side(to, parts, t, dir, f, item, w, ro, k, p, m, n, ok, e, h)
    case False{}:
      Unit{}

def fill_side(j: Nat, f: B.Fill, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +back: Nat, +item: M.Item, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_side(role_of(ro, to))), +h: Fine(ro, k, p, m, n, fill_work(f))) ->
    Fine(ro, k, p, m, n, fill_work(B.fill.go(j, parts, t, to, dir, back, 1n, item, f))):
  match j f:
    case 0n f:
      h
    case 1n+i B.Fill{+level, +count, +w}:
      +r = B.ripe_give(Nat.is_le(1n, level), parts, t, to, dir, B.supply(back), item, w)
      fill_side(i, B.fed(r, level, 1n, count, w), to, parts, t, dir, back, item, ro, k, p, m, n, ok, e,
        kept_fine(r, ro, k, p, m, n, level, count, w, h, ripe_side(Nat.is_le(1n, level), to, parts, t, dir, B.supply(back), item, w, ro, k, p, m, n, ok, e, h)))

# The phase after an inlet's turn.
def after_feed(back: Bool, p: Phase) -> Phase:
  match back:
    case True{}:
      Loaded{}
    case False{}:
      p

def fill_quiet(b: Bool, level: Nat, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +e: M.Yes(Bool.not(b) && Nat.is_eq(level, 0n)), +h: Fine(ro, k, p, m, n, w)) ->
    Fine(ro, k, p, m, n, fill_work(B.fill(B.Feed{to, dir, back, item, Rate.Rate{M.ones(b), 0n}}, parts, t, level, w))):
  match b level:
    case True{} +level:
      Empty.absurd(Fine(ro, k, p, m, n, fill_work(B.fill(B.Feed{to, dir, back, item, Rate.Rate{1n, 0n}}, parts, t, level, w))), M.clash(e))
    case False{} 0n:
      h
    case False{} 1n++j:
      Empty.absurd(Fine(ro, k, p, m, n, fill_work(B.fill(B.Feed{to, dir, back, item, Rate.Rate{0n, 0n}}, parts, t, 1n+j, w))), M.clash(e))

def fill_other(+b: Bool, +level: Nat, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), o: M.Yes(is_side(role_of(ro, to))) | M.Yes(Bool.not(b) && Nat.is_eq(level, 0n)), +h: Fine(ro, k, p, m, n, w)) ->
    Fine(ro, k, p, m, n, fill_work(B.fill(B.Feed{to, dir, back, item, Rate.Rate{M.ones(b), 0n}}, parts, t, level, w))):
  match o:
    case Inl{e}:
      +g = {B.Fill{Nat.add(M.ones(b), level), 0n, w} : B.Fill}
      %capped_work(B.fill.go(6n, parts, t, to, dir, back, 1n, item, g)) : Fine(ro, k, p, m, n, _)
      fill_side(6n, g, to, parts, t, dir, back, item, ro, k, p, m, n, ok, e, h)
    case Inr{e}:
      fill_quiet(b, level, to, parts, t, dir, back, item, w, ro, k, p, m, n, e, h)

def fill_back(+b: Bool, +level: Nat, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(not_gone(p)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)),
  +e: M.Yes(is_belt(role_of(ro, to)) && (B.same_rot(dir, D.rot_of(k)) && M.same_item(item, D.item_of(D.flow(k))))), +eb: M.Yes(b), +h: Fine(ro, k, p, m, n, w)) ->
    Fine(ro, k, Loaded{}, m, n, fill_work(B.fill(B.Feed{to, dir, back, item, Rate.Rate{M.ones(b), 0n}}, parts, t, level, w))):
  +x = is_belt(role_of(ro, to))
  +y = B.same_rot(dir, D.rot_of(k))
  +z = M.same_item(item, D.item_of(D.flow(k)))
  %Equal.sym(Bool, b, True{}, eb) : Fine(ro, k, Loaded{}, m, n, fill_work(B.fill(B.Feed{to, dir, back, item, Rate.Rate{M.ones(_), 0n}}, parts, t, level, w)))
  %Equal.sym(Game.Rot, dir, D.rot_of(k), B.rot_sound(dir, D.rot_of(k), M.left(y, z, M.right(x, y && z, e)))) :
    Fine(ro, k, Loaded{}, m, n, fill_work(B.fill(B.Feed{to, _, back, item, Rate.Rate{1n, 0n}}, parts, t, level, w)))
  %Equal.sym(M.Item, item, D.item_of(D.flow(k)), M.item_sound(item, D.item_of(D.flow(k)), M.right(y, z, M.right(x, y && z, e)))) :
    Fine(ro, k, Loaded{}, m, n, fill_work(B.fill(B.Feed{to, D.rot_of(k), back, _, Rate.Rate{1n, 0n}}, parts, t, level, w)))
  fill_first(level, to, parts, t, back, w, ro, k, p, m, n, cl, ok, o, one, M.left(x, y && z, e), h)

def absorb_work(f: B.Fill, acc: B.Pour, item: M.Item) -> {fill_work(f) == B.work_of(B.absorb(f, acc, item)) : B.Work}:
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      {==}
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      {==}

def loaded_or(p: Phase, b: Bool) -> Bool:
  match p:
    case Loaded{}:
      True{}
    case o:
      b

def turn_done(+b: Bool, +level: Nat, +to: Maybe<&2, Nat>, +parts: +List<B.Part>, +t: B.Tick, +dir: Game.Rot, +back: Nat, +item: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(not_gone(p)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +h: Fine(ro, k, p, m, n, w),
  x: Bool, +ex: {(is_belt(role_of(ro, to)) && (B.same_rot(dir, D.rot_of(k)) && M.same_item(item, D.item_of(D.flow(k))))) && b == x : Bool},
  +e: M.Yes(x || (is_side(role_of(ro, to)) || (Bool.not(b) && Nat.is_eq(level, 0n))))) ->
    Fine(ro, k, after_feed(x, p), m, n, fill_work(B.fill(B.Feed{to, dir, back, item, Rate.Rate{M.ones(b), 0n}}, parts, t, level, w))):
  match x:
    case True{}:
      +y = is_belt(role_of(ro, to)) && (B.same_rot(dir, D.rot_of(k)) && M.same_item(item, D.item_of(D.flow(k))))
      fill_back(b, level, to, parts, t, dir, back, item, w, ro, k, p, m, n, cl, ok, o, one, M.left(y, b, ex), M.right(y, b, ex), h)
    case False{}:
      fill_other(b, level, to, parts, t, dir, back, item, w, ro, k, p, m, n, ok, yes_or(is_side(role_of(ro, to)), Bool.not(b) && Nat.is_eq(level, 0n), e), h)

def phase_on(x: Bool, p: Phase, +o: M.Yes(not_gone(p))) -> M.Yes(not_gone(after_feed(x, p))):
  match x:
    case True{}:
      {==}
    case False{}:
      o

def need_on(x: Bool, p: Phase, +y: Bool, +h: M.Yes(loaded_or(p, x || y))) -> M.Yes(loaded_or(after_feed(x, p), y)):
  match x p:
    case True{} p:
      {==}
    case False{} p:
      h

def at_loaded(p: Phase, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +e: M.Yes(loaded_or(p, False{})), h: Fine(ro, k, p, m, n, w)) -> Fine(ro, k, Loaded{}, m, n, w):
  match p:
    case Loaded{}:
      h
    case Before{}:
      Empty.absurd(Fine(ro, k, Loaded{}, m, n, w), M.clash(e))
    case Gone{}:
      Empty.absurd(Fine(ro, k, Loaded{}, m, n, w), M.clash(e))

# All inlets.
def pour_fine(fs: +List<B.Feed>, +bs: +List<Bool>, +levels: +List<Nat>, +acc: B.Pour, +parts: +List<B.Part>, +t: B.Tick, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(not_gone(p)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)),
  +a: M.Yes(turns_ok(fs, bs, levels, ro, k)), +e: M.Yes(loaded_or(p, some_back(fs, bs, ro, k))), +h: Fine(ro, k, p, m, n, B.work_of(acc))) ->
    Fine(ro, k, Loaded{}, m, n, B.work_of(B.pour(S.loaded(fs, bs), parts, t, levels, acc))):
  match fs:
    case Nil{}:
      at_loaded(p, B.work_of(acc), ro, k, m, n, e, h)
    case Con{B.Feed{+to, +dir, +back, +item, +rate}, +rest}:
      +b = S.head_bool(bs)
      +x = (is_belt(role_of(ro, to)) && (B.same_rot(dir, D.rot_of(k)) && M.same_item(item, D.item_of(D.flow(k))))) && b
      +f = B.fill(B.Feed{to, dir, back, item, Rate.Rate{M.ones(b), 0n}}, parts, t, P.head0(levels), B.work_of(acc))
      +c = turn_ok(ro, k, B.Feed{to, dir, back, item, rate}, b, P.head0(levels))
      +d = turns_ok(rest, S.tail_bool(bs), P.tail0(levels), ro, k)
      pour_fine(rest, S.tail_bool(bs), P.tail0(levels), B.absorb(f, acc, item), parts, t, ro, k, after_feed(x, p), m, n, cl, ok, phase_on(x, p, o), one,
        M.right(c, d, a), need_on(x, p, some_back(rest, S.tail_bool(bs), ro, k), e),
        (%absorb_work(f, acc, item) : Fine(ro, k, after_feed(x, p), m, n, _);
          turn_done(b, P.head0(levels), to, parts, t, dir, back, item, B.work_of(acc), ro, k, p, m, n, cl, ok, o, one, h, x, {==}, M.left(c, d, a))))

# ---- The carrying belt's update ----

# If an item left, it was at the end.
def Out(+ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +b: Bool, r: Maybe<&2, B.Work>) -> Data:
  match r:
    case None{}:
      Unit
    case Some{w}:
      M.Both(M.Yes(b), Fine(ro, k, Loaded{}, m, n, w))

def Rolled(+ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, r: B.Moved) -> Data:
  match r:
    case B.Moved{c, w}:
      M.Both(M.Yes(belt_ok(k, Gone{}, c)), Fine(ro, k, Loaded{}, m, n, w))

def out_yes(r: Maybe<&2, B.Work>, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, g: Maybe_fine(ro, k, Loaded{}, m, n, r)) -> Out(ro, k, m, n, True{}, r):
  match r:
    case None{}:
      Unit{}
    case Some{w}:
      ({==}, g)

def exit_fine(b: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +a: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, front))), +s: M.Yes(M.same_item(a, D.item_of(D.flow(k)))), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Out(ro, k, m, n, b, B.exits(b, parts, t, B.Lane{i, front, rt}, a, w)):
  match b:
    case True{}:
      +f = {B.From{i, True{}, False{}, False{}, False{}, False{}} : B.From}
      out_yes(B.give(parts, t, front, rt, f, a, w), ro, k, m, n, to_oven(front, parts, t, rt, f, a, w, ro, k, Loaded{}, m, n, ok, e, s, h))
    case False{}:
      Unit{}

def one_out(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +b: Bool, +x: M.Yes(D.has(D.moved_of(D.flow(k)), M.One{a, p}, p)),
  +y: M.Yes(D.imp(b, D.has(D.moved_of(D.flow(k)), M.Empty{}, M.one()))), +h: Fine(ro, k, Loaded{}, m, n, w), o: Out(ro, k, m, n, b, gone)) -> Rolled(ro, k, m, n, B.one.go(gone, a, p, w)):
  match gone:
    case None{}:
      (x, h)
    case Some{v}:
      (z, u) = o
      (imp_yes(b, D.has(D.moved_of(D.flow(k)), M.Empty{}, M.one()), y, z), u)

def roll1(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, front))), +g: M.Yes(D.go1(D.flow(k), a, p)), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Rolled(ro, k, m, n, B.move1(a, p, parts, t, B.Lane{i, front, rt}, w)):
  +b = U32.is_le(M.one(), p)
  +s = M.same_item(a, D.item_of(D.flow(k)))
  +x = D.has(D.moved_of(D.flow(k)), M.One{a, p}, p)
  +y = D.imp(b, D.has(D.moved_of(D.flow(k)), M.Empty{}, M.one()))
  +g2 = M.right(s, x && y, g)
  one_out(B.leave(p, parts, t, B.Lane{i, front, rt}, a, w), a, p, w, ro, k, m, n, b, M.left(x, y, g2), M.right(x, y, g2), h,
    exit_fine(b, parts, t, i, front, rt, a, w, ro, k, m, n, ok, e, M.left(s, x && y, g), h))

def two_out(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +c: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +b: Bool,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, front))),
  +x: M.Yes(D.has(D.moved_of(D.flow(k)), M.Two{a, p, c, M.follow(q, p, D.speed_of(D.flow(k)), M.one())}, M.lower(p, M.follow(q, p, D.speed_of(D.flow(k)), M.one())))),
  +y: M.Yes(D.imp(b, D.go1(D.flow(k), c, M.lead(q, D.speed_of(D.flow(k)), M.one())))), +h: Fine(ro, k, Loaded{}, m, n, w), o: Out(ro, k, m, n, b, gone)) ->
    Rolled(ro, k, m, n, B.two.go(gone, a, p, c, q, D.speed_of(D.flow(k)), M.one(), parts, t, B.Lane{i, front, rt}, w)):
  match gone:
    case None{}:
      (x, h)
    case Some{+v}:
      (z, u) = o
      +l = M.lead(q, D.speed_of(D.flow(k)), M.one())
      roll1(c, l, parts, t, i, front, rt, v, ro, k, m, n, ok, e, imp_yes(b, D.go1(D.flow(k), c, l), y, z), u)

def roll2(+a: M.Item, +p: U32, +c: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, front))), +g: M.Yes(D.go2(D.flow(k), a, p, c, q)), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Rolled(ro, k, m, n, B.move2(a, p, c, q, D.speed_of(D.flow(k)), M.one(), parts, t, B.Lane{i, front, rt}, w)):
  +b = U32.is_le(M.one(), p)
  +q1 = M.follow(q, p, D.speed_of(D.flow(k)), M.one())
  +s = M.same_item(a, D.item_of(D.flow(k)))
  +x = D.has(D.moved_of(D.flow(k)), M.Two{a, p, c, q1}, M.lower(p, q1))
  +y = D.imp(b, D.go1(D.flow(k), c, M.lead(q, D.speed_of(D.flow(k)), M.one())))
  +g2 = M.right(s, x && y, g)
  two_out(B.leave(p, parts, t, B.Lane{i, front, rt}, a, w), a, p, c, q, parts, t, i, front, rt, w, ro, k, m, n, b, ok, e, M.left(x, y, g2), M.right(x, y, g2), h,
    exit_fine(b, parts, t, i, front, rt, a, w, ro, k, m, n, ok, e, M.left(s, x && y, g), h))

def three_out(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +c: M.Item, +q: U32, +d: M.Item, +r: U32, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +b: Bool,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, front))),
  +x: M.Yes(D.has(D.moved_of(D.flow(k)), M.Three{a, p, c, M.follow(q, p, D.speed_of(D.flow(k)), M.one()), d, M.follow(r, M.follow(q, p, D.speed_of(D.flow(k)), M.one()), D.speed_of(D.flow(k)), M.one())},
    M.lower(M.lower(p, M.follow(q, p, D.speed_of(D.flow(k)), M.one())), M.follow(r, M.follow(q, p, D.speed_of(D.flow(k)), M.one()), D.speed_of(D.flow(k)), M.one())))),
  +y: M.Yes(D.imp(b, D.go2(D.flow(k), c, M.lead(q, D.speed_of(D.flow(k)), M.one()), d, r))), +h: Fine(ro, k, Loaded{}, m, n, w), o: Out(ro, k, m, n, b, gone)) ->
    Rolled(ro, k, m, n, B.three.go(gone, a, p, c, q, d, r, D.speed_of(D.flow(k)), M.one(), parts, t, B.Lane{i, front, rt}, w)):
  match gone:
    case None{}:
      (x, h)
    case Some{+v}:
      (z, u) = o
      +l = M.lead(q, D.speed_of(D.flow(k)), M.one())
      roll2(c, l, d, r, parts, t, i, front, rt, v, ro, k, m, n, ok, e, imp_yes(b, D.go2(D.flow(k), c, l, d, r), y, z), u)

def roll3(+a: M.Item, +p: U32, +c: M.Item, +q: U32, +d: M.Item, +r: U32, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, front))), +g: M.Yes(D.go3(D.flow(k), a, p, c, q, d, r)), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Rolled(ro, k, m, n, B.move3(a, p, c, q, d, r, D.speed_of(D.flow(k)), M.one(), parts, t, B.Lane{i, front, rt}, w)):
  +b = U32.is_le(M.one(), p)
  +q1 = M.follow(q, p, D.speed_of(D.flow(k)), M.one())
  +r1 = M.follow(r, q1, D.speed_of(D.flow(k)), M.one())
  +s = M.same_item(a, D.item_of(D.flow(k)))
  +x = D.has(D.moved_of(D.flow(k)), M.Three{a, p, c, q1, d, r1}, M.lower(M.lower(p, q1), r1))
  +y = D.imp(b, D.go2(D.flow(k), c, M.lead(q, D.speed_of(D.flow(k)), M.one()), d, r))
  +g2 = M.right(s, x && y, g)
  three_out(B.leave(p, parts, t, B.Lane{i, front, rt}, a, w), a, p, c, q, d, r, parts, t, i, front, rt, w, ro, k, m, n, b, ok, e, M.left(x, y, g2), M.right(x, y, g2), h,
    exit_fine(b, parts, t, i, front, rt, a, w, ro, k, m, n, ok, e, M.left(s, x && y, g), h))

def roll_belt(load: M.Load, +nap: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +e: M.Yes(is_oven(role_of(ro, front))), +g: M.Yes(D.steps(D.flow(k), load)), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Rolled(ro, k, m, n, B.roll(load, nap, D.speed_of(D.flow(k)), M.one(), parts, t, B.Lane{i, front, rt}, w)):
  match load:
    case M.Empty{}:
      Empty.absurd(Rolled(ro, k, m, n, B.roll(M.Empty{}, nap, D.speed_of(D.flow(k)), M.one(), parts, t, B.Lane{i, front, rt}, w)), M.clash(g))
    case M.One{+a, +p}:
      roll1(a, M.lead(p, D.speed_of(D.flow(k)), M.one()), parts, t, i, front, rt, w, ro, k, m, n, ok, e, g, h)
    case M.Two{+a, +p, +c, +q}:
      roll2(a, M.lead(p, D.speed_of(D.flow(k)), M.one()), c, q, parts, t, i, front, rt, w, ro, k, m, n, ok, e, g, h)
    case M.Three{+a, +p, +c, +q, +d, +r}:
      roll3(a, M.lead(p, D.speed_of(D.flow(k)), M.one()), c, q, d, r, parts, t, i, front, rt, w, ro, k, m, n, ok, e, g, h)

def awake(nap: Nat, h: M.Yes(Nat.is_eq(nap, 0n))) -> {False{} == Nat.is_eq(nap, 60n) : Bool}:
  match nap:
    case 0n:
      {==}
    case 1n++j:
      Empty.absurd({False{} == Nat.is_eq(1n+j, 60n) : Bool}, M.clash(h))

def queued(w: B.Work, +i: Nat, +c: B.Cell, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role(ro, i))),
  +a: M.Yes(belt_ok(k, Gone{}, c)), h: Fine(ro, k, Loaded{}, m, n, w)) -> Fine(ro, k, Gone{}, m, 1n+n, B.requeue(False{}, c, i, w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      (x, y) = h
      (z, u) = y
      (v, s) = u
      (turn_set(ro, cells, i, c, k, Loaded{}, Gone{}, one, e, x, a), (z,
        ((%Equal.sym(Bool, is_belt(role(ro, i)), True{}, e) : {Nat.add(M.ones(_), belts(ro, done)) == 1n+n : Nat}; Equal.cong(Nat, Nat, q => 1n+q, belts(ro, done), n, v)), s)))

def settle_belt(r: B.Moved, +i: Nat, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat, +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +e: M.Yes(is_belt(role(ro, i))),
  h: Rolled(ro, k, m, n, r)) -> Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, r)):
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      (+x, y) = h
      %awake(nap, M.left(Nat.is_eq(nap, 0n), D.has(D.moved_of(D.flow(k)), load, low), x)) : Fine(ro, k, Gone{}, m, 1n+n, B.requeue(_, B.Belt{load, low, nap}, i, w))
      queued(w, i, B.Belt{load, low, nap}, ro, k, m, n, one, e, x, y)
    case B.Moved{B.Smelt{+z0, +z1, +z2, +z3, +z4}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Smelt{z0, z1, z2, z3, z4}, w})), M.clash(x))
    case B.Moved{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Held{z0, z1, z2, z3, z4, z5, z6}, w})), M.clash(x))
    case B.Moved{B.Lanes{+z0, +z1, +z2, +z3, +z4}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Lanes{z0, z1, z2, z3, z4}, w})), M.clash(x))
    case B.Moved{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, w})), M.clash(x))
    case B.Moved{B.Flips{+z0, +z1, +z2, +z3}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Flips{z0, z1, z2, z3}, w})), M.clash(x))
    case B.Moved{B.Lift{+z0, +z1, +z2}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Lift{z0, z1, z2}, w})), M.clash(x))
    case B.Moved{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Tray{z0, z1, z2, z3, z4, z5}, w})), M.clash(x))
    case B.Moved{B.Still{}, w}:
      (x, y) = h
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.settle(i, B.Moved{B.Still{}, w})), M.clash(x))

def track_belt(aligned: Bool, +sp: U32, +ar: Bool, +rt: Game.Rot, +front: Maybe<&2, Nat>, +load: M.Load, +low: U32, +nap: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +ok: M.Yes(parts_ok(ro, parts, ro, k)), +es: M.Yes(U32.is_eq(sp, D.speed_of(D.flow(k)))), +ea: M.Yes(Bool.not(aligned)), +e: M.Yes(is_oven(role_of(ro, front))), +g: M.Yes(D.steps(D.flow(k), load)), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Rolled(ro, k, m, n, B.update(Some{B.Track{sp, ar, rt, front, aligned}}, B.Belt{load, low, nap}, parts, t, i, w)):
  match aligned:
    case True{}:
      Empty.absurd(Rolled(ro, k, m, n, B.update(Some{B.Track{sp, ar, rt, front, True{}}}, B.Belt{load, low, nap}, parts, t, i, w)), M.clash(ea))
    case False{}:
      %Equal.sym(U32, sp, D.speed_of(D.flow(k)), M.u32_sound(sp, D.speed_of(D.flow(k)), es)) : Rolled(ro, k, m, n, B.roll(load, nap, _, M.one(), parts, t, B.Lane{i, front, rt}, w))
      roll_belt(load, nap, parts, t, i, front, rt, w, ro, k, m, n, ok, e, g, h)

def steps_of(+k: D.Kit, +l: M.Load, +w: U32, +cl: M.Yes(D.closed(D.flow(k))), +h: M.Yes(D.has(D.fed_of(D.flow(k)), l, w))) -> M.Yes(D.steps(D.flow(k), l)):
  +a = D.rest_fine(D.rests_of(D.flow(k)), D.flow(k))
  +b = D.fed_fine(D.fed_of(D.flow(k)), D.flow(k))
  +c = D.moved_fine(D.moved_of(D.flow(k)), D.flow(k))
  M.left(D.steps(D.flow(k), l), D.fits(D.flow(k), l, w), fed_get(D.fed_of(D.flow(k)), k, l, w, h, M.left(b, c, M.right(a, b && c, cl))))

def visit_belt(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, r: Maybe<&2, Role>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +er: {r == role(ro, i) : Maybe<&2, Role>}, +e: M.Yes(is_belt(r)),
  +su: Suits(ro, k, r, part), +a: At(k, Loaded{}, r, cell), +h: Fine(ro, k, Loaded{}, m, n, w)) ->
    Fine(ro, k, Gone{}, m, 1n+n, B.visit(cell, part, parts, t, i, w)):
  match cell part r:
    case Some{B.Belt{+load, +low, +nap}} Some{B.Track{+sp, +ar, +rt, +front, +al}} Some{Carries{}}:
      +x = U32.is_eq(sp, D.speed_of(D.flow(k)))
      +y = B.same_rot(rt, D.rot_of(k))
      +z = is_oven(role_of(ro, front))
      +s2 = M.right(x, y && (Bool.not(al) && z), su)
      +s3 = M.right(y, Bool.not(al) && z, s2)
      settle_belt(B.update(Some{B.Track{sp, ar, rt, front, al}}, B.Belt{load, low, nap}, parts, t, i, w), i, ro, k, m, n, one, (%er : M.Yes(is_belt(_)); {==}),
        track_belt(al, sp, ar, rt, front, load, low, nap, parts, t, i, w, ro, k, m, n, ok, M.left(x, y && (Bool.not(al) && z), su), M.left(Bool.not(al), z, s3), M.right(Bool.not(al), z, s3),
          steps_of(k, load, low, cl, M.right(Nat.is_eq(nap, 0n), D.has(D.fed_of(D.flow(k)), load, low), a)), h))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Oven{+z0, +z1, +z2, +z3}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Oven{z0, z1, z2, z3}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Hub{+z0}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Hub{z0}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Cross{+z0}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Cross{z0}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Span{+z0, +z1, +z2, +z3, +z4}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Span{z0, z1, z2, z3, z4}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Gate{+z0, +z1, +z2}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Gate{z0, z1, z2}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Lifter{+z0, +z1, +z2}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Lifter{z0, z1, z2}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Stack{+z0, +z1, +z2}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Stack{z0, z1, z2}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Sink{}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Sink{}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} Some{B.Fixed{}} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, Some{B.Fixed{}}, parts, t, i, w)), M.clash(su))
    case Some{B.Belt{+load, +low, +nap}} None{} Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Belt{load, low, nap}}, None{}, parts, t, i, w)), su)
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Smelt{z0, z1, z2, z3, z4}}, q, parts, t, i, w)), M.clash(a))
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, q, parts, t, i, w)), M.clash(a))
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Lanes{z0, z1, z2, z3, z4}}, q, parts, t, i, w)), M.clash(a))
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, q, parts, t, i, w)), M.clash(a))
    case Some{B.Flips{+z0, +z1, +z2, +z3}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Flips{z0, z1, z2, z3}}, q, parts, t, i, w)), M.clash(a))
    case Some{B.Lift{+z0, +z1, +z2}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Lift{z0, z1, z2}}, q, parts, t, i, w)), M.clash(a))
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, q, parts, t, i, w)), M.clash(a))
    case Some{B.Still{}} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(Some{B.Still{}}, q, parts, t, i, w)), M.clash(a))
    case None{} +q Some{Carries{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(None{}, q, parts, t, i, w)), a)
    case +c +q None{}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(c, q, parts, t, i, w)), M.clash(e))
    case +c +q Some{Side{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(c, q, parts, t, i, w)), M.clash(e))
    case +c +q Some{Starved{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(c, q, parts, t, i, w)), M.clash(e))
    case +c +q Some{Idle{}}:
      Empty.absurd(Fine(ro, k, Gone{}, m, 1n+n, B.visit(c, q, parts, t, i, w)), M.clash(e))

# ---- The other blocks' updates ----

def Kept(+ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +r: Maybe<&2, Role>, v: B.Moved) -> Data:
  match v:
    case B.Moved{c, w}:
      M.Both(At(k, p, r, Some{c}), Fine(ro, k, p, m, n, w))

# Nothing leaves the side belt.
def no_exit(b: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +a: M.Item, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(open_tick(p)), +e: M.Yes(is_belt(role_of(ro, front))), +ea: M.Yes(Bool.not(D.early_of(D.flow(k)))), +s: M.Yes(sideways(M.meet(0n, rt, D.rot_of(k)))),
  +h: Fine(ro, k, p, m, n, w)) -> {None{} == B.exits(b, parts, t, B.Lane{i, front, rt}, a, w) : Maybe<&2, B.Work>}:
  match b:
    case True{}:
      no_give(front, parts, t, rt, B.From{i, True{}, False{}, False{}, False{}, False{}}, a, w, ro, k, p, m, n, cl, ok, o, e, ea, s, h)
    case False{}:
      {==}

def roll_side(load: M.Load, +nap: Nat, +sp: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rt: Game.Rot, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(open_tick(p)), +e: M.Yes(is_belt(role_of(ro, front))), +ea: M.Yes(Bool.not(D.early_of(D.flow(k)))), +s: M.Yes(sideways(M.meet(0n, rt, D.rot_of(k)))),
  +h: Fine(ro, k, p, m, n, w)) -> Kept(ro, k, p, m, n, Some{Side{}}, B.roll(load, nap, sp, lim, parts, t, B.Lane{i, front, rt}, w)):
  match load:
    case M.Empty{}:
      ({==}, h)
    case M.One{+a, +x}:
      +y = M.lead(x, sp, lim)
      %no_exit(U32.is_le(M.one(), y), parts, t, i, front, rt, a, w, ro, k, p, m, n, cl, ok, o, e, ea, s, h) : Kept(ro, k, p, m, n, Some{Side{}}, B.one.go(_, a, y, w))
      ({==}, h)
    case M.Two{+a, +x, +b, +q}:
      +y = M.lead(x, sp, lim)
      %no_exit(U32.is_le(M.one(), y), parts, t, i, front, rt, a, w, ro, k, p, m, n, cl, ok, o, e, ea, s, h) : Kept(ro, k, p, m, n, Some{Side{}}, B.two.go(_, a, y, b, q, sp, lim, parts, t, B.Lane{i, front, rt}, w))
      ({==}, h)
    case M.Three{+a, +x, +b, +q, +c, +r}:
      +y = M.lead(x, sp, lim)
      %no_exit(U32.is_le(M.one(), y), parts, t, i, front, rt, a, w, ro, k, p, m, n, cl, ok, o, e, ea, s, h) : Kept(ro, k, p, m, n, Some{Side{}}, B.three.go(_, a, y, b, q, c, r, sp, lim, parts, t, B.Lane{i, front, rt}, w))
      ({==}, h)

def update_side(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(open_tick(p)), +su: Suits(ro, k, Some{Side{}}, part), +h: Fine(ro, k, p, m, n, w)) ->
    Kept(ro, k, p, m, n, Some{Side{}}, B.update(part, c, parts, t, i, w)):
  match part c:
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Belt{+load, +low, +nap}:
      +x = is_belt(role_of(ro, front))
      +y = Bool.not(D.early_of(D.flow(k)))
      +z = sideways(M.meet(0n, rt, D.rot_of(k)))
      +s2 = M.right(x, y && z, su)
      roll_side(load, nap, sp, B.limit(al, front, B.cells_of(w)), parts, t, i, front, rt, w, ro, k, p, m, n, cl, ok, o, M.left(x, y && z, su), M.left(y, z, s2), M.right(y, z, s2), h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      ({==}, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      ({==}, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      ({==}, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      ({==}, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Flips{+z0, +z1, +z2, +z3}:
      ({==}, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Lift{+z0, +z1, +z2}:
      ({==}, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      ({==}, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Still{}:
      ({==}, h)
    case Some{B.Oven{+z0, +z1, +z2, +z3}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Oven{z0, z1, z2, z3}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Hub{+z0}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Hub{z0}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Cross{+z0}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Cross{z0}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Span{z0, z1, z2, z3, z4}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Gate{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Gate{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Lifter{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Lifter{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Stack{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Stack{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Sink{}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Sink{}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Fixed{}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(Some{B.Fixed{}}, c, parts, t, i, w)), M.clash(su))
    case None{} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Side{}}, B.update(None{}, c, parts, t, i, w)), su)

# The smelter never has both items, so it doesn't start.
def cook_none(ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +pr: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +item: M.Item, +h: M.Yes(missing(item, coal, sand))) ->
    {B.Moved{B.Smelt{coal, sand, made, pr, turn}, w} == B.cook(ready, coal, sand, made, pr, turn, gain, full, parts, t, me, near, w) : B.Moved}:
  match ready coal sand item:
    case False{} c s it:
      {==}
    case True{} 0n s it:
      {==}
    case True{} 1n+c 0n it:
      {==}
    case True{} 1n+c 1n it:
      {==}
    case True{} 1n++c 2n++s M.Coal{}:
      Empty.absurd({B.Moved{B.Smelt{1n+c, 2n+s, made, pr, turn}, w} == B.cook(True{}, 1n+c, 2n+s, made, pr, turn, gain, full, parts, t, me, near, w) : B.Moved}, M.clash(h))
    case True{} 1n++c 2n++s M.Sand{}:
      Empty.absurd({B.Moved{B.Smelt{1n+c, 2n+s, made, pr, turn}, w} == B.cook(True{}, 1n+c, 2n+s, made, pr, turn, gain, full, parts, t, me, near, w) : B.Moved}, M.clash(h))
    case True{} 1n++c 2n++s M.Silicon{}:
      Empty.absurd({B.Moved{B.Smelt{1n+c, 2n+s, made, pr, turn}, w} == B.cook(True{}, 1n+c, 2n+s, made, pr, turn, gain, full, parts, t, me, near, w) : B.Moved}, M.clash(h))

def dump_none(fire: Bool, +coal: Nat, +sand: Nat, +pr: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.Moved{B.Smelt{coal, sand, 0n, pr, turn}, w} == B.dump(fire, parts, t, me, near, B.Moved{B.Smelt{coal, sand, 0n, pr, turn}, w}) : B.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

def update_oven(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +su: Suits(ro, k, Some{Starved{}}, part), +a: M.Yes(oven_ok(k, c)), +h: Fine(ro, k, p, m, n, w)) ->
    Kept(ro, k, p, m, n, Some{Starved{}}, B.update(part, c, parts, t, i, w)):
  match part c:
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Smelt{+coal, +sand, 0n, +pr, +turn}:
      %cook_none(po && (B.warm_of(t) && True{}), coal, sand, 0n, pr, turn, ga, fu, parts, t, i, ne, w, D.item_of(D.flow(k)), a) :
        Kept(ro, k, p, m, n, Some{Starved{}}, B.dump(B.fire_of(t), parts, t, i, ne, _))
      %dump_none(B.fire_of(t), coal, sand, pr, turn, parts, t, i, ne, w) : Kept(ro, k, p, m, n, Some{Starved{}}, _)
      (a, h)
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Smelt{+coal, +sand, 1n++made, +pr, +turn}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Smelt{coal, sand, 1n+made, pr, turn}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Belt{+z0, +z1, +z2}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Belt{z0, z1, z2}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Lift{+z0, +z1, +z2}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Lift{z0, z1, z2}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w)), M.clash(a))
    case Some{B.Oven{+po, +ga, +fu, +ne}} B.Still{}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Oven{po, ga, fu, ne}}, B.Still{}, parts, t, i, w)), M.clash(a))
    case Some{B.Track{+z0, +z1, +z2, +z3, +z4}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Track{z0, z1, z2, z3, z4}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Hub{+z0}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Hub{z0}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Cross{+z0}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Cross{z0}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Span{z0, z1, z2, z3, z4}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Gate{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Gate{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Lifter{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Lifter{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Stack{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Stack{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Sink{}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Sink{}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Fixed{}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(Some{B.Fixed{}}, c, parts, t, i, w)), M.clash(su))
    case None{} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Starved{}}, B.update(None{}, c, parts, t, i, w)), su)

def roll_idle(load: M.Load, +nap: Nat, +sp: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +a: M.Yes(no_load(load)), +h: Fine(ro, k, p, m, n, w)) -> Kept(ro, k, p, m, n, Some{Idle{}}, B.roll(load, nap, sp, lim, parts, t, ln, w)):
  match load:
    case M.Empty{}:
      ({==}, h)
    case M.One{+b, +x}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.roll(M.One{b, x}, nap, sp, lim, parts, t, ln, w)), M.clash(a))
    case M.Two{+b, +x, +c, +y}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.roll(M.Two{b, x, c, y}, nap, sp, lim, parts, t, ln, w)), M.clash(a))
    case M.Three{+b, +x, +c, +y, +d, +z}:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.roll(M.Three{b, x, c, y, d, z}, nap, sp, lim, parts, t, ln, w)), M.clash(a))

def update_idle(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +su: Suits(ro, k, Some{Idle{}}, part), +a: M.Yes(idle_ok(c)), +h: Fine(ro, k, p, m, n, w)) ->
    Kept(ro, k, p, m, n, Some{Idle{}}, B.update(part, c, parts, t, i, w)):
  match part c:
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Belt{+load, +low, +nap}:
      roll_idle(load, nap, sp, B.limit(al, front, B.cells_of(w)), parts, t, B.Lane{i, front, rt}, w, ro, k, p, m, n, a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      (a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      (a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      (a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      (a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Flips{+z0, +z1, +z2, +z3}:
      (a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Lift{+z0, +z1, +z2}:
      (a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      (a, h)
    case Some{B.Track{+sp, +ar, +rt, +front, +al}} B.Still{}:
      (a, h)
    case Some{B.Sink{}} c:
      (a, h)
    case Some{B.Fixed{}} c:
      (a, h)
    case Some{B.Oven{+z0, +z1, +z2, +z3}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(Some{B.Oven{z0, z1, z2, z3}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Hub{+z0}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(Some{B.Hub{z0}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Cross{+z0}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(Some{B.Cross{z0}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Span{+z0, +z1, +z2, +z3, +z4}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(Some{B.Span{z0, z1, z2, z3, z4}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Gate{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(Some{B.Gate{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Lifter{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(Some{B.Lifter{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case Some{B.Stack{+z0, +z1, +z2}} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(Some{B.Stack{z0, z1, z2}}, c, parts, t, i, w)), M.clash(su))
    case None{} +c:
      Empty.absurd(Kept(ro, k, p, m, n, Some{Idle{}}, B.update(None{}, c, parts, t, i, w)), su)

def sum_swap(+o: Nat, +r: Nat, +b: Nat) -> {Nat.add(r, Nat.add(o, b)) == Nat.add(Nat.add(o, r), b) : Nat}:
  Equal.trans(Nat, Nat.add(r, Nat.add(o, b)), Nat.add(o, Nat.add(r, b)), Nat.add(Nat.add(o, r), b), A.add_left_comm(r, o, b),
    Equal.sym(Nat, Nat.add(Nat.add(o, r), b), Nat.add(o, Nat.add(r, b)), A.add_assoc(o, r, b)))

def belts_rev(+ro: +List<Role>, acc: +List<Nat>, +bs: +List<Nat>) -> {belts(ro, List.reverse.go(&2, Nat, acc, bs)) == Nat.add(belts(ro, acc), belts(ro, bs)) : Nat}:
  match acc:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +o = M.ones(is_belt(role(ro, x)))
      Equal.trans(Nat, belts(ro, List.reverse.go(&2, Nat, r, x <> bs)), Nat.add(belts(ro, r), Nat.add(o, belts(ro, bs))), Nat.add(Nat.add(o, belts(ro, r)), belts(ro, bs)),
        belts_rev(ro, r, x <> bs), sum_swap(o, belts(ro, r), belts(ro, bs)))

def belts_go(+ro: +List<Role>, r: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {belts(ro, M.swap.go(r, h, acc)) == Nat.add(Nat.add(M.ones(is_belt(role(ro, h))), belts(ro, r)), belts(ro, acc)) : Nat}:
  match r:
    case Nil{}:
      %Equal.sym(Nat, belts(ro, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(belts(ro, acc), 0n), belts_rev(ro, acc, Nil{})) : {Nat.add(M.ones(is_belt(role(ro, h))), _) == Nat.add(Nat.add(M.ones(is_belt(role(ro, h))), 0n), belts(ro, acc)) : Nat}
      %Equal.sym(Nat, Nat.add(belts(ro, acc), 0n), belts(ro, acc), A.add_zero(belts(ro, acc))) : {Nat.add(M.ones(is_belt(role(ro, h))), _) == Nat.add(Nat.add(M.ones(is_belt(role(ro, h))), 0n), belts(ro, acc)) : Nat}
      %Equal.sym(Nat, Nat.add(M.ones(is_belt(role(ro, h))), 0n), M.ones(is_belt(role(ro, h))), A.add_zero(M.ones(is_belt(role(ro, h))))) : {Nat.add(M.ones(is_belt(role(ro, h))), belts(ro, acc)) == Nat.add(_, belts(ro, acc)) : Nat}
      {==}
    case Con{+x, +rest}:
      +y = M.ones(is_belt(role(ro, x)))
      Equal.trans(Nat, belts(ro, M.swap.go(rest, x, h <> acc)), Nat.add(Nat.add(y, belts(ro, rest)), Nat.add(M.ones(is_belt(role(ro, h))), belts(ro, acc))),
        Nat.add(Nat.add(M.ones(is_belt(role(ro, h))), Nat.add(y, belts(ro, rest))), belts(ro, acc)), belts_go(ro, rest, x, h <> acc),
        sum_swap(M.ones(is_belt(role(ro, h))), Nat.add(y, belts(ro, rest)), belts(ro, acc)))

def belts_swap(+ro: +List<Role>, todo: +List<Nat>) -> {belts(ro, M.swap(todo)) == belts(ro, todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +s = Nat.add(M.ones(is_belt(role(ro, h))), belts(ro, r))
      Equal.trans(Nat, belts(ro, M.swap.go(r, h, Nil{})), Nat.add(s, 0n), s, belts_go(ro, r, h, Nil{}), A.add_zero(s))

def queue_other(gone: Bool, w: B.Work, +i: Nat, +c: B.Cell, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +no: M.No(is_belt(role(ro, i))),
  +a: At(k, p, role(ro, i), Some{c}), h: Fine(ro, k, p, m, n, w)) -> Fine(ro, k, p, m, n, B.requeue(gone, c, i, w)):
  match gone w:
    case True{} B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      (x, y) = h
      (z, u) = y
      (at_set(ro, cells, i, c, k, p, x, a), (Equal.trans(Nat, belts(ro, M.swap(todo)), belts(ro, todo), m, belts_swap(ro, todo), z), u))
    case False{} B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      (x, y) = h
      (z, u) = y
      (v, s) = u
      (at_set(ro, cells, i, c, k, p, x, a), (z, ((%Equal.sym(Bool, is_belt(role(ro, i)), False{}, no) : {Nat.add(M.ones(_), belts(ro, done)) == n : Nat}; v), s)))

def settle_other(r: B.Moved, +i: Nat, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +no: M.No(is_belt(role(ro, i))), h: Kept(ro, k, p, m, n, role(ro, i), r)) ->
    Fine(ro, k, p, m, n, B.settle(i, r)):
  match r:
    case B.Moved{+c, w}:
      (x, y) = h
      queue_other(B.cell_asleep(c), w, i, c, ro, k, p, m, n, no, x, y)

def drop_none(w: B.Work, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +part: Maybe<&2, B.Part>, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +no: M.No(is_belt(role(ro, i))), h: Fine(ro, k, p, m, n, w)) ->
    Fine(ro, k, p, m, n, B.visit(None{}, part, parts, t, i, w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      (x, y) = h
      (z, u) = y
      (v, s) = u
      (x, (z, ((%Equal.sym(Bool, is_belt(role(ro, i)), False{}, no) : {Nat.add(M.ones(_), belts(ro, done)) == n : Nat}; v), s)))

def kept_as(+r: Maybe<&2, Role>, +i: Nat, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +er: {r == role(ro, i) : Maybe<&2, Role>}, +v: B.Moved, h: Kept(ro, k, p, m, n, r, v)) -> Kept(ro, k, p, m, n, role(ro, i), v):
  %er : Kept(ro, k, p, m, n, _, v)
  h

def visit_other(r: Maybe<&2, Role>, cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +o: M.Yes(open_tick(p)), +er: {r == role(ro, i) : Maybe<&2, Role>}, +no: M.No(is_belt(r)), +nn: M.No(is_belt(role(ro, i))),
  +su: Suits(ro, k, r, part), +a: At(k, p, r, cell), +h: Fine(ro, k, p, m, n, w)) ->
    Fine(ro, k, p, m, n, B.visit(cell, part, parts, t, i, w)):
  match r cell:
    case None{} None{}:
      drop_none(w, i, parts, t, part, ro, k, p, m, n, nn, h)
    case None{} Some{+c}:
      Empty.absurd(Fine(ro, k, p, m, n, B.visit(Some{c}, part, parts, t, i, w)), a)
    case Some{+q} None{}:
      Empty.absurd(Fine(ro, k, p, m, n, B.visit(None{}, part, parts, t, i, w)), a)
    case Some{Carries{}} Some{+c}:
      Empty.absurd(Fine(ro, k, p, m, n, B.visit(Some{c}, part, parts, t, i, w)), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case Some{Side{}} Some{+c}:
      settle_other(B.update(part, c, parts, t, i, w), i, ro, k, p, m, n, nn, kept_as(Some{Side{}}, i, ro, k, p, m, n, er, B.update(part, c, parts, t, i, w), update_side(part, c, parts, t, i, w, ro, k, p, m, n, cl, ok, o, su, h)))
    case Some{Starved{}} Some{+c}:
      settle_other(B.update(part, c, parts, t, i, w), i, ro, k, p, m, n, nn, kept_as(Some{Starved{}}, i, ro, k, p, m, n, er, B.update(part, c, parts, t, i, w), update_oven(part, c, parts, t, i, w, ro, k, p, m, n, su, a, h)))
    case Some{Idle{}} Some{+c}:
      settle_other(B.update(part, c, parts, t, i, w), i, ro, k, p, m, n, nn, kept_as(Some{Idle{}}, i, ro, k, p, m, n, er, B.update(part, c, parts, t, i, w), update_idle(part, c, parts, t, i, w, ro, k, p, m, n, su, a, h)))

# ---- A whole tick ----

# In the middle of the updates: the carrying belt still waits for its turn, or
# has had it.
def Busy(+ro: +List<Role>, +k: D.Kit, +w: B.Work) -> Type:
  Fine(ro, k, Loaded{}, 1n, 0n, w) | Fine(ro, k, Gone{}, 0n, 1n, w)

# The end of the updates: out of rounds, or the belt has moved on. No silicon left.
def Ended(+ro: +List<Role>, +k: D.Kit, w: B.Work) -> Data:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      match lost:
        case True{}:
          {sold == 0n : Nat}
        case False{}:
          M.Both({sold == 0n : Nat}, M.Both(M.Yes(spots(ro, cells, k, Gone{})), {belts(ro, List.reverse.go(&2, Nat, done, todo)) == 1n : Nat}))

def popped(+cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ro: +List<Role>, +k: D.Kit, +p: Phase, +m: Nat, +n: Nat, +b: Bool,
  +eb: {is_belt(role(ro, i)) == b : Bool}, h: Fine(ro, k, p, Nat.add(M.ones(b), m), n, B.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    Fine(ro, k, p, m, n, B.Work{cells, done, rest, sold, wrong, lost}):
  (x, y) = h
  (z, u) = y
  (x, (A.add_cancel_l(M.ones(b), belts(ro, rest), m, (%eb : {Nat.add(M.ones(_), belts(ro, rest)) == Nat.add(M.ones(b), m) : Nat}; z)), u))

def none_left(+cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ro: +List<Role>, +k: D.Kit, +p: Phase, +n: Nat,
  +eb: {is_belt(role(ro, i)) == True{} : Bool}, h: Fine(ro, k, p, 0n, n, B.Work{cells, done, i <> rest, sold, wrong, lost})) -> Empty:
  (x, y) = h
  (z, u) = y
  A.succ_zero(belts(ro, rest), (%eb : {Nat.add(M.ones(_), belts(ro, rest)) == 0n : Nat}; z))

def visit_busy(b: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +parts: +List<B.Part>, +t: B.Tick, +ro: +List<Role>, +k: D.Kit,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), +eb: {is_belt(role(ro, i)) == b : Bool}, h: Busy(ro, k, B.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    Busy(ro, k, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match b h:
    case True{} Inl{+x}:
      +y = {popped(cells, done, i, rest, sold, wrong, lost, ro, k, Loaded{}, 0n, 0n, True{}, eb, x) : Fine(ro, k, Loaded{}, 0n, 0n, B.Work{cells, done, rest, sold, wrong, lost})}
      Inr{visit_belt(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), role(ro, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, ro, k, 0n, 0n, cl, ok, one, {==}, eb,
        part_get(ro, parts, i, ro, k, ok), at_get(ro, cells, i, k, Loaded{}, M.fst(M.Yes(spots(ro, cells, k, Loaded{})), M.Both({belts(ro, rest) == 0n : Nat}, M.Both({belts(ro, done) == 0n : Nat}, {sold == 0n : Nat})), y)), y)}
    case True{} Inr{+x}:
      Empty.absurd(Busy(ro, k, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})),
        none_left(cells, done, i, rest, sold, wrong, lost, ro, k, Gone{}, 1n, eb, x))
    case False{} Inl{+x}:
      +y = {popped(cells, done, i, rest, sold, wrong, lost, ro, k, Loaded{}, 1n, 0n, False{}, eb, x) : Fine(ro, k, Loaded{}, 1n, 0n, B.Work{cells, done, rest, sold, wrong, lost})}
      Inl{visit_other(role(ro, i), List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, ro, k, Loaded{}, 1n, 0n, cl, ok, {==}, {==}, eb, eb,
        part_get(ro, parts, i, ro, k, ok), at_get(ro, cells, i, k, Loaded{}, M.fst(M.Yes(spots(ro, cells, k, Loaded{})), M.Both({belts(ro, rest) == 1n : Nat}, M.Both({belts(ro, done) == 0n : Nat}, {sold == 0n : Nat})), y)), y)}
    case False{} Inr{+x}:
      +y = {popped(cells, done, i, rest, sold, wrong, lost, ro, k, Gone{}, 0n, 1n, False{}, eb, x) : Fine(ro, k, Gone{}, 0n, 1n, B.Work{cells, done, rest, sold, wrong, lost})}
      Inr{visit_other(role(ro, i), List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, ro, k, Gone{}, 0n, 1n, cl, ok, {==}, {==}, eb, eb,
        part_get(ro, parts, i, ro, k, ok), at_get(ro, cells, i, k, Gone{}, M.fst(M.Yes(spots(ro, cells, k, Gone{})), M.Both({belts(ro, rest) == 0n : Nat}, M.Both({belts(ro, done) == 1n : Nat}, {sold == 0n : Nat})), y)), y)}

def nothing_sold(+cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ro: +List<Role>, +k: D.Kit, h: Busy(ro, k, B.Work{cells, done, todo, sold, wrong, lost})) -> {sold == 0n : Nat}:
  match h:
    case Inl{x}:
      (a, b) = x
      (c, d) = b
      (e, f) = d
      f
    case Inr{x}:
      (a, b) = x
      (c, d) = b
      (e, f) = d
      f

def ended(lost: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +ro: +List<Role>, +k: D.Kit, h: Busy(ro, k, B.Work{cells, done, Nil{}, sold, wrong, lost})) ->
    Ended(ro, k, B.Work{cells, done, Nil{}, sold, wrong, lost}):
  match lost h:
    case True{} h:
      nothing_sold(cells, done, Nil{}, sold, wrong, True{}, ro, k, h)
    case False{} Inl{x}:
      (a, b) = x
      (c, d) = b
      Empty.absurd(Ended(ro, k, B.Work{cells, done, Nil{}, sold, wrong, False{}}), A.zero_succ(0n, c))
    case False{} Inr{x}:
      (a, b) = x
      (c, d) = b
      (e, f) = d
      (f, (a, Equal.trans(Nat, belts(ro, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(belts(ro, done), 0n), 1n, belts_rev(ro, done, Nil{}),
        Equal.trans(Nat, Nat.add(belts(ro, done), 0n), belts(ro, done), 1n, A.add_zero(belts(ro, done)), e))))

def run_busy(fuel: Nat, w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +ro: +List<Role>, +k: D.Kit,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), h: Busy(ro, k, w)) -> Ended(ro, k, B.run(fuel, parts, t, w)):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ended(lost, cells, done, sold, wrong, ro, k, h)
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      nothing_sold(cells, done, i <> rest, sold, wrong, lost, ro, k, h)
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ended(lost, cells, done, sold, wrong, ro, k, h)
    case 1n+f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      run_busy(f, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}), parts, t, ro, k, cl, ok, one,
        visit_busy(is_belt(role(ro, i)), cells, done, i, rest, sold, wrong, lost, parts, t, ro, k, cl, ok, one, {==}, h))

# The state between ticks: faulty for good, or the belt has a load of the list.
def Ready(+ro: +List<Role>, +k: D.Kit, +p: Phase, s: B.State) -> Data:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      match fault:
        case True{}:
          Unit
        case False{}:
          M.Both(M.Yes(spots(ro, cells, k, p)), {belts(ro, order) == 1n : Nat})

# What a tick leaves: no silicon, and the next state is ready.
def Dry(+ro: +List<Role>, +k: D.Kit, r: B.After) -> Data:
  match r:
    case B.After{s, report}:
      M.Both({M.silicon_in(report) == 0n : Nat}, Ready(ro, k, Gone{}, s))

def close_dry(p: B.Pour, +clock: Nat, +ro: +List<Role>, +k: D.Kit, h: Ended(ro, k, B.work_of(p))) -> Dry(ro, k, B.close(p, clock, False{})):
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, +sold, wrong, True{}}}:
      ({==}, Unit{})
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, +sold, True{}, False{}}}:
      ({==}, Unit{})
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, +sold, False{}, False{}}}:
      (a, b) = h
      (a, b)

def close_fault(p: B.Pour, +clock: Nat, +ro: +List<Role>, +k: D.Kit) -> Dry(ro, k, B.close(p, clock, True{})):
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      ({==}, Unit{})

def ran_dry(p: B.Pour, +parts: +List<B.Part>, +t: B.Tick, +clock: Nat, +ro: +List<Role>, +k: D.Kit,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)), h: Fine(ro, k, Loaded{}, 1n, 0n, B.work_of(p))) ->
    Dry(ro, k, B.close(B.ran(parts, t, p), clock, False{})):
  match p:
    case B.Pour{levels, coal, sand, +w}:
      +v = B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, w)
      close_dry(B.Pour{levels, coal, sand, v}, clock, ro, k, run_busy(Nat.mul(4n, List.length(&2, B.Part, parts)), w, parts, t, ro, k, cl, ok, one, Inl{h}))

def levels_of(s: B.State) -> +List<Nat>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      levels

def tick_dry(s: B.State, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +bs: +List<Bool>, +ro: +List<Role>, +k: D.Kit,
  +cl: M.Yes(D.closed(D.flow(k))), +ok: M.Yes(parts_ok(ro, parts, ro, k)), +one: M.Yes(Nat.is_le(carriers(ro), 1n)),
  +a: M.Yes(turns_ok(feeds, bs, levels_of(s), ro, k)), +e: M.Yes(some_back(feeds, bs, ro, k)), h: Ready(ro, k, Before{}, s)) ->
    Dry(ro, k, B.tick(B.Plant{parts, S.loaded(feeds, bs)}, s)):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, True{}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      close_fault(B.ran(parts, t, B.pour(S.loaded(feeds, bs), parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), now, ro, k)
    case B.State{+cells, +order, +levels, +clock, +warm, False{}}:
      (x, y) = h
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      ran_dry(B.pour(S.loaded(feeds, bs), parts, t, levels, acc), parts, t, now, ro, k, cl, ok, one,
        pour_fine(feeds, bs, levels, acc, parts, t, ro, k, Before{}, 1n, 0n, cl, ok, {==}, one, a, e, (x, (y, ({==}, {==})))))

# ---- The first tick ----
# The item from behind comes from the first tick on, the other one from the
# second: at the start the gap at the belt's side is open. Until then the side
# belt is a belt that stays empty.

def hush(r: Role) -> Role:
  match r:
    case Side{}:
      Idle{}
    case Carries{}:
      Carries{}
    case Starved{}:
      Starved{}
    case Idle{}:
      Idle{}

def hushed(ro: +List<Role>) -> +List<Role>:
  match ro:
    case Nil{}:
      Nil{}
    case Con{r, rest}:
      hush(r) <> hushed(rest)

def hush_belt(r: Role) -> {is_belt(Some{r}) == is_belt(Some{hush(r)}) : Bool}:
  match r:
    case Side{}:
      {==}
    case Carries{}:
      {==}
    case Starved{}:
      {==}
    case Idle{}:
      {==}

def hush_oven(r: Role) -> {is_oven(Some{r}) == is_oven(Some{hush(r)}) : Bool}:
  match r:
    case Side{}:
      {==}
    case Carries{}:
      {==}
    case Starved{}:
      {==}
    case Idle{}:
      {==}

def belt_hush(ro: +List<Role>, i: Nat) -> {is_belt(role(ro, i)) == is_belt(role(hushed(ro), i)) : Bool}:
  match ro i:
    case Nil{} i:
      {==}
    case Con{r, rest} 0n:
      hush_belt(r)
    case Con{r, rest} 1n+j:
      belt_hush(rest, j)

def oven_hush(ro: +List<Role>, i: Nat) -> {is_oven(role(ro, i)) == is_oven(role(hushed(ro), i)) : Bool}:
  match ro i:
    case Nil{} i:
      {==}
    case Con{r, rest} 0n:
      hush_oven(r)
    case Con{r, rest} 1n+j:
      oven_hush(rest, j)

def oven_hush_of(+ro: +List<Role>, i: Maybe<&2, Nat>) -> {is_oven(role_of(ro, i)) == is_oven(role_of(hushed(ro), i)) : Bool}:
  match i:
    case None{}:
      {==}
    case Some{j}:
      oven_hush(ro, j)

def belt_hush_of(+ro: +List<Role>, i: Maybe<&2, Nat>) -> {is_belt(role_of(ro, i)) == is_belt(role_of(hushed(ro), i)) : Bool}:
  match i:
    case None{}:
      {==}
    case Some{j}:
      belt_hush(ro, j)

def belts_hush(+ro: +List<Role>, ks: +List<Nat>) -> {belts(ro, ks) == belts(hushed(ro), ks) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{+i, +rest}:
      %belt_hush(ro, i) : {belts(ro, i <> rest) == Nat.add(M.ones(_), belts(hushed(ro), rest)) : Nat}
      %belts_hush(ro, rest) : {belts(ro, i <> rest) == Nat.add(M.ones(is_belt(role(ro, i))), _) : Nat}
      {==}

def carriers_hush(ro: +List<Role>) -> {carriers(ro) == carriers(hushed(ro)) : Nat}:
  match ro:
    case Nil{}:
      {==}
    case Con{+r, +rest}:
      %hush_belt(r) : {carriers(r <> rest) == Nat.add(M.ones(_), carriers(hushed(rest))) : Nat}
      %carriers_hush(rest) : {carriers(r <> rest) == Nat.add(M.ones(is_belt(Some{r})), _) : Nat}
      {==}

def side_idle(p: B.Part, +ro: +List<Role>, +k: D.Kit, +h: M.Yes(side_part(ro, k, p))) -> M.Yes(idle_part(p)):
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      {==}
    case B.Oven{+z0, +z1, +z2, +z3}:
      Empty.absurd(M.Yes(idle_part(B.Oven{z0, z1, z2, z3})), M.clash(h))
    case B.Hub{+z0}:
      Empty.absurd(M.Yes(idle_part(B.Hub{z0})), M.clash(h))
    case B.Cross{+z0}:
      Empty.absurd(M.Yes(idle_part(B.Cross{z0})), M.clash(h))
    case B.Span{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(M.Yes(idle_part(B.Span{z0, z1, z2, z3, z4})), M.clash(h))
    case B.Gate{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(idle_part(B.Gate{z0, z1, z2})), M.clash(h))
    case B.Lifter{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(idle_part(B.Lifter{z0, z1, z2})), M.clash(h))
    case B.Stack{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(idle_part(B.Stack{z0, z1, z2})), M.clash(h))
    case B.Sink{}:
      Empty.absurd(M.Yes(idle_part(B.Sink{})), M.clash(h))
    case B.Fixed{}:
      Empty.absurd(M.Yes(idle_part(B.Fixed{})), M.clash(h))

def carrier_hush(p: B.Part, +ro: +List<Role>, +a: M.Item, +r: Game.Rot, +e: Bool, +g: Bool, +h: M.Yes(carrier_part(ro, D.Kit{D.Flow{a, e}, r}, p))) -> M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, p)):
  match p:
    case B.Track{+speed, +armored, +rot, +front, +aligned}:
      %oven_hush_of(ro, front) : M.Yes(U32.is_eq(speed, 18790482) && (B.same_rot(rot, r) && (Bool.not(aligned) && _)))
      h
    case B.Oven{+z0, +z1, +z2, +z3}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Oven{z0, z1, z2, z3})), M.clash(h))
    case B.Hub{+z0}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Hub{z0})), M.clash(h))
    case B.Cross{+z0}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Cross{z0})), M.clash(h))
    case B.Span{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Span{z0, z1, z2, z3, z4})), M.clash(h))
    case B.Gate{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Gate{z0, z1, z2})), M.clash(h))
    case B.Lifter{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Lifter{z0, z1, z2})), M.clash(h))
    case B.Stack{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Stack{z0, z1, z2})), M.clash(h))
    case B.Sink{}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Sink{})), M.clash(h))
    case B.Fixed{}:
      Empty.absurd(M.Yes(carrier_part(hushed(ro), D.Kit{D.Flow{a, g}, r}, B.Fixed{})), M.clash(h))

def part_hush(x: Role, +p: B.Part, +ro: +List<Role>, +a: M.Item, +r: Game.Rot, +h: M.Yes(part_ok(ro, D.Kit{D.Flow{a, False{}}, r}, x, p))) -> M.Yes(part_ok(hushed(ro), D.Kit{D.Flow{a, True{}}, r}, hush(x), p)):
  match x:
    case Carries{}:
      carrier_hush(p, ro, a, r, False{}, True{}, h)
    case Side{}:
      side_idle(p, ro, D.Kit{D.Flow{a, False{}}, r}, h)
    case Starved{}:
      h
    case Idle{}:
      h

def parts_hush(rs: +List<Role>, ps: +List<B.Part>, +ro: +List<Role>, +a: M.Item, +r: Game.Rot, +h: M.Yes(parts_ok(rs, ps, ro, D.Kit{D.Flow{a, False{}}, r}))) ->
    M.Yes(parts_ok(hushed(rs), ps, hushed(ro), D.Kit{D.Flow{a, True{}}, r})):
  match rs ps:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{p, more}:
      Empty.absurd(M.Yes(parts_ok(Nil{}, p <> more, hushed(ro), D.Kit{D.Flow{a, True{}}, r})), M.clash(h))
    case Con{x, rest} Nil{}:
      Empty.absurd(M.Yes(parts_ok(hush(x) <> hushed(rest), Nil{}, hushed(ro), D.Kit{D.Flow{a, True{}}, r})), M.clash(h))
    case Con{+x, +rest} Con{+p, +more}:
      +k = {D.Kit{D.Flow{a, False{}}, r} : D.Kit}
      M.joined(part_ok(hushed(ro), D.Kit{D.Flow{a, True{}}, r}, hush(x), p), parts_ok(hushed(rest), more, hushed(ro), D.Kit{D.Flow{a, True{}}, r}),
        part_hush(x, p, ro, a, r, M.left(part_ok(ro, k, x, p), parts_ok(rest, more, ro, k), h)),
        parts_hush(rest, more, ro, a, r, M.right(part_ok(ro, k, x, p), parts_ok(rest, more, ro, k), h)))

# ---- From the first tick to the others ----

def within_same(+k: D.Flow, +l: M.Load, +w: U32, +m: M.Load, -rest: +List<M.Load>, o: M.Yes(M.same_load(l, m)) | M.Yes(D.holds(rest, l)),
  +a: M.Yes(D.has(D.rests_of(k), m, w)), ih: M.Yes(D.holds(rest, l)) -> M.Yes(D.has(D.rests_of(k), l, w))) -> M.Yes(D.has(D.rests_of(k), l, w)):
  match o:
    case Inl{+e}:
      %Equal.sym(M.Load, l, m, M.load_sound(l, m, e)) : M.Yes(D.has(D.rests_of(k), _, w))
      a
    case Inr{h}:
      ih(h)

def within_here(ls: +List<M.Load>, +k: D.Flow, +l: M.Load, +w: U32, +h: M.Yes(D.holds(ls, l)), +a: M.Yes(D.within_shelf(ls, w, k))) -> M.Yes(D.has(D.rests_of(k), l, w)):
  match ls:
    case Nil{}:
      Empty.absurd(M.Yes(D.has(D.rests_of(k), l, w)), M.clash(h))
    case Con{+m, +rest}:
      within_same(k, l, w, m, rest, yes_or(M.same_load(l, m), D.holds(rest, l), h), M.left(D.has(D.rests_of(k), m, w), D.within_shelf(rest, w, k), a),
        g => within_here(rest, k, l, w, g, M.right(D.has(D.rests_of(k), m, w), D.within_shelf(rest, w, k), a)))

def within_pick(b: Bool, +ls: +List<M.Load>, +k: D.Flow, +l: M.Load, +w: U32, +v: U32, -rest: List<D.Shelf>, +eb: {D.quick(w, v) == b : Bool}, h: M.Yes(D.pick(b, ls, l, y => D.has(rest, y, w))), +a: M.Yes(D.within_shelf(ls, v, k)),
  ih: M.Yes(D.has(rest, l, w)) -> M.Yes(D.has(D.rests_of(k), l, w))) -> M.Yes(D.has(D.rests_of(k), l, w)):
  match b:
    case True{}:
      within_here(ls, k, l, w, h, (%Equal.sym(U32, w, v, D.quick_sound(w, v, eb)) : M.Yes(D.within_shelf(ls, _, k)); a))
    case False{}:
      ih(h)

def within_get(xs: List<D.Shelf>, +k: D.Flow, +l: M.Load, +w: U32, +h: M.Yes(D.has(xs, l, w)), +a: M.Yes(D.within(xs, k))) -> M.Yes(D.has(D.rests_of(k), l, w)):
  match xs:
    case Nil{}:
      Empty.absurd(M.Yes(D.has(D.rests_of(k), l, w)), M.clash(h))
    case Con{D.Shelf{+v, +ls}, rest}:
      within_pick(D.quick(w, v), ls, k, l, w, v, rest, {==}, h, M.left(D.within_shelf(ls, v, k), D.within(rest, k), a),
        g => within_get(rest, k, l, w, g, M.right(D.within_shelf(ls, v, k), D.within(rest, k), a)))

def spot_on(x: Role, c: B.Cell, +a: M.Item, +r: Game.Rot, +n: M.Yes(D.within(D.moved_of(D.Flow{a, True{}}), D.Flow{a, False{}})),
  +h: M.Yes(spot(D.Kit{D.Flow{a, True{}}, r}, Gone{}, hush(x), c))) -> M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, x, c)):
  match x c:
    case Carries{} B.Belt{+load, +low, +nap}:
      +b = Nat.is_eq(nap, 0n)
      M.joined(b, D.has(D.rests_of(D.Flow{a, False{}}), load, low), M.left(b, D.has(D.moved_of(D.Flow{a, True{}}), load, low), h),
        within_get(D.moved_of(D.Flow{a, True{}}), D.Flow{a, False{}}, load, low, M.right(b, D.has(D.moved_of(D.Flow{a, True{}}), load, low), h), n))
    case Carries{} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Smelt{z0, z1, z2, z3, z4})), M.clash(h))
    case Carries{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Held{z0, z1, z2, z3, z4, z5, z6})), M.clash(h))
    case Carries{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Lanes{z0, z1, z2, z3, z4})), M.clash(h))
    case Carries{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7})), M.clash(h))
    case Carries{} B.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Flips{z0, z1, z2, z3})), M.clash(h))
    case Carries{} B.Lift{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Lift{z0, z1, z2})), M.clash(h))
    case Carries{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Tray{z0, z1, z2, z3, z4, z5})), M.clash(h))
    case Carries{} B.Still{}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Carries{}, B.Still{})), M.clash(h))
    case Side{} c:
      {==}
    case Starved{} B.Smelt{coal, sand, made, progress, turn}:
      h
    case Starved{} B.Belt{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Belt{z0, z1, z2})), M.clash(h))
    case Starved{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Held{z0, z1, z2, z3, z4, z5, z6})), M.clash(h))
    case Starved{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Lanes{z0, z1, z2, z3, z4})), M.clash(h))
    case Starved{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7})), M.clash(h))
    case Starved{} B.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Flips{z0, z1, z2, z3})), M.clash(h))
    case Starved{} B.Lift{+z0, +z1, +z2}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Lift{z0, z1, z2})), M.clash(h))
    case Starved{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Tray{z0, z1, z2, z3, z4, z5})), M.clash(h))
    case Starved{} B.Still{}:
      Empty.absurd(M.Yes(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, Starved{}, B.Still{})), M.clash(h))
    case Idle{} c:
      h

def spots_on(ro: +List<Role>, cs: +List<B.Cell>, +a: M.Item, +r: Game.Rot, +n: M.Yes(D.within(D.moved_of(D.Flow{a, True{}}), D.Flow{a, False{}})),
  +h: M.Yes(spots(hushed(ro), cs, D.Kit{D.Flow{a, True{}}, r}, Gone{}))) -> M.Yes(spots(ro, cs, D.Kit{D.Flow{a, False{}}, r}, Before{})):
  match ro cs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{c, ds}:
      Empty.absurd(M.Yes(spots(Nil{}, c <> ds, D.Kit{D.Flow{a, False{}}, r}, Before{})), M.clash(h))
    case Con{x, rs} Nil{}:
      Empty.absurd(M.Yes(spots(x <> rs, Nil{}, D.Kit{D.Flow{a, False{}}, r}, Before{})), M.clash(h))
    case Con{+x, +rs} Con{+c, +ds}:
      +k = {D.Kit{D.Flow{a, True{}}, r} : D.Kit}
      M.joined(spot(D.Kit{D.Flow{a, False{}}, r}, Before{}, x, c), spots(rs, ds, D.Kit{D.Flow{a, False{}}, r}, Before{}),
        spot_on(x, c, a, r, n, M.left(spot(k, Gone{}, hush(x), c), spots(hushed(rs), ds, k, Gone{}), h)),
        spots_on(rs, ds, a, r, n, M.right(spot(k, Gone{}, hush(x), c), spots(hushed(rs), ds, k, Gone{}), h)))

def ready_on(s: B.State, +ro: +List<Role>, +a: M.Item, +r: Game.Rot, +n: M.Yes(D.within(D.moved_of(D.Flow{a, True{}}), D.Flow{a, False{}})),
  h: Ready(hushed(ro), D.Kit{D.Flow{a, True{}}, r}, Gone{}, s)) -> Ready(ro, D.Kit{D.Flow{a, False{}}, r}, Before{}, s):
  match s:
    case B.State{cells, order, levels, clock, warm, True{}}:
      Unit{}
    case B.State{+cells, +order, levels, clock, warm, False{}}:
      (x, y) = h
      (spots_on(ro, cells, a, r, n, x), Equal.trans(Nat, belts(ro, order), belts(hushed(ro), order), 1n, belts_hush(ro, order), y))

# ---- The flood ----
# Every inlet brings an item in every tick, but in the first only those behind
# the carrying belt do.

def fine_feed(+ro: +List<Role>, +k: D.Kit, +f: B.Feed) -> Bool:
  back_feed(ro, k, f) || side_feed(ro, f)

def fine_feeds(fs: +List<B.Feed>, +ro: +List<Role>, +k: D.Kit) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{f, rest}:
      fine_feed(ro, k, f) && fine_feeds(rest, ro, k)

def any_back(fs: +List<B.Feed>, +ro: +List<Role>, +k: D.Kit) -> Bool:
  match fs:
    case Nil{}:
      False{}
    case Con{f, rest}:
      back_feed(ro, k, f) || any_back(rest, ro, k)

def all_on(fs: +List<B.Feed>) -> +List<Bool>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, rest}:
      True{} <> all_on(rest)

def backs_on(fs: +List<B.Feed>, +ro: +List<Role>, +k: D.Kit) -> +List<Bool>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, rest}:
      back_feed(ro, k, f) <> backs_on(rest, ro, k)

def turn_on(x: Bool, y: Bool, +level: Nat, h: M.Yes(x || y)) -> M.Yes((x && True{}) || (y || (False{} && Nat.is_eq(level, 0n)))):
  match x y:
    case True{} y:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      h

def later_turns(fs: +List<B.Feed>, +levels: +List<Nat>, +ro: +List<Role>, +k: D.Kit, +h: M.Yes(fine_feeds(fs, ro, k))) -> M.Yes(turns_ok(fs, all_on(fs), levels, ro, k)):
  match fs:
    case Nil{}:
      {==}
    case Con{+f, +rest}:
      M.joined(turn_ok(ro, k, f, True{}, P.head0(levels)), turns_ok(rest, all_on(rest), P.tail0(levels), ro, k),
        turn_on(back_feed(ro, k, f), side_feed(ro, f), P.head0(levels), M.left(fine_feed(ro, k, f), fine_feeds(rest, ro, k), h)),
        later_turns(rest, P.tail0(levels), ro, k, M.right(fine_feed(ro, k, f), fine_feeds(rest, ro, k), h)))

def or_same(x: Bool, y: Bool, z: Bool, h: M.Yes(x || y), g: M.Yes(y) -> M.Yes(z)) -> M.Yes((x && True{}) || z):
  match x:
    case True{}:
      {==}
    case False{}:
      g(h)

def later_back(fs: +List<B.Feed>, +ro: +List<Role>, +k: D.Kit, h: M.Yes(any_back(fs, ro, k))) -> M.Yes(some_back(fs, all_on(fs), ro, k)):
  match fs:
    case Nil{}:
      h
    case Con{+f, +rest}:
      or_same(back_feed(ro, k, f), any_back(rest, ro, k), some_back(rest, all_on(rest), ro, k), h, g => later_back(rest, ro, k, g))

def back_hush(f: B.Feed, +ro: +List<Role>, +a: M.Item, +r: Game.Rot, +e: Bool, +g: Bool) -> {back_feed(ro, D.Kit{D.Flow{a, e}, r}, f) == back_feed(hushed(ro), D.Kit{D.Flow{a, g}, r}, f) : Bool}:
  match f:
    case B.Feed{+entry, +dir, back, +item, rate}:
      %belt_hush_of(ro, entry) : {is_belt(role_of(ro, entry)) && (B.same_rot(dir, r) && M.same_item(item, a)) == _ && (B.same_rot(dir, r) && M.same_item(item, a)) : Bool}
      {==}

def turn_first(x: Bool, +y: Bool) -> M.Yes((x && x) || (y || (Bool.not(x) && True{}))):
  match x y:
    case True{} y:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def first_turns(fs: +List<B.Feed>, +ro: +List<Role>, +a: M.Item, +r: Game.Rot) ->
    M.Yes(turns_ok(fs, backs_on(fs, ro, D.Kit{D.Flow{a, False{}}, r}), B.zeros(fs), hushed(ro), D.Kit{D.Flow{a, True{}}, r})):
  match fs:
    case Nil{}:
      {==}
    case Con{+f, +rest}:
      +k = {D.Kit{D.Flow{a, False{}}, r} : D.Kit}
      +j = {D.Kit{D.Flow{a, True{}}, r} : D.Kit}
      M.joined(turn_ok(hushed(ro), j, f, back_feed(ro, k, f), 0n), turns_ok(rest, backs_on(rest, ro, k), B.zeros(rest), hushed(ro), j),
        (%back_hush(f, ro, a, r, False{}, True{}) : M.Yes((_ && back_feed(ro, k, f)) || (side_feed(hushed(ro), f) || (Bool.not(back_feed(ro, k, f)) && True{})));
          turn_first(back_feed(ro, k, f), side_feed(hushed(ro), f))),
        first_turns(rest, ro, a, r))

def or_twice(x: Bool, y: Bool, z: Bool, h: M.Yes(x || y), g: M.Yes(y) -> M.Yes(z)) -> M.Yes((x && x) || z):
  match x:
    case True{}:
      {==}
    case False{}:
      g(h)

def first_back(fs: +List<B.Feed>, +ro: +List<Role>, +a: M.Item, +r: Game.Rot, h: M.Yes(any_back(fs, ro, D.Kit{D.Flow{a, False{}}, r}))) ->
    M.Yes(some_back(fs, backs_on(fs, ro, D.Kit{D.Flow{a, False{}}, r}), hushed(ro), D.Kit{D.Flow{a, True{}}, r})):
  match fs:
    case Nil{}:
      h
    case Con{+f, +rest}:
      +k = {D.Kit{D.Flow{a, False{}}, r} : D.Kit}
      +j = {D.Kit{D.Flow{a, True{}}, r} : D.Kit}
      %back_hush(f, ro, a, r, False{}, True{}) : M.Yes((_ && back_feed(ro, k, f)) || some_back(rest, backs_on(rest, ro, k), hushed(ro), j))
      or_twice(back_feed(ro, k, f), any_back(rest, ro, k), some_back(rest, backs_on(rest, ro, k), hushed(ro), j), h, g => first_back(rest, ro, a, r, g))

def flood(n: Nat, +fs: +List<B.Feed>) -> +List<S.Haul>:
  match n:
    case 0n:
      Nil{}
    case 1n+i:
      S.Haul{all_on(fs)} <> flood(i, fs)

def flood_ticks(n: Nat, +fs: +List<B.Feed>) -> {n == S.ticks(flood(n, fs)) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++i:
      Equal.cong(Nat, Nat, z => 1n+z, i, S.ticks(flood(i, fs)), flood_ticks(i, fs))

# ---- No silicon, ever ----

def dry_now(a: B.After, +ro: +List<Role>, +k: D.Kit, h: Dry(ro, k, a)) -> {M.silicon_in(B.report_of(a)) == 0n : Nat}:
  match a:
    case B.After{s, report}:
      (x, y) = h
      x

def dry_next(a: B.After, +m: B.Plant, +ro: +List<Role>, +k: D.Kit, h: Dry(ro, k, a)) -> Ready(ro, k, Gone{}, B.live_state(B.after(m, a))):
  match a:
    case B.After{s, report}:
      (x, y) = h
      y

# The lists before the inlets and after the update are one.
def Round(+f: D.Flow) -> Data:
  {D.moved_of(f) == D.rests_of(f) : List<D.Shelf>}

def round_spot(x: Role, c: B.Cell, +f: D.Flow, +r: Game.Rot, +e: Round(f), +h: M.Yes(spot(D.Kit{f, r}, Gone{}, x, c))) -> M.Yes(spot(D.Kit{f, r}, Before{}, x, c)):
  match x c:
    case Carries{} B.Belt{+load, +low, +nap}:
      %e : M.Yes(Nat.is_eq(nap, 0n) && D.has(_, load, low))
      h
    case Carries{} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      h
    case Carries{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      h
    case Carries{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      h
    case Carries{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      h
    case Carries{} B.Flips{+z0, +z1, +z2, +z3}:
      h
    case Carries{} B.Lift{+z0, +z1, +z2}:
      h
    case Carries{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      h
    case Carries{} B.Still{}:
      h
    case Side{} c:
      h
    case Starved{} B.Smelt{coal, sand, made, progress, turn}:
      h
    case Starved{} B.Belt{+z0, +z1, +z2}:
      h
    case Starved{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      h
    case Starved{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      h
    case Starved{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      h
    case Starved{} B.Flips{+z0, +z1, +z2, +z3}:
      h
    case Starved{} B.Lift{+z0, +z1, +z2}:
      h
    case Starved{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      h
    case Starved{} B.Still{}:
      h
    case Idle{} c:
      h

def round_spots(ro: +List<Role>, cs: +List<B.Cell>, +f: D.Flow, +r: Game.Rot, +e: Round(f), +h: M.Yes(spots(ro, cs, D.Kit{f, r}, Gone{}))) -> M.Yes(spots(ro, cs, D.Kit{f, r}, Before{})):
  match ro cs:
    case Nil{} Nil{}:
      h
    case Nil{} Con{c, ds}:
      h
    case Con{x, rs} Nil{}:
      h
    case Con{+x, +rs} Con{+c, +ds}:
      +k = {D.Kit{f, r} : D.Kit}
      M.joined(spot(k, Before{}, x, c), spots(rs, ds, k, Before{}), round_spot(x, c, f, r, e, M.left(spot(k, Gone{}, x, c), spots(rs, ds, k, Gone{}), h)),
        round_spots(rs, ds, f, r, e, M.right(spot(k, Gone{}, x, c), spots(rs, ds, k, Gone{}), h)))

def ready_again(s: B.State, +ro: +List<Role>, +f: D.Flow, +r: Game.Rot, +e: Round(f), h: Ready(ro, D.Kit{f, r}, Gone{}, s)) -> Ready(ro, D.Kit{f, r}, Before{}, s):
  match s:
    case B.State{cells, order, levels, clock, warm, True{}}:
      Unit{}
    case B.State{+cells, +order, levels, clock, warm, False{}}:
      (x, y) = h
      (round_spots(ro, cells, f, r, e, x), y)

# f stays a variable here, or the kernel would write out its lists.
def flood_dry(n: Nat, +s: B.State, +parts: +List<B.Part>, +fs: +List<B.Feed>, +ro: +List<Role>, +f: D.Flow, +r: Game.Rot, +ag: Round(f),
  +cl: M.Yes(D.closed(f)), +ok: M.Yes(parts_ok(ro, parts, ro, D.Kit{f, r})), +one: M.Yes(Nat.is_le(carriers(ro), 1n)),
  +g: M.Yes(fine_feeds(fs, ro, D.Kit{f, r})), +e: M.Yes(any_back(fs, ro, D.Kit{f, r})), +h: Ready(ro, D.Kit{f, r}, Before{}, s)) ->
    {S.gained(~B.silicon, flood(n, fs), B.Plant{parts, fs}, s) == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+i:
      +k = {D.Kit{f, r} : D.Kit}
      +m = {B.Plant{parts, S.loaded(fs, all_on(fs))} : B.Plant}
      +d = {tick_dry(s, parts, fs, all_on(fs), ro, k, cl, ok, one, later_turns(fs, levels_of(s), ro, k, g), later_back(fs, ro, k, e), h) : Dry(ro, k, B.tick(m, s))}
      %Equal.sym(Nat, M.silicon_in(B.report_of(B.tick(m, s))), 0n, dry_now(B.tick(m, s), ro, k, d)) :
        {Nat.add(_, S.gained(~B.silicon, flood(i, fs), B.Plant{parts, fs}, B.live_state(B.after(m, B.tick(m, s))))) == 0n : Nat}
      flood_dry(i, B.live_state(B.after(m, B.tick(m, s))), parts, fs, ro, f, r, ag, cl, ok, one, g, e, ready_again(B.live_state(B.after(m, B.tick(m, s))), ro, f, r, ag, dry_next(B.tick(m, s), m, ro, k, d)))

# The first tick and the flood.
def rush(n: Nat, +fs: +List<B.Feed>, +ro: +List<Role>, +k: D.Kit) -> +List<S.Haul>:
  S.Haul{backs_on(fs, ro, k)} <> flood(n, fs)

# f1 in the first tick, f after it.
def rush_dry(+n: Nat, +s: B.State, +parts: +List<B.Part>, +fs: +List<B.Feed>, +ro: +List<Role>, +f1: D.Flow, +f: D.Flow, +r: Game.Rot, +ag: Round(f),
  +c1: M.Yes(D.closed(f1)), +cl: M.Yes(D.closed(f)), +ok1: M.Yes(parts_ok(hushed(ro), parts, hushed(ro), D.Kit{f1, r})), +ok: M.Yes(parts_ok(ro, parts, ro, D.Kit{f, r})), +one: M.Yes(Nat.is_le(carriers(ro), 1n)),
  +t1: M.Yes(turns_ok(fs, backs_on(fs, ro, D.Kit{f, r}), B.zeros(fs), hushed(ro), D.Kit{f1, r})), +b1: M.Yes(some_back(fs, backs_on(fs, ro, D.Kit{f, r}), hushed(ro), D.Kit{f1, r})),
  +g: M.Yes(fine_feeds(fs, ro, D.Kit{f, r})), +e: M.Yes(any_back(fs, ro, D.Kit{f, r})), +lv: {levels_of(s) == B.zeros(fs) : +List<Nat>},
  +h: Ready(hushed(ro), D.Kit{f1, r}, Before{}, s), on: @+t:B.State -> Ready(hushed(ro), D.Kit{f1, r}, Gone{}, t) -> Ready(ro, D.Kit{f, r}, Before{}, t)) ->
    {S.gained(~B.silicon, rush(n, fs, ro, D.Kit{f, r}), B.Plant{parts, fs}, s) == 0n : Nat}:
  +k = {D.Kit{f, r} : D.Kit}
  +j = {D.Kit{f1, r} : D.Kit}
  +bs = backs_on(fs, ro, k)
  +m = {B.Plant{parts, S.loaded(fs, bs)} : B.Plant}
  +d = {tick_dry(s, parts, fs, bs, hushed(ro), j, c1, ok1, (%carriers_hush(ro) : M.Yes(Nat.is_le(_, 1n)); one),
    (%Equal.sym(+List<Nat>, levels_of(s), B.zeros(fs), lv) : M.Yes(turns_ok(fs, bs, _, hushed(ro), j)); t1), b1, h) : Dry(hushed(ro), j, B.tick(m, s))}
  +s2 = B.live_state(B.after(m, B.tick(m, s)))
  %Equal.sym(Nat, M.silicon_in(B.report_of(B.tick(m, s))), 0n, dry_now(B.tick(m, s), hushed(ro), j, d)) :
    {Nat.add(_, S.gained(~B.silicon, flood(n, fs), B.Plant{parts, fs}, s2)) == 0n : Nat}
  flood_dry(n, s2, parts, fs, ro, f, r, ag, cl, ok, one, g, e, on(s2, dry_next(B.tick(m, s), m, hushed(ro), j, d)))

# ---- The flood keeps every guarantee ----
# An inlet that misses one item, in the first tick, still brings what is
# guaranteed: that is less than an item a tick.

# How many of the ticks bring nothing.
def gaps(v: +List<S.Seen>) -> Nat:
  match v:
    case Nil{}:
      0n
    case Con{S.Seen{came, full}, rest}:
      Nat.add(M.ones(Bool.not(came)), gaps(rest))

def gaps_app(a: +List<S.Seen>, +b: +List<S.Seen>) -> {gaps(S.app(a, b)) == Nat.add(gaps(a), gaps(b)) : Nat}:
  match a:
    case Nil{}:
      {==}
    case Con{S.Seen{+came, full}, +rest}:
      Equal.trans(Nat, Nat.add(M.ones(Bool.not(came)), gaps(S.app(rest, b))), Nat.add(M.ones(Bool.not(came)), Nat.add(gaps(rest), gaps(b))), Nat.add(Nat.add(M.ones(Bool.not(came)), gaps(rest)), gaps(b)),
        Equal.cong(Nat, Nat, z => Nat.add(M.ones(Bool.not(came)), z), gaps(S.app(rest, b)), Nat.add(gaps(rest), gaps(b)), gaps_app(rest, b)),
        Equal.sym(Nat, Nat.add(Nat.add(M.ones(Bool.not(came)), gaps(rest)), gaps(b)), Nat.add(M.ones(Bool.not(came)), Nat.add(gaps(rest), gaps(b))), A.add_assoc(M.ones(Bool.not(came)), gaps(rest), gaps(b))))

def one_more(came: Bool, +x: Nat, +y: Nat) -> {1n+Nat.add(x, y) == Nat.add(Nat.add(M.ones(came), x), Nat.add(M.ones(Bool.not(came)), y)) : Nat}:
  match came:
    case True{}:
      {==}
    case False{}:
      Equal.sym(Nat, Nat.add(x, 1n+y), 1n+Nat.add(x, y), A.add_succ(x, y))

def long_is(v: +List<S.Seen>) -> {S.long(v) == Nat.add(S.brought(v), gaps(v)) : Nat}:
  match v:
    case Nil{}:
      {==}
    case Con{S.Seen{+came, full}, +rest}:
      Equal.trans(Nat, 1n+S.long(rest), 1n+Nat.add(S.brought(rest), gaps(rest)), Nat.add(Nat.add(M.ones(came), S.brought(rest)), Nat.add(M.ones(Bool.not(came)), gaps(rest))),
        Equal.cong(Nat, Nat, z => 1n+z, S.long(rest), Nat.add(S.brought(rest), gaps(rest)), long_is(rest)), one_more(came, S.brought(rest), gaps(rest)))

def middle_low(+x: Nat, +y: Nat, +z: Nat, +n: Nat, +h: M.Yes(Nat.is_le(Nat.add(x, Nat.add(y, z)), n))) -> M.Yes(Nat.is_le(y, n)):
  A.le_trans(y, Nat.add(x, Nat.add(y, z)), n, T.lin(T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [x, y, z], Unit{}, {==}), h)

# n items every 1 + p ticks, less than one a tick; k items came in k + g ticks.
def gap_floor(+n: Nat, +p: Nat, +k: Nat, +g: Nat, +lo: M.Yes(Nat.is_le(n, p)), +hg: M.Yes(Nat.is_le(g, 1n))) -> I.covers(Nat.mul(n, Nat.add(k, g)), Nat.add(Nat.mul(k, 1n+p), p)):
  %Equal.sym(Nat, Nat.mul(n, Nat.add(k, g)), Nat.add(Nat.mul(n, k), Nat.mul(n, g)), A.mul_add(n, k, g)) : I.covers(_, Nat.add(Nat.mul(k, 1n+p), p))
  %A.mul_comm(k, n) : I.covers(Nat.add(_, Nat.mul(n, g)), Nat.add(Nat.mul(k, 1n+p), p))
  A.covers_of_le(Nat.add(Nat.mul(k, n), Nat.mul(n, g)), Nat.add(Nat.mul(k, 1n+p), p),
    A.add_le_add(Nat.mul(k, n), Nat.mul(k, 1n+p), Nat.mul(n, g), p,
      A.mul_le_mul_l(k, n, 1n+p, A.le_trans(n, p, 1n+p, lo, A.le_add_l(1n, p))),
      A.le_trans(Nat.mul(n, g), Nat.mul(n, 1n), p, A.mul_le_mul_l(n, g, 1n, hg), (%Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : M.Yes(Nat.is_le(_, p)); lo))))

# What inlet i brings in the flood, against its rate.
def Rated(b: Bool, r: Rate.Rate) -> Data:
  match b r:
    case True{} Rate.Rate{n, p}:
      M.Yes(Nat.is_le(n, p))
    case False{} Rate.Rate{n, p}:
      {n == 0n : Nat}

def seldom_rate(r: Rate.Rate) -> Bool:
  match r:
    case Rate.Rate{n, p}:
      Nat.is_le(n, p)

# Every inlet brings less than an item a tick.
def seldom(fs: +List<B.Feed>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{B.Feed{entry, dir, back, item, rate}, rest}:
      seldom_rate(rate) && seldom(rest)

def rated_on(r: Rate.Rate, h: M.Yes(seldom_rate(r))) -> Rated(True{}, r):
  match r:
    case Rate.Rate{n, p}:
      h

def rated(fs: +List<B.Feed>, i: Nat, +h: M.Yes(seldom(fs))) -> Rated(S.nth_bool(all_on(fs), i), S.nth_rate(S.feed_rates(fs), i)):
  match fs i:
    case Nil{} i:
      {==}
    case Con{B.Feed{entry, dir, back, item, +rate}, +rest} 0n:
      rated_on(rate, M.left(seldom_rate(rate), seldom(rest), h))
    case Con{B.Feed{entry, dir, back, item, +rate}, +rest} 1n+j:
      rated(rest, j, M.right(seldom_rate(rate), seldom(rest), h))

def flood_gaps(n: Nat, +i: Nat, +fs: +List<B.Feed>, +m: B.Plant, +s: B.State, +e: {S.nth_bool(all_on(fs), i) == True{} : Bool}) -> {gaps(S.seen(flood(n, fs), i, m, s)) == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+j:
      %Equal.sym(Bool, S.nth_bool(all_on(fs), i), True{}, e) :
        {Nat.add(M.ones(Bool.not(_)), gaps(S.seen(flood(j, fs), i, m, S.after(m, S.Haul{all_on(fs)}, s)))) == 0n : Nat}
      flood_gaps(j, i, fs, m, S.after(m, S.Haul{all_on(fs)}, s), e)

def one_bit(b: Bool) -> M.Yes(Nat.is_le(Nat.add(M.ones(b), 0n), 1n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def one_gap(+b: Bool, +x: Nat, +e: {x == 0n : Nat}) -> M.Yes(Nat.is_le(Nat.add(M.ones(b), x), 1n)):
  %Equal.sym(Nat, x, 0n, e) : M.Yes(Nat.is_le(Nat.add(M.ones(b), _), 1n))
  one_bit(b)

def rush_gaps(+n: Nat, +i: Nat, +fs: +List<B.Feed>, +bs: +List<Bool>, +m: B.Plant, +s: B.State, +e: {S.nth_bool(all_on(fs), i) == True{} : Bool}) ->
    M.Yes(Nat.is_le(gaps(S.seen(S.Haul{bs} <> flood(n, fs), i, m, s)), 1n)):
  +s2 = S.after(m, S.Haul{bs}, s)
  one_gap(Bool.not(S.nth_bool(bs, i)), gaps(S.seen(flood(n, fs), i, m, s2)), flood_gaps(n, i, fs, m, s2, e))

def enough_gap(+log: +List<S.Seen>, +n: Nat, +p: Nat, +lo: M.Yes(Nat.is_le(n, p)), +h: M.Yes(Nat.is_le(gaps(log), 1n))) -> S.Enough(Rate.Rate{n, p}, log):
  +a => +v => +b => e => f =>
    (+g = {middle_low(gaps(a), gaps(v), gaps(b), 1n,
        (%Equal.trans(Nat, gaps(S.app(a, S.app(v, b))), Nat.add(gaps(a), gaps(S.app(v, b))), Nat.add(gaps(a), Nat.add(gaps(v), gaps(b))), gaps_app(a, S.app(v, b)),
            Equal.cong(Nat, Nat, z => Nat.add(gaps(a), z), gaps(S.app(v, b)), Nat.add(gaps(v), gaps(b)), gaps_app(v, b))) : M.Yes(Nat.is_le(_, 1n));
          %e : M.Yes(Nat.is_le(gaps(_), 1n));
          h)) : M.Yes(Nat.is_le(gaps(v), 1n))};
      %Equal.sym(Nat, S.long(v), Nat.add(S.brought(v), gaps(v)), long_is(v)) : I.covers(Nat.mul(n, _), Nat.add(Nat.mul(S.brought(v), 1n+p), p));
      gap_floor(n, p, S.brought(v), gaps(v), lo, g))

def enough_none(+log: +List<S.Seen>, +p: Nat) -> S.Enough(Rate.Rate{0n, p}, log):
  +a => +v => +b => e => f => Unit{}

def enough_of(b: Bool, r: Rate.Rate, +log: +List<S.Seen>, h: Rated(b, r), g: {b == True{} : Bool} -> M.Yes(Nat.is_le(gaps(log), 1n))) -> S.Enough(r, log):
  match b r:
    case True{} Rate.Rate{+n, +p}:
      enough_gap(log, n, p, h, g({==}))
    case False{} Rate.Rate{+n, +p}:
      %Equal.sym(Nat, n, 0n, h) : S.Enough(Rate.Rate{_, p}, log)
      enough_none(log, p)

def rush_fair(+n: Nat, +fs: +List<B.Feed>, +ro: +List<Role>, +k: D.Kit, +m: B.Plant, +s: B.State, +h: M.Yes(seldom(fs))) -> S.Fair(S.feed_rates(fs), rush(n, fs, ro, k), m, s):
  +i => enough_of(S.nth_bool(all_on(fs), i), S.nth_rate(S.feed_rates(fs), i), S.seen(rush(n, fs, ro, k), i, m, s), rated(fs, i, h), e => rush_gaps(n, i, fs, backs_on(fs, ro, k), m, s, e))

# ---- Such a print fails ----

# The roles suit the plant and its start.
def Stuck(+ro: +List<Role>, +a: M.Item, +r: Game.Rot, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State) -> Data:
  M.Both(M.Yes(parts_ok(ro, parts, ro, D.Kit{D.Flow{a, False{}}, r})), M.Both(M.Yes(Nat.is_le(carriers(ro), 1n)),
    M.Both(M.Yes(fine_feeds(fs, ro, D.Kit{D.Flow{a, False{}}, r})), M.Both(M.Yes(any_back(fs, ro, D.Kit{D.Flow{a, False{}}, r})),
      M.Both({levels_of(s) == B.zeros(fs) : +List<Nat>}, Ready(hushed(ro), D.Kit{D.Flow{a, True{}}, r}, Before{}, s))))))

def Lists(+a: M.Item) -> Data:
  M.Both(M.Yes(D.closed(D.Flow{a, True{}})), M.Both(M.Yes(D.closed(D.Flow{a, False{}})), M.Yes(D.within(D.moved_of(D.Flow{a, True{}}), D.Flow{a, False{}}))))

def stuck_dry(+c: Nat, +ro: +List<Role>, +a: M.Item, +r: Game.Rot, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, h: Lists(a), g: Stuck(ro, a, r, parts, fs, s)) ->
    {S.gained(~B.silicon, rush(c, fs, ro, D.Kit{D.Flow{a, False{}}, r}), B.Plant{parts, fs}, s) == 0n : Nat}:
  (c1, h2) = h
  (cl, nx) = h2
  (+ok, g1) = g
  (one, g2) = g1
  (fe, g3) = g2
  (+ba, g4) = g3
  (lv, re) = g4
  rush_dry(c, s, parts, fs, ro, D.Flow{a, True{}}, D.Flow{a, False{}}, r, {==}, c1, cl, parts_hush(ro, parts, ro, a, r, ok), ok, one, first_turns(fs, ro, a, r), first_back(fs, ro, a, r, ba),
    fe, ba, lv, re, +t => x => ready_on(t, ro, a, r, nx, x))

def debt(+den: Nat, +n: Nat, +c: Nat, +g: Nat, +e: {g == 0n : Nat}) -> {Nat.add(Nat.mul(den, Nat.mul(n, g)), c) == c : Nat}:
  %Equal.sym(Nat, g, 0n, e) : {Nat.add(Nat.mul(den, Nat.mul(n, _)), c) == c : Nat}
  %Equal.sym(Nat, Nat.mul(n, 0n), 0n, A.mul_zero(n)) : {Nat.add(Nat.mul(den, _), c) == c : Nat}
  %Equal.sym(Nat, Nat.mul(den, 0n), 0n, A.mul_zero(den)) : {Nat.add(_, c) == c : Nat}
  {==}

def over(c: Nat, h: M.Yes(Nat.is_le(1n+c, c))) -> Empty:
  match c:
    case 0n:
      M.clash(h)
    case 1n+j:
      over(j, h)

# Nothing in 1 + c ticks, with a debt of at most c.
def never_paid(+u: Nat, +den: Nat, +n: Nat, +c: Nat, +t: Nat, +g: Nat, +e: {g == 0n : Nat}, +et: {t == 1n+c : Nat}, +some: M.Yes(Nat.is_le(1n, u)), h: I.covers(Nat.mul(u, t), Nat.add(Nat.mul(den, Nat.mul(n, g)), c))) -> Empty:
  over(c, A.le_trans(1n+c, Nat.mul(u, 1n+c), c,
    (%A.mul_one(1n+c) : M.Yes(Nat.is_le(_, Nat.mul(u, 1n+c))); %A.mul_comm(1n, 1n+c) : M.Yes(Nat.is_le(_, Nat.mul(u, 1n+c))); A.mul_le_mul_r(1n, u, 1n+c, some)),
    A.le_of_covers(Nat.mul(u, 1n+c), c,
      (%et : I.covers(Nat.mul(u, _), c);
        %debt(den, n, c, g, e) : I.covers(Nat.mul(u, t), _);
        h))))
