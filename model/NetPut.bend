import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Et
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetLand.bend as L
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# What a handed item does to the state of any print: one ore more in a smelter
# or an end, one silicon more on a belt; and what it means that nobody takes it.

def lt_le(a: Nat, b: Nat, e: M.Yes(Nat.is_lt(a, b))) -> T.Le(1n+a, b):
  match a b:
    case +a 0n:
      Empty.absurd(T.Le(1n+a, 0n), A.not_lt_zero(a, e))
    case 0n 1n+b:
      A.zero_le(b)
    case 1n++a 1n++b:
      lt_le(a, b, e)

def nlt_le(a: Nat, b: Nat, e: M.No(Nat.is_lt(a, b))) -> T.Le(b, a):
  match a b:
    case +a 0n:
      A.zero_le(a)
    case 0n 1n+b:
      Empty.absurd(T.Le(1n+b, 0n), A.true_false(e))
    case 1n++a 1n++b:
      nlt_le(a, b, e)

def guard_is(b: Bool, +c: B.Cell) -> {B.taken(B.guard(b, c)) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def and_true(a: Bool) -> {(a && True{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# ---- Which spot has a role ----

def flag(a: L.Aim, r: S.Role) -> Bool:
  match a r:
    case L.Smelters{} S.AStove{}:
      True{}
    case L.Belts{} S.ASlab{}:
      True{}
    case L.Ends{o} S.AnEnd{p}:
      True{}
    case _ _:
      False{}

def Is_stove(+s: S.Spot) -> Data:
  Sigma<&2, &2, S.Stove, +x => {s == S.OnStove{x} : S.Spot}>

def is_stove(s: S.Spot, +e: {S.kind(s) == S.AStove{} : S.Role}) -> Is_stove(s):
  match s:
    case S.OnStove{+x}:
      (x, {==})
    case S.OnEnd{+x}:
      Empty.absurd(Is_stove(S.OnEnd{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Smelters{}, z), S.kind(S.OnEnd{x}), S.AStove{}, e)))
    case S.OnLink{+x}:
      Empty.absurd(Is_stove(S.OnLink{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Smelters{}, z), S.kind(S.OnLink{x}), S.AStove{}, e)))
    case S.OnSlab{+x}:
      Empty.absurd(Is_stove(S.OnSlab{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Smelters{}, z), S.kind(S.OnSlab{x}), S.AStove{}, e)))
    case S.OnClaw{+x}:
      Empty.absurd(Is_stove(S.OnClaw{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Smelters{}, z), S.kind(S.OnClaw{x}), S.AStove{}, e)))
    case S.OnGate{+f1}:
      Empty.absurd(Is_stove(S.OnGate{f1}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Smelters{}, z), S.kind(S.OnGate{f1}), S.AStove{}, e)))
    case S.OnBare{+n}:
      Empty.absurd(Is_stove(S.OnBare{n}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Smelters{}, z), S.kind(S.OnBare{n}), S.AStove{}, e)))
    case S.OnStill{}:
      Empty.absurd(Is_stove(S.OnStill{}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Smelters{}, z), S.kind(S.OnStill{}), S.AStove{}, e)))

def Is_slab(+s: S.Spot) -> Data:
  Sigma<&2, &2, S.Slab, +x => {s == S.OnSlab{x} : S.Spot}>

def is_slab(s: S.Spot, +e: {S.kind(s) == S.ASlab{} : S.Role}) -> Is_slab(s):
  match s:
    case S.OnStove{+x}:
      Empty.absurd(Is_slab(S.OnStove{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Belts{}, z), S.kind(S.OnStove{x}), S.ASlab{}, e)))
    case S.OnEnd{+x}:
      Empty.absurd(Is_slab(S.OnEnd{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Belts{}, z), S.kind(S.OnEnd{x}), S.ASlab{}, e)))
    case S.OnLink{+x}:
      Empty.absurd(Is_slab(S.OnLink{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Belts{}, z), S.kind(S.OnLink{x}), S.ASlab{}, e)))
    case S.OnSlab{+x}:
      (x, {==})
    case S.OnClaw{+x}:
      Empty.absurd(Is_slab(S.OnClaw{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Belts{}, z), S.kind(S.OnClaw{x}), S.ASlab{}, e)))
    case S.OnGate{+f1}:
      Empty.absurd(Is_slab(S.OnGate{f1}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Belts{}, z), S.kind(S.OnGate{f1}), S.ASlab{}, e)))
    case S.OnBare{+n}:
      Empty.absurd(Is_slab(S.OnBare{n}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Belts{}, z), S.kind(S.OnBare{n}), S.ASlab{}, e)))
    case S.OnStill{}:
      Empty.absurd(Is_slab(S.OnStill{}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Belts{}, z), S.kind(S.OnStill{}), S.ASlab{}, e)))

