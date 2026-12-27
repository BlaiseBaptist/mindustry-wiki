import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Finite.bend as F
import ../Generate.bend as G

# Exact search over all layouts in a w by h rectangle at one exact cost.
#
# The cells are walked row by row from the lower left. Each cell stays empty or
# anchors one tile, so a set of tiles is visited once, in canonical order. The
# walk itself (`run`) carries no refutation. `complete` proves afterwards that
# an empty result excludes every layout, so a miss costs no memory.
#
# Start at canonical or canonical_cut. Then every_order (all tile orders, no
# hypothesis), ordered, every_link or every_layout (each names in `stable` what
# must not change service). A search says nothing about layouts that are not
# Legal: the importer must show that a valid layout has every footprint in the
# rectangle, no two overlapping, and `total` equal to its cost.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Layouts
# -------

# A cell and a link target are both a position, so both are a Game.Link.
def at(t: Game.Tile) -> Game.Link:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      Game.Link{x, y}

def price(t: Game.Tile) -> Nat:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      Game.cost(b)

def total(ts: +List<Game.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case t <> r:
      Nat.add(price(t), total(r))

def inside(+w: Nat, +h: Nat, +t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{+b, x, y, r, ls}:
      Bool.and(Nat.is_le(Nat.add(x, Game.size(b)), w), Nat.is_le(Nat.add(y, Game.size(b)), h))

# Whether [p, p + s) and [q, q + r) share a coordinate, for positive s and r.
def crosses(+p: Nat, s: Nat, +q: Nat, r: Nat) -> Bool:
  Bool.and(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)))

def clear(+t: Game.Tile, +u: Game.Tile) -> Bool:
  match t u:
    case Game.Tile{+b, x, y, r, ls} Game.Tile{+c, i, j, o, ms}:
      Bool.not(Bool.and(crosses(x, Game.size(b), i, Game.size(c)),
        crosses(y, Game.size(b), j, Game.size(c))))

# t overlaps no tile of us.
def free(+us: +List<Game.Tile>, +t: Game.Tile) -> Bool:
  match us:
    case Nil{}:
      True{}
    case u <> r:
      Bool.and(clear(t, u), free(r, t))

def insides(+ts: +List<Game.Tile>, +w: Nat, +h: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> r:
      Bool.and(inside(w, h, t), insides(r, w, h))

def packed(+ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> +r:
      Bool.and(free(r, t), packed(r))

# In bounds, no overlap, exact cost. Says nothing about order or links.
def Legal(+w: Nat, +h: Nat, +c: Nat, +ts: +List<Game.Tile>) -> Data:
  F.Both(Yes(insides(ts, w, h)), F.Both(Yes(packed(ts)), {total(ts) == c : Nat}))

def Each(R: Game.Tile -> Type, +ts: +List<Game.Tile>) -> Type:
  match ts:
    case Nil{}:
      Unit
    case t <> r:
      R(t) & Each(R, r)

# The link lists a block may carry: us for a node, only [] for the others.
def sockets(b: Game.Block, us: +List<+List<Game.Link>>) -> +List<+List<Game.Link>>:
  match b:
    case Game.Smelter{}:
      [Nil{}]
    case Game.Conveyor{}:
      [Nil{}]
    case Game.Titanium{}:
      [Nil{}]
    case Game.Node{}:
      us

def Wired(+us: +List<+List<Game.Link>>, +t: Game.Tile) -> Type:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      F.In(+List<Game.Link>, ls, sockets(b, us))

def Wires(+us: +List<+List<Game.Link>>, +ts: +List<Game.Tile>) -> Type:
  Each(t => Wired(us, t), ts)

# The scan order: rows upward, each from left to right.
def spot(u: Unit, p: F.Both(Nat, Nat)) -> Game.Link:
  (y, x) = p
  Game.Link{x, y}

def cells(+w: Nat, +h: Nat) -> +List<Game.Link>:
  F.map(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~spot, Unit{},
    F.pairs(Nat, Nat, F.below(h), F.below(w)))

# The anchors of ts are a subsequence of cs.
def Scan(+cs: +List<Game.Link>, +ts: +List<Game.Tile>) -> Type:
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          Unit
        case t <> r:
          Empty
    case c <> more:
      match ts:
        case Nil{}:
          Scan(more, Nil{})
        case t <> r:
          Scan(more, t <> r) | ({at(t) == c : Game.Link} & Scan(more, r))

# What the search covers.
def Canon(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +c: Nat, +ts: +List<Game.Tile>) -> Type:
  Scan(cells(w, h), ts) & Wires(us, ts) & Legal(w, h, c, ts)

# The walk
# --------

def allowed(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, +t: Game.Tile) -> Bool:
  Bool.and(inside(w, h, t), Bool.and(Nat.is_le(price(t), rem), free(placed, t)))

def turns(+b: Game.Block, +x: Nat, +y: Nat, +lss: +List<+List<Game.Link>>) -> +List<Game.Tile>:
  match lss:
    case Nil{}:
      Nil{}
    case +ls <> r:
      Game.Tile{b, x, y, Game.East{}, ls} <> Game.Tile{b, x, y, Game.North{}, ls} <>
        Game.Tile{b, x, y, Game.West{}, ls} <> Game.Tile{b, x, y, Game.South{}, ls} <>
        turns(b, x, y, r)

def offer(open: Bool, +b: Game.Block, +x: Nat, +y: Nat, +us: +List<+List<Game.Link>>) ->
    +List<Game.Tile>:
  match open:
    case False{}:
      Nil{}
    case True{}:
      turns(b, x, y, sockets(b, us))

# Whether a tile may stand here does not depend on its rotation or links.
def plain(b: Game.Block, x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{b, x, y, Game.East{}, Nil{}}

def offers(+bs: +List<Game.Block>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat, +x: Nat, +y: Nat) -> +List<Game.Tile>:
  match bs:
    case Nil{}:
      Nil{}
    case +b <> r:
      List.append(&2, Game.Tile, offer(allowed(w, h, placed, rem, plain(b, x, y)), b, x, y, us),
        offers(r, w, h, us, placed, rem, x, y))

def blocks() -> +List<Game.Block>:
  [Game.Smelter{}, Game.Conveyor{}, Game.Titanium{}, Game.Node{}]

def menu(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  +c: Game.Link) -> +List<Game.Tile>:
  match c:
    case Game.Link{x, y}:
      offers(blocks(), w, h, us, placed, rem, x, y)

# The tiles to try at the first of the remaining cells.
def start(+cs: +List<Game.Link>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat) -> +List<Game.Tile>:
  match cs:
    case Nil{}:
      Nil{}
    case c <> more:
      menu(w, h, us, placed, rem, c)

# The dearest unit block, from whether 8, 3 and 1 items are affordable.
def unit_peak(node: Bool, titanium: Bool, conveyor: Bool) -> Nat:
  match node titanium conveyor:
    case True{} _ _:
      Game.cost(Game.Node{})
    case False{} True{} _:
      Game.cost(Game.Titanium{})
    case False{} False{} True{}:
      Game.cost(Game.Conveyor{})
    case False{} False{} False{}:
      0n

def peak(smelter: Bool, unit: Bool, +rem: Nat) -> Nat:
  match smelter unit:
    case True{} _:
      Game.cost(Game.Smelter{})
    case False{} True{}:
      unit_peak(Nat.is_le(8n, rem), Nat.is_le(3n, rem), Nat.is_le(1n, rem))
    case False{} False{}:
      0n

# The most that one tile anchored at c can cost.
def top(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, c: Game.Link) -> Nat:
  match c:
    case Game.Link{+x, +y}:
      peak(allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y)),
        free(placed, plain(Game.Node{}, x, y)), rem)

def room(cs: +List<Game.Link>, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat) -> Nat:
  match cs:
    case Nil{}:
      0n
    case c <> more:
      Nat.add(top(w, h, placed, rem, c), room(more, w, h, placed, rem))

# The remaining cost must fit in the remaining cells.
def full(+cs: +List<Game.Link>, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat) -> Bool:
  Bool.not(Nat.is_le(rem, room(cs, w, h, placed, rem)))

# ts completes a walk that has placed `placed` and still has cs to visit.
def Fit(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  +c: Game.Link, +t: Game.Tile) -> Type:
  {at(t) == c : Game.Link} & Yes(allowed(w, h, placed, rem, t)) & Wired(us, t)

def Rest(+cs: +List<Game.Link>, +ts: +List<Game.Tile>, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat) -> Type:
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          Yes(Nat.is_eq(rem, 0n))
        case t <> r:
          Empty
    case c <> more:
      match ts:
        case Nil{}:
          Rest(more, Nil{}, w, h, us, placed, rem)
        case t <> r:
          Rest(more, t <> r, w, h, us, placed, rem) |
            (Fit(w, h, us, placed, rem, c, t) &
              Rest(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t))))

# The same, but only the tiles in todo are left to try at the first cell.
def Goal(+cs: +List<Game.Link>, +todo: +List<Game.Tile>, +ts: +List<Game.Tile>, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat) -> Type:
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          Yes(Nat.is_eq(rem, 0n))
        case t <> r:
          Empty
    case c <> more:
      match ts:
        case Nil{}:
          Rest(more, Nil{}, w, h, us, placed, rem)
        case t <> r:
          Rest(more, t <> r, w, h, us, placed, rem) |
            (F.In(Game.Tile, t, todo) &
              Rest(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t))))

# The menu is exact
# -----------------

def in_blocks(b: Game.Block) -> F.In(Game.Block, b, blocks()):
  match b:
    case Game.Smelter{}:
      Inl{{==}}
    case Game.Conveyor{}:
      Inr{Inl{{==}}}
    case Game.Titanium{}:
      Inr{Inr{Inl{{==}}}}
    case Game.Node{}:
      Inr{Inr{Inr{Inl{{==}}}}}

def clear_plain(-b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot, -ls: +List<Game.Link>,
  u: Game.Tile) -> {clear(plain(b, x, y), u) == clear(Game.Tile{b, x, y, r, ls}, u) : Bool}:
  match u:
    case Game.Tile{c, i, j, o, ms}:
      {==}

def free_plain(us: +List<Game.Tile>, -b: Game.Block, -x: Nat, -y: Nat, -r: Game.Rot,
  -ls: +List<Game.Link>) ->
    {free(us, plain(b, x, y)) == free(us, Game.Tile{b, x, y, r, ls}) : Bool}:
  match us:
    case Nil{}:
      {==}
    case +u <> v:
      %clear_plain(b, x, y, r, ls, u) :
        {Bool.and(clear(plain(b, x, y), u), free(v, plain(b, x, y))) ==
          Bool.and(_, free(v, Game.Tile{b, x, y, r, ls})) : Bool}
      %free_plain(v, b, x, y, r, ls) :
        {Bool.and(clear(plain(b, x, y), u), free(v, plain(b, x, y))) ==
          Bool.and(clear(plain(b, x, y), u), _) : Bool}
      {==}

def allowed_plain(-w: Nat, -h: Nat, placed: +List<Game.Tile>, -rem: Nat, -b: Game.Block, -x: Nat,
  -y: Nat, -r: Game.Rot, -ls: +List<Game.Link>) ->
    {allowed(w, h, placed, rem, plain(b, x, y)) ==
      allowed(w, h, placed, rem, Game.Tile{b, x, y, r, ls}) : Bool}:
  Equal.cong(Bool, Bool,
    z => Bool.and(inside(w, h, plain(b, x, y)), Bool.and(Nat.is_le(Game.cost(b), rem), z)),
    free(placed, plain(b, x, y)), free(placed, Game.Tile{b, x, y, r, ls}),
    free_plain(placed, b, x, y, r, ls))

def in_turn(-b: Game.Block, -x: Nat, -y: Nat, r: Game.Rot, -ls: +List<Game.Link>,
  -q: +List<+List<Game.Link>>) ->
    F.In(Game.Tile, Game.Tile{b, x, y, r, ls}, turns(b, x, y, ls <> q)):
  match r:
    case Game.East{}:
      Inl{{==}}
    case Game.North{}:
      Inr{Inl{{==}}}
    case Game.West{}:
      Inr{Inr{Inl{{==}}}}
    case Game.South{}:
      Inr{Inr{Inr{Inl{{==}}}}}

def in_turns(-b: Game.Block, -x: Nat, -y: Nat, r: Game.Rot, -ls: +List<Game.Link>,
  lss: +List<+List<Game.Link>>, m: F.In(+List<Game.Link>, ls, lss)) ->
    F.In(Game.Tile, Game.Tile{b, x, y, r, ls}, turns(b, x, y, lss)):
  match lss:
    case Nil{}:
      match m:
    case l <> q:
      match m:
        case Inl{e}:
          %e : F.In(Game.Tile, Game.Tile{b, x, y, r, _}, turns(b, x, y, l <> q))
          in_turn(b, x, y, r, l, q)
        case Inr{n}:
          Inr{Inr{Inr{Inr{in_turns(b, x, y, r, ls, q, n)}}}}

def in_offers(bs: +List<Game.Block>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat, +b: Game.Block, +x: Nat, +y: Nat, -t: Game.Tile,
  m: F.In(Game.Block, b, bs), ok: Yes(allowed(w, h, placed, rem, plain(b, x, y))),
  here: F.In(Game.Tile, t, turns(b, x, y, sockets(b, us)))) ->
    F.In(Game.Tile, t, offers(bs, w, h, us, placed, rem, x, y)):
  match bs:
    case Nil{}:
      match m:
    case +c <> r:
      match m:
        case Inl{e}:
          F.in_left(Game.Tile, t,
            offer(allowed(w, h, placed, rem, plain(c, x, y)), c, x, y, us),
            offers(r, w, h, us, placed, rem, x, y),
            %Equal.sym(Game.Block, c, b, e) : F.In(Game.Tile, t,
              offer(allowed(w, h, placed, rem, plain(_, x, y)), _, x, y, us))
            %Equal.sym(Bool, allowed(w, h, placed, rem, plain(b, x, y)), True{}, ok) :
              F.In(Game.Tile, t, offer(_, b, x, y, us))
            here)
        case Inr{n}:
          F.in_right(Game.Tile, t,
            offer(allowed(w, h, placed, rem, plain(c, x, y)), c, x, y, us),
            offers(r, w, h, us, placed, rem, x, y),
            in_offers(r, w, h, us, placed, rem, b, x, y, t, n, ok, here))

def in_menu(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  -c: Game.Link, t: Game.Tile, f: Fit(w, h, us, placed, rem, c, t)) ->
    F.In(Game.Tile, t, menu(w, h, us, placed, rem, c)):
  match t:
    case Game.Tile{+b, +x, +y, r, ls}:
      (e, ok, m) = f
      %e : F.In(Game.Tile, Game.Tile{b, x, y, r, ls}, menu(w, h, us, placed, rem, _))
      in_offers(blocks(), w, h, us, placed, rem, b, x, y, Game.Tile{b, x, y, r, ls}, in_blocks(b),
        Equal.trans(Bool, allowed(w, h, placed, rem, plain(b, x, y)),
          allowed(w, h, placed, rem, Game.Tile{b, x, y, r, ls}), True{},
          allowed_plain(w, h, placed, rem, b, x, y, r, ls), ok),
        in_turns(b, x, y, r, ls, sockets(b, us), m))

def Turn(b: Game.Block, x: Nat, y: Nat, lss: +List<+List<Game.Link>>, t: Game.Tile) -> Type:
  &r:Game.Rot -> &ls:+List<Game.Link> ->
    {Game.Tile{b, x, y, r, ls} == t : Game.Tile} & F.In(+List<Game.Link>, ls, lss)

def turn_later(-b: Game.Block, -x: Nat, -y: Nat, -l: +List<Game.Link>,
  -q: +List<+List<Game.Link>>, -t: Game.Tile, s: Turn(b, x, y, q, t)) ->
    Turn(b, x, y, l <> q, t):
  (r, ls, e, m) = s
  (r, ls, e, Inr{m})

def turns_in(-b: Game.Block, -x: Nat, -y: Nat, lss: +List<+List<Game.Link>>, -t: Game.Tile,
  m: F.In(Game.Tile, t, turns(b, x, y, lss))) -> Turn(b, x, y, lss, t):
  match lss:
    case Nil{}:
      match m:
    case l <> q:
      match m:
        case Inl{e}:
          (Game.East{}, l, e, Inl{{==}})
        case Inr{Inl{e}}:
          (Game.North{}, l, e, Inl{{==}})
        case Inr{Inr{Inl{e}}}:
          (Game.West{}, l, e, Inl{{==}})
        case Inr{Inr{Inr{Inl{e}}}}:
          (Game.South{}, l, e, Inl{{==}})
        case Inr{Inr{Inr{Inr{n}}}}:
          turn_later(b, x, y, l, q, t, turns_in(b, x, y, q, t, n))

def Offered(w: Nat, h: Nat, us: +List<+List<Game.Link>>, placed: +List<Game.Tile>, rem: Nat,
  +x: Nat, +y: Nat, t: Game.Tile) -> Type:
  &b:Game.Block -> Yes(allowed(w, h, placed, rem, plain(b, x, y))) &
    Turn(b, x, y, sockets(b, us), t)

def offer_in(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  +b: Game.Block, +x: Nat, +y: Nat, -t: Game.Tile, open: Bool,
  e: {allowed(w, h, placed, rem, plain(b, x, y)) == open : Bool},
  m: F.In(Game.Tile, t, offer(open, b, x, y, us))) -> Offered(w, h, us, placed, rem, x, y, t):
  match open:
    case False{}:
      match m:
    case True{}:
      (b, e, turns_in(b, x, y, sockets(b, us), t, m))

