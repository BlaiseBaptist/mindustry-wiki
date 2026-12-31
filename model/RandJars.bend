import Base
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandRefs.bend as F
import ./RandRound.bend as R
import ./RandSide.bend as S

# What the outlets (jars) of a print give is what those of its two parts give, in the order of the outlets.

def got_of(l: X.Shelf) -> +List<+List<Nat>>:
  match l:
    case X.Shelf{got, cells}:
      got

def cells_of(l: X.Shelf) -> +List<G.Cell>:
  match l:
    case X.Shelf{got, cells}:
      cells

def is_jar(r: S.Role) -> Bool:
  match r:
    case S.Making{k}:
      Nat.is_eq(G.name_of(k), 30n)
    case o:
      False{}

def put_if(yes: Bool, x: +List<Nat>, r: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match yes:
    case True{}:
      x <> r
    case False{}:
      r

def head(xs: +List<+List<Nat>>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      x

def drop_if(yes: Bool, xs: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match yes xs:
    case True{} Nil{}:
      Nil{}
    case True{} Con{x, r}:
      r
    case False{} xs:
      xs

def choose(yes: Bool, a: +List<+List<Nat>>, b: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match yes:
    case True{}:
      a
    case False{}:
      b

# ks, js: the roles of the places in the first and in the second part; a, b: what their jars got.
def braid(ks: +List<S.Role>, js: +List<S.Role>, +a: +List<+List<Nat>>, +b: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match ks js:
    case Con{+k, r} Con{+j, s}:
      put_if(is_jar(k) || is_jar(j), head(choose(is_jar(k), a, b)), braid(r, s, drop_if(is_jar(k), a), drop_if(Bool.not(is_jar(k)) && is_jar(j), b)))
    case _ _:
      Nil{}

# ---- One cell ----

def held_in(c: G.Cell) -> +List<Nat>:
  match c:
    case G.Craft{k, held, progress, turn}:
      held
    case o:
      Nil{}

def jar_if(yes: Bool, k: G.Maker, +held: +List<Nat>, progress: U32, turn: Nat) -> G.Cell:
  match yes:
    case True{}:
      G.Craft{k, G.zeros0(List.length(&2, Nat, held)), progress, turn}
    case False{}:
      G.Craft{k, held, progress, turn}

def emptied(c: G.Cell) -> G.Cell:
  match c:
    case G.Craft{+k, held, progress, turn}:
      jar_if(Nat.is_eq(G.name_of(k), 30n), k, held, progress, turn)
    case o:
      o

def seen_got(y: Bool, +held: +List<Nat>, +k: G.Maker, +progress: U32, +turn: Nat, l: X.Shelf) -> {got_of(X.seen(y, held, k, progress, turn, l)) == put_if(y, held, got_of(l)) : +List<+List<Nat>>}:
  match y l:
    case True{} X.Shelf{g, c}:
      {==}
    case False{} X.Shelf{g, c}:
      {==}

def seen_cells(y: Bool, +held: +List<Nat>, +k: G.Maker, +progress: U32, +turn: Nat, l: X.Shelf) -> {cells_of(X.seen(y, held, k, progress, turn, l)) == jar_if(y, k, held, progress, turn) <> cells_of(l) : +List<G.Cell>}:
  match y l:
    case True{} X.Shelf{g, c}:
      {==}
    case False{} X.Shelf{g, c}:
      {==}

def keep_got(+c: G.Cell, l: X.Shelf) -> {got_of(X.keep(c, l)) == got_of(l) : +List<+List<Nat>>}:
  match l:
    case X.Shelf{g, r}:
      {==}

def keep_cells(+c: G.Cell, l: X.Shelf) -> {cells_of(X.keep(c, l)) == c <> cells_of(l) : +List<G.Cell>}:
  match l:
    case X.Shelf{g, r}:
      {==}

def got_next(c: G.Cell, +r: +List<G.Cell>, +s: Bool, +own: +List<Bool>) -> {got_of(X.empty_jars(c <> r)) == put_if(is_jar(S.kind(c, s, own)), held_in(c), got_of(X.empty_jars(r))) : +List<+List<Nat>>}:
  match c:
    case G.Craft{+k, +held, +progress, +turn}:
      seen_got(Nat.is_eq(G.name_of(k), 30n), held, k, progress, turn, X.empty_jars(r))
    case G.Belt{+load, +low, +nap}:
      keep_got(%, X.empty_jars(r))
    case G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      keep_got(%, X.empty_jars(r))
    case G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      keep_got(%, X.empty_jars(r))
    case G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      keep_got(%, X.empty_jars(r))
    case G.Flips{+e0, +n0, +w0, +s0}:
      keep_got(%, X.empty_jars(r))
    case G.Lift{+timer0, +last0, +ps0}:
      keep_got(%, X.empty_jars(r))
    case G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      keep_got(%, X.empty_jars(r))
    case G.Still{}:
      keep_got(%, X.empty_jars(r))

def cells_next(c: G.Cell, +r: +List<G.Cell>) -> {cells_of(X.empty_jars(c <> r)) == emptied(c) <> cells_of(X.empty_jars(r)) : +List<G.Cell>}:
  match c:
    case G.Craft{+k, +held, +progress, +turn}:
      seen_cells(Nat.is_eq(G.name_of(k), 30n), held, k, progress, turn, X.empty_jars(r))
    case G.Belt{+load, +low, +nap}:
      keep_cells(%, X.empty_jars(r))
    case G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      keep_cells(%, X.empty_jars(r))
    case G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      keep_cells(%, X.empty_jars(r))
    case G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      keep_cells(%, X.empty_jars(r))
    case G.Flips{+e0, +n0, +w0, +s0}:
      keep_cells(%, X.empty_jars(r))
    case G.Lift{+timer0, +last0, +ps0}:
      keep_cells(%, X.empty_jars(r))
    case G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      keep_cells(%, X.empty_jars(r))
    case G.Still{}:
      keep_cells(%, X.empty_jars(r))

def jar_kind(y: Bool, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +s: Bool, +own: +List<Bool>) -> {S.kind(jar_if(y, k, held, progress, turn), s, own) == S.Making{k} : S.Role}:
  match y:
    case True{}:
      {==}
    case False{}:
      {==}

def emptied_kind(c: G.Cell, +s: Bool, +own: +List<Bool>) -> {S.kind(emptied(c), s, own) == S.kind(c, s, own) : S.Role}:
  match c:
    case G.Craft{+k, +held, +progress, +turn}:
      jar_kind(Nat.is_eq(G.name_of(k), 30n), k, held, progress, turn, s, own)
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+held0, +from0, +gate0, +age0, +turns0}:
      {==}
    case G.Lanes{+seen0, +e0, +n0, +w0, +s0}:
      {==}
    case G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}:
      {==}
    case G.Flips{+e0, +n0, +w0, +s0}:
      {==}
    case G.Lift{+timer0, +last0, +ps0}:
      {==}
    case G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}:
      {==}
    case G.Still{}:
      {==}

# ---- All cells ----

def jars_kinds(cs: +List<G.Cell>, +s: Bool, +own: +List<Bool>) -> {S.kinds(cells_of(X.empty_jars(cs)), s, own) == S.kinds(cs, s, own) : +List<S.Role>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      %Equal.sym(+List<G.Cell>, cells_of(X.empty_jars(c <> r)), emptied(c) <> cells_of(X.empty_jars(r)), cells_next(c, r)) : {S.kinds(_, s, own) == S.kinds(c <> r, s, own) : +List<S.Role>}
      %Equal.sym(S.Role, S.kind(emptied(c), s, own), S.kind(c, s, own), emptied_kind(c, s, own)) : {_ <> S.kinds(cells_of(X.empty_jars(r)), s, own) == S.kinds(c <> r, s, own) : +List<S.Role>}
      %Equal.sym(+List<S.Role>, S.kinds(cells_of(X.empty_jars(r)), s, own), S.kinds(r, s, own), jars_kinds(r, s, own)) : {S.kind(c, s, own) <> _ == S.kinds(c <> r, s, own) : +List<S.Role>}
      {==}

def pick_emptied(y: Bool, a: G.Cell, b: G.Cell) -> {emptied(S.pick(y, a, b)) == S.pick(y, emptied(a), emptied(b)) : G.Cell}:
  match y:
    case True{}:
      {==}
    case False{}:
      {==}

def first_jar(xs: +List<G.Cell>) -> {S.first(cells_of(X.empty_jars(xs))) == emptied(S.first(xs)) : G.Cell}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(+List<G.Cell>, cells_of(X.empty_jars(x <> r)), emptied(x) <> cells_of(X.empty_jars(r)), cells_next(x, r)) : {S.first(_) == emptied(x) : G.Cell}
      {==}

def after_jar(xs: +List<G.Cell>) -> {S.after(cells_of(X.empty_jars(xs))) == cells_of(X.empty_jars(S.after(xs))) : +List<G.Cell>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(+List<G.Cell>, cells_of(X.empty_jars(x <> r)), emptied(x) <> cells_of(X.empty_jars(r)), cells_next(x, r)) : {S.after(_) == cells_of(X.empty_jars(r)) : +List<G.Cell>}
      {==}

def jars_glue(+s: Bool, cs: +List<G.Cell>, +own: +List<Bool>, +xs: +List<G.Cell>) -> {cells_of(X.empty_jars(S.glue(s, cs, own, xs))) == S.glue(s, cells_of(X.empty_jars(cs)), own, cells_of(X.empty_jars(xs))) : +List<G.Cell>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +y = S.on(s, own, 0n)
      +g = S.glue(s, r, S.rest(own), S.after(xs))
      %Equal.sym(+List<G.Cell>, cells_of(X.empty_jars(S.pick(y, c, S.first(xs)) <> g)), emptied(S.pick(y, c, S.first(xs))) <> cells_of(X.empty_jars(g)), cells_next(S.pick(y, c, S.first(xs)), g)) :
        {_ == S.glue(s, cells_of(X.empty_jars(c <> r)), own, cells_of(X.empty_jars(xs))) : +List<G.Cell>}
      %Equal.sym(+List<G.Cell>, cells_of(X.empty_jars(c <> r)), emptied(c) <> cells_of(X.empty_jars(r)), cells_next(c, r)) :
        {emptied(S.pick(y, c, S.first(xs))) <> cells_of(X.empty_jars(g)) == S.glue(s, _, own, cells_of(X.empty_jars(xs))) : +List<G.Cell>}
      %Equal.sym(G.Cell, S.first(cells_of(X.empty_jars(xs))), emptied(S.first(xs)), first_jar(xs)) :
        {emptied(S.pick(y, c, S.first(xs))) <> cells_of(X.empty_jars(g)) == S.pick(y, emptied(c), _) <> S.glue(s, cells_of(X.empty_jars(r)), S.rest(own), S.after(cells_of(X.empty_jars(xs)))) : +List<G.Cell>}
      %Equal.sym(+List<G.Cell>, S.after(cells_of(X.empty_jars(xs))), cells_of(X.empty_jars(S.after(xs))), after_jar(xs)) :
        {emptied(S.pick(y, c, S.first(xs))) <> cells_of(X.empty_jars(g)) == S.pick(y, emptied(c), emptied(S.first(xs))) <> S.glue(s, cells_of(X.empty_jars(r)), S.rest(own), _) : +List<G.Cell>}
      %pick_emptied(y, c, S.first(xs)) : {emptied(S.pick(y, c, S.first(xs))) <> cells_of(X.empty_jars(g)) == _ <> S.glue(s, cells_of(X.empty_jars(r)), S.rest(own), cells_of(X.empty_jars(S.after(xs)))) : +List<G.Cell>}
      %jars_glue(s, r, S.rest(own), S.after(xs)) : {emptied(S.pick(y, c, S.first(xs))) <> cells_of(X.empty_jars(g)) == emptied(S.pick(y, c, S.first(xs))) <> _ : +List<G.Cell>}
      {==}

# ---- What they got ----

def one_first(b: Bool, +h: +List<Nat>, +r: +List<S.Role>, +s: +List<S.Role>, +a: +List<+List<Nat>>, +g: +List<+List<Nat>>) ->
    {put_if(b, h, braid(r, s, a, g)) == put_if(b || False{}, head(choose(b, put_if(b, h, a), g)), braid(r, s, drop_if(b, put_if(b, h, a)), drop_if(Bool.not(b) && False{}, g))) : +List<+List<Nat>>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def one_second(b: Bool, +h: +List<Nat>, +r: +List<S.Role>, +s: +List<S.Role>, +a: +List<+List<Nat>>, +g: +List<+List<Nat>>) ->
    {put_if(b, h, braid(r, s, a, g)) == put_if(b, head(put_if(b, h, g)), braid(r, s, a, drop_if(b, put_if(b, h, g)))) : +List<+List<Nat>>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def got(cs: +List<G.Cell>) -> +List<+List<Nat>>:
  got_of(X.empty_jars(cs))

def one_place(y: Bool, +z: Bool, +c: G.Cell, +d: G.Cell, +x: +List<G.Cell>, +a: +List<G.Cell>, +b: +List<G.Cell>, +o: +List<Bool>, e: {z == Bool.not(y) : Bool},
  h: {got(x) == braid(S.kinds(a, True{}, o), S.kinds(b, False{}, o), got(a), got(b)) : +List<+List<Nat>>}) ->
    {got(S.pick(y, c, d) <> x) == braid(S.kinds(S.pick(y, c, G.Still{}) <> a, True{}, o), S.kinds(S.pick(z, d, G.Still{}) <> b, False{}, o), got(S.pick(y, c, G.Still{}) <> a), got(S.pick(z, d, G.Still{}) <> b)) : +List<+List<Nat>>}:
  match y:
    case True{}:
      +r = S.kinds(a, True{}, o)
      +s = S.kinds(b, False{}, o)
      %Equal.sym(Bool, z, False{}, e) : {got(c <> x) == braid(S.kinds(c <> a, True{}, o), S.kinds(S.pick(_, d, G.Still{}) <> b, False{}, o), got(c <> a), got(S.pick(_, d, G.Still{}) <> b)) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(c <> x), put_if(is_jar(S.kind(c, True{}, o)), held_in(c), got(x)), got_next(c, x, True{}, o)) : {_ == braid(S.kinds(c <> a, True{}, o), S.Quiet{} <> s, got(c <> a), got(G.Still{} <> b)) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(c <> a), put_if(is_jar(S.kind(c, True{}, o)), held_in(c), got(a)), got_next(c, a, True{}, o)) :
        {put_if(is_jar(S.kind(c, True{}, o)), held_in(c), got(x)) == braid(S.kinds(c <> a, True{}, o), S.Quiet{} <> s, _, got(G.Still{} <> b)) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(G.Still{} <> b), got(b), keep_got(G.Still{}, X.empty_jars(b))) :
        {put_if(is_jar(S.kind(c, True{}, o)), held_in(c), got(x)) == braid(S.kinds(c <> a, True{}, o), S.Quiet{} <> s, put_if(is_jar(S.kind(c, True{}, o)), held_in(c), got(a)), _) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(x), braid(r, s, got(a), got(b)), h) :
        {put_if(is_jar(S.kind(c, True{}, o)), held_in(c), _) == braid(S.kinds(c <> a, True{}, o), S.Quiet{} <> s, put_if(is_jar(S.kind(c, True{}, o)), held_in(c), got(a)), got(b)) : +List<+List<Nat>>}
      one_first(is_jar(S.kind(c, True{}, o)), held_in(c), r, s, got(a), got(b))
    case False{}:
      +r = S.kinds(a, True{}, o)
      +s = S.kinds(b, False{}, o)
      %Equal.sym(Bool, z, True{}, e) : {got(d <> x) == braid(S.Quiet{} <> r, S.kinds(S.pick(_, d, G.Still{}) <> b, False{}, o), got(G.Still{} <> a), got(S.pick(_, d, G.Still{}) <> b)) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(d <> x), put_if(is_jar(S.kind(d, False{}, o)), held_in(d), got(x)), got_next(d, x, False{}, o)) : {_ == braid(S.Quiet{} <> r, S.kinds(d <> b, False{}, o), got(G.Still{} <> a), got(d <> b)) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(d <> b), put_if(is_jar(S.kind(d, False{}, o)), held_in(d), got(b)), got_next(d, b, False{}, o)) :
        {put_if(is_jar(S.kind(d, False{}, o)), held_in(d), got(x)) == braid(S.Quiet{} <> r, S.kinds(d <> b, False{}, o), got(G.Still{} <> a), _) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(G.Still{} <> a), got(a), keep_got(G.Still{}, X.empty_jars(a))) :
        {put_if(is_jar(S.kind(d, False{}, o)), held_in(d), got(x)) == braid(S.Quiet{} <> r, S.kinds(d <> b, False{}, o), _, put_if(is_jar(S.kind(d, False{}, o)), held_in(d), got(b))) : +List<+List<Nat>>}
      %Equal.sym(+List<+List<Nat>>, got(x), braid(r, s, got(a), got(b)), h) :
        {put_if(is_jar(S.kind(d, False{}, o)), held_in(d), _) == braid(S.Quiet{} <> r, S.kinds(d <> b, False{}, o), got(a), put_if(is_jar(S.kind(d, False{}, o)), held_in(d), got(b))) : +List<+List<Nat>>}
      one_second(is_jar(S.kind(d, False{}, o)), held_in(d), r, s, got(a), got(b))

# a and b: the cells of the two parts, own: the part of each place.
def got_both(a: +List<G.Cell>, +own: +List<Bool>, b: +List<G.Cell>, +o: +List<Bool>, h: F.Yes(R.same_long(S.kinds(a, True{}, o), S.kinds(b, False{}, o)))) ->
    {got(S.glue(True{}, a, own, b)) == braid(S.kinds(S.glue(True{}, a, own, Nil{}), True{}, o), S.kinds(S.glue(False{}, b, own, Nil{}), False{}, o), got(S.glue(True{}, a, own, Nil{})), got(S.glue(False{}, b, own, Nil{}))) : +List<+List<Nat>>}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, q}:
      Empty.absurd({got(Nil{}) == braid(Nil{}, S.kinds(S.glue(False{}, y <> q, own, Nil{}), False{}, o), got(Nil{}), got(S.glue(False{}, y <> q, own, Nil{}))) : +List<+List<Nat>>}, M.clash(h))
    case Con{x, r} Nil{}:
      Empty.absurd({got(S.glue(True{}, x <> r, own, Nil{})) == braid(S.kinds(S.glue(True{}, x <> r, own, Nil{}), True{}, o), Nil{}, got(S.glue(True{}, x <> r, own, Nil{})), got(Nil{})) : +List<+List<Nat>>}, M.clash(h))
    case Con{+x, +r} Con{+y, +q}:
      one_place(S.on(True{}, own, 0n), S.on(False{}, own, 0n), x, y, S.glue(True{}, r, S.rest(own), q), S.glue(True{}, r, S.rest(own), Nil{}), S.glue(False{}, q, S.rest(own), Nil{}), o, S.on_not(True{}, own, 0n), got_both(r, S.rest(own), q, o, h))