def ore_in(+d: En.Ore, r: S.Role) -> En.Ore:
  match r:
    case S.AnEnd{o}:
      o
    case x:
      d

def Is_end(+o: En.Ore, +s: S.Spot) -> Data:
  Sigma<&2, &2, S.Vat, +x => M.Both({s == S.OnEnd{x} : S.Spot}, {S.k_ore(x) == o : En.Ore})>

def is_end(+o: En.Ore, s: S.Spot, +e: {S.kind(s) == S.AnEnd{o} : S.Role}) -> Is_end(o, s):
  match s:
    case S.OnStove{+x}:
      Empty.absurd(Is_end(o, S.OnStove{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Ends{o}, z), S.kind(S.OnStove{x}), S.AnEnd{o}, e)))
    case S.OnEnd{+x}:
      (x, ({==}, Equal.cong(S.Role, En.Ore, z => ore_in(o, z), S.AnEnd{S.k_ore(x)}, S.AnEnd{o}, e)))
    case S.OnLink{+x}:
      Empty.absurd(Is_end(o, S.OnLink{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Ends{o}, z), S.kind(S.OnLink{x}), S.AnEnd{o}, e)))
    case S.OnSlab{+x}:
      Empty.absurd(Is_end(o, S.OnSlab{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Ends{o}, z), S.kind(S.OnSlab{x}), S.AnEnd{o}, e)))
    case S.OnClaw{+x}:
      Empty.absurd(Is_end(o, S.OnClaw{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Ends{o}, z), S.kind(S.OnClaw{x}), S.AnEnd{o}, e)))
    case S.OnGate{+f1}:
      Empty.absurd(Is_end(o, S.OnGate{f1}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Ends{o}, z), S.kind(S.OnGate{f1}), S.AnEnd{o}, e)))
    case S.OnBare{+n}:
      Empty.absurd(Is_end(o, S.OnBare{n}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Ends{o}, z), S.kind(S.OnBare{n}), S.AnEnd{o}, e)))
    case S.OnStill{}:
      Empty.absurd(Is_end(o, S.OnStill{}), A.false_true(Equal.cong(S.Role, Bool, z => flag(L.Ends{o}, z), S.kind(S.OnStill{}), S.AnEnd{o}, e)))

def Seen(+zs: +List<S.Spot>, +i: Nat, +r: S.Role) -> Data:
  Sigma<&2, &2, S.Spot, +s => M.Both({S.get(zs, i) == Some{s} : Maybe<&2, S.Spot>}, {S.kind(s) == r : S.Role})>

def seen(zs: +List<S.Spot>, i: Nat, +r: S.Role, +e: {List.get(&2, S.Role, S.kinds(zs), i) == Some{r} : Maybe<&2, S.Role>}) -> Seen(zs, i, r):
  match zs i:
    case Nil{} 0n:
      Empty.absurd(Seen(Nil{}, 0n, r), S.none_some(~S.Role, r, e))
    case Nil{} 1n++j:
      Empty.absurd(Seen(Nil{}, 1n+j, r), S.none_some(~S.Role, r, e))
    case Con{+x, q} 0n:
      (x, ({==}, S.kind_eq(S.kind(x), r, e)))
    case Con{x, +q} 1n++j:
      seen(q, j, r, e)

# ---- Ore in a smelter ----

def ore(o: En.Ore, x: S.Stove) -> Nat:
  match o:
    case En.Coal{}:
      S.v_coal(x)
    case En.Sand{}:
      S.v_sand(x)

