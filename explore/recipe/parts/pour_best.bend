# ---- A print for a request ----

type Print is Data:
  Print{wet: Wet.Print, drain: P.Outlet}

def wet_print(p: Print) -> Wet.Print:
  match p:
    case Print{w, d}:
      w

def dry_print(p: Print) -> Up.Print:
  Wet.dry_print(wet_print(p))

def made(+rec: G.Recipe, +ds: +List<W.Drink>, p: Print, +r: R.Rate) -> Well:
  match p:
    case Print{w, d}:
      Well{Wet.made(rec, ds, w, r), d}

def design_of(o: W.Order, p: Print, +n: Nat) -> Well:
  match o:
    case W.Order{L.Request{+rec, w, bs}, +ds, there}:
      made(rec, ds, p, M.share(w, Nat.sub(n, 1n)))

# The pipes are in order at every rate: r => {==}.
def Laid(+rec: G.Recipe, +ds: +List<W.Drink>, +p: Print) -> Type:
  @+r:R.Rate -> M.Yes(W.laid(ds, wet_of(made(rec, ds, p, r))) && drained(made(rec, ds, p, r)))

def pipes_ok(+rec: G.Recipe, +ds: +List<W.Drink>, +d: Up.Print, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +dr: P.Outlet, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>,
  +top: R.Rate, +k: Nat, +laid: M.Yes(W.laid(ds, wet_of(made(rec, ds, Print{Wet.Print{d, ps, ss}, dr}, M.share(w, k)))) && drained(made(rec, ds, Print{Wet.Print{d, ps, ss}, dr}, M.share(w, k)))),
  +le: R.Le(M.share(w, k), top), +water: Wet.fits(ds, ss, there, w, top), +small: R.Le(top, W.most())) ->
    M.Yes((W.laid(ds, W.Wet{C.made(rec, d, M.share(w, k)), ps, Wet.drawn(ds, ss, M.share(w, k))}) && W.enough(ds, Wet.drawn(ds, ss, M.share(w, k)), there, M.share(w, k), k)) &&
      (drained(made(rec, ds, Print{Wet.Print{d, ps, ss}, dr}, M.share(w, k))) && R.is_le(M.share(w, k), W.most()))):
  +x = {W.Wet{C.made(rec, d, M.share(w, k)), ps, Wet.drawn(ds, ss, M.share(w, k))} : W.Wet}
  +a = {W.laid(ds, x) : Bool}
  +e = {W.enough(ds, Wet.drawn(ds, ss, M.share(w, k)), there, M.share(w, k), k) : Bool}
  +g = {drained(Well{x, dr}) : Bool}
  M.joined(a && e, g && R.is_le(M.share(w, k), W.most()), M.joined(a, e, M.left(a, g, laid), Wet.supply(ds, ss, there, w, top, k, le, water)),
    M.joined(g, R.is_le(M.share(w, k), W.most()), M.right(a, g, laid), R.trans(M.share(w, k), top, W.most(), le, small)))

def items_ok(+rec: G.Recipe, +p: Up.Print, +top: R.Rate, +core: Core(rec, p, top), still: C.Placed(rec, p), claim: AnyPour(rec, p, top), +w: R.Rate, +bs: +List<R.Rate>, +j: Nat,
  +want: Up.positive(w), +fit: C.Fits(L.Request{rec, w, bs}), +le: R.Le(M.share(w, j), top)) ->
    M.Yes(legal(C.made(rec, p, M.share(w, Nat.sub(1n+j, 1n))), L.split(L.Request{rec, w, bs}, Nat.sub(1n+j, 1n)))) & keeps_any(L.Request{rec, w, bs}, C.made(rec, p, M.share(w, Nat.sub(1n+j, 1n))), 1n+j):
  +q = {L.Request{rec, w, bs} : L.Request}
  %C.pred_of(j) : M.Yes(legal(C.made(rec, p, M.share(w, _)), L.split(q, _))) &
    (@rs:+List<R.Rate> -> @gs:+List<R.Rate> -> M.Yes(L.offers(C.made(rec, p, M.share(w, _)), rs, L.split(q, _))) -> M.Yes(L.offers(C.made(rec, p, M.share(w, _)), gs, L.split(q, _))) ->
      M.Yes(L.suits(L.inlets(L.supplied(C.made(rec, p, M.share(w, _)), rs)), L.inlets(L.supplied(C.made(rec, p, M.share(w, _)), gs)))) -> @l:B.Luck ->
        holds(q, 1n+j, L.supplied(C.made(rec, p, M.share(w, _)), rs), L.asked(L.supplied(C.made(rec, p, M.share(w, _)), gs)), l))
  (legal_copies(rec, p, top, core, still, w, bs, j, want, fit, le), keeps_copies(rec, p, top, core, claim, w, bs, j, want, le))

