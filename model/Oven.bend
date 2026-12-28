import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# What the update of a smelter does (B.cook, then B.dump), in every plant and for
# every order of its neighbours: P(e, n, w) is what the print keeps after the
# smelter gave away n silicon.

# The smelter: its plant, the tick, its index and its neighbours.
type Oven is Data:
  Oven{parts: +List<B.Part>, t: B.Tick, me: Nat, near: +List<B.Way>}

def parts_of(x: Oven) -> +List<B.Part>:
  match x:
    case Oven{parts, t, me, near}:
      parts

def tick_of(x: Oven) -> B.Tick:
  match x:
    case Oven{parts, t, me, near}:
      t

def me_of(x: Oven) -> Nat:
  match x:
    case Oven{parts, t, me, near}:
      me

def near_of(x: Oven) -> +List<B.Way>:
  match x:
    case Oven{parts, t, me, near}:
      near

# v is w with one silicon of the smelter handed to a neighbour.
def Sends(+x: Oven, +w: B.Work, +v: B.Work) -> Type:
  &y:B.Way -> (Mo.Near(y, near_of(x)) &
    Mo.Landing(parts_of(x), tick_of(x), M.Silicon{}, Mo.beyond(parts_of(x), B.plain(me_of(x)), M.Silicon{}, y), w, v))

def Stuck(+x: Oven, +w: B.Work) -> Data:
  Mo.Nobody(near_of(x), parts_of(x), B.cells_of(w), B.plain(me_of(x)), M.Silicon{})

# made is left in the buffer after n of the smelter's silicon left.
def Kept(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven, +e: E, +made: Nat, +n: Nat, +m: Nat, +w: B.Work) -> Type:
  ({m == made : Nat} & P(e, 1n+n, w)) | ({m == 1n+made : Nat} & (P(e, n, w) & Stuck(at(e), w)))

# It lacks something, or it isn't ready: no power, or 10 silicon wait.
def Lacks(ready: Bool, coal: Nat, sand: Nat) -> Type:
  {ready == False{} : Bool} | (T.Le(coal, 0n) | T.Le(sand, 1n))

def Works(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven, +e: E, coal: Nat, sand: Nat, +made: Nat, +p: U32, +gain: U32, +full: U32,
  +a: Nat, +s: Nat, +m: Nat, +q: U32, +w: B.Work) -> Type:
  match coal sand:
    case 1n+c 2n+z:
      ({U32.is_lt(M.rounded((p + gain : U32)), full) == True{} : Bool} & ({a == 1n+c : Nat} & ({s == 2n+z : Nat} & ({m == made : Nat} &
          ({q == M.within(M.rounded((p + gain : U32))) : U32} & P(e, 0n, w)))))) |
        ({U32.is_lt(M.rounded((p + gain : U32)), full) == False{} : Bool} & ({a == c : Nat} & ({s == z : Nat} &
          ({q == M.within((M.rounded((p + gain : U32)) - full : U32)) : U32} & Kept(~E, ~P, ~at, e, made, 0n, m, w)))))
    case _ _:
      Empty

def Cooked(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven, +e: E, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +gain: U32,
  +full: U32, r: B.Moved) -> Type:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      (Lacks(ready, coal, sand) & ({a == coal : Nat} & ({s == sand : Nat} & ({m == made : Nat} & ({q == p : U32} & P(e, 0n, w)))))) |
        Works(~E, ~P, ~at, e, coal, sand, made, p, gain, full, a, s, m, q, w)
    case o:
      Empty

def crafted_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +ready: Bool, +c: Nat, +z: Nat, +made: Nat, +p: U32, +gain: U32, +full: U32, +turn: Nat, +w: B.Work, +i: P(e, 0n, w),
  +en: {U32.is_lt(M.rounded((p + gain : U32)), full) == False{} : Bool}, +got: Maybe<&2, B.Sent>, u: Mo.Unloaded(near_of(at(e)), parts_of(at(e)), tick_of(at(e)), B.plain(me_of(at(e))), M.Silicon{}, w, got)) ->
    Cooked(~E, ~P, ~at, e, ready, 1n+c, 2n+z, made, p, gain, full,
      B.crafted(got, c, z, made, M.within((M.rounded((p + gain : U32)) - full : U32)), turn, w)):
  match u:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, B.Sent>, got, None{}, none) :
        Cooked(~E, ~P, ~at, e, ready, 1n+c, 2n+z, made, p, gain, full,
          B.crafted(_, c, z, made, M.within((M.rounded((p + gain : U32)) - full : U32)), turn, w))
      Inr{Inr{(en, ({==}, ({==}, ({==}, Inr{({==}, (i, dry))}))))}}
    case Inr{x}:
      (+k, x1) = x
      (+v, x2) = x1
      (+y, x3) = x2
      (some, x4) = x3
      (n, l) = x4
      %Equal.sym(Maybe<&2, B.Sent>, got, Some{B.Sent{k, M.Silicon{}, v}}, some) :
        Cooked(~E, ~P, ~at, e, ready, 1n+c, 2n+z, made, p, gain, full,
          B.crafted(_, c, z, made, M.within((M.rounded((p + gain : U32)) - full : U32)), turn, w))
      Inr{Inr{(en, ({==}, ({==}, ({==}, Inl{({==}, pass(e, 0n, w, v, i, (y, (n, l))))}))))}}