def offered_or(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>,
  +rem: Nat, +x: Nat, +y: Nat, -t: Game.Tile, +b: Game.Block, -rest: +List<Game.Tile>,
  open: Bool, e: {allowed(w, h, placed, rem, plain(b, x, y)) == open : Bool},
  m: F.In(Game.Tile, t, offer(open, b, x, y, us)) | F.In(Game.Tile, t, rest),
  more: F.In(Game.Tile, t, rest) -> Offered(w, h, us, placed, rem, x, y, t)) ->
    Offered(w, h, us, placed, rem, x, y, t):
  match m:
    case Inl{l}:
      offer_in(w, h, us, placed, rem, b, x, y, t, open, e, l)
    case Inr{r}:
      more(r)

def offers_in(bs: +List<Game.Block>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat, +x: Nat, +y: Nat, -t: Game.Tile,
  m: F.In(Game.Tile, t, offers(bs, w, h, us, placed, rem, x, y))) ->
    Offered(w, h, us, placed, rem, x, y, t):
  match bs:
    case Nil{}:
      match m:
    case +b <> r:
      offered_or(w, h, us, placed, rem, x, y, t, b, offers(r, w, h, us, placed, rem, x, y),
        allowed(w, h, placed, rem, plain(b, x, y)), {==},
        F.in_append(Game.Tile, t,
          offer(allowed(w, h, placed, rem, plain(b, x, y)), b, x, y, us),
          offers(r, w, h, us, placed, rem, x, y), m),
        n => offers_in(r, w, h, us, placed, rem, x, y, t, n))

def offered_fit(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>,
  +rem: Nat, +x: Nat, +y: Nat, -t: Game.Tile, o: Offered(w, h, us, placed, rem, x, y, t)) ->
    Fit(w, h, us, placed, rem, Game.Link{x, y}, t):
  (b, ok, r, ls, e, m) = o
  %e : Fit(w, h, us, placed, rem, Game.Link{x, y}, _)
  ({==},
   Equal.trans(Bool, allowed(w, h, placed, rem, Game.Tile{b, x, y, r, ls}),
     allowed(w, h, placed, rem, plain(b, x, y)), True{},
     Equal.sym(Bool, allowed(w, h, placed, rem, plain(b, x, y)),
       allowed(w, h, placed, rem, Game.Tile{b, x, y, r, ls}),
       allowed_plain(w, h, placed, rem, b, x, y, r, ls)), ok),
   m)

def menu_in(+w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  c: Game.Link, -t: Game.Tile, m: F.In(Game.Tile, t, menu(w, h, us, placed, rem, c))) ->
    Fit(w, h, us, placed, rem, c, t):
  match c:
    case Game.Link{+x, +y}:
      offered_fit(w, h, us, placed, rem, x, y, t,
        offers_in(blocks(), w, h, us, placed, rem, x, y, t, m))

def to_goal(cs: +List<Game.Link>, ts: +List<Game.Tile>, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  g: Rest(cs, ts, w, h, us, placed, rem)) ->
    Goal(cs, start(cs, w, h, us, placed, rem), ts, w, h, us, placed, rem):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          g
        case t <> r:
          g
    case c <> more:
      match ts:
        case Nil{}:
          g
        case t <> r:
          match g:
            case Inl{s}:
              Inl{s}
            case Inr{p}:
              (f, s) = p
              Inr{(in_menu(w, h, us, placed, rem, c, t, f), s)}

def of_goal(cs: +List<Game.Link>, ts: +List<Game.Tile>, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  g: Goal(cs, start(cs, w, h, us, placed, rem), ts, w, h, us, placed, rem)) ->
    Rest(cs, ts, w, h, us, placed, rem):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          g
        case t <> r:
          g
    case c <> more:
      match ts:
        case Nil{}:
          g
        case t <> r:
          match g:
            case Inl{s}:
              Inl{s}
            case Inr{p}:
              (m, s) = p
              Inr{(menu_in(w, h, us, placed, rem, c, t, m), s)}

# Pruning is sound
# ----------------


def Allowed(w: Nat, h: Nat, placed: +List<Game.Tile>, rem: Nat, +t: Game.Tile) -> Type:
  Yes(inside(w, h, t)) & Yes(Nat.is_le(price(t), rem)) & Yes(free(placed, t))

def allowed_rest(-I: Type, a: Bool, -b: Bool, e: I & Yes(Bool.and(a, b))) -> I & Yes(a) & Yes(b):
  (i, r) = e
  (i, F.and_elim(a, b, r))

def allowed_in(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, +t: Game.Tile,
  e: Yes(allowed(w, h, placed, rem, t))) -> Allowed(w, h, placed, rem, t):
  allowed_rest(Yes(inside(w, h, t)), Nat.is_le(price(t), rem), free(placed, t),
    F.and_elim(inside(w, h, t), Bool.and(Nat.is_le(price(t), rem), free(placed, t)), e))

def and_l(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(a):
  match a:
    case False{}:
      e
    case True{}:
      {==}

def and_r(a: Bool, -b: Bool, e: Yes(Bool.and(a, b))) -> Yes(b):
  match a:
    case False{}:
      Empty.absurd(Yes(b), A.false_true(e))
    case True{}:
      e

def clear_unit(b: Game.Block, one: {Game.size(b) == 1n : Nat}, -x: Nat, -y: Nat, -r: Game.Rot,
  -ls: +List<Game.Link>, u: Game.Tile) ->
    {clear(Game.Tile{b, x, y, r, ls}, u) == clear(plain(Game.Node{}, x, y), u) : Bool}:
  match b u:
    case Game.Smelter{} Game.Tile{c, i, j, o, ms}:
      Empty.absurd({clear(Game.Tile{Game.Smelter{}, x, y, r, ls}, Game.Tile{c, i, j, o, ms}) ==
        clear(plain(Game.Node{}, x, y), Game.Tile{c, i, j, o, ms}) : Bool},
        A.succ_zero(0n, A.succ_inj(1n, 0n, one)))
    case Game.Conveyor{} Game.Tile{c, i, j, o, ms}:
      {==}
    case Game.Titanium{} Game.Tile{c, i, j, o, ms}:
      {==}
    case Game.Node{} Game.Tile{c, i, j, o, ms}:
      {==}

def free_unit(us: +List<Game.Tile>, +b: Game.Block, +one: {Game.size(b) == 1n : Nat}, +x: Nat,
  +y: Nat, +r: Game.Rot, +ls: +List<Game.Link>, +e: Yes(free(us, Game.Tile{b, x, y, r, ls}))) ->
    Yes(free(us, plain(Game.Node{}, x, y))):
  match us:
    case Nil{}:
      {==}
    case +u <> +v:
      F.and_intro(clear(plain(Game.Node{}, x, y), u), free(v, plain(Game.Node{}, x, y)),
        (%clear_unit(b, one, x, y, r, ls, u) : Yes(_);
          and_l(clear(Game.Tile{b, x, y, r, ls}, u), free(v, Game.Tile{b, x, y, r, ls}), e)),
        free_unit(v, b, one, x, y, r, ls,
          and_r(clear(Game.Tile{b, x, y, r, ls}, u), free(v, Game.Tile{b, x, y, r, ls}), e)))

def node_peak(node: Bool, titanium: Bool, conveyor: Bool, e: Yes(node)) ->
    Yes(Nat.is_le(8n, unit_peak(node, titanium, conveyor))):
  match node:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(Nat.is_le(8n, unit_peak(False{}, titanium, conveyor))), A.false_true(e))

def titanium_peak(node: Bool, titanium: Bool, conveyor: Bool, e: Yes(titanium)) ->
    Yes(Nat.is_le(3n, unit_peak(node, titanium, conveyor))):
  match node titanium:
    case True{} _:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, unit_peak(False{}, False{}, conveyor))), A.false_true(e))

def conveyor_peak(node: Bool, titanium: Bool, conveyor: Bool, e: Yes(conveyor)) ->
    Yes(Nat.is_le(1n, unit_peak(node, titanium, conveyor))):
  match node titanium conveyor:
    case True{} _ _:
      {==}
    case False{} True{} _:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(e))

def unit_top(-p: Nat, smelter: Bool, unit: Bool, +rem: Nat, free: Yes(unit),
  dear: Yes(Nat.is_le(p, 55n)),
  le: Yes(Nat.is_le(p, unit_peak(Nat.is_le(8n, rem), Nat.is_le(3n, rem), Nat.is_le(1n, rem))))) ->
    Yes(Nat.is_le(p, peak(smelter, unit, rem))):
  match smelter unit:
    case True{} _:
      dear
    case False{} True{}:
      le
    case False{} False{}:
      Empty.absurd(Yes(Nat.is_le(p, 0n)), A.false_true(free))

def smelter_top(smelter: Bool, -unit: Bool, -rem: Nat, e: Yes(smelter)) ->
    Yes(Nat.is_le(55n, peak(smelter, unit, rem))):
  match smelter:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(Nat.is_le(55n, peak(False{}, unit, rem))), A.false_true(e))

def price_top(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, t: Game.Tile,
  a: Allowed(w, h, placed, rem, t)) -> Yes(Nat.is_le(price(t), top(w, h, placed, rem, at(t)))):
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      match b:
        case Game.Smelter{}:
          (i, le, fr) = a
          smelter_top(allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y)),
            free(placed, plain(Game.Node{}, x, y)), rem,
            Equal.trans(Bool, allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y)),
              allowed(w, h, placed, rem, Game.Tile{Game.Smelter{}, x, y, r, ls}), True{},
              allowed_plain(w, h, placed, rem, Game.Smelter{}, x, y, r, ls),
              F.and_intro(inside(w, h, plain(Game.Smelter{}, x, y)),
                Bool.and(Nat.is_le(55n, rem),
                  free(placed, Game.Tile{Game.Smelter{}, x, y, r, ls})), i,
                F.and_intro(Nat.is_le(55n, rem),
                  free(placed, Game.Tile{Game.Smelter{}, x, y, r, ls}), le, fr))))
        case Game.Conveyor{}:
          (i, le, fr) = a
          unit_top(1n, allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y)),
            free(placed, plain(Game.Node{}, x, y)), rem,
            free_unit(placed, Game.Conveyor{}, {==}, x, y, r, ls, fr), {==},
            conveyor_peak(Nat.is_le(8n, rem), Nat.is_le(3n, rem), Nat.is_le(1n, rem), le))
        case Game.Titanium{}:
          (i, le, fr) = a
          unit_top(3n, allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y)),
            free(placed, plain(Game.Node{}, x, y)), rem,
            free_unit(placed, Game.Titanium{}, {==}, x, y, r, ls, fr), {==},
            titanium_peak(Nat.is_le(8n, rem), Nat.is_le(3n, rem), Nat.is_le(1n, rem), le))
        case Game.Node{}:
          (i, le, fr) = a
          unit_top(8n, allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y)),
            free(placed, plain(Game.Node{}, x, y)), rem,
            free_unit(placed, Game.Node{}, {==}, x, y, r, ls, fr), {==},
            node_peak(Nat.is_le(8n, rem), Nat.is_le(3n, rem), Nat.is_le(1n, rem), le))

def free_older(new: +List<Game.Tile>, -old: +List<Game.Tile>, +t: Game.Tile,
  e: Yes(free(List.append(&2, Game.Tile, new, old), t))) -> Yes(free(old, t)):
  match new:
    case Nil{}:
      e
    case +u <> r:
      free_older(r, old, t, and_r(clear(t, u), free(List.append(&2, Game.Tile, r, old), t), e))

def pay_room(+w: Nat, +h: Nat, +new: +List<Game.Tile>, +old: +List<Game.Tile>, +rem: Nat,
  +cap: Nat, -c: Game.Link, +t: Game.Tile, +rest: Nat, e: {at(t) == c : Game.Link},
  a: Allowed(w, h, List.append(&2, Game.Tile, new, old), rem, t), le: Yes(Nat.is_le(rem, cap)),
  more: Yes(Nat.is_le(Nat.sub(rem, price(t)), rest))) ->
    Yes(Nat.is_le(rem, Nat.add(top(w, h, old, cap, c), rest))):
  (i, +p, q) = a
  %e : Yes(Nat.is_le(rem, Nat.add(top(w, h, old, cap, _), rest)))
  %A.add_sub_of_le(price(t), rem, p) :
    Yes(Nat.is_le(_, Nat.add(top(w, h, old, cap, at(t)), rest)))
  A.add_le_add(price(t), top(w, h, old, cap, at(t)), Nat.sub(rem, price(t)), rest,
    price_top(w, h, old, cap, t,
      (i, A.le_trans(price(t), rem, cap, p, le), free_older(new, old, t, q))), more)

def sub_le(+a: Nat, +b: Nat) -> Yes(Nat.is_le(Nat.sub(a, b), a)):
  match a b:
    case 0n _:
      {==}
    case 1n+p 0n:
      A.le_refl(p)
    case 1n+p 1n+q:
      A.le_trans(Nat.sub(p, q), p, 1n+p, sub_le(p, q), A.le_succ(p))

# The bound of a state also holds for every later state: more tiles are placed
# (new) and less cost is left (at most cap).
def later_room(cs: +List<Game.Link>, ts: +List<Game.Tile>, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +new: +List<Game.Tile>, +old: +List<Game.Tile>, +rem: Nat,
  +cap: Nat, +le: Yes(Nat.is_le(rem, cap)),
  g: Rest(cs, ts, w, h, us, List.append(&2, Game.Tile, new, old), rem)) ->
    Yes(Nat.is_le(rem, room(cs, w, h, old, cap))):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          A.le_of_eq(rem, 0n, A.eq_of_is_eq(rem, 0n, g))
        case t <> r:
          match g:
    case +c <> +more:
      match ts:
        case Nil{}:
          A.le_trans(rem, room(more, w, h, old, cap),
            Nat.add(top(w, h, old, cap, c), room(more, w, h, old, cap)),
            later_room(more, Nil{}, w, h, us, new, old, rem, cap, le, g),
            A.le_add_l(top(w, h, old, cap, c), room(more, w, h, old, cap)))
        case +t <> r:
          match g:
            case Inl{s}:
              A.le_trans(rem, room(more, w, h, old, cap),
                Nat.add(top(w, h, old, cap, c), room(more, w, h, old, cap)),
                later_room(more, t <> r, w, h, us, new, old, rem, cap, le, s),
                A.le_add_l(top(w, h, old, cap, c), room(more, w, h, old, cap)))
            case Inr{((e, ok, m), s)}:
              pay_room(w, h, new, old, rem, cap, c, t, room(more, w, h, old, cap), e,
                allowed_in(w, h, List.append(&2, Game.Tile, new, old), rem, t, ok), le,
                later_room(more, r, w, h, us, t <> new, old, Nat.sub(rem, price(t)), cap,
                  A.le_trans(Nat.sub(rem, price(t)), rem, cap, sub_le(rem, price(t)), le), s))

law rest_room:
  for +cs: +List<Game.Link>
  for +ts: +List<Game.Tile>
  for +w: Nat
  for +h: Nat
  for +us: +List<+List<Game.Link>>
  for +placed: +List<Game.Tile>
  for +rem: Nat
  for g: Rest(cs, ts, w, h, us, placed, rem)
  Yes(Nat.is_le(rem, room(cs, w, h, placed, rem)))

def rest_room(cs, ts, w, h, us, placed, rem, g):
  later_room(cs, ts, w, h, us, Nil{}, placed, rem, rem, A.le_refl(rem), g)

# The search
# ----------

# A caller's extra pruning rule. It sees the walk's state: the cells left, the
# tiles placed (latest first) and the cost left. Cut is what it must prove:
# no completion of a state it cuts satisfies f.
def Cut(-Q: Data, f: Q -> +List<Game.Tile> -> Bool, cut: Q -> Nat -> Nat -> +List<Game.Link> ->
  +List<Game.Tile> -> Nat -> Bool, q: Q, w: Nat, h: Nat, us: +List<+List<Game.Link>>) -> Type:
  @cs:+List<Game.Link> -> @ts:+List<Game.Tile> -> @placed:+List<Game.Tile> -> @rem:Nat ->
    Yes(cut(q, w, h, cs, placed, rem)) -> Rest(cs, ts, w, h, us, placed, rem) ->
    Yes(f(q, F.rejoin(Game.Tile, placed, ts))) -> Empty

def Hit(cs: +List<Game.Link>, todo: +List<Game.Tile>, w: Nat, h: Nat, us: +List<+List<Game.Link>>,
  placed: +List<Game.Tile>, rem: Nat, g: +List<Game.Tile> -> Bool) -> Type:
  &ts:+List<Game.Tile> -> Goal(cs, todo, ts, w, h, us, placed, rem) &
    Yes(g(F.rejoin(Game.Tile, placed, ts)))

# The search found nothing.
def Miss(-T: Type, m: Maybe<T>) -> Data:
  Yes(Maybe.is_none(&1, T, m))

def gate(-T: Type, stop: Bool, more: Unit -> Maybe<T>) -> Maybe<T>:
  match stop:
    case True{}:
      None{}
    case False{}:
      more(Unit{})

def tested(-T: Type, -g: Bool, test: Yes(g) | {g == False{} : Bool}, hit: Yes(g) -> T) -> Maybe<T>:
  match test:
    case Inl{yes}:
      Some{hit(yes)}
    case Inr{no}:
      None{}

def finish(-g: +List<Game.Tile> -> Bool, -todo: +List<Game.Tile>, -w: Nat, -h: Nat,
  -us: +List<+List<Game.Link>>,
  -placed: +List<Game.Tile>, -rem: Nat,
  paid: Yes(Nat.is_eq(rem, 0n)) | {Nat.is_eq(rem, 0n) == False{} : Bool},
  more: Unit -> Yes(g(F.rejoin(Game.Tile, placed, Nil{}))) |
    {g(F.rejoin(Game.Tile, placed, Nil{})) == False{} : Bool}) ->
    Maybe<Hit(Nil{}, todo, w, h, us, placed, rem, g)>:
  match paid:
    case Inl{e}:
      tested(Hit(Nil{}, todo, w, h, us, placed, rem, g), g(F.rejoin(Game.Tile, placed, Nil{})),
        more(Unit{}), yes => (Nil{}, e, yes))
    case Inr{no}:
      None{}