def fill(o: En.Ore, x: S.Stove) -> S.Stove:
  match o x:
    case En.Coal{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      S.Stove{1n+coal, sand, made, prog, turn, left, seen, did, from}
    case En.Sand{} S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      S.Stove{coal, 1n+sand, made, prog, turn, left, seen, did, from}

# v: the state with one ore more in smelter k of the rope.
def Filled(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, Nat, +k => Sigma<&2, &2, S.Stove, +x => Sigma<&2, &2, +List<S.Spot>, +ys =>
    M.Both(M.Yes(L.among(k, rope)), M.Both({S.get(zs, k) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}, M.Both(T.Le(1n+ore(o, x), 10n), M.Both(S.Flat(zs, ys),
      {v == S.work(b, S.set(k, S.OnStove{fill(o, x)}, ys), done, todo, sold) : B.Work}))))>>>

def put_stove(+t: M.Timing, +near: +List<B.Way>, +b: N.Beat, +dir: Game.Rot, +f: B.From, o: En.Ore, x: S.Stove) ->
    {Mo.taker(Some{S.oven(t, near)}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o)) == Nat.is_lt(ore(o, x), 10n) : Bool}:
  match o x:
    case En.Coal{} S.Stove{+coal, +sand, +made, +prog, +turn, left, seen, did, from}:
      guard_is(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn})
    case En.Sand{} S.Stove{+coal, +sand, +made, +prog, +turn, left, seen, did, from}:
      guard_is(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn})

def in_stove(+t: M.Timing, +near: +List<B.Way>, +b: N.Beat, +k: Nat, +dir: Game.Rot, +f: B.From, o: En.Ore, +tk: B.Tick, +ys: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, x: S.Stove, +e: M.Yes(Nat.is_lt(ore(o, x), 10n))) ->
    {Mo.arrive(Some{S.oven(t, near)}, Some{k}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnStove{fill(o, x)}, ys), done, todo, sold) : B.Work}:
  match o x:
    case En.Coal{} S.Stove{+coal, +sand, +made, +prog, +turn, +left, +seen, +did, +from}:
      %Equal.sym(Bool, Nat.is_lt(coal, 10n), True{}, e) : {B.stored(B.guard(_, B.Smelt{1n+coal, sand, made, prog, turn}), False{}, Some{k}, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnStove{S.Stove{1n+coal, sand, made, prog, turn, left, seen, did, from}}, ys), done, todo, sold) : B.Work}
      Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, todo, sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, ys), k, B.Smelt{1n+coal, sand, made, prog, turn}), S.cells(b, S.set(k, S.OnStove{S.Stove{1n+coal, sand, made, prog, turn, left, seen, did, from}}, ys)),
        Equal.sym(+List<B.Cell>, S.cells(b, S.set(k, S.OnStove{S.Stove{1n+coal, sand, made, prog, turn, left, seen, did, from}}, ys)), List.set(&2, B.Cell, S.cells(b, ys), k, B.Smelt{1n+coal, sand, made, prog, turn}), S.set_cell(b, ys, k, S.OnStove{S.Stove{1n+coal, sand, made, prog, turn, left, seen, did, from}})))
    case En.Sand{} S.Stove{+coal, +sand, +made, +prog, +turn, +left, +seen, +did, +from}:
      %Equal.sym(Bool, Nat.is_lt(sand, 10n), True{}, e) : {B.stored(B.guard(_, B.Smelt{coal, 1n+sand, made, prog, turn}), False{}, Some{k}, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnStove{S.Stove{coal, 1n+sand, made, prog, turn, left, seen, did, from}}, ys), done, todo, sold) : B.Work}
      Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, todo, sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, ys), k, B.Smelt{coal, 1n+sand, made, prog, turn}), S.cells(b, S.set(k, S.OnStove{S.Stove{coal, 1n+sand, made, prog, turn, left, seen, did, from}}, ys)),
        Equal.sym(+List<B.Cell>, S.cells(b, S.set(k, S.OnStove{S.Stove{coal, 1n+sand, made, prog, turn, left, seen, did, from}}, ys)), List.set(&2, B.Cell, S.cells(b, ys), k, B.Smelt{coal, 1n+sand, made, prog, turn}), S.set_cell(b, ys, k, S.OnStove{S.Stove{coal, 1n+sand, made, prog, turn, left, seen, did, from}})))

