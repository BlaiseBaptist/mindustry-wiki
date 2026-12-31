import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Flow.bend as W
import ./Game.bend as Game
import ./LastSmall.bend as Sm
import ./Law.bend as L
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./SharedSize.bend as S
import ./Yield.bend as Y

# The last case for prints that must work in whatever order they are built: "no print of at most 23 tiles works in whatever
# order its blocks and the belts outside are built". Built(q, d, n) asks Law.works of every design with the tiles, the inlets
# and the outlets of d, each of the three in any order, and the same box and grid. The order in which a design lists its ports
# decides nothing but the numbers and the building order of the belts outside. SmallBuilt is LastSmall.Small with Built in
# place of Law.works. It says less than Small: a print that works in one order only isn't excluded by it. Small gives it
# (small_built), so all that is proved against Law.works counts here too.
#
# A link is stored as the place it points at (Blocks.Tile: to and links), so it means the same block in every order.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- When two tiles are the same ----

def code(b: B.Block) -> Nat:
  match b:
    case B.Smelter{}:
      0n
    case B.Node{}:
      1n
    case B.Conveyor{}:
      2n
    case B.Titanium{}:
      3n
    case B.Armored{}:
      4n
    case B.Plastanium{}:
      5n
    case B.Junction{}:
      6n
    case B.Bridge{}:
      7n
    case B.Phase{}:
      8n
    case B.Sorter{}:
      9n
    case B.Inverted{}:
      10n
    case B.Router{}:
      11n
    case B.Distributor{}:
      12n
    case B.Overflow{}:
      13n
    case B.Underflow{}:
      14n
    case B.Unloader{}:
      15n
    case B.Driver{}:
      16n
    case B.Void{}:
      17n

def named(n: Nat) -> B.Block:
  match n:
    case 0n:
      B.Smelter{}
    case 1n:
      B.Node{}
    case 2n:
      B.Conveyor{}
    case 3n:
      B.Titanium{}
    case 4n:
      B.Armored{}
    case 5n:
      B.Plastanium{}
    case 6n:
      B.Junction{}
    case 7n:
      B.Bridge{}
    case 8n:
      B.Phase{}
    case 9n:
      B.Sorter{}
    case 10n:
      B.Inverted{}
    case 11n:
      B.Router{}
    case 12n:
      B.Distributor{}
    case 13n:
      B.Overflow{}
    case 14n:
      B.Underflow{}
    case 15n:
      B.Unloader{}
    case 16n:
      B.Driver{}
    case _:
      B.Void{}

def named_code(b: B.Block) -> {named(code(b)) == b : B.Block}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def link_is(a: Game.Link, b: Game.Link) -> Bool:
  match a b:
    case Game.Link{x, y} Game.Link{u, v}:
      Nat.is_eq(x, u) && Nat.is_eq(y, v)

def links_are(a: +List<Game.Link>, b: +List<Game.Link>) -> Bool:
  match a b:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, s}:
      link_is(x, y) && links_are(r, s)
    case _ _:
      False{}

def to_is(a: Maybe<&2, Game.Link>, b: Maybe<&2, Game.Link>) -> Bool:
  match a b:
    case None{} None{}:
      True{}
    case Some{x} Some{y}:
      link_is(x, y)
    case _ _:
      False{}

def set_is(a: Maybe<&2, M.Item>, b: Maybe<&2, M.Item>) -> Bool:
  match a b:
    case None{} None{}:
      True{}
    case Some{x} Some{y}:
      M.same_item(x, y)
    case _ _:
      False{}

def tile_is(a: B.Tile, b: B.Tile) -> Bool:
  match a b:
    case B.Tile{b1, x1, y1, r1, i1, t1, l1} B.Tile{b2, x2, y2, r2, i2, t2, l2}:
      Nat.is_eq(code(b1), code(b2)) && (Nat.is_eq(x1, x2) && (Nat.is_eq(y1, y2) && (P.same_rot(r1, r2) && (set_is(i1, i2) && (to_is(t1, t2) && links_are(l1, l2))))))

