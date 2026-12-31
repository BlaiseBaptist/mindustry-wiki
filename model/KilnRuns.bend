import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./KilnClock.bend as K
import ./Rate.bend as R
import ./Timing.bend as T

# The 4x2 print for one kiln (metaglass from lead and sand) on the tick model of
# GenBlocks.bend, for every neighbour order (Luck), every supply and both
# timings: the model is a short machine whose state is a few numbers. Written by
# explore/metaglass/gen/gen.py after the pattern of FourRuns.bend, from which
# everything that doesn't depend on the maker is taken.
#
#     C K K N      C  conveyor pointing east: the sand inlet, fed from the west
#     C K K C      C  conveyor pointing east: the lead inlet; the right C: outlet
#
# Site indices: 0 kiln, 1 lead belt, 2 sand belt, 3 outlet belt, 4 node,
# 5 and 6 the belts the supply stands on, 7 the sink behind the outlet.
# Items: 0 lead, 1 metaglass, 2 sand.

# ---- The 4x2 and its plant ----

def p4x2(cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.kiln()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 0n, Game.West{}, 0n, R.Rate{cn, cd}},
     G.Inlet{0n, 1n, Game.West{}, 2n, R.Rate{sn, sd}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def places() -> +List<G.Tile>:
  [G.Tile{G.Factory{Rs.kiln()}, 5n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 4n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Node{}, 7n, 5n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
   G.Tile{G.Conveyor{}, 3n, 4n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Conveyor{}, 3n, 5n, Game.East{}, None{}, None{}, []},
   G.Tile{G.Void{}, 8n, 4n, Game.East{}, None{}, None{}, []}]

def belt(front: Maybe<&2, Nat>) -> G.Part:
  G.track(18790482, False{}, Game.East{}, front, places())

def feeds(cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> +List<G.Feed>:
  [G.Feed{Some{1n}, Game.East{}, 5n, 0n, R.per_tick(R.Rate{cn, cd})},
   G.Feed{Some{2n}, Game.East{}, 6n, 2n, R.per_tick(R.Rate{sn, sd})}]

def raw(oven: G.Part, f1: Maybe<&2, Nat>, f2: Maybe<&2, Nat>, f3: Maybe<&2, Nat>, f5: Maybe<&2, Nat>,
  f6: Maybe<&2, Nat>, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[oven, belt(f1), belt(f2), belt(f3), G.Fixed{}, belt(f5), belt(f6), G.Sink{1n}], fs, 0n}

def plant(t: M.Timing, near: +List<B.Way>, fs: +List<G.Feed>) -> G.Plant:
  raw(G.oven(t, Rs.kiln(), True{}, near), Some{0n}, Some{0n}, Some{7n}, Some{1n}, Some{2n}, fs)

# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) ->
    {G.compile(G.Job{Rs.metaglass(), p4x2(cn, cd, sn, sd), t, l}) == plant(t, F.near_of(l), feeds(cn, cd, sn, sd)) : G.Plant}:
  match l:
    case B.Luck{o, u}:
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 1n), [F.way(0n, Game.East{}), F.way(2n, Game.North{}), F.way(5n, Game.West{})])), Game.East{}), Some{0n},
        F.front_three(B.row_at(o, 1n), F.way(0n, Game.East{}), F.way(2n, Game.North{}), F.way(5n, Game.West{}), Game.East{}, Some{0n}, F.f1_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, F.near_of(B.Luck{o, u})), _,
          B.pick4(B.four(B.permute(B.row_at(o, 2n), [F.way(0n, Game.East{}), F.way(1n, Game.South{}), F.way(6n, Game.West{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 3n), [F.way(0n, Game.West{}), F.way(4n, Game.North{}), F.way(7n, Game.East{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [F.way(1n, Game.East{}), F.way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [F.way(2n, Game.East{}), F.way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, F.near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 2n), [F.way(0n, Game.East{}), F.way(1n, Game.South{}), F.way(6n, Game.West{})])), Game.East{}), Some{0n},
        F.front_three(B.row_at(o, 2n), F.way(0n, Game.East{}), F.way(1n, Game.South{}), F.way(6n, Game.West{}), Game.East{}, Some{0n}, F.f2_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, F.near_of(B.Luck{o, u})), Some{0n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 3n), [F.way(0n, Game.West{}), F.way(4n, Game.North{}), F.way(7n, Game.East{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [F.way(1n, Game.East{}), F.way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [F.way(2n, Game.East{}), F.way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, F.near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 3n), [F.way(0n, Game.West{}), F.way(4n, Game.North{}), F.way(7n, Game.East{})])), Game.East{}), Some{7n},
        F.front_three(B.row_at(o, 3n), F.way(0n, Game.West{}), F.way(4n, Game.North{}), F.way(7n, Game.East{}), Game.East{}, Some{7n}, F.f3_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, F.near_of(B.Luck{o, u})), Some{0n}, Some{0n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 5n), [F.way(1n, Game.East{}), F.way(6n, Game.North{})])), Game.East{}),
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [F.way(2n, Game.East{}), F.way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, F.near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 5n), [F.way(1n, Game.East{}), F.way(6n, Game.North{})])), Game.East{}), Some{1n},
        F.front_two(B.row_at(o, 5n), F.way(1n, Game.East{}), F.way(6n, Game.North{}), Game.East{}, Some{1n}, F.f5_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, F.near_of(B.Luck{o, u})), Some{0n}, Some{0n}, Some{7n}, _,
          B.pick4(B.four(B.permute(B.row_at(o, 6n), [F.way(2n, Game.East{}), F.way(5n, Game.South{})])), Game.East{}),
          feeds(cn, cd, sn, sd)) == plant(t, F.near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(B.four(B.permute(B.row_at(o, 6n), [F.way(2n, Game.East{}), F.way(5n, Game.South{})])), Game.East{}), Some{2n},
        F.front_two(B.row_at(o, 6n), F.way(2n, Game.East{}), F.way(5n, Game.South{}), Game.East{}, Some{2n}, F.f6_all)) :
        {raw(G.oven(t, Rs.kiln(), True{}, F.near_of(B.Luck{o, u})), Some{0n}, Some{0n}, Some{7n}, Some{1n}, _,
          feeds(cn, cd, sn, sd)) == plant(t, F.near_of(B.Luck{o, u}), feeds(cn, cd, sn, sd)) : G.Plant}
      {==}

def parts(g: U32, fu: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, True{}, g, fu, near}, belt(Some{0n}), belt(Some{0n}), belt(Some{7n}), G.Fixed{}, belt(Some{1n}), belt(Some{2n}),
   G.Sink{1n}]

def load(+i: Nat, b: F.Pos) -> G.Load:
  match b:
    case F.P0{}:
      G.Empty{}
    case F.P1{p}:
      G.One{i, p}
    case F.P2{p, q}:
      G.Two{i, p, i, q}
    case F.P3{p, q, r}:
      G.Three{i, p, i, q, i, r}

def cells(z: F.Z) -> +List<G.Cell>:
  match z:
    case F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}:
      [G.Craft{Rs.kiln(), [a, m, s], pr, tn}, G.Belt{load(0n, b1), lo1, n1}, G.Belt{load(2n, b2), lo2, n2},
       G.Belt{load(1n, b3), lo3, n3}, G.Still{}, G.Belt{G.Empty{}, M.one(), n5},
       G.Belt{G.Empty{}, M.one(), n6}, G.Still{}]