def skip_goal(-c: Game.Link, more: +List<Game.Link>, -todo: +List<Game.Tile>,
  ts: +List<Game.Tile>, -w: Nat, -h: Nat, -us: +List<+List<Game.Link>>,
  -placed: +List<Game.Tile>, -rem: Nat, g: Rest(more, ts, w, h, us, placed, rem)) ->
    Goal(c <> more, todo, ts, w, h, us, placed, rem):
  match ts:
    case Nil{}:
      g
    case t <> r:
      Inl{g}

def skip_hit(-g: +List<Game.Tile> -> Bool, -c: Game.Link, +more: +List<Game.Link>, +w: Nat,
  +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  m: Maybe<Hit(more, start(more, w, h, us, placed, rem), w, h, us, placed, rem, g)>) ->
    Maybe<Hit(c <> more, Nil{}, w, h, us, placed, rem, g)>:
  match m:
    case None{}:
      None{}
    case Some{hit}:
      (+ts, s, yes) = hit
      Some{(ts, skip_goal(c, more, Nil{}, ts, w, h, us, placed, rem,
        of_goal(more, ts, w, h, us, placed, rem, s)), yes)}

def wide_goal(-c: Game.Link, -more: +List<Game.Link>, -t: Game.Tile, -next: +List<Game.Tile>,
  ts: +List<Game.Tile>, -w: Nat, -h: Nat, -us: +List<+List<Game.Link>>,
  -placed: +List<Game.Tile>, -rem: Nat, g: Goal(c <> more, next, ts, w, h, us, placed, rem)) ->
    Goal(c <> more, t <> next, ts, w, h, us, placed, rem):
  match ts:
    case Nil{}:
      g
    case u <> r:
      match g:
        case Inl{s}:
          Inl{s}
        case Inr{p}:
          (m, s) = p
          Inr{(Inr{m}, s)}

def wide_hit(-g: +List<Game.Tile> -> Bool, -c: Game.Link, -more: +List<Game.Link>, -t: Game.Tile,
  -next: +List<Game.Tile>, -w: Nat, -h: Nat, -us: +List<+List<Game.Link>>,
  -placed: +List<Game.Tile>, -rem: Nat,
  m: Maybe<Hit(c <> more, next, w, h, us, placed, rem, g)>) ->
    Maybe<Hit(c <> more, t <> next, w, h, us, placed, rem, g)>:
  match m:
    case None{}:
      None{}
    case Some{hit}:
      (+ts, s, yes) = hit
      Some{(ts, wide_goal(c, more, t, next, ts, w, h, us, placed, rem, s), yes)}

# The next tile runs only on a miss.
def take_hit(-g: +List<Game.Tile> -> Bool, -c: Game.Link, +more: +List<Game.Link>, +t: Game.Tile,
  -next: +List<Game.Tile>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat,
  m: Maybe<Hit(more, start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), w, h, us,
    t <> placed, Nat.sub(rem, price(t)), g)>,
  rest: Unit -> Maybe<Hit(c <> more, next, w, h, us, placed, rem, g)>) ->
    Maybe<Hit(c <> more, t <> next, w, h, us, placed, rem, g)>:
  match m:
    case None{}:
      wide_hit(g, c, more, t, next, w, h, us, placed, rem, rest(Unit{}))
    case Some{hit}:
      (+ts, s, yes) = hit
      Some{(t <> ts, Inr{(Inl{{==}},
        of_goal(more, ts, w, h, us, t <> placed, Nat.sub(rem, price(t)), s))}, yes)}

def dead(~Q: Data, ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  +q: Q, +cs: +List<Game.Link>, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat) -> Bool:
  Bool.or(full(cs, w, h, placed, rem), cut(q, w, h, cs, placed, rem))

def run(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  cs: +List<Game.Link>, todo: +List<Game.Tile>, +q: Q, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat) ->
    Maybe<Hit(cs, todo, w, h, us, placed, rem, ts => f(q, ts))>:
  match cs:
    case Nil{}:
      finish(ts => f(q, ts), todo, w, h, us, placed, rem, F.cases(Nat.is_eq(rem, 0n)),
        u => F.cases(f(q, F.rejoin(Game.Tile, placed, Nil{}))))
    case +c <> +more:
      match todo:
        case Nil{}:
          skip_hit(ts => f(q, ts), c, more, w, h, us, placed, rem,
            gate(Hit(more, start(more, w, h, us, placed, rem), w, h, us, placed, rem,
                ts => f(q, ts)),
              dead(~Q, ~cut, q, more, w, h, placed, rem),
              u => run(~Q, ~f, ~cut, more, start(more, w, h, us, placed, rem), q, w, h, us, placed,
                rem)))
        case +t <> +next:
          take_hit(ts => f(q, ts), c, more, t, next, w, h, us, placed, rem,
            gate(Hit(more, start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), w, h, us,
                t <> placed, Nat.sub(rem, price(t)), ts => f(q, ts)),
              dead(~Q, ~cut, q, more, w, h, t <> placed, Nat.sub(rem, price(t))),
              u => run(~Q, ~f, ~cut, more,
                start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), q, w, h, us,
                t <> placed, Nat.sub(rem, price(t)))),
            u => run(~Q, ~f, ~cut, c <> more, next, q, w, h, us, placed, rem))

# An empty result is a refutation
# -------------------------------

def gate_none(-T: Type, stop: Bool, -more: Unit -> Maybe<T>,
  e: Miss(T, gate(T, stop, more))) ->
    Yes(stop) | Miss(T, more(Unit{})):
  match stop:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{e}

def tested_none(-T: Type, -g: Bool, test: Yes(g) | {g == False{} : Bool}, -hit: Yes(g) -> T,
  e: Miss(T, tested(T, g, test, hit))) -> {g == False{} : Bool}:
  match test:
    case Inl{yes}:
      Empty.absurd({g == False{} : Bool}, A.false_true(e))
    case Inr{no}:
      no

def finish_none(-g: +List<Game.Tile> -> Bool, -todo: +List<Game.Tile>, -w: Nat, -h: Nat,
  -us: +List<+List<Game.Link>>, -placed: +List<Game.Tile>, -rem: Nat,
  paid: Yes(Nat.is_eq(rem, 0n)) | {Nat.is_eq(rem, 0n) == False{} : Bool},
  test: Yes(g(F.rejoin(Game.Tile, placed, Nil{}))) |
    {g(F.rejoin(Game.Tile, placed, Nil{})) == False{} : Bool},
  e: Miss(Hit(Nil{}, todo, w, h, us, placed, rem, g),
    finish(g, todo, w, h, us, placed, rem, paid, u => test)),
  zero: Yes(Nat.is_eq(rem, 0n)), yes: Yes(g(F.rejoin(Game.Tile, placed, Nil{})))) -> Empty:
  match paid:
    case Inl{z}:
      F.clash(g(F.rejoin(Game.Tile, placed, Nil{})),
        tested_none(Hit(Nil{}, todo, w, h, us, placed, rem, g),
          g(F.rejoin(Game.Tile, placed, Nil{})), test, y => (Nil{}, z, y), e), yes)
    case Inr{no}:
      F.clash(Nat.is_eq(rem, 0n), no, zero)

def skip_none(-g: +List<Game.Tile> -> Bool, -c: Game.Link, -more: +List<Game.Link>, -w: Nat,
  -h: Nat, -us: +List<+List<Game.Link>>, -placed: +List<Game.Tile>, -rem: Nat,
  m: Maybe<Hit(more, start(more, w, h, us, placed, rem), w, h, us, placed, rem, g)>,
  e: Miss(Hit(c <> more, Nil{}, w, h, us, placed, rem, g),
    skip_hit(g, c, more, w, h, us, placed, rem, m))) ->
    Miss(Hit(more, start(more, w, h, us, placed, rem), w, h, us, placed, rem, g), m):
  match m:
    case None{}:
      {==}
    case Some{hit}:
      (ts, s, yes) = hit
      e

def wide_none(-g: +List<Game.Tile> -> Bool, -c: Game.Link, -more: +List<Game.Link>,
  -t: Game.Tile, -next: +List<Game.Tile>, -w: Nat, -h: Nat, -us: +List<+List<Game.Link>>,
  -placed: +List<Game.Tile>, -rem: Nat,
  m: Maybe<Hit(c <> more, next, w, h, us, placed, rem, g)>,
  e: Miss(Hit(c <> more, t <> next, w, h, us, placed, rem, g),
    wide_hit(g, c, more, t, next, w, h, us, placed, rem, m))) ->
    Miss(Hit(c <> more, next, w, h, us, placed, rem, g), m):
  match m:
    case None{}:
      {==}
    case Some{hit}:
      (ts, s, yes) = hit
      e

def take_none(-g: +List<Game.Tile> -> Bool, -c: Game.Link, -more: +List<Game.Link>,
  -t: Game.Tile, -next: +List<Game.Tile>, -w: Nat, -h: Nat, -us: +List<+List<Game.Link>>,
  -placed: +List<Game.Tile>, -rem: Nat,
  m: Maybe<Hit(more, start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), w, h, us,
    t <> placed, Nat.sub(rem, price(t)), g)>,
  rest: Unit -> Maybe<Hit(c <> more, next, w, h, us, placed, rem, g)>,
  e: Miss(Hit(c <> more, t <> next, w, h, us, placed, rem, g),
    take_hit(g, c, more, t, next, w, h, us, placed, rem, m, rest))) ->
    Miss(Hit(more, start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), w, h, us,
      t <> placed, Nat.sub(rem, price(t)), g), m) &
    Miss(Hit(c <> more, next, w, h, us, placed, rem, g), rest(Unit{})):
  match m:
    case None{}:
      ({==}, wide_none(g, c, more, t, next, w, h, us, placed, rem, rest(Unit{}), e))
    case Some{hit}:
      (ts, s, yes) = hit
      Empty.absurd(Yes(False{}) &
        Miss(Hit(c <> more, next, w, h, us, placed, rem, g), rest(Unit{})), A.false_true(e))

def pruned(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool, -q: Q,
  +cs: +List<Game.Link>, +ts: +List<Game.Tile>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat, ok: Cut(Q, f, cut, q, w, h, us),
  why: Yes(full(cs, w, h, placed, rem)) | Yes(cut(q, w, h, cs, placed, rem)),
  rest: Rest(cs, ts, w, h, us, placed, rem), yes: Yes(f(q, F.rejoin(Game.Tile, placed, ts)))) ->
    Empty:
  match why:
    case Inl{e}:
      F.clash(Nat.is_le(rem, room(cs, w, h, placed, rem)),
        F.not_elim(Nat.is_le(rem, room(cs, w, h, placed, rem)), e),
        rest_room(cs, ts, w, h, us, placed, rem, rest))
    case Inr{e}:
      ok(cs, ts, placed, rem, e, rest, yes)

def enter(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool, +q: Q,
  +cs: +List<Game.Link>, +ts: +List<Game.Tile>, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat, -N: Type, ok: Cut(Q, f, cut, q, w, h, us),
  s: Yes(dead(~Q, ~cut, q, cs, w, h, placed, rem)) | N,
  rest: Rest(cs, ts, w, h, us, placed, rem), yes: Yes(f(q, F.rejoin(Game.Tile, placed, ts))),
  deeper: Cut(Q, f, cut, q, w, h, us) -> N ->
    Goal(cs, start(cs, w, h, us, placed, rem), ts, w, h, us, placed, rem) ->
    Yes(f(q, F.rejoin(Game.Tile, placed, ts))) -> Empty) -> Empty:
  match s:
    case Inl{e}:
      pruned(~Q, ~f, ~cut, q, cs, ts, w, h, us, placed, rem, ok,
        F.or_elim(full(cs, w, h, placed, rem), cut(q, w, h, cs, placed, rem), e), rest, yes)
    case Inr{n}:
      deeper(ok, n, to_goal(cs, ts, w, h, us, placed, rem, rest), yes)

def only_rest(-c: Game.Link, -more: +List<Game.Link>, ts: +List<Game.Tile>, -w: Nat, -h: Nat,
  -us: +List<+List<Game.Link>>, -placed: +List<Game.Tile>, -rem: Nat,
  g: Goal(c <> more, Nil{}, ts, w, h, us, placed, rem)) -> Rest(more, ts, w, h, us, placed, rem):
  match ts:
    case Nil{}:
      g
    case t <> r:
      match g:
        case Inl{s}:
          s
        case Inr{p}:
          (m, s) = p
          Empty.absurd(Rest(more, t <> r, w, h, us, placed, rem), m)

def Misses(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  +cs: +List<Game.Link>, +todo: +List<Game.Tile>, +q: Q, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat) -> Type:
  Miss(Hit(cs, todo, w, h, us, placed, rem, ts => f(q, ts)),
    run(~Q, ~f, ~cut, cs, todo, q, w, h, us, placed, rem))

# What run does at the next cell, by definition.
def onward(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  +cs: +List<Game.Link>, +q: Q, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat) ->
    Maybe<Hit(cs, start(cs, w, h, us, placed, rem), w, h, us, placed, rem, ts => f(q, ts))>:
  gate(Hit(cs, start(cs, w, h, us, placed, rem), w, h, us, placed, rem, ts => f(q, ts)),
    dead(~Q, ~cut, q, cs, w, h, placed, rem),
    u => run(~Q, ~f, ~cut, cs, start(cs, w, h, us, placed, rem), q, w, h, us, placed, rem))

def onward_none(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  +cs: +List<Game.Link>, +q: Q, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>,
  +placed: +List<Game.Tile>, +rem: Nat,
  e: Miss(Hit(cs, start(cs, w, h, us, placed, rem), w, h, us, placed, rem, ts => f(q, ts)),
    onward(~Q, ~f, ~cut, cs, q, w, h, us, placed, rem))) ->
    Yes(dead(~Q, ~cut, q, cs, w, h, placed, rem)) |
      Misses(~Q, ~f, ~cut, cs, start(cs, w, h, us, placed, rem), q, w, h, us, placed, rem):
  gate_none(Hit(cs, start(cs, w, h, us, placed, rem), w, h, us, placed, rem, ts => f(q, ts)),
    dead(~Q, ~cut, q, cs, w, h, placed, rem),
    u => run(~Q, ~f, ~cut, cs, start(cs, w, h, us, placed, rem), q, w, h, us, placed, rem), e)

# A miss with tile t left to try is a miss after placing t and one without t.
def Both_miss(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  +c: Game.Link, +more: +List<Game.Link>, +t: Game.Tile, +next: +List<Game.Tile>, +q: Q, +w: Nat,
  +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat) -> Type:
  Miss(Hit(more, start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), w, h, us,
      t <> placed, Nat.sub(rem, price(t)), ts => f(q, ts)),
    onward(~Q, ~f, ~cut, more, q, w, h, us, t <> placed, Nat.sub(rem, price(t)))) &
    Misses(~Q, ~f, ~cut, c <> more, next, q, w, h, us, placed, rem)

def both_miss(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  +c: Game.Link, +more: +List<Game.Link>, +t: Game.Tile, +next: +List<Game.Tile>, +q: Q, +w: Nat,
  +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  e: Misses(~Q, ~f, ~cut, c <> more, t <> next, q, w, h, us, placed, rem)) ->
    Both_miss(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem):
  take_none(ts => f(q, ts), c, more, t, next, w, h, us, placed, rem,
    onward(~Q, ~f, ~cut, more, q, w, h, us, t <> placed, Nat.sub(rem, price(t))),
    u => run(~Q, ~f, ~cut, c <> more, next, q, w, h, us, placed, rem), e)

def miss_here(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  +c: Game.Link, +more: +List<Game.Link>, +t: Game.Tile, +next: +List<Game.Tile>, +q: Q, +w: Nat,
  +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  p: Both_miss(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem)) ->
    Yes(dead(~Q, ~cut, q, more, w, h, t <> placed, Nat.sub(rem, price(t)))) |
      Misses(~Q, ~f, ~cut, more, start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), q, w,
        h, us, t <> placed, Nat.sub(rem, price(t))):
  (a, b) = p
  onward_none(~Q, ~f, ~cut, more, q, w, h, us, t <> placed, Nat.sub(rem, price(t)), a)

def miss_next(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool,
  ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool,
  -c: Game.Link, -more: +List<Game.Link>, -t: Game.Tile, -next: +List<Game.Tile>, -q: Q, -w: Nat,
  -h: Nat, -us: +List<+List<Game.Link>>, -placed: +List<Game.Tile>, -rem: Nat,
  p: Both_miss(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem)) ->
    Misses(~Q, ~f, ~cut, c <> more, next, q, w, h, us, placed, rem):
  (a, b) = p
  b

law complete:
  for ~Q: Data
  for ~f: Q -> +List<Game.Tile> -> Bool
  for ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool
  for cs: +List<Game.Link>
  for todo: +List<Game.Tile>
  for +ts: +List<Game.Tile>
  for +q: Q
  for +w: Nat
  for +h: Nat
  for +us: +List<+List<Game.Link>>
  for +placed: +List<Game.Tile>
  for +rem: Nat
  for ok: Cut(Q, f, cut, q, w, h, us)
  for e: Misses(~Q, ~f, ~cut, cs, todo, q, w, h, us, placed, rem)
  for g: Goal(cs, todo, ts, w, h, us, placed, rem)
  for yes: Yes(f(q, F.rejoin(Game.Tile, placed, ts)))
  Empty