def fill_go(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +p: B.Part, +dir: Game.Rot, +f: B.From,
  +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +ft: S.Fit(t, S.AStove{}, p), +tkn: {Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, En.item(o)) == True{} : Bool},
  +out: {v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}, +s: S.Spot, +gs: {S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, i: Is_stove(s)) -> Filled(b, zs, done, todo, sold, o, rope, v):
  (+x, +q) = i
  +g = {(%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    gs) : {S.get(zs, k) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}}
  +c1 = {S.get_cell(b, zs, k, S.OnStove{x}, g) : {List.get(&2, B.Cell, S.cells(b, zs), k) == Some{S.cell(b, S.OnStove{x})} : Maybe<&2, B.Cell>}}
  +c2 = {S.get_cell(b, ys, k, S.OnStove{x}, S.flat_get(zs, ys, k, S.OnStove{x}, flat, g, {==})) : {List.get(&2, B.Cell, S.cells(b, ys), k) == Some{S.cell(b, S.OnStove{x})} : Maybe<&2, B.Cell>}}
  +t1 = {(%c1 : {Mo.taker(Some{S.oven(t, S.near_of(p))}, _, dir, f, En.item(o)) == True{} : Bool}
    %ft : {Mo.taker(Some{_}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, En.item(o)) == True{} : Bool}
    tkn) : {Mo.taker(Some{S.oven(t, S.near_of(p))}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o)) == True{} : Bool}}
  +lt = {Equal.trans(Bool, Nat.is_lt(ore(o, x), 10n), Mo.taker(Some{S.oven(t, S.near_of(p))}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o)), True{}, Equal.sym(Bool, Mo.taker(Some{S.oven(t, S.near_of(p))}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o)), Nat.is_lt(ore(o, x), 10n), put_stove(t, S.near_of(p), b, dir, f, o, x)), t1) : M.Yes(Nat.is_lt(ore(o, x), 10n))}
  +o1 = {(%c2 : {v == Mo.arrive(Some{S.oven(t, S.near_of(p))}, Some{k}, _, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}
    %ft : {v == Mo.arrive(Some{_}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}
    out) : {v == Mo.arrive(Some{S.oven(t, S.near_of(p))}, Some{k}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}}
  (k, (x, (ys, (am, (g, (lt_le(ore(o, x), 10n, lt), (flat, Equal.trans(B.Work, v, Mo.arrive(Some{S.oven(t, S.near_of(p))}, Some{k}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)), S.work(b, S.set(k, S.OnStove{fill(o, x)}, ys), done, todo, sold), o1,
    in_stove(t, S.near_of(p), b, k, dir, f, o, tk, ys, done, todo, sold, x, lt)))))))))

def fill_go1(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +o: En.Ore, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +p: B.Part, +dir: Game.Rot, +f: B.From,
  +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +ft: S.Fit(t, S.AStove{}, p), +tkn: {Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, En.item(o)) == True{} : Bool},
  +out: {v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, En.item(o), tk, S.work(b, ys, done, todo, sold)) : B.Work}, h: Seen(zs, k, S.AStove{})) -> Filled(b, zs, done, todo, sold, o, rope, v):
  (+s, (+gs, r)) = h
  fill_go(t, ps, tk, b, zs, done, todo, sold, o, rope, v, k, ys, p, dir, f, am, flat, ft, tkn, out, s, gs, is_stove(s, r))

law fills:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +tk: B.Tick
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +o: En.Ore
  for +rope: +List<Nat>
  for +v: B.Work
  for h: L.Struck(t, ps, tk, b, zs, done, todo, sold, En.item(o), L.Smelters{}, rope, v)
  Filled(b, zs, done, todo, sold, o, rope, v)

def fills(t, ps, tk, b, zs, done, todo, sold, o, rope, v, h):
  (+k, (+ys, (+p, (+dir, (+f, (+am, (+hk, (+flat, (+ft, (+tkn, (+out, st))))))))))) = h
  fill_go1(t, ps, tk, b, zs, done, todo, sold, o, rope, v, k, ys, p, dir, f, am, flat, ft, tkn, out, seen(zs, k, S.AStove{}, hk))

# ---- Silicon on a belt ----