def rate_is(a: Rate.Rate, b: Rate.Rate) -> Bool:
  match a b:
    case Rate.Rate{n, p} Rate.Rate{m, q}:
      Nat.is_eq(n, m) && Nat.is_eq(p, q)

# An inlet moves whole, with its item and its rate.
def inlet_is(a: P.Inlet, b: P.Inlet) -> Bool:
  match a b:
    case P.Inlet{x1, y1, s1, i1, r1} P.Inlet{x2, y2, s2, i2, r2}:
      Nat.is_eq(x1, x2) && (Nat.is_eq(y1, y2) && (P.same_rot(s1, s2) && (M.same_item(i1, i2) && rate_is(r1, r2))))

def outlet_is(a: P.Outlet, b: P.Outlet) -> Bool:
  match a b:
    case P.Outlet{x1, y1, s1} P.Outlet{x2, y2, s2}:
      Nat.is_eq(x1, x2) && (Nat.is_eq(y1, y2) && P.same_rot(s1, s2))

# ---- The same list in another order ----

def put(~A: Data, t: A, m: Maybe<&2, +List<A>>) -> Maybe<&2, +List<A>>:
  match m:
    case None{}:
      None{}
    case Some{r}:
      Some{t <> r}

def here(~A: Data, same: Bool, t: A, r: +List<A>, rest: Unit -> Maybe<&2, +List<A>>) -> Maybe<&2, +List<A>>:
  match same:
    case True{}:
      Some{r}
    case False{}:
      put(~A, t, rest(Unit{}))

# us without the first entry that is t.
def without(~A: Data, ~eq: A -> A -> Bool, +t: A, us: +List<A>) -> Maybe<&2, +List<A>>:
  match us:
    case Nil{}:
      None{}
    case Con{+u, +r}:
      here(~A, eq(t, u), u, r, _ => without(~A, ~eq, t, r))