def complete(Q, f, cut, cs, todo, ts, q, w, h, us, placed, rem, ok, e, g, yes):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          finish_none(ts => f(q, ts), todo, w, h, us, placed, rem, F.cases(Nat.is_eq(rem, 0n)),
            F.cases(f(q, F.rejoin(Game.Tile, placed, Nil{}))), e, g, yes)
        case t <> r:
          g
    case +c <> +more:
      match todo:
        case Nil{}:
          enter(~Q, ~f, ~cut, q, more, ts, w, h, us, placed, rem,
            Misses(~Q, ~f, ~cut, more, start(more, w, h, us, placed, rem), q, w, h, us, placed,
              rem), ok,
            onward_none(~Q, ~f, ~cut, more, q, w, h, us, placed, rem,
              skip_none(ts => f(q, ts), c, more, w, h, us, placed, rem,
                onward(~Q, ~f, ~cut, more, q, w, h, us, placed, rem), e)),
            only_rest(c, more, ts, w, h, us, placed, rem, g), yes,
            ok => n => s => y => complete(~Q, ~f, ~cut, more,
              start(more, w, h, us, placed, rem), ts, q, w, h, us, placed, rem, ok, n, s, y))
        case +t <> +next:
          match ts:
            case Nil{}:
              complete(~Q, ~f, ~cut, c <> more, next, Nil{}, q, w, h, us, placed, rem, ok,
                miss_next(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem,
                  both_miss(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem, e)), g, yes)
            case +v <> +r:
              match g:
                case Inl{s}:
                  complete(~Q, ~f, ~cut, c <> more, next, v <> r, q, w, h, us, placed, rem, ok,
                    miss_next(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem,
                      both_miss(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem, e)),
                    Inl{s}, yes)
                case Inr{(Inr{m}, s)}:
                  complete(~Q, ~f, ~cut, c <> more, next, v <> r, q, w, h, us, placed, rem, ok,
                    miss_next(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem,
                      both_miss(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem, e)),
                    Inr{(m, s)}, yes)
                case Inr{(Inl{+d}, s)}:
                  enter(~Q, ~f, ~cut, q, more, r, w, h, us, t <> placed, Nat.sub(rem, price(t)),
                    Misses(~Q, ~f, ~cut, more,
                      start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), q, w, h, us,
                      t <> placed, Nat.sub(rem, price(t))), ok,
                    miss_here(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem,
                      both_miss(~Q, ~f, ~cut, c, more, t, next, q, w, h, us, placed, rem, e)),
                    (%Equal.sym(Game.Tile, t, v, d) :
                      Rest(more, r, w, h, us, _ <> placed, Nat.sub(rem, price(_))); s),
                    (%Equal.sym(Game.Tile, t, v, d) :
                      Yes(f(q, F.rejoin(Game.Tile, placed, _ <> r))); yes),
                    ok => n => s => y => complete(~Q, ~f, ~cut, more,
                      start(more, w, h, us, t <> placed, Nat.sub(rem, price(t))), r, q, w, h, us,
                      t <> placed, Nat.sub(rem, price(t)), ok, n, s, y))

# Rest is exactly the canonical layouts
# -------------------------------------

def and_comm(a: Bool, b: Bool) -> {Bool.and(a, b) == Bool.and(b, a) : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

def and_swap(a: Bool, b: Bool, c: Bool, -d: Bool) ->
    {Bool.and(Bool.and(a, b), Bool.and(c, d)) == Bool.and(Bool.and(a, c), Bool.and(b, d)) : Bool}:
  match a b c:
    case False{} _ _:
      {==}
    case True{} False{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} True{} True{}:
      {==}

def and_cong(-a: Bool, -b: Bool, -c: Bool, -d: Bool, x: {a == b : Bool}, y: {c == d : Bool}) ->
    {Bool.and(a, c) == Bool.and(b, d) : Bool}:
  %x : {Bool.and(a, c) == Bool.and(_, d) : Bool}
  %y : {Bool.and(a, c) == Bool.and(a, _) : Bool}
  {==}

def crosses_sym(+p: Nat, +s: Nat, +q: Nat, +r: Nat) ->
    {crosses(p, s, q, r) == crosses(q, r, p, s) : Bool}:
  and_comm(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)))

law clear_sym:
  for t: Game.Tile
  for u: Game.Tile
  {clear(t, u) == clear(u, t) : Bool}

def clear_sym(t, u):
  match t u:
    case Game.Tile{+b, +x, +y, r, ls} Game.Tile{+c, +i, +j, o, ms}:
      Equal.cong(Bool, Bool, z => Bool.not(z),
        Bool.and(crosses(x, Game.size(b), i, Game.size(c)),
          crosses(y, Game.size(b), j, Game.size(c))),
        Bool.and(crosses(i, Game.size(c), x, Game.size(b)),
          crosses(j, Game.size(c), y, Game.size(b))),
        and_cong(crosses(x, Game.size(b), i, Game.size(c)),
          crosses(i, Game.size(c), x, Game.size(b)),
          crosses(y, Game.size(b), j, Game.size(c)), crosses(j, Game.size(c), y, Game.size(b)),
          crosses_sym(x, Game.size(b), i, Game.size(c)),
          crosses_sym(y, Game.size(b), j, Game.size(c))))

# No tile of ts overlaps a placed one.
def clears(ts: +List<Game.Tile>, +placed: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> r:
      Bool.and(free(placed, t), clears(r, placed))

def clears_push(ts: +List<Game.Tile>, +t: Game.Tile, +placed: +List<Game.Tile>) ->
    {clears(ts, t <> placed) == Bool.and(free(ts, t), clears(ts, placed)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +u <> +r:
      Equal.trans(Bool, Bool.and(Bool.and(clear(u, t), free(placed, u)), clears(r, t <> placed)),
        Bool.and(Bool.and(clear(t, u), free(placed, u)), Bool.and(free(r, t), clears(r, placed))),
        Bool.and(Bool.and(clear(t, u), free(r, t)), Bool.and(free(placed, u), clears(r, placed))),
        and_cong(Bool.and(clear(u, t), free(placed, u)), Bool.and(clear(t, u), free(placed, u)),
          clears(r, t <> placed), Bool.and(free(r, t), clears(r, placed)),
          and_cong(clear(u, t), clear(t, u), free(placed, u), free(placed, u), clear_sym(u, t),
            {==}),
          clears_push(r, t, placed)),
        and_swap(clear(t, u), free(placed, u), free(r, t), clears(r, placed)))

def Facts(w: Nat, h: Nat, placed: +List<Game.Tile>, rem: Nat, +ts: +List<Game.Tile>) -> Data:
  F.Both(Yes(insides(ts, w, h)), F.Both(Yes(packed(ts)),
    F.Both(Yes(clears(ts, placed)), {total(ts) == rem : Nat})))

def add_sub(+a: Nat, +b: Nat) -> {b == Nat.sub(Nat.add(a, b), a) : Nat}:
  match a:
    case 0n:
      match b:
        case 0n:
          {==}
        case 1n+q:
          {==}
    case 1n+p:
      add_sub(p, b)

def split_each(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, +t: Game.Tile,
  +r: +List<Game.Tile>, +i: Yes(insides(t <> r, w, h)), +p: Yes(packed(t <> r)),
  +c: Yes(clears(t <> r, placed)), +e: {total(t <> r) == rem : Nat}) ->
    Yes(allowed(w, h, placed, rem, t)) &
      Facts(w, h, t <> placed, Nat.sub(rem, price(t)), r):
  (F.and_intro(inside(w, h, t), Bool.and(Nat.is_le(price(t), rem), free(placed, t)),
     and_l(inside(w, h, t), insides(r, w, h), i),
     F.and_intro(Nat.is_le(price(t), rem), free(placed, t),
       (%e : Yes(Nat.is_le(price(t), _)); A.le_add_r(price(t), total(r))),
       and_l(free(placed, t), clears(r, placed), c))),
   and_r(inside(w, h, t), insides(r, w, h), i),
   and_r(free(r, t), packed(r), p),
   Equal.trans(Bool, clears(r, t <> placed), Bool.and(free(r, t), clears(r, placed)), True{},
     clears_push(r, t, placed),
     F.and_intro(free(r, t), clears(r, placed), and_l(free(r, t), packed(r), p),
       and_r(free(placed, t), clears(r, placed), c))),
   (%e : {total(r) == Nat.sub(_, price(t)) : Nat}; add_sub(price(t), total(r))))

def split_facts(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, +t: Game.Tile,
  +r: +List<Game.Tile>, f: Facts(w, h, placed, rem, t <> r)) ->
    Yes(allowed(w, h, placed, rem, t)) &
      Facts(w, h, t <> placed, Nat.sub(rem, price(t)), r):
  (i, p, c, e) = f
  split_each(w, h, placed, rem, t, r, i, p, c, e)

def join_facts(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, +t: Game.Tile,
  +r: +List<Game.Tile>, a: Allowed(w, h, placed, rem, t),
  f: Facts(w, h, t <> placed, Nat.sub(rem, price(t)), r)) -> Facts(w, h, placed, rem, t <> r):
  (i, le, fr) = a
  (ins, p, c, e) = f
  +both = {Equal.trans(Bool, Bool.and(free(r, t), clears(r, placed)), clears(r, t <> placed),
    True{}, Equal.sym(Bool, clears(r, t <> placed), Bool.and(free(r, t), clears(r, placed)),
      clears_push(r, t, placed)), c) : Yes(Bool.and(free(r, t), clears(r, placed)))}
  (F.and_intro(inside(w, h, t), insides(r, w, h), i, ins),
   F.and_intro(free(r, t), packed(r), and_l(free(r, t), clears(r, placed), both), p),
   F.and_intro(free(placed, t), clears(r, placed), fr, and_r(free(r, t), clears(r, placed), both)),
   Equal.trans(Nat, Nat.add(price(t), total(r)), Nat.add(price(t), Nat.sub(rem, price(t))), rem,
     Equal.cong(Nat, Nat, z => Nat.add(price(t), z), total(r), Nat.sub(rem, price(t)), e),
     A.add_sub_of_le(price(t), rem, le)))

def State(+cs: +List<Game.Link>, +ts: +List<Game.Tile>, w: Nat, h: Nat,
  us: +List<+List<Game.Link>>, placed: +List<Game.Tile>, rem: Nat) -> Type:
  Scan(cs, ts) & Wires(us, ts) & Facts(w, h, placed, rem, ts)

def took(-c: Game.Link, +more: +List<Game.Link>, +t: Game.Tile, +r: +List<Game.Tile>, +w: Nat,
  +h: Nat, +us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  e: {at(t) == c : Game.Link}, s: Scan(more, r), m: Wired(us, t), n: Wires(us, r),
  p: Yes(allowed(w, h, placed, rem, t)) & Facts(w, h, t <> placed, Nat.sub(rem, price(t)), r),
  next: State(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t))) ->
    Rest(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t)))) ->
    Fit(w, h, us, placed, rem, c, t) & Rest(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t))):
  (ok, f) = p
  ((e, ok, m), next((s, n, f)))

def no_tiles(+placed: +List<Game.Tile>, -w: Nat, -h: Nat, -rem: Nat,
  f: Facts(w, h, placed, rem, Nil{})) -> Yes(Nat.is_eq(rem, 0n)):
  (i, p, c, e) = f
  %e : Yes(Nat.is_eq(_, 0n))
  {==}

law to_rest:
  for cs: +List<Game.Link>
  for ts: +List<Game.Tile>
  for +w: Nat
  for +h: Nat
  for +us: +List<+List<Game.Link>>
  for +placed: +List<Game.Tile>
  for +rem: Nat
  for s: State(cs, ts, w, h, us, placed, rem)
  Rest(cs, ts, w, h, us, placed, rem)

def to_rest(cs, ts, w, h, us, placed, rem, s):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          (o, m, f) = s
          no_tiles(placed, w, h, rem, f)
        case t <> r:
          (o, m, f) = s
          o
    case +c <> +more:
      match ts:
        case Nil{}:
          to_rest(more, Nil{}, w, h, us, placed, rem, s)
        case +t <> +r:
          match s:
            case (Inl{o}, m, f):
              Inl{to_rest(more, t <> r, w, h, us, placed, rem, (o, m, f))}
            case (Inr{(e, o)}, (m, n), f):
              Inr{took(c, more, t, r, w, h, us, placed, rem, e, o, m, n,
                split_facts(w, h, placed, rem, t, r, f),
                z => to_rest(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t)), z))}

def skipped(-c: Game.Link, -more: +List<Game.Link>, ts: +List<Game.Tile>, -w: Nat, -h: Nat,
  -us: +List<+List<Game.Link>>, -placed: +List<Game.Tile>, -rem: Nat,
  s: State(more, ts, w, h, us, placed, rem)) -> State(c <> more, ts, w, h, us, placed, rem):
  match ts:
    case Nil{}:
      s
    case t <> r:
      (o, m, f) = s
      (Inl{o}, m, f)

def taken(-c: Game.Link, -more: +List<Game.Link>, +t: Game.Tile, +r: +List<Game.Tile>, +w: Nat,
  +h: Nat, -us: +List<+List<Game.Link>>, +placed: +List<Game.Tile>, +rem: Nat,
  fit: Fit(w, h, us, placed, rem, c, t),
  s: State(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t)))) ->
    State(c <> more, t <> r, w, h, us, placed, rem):
  (e, ok, m) = fit
  (o, n, f) = s
  (Inr{(e, o)}, (m, n),
    join_facts(w, h, placed, rem, t, r, allowed_in(w, h, placed, rem, t, ok), f))

law of_rest:
  for cs: +List<Game.Link>
  for ts: +List<Game.Tile>
  for +w: Nat
  for +h: Nat
  for +us: +List<+List<Game.Link>>
  for +placed: +List<Game.Tile>
  for +rem: Nat
  for g: Rest(cs, ts, w, h, us, placed, rem)
  State(cs, ts, w, h, us, placed, rem)

def of_rest(cs, ts, w, h, us, placed, rem, g):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          (Unit{}, Unit{}, {==}, {==}, {==},
            Equal.sym(Nat, rem, 0n, A.eq_of_is_eq(rem, 0n, g)))
        case t <> r:
          match g:
    case c <> more:
      match ts:
        case Nil{}:
          skipped(c, more, Nil{}, w, h, us, placed, rem,
            of_rest(more, Nil{}, w, h, us, placed, rem, g))
        case +t <> +r:
          match g:
            case Inl{s}:
              skipped(c, more, t <> r, w, h, us, placed, rem,
                of_rest(more, t <> r, w, h, us, placed, rem, s))
            case Inr{(fit, s)}:
              taken(c, more, t, r, w, h, us, placed, rem, fit,
                of_rest(more, r, w, h, us, t <> placed, Nat.sub(rem, price(t)), s))

# The canonical search
# --------------------

def clears_none(ts: +List<Game.Tile>) -> Yes(clears(ts, Nil{})):
  match ts:
    case Nil{}:
      {==}
    case t <> r:
      clears_none(r)

def of_canon(+w: Nat, +h: Nat, -us: +List<+List<Game.Link>>, -c: Nat, +ts: +List<Game.Tile>,
  d: Canon(w, h, us, c, ts)) -> State(cells(w, h), ts, w, h, us, Nil{}, c):
  (s, m, i, p, e) = d
  (s, m, i, p, clears_none(ts), e)

def to_canon(-w: Nat, -h: Nat, -us: +List<+List<Game.Link>>, -c: Nat, -ts: +List<Game.Tile>,
  s: State(cells(w, h), ts, w, h, us, Nil{}, c)) -> Canon(w, h, us, c, ts):
  (o, m, i, p, k, e) = s
  (o, m, i, p, e)

def settle(-T: Type, -N: Type, m: Maybe<T>, no: Miss(T, m) -> N) -> T | N:
  match m:
    case Some{t}:
      Inl{t}
    case None{}:
      Inr{no({==})}

def answered(-g: +List<Game.Tile> -> Bool, +w: Nat, +h: Nat, +us: +List<+List<Game.Link>>, +c: Nat,
  r: Hit(cells(w, h), start(cells(w, h), w, h, us, Nil{}, c), w, h, us, Nil{}, c, g) |
    (@ts:+List<Game.Tile> -> Canon(w, h, us, c, ts) -> Yes(g(ts)) -> Empty)) ->
    F.answer(+List<Game.Tile>, ts => Canon(w, h, us, c, ts), g):
  match r:
    case Inl{hit}:
      (+ts, s, yes) = hit
      Inl{(ts, to_canon(w, h, us, c, ts, of_rest(cells(w, h), ts, w, h, us, Nil{}, c,
        of_goal(cells(w, h), ts, w, h, us, Nil{}, c, s))), yes)}
    case Inr{no}:
      Inr{no}

# Every canonical layout at cost c with link lists from us: one that satisfies
# f, or a refutation of all of them. `cut` prunes further, given its proof.
law canonical_cut:
  for ~Q: Data
  for ~f: Q -> +List<Game.Tile> -> Bool
  for ~cut: Q -> Nat -> Nat -> +List<Game.Link> -> +List<Game.Tile> -> Nat -> Bool
  for +q: Q
  for +w: Nat
  for +h: Nat
  for +us: +List<+List<Game.Link>>
  for +c: Nat
  for ok: Cut(Q, f, cut, q, w, h, us)
  F.answer(+List<Game.Tile>, ts => Canon(w, h, us, c, ts), ts => f(q, ts))

def canonical_cut(Q, f, cut, q, w, h, us, c, ok):
  answered(ts => f(q, ts), w, h, us, c,
    settle(Hit(cells(w, h), start(cells(w, h), w, h, us, Nil{}, c), w, h, us, Nil{}, c,
        ts => f(q, ts)),
      @ts:+List<Game.Tile> -> Canon(w, h, us, c, ts) -> Yes(f(q, ts)) -> Empty,
      run(~Q, ~f, ~cut, cells(w, h), start(cells(w, h), w, h, us, Nil{}, c), q, w, h, us, Nil{}, c),
      e => +ts => d => yes => complete(~Q, ~f, ~cut, cells(w, h),
        start(cells(w, h), w, h, us, Nil{}, c), ts, q, w, h, us, Nil{}, c, ok, e,
        to_goal(cells(w, h), ts, w, h, us, Nil{}, c,
          to_rest(cells(w, h), ts, w, h, us, Nil{}, c, of_canon(w, h, us, c, ts, d))), yes)))