# Enough copies of a print whose makers keep up meet the law. small: a copy makes
# no more at top than one outside conduit takes.
law copies_work:
  for +p: Print
  for +top: R.Rate
  for o: W.Order
  for +core: Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for laid: Laid(L.recipe_of(W.request_of(o)), W.drinks_of(o), p)
  for claim: AnyPour(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Wet.Water(o, wet_print(p), top)
  for +small: R.Le(top, W.most())
  for +enough: C.Shared(W.request_of(o), n, top)
  works(o, design_of(o, p, n), n)

def copies_work(p, top, o, core, still, laid, claim, n, want, fit, water, small, enough):
  match p:
    case Print{Wet.Print{+d, +ps, +ss}, +dr}:
      match o:
        case W.Order{L.Request{+rec, +w, +bs}, +ds, +there}:
          match n:
            case 0n:
              Empty.absurd(works(W.Order{L.Request{rec, w, bs}, ds, there}, design_of(W.Order{L.Request{rec, w, bs}, ds, there}, Print{Wet.Print{d, ps, ss}, dr}, 0n), 0n),
                C.no_copy(w, top, want, enough))
            case 1n++j:
              +k = {Nat.sub(1n+j, 1n) : Nat}
              (pipes_ok(rec, ds, d, ps, ss, dr, w, bs, there, top, k, laid(M.share(w, k)), (%C.pred_of(j) : R.Le(M.share(w, _), top); C.share_top(w, top, j, enough)), water, small),
                items_ok(rec, d, top, core, still, claim, w, bs, j, want, fit, C.share_top(w, top, j, enough)))

# ---- Nothing scores lower ----

def area(w: Well) -> Nat:
  Wet.area(wet_of(w))

def cost(w: Well) -> Nat:
  Wet.cost(wet_of(w))

def Floor(+o: W.Order, +p: F.Plan) -> Type:
  @+e:Well -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> works(o, e, c) -> F.Beats(p, F.Plan{area(e), c})

# As GenBest.Size. one: what a maker gives a second.
def Size(+r: G.Recipe, +ds: +List<W.Drink>, +one: R.Rate, limit: Nat -> Nat) -> Type:
  @+w:R.Rate -> @+bs:+List<R.Rate> -> @+there:+List<R.Rate> -> @+d:Well -> @+n:Nat -> Up.positive(w) -> Yes(Nat.is_lt(0n, n)) ->
    works(W.Order{L.Request{r, w, bs}, ds, there}, d, n) -> Yes(Nat.is_le(limit(Best.makers_for(M.share(w, Nat.sub(n, 1n)), one)), area(d)))

FLOOR
# ---- The best answer ----

def Best(+o: W.Order, +w: Well, +n: Nat) -> Type:
  M.Yes(Nat.is_lt(0n, n)) & (works(o, w, n) & Floor(o, F.Plan{area(w), n}))

def print_area(+p: Print) -> Nat:
  Wet.print_area(wet_print(p))

def order_area(o: W.Order, p: Print, +n: Nat) -> {area(design_of(o, p, n)) == print_area(p) : Nat}:
  match o p:
    case W.Order{L.Request{+rec, +w, bs}, +ds, there} Print{+x, d}:
      Wet.made_area(rec, ds, x, M.share(w, Nat.sub(n, 1n)))

LOWER
law best_print:
  for +p: Print
  for +top: R.Rate
  for +o: W.Order
  for +core: Core(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for still: C.Placed(L.recipe_of(W.request_of(o)), dry_print(p))
  for laid: Laid(L.recipe_of(W.request_of(o)), W.drinks_of(o), p)
  for claim: AnyPour(L.recipe_of(W.request_of(o)), dry_print(p), top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(W.request_of(o)))
  for +fit: C.Fits(W.request_of(o))
  for +water: Wet.Water(o, wet_print(p), top)
  for +small: R.Le(top, W.most())
  for +enough: C.Shared(W.request_of(o), n, top)
  for +limit: F.Plan
  for +low: Yes(F.wins(F.Plan{print_area(p), n}, limit))
  for floor: Floor(o, limit)
  Best(o, design_of(o, p, n), n)

def best_print(p, top, o, core, still, laid, claim, n, want, fit, water, small, enough, limit, low, floor):
  (Best.copies_pos(n, L.wanted_of(W.request_of(o)), top, want, enough), (copies_work(p, top, o, core, still, laid, claim, n, want, fit, water, small, enough),
    %Equal.sym(Nat, area(design_of(o, p, n)), print_area(p), order_area(o, p, n)) : Floor(o, F.Plan{_, n})
    lower_floor(o, F.Plan{print_area(p), n}, limit, low, floor)))

# ---- Cost ----