def loaded(x: S.Slab, +load: M.Load) -> S.Slab:
  match x:
    case S.Slab{l, low, nap, due, seen}:
      S.Slab{load, low, 0n, Et.added(due, 12n, 28n), seen}

# v: the state with one silicon more on belt k; a sleeping belt is listed again.
def Laid(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +rope: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, Nat, +k => Sigma<&2, &2, S.Slab, +x => Sigma<&2, &2, M.Load, +load => Sigma<&2, &2, +List<S.Spot>, +ys =>
    M.Both(M.Yes(L.among(k, rope)), M.Both({S.get(zs, k) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}, M.Both(M.Yes(M.open(S.s_low(x), False{})), M.Both({M.push(S.s_load(x), M.Silicon{}, M.entry(False{})) == Some{load} : Maybe<&2, M.Load>}, M.Both(S.Flat(zs, ys),
      {v == S.work(b, S.set(k, S.OnSlab{loaded(x, load)}, ys), done, M.wake(Nat.is_eq(S.s_nap(x), 60n), k, todo), sold) : B.Work})))))>>>>

# What the belt gives back when it is asked from this side.
def lay(+b: N.Beat, +k: Nat, +ys: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +belt: Bool, +x: S.Slab, e: M.Exit) -> Data:
  M.Yes(B.taken(B.belt_take(e, False{}, belt, S.s_load(x), M.Silicon{}, S.s_low(x))))

def Lays(+b: N.Beat, +k: Nat, +ys: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +belt: Bool, +x: S.Slab, +e: M.Exit) -> Data:
  Sigma<&2, &2, M.Load, +load => M.Both(M.Yes(M.open(S.s_low(x), False{})), M.Both({M.push(S.s_load(x), M.Silicon{}, M.entry(False{})) == Some{load} : Maybe<&2, M.Load>},
    {B.stored(B.belt_take(e, False{}, belt, S.s_load(x), M.Silicon{}, S.s_low(x)), Nat.is_eq(S.s_nap(x), 60n), Some{k}, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnSlab{loaded(x, load)}, ys), done, M.wake(Nat.is_eq(S.s_nap(x), 60n), k, todo), sold) : B.Work}))>

def lay_push(+b: N.Beat, +k: Nat, +ys: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +belt: Bool, x: S.Slab, +j: Nat, +op: M.Yes(M.open(S.s_low(x), False{})), got: Maybe<&2, M.Load>, +g: {M.push(S.s_load(x), M.Silicon{}, M.entry(False{})) == got : Maybe<&2, M.Load>},
  +h: M.Yes(B.taken(B.belted(got, S.s_low(x)))), +w: {B.belt_take(M.Into{j, False{}}, False{}, belt, S.s_load(x), M.Silicon{}, S.s_low(x)) == B.belted(got, S.s_low(x)) : Maybe<&2, B.Cell>}) -> Lays(b, k, ys, done, todo, sold, belt, x, M.Into{j, False{}}):
  match x got:
    case +x None{}:
      Empty.absurd(Lays(b, k, ys, done, todo, sold, belt, x, M.Into{j, False{}}), A.false_true(h))
    case S.Slab{+l, +low, +nap, +due, +seen} Some{+load}:
      (load, (op, (g, (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.Into{j, False{}}, False{}, belt, l, M.Silicon{}, low), Some{B.Belt{load, low, 0n}}, w) : {B.stored(_, Nat.is_eq(nap, 60n), Some{k}, S.work(b, ys, done, todo, sold)) == S.work(b, S.set(k, S.OnSlab{S.Slab{load, low, 0n, Et.added(due, 12n, 28n), seen}}, ys), done, M.wake(Nat.is_eq(nap, 60n), k, todo), sold) : B.Work}
        Equal.cong(+List<B.Cell>, B.Work, z => B.Work{z, done, M.wake(Nat.is_eq(nap, 60n), k, todo), sold, False{}, False{}}, List.set(&2, B.Cell, S.cells(b, ys), k, B.Belt{load, low, 0n}), S.cells(b, S.set(k, S.OnSlab{S.Slab{load, low, 0n, Et.added(due, 12n, 28n), seen}}, ys)),
          Equal.sym(+List<B.Cell>, S.cells(b, S.set(k, S.OnSlab{S.Slab{load, low, 0n, Et.added(due, 12n, 28n), seen}}, ys)), List.set(&2, B.Cell, S.cells(b, ys), k, B.Belt{load, low, 0n}), S.set_cell(b, ys, k, S.OnSlab{S.Slab{load, low, 0n, Et.added(due, 12n, 28n), seen}})))))))