def uncut(-Q: Data, q: Q, w: Nat, h: Nat, cs: +List<Game.Link>, placed: +List<Game.Tile>,
  rem: Nat) -> Bool:
  False{}

law canonical:
  for ~Q: Data
  for ~f: Q -> +List<Game.Tile> -> Bool
  for +q: Q
  for +w: Nat
  for +h: Nat
  for +us: +List<+List<Game.Link>>
  for +c: Nat
  F.answer(+List<Game.Tile>, ts => Canon(w, h, us, c, ts), ts => f(q, ts))

def canonical(Q, f, q, w, h, us, c):
  canonical_cut(~Q, ~f, ~(q => w => h => cs => placed => rem => uncut(Q, q, w, h, cs, placed, rem)),
    q, w, h, us, c, cs => ts => placed => rem => e => g => yes => A.false_true(e))

# Canonical order
# ---------------

def grow_lt(+x: Nat, +k: Nat) -> Yes(Nat.is_lt(x, Nat.add(x, 1n+k))):
  %Equal.sym(Nat, Nat.add(x, 1n+k), 1n+Nat.add(x, k), A.add_succ(x, k)) : Yes(Nat.is_lt(x, _))
  A.le_lt_trans(x, Nat.add(x, k), 1n+Nat.add(x, k), A.le_add_r(x, k), A.lt_succ(Nat.add(x, k)))

def size_pos(b: Game.Block, +x: Nat) -> Yes(Nat.is_lt(x, Nat.add(x, Game.size(b)))):
  match b:
    case Game.Smelter{}:
      grow_lt(x, 1n)
    case Game.Conveyor{}:
      grow_lt(x, 0n)
    case Game.Titanium{}:
      grow_lt(x, 0n)
    case Game.Node{}:
      grow_lt(x, 0n)

law in_cells:
  for +w: Nat
  for +h: Nat
  for +x: Nat
  for +y: Nat
  for a: Yes(Nat.is_lt(x, w))
  for b: Yes(Nat.is_lt(y, h))
  F.In(Game.Link, Game.Link{x, y}, cells(w, h))

def in_cells(w, h, x, y, a, b):
  F.in_map(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~spot, Unit{}, (y, x),
    F.pairs(Nat, Nat, F.below(h), F.below(w)),
    F.in_pairs(Nat, Nat, y, x, F.below(h), F.below(w), F.in_below(h, y, b), F.in_below(w, x, a)))

def OnGrid(w: Nat, h: Nat, k: Game.Link) -> Type:
  match k:
    case Game.Link{x, y}:
      Yes(Nat.is_lt(x, w)) & Yes(Nat.is_lt(y, h))

def grid_pair(+w: Nat, +h: Nat, -x: Nat, -y: Nat,
  p: F.In(Nat, y, F.below(h)) & F.In(Nat, x, F.below(w))) -> OnGrid(w, h, Game.Link{x, y}):
  (m, n) = p
  (F.below_in(w, x, n), F.below_in(h, y, m))

def grid_source(+w: Nat, +h: Nat, -k: Game.Link,
  s: F.source(F.Both(Nat, Nat), p => {spot(Unit{}, p) == k : Game.Link},
    F.pairs(Nat, Nat, F.below(h), F.below(w)))) -> OnGrid(w, h, k):
  ((y, x), m, e) = s
  %e : OnGrid(w, h, _)
  grid_pair(w, h, x, y, F.pairs_in(Nat, Nat, y, x, F.below(h), F.below(w), m))

law cells_in:
  for +w: Nat
  for +h: Nat
  for -k: Game.Link
  for m: F.In(Game.Link, k, cells(w, h))
  OnGrid(w, h, k)

def cells_in(w, h, k, m):
  grid_source(w, h, k, F.map_in(~Unit, ~F.Both(Nat, Nat), ~Game.Link, ~spot, Unit{}, k,
    F.pairs(Nat, Nat, F.below(h), F.below(w)), m))

def anchor_cell(+w: Nat, +h: Nat, t: Game.Tile, +e: Yes(inside(w, h, t))) ->
    F.In(Game.Link, at(t), cells(w, h)):
  match t:
    case Game.Tile{+b, +x, +y, r, ls}:
      in_cells(w, h, x, y,
        A.lt_le_trans(x, Nat.add(x, Game.size(b)), w, size_pos(b, x),
          and_l(Nat.is_le(Nat.add(x, Game.size(b)), w), Nat.is_le(Nat.add(y, Game.size(b)), h), e)),
        A.lt_le_trans(y, Nat.add(y, Game.size(b)), h, size_pos(b, y),
          and_r(Nat.is_le(Nat.add(x, Game.size(b)), w), Nat.is_le(Nat.add(y, Game.size(b)), h), e)))

# A permutation: h sits somewhere in ys, and the rest permutes the rest.
def Insert(+h: Game.Tile, +xs: +List<Game.Tile>, ys: +List<Game.Tile>) -> Data:
  match ys:
    case Nil{}:
      Empty
    case +y <> +r:
      Either<&2, &2, F.Both({y == h : Game.Tile}, {r == xs : +List<Game.Tile>}),
        Sigma<&2, &2, +List<Game.Tile>,
          zs => F.Both({xs == y <> zs : +List<Game.Tile>}, Insert(h, zs, r))>>

def Perm(xs: +List<Game.Tile>, +ys: +List<Game.Tile>) -> Data:
  match xs:
    case Nil{}:
      {ys == Nil{} : +List<Game.Tile>}
    case +h <> +t:
      Sigma<&2, &2, +List<Game.Tile>, zs => F.Both(Insert(h, zs, ys), Perm(t, zs))>

def same(j: Game.Link, k: Game.Link) -> Bool:
  match j k:
    case Game.Link{x, y} Game.Link{u, v}:
      Bool.and(Nat.is_eq(x, u), Nat.is_eq(y, v))

def Differ(j: Game.Link, k: Game.Link) -> Type:
  {j == k : Game.Link} -> Empty

def same_eq(+j: Game.Link, +k: Game.Link, +e: Yes(same(j, k))) -> {j == k : Game.Link}:
  match j k:
    case Game.Link{+x, +y} Game.Link{+u, +v}:
      %A.eq_of_is_eq(x, u, and_l(Nat.is_eq(x, u), Nat.is_eq(y, v), e)) :
        {Game.Link{x, y} == Game.Link{_, v} : Game.Link}
      %A.eq_of_is_eq(y, v, and_r(Nat.is_eq(x, u), Nat.is_eq(y, v), e)) :
        {Game.Link{x, y} == Game.Link{x, _} : Game.Link}
      {==}

def same_refl(j: Game.Link) -> Yes(same(j, j)):
  match j:
    case Game.Link{+x, +y}:
      F.and_intro(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))

def same_ne(+j: Game.Link, -k: Game.Link, no: {same(j, k) == False{} : Bool},
  e: {j == k : Game.Link}) -> Empty:
  F.clash(same(j, k), no, %e : Yes(same(j, _)); same_refl(j))

# The first tile anchored at c, and the others.
def Found() -> Data:
  Maybe<&2, F.Both(Game.Tile, +List<Game.Tile>)>

def pull_step(t: Game.Tile, r: +List<Game.Tile>, here: Bool, m: Found()) -> Found():
  match here:
    case True{}:
      Some{(t, r)}
    case False{}:
      match m:
        case None{}:
          None{}
        case Some{(u, q)}:
          Some{(u, t <> q)}

def pull(ts: +List<Game.Tile>, +c: Game.Link) -> Found():
  match ts:
    case Nil{}:
      None{}
    case +t <> +r:
      pull_step(t, r, same(at(t), c), pull(r, c))

def order_step(ts: +List<Game.Tile>, m: Found(), more: +List<Game.Tile> -> +List<Game.Tile>) ->
    +List<Game.Tile>:
  match m:
    case None{}:
      more(ts)
    case Some{(t, r)}:
      t <> more(r)

# Tiles sorted by the position of their anchor in cs; tiles off cs stay last.
def arrange(cs: +List<Game.Link>, +ts: +List<Game.Tile>) -> +List<Game.Tile>:
  match cs:
    case Nil{}:
      ts
    case c <> more:
      order_step(ts, pull(ts, c), r => arrange(more, r))

# The canonical order.
def order(w: Nat, h: Nat, ts: +List<Game.Tile>) -> +List<Game.Tile>:
  arrange(cells(w, h), ts)

def Pulled(ts: +List<Game.Tile>, +c: Game.Link, m: Found()) -> Type:
  match m:
    case None{}:
      Each(t => Differ(at(t), c), ts)
    case Some{(t, r)}:
      {at(t) == c : Game.Link} & Insert(t, r, ts)

def pulled_step(+t: Game.Tile, +r: +List<Game.Tile>, +c: Game.Link, here: Bool,
  e: {same(at(t), c) == here : Bool}, m: Found(), p: Pulled(r, c, m)) ->
    Pulled(t <> r, c, pull_step(t, r, here, m)):
  match here:
    case True{}:
      (same_eq(at(t), c, e), Inl{({==}, {==})})
    case False{}:
      match m:
        case None{}:
          (d => same_ne(at(t), c, e, d), p)
        case Some{(u, q)}:
          (a, i) = p
          (a, Inr{(q, {==}, i)})

def pulled(ts: +List<Game.Tile>, +c: Game.Link) -> Pulled(ts, c, pull(ts, c)):
  match ts:
    case Nil{}:
      Unit{}
    case +t <> +r:
      pulled_step(t, r, c, same(at(t), c), {==}, pull(r, c), pulled(r, c))

def perm_refl(ts: +List<Game.Tile>) -> Perm(ts, ts):
  match ts:
    case Nil{}:
      {==}
    case t <> +r:
      (r, Inl{({==}, {==})}, perm_refl(r))

def perm_step(+ts: +List<Game.Tile>, -c: Game.Link, m: Found(), p: Pulled(ts, c, m),
  -more: +List<Game.Tile> -> +List<Game.Tile>, rest: @r:+List<Game.Tile> -> Perm(more(r), r)) ->
    Perm(order_step(ts, m, more), ts):
  match m:
    case None{}:
      rest(ts)
    case Some{(t, +r)}:
      (e, i) = p
      (r, i, rest(r))

law arrange_perm:
  for cs: +List<Game.Link>
  for +ts: +List<Game.Tile>
  Perm(arrange(cs, ts), ts)

def arrange_perm(cs, ts):
  match cs:
    case Nil{}:
      perm_refl(ts)
    case +c <> +more:
      perm_step(ts, c, pull(ts, c), pulled(ts, c), r => arrange(more, r),
        r => arrange_perm(more, r))

# What a permutation keeps
# ------------------------

def swap_and(a: Bool, b: Bool, -c: Bool) ->
    {Bool.and(a, Bool.and(b, c)) == Bool.and(b, Bool.and(a, c)) : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

def insert_total(+t: Game.Tile, -xs: +List<Game.Tile>, ys: +List<Game.Tile>,
  i: Insert(t, xs, ys)) -> {total(t <> xs) == total(ys) : Nat}:
  match ys:
    case Nil{}:
      match i:
    case +y <> +r:
      match i:
        case Inl{(e, d)}:
          %e : {total(_ <> xs) == total(y <> r) : Nat}
          %d : {total(y <> _) == total(y <> r) : Nat}
          {==}
        case Inr{(+zs, e, k)}:
          %Equal.sym(+List<Game.Tile>, xs, y <> zs, e) : {total(t <> _) == total(y <> r) : Nat}
          %insert_total(t, zs, r, k) : {total(t <> y <> zs) == Nat.add(price(y), _) : Nat}
          A.add_left_comm(price(t), price(y), total(zs))

def insert_insides(+t: Game.Tile, -xs: +List<Game.Tile>, ys: +List<Game.Tile>, +w: Nat, +h: Nat,
  i: Insert(t, xs, ys)) -> {insides(t <> xs, w, h) == insides(ys, w, h) : Bool}:
  match ys:
    case Nil{}:
      match i:
    case +y <> +r:
      match i:
        case Inl{(e, d)}:
          %e : {insides(_ <> xs, w, h) == insides(y <> r, w, h) : Bool}
          %d : {insides(y <> _, w, h) == insides(y <> r, w, h) : Bool}
          {==}
        case Inr{(+zs, e, k)}:
          %Equal.sym(+List<Game.Tile>, xs, y <> zs, e) :
            {insides(t <> _, w, h) == insides(y <> r, w, h) : Bool}
          %insert_insides(t, zs, r, w, h, k) :
            {insides(t <> y <> zs, w, h) == Bool.and(inside(w, h, y), _) : Bool}
          swap_and(inside(w, h, t), inside(w, h, y), insides(zs, w, h))

def insert_free(+t: Game.Tile, -xs: +List<Game.Tile>, ys: +List<Game.Tile>, +u: Game.Tile,
  i: Insert(t, xs, ys)) -> {free(t <> xs, u) == free(ys, u) : Bool}:
  match ys:
    case Nil{}:
      match i:
    case +y <> +r:
      match i:
        case Inl{(e, d)}:
          %e : {free(_ <> xs, u) == free(y <> r, u) : Bool}
          %d : {free(y <> _, u) == free(y <> r, u) : Bool}
          {==}
        case Inr{(+zs, e, k)}:
          %Equal.sym(+List<Game.Tile>, xs, y <> zs, e) :
            {free(t <> _, u) == free(y <> r, u) : Bool}
          %insert_free(t, zs, r, u, k) :
            {free(t <> y <> zs, u) == Bool.and(clear(u, y), _) : Bool}
          swap_and(clear(u, t), clear(u, y), free(zs, u))

def packed_two(+t: Game.Tile, +y: Game.Tile, +zs: +List<Game.Tile>) ->
    {packed(t <> y <> zs) == Bool.and(free(t <> zs, y), packed(t <> zs)) : Bool}:
  %clear_sym(t, y) : {packed(t <> y <> zs) ==
    Bool.and(Bool.and(_, free(zs, y)), Bool.and(free(zs, t), packed(zs))) : Bool}
  and_swap(clear(t, y), free(zs, t), free(zs, y), packed(zs))

def packed_later(+t: Game.Tile, +y: Game.Tile, +zs: +List<Game.Tile>, +r: +List<Game.Tile>,
  +k: Insert(t, zs, r), rest: {packed(t <> zs) == packed(r) : Bool}) ->
    {packed(t <> y <> zs) == packed(y <> r) : Bool}:
  Equal.trans(Bool, packed(t <> y <> zs), Bool.and(free(t <> zs, y), packed(t <> zs)),
    packed(y <> r), packed_two(t, y, zs),
    and_cong(free(t <> zs, y), free(r, y), packed(t <> zs), packed(r),
      insert_free(t, zs, r, y, k), rest))

def insert_packed(+t: Game.Tile, -xs: +List<Game.Tile>, ys: +List<Game.Tile>,
  +i: Insert(t, xs, ys)) -> {packed(t <> xs) == packed(ys) : Bool}:
  match ys:
    case Nil{}:
      match i:
    case +y <> +r:
      match i:
        case Inl{(e, d)}:
          %e : {packed(_ <> xs) == packed(y <> r) : Bool}
          %d : {packed(y <> _) == packed(y <> r) : Bool}
          {==}
        case Inr{(+zs, e, k)}:
          %Equal.sym(+List<Game.Tile>, xs, y <> zs, e) :
            {packed(t <> _) == packed(y <> r) : Bool}
          packed_later(t, y, zs, r, k, insert_packed(t, zs, r, k))

def Same(w: Nat, h: Nat, +xs: +List<Game.Tile>, +ys: +List<Game.Tile>) -> Data:
  F.Both({insides(xs, w, h) == insides(ys, w, h) : Bool},
    F.Both({packed(xs) == packed(ys) : Bool}, {total(xs) == total(ys) : Nat}))

def perm_free(xs: +List<Game.Tile>, +ys: +List<Game.Tile>, +u: Game.Tile, p: Perm(xs, ys)) ->
    {free(xs, u) == free(ys, u) : Bool}:
  match xs:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, ys, Nil{}, p) : {True{} == free(_, u) : Bool}
      {==}
    case +t <> +r:
      (+zs, i, q) = p
      Equal.trans(Bool, Bool.and(clear(u, t), free(r, u)), Bool.and(clear(u, t), free(zs, u)),
        free(ys, u),
        Equal.cong(Bool, Bool, z => Bool.and(clear(u, t), z), free(r, u), free(zs, u),
          perm_free(r, zs, u, q)),
        insert_free(t, zs, ys, u, i))

def perm_step_same(+t: Game.Tile, +r: +List<Game.Tile>, +zs: +List<Game.Tile>,
  +ys: +List<Game.Tile>, +w: Nat, +h: Nat, +i: Insert(t, zs, ys), +q: Perm(r, zs),
  s: Same(w, h, r, zs)) -> Same(w, h, t <> r, ys):
  (a, b, c) = s
  (Equal.trans(Bool, insides(t <> r, w, h), insides(t <> zs, w, h), insides(ys, w, h),
     Equal.cong(Bool, Bool, z => Bool.and(inside(w, h, t), z), insides(r, w, h), insides(zs, w, h),
       a), insert_insides(t, zs, ys, w, h, i)),
   Equal.trans(Bool, packed(t <> r), packed(t <> zs), packed(ys),
     and_cong(free(r, t), free(zs, t), packed(r), packed(zs), perm_free(r, zs, t, q), b),
     insert_packed(t, zs, ys, i)),
   Equal.trans(Nat, total(t <> r), total(t <> zs), total(ys),
     Equal.cong(Nat, Nat, z => Nat.add(price(t), z), total(r), total(zs), c),
     insert_total(t, zs, ys, i)))