def empty(~A: Data, us: +List<A>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Con{u, r}:
      False{}

def then(~A: Data, m: Maybe<&2, +List<A>>, f: +List<A> -> Bool) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{r}:
      f(r)

# us are the entries of ts, each as often, in any order.
def mixed(~A: Data, ~eq: A -> A -> Bool, ts: +List<A>, +us: +List<A>) -> Bool:
  match ts:
    case Nil{}:
      empty(~A, us)
    case Con{+t, +r}:
      then(~A, without(~A, ~eq, t, us), v => mixed(~A, ~eq, r, v))

def rearranged(+ts: +List<B.Tile>, +us: +List<B.Tile>) -> Bool:
  mixed(~B.Tile, ~tile_is, ts, us)

def inlets_mixed(+a: +List<P.Inlet>, +b: +List<P.Inlet>) -> Bool:
  mixed(~P.Inlet, ~inlet_is, a, b)

def outlets_mixed(+a: +List<P.Outlet>, +b: +List<P.Outlet>) -> Bool:
  mixed(~P.Outlet, ~outlet_is, a, b)

# ---- The law ----

def outlets(d: B.Design) -> +List<P.Outlet>:
  match d:
    case B.Design{layout, ins, outs, grid}:
      outs

# d with other lists of tiles, inlets and outlets, in the same box and with the same grid.
def laid(d: B.Design, us: +List<B.Tile>, vs: +List<P.Inlet>, os: +List<P.Outlet>) -> B.Design:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      B.Design{B.Layout{w, h, us}, vs, os, grid}

# d in n copies works for q in whatever order its blocks and the belts outside are built.
def Built(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @+us:+List<B.Tile> -> Yes(rearranged(B.tiles_of(d), us)) -> @+vs:+List<P.Inlet> -> Yes(inlets_mixed(L.inlets(d), vs)) ->
    @+os:+List<P.Outlet> -> Yes(outlets_mixed(outlets(d), os)) -> L.works(q, laid(d, us, vs, os), n)

# The same for Rule.works, the official law.
def BuiltRule(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @+us:+List<B.Tile> -> Yes(rearranged(B.tiles_of(d), us)) -> @+vs:+List<P.Inlet> -> Yes(inlets_mixed(L.inlets(d), vs)) ->
    @+os:+List<P.Outlet> -> Yes(outlets_mixed(outlets(d), os)) -> Rule.works(q, laid(d, us, vs, os), n)

def SmallBuilt() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> W.Yes(Nat.is_lt(0n, n)) -> W.All_needed(q, d, n) -> Built(q, d, n) -> W.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> W.Yes(Nat.is_le(PF.area(d), 23n)) -> Empty

# ---- Tiles that tile_is calls the same are equal ----

def block_true(+a: B.Block, +b: B.Block, +h: Yes(Nat.is_eq(code(a), code(b)))) -> {a == b : B.Block}:
  Equal.trans(B.Block, a, named(code(a)), b, Equal.sym(B.Block, named(code(a)), a, named_code(a)),
    Equal.trans(B.Block, named(code(a)), named(code(b)), b, Equal.cong(Nat, B.Block, k => named(k), code(a), code(b), A.eq_of_is_eq(code(a), code(b), h)), named_code(b)))

def item_true(a: M.Item, b: M.Item, h: Yes(M.same_item(a, b))) -> {a == b : M.Item}:
  match a b:
    case M.Coal{} M.Coal{}:
      {==}
    case M.Sand{} M.Sand{}:
      {==}
    case M.Silicon{} M.Silicon{}:
      {==}
    case M.Coal{} M.Sand{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item}, M.clash(h))
    case M.Coal{} M.Silicon{}:
      Empty.absurd({M.Coal{} == M.Silicon{} : M.Item}, M.clash(h))
    case M.Sand{} M.Coal{}:
      Empty.absurd({M.Sand{} == M.Coal{} : M.Item}, M.clash(h))
    case M.Sand{} M.Silicon{}:
      Empty.absurd({M.Sand{} == M.Silicon{} : M.Item}, M.clash(h))
    case M.Silicon{} M.Coal{}:
      Empty.absurd({M.Silicon{} == M.Coal{} : M.Item}, M.clash(h))
    case M.Silicon{} M.Sand{}:
      Empty.absurd({M.Silicon{} == M.Sand{} : M.Item}, M.clash(h))

def link_true(a: Game.Link, b: Game.Link, +h: Yes(link_is(a, b))) -> {a == b : Game.Link}:
  match a b:
    case Game.Link{+x, +y} Game.Link{+u, +v}:
      %A.eq_of_is_eq(x, u, M.left(Nat.is_eq(x, u), Nat.is_eq(y, v), h)) : {Game.Link{x, y} == Game.Link{_, v} : Game.Link}
      %A.eq_of_is_eq(y, v, M.right(Nat.is_eq(x, u), Nat.is_eq(y, v), h)) : {Game.Link{x, y} == Game.Link{x, _} : Game.Link}
      {==}

def links_true(a: +List<Game.Link>, b: +List<Game.Link>, +h: Yes(links_are(a, b))) -> {a == b : +List<Game.Link>}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, s}:
      Empty.absurd({Nil{} == y <> s : +List<Game.Link>}, M.clash(h))
    case Con{x, r} Nil{}:
      Empty.absurd({x <> r == Nil{} : +List<Game.Link>}, M.clash(h))
    case Con{+x, +r} Con{+y, +s}:
      %link_true(x, y, M.left(link_is(x, y), links_are(r, s), h)) : {x <> r == _ <> s : +List<Game.Link>}
      Equal.cong(+List<Game.Link>, +List<Game.Link>, z => x <> z, r, s, links_true(r, s, M.right(link_is(x, y), links_are(r, s), h)))

def to_true(a: Maybe<&2, Game.Link>, b: Maybe<&2, Game.Link>, +h: Yes(to_is(a, b))) -> {a == b : Maybe<&2, Game.Link>}:
  match a b:
    case None{} None{}:
      {==}
    case None{} Some{y}:
      Empty.absurd({None{} == Some{y} : Maybe<&2, Game.Link>}, M.clash(h))
    case Some{x} None{}:
      Empty.absurd({Some{x} == None{} : Maybe<&2, Game.Link>}, M.clash(h))
    case Some{+x} Some{+y}:
      Equal.cong(Game.Link, Maybe<&2, Game.Link>, z => Some{z}, x, y, link_true(x, y, h))

def set_true(a: Maybe<&2, M.Item>, b: Maybe<&2, M.Item>, +h: Yes(set_is(a, b))) -> {a == b : Maybe<&2, M.Item>}:
  match a b:
    case None{} None{}:
      {==}
    case None{} Some{y}:
      Empty.absurd({None{} == Some{y} : Maybe<&2, M.Item>}, M.clash(h))
    case Some{x} None{}:
      Empty.absurd({Some{x} == None{} : Maybe<&2, M.Item>}, M.clash(h))
    case Some{+x} Some{+y}:
      Equal.cong(M.Item, Maybe<&2, M.Item>, z => Some{z}, x, y, item_true(x, y, h))

law tile_true:
  for +a: B.Tile
  for +b: B.Tile
  for +h: Yes(tile_is(a, b))
  {a == b : B.Tile}

def tile_true(a, b, h):
  match a b:
    case B.Tile{+b1, +x1, +y1, +r1, +i1, +t1, +l1} B.Tile{+b2, +x2, +y2, +r2, +i2, +t2, +l2}:
      +e7 = links_are(l1, l2)
      +e6 = to_is(t1, t2) && e7
      +e5 = set_is(i1, i2) && e6
      +e4 = P.same_rot(r1, r2) && e5
      +e3 = Nat.is_eq(y1, y2) && e4
      +e2 = Nat.is_eq(x1, x2) && e3
      +h2 = {M.right(Nat.is_eq(code(b1), code(b2)), e2, h) : Yes(e2)}
      +h3 = {M.right(Nat.is_eq(x1, x2), e3, h2) : Yes(e3)}
      +h4 = {M.right(Nat.is_eq(y1, y2), e4, h3) : Yes(e4)}
      +h5 = {M.right(P.same_rot(r1, r2), e5, h4) : Yes(e5)}
      +h6 = {M.right(set_is(i1, i2), e6, h5) : Yes(e6)}
      %block_true(b1, b2, M.left(Nat.is_eq(code(b1), code(b2)), e2, h)) : {B.Tile{b1, x1, y1, r1, i1, t1, l1} == B.Tile{_, x2, y2, r2, i2, t2, l2} : B.Tile}
      %A.eq_of_is_eq(x1, x2, M.left(Nat.is_eq(x1, x2), e3, h2)) : {B.Tile{b1, x1, y1, r1, i1, t1, l1} == B.Tile{b1, _, y2, r2, i2, t2, l2} : B.Tile}
      %A.eq_of_is_eq(y1, y2, M.left(Nat.is_eq(y1, y2), e4, h3)) : {B.Tile{b1, x1, y1, r1, i1, t1, l1} == B.Tile{b1, x1, _, r2, i2, t2, l2} : B.Tile}
      %S.rot_eq(r1, r2, M.left(P.same_rot(r1, r2), e5, h4)) : {B.Tile{b1, x1, y1, r1, i1, t1, l1} == B.Tile{b1, x1, y1, _, i2, t2, l2} : B.Tile}
      %set_true(i1, i2, M.left(set_is(i1, i2), e6, h5)) : {B.Tile{b1, x1, y1, r1, i1, t1, l1} == B.Tile{b1, x1, y1, r1, _, t2, l2} : B.Tile}
      %to_true(t1, t2, M.left(to_is(t1, t2), e7, h6)) : {B.Tile{b1, x1, y1, r1, i1, t1, l1} == B.Tile{b1, x1, y1, r1, i1, _, l2} : B.Tile}
      %links_true(l1, l2, M.right(to_is(t1, t2), e7, h6)) : {B.Tile{b1, x1, y1, r1, i1, t1, l1} == B.Tile{b1, x1, y1, r1, i1, t1, _} : B.Tile}
      {==}

# ---- d itself is one of the orders ----

def eq_self(n: Nat) -> Yes(Nat.is_eq(n, n)):
  A.is_eq_of_eq(n, n, {==})

def item_self(i: M.Item) -> Yes(M.same_item(i, i)):
  match i:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def rot_self(r: Game.Rot) -> Yes(P.same_rot(r, r)):
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def link_self(a: Game.Link) -> Yes(link_is(a, a)):
  match a:
    case Game.Link{+x, +y}:
      M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), eq_self(x), eq_self(y))