def lay_open(+b: N.Beat, +k: Nat, +ys: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +belt: Bool, +x: S.Slab, +j: Nat, q: Bool, +op: {M.open(S.s_low(x), False{}) == q : Bool}, +h: M.Yes(B.taken(B.belt_in(q && True{}, S.s_load(x), M.Silicon{}, M.entry(False{}), S.s_low(x))))) -> Lays(b, k, ys, done, todo, sold, belt, x, M.Into{j, False{}}):
  match q:
    case False{}:
      Empty.absurd(Lays(b, k, ys, done, todo, sold, belt, x, M.Into{j, False{}}), A.false_true(h))
    case True{}:
      lay_push(b, k, ys, done, todo, sold, belt, x, j, op, M.push(S.s_load(x), M.Silicon{}, M.entry(False{})), {==}, h,
        (%Equal.sym(Bool, M.open(S.s_low(x), False{}), True{}, op) : {B.belt_in(_ && True{}, S.s_load(x), M.Silicon{}, M.entry(False{}), S.s_low(x)) == B.belted(M.push(S.s_load(x), M.Silicon{}, M.entry(False{})), S.s_low(x)) : Maybe<&2, B.Cell>}
          {==}))

def lay_is(+b: N.Beat, +k: Nat, +ys: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +belt: Bool, +x: S.Slab, e: M.Exit, +st: M.Yes(M.straight(e)), +h: lay(b, k, ys, done, todo, sold, belt, x, e)) -> Lays(b, k, ys, done, todo, sold, belt, x, e):
  match e:
    case M.Wall{}:
      Empty.absurd(Lays(b, k, ys, done, todo, sold, belt, x, M.Wall{}), A.false_true(h))
    case M.Sink{}:
      Empty.absurd(Lays(b, k, ys, done, todo, sold, belt, x, M.Sink{}), A.false_true(h))
    case M.Into{+j, True{}}:
      Empty.absurd(Lays(b, k, ys, done, todo, sold, belt, x, M.Into{j, True{}}), A.false_true(st))
    case M.Into{+j, False{}}:
      lay_open(b, k, ys, done, todo, sold, belt, x, j, M.open(S.s_low(x), False{}), {==}, h)

def lay_end(+b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +belt: Bool, +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +x: S.Slab, +g: {S.get(zs, k) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}, +e: M.Exit,
  +out: {v == B.stored(B.belt_take(e, False{}, belt, S.s_load(x), M.Silicon{}, S.s_low(x)), Nat.is_eq(S.s_nap(x), 60n), Some{k}, S.work(b, ys, done, todo, sold)) : B.Work}, h: Lays(b, k, ys, done, todo, sold, belt, x, e)) -> Laid(b, zs, done, todo, sold, rope, v):
  (+load, (+op, (+pu, w))) = h
  (k, (x, (load, (ys, (am, (g, (op, (pu, (flat, Equal.trans(B.Work, v, B.stored(B.belt_take(e, False{}, belt, S.s_load(x), M.Silicon{}, S.s_low(x)), Nat.is_eq(S.s_nap(x), 60n), Some{k}, S.work(b, ys, done, todo, sold)), S.work(b, S.set(k, S.OnSlab{loaded(x, load)}, ys), done, M.wake(Nat.is_eq(S.s_nap(x), 60n), k, todo), sold), out, w))))))))))