def perm_done(+t: Game.Tile, +r: +List<Game.Tile>, +zs: +List<Game.Tile>, +ys: +List<Game.Tile>,
  +w: Nat, +h: Nat, +i: Insert(t, zs, ys), +q: Perm(r, zs), go: Perm(r, zs) -> Same(w, h, r, zs)) ->
    Same(w, h, t <> r, ys):
  perm_step_same(t, r, zs, ys, w, h, i, q, go(q))

law perm_same:
  for xs: +List<Game.Tile>
  for +ys: +List<Game.Tile>
  for +w: Nat
  for +h: Nat
  for p: Perm(xs, ys)
  Same(w, h, xs, ys)

def perm_same(xs, ys, w, h, p):
  match xs:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, ys, Nil{}, p) : Same(w, h, Nil{}, _)
      ({==}, {==}, {==})
    case +t <> +r:
      (+zs, i, q) = p
      perm_done(t, r, zs, ys, w, h, i, q, q => perm_same(r, zs, w, h, q))

def legal_back(-w: Nat, -h: Nat, -c: Nat, -xs: +List<Game.Tile>, -ys: +List<Game.Tile>,
  s: Same(w, h, xs, ys), l: Legal(w, h, c, ys)) -> Legal(w, h, c, xs):
  (a, b, d) = s
  (i, p, e) = l
  (Equal.trans(Bool, insides(xs, w, h), insides(ys, w, h), True{}, a, i),
   Equal.trans(Bool, packed(xs), packed(ys), True{}, b, p),
   Equal.trans(Nat, total(xs), total(ys), c, d, e))

def legal_on(-w: Nat, -h: Nat, -c: Nat, -xs: +List<Game.Tile>, -ys: +List<Game.Tile>,
  s: Same(w, h, xs, ys), l: Legal(w, h, c, xs)) -> Legal(w, h, c, ys):
  (a, b, d) = s
  (i, p, e) = l
  (Equal.trans(Bool, insides(ys, w, h), insides(xs, w, h), True{},
     Equal.sym(Bool, insides(xs, w, h), insides(ys, w, h), a), i),
   Equal.trans(Bool, packed(ys), packed(xs), True{},
     Equal.sym(Bool, packed(xs), packed(ys), b), p),
   Equal.trans(Nat, total(ys), total(xs), c, Equal.sym(Nat, total(xs), total(ys), d), e))

def later_each(-R: Game.Tile -> Type, -t: Game.Tile, -y: Game.Tile, -zs: +List<Game.Tile>,
  -r: +List<Game.Tile>, a: R(t) & R(y) & Each(R, zs), go: R(t) & Each(R, zs) -> Each(R, r)) ->
    R(y) & Each(R, r):
  (m, g, z) = a
  (g, go((m, z)))

def sooner_tail(-R: Game.Tile -> Type, -t: Game.Tile, -y: Game.Tile, -zs: +List<Game.Tile>,
  g: R(y), b: R(t) & Each(R, zs)) -> R(t) & R(y) & Each(R, zs):
  (m, z) = b
  (m, g, z)

def sooner_each(-R: Game.Tile -> Type, -t: Game.Tile, -y: Game.Tile, -zs: +List<Game.Tile>,
  -r: +List<Game.Tile>, a: R(y) & Each(R, r), go: Each(R, r) -> R(t) & Each(R, zs)) ->
    R(t) & R(y) & Each(R, zs):
  (y1, z) = a
  sooner_tail(R, t, y, zs, y1, go(z))

def insert_each(-R: Game.Tile -> Type, -t: Game.Tile, -xs: +List<Game.Tile>,
  ys: +List<Game.Tile>, i: Insert(t, xs, ys), a: R(t) & Each(R, xs)) -> Each(R, ys):
  match ys:
    case Nil{}:
      match i:
    case y <> r:
      match i:
        case Inl{(e, d)}:
          %Equal.sym(Game.Tile, y, t, e) : (R(_) & Each(R, r))
          %Equal.sym(+List<Game.Tile>, r, xs, d) : (R(t) & Each(R, _))
          a
        case Inr{(zs, e, k)}:
          later_each(R, t, y, zs, r,
            (%e : (R(t) & Each(R, _)); a), b => insert_each(R, t, zs, r, k, b))

def each_insert(-R: Game.Tile -> Type, -t: Game.Tile, -xs: +List<Game.Tile>,
  ys: +List<Game.Tile>, i: Insert(t, xs, ys), a: Each(R, ys)) -> R(t) & Each(R, xs):
  match ys:
    case Nil{}:
      match i:
    case y <> r:
      match i:
        case Inl{(e, d)}:
          %e : (R(_) & Each(R, xs))
          %d : (R(y) & Each(R, _))
          a
        case Inr{(zs, e, k)}:
          %Equal.sym(+List<Game.Tile>, xs, y <> zs, e) : (R(t) & Each(R, _))
          sooner_each(R, t, y, zs, r, a, b => each_insert(R, t, zs, r, k, b))

law perm_each:
  for -R: Game.Tile -> Type
  for xs: +List<Game.Tile>
  for +ys: +List<Game.Tile>
  for p: Perm(xs, ys)
  for a: Each(R, xs)
  Each(R, ys)

def perm_each(R, xs, ys, p, a):
  match xs:
    case Nil{}:
      %Equal.sym(+List<Game.Tile>, ys, Nil{}, p) : Each(R, _)
      Unit{}
    case t <> r:
      (+zs, i, q) = p
      (m, b) = a
      insert_each(R, t, zs, ys, i, (m, perm_each(R, r, zs, q, b)))

def each_next(-R: Game.Tile -> Type, -t: Game.Tile, -r: +List<Game.Tile>, -zs: +List<Game.Tile>,
  a: R(t) & Each(R, zs), go: Each(R, zs) -> Each(R, r)) -> R(t) & Each(R, r):
  (m, b) = a
  (m, go(b))

law each_perm:
  for -R: Game.Tile -> Type
  for xs: +List<Game.Tile>
  for +ys: +List<Game.Tile>
  for p: Perm(xs, ys)
  for a: Each(R, ys)
  Each(R, xs)

def each_perm(R, xs, ys, p, a):
  match xs:
    case Nil{}:
      Unit{}
    case t <> r:
      (+zs, i, q) = p
      each_next(R, t, r, zs, each_insert(R, t, zs, ys, i, a), b => each_perm(R, r, zs, q, b))

# Ordering a legal layout makes it canonical
# ------------------------------------------

def OnScan(cs: +List<Game.Link>, t: Game.Tile) -> Type:
  F.In(Game.Link, at(t), cs)

def across(k: Game.Link) -> Nat:
  match k:
    case Game.Link{x, y}:
      x

def up(k: Game.Link) -> Nat:
  match k:
    case Game.Link{x, y}:
      y

def crosses_self(+p: Nat, +b: Game.Block, +c: Game.Block) ->
    Yes(crosses(p, Game.size(b), p, Game.size(c))):
  F.and_intro(Nat.is_lt(p, Nat.add(p, Game.size(c))), Nat.is_lt(p, Nat.add(p, Game.size(b))),
    size_pos(c, p), size_pos(b, p))

def crosses_both(+b: Game.Block, +x: Nat, +y: Nat, +c: Game.Block, -i: Nat, -j: Nat,
  e: {Game.Link{i, j} == Game.Link{x, y} : Game.Link}) ->
    Yes(Bool.and(crosses(x, Game.size(b), i, Game.size(c)),
      crosses(y, Game.size(b), j, Game.size(c)))):
  %Equal.sym(Game.Link, Game.Link{i, j}, Game.Link{x, y}, e) :
    Yes(Bool.and(crosses(x, Game.size(b), across(_), Game.size(c)),
      crosses(y, Game.size(b), up(_), Game.size(c))))
  F.and_intro(crosses(x, Game.size(b), x, Game.size(c)),
    crosses(y, Game.size(b), y, Game.size(c)), crosses_self(x, b, c), crosses_self(y, b, c))

# Two tiles with one anchor overlap.
def anchor_clash(t: Game.Tile, u: Game.Tile, +e: {at(u) == at(t) : Game.Link},
  ok: Yes(clear(t, u))) -> Empty:
  match t u:
    case Game.Tile{+b, +x, +y, r, ls} Game.Tile{+c, +i, +j, o, ms}:
      A.false_true(
        %crosses_both(b, x, y, c, i, j, e) : Yes(Bool.not(_))
        ok)

def gone(-c: Game.Link, -more: +List<Game.Link>, -k: Game.Link, m: F.In(Game.Link, k, c <> more),
  no: {c == k : Game.Link} -> Empty) -> F.In(Game.Link, k, more):
  match m:
    case Inl{e}:
      Empty.absurd(F.In(Game.Link, k, more), no(e))
    case Inr{n}:
      n

# No tile is anchored at c, so c can go.
def none_left(-c: Game.Link, -more: +List<Game.Link>, ts: +List<Game.Tile>,
  d: Each(t => Differ(at(t), c), ts), a: Each(t => OnScan(c <> more, t), ts)) ->
    Each(t => OnScan(more, t), ts):
  match ts:
    case Nil{}:
      Unit{}
    case t <> r:
      (n, d) = d
      (m, a) = a
      (gone(c, more, at(t), m, e => n(Equal.sym(Game.Link, c, at(t), e))),
        none_left(c, more, r, d, a))

# After taking t at c, no other tile is anchored at c.
def rest_left(+t: Game.Tile, -c: Game.Link, -more: +List<Game.Link>, ts: +List<Game.Tile>,
  +e: {at(t) == c : Game.Link}, +f: Yes(free(ts, t)), a: Each(t => OnScan(c <> more, t), ts)) ->
    Each(t => OnScan(more, t), ts):
  match ts:
    case Nil{}:
      Unit{}
    case +u <> +r:
      (m, a) = a
      (gone(c, more, at(u), m, d => anchor_clash(t, u,
         Equal.sym(Game.Link, at(t), at(u), Equal.trans(Game.Link, at(t), c, at(u), e, d)),
         and_l(clear(t, u), free(r, t), f))),
        rest_left(t, c, more, r, e, and_r(clear(t, u), free(r, t), f), a))

def scan_skip(-c: Game.Link, -more: +List<Game.Link>, ts: +List<Game.Tile>, s: Scan(more, ts)) ->
    Scan(c <> more, ts):
  match ts:
    case Nil{}:
      s
    case t <> r:
      Inl{s}

def Ready(cs: +List<Game.Link>, +ts: +List<Game.Tile>) -> Type:
  Yes(packed(ts)) & Each(t => OnScan(cs, t), ts)

def took_ready(+t: Game.Tile, +r: +List<Game.Tile>, -c: Game.Link, -more: +List<Game.Link>,
  +e: {at(t) == c : Game.Link}, +p: Yes(packed(t <> r)),
  a: OnScan(c <> more, t) & Each(t => OnScan(c <> more, t), r)) -> Ready(more, r):
  (m, a) = a
  (and_r(free(r, t), packed(r), p),
    rest_left(t, c, more, r, e, and_l(free(r, t), packed(r), p), a))

def scan_took(+t: Game.Tile, +r: +List<Game.Tile>, +ts: +List<Game.Tile>, -c: Game.Link,
  -more: +List<Game.Link>, +e: {at(t) == c : Game.Link}, +i: Insert(t, r, ts),
  s: Ready(c <> more, ts), -out: +List<Game.Tile>, rest: Ready(more, r) -> Scan(more, out)) ->
    {at(t) == c : Game.Link} & Scan(more, out):
  (k, a) = s
  (e, rest(took_ready(t, r, c, more, e,
    Equal.trans(Bool, packed(t <> r), packed(ts), True{}, insert_packed(t, r, ts, i), k),
    each_insert(t => OnScan(c <> more, t), t, r, ts, i, a))))

def scan_step(+ts: +List<Game.Tile>, -c: Game.Link, -more: +List<Game.Link>, m: Found(),
  p: Pulled(ts, c, m), s: Ready(c <> more, ts), go: +List<Game.Tile> -> +List<Game.Tile>,
  rest: @r:+List<Game.Tile> -> Ready(more, r) -> Scan(more, go(r))) ->
    Scan(c <> more, order_step(ts, m, go)):
  match m:
    case None{}:
      (k, a) = s
      scan_skip(c, more, go(ts), rest(ts, (k, none_left(c, more, ts, p, a))))
    case Some{(+t, +r)}:
      (e, i) = p
      Inr{scan_took(t, r, ts, c, more, e, i, s, go(r), s => rest(r, s))}

def arrange_scan(cs: +List<Game.Link>, +ts: +List<Game.Tile>, s: Ready(cs, ts)) ->
    Scan(cs, arrange(cs, ts)):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          Unit{}
        case t <> r:
          (k, a) = s
          (m, b) = a
          m
    case +c <> +more:
      scan_step(ts, c, more, pull(ts, c), pulled(ts, c), s, r => arrange(more, r),
        r => s => arrange_scan(more, r, s))

def on_cells(+w: Nat, +h: Nat, ts: +List<Game.Tile>, +e: Yes(insides(ts, w, h))) ->
    Each(t => OnScan(cells(w, h), t), ts):
  match ts:
    case Nil{}:
      Unit{}
    case +t <> +r:
      (anchor_cell(w, h, t, and_l(inside(w, h, t), insides(r, w, h), e)),
        on_cells(w, h, r, and_r(inside(w, h, t), insides(r, w, h), e)))

def ready(+w: Nat, +h: Nat, -c: Nat, +ts: +List<Game.Tile>, l: Legal(w, h, c, ts)) ->
    Ready(cells(w, h), ts):
  (i, p, e) = l
  (p, on_cells(w, h, ts, i))

law order_perm:
  for +w: Nat
  for +h: Nat
  for +ts: +List<Game.Tile>
  Perm(order(w, h, ts), ts)

def order_perm(w, h, ts):
  arrange_perm(cells(w, h), ts)

law order_legal:
  for +w: Nat
  for +h: Nat
  for -c: Nat
  for +ts: +List<Game.Tile>
  for l: Legal(w, h, c, ts)
  Legal(w, h, c, order(w, h, ts))

def order_legal(w, h, c, ts, l):
  legal_back(w, h, c, order(w, h, ts), ts,
    perm_same(order(w, h, ts), ts, w, h, order_perm(w, h, ts)), l)

# Any tile order. Links are still bounded by us.
def Any(w: Nat, h: Nat, us: +List<+List<Game.Link>>, c: Nat, +ts: +List<Game.Tile>) -> Type:
  Wires(us, ts) & Legal(w, h, c, ts)

def canon_from(+w: Nat, +h: Nat, -us: +List<+List<Game.Link>>, -c: Nat, +ts: +List<Game.Tile>,
  m: Wires(us, ts), +l: Legal(w, h, c, ts)) -> Canon(w, h, us, c, order(w, h, ts)):
  (arrange_scan(cells(w, h), ts, ready(w, h, c, ts, l)),
   each_perm(t => Wired(us, t), order(w, h, ts), ts, order_perm(w, h, ts), m),
   order_legal(w, h, c, ts, l))

law order_canon:
  for +w: Nat
  for +h: Nat
  for -us: +List<+List<Game.Link>>
  for -c: Nat
  for +ts: +List<Game.Tile>
  for a: Any(w, h, us, c, ts)
  Canon(w, h, us, c, order(w, h, ts))

def order_canon(w, h, us, c, ts, a):
  (m, l) = a
  canon_from(w, h, us, c, ts, m, l)

# Lifting a search to all layouts
# -------------------------------
#
# S is the property wanted of a layout, such as serving a request. `rep` maps
# each layout to one the search covers. That S survives rep is the caller's
# hypothesis `stable`. It is NOT known to hold in the game: tile order is build
# order, and links are applied one by one. Without it use every_order.

def Has(E: +List<Game.Tile> -> Type, w: Nat, h: Nat, c: Nat, S: +List<Game.Tile> -> Type,
  +ts: +List<Game.Tile>) -> Type:
  E(ts) & Legal(w, h, c, ts) & S(ts)

def found_has(-E: +List<Game.Tile> -> Type, -w: Nat, -h: Nat, -c: Nat,
  -S: +List<Game.Tile> -> Type, +ts: +List<Game.Tile>, d: E(ts) & Legal(w, h, c, ts),
  sound: Legal(w, h, c, ts) -> S(ts)) -> Has(E, w, h, c, S, ts):
  (e, +l) = d
  (e, l, sound(l))

def lift_end(-K: +List<Game.Tile> -> Type, -w: Nat, -h: Nat, -c: Nat,
  -S: +List<Game.Tile> -> Type, -g: +List<Game.Tile> -> Bool,
  exact: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> Yes(g(ts)),
  none: @ts:+List<Game.Tile> -> K(ts) -> Yes(g(ts)) -> Empty,
  +us: +List<Game.Tile>, k: K(us), l: Legal(w, h, c, us), s: S(us)) -> Empty:
  none(us, k, exact(us, l, s))

def lift_miss(-E: +List<Game.Tile> -> Type, -K: +List<Game.Tile> -> Type, -w: Nat, -h: Nat,
  -c: Nat, -S: +List<Game.Tile> -> Type, -g: +List<Game.Tile> -> Bool,
  rep: +List<Game.Tile> -> +List<Game.Tile>,
  covers: @ts:+List<Game.Tile> -> E(ts) -> Legal(w, h, c, ts) -> K(rep(ts)),
  fits: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> Legal(w, h, c, rep(ts)),
  exact: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> Yes(g(ts)),
  stable: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> S(rep(ts)),
  none: @ts:+List<Game.Tile> -> K(ts) -> Yes(g(ts)) -> Empty,
  +ts: +List<Game.Tile>, e: E(ts), +l: Legal(w, h, c, ts), s: S(ts)) -> Empty:
  lift_end(K, w, h, c, S, g, exact, none, rep(ts), covers(ts, e, l), fits(ts, l),
    stable(ts, l, s))