def links_self(a: +List<Game.Link>) -> Yes(links_are(a, a)):
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.joined(link_is(x, x), links_are(r, r), link_self(x), links_self(r))

def to_self(a: Maybe<&2, Game.Link>) -> Yes(to_is(a, a)):
  match a:
    case None{}:
      {==}
    case Some{x}:
      link_self(x)

def set_self(a: Maybe<&2, M.Item>) -> Yes(set_is(a, a)):
  match a:
    case None{}:
      {==}
    case Some{x}:
      item_self(x)

def tile_self(t: B.Tile) -> Yes(tile_is(t, t)):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      +e7 = links_are(ls, ls)
      +e6 = to_is(to, to) && e7
      +e5 = set_is(i, i) && e6
      +e4 = P.same_rot(r, r) && e5
      +e3 = Nat.is_eq(y, y) && e4
      +e2 = Nat.is_eq(x, x) && e3
      M.joined(Nat.is_eq(code(b), code(b)), e2, eq_self(code(b)), M.joined(Nat.is_eq(x, x), e3, eq_self(x), M.joined(Nat.is_eq(y, y), e4, eq_self(y),
        M.joined(P.same_rot(r, r), e5, rot_self(r), M.joined(set_is(i, i), e6, set_self(i), M.joined(to_is(to, to), e7, to_self(to), links_self(ls)))))))

