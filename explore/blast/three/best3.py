#!/usr/bin/env python3
"""Writes model/BlastTrioBest.bend: the best answer above 1.5 and up to 2.25 blast compound a second, but for one open argument."""
from loop3 import write
NOTE='''# The best answer for a request that needs three blast mixers, more than 1.5 and up to 2.25
# blast compound a second: the 6x3 in one copy, 18 tiles. That it keeps up for every arrival
# pattern is proved without any open argument (BlastTrioAny.trio_any). That nothing scores
# lower has ONE OPEN ARGUMENT, Joined: no print under 18 tiles does the work of three mixers
# with a mixer that hangs on one lone carrying tile with too few sides on the rim
# (FloorDeep.Together, from claude/bend2-floor 16ff6b50, for these prints alone). Without it the
# proved limit is 16 tiles: at_least_16. After claude/bend2-metaglass fb9c996c.
# Written by explore/blast/three/best3.py.'''
T_='''
# What one mixer makes a second: 60 / 80.
def one() -> R.Rate:
  Ta.speed(FB.blast_compound_kind())

# The limit of FloorBlast, with 18 for three mixers.
def limit(m: Nat) -> Nat:
  match m:
    case 3n:
      18n
    case +m:
      Rows.two_limit(m)

def limit_least(m: Nat) -> M.Yes(Nat.is_le(limit(1n), limit(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n+(+m):
      Rows.two_least(3n+m)

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.blast_compound(), w, bs}

# The mixers that the share of one of n copies needs.
def needs(+w: R.Rate, +n: Nat) -> Nat:
  X.makers_for(M.share(w, Nat.sub(n, 1n)), one())

# Whether a mixer of d hangs on one lone carrying tile that has fewer than three sides on the
# rim, one for spore pods, one for pyratite and one for the blast compound: FloorDeep.Together fails.
def hangs(d: G.Design) -> Bool:
  match d:
    case G.Design{G.Layout{lw, lh, +ts}, +ins, +outs, grid}:
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      Bool.not(Tu.all_reached(Li.spots(ts, ps, b), Tu.carried(Tu.cells(Gr.wide(b), Gr.high(b)), Gr.picked(ts, Gr.Ports{}, ps, b)), True{}, 3n, 2n, Gr.wide(b), Gr.high(b)))

# THE OPEN ARGUMENT. No print under 18 tiles with such a mixer does the work of three mixers.
def Joined() -> Type:
  @+w:R.Rate -> @+bs:+List<R.Rate> -> @+d:G.Design -> @+n:Nat -> L.works(ask(w, bs), d, n) -> {needs(w, n) == 3n : Nat} ->
    M.Yes(Nat.is_lt(X.area(d), 18n)) -> M.Yes(hangs(d)) -> Empty

def unhung(d: G.Design, h: M.No(hangs(d))) -> De.Together(d, 1n, [0n, 2n]):
  match d:
    case G.Design{G.Layout{lw, lh, +ts}, +ins, +outs, grid}:
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      not_no(Tu.all_reached(Li.spots(ts, ps, b), Tu.carried(Tu.cells(Gr.wide(b), Gr.high(b)), Gr.picked(ts, Gr.Ports{}, ps, b)), True{}, 3n, 2n, Gr.wide(b), Gr.high(b)), h)

def not_no(b: Bool, h: M.No(Bool.not(b))) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), A.lt_not_le(0n, 1n, {==}, (%h : M.Yes(Bool.not(_)); {==})))

def told(+b: Bool) -> Either<&2, &2, M.Yes(b), M.No(b)>:
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{{==}}

def three_touched(w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, n: Nat, +pn: M.Yes(Nat.is_lt(0n, n)), +e: {needs(w, n) == 3n : Nat}, h: L.works(ask(w, bs), d, n)) -> T.Le(3n, V.touched(d)):
  match w n:
    case w 0n:
      Empty.absurd(T.Le(3n, V.touched(d)), M.clash(pn))
    case R.Rate{+a, +p} 1n+(+c):
      +e2 = {(%Equal.sym(Nat, Nat.sub(1n+c, 1n), c, F.less_one(c)) : {X.makers_for(M.share(R.Rate{a, p}, _), one()) == 3n : Nat}; e) : {X.makers_for(M.share(R.Rate{a, p}, c), one()) == 3n : Nat}}
      %e2 : T.Le(_, V.touched(d))
      Ta.whole(a, p, c, FB.blast_compound_kind(), V.touched(d), {==}, Ta.touched_enough(ask(R.Rate{a, p}, bs), d, 1n+c, FB.blast_compound_kind(), FB.blast_compound_single(), {==}, FB.blast_compound_even(), FB.blast_compound_clock(), h))
'''
BODY=T_+'''
def some_share(w: R.Rate, +bs: +List<R.Rate>, +n: Nat, +want: U.positive(w)) -> M.Yes(Nat.is_lt(0n, R.num(L.wanted_of(L.split(ask(w, bs), Nat.sub(n, 1n)))))):
  match w:
    case R.Rate{+a, +p}:
      want

def closed(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: M.Yes(Nat.is_lt(0n, n)), +e: {needs(w, n) == 3n : Nat}, h: L.works(ask(w, bs), d, n), +y: M.No(hangs(d))) -> T.Le(18n, X.area(d)):
  (+le, kp) = h
  %Ta.area_same(L.bounds(G.tiles_of(d))) : T.Le(18n, _)
  De.three_deep(0n, 2n, L.split(ask(w, bs), Nat.sub(n, 1n)), d, {==}, le, three_touched(w, bs, d, n, pn, e, (le, kp)), some_share(w, bs, n, want), {==}, unhung(d, y))

def big_three(open: Joined(), +w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: M.Yes(Nat.is_lt(0n, n)),
  +e: {needs(w, n) == 3n : Nat}, h: L.works(ask(w, bs), d, n), o: T.Le(18n, X.area(d)) | M.Yes(Nat.is_lt(X.area(d), 18n)), p: Either<&2, &2, M.Yes(hangs(d)), M.No(hangs(d))>) -> T.Le(18n, X.area(d)):
  match o p:
    case Inl{a} p:
      a
    case Inr{+a} Inl{+y}:
      Empty.absurd(T.Le(18n, X.area(d)), open(w, bs, d, n, h, e, a, y))
    case Inr{+a} Inr{+y}:
      closed(w, bs, d, n, want, pn, e, h, y)

# k: the mixers needed.
def size_at(k: Nat, open: Joined(), +w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: M.Yes(Nat.is_lt(0n, n)), +e: {needs(w, n) == k : Nat}, h: L.works(ask(w, bs), d, n)) -> T.Le(limit(k), X.area(d)):
  match k:
    case 3n:
      big_three(open, w, bs, d, n, want, pn, e, h, A.le_or_gt(18n, X.area(d)), told(hangs(d)))
@CASES@
def size(open: Joined()) -> X.Size(Rs.blast_compound(), one(), limit):
  +w => +bs => +d => +n => want => pn => h => size_at(needs(w, n), open, w, bs, d, n, want, pn, {==}, h)

def core() -> C.Core(Rs.blast_compound(), Any.trio(), R.Rate{9n, 3n}):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.blast_compound(), Any.trio()):
  r => {==}

# THE BEST ANSWER FOR THREE MIXERS, given Joined. w: the rate that is asked for. bs: what there
# is of each item a second. three: w needs three mixers. Then one copy of the 6x3 meets the
# request for every arrival pattern, luck and timing (GenLaw.works), and nothing that does
# scores lower, or the same with fewer copies.
law three_mixers:
  for open: Joined()
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, R.Rate{9n, 3n})
  for +three: {X.makers_for(w, one()) == 3n : Nat}
  X.Best(ask(w, bs), C.design_of(Any.trio(), ask(w, bs), 1n), 1n)

def three_mixers(open, w, bs, want, fit, le, three):
  X.best_for(~limit, ~limit_least, one(), {==}, Any.trio(), R.Rate{9n, 3n}, ask(w, bs), core(), still(), Any.trio_any(), size(open), 1n, want, fit, le, 3n, three, {==})

# 2.25 a second is such a request.
def at_full() -> {X.makers_for(R.Rate{9n, 3n}, one()) == 3n : Nat}:
  {==}

# With nothing open: a copy whose share needs three mixers covers at least 16 tiles.
def at_least_16(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: M.Yes(Nat.is_lt(0n, n)), +e: {needs(w, n) == 3n : Nat}, h: L.works(ask(w, bs), d, n)) -> T.Le(16n, X.area(d)):
  +s = {FB.blast_compound_size() : X.Size(Rs.blast_compound(), one(), m => Rows.two_limit(m))}
  (%e : T.Le(Rows.two_limit(_), X.area(d)); s(w, bs, d, n, want, pn, h))

def its_size() -> {X.area(U.base_of(Any.trio())) == 18n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Any.trio())) == 172n : Nat}:
  {==}
'''
LOW=lambda k: f"(%e : T.Le(Rows.two_limit(_), X.area(d)); size_rest(w, bs, d, n, want, pn, h))"
BODY=BODY.replace('@CASES@',''.join(f'    case {k}n:\n      {LOW(k)}\n' for k in (0,1,2))+'    case 4n+k:\n      '+LOW(4)+'\n')
BODY=BODY.replace('# k: the mixers needed.','def size_rest() -> X.Size(Rs.blast_compound(), one(), m => Rows.two_limit(m)):\n  FB.blast_compound_size()\n\n# k: the mixers needed.').replace('size_rest(w','size_rest()(w').replace('  +s = {FB.blast_compound_size() : X.Size(Rs.blast_compound(), one(), m => Rows.two_limit(m))}\n','').replace('; s(w','; size_rest()(w')
write('BlastTrioBest',NOTE,[],BODY,[('F','Final'),('FB','FloorBlast'),('Rows','FloorSideTwo'),('Ta','FloorTable'),('Tu','FloorTouch'),('De','FloorDeep'),('Gr','FloorGround'),('Li','FloorLimit'),('V','FloorSite'),('X','GenBest'),('C','GenCopies'),('L','GenLaw'),('Rs','GenRecipes'),('U','GenUp'),('Any','BlastTrioAny')])