def heat_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +ready: Bool, +c: Nat, +z: Nat, +made: Nat, +p: U32, +gain: U32, +full: U32, +turn: Nat, +w: B.Work, +i: P(e, 0n, w),
  b: Bool, +en: {U32.is_lt(M.rounded((p + gain : U32)), full) == b : Bool}) ->
    Cooked(~E, ~P, ~at, e, ready, 1n+c, 2n+z, made, p, gain, full,
      B.heat(b, c, z, made, M.rounded((p + gain : U32)), full, turn, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w)):
  match b:
    case True{}:
      Inr{Inl{(en, ({==}, ({==}, ({==}, ({==}, i)))))}}
    case False{}:
      crafted_is(~E, ~P, ~at, ~valves, ~pass, e, ready, c, z, made, p, gain, full, turn, w, i, en, B.unload(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, B.silicon_only(), w),
        Mo.unload_is(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, M.Silicon{}, w, valves(e, 0n, w, i)))

law cook_is:
  for ~E: Data
  for ~P: E -> Nat -> B.Work -> Data
  for ~at: E -> Oven
  for ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w))
  for ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v)
  for +e: E
  for ready: Bool
  for coal: Nat
  for sand: Nat
  for +made: Nat
  for +p: U32
  for +gain: U32
  for +full: U32
  for +turn: Nat
  for +w: B.Work
  for +i: P(e, 0n, w)
  Cooked(~E, ~P, ~at, e, ready, coal, sand, made, p, gain, full, B.cook(ready, coal, sand, made, p, turn, gain, full, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), w))

def cook_is(E, P, at, valves, pass, e, ready, coal, sand, made, p, gain, full, turn, w, i):
  match ready coal sand:
    case False{} +c +s:
      Inl{(Inl{{==}}, ({==}, ({==}, ({==}, ({==}, i)))))}
    case True{} 0n +s:
      Inl{(Inr{Inl{{==}}}, ({==}, ({==}, ({==}, ({==}, i)))))}
    case True{} 1n++c 0n:
      Inl{(Inr{Inr{{==}}}, ({==}, ({==}, ({==}, ({==}, i)))))}
    case True{} 1n++c 1n:
      Inl{(Inr{Inr{{==}}}, ({==}, ({==}, ({==}, ({==}, i)))))}
    case True{} 1n++c 2n++z:
      heat_is(~E, ~P, ~at, ~valves, ~pass, e, True{}, c, z, made, p, gain, full, turn, w, i, U32.is_lt(M.rounded((p + gain : U32)), full), {==})

# ---- The 5-tick timer ----

def Offers(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven, +e: E, fire: Bool, made: Nat, +n: Nat, +m: Nat, +w: B.Work) -> Type:
  match fire made:
    case True{} 1n++k:
      Kept(~E, ~P, ~at, e, k, n, m, w)
    case _ +k:
      {m == k : Nat} & P(e, n, w)

# Every fifth tick one waiting silicon is offered. n: those given before.
def Timed(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven, +e: E, +fire: Bool, +coal: Nat, +sand: Nat, made: Nat, +p: U32, +n: Nat,
  r: B.Moved) -> Type:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      {a == coal : Nat} & ({s == sand : Nat} & ({q == p : U32} & Offers(~E, ~P, ~at, e, fire, made, n, m, w)))
    case o:
      Empty

def dumped_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Oven,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v),
  +e: E, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +n: Nat, +w: B.Work, +i: P(e, n, w), +got: Maybe<&2, B.Sent>, u: Mo.Unloaded(near_of(at(e)), parts_of(at(e)), tick_of(at(e)), B.plain(me_of(at(e))), M.Silicon{}, w, got)) ->
    Timed(~E, ~P, ~at, e, True{}, coal, sand, 1n+made, p, n, B.dumped(got, coal, sand, made, p, turn, w)):
  match u:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, B.Sent>, got, None{}, none) : Timed(~E, ~P, ~at, e, True{}, coal, sand, 1n+made, p, n, B.dumped(_, coal, sand, made, p, turn, w))
      ({==}, ({==}, ({==}, Inr{({==}, (i, dry))})))
    case Inr{x}:
      (+k, x1) = x
      (+v, x2) = x1
      (+y, x3) = x2
      (some, x4) = x3
      (near, l) = x4
      %Equal.sym(Maybe<&2, B.Sent>, got, Some{B.Sent{k, M.Silicon{}, v}}, some) :
        Timed(~E, ~P, ~at, e, True{}, coal, sand, 1n+made, p, n, B.dumped(_, coal, sand, made, p, turn, w))
      ({==}, ({==}, ({==}, Inl{({==}, pass(e, n, w, v, i, (y, (near, l))))})))

law dump_is:
  for ~E: Data
  for ~P: E -> Nat -> B.Work -> Data
  for ~at: E -> Oven
  for ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w))
  for ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, n, w) -> @l:Sends(at(e), w, v) -> P(e, 1n+n, v)
  for +e: E
  for fire: Bool
  for +coal: Nat
  for +sand: Nat
  for made: Nat
  for +p: U32
  for +turn: Nat
  for +n: Nat
  for +w: B.Work
  for +i: P(e, n, w)
  Timed(~E, ~P, ~at, e, fire, coal, sand, made, p, n, B.dump(fire, parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), B.Moved{B.Smelt{coal, sand, made, p, turn}, w}))

def dump_is(E, P, at, valves, pass, e, fire, coal, sand, made, p, turn, n, w, i):
  match fire made:
    case False{} +m:
      ({==}, ({==}, ({==}, ({==}, i))))
    case True{} 0n:
      ({==}, ({==}, ({==}, ({==}, i))))
    case True{} 1n++m:
      dumped_is(~E, ~P, ~at, ~valves, ~pass, e, coal, sand, m, p, turn, n, w, i, B.unload(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, B.silicon_only(), w), Mo.unload_is(parts_of(at(e)), tick_of(at(e)), me_of(at(e)), near_of(at(e)), turn, M.Silicon{}, w, valves(e, n, w, i)))