def lift_none(-E: +List<Game.Tile> -> Type, -w: Nat, -h: Nat, -c: Nat,
  -S: +List<Game.Tile> -> Type, x: &ts:+List<Game.Tile> -> Has(E, w, h, c, S, ts),
  no: @ts:+List<Game.Tile> -> E(ts) -> Legal(w, h, c, ts) -> S(ts) -> Empty) -> Empty:
  (ts, e, l, s) = x
  no(ts, e, l, s)

def lift(-E: +List<Game.Tile> -> Type, -K: +List<Game.Tile> -> Type, -w: Nat, -h: Nat,
  -c: Nat, -S: +List<Game.Tile> -> Type, -g: +List<Game.Tile> -> Bool,
  rep: +List<Game.Tile> -> +List<Game.Tile>,
  covers: @ts:+List<Game.Tile> -> E(ts) -> Legal(w, h, c, ts) -> K(rep(ts)),
  fits: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> Legal(w, h, c, rep(ts)),
  back: @-ts:+List<Game.Tile> -> K(ts) -> E(ts) & Legal(w, h, c, ts),
  sound: @ts:+List<Game.Tile> -> Yes(g(ts)) -> Legal(w, h, c, ts) -> S(ts),
  exact: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> Yes(g(ts)),
  stable: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> S(rep(ts)),
  found: F.answer(+List<Game.Tile>, K, g)) ->
    G.decide(&ts:+List<Game.Tile> -> Has(E, w, h, c, S, ts)):
  match found:
    case Inl{hit}:
      (+ts, k, yes) = hit
      Inl{(ts, found_has(E, w, h, c, S, ts, back(ts, k), sound(ts, yes)))}
    case Inr{none}:
      Inr{x => lift_none(E, w, h, c, S, x, ts => e => l => s =>
        lift_miss(E, K, w, h, c, S, g, rep, covers, fits, exact, stable, none, ts, e, l, s))}

def canon_any(-w: Nat, -h: Nat, -us: +List<+List<Game.Link>>, -c: Nat, -ts: +List<Game.Tile>,
  k: Canon(w, h, us, c, ts)) -> Any(w, h, us, c, ts):
  (s, m, l) = k
  (m, l)

# Every tile order, with link lists from us, if S survives ordering.
law ordered:
  for +w: Nat
  for +h: Nat
  for -us: +List<+List<Game.Link>>
  for -c: Nat
  for -S: +List<Game.Tile> -> Type
  for -g: +List<Game.Tile> -> Bool
  for sound: @ts:+List<Game.Tile> -> Yes(g(ts)) -> Legal(w, h, c, ts) -> S(ts)
  for exact: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> Yes(g(ts))
  for stable: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> S(order(w, h, ts))
  for found: F.answer(+List<Game.Tile>, ts => Canon(w, h, us, c, ts), g)
  G.decide(&ts:+List<Game.Tile> -> Has(ts => Wires(us, ts), w, h, c, S, ts))

def ordered(w, h, us, c, S, g, sound, exact, stable, found):
  lift(ts => Wires(us, ts), ts => Canon(w, h, us, c, ts), w, h, c, S, g, ts => order(w, h, ts),
    +ts => m => l => order_canon(w, h, us, c, ts, (m, l)), +ts => l => order_legal(w, h, c, ts, l),
    ts => k => canon_any(w, h, us, c, ts, k), sound, exact, stable, found)

# Without the hypothesis: every permutation of each canonical layout
# ------------------------------------------------------------------

def push(z: Game.Tile, r: +List<Game.Tile>) -> +List<Game.Tile>:
  z <> r

def inserts(+h: Game.Tile, zs: +List<Game.Tile>) -> +List<+List<Game.Tile>>:
  match zs:
    case Nil{}:
      [[h]]
    case +z <> +r:
      (h <> z <> r) <> F.map(~Game.Tile, ~(+List<Game.Tile>), ~(+List<Game.Tile>), ~push, z,
        inserts(h, r))

def perms(xs: +List<Game.Tile>) -> +List<+List<Game.Tile>>:
  match xs:
    case Nil{}:
      [Nil{}]
    case +h <> t:
      F.flat_map(~Game.Tile, ~(+List<Game.Tile>), ~(+List<Game.Tile>), ~(h => zs => inserts(h, zs)),
        h, perms(t))

def insert_first(-h: Game.Tile, zs: +List<Game.Tile>) ->
    F.In(+List<Game.Tile>, h <> zs, inserts(h, zs)):
  match zs:
    case Nil{}:
      Inl{{==}}
    case z <> r:
      Inl{{==}}

def in_inserts(ys: +List<Game.Tile>, +h: Game.Tile, +zs: +List<Game.Tile>, i: Insert(h, zs, ys)) ->
    F.In(+List<Game.Tile>, ys, inserts(h, zs)):
  match ys:
    case Nil{}:
      match i:
    case +y <> +r:
      match i:
        case Inl{(e, d)}:
          %Equal.sym(Game.Tile, y, h, e) : F.In(+List<Game.Tile>, _ <> r, inserts(h, zs))
          %Equal.sym(+List<Game.Tile>, r, zs, d) :
            F.In(+List<Game.Tile>, h <> _, inserts(h, zs))
          insert_first(h, zs)
        case Inr{(+us, e, k)}:
          %Equal.sym(+List<Game.Tile>, zs, y <> us, e) :
            F.In(+List<Game.Tile>, y <> r, inserts(h, _))
          Inr{F.in_map(~Game.Tile, ~(+List<Game.Tile>), ~(+List<Game.Tile>), ~push, y, r,
            inserts(h, us), in_inserts(r, h, us, k))}

def insert_later(-h: Game.Tile, -z: Game.Tile, +r: +List<Game.Tile>, -ys: +List<Game.Tile>,
  s: F.source(+List<Game.Tile>, x => {push(z, x) == ys : +List<Game.Tile>}, inserts(h, r)),
  go: @-x:+List<Game.Tile> -> F.In(+List<Game.Tile>, x, inserts(h, r)) -> Insert(h, r, x)) ->
    Insert(h, z <> r, ys):
  (x, m, e) = s
  %e : Insert(h, z <> r, _)
  Inr{(r, {==}, go(x, m))}

def inserts_in(+h: Game.Tile, zs: +List<Game.Tile>, -ys: +List<Game.Tile>,
  m: F.In(+List<Game.Tile>, ys, inserts(h, zs))) -> Insert(h, zs, ys):
  match zs:
    case Nil{}:
      match m:
        case Inl{e}:
          %e : Insert(h, Nil{}, _)
          Inl{({==}, {==})}
        case Inr{n}:
          match n:
    case +z <> +r:
      match m:
        case Inl{e}:
          %e : Insert(h, z <> r, _)
          Inl{({==}, {==})}
        case Inr{n}:
          insert_later(h, z, r, ys,
            F.map_in(~Game.Tile, ~(+List<Game.Tile>), ~(+List<Game.Tile>), ~push, z, ys,
              inserts(h, r), n), x => k => inserts_in(h, r, x, k))

law in_perms:
  for xs: +List<Game.Tile>
  for +ys: +List<Game.Tile>
  for p: Perm(xs, ys)
  F.In(+List<Game.Tile>, ys, perms(xs))

def in_perms(xs, ys, p):
  match xs:
    case Nil{}:
      Inl{Equal.sym(+List<Game.Tile>, ys, Nil{}, p)}
    case +h <> +t:
      (+zs, i, q) = p
      F.in_flat_map(~Game.Tile, ~(+List<Game.Tile>), ~(+List<Game.Tile>),
        ~(h => zs => inserts(h, zs)), h, zs, ys, perms(t), in_perms(t, zs, q),
        in_inserts(ys, h, zs, i))

def perm_of(+h: Game.Tile, -t: +List<Game.Tile>, -ys: +List<Game.Tile>,
  s: F.source(+List<Game.Tile>, zs => F.In(+List<Game.Tile>, ys, inserts(h, zs)), perms(t)),
  go: @-zs:+List<Game.Tile> -> F.In(+List<Game.Tile>, zs, perms(t)) -> Perm(t, zs)) ->
    Perm(h <> t, ys):
  (+zs, m, n) = s
  (zs, inserts_in(h, zs, ys, n), go(zs, m))

law perms_in:
  for xs: +List<Game.Tile>
  for -ys: +List<Game.Tile>
  for m: F.In(+List<Game.Tile>, ys, perms(xs))
  Perm(xs, ys)

def perms_in(xs, ys, m):
  match xs:
    case Nil{}:
      match m:
        case Inl{e}:
          Equal.sym(+List<Game.Tile>, Nil{}, ys, e)
        case Inr{n}:
          match n:
    case +h <> +t:
      perm_of(h, t, ys, F.flat_map_in(~Game.Tile, ~(+List<Game.Tile>), ~(+List<Game.Tile>),
        ~(h => zs => inserts(h, zs)), h, ys, perms(t), m), zs => n => perms_in(t, zs, n))

def or_else(b: Bool, more: Unit -> Bool) -> Bool:
  match b:
    case True{}:
      True{}
    case False{}:
      more(Unit{})

def some(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool, ls: +List<+List<Game.Tile>>, +q: Q) -> Bool:
  match ls:
    case Nil{}:
      False{}
    case l <> r:
      or_else(f(q, l), u => some(~Q, ~f, r, q))

# Whether some order of these tiles satisfies f. k tiles have k! orders.
def tried(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool, +q: Q, ts: +List<Game.Tile>) -> Bool:
  some(~Q, ~f, perms(ts), q)

def or_first(-b: Bool, -more: Unit -> Bool, e: Yes(b)) -> Yes(or_else(b, more)):
  %Equal.sym(Bool, b, True{}, e) : Yes(or_else(_, more))
  {==}

def or_next(b: Bool, -more: Unit -> Bool, e: Yes(more(Unit{}))) -> Yes(or_else(b, more)):
  match b:
    case True{}:
      {==}
    case False{}:
      e

def or_cases(b: Bool, -more: Unit -> Bool, e: Yes(or_else(b, more))) ->
    Yes(b) | Yes(more(Unit{})):
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{e}

def in_some(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool, ls: +List<+List<Game.Tile>>, +q: Q,
  -l: +List<Game.Tile>, m: F.In(+List<Game.Tile>, l, ls), yes: Yes(f(q, l))) ->
    Yes(some(~Q, ~f, ls, q)):
  match ls:
    case Nil{}:
      match m:
    case +x <> r:
      match m:
        case Inl{e}:
          or_first(f(q, x), u => some(~Q, ~f, r, q),
            %Equal.sym(+List<Game.Tile>, x, l, e) : Yes(f(q, _)); yes)
        case Inr{n}:
          or_next(f(q, x), u => some(~Q, ~f, r, q), in_some(~Q, ~f, r, q, l, n, yes))

def some_step(-g: +List<Game.Tile> -> Bool, x: +List<Game.Tile>, -r: +List<+List<Game.Tile>>,
  -N: Type, m: Yes(g(x)) | N, go: N -> F.source(+List<Game.Tile>, l => Yes(g(l)), r)) ->
    F.source(+List<Game.Tile>, l => Yes(g(l)), x <> r):
  match m:
    case Inl{yes}:
      (x, Inl{{==}}, yes)
    case Inr{n}:
      F.deeper(+List<Game.Tile>, l => Yes(g(l)), x, r, go(n))

def some_in(~Q: Data, ~f: Q -> +List<Game.Tile> -> Bool, ls: +List<+List<Game.Tile>>, +q: Q,
  e: Yes(some(~Q, ~f, ls, q))) -> F.source(+List<Game.Tile>, l => Yes(f(q, l)), ls):
  match ls:
    case Nil{}:
      Empty.absurd(F.source(+List<Game.Tile>, l => Yes(f(q, l)), Nil{}), A.false_true(e))
    case +x <> r:
      some_step(l => f(q, l), x, r, Yes(some(~Q, ~f, r, q)),
        or_cases(f(q, x), u => some(~Q, ~f, r, q), e), n => some_in(~Q, ~f, r, q, n))

def perm_any(+w: Nat, +h: Nat, -us: +List<+List<Game.Link>>, -c: Nat, +xs: +List<Game.Tile>,
  +ys: +List<Game.Tile>, +p: Perm(xs, ys), k: Canon(w, h, us, c, xs)) -> Any(w, h, us, c, ys):
  (s, m, l) = k
  (perm_each(t => Wired(us, t), xs, ys, p, m),
    legal_on(w, h, c, xs, ys, perm_same(xs, ys, w, h, p), l))

def every_hit(-g: +List<Game.Tile> -> Bool, +w: Nat, +h: Nat, -us: +List<+List<Game.Link>>, -c: Nat,
  +xs: +List<Game.Tile>, k: Canon(w, h, us, c, xs),
  s: F.source(+List<Game.Tile>, l => Yes(g(l)), perms(xs))) ->
    &ts:+List<Game.Tile> -> Any(w, h, us, c, ts) & Yes(g(ts)):
  (+ts, m, yes) = s
  (ts, perm_any(w, h, us, c, xs, ts, perms_in(xs, ts, m), k), yes)

# Every tile order, with link lists from us, and no hypothesis about f.
law every_order:
  for ~Q: Data
  for ~f: Q -> +List<Game.Tile> -> Bool
  for +q: Q
  for +w: Nat
  for +h: Nat
  for -us: +List<+List<Game.Link>>
  for -c: Nat
  for found: F.answer(+List<Game.Tile>, ts => Canon(w, h, us, c, ts), ts => tried(~Q, ~f, q, ts))
  F.answer(+List<Game.Tile>, ts => Any(w, h, us, c, ts), ts => f(q, ts))

def every_order(Q, f, q, w, h, us, c, found):
  match found:
    case Inl{hit}:
      (+xs, k, yes) = hit
      Inl{every_hit(l => f(q, l), w, h, us, c, xs, k, some_in(~Q, ~f, perms(xs), q, yes))}
    case Inr{none}:
      Inr{+ts => a => yes => none(order(w, h, ts), order_canon(w, h, us, c, ts, a),
        in_some(~Q, ~f, perms(order(w, h, ts)), q, ts,
          in_perms(order(w, h, ts), ts, order_perm(w, h, ts)), yes))}

# Link lists
# ----------
#
# A search covers exactly the link lists in its universe us (Wires). Two are
# given. `upto` holds every list of at most n targets on the grid, in any order
# and with repeats; longer lists and targets off the grid are NOT covered.
# `sets` holds one list per set of cells. It covers all lists, whatever their
# length, order, repeats and targets, but only for an S that survives `relink`.

def upto(n: Nat, w: Nat, h: Nat) -> +List<+List<Game.Link>>:
  F.lists(~Game.Link, n, cells(w, h))

def Short(n: Nat, w: Nat, h: Nat, t: Game.Tile) -> Type:
  match t:
    case Game.Tile{b, x, y, r, +ls}:
      match b:
        case Game.Smelter{}:
          {Nil{} == ls : +List<Game.Link>}
        case Game.Conveyor{}:
          {Nil{} == ls : +List<Game.Link>}
        case Game.Titanium{}:
          {Nil{} == ls : +List<Game.Link>}
        case Game.Node{}:
          F.Within(Game.Link, ls, n, cells(w, h))

law short_wired:
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for t: Game.Tile
  for s: Short(n, w, h, t)
  Wired(upto(n, w, h), t)

def short_wired(n, w, h, t, s):
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          Inl{s}
        case Game.Conveyor{}:
          Inl{s}
        case Game.Titanium{}:
          Inl{s}
        case Game.Node{}:
          F.in_lists(~Game.Link, ls, n, cells(w, h), s)

def short_wires(ts: +List<Game.Tile>, +n: Nat, +w: Nat, +h: Nat,
  s: Each(t => Short(n, w, h, t), ts)) -> Wires(upto(n, w, h), ts):
  match ts:
    case Nil{}:
      Unit{}
    case t <> r:
      (a, b) = s
      (short_wired(n, w, h, t, a), short_wires(r, n, w, h, b))

def only_nil(-ls: +List<Game.Link>, m: F.In(+List<Game.Link>, ls, [Nil{}])) ->
    {Nil{} == ls : +List<Game.Link>}:
  match m:
    case Inl{e}:
      e
    case Inr{n}:
      match n:

law wired_short:
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for t: Game.Tile
  for m: Wired(upto(n, w, h), t)
  Short(n, w, h, t)

def wired_short(n, w, h, t, m):
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          only_nil(ls, m)
        case Game.Conveyor{}:
          only_nil(ls, m)
        case Game.Titanium{}:
          only_nil(ls, m)
        case Game.Node{}:
          F.lists_in(~Game.Link, n, cells(w, h), ls, m)

# Whether k occurs an odd number of times. In the game a repeated target
# removes the link again.
def odd(ls: +List<Game.Link>, +k: Game.Link) -> Bool:
  match ls:
    case Nil{}:
      False{}
    case l <> r:
      Bool.xor(same(l, k), odd(r, k))

def keep(b: Bool, c: Game.Link, r: +List<Game.Link>) -> +List<Game.Link>:
  match b:
    case True{}:
      c <> r
    case False{}:
      r

# The cells linked an odd number of times, in scan order.
def tidy(cs: +List<Game.Link>, +ls: +List<Game.Link>) -> +List<Game.Link>:
  match cs:
    case Nil{}:
      Nil{}
    case +c <> r:
      keep(odd(ls, c), c, tidy(r, ls))

def link(c: Game.Link, r: +List<Game.Link>) -> +List<Game.Link>:
  c <> r