def lay_go(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +p: B.Part, +dir: Game.Rot, +f: B.From,
  +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +ft: S.Fit(t, S.ASlab{}, p), +st: M.Yes(M.straight(M.meet(0n, dir, S.rot_of(p)))), +tkn: {Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, M.Silicon{}) == True{} : Bool},
  +out: {v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, M.Silicon{}, tk, S.work(b, ys, done, todo, sold)) : B.Work}, +s: S.Spot, +gs: {S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, i: Is_slab(s)) -> Laid(b, zs, done, todo, sold, rope, v):
  (+x, +q) = i
  +g = {(%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    gs) : {S.get(zs, k) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}}
  +c1 = {S.get_cell(b, zs, k, S.OnSlab{x}, g) : {List.get(&2, B.Cell, S.cells(b, zs), k) == Some{S.cell(b, S.OnSlab{x})} : Maybe<&2, B.Cell>}}
  +c2 = {S.get_cell(b, ys, k, S.OnSlab{x}, S.flat_get(zs, ys, k, S.OnSlab{x}, flat, g, {==})) : {List.get(&2, B.Cell, S.cells(b, ys), k) == Some{S.cell(b, S.OnSlab{x})} : Maybe<&2, B.Cell>}}
  +e = {M.meet(0n, dir, S.rot_of(p)) : M.Exit}
  +t1 = {(%c1 : {Mo.taker(Some{S.road(S.rot_of(p), S.front_of(p))}, _, dir, f, M.Silicon{}) == True{} : Bool}
    %ft : {Mo.taker(Some{_}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, M.Silicon{}) == True{} : Bool}
    tkn) : M.Yes(B.taken(B.belt_take(e, False{}, B.belt_of(f), S.s_load(x), M.Silicon{}, S.s_low(x))))}
  +o1 = {(%c2 : {v == Mo.arrive(Some{S.road(S.rot_of(p), S.front_of(p))}, Some{k}, _, dir, f, M.Silicon{}, tk, S.work(b, ys, done, todo, sold)) : B.Work}
    %ft : {v == Mo.arrive(Some{_}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, M.Silicon{}, tk, S.work(b, ys, done, todo, sold)) : B.Work}
    out) : {v == B.stored(B.belt_take(e, False{}, B.belt_of(f), S.s_load(x), M.Silicon{}, S.s_low(x)), Nat.is_eq(S.s_nap(x), 60n), Some{k}, S.work(b, ys, done, todo, sold)) : B.Work}}
  lay_end(b, zs, done, todo, sold, rope, v, k, ys, B.belt_of(f), am, flat, x, g, e, o1, lay_is(b, k, ys, done, todo, sold, B.belt_of(f), x, e, st, t1))

def lay_go1(+t: M.Timing, +ps: +List<B.Part>, +tk: B.Tick, +b: N.Beat, +zs: +List<S.Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +rope: +List<Nat>, +v: B.Work, +k: Nat, +ys: +List<S.Spot>, +p: B.Part, +dir: Game.Rot, +f: B.From,
  +am: M.Yes(L.among(k, rope)), +flat: S.Flat(zs, ys), +ft: S.Fit(t, S.ASlab{}, p), +st: M.Yes(M.straight(M.meet(0n, dir, S.rot_of(p)))), +tkn: {Mo.taker(Some{p}, List.get(&2, B.Cell, S.cells(b, zs), k), dir, f, M.Silicon{}) == True{} : Bool},
  +out: {v == Mo.arrive(Some{p}, Some{k}, List.get(&2, B.Cell, S.cells(b, ys), k), dir, f, M.Silicon{}, tk, S.work(b, ys, done, todo, sold)) : B.Work}, h: Seen(zs, k, S.ASlab{})) -> Laid(b, zs, done, todo, sold, rope, v):
  (+s, (+gs, r)) = h
  lay_go(t, ps, tk, b, zs, done, todo, sold, rope, v, k, ys, p, dir, f, am, flat, ft, st, tkn, out, s, gs, is_slab(s, r))

law lays:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +tk: B.Tick
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +rope: +List<Nat>
  for +v: B.Work
  for h: L.Struck(t, ps, tk, b, zs, done, todo, sold, M.Silicon{}, L.Belts{}, rope, v)
  Laid(b, zs, done, todo, sold, rope, v)

def lays(t, ps, tk, b, zs, done, todo, sold, rope, v, h):
  (+k, (+ys, (+p, (+dir, (+f, (+am, (+hk, (+flat, (+ft, (+tkn, (+out, st))))))))))) = h
  lay_go1(t, ps, tk, b, zs, done, todo, sold, rope, v, k, ys, p, dir, f, am, flat, ft, st, tkn, out, seen(zs, k, S.ASlab{}, hk))