def rate_self(r: Rate.Rate) -> Yes(rate_is(r, r)):
  match r:
    case Rate.Rate{+n, +p}:
      M.joined(Nat.is_eq(n, n), Nat.is_eq(p, p), eq_self(n), eq_self(p))

def inlet_self(a: P.Inlet) -> Yes(inlet_is(a, a)):
  match a:
    case P.Inlet{+x, +y, +s, +i, +r}:
      +e4 = M.same_item(i, i) && rate_is(r, r)
      +e3 = P.same_rot(s, s) && e4
      M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y) && e3, eq_self(x), M.joined(Nat.is_eq(y, y), e3, eq_self(y),
        M.joined(P.same_rot(s, s), e4, rot_self(s), M.joined(M.same_item(i, i), rate_is(r, r), item_self(i), rate_self(r)))))

def outlet_self(a: P.Outlet) -> Yes(outlet_is(a, a)):
  match a:
    case P.Outlet{+x, +y, +s}:
      M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y) && P.same_rot(s, s), eq_self(x), M.joined(Nat.is_eq(y, y), P.same_rot(s, s), eq_self(y), rot_self(s)))

# The first entry that is t goes; if that is the head, the rest stays.
def head_goes(~A: Data, ~eq: A -> A -> Bool, +t: A, +r: +List<A>, +self: Yes(eq(t, t))) -> {without(~A, ~eq, t, t <> r) == Some{r} : Maybe<&2, +List<A>>}:
  %Equal.sym(Bool, eq(t, t), True{}, self) : {here(~A, _, t, r, _ => without(~A, ~eq, t, r)) == Some{r} : Maybe<&2, +List<A>>}
  {==}