def subsets(cs: +List<Game.Link>) -> +List<+List<Game.Link>>:
  match cs:
    case Nil{}:
      [Nil{}]
    case +c <> +r:
      List.append(&2, +List<Game.Link>, subsets(r),
        F.map(~Game.Link, ~(+List<Game.Link>), ~(+List<Game.Link>), ~link, c, subsets(r)))

def sets(w: Nat, h: Nat) -> +List<+List<Game.Link>>:
  subsets(cells(w, h))

def in_keep(b: Bool, +c: Game.Link, -s: +List<Game.Link>, +r: +List<Game.Link>,
  m: F.In(+List<Game.Link>, s, subsets(r))) ->
    F.In(+List<Game.Link>, keep(b, c, s), subsets(c <> r)):
  match b:
    case True{}:
      F.in_right(+List<Game.Link>, c <> s, subsets(r),
        F.map(~Game.Link, ~(+List<Game.Link>), ~(+List<Game.Link>), ~link, c, subsets(r)),
        F.in_map(~Game.Link, ~(+List<Game.Link>), ~(+List<Game.Link>), ~link, c, s, subsets(r), m))
    case False{}:
      F.in_left(+List<Game.Link>, s, subsets(r),
        F.map(~Game.Link, ~(+List<Game.Link>), ~(+List<Game.Link>), ~link, c, subsets(r)), m)

def in_sets(cs: +List<Game.Link>, +ls: +List<Game.Link>) ->
    F.In(+List<Game.Link>, tidy(cs, ls), subsets(cs)):
  match cs:
    case Nil{}:
      Inl{{==}}
    case +c <> +r:
      in_keep(odd(ls, c), c, tidy(r, ls), r, in_sets(r, ls))

def rewire(b: Game.Block, +cs: +List<Game.Link>, ls: +List<Game.Link>) -> +List<Game.Link>:
  match b:
    case Game.Smelter{}:
      Nil{}
    case Game.Conveyor{}:
      Nil{}
    case Game.Titanium{}:
      Nil{}
    case Game.Node{}:
      tidy(cs, ls)

def retile(+cs: +List<Game.Link>, t: Game.Tile) -> Game.Tile:
  match t:
    case Game.Tile{+b, x, y, r, ls}:
      Game.Tile{b, x, y, r, rewire(b, cs, ls)}

def relist(ts: +List<Game.Tile>, +cs: +List<Game.Link>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> r:
      retile(cs, t) <> relist(r, cs)

# Tidy links on nodes and none on other blocks.
def relink(w: Nat, h: Nat, ts: +List<Game.Tile>) -> +List<Game.Tile>:
  relist(ts, cells(w, h))

def retile_wired(+cs: +List<Game.Link>, t: Game.Tile) -> Wired(subsets(cs), retile(cs, t)):
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          Inl{{==}}
        case Game.Conveyor{}:
          Inl{{==}}
        case Game.Titanium{}:
          Inl{{==}}
        case Game.Node{}:
          in_sets(cs, ls)

def relist_wires(ts: +List<Game.Tile>, +cs: +List<Game.Link>) -> Wires(subsets(cs), relist(ts, cs)):
  match ts:
    case Nil{}:
      Unit{}
    case t <> r:
      (retile_wired(cs, t), relist_wires(r, cs))

def retile_inside(-w: Nat, -h: Nat, -cs: +List<Game.Link>, t: Game.Tile) ->
    {inside(w, h, retile(cs, t)) == inside(w, h, t) : Bool}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      {==}

def retile_price(-cs: +List<Game.Link>, t: Game.Tile) -> {price(retile(cs, t)) == price(t) : Nat}:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      {==}

def retile_clear(-cs: +List<Game.Link>, t: Game.Tile, u: Game.Tile) ->
    {clear(retile(cs, t), retile(cs, u)) == clear(t, u) : Bool}:
  match t u:
    case Game.Tile{b, x, y, r, ls} Game.Tile{c, i, j, o, ms}:
      {==}

def relist_free(us: +List<Game.Tile>, +t: Game.Tile, +cs: +List<Game.Link>) ->
    {free(relist(us, cs), retile(cs, t)) == free(us, t) : Bool}:
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      and_cong(clear(retile(cs, t), retile(cs, u)), clear(t, u),
        free(relist(r, cs), retile(cs, t)), free(r, t),
        retile_clear(cs, t, u), relist_free(r, t, cs))

def relist_insides(ts: +List<Game.Tile>, +w: Nat, +h: Nat, +cs: +List<Game.Link>) ->
    {insides(relist(ts, cs), w, h) == insides(ts, w, h) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      and_cong(inside(w, h, retile(cs, t)), inside(w, h, t), insides(relist(r, cs), w, h),
        insides(r, w, h), retile_inside(w, h, cs, t), relist_insides(r, w, h, cs))

def relist_packed(ts: +List<Game.Tile>, +cs: +List<Game.Link>) ->
    {packed(relist(ts, cs)) == packed(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      and_cong(free(relist(r, cs), retile(cs, t)), free(r, t), packed(relist(r, cs)), packed(r),
        relist_free(r, t, cs), relist_packed(r, cs))

def relist_total(ts: +List<Game.Tile>, +cs: +List<Game.Link>) ->
    {total(relist(ts, cs)) == total(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +r:
      %retile_price(cs, t) : {total(relist(t <> r, cs)) == Nat.add(_, total(r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(price(retile(cs, t)), z), total(relist(r, cs)), total(r),
        relist_total(r, cs))

law relink_legal:
  for +w: Nat
  for +h: Nat
  for -c: Nat
  for +ts: +List<Game.Tile>
  for l: Legal(w, h, c, ts)
  Legal(w, h, c, relink(w, h, ts))

def relink_legal(w, h, c, ts, l):
  legal_back(w, h, c, relink(w, h, ts), ts,
    (relist_insides(ts, w, h, cells(w, h)), relist_packed(ts, cells(w, h)),
     relist_total(ts, cells(w, h))), l)

def Whole(w: Nat, h: Nat, c: Nat, S: +List<Game.Tile> -> Type, +ts: +List<Game.Tile>) -> Type:
  Legal(w, h, c, ts) & S(ts)

def whole_none(-w: Nat, -h: Nat, -c: Nat, -S: +List<Game.Tile> -> Type,
  x: &ts:+List<Game.Tile> -> Whole(w, h, c, S, ts),
  no: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> Empty) -> Empty:
  (ts, l, s) = x
  no(ts, l, s)

def any_whole(-w: Nat, -h: Nat, -us: +List<+List<Game.Link>>, -c: Nat, -ts: +List<Game.Tile>,
  k: Any(w, h, us, c, ts)) -> Unit & Legal(w, h, c, ts):
  (m, l) = k
  (Unit{}, l)

def whole(-w: Nat, -h: Nat, -c: Nat, -S: +List<Game.Tile> -> Type,
  d: G.decide(&ts:+List<Game.Tile> -> Has(ts => Unit, w, h, c, S, ts))) ->
    G.decide(&ts:+List<Game.Tile> -> Whole(w, h, c, S, ts)):
  match d:
    case Inl{(ts, u, l, s)}:
      Inl{(ts, l, s)}
    case Inr{no}:
      Inr{x => whole_none(w, h, c, S, x, ts => l => s => no((ts, Unit{}, l, s)))}

# Every tile order and every link list, if S survives tidying and ordering.
law every_layout:
  for +w: Nat
  for +h: Nat
  for -c: Nat
  for -S: +List<Game.Tile> -> Type
  for -g: +List<Game.Tile> -> Bool
  for sound: @ts:+List<Game.Tile> -> Yes(g(ts)) -> Legal(w, h, c, ts) -> S(ts)
  for exact: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> Yes(g(ts))
  for stable: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) ->
    S(order(w, h, relink(w, h, ts)))
  for found: F.answer(+List<Game.Tile>, ts => Canon(w, h, sets(w, h), c, ts), g)
  G.decide(&ts:+List<Game.Tile> -> Whole(w, h, c, S, ts))

def every_layout(w, h, c, S, g, sound, exact, stable, found):
  whole(w, h, c, S,
    lift(ts => Unit, ts => Canon(w, h, sets(w, h), c, ts), w, h, c, S, g,
      ts => order(w, h, relink(w, h, ts)),
      +ts => u => l => order_canon(w, h, sets(w, h), c, relink(w, h, ts),
        (relist_wires(ts, cells(w, h)), relink_legal(w, h, c, ts, l))),
      +ts => l => order_legal(w, h, c, relink(w, h, ts), relink_legal(w, h, c, ts, l)),
      ts => k => any_whole(w, h, sets(w, h), c, ts, canon_any(w, h, sets(w, h), c, ts, k)),
      sound, exact, stable, found))

# The same without assuming anything about tile order: only tidying.
law every_link:
  for +w: Nat
  for +h: Nat
  for -c: Nat
  for -S: +List<Game.Tile> -> Type
  for -g: +List<Game.Tile> -> Bool
  for sound: @ts:+List<Game.Tile> -> Yes(g(ts)) -> Legal(w, h, c, ts) -> S(ts)
  for exact: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> Yes(g(ts))
  for stable: @ts:+List<Game.Tile> -> Legal(w, h, c, ts) -> S(ts) -> S(relink(w, h, ts))
  for found: F.answer(+List<Game.Tile>, ts => Any(w, h, sets(w, h), c, ts), g)
  G.decide(&ts:+List<Game.Tile> -> Whole(w, h, c, S, ts))

def every_link(w, h, c, S, g, sound, exact, stable, found):
  whole(w, h, c, S,
    lift(ts => Unit, ts => Any(w, h, sets(w, h), c, ts), w, h, c, S, g, ts => relink(w, h, ts),
      +ts => u => l => (relist_wires(ts, cells(w, h)), relink_legal(w, h, c, ts, l)),
      +ts => l => relink_legal(w, h, c, ts, l),
      ts => k => any_whole(w, h, sets(w, h), c, ts, k), sound, exact, stable, found))

# A proved cut: the request needs a smelter
# -----------------------------------------

def smelter(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          True{}
        case Game.Conveyor{}:
          False{}
        case Game.Titanium{}:
          False{}
        case Game.Node{}:
          False{}

def smelts(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case t <> r:
      Bool.or(smelter(t), smelts(r))

def opens(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, c: Game.Link) -> Bool:
  match c:
    case Game.Link{x, y}:
      allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y))

# Whether a smelter still fits somewhere.
def open(cs: +List<Game.Link>, +w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case c <> more:
      Bool.or(opens(w, h, placed, rem, c), open(more, w, h, placed, rem))

def unsmelted(+w: Nat, +h: Nat, +cs: +List<Game.Link>, +placed: +List<Game.Tile>, +rem: Nat) ->
    Bool:
  Bool.not(Bool.or(smelts(placed), open(cs, w, h, placed, rem)))

def smelter_opens(+w: Nat, +h: Nat, +placed: +List<Game.Tile>, +rem: Nat, t: Game.Tile,
  s: Yes(smelter(t)), a: Yes(allowed(w, h, placed, rem, t))) ->
    Yes(opens(w, h, placed, rem, at(t))):
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b:
        case Game.Smelter{}:
          Equal.trans(Bool, allowed(w, h, placed, rem, plain(Game.Smelter{}, x, y)),
            allowed(w, h, placed, rem, Game.Tile{Game.Smelter{}, x, y, r, ls}), True{},
            allowed_plain(w, h, placed, rem, Game.Smelter{}, x, y, r, ls), a)
        case Game.Conveyor{}:
          Empty.absurd(Yes(opens(w, h, placed, rem, Game.Link{x, y})), A.false_true(s))
        case Game.Titanium{}:
          Empty.absurd(Yes(opens(w, h, placed, rem, Game.Link{x, y})), A.false_true(s))
        case Game.Node{}:
          Empty.absurd(Yes(opens(w, h, placed, rem, Game.Link{x, y})), A.false_true(s))

def allowed_older(+w: Nat, +h: Nat, +new: +List<Game.Tile>, +old: +List<Game.Tile>, +rem: Nat,
  +cap: Nat, +t: Game.Tile, le: Yes(Nat.is_le(rem, cap)),
  a: Allowed(w, h, List.append(&2, Game.Tile, new, old), rem, t)) ->
    Yes(allowed(w, h, old, cap, t)):
  (i, p, q) = a
  F.and_intro(inside(w, h, t), Bool.and(Nat.is_le(price(t), cap), free(old, t)), i,
    F.and_intro(Nat.is_le(price(t), cap), free(old, t), A.le_trans(price(t), rem, cap, p, le),
      free_older(new, old, t, q)))

def open_here(+w: Nat, +h: Nat, -us: +List<+List<Game.Link>>, +new: +List<Game.Tile>,
  +old: +List<Game.Tile>, +rem: Nat, +cap: Nat, -c: Game.Link, +t: Game.Tile,
  -more: +List<Game.Link>, +le: Yes(Nat.is_le(rem, cap)),
  f: Fit(w, h, us, List.append(&2, Game.Tile, new, old), rem, c, t),
  s: Yes(smelter(t)) | Yes(open(more, w, h, old, cap))) ->
    Yes(opens(w, h, old, cap, c)) | Yes(open(more, w, h, old, cap)):
  (e, ok, m) = f
  match s:
    case Inl{y}:
      Inl{%e : Yes(opens(w, h, old, cap, _))
        smelter_opens(w, h, old, cap, t, y, allowed_older(w, h, new, old, rem, cap, t, le,
          allowed_in(w, h, List.append(&2, Game.Tile, new, old), rem, t, ok)))}
    case Inr{n}:
      Inr{n}

def or_map(-X: Type, -Y: Type, -Z: Type, m: X | Y, go: Y -> Z) -> X | Z:
  match m:
    case Inl{x}:
      Inl{x}
    case Inr{y}:
      Inr{go(y)}

def later_open(cs: +List<Game.Link>, ts: +List<Game.Tile>, +w: Nat, +h: Nat,
  +us: +List<+List<Game.Link>>, +new: +List<Game.Tile>, +old: +List<Game.Tile>, +rem: Nat,
  +cap: Nat, +le: Yes(Nat.is_le(rem, cap)),
  g: Rest(cs, ts, w, h, us, List.append(&2, Game.Tile, new, old), rem), s: Yes(smelts(ts))) ->
    Yes(open(cs, w, h, old, cap)):
  match cs:
    case Nil{}:
      match ts:
        case Nil{}:
          s
        case t <> r:
          match g:
    case +c <> +more:
      match ts:
        case Nil{}:
          Empty.absurd(Yes(open(c <> more, w, h, old, cap)), A.false_true(s))
        case +t <> +r:
          match g:
            case Inl{k}:
              F.or_intro(opens(w, h, old, cap, c), open(more, w, h, old, cap),
                Inr{later_open(more, t <> r, w, h, us, new, old, rem, cap, le, k, s)})
            case Inr{(f, k)}:
              F.or_intro(opens(w, h, old, cap, c), open(more, w, h, old, cap),
                open_here(w, h, us, new, old, rem, cap, c, t, more, le, f,
                  or_map(Yes(smelter(t)), Yes(smelts(r)), Yes(open(more, w, h, old, cap)),
                    F.or_elim(smelter(t), smelts(r), s),
                    z => later_open(more, r, w, h, us, t <> new, old, Nat.sub(rem, price(t)), cap,
                      A.le_trans(Nat.sub(rem, price(t)), rem, cap, sub_le(rem, price(t)), le), k,
                      z))))

def smelts_head(+u: Game.Tile, -p: +List<Game.Tile>, -ts: +List<Game.Tile>,
  m: Yes(smelter(u)) | Yes(smelts(ts))) -> Yes(Bool.or(smelter(u), smelts(p))) | Yes(smelts(ts)):
  match m:
    case Inl{a}:
      Inl{F.or_intro(smelter(u), smelts(p), Inl{a})}
    case Inr{b}:
      Inr{b}

def smelts_split(+u: Game.Tile, +p: +List<Game.Tile>, -ts: +List<Game.Tile>,
  m: Yes(smelts(p)) | Yes(Bool.or(smelter(u), smelts(ts)))) ->
    Yes(Bool.or(smelter(u), smelts(p))) | Yes(smelts(ts)):
  match m:
    case Inl{a}:
      Inl{F.or_intro(smelter(u), smelts(p), Inr{a})}
    case Inr{b}:
      smelts_head(u, p, ts, F.or_elim(smelter(u), smelts(ts), b))

def smelts_rejoin(placed: +List<Game.Tile>, +ts: +List<Game.Tile>,
  s: Yes(smelts(F.rejoin(Game.Tile, placed, ts)))) -> Yes(smelts(placed)) | Yes(smelts(ts)):
  match placed:
    case Nil{}:
      Inr{s}
    case +u <> +p:
      smelts_split(u, p, ts, smelts_rejoin(p, u <> ts, s))

law smelter_cut:
  for -Q: Data
  for -f: Q -> +List<Game.Tile> -> Bool
  for -q: Q
  for +w: Nat
  for +h: Nat
  for +us: +List<+List<Game.Link>>
  for needs: @ts:+List<Game.Tile> -> Yes(f(q, ts)) -> Yes(smelts(ts))
  Cut(Q, f, q => w => h => cs => placed => rem => unsmelted(w, h, cs, placed, rem), q, w, h, us)

def smelter_cut(Q, f, q, w, h, us, needs):
  +cs => +ts => +placed => +rem => e => g => yes =>
    F.clash(Bool.or(smelts(placed), open(cs, w, h, placed, rem)),
      F.not_elim(Bool.or(smelts(placed), open(cs, w, h, placed, rem)), e),
      F.or_intro(smelts(placed), open(cs, w, h, placed, rem),
        or_map(Yes(smelts(placed)), Yes(smelts(ts)), Yes(open(cs, w, h, placed, rem)),
          smelts_rejoin(placed, ts, needs(F.rejoin(Game.Tile, placed, ts), yes)),
          s => later_open(cs, ts, w, h, us, Nil{}, placed, rem, rem, A.le_refl(rem), g, s))))
