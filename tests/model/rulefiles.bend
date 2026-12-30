import Base
import ../../Objective.bend as Obj
import ../../model/BlockFile.bend as File
import ../../model/BlockPlace.bend as Pl
import ../../model/Blocks.bend as B
import ../../model/Files.bend as W
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/RuleFiles.bend as G
import ../../model/Table.bend as Tb

# No silicon wanted, and too little coal: the function answers Nothing.
def none() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def none_nothing() -> {G.generate(W.Own{}, none()) == G.Nothing{} : G.Answer}:
  {==}

def short() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{2n, 0n}, R.Rate{6n, 0n}}

def short_nothing() -> {G.generate(W.Built{}, short()) == G.Nothing{} : G.Answer}:
  {==}

# 3 silicon a second from 3 coal and 6 sand: some file works, so the answer is
# a file.
def three() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def three_has() -> G.Has((W.Built{}, three()), W.area(W.Built{}, Tb.layout_in(Tb.chosen(1n))), Tb.times(30n, three()),
    Nat.mul(Tb.times(30n, three()), W.cost(W.Built{}, Tb.layout_in(Tb.chosen(1n))))):
  G.seed(W.Built{}, three(), {==}, ({==}, {==}))

# The theorem in plain terms, for a rival given by its bytes, ports, grid and copies.
def beats(+m: W.Measure, +q: R.Request, +e: W.Entry, g: G.Right(m, q, G.Build{e}), +x: +List<U32>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +k: Nat, +r: B.Layout,
  read: {File.decode(x) == Some{r} : File.Print()}, pos: M.Yes(Nat.is_lt(0n, k)), w: Rule.works(q, Pl.pasted(r, ins, outs, grid), k)) ->
    &l:B.Layout -> Obj.no_worse(W.area(m, l), W.copies(e), Nat.mul(W.copies(e), W.cost(m, l)), W.area(m, r), k, Nat.mul(k, W.cost(m, r))):
  (+l, (counts, (real, top))) = g
  (l, top(W.Entry{x, ins, outs, grid, k}, r, (read, (pos, w))))

def nothing_works(+m: W.Measure, +q: R.Request, g: G.Right(m, q, G.Nothing{}), +x: +List<U32>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +k: Nat, +r: B.Layout,
  read: {File.decode(x) == Some{r} : File.Print()}, pos: M.Yes(Nat.is_lt(0n, k)), w: Rule.works(q, Pl.pasted(r, ins, outs, grid), k)) -> Empty:
  g(W.Entry{x, ins, outs, grid, k}, r, (read, (pos, w)))
