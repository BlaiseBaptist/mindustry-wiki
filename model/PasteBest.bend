import Base
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./PasteBuiltOne.bend as One
import ./PasteBuiltTwo.bend as Two
import ./PasteGame.bend as G
import ./PasteOne.bend as X1
import ./PasteOrder.bend as Or
import ./PasteTwo.bend as X2
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleNamed.bend as N
import ./RuleTop.bend as Top

# Up to 3 silicon a second, nothing that a player can paste is better than the
# pasted 4x2 or 2x6: `best_one_pasted`, `best_two_pasted`. Both sides are what
# stands after the paste (PasteGame.stands), with the links that the game adds.

# What stands after pasting the layout l, with these ports.
def pasted(+order: +List<Nat>, +ties: +List<Nat>, +l: B.Layout, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) -> B.Design:
  B.Design{G.stands(order, ties, l), ins, outs, gs}

# No pasted file, built in any order, in any number of copies, scores better.
def NoBetter(+q: R.Request, +p: F.Plan) -> Type:
  @+order:+List<Nat> -> @+ties:+List<Nat> -> @+l:B.Layout -> @+ins:+List<P.Inlet> -> @+outs:+List<P.Outlet> -> @+gs:+List<Game.Link> -> @+c:Nat ->
    M.Yes(Nat.is_lt(0n, c)) -> Rule.works(q, pasted(order, ties, l, ins, outs, gs), c) -> F.Beats(p, F.Plan{F.area(pasted(order, ties, l, ins, outs, gs)), c})

# For any request: a limit for all designs is one for all that is pasted.
law floor_pasted:
  for +q: R.Request
  for +p: F.Plan
  for floor: F.Floor(Top.official, q, p)
  NoBetter(q, p)

def floor_pasted(q, p, floor):
  +order => +ties => +l => +ins => +outs => +gs => +c => pos => works => floor(pasted(order, ties, l, ins, outs, gs), c, pos, works)

# d meets the law, covers a tiles, and nothing pasted is better.
def BestPasted(+q: R.Request, +d: B.Design, +a: Nat, +n: Nat) -> Type:
  Rule.works(q, d, n) & ({F.area(d) == a : Nat} & NoBetter(q, F.Plan{a, n}))

# ---- 4x2, up to 1.5 ----

def one_area(+order: +List<Nat>, +ties: +List<Nat>, +w: R.Rate) -> {F.area(pasted(order, ties, B.Layout{4n, 2n, X1.one_tiles()}, X1.one_ins(w, R.scale(2n, w)), X1.one_outs(), X1.one_grid())) == 8n : Nat}:
  {==}

def one_go(+q: R.Request, +w: R.Rate, +order: +List<Nat>, +ties: +List<Nat>, +ti: M.Yes(B.has_nat(ties, 4n)), +r: M.Yes(Or.runs(order, 5n, G.none_there(X1.one_tiles()))), b: N.Best(q, N.four_by_two(w), 8n, 1n)) ->
    BestPasted(q, pasted(order, ties, B.Layout{4n, 2n, X1.one_tiles()}, X1.one_ins(w, R.scale(2n, w)), X1.one_outs(), X1.one_grid()), 8n, 1n):
  (works, rest) = b
  (area, floor) = rest
  (One.one_pasted(q, 1n, w, R.scale(2n, w), order, ties, ti, r, works), (one_area(order, ties, w), floor_pasted(q, F.Plan{8n, 1n}, floor)))

law best_one_pasted:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{3n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ti: M.Yes(B.has_nat(ties, 4n))
  for +r: M.Yes(Or.runs(order, 5n, G.none_there(X1.one_tiles())))
  BestPasted(R.Request{w, c, s}, pasted(order, ties, B.Layout{4n, 2n, X1.one_tiles()}, X1.one_ins(w, R.scale(2n, w)), X1.one_outs(), X1.one_grid()), 8n, 1n)

def best_one_pasted(w, c, s, some, le, coal, sand, order, ties, ti, r):
  one_go(R.Request{w, c, s}, w, order, ties, ti, r, N.best_one(w, c, s, some, le, coal, sand))

# ---- 2x6, up to 3 ----

def two_area(+order: +List<Nat>, +ties: +List<Nat>, +w: R.Rate) -> {F.area(pasted(order, ties, B.Layout{2n, 6n, X2.two_tiles()}, X2.two_ins(w, R.scale(2n, w)), X2.two_outs(), X2.two_grid())) == 12n : Nat}:
  {==}

def two_go(+q: R.Request, +w: R.Rate, +order: +List<Nat>, +ties: +List<Nat>, +ti: M.Yes(B.has_nat(ties, 5n)), +r: M.Yes(Or.runs(order, 6n, G.none_there(X2.two_tiles()))), b: N.Best(q, N.two_by_six(w), 12n, 1n)) ->
    BestPasted(q, pasted(order, ties, B.Layout{2n, 6n, X2.two_tiles()}, X2.two_ins(w, R.scale(2n, w)), X2.two_outs(), X2.two_grid()), 12n, 1n):
  (works, rest) = b
  (area, floor) = rest
  (Two.two_pasted(q, 1n, w, R.scale(2n, w), order, ties, ti, r, works), (two_area(order, ties, w), floor_pasted(q, F.Plan{12n, 1n}, floor)))

law best_two_pasted:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 1n})
  for +le: R.Le(w, R.Rate{3n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ti: M.Yes(B.has_nat(ties, 5n))
  for +r: M.Yes(Or.runs(order, 6n, G.none_there(X2.two_tiles())))
  BestPasted(R.Request{w, c, s}, pasted(order, ties, B.Layout{2n, 6n, X2.two_tiles()}, X2.two_ins(w, R.scale(2n, w)), X2.two_outs(), X2.two_grid()), 12n, 1n)

def best_two_pasted(w, c, s, more, le, coal, sand, order, ties, ti, r):
  two_go(R.Request{w, c, s}, w, order, ties, ti, r, N.best_two(w, c, s, more, le, coal, sand))