# The work of a tick: no wrong item has left.
def work(z: F.Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> G.Work:
  G.Work{cells(z), done, todo, sold, False{}, lost}

def wk(x: F.St) -> G.Work:
  match x:
    case F.St{z, done, todo, sold, lost}:
      work(z, done, todo, sold, lost)

def gave(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

# A lead offered to the kiln goes in while it holds fewer than 10.
def give_lead.at(room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool},
  +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(room, work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.kiln(), [1n+a, m, s], pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         Some{work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.kiln(), [1n+a, m, s], pr, tn}), False{}, Some{0n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} ==
         Some{work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a, 10n), False{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.kiln(), [1n+a, m, s], pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         None{} : Maybe<&2, G.Work>}
      {==}

def give_lead(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(Nat.is_lt(a, 10n), work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, G.Work>}:
  give_lead.at(Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, f, done, todo, sold, lost)

# Belt 1 after its update, before it is put back: the work still holds its old cell.
def moved1(o: F.Out, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case F.Out{x, b, lo}:
      G.Moved{G.Belt{load(0n, b), lo, 0n}, work(F.Z{x, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def settled1(o: F.Out, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.settle(1n, moved1(o, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) == wk(F.put1(o, s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}:
  match o:
    case F.Out{x, b, lo}:
      {==}

def one1.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.one.go(G.exits(end, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 0n, p, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved1(F.m1(end, room, a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_lead.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.one.go(_, 0n, p, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(F.m1(True{}, True{}, a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}
        case False{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_lead.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.one.go(_, 0n, p, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(F.m1(True{}, False{}, a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}

def move1_1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move1(0n, p, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(F.mv1(a, p), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  one1.at(U32.is_le(M.one(), p), Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, done, todo, sold, lost)

def two1.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.two.go(G.exits(end, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 0n, p, 0n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved1(F.m2(end, room, a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_lead.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.two.go(_, 0n, p, 0n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(F.m2(True{}, True{}, a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          move1_1(1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, F.speed(), M.one()), done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_lead.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.two.go(_, 0n, p, 0n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(F.m2(True{}, False{}, a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}

def move2_1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move2(0n, p, 0n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(F.mv2(a, p, q), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  two1.at(U32.is_le(M.one(), p), Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, done, todo, sold, lost)

def three1.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.three.go(G.exits(end, parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 0n, p, 0n, q, 0n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved1(F.m3(end, room, a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_lead.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.three.go(_, 0n, p, 0n, q, 0n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(F.m3(True{}, True{}, a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          move2_1(1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, F.speed(), M.one()), r, done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(F.Z{1n+a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_lead.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{1n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.three.go(_, 0n, p, 0n, q, 0n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved1(F.m3(True{}, False{}, a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}

def move3_1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move3(0n, p, 0n, q, 0n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved1(F.mv3(a, p, q, r), s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  three1.at(U32.is_le(M.one(), p), Nat.is_lt(a, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, r, done, todo, sold, lost)

def idle1(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 1n, work(F.Z{a, s, m, pr, tn, F.P0{}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(F.rest(gone, F.Z{a, s, m, pr, tn, F.P0{}, M.one(), d, b2, lo2, n2, b3, lo3, n3, n5, n6}, 1n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit1(b1: F.Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(0n, b1), lo1, n1}}, Some{belt(Some{0n})}, parts(g, fu, near), t, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(F.vis1(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : G.Work}:
  match b1:
    case F.P0{}:
      idle1(Nat.is_eq(F.nap(n1), 60n), F.nap(n1), a, s, m, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case F.P1{+p}:
      %Equal.sym(G.Moved, G.move1(0n, M.lead(p, F.speed(), M.one()), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, F.P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved1(F.mv1(a, M.lead(p, F.speed(), M.one())), s, m, pr, tn, F.P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move1_1(a, s, m, pr, tn, F.P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), done, todo, sold, lost)) :
        {G.settle(1n, _) == wk(F.put1(F.mv1(a, M.lead(p, F.speed(), M.one())), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}
      settled1(F.mv1(a, M.lead(p, F.speed(), M.one())), s, m, pr, tn, F.P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case F.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(0n, M.lead(p, F.speed(), M.one()), 0n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, F.P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved1(F.mv2(a, M.lead(p, F.speed(), M.one()), q), s, m, pr, tn, F.P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move2_1(a, s, m, pr, tn, F.P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), q, done, todo, sold, lost)) :
        {G.settle(1n, _) == wk(F.put1(F.mv2(a, M.lead(p, F.speed(), M.one()), q), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}
      settled1(F.mv2(a, M.lead(p, F.speed(), M.one()), q), s, m, pr, tn, F.P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case F.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(0n, M.lead(p, F.speed(), M.one()), 0n, q, 0n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{1n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, F.P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved1(F.mv3(a, M.lead(p, F.speed(), M.one()), q, r), s, m, pr, tn, F.P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move3_1(a, s, m, pr, tn, F.P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(1n, _) == wk(F.put1(F.mv3(a, M.lead(p, F.speed(), M.one()), q, r), s, m, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}
      settled1(F.mv3(a, M.lead(p, F.speed(), M.one()), q, r), s, m, pr, tn, F.P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

# A sand offered to the kiln goes in while it holds fewer than 10.
def give_sand.at(room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool},
  +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(room, work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.kiln(), [a, m, 1n+s], pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         Some{work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.kiln(), [a, m, 1n+s], pr, tn}), False{}, Some{0n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} ==
         Some{work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), False{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.kiln(), [a, m, 1n+s], pr, tn})), parts(g, fu, near), t, Some{0n}, Game.East{}, f, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         None{} : Maybe<&2, G.Work>}
      {==}

def give_sand(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +f: B.From, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, f, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     gave(Nat.is_lt(s, 10n), work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : Maybe<&2, G.Work>}:
  give_sand.at(Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, f, done, todo, sold, lost)

# Belt 2 after its update, before it is put back: the work still holds its old cell.
def moved2(o: F.Out, +a: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case F.Out{x, b, lo}:
      G.Moved{G.Belt{load(2n, b), lo, 0n}, work(F.Z{a, x, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def settled2(o: F.Out, +a: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.settle(2n, moved2(o, a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)) == wk(F.put2(o, a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}:
  match o:
    case F.Out{x, b, lo}:
      {==}

def one2.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.one.go(G.exits(end, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 2n, p, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved2(F.m1(end, room, s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.one.go(_, 2n, p, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(F.m1(True{}, True{}, s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}
        case False{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.one.go(_, 2n, p, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(F.m1(True{}, False{}, s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}

def move1_2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move1(2n, p, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(F.mv1(s, p), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  one2.at(U32.is_le(M.one(), p), Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, done, todo, sold, lost)

def two2.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.two.go(G.exits(end, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 2n, p, 2n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved2(F.m2(end, room, s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.two.go(_, 2n, p, 2n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(F.m2(True{}, True{}, s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          move1_2(a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, F.speed(), M.one()), done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.two.go(_, 2n, p, 2n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(F.m2(True{}, False{}, s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}

def move2_2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move2(2n, p, 2n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(F.mv2(s, p, q), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  two2.at(U32.is_le(M.one(), p), Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, done, todo, sold, lost)

def three2.at(end: Bool, room: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.three.go(G.exits(end, parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 2n, p, 2n, q, 2n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved2(F.m3(end, room, s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      match room:
        case True{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(True{}, work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.three.go(_, 2n, p, 2n, q, 2n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(F.m3(True{}, True{}, s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          move2_2(a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, F.speed(), M.one()), r, done, todo, sold, lost)
        case False{}:
          %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(False{}, work(F.Z{a, 1n+s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            give_sand.at(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near, t, B.From{2n, True{}, False{}, False{}, False{}, False{}}, done, todo, sold, lost)) :
            {G.three.go(_, 2n, p, 2n, q, 2n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved2(F.m3(True{}, False{}, s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}
          {==}

def move3_2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move3(2n, p, 2n, q, 2n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved2(F.mv3(s, p, q, r), a, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost) : G.Moved}:
  three2.at(U32.is_le(M.one(), p), Nat.is_lt(s, 10n), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, p, q, r, done, todo, sold, lost)

def idle2(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P0{}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(F.rest(gone, F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P0{}, M.one(), d, b3, lo3, n3, n5, n6}, 2n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit2(b2: F.Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(2n, b2), lo2, n2}}, Some{belt(Some{0n})}, parts(g, fu, near), t, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(F.vis2(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : G.Work}:
  match b2:
    case F.P0{}:
      idle2(Nat.is_eq(F.nap(n2), 60n), F.nap(n2), a, s, m, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case F.P1{+p}:
      %Equal.sym(G.Moved, G.move1(2n, M.lead(p, F.speed(), M.one()), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P1{p}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved2(F.mv1(s, M.lead(p, F.speed(), M.one())), a, m, pr, tn, b1, lo1, n1, F.P1{p}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move1_2(a, s, m, pr, tn, b1, lo1, n1, F.P1{p}, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), done, todo, sold, lost)) :
        {G.settle(2n, _) == wk(F.put2(F.mv1(s, M.lead(p, F.speed(), M.one())), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}
      settled2(F.mv1(s, M.lead(p, F.speed(), M.one())), a, m, pr, tn, b1, lo1, n1, F.P1{p}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case F.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(2n, M.lead(p, F.speed(), M.one()), 2n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved2(F.mv2(s, M.lead(p, F.speed(), M.one()), q), a, m, pr, tn, b1, lo1, n1, F.P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move2_2(a, s, m, pr, tn, b1, lo1, n1, F.P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), q, done, todo, sold, lost)) :
        {G.settle(2n, _) == wk(F.put2(F.mv2(s, M.lead(p, F.speed(), M.one()), q), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}
      settled2(F.mv2(s, M.lead(p, F.speed(), M.one()), q), a, m, pr, tn, b1, lo1, n1, F.P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)
    case F.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(2n, M.lead(p, F.speed(), M.one()), 2n, q, 2n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{2n, Some{0n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved2(F.mv3(s, M.lead(p, F.speed(), M.one()), q, r), a, m, pr, tn, b1, lo1, n1, F.P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost),
        move3_2(a, s, m, pr, tn, b1, lo1, n1, F.P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(2n, _) == wk(F.put2(F.mv3(s, M.lead(p, F.speed(), M.one()), q, r), a, m, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, todo, sold, lost)) : G.Work}
      settled2(F.mv3(s, M.lead(p, F.speed(), M.one()), q, r), a, m, pr, tn, b1, lo1, n1, F.P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def moved3(o: F.Out, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> G.Moved:
  match o:
    case F.Out{x, b, lo}:
      G.Moved{G.Belt{load(1n, b), lo, 0n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, x, lost)}

def settled3(o: F.Out, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) ->
    {G.settle(3n, moved3(o, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost)) == wk(F.put3(o, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : G.Work}:
  match o:
    case F.Out{x, b, lo}:
      {==}

def one3.at(end: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.one.go(G.exits(end, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 1n, p, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved3(F.e1(end, sold, p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def move1_3(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move1(1n, p, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved3(F.ev1(sold, p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : G.Moved}:
  one3.at(U32.is_le(M.one(), p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, p, done, todo, sold, lost)

def two3.at(end: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.two.go(G.exits(end, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 1n, p, 1n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved3(F.e2(end, sold, p, q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move1_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, F.speed(), M.one()), done, todo, 1n+sold, lost)

def move2_3(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move2(1n, p, 1n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved3(F.ev2(sold, p, q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : G.Moved}:
  two3.at(U32.is_le(M.one(), p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, p, q, done, todo, sold, lost)

def three3.at(end: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.three.go(G.exits(end, parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), 1n, p, 1n, q, 1n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved3(F.e3(end, sold, p, q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move2_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, M.lead(q, F.speed(), M.one()), r, done, todo, 1n+sold, lost)

def move3_3(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.move3(1n, p, 1n, q, 1n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == moved3(F.ev3(sold, p, q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, lost) : G.Moved}:
  three3.at(U32.is_le(M.one(), p), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, p, q, r, done, todo, sold, lost)

def idle3(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 3n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(F.rest(gone, F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, M.one(), d, n5, n6}, 3n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit3(b3: F.Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(1n, b3), lo3, n3}}, Some{belt(Some{7n})}, parts(g, fu, near), t, 3n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(F.vis3(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : G.Work}:
  match b3:
    case F.P0{}:
      idle3(Nat.is_eq(F.nap(n3), 60n), F.nap(n3), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, done, todo, sold, lost)
    case F.P1{+p}:
      %Equal.sym(G.Moved, G.move1(1n, M.lead(p, F.speed(), M.one()), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved3(F.ev1(sold, M.lead(p, F.speed(), M.one())), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6, done, todo, lost),
        move1_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(F.put3(F.ev1(sold, M.lead(p, F.speed(), M.one())), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : G.Work}
      settled3(F.ev1(sold, M.lead(p, F.speed(), M.one())), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6, done, todo, lost)
    case F.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(1n, M.lead(p, F.speed(), M.one()), 1n, q, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved3(F.ev2(sold, M.lead(p, F.speed(), M.one()), q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6, done, todo, lost),
        move2_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), q, done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(F.put3(F.ev2(sold, M.lead(p, F.speed(), M.one()), q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : G.Work}
      settled3(F.ev2(sold, M.lead(p, F.speed(), M.one()), q), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6, done, todo, lost)
    case F.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(1n, M.lead(p, F.speed(), M.one()), 1n, q, 1n, r, F.speed(), M.one(), parts(g, fu, near), t, B.Lane{3n, Some{7n}, Game.East{}}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6}, done, todo, sold, lost)),
        moved3(F.ev3(sold, M.lead(p, F.speed(), M.one()), q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6, done, todo, lost),
        move3_3(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6, g, fu, near, t, M.lead(p, F.speed(), M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(F.put3(F.ev3(sold, M.lead(p, F.speed(), M.one()), q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, todo, lost)) : G.Work}
      settled3(F.ev3(sold, M.lead(p, F.speed(), M.one()), q, r), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6, done, todo, lost)

def idle5(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 5n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(F.rest(gone, F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, d, n6}, 5n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def idle6(gone: Bool, +d: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 6n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(F.rest(gone, F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, d}, 6n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit5(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{G.Empty{}, M.one(), n5}}, Some{belt(Some{1n})}, parts(g, fu, near), t, 5n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(F.vis5(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : G.Work}:
  idle5(Nat.is_eq(F.nap(n5), 60n), F.nap(n5), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def visit6(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{G.Empty{}, M.one(), n6}}, Some{belt(Some{2n})}, parts(g, fu, near), t, 6n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(F.vis6(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) : G.Work}:
  idle6(Nat.is_eq(F.nap(n6), 60n), F.nap(n6), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def visit4(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Still{}}, Some{G.Fixed{}}, parts(g, fu, near), t, 4n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit7(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(g, fu, near), t, 7n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, todo, sold, lost}) : G.Work}:
  {==}

# An index past the last block: the update loop is lost.
def visit8(+i: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(None{}, None{}, parts(g, fu, near), t, (8n+i), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == wk(F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+i) <> done, todo, sold, True{}}) : G.Work}:
  {==}

def sought(x: Maybe<&2, Nat>) -> Maybe<&2, G.Found>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{G.Found{k, 3n, Game.East{}, 1n}}

def wanted(h: Bool) -> Maybe<&2, Nat>:
  match h:
    case True{}:
      Some{1n}
    case False{}:
      None{}

def can_open(b3: F.Pos, +lo3: U32) -> {G.taken(G.belt_in(True{}, load(1n, b3), 1n, 0, lo3)) == F.can3(True{}, b3) : Bool}:
  match b3:
    case F.P0{}:
      {==}
    case F.P1{p}:
      {==}
    case F.P2{p, q}:
      {==}
    case F.P3{p, q, r}:
      {==}

def acc3(open: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == open : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>) -> {G.accepts(3n, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{G.Belt{load(1n, b3), lo3, n3}}, Game.East{}, B.plain(0n), 1n) == F.can3(open, b3) : Bool}:
  match open:
    case True{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) : {G.taken(G.belt_in(_ && True{}, load(1n, b3), 1n, 0, lo3)) == F.can3(True{}, b3) : Bool}
      can_open(b3, lo3)
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), False{}, e) : {G.taken(G.belt_in(_ && True{}, load(1n, b3), 1n, 0, lo3)) == False{} : Bool}
      {==}

def due_N1(now: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>) ->
    {G.due(now, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N1{})) == None{} : Maybe<&2, Nat>}:
  match now:
    case True{}:
      {==}
    case False{}:
      {==}

def due_N2(now: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>) ->
    {G.due(now, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N2{})) == None{} : Maybe<&2, Nat>}:
  match now:
    case True{}:
      {==}
    case False{}:
      {==}

def due_N4(now: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>) ->
    {G.due(now, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N4{})) == None{} : Maybe<&2, Nat>}:
  match now:
    case True{}:
      {==}
    case False{}:
      {==}

def first_w(ok: Bool, rest: Unit -> Maybe<&2, Nat>, e: {rest(Unit{}) == None{} : Maybe<&2, Nat>}) -> {G.first_taken(ok, 1n, rest) == wanted(ok) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      e

def due_N3(now: Bool, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +e3: {G.accepts(3n, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{G.Belt{load(1n, b3), lo3, n3}}, Game.East{}, B.plain(0n), 1n) == ok : Bool}) ->
    {G.due(now, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N3{})) == wanted(now && ok) : Maybe<&2, Nat>}:
  match now:
    case True{}:
      %Equal.sym(Bool, G.accepts(3n, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{G.Belt{load(1n, b3), lo3, n3}}, Game.East{}, B.plain(0n), 1n), ok, e3) : {G.first_taken(_, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}
      first_w(ok, u => None{}, {==})
    case False{}:
      {==}

def found_w(h: Bool, +k: Nat, rest: Unit -> Maybe<&2, G.Found>, later: Maybe<&2, Nat>,
  e: {rest(Unit{}) == sought(later) : Maybe<&2, G.Found>}) ->
    {G.found(wanted(h), F.wayk(F.N3{}), k, rest) == sought(F.mpick(h, k, later)) : Maybe<&2, G.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      e

# The search finds the outlet belt or nothing, whatever the order of the neighbours.
def seek_eq(ks: +List<F.Which>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {G.accepts(3n, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{G.Belt{load(1n, b3), lo3, n3}}, Game.East{}, B.plain(0n), 1n) == ok : Bool}) ->
    {G.seek(F.ways(ks), k, turn, late, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})) == sought(F.mseek(ks, k, turn, late, ok)) : Maybe<&2, G.Found>}:
  match ks:
    case Nil{}:
      {==}
    case Con{F.N1{}, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N1{})), None{},
        due_N1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near)) :
        {G.found(_, F.wayk(F.N1{}), k, u => G.seek(F.ways(r), 1n+k, turn, late, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}))) ==
         sought(F.mseek(r, 1n+k, turn, late, ok)) : Maybe<&2, G.Found>}
      seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)
    case Con{F.N2{}, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N2{})), None{},
        due_N2(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near)) :
        {G.found(_, F.wayk(F.N2{}), k, u => G.seek(F.ways(r), 1n+k, turn, late, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}))) ==
         sought(F.mseek(r, 1n+k, turn, late, ok)) : Maybe<&2, G.Found>}
      seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)
    case Con{F.N3{}, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N3{})), wanted(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok),
        due_N3(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)) :
        {G.found(_, F.wayk(F.N3{}), k, u => G.seek(F.ways(r), 1n+k, turn, late, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}))) ==
         sought(F.mpick(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, F.mseek(r, 1n+k, turn, late, ok))) : Maybe<&2, G.Found>}
      found_w(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, u => G.seek(F.ways(r), 1n+k, turn, late, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})),
        F.mseek(r, 1n+k, turn, late, ok), seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3))
    case Con{F.N4{}, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}), F.wayk(F.N4{})), None{},
        due_N4(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near)) :
        {G.found(_, F.wayk(F.N4{}), k, u => G.seek(F.ways(r), 1n+k, turn, late, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{}))) ==
         sought(F.mseek(r, 1n+k, turn, late, ok)) : Maybe<&2, G.Found>}
      seek_eq(r, 1n+k, turn, late, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)

def or_eq(x: Maybe<&2, Nat>, +ks: +List<F.Which>, +turn: Nat, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {G.accepts(3n, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{G.Belt{load(1n, b3), lo3, n3}}, Game.East{}, B.plain(0n), 1n) == ok : Bool}) ->
    {G.or_early(sought(x), F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})) ==
     sought(F.mor(x, F.mseek(ks, 0n, turn, False{}, ok))) : Maybe<&2, G.Found>}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      seek_eq(ks, 0n, turn, False{}, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)

def scan_eq(+ks: +List<F.Which>, +turn: Nat, +ok: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {G.accepts(3n, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), Some{3n}, Some{belt(Some{7n})}, Some{G.Belt{load(1n, b3), lo3, n3}}, Game.East{}, B.plain(0n), 1n) == ok : Bool}) ->
    {G.scan(F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})) == sought(F.mscan(ks, turn, ok)) : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(F.ways(ks), 0n, turn, True{}, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})),
    sought(F.mseek(ks, 0n, turn, True{}, ok)), seek_eq(ks, 0n, turn, True{}, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)) :
    {G.or_early(_, F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})) == sought(F.mscan(ks, turn, ok)) : Maybe<&2, G.Found>}
  or_eq(F.mseek(ks, 0n, turn, True{}, ok), ks, turn, ok, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, e3)

def sentz(x: Maybe<&2, Nat>, w: G.Work) -> Maybe<&2, G.Sent>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{G.Sent{1n+k, 1n, w}}

def emit_ok_P0(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == True{} : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.emit(sought(x), parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(x, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P0{}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) :
        {Some{G.Sent{1n+k, 1n, G.stored(G.belt_in(_ && True{}, load(1n, F.P0{}), 1n, 0, lo3), Nat.is_eq(n3, 60n), Some{3n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6}, done, todo, sold, lost))}} ==
         Some{G.Sent{1n+k, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P0{}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>}
      {==}

def emit_ok_P1(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == True{} : Bool}, +p: U32, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.emit(sought(x), parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(x, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P1{p}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) :
        {Some{G.Sent{1n+k, 1n, G.stored(G.belt_in(_ && True{}, load(1n, F.P1{p}), 1n, 0, lo3), Nat.is_eq(n3, 60n), Some{3n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost))}} ==
         Some{G.Sent{1n+k, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P1{p}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>}
      {==}

def emit_ok_P2(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == True{} : Bool}, +p: U32, +q: U32, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.emit(sought(x), parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(x, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P2{p, q}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo3), True{}, e) :
        {Some{G.Sent{1n+k, 1n, G.stored(G.belt_in(_ && True{}, load(1n, F.P2{p, q}), 1n, 0, lo3), Nat.is_eq(n3, 60n), Some{3n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost))}} ==
         Some{G.Sent{1n+k, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P2{p, q}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>}
      {==}

# The kiln offers a metaglass: the outlet belt takes it or nobody does.
def unload_eq(open: Bool, +b3: F.Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo3) == open : Bool}, +ks: +List<F.Which>, +turn: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(g, fu, near), t, 0n, F.ways(ks), turn, G.only(1n, None{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, F.can3(open, b3)), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match open:
    case False{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})), sought(F.mscan(ks, turn, False{})),
        scan_eq(ks, turn, False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, acc3(False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, e, g, fu, near))) :
        {G.emit(_, parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, False{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, F.mscan(ks, turn, False{}), None{}, F.mscan_no(ks, turn)) :
        {G.emit(sought(_), parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, False{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, F.mscan(ks, turn, False{}), None{}, F.mscan_no(ks, turn)) :
        {None{} == sentz(_, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case True{}:
      match b3:
        case F.P0{}:
          %Equal.sym(Maybe<&2, G.Found>, G.scan(F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})), sought(F.mscan(ks, turn, True{})),
            scan_eq(ks, turn, True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6, e, g, fu, near))) :
            {G.emit(_, parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, True{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P0{}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
          emit_ok_P0(F.mscan(ks, turn, True{}), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, g, fu, near, t, done, todo, sold, lost)
        case F.P1{+p}:
          %Equal.sym(Maybe<&2, G.Found>, G.scan(F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})), sought(F.mscan(ks, turn, True{})),
            scan_eq(ks, turn, True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6, e, g, fu, near))) :
            {G.emit(_, parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, True{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P1{p}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
          emit_ok_P1(F.mscan(ks, turn, True{}), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, p, g, fu, near, t, done, todo, sold, lost)
        case F.P2{+p, +q}:
          %Equal.sym(Maybe<&2, G.Found>, G.scan(F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})), sought(F.mscan(ks, turn, True{})),
            scan_eq(ks, turn, True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6, e, g, fu, near))) :
            {G.emit(_, parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P2{p, q}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, True{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P2{p, q}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
          emit_ok_P2(F.mscan(ks, turn, True{}), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, p, q, g, fu, near, t, done, todo, sold, lost)
        case F.P3{+p, +q, +r}:
          %Equal.sym(Maybe<&2, G.Found>, G.scan(F.ways(ks), turn, parts(g, fu, near), cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6}), B.plain(0n), G.only(1n, None{})), sought(F.mscan(ks, turn, False{})),
            scan_eq(ks, turn, False{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6, g, fu, near, acc3(True{}, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6, e, g, fu, near))) :
            {G.emit(_, parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, False{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P3{p, q, r}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
          %Equal.sym(Maybe<&2, Nat>, F.mscan(ks, turn, False{}), None{}, F.mscan_no(ks, turn)) :
            {G.emit(sought(_), parts(g, fu, near), t, B.plain(0n), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6}, done, todo, sold, lost)) == sentz(F.mscan(ks, turn, False{}), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P3{p, q, r}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
          %Equal.sym(Maybe<&2, Nat>, F.mscan(ks, turn, False{}), None{}, F.mscan_no(ks, turn)) :
            {None{} == sentz(_, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, F.pushed(F.P3{p, q, r}), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
          {==}

def mheat(unfinished: Bool, c: Nat, s2: Nat, m: Nat, +p: U32, fu: U32, +tn: Nat, +ks: +List<F.Which>, open: Bool, +b3: F.Pos,
  +n3: Nat, todo: +List<Nat>) -> F.Ov:
  match unfinished:
    case True{}:
      F.Ov{1n+c, 1n+s2, m, M.within(p), tn, b3, n3, todo}
    case False{}:
      F.mcrafted(F.mscan(ks, tn, F.can3(open, b3)), c, s2, m, M.within((p - fu : U32)), tn, b3, n3, todo)

def mcook(ready: Bool, a: Nat, s: Nat, m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, +ks: +List<F.Which>, open: Bool, +b3: F.Pos,
  +n3: Nat, todo: +List<Nat>) -> F.Ov:
  match ready a s:
    case True{} 1n+c 1n+s2:
      mheat(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), fu, tn, ks, open, b3, n3, todo)
    case _ c s2:
      F.Ov{c, s2, m, pr, tn, b3, n3, todo}

# The kiln after its update, before it is put back: the work still holds its old cell.
def moved0(o: F.Ov, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case F.Ov{a, s, m, pr, tn, b3, n3, todo}:
      G.Moved{G.Craft{Rs.kiln(), [a, m, s], pr, tn}, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def settled0(o: F.Ov, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.settle(0n, moved0(o, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)) == wk(F.put0(o, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)) : G.Work}:
  match o:
    case F.Ov{a, s, m, pr, tn, b3, n3, todo}:
      {==}

def crafted_eq(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: F.Pos, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.crafted(sentz(x, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)), Rs.kiln(), [a, m, s], pr, tn, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(F.mcrafted(x, a, s, m, pr, tn, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      {==}

def sub_zero(m: Nat) -> {Nat.sub(m, 0n) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def dumped_eq(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: F.Pos, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dumped(sentz(x, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)), Rs.kiln(), [a, 1n+m, s], pr, tn, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(F.mcrafted(x, a, s, m, pr, tn, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}:
  match x:
    case Some{k}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) :
        {G.Moved{G.Craft{Rs.kiln(), [a, _, s], pr, 1n+k}, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)} == moved0(F.mcrafted(Some{k}, a, s, m, pr, tn, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}
      {==}
    case None{}:
      {==}

# A craft takes one lead and one sand.
def paid_eq(+a: Nat, +m: Nat, +s: Nat) -> {G.paid([1n+a, m, 1n+s], [1n, 0n, 1n]) == [a, m, s] : +List<Nat>}:
  %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : {[_, Nat.sub(m, 0n), Nat.sub(s, 0n)] == [a, m, s] : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : {[a, _, Nat.sub(s, 0n)] == [a, m, s] : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(s, 0n), s, sub_zero(s)) : {[a, m, _] == [a, m, s] : +List<Nat>}
  {==}

def heat_eq(unfinished: Bool, +c: Nat, +s2: Nat, +m: Nat, +p: U32, +tn: Nat, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: F.Pos, +n3: Nat, +open: Bool, +e: {U32.is_le(M.gap(), lo3) == open : Bool},
  +ks: +List<F.Which>, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.heat(unfinished, Rs.kiln(), [1n+c, m, 1n+s2], p, fu, tn, parts(g, fu, near), t, 0n, F.ways(ks), work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(mheat(unfinished, c, s2, m, p, fu, tn, ks, open, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s2], [1n, 0n, 1n]), [c, m, s2], paid_eq(c, m, s2)) :
        {G.crafted(G.unload(parts(g, fu, near), t, 0n, F.ways(ks), tn, G.only(1n, None{}), work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), Rs.kiln(), _, M.within((p - fu : U32)), tn, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         moved0(mheat(False{}, c, s2, m, p, fu, tn, ks, open, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(g, fu, near), t, 0n, F.ways(ks), tn, G.only(1n, None{}), work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), sentz(F.mscan(ks, tn, F.can3(open, b3)), work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)),
        unload_eq(open, b3, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, ks, tn, g, fu, near, t, done, todo, sold, lost)) :
        {G.crafted(_, Rs.kiln(), [c, m, s2], M.within((p - fu : U32)), tn, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         moved0(mheat(False{}, c, s2, m, p, fu, tn, ks, open, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}
      crafted_eq(F.mscan(ks, tn, F.can3(open, b3)), c, s2, m, M.within((p - fu : U32)), tn, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, done, todo, sold, lost)

def affords_no(+c: Nat, +m: Nat) -> {G.affords([1n+c, m, 0n], [1n, 0n, 1n]) == False{} : Bool}:
  %Equal.sym(Bool, Nat.is_le(0n, c), True{}, A.zero_le(c)) : {_ && (Nat.is_le(0n, m) && False{}) == False{} : Bool}
  F.and_false(Nat.is_le(0n, m))

def affords_yes(+c: Nat, +m: Nat, +s: Nat) -> {G.affords([1n+c, m, 1n+s], [1n, 0n, 1n]) == True{} : Bool}:
  %Equal.sym(Bool, Nat.is_le(0n, c), True{}, A.zero_le(c)) : {_ && (Nat.is_le(0n, m) && (Nat.is_le(0n, s) && True{})) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, m), True{}, A.zero_le(m)) : {_ && (Nat.is_le(0n, s) && True{}) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, s), True{}, A.zero_le(s)) : {_ && True{} == True{} : Bool}
  {==}

def cook_eq(ready: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +b3: F.Pos, +n3: Nat, +open: Bool, +e: {U32.is_le(M.gap(), lo3) == open : Bool},
  +ks: +List<F.Which>, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.cook(ready && G.affords([a, m, s], [1n, 0n, 1n]), Rs.kiln(), [a, m, s], pr, tn, g, fu, parts(g, fu, near), t, 0n, F.ways(ks), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     moved0(mcook(ready, a, s, m, pr, tn, g, fu, ks, open, b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}:
  match ready:
    case False{}:
      {==}
    case True{}:
      match a:
        case 0n:
          {==}
        case 1n+(+c):
          match s:
            case 0n:
              %Equal.sym(Bool, G.affords([1n+c, m, 0n], [1n, 0n, 1n]), False{}, affords_no(c, m)) :
                {G.cook(_, Rs.kiln(), [1n+c, m, 0n], pr, tn, g, fu, parts(g, fu, near), t, 0n, F.ways(ks), work(F.Z{1n+c, 0n, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
                 moved0(mcook(True{}, 1n+c, 0n, m, pr, tn, g, fu, ks, open, b3, n3, todo), 1n+c, 0n, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}
              {==}
            case 1n+(+s2):
              %Equal.sym(Bool, G.affords([1n+c, m, 1n+s2], [1n, 0n, 1n]), True{}, affords_yes(c, m, s2)) :
                {G.cook(_, Rs.kiln(), [1n+c, m, 1n+s2], pr, tn, g, fu, parts(g, fu, near), t, 0n, F.ways(ks), work(F.Z{1n+c, 1n+s2, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
                 moved0(mcook(True{}, 1n+c, 1n+s2, m, pr, tn, g, fu, ks, open, b3, n3, todo), 1n+c, 1n+s2, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}
              heat_eq(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), tn, 1n+c, 1n+s2, m, pr, tn,
                b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, open, e, ks, g, fu, near, t, done, todo, sold, lost)

def dump_eq(fire: Bool, o: F.Ov, +a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat, +open: Bool, +e: {U32.is_le(M.gap(), lo3) == open : Bool}, +ks: +List<F.Which>, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dump(fire, parts(g, fu, near), t, 0n, F.ways(ks), moved0(o, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)) ==
     moved0(F.mdump(fire, o, ks, open), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      match o:
        case F.Ov{+a, +s, 0n, +pr, +tn, +b3, +n3, +todo}:
          {==}
        case F.Ov{+a, +s, 1n+made, +pr, +tn, +b3, +n3, +todo}:
          %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(g, fu, near), t, 0n, F.ways(ks), tn, G.only(1n, None{}), work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), sentz(F.mscan(ks, tn, F.can3(open, b3)), work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6}, done, M.wake(Nat.is_eq(n3, 60n), 3n, todo), sold, lost)),
            unload_eq(open, b3, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, e, ks, tn, g, fu, near, t, done, todo, sold, lost)) :
            {G.dumped(_, Rs.kiln(), [a, 1n+made, s], pr, tn, work(F.Z{a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
             moved0(F.mcrafted(F.mscan(ks, tn, F.can3(open, b3)), a, s, made, pr, tn, b3, n3, todo), a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost) : G.Moved}
          dumped_eq(F.mscan(ks, tn, F.can3(open, b3)), a, s, made, pr, tn, a0, s0, m0, pr0, tn0, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, done, todo, sold, lost)

# The kiln's update, in short.
def vis0(z: F.Z, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> F.St:
  match z:
    case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
      F.put0(F.mdump(B.fire_of(t), mcook(F.ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), ks, U32.is_le(M.gap(), lo3)),
        b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)

def visit0(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Craft{Rs.kiln(), [a, m, s], pr, tn}}, Some{G.Oven{True{}, True{}, g, fu, F.ways(ks)}}, parts(g, fu, F.ways(ks)), t, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     wk(vis0(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)) : G.Work}:
  %Equal.sym(G.Moved, G.cook(F.ready(t, m) && G.affords([a, m, s], [1n, 0n, 1n]), Rs.kiln(), [a, m, s], pr, tn, g, fu, parts(g, fu, F.ways(ks)), t, 0n, F.ways(ks), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
    moved0(mcook(F.ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost),
    cook_eq(F.ready(t, m), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, b3, n3, U32.is_le(M.gap(), lo3), {==}, ks, g, fu, F.ways(ks), t, done, todo, sold, lost)) :
    {G.settle(0n, G.dump(B.fire_of(t), parts(g, fu, F.ways(ks)), t, 0n, F.ways(ks), _)) == wk(vis0(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(g, fu, F.ways(ks)), t, 0n, F.ways(ks),
      moved0(mcook(F.ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)),
    moved0(F.mdump(B.fire_of(t), mcook(F.ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), ks, U32.is_le(M.gap(), lo3)), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost),
    dump_eq(B.fire_of(t), mcook(F.ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, U32.is_le(M.gap(), lo3), {==},
      ks, g, fu, F.ways(ks), t, done, sold, lost)) :
    {G.settle(0n, _) == wk(vis0(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)) : G.Work}
  settled0(F.mdump(B.fire_of(t), mcook(F.ready(t, m), a, s, m, pr, tn, g, fu, ks, U32.is_le(M.gap(), lo3), b3, n3, todo), ks, U32.is_le(M.gap(), lo3)), a, s, m, pr, tn,
    b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, lost)

# The feed hands an item to belt 1 when the belt's entrance is open and it holds fewer than three.
def feed_in1.at(open: Bool, +b1: F.Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo1) == open : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(F.can3(open, b1), work(F.Z{a, s, m, pr, tn, F.pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)) : Maybe<&2, G.Work>}:
  match open:
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo1), False{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, b1), 0n, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      match b1:
        case F.P0{}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, F.P0{}), 0n, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, F.P0{}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(F.Z{a, s, m, pr, tn, F.pushed(F.P0{}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, G.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) :
            {Some{G.stored(G.belt_in(_ && True{}, load(0n, F.P0{}), 0n, 0, lo1), Nat.is_eq(n1, 60n), Some{1n}, work(F.Z{a, s, m, pr, tn, F.P0{}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(F.Z{a, s, m, pr, tn, F.pushed(F.P0{}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, G.Work>}
          {==}
        case F.P1{+p}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, F.P1{p}), 0n, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, F.P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(F.Z{a, s, m, pr, tn, F.pushed(F.P1{p}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, G.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) :
            {Some{G.stored(G.belt_in(_ && True{}, load(0n, F.P1{p}), 0n, 0, lo1), Nat.is_eq(n1, 60n), Some{1n}, work(F.Z{a, s, m, pr, tn, F.P1{p}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(F.Z{a, s, m, pr, tn, F.pushed(F.P1{p}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, G.Work>}
          {==}
        case F.P2{+p, +q}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, F.P2{p, q}), 0n, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, F.P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(F.Z{a, s, m, pr, tn, F.pushed(F.P2{p, q}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, G.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) :
            {Some{G.stored(G.belt_in(_ && True{}, load(0n, F.P2{p, q}), 0n, 0, lo1), Nat.is_eq(n1, 60n), Some{1n}, work(F.Z{a, s, m, pr, tn, F.P2{p, q}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(F.Z{a, s, m, pr, tn, F.pushed(F.P2{p, q}), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)} : Maybe<&2, G.Work>}
          {==}
        case F.P3{+p, +q, +r}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo1), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, F.P3{p, q, r}), 0n, 0, lo1)), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, F.P3{p, q, r}, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, G.Work>}
          {==}

def feed_in1(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(F.can3(U32.is_le(M.gap(), lo1), b1), work(F.Z{a, s, m, pr, tn, F.pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)) : Maybe<&2, G.Work>}:
  feed_in1.at(U32.is_le(M.gap(), lo1), b1, a, s, m, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, done, todo, sold, lost)

# The feed hands an item to belt 2 when the belt's entrance is open and it holds fewer than three.
def feed_in2.at(open: Bool, +b2: F.Pos, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +e: {U32.is_le(M.gap(), lo2) == open : Bool}, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(F.can3(open, b2), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)) : Maybe<&2, G.Work>}:
  match open:
    case False{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo2), False{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, b2), 2n, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      match b2:
        case F.P0{}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, F.P0{}), 2n, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P0{}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(F.P0{}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, G.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) :
            {Some{G.stored(G.belt_in(_ && True{}, load(2n, F.P0{}), 2n, 0, lo2), Nat.is_eq(n2, 60n), Some{2n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P0{}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(F.P0{}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, G.Work>}
          {==}
        case F.P1{+p}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, F.P1{p}), 2n, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P1{p}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(F.P1{p}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, G.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) :
            {Some{G.stored(G.belt_in(_ && True{}, load(2n, F.P1{p}), 2n, 0, lo2), Nat.is_eq(n2, 60n), Some{2n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P1{p}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(F.P1{p}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, G.Work>}
          {==}
        case F.P2{+p, +q}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, F.P2{p, q}), 2n, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == Some{work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(F.P2{p, q}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, G.Work>}
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) :
            {Some{G.stored(G.belt_in(_ && True{}, load(2n, F.P2{p, q}), 2n, 0, lo2), Nat.is_eq(n2, 60n), Some{2n}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P2{p, q}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost))} == Some{work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(F.P2{p, q}), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)} : Maybe<&2, G.Work>}
          {==}
        case F.P3{+p, +q, +r}:
          %Equal.sym(Bool, U32.is_le(M.gap(), lo2), True{}, e) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, F.P3{p, q, r}), 2n, 0, lo2)), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.P3{p, q, r}, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == None{} : Maybe<&2, G.Work>}
          {==}

def feed_in2(+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) == gave(F.can3(U32.is_le(M.gap(), lo2), b2), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)) : Maybe<&2, G.Work>}:
  feed_in2.at(U32.is_le(M.gap(), lo2), b2, a, s, m, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, {==}, g, fu, near, t, done, todo, sold, lost)

def fill_of1(f: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Fill:
  match f:
    case F.Fd{level, count, b, n, todo}:
      G.Fill{level, count, work(F.Z{a, s, m, pr, tn, b, lo1, n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def fed_gave1(c: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(gave(c, work(F.Z{a, s, m, pr, tn, F.pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)), level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of1(F.mfed(c, 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def fed1(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(G.ripe_give(ripe, parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of1(F.mfed(ripe && F.can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(F.can3(U32.is_le(M.gap(), lo1), b1), work(F.Z{a, s, m, pr, tn, F.pushed(b1), lo1, 0n, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n1, 60n), 1n, todo), sold, lost)), feed_in1(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
        {G.fed(_, level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         fill_of1(F.mfed(F.can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}
      fed_gave1(F.can3(U32.is_le(M.gap(), lo1), b1), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def fillgo1(n: Nat, f: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill.go(n, parts(g, fu, near), t, Some{1n}, Game.East{}, 5n, unit, 0n, fill_of1(f, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)) ==
     fill_of1(F.mfill.go(n, 1n, U32.is_le(M.gap(), lo1), unit, f), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match f:
        case F.Fd{+level, +count, +b1, +n1, +todo}:
          %Equal.sym(G.Fill, G.fed(G.ripe_give(Nat.is_le(unit, level), parts(g, fu, near), t, Some{1n}, Game.East{}, B.supply(5n), 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            fill_of1(F.mfed(Nat.is_le(unit, level) && F.can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost),
            fed1(Nat.is_le(unit, level), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
            {G.fill.go(p, parts(g, fu, near), t, Some{1n}, Game.East{}, 5n, unit, 0n, _) == fill_of1(F.mfill.go(p, 1n, U32.is_le(M.gap(), lo1), unit, F.mfed(Nat.is_le(unit, level) && F.can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo)), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}
          fillgo1(p, F.mfed(Nat.is_le(unit, level) && F.can3(U32.is_le(M.gap(), lo1), b1), 1n, level, unit, count, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)

def capped1(f: F.Fd, +unit: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.capped(unit, fill_of1(f, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)) == fill_of1(F.mcap(unit, f), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match f:
    case F.Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill1(+rate: R.Rate, +level: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill(G.Feed{Some{1n}, Game.East{}, 5n, 0n, rate}, parts(g, fu, near), t, level, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(rate), R.den(rate), level, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(G.Fill, G.fill.go(6n, parts(g, fu, near), t, Some{1n}, Game.East{}, 5n, unit, 0n, fill_of1(F.Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)),
    fill_of1(F.mfill.go(6n, 1n, U32.is_le(M.gap(), lo1), unit, F.Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost),
    fillgo1(6n, F.Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)) :
    {G.capped(unit, _) == fill_of1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(rate), unit, level, b1, n1, todo), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}
  capped1(F.mfill.go(6n, 1n, U32.is_le(M.gap(), lo1), unit, F.Fd{Nat.add(R.num(rate), level), 0n, b1, n1, todo}), unit, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, sold, lost)

def fill_of2(f: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Fill:
  match f:
    case F.Fd{level, count, b, n, todo}:
      G.Fill{level, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b, lo2, n, b3, lo3, n3, n5, n6}, done, todo, sold, lost)}

def fed_gave2(c: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(gave(c, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)), level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of2(F.mfed(c, 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def fed2(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(G.ripe_give(ripe, parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of2(F.mfed(ripe && F.can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), gave(F.can3(U32.is_le(M.gap(), lo2), b2), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, F.pushed(b2), lo2, 0n, b3, lo3, n3, n5, n6}, done, M.wake(Nat.is_eq(n2, 60n), 2n, todo), sold, lost)), feed_in2(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
        {G.fed(_, level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
         fill_of2(F.mfed(F.can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}
      fed_gave2(F.can3(U32.is_le(M.gap(), lo2), b2), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, todo, sold, lost)

def fillgo2(n: Nat, f: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill.go(n, parts(g, fu, near), t, Some{2n}, Game.East{}, 6n, unit, 2n, fill_of2(f, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)) ==
     fill_of2(F.mfill.go(n, 2n, U32.is_le(M.gap(), lo2), unit, f), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match f:
        case F.Fd{+level, +count, +b2, +n2, +todo}:
          %Equal.sym(G.Fill, G.fed(G.ripe_give(Nat.is_le(unit, level), parts(g, fu, near), t, Some{2n}, Game.East{}, B.supply(6n), 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)), level, unit, count, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)),
            fill_of2(F.mfed(Nat.is_le(unit, level) && F.can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost),
            fed2(Nat.is_le(unit, level), level, unit, count, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, near, t, done, todo, sold, lost)) :
            {G.fill.go(p, parts(g, fu, near), t, Some{2n}, Game.East{}, 6n, unit, 2n, _) == fill_of2(F.mfill.go(p, 2n, U32.is_le(M.gap(), lo2), unit, F.mfed(Nat.is_le(unit, level) && F.can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo)), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}
          fillgo2(p, F.mfed(Nat.is_le(unit, level) && F.can3(U32.is_le(M.gap(), lo2), b2), 2n, level, unit, count, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)

def capped2(f: F.Fd, +unit: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.capped(unit, fill_of2(f, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)) == fill_of2(F.mcap(unit, f), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  match f:
    case F.Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill2(+rate: R.Rate, +level: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill(G.Feed{Some{2n}, Game.East{}, 6n, 2n, rate}, parts(g, fu, near), t, level, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)) ==
     fill_of2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(rate), R.den(rate), level, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(G.Fill, G.fill.go(6n, parts(g, fu, near), t, Some{2n}, Game.East{}, 6n, unit, 2n, fill_of2(F.Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)),
    fill_of2(F.mfill.go(6n, 2n, U32.is_le(M.gap(), lo2), unit, F.Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost),
    fillgo2(6n, F.Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, g, fu, near, t, unit, done, sold, lost)) :
    {G.capped(unit, _) == fill_of2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(rate), unit, level, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost) : G.Fill}
  capped2(F.mfill.go(6n, 2n, U32.is_le(M.gap(), lo2), unit, F.Fd{Nat.add(R.num(rate), level), 0n, b2, n2, todo}), unit, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, done, sold, lost)

# ---- The update loop, in short ----

def mvis(i: Nat, z: F.Z, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> F.St:
  match i:
    case 0n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          vis0(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, todo, sold, lost)
    case 1n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.vis1(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 2n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.vis2(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 3n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.vis3(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 4n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, todo, sold, lost}
    case 5n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.vis5(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 6n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.vis6(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, todo, sold, lost)
    case 7n:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, todo, sold, lost}
    case 8n+(+j):
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, todo, sold, True{}}

def mrun(fuel: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, st: F.St) -> F.St:
  match fuel:
    case 0n:
      match st:
        case F.St{z, done, Nil{}, sold, lost}:
          F.St{z, done, Nil{}, sold, lost}
        case F.St{z, done, todo, sold, lost}:
          F.St{z, done, todo, sold, True{}}
    case 1n+f:
      match st:
        case F.St{z, done, Nil{}, sold, lost}:
          F.St{z, done, Nil{}, sold, lost}
        case F.St{z, done, Con{i, rest}, sold, lost}:
          mrun(f, ks, g, fu, t, mvis(i, z, ks, g, fu, t, done, rest, sold, lost))

# The model's update loop on the 4x2 is the short loop, for every order and fuel.
def run_eq(fuel: Nat, st: F.St, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick) ->
    {G.run(fuel, parts(g, fu, F.ways(ks)), t, wk(st)) == wk(mrun(fuel, ks, g, fu, t, st)) : G.Work}:
  match fuel:
    case 0n:
      match st:
        case F.St{z, done, todo, sold, lost}:
          match todo:
            case Nil{}:
              {==}
            case Con{i, rest}:
              {==}
    case 1n+(+f):
      match st:
        case F.St{z, +done, todo, +sold, +lost}:
          match z:
            case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
              match todo:
                case Nil{}:
                  {==}
                case Con{i, +rest}:
                  match i:
                    case 0n:
                      %Equal.sym(G.Work, G.visit(Some{G.Craft{Rs.kiln(), [a, m, s], pr, tn}}, Some{G.Oven{True{}, True{}, g, fu, F.ways(ks)}}, parts(g, fu, F.ways(ks)), t, 0n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(vis0(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, rest, sold, lost)), visit0(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, vis0(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, rest, sold, lost))) : G.Work}
                      run_eq(f, vis0(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, g, fu, t, done, rest, sold, lost), ks, g, fu, t)
                    case 1n:
                      %Equal.sym(G.Work, G.visit(Some{G.Belt{load(0n, b1), lo1, n1}}, Some{belt(Some{0n})}, parts(g, fu, F.ways(ks)), t, 1n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.vis1(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit1(b1, a, s, m, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.vis1(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : G.Work}
                      run_eq(f, F.vis1(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 2n:
                      %Equal.sym(G.Work, G.visit(Some{G.Belt{load(2n, b2), lo2, n2}}, Some{belt(Some{0n})}, parts(g, fu, F.ways(ks)), t, 2n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.vis2(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit2(b2, a, s, m, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.vis2(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : G.Work}
                      run_eq(f, F.vis2(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 3n:
                      %Equal.sym(G.Work, G.visit(Some{G.Belt{load(1n, b3), lo3, n3}}, Some{belt(Some{7n})}, parts(g, fu, F.ways(ks)), t, 3n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.vis3(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit3(b3, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.vis3(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : G.Work}
                      run_eq(f, F.vis3(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 4n:
                      %Equal.sym(G.Work, G.visit(Some{G.Still{}}, Some{G.Fixed{}}, parts(g, fu, F.ways(ks)), t, 4n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, rest, sold, lost}), visit4(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, rest, sold, lost})) : G.Work}
                      run_eq(f, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, rest, sold, lost}, ks, g, fu, t)
                    case 5n:
                      %Equal.sym(G.Work, G.visit(Some{G.Belt{G.Empty{}, M.one(), n5}}, Some{belt(Some{1n})}, parts(g, fu, F.ways(ks)), t, 5n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.vis5(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit5(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.vis5(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : G.Work}
                      run_eq(f, F.vis5(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 6n:
                      %Equal.sym(G.Work, G.visit(Some{G.Belt{G.Empty{}, M.one(), n6}}, Some{belt(Some{2n})}, parts(g, fu, F.ways(ks)), t, 6n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.vis6(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), visit6(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.vis6(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost))) : G.Work}
                      run_eq(f, F.vis6(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost), ks, g, fu, t)
                    case 7n:
                      %Equal.sym(G.Work, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(g, fu, F.ways(ks)), t, 7n, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, rest, sold, lost}), visit7(a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, rest, sold, lost})) : G.Work}
                      run_eq(f, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, rest, sold, lost}, ks, g, fu, t)
                    case 8n+(+j):
                      %Equal.sym(G.Work, G.visit(None{}, None{}, parts(g, fu, F.ways(ks)), t, (8n+j), work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rest, sold, lost)), wk(F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, rest, sold, True{}}), visit8(j, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, done, rest, sold, lost)) :
                        {G.run(f, parts(g, fu, F.ways(ks)), t, _) == wk(mrun(f, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, rest, sold, True{}})) : G.Work}
                      run_eq(f, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, (8n+j) <> done, rest, sold, True{}}, ks, g, fu, t)

def state(u: F.U) -> G.State:
  match u:
    case F.U{z, order, l1, l2, clock, warm, fault}:
      G.State{cells(z), order, [l1, l2], clock, warm, fault}

# A tick's result: the new state, metaglass sold, lead and sand taken in.
type Tk is Data:
  Tk{u: F.U, sold: Nat}

def after_of(k: Tk) -> G.After:
  match k:
    case Tk{+u, sold}:
      G.After{state(u), M.deliver(F.fault_of(u), sold)}

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{1n}, Game.East{}, 5n, 0n, r1}, G.Feed{Some{2n}, Game.East{}, 6n, 2n, r2}]

def mt3(st: F.St, lv1: Nat, lv2: Nat, now: Nat, fault: Bool) -> Tk:
  match st:
    case F.St{z, done, todo, sold, lost}:
      Tk{F.U{z, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold}

def mt2(f2: F.Fd, lv1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f2:
    case F.Fd{level, count, b2, n2, todo}:
      mt3(mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, now, fault)

def mt1(f1: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +r2: R.Rate, l2: Nat, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f1:
    case F.Fd{level, count, b1, n1, todo}:
      mt2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), level, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault)

def mtick(+ks: +List<F.Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, u: F.U) -> Tk:
  match u:
    case F.U{z, order, l1, l2, +clock, warm, fault}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          mt1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r2, l2, B.tick_of(B.later(clock), warm), B.later(clock), fault)

def tick3(st: F.St, +lv1: Nat, +lv2: Nat, +r1: R.Rate, +r2: R.Rate, +now: Nat, +fault: Bool) ->
    {G.close(G.Pour{[lv1, lv2], wk(st)}, now, fault) == after_of(mt3(st, lv1, lv2, now, fault)) : G.After}:
  match st:
    case F.St{z, +done, +todo, +sold, +lost}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          %Equal.sym(Bool, lost || False{}, lost, F.or_false(lost)) :
            {G.finish(fault || _, cells(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold) ==
             after_of(Tk{F.U{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold}) : G.After}
          {==}

def tick2(f2: F.Fd, +lv1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +t: B.Tick, +now: Nat,
  +fault: Bool, +wold: G.Work) ->
    {G.close(G.ran(parts(g, fu, F.ways(ks)), t, G.absorb(fill_of2(f2, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}), G.Pour{[lv1], wold})), now, fault) ==
     after_of(mt2(f2, lv1, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault)) : G.After}:
  match f2:
    case F.Fd{+level, +count, +b2, +n2, +todo}:
      %Equal.sym(G.Work, G.run(32n, parts(g, fu, F.ways(ks)), t, wk(F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}})), wk(mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}})), run_eq(32n, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}, ks, g, fu, t)) :
        {G.close(G.Pour{[lv1, level], _}, now, fault) == after_of(mt3(mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, now, fault)) : G.After}
      tick3(mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, r1, r2, now, fault)

def tick1(f1: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +l2: Nat, +t: B.Tick, +now: Nat,
  +fault: Bool, +wold: G.Work) ->
    {G.close(G.ran(parts(g, fu, F.ways(ks)), t, G.pour([G.Feed{Some{2n}, Game.East{}, 6n, 2n, r2}], parts(g, fu, F.ways(ks)), t, [l2],
       G.absorb(fill_of1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}), G.Pour{Nil{}, wold}))), now, fault) ==
     after_of(mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r2, l2, t, now, fault)) : G.After}:
  match f1:
    case F.Fd{+level, +count, +b1, +n1, +todo}:
      %Equal.sym(G.Fill, G.fill(G.Feed{Some{2n}, Game.East{}, 6n, 2n, r2}, parts(g, fu, F.ways(ks)), t, l2, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{})), fill_of2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}),
        fill2(r2, l2, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, Nil{}, todo, 0n, False{})) :
        {G.close(G.ran(parts(g, fu, F.ways(ks)), t, G.absorb(_, G.Pour{[level], work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{})})), now, fault) ==
         after_of(mt2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), level, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault)) : G.After}
      tick2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, todo), level, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, r1, r2, t, now, fault, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}))

# One tick of the model on the 4x2 is one tick of the short machine: for every
# neighbour order ks, craft clock (g, fu), supply (r1, r2) and state.
def tick_eq(u: F.U, +ks: +List<F.Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate) ->
    {G.tick(G.Plant{parts(g, fu, F.ways(ks)), feeds2(r1, r2), 0n}, state(u)) == after_of(mtick(ks, g, fu, r1, r2, u)) : G.After}:
  match u:
    case F.U{z, +order, +l1, +l2, +clock, +warm, +fault}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          +now = {B.later(clock) : Nat}
          +t = {B.tick_of(now, warm) : B.Tick}
          %Equal.sym(G.Fill, G.fill(G.Feed{Some{1n}, Game.East{}, 5n, 0n, r1}, parts(g, fu, F.ways(ks)), t, l1, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, order, 0n, False{})), fill_of1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, Nil{}, 0n, False{}),
            fill1(r1, l1, a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, g, fu, F.ways(ks), t, Nil{}, order, 0n, False{})) :
            {G.close(G.ran(parts(g, fu, F.ways(ks)), t, G.pour([G.Feed{Some{2n}, Game.East{}, 6n, 2n, r2}], parts(g, fu, F.ways(ks)), t, [l2], G.absorb(_, G.Pour{Nil{}, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, order, 0n, False{})}))), now, fault) ==
             after_of(mt1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r2, l2, t, now, fault)) : G.After}
          tick1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, r1, r2, l2, t, now, fault, work(F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, order, 0n, False{}))

def u_of(k: Tk) -> F.U:
  match k:
    case Tk{u, sold}:
      u

def mstep(x: F.Run) -> F.Run:
  match x:
    case F.Run{F.Env{+ks, +g, +fu, +r1, +r2}, +u}:
      F.Run{F.Env{ks, g, fu, r1, r2}, u_of(mtick(ks, g, fu, r1, r2, u))}

# The model's state for a state of the short machine.
def emb(x: F.Run) -> G.Live:
  match x:
    case F.Run{F.Env{ks, g, fu, r1, r2}, u}:
      G.Live{G.Plant{parts(g, fu, F.ways(ks)), feeds2(r1, r2), 0n}, state(u)}

def after_tk(k: Tk, +m: G.Plant) -> {G.after(m, after_of(k)) == G.Live{m, state(u_of(k))} : G.Live}:
  match k:
    case Tk{u, sold}:
      {==}

# A step of the model is a step of the short machine.
def step_eq(+x: F.Run) -> {G.step(emb(x)) == emb(mstep(x)) : G.Live}:
  match x:
    case F.Run{F.Env{+ks, +g, +fu, +r1, +r2}, +u}:
      %Equal.sym(G.After, G.tick(G.Plant{parts(g, fu, F.ways(ks)), feeds2(r1, r2), 0n}, state(u)), after_of(mtick(ks, g, fu, r1, r2, u)), tick_eq(u, ks, g, fu, r1, r2)) :
        {G.after(G.Plant{parts(g, fu, F.ways(ks)), feeds2(r1, r2), 0n}, _) == G.Live{G.Plant{parts(g, fu, F.ways(ks)), feeds2(r1, r2), 0n}, state(u_of(mtick(ks, g, fu, r1, r2, u)))} : G.Live}
      after_tk(mtick(ks, g, fu, r1, r2, u), G.Plant{parts(g, fu, F.ways(ks)), feeds2(r1, r2), 0n})

def run0(+t: M.Timing, l: B.Luck, cn: Nat, cd: Nat, sn: Nat, sd: Nat) -> F.Run:
  F.Run{F.Env{F.order_of(l), K.gain_of(t), K.full_of(t), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})}, F.u0()}

def plant_eq(t: M.Timing, l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) ->
    {plant(t, F.near_of(l), feeds(cn, cd, sn, sd)) ==
     G.Plant{parts(K.gain_of(t), K.full_of(t), F.ways(F.order_of(l))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), 0n} : G.Plant}:
  match t:
    case M.Float{}:
      match l:
        case B.Luck{+o, u}:
          %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 0n), F.ways(F.all4())), F.ways(F.perm(B.row_at(o, 0n), F.all4())), F.perm_ways(B.row_at(o, 0n), F.all4())) :
            {plant(M.Float{}, _, feeds(cn, cd, sn, sd)) ==
             G.Plant{parts(17895698, M.one(), F.ways(F.perm(B.row_at(o, 0n), F.all4()))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), 0n} : G.Plant}
          {==}
    case M.Nominal{}:
      match l:
        case B.Luck{+o, u}:
          %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 0n), F.ways(F.all4())), F.ways(F.perm(B.row_at(o, 0n), F.all4())), F.perm_ways(B.row_at(o, 0n), F.all4())) :
            {plant(M.Nominal{}, _, feeds(cn, cd, sn, sd)) ==
             G.Plant{parts(1, 30, F.ways(F.perm(B.row_at(o, 0n), F.all4()))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), 0n} : G.Plant}
          {==}

def started(l: B.Luck, cn: Nat, cd: Nat, sn: Nat, sd: Nat) ->
    {G.start(Rs.metaglass(), G.site(p4x2(cn, cd, sn, sd)), l, Bool.not(G.placed(p4x2(cn, cd, sn, sd))) || G.dock_short(G.site(p4x2(cn, cd, sn, sd)), l)) == state(F.u0()) : G.State}:
  match l:
    case B.Luck{o, u}:
      {==}

# The model's start state for the 4x2, for every timing, luck and supply.
def init_eq(+t: M.Timing, +l: B.Luck, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) ->
    {G.init(G.Job{Rs.metaglass(), p4x2(cn, cd, sn, sd), t, l}) == emb(run0(t, l, cn, cd, sn, sd)) : G.Live}:
  %Equal.sym(G.Plant, G.compile(G.Job{Rs.metaglass(), p4x2(cn, cd, sn, sd), t, l}), plant(t, F.near_of(l), feeds(cn, cd, sn, sd)), compiled(t, l, cn, cd, sn, sd)) :
    {G.Live{_, G.start(Rs.metaglass(), G.site(p4x2(cn, cd, sn, sd)), l, Bool.not(G.placed(p4x2(cn, cd, sn, sd))) || G.dock_short(G.site(p4x2(cn, cd, sn, sd)), l))} == emb(run0(t, l, cn, cd, sn, sd)) : G.Live}
  %Equal.sym(G.Plant, plant(t, F.near_of(l), feeds(cn, cd, sn, sd)),
    G.Plant{parts(K.gain_of(t), K.full_of(t), F.ways(F.order_of(l))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), 0n},
    plant_eq(t, l, cn, cd, sn, sd)) :
    {G.Live{_, G.start(Rs.metaglass(), G.site(p4x2(cn, cd, sn, sd)), l, Bool.not(G.placed(p4x2(cn, cd, sn, sd))) || G.dock_short(G.site(p4x2(cn, cd, sn, sd)), l))} == emb(run0(t, l, cn, cd, sn, sd)) : G.Live}
  %Equal.sym(G.State, G.start(Rs.metaglass(), G.site(p4x2(cn, cd, sn, sd)), l, Bool.not(G.placed(p4x2(cn, cd, sn, sd))) || G.dock_short(G.site(p4x2(cn, cd, sn, sd)), l)), state(F.u0()), started(l, cn, cd, sn, sd)) :
    {G.Live{G.Plant{parts(K.gain_of(t), K.full_of(t), F.ways(F.order_of(l))), feeds2(R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), 0n}, _} ==
     emb(run0(t, l, cn, cd, sn, sd)) : G.Live}
  {==}
