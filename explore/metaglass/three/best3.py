#!/usr/bin/env python3
"""Writes model/KilnTrioBest.bend: the best answer above 4 and up to 6 metaglass a second, but for one open argument."""
from loop3 import write
NOTE='''# The best answer for metaglass above 4 and up to 6 a second, what three kilns make: the 6x3
# in one copy, 18 tiles. That it keeps up for every arrival pattern is proved without any open
# argument (KilnTrioAny.trio_any). That nothing scores lower has ONE OPEN ARGUMENT, Joined: no print
# under 18 tiles does the work of three kilns with a kiln that hangs on one lone carrying tile
# with too few sides on the rim (FloorDeep.Together, from claude/bend2-floor 16ff6b50, for these
# prints alone). Without it the proved limit is 16 tiles: at_least_16.
# Written by explore/metaglass/three/best3.py.'''
T_='''
# What one kiln makes a second: 60 / 30.
def one() -> R.Rate:
  Ta.speed(FM.metaglass_kind())

# The limit of FloorMetaglass, with 18 for three kilns.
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
  L.Request{Rs.metaglass(), w, bs}

# The kilns that the share of one of n copies needs.
def needs(+w: R.Rate, +n: Nat) -> Nat:
  X.makers_for(M.share(w, Nat.sub(n, 1n)), one())

# Whether a kiln of d hangs on one lone carrying tile that has fewer than three sides on the
# rim, one for lead, one for sand and one for the metaglass: FloorDeep.Together fails.
def hangs(d: G.Design) -> Bool:
  match d:
    case G.Design{G.Layout{lw, lh, +ts}, +ins, +outs, grid}:
      +b = {L.bounds(ts) : B.Bounds}
      +ps = {V.app(G.shift(ts), V.around(ins, outs, G.shift(ts))) : +List<G.Tile>}
      Bool.not(Tu.all_reached(Li.spots(ts, ps, b), Tu.carried(Tu.cells(Gr.wide(b), Gr.high(b)), Gr.picked(ts, Gr.Ports{}, ps, b)), True{}, 3n, 2n, Gr.wide(b), Gr.high(b)))

# THE OPEN ARGUMENT. No print under 18 tiles with such a kiln does the work of three kilns.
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
      Ta.whole(a, p, c, FM.metaglass_kind(), V.touched(d), {==}, Ta.touched_enough(ask(R.Rate{a, p}, bs), d, 1n+c, FM.metaglass_kind(), FM.metaglass_single(), {==}, FM.metaglass_even(), FM.metaglass_clock(), h))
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

# k: the kilns needed.
def size_at(k: Nat, open: Joined(), +w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: M.Yes(Nat.is_lt(0n, n)), +e: {needs(w, n) == k : Nat}, h: L.works(ask(w, bs), d, n)) -> T.Le(limit(k), X.area(d)):
  match k:
    case 3n:
      big_three(open, w, bs, d, n, want, pn, e, h, A.le_or_gt(18n, X.area(d)), told(hangs(d)))
@CASES@
def size(open: Joined()) -> X.Size(Rs.metaglass(), one(), limit):
  +w => +bs => +d => +n => want => pn => h => size_at(needs(w, n), open, w, bs, d, n, want, pn, {==}, h)

def ninety(+a: Nat, +p: Nat, +le: T.Le(a, Nat.mul(6n, 1n+p))) -> T.Le(Nat.mul(30n, a), Nat.mul(3n, Nat.mul(60n, 1n+p))):
  @lin{30*AA <= 3*(60*(1 + P)) ;; AA: a ;; P: p ;; AA <= 6*(1 + P) := le}@

# Above 4 a second two kilns aren't enough.
def three_most(+a: Nat, +p: Nat, +u: Nat, +hu: {1n+u == Nat.mul(60n, 1n+p) : Nat}, +le: T.Le(a, Nat.mul(6n, 1n+p))) -> T.Le(F.ceil(Nat.mul(a, 30n), u), 3n):
  F.ceil_least(Nat.mul(a, 30n), u, 3n, A.le_trans(Nat.mul(a, 30n), Nat.mul(30n, a), Nat.mul(3n, 1n+u), A.le_of_eq(Nat.mul(a, 30n), Nat.mul(30n, a), A.mul_comm(a, 30n)),
    (%Equal.sym(Nat, 1n+u, Nat.mul(60n, 1n+p), hu) : T.Le(Nat.mul(30n, a), Nat.mul(3n, _)); ninety(a, p, le))))

# c: the number of kilns.
def three_least(+a: Nat, +p: Nat, +u: Nat, +c: Nat, +hu: {1n+u == Nat.mul(60n, 1n+p) : Nat}, +more: T.Le(1n+Nat.mul(4n, 1n+p), a), +en: T.Le(Nat.mul(a, 30n), Nat.mul(c, 1n+u)), o: T.Le(c, 2n) | M.Yes(Nat.is_lt(2n, c))) -> T.Le(3n, c):
  match o:
    case Inr{e}:
      A.succ_le_of_lt(2n, c, e)
    case Inl{+e}:
      +up = {A.le_trans(Nat.mul(30n, a), Nat.mul(a, 30n), Nat.mul(2n, 1n+u), A.le_of_eq(Nat.mul(30n, a), Nat.mul(a, 30n), A.mul_comm(30n, a)),
        A.le_trans(Nat.mul(a, 30n), Nat.mul(c, 1n+u), Nat.mul(2n, 1n+u), en, A.mul_le_mul_r(c, 2n, 1n+u, e))) : T.Le(Nat.mul(30n, a), Nat.mul(2n, 1n+u))}
      +uq = {(%hu : T.Le(Nat.mul(30n, a), Nat.mul(2n, _)); up) : T.Le(Nat.mul(30n, a), Nat.mul(2n, Nat.mul(60n, 1n+p)))}
      Empty.absurd(T.Le(3n, c), A.lt_not_le(0n, 1n, {==}, @lin{1 <= 0 ;; AA: a ;; P: p ;; 1 + 4*(1 + P) <= AA := more ;; 30*AA <= 2*(60*(1 + P)) := uq}@))

def kilns(w: R.Rate, +more: M.No(R.is_le(w, R.Rate{4n, 0n})), +le: R.Le(w, R.Rate{6n, 0n})) -> {X.makers_for(w, one()) == 3n : Nat}:
  match w:
    case R.Rate{+a, +p}:
      +u = {A.pred(Nat.mul(60n, 1n+p)) : Nat}
      +m1 = {(%A.mul_one(a) : M.No(Nat.is_le(_, Nat.mul(4n, 1n+p))); more) : M.No(Nat.is_le(a, Nat.mul(4n, 1n+p)))}
      +l1 = {(%A.mul_one(a) : T.Le(_, Nat.mul(6n, 1n+p)); le) : T.Le(a, Nat.mul(6n, 1n+p))}
      A.le_antisym(F.ceil(Nat.mul(a, 30n), u), 3n, three_most(a, p, u, {==}, l1),
        three_least(a, p, u, F.ceil(Nat.mul(a, 30n), u), {==}, A.succ_le_of_lt(Nat.mul(4n, 1n+p), a, A.lt_of_le_false(a, Nat.mul(4n, 1n+p), m1)), F.ceil_enough(Nat.mul(a, 30n), u), A.le_or_gt(F.ceil(Nat.mul(a, 30n), u), 2n)))

def core() -> C.Core(Rs.metaglass(), Any.trio(), R.Rate{6n, 0n}):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.metaglass(), Any.trio()):
  r => {==}

# THE BEST ANSWER FOR THREE KILNS, given Joined. w: any rate above 4 and up to 6 metaglass a
# second. bs: what there is of each item a second, enough lead and sand for w. Then one copy of
# the 6x3 meets the request for every arrival pattern, luck and timing (GenLaw.works), and
# nothing that does scores lower, or the same with fewer copies.
law three_kilns:
  for open: Joined()
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +more: M.No(R.is_le(w, R.Rate{4n, 0n}))
  for +le: R.Le(w, R.Rate{6n, 0n})
  X.Best(ask(w, bs), C.design_of(Any.trio(), ask(w, bs), 1n), 1n)

def three_kilns(open, w, bs, want, fit, more, le):
  X.best_for(~limit, ~limit_least, one(), {==}, Any.trio(), R.Rate{6n, 0n}, ask(w, bs), core(), still(), Any.trio_any(), size(open), 1n, want, fit, le, 3n, kilns(w, more, le), {==})

# With nothing open: a copy whose share needs three kilns covers at least 16 tiles.
def at_least_16(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +pn: M.Yes(Nat.is_lt(0n, n)), +e: {needs(w, n) == 3n : Nat}, h: L.works(ask(w, bs), d, n)) -> T.Le(16n, X.area(d)):
  +s = {FM.metaglass_size() : X.Size(Rs.metaglass(), one(), m => Rows.two_limit(m))}
  (%e : T.Le(Rows.two_limit(_), X.area(d)); s(w, bs, d, n, want, pn, h))

def its_size() -> {X.area(U.base_of(Any.trio())) == 18n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Any.trio())) == 382n : Nat}:
  {==}
'''
LOW=lambda k: f"(%e : T.Le(Rows.two_limit(_), X.area(d)); size_rest(w, bs, d, n, want, pn, h))"
BODY=BODY.replace('@CASES@',''.join(f'    case {k}n:\n      {LOW(k)}\n' for k in (0,1,2))+'    case 4n+k:\n      '+LOW(4)+'\n')
BODY=BODY.replace('# k: the kilns needed.','def size_rest() -> X.Size(Rs.metaglass(), one(), m => Rows.two_limit(m)):\n  FM.metaglass_size()\n\n# k: the kilns needed.').replace('size_rest(w','size_rest()(w').replace('  +s = {FM.metaglass_size() : X.Size(Rs.metaglass(), one(), m => Rows.two_limit(m))}\n','').replace('; s(w','; size_rest()(w')
write('KilnTrioBest',NOTE,[],BODY,[('F','Final'),('FM','FloorMetaglass'),('Rows','FloorSideTwo'),('Ta','FloorTable'),('Tu','FloorTouch'),('De','FloorDeep'),('Gr','FloorGround'),('Li','FloorLimit'),('V','FloorSite'),('X','GenBest'),('C','GenCopies'),('L','GenLaw'),('Rs','GenRecipes'),('U','GenUp'),('Any','KilnTrioAny')])
