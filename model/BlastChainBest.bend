import Base
import ./Arith.bend as A
import ./BlastChainBoth.bend as Bo
import ./BlastChainSize.bend as Z
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# Blast compound with its own pyratite, from coal, lead, sand and spore pods: no answer in
# any number of copies scores less than one copy of 12 tiles (chain_floor), and no copy
# has fewer (chain_twelve). Nothing is open in these. The 4x3 below
# (tests/fixtures/banks/blast/chain1-4x3.json) has 12 tiles; it is the best answer
# (one_and_one) with ONE OPEN ARGUMENT, Runs: that it keeps up at every rate up to 0.75 a
# second, for all arrivals, lucks and timings. It passed every test of that.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def four_three() -> G.Design:
  G.Design{G.Layout{4n, 3n, [
      G.Tile{G.Factory{Rs.pyratite_mixer_in_blast_from_coal()}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.blast_mixer_in_blast_from_coal()}, 2n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Inverted{}, 0n, 2n, Game.East{}, Some{2n}, None{}, []},
      G.Tile{G.Conveyor{}, 1n, 2n, Game.South{}, None{}, None{}, []},
      G.Tile{G.Sorter{}, 3n, 2n, Game.East{}, Some{3n}, None{}, []},
      G.Tile{G.Node{}, 2n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}]}]},
    [G.Inlet{0n, 2n, Game.West{}, 2n, R.Rate{3n, 3n}},
     G.Inlet{0n, 2n, Game.North{}, 0n, R.Rate{3n, 1n}},
     G.Inlet{1n, 2n, Game.North{}, 1n, R.Rate{3n, 1n}},
     G.Inlet{3n, 2n, Game.North{}, 3n, R.Rate{3n, 3n}}],
    [P.Outlet{3n, 2n, Game.East{}}],
    [Game.Link{2n, 2n}]}

def chain() -> U.Print:
  U.Print{12n, 142n, four_three()}

def one() -> R.Rate:
  Bo.one()

def twelve(m: Nat) -> Nat:
  12n

def least(m: Nat) -> Yes(Nat.is_le(twelve(1n), twelve(1n+m))):
  {==}

def split_legal(w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +e: Nat, +want: U.positive(w), +two: Yes(Z.both_kinds(d)), +h: Yes(L.legal(d, L.split(Bo.ask(w, bs), e)))) -> Yes(Nat.is_le(12n, F.area_of(L.bounds(G.tiles_of(d))))):
  match w:
    case R.Rate{+a, +p}:
      Z.twelve(d, L.wanted_of(L.split(Bo.ask(R.Rate{a, p}, bs), e)), L.shares(bs, e), want, two, h)

def from_legal(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), h: L.works(Bo.ask(w, bs), d, n), +le: Yes(L.legal(d, L.split(Bo.ask(w, bs), Nat.sub(n, 1n))))) -> Yes(Nat.is_le(12n, F.area_of(L.bounds(G.tiles_of(d))))):
  split_legal(w, bs, d, Nat.sub(n, 1n), want, Bo.both(w, bs, d, n, want, h), le)

# EVERY COPY OF EVERY ANSWER HAS 12 TILES OR MORE. w: any rate that is asked for, not zero; bs:
# what there is of each item a second; d in n copies keeps the request (GenLaw.works).
law chain_twelve:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(w)
  for h: L.works(Bo.ask(w, bs), d, n)
  Yes(Nat.is_le(12n, F.area_of(L.bounds(G.tiles_of(d)))))

def chain_twelve(w, bs, d, n, want, h):
  (+le, kp) = h
  from_legal(w, bs, d, n, want, (le, kp), le)

def size() -> X.Size(Rs.blast_from_coal(), one(), twelve):
  +w => +bs => +d => +n => want => pn => h => chain_twelve(w, bs, d, n, want, h)

def lowest_one() -> {F.lowest(~twelve, 1n) == F.Plan{12n, 1n} : F.Plan}:
  {==}

def rival(+w: R.Rate, +bs: +List<R.Rate>, +e: G.Design, c: Nat, +want: U.positive(w), pc: Yes(Nat.is_lt(0n, c)), h: L.works(Bo.ask(w, bs), e, c)) -> F.Beats(F.Plan{12n, 1n}, F.Plan{X.area(e), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{12n, 1n}, F.Plan{X.area(e), 0n}), A.false_true(pc))
    case 1n++k:
      F.beats_trans(F.Plan{12n, 1n}, F.Plan{12n, 1n+k}, F.Plan{X.area(e), 1n+k},
        (%lowest_one() : F.Beats(_, F.Plan{12n, 1n+k}); F.lowest_holds(~twelve, ~least, 1n, k, {==})),
        F.bigger(12n, X.area(e), 1n+k, chain_twelve(w, bs, e, 1n+k, want, h)))

# NO ANSWER SCORES LESS than one copy of 12 tiles, whatever rate is asked for.
law chain_floor:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  X.Floor(Bo.ask(w, bs), F.Plan{12n, 1n})

def chain_floor(w, bs, want):
  e => c => pc => h => rival(w, bs, e, c, want, pc, h)

# ---- The 4x3 ----

# THE OPEN ARGUMENT: the 4x3 keeps up at every rate up to 0.75 a second.
def Runs() -> Type:
  U.AnyUp(Rs.blast_from_coal(), chain(), one())

def core() -> C.Core(Rs.blast_from_coal(), chain(), one()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.blast_from_coal(), chain()):
  r => {==}

# THE BEST ANSWER FOR ONE BLAST MIXER WITH ITS OWN PYRATITE MIXER, given Runs. w: the rate that
# is asked for, up to 0.75 a second.
law one_and_one:
  for runs: Runs()
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Bo.ask(w, bs))
  for +le: R.Le(w, one())
  X.Best(Bo.ask(w, bs), C.design_of(chain(), Bo.ask(w, bs), 1n), 1n)

def one_and_one(runs, w, bs, want, fit, le):
  X.best_print(chain(), one(), Bo.ask(w, bs), core(), still(), runs, 1n, want, fit, le, F.Plan{12n, 1n}, {==}, chain_floor(w, bs, want))

def its_size() -> {X.area(U.base_of(chain())) == 12n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(chain())) == 142n : Nat}:
  {==}
