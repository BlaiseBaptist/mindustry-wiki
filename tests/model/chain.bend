import Base
import ../../model/Blocks.bend as B
import ../../model/Chain.bend as C
import ../../model/Game.bend as Game
import ../../model/Handover.bend as H
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ./law.bend as K
import ./handover.bend as Hand

def digit(b: Bool) -> String:
  Nat.show(M.ones(b))

def row(ts: +List<B.Tile>, +i: Nat, +d: B.Design) -> String:
  match ts:
    case Nil{}:
      ""
    case Con{B.Tile{B.Smelter{}, x, y, r, s, to, links}, rest}:
      " " ++ (digit(C.brought(d, M.Coal{}, i, C.coal_list(d, i))) ++ (digit(C.brought(d, M.Sand{}, i, C.sand_list(d, i))) ++
        (digit(C.carried(d, i, C.way_out(d, i))) ++ row(rest, 1n+i, d))))
    case Con{t, rest}:
      row(rest, 1n+i, d)

# name, smelters that are makers, 1 if tidy, 1 if crossed, then per smelter: 1 for a coal list, a
# sand list, a list out
def show(+name: String, +d: B.Design) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(C.makers(d)) ++ (" " ++ (digit(C.tidy(d)) ++ (" " ++ (digit(C.crossed(d)) ++ row(B.tiles_of(d), 0n, d))))))))

# A sand inlet of 12 a second on a phase conveyor whose link points at the spot two tiles outside.
# Legal, and the one kind of design that `chains_uncrossed` leaves out.
def met() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 2n, Game.East{}, None{}, Some{Game.Link{5n, 2n}}, []},
      B.Tile{B.Titanium{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{3n, 2n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{3n, 2n, Game.East{}, M.Sand{}, R.Rate{12n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def met_crossed() -> {C.crossed(met()) == True{} : Bool}:
  {==}

def met_untidy() -> {C.tidy(met()) == False{} : Bool}:
  {==}

# The laws apply to the 4x2 print: three movers, and it is not crossed.
def plain_4x2() -> {C.crossed(K.p_4x2()) == False{} : Bool}:
  {==}

def movers_4x2() -> {C.movers(K.p_4x2()) == 3n : Nat}:
  {==}

def fews_4x2(+q: R.Request, +n: Nat, w: L.works(q, K.p_4x2(), n), +i: Nat, +m: M.Yes(C.maker(K.p_4x2(), i))) -> C.Fews(K.p_4x2(), i):
  C.fews_uncrossed(q, K.p_4x2(), n, {==}, {==}, w, i, m)

# Not accepted: a sand list of the print whose sand conveyor points past the smelter.
def no_sand_list() -> {C.short(Hand.no_sand(), False{}, M.Sand{}, 0n, [0n, 2n]) == False{} : Bool}:
  {==}

def sand_list() -> {C.short(K.p_4x2(), False{}, M.Sand{}, 0n, [0n, 2n]) == True{} : Bool}:
  {==}

# ---- Which shapes occur ----

def letters(ls: +List<C.Letter>) -> String:
  match ls:
    case Nil{}:
      ""
    case Con{C.Mover{}, r}:
      "M" ++ letters(r)
    case Con{C.Oven{}, r}:
      "S" ++ letters(r)
    case Con{C.Far{}, r}:
      "F" ++ letters(r)
    case Con{C.Idle{}, r}:
      "-" ++ letters(r)

def words(ws: +List<+List<C.Letter>>) -> String:
  match ws:
    case Nil{}:
      ""
    case Con{w, r}:
      " " ++ (letters(w) ++ words(r))

# Every block put before ks.
def longer(n: Nat, +ks: +List<Nat>, +rest: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match n:
    case 0n:
      rest
    case 1n++k:
      (k <> ks) <> longer(k, ks, rest)

def add_word(has: Bool, w: +List<C.Letter>, ws: +List<+List<C.Letter>>) -> +List<+List<C.Letter>>:
  match has:
    case True{}:
      ws
    case False{}:
      w <> ws

def noted(done: Bool, +w: +List<C.Letter>, +ws: +List<+List<C.Letter>>) -> +List<+List<C.Letter>>:
  match done:
    case True{}:
      add_word(C.one_of(w, ws), w, ws)
    case False{}:
      ws

def pushed(on: Bool, +n: Nat, +ks: +List<Nat>, +rest: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match on:
    case True{}:
      longer(n, ks, rest)
    case False{}:
      rest

# The shapes of all the lists of smelter i, grown from the port backwards. ? if the fuel ran out.
def search(fuel: Nat, todo: +List<+List<Nat>>, +d: B.Design, +on: Bool, +item: M.Item, +i: Nat, +ws: +List<+List<C.Letter>>) -> String:
  match fuel todo:
    case fuel Nil{}:
      words(ws)
    case 0n Con{k, r}:
      words(ws) ++ " ?"
    case 1n++f Con{+ks, +r}:
      +ok = C.good(ks, on, L.inlets(d), C.outlets(d), C.places(d), C.own(d), item)
      search(f, pushed(ok && Bool.not(C.heads(ks, i)), B.tlen(C.places(d)), ks, r), d, on, item, i, noted(ok && C.heads(ks, i), C.word(C.tail(ks), C.own(d), C.places(d)), ws))

def shapes_of(+d: B.Design, +on: Bool, +item: M.Item, +i: Nat) -> String:
  search(4000n, longer(B.tlen(C.places(d)), Nil{}, Nil{}), d, on, item, i, Nil{})

# name, smelter: the shapes of its coal lists | sand lists | lists out
def show_shapes(+name: String, +d: B.Design, +i: Nat) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(i) ++ (":" ++ (shapes_of(d, False{}, M.Coal{}, i) ++ (" |" ++ (shapes_of(d, False{}, M.Sand{}, i) ++ (" |" ++ shapes_of(d, True{}, M.Silicon{}, i)))))))))

def main() -> IO(Unit):
  do IO<Unit>:
    show("p_4x2", K.p_4x2())
    show("p_k2_4x3", K.p_k2_4x3())
    show("p_k2_6x2", K.p_k2_6x2())
    show("p_k3_9x2", K.p_k3_9x2())
    show("p_k3_6x3", K.p_k3_6x3())
    show("p_k4_6x4", K.p_k4_6x4())
    show("p_k5_7x4", K.p_k5_7x4())
    show("p_k6_7x5", K.p_k6_7x5())
    show("p_k7_8x5", K.p_k7_8x5())
    show("p_k2_cost126", K.p_k2_cost126())
    show("p_k2_cost127", K.p_k2_cost127())
    show("p_bridge_end", K.p_bridge_end())
    show("p_joined", K.p_joined())
    show("no_sand", Hand.no_sand())
    show("no_way_out", Hand.no_way_out())
    show("no_power", Hand.no_power())
    show("bridged", Hand.bridged())
    show("quick", Hand.quick())
    show("met", met())
    IO.print("met is legal: " ++ digit(L.legal(met(), Hand.ask4())))
    show_shapes("p_4x2", K.p_4x2(), 0n)
    show_shapes("bridged", Hand.bridged(), 0n)
    show_shapes("bridged", Hand.bridged(), 1n)
    show_shapes("quick", Hand.quick(), 0n)
    show_shapes("no_sand", Hand.no_sand(), 0n)
