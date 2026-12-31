import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorSand.bend as Fg
import ./FloorSideOne.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenFiles.bend as Gf
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./PulvManyMade.bend as Md
import ./PulvManyNeed.bend as N
import ./PulvManyUse.bend as Use
import ./Rate.bend as R

# The best answer for sand from scrap from 9/2 to 6 a second, what needs four
# pulverizers: the 4x2 in one copy, and its blueprint file. One thing is left open and
# is an argument of both laws: that no print of 7 tiles does it (NoSeven).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def each() -> R.Rate:
  Ta.speed(Fg.sand_kind())

# OPEN. No print whose box has 7 tiles (so 7x1 or 1x7) meets the request in one copy.
def NoSeven(+w: R.Rate, +bs: +List<R.Rate>) -> Type:
  @+d:G.Design -> {X.area(d) == 7n : Nat} -> L.works(Use.ask(w, bs), d, 1n) -> Empty

# ---- Two copies and more ----

# The size limit for one, but 8 for four: only used to compare numbers.
def raised(m: Nat) -> Nat:
  match m:
    case 4n:
      8n
    case k:
      Rows.one_limit(k)

def raised_least(m: Nat) -> Yes(Nat.is_le(raised(1n), raised(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n+k:
      Rows.one_least(4n+k)

# Four shared by 2 + j copies: one or two each.
def few(+j: Nat) -> Yes(Nat.is_le(F.ceil(4n, 1n+j), 2n)):
  F.ceil_least(4n, 1n+j, 2n, A.mul_le_mul_l(2n, 2n, 2n+j, A.le_add_r(2n, j)))

def as_low(c: Nat, +n: Nat, le: Yes(Nat.is_le(c, 2n)), h: F.Beats(F.Plan{8n, 1n}, F.Plan{raised(c), n})) -> F.Beats(F.Plan{8n, 1n}, F.Plan{Rows.one_limit(c), n}):
  match c:
    case 0n:
      h
    case 1n:
      h
    case 2n:
      h
    case 3n+b:
      Empty.absurd(F.Beats(F.Plan{8n, 1n}, F.Plan{Rows.one_limit(3n+b), n}), A.false_true(le))

def split_up(+j: Nat) -> F.Beats(F.Plan{8n, 1n}, F.Plan{Rows.one_limit(F.ceil(4n, 1n+j)), 2n+j}):
  as_low(F.ceil(4n, 1n+j), 2n+j, few(j), F.lowest_holds(~(m => raised(m)), ~(m => raised_least(m)), 4n, 1n+j, {==}))

# ---- One copy ----

# The share of the one copy is all of it.
def whole(w: R.Rate) -> {w == M.share(w, 0n) : R.Rate}:
  match w:
    case R.Rate{+a, +p}:
      Equal.cong(Nat, R.Rate, x => R.Rate{a, x}, p, Nat.add(p, 0n), Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)))

def seven_or(+a: Nat, le: Yes(Nat.is_le(7n, a)), no: {a == 7n : Nat} -> Empty, o: Yes(Nat.is_le(a, 7n)) | Yes(Nat.is_lt(7n, a))) -> Yes(Nat.is_le(8n, a)):
  match o:
    case Inl{up}:
      Empty.absurd(Yes(Nat.is_le(8n, a)), no(A.le_antisym(a, 7n, up, le)))
    case Inr{gt}:
      A.succ_le_of_lt(7n, a, gt)

def alone(+w: R.Rate, +bs: +List<R.Rate>, +want: Up.positive(w), +four: {X.makers_for(w, each()) == 4n : Nat}, open: NoSeven(w, bs), +d: G.Design,
  +h: L.works(Use.ask(w, bs), d, 1n)) -> Yes(Nat.is_le(8n, X.area(d))):
  seven_or(X.area(d),
    (%four : Yes(Nat.is_le(Rows.one_limit(_), X.area(d)))
     %whole(w) : Yes(Nat.is_le(Rows.one_limit(X.makers_for(_, each())), X.area(d)))
     Fg.sand_size()(w, bs, d, 1n, want, {==}, h)),
    e => open(d, e, h), A.le_or_gt(X.area(d), 7n))

# ---- The floor ----

def floor_go(+w: R.Rate, +bs: +List<R.Rate>, +want: Up.positive(w), +four: {X.makers_for(w, each()) == 4n : Nat}, open: NoSeven(w, bs), +d: G.Design, c: Nat, pc: Yes(Nat.is_lt(0n, c)),
  +h: L.works(Use.ask(w, bs), d, c)) -> F.Beats(F.Plan{8n, 1n}, F.Plan{X.area(d), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.Plan{8n, 1n}, F.Plan{X.area(d), 0n}), A.false_true(pc))
    case 1n:
      F.bigger(8n, X.area(d), 1n, alone(w, bs, want, four, open, d, h))
    case 2n++j:
      F.beats_trans(F.Plan{8n, 1n}, F.Plan{Rows.one_limit(F.ceil(4n, 1n+j)), 2n+j}, F.Plan{X.area(d), 2n+j}, split_up(j),
        (%four : F.Beats(F.Plan{Rows.one_limit(F.ceil(_, 1n+j)), 2n+j}, F.Plan{X.area(d), 2n+j})
         X.rival(~(m => Rows.one_limit(m)), Rs.sand(), each(), w, bs, Fg.sand_size(), {==}, want, d, 1n+j, h)))

# THE BEST ANSWER FOR FOUR PULVERIZERS. w: any rate above 9/2 and up to 6 sand a second.
# bs: what there is of each item a second, enough scrap for w. open: see NoSeven. Then
# one copy of the 4x2 meets the request for every arrival pattern, luck and timing
# (GenLaw.works), and nothing that does scores lower, or the same with fewer copies.
law best_four:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(Use.ask(w, bs))
  for +le: R.Le(w, N.four())
  for +more: N.More(w)
  for open: NoSeven(w, bs)
  X.Best(Use.ask(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n)

def best_four(w, bs, want, fit, le, more, open):
  +four = {N.needs_four(w, le, more) : {X.makers_for(w, each()) == 4n : Nat}}
  ({==}, (Use.copies_of_four(w, bs, 1n, want, fit, le),
    %Equal.sym(Nat, X.area(C.design_of(Md.print(), Use.ask(w, bs), 1n)), 8n, X.print_area(Md.print(), Use.ask(w, bs), 1n)) : X.Floor(Use.ask(w, bs), F.Plan{_, 1n})
    e => c => pc => h => floor_go(w, bs, want, four, open, e, c, pc, h)))

# With nothing open: no answer to such a request scores below 7. The 4x2 has 8.
law near_four:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Up.positive(w)
  for +le: R.Le(w, N.four())
  for +more: N.More(w)
  X.Floor(Use.ask(w, bs), F.Plan{7n, 1n})

def near_four(w, bs, want, le, more):
  %N.needs_four(w, le, more) : X.Floor(Use.ask(w, bs), F.lowest(~(m => Rows.one_limit(m)), _))
  Fg.sand_floor(w, bs, want)

# ---- The blueprint file ----

def ready(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Ready(L.recipe_of(Use.ask(w, bs)), C.design_of(Md.print(), Use.ask(w, bs), 1n)):
  {==}

# The file of the 4x2 for the request.
def file(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Entry:
  Gf.entry(L.recipe_of(Use.ask(w, bs)), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n)

# NOTHING OPEN: the bytes read back as the print, and a paste of them meets the
# request, at every rate above zero and up to 6 a second.
law file_works:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(Use.ask(w, bs))
  for +le: R.Le(w, N.four())
  Gf.Good(Use.ask(w, bs), file(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n))

def file_works(w, bs, want, fit, le):
  Gf.file_good(Use.ask(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n, ready(w, bs), {==}, Use.copies_of_four(w, bs, 1n, want, fit, le))

# And no file in any number of copies does better. m: rivals measured by the tiles in
# their file, or by what a paste of it builds.
law file_four:
  for +m: Gf.Measure
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(Use.ask(w, bs))
  for +le: R.Le(w, N.four())
  for +more: N.More(w)
  for open: NoSeven(w, bs)
  Gf.BestFile(m, Use.ask(w, bs), file(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n))

def file_four(m, w, bs, want, fit, le, more, open):
  Gf.best_file(m, Use.ask(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n, ready(w, bs), best_four(w, bs, want, fit, le, more, open))