def same_list(~A: Data, ~eq: A -> A -> Bool, ~self: @+t:A -> Yes(eq(t, t)), ts: +List<A>) -> Yes(mixed(~A, ~eq, ts, ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Maybe<&2, +List<A>>, without(~A, ~eq, t, t <> r), Some{r}, head_goes(~A, ~eq, t, r, self(t))) : Yes(then(~A, _, v => mixed(~A, ~eq, r, v)))
      same_list(~A, ~eq, ~self, r)

def same_order(+ts: +List<B.Tile>) -> Yes(rearranged(ts, ts)):
  same_list(~B.Tile, ~tile_is, ~(+t => tile_self(t)), ts)

def same_inlets(+ts: +List<P.Inlet>) -> Yes(inlets_mixed(ts, ts)):
  same_list(~P.Inlet, ~inlet_is, ~(+t => inlet_self(t)), ts)

def same_outlets(+ts: +List<P.Outlet>) -> Yes(outlets_mixed(ts, ts)):
  same_list(~P.Outlet, ~outlet_is, ~(+t => outlet_self(t)), ts)

def laid_self(d: B.Design) -> {laid(d, B.tiles_of(d), L.inlets(d), outlets(d)) == d : B.Design}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def built_works(+q: Rate.Request, +d: B.Design, +n: Nat, b: Built(q, d, n)) -> L.works(q, d, n):
  %laid_self(d) : L.works(q, _, n)
  b(B.tiles_of(d), same_order(B.tiles_of(d)), L.inlets(d), same_inlets(L.inlets(d)), outlets(d), same_outlets(outlets(d)))

# The proof is asked for twice, as in Rule.works_steady.
def rule_built(+q: Rate.Request, +d: B.Design, +n: Nat, b: BuiltRule(q, d, n), again: BuiltRule(q, d, n)) -> Built(q, d, n):
  +us => +h => +vs => +hi => +os => +ho => Rule.works_steady(q, laid(d, us, vs, os), n, b(us, h, vs, hi, os, ho), again(us, h, vs, hi, os, ho))

# What is proved for Law.works counts for Built.
law small_built:
  for s: Sm.Small()
  SmallBuilt()

def small_built(s):
  +q => +d => +n => +want => +pn => +al => b => +e => +size => s(q, d, n, want, pn, al, built_works(q, d, n, b), e, size)

# How a refutation carries over: us, vs and os may be any order of d's tiles, inlets and outlets, chosen for d. Then only
# the design with those lists has to fail.
law one_order_fails:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +us: +List<B.Tile>
  for +vs: +List<P.Inlet>
  for +os: +List<P.Outlet>
  for +same: Yes(rearranged(B.tiles_of(d), us))
  for +ins: Yes(inlets_mixed(L.inlets(d), vs))
  for +outs: Yes(outlets_mixed(outlets(d), os))
  for no: L.works(q, laid(d, us, vs, os), n) -> Empty
  for b: Built(q, d, n)
  Empty

def one_order_fails(q, d, n, us, vs, os, same, ins, outs, no, b):
  no(b(us, same, vs, ins, os, outs))

# ---- With power ----
# In a print with two or more nodes the order of the tiles can take a smelter's power away: a node's configuration drops
# links that other nodes made to it, if they are named from one end only. An order for a refutation is to leave all smelters
# lit, so a print isn't refuted for that alone. Built doesn't say so itself: each refutation shows all_lit for its order.

def has_power(p: B.Part) -> Bool:
  match p:
    case B.Oven{powered, gain, full, near}:
      powered
    case B.Span{phase, powered, to, open, near}:
      Bool.not(phase) || powered
    case o:
      True{}

def all_lit(ps: +List<B.Part>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      has_power(p) && all_lit(r)
